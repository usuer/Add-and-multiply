extends RefCounted

const NOVEMBER := preload("res://simulation/november_chapter.gd")
const NOVEMBER_LODGING := preload("res://simulation/november_lodging_register.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "winter_guarantors"
const FACT := "december_household_order"
const TITLE := "Семьи и смена у сушильни"
const OPTIONS := {
	"pay_keeper": {
		"title": "Оплатить неделю дежурств и отдать семьям комнаты при сушильне",
		"cost": {"gold": 3},
		"lodging": "drying_house", "access": "city", "work": "municipal_keeper"
	},
	"fuel_for_hosts": {
		"title": "Дать дрова хозяевам и закрепить за семьями их нынешний ночлег",
		"cost": {"wood": 2},
		"lodging": "town_hosts", "access": "city", "work": "none"
	},
	"sponsor_shifts": {
		"title": "Принять поручительство мастерской и предложить взрослым оплачиваемые смены",
		"cost": {},
		"lodging": "workshop_rooms", "access": "guarantor_pass", "work": "guild_shifts"
	}
}

static func pending(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get(NOVEMBER.FACT, {})
	return NOVEMBER.week(state) == NOVEMBER.FINAL_WEEK and NOVEMBER.is_complete(state) \
		and chapter.get("lodging_missed", false) and not state.facts.has(FACT) \
		and NOVEMBER_LODGING.pending(state)

static func terms(state: WorldState) -> Dictionary:
	if not pending(state):
		return {}
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var options := {}
	for choice_id: String in OPTIONS:
		var definition: Dictionary = OPTIONS[choice_id]
		var cost: Dictionary = definition["cost"]
		var price := RESOURCE_PRICE.caption(cost)
		var shortage := RESOURCE_PRICE.shortfall(cost, available)
		var title: String = definition["title"]
		options[choice_id] = {
			"title": title if price.is_empty() else "%s · %s" % [title, price],
			"enabled": shortage.is_empty(), "reason": shortage
		}
	return {"title": TITLE, "context": _context(state), "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var definition: Dictionary = OPTIONS[choice_id]
	var cost: Dictionary = definition["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources["wood"]) - int(cost["wood"])
	var rural := state.factions["rural"] as FactionState
	var guilds := state.factions["guilds"] as FactionState
	var cycle := state.calendar.cycle
	var outcome := ""
	match choice_id:
		"pay_keeper":
			state.public_health = mini(100, state.public_health + 2)
			rural.react(cycle, 2, "Семьи получили зимний адрес, а дежурным при сушильне заплатили за первую неделю.")
			outcome = "Марек выдал три монеты за первую неделю. Писарь вписал семьи в книгу жильцов до весны. Мать взяла утреннюю смену. «Вечером отведу сына к лекарю. А ключ оставлю соседке. Она уже знает, от какой двери»."
		"fuel_for_hosts":
			state.public_health = mini(100, state.public_health + 1)
			rural.react(cycle, 2, "Городские хозяева приняли дрова и оставили семьи у себя до весны.")
			outcome = "Дрова отвезли к двум печам. Хозяева подписали, что гости могут остаться до весны, и назвали адреса писарю у ворот. Мать забрала узел из сушильни. «Теперь хоть смогу оставить его у печи, когда к лекарю пойдём»."
		"sponsor_shifts":
			rural.react(cycle, 1, "Мастерская поручилась за семьи, выделила им комнаты и записала взрослых на оплачиваемую работу.")
			guilds.react(cycle, 2, "Мастерская получила людей на дневные смены сушильни и приняла ответственность за их зимний ночлег.")
			outcome = "Мастерская подписалась за жильцов до весны. Двоим взрослым предложили дневные смены с платой за каждую. Мать согласилась на первую. «Мальчик будет у соседки, я рядом. Завтра сама приду, только час скажите»."
	state.facts[FACT] = {
		"choice": choice_id, "lodging": definition["lodging"], "access": definition["access"],
		"work": definition["work"], "paid": cost.duplicate(), "duration": "winter"
	}
	return outcome

static func _context(state: WorldState) -> String:
	var sponsor := "Ярина" if COURT_AUTHORITY.is_present(state, "zlata") else "Смотрительница сушильни"
	var opening := "Две семьи с северной дороги всё ещё ночуют где придётся. На этой неделе их по очереди пускали к двум городским печам. Хозяева согласны оставить гостей до весны, если двор привезёт две связки дров."
	var offer := "%s показывает список смен. «У нас во дворе сушат мокрое полотно. Рядом две комнаты. Нужно утром смотреть за печью. Заплатите из казны за первую неделю, и я передам комнаты городу до весны. Или мастерская сама наймёт сменщиков, даст им комнаты и поручится у ворот»." % sponsor
	var reply := "Мать мальчика трогает выстиранную рукавицу на верёвке. «Смену возьму. Только скажите заранее, по какому адресу нас опять будут искать из лекарни»."
	return "%s\n\n%s\n\n%s" % [opening, offer, reply]
