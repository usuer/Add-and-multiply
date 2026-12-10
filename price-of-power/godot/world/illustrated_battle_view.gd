class_name IllustratedBattleView
extends Control

signal friendly_unit_selected(unit_id: String)
signal deployment_lane_selected(lane: int)
signal enemy_target_selected(target_id: String)
signal combat_cell_selected(cell: Vector2i)
signal turn_playback_finished
signal combat_sound_requested(sound_id: String)

const BATTLEFIELD: Texture2D = preload("res://assets/art/border_battlefield.png")
const FORMATIONS: Texture2D = preload("res://assets/art/battle_formations.png")
const FRIENDLY_CELLS: Dictionary = {"retinue": Vector2i(0, 0), "archers": Vector2i(1, 0), "cavalry": Vector2i(2, 0)}
const ENEMY_CELLS: Dictionary = {"spears": Vector2i(0, 1), "raiders": Vector2i(1, 1), "bows": Vector2i(2, 1)}
const FIGURE_REGIONS: Dictionary = {
	"retinue": Rect2(80, 9, 95, 180),
	"archers": Rect2(594, 11, 100, 174),
	"cavalry": Rect2(1107, 5, 107, 205),
	"spears": Rect2(77, 537, 92, 156),
	"raiders": Rect2(578, 521, 122, 157),
	"bows": Rect2(1104, 533, 110, 159),
}
# At most nine sprites represent a unit. The caption shows its actual headcount.
const MAX_FIGURES: int = 9
const CAPTION_HEIGHT: float = 56.0
const DEPLOYMENT_BAR_HEIGHT: float = 44.0
const DEPLOYMENT_BUTTON_NAMES := ["DeploymentLaneLeft", "DeploymentLaneCenter", "DeploymentLaneRight"]
const FIELD_MARGIN := 8.0
const IMPACT_TIME := 0.43
const TURN_PLAYBACK_LENGTH := 0.84
const FIELD_DIRECTIONS := {
	Vector2i.UP: "Вперёд", Vector2i.DOWN: "Назад", Vector2i.LEFT: "Влево", Vector2i.RIGHT: "Вправо"
}
const SHORT_NAMES := {
	"retinue": "Дружина", "archers": "Лучники", "cavalry": "Конница",
	"spears": "Копейщики", "raiders": "Всадники", "bows": "Стрелки"
}

var _army: ArmyState
var _friendly_buttons: Dictionary = {}
var _friendly_labels: Dictionary = {}
var _enemy_sprites: Dictionary = {}
var _enemy_labels: Dictionary = {}
var _figure_layers: Dictionary = {}
var _deployment_buttons: Array[Button] = []
var _movement_buttons: Dictionary = {}
var _selected_unit: String = "retinue"
var _movement_planning := false
var _playing_turn := false
var _turn_tween: Tween
var _effect_tweens: Array[Tween] = []
var _effects: Array[Control] = []
var _grid_overlay: Control
var _order_overlay: Control
var _forecast_path := PackedVector2Array()
var _forecast_target := Rect2()
var _forecast_anchor := Rect2()
var _forecast_destination := Rect2()
var _forecast_kind: String = ""

