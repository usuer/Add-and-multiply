class_name IllustratedCapitalMap
extends Control

signal building_selected(building_id: StringName)

const CAPITAL_TEXTURE: Texture2D = preload("res://assets/art/arden_capital.png")
const MAP_SIZE := Vector2(1586, 992)
const ZOOM_LIMIT := 2.2
const WHEEL_STEP := 1.07
const BUTTON_STEP := 1.17
const HOTSPOTS: Dictionary = {
	"castle": {"title": "Замок", "position": Vector2(365, 205)},
	"embassy": {"title": "Двор послов", "position": Vector2(345, 430)},
	"market": {"title": "Рынок", "position": Vector2(760, 450)},
	"temple": {"title": "Храм", "position": Vector2(1010, 215)},
	"school": {"title": "Школа", "position": Vector2(1100, 320)},
	"granary": {"title": "Амбары", "position": Vector2(1170, 500)},
	"smithy": {"title": "Кузница", "position": Vector2(985, 705)},
	"barracks": {"title": "Казармы", "position": Vector2(640, 715)}
}

var map_root: Control
var _markers: Dictionary = {}
var _tracked_locations: Array[String] = []
var _zoom_factor: float = 1.0
var _base_scale: float = 1.0
var _view_size: Vector2 = Vector2.ZERO
var _dragging: bool = false
var _last_pointer: Vector2
var _focus_tween: Tween
var _zoom_in: Button
var _zoom_out: Button
var _conversation_badge: GradientTexture2D

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	map_root = Control.new()
	map_root.size = MAP_SIZE
	map_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(map_root)
	var picture := TextureRect.new()
	picture.texture = CAPITAL_TEXTURE
	picture.size = MAP_SIZE
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_SCALE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	map_root.add_child(picture)
	_conversation_badge = _make_conversation_badge()
	for building_id: String in HOTSPOTS:
		var hotspot: Dictionary = HOTSPOTS[building_id]
		var button := Button.new()
		button.text = str(hotspot["title"])
		button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		button.position = hotspot["position"] - Vector2(82, 25)
		button.size = Vector2(164, 50)
		button.pivot_offset = button.size * 0.5
		button.add_theme_font_size_override("font_size", 17)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_color_override("font_color", Color("f5e7ba"))
		button.add_theme_color_override("font_hover_color", Color("fff4cf"))
		_style_marker(button, building_id in _tracked_locations)
		button.tooltip_text = "Открыть: %s" % hotspot["title"]
		button.pressed.connect(_select_building.bind(StringName(building_id)))
		button.focus_entered.connect(_reveal_focused_marker.bind(button))
		button.mouse_entered.connect(_animate_marker.bind(button, 1.045))
		button.mouse_exited.connect(_animate_marker.bind(button, 1.0))
		map_root.add_child(button)
		_markers[building_id] = button
	_create_view_controls()
	call_deferred("_fit_map")

func _make_conversation_badge() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.72, 0.98])
	fade.colors = PackedColorArray([Color("f1d78d"), Color("d9ac51"), Color("d9ac5100")])
	var badge := GradientTexture2D.new()
	badge.width = 12
	badge.height = 12
	badge.fill = GradientTexture2D.FILL_RADIAL
	badge.fill_from = Vector2(0.5, 0.5)
	badge.fill_to = Vector2(1.0, 0.5)
	badge.gradient = fade
	return badge

func _create_view_controls() -> void:
	var panel := PanelContainer.new()
	panel.name = "MapViewControls"
	panel.add_theme_stylebox_override("panel", _marker_style(Color("122620"), Color("7c7d5d"), 1))
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	panel.offset_left = -192.0
	panel.offset_top = -52.0
	panel.offset_right = -12.0
	panel.offset_bottom = -12.0
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	_zoom_out = _view_button(row, "−", "Отдалить карту", func(): _zoom_at(1.0 / BUTTON_STEP, size * 0.5))
	_view_button(row, "Обзор", "Показать весь город", reset_overview)
	_zoom_in = _view_button(row, "+", "Приблизить карту", func(): _zoom_at(BUTTON_STEP, size * 0.5))
	_update_view_controls()

