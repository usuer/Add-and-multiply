extends RefCounted

const RESERVE := preload("res://simulation/october1249_reserve.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "october1249_first_frost"
const FACT := "october1249_shelter"
const TITLE := "Ночлег после первого инея"
const REVIEW := "october1249_review"
const HEATING_COST := 2
const FLOOR_WOOD := 2

static func terms(state: WorldState) -> Dictionary:
	var reserve: Dictionary = state.facts.get(RESERVE.FACT, {})
	if not reserve.get("finished", false) or state.facts.has(FACT):
		return {}
	var homes: Dictionary = state.facts.get("june_housing", {})
	var river_family := _needs_river_lodging(homes)
	var households := 2 if river_family else 1
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var options := {
		"open_parish_hall": _option("Открыть комнату прихода до разбора адресов"),
		"pay_host_heating": _option("Оплатить хозяевам отопление до весны", {"gold": HEATING_COST * households}, available),
		"refit_civic_room": _option("Настелить пол в городских комнатах и отдать их семьям до весны", {"wood": FLOOR_WOOD}, available)
	}
	var spare_houses := _available_city_homes(state, homes)
	if spare_houses > 0:
		var title := "Предоставить жильё в новых домах нижнего города"
		if spare_houses < households:
			title = "Отдать свободный городской дом семье с Речной улицы. Второй семье дать приходской ночлег"
		options["assign_city_housing"] = _option(title)
	if _inspected(state):
		options["guarantee_hearths"] = _option("Закрепить тёплые места по договорённости Луки до весны")
	return {"title": TITLE, "context": _context(state, homes, river_family), "options": options}

static func visit_text(state: WorldState) -> String:
	var homes: Dictionary = state.facts.get("june_housing", {})
	if _needs_river_lodging(homes):
		return "Лука знакомит вас с двумя хозяевами. «У вдовы пустует комната у кухни. Семья с Речной улицы готова помогать ей с водой. Второй хозяин сам позвал семью с верхнего спуска смотреть комнату. Они согласились помогать ему таскать дрова. Оба дадут ключи до весны, если мы запишем, сколько работы за это ждут»."
	return "Лука зовёт хозяина постоялого двора. «У него сухая комната при кухне. Возчик сам предложил подвозить дрова раз в неделю. Осталось при них обоих записать условие, чтобы зимой хозяин не попросил ещё и плату»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var homes: Dictionary = state.facts.get("june_housing", {})
	var river_family := _needs_river_lodging(homes)
	var households := 2 if river_family else 1
	var winter_housed := households
	var returned_shed := false
	var lodging := ""
	var outcome := ""
	match choice_id:
		"open_parish_hall":
			winter_housed = 0
			lodging = "parish_review"
			outcome = "Лука берёт ключ от гостевой комнаты. «Две недели здесь можно жить. Потом приедут люди из епархии. К тому дню назовите мне другой адрес». Лавки перенесли к печи и выдали одеяла."
			_react(state, "clergy", -1, "Приход отдал гостевую комнату на две недели. Приезжим придётся найти ночлег в другом месте.")
		"pay_host_heating":
			lodging = "heated_host_rooms"
			outcome = "Хозяева расписались за топливо и дали семьям ключи до весны. Один сразу развёл огонь в печи. «Поставь рукавицы сюда. За тепло деньги уже взял, два раза просить не буду»."
			_react(state, "rural", 2, "Казна оплатила топливо хозяевам. Семьям дали зимние комнаты.")
		"refit_civic_room":
			lodging = "civic_rooms"
			returned_shed = _workshop_lease_expired(state, homes)
			outcome = "Плотник настелил пол в комнатах при городском дворе. Писарь внёс туда семьи до весны. Гонцам теперь придётся спать над караульной, где лавок меньше."
			if returned_shed:
				outcome += " Мастерская сдала ключ от отсека, взятого до осеннего торга. Освободившееся место вернули под общие доски."
			_react(state, "military", -1, "В городских комнатах теперь живут семьи. Для ночных гонцов оставили меньше мест.")
		"assign_city_housing":
			lodging = "lower_city_houses"
			winter_housed = mini(households, _available_city_homes(state, homes))
			if winter_housed < households:
				outcome = "Семья с Речной улицы перевезла вещи в новый дом. Вторую семью Лука оставил в приходской комнате до разбора. «К концу двух недель приходите с адресом», — напомнил он."
			else:
				outcome = "Писарь выдал ключи от готового жилья в нижнем городе. Возчик уже спрашивает, по какой улице будет ближе ходить к амбарам. Следующий проситель остаётся в очереди."
			_react(state, "rural", 1, "Свободное жильё в нижнем городе получили люди, которым пришлось искать крышу перед холодами.")
		"guarantee_hearths":
			lodging = "parish_guarantees"
			outcome = "Лука прочитал уговор по строкам. За жильё хозяева получат оговорённую помощь по двору. До весны они не станут собирать плату. Писарь выдал сторонам копии, и хозяева отдали ключи."
			_react(state, "clergy", 1, "Лука закрепил зимний ночлег у прихожан. Размер помощи хозяевам записали при жильцах.")
	var cost: Dictionary = option["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	var temporary := households - winter_housed
	var clinic_supported := int(state.development.levels.get("clinic", 0)) > 0
	if clinic_supported:
		outcome += " В лечебнице осмотрели тех, кто промёрз на ночлеге. Лекарь назначил, кому утром вернуться на перевязку."
	var health_gain := int(winter_housed == households) + int(clinic_supported)
	state.public_health = mini(100, state.public_health + health_gain)
	var summary := ""
	if households == 1:
		summary = "Семья получила жильё до весны." if temporary == 0 else "У семьи сейчас есть крыша. Постоянный адрес на зиму ещё предстоит выбрать."
	elif winter_housed == 0:
		summary = "Обе семьи ночуют в приходской комнате. Зимних адресов пока нет."
	elif temporary == 0:
		summary = "Обе семьи получили жильё до весны."
	else:
		summary = "Семья с Речной улицы получила городской дом. Вторая семья пока у прихода."
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"households_in_need": households,
		"winter_housed": winter_housed,
		"temporary_households": temporary,
		"river_household_in_need": river_family,
		"river_household_housed_for_winter": river_family and winter_housed > 0,
		"repair_pending": int(homes.get("repair_pending", 0)) > 0,
		"temporary_until": REVIEW if temporary > 0 else "",
		"lodging": lodging,
		"clinic_supported": clinic_supported,
		"shed_returned": returned_shed,
		"summary": summary,
		"outstanding": summary if temporary > 0 else ""
	}
	return outcome

static func _context(state: WorldState, homes: Dictionary, river_family: bool) -> String:
	var text := "Утром у амбаров белеет иней. Возчик с верхнего спуска привёл жену и сына. Они остались чинить телеги после осеннего торга и спали под навесом. «Вчера сын мёрз даже в моём плаще. Покажите, где можно поставить сундук до снега»."
	if river_family:
		text += " К ним пришла семья с Речной улицы. Срок их ночлега при приходе закончился после жатвы. Опоры дома по-прежнему ждут ремонта."
	elif homes.get("residence") == "lower_city_house":
		text += " Семья с Речной улицы остаётся в новом городском доме. Её адрес заново определять не нужно."
	text += "\n\nЛука может открыть гостевую комнату на две недели. До весны готовы пустить хозяева за оплату топлива. В городских комнатах пусто, но туда нужен пол."
	if _workshop_lease_expired(state, homes):
		text += " Ключ от отсека, который мастерская брала до торга, тоже пора забрать. За работой там сможет проследить тот же плотник."
	if _available_city_homes(state, homes) > 0:
		text += " Есть свободные места в новых домах нижнего города."
	if int(state.development.levels.get("clinic", 0)) > 0:
		text += " Лекарь примет в городской лечебнице тех, кто промёрз под навесом."
	if _inspected(state):
		text += " После разговора с Лукой у вас есть согласие хозяев на помощь по двору в счёт жилья."
	return text

static func _needs_river_lodging(homes: Dictionary) -> bool:
	return homes.get("residence") == "parish_house" and homes.get("temporary_until") == "until_harvest" \
		and int(homes.get("repair_pending", 0)) > 0

static func _available_city_homes(state: WorldState, homes: Dictionary) -> int:
	var occupied := int(homes.get("residence") == "lower_city_house")
	return maxi(0, int(state.development.levels.get("housing", 0)) - 1 - occupied)

static func _workshop_lease_expired(state: WorldState, homes: Dictionary) -> bool:
	var fair: Dictionary = state.facts.get("september1249_chapter", {})
	return fair.get("finished", false) and homes.get("shed_use") == "rented_bay" and homes.get("temporary_until") == "autumn_fair"

static func _inspected(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("october1249_chapter", {})
	return not str(chapter.get("shelter_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var reason := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": reason.is_empty(),
		"reason": reason,
		"cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
