extends RefCounted

const PACT := preload("res://simulation/april_sowing_pact.gd")
const RIVER_HOMES := preload("res://simulation/april_river_homes.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "may_sowing_window"
const FACT := "may_fields"
const TITLE := "Последняя неделя сева"
const FIELDS_TOTAL := 3

static func terms(state: WorldState) -> Dictionary:
	var pact: Dictionary = state.facts.get(PACT.FACT, {})
	if state.facts.has(FACT) or pact.get("work_through") != "first_may_week":
		return {}
	var ready := clampi(int(pact["groups_ready"]), 0, FIELDS_TOTAL)
	var seed_gap := maxi(0, int(pact["teams_assigned"]) - int(pact["seed_groups"]))
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	var options := {
		"hire_seed_teams": _option("Нанять упряжку с запасом семян до конца недели", {"gold": 3}, available)
	}
	if seed_gap > 0:
		options["lend_reserve_seed"] = _option("Одолжить семена из амбара тем, у кого уже есть упряжка", {"grain": seed_gap}, available)
	options["sow_ready_fields"] = _option("Сеять по апрельской очереди тем, у кого уже всё готово")
	return {"title": TITLE, "context": _context(pact, ready, seed_gap), "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var pact: Dictionary = state.facts[PACT.FACT]
	var ready := clampi(int(pact["groups_ready"]), 0, FIELDS_TOTAL)
	var planned := ready
	var paid: Dictionary = option["cost"]
	var seed := int(paid.get("grain", 0))
	var outcome := ""
	match choice_id:
		"hire_seed_teams":
			planned = mini(FIELDS_TOTAL, ready + 1)
			outcome = "Упряжка с семенами придёт с верхних полей завтра. Старшины договорились сперва послать её туда, где одного из двух не хватает."
			if ready == FIELDS_TOTAL:
				outcome = "Упряжку наняли на подмену. Если всё пойдёт по апрельскому списку, она возьмёт последнюю смену, и деревенские возчики смогут вернуться к своей работе раньше."
		"lend_reserve_seed":
			planned = mini(FIELDS_TOTAL, ready + seed)
			outcome = "Марта отмерила семена. Их примут только те, чью упряжку уже можно вывести. Старосты расписались за возврат зерна после жатвы."
		"sow_ready_fields":
			outcome = "Старостам велели начать с тех, кто готов по апрельской очереди. Они снова сверят список перед выходом. Запас амбара пока не трогают."
	state.state_treasury -= int(paid.get("gold", 0))
	if seed > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - seed
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": paid.duplicate(),
		"april_groups_ready": ready,
		"fields_total": FIELDS_TOTAL,
		"fields_planned": planned,
		"fields_sown": 0,
		"loan_groups": 0,
		"loan_due": "",
		"river_house_rechecked": false,
		"river_households_returned": 0,
		"finished": false,
		"arrival_text": ""
	}
	return outcome

static func finish(state: WorldState) -> void:
	var work: Dictionary = state.facts.get(FACT, {})
	if work.is_empty() or work.get("finished", false):
		return
	var sown := int(work["fields_planned"])
	var ready := int(work["april_groups_ready"])
	var loan_groups := 0
	var text := ""
	match str(work["choice"]):
		"hire_seed_teams":
			if sown > ready:
				text = "Наёмная упряжка пришла с семенами. К субботе ещё одна группа дворов успела провести сев. Возчик забрал плату у старост и повёл лошадей домой."
			else:
				text = "Наёмный возчик взял последнюю смену. Соседи успели вернуться на свои участки; в общей книге отметили все три посева."
			_react(state, "rural", 2, "Наёмная упряжка вышла в поле в срок и разделила работу с местными дворами.")
		"lend_reserve_seed":
			loan_groups = sown - ready
			text = "Марта выдала семена группам, у которых уже стояли упряжки. Старосты принесли расписки, а на полях отметили последние ряды. Возврат зерна записан на осень."
			_react(state, "rural", 1, "Подготовленные дворы получили семена из амбара с возвратом после жатвы.")
		"sow_ready_fields":
			text = "Старосты обошли поля и принесли список засевших. В книгу внесли только те участки, где семена уже легли в землю."
			if sown < FIELDS_TOTAL:
				_react(state, "rural", -1, "При прежней очереди часть дворов не успела начать сев.")
	if sown == FIELDS_TOTAL:
		state.public_order = mini(100, state.public_order + 1)
	text += " К концу недели посеяно %d из %d участков. Полоса у старой межи в этот подсчёт не входит." % [sown, FIELDS_TOTAL]
	var housing: Dictionary = state.facts.get(RIVER_HOMES.FACT, {})
	var rechecked: bool = housing.get("choice") == "lend_repair_timber" and housing.get("temporary_until") == "first_may_week"
	if rechecked:
		text += "\n\nМастер поднял половицу у возчика и проверил новые опоры. Дом снова пригоден для жилья. Семья отнесла соседу одолженное одеяло и вернулась на Речную улицу."
	work.merge({
		"fields_sown": sown,
		"loan_groups": loan_groups,
		"loan_due": "autumn_measure" if loan_groups > 0 else "",
		"river_house_rechecked": rechecked,
		"river_households_returned": int(housing["households_total"]) if rechecked else 0,
		"finished": true,
		"arrival_text": text
	}, true)

static func arrival(state: WorldState) -> String:
	var work: Dictionary = state.facts.get(FACT, {})
	return str(work.get("arrival_text", "")) if work.get("finished", false) else ""

static func _context(pact: Dictionary, ready: int, seed_gap: int) -> String:
	var text := "По апрельскому списку к севу готовы %d из %d участков. Семена есть у %d групп дворов, упряжки назначены для %d. Гаврила приносит ком земли. «На верхнем поле земля уже рассыпается. Ещё неделя, и придётся сеять по жаре»." % [ready, FIELDS_TOTAL, int(pact["seed_groups"]), int(pact["teams_assigned"])]
	if ready == FIELDS_TOTAL:
		text += "\n\nСтаросты могут провести сев по прежней очереди. За три монеты хозяин с верхних полей сменит местных возчиков на последней работе, чтобы они раньше вернулись к своим участкам."
	else:
		text += "\n\nЗа три монеты хозяин с верхних полей даст упряжку и привезёт семена ещё на один участок. Можно работать по прежней очереди, если казне сейчас нужны монеты на другое."
	if seed_gap > 0:
		text += " Там, где упряжки уже назначили, но семян нет, Марта может дать зерно взаймы. Возврат после жатвы."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
