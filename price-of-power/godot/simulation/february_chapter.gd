extends RefCounted

const JANUARY := preload("res://simulation/january_chapter.gd")
const TRIAL := preload("res://simulation/february_trial.gd")
const WEIGHTS := preload("res://simulation/february_weights.gd")
const MARKET := preload("res://simulation/february_market.gd")
const CHARTER := preload("res://simulation/february_charter.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const FACT := "february_chapter"
const TITLE := "Зимний торг"
const FIRST_CASE := TRIAL.CASE_ID
const SECOND_CASE := WEIGHTS.CASE_ID
const THIRD_CASE := MARKET.CASE_ID
const FINAL_CASE := CHARTER.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, THIRD_CASE, FINAL_CASE]
const RULES := {FIRST_CASE: TRIAL, SECOND_CASE: WEIGHTS, THIRD_CASE: MARKET, FINAL_CASE: CHARTER}
const FINAL_WEEK := 4

static func can_begin(state: WorldState) -> bool:
	return not is_started(state) and JANUARY.week(state) == JANUARY.FINAL_WEEK and JANUARY.is_complete(state) \
		and not TRIAL.terms(state).is_empty()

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
	return "%d-я неделя февраля" % week_number

static func year(state: WorldState) -> int:
	return JANUARY.year(state)

static func is_complete(state: WorldState) -> bool:
	return bool(_progress(state).get("finished", false))

static func current_case_id(state: WorldState) -> String:
	var index := week(state) - 1
	return CASES[index] if index >= 0 and index < CASES.size() else ""

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for case_id: String in CASES:
		var entry := case_for(state, case_id)
		if not entry.is_empty():
			result.append(entry)
	return result

static func case_for(state: WorldState, case_id: String) -> Dictionary:
	var record: Dictionary = _records(state).get(case_id, {})
	if not record.is_empty():
		return {"id": case_id, "title": record["title"], "record": record}
	if is_complete(state) or case_id.is_empty() or case_id != current_case_id(state):
		return {}
	var rules: GDScript = RULES[case_id]
	var terms: Dictionary = rules.terms(state)
	if not terms.is_empty():
		terms["id"] = case_id
	return terms

static func choose(state: WorldState, case_id: String, choice_id: String) -> String:
	var entry := case_for(state, case_id)
	var option: Dictionary = entry.get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var before := _indicators(state)
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var rules: GDScript = RULES[case_id]
	var outcome: String = rules.choose(state, choice_id)
	if outcome.is_empty():
		return ""
	var records := _records(state)
	records[case_id] = {
		"title": entry["title"], "choice": choice_id, "choice_title": option["title"], "outcome": outcome,
		"cycle": state.calendar.cycle, "week": week(state), "sequence": records.size(),
		"changes": _changes_since(state, before), "reactions": POLITICAL_BRIEF.reactions_since(state, reactions_before)
	}
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": FACT, "week": week(state), "case": case_id, "choice": choice_id})
	return outcome

static func can_visit_granary(state: WorldState) -> bool:
	return week(state) == 2 and not is_complete(state) and not _records(state).has(SECOND_CASE) \
		and state.can_govern() and marta_note(state).is_empty() and state.characters.has("granary_keeper") \
		and COURT_AUTHORITY.is_present(state, "granary_keeper")

static func marta_note(state: WorldState) -> String:
	return str(_progress(state).get("marta_note", ""))

static func visit_granary(state: WorldState) -> String:
	if not can_visit_granary(state):
		return ""
	var note := WEIGHTS.visit_text(state)
	_progress(state)["marta_note"] = note
	return note

static func can_advance(state: WorldState) -> bool:
	return not is_complete(state) and _records(state).has(current_case_id(state))

static func advance(state: WorldState) -> bool:
	if not can_advance(state):
		return false
	state.finish_story_week()
	var progress := _progress(state)
	var current_week := week(state)
	if current_week == 1:
		var before := _indicators(state)
		TRIAL.finish(state)
		progress["trial_changes"] = _changes_since(state, before)
	if current_week == FINAL_WEEK:
		state.finish_story_month("february")
		progress["finished"] = true
	else:
		progress["week"] = current_week + 1
	return true

static func arrival(state: WorldState) -> String:
	return TRIAL.arrival(state) if week(state) >= 2 else ""

static func trial_changes(state: WorldState) -> Array:
	return _progress(state).get("trial_changes", [])

static func closing_scene(state: WorldState) -> String:
	return CHARTER.closing_scene(state) if is_complete(state) else ""

static func _progress(state: WorldState) -> Dictionary:
	return state.facts.get(FACT, {})

static func _records(state: WorldState) -> Dictionary:
	return _progress(state).get("records", {})

static func _changes_since(state: WorldState, before: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var after := _indicators(state)
	for label: String in before:
		if before[label] != after[label]:
			result.append({"label": label, "before": before[label], "after": after[label]})
	return result

static func _indicators(state: WorldState) -> Dictionary:
	return {"Казна": state.state_treasury, "Зерно": int(state.resources.get("grain", 0)),
		"Древесина": int(state.resources.get("wood", 0)), "Порядок": state.public_order, "Здоровье жителей": state.public_health}
