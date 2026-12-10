class_name ArmyState
extends Resource

enum BattleStatus { NONE, DEPLOYMENT, FIGHTING, VICTORY, DEFEAT, RETREATED }

const TURN_LIMIT: int = 6
const BROKEN_MORALE: int = 24
const BROKEN_UNITS_TO_WIN: int = 2
const DEFENCE_ROUNDS_TO_WIN: int = 4
const SURVIVING_DEFENDERS: int = 12
const ENEMY_TARGET_ORDER := ["spears", "raiders", "bows"]

const UNIT_NAMES: Dictionary = {"retinue": "Княжеская дружина", "archers": "Стрелки перевала", "cavalry": "Конные дозорные"}
const STARTING_LANES := {"retinue": 0, "archers": 1, "cavalry": 2}
const LANE_NAMES := ["Левый фланг", "Центр", "Правый фланг"]
const RANK_NAMES := ["Передняя линия", "Задняя линия"]
const REPOSITION_ORDER := "reposition"
const REPOSITION_TITLE := "Сменить позицию"
const MOVE_DIRECTIONS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const INVALID_CELL := Vector2i(-1, -1)
const ORDERS: Dictionary = {
	"retinue": {"shield": "Сомкнуть щиты", "advance": "Наступать строем", "hold": "Удерживать рубеж"},
	"archers": {"volley": "Прицельный залп", "suppress": "Подавляющий огонь", "withdraw": "Укрыться от натиска"},
	"cavalry": {"flank": "Обойти фланг", "charge": "Ударить в лоб", "reserve": "Остаться в резерве"}
}
const ORDER_FORECASTS: Dictionary = {
	"shield": {"kind": "hold", "movement": "Дружина держит строй и прикрывается щитами."},
	"advance": {"kind": "advance", "target_id": "spears", "movement": "Дружина идёт на врага в своём секторе или соседнем, если прямо впереди никого нет."},
	"hold": {"kind": "hold", "target_id": "raiders", "movement": "Дружина остаётся на рубеже и встречает натиск."},
	"volley": {"kind": "fire", "target_id": "spears", "movement": "Стрелки дают залп со своей позиции."},
	"suppress": {"kind": "fire", "target_id": "bows", "movement": "Стрелки ведут огонь со своей позиции."},
	"withdraw": {"kind": "hold", "movement": "Лучники укрываются на своей позиции, чтобы уменьшить потери от наскока."},
	"flank": {"kind": "flank", "target_id": "bows", "movement": "Конница выходит по краю к цели и возвращается. Из центра сначала пробует правый край."},
	"charge": {"kind": "charge", "target_id": "spears", "movement": "Конница разгоняется к намеченной цели и возвращается в строй."},
	"reserve": {"kind": "hold", "movement": "Конница остаётся на своей позиции и восстанавливает боевой дух."}
}

@export var status: BattleStatus = BattleStatus.NONE
@export var turn: int = 0
@export var terrain: String = "лесная дорога у каменной переправы"
@export var friendly: Dictionary = {}
@export var enemy: Dictionary = {}
@export var pending_orders: Dictionary = {}
@export var battle_log: Array[Dictionary] = []
@export var supplies: int = 70
@export var defence_rounds: int = 0
@export var victory_reason: String = ""
var _pending_targets: Dictionary = {}
var _pending_movements: Dictionary = {}

