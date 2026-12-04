class_name OpeningFollowup
extends Resource

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const LOWLAND_RELIEF := preload("res://simulation/lowland_relief.gd")

enum Status { LOCKED, AVAILABLE, RESOLVED }

@export var status: Status = Status.LOCKED
@export var actor_id: String = ""
@export var title: String = ""
@export var spoken_text: String = ""
@export var response_ids: Array[String] = []
@export var chosen_response: String = ""
@export var closing_text: String = ""

func prepare(decision: OpeningDecision) -> void:
	if status != Status.LOCKED:
		return
	if decision.funding_source == "family":
		actor_id = "spouse"
		title = "Деньги из семейного сундука"
		spoken_text = _family_account_speech(decision, false)
		response_ids.assign(["apologize", "duty", "promise"])
	else:
		actor_id = "sister"
		if decision.grain_response == "defer":
			title = "Что сказать старостам после отсрочки"
			spoken_text = _after_delay_speech("", false)
			response_ids.assign(["verify_first", "reserve_fear", "admit_delay"])
		else:
			title = "Новое зерно и пропавший зимний обоз"
			spoken_text = _after_aid_speech(decision.grain_response)
			response_ids.assign(["investigate", "relief_first", "delegate"])
	status = Status.AVAILABLE

func _family_account_speech(decision: OpeningDecision, away: bool) -> String:
	var funeral_expense: String = {
		"modest": "семейное прощание с отцом",
		"solemn": "похороны с шествием через Арден",
		"grand": "похороны с гостями из областей"
	}.get(decision.funeral_plan, "похороны отца")
	var funeral_cost := int(OpeningDecision.FUNERAL_PLANS.get(decision.funeral_plan, {}).get("cost", 0))
	var grain_cost := int(OpeningDecision.GRAIN_RESPONSES.get(decision.grain_response, {}).get("gold", 0))
	var bill := "На %s ты взял %s из семейного сундука." % [funeral_expense, _coin_amount(funeral_cost)]
	match decision.grain_response:
		"full": bill += " Из того же сундука ушли ещё %s на возчиков и охрану для Долинной области." % _coin_amount(grain_cost)
		"purchase": bill += " Ещё %s из наших денег получили сарнские купцы за зерно для Долинной области." % _coin_amount(grain_cost)
	if away:
		return "Лада передаёт записку от Аделы, вашей жены. «%s Из этих же денег плачу учителю Всеволода. Мне нужно знать, оставлять расход за домом или записать долг казны. Ответ передай через Ладу»." % bill
	return "Адела, ваша жена, кладёт на стол две расписки. «%s А это счёт за уроки Всеволода. Мне нужно свести книгу. Оставить первый расход за нами или записать его за казной? Я бы хотела узнать об этом от тебя, пока не позвали казначея»." % bill

func _after_aid_speech(grain_response: String, received: String = "", elapsed: int = 0) -> String:
	var current := received
	if current.is_empty():
		match grain_response:
			"partial": current = "Сейчас ты отправляешь зерно ближайшим деревням. Гаврила пишет, где встретит обоз. Дальние деревни на этот раз ничего не получат."
			"full": current = "Подводы с охраной повезут зерно и в ближние, и в дальние деревни. Гаврила уже знает, где принять мешки."
			"purchase":
				current = "Сарнским купцам заплатили. Их обоз ждут примерно через двадцать дней."
				if elapsed == 1:
					current = "Сарнским купцам заплатили. От них ещё нет расписки о доставке. По уговору обоз ждут примерно через десять дней."
				elif elapsed > 1:
					current = "Сарнским купцам заплатили. Расписку от старост пока не принесли."
	return "Ваша сестра Лада раскрывает письмо старосты Гаврилы. «%s» Она вынимает второй лист. «А это про прошлую зиму. В зимней книге стоит „выдано“. Гаврила пишет, что тех мешков не видел. С чего начнём: с нового зерна или со старых бумаг?»" % current

func _after_delay_speech(received: String, late: bool) -> String:
	var current := "Старосты уехали без зерна. Гаврила оставил список дворов, где почти не осталось муки."
	if late:
		current = "С первого приёма старосты уехали без зерна. Гаврила опять написал. Спрашивает, нанимать ли подводы или ждать."
	if not received.is_empty():
		current = "С первого приёма старосты уехали без зерна. Потом пришёл новый отчёт: %s" % received
	return "Ваша сестра Лада кладёт перед вами письмо Гаврилы. «%s Про зимний обоз он спрашивает отдельно. В книге его отметили выданным. Гаврила говорит, что тот груз до деревни не дошёл. Что написать ему сейчас?»" % current

