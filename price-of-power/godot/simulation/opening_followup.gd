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
		spoken_text = "Адела пододвигает к вам семейную книгу. «Из наших денег ты взял %s на %s. Из этого же сундука я плачу учителю Всеволода. Скажи, считать это расходом семьи или займом для казны? И можем мы впредь говорить об этом до того, как ты поставишь печать?»" % [_coin_amount(decision.required_gold()), expense]
		response_ids.assign(["apologize", "duty", "promise"])
	else:
		actor_id = "sister"
		if decision.grain_response == "defer":
			title = "Что сказать старостам после отсрочки"
			spoken_text = "Лада догоняет вас у западных ворот. «Старосты уехали без зерна. Гаврила оставил мне список дворов, где мука почти кончилась. Мне нужно ответить ему. Объясним, почему выдачу отложили, или скажем, что сначала проверим, куда делся зимний обоз?»"
			response_ids.assign(["verify_first", "reserve_fear", "admit_delay"])
		else:
			title = "Кто проверит пропавший зимний обоз"
			spoken_text = _after_aid_speech(decision.grain_response)
			response_ids.assign(["investigate", "relief_first", "delegate"])
	status = Status.AVAILABLE

func _after_aid_speech(grain_response: String) -> String:
	var opening := ""
	match grain_response:
		"partial": opening = "Хорошо, что отправляешь зерно ближайшим деревням. Гаврила уже подогнал две телеги. Тем, кто живёт дальше, я пока ничего не обещала."
		"full": opening = "Гаврила ушёл за людьми на разгрузку. На этот раз обоз пойдёт и к дальним деревням."
		"purchase": opening = "Сарнским купцам заплатили. Гаврила забрал грамоту и спросил, где встречать их телеги."
	return "Лада задерживается после приёма. «%s В зимней книге тоже стоит „выдано“, а старосты того зерна так и не получили. Что проверим сперва: дошла ли новая помощь или кто принял старый обоз?»" % opening

func contextual_spoken_text(state: WorldState) -> String:
	if status != Status.AVAILABLE:
		return spoken_text
	if actor_id == "spouse" and _family_away(state):
		return "Лада привезла записку от Аделы. «Я взяла с собой семейную книгу. В ней осталась расписка за деньги, которые ты потратил из нашего сундука. Напиши, вернёт ли их казна и как нам впредь решать такие расходы. Ответ передай через Ладу»."
	if actor_id == "spouse" and state.calendar.cycle == 1 and state.facts.get("prologue_met_spouse", false):
		return spoken_text.replace("Адела пододвигает к вам семейную книгу.", "Адела ждёт, пока Милица выйдет, и раскрывает семейную книгу.")
	if actor_id == "sister" and state.facts.get("opening_grain_dispatch") == "delivered":
		return "Лада принесла свежие расписки. «Старосты подтвердили, сколько зерна получили сейчас. В зимней книге стоит „выдано“, а расписки старост за тот обоз нет. Давай решим, кто сверит старые записи»."
	if actor_id == "sister" and state.facts.get("rural_repair") == "public_receipts":
		return "Лада принесла расписку за зерно, выданное деревням позже. «Люди знают, сколько получили. Теперь хотят узнать, куда ушёл зимний обоз. Кто поднимет старую книгу?»"
	if actor_id == "sister" and "verify_first" in response_ids and _opening_month_passed(state):
		return "Лада приносит письмо от Гаврилы. «Старосты тогда уехали без зерна. Теперь спрашивают, что мы узнали о зимнем обозе и можно ли ждать новой выдачи. Что им ответить?»"
	return spoken_text

