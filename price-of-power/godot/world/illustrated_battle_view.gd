class_name IllustratedBattleView
extends Control

signal friendly_unit_selected(unit_id: String)
signal deployment_lane_selected(lane: int)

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

var _army: ArmyState
var _friendly_buttons: Dictionary = {}
var _friendly_labels: Dictionary = {}
var _enemy_sprites: Dictionary = {}
var _enemy_labels: Dictionary = {}
var _figure_layers: Dictionary = {}
var _motion_tweens: Dictionary = {}
var _deployment_buttons: Array[Button] = []
var _selected_unit: String = "retinue"
var _order_overlay: Control
var _forecast_path := PackedVector2Array()
var _forecast_target := Rect2()
var _forecast_anchor := Rect2()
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
		var sprite := Control.new()
		sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	label.max_lines_visible = 3
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color("fff1c2"))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label

func refresh(army: ArmyState, selected_unit: String = "") -> void:
	_army = army
	if not selected_unit.is_empty(): _selected_unit = selected_unit
	_layout_units()

func play_turn(turn_record: Dictionary) -> void:
	if _army == null: return
	var orders: Dictionary = turn_record.get("orders", {})
	var targets: Dictionary = turn_record.get("order_targets", {})
	for unit_id: String in orders:
		var order := str(orders[unit_id])
		var target_id := str(targets.get(unit_id, ArmyState.order_target_id(order)))
		if order in ["advance", "flank", "charge"]:
			_animate_movement(unit_id, order, target_id)
		elif unit_id == "archers" and order in ["volley", "suppress"]:
			_animate_arrows(target_id)
	var friendly_losses: Dictionary = turn_record.get("friendly_losses", {})
	for unit_id: String in friendly_losses:
		if int(friendly_losses[unit_id]) > 0: _flash_casualties(_friendly_buttons.get(unit_id))
	var enemy_losses: Dictionary = turn_record.get("enemy_losses", {})
	for unit_id: String in enemy_losses:
		if int(enemy_losses[unit_id]) > 0: _flash_casualties(_enemy_sprites.get(unit_id))

func _animate_movement(unit_id: String, order: String, target_id: String) -> void:
	var figures := _figure_layers.get(unit_id) as Control
	if figures == null or not figures.is_visible_in_tree():
		return
	var previous := _motion_tweens.get(unit_id) as Tween
	if previous != null and previous.is_valid():
		previous.kill()
	var offset := _movement_offset(figures.get_parent() as Control, order, target_id)
	figures.position = Vector2.ZERO
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_motion_tweens[unit_id] = tween
	tween.tween_property(figures, "position", offset, 0.34)
	tween.tween_property(figures, "position", Vector2.ZERO, 0.34)

func _movement_offset(group: Control, kind: String, target_id: String = "") -> Vector2:
	if kind == "flank":
		var left := target_id == "spears" or (target_id.is_empty() and group.position.x < size.x * 0.25)
		var clearance := group.position.x - 4.0 if left else size.x - group.position.x - group.size.x - 4.0
		return Vector2((-1 if left else 1) * clampf(clearance, 0.0, size.x * 0.05), -size.y * 0.12)
	var target := _enemy_sprites.get(target_id) as Control
	var sideways := 0.0 if target == null else (target.position.x - group.position.x) * 0.22
	return Vector2(sideways, -size.y * (0.18 if kind == "charge" else 0.13))

func _animate_arrows(target_id: String) -> void:
	var source: TextureButton = _friendly_buttons.get("archers")
	var target: Control = _enemy_sprites.get(target_id)
	if source == null or target == null or source.size.x <= 0.0 or target.size.x <= 0.0:
		return
	var start := source.position + Vector2(source.size.x, source.size.y - CAPTION_HEIGHT) * 0.5
	var finish := target.position + Vector2(target.size.x, target.size.y - CAPTION_HEIGHT) * 0.5
	for index in range(7):
		var arrow := ColorRect.new()
		arrow.color = Color("d8c38e")
		arrow.size = Vector2(3, 24)
		arrow.pivot_offset = arrow.size * 0.5
		var spread := Vector2((index - 3) * 9, abs(index - 3) * 3)
		arrow.position = start + spread
		arrow.rotation = (finish - start).angle() + PI * 0.5
		arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(arrow)
		var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_interval(index * 0.035)
		tween.tween_property(arrow, "position", finish + spread, 0.48)
		tween.parallel().tween_property(arrow, "modulate:a", 0.15, 0.48)
		tween.tween_callback(arrow.queue_free)

