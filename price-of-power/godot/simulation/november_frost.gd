extends RefCounted

const OCTOBER_STORE := preload("res://simulation/october_winter_store.gd")
const OCTOBER_CONVOY := preload("res://simulation/october_ford_followup.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "first_frost"
const FACT := "november_frost_order"
const TITLE := "Погасшая печь Затона"
const HOUSEHOLDS := 8
const MERCHANT_WOOD := 3

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var store: Dictionary = state.facts.get(OCTOBER_STORE.FACT, {})
	var convoy: Dictionary = state.facts.get(OCTOBER_CONVOY.FACT, {})
	var crossing := str(convoy.get("crossing", ""))
	var storage := str(store.get("storage", ""))
	if not store.get("finished", false) or crossing.is_empty() or storage.is_empty() or state.facts.has(FACT):
		return {}
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var options := {}
	for choice_id: String in ["reserve_cart", "buy_fuel", "shared_oven", "lada_houses"]:
		if choice_id == "lada_houses" and not visited:
			continue
		var plan := _plan(choice_id, storage, crossing)
		var cost: Dictionary = plan["cost"]
		var price := RESOURCE_PRICE.caption(cost)
		var missing := RESOURCE_PRICE.shortfall(cost, available)
		var title: String = plan["title"]
		if not price.is_empty():
			title += " · " + price
		options[choice_id] = {"title": title, "enabled": missing.is_empty(), "reason": missing}
	return {"title": TITLE, "context": _context(state, storage, crossing, visited), "options": options}

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var option: Dictionary = terms(state, visited).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var store: Dictionary = state.facts[OCTOBER_STORE.FACT]
	var convoy: Dictionary = state.facts[OCTOBER_CONVOY.FACT]
	var storage := str(store["storage"])
	var crossing := str(convoy["crossing"])
	var plan := _plan(choice_id, storage, crossing)
	var cost: Dictionary = plan["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	for resource: String in ["grain", "wood"]:
		if cost.has(resource):
			state.resources[resource] = int(state.resources[resource]) - int(cost[resource])

	state.facts[FACT] = {
		"choice": choice_id, "storage": storage, "crossing": crossing,
		"grain_promised": int(cost.get("grain", 0)), "wood_promised": plan["wood"], "wood_source": plan["source"],
		"households_promised": plan["households"], "households_total": HOUSEHOLDS,
		"grain_delivered": 0, "wood_delivered": 0, "households_served": 0, "finished": false, "arrival_text": ""
	}
	match choice_id:
		"reserve_cart":
			return "Писарь отложил зерно и дрова под расписку. Возчик заберёт оба груза с утренней сменой. Староста пришлёт список получателей, когда печь откроют."
		"buy_fuel":
			return "Торговец взял деньги. Писарь записал, сколько сухих дров должны принять в Затоне. Соседи принесут к печи свою муку."
		"shared_oven":
			return "Староста записал, кто принесёт поленья к одной печи. Он позовёт сперва дворы, где своей печи нет. В конце недели принесёт ведомость."
		"lada_houses":
			return "Лада разнесла списки по трём дворам. У каждого хозяина будет свой час для соседей. К концу недели Лада сверит, кто действительно пришёл."
	return ""

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var grain := int(order["grain_promised"])
	var wood := int(order["wood_promised"])
	var served := int(order["households_promised"])
	var text := _arrival_text(order, grain, wood)
	var missing := HOUSEHOLDS - served
	text += " Хлеб испекли для всех восьми дворов." if missing == 0 else " Хлеб получили %d из %d дворов. Остальные ждут следующей выпечки." % [served, HOUSEHOLDS]
	order["grain_delivered"] = grain
	order["wood_delivered"] = wood
	order["households_served"] = served
	order["arrival_text"] = text
	order["finished"] = true
	var health_gain := 2 if served == HOUSEHOLDS else (1 if served > 4 else 0)
	state.public_health = mini(100, state.public_health + health_gain)
	var approval := 3 if served == HOUSEHOLDS else (2 if served > 4 else 1)
	_react(state, "rural", approval, "В Затоне хлеб получили %d из %d дворов." % [served, HOUSEHOLDS])
	if order["choice"] == "buy_fuel":
		_react(state, "guilds", 1, "Дровяной ряд выполнил заказ и получил деньги из казны.")
	elif order["choice"] == "reserve_cart" and order["storage"] == "guardroom":
		_react(state, "military", -1, "Караульные сами выдавали княжеские мешки и отвечали за их вес до отправки.")

static func visit_text(state: WorldState) -> String:
	var line := "Лада кладёт на стол список. «У трёх хозяев печи сухие. Они примут по два двора, если всем сказать, к кому идти. Поленья соседи уже сложили у задней лестницы. Шесть дворов успеют испечь хлеб. Двум всё равно придётся ждать»."
	var store: Dictionary = state.facts.get(OCTOBER_STORE.FACT, {})
	if store.get("storage") == "guardroom":
		line += " «И ключ у караула просить не придётся», — добавляет она."
	return line

static func _plan(choice_id: String, storage: String, crossing: String) -> Dictionary:
	match choice_id:
		"reserve_cart":
			var grain := 2 if storage == "granary" else 3
			var wood := 2 if crossing == "ramp" else 3
			return {"title": "Отправить зерно и дрова из княжеского запаса", "cost": {"grain": grain, "wood": wood},
				"wood": wood, "source": "crown", "households": 6 if storage == "granary" else HOUSEHOLDS}
		"buy_fuel":
			var price := 2 if crossing in ["ferry", "market_weights"] else 3
			return {"title": "Купить сухие дрова для печи в Затоне", "cost": {"gold": price},
				"wood": MERCHANT_WOOD, "source": "merchant", "households": 7}
		"shared_oven":
			return {"title": "Собрать соседские дрова к одной печи", "cost": {},
				"wood": 1, "source": "local", "households": 4}
		"lada_houses":
			return {"title": "Открыть дворовые печи по списку Лады", "cost": {},
				"wood": 1, "source": "local", "households": 6}
	return {}

static func _context(state: WorldState, storage: String, crossing: String, visited: bool) -> String:
	var text := "После первого мороза общая печь в Затоне, квартале за рекой, погасла. У двери ждут восемь дворов. Пекарь показывает мокрое полено. «На щепках ещё растоплю. Дальше гореть нечему. Где соседям теперь хлеб печь?»"
	match storage:
		"shelves":
			text += " Октябрьский помост в амбаре сухой."
		"granary":
			text += " Нижний ряд княжеских мешков ещё сушат. Для сегодняшней партии отберут не больше двух мер."
		"guardroom":
			text += " Караульная кладовая сухая. Для выдачи княжеских мешков придётся вызвать начальника смены с ключом."
	if int(state.resources.get("grain", 0)) == 0:
		text += " Зерна для новой выдачи по книге нет."
	match crossing:
		"ramp":
			text += " По укреплённому спуску обоз пройдёт за один рейс. Дрова уйдут прямо к печи."
		"ferry":
			text += " На мелководье лёд. Лодочник ещё ходит по глубокой протоке и готов привезти дрова дешевле от своего причала."
		"market_weights":
			text += " Купец снизит цену на дрова, если покупатели из рыночного списка сами примут груз у весов."
	if crossing != "ramp":
		text += " Княжеский груз повезут частями. Третья связка нужна, чтобы снова растопить печь к приходу второго вьюка."
	text += "\n\nТорговец привезёт сухие дрова за плату, семь дворов принесут свою муку. Без поставки соседи протопят одну печь для четырёх дворов."
	if visited:
		text += " Лада договорилась с тремя хозяевами. В их печах можно выпечь хлеб для шести дворов."
	return text

static func _arrival_text(order: Dictionary, grain: int, wood: int) -> String:
	var fuel := RESOURCE_PRICE.caption({"wood": wood})
	match str(order["choice"]):
		"reserve_cart":
			return "Староста подтвердил приём из княжеского запаса. Зерно — %s. Дрова — %s." % [RESOURCE_PRICE.caption({"grain": grain}), fuel]
		"buy_fuel":
			return "Пекарь расписался, что получил от торговца %s. Соседи сами принесли муку к разогретой печи." % fuel
		"shared_oven":
			return "Соседи сложили у печи связку дров из своих поленниц. Староста принёс отметки по всем, кого позвали."
		"lada_houses":
			return "Хозяева трёх дворов поделили соседские дрова и открыли свои печи. Лада сверила, кто пришёл."
	return ""

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
