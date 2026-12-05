extends RefCounted

const OCTOBER_CONVOY := preload("res://simulation/october_convoy.gd")
const NOVEMBER_FROST := preload("res://simulation/november_frost.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "winter_watch"
const FACT := "november_watch_order"
const FROST_FACT := NOVEMBER_FROST.FACT
const TITLE := "Ключ от тёплой комнаты"
const NIGHT_COST := {"gold": 2, "wood": 1}

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var frost: Dictionary = state.facts.get(FROST_FACT, {})
	if not frost.get("finished", false) or state.facts.has(FACT):
		return {}
	var served := int(frost.get("households_served", 0))
	var register := _ford_register(state)
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	return {
		"title": TITLE,
		"context": _context(state, served, register, visited),
		"options": {
			"night_keeper": _option("Нанять дежурного и держать комнату открытой всю ночь", NIGHT_COST, available),
			"shared_rota": _option("Дать ключ по очереди городскому и сельскому старостам", _rota_cost(served), available),
			"guard_key": _option("Оставить ключ караулу и открывать по вызову", {}, available)
		}
	}

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var options: Dictionary = terms(state, visited).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var frost: Dictionary = state.facts[FROST_FACT]
	var served := int(frost.get("households_served", 0))
	var register := _ford_register(state)
	var cost: Dictionary = option["cost"]
	var receipt := {
		"choice": choice_id, "keeper": "", "access": "", "gold_spent": int(cost.get("gold", 0)),
		"wood_spent": int(cost.get("wood", 0)), "register": register, "households_served": served
	}
	state.state_treasury -= receipt["gold_spent"]
	if receipt["wood_spent"] > 0:
		state.resources["wood"] = int(state.resources.get("wood", 0)) - receipt["wood_spent"]
	var outcome := ""
	match choice_id:
		"night_keeper":
			receipt["keeper"] = "hired_keeper"
			receipt["access"] = "open_night"
			state.public_health = mini(100, state.public_health + 3)
			_react(state, "rural", 2, "Тёплая комната у речных ворот открыта ночью и доступна людям с обоих берегов.")
			_react(state, "military", 1, "Комнату у речных ворот открывает нанятый дежурный. Караул остался на посту.")
			outcome = "Печник прочистил дымоход. Дежурный получил ключ и растопил печь. Когда пришли двое с поздней разгрузки, он сдвинул скамью к стене. «Оставьте сапоги у печи. На рассвете уйдёте прямо отсюда»."
		"shared_rota":
			receipt["keeper"] = "town_and_village"
			receipt["access"] = "until_bell"
			state.public_order = mini(100, state.public_order + (2 if _uses_ford_register(register) else 1))
			_react(state, "rural", 2, "Сельский и городской старосты по очереди держат тёплую комнату открытой до вечернего звона.")
			outcome = "Старосты записали смены мелом на двери. Днём ключ у городского, перед вечерней разгрузкой он передаёт его сельскому. До звона к печи пускают с обоих берегов. «Я до звона посижу, — сказал староста. — Только сменщика в ночь не ищите, у нас утром работа»."
			if _uses_ford_register(register):
				outcome += " Передачу ключа записали в одну строку с двумя подписями, как у брода."
		"guard_key":
			receipt["keeper"] = "gate_watch"
			receipt["access"] = "on_call"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", -2, "После звона тёплую комнату открывают по вызову караула. Тем, кто поздно заканчивает, снова приходится ждать.")
			_react(state, "military", 2, "За ключ отвечает одна караульная смена. Ночью она открывает комнату для срочной помощи.")
			outcome = "Старший караула повесил ключ у поста и показал сторожу, в какое оконце стучать ночью. Кому стало плохо, откроют сразу. Двое грузчиков попросили погреться после работы, но сторож велел им прийти утром."
	state.facts[FACT] = receipt
	return outcome

static func closing_scene(state: WorldState) -> String:
	var receipt: Dictionary = state.facts.get(FACT, {})
	match str(receipt.get("keeper", "")):
		"hired_keeper":
			return "После ночной смены возчик видит полоску света под дверью. Дежурный ставит его мокрые сапоги рядом со своими. «До рассвета ещё час. Садись сюда, тут доска тёплая»."
		"town_and_village":
			return "Вечером городской староста подаёт ключ сельскому. Тот держит дверь плечом, пока последняя тележница стирает с рукавов иней. К звону оба снова встречаются у двери, чтобы записать, кто откроет печь утром."
		"gate_watch":
			return "У речных ворот караульный отвечает на стук. За створкой стоит возчик. «У меня человек с берега от холода сел на дорогу». Старший снимает ключ, просит его показать дорогу и окликает второго караульного."
	return ""

static func _context(state: WorldState, served: int, register: String, visited: bool) -> String:
	var context := "На прошлой неделе помощь в Затоне дошла до %d дворов. У речных ворот пустует дом сборов с целой печью. После звона его запирает караул, а рабочие ещё возвращаются с реки." % served
	if _uses_ford_register(register):
		context += " Старосты готовы отмечать передачу ключа по образцу книги у брода."
	elif register == "guild":
		context += " Старшина пекарей уже отвечает за приём муки у брода и просит такой же порядок у двери."
	var plea := "Староста говорит: «У грузчиков рукавицы насквозь мокрые, а им ещё до света обратно к реке. Пустите их к печи»."
	if visited and COURT_AUTHORITY.is_present(state, "sister"):
		plea = "Лада говорит: «Днём мы помогли дворам. А ночную разгрузку видишь? Люди там работают в мокрых рукавицах. Им бы погреться перед сменой»."
	context += "\n\n" + plea
	context += " За плату печник и дежурный откроют комнату на всю ночь. Старосты берутся сменять друг друга до звона."
	if served < 6:
		context += " Один сможет выйти только за плату, иначе ему придётся бросить свою смену."
	context += " Караул предлагает сохранить ключ у себя и открывать ночью по вызову."
	return context

static func _ford_register(state: WorldState) -> String:
	var review: Dictionary = state.facts.get(OCTOBER_CONVOY.REVIEW_FACT, {})
	return str(review.get("register", ""))

static func _uses_ford_register(register: String) -> bool:
	return register in ["joint", "weight_receipt"]

static func _rota_cost(served: int) -> Dictionary:
	return {} if served >= 6 else {"gold": 1}

static func _option(title: String, cost: Dictionary, available: Dictionary) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, change: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, change, reason)
