extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "winter_road"
const FACT := "november_winter_road"
const PATH_FACT := "november_night_path"
const TITLE := "Кто расчистит дорогу в декабре"
const CREW_COST := 3
const ENOUGH_VOLUNTEERS := 6

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var path: Dictionary = state.facts.get(PATH_FACT, {})
	if not path.get("finished", false) or state.facts.has(FACT):
		return {}
	var reached := int(path.get("people_reached", 0))
	return {
		"title": TITLE,
		"context": _context(state, path, reached, visited),
		"options": {
			"paid_crew": _option("Нанять двух дорожников на первую неделю декабря", CREW_COST, state.state_treasury),
			"shared_shifts": _option("Разделить расчистку между двумя берегами до вечернего звона", _replacement_cost(reached), state.state_treasury),
			"morning_opening": _option("Расчищать только к рассвету силами дневной смены", 0, state.state_treasury)
		}
	}

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var option: Dictionary = terms(state, visited).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var path: Dictionary = state.facts[PATH_FACT]
	var gold := int(option["gold"])
	var keeper := ""
	var access := ""
	var outcome := ""
	match choice_id:
		"paid_crew":
			keeper = "paid_workers"
			access = "late_service"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Двое нанятых людей проверяют речной спуск перед первой и последней сменой.")
			_react(state, "guilds", 1, "Двор оплатил расчистку. Хозяевам не надо снимать людей с разгрузки.")
			outcome = "Марек отсчитал три монеты за первую неделю декабря. Двое дорожников разгребли наст у спуска, посыпали скользкие ступени песком и взяли на себя утренний и вечерний обходы. «После последней телеги тоже пройдём. Иначе кто ж проверит, что за ночь прихватило?»"
		"shared_shifts":
			keeper = "district_rota"
			access = "until_bell"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Городские и заречные хозяева делят работу у спуска до вечернего звона.")
			outcome = "Старосты выставили людей с обоих берегов. Утром работают заречные, после обеда — городские. Первую полосу расчистили вместе. После звона каждому пора домой, поздний снег до утра останется на ступенях."
			if gold > 0:
				outcome += " Марек заплатил одну монету подменному грузчику, чтобы один из хозяев смог выйти на расчистку."
		"morning_opening":
			keeper = "day_watch"
			access = "daylight"
			_react(state, "rural", -1, "Речные работники после вечернего звона сами выбирают дорогу. Расчистка назначена на утро.")
			_react(state, "military", 1, "Дневной караул проверяет спуск, на ночь состав смены не увеличили.")
			outcome = "Дневная смена соскребла наст с двух скользких ступеней и забрала скребок к воротам. Утром снова проверят проход. Возчик, который заканчивает после звона, спросил, кто выйдет ему навстречу. «Только если позовёшь на срочную помощь», — ответил караульный."
	state.state_treasury -= gold
	state.facts[FACT] = {
		"choice": choice_id, "crew": keeper, "access": access, "gold_spent": gold, "through": "first_december_week",
		"prior_route": path.get("route", ""), "people_reached": int(path.get("people_reached", 0))
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var receipt: Dictionary = state.facts.get(FACT, {})
	match str(receipt.get("crew", "")):
		"paid_workers":
			return "В конце ноября возчик Ремиг ведёт последнюю телегу в гору. Дорожник отходит со скребком, пропуская колесо. За воротами грузы уже не принимают, но в дежурном окне ему показывают, где оставить телегу до утра."
		"district_rota":
			return "К вечернему звону городские несут лопаты обратно к стене. Заречная хозяйка успевает подняться следом за ними, пока на ступенях виден песок. «Добралась», — говорит она соседу. «Утром наша очередь»."
		"day_watch":
			return "Пока над воротами светлеет, караульный выносит скребок. Ремиг ждёт, придерживая лошадь под навесом. Вчера после звона он оставил телегу внизу. Теперь песок хрустит под первым колесом."
	return ""

static func _context(state: WorldState, path: Dictionary, reached: int, visited: bool) -> String:
	var total := int(path.get("people_total", 0))
	var text := "Марек принёс отметки с пристани. На прошлой неделе погреться успели %d из %d человек." % [reached, total]
	match str(path.get("route", "")):
		"lit_path":
			text += " Фонарь и доски остались на нижней тропе. К утру подход снова обмерзает."
		"boathouse":
			text += " Неделю люди грелись в лодочной. Для постоянного прохода нужно чистить подъём к воротам."
		"early_shift":
			text += " Переход до звона облегчил дорогу. Поздний груз снова задержался внизу."
		"escort":
			text += " Посыльные провели людей по верхней дороге. Декабрьскую смену на проход ещё не назначили."
	if visited:
		text += " В записи караула осталась отметка о верхней дороге."
	var lodging: Dictionary = state.facts.get("november_household_order", {})
	if lodging.get("access") == "day_pass":
		text += " У семей из приходов дневные пропуска. Им важно успеть за ворота до звона."
	text += "\n\nРемиг привёл двоих, готовых чистить спуск перед первой и последней сменой. «Дайте срок и плату. На обещание меня с причала уже не отпустят». Старосты берутся делить расчистку до вечернего звона."
	if _replacement_cost(reached) > 0:
		text += " Для одного добровольца пока нет подмены на разгрузке. Подменному нужна монета."
	else:
		text += " Хозяева с пристани уже нашли, кто подменит добровольцев на разгрузке."
	text += " Караул предлагает обойтись утренней расчисткой."
	return text

static func _replacement_cost(reached: int) -> int:
	return 0 if reached >= ENOUGH_VOLUNTEERS else 1

static func _option(title: String, gold: int, treasury: int) -> Dictionary:
	var cost := {"gold": gold}
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "gold": gold
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
