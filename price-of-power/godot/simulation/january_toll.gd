extends RefCounted

const HEARING := preload("res://simulation/december_hearing.gd")
const HANDOVER := preload("res://simulation/december_gate_review.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "old_gate_fee"
const FACT := "january_gate_fee_review"
const TITLE := "Жалоба на плату у ворот"

static func pending(state: WorldState) -> bool:
	var hearing: Dictionary = state.facts.get(HEARING.FACT, {})
	var handover: Dictionary = state.facts.get(HANDOVER.FACT, {})
	return not state.facts.has(FACT) and hearing.get("rule") in ["fee_suspended", "optional_escort"] \
		and int(hearing.get("claim_amount", 0)) == 1 and int(hearing.get("refund", 0)) == 0 \
		and hearing.get("claim_open", false) and handover.get("claim_open", false)

static func terms(state: WorldState) -> Dictionary:
	if not pending(state):
		return {}
	var hearing: Dictionary = state.facts[HEARING.FACT]
	var amount := int(hearing["claim_amount"])
	var options := {
		"treasury_refund": _option("Вернуть женщине монету из казны", amount, state.state_treasury),
		"check_watch_book": _option("Сверить книгу караула и продолжить разбирательство")
	}
	var context := "Заречная жительница пришла за своей монетой. «Я отдала её у ворот в декабре, когда ждала лекарку. Сказали, что на фонарь нужно. Сейчас за проход денег не берут. А ту монету кто мне вернёт? На неё я могла бы купить муки»."
	context += "\n\n" + _prior_account(state)
	context += " Писарь предлагает сверить книгу караула или вернуть монету из казны. Наказывать кого-либо пока не за что."
	if hearing["rule"] == "optional_escort":
		options["carriers_refund"] = _option("Принять возмещение от возчиков и вывесить цену на услуги проводников")
		context += " Возчики готовы сложиться сами. «Нас теперь спрашивают, кто тогда брал деньги. Не знаем. Но монету вернём, если у спуска повесим свою цену и будет ясно, что за ворота мы ничего не берём»."
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var hearing: Dictionary = state.facts[HEARING.FACT]
	var handover: Dictionary = state.facts[HANDOVER.FACT]
	var amount := int(hearing["claim_amount"])
	var gold_spent := int(option["gold"])
	var prior_evidence := str(handover.get("claim_evidence", hearing.get("evidence", "verbal_claim")))
	var evidence := prior_evidence
	var evidence_note := _prior_account(state)
	var next_step := ""
	var refund := 0
	var refund_source := ""
	var outcome := ""
	match choice_id:
		"treasury_refund":
			refund = amount
			refund_source = "treasury"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Казна возместила плату за проход, о которой заречная жительница сообщила ещё в декабре.")
			outcome = "Писарь отсчитал женщине монету и записал, что требование о возврате закрыто. Имя того, кто взял плату, в запись не внесли. Женщина спрятала монету в рукав. «Я ещё успею к мучному ряду?»"
		"check_watch_book":
			evidence = "watch_stock_no_entry"
			var finding := "В книге отмечено, что маслом для фонаря смену снабдил караул. Записи о плате от жителей нет."
			evidence_note += " " + finding
			next_step = "Писарь попросил сменщиков назвать людей, которые стояли у фонаря. Монету ещё не вернули."
			_react(state, "military", 1, "Писарь сверил книгу караула и попросил сменщиков разыскать свидетелей.")
			outcome = finding + " Писарь подвинул к себе лист. «Теперь известно, откуда взялось масло. Кто попросил деньги, книга нам не говорит». " + next_step
		"carriers_refund":
			refund = amount
			refund_source = "carriers"
			_react(state, "rural", 1, "Возчики вернули женщине монету за прежнюю плату у ворот.")
			_react(state, "guilds", 1, "Проводники смогут назначать цену за помощь со спуском, вывесив её заранее.")
			outcome = "Старшина возчиков положил монету на стол. Женщина забрала её, и писарь закрыл требование о возврате. У спуска теперь висит цена за помощь проводника, а у самих ворот по-прежнему проходят бесплатно. Кто тогда взял монету, так и осталось неизвестно."
	state.state_treasury -= gold_spent
	state.facts[FACT] = {
		"choice": choice_id,
		"claim_open": refund < amount,
		"claim_amount": amount,
		"refund": refund,
		"refund_source": refund_source,
		"gold_spent": gold_spent,
		"evidence": evidence,
		"prior_evidence": prior_evidence,
		"evidence_note": evidence_note,
		"finding": "recipient_unidentified",
		"next_step": next_step
	}
	return outcome

static func _prior_account(state: WorldState) -> String:
	var hearing: Dictionary = state.facts[HEARING.FACT]
	var handover: Dictionary = state.facts[HANDOVER.FACT]
	var account := "Писарь записал её рассказ."
	if hearing.get("evidence") == "payer_slip":
		account = "В деле есть её записка с суммой и словами «за фонарь». Получатель записку не подписал."
	if handover.get("claim_evidence") == "neighbor_heard_lantern":
		account += " Соседка слышала, как попросили деньги за фонарь. Кому их отдали, она не разглядела."
	return account

static func _option(title: String, gold: int = 0, treasury: int = 0) -> Dictionary:
	var cost := {"gold": gold}
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {
		"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "gold": gold
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
