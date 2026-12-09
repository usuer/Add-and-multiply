extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "july_road_trial"
const FACT := "july_trial"
const TITLE := "Мука к июльскому торгу"
const FLOUR_LOTS := 3
const EXTRA_BOAT_COST := 2
const TOLL_PER_LOT := 2

static func terms(state: WorldState) -> Dictionary:
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	if state.facts.has(FACT) or not crossing.get("finished", false):
		return {}
	var boat_cost := {"gold": EXTRA_BOAT_COST}
	var shortage := RESOURCE_PRICE.shortfall(boat_cost, {"gold": state.state_treasury})
	var options := {
		"road_convoy": _option("Отправить гружёные возы по короткой дороге. Сбор на заставе пока не платить"),
		"river_carriers": _option("Принять рейс лодочников и дать им первую разгрузку на торгу"),
		"charter_extra_boat": _option("Нанять ещё одну лодку и сохранить общую очередь у причала", boat_cost, shortage)
	}
	if _has_route_note(state):
		options["split_consignment"] = _option("Две партии пустить по воде, долинный воз — по своему берегу")
	return {"title": TITLE, "context": _context(state, crossing), "options": options}

static func visit_text(state: WorldState) -> String:
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	var text := "У амбаров Марта раскладывает три накладные. «Смотрите, этот воз из Долинной уже на нашем берегу. Ему к заставе вовсе не надо. Две другие партии отдайте Ремигу. Он заберёт их выше моста одним заходом»."
	if crossing.get("passable", false):
		return text + " По нижней дороге долинный воз успеет к разгрузке."
	if _high_landing_ready(state):
		return text + " У верхнего спуска есть сухой подъезд. Воз может дождаться лодки там и пройти вместе с грузчиками."
	return text + " «У нижней колеи ещё вязко. Долинный воз пусть подождёт на нашем берегу, если будет буксовать. Я пришлю за ним людей после торга»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var crossing: Dictionary = state.facts["june_crossing"]
	var paid: Dictionary = option["cost"]
	var route := ""
	var loaded := FLOUR_LOTS
	var outcome := ""
	match choice_id:
		"road_convoy":
			route = "road"
			outcome = "Амбарный писец отправляет долинный воз прямо в Арден. Двум возчикам с северных мельниц Марек выдаёт обычные накладные. Им велено дождаться пропуска либо вернуться с записью о том, кто задержал груз."
		"river_carriers":
			route = "river"
			loaded = 2
			outcome = "Ремиг берёт на борт две партии с северных мельниц. У верхнего спуска долинная мука ждёт под навесом. Взамен за рейс Ремиг получает первую разгрузку и предупреждает остальных возчиков об очереди."
		"charter_extra_boat":
			route = "river"
			outcome = "За две монеты вторая лодка берёт долинную муку у верхнего спуска. На причале сохраняют прежнюю очерёдность. Все три накладные идут с хозяевами груза."
		"split_consignment":
			route = "split"
			outcome = "Из трёх накладных амбарный писец отделяет долинную. Воз пойдёт к торгу вдоль арденского берега. Ремиг заберёт муку северных мельниц выше заставы. У причала всех примут по общей очереди."
	state.state_treasury -= int(paid.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": paid.duplicate(),
		"route": route,
		"loaded": loaded,
		"local_access_ready": crossing.get("passable", false) or _high_landing_ready(state),
		"one_pass_honored": _can_pass_one_wagon(state),
		"finished": false
	}
	return outcome

