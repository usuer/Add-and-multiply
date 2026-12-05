extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const CASE_ID := "winter_stores"
const FACT := "october_winter_stores"
const CONVOY_FACT := "october_next_convoy"
const TITLE := "Княжеский запас перед морозами"
const OPTIONS := {
	"protect_reserve": {
		"title": "Поднять княжеские мешки на сухой помост",
		"cost": {"wood": 3}
	},
	"bread_now": {
		"title": "Выдать зерно на хлеб дворам, у которых кончилась мука",
		"cost": {"grain": 3}
	},
	"guard_reserve": {
		"title": "Убрать княжеское зерно в сухую караульную кладовую",
		"cost": {}
	}
}

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var convoy: Dictionary = state.facts.get(CONVOY_FACT, {})
	if convoy.is_empty() or state.facts.has(FACT):
		return {}
	var options := {}
	for choice_id: String in OPTIONS:
		var definition: Dictionary = OPTIONS[choice_id]
		var price := RESOURCE_PRICE.caption(definition["cost"])
		var shortage := RESOURCE_PRICE.shortfall(definition["cost"], state.resources)
		var caption: String = definition["title"]
		if int(state.resources.get("grain", 0)) == 0:
			if choice_id == "protect_reserve":
				caption = "Настелить сухой помост для будущего запаса"
			elif choice_id == "guard_reserve":
				caption = "Отвести сухую караульную кладовую под будущий запас"
		if not price.is_empty():
			caption += " · " + price
		options[choice_id] = {"title": caption, "enabled": shortage.is_empty(), "reason": shortage}
	return {"title": TITLE, "context": _context(state, convoy, visited), "options": options}

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var menu: Dictionary = terms(state, visited).get("options", {})
	var option: Dictionary = menu.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = OPTIONS[choice_id]["cost"]
	for resource: String in cost:
		state.resources[resource] = int(state.resources[resource]) - int(cost[resource])

	var convoy: Dictionary = state.facts[CONVOY_FACT]
	var reserve := int(state.resources.get("grain", 0))
	var receipt := {
		"choice": choice_id,
		"storage": "",
		"crown_grain_issued": int(cost.get("grain", 0)),
		"crown_grain_kept": reserve,
		"merchant_flour_received": 0,
		"merchant_flour_final": int(convoy.get("delivered", 0))
	}
	var result := ""
	match choice_id:
		"protect_reserve":
			receipt["storage"] = "shelves"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, "В княжеском амбаре подготовили сухое место для зимнего запаса.")
			result = "Плотник закрепил доски выше сырой полосы на стене. Писарь отметил помост в описи амбара."
			if reserve > 0:
				result += " Княжеское зерно подняли с пола. Мешки оставили в запасе."
		"bread_now":
			receipt["storage"] = "granary"
			state.public_health = mini(100, state.public_health + 2)
			_react(state, "rural", 3, "Дворам, у которых закончилась мука, выдали хлеб из княжеского зерна.")
			result = "Три меры из княжеского амбара смололи и передали пекарям. Староста привёл дворы из списка к печам. В расходной книге писарь отдельно записал эту выдачу."
		"guard_reserve":
			receipt["storage"] = "guardroom"
			_react(state, "military", -2, "Караульные выделили сухую кладовую под княжеский запас.")
			result = "Караул освободил сухую кладовую над воротами. Писарь внёс её в опись и оставил ключ у начальника смены."
			if reserve > 0:
				result += " Караульные перенесли туда княжеские мешки и записали вес. Теперь смене придётся отвечать и за этот запас."

	state.facts[FACT] = receipt
	return result

static func finish(state: WorldState) -> void:
	var receipt: Dictionary = state.facts.get(FACT, {})
	if receipt.is_empty() or receipt.get("finished", false):
		return
	var convoy: Dictionary = state.facts.get(CONVOY_FACT, {})
	var received := _outstanding_flour(convoy)
	receipt["merchant_flour_received"] = received
	receipt["merchant_flour_final"] = int(convoy.get("delivered", 0)) + received
	receipt["finished"] = true
	if received > 0:
		_react(state, "rural", 1, "Купец довёз пекарям оставшуюся муку. Покупатели подтвердили вес.")

static func closing_scene(state: WorldState) -> String:
	var receipt: Dictionary = state.facts.get(FACT, {})
	if not receipt.get("finished", false):
		return ""
	var scene := ""
	match str(receipt.get("storage", "")):
		"shelves":
			scene = "В последнее октябрьское утро плотник приносит щепку с помоста. Снизу она сухая. Писарь перевешивает амбарный ключ на гвоздь у двери."
		"granary":
			scene = "У последней октябрьской выпечки староста сворачивает список дворов. «За всех расписались». Пекарь достаёт из печи последний хлеб для женщины, которая пришла после смены."
		"guardroom":
			scene = "У ворот новый караульный первым делом принимает ключ от сухой кладовой. После смены он будет сдавать его вместе с книгой досмотров."
	var received := int(receipt.get("merchant_flour_received", 0))
	if received > 0:
		scene += " К концу недели владелец обоза довёз последние мешки. Пекари сверили вес и расписались за %s." % _flour_caption(received)
	return scene

static func _context(state: WorldState, convoy: Dictionary, visited: bool) -> String:
	var context := "Пекарни уже приняли %s из обоза. " % _flour_caption(int(convoy.get("delivered", 0)))
	match str(convoy.get("crossing", "")):
		"ramp":
			context += "Телеги снова могут спускаться к броду по починенному съезду."
		"ferry":
			context += "Лодочник развозит груз партиями."
		"rotation":
			context += "Караул пропускает возчиков по очереди."
		"market_weights":
			context += "У рыночных весов принимают муку по записям покупателей."
	var remainder := _outstanding_flour(convoy)
	if remainder > 0:
		context += " Под навесом держат ещё %s. Владелец обязался довезти остаток к концу недели и взвесить при покупателях." % _flour_caption(remainder)
	if visited:
		context += " Писарь подшил к делу сверку с рынка."
	context += "\n\nПосле заморозка в княжеском амбаре отсырел пол. Плотник предлагает настелить сухой помост. Караул готов дать место в кладовой над воротами. Тогда его смена возьмёт на себя и охрану зерна."
	if COURT_AUTHORITY.is_present(state, "sister"):
		context += " Лада пришла со списком дворов. «У этих мука кончилась. Можно сегодня пустить часть княжеского зерна на хлеб?»"
	else:
		context += " Староста принёс список дворов, у которых кончилась мука, и просит выдать зерно на хлеб."
	return context

static func _outstanding_flour(convoy: Dictionary) -> int:
	var remainder := maxi(0, int(convoy.get("total", 0)) - int(convoy.get("delivered", 0)))
	return clampi(int(convoy.get("pending", 0)), 0, remainder)

static func _flour_caption(amount: int) -> String:
	var measure := "мер муки"
	if amount == 1:
		measure = "меру муки"
	elif amount in [2, 3, 4]:
		measure = "меры муки"
	return "%d %s" % [amount, measure]

static func _react(state: WorldState, faction_id: String, change: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, change, reason)
