extends RefCounted

const FACT := "july_envoy"
const CASE_ID := "july_envoy_terms"
const TITLE := "Пропуска на августовский торг"
const TRADE_LOADS := 3
const FIXED_FEE := 3

static func terms(state: WorldState) -> Dictionary:
	var receipt: Dictionary = state.facts.get("july_receipt", {})
	if state.facts.has(FACT) or receipt.is_empty():
		return {}
	var reciprocal_loads := _reciprocal_loads(state, receipt)
	var context := "Илва принесла ответ из Северной марки. Отмар хочет знать, на сколько возов готовиться к августовскому торгу. Старое требование на мосту он согласен разбирать отдельно. Сейчас можно договориться о будущих рейсах или вести товары только с арденского берега."
	if int(receipt.get("held_remaining", 0)) > 0:
		context += " Про задержанную муку в его ответе пока ни слова."
	if int(receipt.get("toll_paid", 0)) > 0:
		context += " К своей грамоте Илва приложит расписку об июльском платеже."
	elif receipt.get("proof", false):
		context += " К своей грамоте Илва приложит копию требования с печатью заставы."
	context += "\n\n«Обменяемся пропусками, и пошлины на эти возы не будет, — говорит Илва. — Они пойдут к нам на тех же правах. Мы можем вместо этого заплатить разом за проезд наших возов. Или не связывать августовский торг с северным шлагбаумом вовсе»."
	var options := {}
	if _heard_ilva(state):
		context += " После разговора во дворе послов у вас есть согласие писца Марки сверить первые записи сразу на месте."
		options["propose_clerk_exchange"] = _option("Запросить обмен на три воза с каждой стороны и сверку первой накладной")
	options.merge({
		"propose_reciprocal_register": _option("Предложить обмен пропусками на %d воза с каждой стороны" % reciprocal_loads),
		"ask_fixed_fee": _option("Запросить единую пошлину на три арденских воза"),
		"prepare_domestic_route": _option("Подготовить график для арденских возчиков и лодочников")
	})
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var receipt: Dictionary = state.facts.get("july_receipt", {})
	if receipt.is_empty():
		return ""
	return "Во дворе послов Илва раскладывает две накладные. «Старший писец Марки приехал сам. Говорит, готов пропустить по три воза, если два писца встретят первый у ворот и сверят записи. Иначе его караул вновь будет брать деньги, пока разбирается, кто прислал телегу. Садись, покажу, что будем указывать: груз, вес и чья телега. Кому муку продадут, спрашивать не надо»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var receipt: Dictionary = state.facts["july_receipt"]
	var draft := ""
	var quota := 0
	var review_first_load := false
	var summary := ""
	var outcome := ""
	match choice_id:
		"propose_reciprocal_register":
			draft = "reciprocal"
			quota = _reciprocal_loads(state, receipt)
			summary = "Илва согласовала обмен пропусками на %d воза с каждой стороны." % quota
			outcome = "%s Писцы составят одинаковые списки и оставят по копии у обоих шлагбаумов. Осталось решить, скреплять ли договор печатью." % summary
		"propose_clerk_exchange":
			draft = "reciprocal"
			quota = TRADE_LOADS
			review_first_load = true
			summary = "Писец Марки согласился на три воза с каждого берега и совместную проверку первого груза."
			outcome = "%s «Пусть перепишут первую накладную при возчике, — говорит Илва. — Дальше у каждого караула будет образец. Покупателей в список вносить не станем»." % summary
		"ask_fixed_fee":
			draft = "paid_toll"
			quota = TRADE_LOADS
			summary = "Марка готова пропустить три арденских воза за одну пошлину в три монеты."
			outcome = "%s Посланник оставил предложение до конца июля. Сначала подпись и деньги, затем пропуска. Пока из казны ничего не выдано." % summary
		"prepare_domestic_route":
			draft = "domestic"
			summary = "Двор готовит августовский подвоз в обход северной заставы."
			outcome = "Илва велела гонцу дождаться вашего окончательного ответа. Марек позвал местных перевозчиков на причал: пусть покажут, сколько груза смогут привезти своими силами."
	state.facts[FACT] = {
		"choice": choice_id,
		"draft": draft,
		"quota": quota,
		"review_first_load": review_first_load,
		"summary": summary
	}
	return outcome

static func _reciprocal_loads(state: WorldState, receipt: Dictionary) -> int:
	var trusted := int(state.diplomacy.relations.get("north_march", 0)) >= 15
	if receipt.get("proof", false) and (trusted or state.facts.get("northern_terms") == "joint_ledger"):
		return TRADE_LOADS
	return TRADE_LOADS - 1

static func _heard_ilva(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("july_chapter", {})
	return not str(chapter.get("envoy_note", "")).is_empty()

static func _option(title: String) -> Dictionary:
	return {"title": title, "enabled": true, "reason": "", "cost": {}}
