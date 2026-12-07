extends RefCounted

const MARCH_RELIEF := preload("res://simulation/march_relief.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "river_street_inspection"
const FACT := "april_river_homes"
const TITLE := "Можно ли вернуться на Речную улицу"
const HOUSEHOLDS := 2

static func terms(state: WorldState) -> Dictionary:
	var relief: Dictionary = state.facts.get(MARCH_RELIEF.FACT, {})
	var survey: Dictionary = state.facts.get("april_survey", {})
	if state.facts.has(FACT) or not survey.has("choice") \
			or int(relief.get("households_total", 0)) != HOUSEHOLDS:
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(relief),
		"options": {
			"hire_house_carpenter": _option("Оплатить ремонт второго дома и вернуть обе семьи на Речную улицу", {"gold": 3}, available),
			"lend_repair_timber": _option("Дать две балки на ремонт и оставить хозяина у соседа до повторного осмотра", {"wood": 2}, available),
			"take_workshop_room": _option("Принять комнату для возчика в обмен на пользование городским сараем до конца мая")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var returned := 1
	var temporary_until := ""
	var concession := ""
	var outcome := "Семья с девочкой вернулась в свой дом. Мать распахнула окна, а девочка отыскала у порога старую скамейку."
	match choice_id:
		"hire_house_carpenter":
			returned = HOUSEHOLDS
			state.public_health = mini(100, state.public_health + 1)
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Обе семьи с Речной улицы вернулись в свои дома после осмотра и ремонта.")
			outcome += "\n\nЗа три монеты плотник сменил опоры во втором доме. К концу недели мастер ещё раз прошёл по полу и разрешил возчику вселиться. Тот принёс чайник и долго искал, куда поставить его на перекошенной печной полке."
		"lend_repair_timber":
			temporary_until = "first_may_week"
			_react(state, "rural", 1, "Второй семье дали балки на ремонт. До нового осмотра её примет сосед.")
			outcome += "\n\nСосед привёз козлы, с княжеского двора подвезли две балки. Возчик взялся менять опоры сам. До осмотра на первой неделе мая семья побудет у соседа. «Скажите, в какой день придёте. Я тогда половицу заранее сниму»."
		"take_workshop_room":
			temporary_until = "end_may"
			concession = "municipal_shed"
			_react(state, "rural", 1, "Возчику устроили сухой ночлег до конца мая. Его собственный дом ещё ждёт ремонта.")
			_react(state, "guilds", -1, "Сухой городской сарай на время отдали одной мастерской. Остальным придётся хранить доски во дворах.")
			outcome += "\n\nХозяин мастерской отдал возчику ключ от сухой комнаты до конца мая. Марек на тот же срок разрешил мастерской сложить доски в свободном городском сарае. Ремонт дома отложили. «Сундук перевезу завтра», — сказал возчик и завернул ключ в тряпицу."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"households_total": HOUSEHOLDS,
		"houses_inspected": HOUSEHOLDS,
		"households_returned": returned,
		"households_housed": HOUSEHOLDS,
		"temporary_until": temporary_until,
		"repair_pending": HOUSEHOLDS - returned,
		"lodging_concession": concession
	}
	return outcome

static func _context(relief: Dictionary) -> String:
	var text: String = {
		"upper_row_rooms": "Договор о двух комнатах над верхним рядом истёк в конце марта.",
		"watch_drying_room": "У караула снова нужно место для снаряжения. Срок ночлега у печи уже вышел.",
		"neighbour_room": "Соседи приняли одну семью до конца марта. На другую с тех пор по очереди находили угол при приходе.",
		"castle_guest_rooms": "Срок ночлега в гостевых комнатах замка истёк, и Марек снова ждёт туда приезжих."
	}.get(relief.get("lodging"), "Временный ночлег, который нашли в марте, закончился.")
	text += " Вода сошла с Речной улицы, мастер осмотрел оба дома. Семья с девочкой уже может вернуться. У дома пожилого возчика подмыло две опоры. «Ключ с марта не снимал с пояса, — говорит возчик. — Скажите, печь хоть можно растопить?»"
	text += "\n\nПлотник берётся заменить опоры за неделю. Можно выдать балки возчику, и сосед даст ему ночлег до нового осмотра. Мастерская предлагает сухую комнату до конца мая за право сложить доски в свободном городском сарае. На сарай рассчитывали и другие мастера."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
