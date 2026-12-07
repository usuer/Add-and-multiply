extends RefCounted

const PUBLIC_COURT := preload("res://simulation/autumn_public_court.gd")
const AMNESTY := preload("res://simulation/autumn_amnesty.gd")
const CLOSED_COURT := preload("res://simulation/autumn_closed_court.gd")
const RELIEF := preload("res://simulation/autumn_relief.gd")
const MILLER_BILL := preload("res://simulation/autumn_miller_bill.gd")
const MILLER_WORK := preload("res://simulation/autumn_miller_work.gd")
const SEALED_GRAIN := preload("res://simulation/autumn_sealed_grain.gd")
const NORTH_GATE := preload("res://simulation/autumn_north_gate.gd")
const PAYMENT_HEARING := preload("res://simulation/autumn_payment_hearing.gd")
const CLERK_REVIEW := preload("res://simulation/autumn_clerk_review.gd")
const FAMILY_PERMITS := preload("res://simulation/autumn_family_permits.gd")
const MARKET_RECEIPTS := preload("res://simulation/autumn_market_receipts.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const TITLE := "Осенние решения"
const FIRST_CASES := ["court", "sealed_grain", "relief", "miller_bill", "miller_work", "north_gate"]
const FOLLOWUPS := {"payment_hearing": "court", "clerk_review": "court", "family_permits": "north_gate", "market_receipts": "miller_bill"}

static func week(state: WorldState) -> int:
	return maxi(1, int(state.facts.get("autumn_week", 1)))

static func date_caption(week_number: int) -> String:
	return "%d-я неделя сентября" % week_number

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for case_id: String in FIRST_CASES + FOLLOWUPS.keys():
		var entry := case_for(state, case_id)
		if not entry.is_empty():
			result.append(entry)
	return result

static func pending_count(state: WorldState) -> int:
	var count := 0
	for entry: Dictionary in entries(state):
		if not entry.has("record"):
			count += 1
	return count

static func has_pending_business(state: WorldState) -> bool:
	return pending_count(state) > 0 or can_advance_week(state)

static func coda(state: WorldState) -> String:
	var facts := state.facts
	if not state.campaign_outcome.generated or has_pending_business(state):
		return ""
	match str(facts.get("autumn_payment_resolution", "")):
		"registered_watch":
			return "Перед уходом Марек приносит копию из открытого реестра. Старый расход объяснён, новый договор подписан на неделю. Лодочник уже отвёл лодки к княжескому причалу. На этот раз старшины знают, за что и на какой срок их наняли."
		"closed_no_contract":
			return "Лодочник забирает последнюю копию показания. На причале его уже ждут с обычным грузом. Марек закрывает книгу расходов. Если караулу понадобятся лодки снова, теперь о найме придётся договариваться заново."
	match str(facts.get("autumn_clerk_resolution", "")):
		"released_on_summons":
			return "Сестра Клима ждёт его у караульной. На этот раз оба уходят домой. У неё в руке расписка с вызовом к судьям. Она перечитывает дату, чтобы утром не искать человека, который назовёт её вслух."
		"held_for_hearing":
			return "Караульный подаёт сестре Клима скамью у дверей суда. Час встречи теперь записан у неё на бумаге. Самого Клима ещё не вывели. Она остаётся ждать."
	var delivery: Dictionary = facts.get("autumn_relief_detail", {})
	if int(delivery.get("amount", 0)) > 0:
		return "Гаврила прислал из деревень лист с подписями. Лада сверяет его с выдачей: вся партия дошла. Марек закрывает ведомость доставки и отдельно смотрит, остался ли по ней долг у казны."
	if delivery.get("status") == "reserve_held":
		return "У Лады осталась копия списка Гаврилы. Она снимает со стены схему выезда телег. На листе всего две записи: деревни просили три меры, из княжеского амбара не выдали ни одной."
	var verdict: Dictionary = facts.get(SEALED_GRAIN.FACT, {})
	if int(verdict.get("village_shares", 0)) > 0:
		return "Лада снимает со складской двери копию описи. Возле каждой доли стоят подписи получателей. Гаврила забрал свою копию в деревни. Писец подшивает её рядом с зимней накладной, по которой всё начиналось."
	match str(facts.get("autumn_permit_resolution", "")):
		"city_stay":
			return "Перед вечерним звоном у ворот спрашивают, выпустят ли мать с ребёнком после приёма лекаря. Караульный находит их в списке жильцов. «Вам обратно к хозяевам во двор». Мать убирает пропуск и берёт сына за руку."
		"day_access":
			return "Лекарь оставил на завтра первое место мальчику с северной дороги. Семья уходит на ночлег за город, а караул уже знает, чей пропуск искать утром."
	match str(facts.get("autumn_court_detail", "")):
		"guard_returned":
			return "Из речного склада принесли первую грамоту, которую проверили два караульных. На обороте обе подписи. Марек кладёт её рядом со старой ночной бумагой. Теперь в книге видно, кто принял следующий приказ и кто его проверил."
		"guard_on_leave":
			return "Караульный забрал жалованье и ушёл домой без складских ключей. Писец велит посыльному стучать сначала к его соседу по посту. Марек отмечает в деле, кто ещё должен прийти, и закрывает книгу."
		"conditional_release":
			return "Лодочник возвращается к причалу и развешивает мокрый плащ. Женщина с пристани проходит мимо него с описью возвращённого. Её ящика пока нет. Зато теперь она знает имя писца, который записал её просьбу."
		"awaiting_receipts":
			return "В суде гасят свечи. Слой воска на мешках уже остыл, а бумагу о пропавшем ящике писец оставил сверху. У приходского двора родственники лодочников наконец узнали, где те будут ночевать."
		"shift_register":
			return "В книге у склада появилась первая запись о смене с двумя подписями. Караульный отдаёт ключи и возвращается домой. Старая ночная грамота дожидается посыльного у Марека."
		"internal_checks":
			return "Караульный возвращается к родным до темноты. Его сменщик уже стоит у склада. Кто принёс ночную грамоту, пока узнаёт один Дарен. Он уносит бумагу с собой."
	return "Марек ставит дату под последней записью главы. Подписанные ответы уходят с гонцами. Просьбы, по которым ещё ждут вестей, Лада оставляет на столе."

static func can_advance_week(state: WorldState) -> bool:
	var current := week(state)
	for case_id: String in FOLLOWUPS.keys() + ["relief"]:
		if _case_at_week(state, case_id, current).is_empty() and not _case_at_week(state, case_id, current + 1).is_empty():
			return true
	return false

static func advance_week(state: WorldState) -> bool:
	if not can_advance_week(state):
		return false
	state.finish_story_week()
	state.facts["autumn_week"] = week(state) + 1
	return true

static func case_for(state: WorldState, case_id: String) -> Dictionary:
	return _case_at_week(state, case_id, week(state))

static func _case_at_week(state: WorldState, case_id: String, week_number: int) -> Dictionary:
	if not state.calendar.is_demo_complete() or not state.campaign_outcome.generated:
		return {}
	if case_id not in FIRST_CASES and not FOLLOWUPS.has(case_id):
		return {}
	var records: Dictionary = state.facts.get("autumn_council", {})
	if records.has(case_id):
		var record: Dictionary = records[case_id]
		return {"id": case_id, "title": record["title"], "record": record}
	var prior_case := str(FOLLOWUPS.get(case_id, ""))
	var grain_verdict: Dictionary = state.facts.get(SEALED_GRAIN.FACT, {})
	if case_id == "relief" and grain_verdict.get("choice") == "creditor":
		prior_case = "sealed_grain"
	if not prior_case.is_empty():
		var previous: Dictionary = records.get(prior_case, {})
		if previous.is_empty() or week_number <= int(previous.get("week", 1)):
			return {}
	var handler := _handler(state, case_id)
	var terms: Dictionary = handler.terms(state)
	if not terms.is_empty():
		terms["id"] = case_id
	return terms

static func choose(state: WorldState, case_id: String, choice_id: String) -> String:
	var entry := case_for(state, case_id)
	var option: Dictionary = entry.get("options", {}).get(choice_id, {})
	if option.is_empty() or not option.get("enabled", true):
		return ""
	var balances := _balances(state)
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var outcome: String = _handler(state, case_id).choose(state, choice_id)
	if outcome.is_empty():
		return ""
	var records: Dictionary = state.facts.get("autumn_council", {})
	records[case_id] = {
		"title": entry["title"], "choice": choice_id, "choice_title": option["title"], "outcome": outcome,
		"cycle": state.calendar.cycle, "week": week(state), "sequence": records.size(), "changes": _changes(balances, _balances(state)),
		"reactions": POLITICAL_BRIEF.reactions_since(state, reactions_before)
	}
	state.facts["autumn_council"] = records
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "autumn_council", "week": week(state), "case": case_id, "choice": choice_id})
	return outcome

static func _handler(state: WorldState, case_id: String) -> GDScript:
	match case_id:
		"relief": return RELIEF
		"miller_bill": return MILLER_BILL
		"miller_work": return MILLER_WORK
		"sealed_grain": return SEALED_GRAIN
		"north_gate": return NORTH_GATE
		"payment_hearing": return PAYMENT_HEARING
		"clerk_review": return CLERK_REVIEW
		"family_permits": return FAMILY_PERMITS
		"market_receipts": return MARKET_RECEIPTS
	match str(state.facts.get("new_rule", "")):
		"public_law": return PUBLIC_COURT
		"conditional_amnesty": return AMNESTY
	return CLOSED_COURT

static func _balances(state: WorldState) -> Dictionary:
	return {"Казна": state.state_treasury, "Зерно": int(state.resources.get("grain", 0)), "Порядок": state.public_order}

static func _changes(before: Dictionary, after: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for label: String in before:
		if before[label] != after[label]:
			result.append({"label": label, "before": before[label], "after": after[label]})
	return result
