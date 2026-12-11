extends Control

signal dismiss_requested

const TOPICS := [
	["Первое дело", "Нажмите «К первым решениям». Марек ждёт распоряжений о похоронах и помощи деревням. Выбор вступит в силу после того, как вы скрепите его печатью. В разговорах за кнопкой «Уточнить детали» находятся дополнительные вопросы."],
	["Карта Ардена", "Чтобы поговорить, выберите на карте место, затем человека. Звезда ✦ отмечает разговор по делу. Местные распоряжения и стройки находятся в «Управлении местом». Карту можно перетаскивать мышью, приближать колесом или кнопками. «Обзор» вернёт исходный вид."],
	["Ход времени", "После первых распоряжений «Завершить период» продвинет время примерно на десять дней. Игра сохранится и откроет сводку. В следующих главах распоряжения и переход к новой неделе находятся в канцелярии. В итогах месяца видны расходы и ход городских работ."],
	["Решения и обещания", "Последняя сводка доступна по кнопке «Итоги периода» под картой. Ранние решения ищите в разделе «Летопись и прочитанные донесения». С октября кнопка «Летопись» открывает прошедшие месяцы. В «Открытых делах» записано, кому ещё причитаются выплата, помощь или ответ."],
	["Деньги и запасы", "Казна принадлежит княжеству. Семейные средства хранятся отдельно. Зерно считают мерами и расходуют на пропитание и помощь. Высокая усталость может помешать князю заниматься делами. Остальные числа откроются по кнопке «Показатели». Изменения за период видны в подробной сводке."],
	["Поле боя", "Кнопка «К полю боя» открывает сражение. Выберите свой отряд на поле и отдайте приказ. После приказа на атаку можно указать подсвеченную цель. Для движения нажмите «Переместить отряд» и выберите подсвеченную клетку. Когда приказы есть у всех, нажмите «Завершить ход»."],
	["Торговля", "На дворе послов выберите «Управление местом», затем государство. Видно, что продают и какие товары готовы купить. Каждый сосед закупает одну партию в месяц. Цены зависят от отношений."]
]

var panel: PanelContainer
var scroll: ScrollContainer
var close_button: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hide()
	mouse_filter = Control.MOUSE_FILTER_STOP

	var shade := ColorRect.new()
	shade.color = Color(0.01, 0.02, 0.018, 0.76)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.gui_input.connect(_on_shade_input)
	add_child(shade)

	panel = PanelContainer.new()
	panel.name = "CampaignHelpCard"
	panel.add_theme_stylebox_override("panel", _panel_style())
	add_child(panel)
	var pad := MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 22)
	panel.add_child(pad)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	pad.add_child(column)
	var title := Label.new()
	title.text = "Как играть"
	title.add_theme_font_size_override("font_size", 25)
	column.add_child(title)
	column.add_child(HSeparator.new())

	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	scroll.focus_mode = Control.FOCUS_ALL
	column.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	scroll.add_child(content)
	for topic: Array in TOPICS:
		var section := VBoxContainer.new()
		section.add_theme_constant_override("separation", 4)
		content.add_child(section)
		var heading := Label.new()
		heading.text = topic[0]
		heading.add_theme_color_override("font_color", Color("dbbf83"))
		heading.add_theme_font_size_override("font_size", 18)
		section.add_child(heading)
		var text := Label.new()
		text.text = topic[1]
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		section.add_child(text)

	close_button = Button.new()
	close_button.name = "CloseCampaignHelp"
	close_button.text = "Закрыть подсказку"
	close_button.custom_minimum_size.y = 42
	close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close_button.pressed.connect(func(): dismiss_requested.emit())
	column.add_child(close_button)
	var scroll_path := close_button.get_path_to(scroll)
	close_button.focus_previous = scroll_path
	close_button.focus_next = scroll_path
	close_button.focus_neighbor_top = scroll_path
	var close_path := scroll.get_path_to(close_button)
	scroll.focus_next = close_path
	scroll.focus_previous = close_path
	resized.connect(_layout_panel)
	_layout_panel()

func open() -> void:
	show()
	scroll.scroll_vertical = 0
	close_button.grab_focus()

func _layout_panel() -> void:
	var target := Vector2(minf(630.0, maxf(0.0, size.x - 32.0)), minf(505.0, maxf(0.0, size.y - 32.0)))
	panel.size = target
	panel.position = (size - target) * 0.5

func _on_shade_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		accept_event()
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