func contextual_spoken_text(state: WorldState) -> String:
	if status != Status.AVAILABLE:
		return spoken_text
	var decision := state.opening_decision
	if actor_id == "spouse" and "apologize" in response_ids and decision.required_gold() > 0:
		return _family_account_speech(decision, _family_away(state))
	if actor_id == "sister":
		var received := _received_relief(state)
		if "verify_first" in response_ids:
			return _after_delay_speech(received, _opening_period_passed(state))
		if "investigate" in response_ids and decision.grain_response in ["partial", "full", "purchase"]:
			var elapsed := state.calendar.cycle - decision.resolved_cycle
			return _after_aid_speech(decision.grain_response, received, elapsed)
	return spoken_text

func _received_relief(state: WorldState) -> String:
	var received: Array[String] = []
	if state.facts.get("opening_grain_dispatch") == "delivered":
		match state.opening_decision.grain_response:
			"partial": received.append("Ближние деревни подтвердили получение первой партии.")
			"full": received.append("Старосты ближних и дальних деревень подтвердили получение зерна из обоза под охраной.")
			"purchase": received.append("Сарнские купцы привезли зерно, и старосты расписались за него.")
	var extra_order: Dictionary = state.facts.get(LOWLAND_RELIEF.CASE_ID, {})
	if bool(extra_order.get("delivered", false)):
		received.append("Староста Гаврила отдельно подтвердил, что получил шесть мер для дальних деревень.")
	if state.facts.get("rural_repair") == "public_receipts":
		received.append("Гаврила вывесил ведомость о трёх мерах из княжеского амбара у мельницы.")
	return " ".join(received)

func response_title(response_id: String) -> String:
	return {
		"apologize": "Оставить расход за семьёй и признать, что стоило спросить Аделу",
		"duty": "Оставить расход за семьёй и отстоять своё решение",
		"promise": "Записать долг казны перед семьёй",
		"people": "Старостам нужно ответить сегодня",
		"order": "Я хочу увидеть саму расписку о пропавшем зерне",
		"family": "Сегодня я думал прежде всего об отце",
		"verify_first": "Написать, что начнём с проверки зимних накладных",
		"reserve_fear": "Не называть срок выдачи без подсчёта запасов",
		"admit_delay": "Извиниться перед старостами за ожидание",
		"investigate": "Обещать проверить, кто принял зимний груз",
		"relief_first": "Сначала обсудить новую выдачу со старостами",
		"delegate": "Попросить судебного писца сверить зимние записи"
	}.get(response_id, "")

