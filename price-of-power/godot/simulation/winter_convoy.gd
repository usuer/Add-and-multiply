extends RefCounted

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const CASE_ID := "winter_convoy"
const WITNESS_EVENT := "east_gate_witness"
const TESTIMONY_PREFIX := "winter_testimony_"
const TRACKING_STOPS := {"barracks": "daren", "castle": "sister", "temple": "samuil"}
const MONTHS: Array[String] = ["марта", "апреля", "мая", "июня", "июля", "августа"]
const MONTH_PARTS: Array[String] = ["начало", "середина", "конец"]

static func tracking(state: WorldState) -> Dictionary:
	if not _investigation_open(state):
		return {}
	var deadline := state.story_timeline.deadline_cycle(WITNESS_EVENT)
	if not _is_present(state, "samuil"):
		return _tracked(state, "unavailable", "Самуила пока нельзя выслушать. У Марека осталась накладная с его подписью.", [], deadline)
	if samuil_present(state):
		var status := "Самуил ждёт в храме. Решите, при ком он будет говорить."
		if not state.can_govern():
			status = "Самуил ждёт в храме. Князь пока не может принять показания."
		elif state.calendar.cycle == deadline:
			status = "Самуил ждёт в храме. После этого периода он уедет."
		return _tracked(state, "audience", status, ["temple"], deadline, _meeting_cycle(state))
	if _has_lead(state):
		var meeting := _meeting_cycle(state)
		return _tracked(state, "waiting", "Встреча в храме — %s." % _cycle_date(state, meeting), [], deadline, meeting)
	var stops: Array[String] = []
	var contacts := PackedStringArray()
	if _is_present(state, "daren"):
		stops.append("barracks")
		contacts.append("с Дареном в казармах")
	if _is_present(state, "sister"):
		stops.append("castle")
		contacts.append("с Ладой в замке")
	var status := "Разыщите Самуила."
	if not state.can_govern():
		status = "Самуил ещё в городе. Князь пока не может поручить его поиск."
	elif not contacts.is_empty():
		status += " Поговорите %s." % " или ".join(contacts)
	else:
		status += " Попросите канцелярию послать ему записку."
	if state.calendar.cycle == deadline:
		status = "Последний период до отъезда возчика. " + status
	return _tracked(state, "search", status, stops, deadline)

static func samuil_present(state: WorldState) -> bool:
	return _investigation_open(state) and _has_lead(state) and _is_present(state, "samuil") \
		and WITNESS_EVENT in state.story_timeline.available_events(state.calendar.cycle)

static func case_for(state: WorldState, person_id: String) -> Dictionary:
	if not _investigation_open(state) or not _is_present(state, person_id) or not _is_present(state, "samuil"):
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
				"Дарен смотрит на накладную, которую вынесли из амбара. «Самуил расписался за телегу. Кто принял мешки, здесь пусто. Дайте мне книгу караула: сверю дату, сниму выписку для Марека и позову возчика в храм».",
				{"winter_guard": _option("Сверить накладную с книгой караула", state.can_govern())})
		"sister":
			return _case("Встреча с возчиком",
				"Лада узнала подпись Самуила на накладной. «Я знакома с дочерью, Рутой. Через неё и позову его в храм, стража к дому не пойдёт. Если он захочет говорить втайне, знаю, где им обоим можно переждать».",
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
	var meeting := _schedule_meeting(state, method)
	if method == "gate":
		state.facts["bridge_gate_log_copied"] = true
		return "Дарен передал Мареку выписку за вторник. Караульный записал метку телеги, номер пропуска и перегрузку мешков у Восточных ворот. Кто послал туда возчика, в книге не указано. " + meeting
	return "Лада передала просьбу через Руту. «Самуил спросил, кто будет у двери. Сказала, встречу его сама». " + meeting

static func can_invite_from_chancery(state: WorldState) -> bool:
	return _investigation_open(state) and _is_present(state, "samuil") and not _has_lead(state) and state.can_govern()

static func invite_from_chancery(state: WorldState) -> String:
	if not can_invite_from_chancery(state):
		return ""
	return "Канцелярия послала Самуилу записку и копию накладной. Его просят прийти в храм и рассказать, что он сам видел у ворот. " + _schedule_meeting(state, "secretary")

static func _schedule_meeting(state: WorldState, method: String) -> String:
	state.facts["winter_convoy_method"] = method
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "winter_convoy_lead", "method": method})
	var meeting := _meeting_cycle(state)
	if state.calendar.cycle < meeting:
		return "Самуил согласился прийти в храм. Встреча — %s." % _cycle_date(state, meeting)
	return "Самуил согласился и уже ждёт в храме."

static func _meeting_cycle(state: WorldState) -> int:
	var opens := state.story_timeline.opening_cycle(WITNESS_EVENT)
	for entry: Dictionary in state.consequence_log:
		if entry.get("kind") == "winter_convoy_lead" and entry.get("method") == state.facts.get("winter_convoy_method"):
			return maxi(opens, int(entry.get("cycle", opens)))
	return opens

static func _cycle_date(state: WorldState, cycle: int) -> String:
	var calendar := state.calendar
	var periods_per_month := CampaignCalendar.Period.size()
	var current := calendar.month_index * periods_per_month + int(calendar.period)
	var index := clampi(current + cycle - calendar.cycle, 0, MONTHS.size() * periods_per_month - 1)
	@warning_ignore("integer_division")
	return "%s %s" % [MONTH_PARTS[index % periods_per_month], MONTHS[index / periods_per_month]]

static func _investigation_open(state: WorldState) -> bool:
	if state.calendar.is_demo_complete() or not bool(state.facts.get("bridge_receipt_found", false)):
		return false
	var timeline := state.story_timeline
	return timeline.resolved.get("granary_roof", {}).get("choice") == "inspect" \
		and not timeline.resolved.has(WITNESS_EVENT) and state.calendar.cycle <= timeline.deadline_cycle(WITNESS_EVENT)

static func _has_lead(state: WorldState) -> bool:
	return state.facts.get("winter_convoy_method") in ["gate", "family", "secretary"]

static func _is_present(state: WorldState, person_id: String) -> bool:
	return state.characters.has(person_id) and COURT_AUTHORITY.is_present(state, person_id)

static func _tracked(state: WorldState, stage: String, status: String, stops: Array[String], deadline: int, meeting: int = 0) -> Dictionary:
	var task := {
		"title": "Пропавший зимний обоз", "status": status, "stops": stops, "stage": stage,
		"deadline": deadline, "deadline_date": _cycle_date(state, deadline)
	}
	if meeting > 0:
		task["meeting_date"] = _cycle_date(state, meeting)
	return task

static func _case(title: String, brief: String, options: Dictionary) -> Dictionary:
	return {"id": CASE_ID, "title": title, "brief": brief, "options": options}

static func _option(title: String, enabled: bool) -> Dictionary:
	return {"title": title, "disabled": not enabled, "reason": "" if enabled else "Князю нужно восстановиться."}
