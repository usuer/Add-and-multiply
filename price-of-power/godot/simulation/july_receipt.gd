extends RefCounted

const TRIAL := preload("res://simulation/july_trial.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "july_disputed_toll"
const FACT := "july_receipt"
const TITLE := "Кто велел брать пошлину"

static func terms(state: WorldState) -> Dictionary:
	var trial: Dictionary = state.facts.get(TRIAL.FACT, {})
	if state.facts.has(FACT) or not trial.get("finished", false):
		return {}
	var held := int(trial.get("cargo_held", 0))
	var options := {
		"ask_warrant": _option("Запросить у Марки письменный приказ о пошлине"),
		"reject_levy": _option("Опротестовать сбор и прекратить новые рейсы через заставу")
	}
	if held > 0:
		var cost := {"gold": held * TRIAL.TOLL_PER_LOT}
		var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": state.state_treasury})
		options["pay_under_protest"] = _option("Выкупить задержанную муку под расписку, сохранив возражение", cost, shortage)
	if _has_toll_note(state):
		options["take_attested_copy"] = _option("Передать Илве заверенную копию требования для переговоров")
	return {"title": TITLE, "context": _context(state, held), "options": options}

static func visit_text(state: WorldState) -> String:
	var trial: Dictionary = state.facts.get(TRIAL.FACT, {})
	var text := "Дарен прижимает лист к столу рукоятью ножа. «Оттиск такой же, как в караульной книге. Вот подпись старшего на заставе. Этого хватит подтвердить, что с возов требовали плату. Кто велел её брать, ещё надо спросить»."
	if int(trial.get("cargo_held", 0)) > 0:
		return text + " Возчик рядом подтверждает, что под рогожами осталась мука. Дарен зовёт писца снять копию при нём."
	return text + " Дозорный подтверждает, что требование передали на мосту. На бумаге нет отметки об оплате."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var trial: Dictionary = state.facts[TRIAL.FACT]
	var cost: Dictionary = option["cost"]
	var held := int(trial.get("cargo_held", 0))
	var released := 0
	var proof := false
	var relation_change := 0
	var summary := ""
	var outcome := ""
	match choice_id:
		"ask_warrant":
			relation_change = 1
			summary = "Арден запросил приказ о сборе. Вопрос передан послам."
			outcome = "Илва отправила гонца с вопросом: кто установил пошлину, с какого дня она действует и кому идёт плата. Возчикам не велели платить до ответа."
		"reject_levy":
			relation_change = -2
			summary = "Арден отклонил требование и запретил новые рейсы через заставу."
			outcome = "На ближайшие рейсы Марек выписал накладные только через верхний спуск. Гонец вручил северному сборщику возражение. Тот передал возчикам, что сам решение менять не станет."
		"pay_under_protest":
			proof = true
			released = held
			summary = "За задержанные партии уплатили по составленной при возчиках расписке. Муку отпустили."
			outcome = "Сборщик пересчитал монеты при возчиках и выписал расписку. После полудня они отогнали возы от караульного навеса. Муку приняли по июльским накладным. В книге Марек отдельно указал, что платёж касается только этих партий."
			state.public_order = mini(100, state.public_order + 1)
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 1, "Купцы получили задержанную муку. Двор оплатил сбор за эти партии и записал возражение.")
		"take_attested_copy":
			proof = true
			summary = "Илва получила заверенную копию требования от заставы. Полномочие сборщика ещё проверяют."
			outcome = "Дарен подписал копию при писце и свидетеле. Илва отправила её Отмару с просьбой подтвердить, чьим приказом поставили сборщика. Подлинник остался у караульного писца."
	held -= released
	if held > 0:
		outcome += " Мука остаётся под караульным навесом. За неё пока ничего не платили."
	var standing := int(state.diplomacy.relations.get("north_march", 0))
	state.diplomacy.relations["north_march"] = clampi(standing + relation_change, -100, 100)
	var toll_paid := int(cost.get("gold", 0))
	state.state_treasury -= toll_paid
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"proof": proof,
		"toll_due": held * TRIAL.TOLL_PER_LOT,
		"held_remaining": held,
		"released": released,
		"toll_paid": toll_paid,
		"summary": summary
	}
	return outcome

static func _context(state: WorldState, held: int) -> String:
	var text := "У северного моста сборщик требует по две монеты за гружёный воз с мукой. Возчики принесли его требование в Арден. Подписанного приказа Отмара в бумагах нет."
	if held > 0:
		text += " Под караульным навесом удерживают партии муки: %d. Их можно забрать, уплатив за этот груз. Дальнейшие рейсы всё равно придётся оговорить." % held
	else:
		text += " На заставе сейчас нет задержанной арденской муки. Надо решить, как ответить на требование к будущим рейсам."
	text += "\n\nИлва может запросить приказ. Местные возчики предлагают вовсе оставить этот путь, пока сборщик не отзовёт требование."
	if _has_toll_note(state):
		text += " Дарен проверил печать караула. Писец может приложить заверенную копию к запросу послов."
	return text

static func _has_toll_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("july_chapter", {})
	return not str(chapter.get("toll_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, shortage: String = "") -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	return {
		"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}
