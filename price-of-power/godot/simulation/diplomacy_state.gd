class_name DiplomacyState
extends Resource

const SPY_COST := 5
const SABOTAGE_COST := 9
const MAX_INTELLIGENCE := 3
const EXPORT_QUANTITY := 5
const EXPORT_MIN_RELATION := -25
const NEIGHBORS: Dictionary = {
	"velgrad": {"name": "Велеградское княжество", "leader": "Князь Мстислав Зубр", "character": "Старая военная знать; уважает силу и исполненные договоры.", "goal": "Получить безопасный путь к южным рынкам", "fear": "Оказаться окружённым союзом соседей", "strength": 68, "goods": {"grain": 10, "wood": 8}},
	"sarna": {"name": "Сарнская торговая республика", "leader": "Первая консул Агата Вельс", "character": "Совет купеческих домов; ищет прибыль и избегает открытой войны.", "goal": "Закрепить привилегии своих купцов в Ардене", "fear": "Потерять караванные пути из-за войны", "strength": 42, "goods": {"tools": 5, "worked_iron": 6}},
	"north_march": {"name": "Северная марка", "leader": "Маркграф Отмар Ренн", "character": "Пограничные бароны спорят между собой, но быстро объединяются перед угрозой.", "goal": "Расширить влияние на спорные северные земли", "fear": "Что слабость баронов станет известна чужой разведке", "strength": 57, "goods": {"weapons": 4, "wood": 10}}
}
const EXPORT_DEMAND := {
	"velgrad": {"good_id": "worked_iron", "gold": 5},
	"sarna": {"good_id": "grain", "gold": 3},
	"north_march": {"good_id": "tools", "gold": 4}
}
# Month and year offset, latest first. Earlier chapter records stay in the campaign.
const STORY_TRADE_MONTHS := {
	"january1250_chapter": Vector2i(1, 2),
	"december1249_chapter": Vector2i(12, 1), "november1249_chapter": Vector2i(11, 1),
	"october1249_chapter": Vector2i(10, 1), "september1249_chapter": Vector2i(9, 1),
	"august_chapter": Vector2i(8, 1), "july_chapter": Vector2i(7, 1), "june_chapter": Vector2i(6, 1),
	"may_chapter": Vector2i(5, 1), "april_chapter": Vector2i(4, 1), "march_chapter": Vector2i(3, 1),
	"february_chapter": Vector2i(2, 1), "january_chapter": Vector2i(1, 1),
	"december_chapter": Vector2i(12, 0), "november_chapter": Vector2i(11, 0), "october_chapter": Vector2i(10, 0)
}

@export var relations: Dictionary = {"velgrad": 4, "sarna": 16, "north_march": -12}
@export var intelligence: Dictionary = {"velgrad": 0, "sarna": 1, "north_march": 0}
@export var coerced_discount: Dictionary = {}
@export var action_history: Array[Dictionary] = []

func relation_label(neighbor_id: String) -> String:
	var value := int(relations.get(neighbor_id, 0))
	if value >= 25: return "дружественные"
	if value >= 5: return "деловые"
	if value > -15: return "настороженные"
	return "враждебные"

func known_strength(neighbor_id: String) -> String:
	var level := int(intelligence.get(neighbor_id, 0))
	if level <= 0: return "силы неизвестны"
	var strength := int(NEIGHBORS[neighbor_id]["strength"])
	if level == 1: return "примерно %d–%d" % [maxi(0, strength - 12), strength + 12]
	return "оценка разведки: %d" % strength

func pack_price(neighbor_id: String, good_id: String) -> int:
	if not NEIGHBORS.has(neighbor_id) or not (NEIGHBORS[neighbor_id]["goods"] as Dictionary).has(good_id): return -1
	var base := int(NEIGHBORS[neighbor_id]["goods"][good_id])
	var relation_adjustment := -int(relations.get(neighbor_id, 0)) / 10
	var pressure_discount := int(coerced_discount.get(neighbor_id, 0))
	return maxi(2, base + relation_adjustment - pressure_discount)

func buy_pack(state: WorldState, neighbor_id: String, good_id: String) -> bool:
	var price := pack_price(neighbor_id, good_id)
	if not state.can_govern() or price < 0 or state.state_treasury < price: return false
	state.state_treasury -= price
	state.resources[good_id] = int(state.resources.get(good_id, 0)) + 10
	relations[neighbor_id] = clampi(int(relations[neighbor_id]) + 1, -100, 100)
	_log(state, neighbor_id, "trade_%s" % good_id)
	state.add_fatigue(1)
	return true

func export_offer(state: WorldState, neighbor_id: String) -> Dictionary:
	var demand: Dictionary = EXPORT_DEMAND.get(neighbor_id, {})
	if demand.is_empty():
		return {}
	var good_id: String = demand["good_id"]
	var relation := int(relations.get(neighbor_id, 0))
	var adjustment := clampi(floori(float(relation) / 20.0), -2, 2)
	var stock := int(state.resources.get(good_id, 0))
	var receipt := _export_receipt(neighbor_id, _trade_month(state))
	var reason := ""
	if not state.can_govern():
		reason = "Князь пока не может скрепить сделку."
	elif not receipt.is_empty():
		reason = "В этом месяце покупатель уже получил партию."
	elif relation < EXPORT_MIN_RELATION:
		reason = "Сосед приостановил закупки из-за отношений с Арденом."
	elif stock < EXPORT_QUANTITY:
		reason = "В запасе %d из %d необходимых единиц." % [stock, EXPORT_QUANTITY]
	var offer := {"good_id": good_id, "quantity": EXPORT_QUANTITY, "gold": int(demand["gold"]) + adjustment, "reason": reason}
	if not receipt.is_empty():
		offer["sold_for"] = int(receipt["gold"])
	return offer

