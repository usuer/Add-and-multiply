extends RefCounted

const AUTUMN_COUNCIL := preload("res://simulation/autumn_council.gd")
const CONVOY := preload("res://simulation/october_convoy.gd")
const MILL := preload("res://simulation/october_mill.gd")
const SHELTER := preload("res://simulation/october_shelter.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const FACT := "october_chapter"
const TITLE := "Октябрьская переправа"
const FIRST_CASE := CONVOY.FIRST_CASE
const LAST_CASE := CONVOY.LAST_CASE
const CASES := [FIRST_CASE, MILL.CASE_ID, LAST_CASE, SHELTER.CASE_ID]

static func can_begin(state: WorldState) -> bool:
	return state.calendar.is_demo_complete() and state.campaign_outcome.generated \
		and not is_started(state) and not AUTUMN_COUNCIL.has_pending_business(state)

static func begin(state: WorldState) -> bool:
	if not can_begin(state):
		return false
	state.facts[FACT] = {"week": 1, "records": {}}
	return true

static func is_started(state: WorldState) -> bool:
	return state.facts.has(FACT)

static func is_complete(state: WorldState) -> bool:
	return bool(_progress(state).get("finished", false))

static func week(state: WorldState) -> int:
	return int(_progress(state).get("week", 0))

static func date_caption(state: WorldState) -> String:
	return caption_for_week(week(state))

static func caption_for_week(week_number: int) -> String:
	return "%d-я неделя октября" % week_number

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for case_id: String in CASES:
		var entry := case_for(state, case_id)
		if not entry.is_empty():
			result.append(entry)
	return result

static func case_for(state: WorldState, case_id: String) -> Dictionary:
	var progress := _progress(state)
	var records: Dictionary = progress.get("records", {})
	var record: Dictionary = records.get(case_id, {})
	if not record.is_empty():
		return {"id": case_id, "title": record["title"], "record": record}
	if is_complete(state):
		return {}
	var current_week := week(state)
	var terms: Dictionary = {}
	var first_decision: Dictionary = records.get(FIRST_CASE, {})
	match case_id:
		FIRST_CASE:
			if current_week == 1:
				terms = CONVOY.terms(state, case_id, {}, not granary_note(state).is_empty())
		MILL.CASE_ID:
			if current_week == 1:
				terms = MILL.terms(state)
		LAST_CASE:
			if current_week == 2 and not first_decision.is_empty():
				terms = CONVOY.terms(state, case_id, first_decision, not granary_note(state).is_empty())
		SHELTER.CASE_ID:
			if current_week == 2:
				terms = SHELTER.terms(state)
	if not terms.is_empty():
		terms["id"] = case_id
	return terms

static func choose(state: WorldState, case_id: String, choice_id: String) -> String:
	var entry := case_for(state, case_id)
	var option: Dictionary = entry.get("options", {}).get(choice_id, {})
	if option.is_empty() or not option.get("enabled", true):
		return ""
	var progress := _progress(state)
	var records: Dictionary = progress["records"]
	var balances := _balances(state)
	var earlier_reactions := POLITICAL_BRIEF.reaction_counts(state)
	var outcome := ""
	match case_id:
		MILL.CASE_ID:
			outcome = MILL.choose(state, choice_id)
		SHELTER.CASE_ID:
			outcome = SHELTER.choose(state, choice_id)
		_:
			outcome = CONVOY.choose(state, case_id, choice_id, records.get(FIRST_CASE, {}), not granary_note(state).is_empty())
	if outcome.is_empty():
		return ""
	records[case_id] = {
		"title": entry["title"], "choice": choice_id, "choice_title": option["title"], "outcome": outcome,
		"cycle": state.calendar.cycle, "week": week(state), "sequence": records.size(), "changes": _changes(balances, _balances(state)),
		"reactions": POLITICAL_BRIEF.reactions_since(state, earlier_reactions)
	}
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": FACT, "week": week(state), "case": case_id, "choice": choice_id})
	return outcome

static func can_visit_granary(state: WorldState) -> bool:
	return week(state) == 1 and state.can_govern() and not is_complete(state) and not _records(state).has(FIRST_CASE) \
		and granary_note(state).is_empty() and COURT_AUTHORITY.is_present(state, "granary_keeper")

static func granary_note(state: WorldState) -> String:
	return str(_progress(state).get("granary_note", ""))

static func visit_granary(state: WorldState) -> String:
	if not can_visit_granary(state):
		return ""
	var note := CONVOY.visit_text(state)
	_progress(state)["granary_note"] = note
	return note

static func can_advance(state: WorldState) -> bool:
	if not is_started(state) or is_complete(state):
		return false
	var case_id := FIRST_CASE if week(state) == 1 else LAST_CASE
	return _records(state).has(case_id)

static func advance(state: WorldState) -> bool:
	if not can_advance(state):
		return false
	var progress := _progress(state)
	if week(state) == 1:
		if case_for(state, MILL.CASE_ID).has("options"):
			progress["mill_missed"] = true
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -3,
				"Мельник и его работники так и не получили ответа по просроченному счёту.")
		progress["week"] = 2
	else:
		if case_for(state, SHELTER.CASE_ID).has("options"):
			progress["shelter_missed"] = true
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -2,
				"Люди у северных ворот остались со старыми пропусками и без нового распоряжения о ночлеге.")
		progress["finished"] = true
	return true

static func missed_requests(state: WorldState) -> Array[String]:
	var result: Array[String] = []
	var progress := _progress(state)
	if progress.get("mill_missed", false):
		result.append("Мельник ушёл с работниками без ответа. На следующем торге он собирается прочесть расписку при старшинах.")
	if progress.get("shelter_missed", false):
		result.append("Срок пропусков так и не продлили. Лада пошла просить караул пропустить к лекарю мальчика, которому нужна перевязка.")
	return result

static func closing_scene(state: WorldState) -> String:
	if not is_complete(state):
		return ""
	var records := _records(state)
	return CONVOY.closing_scene(records.get(FIRST_CASE, {}), records.get(LAST_CASE, {}))

static func _progress(state: WorldState) -> Dictionary:
	return state.facts.get(FACT, {})

static func _records(state: WorldState) -> Dictionary:
	return _progress(state).get("records", {})

static func _balances(state: WorldState) -> Dictionary:
	return {
		"Казна": state.state_treasury, "Зерно": int(state.resources.get("grain", 0)),
		"Древесина": int(state.resources.get("wood", 0)), "Порядок": state.public_order, "Здоровье жителей": state.public_health
	}

static func _changes(before: Dictionary, after: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for label: String in before:
		if before[label] != after[label]:
			result.append({"label": label, "before": before[label], "after": after[label]})
	return result
