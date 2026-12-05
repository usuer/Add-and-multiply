extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const WINTER_ROUND := preload("res://simulation/december_gate.gd")
const WINTER_ROAD := preload("res://simulation/november_winter_road.gd")
const CASE_ID := "night_toll"
const FACT := "december_night_toll"
const TITLE := "Монета у речных ворот"
const CLERK_COST := 1

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var round: Dictionary = state.facts.get(WINTER_ROUND.FACT, {})
	if not round.get("finished", false) or not round.get("toll_reported", false) or state.facts.has(FACT):
		return {}
	var claim := int(round.get("toll_amount", 0))
	if claim != 1:
		return {}
	return {
		"title": TITLE,
		"context": _context(state, round, visited),
		"options": {
			"public_hearing": _option("Устроить открытый разбор и вернуть женщине монету", CLERK_COST + claim, state.state_treasury),
			"suspend_fee": _option("Запретить брать деньги за проход и оставить жалобу у писаря"),
			"contract_escort": _option("Оставить проход бесплатным. Проводника нанимать отдельно по желанию")
		}
	}

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var option: Dictionary = terms(state, visited).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var round: Dictionary = state.facts[WINTER_ROUND.FACT]
	var claim := int(round["toll_amount"])
	var cost := int(option["gold"])
	var has_slip := _has_slip(round, visited)
	var receipt := {
		"choice": choice_id,
		"rule": "",
		"road_access": _road_access(state),
		"evidence": "payer_slip" if has_slip else "verbal_claim",
		"claim_amount": claim,
		"refund": 0,
		"gold_spent": cost,
		"claim_open": true,
		"finding": "unverified",
		"written_review": false
	}
	var result := ""
	match choice_id:
		"public_hearing":
			receipt.merge({"rule": "free_public", "refund": claim, "claim_open": false,
				"finding": "no_order", "written_review": true}, true)
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Двор возместил плату за проход и вывесил решение при старостах.")
			_react(state, "military", -1, "Начальнику смены пришлось показать книгу при старостах и ответить на вопросы о проходе.")
			result = "При старостах сверили книгу ворот с княжеским распоряжением. Разрешения брать деньги за открытие ворот в них нет."
			if has_slip:
				result += " Записку приложили. В ней есть сумма, а кто получил монету, по ней установить не удалось."
			else:
				result += " Писарь записал рассказ женщины. Кто взял деньги, пока неизвестно."
			result += "\n\nКазна вернула женщине монету, а писарь вывесил копию решения у ворот. «За открытие не платят. Если попросят, покажите на этот лист»."
		"suspend_fee":
			receipt["rule"] = "fee_suspended"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, "Караулу запретили брать деньги за проход. Заявление о прежней плате осталось у писаря.")
			_react(state, "military", 1, "Караул получил прямой приказ проверять проход по часам и не брать монет.")
			result = "Сменщик объяснил людям у ворот, что в часы прохода денег брать нельзя. Прежние часы оставили. Марек принял жалобу и попросил женщину назвать тех, кто стоял рядом. «Монету я пока не верну. Сначала надо найти того, кто её взял»."
		"contract_escort":
			receipt["rule"] = "optional_escort"
			_react(state, "guilds", 2, "Возчики сами договариваются о платном проводнике. Обычный проход через ворота бесплатный.")
			_react(state, "rural", 1, "Проводника можно нанять по желанию. Прежняя жалоба о плате за ворота ещё у писаря.")
			result = "Староста свёл возчиков с проводником у спуска. «Плачу, чтобы помог довести телегу. Ключей у тебя нет», — оговорил один из них. У ворот за проход денег не берут. Марек оставил жалобу женщины в деле."
	state.state_treasury -= cost
	state.facts[FACT] = receipt
	return result

static func closing_scene(state: WorldState) -> String:
	var receipt: Dictionary = state.facts.get(FACT, {})
	match str(receipt.get("rule", "")):
		"free_public":
			return "У речных ворот женщина показывает знакомым лист с решением. Сменщик видит, как один из них достаёт кошель. «Убери. За засов у нас монет не берут»."
		"fee_suspended":
			return "Перед звоном караульный отодвигает засов, а женщина ждёт Марека у стены. «Со мной тогда стояла соседка. Завтра приведу её, коли вам нужен ещё один человек»."
		"optional_escort":
			return "Возчики зовут проводника к скользким ступеням. Женщина, которая идёт своим ходом, останавливается у ворот. Сменщик кивает на проход. «Проходи. С ним сами сговорились, ему и платят»."
	return ""

static func _context(state: WorldState, round: Dictionary, visited: bool) -> String:
	var text := "Заречная жительница пришла к Мареку. «У ворот велели отдать монету старшине за фонарь. Я думала, иначе лекарку не пропустят». Начальник смены хмурится. «Мои люди за засов денег не берут. Какой старшина?» Женщина мотает головой. «В темноте не разглядела»."
	match _road_access(state):
		"late_service":
			text += " На прошлую неделю казна наняла двух дорожников. Им поручили обходить спуск и после последней смены."
		"until_bell":
			text += " По ноябрьскому распоряжению смены от двух берегов расчищали дорогу до звона. Проводника на поздние часы не назначали."
		"daylight":
			text += " В первую неделю караул чистил спуск к рассвету. Ночью он выходил по вызову на срочную помощь."
	if _has_slip(round, visited):
		text += " Лука сохранил её записку с суммой и пометой «за фонарь». Подписи получателя на ней нет."
	else:
		text += " У Марека пока только её заявление."
	text += "\n\nНа открытый разбор и копию решения нужна монета. Вторую можно вернуть женщине из казны. Можно сразу запретить сбор и оставить жалобу у писаря. Возчики предлагают нанимать проводника за отдельную плату по желанию."
	return text

static func _has_slip(round: Dictionary, visited: bool) -> bool:
	return visited and bool(round.get("toll_note_seen", false))

static func _road_access(state: WorldState) -> String:
	var road: Dictionary = state.facts.get(WINTER_ROAD.FACT, {})
	return str(road.get("access", ""))

static func _option(title: String, gold: int = 0, treasury: int = 0) -> Dictionary:
	var cost := {"gold": gold}
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "gold": gold
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
