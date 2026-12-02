extends RefCounted

const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "lowland_relief"
const FIRST_PERIOD := 2
const LAST_ORDER_PERIOD := 5
const SHIPMENT := 6
const CROWN_COST := 2
const GUILD_WOOD := 3
const REPAYMENT := 5
const CREDIT_PERIODS := 2
const COURT_TRAVEL := 1
const GUILD_TRAVEL := 2
const RIVER_TRAVEL := 1
const MONTHS: Array[String] = ["марта", "апреля", "мая", "июня", "июля", "августа"]
const PERIODS: Array[String] = ["начало", "середина", "конец"]
const PERIODS_GENITIVE: Array[String] = ["начала", "середины", "конца"]
const TRACKING_STOPS := {"granary": "granary_keeper", "market": "zlata", "embassy": "vardan", "castle": "secretary"}

static func available(state: WorldState) -> bool:
	return not tracking(state).is_empty()

static func vardan_on_map(state: WorldState) -> bool:
	return not case_for(state, "vardan").is_empty()

static func payment_deadline(state: WorldState) -> String:
	var record := _record(state)
	if _credit_open(state, record) and _is_present(state, "vardan"):
		return _period_text(int(record["due_cycle"]), true)
	return ""

static func first_stop_pending(state: WorldState) -> bool:
	var record := _record(state)
	return _order_open(state, record) and not bool(record.get("weighed", false)) and _is_present(state, "granary_keeper")

static func tracking(state: WorldState) -> Dictionary:
	if state.calendar.is_demo_complete():
		return {}
	var record := _record(state)
	if first_stop_pending(state):
		var hint := "Гаврила ждёт зерно. Начните с Марты в амбарах."
		if state.calendar.cycle == LAST_ORDER_PERIOD:
			hint = "Последний период для отправки. Начните с Марты в амбарах."
		return _tracked("weigh", hint, ["granary"])
	if _order_open(state, record):
		var stops: Array[String] = []
		for location_id: String in TRACKING_STOPS:
			if not case_for(state, TRACKING_STOPS[location_id]).is_empty():
				stops.append(location_id)
		if not stops.is_empty():
			var hint := "Выберите, кто повезёт зерно."
			if state.calendar.cycle == LAST_ORDER_PERIOD:
				hint = "Последний период для отправки. Выберите, кто повезёт зерно."
			return _tracked("choose", hint, stops)
	if _in_transit(record):
		var carrier: String = {"court": "Княжеские подводы", "guild": "Подводы Ярины", "river": "Лодки Вардана"}.get(record["route"], "Обоз")
		var hint := "Зерно в пути. %s · ожидаемая доставка %s." % [carrier, _period_text(int(record["delivery_cycle"]))]
		var stops: Array[String] = []
		if _is_present(state, "granary_keeper"):
			stops.append("granary")
		return _tracked("in_transit", hint, stops)
	var receipt_holder := _receipt_holder(state) if _receipt_open(record) else ""
	if _credit_open(state, record) and _is_present(state, "vardan"):
		var due := int(record["due_cycle"])
		if receipt_holder.is_empty() or due == state.calendar.cycle:
			var hint := "Осталось рассчитаться с Варданом во дворе послов до %s включительно." % _period_text(due, true)
			return _tracked("credit", hint, ["embassy"])
	if not receipt_holder.is_empty():
		var prefix := "Зерно доставлено."
		match str(record.get("credit", "")):
			"paid": prefix = "С Варданом рассчитались."
			"berth": prefix = "Причал предоставлен Вардану."
		if receipt_holder == "granary_keeper":
			return _tracked("receipt", "%s В амбарах ждёт расписка Гаврилы." % prefix, ["granary"])
		return _tracked("receipt", "%s Расписка Гаврилы у Марека в замке." % prefix, ["castle"])
	return {}

static func _tracked(stage: String, status: String, stops: Array[String]) -> Dictionary:
	return {"title": "Обоз для Гаврилы", "status": status, "stops": stops, "stage": stage}

