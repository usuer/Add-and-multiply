extends RefCounted

const NOVEMBER := preload("res://simulation/november_chapter.gd")
const GATE := preload("res://simulation/december_gate.gd")
const HEARING := preload("res://simulation/december_hearing.gd")
const HOUSEHOLDS := preload("res://simulation/december_households.gd")
const GATE_REVIEW := preload("res://simulation/december_gate_review.gd")
const SHELTER := preload("res://simulation/december_shelter.gd")
const WINTER_WATCH := preload("res://simulation/december_winter_watch.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const FACT := "december_chapter"
const TITLE := "Зимний дозор"
const FIRST_CASE := GATE.CASE_ID
const SECOND_CASE := HEARING.CASE_ID
const THIRD_CASE := GATE_REVIEW.CASE_ID
const FINAL_CASE := WINTER_WATCH.CASE_ID
const SHELTER_CASE := SHELTER.CASE_ID
const FINAL_WEEK := 4
const CASES := [FIRST_CASE, SECOND_CASE, HOUSEHOLDS.CASE_ID, THIRD_CASE, SHELTER_CASE, FINAL_CASE]

static func can_begin(state: WorldState) -> bool:
	return state.campaign_outcome.generated and NOVEMBER.week(state) == NOVEMBER.FINAL_WEEK \
		and NOVEMBER.is_complete(state) and not is_started(state)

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
	return "%d-я неделя декабря" % week_number

static func is_complete(state: WorldState) -> bool:
	return bool(_progress(state).get("finished", false))

static func can_continue(state: WorldState) -> bool:
	return week(state) == 2 and is_complete(state) and _records(state).has(SECOND_CASE)

static func continue_month(state: WorldState) -> bool:
	if not can_continue(state):
		return false
	var progress := _progress(state)
	progress["week"] = 3
	progress.erase("finished")
	return true

static func current_case_id(state: WorldState) -> String:
	match week(state):
		1: return FIRST_CASE
		2: return SECOND_CASE
		3: return THIRD_CASE
		FINAL_WEEK: return FINAL_CASE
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
	var visited := not luka_note(state).is_empty()
	if week(state) == 1 and case_id == FIRST_CASE:
		terms = GATE.terms(state, visited)
	elif week(state) == 2:
		match case_id:
			SECOND_CASE: terms = HEARING.terms(state, visited)
			HOUSEHOLDS.CASE_ID: terms = HOUSEHOLDS.terms(state)
	elif week(state) == 3:
		match case_id:
			THIRD_CASE: terms = GATE_REVIEW.terms(state)
			SHELTER_CASE: terms = SHELTER.terms(state)
	elif week(state) == FINAL_WEEK and case_id == FINAL_CASE:
		terms = WINTER_WATCH.terms(state)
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
	var visited := not luka_note(state).is_empty()
	var outcome := ""
	match case_id:
		FIRST_CASE: outcome = GATE.choose(state, choice_id, visited)
		SECOND_CASE: outcome = HEARING.choose(state, choice_id, visited)
		HOUSEHOLDS.CASE_ID: outcome = HOUSEHOLDS.choose(state, choice_id)
		THIRD_CASE: outcome = GATE_REVIEW.choose(state, choice_id)
		SHELTER_CASE: outcome = SHELTER.choose(state, choice_id)
		FINAL_CASE: outcome = WINTER_WATCH.choose(state, choice_id)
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

static func can_visit_temple(state: WorldState) -> bool:
	return week(state) == 1 and not is_complete(state) and state.can_govern() \
		and not _records(state).has(FIRST_CASE) and luka_note(state).is_empty() \
		and state.characters.has("chaplain") and COURT_AUTHORITY.is_present(state, "chaplain")

static func luka_note(state: WorldState) -> String:
	return str(_progress(state).get("luka_note", ""))

static func visit_temple(state: WorldState) -> String:
	if not can_visit_temple(state):
		return ""
	var note := GATE.visit_text(state)
	_progress(state)["luka_note"] = note
	return note

static func can_visit_barracks(state: WorldState) -> bool:
	return week(state) == 3 and not is_complete(state) and state.can_govern() \
		and not _records(state).has(THIRD_CASE) and daren_note(state).is_empty() \
		and state.characters.has("daren") and COURT_AUTHORITY.is_present(state, "daren")

static func daren_note(state: WorldState) -> String:
	return str(_progress(state).get("daren_note", ""))

static func visit_barracks(state: WorldState) -> String:
	if not can_visit_barracks(state):
		return ""
	var note := GATE_REVIEW.visit_text(state)
	_progress(state)["daren_note"] = note
	return note

static func can_advance(state: WorldState) -> bool:
	return not is_complete(state) and _records(state).has(current_case_id(state))

static func advance(state: WorldState) -> bool:
	if not can_advance(state):
		return false
	state.finish_story_week()
	var progress := _progress(state)
	match week(state):
		1:
			GATE.finish(state)
			progress["week"] = 2
		2:
			if case_for(state, HOUSEHOLDS.CASE_ID).has("options"):
				progress["guarantors_missed"] = true
				(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2,
					"Поручители так и не получили ответа о зимнем жилье для северных семей.")
			progress["finished"] = true
		3:
			if case_for(state, SHELTER_CASE).has("options"):
				progress["shelter_missed"] = true
				(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2,
					"Семьи, которым пришлось уйти из сушильни, остались без зимнего жилья.")
			progress["week"] = FINAL_WEEK
		FINAL_WEEK:
			state.finish_story_month("december")
			progress["finished"] = true
	return true

static func round_arrival(state: WorldState) -> String:
	if week(state) < 2:
		return ""
	var receipt: Dictionary = state.facts.get(GATE.FACT, {})
	return str(receipt.get("arrival_text", ""))

static func closing_scene(state: WorldState) -> String:
	if not is_complete(state):
		return ""
	if week(state) == FINAL_WEEK:
		return WINTER_WATCH.closing_scene(state)
	var scene := HEARING.closing_scene(state)
	if _progress(state).get("guarantors_missed", false):
		scene += " У сушильни рабочие расстелили ещё одну кошму. Приезжим опять придётся ночевать там, пока поручителей не запишут."
	return scene

static func _progress(state: WorldState) -> Dictionary:
	return state.facts.get(FACT, {})

static func _records(state: WorldState) -> Dictionary:
	return _progress(state).get("records", {})

static func _indicators(state: WorldState) -> Dictionary:
	return {"Казна": state.state_treasury, "Зерно": int(state.resources.get("grain", 0)),
		"Древесина": int(state.resources.get("wood", 0)), "Порядок": state.public_order, "Здоровье жителей": state.public_health}
