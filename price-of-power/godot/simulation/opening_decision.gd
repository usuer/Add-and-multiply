class_name OpeningDecision
extends Resource

enum Status { WAITING, READY, RESOLVED }

const FUNERAL_PLANS: Dictionary = {
	"modest": {"title": "Провести похороны в кругу семьи", "description": "Через два дня родные и ближайшие слуги отца соберутся в храме на похороны. Остальным семьям Марек сообщит о погребении.", "cost": 4},
	"solemn": {"title": "Похороны с шествием через Арден", "description": "Через три дня слуги пронесут гроб по городу до храма. Жители смогут присоединиться к шествию. После службы вы примете знатных гостей.", "cost": 10},
	"grand": {"title": "Большое прощание с гостями из всех областей", "description": "Похороны состоятся через пять дней, чтобы гости из областей успели приехать. Марек устроит им ночлег. После службы они присягнут вам как новому князю.", "cost": 18}
}

const GRAIN_RESPONSES: Dictionary = {
	"partial": {"title": "Отправить восемь мер ближайшим деревням", "description": "Зерно из ваших амбаров доставят в следующем периоде. Дальним деревням понадобится ещё один обоз.", "grain": 8, "gold": 0},
	"full": {"title": "Отправить большой обоз под охраной", "description": "Возчики доставят зерно из ваших амбаров ближним и дальним деревням в следующем периоде. Оплата нужна для возчиков и караула.", "grain": 18, "gold": 2},
	"purchase": {"title": "Заказать зерно у купцов из Сарна", "description": "Купцы берут плату сейчас и привезут зерно через два периода. Запас в ваших амбарах сохранится.", "grain": 0, "gold": 14},
	"defer": {"title": "Отложить выдачу и сверить записи", "description": "Старосты пока уедут без зерна. В следующем периоде можно обсудить отдельную доставку с Мартой в амбарах.", "grain": 0, "gold": 0}
}

const NOBILITY_REACTIONS := {
	"modest": "Два вассала попросили Марека объяснить, почему их не позвали на службу. Один оставил у храма поминальную свечу и уехал.",
	"solemn": "После шествия вассалы сели за поминальный стол. Двое, которые с весны не разговаривали, вместе подняли чаши за отца.",
	"grand": "Гости из дальних областей остались на присягу. Один попросил гонца передать домой, что новый князь принял его лично."
}
const RURAL_REACTIONS := {
	"partial": "Старосты ближних деревень пошли готовить место для выдачи. Дальний староста спросил Ладу, что сказать дома.",
	"full": "Старосты договорились, где встретят подводы. За дальними деревнями закрепили место у последней остановки обоза.",
	"purchase": "Старосты унесли грамоту об оплате. Один спросил Марека, к кому идти, если купцы опоздают.",
	"defer": "Старосты ушли без зерна. Один оставил Мареку расписку за зимний обоз и попросил сообщить, что выяснится."
}
const FAMILY_REACTIONS := {
	"modest": "Адела осталась рядом с Всеволодом до конца службы. У выхода попросила, чтобы дети могли побыть с вами без гостей.",
	"solemn": "Адела привела детей к поминальному столу, пока вассалы ещё ждали. «Они хотели посидеть рядом с тобой. Мы займём всего минуту».",
	"grand": "Распорядитель отдал места у алтаря старшим вассалам. Адела отвела детей на заднюю скамью. «В следующий раз сам скажи ему, что дети сидят с нами».",
	"family_funds": "Адела получила от казначея расписку на семейные деньги. О расходе вы с ней ещё не говорили."
}

@export var status: Status = Status.WAITING
@export var funeral_plan: String = ""
@export var grain_response: String = ""
@export var funding_source: String = "state"
@export var resolved_cycle: int = 0
@export var observed_outcome: String = ""
@export var reaction_snapshot: Array[String] = []

