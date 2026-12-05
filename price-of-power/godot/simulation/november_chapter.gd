extends RefCounted

const OCTOBER := preload("res://simulation/october_chapter.gd")
const FROST := preload("res://simulation/november_frost.gd")
const WATCH := preload("res://simulation/november_watch.gd")
const HOUSEHOLDS := preload("res://simulation/november_households.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const FACT := "november_chapter"
const TITLE := "Первые морозы"
const FIRST_CASE := FROST.CASE_ID
const SECOND_CASE := WATCH.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, HOUSEHOLDS.CASE_ID]

static func can_begin(state: WorldState) -> bool:
	return state.campaign_outcome.generated and OCTOBER.week(state) == OCTOBER.FINAL_WEEK \
		and OCTOBER.is_complete(state) and not is_started(state)

static func begin(state: WorldState) -> bool:
	if not can_begin(state):
		return false
	state.facts[FACT] = {"week": 1, "records": {}}
	return true

static func is_started(state: WorldState) -> bool:
	return state.facts.has(FACT)

static func week(state: WorldState) -> int:
	return int(_progress(state).get("week", 0))

static func date_caption(state: WorldState) -> String:
	return caption_for_week(week(state))

static func caption_for_week(week_number: int) -> String:
	return "%d-я неделя ноября" % week_number

static func is_complete(state: WorldState) -> bool:
	return bool(_progress(state).get("finished", false))

static func current_case_id(state: WorldState) -> String:
	match week(state):
		1: return FIRST_CASE
		2: return SECOND_CASE
	return ""

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for case_id: String in CASES:
		var entry := case_for(state, case_id)
		if not entry.is_empty():
			result.append(entry)
	return result

static func case_for(state: WorldState, case_id: String) -> Dictionary:
	var records := _records(state)
	var record: Dictionary = records.get(case_id, {})
	if not record.is_empty():
		return {"id": case_id, "title": record["title"], "record": record}
	if is_complete(state):
		return {}
	var terms: Dictionary = {}
	var visited := not lada_note(state).is_empty()
	if week(state) == 1 and case_id == FIRST_CASE:
		terms = FROST.terms(state, visited)
	elif week(state) == 2:
		match case_id:
			SECOND_CASE: terms = WATCH.terms(state, visited)
			HOUSEHOLDS.CASE_ID: terms = HOUSEHOLDS.terms(state)
	if not terms.is_empty():
		terms["id"] = case_id
	return terms

static func choose(state: WorldState, case_id: String, choice_id: String) -> String:
	var entry := case_for(state, case_id)
	var option: Dictionary = entry.get("options", {}).get(choice_id, {})
	if option.is_empty() or not option.get("enabled", true):
		return ""
	var before := _indicators(state)
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var visited := not lada_note(state).is_empty()
	var outcome := ""
	match case_id:
		FIRST_CASE: outcome = FROST.choose(state, choice_id, visited)
		SECOND_CASE: outcome = WATCH.choose(state, choice_id, visited)
		HOUSEHOLDS.CASE_ID: outcome = HOUSEHOLDS.choose(state, choice_id)
	if outcome.is_empty():
		return ""
	var changes: Array[Dictionary] = []
	var after := _indicators(state)
	for label: String in before:
		if before[label] != after[label]:
			changes.append({"label": label, "before": before[label], "after": after[label]})
	var records := _records(state)
	records[case_id] = {
		"title": entry["title"], "choice": choice_id, "choice_title": option["title"], "outcome": outcome,
		"cycle": state.calendar.cycle, "week": week(state), "sequence": records.size(), "changes": changes,
		"reactions": POLITICAL_BRIEF.reactions_since(state, reactions_before)
	}
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": FACT, "week": week(state), "case": case_id, "choice": choice_id})
	return outcome

static func can_visit_castle(state: WorldState) -> bool:
	return week(state) == 1 and not is_complete(state) and state.can_govern() \
		and not _records(state).has(FIRST_CASE) and lada_note(state).is_empty() \
		and COURT_AUTHORITY.is_present(state, "sister")

static func lada_note(state: WorldState) -> String:
	return str(_progress(state).get("lada_note", ""))

static func visit_castle(state: WorldState) -> String:
	if not can_visit_castle(state):
		return ""
	var note := FROST.visit_text(state)
	_progress(state)["lada_note"] = note
	return note

static func can_advance(state: WorldState) -> bool:
	return not is_complete(state) and _records(state).has(current_case_id(state))

static func advance(state: WorldState) -> bool:
	if not can_advance(state):
		return false
	var progress := _progress(state)
	if week(state) == 1:
		FROST.finish(state)
		progress["week"] = 2
	else:
		if case_for(state, HOUSEHOLDS.CASE_ID).has("options"):
			progress["households_missed"] = true
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2,
				"Семьи с северной дороги не дождались ответа о зимнем жилье.")
		progress["finished"] = true
	return true

static func frost_arrival(state: WorldState) -> String:
	if week(state) < 2:
		return ""
	var receipt: Dictionary = state.facts.get(FROST.FACT, {})
	return str(receipt.get("arrival_text", ""))

static func closing_scene(state: WorldState) -> String:
	if not is_complete(state):
		return ""
	var scene := WATCH.closing_scene(state)
	if _progress(state).get("households_missed", false):
		scene += " У северной заставы семьи так и не узнали, где будут ночевать, когда придут сильные морозы."
	return scene

static func _progress(state: WorldState) -> Dictionary:
	return state.facts.get(FACT, {})

static func _records(state: WorldState) -> Dictionary:
	return _progress(state).get("records", {})

static func _indicators(state: WorldState) -> Dictionary:
	return {"Казна": state.state_treasury, "Зерно": int(state.resources.get("grain", 0)),
		"Древесина": int(state.resources.get("wood", 0)), "Порядок": state.public_order, "Здоровье жителей": state.public_health}
