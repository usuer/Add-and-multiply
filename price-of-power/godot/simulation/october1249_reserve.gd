extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "october1249_grain_plan"
const FACT := "october1249_reserve"
const CHAPTER_FACT := "october1249_chapter"
const TITLE := "Зерно до первых морозов"
const WEEKLY_MEASURES := 6
const DESTINATIONS := ["winter", "villages", "bakers"]

static func capacity(state: WorldState) -> int:
	return clampi(int(state.resources.get("grain", 0)), 0, WEEKLY_MEASURES)

static func plan(state: WorldState) -> Dictionary:
	var raw: Variant = _draft(state)
	if not _valid_plan(state, raw):
		return _allocation(0, 0, 0)
	return _allocation(int(raw["winter"]), int(raw["villages"]), int(raw["bakers"]))

static func set_plan(state: WorldState, buckets: Dictionary) -> bool:
	if not _first_week_open(state) or not _valid_plan(state, buckets):
		return false
	var chapter: Dictionary = state.facts[CHAPTER_FACT]
	chapter["reserve_plan"] = _allocation(int(buckets["winter"]), int(buckets["villages"]), int(buckets["bakers"]))
	return true

static func terms(state: WorldState) -> Dictionary:
	var previous: Dictionary = state.facts.get("september1249_chapter", {})
	if not previous.get("finished", false) or state.facts.has(FACT):
		return {}
	var context := "У амбаров ждут староста Гаврила и городские пекари. Осенние сборы записаны, а до холодов нужно решить, сколько зерна выдать сейчас. Гаврила просит зерно для дворов, где собрали мало. Пекари готовы раздать хлеб у городских весов. Часть запаса можно опечатать на случай сильных морозов."
	context += "\n\nДо конца недели амбарщики успеют отмерить до шести мер. Зерно, оставленное в общей кладовой, по-прежнему можно тратить и продавать."
	if _inspected(state):
		context += " Вы уже сверили с Мартой расписание возов. Телеги мельника смогут взять часть зерна по пути обратно в деревни."
	var options := {}
	var stock := capacity(state)
	options["keep_in_granary"] = _option(state, "Оставить всё зерно в общей кладовой", _allocation(0, 0, 0))
	options["seal_winter_stock"] = _option(state, "Опечатать для зимы столько, сколько успеют отмерить", _allocation(maxi(1, stock), 0, 0))
	options["support_villages"] = _option(state, "Отмерить три меры для дворов с малым сбором", _allocation(0, 3, 0))
	options["bake_market_bread"] = _option(state, "Отмерить три меры пекарям для раздачи хлеба", _allocation(0, 0, 3))
	if _inspected(state):
		options["balance_bread_and_seed"] = _option(state, "Отложить одну меру на зиму, по две дать дворам и пекарям", _allocation(1, 2, 2))
	var custom := _option(state, "Утвердить своё распределение зерна", plan(state))
	if not _valid_plan(state, _draft(state)):
		custom["enabled"] = false
		custom["reason"] = "Указанное распределение больше не подходит. Задайте его заново по наличному зерну."
	options["custom_plan"] = custom
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var count := capacity(state)
	return "Марта чертит на дощечке две черты. «Вот у кого возы обратно идут. Мельник уже сгрузил муку и повезёт пустые телеги в деревни. Попросите Гаврилу встретить их у спуска, тогда часть мешков уйдёт с ними». Писарь пересчитывает зерно. Сейчас можно отмерить %s." % _measures(count)

