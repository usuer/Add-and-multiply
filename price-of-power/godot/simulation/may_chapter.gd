extends RefCounted

const PREVIOUS := preload("res://simulation/april_chapter.gd")
const FIRST := preload("res://simulation/may_fields.gd")
const SECOND := preload("res://simulation/may_land_rights.gd")
const THIRD := preload("res://simulation/may_common_work.gd")
const LAST := preload("res://simulation/may_settlement.gd")
const BOOK := preload("res://simulation/monthly_case_book.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const FACT := "may_chapter"
const TITLE := "Кому достанется весна"
const FIRST_CASE := FIRST.CASE_ID
const SECOND_CASE := SECOND.CASE_ID
const THIRD_CASE := THIRD.CASE_ID
const FINAL_CASE := LAST.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, THIRD_CASE, FINAL_CASE]
const RULES := {FIRST_CASE: FIRST, SECOND_CASE: SECOND, THIRD_CASE: THIRD, FINAL_CASE: LAST}
const FINAL_WEEK := 4

static func can_begin(state: WorldState) -> bool:
	return not is_started(state) and PREVIOUS.week(state) == PREVIOUS.FINAL_WEEK and PREVIOUS.is_complete(state) \
		and not FIRST.terms(state).is_empty()

static func begin(state: WorldState) -> bool:
	if not can_begin(state):
		return false
	BOOK.begin(state, FACT)
	return true

static func is_started(state: WorldState) -> bool:
	return state.facts.has(FACT)

static func week(state: WorldState) -> int:
	return BOOK.week(state, FACT)

static func date_caption(state: WorldState) -> String:
	return caption_for_week(week(state))

static func caption_for_week(week_number: int) -> String:
	return "%d-я неделя мая" % week_number

static func year(state: WorldState) -> int:
	return PREVIOUS.year(state)

static func is_complete(state: WorldState) -> bool:
	return BOOK.is_complete(state, FACT)

static func current_case_id(state: WorldState) -> String:
	return BOOK.current_case_id(state, FACT, CASES)

static func entries(state: WorldState) -> Array[Dictionary]:
	return BOOK.entries(state, FACT, CASES, RULES)

static func case_for(state: WorldState, case_id: String) -> Dictionary:
	return BOOK.case_for(state, FACT, CASES, RULES, case_id)

static func choose(state: WorldState, case_id: String, choice_id: String) -> String:
	return BOOK.choose(state, FACT, CASES, RULES, case_id, choice_id)

static func can_advance(state: WorldState) -> bool:
	return BOOK.can_advance(state, FACT, CASES)

static func advance(state: WorldState) -> bool:
	return BOOK.advance(state, FACT, CASES, FIRST)

static func arrival(state: WorldState) -> String:
	return FIRST.arrival(state) if week(state) >= 2 else ""

static func trial_changes(state: WorldState) -> Array:
	return BOOK.progress(state, FACT).get("arrival_changes", [])

static func closing_scene(state: WorldState) -> String:
	return LAST.closing_scene(state) if is_complete(state) else ""

static func can_visit_market(state: WorldState) -> bool:
	return week(state) == 2 and not is_complete(state) and not BOOK.records(state, FACT).has(SECOND_CASE) \
		and state.can_govern() and miron_note(state).is_empty() and state.characters.has("miron") \
		and COURT_AUTHORITY.is_present(state, "miron")

static func miron_note(state: WorldState) -> String:
	return str(BOOK.progress(state, FACT).get("miron_note", ""))

static func visit_market(state: WorldState) -> String:
	if not can_visit_market(state):
		return ""
	var note := SECOND.visit_text(state)
	BOOK.progress(state, FACT)["miron_note"] = note
	return note
