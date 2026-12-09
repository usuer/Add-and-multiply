extends RefCounted

const HEARING := preload("res://simulation/october1249_hearing.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const SEED := preload("res://simulation/september1249_seed.gd")
const FACT := "october1249_winter"
const CASE_ID := "october1249_winter_commitment"
const TITLE := "Первый снег над Арденом"
const RELIEF_LIMIT := 2

static func terms(state: WorldState) -> Dictionary:
	var hearing: Dictionary = state.facts.get(HEARING.FACT, {})
	if state.facts.has(FACT) or hearing.is_empty():
		return {}
	var sealed := remaining_reserve(state)
	var grain := maxi(0, int(state.resources.get("grain", 0)))
	var context := _context(sealed, grain, hearing, state.facts.get("october1249_shelter", {}))
	var hold_title := "Оставить зимний запас под печатью"
	if sealed == 0:
		hold_title = "Оставить свободное зерно в амбаре" if grain > 0 else "Отказать в выдаче до пополнения запаса"
	var stock_issue := clampi(grain, 1, RELIEF_LIMIT)
	var options := {
		"keep_reserve_under_seal": _option(hold_title),
		"appoint_winter_watch": _option("Поставить дежурных у амбара и принимать просьбы о тепле и хлебе")
	}
	if sealed > 0:
		var amount := RESOURCE_PRICE.caption({"grain": mini(sealed, RELIEF_LIMIT)})
		options["issue_from_sealed_reserve"] = _option("Открыть зимний запас для выдачи деревне · " + amount)
	options["issue_from_open_stock"] = _option("Отмерить зерно деревне из свободного запаса", {"grain": stock_issue}, grain)
	var due := _seed_due(state)
	if due > 0:
		context += "\n\nСегодня срок расчёта по майским распискам. К возврату осталось мер — %d." % due
		var repayment := _collectible_seed_return(state, due)
		if repayment > 0:
			var amount := RESOURCE_PRICE.caption({"grain": repayment})
			context += " Гаврила привёз зерно. «Вот что собрали. То, что семьям оставили на зиму, не трогали»."
			options["receive_seed_repayment"] = _option("Принять привезённое зерно в счёт майского займа · " + amount)
			options["receive_seed_repayment"]["grain_returned"] = repayment
		else:
			context += " По обмеру свободного зерна после доли князя и дворов не осталось."
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var sealed := remaining_reserve(state)
	var winter_issued := 0
	var open_issued := 0
	var seed_repaid := 0
	var summary := ""
	var outcome := ""
	var scene := ""
	var cost: Dictionary = option["cost"]
	match choice_id:
		"keep_reserve_under_seal":
			summary = "Зимний запас оставили под печатью. Последней выдачи в октябре не было."
			outcome = "Вы оставляете печать целой. Старосте выдают копию описи, чтобы он знал, что здесь есть и за чем можно просить в морозы. На деревенскую телегу сегодня ничего не грузят."
			scene = "Ремиг укрывает пустой воз рогожей. Девушка с лукошком молча провожает его взглядом. На ступенях староста читает копию описи и спрашивает писца: «Как рано завтра открываете?»"
			if sealed == 0:
				summary = "Зерно деревне по этому приказу не выдали."
				outcome = "Марек записал, что по этому приказу зерно из амбара не выдадут. Староста попросил сказать это возчику сразу. Ремиг снял с телеги пустые мешки, чтобы утром люди не ждали его у мельницы зря."
				scene = "Ремиг сворачивает пустые мешки на ступенях амбара. «Если завтра ответ тот же, пришлите мальчишку к мосту. Я хоть успею дать лошадь соседу»."
			var reaction := "Двор оставил припасы для будущих холодов."
			if sealed == 0 and int(state.resources.get("grain", 0)) == 0:
				reaction = "Двор не стал обещать припасы, пока амбар пуст."
			(state.factions["nobility"] as FactionState).react(state.calendar.cycle, 1, reaction)
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, -1, "Запрос деревни на зерно перед морозами не удовлетворили.")
		"appoint_winter_watch":
			summary = "На первую холодную неделю поставили дежурных. Они примут просьбы и сверят запас."
			outcome = "Староста и пекарь делят дежурство по утрам. Марек вписывает их имена на дверь амбара. Будут принимать просьбы, проверять, кто в тепле, и показывать людям опись. Сегодня никто не получает обещания о выдаче."
			scene = "В первый снег пекарь приходит к амбару, стряхивает снег с рукавов и садится рядом со старостой. «Ты знаешь деревни, я знаю город. Начнём с тех, кто ночует на холоде»."
			state.public_order = mini(100, state.public_order + 1)
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1, "Городские и сельские дежурные вместе принимают просьбы о помощи.")
		"issue_from_sealed_reserve":
			winter_issued = mini(sealed, RELIEF_LIMIT)
			var amount := RESOURCE_PRICE.caption({"grain": winter_issued})
			summary = "Часть зимнего запаса выдали деревне. Остаток сверили и снова опечатали."
			outcome = "При старосте Марек снимает печать. На деревенскую телегу идёт %s. Староста подтверждает выдачу. Остаток снова под печатью." % amount
			if winter_issued == sealed:
				summary = "Весь зимний запас выдали деревне. Под печатью зерна больше нет."
				outcome = "При старосте Марек снимает печать. На телегу идёт весь зимний запас, %s. Амбарщик показывает пустой ларь. В описи остаётся запись об этой выдаче." % amount
			scene = "Ремиг затягивает верёвку на нагруженной телеге. «На первой горке встречные будут, только не ставьте сани поперёк», — говорит он старосте. Тот идёт перед лошадью и сам отворяет ворота."
		"issue_from_open_stock":
			open_issued = int(cost["grain"])
			summary = "Деревня получила зерно из свободного запаса."
			outcome = "На телегу идёт зерно из открытого ларя, %s. Марек записывает расход в общей книге. Староста забирает расписку вместе с грузом." % RESOURCE_PRICE.caption(cost)
			if sealed > 0:
				summary += " Зимний запас под печатью сохранили."
				outcome += " Печать на зимнем ларе осталась цела."
			scene = "У околицы Ремиг кричит, чтобы его пропустили к мельнице. Сельский мальчишка соскребает снег с жерди и бросает её под колесо. «Сюда сворачивай. Мельник уже ждёт»."
		"receive_seed_repayment":
			seed_repaid = int(option["grain_returned"])
			summary = "Майский заём частично погасили. Зерно приняли в общий запас."
			if seed_repaid == _seed_due(state):
				summary = "Майский заём погасили целиком. Зерно приняли в общий запас."
			var amount := RESOURCE_PRICE.caption({"grain": seed_repaid})
			outcome = "Гаврила ждёт у весов, пока Марек впишет принятое в расписку. В общий запас идёт %s с его воза. По просьбе деревни о выдаче решения сегодня не было." % amount
			scene = "Гаврила суёт расписку за пазуху и поправляет упряжь. «В мае вёз мешки от вас, теперь привёз обратно. На мельнице эту бумагу попросят показать раньше, чем лошадь расседлаю»."
			(state.factions["rural"] as FactionState).react(state.calendar.cycle, 1, "Возврат майского займа приняли при старосте и выдали расписку.")
	var villages_issued := winter_issued + open_issued
	if villages_issued > 0:
		state.public_health = mini(100, state.public_health + villages_issued)
		(state.factions["rural"] as FactionState).react(state.calendar.cycle, 2, "Деревня получила зерно к первым холодам по подтверждённой выдаче.")
	if open_issued > 0 or seed_repaid > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - open_issued + seed_repaid
	var shelter: Dictionary = state.facts.get("october1249_shelter", {})
	var pending := _housing_pending(shelter)
	var hearing: Dictionary = state.facts[HEARING.FACT]
	var hearing_open: bool = hearing.get("hearing_open", false)
	var seed_due := _seed_due(state) - seed_repaid
	var notes := _closing_notes(state, shelter, pending, hearing_open, seed_due)
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"winter_issued": winter_issued,
		"stock_issued": open_issued,
		"winter_reserved_remaining": sealed - winter_issued,
		"villages_issued": villages_issued,
		"seed_repaid": seed_repaid,
		"remaining_seed_due": seed_due,
		"seed_deadline_missed": seed_due > 0,
		"winter_housing_pending": pending,
		"temporary_households": int(shelter.get("temporary_households", 0)),
		"hearing_open": hearing_open,
		"summary": summary,
		"closing_scene": scene + notes
	}
	return outcome

