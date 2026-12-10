extends RefCounted

const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")

static func begin(state: WorldState, fact: String) -> void:
	state.facts[fact] = {"week": 1, "records": {}}

static func progress(state: WorldState, fact: String) -> Dictionary:
	return state.facts.get(fact, {})

static func week(state: WorldState, fact: String) -> int:
	return int(progress(state, fact).get("week", 0))

static func is_complete(state: WorldState, fact: String) -> bool:
	return bool(progress(state, fact).get("finished", false))

static func current_case_id(state: WorldState, fact: String, cases: Array) -> String:
	var index := week(state, fact) - 1
	return cases[index] if index >= 0 and index < cases.size() else ""

static func entries(state: WorldState, fact: String, cases: Array, rules: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for case_id: String in cases:
		var entry := case_for(state, fact, cases, rules, case_id)
		if not entry.is_empty():
			result.append(entry)
	return result

static func case_for(state: WorldState, fact: String, cases: Array, rules: Dictionary, case_id: String) -> Dictionary:
	var record: Dictionary = records(state, fact).get(case_id, {})
	if not record.is_empty():
		return {"id": case_id, "title": record["title"], "record": record}
	if is_complete(state, fact) or case_id.is_empty() or case_id != current_case_id(state, fact, cases):
		return {}
	var service: GDScript = rules[case_id]
	var terms: Dictionary = service.terms(state)
	if not terms.is_empty():
		terms["id"] = case_id
	return terms

static func choose(state: WorldState, fact: String, cases: Array, rules: Dictionary, case_id: String, choice_id: String) -> String:
	var entry := case_for(state, fact, cases, rules, case_id)
	var option: Dictionary = entry.get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var before := _indicators(state)
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var service: GDScript = rules[case_id]
	var outcome: String = service.choose(state, choice_id)
	if outcome.is_empty():
		return ""
	var recorded := records(state, fact)
	var current_week := week(state, fact)
	recorded[case_id] = {
		"title": entry["title"], "choice": choice_id, "choice_title": option["title"], "outcome": outcome,
		"cycle": state.calendar.cycle, "week": current_week, "sequence": recorded.size(),
		"changes": _changes_since(state, before), "reactions": POLITICAL_BRIEF.reactions_since(state, reactions_before)
	}
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": fact, "week": current_week, "case": case_id, "choice": choice_id})
	return outcome

static func can_advance(state: WorldState, fact: String, cases: Array) -> bool:
	return not is_complete(state, fact) and records(state, fact).has(current_case_id(state, fact, cases))

static func advance(state: WorldState, fact: String, cases: Array, first_case: GDScript) -> bool:
	if not can_advance(state, fact, cases):
		return false
	state.finish_story_week()
	var current := progress(state, fact)
	var current_week := week(state, fact)
	if current_week == 1:
		var before := _indicators(state)
		first_case.finish(state)
		current["arrival_changes"] = _changes_since(state, before)
	if current_week == cases.size():
		state.finish_story_month(fact.trim_suffix("_chapter"))
		current["finished"] = true
	else:
		current["week"] = current_week + 1
	return true

static func records(state: WorldState, fact: String) -> Dictionary:
	return progress(state, fact).get("records", {})

static func contact_note(state: WorldState, fact: String, contact: Dictionary) -> String:
	return str(progress(state, fact).get(contact.get("note_key", ""), ""))

static func can_visit(state: WorldState, fact: String, contact: Dictionary, case_id: String, location_id: String) -> bool:
	if contact.is_empty() or contact["location"] != location_id or not state.can_govern():
		return false
	return not is_complete(state, fact) and not records(state, fact).has(case_id) \
		and contact_note(state, fact, contact).is_empty() \
		and state.conversations.people_at(location_id, state).has(contact["person"])

static func record_visit(state: WorldState, fact: String, contact: Dictionary, note: String) -> String:
	if not note.is_empty():
		progress(state, fact)[contact["note_key"]] = note
	return note

static func _changes_since(state: WorldState, before: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var after := _indicators(state)
	for label: String in before:
		if before[label] != after[label]:
			result.append({"label": label, "before": before[label], "after": after[label]})
	return result

static func _indicators(state: WorldState) -> Dictionary:
	return {"Казна": state.state_treasury, "Семейные средства": state.family_treasury, "Зерно": int(state.resources.get("grain", 0)),
		"Древесина": int(state.resources.get("wood", 0)), "Порядок": state.public_order,
		"Здоровье жителей": state.public_health, "Недовольство": state.population.unrest,
		"Отношения с Маркой": int(state.diplomacy.relations.get("north_march", 0))}
