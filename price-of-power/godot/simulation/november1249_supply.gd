extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "november1249_frozen_delivery"
const FACT := "november1249_supply"
const CHAPTER_FACT := "november1249_chapter"
const TITLE := "Мука и дрова в первый мороз"
const FOOD_TARGET := 2
const FUEL_TARGET := 2
const SLEDGE_COST := 3

static func terms(state: WorldState) -> Dictionary:
	var october: Dictionary = state.facts.get("october1249_chapter", {})
	if not october.get("finished", false) or state.facts.has(FACT):
		return {}
	var grain := maxi(0, int(state.resources.get("grain", 0)))
	var sealed := state.winter_grain_remaining()
	var available := {"gold": state.state_treasury, "grain": grain}
	var options := {}
	if _has_marta_note(state):
		options["use_millers_spare_sledge"] = _option("Принять сани мельника и дать его людям место разгрузки у пекарни")
	options["route_millers_near_bank"] = _option("Взять мешок у ближнего мельника, дать ему первое место на разгрузке")
	options["hire_winter_sledges"] = _option("Нанять возчиков с двумя санями для муки и дров", {"gold": SLEDGE_COST}, available)
	var open_amount := clampi(grain, 1, FOOD_TARGET)
	options["send_open_stock"] = _option("Отмерить зерно из общего запаса и велеть смолоть его на ближней мельнице",
		{"grain": open_amount}, available)
	if sealed > 0:
		var amount := mini(FOOD_TARGET, sealed)
		var title := "Снять зимнюю печать и отправить зерно на ближнюю мельницу"
		options["open_winter_seal"] = _option(title + " · " + RESOURCE_PRICE.caption({"grain": amount}))
		options["open_winter_seal"]["winter_quantity"] = amount
	return {"title": TITLE, "context": _context(state, grain, sealed), "options": options}

