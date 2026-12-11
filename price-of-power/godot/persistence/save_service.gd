class_name CampaignSaveService
extends RefCounted

const SAVE_PATH: String = "user://vertical_slice_save.json"
const AUTOSAVE_PATH: String = "user://vertical_slice_autosave.json"
const SAVE_TIME_KEY := "saved_at_usec"
const BACKUP_SUFFIX := ".bak"
const CLAIM_SUFFIX := ".claim"
const REQUIRED_SECTIONS := ["calendar", "resources", "facts"]
const OPTIONAL_SECTIONS := [
	"grain_crisis", "opening_decision", "opening_followup", "story_timeline", "conversations",
	"campaign_outcome", "council", "policies", "justice", "diplomacy", "development", "army", "guide",
	"technology", "population", "period_report", "characters", "factions"
]
const NESTED_DICTIONARIES := {
	"army": ["pending_orders"],
	"conversations": ["discussed", "last_topics", "last_decision_cases", "met_people"],
	"council": ["appointments"],
	"development": ["levels"],
	"diplomacy": ["relations", "intelligence", "coerced_discount"],
	"policies": ["active"]
}
const NESTED_RECORD_MAPS := {
	"army": ["friendly", "enemy"],
	"conversations": ["decisions"],
	"development": ["active_projects"],
	"justice": ["resolved_cases"],
	"story_timeline": ["resolved"]
}
const NESTED_RECORD_LISTS := {
	"army": ["battle_log"],
	"campaign_outcome": ["obligations"],
	"council": ["appointment_history"],
	"development": ["completed_history"],
	"diplomacy": ["action_history"],
	"policies": ["history"],
	"population": ["history"],
	"story_timeline": ["reports"]
}
const NESTED_STRING_LISTS := {
	"campaign_outcome": ["summary_lines"],
	"grain_crisis": ["findings"],
	"justice": ["informants"],
	"opening_decision": ["reaction_snapshot"],
	"opening_followup": ["response_ids"],
	"technology": ["unlocked"]
}
static var _owned_claims: Dictionary[String, bool] = {}

static func save_campaign(state: WorldState, path: String = SAVE_PATH, keep_backup: bool = true) -> Error:
	var temporary_path := "%s.%d.tmp" % [path, OS.get_process_id()]
	var data := state.to_data()
	data[SAVE_TIME_KEY] = str(int(Time.get_unix_time_from_system() * 1000000.0))
	var write_error := _write_staged_save(temporary_path, data)
	if write_error != OK:
		return write_error
	if keep_backup:
		var previous := _read_save(path)
		if not previous.is_empty():
			# Preserve the date of legacy writes when copying them into the backup.
			previous[SAVE_TIME_KEY] = str(_save_time(previous, path))
			var backup_path := path + BACKUP_SUFFIX
			var backup_temporary := "%s.%d.tmp" % [backup_path, OS.get_process_id()]
			var backup_error := _write_staged_save(backup_temporary, previous)
			if backup_error == OK:
				backup_error = _commit_staged_save(backup_temporary, backup_path)
			if backup_error != OK:
				DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))
				return backup_error
	return _commit_staged_save(temporary_path, path)

static func _write_staged_save(path: String, data: Dictionary) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(data, "\t"))
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	return write_error

static func _commit_staged_save(staged_path: String, path: String) -> Error:
	var staged_absolute := ProjectSettings.globalize_path(staged_path)
	var rename_error := DirAccess.rename_absolute(staged_absolute, ProjectSettings.globalize_path(path))
	if rename_error != OK:
		DirAccess.remove_absolute(staged_absolute)
	return rename_error

static func campaign_paths(save_path: String, autosave_path: String, campaign: int) -> Dictionary:
	return {"manual": _campaign_path(save_path, campaign), "auto": _campaign_path(autosave_path, campaign)}

static func _campaign_path(path: String, campaign: int) -> String:
	if campaign <= 1:
		return path
	var extension := path.get_extension()
	return "%s_%d%s" % [path.get_basename(), campaign, "." + extension if not extension.is_empty() else ""]