func _view_button(row: HBoxContainer, caption: String, hint: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.tooltip_text = hint
	button.custom_minimum_size = Vector2(36, 36)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	row.add_child(button)
	return button

func _update_view_controls() -> void:
	if _zoom_in == null:
		return
	_zoom_out.disabled = is_equal_approx(_zoom_factor, 1.0)
	_zoom_in.disabled = is_equal_approx(_zoom_factor, ZOOM_LIMIT)

func update_conversation_markers(topics: Array[Dictionary]) -> void:
	var hints: Dictionary = {}
	for topic: Dictionary in topics:
		var location_id := str(topic["location_id"])
		if not hints.has(location_id):
			hints[location_id] = PackedStringArray()
		var phrases: PackedStringArray = hints[location_id]
		phrases.append(str(topic["label"]))
		hints[location_id] = phrases
	for building_id: String in _markers:
		var button := _markers[building_id] as Button
		var title := str(HOTSPOTS[building_id]["title"])
		button.icon = _conversation_badge if hints.has(building_id) else null
		button.tooltip_text = "Открыть: %s" % title
		if hints.has(building_id):
			button.tooltip_text += "\n" + "\n".join(hints[building_id])

func set_tracked_locations(location_ids: Array[String]) -> void:
	var tracked: Array[String] = []
	for location_id: String in location_ids:
		if HOTSPOTS.has(location_id) and location_id not in tracked:
			tracked.append(location_id)
	for building_id: String in _markers:
		var selected := building_id in tracked
		if selected != (building_id in _tracked_locations):
			_style_marker(_markers[building_id], selected)
	_tracked_locations = tracked

func show_tracked_locations(location_ids: Array[String]) -> void:
	set_tracked_locations(location_ids)
	if _tracked_locations.is_empty() or map_root == null or size.x <= 1.0 or size.y <= 1.0:
		return
	hold_view()
	var first_marker: Button = _markers[_tracked_locations[0]]
	var bounds := Rect2(first_marker.position, first_marker.size)
	for index in range(1, _tracked_locations.size()):
		var marker: Button = _markers[_tracked_locations[index]]
		bounds = bounds.merge(Rect2(marker.position, marker.size))
	var visible_scale := _current_scale()
	var visible_bounds := Rect2(map_root.position + bounds.position * visible_scale, bounds.size * visible_scale)
	if Rect2(Vector2.ZERO, size).encloses(visible_bounds):
		return
	if bounds.size.x * _base_scale > size.x or bounds.size.y * _base_scale > size.y:
		# At narrow aspect ratios one screen may only fit the first location.
		bounds = Rect2(first_marker.position, first_marker.size)
	var margin := minf(22.0, minf(size.x, size.y) * 0.08)
	var room := size - Vector2.ONE * 2.0 * margin
	var target_scale := maxf(_base_scale, minf(visible_scale, minf(room.x / bounds.size.x, room.y / bounds.size.y)))
	_animate_view(size * 0.5 - bounds.get_center() * target_scale, target_scale)

func _style_marker(button: Button, tracked: bool) -> void:
	button.z_index = 1 if tracked else 0
	if tracked:
		button.add_theme_stylebox_override("normal", _marker_style(Color("173b37"), Color("91e7cd"), 3))
		button.add_theme_stylebox_override("hover", _marker_style(Color("225149"), Color("bcffe4"), 3))
		button.add_theme_stylebox_override("pressed", _marker_style(Color("2c6758"), Color("d0ffea"), 3))
	else:
		button.add_theme_stylebox_override("normal", _marker_style(Color(0.025, 0.075, 0.06, 0.92), Color("b99b54"), 1))
		button.add_theme_stylebox_override("hover", _marker_style(Color(0.08, 0.18, 0.12, 0.98), Color("e0bd68"), 2))
		button.add_theme_stylebox_override("pressed", _marker_style(Color(0.12, 0.24, 0.15, 0.98), Color("f0cf7a"), 2))

func _marker_style(background: Color, border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0, 0, 0, 0.58)
	style.shadow_size = 8
	style.content_margin_left = 12
	style.content_margin_right = 12
	return style

func _animate_marker(button: Button, target_scale: float) -> void:
	var tween := button.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "scale", Vector2.ONE * target_scale, 0.12)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and map_root != null:
		_fit_map()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and mouse.pressed:
			_zoom_at(WHEEL_STEP if mouse.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / WHEEL_STEP, mouse.position)
			accept_event()
		elif mouse.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_MIDDLE]:
			hold_view()
			_dragging = mouse.pressed
			_last_pointer = mouse.position
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var motion := event as InputEventMouseMotion
		map_root.position += motion.position - _last_pointer
		_last_pointer = motion.position
		_apply_transform()
		accept_event()

func _zoom_at(multiplier: float, anchor: Vector2) -> void:
	hold_view()
	var old_scale := _current_scale()
	_zoom_factor = clampf(_zoom_factor * multiplier, 1.0, ZOOM_LIMIT)
	var new_scale := _current_scale()
	if is_equal_approx(old_scale, new_scale):
		return
	var local_anchor := (anchor - map_root.position) / old_scale
	map_root.position = anchor - local_anchor * new_scale
	_apply_transform(true)