func _ready() -> void:
	clip_contents = true
	var background := TextureRect.new()
	background.texture = BATTLEFIELD
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	_grid_overlay = Control.new()
	_grid_overlay.name = "BattleGrid"
	_grid_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_grid_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grid_overlay.draw.connect(_draw_grid)
	add_child(_grid_overlay)
	_order_overlay = Control.new()
	_order_overlay.name = "OrderForecast"
	_order_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_order_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_order_overlay.draw.connect(_draw_order_forecast)
	add_child(_order_overlay)
	for unit_id: String in FRIENDLY_CELLS:
		var button := TextureButton.new()
		button.ignore_texture_size = true
		button.tooltip_text = "Выбрать: %s" % ArmyState.UNIT_NAMES[unit_id]
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select_unit.bind(unit_id))
		button.focus_entered.connect(_update_friendly_style.bind(unit_id))
		button.focus_exited.connect(_update_friendly_style.bind(unit_id))
		add_child(button)
		_friendly_buttons[unit_id] = button
		_make_figures(button, unit_id)
		var label := _make_label()
		button.add_child(label)
		_friendly_labels[unit_id] = label
	for unit_id: String in ENEMY_CELLS:
		var sprite := Button.new()
		sprite.name = "EnemyTarget" + unit_id.capitalize()
		sprite.flat = true
		sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sprite.focus_mode = Control.FOCUS_NONE
		sprite.mouse_default_cursor_shape = Control.CURSOR_CROSS
		sprite.add_theme_stylebox_override("focus", _frame_style(Color(0.14, 0.2, 0.13, 0.12), Color("fee4a9")))
		sprite.pressed.connect(_choose_enemy.bind(unit_id))
		sprite.mouse_entered.connect(_update_enemy_style.bind(unit_id))
		sprite.mouse_exited.connect(_update_enemy_style.bind(unit_id))
		sprite.focus_entered.connect(_update_enemy_style.bind(unit_id))
		sprite.focus_exited.connect(_update_enemy_style.bind(unit_id))
		add_child(sprite)
		_enemy_sprites[unit_id] = sprite
		_make_figures(sprite, unit_id)
		var label := _make_label()
		sprite.add_child(label)
		_enemy_labels[unit_id] = label
	for lane in range(ArmyState.LANE_NAMES.size()):
		var button := Button.new()
		button.name = DEPLOYMENT_BUTTON_NAMES[lane]
		button.visible = false
		button.clip_text = true
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_size_override("font_size", 13)
		button.add_theme_stylebox_override("normal", _frame_style(Color("1d352c"), Color("789985")))
		button.add_theme_stylebox_override("hover", _frame_style(Color("38513b"), Color("f3cb73")))
		button.add_theme_stylebox_override("disabled", _frame_style(Color("313a28"), Color("f3cb73")))
		button.add_theme_color_override("font_disabled_color", Color("f3cb73"))
		button.pressed.connect(func() -> void: deployment_lane_selected.emit(lane))
		add_child(button)
		_deployment_buttons.append(button)
	for rank in range(ArmyState.RANK_NAMES.size()):
		for lane in range(ArmyState.LANE_NAMES.size()):
			_add_movement_button(Vector2i(lane, rank))

func _add_movement_button(cell: Vector2i) -> void:
	var button := Button.new()
	button.name = "BattleCell%d_%d" % [cell.x, cell.y]
	button.hide()
	button.clip_text = true
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_stylebox_override("normal", _frame_style(Color(0.12, 0.23, 0.18, 0.78), Color("e4c478")))
	button.add_theme_stylebox_override("hover", _frame_style(Color("425b3d"), Color("ffe6a1")))
	button.add_theme_stylebox_override("pressed", _frame_style(Color("344b33"), Color("ffe6a1")))
	button.pressed.connect(_choose_cell.bind(cell))
	_movement_buttons[cell] = button
	add_child(button)

func _make_figures(unit: Control, unit_id: String) -> void:
	var texture := AtlasTexture.new()
	texture.atlas = FORMATIONS
	texture.region = FIGURE_REGIONS[unit_id]
	texture.filter_clip = true
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	unit.add_child(layer)
	_figure_layers[unit_id] = layer
	for index in range(MAX_FIGURES):
		var figure := TextureRect.new()
		figure.texture = texture
		figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(figure)

func _make_label() -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.max_lines_visible = 2
	label.clip_text = true
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("fff1c2"))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label

func refresh(army: ArmyState, selected_unit: String = "") -> void:
	if _army != army:
		cancel_playback()
		_movement_planning = false
	_army = army
	if not selected_unit.is_empty(): _selected_unit = selected_unit
	if not _playing_turn:
		_layout_units()

func set_movement_planning(enabled: bool) -> void:
	_movement_planning = enabled and not _playing_turn and _army != null and _army.status == ArmyState.BattleStatus.FIGHTING
	if _army != null:
		_update_combat_controls()
		_update_order_forecast()

func focus_first_movement_cell() -> void:
	for button: Button in _movement_buttons.values():
		if button.is_visible_in_tree() and not button.disabled:
			button.grab_focus()
			return

func focus_selected_unit() -> void:
	var button := _friendly_buttons.get(_selected_unit) as TextureButton
	if button != null and button.is_visible_in_tree() and not button.disabled:
		button.grab_focus()

