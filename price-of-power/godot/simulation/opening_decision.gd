class_name OpeningDecision
extends Resource

enum Status { WAITING, READY, RESOLVED }

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")

const FUNERAL_PLANS: Dictionary = {
	"modest": {"title": "Провести похороны в кругу семьи", "description": "Через два дня Лука проведёт службу для родных и старых слуг отца. Марек сообщит вассалам, когда им можно будет прийти к могиле.", "cost": 4},
	"solemn": {"title": "Похороны с шествием через Арден", "description": "Через три дня гроб пронесут через площадь. Горожане смогут присоединиться к шествию. После погребения вы примете вассалов за поминальным столом.", "cost": 10},
	"grand": {"title": "Большое прощание с гостями из всех областей", "description": "Гости из дальних областей успеют приехать к службе через пять дней. Нужен ночлег для гостей. После погребения они принесут вам присягу в замке.", "cost": 18}
}

const GRAIN_RESPONSES: Dictionary = {
	"partial": {"title": "Отправить восемь мер ближайшим деревням", "description": "Марта выделит зерно из княжеского запаса. Доставка в ближние деревни займёт один период. Для дальних понадобится ещё один обоз.", "grain": 8, "gold": 0},
	"full": {"title": "Отправить большой обоз под охраной", "description": "За один период зерно довезут до ближних и дальних деревень. Из амбара уйдёт 18 мер. Монеты пойдут возчикам и караулу.", "grain": 18, "gold": 2},
	"purchase": {"title": "Заказать зерно у купцов из Сарна", "description": "Купцы берут плату вперёд и везут зерно два периода. Запас в княжеском амбаре сохранится, деревни будут ждать дольше.", "grain": 0, "gold": 14},
	"defer": {"title": "Отложить выдачу и сверить записи", "description": "Марек поднимет бумаги о зимнем обозе. Нового зерна старостам пока не обещают. В следующем периоде можно вернуться к доставке через Марту.", "grain": 0, "gold": 0}
}

const NOBILITY_REACTIONS := {
	"modest": "Два вассала попросили о встрече после погребения. Один сказал Мареку: «Службу трогать не будем. Я хочу понять, кому теперь отчитываюсь за переправу».",
	"solemn": "Двое старых сослуживцев отца попросили посадить их к Радомиру за поминальным столом. Им есть что вспомнить.",
	"grand": "Старшие вассалы прислали список людей, которых хотят привести на присягу. Марек проверяет, кто в списке служит двору, а кто приехал от своего господина."
}
const RURAL_REACTIONS := {
	"partial": "Старосты ближних деревень готовят место к выдаче. Гаврила спрашивает Ладу: «А дальним что сказать? Пусть ещё подождут?»",
	"full": "Старосты поделили места в обозе. Гаврила поедет к последней остановке и сам проследит, чтобы мешки для дальних не сняли раньше.",
	"purchase": "Старосты унесли грамоту об оплате. Один спросил Марека: «Если купцы опоздают, мне к вам или к ним?»",
	"defer": "Старосты ушли без нового обоза. Гаврила оставил адрес, по которому его найдёт гонец с ответом."
}
const FAMILY_REACTIONS := {
	"modest": "Адела просит не торопить детей на службе. «Милица хочет зажечь свечу сама. Дай ей время, если не получится с первого раза».",
	"solemn": "Адела заранее спрашивает, где в шествии будет семья. «На площади будет толпа. Хочу показать детям, за чью руку держаться».",
	"grand": "Адела увидела список гостей. «Говорят, первая скамья теперь для старших. Скажи мне до службы, куда посадить детей».",
	"family_funds": "Адела получила от казначея запись о расходе семейных денег. Она хочет сверить, какие деньги у семьи остались на дом и детей."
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
		"modest": funeral = "Вы поручили Луке провести семейную службу через два дня и сообщили вассалам день погребения."
		"solemn": funeral = "Вы назначили службу через три дня и велели объявить горожанам маршрут шествия."
		"grand": funeral = "Вы назначили службу через пять дней. Мареку поручили разместить гостей из областей и устроить их присягу в замке."
	var source := "государственной казны" if funding_source == "state" else "семейного сундука"
	var paid := RESOURCE_PRICE.caption({"gold": required_gold()})
	var delivery := ""
	match grain_response:
		"partial":
			delivery = "Марта выделила восемь мер нового зерна для ближних деревень. Старосты ждут доставку к началу следующего периода. Тогда у Марты можно обсудить отдельный обоз для дальних."
		"full":
			delivery = "Марта выделила восемнадцать мер нового зерна для ближних и дальних деревень. Подводы и караул оплачены. Обоз в пути до следующего периода."
		"purchase":
			delivery = "Купцы из Сарна получили плату, старосты забрали копию договора. Купеческий обоз ждут через два периода. Княжеский запас остался в амбаре."
		"defer":
			delivery = "Новый обоз не отправили. Марек начал сверку зимних записей. С начала следующего периода Марта в амбарах сможет помочь с доставкой, даже если проверка ещё идёт."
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

