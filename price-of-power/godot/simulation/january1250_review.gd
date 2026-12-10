extends RefCounted

const SUMMONS := preload("res://simulation/january1250_summons.gd")
const CASE_ID := "january1250_receipts_review"
const FACT := "january1250_review"
const TITLE := "Что можно доказать о пропавшем обозе"

static func terms(state: WorldState) -> Dictionary:
	var summons: Dictionary = state.facts.get(SUMMONS.FACT, {})
	if state.facts.has(FACT) or not summons.get("finished", false):
		return {}
	var evidence := _evidence(state)
	var options := {}
	if evidence["level"] == "custody":
		options["publish_chain"] = _option("Огласить путь обоза и расписку о найденных шести мерах")
	if evidence["route"]:
		var title := "Огласить, где разгрузили обоз, и исправить строку о доставке" if evidence["contradiction"] \
			else "Огласить, где разгрузили обоз, и отметить пробел в выдаче"
		options["publish_route"] = _option(title)
	options["review_in_council"] = _option("Записать вывод у судей и выдать старостам заверенную выписку")
	options["show_limits"] = _option("Открыто назвать, каких подтверждений не хватает")
	var context := "У дверей ждёт Гаврила. Вы обещали сказать его дворам, где пропали мешки, записанные как доставленные. «Дайте ответ, который я смогу повторить в каждом доме. Если чего не знаете, так и запишите»."
	if summons.get("review_received", false):
		context += " Марек принёс бумаги, запрошенные в декабре."
	context += "\n\n" + _finding(evidence)
	if evidence["stored_grain"] and evidence["level"] != "custody":
		context += " Опись найденных мешков есть. Дарен и Мирон могут сверить, какая часть старого обоза попала в неё."
	if evidence["closed_witness"]:
		context += " Имя человека, давшего закрытое показание, останется у судей."
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var facts := state.facts
	var note := "Дарен отодвигает чашку от караульной книги. "
	if facts.get("bridge_gate_log_copied", false) and facts.get("bridge_gate_log_matched", false):
		note += "«Вот метка телеги, вот номер её пропуска. По той же метке обоз узнали в выписке. Я подпишу, что ворота и день сходятся. Кто забрал мешки, книга не говорит»."
	elif facts.get("bridge_receipt_found", false):
		note += "«День приёмки в накладной сошёлся со сменой у Восточных ворот. За место приёма есть подпись. Лист о выдаче дворам должен быть у старост»."
	else:
		note += "«Проезд без накладной тут был возможен. Отметку караула к тому обозу привязать не могу. Если суд спросит, за это подпись не дам»."
	return note

static func market_text(state: WorldState) -> String:
	var note := "У весов Мирон просит Гаврилу открыть книгу там, где он расписывается сам. "
	if _stored_grain(state):
		note += "«В описи у реки эти шесть мер нашли и записали. Сверим с тем, что потом действительно выдали. Старую строку за два груза считать не будем»."
	else:
		note += "«Вот за что дворы расписались. О том зимнем возе у них только просьба. Вы можете не верить Гавриле на слово. У канцелярии всё равно должна быть расписка получателя»."
	return note

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var evidence := _evidence(state)
	var public_scope := "limits"
	var corrected: bool = evidence["already_corrected"]
	var summary := ""
	var outcome := ""
	match choice_id:
		"publish_chain":
			public_scope = "custody"
			corrected = evidence["contradiction"]
			summary = "Старостам огласили подтверждённый путь обоза и опись шести мер со склада у реки."
			outcome = "Гаврила кладёт перед Мареком свою книгу. Писарь оглашает подтверждённое. Обоз приняли у Восточных ворот, шесть мер позже опознали по биркам у речного склада. За весь груз расписаться некому. «Тогда так и запишите. Вот это я дома повторить могу», — говорит Гаврила."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 3, "Старостам показали подтверждённый путь обоза и опись найденных мешков.")
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, -1, "Двор ответил при старостах за расхождение в старых записях о зерне.")
			state.public_order = mini(100, state.public_order + 2)
		"publish_route":
			public_scope = "route"
			corrected = evidence["contradiction"]
			summary = "Старостам подтвердили разгрузку у Восточных ворот. Доставку всего обоза дворам по-прежнему нечем подтвердить."
			outcome = "Марек называет день и место разгрузки. В книге оставляют рядом старую строку и новую выписку. Гаврила читает обе и спрашивает, под какой ему теперь ставить имя. «Под той, за которую готовы расписаться», — отвечает Мирон."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Старосты получили подтверждённую выписку о разгрузке.")
			state.public_order = mini(100, state.public_order + 1)
		"review_in_council":
			public_scope = "sealed"
			corrected = evidence["contradiction"]
			summary = "Судьи приняли материалы отдельно. Старостам выдали вывод без закрытых показаний."
			outcome = "Марек даёт старостам заверенную выписку. Сами документы остаются у судей. Гаврила проверяет печать и убирает лист в сумку. «Соседи спросят, что я видел своими глазами. Покажу им этот лист»."
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, 1, "Подлинники остались у судей, старостам выдали заверенные выводы.")
			if state.facts[SUMMONS.FACT].get("account_host") == "market":
				(state.factions["rural"] as FactionState).react(state.calendar.cycle, -1, "После открытой сверки зимней выдачи старосты ожидали увидеть документы о старом обозе.")
		"show_limits":
			summary = "На сходе подтвердили пробел в учёте. Причину всей недостачи протокол оставил открытой."
			outcome = "Марек перечисляет строки, за которые никто не может расписаться. Имена из слухов велено убрать из протокола. Гаврила молчит, потом поднимает книгу. «Хорошо. Теперь скажите, что сделаете с тем, что нам так и не выдали»."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 1, "Старостам назвали пробелы в записи о доставке и оставили им возможность предъявить расписки.")
	if corrected and not evidence["already_corrected"]:
		outcome += " Прежнюю строку о доставке пометили как противоречащую документам."
	var result := _finding(evidence)
	if public_scope == "sealed":
		outcome += "\n\n" + result
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": {},
		"documentary_level": evidence["level"],
		"route_verified": "east_gate" if evidence["route"] else "unknown",
		"contradiction_verified": evidence["contradiction"],
		"record_corrected": corrected,
		"public_scope": public_scope,
		"witness_identity_protected": evidence["closed_witness"],
		"summary": summary
	}
	return outcome

