extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "january1250_convoy_verdict"
const FACT := "january1250_verdict"
const TITLE := "Решение по зимнему обозу"
const REVIEW_FACT := "january1250_review"

static func terms(state: WorldState) -> Dictionary:
	var review: Dictionary = state.facts.get(REVIEW_FACT, {})
	if state.facts.has(FACT) or not review.has("choice"):
		return {}
	var shortage := _rural_shortfall(state.facts)
	var level := str(review.get("documentary_level", "insufficient"))
	var options := {
		"publish_finding": _option("Огласить вывод и признать ответственность двора перед деревнями")
	}
	var context := "Гаврила привёл двух старост. «В наших книгах до сих пор стоит, что тот зимний обоз дошёл. Люди думают, будто мы приняли мешки и оставили их себе. Я хочу увезти домой решение с твоей печатью»."
	context += "\n\n" + _finding(level, review)
	if level == "custody":
		options["transfer_register_to_judges"] = _option("Сохранить вывод сверки и передать подлинники судьям")
	if shortage > 0:
		var grain := int(state.resources.get("grain", 0))
		context += " В отдельной ведомости Гаврилы остаётся невыплаченная компенсация объёмом %s." % _measures(shortage)
		options["pay_rural_shortfall"] = _option("Выдать Гавриле остаток компенсации из общего амбара", {"grain": shortage}, {"grain": grain})
		if (state.factions["guilds"] as FactionState).disposition >= 0:
			options["guild_settlement"] = _option("Принять зерно цеха в счёт старой выдачи и уступить одну лавку до оттепели")
			context += " Хлебный цех согласен покрыть весь остаток из своих закромов. Он просит лавку без платы до оттепели. Нынешнему лавочнику придётся освободить её."
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var review: Dictionary = state.facts[REVIEW_FACT]
	var level := str(review.get("documentary_level", "insufficient"))
	var shortage := _rural_shortfall(state.facts)
	var delivered := 0
	var corrected := bool(review.get("record_corrected", false))
	var contradiction := bool(review.get("contradiction_verified", false))
	var scope := str(review.get("public_scope", "limits"))
	var custodian := "chancery"
	var trade_privilege := ""
	var summary := ""
	var outcome := ""
	match choice_id:
		"publish_finding":
			corrected = corrected or contradiction
			scope = _published_scope(scope, level)
			summary = "Двор передал деревням подписанный вывод по обозу. В нём отдельно записаны подтверждённые сведения и спорная отметка о выдаче."
			outcome = "Вы прочли вывод сами. «Искать мешки поручил мой отец. За ответ перед вами отвечаю я». Марек дал каждому старосте копию с вашей подписью."
			if corrected:
				outcome += " В книге поставили помету об ошибочной отметке. Старую строку сохранили рядом, чтобы её можно было сверить."
			else:
				outcome += " В книге поставили помету, что прежняя строка о выдаче остаётся спорной."
			_react(state, "rural", 3, "Старосты получили подписанный вывод князя о спорной выдаче.")
			_react(state, "nobility", -2, "Князь огласил дело о старом обозе при старостах.")
		"pay_rural_shortfall":
			delivered = int(cost["grain"])
			state.resources["grain"] = int(state.resources["grain"]) - delivered
			summary = "Гаврила получил остаток компенсации из общего запаса. Выдачу записали отдельно от старого обоза."
			outcome = "Марта отмерила зерно при старостах. Гаврила подписал новую расписку. «Эту я подпишу. Мешки стоят у телеги. За те не распишусь». Марек скрепил его слова рядом с отметкой о компенсации."
			_react(state, "rural", 3, "Старосты получили весь оставшийся долг по отдельной ведомости.")
			state.public_health = mini(100, state.public_health + 1)
		"transfer_register_to_judges":
			corrected = corrected or contradiction
			custodian = "judges"
			summary = "Судьи забрали подлинники в свою опись. Канцелярия лишилась права менять запись одна."
			outcome = "Судья положил опись поперёк открытой книги. «Печать у вас, запись у меня. Отныне ни вы, ни я в одиночку её не сменим». Старостам выдали заверенные копии исправленной строки."
			if not corrected:
				outcome = "Судья положил опись поперёк открытой книги. «Печать у вас, запись у меня. Отныне ни вы, ни я в одиночку её не сменим». Старостам выдали копию с отметкой, что доставка всего обоза остаётся спорной."
			_react(state, "clergy", 2, "Два хранителя получили независимый доступ к подлинникам дела.")
			_react(state, "nobility", -3, "Судьи забрали подлинники. Двор утратил право сам менять распоряжение.")
			state.public_order = mini(100, state.public_order + 2)
		"guild_settlement":
			delivered = shortage
			trade_privilege = "one_stall_until_thaw"
			summary = "Хлебный цех выдал остаток долга зерном и получил одну лавку без платы до оттепели."
			outcome = "Лавочник сложил ключ от своей доски на весы. Писарь вручил его старшине цеха. Через час Гаврила расписался за зерно из цеховых закромов. «Своим я скажу, кто привёз. Про зимний обоз всё равно спросят»."
			_react(state, "guilds", 4, "Хлебный цех получил торговое место за доставку зерна.")
			_react(state, "rural", 1, "Цех привёз недостающие меры. Старосты потребовали сохранить спорную запись.")
			state.public_order = maxi(0, state.public_order - 1)
	var protected_witness: bool = bool(review.get("witness_identity_protected", false)) \
		or state.facts.get("bridge_testimony") == "sealed" or state.facts.get("savva_fate") == "protected_witness"
	if protected_witness:
		outcome += " Имён из закрытых показаний в копиях нет."
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"documentary_level": level,
		"route_verified": review.get("route_verified", "unknown"),
		"contradiction_verified": contradiction,
		"record_corrected": corrected,
		"public_scope": scope,
		"witness_identity_protected": protected_witness,
		"grain_issued": delivered,
		"rural_shortfall_before": shortage,
		"rural_shortfall_remaining": shortage - delivered,
		"trade_privilege": trade_privilege,
		"register_custodian": custodian,
		"summary": summary,
		"result": outcome
	}
	return outcome