static func remaining_reserve(state: WorldState) -> int:
	var closing: Dictionary = state.facts.get(FACT, {})
	if not closing.is_empty():
		return maxi(0, int(closing.get("winter_reserved_remaining", 0)))
	var reserve: Dictionary = state.facts.get("october1249_reserve", {})
	return maxi(0, int(reserve.get("winter_reserved", 0)))

static func closing_scene(state: WorldState) -> String:
	return str(state.facts.get(FACT, {}).get("closing_scene", ""))

static func _context(sealed: int, grain: int, hearing: Dictionary, shelter: Dictionary) -> String:
	var text := "Пока Марек держит хлебную книгу открытой, в Ардене начинается первый снег. Староста ждёт у амбара с возом: просит хоть немного зерна для деревни до следующего помола."
	text += "\n\nВ общем запасе зерна %d мер. Под зимней печатью отдельно %d." % [grain, sealed]
	if hearing.get("hearing_open", false):
		text += " Судьям ещё предстоит сверить спорный список. Сегодняшняя выдача пойдёт новой строкой."
	else:
		text += " После разбора выданное в книге снова отделено от просьб."
	if _housing_pending(shelter) > 0:
		text += " Вопрос о зимнем жилье ждёт отдельного решения."
	return text

static func _housing_pending(shelter: Dictionary) -> int:
	return maxi(0, int(shelter.get("households_in_need", 0)) - int(shelter.get("winter_housed", 0)))