func _flash_casualties(control: Control) -> void:
	if control == null or not control.visible: return
	var original := control.modulate
	var tween := create_tween()
	tween.tween_property(control, "modulate", Color(1.0, 0.3, 0.24, 0.72), 0.12)
	tween.tween_property(control, "modulate", original, 0.34)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _army != null:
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
		_layout_group(button, label, unit_id, count, depth, _army.formation_lane(unit_id), true)
		var order := str(_army.pending_orders.get(unit_id, ""))
		var detail := "Бойцов: %d" % count
		if _army.status == ArmyState.BattleStatus.DEPLOYMENT:
			detail += " · рядов: %d" % depth
		elif not order.is_empty():
			detail += "\n✓ %s" % str(ArmyState.ORDERS[unit_id].get(order, "Приказ принят"))
		elif _army.status == ArmyState.BattleStatus.FIGHTING:
			detail += " · ждёт приказа"
		label.text = "%s\n%s" % [ArmyState.UNIT_NAMES[unit_id], detail]
		_update_friendly_style(unit_id)
	var column := 0
	for unit_id: String in ENEMY_CELLS:
		var unit: Dictionary = _army.enemy.get(unit_id, {})
		var sprite: Control = _enemy_sprites[unit_id]
		var label: Label = _enemy_labels[unit_id]
		var count := int(unit.get("count", 0))
		_layout_group(sprite, label, unit_id, count, 3, column, false)
		var routed := int(unit.get("morale", 0)) <= ArmyState.BROKEN_MORALE
		var detail := "Вышли из боя" if routed else "Бойцов: %d" % count
		label.text = "%s\n%s" % [unit.get("name", unit_id), detail]
		var figures: Control = _figure_layers[unit_id]
		figures.modulate.a = 0.42 if routed else 1.0
		_set_caption_style(label, Color("662e26"), Color("cc8570"))
		column += 1
	_layout_deployment_buttons()
	_update_order_forecast()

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
	var forecast := _army.order_forecast(_selected_unit)
	_forecast_kind = str(forecast.get("kind", ""))
	if not _forecast_kind.is_empty():
		var source := _friendly_buttons[_selected_unit] as Control
		var figures := _figure_layers[_selected_unit] as Control
		_forecast_anchor = Rect2(source.position, figures.size)
		if bool(forecast["target_present"]):
			var target_id := str(forecast["target_id"])
			var target := _enemy_sprites[target_id] as Control
			var target_figures := _figure_layers[target_id] as Control
			_forecast_target = Rect2(target.position, target_figures.size)
		if _forecast_kind == "fire" and _forecast_target.has_area():
			_forecast_path = PackedVector2Array([_forecast_anchor.get_center(), _forecast_target.get_center()])
		elif _forecast_kind in ["advance", "flank", "charge"]:
			var origin := _forecast_anchor.position + Vector2(_forecast_anchor.size.x * 0.5, 0)
			var destination := origin + _movement_offset(source, _forecast_kind, str(forecast["target_id"]))
			_forecast_path = PackedVector2Array([origin, destination])
	_order_overlay.queue_redraw()

func _draw_order_forecast() -> void:
	if _forecast_kind.is_empty():
		return
	var amber := Color("f5d17c")
	var color := Color("9cecd5") if _forecast_kind == "fire" else amber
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
	var start := _forecast_path[0]
	var finish := _forecast_path[1]
	var direction := (finish - start).normalized()
	var tip := start.lerp(finish, 0.45) if _forecast_kind == "fire" else finish
	var back := -direction * 11.0
	var arrow := PackedVector2Array([tip + back.rotated(-0.55), tip, tip + back.rotated(0.55)])
	if _forecast_kind != "fire" and _forecast_target.has_area():
		_order_overlay.draw_dashed_line(finish, _forecast_target.get_center(), Color(color, 0.45), 1.0, 4.0)
	_order_overlay.draw_dashed_line(start, finish, Color(0.06, 0.08, 0.06, 0.82), 5.0, 7.0)
	_order_overlay.draw_dashed_line(start, finish, color, 2.0, 7.0)
	_order_overlay.draw_polyline(arrow, Color("27261b"), 5.0, true)
	_order_overlay.draw_polyline(arrow, color, 2.0, true)

func _layout_group(group: Control, caption: Label, unit_id: String, count: int, depth: int, column: int, friendly: bool) -> void:
	group.visible = count > 0
	if count <= 0:
		return
	var column_width := (size.x - 24.0) / 3.0
	var sprites_height := clampf(size.y * 0.25, 68.0, 145.0)
	var lane_width := column_width - 12.0
	group.size = Vector2(lane_width, sprites_height + CAPTION_HEIGHT)
	var row_center := size.y * (0.72 if friendly else 0.23)
	group.position = Vector2(18.0 + column * column_width, clampf(row_center - sprites_height * 0.5, 4.0, size.y - group.size.y - 6.0))
	if _army.status == ArmyState.BattleStatus.DEPLOYMENT:
		var row_height := (size.y - DEPLOYMENT_BAR_HEIGHT) * 0.5
		sprites_height = minf(sprites_height, maxf(8.0, row_height - CAPTION_HEIGHT - 12.0))
		group.size.y = sprites_height + CAPTION_HEIGHT
		group.position.y = row_height * (1.5 if friendly else 0.5) - group.size.y * 0.5
	caption.position = Vector2(0.0, sprites_height)
	caption.size = Vector2(lane_width, CAPTION_HEIGHT)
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
	_selected_unit = unit_id
	_layout_units()
	friendly_unit_selected.emit(unit_id)
