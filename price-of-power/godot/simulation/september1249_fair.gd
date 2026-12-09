extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "september1249_first_fair"
const FACT := "september1249_fair"
const TITLE := "Кто успеет к осеннему торгу"
const NEIGHBOR := "north_march"
const LOCAL_LOTS := 3
const EXTRA_CARRIERS := 2

static func terms(state: WorldState) -> Dictionary:
	var charter: Dictionary = state.facts.get("august_charter", {})
	if state.facts.has(FACT) or charter.is_empty() or not state.facts.has("september1249_seed"):
		return {}
	var options := {}
	if _quota(charter) > 0:
		options["use_autumn_passes"] = _option("Отправить возы через заставу по осенним пропускам")
	if _has_warehouse_note(state):
		var title := "Сверить копии на заставе, а местную партию отправить отдельно по реке" if _quota(charter) > 0 \
			else "Развести телеги и лодку по двум местам разгрузки"
		options["split_at_landings"] = _option(title)
	options["send_local_carts"] = _option("Отправить возы своим берегом и собрать обычную плату за места")
	var extra_cart := _local_capacity(state) < LOCAL_LOTS
	var waiver := "Отдать места без платы, чтобы мельники выделили ещё одну подводу" if extra_cart \
		else "Отдать мельникам места без платы, чтобы они сохранили деньги за доставку"
	options["waive_stall_fees"] = _option(waiver)
	if extra_cart:
		options["hire_river_crew"] = _option("Нанять лодку для всего местного груза", {"gold": EXTRA_CARRIERS}, state.state_treasury)
	return {"title": TITLE, "context": _context(state, charter), "options": options}

static func visit_text(state: WorldState) -> String:
	var charter: Dictionary = state.facts.get("august_charter", {})
	if charter.is_empty():
		return ""
	var text := "Илва расстилает карту на лавке. «Старый двор у спуска высох. Одну лодку там примут, даже если на пристани станет очередь. Хозяин просит за помощь оставить его лавке место без платы»."
	if _quota(charter) > 0:
		text += " Она достаёт второй лист. «У караула есть наш список, а у посла — их копия. Если возчик покажет обе, писцам не придётся искать первую у начальника»."
	return text

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var charter: Dictionary = state.facts["august_charter"]
	var review: Dictionary = state.facts.get("august_review", {})
	var relation := int(state.diplomacy.relations.get(NEIGHBOR, 0))
	var mode := str(charter.get("mode", "domestic"))
	var quota := _quota(charter)
	var dispatched := 0
	var used := 0
	var delivered := _local_capacity(state)
	var fees := 0
	var route := "domestic"
	var outcome := ""
	match choice_id:
		"use_autumn_passes":
			route = "northern"
			dispatched = quota
			used = _passes_honored(dispatched, mode, relation, false)
			delivered = used
			fees = delivered
			outcome = "На заставе сверили выданные в августе пропуска. Нового сбора за проезд не взяли."
		"split_at_landings":
			route = "split"
			if quota > 0:
				dispatched = mini(quota, LOCAL_LOTS - 1)
				used = _passes_honored(dispatched, mode, relation, true)
				delivered = used + 1
				outcome = "Северным возчикам дали обе копии списка для сверки. Лодку с местной партией приняли отдельно в высохшем дворе."
			else:
				delivered = mini(LOCAL_LOTS, delivered + 1)
				outcome = "Телеги ушли на пристань, а лодку приняли отдельно в высохшем дворе. Возчикам не пришлось ждать, пока освободится общий настил."
			fees = maxi(0, delivered - 1)
			outcome += " За это хозяину двора оставили место без платы."
		"send_local_carts":
			fees = delivered
			outcome = "Мельники повели свои телеги по арденскому берегу. На площади писарь отметил, какие возы приехали к открытию."
		"waive_stall_fees":
			var extra_cart := delivered < LOCAL_LOTS
			delivered = mini(LOCAL_LOTS, delivered + 1)
			outcome = "Мельники привезли дополнительную партию в обмен на места без платы." if extra_cart \
				else "Все три партии привезли по сухой дороге. Мельники сохранили деньги, которые обычно отдавали сборщику за места."
		"hire_river_crew":
			route = "river"
			delivered = LOCAL_LOTS
			fees = delivered
			outcome = "Нанятая лодка доставила все три партии к нижнему настилу до открытия торга. Корзины подняли сразу к лавкам."
	var incoming := 0
	if mode == "reciprocal" and quota > 0:
		incoming = 0 if relation < -45 else quota - int(relation < -20)
		if incoming > 0:
			outcome += " Возы Марки приняли по встречным пропускам без пошлины: %d из %d." % [incoming, quota]
		else:
			outcome += " Места для возов Марки придержали по договору, но их возчики к торгу не приехали."
	if used < dispatched:
		outcome += " Часть отправленных возов не успела пройти досмотр к открытию торга."
	if dispatched > 0 and dispatched < quota:
		outcome += " Один пропуск не понадобился: его партию повезли местной лодкой."
	if route in ["domestic", "river"] and quota > 0:
		outcome += " Арденские возчики не воспользовались северными пропусками."
	var flour_priority: bool = mode == "domestic" and charter.get("domestic_priority") == "town"
	if flour_priority:
		outcome += " Как записали в августе, первые два свободных места отдали муке." if delivered >= 2 \
			else " Первое место отдали муке. Второе держат до прибытия следующего воза с мукой."
	var guild_claim: bool = review.get("priority_unloading", false)
	var priority_honored := guild_claim and (delivered > 2 if flour_priority else delivered > 0)
	if priority_honored:
		outcome += " Первую свободную разгрузку получил воз гильдии, как условились в августе."
	elif guild_claim:
		outcome += " Первое свободное место придержали для гильдии. К открытию она им не воспользовалась."
	var cost: Dictionary = option["cost"]
	state.state_treasury += fees - int(cost.get("gold", 0))
	var summary := "К открытию приняли %d из %d арденских партий." % [delivered, LOCAL_LOTS]
	if fees > 0:
		summary += " За места собрали %s." % RESOURCE_PRICE.caption({"gold": fees})
	else:
		summary += " Платы за места в казну не поступило."
	if delivered == LOCAL_LOTS:
		state.public_order = mini(100, state.public_order + 1)
	if mode == "reciprocal" and incoming > 0 and used > 0:
		state.diplomacy.record_agreement(state, NEIGHBOR, "september1249_fair_passes_used", 1)
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1 if delivered == LOCAL_LOTS else -1, summary)
	state.facts[FACT] = {
		"choice": choice_id,
		"charter_mode": mode,
		"route": route,
		"agreed_quota": quota,
		"north_dispatched": dispatched,
		"agreed_quota_used": used,
		"incoming_used": incoming,
		"lots_received": delivered,
		"market_gold": fees,
		"paid": cost.duplicate(),
		"guild_priority_honored": priority_honored,
		"summary": summary
	}
	return "%s\n\n%s" % [outcome, summary]

