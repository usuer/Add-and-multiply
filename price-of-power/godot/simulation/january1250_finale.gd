extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "january1250_last_seal"
const FACT := "january1250_finale"
const TITLE := "Последняя печать"
const VERDICT_FACT := "january1250_verdict"
const CHAPTER_FACT := "january1250_chapter"
const ROOM_COST := 2
const DECEMBER_BREAD := preload("res://simulation/december1249_bread.gd")

static func terms(state: WorldState) -> Dictionary:
	var verdict: Dictionary = state.facts.get(VERDICT_FACT, {})
	if state.facts.has(FACT) or not verdict.has("choice"):
		return {}
	var housing := _housing(state.facts)
	var family_debt := _family_debt(state.facts)
	var status := _winter_status(state.facts)
	var context := "Утром старосты уезжают из Ардена. Гаврила пришёл за итоговой грамотой. «Когда ваш отец послал за обозом, я ему поверил. Сегодня мне надо сказать людям, кто распишется за следующую телегу»."
	context += "\n\n" + str(verdict.get("summary", "")) + " " + status
	var available := {"gold": state.state_treasury}
	var options := {
		"set_public_register": _option("Сделать выдачи открытыми и требовать подпись получателя"),
		"keep_court_register": _option("Сохранять расписки у судей и подтверждать выдачу второй подписью")
	}
	if not str(state.facts.get(CHAPTER_FACT, {}).get("finale_note", "")).is_empty():
		options["give_village_copy"] = _option("Отдавать вторую копию старостам и дать им право оспаривать выдачу")
	if housing > 0:
		context += " Хозяйка у ворот оставила ключ от комнаты для одной семьи до весны."
		options["secure_winter_room"] = _option("Оплатить жильё до весны и оставить новую книгу у канцелярии", {"gold": ROOM_COST}, available)
	if family_debt > 0:
		context += " В книге Марека ещё лежит семейная расписка. По ней казна должна вернуть %s." % RESOURCE_PRICE.caption({"gold": family_debt})
		options["repay_family_bond"] = _option("Закрыть семейную расписку и оставить новую книгу у канцелярии", {"gold": family_debt}, available)
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var family_away: bool = state.facts.get("family_security") in ["breached", "country_cloister"]
	var verdict: Dictionary = state.facts.get(VERDICT_FACT, {})
	var words := "Лада держит две одинаковые копии. «Пусть Гаврила возьмёт одну к себе. Тогда, если очередной писарь впишет выдачу без старосты, людям будет что предъявить»."
	if family_away:
		words += " Она убирает перо. «Адела написала, что Всеволод теперь сам запирает ставни перед сном. Я не стану ему объяснять, что от одной задвижки всё в порядке. С книгой ведь то же самое»."
	elif verdict.get("record_corrected", false) and state.facts.get("father_warned_of_traitor", false):
		words += " Лада кладёт на вторую копию образец подписи. «Ты помнишь, с чего мы начали? Тогда и отец сказал, что подпись похожа на его. Пусть у получателя теперь будет свой лист»."
	else:
		words += " «Отдай ему то, за что сам готов поставить имя. Пусть у него будет бумага, которую можно показать дома»."
	return words

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var verdict: Dictionary = state.facts[VERDICT_FACT]
	var housing: int = _housing(state.facts)
	var family_debt := _family_debt(state.facts)
	var caretaker := "chancery"
	var governing_rule := "single_crown_book"
	var family_paid := 0
	var household_housed := 0
	var scene := ""
	var summary := ""
	match choice_id:
		"set_public_register":
			governing_rule = "open_recipients_book"
			scene = "Писарь выносит книгу на стол у весов. Гаврила проверяет пустое место для подписи. «Теперь я дождусь мешков. Тогда и распишусь». Вы отдаёте ему запечатанный лист с решением."
			summary = "Канцелярия открыла книгу выдач. Старосты смогут сверять её на торгу, а запись о получении теперь требует подписи получателя."
			_react(state, "rural", 3, "Получатели получили возможность сверять открытый список выдач.")
			_react(state, "nobility", -2, "Княжеские выдачи стали видны старостам.")
			state.public_order = mini(100, state.public_order + 2)
		"keep_court_register":
			caretaker = "judges"
			governing_rule = "dual_court_signature"
			scene = "У весов судья и амбарщик кладут рядом две копии. Марек протягивает княжескую печать, затем снимает ладонь. Судья дожидается кивка Гаврилы, прежде чем принять лист."
			summary = "Судьи приняли свою копию книги выдач. Исправлять или подтверждать запись будут вместе с амбарщиком."
			_react(state, "clergy", 2, "Судьи получили собственную копию книги и право отказать в одиночной подписи.")
			_react(state, "guilds", -2, "Возчики теперь ждут две подписи при спорной выдаче.")
			state.public_order = mini(100, state.public_order + 1)
		"give_village_copy":
			caretaker = "village_and_chancery"
			governing_rule = "village_counterpart"
			scene = "У воза Гаврила замечает, что Лада вложила ему две грамоты. Одну он отдаёт соседнему старосте. «Держи у себя. Если у меня сгорит дом, всё равно будет куда прийти за листом»."
			summary = "Старостам выдали вторую книгу и право оспаривать записи. Княжеская канцелярия приняла первый встречный лист."
			_react(state, "rural", 4, "Деревни получили собственную копию книги и право оспаривать отметки о выдаче.")
			_react(state, "nobility", -3, "Старосты получили право оспаривать записи княжеской канцелярии.")
			(state.characters["sister"] as CharacterState).remember(state.calendar.cycle, FACT, "Ты дал старостам собственную книгу, которую двор не может забрать для сверки.", {"trust": 2})
		"secure_winter_room":
			household_housed = 1
			housing -= household_housed
			scene = "Гаврила встречает жильцов у дверей. Хозяйка приняла плату до весны. Мальчик оббивает снег с сапог, а мать уже принесла к печи мокрые рукавицы. Гаврила забирает расписку о плате."
			summary = "Одна семья получила ключ и ночлег до весны. Новую книгу выдач хранит канцелярия."
			_react(state, "rural", 2, "Двор оплатил комнату одной семье из декабрьского списка.")
			state.public_health = mini(100, state.public_health + 1)
		"repay_family_bond":
			family_paid = int(cost["gold"])
			state.family_treasury += family_paid
			scene = "Марек открывает сундук с семейными расписками. Вы кладёте рядом два листа, квитанцию о возврате денег и решение для Гаврилы. «В обеих книгах напишите, кто кому заплатил»."
			summary = "Казна вернула семейный долг, а Аделе выдали расписку об оплате. Новую книгу выдач хранит канцелярия."
			(state.characters["spouse"] as CharacterState).remember(state.calendar.cycle, FACT, "Семейную расписку закрыли отдельной выплатой из казны.", {"trust": 3})
	state.state_treasury -= int(cost.get("gold", 0))
	var shortfall := int(verdict.get("rural_shortfall_remaining", 0))
	var bread: Dictionary = state.facts.get("december1249_year_end", {})
	var bread_left := maxi(0, int(bread.get("bread_groups_total", 0)) - int(bread.get("bread_groups_served", 0))) * DECEMBER_BREAD.HOUSEHOLDS_PER_GROUP
	var closure := _final_word(state.facts, verdict, housing, bread_left)
	state.facts[FACT] = {
		"choice": choice_id,
		"ending_id": choice_id,
		"paid": cost.duplicate(),
		"summary": summary,
		"closing_scene": scene + "\n\n" + closure,
		"governing_rule": governing_rule,
		"register_custodian": caretaker,
		"convoy_register_custodian": verdict.get("register_custodian", "chancery"),
		"old_grain_remaining": shortfall,
		"winter_housing_remaining": housing,
		"winter_households_housed": household_housed,
		"winter_bread_waiting": bread_left,
		"family_debt_paid": family_paid,
		"family_debt_remaining": family_debt - family_paid
	}
	return summary

