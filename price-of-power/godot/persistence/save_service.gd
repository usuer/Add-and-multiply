class_name CampaignSaveService
extends RefCounted

const SAVE_PATH: String = "user://vertical_slice_save.json"
const AUTOSAVE_PATH: String = "user://vertical_slice_autosave.json"
const SAVE_TIME_KEY := "saved_at_usec"
const REQUIRED_SECTIONS := ["calendar", "resources", "facts"]
const OPTIONAL_SECTIONS := [
	"grain_crisis", "opening_decision", "opening_followup", "story_timeline", "conversations",
	"campaign_outcome", "council", "policies", "justice", "diplomacy", "development", "army", "guide",
	"technology", "population", "period_report", "characters", "factions"
]

static func save_campaign(state: WorldState, path: String = SAVE_PATH) -> Error:
	var temporary_path := "%s.%d.tmp" % [path, OS.get_process_id()]
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	var data := state.to_data()
	data[SAVE_TIME_KEY] = str(int(Time.get_unix_time_from_system() * 1000000.0))
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	var temporary_absolute := ProjectSettings.globalize_path(temporary_path)
	if write_error != OK:
		DirAccess.remove_absolute(temporary_absolute)
		return write_error
	var rename_error := DirAccess.rename_absolute(temporary_absolute, ProjectSettings.globalize_path(path))
	if rename_error != OK:
		DirAccess.remove_absolute(temporary_absolute)
	return rename_error

static func load_campaign(path: String = SAVE_PATH) -> WorldState:
	var data := _read_save(path)
	return null if data.is_empty() else WorldState.from_data(data)

static func load_latest(save_path: String = SAVE_PATH, autosave_path: String = AUTOSAVE_PATH) -> WorldState:
	var latest := _latest_slot(save_path, autosave_path)
	return null if latest.is_empty() else WorldState.from_data(latest["data"])

static func latest_save_path(save_path: String = SAVE_PATH, autosave_path: String = AUTOSAVE_PATH) -> String:
	return str(_latest_slot(save_path, autosave_path).get("path", ""))

static func _latest_slot(save_path: String, autosave_path: String) -> Dictionary:
	var manual := _read_save(save_path)
	var automatic := _read_save(autosave_path)
	if not automatic.is_empty():
		if manual.is_empty() or _save_time(automatic, autosave_path) > _save_time(manual, save_path):
			return {"path": autosave_path, "data": automatic}
	return {} if manual.is_empty() else {"path": save_path, "data": manual}

static func _save_time(data: Dictionary, path: String) -> int:
	var timestamp: Variant = data.get(SAVE_TIME_KEY)
	var recorded := 0
	if timestamp is String and timestamp.is_valid_int():
		recorded = int(timestamp)
	elif _is_number(timestamp):
		recorded = int(timestamp)
	return recorded if recorded > 0 else FileAccess.get_modified_time(path) * 1000000

static func _read_save(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser := JSON.new()
	var parse_error := parser.parse(file.get_as_text())
	file.close()
	if parse_error != OK or not parser.data is Dictionary:
		return {}
	var data := parser.data as Dictionary
	return data if _has_campaign_data(data) else {}

static func _has_campaign_data(data: Dictionary) -> bool:
	var version: Variant = data.get("version")
	if not _is_number(version) or float(version) != WorldState.SAVE_VERSION:
		return false
	# Campaigns from the first save format contain these fields. Newer sections remain optional.
	if not data.get("seed") is String or not _is_number(data.get("state_treasury")) \
			or not _is_number(data.get("family_treasury")) or not _is_number(data.get("ruler_fatigue")):
		return false
	for key: String in REQUIRED_SECTIONS:
		if not data.get(key) is Dictionary:
			return false
	for key: String in OPTIONAL_SECTIONS:
		if not data.get(key, {}) is Dictionary:
			return false
	var calendar: Dictionary = data["calendar"]
	for key: String in ["year", "month_index", "period", "cycle"]:
		if not _is_number(calendar.get(key)):
			return false
	if not _is_number(data["resources"].get("grain")):
		return false
	return _is_record_list(data.get("consequence_log")) and _is_record_list(data.get("period_archive", [])) \
		and _is_record_list(data.get("characters", {}).values()) and _is_record_list(data.get("factions", {}).values())

static func _is_number(value: Variant) -> bool:
	return value is int or (value is float and is_finite(value))

static func _is_record_list(value: Variant) -> bool:
	if not value is Array:
		return false
	for record: Variant in value:
		if not record is Dictionary:
			return false
	return true

