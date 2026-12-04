extends RefCounted

const MIRON_PLEDGE_CASE := "miron_pledge_repair"

const INTERESTS := {
	"nobility": "Влиятельные дома хотят сохранить земли и привычные договоры с двором. Взамен от них ждут людей и денег, когда князю нужна помощь.",
	"guilds": "Ремесленные цехи хотят, чтобы казна платила за заказы вовремя, а торговые правила были известны заранее. Если плату удержат, хозяева могут остановить работу.",
	"clergy": "Приходы кормят нуждающихся, ухаживают за больными и помогают уладить споры. Они просят защищать семьи, которые не могут защитить себя сами.",
	"military": "Гарнизону нужны люди, припасы и порядок, по которому можно отличить настоящий приказ от подложного. Офицеры спорят, кому в сомнительном случае передавать решение.",
	"rural": "Старосты представляют дворы за городскими стенами. Им нужны проезжие дороги, помощь при нехватке хлеба и возможность сверить, сколько зерна записали за каждой деревней."
}

const CASE_GROUPS := {
	"market_speech": ["rural", "guilds", "military"],
	"fathers_ledger": ["nobility", "guilds", "military"],
	"vardan_offer": ["guilds", "nobility", "rural"],
	"divided_command": ["military", "guilds", "rural"],
	"night_of_second_seal": ["military", "guilds", "rural", "nobility"],
	"new_rule": ["guilds", "nobility", "clergy", "military", "rural"]
}

static func miron_pledge_open(state: WorldState) -> bool:
	for entry: Dictionary in state.conversations.decision_cases("miron", state):
		if entry["id"] == MIRON_PLEDGE_CASE:
			return true
	return false

static func reaction_counts(state: WorldState) -> Dictionary:
	var counts := {}
	for group_id: String in state.factions:
		var group := state.factions[group_id] as FactionState
		counts[group_id] = group.known_reasons.size()
	return counts

static func reactions_since(state: WorldState, before: Dictionary) -> Array[Dictionary]:
	var reactions: Array[Dictionary] = []
	for group_id: String in INTERESTS:
		var group := state.factions.get(group_id) as FactionState
		if group == null:
			continue
		var past_count := maxi(0, int(before.get(group_id, 0)))
		for index in range(past_count, group.known_reasons.size()):
			var reason := str(group.known_reasons[index].get("reason", ""))
			var reaction := {"faction_id": group_id, "title": group.display_name, "reason": reason}
			if not reason.is_empty() and reaction not in reactions:
				reactions.append(reaction)
	return reactions
