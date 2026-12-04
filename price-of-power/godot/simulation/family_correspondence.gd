extends RefCounted

const OPTIONS := {
	"guarantee": "Предложить письменные гарантии и дать людям Аделы проверить караул",
	"listen": "Спросить, что нужно семье, и дождаться решения Аделы о возвращении"
}
const GUARD_REVIEW_OPTIONS := {
	"share_guard_copy": "Дать копию записи о карауле и предложить встречу с детьми днём",
	"invite_guard_review": "Оставить книгу в замке для проверки и пока не звать детей"
}

static func terms(state: WorldState) -> Dictionary:
	if state.calendar.is_demo_complete():
		return {}
	var security := str(state.facts.get("family_security", ""))
	if security not in ["country_cloister", "breached"]:
		return {}
	if state.facts.has("family_letter"):
		return _guard_review_terms(state)
	var case_record: Dictionary = state.story_timeline.resolved.get("family_warning", {})
	if state.calendar.cycle <= int(case_record.get("cycle", 11)):
		return {}
	var context := "Лада привезла письмо от Аделы. «Всеволод спрашивает, когда опять увидит учителя в замке. Я пока не знаю, что ему ответить. Прежде чем мы вернёмся, мне нужно знать, кто отвечает за охрану детской и как я могу это проверить»."
	if security == "breached":
		context = "Лада передаёт письмо Аделы без писца. «После того случая в детской я увезла детей за стены. Здесь мы устроились. Если хочешь, чтобы мы вернулись, напиши, кто теперь отвечает за охрану и кому покажут книгу смен»."
	return {"title": "Письмо из-за городских стен", "context": context, "options": OPTIONS}

static func choose(state: WorldState, choice_id: String) -> String:
	var current := terms(state)
	if not state.can_govern() or not (current.get("options", {}) as Dictionary).has(choice_id):
		return ""
	if GUARD_REVIEW_OPTIONS.has(choice_id):
		return _send_guard_review(state, choice_id)
	state.facts["family_letter"] = choice_id
	state.facts["family_letter_due"] = state.calendar.cycle + 1
	state.add_fatigue(1)
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "family_letter_sent", "choice": choice_id})
	if choice_id == "guarantee":
		return "Вы письменно обещали показать доверенному человеку Аделы книгу караула. Лада повезла письмо. Ответ ждут в следующем периоде."
	return "Лада унесла письмо. Вы спросили, что прислать семье, и оставили решение о возвращении за Аделой. Ответ ждут в следующем периоде."

static func update(state: WorldState) -> void:
	_settle_guard_review(state)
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

static func _guard_review_terms(state: WorldState) -> Dictionary:
	var reply := str(state.facts.get("family_letter_reply", ""))
	if state.facts.get("family_letter") != "guarantee" or state.facts.has("family_guard_review"):
		return {}
	if reply not in ["awaiting_guards", "ready_to_discuss"] or not _arrangements_checked(state):
		return {}
	var context := ""
	if state.facts.get("command_structure") == "joint":
		context = "Дарен и Радомир расписались, кто отвечает за смену у детской. Лада может показать их распоряжение человеку Аделы. Тот сверит имена в книге с теми, кто стоит у двери."
	elif state.facts.get("new_rule") == "public_law":
		context = "Совет открыл реестр приказов. Марек может при судье показать человеку Аделы, какой караул назначен к детской и чья подпись стоит под приказом."
	context += "\n\nЛада спрашивает, дать ли проверяющему копию и предложить Аделе встречу с детьми днём. Можно ограничиться проверкой в замке, не назначая встречу. Когда и на сколько возвращаться, решит сама Адела."
	return {"title": "Сверка караула у детской", "context": context, "options": GUARD_REVIEW_OPTIONS}

static func _send_guard_review(state: WorldState, choice_id: String) -> String:
	if state.facts.get("family_letter_reply") == "awaiting_guards":
		state.facts["family_letter_reply"] = "ready_to_discuss"
	state.facts["family_guard_review"] = choice_id
	state.facts["family_guard_review_due"] = state.calendar.cycle + 1
	state.add_fatigue(1)
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "family_guard_review_sent", "choice": choice_id})
	if choice_id == "share_guard_copy":
		return "Лада передала копию для сверки и записку о дневной встрече. Она просит до ответа не посылать за детьми. Человек Аделы сначала проверит, кто стоит у двери."
	return "Лада договорилась, что книгу покажут в замке без выноса. Она напишет Аделе, что двор ждёт только мнения проверяющего. Дату встречи с детьми пока не назначали."

static func _settle_guard_review(state: WorldState) -> void:
	var due := int(state.facts.get("family_guard_review_due", 0))
	if due == 0 or state.calendar.cycle < due:
		return
	var timeline := state.story_timeline
	if state.calendar.cycle >= timeline.opening_cycle("night_of_second_seal") and not timeline.resolved.has("night_of_second_seal"):
		return
	var choice := str(state.facts.get("family_guard_review", ""))
	state.facts.erase("family_guard_review_due")
	if not GUARD_REVIEW_OPTIONS.has(choice):
		return
	var outcome := ""
	var status := ""
	var reactions: Dictionary = {}
	if state.facts.get("second_seal_crisis") == "command_collapsed" or not _arrangements_checked(state):
		status = "unverified"
		outcome = "У двери не смогли подтвердить, кто принял караул по книге. Лада передала это Аделе. «Тогда детей не везу. Пусть мне сперва скажут, к кому обратиться ночью»."
		reactions = {"respect": 1}
	elif choice == "share_guard_copy":
		status = "day_visit"
		outcome = "Человек Аделы сверил подпись в книге и застал у детской указанного дежурного. Адела сама назначила дневную встречу. Всеволод принёс показать отцу тетрадь. До темноты семья уехала: о ночлеге в замке Адела пока не договорилась."
		reactions = {"trust": 3, "affection": 2}
	else:
		status = "reviewed"
		outcome = "Человек Аделы сверил запись с караулом, вернул книгу Мареку и отчитался перед Аделой. «Теперь знаю, кого спросить о смене. Детей пока оставлю здесь. За то, что не стал назначать наш приезд сам, спасибо»."
		reactions = {"trust": 2, "respect": 3}
	state.facts["family_guard_review_result"] = status
	var spouse := state.characters["spouse"] as CharacterState
	spouse.remember(state.calendar.cycle, "family_guard_review_result", outcome, reactions)
	state.story_timeline.reports.append({"cycle": state.calendar.cycle, "title": "Проверка караула у детской", "text": outcome, "read": false})
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "family_guard_review_completed", "choice": choice, "result": status})

static func _confirm_review(state: WorldState, result: String) -> void:
	state.facts["family_letter_reply"] = "ready_to_discuss"
	var spouse := state.characters["spouse"] as CharacterState
	spouse.remember(state.calendar.cycle, "family_guard_review", "Адела согласилась послать своего свидетеля к книге дворцовых смен.", {"trust": 3, "respect": 2})
	state.story_timeline.reports.append({"cycle": state.calendar.cycle, "title": "Адела пришлёт своего свидетеля", "text": result, "read": false})
