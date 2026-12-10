#!/usr/bin/env python3
"""Check a Godot universal macOS export on a build host without macOS."""

import argparse
import hashlib
import mmap
import plistlib
import shutil
import stat
import struct
import tempfile
from pathlib import Path, PurePosixPath
from zipfile import BadZipFile, ZipFile


CPU_NAMES = {0x01000007: "Intel x86-64", 0x0100000C: "Apple Silicon arm64"}
FAT_MAGIC = 0xCAFEBABE
MACHO64_MAGIC = 0xFEEDFACF
LC_CODE_SIGNATURE = 0x1D
SIGNATURE_MAGIC = 0xFADE0CC0
CODE_DIRECTORY_MAGIC = 0xFADE0C02
SHA256_KIND = 2


def require(condition, message):
    if not condition:
        raise ValueError(message)


def validate_binary(binary, metadata, resources):
    magic, count = struct.unpack_from(">II", binary)
    require(magic == FAT_MAGIC and count == len(CPU_NAMES), "expected a universal Mach-O executable")
    seen = set()
    for index in range(count):
        cpu, _, start, size, _ = struct.unpack_from(">5I", binary, 8 + index * 20)
        require(cpu in CPU_NAMES and cpu not in seen, "unexpected or repeated CPU architecture")
        require(start >= 8 + count * 20 and start + size <= len(binary), "invalid Mach-O slice")
        header = struct.unpack_from("<8I", binary, start)
        require(header[:2] == (MACHO64_MAGIC, cpu), "archive CPU architecture disagrees with Mach-O header")
        commands_end = start + 32 + header[5]
        require(commands_end <= start + size, "invalid Mach-O load command table")
        position = start + 32
        signature = None
        for _ in range(header[4]):
            command, length = struct.unpack_from("<II", binary, position)
            require(length >= 8 and position + length <= commands_end, "invalid Mach-O load command")
            if command == LC_CODE_SIGNATURE:
                require(length == 16 and signature is None, "invalid Mach-O signature command")
                signature = struct.unpack_from("<II", binary, position + 8)
            position += length
        require(signature is not None, f"missing code signature for {CPU_NAMES[cpu]}")
        offset, length = signature
        require(offset >= commands_end - start and offset + length <= size, "invalid Mach-O signature bounds")
        validate_signature(binary, start, offset, length, metadata, resources, CPU_NAMES[cpu])
        seen.add(cpu)


def validate_signature(binary, start, offset, length, metadata, resources, architecture):
    signature = binary[start + offset : start + offset + length]
    magic, total, count = struct.unpack_from(">3I", signature)
    require(magic == SIGNATURE_MAGIC and 12 + count * 8 <= total <= length, "invalid signature container")
    sha256_found = False
    for index in range(count):
        _, cursor = struct.unpack_from(">II", signature, 12 + index * 8)
        magic, size = struct.unpack_from(">II", signature, cursor)
        require(12 + count * 8 <= cursor and 8 <= size <= total - cursor, "invalid signature entry bounds")
        if magic != CODE_DIRECTORY_MAGIC or size < 44 or signature[cursor + 37] != SHA256_KIND:
            continue
        directory = signature[cursor : cursor + size]
        validate_code_directory(binary, start, offset, directory, metadata, resources, architecture)
        sha256_found = True
    require(sha256_found, f"missing SHA-256 code seal for {architecture}")


