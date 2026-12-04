extends RefCounted

const TITLE := "Первые сборы осеннего торга"
const FAIR_RECEIPTS := 1

static func terms(state: WorldState) -> Dictionary:
	var delivery: Dictionary = state.facts.get("autumn_relief_detail", {})
	var cost := int(delivery.get("future_cost", 0))
	if delivery.get("status") != "delivered_on_credit" or delivery.get("payment") != "first_receipts" or cost <= 0:
		return {}
	if state.facts.has("autumn_market_resolution"):
		return {}
	var context := "Дожди размыли дорогу к площади. На первом торге с приезжих собрали одну монету. Писарь положил её отдельно, как вы обещали мельнику, и показал ему книгу. За привезённое Гавриле зерно двор должен %s." % _coins(cost)
	var shortfall := cost - FAIR_RECEIPTS
	if shortfall == 0:
		context += "\n\n«Этого хватит», — говорит мельник. Он готов расписаться при писце, что больше ничего не должен ждать."
		return {"title": TITLE, "context": context, "options": {
			"close_from_tolls": {"title": "Отдать монету со сборов и закрыть счёт", "enabled": true}
		}}
	context += "\n\nЕсли отдать мельнику монету со сборов, останется заплатить %s. «Могу дождаться следующего торга, — говорит он. — До расчёта новых мешков в долг не дам»." % _coins(shortfall, true)
	var payment := {"title": "Отдать сборы и доплатить из казны · %s" % _coins(shortfall), "enabled": state.state_treasury >= shortfall}
	if not payment["enabled"]:
		payment["reason"] = "Для доплаты в казне не хватает %s." % _coins(shortfall - state.state_treasury, false, true)
	return {"title": TITLE, "context": context, "options": {
		"make_up_shortfall": payment,
		"carry_shortfall": {"title": "Отдать только сборы и оставить остаток долга до следующего торга", "enabled": true}
	}}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not bool(option.get("enabled", false)):
		return ""
	var delivery: Dictionary = state.facts["autumn_relief_detail"]
	var shortfall := int(delivery["future_cost"]) - FAIR_RECEIPTS
	var top_up := shortfall if choice_id == "make_up_shortfall" else 0
	var remaining := shortfall - top_up
	state.state_treasury -= top_up
	delivery["tolls_paid"] = FAIR_RECEIPTS
	delivery["remaining_cost"] = remaining
	var guilds := state.factions["guilds"] as FactionState
	if remaining > 0:
		state.facts["autumn_market_resolution"] = "tolls_short"
		guilds.react(state.calendar.cycle, -1, "Мельник получил монету с торга, но остаток платы ждёт следующего сбора.")
		return "Мельник принял монету. Писарь зачеркнул только оплаченную часть. Остаток счёта — %s. «На втором торге приду сам, — говорит мельник. — До той поры своих мешков в долг не дам»." % _coins(remaining)
	delivery["payment"] = "paid"
	state.facts["autumn_market_resolution"] = "treasury_settled" if top_up > 0 else "tolls_settled"
	guilds.react(state.calendar.cycle, 2, "Мельник подписал, что получил всю плату за осеннее зерно.")
	if top_up > 0:
		return "Писарь положил перед мельником монету со сборов и %s из казны. Мельник пересчитал плату и подписал, что двор больше ему не должен. Писарь приложил подпись к расписке Гаврилы." % _coins(top_up, true)
	return "Мельник взял монету, которую писарь отложил со сборов. «Теперь всё». Под распиской Гаврилы появилась его подпись о полном расчёте. Из казны ничего не брали."

static func _coins(amount: int, direct_object: bool = false, genitive: bool = false) -> String:
	var unit := "монет"
	var ending := amount % 10
	if amount % 100 not in [11, 12, 13, 14]:
		if ending == 1:
			unit = "монеты" if genitive else ("монету" if direct_object else "монета")
		elif ending in [2, 3, 4] and not genitive:
			unit = "монеты"
	return "%d %s" % [amount, unit]
