class_name PrologueScene
extends Control

signal finished
signal contact_met(person_id: String)
signal burial_finished
signal menu_requested

const SCENES: Array[Dictionary] = [
	{
		"location": "Арден, столица княжества · март 1248 года",
		"title": "Вы — наследник князя",
		"body": "Ваш отец правит Арденским княжеством. Вы его сын и наследник. Отец тяжело болен. Перед рассветом он послал за вами.\n\nВы подходите к его постели. «Сядь ближе. Подай мне книгу со стола. Открой там, где я оставил закладку».",
		"next": "Подать отцу книгу"
	},
	{
		"location": "Арденский замок · рассвет",
		"title": "Запись о зерне",
		"body": "«Зимой я обещал старостам зерно для Долинной области. По книге телеги с мешками прошли по мосту во вторник. Видишь подпись? Эту запись я не подписывал».\n\nОтец даёт вам письмо плотников. «В понедельник они сняли доски, по которым едут телеги. Во вторник мост был закрыт. Отдай письмо Ладе». Лада, ваша сестра, знает, какие деревни ждали зерно.\n\nОтец замолкает. Вы зовёте лекаря, но отец умирает до его прихода. Ваша жена Адела берёт вас под руку. Слуги приносят носилки.",
		"next": "Идти в храм следом за носилками"
	},
	{
		"location": "Храм Ардена · утро того же дня",
		"title": "Прощание семьи",
		"body": "Ваша дочь Милица поправляет одеяло на носилках. Ваш сын Всеволод подходит с деревянным конём. «Дед вырезал мне коня. Хотел вырезать ему гриву. Можно теперь я сам?»\n\nСвященник Лука прикрывает двери, чтобы вы побыли с детьми. Утром у носилок только родные. Службу и погребение ещё предстоит устроить.",
		"next": "Подойти к дверям храма"
	},
	{
		"location": "Храм Ардена · после прощания",
		"title": "Разговоры у дверей",
		"body": "Адела ждёт у дверей. Марек, секретарь отца, принёс весть от старост. Воевода Радомир подошёл доложить о карауле.",
		"hint": "Можно поговорить здесь или сразу вернуться в замок.",
		"next": "Вернуться в замок"
	},
	{
		"location": "Арденский замок · до полудня",
		"title": "Печать Ардена",
		"body": "Марек кладёт княжескую печать перед вами. Теперь вы правите Арденом.\n\n«Лука ждёт, кого позвать на похороны. Лада привела Гаврилу из Долинной области. Он просит прислать зерно из амбаров. Зимнего обоза деревни так и не дождались».",
		"hint": "Откройте «Дела секретаря», чтобы вернуться к решениям. Кнопка «Завершить период» переводит время на треть месяца.",
		"next": "К первым решениям"
	}
]

const CONTACTS: Dictionary = {
	"spouse": {
		"name": "Адела", "role": "Ваша жена",
		"speech": "«Милица поставила дедову чашку к его креслу. Пусть пока там стоит. Когда вернёшься, зайди к детям. Всеволод опять спрашивает, когда дед проснётся»."
	},
	"secretary": {
		"name": "Марек", "role": "Секретарь старого князя",
		"speech": "«Гаврила пришёл к вашему отцу ещё затемно. Я отпустил его до завтра, а он опять у ворот. Говорит, дома ждут ответа про зерно. Можно позвать его к вам в замок?»"
	},
	"radomir": {
		"name": "Радомир", "role": "Воевода, командующий войском",
		"speech": "«Ваш отец хотел сегодня осмотреть новобранцев. Я отправил ребят завтракать. Пока вы здесь, оставлю двух своих у храма. Караул у ворот на месте»."
	}
}

