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
		options["known_empty_sack"] = _option("Перевесить спорную шерсть в сухом мешке Марты при обеих сторонах")
		context += " Марта даст сухой мешок и освободит свои весы, если стороны придут вместе. Её обычным поставщикам придётся подождать."
	options.merge({
		"city_reweigh": _option("Оплатить городскую сверку веса всех трёх мешков", {"gold": 2}, available),
		"covered_weighing": _option("Сколотить стол под навесом и перевесить спорную шерсть", {"wood": 2}, available),
		"hold_disputed_sack": _option("Выдать два согласованных мешка, а третий оставить под печатью")
	})
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(_state: WorldState) -> String:
	return "Марта высыпает зерно из пробного мешка в мерку. «У этой мешковины свой вес. Если ещё намокнет, потянет больше. Дам им сухой мешок и весы. Пусть оба посмотрят, сколько он весит пустой, а потом с шерстью. Только пусть придут вместе. Я ж не могу держать весы до обеда»."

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
			outcome = "Городской весовщик при писаре перевесил всю шерсть отдельно от мешков. Стороны подписали новые строки и получили по копии. Ганна заплатила по весу шерсти. «Теперь хоть знаю, сколько ставить в чан», — сказала она, забирая третий мешок."
		"covered_weighing":
			rule = "covered_bench"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 2, "Под навесом устроили сухой стол, где можно раскрывать и перевешивать мешки, не занимая главный проезд.")
			outcome = "Плотники сколотили под навесом стол для раскрытых мешков. Продавец и Ганна при рыночном весовщике перевесили спорную шерсть и согласились на новую цену. До вечера она забрала все три мешка. Стол остался у весов для следующих грузов."
		"hold_disputed_sack":
			rule = "disputed_sack"
			pending = 1
			_react(state, "guilds", -1, "Мастерице выдали два мешка. Третий оставили под печатью до совместной сверки веса.")
			outcome = "Ганна забрала два мешка и заплатила за них. Третий связали и убрали под печать без доплаты. Когда продавец и Ганна смогут прийти вместе, весовщик откроет мешок при них. Пока она отложила одну работу."
		"known_empty_sack":
			rule = "agreed_tare"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", -1, "Пока Марта помогала решить спор о шерсти, обычные поставщики ждали у амбарных весов.")
			outcome = "У Марты взвесили пустой мешок, а затем пересыпали в него спорную шерсть и взвесили снова. Писарь записал разницу. Продавец и Ганна согласились с цифрой, и она забрала шерсть. У амбарных весов ещё ждали две телеги с зерном."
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
	var text := "С первого местного воза выгрузили три мешка шерсти. Мастерица Ганна согласна с весом двух. Третий мешок намок ещё по дороге. Внутри шерсть сухая, но в накладную попал вес вместе с мокрой мешковиной. «Я шерсть покупаю, — говорит Ганна продавцу. — Мешок себе оставьте»."
	if trial.get("weight_source") == "severin_scales":
		text += " Писарь переписал цифру с весов Северина и расписался за неё. Вес пустого мешка тогда не записали."
	else:
		text += " На городских весах писарь записал вес всей ноши. Ганна увидела накладную, когда продавец потребовал плату."
	text += "\n\nГородской весовщик готов сверить всю накладную при писаре, но просит плату за работу и копии. Под навесом можно сколотить стол и перевесить только спорную шерсть. Можно выдать первые два мешка сейчас, а третий запечатать до общей сверки."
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
