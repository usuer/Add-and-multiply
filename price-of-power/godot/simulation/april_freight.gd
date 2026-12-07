extends RefCounted

const CROSSING := preload("res://simulation/march_bridge.gd")
const ICE := preload("res://simulation/march_ice.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "april_first_freight"
const FACT := "april_freight"
const TITLE := "Семена на другом берегу"
const GROUPS := 3

static func terms(state: WorldState) -> Dictionary:
	if state.facts.has(FACT) or not _crossing_ready(state):
		return {}
	var crossing: Dictionary = state.facts[CROSSING.FACT]
	var saved := _saved_seed(state)
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE, "context": _context(crossing, saved),
		"options": {
			"hire_seed_boat": _option("Нанять ещё одну лодку для семян трёх артелей", {"gold": 2}, available),
			"repair_field_tools": _option("Дать дерево на ремонт орудий и переправить один запас семян", {"wood": 2}, available),
			"split_seed_stock": _option("Отдать имеющиеся семена тем, у кого земля уже подсохла")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var crossing: Dictionary = state.facts[CROSSING.FACT]
	var paid: Dictionary = option["cost"]
	var saved := _saved_seed(state)
	var seed_groups := 1
	var tool_groups := 0
	var outcome := ""
	match choice_id:
		"hire_seed_boat":
			seed_groups = GROUPS
			outcome = "Марек выдал две монеты за отдельную грузовую лодку. Как только лодочник подойдёт к спуску, Ремиг погрузит семена для всех трёх артелей. Общую очередь оставили по мартовскому договору."
		"repair_field_tools":
			tool_groups = GROUPS
			outcome = "Плотнику выдали древесину для новых рукоятей. Кузнец согласился править железо за помощь в мастерской. Ремиг отвезёт один запас семян в обычном рейсе."
		"split_seed_stock":
			seed_groups = 2 if saved else 1
			outcome = "Старосты назвали участки, на которых уже можно сеять. На них отдадут семена из общей партии. Остальные артели пока продолжают готовить землю."
	state.state_treasury -= int(paid.get("gold", 0))
	if paid.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(paid["wood"])
	state.facts[FACT] = {
		"choice": choice_id, "paid": paid.duplicate(), "march_seed_saved": saved,
		"seed_groups_planned": seed_groups, "seed_groups_supplied": 0, "seed_groups_total": GROUPS,
		"tool_groups_planned": tool_groups, "tool_groups_served": 0,
		"ferry_operator": crossing["operator"], "first_wednesday_held": false,
		"severin_first_freight": false, "freight_prepaid": false, "upper_landing_used": false,
		"finished": false, "arrival_text": ""
	}
	return outcome

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var crossing: Dictionary = state.facts[CROSSING.FACT]
	var seeds := int(order["seed_groups_planned"])
	var tools := int(order["tool_groups_planned"])
	var scene := _first_wednesday(crossing)
	match str(order["choice"]):
		"hire_seed_boat":
			scene += "\n\nНанятая лодка привезла семена. Старосты приняли мешки у трёх сходов и распустили людей по сухим полосам. По дороге к полю один всё ещё несёт мотыгу с треснувшей рукоятью."
		"repair_field_tools":
			scene += "\n\nСемена довезли одной артели. Кузнец и плотник собрали рабочий инструмент для всех трёх. Две артели готовят поле и пока ждут семян."
		"split_seed_stock":
			scene += "\n\nСтаросты выдали оставшиеся семена тем, у кого земля уже подсохла."
			if order.get("march_seed_saved", false):
				scene += " К первой выдаче добавили сухие мартовские мешки с верхнего склада."
			else:
				scene += " Запаса хватило только первой артели."
	scene += " Писарь отметил, что семена получили %d из %d артелей." % [seeds, GROUPS]
	order.merge({
		"seed_groups_supplied": seeds, "tool_groups_served": tools,
		"first_wednesday_held": true, "severin_first_freight": bool(crossing.get("merchant_priority", false)),
		"freight_prepaid": bool(crossing.get("city_ferry_freight_funded", false)),
		"upper_landing_used": bool(crossing.get("upper_landing_ready", false)),
		"finished": true, "arrival_text": scene
	}, true)
	if tools > 0:
		_react(state, "guilds", 1, "Кузнец и плотник подготовили орудия для трёх артелей перед посевом.")
	if seeds == GROUPS:
		state.public_order = mini(100, state.public_order + 1)
	_react(state, "rural", seeds - 1, "Семена к началу посева получили %d из %d артелей." % [seeds, GROUPS])

static func arrival(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(FACT, {})
	return str(order.get("arrival_text", "")) if order.get("finished", false) else ""

static func _crossing_ready(state: WorldState) -> bool:
	var crossing: Dictionary = state.facts.get(CROSSING.FACT, {})
	return crossing.get("through") == "second_april_week" and crossing.get("ferry_terms_extended", false) \
		and crossing.get("operator", "") in ["city", "districts", "boatmen"]

static func _saved_seed(state: WorldState) -> bool:
	var ice: Dictionary = state.facts.get(ICE.FACT, {})
	return ice.get("finished", false) and int(ice.get("seed_sacks_saved", 0)) > 0

static func _context(crossing: Dictionary, saved: bool) -> String:
	var text := _first_wednesday(crossing)
	text += "\n\nЗемля на другом берегу подсыхает. Три артели ждут семян. Две просят новые рукояти, третья отдала кузнецу затупившиеся мотыги. «Дайте мешки тем, кто может сеять сразу, — просит староста. — Только скажите остальным, когда им ждать»."
	if saved:
		text += " Сухие семена с верхнего склада можно добавить к общей партии."
	text += "\n\nМожно нанять ещё одну лодку только под семена или помочь мастерским с ремонтом орудий. Обычная очередь на переправе сохранится."
	return text

static func _first_wednesday(crossing: Dictionary) -> String:
	var scene := "В первую среду апреля грузовые места распределили по обычной очереди."
	if crossing.get("merchant_priority", false):
		scene = "В первую среду апреля ящики Северина погрузили в первый грузовой рейс, как обещали в марте. Пассажиров приняли по прежним правилам."
	if crossing.get("upper_landing_ready", false):
		scene += " Пешие спустились к лодке по сухому настилу."
	if crossing.get("city_ferry_freight_funded", false):
		scene += " Писарь сверил плату за груз с купеческим задатком. С пеших денег не брали."
	elif crossing.get("operator") == "districts":
		scene += " Старосты обоих берегов вывели свои очереди к спуску."
	elif crossing.get("operator") == "boatmen":
		scene += " Лодочники провезли первую группу пеших бесплатно. Следующим назвали цену у спуска."
	return scene

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	if amount != 0:
		(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
