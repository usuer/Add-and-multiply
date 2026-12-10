extends RefCounted

const SUPPLY := preload("res://simulation/november1249_supply.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "november1249_winter_lodging"
const FACT := "november1249_lodging"
const CHAPTER_FACT := "november1249_chapter"
const TITLE := "Кому нужны ключи до весны"
const TEMPORARY_TERM := "late_november_review"
const HEARTH_COST := 2
const SHUTTER_WOOD := 2

static func terms(state: WorldState) -> Dictionary:
	var supply: Dictionary = state.facts.get(SUPPLY.FACT, {})
	if not supply.get("finished", false) or state.facts.has(FACT):
		return {}
	var housing := _housing(state)
	var pending := int(housing["pending"])
	var spare := _spare_city_homes(state)
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var options := {}
	if pending == 0:
		options["confirm_existing_addresses"] = _option("Сохранить жильё за семьями и выдать им копии условий")
		options["seal_cold_windows"] = _option("Починить ставни в комнатах, где семьи уже живут", {"wood": SHUTTER_WOOD}, available)
		if _has_luka_note(state):
			options["schedule_parish_checks"] = _option("Попросить приход навещать семьи и сверять условия с хозяевами")
	else:
		options["keep_watch_room_temporary"] = _option("Дать ночлег при караульне до конца месяца")
		options["settle_at_host_hearths"] = _option("Оплатить хозяевам тепло и закрепить комнаты за семьями до весны",
			{"gold": pending * HEARTH_COST}, available)
		options["fit_city_shutters"] = _option("Закрыть окна ставнями в городских комнатах и отдать их семьям до весны",
			{"wood": SHUTTER_WOOD}, available)
		if spare > 0:
			var title := "Отдать семьям свободные места в готовых домах нижнего города"
			if spare < pending:
				title = "Отдать семье свободное место в новом доме, другой семье дать временный ночлег у караула"
			options["assign_new_city_room"] = _option(title)
		if _has_luka_note(state):
			options["agree_parish_hearths"] = _option("Записать уговор с хозяевами домов при приходе до весны")
	return {"title": TITLE, "context": _context(state, housing, supply, spare), "options": options}

static func visit_text(state: WorldState) -> String:
	var housing := _housing(state)
	if int(housing["pending"]) == 0:
		return "Лука показывает копии записей о жилье. «По всем адресам двери открыли. Мальчишка из дома у спуска спросил, должен ли он каждое утро носить воду и сколько. Прочтём ему запись». Он придвигает чистый лист. «Приход может обойти дома раз в неделю. Чтобы о лишней работе узнавать до ссоры»."
	if int(housing["pending"]) == 1:
		return "У храма Лука знакомит вас со сторожем свечного двора. «Есть комната с общей печью. Я говорил с хозяином при семье. Он пустит их до весны, если они возьмут одно утреннее дежурство в неделю. Другое с них просить не станут. Дайте нам писца, запишем при всех»."
	return "Лука зовёт к столу двух хозяев с церковного двора. «Я привёл к ним семьи, обе комнаты посмотрели. Хозяева согласны пустить людей до весны, если те возьмут по утреннему дежурству в неделю. Вот каждому его условие. Нужно записать при них, чтобы потом никто не передумал»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var housing := _housing(state)
	var total := int(housing["total"])
	var prior_housed := int(housing["housed"])
	var housed := prior_housed
	var assigned := 0
	var river_housed: bool = housing["river_housed"]
	var supply: Dictionary = state.facts[SUPPLY.FACT]
	var prepared_heat := int(supply.get("fuel_delivered", 0)) > 0
	var clinic := int(state.development.levels.get("clinic", 0)) > 0 and total > 0
	var outcome := ""
	match choice_id:
		"confirm_existing_addresses":
			outcome = "Писарь сверил адреса по октябрьской книге и передал копии семьям. У хозяев остались те же условия. «Положу под ключ, — сказала женщина. — Весной верну вместе с ним»."
			state.public_order = mini(100, state.public_order + 1)
		"seal_cold_windows":
			outcome = "Плотник обошёл комнаты, где уже разместили семьи. Подбил ставни и закрыл щель над рамой. «Теперь ветер по полу не пойдёт. До весны самим больше ничего прибивать не надо»."
			_react(state, "rural", 1, "Двор поправил окна в комнатах, которые семьям отвели на зиму.")
		"schedule_parish_checks":
			outcome = "При семье писарь прочёл, за какую работу хозяин дал ключ. Лука записал, кто из прихожан заглянет на следующей неделе. «Если что не так, ничего за порогом додумывать не будем. Сначала спросим у вас»."
			_react(state, "clergy", 1, "Приход взял на себя помощь семьям, которых уже разместили на зиму.")
		"keep_watch_room_temporary":
			outcome = "Начальник караула разрешил поставить сундуки у печи в запасной комнате. Ночная смена делит оставшиеся лавки. «До конца месяца пусть спят здесь. Потом нужен адрес, у меня на декабрь люди стоят по списку»."
			_react(state, "military", -1, "Семьям дали временный ночлег в комнате ночной смены. Караульным осталось меньше места.")
		"settle_at_host_hearths":
			housed = total
			outcome = "Хозяева приняли деньги на дрова при жильцах. Писарь записал, что новых сборов за тепло до весны не будет. С ключами от комнат семьи ушли вместе с хозяевами."
			_react(state, "rural", 2, "Семьям закрепили тёплые комнаты до весны. Плата за отопление оговорена при хозяевах.")
		"fit_city_shutters":
			housed = total
			outcome = "Плотник навесил ставни в пустых комнатах городского двора, писарь проверил задвижки. Семьи занесли вещи при дневном свете. Гонцам теперь велено ночевать над караулом."
			_react(state, "military", -1, "Городские комнаты отдали семьям. Для ночных гонцов оставили меньше места.")
		"assign_new_city_room":
			assigned = mini(int(housing["pending"]), _spare_city_homes(state))
			housed += assigned
			outcome = "Писарь выдал ключи от готового жилья в нижнем городе."
			if assigned == _spare_city_homes(state):
				outcome += " Все свободные комнаты теперь заняты."
			if housed < total:
				outcome += " Семье, которой не досталось ключей, оставили ночлег при караульне до конца месяца."
			_react(state, "rural", 1, "Люди получили свободное построенное жильё. Новых расходов на дом не было.")
		"agree_parish_hearths":
			housed = total
			outcome = "Лука с хозяевами и семьями дождался писца. В уговоре прочли вслух одно утреннее дежурство в неделю за жильё до весны. Семьи согласились и забрали ключи. К ночи их вещи будут у новой печи."
			_react(state, "clergy", 2, "Приход договорился с хозяевами о зимних комнатах. Сколько работы обещали жильцы, записали при всех.")
	if housing["river_pending"] and housed > prior_housed:
		river_housed = true
	var cost: Dictionary = option["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	if prepared_heat and prior_housed < total:
		outcome += " Семьи уже успели отогреться у пекарни после подвоза дров. Потом они вернулись за вещами."
	if clinic:
		outcome += " Лекарь из городской лечебницы осмотрел детей, которые мёрзли на ночлеге."
	var health_gain := int(housed > prior_housed and housed == total) + int(clinic) + int(choice_id == "seal_cold_windows")
	if health_gain > 0:
		state.public_health = mini(100, state.public_health + health_gain)
	var pending := total - housed
	var summary := "Семьи с жильём до весны — %d из %d." % [housed, total]
	var outstanding := ""
	if pending > 0:
		outstanding = "Постоянного зимнего места ждут семьи — %d. Ночлег при караульне дали до конца ноября." % pending
		summary += " " + outstanding
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"households_in_need": total,
		"winter_housed_before": prior_housed,
		"winter_housed": housed,
		"winter_housing_pending": pending,
		"temporary_households": pending,
		"temporary_until": TEMPORARY_TERM if pending > 0 else "",
		"city_homes_assigned": assigned,
		"river_household_housed_for_winter": river_housed,
		"fuel_supported": prepared_heat and prior_housed < total,
		"clinic_supported": clinic,
		"shutters_repaired": choice_id in ["fit_city_shutters", "seal_cold_windows"],
		"summary": summary,
		"outstanding": outstanding
	}
	return outcome

static func _context(state: WorldState, housing: Dictionary, supply: Dictionary, spare: int) -> String:
	var text := "У Марека октябрьский список квартир. Тем, кому дали ключи до весны, разрешение менять не надо."
	if int(housing["pending"]) > 0:
		text += " Семьи, которым ещё нужно зимнее место, — %d. Срок приходской комнаты истекает: туда ждут гостей епархии." % housing["pending"]
		text += "\n\nПри караульне готовы дать лавки на время. Хозяева домов предлагают комнаты до весны за оплату дров. У города есть пустые комнаты, но в них надо навесить ставни."
		if spare > 0:
			text += " В готовых домах нижнего города свободных мест — %d." % spare
		if _has_luka_note(state):
			text += " Лука нашёл хозяев, которым нужна помощь по двору. Семьи согласны, если впишут, сколько работы от них ждут."
	else:
		text += " Все семьи из списка уже разместились. Надо сохранить за ними комнаты и сверить, нет ли новых условий у хозяев."
		text += "\n\nКопии у писца готовы. В двух комнатах продувают ставни. Плотнику понадобится древесина, чтобы их подогнать."
		if _has_luka_note(state):
			text += " Лука предлагает навещать семьи раз в неделю и держать копии условий под рукой."
	if int(supply.get("fuel_delivered", 0)) > 0:
		text += " После подвоза дров семьи пустили отогреться у пекарни."
	return text

static func _housing(state: WorldState) -> Dictionary:
	var october: Dictionary = state.facts.get("october1249_shelter", {})
	var total := maxi(0, int(october.get("households_in_need", 0)))
	var housed := clampi(int(october.get("winter_housed", 0)), 0, total)
	var river_housed: bool = october.get("river_household_housed_for_winter", false)
	return {"total": total, "housed": housed, "pending": total - housed, "river_housed": river_housed,
		"river_pending": october.get("river_household_in_need", false) and not river_housed}

static func _spare_city_homes(state: WorldState) -> int:
	var june: Dictionary = state.facts.get("june_housing", {})
	var october: Dictionary = state.facts.get("october1249_shelter", {})
	var occupied := int(june.get("residence") == "lower_city_house")
	if october.get("lodging") == "lower_city_houses":
		occupied += int(october.get("winter_housed", 0))
	return maxi(0, int(state.development.levels.get("housing", 0)) - 1 - occupied)

static func _has_luka_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get(CHAPTER_FACT, {})
	return not str(chapter.get("lodging_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
