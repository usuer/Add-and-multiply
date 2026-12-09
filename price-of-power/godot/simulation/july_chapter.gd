extends RefCounted

const PREVIOUS := preload("res://simulation/june_chapter.gd")
const FIRST := preload("res://simulation/july_trial.gd")
const SECOND := preload("res://simulation/july_receipt.gd")
const THIRD := preload("res://simulation/july_envoy.gd")
const LAST := preload("res://simulation/july_compact.gd")
const BOOK := preload("res://simulation/monthly_case_book.gd")
const FACT := "july_chapter"
const TITLE := "Цена летней дороги"
const FIRST_CASE := FIRST.CASE_ID
const SECOND_CASE := SECOND.CASE_ID
const THIRD_CASE := THIRD.CASE_ID
const FINAL_CASE := LAST.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, THIRD_CASE, FINAL_CASE]
const RULES := {FIRST_CASE: FIRST, SECOND_CASE: SECOND, THIRD_CASE: THIRD, FINAL_CASE: LAST}
const FINAL_WEEK := 4
const VISITS := {
	FIRST_CASE: {
		"location": "granary", "person": "granary_keeper", "note_key": "route_note",
		"title": "Как разложить груз", "caption": "К Марте в амбары",
		"action": "Сверить накладные трёх партий", "return": "Вернуться к выбору пути",
		"brief": "Марта раскладывает три накладные. «Двое возчиков уже у ворот. Если отправить их разными путями, надо знать, у кого что везёт лошадь. Сейчас покажу»."
	},
	SECOND_CASE: {
		"location": "barracks", "person": "daren", "note_key": "toll_note",
		"title": "Чья печать на требовании", "caption": "К Дарену за донесением",
		"action": "Проверить требование со стражей", "return": "Вернуться к делу о сборе",
		"brief": "Дарен кладёт донесение рядом с требованием сборщика. «Печать на нём есть. Караульный видел, кто его принёс. Сейчас сверим, что он помнит»."
	},
	THIRD_CASE: {
		"location": "embassy", "person": "envoy", "note_key": "envoy_note",
		"title": "На что согласны у переправы", "caption": "Поговорить с Илвой во дворе послов",
		"action": "Узнать, кто будет проверять пропуска", "return": "Вернуться к переговорам",
		"brief": "Илва отсылает писаря за второй чернильницей. «Лист с условиями один у нас, второй у посла. Дайте покажу, где можно сойтись, пока он здесь»."
	}
}

static func can_begin(state: WorldState) -> bool:
	return not is_started(state) and PREVIOUS.is_complete(state) and PREVIOUS.week(state) == PREVIOUS.FINAL_WEEK \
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
	return "%d-я неделя июля" % week_number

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

static func note_for(state: WorldState, case_id: String) -> String:
	return BOOK.contact_note(state, FACT, VISITS.get(case_id, {}))

static func can_visit(state: WorldState, location_id: String) -> bool:
	var case_id := current_case_id(state)
	return BOOK.can_visit(state, FACT, VISITS.get(case_id, {}), case_id, location_id) and case_for(state, case_id).has("options")

static func visit(state: WorldState, location_id: String) -> String:
	if not can_visit(state, location_id):
		return ""
	var case_id := current_case_id(state)
	var service: GDScript = RULES[case_id]
	return BOOK.record_visit(state, FACT, VISITS[case_id], service.visit_text(state))
