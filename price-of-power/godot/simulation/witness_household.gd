extends RefCounted

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "witness_household"
const TRACKING_STOPS := {"temple": "ruta", "market": "zlata"}
const FIRST_PERIOD := 10
const LAST_PERIOD := 13
const DEBT := 5
const MONTHS: Array[String] = ["марта", "апреля", "мая", "июня", "июля", "августа"]
const MONTH_PARTS: Array[String] = ["начало", "середина", "конец"]

static func tracking(state: WorldState) -> Dictionary:
	if not _is_present(state, "ruta"):
		return {}
	var record: Dictionary = state.facts.get(CASE_ID, {})
	var stage := _stage(state, record)
	var status := ""
	var stops: Array[String] = ["temple"]
	var details := {}
	match stage:
		"meet":
			status = "Рута, дочь Самуила, ждёт у храма. Мельник требует вернуть старый долг."
		"choose":
			status = "Рута ждёт у храма. Решите, как помочь ей с долгом."
			if record.get("work_offered", false) and _is_present(state, "zlata"):
				status = "Ярина назвала условия работы. Вернитесь к Руте у храма."
			elif _can_ask_yarina(state, record):
				stops.append("market")
				status += " На рынке можно спросить Ярину о работе."
		"pending":
			var reply_date := _period_date(state, int(record.get("decision_cycle", state.calendar.cycle)) + 1)
			status = "Рута сообщит, что получилось. Следующая встреча у храма — %s." % reply_date
			details["reply_date"] = reply_date
			stops.clear()
		"reply":
			var recap := settlement_summary(state)
			status = "Рута вернулась в храм. " + recap
			details["recap"] = recap
		_:
			return {}
	if stage in ["meet", "choose"]:
		var deadline := _period_date(state, LAST_PERIOD)
		status += " Последний срок — %s." % deadline
		details["deadline"] = LAST_PERIOD
		details["deadline_date"] = deadline
	details.merge({"title": "Дело семьи Самуила", "status": status, "stops": stops, "stage": stage})
	return details

static func settlement_summary(state: WorldState) -> String:
	var record: Dictionary = state.facts.get(CASE_ID, {})
	if not _has_witness(state) or not record.get("heard", false) or not record.get("settled", false):
		return ""
	return {
		"mediation": "Лука договорился о взносах. Долг остаётся.",
		"paid": "Мельник принял пять монет. Долг семьи закрыт.",
		"work": "Рута работает у Ярины и внесла первую часть долга.",
		"missed": "Рута устроилась у родных. Долг ещё не погашен."
	}.get(record.get("choice", ""), "")

static func ruta_present(state: WorldState) -> bool:
	var record: Dictionary = state.facts.get(CASE_ID, {})
	return _stage(state, record) in ["meet", "choose", "reply"] and _is_present(state, "ruta")

static func next_contact(state: WorldState, person_id: String) -> Dictionary:
	var record: Dictionary = state.facts.get(CASE_ID, {})
	if _stage(state, record) != "choose" or not _is_present(state, "ruta"):
		return {}
	if person_id == "ruta" and _can_ask_yarina(state, record):
		return {"location_id": "market", "person_id": "zlata", "case_id": CASE_ID, "caption": "Спросить Ярину о работе →"}
	if person_id == "zlata" and record.get("work_offered", false):
		return {"location_id": "temple", "person_id": "ruta", "case_id": CASE_ID, "caption": "Вернуться к Руте →"}
	return {}

static func case_for(state: WorldState, person_id: String) -> Dictionary:
	if not _is_present(state, "ruta") or not _is_present(state, person_id):
		return {}
	var record: Dictionary = state.facts.get(CASE_ID, {})
	var stage := _stage(state, record)
	if person_id == "zlata" and stage == "choose" and _can_ask_yarina(state, record):
		var proposal := "«У мельника Рута умела сверять вес с расписками. Я сама покупаю там муку, её записи знаю. Возьму Руту на склад принимать железо. Плачу ей в руки. Спросите, согласна ли»."
		if _work_cost(state) > 0:
			proposal += "\n\n«Когда караул забрал заказ, отдала приёмный стол мастерам. Они на нём теперь собирают новые ящики. Чтобы открыть для Руты своё место, нужны ещё две единицы древесины»."
		return _case("Работа у Ярины", proposal, {"witness_ask_yarina": _option("Уточнить условия работы для Руты")})
	if person_id != "ruta":
		return {}
	match stage:
		"meet":
			return _case("Долг семьи Самуила", _opening_brief(state), {"witness_listen": _option("Выслушать Руту")})
		"choose":
			return _choice_case(state, record)
		"reply":
			var context: String = {
				"mediation": "Рута принесла свою копию договора. «Покажу, что мельник согласился записать про взносы».",
				"paid": "Рута достаёт расписку мельника. «Хочу, чтобы вы увидели, как он её написал. Моя копия тоже здесь».",
				"work": "На рукавах Руты железная пыль. «Я прямо со склада. Ярина уже дала первую плату».",
				"missed": "Рута приехала из соседнего прихода. «Зашла повидать отца. Вам тоже надо знать, как я теперь плачу»."
			}.get(record.get("choice", ""), "")
			return _case("Ответ Руты", context,
				{"witness_read_reply": _option("Узнать, как сложилось у Руты")})
	return {}

