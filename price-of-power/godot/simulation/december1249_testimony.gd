extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "december1249_convoy_testimony"
const FACT := "december1249_testimony"
const TITLE := "Куда ушёл зимний обоз"
const REVIEW_DUE := "second_january_week"

static func terms(state: WorldState) -> Dictionary:
	if state.facts.has(FACT) or not state.facts.get("december1249_bread", {}).has("choice"):
		return {}
	var sources := _sources(state)
	var options := {}
	if _reviewed(state, "testimony_note") and _reviewed(state, "grain_audit_note"):
		var title := "Записать, чего не хватает для сверки, вместе с Ладой и Мартой"
		if _can_correct(sources):
			title = "Внести сверку Лады и Марты в книгу выдачи"
		options["reconcile_grain_register"] = _option(title)
	if _has_public_record(sources):
		options["publish_verified_excerpt"] = _option("Огласить подтверждённые записи при старостах")
	options.merge({
		"independent_record_review": _option("Оплатить независимую сверку старых бумаг", {"gold": 1}, state.state_treasury),
		"preserve_open_case": _option("Сохранить дело открытым и запросить недостающие записи")
	})
	var context := "Гаврила приносит список дворов. «Про этот хлеб у меня своя ведомость. Я про тот обоз, с отцовских времён. Люди до сих пор спрашивают, отчего по книге мешки к нам дошли. Что мне им сказать?»"
	context += "\n\n" + _record_state(sources)
	if "closed_witness" in sources:
		context += " Закрытое показание хранят под печатью. Для публичной сверки хватит выписки из документов."
	if options.has("reconcile_grain_register"):
		context += " Лада и Марта готовы подписать одну сверку, указав, за какую часть отвечает каждая."
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var sources := _sources(state)
	var note := "Лада берёт список у окна. «Гаврила каждый раз спрашивает, помогли ли наконец именно тем дворам. Я бы положила старые бумаги отдельно от нынешнего хлеба»."
	if "carpenters_notice" in sources:
		note += " «У меня письмо плотников. В понедельник доски уже сняли. Посмотри, какой день писарь поставил у моста»."
	else:
		note += " «Для моста нужна запись от плотников. По рассказу старост даты я не восстановлю»."
	if "closed_witness" in sources:
		note += " «Имя человека, который говорил под печатью, пусть остаётся у судей. Старостам нужны даты и места»."
	return note

static func audit_text(state: WorldState) -> String:
	var sources := _sources(state)
	var note := "Марта отряхивает полку и просит положить книгу подальше от мешков."
	if "convoy_invoice" in sources:
		note += " «Вот накладная. Во вторник приняли у Восточных ворот. Я могу расписаться за эту строку. Куда потом увезли весь груз, тут пусто»."
	elif "matched_gate_record" in sources:
		note += " «Для этой телеги сошлись метка и номер пропуска. Вот когда караул записал перегрузку у Восточных ворот. Получателя в книге нет»."
	else:
		note += " «Подписанной накладной на тот обоз у меня нет. Список приёмки сам по себе места выгрузки не даёт»."
	if "recovered_grain" in sources:
		note += " «Про шесть мер, найденных позже у речного склада, есть своя книга. Не записывай эти меры второй раз, пока сверяешь старую недостачу»."
	return note

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var sources := _sources(state)
	var east_gate := _route_verified(sources)
	var corrected := false
	var published := false
	var review_due := ""
	var summary := ""
	var outcome := ""
	match choice_id:
		"reconcile_grain_register":
			corrected = _can_correct(sources)
			if corrected:
				summary = "Запись о доставке через мост больше не служит подтверждением выдачи. Перегрузка у Восточных ворот записана отдельно."
				outcome = "Лада и Марта подписали сверку. Марек поставил рядом с прежней записью отметку о противоречии, а старостам выдал копию. Сохранили и старую строку, чтобы было видно, откуда взялся спор. Кто распорядился грузом после разгрузки, пока неизвестно."
				state.public_order = mini(100, state.public_order + 2)
				_react(state, "rural", 2, "Старостам выдали сверку, где отдельно отмечены подтверждённая разгрузка и спорная запись о доставке.")
			else:
				review_due = REVIEW_DUE
				summary = "Лада и Марта подписали список проверенных бумаг и пробелов. Следующая сверка назначена на январь."
				outcome = "Лада приложила свою выписку, Марта расписалась за бумаги из амбара. Гаврила забрал список того, что удалось сверить. Во вторую неделю января писец снова запросит подтверждение маршрута и выдачи."
				_react(state, "rural", 1, "Старосты получили список недостающих свидетельств и дату следующей сверки.")
		"publish_verified_excerpt":
			published = true
			summary = "Старосты услышали подтверждённую часть дела. Для решения о виновных оснований пока нет."
			outcome = "Марек прочёл выписку при старостах. %s Гаврила попросил лист для соседних дворов. В публичной копии остались только сведения, которые подтверждают документы." % _record_state(sources)
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, "На собрании прочли подтверждённую часть дела о зимнем обозе.")
		"independent_record_review":
			review_due = REVIEW_DUE
			summary = "Городской писец принял копии для независимой сверки во вторую неделю января."
			outcome = "Монету выдали на работу городского писца. Он сверит даты, места приёма и отметки о выдаче, а во вторую неделю января принесёт опись при старостах. Оригиналы остались у Марека."
			_react(state, "guilds", 1, "Старые записи об обозе передали на сверку городскому писцу с назначенным сроком.")
		"preserve_open_case":
			review_due = REVIEW_DUE
			summary = "Дело осталось открытым. На вторую неделю января назначен запрос недостающих записей."
			outcome = "Марек оставил дело открытым и записал, что спросить у караула и у старост. Гаврила забрал лист с датой следующей сверки. «Тогда дома скажу, что вы всё ещё ищете. На том и сойдёмся до января»."
	var cost: Dictionary = option["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"sources": sources,
		"verified_route": "east_gate" if east_gate else "unknown",
		"record_corrected": corrected,
		"excerpt_published": published,
		"lada_reviewed": _reviewed(state, "testimony_note"),
		"marta_reviewed": _reviewed(state, "grain_audit_note"),
		"review_due": review_due,
		"summary": summary
	}
	return outcome

