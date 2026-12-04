extends RefCounted

const PUBLIC_COURT := preload("res://simulation/autumn_public_court.gd")
const AMNESTY := preload("res://simulation/autumn_amnesty.gd")
const CLOSED_COURT := preload("res://simulation/autumn_closed_court.gd")
const RELIEF := preload("res://simulation/autumn_relief.gd")
const MILLER_BILL := preload("res://simulation/autumn_miller_bill.gd")
const NORTH_GATE := preload("res://simulation/autumn_north_gate.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const TITLE := "Осенние решения"
const CASE_IDS := ["court", "relief", "miller_bill", "north_gate"]

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for case_id: String in CASE_IDS:
		var entry := case_for(state, case_id)
		if not entry.is_empty():
			result.append(entry)
	return result

static func pending_count(state: WorldState) -> int:
	var count := 0
	for entry: Dictionary in entries(state):
		if not entry.has("record"):
			count += 1
	return count

static func case_for(state: WorldState, case_id: String) -> Dictionary:
	if not state.calendar.is_demo_complete() or not state.campaign_outcome.generated or case_id not in CASE_IDS:
		return {}
	var records: Dictionary = state.facts.get("autumn_council", {})
	if records.has(case_id):
		var record: Dictionary = records[case_id]
		return {"id": case_id, "title": record["title"], "record": record}
	var handler := _handler(state, case_id)
	var terms: Dictionary = handler.terms(state)
	if not terms.is_empty():
		terms["id"] = case_id
	return terms

static func choose(state: WorldState, case_id: String, choice_id: String) -> String:
	var entry := case_for(state, case_id)
	var option: Dictionary = entry.get("options", {}).get(choice_id, {})
	if option.is_empty() or not option.get("enabled", true):
		return ""
	var balances := _balances(state)
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var outcome: String = _handler(state, case_id).choose(state, choice_id)
	if outcome.is_empty():
		return ""
	var records: Dictionary = state.facts.get("autumn_council", {})
	records[case_id] = {
		"title": entry["title"], "choice": choice_id, "choice_title": option["title"], "outcome": outcome,
		"cycle": state.calendar.cycle, "sequence": records.size(), "changes": _changes(balances, _balances(state)),
		"reactions": POLITICAL_BRIEF.reactions_since(state, reactions_before)
	}
	state.facts["autumn_council"] = records
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "autumn_council", "case": case_id, "choice": choice_id})
	return outcome

static func _handler(state: WorldState, case_id: String) -> GDScript:
	match case_id:
		"relief": return RELIEF
		"miller_bill": return MILLER_BILL
		"north_gate": return NORTH_GATE
	match str(state.facts.get("new_rule", "")):
		"public_law": return PUBLIC_COURT
		"conditional_amnesty": return AMNESTY
	return CLOSED_COURT

static func _balances(state: WorldState) -> Dictionary:
	return {"Казна": state.state_treasury, "Зерно": int(state.resources.get("grain", 0)), "Порядок": state.public_order}

static func _changes(before: Dictionary, after: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for label: String in before:
		if before[label] != after[label]:
			result.append({"label": label, "before": before[label], "after": after[label]})
	return result
