extends RefCounted

const GATE_REVIEW := preload("res://simulation/december_gate_review.gd")
const HEARING := preload("res://simulation/december_hearing.gd")
const SHELTER := preload("res://simulation/december_shelter.gd")
const DECEMBER_HOUSEHOLDS := preload("res://simulation/december_households.gd")
const NOVEMBER_HOUSEHOLDS := preload("res://simulation/november_households.gd")
const NOVEMBER_LODGING := preload("res://simulation/november_lodging_register.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "winter_reserve"
const FACT := "december_winter_reserve"
const TITLE := "Запас на другом берегу"
const RENT_COSTS := {"late_service": 2, "until_bell": 3, "late_foot": 3, "emergency_only": 3}

static func terms(state: WorldState) -> Dictionary:
	var gate: Dictionary = state.facts.get(GATE_REVIEW.FACT, {})
	var access := str(gate.get("access", ""))
	if not RENT_COSTS.has(access) or state.facts.has(FACT):
		return {}
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	return {
		"title": TITLE,
		"context": _context(access),
		"options": {
			"rent_storehouse": _option("Снять склад за рекой для пекарей и раздачи", {"gold": RENT_COSTS[access]}, available),
			"parish_reserve": _option("Передать зерно в заречный приход для бесплатной выдачи", {"grain": 3}, available),
			"morning_deliveries": _option("Принимать грузы у ворот каждое утро")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var gate: Dictionary = state.facts[GATE_REVIEW.FACT]
	var cost: Dictionary = option["cost"]
	var storage := ""
	var supply_access := ""
	var outcome := ""
	match choice_id:
		"rent_storehouse":
			storage = "leased_storehouse"
			supply_access = "relief_and_baker"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "guilds", 2, "Заречные пекари разместили муку на складе и выделили часть запаса для раздачи.")
			_react(state, "rural", 1, "На другом берегу появилась выдача хлеба из запаса пекарей.")
			outcome = "Владелец сдал склад до конца первой недели января. Возчики занесли туда муку пекарей, а старшина отложил отдельный мешок на хлеб для бесплатной раздачи. Пекари с заречной стороны смогут забрать муку даже в день, когда у ворот задержат повозки."
		"parish_reserve":
			storage = "parish_pantry"
			supply_access = "relief_only"
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "rural", 2, "Из казны передали зерно в заречный приход. Выдачу начали для дворов без припасов.")
			outcome = "Три меры казённого зерна снесли в сухую комнату при заречной церкви. Приход начал выдачу тем, у кого пусто в закромах. Пекари по-прежнему везут муку через ворота."
		"morning_deliveries":
			storage = "no_reserve"
			supply_access = "daylight_deliveries"
			_react(state, "military", 1, "Караул получил одно время для приёма грузов с утренней сменой.")
			_react(state, "guilds", -1, "Возчики сами собирают утренний обоз. Запаса за рекой для их покупателей нет.")
			outcome = "Ремиг привёл возчиков к воротам на рассвете. Караул пропустил их по очереди, пекари приняли первую доставку. Если подъём прихватит к утру, мешки останутся на этом берегу. Запаса у ворот не собирали."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("grain"):
		state.resources["grain"] = int(state.resources.get("grain", 0)) - int(cost["grain"])
	state.facts[FACT] = {
		"choice": choice_id,
		"storage": storage,
		"supply_access": supply_access,
		"gate_access": gate["access"],
		"through": "first_january_week",
		"paid": cost.duplicate()
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var reserve: Dictionary = state.facts.get(FACT, {})
	var scene := ""
	match str(reserve.get("supply_access", "")):
		"relief_and_baker":
			scene = "В последний день декабря муку взяли прямо за рекой. Пекарь несёт первый хлеб к столу у склада и считает, сколько ещё отложить на продажу. У ворот тем временем посыпают песком подъём."
		"relief_only":
			scene = "Перед Новым годом мать с пустой корзиной пришла в заречный приход. Ей отмерили зерно на кашу. Пекарь на той же улице всё ещё ждёт свою муку с утренним возом."
		"daylight_deliveries":
			scene = "В последний день декабря возчики привезли муку к открытию ворот. Пекарь забрал свои мешки и спросил, успеют ли подвезти ещё завтра. Ремиг посмотрел на белый подъём. «Если к рассвету посыплют»."
	if scene.is_empty():
		return ""
	match str(reserve.get("gate_access", "")):
		"late_service":
			scene += " После звона дежурный пропустил ещё одну телегу."
		"late_foot":
			scene += " После звона большие ворота закрыли, а работницу пекарни ещё пропустили через калитку."
		"emergency_only":
			scene += " В сумерках ключ унесли в караульню. При срочном вызове дежурный услышит колокол."
	var remaining := PackedStringArray()
	var gate: Dictionary = state.facts.get(GATE_REVIEW.FACT, {})
	var hearing: Dictionary = state.facts.get(HEARING.FACT, {})
	if gate.get("claim_open", hearing.get("claim_open", false)):
		remaining.append("В книге писаря осталась жалоба на ту монету за проход. Женщине ещё не вернули деньги.")
	elif int(hearing.get("refund", 0)) > 0:
		remaining.append("В книге писаря отмечено, что женщине вернули монету за проход.")
	var shelter_text := _shelter_coda(state)
	if not shelter_text.is_empty():
		remaining.append(shelter_text)
	return scene if remaining.is_empty() else scene + "\n\n" + " ".join(remaining)

static func _context(access: String) -> String:
	var text := "Сегодня утром на ледяном подъёме к речным воротам застряла телега с мукой. Возчик Ремиг довёз мешки, когда дорогу посыпали песком. С ним к вам пришёл пекарь. «Ещё одно такое утро, и я не успею испечь хлеб к торгу. Нужна мука у нас, за рекой»."
	match access:
		"late_service":
			text += " Вечерний дежурный может принять воз после звона, поэтому лишняя подмена возчикам не нужна."
		"until_bell":
			text += " Через ворота обычные возы идут до звона. Понадобится один подменный грузчик, чтобы закончить до закрытия."
		"late_foot":
			text += " После звона осталась калитка для пеших. Чтобы провезти складские мешки до закрытия больших ворот, нужен подменный грузчик."
		"emergency_only":
			text += " После звона ключ у ночного дежурного, который открывает только по срочному вызову. Для разгрузки днём понадобится подмена грузчику на причале."
	text += "\n\nЗа рекой сдают склад до конца первой недели января. Казна заплатит за помещение и переноску, а хлебники дадут мешок муки на бесплатный хлеб. Приход просит три меры зерна из казны и берётся сам выдавать его нуждающимся. Ремиг может обойтись без склада и собирать возы к открытию ворот."
	return text

static func _shelter_coda(state: WorldState) -> String:
	var shelter: Dictionary = state.facts.get(SHELTER.FACT, {})
	if not shelter.is_empty():
		var housed := int(shelter.get("housed_for_winter", 0))
		var total := int(shelter.get("households_total", 2))
		if housed >= total:
			return "У обеих северных семей теперь есть зимние адреса."
		if shelter.get("temporary_until") == "new_year":
			return "Одна северная семья устроилась до весны. Другую хозяева пускают только до Нового года."
		return "С зимним ночлегом устроены %d из %d северных семей." % [housed, total]
	for order: GDScript in [DECEMBER_HOUSEHOLDS, NOVEMBER_LODGING, NOVEMBER_HOUSEHOLDS]:
		var receipt: Dictionary = state.facts.get(order.FACT, {})
		if receipt.get("duration") == "winter":
			return "Северные семьи остаются по адресам, которые им записали на зиму."
	if DECEMBER_HOUSEHOLDS.pending(state):
		return "Северные семьи всё ещё ночуют у чужих печей. Зимних адресов им так и не назначили."
	return ""

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
