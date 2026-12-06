extends RefCounted

const PAYDAY := preload("res://simulation/january_payday.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "february_quay"
const FACT := "january_market_agreement"
const TITLE := "Кому достанется место у причала"

static func terms(state: WorldState) -> Dictionary:
	var payday: Dictionary = state.facts.get(PAYDAY.FACT, {})
	if not payday.get("finished", false) or state.facts.has(FACT):
		return {}
	var advance_count := int(payday["wage_advances_paid"])
	var paid_everyone := advance_count == int(payday["wage_families_total"])
	var cost := {"gold": 2 if paid_everyone else 3}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(payday, paid_everyone),
		"options": {
			"public_scales": _option("Открывать городские весы на рассвете для всех возчиков", cost, available),
			"rebuild_landing": _option("Починить второй настил и оставить обычные часы разгрузки", {"wood": 2}, available),
			"carrier_first_slot": _option("Уступить Северину первое место в обмен на весы и оплату грузчиков")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var payday: Dictionary = state.facts[PAYDAY.FACT]
	var cost: Dictionary = option["cost"]
	var outcome := ""
	match choice_id:
		"public_scales":
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "guilds", 1, "Ранние часы у городских весов открыты и местным, и приезжим возчикам.")
			_react(state, "rural", 1, "На утренней разгрузке вес можно сверить при городском писаре.")
			outcome = "У причала вывесили время двух ранних разгрузок на первой неделе февраля. На обеих сменах городские весы будут открыты всем по очереди."
			if int(cost["gold"]) == 3:
				outcome += " Одну монету оставили у писаря на случай, если наниматель опять задержит плату за смену."
		"rebuild_landing":
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 2, "Второй настил позволит разгружать два воза сразу в обычные часы.")
			outcome = "Плотники заменили два бруса на втором настиле. До конца первой недели февраля разрешили разгружать рядом сразу два воза. Городские весы открываются в прежний час, и каждый возчик ждёт своей очереди взвесить груз."
		"carrier_first_slot":
			_react(state, "guilds", -1, "Местные возчики уступили Северину первую очередь на двух ранних разгрузках.")
			_react(state, "rural", 1, "На двух ранних разгрузках приезжий купец выставит весы, вес перепишет городской писарь.")
			outcome = "Северин взялся привезти свои весы и оплатить грузчикам две ранние смены на первой неделе февраля. Взамен его возы разгрузят первыми. Писарь запишет вес при обеих сторонах. Остальные возчики смогут встать следом."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	var wage_families := int(payday["wage_families_total"])
	var bread_repaid := int(payday.get("bread_remaining", 0))
	var advances := int(payday["wage_advances_paid"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"schedule": choice_id,
		"through": "first_february_week",
		"advance_count": advances,
		"wage_balance_families": wage_families - advances,
		"wage_families_settled": wage_families,
		"bread_repaid_at_wharf": bread_repaid,
		"wages_remaining": 0,
		"bread_remaining": 0
	}
	return _settlement(payday) + "\n\n" + outcome

static func closing_scene(state: WorldState) -> String:
	var agreement: Dictionary = state.facts.get(FACT, {})
	var scene := ""
	match str(agreement.get("schedule", "")):
		"public_scales":
			scene = "В последний вечер января писарь прибил над весами лист с часами. Ремиг прочитал его и спросил, успеет ли до торга. «Если встанешь рано, встанешь в очередь за мной», — ответил Северин."
		"rebuild_landing":
			scene = "Плотник оставил на новом настиле стружку. Ремиг поставил рядом с первым возом свою телегу и проверил, сможет ли развернуться. «Разъедемся. Только к весам всё равно по одному»."
		"carrier_first_slot":
			scene = "Северин принёс коромысло весов и положил на пустую чашу гирю. Грузчик смотрит, как писарь переписывает условие об оплате. «В этот раз я сначала посмотрю, что там про деньги», — говорит он."
	if scene.is_empty():
		return ""
	if int(agreement.get("bread_repaid_at_wharf", 0)) > 0:
		scene += "\n\nПекарь зачеркнул оставшиеся записи о хлебе в долг. Все три семьи получили причитавшееся за рейс."
	else:
		scene += "\n\nУ писаря есть отметка о полном расчёте за тот рейс со всеми тремя семьями."
	return scene

static func _context(payday: Dictionary, paid_everyone: bool) -> String:
	var owed := int(payday["wage_families_total"]) - int(payday["wage_advances_paid"])
	var text := "В среду наниматель прислал ведомость за задержанный рейс. Писарь сверяет её с записями о выданных авансах."
	match owed:
		1: text += " Свою монету ждёт ещё одна семья."
		3: text += " Три семьи всё ещё ждут плату за рейс."
	text += "\n\nСеверин, купец с верхней пристани, привёз на пробу одну телегу. «К торгу не успел. Местные уже стояли у весов. Дайте мне разгрузиться перед ними два утра на первой неделе февраля, я свои весы привезу и людям за смену заплачу». Ремиг отвечает: «За ним опять на холоде ждать будем мы»."
	text += "\n\nМожно открыть городские весы на рассвете для всей очереди или починить второй настил, чтобы разгружать сразу два воза в обычное время."
	if not paid_everyone:
		text += " Если город сам откроет весы раньше, грузчики просят оставить у писаря монету на случай задержки платы за эту смену."
	return text

static func _settlement(payday: Dictionary) -> String:
	var owed := int(payday["wage_families_total"]) - int(payday["wage_advances_paid"])
	var text: String = {
		0: "В среду писарь сверил ведомость. Все три семьи уже получили по монете авансом, и наниматель больше ничего им за рейс не должен. В книге казны три монеты остались расходом.",
		1: "Писарь сверил ведомость. Две семьи уже получили заработанное авансом, третьей выдали монету из денег нанимателя.",
		3: "Писарь выдал каждой из трёх семей по монете из денег нанимателя. Деньги за отдельные подённые работы в расчёт за рейс не вошли."
	}.get(owed, "Писарь сверил ведомость и выдал семьям остаток заработанного за рейс.")
	if int(payday.get("bread_remaining", 0)) > 0:
		text += " Те, у кого ещё оставался долг за хлеб, рассчитались с пекарем."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
