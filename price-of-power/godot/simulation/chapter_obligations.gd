extends RefCounted

const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
const SEALED_GRAIN := preload("res://simulation/autumn_sealed_grain.gd")
const OCTOBER_MILL := preload("res://simulation/october_mill.gd")
const OCTOBER_MARKET_DEBT := preload("res://simulation/october_market_debt.gd")
const OCTOBER_SHELTER := preload("res://simulation/october_shelter.gd")
const OCTOBER_WINTER_STORE := preload("res://simulation/october_winter_store.gd")
const NOVEMBER_FROST := preload("res://simulation/november_frost.gd")
const NOVEMBER_HOUSEHOLDS := preload("res://simulation/november_households.gd")
const NOVEMBER_NIGHT_PATH := preload("res://simulation/november_gate_path.gd")
const NOVEMBER_WINTER_ROAD := preload("res://simulation/november_winter_road.gd")
const NOVEMBER_LODGING := preload("res://simulation/november_lodging_register.gd")
const DECEMBER_GATE := preload("res://simulation/december_gate.gd")
const DECEMBER_HEARING := preload("res://simulation/december_hearing.gd")
const DECEMBER_HOUSEHOLDS := preload("res://simulation/december_households.gd")
const DECEMBER_GATE_REVIEW := preload("res://simulation/december_gate_review.gd")
const DECEMBER_SHELTER := preload("res://simulation/december_shelter.gd")
const DECEMBER_WINTER_WATCH := preload("res://simulation/december_winter_watch.gd")
const JANUARY_SUPPLY := preload("res://simulation/january_supply.gd")
const JANUARY_TOLL := preload("res://simulation/january_toll.gd")
const JANUARY_BAKERY := preload("res://simulation/january_bakery.gd")
const JANUARY_SHELTER := preload("res://simulation/january_shelter.gd")
const JANUARY_PAYDAY := preload("res://simulation/january_payday.gd")
const JANUARY_HOUSING_CLOSE := preload("res://simulation/january_housing_close.gd")
const JANUARY_MARKET_CLOSE := preload("res://simulation/january_market_close.gd")
const FEBRUARY_TRIAL := preload("res://simulation/february_trial.gd")
const FEBRUARY_WEIGHTS := preload("res://simulation/february_weights.gd")
const FEBRUARY_MARKET := preload("res://simulation/february_market.gd")
const FEBRUARY_CHARTER := preload("res://simulation/february_charter.gd")
const MARCH_ICE := preload("res://simulation/march_ice.gd")
const MARCH_RELIEF := preload("res://simulation/march_relief.gd")
const MARCH_FERRY := preload("res://simulation/march_ferry.gd")
const MARCH_BRIDGE := preload("res://simulation/march_bridge.gd")
const APRIL_FREIGHT := preload("res://simulation/april_freight.gd")
const APRIL_SURVEY := preload("res://simulation/april_survey.gd")
const APRIL_RIVER_HOMES := preload("res://simulation/april_river_homes.gd")
const APRIL_SOWING_PACT := preload("res://simulation/april_sowing_pact.gd")
const MAY_FIELDS := preload("res://simulation/may_fields.gd")
const MAY_LAND_RIGHTS := preload("res://simulation/may_land_rights.gd")
const MAY_COMMON_WORK := preload("res://simulation/may_common_work.gd")
const MAY_SETTLEMENT := preload("res://simulation/may_settlement.gd")
const JUNE_CROSSING := preload("res://simulation/june_crossing.gd")
const JUNE_BOUNDARY := preload("res://simulation/june_boundary.gd")
const JUNE_HOUSING := preload("res://simulation/june_housing.gd")
const JULY_TRIAL := preload("res://simulation/july_trial.gd")
const JULY_RECEIPT := preload("res://simulation/july_receipt.gd")
const JULY_COMPACT := preload("res://simulation/july_compact.gd")
const AUGUST_CONVOY := preload("res://simulation/august_convoy.gd")
const AUGUST_MARKET := preload("res://simulation/august_market.gd")
const AUGUST_REVIEW := preload("res://simulation/august_review.gd")
const AUGUST_CHARTER := preload("res://simulation/august_charter.gd")
const SEPTEMBER_HARVEST := preload("res://simulation/september1249_harvest.gd")
const SEPTEMBER_SEED := preload("res://simulation/september1249_seed.gd")
const SEPTEMBER_FAIR := preload("res://simulation/september1249_fair.gd")
const SEPTEMBER_ACCOUNTS := preload("res://simulation/september1249_accounts.gd")
const OCTOBER_RESERVE := preload("res://simulation/october1249_reserve.gd")
const OCTOBER_FIRST_FROST := preload("res://simulation/october1249_shelter.gd")
const OCTOBER_RESERVE_HEARING := preload("res://simulation/october1249_hearing.gd")
const OCTOBER_WINTER_COMMITMENT := preload("res://simulation/october1249_winter.gd")
const NOVEMBER_1249_SUPPLY := preload("res://simulation/november1249_supply.gd")
const NOVEMBER_1249_LODGING := preload("res://simulation/november1249_lodging.gd")
const NOVEMBER_1249_HEARING := preload("res://simulation/november1249_hearing.gd")
const NOVEMBER_1249_SMOKE := preload("res://simulation/november1249_smoke.gd")
const DECEMBER_1249_FUEL := preload("res://simulation/december1249_fuel.gd")
const DECEMBER_1249_BREAD := preload("res://simulation/december1249_bread.gd")
const DECEMBER_1249_TESTIMONY := preload("res://simulation/december1249_testimony.gd")
const DECEMBER_1249_YEAR_END := preload("res://simulation/december1249_year_end.gd")
const JANUARY_1250_SUMMONS := preload("res://simulation/january1250_summons.gd")
const JANUARY_1250_REVIEW := preload("res://simulation/january1250_review.gd")
const JANUARY_1250_VERDICT := preload("res://simulation/january1250_verdict.gd")
const JANUARY_1250_FINALE := preload("res://simulation/january1250_finale.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var facts := state.facts
	var october: Dictionary = facts.get("october_chapter", {})
	var final_decision: Dictionary = facts.get(JANUARY_1250_FINALE.FACT, {})
	var family_payment := int(final_decision.get("family_debt_paid", 0))
	var debt := maxi(0, int(facts.get("debt_to_family", 0)) - family_payment)
	if debt > 0 and facts.get("family_debt_status") != "repaid":
		var text := "По семейной расписке казна должна вернуть в дом %d монет." % debt
		if family_payment > 0:
			text = "После январской выплаты семейной казне ещё причитается %s." % RESOURCE_PRICE.caption({"gold": debt})
		elif not october.is_empty():
			text += " В осенних расходах Аделы эта строка осталась открытой. Позднейшей записи о возврате нет."
		else:
			text += " Адела держит эту строку открытой в расходах на осень."
			if facts.get("family_debt_status") == "extended":
				text += " Она согласилась ждать до осенних сборов."
		result.append({"title": "Семейная расписка", "text": text})

	var family := _family_guard_text(facts)
	if not family.is_empty():
		result.append({"title": "Караул у детской", "text": family})

	var milling := _winter_milling_text(state)
	if not milling.is_empty():
		result.append({"title": "Старый счёт мельника за помол", "text": milling})

	var autumn_relief: Dictionary = facts.get("autumn_relief_detail", {})
	var autumn_grain_verdict: Dictionary = facts.get(SEALED_GRAIN.FACT, {})
	var january_verdict: Dictionary = facts.get(JANUARY_1250_VERDICT.FACT, {})
	var january_shortfall := int(january_verdict.get("rural_shortfall_before", 0))
	if january_shortfall > 0:
		var remaining := int(final_decision.get("old_grain_remaining", january_verdict.get("rural_shortfall_remaining", january_shortfall)))
		if remaining > 0:
			var issued := int(january_verdict.get("grain_issued", 0))
			var text := "По январской ведомости деревням ещё причитается %s." % RESOURCE_PRICE.caption({"grain": remaining})
			if issued > 0:
				text += " Гаврила расписался за %d из %d мер." % [issued, january_shortfall]
			result.append({"title": "Старый долг по выдаче зерна", "text": text})
	if autumn_relief.get("status") == "delivered_on_credit":
		var amount := int(autumn_relief.get("remaining_cost", autumn_relief.get("future_cost", 0)))
		if amount > 0 and autumn_relief.get("payment") != "paid":
			var text := "Гаврила подтвердил доставку. Мельнику причитается %s на осеннем торге." % _coin_amount(amount)
			if facts.get("autumn_market_resolution") == "tolls_short":
				text = "Мельник получил монету с первого торга. Остаток счёта — %s. Мельник ждёт следующего торга." % _coin_amount(amount)
			elif autumn_relief.get("payment") == "first_receipts":
				text = "Гаврила подтвердил доставку. Мельнику причитается %s из первых сборов осеннего торга." % _coin_amount(amount)
			result.append({"title": "Расчёт с мельником за осеннее зерно", "text": text})
	elif january_shortfall == 0 and autumn_relief.get("status") == "reserve_held":
		result.append({"title": "Просьба старост о зерне",
			"text": "Двор оставил зерно в общем запасе. Лада отменила выезд подвод, а Гаврила увёз список дворов без муки. Позднейшей записи о выдаче им зерна нет."})
	elif january_shortfall == 0 and autumn_relief.is_empty() and facts.get("rural_repair") == "winter_credit":
		var delivered := int(facts.get("autumn_grain_delivery", -1))
		var share := StoryTimeline.RURAL_GRAIN_SHARE
		if delivered < 0:
			result.append({"title": "Осенняя выдача зерна", "text": "Деревни первые в осенней книге. У Лады ещё нет расписки о выдаче."})
		elif delivered < share:
			var text := "Писарь записал для деревень %d из обещанных %d мер. Лада ждёт, когда двор скажет, откуда взять остаток." % [delivered, share]
			result.append({"title": "Осенняя выдача зерна", "text": text})
	elif january_shortfall == 0 and autumn_relief.is_empty() and _needs_rural_relief(facts, autumn_grain_verdict):
		var request := "Мельник получил спорное зерно в счёт старого долга. Лада просит назначить встречу со старостами: они ждут ответа, выделит ли им двор зерно из княжеского запаса."
		if autumn_grain_verdict.get("choice") == "creditor":
			request = "После осенней выдачи мешков мельнику Гаврила принёс список дворов без муки. Он ждёт решения о трёх мерах из другого запаса."
		elif facts.get("rural_repair") == "missed":
			request = "Гаврила дождался отъезда последней телеги. Лада оставила в канцелярии его список дворов, которые всё ещё ждут решения о выдаче зерна."
		result.append({"title": "Просьба старост о зерне", "text": request})
	elif january_shortfall == 0 and autumn_relief.is_empty() and facts.get("grain_restitution_result") == "in_reserve":
		result.append({"title": "Зерно из общего запаса", "text": "Гаврила подал новый список дворов без муки. У Лады пока нет распоряжения о выдаче."})
	if state.calendar.is_demo_complete() and facts.get("miron_hearing_promised", false):
		var market: Dictionary = state.story_timeline.resolved.get("market_speech", {})
		if market.get("choice") != "answer" and facts.get("miron_pledge_repair", "") not in ["heard_at_court", "filed_separately"]:
			result.append({
				"title": "Жалобы, которые Мирон обещал передать",
				"text": "Люди принесли жалобы на выдачу зерна и ждут, чтобы двор их принял. Вы обещали выслушать их при Мироне."
			})

	var gate_text := _north_gate_text(facts)
	if not gate_text.is_empty():
		result.append({"title": "Северные ворота", "text": gate_text})
	if not facts.has("november_chapter") and not october.is_empty() and OCTOBER_SHELTER.pending(state):
		result.append({"title": "Пропуска семей с севера", "text": "Сентябрьские пропуска истекли. Лада просит определить, где семьи будут ночевать и как попадут к лекарю."})
	var hearing_text := _vardan_hearing_text(facts)
	if not hearing_text.is_empty():
		result.append({"title": "Слушание о Вардане", "text": hearing_text})
	if facts.get("vardan_stance") == "inside_council":
		result.append({"title": "Убытки от прежних рейсов", "text": _vardan_compensation_text(facts)})
	if bool(facts.get("court_order_exposed", false)):
		var petition := "За дверью ждут родные погибшего. Их бумагу приняли в замке. Судьям она пока не передана."
		if bool(facts.get("court_petition_referred", false)):
			petition = "Семья получила расписку о приёме прошения. Теперь она ждёт дату отдельного слушания о приказе из замка."
		result.append({"title": "Прошение семьи чиновника", "text": petition})
	var autumn_payment := str(facts.get("autumn_payment_resolution", ""))
	if facts.get("own_payment_registered", false) and autumn_payment.is_empty():
		var payment := "Судьи приняли вашу расписку. Вам предстоит объяснить, что вы поручили перевозчику и за что заплатили."
		match str(facts.get("autumn_court_detail", "")):
			"own_payment_answered": payment = "Ваше объяснение записано при старшинах. Судья ждёт показаний перевозчика, прежде чем подвести итог."
			"carrier_called": payment = "Гонец увёз вызов перевозчику. Судья выслушает его и затем снова позовёт вас."
		result.append({"title": "Выплата за лодки с подписью князя", "text": payment})
	if autumn_payment == "registered_watch" and october.is_empty():
		var records: Dictionary = facts.get("autumn_council", {})
		var payment_record: Dictionary = records.get("payment_hearing", {})
		if int(facts.get("autumn_week", 1)) <= int(payment_record.get("week", 1)):
			result.append({"title": "Дежурство лодок", "text": "Лодочник получил плату за неделю дежурства. Старшина держит у причала копию договора с датой окончания."})
	match str(facts.get("autumn_court_detail", "")):
		"conditional_release":
			result.append({"title": "Явка лодочников", "text": "Лодочники вернули княжеское зерно и обязались прийти по вызову. Писец ещё проверяет, кто их нанял и куда делся частный груз."})
		"awaiting_receipts":
			result.append({"title": "Опись двух грузов", "text": "Зерно опечатано. Лодочники ждут в приходском дворе, пока судьи проверяют их рассказ и требование о пропавшем ящике."})
		"sealed_review":
			if not facts.has("autumn_clerk_resolution"):
				result.append({"title": "Проверка задержаний", "text": "Судьи получили закрытую копию списка. Они запросили распоряжение о задержании писца."})
		"family_visit":
			if not facts.has("autumn_clerk_resolution"):
				result.append({"title": "Положение задержанного писца", "text": "Сестра увидела брата. Следующее свидание записано, основания задержания семья от Дарена ещё не получила."})
	match str(facts.get("autumn_clerk_resolution", "")):
		"released_on_summons":
			result.append({"title": "Показания писца Клима", "text": "Клим вернулся домой под расписку. Судье предстоит выслушать его и посыльного вместе."})
		"held_for_hearing":
			result.append({"title": "Показания писца Клима", "text": "Клим остаётся в караульной до очной ставки с посыльным. Сестра получила записку с часом слушания."})
	var review: Dictionary = facts.get("night_order_review", {})
	if not review.is_empty():
		var inquiry := "Судьям предстоит выяснить, кто принёс подложную грамоту к складу и от чьего имени действовал."
		if review.get("result") == "incomplete":
			inquiry = "Писец записал, какие материалы уцелели. Судьи ждут людей, которые видели, как ночную бумагу передали караулу."
		result.append({"title": "Ночные грамоты", "text": inquiry})
	if autumn_grain_verdict.is_empty() and facts.get("grain_restitution_result") == "registered" and facts.get("grain_debt_verdict", "") in ["", "unheard"]:
		result.append({
			"title": "Зерно под печатью судей",
			"text": "Шесть мер с речного склада заперты. Мельник предъявил расписку о помоле, старосты просят выдать зерно деревням. Распоряжения судей пока нет."
		})
	var convoy: Dictionary = facts.get(OCTOBER_WINTER_STORE.CONVOY_FACT, {})
	var winter: Dictionary = facts.get(OCTOBER_WINTER_STORE.FACT, {})
	var pending_flour := int(convoy.get("pending", 0)) - int(winter.get("merchant_flour_received", 0))
	if pending_flour > 0:
		var unit := "мера" if pending_flour == 1 else ("меры" if pending_flour < 5 else "мер")
		result.append({
			"title": "Мука с нового обоза",
			"text": "Под крышей у купца ещё %d %s муки. Покупатели ждут свою долю." % [pending_flour, unit]
		})
	_add_november_obligations(result, state)
	_add_december_obligations(result, state.facts)
	_add_january_obligations(result, state.facts)
	_add_february_obligations(result, state.facts)
	_add_march_obligations(result, state.facts)
	_add_april_obligations(result, state.facts)
	_add_may_obligations(result, state.facts)
	_add_june_obligations(result, state.facts)
	_add_july_obligations(result, state.facts)
	_add_august_obligations(result, state.facts)
	_add_september1249_obligations(result, state.facts)
	_add_october1249_obligations(result, state)
	_add_november1249_obligations(result, state.facts)
	_add_december1249_obligations(result, state.facts)
	return result

static func _add_november_obligations(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("november_chapter", {})
	if chapter.is_empty():
		return
	var order: Dictionary = state.facts.get(NOVEMBER_FROST.FACT, {})
	if not order.is_empty():
		var title := "Припасы для дворов у реки"
		var served := int(order.get("households_served", 0))
		var total := int(order.get("households_total", 0))
		if not order.get("finished", false):
			var amount := RESOURCE_PRICE.caption({"grain": order.get("grain_promised", 0), "wood": order.get("wood_promised", 0)})
			var text := "По распоряжению должны передать %s. Получатели пока не подтвердили выдачу." % amount
			result.append({"title": title, "text": text})
		elif served < total:
			var text := "Припасы получили %d из %d дворов. Остальные пока без этой помощи." % [served, total]
			if state.facts.has("december_chapter"):
				text = "В ноябре припасы получили %d из %d дворов. Более позднего подтверждения выдачи остальным нет." % [served, total]
			result.append({"title": title, "text": text})
	var lodging := _open_north_lodging(state, chapter)
	if not lodging.is_empty():
		result.append({"title": "Ночлег семей с севера", "text": lodging})
	_add_november_path_obligations(result, state.facts)

static func _open_north_lodging(state: WorldState, november: Dictionary) -> String:
	var facts := state.facts
	if not NOVEMBER_HOUSEHOLDS.pending(state) or facts.has(NOVEMBER_LODGING.FACT) \
			or facts.has(DECEMBER_HOUSEHOLDS.FACT):
		return ""
	var january: Dictionary = facts.get("january_chapter", {})
	var after_winter := facts.has("april_chapter")
	var late_housing: Dictionary = facts.get(JANUARY_HOUSING_CLOSE.FACT, {})
	if not late_housing.is_empty():
		var remaining := int(late_housing.get("remaining_households", 0))
		if remaining == 0:
			return ""
		if after_winter:
			return "Приход предоставил одну комнату до весны. Для %s нового адреса так и не записали." % _family_count(remaining)
		return "Приход предоставил одну комнату. До весны ещё нужно жильё для %s." % _family_count(remaining)
	if january.get("late_housing_missed", false):
		var remaining := JANUARY_HOUSING_CLOSE.remaining_households(state)
		if after_winter:
			return "Лада так и не получила ответа к концу января. У %s всё ещё нет подтверждённого адреса." % _family_count(remaining)
		return "Лада так и не получила ответа к концу января. Зимнего адреса ещё нет у %s." % _family_count(remaining)
	var january_housing: Dictionary = facts.get(JANUARY_SHELTER.FACT, {})
	if not january_housing.is_empty():
		if not january_housing.get("open", true):
			return ""
		var families := _family_count(int(january_housing.get("temporary_households", 0)))
		if after_winter:
			return "Срок временного ночлега при управе истёк в январе. Новый адрес для %s пока не подтверждён." % families
		if int(january.get("week", 0)) >= 4:
			return "Срок ночлега при управе истёк. Ладе ещё предстоит найти зимний адрес для %s." % families
		return "Временный ночлег есть до конца третьей недели января. Ладе ещё предстоит найти зимний адрес для %s." % families
	if january.get("shelter_missed", false):
		var families := _family_count(JANUARY_SHELTER.remaining_households(state))
		var address := "подтверждённого адреса" if after_winter else "зимнего адреса"
		return "Лада принесла в январе просьбу о жилье, но решение отложили. По книге всё ещё нет %s у %s." % [address, families]
	var shelter: Dictionary = facts.get(DECEMBER_SHELTER.FACT, {})
	if not shelter.is_empty():
		var housed := int(shelter.get("housed_for_winter", 0))
		var total := int(shelter.get("households_total", 2))
		if housed >= total:
			return ""
		if shelter.get("temporary_until") == "new_year":
			if after_winter:
				return "Одну семью приняли при лекарне до весны. У второй ночлег закончился в Новый год. Новой записи о её жилье нет."
			if not january.is_empty():
				return "Одна семья осталась при лекарне до весны. Срок ночлега у другой семьи истёк в Новый год. Лада ищет ей жильё."
			return "Одна семья осталась при лекарне до весны. Другую приняли до Нового года. Ладе ещё предстоит найти ей жильё на остальную зиму."
	if after_winter:
		return "Зимой семьям не записали постоянный адрес. Позднейшего подтверждения ночлега у писаря нет."
	var december: Dictionary = facts.get("december_chapter", {})
	if december.get("shelter_missed", false):
		return "Сушильня теперь работает по ночам. Семьям пришлось уйти, а нового зимнего адреса у них пока нет."
	if december.get("guarantors_missed", false):
		return "Поручители ушли с декабрьского совета без ответа. Зимний адрес семей пока не утверждён."
	if november.get("lodging_missed", false):
		if not december.is_empty():
			return "Семьи по очереди ночуют у городских печей и всё ещё ждут решения о зимнем жилье."
		return "Двор снова отложил решение. У семей по-прежнему нет утверждённого зимнего адреса."
	if november.get("households_missed", false):
		return "На ноябрьское прошение о ночлеге двор не ответил. Семьям всё ещё не определили, где жить зимой."
	var lodging: Dictionary = facts.get(OCTOBER_SHELTER.FACT, {})
	if lodging.is_empty():
		return "Ночлег после окончания сентябрьских пропусков так и не назначили. Семьи снова просят определить, где им остаться на морозы."
	if lodging.get("lodging") == "town_house":
		return "Срок найма дома у лекарни вышел. Семьи ждут распоряжения о зимнем жилье."
	return "Октябрьские пропуска истекли. Семьи ждут решения о зимнем ночлеге и новом допуске к лекарю."

static func _add_november_path_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var order: Dictionary = facts.get(NOVEMBER_NIGHT_PATH.FACT, {})
	if order.is_empty():
		return
	var road: Dictionary = facts.get(NOVEMBER_WINTER_ROAD.FACT, {})
	if not road.is_empty():
		var round_order: Dictionary = facts.get(DECEMBER_GATE.FACT, {})
		if road.get("through") == "first_december_week" and not round_order.get("finished", false):
			var duty: String = {
				"paid_workers": "Двое дорожников отвечают за утренний и вечерний обходы.",
				"district_rota": "Старосты с обоих берегов делят расчистку до вечернего звона.",
				"day_watch": "Дневная смена расчистит проход к рассвету."
			}.get(road.get("crew"), "")
			if not duty.is_empty():
				result.append({"title": "Расчистка зимней дороги", "text": "Первая неделя декабря. " + duty})
		return
	var title := "Ночной проход от пристани"
	if not order.get("finished", false):
		result.append({"title": title, "text": "Распоряжение подписали. Подтверждение, кто добрался до тепла, ещё не поступило."})
		return
	var reached := int(order.get("people_reached", 0))
	var total := int(order.get("people_total", 0))
	if reached < total:
		var text := "До тепла добрались %d из %d человек. Остальным нужен надёжный проход." % [reached, total]
		result.append({"title": title, "text": text})

static func _add_december_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var round_order: Dictionary = facts.get(DECEMBER_GATE.FACT, {})
	if round_order.is_empty():
		return
	var title := "Помощь за речными воротами"
	if not round_order.get("finished", false):
		var text := "Распоряжение об обходе подписали. Староста ещё не принёс отметки о помощи."
		result.append({"title": title, "text": text})
		return
	var completed := int(round_order.get("visits_completed", 0))
	var total := int(round_order.get("visits_total", 0))
	if completed < total:
		var text := "Помощь получили %d из %d дворов. Остальные ждут следующего обхода." % [completed, total]
		if facts.has("january_chapter"):
			text = "В декабре помощь получили %d из %d дворов. Более поздней отметки об обходе остальных нет." % [completed, total]
		result.append({"title": title, "text": text})
	_add_december_claim(result, facts, round_order)
	_add_december_reserve(result, facts)

static func _add_december_claim(result: Array[Dictionary], facts: Dictionary, round_order: Dictionary) -> void:
	var toll: Dictionary = facts.get(DECEMBER_HEARING.FACT, {})
	if not round_order.get("toll_reported", false) or not toll.get("claim_open", true):
		return
	var amount := int(toll.get("claim_amount", round_order.get("toll_amount", 0)))
	if amount <= 0:
		return
	var text := "Записана жалоба на сбор за ночной проход. Заявитель просит вернуть плату. Сумма — %s." % _coin_amount(amount)
	if not toll.is_empty():
		text = "Жалоба на прежний сбор осталась в книге. Заявитель ещё ждёт возврата, сумма — %s. Пока неизвестно, кто взял деньги." % _coin_amount(amount)
	var handover: Dictionary = facts.get(DECEMBER_GATE_REVIEW.FACT, {})
	if handover.get("claim_evidence") == "neighbor_heard_lantern":
		text = "Соседка слышала у ворот слова «за фонарь». Кому отдали монету, она не видела. Жалоба о возврате монеты остаётся у Марека."
	var january_toll: Dictionary = facts.get(JANUARY_TOLL.FACT, {})
	if not january_toll.is_empty():
		if not january_toll.get("claim_open", true):
			return
		text = str(january_toll.get("next_step", text))
	elif (facts.get("january_chapter", {}) as Dictionary).get("toll_missed", false):
		text += " В январе дело снова отложили."
	result.append({"title": "Жалоба на ночной сбор", "text": text})

static func _add_december_reserve(result: Array[Dictionary], facts: Dictionary) -> void:
	var order: Dictionary = facts.get(DECEMBER_WINTER_WATCH.FACT, {})
	var january_supply: Dictionary = facts.get(JANUARY_SUPPLY.FACT, {})
	if order.get("through") != "first_january_week" or january_supply.get("finished", false):
		return
	var duty: String = {
		"relief_and_baker": "Запас на другом берегу доступен для срочной помощи и выдачи пекарю.",
		"relief_only": "За рекой оставили зерно на случай срочной помощи. Пекарь ждёт обычного подвоза.",
		"daylight_deliveries": "Подвоз назначен на утро. На другом берегу ночного запаса нет."
	}.get(order.get("supply_access"), "")
	if not duty.is_empty():
		result.append({"title": "Снабжение другого берега", "text": duty + " Порядок действует до конца первой недели января."})

static func _add_january_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var supply: Dictionary = facts.get(JANUARY_SUPPLY.FACT, {})
	if not supply.is_empty():
		if supply.get("finished", false):
			var households := int(supply.get("households_total", 0))
			var households_waiting := households - int(supply.get("households_supplied", 0))
			if households_waiting > 0:
				var text := "Припасов ждут ещё %d из %d дворов из списка старосты." % [households_waiting, households]
				if facts.has("february_chapter"):
					text = "В январе выдачу подтвердили для %d из %d дворов из списка старосты. Позднейшей отметки по остальным нет." % [households - households_waiting, households]
				result.append({"title": "Недостача за рекой", "text": text})
		else:
			result.append({"title": "Январская доставка", "text": "Распоряжение подписано. Кто получил муку и припасы, станет известно по итогам недели."})
	_add_january_payday_obligations(result, facts)
	var housing: Dictionary = facts.get(JANUARY_HOUSING_CLOSE.FACT, {})
	var february_market: Dictionary = facts.get(FEBRUARY_MARKET.FACT, {})
	if housing.get("concession") == "covered_february_stall" and not february_market.get("workshop_stall_delivered", false):
		result.append({"title": "Место на февральском торге", "text": "Мастерской, которая предоставила зимнее жильё, обещано одно крытое место на февральском торге."})
	var market: Dictionary = facts.get(JANUARY_MARKET_CLOSE.FACT, {})
	var trial: Dictionary = facts.get(FEBRUARY_TRIAL.FACT, {})
	if market.get("through") == "first_february_week" and not trial.get("finished", false):
		var duty: String = {
			"public_scales": "На двух ранних разгрузках городские весы будут открыты всем по очереди.",
			"rebuild_landing": "В обычные часы можно разгружать по два воза. У городских весов прежняя очередь.",
			"carrier_first_slot": "На двух ранних разгрузках первыми примут возы Северина. Он выставит весы и оплатит смены грузчиков."
		}.get(market.get("schedule"), "")
		if not duty.is_empty():
			result.append({"title": "Порядок у причала в феврале", "text": duty + " Распоряжение действует до конца первой недели февраля."})

static func _add_january_payday_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var market: Dictionary = facts.get(JANUARY_MARKET_CLOSE.FACT, {})
	if int(market.get("wages_remaining", -1)) == 0 and int(market.get("bread_remaining", -1)) == 0:
		return
	var payday: Dictionary = facts.get(JANUARY_PAYDAY.FACT, {})
	if payday.get("finished", false):
		var chapter: Dictionary = facts.get("january_chapter", {})
		var deadline := "Назначенный срок — среда четвёртой недели января."
		if int(chapter.get("week", 0)) == 4 and chapter.get("finished", false):
			deadline = "Назначенная среда прошла. Подтверждения выплаты нет."
		var due_wages := int(payday.get("wage_families_still_owed", 0))
		if due_wages > 0 and payday.get("wages_due") == "fourth_january_week_wednesday":
			result.append({"title": "Расчёт на пристани", "text": "За прежнюю разгрузку ещё не заплатили %d из %d семей. %s" % [due_wages, int(payday["wage_families_total"]), deadline]})
		var due_bread := int(payday.get("bread_remaining", 0))
		if due_bread > 0 and payday.get("bread_due") == "fourth_january_week_wednesday":
			result.append({"title": "Расчёт за хлеб", "text": "У пекаря открыты записи о долге для %s. %s" % [_family_count(due_bread), deadline]})
		return
	if not payday.is_empty():
		result.append({"title": "Расчёт на пристани", "text": "Распоряжение подписано. Книга выплат ещё не сверена."})
	var bakery: Dictionary = facts.get(JANUARY_BAKERY.FACT, {})
	var bread_credit := int(bakery.get("bread_credit_families", 0))
	if bread_credit > 0 and bakery.get("credit_due") == "third_january_week_monday":
		result.append({"title": "Расчёт за хлеб", "text": "Пекарь отпустил хлеб в долг для %s. Срок расчёта — понедельник третьей недели января, в день получки на пристани." % _family_count(bread_credit)})
	var waiting := int(bakery.get("families_total", 0)) - int(bakery.get("families_served", 0))
	if waiting > 0:
		result.append({"title": "Хлеб для семей грузчиков", "text": "Хлеб до получки ещё нужен для %s." % _family_count(waiting)})

static func _add_february_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var trial: Dictionary = facts.get(FEBRUARY_TRIAL.FACT, {})
	if not trial.is_empty() and not trial.get("finished", false):
		result.append({"title": "Февральская разгрузка", "text": "Распоряжение подписано. До конца недели писарь сверит, сколько местных возов успело разгрузиться к торгу."})
	var weights: Dictionary = facts.get(FEBRUARY_WEIGHTS.FACT, {})
	var charter: Dictionary = facts.get(FEBRUARY_CHARTER.FACT, {})
	if int(charter.get("pending_sacks", weights.get("pending_sacks", 0))) > 0:
		result.append({"title": "Мешок шерсти ждёт взвешивания", "text": "Два согласованных мешка уже выдали. Третий оставлен под печатью до совместной сверки. Доплату с покупателя не взяли."})
	var ice: Dictionary = facts.get(MARCH_ICE.FACT, {})
	if charter.get("through") == "first_march_week" and not _march_closure_confirmed(ice):
		var duty: String = {
			"public_watch": "Во вторник и четверг городские весы открывают на рассвете. Очередь общая, вес записывает писарь.",
			"alternate_landing": "Днём у причала по очереди принимают возы местных и приезжих.",
			"carrier_bond": "Во вторник воз Северина примут первым. Он платит грузчикам на месте, а писарь записывает плату и вес груза."
		}.get(charter.get("schedule"), "")
		if not duty.is_empty():
			var deadline := " Договор действует до конца первой недели марта"
			if charter.get("ends_at_icebreak", false):
				deadline += " или до ледохода, если лёд пойдёт раньше"
			result.append({"title": "Порядок у причала до ледохода", "text": duty + deadline + "."})

static func _add_march_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var ice: Dictionary = facts.get(MARCH_ICE.FACT, {})
	if not ice.is_empty() and not ice.get("finished", false):
		result.append({"title": "Вывоз с низкого берега", "text": "Последней подводе дали поручение. Что удалось вывезти до закрытия причала, подтвердят отдельно."})
	_add_march_housing(result, facts, ice)
	var crossing: Dictionary = facts.get(MARCH_BRIDGE.FACT, {})
	if crossing.is_empty():
		_add_march_ferry(result, facts)
	elif not _april_crossing_confirmed(facts):
		_add_march_crossing(result, crossing)

static func _add_march_housing(result: Array[Dictionary], facts: Dictionary, ice: Dictionary) -> void:
	if facts.has(APRIL_RIVER_HOMES.FACT):
		return
	var relief: Dictionary = facts.get(MARCH_RELIEF.FACT, {})
	var displaced := int(ice.get("households_displaced", 0)) if _march_closure_confirmed(ice) else 0
	if displaced > 0 and facts.has("april_chapter"):
		result.append({"title": "Жильё для семей с низкого берега",
			"text": "Мартовский срок временного жилья закончился. Семьи ждут осмотра двух домов на Речной улице."})
		return
	var remaining := int(relief.get("remaining_households", displaced))
	if remaining <= 0:
		return
	var text := "Семьи ушли с низкого берега. Жильё ещё нужно для %s." % _family_count(remaining)
	if relief.get("temporary_until") == "third_march_week":
		var chapter: Dictionary = facts.get("march_chapter", {})
		if int(chapter.get("week", 0)) < 4:
			text = "Временную комнату выделили до конца третьей недели марта. Затем снова нужно жильё для %s." % _family_count(remaining)
		else:
			text = "Срок временного ночлега закончился. Жильё ещё нужно для %s." % _family_count(remaining)
	result.append({"title": "Жильё для семей с низкого берега", "text": text})

static func _add_march_ferry(result: Array[Dictionary], facts: Dictionary) -> void:
	var ferry: Dictionary = facts.get(MARCH_FERRY.FACT, {})
	if ferry.get("through") != "end_of_march":
		return
	var duty: String = {
		"hire_public_ferry": "Городская лодка перевозит пассажиров и принимает груз после них.",
		"district_turns": "Оба берега содержат переправу по очереди. Рейсы делят между пассажирами и грузом.",
		"boatmen_contract": "После первого бесплатного рейса лодочники берут плату за переезд."
	}.get(ferry.get("schedule"), "")
	if not duty.is_empty():
		result.append({"title": "Переправа после ледохода", "text": duty + " Распорядок действует до конца марта."})

static func _add_march_crossing(result: Array[Dictionary], crossing: Dictionary) -> void:
	if crossing.get("through") != "second_april_week":
		return
	var duty: String = {
		"city_survey": "Городской мастер должен представить расчёт стоимости моста к концу второй недели апреля.",
		"upper_landing": "Для пеших открыт верхний спуск к лодкам.",
		"carrier_survey": "Северин оплатит обмер для будущего моста. Мастер представит расчёт к концу второй недели апреля. Первые грузовые рейсы в обе среды оставлены Северину."
	}.get(crossing.get("schedule"), "")
	if not duty.is_empty():
		if crossing.get("ferry_terms_extended", false):
			duty += " До конца второй недели апреля действуют прежние условия проезда для пассажиров."
		if crossing.get("city_ferry_freight_funded", false):
			duty += " Купцы заранее внесли плату за апрельский груз. Эти деньги идут на работу лодки, пеших возят бесплатно."
		result.append({"title": "Весенняя переправа", "text": duty})

static func _march_closure_confirmed(ice: Dictionary) -> bool:
	return bool(ice.get("finished", false)) and bool(ice.get("closed_early", false))

static func _april_crossing_confirmed(facts: Dictionary) -> bool:
	var freight: Dictionary = facts.get(APRIL_FREIGHT.FACT, {})
	var survey: Dictionary = facts.get(APRIL_SURVEY.FACT, {})
	return freight.get("finished", false) and survey.get("ferry_term_completed", false)

static func _add_april_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var freight: Dictionary = facts.get(APRIL_FREIGHT.FACT, {})
	var pact: Dictionary = facts.get(APRIL_SOWING_PACT.FACT, {})
	var fields: Dictionary = facts.get(MAY_FIELDS.FACT, {})
	if not freight.is_empty() and not freight.get("finished", false):
		result.append({"title": "Апрельская доставка", "text": "Распоряжение подписано. Кто получил семена и инструменты, подтвердят отдельно."})
	elif freight.get("finished", false) and pact.is_empty():
		var supplied := int(freight.get("seed_groups_supplied", 0))
		var total := int(freight.get("seed_groups_total", 0))
		if supplied < total:
			result.append({"title": "Семена для трёх селений", "text": "Семена получили %d из %d селений. Остальным ещё нужно найти запас для посева." % [supplied, total]})
	var homes: Dictionary = facts.get(APRIL_RIVER_HOMES.FACT, {})
	var homes_reopened := bool(fields.get("finished", false)) and bool(fields.get("river_house_rechecked", false)) \
		and int(fields.get("river_households_returned", 0)) >= int(homes.get("households_total", 2))
	if int(homes.get("repair_pending", 0)) > 0 and not homes_reopened and not facts.has(JUNE_HOUSING.FACT):
		var text := "Семья пока живёт в другом доме. На Речной улице её дом ещё не разрешили занять."
		var may: Dictionary = facts.get("may_chapter", {})
		match str(homes.get("temporary_until", "")):
			"first_may_week":
				text = "Дом укрепили. Повторный осмотр назначен на первую неделю мая, до конца этой недели у жильцов есть комната."
				if int(may.get("week", 0)) > 1:
					text = "Срок временной комнаты прошёл. Подтверждения возвращения в дом пока нет."
			"end_may":
				text = "Вторая семья остаётся в комнате мастерской до конца мая. Мастерской взамен дали сухой городской сарай."
				if may.get("finished", false):
					text = "Сроки временной комнаты и права на городской сарай закончились. Дом на Речной улице ещё требует ремонта. Новый ночлег семье не подтвердили."
		result.append({"title": "Второй дом на Речной улице", "text": text})
	if not pact.is_empty() and not fields.get("finished", false):
		var ready := int(pact.get("groups_ready", 0))
		var total := int(pact.get("groups_total", 0))
		result.append({"title": "Начало весеннего сева",
			"text": "До конца первой недели мая назначены работы. К севу готовы %d из %d селений: у них есть семена и упряжки." % [ready, total]})

static func _add_may_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var fields: Dictionary = facts.get(MAY_FIELDS.FACT, {})
	if not fields.is_empty() and not fields.get("finished", false):
		result.append({"title": "Майский сев", "text": "Распоряжение подписано. К концу недели старосты подтвердят, какие поля засеяли."})
	elif fields.get("finished", false):
		var sown := int(fields.get("fields_sown", 0))
		var total := int(fields.get("fields_total", 0))
		if sown < total and not facts.has("september1249_chapter"):
			result.append({"title": "Незасеянные поля", "text": "За первую неделю засеяли %d из %d полей. Остальные пока остаются без посева." % [sown, total]})
		var loans := int(fields.get("loan_groups", 0))
		if loans > 0 and fields.get("loan_due") == "autumn_measure" and not facts.has(SEPTEMBER_SEED.FACT):
			var text := "Семена одолжили для %d из %d селений. Возврат назначен после осеннего обмера урожая." % [loans, total]
			var harvest: Dictionary = facts.get(SEPTEMBER_HARVEST.FACT, {})
			if harvest.get("finished", false):
				text = "Осенний обмер начали. Теперь старостам и казначею предстоит сверить возврат семян, одолженных весной."
			result.append({"title": "Семена, выданные в долг", "text": text})
	var land: Dictionary = facts.get(MAY_LAND_RIGHTS.FACT, {})
	var boundary: Dictionary = facts.get(JUNE_BOUNDARY.FACT, {})
	if not land.is_empty() and not boundary.get("settled", false):
		_add_may_land_obligations(result, land)
	var work: Dictionary = facts.get(MAY_COMMON_WORK.FACT, {})
	var settlement: Dictionary = facts.get(MAY_SETTLEMENT.FACT, {})
	var june: Dictionary = facts.get("june_chapter", {})
	var crossing: Dictionary = facts.get(JUNE_CROSSING.FACT, {})
	var june_week := int(june.get("week", 0))
	var estate_credit := int(settlement.get("estate_credit_days", work.get("estate_credit_days", 0)))
	if estate_credit > 0 and june_week <= 2 and not crossing.get("finished", false):
		result.append({"title": "Очередь усадьбы на общих работах",
			"text": "За усадьбой уже записали один отработанный день. Его учтут при распределении общих работ до конца второй недели июня."})
	if settlement.get("through") == "second_june_week":
		if june_week <= 2:
			_add_may_path_obligation(result, settlement, crossing, boundary)
	elif int(work.get("segments_cleared", 0)) < int(work.get("segments_total", 0)):
		result.append({"title": "Канавы вдоль полевой дороги", "text": "Один участок канавы ещё не расчищен. Дороге нужен повторный осмотр."})

static func _add_june_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var june: Dictionary = facts.get("june_chapter", {})
	var crossing: Dictionary = facts.get(JUNE_CROSSING.FACT, {})
	if crossing.get("finished", false):
		if int(june.get("week", 0)) > 2:
			var road := _june_road_condition(crossing)
			if not road.is_empty():
				result.append({"title": "Полевой проезд после ливня", "text": road})
		var freight_total := int(crossing.get("freight_total", 0))
		var freight_received := int(crossing.get("freight_delivered", 0))
		if freight_received < freight_total:
			result.append({"title": "Возы после ливня",
				"text": "После ливня у пристани приняли %d из %d партий. Доставку остального груза пока не подтвердили." % [freight_received, freight_total]})
	var boundary: Dictionary = facts.get(JUNE_BOUNDARY.FACT, {})
	var seed: Dictionary = facts.get(SEPTEMBER_SEED.FACT, {})
	var land_duties := PackedStringArray()
	if boundary.get("shared_harvest_due", false) and not seed.get("shared_harvest_settled", false):
		land_duties.append("Ива и Левон договорились, как поделить урожай со спорной полосы. Сам раздел состоится после уборки.")
	if boundary.get("grazing_return_due", false) and not seed.get("grazing_returned", false):
		land_duties.append("Оба двора уберут свой посев с выгона. После уборки выгон снова откроют для скота.")
	if not land_duties.is_empty():
		result.append({"title": "Полоса Ивы и Левона после разбора", "text": " ".join(land_duties)})
	var housing: Dictionary = facts.get(JUNE_HOUSING.FACT, {})
	var housing_duty := str(housing.get("outstanding", ""))
	var shelter: Dictionary = facts.get(OCTOBER_FIRST_FROST.FACT, {})
	if housing.get("temporary_until") == "autumn_fair" and facts.has(SEPTEMBER_FAIR.FACT):
		housing_duty = "Срок пользования городским сараем истёк на первом осеннем торгу. Подтверждения возврата отсека пока нет."
		if shelter.get("shed_returned", false):
			housing_duty = ""
	elif housing.get("temporary_until") == "until_harvest":
		var harvest: Dictionary = facts.get(SEPTEMBER_HARVEST.FACT, {})
		if not shelter.is_empty():
			housing_duty = ""
			if shelter.get("repair_pending", false):
				housing_duty = "Опоры второго дома ещё требуют ремонта. Ночлег семьи перед зимой учитывают отдельно."
		elif harvest.get("finished", false):
			housing_duty = "Срок комнаты в приходском доме закончился с жатвой. Ремонт второго дома и новый ночлег семье ещё не подтвердили."
	if not housing_duty.is_empty():
		result.append({"title": "Порядок на Речной улице", "text": housing_duty})

static func _add_july_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var trial: Dictionary = facts.get(JULY_TRIAL.FACT, {})
	if not trial.get("finished", false):
		return
	var receipt: Dictionary = facts.get(JULY_RECEIPT.FACT, {})
	var accounts: Dictionary = facts.get(SEPTEMBER_ACCOUNTS.FACT, {})
	var held := int(accounts.get("old_hold_remaining", receipt.get("held_remaining", trial.get("cargo_held", 0))))
	if held > 0:
		var toll := int(accounts.get("old_toll_remaining", receipt.get("toll_due", held * JULY_TRIAL.TOLL_PER_LOT)))
		var lots := "июльскую партию муки" if held == 1 else "%d июльские партии муки" % held
		var text := "По последней записи северная застава удерживает %s." % lots
		if toll > 0:
			text += " Сборщик требует %s за выдачу." % RESOURCE_PRICE.caption({"gold": toll})
		if not accounts.is_empty():
			text += " После сентябрьского расчёта отметки о выдаче этой муки ещё нет."
		elif facts.has(JULY_COMPACT.FACT):
			text += " Порядок будущего проезда записан отдельно. Отметки о выдаче этой муки ещё нет."
		result.append({"title": "Мука под караулом северной заставы", "text": text})
	if int(trial.get("waiting_at_landing", 0)) > 0:
		result.append({"title": "Июльская мука у верхнего спуска",
			"text": "К июльскому торгу одну партию оставили под навесом у верхнего спуска. Позднейшей расписки о доставке нет."})
	var compact: Dictionary = facts.get(JULY_COMPACT.FACT, {})
	if compact.get("signed", false) and not facts.has(AUGUST_CHARTER.FACT):
		result.append({"title": "Пропуска через северную заставу",
			"text": str(compact.get("summary", ""))})

static func _add_august_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var convoy: Dictionary = facts.get(AUGUST_CONVOY.FACT, {})
	if not convoy.get("finished", false):
		return
	var market: Dictionary = facts.get(AUGUST_MARKET.FACT, {})
	var fair: Dictionary = facts.get(SEPTEMBER_FAIR.FACT, {})
	var accounts: Dictionary = facts.get(SEPTEMBER_ACCOUNTS.FACT, {})
	var shortage := int(market.get("shortage", convoy.get("shortage", 0)))
	if shortage > 0 and fair.is_empty():
		var text := "К августовскому торгу не хватило партий муки — %d." % shortage
		if int(market.get("relief_orders", 0)) > 0:
			text += " Учтена выпечка из зерна, которое выдали пекарям после задержки."
		result.append({"title": "Заказы пекарей на август", "text": text})
	var dispute_open: bool = accounts.get("weights_dispute_open", not market.is_empty() and not market.get("dispute_resolved", false))
	if dispute_open:
		var text := "Писцы записали спор о мучной мерке. Дату сверки с продавцом ещё не назвали."
		if int(market.get("held_lots", 0)) > 0:
			text += " Мешки из спорной продажи стоят под печатью."
		if not accounts.is_empty():
			text = "Сентябрьский расчёт не закрыл спор об августовской мучной мерке. Ведомость остаётся у писцов."
		result.append({"title": "Спор о мучной мерке", "text": text})
	var review: Dictionary = facts.get(AUGUST_REVIEW.FACT, {})
	var pending := int(accounts.get("claims_remaining", review.get("claims_pending", 0)))
	if pending > 0:
		var amount := RESOURCE_PRICE.caption({"gold": pending})
		var text := "Августовский простой оценили в %s. До осеннего торга выборным от пристани и рынка предстоит назначить день разбора." % amount
		if not accounts.is_empty():
			text = "После сентябрьского расчёта осталось выплатить %s за августовский простой." % amount
		elif not fair.is_empty():
			text = "Первый осенний торг прошёл. В книге ещё нет расписки о выплате %s за августовский простой." % amount
		result.append({"title": "Плата за ожидание возов", "text": text})
	if review.get("priority_unloading", false) and fair.is_empty():
		result.append({"title": "Первое свободное место у настила",
			"text": "На первом осеннем торгу гильдии обещана первая свободная разгрузка за поручительство по простою."})
	var charter: Dictionary = facts.get(AUGUST_CHARTER.FACT, {})
	if not charter.is_empty() and fair.is_empty():
		result.append({"title": "Порядок первого осеннего торга", "text": str(charter.get("summary", ""))})

static func _add_september1249_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var harvest: Dictionary = facts.get(SEPTEMBER_HARVEST.FACT, {})
	if harvest.get("finished", false) and int(harvest.get("fields_pending", 0)) > 0:
		result.append({"title": "Поля, оставшиеся без обмера",
			"text": "В сентябрьскую ведомость включили %d из %d засеянных полей. По остальным ещё нет мерной записи." % [
				int(harvest.get("fields_measured", 0)), int(harvest.get("fields_sown", 0))]})
	var seed: Dictionary = facts.get(SEPTEMBER_SEED.FACT, {})
	var winter: Dictionary = facts.get(OCTOBER_WINTER_COMMITMENT.FACT, {})
	var remaining := int(winter.get("remaining_seed_due", seed.get("remaining_seed_due", 0)))
	if remaining <= 0:
		return
	var text := "Остаток весеннего займа — %s." % RESOURCE_PRICE.caption({"grain": remaining})
	if seed.get("deadline") == SEPTEMBER_SEED.NEXT_PAYMENT:
		var october: Dictionary = facts.get("october1249_chapter", {})
		if winter.get("seed_deadline_missed", false) or october.get("finished", false):
			text += " Срок пришёлся на четвёртую неделю октября. Расписки о возврате остатка нет."
		else:
			text += " Срок возврата назначен на четвёртую неделю октября."
	result.append({"title": "Семена, выданные в долг", "text": text})

static func _add_october1249_obligations(result: Array[Dictionary], state: WorldState) -> void:
	var facts := state.facts
	var reserve: Dictionary = facts.get(OCTOBER_RESERVE.FACT, {})
	var winter: Dictionary = facts.get(OCTOBER_WINTER_COMMITMENT.FACT, {})
	var sealed := state.winter_grain_remaining()
	if sealed > 0:
		result.append({"title": "Зерно под зимней печатью",
			"text": "В отдельном отсеке под зимней печатью %s. Эти меры не входят в свободный запас." % RESOURCE_PRICE.caption({"grain": sealed})})
	var plan: Dictionary = reserve.get("allocated", {})
	if not reserve.get("finished", false):
		var shipments := PackedStringArray()
		if int(plan.get("villages", 0)) > 0:
			shipments.append("для селений — " + RESOURCE_PRICE.caption({"grain": plan["villages"]}))
		if int(plan.get("bakers", 0)) > 0:
			shipments.append("для пекарей — " + RESOURCE_PRICE.caption({"grain": plan["bakers"]}))
		if not shipments.is_empty():
			result.append({"title": "Октябрьская выдача из амбаров",
				"text": "В ведомости " + ", ".join(shipments) + ". Получатели пока не подтвердили выдачу."})
	var shelter: Dictionary = facts.get(OCTOBER_FIRST_FROST.FACT, {})
	var housing_duty := str(shelter.get("outstanding", ""))
	if not winter.is_empty():
		housing_duty = ""
		var pending := int(winter.get("winter_housing_pending", 0))
		var temporary := int(winter.get("temporary_households", 0))
		if pending > 0:
			housing_duty = "Место на зиму ещё нужно для %s." % _family_count(pending)
			if temporary > 0:
				housing_duty += " Приход давал временное место для %s. Записи о продлении нет." % _family_count(temporary)
	if not housing_duty.is_empty() and not facts.has(NOVEMBER_1249_LODGING.FACT):
		result.append({"title": "Ночлег перед морозами", "text": housing_duty})
	var hearing: Dictionary = facts.get(OCTOBER_RESERVE_HEARING.FACT, {})
	if not facts.has(NOVEMBER_1249_HEARING.FACT) and winter.get("hearing_open", hearing.get("hearing_open", false)):
		result.append({"title": "Разбор октябрьской выдачи",
			"text": "Жалобу и обе ведомости передали судьям. Их выводов в канцелярии пока нет."})

static func _add_november1249_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var supply: Dictionary = facts.get(NOVEMBER_1249_SUPPLY.FACT, {})
	if not supply.is_empty() and not supply.get("finished", false):
		result.append({"title": "Ноябрьский подвоз к пекарне",
			"text": "Распоряжение подписано. Что дошло до получателей и что вернулось в запас, подтвердит приёмка."})
	var year_end: Dictionary = facts.get(DECEMBER_1249_YEAR_END.FACT, {})
	var lodging: Dictionary = facts.get(NOVEMBER_1249_LODGING.FACT, {})
	var january: Dictionary = facts.get(JANUARY_1250_FINALE.FACT, {})
	var pending := int(january.get("winter_housing_remaining", year_end.get("winter_housing_pending", lodging.get("winter_housing_pending", 0))))
	if pending > 0:
		var text := "Жильё до весны ещё нужно для %s." % _family_count(pending)
		var november: Dictionary = facts.get("november1249_chapter", {})
		if int(lodging.get("temporary_households", 0)) > 0:
			if facts.has("december1249_chapter") or november.get("finished", false):
				text += " Ночлег при караульне давали до конца ноября. Записи о продлении нет."
			else:
				text += " До конца ноября семьи могут ночевать при караульне."
		result.append({"title": "Зимнее жильё", "text": text})
	var hearing: Dictionary = facts.get(NOVEMBER_1249_HEARING.FACT, {})
	var bread: Dictionary = facts.get(DECEMBER_1249_BREAD.FACT, {})
	if hearing.get("hearing_open", false) and not bread.get("prior_hearing_closed", false):
		var fuel: Dictionary = facts.get(DECEMBER_1249_FUEL.FACT, {})
		var text := "Судьи вызвали раздатчика по жалобе на октябрьскую выдачу."
		if fuel.get("hearing_witness_arrived", false):
			text = "Раздатчик пришёл. Жалобу можно разобрать вместе с декабрьской выдачей хлеба."
			if not bread.is_empty():
				text = "Раздатчик пришёл в декабре. Подписанного итога по жалобе всё ещё нет."
		elif hearing.get("hearing_due") == NOVEMBER_1249_HEARING.HEARING_DUE:
			text += " Разбор назначили на первую неделю декабря."
		result.append({"title": "Ноябрьская жалоба о хлебе", "text": text})

static func _add_december1249_obligations(result: Array[Dictionary], facts: Dictionary) -> void:
	var smoke: Dictionary = facts.get(NOVEMBER_1249_SMOKE.FACT, {})
	var fuel: Dictionary = facts.get(DECEMBER_1249_FUEL.FACT, {})
	var bread: Dictionary = facts.get(DECEMBER_1249_BREAD.FACT, {})
	var testimony: Dictionary = facts.get(DECEMBER_1249_TESTIMONY.FACT, {})
	var year_end: Dictionary = facts.get(DECEMBER_1249_YEAR_END.FACT, {})
	var summons: Dictionary = facts.get(JANUARY_1250_SUMMONS.FACT, {})
	var review: Dictionary = facts.get(JANUARY_1250_REVIEW.FACT, {})
	var repair_pending: bool = smoke.get("repair_pending", false)
	if fuel.get("finished", false):
		repair_pending = fuel.get("repair_pending", repair_pending)
	if year_end.get("repair_pending", repair_pending):
		result.append({"title": "Дымоход городской пекарни",
			"text": "Одну печь закрыли после ноябрьского задымления. Записи о завершении ремонта дымохода ещё нет."})
	if not fuel.is_empty() and not fuel.get("finished", false):
		result.append({"title": "Декабрьский обогрев",
			"text": "Распоряжение подписано. Приёмка покажет, где открыли тёплые места и какие пекарни готовы к работе."})
	if fuel.get("finished", false):
		var warm := int(year_end.get("warm_groups_served", fuel.get("warm_groups_served", 0)))
		var total := int(year_end.get("warm_groups_total", fuel.get("warm_groups_total", 0)))
		if warm < total:
			result.append({"title": "Декабрьские места у тёплых печей",
				"text": "Согреться успели жители %d из %d улиц. Остальные ещё ждут места у печи." % [warm, total]})
	if not bread.is_empty():
		var served := int(year_end.get("bread_groups_served", bread.get("bread_groups_served", 0)))
		var total := int(year_end.get("bread_groups_total", bread.get("bread_groups_total", 0)))
		if served < total:
			result.append({"title": "Декабрьская выдача хлеба",
				"text": "Хлеб получили %d из %d семей в списке. Остальные ждут выдачи." % [
					served * DECEMBER_1249_BREAD.HOUSEHOLDS_PER_GROUP, total * DECEMBER_1249_BREAD.HOUSEHOLDS_PER_GROUP]})
	if review.is_empty() and year_end.get("review_due", testimony.get("review_due", "")) == DECEMBER_1249_TESTIMONY.REVIEW_DUE:
		var text := "Сверку записей о пути обоза назначили на вторую неделю января 1250 года."
		if summons.get("finished", false) and summons.get("review_received", false):
			text = "Бумаги принесли на второй неделе января 1250 года. Решение по сверке ещё предстоит записать."
		result.append({"title": "Повторная сверка пути зимнего обоза",
			"text": text})
	if not summons.get("finished", false) or not summons.get("account_received", false):
		match str(year_end.get("account_due", "")):
			DECEMBER_1249_YEAR_END.LOCAL_DUE:
				result.append({"title": "Следующая сверка зимних списков",
					"text": "Выборные принесут зимние списки в первую неделю января 1250 года."})
			DECEMBER_1249_YEAR_END.CHANCERY_DUE:
				result.append({"title": "Следующая сверка зимних списков",
					"text": "Канцелярия назначила сверку зимних списков на вторую неделю января 1250 года."})

static func _add_may_land_obligations(result: Array[Dictionary], land: Dictionary) -> void:
	var settled := int(land.get("families_settled", 0))
	var total := int(land.get("families_total", 0))
	var june_review: bool = land.get("temporary_until") == "second_june_week"
	if settled < total:
		var text := "Право на посев определили для %d из %d семей. Право другой семьи на спорную полосу ещё не закрепили." % [settled, total]
		if june_review:
			text += " Разбор назначили на вторую неделю июня."
		result.append({"title": "Граница пашни", "text": text})
	elif june_review:
		var text := "Временное соглашение по полосе действует до конца второй недели июня. Затем сторонам нужно решить, как закрепить границу."
		if land.get("rule") == "loan_common_strip":
			text = "Обе семьи посеяли на краю общего выгона. К концу второй недели июня старосте надо сверить уговор. Вопрос о старой меже остаётся открытым."
		if land.get("lease_payment_due", false):
			text += " Урожай со спорной полосы записывают отдельно, пока стороны не определят доли."
		result.append({"title": "Временное пользование полосой", "text": text})

static func _add_may_path_obligation(result: Array[Dictionary], settlement: Dictionary, crossing: Dictionary, boundary: Dictionary) -> void:
	var duty: String = {
		"city": "За осмотр полевой дороги отвечает город.",
		"village_rota": "За осмотр полевой дороги отвечают селения по очереди.",
		"lease_credit": "Две семьи взяли смены у канавы. Если разбор назначит передачу части урожая, писарь сверит дни работы при обеих семьях и запишет зачёт."
	}.get(settlement.get("maintenance"), "")
	if duty.is_empty():
		return
	if settlement.get("maintenance") == "lease_credit" and boundary.get("settled", false):
		duty = "Смены у канавы сверили при разборе межи." if boundary.get("crop_credit_complete", false) else "Две семьи взяли смены у канавы."
	if crossing.get("finished", false):
		var road := _june_road_condition(crossing)
		if not road.is_empty():
			duty += " " + road
	elif int(settlement.get("segments_remaining", 0)) > 0:
		duty += " Один участок канавы ещё предстоит расчистить."
	result.append({"title": "Порядок на полевой дороге", "text": duty + " Договор действует до конца второй недели июня."})

static func _june_road_condition(crossing: Dictionary) -> String:
	var road := "Нижнюю канаву ещё предстоит расчистить." if int(crossing.get("segments_remaining", 0)) > 0 else ""
	if not crossing.get("passable", false):
		road += " По нижней дороге пока не пропускают гружёные возы."
	return road.strip_edges()

static func _family_count(count: int) -> String:
	return {1: "одной семьи", 2: "двух семей", 3: "трёх семей"}.get(count, "%d семей" % count)

static func _needs_rural_relief(facts: Dictionary, autumn_grain_verdict: Dictionary) -> bool:
	return autumn_grain_verdict.get("choice") == "creditor" \
		or (facts.get("grain_debt_verdict") == "creditor" and facts.get("rural_repair", "") in ["", "missed"])

static func _winter_milling_text(state: WorldState) -> String:
	var claim: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	var receipt: Dictionary = claim.get("autumn_payment", {})
	var october: Dictionary = state.facts.get(OCTOBER_MILL.FACT, {})
	var outstanding := OCTOBER_MARKET_DEBT.outstanding_balance(state)
	var fair: Dictionary = state.facts.get(OCTOBER_MARKET_DEBT.FACT, {})
	if not fair.is_empty():
		return "Старшины услышали сумму на торге. Казна ещё должна мельнику %s. Срок выплаты не назначили." % _coin_amount(outstanding) if outstanding > 0 else ""
	var chapter: Dictionary = state.facts.get("october_chapter", {})
	if outstanding > 0 and chapter.get("market_debt_missed", false):
		return "Мельник не получил ответа и на октябрьском торге. Казна всё ещё должна ему %s за зимний помол." % _coin_amount(outstanding)
	if not october.is_empty():
		if outstanding == 0:
			return ""
		return "Марек подтвердил долг при работниках мельницы. Остаток — %s. Срок выплаты ещё не назначили." % _coin_amount(outstanding)
	if outstanding > 0 and state.facts.has("october_chapter"):
		return "Сентябрьский срок выплаты за зимний помол истёк. Мельник ждёт расчёта. Остаток — %s." % _coin_amount(outstanding)
	var amount := int(claim.get("amount", MILLERS_CLAIM.WORK_DEBT))
	var remaining := int(receipt.get("remaining", amount - int(receipt.get("paid", 0))))
	match str(receipt.get("status", "")):
		"paid": return ""
		"installments":
			return "В книгу внесли первый взнос. Остаток к выплате за зимний помол — %s." % _coin_amount(remaining) if remaining > 0 else ""
		"extended":
			return "Мельник согласился подождать с оплатой за зимний помол. Сумма открытого счёта — %s." % _coin_amount(remaining) if remaining > 0 else ""
	if not MILLERS_CLAIM.outstanding(state):
		return ""
	if claim.get("status") == "autumn_debt":
		return "Казна обязалась заплатить за зимний помол. Сумма к оплате осенью — %s." % _coin_amount(amount)
	return "Мельник предъявил расписку за зимний помол. Марек ждёт решения по этому счёту."

static func _family_guard_text(facts: Dictionary) -> String:
	match str(facts.get("family_guard_review_result", "")):
		"day_visit":
			return "Семья приезжала днём. Адела ещё не решила, можно ли оставаться в замке на ночь, и просит назвать обе смены у детской."
		"reviewed":
			return "Проверяющий сверил книгу с караулом. Дети пока за городом. День возвращения оставили за Аделой."
		"unverified":
			return "Караул у детской не подтвердили. Адела ждёт имени того, кто отвечает за ночную смену."
	if facts.has("family_guard_review_due"):
		return "Лада назначила проверку. Отчёт о том, кто стоит у детской, ещё не пришёл."
	match str(facts.get("family_letter_reply", "")):
		"awaiting_guards":
			return "Адела спрашивает, кто покажет её человеку книгу смен. Она ждёт имени, прежде чем говорить с детьми о возвращении."
		"ready_to_discuss":
			return "Адела согласилась прислать своего свидетеля. Ему ещё предстоит сверить, кого ставят к двери детей."
	return ""

static func _north_gate_text(facts: Dictionary) -> String:
	var shelter := str(facts.get("north_shelter_result", ""))
	var shelter_gap := " Лада ещё ждёт распоряжения о жилье для семей." if shelter == "unassigned" else ""
	match str(facts.get("autumn_gate_detail", "")):
		"late_cargo":
			return "Муку приняли в амбар. Семьи ждут у ворот. Лада просит прислать писаря и разместить их в сторожевом дворе."
		"late_shelter":
			return "Семьи ночуют в сторожевом дворе. Писарь ещё ищет поручителей для допуска в город. Возчики увезли муку на соседний торг."
		"cargo_admitted":
			return shelter_gap.strip_edges()
		"cargo_stored":
			return "Мука в сухом частном складе. Покупателю и возчикам нужно представить исправленную накладную перед выдачей." + shelter_gap
		"families_admitted":
			if facts.has("autumn_permit_resolution"):
				return ""
			return "Семьи получили пропуска на неделю под поручительство местных хозяев. К концу недели писцу нужно проверить, кто останется в городе."
		"families_supplied":
			return "Семьям выдали хлеб. Писарь продолжает искать поручителей для допуска в город." + shelter_gap
	var followup := str(facts.get("north_gate_followup", ""))
	var text := ""
	match followup:
		"cargo_on_hold":
			text = "Телеги с мукой стоят под навесом. Писарь ждёт накладную, которую сможет сверить с книгой заставы."
		"families_waiting":
			match shelter:
				"outer_yard": text = "У семей есть кров в сторожевом дворе. Лада ищет людей, которые подтвердят их имена для допуска в город."
				"parish_homes": text = "Семьи приняли по приходам. Писарь ждёт поручителей, прежде чем записать, кого из них впустят в город."
				_: text = "Семьи всё ещё у ворот. Писарь ждёт тех, кто сможет подтвердить их имена."
	if followup.is_empty():
		match str(facts.get("north_gate_relief", "")):
			"cargo": text = "Мука в городе, но по последней записи семьи ещё ждут допуска."
			"families": text = "Семьи впустили. Писарь ещё не записал, пропустили ли обоз с мукой."
			"missed": text = "Семьи остались у ворот. Возчики отвели муку под навес, пока караул ждал распоряжения."
	return (text + shelter_gap).strip_edges()

static func _coin_amount(amount: int) -> String:
	return "%d %s" % [amount, "монета" if amount == 1 else "монеты"]

static func _vardan_hearing_text(facts: Dictionary) -> String:
	match str(facts.get("vardan_stance", "")):
		"released_for_hearing":
			return "У Дарена есть расписка Вардана о явке. Хозяева складов просят вывесить дату слушания."
		"in_custody":
			return "Вардан остаётся под стражей. Судьям ещё предстоит разобрать обстоятельства передачи печати."
	var verdict: Dictionary = facts.get("council_verdict", {})
	if verdict.get("choice") != "handle_vardan":
		return ""
	match str(facts.get("vardan_hearing", "")):
		"voluntary_testimony":
			return "Вардан обещал ответить о передаче печати. Прежде он просит огласить, какие гарантии получили его люди."
		"summons_issued":
			return "Судьи выписали Вардану вызов. Получение вызова и явка пока не подтверждены."
		"witnesses_first":
			return "Марек ждёт от горожан копии ночных распоряжений. Судьи сверят их с показаниями до вызова Вардана."
	return ""

static func _vardan_compensation_text(facts: Dictionary) -> String:
	match str(facts.get("vardan_compensation_result", "")):
		"two_paid": return "Двое хозяев складов получили зерно и сняли свои требования. Третий получил расписку о приёме заявления и ждёт отдельного решения по своей пропавшей бочке масла."
		"claims_registered": return "Судьи выдали расписки о приёме требований. По каждому ещё предстоит сверить бумаги об убытках и решить, сколько вернуть."
	match str(facts.get("vardan_compensation", "")):
		"settlement": return "Писарю предстоит сверить убытки и принять согласие тех, кто захочет рассчитаться с Варданом без суда. Для этих выплат он обещал шесть мер своего зерна."
		"individual_claims": return "Судьи ждут расписки о потерях и разбирают требования отдельно. Порядок приёма жалоб утверждён, сумма возмещения по каждому делу ещё не решена."
	return "Пострадавшие ещё не знают, к кому идти за возмещением убытков. Условия сделки с Варданом защищают лодочников от преследования за рейсы до сделки."
