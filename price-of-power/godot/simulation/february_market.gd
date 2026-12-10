extends RefCounted

const JANUARY_HOUSING := preload("res://simulation/january_housing_close.gd")
const WEIGHTS := preload("res://simulation/february_weights.gd")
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
	var wool: Dictionary = state.facts.get(WEIGHTS.FACT, {})
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(promise, wool),
		"options": {
			"repair_market_roof": _option("Заменить две стойки и открыть весь навес", {"wood": 2}, available),
			"rent_inn_gallery": _option("Снять место в галерее постоялого двора", {"gold": 2}, available),
			"rotate_market_places": _option("Распределить торговые места по сменам")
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
			outcome = "Плотники заменили стойки. В субботу все трое торговали под навесом до закрытия. Ганна развернула на прилавке ещё один рулон. «Дома хотела оставить. Под снегом я бы его и не открыла»."
		"rent_inn_gallery":
			covered = 3
			full_day = covered - reserved
			_react(state, 1, "Постоялый двор открыл крытое место для продавца с зимнего торга.")
			outcome = "Тесьмой торговали через дорогу, в сухой галерее. Марек поставил у входа на торг мальчишку, чтобы тот показывал покупателям дорогу."
			if promise:
				outcome += " Ганна встала под навесом, сапожник — у ворот. Как пошёл снег, сапожник завернул башмаки и ушёл."
			else:
				outcome += " Красильщице и сапожнику хватило мест под общим навесом. Все трое смогли торговать весь день."
		"rotate_market_places":
			full_day = covered - reserved - 1
			shared = SELLERS_TOTAL - full_day
			state.public_order = mini(100, state.public_order + 1)
			_react(state, -1, "Часть продавцов получила под навесом короткие смены вместо полного торгового дня.")
			outcome = "Торговцы менялись по списку у сторожа. Сапожник присел перед покупательницей, а сменщик уже нёс к прилавку ящик. «Дай ей хоть башмак надеть»."
			if not promise:
				outcome += " Ганна весь день стояла на втором месте. Её рулоны решили не таскать туда-сюда."
	if promise:
		outcome += "\n\nПолотняная мастерская получила место на весь день, как было оговорено за комнаты для семей. Мастерица и Марек отметили это в январской записи."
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

static func _context(promise: bool, wool: Dictionary) -> String:
	var text := "Перед субботним торгом снег сломал две стойки навеса. Под крышей осталось два места. Секретарь Марек просит распределить их между красильщицей Ганной, сапожником и продавцом тесьмы. «Сырые рулоны никто не возьмёт. Найдите мне хоть угол», — говорит Ганна."
	if int(wool.get("pending_sacks", 0)) > 0:
		text += " Она торгует из старых запасов. Для следующего заказа нужна шерсть из запечатанного мешка."
	if promise:
		text += "\n\nОдно место обещали полотняной мастерской в обмен на комнаты для семей с севера. Семьи уже въехали."
	text += "\n\nПлотники могут заменить стойки до субботы. Постоялый двор сдаёт место под крышей."
	if promise:
		text += " Тогда один из троих всё равно останется на улице. Без расходов они могут поделить один прилавок по часам."
	else:
		text += " Тогда все трое смогут торговать весь день. Можно и оставить Ганну у её тяжёлых рулонов, а второе место поделить между сапожником и продавцом тесьмы."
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