func choose_funeral(plan_id: String) -> bool:
	if status == Status.RESOLVED or not FUNERAL_PLANS.has(plan_id):
		return false
	funeral_plan = plan_id
	_update_readiness()
	return true

func choose_grain(response_id: String) -> bool:
	if status == Status.RESOLVED or not GRAIN_RESPONSES.has(response_id):
		return false
	grain_response = response_id
	_update_readiness()
	return true

func choose_funding(source: String) -> bool:
	if status == Status.RESOLVED or source not in ["state", "family"]:
		return false
	funding_source = source
	return true

func required_gold() -> int:
	if not FUNERAL_PLANS.has(funeral_plan) or not GRAIN_RESPONSES.has(grain_response):
		return 0
	return int(FUNERAL_PLANS[funeral_plan]["cost"]) + int(GRAIN_RESPONSES[grain_response]["gold"])

func required_grain() -> int:
	if not GRAIN_RESPONSES.has(grain_response):
		return 0
	return int(GRAIN_RESPONSES[grain_response]["grain"])

func can_resolve(state: WorldState) -> bool:
	if status != Status.READY or not state.can_govern():
		return false
	var available_gold := state.state_treasury if funding_source == "state" else state.family_treasury
	return available_gold >= required_gold() and int(state.resources.get("grain", 0)) >= required_grain()

func resolve(state: WorldState) -> bool:
	if not can_resolve(state):
		return false
	var gold := required_gold()
	if funding_source == "state":
		state.state_treasury -= gold
	else:
		state.family_treasury -= gold
	state.resources["grain"] = int(state.resources.get("grain", 0)) - required_grain()
	status = Status.RESOLVED
	resolved_cycle = state.calendar.cycle
	observed_outcome = _build_outcome()
	state.facts["father_funeral_completed"] = true
	state.facts["grain_response"] = grain_response
	state.facts["opening_grain_dispatch"] = {
		"partial": "in_transit", "full": "in_transit", "purchase": "contracted", "defer": "withheld"
	}[grain_response]
	state.facts["funeral_plan"] = funeral_plan
	state.add_fatigue(5)
	_apply_social_consequences(state)
	reaction_snapshot = _opening_reactions()
	state.opening_followup.prepare(self)
	state.consequence_log.append({
		"cycle": resolved_cycle,
		"kind": "opening_decision_resolved",
		"funeral": funeral_plan,
		"grain": grain_response,
		"funding": funding_source
	})
	return true

func _apply_social_consequences(state: WorldState) -> void:
	var cycle := state.calendar.cycle
	var spouse: CharacterState = state.characters["spouse"]
	var sister: CharacterState = state.characters["sister"]
	var nobility: FactionState = state.factions["nobility"]
	var clergy: FactionState = state.factions["clergy"]
	var rural: FactionState = state.factions["rural"]
	match funeral_plan:
		"modest":
			nobility.react(cycle, -4, NOBILITY_REACTIONS[funeral_plan])
			clergy.react(cycle, -1, "Служба прошла в малом храме. По старому обычаю настоятель ожидал, что позовут и другие приходы.")
			spouse.remember(cycle, "father_funeral", FAMILY_REACTIONS[funeral_plan], {"respect": 1})
		"solemn":
			nobility.react(cycle, 3, NOBILITY_REACTIONS[funeral_plan])
			clergy.react(cycle, 3, "Из соседних приходов успели прийти к городскому шествию. После службы настоятель оставил храм открытым для жителей.")
			spouse.remember(cycle, "father_funeral", FAMILY_REACTIONS[funeral_plan], {"affection": 2, "respect": 2})
		"grand":
			nobility.react(cycle, 7, NOBILITY_REACTIONS[funeral_plan])
			clergy.react(cycle, 5, "От каждого прихода принесли по свече. Настоятель отвёл гостям скамьи возле алтаря.")
			spouse.remember(cycle, "father_funeral", FAMILY_REACTIONS[funeral_plan], {"respect": 4})
	match grain_response:
		"partial": rural.react(cycle, 3, RURAL_REACTIONS[grain_response])
		"full": rural.react(cycle, 8, RURAL_REACTIONS[grain_response])
		"purchase": rural.react(cycle, 6, RURAL_REACTIONS[grain_response])
		"defer": rural.react(cycle, -6, RURAL_REACTIONS[grain_response])
	if grain_response in ["partial", "full", "purchase"]:
		sister.remember(cycle, "grain_relief", "Старосты получили от вас ответ о помощи. Лада взялась сверить выдачу с ними.", {"trust": 3})
	else:
		sister.remember(cycle, "grain_relief", "Лада проводила старост до ворот. Вы отправили их ждать проверки без нового зерна.", {"trust": -3, "resentment": 2})
	if funding_source == "family":
		spouse.remember(cycle, "family_funds", FAMILY_REACTIONS["family_funds"], {"trust": -2, "resentment": 2})
	state.facts["opening_social_consequences_applied"] = true

