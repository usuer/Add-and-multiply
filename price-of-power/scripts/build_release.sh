#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project_dir="$repo_root/godot"
build_dir="$repo_root/build"

case "${1:-}" in
  ""|--demo|--windows|--project-zip|--macos|--macos-pack) ;;
  *)
    printf 'Usage: %s [--demo|--windows|--project-zip|--macos|--macos-pack]\n' "$0" >&2
    exit 2
    ;;
esac

mkdir -p "$build_dir"
release_dir="$(mktemp -d "$build_dir/.release.XXXXXX")"
trap 'rm -rf -- "$release_dir"' EXIT

run_isolated_godot() {
  local profile
  profile="$(mktemp -d "$release_dir/profile.XXXXXX")" || return 1
  XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" XDG_DATA_HOME="$profile/data" godot "$@"
}

godot --headless --path "$project_dir" --import
for suite in test_runner ui_layout_test; do
  suite_log="$release_dir/$suite.log"
  if ! run_isolated_godot --headless --path "$project_dir" --script "res://tests/$suite.gd" > "$suite_log" 2>&1 ||
     grep -Eq '^SCRIPT ERROR:|Parse Error:' "$suite_log"; then
    cat "$suite_log" >&2
    exit 1
  fi
  cat "$suite_log"
done

check_launch() {
  local log="$release_dir/launch.log"
  if ! (cd "$release_dir" && run_isolated_godot --headless --verbose --quit-after 10 "$@") > "$log" 2>&1 ||
     ! grep -Eq 'Loading resource: res://app/app_root\.(gdc?|tscn)$' "$log" ||
     grep -Eq '^(ERROR|SCRIPT ERROR):' "$log"; then
    cat "$log" >&2
    return 1
  fi
}

build_windows() {
  local archive="$release_dir/Price-of-Power-Windows.zip"
  local extracted="$release_dir/Цена власти Windows"
  if ! godot --headless --path "$project_dir" --export-release "Windows" "$release_dir/Price-of-Power.exe"; then
    printf 'Windows export failed. Check whether the templates for this Godot version are installed.\n' >&2
    return 1
  fi
  if [[ ! -s "$release_dir/Price-of-Power.exe" || ! -s "$release_dir/Price-of-Power.pck" ]]; then
    printf 'Windows export did not produce both the executable and the resource pack.\n' >&2
    return 1
  fi
  cp -- "$project_dir/licenses/LICENSE-Godot.txt" "$project_dir/licenses/NOTICE-Godot.txt" "$release_dir/" || return 1
  printf '%s\n' \
    'ЦЕНА ВЛАСТИ — WINDOWS' \
    '' \
    'Распакуйте архив целиком. Оставьте EXE и PCK рядом и запустите EXE.' \
    'Требуется Windows 10/11 x64. Интернет не нужен.' \
    'Лицензия движка и уведомления об используемых библиотеках приложены в LICENSE-Godot.txt и NOTICE-Godot.txt.' > "$release_dir/README-RU.txt" || return 1
  (
    cd "$release_dir" &&
    zip -q -9 "$archive" Price-of-Power.exe Price-of-Power.pck README-RU.txt LICENSE-Godot.txt NOTICE-Godot.txt
  ) || return 1
  unzip -tq "$archive" && unzip -q "$archive" -d "$extracted" || return 1
  if [[ ! -s "$extracted/Price-of-Power.exe" || ! -s "$extracted/Price-of-Power.pck" ]]; then
    printf 'The Windows archive is missing the executable or the resource pack.\n' >&2
    return 1
  fi
  check_launch --main-pack "$extracted/Price-of-Power.pck"
}

build_project_zip() {
  local archive="$release_dir/Price-of-Power-Godot-Project.zip"
  local extracted="$release_dir/Цена власти Godot"
  (
    cd "$project_dir"
    zip -q -r -9 "$archive" .gitignore project.godot export_presets.cfg README.md app assets licenses persistence simulation tests world
  )
  unzip -tq "$archive"
  unzip -q "$archive" -d "$extracted"
  if ! godot --headless --path "$extracted" --import > "$release_dir/import.log" 2>&1 ||
     grep -Eq 'SCRIPT ERROR:|Parse Error:|Failed to load' "$release_dir/import.log"; then
    cat "$release_dir/import.log" >&2
    return 1
  fi
  check_launch --path "$extracted"
}

build_macos() {
  local archive="$release_dir/Price-of-Power-macOS.zip"
  local extracted="$release_dir/macos-app"
  local pack="$release_dir/macos-app.pck"
  if ! command -v python3 >/dev/null; then
    printf 'Python 3 is required to verify the macOS export.\n' >&2
    return 1
  fi
  if ! godot --headless --path "$project_dir" --export-release "macOS" "$archive"; then
    printf 'macOS export failed. Check whether macos.zip is installed for this Godot version.\n' >&2
    return 1
  fi
  printf '%s\n' \
    'ЦЕНА ВЛАСТИ — MAC' \
    '' \
    'Распакуйте архив целиком. В нём универсальное приложение для Apple Silicon и Intel.' \
    'Пакет предназначен для локальной проверки и подписан встроенной подписью ad hoc.' \
    'Для публичной загрузки используйте выпуск с подписью Developer ID и нотарификацией Apple.' \
    'Лицензия движка и уведомления о библиотеках приложены в LICENSE-Godot.txt и NOTICE-Godot.txt.' \
    > "$release_dir/README-RU.txt"
  zip -q -j "$archive" "$release_dir/README-RU.txt" "$project_dir/licenses/LICENSE-Godot.txt" "$project_dir/licenses/NOTICE-Godot.txt"
  python3 "$repo_root/scripts/verify_macos_app.py" "$archive" --extract-pack "$pack"
  if [[ "$(uname -s)" == Darwin ]]; then
    unzip -q "$archive" -d "$extracted"
    local apps=("$extracted"/*.app)
    codesign --verify --deep --strict "${apps[0]}"
  fi
  check_launch --main-pack "$pack"
}

publish_files() {
  local filename
  for filename in "$@"; do
    mv "$release_dir/$filename" "$build_dir/$filename"
    printf 'Built %s\n' "$build_dir/$filename"
  done
}

case "${1:-}" in
  --demo)
    build_windows
    build_project_zip
    publish_files Price-of-Power-Windows.zip Price-of-Power-Godot-Project.zip
    ;;
  --windows)
    build_windows
    publish_files Price-of-Power-Windows.zip Price-of-Power.exe Price-of-Power.pck README-RU.txt LICENSE-Godot.txt NOTICE-Godot.txt
    ;;
  --project-zip)
    build_project_zip
    publish_files Price-of-Power-Godot-Project.zip
    ;;
  --macos-pack)
    godot --headless --path "$project_dir" --export-pack "macOS" "$release_dir/Price-of-Power-Mac.pck"
    check_launch --main-pack "$release_dir/Price-of-Power-Mac.pck"
    publish_files Price-of-Power-Mac.pck
    ;;
  --macos)
    build_macos
    publish_files Price-of-Power-macOS.zip
    ;;
  "")
    godot --headless --path "$project_dir" --export-pack "Linux" "$release_dir/price-of-power.pck"
    publish_files price-of-power.pck
    if build_windows; then
      publish_files Price-of-Power-Windows.zip Price-of-Power.exe Price-of-Power.pck README-RU.txt LICENSE-Godot.txt NOTICE-Godot.txt
    else
      printf 'Windows package skipped. Use --windows to require it.\n' >&2
    fi
    ;;
esac
