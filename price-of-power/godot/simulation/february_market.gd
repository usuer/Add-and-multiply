extends RefCounted

const JANUARY_HOUSING := preload("res://simulation/january_housing_close.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "winter_market_cover"
const FACT := "february_market_cover"
const TITLE := "Под навесом на зимнем торгу"
const SELLERS_TOTAL := 3

static func terms(state: WorldState) -> Dictionary:
	var february: Dictionary = state.facts.get("february_chapter", {})
	if int(february.get("week", 0)) != 3 or february.get("finished", false) or state.facts.has(FACT):
		return {}
	var promise := _workshop_promised(state)
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(promise),
		"options": {
			"repair_market_roof": _option("Дать плотникам брусья и открыть весь навес к торгу", {"wood": 2}, available),
			"rent_inn_gallery": _option("Снять ещё одно крытое место у постоялого двора", {"gold": 2}, available),
			"rotate_market_places": _option("Разделить свободные места под навесом по часам")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var promise := _workshop_promised(state)
	var reserved := int(promise)
	var paid: Dictionary = option["cost"]
	var covered := 2
	var full_day := 0
	var shared := 0
	var roof_repaired := false
	var outcome := ""
	match choice_id:
		"repair_market_roof":
			covered = 4
			full_day = SELLERS_TOTAL
			roof_repaired = true
			state.public_order = mini(100, state.public_order + 1)
			_react(state, 2, "К торгу вернули все крытые места в полотняном ряду.")
			outcome = "Плотники заменили две стойки. В субботу все трое продавцов торговали под общим навесом до закрытия. Красильщица размотала ещё один рулон. «Этот утром брать не хотела. Думала, под снегом всё равно не разложу»."
		"rent_inn_gallery":
			covered = 3
			full_day = covered - reserved
			_react(state, 1, "Постоялый двор открыл крытое место для продавца с зимнего торга.")
			outcome = "Хозяин постоялого двора расчистил крытую галерею. Продавец тесьмы встал там, а у входа на торг повесили дощечку, чтобы покупатели его нашли."
			if promise:
				outcome += " Красильщица получила свободное место в ряду, а сапожник торговал у ворот. Когда пошёл снег, он свернул прилавок раньше остальных."
			else:
				outcome += " Красильщице и сапожнику хватило мест под общим навесом. Все трое смогли торговать весь день."
		"rotate_market_places":
			full_day = covered - reserved - 1
			shared = SELLERS_TOTAL - full_day
			state.public_order = mini(100, state.public_order + 1)
			_react(state, -1, "Часть продавцов получила под навесом короткие смены вместо полного торгового дня.")
			outcome = "На свободном месте менялись по списку у сторожа. Сапожник пришёл в свой час и ещё не успел расставить товар, как увидел следующего продавца с ящиком. «Подожди минуту. Дам покупательнице примерить»."
			if not promise:
				outcome += " Второе место отдали красильщице на весь день: тяжёлые рулоны было трудно дважды переносить."
	if promise:
		outcome += "\n\nПолотняная мастерская торговала в ряду под навесом весь день. Мастерица показала Мареку январскую запись. «За комнаты теперь квиты»."
	state.state_treasury -= int(paid.get("gold", 0))
	if paid.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(paid["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": paid.duplicate(),
		"workshop_promised": promise,
		"workshop_stall_delivered": promise,
		"covered_stalls": covered,
		"sellers_full_day": full_day,
		"sellers_shared": shared,
		"sellers_uncovered": SELLERS_TOTAL - full_day - shared,
		"sellers_total": SELLERS_TOTAL,
		"market_roof_repaired": roof_repaired
	}
	return outcome

static func _workshop_promised(state: WorldState) -> bool:
	var housing: Dictionary = state.facts.get(JANUARY_HOUSING.FACT, {})
	return housing.get("concession") == "covered_february_stall"

static func _context(promise: bool) -> String:
	var text := "В субботу большой зимний торг. К нему откроют весь полотняный ряд, но мокрый снег продавил две стойки навеса. Из четырёх крытых мест остались два. Красильщица, сапожник и продавец тесьмы пришли к Мареку делить места. «У меня рулоны намокнут, — говорит красильщица. — Кто их потом купит?»"
	if promise:
		text += " Одно место уже записано за полотняной мастерской. В январе она дала комнаты северным семьям взамен на место под навесом. Жильцы уже переехали."
	text += "\n\nПлотники успеют заменить стойки до торга, если выдать два бруса. Хозяин постоялого двора сдаёт ещё одно крытое место через улицу."
	if promise:
		text += " При найме один продавец всё равно останется на улице. Если обойтись без расходов, трое смогут по очереди торговать на одном месте."
	else:
		text += " Можно обойтись без расходов: отдать одно место на весь день, а второе разделить между двумя продавцами."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}

static func _react(state: WorldState, amount: int, reason: String) -> void:
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, amount, reason)
