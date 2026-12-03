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
			status = "Рута ждёт у храма. Она хочет поговорить о долге семьи."
		"choose":
			status = "Рута ждёт решения у храма."
			if record.get("work_offered", false) and _is_present(state, "zlata"):
				status = "Ярина назвала условия работы. Вернитесь к Руте у храма."
			elif _can_ask_yarina(state, record):
				stops.append("market")
				status += " На рынке можно спросить Ярину о работе."
		"pending":
			status = "Договорённость проверят в следующем периоде."
			stops.clear()
		"reply":
			status = "Рута зашла в храм. Выслушайте, что изменилось у неё дома."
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
		var proposal := "«Рута три года отмечала мешки у мельницы. Мне как раз нужен человек на приём железа. Плату запишу на её имя. Пусть сама скажет, хочет ли взяться»."
		if _work_cost(state) > 0:
			proposal += " Ярина проводит рукой по пустой стене. «Когда ваш караул забрал заказ, мы пустили приёмный стол на ящики. Дайте две единицы древесины, и будет где принимать товар»."
		return _case("Работа у Ярины", proposal, {"witness_ask_yarina": _option("Уточнить условия работы для Руты")})
	if person_id != "ruta":
		return {}
	match stage:
		"meet":
			return _case("Рута просит разговора", _opening_brief(state), {"witness_listen": _option("Выслушать Руту")})
		"choose":
			return _choice_case(state, record)
		"reply":
			return _case("Что изменилось у Руты", "Рута торопливо стягивает рукавицы. «Я ненадолго, у отца подвода у ворот. Хочу рассказать, что получилось».",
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
			response = "Рута разгладила расписку обеими руками. «Пять монет осталось с зимы. Отец уже хотел отдать телегу в счёт долга. Я попросила обождать. Без неё ему с утра идти пешком за работой»."
		"witness_ask_yarina":
			record["work_offered"] = true
			response = "Ярина назвала плату и велела передать Руте, что принимать железо начинают на рассвете. «Склад будет под её рукой. И расчёт буду вести прямо с ней»."
		"witness_mediate":
			choice = "mediation"
			response = "Лука взял копию расписки. Он добьётся, чтобы хозяин назвал порядок выплат при свидетелях. Рута попросила записать каждый взнос отдельно."
		"witness_pay":
			choice = "paid"
			state.state_treasury -= DEBT
			response = "Дворовый писец получил пять монет к уплате. Рута попросила расписку с датой. «Если потом кто-то спросит, за что были деньги, я сама её покажу»."
		"witness_work":
			choice = "work"
			var wood := _work_cost(state)
			if wood > 0:
				state.resources["wood"] = int(state.resources.get("wood", 0)) - wood
			response = "Рута завязала расписку в платок, чтобы взять с собой. «Я сама пойду к Ярине. Когда получу первую плату, спрошу хозяина, куда отдавать взносы»."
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
		var text := "Рута зашла в храм. Она хочет сама рассказать, чем закончилось дело с долгом."
		if choice == "missed":
			text = "Срок прошёл. Рута нашла заработок у родных в соседнем приходе и зашла в храм по дороге. Она просит выслушать, на чём пришлось сойтись с хозяином."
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
		return "Рута ждёт у колодца за храмом. «От мельничихи далеко ходить на работу. После разговора с вами отец велел туда пока не ходить. Вчера пришёл счёт на весь долг. Письмо принесли к храму, где меня обычно видят»."
	if state.facts.get("bridge_testimony") == "public":
		return "Рута ждёт у церковной двери. «Когда отец говорил при старшинах, хозяин снял меня со смен. Раньше брал за долг понемногу из платы. Теперь прислал требование на весь остаток и зовёт обратно, если я стану отрабатывать его без жалованья»."
	return "Рута держит расписку кончиками пальцев. «Слова отца остались у Марека. Хозяин об этом не спрашивал. Но хочет весь старый долг сразу, а до того удерживает моё жалованье. Я хочу понять, что делать с работой»."

static func _choice_case(state: WorldState, record: Dictionary) -> Dictionary:
	var brief := "Я могу платить из заработка, если хозяин примет по частям. Лука умеет удостоверить такой уговор. Или можно закрыть счёт из казны под расписку. После того, как отец дал показания, люди всё равно спросят, за что за нас заплатили."
	if state.facts.get("bridge_testimony") == "sealed":
		brief = "Лука может записать, сколько я буду платить из жалованья. Другой выход — казна закроет пять монет под расписку. Тогда отец попросит держать её отдельно от того, что записал Марек."
	var debt_cost := {"gold": DEBT}
	var luka_reason := "" if _is_present(state, "chaplain") else "Лука сейчас не может принять стороны."
	var options := {
		"witness_mediate": _binding(state, "Поручить Луке договориться о выплате по частям", luka_reason),
		"witness_pay": _binding(state, "Закрыть долг из казны · %s" % RESOURCE_PRICE.caption(debt_cost),
			RESOURCE_PRICE.shortfall(debt_cost, {"gold": state.state_treasury}))
	}
	if record.get("work_offered", false) and _is_present(state, "zlata"):
		brief += " Ярина готова взять меня на приём железа и платить мне в руки. Долг всё равно придётся отдавать прежнему хозяину."
		var title := "Помочь Руте перейти на работу к Ярине"
		var work_cost := {"wood": _work_cost(state)}
		if _work_cost(state) > 0:
			title += " · " + RESOURCE_PRICE.caption(work_cost)
		options["witness_work"] = _binding(state, title, RESOURCE_PRICE.shortfall(work_cost, state.resources))
	elif _can_ask_yarina(state, record):
		brief += " Ярина говорила, что ей нужны люди на складе. Вы могли бы спросить, взяла бы она меня?"
	return _case("Что делать с долгом Руты", "«%s»" % brief, options)

static func _return_reply(choice: String) -> String:
	match choice:
		"mediation":
			return "Рута показала подписанный лист Луки. «Хозяин поставил меня в смену и берёт по монете с каждой платы. Сегодня остаток отдал мне в руку. Я купила отцу новые вожжи. Он старые всё чинит»."
		"paid":
			return "Рута вынула расписку с перечёркнутым остатком долга. «Хозяин отдал её при двух людях. Отец велел оставить бумагу у меня. Сказал, если кто спросит про его показания, отвечать за них будет он сам»."
		"work":
			return "На Рутином рукаве осталась железная пыль. «Ярина сегодня отсчитала мне первую плату. Отец предложил отнести взнос за меня, а я сама сходила. Хозяин впервые написал в расписке моё имя»."
		"missed":
			return "«Счёт пока открыт. У родных я сортирую мешки и посылаю хозяину по монете, как получится. Отец всё хотел ехать за мной. Я ему сказала, пусть лучше бережёт телегу»."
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