static func finish(state: WorldState) -> void:
	var trial: Dictionary = state.facts.get(FACT, {})
	if trial.is_empty() or trial.get("finished", false):
		return
	var delivered := int(trial["loaded"])
	var held := 0
	var scene := ""
	match str(trial["choice"]):
		"road_convoy":
			delivered = 2 if trial["one_pass_honored"] else 1
			held = FLOUR_LOTS - delivered
			scene = "Долинную муку приняли первой. У северной заставы таможенник потребовал по две монеты за гружёный воз."
			if delivered == 2:
				scene += " Один северный воз пропустили по обычной накладной. Другой поставили под караульным навесом."
			else:
				scene += " Оба северных воза поставили под караульным навесом. Возчикам дали вернуться в Арден без муки."
		"river_carriers":
			scene = "Ремиг отдал муку двух северных мельниц пекарям до закрытия торга. Долинная партия осталась под навесом у верхнего спуска. У причала двое местных возчиков ждали, пока лодку разгрузят первой."
		"charter_extra_boat":
			scene = "Обе лодки пришли до полудня. Пекари приняли все три партии, а очередь на причале сохранилась. Доставку записали в амбарную книгу по каждой накладной."
		"split_consignment":
			if trial["local_access_ready"]:
				scene = "Долинный воз дошёл по своему берегу, две северные партии привезла лодка. У причала приняли все три накладные без пошлины и без перестановки очереди."
			else:
				delivered = 2
				scene = "Северную муку разгрузили вовремя. Долинный воз не прошёл вязкую колею и остался у верхнего спуска под навесом. Грузчики добрались туда после закрытия торга."
	var waiting := FLOUR_LOTS - delivered - held
	var summary := "К открытию торга приняли %d из %d партий муки." % [delivered, FLOUR_LOTS]
	if held > 0:
		summary += " На северной заставе под караулом осталось партий: %d." % held
	elif waiting > 0:
		summary += " У верхнего спуска осталась одна партия."
	if held == 0:
		scene += " Отдельно к Дарену вернулся дозорный: на северной заставе с пробного порожнего воза потребовали расписку об уплате сбора за будущий груз."
	trial.merge({
		"finished": true,
		"delivered": delivered,
		"cargo_held": held,
		"waiting_at_landing": waiting,
		"summary": summary,
		"arrival_text": scene
	}, true)
	var reaction := 2 if delivered == FLOUR_LOTS else -1
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, reaction, summary)
	if delivered == FLOUR_LOTS:
		state.public_order = mini(100, state.public_order + 1)

static func arrival(state: WorldState) -> String:
	var trial: Dictionary = state.facts.get(FACT, {})
	return str(trial.get("arrival_text", "")) if trial.get("finished", false) else ""

static func _context(state: WorldState, crossing: Dictionary) -> String:
	var text := "К малому июльскому торгу пекари ждут три партии купеческой муки. Одна из Долинной области, две с северных мельниц. Возчики слышали, что на короткой дороге у моста Северная марка поставила сборщика. Письменного требования в Ардене ещё не видели."
	text += "\n\nРемиг готов взять две партии выше заставы, если ему дадут разгрузиться первым. За две монеты можно нанять вторую лодку и сохранить общую очередь."
	if crossing.get("passable", false):
		text += " Нижнюю дорогу вдоль арденского берега после июньских работ открыли."
	elif _high_landing_ready(state):
		text += " Нижняя колея всё ещё разбита. После весенних работ остался сухой подъезд у верхнего спуска."
	else:
		text += " Нижняя колея после ливня ещё держит воду, а у верхнего спуска объезд только для пустого воза."
	if _has_route_note(state):
		text += " Марта сверила накладные. Долинная мука уже на вашем берегу и может идти отдельно."
	return text

static func _can_pass_one_wagon(state: WorldState) -> bool:
	var standing := int(state.diplomacy.relations.get("north_march", 0))
	return (state.facts.get("northern_terms") == "joint_ledger" and standing >= -15) \
		or (state.facts.get("northern_crossing") == "held" and standing >= 5)

static func _high_landing_ready(state: WorldState) -> bool:
	var spring: Dictionary = state.facts.get("march_crossing_agreement", {})
	var survey: Dictionary = state.facts.get("april_survey", {})
	return spring.get("upper_landing_ready", false) or survey.get("bank_marked", false)

static func _has_route_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("july_chapter", {})
	return not str(chapter.get("route_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, shortage: String = "") -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	return {
		"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}
