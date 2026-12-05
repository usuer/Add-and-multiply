extends RefCounted

const OCTOBER_CONVOY := preload("res://simulation/october_convoy.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "next_ford_convoy"
const FACT := "october_next_convoy"
const TITLE := "Следующий обоз у брода"
const FLOUR := 6
const RAMP_COST := {"gold": 3, "wood": 4}
const FERRY_COST := {"gold": 2}

static func terms(state: WorldState, visited: bool) -> Dictionary:
	var review: Dictionary = state.facts.get(OCTOBER_CONVOY.REVIEW_FACT, {})
	var register_id := str(review.get("register", ""))
	if not state.calendar.is_demo_complete() or register_id.is_empty() or state.facts.has(FACT):
		return {}
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var context := "У брода ждёт новый купеческий обоз. Везут шесть мер муки пекарям за рекой. Вода размыла спуск, телега с грузом теперь там не пройдёт."
	match register_id:
		"public":
			context += " Судебный писец принял накладную при двух старшинах. Пока они ждали копию, вода дошла до колеи. Спора о грузе больше нет."
		"joint":
			context += " Возчик и караульный вместе записали перегрузку в меньший воз. На этот раз номера старой и новой телеги есть в одной строке."
		"guild":
			context += " Пекарский цех принял муку первым. Двум пекарям вне цеха старшина велел ждать. Они показывают расписки, что внесли плату заранее."
		"weight_receipt":
			context += " По весовому листу совпали все шесть мер. На одном мешке сорвана метка. Караульный придержал эту меру до сверки с купцом."
	context += "\n\nПлотники могут укрепить спуск брёвнами. Лодочник сегодня успеет взять четыре меры. Если ждать спада воды, возчик перенесёт три меры на вьюках, а за остальными вернётся, когда снова можно будет проехать."
	if visited:
		context += " Мирон сверил груз и нашёл два вьюка у рыночных старшин. Через него можно провести четыре меры по распискам покупателей."
	var options := {
		"repair_ramp": _option("Укрепить спуск к броду", RAMP_COST, available),
		"ferry": _option("Нанять лодку на один рейс", FERRY_COST, available),
		"rotation": _option("Отправить три меры на вьюках, остальные оставить под навесом")
	}
	if visited:
		options["square_weights"] = _option("Принять муку при Мироне и отправить её на вьюках старшин")
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var review: Dictionary = state.facts.get(OCTOBER_CONVOY.REVIEW_FACT, {})
	var note := "Мирон раскладывает у весов расписки покупателей. «Шесть мер уже оплачены. Вот двое пекарей, которых в списке цеха нет, а здесь их подписи. Старшины дадут двух вьючных лошадей, если мы при выдаче отметим каждого получателя. Сегодня уйдут четыре меры»."
	if review.get("register") == "weight_receipt":
		note += " Купец узнаёт мешок без метки по двойному шву и подписывает ту же весовую запись. Эту меру тоже можно выдать."
	return note

static func choose(state: WorldState, choice_id: String, visited: bool) -> String:
	var option: Dictionary = terms(state, visited).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var review: Dictionary = state.facts.get(OCTOBER_CONVOY.REVIEW_FACT, {})
	var register_id := str(review["register"])
	var delivered := 0
	var crossing := ""
	var result := ""
	match choice_id:
		"repair_ramp":
			state.state_treasury -= RAMP_COST["gold"]
			state.resources["wood"] = int(state.resources.get("wood", 0)) - RAMP_COST["wood"]
			delivered = FLOUR - 1 if register_id == "weight_receipt" and not visited else FLOUR
			crossing = "ramp"
			result = "Плотники укрепили спуск до темноты. Возчик дважды прошёл брод с неполным возом. Пекари расписались за %s. По укреплённому спуску можно провести и следующий груз." % _flour_caption(delivered)
			if delivered < FLOUR:
				result += " Мешок без метки караульный так и не выпустил."
			_react(state, "rural", 3, "Плотники восстановили спуск к броду, пекари получили большую часть муки.")
		"ferry":
			state.state_treasury -= FERRY_COST["gold"]
			delivered = 4
			crossing = "ferry"
			result = "Лодочник взял четыре меры и отдал их пекарям на дальнем берегу. «За остальным пойдём, когда позовёте. Эту плату я взял за один рейс»."
			_react(state, "guilds", 2, "Купцы смогли сдать большую часть партии, погрузку оплатил двор.")
		"rotation":
			delivered = 3
			crossing = "rotation"
			result = "Возчик перевёл вьючных лошадей по мелкой воде. Три меры дошли, и ближайшая пекарня успела поставить хлеб. Второй пекарь закрыл ставни пораньше. Его доля пока осталась за рекой."
			_react(state, "rural", -1, "Только часть пекарей получила муку, остальные отложили выпечку.")
		"square_weights":
			delivered = 4
			crossing = "market_weights"
			result = "Купец и покупатели приложили подписи к весовой записи. Два вьюка отнесли четыре меры тем, чьи расписки проверили. Старшина пекарей пожал руку Мирону. «Пришлось принимать не по одному нашему списку. Покажите его теперь всем»."
			_react(state, "rural", 2, "Первые четыре меры распределили по подтверждённым распискам, включая покупателей вне цеха.")
			_react(state, "guilds", -2, "Рыночные старшины вмешались в выдачу, которую цех хотел провести сам.")
	var pending := FLOUR - delivered
	if pending > 0:
		result += " Купец оставил под навесом %s. Писец переписал, кому их ещё везти." % _flour_caption(pending)
	state.facts[FACT] = {
		"choice": choice_id, "register": register_id, "delivered": delivered, "pending": pending,
		"total": FLOUR, "crossing": crossing, "market_checked": visited
	}
	return result

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage
	}

static func _flour_caption(amount: int) -> String:
	return RESOURCE_PRICE.caption({"grain": amount}).replace("зерна", "муки")

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
