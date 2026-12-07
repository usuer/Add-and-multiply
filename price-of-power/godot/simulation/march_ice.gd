extends RefCounted

const CHARTER := preload("res://simulation/february_charter.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "last_dry_cart"
const FACT := "march_ice_closure"
const TITLE := "Последняя подвода у причала"
const FEBRUARY_SCHEDULES := {
	"public_watch": {
		"opening": "Во вторник открыли городские весы на рассвете, как договорились в феврале. До полудня приняли два местных воза и один с верхней пристани. Ремиг, приехавший первым, прошёл без спора.",
		"report": "Во вторник у городских весов приняли два местных воза и один приезжий.",
		"local_loads": 2, "early_shifts_held": 1, "early_shifts_cancelled": 1, "carrier_paid_shifts": 0, "portable_ramps_saved": false
	},
	"alternate_landing": {
		"opening": "Во вторник положили февральские съёмные сходни. Днём первым прошёл воз Ремига, за ним разгрузили воз с верхней пристани. Оба взвесили груз у городского писаря.",
		"report": "У городских весов записали по одному возу с каждого берега. Перед ледоходом Ремиг с рабочими подняли съёмные сходни на высокий двор. Их можно будет снова положить, когда найдут безопасное место.",
		"local_loads": 1, "early_shifts_held": 0, "early_shifts_cancelled": 0, "carrier_paid_shifts": 0, "portable_ramps_saved": true
	},
	"carrier_bond": {
		"opening": "Во вторник Северин отсчитал грузчикам плату при писаре и только тогда подошёл первым к причалу. Писарь записал вес с его весов. Следом приняли один местный воз.",
		"report": "В книге причала остались две строки за вторник. Северин прошёл первым и оплатил одну раннюю смену до начала работ. Следом взвесили местный воз. Других ранних смен Северину не обещали.",
		"local_loads": 1, "early_shifts_held": 1, "early_shifts_cancelled": 0, "carrier_paid_shifts": 1, "portable_ramps_saved": false
	}
}

static func terms(state: WorldState) -> Dictionary:
	var schedule := _schedule(state)
	if schedule.is_empty() or state.facts.has(FACT):
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var context: String = FEBRUARY_SCHEDULES[schedule]["opening"]
	context += "\n\nК вечеру вода уже дошла до настила нижнего причала. Две семьи из ближайших домов уходят на верхнюю улицу пешком. До темноты по набережной успеет пройти одна подвода. Что на неё грузить? Два ящика лекарки, три мешка семенного зерна или постели и сундуки из двух домов."
	context += "\n\nЧасовня примет лекарства без платы. Для зерна на верхнем складе просят доски: там мокрый пол. Чтобы собрать вещи из обоих домов до темноты, нужен ещё один человек. Он просит монету."
	return {
		"title": TITLE, "context": context,
		"options": {
			"save_medicines": _option("Отвезти два ящика с лекарствами в часовню"),
			"save_seed": _option("Вывезти семенное зерно и дать доски для хранения", {"wood": 2}, available),
			"save_households": _option("Оплатить помощь и вывезти вещи из обоих домов", {"gold": 1}, available)
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"february_schedule": _schedule(state),
		"closed_early": false, "closure_day": "",
		"tuesday_local_loads": 0, "tuesday_upstream_loads": 0,
		"early_shifts_held": 0, "early_shifts_cancelled": 0, "carrier_paid_shifts": 0,
		"portable_ramps_saved": false, "households_displaced": 0,
		"medicine_crates_saved": 0, "seed_sacks_saved": 0, "households_goods_saved": 0,
		"finished": false, "arrival_text": ""
	}
	var signed_orders := {
		"save_medicines": "Лекарка передала возчику два ящика и послала мальчика предупредить смотрителя часовни. Там освободят шкаф под ступенями.",
		"save_seed": "Староста велел грузить три мешка с семенами. На верхнем складе уже снимают с телеги доски. Казначей списал их со двора.",
		"save_households": "Старшина нанял помощника за монету и послал его к двум нижним домам. «Берите то, с чем спать. Тяжёлый шкаф оставьте».",
	}
	return signed_orders[choice_id]

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var schedule: Dictionary = FEBRUARY_SCHEDULES[order["february_schedule"]]
	var scene: String = schedule["report"]
	var rural := state.factions["rural"] as FactionState
	match str(order["choice"]):
		"save_medicines":
			order["medicine_crates_saved"] = 2
			state.public_health = mini(100, state.public_health + 2)
			scene += "\n\nК вечеру оба ящика довезли до часовни. Лекарка уже берёт оттуда полотно и мазь. Семена и домашние вещи остались внизу."
			(state.factions["clergy"] as FactionState).react(state.calendar.cycle, 1, "В часовне приняли оба ящика лекарки и начали выдачу.")
		"save_seed":
			order["seed_sacks_saved"] = 3
			scene += "\n\nК вечеру три мешка семян поставили на доски на верхнем складе. Староста пометил их для посева. Ящики лекарки и вещи из домов остались внизу."
			rural.react(state.calendar.cycle, 2, "Три мешка семенного зерна удалось вывезти на сухой склад до подъёма воды.")
		"save_households":
			order["households_goods_saved"] = 2
			state.public_order = mini(100, state.public_order + 1)
			scene += "\n\nК вечеру помощник вынес постели и два сундука. Жильцы забрали вещи на верхней улице. Семена и лекарства остались внизу."
			rural.react(state.calendar.cycle, 1, "Обе семьи забрали постели и вещи после ухода из нижних домов.")
	scene += "\n\nВ среду лёд пошёл. Старший убрал людей с причала и закрыл проход. Обе семьи из нижних домов дошли до верхней улицы, но вернуться домой пока нельзя."
	if int(schedule["early_shifts_cancelled"]) > 0:
		scene += " В четверг весы уже не открывали. Объявление сняли после закрытия причала."
	order.merge({
		"closed_early": true, "closure_day": "wednesday", "households_displaced": 2,
		"tuesday_local_loads": schedule["local_loads"], "tuesday_upstream_loads": 1,
		"early_shifts_held": schedule["early_shifts_held"], "early_shifts_cancelled": schedule["early_shifts_cancelled"],
		"carrier_paid_shifts": schedule["carrier_paid_shifts"], "portable_ramps_saved": schedule["portable_ramps_saved"],
		"finished": true, "arrival_text": scene
	}, true)

static func arrival(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(FACT, {})
	return str(order.get("arrival_text", "")) if order.get("finished", false) else ""

static func _schedule(state: WorldState) -> String:
	var charter: Dictionary = state.facts.get(CHARTER.FACT, {})
	var schedule := str(charter.get("schedule", ""))
	if charter.get("through") != "first_march_week" or not charter.get("ends_at_icebreak", false) or not FEBRUARY_SCHEDULES.has(schedule):
		return ""
	return schedule

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}
