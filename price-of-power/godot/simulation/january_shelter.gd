extends RefCounted

const DECEMBER := preload("res://simulation/december_chapter.gd")
const DECEMBER_HOUSEHOLDS := preload("res://simulation/december_households.gd")
const DECEMBER_SHELTER := preload("res://simulation/december_shelter.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "january_lodging"
const FACT := "january_housing_agreement"
const TITLE := "Ночлег после Нового года"
const HOUSEHOLDS_TOTAL := 2
const HEATING_PER_HOUSEHOLD := 2

static func remaining_households(state: WorldState) -> int:
	if DECEMBER.week(state) != DECEMBER.FINAL_WEEK or not DECEMBER.is_complete(state) \
			or not DECEMBER_HOUSEHOLDS.pending(state):
		return 0
	var shelter: Dictionary = state.facts.get(DECEMBER_SHELTER.FACT, {})
	if not shelter.is_empty():
		if shelter.get("temporary_until") != "new_year":
			return 0
		return clampi(HOUSEHOLDS_TOTAL - int(shelter.get("housed_for_winter", HOUSEHOLDS_TOTAL)), 0, HOUSEHOLDS_TOTAL)
	var december: Dictionary = state.facts[DECEMBER.FACT]
	return HOUSEHOLDS_TOTAL if december.get("shelter_missed", false) else 0

static func pending(state: WorldState) -> bool:
	return remaining_households(state) > 0 and not state.facts.has(FACT)

static func terms(state: WorldState) -> Dictionary:
	var households := remaining_households(state)
	if households == 0 or state.facts.has(FACT):
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(households),
		"options": {
			"heating_allowance": _option("Оплатить хозяевам отопление и закрепить зимнее жильё",
				{"gold": HEATING_PER_HOUSEHOLD * households}, available),
			"use_market_quarters": _option("Отдать северянам места над весами, обещанные купцам"),
			"refit_watch_room": _option("Заделать щели в ночной комнате при управе и открыть её на неделю",
				{"wood": 1}, available)
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var households := remaining_households(state)
	var cost: Dictionary = option["cost"]
	var rural := state.factions["rural"] as FactionState
	var guilds := state.factions["guilds"] as FactionState
	var cycle := state.calendar.cycle
	var lodging := ""
	var temporary := 0
	var outcome := ""
	match choice_id:
		"heating_allowance":
			lodging = "heated_host_homes"
			state.public_health = mini(100, state.public_health + households)
			rural.react(cycle, 2, "Город оплатил отопление у хозяев, которые оставят северян до весны.")
			outcome = "Два хозяина расписались за деньги на топливо. Писарь внёс обе семьи в книгу по новым адресам до весны."
			if households == 1:
				outcome = "Новый хозяин расписался за деньги на топливо. Писарь внёс семью в книгу по новому адресу до весны."
			outcome += " У печи пододвинули скамью. «Ставь сапоги сюда, к утру высохнут»."
		"use_market_quarters":
			lodging = "market_scale_quarters"
			rural.react(cycle, 1, "За северянами закрепили городские места над весами до весны.")
			guilds.react(cycle, -households, "Торговый ряд лишился обещанных мест над весами. Приезжим купцам придётся искать ночлег самим.")
			outcome = "Марек вычеркнул отведённые места из списка для приезжих купцов. Смотритель весов отдал ключ жильцам на всю зиму. Старшина купцов попросил сказать приезжим сразу: «Пусть ищут постоялый двор, пока места ещё есть»."
		"refit_watch_room":
			lodging = "town_hall_night_room"
			temporary = households
			rural.react(cycle, 1, "Северян приняли под крышу при управе, но зимних адресов им пока не дали.")
			outcome = "Плотник заделал щели в ночной комнате при управе. Марек отдал северянам лавки до конца третьей недели января. «Потом сюда вернутся гонцы. А я пока спрошу старосту, где ещё есть места»."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"households_total": HOUSEHOLDS_TOTAL,
		"households_in_need": households,
		"housed_for_winter": HOUSEHOLDS_TOTAL - temporary,
		"temporary_households": temporary,
		"temporary_until": "third_january_week" if temporary > 0 else "",
		"lodging": lodging,
		"open": temporary > 0
	}
	return outcome

static func _context(households: int) -> String:
	var text := "Северяне ушли из сушильни ещё в декабре, когда мастерская стала работать по ночам. Обе семьи до сих пор без зимних адресов. «У одной печи нас пустят на два дня. Потом опять ходи с узлом и просись»."
	if households == 1:
		text = "Мать с сыном остались при лекарне до весны. У второй семьи срок ночлега закончился с Новым годом: к хозяевам приехали племянники. «Мы отдали ключ, как договорились. Куда теперь идти?»"
	text += "\n\nГородские хозяева готовы принять людей до весны, если казна выдаст по две монеты за семью на отопление. Места над городскими весами обещаны приезжим купцам, денег с них ещё не взяли. Если поселить там северян до весны, купцам придётся искать постоялый двор. Можно принять людей на неделю в ночной комнате при управе, если сегодня заделать щели у двери."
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
