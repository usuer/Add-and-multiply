extends RefCounted

const LOWLAND_RELIEF := preload("res://simulation/lowland_relief.gd")
const WINTER_CONVOY := preload("res://simulation/winter_convoy.gd")
const WITNESS_HOUSEHOLD := preload("res://simulation/witness_household.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const MAX_HIGHLIGHTS := 3

const METRIC_LABELS: Dictionary = {
	"state_treasury": "Казна",
	"family_treasury": "Личные средства",
	"grain": "Зерно",
	"autumn_grain_reserved": "Зерно, отложенное для деревень",
	"wood": "Древесина",
	"stone": "Камень",
	"iron_ore": "Железная руда",
	"worked_iron": "Железо",
	"tools": "Инструменты",
	"weapons": "Оружие",
	"residents": "Жители",
	"public_health": "Здоровье жителей",
	"public_order": "Порядок",
	"unrest": "Недовольство",
	"ruler_health": "Здоровье князя",
	"ruler_fatigue": "Усталость князя"
}

static func capture(state: WorldState) -> Dictionary:
	var last_report_counts: Dictionary = state.period_report.get("faction_reaction_counts", {})
	if not state.period_report.is_empty() and not state.period_report.has("faction_reaction_counts"):
		last_report_counts = POLITICAL_BRIEF.reaction_counts(state)
	return {
		"metrics": _metrics(state),
		"faction_reaction_counts": last_report_counts,
		"report_count": state.story_timeline.reports.size(),
		"cases": state.story_timeline.available_events(state.calendar.cycle),
		"opening_grain_dispatch": state.facts.get("opening_grain_dispatch", ""),
		"topics": state.conversations.pending_story_topics(state),
		"battle_status": state.army.status,
		"relief_status": LOWLAND_RELIEF.tracking(state).get("status", ""),
		"winter_stage": WINTER_CONVOY.tracking(state).get("stage", ""),
		"roof_followup_applied": state.story_timeline.resolved.get("granary_roof", {}).get("followup_applied", false),
		"household_status": WITNESS_HOUSEHOLD.tracking(state).get("status", ""),
		"payment_deadline": LOWLAND_RELIEF.payment_deadline(state),
		"grain_stage": state.grain_crisis.stage,
		"projects": state.development.active_projects.duplicate(true),
		"research_progress": state.technology.progress
	}

static func build(state: WorldState, before: Dictionary, income: Dictionary = {}) -> Dictionary:
	var changes: Array[Dictionary] = []
	var current := _metrics(state)
	for key: String in METRIC_LABELS:
		var prior_value := int(before["metrics"][key])
		var after_value := int(current[key])
		if prior_value != after_value:
			changes.append({"id": key, "label": METRIC_LABELS[key], "before": prior_value, "after": after_value})
	var notes: Array[String] = []
	var priorities: Array[String] = []
	var new_cases: Array[String] = []
	var news: Array[String] = []
	var new_topics: Array[String] = []
	var timeline := state.story_timeline
	if state.army.status == ArmyState.BattleStatus.DEPLOYMENT and before.get("battle_status") != state.army.status:
		priorities.append("Отряды готовы к расстановке. Откройте казармы на карте.")
	var grain_update := _opening_dispatch_highlight(state, str(before.get("opening_grain_dispatch", "")))
	if not grain_update.is_empty():
		priorities.append(grain_update)
	var cases := timeline.available_events(state.calendar.cycle)
	if "granary_roof" in cases:
		if state.calendar.cycle == timeline.deadline_cycle("granary_roof"):
			var roof_warning := "Последний период для решения о протечке. Под угрозой и мешки, и бумаги зимнего обоза."
			priorities.push_front(roof_warning)
			notes.append(roof_warning)
		else:
			priorities.append("В старом амбаре вода добралась до мешков. Там же хранятся накладные зимнего обоза.")
	var relief := LOWLAND_RELIEF.tracking(state)
	var relief_status := str(relief.get("status", ""))
	if not relief_status.is_empty() and (relief_status != before.get("relief_status") or relief.get("stage") == "credit"):
		if state.calendar.cycle == LOWLAND_RELIEF.FIRST_PERIOD and LOWLAND_RELIEF.first_stop_pending(state):
			priorities.append("Новую доставку в дальние деревни можно обсудить с Мартой в амбарах.")
		else:
			priorities.append(relief_status)
	var payment_deadline := LOWLAND_RELIEF.payment_deadline(state)
	if not payment_deadline.is_empty() and payment_deadline != before.get("payment_deadline", ""):
		priorities.append("Вардан ждёт %d монет до %s включительно. Расчёт во дворе послов." % [LOWLAND_RELIEF.REPAYMENT, payment_deadline])
	var winter := WINTER_CONVOY.tracking(state)
	var last_day := state.calendar.cycle == int(winter.get("deadline", 0))
	var samuil_audience: bool = winter.get("stage") == "audience" and (before.get("winter_stage") != "audience" or last_day)
	var roof_record: Dictionary = timeline.resolved.get("granary_roof", {})
	var just_saved_receipt: bool = roof_record.get("choice") == "inspect" and int(roof_record.get("cycle", 0)) + 1 == state.calendar.cycle
	var samuil_search: bool = winter.get("stage") == "search" and (just_saved_receipt or state.calendar.cycle >= timeline.opening_cycle(WINTER_CONVOY.WITNESS_EVENT))
	if samuil_audience or samuil_search:
		var tip := str(winter["status"])
		if samuil_search and just_saved_receipt:
			tip = "На спасённой накладной зимнего обоза стоит подпись возчика. " + tip
		notes.append(tip)
		priorities.push_front(tip)
	elif winter.get("stage") == "waiting":
		var tip := "Самуил согласился прийти в храм. Встреча — %s." % winter["meeting_date"]
		notes.append(tip)
		priorities.append(tip)
	elif winter.get("stage") == "unavailable" and before.get("winter_stage") != "unavailable":
		var tip := str(winter["status"])
		notes.append(tip)
		priorities.append(tip)
	if roof_record.get("choice") == "neglected" and int(roof_record.get("cycle", 0)) == state.calendar.cycle:
		priorities.push_front("Крыша амбара обвалилась. Намокшее зерно списали. Накладную зимнего обоза не вынесли.")
	elif roof_record.get("followup_applied", false) and not before.get("roof_followup_applied", false):
		var damage := "После нового дождя пришлось списать намокшее зерно. Спасённая накладная у Марека."
		if state.facts.get("granary_roof") != "water_damage":
			damage = "Зерно перенесли в сухое крыло амбара до нового дождя. Спасённая накладная у Марека."
		priorities.insert(1 if samuil_audience or samuil_search else 0, damage)
	var witness_record: Dictionary = timeline.resolved.get(WINTER_CONVOY.WITNESS_EVENT, {})
	if witness_record.get("choice") == "neglected" and int(witness_record.get("cycle", 0)) == state.calendar.cycle:
		priorities.push_front("Самуил уехал. Накладная зимнего обоза у Марека, показаний возчика в деле нет.")
	var household := WITNESS_HOUSEHOLD.tracking(state)
	var household_status := str(household.get("status", ""))
	var household_changed: bool = not household_status.is_empty() and household_status != before.get("household_status", "")
	if household_changed:
		notes.append(household_status)
		priorities.append(household_status)
	for index in range(int(before["report_count"]), timeline.reports.size()):
		var report: Dictionary = timeline.reports[index]
		notes.append("%s. %s" % [report["title"], report["text"]])
		news.append(str(report["title"]))
	var has_secretary_case := false
	for event_id: String in cases:
		if event_id == WINTER_CONVOY.WITNESS_EVENT and not winter.is_empty():
			continue
		has_secretary_case = true
		if event_id not in before["cases"]:
			var definition := timeline.contextual_definition(state, event_id)
			var new_case := "Новое дело у секретаря — «%s»." % definition["title"]
			if CharacterConversations.STORY_EVENT_CONTACTS.has(event_id):
				new_case = "Новое дело — «%s»." % definition["title"]
			notes.append(new_case)
			if event_id != "granary_roof":
				new_cases.append(new_case)
	var topics: Array[Dictionary] = state.conversations.pending_story_topics(state)
	var miron_pledge := false
	var vardan_compensation := false
	for topic: Dictionary in topics:
		if topic not in before["topics"]:
			var new_topic := "Новый разговор. %s." % topic["label"]
			notes.append(new_topic)
			if topic.get("case_id") == POLITICAL_BRIEF.MIRON_PLEDGE_CASE:
				miron_pledge = true
				priorities.append("Мирон ждёт на рынке. Он хочет договориться, когда и как примут жалобы трёх дворов.")
			elif topic.get("case_id") == CharacterConversations.VARDAN_COMPENSATION_CASE:
				vardan_compensation = true
				priorities.append("Трое хозяев требуют возместить пропавший груз. Вардан ждёт во дворе послов.")
			else:
				new_topics.append(new_topic)
	if state.grain_crisis.stage == GrainCrisis.Stage.FINDINGS_READY and int(before["grain_stage"]) != GrainCrisis.Stage.FINDINGS_READY:
		notes.append("Расследование недостачи завершено. Итоги доступны в управлении княжескими амбарами.")
		priorities.append("Расследование завершено. Отчёт ждёт в управлении амбарами.")
	if not income.is_empty():
		var sources := PackedStringArray()
		for label: String in income:
			if int(income[label]) != 0:
				sources.append("%s %+d" % [label, int(income[label])])
		notes.append("Месячный расчёт казны: %s." % ", ".join(sources))
	_append_work_progress(state, before, notes)
	if state.campaign_outcome.generated:
		notes.append("Первая глава завершена. Можно прочитать её итог.")
		priorities.push_front("Первая глава завершена. Можно прочитать её итог.")
	var highlights: Array[String] = []
	for line: String in priorities + new_cases + news + new_topics:
		if line not in highlights:
			highlights.append(line)
		if highlights.size() == MAX_HIGHLIGHTS:
			break
	return {
		"cycle": state.calendar.cycle,
		"date": state.calendar.display_date(),
		"changes": changes,
		"faction_reactions": POLITICAL_BRIEF.reactions_since(state, before["faction_reaction_counts"]),
		"faction_reaction_counts": POLITICAL_BRIEF.reaction_counts(state),
		"notes": notes,
		"highlights": highlights,
		"samuil_audience": samuil_audience,
		"samuil_search": samuil_search,
		"ruta_reply": household_changed and household.get("stage") == "reply",
		"miron_pledge": miron_pledge,
		"vardan_compensation": vardan_compensation,
		"has_secretary_items": has_secretary_case or not topics.is_empty() or not timeline.unread_reports().is_empty() or state.campaign_outcome.generated,
		"dismissed": false
	}

static func _opening_dispatch_highlight(state: WorldState, before: String) -> String:
	var dispatch := str(state.facts.get("opening_grain_dispatch", ""))
	if dispatch == "delivered" and dispatch != before:
		match state.opening_decision.grain_response:
			"partial": return "Ближние деревни получили восемь мер из нового обоза. Дальние ещё ждут помощи."
			"full": return "Зерно из нового обоза под охраной приняли и в ближних, и в дальних деревнях."
			"purchase": return "Купцы из Сарна привезли деревням оплаченное зерно."
	if state.calendar.cycle == LOWLAND_RELIEF.FIRST_PERIOD:
		if dispatch == "contracted":
			return "Купцы получили заказ на зерно. Старосты ждут доставку."
		if dispatch == "withheld":
			return "Старосты уехали без нового зерна. В канцелярии ещё нет ответа, куда ушло зерно прошлой зимой."
	return ""

static func _metrics(state: WorldState) -> Dictionary:
	var metrics: Dictionary = {}
	for key: String in ["grain", "wood", "stone", "iron_ore", "worked_iron", "tools", "weapons"]:
		metrics[key] = int(state.resources.get(key, 0))
	metrics.merge({
		"autumn_grain_reserved": state.story_timeline.autumn_reserved_grain(state),
		"state_treasury": state.state_treasury,
		"family_treasury": state.family_treasury,
		"residents": state.population.residents,
		"public_health": state.public_health,
		"public_order": state.public_order,
		"unrest": state.population.unrest,
		"ruler_health": state.ruler_health,
		"ruler_fatigue": state.ruler_fatigue
	})
	return metrics

static func _append_work_progress(state: WorldState, before: Dictionary, notes: Array[String]) -> void:
	var projects := state.development.active_projects
	var research_id := state.technology.active_research
	if state.calendar.period != CampaignCalendar.Period.BEGINNING:
		if not projects.is_empty() or not research_id.is_empty():
			notes.append("Ход строек и исследований обновляется в начале месяца.")
		return
	for project_id: String in projects:
		var project: Dictionary = projects[project_id]
		var old: Dictionary = before["projects"].get(project_id, {})
		var title: String = DevelopmentState.PROJECTS[project_id]["title"]
		if int(project["progress"]) != int(old.get("progress", 0)):
			notes.append("%s: %d из %d ед. работ." % [title, project["progress"], project["target"]])
		elif int(project["workers"]) == 0:
			notes.append("%s не продвинулась. Назначьте работников в управлении зданием." % title)
	if not research_id.is_empty() and state.technology.progress != int(before["research_progress"]):
		var research: Dictionary = TechnologyState.TECHNOLOGIES[research_id]
		notes.append("%s: %d из %d очков исследования." % [research["title"], state.technology.progress, research["cost"]])