func sell_pack(state: WorldState, neighbor_id: String) -> Dictionary:
	var offer := export_offer(state, neighbor_id)
	if offer.is_empty() or not str(offer["reason"]).is_empty():
		return {}
	var good_id: String = offer["good_id"]
	state.resources[good_id] = int(state.resources[good_id]) - int(offer["quantity"])
	state.state_treasury += int(offer["gold"])
	_log(state, neighbor_id, "export", {
		"trade_month": _trade_month(state), "good_id": good_id,
		"quantity": offer["quantity"], "gold": offer["gold"]
	})
	state.add_fatigue(1)
	return offer

func _export_receipt(neighbor_id: String, trade_month: String) -> Dictionary:
	for record: Dictionary in action_history:
		if record.get("kind") == "export" and record.get("neighbor") == neighbor_id \
				and record.get("trade_month") == trade_month:
			return record
	return {}

func _trade_month(state: WorldState) -> String:
	var year := state.calendar.year
	for chapter: String in STORY_TRADE_MONTHS:
		if state.facts.has(chapter):
			var date: Vector2i = STORY_TRADE_MONTHS[chapter]
			return "%04d-%02d" % [year + date.y, date.x]
	# The original calendar advances from March to the September epilogue.
	return "%04d-%02d" % [year, state.calendar.month_index + 3]

func can_spy(state: WorldState, neighbor_id: String) -> bool:
	if not state.can_govern() or not NEIGHBORS.has(neighbor_id) or state.state_treasury < SPY_COST:
		return false
	if int(intelligence.get(neighbor_id, 0)) >= MAX_INTELLIGENCE:
		return false
	return not str(state.council.appointments.get("intelligence", "")).is_empty() or not state.justice.informants.is_empty()

func spy(state: WorldState, neighbor_id: String) -> bool:
	if not can_spy(state, neighbor_id): return false
	state.state_treasury -= SPY_COST
	intelligence[neighbor_id] = int(intelligence.get(neighbor_id, 0)) + 1
	_log(state, neighbor_id, "spy")
	state.add_fatigue(2)
	return true

func threaten(state: WorldState, neighbor_id: String) -> bool:
	if not state.can_govern() or not NEIGHBORS.has(neighbor_id): return false
	var our_power := int(state.resources.get("weapons", 0)) * 2 + state.public_order / 2
	var their_power := int(NEIGHBORS[neighbor_id]["strength"])
	relations[neighbor_id] = clampi(int(relations[neighbor_id]) - 10, -100, 100)
	if our_power >= their_power:
		coerced_discount[neighbor_id] = 3
		_log(state, neighbor_id, "threat_succeeded")
	else:
		coerced_discount.erase(neighbor_id)
		_log(state, neighbor_id, "threat_failed")
	state.add_fatigue(3)
	return true

func can_sabotage(state: WorldState, neighbor_id: String) -> bool:
	return state.can_govern() and NEIGHBORS.has(neighbor_id) \
		and int(intelligence.get(neighbor_id, 0)) >= 2 and state.state_treasury >= SABOTAGE_COST

func sabotage(state: WorldState, neighbor_id: String) -> bool:
	if not can_sabotage(state, neighbor_id): return false
	state.state_treasury -= SABOTAGE_COST
	intelligence[neighbor_id] = maxi(0, int(intelligence[neighbor_id]) - 1)
	relations[neighbor_id] = clampi(int(relations[neighbor_id]) - 15, -100, 100)
	state.facts["sabotage_%s" % neighbor_id] = true
	_log(state, neighbor_id, "sabotage")
	state.add_fatigue(3)
	return true

func last_action(neighbor_id: String) -> String:
	for index in range(action_history.size() - 1, -1, -1):
		if action_history[index]["neighbor"] == neighbor_id: return str(action_history[index]["kind"])
	return ""

func record_agreement(state: WorldState, neighbor_id: String, kind: String, relation_delta: int) -> void:
	if not NEIGHBORS.has(neighbor_id):
		return
	relations[neighbor_id] = clampi(int(relations.get(neighbor_id, 0)) + relation_delta, -100, 100)
	_log(state, neighbor_id, kind)

func _log(state: WorldState, neighbor_id: String, kind: String, details: Dictionary = {}) -> void:
	action_history.append({"cycle": state.calendar.cycle, "neighbor": neighbor_id, "kind": kind}.merged(details))
	state.consequence_log.append({
		"cycle": state.calendar.cycle, "kind": "diplomacy", "neighbor": neighbor_id, "action": kind
	}.merged(details))

func to_data() -> Dictionary:
	return {"relations": relations.duplicate(true), "intelligence": intelligence.duplicate(true), "coerced_discount": coerced_discount.duplicate(true), "action_history": action_history.duplicate(true)}

func load_data(data: Dictionary) -> void:
	relations = (data.get("relations", relations) as Dictionary).duplicate(true)
	intelligence = (data.get("intelligence", intelligence) as Dictionary).duplicate(true)
	coerced_discount = (data.get("coerced_discount", {}) as Dictionary).duplicate(true)
	action_history.assign(data.get("action_history", []))
