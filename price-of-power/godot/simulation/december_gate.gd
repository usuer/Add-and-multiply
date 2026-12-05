extends RefCounted

const NOVEMBER_ROAD := preload("res://simulation/november_winter_road.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "winter_round"
const FACT := "december_winter_round"
const TITLE := "Лекарка на другом берегу"
const HOUSEHOLDS := 4
const ESCORT_COSTS := {"late_service": 1, "until_bell": 2, "daylight": 3}

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var road: Dictionary = state.facts.get(NOVEMBER_ROAD.FACT, {})
	var access := str(road.get("access", ""))
	if road.get("through") != "first_december_week" or not ESCORT_COSTS.has(access) or state.facts.has(FACT):
		return {}
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var options := {
		"evening_escort": _option("Отправить лекарку с провожатым после звона", {"gold": ESCORT_COSTS[access]}, available),
		"warming_stop": _option("Натопить комнату у причала для приёма", {"wood": 1}, available),
		"dawn_round": _option("Поручить лекарке утренний обход вместе с дневной сменой")
	}
	if visited:
		options["parish_route"] = _option("Вести лекарку по списку Луки до вечернего звона")
	return {"title": TITLE, "context": _context(access, visited), "options": options}

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var option: Dictionary = terms(state, visited).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var road: Dictionary = state.facts[NOVEMBER_ROAD.FACT]
	var cost: Dictionary = option["cost"]
	var gold := int(cost.get("gold", 0))
	var wood := int(cost.get("wood", 0))
	var planned := 0
	var outcome := ""
	match choice_id:
		"evening_escort":
			planned = HOUSEHOLDS
			outcome = "Марек оплатил вечерний обход. Провожатый записал адреса четырёх дворов и договорился с караулом, когда пройдёт лекарка. Она сверит список, когда вернётся."
		"warming_stop":
			planned = 3
			outcome = "Сторожу выдали поленья. Он откроет комнату у причала и передаст трём дворам, к которому часу прийти. Женщине с дальнего подъёма лекарка велела пока остаться дома: по льду ей не дойти."
		"dawn_round":
			planned = 2
			outcome = "Сменщик договорился встретить лекарку на рассвете. Она пойдёт к двум ближним дворам. Остальным староста передаст, что сегодня до их улицы не дойдут."
		"parish_route":
			planned = 3
			outcome = "Лука переписал адреса в порядке обхода и обещал сам провести лекарку по знакомым дворам. К трём она успеет до звона. Дальнюю улицу оставили на следующий обход."
	state.state_treasury -= gold
	if wood > 0:
		state.resources["wood"] = int(state.resources["wood"]) - wood
	state.facts[FACT] = {
		"choice": choice_id, "road_access": road["access"], "visits_total": HOUSEHOLDS, "visits_planned": planned,
		"visits_completed": 0, "finished": false, "arrival_text": "", "toll_reported": false, "toll_amount": 0,
		"toll_note_seen": visited, "gold_spent": gold, "wood_spent": wood
	}
	return outcome

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var completed := int(order["visits_planned"])
	var text := ""
	match str(order["choice"]):
		"evening_escort":
			text = "Провожатый дождался лекарку у ворот и провёл её даже по дальнему подъёму. Вернулись после звона, как договаривались."
		"warming_stop":
			text = "Сторож разжёг печь у причала. Лекарка приняла троих в тепле. Из дальнего двора принесли записку с просьбой прийти домой."
		"dawn_round":
			text = "Дневной караульный провёл лекарку к двум ближним дворам. Когда она собралась дальше, смена уже вернулась к воротам."
		"parish_route":
			text = "Лука успел провести лекарку по трём дворам до звона. В одном доме она застала людей только потому, что он знал, в какую дверь стучать."
	text += " В книге отметили, что помощь получили %d из %d дворов." % [completed, HOUSEHOLDS]
	text += " Одна жительница попросила записать ещё и её жалобу. По её словам, после звона у ворот потребовали монету за проход."
	order["visits_completed"] = completed
	order["arrival_text"] = text
	order["toll_reported"] = true
	order["toll_amount"] = 1
	order["finished"] = true
	var recovery := 2 if completed == HOUSEHOLDS else (1 if completed == 3 else 0)
	state.public_health = mini(100, state.public_health + recovery)
	(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2 if completed == HOUSEHOLDS else 1,
		"Лекарка оказала помощь %d из %d дворов за рекой." % [completed, HOUSEHOLDS])

static func visit_text(_state: WorldState) -> String:
	return "Лука водит пальцем по трём адресам. «Здесь знаю, в какую дверь стучать. С ними управимся до звона». Потом разворачивает записку жительницы. «Она пишет, что у ворот взяли монету. Ей сказали — за фонарь. Соседи решили, что за проход. Кто именно взял деньги, она не разглядела»."

static func _context(access: String, visited: bool) -> String:
	var text := "Четыре двора за рекой ждут лекарку. «У одного подъёма лёд, — говорит она. — Если пойдём только с утренней сменой, успею в два ближних дома»."
	match access:
		"late_service":
			text += " Нанятые в ноябре дорожники расчистили подъём перед вечером. Нужна только оплата провожатому."
		"until_bell":
			text += " Старосты чистят дорогу до звона. Для вечернего обхода придётся оплатить ещё одну смену у подъёма."
		"daylight":
			text += " Дневной караул расчистил подъём к рассвету. Для вечернего обхода можно нанять людей, которые проверят его заново."
	text += "\n\nСторож у причала откроет комнату, если дать дров. Трое смогут прийти туда. Женщина с дальнего подъёма ждёт лекарку дома."
	if visited:
		text += " По списку Луки можно обойти три двора до звона."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
