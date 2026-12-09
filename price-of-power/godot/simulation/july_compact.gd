extends RefCounted

const ENVOY := preload("res://simulation/july_envoy.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const FACT := "july_compact"
const CASE_ID := "july_route_compact"
const TITLE := "Подпись под летним пропуском"

static func terms(state: WorldState) -> Dictionary:
	var draft: Dictionary = state.facts.get(ENVOY.FACT, {})
	if state.facts.has(FACT) or draft.is_empty():
		return {}
	var context := "До открытия торга писцам нужны окончательные условия. " + str(draft["summary"])
	var options := {}
	match str(draft["draft"]):
		"reciprocal":
			context += "\n\nОтмар впустит согласованное число возов без платы. Арден примет столько же северных. Каждый возчик получит пропуск на один проход с грузом. Пропуска действуют до конца августа и не распространяются на вооружённые отряды."
			options["seal_reciprocal_register"] = _option("Скрепить обмен пропусками. Открыть торг возам Марки")
		"paid_toll":
			context += "\n\nТри монеты вносят один раз за август. Взамен три арденских воза могут провезти груз через заставу без дополнительной платы. У северных купцов встречных пропусков не будет."
			options["pay_for_transit"] = _option("Оплатить три пропуска до конца августа", {"gold": ENVOY.FIXED_FEE}, state.state_treasury)
		"domestic":
			context += "\n\nАрденские перевозчики готовы подвозить груз своим берегом. Подвоз займёт больше времени, зато пропуска с севера не нужны."
	var receipt: Dictionary = state.facts.get("july_receipt", {})
	if int(receipt.get("held_remaining", 0)) > 0:
		context += " Судьба старой задержанной партии остаётся на отдельном разборе."
	options["publish_domestic_schedule"] = _option("Объявить подвоз своим берегом. Не брать пропуска у Марки")
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var draft: Dictionary = state.facts[ENVOY.FACT]
	var receipt: Dictionary = state.facts["july_receipt"]
	var cost: Dictionary = option["cost"]
	var mode := "domestic"
	var quota := 0
	var gate_copies := false
	var review_first_load := false
	var domestic_route := ""
	var relation_change := 0
	var summary := ""
	var outcome := ""
	var scene := ""
	match choice_id:
		"seal_reciprocal_register":
			mode = "reciprocal"
			quota = int(draft["quota"])
			gate_copies = true
			review_first_load = bool(draft.get("review_first_load", false))
			relation_change = 4 if review_first_load else 3
			summary = "До конца августа Арден и Северная марка пропустят по %d воза друг друга без пошлины." % quota
			outcome = "%s Илва отдала караулам списки под двумя печатями. Местные купцы теперь ждут на торгу и соседей. «Пусть станут в общую очередь, — просит старшина. — Без отдельных ворот для гостей»." % summary
			if review_first_load:
				outcome += " Первую накладную оба писца сверят при возчике."
			scene = "Сменный караул получает две полоски с печатью. Для них выделяют первый разворот книги. «Пока места хватает. Дождёмся возчиков», — говорит старший."
			if quota == ENVOY.TRADE_LOADS:
				scene = "На заставе прибивают к двери копию договора. Молодой караульный обводит пальцем строку с числом возов. «Три за утро?» Старший снимает с полки чистую книгу. «На весь торг. Каждый прошедший сюда»."
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1, "Торг получил свободные рейсы в обе стороны. Местным купцам придётся делить места с торговцами Марки.")
		"pay_for_transit":
			mode = "paid"
			quota = ENVOY.TRADE_LOADS
			relation_change = 1
			summary = "За три монеты оплачены пропуска на три арденских воза до конца августа."
			outcome = "%s Илва принесла расписку. Для этих грузов сбор уже внесён. Северным купцам встречных пропусков не выдали." % summary
			scene = "Марек вешает на крюк три пропуска с северной печатью. «Первый снимем утром. А расписка пока у меня. Потом никто не скажет, что мы не платили»."
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1, "Двор заранее оплатил разрешения для арденских возчиков. Торг не обязался принимать возы Марки.")
		"publish_domestic_schedule":
			var crossing: Dictionary = state.facts.get("june_crossing", {})
			domestic_route = "road" if crossing.get("passable", false) else "river"
			summary = "Договор с Маркой на август не заключён. Возчики готовят подвоз по своему берегу."
			outcome = "Марек вывесил расписание для местных возчиков и лодочников. На август у северной заставы пропусков не взяли. Сколько муки привезут, покажет первый рейс."
			scene = "У весов висит доска без северной печати. Мельник подзывает возчика. «Если в субботу опоздаю, место пропадёт?» Тот зачёркивает мелом пустую строку. «Сначала довези один воз. Потом найдём место второму»."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 1, "Летний подвоз заказали местным артелям и деревенским возчикам.")
	state.state_treasury -= int(cost.get("gold", 0))
	var signed := mode != "domestic"
	if signed:
		state.diplomacy.record_agreement(state, "north_march", "july_" + choice_id, relation_change)
	state.facts[FACT] = {
		"choice": choice_id,
		"mode": mode,
		"quota": quota,
		"signed": signed,
		"until": "end_august" if signed else "",
		"gate_copies": gate_copies,
		"review_first_load": review_first_load,
		"domestic_route": domestic_route,
		"paid": cost.duplicate(),
		"legacy_toll_due": int(receipt.get("toll_due", 0)),
		"summary": summary,
		"closing_scene": scene
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var compact: Dictionary = state.facts.get(FACT, {})
	return str(compact.get("closing_scene", ""))

static func _option(title: String, cost: Dictionary = {}, treasury: int = 0) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortfall := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {
		"title": title if price.is_empty() else title + " · " + price,
		"enabled": shortfall.is_empty(),
		"reason": shortfall,
		"cost": cost
	}
