extends RefCounted

const WATCH := preload("res://simulation/november_watch.gd")
const HOUSEHOLDS := preload("res://simulation/november_households.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "night_path"
const FACT := "november_night_path"
const TITLE := "Дорога к тёплой комнате"
const WORKERS := 6
const HOUSEHOLD_TRAVELLERS := 2
const LIGHT_COST := {"gold": 1, "wood": 2}
const STOVE_COST := {"wood": 2}

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var watch: Dictionary = state.facts.get(WATCH.FACT, {})
	var access := str(watch.get("access", ""))
	if access not in ["open_night", "until_bell", "on_call"] or state.facts.has(FACT):
		return {}
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var options := {
		"light_path": _option("Настелить доски и поставить фонарь на нижней тропе", LIGHT_COST, available),
		"boat_stove": _option("Растопить печь в лодочной и пускать людей с причала", STOVE_COST, available),
		"early_shift": _option("Отпускать часть грузчиков к печи до вечернего звона")
	}
	if visited:
		options["guard_walk"] = _option("Назначить один проход с караулом до вечернего звона")
	return {"title": TITLE, "context": _context(access, _family_route(state), visited), "options": options}

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var option: Dictionary = terms(state, visited).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var watch: Dictionary = state.facts[WATCH.FACT]
	var access := str(watch["access"])
	var family_route := _family_route(state)
	var families_on_route := not family_route.is_empty()
	var total := WORKERS + (HOUSEHOLD_TRAVELLERS if families_on_route else 0)
	var family_passes := HOUSEHOLD_TRAVELLERS if family_route == "day_pass" else 0
	var planned := 0
	var route := ""
	var outcome := ""
	match choice_id:
		"light_path":
			route = "lit_path"
			var workers := {"open_night": WORKERS, "until_bell": 5, "on_call": 4}
			planned = int(workers[access]) + family_passes
			outcome = "Плотник забрал доски. У поворота он закрепит их поперёк льда и повесит фонарь. Дежурному передали, что часы у двери прежние. В конце недели староста сверит, кто дошёл до печи."
		"boat_stove":
			route = "boathouse"
			planned = total
			outcome = "Старшина согласился на неделю убрать тюки из лодочной у причала. Дрова отложили отдельно. К печи будут пускать сразу после разгрузки. Писарь положил у двери лист для отметок о приходе."
		"early_shift":
			route = "early_shift"
			planned = 4 + family_passes
			outcome = "Старшина выбрал четверых, кого можно отпускать раньше. Двое останутся у последних тюков. К утру за недоделанной работой придёт новая смена."
		"guard_walk":
			route = "escort"
			planned = 5 + family_passes
			outcome = "Старшина обещал отпустить пятерых к вечернему звону. Караульный проведёт их по верхней дороге вместе с посыльными. Одному придётся сторожить тюки до смены."
	var cost: Dictionary = option["cost"]
	var gold := int(cost.get("gold", 0))
	var wood := int(cost.get("wood", 0))
	state.state_treasury -= gold
	if wood > 0:
		state.resources["wood"] = int(state.resources.get("wood", 0)) - wood
	state.facts[FACT] = {
		"choice": choice_id, "route": route, "watch_access": access, "family_route": family_route,
		"families_on_route": families_on_route, "people_total": total, "people_planned": planned,
		"people_reached": 0, "gold_spent": gold, "wood_spent": wood, "finished": false, "arrival_text": ""
	}
	return outcome

static func finish(state: WorldState) -> void:
	var receipt: Dictionary = state.facts.get(FACT, {})
	if receipt.is_empty() or receipt.get("finished", false):
		return
	var reached := int(receipt["people_planned"])
	var total := int(receipt["people_total"])
	var text := ""
	match str(receipt["route"]):
		"lit_path":
			text = "У обледенелого поворота настелили доски. Староста прошёл по тропе с фонарём и принёс отметки дежурного."
			if reached < total:
				text += " У двери действовали прежние часы и пропуска."
			state.public_order = mini(100, state.public_order + 1)
		"boathouse":
			text = "Печь в лодочной растопили ещё до конца разгрузки. У неё отметились и рабочие поздней смены. Тюки купцы оставили на ночь у причала."
			_react(state, "guilds", -2, "Купцам пришлось освободить лодочную и найти другое место для товара.")
		"early_shift":
			text = "Четверых отпустили до вечернего звона. Двое задержались у тюков. Часть груза приняли уже утром."
			_react(state, "guilds", -1, "Чтобы отпустить людей до звона, часть работы на причале оставили утренней смене.")
		"escort":
			text = "Караульный провёл пятерых вместе с посыльными по верхней дороге до звона. Он принёс отметку о проходе. Один грузчик остался у тюков."
			_react(state, "military", -2, "Часть смены сопровождала людей с пристани и позже вернулась к обходу набережной.")
	text += " У печи смогли погреться %d из %d человек." % [reached, total]
	if reached == total:
		state.public_health = mini(100, state.public_health + 1)
	_react(state, "rural", 2 if reached == total else 1, "После заморозка %d из %d человек с пристани добрались до тепла." % [reached, total])
	receipt["people_reached"] = reached
	receipt["arrival_text"] = text
	receipt["finished"] = true

static func visit_text(state: WorldState) -> String:
	var text := "Дарен кладёт перед вами журнал. «Верхняя дорога сухая. Перед звоном там идут мои посыльные. Пятерых можно провести с ними. Шестой сторожит груз, пока не увидит сменщика»."
	if _family_route(state) == "day_pass":
		text += " Он показывает две отметки о пропусках. «Эти двое ещё успеют пройти до звона»."
	elif _family_route(state) == "shelter_pending":
		text += " Дарен отдельно напоминает, что для семей у заставы так и не записали место ночлега."
	return text

static func _context(access: String, family_route: String, visited: bool) -> String:
	var text := "Шестеро грузчиков просят помочь с дорогой от причала к тёплой комнате. У поворота на тропе лёд. «Вчера один сел прямо на тюк, сапоги насквозь, — говорит грузчик Нестор. — По верхней дороге идти дольше»."
	match access:
		"open_night":
			text += " Дежурный по вашему указу ждёт всю ночь. Двое всё равно не дошли и отогревались у сторожа на причале."
		"until_bell":
			text += " Староста дождался звона и запер комнату. Когда грузчики обошли обледенелый поворот, свет уже погас."
		"on_call":
			text += " Караул по вызову впустил того, кто поскользнулся. Остальным велел возвращаться утром."
	if family_route == "day_pass":
		text += " С той же стороны подходят двое из северных семей с дневными пропусками."
	elif family_route == "shelter_pending":
		text += " Ещё двое из семей без зимнего жилья ищут, где погреться. Действующих пропусков у них нет."
	text += "\n\nПлотник может укрепить тропу и осветить поворот. Печь в лодочной у причала тоже цела, но туда свезли товар. Или можно отпустить четверых грузчиков раньше и оставить часть работы до утра."
	if visited:
		text += " Дарен показал, когда посыльные идут по верхней дороге. До звона с ними успеют пятеро."
	return text

static func _family_route(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(HOUSEHOLDS.FACT, {})
	if order.get("access") == "day_pass" and order.get("lodging") == "parish_homes":
		return "day_pass"
	var chapter: Dictionary = state.facts.get("november_chapter", {})
	if order.is_empty() and chapter.get("households_missed", false):
		return "shelter_pending"
	return ""

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
