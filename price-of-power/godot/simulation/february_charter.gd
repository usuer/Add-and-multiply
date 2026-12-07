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
			"public_watch": _option("Открыть городские весы на рассвете во вторник и четверг", {"gold": gold}, available),
			"alternate_landing": _option("Сделать съёмные сходни и чередовать местные и приезжие возы днём", {"wood": 2}, available),
			"carrier_bond": _option("Дать Северину первое место в одно утро за оплату грузчиков и сверку веса при писаре")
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
			outcome = "У причала вывесили часы городских весов. На первой неделе марта их откроют на рассвете во вторник и четверг. На обе смены назначен писарь, а очередь будет общей."
			if pending > 0:
				settled = pending
				_react(state, "rural", 1, "Опечатанный мешок шерсти перевесили при обеих сторонах и передали мастерице.")
				outcome += "\n\nМастерица и продавец пришли ещё до конца февраля. Они пересыпали шерсть в сухой мешок, а писарь вычел вес пустого мешка. Оба сверили вес и расписались. Мастерица забрала шерсть."
		"alternate_landing":
			weighing = "city_day"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 2, "На дневной разгрузке местные и приезжие получили право проходить по очереди.")
			outcome = "Плотники сколотили из казённых брусьев съёмные сходни. Старший грузчиков записал очередь на первую неделю марта. Один воз с этого берега, следующий с верхней пристани. Городские весы работают в обычные дневные часы."
		"carrier_bond":
			weighing = "merchant_with_clerk"
			_react(state, "guilds", -1, "В одно утро Северина пропустят первым, и местным придётся подождать.")
			outcome = "Северин подписал условия перед Ремигом. Во вторник первой недели марта его воз разгрузят первым, если он выдаст плату до начала работ. Писарь запишет внесённую плату и вес груза. Условие касается только этого утра."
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
			scene = "В последний вечер февраля Ремиг читает новые часы у весов. «Скажу тем, кто с ближних дворов. До рассвета они успеют». Северин расспрашивает писаря, кто будет первым. «Кто первым приедет», — отвечает тот."
		"alternate_landing":
			scene = "Ремиг и Северин вместе опускают новые сходни. Колесо проходит с ладонью запаса. Ремиг отряхивает рукав. «С воды понесёт ветки — первыми убираем эти доски». Северин берётся за второй край."
		"carrier_bond":
			scene = "Грузчик читает лист, пока Северин убирает перо. «Здесь платите у причала. Значит, за деньгами наверх больше не ехать?» Северин кивает. Ремиг смотрит на очередь. «Во вторник подожду. В четверг места общие»."
	if scene.is_empty():
		return ""
	if int(charter.get("settled_wool_sacks", 0)) > 0:
		scene += "\n\nВ книге склада зачеркнули строку об опечатанном мешке. Шерсть у мастерицы."
	elif int(charter.get("pending_sacks", 0)) > 0:
		scene += "\n\nЗа печатью на складе ещё лежит мешок шерсти. Продавец и мастерица ждут отдельного взвешивания."
	if charter.get("market_roof_ready", false):
		scene += " Под крышей зимнего торга уже сухо. Торговцы оставили там пустые корзины к утру."
	return scene

static func _context(trial: Dictionary, weights: Dictionary, market: Dictionary, gold: int) -> String:
	var text := "На пробной неделе к торгу разгрузили %d из %d местных возов. После оттепели нижние ступени у старого причала скрылись под водой. Старший грузчиков просит назначить часы разгрузки на первую неделю марта. Как только лёд пойдёт, причал закроют." % [int(trial["local_loads_unloaded"]), int(trial["local_loads_total"])]
	text += "\n\nСеверин хочет получить первую разгрузку во вторник. «Свои весы привезу. Людям заплачу на месте, пусть ваш писарь запишет». Ремиг поправляет ремень на рукавице. «Во вторник двое наших едут с хуторов. Пусть знают, когда за ним пустите»."
	var sellers := int(market["sellers_full_day"])
	if market.get("market_roof_repaired", false):
		text += " На торгу после ремонта три продавца стояли под крышей весь день. Там можно оставить груз и после первой разгрузки."
	elif sellers < int(market["sellers_total"]):
		text += " На зимнем торгу крытых мест на весь день хватило для %d из %d продавцов." % [sellers, int(market["sellers_total"])]
		if int(market.get("sellers_shared", 0)) > 0:
			text += " Тем, кто торгует под навесом по сменам, важно привезти товар к своему часу."
	text += "\n\nМожно открыть для всех городские весы на рассвете или дать плотникам брусья на съёмные сходни и чередовать возы в обычные часы. Договор действует первую неделю марта и кончится раньше, если начнётся ледоход."
	if int(weights.get("pending_sacks", 0)) > 0:
		text += " Если выбрать городские весы, мастерица и продавец согласны ещё до марта перевесить при писаре их опечатанный мешок шерсти."
	elif gold == 1:
		text += " Порядок взвешивания уже подготовили при споре о шерсти. Для ранних часов осталось оплатить дежурство."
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
