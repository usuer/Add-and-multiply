extends RefCounted

const RIVER_HOMES := preload("res://simulation/april_river_homes.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "three_fields_pact"
const FACT := "april_sowing_pact"
const TITLE := "Упряжки для трёх полей"
const GROUPS := 3

static func terms(state: WorldState) -> Dictionary:
	var freight: Dictionary = state.facts.get("april_freight", {})
	var survey: Dictionary = state.facts.get("april_survey", {})
	if state.facts.has(FACT) or not freight.get("finished", false) or not survey.has("choice") \
			or not state.facts.has(RIVER_HOMES.FACT):
		return {}
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	return {
		"title": TITLE,
		"context": _context(freight, survey),
		"options": {
			"hire_shared_teams": _option("Оплатить работу трёх упряжек к началу сева", {"gold": 3}, available),
			"lend_sowing_seed": _option("Выдать семена из амбара и оставить остаток на случай разлива", {"grain": 2}, available),
			"alternate_teams": _option("Разделить две местные упряжки между полями по очереди")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var freight: Dictionary = state.facts["april_freight"]
	var survey: Dictionary = state.facts["april_survey"]
	var cost: Dictionary = option["cost"]
	var seed_groups := _available_seed_groups(freight)
	var teams_assigned := 2
	var seed_reserve := 0
	var public_register := bool(survey.get("public_estimate", false))
	var outcome := ""
	match choice_id:
		"hire_shared_teams":
			teams_assigned = GROUPS
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Казна оплатит три упряжки, каждой деревне закрепили свою.")
			outcome = "Старостам выдали по монете за работу каждой упряжки. Они оставили две местные и позвали третью из соседней деревни. Каждому полю назначили возницу и утро, когда он выйдет пахать."
		"lend_sowing_seed":
			seed_reserve = 2 - (GROUPS - seed_groups)
			seed_groups = GROUPS
			teams_assigned = GROUPS if int(freight.get("tool_groups_served", 0)) == GROUPS else 2
			_react(state, "rural", 2, "В амбарах трёх деревень хватит семян. Для низкого поля отложили запас.")
			_react(state, "guilds", -1, "Две меры из казённого амбара пошли на сев. Мельник рассчитывал на них для очередного помола.")
			outcome = "Марта отмерила две меры из казённого амбара. Для всех полей собрали семена, остаток опечатали на случай, если низину снова зальёт."
			if teams_assigned == GROUPS:
				outcome += " Третью упряжку одолжили из соседней деревни вместе с возницей. Рабочие инструменты там уже были после подвоза."
			else:
				outcome += " На первую неделю есть только две упряжки. Дальнее поле ждёт, когда освободится одна из них."
		"alternate_teams":
			_react(state, "rural", 1, "Старосты поделили две упряжки. Дальнее поле ждёт работы после установленной очереди.")
			outcome = "Старосты отдали две упряжки полям, которые уже подсохли. Дальнему полю обещали следующую смену. Его староста сложил лист с очередью. «Тогда присылайте мне возницу, как те закончат. По местам ходить и выяснять я не буду»."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("grain"):
		state.resources["grain"] = int(state.resources.get("grain", 0)) - int(cost["grain"])
	var ready := mini(seed_groups, teams_assigned)
	outcome += "\n\nК первой неделе мая семена и упряжки есть для %d из %d полей." % [ready, GROUPS]
	if public_register:
		outcome += " Марек вывесил очередь работ у рыночных весов рядом с обмером берега."
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"groups_total": GROUPS,
		"seed_groups": seed_groups,
		"seed_reserve": seed_reserve,
		"teams_assigned": teams_assigned,
		"groups_ready": ready,
		"groups_waiting": GROUPS - ready,
		"work_through": "first_may_week",
		"public_register": public_register
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var pact: Dictionary = state.facts.get(FACT, {})
	var scene := ""
	match str(pact.get("choice", "")):
		"hire_shared_teams":
			scene = "Староста ведёт возниц вдоль поля. Один садится на ограду и счищает землю с сапога. «На рассвете можно начинать. Хозяину скажите, чтобы упряжь до утра у ворот оставил»."
		"lend_sowing_seed":
			var reserve_label := RESOURCE_PRICE.caption({"grain": int(pact.get("seed_reserve", 0))})
			scene = "В сухом амбарном углу Марта привязывает бирку к семенам. «Тут %s. Если низкое поле не зальёт, оставим на пересев». Староста проверяет, закрылись ли ставни." % reserve_label
		"alternate_teams":
			scene = "Гаврила зовёт к столу старосту с дальнего поля. Тот прижимает пальцем строку в очереди. «Я за этой упряжкой сам приду. Моим скажу, чтоб сперва канаву прочистили»."
	if int(pact.get("groups_waiting", 0)) > 0:
		if int(pact.get("teams_assigned", 0)) < GROUPS:
			scene += " Староста с дальнего поля ещё ждёт упряжку."
		else:
			scene += " Дальнему полю ещё нужны семена."
	return scene

static func _available_seed_groups(freight: Dictionary) -> int:
	return mini(GROUPS, int(freight.get("seed_groups_supplied", 0)) + 1)

static func _context(freight: Dictionary, survey: Dictionary) -> String:
	var delivered := int(freight.get("seed_groups_supplied", 0))
	var text := "Сошла вода, и старосты трёх деревень пришли за упряжками к весеннему севу. Два поля уже можно готовить, на третьем ещё чистят отводную канаву. Подвоз в начале апреля обеспечил семенами %d из %d полей. Если семян не хватает, Гаврила добавит общий мешок из своей деревни." % [delivered, GROUPS]
	text += "\n\nНа первую неделю мая своих упряжек только две. Можно нанять третью или выдать семена и запас из казённого амбара. Гаврила согласен начинать по очереди. Староста с дальнего поля спрашивает: «Если меня опять последним поставите, кто скажет людям, в какое утро выходить?»"
	if int(freight.get("tool_groups_served", 0)) == GROUPS:
		text += " Деревни получили исправные инструменты для всех полей. Соседи готовы дать ещё одну упряжку с возницей, если найдутся семена для всех."
	if survey.get("public_estimate", false):
		text += " Марек предложил огласить и эту очередь у весов, где уже вывесили обмер берега."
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