static func case_for(state: WorldState, person_id: String) -> Dictionary:
	if state.calendar.is_demo_complete() or not _is_present(state, person_id):
		return {}
	var record := _record(state)
	if _receipt_open(record) and person_id == _receipt_holder(state):
		var brief := "Марта достаёт записку Гаврилы из-за ремешка на весах. «Он велел отдать вам. Я сверила отметки. Все шесть мер доехали»."
		if person_id == "secretary":
			brief = "Марек открывает книгу поставок. В ней лежит записка Гаврилы. «Все шесть мер доехали. Вот, прочтите сами»."
		return _case("Обоз дошёл", brief, {"relief_read_receipt": _option("Прочитать расписку Гаврилы")})
	if person_id == "granary_keeper" and _in_transit(record):
		return _case("Обоз в пути", _transit_brief(state, record), {})
	if person_id == "vardan" and _credit_open(state, record):
		return _case("Расчёт за зерно", "Вардан кладёт перед вами расписку Гаврилы. «Все шесть мер на месте. Теперь мой черёд спросить про уговор». До %s включительно можно заплатить пять монет. Иначе до осенней выдачи его зерновые лодки первыми разгружаются у одного причала. Досмотр остаётся общим." % _period_text(int(record["due_cycle"]), true), {
			"relief_repay": _option("Вернуть Вардану %s" % RESOURCE_PRICE.caption({"gold": REPAYMENT}),
				RESOURCE_PRICE.shortfall({"gold": REPAYMENT}, {"gold": state.state_treasury})),
			"relief_grant_berth": _option("Подтвердить приоритет у одного зернового причала")
		})
	if not _order_open(state, record):
		return {}
	match person_id:
		"granary_keeper":
			if not bool(record.get("weighed", false)):
				return _case("Зерно для дальних деревень", "Марта отодвигает мел с края весов. «Гаврила просит шесть мер. По книге должно хватить. Хотите, пройдём между закромами и сами взвесим то, что можно выдать?»", {
					"relief_weigh": _option("Взвесить остаток зерна")
				})
			var grain := int(state.resources.get("grain", 0))
			var cost := {"grain": SHIPMENT, "gold": CROWN_COST}
			var reason := RESOURCE_PRICE.shortfall(cost, {"grain": grain, "gold": state.state_treasury})
			return _case("Княжеские подводы", "В амбаре %s. Марта знает возчика, который свезёт ровно шесть мер к Гавриле за один период. «Возьмёт две монеты вперёд. Если договоритесь с Яриной или на реке, оставлю мешки здесь до вашего слова»." % _measure_text(grain), {
				"relief_send_court": _option("Отправить княжеские подводы\n%s · %d период" % [RESOURCE_PRICE.caption(cost), COURT_TRAVEL], reason)
			})
		"zlata":
			var cost := {"grain": SHIPMENT, "wood": GUILD_WOOD}
			var reason := RESOURCE_PRICE.shortfall(cost, state.resources)
			return _case("Подводы с рынка", "Ярина показывает подводы у навеса. «Одолжу. Только у этой борт гуляет, а у той настил прогнил. Дайте досок, мои люди починят. Зерно заберём из вашего амбара. У Гаврилы будем за два периода».\n\nОна хочет сама вести выдачу, чтобы старосты видели, кто дал подводы.", {
				"relief_send_guild": _option("Поручить доставку Ярине\n%s · %d периода" % [RESOURCE_PRICE.caption(cost), GUILD_TRAVEL], reason)
			})
		"vardan":
			return _case("Зерно в долг с пристани", "Вардан приехал во двор послов с узлом пробного зерна. «Шесть мер у меня уже в лодках. Пока возчики меняют колёса, мои дойдут до Гаврилы за один период. Сегодня ничего не возьму».\n\nПосле доставки он даст два периода на возврат пяти монет. Если не платить, его зерновые лодки до осенней выдачи получат приоритет у одного причала. Караул будет проверять груз как обычно.", {
				"relief_send_river": _option("Принять зерно Вардана в долг\nБез предоплаты · %d период · потом %s или приоритет у причала" % [RIVER_TRAVEL, RESOURCE_PRICE.caption({"gold": REPAYMENT})])
			})
	return {}

