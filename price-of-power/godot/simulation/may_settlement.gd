extends RefCounted

const LAND_RIGHTS := preload("res://simulation/may_land_rights.gd")
const COMMON_WORK := preload("res://simulation/may_common_work.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "may_field_path_terms"
const FACT := "may_settlement"
const TITLE := "Кому держать открытой дорогу к полям"
const DEADLINE := "second_june_week"

static func terms(state: WorldState) -> Dictionary:
	var work: Dictionary = state.facts.get(COMMON_WORK.FACT, {})
	var land: Dictionary = state.facts.get(LAND_RIGHTS.FACT, {})
	if state.facts.has(FACT) or not work.has("segments_cleared") or not land.has("rule"):
		return {}
	var available := {"gold": state.state_treasury}
	var options := {
		"public_upkeep": _option("Оплатить уход за дорогой и канавой из казны", {"gold": 2}, available),
		"common_rota": _option("Оставить общий проезд и распределить уход по деревенской очереди")
	}
	var context := _context(work)
	if land.get("lease_payment_due", false):
		context += " Ива с Левоном готовы дать по одному дню работы. Они просят записать условие: если после разбора одному двору придётся отдать часть урожая другому, день работы можно зачесть в эту долю."
		options["lease_work_credit"] = _option("Записать работу двух дворов и условие зачёта при разделе урожая")
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var work: Dictionary = state.facts[COMMON_WORK.FACT]
	var cost: Dictionary = option["cost"]
	var remaining := int(work["segments_total"]) - int(work["segments_cleared"])
	var estate_credit_days := int(work["estate_credit_days"])
	var maintenance := ""
	var outcome := ""
	match choice_id:
		"public_upkeep":
			maintenance = "city"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Дорогу оставили в общем пользовании. Работу по канавам на первые две недели июня оплатил город.")
			outcome = "Марек выдал бригаде две монеты за уход на первые две недели июня. Деревенские люди остаются в поле. «После дождя первым делом спустимся к межевой дороге», — сказал старший бригады."
		"common_rota":
			maintenance = "village_rota"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, "Три деревни получили свободный проезд и назначили дежурных у канавы по очереди.")
			outcome = "Трое старост назначили по дню на первые две недели июня. Каждый двор узнает свою очередь у старосты заранее. Гаврила положил на стол лист с пустой строкой. «Если в чей день пойдёт дождь, напишем рядом, кто его сменил»."
		"lease_work_credit":
			maintenance = "lease_credit"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Обе семьи взяли смены у канавы и записали, как учесть работу, если придётся делить урожай со спорной полосы.")
			outcome = "Ива с Левоном подписались за один день работы у канавы с каждого двора. Деревни взяли на себя остальную очередь. Если разбор назначит передачу части урожая, писарь сверит дни работы при обеих семьях и отметит зачёт. Пока межа и доли остаются на разборе."
	if estate_credit_days > 0:
		outcome += " Расписку верхней усадьбы приложили к списку. Один день на общей канаве у неё уже зачтён."
	if remaining > 0:
		outcome += " Нижнюю канаву включили в первый июньский обход. До расчистки возы идут по верхней дороге."
	state.state_treasury -= int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"maintenance": maintenance,
		"through": DEADLINE,
		"segments_remaining": remaining,
		"estate_credit_days": estate_credit_days,
		"path_open": true,
		"lease_credit_recorded": choice_id == "lease_work_credit",
		"fields_sown": int(work["fields_sown"]),
		"families_settled": int(work["families_settled"])
	}
	return outcome + " Проезд к полям оставили общим до конца второй недели июня."

static func closing_scene(state: WorldState) -> String:
	var settlement: Dictionary = state.facts.get(FACT, {})
	var scene := ""
	match str(settlement.get("maintenance", "")):
		"city":
			scene = "В последний вечер мая Гаврила везёт домой пустой воз. Старший городской бригады обходит канаву с палкой. «После дождя я сперва сюда пойду», — говорит он. Гаврила придерживает лошадь. «Хорошо. Нам с утра за семенами»."
		"village_rota":
			scene = "У межевой дороги Гаврила прибивает к столбу лист под дощечкой. Мальчик рядом водит по нему пальцем. «Отец у меня первый». Гаврила наклоняется. «Твой в четверг. В среду я. Так ему дома и скажи»."
		"lease_credit":
			scene = "У межи староста показывает Иве отметку о первой июньской смене. Она складывает копию пополам. «Оставлю с мешком, чтоб к разбору не потерять». Левон придерживает калитку, пока через проход выкатывают телегу."
	if scene.is_empty():
		return ""
	if int(settlement.get("segments_remaining", 0)) > 0:
		scene += "\n\nВнизу колея ещё в воде. Первое июньское дело у дороги уже вписано в книгу."
	elif state.facts.get("lada_initial_promise") == "relief_promised":
		scene += "\n\nГаврила просит копию. «Про зерно прошлой весной спрашивал через Ладу. Дня тогда не называли. Эту бумагу увезу с датами»."
	return scene

static func _context(work: Dictionary) -> String:
	var text := "Обе канавы открыты, и земля у нижней колеи подсохла."
	if int(work["segments_cleared"]) < int(work["segments_total"]):
		text = "Верхняя канава пропускает воду. На нижнем участке колея ещё залита, возы идут через верхнюю дорогу."
	text += " Проезд нужен всем трём деревням. Управитель верхней усадьбы готов оставить створу у выгона открытой до конца второй недели июня, если договорятся, кто будет убирать ил после дождей. «Пусть при возах дорогу держат открытой, — говорит Гаврила. — Нам туда ещё ходить и ходить»."
	text += "\n\nГород может заплатить бригаде за эти две недели. Старосты готовы поставить людей по очереди."
	if int(work["estate_credit_days"]) > 0:
		text += " За верхней усадьбой уже записан один отработанный день. Писарь покажет эту строку до распределения смен."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
