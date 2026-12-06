extends RefCounted

const SHELTER := preload("res://simulation/january_shelter.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "housing_after_watch_room"
const FACT := "january_housing_close"
const TITLE := "Зимний адрес до весны"

static func remaining_households(state: WorldState) -> int:
	var households := SHELTER.remaining_households(state)
	var earlier: Dictionary = state.facts.get(SHELTER.FACT, {})
	var january: Dictionary = state.facts.get("january_chapter", {})
	if earlier.is_empty():
		return households if january.get("shelter_missed", false) else 0
	if earlier.get("temporary_until") == "third_january_week" and earlier.get("open", false):
		return clampi(int(earlier.get("temporary_households", 0)), 0, households)
	return 0

static func pending(state: WorldState) -> bool:
	var january: Dictionary = state.facts.get("january_chapter", {})
	return int(january.get("week", 0)) == 4 and not january.get("finished", false) \
		and remaining_households(state) > 0 and not state.facts.has(FACT)

static func terms(state: WorldState) -> Dictionary:
	if not pending(state):
		return {}
	var households := remaining_households(state)
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	return {
		"title": TITLE,
		"context": _context(state, households),
		"options": {
			"rent_ropeyard_rooms": _option("Снять комнаты у канатного двора до весны", {"gold": 1 + households}, available),
			"workshop_market_place": _option("Принять комнаты от мастерской в обмен на крытое место для торговца полотном"),
			"parish_host_room": _option("Отдать хозяевам при приходе зерно за жильё для одной семьи", {"grain": 1}, available)
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var households := remaining_households(state)
	var cost: Dictionary = option["cost"]
	var newly_housed := households
	var concession := ""
	var lodging := ""
	var outcome := ""
	match choice_id:
		"rent_ropeyard_rooms":
			lodging = "ropeyard_rooms"
			state.public_health = mini(100, state.public_health + households)
			outcome = "Канатник принял плату и отдал ключи до весны. Жильцы зашли погреться и поставили узлы у печи. «Хлеб оставить можно? Я за остальными вещами сбегаю»."
		"workshop_market_place":
			lodging = "linen_yard_rooms"
			concession = "covered_february_stall"
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -1,
				"Место под навесом в полотняном ряду отдали одной мастерской. Другие продавцы рассчитывали участвовать в распределении.")
			outcome = "Мастерица отдала ключи и подписала, что примет жильцов до весны. Марек внёс её мастерскую в список на одно крытое место в полотняном ряду февральского торга. Старшина соседнего цеха попросил объявить это до распределения. «Пускай люди не приходят за местом, которое уже отдали»."
		"parish_host_room":
			lodging = "parish_host_room"
			newly_housed = 1
			state.public_health = mini(100, state.public_health + 1)
			outcome = "Хозяева при приходе приняли меру зерна и дали одной семье комнату до весны. «Ставьте сундук у стены. Не придётся потом опять его тащить»."
			if households > 1:
				outcome += " Для второй семьи у старосты свободного жилья пока нет."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("grain"):
		state.resources["grain"] = int(state.resources.get("grain", 0)) - int(cost["grain"])
	var remaining := households - newly_housed
	var rural := state.factions["rural"] as FactionState
	if remaining == 0:
		rural.react(state.calendar.cycle, 2, "Северные семьи получили зимние адреса до весны.")
	else:
		rural.react(state.calendar.cycle, 1, "Одну северную семью поселили до весны. Другой ещё нужен зимний адрес.")
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"lodging": lodging,
		"households_total": SHELTER.HOUSEHOLDS_TOTAL,
		"households_in_need": households,
		"newly_housed": newly_housed,
		"housed_for_winter": SHELTER.HOUSEHOLDS_TOTAL - remaining,
		"remaining_households": remaining,
		"open": remaining > 0,
		"concession": concession
	}
	return outcome

static func _context(state: WorldState, households: int) -> String:
	var text := "Северянам так и не назначили зимний адрес. За неделю они сменили два ночлега. Староста привёл их к Мареку. «Сегодня нас в сенях пустят. А в те же сени завтра телегу вкатят»."
	if state.facts.has(SHELTER.FACT):
		text = "Срок ночлега при управе вышел. Северяне сложили одеяла на лавку: вечером здесь снова будут ночевать гонцы. «Мы уйдём сейчас. Только скажите, куда с узлами»."
	if households == 1:
		text += " Мать с сыном остаются при лекарне. Адрес нужен другой семье."
	text += "\n\nКанатник готов сдать комнаты до весны. Полотняная мастерская отдаст свои комнаты на тот же срок, если получит одно место под навесом в полотняном ряду февральского торга. На это место рассчитывают и другие торговцы. Хозяева при приходе примут одну семью за меру зерна."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(),
		"reason": shortage,
		"cost": cost
	}