const FUNERAL_PREPARATIONS := {
	"location": "Арденский замок · вечер в день смерти князя",
	"title": "Приготовления к похоронам",
	"body": "Плотники готовят гроб. Настоятель Лука поручает помощнику остаться на ночь у тела и читать молитвы. %s\n\nВаша жена Адела берёт свечу из покоев вашего отца. Ваша дочь Милица хочет сама зажечь её у гроба. «Я побуду с ней», — говорит Адела.",
	"next": "Перейти ко дню похорон"
}

const FUNERAL_INVITATIONS := {
	"modest": "Лука назначает погребение через два дня. На службу зовут родных и старых слуг князя.",
	"solemn": "Марек посылает гонцов к вассалам. Через три дня гроб понесут через площадь, и горожане смогут пойти за ним.",
	"grand": "Марек посылает гонцов в дальние области. Гостям дают пять дней на дорогу. В замке освобождают комнаты."
}

const BURIALS: Dictionary = {
	"modest": {
		"location": "Храм Ардена · два дня спустя",
		"title": "Прощание в кругу семьи",
		"body": "Перед погребением ваш сын Всеволод ставит на гроб деревянного коня, которого вырезал дед. «Я не вырезал гриву. Пусть будет как дедушка оставил». Милица зажигает свечу, Адела придерживает ей рукав.\n\nВо дворе ждут двое вассалов. «Мы понимаем, служба для родных. Можно к могиле после?»",
		"next": "Вернуться в канцелярию"
	},
	"solemn": {
		"location": "Храм Ардена · три дня спустя",
		"title": "Город провожает князя",
		"body": "Возчики с пристани идут за гробом через площадь. Один поднимает шапку, которую уронил ваш сын Всеволод. Мальчик благодарит его так тихо, что слышит только Адела.\n\nПосле погребения к воеводе Радомиру подходит старый вассал. «Помню, как твой князь первым вошёл в воду у переправы. Мы тогда с берега кричали, что его снесёт».",
		"next": "Вернуться в канцелярию"
	},
	"grand": {
		"location": "Храм Ардена · пять дней спустя",
		"title": "Похороны с представителями областей",
		"body": "Долинский староста Гаврила принёс завёрнутую в платок землю из своего села. Лука разрешает ему бросить её в могилу. В храме распорядитель отводит первую скамью старшим вассалам. Адела подзывает детей к себе, и они дослушивают службу стоя.\n\nПосле погребения старшие вассалы идут с вами в замок приносить присягу.",
		"next": "Вернуться в канцелярию"
	}
}

const TEXT_COLOR := Color("f2e8d6")
const MUTED := Color("b8c2b4")
const GOLD := Color("d9bc7d")

var beat_index: int = 0
var saw_bridge_account: bool = false
var history: Dictionary = {}
var contact_buttons: Dictionary = {}
var stage: CinematicStage
var panel: PanelContainer
var title_label: Label
var location_label: Label
var body_label: Label
var hint_label: Label
var contact_list: HBoxContainer
var speaker: Label
var speech: Label
var scroll: ScrollContainer
var menu_button: Button
var back_button: Button
var next_button: Button
var skip_button: Button
var running := false
var selected_contact: String = ""
var burial_plan: String = ""
var showing_preparations := false

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	hide()
	var backing := ColorRect.new()
	backing.color = Color("111a18")
	backing.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backing)
	stage = CinematicStage.new()
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.clip_contents = true
	add_child(stage)
	_create_panel()
	resized.connect(_layout_scene)
	panel.minimum_size_changed.connect(_layout_scene, CONNECT_DEFERRED)
	_layout_scene()

func restart() -> void:
	beat_index = 0
	saw_bridge_account = false
	history.clear()
	selected_contact = ""
	burial_plan = ""
	showing_preparations = false
	running = true
	show()
	_update_beat()

func show_burial(plan_id: String) -> void:
	if running or not BURIALS.has(plan_id):
		return
	burial_plan = plan_id
	showing_preparations = true
	running = true
	show()
	_update_beat()

