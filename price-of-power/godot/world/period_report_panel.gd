extends Control

signal dismiss_requested
signal secretary_requested
signal map_followup_requested
signal archive_step_requested(step: int)

var close_button: Button
var secretary_button: Button
var map_followup_button: Button
var details_button: Button
var panel: PanelContainer
var date_label: Label
var preview_changes: Label
var pager: HBoxContainer
var followup_actions: HBoxContainer
var page_label: Label
var previous_button: Button
var next_button: Button
var scroll: ScrollContainer
var content: VBoxContainer
var _current_report: Dictionary = {}
var _details_open := false
var _showing_archive := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP

	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.018, 0.76)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.gui_input.connect(_on_shade_input)
	add_child(shade)

	panel = PanelContainer.new()
	panel.name = "PeriodReportCard"
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.minimum_size_changed.connect(_layout_panel, CONNECT_DEFERRED)
	add_child(panel)
	var pad := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 20)
	panel.add_child(pad)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	pad.add_child(column)
	var heading := Label.new()
	heading.text = "Итоги периода"
	heading.add_theme_font_size_override("font_size", 25)
	column.add_child(heading)
	date_label = Label.new()
	date_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	date_label.add_theme_color_override("font_color", Color("dbbf83"))
	column.add_child(date_label)
	pager = HBoxContainer.new()
	pager.add_theme_constant_override("separation", 8)
	column.add_child(pager)
	previous_button = _action("PreviousPeriod", "← Раньше", func(): archive_step_requested.emit(-1))
	pager.add_child(previous_button)
	page_label = Label.new()
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	page_label.custom_minimum_size.x = 76
	pager.add_child(page_label)
	next_button = _action("NextPeriod", "Позже →", func(): archive_step_requested.emit(1))
	pager.add_child(next_button)
	column.add_child(HSeparator.new())
	preview_changes = Label.new()
	preview_changes.name = "PeriodReportChangesPreview"
	preview_changes.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	preview_changes.add_theme_color_override("font_color", Color("dbbf83"))
	column.add_child(preview_changes)

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	column.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 8)
	scroll.add_child(content)
	content.minimum_size_changed.connect(_layout_panel, CONNECT_DEFERRED)

	followup_actions = HBoxContainer.new()
	followup_actions.add_theme_constant_override("separation", 8)
	followup_actions.hide()
	column.add_child(followup_actions)
	map_followup_button = _action("PeriodReportMapFollowup", "", func(): map_followup_requested.emit())
	followup_actions.add_child(map_followup_button)
	secretary_button = _action("PeriodReportSecretary", "К делам секретаря", func(): secretary_requested.emit())
	followup_actions.add_child(secretary_button)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	column.add_child(actions)
	details_button = _action("PeriodReportDetails", "Подробнее", _toggle_details)
	actions.add_child(details_button)
	close_button = _action("PeriodReportClose", "Закрыть сводку", func(): dismiss_requested.emit())
	actions.add_child(close_button)
	resized.connect(_layout_panel)
	_layout_panel()

func show_report(report: Dictionary, page: int, total: int, campaign_finished: bool, map_caption: String = "", case_caption: String = "") -> void:
	if report.is_empty():
		return
	_current_report = report
	_details_open = false
	_showing_archive = page < total
	date_label.text = str(report.get("date", ""))
	var previous_date := str(report.get("previous_date", ""))
	date_label.tooltip_text = "До перехода: %s" % previous_date if not previous_date.is_empty() else ""
	pager.visible = total > 1
	page_label.text = "%d / %d" % [page, total]
	previous_button.disabled = page <= 1
	next_button.disabled = page >= total
	map_followup_button.text = map_caption
	map_followup_button.visible = page == total and not map_caption.is_empty()
	secretary_button.visible = page == total and (campaign_finished or not case_caption.is_empty() or bool(report.get("has_secretary_items", false)))
	secretary_button.text = "К делам секретаря" if case_caption.is_empty() else case_caption
	if campaign_finished:
		secretary_button.text = "Читать эпилог"
	followup_actions.visible = map_followup_button.visible or secretary_button.visible
	details_button.visible = ["notes", "changes", "faction_reactions", "decision_results", "followups"].any(func(key: String) -> bool:
		return not (report.get(key, []) as Array).is_empty())
	visible = true
	_render_content()
	_update_focus()
	close_button.grab_focus()

func _toggle_details() -> void:
	_details_open = not _details_open
	_render_content()

func _render_content() -> void:
	for child: Node in content.get_children():
		content.remove_child(child)
		child.queue_free()
	details_button.text = "Свернуть подробности" if _details_open else "Подробнее"
	var notes: Array = _current_report.get("notes", [])
	var changes: Array = _current_report.get("changes", [])
	var reactions: Array = _current_report.get("faction_reactions", [])
	var results: Array = _current_report.get("decision_results", [])
	var followups: Array = _current_report.get("followups", [])
	preview_changes.visible = not _details_open and not changes.is_empty()
	if _details_open:
		_add_changes(changes)
		_add_notes("К чему привели решения", results)
		_add_notes(_followup_heading(), followups)
		if not notes.is_empty():
			var remaining := notes.filter(func(value: Variant) -> bool: return value not in results and value not in followups)
			_add_notes("Донесения и расчёты", remaining)
		if not reactions.is_empty():
			_add_heading("Реакции в княжестве")
			for reaction: Dictionary in reactions:
				_add_note("%s · %s" % [reaction["title"], reaction["reason"]])
	else:
		_render_summary(notes, results, followups)
		var preview := PackedStringArray()
		for change: Dictionary in changes.slice(0, 3):
			preview.append("%s %+d" % [change["label"], int(change["after"]) - int(change["before"])])
		preview_changes.text = "При переходе  ·  " + "  ·  ".join(preview) if not preview.is_empty() else ""
	_layout_panel()
	scroll.set_deferred("scroll_vertical", 0)

