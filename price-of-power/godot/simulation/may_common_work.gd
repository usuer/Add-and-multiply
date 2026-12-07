extends RefCounted

const FIELDS := preload("res://simulation/may_fields.gd")
const LAND_RIGHTS := preload("res://simulation/may_land_rights.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "may_lower_ditches"
const FACT := "may_common_work"
const TITLE := "Кто расчистит общие канавы"
const SEGMENTS_TOTAL := 2

static func terms(state: WorldState) -> Dictionary:
	var fields: Dictionary = state.facts.get(FIELDS.FACT, {})
	var land: Dictionary = state.facts.get(LAND_RIGHTS.FACT, {})
	if state.facts.has(FACT) or not fields.get("finished", false) or not land.has("rule"):
		return {}
	var available := {"gold": state.state_treasury}
	return {
		"title": TITLE,
		"context": _context(fields, land),
		"options": {
			"hire_ditch_crew": _option("Нанять землекопов на оба участка канавы", {"gold": 3}, available),
			"estate_team": _option("Принять людей из усадьбы в обмен на зачёт одной июньской смены"),
			"village_ditch_rota": _option("Расчистить верхний участок силами деревень. Нижний оставить на потом")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var fields: Dictionary = state.facts[FIELDS.FACT]
	var land: Dictionary = state.facts[LAND_RIGHTS.FACT]
	var cost: Dictionary = option["cost"]
	var operator := ""
	var cleared := SEGMENTS_TOTAL
	var estate_credit_days := 0
	var outcome := ""
	match choice_id:
		"hire_ditch_crew":
			operator = "city_workers"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Землекопам заплатили из казны. Деревни продолжили посев в своих полях.")
			outcome = "За три монеты бригада расчистила оба участка канавы. Вода ушла с колеи у межи. Гаврила прошёл туда с лопатой и вернул её работнику. «Успел бы сам, да своих сегодня с поля не отзову»."
		"estate_team":
			operator = "estate_workers"
			estate_credit_days = 1
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "nobility", 2, "Усадьба прислала землекопов. Писарь зачёл им одну июньскую смену на общей канаве.")
			_react(state, "rural", 1, "Люди из усадьбы открыли оба участка канавы к концу недели.")
			outcome = "Работники верхней усадьбы расчистили оба участка. Управитель дождался, пока староста проверит сток, и получил расписку за один день июньских работ. «Дайте копию и Гавриле, чтобы летом он меня за той же сменой не послал»."
		"village_ditch_rota":
			operator = "village_rotation"
			cleared = 1
			_react(state, "rural", 1, "Деревни вывели людей по очереди и расчистили верхний участок канавы. Нижний остаётся забитым.")
			outcome = "Деревни по очереди прислали по человеку. Верхний участок расчистили, и пешие снова идут к полям вдоль межи. Нижнюю канаву к вечеру только разметили. Возчики пока обходят мокрую колею по верхней дороге."
	state.state_treasury -= int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"operator": operator,
		"segments_cleared": cleared,
		"segments_total": SEGMENTS_TOTAL,
		"estate_credit_days": estate_credit_days,
		"fields_sown": int(fields["fields_sown"]),
		"families_settled": int(land["families_settled"])
	}
	return outcome

static func _context(fields: Dictionary, land: Dictionary) -> String:
	var text := "К этому времени засеяли %d из %d полей. После ливня грязь забила оба участка общей канавы. Вода стоит в колее у межи. Если сток открыть, пешие и возы снова смогут пройти к полям по нижней дороге." % [int(fields["fields_sown"]), int(fields["fields_total"])]
	if int(land["families_settled"]) < int(land["families_total"]):
		text += " Один двор всё ещё ждёт решения по спорной полосе. Его не включат в список работников без согласия хозяев двора."
	text += "\n\n«У меня люди сейчас в поле, — говорит староста Гаврила. — По одному выделим, верх прочистим. За низ до конца недели не ручаюсь». Городская бригада успеет расчистить оба участка за три монеты. Управитель верхней усадьбы тоже даст людей, если зачесть усадьбе одну смену в июне."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
