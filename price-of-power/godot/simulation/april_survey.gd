extends RefCounted

const CROSSING := preload("res://simulation/march_bridge.gd")
const FREIGHT := preload("res://simulation/april_freight.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "spring_bridge_estimate"
const FACT := "april_survey"
const TITLE := "Сколько стоит будущий мост"
const ESTIMATES := {"city": 9, "severin": 7}

static func terms(state: WorldState) -> Dictionary:
	var freight: Dictionary = state.facts.get(FREIGHT.FACT, {})
	var crossing: Dictionary = state.facts.get(CROSSING.FACT, {})
	if state.facts.has(FACT) or not freight.get("finished", false) or crossing.get("through") != "second_april_week":
		return {}
	var origin := _survey_origin(crossing)
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var options := {}
	if not origin.is_empty():
		options["publish_estimate"] = _option("Вывесить расчёт с именем того, кто оплатил обмер")
	if origin != "city":
		options["fund_independent_estimate"] = _option("Оплатить независимый обмер и показать его цену", {"gold": 2}, available)
	options.merge({
		"mark_high_bank": _option("Обозначить сухой подход к верхнему берегу", {"wood": 1}, available),
		"keep_april_ferry": _option("Оставить вопрос о мосте открытым до нового договора о переправе")
	})
	return {"title": TITLE, "context": _context(crossing, origin), "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var crossing: Dictionary = state.facts[CROSSING.FACT]
	var freight: Dictionary = state.facts[FREIGHT.FACT]
	var prior_origin := _survey_origin(crossing)
	var origin := prior_origin
	var paid: Dictionary = option["cost"]
	var published := false
	var bank_marked := false
	var outcome := ""
	match choice_id:
		"publish_estimate":
			published = true
			var publisher := "Обмер оплачен городом." if origin == "city" else "Обмер оплачен Северином. В цену входят работы людей с верхней пристани."
			outcome = "Марек вывесил у переправы лист с расчётом. На нём видно, во сколько мастер оценил будущую стройку. " + publisher + " Ремиг прочитал цену и спросил, кто из дворов возьмёт на себя подвоз брёвен."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 1, "Расчёт вывесили у переправы вместе с именем того, кто оплатил обмер.")
			if origin == "severin":
				_react(state, "rural", -1, "Дворы прочитали условие об их подводах и попросили позвать старост прежде, чем назначать работу.")
				outcome += " Староста придержал лист рукой. «Пока это его предложение. За дворы я такого не обещал»."
		"fund_independent_estimate":
			origin = "city"
			published = true
			outcome = "Город заплатил мастеру две монеты за обмер. К воскресенью он принёс свой расчёт по обоим берегам. Марек вывесил его и отдельно записал, кто оплатил работу. Следующие расходы обсудят при старостах."
			_react(state, "guilds", 1, "Город оплатил независимый обмер и показал новый расчёт обоим берегам.")
		"mark_high_bank":
			bank_marked = true
			outcome = "Плотники поставили метки от дороги к верхнему берегу. Старосты прошли вдоль них и записали, где понадобится доска, если туда перенесут посадку. До следующего договора лодки идут по прежнему спуску."
			_react(state, "rural", 1, "Город обозначил сухой подход к берегу и прошёл его со старостами.")
		"keep_april_ferry":
			outcome = "Марек унёс листы в канцелярию. Срок мартовского договора о лодках подходит к концу. Пока возчики и дворы договариваются о следующей очереди, деньги на будущий мост остаются в казне."
	state.state_treasury -= int(paid.get("gold", 0))
	if paid.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(paid["wood"])
	var priority_completed := 2 if crossing.get("merchant_priority", false) and freight.get("severin_first_freight", false) else 0
	state.facts[FACT] = {
		"choice": choice_id, "paid": paid.duplicate(), "march_survey_funded_by": prior_origin,
		"survey_available": not origin.is_empty(), "survey_funded_by": origin,
		"estimate_gold": int(ESTIMATES.get(origin, 0)), "public_estimate": published,
		"bank_marked": bank_marked, "ferry_term_completed": true,
		"priority_crossings_completed": priority_completed
	}
	if priority_completed > 0:
		outcome += " Оба обещанных грузовых рейса для Северина отмечены в книге писаря."
	return outcome

static func _survey_origin(crossing: Dictionary) -> String:
	if crossing.get("survey_due") != "second_april_week":
		return ""
	var origin := str(crossing.get("survey_funded_by", ""))
	return origin if ESTIMATES.has(origin) else ""

static func _context(crossing: Dictionary, origin: String) -> String:
	var text := "Срок мартовского договора о переправе заканчивается в воскресенье."
	if crossing.get("merchant_priority", false):
		text += " Во вторую среду ящики Северина снова повезли первым грузовым рейсом. Места для пассажиров сохранились."
	match origin:
		"city":
			text += " Городской мастер обошёл оба берега. Он принёс расчёт на девять монет с учётом подвоза брёвен."
		"severin":
			text += " Мастер Северина принёс расчёт на семь монет при условии, что подвоз брёвен возьмут на себя дворы. Марек сверил лист при местных возчиках."
		_:
			text += " К сухому спуску ходят пешие. Обмер для моста в марте отложили, поэтому пока цены нет."
	text += "\n\nРемиг просит назвать условия обоим берегам. «Если меня позовут подвозить брёвна, хочу знать, кто и за сколько нанимает». Плотники готовы пока отметить сухой подход к берегу."
	if origin != "city":
		text += " Городской мастер возьмётся за независимый расчёт за две монеты."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