static func choose(state: WorldState, person_id: String, option_id: String) -> String:
	if not state.can_govern():
		return ""
	var case := case_for(state, person_id)
	var options: Dictionary = case.get("options", {})
	var option: Dictionary = options.get(option_id, {})
	if option.is_empty() or bool(option.get("disabled", false)):
		return ""
	var record := _record(state)
	match option_id:
		"relief_weigh":
			record["weighed"] = true
			state.facts[CASE_ID] = record
			return "Вы с Мартой сверили вес. Сейчас в запасе %s. «Зерно выдадим, когда решите, чьи будут подводы»." % _measure_text(int(state.resources.get("grain", 0)))
		"relief_read_receipt":
			record["receipt_read"] = true
			return _receipt_for(str(record["route"]))
		"relief_send_court":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - SHIPMENT
			state.state_treasury -= CROWN_COST
			_dispatch(state, record, "court", COURT_TRAVEL)
			return "Марта отмерила зерно и перевязала мешки княжеской бечевой. Возчик взял две монеты и копию списка. Гаврила встретит его на дороге в следующем периоде."
		"relief_send_guild":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - SHIPMENT
			state.resources["wood"] = int(state.resources.get("wood", 0)) - GUILD_WOOD
			_dispatch(state, record, "guild", GUILD_TRAVEL)
			return "Ярина позвала плотника и распорядилась подогнать подводы к амбару. «Старостам скажу, зерно княжеское, подводы наши. Пока мои люди настил переберут, успеете передать Гавриле весть»."
		"relief_send_river":
			_dispatch(state, record, "river", RIVER_TRAVEL)
			return "Вардан отдал узел человеку у двери. «Дайте ему знак, и отчалим. Когда Гаврила распишется, я подожду две смены. Вернёте пять монет — и сочтёмся»."
		"relief_repay":
			state.state_treasury -= REPAYMENT
			record["credit"] = "paid"
			return "Вардан пересчитал монеты и отдал расписку. «Уговор закрыт. В Долинной области теперь знают, у кого есть лодки. За следующим обозом они, может, и сами придут»."
		"relief_grant_berth":
			_grant_berth(state, record)
			return "Писарь отнёс копию договора смотрителю пристани. До осени зерновые лодки Вардана получают первое место у одного причала. Чужие грузы и досмотр идут по общим правилам."
	return ""

static func update(state: WorldState) -> Array[Dictionary]:
	var reports: Array[Dictionary] = []
	var record := _record(state)
	var cycle := state.calendar.cycle
	var route := str(record.get("route", ""))
	if _order_open(state, record) and not bool(record.get("announced", false)):
		record["announced"] = true
		state.facts[CASE_ID] = record
		reports.append({"title": "Гавриле нужен обоз", "text": "Лада передала просьбу дальних деревень. Гаврила ещё ждёт шесть мер зерна. Чтобы узнать, что можно выдать, найдите Марту в амбарах."})
	if _in_transit(record) and cycle >= int(record["delivery_cycle"]):
		reports.append(_deliver(state, record, route))
	if record.get("credit") == "open" and cycle > int(record["due_cycle"]):
		_grant_berth(state, record)
		reports.append({"title": "Уговор с Варданом вступил в силу", "text": "К сроку пять монет не принесли. Смотритель пристани передвинул зерновые лодки Вардана к оговорённому причалу. До осени их там разгружают первыми, досмотр для всех остался прежним."})
	if cycle == LAST_ORDER_PERIOD + 1 and _needs_help(state) and route.is_empty() \
		and state.opening_decision.resolved_cycle <= LAST_ORDER_PERIOD and not bool(record.get("missed", false)):
		record["missed"] = true
		state.facts[CASE_ID] = record
		(state.factions["rural"] as FactionState).react(cycle, -3, "Дальние деревни не дождались обоза и нашли муку сами.")
		reports.append({"title": "Гаврила больше не ждёт обоз", "text": "Лада вернулась с дороги одна. Гаврила сказал, что дальше ждать не может: селяне заняли муку у соседей и отдали им семенное зерно в залог."})
	return reports

static func _record(state: WorldState) -> Dictionary:
	return state.facts.get(CASE_ID, {})

static func _needs_help(state: WorldState) -> bool:
	return state.opening_decision.status == OpeningDecision.Status.RESOLVED and state.opening_decision.grain_response in ["partial", "defer"]

static func _order_open(state: WorldState, record: Dictionary) -> bool:
	return _needs_help(state) and state.calendar.cycle >= FIRST_PERIOD and state.calendar.cycle <= LAST_ORDER_PERIOD \
		and str(record.get("route", "")).is_empty() and not bool(record.get("missed", false))

static func _in_transit(record: Dictionary) -> bool:
	return record.has("route") and not bool(record.get("delivered", false))

static func _receipt_open(record: Dictionary) -> bool:
	return bool(record.get("delivered", false)) and not bool(record.get("receipt_read", false))

static func _receipt_holder(state: WorldState) -> String:
	if _is_present(state, "granary_keeper"):
		return "granary_keeper"
	return "secretary" if _is_present(state, "secretary") else ""

static func _is_present(state: WorldState, person_id: String) -> bool:
	return state.characters.has(person_id) and COURT_AUTHORITY.is_present(state, person_id)

