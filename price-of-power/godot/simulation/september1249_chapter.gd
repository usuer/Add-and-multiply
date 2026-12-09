extends RefCounted

const PREVIOUS := preload("res://simulation/august_chapter.gd")
const FIRST := preload("res://simulation/september1249_harvest.gd")
const SECOND := preload("res://simulation/september1249_seed.gd")
const THIRD := preload("res://simulation/september1249_fair.gd")
const LAST := preload("res://simulation/september1249_accounts.gd")
const BOOK := preload("res://simulation/monthly_case_book.gd")
const FACT := "september1249_chapter"
const TITLE := "После жатвы"
const FIRST_CASE := FIRST.CASE_ID
const SECOND_CASE := SECOND.CASE_ID
const THIRD_CASE := THIRD.CASE_ID
const FINAL_CASE := LAST.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, THIRD_CASE, FINAL_CASE]
const RULES := {FIRST_CASE: FIRST, SECOND_CASE: SECOND, THIRD_CASE: THIRD, FINAL_CASE: LAST}
const FINAL_WEEK := 4
const VISITS := {
	FIRST_CASE: {
		"location": "granary", "person": "granary_keeper", "note_key": "harvest_note",
		"title": "Где взвешивать урожай", "caption": "К Марте за книгой взвешивания",
		"action": "Узнать про верхний навес", "return": "Вернуться к делу об урожае",
		"brief": "Марта показывает меру и майский список. «Верхний навес пуст. Там можно принять мешки без тяжёлого воза»."
	},
	SECOND_CASE: {
		"location": "market", "person": "miron", "note_key": "seed_note",
		"title": "Условия, на которых сеяли весной", "caption": "К Мирону на рынок",
		"action": "Сверить выписки со старостами", "return": "Вернуться к расчёту после жатвы",
		"brief": "Мирон собрал у весов старост. «Пусть каждый покажет свою книгу. Две записи о каждом мешке должны совпасть»."
	},
	THIRD_CASE: {
		"location": "embassy", "person": "envoy", "note_key": "fair_note",
		"title": "Что готово у речной пристани", "caption": "К Илве на двор послов",
		"action": "Проверить подходы к торгу", "return": "Вернуться к делу о первом торге",
		"brief": "Илва кладёт накладные рядом с планом причала. «Грузовые возы поставили у западного спуска. Если все пойдут туда, торговцы опоздают. Покажу, где можно устроить вторую разгрузку»."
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
	return "%d-я неделя сентября" % week_number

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
