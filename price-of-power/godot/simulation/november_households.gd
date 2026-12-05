extends RefCounted

const OCTOBER := preload("res://simulation/october_chapter.gd")
const OCTOBER_SHELTER := preload("res://simulation/october_shelter.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "north_households"
const FACT := "november_household_order"
const TITLE := "Куда семьям уйти с мороза"

static func pending(state: WorldState) -> bool:
	var facts := state.facts
	if not state.calendar.is_demo_complete() or facts.has(FACT) or OCTOBER.week(state) != OCTOBER.FINAL_WEEK or not OCTOBER.is_complete(state):
		return false
	if facts.get("autumn_gate_detail") != "families_admitted" or facts.get("autumn_permit_resolution") not in ["city_stay", "day_access"]:
		return false
	var october: Dictionary = facts.get(OCTOBER.FACT, {})
	return _lodging(state) in ["town_house", "parish_homes", "guard_yard"] or bool(october.get("shelter_missed", false))

static func terms(state: WorldState) -> Dictionary:
	if not pending(state):
		return {}
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var rent := "Снять тёплый дом до весны"
	if _lodging(state) == "town_house":
		rent = "Продлить на зиму наём дома у лекарни"
	return {
		"title": TITLE,
		"context": _context(state),
		"options": {
			"lease_house": _option(rent, _rent_cost(state), available),
			"parish_hosts": _option("Отправить зерно хозяевам и выдать гостям зимние дневные пропуска", {"grain": 2}, available),
			"guild_rooms": _option("Открыть две комнаты в цеховом дворе для приезжих и горожан", {}, available)
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not bool(option.get("enabled", false)):
		return ""
	var cost: Dictionary = option["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	for resource: String in cost:
		if resource != "gold":
			state.resources[resource] = int(state.resources.get(resource, 0)) - int(cost[resource])

	var lodging := ""
	var access := "city"
	var outcome := ""
	var rural := state.factions["rural"] as FactionState
	var cycle := state.calendar.cycle
	match choice_id:
		"lease_house":
			lodging = "rented_house"
			state.public_health = mini(100, state.public_health + 2)
			rural.react(cycle, 3, "Семьи получили тёплый городской дом и пропуска на зиму.")
			outcome = "Хозяин пересчитал плату и подписал найм до весны. Писарь внёс жильцов в книгу ворот. Мать поставила у печи свой котелок. «Первый раз могу оставить его здесь на ночь»."
		"parish_hosts":
			lodging = "parish_homes"
			access = "day_pass"
			state.public_health = mini(100, state.public_health + 1)
			rural.react(cycle, 2, "Хозяева прихода получили зерно и приняли семьи на зиму.")
			outcome = "Хозяева расписались за зерно и отвели семьи к своим печам. При новых пропусках караул будет пускать гостей в город с рассвета. Мать попросила записать ещё и день, когда у лекарни ей надо показать сына."
		"guild_rooms":
			lodging = "guild_rooms"
			rural.react(cycle, 1, "Цеховые комнаты открыли и приезжим, и горожанам из общей очереди.")
			(state.factions["guilds"] as FactionState).react(cycle, -2, "Старшины освободили под жильё комнаты, которые рассчитывали сдавать под склад.")
			outcome = "Старшина вынес товар из двух комнат. Писарь записал к общей печи и северян, и горожан из домов без печей. Мальчику дали лавку у тёплой стены. Старшина подал матери ключ. «Одна печь на всех. Договоритесь, кто утром её затопит»."
	state.facts[FACT] = {"choice": choice_id, "lodging": lodging, "access": access, "paid": cost.duplicate(), "duration": "winter"}
	return outcome

static func _context(state: WorldState) -> String:
	var text := ""
	match _lodging(state):
		"town_house":
			text = "Наём дома у лекарни закончился. Хозяин согласен оставить семьи на зиму. Ставни уже починили в октябре, осталось заплатить за дрова и заделать щель у двери."
		"parish_homes":
			text = "Хозяева из приходов приютили семьи на октябрь. Они могут оставить гостей на зиму, если двор даст зерно к общему столу. Старые дневные пропуска уже истекли."
		"guard_yard":
			text = "Семьи ночуют в сторожевом дворе. Вода в корыте теперь замерзает за ночь, а у караульных только одна печь. Старые дневные пропуска уже истекли."
		_:
			text = "После окончания сентябрьских пропусков нового ночлега семьям так и не назначили. У ворот мать мальчика спрашивает, куда ей нести узел теперь, когда ночами мороз."
	text += "\n\n«До лекаря я дойду, — говорит мать. — Скажите, куда возвращаться вечером. Мальчик мёрзнет, пока я ищу, где нам лечь»."
	text += "\n\n"
	if _lodging(state) != "town_house":
		text += "У лекарни сдаётся дом с печью. Хозяин просит плату и дерево на холодную дверь. "
	text += "В приходах примут за зерно. Хлебный цех освободит две комнаты, если их разделят между приезжими и горожанами без тёплого жилья."
	return text

static func _lodging(state: WorldState) -> String:
	var october_shelter: Dictionary = state.facts.get(OCTOBER_SHELTER.FACT, {})
	return str(october_shelter.get("lodging", ""))

static func _rent_cost(state: WorldState) -> Dictionary:
	return {"gold": 2, "wood": 1} if _lodging(state) == "town_house" else {"gold": 4, "wood": 2}

static func _option(title: String, cost: Dictionary, available: Dictionary) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