func begin_border_battle(posture: String) -> bool:
	if status not in [BattleStatus.NONE, BattleStatus.VICTORY, BattleStatus.DEFEAT, BattleStatus.RETREATED]: return false
	status = BattleStatus.DEPLOYMENT
	turn = 0
	supplies = 70
	defence_rounds = 0
	victory_reason = ""
	_clear_orders()
	battle_log.clear()
	friendly = {
		"retinue": {"count": 36, "morale": 78, "fatigue": 8, "depth": 2},
		"archers": {"count": 28, "morale": 72, "fatigue": 5, "depth": 1},
		"cavalry": {"count": 18, "morale": 75, "fatigue": 10, "depth": 2}
	}
	enemy = {
		"spears": {"name": "Северные копейщики", "count": 42, "morale": 68},
		"raiders": {"name": "Лёгкие всадники", "count": 24, "morale": 64},
		"bows": {"name": "Лесные стрелки", "count": 22, "morale": 66}
	}
	if posture == "ambush": enemy["raiders"]["count"] = 18
	if posture == "fortified": friendly["retinue"]["morale"] = 84
	return true

func deploy(unit_id: String, depth: int) -> bool:
	if status != BattleStatus.DEPLOYMENT or not friendly.has(unit_id) or depth not in [1, 2, 3]: return false
	friendly[unit_id]["depth"] = depth
	return true

func formation_lane(unit_id: String) -> int:
	return clampi(int(friendly.get(unit_id, {}).get("lane", STARTING_LANES.get(unit_id, 0))), 0, LANE_NAMES.size() - 1)

func formation_cell(unit_id: String) -> Vector2i:
	var rank := clampi(int(friendly.get(unit_id, {}).get("rank", 0)), 0, RANK_NAMES.size() - 1)
	return Vector2i(formation_lane(unit_id), rank)

static func cell_caption(cell: Vector2i) -> String:
	if not _is_battle_cell(cell):
		return ""
	return "%s · %s" % [LANE_NAMES[cell.x], RANK_NAMES[cell.y]]

