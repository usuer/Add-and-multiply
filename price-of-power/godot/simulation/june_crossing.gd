extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "june_crossing_trial"
const FACT := "june_crossing"
const TITLE := "Три воза после ливня"
const FREIGHT_TOTAL := 3

static func terms(state: WorldState) -> Dictionary:
	var maintenance: Dictionary = state.facts.get("may_settlement", {})
	if state.facts.has(FACT) or not maintenance.get("path_open", false):
		return {}
	var paid_crew := {"gold": 2}
	var shortage := RESOURCE_PRICE.shortfall(paid_crew, {"gold": state.state_treasury})
	var options := {}
	if _inspected(state):
		options["clear_stone_outlet"] = _option("Отправить дежурных к забитому стоку, а возы подержать у причала")
	options.merge({
		"hire_road_crew": _option("Нанять плотника и грузчиков, чтобы открыть нижнюю дорогу", paid_crew, shortage),
		"upper_road_detour": _option("Перегрузить товар у причала и везти по верхней дороге"),
		"call_ditch_rota": _option("Оставить возы ждать и вызвать людей по майскому списку")
	})
	return {"title": TITLE, "context": _context(state, maintenance), "options": options}

static func visit_text(state: WorldState) -> String:
	var maintenance: Dictionary = state.facts.get("may_settlement", {})
	var text := "Илва зовёт Ремига проводить вас к причалу. Под нижней колеёй стоит вода. Гаврила вытаскивает из каменной трубы ветку. За ней целый ком листьев. «Вот из-за чего стоит. Сверху канаву видно, а трубу из дороги не разглядишь. Дайте мне двух человек с крюком, провозимся до полудня»."
	if int(maintenance.get("segments_remaining", 0)) > 0:
		text += " Пока вода уходит, возам лучше ждать на твёрдой площадке, иначе придётся вытаскивать ещё и их."
	return text

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var maintenance: Dictionary = state.facts["may_settlement"]
	var paid: Dictionary = option["cost"]
	var outcome := ""
	match choice_id:
		"hire_road_crew":
			outcome = "Плотник берёт настильные доски с пристани. За две монеты он с грузчиками укрепит колею там, где она поплыла. Людям из майского списка остаётся расчистить канаву, как они и взялись."
		"upper_road_detour":
			outcome = "Ремиг ведёт возчиков к верхнему спуску. На крутом участке груз разделят, чтобы не посадить телеги на склоне. Майская очередь у канавы остаётся в силе."
		"call_ditch_rota":
			outcome = "Марек посылает за людьми по майскому списку. Ремиг ставит возы под навесом. «Тогда сперва повезу муку. Она у меня под одной рогожей, надолго тут её оставлять нельзя»."
		"clear_stone_outlet":
			outcome = "Гаврила берёт крюк и зовёт двух дежурных к каменному стоку. Ремиг оставляет возы у причала до его возвращения."
	state.state_treasury -= int(paid.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": paid.duplicate(),
		"maintenance": str(maintenance.get("maintenance", "")),
		"segments_remaining": int(maintenance.get("segments_remaining", 0)),
		"estate_credit_days": int(maintenance.get("estate_credit_days", 0)),
		"high_landing_ready": _high_landing_ready(state),
		"freight_total": FREIGHT_TOTAL,
		"finished": false
	}
	return outcome

