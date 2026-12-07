extends RefCounted

const DECEMBER := preload("res://simulation/december_chapter.gd")
const SUPPLY := preload("res://simulation/january_supply.gd")
const TOLL := preload("res://simulation/january_toll.gd")
const BAKERY := preload("res://simulation/january_bakery.gd")
const SHELTER := preload("res://simulation/january_shelter.gd")
const PAYDAY := preload("res://simulation/january_payday.gd")
const MARKET_CLOSE := preload("res://simulation/january_market_close.gd")
const LATE_SHELTER := preload("res://simulation/january_housing_close.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const FACT := "january_chapter"
const TITLE := "Первый мороз нового года"
const FIRST_CASE := SUPPLY.CASE_ID
const TOLL_CASE := TOLL.CASE_ID
const FINAL_CASE := BAKERY.CASE_ID
const SHELTER_CASE := SHELTER.CASE_ID
const THIRD_CASE := PAYDAY.CASE_ID
const LAST_CASE := MARKET_CLOSE.CASE_ID
const LATE_SHELTER_CASE := LATE_SHELTER.CASE_ID
const FINAL_WEEK := 4
const CASES_BY_WEEK := [[FIRST_CASE, TOLL_CASE], [FINAL_CASE, SHELTER_CASE], [THIRD_CASE], [LAST_CASE, LATE_SHELTER_CASE]]
const CASE_RULES := {
	FIRST_CASE: SUPPLY, TOLL_CASE: TOLL, FINAL_CASE: BAKERY, SHELTER_CASE: SHELTER,
	THIRD_CASE: PAYDAY, LAST_CASE: MARKET_CLOSE, LATE_SHELTER_CASE: LATE_SHELTER
}

static func can_begin(state: WorldState) -> bool:
	return not is_started(state) and DECEMBER.is_complete(state) and DECEMBER.week(state) == DECEMBER.FINAL_WEEK \
		and not SUPPLY.opening_scene(state).is_empty()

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
	return "%d-я неделя января" % week_number

static func year(state: WorldState) -> int:
	return state.calendar.year + 1

static func is_complete(state: WorldState) -> bool:
	return bool(_progress(state).get("finished", false))

static func can_continue(state: WorldState) -> bool:
	return week(state) == 2 and is_complete(state) and _records(state).has(FINAL_CASE)

static func continue_month(state: WorldState) -> bool:
	if not can_continue(state):
		return false
	var progress := _progress(state)
	progress["week"] = 3
	progress.erase("finished")
	return true

static func current_case_id(state: WorldState) -> String:
	var cases := _week_cases(state)
	return str(cases[0]) if not cases.is_empty() else ""

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for case_id: String in CASE_RULES:
		var entry := case_for(state, case_id)
		if not entry.is_empty():
			result.append(entry)
	return result

static func case_for(state: WorldState, case_id: String) -> Dictionary:
	var record: Dictionary = _records(state).get(case_id, {})
	if not record.is_empty():
		return {"id": case_id, "title": record["title"], "record": record}
	if case_id not in _week_cases(state) or is_complete(state):
		return {}
	var rules: GDScript = CASE_RULES[case_id]
	var terms: Dictionary = rules.terms(state)
	if not terms.is_empty():
		terms["id"] = case_id
	return terms

static func choose(state: WorldState, case_id: String, choice_id: String) -> String:
	var entry := case_for(state, case_id)
	var option: Dictionary = entry.get("options", {}).get(choice_id, {})
	if option.is_empty() or not option.get("enabled", false):
		return ""
	var before := _indicators(state)
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var rules: GDScript = CASE_RULES[case_id]
	var outcome: String = rules.choose(state, choice_id)
	if outcome.is_empty():
		return ""
	var changes := _changes_since(state, before)
	var records := _records(state)
	records[case_id] = {
		"title": entry["title"], "choice": choice_id, "choice_title": option["title"], "outcome": outcome,
		"cycle": state.calendar.cycle, "week": week(state), "sequence": records.size(), "changes": changes,
		"reactions": POLITICAL_BRIEF.reactions_since(state, reactions_before)
	}
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": FACT, "week": week(state), "case": case_id, "choice": choice_id})
	return outcome

static func can_visit_market(state: WorldState) -> bool:
	return week(state) == 3 and not is_complete(state) and state.can_govern() \
		and not _records(state).has(THIRD_CASE) and miron_note(state).is_empty() \
		and state.characters.has("miron") and COURT_AUTHORITY.is_present(state, "miron")

static func miron_note(state: WorldState) -> String:
	return str(_progress(state).get("miron_note", ""))

static func visit_market(state: WorldState) -> String:
	if not can_visit_market(state):
		return ""
	var note := PAYDAY.visit_text(state)
	_progress(state)["miron_note"] = note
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
			if case_for(state, TOLL_CASE).has("options"):
				progress["toll_missed"] = true
				_react_rural(state, -1, "Женщина ушла из канцелярии без ответа по жалобе на плату у ворот.")
			var before := _indicators(state)
			SUPPLY.finish(state)
			progress["delivery_changes"] = _changes_since(state, before)
			progress["week"] = 2
		2:
			if case_for(state, SHELTER_CASE).has("options"):
				progress["shelter_missed"] = true
				_react_rural(state, -2, "Северные семьи снова не получили решения о зимнем жилье.")
			progress["finished"] = true
		3:
			var before := _indicators(state)
			PAYDAY.finish(state)
			progress["payday_changes"] = _changes_since(state, before)
			progress["week"] = FINAL_WEEK
		FINAL_WEEK:
			if case_for(state, LATE_SHELTER_CASE).has("options"):
				progress["late_housing_missed"] = true
				_react_rural(state, -2, "Семьи снова встретили конец месяца без зимнего адреса.")
			state.finish_story_month("january")
			progress["finished"] = true
	return true

static func arrival(state: WorldState) -> String:
	return SUPPLY.arrival(state) if week(state) >= 2 else ""

static func delivery_changes(state: WorldState) -> Array:
	return _progress(state).get("delivery_changes", [])

static func payday_arrival(state: WorldState) -> String:
	return PAYDAY.arrival(state) if week(state) >= FINAL_WEEK else ""

static func payday_changes(state: WorldState) -> Array:
	return _progress(state).get("payday_changes", [])

static func closing_scene(state: WorldState) -> String:
	if not is_complete(state):
		return ""
	if week(state) == FINAL_WEEK:
		var final := MARKET_CLOSE.closing_scene(state)
		var housing: Dictionary = state.facts.get(LATE_SHELTER.FACT, {})
		if _progress(state).get("late_housing_missed", false):
			final += "\n\nЛада отложила северное прошение к февральским делам. У тех, кому пришлось съехать, всё ещё нет жилья до весны."
		elif not housing.is_empty():
			if housing.get("open", false):
				final += "\n\nЛада отметила одну семью в книге жильцов. Другой всё ещё нужна комната."
			else:
				final += "\n\nЛада записала обе семьи в книгу жильцов. Они могут остаться до весны."
		return final
	var text := BAKERY.closing_scene(state)
	if _progress(state).get("shelter_missed", false):
		text += "\n\nПисарь ещё держит северное прошение на столе. Зимнего жилья для тех, кому пришлось съехать, пока нет."
	return text

static func _week_cases(state: WorldState) -> Array:
	var index := week(state) - 1
	return CASES_BY_WEEK[index] if index >= 0 and index < CASES_BY_WEEK.size() else []

static func _progress(state: WorldState) -> Dictionary:
	return state.facts.get(FACT, {})

static func _records(state: WorldState) -> Dictionary:
	return _progress(state).get("records", {})

static func _react_rural(state: WorldState, amount: int, reason: String) -> void:
	(state.factions["rural"] as FactionState).react(state.calendar.cycle, amount, reason)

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
