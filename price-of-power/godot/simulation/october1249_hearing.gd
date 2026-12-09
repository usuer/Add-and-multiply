extends RefCounted

const FACT := "october1249_hearing"
const CASE_ID := "october1249_reserve_hearing"
const TITLE := "Кто расписался за хлеб"

static func terms(state: WorldState) -> Dictionary:
	var reserve: Dictionary = state.facts.get("october1249_reserve", {})
	var shelter: Dictionary = state.facts.get("october1249_shelter", {})
	if state.facts.has(FACT) or not reserve.get("finished", false) or shelter.is_empty():
		return {}
	var context := _context(reserve, shelter, state.facts.get("september1249_accounts", {}))
	var options := {
		"hear_in_open_court": _option("Принять людей открыто и прочитать распоряжение о выдаче"),
		"send_to_arbiters": _option("Отдать жалобу судьям и назначить разбор при двух свидетелях")
	}
	if _has_lada_note(state):
		context += "\n\nУ Лады есть копия списка у ворот. По ней можно принять жалобы по отдельности и дать людям сверить подписи без толпы."
		options["take_private_statements"] = _option("Сверить копию Лады и выслушать получателей по одному")
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(_state: WorldState) -> String:
	return "Лада вынимает сложенный лист. «Я переписала то, что повесили у ворот. Узнай, кто тут когда-нибудь брал хлеб». Она показывает на косую черту возле имени. «Это всего лишь “надо спросить”. Там, где получили, другая отметка. Позови обеих женщин по одной. При соседях они будут ссориться, а не рассказывать»."

static func choose(state: WorldState, choice_id: String) -> String:
	if not terms(state).get("options", {}).get(choice_id, {}).get("enabled", false):
		return ""
	var summary := ""
	var outcome := ""
	var closed := choice_id != "send_to_arbiters"
	match choice_id:
		"hear_in_open_court":
			summary = "Распоряжение о выдаче огласили при получателях. Ошибочную запись исправили."
			outcome = "В зале вы просите Марека прочесть ваш приказ вслух. Писарь признаётся, что перенёс в один столбец отметки о выдаче и ожидании. Вы велите исправить список и прибить к двери только общие числа, без имён. «Вот теперь можно в деревню идти, — говорит староста. — Когда спросят, чьё было решение, отвечу»."
			state.public_order = mini(100, state.public_order + 2)
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Получатели услышали, откуда взялась ошибочная запись и кто подписал распоряжение.")
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, -1, "Толпу допустили в зал, а князь велел огласить собственное распоряжение о выдаче.")
		"send_to_arbiters":
			summary = "Жалобу приняли. Разбирательство при свидетелях ещё впереди."
			outcome = "Марек снял спорный лист с двери и передал судьям оба списка. Никого не объявили виновным. Староста переглянулся с женщиной у порога: «На этот раз хотя бы имя писца запиши. Чтобы на неделе было у кого спросить»."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -1, "Двор принял жалобу о раздаче, но пока не дал ответа людям у ворот.")
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, 1, "Обвинения передали судьям до того, как на площади назвали виновного.")
		"take_private_statements":
			summary = "Получателей выслушали наедине. Людей, ещё ждущих выдачи, убрали из списка получивших."
			outcome = "Лада позвала женщин по очереди. Одна принесла клочок с номером своей просьбы. Другая показала, где писарь перенёс её имя из списка ожидающих. Книгу поправили при обеих, а на воротах оставили только суммы. На выходе одна женщина догнала другую и придержала ей дверь."
			state.public_order = mini(100, state.public_order + 1)
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Семьи поправили записи при писце, и их имена больше не висят у ворот.")
	state.facts[FACT] = {
		"choice": choice_id,
		"hearing_closed": closed,
		"hearing_open": not closed,
		"summary": summary
	}
	return outcome

static func _has_lada_note(state: WorldState) -> bool:
	var month: Dictionary = state.facts.get("october1249_chapter", {})
	return not str(month.get("hearing_note", "")).is_empty()

static func _context(reserve: Dictionary, shelter: Dictionary, accounts: Dictionary) -> String:
	var text := "У замковых ворот спорят две женщины. Вчера кто-то вывесил список раздачи хлеба, и обе нашли там своё имя. «Я ничего не брала», — говорит одна. Соседи требуют открыть амбарную книгу. Хлебная ведомость и список обратившихся лежат у Марека отдельно."
	var villages := int(reserve.get("villages_delivered", 0))
	var bakers := int(reserve.get("bakers_delivered", 0))
	var sealed := int(reserve.get("winter_reserved", 0))
	if villages > 0 or bakers > 0:
		text += "\n\nМарек сверяет выдачу в мерах зерна. В деревни отправили %d, пекарям отдали %d." % [villages, bakers]
	else:
		text += "\n\nМарек проверил амбарную запись. В октябре по этому распоряжению не выдали зерна ни деревням, ни пекарям."
	if sealed > 0:
		text += " Под зимней печатью по-прежнему %d мер." % sealed
	var waiting := maxi(0, int(shelter.get("households_in_need", 0)) - int(shelter.get("winter_housed", 0)))
	if waiting > 0:
		text += " Семьям, которые ещё ждут зимнего жилья, важно, чтобы в списке не отметили помощь выданной."
	if int(accounts.get("claims_remaining", 0)) > 0 or int(accounts.get("old_toll_remaining", 0)) > 0 \
			or int(accounts.get("old_hold_remaining", 0)) > 0 or accounts.get("weights_dispute_open", false):
		text += " Осенние жалобы с торга заведены отдельно. Сейчас речь только о списке хлебной выдачи."
	return text

static func _option(title: String) -> Dictionary:
	return {"title": title, "enabled": true, "reason": "", "cost": {}}
