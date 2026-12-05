extends RefCounted

const NOVEMBER_HOUSEHOLDS := preload("res://simulation/november_households.gd")
const OCTOBER_SHELTER := preload("res://simulation/october_shelter.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "lodging_register"
const FACT := "november_lodging_register"
const TITLE := "Новые поручители у ворот"
const OPTIONS := {
	"rent_cooperage": {
		"title": "Снять мастерскую бондаря и починить заслонку",
		"cost": {"gold": 3, "wood": 1},
		"lodging": "cooperage", "access": "city"
	},
	"adapt_bathhouse": {
		"title": "Починить лестницу и открыть жилые комнаты над баней",
		"cost": {"wood": 2},
		"lodging": "bath_attic", "access": "city"
	},
	"guarantor_rooms": {
		"title": "Поселить семьи у городских поручителей",
		"cost": {},
		"lodging": "guarantor_rooms", "access": "guarantor_pass"
	}
}

static func pending(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("november_chapter", {})
	return chapter.get("households_missed", false) and not state.facts.has(FACT) \
		and NOVEMBER_HOUSEHOLDS.pending(state)

static func terms(state: WorldState) -> Dictionary:
	if not pending(state):
		return {}
	var available := state.resources.duplicate()
	available["gold"] = state.state_treasury
	var options := {}
	for choice_id: String in OPTIONS:
		var definition: Dictionary = OPTIONS[choice_id]
		var cost: Dictionary = definition["cost"]
		var title: String = definition["title"]
		var price := RESOURCE_PRICE.caption(cost)
		if not price.is_empty():
			title += " · " + price
		var shortage := RESOURCE_PRICE.shortfall(cost, available)
		options[choice_id] = {"title": title, "enabled": shortage.is_empty(), "reason": shortage}
	return {"title": TITLE, "context": _context(state), "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var choice: Dictionary = OPTIONS[choice_id]
	var cost: Dictionary = choice["cost"]
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources["wood"]) - int(cost["wood"])
	var rural := state.factions["rural"] as FactionState
	var guilds := state.factions["guilds"] as FactionState
	var cycle := state.calendar.cycle
	var text := ""
	match choice_id:
		"rent_cooperage":
			state.public_health = mini(100, state.public_health + 2)
			rural.react(cycle, 2, "Семьи получили тёплое жильё у речных ворот до весны.")
			text = "Бондарь принял плату и вынес последнюю бочку. Плотник поправил заслонку. Писарь внёс семьи в книгу по новому адресу до весны. Мать привела сына и поставила его сапоги у печи. «Здесь хоть к утру высохнут»."
		"adapt_bathhouse":
			state.public_health = mini(100, state.public_health + 1)
			rural.react(cycle, 1, "Семьи переехали в комнаты над городской баней до весны.")
			guilds.react(cycle, 1, "Лестницу при бане починили. Банщик сохранил часы работы.")
			text = "Плотник заменил гнилые ступени. Банщик показал семьям две комнаты над печью и передал второй ключ. Через общий проход договорились ходить после закрытия бани. Мать записала у ворот новый адрес до весны."
		"guarantor_rooms":
			rural.react(cycle, 1, "Городские хозяева приняли семьи на зиму и поручились за их пропуска.")
			guilds.react(cycle, -1, "Хозяева хлебного ряда взяли на себя расходы на отопление и поручились перед стражей за жильцов.")
			text = "Хозяева разобрали список по своим дворам и подписались за жильцов до весны. Караул пропустил семьи по новым листам. Мать запомнила имя хозяйки. «К печи пустит. Только дрова с утра носить вместе»."
	state.facts[FACT] = {
		"choice": choice_id, "lodging": choice["lodging"], "access": choice["access"],
		"paid": cost.duplicate(), "duration": "winter"
	}
	return text

static func _context(state: WorldState) -> String:
	var october: Dictionary = state.facts.get(OCTOBER_SHELTER.FACT, {})
	var text := "У лекарни больше нет свободного дома. Пока в канцелярии ждали решения, хозяин отдал его своим родным."
	match str(october.get("lodging", "")):
		"parish_homes":
			text += " Приходские хозяева до сих пор держали гостей у себя. На зиму им самим нужны места у печей."
		"guard_yard":
			text += " В сторожевом дворе семьи пока пускают на ночь. Караул просит освободить лавки к приходу смены."
	text += "\n\nМать встречает вас у ворот. «У лекаря велели прийти через день. Скажите, куда потом идти. Со старым пропуском меня уже развернули»."
	text += "\n\nБондарь освободит мастерскую с печью до весны. Над баней есть две тёплые комнаты, если починить лестницу. Хозяева с хлебного ряда могут принять людей к себе и поручиться за новые пропуска. Дрова им придётся делить с гостями."
	return text
