extends SceneTree

const LOWLAND_RELIEF := preload("res://simulation/lowland_relief.gd")
const WINTER_CONVOY := preload("res://simulation/winter_convoy.gd")
const WITNESS_HOUSEHOLD := preload("res://simulation/witness_household.gd")
const NIGHT_ORDERS := preload("res://simulation/night_orders.gd")
const SEAL_CASE_FILE := preload("res://simulation/seal_case_file.gd")
const AUTUMN_COUNCIL := preload("res://simulation/autumn_council.gd")
const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
const OCTOBER_CHAPTER := preload("res://simulation/october_chapter.gd")
const NOVEMBER_CHAPTER := preload("res://simulation/november_chapter.gd")
const DECEMBER_CHAPTER := preload("res://simulation/december_chapter.gd")
const JANUARY_CHAPTER := preload("res://simulation/january_chapter.gd")
const FEBRUARY_CHAPTER := preload("res://simulation/february_chapter.gd")
const MARCH_CHAPTER := preload("res://simulation/march_chapter.gd")
const APRIL_CHAPTER := preload("res://simulation/april_chapter.gd")
const MAY_CHAPTER := preload("res://simulation/may_chapter.gd")
const JUNE_CHAPTER := preload("res://simulation/june_chapter.gd")
const JULY_CHAPTER := preload("res://simulation/july_chapter.gd")
const AUGUST_CHAPTER := preload("res://simulation/august_chapter.gd")
const SEPTEMBER_1249_CHAPTER := preload("res://simulation/september1249_chapter.gd")
const OCTOBER_1249_CHAPTER := preload("res://simulation/october1249_chapter.gd")
const OCTOBER_RESERVE := preload("res://simulation/october1249_reserve.gd")
const NOVEMBER_1249_CHAPTER := preload("res://simulation/november1249_chapter.gd")
const DECEMBER_1249_CHAPTER := preload("res://simulation/december1249_chapter.gd")
const JANUARY_1250_CHAPTER := preload("res://simulation/january1250_chapter.gd")
const PINNED_MONTHS := ["June", "July", "August", "September1249", "October1249", "November1249", "December1249", "January1250"]

var failures: Array[String] = []
var autosave_path := "user://test_ui_autosave_%d.json" % OS.get_process_id()
var manual_save_path := "user://test_ui_manual_%d.json" % OS.get_process_id()

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(1024, 700)
	var scene := load("res://app/app_root.tscn") as PackedScene
	var app := scene.instantiate()
	app.set("autosave_path", autosave_path)
	app.set("save_path", manual_save_path)
	root.add_child(app)
	await process_frame
	await process_frame
	var first_menu := app.get("pause_overlay") as Control
	var first_start := _find_button(first_menu, "Начать кампанию")
	if first_start == null or not first_start.is_visible_in_tree() or app.get("intro_overlay").visible \
			or not root.get_visible_rect().encloses((app.get("pause_panel") as Control).get_global_rect()) \
			or (app.get("pause_resume_button") as Button).is_visible_in_tree():
		failures.append("Первый запуск должен открыть стартовый экран с одним основным действием")
	else:
		_press_key(KEY_ESCAPE)
		_press_key(KEY_ESCAPE, false)
		if not first_menu.visible:
			failures.append("Escape должен оставлять игрока на стартовом экране")
		_click(first_start.get_global_rect().get_center())
		await process_frame
		await process_frame
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	if not app.get("pause_overlay").visible or app.get("pause_save_button").is_visible_in_tree():
		failures.append("Вступление должно открывать меню по Escape, помечая несохранённый пролог")
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	if app.get("pause_overlay").visible or not app.get("intro_overlay").visible:
		failures.append("Выход из меню должен вернуть к тому же кадру пролога")
	await _check_playable_prologue(app)
	app.call("_close_secretary")
	await process_frame
	await _check_opening_map_interface(app)
	await _check_map_view_controls(app)
	_check_header(app, "при запуске")
	app.call("_show_pause_menu")
	await process_frame
	_check_pause_menu(app)
	_press_key(KEY_TAB)
	var pause_focus := root.gui_get_focus_owner()
	if pause_focus == null or not (app.get("pause_overlay") as Control).is_ancestor_of(pause_focus):
		failures.append("Tab не должен переключать фокус на карту из меню паузы")
	app.call("_hide_pause_menu")
	await process_frame
	app.call("_on_illustrated_building_selected", &"granary")
	await process_frame
	_check_location_scene(app, 1)
	var manage := _find_button(app.get("location_scene"), "Управление местом")
	if manage != null:
		_click(manage.get_global_rect().get_center())
	else:
		failures.append("В амбаре отсутствует кнопка управления")
	await process_frame
	_check_building_panel(app)
	var panel := app.get("building_panel") as Control
	var focus := root.gui_get_focus_owner()
	if focus == null or not panel.is_ancestor_of(focus):
		failures.append("Окно управления должно получать фокус после открытия")
	_click(Vector2(8, 8))
	if panel.visible:
		failures.append("Клик вне управления должен вернуться в локацию")
	if manage != null and not manage.has_focus():
		failures.append("При закрытии управления фокус должен вернуться к кнопке локации")
	await process_frame
	_check_location_scene(app, 1)
	app.call("_close_location_scene")
	await _check_forge_brief(app)
	app.call("_on_illustrated_building_selected", &"market")
	await process_frame
	await _check_location_sizes(app, 3)
	app.call("_close_location_scene")
	await _check_temple_cast_layout(app)
	app.call("_on_illustrated_building_selected", &"castle")
	await process_frame
	await _check_location_sizes(app, 4)
	var location := app.get("location_scene") as Control
	await _check_first_family_conversation(app, location)
	app.call("_open_location_management", "castle")
	await process_frame
	_check_council_cards(app)
	app.call("_appoint_councillor", "steward", "vesna")
	await process_frame
	var council_state: WorldState = app.get("state") as WorldState
	if str(council_state.council.appointments["steward"]) != "vesna":
		failures.append("Назначение из карточки совета должно менять управляющего")
	app.call("_set_castle_section", "people")
	await process_frame
	_check_people_dossier(app)
	app.call("_set_castle_section", "policies")
	await process_frame
	_check_policy_cards(app)
	app.call("_enact_policy", "labor", "protected")
	await process_frame
	if str(council_state.policies.active["labor"]) != "protected":
		failures.append("Изменение правила через карточку должно вступать в силу")
	app.call("_close_building_panel")
	await process_frame
	app.call("_close_location_scene")
	app.call("_on_illustrated_building_selected", &"barracks")
	await process_frame
	_check_location_scene(app, 2)
	app.call("_close_location_scene")
	var state: WorldState = app.get("state") as WorldState
	var advance := app.get("advance_button") as Button
	if advance.is_visible_in_tree():
		failures.append("До подписания первых распоряжений на карте ещё не должно быть перехода периода")
	app.call("_close_secretary")
	var guide := app.get("guide_button") as Button
	await process_frame
	_click(guide.get_global_rect().get_center())
	await process_frame
	if not app.get("secretary_panel").visible or state.calendar.cycle != 1:
		failures.append("Кнопка «К первым решениям» должна открывать канцелярию без смены даты")
	await _check_opening_sequence(app)
	app.call("_close_secretary")
	state = await _check_formal_burial(app, state)
	await _check_opening_family_guide(app, state)
	await process_frame
	if not advance.is_visible_in_tree() or advance.disabled:
		failures.append("Период можно завершить без разговора с Ладой")
	_click(advance.get_global_rect().get_center())
	await process_frame
	var first_task := app.get("tracked_task_button") as Button
	if first_task == null or not first_task.visible or not first_task.text.contains("Начните с Марты"):
		failures.append("После первых распоряжений карта должна вести к одному месту")
	_check_header(app, "после завершения периода")
	await _check_period_report(app, state, advance)
	await _check_city_case_from_map(app, state)
	await _check_map_overview_and_keyboard(app)
	app.call("_open_secretary")
	await process_frame
	_check_header(app, "при открытии протечки амбара")
	_check_secretary_summary(app, 1)
	app.call("_choose_story_event", "granary_roof", "repair")
	await process_frame
	_check_header(app, "после отправки плотников")
	_check_secretary_summary(app, 0)
	await _check_political_brief_from_agenda(app, state)
	await _click_secretary_choice(app.get("secretary_case_body"), app.get("secretary_scroll"), "▸  Летопись")
	_check_story_history(app)
	var story_body := app.get("secretary_case_body") as Control
	var displayed_result := story_body.get_node_or_null("StoryResult") as Label
	if displayed_result == null or displayed_result.text != state.story_timeline.outcome("granary_roof"):
		failures.append("Результат решения должен быть виден внутри открытой канцелярии")
	app.call("_close_secretary")
	app.call("_on_advance_period")
	await process_frame
	_check_header(app, "после следующего периода")
	await _check_period_archive(app, state)
	app.call("_open_secretary")
	await process_frame
	_check_header(app, "при повторном открытии секретаря")
	await _check_seal_dossier(app)
	await _check_campaign_contact(app, state)
	await _check_secretary_result_pacing(app, state)
	await _check_compact_dialogue(location, state)
	await _check_battle_report_shortcut(app, state)
	await _check_battle_clicks(app, state)
	await _check_battle_map_orders(app, state)
	await _check_castle_people_picker(app, state)
	await _check_authority_confirmation(app, state)
	await _check_family_letter_from_secretary(app, state)
	await _check_lowland_route_from_map(app, state)
	await _check_granary_roof_from_marta(app, state)
	await _check_dead_prince_order_from_report(app, state)
	await _check_winter_convoy_from_map(app, state)
	await _check_winter_convoy_from_map(app, state, true)
	await _check_winter_convoy_secretary_fallback(app, state)
	await _check_middle_story_report_routes(app, state)
	await _check_witness_household_from_map(app, state)
	await _check_grain_restitution_in_secretary(app, state)
	await _check_millers_claim_in_secretary(app, state)
	await _check_riverside_recovery(app, state)
	await _check_northern_terms_and_gate(app, state)
	await _check_miron_pledge_followup(app, state)
	await _check_vardan_compensation_followup(app, state)
	await _check_hearing_and_epilogue(app, state)
	await _check_autumn_sealed_grain(app, state)
	await _check_autumn_credit_followup(app, state)
	await _check_autumn_following_week(app, state)
	await _check_october_opening(app, state)
	app.call("_open_secretary")
	await _check_common_desktop_sizes(app)
	await _check_exit_confirmation(app)
	await _check_new_campaign_confirmation(app)
	app.call("_on_illustrated_building_selected", &"castle")
	app.call("_open_character_dialogue", "spouse")
	app.call("_start_new_campaign")
	if location.visible or location.get("dialogue_layer").visible or app.get("modal_shade").visible:
		failures.append("Новая кампания должна закрывать окна и разговоры предыдущей")
	await _check_skipped_prologue_evidence(app)
	app.queue_free()
	await process_frame
	_clear_campaign_test_records()
	await _check_startup_save_slots(scene)
	_clear_campaign_test_records()
	if failures.is_empty():
		print("PASS UI: current period, city choices, battle input, modal focus and desktop scaling")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _check_startup_save_slots(scene: PackedScene) -> void:
	var manual := WorldState.new()
	manual.guide.prologue_seen = true
	manual.guide.intro_seen = true
	manual.opening_decision.choose_funeral("modest")
	manual.opening_decision.choose_grain("partial")
	manual.opening_decision.choose_funding("state")
	manual.opening_decision.resolve(manual)
	manual.state_treasury = 61
	var automatic := WorldState.from_data(manual.to_data())
	automatic.advance_period()
	automatic.dismiss_period_report()
	automatic.state_treasury = 29
	var manual_error := CampaignSaveService.save_campaign(manual, manual_save_path)
	await process_frame
	var auto_error := CampaignSaveService.save_campaign(automatic, autosave_path)
	if manual_error != OK or auto_error != OK:
		failures.append("Для проверки запуска нужны ручной и автоматический слоты")
		return
	var app := _instantiate_save_test_app(scene)
	await process_frame
	await process_frame
	var overlay := app.get("pause_overlay") as Control
	var panel := app.get("pause_panel") as Control
	var startup_resume := _find_button(overlay, "Продолжить кампанию")
	if startup_resume == null or not startup_resume.is_visible_in_tree() or app.get("intro_overlay").visible \
		or not root.get_visible_rect().encloses(panel.get_global_rect()):
		failures.append("Второй запуск должен показать меню продолжения целиком, до открытия пролога")
		app.queue_free()
		await process_frame
		return
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	if not overlay.visible:
		failures.append("Escape на стартовом экране не должен запускать новую кампанию")
	_press_key(KEY_ENTER)
	_press_key(KEY_ENTER, false)
	await process_frame
	if overlay.visible or not _matches_loaded_campaign(app, automatic) or app.get("intro_overlay").visible:
		failures.append("Продолжение с клавиатуры на старте должно открыть самое новое сохранение")

	for slot: Array in [["Ручное сохранение", manual], ["Автосохранение", automatic]]:
		_press_key(KEY_ESCAPE)
		_press_key(KEY_ESCAPE, false)
		await process_frame
		var load_menu := _find_button(overlay, "Загрузить сохранение")
		if load_menu == null or not load_menu.is_visible_in_tree():
			failures.append("После загрузки в меню паузы должен быть доступен выбор сохранения")
			break
		_click(load_menu.get_global_rect().get_center())
		await process_frame
		await process_frame
		var slots := app.get("pause_slots") as Control
		var manual_button := _find_button(slots, "Ручное сохранение")
		var auto_button := _find_button(slots, "Автосохранение")
		if manual_button == null or auto_button == null:
			failures.append("Выбор сохранения должен показывать два отдельных слота")
			break
		if not manual_button.text.contains(manual.calendar.display_date()) or manual_button.text.contains("· последнее") \
			or not auto_button.text.contains(automatic.calendar.display_date()) or not auto_button.text.contains("· последнее"):
			failures.append("Слоты должны показывать свою дату и отмечать только самый свежий")
		var chosen := _find_button(slots, slot[0])
		_click(chosen.get_global_rect().get_center())
		await process_frame
		var confirm := slots.get_node_or_null("SaveConfirmLoad") as Button
		if confirm != null:
			_click(confirm.get_global_rect().get_center())
			await process_frame
		if overlay.visible or not _matches_loaded_campaign(app, slot[1]):
			failures.append("Явный выбор «%s» должен загружать именно этот слот" % slot[0])
	await _check_fork_from_saved_campaign(app, manual)
	app.queue_free()
	await process_frame

	DirAccess.remove_absolute(ProjectSettings.globalize_path(manual_save_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(manual_save_path + CampaignSaveService.BACKUP_SUFFIX))
	app = _instantiate_save_test_app(scene)
	await process_frame
	await process_frame
	overlay = app.get("pause_overlay") as Control
	var load_menu := _find_button(overlay, "Загрузить сохранение")
	if load_menu != null and load_menu.is_visible_in_tree():
		_click(load_menu.get_global_rect().get_center())
		await process_frame
		var picker := (app.get("pause_slots") as Control).get_node_or_null("SaveCampaignPicker") as OptionButton
		if picker != null:
			var first := picker.get_item_index(1)
			picker.select(first)
			picker.item_selected.emit(first)
			await process_frame
		var manual_button := _find_button(app.get("pause_slots"), "Ручное сохранение")
		if manual_button == null or not manual_button.is_visible_in_tree() or not manual_button.disabled:
			failures.append("При отсутствии ручной записи слот должен быть видим, но недоступен")
		_press_key(KEY_ESCAPE)
		_press_key(KEY_ESCAPE, false)
		await process_frame
	var new_button := _find_button(overlay, "Новая кампания")
	if new_button == null or not new_button.is_visible_in_tree():
		failures.append("Со стартового экрана нужно уметь открыть новую кампанию")
	else:
		var prior := FileAccess.get_file_as_bytes(autosave_path)
		_click(new_button.get_global_rect().get_center())
		await process_frame
		var preserved := CampaignSaveService.load_campaign(autosave_path)
		if overlay.visible or not app.get("intro_overlay").visible or (app.get("state") as WorldState).guide.prologue_seen \
			or preserved == null or preserved.calendar.cycle != automatic.calendar.cycle \
			or preserved.state_treasury != automatic.state_treasury:
			failures.append("Новая кампания должна открывать пролог и оставлять прежнее автосохранение")
		var intro := app.get("intro_overlay") as Control
		var skip := intro.get("skip_button") as Button
		_click(skip.get_global_rect().get_center())
		await process_frame
		var body := app.get("secretary_case_body") as Control
		var scroll := app.get("secretary_scroll") as ScrollContainer
		await _click_secretary_choice(body, scroll, "Провести похороны в кругу семьи")
		await _click_secretary_choice(body, scroll, "Отправить восемь мер")
		await _click_secretary_choice(body, scroll, "Государственная казна")
		var seal := app.get("resolve_opening_button") as Button
		_click(seal.get_global_rect().get_center())
		await process_frame
		var paths := CampaignSaveService.campaign_paths(manual_save_path, autosave_path, int(app.get("campaign_id")))
		var new_record := CampaignSaveService.load_campaign(paths["auto"])
		if int(app.get("campaign_id")) <= 1 or new_record == null or not new_record.facts.get("opening_burial_pending", false) \
			or FileAccess.get_file_as_bytes(autosave_path) != prior:
			failures.append("После подписи новая кампания должна записаться отдельно, сохраняя исходный файл побайтно")
	app.queue_free()
	await process_frame

func _check_fork_from_saved_campaign(app: Node, expected: WorldState) -> void:
	var before := FileAccess.get_file_as_bytes(autosave_path)
	var active := app.get("state") as WorldState
	active.state_treasury += 7
	var slots := app.get("pause_slots") as Control
	app.call("_show_load_slots")
	await process_frame
	var manual := slots.get_node("SaveRecordManual") as Button
	_click(manual.get_global_rect().get_center())
	await process_frame
	var cancel := slots.get_node_or_null("SaveCancelLoad") as Button
	if cancel == null or not cancel.has_focus():
		failures.append("Более ранняя запись должна открыть подтверждение с фокусом на отмене")
		return
	var warning := app.get("pause_hint") as Label
	if not warning.is_visible_in_tree() or not warning.text.contains("несохранённые решения"):
		failures.append("Подтверждение загрузки должно показывать последствия для несохранённых решений")
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	if app.get("state") != active or int(app.get("campaign_id")) != 1:
		failures.append("Отмена загрузки должна оставить текущую кампанию и её несохранённые решения")
	manual = slots.get_node("SaveRecordManual") as Button
	_click(manual.get_global_rect().get_center())
	await process_frame
	var fork := slots.get_node_or_null("SaveForkCampaign") as Button
	if fork == null:
		failures.append("Для ранней записи должна быть доступна отдельная ветка")
		return
	_click(fork.get_global_rect().get_center())
	await process_frame
	var id := int(app.get("campaign_id"))
	var paths := CampaignSaveService.campaign_paths(manual_save_path, autosave_path, id)
	var copy := CampaignSaveService.load_campaign(paths["manual"])
	if id != 2 or copy == null or copy.state_treasury != expected.state_treasury \
		or FileAccess.get_file_as_bytes(autosave_path) != before:
		failures.append("Ветка должна создать отдельную рабочую запись и оставить последнюю исходную запись")

func _clear_campaign_test_records() -> void:
	for id: int in CampaignSaveService.campaign_ids(manual_save_path, autosave_path):
		for path: String in CampaignSaveService.campaign_paths(manual_save_path, autosave_path, id).values():
			for suffix: String in ["", CampaignSaveService.BACKUP_SUFFIX]:
				if FileAccess.file_exists(path + suffix):
					DirAccess.remove_absolute(ProjectSettings.globalize_path(path + suffix))

func _instantiate_save_test_app(scene: PackedScene) -> Node:
	var app := scene.instantiate()
	app.set("autosave_path", autosave_path)
	app.set("save_path", manual_save_path)
	root.add_child(app)
	return app

func _matches_loaded_campaign(app: Node, expected: WorldState) -> bool:
	var loaded := app.get("state") as WorldState
	return loaded.calendar.cycle == expected.calendar.cycle and loaded.state_treasury == expected.state_treasury

func _check_skipped_prologue_evidence(app: Node) -> void:
	root.size = Vector2i(1024, 700)
	await process_frame
	await process_frame
	var intro := app.get("intro_overlay") as Control
	var fresh := app.get("state") as WorldState
	var state_funds := fresh.state_treasury
	var family_funds := fresh.family_treasury
	var grain := int(fresh.resources["grain"])
	var skip := intro.get("skip_button") as Button
	_click(skip.get_global_rect().get_center())
	await process_frame
	_check_fresh_opening_wizard(app)
	if bool(fresh.facts.get("father_warned_of_traitor", false)) or fresh.state_treasury != state_funds \
		or fresh.family_treasury != family_funds or int(fresh.resources["grain"]) != grain:
		failures.append("Пропуск до чтения книги не должен выдавать её сведения или списывать средства")
	app.call("_start_new_campaign")
	await process_frame
	var next := intro.get("next_button") as Button
	_click(next.get_global_rect().get_center())
	await process_frame
	var back := intro.get("back_button") as Button
	_click(back.get_global_rect().get_center())
	await process_frame
	if int(intro.get("beat_index")) != 0:
		failures.append("Назад из записи о зерне должен возвращать к первому кадру, не стирать уже прочитанное")
	_click(skip.get_global_rect().get_center())
	await process_frame
	var after_back := app.get("state") as WorldState
	_check_fresh_opening_wizard(app)
	if not bool(after_back.facts.get("father_warned_of_traitor", false)):
		failures.append("Прочитанная запись отца должна оставаться известной после Назад и пропуска вступления")
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	await _click_secretary_choice(body, scroll, "Провести похороны в кругу семьи")
	await _click_secretary_choice(body, scroll, "Отправить восемь мер")
	await _click_secretary_choice(body, scroll, "Личные средства семьи")
	if after_back.state_treasury != state_funds or after_back.family_treasury != family_funds \
		or int(after_back.resources["grain"]) != grain:
		failures.append("Выбор семейной оплаты в новом деле также не должен списывать расходы до печати")
	var seal := app.get("resolve_opening_button") as Button
	_click(seal.get_global_rect().get_center())
	await process_frame
	if not intro.visible or intro.get("burial_plan") != "modest":
		failures.append("После семейной оплаты нужно показать именно выбранные скромные похороны")
	else:
		for phase in range(2):
			_click(next.get_global_rect().get_center())
			await process_frame
		if intro.visible or not bool(after_back.facts.get("burial_seen", false)) \
			or str(app.get("secretary_page")) != "opening_receipt" \
			or _find_button(body, "Поговорить с Аделой") == null:
			failures.append("Семейная оплата должна после похорон предлагать прямой разговор с Аделой")
		if after_back.state_treasury != state_funds or after_back.family_treasury != family_funds - 4 \
			or int(after_back.resources["grain"]) != grain - 8:
			failures.append("Скромные похороны из семейных средств должны один раз списывать четыре монеты семьи и восемь мер амбара")
		await _click_secretary_choice(body, scroll, "К карте Ардена")
		if app.get("secretary_panel").visible or intro.visible or after_back.calendar.cycle != 1:
			failures.append("Кнопка квитанции «К карте Ардена» должна выходить на карту без пропуска периода")
	app.call("_close_secretary")

func _check_opening_map_interface(app: Node) -> void:
	var guide := app.get("guide_button") as Button
	if guide == null or not guide.is_visible_in_tree() or guide.text != "К первым решениям" \
		or not str(app.get("objectives_label").text).to_lower().contains("похорон"):
		failures.append("После вступления подсказка и кнопка должны вести к первым решениям")
	var resource_button := app.get("resources_button") as Button
	var resource_details := app.get("resource_details") as Control
	var resource_label := app.get("resource_label") as Label
	if resource_details.is_visible_in_tree() or not resource_label.text.contains("Казна") or not resource_label.text.contains("Зерно"):
		failures.append("На карте сперва должны быть видны главные запасы, дополнительные показатели свёрнуты")
	_click(resource_button.get_global_rect().get_center())
	await process_frame
	if not resource_details.is_visible_in_tree():
		failures.append("Кнопка «Показатели» должна раскрывать остальные числа")
	_click(resource_button.get_global_rect().get_center())
	await process_frame
	if resource_details.is_visible_in_tree():
		failures.append("Показатели должны сворачиваться повторным нажатием")
	var help_button := app.get("help_button") as Button
	var help := app.get("campaign_help") as Control
	_click(help_button.get_global_rect().get_center())
	await process_frame
	var help_card := help.get("panel") as Control
	var help_scroll := help.get("scroll") as ScrollContainer
	if not help.visible or not root.get_visible_rect().encloses(help_card.get_global_rect()) or help_scroll.get_h_scroll_bar().visible:
		failures.append("Кнопка «Как играть» должна открывать справку целиком и без горизонтальной прокрутки")
	var normal_scale := root.content_scale_size
	var normal_size := root.size
	root.content_scale_size = Vector2i.ZERO
	root.size = Vector2i(720, 440)
	await process_frame
	await process_frame
	var help_close := help.get("close_button") as Button
	if not root.get_visible_rect().encloses(help_card.get_global_rect()) or not help_card.get_global_rect().encloses(help_close.get_global_rect()) \
		or help_scroll.get_h_scroll_bar().visible:
		failures.append("Справка и её кнопка закрытия должны помещаться и при размере 720×440")
	root.content_scale_size = normal_scale
	root.size = normal_size
	await process_frame
	_press_key(KEY_ESCAPE)
	await process_frame
	if help.visible or root.gui_get_focus_owner() != help_button or app.get("pause_overlay").visible:
		failures.append("Escape должен закрывать справку и возвращать фокус к кнопке на карте")

func _check_period_report(app: Node, state: WorldState, advance: Button) -> void:
	var overlay := app.get("period_report_panel") as Control
	var card := overlay.get("panel") as Control
	if not overlay.visible or not root.get_visible_rect().encloses(card.get_global_rect()):
		failures.append("Сводка должна открываться после перехода и помещаться целиком")
		return
	var contacts_row := overlay.get("followup_actions") as Control
	var marta_action := overlay.get("map_followup_button") as Button
	var details_action := overlay.get("details_button") as Button
	if not contacts_row.visible or marta_action.size.x < 230.0 or marta_action.size.y > 68.0 \
		or contacts_row.get_global_rect().end.y >= details_action.get_global_rect().position.y \
		or not card.get_global_rect().encloses(details_action.get_global_rect()):
		failures.append("Длинные переходы из сводки должны занимать отдельную строку без столбика коротких переносов")
	if state.period_report.get("cycle") != 2 or not str(state.period_report.get("notes")).contains("Вода в старом амбаре"):
		failures.append("Сводка должна показывать новый период и открывшееся дело")
	var highlights: Array = state.period_report.get("highlights", [])
	var compact: Array[String] = []
	_collect_visible_label_text(overlay, compact)
	if highlights.is_empty() or highlights.size() > 3 or not str(compact).contains(str(highlights[0])):
		failures.append("В сводке должны оставаться только главные события перехода")
	var report_scroll := overlay.get("scroll") as ScrollContainer
	var report_body := overlay.get("content") as VBoxContainer
	var last_line := report_body.get_child(-1) as Control
	var body_bottom := report_scroll.get_global_rect().end.y - report_scroll.get_theme_stylebox("panel").get_margin(SIDE_BOTTOM)
	if last_line.get_global_rect().end.y > body_bottom + 1.0 or report_scroll.get_v_scroll_bar().is_visible_in_tree():
		failures.append("Краткая сводка должна целиком показывать последнюю строку с переносами")
	if str(compact).contains("Изменения при переходе"):
		failures.append("Таблица показателей должна быть скрыта в краткой сводке")
	if await _expand_period_details(overlay):
		var details: Array[String] = []
		_collect_visible_label_text(overlay, details)
		if not str(details).contains("Изменения при переходе"):
			failures.append("Подробности должны открывать фактические изменения показателей")
		var detail_button := overlay.get("details_button") as Button
		_click(detail_button.get_global_rect().get_center())
		await process_frame
		details.clear()
		_collect_visible_label_text(overlay, details)
		if str(details).contains("Изменения при переходе"):
			failures.append("Повторное нажатие должно сворачивать подробности")
	_click(advance.get_global_rect().get_center())
	if state.calendar.cycle != 2:
		failures.append("Клик из открытой сводки не должен повторно завершать период")
	if overlay.visible:
		_press_key(KEY_ESCAPE)
	await process_frame
	var reopen := app.get("period_report_button") as Button
	_click(reopen.get_global_rect().get_center())
	await process_frame
	var marta := overlay.get("map_followup_button") as Button
	if not marta.is_visible_in_tree() or marta.text != "Обсудить зерно для дальних деревень":
		failures.append("Сводка должна вести к Марте, если дальние деревни остались без зерна")
	else:
		_click(marta.get_global_rect().get_center())
		await process_frame
		var location := app.get("location_scene") as Control
		if overlay.visible or not location.visible or location.get("active_person") != "granary_keeper" \
			or location.get("active_case_id") != LOWLAND_RELIEF.CASE_ID:
			failures.append("Ссылка к Марте должна открывать нужный разговор о зерне")
		app.call("_close_location_scene")
		_click(reopen.get_global_rect().get_center())
		await process_frame
	var secretary := overlay.get("secretary_button") as Button
	if not secretary.is_visible_in_tree() or secretary.text != "К делу о протечке":
		failures.append("Сводка должна предлагать открыть дело о протечке")
	_click(secretary.get_global_rect().get_center())
	await process_frame
	var roof_location := app.get("location_scene") as Control
	if overlay.visible or not roof_location.visible or roof_location.get("location_id") != "granary" \
		or roof_location.get("active_person") != "granary_keeper" or roof_location.get("active_case_id") != "granary_roof" \
		or not roof_location.get("dialogue_layer").visible \
		or _find_button(roof_location.get("dialogue_options"), "Вынести старые накладные") == null:
		failures.append("Кнопка «К делу о протечке» должна открывать разговор с Мартой именно о крыше, отдельно от доставки зерна")
	if state.story_timeline.resolved.has("granary_roof"):
		failures.append("Переход из сводки к Марте не должен выбирать способ спасения мешков и накладных")
	app.call("_close_location_scene")

func _check_playable_prologue(app: Node) -> void:
	var intro := app.get("intro_overlay") as Control
	var stage := intro.get("stage") as Control
	var next := intro.get("next_button") as Button
	var body := intro.get("body_label") as Label
	var title := intro.get("title_label") as Label
	var place := intro.get("location_label") as Label
	var scroll := intro.get("scroll") as ScrollContainer
	var began := float(stage.get("elapsed"))
	await create_timer(0.12).timeout
	if float(stage.get("elapsed")) <= began:
		failures.append("Графическая сцена вступления должна двигаться")
	var opening := body.text.to_lower()
	if title.text != "Вы — наследник князя" or not place.text.contains("Арден, столица княжества") \
		or not opening.contains("ваш отец правит арденским княжеством") or not opening.contains("тяжело болен") \
		or not opening.contains("послал за вами"):
		failures.append("На первом экране должно быть ясно, кем играет человек, кто его отец и зачем они встретились")
	for beat in range(1, 4):
		_click(next.get_global_rect().get_center())
		await process_frame
		var narration := body.text.to_lower()
		if beat == 1:
			if not narration.contains("я обещал старостам зерно") or not narration.contains("эту запись я не подписывал") \
				or not narration.contains("в понедельник") or not narration.contains("во вторник") \
				or not narration.contains("сняли доски, по которым едут телеги") or not narration.contains("телеги с мешками"):
				failures.append("Отец должен объяснить, что везли деревням, почему мост был закрыт и что не так с записью о доставке")
			var lada_named := narration.contains("лада") or narration.contains("ладе")
			var lada_role := narration.contains("ваша сестра") or narration.contains("вашей сестре")
			if not narration.contains("ваша жена адела") or not lada_named or not lada_role:
				failures.append("При первом упоминании Аделы и Лады вступление должно объяснить их родство с князем")
			if not narration.contains("отец умирает") or not narration.contains("носилк") or next.text != "Идти в храм следом за носилками":
				failures.append("В покоях должна быть ясно показана смерть отца и перенос тела в храм")
		elif beat == 2:
			if title.text != "Прощание семьи":
				failures.append("Семейное прощание должно быть отдельной сценой до похорон")
			if not narration.contains("ваша дочь милица") or not narration.contains("ваш сын всеволод") or not narration.contains("священник лука"):
				failures.append("Сцена в храме должна сразу представить детей князя и священника")
			if not narration.contains("деревянным конём") or not narration.contains("вырезать ему гриву"):
				failures.append("Должно быть ясно, что дед начал вырезать деревянного коня, а Всеволод хочет закончить ему гриву")
		if scroll.get_h_scroll_bar().visible or body.size.x > scroll.size.x \
			or scroll.get_global_rect().intersects(next.get_global_rect()) \
			or not root.get_visible_rect().encloses(next.get_global_rect()):
			failures.append("Текст вступления должен читаться по ширине, а кнопка продолжения оставаться доступной")
	var contacts: Dictionary = intro.get("contact_buttons")
	var marek := contacts.get("secretary") as Button
	if marek == null or not marek.is_visible_in_tree():
		failures.append("У входа в храм должна быть возможность поговорить с Мареком")
	else:
		_click(marek.get_global_rect().get_center())
		await process_frame
		var state := app.get("state") as WorldState
		if not state.facts.get("prologue_met_secretary", false):
			failures.append("Знакомство в храме должно оставаться фактом кампании")
	_click(next.get_global_rect().get_center())
	await process_frame
	var hint := intro.get("hint_label") as Label
	if not body.text.contains("Теперь вы правите Арденом") or not hint.text.contains("Дела секретаря") \
		or not hint.text.contains("Завершить период") or not hint.text.contains("треть месяца") or next.text != "К первым решениям":
		failures.append("Перед картой вступление должно объяснить переход власти, первые действия и длительность хода")
	_click(next.get_global_rect().get_center())
	await process_frame
	if intro.visible:
		failures.append("Последняя сцена должна открывать первые решения без оставшегося вступления")
		intro.call("skip")
	_check_fresh_opening_wizard(app)
	if not bool((app.get("state") as WorldState).facts.get("father_warned_of_traitor", false)):
		failures.append("После прочитанной записи о зерне её сведения должны сохраняться при переходе к первым решениям")

func _check_fresh_opening_wizard(app: Node) -> void:
	var state := app.get("state") as WorldState
	var body := app.get("secretary_case_body") as Control
	var introduction := app.get("secretary_introduction") as Label
	if not app.get("secretary_panel").visible or app.get("intro_overlay").visible \
		or state.opening_decision.status == OpeningDecision.Status.RESOLVED or not state.opening_decision.funeral_plan.is_empty() \
		or int(app.get("opening_step")) != 0 or not introduction.text.contains("Похороны"):
		failures.append("После завершения или пропуска вступления должен сразу открываться неподписанный первый шаг о похоронах")
	if _find_button(body, "Похороны с шествием через Арден") == null \
		or _find_button(body, "Отправить восемь мер") != null or _find_button(body, "Личные средства семьи") != null:
		failures.append("Первый шаг должен предлагать только похороны, без преждевременного выбора помощи и оплаты")
	if not root.get_visible_rect().encloses((app.get("secretary_panel") as Control).get_global_rect()) \
		or (app.get("secretary_scroll") as ScrollContainer).get_h_scroll_bar().visible:
		failures.append("Первый шаг должен помещаться в поддерживаемом окне без прокрутки вправо")

func _check_map_view_controls(app: Node) -> void:
	var city := app.get("illustrated_map") as Control
	var controls := city.get_node("MapViewControls") as Control
	var plus := _find_button(controls, "+")
	var minus := _find_button(controls, "−")
	var overview := _find_button(controls, "Обзор")
	if plus == null or minus == null or overview == null or not city.get_global_rect().encloses(controls.get_global_rect()):
		failures.append("Масштаб и обзор должны быть доступны на самой карте")
		return
	var view := city.get("map_root") as Control
	var base := view.scale
	_click(plus.get_global_rect().get_center())
	await process_frame
	if view.scale.x <= base.x or minus.disabled:
		failures.append("Приближение с карты должно увеличить масштаб и открыть отдаление")
	_click(minus.get_global_rect().get_center())
	await process_frame
	if not view.scale.is_equal_approx(base):
		failures.append("Равное увеличение и уменьшение должны вернуть исходный масштаб")
	_click(plus.get_global_rect().get_center())
	await process_frame
	_click(overview.get_global_rect().get_center())
	await process_frame
	if not view.scale.is_equal_approx(base) or not view.get_global_rect().encloses(city.get_global_rect()):
		failures.append("Обзор должен восстановить начальный масштаб, сохранив карту до краёв окна")

func _check_opening_sequence(app: Node) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var state := app.get("state") as WorldState
	var funds_before := state.state_treasury
	var family_before := state.family_treasury
	var grain_before := int(state.resources["grain"])
	if _find_button(body, "Отправить восемь мер") != null or _find_button(body, "Личные средства семьи") != null:
		failures.append("Сначала надо показывать только похороны")
	var funeral := _find_button(body, "Похороны с шествием через Арден")
	if funeral == null or not funeral.text.contains("10 монет"):
		failures.append("Цена похорон должна быть видна на самом варианте")
	await _click_secretary_choice(body, scroll, "Похороны с шествием через Арден")
	if _find_button(body, "Личные средства семьи") != null or _find_button(body, "Большое прощание") != null:
		failures.append("Во втором шаге должны остаться только варианты помощи")
	var before_question := state.to_data()
	await _click_secretary_choice(body, scroll, "Спросить Гаврилу о зимнем обозе")
	var reply := body.get_node_or_null("OpeningGrainQuestionReply") as Label
	if reply == null or not reply.is_visible_in_tree() or not reply.text.to_lower().contains("мост"):
		failures.append("Гаврила должен пояснить, что случилось с зимним обозом у моста")
	if state.to_data() != before_question:
		failures.append("Уточнение у Гаврилы не должно выбирать помощь, тратить ресурсы или менять положение дел")
	await _click_secretary_choice(body, scroll, "Свернуть ответ Гаврилы")
	reply = body.get_node_or_null("OpeningGrainQuestionReply") as Label
	if (reply != null and reply.is_visible_in_tree()) or _find_button(body, "Спросить Гаврилу о зимнем обозе") == null:
		failures.append("Ответ Гаврилы должен сворачиваться той же кнопкой")
	if state.to_data() != before_question:
		failures.append("Сворачивание ответа Гаврилы не должно менять решения")
	var grain := _find_button(body, "Отправить восемь мер")
	if grain == null or not grain.text.contains("8 мер зерна"):
		failures.append("Выдача зерна должна показывать точный объём на варианте")
	await _click_secretary_choice(body, scroll, "Отправить восемь мер")
	await _click_secretary_choice(body, scroll, "← Назад к предыдущему шагу")
	await _click_secretary_choice(body, scroll, "Продолжить с выбранным решением")
	if _find_button(body, "Личные средства семьи") == null or not app.get("resolve_opening_button").visible:
		failures.append("Последний шаг должен показать оплату и подпись")
	var state_payment := _find_button(body, "Государственная казна")
	var family_payment := _find_button(body, "Личные средства семьи")
	if state_payment == null or family_payment == null \
		or not state_payment.text.contains(str(funds_before)) or not family_payment.text.contains(str(family_before)):
		failures.append("На последнем шаге должны быть явно различимы государственный и семейный источник с их остатками")
	await _click_secretary_choice(body, scroll, "Личные средства семьи")
	if state.opening_decision.funding_source != "family":
		failures.append("Нажатие на семейные деньги должно выбирать именно семейный источник")
	await _click_secretary_choice(body, scroll, "Государственная казна")
	if state.opening_decision.funding_source != "state" or state.state_treasury != funds_before \
		or state.family_treasury != family_before or int(state.resources["grain"]) != grain_before:
		failures.append("Переходы шагов и выбор источника не должны списывать монеты или зерно до подписи")

func _check_formal_burial(app: Node, state: WorldState) -> WorldState:
	var opening_cycle := state.calendar.cycle
	var map_date := app.get("date_label") as Label
	var opening_date := map_date.text
	var funds_before := state.state_treasury
	var family_before := state.family_treasury
	var grain_before := int(state.resources["grain"])
	var required_gold := state.opening_decision.required_gold()
	var required_grain := state.opening_decision.required_grain()
	var evidence_before := bool(state.facts.get("father_warned_of_traitor", false))
	app.call("_open_secretary")
	await process_frame
	var seal := app.get("resolve_opening_button") as Button
	_click(seal.get_global_rect().get_center())
	await process_frame
	var intro := app.get("intro_overlay") as Control
	if state.opening_decision.status != OpeningDecision.Status.RESOLVED or not intro.visible or intro.get("burial_plan") != "solemn":
		failures.append("Только подпись должна открывать приготовления к выбранным княжеским похоронам")
	else:
		var pending_save := CampaignSaveService.load_campaign(autosave_path)
		if not bool(state.facts.get("opening_burial_pending", false)) or pending_save == null \
			or not bool(pending_save.facts.get("opening_burial_pending", false)) or bool(pending_save.facts.get("burial_seen", false)):
			failures.append("Подпись должна немедленно сохранять ещё не состоявшиеся похороны как pending")
		app.call("_on_load")
		await process_frame
		state = app.get("state") as WorldState
		if not intro.visible or not intro.get("showing_preparations") or intro.get("burial_plan") != "solemn" \
			or not bool(state.facts.get("opening_burial_pending", false)) or bool(state.facts.get("burial_seen", false)):
			failures.append("Загрузка подписанного дела должна возобновлять приготовления, не завершать и не пропускать похороны")
		if state.state_treasury != funds_before - required_gold or state.family_treasury != family_before \
			or int(state.resources["grain"]) != grain_before - required_grain \
			or bool(state.facts.get("father_warned_of_traitor", false)) != evidence_before:
			failures.append("Загрузка приготовлений должна сохранять известные сведения и один раз списанные ресурсы")
		var title := intro.get("title_label") as Label
		var place := intro.get("location_label") as Label
		var body := intro.get("body_label") as Label
		var next := intro.get("next_button") as Button
		if title.text != "Приготовления к похоронам" or not place.text.to_lower().contains("вечер") \
			or not body.text.to_lower().contains("гроб") or not body.text.contains("Марек посылает гонцов") \
			or next.text != "Перейти ко дню похорон" or state.facts.get("burial_seen", false):
			failures.append("Вечером после подписи должны готовить гроб и посылать вестников, а похороны ещё не состоялись")
		if state.calendar.cycle != opening_cycle or map_date.text != opening_date:
			failures.append("Приготовления к похоронам не должны менять дату и период на карте")
		_click(next.get_global_rect().get_center())
		await process_frame
		if not intro.visible or place.text != "Храм Ардена · три дня спустя" or title.text != "Город провожает князя" \
			or state.facts.get("burial_seen", false):
			failures.append("Переход ко дню похорон должен открыть выбранную церемонию через три дня")
		_click(next.get_global_rect().get_center())
		await process_frame
		if intro.visible or not state.facts.get("burial_seen", false) or not app.get("secretary_panel").visible:
			failures.append("Из похорон нужно вернуться к итогам подписанного дела")
		if state.calendar.cycle != opening_cycle or map_date.text != opening_date:
			failures.append("Похороны и возвращение в канцелярию не должны менять период на карте")
		var receipt_body := app.get("secretary_case_body") as Control
		var scroll := app.get("secretary_scroll") as ScrollContainer
		var receipt_title := app.get("secretary_title") as Label
		var receipt := receipt_body.get_node_or_null("StoryResult") as Label
		var buried_save := CampaignSaveService.load_campaign(autosave_path)
		if receipt_title.text != "Распоряжения подписаны" or str(app.get("secretary_page")) != "opening_receipt" \
			or receipt == null or receipt.text != state.opening_decision.observed_outcome \
			or _find_button(receipt_body, "К карте Ардена") == null or _find_button(receipt_body, "Поговорить с Ладой") == null:
			failures.append("После церемонии нужна отдельная квитанция подписанных распоряжений с картой и прямым разговором")
		if bool(state.facts.get("opening_burial_pending", false)) or buried_save == null \
			or not bool(buried_save.facts.get("burial_seen", false)) or bool(buried_save.facts.get("opening_burial_pending", false)):
			failures.append("Завершение церемонии должно сохранять burial_seen и снимать pending")
		await _click_secretary_choice(receipt_body, scroll, "Поговорить с Ладой")
		if str(app.get("secretary_page")) != "opening_conversation" or state.opening_followup.status != OpeningFollowup.Status.AVAILABLE:
			failures.append("Прямая кнопка квитанции должна открывать отдельный разговор, не выбирать ответ за игрока")
		await _click_secretary_choice(receipt_body, scroll, "Отложить разговор")
		if app.get("secretary_panel").visible or state.opening_followup.status != OpeningFollowup.Status.AVAILABLE:
			failures.append("Отложенный семейный разговор должен возвращать на карту и оставаться доступным")
	app.call("_close_secretary")
	return state

func _check_opening_family_guide(app: Node, state: WorldState) -> void:
	var guide := app.get("guide_button") as Button
	var date := app.get("date_label") as Label
	var opening_date := date.text
	var opening_cycle := state.calendar.cycle
	if not guide.is_visible_in_tree() or guide.text != "Поговорить с Ладой":
		failures.append("После похорон подсказка на карте должна вести к разговору с Ладой")
		return
	_click(guide.get_global_rect().get_center())
	await process_frame
	var body := app.get("secretary_case_body") as Control
	var labels: Array[String] = []
	_collect_visible_label_text(body, labels)
	var briefing := "\n".join(labels)
	if not app.get("secretary_panel").visible or str(app.get("secretary_page")) != "opening_conversation" \
		or app.get("secretary_title").text != state.opening_followup.title or not app.get("secretary_introduction").text.contains("Лада") \
		or not briefing.contains("ближайшим деревням") or not briefing.contains("В зимней книге"):
		failures.append("Подсказка должна сразу открывать первый разговор с Ладой о помощи деревням и пропавшем обозе")
	if state.opening_followup.status != OpeningFollowup.Status.AVAILABLE or not state.opening_followup.chosen_response.is_empty() \
		or state.calendar.cycle != opening_cycle or date.text != opening_date:
		failures.append("Кнопка разговора с Ладой не должна принимать решение или менять дату")
	app.call("_close_secretary")

func _check_city_case_from_map(app: Node, state: WorldState) -> void:
	var map := app.get("illustrated_map") as Control
	var marker := _find_button(map, "Замок")
	if marker == null or marker.icon == null:
		failures.append("Новое дело Лады должно отмечаться на карте")
		return
	_click(marker.get_global_rect().get_center())
	await process_frame
	var location := app.get("location_scene") as Control
	var actors: Dictionary = location.get("person_actors")
	var sister := actors.get("sister") as Control
	if sister == null:
		failures.append("Отмеченная локация должна открывать сцену с Ладой")
		return
	_click(sister.get_global_rect().get_center())
	await process_frame
	var brief := location.get("dialogue_prompt") as Label
	var choices := location.get("dialogue_options") as Control
	if not brief.visible or not brief.text.contains("по пять мер") or not brief.text.contains("по три") or not brief.text.contains("на площади"):
		failures.append("В деле Лады должны быть понятны расхождение в выдаче зерна и её просьба о сверке")
	var reply := _find_button(choices, "Сверить списки")
	if reply == null:
		failures.append("В деле Лады должно быть доступно решение о публичной сверке")
	else:
		var funds := state.state_treasury
		var conversation_scroll := location.get("dialogue_scroll") as ScrollContainer
		conversation_scroll.ensure_control_visible(reply)
		await process_frame
		state.state_treasury = 0
		_click(reply.get_global_rect().get_center())
		await process_frame
		if state.facts.get("lowland_register") != "open" or state.state_treasury != 0:
			failures.append("Игрок должен иметь возможность решить городское дело с пустой казной")
		state.state_treasury = funds
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE)

func _check_map_overview_and_keyboard(app: Node) -> void:
	var map := app.get("illustrated_map") as IllustratedCapitalMap
	var map_root := map.map_root
	var markers: Dictionary = map.get("_markers")
	var resources := app.get("resources_button") as Button
	var starting_window_size := root.size
	resources.button_pressed = true
	for window_size in [Vector2i(1024, 700), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = window_size
		await process_frame
		await process_frame
		map.reset_overview()
		if not map_root.get_global_rect().grow(0.01).encloses(map.get_global_rect()):
			failures.append("При обзоре не должно быть пустых полей за картой")
		for marker: Button in markers.values():
			if not map.get_global_rect().encloses(marker.get_global_rect()):
				failures.append("При обзоре с раскрытыми показателями должна быть видна метка «%s»" % marker.text)

	map.focus_on(&"granary")
	await create_timer(0.42).timeout
	var granary := markers["granary"] as Button
	var smithy := markers["smithy"] as Button
	granary.grab_focus()
	var before := map_root.position
	if map.get_global_rect().encloses(smithy.get_global_rect()):
		failures.append("Проверка Tab должна начинаться с кузницей за краем увеличенной карты")
	_press_key(KEY_TAB)
	_press_key(KEY_TAB, false)
	await process_frame
	if root.gui_get_focus_owner() != smithy or not map.get_global_rect().encloses(smithy.get_global_rect()) \
		or map_root.position.is_equal_approx(before):
		failures.append("Tab должен перемещать карту к выбранной метке, если она была за краем")
	_press_key(KEY_ENTER)
	_press_key(KEY_ENTER, false)
	await process_frame
	var location := app.get("location_scene") as Control
	if not location.visible or location.get("location_id") != "smithy":
		failures.append("Enter на метке, выбранной с клавиатуры, должен открыть показанную локацию")
	app.call("_close_location_scene")
	resources.button_pressed = false
	root.size = starting_window_size
	await process_frame
	await process_frame
	map.reset_overview()

func _check_period_archive(app: Node, state: WorldState) -> void:
	var overlay := app.get("period_report_panel") as Control
	var earlier := overlay.get("previous_button") as Button
	var later := overlay.get("next_button") as Button
	var date := overlay.get("date_label") as Label
	if not earlier.is_visible_in_tree() or earlier.disabled or not later.disabled:
		failures.append("Во второй сводке должна открываться навигация по истории")
		return
	var saved_report := state.period_archive[0]
	var legacy := saved_report.duplicate(true)
	legacy.erase("highlights")
	legacy["notes"] = ["Старое донесение. Подробность из прежней сводки."]
	state.period_archive[0] = legacy
	_click(earlier.get_global_rect().get_center())
	await process_frame
	if date.text != state.period_archive[0]["date"] or later.disabled:
		failures.append("Кнопка «Раньше» должна показывать дату и сверку прошлого периода")
	if overlay.get("map_followup_button").is_visible_in_tree() or overlay.get("secretary_button").is_visible_in_tree():
		failures.append("Действия из старой сводки не должны открывать уже прошедшие дела")
	var labels: Array[String] = []
	_collect_visible_label_text(overlay, labels)
	if not str(labels).contains("Старое донесение") or str(labels).contains("Подробность из прежней сводки"):
		failures.append("Старый отчёт должен сначала показывать короткую сводку")
	if await _expand_period_details(overlay):
		labels.clear()
		_collect_visible_label_text(overlay, labels)
		if not str(labels).contains("Подробность из прежней сводки"):
			failures.append("Подробности старого отчёта должны оставаться доступными")
	_click(later.get_global_rect().get_center())
	await process_frame
	if date.text != state.period_report["date"]:
		failures.append("Кнопка «Позже» должна возвращать последнюю сводку")
	state.period_archive[0] = saved_report

func _expand_period_details(report: Control) -> bool:
	var button := report.get("details_button") as Button
	if button == null or not button.is_visible_in_tree() or button.disabled or button.text != "Подробнее":
		failures.append("У сводки должна быть доступная кнопка «Подробнее»")
		return false
	_click(button.get_global_rect().get_center())
	await process_frame
	if not report.visible or button.text != "Свернуть подробности":
		failures.append("Нажатие должно раскрывать подробности внутри сводки")
		return false
	return true

func _check_battle_report_shortcut(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.army.begin_border_battle("ambush")
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка перехода к бою")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var shortcut := report.get("map_followup_button") as Button
	if not shortcut.is_visible_in_tree() or shortcut.text != "К полю боя":
		failures.append("Сводка с активным боем должна предлагать переход сразу на поле")
	else:
		_click(shortcut.get_global_rect().get_center())
		await process_frame
		var field := app.get("battle_view") as Control
		var orders := app.get("battle_primary_button") as Button
		if report.visible or field == null or not field.is_visible_in_tree() or not orders.is_visible_in_tree() \
			or chapter.army.status != ArmyState.BattleStatus.DEPLOYMENT or not chapter.army.battle_log.is_empty():
			failures.append("Переход из сводки должен показать поле и расстановку войск, не начиная бой")
	app.call("_close_period_report")
	app.call("_close_building_panel")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_battle_clicks(app: Node, state: WorldState) -> void:
	state.army.begin_border_battle("ambush")
	app.call("_on_illustrated_building_selected", &"barracks")
	await process_frame
	await process_frame
	var field := app.get("battle_view") as Control
	var battle_controls := app.get("building_panel") as Control
	var orders := app.get("battle_primary_button") as Button
	var units: Dictionary = field.get("_friendly_buttons")
	if field.get_global_rect().intersects(battle_controls.get_global_rect()) \
		or not root.get_visible_rect().encloses(battle_controls.get_global_rect()):
		failures.append("Поле и панель приказов должны находиться в отдельных областях целиком внутри окна")
	for unit_id in ["archers", "cavalry"]:
		var unit := units.get(unit_id) as Control
		if unit == null or not unit.is_visible_in_tree():
			failures.append("Отряд %s должен быть на поле" % unit_id)
			continue
		_click(unit.get_global_rect().get_center())
		if app.get("selected_army_unit") != unit_id or not field.visible:
			failures.append("Клик по отряду %s должен выбрать его и оставить бой открытым" % unit_id)
	var deployment_actions := app.get("building_actions") as Control
	for rank_count in [1, 2, 3]:
		await process_frame
		await process_frame
		var depth := _find_button(deployment_actions, str(rank_count) + " лини")
		if depth == null:
			failures.append("У конницы не найден переключатель глубины строя")
			continue
		_click(depth.get_global_rect().get_center())
		await process_frame
		if state.army.friendly["cavalry"]["depth"] != rank_count:
			failures.append("Кнопка %d рядов оставила глубину %d" % [rank_count, state.army.friendly["cavalry"]["depth"]])
		_check_formation_depth(field, "cavalry", rank_count)
	_click(orders.get_global_rect().get_center())
	await process_frame
	if not orders.visible or not orders.disabled or not orders.text.begins_with("Завершить ход"):
		failures.append("Команда завершения хода должна оставаться на виду и ждать приказов")
	var waiting := app.get("battle_order_status") as Label
	if waiting == null or not waiting.is_visible_in_tree() or not waiting.text.contains("Ждут приказа"):
		failures.append("Рядом с завершением хода должны быть видны ожидающие отряды")
	else:
		for unit_id: String in ArmyState.UNIT_NAMES:
			if not waiting.text.contains(ArmyState.UNIT_NAMES[unit_id]):
				failures.append("До первого приказа среди ожидающих должен быть отряд %s" % unit_id)
	_click(orders.get_global_rect().get_center())
	if state.army.turn != 1 or not state.army.battle_log.is_empty():
		failures.append("Нажатие при незаполненных приказах не должно завершать ход")
	var end_turn_position := orders.get_global_rect().position
	var army_actions := app.get("building_actions") as Control
	var order_scroll := app.get("building_scroll") as ScrollContainer
	for order: Array in [["retinue", "Наступать строем", "spears"], ["archers", "Прицельный залп", "spears"], ["cavalry", "Обойти фланг", "bows"]]:
		var unit_id: String = order[0]
		var unit := units[unit_id] as Control
		_click(unit.get_global_rect().get_center())
		await process_frame
		var brief := army_actions.find_child("BattleSelectionBrief", true, false) as Label
		if brief == null or not brief.text.contains("Выберите приказ"):
			failures.append("При выборе отряда без приказа нужна понятная подсказка")
		var command := _find_button(army_actions, order[1])
		if command == null:
			failures.append("На панели должен появиться приказ для %s" % order[0])
			continue
		order_scroll.ensure_control_visible(command)
		await process_frame
		_click(command.get_global_rect().get_center())
		await process_frame
		_check_battle_preview(state.army, unit_id, order[2], field, army_actions)
		if waiting != null and waiting.text.contains(ArmyState.UNIT_NAMES[unit_id]):
			failures.append("Отряд с готовым приказом должен исчезать из списка ожидания")
		if orders.get_global_rect().position != end_turn_position:
			failures.append("Кнопка завершения хода должна оставаться на одном месте")
	if orders.disabled or waiting == null or not waiting.text.contains("Все приказы готовы"):
		failures.append("Когда готовы все приказы, завершение хода должно быть доступно")
	var selected_archers := units["archers"] as Control
	_click(selected_archers.get_global_rect().get_center())
	await process_frame
	_check_battle_preview(state.army, "archers", "spears", field, army_actions)
	if state.army.pending_orders.get("archers") != "volley" or orders.disabled:
		failures.append("Повторный выбор отряда должен показать его прежний приказ и сохранить готовность хода")
	var before_resize := root.size
	var before_scale := root.content_scale_size
	var before_minimum := root.min_size
	root.content_scale_size = Vector2i.ZERO
	root.min_size = Vector2i.ZERO
	root.size = Vector2i(720, 440)
	await process_frame
	await process_frame
	if not root.get_visible_rect().encloses(orders.get_global_rect()) \
		or not root.get_visible_rect().encloses(battle_controls.get_global_rect()) \
		or field.get_global_rect().intersects(battle_controls.get_global_rect()):
		failures.append("В компактном окне поле и панель должны быть раздельны, а завершение хода доступно")
	var compact_cavalry := units["cavalry"] as Control
	_click(compact_cavalry.get_global_rect().get_center())
	await process_frame
	if app.get("selected_army_unit") != "cavalry" or orders.disabled:
		failures.append("В компактном окне щелчок по отряду должен сохранять действующие приказы")
	root.size = before_resize
	root.min_size = before_minimum
	root.content_scale_size = before_scale
	await process_frame
	await process_frame
	_click(orders.get_global_rect().get_center())
	if state.army.battle_log.size() != 1:
		failures.append("Видимая команда должна выполнить все три приказа одним ходом")
	app.call("_close_building_panel")

func _check_battle_map_orders(app: Node, original: WorldState) -> void:
	var campaign := WorldState.new()
	campaign.incapacitated_periods = 2
	campaign.army.begin_border_battle("ambush")
	app.set("state", campaign)
	app.call("_refresh_ui", "Воевода ведёт войско")
	await process_frame
	var guide := app.get("guide_button") as Button
	_click(guide.get_global_rect().get_center())
	await process_frame
	var end := app.get("battle_primary_button") as Button
	var status := app.get("battle_order_status") as Label
	if not end.is_visible_in_tree() or end.text != "Начать бой" or not status.text.contains("Воевода"):
		failures.append("Воевода должен скомандовать войском, когда князь заболел и время нельзя перевести")
		app.call("_close_building_panel")
		app.set("state", original)
		app.call("_refresh_ui", "Кампания продолжается")
		return
	_click(end.get_global_rect().get_center())
	await process_frame
	var field := app.get("battle_view") as Control
	var units: Dictionary = field.get("_friendly_buttons")
	var actions := app.get("building_actions") as Control
	var scroll := app.get("building_scroll") as ScrollContainer
	_click(units["archers"].get_global_rect().get_center())
	await process_frame
	await _click_secretary_choice(actions, scroll, "Прицельный залп")
	var target := field.get_node("EnemyTargetBows") as Control
	_click(target.get_global_rect().get_center())
	await process_frame
	_check_battle_preview(campaign.army, "archers", "bows", field, actions)
	_click(units["cavalry"].get_global_rect().get_center())
	await process_frame
	await _click_secretary_choice(actions, scroll, "Переместить отряд")
	var destination := field.get_node("BattleCell2_1") as Button
	if not destination.is_visible_in_tree() or destination.disabled or not end.disabled:
		failures.append("Поле должно показывать доступную запасную клетку, а ход ждать её выбора")
	_click(destination.get_global_rect().get_center())
	await process_frame
	if campaign.army.formation_cell("cavalry") != Vector2i(2, 0) or not end.disabled \
		or campaign.army.order_forecast("cavalry").get("cell") != Vector2i(2, 1):
		failures.append("Щелчок по полю должен записать путь, сохранив отряд на месте до действий остальных")
	_click(units["retinue"].get_global_rect().get_center())
	await process_frame
	await _click_secretary_choice(actions, scroll, "Сомкнуть щиты")
	_click(end.get_global_rect().get_center())
	if not end.disabled or not end.text.contains("Выполняются"):
		failures.append("Во время исполнения приказов кнопка должна показывать, что ход уже идёт")
	await create_timer(1.05).timeout
	if campaign.army.battle_log.size() != 1 or campaign.army.formation_cell("cavalry") != Vector2i(2, 1):
		failures.append("Один ход должен и выполнить залп, и поставить конницу в новую клетку")
	else:
		await _click_secretary_choice(actions, scroll, "Разбор хода")
		var details := actions.get_node_or_null("BattleRoundDetails") as Label
		if details == null or not details.is_visible_in_tree() or not details.text.contains("Лесные стрелки") \
			or not details.text.contains(ArmyState.cell_caption(Vector2i(2, 1))):
			failures.append("Разбор должен показывать выбранную цель залпа и фактическую позицию конницы")
	await _click_secretary_choice(actions, scroll, "Отвести войско")
	var cancel := actions.get_node_or_null("BattleWithdrawalCancel") as Button
	if cancel == null or not cancel.has_focus() or campaign.army.status != ArmyState.BattleStatus.FIGHTING:
		failures.append("Первый щелчок по отводу войска должен показать последствия и поставить фокус на отмене")
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	if end.text != "Завершить ход" or campaign.army.status != ArmyState.BattleStatus.FIGHTING:
		failures.append("Escape должен отменить отвод и вернуться к приказам")
	await _click_secretary_choice(actions, scroll, "Отвести войско")
	_click(end.get_global_rect().get_center())
	await process_frame
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if campaign.army.status != ArmyState.BattleStatus.RETREATED or campaign.army.battle_log.size() != 1 \
		or saved == null or not saved.facts.get("northern_ordered_withdrawal", false) \
		or saved.army.status != ArmyState.BattleStatus.RETREATED:
		failures.append("Подтверждённый отвод должен завершить бой и сразу сохраниться")
	app.call("_close_building_panel")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_battle_preview(army: ArmyState, unit_id: String, target_id: String, field: Control, actions: Control) -> void:
	var forecast := army.order_forecast(unit_id)
	var brief := actions.find_child("BattleSelectionBrief", true, false) as Label
	if forecast.get("target_id") != target_id or brief == null or not brief.text.contains(army.enemy[target_id]["name"]):
		failures.append("Панель должна назвать фактическую цель приказа отряда %s" % unit_id)
	elif not brief.text.contains(str(forecast.get("title"))) or not brief.text.contains(str(forecast.get("movement"))):
		failures.append("На панели должны читаться приказ и его движение")
	var path: PackedVector2Array = field.get("_forecast_path")
	var target: Rect2 = field.get("_forecast_target")
	var enemy_control := (field.get("_enemy_sprites") as Dictionary).get(target_id) as Control
	var overlay := field.get("_order_overlay") as Control
	if enemy_control == null or not target.has_area() or target.position != enemy_control.position:
		failures.append("Контур цели должен выделять настоящий вражеский отряд")
	if path.size() < 2:
		failures.append("У залпа и манёвра должна быть видна линия приказа")
	elif forecast.get("kind") == "fire":
		if not target.has_point(path[-1]):
			failures.append("Линия залпа должна доходить до цели")
	else:
		var source := (field.get("_friendly_buttons") as Dictionary).get(unit_id) as Control
		var offset: Vector2 = field.call("_movement_offset", source, forecast["kind"])
		if not (path[-1] - path[0]).is_equal_approx(offset):
			failures.append("Стрелка движения должна показывать тот же манёвр, который отряд выполнит в анимации")
	if overlay == null or overlay.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		failures.append("Линия приказа не должна перехватывать щелчки по отрядам")

func _check_formation_depth(field: Control, unit_id: String, rank_count: int) -> void:
	var layers: Dictionary = field.get("_figure_layers")
	var formation := layers[unit_id] as Control
	var ranks: Dictionary = {}
	var count := 0
	for member: Control in formation.get_children():
		if member.visible:
			count += 1
			ranks[roundi(member.position.y * 100)] = true
			if not field.get_global_rect().encloses(member.get_global_rect()):
				failures.append("Фигура бойца вышла за пределы поля во время расстановки")
	if count != 9 or ranks.size() != rank_count:
		failures.append("Для %s ожидалось %d рядов и девять фигур, показано %d рядов и %d фигур" % [unit_id, rank_count, ranks.size(), count])

func _check_forge_brief(app: Node) -> void:
	app.call("_on_illustrated_building_selected", &"smithy")
	await process_frame
	var location := app.get("location_scene") as Control
	var forge_master := (location.get("person_actors") as Dictionary).get("forge_master") as Control
	if forge_master == null:
		failures.append("В кузнице должен быть мастер Глеб")
	else:
		_click(forge_master.get_global_rect().get_center())
		await process_frame
		await process_frame
		var prompt := location.get("dialogue_prompt") as Label
		var options := location.get("dialogue_options") as Control
		if not prompt.is_visible_in_tree() or not prompt.text.contains("Старосты трёх деревень") or not prompt.text.contains("До конца недели кузница успеет выполнить один заказ"):
			failures.append("До выбора Глеб должен объяснить, кто ждёт ремонта и почему нужно выбрать один заказ")
		if _find_button(options, "Сначала выковать крепление для плотины") == null or _find_button(options, "Сначала починить плуги для трёх деревень") == null:
			failures.append("Оба понятных распоряжения должны быть доступны в разговоре с Глебом")
	app.call("_close_location_scene")

func _check_castle_people_picker(app: Node, state: WorldState) -> void:
	var initial_size := root.size
	var initial_scale := root.content_scale_size
	var vardan := state.characters["vardan"] as CharacterState
	var initial_trust := vardan.trust
	vardan.trust = -15
	app.call("_on_illustrated_building_selected", &"castle")
	await process_frame
	var location := app.get("location_scene") as Control
	var manage := _find_button(location, "Управление местом")
	_click(manage.get_global_rect().get_center())
	await process_frame
	await process_frame
	var panel := app.get("building_panel") as Control
	var actions := app.get("building_actions") as Control
	var scroll := app.get("building_scroll") as ScrollContainer
	var people := _find_button(actions, "Люди")
	if people == null:
		failures.append("В управлении замком нужна вкладка «Люди»")
	else:
		_click(people.get_global_rect().get_center())
		await process_frame
		await process_frame
		var picker := _find_button(actions, "Выбрать человека")
		if picker == null:
			failures.append("Во вкладке «Люди» должен открываться выбор человека")
		else:
			_click(picker.get_global_rect().get_center())
			root.content_scale_size = Vector2i.ZERO
			for window_size in [Vector2i(1440, 900), Vector2i(1280, 720), Vector2i(720, 440)]:
				root.size = window_size
				await process_frame
				await process_frame
				if not root.get_visible_rect().encloses(panel.get_global_rect()) or actions.size.x > scroll.size.x:
					failures.append("Список людей вышел за границы окна при размере %s" % window_size)
			var item := _find_button(actions, vardan.display_name)
			if item == null:
				failures.append("Список должен включать последнего персонажа")
			else:
				scroll.ensure_control_visible(item)
				await process_frame
				if not scroll.get_global_rect().grow(2).encloses(item.get_global_rect()):
					failures.append("До последнего персонажа можно прокрутить, и его имя помещается целиком: %s / %s" % [item.get_global_rect(), scroll.get_global_rect()])
				_click(item.get_global_rect().get_center())
				await process_frame
				await process_frame
				var labels: Array[String] = []
				_collect_label_text(actions, labels)
				if not labels.has(vardan.display_name) or not str(labels).contains("Открытое недоверие"):
					failures.append("Выбор последнего персонажа должен открыть его карточку и текущее отношение")
				if not root.get_visible_rect().encloses(panel.get_global_rect()) or actions.size.x > scroll.size.x:
					failures.append("Длинное описание отношения не должно расширять панель за правый край")
				var current_picker := _find_button(actions, "Выбрать человека")
				if current_picker == null or not current_picker.has_focus():
					failures.append("После выбора фокус должен остаться на кнопке списка")
	root.content_scale_size = initial_scale
	root.size = initial_size
	vardan.trust = initial_trust
	_click(Vector2(8, 8))
	if panel.visible:
		failures.append("Клик по затемнению должен закрыть управление замком")
	app.call("_close_building_panel")
	app.call("_close_location_scene")
	await process_frame

func _check_authority_confirmation(app: Node, state: WorldState) -> void:
	app.call("_on_illustrated_building_selected", &"castle")
	app.call("_open_location_management", "castle")
	app.call("_set_castle_section", "justice")
	await process_frame
	await process_frame
	var actions := app.get("building_actions") as Control
	var detain := _find_button(actions, "Взять под стражу")
	if detain == null:
		failures.append("В суде должно быть распоряжение о задержании чиновника")
	else:
		var scroll := app.get("building_scroll") as ScrollContainer
		scroll.ensure_control_visible(detain)
		await process_frame
		var before := state.justice.prisoners
		_click(detain.get_global_rect().get_center())
		await process_frame
		var confirmation := app.get("authority_confirmation") as ConfirmationDialog
		if confirmation == null or not confirmation.visible or state.justice.prisoners != before:
			failures.append("Взятие под стражу должно требовать отдельного подтверждения")
		else:
			confirmation.confirmed.emit()
			confirmation.hide()
			if state.justice.prisoners != before + 1:
				failures.append("Подтверждённое задержание должно занимать место в тюрьме")
	app.call("_close_building_panel")
	app.call("_close_location_scene")

func _check_campaign_contact(app: Node, state: WorldState) -> void:
	# Set up the case, then use the same input as a player for the entire visit.
	app.call("_choose_story_event", "dead_prince_order", "quiet")
	await process_frame
	var contact := _find_button(app.get("secretary_case_body"), "Марек может найти")
	if contact == null:
		failures.append("После решения о проверке в канцелярии должна появиться ссылка на Марека")
		return
	var scroll := app.get("secretary_scroll") as ScrollContainer
	scroll.ensure_control_visible(contact)
	await process_frame
	_click(contact.get_global_rect().get_center())
	await process_frame
	var location := app.get("location_scene") as Control
	if not location.visible or str(location.get("active_person")) != "secretary" or app.get("secretary_panel").visible:
		failures.append("Ссылка из дела должна открывать разговор с Мареком поверх тронного зала")
		return
	var option: Dictionary = state.conversations.option("secretary", "keep_copy")
	var reply := _find_button(location.get("dialogue_options"), str(option["title"]))
	if reply == null:
		failures.append("У Марека должна быть доступна реплика о копии")
	else:
		var conversation_scroll := location.get("dialogue_scroll") as ScrollContainer
		conversation_scroll.ensure_control_visible(reply)
		await process_frame
		_click(reply.get_global_rect().get_center())
		await process_frame
		if not state.facts.get("marek_copy_saved", false):
			failures.append("Выбранная реплика должна сохранять сюжетную улику")
	_press_key(KEY_ESCAPE)
	if not location.visible or location.get("dialogue_layer").visible:
		failures.append("Первый Escape должен вернуть из разговора в тронный зал")
	_press_key(KEY_ESCAPE)
	if location.visible:
		failures.append("Второй Escape должен вернуть из тронного зала на карту")

func _check_secretary_result_pacing(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	while chapter.calendar.cycle < 4:
		chapter.advance_period()
	app.set("state", chapter)
	app.call("_open_secretary")
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var first := str(chapter.story_timeline.definition("dead_prince_order")["choices"]["quiet"])
	var second := str(chapter.story_timeline.definition("smiths_dispute")["choices"]["mediate"])
	await _click_secretary_choice(body, scroll, first)
	if body.get_node_or_null("StoryResult") == null or _find_button(body, second) != null:
		failures.append("Итог одного дела должен оставаться видимым без карточки с вариантами следующего дела")
	await _click_secretary_choice(body, scroll, "Открыть следующее дело")
	if body.get_node_or_null("StoryResult") != null or _find_button(body, second) == null or chapter.story_timeline.resolved.has("smiths_dispute"):
		failures.append("Следующее дело должно открываться по кнопке, сохраняя выбор за игроком")
	app.call("_close_secretary")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_political_brief_from_agenda(app: Node, state: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	await _click_secretary_choice(body, scroll, "Позиции в Ардене")
	if title.text != "Позиции в Ардене":
		failures.append("Канцелярия должна открывать отдельную страницу об интересах групп")
		return
	var picker := body.get_node_or_null("PoliticalGroupPicker") as OptionButton
	if picker == null or _political_group_names(picker) != ["Знать", "Городские цехи", "Духовенство", "Войско", "Жители областей"]:
		failures.append("На общей странице должны быть доступны все пять групп")
	elif await _select_political_group(scroll, picker, "Духовенство"):
		var labels: Array[String] = []
		_collect_visible_label_text(body, labels)
		var clergy := state.factions["clergy"] as FactionState
		var text := "\n".join(labels)
		if not text.contains("Приходы кормят нуждающихся") or not text.contains(clergy.latest_reaction()) \
			or text.contains(" %d " % clergy.disposition) or text.contains("%+d" % clergy.disposition):
			failures.append("Карточка духовенства должна показывать его интерес и реальный отклик на похороны без числовой оценки")
	await _click_secretary_choice(body, scroll, "← К делам канцелярии")
	var receipt := body.get_node_or_null("StoryResult") as Label
	if title.text != "Дела княжеской канцелярии" or receipt == null or receipt.text != state.story_timeline.outcome("granary_roof"):
		failures.append("Возврат с политической справки должен сохранять открытый результат дела")

func _political_group_names(picker: OptionButton) -> Array[String]:
	var result: Array[String] = []
	for index in range(picker.item_count):
		result.append(picker.get_item_text(index))
	return result

func _select_political_group(scroll: ScrollContainer, picker: OptionButton, caption: String) -> bool:
	var target := _political_group_names(picker).find(caption)
	scroll.ensure_control_visible(picker)
	await process_frame
	_click(picker.get_global_rect().get_center())
	await process_frame
	var popup := picker.get_popup()
	if target < 0 or not popup.visible:
		failures.append("Выбор политической группы должен открываться по нажатию")
		return false
	for _index in range(picker.item_count):
		if popup.get_focused_item() == target:
			break
		_press_key(KEY_DOWN)
		await process_frame
	_press_key(KEY_ENTER)
	await process_frame
	var current := scroll.find_child("PoliticalGroupPicker", true, false) as OptionButton
	if current == null or current.selected != target or not current.has_focus():
		failures.append("После выбора группы должны меняться её сведения и сохраняться фокус списка")
		return false
	return true

func _check_seal_dossier(app: Node) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var link := _find_button(body, "Материалы дела о печати")
	if link == null:
		failures.append("Из канцелярии должны открываться материалы расследования")
		return
	scroll.ensure_control_visible(link)
	await process_frame
	_click(link.get_global_rect().get_center())
	await process_frame
	var title := app.get("secretary_title") as Label
	var back := _find_button(body, "← К делам канцелярии")
	if title.text != "Дело о второй печати" or back == null:
		failures.append("Папка должна открываться отдельной страницей с возвратом")
		return
	var state := app.get("state") as WorldState
	var entries := SEAL_CASE_FILE.entries(state)
	var picker := body.get_node_or_null("SealDossierEvidence") as OptionButton
	if picker == null or picker.item_count != entries.size():
		failures.append("Материалы дела должны иметь список всех доступных записей")
	else:
		var visible_text: Array[String] = []
		_collect_visible_label_text(body, visible_text)
		var shown_entries := 0
		for entry: Dictionary in entries:
			if visible_text.has(str(entry["text"])):
				shown_entries += 1
		if shown_entries != 1 or not visible_text.has(str(entries[0]["text"])):
			failures.append("Досье должно сначала показывать только первую выбранную запись, а не все материалы сразу")
		if entries.size() > 1:
			for target in [entries.size() - 1, 0]:
				scroll.ensure_control_visible(picker)
				await process_frame
				_click(picker.get_global_rect().get_center())
				await process_frame
				if not picker.get_popup().visible:
					failures.append("Список материалов должен открываться настоящим нажатием")
					break
				var popup := picker.get_popup()
				for step in range(picker.item_count + 1):
					if popup.get_focused_item() == target:
						break
					_press_key(KEY_DOWN)
					await process_frame
				_press_key(KEY_ENTER)
				await process_frame
				visible_text.clear()
				_collect_visible_label_text(body, visible_text)
				shown_entries = 0
				for entry: Dictionary in entries:
					if visible_text.has(str(entry["text"])):
						shown_entries += 1
				if picker.selected != target or shown_entries != 1 or not visible_text.has(str(entries[target]["text"])):
					failures.append("Выбор материала должен заменять единственную открытую запись в досье: выбрано %d, ожидалось %d, видно %d" % [picker.selected, target, shown_entries])
	_click(back.get_global_rect().get_center())
	await process_frame
	if title.text != "Дела княжеской канцелярии":
		failures.append("Из папки нужно возвращаться к открытым делам")

func _check_family_letter_from_secretary(app: Node, original: WorldState) -> void:
	var family := WorldState.new()
	family.opening_decision.choose_funeral("modest")
	family.opening_decision.choose_grain("partial")
	family.opening_decision.resolve(family)
	while family.calendar.cycle < 11:
		family.advance_period()
	family.story_timeline.choose(family, "family_warning", "evacuate")
	family.advance_period()
	app.set("state", family)
	app.call("_open_secretary")
	await process_frame
	await process_frame
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	await _click_secretary_choice(body, scroll, "▸  Семейные дела")
	var choice := _find_button(body, "Спросить, что нужно семье")
	if choice == null:
		failures.append("Письмо из-за города должно появиться в открытых делах канцелярии")
	else:
		scroll.ensure_control_visible(choice)
		await process_frame
		_click(choice.get_global_rect().get_center())
		await process_frame
		var receipt := body.get_node_or_null("StoryResult") as Label
		if family.facts.get("family_letter") != "listen" or family.facts.get("family_letter_due") != family.calendar.cycle + 1 or receipt == null or not receipt.text.contains("Лада унесла письмо"):
			failures.append("Отправка письма должна показать результат и назначить ответ на следующий период")
		if _find_button(body, "Предложить письменные гарантии") != null:
			failures.append("После отправки из канцелярии оба ответа на письмо должны исчезнуть")
	app.call("_close_secretary")
	app.set("state", original)

func _check_lowland_route_from_map(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка карты Ардена")
	await process_frame
	var tracker := app.get("tracked_task_button") as Button
	if tracker == null or not tracker.visible or not tracker.text.contains("Начните с Марты"):
		failures.append("Первая подсказка по обозу должна вести к Марте")
		app.set("state", original)
		return
	var map := app.get("illustrated_map") as Control
	var map_root := map.get("map_root") as Control
	var markers: Dictionary = map.get("_markers")
	var granary := markers["granary"] as Button
	var map_rect := map.get_global_rect()
	var pointer := map_rect.position + Vector2(35, map_rect.size.y - 30)
	var initial_scale := map_root.scale
	for step in range(12):
		_mouse_button(pointer, MOUSE_BUTTON_WHEEL_UP, true)
		_mouse_button(pointer, MOUSE_BUTTON_WHEEL_UP, false)
	var old_position := map_root.position
	_drag_map(pointer, pointer - Vector2(24, 0))
	await process_frame
	if map_root.scale.x <= initial_scale.x or map_root.position.is_equal_approx(old_position):
		failures.append("Перед возвращением нужно проверить карту после увеличения и перетаскивания мышью")
	if map_rect.encloses(granary.get_global_rect()):
		failures.append("До наведения задачи амбары должны быть за краем увеличенной карты")
	await _click_tracked_task(app, ["granary"])
	var tracked_style := granary.get_theme_stylebox("normal") as StyleBoxFlat
	if not map_rect.encloses(granary.get_global_rect()) or tracked_style == null or tracked_style.get_border_width(SIDE_LEFT) <= 1:
		failures.append("Клик по задаче должен привести к амбару и подсветить его на карте")
	var location := app.get("location_scene") as Control
	var stops := {"granary": "granary_keeper", "market": "zlata", "embassy": "vardan"}
	for location_id: String in stops:
		var person_id: String = stops[location_id]
		var before_visit := map_root.get_transform()
		var grain_before := int(chapter.resources["grain"])
		var wood_before := int(chapter.resources["wood"])
		if location_id == "market":
			chapter.resources["grain"] = 5
			chapter.resources["wood"] = 1
		if not await _open_map_contact(app, location_id, person_id):
			chapter.resources["grain"] = grain_before
			chapter.resources["wood"] = wood_before
			break
		if location_id == "granary":
			await _click_lowland_option(location, chapter, person_id, "relief_weigh")
			if not bool((chapter.facts.get("lowland_relief", {}) as Dictionary).get("weighed", false)):
				failures.append("Взвешивание из разговора с Мартой должно менять состояние обоза")
			if not tracker.text.contains("Выберите, кто повезёт"):
				failures.append("После взвешивания подсказка должна перейти к выбору перевозчика")
			var case_data: Dictionary = LOWLAND_RELIEF.case_for(chapter, person_id)
			var route_title := str(case_data.get("options", {}).get("relief_send_court", {}).get("title", ""))
			if route_title.is_empty() or _find_button(location.get("dialogue_options"), route_title) == null:
				failures.append("Княжеские подводы должны открываться сразу после взвешивания")
			var dialogue_map := location.get("dialogue_map") as Button
			if dialogue_map == null or not dialogue_map.is_visible_in_tree():
				failures.append("Из разговора должен быть видимый прямой выход на карту")
				await _close_lowland_contact(location)
			else:
				_click(dialogue_map.get_global_rect().get_center())
				await process_frame
				if location.visible or location.get("dialogue_layer").visible:
					failures.append("Один клик по кнопке «К карте» должен закрывать разговор и локацию")
				if not map_root.get_transform().is_equal_approx(before_visit):
					failures.append("При прямом выходе из разговора масштаб и положение карты должны сохраняться")
				if not granary.has_focus():
					failures.append("С клавиатуры после выхода должно быть можно продолжить с метки амбара")
			await _click_tracked_task(app, ["granary", "market", "embassy"])
			continue
		elif location_id == "market":
			var choices := location.get("dialogue_options") as Control
			var scroll := location.get("dialogue_scroll") as ScrollContainer
			var route := _find_button(choices, "Поручить доставку Ярине")
			if route == null or not route.disabled or not route.text.contains("6 мер зерна") or not route.text.contains("3 ед. древесины") or not route.text.contains("около 20 дней") or not route.text.contains("Нужно ещё 1 меру зерна и 2 ед. древесины"):
				failures.append("На доставке Ярины должны быть видны цена, срок и обе недостающие суммы")
			if route != null:
				await _click_secretary_choice(choices, scroll, "Поручить доставку Ярине")
			var delivery: Dictionary = chapter.facts.get("lowland_relief", {})
			if delivery.has("route") or chapter.resources["grain"] != 5 or chapter.resources["wood"] != 1:
				failures.append("Нажатие на недоступную доставку не должно списывать запасы")
			chapter.resources["grain"] = grain_before
			chapter.resources["wood"] = wood_before
		else:
			var introduction: Label = location.get("dialogue_introduction")
			if introduction.text.contains("дали мне место в совете"):
				failures.append("Раннее знакомство с Варданом не должно раскрывать позднюю сделку")
			await _click_lowland_option(location, chapter, person_id, "relief_send_river")
		await _close_lowland_contact(location)
		if location_id == "market" and not map_root.get_transform().is_equal_approx(before_visit):
			failures.append("Обычный выход из локации тоже должен сохранять вид карты")
	var order: Dictionary = chapter.facts.get("lowland_relief", {})
	if order.get("route") != "river" or chapter.facts.has("vardan_relief_leverage"):
		failures.append("Осмотр трёх мест не должен заключать сделку до выбора речной доставки")
	else:
		var before_detour := map_root.get_transform()
		var secretary := app.get("cases_button") as Button
		_click(secretary.get_global_rect().get_center())
		await process_frame
		await _click_secretary_choice(app.get("secretary_case_body"), app.get("secretary_scroll"), "Заплатить плотникам")
		var secretary_close := app.get("secretary_close_button") as Button
		_click(secretary_close.get_global_rect().get_center())
		await process_frame
		if not tracker.is_visible_in_tree() or not tracker.text.contains("Лодки Вардана") or not tracker.text.contains("конец марта"):
			failures.append("После другого дела задача должна напомнить перевозчика и дату доставки")
		if not map_root.get_transform().is_equal_approx(before_detour):
			failures.append("Канцелярия не должна сбрасывать вид карты в процессе открытого дела")
		chapter.state_treasury = 1
		var advance: Button = app.get("advance_button")
		_click(advance.get_global_rect().get_center())
		await process_frame
		var report: Control = app.get("period_report_panel")
		if not report.visible or chapter.facts.get("vardan_relief_leverage") != "supplied":
			failures.append("Приход лодок должен отражаться после завершения реального хода")
		if report.visible:
			_press_key(KEY_ESCAPE)
			await process_frame
		if not tracker.text.contains("расписка Гаврилы"):
			failures.append("По прибытии обоза карта должна указать, где взять расписку")
		if await _open_map_contact(app, "embassy", "vardan"):
			var case_data: Dictionary = LOWLAND_RELIEF.case_for(chapter, "vardan")
			var repay_title := str(case_data.get("options", {}).get("relief_repay", {}).get("title", ""))
			var repay := _find_button(location.get("dialogue_options"), repay_title) if not repay_title.is_empty() else null
			if repay == null or not repay.disabled or not repay.text.contains("5 монет") or not repay.text.contains("Нужно ещё 4 монеты"):
				failures.append("Видимая цена долга и нехватка денег должны различаться")
			if repay != null:
				await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), repay_title)
				if chapter.state_treasury != 1 or chapter.facts.get("vardan_relief_leverage") != "supplied":
					failures.append("Нажатие на недоступную выплату не должно менять долг и казну")
			await _click_lowland_option(location, chapter, "vardan", "relief_grant_berth")
			if chapter.facts.get("vardan_relief_leverage") != "berth" or chapter.state_treasury != 1:
				failures.append("Ответ у посольского двора должен открыть причал и закрыть долг")
			await _close_lowland_contact(location)
		for step in range(2):
			_click(advance.get_global_rect().get_center())
			await process_frame
			if report.visible:
				_press_key(KEY_ESCAPE)
				await process_frame
		await _click_tracked_task(app, ["granary"])
		if await _open_map_contact(app, "granary", "granary_keeper"):
			await _click_lowland_option(location, chapter, "granary_keeper", "relief_read_receipt")
			var answer: Label = location.get("dialogue_answer")
			if not answer.visible or not answer.text.contains("Гаврила"):
				failures.append("У Марты должна открываться расписка даже после нескольких периодов")
			await _close_lowland_contact(location)
		if tracker.visible:
			failures.append("После расчета и чтения расписки завершенная задача должна уйти с карты")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")
	map.call("reset_overview")

func _check_granary_roof_from_marta(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка протечки через разговор с Мартой")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var roof := report.get("secretary_button") as Button
	if not report.visible or not roof.is_visible_in_tree() or roof.text != "К делу о протечке":
		failures.append("Во втором периоде сводка должна отдельно предлагать дело о протечке")
	else:
		_click(roof.get_global_rect().get_center())
		await process_frame
		var location := app.get("location_scene") as Control
		if report.visible or not location.visible or location.get("active_person") != "granary_keeper" \
			or location.get("active_case_id") != "granary_roof" or not location.get("dialogue_layer").visible:
			failures.append("Протечка должна открываться в личном разговоре с Мартой у амбаров")
		else:
			var event := chapter.story_timeline.contextual_definition(chapter, "granary_roof")
			var inspect := str(event.get("choices", {}).get("inspect", ""))
			var fatigue_before := chapter.ruler_fatigue
			var relief_before: Dictionary = chapter.facts.get(LOWLAND_RELIEF.CASE_ID, {}).duplicate(true)
			var choices_before := chapter.story_timeline.resolved.size()
			await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), inspect)
			if chapter.story_timeline.resolved.get("granary_roof", {}).get("choice") != "inspect" \
				or chapter.story_timeline.resolved.size() != choices_before + 1:
				failures.append("Решение Марты должно записывать одно каноническое решение granary_roof")
			if chapter.ruler_fatigue != fatigue_before + 4 \
				or chapter.facts.get(LOWLAND_RELIEF.CASE_ID, {}) != relief_before:
				failures.append("Разговор о крыше должен один раз учитывать усталость и не решать вместо него дело о доставке зерна")
			var answer := location.get("dialogue_answer") as Label
			if not answer.visible or answer.text != chapter.story_timeline.outcome("granary_roof"):
				failures.append("В разговоре с Мартой должен сразу появляться канонический результат спасения накладных")
			var roof_save := CampaignSaveService.load_campaign(autosave_path)
			if roof_save == null or not bool(roof_save.facts.get("bridge_receipt_found", false)) \
				or roof_save.story_timeline.resolved.get("granary_roof", {}).get("choice") != "inspect":
				failures.append("Спасённая у Марты накладная должна сразу попадать в реальное автосохранение")
			var followup := _find_button(location.get("dialogue_options"), "Открыть дело о зимнем обозе")
			if followup == null:
				failures.append("Из результата Марты нужна явная кнопка к делу о зимнем обозе")
			else:
				var funds_before_navigation := chapter.state_treasury
				var fatigue_before_navigation := chapter.ruler_fatigue
				await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), "Открыть дело о зимнем обозе")
				var search_body := app.get("secretary_case_body") as Control
				var search_scroll := app.get("secretary_scroll") as ScrollContainer
				if location.visible or str(app.get("secretary_page")) != "winter_search" \
					or not app.get("secretary_panel").visible:
					failures.append("Переход из результата Марты должен открывать отдельную страницу расследования")
				for caption: String in ["К Дарену за выпиской караула", "К Ладе за помощью с семьёй возчика", "Искать Самуила на карте", "Пригласить Самуила через канцелярию"]:
					if _find_button(search_body, caption) == null:
						failures.append("Поиск зимнего обоза должен сохранять доступный путь «%s»" % caption)
				await _click_secretary_choice(search_body, search_scroll, "Накладная из старого амбара")
				_check_selected_winter_evidence(app, chapter, "convoy_receipt")
				await _click_secretary_choice(search_body, search_scroll, "← К делу о зимнем обозе")
				await _click_secretary_choice(search_body, search_scroll, "К Дарену за выпиской караула")
				if not location.visible or location.get("location_id") != "barracks" or location.get("active_person") != "daren" \
					or location.get("active_case_id") != WINTER_CONVOY.CASE_ID:
					failures.append("Прямая кнопка расследования должна открывать Дарена с нужной сверкой, без промежуточного выбора на карте")
				if chapter.facts.has("winter_convoy_method") or bool(chapter.facts.get("bridge_gate_log_copied", false)) \
					or chapter.state_treasury != funds_before_navigation or chapter.ruler_fatigue != fatigue_before_navigation:
					failures.append("Просмотр накладной и переход к Дарену не должны заранее выбирать сверку или расходовать средства и силы")
				await _click_winter_option(location, chapter, "daren", "winter_guard")
				var arranged_save := CampaignSaveService.load_campaign(autosave_path)
				if arranged_save == null or arranged_save.facts.get("winter_convoy_method") != "gate" \
					or not bool(arranged_save.facts.get("bridge_gate_log_copied", false)) or arranged_save.facts.has("bridge_testimony"):
					failures.append("Фактическая сверка караула должна автосохранять выписку и назначенную, но ещё не состоявшуюся встречу")
				await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), "Проверить дату встречи")
				var meeting_date := str(WINTER_CONVOY.tracking(chapter).get("meeting_date", ""))
				var waiting_labels: Array[String] = []
				_collect_visible_label_text(search_body, waiting_labels)
				if str(app.get("secretary_page")) != "winter_search" or meeting_date.is_empty() \
					or not "\n".join(waiting_labels).contains(meeting_date) or not meeting_date.contains("апреля"):
					failures.append("Результат сверки должен вести к названной дате встречи, а не только к номеру периода")
				if _find_button(search_body, "К Самуилу в храм") != null or WINTER_CONVOY.samuil_present(chapter):
					failures.append("Проверка даты не должна открывать Самуила до назначенной встречи")
			var fatigue_after := chapter.ruler_fatigue
			var record: Dictionary = chapter.story_timeline.resolved.get("granary_roof", {}).duplicate(true)
			if location.visible:
				await _close_lowland_contact(location)
			else:
				app.call("_close_secretary")
			app.call("_on_illustrated_building_selected", &"granary")
			await process_frame
			var actor := (location.get("person_actors") as Dictionary).get("granary_keeper") as Control
			if actor == null:
				failures.append("После решения протечки Марта должна оставаться доступна у амбаров")
			else:
				_click(actor.get_global_rect().get_center())
				await process_frame
				if chapter.ruler_fatigue != fatigue_after or chapter.story_timeline.resolved.get("granary_roof", {}) != record \
					or _find_button(location.get("dialogue_options"), inspect) != null:
					failures.append("Повторный вход к Марте не должен повторять выбор, расход усталости или запись результата")
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")
	app.get("illustrated_map").reset_overview()

func _check_dead_prince_order_from_report(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "granary_roof", "inspect")
	chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка грамоты о переводе")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var action := report.get("secretary_button") as Button
	if not report.visible or not action.is_visible_in_tree() or action.text != "К грамоте о переводе":
		failures.append("Сводка третьего периода должна вести к грамоте о переводе Ильи")
	else:
		var fatigue_before := chapter.ruler_fatigue
		var previous_investigation: Variant = chapter.facts.get("second_seal_investigation")
		_click(action.get_global_rect().get_center())
		await process_frame
		var location := app.get("location_scene") as Control
		if report.visible or not location.visible or location.get("location_id") != "barracks" \
			or location.get("active_person") != "daren" or location.get("active_case_id") != "dead_prince_order" \
			or not location.get("dialogue_layer").visible:
			failures.append("Грамота о переводе должна открываться в разговоре с Дареном в казармах")
		if chapter.facts.get("second_seal_investigation") != previous_investigation \
			or chapter.story_timeline.resolved.has("dead_prince_order") or chapter.ruler_fatigue != fatigue_before:
			failures.append("Переход из сводки к Дарену не должен автоматически выбирать способ розыска")
		var event := chapter.story_timeline.contextual_definition(chapter, "dead_prince_order")
		var quiet := str(event.get("choices", {}).get("quiet", ""))
		var resolved_before := chapter.story_timeline.resolved.size()
		await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), quiet)
		if chapter.story_timeline.resolved.get("dead_prince_order", {}).get("choice") != "quiet" \
			or chapter.story_timeline.resolved.size() != resolved_before + 1 \
			or chapter.facts.get("second_seal_investigation") != "quiet" or chapter.ruler_fatigue != fatigue_before + 4:
			failures.append("Личный выбор у Дарена должен один раз записывать каноническое решение о грамоте и его усталость")
		var answer := location.get("dialogue_answer") as Label
		if not answer.visible or answer.text != chapter.story_timeline.outcome("dead_prince_order"):
			failures.append("У Дарена должен сразу появляться канонический результат выбранной проверки")
		var fatigue_after := chapter.ruler_fatigue
		var record: Dictionary = chapter.story_timeline.resolved.get("dead_prince_order", {}).duplicate(true)
		await _close_lowland_contact(location)
		app.call("_on_illustrated_building_selected", &"barracks")
		await process_frame
		var daren := (location.get("person_actors") as Dictionary).get("daren") as Control
		if daren == null:
			failures.append("После выбора по грамоте Дарен должен оставаться доступен в казармах")
		else:
			_click(daren.get_global_rect().get_center())
			await process_frame
			if chapter.ruler_fatigue != fatigue_after or chapter.story_timeline.resolved.get("dead_prince_order", {}) != record \
				or _find_button(location.get("dialogue_options"), quiet) != null:
				failures.append("Повторный разговор с Дареном не должен повторять решение о грамоте или расход сил")
	app.call("_close_location_scene")
	app.call("_open_secretary")
	await process_frame
	await _check_seal_dossier(app)
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")
	app.get("illustrated_map").reset_overview()

func _check_winter_convoy_from_map(app: Node, original: WorldState, through_family: bool = false) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка цепочки зимнего обоза")
	await process_frame
	var tracker := app.get("tracked_task_button") as Button
	var switch := app.get("task_switch_button") as Button
	if tracker == null or switch == null or switch.visible:
		failures.append("До находки накладной переключать единственное дело не требуется")
	var secretary := app.get("cases_button") as Button
	_click(secretary.get_global_rect().get_center())
	var event := chapter.story_timeline.contextual_definition(chapter, "granary_roof")
	await _click_secretary_choice(app.get("secretary_case_body"), app.get("secretary_scroll"), event["choices"]["inspect"])
	if through_family:
		await _click_secretary_choice(app.get("secretary_case_body"), app.get("secretary_scroll"), "Искать Самуила на карте")
		if app.get("secretary_panel").visible or not tracker.text.contains("Пропавший зимний обоз"):
			failures.append("Ссылка после находки должна открыть именно расследование на карте")
	else:
		var secretary_close := app.get("secretary_close_button") as Button
		_click(secretary_close.get_global_rect().get_center())
	await process_frame
	var winter_title := str(WINTER_CONVOY.tracking(chapter).get("title", ""))
	var relief_title := str(LOWLAND_RELIEF.tracking(chapter).get("title", ""))
	if winter_title.is_empty() or relief_title.is_empty() or switch == null or not switch.is_visible_in_tree():
		failures.append("Найденная накладная должна открыть второе дело на карте")
	else:
		if not root.get_visible_rect().encloses(switch.get_global_rect()) or tracker.get_global_rect().intersects(switch.get_global_rect()):
			failures.append("Полоса дела и переключатель должны иметь отдельные видимые области")
		var before_switch := tracker.text
		_click(switch.get_global_rect().get_center())
		await process_frame
		if tracker.text == before_switch or (not tracker.text.contains(winter_title) and not tracker.text.contains(relief_title)):
			failures.append("Переключатель должен менять видимое дело")
		if not tracker.text.contains(winter_title):
			_click(switch.get_global_rect().get_center())
			await process_frame
		await _click_tracked_task(app, ["barracks", "castle"])
		var location := app.get("location_scene") as Control
		var contact_location := "castle" if through_family else "barracks"
		var contact := "sister" if through_family else "daren"
		var first_option := "winter_lada" if through_family else "winter_guard"
		var method := "family" if through_family else "gate"
		if await _open_map_contact(app, contact_location, contact, "winter_convoy"):
			await _click_winter_option(location, chapter, contact, first_option)
			await _close_lowland_contact(location)
			if chapter.facts.get("winter_convoy_method") != method or WINTER_CONVOY.tracking(chapter).get("stage") != "waiting":
				failures.append("После разговора подсказка должна вести к назначенной встрече")
			var advance := app.get("advance_button") as Button
			var report := app.get("period_report_panel") as Control
			for cycle in range(chapter.calendar.cycle, chapter.story_timeline.opening_cycle("east_gate_witness")):
				_click(advance.get_global_rect().get_center())
				await process_frame
				if report.visible and chapter.calendar.cycle < chapter.story_timeline.opening_cycle("east_gate_witness"):
					_press_key(KEY_ESCAPE)
					await process_frame
			if not report.visible:
				app.call("_open_period_report")
				await process_frame
			var testimony_before: Variant = chapter.facts.get("bridge_testimony")
			if await _open_latest_report_contact(report, "К Самуилу в храм"):
				if report.visible or not location.visible or location.get("location_id") != "temple" \
					or location.get("active_person") != "samuil" or location.get("active_case_id") != WINTER_CONVOY.CASE_ID \
					or not location.get("dialogue_layer").visible:
					failures.append("Кнопка сводки должна сразу открывать разговор с Самуилом в храме по делу зимнего обоза")
				if chapter.facts.get("bridge_testimony") != testimony_before or chapter.story_timeline.resolved.has("east_gate_witness"):
					failures.append("Открытие разговора из сводки не должно выбирать показание за игрока")
				var testimony := "seal" if through_family else "public"
				await _click_winter_option(location, chapter, "samuil", "winter_testimony_" + testimony)
				if not location.get("dialogue_answer").visible:
					failures.append("Результат разговора с Самуилом должен быть виден сразу")
				var testimony_save := CampaignSaveService.load_campaign(autosave_path)
				if testimony_save == null or testimony_save.facts.get("bridge_testimony") != ("sealed" if through_family else "public"):
					failures.append("Выбранное показание должно сразу попадать в настоящее автосохранение")
				var fatigue_after_testimony := chapter.ruler_fatigue
				var testimony_record: Dictionary = chapter.story_timeline.resolved.get("east_gate_witness", {}).duplicate(true)
				await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), "Открыть запись о показании")
				_check_selected_winter_evidence(app, chapter, "witness_testimony" if through_family else "public_witness_testimony")
				await _click_secretary_choice(app.get("secretary_case_body"), app.get("secretary_scroll"), "← К делу о зимнем обозе")
				if chapter.ruler_fatigue != fatigue_after_testimony or chapter.story_timeline.resolved.get("east_gate_witness", {}) != testimony_record:
					failures.append("Чтение собственной записи о показании не должно повторять решение или его последствия")
				app.call("_close_secretary")
				if chapter.facts.get("bridge_testimony") != ("sealed" if through_family else "public") or not WINTER_CONVOY.tracking(chapter).is_empty():
					failures.append("Решение в храме должно сохранить показание и закрыть поиск")
				if through_family and chapter.facts.get("bridge_witness_refuge") != "safe_house":
					failures.append("Семья должна получить обещанное укрытие после закрытого разговора в храме")
				var reopen := app.get("period_report_button") as Button
				_click(reopen.get_global_rect().get_center())
				await process_frame
				if not report.visible or report.get("map_followup_button").is_visible_in_tree():
					failures.append("После показания Самуила из повторно открытых итогов должен исчезнуть переход к завершённому разговору")
				if report.visible:
					_press_key(KEY_ESCAPE)
					await process_frame
				if switch.visible or not tracker.text.contains(relief_title):
					failures.append("После разговора карта должна вернуться к оставшемуся делу Гаврилы")
				await _click_tracked_task(app, ["granary"])
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")
	app.get("illustrated_map").reset_overview()

func _check_winter_convoy_secretary_fallback(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "granary_roof", "inspect")
	while chapter.calendar.cycle < 4:
		chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка поиска Самуила через канцелярию")
	app.call("_open_secretary")
	await process_frame
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var testimony_before: Variant = chapter.facts.get("bridge_testimony")
	var witness := chapter.story_timeline.contextual_definition(chapter, "east_gate_witness")
	if _find_button(body, "Разыскать Самуила") == null:
		failures.append("Без найденной зацепки в четвёртом периоде канцелярия должна предлагать разыскать Самуила")
	for caption: String in witness.get("choices", {}).values():
		if _find_button(body, caption) != null:
			failures.append("Пока Самуил не найден, канцелярия не должна предлагать решения о его показании")
	await _click_secretary_choice(body, scroll, "Разыскать Самуила")
	if str(app.get("secretary_page")) != "winter_search" or not app.get("secretary_panel").visible \
		or _find_button(body, "Пригласить Самуила через канцелярию") == null:
		failures.append("Поиск Самуила должен открывать отдельную страницу с действием канцелярии")
	if chapter.facts.has("winter_convoy_method") or chapter.facts.get("bridge_testimony") != testimony_before \
		or chapter.story_timeline.resolved.has("east_gate_witness"):
		failures.append("Открытие страницы поиска не должно выбирать способ расследования или показание")
	for caption: String in witness.get("choices", {}).values():
		if _find_button(body, caption) != null:
			failures.append("Страница поиска не должна подменять личный разговор с Самуилом готовыми решениями")
	await _click_secretary_choice(body, scroll, "Пригласить Самуила через канцелярию")
	if chapter.facts.get("winter_convoy_method") != "secretary" \
		or bool(chapter.facts.get("bridge_gate_log_copied", false)):
		failures.append("Поиск через канцелярию должен сохранять отдельный способ secretary без выписки из караульной книги")
	if chapter.facts.get("bridge_testimony") != testimony_before or chapter.story_timeline.resolved.has("east_gate_witness"):
		failures.append("Приглашение Самуила не должно заранее принимать его показание")
	await _click_secretary_choice(body, scroll, "К Самуилу в храм")
	var location := app.get("location_scene") as Control
	if app.get("secretary_panel").visible or not location.visible or location.get("location_id") != "temple" \
		or location.get("active_person") != "samuil" or location.get("active_case_id") != WINTER_CONVOY.CASE_ID \
		or not location.get("dialogue_layer").visible:
		failures.append("После приглашения ссылка должна вести прямо к личному разговору с Самуилом в храме")
	if chapter.facts.get("bridge_testimony") != testimony_before or chapter.story_timeline.resolved.has("east_gate_witness"):
		failures.append("Переход из поиска в храм должен оставлять решение о показании игроку")
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")
	app.get("illustrated_map").reset_overview()

func _check_selected_winter_evidence(app: Node, chapter: WorldState, evidence_id: String, back_caption: String = "← К делу о зимнем обозе") -> void:
	var body := app.get("secretary_case_body") as Control
	var picker := body.get_node_or_null("SealDossierEvidence") as OptionButton
	var entries := SEAL_CASE_FILE.entries(chapter)
	var expected := -1
	for index in entries.size():
		if entries[index].get("id") == evidence_id:
			expected = index
			break
	if str(app.get("secretary_page")) != "dossier" or picker == null or expected < 0 or picker.selected != expected:
		failures.append("Переход к улике должен сразу выбирать правильную запись %s в досье" % evidence_id)
		return
	var detail := body.get_node_or_null("SealEvidenceText") as Label
	var status := body.get_node_or_null("SealEvidenceStatus") as Label
	if detail == null or status == null or detail.text != entries[expected]["text"] or status.text != entries[expected]["status"] \
		or _find_button(body, back_caption) == null:
		failures.append("Досье должно показывать текст и статус записи %s с возвратом «%s»" % [evidence_id, back_caption])
	var visible_text: Array[String] = []
	_collect_visible_label_text(body, visible_text)
	var visible_entries := 0
	for entry: Dictionary in entries:
		if visible_text.has(str(entry["text"])):
			visible_entries += 1
	if visible_entries != 1 or not root.get_visible_rect().encloses((app.get("secretary_panel") as Control).get_global_rect()) \
		or (app.get("secretary_scroll") as ScrollContainer).get_h_scroll_bar().visible:
		failures.append("При переходе к записи %s должна быть открыта только одна читаемая запись без горизонтальной прокрутки" % evidence_id)

func _click_winter_option(location: Control, state: WorldState, person_id: String, option_id: String) -> void:
	var case_data: Dictionary = WINTER_CONVOY.case_for(state, person_id)
	var title := str(case_data.get("options", {}).get(option_id, {}).get("title", ""))
	if title.is_empty():
		failures.append("В расследовании должно быть доступно действие %s" % option_id)
		return
	await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), title)

func _check_middle_story_report_routes(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "granary_roof", "inspect")
	while chapter.calendar.cycle < 4:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "east_gate_witness", "public")
	while chapter.calendar.cycle < 8:
		chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка записки Саввы")
	await process_frame
	var advance := app.get("advance_button") as Button
	var report := app.get("period_report_panel") as Control
	var location := app.get("location_scene") as Control
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	_click(advance.get_global_rect().get_center())
	await process_frame
	var note := report.get("secretary_button") as Button
	if chapter.calendar.cycle != 9 or not report.visible or not note.is_visible_in_tree() or note.text != "К записке Саввы":
		failures.append("Настоящая девятая сводка должна предложить переход к записке Саввы")
	else:
		var fatigue_before := chapter.ruler_fatigue
		var treasury_before := chapter.state_treasury
		_click(note.get_global_rect().get_center())
		await process_frame
		if report.visible or not location.visible or location.get("location_id") != "temple" \
			or location.get("active_person") != "chaplain" or location.get("active_case_id") != "savva_at_chapel" \
			or not location.get("dialogue_layer").visible:
			failures.append("Записку Саввы из сводки должен лично передавать Лука в храме")
		if chapter.story_timeline.resolved.has("savva_at_chapel") or chapter.ruler_fatigue != fatigue_before \
			or chapter.state_treasury != treasury_before:
			failures.append("Открытие записки у Луки должно оставлять выбор и его последствия игроку")
		var event := chapter.story_timeline.contextual_definition(chapter, "savva_at_chapel")
		await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), str(event["choices"]["safe_passage"]))
		var meeting: Dictionary = chapter.story_timeline.resolved.get("savva_at_chapel", {}).duplicate(true)
		var meeting_save := CampaignSaveService.load_campaign(autosave_path)
		if meeting.get("choice") != "safe_passage" or not location.get("dialogue_answer").visible \
			or meeting_save == null or meeting_save.story_timeline.resolved.get("savva_at_chapel", {}).get("choice") != "safe_passage":
			failures.append("Письменная гарантия Савве должна сразу показать результат и попасть в настоящее автосохранение")
		var fatigue_after := chapter.ruler_fatigue
		var resources_after := chapter.resources.duplicate(true)
		await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), "Открыть запись о встрече с Саввой")
		_check_selected_winter_evidence(app, chapter, "savva_account", "← К делам канцелярии")
		await _click_secretary_choice(body, scroll, "← К делам канцелярии")
		if app.get("secretary_page") != "agenda" or chapter.ruler_fatigue != fatigue_after or chapter.resources != resources_after \
			or chapter.story_timeline.resolved.get("savva_at_chapel", {}) != meeting:
			failures.append("Чтение записи о Савве и возврат должны сохранять единственный сделанный выбор без новых затрат")
		app.call("_close_secretary")
		await process_frame
		_click(advance.get_global_rect().get_center())
		await process_frame
		var grain_link := report.get("secretary_button") as Button
		if chapter.calendar.cycle != 10 or not report.visible or not grain_link.is_visible_in_tree() or grain_link.text != "К найденному зерну":
			failures.append("После гарантии Савве десятая сводка должна вести к найденному зерну")
		var household_before: Dictionary = chapter.facts.get(WITNESS_HOUSEHOLD.CASE_ID, {}).duplicate(true)
		var ruta_fatigue_before := chapter.ruler_fatigue
		var ruta_treasury_before := chapter.state_treasury
		if await _open_latest_report_contact(report, "К Руте в храм"):
			if report.visible or not location.visible or location.get("location_id") != "temple" \
				or location.get("active_person") != "ruta" or location.get("active_case_id") != WITNESS_HOUSEHOLD.CASE_ID:
				failures.append("Первый переход к Руте из десятой сводки должен сразу открывать её разговор в храме")
			if chapter.facts.get(WITNESS_HOUSEHOLD.CASE_ID, {}) != household_before \
				or chapter.ruler_fatigue != ruta_fatigue_before or chapter.state_treasury != ruta_treasury_before:
				failures.append("Первый переход к Руте не должен заранее выслушивать её или выбирать помощь")
			await _close_lowland_contact(location)
		app.call("_open_period_report")
		await process_frame
		var grain_before := int(chapter.resources["grain"])
		var grain_fatigue_before := chapter.ruler_fatigue
		await _click_grain_report_case(app, report, "К найденному зерну", "grain_restitution", "Запечатать мешки у судей")
		if chapter.story_timeline.resolved.has("grain_restitution") or chapter.resources["grain"] != grain_before \
			or chapter.ruler_fatigue != grain_fatigue_before:
			failures.append("Переход к найденному зерну должен открыть дело без автоматического распоряжения мешками")
		await _click_secretary_choice(body, scroll, "Запечатать мешки у судей")
		var custody: Dictionary = chapter.story_timeline.resolved.get("grain_restitution", {}).duplicate(true)
		var custody_save := CampaignSaveService.load_campaign(autosave_path)
		if custody.get("choice") != "court" or body.get_node_or_null("StoryResult") == null \
			or custody_save == null or custody_save.story_timeline.resolved.get("grain_restitution", {}).get("choice") != "court":
			failures.append("Законное хранение найденного зерна должно показать результат и сразу сохраниться")
		var custody_fatigue := chapter.ruler_fatigue
		var custody_resources := chapter.resources.duplicate(true)
		await _click_secretary_choice(body, scroll, "Открыть запись о найденном зерне")
		_check_selected_winter_evidence(app, chapter, "grain_custody", "← К распоряжению о деле")
		await _click_secretary_choice(body, scroll, "← К распоряжению о деле")
		if app.get("secretary_page") != "closing_case" or body.get_node_or_null("StoryResult") == null \
			or chapter.ruler_fatigue != custody_fatigue or chapter.resources != custody_resources \
			or chapter.story_timeline.resolved.get("grain_restitution", {}) != custody:
			failures.append("Чтение записи о найденном зерне и возврат не должны повторно распоряжаться мешками")
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")
	app.get("illustrated_map").reset_overview()

func _check_witness_household_from_map(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "granary_roof", "inspect")
	chapter.conversations.choose(chapter, "granary_keeper", "relief_weigh")
	chapter.conversations.choose(chapter, "granary_keeper", "relief_send_court")
	while chapter.calendar.cycle < 4:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "east_gate_witness", "public")
	chapter.story_timeline.choose(chapter, "smiths_dispute", "seize")
	while chapter.calendar.cycle < 9:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "savva_at_chapel", "safe_passage")
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка дела Руты")
	await process_frame
	var advance := app.get("advance_button") as Button
	var report := app.get("period_report_panel") as Control
	var switch := app.get("task_switch_button") as Button
	var tracker := app.get("tracked_task_button") as Button
	var location := app.get("location_scene") as Control
	_click(advance.get_global_rect().get_center())
	await process_frame
	if report.visible:
		_press_key(KEY_ESCAPE)
		await process_frame
	var title := str(WITNESS_HOUSEHOLD.tracking(chapter).get("title", ""))
	if title.is_empty() or not switch.is_visible_in_tree():
		failures.append("К середине главы новая встреча должна быть видна рядом с незакрытой доставкой")
	else:
		if not tracker.text.contains(title):
			_click(switch.get_global_rect().get_center())
			await process_frame
		await _click_tracked_task(app, ["temple"])
		chapter.state_treasury = 4
		chapter.resources["wood"] = 1
		if await _open_map_contact(app, "temple", "ruta", "witness_household"):
			var actors: Dictionary = location.get("person_actors")
			var ruta := actors.get("ruta") as Control
			var savva := actors.get("savva") as Control
			if ruta == null or savva == null or ruta.get_global_rect().intersects(savva.get_global_rect()):
				failures.append("В храме Рута и Савва должны одновременно помещаться каждый на своём месте")
			var dialogue_options: Control = location.get("dialogue_options")
			var yarina_caption := "Спросить Ярину о работе →"
			var ruta_caption := "Вернуться к Руте →"
			if _find_button(dialogue_options, yarina_caption) != null:
				failures.append("Переход к Ярине должен открыться после того, как Рута расскажет о долге")
			await _click_household_option(location, chapter, "ruta", "witness_listen")
			var pay_label := _household_option_title(chapter, "ruta", "witness_pay")
			var pay_button := _find_button(dialogue_options, pay_label) if not pay_label.is_empty() else null
			if pay_button == null or not pay_button.disabled or not pay_button.text.contains("1 монету"):
				failures.append("Недостающая монета должна быть явно указана на недоступной кнопке помощи")
			var map: Control = app.get("illustrated_map")
			if map.get("_tracked_locations") != ["temple", "market"]:
				failures.append("На карте всё ещё должны быть отмечены храм и рынок")
			if await _click_ruta_handoff(location, yarina_caption, "market", "zlata"):
				if chapter.facts[WITNESS_HOUSEHOLD.CASE_ID].get("work_offered", false) or _find_button(dialogue_options, ruta_caption) != null:
					failures.append("По прибытии на рынок нужно дать игроку самому спросить Ярину об условиях")
				await _click_household_option(location, chapter, "zlata", "witness_ask_yarina")
				if await _click_ruta_handoff(location, ruta_caption, "temple", "ruta"):
					var record: Dictionary = chapter.facts[WITNESS_HOUSEHOLD.CASE_ID]
					if not record.get("work_offered", false) or record.has("choice") or chapter.state_treasury != 4 or chapter.resources["wood"] != 1:
						failures.append("После разговора с Яриной решение остаётся за игроком, а средства не списываются")
					var work_label := _household_option_title(chapter, "ruta", "witness_work")
					var work_button := _find_button(dialogue_options, work_label) if not work_label.is_empty() else null
					if work_button == null or not work_button.disabled:
						failures.append("После реквизиции работа должна требовать недостающее дерево")
					await _close_lowland_contact(location)
				chapter.resources["wood"] = 2
				if await _open_map_contact(app, "temple", "ruta", "witness_household"):
					await _click_household_option(location, chapter, "ruta", "witness_work")
					await _close_lowland_contact(location)
					if chapter.facts.get("witness_household", {}).get("choice") != "work" or chapter.resources["wood"] != 0:
						failures.append("Работа у Ярины должна быть подтверждена возвращением к Руте и расходом дерева")
					_click(advance.get_global_rect().get_center())
					await process_frame
					await _use_ruta_report_shortcut(app, report)
					if await _open_map_contact(app, "temple", "ruta", "witness_household"):
						await _click_household_option(location, chapter, "ruta", "witness_read_reply")
						if not location.get("dialogue_layer").visible or not location.get("dialogue_answer").visible:
							failures.append("Последствие должно появиться сразу в разговоре с Рутой")
						if (location.get("person_actors") as Dictionary).has("ruta"):
							failures.append("После ответа Руты её ушедший персонаж не должен оставаться доступным в храме")
						var reply_record: Dictionary = chapter.facts.get(WITNESS_HOUSEHOLD.CASE_ID, {}).duplicate(true)
						var reply_save := CampaignSaveService.load_campaign(autosave_path)
						if not reply_record.get("read_reply", false) or reply_save == null \
							or not reply_save.facts.get(WITNESS_HOUSEHOLD.CASE_ID, {}).get("read_reply", false) \
							or reply_save.facts.get(WITNESS_HOUSEHOLD.CASE_ID, {}).get("choice") != "work":
							failures.append("Ответ Руты о первом взносе должен сразу попадать в настоящее автосохранение")
						var reply_fatigue := chapter.ruler_fatigue
						var reply_treasury := chapter.state_treasury
						await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), "Открыть запись о долге Руты")
						_check_selected_winter_evidence(app, chapter, "ruta_debt", "← К делам канцелярии")
						await _click_secretary_choice(app.get("secretary_case_body"), app.get("secretary_scroll"), "← К делам канцелярии")
						if app.get("secretary_page") != "agenda" or chapter.ruler_fatigue != reply_fatigue \
							or chapter.state_treasury != reply_treasury or chapter.facts.get(WITNESS_HOUSEHOLD.CASE_ID, {}) != reply_record:
							failures.append("Чтение долга Руты должно вернуть в канцелярию без повторного взноса или расхода действия")
						app.call("_close_secretary")
						var reopen := app.get("period_report_button") as Button
						_click(reopen.get_global_rect().get_center())
						await process_frame
						var map_followup := report.get("map_followup_button") as Button
						if not report.visible or map_followup == null or map_followup.is_visible_in_tree():
							failures.append("В повторно открытых итогах переход должен исчезать после ответа Руты")
						if report.visible:
							_press_key(KEY_ESCAPE)
							await process_frame
						var relief_title := str(LOWLAND_RELIEF.tracking(chapter).get("title", ""))
						if switch.visible or relief_title.is_empty() or not tracker.text.contains(relief_title):
							failures.append("После возвращения к Руте карта должна показать оставшееся дело")
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")
	app.get("illustrated_map").reset_overview()

func _click_ruta_handoff(location: Control, caption: String, location_id: String, person_id: String) -> bool:
	await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), caption)
	if location.get("location_id") != location_id or location.get("active_person") != person_id \
		or location.get("active_case_id") != WITNESS_HOUSEHOLD.CASE_ID or not location.get("dialogue_layer").visible:
		failures.append("Кнопка «%s» должна открыть разговор по делу Руты в нужной локации" % caption)
		return false
	return true

func _use_ruta_report_shortcut(app: Node, report: Control) -> void:
	var map_followup := report.get("map_followup_button") as Button
	if not report.visible or map_followup == null or not map_followup.is_visible_in_tree():
		failures.append("Итоги с ответом Руты должны предложить переход к ней на карте")
		if report.visible:
			_press_key(KEY_ESCAPE)
			await process_frame
		await _click_tracked_task(app, ["temple"])
		return
	var previous := report.get("previous_button") as Button
	_click(previous.get_global_rect().get_center())
	await process_frame
	if map_followup.is_visible_in_tree():
		failures.append("Архивная страница итогов не должна предлагать переход к Руте")
	var next := report.get("next_button") as Button
	_click(next.get_global_rect().get_center())
	await process_frame
	if not map_followup.is_visible_in_tree() or map_followup.text != "К Руте на карте":
		failures.append("На текущей странице должен быть переход «К Руте на карте»")
		_press_key(KEY_ESCAPE)
		await process_frame
		await _click_tracked_task(app, ["temple"])
		return
	_click(map_followup.get_global_rect().get_center())
	await create_timer(0.44).timeout
	var map := app.get("illustrated_map") as Control
	if report.visible or app.get("tracked_task_id") != "witness" or map.get("_tracked_locations") != ["temple"]:
		failures.append("Переход из итогов должен открыть выбранное дело и подсветить храм")

func _household_option_title(state: WorldState, person_id: String, option_id: String) -> String:
	var case_data: Dictionary = WITNESS_HOUSEHOLD.case_for(state, person_id)
	return str(case_data.get("options", {}).get(option_id, {}).get("title", ""))

func _click_household_option(location: Control, state: WorldState, person_id: String, option_id: String) -> void:
	var title := _household_option_title(state, person_id, option_id)
	if title.is_empty():
		failures.append("В деле Руты должно быть доступно действие %s" % option_id)
		return
	await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), title)

func _click_tracked_task(app: Node, expected_locations: Array[String]) -> void:
	var tracker := app.get("tracked_task_button") as Button
	if tracker == null or not tracker.is_visible_in_tree():
		failures.append("Текущая задача должна быть доступна на карте")
		return
	_click(tracker.get_global_rect().get_center())
	await create_timer(0.44).timeout
	var map := app.get("illustrated_map") as Control
	var locations: Array = map.get("_tracked_locations")
	if locations.size() != expected_locations.size() or not expected_locations.all(func(id: String) -> bool: return id in locations):
		failures.append("На карте должны быть подсвечены только места текущей задачи: %s" % [expected_locations])

func _open_map_contact(app: Node, location_id: String, person_id: String, case_id: String = "lowland_relief") -> bool:
	var map: Control = app.get("illustrated_map")
	var marker: Button = (map.get("_markers") as Dictionary).get(location_id)
	if marker == null or marker.icon == null:
		failures.append("На карте должна быть заметна встреча для обоза в локации %s" % location_id)
		return false
	_click(marker.get_global_rect().get_center())
	await process_frame
	await process_frame
	var location: Control = app.get("location_scene")
	var actor: Control = (location.get("person_actors") as Dictionary).get(person_id)
	if not location.visible or actor == null:
		failures.append("Метка на карте должна вести к собеседнику %s" % person_id)
		return false
	_click(actor.get_global_rect().get_center())
	await process_frame
	if not location.get("dialogue_layer").visible or location.get("active_case_id") != case_id:
		failures.append("Первая реплика %s должна открывать дело %s" % [person_id, case_id])
		return false
	return true

func _click_lowland_option(location: Control, state: WorldState, person_id: String, option_id: String) -> void:
	var case_data: Dictionary = LOWLAND_RELIEF.case_for(state, person_id)
	var title := str(case_data.get("options", {}).get(option_id, {}).get("title", ""))
	if title.is_empty():
		failures.append("В деле об обозе отсутствует действие %s" % option_id)
		return
	await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), title)

func _close_lowland_contact(location: Control) -> void:
	if location.get("dialogue_layer").visible:
		var dialogue_close: Button = location.get("dialogue_close")
		_click(dialogue_close.get_global_rect().get_center())
		await process_frame
	var navigation_back: Button = location.get("navigation_back")
	_click(navigation_back.get_global_rect().get_center())
	await process_frame

func _chapter_with_recovered_grain() -> WorldState:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "granary_roof", "inspect")
	while chapter.calendar.cycle < 4:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "east_gate_witness", "seal")
	while chapter.calendar.cycle < 9:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "savva_at_chapel", "safe_passage")
	chapter.advance_period()
	return chapter

func _check_grain_restitution_in_secretary(app: Node, original: WorldState) -> void:
	var chapter := _chapter_with_recovered_grain()
	app.set("state", chapter)
	app.call("_refresh_ui", "В канцелярии новое дело")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var initial_case := report.get("secretary_button") as Button
	var initial_previous := report.get("previous_button") as Button
	var initial_next := report.get("next_button") as Button
	if not report.visible or not initial_case.is_visible_in_tree() or initial_case.text != "К найденному зерну":
		failures.append("После встречи с Саввой следующая сводка должна вести к найденному зерну")
	_click(initial_previous.get_global_rect().get_center())
	await process_frame
	if initial_case.is_visible_in_tree():
		failures.append("Архивная сводка не должна предлагать распоряжение найденным зерном")
	_click(initial_next.get_global_rect().get_center())
	await process_frame
	var grain_before := int(chapter.resources["grain"])
	var fatigue_before := chapter.ruler_fatigue
	await _click_grain_report_case(app, report, "К найденному зерну", "grain_restitution", "Запечатать мешки у судей")
	if chapter.story_timeline.resolved.has("grain_restitution") or int(chapter.resources["grain"]) != grain_before \
		or chapter.ruler_fatigue != fatigue_before:
		failures.append("Переход из сводки к найденным мешкам не должен выбирать их получателя или тратить действие")
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	await _click_secretary_choice(body, scroll, "Запечатать мешки у судей")
	var receipt := body.get_node_or_null("StoryResult") as Label
	if receipt == null or not receipt.text.contains("опечатает мешки") or not receipt.text.contains("через 2 периода"):
		failures.append("Передача мешков судьям должна указать срок до слушания")
	if _find_button(body, "Вернуть найденное зерно") != null:
		failures.append("После приказа другие способы распорядиться зерном должны исчезнуть")
	app.call("_close_secretary")
	app.call("_on_advance_period")
	await process_frame
	var labels: Array[String] = []
	await _expand_period_details(report)
	_collect_label_text(report, labels)
	if not report.visible or not str(labels).contains("Судебный писец опечатал шесть мер"):
		failures.append("Сводка должна подтвердить, что судьи приняли мешки")
	app.call("_close_period_report")
	app.call("_on_advance_period")
	await process_frame
	labels.clear()
	await _expand_period_details(report)
	_collect_label_text(report, labels)
	if not str(labels).contains("Кому отдать зерно со спорного склада"):
		failures.append("Сводка должна сообщить, когда суд готов разобрать дело")
	var report_case := report.get("secretary_button") as Button
	var previous := report.get("previous_button") as Button
	var next := report.get("next_button") as Button
	_click(previous.get_global_rect().get_center())
	await process_frame
	if report_case.is_visible_in_tree():
		failures.append("Архив итогов не должен открывать текущее дело о зерне")
	_click(next.get_global_rect().get_center())
	await process_frame
	if report_case.text in ["К делу о детской", "К делу о людях у пристани"]:
		await _check_family_before_grain_hearing(app, report, chapter)
	chapter.state_treasury = 1
	await _click_grain_report_case(app, report, "К суду о зерне", "grain_debt_hearing", "Все шесть мер хозяину")
	if chapter.state_treasury != 1 or chapter.facts.has("grain_debt_verdict"):
		failures.append("Переход из сводки должен только открыть слушание")
	var paid_choice := _find_button(body, "Все шесть мер деревням")
	if paid_choice == null or not paid_choice.disabled or not paid_choice.text.contains("4 монеты") or not paid_choice.text.contains("Нужно ещё 3 монеты"):
		failures.append("У платного решения должны быть видны цена и сумма, которой недостаёт")
	if paid_choice != null:
		await _click_secretary_choice(body, scroll, "Все шесть мер деревням")
		if chapter.state_treasury != 1 or chapter.facts.has("grain_debt_verdict"):
			failures.append("Нажатие при нехватке средств не должно списывать деньги и закрывать дело")
	await _click_secretary_choice(body, scroll, "Все шесть мер хозяину")
	receipt = body.get_node_or_null("StoryResult") as Label
	if receipt == null or not receipt.text.contains("ему больше ничего не должны") or not receipt.text.contains("В следующем периоде Лада приведёт Гаврилу"):
		failures.append("Итог слушания должен сообщить, что долг закрыт и когда вернётся Гаврила")
	if _find_button(body, "Три меры деревням") != null:
		failures.append("После вынесенного решения альтернативы суда должны исчезнуть")
	app.call("_close_secretary")
	await _check_grain_report_after_choice(app, report, "К насосу Тихона", "tikhon_pump")
	app.call("_on_advance_period")
	await process_frame
	chapter.resources["grain"] = 0
	chapter.state_treasury = 0
	await _click_grain_report_case(app, report, "К просьбе Гаврилы", "rural_repair", "Дать дворам первое место")
	if chapter.resources["grain"] != 0 or chapter.facts.has("rural_repair"):
		failures.append("Переход к Гавриле должен оставить решение игроку")
	var grain_choice := _find_button(body, "Выдать зерно сейчас")
	if grain_choice == null or not grain_choice.disabled or not grain_choice.text.contains("3 меры"):
		failures.append("Немедленная выдача должна показать цену и блокироваться без зерна")
	await _click_secretary_choice(body, scroll, "Дать дворам первое место")
	receipt = body.get_node_or_null("StoryResult") as Label
	if receipt == null or not receipt.text.contains("Гаврила расписались"):
		failures.append("При пустом амбаре и казне игрок должен получить подписанную грамоту")
	await _check_gavrila_grain_reserve(app, chapter, body, scroll)
	app.call("_close_secretary")
	await _check_grain_report_after_choice(app, report, "К отцовской книге")
	await _check_gavrila_grain_final_review(app, chapter, body, scroll)
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_family_before_grain_hearing(app: Node, report: Control, chapter: WorldState) -> void:
	var route := report.get("secretary_button") as Button
	_click(route.get_global_rect().get_center())
	await process_frame
	var location := app.get("location_scene") as Control
	if (report.visible or not location.visible or location.get("active_person") != "spouse"
		or location.get("active_case_id") != "family_warning" or chapter.story_timeline.resolved.has("family_warning")):
		failures.append("Срочный переход из сводки должен открыть разговор об охране детей и оставить решение князю")
	else:
		var definition := chapter.story_timeline.contextual_definition(chapter, "family_warning")
		await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), definition["choices"]["double_guard"])
		if chapter.story_timeline.resolved.get("family_warning", {}).get("choice") != "double_guard":
			failures.append("Разговор с Аделой должен позволить распорядиться об охране до суда по зерну")
	app.call("_close_location_scene")
	app.call("_open_period_report")
	await process_frame
	if not report.visible or route.text != "К суду о зерне" or chapter.story_timeline.resolved.has("grain_debt_hearing"):
		failures.append("После срочного семейного дела сводка должна по-прежнему открывать слушание о зерне")

func _check_millers_claim_in_secretary(app: Node, original: WorldState) -> void:
	var chapter := _chapter_with_recovered_grain()
	chapter.story_timeline.choose(chapter, "grain_restitution", "villages")
	chapter.advance_period()
	while chapter.calendar.cycle <= WITNESS_HOUSEHOLD.LAST_PERIOD:
		chapter.advance_period()
	chapter.state_treasury = MILLERS_CLAIM.WORK_DEBT + 2
	var before := chapter.state_treasury
	var pending := WorldState.from_data(chapter.to_data())
	var terms := MILLERS_CLAIM.terms(chapter)
	var options: Dictionary = terms.get("options", {})
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var report := app.get("period_report_panel") as Control
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка счёта мельника")
	app.call("_open_period_report")
	await process_frame
	if await _open_latest_report_contact(report, "К расчёту с мельником"):
		if title.text != MILLERS_CLAIM.TITLE or chapter.state_treasury != before or chapter.facts.has(MILLERS_CLAIM.CASE_ID):
			failures.append("Из сводки должен открываться счёт за помол без оплаты")
		app.call("_close_secretary")
	app.call("_open_secretary")
	await _click_secretary_choice(body, scroll, MILLERS_CLAIM.TITLE)
	var pay_caption := str(options.get("pay_now", {}).get("title", "Оплатить помол из казны"))
	var pay := _find_button(body, pay_caption)
	if (title.text != MILLERS_CLAIM.TITLE or pay == null or pay.disabled or not pay.text.contains("4 монеты")
		or chapter.state_treasury != before or chapter.facts.has(MILLERS_CLAIM.CASE_ID)):
		failures.append("Канцелярия должна показывать цену счёта и оставлять оплату игроку")
	await _click_secretary_choice(body, scroll, pay_caption)
	var paid: Dictionary = chapter.facts.get(MILLERS_CLAIM.CASE_ID, {}).duplicate(true)
	var introduction := app.get("secretary_introduction") as Label
	var result := body.get_node_or_null("MillersClaimResult") as Label
	if (paid.get("choice") != "pay_now" or chapter.state_treasury != before - MILLERS_CLAIM.WORK_DEBT
		or introduction.text != "Решение скреплено" or result == null or result.text != paid.get("outcome")):
		failures.append("Оплата должна один раз списать четыре монеты и показать скреплённое решение")
	for option: Dictionary in options.values():
		if _find_button(body, str(option["title"])) != null:
			failures.append("После оплаты счёта прежние решения должны исчезнуть")
	await _click_secretary_choice(body, scroll, "Открыть запись о счёте мельника")
	_check_selected_winter_evidence(app, chapter, "milling_invoice", "← К счёту мельника")
	await _click_secretary_choice(body, scroll, "← К счёту мельника")
	if (title.text != MILLERS_CLAIM.TITLE or _find_button(body, pay_caption) != null
		or chapter.facts.get(MILLERS_CLAIM.CASE_ID, {}) != paid or chapter.state_treasury != before - MILLERS_CLAIM.WORK_DEBT):
		failures.append("Возврат из досье должен показать тот же закрытый счёт")
	var restored := CampaignSaveService.load_campaign(autosave_path)
	var saved: Dictionary = restored.facts.get(MILLERS_CLAIM.CASE_ID, {}) if restored != null else {}
	if (restored == null or restored.state_treasury != chapter.state_treasury
		or saved.get("status") != "paid" or saved.get("choice") != "pay_now"
		or saved.get("outcome") != paid.get("outcome") or int(saved.get("cycle", 0)) != chapter.calendar.cycle):
		failures.append("Оплата счёта мельника должна сохраниться в автосохранении")
	else:
		app.set("state", restored)
		app.call("_refresh_ui", "Проверка оплаченного счёта из сохранения")
		app.call("_open_secretary")
		if _find_button(body, MILLERS_CLAIM.TITLE) != null:
			failures.append("Оплаченный счёт не должен возвращаться в список новых дел после загрузки")
		await _click_secretary_choice(body, scroll, "▸  Летопись и прочитанные донесения")
		await _click_secretary_choice(body, scroll, "Ход %d · %s" % [chapter.calendar.cycle, MILLERS_CLAIM.TITLE])
		var saved_result := body.get_node_or_null("StoryResult") as Label
		if (saved_result == null or saved_result.text != paid.get("outcome") or _find_button(body, pay_caption) != null
			or restored.state_treasury != before - MILLERS_CLAIM.WORK_DEBT):
			failures.append("Летопись должна показывать оплаченную запись после загрузки без повторного списания")
	app.call("_close_secretary")
	await _check_millers_claim_in_autumn(app, pending)
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_millers_claim_in_autumn(app: Node, chapter: WorldState) -> void:
	MILLERS_CLAIM.choose(chapter, "defer_to_autumn")
	while chapter.advance_period():
		pass
	chapter.state_treasury = MILLERS_CLAIM.WORK_DEBT + 2
	var before := chapter.state_treasury
	var autumn_case := AUTUMN_COUNCIL.case_for(chapter, "miller_work")
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка осеннего расчёта за зимний помол")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var autumn_options: Dictionary = autumn_case.get("options", {})
	if not autumn_options.has("pay_now"):
		failures.append("Отложенный летом счёт должен открывать осенний расчёт")
	elif await _open_latest_report_contact(report, "К осенним решениям"):
		var body := app.get("secretary_case_body") as Control
		var scroll := app.get("secretary_scroll") as ScrollContainer
		await _click_secretary_choice(body, scroll, str(autumn_case["title"]))
		if chapter.facts[MILLERS_CLAIM.CASE_ID].has("autumn_payment") or chapter.state_treasury != before:
			failures.append("Переход к осеннему расчёту должен оставить оплату князю")
		await _click_secretary_choice(body, scroll, str(autumn_options["pay_now"]["title"]))
		var receipt: Dictionary = chapter.facts[MILLERS_CLAIM.CASE_ID].get("autumn_payment", {})
		if (receipt.get("status") != "paid" or receipt.get("remaining") != 0
			or chapter.state_treasury != before - MILLERS_CLAIM.WORK_DEBT):
			failures.append("Осеннее распоряжение должно один раз закрыть старый счёт")
		var record: Dictionary = chapter.facts.get("autumn_council", {}).get("miller_work", {})
		_check_autumn_result(body, autumn_case, record)
		await _click_secretary_choice(body, scroll, "Открыть запись о счёте мельника")
		_check_selected_winter_evidence(app, chapter, "milling_invoice", "← К осеннему расчёту")
		await _click_secretary_choice(body, scroll, "← К осеннему расчёту")
		_check_autumn_result(body, autumn_case, record)
		if chapter.state_treasury != before - MILLERS_CLAIM.WORK_DEBT:
			failures.append("Повторное открытие осенней расписки не должно списывать деньги")
	app.call("_close_secretary")
	app.call("_close_period_report")

func _check_gavrila_grain_reserve(app: Node, chapter: WorldState, case_body: Control, case_scroll: ScrollContainer) -> void:
	chapter.resources["grain"] = 2
	await _click_secretary_choice(case_body, case_scroll, "К зерну для Гаврилы →")
	await process_frame
	var panel := app.get("building_panel") as Control
	var building := app.get("selected_building") as CityBuilding
	if not panel.visible or building == null or building.building_id != &"granary":
		failures.append("Из итога обещания Гавриле должно открываться управление амбаром")
		return
	if chapter.resources["grain"] != 2 or int(chapter.facts.get("autumn_grain_reserved", 0)) != 0:
		failures.append("Открытие амбара не должно само откладывать зерно")
	var actions := app.get("building_actions") as Control
	var scroll := app.get("building_scroll") as ScrollContainer
	var reserve := _find_button(actions, "Отложить ")
	if reserve == null or reserve.disabled or not reserve.text.contains("2 меры"):
		failures.append("В амбаре должна быть видна возможность отложить две доступные меры")
	else:
		await _click_secretary_choice(actions, scroll, "Отложить ")
		await process_frame
		if chapter.facts.get("autumn_grain_reserved") != 2 or chapter.resources["grain"] != 0:
			failures.append("Распоряжение должно переложить две меры из свободного запаса в запас Гаврилы")
		var empty_reserve := _find_button(actions, "Отложить ")
		var labels: Array[String] = []
		_collect_visible_label_text(actions, labels)
		if empty_reserve == null or not empty_reserve.disabled or not empty_reserve.text.contains("свободного зерна нет") \
			or not str(labels).contains("отложено 2 из 3 мер"):
			failures.append("При пустом амбаре должны быть видны итог пополнения и причина блокировки")
	if not root.get_visible_rect().encloses(panel.get_global_rect()) or actions.size.x > scroll.size.x or scroll.get_h_scroll_bar().visible:
		failures.append("Распоряжения в амбаре должны помещаться без прокрутки вправо")
	app.call("_close_building_panel")
	var location := app.get("location_scene") as Control
	if location.visible:
		app.call("_close_location_scene")

func _check_gavrila_grain_final_review(app: Node, chapter: WorldState, case_body: Control, case_scroll: ScrollContainer) -> void:
	while chapter.calendar.cycle < 18:
		chapter.advance_period()
	chapter.resources["grain"] = 2
	app.call("_refresh_ui", "Последний период главы")
	await process_frame
	var finish := app.get("advance_button") as Button
	_click(finish.get_global_rect().get_center())
	await process_frame
	await _click_secretary_choice(case_body, case_scroll, "Амбар · для дворов Гаврилы отложено 2 из 3 мер")
	var panel := app.get("building_panel") as Control
	var building := app.get("selected_building") as CityBuilding
	var reserve := _find_button(app.get("building_actions"), "Отложить ")
	if not panel.visible or building == null or building.building_id != &"granary" or reserve == null or reserve.disabled:
		failures.append("Из последних дел должно сразу открываться пополнение запаса в амбаре")
	if chapter.calendar.cycle != 18 or chapter.resources["grain"] != 2 or chapter.facts.get("autumn_grain_reserved") != 2 \
		or chapter.facts.has("autumn_grain_delivery"):
		failures.append("Переход в амбар из последних дел не должен завершать главу или расходовать зерно")
	app.call("_close_secretary")
	app.call("_close_building_panel")
	app.call("_close_location_scene")

func _click_grain_report_case(app: Node, report: Control, caption: String, event_id: String, option_caption: String) -> void:
	var button := report.get("secretary_button") as Button
	if report.visible and button.is_visible_in_tree() and button.text == caption:
		_click(button.get_global_rect().get_center())
		await process_frame
	var body := app.get("secretary_case_body") as Control
	var secretary := app.get("secretary_panel") as Control
	var title := app.get("secretary_title") as Label
	var chapter := app.get("state") as WorldState
	var event := chapter.story_timeline.contextual_definition(chapter, event_id)
	if report.visible or not secretary.visible or title.text != event["title"] or _find_button(body, option_caption) == null:
		failures.append("Кнопка «%s» должна открыть продолжение дела из сводки" % caption)
		app.call("_open_secretary")
		await _show_agenda_event(app, event_id, option_caption)

func _check_grain_report_after_choice(app: Node, report: Control, expected_caption: String, contact_case: String = "") -> void:
	var reopen := app.get("period_report_button") as Button
	await process_frame
	_click(reopen.get_global_rect().get_center())
	await process_frame
	var button := report.get("secretary_button") as Button
	if not report.visible or not button.is_visible_in_tree() or button.text != expected_caption:
		failures.append("После решения повторно открытая сводка должна вести к следующему делу «%s», а не к уже выбранному: %s" % [expected_caption, button.text])
	elif not contact_case.is_empty():
		_click(button.get_global_rect().get_center())
		await process_frame
		var location := app.get("location_scene") as Control
		var chapter := app.get("state") as WorldState
		var contact: Dictionary = CharacterConversations.STORY_EVENT_CONTACTS.get(contact_case, {})
		if report.visible or not location.visible or location.get("active_case_id") != contact_case \
			or location.get("active_person") != contact.get("person_id") or chapter.story_timeline.resolved.has(contact_case):
			failures.append("Следующее дело из сводки должно открыть нужного собеседника и оставить решение князю")
		app.call("_close_location_scene")
	app.call("_close_period_report")

func _check_riverside_recovery(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	while chapter.calendar.cycle < 10:
		chapter.advance_period()
	app.set("state", chapter)
	app.call("_open_secretary")
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	await _show_agenda_event(app, "fever_outbreak", "Перекрыть квартал")
	await _click_secretary_choice(body, scroll, "Перекрыть квартал")
	app.call("_close_secretary")
	chapter.advance_period()
	app.call("_on_illustrated_building_selected", &"temple")
	await process_frame
	var location := app.get("location_scene") as Control
	var actors: Dictionary = location.get("person_actors")
	var chaplain := actors["chaplain"] as Control
	_click(chaplain.get_global_rect().get_center())
	await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), "Оставить записки у храма")
	if chapter.facts.get("fever_family_messages") != "temple_relay":
		failures.append("Решение о записках должно работать из разговора в храме")
	app.call("_close_location_scene")
	app.call("_open_secretary")
	await _show_agenda_event(app, "fever_recovery", "Развезти зерно семьям")
	await _click_secretary_choice(body, scroll, "Развезти зерно семьям")
	if _find_button(body, "Открыть грузовой двор") != null:
		failures.append("После распоряжения о квартале альтернативы должны исчезнуть")
	app.call("_close_secretary")
	app.call("_on_advance_period")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var labels: Array[String] = []
	await _expand_period_details(report)
	_collect_label_text(report, labels)
	if not report.visible or not str(labels).contains("Донесение из речного квартала") or not str(labels).contains("Лука спросил"):
		failures.append("Сводка должна показать, как прежнее решение в храме повлияло на доставку")
	app.call("_close_period_report")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_northern_terms_and_gate(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.conversations.choose(chapter, "envoy", "envoy_written_first")
	while chapter.calendar.cycle < 6:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "border_courier", "envoy")
	while chapter.calendar.cycle < 8:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "border_consequence", "reopen_talks")
	while chapter.calendar.cycle < 11:
		chapter.advance_period()
	app.set("state", chapter)
	app.call("_open_secretary")
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	await _show_agenda_event(app, "northern_terms", "Сверять обозы на переправе")
	await _click_secretary_choice(body, scroll, "Сверять обозы на переправе")
	var receipt := body.get_node_or_null("StoryResult") as Label
	if receipt == null or not receipt.text.contains("Оба подписывают запись"):
		failures.append("Принятые условия проверки должны быть видны в канцелярии")
	app.call("_close_secretary")
	while chapter.calendar.cycle < 17:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "night_of_second_seal", "capital")
	chapter.advance_period()
	app.call("_open_secretary")
	await _show_agenda_event(app, "north_gate_relief", "Сначала впустить семьи")
	await process_frame
	var labels: Array[String] = []
	_collect_label_text(body, labels)
	if not str(labels).contains("совместный журнал переправы"):
		failures.append("Условия проверки должны отразиться в новом деле у ворот")
	await _click_secretary_choice(body, scroll, "Сначала впустить семьи")
	receipt = body.get_node_or_null("StoryResult") as Label
	if receipt == null or not receipt.text.contains("Лада отвела их") or _find_button(body, "Принять муку") != null:
		failures.append("Решение у ворот должно показать итог и снять альтернативу")
	app.call("_open_secretary")
	await _click_secretary_choice(body, scroll, "▸  Разговоры")
	await _click_secretary_choice(body, scroll, "Дарен просит решить, как проверить вторую очередь")
	var location := app.get("location_scene") as Control
	await _click_secretary_choice(location.get("dialogue_options"), location.get("dialogue_scroll"), "Перевести часть рыночного дозора")
	if chapter.facts.get("north_gate_shift") != "reinforced":
		failures.append("Канцелярия должна вывести к разговору об усилении смены")
	app.call("_close_location_scene")
	app.call("_open_secretary")
	await _show_agenda_event(app, "north_shelter", "Разместить семьи в домах")
	await _click_secretary_choice(body, scroll, "Разместить семьи в домах")
	if (chapter.story_timeline.resolved.get("north_shelter", {}) as Dictionary).get("choice") != "parish_hosts":
		failures.append("После второй очереди должно работать распоряжение о ночлеге")
	app.call("_close_secretary")
	app.call("_on_advance_period")
	await _finish_from_review(app)
	await process_frame
	var report := app.get("period_report_panel") as Control
	labels.clear()
	await _expand_period_details(report)
	_collect_label_text(report, labels)
	if not report.visible or not str(labels).contains("Вторая смена у северных ворот") or not str(labels).contains("Ночлег для семей"):
		failures.append("В финальной сводке нужны итоги проверки и расселения")
	app.call("_close_period_report")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_miron_pledge_followup(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	while chapter.calendar.cycle < 5:
		chapter.advance_period()
	var pledge: String = chapter.conversations.choose(chapter, "miron", "hear_in_public")
	while chapter.calendar.cycle < 7:
		chapter.advance_period()
	if pledge.is_empty() or not chapter.story_timeline.choose(chapter, "market_speech", "disperse"):
		failures.append("Сначала князь должен дать Мирону слово, а потом выбрать разгон площади")
		return
	chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка обещания, данного Мирону")
	await process_frame
	var advance := app.get("advance_button") as Button
	_click(advance.get_global_rect().get_center())
	await process_frame
	var report := app.get("period_report_panel") as Control
	var followup := report.get("map_followup_button") as Button
	if chapter.calendar.cycle != 9:
		failures.append("Особый разговор о разгоне ожидается в девятом периоде")
	elif await _open_latest_report_contact(report, "К Мирону на рынок"):
		var location := app.get("location_scene") as Control
		if report.visible or not location.visible or not location.get("dialogue_layer").visible \
			or location.get("location_id") != "market" or location.get("active_person") != "miron" \
			or location.get("active_case_id") != "miron_pledge_repair" or chapter.facts.has("miron_pledge_repair"):
			failures.append("Сводка должна открыть конкретный разговор с Мироном и ничего не решить за игрока")
		else:
			var choice := "Дать троим выступить в зале городских судей"
			var options := location.get("dialogue_options") as Control
			var scroll := location.get("dialogue_scroll") as ScrollContainer
			var repair_captions: Array[String] = []
			for case_data: Dictionary in chapter.conversations.decision_cases("miron", chapter):
				if case_data["id"] == "miron_pledge_repair":
					for option: Dictionary in case_data["options"].values():
						repair_captions.append(str(option["title"]))
			await _click_secretary_choice(options, scroll, choice)
			if chapter.facts.get("miron_pledge_repair") != "heard_at_court" or chapter.facts.get("miron_public_witnesses", false):
				failures.append("Приём у судей выполняет новое распоряжение, а пропущенное выступление не считается состоявшимся")
			if repair_captions.size() < 2:
				failures.append("В ответ на просьбу Мирона должно быть несколько решений")
			for caption: String in repair_captions:
				if _find_button(options, caption) != null:
					failures.append("После распоряжения князя остальные варианты разговора с Мироном должны закрыться")
			await _close_lowland_contact(location)
			var reopen := app.get("period_report_button") as Button
			_click(reopen.get_global_rect().get_center())
			await process_frame
			if not report.visible or followup.is_visible_in_tree():
				failures.append("Переход к Мирону должен исчезнуть из повторно открытой сводки после решения")
	app.call("_close_location_scene")
	app.call("_close_period_report")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_vardan_compensation_followup(app: Node, original: WorldState) -> void:
	const CASE_ID := "vardan_compensation"
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	while chapter.calendar.cycle < 15:
		chapter.advance_period()
	if not chapter.story_timeline.choose(chapter, "vardan_offer", "accept"):
		failures.append("Принятая сделка с Варданом нужна для разговора о возмещении")
		return
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка сделки с Варданом")
	await process_frame
	var advance := app.get("advance_button") as Button
	_click(advance.get_global_rect().get_center())
	await process_frame
	var report := app.get("period_report_panel") as Control
	if chapter.calendar.cycle != 16:
		failures.append("Разговор о возмещении Вардана должен появляться в шестнадцатом периоде")
	elif await _open_latest_report_contact(report, "К Вардану в посольский двор"):
		var location := app.get("location_scene") as Control
		if report.visible or not location.visible or not location.get("dialogue_layer").visible \
			or location.get("location_id") != "embassy" or location.get("active_person") != "vardan" \
			or location.get("active_case_id") != CASE_ID or chapter.facts.has(CASE_ID):
			failures.append("Сводка должна вести прямо к разговору о возмещении, оставляя выбор за игроком")
		else:
			var case_options: Dictionary = {}
			for case_data: Dictionary in chapter.conversations.decision_cases("vardan", chapter):
				if case_data["id"] == CASE_ID:
					case_options = case_data["options"]
					break
			if not case_options.has_all(["hear_quay_claims", "fund_quay_compensation"]):
				failures.append("В деле Вардана должны быть оба решения о возмещении")
			else:
				var choices := location.get("dialogue_options") as Control
				var scroll := location.get("dialogue_scroll") as ScrollContainer
				await _click_secretary_choice(choices, scroll, str(case_options["hear_quay_claims"]["title"]))
				if chapter.facts.get(CASE_ID) != "individual_claims" or chapter.facts.has("vardan_compensation_result"):
					failures.append("Судьи должны получить поручение, а принятие требований произойдёт в следующем периоде")
				for option: Dictionary in case_options.values():
					if _find_button(choices, str(option["title"])) != null:
						failures.append("Принятое распоряжение должно закрыть все варианты возмещения")
			await _close_lowland_contact(location)
			var reopen := app.get("period_report_button") as Button
			_click(reopen.get_global_rect().get_center())
			await process_frame
			if not report.visible or report.get("map_followup_button").is_visible_in_tree():
				failures.append("После решения по возмещению переход к Вардану должен исчезнуть из сводки")
			_press_key(KEY_ESCAPE)
			await process_frame
			_click(advance.get_global_rect().get_center())
			await process_frame
			if chapter.facts.get("vardan_compensation_result") != "claims_registered" or not await _expand_period_details(report):
				failures.append("Следующий ход должен показать последствия передачи жалоб судьям")
			else:
				var notes: Array[String] = []
				_collect_visible_label_text(report, notes)
				if not "\n".join(notes).contains("Судьи приняли три заявления о старых грузах"):
					failures.append("В сводке должно быть понятно, что заявления приняли, а выплаты пока не назначили")
	app.call("_close_location_scene")
	app.call("_close_period_report")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _open_latest_report_contact(report: Control, caption: String) -> bool:
	var followup := report.get("map_followup_button") as Button
	if not followup.is_visible_in_tree() or followup.text != caption:
		failures.append("В текущей сводке нужна кнопка «%s»" % caption)
		return false
	var previous := report.get("previous_button") as Button
	var next := report.get("next_button") as Button
	_click(previous.get_global_rect().get_center())
	await process_frame
	if followup.is_visible_in_tree():
		failures.append("В архивной сводке не должно быть действия «%s»" % caption)
	_click(next.get_global_rect().get_center())
	await process_frame
	if not followup.is_visible_in_tree() or followup.text != caption:
		failures.append("Возврат к текущей сводке должен восстановить кнопку «%s»" % caption)
		return false
	_click(followup.get_global_rect().get_center())
	await process_frame
	return true

func _check_hearing_and_epilogue(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "granary_roof", "inspect")
	while chapter.calendar.cycle < 4:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "east_gate_witness", "seal")
	while chapter.calendar.cycle < 10:
		chapter.advance_period()
	chapter.conversations.choose(chapter, "ruta", "witness_listen")
	chapter.conversations.choose(chapter, "ruta", "witness_mediate")
	while chapter.calendar.cycle < 17:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "night_of_second_seal", "capital")
	chapter.advance_period()
	chapter.facts["debt_to_family"] = 7
	app.set("state", chapter)
	app.call("_refresh_ui", "Последний период главы")
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var finish := app.get("advance_button") as Button
	var night_terms := NIGHT_ORDERS.terms(chapter)
	var night_report := app.get("period_report_panel") as Control
	app.call("_open_period_report")
	await process_frame
	if await _open_latest_report_contact(night_report, "К сверке ночных приказов"):
		if str(app.get("secretary_page")) != "night_review" or title.text != NIGHT_ORDERS.TITLE \
			or chapter.facts.has("night_order_review") or chapter.facts.has("new_rule") or chapter.facts.has("council_verdict"):
			failures.append("После ночи тревоги сводка должна открывать отдельную сверку, не выбирая вывод и порядок суда")
		var sealed_title := str(night_terms.get("options", {}).get("sealed", {}).get("title", ""))
		await _click_secretary_choice(body, scroll, sealed_title)
		var review: Dictionary = chapter.facts.get("night_order_review", {})
		if review.get("choice") != "sealed" or review.get("result") != "confirmed" or review.get("cycle") != 18 \
			or bool(chapter.facts.get("second_seal_order_proof", false)):
			failures.append("Закрытая сверка должна отдельно подтвердить ночной приказ, не придумывая ранний подлог")
		var review_labels: Array[String] = []
		_collect_visible_label_text(body, review_labels)
		if str(app.get("secretary_page")) != "night_review" or review.is_empty() \
			or not review_labels.has(str(review.get("outcome", ""))) or not NIGHT_ORDERS.terms(chapter).is_empty():
			failures.append("Принятая сверка должна показывать свой канонический результат вместо новых вариантов")
		for option: Dictionary in night_terms.get("options", {}).values():
			if _find_button(body, str(option["title"])) != null:
				failures.append("После сверки альтернативные распоряжения о ночных бумагах должны исчезнуть")
		var night_save_path := "user://test_ui_night_review_%d.json" % OS.get_process_id()
		var write_error := CampaignSaveService.save_campaign(chapter, night_save_path)
		var restored := CampaignSaveService.load_campaign(night_save_path)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(night_save_path))
		var restored_review: Dictionary = restored.facts.get("night_order_review", {}) if restored != null else {}
		var same_review: bool = restored_review.get("choice") == review.get("choice") and restored_review.get("result") == review.get("result") \
			and restored_review.get("outcome") == review.get("outcome") and restored_review.get("choice_title") == review.get("choice_title") \
			and int(restored_review.get("cycle", -1)) == int(review.get("cycle", -2)) \
			and restored_review.get("reactions", []) == review.get("reactions", [])
		if write_error != OK or restored == null or not same_review:
			failures.append("Сохранение должно переносить выбранный вывод и текст сверки ночных приказов")
		elif restored != null:
			chapter = restored
			app.set("state", chapter)
			app.call("_refresh_ui", "Сверка ночных приказов восстановлена")
			review_labels.clear()
			_collect_visible_label_text(body, review_labels)
			if not review_labels.has(str(review["outcome"])) or not NIGHT_ORDERS.terms(chapter).is_empty():
				failures.append("После загрузки отдельная страница сверки должна показывать сохранённый результат без повторного выбора")
	app.call("_close_secretary")
	app.call("_close_period_report")
	var saved_night_review: Dictionary = chapter.facts.get("night_order_review", {}).duplicate(true)
	if finish.text != "Завершить главу":
		failures.append("Последняя кнопка перехода должна предупреждать, что закончится глава")
	_click(finish.get_global_rect().get_center())
	await process_frame
	if chapter.calendar.cycle != 18 or title.text != "Последние решения главы":
		failures.append("Кнопка завершения должна показать оставшиеся решения до перехода")
	await _click_secretary_choice(body, scroll, "Выслушать Руту в храме")
	var location: Control = app.get("location_scene")
	if not location.visible or not location.get("dialogue_layer").visible or location.get("active_person") != "ruta" \
		or location.get("location_id") != "temple" or location.get("active_case_id") != WITNESS_HOUSEHOLD.CASE_ID:
		failures.append("Напоминание перед концом главы должно открыть ответ Руты прямо в храме")
	else:
		await _click_household_option(location, chapter, "ruta", "witness_read_reply")
		await _close_lowland_contact(location)
		_click(finish.get_global_rect().get_center())
		await process_frame
		if _find_button(body, "Выслушать Руту в храме") != null:
			failures.append("После разговора напоминание о Руте должно исчезнуть")
	await _click_secretary_choice(body, scroll, "Первое утро после второй печати")
	await _click_secretary_choice(body, scroll, "Кто чего добивается")
	var political_picker := body.get_node_or_null("PoliticalGroupPicker") as OptionButton
	if title.text != "Позиции в Ардене" or political_picker == null \
		or _political_group_names(political_picker) != ["Городские цехи", "Знать", "Духовенство", "Войско", "Жители областей"]:
		failures.append("Из решения о порядке суда должна открываться справка о сторонах спора")
	var fatigue_before_consultation := chapter.ruler_fatigue
	await _click_secretary_choice(body, scroll, "Зачем Мирону открытая книга приказов?")
	var answer := body.get_node_or_null("PoliticalAnswer") as Label
	if answer == null or not answer.text.contains("Мирон") or not answer.text.contains("Даже если подпись ваша"):
		failures.append("Мирон должен объяснить, сможет ли суд сверять приказы самого князя")
	await _click_secretary_choice(body, scroll, "Почему Дарен хочет закрытой проверки?")
	answer = body.get_node_or_null("PoliticalAnswer") as Label
	if answer == null or not answer.text.contains("Дарен") or not answer.text.contains("кому я объясню каждое задержание") \
		or chapter.ruler_fatigue != fatigue_before_consultation or chapter.facts.has("new_rule"):
		failures.append("Каждый советник должен давать отдельный ответ без расхода сил и выбора указа")
	await _click_secretary_choice(body, scroll, "← Вернуться к разговору")
	if _find_button(body, "Учредить открытый суд") == null or chapter.facts.has("new_rule"):
		failures.append("Возврат из справки должен открывать тот же спор и оставлять решение за игроком")
	var guilds := chapter.factions["guilds"] as FactionState
	var previous_guild_reasons := guilds.known_reasons.size()
	await _click_secretary_choice(body, scroll, "Учредить открытый суд и реестр всех княжеских приказов")
	var displayed_reactions: Array[String] = []
	_collect_visible_label_text(body, displayed_reactions)
	var law_group_reaction := "Городские цехи · %s" % guilds.latest_reaction()
	if guilds.known_reasons.size() <= previous_guild_reasons or not displayed_reactions.has("Реакции на решение") \
		or not displayed_reactions.has(law_group_reaction):
		failures.append("После решения об открытом суде нужно показать новый отклик цехов")
	if chapter.facts.get("new_rule") != "public_law" or chapter.facts.has("council_verdict"):
		failures.append("Новый порядок суда должен открывать отдельное слушание без автоматического вердикта")
	if saved_night_review.is_empty() or chapter.facts.get("night_order_review", {}) != saved_night_review:
		failures.append("Решение о порядке суда должно сохранять уже выполненную сверку ночных приказов")
	await _click_secretary_choice(body, scroll, "К слушанию о второй печати →")
	if title.text != "Слушание о второй печати":
		failures.append("Из итога решения о порядке суда должно открываться отдельное слушание")
	await _click_secretary_choice(body, scroll, "Свериться с материалами дела")
	if title.text != "Дело о второй печати":
		failures.append("Из слушания должно открываться досье")
	await _click_secretary_choice(body, scroll, "← К распоряжению о деле")
	if title.text != "Слушание о второй печати":
		failures.append("Из досье нужно возвращаться к слушанию")
	await _click_secretary_choice(body, scroll, "Огласить, что установлено")
	var verdict: Dictionary = chapter.facts.get("council_verdict", {})
	if verdict.get("choice") != "publish_record" or _find_button(body, "Огласить, что установлено") != null:
		failures.append("Слушание должно сохранить выбранное распоряжение и скрыть варианты")
	if chapter.facts.get("night_order_review", {}) != saved_night_review:
		failures.append("Распоряжение слушания не должно заменять сохранённый результат ночной сверки")
	if scroll.get_h_scroll_bar().visible:
		failures.append("Слушание должно помещаться без прокрутки вправо")
	await _click_secretary_choice(body, scroll, "← К последним решениям")
	if title.text != "Последние решения главы" or _find_button(body, "Слушание о второй печати") != null:
		failures.append("После слушания проверьте оставшиеся дела или завершите главу")
	await _click_secretary_choice(body, scroll, "Обещание вернуть семейные деньги")
	if _find_button(body, "← К последним решениям") == null:
		failures.append("Из списка последних решений должна открываться выбранная карточка")
	await _click_secretary_choice(body, scroll, "← К последним решениям")
	await _finish_from_review(app)
	await process_frame
	var report := app.get("period_report_panel") as Control
	var open_ending := report.get("secretary_button") as Button
	if not report.visible or open_ending.text != "Читать эпилог":
		failures.append("Последняя сводка должна предложить перейти к эпилогу")
	else:
		chapter = await _check_autumn_report_court(app, chapter, report)
		app.call("_close_secretary")
		app.call("_open_period_report")
		await process_frame
		await _expand_period_details(report)
		var report_labels: Array[String] = []
		_collect_visible_label_text(report, report_labels)
		if not report_labels.has("Реакции в княжестве") or not report_labels.has(law_group_reaction):
			failures.append("В подробностях итогов должна быть реакция цехов на открытый реестр")
		_click(open_ending.get_global_rect().get_center())
		await process_frame
		if report.visible or title.text != "Итог первой главы":
			failures.append("Последняя сводка должна закрыться и открыть итог главы")
		if scroll.get_h_scroll_bar().visible:
			failures.append("Эпилог должен помещаться без прокрутки вправо")
		await _check_epilogue_topics(app, chapter)
		await _click_secretary_choice(body, scroll, "Открытые дела")
		var open_work: Array[String] = []
		_collect_label_text(body, open_work)
		if title.text != "Открытые дела" or not str(open_work).contains("Семейная расписка") or scroll.get_h_scroll_bar().visible:
			failures.append("Из эпилога должен открываться список нерешённых обязательств")
		await _click_secretary_choice(body, scroll, "← К итогу главы")
		await _click_secretary_choice(body, scroll, "Открыть летопись и донесения")
		await _click_secretary_choice(body, scroll, "▸  Летопись")
		if _find_button(body, "Ход 18 · Дело о подложных приказах") == null:
			failures.append("Из эпилога игрок должен открыть летопись с принятым распоряжением")
		await _click_secretary_choice(body, scroll, "Ход 18 · Первое утро после второй печати")
		displayed_reactions.clear()
		_collect_visible_label_text(body, displayed_reactions)
		if not displayed_reactions.has("Реакции на решение") or not displayed_reactions.has(law_group_reaction):
			failures.append("Летопись должна хранить именно отклик на решение о порядке суда")
	app.call("_close_period_report")
	app.call("_close_secretary")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_autumn_report_court(app: Node, chapter: WorldState, report: Control) -> WorldState:
	if chapter.calendar.cycle != 19 or not chapter.campaign_outcome.generated:
		failures.append("Осенние решения должны открываться из финальной сводки в девятнадцатом периоде")
		return chapter
	var entry := AUTUMN_COUNCIL.case_for(chapter, "court")
	if entry.is_empty() or not entry.get("options", {}).has("return_guard"):
		failures.append("После открытого закона должен быть доступен реальный вопрос о возвращении караульного")
		return chapter
	if not await _open_latest_report_contact(report, "К осенним решениям"):
		return chapter
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	if str(app.get("secretary_page")) != "autumn_council" or title.text != AUTUMN_COUNCIL.TITLE \
		or chapter.facts.get("autumn_council", {}).has("court"):
		failures.append("Финальная сводка должна открывать список осенних дел, не выбирать их решения")
	var records_before: Dictionary = chapter.facts.get("autumn_council", {}).duplicate(true)
	var funds_before := chapter.state_treasury
	await _click_secretary_choice(body, scroll, "Открытые дела")
	if str(app.get("secretary_page")) != "obligations" or title.text != "Открытые дела" \
		or _find_button(body, "← К осенним решениям") == null or _find_button(body, "← К итогу главы") != null:
		failures.append("Открытые обязательства из осеннего совета должны возвращать в осенний совет, а не в эпилог")
	await _click_secretary_choice(body, scroll, "← К осенним решениям")
	if str(app.get("secretary_page")) != "autumn_council" or title.text != AUTUMN_COUNCIL.TITLE \
		or chapter.facts.get("autumn_council", {}) != records_before or chapter.state_treasury != funds_before:
		failures.append("Возврат из обязательств должен сохранять список осенних дел и не принимать решений за игрока")
	for case_entry: Dictionary in AUTUMN_COUNCIL.entries(chapter):
		if _find_button(body, str(case_entry["title"])) == null:
			failures.append("Список осенних дел должен содержать реальную карточку «%s»" % case_entry["title"])
	await _click_secretary_choice(body, scroll, str(entry["title"]))
	if str(app.get("secretary_page")) != "autumn_case" or chapter.facts.has("autumn_court_detail"):
		failures.append("Открытие осенней карточки суда не должно автоматически решать судьбу караульного")
	await _check_autumn_compact_choices(app, entry)
	var option_title := str(entry["options"]["return_guard"]["title"])
	await _click_secretary_choice(body, scroll, option_title)
	var record: Dictionary = chapter.facts.get("autumn_council", {}).get("court", {})
	if record.get("choice") != "return_guard" or int(record.get("cycle", 0)) != 19 \
		or chapter.facts.get("autumn_court_detail") != "guard_returned":
		failures.append("Осеннее распоряжение должно действительно вернуть караульного и сохранить запись дела")
	_check_autumn_result(body, entry, record)
	chapter = _reload_autumn_autosave(app, chapter, "court")
	await process_frame
	_check_autumn_result(body, entry, chapter.facts.get("autumn_council", {}).get("court", {}))
	await _click_secretary_choice(body, scroll, "← К осенним решениям")
	await _click_secretary_choice(body, scroll, str(entry["title"]))
	_check_autumn_result(body, entry, chapter.facts.get("autumn_council", {}).get("court", {}))
	return chapter

func _check_autumn_compact_choices(app: Node, terms: Dictionary) -> void:
	var original_size := root.size
	root.size = Vector2i(1024, 700)
	await process_frame
	await process_frame
	var panel := app.get("secretary_panel") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var body := app.get("secretary_case_body") as Control
	var main_date := app.get("date_label") as Label
	if main_date == null or not root.get_visible_rect().encloses(main_date.get_global_rect()):
		failures.append("Дата осенней недели должна помещаться в заголовке карты при 1024×700")
	var chapter := app.get("state") as WorldState
	if AUTUMN_COUNCIL.week(chapter) == 2 and (main_date == null or not main_date.text.contains("2-я неделя сентября")):
		failures.append("Заголовок карты должен сохранять дату второй недели сентября после перехода и загрузки")
	for field: String in ["cases_button", "menu_button"]:
		var header_button := app.get(field) as Button
		if header_button == null or not header_button.is_visible_in_tree() \
			or not root.get_visible_rect().encloses(header_button.get_global_rect()):
			failures.append("Канцелярия и меню должны помещаться в минимальном окне после перехода осенней недели")
	if not root.get_visible_rect().encloses(panel.get_global_rect()) \
		or not panel.get_global_rect().encloses(scroll.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("Осеннее дело и его прокрутка должны помещаться в минимальном поддерживаемом окне 1024×700")
	for option: Dictionary in terms.get("options", {}).values():
		var button := _find_button(body, str(option["title"]))
		if button == null:
			failures.append("В компактном осеннем деле должно оставаться доступным каждое решение")
			continue
		scroll.ensure_control_visible(button)
		await process_frame
		if not scroll.get_global_rect().encloses(button.get_global_rect()) \
			or button.get_global_rect().size.x <= 0 or button.get_global_rect().size.y < 40:
			failures.append("Каждый осенний вариант должен целиком открываться прокруткой и сохранять доступную область нажатия")
	root.size = original_size
	await process_frame
	await process_frame

func _check_autumn_result(body: Control, terms: Dictionary, record: Dictionary) -> void:
	var result := body.get_node_or_null("AutumnCaseResult") as Label
	if record.is_empty() or result == null or result.text != str(record.get("outcome", "")):
		failures.append("После осеннего решения нужен видимый канонический результат AutumnCaseResult")
	for option: Dictionary in terms.get("options", {}).values():
		if _find_button(body, str(option["title"])) != null:
			failures.append("Уже выполненное осеннее дело не должно снова предлагать прежние решения")

func _reload_autumn_autosave(app: Node, chapter: WorldState, case_id: String) -> WorldState:
	var restored := CampaignSaveService.load_campaign(autosave_path)
	var expected: Dictionary = chapter.facts.get("autumn_council", {}).get(case_id, {})
	var record: Dictionary = restored.facts.get("autumn_council", {}).get(case_id, {}) if restored != null else {}
	if restored == null or expected.is_empty() or record.get("choice") != expected.get("choice") \
		or record.get("outcome") != expected.get("outcome") or int(record.get("cycle", 0)) != 19:
		failures.append("Настоящее автосохранение должно переносить выбранное осеннее дело %s" % case_id)
		return chapter
	app.set("state", restored)
	app.call("_refresh_ui", "Осеннее распоряжение восстановлено из автосохранения")
	return restored

func _check_epilogue_topics(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var picker := body.get_node_or_null("EpilogueTopics") as OptionButton
	var summaries := chapter.campaign_outcome.summary_lines
	if picker == null or picker.item_count != mini(4, summaries.size()) or picker.item_count < 2:
		failures.append("В эпилоге должен быть один переключаемый список тем вместо всех длинных итогов сразу")
		return
	var labels: Array[String] = []
	_collect_visible_label_text(body, labels)
	var visible_count := 0
	for summary: String in summaries:
		if labels.has(summary):
			visible_count += 1
	if visible_count != 1 or not labels.has(summaries[0]):
		failures.append("Эпилог должен сначала показывать только первую выбранную тему")
	for target in [picker.item_count - 1, 0]:
		scroll.ensure_control_visible(picker)
		await process_frame
		_click(picker.get_global_rect().get_center())
		await process_frame
		var popup := picker.get_popup()
		if not popup.visible:
			failures.append("Выбор темы эпилога должен открываться настоящим нажатием")
			break
		for step in range(picker.item_count + 1):
			if popup.get_focused_item() == target:
				break
			_press_key(KEY_DOWN)
			await process_frame
		_press_key(KEY_ENTER)
		await process_frame
		labels.clear()
		_collect_visible_label_text(body, labels)
		visible_count = 0
		for summary: String in summaries:
			if labels.has(summary):
				visible_count += 1
		if picker.selected != target or visible_count != 1 or not labels.has(summaries[target]):
			failures.append("Переключение темы эпилога должно заменять единственную открытую сводку")

func _check_autumn_sealed_grain(app: Node, original: WorldState) -> void:
	var chapter := _chapter_with_recovered_grain()
	while chapter.calendar.cycle < 18:
		chapter.advance_period()
	var referred := chapter.story_timeline.choose(chapter, "grain_restitution", "court")
	chapter.advance_period()
	var hearing := AUTUMN_COUNCIL.case_for(chapter, "sealed_grain")
	if not referred or hearing.is_empty():
		failures.append("Мешки, опечатанные перед концом лета, должны перейти в отдельное осеннее слушание")
		return
	AUTUMN_COUNCIL.choose(chapter, "court", "copy_shift_orders")
	chapter.state_treasury = 0
	var stock := int(chapter.resources["grain"])
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка опечатанного зерна")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var epilogue := report.get("secretary_button") as Button
	_click(epilogue.get_global_rect().get_center())
	await _click_secretary_choice(body, scroll, "К осенним решениям")
	await _click_secretary_choice(body, scroll, str(hearing["title"]))
	await _click_secretary_choice(body, scroll, "Открыть запись о найденном зерне")
	_check_selected_winter_evidence(app, chapter, "grain_custody", "← К осеннему решению")
	await _click_secretary_choice(body, scroll, "← К осеннему решению")
	var payment := _find_button(body, "Отдать все шесть мер деревням")
	if payment == null or not payment.disabled or not payment.text.contains("меньше четырёх монет"):
		failures.append("В осеннем деле платная выдача должна показывать причину недоступности")
	await _click_secretary_choice(body, scroll, "Разделить поровну")
	var record: Dictionary = chapter.facts.get("autumn_council", {}).get("sealed_grain", {})
	var verdict: Dictionary = chapter.facts.get("autumn_grain_verdict", {})
	if record.get("choice") != "split" or verdict.get("village_shares") != 3 or verdict.get("miller_shares") != 3 \
		or chapter.state_treasury != 0 or int(chapter.resources["grain"]) != stock:
		failures.append("Выдача из опечатанных мешков должна разделить их поровну без расхода казны или княжеского амбара")
	_check_autumn_result(body, hearing, record)
	await _click_secretary_choice(body, scroll, "Открыть запись о найденном зерне")
	_check_selected_winter_evidence(app, chapter, "autumn_grain_custody", "← К осеннему решению")
	await _click_secretary_choice(body, scroll, "← К осеннему решению")
	await _click_secretary_choice(body, scroll, "← К осенним решениям")
	await _click_secretary_choice(body, scroll, "← К итогу главы")
	var title := app.get("secretary_title") as Label
	var final_text: Array[String] = []
	_collect_visible_label_text(body, final_text)
	var coda := AUTUMN_COUNCIL.coda(chapter)
	if title.text != "Итог первой главы" or coda.is_empty() or coda not in final_text:
		failures.append("После последнего осеннего решения игровой финал должен показать его последствия")
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_autumn_credit_followup(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "granary_roof", "inspect")
	while chapter.calendar.cycle < 4:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "east_gate_witness", "seal")
	while chapter.calendar.cycle < 9:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "savva_at_chapel", "safe_passage")
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "grain_restitution", "court")
	while chapter.calendar.cycle < 12:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "grain_debt_hearing", "creditor")
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "rural_repair", "winter_credit")
	while chapter.calendar.cycle < 18:
		chapter.advance_period()
	chapter.resources["grain"] = 0
	chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка осеннего зерна и счёта мельника")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var entry := AUTUMN_COUNCIL.case_for(chapter, "relief")
	if entry.is_empty() or not entry.get("options", {}).has("miller_credit"):
		failures.append("Невыполненная осенняя грамота должна открывать помощь через мельника")
	elif await _open_latest_report_contact(report, "К осенним решениям"):
		var body := app.get("secretary_case_body") as Control
		var scroll := app.get("secretary_scroll") as ScrollContainer
		await _click_secretary_choice(body, scroll, str(entry["title"]))
		var funds_before := chapter.state_treasury
		var credit_title := str(entry["options"]["miller_credit"]["title"])
		await _click_secretary_choice(body, scroll, credit_title)
		var delivery: Dictionary = chapter.facts.get("autumn_relief_detail", {})
		if delivery.get("status") != "delivered_on_credit" or delivery.has("payment") \
			or int(delivery.get("future_cost", 0)) < 1 or chapter.state_treasury != funds_before:
			failures.append("Заказ зерна в кредит должен создать отдельный счёт, не списывая деньги немедленно")
		_check_autumn_result(body, entry, chapter.facts.get("autumn_council", {}).get("relief", {}))
		await _click_secretary_choice(body, scroll, "← К осенним решениям")
		var bill := AUTUMN_COUNCIL.case_for(chapter, "miller_bill")
		if bill.is_empty() or not bill.get("options", {}).has("pay_now"):
			failures.append("После доставки в кредит должно появиться новое дело со счётом мельника")
		else:
			await _click_secretary_choice(body, scroll, str(bill["title"]))
			await _check_autumn_compact_choices(app, bill)
			if chapter.facts.get("autumn_council", {}).has("miller_bill") or delivery.has("payment"):
				failures.append("Открытие счёта мельника должно оставлять выбор об оплате игроку")
			var cost := int(delivery["future_cost"])
			await _click_secretary_choice(body, scroll, str(bill["options"]["pay_now"]["title"]))
			if chapter.facts.get("autumn_relief_detail", {}).get("payment") != "paid" or chapter.state_treasury != funds_before - cost \
				or chapter.facts.get("autumn_council", {}).get("miller_bill", {}).get("choice") != "pay_now":
				failures.append("Выбранная оплата должна закрыть счёт мельника и один раз списать его цену")
			_check_autumn_result(body, bill, chapter.facts.get("autumn_council", {}).get("miller_bill", {}))
			chapter = _reload_autumn_autosave(app, chapter, "miller_bill")
			await process_frame
			await _click_secretary_choice(body, scroll, "← К осенним решениям")
			await _click_secretary_choice(body, scroll, str(bill["title"]))
			if chapter.facts.get("autumn_relief_detail", {}).get("payment") != "paid" or chapter.state_treasury != funds_before - cost:
				failures.append("Повторное открытие и загрузка оплаченного счёта не должны повторно списывать цену")
			_check_autumn_result(body, bill, chapter.facts.get("autumn_council", {}).get("miller_bill", {}))
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_autumn_following_week(app: Node, original: WorldState) -> void:
	var chapter := WorldState.new()
	chapter.opening_decision.choose_funeral("modest")
	chapter.opening_decision.choose_grain("partial")
	chapter.opening_decision.resolve(chapter)
	while chapter.calendar.cycle < 17:
		chapter.advance_period()
	if not chapter.story_timeline.choose(chapter, "night_of_second_seal", "capital"):
		failures.append("Для проверки пропусков нужна выбранная стратегия ночной тревоги")
	chapter.advance_period()
	if not chapter.story_timeline.choose(chapter, "north_gate_relief", "cargo") \
		or not chapter.story_timeline.choose(chapter, "north_shelter", "parish_hosts"):
		failures.append("Для недельного продолжения семьи должны ожидать пропусков после приёма муки и размещения у хозяев")
	chapter.advance_period()
	app.set("state", chapter)
	app.call("_refresh_ui", "Проверка следующей недели сентября")
	app.call("_open_period_report")
	await process_frame
	var report := app.get("period_report_panel") as Control
	var gate := AUTUMN_COUNCIL.case_for(chapter, "north_gate")
	if AUTUMN_COUNCIL.week(chapter) != 1 or gate.is_empty() or not gate.get("options", {}).has("families_admitted"):
		failures.append("Первая неделя должна открывать первоначальный вопрос о недельных пропусках для семей")
	elif await _open_latest_report_contact(report, "К осенним решениям"):
		var body := app.get("secretary_case_body") as Control
		var scroll := app.get("secretary_scroll") as ScrollContainer
		await _click_secretary_choice(body, scroll, str(gate["title"]))
		await _click_secretary_choice(body, scroll, str(gate["options"]["families_admitted"]["title"]))
		if chapter.facts.get("autumn_gate_detail") != "families_admitted" \
			or int(chapter.facts.get("autumn_council", {}).get("north_gate", {}).get("week", 0)) != 1:
			failures.append("Первое распоряжение должно выдать недельные пропуска и сохранить первую неделю")
		_check_autumn_result(body, gate, chapter.facts.get("autumn_council", {}).get("north_gate", {}))
		await _click_secretary_choice(body, scroll, "← К осенним решениям")
		var earlier_captions: Array[String] = []
		_collect_button_captions(body, earlier_captions)
		if AUTUMN_COUNCIL.week(chapter) != 1 or not AUTUMN_COUNCIL.case_for(chapter, "family_permits").is_empty() \
			or chapter.facts.has("autumn_permit_resolution"):
			failures.append("Продолжение пропусков не должно появляться и решаться в ту же неделю")
		var next_week := _find_button(body, "К следующей неделе сентября")
		if next_week == null or next_week.disabled or next_week.text != "К следующей неделе сентября":
			failures.append("После первого решения нужна доступная явная кнопка перехода к следующей неделе сентября")
		else:
			await _check_autumn_compact_choices(app, {"options": {"next": {"title": "К следующей неделе сентября"}}})
			scroll.ensure_control_visible(next_week)
			await process_frame
			next_week.grab_focus()
			await process_frame
			_press_key(KEY_ENTER)
			_press_key(KEY_ENTER, false)
			await process_frame
			if AUTUMN_COUNCIL.week(chapter) != 2 or chapter.calendar.cycle != 19:
				failures.append("Enter на кнопке следующей недели должен перейти ровно во вторую неделю, не менять основной период")
			var visible_text: Array[String] = []
			_collect_visible_label_text(app.get("secretary_panel"), visible_text)
			if str(app.get("secretary_page")) != "autumn_council" or not "\n".join(visible_text).contains("2-я неделя сентября"):
				failures.append("После явного перехода совет должен показывать вторую неделю сентября")
			var restored := CampaignSaveService.load_campaign(autosave_path)
			if restored == null or AUTUMN_COUNCIL.week(restored) != 2 \
				or restored.facts.get("autumn_council", {}).get("north_gate", {}).get("choice") != "families_admitted":
				failures.append("Переход недели должен сам записывать автосохранение с датой и первым решением")
			else:
				chapter = restored
				app.set("state", chapter)
				app.call("_refresh_ui", "Вторая неделя восстановлена")
				await process_frame
			var followup := AUTUMN_COUNCIL.case_for(chapter, "family_permits")
			if followup.is_empty() or not followup.get("options", {}).has("city_stay"):
				failures.append("После перехода недели должно открыться отдельное дело о сроке пропусков")
			else:
				var followup_title := str(followup["title"])
				if earlier_captions.any(func(caption: String) -> bool: return caption.begins_with(followup_title)):
					failures.append("Заголовок продолжения не должен заранее появляться среди дел первой недели")
				await _click_secretary_choice(body, scroll, followup_title)
				await _check_autumn_compact_choices(app, followup)
				var funds_before := chapter.state_treasury
				await _click_secretary_choice(body, scroll, str(followup["options"]["city_stay"]["title"]))
				var record: Dictionary = chapter.facts.get("autumn_council", {}).get("family_permits", {})
				if record.get("choice") != "city_stay" or int(record.get("week", 0)) != 2 \
					or chapter.facts.get("autumn_permit_resolution") != "city_stay" or chapter.state_treasury != funds_before - 1:
					failures.append("Решение второй недели должно продлить городской ночлег и один раз оплатить обход писаря")
				_check_autumn_result(body, followup, record)
				chapter = _reload_autumn_autosave(app, chapter, "family_permits")
				await process_frame
				if AUTUMN_COUNCIL.week(chapter) != 2 or int(chapter.facts.get("autumn_council", {}).get("family_permits", {}).get("week", 0)) != 2:
					failures.append("Загрузка результата должна сохранять вторую неделю и дату продолжения")
				_check_autumn_result(body, followup, chapter.facts.get("autumn_council", {}).get("family_permits", {}))
				await _click_secretary_choice(body, scroll, "← К осенним решениям")
				await _click_secretary_choice(body, scroll, followup_title)
				_check_autumn_result(body, followup, chapter.facts.get("autumn_council", {}).get("family_permits", {}))
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _chapter_with_october_business() -> WorldState:
	var chapter := _chapter_with_recovered_grain()
	chapter.guide.prologue_seen = true
	chapter.guide.intro_seen = true
	chapter.story_timeline.choose(chapter, "grain_restitution", "villages")
	chapter.advance_period()
	MILLERS_CLAIM.choose(chapter, "defer_to_autumn")
	while chapter.calendar.cycle < 17:
		chapter.advance_period()
	chapter.story_timeline.choose(chapter, "night_of_second_seal", "capital")
	chapter.advance_period()
	chapter.story_timeline.choose(chapter, "north_gate_relief", "cargo")
	chapter.story_timeline.choose(chapter, "north_shelter", "parish_hosts")
	chapter.advance_period()
	return chapter

func _check_october_opening(app: Node, original: WorldState) -> void:
	var chapter := _chapter_with_october_business()
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var begin := "Начать вторую главу"
	app.set("state", chapter)
	app.call("_refresh_ui", "Октябрь ещё не начался")
	app.call("_open_secretary")
	await process_frame
	if not AUTUMN_COUNCIL.has_pending_business(chapter) or _find_button(body, begin) != null:
		failures.append("Вторая глава должна дождаться осенних распоряжений")
	app.call("_close_secretary")
	AUTUMN_COUNCIL.choose(chapter, "court", "copy_shift_orders")
	AUTUMN_COUNCIL.choose(chapter, "miller_work", "extend")
	AUTUMN_COUNCIL.choose(chapter, "north_gate", "families_admitted")
	AUTUMN_COUNCIL.advance_week(chapter)
	AUTUMN_COUNCIL.choose(chapter, "family_permits", "day_access")
	var previous_end := JSON.stringify(chapter.campaign_outcome.to_data())
	var september := JSON.stringify(chapter.facts["autumn_council"])
	var gold := chapter.state_treasury
	var supplies := chapter.resources.duplicate(true)
	app.call("_open_secretary")
	await _click_secretary_choice(body, scroll, begin)
	var first := OCTOBER_CHAPTER.case_for(chapter, "ford_shipment")
	var mill := OCTOBER_CHAPTER.case_for(chapter, "mill_account")
	var next_week := _find_button(body, "К следующей неделе октября")
	if title.text != "Октябрьская переправа" or not date.text.begins_with("1-я неделя октября") \
		or first.is_empty() or mill.is_empty() or _find_button(body, str(mill.get("title", "Все долги мельника"))) == null \
		or (next_week != null and not next_week.disabled) or chapter.state_treasury != gold or chapter.resources != supplies:
		failures.append("Начало октября должно открыть первую неделю и унаследованный счёт, без расхода или перехода вперёд")
	if not bool(app.call("_on_load", autosave_path)):
		failures.append("Вход во вторую главу должен создать загружаемое автосохранение")
	else:
		chapter = app.get("state") as WorldState
		app.call("_close_period_report")
		await process_frame
		_click(cases.get_global_rect().get_center())
		await process_frame
		if title.text != "Октябрьская переправа" or OCTOBER_CHAPTER.week(chapter) != 1 \
			or not cases.text.begins_with("Дела октября") or not date.text.begins_with("1-я неделя октября"):
			failures.append("После загрузки дела октября должны открывать незавершённую неделю")
	if first.is_empty():
		_restore_after_october_check(app, original)
		return
	await _click_secretary_choice(body, scroll, str(first["title"]))
	if not root.get_visible_rect().encloses((app.get("secretary_panel") as Control).get_global_rect()) \
		or scroll.get_h_scroll_bar().visible:
		failures.append("Карточка переправы должна помещаться при размере окна 1024×700")
	await _check_october_granary(app, body, scroll, chapter)
	await _click_secretary_choice(body, scroll, str(first["options"]["escort"]["title"]))
	_check_october_receipt(body, chapter, "ford_shipment", "escort", first)
	if chapter.state_treasury != gold - 3 or int(chapter.resources["grain"]) != int(supplies["grain"]) \
		or int(chapter.resources["wood"]) != int(supplies["wood"]):
		failures.append("Сопровождение обоза должно один раз стоить три монеты")
	await _click_secretary_choice(body, scroll, "← К делам октября")
	await _click_secretary_choice(body, scroll, "К следующей неделе октября")
	var review := OCTOBER_CHAPTER.case_for(chapter, "ford_review")
	var shelter := OCTOBER_CHAPTER.case_for(chapter, "gate_shelter")
	var finish := _find_button(body, "Подвести итог октября")
	if not date.text.begins_with("2-я неделя октября") or review.is_empty() or shelter.is_empty() \
		or _find_button(body, str(shelter.get("title", "Ночлег у северных ворот"))) == null or (finish != null and not finish.disabled):
		failures.append("На второй неделе нужно показать разбор и вопрос ночлега до подведения итога")
	if review.is_empty():
		_restore_after_october_check(app, original)
		return
	await _click_secretary_choice(body, scroll, str(review["title"]))
	var evidence_option: Dictionary = review.get("options", {}).get("compare_receipts", {})
	var evidence := _find_button(body, str(evidence_option.get("title", "Сверить накладные")))
	if evidence == null or evidence.disabled:
		failures.append("Осмотр с Мартой должен открыть бесплатный ответ с накладными на разборе")
	else:
		await _click_secretary_choice(body, scroll, evidence.text)
		_check_october_receipt(body, chapter, "ford_review", "compare_receipts", review)
	await _click_secretary_choice(body, scroll, "← К делам октября")
	await _click_secretary_choice(body, scroll, "Подвести итог октября")
	var closing := OCTOBER_CHAPTER.closing_scene(chapter)
	var final_text: Array[String] = []
	_collect_visible_label_text(body, final_text)
	var archive := chapter.facts.get("autumn_council", {}) as Dictionary
	if not OCTOBER_CHAPTER.is_complete(chapter) or closing.is_empty() or not final_text.has(closing) \
		or chapter.state_treasury != gold - 3 or chapter.calendar.cycle != 19 or AUTUMN_COUNCIL.week(chapter) != 2 \
		or JSON.stringify(chapter.campaign_outcome.to_data()) != previous_end \
		or JSON.parse_string(JSON.stringify(archive)) != JSON.parse_string(september):
		failures.append("Октябрьский итог должен показать выбранную развязку и сохранить сентябрьский эпилог")
	var restored := CampaignSaveService.load_campaign(autosave_path)
	if restored == null or not OCTOBER_CHAPTER.is_complete(restored) or OCTOBER_CHAPTER.closing_scene(restored) != closing:
		failures.append("Октябрьская развязка должна оставаться доступной после перезапуска")
	else:
		await _check_late_october(app, chapter, restored)
	_restore_after_october_check(app, original)

func _check_late_october(app: Node, chapter: WorldState, checkpoint: WorldState) -> void:
	const EXTEND_CAPTION := "Продолжить до конца октября"
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var previous_records := JSON.stringify(checkpoint.facts.get("october_chapter", {}).get("records", {}))
	var previous_september := JSON.stringify(checkpoint.facts.get("autumn_council", {}))
	var checkpoint_path := "user://test_october_checkpoint_%d.json" % OS.get_process_id()
	var saved := CampaignSaveService.save_campaign(checkpoint, checkpoint_path)
	await _click_secretary_choice(body, scroll, EXTEND_CAPTION)
	var date := app.get("date_label") as Label
	if OCTOBER_CHAPTER.week(chapter) != 3 or OCTOBER_CHAPTER.is_complete(chapter) or not date.text.begins_with("3-я неделя октября"):
		failures.append("Кнопка продолжения должна открыть третью неделю прямо после итога двух недель")
	var loaded := saved == OK and bool(app.call("_on_load", checkpoint_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(checkpoint_path))
	if not loaded:
		failures.append("Должен загружаться сохранённый итог первых двух недель")
		return
	chapter = app.get("state") as WorldState
	var cases := app.get("cases_button") as Button
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	if cases.text != "Дела октября" or OCTOBER_CHAPTER.week(chapter) != 2 or not OCTOBER_CHAPTER.is_complete(chapter):
		failures.append("В загруженной кампании дела октября должны снова показать итог второй недели")
	await _click_secretary_choice(body, scroll, EXTEND_CAPTION)
	var reopened: Dictionary = chapter.facts.get("october_chapter", {})
	var automatic := CampaignSaveService.load_campaign(autosave_path)
	if OCTOBER_CHAPTER.week(chapter) != 3 or OCTOBER_CHAPTER.is_complete(chapter) \
		or JSON.stringify(reopened.get("records", {})) != previous_records \
		or chapter.state_treasury != checkpoint.state_treasury or chapter.resources != checkpoint.resources \
		or automatic == null or OCTOBER_CHAPTER.week(automatic) != 3:
		failures.append("По старому сохранению третья неделя должна открыться один раз, ничего не списать и записать дату с прежними решениями")
	var debt := OCTOBER_CHAPTER.case_for(chapter, "market_debt")
	if debt.is_empty() or _find_button(body, str(debt.get("title", "Счёт мельника"))) == null:
		failures.append("На третьей неделе должен быть виден ранее оставленный без ответа счёт мельника")
	var shipment := OCTOBER_CHAPTER.case_for(chapter, "next_ford_convoy")
	if shipment.is_empty():
		failures.append("На третьей неделе должно открыться дело о следующем обозе")
		return
	await _click_secretary_choice(body, scroll, str(shipment["title"]))
	await _check_late_october_market(app, chapter)
	shipment = OCTOBER_CHAPTER.case_for(chapter, "next_ford_convoy")
	var options: Dictionary = shipment.get("options", {})
	var repair_caption := str(options.get("repair_ramp", {}).get("title", "Исправить спуск к броду"))
	var repair := _find_button(body, repair_caption)
	var coins := chapter.state_treasury
	var wood := int(chapter.resources["wood"])
	if repair == null or repair.disabled or not repair.text.contains("3 монеты") or not repair.text.contains("4 ед. древесины"):
		failures.append("Перед ремонтом у брода надо показать цену в монетах и древесине")
	await _click_secretary_choice(body, scroll, repair_caption)
	_check_october_receipt(body, chapter, "next_ford_convoy", "repair_ramp", shipment)
	if chapter.state_treasury != coins - 3 or int(chapter.resources["wood"]) != wood - 4:
		failures.append("Ремонт у брода должен один раз списать три монеты и четыре единицы древесины")
	await _click_secretary_choice(body, scroll, "← К делам октября")
	await _click_secretary_choice(body, scroll, "К следующей неделе октября")
	await _check_october_month_end(app, chapter, previous_records, previous_september)

func _check_late_october_market(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var gold := chapter.state_treasury
	var supplies := chapter.resources.duplicate(true)
	var fatigue := chapter.ruler_fatigue
	var shipment := OCTOBER_CHAPTER.case_for(chapter, "next_ford_convoy")
	if shipment.get("options", {}).get("square_weights", {}).get("enabled", false):
		failures.append("Бесплатный вариант со сверенными весами не должен быть доступен до разговора на рынке")
	await _click_secretary_choice(body, scroll, "К Мирону на рынок")
	var location := app.get("location_scene") as Control
	var options := location.get("dialogue_options") as Control
	var dialogue_scroll := location.get("dialogue_scroll") as ScrollContainer
	var paragraph := location.get("dialogue_answer") as Label
	if not location.visible or location.get("location_id") != "market" or location.get("active_person") != "miron" \
		or not OCTOBER_CHAPTER.market_note(chapter).is_empty() or chapter.state_treasury != gold or chapter.resources != supplies:
		failures.append("Кнопка должна открыть разговор с Мироном на рынке без автоматической сверки или списания")
	await _click_secretary_choice(options, dialogue_scroll, "Сверить вес у Мирона")
	var note := OCTOBER_CHAPTER.market_note(chapter)
	if note.is_empty() or not paragraph.is_visible_in_tree() or paragraph.text != note \
		or _find_button(options, "Сверить вес у Мирона") != null or chapter.state_treasury != gold \
		or chapter.resources != supplies or chapter.ruler_fatigue != fatigue:
		failures.append("Полученная запись о весе должна показать ответ Мирона и сохраниться один раз без расхода")
	await _click_secretary_choice(options, dialogue_scroll, "Вернуться к делу о переправе")
	var available := OCTOBER_CHAPTER.case_for(chapter, "next_ford_convoy")
	var extra_caption := str(available.get("options", {}).get("square_weights", {}).get("title", "Решить по весам"))
	var extra := _find_button(body, extra_caption)
	var panel := app.get("secretary_panel") as Control
	if location.visible or not panel.visible or extra == null or extra.disabled:
		failures.append("Из разговора Мирон должен вернуть к тому же обозу с доступным решением по весам")
	if not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("Карточка нового обоза должна помещаться на 1024×700 без горизонтальной прокрутки")

func _check_october_month_end(app: Node, chapter: WorldState, previous_records: String, previous_september: String) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var date := app.get("date_label") as Label
	var store_case := OCTOBER_CHAPTER.case_for(chapter, "winter_stores")
	if OCTOBER_CHAPTER.week(chapter) != 4 or not date.text.begins_with("4-я неделя октября") or store_case.is_empty():
		failures.append("После доставки должен открыться вопрос о зимнем запасе на четвёртой неделе")
		return
	await _click_secretary_choice(body, scroll, str(store_case["title"]))
	var protect: Dictionary = store_case.get("options", {}).get("protect_reserve", {})
	var protect_caption := str(protect.get("title", "Поднять княжеские мешки на сухой помост"))
	var protect_button := _find_button(body, protect_caption)
	var wood := int(chapter.resources["wood"])
	var treasury := chapter.state_treasury
	var grain := int(chapter.resources["grain"])
	var panel := app.get("secretary_panel") as Control
	if protect_button == null or protect_button.disabled or not protect_button.text.contains("3 ед. древесины") \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("Вопрос о сухом помосте должен показать точный расход и помещаться в окне 1024×700")
	await _click_secretary_choice(body, scroll, protect_caption)
	_check_october_receipt(body, chapter, "winter_stores", "protect_reserve", store_case)
	if int(chapter.resources["wood"]) != wood - 3 or int(chapter.resources["grain"]) != grain or chapter.state_treasury != treasury:
		failures.append("После решения помост должен стоить ровно три единицы древесины без расхода зерна или монет")
	await _click_secretary_choice(body, scroll, "← К делам октября")
	await _click_secretary_choice(body, scroll, "Подвести итог октября")
	var final := OCTOBER_CHAPTER.closing_scene(chapter)
	var lines: Array[String] = []
	_collect_visible_label_text(body, lines)
	var recorded: Dictionary = chapter.facts.get("october_chapter", {}).get("records", {}).duplicate(true)
	recorded.erase("next_ford_convoy")
	recorded.erase("winter_stores")
	if title.text != "Итог октября" or final.is_empty() or not lines.has(final) or not OCTOBER_CHAPTER.is_complete(chapter) \
		or JSON.stringify(recorded) != previous_records or JSON.stringify(chapter.facts.get("autumn_council", {})) != previous_september:
		failures.append("Итог октября должен закрыть четвёртую неделю и сохранить прежние записи")
	var restored := CampaignSaveService.load_campaign(autosave_path)
	if restored == null or not OCTOBER_CHAPTER.is_complete(restored) or OCTOBER_CHAPTER.week(restored) != 4 \
		or OCTOBER_CHAPTER.closing_scene(restored) != final:
		failures.append("Окончание октября должно сохраняться вместе с полной развязкой")
	else:
		await _check_november_opening(app, restored)

func _check_november_opening(app: Node, checkpoint: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var october := JSON.stringify(checkpoint.facts.get(OCTOBER_CHAPTER.FACT, {}))
	var september := JSON.stringify(checkpoint.facts.get("autumn_council", {}))
	if not bool(app.call("_on_load", autosave_path)):
		failures.append("Ноябрь должен быть доступен из загруженного итога октября")
		return
	var chapter := app.get("state") as WorldState
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	if title.text != "Итог октября" or NOVEMBER_CHAPTER.is_started(chapter):
		failures.append("Загрузка должна показать записанный конец октября, сохранив выбор о начале ноября")
	await _click_secretary_choice(body, scroll, "Начать ноябрь")
	var automatic := CampaignSaveService.load_campaign(autosave_path)
	var frost := NOVEMBER_CHAPTER.case_for(chapter, "first_frost")
	if title.text != "Первые морозы" or cases.text != "Дела ноября" or not date.text.begins_with("1-я неделя ноября") \
		or frost.is_empty() or NOVEMBER_CHAPTER.can_advance(chapter) or chapter.resources != checkpoint.resources \
		or chapter.state_treasury != checkpoint.state_treasury or automatic == null or NOVEMBER_CHAPTER.week(automatic) != 1 \
		or JSON.stringify(chapter.facts.get(OCTOBER_CHAPTER.FACT, {})) != october:
		failures.append("Начало ноября должно открыть дела первой недели без списаний и сохранить итог октября")
	if frost.is_empty():
		return
	await _click_secretary_choice(body, scroll, str(frost["title"]))
	await _check_november_lada(app, chapter)
	frost = NOVEMBER_CHAPTER.case_for(chapter, "first_frost")
	var cart_caption := str(frost.get("options", {}).get("reserve_cart", {}).get("title", "Отправить зерно"))
	var cart := _find_button(body, cart_caption)
	var grain := int(chapter.resources["grain"])
	var wood := int(chapter.resources["wood"])
	var gold := chapter.state_treasury
	if cart == null or cart.disabled or not cart.text.contains("3 меры зерна") or not cart.text.contains("2 ед. древесины"):
		failures.append("Княжеская подвода через укреплённый брод должна показывать цену в зерне и древесине")
	await _click_secretary_choice(body, scroll, cart_caption)
	_check_november_receipt(body, chapter, "first_frost", "reserve_cart", frost)
	if int(chapter.resources["grain"]) != grain - 3 or int(chapter.resources["wood"]) != wood - 2 \
		or chapter.state_treasury != gold or SEAL_CASE_FILE.entries(chapter).any(
			func(entry: Dictionary) -> bool: return entry.get("id") == "november_frost_receipt"):
		failures.append("Подпись о подводе должна списать зерно и древесину один раз, оставив расписку до приезда")
	await _click_secretary_choice(body, scroll, "← К делам ноября")
	await _click_secretary_choice(body, scroll, "К следующей неделе ноября")
	await _check_november_second_week(app, chapter)
	var final := NOVEMBER_CHAPTER.closing_scene(chapter)
	var closing := body.get_node_or_null("NovemberClosingScene") as Label
	var restored := CampaignSaveService.load_campaign(autosave_path)
	if title.text != "Итог первых недель ноября" or not NOVEMBER_CHAPTER.is_complete(chapter) or final.is_empty() \
		or closing == null or closing.text != final or restored == null or NOVEMBER_CHAPTER.closing_scene(restored) != final \
		or JSON.stringify(chapter.facts.get(OCTOBER_CHAPTER.FACT, {})) != october \
		or JSON.stringify(chapter.facts.get("autumn_council", {})) != september:
		failures.append("Итог ноября должен закрыть сцены и пережить загрузку вместе с прежней летописью")
	await _click_secretary_choice(body, scroll, "← К итогам октября")
	if title.text != "Итог октября" or _find_button(body, "Начать ноябрь") != null:
		failures.append("Из ноября нужно возвращаться к записанному октябрьскому итогу без повторного запуска")
	await _click_secretary_choice(body, scroll, "К делам ноября")
	if title.text != "Итог первых недель ноября":
		failures.append("Из октябрьского архива нужно возвращаться к тому же ноябрьскому итогу")
	if restored != null:
		await _check_late_november(app, chapter, restored)

func _check_november_lada(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var supplies := chapter.resources.duplicate(true)
	var fatigue := chapter.ruler_fatigue
	var gold := chapter.state_treasury
	if NOVEMBER_CHAPTER.case_for(chapter, "first_frost").get("options", {}).get("lada_houses", {}).get("enabled", false):
		failures.append("Вариант с дворовыми печами требует разговора с Ладой")
	await _click_secretary_choice(body, scroll, "К Ладе в замок")
	var location := app.get("location_scene") as Control
	var options := location.get("dialogue_options") as Control
	var dialogue_panel := location.get("dialogue_panel") as Control
	var dialogue_scroll := location.get("dialogue_scroll") as ScrollContainer
	if not location.visible or location.get("location_id") != "castle" or location.get("active_person") != "sister" \
		or not NOVEMBER_CHAPTER.lada_note(chapter).is_empty() or chapter.resources != supplies or chapter.state_treasury != gold \
		or not root.get_visible_rect().encloses(dialogue_panel.get_global_rect()) or dialogue_scroll.get_h_scroll_bar().visible:
		failures.append("Переход к Ладе должен открыть разговор в замке без получения подсказки или списания")
	await _click_secretary_choice(options, dialogue_scroll, "Сверить список с Ладой")
	var answer := location.get("dialogue_answer") as Label
	var note := NOVEMBER_CHAPTER.lada_note(chapter)
	if note.is_empty() or not answer.is_visible_in_tree() or answer.text != note or chapter.resources != supplies \
		or chapter.state_treasury != gold or chapter.ruler_fatigue != fatigue or _find_button(options, "Сверить список с Ладой") != null:
		failures.append("Список Лады должен появиться один раз без расхода припасов и сил")
	await _click_secretary_choice(options, dialogue_scroll, "Вернуться к делу о Затоне")
	var frost := NOVEMBER_CHAPTER.case_for(chapter, "first_frost")
	var alternate := _find_button(body, str(frost.get("options", {}).get("lada_houses", {}).get("title", "Открыть дворовые печи")))
	var panel := app.get("secretary_panel") as Control
	if location.visible or not panel.visible or alternate == null or alternate.disabled \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("После разговора должна открыться та же карточка с новым доступным решением")

func _check_november_second_week(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var watch := NOVEMBER_CHAPTER.case_for(chapter, "winter_watch")
	var households := NOVEMBER_CHAPTER.case_for(chapter, "north_households")
	if NOVEMBER_CHAPTER.week(chapter) != 2 or not date.text.begins_with("2-я неделя ноября") or watch.is_empty() \
		or households.is_empty() or _find_button(body, str(households.get("title", "Семьи у ворот"))) == null:
		failures.append("После первой недели должны открыться вопрос о ключах и просьба семей с просроченными пропусками")
	if watch.is_empty():
		return
	await _click_secretary_choice(body, scroll, "Открыть расписку о доставке")
	_check_selected_winter_evidence(app, chapter, "november_frost_receipt", "← К делам ноября")
	await _click_secretary_choice(body, scroll, "← К делам ноября")
	await _click_secretary_choice(body, scroll, str(watch["title"]))
	var keeper_caption := str(watch.get("options", {}).get("night_keeper", {}).get("title", "Нанять дежурного"))
	var keeper := _find_button(body, keeper_caption)
	var gold := chapter.state_treasury
	var wood := int(chapter.resources["wood"])
	var grain := int(chapter.resources["grain"])
	var panel := app.get("secretary_panel") as Control
	if keeper == null or keeper.disabled or not keeper.text.contains("2 монеты") or not keeper.text.contains("1 ед. древесины") \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("Вопрос о ночном дежурстве должен показывать полную цену и помещаться при размере окна 1024×700")
	await _click_secretary_choice(body, scroll, keeper_caption)
	_check_november_receipt(body, chapter, "winter_watch", "night_keeper", watch)
	if chapter.state_treasury != gold - 2 or int(chapter.resources["wood"]) != wood - 1 or int(chapter.resources["grain"]) != grain:
		failures.append("Ночное дежурство должно стоить две монеты и единицу древесины без расхода зерна")
	await _click_secretary_choice(body, scroll, "← К делам ноября")
	await _click_secretary_choice(body, scroll, "Подвести итог первых недель")

func _check_november_receipt(body: Control, chapter: WorldState, case_id: String, choice: String, options: Dictionary) -> void:
	var record: Dictionary = NOVEMBER_CHAPTER.case_for(chapter, case_id).get("record", {})
	var result := body.get_node_or_null("NovemberCaseResult") as Label
	if record.get("choice") != choice or result == null or result.text != record.get("outcome"):
		failures.append("Ноябрьское дело %s должно показать сохранённый результат решения" % case_id)
	for option: Dictionary in options.get("options", {}).values():
		if _find_button(body, str(option["title"])) != null:
			failures.append("После подписания ноябрьского решения прежние варианты должны исчезнуть")
			break

func _check_late_november(app: Node, chapter: WorldState, checkpoint: WorldState) -> void:
	const EXTEND_CAPTION := "Продолжить до конца ноября"
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var title := app.get("secretary_title") as Label
	var path := "user://test_november_checkpoint_%d.json" % OS.get_process_id()
	var saved := CampaignSaveService.save_campaign(checkpoint, path) == OK
	await _click_secretary_choice(body, scroll, EXTEND_CAPTION)
	if title.text != "Первые морозы" or NOVEMBER_CHAPTER.week(chapter) != 3 or NOVEMBER_CHAPTER.is_complete(chapter):
		failures.append("Из итога двух недель должна сразу открываться третья неделя ноября")
	var loaded := saved and bool(app.call("_on_load", path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if not loaded:
		failures.append("Должен загружаться записанный итог первых недель ноября")
		return
	chapter = app.get("state") as WorldState
	var previous: Dictionary = chapter.facts.get(NOVEMBER_CHAPTER.FACT, {}).get("records", {}).duplicate(true)
	var earlier := JSON.stringify([chapter.facts.get(OCTOBER_CHAPTER.FACT, {}), chapter.facts.get("autumn_council", {})])
	var supplies := chapter.resources.duplicate(true)
	var gold := chapter.state_treasury
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	if title.text != "Итог первых недель ноября" or cases.text != "Дела ноября" or not NOVEMBER_CHAPTER.can_extend(chapter):
		failures.append("Продолжение ноября должно быть доступно после открытия старого итога с карты")
	await _click_secretary_choice(body, scroll, EXTEND_CAPTION)
	var automatic := CampaignSaveService.load_campaign(autosave_path)
	var road := NOVEMBER_CHAPTER.case_for(chapter, "night_path")
	if (title.text != "Первые морозы" or not date.text.begins_with("3-я неделя ноября") or road.is_empty()
		or NOVEMBER_CHAPTER.can_advance(chapter) or NOVEMBER_CHAPTER.can_extend(chapter)
		or chapter.facts.get(NOVEMBER_CHAPTER.FACT, {}).get("records", {}) != previous
		or chapter.resources != supplies or chapter.state_treasury != gold
		or automatic == null or NOVEMBER_CHAPTER.week(automatic) != 3):
		failures.append("Продолжение должно записать третью неделю без списаний и изменений в прежних решениях")
	if road.is_empty():
		return
	await _click_secretary_choice(body, scroll, str(road["title"]))
	await _check_november_daren(app, chapter)
	road = NOVEMBER_CHAPTER.case_for(chapter, "night_path")
	var light_caption := str(road.get("options", {}).get("light_path", {}).get("title", "Осветить проход"))
	var light := _find_button(body, light_caption)
	var wood := int(chapter.resources["wood"])
	if light == null or light.disabled or not light.text.contains("1 монета") or not light.text.contains("2 ед. древесины"):
		failures.append("У освещённого прохода должна быть видна цена в монетах и древесине")
	await _click_secretary_choice(body, scroll, light_caption)
	_check_november_receipt(body, chapter, "night_path", "light_path", road)
	var passage: Dictionary = chapter.facts.get("november_night_path", {})
	if (chapter.state_treasury != gold - 1 or int(chapter.resources["wood"]) != wood - 2
		or int(passage.get("people_reached", -1)) != 0 or passage.get("finished", false)
		or SEAL_CASE_FILE.entries(chapter).any(func(entry: Dictionary) -> bool: return entry.get("id") == "november_night_receipt")):
		failures.append("Распоряжение должно один раз списать расходы, а донесение появится после прохождения маршрута")
	await _click_secretary_choice(body, scroll, "← К делам ноября")
	await _click_secretary_choice(body, scroll, "К следующей неделе ноября")
	await _check_november_month_end(app, chapter, previous, earlier)

func _check_november_daren(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var supplies := chapter.resources.duplicate(true)
	var gold := chapter.state_treasury
	var fatigue := chapter.ruler_fatigue
	if NOVEMBER_CHAPTER.case_for(chapter, "night_path").get("options", {}).get("guard_walk", {}).get("enabled", false):
		failures.append("Вариант с проводником должен появиться после разговора с Дареном")
	await _click_secretary_choice(body, scroll, "К Дарену в казармы")
	var location := app.get("location_scene") as Control
	var options := location.get("dialogue_options") as Control
	var dialogue_panel := location.get("dialogue_panel") as Control
	var dialogue_scroll := location.get("dialogue_scroll") as ScrollContainer
	if not location.visible or location.get("location_id") != "barracks" or location.get("active_person") != "daren" \
		or not NOVEMBER_CHAPTER.daren_note(chapter).is_empty() or chapter.resources != supplies or chapter.state_treasury != gold \
		or not root.get_visible_rect().encloses(dialogue_panel.get_global_rect()) or dialogue_scroll.get_h_scroll_bar().visible:
		failures.append("Переход к Дарену должен открыть разговор в казармах без автоматической проверки и списаний")
	await _click_secretary_choice(options, dialogue_scroll, "Проверить проход с Дареном")
	var note := NOVEMBER_CHAPTER.daren_note(chapter)
	var answer := location.get("dialogue_answer") as Label
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if note.is_empty() or not answer.is_visible_in_tree() or answer.text != note or chapter.resources != supplies \
		or chapter.state_treasury != gold or chapter.ruler_fatigue != fatigue or _find_button(options, "Проверить проход с Дареном") != null \
		or saved == null or NOVEMBER_CHAPTER.daren_note(saved) != note:
		failures.append("Проверка прохода должна показать и сохранить ответ Дарена без расходов")
	await _click_secretary_choice(options, dialogue_scroll, "Вернуться к делу о проходе")
	var road := NOVEMBER_CHAPTER.case_for(chapter, "night_path")
	var alternate := _find_button(body, str(road.get("options", {}).get("guard_walk", {}).get("title", "Дать караульного в проводники")))
	var panel := app.get("secretary_panel") as Control
	if location.visible or not panel.visible or alternate == null or alternate.disabled \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("Дарен должен вернуть к тому же делу с новым доступным решением")

func _check_november_month_end(app: Node, chapter: WorldState, previous: Dictionary, earlier: String) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var date := app.get("date_label") as Label
	var road := NOVEMBER_CHAPTER.case_for(chapter, "winter_road")
	var passage: Dictionary = chapter.facts.get("november_night_path", {})
	var arrival := str(passage.get("arrival_text", ""))
	if NOVEMBER_CHAPTER.week(chapter) != 4 or not date.text.begins_with("4-я неделя ноября") or road.is_empty() \
		or arrival.is_empty() or int(passage.get("people_reached", 0)) <= 0 or not passage.get("finished", false):
		failures.append("После третьей недели должен появиться вопрос о декабрьской дороге и фактический итог прохода")
		return
	await _click_secretary_choice(body, scroll, "Открыть донесение караула")
	_check_selected_winter_evidence(app, chapter, "november_night_receipt", "← К делам ноября")
	var actual := body.get_node_or_null("SealEvidenceText") as Label
	if actual == null or actual.text != arrival:
		failures.append("Подтверждённое донесение должно показывать фактический итог прохода")
	await _click_secretary_choice(body, scroll, "← К делам ноября")
	await _check_november_lodging_repair(app, chapter)
	await _click_secretary_choice(body, scroll, str(road["title"]))
	var paid_caption := str(road.get("options", {}).get("paid_crew", {}).get("title", "Нанять двух дорожников"))
	var paid := _find_button(body, paid_caption)
	var gold := chapter.state_treasury
	var supplies := chapter.resources.duplicate(true)
	var panel := app.get("secretary_panel") as Control
	if paid == null or paid.disabled or not paid.text.contains("3 монеты") or not root.get_visible_rect().encloses(panel.get_global_rect()) \
		or scroll.get_h_scroll_bar().visible:
		failures.append("Карточка зимней дороги должна показывать цену и помещаться в окне 1024×700")
	await _click_secretary_choice(body, scroll, paid_caption)
	_check_november_receipt(body, chapter, "winter_road", "paid_crew", road)
	if chapter.state_treasury != gold - 3 or chapter.resources != supplies:
		failures.append("Наём дорожников должен списывать ровно три монеты без расхода припасов")
	await _click_secretary_choice(body, scroll, "← К делам ноября")
	await _click_secretary_choice(body, scroll, "Подвести итог ноября")
	var closing := body.get_node_or_null("NovemberClosingScene") as Label
	var final := NOVEMBER_CHAPTER.closing_scene(chapter)
	var saved := CampaignSaveService.load_campaign(autosave_path)
	var recorded: Dictionary = chapter.facts.get(NOVEMBER_CHAPTER.FACT, {}).get("records", {}).duplicate(true)
	for late_case: String in ["night_path", "winter_road", "lodging_register"]:
		recorded.erase(late_case)
	if title.text != "Итог ноября" or closing == null or closing.text != final or final.is_empty() \
		or not NOVEMBER_CHAPTER.is_complete(chapter) or NOVEMBER_CHAPTER.can_extend(chapter) or _find_button(body, "Продолжить до конца ноября") != null \
		or recorded != previous or JSON.stringify([chapter.facts.get(OCTOBER_CHAPTER.FACT, {}), chapter.facts.get("autumn_council", {})]) != earlier \
		or saved == null or NOVEMBER_CHAPTER.week(saved) != 4 or NOVEMBER_CHAPTER.closing_scene(saved) != final:
		failures.append("Итог ноября должен закрыться и сохраняться вместе с предыдущими решениями и летописью")
	if saved != null and NOVEMBER_CHAPTER.is_complete(saved):
		await _check_december_opening(app, saved)

func _check_december_opening(app: Node, checkpoint: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var earlier := JSON.stringify([checkpoint.facts.get(NOVEMBER_CHAPTER.FACT, {}),
		checkpoint.facts.get(OCTOBER_CHAPTER.FACT, {}), checkpoint.facts.get("autumn_council", {})])
	if not bool(app.call("_on_load", autosave_path)):
		failures.append("Декабрь должен быть доступен из загруженного итога ноября")
		return
	var chapter := app.get("state") as WorldState
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	if title.text != "Итог ноября" or DECEMBER_CHAPTER.is_started(chapter):
		failures.append("После загрузки ноября игрок сам выбирает начало декабря")
	await _click_secretary_choice(body, scroll, "Начать декабрь")
	var automatic := CampaignSaveService.load_campaign(autosave_path)
	var round := DECEMBER_CHAPTER.case_for(chapter, "winter_round")
	if title.text != "Зимний дозор" or cases.text != "Дела декабря" or not date.text.begins_with("1-я неделя декабря") \
		or round.is_empty() or DECEMBER_CHAPTER.can_advance(chapter) or chapter.resources != checkpoint.resources \
		or chapter.state_treasury != checkpoint.state_treasury or automatic == null or DECEMBER_CHAPTER.week(automatic) != 1:
		failures.append("Начало декабря должно сразу сохранить первую неделю без расхода припасов")
	if round.is_empty():
		return
	await _click_secretary_choice(body, scroll, str(round["title"]))
	await _check_december_luka(app, chapter)
	round = DECEMBER_CHAPTER.case_for(chapter, "winter_round")
	var escort_caption := str(round.get("options", {}).get("evening_escort", {}).get("title", "Отправить лекарку с провожатым"))
	var escort := _find_button(body, escort_caption)
	var supplies := chapter.resources.duplicate(true)
	var gold := chapter.state_treasury
	if escort == null or escort.disabled or not escort.text.contains("1 монета"):
		failures.append("При оплаченной вечерней расчистке сопровождение лекарки должно стоить одну монету")
	await _click_secretary_choice(body, scroll, escort_caption)
	_check_december_case_result(body, chapter, "winter_round", "evening_escort", round)
	var dispatch: Dictionary = chapter.facts.get("december_winter_round", {})
	if chapter.state_treasury != gold - 1 or chapter.resources != supplies or dispatch.get("finished", false) \
		or int(dispatch.get("visits_completed", -1)) != 0 or SEAL_CASE_FILE.entries(chapter).any(
			func(entry: Dictionary) -> bool: return entry.get("id") == "december_round_receipt"):
		failures.append("Поручение лекарке должно списать плату один раз и дождаться подтверждения визитов")
	await _click_secretary_choice(body, scroll, "← К делам декабря")
	await _click_secretary_choice(body, scroll, "К следующей неделе декабря")
	await _check_december_second_week(app, chapter, earlier)

func _check_december_luka(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var supplies := chapter.resources.duplicate(true)
	var gold := chapter.state_treasury
	var fatigue := chapter.ruler_fatigue
	if DECEMBER_CHAPTER.case_for(chapter, "winter_round").get("options", {}).get("parish_route", {}).get("enabled", false):
		failures.append("Приходской обход должен появиться после разговора с Лукой")
	await _click_secretary_choice(body, scroll, "К Луке в храм")
	var location := app.get("location_scene") as Control
	var options := location.get("dialogue_options") as Control
	var dialogue_panel := location.get("dialogue_panel") as Control
	var dialogue_scroll := location.get("dialogue_scroll") as ScrollContainer
	if not location.visible or location.get("location_id") != "temple" or location.get("active_person") != "chaplain" \
		or not DECEMBER_CHAPTER.luka_note(chapter).is_empty() or chapter.resources != supplies or chapter.state_treasury != gold \
		or not root.get_visible_rect().encloses(dialogue_panel.get_global_rect()) or dialogue_scroll.get_h_scroll_bar().visible:
		failures.append("Кнопка встречи должна открыть Луку в храме, не получая подсказку автоматически")
	await _click_secretary_choice(options, dialogue_scroll, "Поговорить о ночном проходе")
	var note := DECEMBER_CHAPTER.luka_note(chapter)
	var answer := location.get("dialogue_answer") as Label
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if note.is_empty() or not answer.is_visible_in_tree() or answer.text != note or chapter.resources != supplies \
		or chapter.state_treasury != gold or chapter.ruler_fatigue != fatigue or _find_button(options, "Поговорить о ночном проходе") != null \
		or saved == null or DECEMBER_CHAPTER.luka_note(saved) != note:
		failures.append("Сведения Луки должны появиться и сохраниться один раз без расхода припасов и сил")
	await _click_secretary_choice(options, dialogue_scroll, "Вернуться к делу о лекарке")
	var round := DECEMBER_CHAPTER.case_for(chapter, "winter_round")
	var alternate := _find_button(body, str(round.get("options", {}).get("parish_route", {}).get("title", "Договориться о приходском обходе")))
	var panel := app.get("secretary_panel") as Control
	if location.visible or not panel.visible or alternate == null or alternate.disabled \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("Из храма нужно вернуться к той же карточке с доступным приходским обходом")

func _check_december_second_week(app: Node, chapter: WorldState, earlier: String) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var title := app.get("secretary_title") as Label
	var date := app.get("date_label") as Label
	var hearing := DECEMBER_CHAPTER.case_for(chapter, "night_toll")
	var dispatch: Dictionary = chapter.facts.get("december_winter_round", {})
	var arrival := str(dispatch.get("arrival_text", ""))
	if DECEMBER_CHAPTER.week(chapter) != 2 or not date.text.begins_with("2-я неделя декабря") or hearing.is_empty() \
		or not dispatch.get("finished", false) or int(dispatch.get("visits_completed", 0)) != 4 or arrival.is_empty():
		failures.append("Смена недели должна подтвердить четыре визита и открыть разбирательство у ворот")
		return
	await _click_secretary_choice(body, scroll, "Открыть донесение лекарки")
	_check_selected_winter_evidence(app, chapter, "december_round_receipt", "← К делам декабря")
	var evidence := body.get_node_or_null("SealEvidenceText") as Label
	if evidence == null or evidence.text != arrival:
		failures.append("В донесении должны показываться подтверждённые результаты обхода")
	await _click_secretary_choice(body, scroll, "← К делам декабря")
	await _click_secretary_choice(body, scroll, str(hearing["title"]))
	var public_caption := str(hearing.get("options", {}).get("public_hearing", {}).get("title", "Устроить открытый разбор"))
	var paid := _find_button(body, public_caption)
	var gold := chapter.state_treasury
	var supplies := chapter.resources.duplicate(true)
	var panel := app.get("secretary_panel") as Control
	if paid == null or paid.disabled or not paid.text.contains("2 монеты") or not root.get_visible_rect().encloses(panel.get_global_rect()) \
		or scroll.get_h_scroll_bar().visible:
		failures.append("Разбирательство должно показывать цену и помещаться в окне 1024×700")
	await _click_secretary_choice(body, scroll, public_caption)
	_check_december_case_result(body, chapter, "night_toll", "public_hearing", hearing)
	var settlement: Dictionary = chapter.facts.get("december_night_toll", {})
	if chapter.state_treasury != gold - 2 or chapter.resources != supplies or int(settlement.get("refund", 0)) != 1 \
		or settlement.get("claim_open", true):
		failures.append("Открытый разбор должен вернуть монету и один раз списать из казны две монеты расходов")
	await _click_secretary_choice(body, scroll, "← К делам декабря")
	await _click_secretary_choice(body, scroll, "Подвести итог двух недель")
	var closing := body.get_node_or_null("DecemberClosingScene") as Label
	var final := DECEMBER_CHAPTER.closing_scene(chapter)
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if title.text != "Итог первых недель декабря" or closing == null or closing.text != final or final.is_empty() \
		or not DECEMBER_CHAPTER.is_complete(chapter) or DECEMBER_CHAPTER.can_advance(chapter) \
		or JSON.stringify([chapter.facts.get(NOVEMBER_CHAPTER.FACT, {}), chapter.facts.get(OCTOBER_CHAPTER.FACT, {}),
			chapter.facts.get("autumn_council", {})]) != earlier \
		or saved == null or DECEMBER_CHAPTER.week(saved) != 2 or DECEMBER_CHAPTER.closing_scene(saved) != final \
		or saved.state_treasury != chapter.state_treasury or DECEMBER_CHAPTER.choose(saved, "night_toll", "public_hearing") != "":
		failures.append("Итог декабря должен пережить загрузку, сохранив летопись и защиту от повторного списания")
		return
	await _check_december_final_weeks(app)

func _check_december_final_weeks(app: Node) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	if not bool(app.call("_on_load", autosave_path)):
		failures.append("Последние недели декабря должны открываться из итогового сохранения второй недели")
		return
	var chapter := app.get("state") as WorldState
	var winter_round := JSON.stringify(chapter.facts.get("december_winter_round", {}))
	var night_toll := JSON.stringify(chapter.facts.get("december_night_toll", {}))
	var gold := chapter.state_treasury
	var supplies := chapter.resources.duplicate(true)
	await process_frame
	_click(cases.get_global_rect().get_center())
	await _click_secretary_choice(body, scroll, "Перейти к третьей неделе")
	var gate := DECEMBER_CHAPTER.case_for(chapter, DECEMBER_CHAPTER.THIRD_CASE)
	var continued := CampaignSaveService.load_campaign(autosave_path)
	if gate.is_empty() or not date.text.begins_with("3-я неделя декабря") or cases.text != "Дела декабря" \
		or continued == null or DECEMBER_CHAPTER.week(continued) != 3 or DECEMBER_CHAPTER.can_continue(continued) \
		or chapter.state_treasury != gold or chapter.resources != supplies:
		failures.append("Загрузка и переход должны один раз открыть третью неделю без списания припасов")
	if gate.is_empty():
		return
	if _find_button(body, "К четвёртой неделе декабря") != null or not DECEMBER_CHAPTER.case_for(chapter, DECEMBER_CHAPTER.SHELTER_CASE).is_empty():
		failures.append("На третьей неделе не должно быть перехода до приказа и повторной просьбы уже устроенных семей")
	await _click_secretary_choice(body, scroll, str(gate["title"]))
	_check_december_panel_fit(app, str(gate["title"]))
	await _check_december_daren(app, chapter)
	gate = DECEMBER_CHAPTER.case_for(chapter, DECEMBER_CHAPTER.THIRD_CASE)
	var wicket: Dictionary = gate.get("options", {}).get("pedestrian_wicket", {})
	if not wicket.get("enabled", false):
		failures.append("Разговор в казармах должен открыть бесплатный проход для пеших через калитку")
		return
	await _click_secretary_choice(body, scroll, str(wicket["title"]))
	_check_december_case_result(body, chapter, DECEMBER_CHAPTER.THIRD_CASE, "pedestrian_wicket", gate)
	var signed := CampaignSaveService.load_campaign(autosave_path)
	if signed == null or not DECEMBER_CHAPTER.can_advance(signed) or chapter.state_treasury != gold or chapter.resources != supplies:
		failures.append("Бесплатный приказ о передаче ключа должен сохраниться без расходов и разрешить смену недели")
	await _click_secretary_choice(body, scroll, "← К делам декабря")
	await _click_secretary_choice(body, scroll, "К четвёртой неделе декабря")
	await _check_december_final_case(app, chapter, winter_round, night_toll)

func _check_december_daren(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	if DECEMBER_CHAPTER.case_for(chapter, DECEMBER_CHAPTER.THIRD_CASE).get("options", {}).has("pedestrian_wicket"):
		failures.append("Вариант с калиткой должен появляться после разговора с Дареном")
	await _click_secretary_choice(body, scroll, "Спросить Дарена в казармах")
	var location := app.get("location_scene") as Control
	var dialogue := location.get("dialogue_scroll") as ScrollContainer
	var options := location.get("dialogue_options") as Control
	var panel := location.get("dialogue_panel") as Control
	if not location.visible or location.get("location_id") != "barracks" or location.get("active_person") != "daren" \
		or not DECEMBER_CHAPTER.daren_note(chapter).is_empty() \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or dialogue.get_h_scroll_bar().visible:
		failures.append("Кнопка встречи должна открыть Дарена в казармах до получения сведений")
	await _click_secretary_choice(options, dialogue, "Разобрать смену у ворот")
	var saved := CampaignSaveService.load_campaign(autosave_path)
	var note := DECEMBER_CHAPTER.daren_note(chapter)
	var answer := location.get("dialogue_answer") as Label
	if note.is_empty() or not answer.is_visible_in_tree() or answer.text != note or saved == null \
		or DECEMBER_CHAPTER.daren_note(saved) != note:
		failures.append("Сведения о калитке должны прозвучать в разговоре и сохраниться")
	await _click_secretary_choice(options, dialogue, "Вернуться к делу о ключе")
	if location.visible or not (app.get("secretary_panel") as Control).visible:
		failures.append("Выход из казарм должен возвращать к тому же делу о ключе")

func _check_december_final_case(app: Node, chapter: WorldState, winter_round: String, night_toll: String) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var title := app.get("secretary_title") as Label
	var final_case := DECEMBER_CHAPTER.case_for(chapter, DECEMBER_CHAPTER.FINAL_CASE)
	if final_case.is_empty() or not date.text.begins_with("4-я неделя декабря") \
		or _find_button(body, "Подвести итоги декабря") != null:
		failures.append("Четвёртая неделя должна открывать новое дело прежде итогов месяца")
		return
	await _click_secretary_choice(body, scroll, str(final_case["title"]))
	_check_december_panel_fit(app, str(final_case["title"]))
	var morning: Dictionary = final_case["options"].get("morning_deliveries", {})
	if not morning.get("enabled", false):
		failures.append("В последнем деле должна быть доступна бесплатная утренняя доставка")
		return
	await _click_secretary_choice(body, scroll, str(morning["title"]))
	_check_december_case_result(body, chapter, DECEMBER_CHAPTER.FINAL_CASE, "morning_deliveries", final_case)
	await _click_secretary_choice(body, scroll, "← К делам декабря")
	await _click_secretary_choice(body, scroll, "Подвести итоги декабря")
	_check_december_panel_fit(app, "итоги декабря")
	var closing := body.get_node_or_null("DecemberClosingScene") as Label
	var final := DECEMBER_CHAPTER.closing_scene(chapter)
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if title.text != "Итоги декабря" or closing == null or closing.text != final or final.is_empty() \
		or saved == null or not DECEMBER_CHAPTER.is_complete(saved) or DECEMBER_CHAPTER.week(saved) != 4 \
		or DECEMBER_CHAPTER.closing_scene(saved) != final or DECEMBER_CHAPTER.can_advance(saved) or DECEMBER_CHAPTER.can_continue(saved) \
		or JSON.stringify(saved.facts.get("december_winter_round", {})) != winter_round \
		or JSON.stringify(saved.facts.get("december_night_toll", {})) != night_toll \
		or DECEMBER_CHAPTER.choose(saved, DECEMBER_CHAPTER.FINAL_CASE, "morning_deliveries") != "":
		failures.append("Итоги месяца должны сохраниться вместе с прежними донесениями, без повтора приказа")
	if saved != null and JANUARY_CHAPTER.can_begin(saved):
		await _check_january_opening(app, saved)

func _check_january_opening(app: Node, december: WorldState) -> void:
	if not bool(app.call("_on_load", autosave_path)):
		failures.append("Итог декабря должен загружаться перед новой главой")
		return
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var cases := app.get("cases_button") as Button
	var date := app.get("date_label") as Label
	var state := app.get("state") as WorldState
	var prior_december := JSON.stringify(december.facts["december_chapter"])
	var next_year := december.calendar.year + 1
	await process_frame
	_click(cases.get_global_rect().get_center())
	await _click_secretary_choice(body, scroll, "Начать январь")
	var saved := CampaignSaveService.load_campaign(autosave_path)
	var supply := JANUARY_CHAPTER.case_for(state, JANUARY_CHAPTER.FIRST_CASE)
	if cases.text != "Дела января" or date.text != "1-я неделя января · %d" % next_year or JANUARY_CHAPTER.week(state) != 1 \
		or date.text.contains(str(december.calendar.year)) or state.calendar.year != december.calendar.year \
		or saved == null or JANUARY_CHAPTER.week(saved) != 1 or JANUARY_CHAPTER.can_advance(state) \
		or _find_button(body, "Ко второй неделе января") != null or not JANUARY_CHAPTER.case_for(state, JANUARY_CHAPTER.TOLL_CASE).is_empty() \
		or JSON.stringify(state.facts["december_chapter"]) != prior_december:
		failures.append("Январь должен обновить кнопку и год, сохранить декабрь и не возвращать закрытое дело о плате")
	if supply.is_empty():
		failures.append("На первой неделе должно открыться дело о доставке")
		return
	await _click_secretary_choice(body, scroll, str(supply["title"]))
	_check_december_panel_fit(app, str(supply["title"]))
	var carrying: Dictionary = supply["options"].get("hand_carry_flour", {})
	if not carrying.get("enabled", false):
		failures.append("В деле о доставке должен быть доступен бесплатный перенос муки")
		return
	await _click_secretary_choice(body, scroll, str(carrying["title"]))
	var order := body.get_node_or_null("JanuaryCaseResult") as Label
	var signed := JANUARY_CHAPTER.case_for(state, JANUARY_CHAPTER.FIRST_CASE)
	if order == null or order.text != signed.get("record", {}).get("outcome") \
		or _find_button(body, str(carrying["title"])) != null or not JANUARY_CHAPTER.arrival(state).is_empty() \
		or not JANUARY_CHAPTER.can_advance(state) or state.state_treasury != december.state_treasury or state.resources != december.resources:
		failures.append("Бесплатный приказ должен закрывать варианты и показывать распоряжение до подтверждения доставки")
	await _click_secretary_choice(body, scroll, "← К делам января")
	await _click_secretary_choice(body, scroll, "Ко второй неделе января")
	await _check_january_second_week(app, state, prior_december, next_year)

func _check_january_second_week(app: Node, state: WorldState, prior_december: String, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var arrival := body.get_node_or_null("JanuaryArrival") as Label
	var final_case := JANUARY_CHAPTER.case_for(state, JANUARY_CHAPTER.FINAL_CASE)
	if date.text != "2-я неделя января · %d" % year or arrival == null or arrival.text.is_empty() \
		or arrival.text != JANUARY_CHAPTER.arrival(state) or JANUARY_CHAPTER.can_advance(state) \
		or not JANUARY_CHAPTER.case_for(state, JANUARY_CHAPTER.SHELTER_CASE).is_empty():
		failures.append("После доставки должны появиться второй срок и фактическое донесение, без нового прошения уже устроенных семей")
	if final_case.is_empty():
		failures.append("Во вторую неделю должно открыться дело о хлебе до получки")
		return
	await _click_secretary_choice(body, scroll, "Открыть донесение о доставке")
	_check_selected_winter_evidence(app, state, "january_supply_receipt", "← К делам января")
	await _click_secretary_choice(body, scroll, "← К делам января")
	await _click_secretary_choice(body, scroll, str(final_case["title"]))
	_check_december_panel_fit(app, str(final_case["title"]))
	var credit: Dictionary = final_case["options"].get("guild_credit", {})
	if not credit.get("enabled", false):
		failures.append("В деле о хлебе должен быть доступен бесплатный вариант с поручительством")
		return
	await _click_secretary_choice(body, scroll, str(credit["title"]))
	await _click_secretary_choice(body, scroll, "← К делам января")
	await _click_secretary_choice(body, scroll, "Подвести итоги двух недель")
	var final := JANUARY_CHAPTER.closing_scene(state)
	var inventory := JSON.stringify(state.resources)
	var gold := state.state_treasury
	if final.is_empty() or not JANUARY_CHAPTER.is_complete(state) or not bool(app.call("_on_load", autosave_path)):
		failures.append("Итоги первых недель января должны формироваться и сохраняться")
		return
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	_check_december_panel_fit(app, "итоги первых недель января")
	var saved := app.get("state") as WorldState
	var closing := body.get_node_or_null("JanuaryClosingScene") as Label
	var title := app.get("secretary_title") as Label
	if title.text != "Итоги первых недель января" or closing == null or closing.text != final \
		or not JANUARY_CHAPTER.is_complete(saved) or JANUARY_CHAPTER.can_advance(saved) or JANUARY_CHAPTER.can_begin(saved) \
		or JSON.stringify(saved.facts.get("december_chapter", {})) != prior_december or saved.state_treasury != gold \
		or JSON.stringify(saved.resources) != inventory:
		failures.append("Повторная загрузка должна сохранить январские итоги и декабрьские решения без списаний")
	await _check_january_continue(app, saved, prior_december, year)

func _check_january_continue(app: Node, checkpoint: WorldState, prior_december: String, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var early_records: Dictionary = checkpoint.facts["january_chapter"]["records"].duplicate(true)
	var bread_credit := JSON.stringify(checkpoint.facts.get("january_bread_until_payday", {}))
	var inventory := JSON.stringify(checkpoint.resources)
	var gold := checkpoint.state_treasury
	var continuation := body.get_node_or_null("JanuaryContinue") as Button
	if continuation == null or continuation.text != "Перейти к третьей неделе января" or not JANUARY_CHAPTER.can_continue(checkpoint):
		failures.append("Из сохранённых итогов двух недель должен быть видимый переход к третьей неделе января")
		return
	await _click_secretary_choice(body, scroll, continuation.text)
	var payday := JANUARY_CHAPTER.case_for(checkpoint, JANUARY_CHAPTER.THIRD_CASE)
	var continued := CampaignSaveService.load_campaign(autosave_path)
	if date.text != "3-я неделя января · %d" % year or JANUARY_CHAPTER.week(checkpoint) != 3 \
		or continued == null or JANUARY_CHAPTER.week(continued) != 3 or JANUARY_CHAPTER.can_continue(checkpoint) \
		or _find_button(body, "К четвёртой неделе января") != null or checkpoint.state_treasury != gold \
		or JSON.stringify(checkpoint.resources) != inventory or JSON.stringify(checkpoint.facts["january_chapter"]["records"]) != JSON.stringify(early_records):
		failures.append("Переход должен сохранить третью неделю и прежние решения, без преждевременной выплаты")
	var option: Dictionary = payday.get("options", {}).get("one_paid_shift", {})
	if not option.get("enabled", false):
		failures.append("В деле о расчёте на пристани должен быть доступен бесплатный вариант")
		return
	await _click_secretary_choice(body, scroll, str(payday["title"]))
	_check_december_panel_fit(app, str(payday["title"]))
	await _click_secretary_choice(body, scroll, str(option["title"]))
	_check_january_signed_case(body, checkpoint, JANUARY_CHAPTER.THIRD_CASE, "one_paid_shift", payday)
	var order: Dictionary = checkpoint.facts.get("january_wharf_payday", {})
	if order.get("finished", true) or int(order.get("wage_families_paid", 0)) != 0 \
		or checkpoint.state_treasury != gold or JSON.stringify(checkpoint.resources) != inventory:
		failures.append("Бесплатное распоряжение на пристани должно сохранить средства, а расчёт подтверждается на следующей неделе")
	await _click_secretary_choice(body, scroll, "← К делам января")
	await _click_secretary_choice(body, scroll, "К четвёртой неделе января")
	await _check_january_final_week(app, checkpoint, prior_december, early_records, bread_credit, year)

func _check_january_final_week(app: Node, state: WorldState, prior_december: String, early_records: Dictionary, bread_credit: String, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var arrival := body.get_node_or_null("JanuaryPaydayArrival") as Label
	var order: Dictionary = state.facts.get("january_wharf_payday", {})
	var settlement := str(order.get("arrival_text", ""))
	var final_case := JANUARY_CHAPTER.case_for(state, JANUARY_CHAPTER.LAST_CASE)
	if date.text != "4-я неделя января · %d" % year or not order.get("finished", false) \
		or int(order.get("wage_families_paid", 0)) != 1 or settlement.is_empty() or arrival == null or arrival.text != settlement \
		or _find_button(body, "Подвести итоги января") != null or not JANUARY_CHAPTER.case_for(state, JANUARY_CHAPTER.LATE_SHELTER_CASE).is_empty():
		failures.append("Четвёртая неделя должна показать расчёт без повторного дела об уже устроенных семьях")
	if final_case.is_empty():
		failures.append("На четвёртой неделе должно открыться заключительное дело января")
		return
	await _click_secretary_choice(body, scroll, "Открыть донесение о расчёте")
	_check_selected_winter_evidence(app, state, "january_payday_receipt", "← К делам января")
	await _click_secretary_choice(body, scroll, "← К делам января")
	await _click_secretary_choice(body, scroll, str(final_case["title"]))
	_check_december_panel_fit(app, str(final_case["title"]))
	var carrier: Dictionary = final_case.get("options", {}).get("carrier_first_slot", {})
	if not carrier.get("enabled", false):
		failures.append("В заключительном деле должен быть доступен бесплатный договор с возчиком")
		return
	var gold := state.state_treasury
	var inventory := state.resources.duplicate(true)
	await _click_secretary_choice(body, scroll, str(carrier["title"]))
	_check_january_signed_case(body, state, JANUARY_CHAPTER.LAST_CASE, "carrier_first_slot", final_case)
	await _click_secretary_choice(body, scroll, "← К делам января")
	await _click_secretary_choice(body, scroll, "Подвести итоги января")
	var scene := JANUARY_CHAPTER.closing_scene(state)
	if scene.is_empty() or not JANUARY_CHAPTER.is_complete(state) or not bool(app.call("_on_load", autosave_path)):
		failures.append("Заключительный итог января должен формироваться и сохраняться")
		return
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	_check_december_panel_fit(app, "итоги января")
	var saved := app.get("state") as WorldState
	var closing := body.get_node_or_null("JanuaryClosingScene") as Label
	inventory["grain"] = float(int(inventory["grain"]) + _chapter_balance_change(saved, "january", "grain"))
	if (app.get("secretary_title") as Label).text != "Итоги января" or closing == null or closing.text != scene \
		or JANUARY_CHAPTER.week(saved) != JANUARY_CHAPTER.FINAL_WEEK or not JANUARY_CHAPTER.is_complete(saved) \
		or JANUARY_CHAPTER.can_advance(saved) or JANUARY_CHAPTER.can_continue(saved) \
		or JSON.stringify(saved.facts.get("december_chapter", {})) != prior_december \
		or JSON.stringify(saved.facts.get("january_bread_until_payday", {})) != bread_credit \
		or saved.state_treasury != gold + _chapter_balance_change(saved, "january", "gold") or saved.resources != inventory:
		failures.append("Загрузка итогов месяца должна сохранить старые решения, выплаты и припасы")
	var saved_records: Dictionary = saved.facts.get("january_chapter", {}).get("records", {})
	for case_id: String in early_records:
		if JSON.stringify(saved_records.get(case_id, {})) != JSON.stringify(early_records[case_id]):
			failures.append("Январская развязка не должна менять решения первых двух недель")
			break
	await _check_february_opening(app, saved, year)

func _check_february_opening(app: Node, state: WorldState, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var start := body.get_node_or_null("FebruaryBegin") as Button
	if start == null or start.text != "Начать февраль" or not FEBRUARY_CHAPTER.can_begin(state):
		failures.append("Из итогов января должен быть видимый переход в февраль")
		return
	var january := JSON.stringify(state.facts["january_chapter"])
	var agreement := JSON.stringify(state.facts["january_market_agreement"])
	var gold := state.state_treasury
	var inventory := state.resources.duplicate(true)
	await _click_secretary_choice(body, scroll, start.text)
	if date.text != "1-я неделя февраля · %d" % year or cases.text != "Дела февраля" \
		or FEBRUARY_CHAPTER.week(state) != 1 or _find_button(body, "Ко второй неделе февраля") != null:
		failures.append("На первой неделе февраля должны обновиться дата и дела, а продолжение ждёт решения")
	if not await _sign_month_case(app, state, FEBRUARY_CHAPTER, "February", FEBRUARY_CHAPTER.FIRST_CASE, "divide_load"):
		return
	if not FEBRUARY_CHAPTER.arrival(state).is_empty() or _find_button(body, "Открыть донесение о разгрузке") != null:
		failures.append("До перехода на вторую неделю донесения о разгрузке ещё нет")
	await _click_secretary_choice(body, scroll, "Ко второй неделе февраля")
	var arrival := body.get_node_or_null("FebruaryTrialArrival") as Label
	if date.text != "2-я неделя февраля · %d" % year or arrival == null or arrival.text.is_empty() \
		or arrival.text != FEBRUARY_CHAPTER.arrival(state):
		failures.append("На второй неделе должна прийти фактическая сводка о разгрузке")
	await _click_secretary_choice(body, scroll, "Открыть донесение о разгрузке")
	_check_selected_winter_evidence(app, state, "february_trial_receipt", "← К делам февраля")
	await _click_secretary_choice(body, scroll, "← К делам февраля")
	if not await _check_february_visit(app, state):
		return
	if not await _sign_month_case(app, state, FEBRUARY_CHAPTER, "February", FEBRUARY_CHAPTER.SECOND_CASE, "known_empty_sack", true):
		return
	await _click_secretary_choice(body, scroll, "К третьей неделе февраля")
	if not await _sign_month_case(app, state, FEBRUARY_CHAPTER, "February", FEBRUARY_CHAPTER.THIRD_CASE, "rotate_market_places"):
		return
	await _click_secretary_choice(body, scroll, "К четвёртой неделе февраля")
	if not await _sign_month_case(app, state, FEBRUARY_CHAPTER, "February", FEBRUARY_CHAPTER.FINAL_CASE, "carrier_bond"):
		return
	await _click_secretary_choice(body, scroll, "Подвести итоги февраля")
	var finale := FEBRUARY_CHAPTER.closing_scene(state)
	if finale.is_empty() or not FEBRUARY_CHAPTER.is_complete(state) or not bool(app.call("_on_load", autosave_path)):
		failures.append("Итоги февраля должны появиться и сохраниться")
		return
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	_check_december_panel_fit(app, "итоги февраля")
	var loaded := app.get("state") as WorldState
	var closing := body.get_node_or_null("FebruaryClosingScene") as Label
	inventory["grain"] = float(int(inventory["grain"]) + _chapter_balance_change(loaded, "february", "grain"))
	if (app.get("secretary_title") as Label).text != "Итоги февраля" or closing == null or closing.text != finale \
		or not FEBRUARY_CHAPTER.is_complete(loaded) or FEBRUARY_CHAPTER.can_advance(loaded) \
		or date.text != "4-я неделя февраля · %d" % year or JSON.stringify(loaded.facts["january_chapter"]) != january \
		or JSON.stringify(loaded.facts["january_market_agreement"]) != agreement \
		or loaded.state_treasury != gold + _chapter_balance_change(loaded, "february", "gold") or loaded.resources != inventory:
		failures.append("Автозагрузка итогов февраля должна сохранить январские решения, припасы и бесплатные распоряжения")
	await _click_secretary_choice(body, scroll, "← К итогам января")
	var introduction := app.get("secretary_introduction") as Label
	if introduction.text != "4-я неделя января · %d" % year or date.text != "4-я неделя февраля · %d" % year:
		failures.append("Неделя в январских итогах должна относиться к январю, а дата кампании оставаться февральской")
	await _click_secretary_choice(body, scroll, "К делам февраля")
	if introduction.text != "4-я неделя февраля · %d" % year:
		failures.append("Из январского архива должен сохраняться переход к текущим итогам февраля")
	await _check_march_opening(app, loaded, year)

func _check_march_opening(app: Node, state: WorldState, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var start := body.get_node_or_null("MarchBegin") as Button
	if start == null or start.text != "Начать март" or not MARCH_CHAPTER.can_begin(state):
		failures.append("Из итогов февраля должен быть доступен переход в март")
		return
	var february := JSON.stringify(state.facts["february_chapter"])
	var charter := JSON.stringify(state.facts["february_quay_charter"])
	var gold := state.state_treasury
	var inventory := state.resources.duplicate(true)
	await _click_secretary_choice(body, scroll, start.text)
	if date.text != "1-я неделя марта · %d" % year or cases.text != "Дела марта" \
		or MARCH_CHAPTER.week(state) != 1 or body.get_node_or_null("MarchAdvance") != null:
		failures.append("Март должен начаться с нового дела и не разрешать переход без решения")
	if not await _sign_month_case(app, state, MARCH_CHAPTER, "March", MARCH_CHAPTER.FIRST_CASE, "save_medicines"):
		return
	if not MARCH_CHAPTER.arrival(state).is_empty() or _find_button(body, "Открыть донесение с причала") != null:
		failures.append("Подписанное решение о подводе не должно сразу показывать донесение с причала")
	await _click_secretary_choice(body, scroll, "Ко второй неделе марта")
	var arrival := body.get_node_or_null("MarchIceArrival") as Label
	var closure: Dictionary = state.facts.get("march_ice_closure", {})
	if date.text != "2-я неделя марта · %d" % year or arrival == null or arrival.text.is_empty() \
		or arrival.text != MARCH_CHAPTER.arrival(state) or not closure.get("closed_early", false) \
		or int(closure.get("medicine_crates_saved", 0)) != 2:
		failures.append("Во вторую неделю должен прийти отчёт о закрытии причала и спасённом грузе")
	await _click_secretary_choice(body, scroll, "Открыть донесение с причала")
	_check_selected_winter_evidence(app, state, "march_ice_receipt", "← К делам марта")
	await _click_secretary_choice(body, scroll, "← К делам марта")
	if not await _check_march_visit(app, state):
		return
	if not await _sign_month_case(app, state, MARCH_CHAPTER, "March", MARCH_CHAPTER.SECOND_CASE, "castle_guest_rooms", true):
		return
	var lodging: Dictionary = state.facts.get("march_flood_relief", {})
	if int(lodging.get("stable_households", 0)) != 2:
		failures.append("Решение о комнатах замка должно устроить обе семьи до конца марта")
	await _click_secretary_choice(body, scroll, "К третьей неделе марта")
	if not await _sign_month_case(app, state, MARCH_CHAPTER, "March", MARCH_CHAPTER.THIRD_CASE, "boatmen_contract"):
		return
	var ferry: Dictionary = state.facts.get("march_temporary_ferry", {})
	if int(ferry.get("passenger_groups_carried", 0)) != 1 or int(ferry.get("cargo_lots_carried", 0)) != 3:
		failures.append("Договор с лодочниками должен подтвердить одну группу пеших и три партии груза")
	await _click_secretary_choice(body, scroll, "К четвёртой неделе марта")
	if not await _sign_month_case(app, state, MARCH_CHAPTER, "March", MARCH_CHAPTER.FINAL_CASE, "carrier_survey"):
		return
	await _click_secretary_choice(body, scroll, "Подвести итоги марта")
	var finale := MARCH_CHAPTER.closing_scene(state)
	if finale.is_empty() or not MARCH_CHAPTER.is_complete(state) or not bool(app.call("_on_load", autosave_path)):
		failures.append("Итоги марта должны сохраниться после завершения месяца")
		return
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	_check_december_panel_fit(app, "итоги марта")
	var loaded := app.get("state") as WorldState
	var closing := body.get_node_or_null("MarchClosingScene") as Label
	inventory["grain"] = float(int(inventory["grain"]) + _chapter_balance_change(loaded, "march", "grain"))
	if closing == null or closing.text != finale or not MARCH_CHAPTER.is_complete(loaded) \
		or MARCH_CHAPTER.can_advance(loaded) or date.text != "4-я неделя марта · %d" % year \
		or JSON.stringify(loaded.facts["february_chapter"]) != february or JSON.stringify(loaded.facts["february_quay_charter"]) != charter \
		or loaded.state_treasury != gold + _chapter_balance_change(loaded, "march", "gold") or loaded.resources != inventory:
		failures.append("Загрузка итогов марта должна сохранить договор февраля, ресурсы и результат переправы")
	await _click_secretary_choice(body, scroll, "← К итогам февраля")
	var introduction := app.get("secretary_introduction") as Label
	if introduction.text != "4-я неделя февраля · %d" % year or date.text != "4-я неделя марта · %d" % year:
		failures.append("Итоги февраля должны сохранить свою дату, когда кампания уже в марте")
	await _click_secretary_choice(body, scroll, "К делам марта")
	if introduction.text != "4-я неделя марта · %d" % year:
		failures.append("Из февральского архива должен работать возврат к мартовским итогам")
	await _check_spring_chapters(app, loaded, year)

func _check_spring_chapters(app: Node, state: WorldState, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var march := JSON.stringify([state.facts["march_chapter"], state.facts["march_crossing_agreement"]])
	var gold := state.state_treasury
	var resources := state.resources.duplicate(true)
	if not await _begin_spring_month(app, state, APRIL_CHAPTER, "April", "апрель", "апреля", year):
		return
	if not await _sign_month_case(app, state, APRIL_CHAPTER, "April", APRIL_CHAPTER.FIRST_CASE, "split_seed_stock"):
		return
	await _check_spring_report(app, state, APRIL_CHAPTER, "April", "апреля", "AprilFreightArrival", "Открыть донесение о первом рейсе", "april_freight_receipt", year)
	for step: Array in [
		[APRIL_CHAPTER.SECOND_CASE, "publish_estimate", "К третьей неделе апреля"],
		[APRIL_CHAPTER.THIRD_CASE, "lend_repair_timber", "К четвёртой неделе апреля"],
		[APRIL_CHAPTER.FINAL_CASE, "alternate_teams", "Подвести итоги апреля"]
	]:
		if not await _sign_month_case(app, state, APRIL_CHAPTER, "April", step[0], step[1]):
			return
		await _advance_spring_step(app, "April", step[2])
	if not APRIL_CHAPTER.is_complete(state) or body.get_node_or_null("AprilClosingScene") == null:
		failures.append("Все четыре распоряжения должны приводить к итогу апреля")
		return
	var april := JSON.stringify(JSON.parse_string(JSON.stringify([
		state.facts["april_chapter"], state.facts["april_river_homes"], state.facts["april_sowing_pact"]
	])))
	if not await _begin_spring_month(app, state, MAY_CHAPTER, "May", "май", "мая", year):
		return
	if not await _sign_month_case(app, state, MAY_CHAPTER, "May", MAY_CHAPTER.FIRST_CASE, "sow_ready_fields"):
		return
	await _check_spring_report(app, state, MAY_CHAPTER, "May", "мая", "MayFieldsArrival", "Открыть донесение о севе", "may_fields_receipt", year)
	var sowing: Dictionary = state.facts.get("may_fields", {})
	if not sowing.get("river_house_rechecked", false) or int(sowing.get("river_households_returned", 0)) != 2:
		failures.append("Майское донесение должно подтвердить возвращение семьи после апрельского ремонта")
	if not await _check_may_visit(app, state):
		return
	if not await _sign_month_case(app, state, MAY_CHAPTER, "May", MAY_CHAPTER.SECOND_CASE, "witness_line_agreement", true):
		return
	await _advance_spring_step(app, "May", "К третьей неделе мая")
	if not await _sign_month_case(app, state, MAY_CHAPTER, "May", MAY_CHAPTER.THIRD_CASE, "estate_team"):
		return
	await _advance_spring_step(app, "May", "К четвёртой неделе мая")
	if not await _sign_month_case(app, state, MAY_CHAPTER, "May", MAY_CHAPTER.FINAL_CASE, "lease_work_credit"):
		return
	await _advance_spring_step(app, "May", "Подвести итоги мая")
	var finale := MAY_CHAPTER.closing_scene(state)
	if finale.is_empty() or not MAY_CHAPTER.is_complete(state) or not bool(app.call("_on_load", autosave_path)):
		failures.append("Итоги весны должны сохраниться после завершения мая")
		return
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	_check_december_panel_fit(app, "итоги мая")
	var loaded := app.get("state") as WorldState
	var closing := body.get_node_or_null("MayClosingScene") as Label
	var spring_gold := gold + _chapter_balance_change(loaded, "april", "gold") + _chapter_balance_change(loaded, "may", "gold")
	var spring_grain := int(resources["grain"]) + _chapter_balance_change(loaded, "april", "grain") + _chapter_balance_change(loaded, "may", "grain")
	if closing == null or closing.text != finale or not MAY_CHAPTER.is_complete(loaded) or MAY_CHAPTER.can_advance(loaded) \
		or date.text != "4-я неделя мая · %d" % year or cases.text != "Дела мая" \
		or JSON.stringify([loaded.facts["march_chapter"], loaded.facts["march_crossing_agreement"]]) != march \
		or JSON.stringify([loaded.facts["april_chapter"], loaded.facts["april_river_homes"], loaded.facts["april_sowing_pact"]]) != april \
		or loaded.state_treasury != spring_gold or int(loaded.resources["wood"]) != int(resources["wood"]) - 2 \
		or int(loaded.resources["grain"]) != spring_grain:
		failures.append("Загрузка мая должна сохранить архивы и учесть балки ровно один раз")
	var archived_months := [["← К итогам апреля", "апреля"], ["← К итогам марта", "марта"],
		["К делам апреля", "апреля"], ["К делам мая", "мая"]]
	for page: Array in archived_months:
		await _click_secretary_choice(body, scroll, page[0])
		var introduction := app.get("secretary_introduction") as Label
		if introduction.text != "4-я неделя %s · %d" % [page[1], year] or date.text != "4-я неделя мая · %d" % year:
			failures.append("Архив за %s должен показать собственную дату, сохранив текущий месяц на карте" % page[1])
	await _check_june_chapter(app, loaded, year)

func _chapter_balance_change(state: WorldState, month: String, resource: String) -> int:
	var report := state.city_economy_report(month)
	return int(report.get(resource + "_after", 0)) - int(report.get(resource + "_before", 0))

func _check_june_chapter(app: Node, state: WorldState, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	var may := JSON.stringify(state.facts["may_chapter"])
	var june_begin := body.get_node_or_null("JuneBegin") as Button
	if june_begin == null or june_begin.text != "Начать июнь" or not JUNE_CHAPTER.can_begin(state) \
		or body.get_node_or_null("CampaignEndNotice") != null or not state.can_start_long_term_work():
		failures.append("Майское сохранение должно открывать вход в июнь и сохранять доступ к городским работам")
		return
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	var guide := app.get("guide_button") as Button
	if not guide.is_visible_in_tree() or guide.disabled or guide.text != "Начать июнь":
		failures.append("Переход из итогов мая в июнь должен быть виден на карте")
		return
	_click(guide.get_global_rect().get_center())
	await process_frame
	if JUNE_CHAPTER.week(state) != 1 or date.text != "1-я неделя июня · %d" % year or cases.text != "Дела июня":
		failures.append("Начало июня с карты должно открыть первые дела и сменить дату")
		return
	var first := JUNE_CHAPTER.case_for(state, JUNE_CHAPTER.FIRST_CASE)
	if first.is_empty() or not first.has("options"):
		failures.append("На первой неделе июня должно открываться дело о дороге")
		return
	await _click_secretary_choice(body, scroll, str(first["title"]))
	var observed_option := await _check_june_crossing_visit(app, state, first["options"])
	if observed_option.is_empty() or not await _sign_month_case(app, state, JUNE_CHAPTER, "June", JUNE_CHAPTER.FIRST_CASE, observed_option, true):
		return
	await _advance_spring_step(app, "June", "Ко второй неделе июня")
	var arrival := body.get_node_or_null("JuneCrossingArrival") as Label
	if date.text != "2-я неделя июня · %d" % year or arrival == null or arrival.text.is_empty() \
		or arrival.text != JUNE_CHAPTER.arrival(state):
		failures.append("Вторая неделя июня должна показать итог проверки дороги")
	await _click_secretary_choice(body, scroll, "Открыть запись о проезде")
	_check_selected_winter_evidence(app, state, "june_crossing_register", "← К делам июня")
	await _click_secretary_choice(body, scroll, "← К делам июня")
	var steps := [[JUNE_CHAPTER.SECOND_CASE, "К третьей неделе июня"],
		[JUNE_CHAPTER.THIRD_CASE, "К четвёртой неделе июня"], [JUNE_CHAPTER.FINAL_CASE, "Подвести итоги июня"]]
	for step: Array in steps:
		var entry := JUNE_CHAPTER.case_for(state, step[0])
		var choice := ""
		for option_id: String in entry.get("options", {}):
			var option: Dictionary = entry["options"][option_id]
			if option.get("enabled", false) and option.get("cost", {}).is_empty():
				choice = option_id
				break
		if choice.is_empty() or not await _sign_month_case(app, state, JUNE_CHAPTER, "June", step[0], choice):
			failures.append("Июньское дело %s должно завершаться доступным распоряжением" % step[0])
			return
		await _advance_spring_step(app, "June", step[1])
	var finale := JUNE_CHAPTER.closing_scene(state)
	if finale.is_empty() or not JUNE_CHAPTER.is_complete(state) or not bool(app.call("_on_load", autosave_path)):
		failures.append("Июньская развязка должна пережить автосохранение и загрузку")
		return
	await process_frame
	_click(cases.get_global_rect().get_center())
	await process_frame
	_check_december_panel_fit(app, "итоги июня")
	var loaded := app.get("state") as WorldState
	var closing := body.get_node_or_null("JuneClosingScene") as Label
	var end_notice := body.get_node_or_null("FirstBookEndNotice") as Label
	if closing == null or closing.text != finale or end_notice == null or not end_notice.is_visible_in_tree() \
		or not JUNE_CHAPTER.is_complete(loaded) or JUNE_CHAPTER.can_advance(loaded) \
		or body.get_node_or_null("JulyBegin") == null or not loaded.can_start_long_term_work() \
		or date.text != "4-я неделя июня · %d" % year or JSON.stringify(loaded.facts["may_chapter"]) != may:
		failures.append("Итоги июня должны сохранять развязку первой книги, открывать июль и помнить дела мая")
	await _check_june_economy(app, loaded)
	var before_archive := loaded.to_data()
	await _click_secretary_choice(body, scroll, "← К итогам мая")
	var first_may: Dictionary = MAY_CHAPTER.case_for(loaded, MAY_CHAPTER.FIRST_CASE)
	await _click_secretary_choice(body, scroll, str(first_may["title"]) + " · решение записано")
	var archived := body.get_node_or_null("MayCaseResult") as Label
	var advance := app.get("chapter_advance_button") as Button
	if archived == null or archived.text != first_may["record"]["outcome"] or body.get_node_or_null("MayAdvance") != null \
		or advance.is_visible_in_tree() or date.text != "4-я неделя июня · %d" % year or loaded.to_data() != before_archive:
		failures.append("Майское распоряжение в архиве июня должно быть доступно только для чтения")
	await _check_summer_chapters(app, loaded, year)

func _check_summer_chapters(app: Node, state: WorldState, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var date := app.get("date_label") as Label
	var archive := JSON.stringify(state.facts["june_chapter"])
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	var guide := app.get("guide_button") as Button
	if not guide.is_visible_in_tree() or guide.disabled or guide.text != "Начать июль":
		failures.append("С карты после итогов июня должен открываться июль")
		return
	_click(guide.get_global_rect().get_center())
	await process_frame
	if JULY_CHAPTER.week(state) != 1 or date.text != "1-я неделя июля · %d" % year:
		failures.append("Летнее дело должно начинаться с первой недели июля")
		return
	if not await _play_late_month(app, state, JULY_CHAPTER, "July", "июля"):
		return
	if not await _begin_spring_month(app, state, AUGUST_CHAPTER, "August", "август", "августа", year):
		return
	if not await _play_late_month(app, state, AUGUST_CHAPTER, "August", "августа"):
		return
	var finale := AUGUST_CHAPTER.closing_scene(state)
	if finale.is_empty() or not AUGUST_CHAPTER.is_complete(state) or not bool(app.call("_on_load", autosave_path)):
		failures.append("Августовский итог должен пережить автосохранение")
		return
	await process_frame
	_click((app.get("cases_button") as Button).get_global_rect().get_center())
	await process_frame
	var loaded := app.get("state") as WorldState
	var closing := body.get_node_or_null("AugustClosingScene") as Label
	var end_notice := body.get_node_or_null("SummerEndNotice") as Label
	if closing == null or closing.text != finale or end_notice == null or not end_notice.is_visible_in_tree() \
		or not AUGUST_CHAPTER.is_complete(loaded) or date.text != "4-я неделя августа · %d" % year \
		or JSON.stringify(loaded.facts["june_chapter"]) != archive or body.get_node_or_null("September1249Begin") == null:
		failures.append("Финал лета должен сохранять прежние решения и открывать сентябрь")
	await _check_summer_archive_menu(app, loaded, year)
	await _check_summer_diplomacy(app, loaded)
	await _check_autumn_continuation(app, loaded, year)

func _check_autumn_continuation(app: Node, state: WorldState, year: int) -> void:
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	var guide := app.get("guide_button") as Button
	if not guide.is_visible_in_tree() or guide.disabled or guide.text != "Начать сентябрь":
		failures.append("После августа карта должна предлагать переход к осеннему урожаю")
		return
	_click(guide.get_global_rect().get_center())
	await process_frame
	if not await _play_late_month(app, state, SEPTEMBER_1249_CHAPTER, "September1249", "сентября"):
		return
	if not await _begin_spring_month(app, state, OCTOBER_1249_CHAPTER, "October1249", "октябрь", "октября", year):
		return
	if not await _check_reserve_plan(app, state):
		return
	await _advance_spring_step(app, "October1249", "Ко второй неделе октября")
	if OCTOBER_1249_CHAPTER.arrival(state).is_empty():
		failures.append("На второй неделе октября должна появиться ведомость выдачи")
	if not await _play_late_month(app, state, OCTOBER_1249_CHAPTER, "October1249", "октября", 1):
		return
	var body := app.get("secretary_case_body") as Control
	var date := app.get("date_label") as Label
	if body.get_node_or_null("CampaignEndNotice") != null or date.text != "4-я неделя октября · %d" % year \
			or not state.can_start_long_term_work() or body.get_node_or_null("November1249Begin") == null:
		failures.append("После итогов октября 1249 года должны оставаться доступны ноябрь и городские работы")
	var menu := (app.get("chapter_archive_menu") as MenuButton).get_popup()
	var old_october := false
	var new_october := false
	for index: int in menu.item_count:
		var title := menu.get_item_text(index)
		old_october = old_october or title == "Октябрь %d" % (year - 1)
		new_october = new_october or title == "Октябрь %d" % year
	if not old_october or not new_october:
		failures.append("В летописи должны быть видны оба октября с разными годами")
	await _check_winter_continuation(app, state, year)

func _check_winter_continuation(app: Node, state: WorldState, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var date := app.get("date_label") as Label
	var october: Variant = JSON.parse_string(JSON.stringify(state.facts["october1249_winter"]))
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	var guide := app.get("guide_button") as Button
	if not guide.is_visible_in_tree() or guide.text != "Начать ноябрь":
		failures.append("Карта после октябрьского сохранения должна вести в ноябрь 1249 года")
		return
	_click(guide.get_global_rect().get_center())
	await process_frame
	var stock := body.get_node_or_null("CurrentWinterStock") as Label
	var winter_amount := "Под зимней печатью — %d" % state.winter_grain_remaining()
	if stock == null or not stock.text.contains(winter_amount) or date.text != "1-я неделя ноября · %d" % year:
		failures.append("В начале ноября должны быть видны правильная дата и оставшийся запас под печатью")
	if not await _play_late_month(app, state, NOVEMBER_1249_CHAPTER, "November1249", "ноября"):
		return
	if not await _begin_spring_month(app, state, DECEMBER_1249_CHAPTER, "December1249", "декабрь", "декабря", year):
		return
	if not await _play_late_month(app, state, DECEMBER_1249_CHAPTER, "December1249", "декабря"):
		return
	var ending := DECEMBER_1249_CHAPTER.closing_scene(state)
	if ending.is_empty() or body.get_node_or_null("YearEndNotice") == null or body.get_node_or_null("January1250Begin") == null \
			or date.text != "4-я неделя декабря · %d" % year or not state.can_start_long_term_work():
		failures.append("Итоги декабря должны открывать январское дело и сохранять доступ к городским работам")
	var menu := (app.get("chapter_archive_menu") as MenuButton).get_popup()
	var dated_pages := {
		"november_chapter": "Ноябрь %d" % (year - 1), "november1249_chapter": "Ноябрь %d" % year,
		"december_chapter": "Декабрь %d" % (year - 1), "december1249_chapter": "Декабрь %d" % year
	}
	for index: int in menu.item_count:
		var page: String = menu.get_item_metadata(index) if not menu.is_item_separator(index) else ""
		if menu.get_item_text(index) == dated_pages.get(page):
			dated_pages.erase(page)
	if not dated_pages.is_empty():
		failures.append("В летописи должны различаться ноябрь и декабрь обоих годов")
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if saved == null or DECEMBER_1249_CHAPTER.closing_scene(saved) != ending \
			or saved.facts.get("october1249_winter") != october:
		failures.append("Автосохранение должно сохранить декабрьский итог и прежнее октябрьское распоряжение")
	var january_year := year + 1
	if not await _begin_spring_month(app, state, JANUARY_1250_CHAPTER, "January1250", "январь", "января", january_year):
		return
	if not await _play_late_month(app, state, JANUARY_1250_CHAPTER, "January1250", "января"):
		return
	var last_scene := JANUARY_1250_CHAPTER.closing_scene(state)
	var finale_title := app.get("secretary_title") as Label
	if last_scene.is_empty() or not state.is_campaign_complete() or state.can_govern() \
			or body.get_node_or_null("CampaignEndNotice") == null or body.get_node_or_null("CampaignEndingTitle") == null \
			or not finale_title.text.contains("Итог Арденской летописи") \
			or date.text != "4-я неделя января · %d" % january_year:
		failures.append("Январская развязка должна завершиться итогом кампании на новой дате")
	_check_december_panel_fit(app, "итог Арденской летописи")
	saved = CampaignSaveService.load_campaign(autosave_path)
	if saved == null or JANUARY_1250_CHAPTER.closing_scene(saved) != last_scene or DECEMBER_1249_CHAPTER.closing_scene(saved) != ending:
		failures.append("Итог кампании и прежний декабрьский итог должны одновременно сохраняться и загружаться")
	var january_entries := {}
	for index: int in menu.item_count:
		if not menu.is_item_separator(index) and menu.get_item_text(index).begins_with("Январь"):
			january_entries[menu.get_item_metadata(index)] = menu.get_item_text(index)
	if january_entries.get("january_chapter") != "Январь %d" % year or january_entries.get("january1250_chapter") != "Январь %d" % january_year:
		failures.append("В летописи должны различаться январь 1249 и январь 1250 года")
	await _check_finished_campaign_management(app, state)

func _check_reserve_plan(app: Node, state: WorldState) -> bool:
	var stock := int(state.resources.get("grain", 0))
	if stock < 4:
		failures.append("Сценарий проверки должен оставить в амбаре хотя бы четыре меры для раскладки")
		return false
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	var map := app.get("illustrated_map") as Control
	var granary: Button = (map.get("_markers") as Dictionary).get("granary")
	_click(granary.get_global_rect().get_center())
	await process_frame
	var manage := _find_button(app.get("location_scene"), "Управление местом")
	if manage == null:
		failures.append("Из амбаров должен открываться доступ к осенней раскладке")
		return false
	_click(manage.get_global_rect().get_center())
	await process_frame
	var action := _find_button(app.get("building_actions"), "К раскладке зерна")
	if action == null:
		failures.append("Управление амбаром должно вести прямо к раскладке")
		return false
	(app.get("building_scroll") as ScrollContainer).ensure_control_visible(action)
	await process_frame
	_click(action.get_global_rect().get_center())
	await process_frame
	var body := app.get("secretary_case_body") as Control
	var seal := app.get("reserve_plan_seal") as Button
	_check_december_panel_fit(app, "ручная раскладка зерна")
	for control_name: String in ["ReserveWinterIncrease", "ReserveWinterIncrease", "ReserveVillagesIncrease", "ReserveBakersIncrease"]:
		var control := body.find_child(control_name, true, false) as Button
		if control == null or control.disabled:
			failures.append("Раскладка должна позволять добавить меру по каждому назначению")
			return false
		_click(control.get_global_rect().get_center())
		await process_frame
	if OCTOBER_RESERVE.plan(state) != {"winter": 2, "villages": 1, "bakers": 1} or int(state.resources.get("grain", 0)) != stock \
		or seal.disabled or not root.get_visible_rect().encloses(seal.get_global_rect()):
		failures.append("Редактирование раскладки должно показать четыре меры, сохранив общий запас до печати")
		return false
	_click(seal.get_global_rect().get_center())
	await process_frame
	var saved := CampaignSaveService.load_campaign(autosave_path)
	var record := OCTOBER_1249_CHAPTER.case_for(state, OCTOBER_1249_CHAPTER.FIRST_CASE)
	if record.get("record", {}).get("choice") != "custom_plan" or int(state.resources.get("grain", 0)) != stock - 4 \
		or saved == null or saved.resources.get("grain") != stock - 4 or seal.is_visible_in_tree():
		failures.append("Печать должна списывать четыре меры один раз и открывать сохранённый результат")
		return false
	return true

func _check_summer_archive_menu(app: Node, state: WorldState, year: int) -> void:
	var panel := app.get("secretary_panel") as Control
	var menu := panel.find_child("ChapterArchiveMenu", true, false) as MenuButton
	if menu == null or not menu.is_visible_in_tree():
		failures.append("В итогах лета должен быть доступен список пройденных месяцев")
		return
	var popup := menu.get_popup()
	var july_index := -1
	for index: int in popup.item_count:
		if popup.get_item_metadata(index) == "july_chapter" and popup.get_item_text(index) == "Июль %d" % year:
			july_index = index
	if july_index < 0:
		failures.append("В летописи должен быть указан июль текущего года")
		return
	var before := state.to_data()
	popup.index_pressed.emit(july_index)
	await process_frame
	var body := app.get("secretary_case_body") as Control
	var date := app.get("date_label") as Label
	if body.get_node_or_null("JulyClosingScene") == null or date.text != "4-я неделя августа · %d" % year \
		or (app.get("chapter_advance_button") as Button).is_visible_in_tree() or state.to_data() != before:
		failures.append("Выбор месяца в летописи открывает архив, сохраняя текущую дату и решения")

func _check_summer_diplomacy(app: Node, state: WorldState) -> void:
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	var map := app.get("illustrated_map") as Control
	var embassy: Button = (map.get("_markers") as Dictionary).get("embassy")
	_click(embassy.get_global_rect().get_center())
	await process_frame
	var location := app.get("location_scene") as Control
	var manage := _find_button(location, "Управление местом")
	if not location.visible or manage == null:
		failures.append("Двор послов должен вести к управлению отношениями с соседями")
		return
	_click(manage.get_global_rect().get_center())
	await process_frame
	var actions := app.get("building_actions") as Control
	var picker := actions.find_child("DiplomacyNeighborPicker", true, false) as OptionButton
	var terms := actions.find_child("NorthernAgreementTerms", true, false) as Label
	var treasury := actions.find_child("DiplomacyTreasury", true, false) as Label
	if picker == null or picker.item_count != 3 or picker.get_selected_metadata() != "north_march" \
		or terms == null or terms.text != state.facts["august_charter"]["summary"] \
		or treasury == null or treasury.text != "Казна %d" % state.state_treasury:
		failures.append("Во дворе послов должны быть три соседа, актуальные условия Марки и остаток казны")
		return
	var before := state.to_data()
	picker.item_selected.emit(1)
	await process_frame
	picker = actions.find_child("DiplomacyNeighborPicker", true, false) as OptionButton
	if picker == null or picker.get_selected_metadata() != "sarna" \
		or actions.find_child("NorthernAgreementTerms", true, false) != null or state.to_data() != before:
		failures.append("Переключение на Сарну должно показывать её предложения и сохранять состояние кампании")

func _play_late_month(app: Node, state: WorldState, chapter: GDScript, key: String, genitive: String, first_step: int = 0) -> bool:
	var advance_captions := ["Ко второй неделе ", "К третьей неделе ", "К четвёртой неделе ", "Подвести итоги "]
	for step: int in range(first_step, advance_captions.size()):
		var case_id: String = chapter.current_case_id(state)
		var terms: Dictionary = chapter.case_for(state, case_id)
		var options: Dictionary = terms.get("options", {})
		var choice := ""
		var two_places := case_id in [DECEMBER_1249_CHAPTER.THIRD_CASE, JANUARY_1250_CHAPTER.SECOND_CASE]
		if step == 0:
			choice = await _check_summer_contact(app, state, chapter, key, case_id, terms)
		elif two_places:
			choice = await _check_convoy_visits(app, state, chapter, case_id)
		else:
			for option_id: String in options:
				var option: Dictionary = options[option_id]
				if option.get("enabled", false) and option.get("cost", {}).is_empty():
					choice = option_id
					break
		var case_open := step == 0 or two_places
		if choice.is_empty() or not await _sign_month_case(app, state, chapter, key, case_id, choice, case_open):
			failures.append("Дело «%s» должно завершаться доступным распоряжением" % case_id)
			return false
		await _advance_spring_step(app, key, advance_captions[step] + genitive)
		if step == 0 and chapter.arrival(state).is_empty():
			failures.append("Первая неделя %s должна завершаться донесением о грузе" % genitive)
			return false
	return chapter.is_complete(state)

func _check_convoy_visits(app: Node, state: WorldState, chapter: GDScript, case_id: String) -> String:
	var map := app.get("illustrated_map") as Control
	var secondary := DECEMBER_1249_CHAPTER.GRAIN_AUDIT if chapter == DECEMBER_1249_CHAPTER else JANUARY_1250_CHAPTER.MARKET_CHECK
	var contacts := [chapter.VISITS[case_id], secondary]
	for contact: Dictionary in contacts:
		_press_key(KEY_ESCAPE)
		_press_key(KEY_ESCAPE, false)
		await process_frame
		var marker: Button = (map.get("_markers") as Dictionary).get(contact["location"])
		if marker == null or marker.icon == null or not marker.tooltip_text.contains(contact["title"]):
			failures.append("На карте должна быть отдельная метка участника проверки: " + str(contact["title"]))
			return ""
		_click(marker.get_global_rect().get_center())
		await process_frame
		await process_frame
		var location := app.get("location_scene") as Control
		var actor: Control = (location.get("person_actors") as Dictionary).get(contact["person"])
		if actor == null or not actor.is_visible_in_tree():
			failures.append("Участник проверки должен присутствовать в связанной локации")
			return ""
		_click(actor.get_global_rect().get_center())
		await process_frame
		var controls := location.get("dialogue_options") as Control
		var scroll := location.get("dialogue_scroll") as ScrollContainer
		if location.get("active_case_id") != case_id or scroll.get_h_scroll_bar().visible:
			failures.append("Заметка о пропавшем обозе должна открываться через персонажа и читаться без горизонтальной прокрутки")
			return ""
		await _click_secretary_choice(controls, scroll, contact["action"])
		await _click_secretary_choice(controls, scroll, contact["return"])
		if location.visible or app.get("month_case_id") != case_id:
			failures.append("После выезда игрок должен вернуться к тому же решению об обозе")
			return ""
	var loaded := CampaignSaveService.load_campaign(autosave_path)
	var current: Dictionary = state.facts.get(chapter.FACT, {})
	if loaded == null or loaded.facts.get(chapter.FACT) != JSON.parse_string(JSON.stringify(current)):
		failures.append("Обе записи о пропавшем обозе должны сохраняться после выезда")
		return ""
	var candidates := ["reconcile_grain_register"] if chapter == DECEMBER_1249_CHAPTER else ["publish_chain", "publish_route", "show_limits"]
	var available: Dictionary = chapter.case_for(state, case_id).get("options", {})
	for option: String in candidates:
		if available.get(option, {}).get("enabled", false):
			return option
	failures.append("После двух выездов должен оставаться доступен правдивый итог сверки")
	return ""

func _check_summer_contact(app: Node, state: WorldState, chapter: GDScript, key: String, case_id: String, terms: Dictionary) -> String:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var contact: Dictionary = chapter.VISITS[case_id]
	await _click_secretary_choice(body, scroll, str(terms["title"]))
	if body.get_node_or_null(key + "Visit") == null:
		failures.append("Летнее дело должно вести к выезду за сведениями")
		return ""
	await _click_secretary_choice(body, scroll, str(contact["caption"]))
	var location := app.get("location_scene") as Control
	var dialogue := location.get("dialogue_scroll") as ScrollContainer
	var options := location.get("dialogue_options") as Control
	if not location.visible or location.get("location_id") != contact["location"] \
		or not root.get_visible_rect().encloses(location.get("dialogue_panel").get_global_rect()):
		failures.append("Диалог перед отправлением должен открыться в нужном месте и поместиться в окно")
		return ""
	await _click_secretary_choice(options, dialogue, str(contact["action"]))
	var saved := CampaignSaveService.load_campaign(autosave_path)
	var note: String = chapter.note_for(state, case_id)
	if note.is_empty() or saved == null or chapter.note_for(saved, case_id) != note:
		failures.append("Во время выезда должны сохраняться полученные сведения")
		return ""
	await _click_secretary_choice(options, dialogue, str(contact["return"]))
	var updated: Dictionary = chapter.case_for(state, case_id)
	for id: String in updated.get("options", {}):
		var option: Dictionary = updated["options"][id]
		if not terms["options"].has(id) and option.get("enabled", false) and option.get("cost", {}).is_empty():
			return id
	failures.append("Сведения о грузе должны открыть доступный новый вариант")
	return ""

func _check_june_economy(app: Node, state: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var report := state.city_economy_report("june")
	var toggle := body.get_node_or_null("MonthlyEconomySummary") as Button
	if report.is_empty() or toggle == null or not toggle.text.begins_with("▸ Казна"):
		failures.append("В итогах июня должна открываться сводка казны и зерна")
		return
	var before := state.to_data()
	await _click_secretary_choice(body, scroll, toggle.text)
	_check_december_panel_fit(app, "итоги июня с открытой сводкой")
	toggle = body.get_node_or_null("MonthlyEconomySummary") as Button
	var lines: Array[String] = []
	_collect_visible_label_text(body, lines)
	var gold_sources: Dictionary = report["gold_sources"]
	for source: String in gold_sources:
		var line := "%s %+d" % [source, int(gold_sources[source])]
		if not lines.any(func(item: String) -> bool: return item.begins_with("Казна · ") and item.contains(line)):
			failures.append("Раскрытая сводка должна объяснять, откуда взялась строка «%s»" % source)
	if toggle == null or not toggle.text.begins_with("▾ Казна") or state.to_data() != before:
		failures.append("Открытие сводки не должно повторно начислять ресурсы")
		return
	await _click_secretary_choice(body, scroll, toggle.text)

func _check_june_crossing_visit(app: Node, state: WorldState, previous_options: Dictionary) -> String:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	await _click_secretary_choice(body, scroll, "К Илве на двор послов")
	var location := app.get("location_scene") as Control
	var dialogue := location.get("dialogue_scroll") as ScrollContainer
	var panel := location.get("dialogue_panel") as Control
	var options := location.get("dialogue_options") as Control
	if not location.visible or location.get("location_id") != "embassy" or not panel.is_visible_in_tree() \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or dialogue.get_h_scroll_bar().visible:
		failures.append("Осмотр к июньскому делу должен открываться у речного двора и помещаться в окно")
		return ""
	var before := state.resources.duplicate(true)
	var gold := state.state_treasury
	var fatigue := state.ruler_fatigue
	await _click_secretary_choice(options, dialogue, "Узнать, где застряли возы")
	var answer := location.get("dialogue_answer") as Label
	var saved := CampaignSaveService.load_campaign(autosave_path)
	var note := str(state.facts["june_chapter"].get("crossing_note", ""))
	if note.is_empty() or answer.text != note or saved == null or saved.facts["june_chapter"].get("crossing_note") != note \
		or state.resources != before or state.state_treasury != gold or state.ruler_fatigue != fatigue:
		failures.append("Обход должен сохранить найденную причину сбоя без расхода припасов")
		return ""
	await _click_secretary_choice(options, dialogue, "Вернуться к делу о дороге")
	var updated := JUNE_CHAPTER.case_for(state, JUNE_CHAPTER.FIRST_CASE)
	if location.visible or app.get("secretary_page") != "june_case" or updated.is_empty():
		failures.append("Возврат с речного двора должен открыть то же незавершённое дело")
		return ""
	for option_id: String in updated["options"]:
		var option: Dictionary = updated["options"][option_id]
		if not previous_options.has(option_id) and option.get("enabled", false) and option.get("cost", {}).is_empty():
			return option_id
	failures.append("После осмотра должен появиться доступный способ освободить сток")
	return ""

func _check_finished_campaign_management(app: Node, campaign: WorldState) -> void:
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	var map := app.get("illustrated_map") as Control
	var school: Button = (map.get("_markers") as Dictionary).get("school")
	if school == null or school.disabled:
		failures.append("После финала игрок должен по-прежнему иметь доступ к школе с карты")
		return
	var before := campaign.to_data()
	_click(school.get_global_rect().get_center())
	await process_frame
	await process_frame
	var location := app.get("location_scene") as Control
	if not location.visible or location.get("location_id") != "school":
		failures.append("Завершённая глава должна сохранять привычный переход с карты к школе")
		return
	var manage := _find_button(location, "Управление местом")
	if manage == null or not manage.is_visible_in_tree() or manage.disabled:
		failures.append("После финала сведения о школе должны оставаться доступны")
		return
	_click(manage.get_global_rect().get_center())
	await process_frame
	if not (app.get("building_panel") as Control).visible:
		failures.append("Просмотр сведений о школе должен открывать панель управления")
	var actions := app.get("building_actions") as Control
	for caption in ["Начать строительство", "Исследовать", "Осмотреть объект"]:
		var button := _find_button(actions, caption)
		if button != null and button.is_visible_in_tree() and not button.disabled:
			failures.append("После финала действие «%s» не должно менять итоговую кампанию" % caption)
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	if campaign.to_data() != before:
		failures.append("Просмотр городской локации после финала не должен менять состояние кампании")
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	_click((app.get("cases_button") as Button).get_global_rect().get_center())
	await process_frame

func _begin_spring_month(app: Node, state: WorldState, chapter: GDScript, key: String, month: String, genitive: String, year: int) -> bool:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var start := body.get_node_or_null(key + "Begin") as Button
	if start == null or start.text != "Начать " + month or not chapter.can_begin(state):
		failures.append("Из итогов предыдущего месяца должен быть доступен переход в %s" % month)
		return false
	await _click_secretary_choice(body, scroll, start.text)
	var date := app.get("date_label") as Label
	var cases := app.get("cases_button") as Button
	if chapter.week(state) != 1 or date.text != "1-я неделя %s · %d" % [genitive, year] \
		or cases.text != "Дела " + genitive or body.get_node_or_null(key + "Advance") != null:
		failures.append("В начале %s должны смениться дата и дела. Переход ждёт распоряжения" % genitive)
		return false
	return true

func _check_spring_report(app: Node, state: WorldState, chapter: GDScript, key: String, genitive: String, label_name: String, caption: String, evidence: String, year: int) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	if not chapter.arrival(state).is_empty() or _find_button(body, caption) != null:
		failures.append("Донесение за первую неделю %s должно ждать подтверждения" % genitive)
	await _advance_spring_step(app, key, "Ко второй неделе " + genitive)
	var arrival := body.get_node_or_null(label_name) as Label
	var date := app.get("date_label") as Label
	if date.text != "2-я неделя %s · %d" % [genitive, year] or arrival == null or arrival.text.is_empty() \
		or arrival.text != chapter.arrival(state):
		failures.append("На второй неделе %s должно появиться подтверждённое донесение" % genitive)
	await _click_secretary_choice(body, scroll, caption)
	var back := "← К делам " + genitive
	_check_selected_winter_evidence(app, state, evidence, back)
	await _click_secretary_choice(body, scroll, back)

func _advance_spring_step(app: Node, key: String, caption: String) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	await process_frame
	if key in PINNED_MONTHS:
		var pinned := app.get("chapter_advance_button") as Button
		if pinned == null or not pinned.is_visible_in_tree() or pinned.disabled or pinned.text != caption \
			or not root.get_visible_rect().encloses(pinned.get_global_rect()) \
			or scroll.get_global_rect().intersects(pinned.get_global_rect()):
			failures.append("Кнопка «%s» должна оставаться видимой рядом с делом при прокрутке" % caption)
			return
		_click(pinned.get_global_rect().get_center())
		await process_frame
		return
	var advance := body.get_node_or_null(key + "Advance") as Button
	if advance == null or not scroll.get_global_rect().encloses(advance.get_global_rect()):
		failures.append("После решения кнопка «%s» должна быть видна без прокрутки" % caption)
	await _click_secretary_choice(body, scroll, caption)

func _check_may_visit(app: Node, state: WorldState) -> bool:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var dispute := MAY_CHAPTER.case_for(state, MAY_CHAPTER.SECOND_CASE)
	if dispute.is_empty() or dispute.get("options", {}).has("witness_line_agreement"):
		failures.append("Запись по спорной полосе должна появиться после разговора с Мироном")
		return false
	await _click_secretary_choice(body, scroll, str(dispute["title"]))
	await _click_secretary_choice(body, scroll, "Поговорить с Мироном на рынке")
	var location := app.get("location_scene") as Control
	var dialogue := location.get("dialogue_scroll") as ScrollContainer
	var panel := location.get("dialogue_panel") as Control
	var options := location.get("dialogue_options") as Control
	if not location.visible or location.get("location_id") != "market" or location.get("active_person") != "miron" \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or dialogue.get_h_scroll_bar().visible:
		failures.append("Совет Мирона должен открываться на рынке и помещаться в окно")
		return false
	await _click_secretary_choice(options, dialogue, "Сверить старую границу с Мироном")
	var answer := location.get("dialogue_answer") as Label
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if MAY_CHAPTER.miron_note(state).is_empty() or answer.text != MAY_CHAPTER.miron_note(state) \
		or saved == null or MAY_CHAPTER.miron_note(saved) != answer.text:
		failures.append("Записка о меже должна появиться в разговоре и сохраниться")
		return false
	await _click_secretary_choice(options, dialogue, "Вернуться к делу о полосе")
	return true

func _check_march_visit(app: Node, state: WorldState) -> bool:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var relief := MARCH_CHAPTER.case_for(state, MARCH_CHAPTER.SECOND_CASE)
	if relief.is_empty() or relief.get("options", {}).has("castle_guest_rooms"):
		failures.append("Гостевые комнаты замка должны появиться после разговора с Ладой")
		return false
	await _click_secretary_choice(body, scroll, str(relief["title"]))
	await _click_secretary_choice(body, scroll, "Поговорить с Ладой в замке")
	var location := app.get("location_scene") as Control
	var dialogue := location.get("dialogue_scroll") as ScrollContainer
	var panel := location.get("dialogue_panel") as Control
	var options := location.get("dialogue_options") as Control
	if not location.visible or location.get("location_id") != "castle" or location.get("active_person") != "sister" \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or dialogue.get_h_scroll_bar().visible:
		failures.append("Разговор с Ладой должен открываться в замке и помещаться в окно")
		return false
	await _click_secretary_choice(options, dialogue, "Узнать, где можно разместить семьи")
	var answer := location.get("dialogue_answer") as Label
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if MARCH_CHAPTER.lada_note(state).is_empty() or answer.text != MARCH_CHAPTER.lada_note(state) \
		or saved == null or MARCH_CHAPTER.lada_note(saved) != answer.text:
		failures.append("Лада должна объяснить, что даёт новый вариант, а её ответ должен сохраниться")
		return false
	await _click_secretary_choice(options, dialogue, "Вернуться к делу о речной улице")
	return true

func _check_february_visit(app: Node, state: WorldState) -> bool:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var weights := FEBRUARY_CHAPTER.case_for(state, FEBRUARY_CHAPTER.SECOND_CASE)
	if weights.is_empty() or weights.get("options", {}).has("known_empty_sack"):
		failures.append("Сведения Марты должны появиться только после разговора в амбаре")
		return false
	await _click_secretary_choice(body, scroll, str(weights["title"]))
	await _click_secretary_choice(body, scroll, "К Марте в амбары")
	var location := app.get("location_scene") as Control
	var dialogue := location.get("dialogue_scroll") as ScrollContainer
	var panel := location.get("dialogue_panel") as Control
	var options := location.get("dialogue_options") as Control
	if not location.visible or location.get("location_id") != "granary" or location.get("active_person") != "granary_keeper" \
		or not root.get_visible_rect().encloses(panel.get_global_rect()) or dialogue.get_h_scroll_bar().visible:
		failures.append("Встреча с Мартой должна открыться в амбарах и поместиться в окне")
		return false
	await _click_secretary_choice(options, dialogue, "Сверить вес мешка с Мартой")
	var answer := location.get("dialogue_answer") as Label
	var saved := CampaignSaveService.load_campaign(autosave_path)
	if FEBRUARY_CHAPTER.marta_note(state).is_empty() or answer.text != FEBRUARY_CHAPTER.marta_note(state) \
		or saved == null or FEBRUARY_CHAPTER.marta_note(saved) != answer.text:
		failures.append("Новый способ взвешивания нужно объяснить в разговоре и сохранить")
		return false
	await _click_secretary_choice(options, dialogue, "Вернуться к делу о шерсти")
	return true

func _sign_month_case(app: Node, state: WorldState, chapter: GDScript, month: String, case_id: String, choice: String, already_open: bool = false) -> bool:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var terms: Dictionary = chapter.case_for(state, case_id)
	var option: Dictionary = terms.get("options", {}).get(choice, {})
	if not option.get("enabled", false):
		failures.append("Дело %s должно иметь доступный вариант %s" % [case_id, choice])
		return false
	if not already_open:
		await _click_secretary_choice(body, scroll, str(terms["title"]))
	_check_december_panel_fit(app, str(terms["title"]))
	await _click_secretary_choice(body, scroll, str(option["title"]))
	var record: Dictionary = chapter.case_for(state, case_id).get("record", {})
	var result := body.get_node_or_null(month + "CaseResult") as Label
	var advance := (app.get("chapter_advance_button") if month in PINNED_MONTHS else body.get_node_or_null(month + "Advance")) as Button
	if record.get("choice") != choice or result == null or result.text != record.get("outcome") \
		or advance == null or not advance.is_visible_in_tree():
		failures.append("Из принятого решения по делу %s должна открываться следующая неделя" % case_id)
		return false
	for other: Dictionary in terms["options"].values():
		if _find_button(body, str(other["title"])) != null:
			failures.append("После решения по делу %s прежние варианты должны исчезнуть" % case_id)
			return false
	return true

func _check_january_signed_case(body: Control, state: WorldState, case_id: String, choice: String, terms: Dictionary) -> void:
	var record: Dictionary = JANUARY_CHAPTER.case_for(state, case_id).get("record", {})
	var result := body.get_node_or_null("JanuaryCaseResult") as Label
	if record.get("choice") != choice or result == null or result.text != record.get("outcome"):
		failures.append("Дело %s должно показать сохранённое распоряжение" % case_id)
	for option: Dictionary in terms.get("options", {}).values():
		if _find_button(body, str(option["title"])) != null:
			failures.append("После решения по делу %s прежние варианты должны исчезнуть" % case_id)
			break

func _check_december_panel_fit(app: Node, caption: String) -> void:
	var panel := app.get("secretary_panel") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var body := app.get("secretary_case_body") as Control
	var title := app.get("secretary_title") as Label
	var close := app.get("secretary_close_button") as Button
	var content := scroll.get_global_rect()
	if not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible \
		or title.get_global_rect().intersects(close.get_global_rect()) or content.intersects(close.get_global_rect()):
		failures.append("Карточка «%s» должна помещаться в окно без горизонтальной прокрутки" % caption)
	var bottom := -INF
	for control: Control in body.get_children():
		if not control.visible:
			continue
		var bounds := control.get_global_rect()
		if bounds.position.y < bottom - 0.5 or bounds.position.x < content.position.x - 0.5 or bounds.end.x > content.end.x + 0.5:
			failures.append("Элементы карточки «%s» перекрываются или выходят за её ширину" % caption)
			return
		bottom = bounds.end.y

func _check_december_case_result(body: Control, chapter: WorldState, case_id: String, choice: String, source: Dictionary) -> void:
	var record: Dictionary = DECEMBER_CHAPTER.case_for(chapter, case_id).get("record", {})
	var result := body.get_node_or_null("DecemberCaseResult") as Label
	if record.get("choice") != choice or result == null or result.text != record.get("outcome"):
		failures.append("Декабрьское дело %s должно показать сохранённое распоряжение" % case_id)
	for option: Dictionary in source.get("options", {}).values():
		if _find_button(body, str(option["title"])) != null:
			failures.append("После решения по декабрьскому делу прежние варианты должны исчезнуть")
			break

func _check_november_lodging_repair(app: Node, chapter: WorldState) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	var lodging := NOVEMBER_CHAPTER.case_for(chapter, "lodging_register")
	if lodging.is_empty() or _find_button(body, str(lodging.get("title", ""))) == null:
		failures.append("На четвёртой неделе пропущенное дело о ночлеге должно вернуться с новыми поручителями")
		return
	var gold := chapter.state_treasury
	var supplies := chapter.resources.duplicate(true)
	await _click_secretary_choice(body, scroll, str(lodging["title"]))
	var option := str(lodging.get("options", {}).get("guarantor_rooms", {}).get("title", "Поселить семьи у городских поручителей"))
	await _click_secretary_choice(body, scroll, option)
	_check_november_receipt(body, chapter, "lodging_register", "guarantor_rooms", lodging)
	var record: Dictionary = chapter.facts.get("november_lodging_register", {})
	if record.get("lodging") != "guarantor_rooms" or chapter.state_treasury != gold or chapter.resources != supplies:
		failures.append("Решение о ночлеге у поручителей должно сохранить фактическое жильё без расходов")
	await _click_secretary_choice(body, scroll, "← К делам ноября")

func _check_october_granary(app: Node, body: Control, scroll: ScrollContainer, chapter: WorldState) -> void:
	await _click_secretary_choice(body, scroll, "К Марте в амбары")
	var location := app.get("location_scene") as Control
	var options := location.get("dialogue_options") as Control
	var dialogue_scroll := location.get("dialogue_scroll") as ScrollContainer
	var gold := chapter.state_treasury
	var grain := int(chapter.resources["grain"])
	var fatigue := chapter.ruler_fatigue
	if not location.visible or location.get("location_id") != "granary" or location.get("active_person") != "granary_keeper" \
		or not OCTOBER_CHAPTER.granary_note(chapter).is_empty():
		failures.append("Осмотр должен открыть Марту в амбаре до получения накладной")
	await _click_secretary_choice(options, dialogue_scroll, "Сверить накладную с Мартой")
	var answer := location.get("dialogue_answer") as Label
	if not answer.is_visible_in_tree() or answer.text != OCTOBER_CHAPTER.granary_note(chapter) or chapter.state_treasury != gold \
		or int(chapter.resources["grain"]) != grain or chapter.ruler_fatigue != fatigue \
		or _find_button(options, "Сверить накладную с Мартой") != null:
		failures.append("Сверка должна один раз показать улику без расходов и усталости")
	await _click_secretary_choice(options, dialogue_scroll, "Вернуться к делу о переправе")
	if location.visible or not (app.get("secretary_panel") as Control).visible:
		failures.append("Из амбара должен открываться тот же вопрос о переправе")

func _check_october_receipt(body: Control, chapter: WorldState, case_id: String, choice: String, options: Dictionary) -> void:
	var record: Dictionary = OCTOBER_CHAPTER.case_for(chapter, case_id).get("record", {})
	var result := body.get_node_or_null("OctoberCaseResult") as Label
	if record.get("choice") != choice or result == null or result.text != record.get("outcome"):
		failures.append("Октябрьское дело %s должно показать сохранённый результат решения" % case_id)
	for option: Dictionary in options.get("options", {}).values():
		if _find_button(body, str(option["title"])) != null:
			failures.append("После решения октября прежние варианты должны исчезнуть")
			break

func _restore_after_october_check(app: Node, original: WorldState) -> void:
	app.call("_close_secretary")
	app.call("_close_period_report")
	app.call("_close_location_scene")
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _collect_button_captions(node: Node, output: Array[String]) -> void:
	if node is Button:
		output.append((node as Button).text)
	for child in node.get_children():
		_collect_button_captions(child, output)

func _show_agenda_event(app: Node, event_id: String, option_caption: String) -> void:
	var body := app.get("secretary_case_body") as Control
	var scroll := app.get("secretary_scroll") as ScrollContainer
	if _find_button(body, option_caption) != null:
		return
	var state := app.get("state") as WorldState
	if str(app.get("agenda_section")) != "other":
		await _click_secretary_choice(body, scroll, "▸  Другие дела")
	var event := state.story_timeline.contextual_definition(state, event_id)
	await _click_secretary_choice(body, scroll, str(event["title"]))

func _finish_from_review(app: Node) -> void:
	if str(app.get("secretary_page")) == "finish_review":
		await _click_secretary_choice(app.get("secretary_case_body"), app.get("secretary_scroll"), "Завершить главу без этих решений")

func _click_secretary_choice(body: Control, scroll: ScrollContainer, caption: String) -> void:
	await process_frame
	await process_frame
	var button := _find_button(body, caption)
	if button == null:
		failures.append("В канцелярии должна быть доступна кнопка «%s»" % caption)
		return
	scroll.ensure_control_visible(button)
	await process_frame
	_click(button.get_global_rect().get_center())
	await process_frame

func _check_compact_dialogue(location: Control, state: WorldState) -> void:
	var normal_scale := root.content_scale_size
	root.content_scale_size = Vector2i.ZERO
	root.size = Vector2i(720, 440)
	location.visible = true
	var replies: Dictionary = {}
	for index in range(6):
		replies[str(index)] = {"title": ("Предложить обсудить следующий шаг без посторонних. ").repeat(7)}
	location.call("show_dialogue", "spouse", state.characters["spouse"], state.conversations.profile("spouse"), {"questions": replies})
	await process_frame
	await process_frame
	var panel := location.get("dialogue_panel") as Control
	var scroll := location.get("dialogue_scroll") as ScrollContainer
	var choices := location.get("dialogue_options") as Control
	var questions := choices.get_node("DialogueQuestions") as Control
	if not root.get_visible_rect().encloses(panel.get_global_rect()) or scroll.get_h_scroll_bar().visible:
		failures.append("На 720×440 длинные реплики должны помещаться без горизонтальной прокрутки")
	if questions.visible:
		failures.append("Дополнительные вопросы должны быть свёрнуты при открытии разговора")
	await _click_secretary_choice(choices, scroll, "Уточнить детали")
	if not scroll.get_v_scroll_bar().visible:
		failures.append("Шесть длинных реплик должны прокручиваться вертикально")
	var last_reply := questions.get_child(questions.get_child_count() - 1) as Control
	last_reply.grab_focus()
	await process_frame
	if scroll.scroll_vertical <= 0:
		failures.append("Фокус на последней реплике должен прокрутить её в поле зрения")
	_press_key(KEY_TAB)
	if root.gui_get_focus_owner() != location.get("dialogue_close"):
		failures.append("После последней реплики Tab должен вернуть фокус к закрытию диалога")
	var dialogue_map := location.get("dialogue_map") as Button
	_press_key(KEY_TAB)
	if dialogue_map == null or not panel.get_global_rect().encloses(dialogue_map.get_global_rect()) or root.gui_get_focus_owner() != dialogue_map:
		failures.append("На 720×440 прямой выход на карту должен помещаться в диалоге и получать фокус с клавиатуры")
	location.call("close_dialogue")
	location.visible = false
	root.content_scale_size = normal_scale
	root.size = Vector2i(1024, 700)
	await process_frame

func _check_common_desktop_sizes(app: Node) -> void:
	for window_size in [Vector2i(1024, 700), Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = window_size
		await process_frame
		await process_frame
		_check_header(app, "при размере %dx%d" % [window_size.x, window_size.y])
	var shade := app.get("modal_shade") as ColorRect
	if shade == null or not shade.visible or shade.color.a < 0.7:
		failures.append("Окно секретаря должно отделяться от карты плотным затемнением")

func _check_building_panel(app: Node) -> void:
	var panel := app.get("building_panel") as PanelContainer
	var picture := app.get("building_picture") as TextureRect
	var context := app.get("building_context") as Label
	if panel == null or not panel.visible or not root.get_visible_rect().encloses(panel.get_global_rect()):
		failures.append("Карточка городского объекта должна полностью помещаться на экране: %s / %s" % [panel.get_global_rect(), root.get_visible_rect()])
	if picture == null or picture.texture == null:
		failures.append("Карточка здания должна показывать художественное приближение объекта")
	if context == null or context.text != "ЗАПАСЫ И СНАБЖЕНИЕ":
		failures.append("Карточка амбара должна объяснять назначение места")
	var actions := app.get("building_actions") as Control
	var captain := _find_button(actions, "Поручить: Капитан гарнизона")
	var lada := _find_button(actions, "Поручить: Лада")
	if captain == null or not captain.text.contains("1 период") or not captain.text.contains("мост") \
		or lada == null or not lada.text.contains("2 периода") or not lada.text.contains("старост"):
		failures.append("Перед выбором помощника в амбаре должны быть видны предмет проверки и срок")

func _check_location_scene(app: Node, expected_people: int) -> void:
	var scene := app.get("location_scene") as Control
	if scene == null or not scene.visible or not root.get_visible_rect().encloses(scene.get_global_rect()):
		failures.append("Локация должна открываться отдельной полноэкранной игровой сценой")
		return
	var background := scene.get("background") as TextureRect
	if background == null or background.texture == null:
		failures.append("У отдельной локации должен быть собственный фон")
	else:
		var definition := LocationCatalog.definition(str(scene.get("location_id")))
		if definition.has("texture") and background.texture.resource_path != definition["texture"]:
			failures.append("Локация должна загружать свой фон из каталога")
		if background.stretch_mode != TextureRect.STRETCH_KEEP_ASPECT_COVERED:
			failures.append("Геометрия иллюстрации локации должна сохраняться при изменении окна")
	var actors: Dictionary = scene.get("person_actors")
	if actors.size() != expected_people:
		failures.append("В локации ожидалось %d отдельных персонажей, найдено %d" % [expected_people, actors.size()])
	var actor_rects: Array[Rect2] = []
	for person_id: String in actors:
		var actor := actors[person_id] as Control
		if not root.get_visible_rect().encloses(actor.get_global_rect()):
			failures.append("Персонаж %s вышел за границы экрана" % person_id)
		for other_rect: Rect2 in actor_rects:
			if actor.get_global_rect().intersects(other_rect):
				failures.append("Персонажи в локации перекрывают друг друга")
		actor_rects.append(actor.get_global_rect())

func _check_temple_cast_layout(app: Node) -> void:
	var temple := LocationCatalog.definition("temple")
	var state := app.get("state") as WorldState
	var people: Array[String] = ["chaplain", "savva", "samuil", "ruta"]
	var profiles := {}
	for person_id: String in people:
		profiles[person_id] = state.conversations.profile(person_id, state)
	app.call("_open_location_scene", "temple")
	var scene := app.get("location_scene") as LocationScene
	scene.configure("temple", temple["title"], load(temple["texture"]), temple["hotspots"], people, state.characters, profiles)
	await _check_location_sizes(app, people.size())
	app.call("_close_location_scene")

func _check_location_sizes(app: Node, expected_people: int) -> void:
	for window_size in [Vector2i(1024, 700), Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1920, 1080), Vector2i(2560, 1440)]:
		root.size = window_size
		await process_frame
		await process_frame
		_check_location_scene(app, expected_people)
	root.size = Vector2i(1024, 700)
	await process_frame

func _check_character_dialogue(app: Node) -> void:
	var scene := app.get("location_scene") as Control
	var layer := scene.get("dialogue_layer") as Control
	var panel := scene.get("dialogue_panel") as PanelContainer
	if layer == null or not layer.visible:
		failures.append("Нажатие на персонажа должно открывать разговор")
	if panel == null or not root.get_visible_rect().encloses(panel.get_global_rect()):
		failures.append("Диалог должен полностью помещаться на экране")
	var actors: Dictionary = scene.get("person_actors")
	var spouse := actors.get("spouse") as Control
	if spouse == null or spouse.get("display_name") == "":
		failures.append("Персонаж в локации должен иметь видимое имя и отдельное состояние")

func _check_first_family_conversation(app: Node, location: Control) -> void:
	var original := app.get("state") as WorldState
	var snapshot := original.to_data()
	var actors := location.get("person_actors") as Dictionary
	var spouse := actors["spouse"] as Control
	var introduction := location.get("dialogue_introduction") as Label
	var prompt := location.get("dialogue_prompt") as Label
	var choices := location.get("dialogue_options") as Control
	var scroll := location.get("dialogue_scroll") as ScrollContainer
	var response := location.get("dialogue_response") as Label
	var captions := {
		"share": "Пойти к детям вместе с Аделой",
		"comfort_children": "Поговорить с детьми самому",
		"duty": "Закончить дела и прийти к детям к ужину"
	}
	var shown_results: Array[String] = []
	for option_id: String in captions:
		var branch := original if option_id == "share" else WorldState.from_data(snapshot)
		app.set("state", branch)
		_click(spouse.get_global_rect().get_center())
		await process_frame
		_check_character_dialogue(app)
		if not introduction.visible or not introduction.text.contains("У тебя есть минутка?") or introduction.get_index() >= prompt.get_index():
			failures.append("Сначала должна звучать личная реплика, затем открываться суть дела")
		var briefing := prompt.text.to_lower()
		if not briefing.contains("милиц") or not briefing.contains("всеволод") or not briefing.contains("дед умер"):
			failures.append("В разговоре Аделы должно быть понятно, что дети переживают смерть деда")
		for caption: String in captions.values():
			var choice := _find_button(choices, caption)
			if choice == null or choice.disabled:
				failures.append("В семейном разговоре должно быть доступно решение «%s»" % caption)
		var question := _find_button(choices, "Спросить, что сейчас тревожит семью")
		if question == null or question.is_visible_in_tree():
			failures.append("Вопрос о семье должен быть под кнопкой уточнения, отдельно от решений")
		await _click_secretary_choice(choices, scroll, str(captions[option_id]))
		var record: Dictionary = branch.conversations.latest_decision("spouse")
		if record.get("option_id") != option_id or not response.visible or response.text != record.get("response") or response.text in shown_results:
			failures.append("У решения «%s» должен быть свой видимый результат" % captions[option_id])
		shown_results.append(response.text)
		for caption: String in captions.values():
			if _find_button(choices, caption) != null:
				failures.append("После ответа должны исчезнуть все варианты того же решения")
		if option_id == "share":
			var fatigue := branch.ruler_fatigue
			await _click_secretary_choice(choices, scroll, "Уточнить детали")
			await _click_secretary_choice(choices, scroll, "Спросить, что сейчас тревожит семью")
			if not location.get("dialogue_answer").visible or not response.visible or response.text != record.get("response") or branch.ruler_fatigue != fatigue:
				failures.append("Дополнительный вопрос должен показывать ответ без расхода сил и сохранять итог решения")
		_click(Vector2(8, 8))
		if location.get("dialogue_layer").visible:
			failures.append("Нажатие по затемнённой области должно закрывать разговор")
		_click(spouse.get_global_rect().get_center())
		await process_frame
		if introduction.visible:
			failures.append("При повторной встрече знакомство не должно повторяться")
		if location.get("dialogue_case_heading").text != "Решение принято" or not response.visible or response.text != record.get("response"):
			failures.append("Повторная встреча должна напомнить предыдущий ответ")
		_click(Vector2(8, 8))
	app.set("state", original)
	app.call("_refresh_ui", "Кампания продолжается")

func _check_secretary_summary(app: Node, expected_cases: int) -> void:
	var title := app.get("secretary_title") as Label
	var introduction := app.get("secretary_introduction") as Label
	var scroll := app.get("secretary_scroll") as ScrollContainer
	if title == null or title.text != "Дела княжеской канцелярии":
		failures.append("После вступления секретарь должен показывать актуальную повестку, а не старый заголовок")
	var expect_text := "Новых дел: %d" % expected_cases if expected_cases > 0 else "новых распоряжений нет"
	if introduction == null or not introduction.text.contains(expect_text):
		failures.append("Канцелярия должна кратко показывать число новых дел: ожидалось %d" % expected_cases)
	if scroll == null or scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		failures.append("Канцелярия не должна требовать горизонтальной прокрутки")

func _check_council_cards(app: Node) -> void:
	var labels: Array[String] = []
	_collect_label_text(app.get("building_actions") as Node, labels)
	for marker in ["Сильная сторона:", "Риск:", "Связи:"]:
		var found := false
		for value in labels:
			if value.begins_with(marker):
				found = true
				break
		if not found:
			failures.append("Карточки советников должны показывать раздел «%s»" % marker)

func _check_people_dossier(app: Node) -> void:
	var labels: Array[String] = []
	_collect_label_text(app.get("building_actions") as Node, labels)
	var joined := "\n".join(labels)
	if not joined.contains("ЛЮДИ ВОКРУГ ВЛАСТИ"):
		failures.append("В замке должен открываться отдельный раздел персонажей")
	if not joined.contains("Наблюдаемое отношение:") or not joined.contains("ЧТО ЭТОТ ЧЕЛОВЕК ПОМНИТ"):
		failures.append("Досье персонажа должно объяснять отношение и память без скрытых чисел")

func _check_story_history(app: Node) -> void:
	var labels: Array[String] = []
	_collect_label_text(app.get("secretary_case_body") as Node, labels)
	var found := false
	for value: String in labels:
		if value.begins_with("ЛЕТОПИСЬ РЕШЕНИЙ"):
			found = true
	if not found:
		failures.append("После решения канцелярия должна показывать компактную летопись")

func _collect_label_text(node: Node, output: Array[String]) -> void:
	if node is Label:
		output.append((node as Label).text)
	for child in node.get_children():
		_collect_label_text(child, output)

func _collect_visible_label_text(node: Node, output: Array[String]) -> void:
	if node is Control and not (node as Control).is_visible_in_tree():
		return
	if node is Label:
		output.append((node as Label).text)
	for child in node.get_children():
		_collect_visible_label_text(child, output)

func _check_policy_cards(app: Node) -> void:
	var labels: Array[String] = []
	_collect_label_text(app.get("building_actions") as Node, labels)
	var has_active_rule := false
	for value in labels:
		if value.begins_with("Действует:"):
			has_active_rule = true
			break
	if not has_active_rule:
		failures.append("Экран правил должен явно отделять действующий указ от альтернатив")

func _check_header(app: Node, stage: String) -> void:
	var visible_rect := root.get_visible_rect()
	var buttons: Array[Button] = []
	for field: String in ["cases_button", "advance_button", "menu_button"]:
		var button := app.get(field) as Button
		if button == null:
			failures.append("Нет кнопки %s %s" % [field, stage])
			continue
		if field == "advance_button" and not button.visible:
			continue
		buttons.append(button)
		var rect := button.get_global_rect()
		if not button.visible or not visible_rect.encloses(rect):
			failures.append("Кнопка «%s» вышла за экран %s: %s" % [button.text, stage, rect])
	for index in range(buttons.size() - 1):
		if buttons[index].get_global_rect().intersects(buttons[index + 1].get_global_rect()):
			failures.append("Кнопки «%s» и «%s» пересекаются %s" % [buttons[index].text, buttons[index + 1].text, stage])
	var tracker := app.get("tracked_task_button") as Button
	if tracker != null and tracker.visible:
		var map := app.get("illustrated_map") as Control
		if not visible_rect.encloses(tracker.get_global_rect()) or tracker.get_global_rect().intersects(map.get_global_rect()):
			failures.append("Задача должна полностью помещаться под картой %s" % stage)

func _check_exit_confirmation(app: Node) -> void:
	app.call("_show_pause_menu")
	await process_frame
	var button := app.get("pause_exit_button") as Button
	_click(button.get_global_rect().get_center())
	await process_frame
	var actions := app.get("pause_slots") as Control
	var confirm := _find_button(actions, "Сохранить и выйти")
	var cancel := _find_button(actions, "В меню")
	if not actions.visible or confirm == null or cancel == null or not cancel.has_focus():
		failures.append("Выход из меню должен открывать подтверждение с фокусом на безопасной отмене")
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	if actions.visible or not button.is_visible_in_tree():
		failures.append("Escape должен вернуть к обычному меню из подтверждения выхода")
	app.call("_hide_pause_menu")

func _check_new_campaign_confirmation(app: Node) -> void:
	app.call("_show_pause_menu")
	await process_frame
	var new_button := app.get("pause_new_button") as Button
	if new_button == null or not new_button.is_visible_in_tree():
		failures.append("Новая кампания должна быть доступна из меню")
		return
	var old := app.get("state") as WorldState
	_click(new_button.get_global_rect().get_center())
	await process_frame
	var actions := app.get("pause_slots") as Control
	var cancel := _find_button(actions, "В меню")
	if not actions.visible or cancel == null or not cancel.has_focus() or app.get("state") != old:
		failures.append("Перед началом новой кампании нужен экран подтверждения с безопасной отменой")
		return
	_press_key(KEY_ESCAPE)
	_press_key(KEY_ESCAPE, false)
	await process_frame
	if actions.visible or app.get("state") != old:
		failures.append("Escape должен отменить новую кампанию и сохранить текущую")
	_click(new_button.get_global_rect().get_center())
	await process_frame
	var confirm := _find_button(actions, "Начать новую кампанию")
	if confirm == null or not confirm.is_visible_in_tree() or app.get("state") != old:
		failures.append("Вернувшись к новой кампании, игрок должен видеть отдельное явное подтверждение")
		return
	_click(confirm.get_global_rect().get_center())
	await process_frame
	if app.get("state") == old or not (app.get("intro_overlay") as Control).visible:
		failures.append("Подтверждение новой кампании должно закрывать меню и открывать вступление")

func _check_pause_menu(app: Node) -> void:
	var overlay := app.get("pause_overlay") as Control
	var panel := app.get("pause_panel") as PanelContainer
	if overlay == null or not overlay.visible:
		failures.append("Игровое меню должно открываться поверх игры")
	if panel == null or not root.get_visible_rect().encloses(panel.get_global_rect()):
		failures.append("Игровое меню должно полностью помещаться на минимальном экране")
	for caption in ["Продолжить", "Сохранить кампанию", "Загрузить сохранение", "Новая кампания", "На весь экран", "Звук:", "Сохранить и выйти"]:
		if _find_button(overlay, caption) == null:
			failures.append("В игровом меню нет действия «%s»" % caption)
	var sound_before := bool(app.get("sound_enabled"))
	app.call("_toggle_sound")
	var sound_button := app.get("sound_button") as Button
	if bool(app.get("sound_enabled")) == sound_before or sound_button == null or not sound_button.text.begins_with("Звук:"):
		failures.append("Переключатель звука должен менять состояние и сразу обновлять подпись")
	app.call("_toggle_sound")
	var streams: Dictionary = app.get("sound_streams")
	for sound_id in ["click", "decision", "period", "alert", "battle", "battle_bow", "battle_move"]:
		var stream := streams.get(sound_id) as AudioStreamWAV
		if stream == null or stream.data.is_empty():
			failures.append("Звуковой сигнал «%s» должен содержать реальные аудиоданные" % sound_id)

func _find_button(node: Node, caption: String) -> Button:
	if node is Button and (node as Button).text.begins_with(caption):
		return node as Button
	for child in node.get_children():
		var result := _find_button(child, caption)
		if result != null:
			return result
	return null

func _click(point: Vector2) -> void:
	for pressed in [true, false]:
		_mouse_button(point, MOUSE_BUTTON_LEFT, pressed)

func _mouse_button(point: Vector2, button_index: MouseButton, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = point
	event.button_index = button_index
	event.pressed = pressed
	root.push_input(event, true)

func _drag_map(from: Vector2, to: Vector2) -> void:
	_mouse_button(from, MOUSE_BUTTON_MIDDLE, true)
	var event := InputEventMouseMotion.new()
	event.position = to
	event.relative = to - from
	event.button_mask = MOUSE_BUTTON_MASK_MIDDLE
	root.push_input(event, true)
	_mouse_button(to, MOUSE_BUTTON_MIDDLE, false)

func _press_key(key: Key, pressed: bool = true) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.pressed = pressed
	root.push_input(event, true)
