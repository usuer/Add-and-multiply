extends RefCounted

const TITLE := "Кому выдать опечатанное зерно"
const FACT := "autumn_grain_verdict"
const RECOVERED_SHARES := 6
const EQUAL_SHARE := 3
const MILLING_COST := 4

static func terms(state: WorldState) -> Dictionary:
	var facts := state.facts
	if not state.calendar.is_demo_complete() or facts.get("grain_restitution_result") != "registered":
		return {}
	if facts.get("grain_debt_verdict", "") not in ["", "unheard"] or facts.has(FACT):
		return {}
	var context := "Судебный писец принёс опись склада."
	if facts.get("grain_debt_verdict") == "unheard":
		context = "Писец снова положил перед вами летнее дело. Распоряжения о выдаче тогда не было."
	context += " Под судебной печатью всё ещё шесть мер из зимнего обоза. Мельнику должны четыре монеты за помол. Прежний писарь устно обещал ему зерно на случай, если двор не заплатит."
	context += "\n\nГаврила опознал мешки. «Их везли к нам. Что писарь обещал мельнику, я не знаю». Мельник согласен закрыть счёт за три меры, если остальное получат старосты."
	var villages: Dictionary = {
		"title": "Отдать все шесть мер деревням · 4 монеты за помол",
		"enabled": state.state_treasury >= MILLING_COST
	}
	if not villages["enabled"]:
		villages["reason"] = "В казне меньше четырёх монет."
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"split": {"title": "Разделить поровну · по три меры каждой стороне", "enabled": true},
			"villages": villages,
			"creditor": {"title": "Выдать все шесть мер мельнику в счёт помола", "enabled": true}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not bool(option.get("enabled", false)):
		return ""
	var rural := state.factions["rural"] as FactionState
	var guilds := state.factions["guilds"] as FactionState
	var village_shares := 0
	var coins_paid := 0
	var outcome := ""
	match choice_id:
		"split":
			village_shares = EQUAL_SHARE
			rural.react(state.calendar.cycle, 2, "Старосты получили три меры из опечатанных мешков.")
			guilds.react(state.calendar.cycle, 1, "Мельник принял три меры и закрыл счёт за помол.")
			outcome = "Мельник расписался, что за помол ему больше ничего не должны. Писец подал вторую расписку Гавриле. «Пишите три меры. А про шесть, что нам обещали зимой, старую строку оставьте». Он забрал свои мешки и позвал возчика."
		"villages":
			village_shares = RECOVERED_SHARES
			coins_paid = MILLING_COST
			rural.react(state.calendar.cycle, 4, "Старосты получили всё найденное зимнее зерно.")
			guilds.react(state.calendar.cycle, 2, "Казна полностью оплатила зимний помол.")
			outcome = "При Ладе отмерили все шесть мер для дворов Гаврилы. Мельник пересчитал четыре монеты, сдал расписку о долге и остался помочь грузить мешки. «До моста успеете, если сейчас выедете»."
		"creditor":
			rural.react(state.calendar.cycle, -4, "Старосты остались без зимних мешков после осеннего решения.")
			guilds.react(state.calendar.cycle, 3, "Двор погасил долг за помол на условиях мельника.")
			outcome = "Мельник принял шесть мер и вернул расписку. Гаврила постоял у опустевшего склада, потом попросил Ладу записать дворы, где кончается мука. На следующей неделе он придёт просить три меры из княжеского амбара."
	state.state_treasury -= coins_paid
	state.facts[FACT] = {
		"choice": choice_id,
		"village_shares": village_shares,
		"miller_shares": RECOVERED_SHARES - village_shares,
		"coins_paid": coins_paid
	}
	return outcome
