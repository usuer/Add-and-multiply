extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "august_market_convoy"
const FACT := "august_convoy"
const TITLE := "Мука к первому торгу"
const LOTS_TOTAL := 3
const BARGE_COST := 2
const MARCH := "north_march"

static func terms(state: WorldState) -> Dictionary:
	var compact: Dictionary = state.facts.get("july_compact", {})
	if compact.is_empty() or state.facts.has(FACT):
		return {}
	var options := {}
	var quota := _quota(compact)
	if quota > 0:
		options["honor_compact"] = _option("Отправить возчиков за мукой через заставу Марки по готовым пропускам")
	if _inspected(state):
		options["split_local_transfers"] = _option("Распределить местные партии между лодкой и телегами. На это утро освободить продавцов от платы за место")
	options["send_inland_wagons"] = _option("Поручить местным мельникам возить муку по нашим дорогам")
	options["charter_local_barge"] = _option("Нанять грузовую лодку для всех трёх партий местной муки", {"gold": BARGE_COST}, state.state_treasury)
	return {"title": TITLE, "context": _context(state, compact), "options": options}

static func visit_text(state: WorldState) -> String:
	var text := "Марта подводит вас к низкой дверьце у кладовой. «Пекари согласятся поставить здесь двух человек. Один примет мешки с лодки на рассвете, другой отвезёт к торгу. Дайте им первое место у склада и снимите на утро плату за прилавки. Остальные партии пойдут с местных мельниц на телегах»."
	if _inland_capacity(state) < 2:
		text += " Она указывает на верхнюю колею. «Ещё один воз к обеду доберётся. Для третьего у верхнего спуска лошади не хватит»."
	else:
		text += " «Двум возам даже место оставила. К обеду успеют, если пекари помогут с разгрузкой»."
	return text

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var compact: Dictionary = state.facts["july_compact"]
	var cost: Dictionary = option["cost"]
	var route := ""
	var ordered := LOTS_TOTAL
	var outcome := ""
	match choice_id:
		"honor_compact":
			route = "compact"
			ordered = _quota(compact)
			outcome = "Писарь сверяет число пропусков. «Их %d. На обратном пути держите копии при себе. Они на муку, которую привезёте на наш торг»." % ordered
			if ordered < LOTS_TOTAL:
				outcome += " Пекарей предупредили, что пропусков хватит только на часть заказа."
		"charter_local_barge":
			route = "river"
			outcome = "Хозяин лодки берёт задаток и вычёркивает из утреннего списка бочки. Вместо них он повезёт муку местных мельников. На нижнем причале для неё освободят три места под навесом."
		"send_inland_wagons":
			route = "road"
			outcome = "Мельники отправят возы по нашей стороне реки. У каждого возчика записали имя и час. «Кто позже приедет, пусть стучит в боковую дверь. На площади после обеда уже не протолкнуться», — велел амбарный писарь."
		"split_local_transfers":
			route = "split"
			outcome = "Пекари ставят двух своих людей у кладовой. За работу им отдали места на первом торгу без платы. Лодку будут принимать отдельно, чтобы телеги не ждали её у спуска."
	state.state_treasury -= int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"route": route,
		"ordered": ordered,
		"paid": cost.duplicate(),
		"compact_mode": str(compact.get("mode", "domestic")),
		"compact_used": choice_id == "honor_compact",
		"joint_copies": bool(compact.get("review_first_load", false)),
		"finished": false
	}
	return outcome

static func finish(state: WorldState) -> void:
	var trip: Dictionary = state.facts.get(FACT, {})
	if trip.is_empty() or trip.get("finished", false):
		return
	var delivered := int(trip["ordered"])
	var delay_cause := ""
	match str(trip["route"]):
		"compact":
			var minimum_goodwill := _gate_threshold(str(trip["compact_mode"]), bool(trip["joint_copies"]))
			if int(state.diplomacy.relations.get(MARCH, 0)) < minimum_goodwill:
				delivered = maxi(0, delivered - 1)
				delay_cause = "border_recheck"
			elif delivered < LOTS_TOTAL:
				delay_cause = "quota_limit"
		"road":
			delivered = _inland_capacity(state)
			if delivered < LOTS_TOTAL:
				delay_cause = "late_carts" if _lower_road_open(state) else "upper_road_queue"
		"split":
			delivered = mini(LOTS_TOTAL, _inland_capacity(state) + 1)
			if delivered < LOTS_TOTAL:
				delay_cause = "upper_road_queue"
	var fees := 0 if trip["route"] == "split" else delivered
	var summary := "К открытию большого торга приняли %d из %d партий муки. " % [delivered, LOTS_TOTAL]
	summary += _delivery_reason(str(trip["route"]), delay_cause)
	trip.merge({
		"finished": true,
		"delivered": delivered,
		"delayed": int(trip["ordered"]) - delivered,
		"shortage": LOTS_TOTAL - delivered,
		"market_fees": fees,
		"compact_delay": delay_cause == "border_recheck",
		"delay_cause": delay_cause,
		"summary": summary
	}, true)
	state.state_treasury += fees
	if delivered == LOTS_TOTAL:
		state.public_order = mini(100, state.public_order + 1)
	var reaction := 1 if delivered == LOTS_TOTAL else -1
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, reaction, summary)