func advance() -> void:
	if not running:
		return
	if showing_preparations:
		showing_preparations = false
		_update_beat()
		return
	if not burial_plan.is_empty() or beat_index == SCENES.size() - 1:
		_complete()
		return
	beat_index += 1
	_update_beat()

func back() -> void:
	if not running or not burial_plan.is_empty() or beat_index < 1:
		return
	beat_index -= 1
	_update_beat()

func skip() -> void:
	if running:
		_complete()

func dismiss() -> void:
	running = false
	burial_plan = ""
	showing_preparations = false
	hide()

func _complete() -> void:
	var was_burial := not burial_plan.is_empty()
	dismiss()
	if was_burial:
		burial_finished.emit()
	else:
		finished.emit()

func _create_panel() -> void:
	panel = PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = Color("1a2a25")
	box.border_color = Color("66543a")
	box.set_border_width_all(1)
	box.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", box)
	add_child(panel)
	var padding := MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]:
		padding.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(padding)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	padding.add_child(column)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	column.add_child(top_row)
	location_label = _label(15, GOLD)
	location_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	location_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	top_row.add_child(location_label)
	menu_button = _button("Меню")
	menu_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	menu_button.custom_minimum_size = Vector2(68, 32)
	menu_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	menu_button.tooltip_text = "Настройки звука и выход из игры (Esc)"
	menu_button.pressed.connect(func() -> void: menu_requested.emit())
	top_row.add_child(menu_button)
	title_label = _label(31, TEXT_COLOR)
	column.add_child(title_label)
	contact_list = HBoxContainer.new()
	contact_list.add_theme_constant_override("separation", 7)
	column.add_child(contact_list)
	for person_id: String in CONTACTS:
		var contact: Dictionary = CONTACTS[person_id]
		var button := _button(str(contact["name"]))
		button.autowrap_mode = TextServer.AUTOWRAP_OFF
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.tooltip_text = str(contact["role"])
		button.toggle_mode = true
		button.pressed.connect(_meet.bind(person_id))
		contact_list.add_child(button)
		contact_buttons[person_id] = button
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	column.add_child(scroll)
	var reading := VBoxContainer.new()
	reading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reading.add_theme_constant_override("separation", 14)
	scroll.add_child(reading)
	body_label = _label(19, TEXT_COLOR)
	reading.add_child(body_label)
	hint_label = _label(17, GOLD)
	reading.add_child(hint_label)
	speaker = _label(16, GOLD)
	reading.add_child(speaker)
	speech = _label(18, TEXT_COLOR)
	reading.add_child(speech)
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 8)
	column.add_child(navigation)
	back_button = _button("Назад")
	back_button.autowrap_mode = TextServer.AUTOWRAP_OFF
	back_button.custom_minimum_size.x = 94
	back_button.pressed.connect(back)
	navigation.add_child(back_button)
	next_button = _button("", true)
	next_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_button.pressed.connect(advance)
	navigation.add_child(next_button)
	skip_button = _button("Пропустить вступление")
	skip_button.custom_minimum_size.y = 32
	skip_button.flat = true
	skip_button.add_theme_color_override("font_color", MUTED)
	skip_button.pressed.connect(skip)
	column.add_child(skip_button)

func _label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _button(caption: String, prominent: bool = false) -> Button:
	var button := Button.new()
	button.text = caption
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.y = 44
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var button_styles := {
		"normal": Color("33443b"), "hover": Color("40564a"),
		"pressed": Color("625137"), "disabled": Color("25352e")
	}
	if prominent:
		button_styles["normal"] = Color("695233")
		button_styles["hover"] = Color("816641")
		button_styles["pressed"] = Color("54432d")
	for state: String in button_styles:
		var box := StyleBoxFlat.new()
		box.bg_color = button_styles[state]
		box.border_color = Color("786346")
		box.set_border_width_all(1)
		box.set_corner_radius_all(6)
		box.content_margin_left = 10
		box.content_margin_right = 10
		button.add_theme_stylebox_override(state, box)
	button.add_theme_color_override("font_color", TEXT_COLOR)
	return button

