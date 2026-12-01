class_name OpeningFollowup
extends Resource

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")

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
		title = "Расписка в семейной книге"
		var expense := "похороны"
		if decision.grain_response == "purchase":
			expense = "похороны и покупку зерна у купцов"
		elif decision.grain_response == "full":
			expense = "похороны, подводы и охрану обоза"
		spoken_text = "Адела пододвигает к вам семейную книгу. «Я записала %s за %s. Утром учитель Всеволода спросил, приходить ли завтра, и я сказала, что всё как прежде. Если я теперь обещаю что-то из нашего сундука, мне сперва заходить к Мареку или к тебе?»" % [_coin_amount(decision.required_gold()), expense]
		response_ids.assign(["apologize", "duty", "promise"])
	else:
		actor_id = "sister"
		if decision.grain_response == "defer":
			title = "Лада у западных ворот"
			spoken_text = "Лада догоняет вас с рукавицами в руках. «Старосты уехали без зерна. Гаврила передал мне список дворов и спросил, чьё слово передать дома, когда люди спросят про хлеб. Моё или твоё?»"
			response_ids.assign(["verify_first", "reserve_fear", "admit_delay"])
		else:
			title = "Две записи о выдаче зерна"
			spoken_text = _after_aid_speech(decision.grain_response)
			response_ids.assign(["investigate", "relief_first", "delegate"])
	status = Status.AVAILABLE

func _after_aid_speech(grain_response: String) -> String:
	var opening := ""
	match grain_response:
		"partial": opening = "Хорошо, что отправляешь зерно. Гаврила подогнал к амбару две телеги. А дальний староста всё стоял и ждал, что назовут и его деревню. Я сама пошла ему объяснять."
		"full": opening = "Гаврила услышал, что обоз дойдёт и до дальних дворов. Ушёл за людьми на разгрузку. Уже с лестницы крикнул, чтобы я сказала тебе спасибо."
		"purchase": opening = "Сарнцам заплатили. Гаврила ушёл с грамотой. Переспросил у меня, где встретить возчиков, чтобы обоз опять не свернул по дороге."
	return "Лада ждёт, пока уйдёт Марек. «%s В зимней книге уже стоит „выдано“. Я спросила, кто тогда расписался за полученное, и в комнате стало тихо. Пока все здесь, давай узнаем, чья подпись там стоит»." % opening

func contextual_spoken_text(state: WorldState) -> String:
	if status != Status.AVAILABLE:
		return spoken_text
	if actor_id == "spouse" and _family_away(state):
		return "Лада доставила записку от Аделы. «Я захватила семейную книгу, когда мы уезжали. Та расписка всё ещё между страницами. Деньги из неё шли и на дом, поэтому я хочу знать, как мы решим этот вопрос. Ответ передай Ладе»."
	if actor_id == "spouse" and state.calendar.cycle == 1 and state.facts.get("prologue_met_spouse", false):
		return spoken_text.replace("Адела пододвигает к вам семейную книгу.", "Милица поставила у кувшина две чашки, свою и дедову. Адела дожидается, пока дочь выйдет, и раскрывает книгу расходов.")
	if actor_id == "sister" and state.facts.get("opening_grain_dispatch") == "delivered":
		return "Лада принесла свежие расписки. «За нынешнюю выдачу расписались сами старосты. В старой книге тоже стоит „выдано“, а тот обоз никто из них не видел. Есть кому сравнить эти записи?»"
	if actor_id == "sister" and state.facts.get("rural_repair") == "public_receipts":
		return "Лада принесла копию расписки, которую недавно выставили для проверки. «Теперь дома знают, сколько получили. Я хочу, чтобы по зимней выдаче у них был такой же ответ. Кто поднимет старую книгу?»"
	if actor_id == "sister" and "verify_first" in response_ids and _opening_month_passed(state):
		return "Лада развернула старую расписку. «Старосты тогда уехали без зерна. Сейчас они спрашивают, кто держит у себя их жалобу. Я могу сказать им, на чьём столе она лежит?»"
	return spoken_text

