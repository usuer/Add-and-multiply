extends RefCounted

const HOUSEHOLDS := preload("res://simulation/december_households.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "shelter_after_drying"
const FACT := "december_shelter_after_drying"
const TITLE := "Семьям нужен новый ночлег"
const HOUSEHOLDS_TOTAL := 2
const OPTIONS := {
	"rent_dyers_house": {
		"title": "Снять дом красильщика до весны для обеих семей",
		"cost": {"gold": 3}, "lodging": "dyers_house", "housed_for_winter": 2
	},
	"repair_old_guardroom": {
		"title": "Починить ставни и отдать семьям старую караулку",
		"cost": {"wood": 2}, "lodging": "old_guardroom", "housed_for_winter": 2
	},
	"keep_clinic_room": {
		"title": "Поселить мать с сыном при лекарне, вторую семью оставить у хозяев до Нового года",
		"cost": {}, "lodging": "clinic_and_hosts", "housed_for_winter": 1
	}
}

static func pending(state: WorldState) -> bool:
	var december: Dictionary = state.facts.get("december_chapter", {})
	return december.get("guarantors_missed", false) and not state.facts.has(FACT) \
		and HOUSEHOLDS.pending(state)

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
	return {
		"title": TITLE,
		"context": "До утра две северные семьи спали у печи в сушильне. Сегодня мастерская приняла мокрое полотно с верхней пристани. Его сушат всю ночь, постели пришлось убрать. Смотрительница пришла к писарю. «Вчера здесь ночевать ещё можно было. Сегодня дети под ногами у смены. Пусть до вечера знают, куда идти».\n\nКрасильщик сдаёт дом с двумя тёплыми комнатами. Можно починить ставни в старой караулке и поселить обе семьи там. Страже тогда придётся вынести бочки и ящики под навес. При лекарне до весны есть место для матери с сыном, а вторая семья может пожить у прежних хозяев только до Нового года.",
		"options": options
	}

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
	var cycle := state.calendar.cycle
	var outcome := ""
	match choice_id:
		"rent_dyers_house":
			state.public_health = mini(100, state.public_health + 2)
			rural.react(cycle, 2, "Обе семьи переехали в тёплый дом до весны.")
			outcome = "Красильщик принял три монеты, отдал ключи и подписал найм до весны. Вечером мать, выйдя из лекарни, нашла сына у соседей за стеной. Он сам пригласил их посмотреть, где будет спать."
		"repair_old_guardroom":
			state.public_health = mini(100, state.public_health + 1)
			rural.react(cycle, 2, "До весны за обеими семьями закрепили комнаты в старой караулке.")
			(state.factions["military"] as FactionState).react(cycle, -1,
				"Караул уступил помещение под жильё, припасы пришлось перенести под навес.")
			outcome = "Плотник заделал щели и навесил ставни. Стража выкатила бочки, а писарь записал обе семьи по этому адресу до весны. Мать вернулась за постелью в сушильню сама. «Сына оставила дома. Он мне даже махнуть в окно смог»."
		"keep_clinic_room":
			state.public_health = mini(100, state.public_health + 1)
			rural.react(cycle, 1, "Мать с сыном получили жильё, второй семье дали ночлег лишь до Нового года.")
			outcome = "Смотрительница лекарни отдала матери ключ от комнаты до весны. Прежние хозяева второй семьи согласились принять её до Нового года. «Потом племянники приезжают, — сказала хозяйка писарю. — Вы запишите срок, чтобы мне снова не выставлять людей за дверь»."
	var housed: int = definition["housed_for_winter"]
	state.facts[FACT] = {
		"choice": choice_id, "lodging": definition["lodging"], "paid": cost.duplicate(),
		"housed_for_winter": housed, "households_total": HOUSEHOLDS_TOTAL,
		"temporary_until": "new_year" if housed < HOUSEHOLDS_TOTAL else ""
	}
	return outcome
