extends RefCounted

const FAIR := preload("res://simulation/september1249_fair.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "september1249_fair_accounts"
const FACT := "september1249_accounts"
const TITLE := "Что осталось после осеннего торга"
const NEIGHBOR := "north_march"

static func terms(state: WorldState) -> Dictionary:
	var fair: Dictionary = state.facts.get(FAIR.FACT, {})
	if state.facts.has(FACT) or fair.is_empty():
		return {}
	var outstanding := _outstanding(state)
	var claims := int(outstanding["claims"])
	var toll := int(outstanding["toll"])
	var context := _context(state, fair, outstanding)
	var options := {}
	if claims > 0:
		options["pay_confirmed_waiting"] = _option("Заплатить из казны по всем подтверждённым августовским требованиям",
			{"gold": claims}, state.state_treasury)
		var proceeds := _available_proceeds(state, fair, claims)
		if proceeds > 0 and proceeds < claims:
			options["pay_from_fair_proceeds"] = _option("Выдать часть платы из сбора за торг, остаток записать на октябрь",
				{"gold": proceeds}, state.state_treasury)
	if toll > 0:
		options["buy_release_under_protest"] = _option("Выкупить июльский груз и оставить возражение против сбора",
			{"gold": toll}, state.state_treasury)
		if _can_get_toll_withdrawn(state, fair):
			options["secure_toll_waiver"] = _option("Сверить требования с северным писцом и вернуть июльский груз без выкупа")
	if outstanding["weights_open"]:
		options["hear_weights_witnesses"] = _option("Сверить ковши и августовские покупки при свидетелях")
	options["publish_market_ledger"] = _option("Вывесить сводку сборов и оставить в ней все непогашенные требования")
	options["leave_signed_copies"] = _option("Отдать подписанные копии сторонам, подлинники оставить в суде")
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var fair: Dictionary = state.facts[FAIR.FACT]
	var outstanding := _outstanding(state)
	var claims := int(outstanding["claims"])
	var toll := int(outstanding["toll"])
	var held := int(outstanding["held"])
	var weights_open: bool = outstanding["weights_open"]
	var market: Dictionary = state.facts.get("august_market", {})
	var cost: Dictionary = option["cost"]
	var payment := int(cost.get("gold", 0))
	var claims_paid := 0
	var toll_paid := 0
	var toll_withdrawn := false
	var cargo_returned := 0
	var weights_goods_released := 0
	var account_policy := "case_book"
	var summary := ""
	var outcome := ""
	var scene := ""
	match choice_id:
		"pay_confirmed_waiting", "pay_from_fair_proceeds":
			claims_paid = payment
			claims -= claims_paid
			summary = "По августовским требованиям возчики получили %s." % RESOURCE_PRICE.caption({"gold": claims_paid})
			if claims > 0:
				summary += " По остальным распискам выплата ещё предстоит."
				outcome = "Марек отсчитал возчикам деньги из платы за места. Возле оплаченных расписок велел поставить подписи, остальные переложил в пустую папку на октябрь."
				scene = "Ремиг расписывается и отходит от стола. За ним остаются люди, до которых платёж не дошёл. Он просит писца назвать им день, чтобы зря не оставлять телеги у дверей."
			else:
				outcome = "При возчиках сверили путевые записи и выдали плату за подтверждённое ожидание. У каждого забрали только ту расписку, по которой он сейчас получил деньги."
				scene = "Ремиг убирает свою расписку с отметкой об оплате. «Ну вот. Теперь за зимний рейс о плате можно говорить до выезда»."
			_react(state, "rural", 1 if claims > 0 else 2, summary)
			state.public_order = mini(100, state.public_order + 1)
		"buy_release_under_protest":
			toll_paid = payment
			cargo_returned = held
			toll = 0
			held = 0
			summary = "Двор выкупил задержанный в июле груз. Возражение против сбора осталось в деле."
			outcome = "Деньги передали только после того, как северный писец вернул июльские партии владельцам. За выданный груз взяли расписку. Она лежит отдельно от осенних пропусков."
			scene = "Владелец муки проверяет старый шов на мешке. «Своё забрал. Теперь скажите, куда обращаться, если на мосту опять попросят лишнее»."
			_react(state, "guilds", 2, summary)
		"secure_toll_waiver":
			toll_withdrawn = true
			cargo_returned = held
			toll = 0
			held = 0
			account_policy = "witnessed"
			summary = "Марка отозвала требование. Караул выдал задержанные июльские партии хозяевам."
			outcome = "Илва приложила заверенную июльскую копию к двум книгам пропусков. Северный писец получил распоряжение Отмара отдать спорный груз. За выдачу не заплатили. О том, кто велел брать сбор тогда, письменного ответа всё ещё нет."
			scene = "Илва передаёт расписку Ремигу. «Это про выдачу мешков. Кто поставил сборщика, на этом листе не написано. Если спросят — покажи всю строку»."
			state.diplomacy.record_agreement(state, NEIGHBOR, "september1249_july_toll_withdrawn", 1)
			_react(state, "guilds", 2, summary)
		"hear_weights_witnesses":
			weights_open = false
			account_policy = "witnessed"
			summary = "Августовский расчёт по муке сверили при сторонах. Сверку приложили к делу."
			outcome = "Продавец принёс старый ковш, пекарь — расписку. При двух свидетелях ковш сравнили с городской меркой. Продавец отмерил разницу по оплаченной покупке, пекарь подписал сверку."
			weights_goods_released = maxi(0, int(market.get("held_lots", 0)))
			if weights_goods_released > 0:
				outcome += " Писарь снял печать со спорных мешков при обеих сторонах."
			scene = "Пекарь ставит городскую мерку рядом со своим мешком. «Вот теперь и зимой понятно, за какой объём я плачу»."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 1, summary)
		"publish_market_ledger":
			account_policy = "public"
			summary = "Сводку сборов и оставшиеся требования вывесили у весов."
			outcome = "Марек отдельно прочёл полученную плату, августовские требования и июльский спор со сборщиком. На площадь вынесли только засвидетельствованные суммы и сроки разбора. Из казны этот приказ ничего не выдаёт."
			scene = "Писарь держит сводку, пока Ремиг прибивает её к столбу. Женщина от мучной лавки просит подойти ближе. «Мне бы прочесть свою строку. В прошлый раз её за меня пересказывали»."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, summary)
			_react(state, "guilds", -1, "Общие суммы сбора и сроки разбора стали доступны всем продавцам.")
		"leave_signed_copies":
			account_policy = "signed_copies"
			summary = "Стороны получили свои копии. Суд оставил подлинники для разбора."
			outcome = "Каждой стороне дали прочесть её запись перед подписью. Подлинники убрали в суд. Новых выплат и выдачи спорного груза это распоряжение не подтверждает."
			scene = "Ремиг складывает две копии в кожаную сумку. «Свою у меня никто не перепишет. За соседей сказать уже не могу»."
			_react(state, "guilds", 1, summary)
	state.state_treasury -= payment
	var remaining := _remaining_note(claims, toll, held, weights_open)
	if not remaining.is_empty():
		outcome += "\n\n" + remaining
		scene += "\n\n" + remaining
	state.facts[FACT] = {
		"choice": choice_id,
		"old_toll_remaining": toll,
		"old_hold_remaining": held,
		"old_toll_paid": toll_paid,
		"toll_withdrawn": toll_withdrawn,
		"old_cargo_returned": cargo_returned,
		"claims_remaining": claims,
		"claims_paid": claims_paid,
		"weights_dispute_open": weights_open,
		"weights_goods_released": weights_goods_released,
		"agreed_quota_used": int(fair.get("agreed_quota_used", 0)),
		"account_policy": account_policy,
		"paid": cost.duplicate(),
		"summary": summary,
		"closing_scene": scene
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var accounts: Dictionary = state.facts.get(FACT, {})
	return str(accounts.get("closing_scene", ""))

static func _outstanding(state: WorldState) -> Dictionary:
	var charter: Dictionary = state.facts.get("august_charter", {})
	var review: Dictionary = state.facts.get("august_review", {})
	var market: Dictionary = state.facts.get("august_market", {})
	var levy: Dictionary = state.facts.get("july_receipt", {})
	var held := maxi(0, int(levy.get("held_remaining", 0)))
	var toll := maxi(0, int(levy.get("toll_due", charter.get("legacy_toll_due", 0)))) if held > 0 else 0
	return {
		"claims": maxi(0, int(charter.get("claims_pending", review.get("claims_pending", 0)))),
		"held": held,
		"toll": toll,
		"weights_open": bool(charter.get("weights_dispute_open", not market.is_empty() and not market.get("dispute_resolved", false)))
	}

static func _can_get_toll_withdrawn(state: WorldState, fair: Dictionary) -> bool:
	var chapter: Dictionary = state.facts.get("september1249_chapter", {})
	var levy: Dictionary = state.facts.get("july_receipt", {})
	return not str(chapter.get("fair_note", "")).is_empty() and levy.get("proof", false) \
		and (int(fair.get("agreed_quota_used", 0)) > 0 or int(fair.get("incoming_used", 0)) > 0) \
		and int(state.diplomacy.relations.get(NEIGHBOR, 0)) >= 0

static func _available_proceeds(state: WorldState, fair: Dictionary, claims: int) -> int:
	return mini(claims, mini(state.state_treasury, int(fair.get("market_gold", 0))))

static func _context(state: WorldState, fair: Dictionary, outstanding: Dictionary) -> String:
	var text := "%s Марек закрывает книгу торга. Перед тем как убрать её в суд, он просит распорядиться по старым требованиям." % str(fair.get("summary", ""))
	var claims := int(outstanding["claims"])
	var toll := int(outstanding["toll"])
	var held := int(outstanding["held"])
	var weights_open: bool = outstanding["weights_open"]
	if claims > 0:
		text += "\n\n«Простой подтвердили ещё в августе, — говорит Ремиг. — Плата по нашим распискам: %s. Хоть сейчас скажите, сколько ребятам выдадут»." % RESOURCE_PRICE.caption({"gold": claims})
	if held > 0 and toll > 0:
		text += " Северная застава всё ещё держит июльский груз. Требует за выдачу %s. Осенние пропуска к этому спору отношения не имеют." % RESOURCE_PRICE.caption({"gold": toll})
		if _can_get_toll_withdrawn(state, fair):
			text += " Илва предлагает сверить июльскую копию со старшим писцом, который принимал нынешние пропуска."
	if weights_open:
		text += " Августовскую жалобу на мучные ковши ещё не разобрали. Пекарь и продавец согласны явиться к городским весам."
	if claims == 0 and held == 0 and not weights_open:
		text += "\n\nТребований за простой, спорного груза и жалобы на ковши в этой книге не осталось. Теперь нужно решить, кто получит доступ к сводке сборов."
	return text

static func _remaining_note(claims: int, toll: int, held: int, weights_open: bool) -> String:
	var notes := PackedStringArray()
	if claims > 0:
		notes.append("За августовское ожидание ещё надо выдать %s." % RESOURCE_PRICE.caption({"gold": claims}))
	if held > 0:
		notes.append("Июльский груз всё ещё под караулом." if toll > 0 else "Выдачу июльского груза ещё не подтвердили.")
	if weights_open:
		notes.append("Жалоба на мучные ковши осталась в суде.")
	return " ".join(notes)

static func _option(title: String, cost: Dictionary = {}, treasury: int = 0) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
