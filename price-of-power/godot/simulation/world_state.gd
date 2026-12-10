class_name WorldState
extends Resource

const CONVERSATIONS_SCRIPT := preload("res://simulation/character_conversations.gd")
const LOCATION_PEOPLE := preload("res://simulation/location_people.gd")
const PERIOD_REPORT := preload("res://simulation/period_report.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const FAMILY_CORRESPONDENCE := preload("res://simulation/family_correspondence.gd")
const COUNCIL_VERDICT := preload("res://simulation/council_verdict.gd")
const LOWLAND_RELIEF := preload("res://simulation/lowland_relief.gd")
const WITNESS_HOUSEHOLD := preload("res://simulation/witness_household.gd")

const SAVE_VERSION: int = 1
const TEXT_REVISION: int = 3
const LEGACY_NAMES := {
	"Злата": "Ярина", "Златы": "Ярины", "Злате": "Ярине", "Злату": "Ярину", "Златой": "Яриной",
	"Элина": "Адела", "Элины": "Аделы", "Элине": "Аделе", "Элину": "Аделу", "Элиной": "Аделой",
	"Анна": "Адела", "Анны": "Аделы", "Анне": "Аделе", "Анну": "Аделу", "Анной": "Аделой"
}
const CORE_CAST: Dictionary = {
	"spouse": {"name": "Княгиня Адела", "affection": 34, "respect": 28, "trust": 24, "courage": 68, "conscience": 72, "ambition": 64, "violence": 12},
	"sister": {"name": "Лада, сестра князя", "affection": 48, "respect": 16, "trust": 31, "courage": 61, "conscience": 84, "ambition": 32, "violence": 8},
	"secretary": {"name": "Марек, секретарь", "affection": 8, "respect": 42, "trust": 37, "courage": 46, "conscience": 59, "ambition": 55, "violence": 18},
	"radomir": {"name": "Радомир Седой", "affection": 5, "respect": 24, "trust": 22, "courage": 86, "conscience": 63, "ambition": 38, "violence": 61},
	"borin": {"name": "Борин Вежа", "affection": 0, "respect": 26, "trust": 11, "courage": 42, "conscience": 39, "ambition": 67, "violence": 24},
	"daren": {"name": "Дарен Клин", "affection": 0, "respect": 17, "trust": 12, "courage": 72, "conscience": 48, "ambition": 58, "violence": 54},
	"zlata": {"name": "Ярина Радич", "affection": 0, "respect": 6, "trust": 0, "courage": 65, "conscience": 57, "ambition": 82, "violence": 22},
	"miron": {"name": "Мирон Светоч", "affection": -2, "respect": 4, "trust": -6, "courage": 78, "conscience": 76, "ambition": 62, "violence": 16},
	"aglaia": {"name": "Аглая Лис", "affection": 0, "respect": 9, "trust": 0, "courage": 70, "conscience": 44, "ambition": 77, "violence": 31},
	"tikhon": {"name": "Тихон Лучин", "affection": 0, "respect": 5, "trust": 2, "courage": 35, "conscience": 79, "ambition": 48, "violence": 3},
	"vardan": {"name": "Вардан Речной", "affection": -4, "respect": 2, "trust": -14, "courage": 74, "conscience": 21, "ambition": 88, "violence": 73},
	"savva": {"name": "Савва Лунь", "affection": 0, "respect": 0, "trust": -4, "courage": 29, "conscience": 61, "ambition": 28, "violence": 7},
	"samuil": {"name": "Самуил", "affection": 0, "respect": 0, "trust": 0, "courage": 36, "conscience": 73, "ambition": 18, "violence": 5},
	"ruta": {"name": "Рута", "affection": 0, "respect": 0, "trust": 0, "courage": 47, "conscience": 76, "ambition": 34, "violence": 2},
	"heir": {"name": "Всеволод, наследник", "affection": 62, "respect": 18, "trust": 56, "courage": 40, "conscience": 70, "ambition": 35, "violence": 5},
	"daughter": {"name": "Милица, дочь князя", "affection": 68, "respect": 4, "trust": 61, "courage": 37, "conscience": 78, "ambition": 18, "violence": 2}
}

@export var seed: String = "Арден-1248"
@export var calendar: CampaignCalendar = CampaignCalendar.new()
@export var state_treasury: int = 120
@export var family_treasury: int = 45
@export var ruler_fatigue: int = 8
@export var ruler_health: int = 82
@export var incapacitated_periods: int = 0
@export var public_health: int = 64
@export var public_order: int = 58
@export var grain_crisis: GrainCrisis = GrainCrisis.new()
@export var opening_decision: OpeningDecision = OpeningDecision.new()
@export var opening_followup: OpeningFollowup = OpeningFollowup.new()
@export var story_timeline: StoryTimeline = StoryTimeline.new()
@export var conversations: Resource = CONVERSATIONS_SCRIPT.new()
@export var campaign_outcome: CampaignOutcome = CampaignOutcome.new()
@export var council: CouncilState = CouncilState.new()
@export var policies: GovernancePolicy = GovernancePolicy.new()
@export var justice: JusticeState = JusticeState.new()
@export var diplomacy: DiplomacyState = DiplomacyState.new()
@export var development: DevelopmentState = DevelopmentState.new()
@export var army: ArmyState = ArmyState.new()
@export var guide: CampaignGuide = CampaignGuide.new()
@export var technology: TechnologyState = TechnologyState.new()
@export var population: PopulationState = PopulationState.new()
@export var period_report: Dictionary = {}
@export var period_archive: Array[Dictionary] = []
@export var resources: Dictionary = {
	"grain": 82,
	"wood": 46,
	"stone": 31,
	"iron_ore": 18,
	"worked_iron": 9,
	"tools": 13,
	"weapons": 22
}
@export var facts: Dictionary = {}
@export var consequence_log: Array[Dictionary] = []
@export var characters: Dictionary = {}
@export var factions: Dictionary = {}

func _init() -> void:
	_ensure_core_cast()
	if factions.is_empty():
		factions = {
			"nobility": _make_faction("nobility", "Знать", 5),
			"guilds": _make_faction("guilds", "Городские цехи", 2),
			"clergy": _make_faction("clergy", "Духовенство", 8),
			"military": _make_faction("military", "Войско", 7),
			"rural": _make_faction("rural", "Жители областей", -3)
		}

func _ensure_core_cast() -> void:
	var cast := CORE_CAST.merged(LOCATION_PEOPLE.CAST)
	for character_id: String in cast:
		if characters.has(character_id):
			continue
		var profile: Dictionary = cast[character_id]
		var character := _make_character(character_id, str(profile["name"]), int(profile["affection"]), int(profile["respect"]), int(profile["trust"]))
		character.courage = int(profile["courage"])
		character.conscience = int(profile["conscience"])
		character.ambition = int(profile["ambition"])
		character.violence_acceptance = int(profile["violence"])
		characters[character_id] = character

func _make_character(id: String, title: String, affection_value: int, respect_value: int, trust_value: int) -> CharacterState:
	var character := CharacterState.new()
	character.character_id = id
	character.display_name = title
	character.affection = affection_value
	character.respect = respect_value
	character.trust = trust_value
	return character

func _make_faction(id: String, title: String, disposition_value: int) -> FactionState:
	var faction := FactionState.new()
	faction.faction_id = id
	faction.display_name = title
	faction.disposition = disposition_value
	return faction

func advance_period() -> bool:
	var before := PERIOD_REPORT.capture(self)
	if not calendar.advance():
		return false
	_update_ruler_condition()
	story_timeline.update(self)
	var map_reports := LOWLAND_RELIEF.update(self)
	map_reports.append_array(WITNESS_HOUSEHOLD.update(self))
	for report: Dictionary in map_reports:
		report.merge({"cycle": calendar.cycle, "read": false}, true)
		story_timeline.reports.append(report)
	COURT_AUTHORITY.update(self)
	FAMILY_CORRESPONDENCE.update(self)
	if grain_crisis.update(calendar.cycle):
		var inspection := str(facts.get("granary_inspection", ""))
		if inspection == "double_check":
			grain_crisis.findings[-1] += " Свидетели у весов Марты подтвердили разницу между двумя мерками. Для новых обозов в ведомостях теперь можно отдельно сверить вес и число мер."
		elif inspection == "daily_log":
			grain_crisis.findings[-1] += " В новом журнале Марты записан вес каждой выдачи. Для прежних обозов остались только расписки, поэтому их вес пока подтвердить нельзя."
		consequence_log.append({
			"cycle": calendar.cycle,
			"kind": "grain_findings_ready",
			"delegate": grain_crisis.delegate_id
		})
	var income: Dictionary = {}
	if calendar.period == CampaignCalendar.Period.BEGINNING:
		income = _apply_monthly_economy()
		development.advance_month(self)
		technology.advance_month(self)
		population.advance_month(self)
	if calendar.is_demo_complete():
		story_timeline.settle_north_gate(self)
		story_timeline.settle_autumn_delivery(self)
		COUNCIL_VERDICT.update(self)
		campaign_outcome.generate(self)
	consequence_log.append({
		"cycle": calendar.cycle,
		"kind": "period_advanced",
		"date": calendar.display_date()
	})
	if not period_report.is_empty():
		period_archive.append(period_report)
	period_report = PERIOD_REPORT.build(self, before, income)
	return true

func finish_story_week() -> void:
	_update_ruler_condition()

func finish_story_month(month: String) -> void:
	# August's last original period already books the September income.
	if month != "september":
		var economy_history: Dictionary = facts.get("city_economy_reports", {})
		if economy_history.has(month):
			return
		economy_history[month] = _settle_story_month_economy()
		facts["city_economy_reports"] = economy_history
	var projects := development.active_projects.keys()
	var research := technology.active_research
	development.advance_month(self)
	technology.advance_month(self)
	var report: Array[String] = []
	for project_id: String in projects:
		var title: String = DevelopmentState.PROJECTS[project_id]["title"]
		var project: Dictionary = development.active_projects.get(project_id, {})
		if project.is_empty():
			report.append("%s · завершено, уровень %d" % [title, int(development.levels[project_id])])
		elif int(project["workers"]) == 0:
			report.append("%s · %d из %d, работников нет" % [title, project["progress"], project["target"]])
		else:
			report.append("%s · %d из %d" % [title, project["progress"], project["target"]])
	if not research.is_empty():
		var definition: Dictionary = TechnologyState.TECHNOLOGIES[research]
		if technology.active_research.is_empty():
			report.append("%s · исследование завершено" % definition["title"])
		else:
			report.append("%s · %d из %d очков исследования" % [definition["title"], technology.progress, definition["cost"]])
	if not report.is_empty():
		var history: Dictionary = facts.get("city_work_reports", {})
		history[month] = report
		facts["city_work_reports"] = history

func city_work_report(month: String) -> Array:
	var history: Dictionary = facts.get("city_work_reports", {})
	return history.get(month, [])

func city_economy_report(month: String) -> Dictionary:
	var history: Dictionary = facts.get("city_economy_reports", {})
	return history.get(month, {})

func _restore_city_economy_amounts() -> void:
	# Save files represent integer amounts as floating-point JSON numbers on load.
	var history: Dictionary = facts.get("city_economy_reports", {})
	for report: Dictionary in history.values():
		for key: String in ["gold_before", "gold_after", "gold_unpaid", "grain_before", "grain_after", "grain_unissued"]:
			if report.has(key):
				report[key] = int(report[key])
		for key: String in ["gold_sources", "grain_sources"]:
			var sources: Dictionary = report.get(key, {})
			for title: String in sources:
				sources[title] = int(sources[title])

func can_start_long_term_work() -> bool:
	return not is_campaign_complete()

func is_campaign_complete() -> bool:
	var last_month: Dictionary = facts.get("january1250_chapter", {})
	return bool(last_month.get("finished", false))

func winter_grain_remaining() -> int:
	var october: Dictionary = facts.get("october1249_winter", {})
	var initial_reserve: Dictionary = facts.get("october1249_reserve", {})
	var first_winter_balance := int(october.get("winter_reserved_remaining", initial_reserve.get("winter_reserved", 0)))
	var november: Dictionary = facts.get("november1249_supply", {})
	var december: Dictionary = facts.get("december1249_bread", {})
	return maxi(0, first_winter_balance - int(november.get("winter_drawn", 0)) - int(december.get("winter_drawn", 0)))

func read_grain_report() -> bool:
	if grain_crisis.stage != GrainCrisis.Stage.FINDINGS_READY:
		return false
	grain_crisis.stage = GrainCrisis.Stage.RESOLVED
	facts["grain_report_read"] = grain_crisis.delegate_id
	consequence_log.append({"cycle": calendar.cycle, "kind": "grain_report_read", "delegate": grain_crisis.delegate_id})
	return true

func dismiss_period_report() -> void:
	if not period_report.is_empty():
		period_report["dismissed"] = true

func can_govern() -> bool:
	return incapacitated_periods <= 0 and not is_campaign_complete()

func add_fatigue(amount: int) -> void:
	ruler_fatigue = clampi(ruler_fatigue + amount, 0, 100)
	if ruler_fatigue >= 75 and not bool(facts.get("overwork_warning", false)):
		facts["overwork_warning"] = true
		story_timeline.reports.append({"cycle": calendar.cycle, "title": "Лекарь предупреждает о переутомлении", "text": "Вы слишком долго работаете без отдыха. Новые аудиенции и личные решения могут привести к болезни.", "read": false})

func _update_ruler_condition() -> void:
	if incapacitated_periods > 0:
		incapacitated_periods -= 1
		ruler_fatigue = maxi(0, ruler_fatigue - 12)
		ruler_health = mini(100, ruler_health + 3)
		if incapacitated_periods == 0:
			story_timeline.reports.append({"cycle": calendar.cycle, "title": "Князь возвращается к делам", "text": "Лекарь разрешил снова принимать решения, но советует не возвращаться сразу к прежнему темпу.", "read": false})
		return
	if ruler_fatigue >= 80:
		ruler_health = maxi(0, ruler_health - 10)
	elif ruler_fatigue >= 65:
		ruler_health = maxi(0, ruler_health - 4)
	else:
		ruler_health = mini(100, ruler_health + 1)
	ruler_fatigue = maxi(0, ruler_fatigue - 6)
	if ruler_health <= 30:
		incapacitated_periods = 2
		story_timeline.reports.append({"cycle": calendar.cycle, "title": "Князь слёг", "text": "Переутомление перешло в болезнь. Два периода новые личные решения принимать нельзя; текущие распоряжения продолжат исполняться.", "read": false})
		consequence_log.append({"cycle": calendar.cycle, "kind": "ruler_incapacitated", "periods": 2})

func assign_grain_investigation(delegate_id: String) -> bool:
	if not can_govern() or not grain_crisis.assign(delegate_id, calendar.cycle):
		return false
	consequence_log.append({
		"cycle": calendar.cycle,
		"kind": "grain_investigation_assigned",
		"delegate": delegate_id
	})
	add_fatigue(2)
	return true

func spend_state(amount: int, reason: String) -> bool:
	if not can_govern() or amount < 0 or state_treasury < amount:
		return false
	state_treasury -= amount
	consequence_log.append({"cycle": calendar.cycle, "kind": "state_spending", "amount": amount, "reason": reason})
	return true

func _monthly_gold_sources() -> Dictionary:
	var income := {
		"обычные сборы": 8,
		"работа совета": council.monthly_economy_bonus(),
		"действующие указы": policies.monthly_gold_modifier(),
		"постройки": development.monthly_gold_bonus(),
		"технологии": technology.gold_bonus()
	}
	if str(facts.get("pump_charter", "")) == "guild_license":
		income["лицензия на насос"] = 2
	return income

func _monthly_grain_sources() -> Dictionary:
	return {
		"выдача из амбаров": -5,
		"работа совета": council.monthly_grain_bonus(),
		"зернохранилища": development.monthly_grain_bonus(),
		"технологии": technology.grain_bonus()
	}

func _settle_story_month_economy() -> Dictionary:
	var gold_sources := _monthly_gold_sources()
	gold_sources["содержание двора и стражи"] = -4
	var grain_sources := {"сельский оброк": 5}
	grain_sources.merge(_monthly_grain_sources())
	var gold_before := state_treasury
	var grain_before := int(resources.get("grain", 0))
	var gold_balance := gold_before + _sum_sources(gold_sources)
	state_treasury = maxi(0, gold_balance)
	var grain_balance := grain_before + _sum_sources(grain_sources)
	resources["grain"] = maxi(0, grain_balance)
	var report := {
		"gold_before": gold_before, "gold_after": state_treasury,
		"grain_before": grain_before, "grain_after": resources["grain"],
		"gold_sources": _nonzero_sources(gold_sources), "grain_sources": _nonzero_sources(grain_sources)
	}
	if gold_balance < 0:
		report["gold_unpaid"] = -gold_balance
	if grain_balance < 0:
		report["grain_unissued"] = -grain_balance
	return report

func _sum_sources(sources: Dictionary) -> int:
	var total := 0
	for amount: int in sources.values():
		total += amount
	return total

func _nonzero_sources(sources: Dictionary) -> Dictionary:
	var result := {}
	for title: String in sources:
		if int(sources[title]) != 0:
			result[title] = sources[title]
	return result

func _apply_monthly_economy() -> Dictionary:
	var income := _monthly_gold_sources()
	var pump_health := 0
	match str(facts.get("pump_charter", "")):
		"open_plans":
			pump_health = 2
		"guild_license":
			pump_health = 1
	state_treasury += _sum_sources(income)
	resources["grain"] = maxi(0, int(resources.get("grain", 0)) + _sum_sources(_monthly_grain_sources()))
	resources["iron_ore"] = int(resources.get("iron_ore", 0)) + 3
	resources["worked_iron"] = int(resources.get("worked_iron", 0)) + 1
	resources["tools"] = int(resources.get("tools", 0)) + development.monthly_tools_bonus() + technology.tools_bonus()
	resources["weapons"] = int(resources.get("weapons", 0)) + policies.monthly_weapon_modifier()
	var base_health := public_health + policies.monthly_health_modifier() + development.monthly_health_bonus() + technology.health_bonus()
	public_health = clampi(base_health + pump_health, 0, 100)
	var charter: Dictionary = story_timeline.resolved.get("pump_charter", {})
	if pump_health > 0 and calendar.cycle <= int(charter.get("cycle", 0)) + CampaignCalendar.Period.size():
		var report := "Мастера соседних дворов сверили новые клапаны с копиями чертежа. Теперь у них есть детали для ремонта без очереди в литейной."
		if pump_health == 1:
			report = "Цеховой мастер сменил клапан у действующего насоса. Старшина внёс плату за разрешение на сборку."
		var contribution := public_health - clampi(base_health, 0, 100)
		if contribution > 0:
			report += " Вклад в здоровье жителей при расчёте +%d." % contribution
		story_timeline.reports.append({"cycle": calendar.cycle, "title": "Первый отчёт о работе насоса", "text": report, "read": false})
	public_order = clampi(public_order + policies.monthly_order_modifier(), 0, 100)
	return income

func to_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"text_revision": TEXT_REVISION,
		"seed": seed,
		"calendar": calendar.to_data(),
		"state_treasury": state_treasury,
		"family_treasury": family_treasury,
		"ruler_fatigue": ruler_fatigue,
		"ruler_health": ruler_health,
		"incapacitated_periods": incapacitated_periods,
		"public_health": public_health,
		"public_order": public_order,
		"grain_crisis": grain_crisis.to_data(),
		"opening_decision": opening_decision.to_data(),
		"opening_followup": opening_followup.to_data(),
		"story_timeline": story_timeline.to_data(),
		"conversations": conversations.to_data(),
		"campaign_outcome": campaign_outcome.to_data(),
		"council": council.to_data(),
		"policies": policies.to_data(),
		"justice": justice.to_data(),
		"diplomacy": diplomacy.to_data(),
		"development": development.to_data(),
		"army": army.to_data(),
		"guide": guide.to_data(),
		"technology": technology.to_data(),
		"population": population.to_data(),
		"period_report": period_report.duplicate(true),
		"period_archive": period_archive.duplicate(true),
		"resources": resources.duplicate(true),
		"facts": facts.duplicate(true),
		"consequence_log": consequence_log.duplicate(true),
		"characters": _resources_to_data(characters),
		"factions": _resources_to_data(factions)
	}

