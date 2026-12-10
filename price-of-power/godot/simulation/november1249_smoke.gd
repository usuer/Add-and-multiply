extends RefCounted

const HEARING := preload("res://simulation/november1249_hearing.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const FACT := "november1249_smoke"
const CASE_ID := "november1249_bakery_flue"
const TITLE := "Дым в нижней пекарне"
const BATCHES_TOTAL := 3
const OVEN_FEE := 3

static func terms(state: WorldState) -> Dictionary:
	var hearing: Dictionary = state.facts.get(HEARING.FACT, {})
	if state.facts.has(FACT) or hearing.is_empty():
		return {}
	var available := {
		"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0)),
		"stone": int(state.resources.get("stone", 0))
	}
	var context := "В первый сильный мороз дым пошёл в нижнюю пекарню, прямо к столу. На наружной стене раскрошилась старая заделка дымохода. Пекарь выгреб угли, вывел подмастерьев и просит решить, куда везти три кадки уже замешанного теста. Это мука самих пекарей. Амбарной выдачи по этому делу не нужно."
	context += "\n\nПечник может переложить треснувшее колено дымохода камнем. Дерево нужно для подпорок и пробной растопки. У хлебной гильдии свободны две частные печи, но хозяева просят заплатить за дрова и смену."
	var shared := _borrowed_capacity(state)
	if shared > 1:
		context += " Пекарь у Северных ворот в начале месяца принял ваши дрова и теперь готов взять одну кадку. На эту топку ему отвезут поленья, приготовленные к выпечке в нижней пекарне. Ещё одну кадку готов взять двор через переулок."
	else:
		context += " Двор через переулок готов дать свою небольшую печь. Только на одну кадку, иначе хозяева не успеют испечь собственный хлеб."
	if hearing.get("hearing_open", false):
		context += " Жалоба на хлебный список остаётся у судей. Здесь решается, где пекарям печь уже замешанное."
	var options := {
		"rebuild_bakery_flue": _option("Переложить дымоход и вернуть нижнюю печь в работу", {"stone": 2, "wood": 1}, available),
		"hire_private_ovens": _option("Оплатить смену в частных печах. Опечатать нижнюю до ремонта", {"gold": OVEN_FEE}, available),
		"share_hearths": _option("Разнести тесто по соседним печам, сколько поместится. Нижнюю закрыть")
	}
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var ready := BATCHES_TOTAL
	var pending := choice_id != "rebuild_bakery_flue"
	var status := ""
	var summary := ""
	var outcome := ""
	var scene := ""
	match choice_id:
		"rebuild_bakery_flue":
			status = "repaired"
			summary = "Дымоход переложили. В нижней печи испекли хлеб из всех трёх замесов."
			outcome = "Печник переложил повреждённый изгиб дымохода и проследил за пробной растопкой. До проверки тесто накрыли и убрали в холодную кладовую. Хлеб испекли из всех трёх замесов. Пекарь выставил поднос на прежнем месте, и очередь вернулась к нижнему ряду."
			scene = "Утром пекарь кладёт первую буханку на нижний прилавок. Подмастерье долго смотрит на крышу. «Теперь дым там, где ему место», — говорит пекарь и кивает на вторую кадку."
			state.public_health = mini(100, state.public_health + 2)
			_react(state, "guilds", 2, "Нижнюю печь снова открыли после осмотра. Пекари испекли свой запас.")
		"hire_private_ovens":
			status = "hired_ovens"
			summary = "Казна оплатила частные печи. Хлеб испекли из всех трёх замесов, нижняя печь ждёт ремонта."
			outcome = "Гильдейские хозяева разводят жар в двух печах. Марек отмечает, что казна заплатила им за дрова и людей на эту смену. Подмастерья развозят три кадки. Нижнюю пекарню заперли, на дверь повесили печать до осмотра печником."
			scene = "У крайнего лотка продают тёплый хлеб. Покупатель с Нижней улицы спрашивает, когда снова пекут здесь. Пекарь показывает ключ от запертой двери. «После печника. Завтра снова за тестом по дворам»."
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "guilds", 1, "Казна оплатила частную выпечку, и к открытию торговля хлебом продолжилась.")
		"share_hearths":
			status = "borrowed_hearths"
			ready = _borrowed_capacity(state)
			summary = "Соседние печи приняли %d из %d кадок. Нижнюю закрыли до ремонта." % [ready, BATCHES_TOTAL]
			outcome = "Подмастерья разнесли столько теста, сколько согласились принять дворы. %s Дверь нижней пекарни заперли, пока печник не переложит дымоход." % (
				"Из второй кадки выпекли хлеб у Северных ворот. Третья осталась: до сумерек из неё хлеба не вышло." if ready > 1 else "Маленькая печь приняла одну кадку. Две остались: в этот день из них хлеба не вышло."
			)
			scene = "Первый хлеб приносят с соседнего двора завёрнутым в полотенце. Женщина видит, как мало его на столе, и зовёт мужа подойти раньше. «Второй раз до темноты печь не растопят»."
			state.public_order = maxi(0, state.public_order - 1)
			_react(state, "rural", -1, "На нижнем ряду хлеба меньше обычного. Соседи помогли испечь часть теста.")
	state.state_treasury -= int(cost.get("gold", 0))
	for material: String in ["wood", "stone"]:
		if cost.has(material):
			state.resources[material] = int(state.resources.get(material, 0)) - int(cost[material])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"repair_pending": pending,
		"batches_ready": ready,
		"batches_total": BATCHES_TOTAL,
		"oven_status": status,
		"summary": summary,
		"closing_scene": scene + _closing_notes(state, pending)
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var report: Dictionary = state.facts.get(FACT, {})
	return str(report.get("closing_scene", ""))

static func _borrowed_capacity(state: WorldState) -> int:
	var supply: Dictionary = state.facts.get("november1249_supply", {})
	return 2 if supply.get("finished", false) and int(supply.get("fuel_delivered", 0)) > 0 else 1

static func _closing_notes(state: WorldState, pending: bool) -> String:
	var notes := PackedStringArray()
	if pending:
		notes.append("Нижняя печь остаётся опечатанной. В декабре надо починить её дымоход.")
	var hearing: Dictionary = state.facts.get(HEARING.FACT, {})
	if hearing.get("hearing_open", false):
		notes.append("На первую неделю декабря судьи ждут свидетеля по октябрьской выдаче.")
	return "" if notes.is_empty() else "\n\n" + " ".join(notes)

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
