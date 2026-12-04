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
		var hint := "Гаврила ждёт шесть мер. Начните с Марты в амбарах."
		if state.calendar.cycle == LAST_ORDER_PERIOD:
			hint = "Последний срок отправки. Начните с Марты в амбарах."
		return _tracked("weigh", hint, ["granary"])
	if _order_open(state, record):
		var stops: Array[String] = []
		for location_id: String in TRACKING_STOPS:
			if not case_for(state, TRACKING_STOPS[location_id]).is_empty():
				stops.append(location_id)
		if not stops.is_empty():
			var hint := "Выберите, кто повезёт новое зерно Гавриле."
			if state.calendar.cycle == LAST_ORDER_PERIOD:
				hint = "Последний срок отправки. Выберите, кто повезёт зерно."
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
		var brief := "Марта достаёт из книги выдач расписку Гаврилы. «Все шесть мер нового груза у него. Сам прочти, он внизу ещё приписал»."
		if person_id == "secretary":
			brief = "Марек достаёт расписку за новый груз. «Гаврила принял все шесть мер. Вот подпись, а вот его записка вам»."
		return _case("Обоз дошёл", brief, {"relief_read_receipt": _option("Прочитать расписку Гаврилы")})
	if person_id == "granary_keeper" and _in_transit(record):
		return _case("Обоз в пути", _transit_brief(state, record), {})
	if person_id == "vardan" and _credit_open(state, record):
		return _case("Расчёт за зерно", "Гаврила подтвердил, что шесть мер пришли. Вардан кладёт расписку перед вами. «За зерно я взялся, деньги вперёд не просил. Вы можете заплатить пять монет до %s включительно».\n\nЕсли не заплатить, лодки Вардана с зерном до осени будут разгружать первыми у одного причала. Остальные купцы будут ждать. Проверять груз продолжат как обычно." % _period_text(int(record["due_cycle"]), true), {
			"relief_repay": _option("Вернуть Вардану %s" % RESOURCE_PRICE.caption({"gold": REPAYMENT}),
				RESOURCE_PRICE.shortfall({"gold": REPAYMENT}, {"gold": state.state_treasury})),
			"relief_grant_berth": _option("Подтвердить приоритет у одного зернового причала")
		})
	if not _order_open(state, record):
		return {}
	match person_id:
		"granary_keeper":
			if not bool(record.get("weighed", false)):
				var request := "Ближним деревням уже отправили восемь мер. Дальним Гаврила просит шесть."
				if state.opening_decision.grain_response == "defer":
					request = "После отсрочки Гаврила просит хотя бы шесть мер для дальних дворов, где кончается мука."
				return _case("Зерно для дальних деревень", "Смотрительница амбаров Марта кладёт письмо у весов. «%s Это новая весенняя выдача. Зимний обоз разбирайте по старым накладным».\n\nМарта просит сперва сверить остаток на весах. Взвешивание ничего не тратит, а перевозчика можно выбрать потом." % request, {
					"relief_weigh": _option("Взвесить запас без отправки обоза")
				})
			var grain := int(state.resources.get("grain", 0))
			var cost := {"grain": SHIPMENT, "gold": CROWN_COST}
			var reason := RESOURCE_PRICE.shortfall(cost, {"grain": grain, "gold": state.state_treasury})
			return _case("Княжеские подводы", "Марта показывает запись весов. «В амбаре %s. Возчик готов забрать шесть мер. За подводы — две монеты сейчас, расписка от Гаврилы — по прибытии». Можно пока ничего не отдавать и сравнить условия на рынке и во дворе послов." % _measure_text(grain), {
				"relief_send_court": _option("Отправить княжеские подводы\n%s · %s" % [RESOURCE_PRICE.caption(cost), _travel_text(COURT_TRAVEL)], reason)
			})
		"zlata":
			var cost := {"grain": SHIPMENT, "wood": GUILD_WOOD}
			var reason := RESOURCE_PRICE.shortfall(cost, state.resources)
			return _case("Подводы с рынка", "Ярина, хозяйка мастерских, показывает на подводы у навеса. «За дорогу денег не возьму. Дайте досок на починку колёс и шесть мер зерна из амбара. При выдаче запишем, что зерно княжеское, а подводы дали мои люди».", {
				"relief_send_guild": _option("Поручить доставку Ярине\n%s · %s" % [RESOURCE_PRICE.caption(cost), _travel_text(GUILD_TRAVEL)], reason)
			})
		"vardan":
			return _case("Зерно в долг с пристани", "Речной торговец Вардан предлагает шесть мер со своих лодок. «Княжеские мешки не нужны. Вперёд не беру. Как Гаврила распишется, вернёте пять монет. Подожду около двадцати дней».\n\nЕсли денег к сроку не будет, Вардан получит первую очередь на разгрузку зерна у одного причала до осени. Купцы будут ждать за его лодками, а смотритель всё равно проверит груз.", {
				"relief_send_river": _option("Принять зерно Вардана в долг\nБез предоплаты · %s до доставки · затем %s или первая очередь у причала" % [_travel_text(RIVER_TRAVEL), RESOURCE_PRICE.caption({"gold": REPAYMENT})])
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
			var grain := int(state.resources.get("grain", 0))
			if grain < SHIPMENT:
				var warning := "Марта записывает остаток. «В амбаре %s. На груз Гавриле этого не хватит»." % _measure_text(grain)
				if _is_present(state, "vardan"):
					warning += " У Вардана можно спросить про зерно с его лодок."
				return warning
			return "Марта пишет в книге: %s. Мешки остаются в амбаре. Теперь можно выбрать перевозчика." % _measure_text(grain)
		"relief_read_receipt":
			record["receipt_read"] = true
			return _receipt_for(str(record["route"]))
		"relief_send_court":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - SHIPMENT
			state.state_treasury -= CROWN_COST
			_dispatch(state, record, "court", COURT_TRAVEL)
			return "Возчик взял две монеты и увёз шесть мер зерна. Марта послала Гавриле весть: «Ждите обоз, как договорились. Как примете, пришлите расписку»."
		"relief_send_guild":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - SHIPMENT
			state.resources["wood"] = int(state.resources.get("wood", 0)) - GUILD_WOOD
			_dispatch(state, record, "guild", GUILD_TRAVEL)
			return "Ярина передала доски плотнику и приняла шесть мер зерна из амбара. «Около двадцати дней до Гаврилы. Я сама ему скажу, чьё зерно мы привезли»."
		"relief_send_river":
			_dispatch(state, record, "river", RIVER_TRAVEL)
			return "Вардан отдал лодочникам записку на шесть мер. «Пять монет попрошу после расписки. Если не заплатите в срок, смотритель даст нам первое место у зернового причала»."
		"relief_repay":
			state.state_treasury -= REPAYMENT
			record["credit"] = "paid"
			return "Вардан пересчитал монеты и отдал расписку. «Уговор закрыт. В Долинной области теперь знают, у кого есть лодки. За следующим обозом они, может, и сами придут»."
		"relief_grant_berth":
			_grant_berth(state, record)
			return "Писарь передал распоряжение на пристань. Долг закрыт. До осени лодки Вардана с зерном разгружают первыми у одного причала. Досмотр остаётся общим."
	return ""

static func update(state: WorldState) -> Array[Dictionary]:
	var reports: Array[Dictionary] = []
	var record := _record(state)
	var cycle := state.calendar.cycle
	var route := str(record.get("route", ""))
	if _order_open(state, record) and not bool(record.get("announced", false)):
		record["announced"] = true
		state.facts[CASE_ID] = record
		reports.append({"title": "Гавриле нужен обоз", "text": _order_notice(state)})
	if _in_transit(record) and cycle >= int(record["delivery_cycle"]):
		reports.append(_deliver(state, record, route))
	if record.get("credit") == "open" and cycle > int(record["due_cycle"]):
		_grant_berth(state, record)
		reports.append({"title": "Уговор с Варданом вступил в силу", "text": "Пять монет в срок не вернули. До осени смотритель будет разгружать лодки Вардана с зерном первыми у одного причала. Досмотр остаётся общим."})
	if cycle == LAST_ORDER_PERIOD + 1 and _needs_help(state) and route.is_empty() \
		and state.opening_decision.resolved_cycle <= LAST_ORDER_PERIOD and not bool(record.get("missed", false)):
		record["missed"] = true
		state.facts[CASE_ID] = record
		(state.factions["rural"] as FactionState).react(cycle, -3, "Дальние деревни не дождались обоза и нашли муку сами.")
		reports.append({"title": "Гаврила больше не ждёт обоз", "text": "Обоз в срок не отправили. Гаврила сообщил Ладе, что деревни заняли муку у соседей и оставили им семенное зерно в залог."})
	return reports

static func _record(state: WorldState) -> Dictionary:
	return state.facts.get(CASE_ID, {})

static func _order_notice(state: WorldState) -> String:
	var text := "Лада передала мартовское письмо Гаврилы. Дальним деревням нужно шесть мер зерна."
	if _is_present(state, "granary_keeper"):
		return text + " Спросите Марту в амбарах, сколько можно выдать."
	var contacts := PackedStringArray()
	if _is_present(state, "zlata"):
		contacts.append("Яриной на рынке")
	if _is_present(state, "vardan"):
		contacts.append("Варданом во дворе послов")
	if contacts.is_empty():
		return text + " Возчиков для этого груза пока нет."
	return text + " Марты в амбарах нет. Обсудите доставку с " + " или ".join(contacts) + "."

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
			narrative = "Княжеский обоз доставил шесть мер к мельнице. Гаврила передал Марте расписку. «Ещё день, и пришлось бы закладывать зерно для посева»."
		"guild":
			rural.react(cycle, 4, "Подводы Ярины доставили шесть мер в дальние деревни.")
			(state.factions["guilds"] as FactionState).react(cycle, 2, "Старосты записали, что обоз дошёл при помощи цеховых подвод.")
			narrative = "Ярина доставила все шесть мер. При выдаче Гаврила объявил, что зерно дал князь, а подводы Ярина. Старосты уже спрашивают у неё про следующий рейс."
		"river":
			rural.react(cycle, 4, "На лодках Вардана к Гавриле доставили шесть мер зерна.")
			record["credit"] = "open"
			record["due_cycle"] = int(record["delivery_cycle"]) + CREDIT_PERIODS
			state.facts["vardan_relief_leverage"] = "supplied"
			narrative = "Лодки Вардана доставили шесть мер Гавриле. Вардан ждёт во дворе послов. Вернуть пять монет можно до %s включительно." % _period_text(int(record["due_cycle"]), true)
	return {"title": "Зерно у Гаврилы", "text": narrative}

static func _grant_berth(state: WorldState, record: Dictionary) -> void:
	record["credit"] = "berth"
	state.facts["vardan_relief_leverage"] = "berth"
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -2, "У Вардана до осенней выдачи есть приоритет разгрузки зерна у одного причала.")

static func _transit_brief(state: WorldState, record: Dictionary) -> String:
	var date := _period_text(int(record["delivery_cycle"]))
	var carrier: String = {"court": "княжеских подвод", "guild": "подвод Ярины", "river": "лодок Вардана"}.get(record["route"], "")
	var text := "Марта показывает запись об отправке. «Срок прибытия %s — %s. Пока расписки от Гаврилы нет»." % [carrier, date]
	if state.calendar.cycle > LAST_ORDER_PERIOD:
		text += " Новый обоз на этот срок уже не успел бы."
	return text

static func _receipt_for(route: String) -> String:
	match route:
		"court":
			return "«Все шесть мер дошли. Весенние мешки мы пересчитали у мельницы и расписались. За зимний обоз такой расписки у меня нет. Гаврила»."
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

static func _travel_text(periods: int) -> String:
	return "около %d дней" % (periods * 10)