func _fit_map() -> void:
	if size.x <= 1.0 or size.y <= 1.0: return
	hold_view()
	var center := MAP_SIZE * 0.5
	if _view_size.x > 1.0 and _view_size.y > 1.0:
		center = (_view_size * 0.5 - map_root.position) / _current_scale()
	_view_size = size
	_base_scale = maxf(size.x / MAP_SIZE.x, size.y / MAP_SIZE.y)
	map_root.position = size * 0.5 - center * _current_scale()
	_apply_transform(true)

func _current_scale() -> float:
	return _base_scale * _zoom_factor

func _apply_transform(fit_overview_markers: bool = false) -> void:
	var scale_value := _current_scale()
	var position_to_apply := map_root.position
	if fit_overview_markers and is_equal_approx(_zoom_factor, 1.0):
		var bounds := Rect2()
		for marker: Button in _markers.values():
			var marker_rect := Rect2(marker.position, marker.size)
			bounds = marker_rect if not bounds.has_area() else bounds.merge(marker_rect)
		if bounds.has_area():
			position_to_apply = _keep_bounds_visible(bounds, position_to_apply, scale_value)
	map_root.scale = Vector2.ONE * scale_value
	map_root.position = _clamped_position(position_to_apply, scale_value)
	_update_view_controls()

func _keep_bounds_visible(bounds: Rect2, position_to_apply: Vector2, scale_value: float) -> Vector2:
	var padding := Vector2(6.0, 6.0)
	var minimum := padding - bounds.position * scale_value
	var maximum := size - padding - bounds.end * scale_value
	if minimum.x <= maximum.x:
		position_to_apply.x = clampf(position_to_apply.x, minimum.x, maximum.x)
	if minimum.y <= maximum.y:
		position_to_apply.y = clampf(position_to_apply.y, minimum.y, maximum.y)
	return position_to_apply

func _reveal_focused_marker(marker: Button) -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or get_global_rect().encloses(marker.get_global_rect()):
		return
	hold_view()
	var bounds := Rect2(marker.position, marker.size)
	map_root.position = _keep_bounds_visible(bounds, map_root.position, _current_scale())
	_apply_transform()

func hold_view() -> void:
	if _focus_tween != null:
		_focus_tween.kill()
		_focus_tween = null
		_zoom_factor = clampf(map_root.scale.x / _base_scale, 1.0, ZOOM_LIMIT)
		_update_view_controls()
	_dragging = false

func restore_marker_focus(location_id: String) -> bool:
	var marker := _markers.get(location_id) as Button
	if marker == null or not marker.is_visible_in_tree() or not get_global_rect().encloses(marker.get_global_rect()):
		return false
	marker.grab_focus()
	return true

func focus_on(building_id: StringName) -> void:
	if not HOTSPOTS.has(String(building_id)) or size.x <= 1.0: return
	var target_scale := _base_scale * 1.55
	var hotspot: Vector2 = HOTSPOTS[String(building_id)]["position"]
	_animate_view(size * 0.5 - hotspot * target_scale, target_scale)

func reset_overview() -> void:
	hold_view()
	_zoom_factor = 1.0
	map_root.position = (size - MAP_SIZE * _current_scale()) * 0.5
	_apply_transform(true)

func _animate_view(target_position: Vector2, target_scale: float) -> void:
	hold_view()
	_zoom_factor = target_scale / _base_scale
	_update_view_controls()
	_focus_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_focus_tween.tween_property(map_root, "scale", Vector2.ONE * target_scale, 0.38)
	_focus_tween.parallel().tween_property(map_root, "position", _clamped_position(target_position, target_scale), 0.38)

func preview_for(building_id: StringName) -> Texture2D:
	if not HOTSPOTS.has(String(building_id)):
		return CAPITAL_TEXTURE
	var center: Vector2 = HOTSPOTS[String(building_id)]["position"]
	var preview_size := Vector2(560, 300)
	var origin := center - preview_size * 0.5
	origin.x = clampf(origin.x, 0.0, MAP_SIZE.x - preview_size.x)
	origin.y = clampf(origin.y, 0.0, MAP_SIZE.y - preview_size.y)
	var atlas := AtlasTexture.new()
	atlas.atlas = CAPITAL_TEXTURE
	atlas.region = Rect2(origin, preview_size)
	return atlas

func _clamped_position(candidate: Vector2, scale_value: float) -> Vector2:
	var result := candidate
	var rendered := MAP_SIZE * scale_value
	result.x = (size.x - rendered.x) * 0.5 if rendered.x <= size.x else clampf(result.x, size.x - rendered.x, 0.0)
	result.y = (size.y - rendered.y) * 0.5 if rendered.y <= size.y else clampf(result.y, size.y - rendered.y, 0.0)
	return result

func _select_building(building_id: StringName) -> void:
	building_selected.emit(building_id)
