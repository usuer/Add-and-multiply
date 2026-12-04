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
			spoken_text = "Лада кладёт на стол список дворов. «Старосты уехали без зерна. Один из них, Гаврила, оставил мне имена семей, у которых почти кончилась мука. В деревне у него первым делом спросят, когда ждать телеги. Мы срока не назвали. Что мне ему передать?»"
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
	var bill := "Из семейного сундука ты взял %s на %s." % [_coin_amount(funeral_cost), funeral_expense]
	match decision.grain_response:
		"full": bill += " Из того же сундука ушли ещё %s на возчиков и охрану для Долинной области." % _coin_amount(grain_cost)
		"purchase": bill += " Ещё %s из наших денег получили сарнские купцы за зерно для Долинной области." % _coin_amount(grain_cost)
	var lead := "Адела раскрывает семейную книгу."
	var reply := "Считать эти деньги расходом семьи или записать, что казна нам должна? И прошу, в следующий раз поговори со мной до того, как подпишешь приказ."
	if away:
		lead = "Лада передаёт записку от Аделы."
		reply = "Напиши, считать это расходом семьи или казна вернёт деньги. И как будем решать такое впредь? Ответ передай через Ладу."
	return "%s «%s Из этих же денег я плачу учителю нашего сына. %s»" % [lead, bill, reply]

func _after_aid_speech(grain_response: String) -> String:
	var opening := ""
	match grain_response:
		"partial": opening = "Ты отправляешь зерно ближайшим деревням. Староста Гаврила готовит место для разгрузки. Дальним деревням в этом обозе ничего нет."
		"full": opening = "Ты велел отправить под охраной зерно и в ближние, и в дальние деревни. Староста Гаврила уже зовёт людей на разгрузку."
		"purchase": opening = "Ты заплатил сарнским купцам за зерно. Староста Гаврила взял копию грамоты. По договору телегам дали два периода с дня оплаты."
	return "Лада заглядывает в комнату. «%s Я за новой выдачей прослежу. В зимней книге тоже стоит „выдано“, а старосты того зерна так и не получили. С чего нам начать?»" % opening

