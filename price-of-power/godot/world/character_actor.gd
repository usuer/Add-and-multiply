class_name CharacterActor
extends Control

signal selected(person_id: String)

const COURT_PORTRAITS := preload("res://assets/art/court_portraits.png")
const CITY_PORTRAITS := preload("res://assets/art/court_portraits_2.png")
const LOCATION_PORTRAITS := preload("res://assets/art/location_portraits.png")
const PORTRAIT_CELLS := {
	"spouse": Vector2i(0, 0), "sister": Vector2i(1, 0), "secretary": Vector2i(2, 0),
	"daren": Vector2i(0, 1), "granary_keeper": Vector2i(1, 1), "miron": Vector2i(2, 1)
}
const CITY_PORTRAIT_CELLS := {
	"radomir": Vector2i(0, 0), "borin": Vector2i(1, 0), "zlata": Vector2i(2, 0),
	"aglaia": Vector2i(0, 1), "tikhon": Vector2i(1, 1), "vardan": Vector2i(2, 1),
	"savva": Vector2i(0, 2), "samuil": Vector2i(1, 2), "ruta": Vector2i(2, 2)
}
const LOCATION_PORTRAIT_CELLS := {
	"chaplain": Vector2i(0, 0), "envoy": Vector2i(1, 0), "forge_master": Vector2i(2, 0)
}

const COLORS: Dictionary = {
	"spouse": Color("284d49"), "sister": Color("6a3438"), "secretary": Color("303a43"),
	"borin": Color("6b5538"), "radomir": Color("334c3d"), "daren": Color("57343b"),
	"zlata": Color("75502f"), "miron": Color("424d59"), "aglaia": Color("663d5f"),
	"tikhon": Color("57604a"), "savva": Color("4f4a48"), "samuil": Color("6b5940"),
	"ruta": Color("63566a"), "vardan": Color("493f35")
}

var person_id: String = ""
var display_name: String = ""
var role: String = ""
var phase: float = 0.0
var hovered: bool = false
var speaking: bool = false
var interactive: bool = true
var name_label: Label
var role_label: Label

func _ready() -> void:
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	clip_contents = false
	pivot_offset = size * 0.5
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	gui_input.connect(_on_gui_input)
	name_label = Label.new()
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.add_theme_stylebox_override("normal", _caption_style())
	name_label.add_theme_font_size_override("font_size", 17)
	name_label.add_theme_color_override("font_color", Color("f7eac0"))
	name_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	name_label.add_theme_constant_override("shadow_offset_x", 2)
	name_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(name_label)
	role_label = Label.new()
	role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	role_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	role_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	role_label.max_lines_visible = 2
	role_label.add_theme_stylebox_override("normal", _caption_style())
	role_label.add_theme_font_size_override("font_size", 12)
	role_label.add_theme_color_override("font_color", Color("d2c79e"))
	role_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
	role_label.add_theme_constant_override("shadow_offset_x", 2)
	role_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(role_label)
	_update_identity()
	_layout_labels()

func configure(id: String, title: String, public_role: String, can_select: bool = true) -> void:
	person_id = id
	display_name = title
	role = public_role
	interactive = can_select
	phase = deg_to_rad(float(person_id.hash() % 360))
	if is_node_ready():
		_update_identity()
		queue_redraw()

func _update_identity() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_ALL if interactive else Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if interactive else Control.CURSOR_ARROW
	name_label.text = display_name
	name_label.visible = interactive
	role_label.text = role
	role_label.visible = interactive and not role.is_empty()

func set_speaking(value: bool) -> void:
	speaking = value

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	phase += delta * (2.2 if speaking else 1.25)
	var breath := sin(phase) * 0.012
	var attention := 1.055 if hovered else 1.0
	scale = Vector2(attention + breath * 0.35, attention + breath)
	rotation = sin(phase * 0.47) * (0.008 if speaking else 0.003)
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		pivot_offset = size * 0.5
		_layout_labels()

func _layout_labels() -> void:
	if name_label == null:
		return
	name_label.position = Vector2(0, size.y - 53)
	name_label.size = Vector2(size.x, 23)
	role_label.position = Vector2(0, size.y - 30)
	role_label.size = Vector2(size.x, 30)

func _caption_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.06, 0.047, 0.94)
	style.set_corner_radius_all(5)
	style.content_margin_left = 5
	style.content_margin_right = 5
	return style

