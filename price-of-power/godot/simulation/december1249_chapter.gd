extends RefCounted

const PREVIOUS := preload("res://simulation/november1249_chapter.gd")
const FIRST := preload("res://simulation/december1249_fuel.gd")
const SECOND := preload("res://simulation/december1249_bread.gd")
const THIRD := preload("res://simulation/december1249_testimony.gd")
const LAST := preload("res://simulation/december1249_year_end.gd")
const BOOK := preload("res://simulation/monthly_case_book.gd")
const FACT := "december1249_chapter"
const TITLE := "До смены года"
const FIRST_CASE := FIRST.CASE_ID
const SECOND_CASE := SECOND.CASE_ID
const THIRD_CASE := THIRD.CASE_ID
const FINAL_CASE := LAST.CASE_ID
const CASES := [FIRST_CASE, SECOND_CASE, THIRD_CASE, FINAL_CASE]
const RULES := {FIRST_CASE: FIRST, SECOND_CASE: SECOND, THIRD_CASE: THIRD, FINAL_CASE: LAST}
const FINAL_WEEK := 4
const VISITS := {
	FIRST_CASE: {
		"location": "smithy", "person": "forge_master", "note_key": "fuel_note",
		"title": "Как успеть с печами", "caption": "К Глебу в кузницу",
		"action": "Выслушать Глеба о печах", "return": "Вернуться к делу о тепле",
		"brief": "Глеб отставляет клещи. «До вечера мои успеют либо помочь пекарям, либо закончить обычные заказы. Давайте покажу, где люди сейчас нужнее»."
	},
	SECOND_CASE: {
		"location": "granary", "person": "granary_keeper", "note_key": "bread_note",
		"title": "Кому достанется первый хлеб", "caption": "К Марте в амбары",
		"action": "Сверить списки выдачи с Мартой", "return": "Вернуться к хлебной выдаче",
		"brief": "Марта раскладывает две записки у амбарной книги. «Один список принесли от печей, второй — от дворов. Давайте сверим, кого куда записали»."
	},
	THIRD_CASE: {
		"location": "castle", "person": "sister", "note_key": "testimony_note",
		"title": "Что могут подтвердить свидетели", "caption": "К Ладе за показаниями",
		"action": "Выслушать Ладу о старом обозе", "return": "Вернуться к разбору пропавшего обоза",
		"brief": "Лада придерживает ладонью два листа. «У каждого остался свой рассказ о том обозе. Давай начнём с дат»."
	},
	FINAL_CASE: {
		"location": "castle", "person": "spouse", "note_key": "ending_note",
		"title": "Что Адела узнала у дворцовой кухни", "caption": "Зайти к Аделе перед советом",
		"action": "Поговорить с Аделой о зимних семьях", "return": "Вернуться к последнему совету",
		"brief": "Адела закрывает дверь детской. «До совета есть минута? Хочу рассказать про тех, кто ночует у кухни»."
	}
}
const GRAIN_AUDIT := {
	"location": "granary", "person": "granary_keeper", "note_key": "grain_audit_note",
	"title": "Что амбарщики приняли на самом деле", "caption": "К Марте за амбарной книгой",
	"action": "Сверить поступление мешков", "return": "Вернуться к разбору пропавшего обоза",
	"brief": "Марта открывает книгу у окна. «Давайте сверим, что амбар принял по бумаге. Где строки нет, я за неё не распишусь»."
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
	return "%d-я неделя декабря" % week_number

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
	return BOOK.can_visit(state, FACT, _contact(case_id, location_id), case_id, location_id) and case_for(state, case_id).has("options")

static func visit(state: WorldState, location_id: String) -> String:
	if not can_visit(state, location_id):
		return ""
	var case_id := current_case_id(state)
	var contact := _contact(case_id, location_id)
	var service: GDScript = RULES[case_id]
	var note: String = THIRD.audit_text(state) if contact == GRAIN_AUDIT else service.visit_text(state)
	return BOOK.record_visit(state, FACT, contact, note)

static func _contact(case_id: String, location_id: String) -> Dictionary:
	if case_id == THIRD_CASE and location_id == GRAIN_AUDIT["location"]:
		return GRAIN_AUDIT
	return VISITS.get(case_id, {})
