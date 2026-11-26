extends RefCounted

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var facts := state.facts
	var debt := int(facts.get("debt_to_family", 0))
	if debt > 0 and facts.get("family_debt_status") != "repaid":
		var text := "Двор ещё должен вернуть деньги семье Аделы. Сумма по расписке в монетах — %d." % debt
		if facts.get("family_debt_status") == "extended":
			text += " Семья согласилась ждать до конца лета."
		result.append({"title": "Семейная расписка", "text": text})

	if facts.get("rural_repair") == "winter_credit":
		var delivered := int(facts.get("autumn_grain_delivery", -1))
		var share := StoryTimeline.RURAL_GRAIN_SHARE
		if delivered < 0:
			result.append({"title": "Осенняя выдача зерна", "text": "Деревни первые в списке на осень. В летописи ещё нет расписки о выдаче."})
		elif delivered < share:
			var text := "По осенней грамоте деревни получили %d из %d мер. Допоставка пока не обеспечена." % [delivered, share]
			result.append({"title": "Осенняя выдача зерна", "text": text})

	var gate_text := _north_gate_text(facts)
	if not gate_text.is_empty():
		result.append({"title": "Северные ворота", "text": gate_text})
	var hearing_text := _vardan_hearing_text(facts)
	if not hearing_text.is_empty():
		result.append({"title": "Слушание о Вардане", "text": hearing_text})
	if facts.get("grain_restitution_result") == "registered" and facts.get("grain_debt_verdict", "") in ["", "unheard"]:
		result.append({
			"title": "Зерно под печатью судей",
			"text": "Шесть мер с речного склада остались под печатью. Судьям предстоит сверить расписку мельника и просьбу старост о выдаче зерна."
		})
	return result

static func _north_gate_text(facts: Dictionary) -> String:
	var shelter := str(facts.get("north_shelter_result", ""))
	var followup := str(facts.get("north_gate_followup", ""))
	var text := ""
	match followup:
		"cargo_on_hold":
			text = "Мука ждёт под навесом. Караулу ещё нужно сверить накладную с книгой заставы."
		"families_waiting":
			match shelter:
				"outer_yard": text = "Семьи разместили в сторожевом дворе за воротами. Писарь всё ещё ждёт поручителей для допуска в город."
				"parish_homes": text = "Семьям дали кров в приходах. Для допуска в город им ещё нужны поручители."
				_: text = "Семьи ждут допуска в укрытии у ворот. Писарю ещё нужны поручители."
	if followup.is_empty():
		match str(facts.get("north_gate_relief", "")):
			"cargo": text = "Муку приняли. По последнему донесению семьи ещё ждут допуска в город."
			"families": text = "Семьи впустили. В летописи ещё нет результата досмотра муки."
			"missed": text = "Семьи остались у ворот. Возчики отвели муку под навес, пока караул ждал распоряжения."
	if shelter == "unassigned":
		text = (text + " Лада ещё ждёт распоряжения о жилье для семей.").strip_edges()
	return text

static func _vardan_hearing_text(facts: Dictionary) -> String:
	var verdict: Dictionary = facts.get("council_verdict", {})
	if verdict.is_empty():
		return ""
	match str(facts.get("vardan_stance", "")):
		"released_for_hearing":
			return "Вардан расписался, что явится по вызову. Владельцы складов ждут даты разбирательства."
		"in_custody":
			return "Вардан остаётся под стражей. Судьям ещё предстоит разобрать обстоятельства передачи печати."
	if verdict.get("choice") != "handle_vardan":
		return ""
	match str(facts.get("vardan_hearing", "")):
		"voluntary_testimony":
			return "Вардан согласился ответить судьям о передаче печати. Гарантии его людям остаются в силе."
		"summons_issued":
			return "Судьи выписали Вардану вызов. Получение вызова и явка пока не подтверждены."
		"witnesses_first":
			return "Марек ждёт от горожан копии ночных распоряжений. Судьи сверят их с показаниями до вызова Вардана."
	return ""
