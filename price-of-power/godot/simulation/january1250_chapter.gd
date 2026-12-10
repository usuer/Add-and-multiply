extends RefCounted

const PREVIOUS := preload("res://simulation/december1249_chapter.gd")
const FIRST := preload("res://simulation/january1250_summons.gd")
const SECOND := preload("res://simulation/january1250_review.gd")
const THIRD := preload("res://simulation/january1250_verdict.gd")
const LAST := preload("res://simulation/january1250_finale.gd")
const BOOK := preload("res://simulation/monthly_case_book.gd")
const FACT := "january1250_chapter"
const TITLE := "Дело о княжеской подписи"
const FIRST_CASE := FIRST.CASE_ID
const SECOND_CASE := SECOND.CASE_ID
const THIRD_CASE := THIRD.CASE_ID
const FINAL_CASE := LAST.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, THIRD_CASE, FINAL_CASE]
const RULES := {FIRST_CASE: FIRST, SECOND_CASE: SECOND, THIRD_CASE: THIRD, FINAL_CASE: LAST}
const FINAL_WEEK := 4
const VISITS := {
	FIRST_CASE: {
		"location": "market", "person": "miron", "note_key": "summons_note",
		"title": "Кто готов дать отчёт при старостах", "caption": "К Мирону на рынок",
		"action": "Узнать, кого собрал Мирон", "return": "Вернуться к делу о январской сверке",
		"brief": "Мирон подвигает лавку к весам. «Гаврила привёз списки. Я позвал тех, кто готов сказать при нём, что приняли, а чего до сих пор ждут»."
	},
	SECOND_CASE: {
		"location": "barracks", "person": "daren", "note_key": "gate_note",
		"title": "Что записал восточный караул", "caption": "К Дарену за книгой ворот",
		"action": "Сверить караульные отметки", "return": "Вернуться к сверке об обозе",
		"brief": "Дарен оглядывается на дверь казармы. «Вот книга ворот. Давайте проверим, есть ли в ней отметка именно о том возе»."
	},
	FINAL_CASE: {
		"location": "castle", "person": "sister", "note_key": "finale_note",
		"title": "Последнее поручение Ладе", "caption": "Поговорить с Ладой",
		"action": "Выслушать Ладу о последней грамоте", "return": "Вернуться к последней печати",
		"brief": "У окна Лада заворачивает две копии в ткань. «Гаврила уже запрягает лошадь. Реши, что он увезёт домой»."
	}
}
const MARKET_CHECK := {
	"location": "market", "person": "miron", "note_key": "yard_note",
	"title": "Какие мешки приняли у весов", "caption": "К Мирону за записью у весов",
	"action": "Сверить записи о приёмке", "return": "Вернуться к сверке об обозе",
	"brief": "Мирон обмахивает скамью рукавом. «Пусть Гаврила сперва покажет, за какие мешки сам расписывался. Потом сверим с тем, что у нас»."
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
	return "%d-я неделя января" % week_number

static func year(state: WorldState) -> int:
	return PREVIOUS.year(state) + 1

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
	return BOOK.can_visit(state, FACT, _contact(case_id, location_id), case_id, location_id) and case_for(state, case_id).has("options")

static func visit(state: WorldState, location_id: String) -> String:
	if not can_visit(state, location_id):
		return ""
	var case_id := current_case_id(state)
	var contact := _contact(case_id, location_id)
	var service: GDScript = RULES[case_id]
	var note: String = SECOND.market_text(state) if contact == MARKET_CHECK else service.visit_text(state)
	return BOOK.record_visit(state, FACT, contact, note)

static func _contact(case_id: String, location_id: String) -> Dictionary:
	if case_id == SECOND_CASE and location_id == MARKET_CHECK["location"]:
		return MARKET_CHECK
	return VISITS.get(case_id, {})
