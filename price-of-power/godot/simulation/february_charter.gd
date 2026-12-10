extends RefCounted

const TRIAL := preload("res://simulation/february_trial.gd")
const WEIGHTS := preload("res://simulation/february_weights.gd")
const MARKET := preload("res://simulation/february_market.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "spring_quay_charter"
const FACT := "february_quay_charter"
const TITLE := "Порядок у причала до ледохода"

static func terms(state: WorldState) -> Dictionary:
	var trial: Dictionary = state.facts.get(TRIAL.FACT, {})
	var weights: Dictionary = state.facts.get(WEIGHTS.FACT, {})
	var market: Dictionary = state.facts.get(MARKET.FACT, {})
	if state.facts.has(FACT) or not trial.get("finished", false) or not weights.has("rule") or not market.has("choice"):
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var gold := 1 if weights["rule"] in ["city_reweigh", "covered_bench"] else 2
	return {
		"title": TITLE,
		"context": _context(trial, weights, market, gold),
		"options": {
			"public_watch": _option("Открыть общие весы на рассвете во вторник и четверг", {"gold": gold}, available),
			"alternate_landing": _option("Поставить съёмный спуск и чередовать возы днём", {"wood": 2}, available),
			"carrier_bond": _option("Пропустить Северина первым во вторник, если он заплатит грузчикам")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var trial: Dictionary = state.facts[TRIAL.FACT]
	var weights: Dictionary = state.facts[WEIGHTS.FACT]
	var market: Dictionary = state.facts[MARKET.FACT]
	var cost: Dictionary = option["cost"]
	var pending := int(weights.get("pending_sacks", 0))
	var settled := 0
	var weighing := ""
	var outcome := ""
	match choice_id:
		"public_watch":
			weighing = "city_early"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "guilds", 1, "Ранние городские весы открыты всем возчикам в порядке прихода.")
			outcome = "У причала вывесили часы. На первой неделе марта писарь придёт к рассвету во вторник и четверг. В оба дня возы встанут в общую очередь."
			if pending > 0:
				settled = pending
				_react(state, "rural", 1, "Опечатанный мешок шерсти перевесили при обеих сторонах и передали мастерице.")
				outcome += "\n\nГанна и продавец пришли до конца февраля. При них писарь перевесил шерсть без мокрого мешка. Они расписались за новый вес, Ганна заплатила и забрала шерсть."
		"alternate_landing":
			weighing = "city_day"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 2, "На дневной разгрузке местные и приезжие получили право проходить по очереди.")
			outcome = "Плотники сделали сходни, которые можно снять при подъёме воды. На первую неделю марта Ремиг записал очередь по одному возу с каждого берега. Весы будут открыты в обычные часы."
		"carrier_bond":
			weighing = "merchant_with_clerk"
			_react(state, "guilds", -1, "В одно утро Северина пропустят первым, и местным придётся подождать.")
			outcome = "Северин и Ремиг подписали уговор на один вторник. Северин платит грузчикам на месте до начала работ. Тогда его примут первым, а писарь при всех запишет плату и вес."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"schedule": choice_id,
		"through": "first_march_week",
		"ends_at_icebreak": true,
		"weighing": weighing,
		"local_loads_unloaded": int(trial["local_loads_unloaded"]),
		"sellers_full_day": int(market["sellers_full_day"]),
		"market_roof_ready": bool(market.get("market_roof_repaired", false)),
		"previous_weight_rule": weights["rule"],
		"pending_sacks": pending - settled,
		"settled_wool_sacks": settled
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var charter: Dictionary = state.facts.get(FACT, {})
	var scene := ""
	match str(charter.get("schedule", "")):
		"public_watch":
			scene = "В последний вечер февраля Ремиг читает объявление у весов. «Пошлю за возчиками в ближние дворы. К рассвету успеют». Северин наклоняется к писарю. «Меня-то запишешь первым?» — «Если раньше всех приедешь»."
		"alternate_landing":
			scene = "Ремиг держит новые сходни, пока Северин проводит по ним пустую телегу. Колесо проходит с ладонью запаса. «Как ветки по воде понесёт, поможешь убрать доски?» Северин кивает и берётся за второй край."
		"carrier_bond":
			scene = "Грузчик глядит на подпись Северина. «Значит, за деньгами к тебе наверх больше не ходить?» Северин кивает. Ремиг сверяет список. «Во вторник ты первый. В четверг встаёшь, где очередь кончается»."
	if scene.is_empty():
		return ""
	if int(charter.get("settled_wool_sacks", 0)) > 0:
		scene += "\n\nВ книге склада отметили, что Ганна забрала последний мешок."
	elif int(charter.get("pending_sacks", 0)) > 0:
		scene += "\n\nПоследний мешок шерсти остался под печатью на складе. Ганне и продавцу предстоит договориться о взвешивании."
	if charter.get("market_roof_ready", false):
		scene += "\n\nПод починенным навесом сухо. Торговцы оставили там пустые корзины к утру."
	return scene

static func _context(trial: Dictionary, weights: Dictionary, market: Dictionary, gold: int) -> String:
	var text := "Вода затопила нижние ступени причала. Ремиг просит решить, как принимать возы в первую неделю марта. На пробной неделе из %d местных возов успели разгрузить %d. Когда тронется лёд, причал закроют." % [int(trial["local_loads_total"]), int(trial["local_loads_unloaded"])]
	text += "\n\n«Пустите меня первым во вторник. Весы мои, грузчикам заплачу сразу. Пускай писарь сам считает», — предлагает Северин. Ремиг поворачивается к вам. «Князь, а двоим нашим с хуторов что передать? Во сколько им ехать?»"
	var sellers := int(market["sellers_full_day"])
	if market.get("market_roof_repaired", false):
		text += "\n\nПочиненный навес на торгу открыт. Кто разгрузится рано, сможет оставить под ним товар."
	elif sellers < int(market["sellers_total"]):
		text += "\n\nПродавцы делят навес по часам. Если воз опоздает, можно пропустить свою смену." if int(market.get("sellers_shared", 0)) > 0 else "\n\nПод навесом с утра тесно. Часть груза придётся держать на возах до начала торга."
	if int(weights.get("pending_sacks", 0)) > 0:
		text += "\n\nЕсли снова нанять городского весовщика, он до марта при продавце и Ганне взвесит шерсть из их запечатанного мешка."
	elif gold == 1:
		text += "\n\nВесы готовы после сверки шерсти. Для ранних часов осталось оплатить дежурство."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