static func _seed_due(state: WorldState) -> int:
	var seed: Dictionary = state.facts.get(SEED.FACT, {})
	return maxi(0, int(seed.get("remaining_seed_due", 0))) if seed.get("deadline") == SEED.NEXT_PAYMENT else 0

static func _collectible_seed_return(state: WorldState, due: int) -> int:
	var harvest: Dictionary = state.facts.get("september1249_harvest", {})
	if not harvest.get("finished", false):
		return 0
	var seed: Dictionary = state.facts[SEED.FACT]
	var already_repaid := int(seed.get("seed_repaid", 0))
	return clampi(SEED._available_return(harvest, due + already_repaid) - already_repaid, 0, due)

static func _closing_notes(state: WorldState, shelter: Dictionary, pending: int, hearing_open: bool, seed_due: int) -> String:
	var notes := PackedStringArray()
	if pending == 1:
		notes.append("В списке Лады одна семья ещё без зимнего места.")
	elif pending > 1:
		notes.append("В списке Лады %d семьи ещё без зимнего места." % pending)
	elif int(shelter.get("winter_housed", 0)) > 0:
		notes.append("К вечеру последняя семья из списка Лады уже в тепле.")
	if hearing_open:
		notes.append("У судей остались оба списка раздачи. Свидетелям предстоит прийти на разбор.")
	if seed_due > 0:
		notes.append("Майскую расписку к назначенному сроку не закрыли. К возврату осталось мер — %d." % seed_due)
	var accounts: Dictionary = state.facts.get("september1249_accounts", {})
	if int(accounts.get("claims_remaining", 0)) > 0 or int(accounts.get("old_toll_remaining", 0)) > 0 \
			or int(accounts.get("old_hold_remaining", 0)) > 0 or accounts.get("weights_dispute_open", false):
		notes.append("Марек не убирает сентябрьские бумаги с торга: спор по ним ещё открыт.")
	return "" if notes.is_empty() else "\n\n" + " ".join(notes)

static func _option(title: String, cost: Dictionary = {}, grain: int = 0) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"grain": grain})
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
