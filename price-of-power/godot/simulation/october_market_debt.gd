extends RefCounted

const OCTOBER_MILL := preload("res://simulation/october_mill.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "market_debt"
const FACT := "october_market_debt"
const TITLE := "Мельник пришёл на торг"

static func outstanding_balance(state: WorldState) -> int:
	var opening_balance := OCTOBER_MILL.outstanding_balance(state)
	var fair_receipt: Dictionary = state.facts.get(FACT, {})
	return clampi(int(fair_receipt.get("remaining", opening_balance)), 0, opening_balance)

static func terms(state: WorldState) -> Dictionary:
	var chapter: Dictionary = state.facts.get("october_chapter", {})
	var first_receipt: Dictionary = state.facts.get(OCTOBER_MILL.FACT, {})
	var amount := outstanding_balance(state)
	var acknowledged: bool = first_receipt.get("status") == "acknowledged"
	if int(chapter.get("week", 0)) != 3 or chapter.get("finished", false) or state.facts.has(FACT):
		return {}
	if amount <= 0 or not (acknowledged or chapter.get("mill_missed", false)):
		return {}
	var payment := {"gold": amount}
	var price := RESOURCE_PRICE.caption(payment)
	var shortage := RESOURCE_PRICE.shortfall(payment, {"gold": state.state_treasury})
	var context := "Мельник дождался торга и положил расписку на прилавок. «Я с работниками к вам приходил. Ответа мы так и не дождались. Пусть теперь старшины послушают»."
	if acknowledged:
		context = "Мельник принёс на торг копию, которую Марек прочёл при работниках. «Сумму вы признали. С тех пор ни денег, ни срока. Давайте сегодня решим»."
	context += "\n\nЗа зимний помол в книге осталось %s. Старшина хлебного ряда готов рассчитаться с мельником из цеховой кассы. Взамен он просит одну свободную княжескую лавку без платы на %d ближайших торга." % [price, amount]
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"pay_now": {"title": "Оплатить зимний помол из казны · " + price, "enabled": shortage.is_empty(), "reason": shortage},
			"lease_stall": {"title": "Дать цеху лавку на %d торга, чтобы он выплатил долг" % amount, "enabled": true},
			"leave_open": {"title": "Дать мельнику слово на торге. Оставить долг в книге", "enabled": true}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var amount := outstanding_balance(state)
	var receipt := {
		"choice": choice_id, "status": "", "amount": amount,
		"treasury_paid": 0, "guild_paid": 0, "remaining": amount, "stall_market_days": 0
	}
	var guilds := state.factions["guilds"] as FactionState
	var cycle := state.calendar.cycle
	var outcome := ""
	match choice_id:
		"pay_now":
			state.state_treasury -= amount
			receipt.merge({"status": "treasury_paid", "treasury_paid": amount, "remaining": 0}, true)
			guilds.react(cycle, 2, "Казна полностью оплатила старый зимний помол на торге.")
			outcome = "Мельник пересчитал монеты у прилавка. Работникам тут же отдал жалованье, а Мареку вернул расписку. «Убирай в закрытые. За зиму мы в расчёте»."
		"lease_stall":
			receipt.merge({"status": "guild_settled", "guild_paid": amount, "remaining": 0, "stall_market_days": amount}, true)
			guilds.react(cycle, 2, "Хлебный цех оплатил мельнику зимний помол и получил временную лавку.")
			outcome = "Старшина открыл цеховую кассу и выплатил весь остаток. Мельник расписался в получении. Ключ от свободной лавки передали цеху на %d ближайших торга. Марек закрыл строку о помоле." % amount
		"leave_open":
			receipt["status"] = "unpaid"
			guilds.react(cycle, -2, "Старшины услышали подтверждение просрочки по зимнему помолу. На торге мельнику так и не заплатили.")
			outcome = "Мельник вслух прочёл расписку, а Марек подтвердил сумму. Работники разошлись без платы. Старшина подвинул ключ обратно к Мареку. «Раз двор даже сейчас не назначил срока, я за него больше не ручаюсь»."
	state.facts[FACT] = receipt
	return outcome
