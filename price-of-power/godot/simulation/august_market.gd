extends RefCounted

const CONVOY := preload("res://simulation/august_convoy.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "august_market_weights"
const FACT := "august_market"
const TITLE := "Кому верить у мучного ряда"

static func terms(state: WorldState) -> Dictionary:
	var trip: Dictionary = state.facts.get(CONVOY.FACT, {})
	if state.facts.has(FACT) or not trip.get("finished", false):
		return {}
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	var clerk_fee := 1 if "state_records" in state.technology.unlocked else 2
	var context := _context(state, trip, clerk_fee)
	var options := {}
	if _consulted_yarina(state):
		options["demonstrate_common_measure"] = _option("Сверить ковши при обеих лавках с меркой из амбаров")
	options.merge({
		"city_standard": _option("Оплатить городского поверщика и исправить расчёт по городской мерке", {"gold": clerk_fee}, available),
		"guild_standard": _option("Доверить сверку цеху и оставить его мерку до конца торга"),
		"hold_disputed_sale": _option("Приостановить спорную продажу до разбора. Остальным лавкам дать торговать")
	})
	var shortage := int(trip.get("shortage", 0))
	if shortage > 0:
		var grain := maxi(1, mini(mini(shortage, 2), int(available["grain"])))
		options["release_grain_to_bakers"] = _option("Выдать зерно пекарям, которые не получили муку. Жалобу разобрать позже", {"grain": grain}, available)
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var text := "Ярина ставит на стол два деревянных ковша. «Смотрите, ободки на одном месте, а донышки на разной высоте. Пекарь разницы у прилавка и не видел. У амбарного писаря есть мерка с городским клеймом. Оба продавца готовы прийти, если покажем всё сразу при них»."
	if "state_records" in state.technology.unlocked:
		text += " «И записи про их сделки на одном бланке. Писарь их сверит без новой книги»."
	return text

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var trip: Dictionary = state.facts[CONVOY.FACT]
	var shortage := int(trip["shortage"])
	var cost: Dictionary = option["cost"]
	var reference := ""
	var held_lots := 0
	var relief_orders := 0
	var summary := ""
	var outcome := ""
	match choice_id:
		"city_standard":
			reference = "city"
			summary = "Городской поверщик свёл цены к одной мерке и добрал недостающую муку для уже оплаченных покупок."
			outcome = "Поверщик при писаре насыпал муку из малого ковша в городскую мерку. Хозяин лавки увидел разницу и досыпал каждому пекарю недостающее. До конца торга цену у всех лавок пишут за городскую мерку. «Сколько внутри, столько и унесу», — говорит пекарь, завязывая мешок."
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 1, "Продажу сверили общим городским мерилом; недоданное по оплаченным покупкам отмерили на месте.")
		"guild_standard":
			reference = "guild"
			summary = "Лавка пересчитала покупки при старшем цеха. До конца торга проверку ведёт цех."
			outcome = "Старший цеха приносит большую мерку. Он отмеряет пекарям разницу, продавец принимает расчёт. Теперь приезжие могут ставить цену, только показав ковш цеховому старшему. У ряда ворчат: «Свои в цеху уже есть. Нам теперь каждый раз их ждать»."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 2, "Цеху доверили мерки на летнем торгу. Старший цеха провёл пересчёт в тот же день.")
			_react(state, "rural", -1, "Приезжим продавцам приходится ждать цехового старшего для проверки своей мерки.")
		"demonstrate_common_measure":
			reference = "witnessed_city"
			summary = "Два продавца публично сверили свои ковши с городской меркой и согласились на одинаковый объём."
			outcome = "Оба продавца подошли к столу, где лежит мерка с клеймом. Пекарь наполнил её горохом. В меньший ковш всё не вошло. Продавец убирает свой ковш под прилавок. «Ладно. Досыплю, сколько не хватило». Писарь записал, что до конца торга все лавки меряют одним объёмом."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 1, "Две лавки пересчитали покупки при свидетелях. Собственные мерки сверили с городской без отдельного сбора.")
		"hold_disputed_sale":
			held_lots = mini(1, int(trip["delivered"]))
			shortage += held_lots
			summary = "Спорную муку отложили до разбора. По остальным покупкам торг продолжился."
			outcome = "Писарь прикрепил к спорным мешкам дощечку с именами сторон. Их пока не продают. Остальные лавки остались открыты. Пекарь завязывает пустой мешок. «До завтра подожду. Потом мой хлеб уже у соседа купят»."
			_react(state, "guilds", -1, "Для спорной муки пока нет расчёта. Пекарь ждёт разбора с продавцом.")
		"release_grain_to_bakers":
			relief_orders = int(cost["grain"])
			shortage -= relief_orders
			summary = "Зерно из амбаров заменило задержанную муку. Заказов на выпечку обеспечено — %d. Спор о мучных мерках остался." % relief_orders
			outcome = "Из амбаров отправили зерно на городскую мельницу. Мельник взялся смолоть его к утру. Жалобу на лавку записали отдельно. «Хлеб будет, — говорит пекарь, — а что с моей покупкой, всё равно спрошу»."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 1, "Из амбаров выдали зерно, чтобы исполнить часть задержанных заказов. Расчёт с мучной лавкой ещё нужно сверить.")
	state.state_treasury -= int(cost.get("gold", 0))
	if relief_orders > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - relief_orders
	var resolved := not reference.is_empty()
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"dispute_resolved": resolved,
		"shared_weights": resolved,
		"reference_measure": reference,
		"held_lots": held_lots,
		"relief_orders": relief_orders,
		"shortage": shortage,
		"summary": summary
	}
	return outcome

static func _context(state: WorldState, trip: Dictionary, clerk_fee: int) -> String:
	var keeper := "Ярине" if state.conversations.people_at("market", state).has("zlata") else "рыночному старосте"
	var text := "Пекарь приносит %s два ковша из соседних мучных лавок. Платил одинаково, а муки получил разное количество. Он просит, чтобы продавец досыпал оплаченное. Двору нужно назначить, кто сравнит ковши и по какой мерке торговать дальше." % keeper
	var shortage := int(trip["shortage"])
	if shortage > 0:
		text += "\n\nТоргу уже не хватило %d из %d заказанных партий муки. Из амбаров можно дать зерно на выпечку взамен части задержанной муки. Тогда пекари успеют растопить печи утром, а спор с лавкой придётся решать отдельно." % [shortage, CONVOY.LOTS_TOTAL]
	else:
		text += "\n\nВсе три заказа довезли к торгу. Муки хватит, если продавцы исправят расчёт."
	text += " Городской поверщик берёт плату за работу и сверку покупок. Цех берётся за это бесплатно, если его старший до конца торга будет утверждать мерки приезжим."
	if clerk_fee == 1:
		text += " Общая писцовая книга уже заведена. За перепись платить не надо."
	if _consulted_yarina(state):
		text += " После разговора с Яриной обе лавки готовы сверить ковши у городских весов."
	return text

static func _consulted_yarina(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("august_chapter", {})
	return not str(chapter.get("weights_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