static func choose(state: WorldState, choice_id: String) -> String:
	if not _first_week_open(state):
		return ""
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var allocation: Dictionary = option["allocation"]
	var amount := _total(allocation)
	var stock := int(state.resources.get("grain", 0))
	if amount > 0:
		state.resources["grain"] = stock - amount
	var winter := int(allocation["winter"])
	var villages := int(allocation["villages"])
	var bakers := int(allocation["bakers"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": option["cost"].duplicate(),
		"allocated": allocation.duplicate(),
		"winter_reserved": winter,
		"villages_delivered": 0,
		"bakers_delivered": 0,
		"villages_returned": 0,
		"return_wagons_planned": _inspected(state),
		"finished": false
	}
	if amount == 0:
		return "Амбарщик оставил зерно в общей кладовой. Гавриле и пекарям сказали, что выдачи по этой росписи не будет."
	var lines := PackedStringArray()
	if winter > 0:
		lines.append("Писарь пометил зимние мешки княжеской печатью. Под печатью %s." % _measures(winter))
	if villages > 0:
		lines.append("Гавриле приготовили к отправке %s." % _measures(villages))
	if bakers > 0:
		lines.append("Пекарям отвесили %s. Они явятся за зерном до конца недели." % _measures(bakers))
	lines.append("В общей кладовой осталось %s." % _measures(stock - amount))
	return " ".join(lines)

static func finish(state: WorldState) -> void:
	var record: Dictionary = state.facts.get(FACT, {})
	if record.is_empty() or record.get("finished", false):
		return
	var allocated: Dictionary = record["allocated"]
	var loaded := int(allocated["villages"])
	var delivered := mini(loaded, _village_capacity(state, bool(record.get("return_wagons_planned", false))))
	var returned := loaded - delivered
	var bakers := int(allocated["bakers"])
	var winter := int(record["winter_reserved"])
	if returned > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) + returned
	if delivered > 0:
		_react(state, "rural", 1 if delivered < 3 else 2, "Деревни получили зерно из княжеской кладовой в начале холодов.")
	if bakers > 0:
		state.public_order = mini(100, state.public_order + 1)
		_react(state, "guilds", 1, "Пекарям выдали зерно для раздачи хлеба у городских весов.")
	var summary := ""
	var remarks := PackedStringArray()
	if _total(allocated) == 0:
		summary = "Общий запас оставили без выдачи. Зимних мешков пока не опечатали."
	else:
		summary = "Под зимней печатью %s. Дворам выдали %s. Пекарям — %s." % [_measures(winter), _measures(delivered), _measures(bakers)]
		if delivered > 0:
			remarks.append("Гаврила привёз отметки дворов, которые приняли зерно.")
		if returned > 0:
			remarks.append("На деревенской дороге не хватило места для всего груза. В общую кладовую вернули %s." % _measures(returned))
		if bakers > 0:
			remarks.append("У городских весов пекари вынесли первые хлебы. Кладовщик отметил выдачу в книге.")
	record.merge({
		"finished": true,
		"villages_delivered": delivered,
		"bakers_delivered": bakers,
		"villages_returned": returned,
		"summary": summary,
		"arrival_text": summary + ("\n\n" + " ".join(remarks) if not remarks.is_empty() else "")
	}, true)

static func arrival(state: WorldState) -> String:
	var record: Dictionary = state.facts.get(FACT, {})
	return str(record.get("arrival_text", "")) if record.get("finished", false) else ""

static func _first_week_open(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get(CHAPTER_FACT, {})
	var records: Dictionary = chapter.get("records", {})
	var previous: Dictionary = state.facts.get("september1249_chapter", {})
	return previous.get("finished", false) and int(chapter.get("week", 0)) == 1 and not chapter.get("finished", false) \
		and not state.facts.has(FACT) and not records.has(CASE_ID)

static func _village_capacity(state: WorldState, return_wagons: bool) -> int:
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	var road_space := 4 if crossing.get("passable", false) else 2
	if return_wagons:
		road_space += 2
	if state.technology.unlocked.has("field_logistics"):
		road_space += 1
	return mini(WEEKLY_MEASURES, road_space)

static func _draft(state: WorldState) -> Variant:
	var chapter: Dictionary = state.facts.get(CHAPTER_FACT, {})
	return chapter.get("reserve_plan", _allocation(0, 0, 0))

static func _valid_plan(state: WorldState, buckets: Variant) -> bool:
	if not buckets is Dictionary or buckets.size() != DESTINATIONS.size():
		return false
	var available := capacity(state)
	for id: String in DESTINATIONS:
		var number: Variant = buckets.get(id)
		if not number is int and not (number is float and is_finite(number) and number == floorf(number)):
			return false
		if number < 0 or number > available:
			return false
	return _total(buckets) <= available

static func _inspected(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get(CHAPTER_FACT, {})
	return not str(chapter.get("reserve_note", "")).is_empty()

static func _allocation(winter: int, villages: int, bakers: int) -> Dictionary:
	return {"winter": winter, "villages": villages, "bakers": bakers}

static func _total(buckets: Dictionary) -> int:
	return int(buckets["winter"]) + int(buckets["villages"]) + int(buckets["bakers"])

static func _option(state: WorldState, title: String, allocation: Dictionary) -> Dictionary:
	var amount := _total(allocation)
	var cost := {"grain": amount} if amount > 0 else {}
	var caption := RESOURCE_PRICE.caption(cost)
	var reason := RESOURCE_PRICE.shortfall(cost, {"grain": capacity(state)})
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": reason.is_empty(),
		"reason": reason,
		"cost": cost,
		"allocation": allocation
	}

static func _measures(count: int) -> String:
	return RESOURCE_PRICE.caption({"grain": count}) if count > 0 else "0 мер зерна"

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