static func visit_text(state: WorldState) -> String:
	var text := "Марта подводит вас к боковым воротам амбаров. «Мельник уже сгрузил свою муку на этом берегу. За ним приехали порожние сани. Если отвести им место у пекарни, он согласен заодно забрать два мешка и связку дров со двора у стены»."
	if _stock_route_capacity(state) < FOOD_TARGET:
		text += " «Большую телегу из амбара там не развернуть. Сани пройдут, я сама за ними ворота закрою»."
	return text

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var winter := int(option.get("winter_quantity", 0))
	var open := int(cost.get("grain", 0))
	var outcome := ""
	match choice_id:
		"route_millers_near_bank":
			outcome = "Мельник отдаёт один мешок, а завтра получает первое место на разгрузке. Муку понесут по тропе вдоль стены. Старший пекарь придержал посыльного за рукав. «Скажи, что дров этим рейсом не будет. Пусть у печи не ждут зря»."
		"hire_winter_sledges":
			outcome = "Возчики взяли плату за два рейса по городу. Муку подберут у мельника, дрова — со двора у стены. «Первым поведу лёгкие сани, пока колею не раскатали», — сказал старший."
		"send_open_stock":
			outcome = "Амбарный писарь поставил у двери зерно на помол. Его отмерили из общей кладовой. У пекарни ждут муку к утру, чтобы дать хлеб двум дворам."
		"open_winter_seal":
			outcome = "При писаре сняли печать с зимнего ларя и отмерили зерно на помол. Мерку сверили в присутствии пекаря, остальной запас снова опечатали."
		"use_millers_spare_sledge":
			outcome = "Возчик мельника получает место у задней двери пекарни. Там он сможет снять оба мешка и дрова за один рейс. Остальным возчикам писарь заранее указал другой проезд."
	state.state_treasury -= int(cost.get("gold", 0))
	if open > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - open
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"winter_loaded": winter,
		"winter_drawn": winter,
		"winter_returned": 0,
		"open_loaded": open,
		"open_returned": 0,
		"food_target": FOOD_TARGET,
		"fuel_target": FUEL_TARGET,
		"food_delivered": 0,
		"fuel_delivered": 0,
		"finished": false,
		"summary": "Распоряжение записано. Пекари ещё ждут груз."
	}
	return outcome

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var winter := int(order["winter_loaded"])
	var open := int(order["open_loaded"])
	var winter_returned := 0
	var open_returned := 0
	var food := 0
	var fuel := 0
	var scene := ""
	match str(order["choice"]):
		"route_millers_near_bank":
			food = 1
			scene = "Мешок донесли вдоль стены, и ближний двор получил хлеб. Для второго двора пекарь оставил пустую корзину. «Поставь поближе к двери. Как привезут, вынесем им первым делом»."
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -1, "Мельник отдал муку за право первой разгрузки. Остальные возчики сдвинулись в очереди.")
		"hire_winter_sledges":
			food = FOOD_TARGET
			fuel = FUEL_TARGET
			scene = "Сани добрались к пекарне до темноты. Дрова сложили у задней стены, а пекарь выдал хлеб на оба двора. Возчик отряхнул валенок о ступеньку. «Утром я по той колее и обратно пройду»."
		"send_open_stock", "open_winter_seal":
			food = mini(winter + open, _stock_route_capacity(state))
			winter_returned = maxi(0, winter - food)
			open_returned = maxi(0, open - food)
			scene = "Зерно на ближней мельнице смололи. Пекарь испёк хлеб из принятой муки, пока держалось тепло от предыдущей топки."
			if winter_returned > 0:
				scene += " Зерно, которое не успели отвезти, вернули под зимнюю печать."
			elif open_returned > 0:
				scene += " Зерно со вторых саней вернулось в общую кладовую."
		"use_millers_spare_sledge":
			food = FOOD_TARGET
			fuel = 1
			scene = "Сани прошли в боковые ворота. Мельник сам снял второй мешок с полозьев, а пекарь забрал у него связку дров. «На утреннюю топку хватит. За вечернюю ещё не ручаюсь»."
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -1, "Ради муки и дров мельнику уступили боковой въезд. Другим возчикам пришлось разгружаться с улицы.")
	if open_returned > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) + open_returned
	if food == FOOD_TARGET:
		state.public_health = mini(100, state.public_health + 1)
	var summary := "Хлеб получили %d из %d дворов. У пекарни приняли дрова для %d из %d топок." % [food, FOOD_TARGET, fuel, FUEL_TARGET]
	(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2 if food == FOOD_TARGET else 1, summary)
	order.merge({
		"winter_drawn": winter - winter_returned,
		"winter_returned": winter_returned,
		"open_returned": open_returned,
		"food_delivered": food,
		"fuel_delivered": fuel,
		"food_pending": FOOD_TARGET - food,
		"fuel_pending": FUEL_TARGET - fuel,
		"finished": true,
		"summary": summary,
		"arrival_text": scene + "\n\n" + summary
	}, true)

static func arrival(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(FACT, {})
	return str(order.get("arrival_text", "")) if order.get("finished", false) else ""

static func _context(state: WorldState, grain: int, sealed: int) -> String:
	var staff := "Марта" if state.conversations.people_at("granary", state).has("granary_keeper") else "Амбарный писарь"
	var text := "Нижний спуск схватило льдом. Лодки с мукой и дровами остались у причала. Два двора у Северных ворот ждут хлеб, а у пекаря дрова только на одну топку. %s просит решить, что везти в объезд до темноты." % staff
	text += "\n\nБлижний мельник отдаст один мешок, если завтра его разгрузят первым. Возчики за плату подвезут муку и дрова на санях. Можно отмерить своё зерно на помол. В общем амбаре мер — %d. Под отдельной зимней печатью мер — %d." % [grain, sealed]
	if _stock_route_capacity(state) < FOOD_TARGET:
		text += " После морозов у ближней мельницы пока расчистили въезд только для одних саней."
	elif state.technology.unlocked.has("field_logistics"):
		text += " По походной ведомости у мельницы уже поставили сменные сани."
	if _has_marta_note(state):
		text += " Марта нашла порожние сани мельника. Ему хватит отдельного места у двери, плату он не просит."
	return text

static func _stock_route_capacity(state: WorldState) -> int:
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	return FOOD_TARGET if crossing.get("passable", false) or state.technology.unlocked.has("field_logistics") else 1

static func _has_marta_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get(CHAPTER_FACT, {})
	return not str(chapter.get("supply_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
