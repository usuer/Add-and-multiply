extends RefCounted

const SUPPLY := preload("res://simulation/january_supply.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "bread_until_payday"
const FACT := "january_bread_until_payday"
const TITLE := "Хлеб до получки"
const FAMILIES_TOTAL := 3

static func terms(state: WorldState) -> Dictionary:
	var delivery: Dictionary = state.facts.get(SUPPLY.FACT, {})
	var bakeries_supplied := int(delivery.get("bakeries_supplied", -1))
	if state.facts.has(FACT) or not delivery.get("finished", false) or bakeries_supplied not in [0, 1, 2]:
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(bakeries_supplied),
		"options": {
			"buy_family_bread": _option("Купить хлеб для всех трёх семей из казны", {"gold": 2}, available),
			"exchange_for_firewood": _option("Дать пекарям дрова взамен хлеба для трёх семей", {"wood": 2}, available),
			"guild_credit": _option("Предложить семьям хлеб в долг под поручительство старшины", {}, available)
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var delivery: Dictionary = state.facts[SUPPLY.FACT]
	var bakeries_supplied := int(delivery["bakeries_supplied"])
	var payment: Dictionary = option["cost"]
	var served := FAMILIES_TOTAL
	var on_credit := 0
	var outcome := ""
	match choice_id:
		"buy_family_bread":
			_react(state, "guilds", 1, "Пекарь получил оплату за хлеб к сроку расчёта на пристани.")
			_react(state, "rural", 2, "Три семьи грузчиков получили хлеб до получки.")
			outcome = "Пекарю выдали две монеты. К вечеру три семьи забрали хлеб по списку и ничего за него не должны. «В понедельник хоть за солью смогу сходить», — сказала одна из женщин у прилавка."
		"exchange_for_firewood":
			_react(state, "guilds", 2, "Пекари получили дрова на следующую топку за хлеб для семей с пристани.")
			_react(state, "rural", 1, "Три семьи грузчиков получили хлеб в обмен на княжеские дрова.")
			outcome = "Со двора привезли дрова, а пекарь передал трём семьям хлеб без платы. Оставшиеся поленья убрали под навес для утренней топки."
		"guild_credit":
			served = 1 + bakeries_supplied
			on_credit = served
			_react(state, "guilds", 1, "Старшина поручился перед пекарями за хлеб, отпущенный в долг до получки.")
			if served == FAMILIES_TOTAL:
				_react(state, "rural", 1, "Все три семьи получили хлеб в долг до дня расчёта на пристани.")
			else:
				_react(state, "rural", -1, "Поручительства хватило только на часть семей с пристани.")
			outcome = "Пекари отпустили хлеб в долг. Его получили %d из %d семей. Договорились заплатить в понедельник, когда грузчики получат деньги. Если кто-то не сможет вернуть долг, за него ответит старшина." % [served, FAMILIES_TOTAL]
	if served == FAMILIES_TOTAL:
		state.public_health = mini(100, state.public_health + 1)
	state.state_treasury -= int(payment.get("gold", 0))
	if payment.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(payment["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": payment.duplicate(),
		"bakeries_supplied": bakeries_supplied,
		"families_served": served,
		"families_total": FAMILIES_TOTAL,
		"bread_credit_families": on_credit,
		"credit_due": "third_january_week_monday" if on_credit > 0 else ""
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var receipt: Dictionary = state.facts.get(FACT, {})
	match str(receipt.get("choice", "")):
		"buy_family_bread":
			return "Грузчик с пристани зашёл после смены и потянулся за кошелём. Пекарь сверился со списком. «За вас уже заплатили. Берите, пока тёплый»."
		"exchange_for_firewood":
			return "С утра у пекарни снова пахнет хлебом. Один из грузчиков заносит под навес полено, скатившееся с вязанки. «Это на завтра?» Пекарь кивает и подаёт ему вчера отложенный хлеб для семьи."
		"guild_credit":
			var served := int(receipt.get("families_served", 0))
			if served < FAMILIES_TOTAL:
				return "Пекарь провёл черту под списком должников. «Вернётесь в понедельник, как рассчитают». У прилавка ещё ждут те, кому сегодня хлеба в долг не дали."
			return "Последний грузчик забрал хлеб. Пекарь поставил рядом с его именем галочку и закрыл книгу. «В понедельник, после расчёта. Раньше не жду»."
	return ""

static func _context(bakeries_supplied: int) -> String:
	var arrival: String = [
		"На прошлой неделе ни одна заречная пекарня не получила муку. Теперь подъём проходим, и мельник привёз им муку под расписку.",
		"На прошлой неделе муку получила одна из двух заречных пекарен. Вторая снова открылась сегодня: мельник наконец довёз её мешки.",
		"Обе заречные пекарни получили муку вовремя и снова пекут."
	][bakeries_supplied]
	var credit: String = [
		"Старшина готов поручиться только за одну семью. Пекари ещё сами должны мельнику за муку.",
		"Старшина готов поручиться за две семьи. Больше хлеба в долг пекари сейчас дать не согласны.",
		"Мука есть у обеих пекарен. Старшина берётся поручиться за все три семьи."
	][bakeries_supplied]
	return "%s К пекарю пришли три семьи с причала. Грузчики получат плату только в понедельник, а дома хлеба уже нет. «Я могу отпустить сегодня. Только скажите, с кого потом деньги спрашивать», — говорит пекарь.\n\nКазна может оплатить хлеб или дать дрова для печей в обмен на него. %s" % [arrival, credit]

static func _option(title: String, cost: Dictionary, available: Dictionary) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