func _update_beat() -> void:
	var is_burial := not burial_plan.is_empty()
	var data: Dictionary = SCENES[beat_index]
	var stage_beat := beat_index
	if is_burial:
		data = FUNERAL_PREPARATIONS if showing_preparations else BURIALS[burial_plan]
		stage_beat = 6 if showing_preparations else 5
	elif beat_index == 1:
		saw_bridge_account = true
	location_label.text = str(data["location"])
	title_label.text = str(data["title"])
	body_label.text = str(data["body"])
	if is_burial and showing_preparations:
		body_label.text = body_label.text % FUNERAL_INVITATIONS[burial_plan]
	hint_label.text = str(data.get("hint", ""))
	hint_label.visible = not hint_label.text.is_empty()
	next_button.text = str(data["next"])
	back_button.visible = not is_burial
	back_button.disabled = beat_index == 0 or is_burial
	skip_button.visible = not is_burial
	contact_list.visible = beat_index == 3 and not is_burial
	_update_contact_display()
	stage.begin(stage_beat, burial_plan)
	_layout_scene()
	scroll.set_deferred("scroll_vertical", 0)
	_setup_focus()
	if contact_list.visible:
		(contact_buttons.get(selected_contact, contact_buttons["spouse"]) as Button).grab_focus()
	else:
		next_button.grab_focus()

func _meet(person_id: String) -> void:
	if not running or not burial_plan.is_empty() or beat_index != 3 or not CONTACTS.has(person_id):
		return
	selected_contact = person_id
	if not history.has(person_id):
		history[person_id] = true
		contact_met.emit(person_id)
	_update_contact_display()
	scroll.set_deferred("scroll_vertical", 0)

func _update_contact_display() -> void:
	var active := contact_list.visible and CONTACTS.has(selected_contact)
	speaker.visible = active
	speech.visible = active
	body_label.visible = not active
	hint_label.visible = not active and not hint_label.text.is_empty()
	if active:
		var contact := CONTACTS[selected_contact] as Dictionary
		speaker.text = "%s · %s" % [contact["name"], contact["role"]]
		speech.text = str(contact["speech"])
	for id: String in contact_buttons:
		var button := contact_buttons[id] as Button
		button.set_pressed_no_signal(active and id == selected_contact)
		button.text = str(CONTACTS[id]["name"]) + (" ✓" if history.has(id) else "")

func _setup_focus() -> void:
	var controls: Array[Control] = []
	if contact_list.visible:
		for person_id: String in contact_buttons:
			controls.append(contact_buttons[person_id])
	if not back_button.disabled:
		controls.append(back_button)
	controls.append(next_button)
	if skip_button.visible:
		controls.append(skip_button)
	controls.append(menu_button)
	for index in range(controls.size()):
		var button := controls[index]
		var last := button.get_path_to(controls[posmod(index - 1, controls.size())])
		var next := button.get_path_to(controls[(index + 1) % controls.size()])
		button.focus_previous = last
		button.focus_next = next
		button.focus_neighbor_left = last
		button.focus_neighbor_right = next
		button.focus_neighbor_top = last
		button.focus_neighbor_bottom = next

func _layout_scene() -> void:
	var inset := 18.0
	if size.x >= 880:
		var panel_width := clampf(size.x * 0.40, 365.0, 540.0)
		stage.position = Vector2(inset, inset)
		stage.size = Vector2(maxf(0, size.x - panel_width - inset * 3), maxf(0, size.y - inset * 2))
		panel.position = Vector2(size.x - panel_width - inset, inset)
		panel.size = Vector2(panel_width, stage.size.y)
	else:
		var available_height := maxf(0, size.y - 3.0 * inset)
		var reading_height := panel.get_combined_minimum_size().y + 90.0
		var art_height := clampf(available_height - reading_height, 0, available_height * 0.37)
		stage.position = Vector2(inset, inset)
		stage.size = Vector2(maxf(0, size.x - 2.0 * inset), art_height)
		panel.position = Vector2(inset, stage.get_rect().end.y + (inset if art_height > 0 else 0.0))
		panel.size = Vector2(stage.size.x, maxf(0, size.y - panel.position.y - inset))

