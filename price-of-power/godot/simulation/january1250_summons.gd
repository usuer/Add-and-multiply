extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "january1250_first_assembly"
const FACT := "january1250_summons"
const TITLE := "Кто принесёт книги на сход"
const FIRST_JANUARY := "first_january_week"
const SECOND_JANUARY := "second_january_week"
const COPY_FEE := 1

static func terms(state: WorldState) -> Dictionary:
	var december: Dictionary = state.facts.get("december1249_year_end", {})
	var chapter: Dictionary = state.facts.get("december1249_chapter", {})
	if state.facts.has(FACT) or december.is_empty() or not chapter.get("finished", false):
		return {}
	var account_date := str(december.get("account_due", ""))
	var review := str(december.get("review_due", ""))
	var options := {
		"receive_delegates": _option("Принять старост в канцелярии и сверить записи с ними"),
		"hire_copyist": _option("Нанять переписчика для копий, которые старосты увезут домой", {"gold": COPY_FEE}, state.state_treasury)
	}
	var context := "Марек окликает вас у ворот. «Гаврила уже здесь. За стеной ждут ещё двое старост со своими расписками. Скажите, где их принять и кто будет держать книги»."
	if account_date == FIRST_JANUARY:
		context += " Выборных ждали на первой неделе. Они готовы отдать записи в канцелярию сегодня."
	elif account_date == SECOND_JANUARY:
		context += " Сверку зимней выдачи вы назначили на вторую неделю. Сегодня можно решить, кто примет книги, когда соберутся старосты."
	if review == SECOND_JANUARY:
		context += " На вторую неделю ждут и бумаги по пропавшему обозу. Это отдельное дело."
	else:
		context += " С пропавшим обозом идут отдельно. У старост остались вопросы к тому, что записано о доставке."
	context += "\n\nГаврила затягивает ремень на сумке. «Свою книгу я привёз. Только вы скажите прямо: что сегодня у нас примут, а чего ждать до схода?»"
	if _has_miron_note(state):
		context += " Мирон готов свести старост у весов. Там можно принять выписки при двух свидетелях от улиц."
		options["hear_at_scales"] = _option("Принять записи у рыночных весов при свидетелях от улиц")
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var year_end: Dictionary = state.facts.get("december1249_year_end", {})
	var note := "Мирон поправляет чашу весов. «Гаврила придёт со своей книгой. С ним будут двое, которые могут сказать, где получили мешки и где до сих пор их ждут. Если примем людей здесь, свидетели увидят обе записи. Сразу условимся, что личные показания останутся у судей»."
	if year_end.get("account_due") == FIRST_JANUARY:
		note += " «Выборные уже собрались. К вечеру уедут, лучше позвать их сейчас»."
	else:
		note += " «До второй недели старосты успеют записать то, чего в вашей книге пока нет»."
	return note

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var year_end: Dictionary = state.facts["december1249_year_end"]
	var december_testimony: Dictionary = state.facts.get("december1249_testimony", {})
	var cost: Dictionary = option["cost"]
	var host := "deputies"
	var outcome := ""
	match choice_id:
		"receive_delegates":
			outcome = "Марек открывает малый зал. Старосты смогут принести записи лично и разложить их рядом с дворцовыми книгами. Оригиналы останутся у тех, кто их принёс."
		"hire_copyist":
			host = "chancery"
			outcome = "Марек дал переписчику монету за копии для старост. «За чистые копии — монета. Сверку подпишут те, кто сравнит выписки с оригиналами»."
		"hear_at_scales":
			host = "market"
			outcome = "Мирон зовёт двух свидетелей от улиц и просит освободить скамью у весов. Старосты принесут сюда книги о выдаче. Имена тех, кто говорил под печатью, на площадь не вынесут."
	state.state_treasury -= int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"account_due": str(year_end.get("account_due", "")),
		"review_due": str(year_end.get("review_due", december_testimony.get("review_due", ""))),
		"account_received": false,
		"review_received": false,
		"account_host": host,
		"copies_ready": false,
		"finished": false,
		"arrival_text": "",
		"summary": "Место сверки назначено. Писарь ещё ждёт книги старост."
	}
	return outcome

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var scene := ""
	match str(order["account_host"]):
		"deputies":
			scene = "Гаврила раскрыл свою книгу прямо у двери. Марек уступил ему стол. Старосты забрали оригиналы после сверки, а в канцелярии оставили перечень спорных строк."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 1, "Старосты сами принесли записи и унесли оригиналы после сверки.")
		"chancery":
			scene = "Переписчик вернул старостам книги и сложил копии в две стопки. «Эти — о нынешней раздаче. Старый обоз лежит отдельно. Если поставить рядом, кто-нибудь сложит обе выдачи»."
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1, "Переписчик сверил копии со старостами, прежде чем отдать их сторонам.")
		"market":
			scene = "Мирон посадил двоих свидетелей по краям скамьи. Гаврила рассказал, за какую выдачу расписывался сам. В канцелярскую книгу потом внесли ту же строку, которую слышали на рынке."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Записи о нынешней выдаче сверили у весов при свидетелях от улиц.")
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, -1, "Зимние счета начали сверять на площади, где старосты задали вопросы двору.")
	var account_due := str(order["account_due"])
	var account_received := account_due in [FIRST_JANUARY, SECOND_JANUARY]
	var review_received := str(order["review_due"]) == SECOND_JANUARY
	var summary := "Записи о нынешней зимней выдаче приняли на назначенной сверке."
	if account_due == FIRST_JANUARY:
		scene += " Писарь поставил на первой записи отметку первой недели."
	elif account_due == SECOND_JANUARY:
		scene += " К началу второй недели все старосты успели передать свои выписки."
	else:
		summary = "Старосты передали записи о выдаче."
	if review_received:
		scene += "\n\nМарек принёс запрошенную в декабре папку по старому обозу. В ней только те бумаги, которыми уже располагали. Теперь надо отделить подтверждённое от предположений."
	order.merge({
		"finished": true,
		"account_received": account_received,
		"review_received": review_received,
		"copies_ready": order["account_host"] == "chancery",
		"arrival_text": scene,
		"summary": summary
	}, true)

static func arrival(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(FACT, {})
	return str(order.get("arrival_text", "")) if order.get("finished", false) else ""

static func _has_miron_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("january1250_chapter", {})
	return not str(chapter.get("summons_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, gold: int = 0) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": gold})
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