func response_title(response_id: String) -> String:
	return {
		"apologize": "Впредь будем решать семейные расходы вместе",
		"duty": "Оставить за собой право тратить семейные деньги",
		"promise": "Оформить заём и вернуть деньги из казны",
		"people": "Старостам нужно ответить сегодня",
		"order": "Я хочу увидеть саму расписку о пропавшем зерне",
		"family": "Сегодня я думал прежде всего об отце",
		"verify_first": "Обещать старостам проверить зимний обоз",
		"reserve_fear": "Объяснить, что до сверки запасов срока выдачи не будет",
		"admit_delay": "Написать старостам и признать, что их оставили ждать",
		"investigate": "Найти, кто расписался за зимний обоз",
		"relief_first": "Сначала проверить, сколько новой помощи дошло",
		"delegate": "Попросить независимого писца сверить зимние записи"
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
				closing_text = "Адела ответила через Ладу. «Этот расход оставлю в семейной книге. Если понадобится ещё, напиши мне до того, как подпишешь приказ»."
			else:
				closing_text = "Адела оставляет расход в семейной книге. «Хорошо. Если тебе снова понадобятся деньги из дома, зайди ко мне до того, как подпишешь приказ»."
		"duty":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы дали Аделе понять, что можете брать семейные деньги без её согласия.", {"respect": 2, "trust": -3, "resentment": 2})
			if _family_away(state):
				closing_text = "Лада приносит ответ от Аделы. «Тогда присылай мне копию каждого приказа о расходе. Иначе я не знаю, сколько смогу заплатить за дом»."
			else:
				closing_text = "Адела забирает книгу. «Тогда пусть казначей приносит мне копию каждого приказа. Мне нужно знать, сколько у нас осталось, прежде чем обещать кому-то плату»."
		"promise":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали возместить семейные средства.", {"trust": 2})
			state.facts["debt_to_family"] = state.opening_decision.required_gold()
			var payment := _coin_amount(int(state.facts["debt_to_family"]))
			if _family_away(state):
				closing_text = "Лада привозит копию расписки. Адела приписала снизу: «Казна должна вернуть %s. Когда наберёшь сумму, передай её через Ладу»." % payment
			else:
				closing_text = "Адела вписала долг в книгу. «Когда в казне хватит денег, верни %s в семейный сундук. Я запишу здесь, что получила»." % payment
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
			closing_text = "Лада записывает ваш ответ. «Передам Гавриле, что новой выдачи пока не будет. Пусть хотя бы знает, что телеги к дороге ставить рано»."
		"admit_delay":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы признали, что сомнения могли оставить людей без помощи.", {"trust": 3, "resentment": -1})
			if _opening_month_passed(state):
				closing_text = "Вы пишете старостам, что оставили их ждать и пока не назвали срока. Лада берёт письмо. «Передам с ближайшей подводой. Они спрашивали, знаешь ли ты вообще, как называются их деревни»."
			else:
				closing_text = "Вы пишете старостам, что должны были объяснить отсрочку до их отъезда. Лада забирает письмо. «Знаю, у кого они остановятся на ночь. Ещё успею»."
		"investigate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы пообещали расследовать недостачу после отправки помощи.", {"trust": 3, "respect": 1})
			state.facts["grain_investigation_promised"] = true
			var receipts := "Я принесу от старост свежие расписки."
			if state.facts.get("opening_grain_dispatch") == "delivered" or state.facts.get("rural_repair") == "public_receipts":
				receipts = "Свежие расписки оставлю тебе."
			closing_text = "«%s %s Сравним с зимней книгой и посмотрим, кто принимал тот груз»." % [receipts, _grain_ledger_contact(state)]
		"relief_first":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы поставили доставку помощи выше немедленного поиска виновных.", {"affection": 2})
			if state.facts.get("opening_grain_dispatch") == "delivered":
				closing_text = "Лада оставляет расписки. «В них видно, сколько старосты приняли. Я уточню у них, каким дворам досталось зерно»."
			else:
				closing_text = "«Я встречу возчиков у развилки». Лада забирает пустой лист. «Попрошу каждого старосту расписаться за то, что он действительно увёз»."
		"delegate":
			actor.remember(state.calendar.cycle, "private_conversation", "Вы решили провести независимую проверку зерновых книг.", {"respect": 3})
			state.facts["independent_grain_audit_promised"] = true
			closing_text = "Лада записывает, что проверку поручат писцу, который зимой не вёл выдачу. «Так старосты смогут спросить его, что он видел сам. %s»" % _grain_ledger_contact(state)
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
		return "У амбаров уже идёт проверка. Попроси сохранить копии с подписями."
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
