extends RefCounted

const TITLE := "Когда истекли пропуска"
const CLERK_COST := 1

static func terms(state: WorldState) -> Dictionary:
	var facts := state.facts
	if facts.get("autumn_gate_detail") != "families_admitted" or facts.has("autumn_permit_resolution"):
		return {}
	var resident := {
		"title": "Подтвердить городской ночлег до конца сентября · 1 монета писарю",
		"enabled": state.state_treasury >= CLERK_COST
	}
	if not resident["enabled"]:
		resident["reason"] = "В казне нет монеты на дополнительный обход писаря."
	return {
		"title": TITLE,
		"context": "Караул принёс писарю книгу ворот. За неделю в ней отметили, кто ночевал у поручителей и кто ходил к лекарю. Срок этих пропусков вышел. У караульной ждёт мать с сыном. «Ему перевязку менять. Нам опять ждать здесь или уже пустят?»\n\nПоручители готовы оставить семьи у себя до конца сентября. За монету писарь обойдёт дворы и запишет, кто подтвердил ночлег. Можно выдать дневные пропуска до конца месяца. Тогда семьи будут ночевать в сторожевом дворе за воротами и каждый день проходить через караул.",
		"options": {
			"city_stay": resident,
			"day_access": {"title": "Сохранить дневной вход и устроить ночлег за воротами", "enabled": true}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not bool(option.get("enabled", false)):
		return ""
	var rural := state.factions["rural"] as FactionState
	if choice_id == "city_stay":
		state.state_treasury -= CLERK_COST
		state.facts["autumn_permit_resolution"] = "city_stay"
		rural.react(state.calendar.cycle, 2, "Семьям сохранили ночлег в городе у поручителей до конца месяца.")
		return "Писарь обошёл дворы и взял подписи хозяев. Старые листы сдали. В новых пропусках караул записал, кто и где может жить до конца сентября. Мать сложила лист вдвое. «Скажу сыну, что до лекаря завтра пойдём той же дорогой»."

	state.facts["autumn_permit_resolution"] = "day_access"
	rural.react(state.calendar.cycle, 1, "Семьям сохранили дневной доступ к работе и лекарю, но ночлег теперь за воротами.")
	return "Караульный забрал недельные листы. До конца сентября семьи могут входить в город с открытия ворот до вечернего звона. Писарь записал, кто ночует в сторожевом дворе. Мать попросила лекаря принимать их пораньше. «От ваших дверей до двора ещё идти. Сыну тяжело, но утром опять придём»."