static func _is_battle_cell(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < LANE_NAMES.size() and cell.y >= 0 and cell.y < RANK_NAMES.size()

func unit_in_lane(lane: int) -> String:
	for unit_id: String in UNIT_NAMES:
		if friendly.has(unit_id) and formation_lane(unit_id) == lane:
			return unit_id
	return ""

func redeploy(unit_id: String, lane: int) -> bool:
	if status != BattleStatus.DEPLOYMENT or not friendly.has(unit_id) or lane < 0 or lane >= LANE_NAMES.size():
		return false
	var current := formation_lane(unit_id)
	if lane == current:
		return false
	var other := unit_in_lane(lane)
	if not other.is_empty():
		friendly[other]["lane"] = current
	friendly[unit_id]["lane"] = lane
	return true

func start_combat() -> bool:
	if status != BattleStatus.DEPLOYMENT: return false
	status = BattleStatus.FIGHTING
	turn = 1
	return true

func withdraw_from_battle() -> bool:
	if status not in [BattleStatus.DEPLOYMENT, BattleStatus.FIGHTING]:
		return false
	status = BattleStatus.RETREATED
	_clear_orders()
	return true

func issue_order(unit_id: String, order_id: String) -> bool:
	if not _can_order(unit_id, order_id): return false
	pending_orders[unit_id] = order_id
	_pending_targets.erase(unit_id)
	_pending_movements.erase(unit_id)
	return true

func movement_options(unit_id: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if status != BattleStatus.FIGHTING or int(friendly.get(unit_id, {}).get("count", 0)) <= 0:
		return result
	var origin := formation_cell(unit_id)
	var blocked: Array[Vector2i] = []
	for neighbor: String in active_unit_ids():
		if neighbor == unit_id:
			continue
		blocked.append(formation_cell(neighbor))
		if pending_orders.get(neighbor) == REPOSITION_ORDER and _pending_movements.has(neighbor):
			blocked.append(_pending_movements[neighbor])
	for direction: Vector2i in MOVE_DIRECTIONS:
		var destination := origin + direction
		if _is_battle_cell(destination) and destination not in blocked:
			result.append(destination)
	return result

func plan_movement(unit_id: String, cell: Vector2i) -> bool:
	if cell not in movement_options(unit_id):
		return false
	pending_orders[unit_id] = REPOSITION_ORDER
	_pending_targets.erase(unit_id)
	_pending_movements[unit_id] = cell
	return true

func can_set_order_target(unit_id: String, enemy_id: String) -> bool:
	var order := str(pending_orders.get(unit_id, ""))
	if not _can_order(unit_id, order) or order_target_id(order).is_empty() or _active_enemy_count(enemy_id) <= 0:
		return false
	var enemy_lane := ENEMY_TARGET_ORDER.find(enemy_id)
	if enemy_lane < 0:
		return false
	match order:
		"advance": return absi(enemy_lane - formation_lane(unit_id)) <= 1
		"flank": return enemy_lane != 1
		"hold": return false
		_: return true

func set_order_target(unit_id: String, enemy_id: String) -> bool:
	if not can_set_order_target(unit_id, enemy_id):
		return false
	_pending_targets[unit_id] = enemy_id
	return true

func _clear_orders() -> void:
	pending_orders.clear()
	_pending_targets.clear()
	_pending_movements.clear()

func active_unit_ids() -> Array[String]:
	var result: Array[String] = []
	for unit_id: String in UNIT_NAMES:
		if int(friendly.get(unit_id, {}).get("count", 0)) > 0:
			result.append(unit_id)
	return result

func waiting_unit_ids() -> Array[String]:
	var result: Array[String] = []
	if status == BattleStatus.FIGHTING:
		for unit_id: String in active_unit_ids():
			if not pending_orders.has(unit_id):
				result.append(unit_id)
	return result

func _can_order(unit_id: String, order_id: String) -> bool:
	return status == BattleStatus.FIGHTING and int(friendly.get(unit_id, {}).get("count", 0)) > 0 and ORDERS.get(unit_id, {}).has(order_id)

func order_forecast(unit_id: String, order_id: String = "") -> Dictionary:
	var order := str(pending_orders.get(unit_id, "")) if order_id.is_empty() else order_id
	if order == REPOSITION_ORDER:
		if status != BattleStatus.FIGHTING or pending_orders.get(unit_id) != order or not _pending_movements.has(unit_id):
			return {}
		var cell: Vector2i = _pending_movements[unit_id]
		return {
			"title": REPOSITION_TITLE, "target_id": "", "target_name": "", "target_present": false,
			"kind": REPOSITION_ORDER, "cell": cell,
			"movement": "Новая позиция — %s. Отряд займёт её к концу хода." % cell_caption(cell)
		}
	if not _can_order(unit_id, order):
		return {}
	var forecast: Dictionary = ORDER_FORECASTS[order]
	var target_id := _active_order_target(unit_id, order)
	var target: Dictionary = enemy.get(target_id, {})
	var result := {
		"title": ORDERS[unit_id][order],
		"target_id": target_id,
		"target_name": str(target.get("name", "")),
		"target_present": int(target.get("count", 0)) > 0,
		"movement": forecast["movement"],
		"kind": forecast["kind"]
	}
	if not _explicit_target(unit_id, order).is_empty():
		result["target_explicit"] = true
	return result

func _explicit_target(unit_id: String, order: String) -> String:
	if pending_orders.get(unit_id) != order:
		return ""
	var chosen := str(_pending_targets.get(unit_id, ""))
	return chosen if can_set_order_target(unit_id, chosen) else ""

static func order_target_id(order_id: String) -> String:
	var forecast: Dictionary = ORDER_FORECASTS.get(order_id, {})
	return str(forecast.get("target_id", ""))

func _active_order_target(unit_id: String, order_id: String) -> String:
	var chosen := _explicit_target(unit_id, order_id)
	if not chosen.is_empty():
		return chosen
	var preferred := order_target_id(order_id)
	if preferred.is_empty():
		return ""
	var lane := formation_lane(unit_id)
	var priorities: Array = []
	match order_id:
		"advance":
			priorities = [ENEMY_TARGET_ORDER[lane]]
			if lane != 1:
				priorities.append(ENEMY_TARGET_ORDER[1])
		"flank":
			priorities = ["spears", "bows"] if lane == 0 else ["bows", "spears"]
		_:
			priorities = [preferred]
	priorities.append_array(ENEMY_TARGET_ORDER)
	for target_id: String in priorities:
		if _active_enemy_count(target_id) > 0:
			return target_id
	return ""

func ready_to_resolve() -> bool:
	return status == BattleStatus.FIGHTING and waiting_unit_ids().is_empty()

func broken_enemy_units() -> int:
	var result := 0
	for unit: Dictionary in enemy.values():
		if int(unit.get("count", 0)) <= 0 or int(unit.get("morale", 0)) <= BROKEN_MORALE:
			result += 1
	return result

func objective_text() -> String:
	return "Сорвите нападение за %d ходов. Враг отступит, если два его отряда потеряют боевой дух. Оборона оценивается в конце боя.\nОтряды врага вне боя %d/%d · ходов в обороне %d/%d" % [
		TURN_LIMIT, broken_enemy_units(), BROKEN_UNITS_TO_WIN, defence_rounds, DEFENCE_ROUNDS_TO_WIN
	]

func defence_orders_text() -> String:
	return "В обороне дружина держит рубеж или смыкает щиты, лучники стреляют, конница ждёт в резерве или прикрывает фланг. К концу боя нужно сохранить провиант и не меньше %d дружинников на передней линии." % SURVIVING_DEFENDERS

func resolve_turn() -> bool:
	if not ready_to_resolve(): return false
	var enemy_losses := {"spears": 0, "raiders": 0, "bows": 0}
	var friendly_losses := {"retinue": 0, "archers": 0, "cavalry": 0}
	var order_targets := {}
	for unit_id: String in pending_orders:
		order_targets[unit_id] = _active_order_target(unit_id, str(pending_orders[unit_id]))
	_apply_friendly_orders(enemy_losses, friendly_losses, order_targets)
	var movements := _apply_planned_movements()
	_apply_enemy_response(friendly_losses)
	for unit_id: String in friendly:
		friendly_losses[unit_id] = mini(int(friendly[unit_id]["count"]), int(friendly_losses[unit_id]))
		friendly[unit_id]["count"] = int(friendly[unit_id]["count"]) - int(friendly_losses[unit_id])
		friendly[unit_id]["fatigue"] = mini(100, int(friendly[unit_id]["fatigue"]) + 7)
	for unit_id: String in enemy:
		var unit: Dictionary = enemy[unit_id]
		var before := int(unit["count"])
		var loss := mini(before, int(enemy_losses[unit_id]))
		enemy_losses[unit_id] = loss
		unit["count"] = before - loss
		if loss > 0:
			var shock := 4 + ceili(float(loss) * 60.0 / before)
			unit["morale"] = maxi(0, int(unit["morale"]) - shock)
	if int(friendly["retinue"]["count"]) > 0 and formation_cell("retinue").y == 0 and _has_defence_orders(pending_orders):
		defence_rounds += 1
	supplies = maxi(0, supplies - 8)
	var record := {
		"turn": turn, "friendly_losses": friendly_losses.duplicate(), "enemy_losses": enemy_losses.duplicate(),
		"orders": pending_orders.duplicate(), "order_targets": order_targets,
		"enemy_broken": broken_enemy_units(), "defence_rounds": defence_rounds
	}
	if not movements.is_empty():
		record["movements"] = movements
	battle_log.append(record)
	_clear_orders()
	if _total(friendly) <= 0 or _average_morale() <= 18:
		status = BattleStatus.DEFEAT
	elif broken_enemy_units() >= BROKEN_UNITS_TO_WIN:
		status = BattleStatus.VICTORY
		victory_reason = "enemy_broke"
	elif turn >= TURN_LIMIT and _holds_position():
		status = BattleStatus.VICTORY
		victory_reason = "position_held"
	elif turn >= TURN_LIMIT or supplies <= 0:
		status = BattleStatus.RETREATED
	else:
		turn += 1
	return true

func _holds_position() -> bool:
	return (supplies > 0
		and defence_rounds >= DEFENCE_ROUNDS_TO_WIN
		and formation_cell("retinue").y == 0
		and int(friendly["retinue"]["count"]) >= SURVIVING_DEFENDERS)

func _apply_friendly_orders(enemy_losses: Dictionary, friendly_losses: Dictionary, order_targets: Dictionary) -> void:
	for unit_id: String in pending_orders:
		var order := str(pending_orders[unit_id])
		var count := int(friendly[unit_id]["count"])
		var target: String = order_targets[unit_id]
		var distance_penalty := formation_cell(unit_id).y
		if target.is_empty() and not order_target_id(order).is_empty():
			continue
		match "%s:%s" % [unit_id, order]:
			"retinue:shield": friendly_losses["retinue"] = maxi(0, int(friendly_losses["retinue"]) - 2)
			"retinue:advance": enemy_losses[target] += maxi(2, count / 9) - distance_penalty
			"retinue:hold": enemy_losses[target] += maxi(1, count / 15 - distance_penalty)
			"archers:volley": enemy_losses[target] += maxi(2, count / 6) - distance_penalty
			"archers:suppress": enemy_losses[target] += maxi(2, count / 8) - distance_penalty
			"archers:withdraw": friendly_losses["archers"] = maxi(0, int(friendly_losses["archers"]) - 3)
			"cavalry:flank": enemy_losses[target] += maxi(3, count / 4) - distance_penalty
			"cavalry:charge":
				enemy_losses[target] += maxi(3, count / 5) - distance_penalty
				friendly_losses["cavalry"] += 3
			"cavalry:reserve": friendly["cavalry"]["morale"] = mini(100, int(friendly["cavalry"]["morale"]) + 3)

func _apply_planned_movements() -> Dictionary:
	var movements := {}
	for unit_id: String in _pending_movements:
		var destination: Vector2i = _pending_movements[unit_id]
		if pending_orders.get(unit_id) != REPOSITION_ORDER or destination not in movement_options(unit_id):
			continue
		var origin := formation_cell(unit_id)
		movements[unit_id] = {"from": _cell_to_data(origin), "to": _cell_to_data(destination)}
	for unit_id: String in movements:
		var cell: Vector2i = _pending_movements[unit_id]
		var unit: Dictionary = friendly[unit_id]
		if cell.x != formation_lane(unit_id):
			unit["lane"] = cell.x
		if cell.y == 0:
			unit.erase("rank")
		else:
			unit["rank"] = cell.y
	return movements

func _apply_enemy_response(friendly_losses: Dictionary) -> void:
	var spear_pressure := _active_enemy_count("spears") / 12
	var rider_pressure := _active_enemy_count("raiders") / 10
	var bow_pressure := _active_enemy_count("bows") / 11
	# A unit in the rear is less exposed to the enemy's counterattack.
	friendly_losses["retinue"] += (spear_pressure + bow_pressure) / (1 + formation_cell("retinue").y)
	friendly_losses["archers"] += rider_pressure / (1 + formation_cell("archers").y)
	if str(pending_orders.get("archers", "")) == "withdraw": friendly_losses["archers"] = maxi(0, int(friendly_losses["archers"]) - 2)
	if str(pending_orders.get("retinue", "")) == "shield": friendly_losses["retinue"] = maxi(0, int(friendly_losses["retinue"]) - 3)
	friendly_losses["cavalry"] += maxi(0, bow_pressure - 1) / (1 + formation_cell("cavalry").y)

func _active_enemy_count(unit_id: String) -> int:
	var unit: Dictionary = enemy.get(unit_id, {})
	return int(unit.get("count", 0)) if int(unit.get("morale", 0)) > BROKEN_MORALE else 0

func _has_defence_orders(orders: Dictionary) -> bool:
	return (
		orders.get("retinue") in ["hold", "shield"]
		and orders.get("archers") in ["volley", "suppress"]
		and orders.get("cavalry") in ["reserve", "flank"]
	)

func _total(units: Dictionary) -> int:
	var result := 0
	for unit: Dictionary in units.values(): result += int(unit.get("count", 0))
	return result

func _average_morale() -> int:
	var total := 0
	var living := 0
	for unit: Dictionary in friendly.values():
		if int(unit["count"]) > 0:
			total += int(unit["morale"])
			living += 1
	return total / maxi(1, living)

func to_data() -> Dictionary:
	var data := {
		"status": int(status), "turn": turn, "terrain": terrain, "friendly": friendly.duplicate(true),
		"enemy": enemy.duplicate(true), "pending_orders": pending_orders.duplicate(true),
		"battle_log": battle_log.duplicate(true), "supplies": supplies, "defence_rounds": defence_rounds,
		"victory_reason": victory_reason
	}
	var targets := {}
	var movements := {}
	for unit_id: String in pending_orders:
		var chosen := _explicit_target(unit_id, str(pending_orders[unit_id]))
		if not chosen.is_empty():
			targets[unit_id] = chosen
		if pending_orders[unit_id] == REPOSITION_ORDER and _pending_movements.has(unit_id):
			movements[unit_id] = _cell_to_data(_pending_movements[unit_id])
	if not targets.is_empty():
		data["pending_targets"] = targets
	if not movements.is_empty():
		data["pending_movements"] = movements
	return data

static func _cell_to_data(cell: Vector2i) -> Array:
	return [cell.x, cell.y]

static func _cell_from_data(value: Variant) -> Vector2i:
	if not value is Array or value.size() != 2:
		return INVALID_CELL
	if not (value[0] is int or value[0] is float) or not (value[1] is int or value[1] is float):
		return INVALID_CELL
	var cell := Vector2i(int(value[0]), int(value[1]))
	return cell if _is_battle_cell(cell) and float(cell.x) == float(value[0]) and float(cell.y) == float(value[1]) else INVALID_CELL

func load_data(data: Dictionary) -> void:
	status = clampi(int(data.get("status", 0)), 0, BattleStatus.size() - 1) as BattleStatus
	turn = maxi(0, int(data.get("turn", 0)))
	terrain = str(data.get("terrain", terrain))
	friendly = (data.get("friendly", {}) as Dictionary).duplicate(true)
	enemy = (data.get("enemy", {}) as Dictionary).duplicate(true)
	_clear_orders()
	pending_orders = (data.get("pending_orders", {}) as Dictionary).duplicate(true)
	_load_order_details(data)
	battle_log.assign(data.get("battle_log", []))
	supplies = maxi(0, int(data.get("supplies", 70)))
	defence_rounds = clampi(int(data.get("defence_rounds", 0)), 0, TURN_LIMIT)
	if not data.has("defence_rounds"):
		for record: Dictionary in battle_log:
			if _has_defence_orders(record.get("orders", {})):
				defence_rounds += 1
		defence_rounds = mini(defence_rounds, TURN_LIMIT)
	victory_reason = str(data.get("victory_reason", ""))

func _load_order_details(data: Dictionary) -> void:
	var targets: Dictionary = data["pending_targets"] if data.get("pending_targets") is Dictionary else {}
	var movements: Dictionary = data["pending_movements"] if data.get("pending_movements") is Dictionary else {}
	for unit_id: String in pending_orders.keys():
		if pending_orders[unit_id] == REPOSITION_ORDER:
			var cell := _cell_from_data(movements.get(unit_id))
			if not plan_movement(unit_id, cell):
				pending_orders.erase(unit_id)
		elif targets.has(unit_id):
			set_order_target(unit_id, str(targets[unit_id]))