func _resources_to_data(source: Dictionary) -> Dictionary:
	var result: Dictionary = {}
	for id: String in source:
		result[id] = source[id].to_data()
	return result

static func from_data(data: Dictionary) -> WorldState:
	if int(data.get("text_revision", 1)) < TEXT_REVISION:
		data = _rename_saved_text(data)
	var state := WorldState.new()
	state.seed = str(data.get("seed", "Арден-1248"))
	state.calendar.load_data(data.get("calendar", {}))
	state.state_treasury = maxi(0, int(data.get("state_treasury", 120)))
	state.family_treasury = maxi(0, int(data.get("family_treasury", 45)))
	state.ruler_fatigue = clampi(int(data.get("ruler_fatigue", 8)), 0, 100)
	state.ruler_health = clampi(int(data.get("ruler_health", 82)), 0, 100)
	state.incapacitated_periods = maxi(0, int(data.get("incapacitated_periods", 0)))
	state.public_health = clampi(int(data.get("public_health", 64)), 0, 100)
	state.public_order = clampi(int(data.get("public_order", 58)), 0, 100)
	state.grain_crisis.load_data(data.get("grain_crisis", {}))
	state.opening_decision.load_data(data.get("opening_decision", {}))
	state.opening_followup.load_data(data.get("opening_followup", {}))
	state.story_timeline.load_data(data.get("story_timeline", {}))
	state.conversations.load_data(data.get("conversations", {}))
	state.council.load_data(data.get("council", {}))
	state.policies.load_data(data.get("policies", {}))
	state.justice.load_data(data.get("justice", {}))
	state.diplomacy.load_data(data.get("diplomacy", {}))
	state.development.load_data(data.get("development", {}))
	state.army.load_data(data.get("army", {}))
	state.guide.load_data(data.get("guide", {}))
	state.technology.load_data(data.get("technology", {}))
	state.population.load_data(data.get("population", {}))
	state.period_report = (data.get("period_report", {}) as Dictionary).duplicate(true)
	for report in data.get("period_archive", []):
		if report is Dictionary and report.has("cycle"):
			state.period_archive.append(report.duplicate(true))
	state.resources = (data.get("resources", {}) as Dictionary).duplicate(true)
	state.facts = (data.get("facts", {}) as Dictionary).duplicate(true)
	state._restore_city_economy_amounts()
	state.story_timeline.restore_northern_offer(state)
	state.consequence_log.assign(data.get("consequence_log", []))
	state.characters.clear()
	for id: String in (data.get("characters", {}) as Dictionary):
		state.characters[id] = CharacterState.from_data(data["characters"][id])
	state._ensure_core_cast()
	state.factions.clear()
	for id: String in (data.get("factions", {}) as Dictionary):
		state.factions[id] = FactionState.from_data(data["factions"][id])
	if state.factions.is_empty():
		state._init()
	state.campaign_outcome.load_data(data.get("campaign_outcome", {}), state)
	return state

static func _rename_saved_text(value: Variant) -> Variant:
	# Character and decision IDs keep their old values; only displayed text changes.
	if value is String:
		var renamed: String = value
		for previous: String in LEGACY_NAMES:
			renamed = renamed.replace(previous, LEGACY_NAMES[previous])
		return renamed
	if value is Dictionary:
		var replacement: Dictionary = value.duplicate()
		for key in value:
			replacement[key] = _rename_saved_text(value[key])
		return replacement
	if value is Array:
		var replacement: Array = value.duplicate()
		for index in value.size():
			replacement[index] = _rename_saved_text(value[index])
		return replacement
	return value

