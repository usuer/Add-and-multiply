extends RefCounted

const PREVIOUS := preload("res://simulation/may_chapter.gd")
const CROSSING := preload("res://simulation/june_crossing.gd")
const BOUNDARY := preload("res://simulation/june_boundary.gd")
const HOUSING := preload("res://simulation/june_housing.gd")
const SETTLEMENT := preload("res://simulation/june_settlement.gd")
const BOOK := preload("res://simulation/monthly_case_book.gd")
const FACT := "june_chapter"
const TITLE := "Земля после воды"
const FIRST_CASE := CROSSING.CASE_ID
const SECOND_CASE := BOUNDARY.CASE_ID
const THIRD_CASE := HOUSING.CASE_ID
const FINAL_CASE := SETTLEMENT.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, THIRD_CASE, FINAL_CASE]
const RULES := {FIRST_CASE: CROSSING, SECOND_CASE: BOUNDARY, THIRD_CASE: HOUSING, FINAL_CASE: SETTLEMENT}
const FINAL_WEEK := 4
const VISITS := {
	FIRST_CASE: {
		"location": "embassy", "person": "envoy", "note_key": "crossing_note",
		"title": "Где встали возы", "caption": "К Илве на двор послов",
		"action": "Узнать, где застряли возы", "return": "Вернуться к делу о дороге",
		"brief": "Илва ждёт с возчиком, который только вернулся с нижней дороги. «Покажи князю, где пришлось свернуть. На верхней дороге возы сегодня тоже ждут»."
	},
	SECOND_CASE: {
		"location": "market", "person": "miron", "note_key": "boundary_note",
		"title": "О чём договорились Ива и Левон", "caption": "Послушать семьи на рынке",
		"action": "Выслушать Иву и Левона", "return": "Вернуться к делу о меже",
		"brief": "Мирон освободил скамью у весов. Ива и Левон пришли вместе. «Дайте им рассказать самим. Хоть раз за всё дело они пришли с одним предложением»."
	},
	THIRD_CASE: {
		"location": "granary", "person": "granary_keeper", "note_key": "housing_note",
		"title": "Что уцелело у Речной улицы", "caption": "К Марте и возчику на амбарный двор",
		"action": "Осмотреть сарай с возчиком", "return": "Вернуться к делу о жилье",
		"brief": "У амбаров Марта подзывает возчика с Речной улицы. «Отведи князя к сараю. Покажи, что там уцелело после паводка и где теперь хранят доски»."
	}
}

static func can_begin(state: WorldState) -> bool:
	return not is_started(state) and PREVIOUS.is_complete(state) and PREVIOUS.week(state) == PREVIOUS.FINAL_WEEK \
		and not CROSSING.terms(state).is_empty()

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
	return "%d-я неделя июня" % week_number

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
	return BOOK.advance(state, FACT, CASES, CROSSING)

static func arrival(state: WorldState) -> String:
	return CROSSING.arrival(state) if week(state) >= 2 else ""

static func trial_changes(state: WorldState) -> Array:
	return BOOK.progress(state, FACT).get("arrival_changes", [])

static func closing_scene(state: WorldState) -> String:
	return SETTLEMENT.closing_scene(state) if is_complete(state) else ""

static func note_for(state: WorldState, case_id: String) -> String:
	var contact: Dictionary = VISITS.get(case_id, {})
	return str(BOOK.progress(state, FACT).get(contact.get("note_key", ""), ""))

static func can_visit(state: WorldState, location_id: String) -> bool:
	var case_id := current_case_id(state)
	var contact: Dictionary = VISITS.get(case_id, {})
	if contact.is_empty() or contact["location"] != location_id or not state.can_govern():
		return false
	return note_for(state, case_id).is_empty() and case_for(state, case_id).has("options") \
		and state.conversations.people_at(location_id, state).has(contact["person"])

static func visit(state: WorldState, location_id: String) -> String:
	if not can_visit(state, location_id):
		return ""
	var case_id := current_case_id(state)
	var service: GDScript = RULES[case_id]
	var note: String = service.visit_text(state)
	BOOK.progress(state, FACT)[VISITS[case_id]["note_key"]] = note
	return note
