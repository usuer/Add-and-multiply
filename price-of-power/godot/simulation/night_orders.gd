extends RefCounted

const TITLE := "Сверка ночных приказов"
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")

static func terms(state: WorldState) -> Dictionary:
	var night: Dictionary = state.story_timeline.resolved.get("night_of_second_seal", {})
	var route := str(night.get("choice", ""))
	if state.calendar.is_demo_complete() or route not in ["capital", "border", "expose", "neglected"]:
		return {}
	if state.facts.has("night_order_review") or state.facts.has("council_verdict"):
		return {}
	var evidence := _evidence(state, route)
	var context := "Марек просит проверить бумаги, по которым в ночь тревоги снимали караул у речных складов. %s" % evidence["context"]
	if state.facts.get("second_seal_order_proof", false):
		context += " Ранний подлог уже доказан. Эти бумаги нужно проверить отдельно."
	var enabled := state.can_govern()
	var closed_inquiry: bool = state.facts.get("new_rule") == "secret_purge"
	if closed_inquiry:
		context += " По вашему распоряжению имена участников этой проверки останутся в закрытой описи."
	return {
		"title": TITLE, "context": context,
		"options": {
			"open": {"title": "Сверить бумаги при старшинах и огласить, какие смены их приняли", "enabled": enabled and not closed_inquiry,
				"reason": "После приказа о закрытой проверке этот вариант недоступен." if closed_inquiry else ""},
			"sealed": {"title": "Сверить бумаги с писцом и закрыть имена караульных", "enabled": enabled}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var review := terms(state)
	var options: Dictionary = review.get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var night: Dictionary = state.story_timeline.resolved["night_of_second_seal"]
	var evidence := _evidence(state, str(night["choice"]))
	var result := "confirmed" if evidence["verified"] else "incomplete"
	var outcome := str(evidence["finding"])
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var guilds := state.factions["guilds"] as FactionState
	if choice_id == "open":
		outcome += " Старшины услышали вывод и узнали, что удалось установить о дежурных сменах. Имена закрытых свидетелей прежнего дела Марек не разглашал."
		if evidence["verified"]:
			guilds.react(state.calendar.cycle, 2, "Старшины смогли при всех проверить, какое распоряжение у складов оказалось подложным.")
		else:
			guilds.react(state.calendar.cycle, -1, "На открытой сверке старшины увидели, как мало осталось бумаг о ночной тревоге.")
		(state.factions["military"] as FactionState).react(state.calendar.cycle, -1, "После оглашения смен у складов караульные потребовали выслушать и тех, кто приносил грамоты.")
	else:
		outcome += " Марек запечатал список караульных и положил его рядом с протоколом. Старшины получили только вывод сверки."
		(state.factions["military"] as FactionState).react(state.calendar.cycle, 1, "Караульные передали свои показания писцу. Имена оставили в закрытой описи.")
	state.facts["night_order_review"] = {
		"choice": choice_id, "result": result, "outcome": outcome, "cycle": state.calendar.cycle,
		"choice_title": option["title"], "reactions": POLITICAL_BRIEF.reactions_since(state, reactions_before)
	}
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "night_order_review", "choice": choice_id, "result": result})
	return outcome

static func confirmed(state: WorldState) -> bool:
	var review: Dictionary = state.facts.get("night_order_review", {})
	return review.get("result") == "confirmed"

static func _evidence(state: WorldState, route: String) -> Dictionary:
	var facts := state.facts
	var joint: bool = facts.get("command_structure") == "joint"
	var runner := bool(facts.get("radomir_handover_ready", false))
	match route:
		"capital":
			return _source(
				"На отбитом складе сохранилась грамота, по которой начальнику велели увести смену. Марек принёс книгу исходящих приказов.",
				"Грамоту со склада сверили с книгой. Под этим номером значился приказ оставить караул на месте. Подмену одной грамоты установили. Кто прислал её к складу, пока неизвестно.", true)
		"border":
			if joint:
				return _joint_source("Грамоту отнесли в общий штаб до пожара.")
			if runner and (facts.get("river_night_help") == "gate_register" or facts.get("market_watch") == "inspectors"):
				return _source(
					"Связной переписал номер грамоты до пожара. У грузового поста сохранили второй список, где записали тот же приказ.",
					"Запись связного совпала со списком у грузового поста. По книге канцелярии под этим номером велели оставить смену, а принесённая грамота требовала её снять. Установили подмену одного приказа. Кто её устроил, пока неизвестно.", true)
			if runner:
				return _source(
					"Грамота сгорела, но связной успел выписать её номер. Марек просит проверить, есть ли ещё запись о её содержании.",
					"Номер связного нашли в книге канцелярии. Что именно велела сгоревшая грамота, подтвердить второй записью не удалось.")
			return _source(
				"После пожара у склада остались запись о смене и показание смотрителя. Саму грамоту он передал караулу и больше её не видел.",
				"Смотритель описал приказ, а в записи о смене есть время его исполнения. Оригинала или второй записи с текстом пока нет. Подтвердить подмену по этим материалам нельзя.")
		"expose":
			if bool(facts.get("miron_public_witnesses", false)):
				return _source(
					"Цеховые старшины сохранили бумагу, которую им отдали на площади, и свою выписку из книги приказов.",
					"Оба старшины подтвердили, какую грамоту получили ночью. В выписке под тем же номером найден совсем другой приказ. Подмену одной грамоты установили. Кто выписал или принёс её, ещё предстоит выяснить.", true)
			if joint:
				return _joint_source("К бумаге, которую принесли на площадь, приложили выписку общего штаба.")
			if facts.get("second_seal_order_proof", false) and facts.get("marek_copy_saved", false):
				return _source(
					"На площади Марек разложил ночную грамоту и сохранённую копию реестра. Получатель грамоты согласился назвать её номер.",
					"Получатель подтвердил номер бумаги, объявленной на площади. В сохранённой копии реестра этот номер принадлежит обычному пропуску. Подмена одной ночной грамоты подтверждена. Кто её изготовил, ещё предстоит выяснить.", true)
			if facts.get("market_watch") == "neighbors":
				return _source(
					"Лавочники узнали возчика и запомнили время, когда он принёс грамоту. Сама бумага после тревоги пропала.",
					"Слова лавочников совпали по времени. Кто отдал приказ, они не видели. Без самой грамоты или копии писец не смог проверить её по реестру.")
			return _source(
				"У глашатая осталась одна записанная на площади строка. У остальных листов пока не удалось установить, кто и когда их принёс.",
				"По оставшейся строке нашли похожий номер в книге. Кто и что предъявил караулу этой ночью, пока подтвердить нельзя.")
	return _source(
		"Караульный принёс два распоряжения о смене. Одно велит снять пост, другое вернуть людей. Кто и когда предъявил каждую бумагу на складе, он не видел.",
		"Писец записал оба распоряжения и показание о передаче ключей. Пока неизвестно, какую бумагу использовали при вывозе зерна и кто её принёс.")

static func _joint_source(context: String) -> Dictionary:
	return _source(context + " В общем штабе хранятся записи обеих служб.",
		"Грамоту сверили с книгами городской стражи и дружины. Ни в одной нет того распоряжения, которое предъявили у склада. Подмену одной грамоты установили. Кто отправил гонца, пока неизвестно.", true)

static func _source(context: String, finding: String, verified: bool = false) -> Dictionary:
	return {"context": context, "finding": finding, "verified": verified}
