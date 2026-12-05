extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "gate_shelter"
const FACT := "october_gate_shelter"
const TITLE := "Где семьям жить в октябре"
const OPTIONS := {
	"rent_loft": {
		"title": "Снять дом у лекарни и починить ставни",
		"cost": {"gold": 3, "wood": 2}
	},
	"parish_hosts": {
		"title": "Расселить семьи у приходских хозяев и дать хлеб на всех",
		"cost": {"grain": 2}
	},
	"outer_yard": {
		"title": "Оставить ночлег за воротами и пускать к лекарю с рассвета",
		"cost": {}
	}
}

static func pending(state: WorldState) -> bool:
	var facts := state.facts
	return state.calendar.is_demo_complete() and facts.get("autumn_gate_detail") == "families_admitted" \
		and facts.get("autumn_permit_resolution") in ["city_stay", "day_access"] and not facts.has(FACT)

static func terms(state: WorldState) -> Dictionary:
	if not pending(state):
		return {}
	var context := "В сентябре семьям с северной дороги разрешили ночевать у городских поручителей. Срок вышел. Два хозяина уже сдали комнаты на октябрь."
	if state.facts.get("autumn_permit_resolution") == "day_access":
		context = "В сентябре семьи с северной дороги ночевали в сторожевом дворе и заходили в город днём. Караульный больше не принимает старые пропуска."
	context += "\n\nУ ворот ждёт та же мать, которая водила сына на перевязки. «Ему ещё неделю к лекарю. Если снова спать за воротами, пустите нас до очереди с рынка? В прошлый раз дошли только к обеду»."
	context += "\n\nЛада нашла пустой дом рядом с лекарней. Хозяин сдаст его на октябрь, если двор починит ставни. Приходские хозяева готовы принять людей, если дать им хлеб и дневные пропуска для гостей. Можно оставить всех в сторожевом дворе и проверять пропуска к лекарю раньше общей очереди."
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var options := {}
	for choice_id: String in OPTIONS:
		var definition: Dictionary = OPTIONS[choice_id]
		var title: String = definition["title"]
		var cost := RESOURCE_PRICE.caption(definition["cost"])
		if not cost.is_empty():
			title += " · " + cost
		var reason := RESOURCE_PRICE.shortfall(definition["cost"], available)
		options[choice_id] = {"title": title, "enabled": reason.is_empty(), "reason": reason}
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = OPTIONS[choice_id]["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	for resource: String in cost:
		if resource != "gold":
			state.resources[resource] = int(state.resources[resource]) - int(cost[resource])
	var rural := state.factions["rural"] as FactionState
	var cycle := state.calendar.cycle
	var lodging := ""
	var access := "day_pass"
	var outcome := ""
	match choice_id:
		"rent_loft":
			lodging = "town_house"
			access = "city"
			state.public_health = mini(100, state.public_health + 2)
			rural.react(cycle, 3, "Семьи получили городской адрес рядом с лекарней на весь октябрь.")
			outcome = "Плотник закрепил ставни. Писарь вписал новый городской адрес в октябрьские пропуска. Мать с сыном отнесли узел в пустую комнату. «Смотри, от окна видна дверь лекарни. Завтра можешь встать попозже»."
		"parish_hosts":
			lodging = "parish_homes"
			rural.react(cycle, 2, "Приходские дворы приняли семьи. Для них выделили хлеб и дневной доступ к лекарю.")
			outcome = "Лада отвезла список и две меры зерна приходским хозяевам. Семьи разобрали по дворам до темноты. Писарь выдал дневные пропуска и отметил у караула, кому утром идти к лекарю. Мать спросила, какая из новых соседок ходит в город, чтобы не искать дорогу одной."
		"outer_yard":
			lodging = "guard_yard"
			(state.factions["military"] as FactionState).react(cycle, -1, "Ранние проходы к лекарю поручили караулу до начала обычного досмотра.")
			rural.react(cycle, -1, "Люди идут к лекарю с рассвета, а ночевать им по-прежнему приходится за воротами.")
			outcome = "Караульные открыли боковую дверь на рассвете и провели к лекарю тех, у кого была запись. Вечером семьи вернулись в сторожевой двор. Мать уложила сына под своим плащом. «Хоть завтра ждать у ворот не будем»."
	state.facts[FACT] = {"choice": choice_id, "lodging": lodging, "access": access}
	return outcome