func choose(state: WorldState, response_id: String) -> bool:
	if state.calendar.is_demo_complete() or not state.can_govern() or status != Status.AVAILABLE or response_id not in response_ids:
		return false
	chosen_response = response_id
	var actor: CharacterState = state.characters[actor_id]
	match response_id:
		"apologize":
			actor.remember(state.calendar.cycle, "private_conversation", "В разговоре о семейных деньгах вы согласились сперва советоваться с Аделой.", {"trust": 4, "resentment": -2})
			if _family_away(state):
				closing_text = "Лада забирает письмо: расход остаётся за домом. Вы признаёте, что следовало спросить Аделу, какие деньги у семьи уже обещаны."
			else:
				closing_text = "Адела вносит сумму. «Этот расход оставлю за нами. В следующий раз спроси до подписи. Я не обязательно скажу „нет“. Мне нужно знать, из чего платить за уроки»."
		"duty":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы дали Аделе понять, что можете брать семейные деньги без её согласия.", {"respect": 2, "trust": -3, "resentment": 2})
			if _family_away(state):
				closing_text = "Лада забирает ответ. Расход остаётся за вашим домом. Вы объясняете, что и в следующий раз оставляете решение за собой."
			else:
				closing_text = "Адела забирает книгу. «Я поняла. Тогда хотя бы скажи, сколько осталось. Не хочу в день урока узнавать, что платить нечем»."
		"promise":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали возместить семейные средства.", {"trust": 2})
			state.facts["debt_to_family"] = state.opening_decision.required_gold()
			var payment := _coin_amount(int(state.facts["debt_to_family"]))
			if _family_away(state):
				closing_text = "Вы подписываете расписку на %s. Лада берёт копию для Аделы. В семейной книге это заём казне. Деньги ещё не возвращены." % payment
			else:
				closing_text = "Адела вписывает %s в долг казны. «Учителю этой распиской не заплатишь. Но теперь хотя бы знаю, что эти деньги вернутся»." % payment
		"people":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы назвали защиту жителей первым долгом правителя.", {"trust": 3, "respect": 2})
			closing_text = "Лада надевает рукавицы. «Тогда я ещё успею догнать их у развилки. Дай мне записку, чтобы они не ждали опять у дверей»."
		"order":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы поставили порядок и проверку выше порыва.", {"respect": 2, "affection": -1})
			closing_text = "Лада придерживает дверь. «Она у одного старосты в суме. Позову его обратно, только не держи опять до вечера»."
		"family":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы признались, что думали прежде всего о семье и памяти отца.", {"affection": 3})
			closing_text = "Лада садится рядом. «Я тоже. Старостам я найду ночлег. Утром они всё равно спросят, что везти домой»."
		"verify_first":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы объяснили задержку опасением новой кражи зерна.", {"respect": 2})
			state.facts["grain_investigation_promised"] = true
			closing_text = "Лада ждёт, пока вы подпишете письмо. «Гавриле передам, что сперва берёмся за зимние бумаги. Про новый обоз пока ничего не пишу. %s»" % _grain_ledger_contact(state)
		"reserve_fear":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы сказали Ладе, что не назначите выдачу, пока не сверите остаток зерна.", {"trust": 1})
			closing_text = "Лада убирает чистый лист с датой. «Гавриле скажу, что пока не знаем, сколько можем выдать. Пусть не платит возчикам заранее»."
		"admit_delay":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы признали, что сомнения могли оставить людей без помощи.", {"trust": 3, "resentment": -1})
			if _opening_period_passed(state):
				closing_text = "Вы просите прощения за ожидание. Лада берёт письмо. «Передам с ближайшей подводой. Когда решишь про зерно, позови меня ещё раз»."
			else:
				closing_text = "Вы пишете старостам, что им не следовало уезжать без ответа. Лада складывает письмо. «Пошлю с гонцом. Подписывать дату за тебя не буду»."
		"investigate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали проверить, кто принял груз зимнего обоза.", {"trust": 3, "respect": 1})
			state.facts["grain_investigation_promised"] = true
			closing_text = "Лада оставляет зимнее письмо у вас. «Меня интересует, кто принимал мешки. Узнаешь имя, пришли за мной. %s»" % _grain_ledger_contact(state)
		"relief_first":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы поставили доставку помощи выше немедленного поиска виновных.", {"affection": 2})
			if not _received_relief(state).is_empty():
				closing_text = "Лада раскрывает расписки. «Вот что приняли старосты. Если нужна ещё выдача, по этим листам хоть видно, с кем говорить. Зимнее письмо я заберу»."
			else:
				closing_text = "«Тогда пока ждём расписок», — говорит Лада. Письмо о зимнем обозе она кладёт отдельно. «Как придут вести о новом зерне, сможем говорить о том, сколько ещё нужно»."
		"delegate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы предложили привлечь к проверке писца, который зимой не вёл выдачу.", {"respect": 3})
			state.facts["independent_grain_audit_promised"] = true
			closing_text = "Лада записывает, кого просить о сверке. «Судебный писец не ставил зимой отметок за выдачу. Пусть смотрит он. %s»" % _grain_ledger_contact(state)
	if response_id in ["verify_first", "investigate", "delegate"]:
		var check := register_winter_grain_check(state)
		if not check.is_empty():
			closing_text += "\n\n" + check
	status = Status.RESOLVED
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "opening_followup_resolved", "actor": actor_id, "response": response_id})
	state.add_fatigue(2)
	return true

func _opening_period_passed(state: WorldState) -> bool:
	return state.calendar.cycle > state.opening_decision.resolved_cycle