static func _sources(state: WorldState) -> Array[String]:
	var facts := state.facts
	var sources: Array[String] = []
	if facts.get("father_warned_of_traitor", false):
		sources.append("carpenters_notice")
	if facts.get("bridge_receipt_found", false):
		sources.append("convoy_invoice")
	if facts.get("bridge_gate_log_copied", false):
		sources.append("gate_record")
		if facts.get("bridge_gate_log_matched", false):
			sources.append("matched_gate_record")
	if facts.get("independent_grain_audit_conducted", false) and "convoy_invoice" in sources:
		sources.append("independent_comparison")
	if facts.get("grain_restitution_result") in ["delivered", "in_reserve", "registered"]:
		sources.append("recovered_grain")
	match str(facts.get("bridge_testimony", "")):
		"sealed": sources.append("closed_witness")
		"public": sources.append("public_witness")
	return sources

static func _record_state(sources: Array[String]) -> String:
	if _can_correct(sources):
		return "В бумагах сошлись дата и перегрузка у Восточных ворот. Строка о доставке через мост этому противоречит. Из дальнейшего пути известно только то, что подтверждено отдельными расписками."
	if _route_verified(sources):
		return "У Восточных ворот записана перегрузка. Имени того, кто распорядился всеми мешками после этого, в бумагах нет."
	if "recovered_grain" in sources:
		return "В деле есть опись шести мер, найденных позже у речного склада. Она подтверждает находку. Дальнейший путь остальных мешков пока не восстановили."
	if "carpenters_notice" in sources:
		return "Письмо плотников противоречит записи о проезде по мосту. Где разгрузили телеги, ещё предстоит выяснить."
	return "У старост осталась просьба о недоставленном зерне. Для сверки нужны накладная с местом приёма и расписка о выдаче."

static func _route_verified(sources: Array[String]) -> bool:
	return "convoy_invoice" in sources or "matched_gate_record" in sources

static func _can_correct(sources: Array[String]) -> bool:
	return _route_verified(sources) and ("carpenters_notice" in sources or "independent_comparison" in sources)

static func _has_public_record(sources: Array[String]) -> bool:
	return _route_verified(sources) or "recovered_grain" in sources or "carpenters_notice" in sources

static func _reviewed(state: WorldState, note_key: String) -> bool:
	var chapter: Dictionary = state.facts.get("december1249_chapter", {})
	return not str(chapter.get(note_key, "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, gold: int = 0) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": gold})
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