static func campaign_ids(save_path: String, autosave_path: String) -> Array[int]:
	return _campaign_ids(save_path, autosave_path, false)

static func _campaign_ids(save_path: String, autosave_path: String, include_claims: bool) -> Array[int]:
	var occupied := {}
	for path: String in [save_path, autosave_path]:
		if path.is_empty():
			continue
		var parent := path.get_base_dir()
		var directory := DirAccess.open(parent if not parent.is_empty() else ".")
		if directory == null:
			continue
		var base_name := path.get_file()
		var files := directory.get_files()
		files.append_array(directory.get_directories())
		for file_name: String in files:
			var is_claim := file_name.ends_with(CLAIM_SUFFIX)
			if is_claim and not include_claims:
				continue
			var name := file_name.trim_suffix(CLAIM_SUFFIX if is_claim else BACKUP_SUFFIX)
			var campaign := _campaign_id(name, base_name)
			if campaign > 0:
				occupied[campaign] = true
	var result: Array[int] = []
	result.assign(occupied.keys())
	result.sort()
	return result

static func _campaign_id(file_name: String, base_name: String) -> int:
	if file_name == base_name:
		return 1
	if file_name.get_extension() != base_name.get_extension():
		return 0
	var stem := base_name.get_basename() + "_"
	var candidate := file_name.get_basename()
	if not candidate.begins_with(stem):
		return 0
	var number := candidate.trim_prefix(stem)
	if not number.is_valid_int():
		return 0
	var campaign := int(number)
	return campaign if campaign > 1 and str(campaign) == number else 0

static func next_campaign_id(save_path: String, autosave_path: String) -> int:
	var ids := _campaign_ids(save_path, autosave_path, true)
	if ids.is_empty():
		return 1
	if ids.back() < 9223372036854775807:
		return ids.back() + 1
	var vacant := 1
	for campaign: int in ids:
		if campaign != vacant:
			break
		vacant += 1
	return vacant

static func reserve_campaign_id(save_path: String, autosave_path: String) -> int:
	if save_path.is_empty() or autosave_path.is_empty():
		return 0
	while true:
		var campaign := next_campaign_id(save_path, autosave_path)
		var claim := _claim_path(save_path, campaign)
		var error := DirAccess.make_dir_absolute(claim)
		if error != OK:
			if error == ERR_ALREADY_EXISTS or _path_exists(claim):
				continue
			return 0
		var paths := campaign_paths(save_path, autosave_path, campaign)
		if _save_path_occupied(paths["manual"]) or _save_path_occupied(paths["auto"]):
			# A writer may have committed the campaign between the scan and the claim.
			DirAccess.remove_absolute(claim)
			continue
		_owned_claims[claim] = true
		return campaign
	return 0

static func release_campaign_id(save_path: String, campaign: int) -> void:
	if campaign < 1:
		return
	var claim := _claim_path(save_path, campaign)
	if _owned_claims.has(claim) and DirAccess.remove_absolute(claim) == OK:
		_owned_claims.erase(claim)

static func _claim_path(save_path: String, campaign: int) -> String:
	return ProjectSettings.globalize_path(_campaign_path(save_path, campaign) + CLAIM_SUFFIX).simplify_path()

static func _save_path_occupied(path: String) -> bool:
	return _path_exists(path) or _path_exists(path + BACKUP_SUFFIX)

static func _path_exists(path: String) -> bool:
	return FileAccess.file_exists(path) or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(path))

