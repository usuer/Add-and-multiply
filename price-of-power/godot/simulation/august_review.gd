extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const CASE_ID := "august_public_review"
const FACT := "august_review"
const TITLE := "Кто заплатит за ожидание"
const HEARING_DATE := "first_autumn_fair"

static func terms(state: WorldState) -> Dictionary:
	var convoy: Dictionary = state.facts.get("august_convoy", {})
	var market: Dictionary = state.facts.get("august_market", {})
	if state.facts.has(FACT) or not convoy.get("finished", false) or market.is_empty():
		return {}
	var claims := _waiting_crews(convoy)
	var context := _context(convoy, market, claims)
	var options := {}
	if claims > 0:
		options["pay_waiting_crews"] = _option("Заплатить возчикам из казны за подтверждённое ожидание",
			{"gold": claims}, state.state_treasury)
		options["guild_guarantee"] = _option("Принять выплату от гильдии и уступить ей первую свободную разгрузку")
		options["leave_for_arbiters"] = _option("Передать требования выборным от пристани и рынка")
	else:
		options["leave_for_arbiters"] = _option("Оставить путевые жалобы выборным от пристани и рынка")
		options["guild_guarantee"] = _option("Заключить поручительство гильдии на следующий торг")
	if _has_borin_note(state):
		var title := "Возместить ожидание из залога за этот рейс" if claims > 0 else "Вернуть залог и впредь брать его перед выездом"
		options["settle_from_bond"] = _option(title)
		context += "\n\nБорин показал вам залоговую запись. Хозяева грузов сами поручились за простой тех, чьи часы подтверждает путевая запись."
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var convoy: Dictionary = state.facts.get("august_convoy", {})
	if _waiting_crews(convoy) == 0:
		return "Борин снимает с полки опечатанный ларец. «Хозяева дали залог до выезда. Часы простоя сверил, никому не задолжали. Отдать залог можно при них. На следующий рейс я бы взял такой же»."
	return "Борин кладёт путевой лист рядом с распиской. «Вот отметка сторожа, а вот подпись хозяина груза. В ларце есть его залог. Я не трогал, пока люди не принесли время простоя. Теперь можем выдать за подтверждённые часы при обеих сторонах»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var convoy: Dictionary = state.facts["august_convoy"]
	var claims := _waiting_crews(convoy)
	var paid_claims := 0
	var priority_unloading := false
	var summary := ""
	var outcome := ""
	match choice_id:
		"pay_waiting_crews":
			paid_claims = claims
			summary = "Казна полностью оплатила подтверждённый простой."
			var clerk := "Борин" if COURT_AUTHORITY.is_present(state, "borin") else "Казённый писец"
			outcome = "%s свёл часы с путевым листом и выдал возчикам %s из казны. Ремиг просит ещё раз пересчитать, потом ставит подпись. Грузов от этого больше не стало, зато люди получили плату за день, который потеряли в дороге." % [clerk, RESOURCE_PRICE.caption(option["cost"])]
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Казна рассчиталась за часы, проведённые в ожидании с возами.")
		"guild_guarantee":
			priority_unloading = true
			paid_claims = claims
			if claims > 0:
				summary = "Гильдия оплатила простой и получила первое свободное место на следующей разгрузке."
				outcome = "Ярина принесла плату из общего сундука гильдии. Марек внёс встречное условие: на следующем торгу первое свободное место у настила достанется её возу. «Я эту строку людям прочту, — говорит Ремиг. — Чтобы знали, за что ждут»."
			else:
				summary = "Гильдия поручилась за простой на следующем торгу и получила право первой свободной разгрузки."
				outcome = "Ярина расписалась за будущий простой гильдейских подвод. Взамен её воз первым займёт свободный настил на следующем торгу. Сегодня никто денег не получает, а положенное за доставку хозяева считают отдельно."
			_react(state, "guilds", 2, "Гильдия взяла плату за ожидание на себя в обмен на место у настила.")
			_react(state, "rural", -1, "На ближайшем торгу гильдейской подводе достанется первая свободная разгрузка.")
		"leave_for_arbiters":
			summary = "Разбор претензий поручен выборным от пристани и рынка."
			outcome = "Марек оставляет путевую книгу при городских весах. Претензии к оплате примут выборный от возчиков и выборный от рынка, каждый сверит свою копию."
			if claims > 0:
				summary = "Требования за простой записаны. До разбора выплат не будет."
				outcome += " Прежде первого осеннего торга должны назвать день разбора. Возчикам сегодня не заплатили."
				_react(state, "rural", -1, "Плату за ожидание отложили до разбора по путевой книге.")
		"settle_from_bond":
			paid_claims = claims
			if claims > 0:
				summary = "Плату за простой выдали из путевого залога хозяев груза."
				outcome = "Хозяева грузов и возчики сошлись возле ларца. Борин читает каждому его строку, прежде чем отмерить монеты. Один хозяин спорит про полчаса, но замечает собственную подпись. Первое место на будущий торг осталось в общей очереди."
				state.public_order = mini(100, state.public_order + 1)
				_react(state, "rural", 2, "Возчики сразу получили положенное из путевого залога.")
			else:
				summary = "Залог возвращён полностью. Перед следующим рейсом его возьмут заново."
				outcome = "Борин разрезал шнур, показал целую внутреннюю печать и пересчитал залог хозяевам. В следующий раз возчики смогут увидеть расписку о залоге перед тем, как ставить телеги под погрузку."
			_react(state, "guilds", -1, "Хозяевам груза приходится оставлять залог до сдачи путевых листов.")
	var cost: Dictionary = option["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"porter_claims": claims,
		"claims_paid": paid_claims,
		"claims_pending": claims - paid_claims,
		"payment_rule": choice_id,
		"hearing": HEARING_DATE if claims > paid_claims else "",
		"priority_unloading": priority_unloading,
		"summary": summary
	}
	return outcome

static func _waiting_crews(convoy: Dictionary) -> int:
	return maxi(0, int(convoy.get("ordered", 0)) - int(convoy.get("delivered", 0)))

static func _context(convoy: Dictionary, market: Dictionary, claims: int) -> String:
	var text := "У пристани возчики просят считать ожидание частью работы. "
	if claims == 0:
		text += "Все отправленные партии пришли вовремя. Сейчас долга за ожидание нет. Марек предлагает записать, кто оплатит простой на следующем торгу."
	else:
		text += "Из %d отправленных партий к торгу привезли %d. Остальные возы простояли, и за ожидание просят по монете за каждый задержанный воз." % [
			int(convoy.get("ordered", 0)), int(convoy.get("delivered", 0))
		]
		text += "\n\nРемиг морщит лоб. «За привоз мне заплатят. А то, что я с возом полдня простоял, кто посчитает?» Марек может выделить деньги за подтверждённые часы или передать жалобы выборным."
	if int(market.get("held_lots", 0)) > 0:
		text += "\n\nМешки со спорным весом пока стоят под печатью. Требования возчиков записывают отдельно."
	text += " Ярина предлагает поручиться за оплату. Взамен гильдия просит первое свободное место у настила на осеннем торгу."
	return text

static func _has_borin_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("august_chapter", {})
	return not str(chapter.get("review_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, gold: int = 0) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": gold})
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