func register_winter_grain_check(state: WorldState) -> String:
	if not state.facts.get("bridge_receipt_found", false):
		return ""
	if state.facts.get("independent_grain_audit_promised", false):
		if state.facts.get("independent_grain_audit_conducted", false):
			return ""
		state.facts["independent_grain_audit_conducted"] = true
		(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Старосты получили копию сверки зимних накладных судебным писцом.")
		return "Судебный писец, который зимой не вёл выдачу, сверил даты в книге и накладной. Лада отправила копию сверки старостам. «Теперь им можно показать, где приняли груз. Кто увёз мешки от ворот, из этой бумаги не видно»."
	if state.facts.get("grain_investigation_promised", false):
		return "Лада берёт копию накладной для Гаврилы. «Покажу ему, что груз приняли у Восточных ворот»."
	return ""

func _grain_ledger_contact(state: WorldState) -> String:
	if state.grain_crisis.stage in [GrainCrisis.Stage.FINDINGS_READY, GrainCrisis.Stage.RESOLVED]:
		return "Из амбаров уже вернули доклад. Начни с него."
	if state.grain_crisis.stage == GrainCrisis.Stage.INVESTIGATING:
		return "У амбаров уже идёт проверка. Попроси сохранить копии с подписями."
	if state.facts.get("bridge_receipt_found", false):
		return "Накладная из кладовки уже у Марека. Начни с неё."
	if COURT_AUTHORITY.is_present(state, "granary_keeper"):
		return "Начни с Марты. Она помнит, у кого были ключи зимой."
	return "У амбаров дежурит писец. Попроси у него зимнюю книгу и список дежурных."

func family_debt_terms(state: WorldState) -> Dictionary:
	var amount := int(state.facts.get("debt_to_family", 0))
	if amount <= 0 or state.calendar.is_demo_complete():
		return {}
	var context := ""
	if _family_away(state):
		context = "Лада привезла расписку на %s. «Адела спрашивает, вернёт ли казна заём сейчас или ей подождать до осени. Адрес на конверте не пиши. Я знаю дорогу»." % _coin_amount(amount)
	else:
		context = "Адела положила расписку рядом со счётом за уроки Всеволода. «Казна брала у нас %s. Скажи, когда сможешь вернуть деньги. Мне надо знать, сколько оставить на следующий месяц»." % _coin_amount(amount)
	var options := {
		"repay": {"title": "Вернуть из государственной казны %s" % _coin_amount(amount), "enabled": state.can_govern() and state.state_treasury >= amount}
	}
	if state.state_treasury < amount:
		context += " Казна пока не покрывает всю сумму."
	if state.facts.get("family_debt_status") == "extended":
		context += " В расписке уже стоит новый срок. Адела согласилась ждать до осенних сборов."
	else:
		options["renegotiate"] = {"title": "Попросить отсрочку до осенних сборов и показать расходы казны", "enabled": state.can_govern()}
	return {"title": "Обещание вернуть семейные деньги", "amount": amount, "context": context, "options": options}

func settle_family_debt(state: WorldState, choice_id: String) -> String:
	var terms := family_debt_terms(state)
	var options: Dictionary = terms.get("options", {})
	if not options.has(choice_id) or not options[choice_id]["enabled"]:
		return ""
	var spouse := state.characters["spouse"] as CharacterState
	var cycle := state.calendar.cycle
	var amount := int(terms["amount"])
	var result := ""
	if choice_id == "repay":
		state.state_treasury -= amount
		state.family_treasury += amount
		state.facts["debt_to_family"] = 0
		state.facts["family_debt_status"] = "repaid"
		spouse.remember(cycle, "family_debt_repaid", "Казна вернула семейный заём в оговорённом размере.", {"trust": 5})
		if _family_away(state):
			result = "Лада вернулась с распиской Аделы. Внизу тонким почерком приписано: «Сумму сверила. За уроки заплатила. Поблагодари человека, который упаковал монеты без герба»."
		else:
			result = "Адела пересчитала монеты и поставила рядом с долгом дату. «Приняла всё. Позвать тебя, когда Всеволод закончит урок? Он хотел показать, как теперь пишет своё имя»."
	else:
		state.facts["family_debt_status"] = "extended"
		spouse.remember(cycle, "family_debt_extended", "Адела согласилась ждать до осенних сборов, получив право сверять расходы казны.", {"trust": -1, "respect": 2})
		if _family_away(state):
			result = "Лада передала подписанный лист. «Подожду до сбора податей. Книги ко мне не вези, пришли копии расходных строк. Если станешь брать из семейного снова, сперва напиши»."
		else:
			result = "Адела вписала новый срок. «До осенних сборов. Я сама попрошу у писца копию расходов в конце месяца. Если хочешь передвинуть срок снова, готовь ответ для всего дома»."
	state.add_fatigue(1)
	state.consequence_log.append({"cycle": cycle, "kind": "family_debt_settled", "choice": choice_id, "amount": amount})
	return result

func _family_away(state: WorldState) -> bool:
	return state.facts.get("family_security") in ["country_cloister", "breached"]

func _coin_amount(amount: int) -> String:
	var noun := "монет"
	if amount % 100 not in [11, 12, 13, 14]:
		if amount % 10 == 1:
			noun = "монету"
		elif amount % 10 in [2, 3, 4]:
			noun = "монеты"
	return "%d %s" % [amount, noun]

func to_data() -> Dictionary:
	return {"status": int(status), "actor_id": actor_id, "title": title, "spoken_text": spoken_text, "response_ids": response_ids.duplicate(), "chosen_response": chosen_response, "closing_text": closing_text}

func load_data(data: Dictionary) -> void:
	status = clampi(int(data.get("status", 0)), 0, Status.size() - 1) as Status
	actor_id = str(data.get("actor_id", ""))
	title = str(data.get("title", ""))
	spoken_text = str(data.get("spoken_text", ""))
	response_ids.assign(data.get("response_ids", []))
	chosen_response = str(data.get("chosen_response", ""))
	closing_text = str(data.get("closing_text", ""))
