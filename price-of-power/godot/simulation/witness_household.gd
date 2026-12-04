extends RefCounted

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "witness_household"
const TRACKING_STOPS := {"temple": "ruta", "market": "zlata"}
const FIRST_PERIOD := 10
const LAST_PERIOD := 13
const DEBT := 5

static func tracking(state: WorldState) -> Dictionary:
	if not _is_present(state, "ruta"):
		return {}
	var record: Dictionary = state.facts.get(CASE_ID, {})
	var stage := _stage(state, record)
	var status := ""
	var stops: Array[String] = ["temple"]
	match stage:
		"meet":
			status = "Рута, дочь возчика Самуила, ждёт у храма. Ей нужна помощь с долгом."
		"choose":
			status = "Рута ждёт у храма. Решите, как помочь ей с долгом."
			if record.get("work_offered", false) and _is_present(state, "zlata"):
				status = "Ярина назвала условия работы. Вернитесь к Руте у храма."
			elif _can_ask_yarina(state, record):
				stops.append("market")
				status += " На рынке можно спросить Ярину о работе."
		"pending":
			status = "Рута вернётся в следующем периоде и расскажет, что получилось."
			stops.clear()
		"reply":
			status = "Рута вернулась в храм с ответом о долге."
		_:
			return {}
	if stage in ["meet", "choose"] and state.calendar.cycle == LAST_PERIOD:
		status = "Срок долга истекает в этом периоде. " + status
	return {"title": "Дело семьи Самуила", "status": status, "stops": stops, "stage": stage}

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
		var proposal := "«Возьму Руту на склад, — говорит Ярина. — Она у мельника вела счёт мешкам, у меня так же будет принимать железо. Платить буду ей в руки. Спросите, согласна ли»."
		if _work_cost(state) > 0:
			proposal += "\n\n«Когда караул забрал заказ, мы разобрали приёмный стол на ящики. Нужно две единицы древесины на новый стол»."
		return _case("Работа у Ярины", proposal, {"witness_ask_yarina": _option("Уточнить условия работы для Руты")})
	if person_id != "ruta":
		return {}
	match stage:
		"meet":
			return _case("Долг семьи Самуила", _opening_brief(state), {"witness_listen": _option("Выслушать Руту")})
		"choose":
			return _choice_case(state, record)
		"reply":
			return _case("Ответ Руты", "«Отец ждёт у ворот, я ненадолго. Хотела сказать, о чём мы договорились с хозяином мельницы».",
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
			response = "Рута показывает расписку. «С зимы осталось пять монет. Отец готов отдать телегу, а без неё ему не на чем возить грузы. Может, ещё можно уговорить хозяина брать понемногу?»"
		"witness_ask_yarina":
			record["work_offered"] = true
			response = "Ярина назвала плату. «Скажи Руте, что первый воз приходит на рассвете. Если согласна, я буду ждать её у склада»."
		"witness_mediate":
			choice = "mediation"
			response = "Лука взял копию расписки и позвал мельника договориться о взносах. «Надо писать, сколько он взял и сколько ещё должны», — попросила Рута."
		"witness_pay":
			choice = "paid"
			state.state_treasury -= DEBT
			response = "Писец взял из казны пять монет для мельника. Рута попросила выдать ей расписку с датой. «Мало ли кто потом спросит, за что заплатили»."
		"witness_work":
			choice = "work"
			var wood := _work_cost(state)
			if wood > 0:
				state.resources["wood"] = int(state.resources.get("wood", 0)) - wood
			response = "Рута согласилась на работу. «Сама схожу к Ярине. Когда получу первую плату, отнесу мельнику первый взнос»."
		"witness_read_reply":
			record["read_reply"] = true
			response = _return_reply(str(record["choice"]))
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
	if record.get("heard", false):
		var text := "Рута ждёт в храме. Она пришла рассказать, чем кончилось дело с долгом."
		if choice == "missed":
			text = "Срок прошёл. Рута нашла работу у родных в соседнем приходе. Она зашла в храм и хочет рассказать, как теперь отдаёт долг."
		reports.append({"title": "Весть от Руты", "text": text})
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
		return "У храма вас ждёт Рута, дочь возчика Самуила. «Пока мы у мельничихи, отец просит не возвращаться на работу. Вчера мой хозяин прислал счёт на весь долг. Как я заплачу, если не получаю жалованья? Помогите договориться с ним»."
	if state.facts.get("bridge_testimony") == "public":
		return "Вас встречает Рута, дочь возчика Самуила. «После показаний отца мельник снял меня со смен. Мы должны ему с зимы. Раньше он вычитал долг понемногу из жалованья, а теперь требует всё сразу. Я хочу найти способ заплатить и не остаться без работы»."
	return "Рута, дочь возчика Самуила, показывает вам счёт. «Хозяин мельницы требует весь старый долг сразу и удерживает моё жалованье. Про показания отца он ничего не сказал. Помогите мне договориться о работе и выплатах»."

static func _choice_case(state: WorldState, record: Dictionary) -> Dictionary:
	var brief := "Я могу отдавать долг по частям, если Лука уговорит мельника. Или вы можете оплатить счёт из казны. Только после показаний отца старшины наверняка спросят, за что нам дали деньги."
	if state.facts.get("bridge_testimony") == "sealed":
		brief = "Попросите Луку договориться с мельником о выплате по частям. Или оплатите пять монет из казны. Отец просит держать расписку об оплате отдельно от его показаний."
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

static func _return_reply(choice: String) -> String:
	match choice:
		"mediation":
			return "Рута показала договор, который составил Лука. «Мельник вернул меня в смену. Берёт по монете из жалованья, остальное отдаёт мне. Сегодня купила отцу новые вожжи. Старые уже в трёх местах сшиты»."
		"paid":
			return "Рута показала расписку с перечёркнутым долгом. «Мельник при двух свидетелях подтвердил, что всё получил. Отец сказал мне хранить расписку, а если кто спросит про показания, он сам ответит»."
		"work":
			return "На рукаве Руты железная пыль. «Ярина дала мне первую плату. Я сама отнесла взнос мельнику. Раньше он писал в расписке имя отца, а теперь написал моё»."
		"missed":
			return "«Долг ещё есть. У родных я сортирую мешки и посылаю мельнику по монете, когда могу. Отец всё хотел забрать меня домой, а я сказала, пусть лучше бережёт телегу»."
	return ""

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