static func _context(state: WorldState, charter: Dictionary) -> String:
	var text := "К первому осеннему торгу записали три арденских партии. Ремиг просит решить, по какому пути отправлять возы и где их разгружать. Без этого мельники не выпустят телеги со дворов."
	var quota := _quota(charter)
	if quota > 0:
		text += "\n\nОсенних пропусков у Ардена: %d. " % quota
		if charter["mode"] == "paid":
			text += "Их оплатили в августе. Повторного сбора за проезд не будет."
		else:
			text += "Марка примет наши возы без сбора, а мы оставим столько же мест их возчикам."
		var relation := int(state.diplomacy.relations.get(NEIGHBOR, 0))
		if _passes_honored(quota, str(charter["mode"]), relation, false) < quota:
			text += " Илва предупреждает, что досмотр сейчас затягивается. К открытию могут успеть не все."
	else:
		text += "\n\nВ августе договорились вести подвоз своим берегом. Действующих северных пропусков нет."
		if charter.get("domestic_priority") == "town":
			text += " Первые два места у настила оставлены для муки."
	text += "\n\nНа своём берегу обычная плата за место — монета с партии."
	if _local_capacity(state) < LOCAL_LOTS:
		text += " Мельники готовы взяться за дополнительную подводу, если освободить их от этой платы. Можно и оплатить отдельную лодку."
	if _has_warehouse_note(state):
		text += " Илва показала, как принять одну местную лодку в отдельном дворе."
	var review: Dictionary = state.facts.get("august_review", {})
	if review.get("priority_unloading", false):
		text += " Первое свободное место обещано гильдии за августовское поручительство."
	return text

static func _has_warehouse_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("september1249_chapter", {})
	return not str(chapter.get("fair_note", "")).is_empty()

static func _quota(charter: Dictionary) -> int:
	if not charter.get("signed", false) or charter.get("mode") not in ["paid", "reciprocal"]:
		return 0
	return clampi(int(charter.get("quota", 0)), 0, LOCAL_LOTS)

static func _passes_honored(quota: int, mode: String, relation: int, copies: bool) -> int:
	if relation < -45:
		return 0
	var threshold := -20 if mode == "paid" else -10
	if copies:
		threshold -= 8
	return maxi(0, quota - int(relation < threshold))

static func _local_capacity(state: WorldState) -> int:
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	var trial: Dictionary = state.facts.get("july_trial", {})
	var marked_landing: bool = trial.get("finished", false) and trial.get("local_access_ready", false)
	var road := 2 if crossing.get("passable", false) or marked_landing else 1
	if "field_logistics" in state.technology.unlocked:
		road += 1
	return mini(LOCAL_LOTS, road)

static func _option(title: String, cost: Dictionary = {}, treasury: int = 0) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
