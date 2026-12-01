extends RefCounted

const OPTIONS := {
	"guarantee": "Предложить письменные гарантии и проверку караула",
	"listen": "Спросить, что нужно семье, и оставить Аделе решение о возвращении"
}

static func terms(state: WorldState) -> Dictionary:
	if state.calendar.is_demo_complete() or state.facts.has("family_letter"):
		return {}
	var security := str(state.facts.get("family_security", ""))
	if security not in ["country_cloister", "breached"]:
		return {}
	var case_record: Dictionary = state.story_timeline.resolved.get("family_warning", {})
	if state.calendar.cycle <= int(case_record.get("cycle", 11)):
		return {}
	var context := "Лада достаёт из сумы детскую тетрадь. В неё вложено письмо Аделы. «Всеволод дописал последнюю страницу и опять спрашивает, когда увидит учителя. Прежде чем я скажу ему хоть какой-то срок, скажи мне, кто теперь отвечает за дверь детской»."
	if security == "breached":
		context = "Лада просит отпустить писца и кладёт перед вами письмо Аделы. «Я дважды спрашивала про караул. На третий раз я уже собирала детям одежду. Мы устроились. Прежде чем пришлёшь кого-либо за нами, напиши, кто будет отвечать за детскую»."
	return {"title": "Письмо из-за городских стен", "context": context, "options": OPTIONS}

static func choose(state: WorldState, choice_id: String) -> String:
	if terms(state).is_empty() or not OPTIONS.has(choice_id) or not state.can_govern():
		return ""
	state.facts["family_letter"] = choice_id
	state.facts["family_letter_due"] = state.calendar.cycle + 1
	state.add_fatigue(1)
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "family_letter_sent", "choice": choice_id})
	if choice_id == "guarantee":
		return "Вы вписали в письмо, какие записи караула готовы показать. Лада перечитала первую строку. «Я повезу это Аделе. Место для её подписи оставлять не надо, пусть сперва сама скажет, согласна ли»."
	return "Лада унесла письмо без дворцовой печати. Вы просите Аделу прислать список нужного и обещаете дождаться её решения о возвращении."

static func update(state: WorldState) -> void:
	var due := int(state.facts.get("family_letter_due", 0))
	if due == 0:
		if state.facts.get("family_letter_reply") == "awaiting_guards" and _arrangements_checked(state):
			_confirm_review(state, "Лада отвезла выписку о новом порядке проверки. Адела вернула ответ: «Это уже можно сверить. Я пришлю своего человека. До его письма уроки у Всеволода будут здесь».")
		return
	if state.calendar.cycle < due:
		return
	state.facts.erase("family_letter_due")
	var spouse := state.characters["spouse"] as CharacterState
	var result := ""
	if state.facts.get("family_letter") == "guarantee":
		if _arrangements_checked(state):
			_confirm_review(state, "«Мой человек приедет с Ладой. Покажи ему ту книгу, по которой действительно ставите людей у дверей». Адела ждёт его доклада за городом вместе с детьми.")
			return
		else:
			state.facts["family_letter_reply"] = "awaiting_guards"
			spouse.remember(state.calendar.cycle, "family_letter", "Адела попросила назвать человека, который сможет проверить обещание об охране.", {"respect": 1})
			result = "Адела подчеркнула место, где сказано про проверку. «К кому пойдёт мой человек за книгой смен? Если ответ снова „к тебе“, нам пока есть где жить»."
	else:
		state.facts["family_letter_reply"] = "trust_through_lada"
		spouse.remember(state.calendar.cycle, "family_letter", "Адела согласилась получать письма через Ладу, сохранив за собой решение о возвращении.", {"trust": 4})
		result = "Лада привезла мерку детской ноги и список книг. На обороте рука Аделы: «Вспомнила про смену у детской. В тот вечер двое сменщиков спорили у кухни. Я ушла от окна к ним, а у двери остался один человек. Начни с той смены»."
	state.story_timeline.reports.append({"cycle": state.calendar.cycle, "title": "Адела ответила на письмо", "text": result, "read": false})

static func _arrangements_checked(state: WorldState) -> bool:
	return state.facts.get("command_structure") == "joint" or state.facts.get("new_rule") == "public_law"

static func _confirm_review(state: WorldState, result: String) -> void:
	state.facts["family_letter_reply"] = "ready_to_discuss"
	var spouse := state.characters["spouse"] as CharacterState
	spouse.remember(state.calendar.cycle, "family_guard_review", "Адела согласилась послать своего свидетеля к книге дворцовых смен.", {"trust": 3, "respect": 2})
	state.story_timeline.reports.append({"cycle": state.calendar.cycle, "title": "Адела пришлёт своего свидетеля", "text": result, "read": false})