def validate_code_directory(binary, start, limit, directory, metadata, resources, architecture):
    hash_offset, _, special, pages, signed_size = struct.unpack_from(">5I", directory, 16)
    hash_size, _, _, page_shift = struct.unpack_from(">4B", directory, 36)
    require(hash_size == hashlib.sha256().digest_size and 12 <= page_shift <= 16, "invalid page hash format")
    page_size = 1 << page_shift
    require(signed_size == limit and pages == (limit + page_size - 1) // page_size, "incomplete executable seal")
    require(special >= 3 and hash_offset - special * hash_size >= 44, "missing bundle metadata seal")
    require(hash_offset + pages * hash_size <= len(directory), "invalid signature hash table")
    for slot, data in ((1, metadata), (3, resources)):
        position = hash_offset - slot * hash_size
        require(directory[position : position + hash_size] == hashlib.sha256(data).digest(),
                f"bundle metadata seal mismatch for {architecture}")
    for page in range(pages):
        position = hash_offset + page * hash_size
        beginning = page * page_size
        digest = hashlib.sha256(binary[start + beginning : start + min(beginning + page_size, limit)]).digest()
        require(directory[position : position + hash_size] == digest, f"executable seal mismatch for {architecture} page {page}")


def verify_archive(archive_path, output_pack):
    with ZipFile(archive_path) as archive:
        names = archive.namelist()
        require(len(names) == len(set(names)), "repeated archive entries")
        for entry in archive.infolist():
            name = entry.filename.rstrip("/")
            path = PurePosixPath(name)
            require(path.as_posix() == name and not path.is_absolute() and ".." not in path.parts
                    and "\\" not in entry.filename
                    and not stat.S_ISLNK(entry.external_attr >> 16), "invalid bundle archive path")
        info_paths = [name for name in names if name.endswith(".app/Contents/Info.plist")]
        require(len(info_paths) == 1 and len(PurePosixPath(info_paths[0]).parts) == 3, "expected one macOS application")
        contents = info_paths[0].removesuffix("Info.plist")
        metadata_bytes = archive.read(info_paths[0])
        metadata = plistlib.loads(metadata_bytes)
        executable = metadata.get("CFBundleExecutable", "")
        require(metadata.get("CFBundlePackageType") == "APPL" and metadata.get("CFBundleIdentifier"),
                "invalid application metadata")
        require(executable and PurePosixPath(executable).name == executable, "invalid bundle executable name")
        exec_entry = archive.getinfo(contents + "MacOS/" + executable)
        require(exec_entry.create_system == 3 and exec_entry.external_attr >> 16 & 0o111,
                "missing Unix execute permissions in the ZIP archive")
        resource_bytes = archive.read(contents + "_CodeSignature/CodeResources")
        seals = plistlib.loads(resource_bytes).get("files2", {})
        resource_names = {name.removeprefix(contents) for name in names if name.startswith(contents + "Resources/")
                          and not name.endswith("/")}
        require(resource_names and resource_names <= seals.keys(), "missing resource seals")
        pack_name = f"Resources/{executable}.pck"
        require(pack_name in resource_names, "missing exported game pack")
        for name in sorted(resource_names):
            data = archive.read(contents + name)
            require(hashlib.sha256(data).digest() == seals[name].get("hash2"), f"resource seal mismatch: {name}")
            if name == pack_name:
                require(data.startswith(b"GDPC"), "invalid exported game pack")
        with archive.open(exec_entry) as zipped_binary, tempfile.TemporaryFile() as binary_file:
            shutil.copyfileobj(zipped_binary, binary_file)
            binary_file.flush()
            with mmap.mmap(binary_file.fileno(), 0, access=mmap.ACCESS_READ) as binary:
                validate_binary(binary, metadata_bytes, resource_bytes)
        corrupt = archive.testzip()
        require(corrupt is None, f"invalid ZIP entry: {corrupt}")
        if output_pack:
            output_pack.write_bytes(archive.read(contents + pack_name))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--extract-pack", type=Path)
    arguments = parser.parse_args()
    try:
        verify_archive(arguments.archive, arguments.extract_pack)
    except (BadZipFile, KeyError, OSError, TypeError, ValueError, plistlib.InvalidFileException, struct.error) as error:
        parser.exit(1, f"macOS export check failed: {error}\n")
    print("macOS archive integrity verified: arm64 and x86-64 executables, resources and game pack")


if __name__ == "__main__":
    main()
