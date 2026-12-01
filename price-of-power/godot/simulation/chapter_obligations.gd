extends RefCounted

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var facts := state.facts
	var debt := int(facts.get("debt_to_family", 0))
	if debt > 0 and facts.get("family_debt_status") != "repaid":
		var text := "Семья Аделы ждёт возврата денег. По расписке осталось выплатить %d монет." % debt
		if facts.get("family_debt_status") == "extended":
			text += " Семья согласилась ждать до конца лета."
		result.append({"title": "Семейная расписка", "text": text})

	if facts.get("rural_repair") == "winter_credit":
		var delivered := int(facts.get("autumn_grain_delivery", -1))
		var share := StoryTimeline.RURAL_GRAIN_SHARE
		if delivered < 0:
			result.append({"title": "Осенняя выдача зерна", "text": "Деревни первые в осенней книге. У Лады ещё нет расписки о выдаче."})
		elif delivered < share:
			var text := "Писарь записал для деревень %d из обещанных %d мер. Лада ждёт, когда двор скажет, откуда взять остаток." % [delivered, share]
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
			"text": "Шесть мер с речного склада заперты. Мельник предъявил расписку о помоле, старосты просят выдать зерно деревням. Распоряжения судей пока нет."
		})
	return result

static func _north_gate_text(facts: Dictionary) -> String:
	var shelter := str(facts.get("north_shelter_result", ""))
	var followup := str(facts.get("north_gate_followup", ""))
	var text := ""
	match followup:
		"cargo_on_hold":
			text = "Телеги с мукой стоят под навесом. Писарь ждёт накладную, которую сможет сверить с книгой заставы."
		"families_waiting":
			match shelter:
				"outer_yard": text = "У семей есть кров в сторожевом дворе. Лада ищет людей, которые подтвердят их имена для допуска в город."
				"parish_homes": text = "Семьи приняли по приходам. Писарь ждёт поручителей, прежде чем записать, кого из них впустят в город."
				_: text = "Семьи всё ещё у ворот. Писарь ждёт тех, кто сможет подтвердить их имена."
	if followup.is_empty():
		match str(facts.get("north_gate_relief", "")):
			"cargo": text = "Мука в городе, но по последней записи семьи ещё ждут допуска."
			"families": text = "Семьи впустили. Писарь ещё не записал, пропустили ли обоз с мукой."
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
			return "У Дарена есть расписка Вардана о явке. Хозяева складов просят вывесить дату слушания."
		"in_custody":
			return "Вардан остаётся под стражей. Судьям ещё предстоит разобрать обстоятельства передачи печати."
	if verdict.get("choice") != "handle_vardan":
		return ""
	match str(facts.get("vardan_hearing", "")):
		"voluntary_testimony":
			return "Вардан обещал ответить о передаче печати. Прежде он просит огласить, какие гарантии получили его люди."
		"summons_issued":
			return "Судьи выписали Вардану вызов. Получение вызова и явка пока не подтверждены."
		"witnesses_first":
			return "Марек ждёт от горожан копии ночных распоряжений. Судьи сверят их с показаниями до вызова Вардана."
	return ""