static func closing_scene(state: WorldState) -> String:
	return str(state.facts.get(FACT, {}).get("closing_scene", ""))

static func ending_caption(state: WorldState) -> String:
	var ending := str(state.facts.get(FACT, {}).get("ending_id", ""))
	const CAPTIONS := {
		"set_public_register": "Книга на площади",
		"keep_court_register": "Книга у судей",
		"give_village_copy": "Копия у старост",
		"secure_winter_room": "Комната до весны",
		"repay_family_bond": "Семейная расписка"
	}
	return CAPTIONS.get(ending, "Последняя печать")

static func _housing(facts: Dictionary) -> int:
	var year_end: Dictionary = facts.get("december1249_year_end", {})
	return maxi(0, int(year_end.get("winter_housing_pending", 0)))

static func _family_debt(facts: Dictionary) -> int:
	if facts.get("family_debt_status") == "repaid":
		return 0
	return maxi(0, int(facts.get("debt_to_family", 0)))

static func _winter_status(facts: Dictionary) -> String:
	var housing := _housing(facts)
	var bread: Dictionary = facts.get("december1249_year_end", {})
	var text := "Декабрьскую выдачу хлеба и жильё Гаврила вёл на отдельных листах."
	if int(bread.get("bread_groups_served", 0)) < int(bread.get("bread_groups_total", 0)):
		text += " В хлебной очереди остались семьи."
	if housing > 0:
		text += " Жильё до весны всё ещё нужно %s." % _households(housing)
	return text

static func _final_word(facts: Dictionary, verdict: Dictionary, housing: int, bread_left: int) -> String:
	var text := "Гаврила увёз решение по зимнему обозу."
	if verdict.get("record_corrected", false):
		text += " Отметку о выдаче деревням исправили. В описи осталась подтверждённая часть пути и то, что суду удалось узнать о мешках."
	else:
		text += " Спорную отметку о выдаче сохранили вместе с решением суда."
	var shortfall := int(verdict.get("rural_shortfall_remaining", 0))
	if shortfall > 0:
		text += " В отдельной ведомости осталось возместить %s." % RESOURCE_PRICE.caption({"grain": shortfall})
	elif int(verdict.get("grain_issued", 0)) > 0:
		text += " Семьи получили недостающее зерно по новой расписке."
	if housing > 0:
		text += " К концу совета жильё до весны всё ещё нужно %s." % _households(housing)
	if bread_left > 0:
		text += " В декабрьской очереди за хлебом остались %d из %d семей." % [bread_left, int(facts.get("december1249_year_end", {}).get("bread_groups_total", 0)) * DECEMBER_BREAD.HOUSEHOLDS_PER_GROUP]
	if facts.get("family_security") in ["breached", "country_cloister"]:
		text += " Копию вы велите отвезти Аделе за город. Дети уже знают, чья подпись теперь стоит на грамоте."
	elif facts.get("father_warned_of_traitor", false):
		text += " Вечером Всеволод просит показать грамоту. «Эта подпись твоя?» — спрашивает он. На этот раз вы отвечаете сразу."
	return text

static func _households(amount: int) -> String:
	return "одной семье" if amount == 1 else "%d семьям" % amount

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var reason := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": reason.is_empty(), "reason": reason, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