static func get_record(path: String) -> Dictionary:
	var result := {"state": null, "path": path, "timestamp": 0, "recovered": false, "exists": false}
	if path.is_empty():
		return result
	var data := _read_save(path)
	var source := path
	if data.is_empty():
		source = path + BACKUP_SUFFIX
		data = _read_save(source)
		result["recovered"] = not data.is_empty()
	if data.is_empty():
		result["exists"] = _save_path_occupied(path)
		return result
	result["exists"] = true
	result["timestamp"] = _save_time(data, source)
	result["state"] = WorldState.from_data(data)
	return result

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
	if not _is_record_list(data.get("consequence_log")) or not _is_record_list(data.get("period_archive", [])):
		return false
	return _has_nested_data(data) and _has_battle_data(data.get("army", {})) and _has_city_data(data["facts"])

static func _has_nested_data(data: Dictionary) -> bool:
	# Validate typed containers before WorldState constructs its component resources.
	for section: String in NESTED_DICTIONARIES:
		for field: String in NESTED_DICTIONARIES[section]:
			if not data.get(section, {}).get(field, {}) is Dictionary:
				return false
	for section: String in NESTED_RECORD_MAPS:
		for field: String in NESTED_RECORD_MAPS[section]:
			var records: Variant = data.get(section, {}).get(field, {})
			if not records is Dictionary or not _is_record_list(records.values()):
				return false
	for section: String in NESTED_RECORD_LISTS:
		for field: String in NESTED_RECORD_LISTS[section]:
			if not _is_record_list(data.get(section, {}).get(field, [])):
				return false
	for section: String in NESTED_STRING_LISTS:
		for field: String in NESTED_STRING_LISTS[section]:
			if not _is_string_list(data.get(section, {}).get(field, [])):
				return false
	for section: String in ["characters", "factions"]:
		var memory_key := "memories" if section == "characters" else "known_reasons"
		for entry: Variant in data.get(section, {}).values():
			if not entry is Dictionary or not _is_record_list(entry.get(memory_key, [])):
				return false
	return true

static func _has_battle_data(army: Dictionary) -> bool:
	var status: Variant = army.get("status", ArmyState.BattleStatus.NONE)
	if not _is_number(status):
		return false
	if int(status) != ArmyState.BattleStatus.NONE:
		if not army.get("friendly", {}).has_all(ArmyState.UNIT_NAMES.keys()) \
				or not army.get("enemy", {}).has_all(ArmyState.ENEMY_TARGET_ORDER):
			return false
		for unit: Dictionary in army["friendly"].values():
			for field: String in ["count", "morale", "fatigue", "depth"]:
				if not _is_number(unit.get(field)):
					return false
		for unit: Dictionary in army["enemy"].values():
			if not _is_number(unit.get("count")) or not _is_number(unit.get("morale")):
				return false
	for record: Dictionary in army.get("battle_log", []):
		if not _is_number(record.get("turn")):
			return false
		for field: String in ["friendly_losses", "enemy_losses"]:
			if not _is_number_map(record.get(field)):
				return false
		for field: String in ["orders", "order_targets", "movements"]:
			if not record.get(field, {}) is Dictionary:
				return false
	return true

static func _has_city_data(facts: Dictionary) -> bool:
	for key: String in facts:
		if key.ends_with("_chapter") and not facts[key] is Dictionary:
			return false
	var history: Variant = facts.get("city_economy_reports", {})
	if not history is Dictionary or not _is_record_list(history.values()):
		return false
	for report: Dictionary in history.values():
		for field: String in ["gold_before", "gold_after", "gold_unpaid", "grain_before", "grain_after", "grain_unissued"]:
			if report.has(field) and not _is_number(report[field]):
				return false
		for field: String in ["gold_sources", "grain_sources"]:
			if not _is_number_map(report.get(field, {})):
				return false
	return true

static func _is_number_map(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	for amount: Variant in value.values():
		if not _is_number(amount):
			return false
	return true

static func _is_string_list(value: Variant) -> bool:
	if not value is Array:
		return false
	for element: Variant in value:
		if not element is String:
			return false
	return true

static func _is_number(value: Variant) -> bool:
	return value is int or (value is float and is_finite(value))

static func _is_record_list(value: Variant) -> bool:
	if not value is Array:
		return false
	for record: Variant in value:
		if not record is Dictionary:
			return false
	return true