func contextual_spoken_text(state: WorldState) -> String:
	if status != Status.AVAILABLE:
		return spoken_text
	if actor_id == "spouse" and "apologize" in response_ids:
		return _family_account_speech(state.opening_decision, _family_away(state))
	if actor_id == "sister" and ("verify_first" in response_ids or "investigate" in response_ids):
		var received := _received_relief(state)
		if not received.is_empty():
			if "verify_first" in response_ids:
				return "Лада кладёт перед вами расписки. «%s В день первого приёма старосты уехали с пустыми телегами. Староста Гаврила всё ещё ждёт ответа, что случилось с зимним обозом и будет ли следующая выдача. Что мне ему передать?»" % received
			return "Лада кладёт перед вами расписки. «%s В зимней книге тоже стоит „выдано“. Со старой поставкой ещё разбираемся. Что важнее выяснить сейчас?»" % received
		if "verify_first" in response_ids and _opening_period_passed(state):
			return "Лада приносит письмо от старосты Гаврилы. «Старосты тогда уехали без зерна. Гаврила спрашивает, когда звать людей за мукой и что стало известно о зимнем обозе. Что ему ответить?»"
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
		"apologize": "Семья берёт расход на себя. Впредь решать вместе",
		"duty": "Семья берёт расход на себя. Впредь решать самому",
		"promise": "Записать долг казны перед семьёй",
		"people": "Старостам нужно ответить сегодня",
		"order": "Я хочу увидеть саму расписку о пропавшем зерне",
		"family": "Сегодня я думал прежде всего об отце",
		"verify_first": "Написать, что сперва сверим бумаги зимнего обоза",
		"reserve_fear": "Объяснить, что срок выдачи зависит от остатков в амбаре",
		"admit_delay": "Извиниться перед старостами за ожидание",
		"investigate": "Сначала выяснить, кто принял зимний груз",
		"relief_first": "Сначала выяснить, каким дворам досталось новое зерно",
		"delegate": "Предложить писца со стороны для проверки зимних записей"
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
				closing_text = "Вы пишете Аделе, что за этот расход казна семье ничего не должна. Впредь вы будете обсуждать с ней такие траты заранее. Лада забирает письмо."
			else:
				closing_text = "Адела закрывает книгу. «Хорошо. Оставлю этот расход за нами. Если снова понадобятся деньги из дома, зайди ко мне до того, как поставишь печать. Я тоже должна знать, кому уже обещала заплатить»."
		"duty":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы дали Аделе понять, что можете брать семейные деньги без её согласия.", {"respect": 2, "trust": -3, "resentment": 2})
			if _family_away(state):
				closing_text = "Лада забирает ваш ответ Аделе. Расход остаётся за домом, а решения о будущих тратах вы оставляете за собой."
			else:
				closing_text = "Адела притягивает книгу к себе. «Решай. Только пусть казначей сразу даёт мне копию, когда берёшь из нашего сундука. Я не хочу узнавать, что денег нет, от человека, которому обещала плату»."
		"promise":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали возместить семейные средства.", {"trust": 2})
			state.facts["debt_to_family"] = state.opening_decision.required_gold()
			var payment := _coin_amount(int(state.facts["debt_to_family"]))
			if _family_away(state):
				closing_text = "Вы подписываете расписку, что казна вернёт семье %s. Лада берёт копию для Аделы. Деньги можно вернуть отдельным платежом." % payment
			else:
				closing_text = "Адела вписывает долг в книгу. «Хорошо, запишу, что казна должна вернуть %s. Когда соберёшь деньги, принесёшь, и я зачеркну строку»." % payment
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
			closing_text = "Лада берёт записку для Гаврилы. «Срок выдачи пока не называю. %s»" % _grain_ledger_contact(state)
		"reserve_fear":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы сказали Ладе, что не назначите выдачу, пока не сверите остаток зерна.", {"trust": 1})
			closing_text = "Лада записывает ваш ответ. «Скажу Гавриле, что ждём пересчёта запасов. Он хотя бы зря людей с телегами не соберёт»."
		"admit_delay":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы признали, что сомнения могли оставить людей без помощи.", {"trust": 3, "resentment": -1})
			if _opening_period_passed(state):
				closing_text = "Вы пишете старостам, что тогда оставили их ждать ответа. Лада берёт письмо. «Передам с ближайшей подводой. Доброе слово им пригодится, но дату выдачи потом всё равно спросят»."
			else:
				closing_text = "Вы извиняетесь в письме за то, что отпустили старост без ясного ответа. Лада берёт письмо. «Пошлю с гонцом. За пару слов муки им не дадут, но пусть хотя бы услышат их от тебя»."
		"investigate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали расследовать недостачу после отправки помощи.", {"trust": 3, "respect": 1})
			state.facts["grain_investigation_promised"] = true
			closing_text = "«Давай разберём, чьё имя стояло в зимних бумагах у каждой передачи груза. %s»" % _grain_ledger_contact(state)
		"relief_first":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы поставили доставку помощи выше немедленного поиска виновных.", {"affection": 2})
			if not _received_relief(state).is_empty():
				closing_text = "Лада оставляет расписки. «Вижу, сколько старосты приняли. Попрошу Гаврилу отдельно выписать дворы, которым досталось зерно»."
			else:
				closing_text = "«Попрошу Гаврилу встретить телеги, — говорит Лада. — Пусть каждый староста распишется за свой груз и запишет, каким дворам выдал зерно»."
		"delegate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы предложили привлечь к проверке писца, который зимой не вёл выдачу.", {"respect": 3})
			state.facts["independent_grain_audit_promised"] = true
			closing_text = "Лада записывает просьбу. «Пусть копии посмотрит кто-нибудь, кто зимой за выдачу не отвечал. %s»" % _grain_ledger_contact(state)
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