static func _evidence(state: WorldState) -> Dictionary:
	var facts := state.facts
	var december: Dictionary = facts.get("december1249_testimony", {})
	var summons: Dictionary = facts.get(SUMMONS.FACT, {})
	var chapter: Dictionary = facts.get("january1250_chapter", {})
	var invoice := bool(facts.get("bridge_receipt_found", false))
	var matched_gate := bool(facts.get("bridge_gate_log_copied", false)) and bool(facts.get("bridge_gate_log_matched", false))
	var route := invoice or matched_gate or str(december.get("verified_route", "")) == "east_gate"
	var already_corrected := bool(december.get("record_corrected", false))
	var independent := invoice and bool(facts.get("independent_grain_audit_conducted", false))
	var road_closed := bool(facts.get("father_warned_of_traitor", false))
	var gate_checked := not str(chapter.get("gate_note", "")).is_empty()
	var yard_checked := not str(chapter.get("yard_note", "")).is_empty()
	var copies_checked := bool(summons.get("copies_ready", false)) and (independent or (invoice and matched_gate) or already_corrected)
	var stored := _stored_grain(state)
	var custody := route and stored and ((gate_checked and yard_checked) or copies_checked)
	return {
		"level": "custody" if custody else ("route" if route else "insufficient"),
		"route": route,
		"stored_grain": stored,
		"road_closed": road_closed,
		"contradiction": already_corrected or (route and (independent or road_closed)),
		"already_corrected": already_corrected,
		"closed_witness": facts.get("bridge_testimony") == "sealed"
	}

static func _stored_grain(state: WorldState) -> bool:
	return state.facts.get("grain_restitution_result") in ["delivered", "in_reserve", "registered"]

static func _finding(evidence: Dictionary) -> String:
	match str(evidence["level"]):
		"custody":
			return "Известно, что обоз приняли у Восточных ворот, а шесть мер из него позже нашли у реки. Кто распорядился остальным зерном, материалы дела не устанавливают."
		"route":
			return "Документы подтверждают разгрузку у Восточных ворот. Для всего обоза нет расписки о выдаче людям в Долинной области."
	if evidence["stored_grain"]:
		return "Сохранилась опись шести мер со склада у реки. По ней нельзя восстановить весь путь обоза."
	if evidence["road_closed"]:
		return "В старой книге записан проезд по мосту. По письму плотников к этому дню настил уже сняли. Где приняли груз, в деле не установлено."
	return "В старой книге есть запись о доставке. Подписанной выписки о разгрузке и расписки дворов по этому обозу в деле нет."

static func _option(title: String) -> Dictionary:
	return {"title": title, "enabled": true, "reason": "", "cost": {}}
