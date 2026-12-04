extends RefCounted

const TITLE := "Счёт мельника за осеннее зерно"

static func terms(state: WorldState) -> Dictionary:
	var delivery: Dictionary = state.facts.get("autumn_relief_detail", {})
	var cost := int(delivery.get("future_cost", 0))
	if delivery.get("status") != "delivered_on_credit" or cost <= 0 or delivery.has("payment"):
		return {}
	var shortfall := cost - state.state_treasury
	var payment := {"title": "Оплатить счёт из казны · %s" % _coins(cost), "enabled": shortfall <= 0}
	if shortfall > 0:
		payment["reason"] = "В казне не хватает %s." % _coins(shortfall, true)
	return {
		"title": TITLE,
		"context": "Гаврила подтвердил, что мешки дошли. Мельник приносит его расписку. По счёту причитается %s. «Мне до субботы платить своим. Если сейчас денег нет, я могу подождать первых пошлин с торга. Только писец пусть отложит их до прочих выплат»." % _coins(cost),
		"options": {
			"pay_now": payment,
			"first_receipts": {"title": "Отдать мельнику первые пошлины с осеннего торга в счёт долга", "enabled": true}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not bool(option.get("enabled", false)):
		return ""
	var delivery: Dictionary = state.facts["autumn_relief_detail"]
	var cost := int(delivery["future_cost"])
	var guilds := state.factions["guilds"] as FactionState
	if choice_id == "pay_now":
		state.state_treasury -= cost
		delivery["payment"] = "paid"
		guilds.react(state.calendar.cycle, 2, "Казна полностью оплатила доставку мельника по расписке Гаврилы.")
		return "Мельник принял оплату из казны и подписал, что счёт закрыт. Писарь подшил его подпись к расписке Гаврилы."

	delivery["payment"] = "first_receipts"
	guilds.react(state.calendar.cycle, 1, "Мельнику отвели первые осенние пошлины до полного расчёта. Сегодня долг ещё открыт.")
	return "Писарь вписал мельника первым в книгу расходов с торга. Пошлины пойдут ему до полного расчёта. Остаток долга — %s. Мельник забрал копию. «До расчёта ещё зерно в долг не дам»." % _coins(cost)

static func _coins(amount: int, genitive: bool = false) -> String:
	var remainder := amount % 100
	var ending := amount % 10
	var unit := "монет"
	if remainder not in [11, 12, 13, 14]:
		if ending == 1:
			unit = "монеты" if genitive else "монета"
		elif ending in [2, 3, 4] and not genitive:
			unit = "монеты"
	return "%d %s" % [amount, unit]
