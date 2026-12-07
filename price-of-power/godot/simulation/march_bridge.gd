extends RefCounted

const ICE := preload("res://simulation/march_ice.gd")
const RELIEF := preload("res://simulation/march_relief.gd")
const FERRY := preload("res://simulation/march_ferry.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "spring_crossing_terms"
const FACT := "march_crossing_agreement"
const TITLE := "Кому поручить весеннюю переправу"
const DEADLINE := "second_april_week"

static func terms(state: WorldState) -> Dictionary:
	var ice: Dictionary = state.facts.get(ICE.FACT, {})
	var relief: Dictionary = state.facts.get(RELIEF.FACT, {})
	var ferry: Dictionary = state.facts.get(FERRY.FACT, {})
	if state.facts.has(FACT) or not ice.get("finished", false) or not relief.has("remaining_households") \
			or ferry.get("operator", "") not in ["city", "districts", "boatmen"] or ferry.get("through") != "end_of_march":
		return {}
	var spare_ramps := _can_reuse_ramps(ice, ferry)
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(relief, ferry, spare_ramps),
		"options": {
			"city_survey": _option("Оплатить независимый обмер для будущего моста", {"gold": 2}, available),
			"upper_landing": _option("Устроить сухой пешеходный спуск к лодкам", {"wood": 1 if spare_ramps else 2}, available),
			"carrier_survey": _option("Принять обмер за счёт Северина в обмен на первые грузовые рейсы по средам")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var ice: Dictionary = state.facts[ICE.FACT]
	var relief: Dictionary = state.facts[RELIEF.FACT]
	var ferry: Dictionary = state.facts[FERRY.FACT]
	var cost: Dictionary = option["cost"]
	var city_ferry_freight_funded: bool = ferry.get("operator") == "city"
	var survey_funded_by := ""
	var outcome := ""
	match choice_id:
		"city_survey":
			survey_funded_by = "city"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 1, "Город оплатил общий обмер берегов без передачи права первой разгрузки.")
			outcome = "За две монеты городской мастер взялся осмотреть оба берега и принести расчёт к концу второй недели апреля. Марек потребовал отдельно выписать цену и срок работ. Грузовладельцам мест вне очереди не дали."
		"upper_landing":
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "К лодкам теперь можно спуститься по сухому настилу выше размытой тропы.")
			outcome = "Плотники проложили настил к верхнему месту посадки. По нему уже ходят пешие с корзинами. Возы по-прежнему разгружают на берегу."
			if _can_reuse_ramps(ice, ferry):
				outcome += " Пригодились съёмные сходни, которые убрали до ледохода."
			outcome += " Заказывать обмер будущего моста пока не стали."
		"carrier_survey":
			survey_funded_by = "severin"
			_react(state, "guilds", -1, "В две апрельские среды первый грузовой рейс отдали Северину. Местные возчики ждут следующего.")
			outcome = "Северин нанимает мастера за свой счёт. Мастер принесёт расчёт к концу второй недели апреля, а Марек проверит его при местных возчиках. Взамен ящики Северина повезут первым грузовым рейсом в обе среды. Места для пассажиров сохраняются по прежним условиям."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"schedule": choice_id,
		"through": DEADLINE,
		"paid": cost.duplicate(),
		"operator": ferry["operator"],
		"ferry_terms_extended": true,
		"city_ferry_freight_funded": city_ferry_freight_funded,
		"survey_due": DEADLINE if not survey_funded_by.is_empty() else "",
		"survey_funded_by": survey_funded_by,
		"upper_landing_ready": choice_id == "upper_landing",
		"merchant_priority": choice_id == "carrier_survey",
		"remaining_households": int(relief["remaining_households"]),
		"passenger_groups_carried": int(ferry["passenger_groups_carried"]),
		"cargo_lots_carried": int(ferry["cargo_lots_carried"]),
		"portable_ramps_reused": choice_id == "upper_landing" and _can_reuse_ramps(ice, ferry)
	}
	if city_ferry_freight_funded:
		outcome += " Купцы уплатили задаток за апрельский подвоз товаров. Из этой платы лодочник получит деньги за работу. Писарь остаётся у спуска, пешие едут бесплатно."
	return outcome + " Мартовское расписание лодок продлили до конца второй недели апреля."

static func closing_scene(state: WorldState) -> String:
	var agreement: Dictionary = state.facts.get(FACT, {})
	var scene := ""
	match str(agreement.get("schedule", "")):
		"city_survey":
			scene = "В последний день марта городской мастер идёт к реке с мерной верёвкой. Ремиг показывает, где весной увязают колёса. «С этого места и начнём. Только утром, пока лодки не пришли», — говорит мастер."
		"upper_landing":
			scene = "Женщина спускается к лодке с корзиной, поправляет подол. «Вчера здесь по щиколотку была». Ремиг подхватывает второй узел. Тем временем возчик у прикола перекладывает мешки из телеги в лодку по одному."
		"carrier_survey":
			scene = "Марек прибивает к столбу апрельскую очередь. Северин находит обе среды и отходит от листа. Пассажирка спрашивает, где ей записаться. Лодочник открывает прежнюю книгу. «Имена всё так же сюда»."
	if scene.is_empty():
		return ""
	if int(agreement.get("remaining_households", 0)) > 0:
		scene += "\n\nУ одной семьи с затопленной улицы всё ещё нет своего места на ближайшие недели. Просьба о комнате остаётся у Марека."
	return scene

static func _context(relief: Dictionary, ferry: Dictionary, spare_ramps: bool) -> String:
	var scene := "Лодки снова ходят. Широкий спуск, по которому к воде подводили телеги, осыпался ещё во время ледохода. В первый день лодки перевезли %d из %d групп людей и %d из %d партий товара. Возы ждут на берегу." % [
		int(ferry["passenger_groups_carried"]), int(ferry["passenger_groups_total"]),
		int(ferry["cargo_lots_carried"]), int(ferry["cargo_lots_total"])
	]
	if int(relief["remaining_households"]) > 0:
		scene += " Одна семья с затопленной улицы всё ещё ищет комнату."
	scene += "\n\nРемиг предлагает позвать городского мастера. «Пусть скажет, где мост встанет и во что обойдётся. А то пока каждый цену с потолка зовёт». Северин готов сам заплатить за обмер, если его груз пойдёт первым по средам обеих недель."
	scene += "\n\nМожно пока устроить сухой спуск к лодкам для пеших."
	if spare_ramps:
		scene += " Сходни спасли в первую неделю марта. Одного бруса хватит, чтобы пустить их в дело."
	scene += " Прежние часы и правила посадки для пассажиров сохранят до конца второй недели апреля."
	if ferry.get("operator") == "city":
		scene += " Купцы готовы оплатить лодочнику апрельские рейсы из платы за груз. Пеших по-прежнему перевезут бесплатно."
	return scene

static func _can_reuse_ramps(ice: Dictionary, ferry: Dictionary) -> bool:
	return ice.get("portable_ramps_saved", false) and ferry.get("operator") != "districts"

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(),
		"reason": shortage,
		"cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
