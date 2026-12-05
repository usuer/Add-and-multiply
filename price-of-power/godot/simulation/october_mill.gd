extends RefCounted

const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "mill_account"
const FACT := "october_mill_payment"
const TITLE := "Просроченный счёт мельника"

static func outstanding_balance(state: WorldState) -> int:
	if not state.calendar.is_demo_complete() or not MILLERS_CLAIM.is_direct_restitution(state):
		return 0
	var claim: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	var september: Dictionary = claim.get("autumn_payment", {})
	var agreed := clampi(int(september.get("remaining", 0)), 0, MILLERS_CLAIM.WORK_DEBT)
	var october: Dictionary = state.facts.get(FACT, {})
	return clampi(int(october.get("remaining", agreed)), 0, agreed)

static func terms(state: WorldState) -> Dictionary:
	var amount := outstanding_balance(state)
	if amount == 0 or state.facts.has(FACT):
		return {}
	var grain := _grain_price(amount)
	var context := "Срок расчёта за зимний помол истёк в конце сентября. Марек сверил расписки. Остаток по старому счёту — %s." % RESOURCE_PRICE.caption({"gold": amount})
	context += "\n\nМельник привёл двоих работников. «Я им день выплаты уже называл. Дайте деньги или зерно, они смолют его для своих дворов. А если платить нечем, скажите при них, сколько двор мне должен. Надоело одному за вашу расписку краснеть»."
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"pay_now": _payment("Закрыть счёт монетами", {"gold": amount}, {"gold": state.state_treasury}),
			"pay_grain": _payment("Закрыть счёт зерном из княжеского амбара", {"grain": grain}, state.resources),
			"acknowledge": {"title": "Подтвердить просрочку при работниках · долг останется", "enabled": true}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var amount := outstanding_balance(state)
	var paid := 0
	var grain := 0
	var remaining := 0
	var status := ""
	var outcome := ""
	var reaction := ""
	var disposition := 0
	match choice_id:
		"pay_now":
			paid = amount
			status = "paid"
			outcome = "Мельник пересчитал монеты и тут же позвал работников к столу. Марек принял расписку. По старому помолу казна рассчиталась."
			reaction = "Казна полностью оплатила просроченный счёт за зимний помол."
			disposition = 2
		"pay_grain":
			grain = _grain_price(amount)
			status = "grain_settlement"
			outcome = "Работники сами придерживали мешок у весов. Мельник взял зерно и расписался, что зимний помол оплачен. Марек зачеркнул остаток в книге."
			reaction = "Мельник принял зерно из княжеского амбара в счёт старого помола."
			disposition = 1
		"acknowledge":
			remaining = amount
			status = "acknowledged"
			outcome = "Марек прочёл сумму при работниках и выдал им копию записи. Один спросил, успеет ли купить муку до следующего торга. Мельник покачал головой. Срок выплаты ему пока не назвали."
			reaction = "Двор признал просрочку при работниках мельницы. Счёт за зимний помол остался неоплаченным."
			disposition = -2
	state.state_treasury -= paid
	if grain > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - grain
	state.facts[FACT] = {"status": status, "amount": amount, "paid": paid, "grain": grain, "remaining": remaining}
	var guilds := state.factions["guilds"] as FactionState
	guilds.react(state.calendar.cycle, disposition, reaction)
	return outcome

static func _grain_price(coins: int) -> int:
	return ceili(float(coins * MILLERS_CLAIM.GRAIN_OFFER) / MILLERS_CLAIM.WORK_DEBT)

static func _payment(title: String, cost: Dictionary, available: Dictionary) -> Dictionary:
	var reason := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": "%s · %s" % [title, RESOURCE_PRICE.caption(cost)], "enabled": reason.is_empty(), "reason": reason}