static func finish(state: WorldState) -> void:
	var work: Dictionary = state.facts.get(FACT, {})
	if work.is_empty() or work.get("finished", false):
		return
	var scene := ""
	var freight := FREIGHT_TOTAL
	var passable := true
	var city_maintenance: bool = work.get("maintenance") == "city"
	var lower_unfinished := int(work.get("segments_remaining", 0)) > 0
	match str(work["choice"]):
		"hire_road_crew":
			scene = "Дежурные спустили воду, плотник уложил доски под колёса. В третьем возу дребезжат бочки, но дальше колея держит. Ремиг снял с площадки последний груз до темноты."
		"upper_road_detour":
			passable = city_maintenance or not lower_unfinished
			if work.get("high_landing_ready", false):
				scene = "Ремиг провёл возы по сухому подходу к верхнему спуску. Муку переправили сразу, бочки вынесли вдвоём. К вечеру приняты все три партии."
			else:
				freight = 2
				scene = "У верхнего спуска телеги пришлось оставить на гребне. Муку снесли к лодке на руках, бочки одного воза оставили под охраной до следующего сухого дня."
			scene += " Нижнюю дорогу успели открыть к концу недели." if passable else " Дежурные убрали ветки сверху, но низ ещё в грязи."
		"call_ditch_rota":
			passable = city_maintenance or not lower_unfinished
			freight = 2 if passable else 1
			if passable:
				scene = "Люди по майскому списку очистили колею к вечеру. Ремиг отвёз две партии муки. Последний воз ждёт утра: на мокрую дорогу в темноте никто не решился."
			else:
				scene = "Дежурные разобрали верхний завал. Нижняя колея ещё вязкая. Ремиг вывез первую партию муки мелкими мешками через верхний спуск, остальное осталось под крышей."
		"clear_stone_outlet":
			scene = "Гаврила вернулся с крюком и мокрыми рукавами. Из трубы вытащили ком кореньев, вода с дороги ушла в реку. Дежурные подсыпали колею, и Ремиг провёл все три воза."
	if int(work.get("estate_credit_days", 0)) > 0:
		scene += " За уже зачтённый день управителя второй раз не звали."
	var summary := "У причала приняли %d из %d партий. " % [freight, FREIGHT_TOTAL]
	summary += "Нижняя дорога открыта для гружёных возов." if passable else "Нижняя дорога пока закрыта для гружёных возов."
	work.merge({
		"freight_delivered": freight,
		"passable": passable,
		"segments_remaining": 0 if passable else 1,
		"finished": true,
		"summary": summary,
		"arrival_text": scene
	}, true)
	if passable:
		state.public_order = mini(100, state.public_order + 1)
	var reaction := 1 if freight == FREIGHT_TOTAL else -1
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, reaction, summary)

static func arrival(state: WorldState) -> String:
	var work: Dictionary = state.facts.get(FACT, {})
	return str(work.get("arrival_text", "")) if work.get("finished", false) else ""

static func _context(state: WorldState, maintenance: Dictionary) -> String:
	var text := "После ночного ливня три воза застряли у речного причала. Два везут муку, третий — бочки для вечернего торга. Колея на нижней дороге залита. Пока не откроют сток, возчикам придётся ждать или разгружаться у верхнего спуска."
	match str(maintenance.get("maintenance", "")):
		"city":
			text += " За очистку канавы на эту неделю город уже заплатил. Ремиг просит нанять отдельно плотника с досками, чтобы выправить разбитую колею до вечера."
		"lease_credit":
			text += " В майской очереди стоят Ива и Левон. Ремиг спрашивает, ждать ли их у причала или уже вести возы в объезд."
		_:
			text += " Гаврила может собрать людей по майской очереди, если вы оставите им время на работу."
	if int(maintenance.get("segments_remaining", 0)) > 0:
		text += " Нижний участок канавы ещё с мая ждал расчистки."
	if _high_landing_ready(state):
		text += " К верхнему спуску после весенних работ есть сухой подход. Там можно разгрузиться по очереди."
	if _inspected(state):
		text += " Осмотр у причала показал, что воду удерживает завал в каменном стоке под дорогой."
	return text

static func _high_landing_ready(state: WorldState) -> bool:
	var march: Dictionary = state.facts.get("march_crossing_agreement", {})
	var april: Dictionary = state.facts.get("april_survey", {})
	return march.get("upper_landing_ready", false) or april.get("bank_marked", false)

static func _inspected(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("june_chapter", {})
	return not str(chapter.get("crossing_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, shortage: String = "") -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	return {
		"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}