func _render_summary(notes: Array, results: Array, followups: Array) -> void:
	if not _current_report.has("highlights"):
		var legacy := _legacy_highlights(notes)
		if legacy.is_empty():
			_add_note("Срочных новостей за этот период нет.")
		else:
			_add_notes("Что произошло", legacy)
		return
	var highlights: Array = _current_report.get("highlights", [])
	var important_results := results.slice(0, 1)
	var important_followups := followups.slice(0, 2)
	var other := highlights.filter(func(value: Variant) -> bool:
		return value not in results and not followups.any(func(tip: Variant) -> bool: return str(tip).begins_with(str(value))))
	other = other.slice(0, 3 - important_results.size() - important_followups.size())
	_add_notes("К чему привели решения", important_results)
	_add_notes(_followup_heading(), important_followups)
	_add_notes("Что произошло", other)
	if content.get_child_count() == 0:
		_add_note("Срочных новостей за этот период нет.")

func _followup_heading() -> String:
	return "Какие дела ждали ответа" if _showing_archive else "Куда дальше"

func _legacy_highlights(notes: Array) -> Array[String]:
	var result: Array[String] = []
	for value in notes:
		var note := str(value)
		if note.begins_with("Месячный расчёт казны"):
			continue
		var headline := note.get_slice(". ", 0)
		if headline.length() > 125:
			headline = headline.left(122).rsplit(" ", true, 1)[0] + "…"
		if not headline.is_empty():
			result.append(headline)
		if result.size() == 3:
			break
	return result

func _add_note(caption: String) -> void:
	var note := Label.new()
	note.text = caption
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(note)

func _add_notes(title: String, notes: Array) -> void:
	if notes.is_empty():
		return
	_add_heading(title)
	for value: Variant in notes:
		_add_note(str(value))

func _add_changes(changes: Array) -> void:
	if changes.is_empty():
		var empty := Label.new()
		empty.text = "При переходе показатели не изменились."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(empty)
		return
	_add_heading("Изменения при переходе")
	var rows := GridContainer.new()
	rows.columns = 2
	rows.add_theme_constant_override("h_separation", 14)
	rows.add_theme_constant_override("v_separation", 5)
	content.add_child(rows)
	for change: Dictionary in changes:
		var label := Label.new()
		label.text = str(change["label"])
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rows.add_child(label)
		var before := int(change["before"])
		var after := int(change["after"])
		var value := Label.new()
		value.text = "%d → %d  (%+d)" % [before, after, after - before]
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rows.add_child(value)

func _add_heading(caption: String) -> void:
	var heading := Label.new()
	heading.text = caption
	heading.add_theme_font_size_override("font_size", 18)
	heading.add_theme_color_override("font_color", Color("dbbf83"))
	content.add_child(heading)

func _action(node_name: String, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.custom_minimum_size.y = 42
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(callback)
	return button

func _update_focus() -> void:
	var focus_order: Array[Button] = []
	for button: Button in [previous_button, next_button, map_followup_button, secretary_button, details_button, close_button]:
		if button.is_visible_in_tree() and not button.disabled:
			focus_order.append(button)
	for index in range(focus_order.size()):
		var button := focus_order[index]
		var previous := button.get_path_to(focus_order[posmod(index - 1, focus_order.size())])
		var next := button.get_path_to(focus_order[(index + 1) % focus_order.size()])
		button.focus_previous = previous
		button.focus_neighbor_left = previous
		button.focus_neighbor_top = previous
		button.focus_next = next
		button.focus_neighbor_right = next
		button.focus_neighbor_bottom = next

func _layout_panel() -> void:
	if not visible:
		return
	var available := (size - Vector2(32.0, 32.0)).max(Vector2.ZERO)
	var height_limit := minf(610.0, available.y) if _details_open else available.y
	var chrome_height := panel.get_combined_minimum_size().y - scroll.get_combined_minimum_size().y
	var text_height := content.get_combined_minimum_size().y + scroll.get_theme_stylebox("panel").get_minimum_size().y
	var wanted_height := ceilf(chrome_height + text_height)
	panel.size = Vector2(minf(640.0, available.x), clampf(wanted_height, minf(250.0, height_limit), height_limit))
	panel.position = (size - panel.size) * 0.5

func _on_shade_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		dismiss_requested.emit()

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("12251e")
	style.border_color = Color("a89058")
	style.set_border_width_all(1)
	style.set_corner_radius_all(13)
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	style.shadow_size = 14
	return style
