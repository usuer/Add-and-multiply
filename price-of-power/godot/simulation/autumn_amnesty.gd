extends RefCounted

const NIGHT_ORDERS := preload("res://simulation/night_orders.gd")
const TITLE := "Два прошения с пристани"
const RETURNED_GRAIN := 2
const OPTIONS := {
	"release": {"title": "Принять княжеское зерно и отпустить лодочников под расписку о явке", "enabled": true},
	"verify": {"title": "Записать мешки в судебную опись и сначала проверить оба груза", "enabled": true}
}

static func terms(state: WorldState) -> Dictionary:
	if state.facts.get("new_rule") != "conditional_amnesty":
		return {}
	var context := "Двое лодочников подали прошения о помиловании в срок. Они привезли две меры зерна. Кладовщик узнал бирку княжеского амбара. Женщина с пристани говорит, что в той же лодке был её ящик. Лодочники отвечают, что выгрузили его по дороге, и называют человека, который им платил."
	if NIGHT_ORDERS.confirmed(state):
		context += "\n\nПисарь сверил их рассказ с проверенной ночной грамотой. День и склад совпали. Имени нанимателя в грамоте нет."
	else:
		context += "\n\nПисарь нашёл в книге отметку о вывозе. Какой приказ показали караулу, пока подтвердить не удалось."
	var review: Dictionary = state.facts.get("night_order_review", {})
	if review.get("choice") == "sealed" or state.facts.get("bridge_testimony") == "sealed":
		context += " Имена из закрытых показаний писарь лодочникам не зачитал."
	context += "\n\nСудья спрашивает, принять ли найденное зерно и отпустить лодочников под расписку или дождаться сверки обоих грузов. Окончательное решение о помиловании вынесут после проверки."
	return {"title": TITLE, "context": context, "options": OPTIONS.duplicate(true)}

static func choose(state: WorldState, choice_id: String) -> String:
	var choices: Dictionary = terms(state).get("options", {})
	if not choices.has(choice_id):
		return ""
	match choice_id:
		"release":
			state.resources["grain"] = int(state.resources.get("grain", 0)) + RETURNED_GRAIN
			state.public_order = mini(100, state.public_order + 1)
			state.facts["autumn_court_detail"] = "conditional_release"
			(state.factions["clergy"] as FactionState).react(state.calendar.cycle, 2, "Лодочников отпустили под расписку после возврата княжеского зерна.")
			return "Амбар принял две меры. Лодочники расписались, что вернутся по вызову, и ушли домой. Писарь оставил имя из их показания для проверки. Женщина с пристани забрала копию описи. Её ящика среди возвращённого нет."
		"verify":
			state.facts["autumn_court_detail"] = "awaiting_receipts"
			(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 2, "Судьи внесли в опись и княжеское зерно, и требование о частном грузе.")
			return "Судья опечатал принесённые мешки и записал требование о ящике. Зерно останется под судебной печатью. Лодочники будут ждать в приходском дворе, пока писарь сверяет накладные и ищет человека, которому отдали ящик."
	return ""
