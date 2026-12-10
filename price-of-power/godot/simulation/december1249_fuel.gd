extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const NOVEMBER_HEARING := preload("res://simulation/november1249_hearing.gd")
const FACT := "december1249_fuel"
const CASE_ID := "december1249_fuel_queue"
const TITLE := "Мороз у пекарен"
const GROUPS := 3

static func terms(state: WorldState) -> Dictionary:
	var smoke: Dictionary = state.facts.get("november1249_smoke", {})
	if state.facts.has(FACT) or smoke.is_empty():
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var pending := bool(smoke.get("repair_pending", false))
	var context := "Ночью ударил мороз. У двух пекарен собрались люди с трёх улиц. Они спрашивают, где можно согреться сегодня и когда ждать хлеба."
	if pending:
		context += " Трубу нижней печи в ноябре не починили. Пекарь ждёт у двери с печатью и вертит ключ. «Дым в избу шёл. До мастера печь не зажгу»."
	else:
		context += " Обе трубы исправны, но к утру снегом занесло дворы. Пекари выгребли снег у дверей и просят помочь с дровами."
	context += "\n\nЗа две монеты печники и подвозчики возьмутся за обе пекарни. Можно выдать сухие дрова и отвезти их к исправным печам. Совсем без расхода мастерские пустят людей по очереди у своих печей после работы."
	var options := {}
	if _consulted(state):
		options["forge_shift"] = _option("Принять помощь Глеба. Перенести обычные заказы кузницы")
		context += " Глеб может отдать помощников пекарям. Тогда кузнечные заказы сдвинутся на день."
	options.merge({
		"hire_chimney_crew": _option("Оплатить работы и подвоз дров для обеих пекарен", {"gold": 2}, available),
		"send_dry_fuel": _option("Выдать сухие дрова тем, у кого печь исправна", {"wood": 2}, available),
		"share_workshop_heat": _option("Договориться о тёплых местах у мастерских по очереди")
	})
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var smoke: Dictionary = state.facts.get("november1249_smoke", {})
	if smoke.get("repair_pending", false):
		return "Глеб откладывает заготовку. «У меня двое людей помогали печнику с той трубой. Целый камень остался у него же во дворе. Сходим за ним вместе. Только скажите заказчикам, что их железо сегодня полежит»."
	return "Глеб откладывает заготовку. «Трубы держат, я сам утром ходил. Дам двоих расчистить дворы и принести дрова. Заказчикам скажите, что железо сегодня полежит»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var smoke: Dictionary = state.facts["november1249_smoke"]
	var prior_pending := bool(smoke.get("repair_pending", false))
	var planned_bakeries := 1 if prior_pending else 2
	var planned_warm := 1
	var cost: Dictionary = option["cost"]
	var outcome := ""
	match choice_id:
		"hire_chimney_crew":
			planned_bakeries = 2
			planned_warm = GROUPS
			outcome = "Марек выдал две монеты печникам и подвозчикам. Они начнут с осмотра труб, затем принесут сухие дрова. Людям назвали три места, куда можно будет прийти с наступлением темноты."
		"send_dry_fuel":
			planned_warm = 2
			outcome = "Со двора отпустили сухие дрова. Подводчики везут их к исправным печам. Сначала позовут тех, кто ждёт с детьми, потом соседей из того же ряда."
		"share_workshop_heat":
			outcome = "Сторожа мастерских договорились пускать людей к печи после последней работы. Список составили по улицам. За оставшимися пришлют мальчишку, когда освободится место."
		"forge_shift":
			planned_bakeries = 2
			planned_warm = 2
			outcome = "Глеб отправил двух подмастерьев к пекарям. Заказчикам кузницы велели прийти завтра. Лишних дров в цехе нет, поэтому сразу согреться смогут люди с двух улиц."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id, "paid": cost.duplicate(), "prior_repair_pending": prior_pending,
		"repair_pending": prior_pending, "planned_bakeries": planned_bakeries, "planned_warm_groups": planned_warm,
		"bakeries_operating": 0, "warm_groups_served": 0, "warm_groups_total": GROUPS,
		"finished": false, "arrival_text": "", "summary": "Распоряжение о печах записали. Возвращения людей и мастеров ещё ждут."
	}
	return outcome

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var bakeries := int(order["planned_bakeries"])
	var warm := int(order["planned_warm_groups"])
	var repair_pending := bakeries < 2
	var scene := ""
	match str(order["choice"]):
		"hire_chimney_crew":
			scene = "Печники проверили обе пекарни, а подвозчики привезли дрова к ним и к мастерской за углом. К вечеру там пустили к печам людей с трёх улиц."
		"send_dry_fuel":
			scene = "Дрова довезли до исправной пекарни и мастерской за углом. С одной улицы так и не позвали к печи."
		"share_workshop_heat":
			scene = "После работы мастерский сторож открыл дверь. К утру поставили две скамьи, согреться успели люди с одной улицы. Остальные стоят в списке на завтра."
		"forge_shift":
			scene = "Подмастерья помогли обеим пекарням. Людей с двух улиц пустили погреться. Заказчики кузницы утром нашли на двери новый срок."
			_react(state, "guilds", -1, "Подмастерья помогли пекарям, а обычные заказы кузницы придётся выдать позже.")
	if repair_pending:
		scene += " Печь с повреждённой трубой так и закрыта. На раздачу сможет печь только одна пекарня."
	else:
		if order.get("prior_repair_pending", false):
			scene += " Трубу починили, пекарь проверил тягу."
		scene += " На раздачу готовы печь обе пекарни."
	var earlier_hearing: Dictionary = state.facts.get(NOVEMBER_HEARING.FACT, {})
	var witness_arrived := bool(earlier_hearing.get("hearing_open", false))
	if witness_arrived:
		scene += "\n\nРаздатчик, которого ждали по октябрьской жалобе, дошёл до замка. Марек попросил его принести список, с которым он стоял у ворот."
	var summary := "Согреться успели жители %d из %d улиц. Хлеб могут печь %d из 2 пекарен." % [warm, GROUPS, bakeries]
	order.merge({"repair_pending": repair_pending, "bakeries_operating": bakeries, "warm_groups_served": warm,
		"finished": true, "hearing_witness_arrived": witness_arrived, "arrival_text": scene, "summary": summary}, true)
	if warm > 1:
		state.public_health = mini(100, state.public_health + 1)
	_react(state, "rural", warm - 1, summary)

static func arrival(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(FACT, {})
	return str(order.get("arrival_text", "")) if order.get("finished", false) else ""

static func _consulted(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("december1249_chapter", {})
	return not str(chapter.get("fuel_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	if amount != 0:
		(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
