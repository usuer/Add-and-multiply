extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "millers_claim"
const TITLE := "Счёт мельника за помол"
const WORK_DEBT := 4
const GRAIN_OFFER := 3

static func is_direct_restitution(state: WorldState) -> bool:
	var restitution: Dictionary = state.story_timeline.resolved.get("grain_restitution", {})
	var route := str(restitution.get("choice", ""))
	var expected: String = {"villages": "delivered", "reserve": "in_reserve"}.get(route, "")
	return not expected.is_empty() and state.facts.get("grain_restitution_result") == expected

static func outstanding(state: WorldState) -> bool:
	if not is_direct_restitution(state):
		return false
	var invoice: Dictionary = state.facts.get(CASE_ID, {})
	var autumn: Dictionary = invoice.get("autumn_payment", {})
	if not autumn.is_empty():
		return int(autumn.get("remaining", 0)) > 0
	return invoice.is_empty() or (invoice.get("status") == "autumn_debt" and int(invoice.get("amount", WORK_DEBT)) > 0)

static func terms(state: WorldState) -> Dictionary:
	var invoice: Dictionary = state.facts.get(CASE_ID, {})
	if state.calendar.is_demo_complete() or not outstanding(state) or not invoice.is_empty():
		return {}
	var context := "Марек сверил расписку мельника с книгой работ. Двор принял три недели помола. Плата за работу — четыре монеты."
	if state.facts.get("grain_restitution_result") == "delivered":
		context += " Все шесть найденных мер уже у деревень."
	else:
		context += " Все шесть найденных мер зачислили в общий запас."
	context += "\n\n«Монеты нужны на жалованье, — говорит мельник. — Могу взять вместо них три меры зерна из амбара. Двоим работникам обещал муку в счёт части платы. Если и зерна нет, дайте бумагу, что заплатите с осенних сборов»."
	var coins := {"gold": WORK_DEBT}
	var grain := {"grain": GRAIN_OFFER}
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"pay_now": _option(state, "Оплатить помол из казны · %s" % RESOURCE_PRICE.caption(coins),
				RESOURCE_PRICE.shortfall(coins, {"gold": state.state_treasury})),
			"defer_to_autumn": _option(state, "Записать долг и назначить расчёт на осень"),
			"settle_in_grain": _option(state, "Отдать зерно из общего запаса · %s" % RESOURCE_PRICE.caption(grain),
				RESOURCE_PRICE.shortfall(grain, state.resources))
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var status := ""
	var amount := 0
	var outcome := ""
	var guilds := state.factions["guilds"] as FactionState
	var cycle := state.calendar.cycle
	match choice_id:
		"pay_now":
			state.state_treasury -= WORK_DEBT
			status = "paid"
			outcome = "Мельник пересчитал четыре монеты и расписался в получении. Марек закрыл счёт за помол отдельной записью. «До вечерней смены раздам жалованье», — сказал мельник и убрал монеты в кошель."
			guilds.react(cycle, 3, "Казна оплатила подтверждённый счёт мельника за помол.")
		"defer_to_autumn":
			status = "autumn_debt"
			amount = WORK_DEBT
			outcome = "Марек записал четыре монеты к расчёту из осенних сборов и выдал мельнику копию. «Покажу её рабочим. Срок они увидят, а чем платить до осени, мне ещё искать»."
			guilds.react(cycle, -1, "Мельник получил письменное признание долга. Жалованье придётся искать до осеннего расчёта.")
		"settle_in_grain":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - GRAIN_OFFER
			status = "grain_settlement"
			outcome = "Смотритель отвесил три меры из общего запаса. Мельник взял зерно в счёт помола и подписал, что по старой расписке ему больше не должны. Писарь внёс эту выдачу в книгу отдельной строкой."
			guilds.react(cycle, 2, "Мельник принял зерно из текущего запаса в счёт подтверждённого помола.")
	state.facts[CASE_ID] = {
		"status": status, "choice": choice_id, "title": option["title"], "outcome": outcome,
		"cycle": cycle, "amount": amount
	}
	return outcome

static func _option(state: WorldState, title: String, shortage: String = "") -> Dictionary:
	var reason := shortage if state.can_govern() else "Князю нужно восстановиться."
	return {"title": title, "enabled": reason.is_empty(), "reason": reason}
