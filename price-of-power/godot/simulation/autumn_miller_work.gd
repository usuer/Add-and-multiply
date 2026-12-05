extends RefCounted

const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const TITLE := "Осенний расчёт за зимний помол"
const FIRST_INSTALLMENT := 2

static func terms(state: WorldState) -> Dictionary:
	var claim: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	if not state.calendar.is_demo_complete() or not MILLERS_CLAIM.outstanding(state) or claim.has("autumn_payment"):
		return {}
	var context := "Марек поднял подтверждённый счёт за зимний помол. Казна ещё должна четыре монеты."
	if claim.get("status") == "autumn_debt":
		context = "Мельник принёс копию вашего обещания рассчитаться за зимний помол осенью. В книге ещё стоят четыре монеты к оплате."
	context += "\n\n«Дайте всё сейчас или хотя бы две монеты на жалованье. Если казна пуста, соглашусь подождать до конца сентября. Тогда своим снова придётся объяснять, почему расчёта нет»."
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"pay_now": _payment_option(state, "Закрыть счёт", MILLERS_CLAIM.WORK_DEBT),
			"installments": _payment_option(state, "Выдать первый взнос, две монеты оставить в долге", FIRST_INSTALLMENT),
			"extend": {"title": "Согласовать отсрочку всей суммы до конца сентября", "enabled": true}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var paid := 0
	var status := ""
	var result := ""
	var guilds := state.factions["guilds"] as FactionState
	match choice_id:
		"pay_now":
			paid = MILLERS_CLAIM.WORK_DEBT
			status = "paid"
			result = "Мельник пересчитал четыре монеты и подписал, что счёт закрыт. Марек подшил расписку к записи о помоле."
			guilds.react(state.calendar.cycle, 2, "Казна полностью оплатила зимний помол.")
		"installments":
			paid = FIRST_INSTALLMENT
			status = "installments"
			result = "Мельник принял две монеты. «Сегодня раздам тем, кто дольше ждёт». Марек записал первый взнос и оставил ещё две монеты к расчёту до конца сентября."
			guilds.react(state.calendar.cycle, 1, "Мельник получил часть платы за зимний помол и срок расчёта.")
		"extend":
			status = "extended"
			result = "Марек записал новый срок до конца сентября. Все четыре монеты остаются долгом. Мельник взял копию. «Пойду объясню своим, что выдачи сегодня не будет»."
			guilds.react(state.calendar.cycle, -1, "Зимний счёт мельника остался целиком неоплаченным по новой отсрочке.")
	state.state_treasury -= paid
	var claim: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	claim["amount"] = MILLERS_CLAIM.WORK_DEBT
	claim["autumn_payment"] = {"status": status, "paid": paid, "remaining": MILLERS_CLAIM.WORK_DEBT - paid}
	state.facts[MILLERS_CLAIM.CASE_ID] = claim
	return result

static func _payment_option(state: WorldState, title: String, cost: int) -> Dictionary:
	var payment := {"gold": cost}
	var reason := RESOURCE_PRICE.shortfall(payment, {"gold": state.state_treasury})
	return {"title": "%s · %s сейчас" % [title, RESOURCE_PRICE.caption(payment)], "enabled": reason.is_empty(), "reason": reason}
