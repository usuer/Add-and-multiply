extends RefCounted

const FIELDS := preload("res://simulation/may_fields.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "may_boundary_strip"
const FACT := "may_land_rights"
const TITLE := "Полоса у старой межи"
const FAMILIES_TOTAL := 2
const REVIEW_DEADLINE := "second_june_week"

static func terms(state: WorldState) -> Dictionary:
	var work: Dictionary = state.facts.get(FIELDS.FACT, {})
	if state.facts.has(FACT) or not work.get("finished", false):
		return {}
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	var options := {}
	var context := _context(int(work["fields_sown"]))
	if _consulted_miron(state):
		options["witness_line_agreement"] = _option("Дать обеим семьям сеять до разбора и записать их уговор при свидетелях")
		context += " При Мироне семьи готовы поделить работу до разбора. Урожай со спорного края внесут в книгу отдельно, чтобы позже поделить по подтверждённой меже."
	options.merge({
		"survey_borders": _option("Оплатить обмер межи при обеих семьях", {"gold": 2}, available),
		"loan_common_strip": _option("Выделить обеим семьям край выгона и дать семена", {"grain": 1}, available),
		"restore_old_line": _option("До обмера оставить посев за той семьёй, что работала здесь прежде")
	})
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(_state: WorldState) -> String:
	return "Мирон подвигает к вам скамью. «Камень унесло, это обе семьи видели. Где кто до паводка пахал, по следу не узнаешь. Я бы дал им засеять полосу по уговору, пока есть время. Спорный урожай запишем отдельно до разбора. Обе семьи у меня подпишутся, если позвать их вместе»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var settled := FAMILIES_TOTAL
	var confirmed := false
	var until := REVIEW_DEADLINE
	var payment_due := false
	var outcome := ""
	match choice_id:
		"survey_borders":
			confirmed = true
			until = ""
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Обе семьи присутствовали при обмере и получили по копии записи о подтверждённой меже.")
			outcome = "Землемер отмерил расстояния от двух камней, которые остались на месте. Линию провели заново при обеих семьях. За двумя рядами ухаживает Ива, за тремя со стороны дороги — семья Левона. Они поставили новую вешку и расписались в книге. Теперь обеим есть где сеять."
		"loan_common_strip":
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, "Обе семьи посеяли на временно выделенном выгоне. Староста ищет другое место для скота.")
			outcome = "У края общего выгона обеим семьям выделили место и отмерили зерно на посев. Спорную полосу пока не трогают. К концу второй недели июня староста должен сверить уговор: посеянное пока оставят за семьями. «Коров я на верхний склон поведу. Дальше, но сеять им где-то надо», — говорит он."
		"restore_old_line":
			settled = 1
			_react(state, "rural", -1, "Ива сохранила привычный посев. Семье Левона велели ждать нового разбора и не засевать спорный край.")
			outcome = "До разбора у старой межи сеет Ива. Она обрабатывала эту землю до паводка. Левон уводит лошадь к дороге. «Скажи хоть день, когда вызовут. Потом уже пересевать поздно будет». Его просьба осталась у писаря, разбор назначили на вторую неделю июня."
		"witness_line_agreement":
			payment_due = true
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Ива и Левон согласились сеять сейчас, а спорную часть урожая записать отдельно до подтверждения межи.")
			outcome = "При Мироне обе семьи поделили работу так, чтобы успеть с посевом. На крайнем ряду Левон вбил колышек. К концу второй недели июня нужно решить, чей этот край. Урожай со спорного ряда внесут отдельной строкой и поделят, когда подтвердят межу."
	var cost: Dictionary = option["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("grain"):
		state.resources["grain"] = int(state.resources.get("grain", 0)) - int(cost["grain"])
	state.facts[FACT] = {
		"choice": choice_id,
		"rule": choice_id,
		"paid": cost.duplicate(),
		"families_total": FAMILIES_TOTAL,
		"families_settled": settled,
		"boundary_confirmed": confirmed,
		"temporary_until": until,
		"lease_payment_due": payment_due,
		"miron_reviewed": _consulted_miron(state)
	}
	return outcome

static func _context(sown: int) -> String:
	var text := "Сев начали на %d из %d участков. Узкую полосу у старой межи в прежний список не внесли. Паводок сдвинул межевой камень. Ива говорит, что её двору здесь всегда доставались два ряда. Левон показывает старую запись своего отца: их двор тоже пахал до камня. «Мне бы только место для трёх рядов, пока семена не отсырели», — говорит он." % [sown, FIELDS.FIELDS_TOTAL]
	text += "\n\nЗемлемер готов сверить границу по оставшимся меткам при обеих семьях. Пока они спорят, можно дать им место на общем выгоне с обещанным зерном на посев. Староста просит оставить прежний порядок, если обмера сейчас не будет. Тогда Левону придётся ждать ответа."
	return text

static func _consulted_miron(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("may_chapter", {})
	return not str(chapter.get("miron_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