func observed_reactions(_state: WorldState) -> Array[String]:
	if status != Status.RESOLVED:
		return []
	return reaction_snapshot.duplicate()

func _opening_reactions() -> Array[String]:
	var family_key := "family_funds" if funding_source == "family" else funeral_plan
	return [str(NOBILITY_REACTIONS[funeral_plan]), str(RURAL_REACTIONS[grain_response]), str(FAMILY_REACTIONS[family_key])]

func _build_outcome() -> String:
	var funeral_text := str(FUNERAL_PLANS[funeral_plan]["title"])
	var source_text := "государственной казны" if funding_source == "state" else "семейного сундука"
	var delivery := ""
	match grain_response:
		"partial":
			delivery = "Марта отмерила %d мер зерна для ближайших деревень. Телеги прибудут в следующем периоде. Если решите отправить ещё один обоз для дальних деревень, со следующего периода вас ждёт Марта в амбарах." % required_grain()
		"full":
			delivery = "Марта отмерила %d мер зерна для ближних и дальних деревень. Возчики и караул получили оплату. Телеги прибудут в следующем периоде." % required_grain()
		"purchase":
			delivery = "Купцы из Сарна получили плату. Старосты забрали грамоту и ждут обоз через два периода."
		"defer":
			delivery = "Старосты ушли без нового обоза. Марек начал сверять зимние записи. Если решите помочь до конца проверки, со следующего периода можно обсудить доставку с Мартой в амбарах."
	return "Распоряжение о похоронах — «%s». Расходы оплатили из %s.\n%s" % [funeral_text, source_text, delivery]

func _update_readiness() -> void:
	status = Status.READY if not funeral_plan.is_empty() and not grain_response.is_empty() else Status.WAITING

func to_data() -> Dictionary:
	return {
		"status": int(status), "funeral_plan": funeral_plan,
		"grain_response": grain_response, "funding_source": funding_source,
		"resolved_cycle": resolved_cycle, "observed_outcome": observed_outcome,
		"reaction_snapshot": reaction_snapshot.duplicate()
	}

func load_data(data: Dictionary) -> void:
	status = clampi(int(data.get("status", 0)), 0, Status.size() - 1) as Status
	funeral_plan = str(data.get("funeral_plan", ""))
	grain_response = str(data.get("grain_response", ""))
	funding_source = str(data.get("funding_source", "state"))
	resolved_cycle = maxi(0, int(data.get("resolved_cycle", 0)))
	observed_outcome = str(data.get("observed_outcome", ""))
	reaction_snapshot.assign(data.get("reaction_snapshot", []))
	if status == Status.RESOLVED and reaction_snapshot.is_empty() and FUNERAL_PLANS.has(funeral_plan) and GRAIN_RESPONSES.has(grain_response):
		reaction_snapshot = _opening_reactions()
		observed_outcome = _build_outcome()

