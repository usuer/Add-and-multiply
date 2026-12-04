class_name OpeningDecision
extends Resource

enum Status { WAITING, READY, RESOLVED }

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")

const FUNERAL_PLANS: Dictionary = {
	"modest": {"title": "Провести похороны в кругу семьи", "description": "Лука проведёт службу через два дня. В храм позовут родных и ближайших слуг отца. Вассалам Марек передаст весть о погребении.", "cost": 4},
	"solemn": {"title": "Похороны с шествием через Арден", "description": "Через три дня гроб пронесут через площадь до храма. Горожане смогут проводить отца, а после службы вы примете вассалов за поминальным столом.", "cost": 10},
	"grand": {"title": "Большое прощание с гостями из всех областей", "description": "Лука назначит службу через пять дней, чтобы гости успели приехать из областей. Марек найдёт им ночлег. После службы они придут в замок на присягу.", "cost": 18}
}

const GRAIN_RESPONSES: Dictionary = {
	"partial": {"title": "Отправить восемь мер ближайшим деревням", "description": "Марта отправит зерно из княжеских амбаров. Старосты ждут телеги в следующем периоде, примерно через десять дней. Дальним деревням понадобится свой обоз.", "grain": 8, "gold": 0},
	"full": {"title": "Отправить большой обоз под охраной", "description": "Марта выделит зерно для ближних и дальних деревень. Монеты пойдут возчикам и караулу. Обоз ждут в следующем периоде, примерно через десять дней.", "grain": 18, "gold": 2},
	"purchase": {"title": "Заказать зерно у купцов из Сарна", "description": "Купцам заплатят вперёд. Они обещают привезти своё зерно через два периода, примерно через двадцать дней. Княжеский запас останется в амбаре.", "grain": 0, "gold": 14},
	"defer": {"title": "Отложить выдачу и сверить записи", "description": "Старосты уедут ждать ответа без нового обоза. Марек поднимет записи о зимней выдаче. С начала следующего периода можно договариваться с Мартой о доставке.", "grain": 0, "gold": 0}
}

const NOBILITY_REACTIONS := {
	"modest": "Двое вассалов узнали, что их не позвали на службу, и попросили Марека назначить встречу после погребения.",
	"solemn": "Вассалы спрашивают Марека, кто сядет за поминальный стол. Двое старых сослуживцев отца попросили оставить им места рядом с Радомиром.",
	"grand": "Старшие вассалы передали Мареку имена тех, кто может приехать из дальних домов. Они хотят привести своих людей прямо на присягу."
}
const RURAL_REACTIONS := {
	"partial": "Старосты ближних деревень пошли готовить место для выдачи. Дальний староста спросил Ладу, что сказать дома.",
	"full": "Старосты договорились, где встретят подводы. За дальними деревнями закрепили место у последней остановки обоза.",
	"purchase": "Старосты унесли грамоту об оплате. Один спросил Марека, к кому идти, если купцы опоздают.",
	"defer": "Старосты ушли без зерна. Один оставил Мареку расписку за зимний обоз и попросил сообщить, что выяснится."
}
const FAMILY_REACTIONS := {
	"modest": "Адела просит оставить немного времени после службы. «Дети спрашивают, когда смогут побыть с тобой без гостей».",
	"solemn": "Адела спрашивает, смогут ли дети идти рядом с вами. «У площади будет толпа. Скажи им заранее, за чью руку держаться».",
	"grand": "Адела увидела список гостей. «Покажи распорядителю, где будут сидеть дети. На службе я сама спорить с ним не стану».",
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
			clergy.react(cycle, -1, "Лука отвёл под службу малый храм. Настоятель ожидал, что по старому обычаю позовут и другие приходы.")
			spouse.remember(cycle, "father_funeral", FAMILY_REACTIONS[funeral_plan], {"respect": 1})
		"solemn":
			nobility.react(cycle, 3, NOBILITY_REACTIONS[funeral_plan])
			clergy.react(cycle, 3, "Соседние приходы узнали о шествии. Настоятель оставит храм открытым для горожан после службы.")
			spouse.remember(cycle, "father_funeral", FAMILY_REACTIONS[funeral_plan], {"affection": 2, "respect": 2})
		"grand":
			nobility.react(cycle, 7, NOBILITY_REACTIONS[funeral_plan])
			clergy.react(cycle, 5, "Настоятель отвёл гостям из областей скамьи возле алтаря. Приходы смогут прислать людей со своими свечами.")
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
	var funeral := ""
	match funeral_plan:
		"modest": funeral = "Луке поручили провести службу через два дня. Марек велел позвать родных и ближайших слуг отца."
		"solemn": funeral = "Луке передали распоряжение о службе через три дня. Марек поручил глашатаю объявить, где пройдёт шествие."
		"grand": funeral = "Луке велели назначить службу через пять дней. Марек поручил найти ночлег гостям из областей и позвать их в замок на присягу."
	var source := "государственной казны" if funding_source == "state" else "семейного сундука"
	var paid := RESOURCE_PRICE.caption({"gold": required_gold()})
	var delivery := ""
	match grain_response:
		"partial":
			delivery = "Марта выделила восемь мер для ближних деревень. Старостам назвали срок примерно в десять дней. В следующем периоде она покажет, что можно выдать на отдельный обоз для дальних деревень."
		"full":
			delivery = "Марта выделила восемнадцать мер для ближних и дальних деревень. Возчики получили плату за подводы и караул. Обоз ждут в следующем периоде, примерно через десять дней."
		"purchase":
			delivery = "Купцы из Сарна получили плату. Старосты забрали грамоту и ждут обоз через два периода, примерно через двадцать дней. Местный запас остался в амбаре."
		"defer":
			delivery = "Старосты ушли без нового обоза. Марек начал сверять зимние записи. Если решите помочь до конца проверки, со следующего периода можно обсудить доставку с Мартой в амбарах."
	return "%s\nРасход из %s — %s.\n%s" % [funeral, source, paid, delivery]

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
	if status == Status.RESOLVED and FUNERAL_PLANS.has(funeral_plan) and GRAIN_RESPONSES.has(grain_response):
		if reaction_snapshot.is_empty():
			reaction_snapshot = _opening_reactions()
		if observed_outcome.is_empty():
			observed_outcome = _build_outcome()

