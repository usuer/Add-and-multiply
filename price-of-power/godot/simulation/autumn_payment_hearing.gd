extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const WATCH_COST := 2
const TITLE := "За что заплатили лодочнику"

static func terms(state: WorldState) -> Dictionary:
	var facts := state.facts
	if facts.get("new_rule") != "public_law" or facts.has("autumn_payment_resolution"):
		return {}
	var context := ""
	match str(facts.get("autumn_court_detail", "")):
		"own_payment_answered":
			context = "Писарь читает лодочнику ваше прежнее объяснение. Тот слушает, пока не доходит до суммы, и кладёт рядом свою копию расписки. «Шесть монет. Столько и брал, чтобы держать лодки у причала на случай, если понадобятся княжеские люди»."
		"carrier_called":
			context = "Вызванный перевозчик явился к судьям со своим экземпляром расписки. «Мой знак, вот. Я держал лодки у причала для княжеских людей. За это взял шесть монет. За каждый рейс отдельно мне никто не платил»."
		_:
			return {}
	if facts.get("quiet_crossing_help", false):
		context += " В донесении Радомира есть запись о том, что лодки действительно отвели к вашему берегу."
	else:
		context += " Расписка подтверждает сумму. Подтверждения отдельного рейса в деле нет."
	context += "\n\nСудья готов записать назначение расхода. Он спрашивает, заканчивается ли на этом уговор. Лодочник согласен ещё неделю держать лодки у причала по открытому договору с именами, сроком и ценой."
	var requirements := {"gold": WATCH_COST}
	var price := RESOURCE_PRICE.caption(requirements)
	var shortage := RESOURCE_PRICE.shortfall(requirements, {"gold": state.state_treasury})
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"close_account": {"title": "Завершить расчёт без нового договора", "enabled": true},
			"contract_public_watch": {
				"title": "Внести в реестр недельное дежурство лодок · %s" % price,
				"enabled": shortage.is_empty(),
				"reason": shortage
			}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var record := "Судья внёс в расходное дело, что шесть монет заплатили за готовность лодок. Прежние выплаты и ночные приказы остались в отдельных делах."
	if state.facts.get("autumn_court_detail") == "carrier_called":
		record = "Марек принял для канцелярии копию показания лодочника. " + record
	if choice_id == "close_account":
		state.facts["autumn_payment_resolution"] = "closed_no_contract"
		_react(state, "guilds", 2, "Суд установил назначение выплаты, прежний уговор с лодочником закрыт.")
		_react(state, "military", -1, "Резервных лодок по прежнему уговору больше нет. Караул будет договариваться о рейсах по мере нужды.")
		return record + "\n\nЛодочник забрал свою копию. «Значит, завтра могу брать обычные грузы. Если понадоблюсь, пришлите человека до рассвета, пока лодки ещё здесь»."
	state.state_treasury -= WATCH_COST
	state.facts["autumn_payment_resolution"] = "registered_watch"
	_react(state, "military", 2, "Караул получил открытый договор на недельное дежурство лодок.")
	_react(state, "guilds", 1, "Писарь вывесил новый договор у причала. Видно, за что заплачено и до какого дня.")
	return record + "\n\nПисарь внёс новый договор отдельной строкой и выдал лодочнику две монеты за неделю дежурства. Старшина прочёл копию у причала. «Теперь я могу сказать возчикам, до какого дня занято место. Раньше это каждый узнавал от соседа»."

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