func response_title(response_id: String) -> String:
	return {
		"apologize": "Я должен был сначала прийти к тебе",
		"duty": "Если казна не платит, я вправе платить из дома",
		"promise": "Запиши расход как долг. Я верну деньги из казны",
		"people": "Старостам нужно ответить сегодня",
		"order": "Я хочу увидеть саму расписку о пропавшем зерне",
		"family": "Сегодня я думал прежде всего об отце",
		"verify_first": "Найду того, кто принимал зимние обозы",
		"reserve_fear": "Пока я не сверю запас, не назову старостам срок",
		"admit_delay": "Я зря оставил их ждать без ответа",
		"investigate": "Попрошу найти зимние расписки",
		"relief_first": "Для начала убедимся, сколько зерна дошло",
		"delegate": "Пусть книги посмотрит кто-то не из казны"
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
				closing_text = "В ответе всего две строки. «Спасибо. В следующий раз напиши до того, как поставить печать. Лада знает, как передать письмо»."
			else:
				closing_text = "Адела закрывает книгу, но палец оставляет между страницами. «Хорошо. В следующий раз зайди ко мне, пока у Марека в руках ещё черновик»."
		"duty":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы дали Аделе понять, что можете брать семейные деньги без её согласия.", {"respect": 2, "trust": -3, "resentment": 2})
			if _family_away(state):
				closing_text = "Лада приносит ответ уже с печатью. «Для следующего расхода пришли писца с бумагой. Чтобы я хотя бы не гадала, какую часть денег ты ещё считаешь домашней»."
			else:
				closing_text = "«Тогда пусть казначей приносит мне приказы сам». Адела встаёт и забирает книгу. Разговор о том, чего теперь не хватит дому, она продолжает уже с Ладой."
		"promise":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали возместить семейные средства.", {"trust": 2})
			state.facts["debt_to_family"] = state.opening_decision.required_gold()
			var payment := _coin_amount(int(state.facts["debt_to_family"]))
			if _family_away(state):
				closing_text = "Лада привозит копию расписки. Адела приписала снизу: «Нужно вернуть %s. Когда казна сможет, пришли деньги через Ладу. О новом расходе сначала напиши мне»." % payment
			else:
				closing_text = "Адела проводит новую черту в книге. «Верни %s, когда в казне хватит. Вот сюда запишу возврат. В следующий раз сначала поговорим, потом позовём казначея»." % payment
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
			closing_text = "«%s Я возьму у старост имена людей, которые зимой ждали обоз»." % _grain_ledger_contact(state)
		"reserve_fear":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы признались, что боитесь оставить княжество без резерва.", {"trust": 1})
			closing_text = "«Тогда скажи им именно это. Дома у них спрашивают, стала ли казна ждать чужой помощи. Я не хочу, чтобы срок им придумали по дороге»."
		"admit_delay":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы признали, что сомнения могли оставить людей без помощи.", {"trust": 3, "resentment": -1})
			if _opening_month_passed(state):
				closing_text = "«Тогда напиши им об этом сам». Лада переворачивает расписку. «Вот названия деревень. Марек знает, когда оттуда будет следующая подвода»."
			else:
				closing_text = "«Можешь написать. Я знаю, у кого они остановятся на ночь». Лада ставит перед вами чернильницу."
		"investigate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали расследовать недостачу после отправки помощи.", {"trust": 3, "respect": 1})
			state.facts["grain_investigation_promised"] = true
			var receipts := "Я принесу от старост свежие расписки."
			if state.facts.get("opening_grain_dispatch") == "delivered" or state.facts.get("rural_repair") == "public_receipts":
				receipts = "Свежие расписки оставлю тебе."
			closing_text = "«%s %s Тогда сведём две выдачи и увидим, кто был у весов зимой»." % [receipts, _grain_ledger_contact(state)]
		"relief_first":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы поставили доставку помощи выше немедленного поиска виновных.", {"affection": 2})
			if state.facts.get("opening_grain_dispatch") == "delivered":
				closing_text = "Лада оставляет вам сегодняшние расписки. «Я спрошу, сколько осталось после первой выдачи. По весу на воротах этого не видно»."
			else:
				closing_text = "«Я встречу возчиков у развилки». Лада забирает пустой лист. «Попрошу каждого старосту расписаться за то, что он действительно увёз»."
		"delegate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы решили провести независимую проверку зерновых книг.", {"respect": 3})
			state.facts["independent_grain_audit_promised"] = true
			closing_text = "«Дай посмотреть тому, кто зимой за выдачу не отвечал. Если тот же писец и записал, и проверил, староста домой с этой бумагой не поедет. %s»" % _grain_ledger_contact(state)
	status = Status.RESOLVED
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "opening_followup_resolved", "actor": actor_id, "response": response_id})
	state.add_fatigue(2)
	return true

func _opening_month_passed(state: WorldState) -> bool:
	return state.calendar.cycle > state.opening_decision.resolved_cycle

func _grain_ledger_contact(state: WorldState) -> String:
	if state.grain_crisis.stage in [GrainCrisis.Stage.FINDINGS_READY, GrainCrisis.Stage.RESOLVED]:
		return "Из амбаров уже вернули доклад. Начни с него."
	if state.grain_crisis.stage == GrainCrisis.Stage.INVESTIGATING:
		return "Человек у амбаров уже работает. Попроси его сохранить подписи, а не только итог."
	if COURT_AUTHORITY.is_present(state, "granary_keeper"):
		return "Начни с Марты. Она помнит, у кого были ключи зимой."
	return "У амбаров дежурит писец. Попроси у него зимнюю книгу и список дежурных."

func family_debt_terms(state: WorldState) -> Dictionary:
	var amount := int(state.facts.get("debt_to_family", 0))
	if amount <= 0 or state.calendar.is_demo_complete():
		return {}
	var context := ""
	if _family_away(state):
		context = "Лада вернулась из поездки с копией расписки. «Адела просила передать: расходы по дому идут и там. Скажи, ждать ли денег. Если будешь писать, не ставь адрес на конверте»."
	else:
		context = "Адела положила рядом с семейной книгой счёт за уроки. «Я могу заплатить учителю из того, что осталось. Но прежде чем свести месяц, скажи, когда мне записывать возврат»."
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
