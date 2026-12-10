extends RefCounted

const FUEL := preload("res://simulation/december1249_fuel.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const FACT := "december1249_bread"
const CASE_ID := "december1249_bread_issue"
const TITLE := "Первая хлебная выдача"
const GROUPS := 3
const HOUSEHOLDS_PER_GROUP := 2
const OPEN_GRAIN_COST := 2

static func terms(state: WorldState) -> Dictionary:
	var fuel: Dictionary = state.facts.get(FUEL.FACT, {})
	if state.facts.has(FACT) or not fuel.get("finished", false):
		return {}
	var bakeries := int(fuel.get("bakeries_operating", 0))
	if bakeries not in [1, 2]:
		return {}
	var winter := remaining_reserve(state)
	var context := "С трёх улиц пришли шесть семей, по две с каждой. Одним нужен хлеб с утра, у других ещё есть мука на день. Марек просит решить, кто получит хлеб сегодня."
	if bakeries == 1:
		context += " Печь с повреждённой трубой закрыта. Вторая пекарня успеет испечь хлеб самое большее для четырёх семей."
	else:
		context += " Обе пекарни готовы. Если хватит зерна, до вечера успеют испечь для всех шести."
	context += "\n\nПекари готовы отдать один противень с каждой исправной печи. Одного противня хватает на две семьи. Из свободного амбарного зерна можно сделать отдельную выпечку."
	if winter > 0:
		context += " Под зимней печатью осталось зерна, мер — %d. Одной меры хватит на хлеб для двух семей. Пекари готовы добавить один противень к выдаче из запаса." % winter
	else:
		context += " Зимнего зерна под печатью уже нет."
	var options := {}
	if _consulted_marta(state):
		options["marta_neighbour_loaves"] = _option("Принять лишний противень от пекаря и выдать хлеб соседям по спискам Марты")
		context += " Марта нашла пекаря с остатком муки. Испечёт ещё противень, если поставить его раньше платных заказов."
	if fuel.get("hearing_witness_arrived", false):
		context += "\n\nУ ворот ждёт октябрьский раздатчик. Пока он здесь, можно сверить старую жалобу и включить пропущенные семьи в нынешнюю очередь. Хлеб на это дадут пекари из своей муки."
		options["hear_waiting_claimants"] = _option("Сверить старую жалобу при раздатчике и выдать хлеб по исправленной очереди")
	options.merge({
		"shared_bakehouses": _option("Принять хлеб от пекарен. Выдать его тем, у кого совсем нет муки"),
		"use_open_grain": _option("Дать две меры открытого зерна на выдачу по спискам улиц", {"grain": OPEN_GRAIN_COST},
			{"grain": int(state.resources.get("grain", 0))})
	})
	if winter > 0:
		var draw := mini(winter, bakeries)
		var amount := RESOURCE_PRICE.caption({"grain": draw})
		var choice := _option("Открыть зимний запас для пекарен · " + amount)
		choice["winter_drawn"] = draw
		options["open_winter_reserve"] = choice
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(_state: WorldState) -> String:
	return "Марта ведёт пальцем по запискам. «Тут родители с детьми, тут двое стариков, которые за хлебом сами не дойдут. Пекарь из переулка оставил муку от заказа. Даст ещё противень, если испечь его прямо сейчас. Платные заказы тогда подождут. Я сведу его со старостой, они отнесут хлеб по дворам»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var fuel: Dictionary = state.facts[FUEL.FACT]
	var bakeries := int(fuel["bakeries_operating"])
	var before := remaining_reserve(state)
	var paid: Dictionary = option["cost"]
	var open_draw := int(paid.get("grain", 0))
	var winter_draw := int(option.get("winter_drawn", 0))
	var groups := bakeries
	var contributed := bakeries
	var outcome := ""
	var hearing_closed := choice_id == "hear_waiting_claimants"
	match choice_id:
		"shared_bakehouses":
			outcome = "Пекари вынесли хлеб к открытию ворот. Первым дали тем, кто пришёл с пустыми мешками для муки. «Мне на сегодня нужно, на завтра зайду опять», — говорит женщина, делит хлеб пополам и убирает куски за пазуху."
			_react(state, "guilds", 1, "Пекари сами определили время выдачи хлеба из своей муки.")
		"use_open_grain":
			contributed = 1 if bakeries == 2 else 0
			groups = open_draw + contributed
			outcome = "Из открытого отсека отмерили две меры. Пекари выдали хлеб по спискам улиц. У крыльца записывали каждый двор, чтобы никто не занял две очереди."
			if contributed > 0:
				outcome += " К амбарной выпечке добавили ещё противень от второй пекарни."
			_react(state, "guilds", 1, "Амбар дал открытое зерно, и пекари выдали хлеб по спискам.")
		"open_winter_reserve":
			contributed = 1
			groups = winter_draw + contributed
			outcome = "Марек снял зимнюю печать при старосте. Пекарям отмерили %s. Они испекли хлеб и добавили один противень из своей муки." % RESOURCE_PRICE.caption({"grain": winter_draw})
			if winter_draw < before:
				outcome += " Остаток снова опечатали."
			else:
				outcome += " Старосте показали опустевший отсек."
		"marta_neighbour_loaves":
			contributed = bakeries + 1
			groups = contributed
			outcome = "Пекарь сперва поставил хлеб для соседей. Марта и староста отнесли его тем, кто сам к воротам не вышел. У прилавка уже спросили, почему покупатели ждут дольше обычного."
			_react(state, "guilds", -1, "Лишний противень отдали соседям, платные заказы вышли позже.")
		"hear_waiting_claimants":
			outcome = "Раздатчик показывает, каким знаком отмечал тех, кто ещё ждал. Женщины находят свои имена. Марек убирает ошибочные отметки о выдаче, а пекари зовут к крыльцу по исправленному списку. «Мне бы тогда просто сказали, что ещё ждать», — говорит одна из женщин."
			_react(state, "rural", 1, "Раздатчик и получатели сверили старую жалобу при Мареке. Ошибочные отметки в списке исправили.")
	var served := groups * HOUSEHOLDS_PER_GROUP
	var requested := GROUPS * HOUSEHOLDS_PER_GROUP
	var summary := "Хлеб получили %d из %d семей." % [served, requested]
	if served < requested:
		summary += " Остальные остались в списке на следующую выдачу."
	if hearing_closed:
		summary += " Разбор октябрьской выдачи завершили при раздатчике."
	if open_draw > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - open_draw
	state.facts[FACT] = {
		"choice": choice_id, "paid": paid.duplicate(), "bakeries_operating": bakeries,
		"bread_groups_served": groups, "bread_groups_total": GROUPS, "baker_trays_contributed": contributed,
		"households_served": served, "households_requested": requested,
		"winter_drawn": winter_draw, "open_grain_drawn": open_draw, "prior_hearing_closed": hearing_closed, "summary": summary
	}
	state.facts[FACT]["winter_reserved_remaining"] = remaining_reserve(state)
	if served == requested:
		state.public_health = mini(100, state.public_health + 1)
	_react(state, "rural", groups - 1, summary)
	return outcome + "\n\n" + summary

static func remaining_reserve(state: WorldState) -> int:
	return state.winter_grain_remaining()

static func _consulted_marta(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("december1249_chapter", {})
	return not str(chapter.get("bread_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	if amount != 0:
		(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