static func arrival(state: WorldState) -> String:
	var trip: Dictionary = state.facts.get(FACT, {})
	if not trip.get("finished", false):
		return ""
	var text := str(trip["summary"])
	if int(trip.get("market_fees", 0)) > 0:
		text += " Сборщик взял плату за каждое занятое место. За утро в казне осталось %s торгового сбора." % RESOURCE_PRICE.caption({"gold": trip["market_fees"]})
	elif trip["route"] == "split":
		text += " По уговору за места в это утро платы не брали."
	return text

static func _context(state: WorldState, compact: Dictionary) -> String:
	var keeper := "Марта" if state.conversations.people_at("granary", state).has("granary_keeper") else "Амбарный писарь"
	var text := "В июле возчики проверили пути, теперь к большому торгу три пекаря заказали муку. %s просит решить, кто её повезёт. «Назовите путь сегодня. Иначе мельники пообещают одни и те же мешки вашим пекарям и тем, кто приехал раньше»." % keeper
	var quota := _quota(compact)
	if quota == 2:
		text += "\n\nАвгустовских пропусков Марки хватит на две партии покупной муки. Третья в договор не вошла."
	elif quota > 0:
		text += "\n\nПо июльскому договору Марка пропускает до %d партий покупной муки. За выданные пропуска второй раз платить не нужно." % quota
	else:
		text += "\n\nДоговора с Маркой на подвоз муки нет. Заказывать её можно у наших мельников."
	if quota > 0 and compact.get("review_first_load", false):
		text += " Первую накладную сверят писцы обоих берегов. Такая копия останется и у возчика."
	if quota > 0 and int(state.diplomacy.relations.get(MARCH, 0)) < _gate_threshold(str(compact.get("mode", "")), bool(compact.get("review_first_load", false))):
		text += " Сторож с переправы предупреждает, что северный караул сейчас подолгу проверяет чужие накладные."
	if _lower_road_open(state):
		text += " Нижняя дорога после июньских работ открыта, но телеги там проходят по одной."
	else:
		text += " Нижняя дорога ещё разбита. С верхнего спуска успеет меньше телег."
	if _has_haul_tables(state):
		text += " Приказчики уже умеют ставить сменных лошадей по походной ведомости. По суше успеет ещё один воз."
	elif not _lower_road_open(state) and _knows_upper_landing(state):
		text += " На пробном рейсе Ремиг проверил подход к верхнему спуску. Теперь он знает, где разминутся два воза."
	text += " Большая лодка примет весь местный заказ, если оплатить ей отдельный рейс."
	if _inspected(state):
		text += " У амбарного двора Марта показала, как разделить перевозку и не заставлять телеги ждать лодку."
	return text

static func _delivery_reason(route: String, cause: String) -> String:
	match cause:
		"border_recheck":
			return "Одним возом караул Марки занялся дольше обещанного. У возчика есть пропуск; по какой причине пришлось ждать, ему не записали."
		"quota_limit":
			return "Караул принял все выданные пропуска. Остальной заказ в соглашение не входил."
		"upper_road_queue":
			return "Оставшиеся телеги ждут места у верхнего спуска."
		"late_carts":
			return "Последняя телега доберётся, когда первый торг уже опустеет."
	match route:
		"compact": return "Пропуска сверили на заставе, покупную муку успели довезти к открытию."
		"river": return "Лодку разгрузили у нижнего причала до прихода первых покупателей."
		"split": return "Лодку и телеги приняли на разных площадках. Никому не пришлось ждать своей очереди у спуска."
	return "Мельники выставили сменных лошадей и довезли муку по нашей стороне реки."

static func _quota(compact: Dictionary) -> int:
	return clampi(int(compact.get("quota", 0)), 0, LOTS_TOTAL) if compact.get("signed", false) else 0

static func _gate_threshold(mode: String, joint_copies: bool) -> int:
	var goodwill := -15 if mode == "paid" else -5
	return goodwill - 8 if joint_copies else goodwill

static func _lower_road_open(state: WorldState) -> bool:
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	return bool(crossing.get("passable", false))

static func _has_haul_tables(state: WorldState) -> bool:
	return "field_logistics" in state.technology.unlocked

static func _knows_upper_landing(state: WorldState) -> bool:
	var trial: Dictionary = state.facts.get("july_trial", {})
	return trial.get("finished", false) and trial.get("route") == "split" \
		and trial.get("local_access_ready", false)

static func _inland_capacity(state: WorldState) -> int:
	var capacity := 2 if _lower_road_open(state) or _knows_upper_landing(state) else 1
	return capacity + 1 if _has_haul_tables(state) else capacity

static func _inspected(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("august_chapter", {})
	return not str(chapter.get("convoy_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, available: int = 0) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": available})
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