func _choose_enemy(target_id: String) -> void:
	if not _playing_turn and not _movement_planning and _army.can_set_order_target(_selected_unit, target_id):
		enemy_target_selected.emit(target_id)

func _choose_cell(cell: Vector2i) -> void:
	if _movement_planning and cell in _army.movement_options(_selected_unit):
		combat_cell_selected.emit(cell)

func play_turn(turn_record: Dictionary) -> void:
	if _army == null or _playing_turn:
		return
	_playing_turn = true
	set_movement_planning(false)
	var orders: Dictionary = turn_record.get("orders", {})
	var targets: Dictionary = turn_record.get("order_targets", {})
	var movements: Dictionary = turn_record.get("movements", {})
	var bow_release := false
	var moved := not movements.is_empty()
	for unit_id: String in orders:
		var order := str(orders[unit_id])
		var target_id := str(targets.get(unit_id, ArmyState.order_target_id(order)))
		if movements.has(unit_id):
			_animate_reposition(unit_id, movements[unit_id])
		elif order in ["advance", "flank", "charge"] and not target_id.is_empty():
			_animate_attack(unit_id, order, target_id)
			moved = true
		elif unit_id == "archers" and order in ["volley", "suppress"] and not target_id.is_empty():
			_animate_arrows(target_id)
			bow_release = true
	if bow_release:
		combat_sound_requested.emit("battle_bow")
	elif moved:
		combat_sound_requested.emit("battle_move")
	_turn_tween = create_tween()
	_turn_tween.tween_interval(IMPACT_TIME)
	_turn_tween.tween_callback(_show_turn_losses.bind(turn_record))
	_turn_tween.tween_interval(TURN_PLAYBACK_LENGTH - IMPACT_TIME)
	_turn_tween.tween_callback(_finish_playback)