static func _rural_shortfall(facts: Dictionary) -> int:
	# Only the earlier order for extra grain created a measurable three-measure commitment.
	var shortage := 0
	var repair := str(facts.get("rural_repair", ""))
	var share := StoryTimeline.RURAL_GRAIN_SHARE
	if repair == "winter_credit" and facts.has("autumn_grain_delivery"):
		shortage = clampi(share - int(facts["autumn_grain_delivery"]), 0, share)
	elif repair in ["", "missed"] and (facts.get("grain_debt_verdict") == "creditor" \
			or facts.get("autumn_grain_verdict", {}).get("choice") == "creditor" or facts.get("grain_restitution_result") == "in_reserve"):
		shortage = share
	var relief: Dictionary = facts.get("autumn_relief_detail", {})
	if relief.get("status") in ["delivered", "delivered_on_credit"]:
		shortage = maxi(0, shortage - int(relief.get("amount", 0)))
	return shortage

static func _finding(level: String, review: Dictionary) -> String:
	if level == "custody":
		var finding := "Сверка связала перегрузку у Восточных ворот с шестью мерами зерна, найденными у речного склада."
		if review.get("contradiction_verified", false) or review.get("record_corrected", false):
			return finding + " В записи о доставке нашли противоречие. Кто распорядился мешками, суд не установил."
		return finding + " Дальнейший путь остальных мешков остаётся неизвестным."
	if level == "route" or review.get("route_verified") == "east_gate":
		return "Сверка подтвердила перегрузку у Восточных ворот. Дальнейший путь мешков и имя того, кто ими распорядился, остались в споре."
	return "В суде есть жалоба и старая отметка о выдаче. Сохранившихся бумаг не хватило, чтобы установить путь обоза."

static func _published_scope(previous: String, level: String) -> String:
	if previous == "custody" or level == "custody":
		return "custody"
	if previous == "route" or level == "route":
		return "route"
	return "limits"

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var reason := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": reason.is_empty(), "reason": reason, "cost": cost}

static func _measures(amount: int) -> String:
	return RESOURCE_PRICE.caption({"grain": amount})

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
