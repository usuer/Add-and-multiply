extends RefCounted

const TITLE := "Зерно для дворов Гаврилы"
const DISPATCH_COST := 1
const MILLER_PRICE_PER_MEASURE := 1

static func terms(state: WorldState) -> Dictionary:
	var amount := _remaining_grain(state.facts)
	if amount <= 0 or state.facts.has("autumn_relief_detail"):
		return {}
	var context := ""
	var share := StoryTimeline.RURAL_GRAIN_SHARE
	if state.facts.get("rural_repair") == "winter_credit":
		var delivered := share - amount
		context = "Гаврила приносит Ладе осеннюю грамоту. В первой выдаче записано %d из %d мер. «За это я расписался. Теперь скажите, где взять остальное»." % [delivered, share]
	else:
		context = "Гаврила возвращается со списком дворов. После суда найденное зерно забрал мельник в счёт старого долга. «Вы мне тогда дня не назвали. Муку делим по горстям. Мне всё ещё нужны %s»." % _measures(amount)
	context += "\n\nЛада может выдать недостающее из княжеского амбара. Возчики просят монету до выезда. Мельник предлагает привезти зерно из своих закромов в течение пяти дней. Счёт выставит на первом осеннем торге после доставки."
	var dispatch := {
		"title": "Выдать %s из княжеского запаса · 1 монета за подводы" % _measures(amount, true),
		"enabled": true
	}
	var missing_grain := amount - int(state.resources.get("grain", 0))
	if missing_grain > 0:
		dispatch["reason"] = "В амбаре не хватает зерна. Нужно ещё %s." % _measures(missing_grain)
	elif state.state_treasury < DISPATCH_COST:
		dispatch["reason"] = "В казне нет монеты на подводы."
	dispatch["enabled"] = not dispatch.has("reason")
	var price := amount * MILLER_PRICE_PER_MEASURE
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"dispatch": dispatch,
			"miller_credit": {
				"title": "Заказать у мельника %s · %s после доставки" % [_measures(amount, true), _coins(price)],
				"enabled": true
			}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not bool(option.get("enabled", false)):
		return ""
	var amount := _remaining_grain(state.facts)
	var rural := state.factions["rural"] as FactionState
	if choice_id == "dispatch":
		state.resources["grain"] = int(state.resources["grain"]) - amount
		state.state_treasury -= DISPATCH_COST
		state.facts["autumn_relief_detail"] = {"status": "delivered", "amount": amount, "future_cost": 0}
		rural.react(state.calendar.cycle, 3, "Старосты получили недостающее зерно по отдельной ведомости.")
		return "Лада отмерила %s при Гавриле. Возчики получили монету, Гаврила забрал мешки и расписался за них на новом листе. «Сегодня можно сказать людям, что зерно у нас»." % _measures(amount, true)

	var price := amount * MILLER_PRICE_PER_MEASURE
	state.facts["autumn_relief_detail"] = {"status": "delivered_on_credit", "amount": amount, "future_cost": price}
	rural.react(state.calendar.cycle, 2, "Мельник доставил недостающее зерно за счёт будущей выплаты из казны.")
	return "Мельник подписал договор. Через пять дней Гаврила принял у мельницы %s и прислал свою расписку Ладе. «До торга хлеба хватит». В книге казны записали к оплате %s на первом осеннем торге." % [_measures(amount, true), _coins(price, true)]

static func _remaining_grain(facts: Dictionary) -> int:
	var share := StoryTimeline.RURAL_GRAIN_SHARE
	var repair := str(facts.get("rural_repair", ""))
	if repair == "winter_credit":
		var delivered := int(facts.get("autumn_grain_delivery", -1))
		return maxi(0, share - delivered) if delivered >= 0 else 0
	if facts.get("grain_debt_verdict") == "creditor" and repair in ["", "missed"]:
		return share
	return 0

static func _measures(amount: int, direct_object: bool = false) -> String:
	var unit := "меры"
	if amount == 1:
		unit = "меру" if direct_object else "мера"
	return "%d %s" % [amount, unit]

static func _coins(amount: int, direct_object: bool = false) -> String:
	var unit := "монеты"
	if amount == 1:
		unit = "монету" if direct_object else "монета"
	return "%d %s" % [amount, unit]