func _animate_reposition(unit_id: String, movement: Dictionary) -> void:
	var group := _friendly_buttons.get(unit_id) as Control
	if group == null or not group.visible:
		return
	var from: Array = movement.get("from", [])
	var to: Array = movement.get("to", [])
	if from.size() != 2 or to.size() != 2:
		return
	var start := _combat_group_position(Vector2i(int(from[0]), int(from[1])), group.size)
	var finish := _combat_group_position(Vector2i(int(to[0]), int(to[1])), group.size)
	group.position = start
	var tween := _new_effect_tween(Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	tween.tween_property(group, "position", finish, 0.53)

func _animate_attack(unit_id: String, order: String, target_id: String) -> void:
	var figures := _figure_layers.get(unit_id) as Control
	if figures == null or not figures.is_visible_in_tree():
		return
	var route := _attack_route(figures.get_parent() as Control, order, target_id)
	if route.is_empty():
		return
	var tween := _new_effect_tween(Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	for step: Vector2 in route:
		tween.tween_property(figures, "position", step, IMPACT_TIME / route.size())
	var recoil := route[-1] + Vector2(0.0, 7.0)
	tween.tween_property(figures, "position", recoil, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var return_time := 0.28 / route.size()
	for index in range(route.size() - 2, -1, -1):
		tween.tween_property(figures, "position", route[index], return_time)
	tween.tween_property(figures, "position", Vector2.ZERO, return_time)

func _attack_route(group: Control, kind: String, target_id: String) -> PackedVector2Array:
	var target := _enemy_sprites.get(target_id) as Control
	var target_figures := _figure_layers.get(target_id) as Control
	if target == null or target_figures == null:
		return PackedVector2Array()
	var offset_x := target.position.x - group.position.x
	var offset_y := minf(-5.0, target.position.y + target_figures.size.y + 7.0 - group.position.y)
	var approach := Vector2(offset_x, offset_y)
	var passage := _clear_rank_passage(group, target)
	if not is_nan(passage):
		return PackedVector2Array([Vector2(passage, 0), Vector2(passage, offset_y), approach])
	if kind == "flank":
		var left := target_id == "spears" or (target_id == "raiders" and group.position.x < size.x * 0.5)
		var margin := group.position.x - 4.0 if left else size.x - group.get_rect().end.x - 4.0
		var outward := (-1.0 if left else 1.0) * clampf(margin, 0.0, size.x * 0.045)
		return PackedVector2Array([Vector2(outward, offset_y * 0.56), approach])
	if absf(offset_x) > 24.0:
		return PackedVector2Array([Vector2(offset_x * 0.12, offset_y * 0.62), approach])
	return PackedVector2Array([approach])

func _clear_rank_passage(group: Control, target: Control) -> float:
	var front_y := _combat_cell_rect(Vector2i.ZERO).get_center().y
	var origin := group.get_rect().get_center()
	if origin.y <= front_y:
		return NAN
	var blocked := {}
	var front_obstacle := false
	for other: Control in _friendly_buttons.values():
		if other == group or not other.visible:
			continue
		var center := other.get_rect().get_center()
		if center.y >= origin.y:
			continue
		blocked[int(round(center.x))] = true
		front_obstacle = front_obstacle or is_equal_approx(center.x, origin.x)
	if not front_obstacle:
		return NAN
	var passage := NAN
	var cost := INF
	for lane in range(ArmyState.LANE_NAMES.size()):
		var x := _combat_cell_rect(Vector2i(lane, 0)).get_center().x
		if blocked.has(int(round(x))):
			continue
		var route_cost := absf(x - origin.x) + 0.25 * absf(x - target.get_rect().get_center().x)
		if route_cost < cost:
			passage = x - origin.x
			cost = route_cost
	return passage

func _movement_offset(group: Control, kind: String, target_id: String = "") -> Vector2:
	if target_id.is_empty() and _army != null:
		target_id = str(_army.order_forecast(_selected_unit).get("target_id", ""))
	var route := _attack_route(group, kind, target_id)
	return route[-1] if not route.is_empty() else Vector2.ZERO

func _animate_arrows(target_id: String) -> void:
	var source := _friendly_buttons.get("archers") as Control
	var target := _enemy_sprites.get(target_id) as Control
	if source == null or target == null or source.size.x <= 0.0 or target.size.x <= 0.0:
		return
	var start := source.position + (_figure_layers["archers"] as Control).size * 0.5
	var finish := target.position + (_figure_layers[target_id] as Control).size * 0.5
	for index in range(7):
		var arrow := ColorRect.new()
		arrow.name = "BattleArrow%d" % index
		arrow.color = Color.TRANSPARENT
		arrow.size = Vector2(3, 24)
		arrow.pivot_offset = arrow.size * 0.5
		var spread := Vector2((index - 3) * minf(source.size.x * 0.06, 10.0), abs(index - 3) * 2)
		arrow.position = start + spread
		arrow.rotation = (finish - start).angle() + PI * 0.5
		arrow.z_index = 7
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		arrow.hide()
		arrow.draw.connect(_draw_arrow.bind(arrow))
		add_child(arrow)
		_effects.append(arrow)
		var tween := _new_effect_tween(Tween.TRANS_QUAD, Tween.EASE_IN)
		tween.tween_interval(0.04 + index * 0.014)
		tween.tween_callback(arrow.show)
		tween.tween_property(arrow, "position", finish + spread * 0.65, 0.32)
		tween.tween_property(arrow, "modulate:a", 0.0, 0.10)
		tween.tween_callback(arrow.hide)

func _draw_arrow(arrow: Control) -> void:
	arrow.draw_line(Vector2(2.5, 3.0), Vector2(2.5, 23.0), Color(0.12, 0.08, 0.05, 0.8), 3.0, true)
	arrow.draw_line(Vector2(1.5, 3.0), Vector2(1.5, 22.0), Color("eedbae"), 1.5, true)
	arrow.draw_colored_polygon(PackedVector2Array([Vector2(1.5, 0), Vector2(4, 6), Vector2(-1, 6)]), Color("eee3cf"))
	arrow.draw_polyline(PackedVector2Array([Vector2(-1, 19), Vector2(1.5, 23), Vector2(4, 19)]), Color("dcbf80"), 1.5, true)

func _new_effect_tween(transition: Tween.TransitionType, ease_type: Tween.EaseType) -> Tween:
	var tween := create_tween().set_trans(transition).set_ease(ease_type)
	_effect_tweens.append(tween)
	return tween

func _show_turn_losses(record: Dictionary) -> void:
	var losses: Dictionary = (record.get("enemy_losses", {}) as Dictionary).merged(record.get("friendly_losses", {}))
	var sounded := false
	for unit_id: String in losses:
		if int(losses[unit_id]) <= 0:
			continue
		if not sounded:
			combat_sound_requested.emit("battle")
			sounded = true
		var figures: Control = _figure_layers.get(unit_id)
		if figures == null or not figures.is_visible_in_tree():
			continue
		var original := figures.modulate
		var flash := _new_effect_tween(Tween.TRANS_QUAD, Tween.EASE_OUT)
		flash.tween_property(figures, "modulate", Color(1.0, 0.53, 0.37, original.a), 0.08)
		flash.tween_property(figures, "modulate", original, 0.18)
		_show_loss_label(unit_id, figures, int(losses[unit_id]))

func _show_loss_label(unit_id: String, figures: Control, losses: int) -> void:
	var label := Label.new()
	label.name = "BattleLoss" + unit_id.capitalize()
	label.text = "−%d" % losses
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color("ffe7d6"))
	label.add_theme_stylebox_override("normal", _frame_style(Color("512d25"), Color("d38769")))
	label.size = Vector2(46, 26)
	label.z_index = 9
	var group := figures.get_parent() as Control
	label.position = group.position + Vector2(group.size.x - label.size.x - 3.0, 6.0)
	add_child(label)
	_effects.append(label)
	var tween := _new_effect_tween(Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.tween_property(label, "position:y", maxf(2.0, label.position.y - 10.0), 0.35)
	tween.parallel().tween_property(label, "modulate:a", 0.6, 0.35)

func cancel_playback() -> void:
	if not _playing_turn:
		return
	_playing_turn = false
	if _turn_tween != null and _turn_tween.is_valid():
		_turn_tween.kill()
	_turn_tween = null
	for tween: Tween in _effect_tweens:
		if tween.is_valid():
			tween.kill()
	_effect_tweens.clear()
	for effect: Control in _effects:
		effect.hide()
		effect.queue_free()
	_effects.clear()
	for figures: Control in _figure_layers.values():
		figures.position = Vector2.ZERO
		figures.modulate = Color.WHITE
	_layout_units()

func _finish_playback() -> void:
	if not _playing_turn:
		return
	cancel_playback()
	turn_playback_finished.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _army != null:
		if _playing_turn:
			_finish_playback()
		else:
			_layout_units()

func _layout_units() -> void:
	if size.x < 1.0 or size.y < 1.0:
		return
	for unit_id: String in FRIENDLY_CELLS:
		var unit: Dictionary = _army.friendly.get(unit_id, {})
		var button: TextureButton = _friendly_buttons[unit_id]
		var label: Label = _friendly_labels[unit_id]
		var count := int(unit.get("count", 0))
		var depth := int(unit.get("depth", 2))
		_layout_group(button, label, unit_id, count, depth, _army.formation_cell(unit_id))
		var order := str(_army.pending_orders.get(unit_id, ""))
		var compact := button.size.x < 130.0
		var detail := "%d бойц." % count if compact else "Бойцов: %d" % count
		if _army.status == ArmyState.BattleStatus.DEPLOYMENT:
			detail += " · %d р." % depth if compact else " · рядов: %d" % depth
		elif not order.is_empty():
			detail += " ✓" if compact else " · ✓ приказ"
		elif _army.status == ArmyState.BattleStatus.FIGHTING:
			detail = "%d · ждёт" % count if compact else detail + " · ждёт приказа"
		label.text = "%s\n%s" % [_fitting_caption(label, ArmyState.UNIT_NAMES[unit_id], SHORT_NAMES[unit_id]),
			_fitting_caption(label, detail, "%d бойц." % count)]
		_update_friendly_style(unit_id)
	var column := 0
	for unit_id: String in ENEMY_CELLS:
		var unit: Dictionary = _army.enemy.get(unit_id, {})
		var sprite: Control = _enemy_sprites[unit_id]
		var label: Label = _enemy_labels[unit_id]
		var count := int(unit.get("count", 0))
		_layout_group(sprite, label, unit_id, count, 3, Vector2i(column, -1))
		var routed := int(unit.get("morale", 0)) <= ArmyState.BROKEN_MORALE
		var detail := "Вышли из боя" if routed else "Бойцов: %d" % count
		label.text = "%s\n%s" % [_fitting_caption(label, str(unit.get("name", unit_id)), SHORT_NAMES[unit_id]), detail]
		var figures: Control = _figure_layers[unit_id]
		figures.modulate.a = 0.42 if routed else 1.0
		column += 1
	_layout_deployment_buttons()
	_update_combat_controls()
	_update_order_forecast()

func _fitting_caption(label: Label, title: String, short_title: String) -> String:
	var font := label.get_theme_font("font")
	var width := font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1.0, label.get_theme_font_size("font_size")).x
	return title if width <= label.size.x - 8.0 else short_title

func _update_combat_controls() -> void:
	for button: TextureButton in _friendly_buttons.values():
		button.disabled = _playing_turn
	for unit_id: String in _enemy_sprites:
		var button := _enemy_sprites[unit_id] as Button
		var active := not _playing_turn and not _movement_planning and _army.can_set_order_target(_selected_unit, unit_id)
		button.disabled = not active
		button.mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
		button.focus_mode = Control.FOCUS_ALL if active else Control.FOCUS_NONE
		if active:
			button.tooltip_text = "Выбрать целью: %s" % _army.enemy[unit_id]["name"]
		_update_enemy_style(unit_id)
	var possible: Array[Vector2i] = []
	if _movement_planning:
		possible = _army.movement_options(_selected_unit)
	for cell: Vector2i in _movement_buttons:
		var button := _movement_buttons[cell] as Button
		button.visible = cell in possible
		if not button.visible:
			continue
		var rect := _combat_cell_rect(cell)
		button.position = rect.position
		button.size = rect.size
		button.text = str(FIELD_DIRECTIONS.get(cell - _army.formation_cell(_selected_unit), "Сюда"))
		button.tooltip_text = "Перестроиться. " + ArmyState.cell_caption(cell)
	_grid_overlay.queue_redraw()

func _update_enemy_style(unit_id: String) -> void:
	if not _enemy_labels.has(unit_id):
		return
	var caption := _enemy_labels[unit_id] as Label
	var button := _enemy_sprites[unit_id] as Button
	if not button.disabled and (button.is_hovered() or button.has_focus()):
		_set_caption_style(caption, Color("8d4a36"), Color("ffe6a1"))
	elif not button.disabled:
		_set_caption_style(caption, Color("6c392d"), Color("eccb8d"))
	else:
		_set_caption_style(caption, Color("662e26"), Color("cc8570"))

func _draw_grid() -> void:
	if _army == null or _army.status < ArmyState.BattleStatus.FIGHTING:
		return
	for cell: Vector2i in _movement_buttons:
		var rect := _combat_cell_rect(cell)
		var rear := cell.y == 1
		var fill := Color(0.06, 0.12, 0.09, 0.22 if rear else 0.10)
		var edge := Color(0.76, 0.78, 0.56, 0.34)
		_grid_overlay.draw_rect(rect, fill)
		_grid_overlay.draw_rect(rect, edge, false, 1.0)

func _layout_deployment_buttons() -> void:
	var deploying := _army.status == ArmyState.BattleStatus.DEPLOYMENT
	for lane in range(_deployment_buttons.size()):
		var button := _deployment_buttons[lane]
		button.visible = deploying
		if not deploying:
			continue
		var column_width := (size.x - 24.0) / 3.0
		button.position = Vector2(18.0 + lane * column_width, size.y - DEPLOYMENT_BAR_HEIGHT)
		button.size = Vector2(column_width - 12.0, DEPLOYMENT_BAR_HEIGHT - 6.0)
		var current := _army.formation_lane(_selected_unit) == lane
		var lane_name: String = ArmyState.LANE_NAMES[lane] if button.size.x >= 104.0 else ["Слева", "Центр", "Справа"][lane]
		button.text = ("✓ " if current else "") + lane_name
		button.disabled = current
		var occupant := _army.unit_in_lane(lane)
		if current:
			button.tooltip_text = "Текущая позиция выбранного отряда"
		elif occupant.is_empty():
			button.tooltip_text = "Переставить выбранный отряд сюда"
		else:
			button.tooltip_text = "Поменять места с отрядом «%s»" % ArmyState.UNIT_NAMES[occupant]

func _update_order_forecast() -> void:
	_forecast_path.clear()
	_forecast_target = Rect2()
	_forecast_anchor = Rect2()
	_forecast_destination = Rect2()
	var forecast := _army.order_forecast(_selected_unit) if not _playing_turn and not _movement_planning else {}
	_forecast_kind = str(forecast.get("kind", ""))
	if not _forecast_kind.is_empty():
		var source := _friendly_buttons[_selected_unit] as Control
		var figures := _figure_layers[_selected_unit] as Control
		_forecast_anchor = Rect2(source.position, figures.size)
		if bool(forecast.get("target_present", false)):
			var target_id := str(forecast["target_id"])
			var target := _enemy_sprites[target_id] as Control
			var target_figures := _figure_layers[target_id] as Control
			_forecast_target = Rect2(target.position, target_figures.size)
		if _forecast_kind == ArmyState.REPOSITION_ORDER:
			var cell: Vector2i = forecast["cell"]
			_forecast_destination = _combat_cell_rect(cell)
			var end := _combat_group_position(cell, source.size) + figures.size * 0.5
			_forecast_path = PackedVector2Array([_forecast_anchor.get_center(), end])
		elif _forecast_kind == "fire" and _forecast_target.has_area():
			_forecast_path = PackedVector2Array([_forecast_anchor.get_center(), _forecast_target.get_center()])
		elif _forecast_kind in ["advance", "flank", "charge"] and _forecast_target.has_area():
			var origin := _forecast_anchor.get_center()
			_forecast_path.append(origin)
			for offset: Vector2 in _attack_route(source, _forecast_kind, str(forecast["target_id"])):
				_forecast_path.append(origin + offset)
	_order_overlay.queue_redraw()

func _draw_order_forecast() -> void:
	if _forecast_kind.is_empty():
		return
	var amber := Color("f5d17c")
	var color := Color("9cecd5") if _forecast_kind in ["fire", ArmyState.REPOSITION_ORDER] else amber
	if _forecast_destination.has_area():
		_order_overlay.draw_rect(_forecast_destination, Color(0.09, 0.16, 0.11, 0.4))
		_order_overlay.draw_rect(_forecast_destination, color, false, 2.0)
	if _forecast_target.has_area():
		var outline := _forecast_target.grow(3.0)
		_order_overlay.draw_rect(outline, Color(0.09, 0.10, 0.06, 0.8), false, 5.0)
		_order_overlay.draw_rect(outline, color, false, 2.0)
	if _forecast_kind == "hold":
		var center := _forecast_anchor.position + Vector2(_forecast_anchor.size.x * 0.5, -4.0)
		var edge := Vector2(_forecast_anchor.size.x * 0.3, 0)
		_order_overlay.draw_line(center - edge, center + edge, Color("27261b"), 5.0, true)
		_order_overlay.draw_line(center - edge, center + edge, amber, 2.0, true)
	if _forecast_path.size() < 2:
		return
	var start := _forecast_path[-2]
	var finish := _forecast_path[-1]
	var direction := (finish - start).normalized()
	var tip := start.lerp(finish, 0.45) if _forecast_kind == "fire" else finish
	var back := -direction * 11.0
	var arrow := PackedVector2Array([tip + back.rotated(-0.55), tip, tip + back.rotated(0.55)])
	if _forecast_kind != "fire" and _forecast_target.has_area():
		_order_overlay.draw_dashed_line(finish, _forecast_target.get_center(), Color(color, 0.45), 1.0, 4.0)
	for step in range(1, _forecast_path.size()):
		_order_overlay.draw_dashed_line(_forecast_path[step - 1], _forecast_path[step], Color(0.06, 0.08, 0.06, 0.82), 5.0, 7.0)
		_order_overlay.draw_dashed_line(_forecast_path[step - 1], _forecast_path[step], color, 2.0, 7.0)
	_order_overlay.draw_polyline(arrow, Color("27261b"), 5.0, true)
	_order_overlay.draw_polyline(arrow, color, 2.0, true)

func _combat_cell_rect(cell: Vector2i) -> Rect2:
	var grid := (size - Vector2.ONE * (FIELD_MARGIN * 2.0)) / Vector2(ArmyState.LANE_NAMES.size(), ArmyState.RANK_NAMES.size() + 1)
	var origin := Vector2(FIELD_MARGIN, FIELD_MARGIN) + grid * Vector2(cell.x, cell.y + 1)
	return Rect2(origin + Vector2(4, 4), grid - Vector2(8, 8))

func _combat_group_position(cell: Vector2i, group_size: Vector2) -> Vector2:
	return _combat_cell_rect(cell).get_center() - group_size * 0.5

func _layout_group(group: Control, caption: Label, unit_id: String, count: int, depth: int, cell: Vector2i) -> void:
	group.visible = count > 0
	if count <= 0:
		return
	var sprites_height := clampf(size.y * 0.25, 68.0, 145.0)
	var lane_width := 0.0
	var caption_height := CAPTION_HEIGHT
	if _army.status == ArmyState.BattleStatus.DEPLOYMENT:
		var column_width := (size.x - 24.0) / 3.0
		lane_width = column_width - 12.0
		var row_height := (size.y - DEPLOYMENT_BAR_HEIGHT) * 0.5
		sprites_height = minf(sprites_height, maxf(8.0, row_height - CAPTION_HEIGHT - 12.0))
		group.size = Vector2(lane_width, sprites_height + caption_height)
		group.position = Vector2(18.0 + cell.x * column_width, row_height * (1.5 if cell.y >= 0 else 0.5) - group.size.y * 0.5)
	else:
		var tile := _combat_cell_rect(cell)
		lane_width = maxf(8.0, tile.size.x - 8.0)
		caption_height = clampf(tile.size.y * 0.42, 34.0, CAPTION_HEIGHT)
		sprites_height = clampf(tile.size.y - caption_height - 12.0, 8.0, 145.0)
		group.size = Vector2(lane_width, sprites_height + caption_height)
		group.position = _combat_group_position(cell, group.size)
	caption.position = Vector2(0.0, sprites_height)
	caption.size = Vector2(lane_width, caption_height)
	caption.add_theme_font_size_override("font_size", 12 if lane_width < 112.0 else 14)
	_layout_figures(unit_id, mini(count, MAX_FIGURES), depth, Vector2(lane_width, sprites_height))

func _layout_figures(unit_id: String, count: int, depth: int, available: Vector2) -> void:
	var figures: Control = _figure_layers[unit_id]
	figures.size = available
	var rows := clampi(depth, 1, count)
	var columns := ceili(float(count) / rows)
	var texture_size: Vector2 = FIGURE_REGIONS[unit_id].size
	var figure_width := maxf(1.0, minf(available.x / columns - 2.0, available.y / rows * texture_size.x / texture_size.y))
	var figure_size := Vector2(figure_width, figure_width * texture_size.y / texture_size.x)
	var spacing := figure_size + Vector2(2, 0)
	var index := 0
	for row in range(rows):
		var rank_count := floori(float(count) / rows) + int(row < count % rows)
		for column in range(rank_count):
			var figure := figures.get_child(index) as TextureRect
			figure.visible = true
			figure.size = figure_size
			figure.position = (available - Vector2(spacing.x * rank_count - 2.0, figure_size.y * rows)) * 0.5 + Vector2(column, row) * spacing
			index += 1
	for hidden in range(index, figures.get_child_count()):
		(figures.get_child(hidden) as TextureRect).visible = false

func _update_friendly_style(unit_id: String) -> void:
	if not _friendly_labels.has(unit_id):
		return
	var button: TextureButton = _friendly_buttons[unit_id]
	var caption: Label = _friendly_labels[unit_id]
	if unit_id == _selected_unit or button.has_focus():
		_set_caption_style(caption, Color("38513b"), Color("f3cb73"))
	elif _army != null and _army.pending_orders.has(unit_id):
		_set_caption_style(caption, Color("2d4735"), Color("8faf7c"))
	else:
		_set_caption_style(caption, Color("1d352c"), Color("789985"))

func _frame_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 3
	style.content_margin_right = 3
	return style

func _set_caption_style(caption: Label, background: Color, border: Color) -> void:
	caption.add_theme_stylebox_override("normal", _frame_style(background, border))

func _select_unit(unit_id: String) -> void:
	if _playing_turn:
		return
	_selected_unit = unit_id
	_movement_planning = false
	_layout_units()
	friendly_unit_selected.emit(unit_id)
