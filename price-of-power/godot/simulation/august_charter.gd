extends RefCounted

const REVIEW := preload("res://simulation/august_review.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "august_summer_charter"
const FACT := "august_charter"
const TITLE := "Как встречать осенний торг"
const NEIGHBOR := "north_march"
const THROUGH := REVIEW.HEARING_DATE

static func terms(state: WorldState) -> Dictionary:
	var review: Dictionary = state.facts.get(REVIEW.FACT, {})
	if state.facts.has(FACT) or review.is_empty():
		return {}
	var compact: Dictionary = state.facts.get("july_compact", {})
	var convoy: Dictionary = state.facts.get("august_convoy", {})
	var market: Dictionary = state.facts.get("august_market", {})
	var relations := int(state.diplomacy.relations.get(NEIGHBOR, 0))
	var successful := _succeeded_on_northern_route(convoy)
	var context := _context(compact, convoy, review)
	var options := {}
	if compact.get("signed", false) and int(compact.get("quota", 0)) > 0:
		if successful and relations >= -15:
			options["extend_reciprocal_passage"] = _option("Обменяться пропусками без пошлины до первого осеннего торга")
			context += "\n\nВозы прошли. Илва привезла ответ из Марки: там готовы пропускать наших возчиков без сбора, если здесь примут столько же их возов."
		elif relations >= -25:
			context += "\n\nИлва привезла ответ из Марки. Бесплатный обмен сейчас не предлагают. Согласны на оплаченные пропуска с досмотром при двух писцах."
		if relations >= -25:
			var fee := _pass_fee(relations)
			options["extend_metered_passage"] = _option("Купить пропуска только для арденских возов", {"gold": fee}, state.state_treasury)
		else:
			context += "\n\nОтмар вернул грамоту без печати. Он не согласен продлить пропуска."
	options["keep_domestic_reservations"] = _option("Перейти на свой берег. Оставить первые два места для муки")
	options["share_domestic_queue"] = _option("Перейти на свой берег. Принимать все товары по общей очереди")
	if not market.get("dispute_resolved", false):
		context += " Спорные расписки о весе останутся у городских писцов при любом решении."
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var compact: Dictionary = state.facts.get("july_compact", {})
	var convoy: Dictionary = state.facts.get("august_convoy", {})
	var market: Dictionary = state.facts.get("august_market", {})
	var review: Dictionary = state.facts[REVIEW.FACT]
	var cost: Dictionary = option["cost"]
	var mode := "domestic"
	var domestic_priority := ""
	var quota := 0
	var changes := 0
	var summary := ""
	var outcome := ""
	var scene := ""
	match choice_id:
		"extend_reciprocal_passage":
			mode = "reciprocal"
			quota = mini(int(compact["quota"]), int(convoy["delivered"]))
			changes = 4
			summary = "К первому осеннему торгу стороны пропустят друг другу %s без пошлины." % _quota_text(quota)
			outcome = "%s Писцы будут сверять накладные при возчике с одной копией на каждый берег. Арден обязался принять столько же возов Марки, сколько отправит своих. Дополнительного сбора по этим пропускам не будет." % summary
			scene = "Вечером Илва складывает две одинаковые грамоты. Одну забирает гонец из Марки. Вторую Ремиг просит оставить у городских весов. «Что там подписано, я хочу прочесть до выезда. У шлагбаума уже поздно спорить»."
			_react(state, "guilds", 1, "Обе стороны получили проезд без пошлины, а северные возы займут часть мест на торгу.")
			_react(state, "military", -1, "У караулов прибавилось сверок на двух берегах.")
		"extend_metered_passage":
			mode = "paid"
			quota = mini(int(compact["quota"]), 3 if _succeeded_on_northern_route(convoy) else 2)
			changes = 2
			summary = "К первому осеннему торгу оплачены пропуска только для арденских возов. По ним могут пройти %s." % _quota_text(quota)
			outcome = "%s Расход в казне — %s. Августовская расписка остаётся отдельной. Марка не получает мест в обмен, а оба писца сверят груз при въезде." % [summary, RESOURCE_PRICE.caption(cost)]
			scene = "Марек прикалывает новую расписку к путевым листам. Ремиг берёт их за угол. «Вот эту и покажу первой. За осень уже дали деньги, второй раз их из своего кошеля не возьму»."
			_react(state, "guilds", 2, "Арденские возчики смогут пройти северную заставу, не отдавая места на торгу взамен.")
		"keep_domestic_reservations":
			domestic_priority = "town"
			summary = "Подвоз идёт своим берегом. Два первых места на осеннюю разгрузку оставили для муки."
			outcome = "Марек записал два места для возов с мукой, а остальные отвёл общей очереди. Без северных пропусков часть торговли уйдёт с удобного пути, зато пекари знают, когда принимать груз."
			scene = "Ремиг поднимает засов у пристани и даёт первой телеге место под навесом. Владелец воза с шерстью недоволен. «Мне ждать до полудня?» Ремиг кивает на доску. «Первую муку примем здесь. Потом твоя очередь»."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Муку с арденского берега будут принимать в первую очередь.")
			_react(state, "guilds", -1, "Первые места отдали муке. Другие товары подождут до обычной очереди.")
		"share_domestic_queue":
			domestic_priority = "arrival"
			summary = "Подвоз идёт своим берегом. Муку, шерсть и прочие товары принимают общей очередью."
			outcome = "У причала оставили один список: чья телега пришла раньше, та первая на настиле. Пекарям придётся самим договариваться о часе вывоза, чтобы мука не застряла за другим грузом."
			scene = "Ярина даёт Ремигу мел. Он записывает свой воз в третью строку. «За шерстью, значит». Из-за настила отвечает пекарь: «Тогда пойду встречу следующую муку у поворота. Пускай выезжают раньше»."
			_react(state, "guilds", 2, "Для товаров с арденского берега оставили общую очередь.")
			if int(market.get("shortage", 0)) > 0:
				_react(state, "rural", -1, "После нехватки муки на августовском торгу её так и не поставили первой в очереди.")
	var signed := mode != "domestic"
	var claims_pending := int(review.get("claims_pending", 0))
	var shortage := int(market.get("shortage", 0))
	var weights_dispute_open: bool = not market.get("dispute_resolved", false)
	if review.get("priority_unloading", false):
		outcome += " Первое свободное место остаётся за гильдией по записи о выплате за простой."
	if not signed and compact.get("signed", false):
		outcome += " Августовские пропуска действуют до конца своего срока."
	state.state_treasury -= int(cost.get("gold", 0))
	if signed or compact.get("signed", false):
		state.diplomacy.record_agreement(state, NEIGHBOR, "august_" + choice_id, changes)
	state.facts[FACT] = {
		"choice": choice_id,
		"mode": mode,
		"signed": signed,
		"quota": quota,
		"through": THROUGH,
		"paid": cost.duplicate(),
		"domestic_priority": domestic_priority,
		"legacy_toll_due": int(compact.get("legacy_toll_due", 0)),
		"claims_pending": claims_pending,
		"weights_dispute_open": weights_dispute_open,
		"shortage": shortage,
		"summary": summary,
		"closing_scene": scene + _closing_notes(claims_pending, shortage, weights_dispute_open)
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var charter: Dictionary = state.facts.get(FACT, {})
	return str(charter.get("closing_scene", ""))

static func _succeeded_on_northern_route(convoy: Dictionary) -> bool:
	var used_northern_pass: bool = convoy.get("compact_used", false) and not convoy.get("compact_delay", false)
	return used_northern_pass and int(convoy.get("delivered", 0)) > 0 and int(convoy.get("delayed", 0)) == 0

static func _pass_fee(relations: int) -> int:
	if relations >= 15:
		return 2
	return 4 if relations < -15 else 3

static func _quota_text(quota: int) -> String:
	return "один воз" if quota == 1 else "%d воза" % quota

static func _context(compact: Dictionary, convoy: Dictionary, review: Dictionary) -> String:
	var text := "Торг сворачивают. Из %d отправленных партий муки прибыло %d. Теперь купцы спрашивают, по какой дороге отправлять следующий груз." % [
		int(convoy.get("ordered", 0)), int(convoy.get("delivered", 0))
	]
	if compact.get("signed", false):
		text += " Июльские пропуска заканчиваются с последним днём августа."
	else:
		text += " В июле пропуска у Марки не брали. Осенний подвоз надо распределить на своём берегу."
	text += "\n\nРемиг положил на стол лист с местами. «Два воза с мукой могу принять раньше остальных. Только скажите сейчас, пока и люди, и лодки здесь». Ярина просит оставить порядок прибытия одинаковым для всех товаров."
	if review.get("priority_unloading", false):
		text += " За гильдией уже оставлено первое свободное место в счёт поручительства."
	return text

static func _closing_notes(claims_pending: int, shortage: int, weights_dispute_open: bool) -> String:
	var notes := PackedStringArray()
	if shortage > 0:
		notes.append("За август муку успели получить не все продавцы.")
	if weights_dispute_open:
		notes.append("Лист с жалобой на мерки оставили у городских писцов.")
	if claims_pending > 0:
		notes.append("Возчики должны получить день разбора своих требований до осеннего торга.")
	return "" if notes.is_empty() else "\n\n" + " ".join(notes)

static func _option(title: String, cost: Dictionary = {}, gold: int = 0) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": gold})
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
