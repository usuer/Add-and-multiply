extends RefCounted

const ICE := preload("res://simulation/march_ice.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "flooded_river_homes"
const FACT := "march_flood_relief"
const TITLE := "Куда идти с Речной улицы"
const HOUSEHOLDS := 2

static func terms(state: WorldState) -> Dictionary:
	var closure: Dictionary = state.facts.get(ICE.FACT, {})
	if state.facts.has(FACT) or not closure.get("finished", false) or int(closure.get("households_displaced", 0)) != HOUSEHOLDS:
		return {}
	var bedding_saved := int(closure.get("households_goods_saved", 0)) == HOUSEHOLDS
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var options := {}
	var context := _context(closure, bedding_saved)
	if _consulted_lada(state):
		options["castle_guest_rooms"] = _option("Открыть обе гостевые комнаты замка для семей до конца марта")
		context += " Лада нашла две сухие комнаты в замке. Тогда дворцовым гостям до конца месяца придётся искать ночлег в городе."
	options.merge({
		"rent_upper_rooms": _option("Снять две комнаты в верхнем ряду до конца марта", {"gold": 2}, available),
		"prepare_watch_store": _option("Поставить две лежанки у караульной печи", {"wood": 1 if bedding_saved else 2}, available),
		"neighbour_rooms": _option("Принять комнату у соседей. Для второй семьи искать отдельно")
	})
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(_state: WorldState) -> String:
	return "Лада поднимается с вами в верхнее крыло замка. «Обе гостевые комнаты сухие. Отец селил здесь людей, которые приезжали на суд. Год прошёл, а я всё вешаю ключ на его крючок». Она снимает ключ. «До вечера комнаты освобожу. Скажи только Мареку, что гостям двора до конца марта придётся ночевать в городе»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var warm := HOUSEHOLDS
	var stable := HOUSEHOLDS
	var lodging := ""
	var temporary_until := ""
	var outcome := ""
	match choice_id:
		"rent_upper_rooms":
			lodging = "upper_row_rooms"
			state.public_health = mini(100, state.public_health + 1)
			state.public_order = mini(100, state.public_order + 1)
			outcome = "За две монеты хозяин верхнего ряда отдал по комнате каждой семье до конца марта. На верёвке у печи уже висят промокшие чулки. «Дымит, конечно, — говорит пожилой возчик. — Зато утром ноги в сухое обую»."
		"prepare_watch_store":
			lodging = "watch_drying_room"
			stable = 1
			temporary_until = "third_march_week"
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "military", -1, "Караул потеснил запас снаряжения, чтобы открыть две лежанки для семей.")
			outcome = "Караульные передвинули ящики и поставили лежанки у печи. На ночь хватило места обеим семьям. Один угол отдали до конца марта. Из второго к концу третьей недели придётся съехать: караул снова выставит туда запас снаряжения."
		"neighbour_rooms":
			lodging = "neighbour_room"
			warm = 1
			stable = 1
			outcome = "Соседи приняли семью с маленькой девочкой и согласились оставить их до конца марта. Другую семью приютили в сухих, но нетопленых сенях у прихода. «На ночь хватит. Я утром к вам опять приду, ладно?» — спросил пожилой возчик."
		"castle_guest_rooms":
			lodging = "castle_guest_rooms"
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "nobility", -2, "До конца марта гостевые комнаты заняты семьями с Речной улицы. Заезжим гостям двора ищут ночлег в городе.")
			outcome = "Лада сама отвела семьи наверх. Девочка у двери спросила, можно ли положить мокрый узел на сундук. «На пол клади, — сказала Лада. — Раскладывай, как дома. Мокрое здесь высохнет». Марек внёс обе семьи в список жильцов до конца марта."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	var remaining := HOUSEHOLDS - stable
	var reaction := "Обе семьи с Речной улицы получили тёплое жильё до конца марта."
	if remaining > 0:
		reaction = "Одна семья устроилась до конца марта. Для второй всё ещё нужен тёплый угол на остаток месяца."
	_react(state, "rural", 2 if remaining == 0 else 1, reaction)
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"lodging": lodging,
		"households_total": HOUSEHOLDS,
		"warm_households": warm,
		"stable_households": stable,
		"remaining_households": remaining,
		"stable_until": "end_march",
		"temporary_until": temporary_until
	}
	return outcome

static func _context(closure: Dictionary, bedding_saved: bool) -> String:
	var text := "Вода стоит в двух домах на Речной улице. Обе семьи вышли на верхнюю улицу, но возвращаться пока нельзя. «Дочка спрашивает, где разуться, — говорит мать у дверей канцелярии. — Ей уже неловко в третий дом за день заходить»."
	if bedding_saved:
		text += " Их одеяла успели вынести сухими. У караула на дровах можно сэкономить: постель сушить не придётся."
	elif int(closure.get("medicine_crates_saved", 0)) > 0:
		text += " Лекарства с пристани уже в часовне, а постель из двух домов промокла. Для сушки понадобится дополнительная охапка дров."
	elif int(closure.get("seed_sacks_saved", 0)) > 0:
		text += " Уцелевшие семена убрали на верхний склад. Постель осталась в домах и промокла: для сушки нужны дрова."
	text += "\n\nЕсть две комнаты над верхним рядом, хозяин сдаёт их до конца марта. У караульной печи можно устроить две лежанки, но одну оставят лишь до конца третьей недели. Соседи бесплатно принимают одну семью до конца месяца."
	return text

static func _consulted_lada(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("march_chapter", {})
	return not str(chapter.get("lada_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
