extends RefCounted

const TRIAL := preload("res://simulation/february_trial.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "wet_wool_weight"
const FACT := "february_wool_weights"
const TITLE := "Три мешка шерсти"
const SACKS_TOTAL := 3

static func terms(state: WorldState) -> Dictionary:
	var trial: Dictionary = state.facts.get(TRIAL.FACT, {})
	if state.facts.has(FACT) or not trial.get("finished", false) or int(trial.get("local_loads_unloaded", 0)) < 1:
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var options := {}
	var context := _context(trial)
	if _consulted_marta(state):
		options["known_empty_sack"] = _option("Позвать продавца и Ганну к весам Марты")
		context += " Марта даст свои весы и сухой мешок. Телегам с зерном тогда придётся подождать."
	options.merge({
		"city_reweigh": _option("Оплатить перевес всей шерсти при городском писаре", {"gold": 2}, available),
		"covered_weighing": _option("Сделать стол под навесом и перевесить третий мешок", {"wood": 2}, available),
		"hold_disputed_sack": _option("Выдать Ганне два мешка и запечатать третий")
	})
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(_state: WorldState) -> String:
	return "Марта бросает пустой мешок на чашу и подбирает гирьку. «Вот. Уже тянет, а шерсти там ни клочка. Пусть оба придут утром. Взвесим сухой мешок пустым, потом с шерстью, и вычтем вес мешка. Только до обеда. Следом у меня две телеги с зерном»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var trial: Dictionary = state.facts[TRIAL.FACT]
	var cost: Dictionary = option["cost"]
	var rule := ""
	var pending := 0
	var outcome := ""
	match choice_id:
		"city_reweigh":
			rule = "city_reweigh"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "guilds", 1, "Городской весовщик выдал продавцу и мастерице одинаковые записи о весе шерсти без мешков.")
			outcome = "Весовщик перевесил всю партию без мешков. Ганна и продавец получили по копии и расписались за новый вес. Ганна заплатила и подхватила третий мешок. «Теперь хоть знаю, сколько краски разводить»."
		"covered_weighing":
			rule = "covered_bench"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 2, "Под навесом устроили сухой стол, где можно раскрывать и перевешивать мешки, не занимая главный проезд.")
			outcome = "На сухом столе разложили шерсть из третьего мешка. Рыночный весовщик сверил вес при продавце и Ганне. Она заплатила за всю партию. Стол оставили у весов, на нём теперь можно раскрывать и другие мешки."
		"hold_disputed_sack":
			rule = "disputed_sack"
			pending = 1
			_react(state, "guilds", -1, "Мастерице выдали два мешка. Третий оставили под печатью до совместной сверки веса.")
			outcome = "Ганна заплатила за два мешка. Третий убрали под печать. «За ту шерсть доплачу, когда при мне её перевесят», — сказала она продавцу. Один заказ для красильни пришлось отложить."
		"known_empty_sack":
			rule = "agreed_tare"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", -1, "Пока Марта помогала решить спор о шерсти, обычные поставщики ждали у амбарных весов.")
			outcome = "Марта показала обоим вес сухого мешка и, когда его наполнили, велела вычесть этот вес. Продавец с Ганной сошлись в цене. Она забрала последнюю шерсть, а у ворот всё ещё ждали две зерновые телеги."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"rule": rule,
		"paid": cost.duplicate(),
		"weight_source": trial["weight_source"],
		"sacks_total": SACKS_TOTAL,
		"released_sacks": SACKS_TOTAL - pending,
		"pending_sacks": pending,
		"marta_reviewed": _consulted_marta(state)
	}
	return outcome

static func _context(trial: Dictionary) -> String:
	var text := "Ганна приехала платить за шерсть, которую разгрузил Ремиг. С двумя мешками всё сошлось. Третий намок по дороге, а продавец просит платить по весу вместе с мешком. «Снаружи хоть выжимай. Взвесь саму шерсть», — говорит Ганна. Продавец показывает запись. «Писарь вот сколько поставил»."
	if trial.get("weight_source") == "severin_scales":
		text += " Вес взяли с весов Северина. Писарь подтвердил цифру, но сколько весит пустой мешок, в книге нет."
	else:
		text += " На городских весах записали весь вес. Ганна увидела запись, когда с неё потребовали плату."
	if trial.get("dry_staging", false):
		text += " До сверки мешок лежит на новых досках в крытом дворе."
	text += "\n\nГородской весовщик может сверить всю партию. Стол под навесом позволит сразу разобрать только спорный мешок. Если оставить его под печатью, Ганна заберёт два других сегодня."
	return text

static func _consulted_marta(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("february_chapter", {})
	return not str(chapter.get("marta_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