static func choose(state: WorldState, person_id: String, option_id: String) -> String:
	var current := case_for(state, person_id)
	var options: Dictionary = current.get("options", {})
	var option: Dictionary = options.get(option_id, {})
	if option.is_empty() or bool(option.get("disabled", false)):
		return ""
	var record: Dictionary = state.facts.get(CASE_ID, {})
	var choice := ""
	var response := ""
	match option_id:
		"witness_listen":
			record["heard"] = true
			response = "Рута разворачивает расписку. «С зимы осталось пять монет. Отец говорит, отдаст телегу, если я не заплачу. На другой телеге он денег не заработает. Мне бы договориться о взносах или найти работу»."
		"witness_ask_yarina":
			record["work_offered"] = true
			response = "Ярина провела пальцем по ведомости. «Первые возы приходят на рассвете. Пусть Рута сама скажет, сможет ли прийти. Первую смену я пройду с ней»."
		"witness_mediate":
			choice = "mediation"
			response = "Лука взял копию расписки. Он предложит мельнику принимать долг понемногу и отмечать каждый взнос. «Попросите, чтобы и у меня был такой лист», — сказала Рута."
		"witness_pay":
			choice = "paid"
			state.state_treasury -= DEBT
			response = "Из казны выделили пять монет для мельника. Писец записал старый долг отдельной строкой. Когда мельник примет деньги, Рута попросит у него расписку о расчёте."
		"witness_work":
			choice = "work"
			var wood := _work_cost(state)
			if wood > 0:
				state.resources["wood"] = int(state.resources.get("wood", 0)) - wood
				response = "Ярине отправили древесину для приёмного стола. "
			response += "«Сама схожу к Ярине, — сказала Рута. — Из первой платы отнесу мельнику взнос»."
		"witness_read_reply":
			record["read_reply"] = true
			response = _return_reply(state, str(record["choice"]))
	if not choice.is_empty():
		record["choice"] = choice
		record["decision_cycle"] = state.calendar.cycle
	state.facts[CASE_ID] = record
	return response

static func update(state: WorldState) -> Array[Dictionary]:
	var reports: Array[Dictionary] = []
	if not _has_witness(state):
		return reports
	var record: Dictionary = state.facts.get(CASE_ID, {})
	if record.get("settled", false):
		return reports
	var choice := str(record.get("choice", ""))
	var cycle := state.calendar.cycle
	if choice.is_empty():
		if cycle <= LAST_PERIOD or (cycle > LAST_PERIOD + 1 and not record.get("heard", false)):
			return reports
		choice = "missed"
		record["choice"] = choice
	if cycle <= int(record.get("decision_cycle", 0)):
		return reports
	record["settled"] = true
	record["settled_cycle"] = cycle
	state.facts[CASE_ID] = record
	var recap := settlement_summary(state)
	if not recap.is_empty():
		if _is_present(state, "ruta"):
			recap += " Её можно выслушать в храме."
		reports.append({"title": "Весть от Руты", "text": recap})
	return reports

static func _has_witness(state: WorldState) -> bool:
	var entry: Dictionary = state.story_timeline.resolved.get("east_gate_witness", {})
	var account := str(state.facts.get("bridge_testimony", ""))
	return (entry.get("choice") == "seal" and account == "sealed") \
		or (entry.get("choice") == "public" and account == "public")

static func _stage(state: WorldState, record: Dictionary) -> String:
	if state.calendar.is_demo_complete() or state.calendar.cycle < FIRST_PERIOD or not _has_witness(state):
		return ""
	if record.has("choice"):
		if not record.get("settled", false):
			return "pending"
		if record.get("heard", false) and not record.get("read_reply", false):
			return "reply"
		return ""
	if state.calendar.cycle > LAST_PERIOD:
		return ""
	return "choose" if record.get("heard", false) else "meet"

static func _opening_brief(state: WorldState) -> String:
	if state.facts.get("bridge_witness_refuge") == "safe_house":
		return "Рута встретила вас у храма. «Отец просил пока не ходить на мельницу. Мельник передал сюда счёт по зимней расписке. У него срок оплаты за жернова, он просит вернуть всё. А я без смен. Помогите с ним поговорить»."
	if state.facts.get("bridge_testimony") == "public":
		return "Рута встретила вас у храма. «После того разговора у ворот хозяин меня снял со смен. Сказал, пока на мельнице спорят про отца, он больше ставить меня не будет. С тех пор берусь за чужую работу. Теперь он вспомнил про зимний долг и требует всё разом»."
	return "Рута показывает счёт. «Подошёл срок по зимней расписке. Мельнику самому надо платить за жернова. Он удержал моё жалованье и просит вернуть остаток сразу. Помогите договориться, чтобы я могла отдавать понемногу»."