func _unhandled_key_input(event: InputEvent) -> void:
	if not running or focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED \
			or not event is InputEventKey or not event.pressed:
		return
	var step := int(maxf(32.0, scroll.size.y - 24.0))
	match event.keycode:
		KEY_PAGEUP: scroll.scroll_vertical -= step
		KEY_PAGEDOWN: scroll.scroll_vertical += step
		KEY_HOME: scroll.scroll_vertical = 0
		KEY_END: scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
		_: return
	get_viewport().set_input_as_handled()


class CinematicStage extends Control:
	const CHAMBER := preload("res://assets/art/fathers_last_night.png")
	const CAPITAL := preload("res://assets/art/arden_capital.png")
	const CHAPEL := preload("res://assets/art/chapel_nave.png")
	var beat: int = 0
	var elapsed: float = 0.0
	var burial: String = ""

	func begin(new_beat: int, plan_id: String) -> void:
		beat = new_beat
		elapsed = 0.0
		burial = plan_id
		queue_redraw()

	func _process(delta: float) -> void:
		if is_visible_in_tree() and elapsed < 16.0:
			elapsed += delta
			queue_redraw()

	func _draw() -> void:
		if size.x < 1 or size.y < 1:
			return
		var view := Rect2(Vector2.ZERO, size)
		match beat:
			0:
				_cover(CHAMBER, 1.04 + minf(elapsed * 0.012, 0.15), Vector2(0.33, 0.50), Color.WHITE)
			1:
				_cover(CHAMBER, 1.12 + minf(elapsed * 0.006, 0.07), Vector2(0.24, 0.56), Color.WHITE)
				draw_rect(view, Color(0.016, 0.022, 0.033, 0.11 + 0.22 * smoothstep(0.10, 2.6, elapsed)))
			2:
				_cover(CHAPEL, 1.14 + 0.09 * smoothstep(0.0, 9.0, elapsed), Vector2(0.51, 0.62), Color("ced3dc"))
			3:
				_cover(CHAPEL, 1.25 - 0.15 * smoothstep(0.0, 7.0, elapsed), Vector2(0.50, 0.21), Color("ede5d8"))
			4:
				_cover(CAPITAL, 1.14 - minf(elapsed * 0.023, 0.14), Vector2(0.45, 0.48), Color.WHITE)
			5:
				var distance := {"modest": 1.22, "solemn": 1.10, "grand": 1.00}
				var zoom := float(distance.get(burial, 1.0)) + 0.09 * smoothstep(0.0, 11.0, elapsed)
				_cover(CHAPEL, zoom, Vector2(0.5, 0.54), Color.WHITE)
				var glow := 0.02 + 0.009 * sin(elapsed * 4.0) + 0.004 * sin(elapsed * 11.0)
				draw_rect(view, Color(0.96, 0.65, 0.29, glow))
			6:
				_cover(CAPITAL, 1.04 + 0.07 * smoothstep(0.0, 11.0, elapsed), Vector2(0.52, 0.55), Color("a0a9bf"))
		var fade := 0.60 * (1.0 - smoothstep(0.0, 0.50, elapsed))
		if fade > 0.0:
			draw_rect(view, Color(0.02, 0.03, 0.03, fade))
		draw_rect(view.grow(-0.5), Color("756b50"), false, 1.0)

	func _cover(texture: Texture2D, zoom: float, focus: Vector2, tint: Color) -> void:
		var source := texture.get_size()
		var factor := maxf(size.x / source.x, size.y / source.y) * zoom
		var rendered := source * factor
		draw_texture_rect(texture, Rect2((size - rendered) * focus, rendered), false, tint)
