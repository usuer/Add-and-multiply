extends RefCounted

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const CASE_ID := "winter_convoy"
const WITNESS_EVENT := "east_gate_witness"
const TESTIMONY_PREFIX := "winter_testimony_"
const TRACKING_STOPS := {"barracks": "daren", "castle": "sister", "temple": "samuil"}

static func tracking(state: WorldState) -> Dictionary:
	if not _investigation_open(state):
		return {}
	var deadline := state.story_timeline.deadline_cycle(WITNESS_EVENT)
	if samuil_present(state):
		var status := "Самуил ждёт в храме. Решите, при ком он будет говорить."
		if state.calendar.cycle == deadline:
			status = "Самуил ждёт в храме. После этого периода он уедет."
		return _tracked("audience", status, ["temple"], deadline)
	if _has_lead(state):
		if state.calendar.cycle >= state.story_timeline.opening_cycle(WITNESS_EVENT):
			return {}
		return _tracked("waiting", "Встреча с Самуилом назначена в храме на начало апреля.", [], deadline)
	var stops: Array[String] = []
	var contacts := PackedStringArray()
	if _is_present(state, "daren"):
		stops.append("barracks")
		contacts.append("с Дареном в казармах")
	if _is_present(state, "sister"):
		stops.append("castle")
		contacts.append("с Ладой в замке")
	if stops.is_empty():
		return {}
	var status := "Разыщите Самуила. Поговорите %s." % " или ".join(contacts)
	if state.calendar.cycle == deadline:
		status = "Последний период до отъезда возчика. " + status
	return _tracked("search", status, stops, deadline)

static func samuil_present(state: WorldState) -> bool:
	return _investigation_open(state) and _has_lead(state) and _is_present(state, "samuil") \
		and WITNESS_EVENT in state.story_timeline.available_events(state.calendar.cycle)

static func case_for(state: WorldState, person_id: String) -> Dictionary:
	if not _investigation_open(state) or not _is_present(state, person_id):
		return {}
	if person_id == "samuil" and samuil_present(state):
		var event := state.story_timeline.contextual_definition(state, WITNESS_EVENT)
		var options := {}
		for choice_id: String in event["choices"]:
			var enabled := state.story_timeline.can_choose(state, WITNESS_EVENT, choice_id)
			options[TESTIMONY_PREFIX + choice_id] = _option(str(event["choices"][choice_id]), enabled)
		return _case(str(event["title"]), str(event["summary"]), options)
	if _has_lead(state):
		return {}
	match person_id:
		"daren":
			return _case("Запись караула у Восточных ворот",
				"Дарен прижимает пальцем край накладной. «Самуил расписался за телегу. Кто её забрал потом, на этом листе не стоит. Дайте мне снять выписку из книги смены. Караульный записывал, куда ставили возы на разгрузку. Потом покажем запись Самуилу и спросим, свою ли телегу он узнал».",
				{"winter_guard": _option("Сверить накладную с книгой караула", state.can_govern())})
		"sister":
			return _case("Встреча с возчиком",
				"Лада знает дочь Самуила по мельнице. «Она сегодня меня спросила, зачем по дворам ищут её отца. После смены я сама с ней поговорю. Пусть он придёт в храм, если захочет. Там люди весь день заходят, их у дверей не записывают».",
				{"winter_lada": _option("Попросить Ладу устроить разговор в храме", state.can_govern())})
	return {}

static func choose(state: WorldState, person_id: String, option_id: String) -> String:
	var current := case_for(state, person_id)
	var options: Dictionary = current.get("options", {})
	var option: Dictionary = options.get(option_id, {})
	if option.is_empty() or bool(option.get("disabled", false)):
		return ""
	if option_id.begins_with(TESTIMONY_PREFIX):
		var choice_id := option_id.trim_prefix(TESTIMONY_PREFIX)
		if not state.story_timeline.choose(state, WITNESS_EVENT, choice_id):
			return ""
		return str(state.story_timeline.resolved[WITNESS_EVENT]["outcome"])
	var method := "gate" if option_id == "winter_guard" else "family"
	state.facts["winter_convoy_method"] = method
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "winter_convoy_lead", "method": method})
	var meeting := "Самуил согласился поговорить в храме."
	if state.calendar.cycle < state.story_timeline.opening_cycle(WITNESS_EVENT):
		meeting = "Самуил согласился прийти в храм в начале апреля."
	if method == "gate":
		state.facts["bridge_gate_log_copied"] = true
		return "Дарен снял выписку. На вторник у Восточных ворот записана перегрузка мешков с меченой телеги. Рядом стоит номер обычного пропуска. Дарен передал копию Мареку: пусть он покажет её возчику. " + meeting
	return "Лада поговорила с дочерью Самуила после её смены. Та передала отцу просьбу о встрече. «Он спросил, кто будет ждать его у двери. Я сказала, что сама встречу». " + meeting

static func _investigation_open(state: WorldState) -> bool:
	if state.calendar.is_demo_complete() or not bool(state.facts.get("bridge_receipt_found", false)):
		return false
	var timeline := state.story_timeline
	return timeline.resolved.get("granary_roof", {}).get("choice") == "inspect" \
		and not timeline.resolved.has(WITNESS_EVENT) and state.calendar.cycle <= timeline.deadline_cycle(WITNESS_EVENT)

static func _has_lead(state: WorldState) -> bool:
	return state.facts.get("winter_convoy_method") in ["gate", "family"]

static func _is_present(state: WorldState, person_id: String) -> bool:
	return state.characters.has(person_id) and COURT_AUTHORITY.is_present(state, person_id)

static func _tracked(stage: String, status: String, stops: Array[String], deadline: int) -> Dictionary:
	return {"title": "Пропавший зимний обоз", "status": status, "stops": stops, "stage": stage, "deadline": deadline}

static func _case(title: String, brief: String, options: Dictionary) -> Dictionary:
	return {"id": CASE_ID, "title": title, "brief": brief, "options": options}

static func _option(title: String, enabled: bool) -> Dictionary:
	return {"title": title, "disabled": not enabled, "reason": "" if enabled else "Князю нужно восстановиться."}