static func _credit_open(state: WorldState, record: Dictionary) -> bool:
	return record.get("credit") == "open" and state.calendar.cycle <= int(record.get("due_cycle", 0))

static func _case(title: String, brief: String, options: Dictionary) -> Dictionary:
	return {"id": CASE_ID, "title": title, "brief": brief, "options": options}

static func _option(title: String, reason: String = "") -> Dictionary:
	return {"title": title, "disabled": not reason.is_empty(), "reason": reason}

static func _dispatch(state: WorldState, record: Dictionary, route: String, periods: int) -> void:
	record["route"] = route
	record["delivery_cycle"] = state.calendar.cycle + periods
	state.facts[CASE_ID] = record
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "lowland_relief_dispatched", "route": route})

static func _deliver(state: WorldState, record: Dictionary, route: String) -> Dictionary:
	record["delivered"] = true
	var rural := state.factions["rural"] as FactionState
	var cycle := state.calendar.cycle
	var narrative := ""
	match route:
		"court":
			rural.react(cycle, 5, "Княжеские подводы доставили шесть мер в дальние деревни.")
			narrative = "Гаврила принял шесть мер и сам проводил подводы к мельнице. «Муку нынче делили до темноты. Было бы завтра, отдали бы семенное в залог». Он передал Марте расписку с отметками дворов."
		"guild":
			rural.react(cycle, 4, "Подводы Ярины доставили шесть мер в дальние деревни.")
			(state.factions["guilds"] as FactionState).react(cycle, 2, "Старосты записали, что обоз дошёл при помощи цеховых подвод.")
			narrative = "Ярина дошла с подводами до мельницы. Гаврила принял шесть мер, потом попросил назвать перед дворами, кто дал зерно и кто вёз. Староста соседнего села уже спросил у Ярины, возьмёт ли она обратно его мешки с шерстью."
		"river":
			rural.react(cycle, 4, "На лодках Вардана к Гавриле доставили шесть мер зерна.")
			record["credit"] = "open"
			record["due_cycle"] = int(record["delivery_cycle"]) + CREDIT_PERIODS
			state.facts["vardan_relief_leverage"] = "supplied"
			narrative = "Лодочники Вардана выгрузили все шесть мер у нижней мельницы. Помощник Гаврилы спросил их, можно ли в другой раз взять там же в долг. Вардан ждёт во дворе послов. Вернуть пять монет можно до %s включительно." % _period_text(int(record["due_cycle"]), true)
	return {"title": "Зерно у Гаврилы", "text": narrative}

static func _grant_berth(state: WorldState, record: Dictionary) -> void:
	record["credit"] = "berth"
	state.facts["vardan_relief_leverage"] = "berth"
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -2, "У Вардана до осенней выдачи есть приоритет разгрузки зерна у одного причала.")

static func _transit_brief(state: WorldState, record: Dictionary) -> String:
	var date := _period_text(int(record["delivery_cycle"]))
	var carrier: String = {"court": "княжеских подвод", "guild": "подвод Ярины", "river": "лодок Вардана"}.get(record["route"], "")
	var text := "Марта показывает отправную запись. «Весть от %s ждём к сроку — %s. Пока выдачу за полученную не провожу»." % [carrier, date]
	if state.calendar.cycle > LAST_ORDER_PERIOD:
		text += " Новый обоз на этот срок уже не успел бы."
	return text

static func _receipt_for(route: String) -> String:
	match route:
		"court":
			return "«Все шесть мер дошли. Люди просили передать, что в этот раз увидели мешки прежде, чем их записали выданными. Гаврила»."
		"guild":
			return "«Приняли все шесть мер. При людях записали, что зерно ваше, а Ярина дала подводы. Её уже спрашивают про следующую дорогу. Гаврила»."
		"river":
			return "«Приняли шесть мер на лодках Вардана. Попросили у его человека знак, чтобы в другой раз самим найти причал. Гаврила»."
	return ""

static func _period_text(cycle: int, genitive: bool = false) -> String:
	var index := maxi(0, cycle - 1)
	@warning_ignore("integer_division")
	var month := mini(MONTHS.size() - 1, index / PERIODS.size())
	var period := index % PERIODS.size()
	return "%s %s" % [PERIODS_GENITIVE[period] if genitive else PERIODS[period], MONTHS[month]]

static func _measure_text(amount: int) -> String:
	var word := "мер"
	if amount % 100 not in [11, 12, 13, 14]:
		match amount % 10:
			1: word = "мера"
			2, 3, 4: word = "меры"
	return "%d %s" % [amount, word]