static func _choice_case(state: WorldState, record: Dictionary) -> Dictionary:
	var brief := "Могу отдавать понемногу, если Лука уговорит мельника. Если заплатите из казны, прошу закрыть именно зимнюю расписку. На площади ещё помнят, что отец говорил у ворот. Если спросят про деньги, я покажу даты."
	if state.facts.get("bridge_testimony") == "sealed":
		brief = "Лука может попросить мельника брать взносы. Если решите заплатить пять монет из казны, отец просил держать расписку о расчёте отдельно от записи в деле."
	var debt_cost := {"gold": DEBT}
	var luka_reason := "" if _is_present(state, "chaplain") else "Лука сейчас не может принять стороны."
	var options := {
		"witness_mediate": _binding(state, "Поручить Луке договориться о выплате по частям", luka_reason),
		"witness_pay": _binding(state, "Закрыть долг из казны · %s" % RESOURCE_PRICE.caption(debt_cost),
			RESOURCE_PRICE.shortfall(debt_cost, {"gold": state.state_treasury}))
	}
	if record.get("work_offered", false) and _is_present(state, "zlata"):
		brief += "\n\nЯ бы пошла работать к Ярине. Она заплатит за приём железа мне в руки, и я сама смогу отдавать долг мельнику."
		var title := "Помочь Руте перейти на работу к Ярине"
		var work_cost := {"wood": _work_cost(state)}
		if _work_cost(state) > 0:
			title += " · " + RESOURCE_PRICE.caption(work_cost)
		options["witness_work"] = _binding(state, title, RESOURCE_PRICE.shortfall(work_cost, state.resources))
	elif _can_ask_yarina(state, record):
		brief += "\n\nЯрина ищет человека на склад. Спросите, возьмёт ли она меня?"
	return _case("Что делать с долгом Руты", "«%s»" % brief, options)

static func _return_reply(state: WorldState, choice: String) -> String:
	match choice:
		"mediation":
			if state.facts.get("bridge_witness_refuge") == "safe_house":
				return "Рута показала копию договора. «Долг всё те же пять монет. Мельник согласился брать по одной. Лука примет первый взнос у храма. На мельницу я пока не пойду. Отец выдохнул, он боялся, что я туда вернусь ради денег»."
			var shifts := "Мельник вернул мне смены." if state.facts.get("bridge_testimony") == "public" else "Мельник снова выдаёт мне остаток жалованья."
			return "Рута показала договор, который составил Лука. «%s Берёт по монете за раз. Я потребовала, чтобы каждый взнос отмечал и в моей копии»." % shifts
		"paid":
			var result := "Рута показала перечёркнутый долг. «Мельник при писце подтвердил, что получил пять монет. Отец по зимней расписке теперь ничего не должен». Она сложила лист и убрала его за пазуху."
			if state.facts.get("bridge_testimony") == "public":
				result += " «Смену он мне всё равно не вернул. Теперь хоть смогу искать своё место»."
			return result
		"work":
			return "На рукаве Руты железная пыль. «Ярина дала мне первую плату. Сама отнесла взнос мельнику. Попросила записать под ним моё имя и сколько ещё осталось»."
		"missed":
			return "«Долг ещё есть. Я перебралась к родным в соседний приход. Там сортирую мешки и посылаю мельнику по монете, когда могу. Отец хотел отдать телегу, а я сказала, пусть бережёт её»."
	return ""

static func _period_date(state: WorldState, cycle: int) -> String:
	var date := CampaignCalendar.new()
	date.load_data(state.calendar.to_data())
	while date.cycle < cycle and not date.is_demo_complete():
		date.advance()
	if date.is_demo_complete():
		return "осень"
	return "%s %s" % [MONTH_PARTS[date.period], MONTHS[date.month_index]]

static func _can_ask_yarina(state: WorldState, record: Dictionary) -> bool:
	return not bool(record.get("work_offered", false)) and _is_present(state, "zlata")

static func _work_cost(state: WorldState) -> int:
	return 2 if state.story_timeline.resolved.get("smiths_dispute", {}).get("choice") == "seize" else 0

static func _is_present(state: WorldState, person_id: String) -> bool:
	return state.characters.has(person_id) and COURT_AUTHORITY.is_present(state, person_id)

static func _case(title: String, brief: String, options: Dictionary) -> Dictionary:
	return {"id": CASE_ID, "title": title, "brief": brief, "options": options}

static func _option(title: String, reason: String = "") -> Dictionary:
	return {"title": title, "disabled": not reason.is_empty(), "reason": reason}

static func _binding(state: WorldState, title: String, reason: String) -> Dictionary:
	return _option(title, reason if state.can_govern() else "Князю нужно восстановиться.")
