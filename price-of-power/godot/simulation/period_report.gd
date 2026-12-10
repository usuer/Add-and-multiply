extends RefCounted

const LOWLAND_RELIEF := preload("res://simulation/lowland_relief.gd")
const WINTER_CONVOY := preload("res://simulation/winter_convoy.gd")
const WITNESS_HOUSEHOLD := preload("res://simulation/witness_household.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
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
		"date": state.calendar.display_date(),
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
		"grain_custody": state.facts.get("grain_restitution_result", ""),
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
	var next_steps: Array[String] = []
	var urgent_steps: Array[String] = []
	var followups: Array[String] = []
	var decision_results: Array[String] = []
	var priorities: Array[String] = []
	var new_cases: Array[String] = []
	var news: Array[String] = []
	var new_topics: Array[String] = []
	var timeline := state.story_timeline
	if state.army.status == ArmyState.BattleStatus.DEPLOYMENT and before.get("battle_status") != state.army.status:
		next_steps.append("Отряды готовы к расстановке. Откройте казармы на карте.")
	var grain_update := _opening_dispatch_highlight(state, str(before.get("opening_grain_dispatch", "")))
	if not grain_update.is_empty():
		priorities.append(grain_update)
		decision_results.append(grain_update)
	var cases := timeline.available_events(state.calendar.cycle)
	if "granary_roof" in cases:
		if state.calendar.cycle == timeline.deadline_cycle("granary_roof"):
			var roof_warning := "Последний период для решения о протечке. Под угрозой и мешки, и бумаги зимнего обоза."
			priorities.push_front(roof_warning)
			urgent_steps.append(roof_warning)
			notes.append(roof_warning)
		else:
			var wet_granary := "В старом амбаре вода добралась до мешков. Там же хранятся накладные зимнего обоза."
			priorities.append(wet_granary)
			followups.append(wet_granary)
	var relief := LOWLAND_RELIEF.tracking(state)
	var relief_status := str(relief.get("status", ""))
	if not relief_status.is_empty() and (relief_status != before.get("relief_status") or relief.get("stage") == "credit"):
		if state.calendar.cycle == LOWLAND_RELIEF.FIRST_PERIOD and LOWLAND_RELIEF.first_stop_pending(state):
			var relief_visit := "Новую доставку в дальние деревни можно обсудить с Мартой в амбарах."
			priorities.append(relief_visit)
			followups.append(relief_visit)
		else:
			priorities.append(relief_status)
			if relief.get("stage") in ["weigh", "choose", "credit", "receipt"]:
				followups.append(relief_status)
	var payment_deadline := LOWLAND_RELIEF.payment_deadline(state)
	if not payment_deadline.is_empty() and payment_deadline != before.get("payment_deadline", ""):
		var debt := "Вардан ждёт %d монет до %s включительно. Расчёт во дворе послов." % [LOWLAND_RELIEF.REPAYMENT, payment_deadline]
		priorities.append(debt)
		urgent_steps.append(debt)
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
		if last_day:
			urgent_steps.push_front(tip)
		else:
			followups.push_front(tip)
	elif winter.get("stage") == "waiting":
		var tip := "Самуил согласился прийти в храм. Встреча — %s." % winter["meeting_date"]
		notes.append(tip)
		priorities.append(tip)
	elif winter.get("stage") == "unavailable" and before.get("winter_stage") != "unavailable":
		var tip := str(winter["status"])
		notes.append(tip)
		priorities.append(tip)
	if roof_record.get("choice") == "neglected" and int(roof_record.get("cycle", 0)) == state.calendar.cycle:
		var damage := "Крыша амбара обвалилась. Намокшее зерно списали. Накладную зимнего обоза не вынесли."
		priorities.push_front(damage)
		decision_results.append(damage)
	elif roof_record.get("followup_applied", false) and not before.get("roof_followup_applied", false):
		var damage := "После нового дождя пришлось списать намокшее зерно. Спасённая накладная у Марека."
		if state.facts.get("granary_roof") != "water_damage":
			damage = "Зерно перенесли в сухое крыло амбара до нового дождя. Спасённая накладная у Марека."
		priorities.insert(1 if samuil_audience or samuil_search else 0, damage)
		decision_results.append(damage)
	var witness_record: Dictionary = timeline.resolved.get(WINTER_CONVOY.WITNESS_EVENT, {})
	if witness_record.get("choice") == "neglected" and int(witness_record.get("cycle", 0)) == state.calendar.cycle:
		var departure := "Самуил уехал. Накладная зимнего обоза у Марека, показаний возчика в деле нет."
		priorities.push_front(departure)
		decision_results.append(departure)
	var custody := _grain_custody_update(state, str(before.get("grain_custody", "")))
	if not custody.is_empty():
		priorities.append(custody)
		decision_results.append(custody)
	var grain_settlement := _grain_settlement_update(state)
	if not grain_settlement.is_empty():
		priorities.append(grain_settlement)
		notes.append(grain_settlement)
		decision_results.append(grain_settlement)
	var family_record: Dictionary = timeline.resolved.get("family_warning", {})
	if family_record.get("choice") == "neglected" and int(family_record.get("cycle", 0)) == state.calendar.cycle:
		var moved_family := "Адела увезла детей, не дождавшись распоряжения об охране. Ладе оставила записку."
		priorities.push_front(moved_family)
		decision_results.push_front(moved_family)
	var household := WITNESS_HOUSEHOLD.tracking(state)
	var household_status := str(household.get("status", ""))
	var household_changed: bool = not household_status.is_empty() and household_status != before.get("household_status", "")
	if household_changed:
		notes.append(household_status)
	for index in range(int(before["report_count"]), timeline.reports.size()):
		var report: Dictionary = timeline.reports[index]
		notes.append("%s. %s" % [report["title"], report["text"]])
		news.append(str(report["title"]))
	var has_secretary_case := false
	for event_id: String in cases:
		if event_id == WINTER_CONVOY.WITNESS_EVENT and not winter.is_empty():
			continue
		has_secretary_case = true
		var newly_open: bool = event_id not in before["cases"]
		var last_call := state.calendar.cycle == timeline.deadline_cycle(event_id)
		if newly_open or last_call:
			var step := _spring_case_step(state, event_id)
			if not step.is_empty():
				if event_id == "family_warning":
					next_steps.push_front(step)
				else:
					next_steps.append(step)
				if last_call:
					urgent_steps.append(step)
				if newly_open:
					var title := str(timeline.contextual_definition(state, event_id)["title"])
					notes.append("«%s». %s" % [title, step])
				else:
					notes.append(step)
				continue
		if newly_open:
			var definition := timeline.contextual_definition(state, event_id)
			var new_case := "Новое дело у секретаря — «%s»." % definition["title"]
			if CharacterConversations.STORY_EVENT_CONTACTS.has(event_id):
				new_case = "Новое дело — «%s»." % definition["title"]
			notes.append(new_case)
			if event_id != "granary_roof":
				new_cases.append(new_case)
				var contact := _case_location(state, event_id)
				followups.append("%s %s" % [new_case, contact] if not contact.is_empty() else new_case)
	var savva_visit := _savva_visit_update(state)
	if not savva_visit.is_empty():
		notes.append(savva_visit)
		next_steps.append(savva_visit)
	if household_changed:
		if household.get("stage") in ["meet", "reply"]:
			next_steps.append(household_status)
		else:
			priorities.append(household_status)
	var topics: Array[Dictionary] = state.conversations.pending_story_topics(state)
	var miron_pledge := false
	var vardan_compensation := false
	for topic: Dictionary in topics:
		if topic not in before["topics"]:
			if topic.get("case_id") == POLITICAL_BRIEF.MIRON_PLEDGE_CASE:
				if not miron_pledge:
					miron_pledge = true
					var hearing := "Мирон снова ждёт на рынке. Он хочет договориться, как принять жалобы трёх дворов, которым вы обещали слово."
					next_steps.append(hearing)
					notes.append(hearing)
			elif topic.get("case_id") == CharacterConversations.VARDAN_COMPENSATION_CASE:
				vardan_compensation = true
				notes.append("Новый разговор. %s." % topic["label"])
				var compensation := "Трое хозяев требуют возместить пропавший груз. Вардан ждёт во дворе послов."
				priorities.append(compensation)
				followups.append(compensation)
			else:
				var new_topic := "Новый разговор. %s." % topic["label"]
				notes.append(new_topic)
				new_topics.append(new_topic)
	if state.grain_crisis.stage == GrainCrisis.Stage.FINDINGS_READY and int(before["grain_stage"]) != GrainCrisis.Stage.FINDINGS_READY:
		notes.append("Расследование недостачи завершено. Итоги доступны в управлении княжескими амбарами.")
		var investigation := "В амбарах готов отчёт по выбранной вами проверке недостачи."
		priorities.append(investigation)
		decision_results.append(investigation)
	if not income.is_empty():
		var sources := PackedStringArray()
		for label: String in income:
			if int(income[label]) != 0:
				sources.append("%s %+d" % [label, int(income[label])])
		notes.append("Месячный расчёт казны: %s." % ", ".join(sources))
	_append_work_progress(state, before, notes)
	if state.campaign_outcome.generated:
		notes.append("Первая глава завершена. Можно прочитать её итог.")
		next_steps.push_front("Первая глава завершена. Можно прочитать её итог.")
	var highlights: Array[String] = []
	for line: String in next_steps + priorities + new_cases + news + new_topics:
		if line not in highlights:
			highlights.append(line)
		if highlights.size() == MAX_HIGHLIGHTS:
			break
	var available_followups: Array[String] = []
	for line: String in urgent_steps + next_steps + followups + new_topics:
		if line not in available_followups:
			available_followups.append(line)
	return {
		"cycle": state.calendar.cycle,
		"date": state.calendar.display_date(),
		"previous_date": str(before.get("date", "")),
		"changes": changes,
		"faction_reactions": POLITICAL_BRIEF.reactions_since(state, before["faction_reaction_counts"]),
		"faction_reaction_counts": POLITICAL_BRIEF.reaction_counts(state),
		"notes": notes,
		"highlights": highlights,
		"decision_results": decision_results,
		"followups": available_followups,
		"samuil_audience": samuil_audience,
		"samuil_search": samuil_search,
		"ruta_reply": household_changed and household.get("stage") == "reply",
		"miron_pledge": miron_pledge,
		"vardan_compensation": vardan_compensation,
		"has_secretary_items": has_secretary_case or not topics.is_empty() or not timeline.unread_reports().is_empty() or state.campaign_outcome.generated,
		"dismissed": false
	}

static func _case_location(state: WorldState, event_id: String) -> String:
	var contact: Dictionary = CharacterConversations.STORY_EVENT_CONTACTS.get(event_id, {})
	if contact.is_empty():
		return ""
	var person_id := str(contact.get("person_id", ""))
	if state.conversations.case_for_story_event(person_id, state, event_id).is_empty():
		return "Дело можно открыть в канцелярии."
	var person := state.characters[person_id] as CharacterState
	var location := str(LocationCatalog.DEFINITIONS[contact["location_id"]]["title"])
	return "%s · %s." % [person.display_name, location]

static func _spring_case_step(state: WorldState, event_id: String) -> String:
	var last_period := state.calendar.cycle == state.story_timeline.deadline_cycle(event_id)
	match event_id:
		"milena_account":
			var tip := "Милена вернулась домой после допроса. Она просит отменить вечерние явки к караулу."
			if last_period:
				tip = "Последний период, чтобы ответить на просьбу Милены об отмене вечерних явок."
			return tip + _spring_contact(state, event_id, "Аглая ждёт на рынке.")
		"market_speech":
			var tip := "Мирон привёл на рынок старост. Они хотят сами рассказать, сколько зерна получили зимой."
			if last_period:
				tip = "Старосты ещё на рынке с Мироном. Это последний период, чтобы выслушать их на площади."
			if state.facts.get("miron_hearing_promised", false):
				tip += " Вы обещали дать им слово."
			return tip
		"savva_at_chapel":
			var tip := "Савва прислал записку. Он готов рассказать, кто заплатил за перевод Ильи."
			if last_period:
				tip = "Савва ждёт ответа на записку до конца этого периода. Он хочет поговорить о переводе Ильи."
			return tip + _spring_contact(state, event_id, "Записка у Луки в храме.")
		"grain_restitution":
			return "На речном складе нашли шесть мер зерна из зимнего обоза. Гаврила и мельник ждут вашего решения."
		"family_warning":
			var tip := "Всеволоду передали оттиск пропавшей печати. Нужно решить, как защитить детей."
			if last_period:
				tip = "Последний период, чтобы распорядиться об охране детей после находки оттиска в детской."
			return tip + _spring_contact(state, event_id, "Адела ждёт в семейных покоях.")
		"grain_debt_hearing":
			return "В зале городских судей решают, кому отдать опечатанные мешки. Подтвердили счёт мельника на четыре монеты за помол."
		"rural_repair":
			return "Все шесть найденных мер получил мельник. Гаврила просит для деревень три меры из амбара или первую очередь осенью."
	return ""

static func _grain_custody_update(state: WorldState, before: String) -> String:
	var custody := str(state.facts.get("grain_restitution_result", ""))
	if custody == before:
		return ""
	var text := ""
	match custody:
		"registered":
			var hearing := state.story_timeline.opening_cycle("grain_debt_hearing")
			var date := "До конца летней главы суд не успеет вынести решение."
			if hearing <= state.story_timeline.deadline_cycle("grain_debt_hearing"):
				var hearing_date := CampaignCalendar.new()
				hearing_date.load_data(state.calendar.to_data())
				while hearing_date.cycle < hearing and hearing_date.advance():
					pass
				date = "Дата слушания — %s." % hearing_date.display_date()
			return "Судебный писец опечатал шесть мер. " + date
		"delivered":
			text = "Деревни получили все шесть найденных мер. Гаврила вернулся с расписками."
		"in_reserve":
			text = "Все шесть найденных мер зачислили в общий запас. Срок выдачи деревням пока не назначен."
	if not text.is_empty() and not MILLERS_CLAIM.terms(state).is_empty():
		text += " У Марека отдельный счёт мельника за помол."
	return text

static func _grain_settlement_update(state: WorldState) -> String:
	var resolved := state.story_timeline.resolved
	var previous_cycle := state.calendar.cycle - 1
	var verdict: Dictionary = resolved.get("grain_debt_hearing", {})
	if int(verdict.get("cycle", 0)) == previous_cycle:
		match verdict.get("choice"):
			"split": return "Суд снял печать. Старостам передали три меры, мельнику ещё три в счёт помола."
			"villages": return "Старосты приняли все шесть мер. Казна заплатила мельнику четыре монеты за помол."
	var relief: Dictionary = resolved.get("rural_repair", {})
	if int(relief.get("cycle", 0)) == previous_cycle:
		match relief.get("choice"):
			"public_receipts": return "Гаврила отвёз семьям три меры из княжеского амбара. Копия ведомости вывешена у мельницы."
			"winter_credit":
				if state.story_timeline.has_autumn_grain_commitment(state):
					return "У Гаврилы грамота на первую осеннюю выдачу. Сейчас для деревень отложено %d из трёх мер." % state.story_timeline.autumn_reserved_grain(state)
	var invoice: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	if int(invoice.get("cycle", 0)) == previous_cycle:
		match invoice.get("status"):
			"paid": return "Мельник получил четыре монеты за помол. Марек закрыл счёт."
			"grain_settlement": return "Мельник принял три меры из общего запаса в счёт помола. Марек закрыл счёт."
			"autumn_debt": return "Счёт мельника в четыре монеты записали к осеннему расчёту. Платёж ещё предстоит."
	return ""

static func _spring_contact(state: WorldState, event_id: String, contact_hint: String) -> String:
	var contact: Dictionary = CharacterConversations.STORY_EVENT_CONTACTS.get(event_id, {})
	var person_id := str(contact.get("person_id", ""))
	if state.conversations.case_for_story_event(person_id, state, event_id).is_empty():
		return " Дело можно открыть в канцелярии."
	return " " + contact_hint

static func _savva_visit_update(state: WorldState) -> String:
	var meeting: Dictionary = state.story_timeline.resolved.get("savva_at_chapel", {})
	if int(meeting.get("cycle", 0)) + 1 != state.calendar.cycle or "savva" not in state.conversations.people_at("temple", state):
		return ""
	if "hear_witness" not in state.conversations.available_options("savva", state):
		return ""
	match meeting.get("choice"):
		"meet":
			return "Савве перевязали рану. Он уже может говорить и ждёт в келье при храме."
		"safe_passage":
			return "Савва пришёл сам после обещания безопасного допроса. Сейчас он в келье при храме."
	return ""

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