func _draw() -> void:
	if PORTRAIT_CELLS.has(person_id):
		_draw_character_portrait(COURT_PORTRAITS, PORTRAIT_CELLS[person_id], 2)
		return
	if CITY_PORTRAIT_CELLS.has(person_id):
		_draw_character_portrait(CITY_PORTRAITS, CITY_PORTRAIT_CELLS[person_id], 3)
		return
	if LOCATION_PORTRAIT_CELLS.has(person_id):
		_draw_character_portrait(LOCATION_PORTRAITS, LOCATION_PORTRAIT_CELLS[person_id], 1)
		return
	var base := COLORS.get(person_id, Color("405449")) as Color
	var outline := Color("d7bb72") if hovered or has_focus() else Color(0.08, 0.11, 0.09, 0.95)
	var center_x := size.x * 0.5
	var foot_y := size.y - 56.0
	var body_top := size.y * 0.30
	var shoulder := size.x * 0.30
	var sway := sin(phase * 0.8) * size.x * (0.018 if speaking else 0.008)
	# Shadow anchors the animated figure to the location.
	_draw_ellipse_polygon(Vector2(center_x, foot_y + 10), Vector2(size.x * 0.31, 12), Color(0, 0, 0, 0.38))
	# Cloak/body, arms and head are separate shapes so later sprites can replace this node directly.
	var body := PackedVector2Array([
		Vector2(center_x - shoulder + sway, body_top + 20), Vector2(center_x + shoulder + sway, body_top + 20),
		Vector2(center_x + size.x * 0.25 + sway, foot_y), Vector2(center_x - size.x * 0.25 + sway, foot_y)
	])
	draw_colored_polygon(body, base)
	var body_outline := body.duplicate()
	body_outline.append(body[0])
	draw_polyline(body_outline, outline, 3.0, true)
	var arm_l := Vector2(center_x - shoulder + sway, body_top + 36)
	var arm_r := Vector2(center_x + shoulder + sway, body_top + 36)
	var gesture := sin(phase * 1.7) * 8.0 if speaking else 0.0
	var hands_y := lerpf(body_top, foot_y, 0.78)
	draw_line(arm_l, Vector2(center_x - size.x * 0.34 + sway, hands_y - gesture), outline, 10.0, true)
	draw_line(arm_r, Vector2(center_x + size.x * 0.34 + sway, hands_y + gesture), outline, 10.0, true)
	var head := Vector2(center_x + sway, body_top - 12 + sin(phase) * 1.5)
	draw_circle(head, size.x * 0.125, Color("c99f7a"))
	draw_arc(head, size.x * 0.125, 0, TAU, 32, outline, 3.0, true)
	var hair := Color("2b241f") if person_id not in ["radomir", "borin"] else Color("b9b0a1")
	draw_arc(head + Vector2(0, -2), size.x * 0.105, PI, TAU, 20, hair, 8.0, true)
	var blink := absf(sin(phase * 0.73)) > 0.985
	var eye_y := head.y + 2
	for direction in [-1.0, 1.0]:
		var eye := head + Vector2(direction * size.x * 0.042, 2)
		if blink:
			draw_line(eye - Vector2(3, 0), eye + Vector2(3, 0), Color("30251f"), 2.0)
		else:
			draw_circle(Vector2(eye.x, eye_y), 2.2, Color("30251f"))

func _draw_character_portrait(atlas: Texture2D, cell: Vector2i, rows: int) -> void:
	var side := minf(size.x - 18.0, size.y - 20.0)
	if interactive:
		side = minf(side, size.y - 62.0)
	if side <= 0.0:
		return
	var tile := atlas.get_size() / Vector2(3.0, float(rows))
	var inset := Vector2(4, 4)
	var crop := tile - inset * 2.0
	var source_side := minf(crop.x, crop.y)
	var offset := (crop - Vector2.ONE * source_side) * Vector2(0.5, 0.27)
	var source := Rect2(Vector2(cell) * tile + inset + offset, Vector2.ONE * source_side)
	var top := size.y - 61.0 - side if interactive else (size.y - side) * 0.5
	var portrait := Rect2(Vector2((size.x - side) * 0.5, top), Vector2(side, side))
	var frame_color := Color("f0c873") if hovered or has_focus() else Color("aa9664")
	draw_rect(portrait.grow(4.0), Color("15251f"))
	draw_texture_rect_region(atlas, portrait, source)
	draw_rect(portrait.grow(1.0), frame_color, false, 2.0)

func _draw_ellipse_polygon(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(24):
		var angle := TAU * float(index) / 24.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)

func _on_mouse_entered() -> void:
	if interactive:
		hovered = true

func _on_mouse_exited() -> void:
	hovered = false

func _on_gui_input(event: InputEvent) -> void:
	if not interactive:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT
	if clicked or event.is_action_pressed("ui_accept"):
		selected.emit(person_id)
		accept_event()
