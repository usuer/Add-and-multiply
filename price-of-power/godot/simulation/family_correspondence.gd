extends RefCounted

const OPTIONS := {
	"guarantee": "Предложить письменные гарантии и дать людям Аделы проверить караул",
	"listen": "Спросить, что нужно семье, и дождаться решения Аделы о возвращении"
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
	var context := "Лада привезла письмо от Аделы. «Всеволод спрашивает, когда опять увидит учителя в замке. Я пока не знаю, что ему ответить. Прежде чем мы вернёмся, мне нужно знать, кто отвечает за охрану детской и как я могу это проверить»."
	if security == "breached":
		context = "Лада передаёт письмо Аделы без писца. «После того случая в детской я увезла детей за стены. Здесь мы устроились. Если хочешь, чтобы мы вернулись, напиши, кто теперь отвечает за охрану и кому покажут книгу смен»."
	return {"title": "Письмо из-за городских стен", "context": context, "options": OPTIONS}

static func choose(state: WorldState, choice_id: String) -> String:
	if terms(state).is_empty() or not OPTIONS.has(choice_id) or not state.can_govern():
		return ""
	state.facts["family_letter"] = choice_id
	state.facts["family_letter_due"] = state.calendar.cycle + 1
	state.add_fatigue(1)
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "family_letter_sent", "choice": choice_id})
	if choice_id == "guarantee":
		return "Вы письменно обещали показать доверенному человеку Аделы книгу караула. Лада повезла письмо. Ответ ждут в следующем периоде."
	return "Лада унесла письмо. Вы спросили, что прислать семье, и оставили решение о возвращении за Аделой. Ответ ждут в следующем периоде."

static func update(state: WorldState) -> void:
	var due := int(state.facts.get("family_letter_due", 0))
	if due == 0:
		if state.facts.get("family_letter_reply") == "awaiting_guards" and _arrangements_checked(state):
			_confirm_review(state, "Лада объяснила Аделе, кто теперь ведёт книгу караула. «Хорошо. Я пришлю человека, которому доверяю. До его доклада мы остаёмся здесь».")
		return
	if state.calendar.cycle < due:
		return
	state.facts.erase("family_letter_due")
	var spouse := state.characters["spouse"] as CharacterState
	var result := ""
	if state.facts.get("family_letter") == "guarantee":
		if _arrangements_checked(state):
			_confirm_review(state, "«Мой человек приедет с Ладой. Пусть ему покажут, кто дежурит у детской и кто отвечает за смену». Адела с детьми остаётся за городом до его доклада.")
			return
		else:
			state.facts["family_letter_reply"] = "awaiting_guards"
			spouse.remember(state.calendar.cycle, "family_letter", "Адела попросила назвать человека, который сможет проверить обещание об охране.", {"respect": 1})
			result = "Адела ответила: «Ты обещал, что караул можно проверить. Напиши, кто покажет моему человеку книгу смен. Пока мы остаёмся здесь»."
	else:
		state.facts["family_letter_reply"] = "trust_through_lada"
		spouse.remember(state.calendar.cycle, "family_letter", "Адела согласилась получать письма через Ладу, сохранив за собой решение о возвращении.", {"trust": 4})
		result = "Адела просит передать детям книги через Ладу. Приписка внизу: «В тот вечер двое караульных спорили у кухни, кто должен заступать. У детской остался один человек. Если ищешь, как незнакомец туда прошёл, посмотри, кто дежурил в тот час»."
	state.story_timeline.reports.append({"cycle": state.calendar.cycle, "title": "Адела ответила на письмо", "text": result, "read": false})

static func _arrangements_checked(state: WorldState) -> bool:
	return state.facts.get("command_structure") == "joint" or state.facts.get("new_rule") == "public_law"

static func _confirm_review(state: WorldState, result: String) -> void:
	state.facts["family_letter_reply"] = "ready_to_discuss"
	var spouse := state.characters["spouse"] as CharacterState
	spouse.remember(state.calendar.cycle, "family_guard_review", "Адела согласилась послать своего свидетеля к книге дворцовых смен.", {"trust": 3, "respect": 2})
	state.story_timeline.reports.append({"cycle": state.calendar.cycle, "title": "Адела пришлёт своего свидетеля", "text": result, "read": false})
