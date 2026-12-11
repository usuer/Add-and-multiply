extends SceneTree

const LOCATION_CATALOG := preload("res://world/location_catalog.gd")
const CITY_MAP := preload("res://world/illustrated_capital_map.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const SEAL_CASE_FILE := preload("res://simulation/seal_case_file.gd")
const FAMILY_CORRESPONDENCE := preload("res://simulation/family_correspondence.gd")
const COUNCIL_VERDICT := preload("res://simulation/council_verdict.gd")
const NIGHT_ORDERS := preload("res://simulation/night_orders.gd")
const CHAPTER_REVIEW := preload("res://simulation/chapter_review.gd")
const CHAPTER_OBLIGATIONS := preload("res://simulation/chapter_obligations.gd")
const LOWLAND_RELIEF := preload("res://simulation/lowland_relief.gd")
const WINTER_CONVOY := preload("res://simulation/winter_convoy.gd")
const WITNESS_HOUSEHOLD := preload("res://simulation/witness_household.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const AUTUMN_COUNCIL := preload("res://simulation/autumn_council.gd")
const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
const OCTOBER := preload("res://simulation/october_chapter.gd")
const OCTOBER_CONVOY := preload("res://simulation/october_convoy.gd")
const OCTOBER_MILL := preload("res://simulation/october_mill.gd")
const OCTOBER_MARKET_DEBT := preload("res://simulation/october_market_debt.gd")
const NOVEMBER := preload("res://simulation/november_chapter.gd")
const DECEMBER := preload("res://simulation/december_chapter.gd")
const JANUARY := preload("res://simulation/january_chapter.gd")
const JANUARY_SUPPLY := preload("res://simulation/january_supply.gd")
const JANUARY_TOLL := preload("res://simulation/january_toll.gd")
const JANUARY_SHELTER := preload("res://simulation/january_shelter.gd")
const JANUARY_BAKERY := preload("res://simulation/january_bakery.gd")
const JANUARY_PAYDAY := preload("res://simulation/january_payday.gd")
const JANUARY_LATE_SHELTER := preload("res://simulation/january_housing_close.gd")
const JANUARY_MARKET := preload("res://simulation/january_market_close.gd")
const FEBRUARY := preload("res://simulation/february_chapter.gd")
const FEBRUARY_TRIAL := preload("res://simulation/february_trial.gd")
const FEBRUARY_WEIGHTS := preload("res://simulation/february_weights.gd")
const FEBRUARY_MARKET := preload("res://simulation/february_market.gd")
const FEBRUARY_CHARTER := preload("res://simulation/february_charter.gd")
const MARCH := preload("res://simulation/march_chapter.gd")
const MARCH_ICE := preload("res://simulation/march_ice.gd")
const MARCH_RELIEF := preload("res://simulation/march_relief.gd")
const MARCH_FERRY := preload("res://simulation/march_ferry.gd")
const MARCH_BRIDGE := preload("res://simulation/march_bridge.gd")
const APRIL := preload("res://simulation/april_chapter.gd")
const APRIL_FREIGHT := preload("res://simulation/april_freight.gd")
const APRIL_SURVEY := preload("res://simulation/april_survey.gd")
const APRIL_HOMES := preload("res://simulation/april_river_homes.gd")
const APRIL_SOWING := preload("res://simulation/april_sowing_pact.gd")
const MAY := preload("res://simulation/may_chapter.gd")
const MAY_FIELDS := preload("res://simulation/may_fields.gd")
const MAY_RIGHTS := preload("res://simulation/may_land_rights.gd")
const MAY_WORK := preload("res://simulation/may_common_work.gd")
const MAY_SETTLEMENT := preload("res://simulation/may_settlement.gd")
const JUNE := preload("res://simulation/june_chapter.gd")
const JUNE_CROSSING := preload("res://simulation/june_crossing.gd")
const JUNE_BOUNDARY := preload("res://simulation/june_boundary.gd")
const JUNE_HOUSING := preload("res://simulation/june_housing.gd")
const JUNE_SETTLEMENT := preload("res://simulation/june_settlement.gd")
const JULY := preload("res://simulation/july_chapter.gd")
const JULY_TRIAL := preload("res://simulation/july_trial.gd")
const JULY_COMPACT := preload("res://simulation/july_compact.gd")
const AUGUST := preload("res://simulation/august_chapter.gd")
const AUGUST_CONVOY := preload("res://simulation/august_convoy.gd")
const SEPTEMBER_1249 := preload("res://simulation/september1249_chapter.gd")
const OCTOBER_1249 := preload("res://simulation/october1249_chapter.gd")
const OCTOBER_1249_RESERVE := preload("res://simulation/october1249_reserve.gd")
const NOVEMBER_1249 := preload("res://simulation/november1249_chapter.gd")
const NOVEMBER_1249_SUPPLY := preload("res://simulation/november1249_supply.gd")
const DECEMBER_1249 := preload("res://simulation/december1249_chapter.gd")
const JANUARY_1250 := preload("res://simulation/january1250_chapter.gd")

var failures: Array[String] = []

func _initialize() -> void:
	_test_calendar_has_eighteen_cycles()
	_test_failed_spending_is_atomic()
	_test_grain_investigation_uses_delegate_method()
	_test_opening_decision_is_composite_and_atomic()
	_test_opening_decision_creates_social_memory()
	_test_followup_conversation_remembers_response()
	_test_opening_context_branches_into_second_seal_story()
	_test_lowland_wagons_reserve_supplies_and_close_once()
	_test_lowland_river_credit_matures_after_delivery()
	_test_story_events_unlock_and_resolve_once()
	_test_act_two_characters_remember_causal_choices()
	_test_aglaia_talk_follows_the_forged_order()
	_test_middle_act_connects_clues_family_and_fathers_legacy()
	_test_chapter_tracks_what_the_prince_can_know()
	_test_fathers_agreement_has_a_public_or_private_cost()
	_test_every_story_choice_has_working_outcome()
	_test_story_history_preserves_choices_and_results()
	_test_neglected_events_and_border_branch()
	_test_campaign_generates_a_stateful_outcome()
	_test_council_appointments_affect_government()
	_test_council_candidates_have_visible_tradeoffs()
	_test_physician_changes_epidemic_outcome()
	_test_riverside_recovery_follows_the_actual_outbreak()
	_test_pump_charter_has_distinct_monthly_results()
	_test_governance_policies_change_monthly_results()
	_test_governance_rules_explain_each_choice()
	_test_justice_cases_use_evidence_and_capacity()
	_test_diplomacy_prices_intelligence_and_pressure()
	_test_neighbors_have_distinct_political_interests()
	_test_development_projects_use_workers_and_complete()
	_test_army_uses_unit_specific_simultaneous_orders()
	_test_campaign_guide_tracks_real_actions()
	_test_technology_progress_and_practical_bonuses()
	_test_population_migration_and_rebellion_pressure()
	_test_ruler_overwork_causes_temporary_incapacity()
	_test_atomic_autosave_fallback()
	_test_latest_save_preserves_the_manual_slot()
	_test_battle_view_builds_animated_formations()
	_test_location_conversations_are_stateful()
	_test_campaign_conversation_payoffs()
	_test_finale_resolves_before_epilogue()
	_test_delayed_border_reply_keeps_decision_window()
	_test_northern_terms_change_the_crossing_without_rewriting_the_battle()
	_test_north_gate_relief_changes_supply_or_shelter()
	_test_north_shelter_follows_the_gate_check()
	_test_late_night_preserves_gate_relief_and_shelter()
	_test_personal_choices_follow_location_and_health()
	_test_location_content_references()
	_test_city_dilemmas_offer_distinct_free_choices()
	_test_period_report_tracks_actual_changes()
	_test_questions_do_not_replace_decisions()
	_test_forge_request_changes_the_grain_route()
	_test_opening_evidence_creates_a_distinct_branch()
	_test_first_winter_audit_uses_the_recovered_receipt()
	_test_winter_convoy_methods_preserve_distinct_evidence()
	_test_winter_convoy_chancery_invitation_uses_the_temple_meeting()
	_test_winter_convoy_respects_the_canonical_deadline()
	_test_witness_household_requires_a_real_account()
	_test_witness_household_keeps_its_three_promises_distinct()
	_test_witness_household_hearing_respects_sealed_accounts()
	_test_recovered_grain_reaches_its_chosen_destination_once()
	_test_millers_claim_follows_confirmed_direct_restitution()
	_test_autumn_milling_repayment_respects_balances_and_the_summer_record()
	_test_grain_debt_hearing_has_distinct_settlements_and_deadlines()
	_test_late_registered_grain_has_playable_autumn_ruling()
	_test_autumn_relief_after_direct_delivery_or_reserve()
	_test_rural_repair_can_be_funded_with_grain_or_a_signed_commitment()
	_test_autumn_grain_fulfills_the_commitment_once()
	_test_autumn_reserve_protects_grain_for_the_signed_commitment()
	_test_authority_changes_cast_and_records_fallout()
	_test_opening_promises_have_followthrough()
	_test_exchange_resolves_before_the_crisis()
	_test_vardan_compensation_reaches_hearing_and_epilogue()
	_test_fighting_and_recall_have_distinct_endings()
	_test_diplomacy_and_workshop_issue_actual_reports()
	_test_case_file_only_contains_discovered_evidence()
	_test_renaming_preserves_save_roles_and_existing_text()
	_test_family_correspondence_tracks_promises_and_safeguards()
	_test_family_guard_review_waits_for_the_night()
	_test_family_conversations_close_with_different_outcomes()
	_test_council_hearing_requires_evidence_to_keep_vardan_in_custody()
	_test_council_hearing_separates_charges_and_records_inaction()
	_test_night_order_review_distinguishes_the_evidence()
	_test_political_directions_record_actual_reactions()
	_test_miron_hearing_promise_can_be_kept_or_repaired()
	_test_late_audiences_reach_the_epilogue()
	_test_epilogue_preserves_pending_obligations()
	_test_autumn_council_waits_for_a_generated_chapter_and_legacy_load()
	_test_autumn_public_law_keeps_the_princes_expense_on_the_record()
	_test_autumn_amnesty_counts_returned_grain_only_once()
	_test_autumn_closed_court_confirms_the_visit_without_inventing_a_verdict()
	_test_autumn_relief_and_gate_choices_remain_independent_resource_actions()
	_test_autumn_miller_invoice_follows_only_actual_credit_delivery()
	_test_autumn_weeks_require_a_recorded_predecessor_and_do_not_backdate_it()
	_test_second_autumn_week_opens_parallel_accounts_with_atomic_costs()
	_test_second_autumn_clerk_review_keeps_the_record_and_proof_separate()
	_test_october_requires_completed_september()
	_test_october_shipment_and_review_resolve_once()
	_test_october_milling_pays_the_actual_balance()
	_test_october_shelter_follows_september_permits()
	_test_october_extension_resumes_legacy_endings()
	_test_next_ford_convoy_uses_the_previous_inspection()
	_test_winter_stores_keep_the_deliveries_separate()
	_test_market_debt_follows_actual_unpaid_accounts()
	_test_november_continues_the_completed_october_save()
	_test_first_frost_uses_real_storage_and_crossing()
	_test_winter_watch_depends_on_actual_frost_aid()
	_test_november_households_requires_the_previous_family()
	_test_late_november_resumes_an_earlier_ending()
	_test_night_path_visits_and_confirmed_receipts()
	_test_winter_road_follows_the_night_path()
	_test_lodging_register_follows_missed_housing()
	_test_december_continues_the_completed_november_save()
	_test_december_round_depends_on_actual_road_and_visit()
	_test_december_toll_distinguishes_evidence_and_refunds()
	_test_december_guarantors_require_unresolved_housing()
	_test_late_december_resumes_the_old_checkpoint()
	_test_december_key_handover_preserves_the_toll_evidence()
	_test_december_pedestrian_gate_requires_daren_visit()
	_test_december_shelter_records_actual_winter_addresses()
	_test_december_reserve_depends_on_gate_access_and_closes_once()
	_test_january_requires_a_completed_december_save()
	_test_january_supply_confirms_real_delivery_once()
	_test_january_toll_updates_the_current_claim_only()
	_test_january_housing_depends_on_the_old_addresses()
	_test_january_bread_follows_supply_and_survives_reload()
	_test_late_january_continues_the_old_checkpoint()
	_test_january_miron_visit_unlocks_the_market_offer()
	_test_january_wages_confirm_the_actual_bread_repayment()
	_test_january_housing_return_preserves_prior_addresses()
	_test_january_market_closes_the_month_and_settles_receipts()
	_test_february_requires_a_completed_january_save()
	_test_february_trial_confirms_local_loads_and_prior_terms()
	_test_february_weights_and_marta_evidence()
	_test_february_market_honors_the_old_stall_promise()
	_test_february_charter_preserves_prior_settlements()
	_test_march_requires_a_completed_february_save()
	_test_march_ice_confirms_actual_shifts_and_saved_cargo()
	_test_march_shelter_depends_on_actual_rescue_and_lada_visit()
	_test_march_ferry_trades_free_access_for_cargo_capacity()
	_test_march_crossing_carries_actual_results_into_april()
	_test_april_starts_only_after_march_ending()
	_test_april_freight_reports_deliveries_only_after_the_week()
	_test_april_survey_uses_the_march_contract()
	_test_april_homes_and_sowing_are_separate_and_keep_prior_records()
	_test_may_sowing_waits_for_a_completed_april_and_real_work()
	_test_may_boundary_visit_unlocks_an_agreement_without_inventing_title()
	_test_may_work_and_settlement_preserve_the_spring_record()
	_test_june_upgrades_a_completed_may_save()
	_test_june_crossing_visits_and_delivery_survive_reload()
	_test_june_boundary_holds_prior_agreements()
	_test_june_housing_and_finale_follow_actual_state()
	_test_july_opens_after_june_and_routes_cargo_after_the_turn()
	_test_july_contract_preserves_verified_quota_and_diplomacy()
	_test_august_local_and_northern_convoys_have_distinct_finances()
	_test_exports_restore_monthly_receipts_and_refuse_hostile_buyers()
	_test_autumn1249_transitions_keep_the_two_years_separate()
	_test_end_to_end_when_resources_run_out()
	_test_city_work_resumes_on_actual_story_months()
	_test_save_round_trip()
	if failures.is_empty():
		print("PASS Godot foundation: 160 checks")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)

func _test_october_requires_completed_september() -> void:
	var fresh := WorldState.new()
	var before := fresh.to_data()
	_expect(not OCTOBER.can_begin(fresh) and not OCTOBER.begin(fresh)
		and not OCTOBER.advance(fresh) and OCTOBER.entries(fresh).is_empty() and fresh.to_data() == before,
		"Продолжение доступно только после летней главы и сентябрьских дел")
	var state := _autumn_finale_fixture("law", true)
	_expect(not OCTOBER.can_begin(state) and not OCTOBER.begin(state),
		"Открытый княжеский вызов пока блокирует переход к октябрю")
	_expect(not AUTUMN_COUNCIL.choose(state, "north_gate", "late_cargo").is_empty()
		and not AUTUMN_COUNCIL.choose(state, "court", "answer_payment").is_empty()
		and AUTUMN_COUNCIL.pending_count(state) == 0 and AUTUMN_COUNCIL.can_advance_week(state),
		"Фикстура наследует ещё не наступившее сентябрьское слушание")
	_expect(not OCTOBER.can_begin(state) and not OCTOBER.begin(state),
		"Ещё не наступившая встреча в сентябре тоже удерживает переход")
	_expect(AUTUMN_COUNCIL.advance_week(state)
		and not AUTUMN_COUNCIL.choose(state, "payment_hearing", "close_account").is_empty(),
		"Фикстура должна завершить слушание о выплате")
	state = WorldState.from_data(state.to_data())
	var calendar := state.calendar.to_data()
	var summer := state.campaign_outcome.to_data()
	var september: Dictionary = state.facts.get("autumn_council", {}).duplicate(true)
	var treasury := state.state_treasury
	var resources := state.resources.duplicate(true)
	_expect(OCTOBER.can_begin(state) and OCTOBER.begin(state) and OCTOBER.week(state) == 1
		and OCTOBER.date_caption(state).contains("октября")
		and not OCTOBER.case_for(state, "ford_shipment").is_empty()
		and OCTOBER.case_for(state, "ford_review").is_empty(),
		"Первая неделя октября открывает спор о поставке и показывает свой срок")
	_expect(state.calendar.to_data() == calendar and state.campaign_outcome.to_data() == summer
		and state.facts.get("autumn_council", {}) == september and state.state_treasury == treasury
		and state.resources == resources, "Переход продолжает сохранение с прежними ресурсами и историей")
	before = state.to_data()
	_expect(not OCTOBER.can_begin(state) and not OCTOBER.begin(state)
		and not OCTOBER.can_advance(state) and not OCTOBER.advance(state)
		and OCTOBER.choose(state, "ford_review", "double_sign").is_empty() and state.to_data() == before,
		"Второе начало и попытка перейти к решению второй недели не меняют состояние")
	var detention := WorldState.new()
	detention.opening_decision.choose_funeral("modest")
	detention.opening_decision.choose_grain("partial")
	detention.opening_decision.resolve(detention)
	_expect(not COURT_AUTHORITY.choose(detention, "granary_keeper", "detain").is_empty(),
		"Смотрительницу можно действительно отстранить до октябрьских событий")
	while detention.advance_period():
		pass
	_expect(not AUTUMN_COUNCIL.choose(detention, "court", "copy_shift_orders").is_empty() and OCTOBER.begin(detention),
		"Отсутствие Марты не блокирует главу")
	detention.resources["grain"] = 4
	_expect(OCTOBER.visit_granary(detention).is_empty() and OCTOBER.granary_note(detention).is_empty(),
		"Под стражей Марта не может лично передать наблюдения")
	var dispatch := OCTOBER.choose(detention, "ford_shipment", "reserve")
	_expect(not dispatch.is_empty() and not dispatch.contains("Марта отпустила") and int(detention.resources["grain"]) == 0,
		"Выдачу на месте передают действующим служащим амбара")

func _test_october_shipment_and_review_resolve_once() -> void:
	var state := _autumn_finale_fixture("")
	_expect(not AUTUMN_COUNCIL.choose(state, "court", "copy_shift_orders").is_empty() and OCTOBER.begin(state),
		"К октябрю можно перейти, сохранив прежний судебный порядок")
	var september: Dictionary = state.facts.get("autumn_council", {}).duplicate(true)
	var timeline := state.story_timeline.to_data()
	var initial := state.to_data()
	var endings: Array[String] = []
	for route: Array in [["escort", 3, 0], ["reserve", 0, 4], ["hold", 0, 0]]:
		var branch := WorldState.from_data(initial)
		var choice_id := str(route[0])
		var gold_cost := int(route[1])
		var grain_cost := int(route[2])
		branch.state_treasury = maxi(0, gold_cost - 1)
		branch.resources["grain"] = maxi(0, grain_cost - 1)
		if choice_id != "hold":
			var before := branch.to_data()
			_expect(OCTOBER.choose(branch, "ford_shipment", choice_id).is_empty() and branch.to_data() == before,
				"Недостача не должна частично оплачивать октябрьский приказ")
		branch.state_treasury = gold_cost
		branch.resources["grain"] = grain_cost
		var visited := choice_id == "reserve"
		if visited:
			var resources := branch.resources.duplicate(true)
			var fatigue := branch.ruler_fatigue
			_expect(not OCTOBER.visit_granary(branch).is_empty() and branch.state_treasury == gold_cost
				and branch.resources == resources and branch.ruler_fatigue == fatigue
				and not OCTOBER.case_for(branch, "ford_shipment").has("record"),
				"Визит к Марте раскрывает зацепку и оставляет решение о поставке князю")
			branch = WorldState.from_data(branch.to_data())
			var after_visit := branch.to_data()
			_expect(OCTOBER.visit_granary(branch).is_empty() and branch.to_data() == after_visit,
				"Использованная встреча сохранена и не создаёт вторую зацепку после загрузки")
		var outcome := OCTOBER.choose(branch, "ford_shipment", choice_id)
		_expect(not outcome.is_empty() and branch.state_treasury == 0 and int(branch.resources["grain"]) == 0,
			"Каждый путь должен иметь фактически исполненный исход и точный расход, включая бесплатную отсрочку")
		var shipment: Dictionary = branch.facts.get(OCTOBER_CONVOY.SHIPMENT_FACT, {})
		_expect(int(shipment.get("merchant_delivered", -1)) == (4 if choice_id == "escort" else 0)
			and int(shipment.get("reserve_dispatched", -1)) == grain_cost
			and int(shipment.get("bakers_contributed", -1)) == (2 if choice_id == "hold" else 0),
			"Отчёт о поставке различает купеческую муку, княжеский запас и долю пекарей")
		var first_record: Dictionary = OCTOBER.case_for(branch, "ford_shipment").get("record", {})
		var before := branch.to_data()
		_expect(first_record.get("choice") == choice_id and first_record.get("outcome") == outcome
			and int(first_record.get("week", 0)) == 1 and OCTOBER.choose(branch, "ford_shipment", "hold").is_empty()
			and branch.to_data() == before, "После приказа сохраняется один исход и закрываются альтернативы")
		_expect(OCTOBER.can_advance(branch) and OCTOBER.advance(branch) and OCTOBER.week(branch) == 2
			and not OCTOBER.can_advance(branch) and OCTOBER.closing_scene(branch).is_empty()
			and branch.state_treasury == 0 and int(branch.resources["grain"]) == 0,
			"Наступление следующей недели не начисляет деньги и не повторяет перевозку")
		var review: Dictionary = OCTOBER.case_for(branch, "ford_review").get("options", {})
		var evidence_option: Dictionary = review.get("compare_receipts", {})
		_expect(review.has("double_sign") and review.has("guild_bond")
			and (not evidence_option.is_empty() and evidence_option.get("enabled", true)) == visited,
			"Дополнительная проверка расписки появляется только после сыгранной встречи у амбара")
		before = branch.to_data()
		_expect(OCTOBER.choose(branch, "ford_review", "public_hearing").is_empty() and branch.to_data() == before,
			"При нулевой казне платное слушание не изменяет дело")
		for ruling: Array in [
			["public_hearing", 2, "public", true], ["double_sign", 0, "joint", false],
			["guild_bond", 0, "guild", false], ["compare_receipts", 0, "weight_receipt", true]
		]:
			if ruling[0] == "compare_receipts" and not visited:
				_expect(OCTOBER.choose(branch, "ford_review", ruling[0]).is_empty() and branch.to_data() == before,
					"Суд не должен позволять сослаться на неизвестную расписку")
				continue
			var resolved := WorldState.from_data(before)
			resolved.state_treasury = int(ruling[1])
			var review_outcome := OCTOBER.choose(resolved, "ford_review", ruling[0])
			_expect(not review_outcome.is_empty() and resolved.state_treasury == 0 and OCTOBER.can_advance(resolved)
				and OCTOBER.closing_scene(resolved).is_empty() and int(resolved.resources["grain"]) == 0,
				"Недельный спор заканчивается выбранным распоряжением и точной ценой")
			var ruling_record: Dictionary = resolved.facts.get(OCTOBER_CONVOY.REVIEW_FACT, {})
			_expect(ruling_record.get("register") == ruling[2] and ruling_record.get("driver_cleared") == ruling[3]
				and int(ruling_record.get("merchant_delivered", 0)) == 4
				and resolved.facts.get(OCTOBER_CONVOY.SHIPMENT_FACT, {}) == shipment,
				"Итог фиксирует судьбу возчика и новый порядок сверки, сохраняя исход предыдущей недели")
			_expect(OCTOBER.advance(resolved) and OCTOBER.is_complete(resolved) and OCTOBER.week(resolved) == 2,
				"Переход после решения завершает сыгранные две недели")
			var closing := OCTOBER.closing_scene(resolved)
			_expect(not closing.is_empty() and resolved.story_timeline.to_data() == timeline
				and resolved.facts.get("autumn_council", {}) == september, "Развязка сохраняет решения сентября и летнюю хронологию")
			if closing not in endings:
				endings.append(closing)
			if visited and ruling[0] == "compare_receipts":
				var path := "user://test_october_%d.json" % OS.get_process_id()
				_expect(CampaignSaveService.save_campaign(resolved, path) == OK, "Сыгранный октябрь должен записываться на диск")
				var reloaded := CampaignSaveService.load_campaign(path)
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
				_expect(reloaded != null and OCTOBER.is_complete(reloaded) and OCTOBER.closing_scene(reloaded) == closing
					and OCTOBER.case_for(reloaded, "ford_review").get("record", {}).get("choice") == ruling[0],
					"После загрузки сохраняются сыгранная развязка и её причина")
				if reloaded != null:
					var snapshot := reloaded.to_data()
					_expect(not OCTOBER.begin(reloaded) and not OCTOBER.advance(reloaded)
						and OCTOBER.choose(reloaded, "ford_review", "double_sign").is_empty() and reloaded.to_data() == snapshot,
						"Загрузка финала не должна позволять переписать разобранное дело или снова списать ресурсы")
	_expect(endings.size() >= 3, "У разных судебных решений должны быть разные заключительные сцены")

func _test_october_milling_pays_the_actual_balance() -> void:
	var summer := _milling_restitution_fixture()
	_expect(summer.story_timeline.choose(summer, "grain_restitution", "villages"), "Фикстура отправляет зимние мешки напрямую в деревни")
	while summer.advance_period():
		pass
	_expect(not AUTUMN_COUNCIL.choose(summer, "court", "copy_shift_orders").is_empty(),
		"Судебное решение не подменяет отдельный счёт за помол")
	for september_choice: Array in [["pay_now", 0], ["installments", 2], ["extend", 4]]:
		var state := WorldState.from_data(summer.to_data())
		var due := int(september_choice[1])
		state.state_treasury = 4
		_expect(not AUTUMN_COUNCIL.choose(state, "miller_work", september_choice[0]).is_empty()
			and OCTOBER.begin(state), "Остаток к октябрю следует из реального осеннего решения по помолу")
		_expect(OCTOBER.case_for(state, "mill_account").is_empty() == (due == 0),
			"Уже оплаченную зимнюю работу в октябре оплачивать повторно нельзя")
		if due == 0:
			continue
		var september: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {}).duplicate(true)
		var grain_due := 2 if due == 2 else 3
		state.state_treasury = due - 1
		state.resources["grain"] = grain_due - 1
		var before := state.to_data()
		_expect(OCTOBER.choose(state, "mill_account", "pay_now").is_empty()
			and OCTOBER.choose(state, "mill_account", "pay_grain").is_empty() and state.to_data() == before,
			"Ровно остаток долга нужен для выплаты, а неполный мешок не списывается")
		for settlement: Array in [["pay_now", due, 0, 0], ["pay_grain", 0, grain_due, 0], ["acknowledge", 0, 0, due]]:
			var branch := WorldState.from_data(before)
			branch.state_treasury = int(settlement[1])
			branch.resources["grain"] = int(settlement[2])
			_expect(not OCTOBER.choose(branch, "mill_account", settlement[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["grain"]) == 0,
				"Подтверждённый расчёт списывает ровно остаток монет или согласованную замену зерном")
			var receipt: Dictionary = branch.facts.get(OCTOBER_MILL.FACT, {})
			_expect(int(receipt.get("paid", -1)) == int(settlement[1]) and int(receipt.get("grain", -1)) == int(settlement[2])
				and OCTOBER_MILL.outstanding_balance(branch) == int(settlement[3])
				and branch.facts.get(MILLERS_CLAIM.CASE_ID) == september,
				"Октябрьская расписка учитывает оставшийся долг и сохраняет сентябрьский взнос")
			branch = WorldState.from_data(branch.to_data())
			var after := branch.to_data()
			_expect(OCTOBER.case_for(branch, "mill_account").has("record")
				and OCTOBER.choose(branch, "mill_account", "acknowledge").is_empty() and branch.to_data() == after,
				"Закрытая сцена счёта не возвращает варианты оплаты после загрузки")
		var ignored := WorldState.from_data(before)
		_expect(not OCTOBER.choose(ignored, "ford_shipment", "hold").is_empty(),
			"Бесплатное распоряжение по поставке оставляет возможность пропустить встречу с мельником")
		var guilds := ignored.factions["guilds"] as FactionState
		var disposition := guilds.disposition
		var treasury := ignored.state_treasury
		var resources := ignored.resources.duplicate(true)
		_expect(OCTOBER.advance(ignored)
			and OCTOBER_MILL.outstanding_balance(ignored) == due
			and guilds.disposition == maxi(-100, disposition - 3)
			and ignored.state_treasury == treasury and ignored.resources == resources
			and OCTOBER.missed_requests(WorldState.from_data(ignored.to_data())).size() == 1
			and OCTOBER.case_for(ignored, "mill_account").is_empty() and not OCTOBER.case_for(ignored, "ford_review").is_empty(),
			"Пропущенная встреча оставляет долг и вызывает недовольство цехов без расходов")

func _test_october_shelter_follows_september_permits() -> void:
	var state := _autumn_rural_frontier_fixture("cargo", "law", false, 30)
	_expect(not AUTUMN_COUNCIL.choose(state, "court", "return_guard").is_empty()
		and not AUTUMN_COUNCIL.choose(state, "north_gate", "families_admitted").is_empty()
		and AUTUMN_COUNCIL.advance_week(state), "Фикстура доводит выданные в сентябре пропуска до проверки")
	var prior_decision := state.to_data()
	var contexts: Array[String] = []
	for permit: String in ["city_stay", "day_access"]:
		var chapter := WorldState.from_data(prior_decision)
		chapter.state_treasury = 1
		_expect(not AUTUMN_COUNCIL.choose(chapter, "family_permits", permit).is_empty() and OCTOBER.begin(chapter),
			"Октябрьская просьба должна исходить из реально выданных сентябрьских пропусков")
		_expect(OCTOBER.case_for(chapter, "gate_shelter").is_empty()
			and not OCTOBER.choose(chapter, "ford_shipment", "hold").is_empty() and OCTOBER.advance(chapter),
			"Продление ночлега появляется на второй неделе")
		contexts.append(str(OCTOBER.case_for(chapter, "gate_shelter").get("context", "")))
		var september: Dictionary = chapter.facts.get("autumn_council", {}).duplicate(true)
		var initial := chapter.to_data()
		for option: Array in [["rent_loft", 3, 0, 2], ["parish_hosts", 0, 2, 0], ["outer_yard", 0, 0, 0]]:
			var branch := WorldState.from_data(initial)
			branch.state_treasury = int(option[1])
			branch.resources["grain"] = int(option[2])
			branch.resources["wood"] = int(option[3])
			_expect(not OCTOBER.choose(branch, "gate_shelter", option[0]).is_empty() and branch.state_treasury == 0
				and int(branch.resources["grain"]) == 0 and int(branch.resources["wood"]) == 0
				and branch.facts.get("october_gate_shelter", {}).get("choice") == option[0],
				"У каждого способа устроить семьи есть отдельный результат и подтверждённая цена")
			_expect(branch.facts.get("autumn_permit_resolution") == permit and branch.facts.get("autumn_council", {}) == september,
				"Новый ночлег не подменяет прежний вид пропуска")
			branch = WorldState.from_data(branch.to_data())
			var after := branch.to_data()
			_expect(OCTOBER.choose(branch, "gate_shelter", "outer_yard").is_empty() and branch.to_data() == after,
				"Обещанный ночлег не заменяется другим вариантом после загрузки")
		chapter.state_treasury = 3
		chapter.resources["wood"] = 1
		chapter.resources["grain"] = 1
		var before := chapter.to_data()
		_expect(OCTOBER.choose(chapter, "gate_shelter", "rent_loft").is_empty()
			and OCTOBER.choose(chapter, "gate_shelter", "parish_hosts").is_empty() and chapter.to_data() == before,
			"Недостача дров или зерна не списывает оставшиеся средства")
		_expect(not OCTOBER.choose(chapter, "ford_review", "double_sign").is_empty(),
			"Спор о перевозке можно разобрать независимо от ночлега семей")
		var rural := chapter.factions["rural"] as FactionState
		var disposition := rural.disposition
		var treasury := chapter.state_treasury
		var resources := chapter.resources.duplicate(true)
		_expect(OCTOBER.advance(chapter) and OCTOBER.is_complete(chapter)
			and not chapter.facts.has("october_gate_shelter") and chapter.facts.get("autumn_permit_resolution") == permit
			and rural.disposition == maxi(-100, disposition - 2)
			and chapter.state_treasury == treasury and chapter.resources == resources
			and OCTOBER.missed_requests(WorldState.from_data(chapter.to_data())).size() == 1
			and OCTOBER.case_for(chapter, "gate_shelter").is_empty(),
			"Семьи замечают пропущенное распоряжение о ночлеге, и казна не платит за невыданное жильё")
	_expect(not contexts[0].is_empty() and not contexts[1].is_empty() and contexts[0] != contexts[1],
		"В разговоре должно быть понятно, где семьи ночевали и на каких условиях входили в город")

func _october_second_week_fixture(review: String = "double_sign") -> WorldState:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.resolve(state)
	while state.advance_period():
		pass
	_expect(not AUTUMN_COUNCIL.choose(state, "court", "copy_shift_orders").is_empty()
		and OCTOBER.begin(state), "Первые недели октября наследуют сыгранную летнюю главу и сентябрьское решение")
	_play_october_first_half(state, review)
	return state

func _play_october_first_half(state: WorldState, review: String) -> void:
	if review == "compare_receipts":
		_expect(not OCTOBER.visit_granary(state).is_empty(), "Сверка записей опирается на личное наблюдение Марты")
	_expect(not OCTOBER.choose(state, "ford_shipment", "hold").is_empty() and OCTOBER.advance(state)
		and not OCTOBER.choose(state, "ford_review", review).is_empty() and OCTOBER.advance(state),
		"Старое окончание второй недели достижимо через действительные октябрьские решения")

func _test_october_extension_resumes_legacy_endings() -> void:
	var fresh := WorldState.new()
	var before := fresh.to_data()
	_expect(not OCTOBER.can_extend(fresh) and not OCTOBER.extend(fresh) and fresh.to_data() == before,
		"Нельзя пропустить сентябрь и первые две недели октября")
	var legacy := _october_second_week_fixture()
	var closure := OCTOBER.closing_scene(legacy)
	var path := "user://test_october_legacy_%d.json" % OS.get_process_id()
	_expect(CampaignSaveService.save_campaign(legacy, path) == OK,
		"Завершённые первые две недели можно загрузить со старой даты")
	legacy = CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if legacy == null:
		_expect(false, "Старое сохранение октября должно открыться")
		return
	_expect(OCTOBER.week(legacy) == 2 and OCTOBER.is_complete(legacy) and OCTOBER.closing_scene(legacy) == closure
		and OCTOBER.can_extend(legacy) and not OCTOBER.can_visit_market(legacy)
		and OCTOBER.case_for(legacy, "next_ford_convoy").is_empty(),
		"Старое окончание остаётся доступным до явного перехода к третьей неделе")
	var summer := legacy.campaign_outcome.to_data()
	var timeline := legacy.story_timeline.to_data()
	var september: Dictionary = legacy.facts.get("autumn_council", {}).duplicate(true)
	var previous: Dictionary = legacy.facts["october_chapter"]["records"].duplicate(true)
	var calendar := legacy.calendar.to_data()
	var treasury := legacy.state_treasury
	var resources := legacy.resources.duplicate(true)
	_expect(OCTOBER.extend(legacy) and OCTOBER.week(legacy) == 3 and not OCTOBER.is_complete(legacy)
		and OCTOBER.current_case_id(legacy) == "next_ford_convoy" and not OCTOBER.can_advance(legacy)
		and OCTOBER.case_for(legacy, "winter_stores").is_empty(),
		"Продолжение открывает только текущий обоз, а зимнее снабжение ждёт следующей недели")
	_expect(legacy.calendar.to_data() == calendar and legacy.campaign_outcome.to_data() == summer
		and legacy.story_timeline.to_data() == timeline
		and legacy.facts.get("autumn_council", {}) == september
		and legacy.facts["october_chapter"]["records"] == previous
		and legacy.state_treasury == treasury and legacy.resources == resources,
		"Продолжение не начисляет запас и ничего не меняет в принятых ранее решениях")
	before = legacy.to_data()
	_expect(not OCTOBER.can_extend(legacy) and not OCTOBER.extend(legacy) and not OCTOBER.advance(legacy)
		and OCTOBER.choose(legacy, "ford_review", "guild_bond").is_empty()
		and OCTOBER.choose(legacy, "winter_stores", "").is_empty() and legacy.to_data() == before,
		"Закрытый разбор нельзя переиграть, а третью неделю нельзя пропустить до распоряжения")

func _test_next_ford_convoy_uses_the_previous_inspection() -> void:
	var contexts: Array[String] = []
	for rule: Array in [["public_hearing", "public"], ["double_sign", "joint"], ["guild_bond", "guild"], ["compare_receipts", "weight_receipt"]]:
		var legacy := _october_second_week_fixture(rule[0])
		var review: Dictionary = legacy.facts.get(OCTOBER_CONVOY.REVIEW_FACT, {}).duplicate(true)
		_expect(review.get("register") == rule[1] and OCTOBER.extend(legacy),
			"Новый обоз следует после действительно установленного правила на переправе")
		var context := str(OCTOBER.case_for(legacy, "next_ford_convoy").get("context", ""))
		if not context.is_empty() and context not in contexts:
			contexts.append(context)
		var initial := legacy.to_data()
		_expect(not OCTOBER.case_for(legacy, "next_ford_convoy").get("options", {}).has("square_weights")
			and _dossier_entry(legacy, "october_market_note").is_empty()
			and _dossier_entry(legacy, "october_next_convoy").is_empty()
			and OCTOBER.choose(legacy, "next_ford_convoy", "square_weights").is_empty() and legacy.to_data() == initial,
			"Рыночную сверку нельзя использовать до встречи с Мироном")
		_expect(OCTOBER.can_visit_market(legacy) and not OCTOBER.visit_market(legacy).is_empty()
			and not OCTOBER.market_note(legacy).is_empty() and legacy.state_treasury == initial["state_treasury"]
			and legacy.resources == initial["resources"] and legacy.ruler_fatigue == initial["ruler_fatigue"]
			and not OCTOBER.case_for(legacy, "next_ford_convoy").has("record"),
			"Осмотр на рынке добавляет зацепку и оставляет решение игроку без расходов")
		var inspected := WorldState.from_data(legacy.to_data())
		var after_visit := inspected.to_data()
		_expect(not OCTOBER.can_visit_market(inspected) and OCTOBER.visit_market(inspected).is_empty()
			and inspected.to_data() == after_visit and OCTOBER.market_note(inspected) == OCTOBER.market_note(legacy)
			and _dossier_entry(inspected, "october_market_note").get("text") == OCTOBER.market_note(legacy),
			"После загрузки рыночное наблюдение уже известно и повторно не засчитывается")
		if rule[1] == "weight_receipt":
			inspected.state_treasury = 3
			inspected.resources["wood"] = 4
			_expect(not OCTOBER.choose(inspected, "next_ford_convoy", "repair_ramp").is_empty()
				and int(inspected.facts.get("october_next_convoy", {}).get("delivered", -1)) == 6,
				"Подписанная на рынке отметка снимает задержку последнего мешка перед платным ремонтом")
		for route: Array in [["repair_ramp", 3, 4], ["ferry", 2, 0], ["rotation", 0, 0], ["square_weights", 0, 0]]:
			var visited: bool = route[0] == "square_weights"
			var branch := WorldState.from_data(after_visit if visited else initial)
			var gold := int(route[1])
			var wood := int(route[2])
			if gold > 0:
				branch.state_treasury = gold - 1
				branch.resources["wood"] = wood
				var before := branch.to_data()
				_expect(OCTOBER.choose(branch, "next_ford_convoy", route[0]).is_empty() and branch.to_data() == before,
					"Недостаток монет не списывает древесину и не пропускает груз")
			if wood > 0:
				branch.state_treasury = gold
				branch.resources["wood"] = wood - 1
				var before := branch.to_data()
				_expect(OCTOBER.choose(branch, "next_ford_convoy", route[0]).is_empty() and branch.to_data() == before,
					"Недостаток древесины не списывает монеты")
			branch.state_treasury = gold
			branch.resources["wood"] = wood
			branch.resources["grain"] = 5
			var result := OCTOBER.choose(branch, "next_ford_convoy", route[0])
			var transport: Dictionary = branch.facts.get("october_next_convoy", {})
			var delivered := {"repair_ramp": 5 if rule[1] == "weight_receipt" else 6, "ferry": 4, "rotation": 3, "square_weights": 4}
			_expect(not result.is_empty() and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and int(branch.resources["grain"]) == 5 and transport.get("register") == rule[1]
				and int(transport.get("delivered", -1)) == int(delivered[route[0]])
				and int(transport.get("pending", -1)) == 6 - int(delivered[route[0]]),
				"Решение точно списывает расходы, различает доставленную и задержанную муку и не тратит княжеское зерно")
			var receipt: Dictionary = OCTOBER.case_for(branch, "next_ford_convoy").get("record", {})
			var snapshot := branch.to_data()
			_expect(receipt.get("outcome") == result and receipt.get("choice") == route[0] and int(receipt.get("week", 0)) == 3
				and branch.facts.get(OCTOBER_CONVOY.REVIEW_FACT) == review
				and _dossier_entry(branch, "october_next_convoy").get("text") == result
				and OCTOBER.choose(branch, "next_ford_convoy", "rotation").is_empty() and branch.to_data() == snapshot,
				"Принятое распоряжение защищено от повтора, а прежнее правило сохранено в протоколе")
	_expect(contexts.size() == 4, "Очередь у брода объясняется каждым из четырёх сыгранных правил")

func _test_winter_stores_keep_the_deliveries_separate() -> void:
	var legacy := _october_second_week_fixture()
	_expect(OCTOBER.extend(legacy), "Зимний запас открывается после продолжения октября")
	var initial := legacy.to_data()
	for route: String in ["rotation", "repair_ramp"]:
		var state := WorldState.from_data(initial)
		state.state_treasury = 3
		state.resources["wood"] = 4
		_expect(not OCTOBER.choose(state, "next_ford_convoy", route).is_empty() and OCTOBER.can_advance(state),
			"Четвёртая неделя ждёт действительного приказа по обозу")
		var shipment: Dictionary = state.facts.get("october_next_convoy", {}).duplicate(true)
		var pending := int(shipment.get("pending", -1))
		var treasury := state.state_treasury
		var resources := state.resources.duplicate(true)
		_expect(OCTOBER.advance(state) and OCTOBER.week(state) == 4 and not OCTOBER.is_complete(state)
			and OCTOBER.current_case_id(state) == "winter_stores" and not OCTOBER.can_advance(state)
			and not OCTOBER.can_visit_market(state) and state.state_treasury == treasury and state.resources == resources
			and _dossier_entry(state, "october_winter_stores").is_empty(),
			"Простой переход недели не списывает ресурсы и не заменяет приказ об устройстве запаса")
		var week_four := state.to_data()
		var coda: Array[String] = []
		for order: Array in [["protect_reserve", 3, 0, "shelves"], ["bread_now", 0, 3, "granary"], ["guard_reserve", 0, 0, "guardroom"]]:
			var branch := WorldState.from_data(week_four)
			var wood := int(order[1])
			var grain := int(order[2])
			branch.state_treasury = 0
			branch.resources["wood"] = maxi(0, wood - 1)
			branch.resources["grain"] = maxi(0, grain - 1)
			if wood > 0 or grain > 0:
				var before := branch.to_data()
				_expect(OCTOBER.choose(branch, "winter_stores", order[0]).is_empty() and branch.to_data() == before,
					"Недостача ресурсов не вызывает частичной выдачи или повторной доставки")
			branch.resources["wood"] = wood
			branch.resources["grain"] = grain
			var outcome := OCTOBER.choose(branch, "winter_stores", order[0])
			var winter: Dictionary = branch.facts.get("october_winter_stores", {})
			_expect(not outcome.is_empty() and int(branch.resources["wood"]) == 0 and int(branch.resources["grain"]) == 0
				and branch.state_treasury == 0 and winter.get("storage") == order[3]
				and int(winter.get("crown_grain_issued", -1)) == grain
				and int(winter.get("merchant_flour_received", -1)) == 0
				and int(winter.get("merchant_flour_final", -1)) == int(shipment.get("delivered", -1))
				and branch.facts.get("october_next_convoy") == shipment
				and _dossier_entry(branch, "october_winter_stores").get("text") == outcome
				and _dossier_entry(branch, "october_flour_receipt").is_empty()
				and str(CHAPTER_OBLIGATIONS.entries(branch)).contains("Мука с нового обоза") == (pending > 0),
				"Зимнее распоряжение списывает княжеское зерно, а ожидаемая мука остаётся отдельной поставкой")
			_expect(OCTOBER.advance(branch) and OCTOBER.is_complete(branch) and OCTOBER.week(branch) == 4
				and not OCTOBER.can_extend(branch) and not OCTOBER.can_advance(branch),
				"После снабжения есть самостоятельный финал октября без повторного хода")
			winter = branch.facts.get("october_winter_stores", {})
			var account := branch.city_economy_report("october")
			_expect(int(winter.get("merchant_flour_received", -1)) == pending
				and int(winter.get("merchant_flour_final", -1)) == int(shipment.get("total", -1))
				and branch.facts.get("october_next_convoy") == shipment
				and account.get("gold_before") == 0 and account.get("grain_before") == 0
				and branch.state_treasury == account.get("gold_after") and branch.resources["grain"] == account.get("grain_after")
				and int(branch.resources["wood"]) == 0
				and _dossier_entry(branch, "october_flour_receipt").is_empty() == (pending == 0)
				and not str(CHAPTER_OBLIGATIONS.entries(branch)).contains("Мука с нового обоза"),
				"Остаток купеческой муки подтверждается в конце недели без расходов или удвоения складского остатка")
			var closing := OCTOBER.closing_scene(branch)
			if not closing.is_empty() and closing not in coda:
				coda.append(closing)
			if route == "rotation" and order[0] == "guard_reserve":
				var path := "user://test_october_month_%d.json" % OS.get_process_id()
				_expect(CampaignSaveService.save_campaign(branch, path) == OK,
					"Финал октября сохраняется вместе с обеими поставками")
				var restored := CampaignSaveService.load_campaign(path)
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
				if restored == null:
					_expect(false, "Сохранённый финал октября должен открываться")
					continue
				var snapshot := restored.to_data()
				var receipt: Dictionary = OCTOBER.case_for(restored, "winter_stores").get("record", {})
				_expect(OCTOBER.closing_scene(restored) == closing and receipt.get("choice") == order[0]
					and int(receipt.get("week", 0)) == 4 and OCTOBER.choose(restored, "winter_stores", "guard_reserve").is_empty()
					and not OCTOBER.advance(restored) and not OCTOBER.extend(restored) and restored.to_data() == snapshot,
					"Загрузка открывает записанный исход без возможности снова выдать запасы или начать закрытую неделю")
		_expect(coda.size() == 3, "Заключительная сцена различает все три распоряжения о зимнем запасе")

func _test_market_debt_follows_actual_unpaid_accounts() -> void:
	var summer := _milling_restitution_fixture()
	_expect(summer.story_timeline.choose(summer, "grain_restitution", "villages"),
		"Счёт за зимний помол начинается с реального возврата мешков деревням")
	while summer.advance_period():
		pass
	_expect(not AUTUMN_COUNCIL.choose(summer, "court", "copy_shift_orders").is_empty(),
		"Поздний торг сохраняет установленный порядок после сентябрьского суда")
	var september_start := summer.to_data()
	for terms: Array in [["installments", 2], ["extend", 4]]:
		var chapter := WorldState.from_data(september_start)
		var due := int(terms[1])
		chapter.state_treasury = 4
		_expect(not AUTUMN_COUNCIL.choose(chapter, "miller_work", terms[0]).is_empty() and OCTOBER.begin(chapter),
			"Расчёт на торге сохраняет остаток долга после сентябрьской отсрочки или частичной оплаты")
		var week_one := chapter.to_data()
		for prior_choice: String in ["pay_now", "acknowledge", ""]:
			var state := WorldState.from_data(week_one)
			state.state_treasury = due
			if not prior_choice.is_empty():
				_expect(not OCTOBER.choose(state, "mill_account", prior_choice).is_empty(),
					"Первая встреча у мельницы действительно завершается выбранным способом")
			_play_october_first_half(state, "double_sign")
			_expect(OCTOBER.extend(state), "Мельник может прийти на торг в продолжении октября")
			var available := OCTOBER.case_for(state, "market_debt")
			if prior_choice == "pay_now":
				_expect(available.is_empty() and OCTOBER_MARKET_DEBT.outstanding_balance(state) == 0,
					"Оплаченная работа не предъявляется снова на торге")
				continue
			var historical: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {}).duplicate(true)
			var early_receipt: Dictionary = state.facts.get(OCTOBER_MILL.FACT, {}).duplicate(true)
			state.state_treasury = due - 1
			var initial := state.to_data()
			_expect(not available.is_empty() and OCTOBER_MARKET_DEBT.outstanding_balance(state) == due
				and _dossier_entry(state, "october_market_debt").is_empty()
				and OCTOBER.choose(state, "market_debt", "pay_now").is_empty() and state.to_data() == initial,
				"Поздний торг показывает именно непогашенный остаток и отклоняет неполную оплату")
			for option: Array in [["pay_now", due, 0, 0, 0], ["lease_stall", 0, due, 0, due], ["leave_open", 0, 0, due, 0]]:
				var branch := WorldState.from_data(initial)
				branch.state_treasury = int(option[1])
				var resources := branch.resources.duplicate(true)
				_expect(not OCTOBER.choose(branch, "market_debt", option[0]).is_empty(),
					"У просроченного требования три действительных исхода, в том числе при пустой казне")
				var payment: Dictionary = branch.facts.get(OCTOBER_MARKET_DEBT.FACT, {})
				_expect(branch.state_treasury == 0 and branch.resources == resources
					and int(payment.get("treasury_paid", -1)) == int(option[1]) and int(payment.get("guild_paid", -1)) == int(option[2])
					and OCTOBER_MARKET_DEBT.outstanding_balance(branch) == int(option[3])
					and int(payment.get("stall_market_days", -1)) == int(option[4])
					and branch.facts.get(MILLERS_CLAIM.CASE_ID) == historical
					and branch.facts.get(OCTOBER_MILL.FACT, {}) == early_receipt
					and not _dossier_entry(branch, "october_market_debt").is_empty()
					and str(CHAPTER_OBLIGATIONS.entries(branch)).contains("Старый счёт мельника за помол") == (int(option[3]) > 0),
					"Расчёт разграничивает казну и деньги торговцев, сохраняет срок займа места и прежние расписки")
				branch = WorldState.from_data(branch.to_data())
				var saved := branch.to_data()
				_expect(OCTOBER.case_for(branch, "market_debt").has("record")
					and OCTOBER.choose(branch, "market_debt", "lease_stall").is_empty() and branch.to_data() == saved,
					"Сохранённый договор не отдаёт рыночное место второй раз")
			_expect(not OCTOBER.choose(state, "next_ford_convoy", "rotation").is_empty(),
				"Разбор долга остаётся отдельным от решения по обозу")
			var guilds := state.factions["guilds"] as FactionState
			var disposition := guilds.disposition
			var before_notes := OCTOBER.missed_requests(state).size()
			var treasury := state.state_treasury
			var resources := state.resources.duplicate(true)
			_expect(OCTOBER.advance(state) and OCTOBER.case_for(state, "market_debt").is_empty()
				and guilds.disposition == maxi(-100, disposition - 2)
				and OCTOBER_MARKET_DEBT.outstanding_balance(state) == due and state.state_treasury == treasury
				and state.resources == resources and OCTOBER.missed_requests(state).size() == before_notes + 1,
				"Молчание на торге оставляет остаток долга, ухудшает доверие цехов и не создаёт платежа")

func _november_ready_fixture(storage: String = "guard_reserve", crossing: String = "rotation", shelter: String = "") -> WorldState:
	var state: WorldState
	if shelter.is_empty():
		state = _october_second_week_fixture()
	else:
		state = _autumn_rural_frontier_fixture("cargo", "law", false, 30)
		_expect(not AUTUMN_COUNCIL.choose(state, "court", "return_guard").is_empty()
			and not AUTUMN_COUNCIL.choose(state, "north_gate", "families_admitted").is_empty()
			and AUTUMN_COUNCIL.advance_week(state)
			and not AUTUMN_COUNCIL.choose(state, "family_permits", "day_access").is_empty()
			and OCTOBER.begin(state), "Ноябрьская просьба о крове начинается с действительно выданного пропуска")
		_expect(not OCTOBER.choose(state, "ford_shipment", "hold").is_empty() and OCTOBER.advance(state),
			"Решение о первых мешках предшествует октябрьскому ночлегу")
		if shelter != "missed":
			_expect(not OCTOBER.choose(state, "gate_shelter", shelter).is_empty(),
				"Семьи должны получить один из реально предложенных видов октябрьского ночлега")
		_expect(not OCTOBER.choose(state, "ford_review", "double_sign").is_empty() and OCTOBER.advance(state),
			"Вместе с октябрьским ночлегом сохраняется реальный разбор о перевозке")
	state.state_treasury = 10
	state.resources["grain"] = 12
	state.resources["wood"] = 10
	_expect(OCTOBER.extend(state) and not OCTOBER.choose(state, "next_ford_convoy", crossing).is_empty()
		and OCTOBER.advance(state) and not OCTOBER.choose(state, "winter_stores", storage).is_empty()
		and OCTOBER.advance(state) and OCTOBER.is_complete(state),
		"Ноябрь продолжает полностью сыгранный октябрь с известным спуском, кладовой и подтверждённой выдачей")
	return state

func _test_november_continues_the_completed_october_save() -> void:
	var incomplete := _october_second_week_fixture()
	var before := incomplete.to_data()
	_expect(not NOVEMBER.can_begin(incomplete) and not NOVEMBER.begin(incomplete)
		and NOVEMBER.entries(incomplete).is_empty() and not NOVEMBER.advance(incomplete)
		and incomplete.to_data() == before,
		"Окончание второй недели октября не позволяет перескочить через оставшиеся дела месяца")
	var october := _november_ready_fixture()
	var october_scene := OCTOBER.closing_scene(october)
	var path := "user://test_november_october_%d.json" % OS.get_process_id()
	_expect(CampaignSaveService.save_campaign(october, path) == OK, "Старый октябрьский финал сохраняется через обычный слот")
	var state := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if state == null:
		_expect(false, "Старый октябрьский слот открывается перед началом ноября")
		return
	var historical := state.to_data()
	var proof := _dossier_entry(state, "october_winter_stores")
	_expect(not NOVEMBER.is_started(state) and NOVEMBER.can_begin(state)
		and NOVEMBER.begin(state) and NOVEMBER.is_started(state) and NOVEMBER.week(state) == 1
		and NOVEMBER.date_caption(state).contains("ноября")
		and NOVEMBER.current_case_id(state) == "first_frost"
		and NOVEMBER.case_for(state, "first_frost").has("options")
		and NOVEMBER.case_for(state, "winter_watch").is_empty()
		and NOVEMBER.case_for(state, "north_households").is_empty() and not NOVEMBER.can_advance(state),
		"Продолжение старого сохранения открывает только текущую ноябрьскую просьбу")
	var opened := state.to_data()
	var facts: Dictionary = opened["facts"].duplicate(true)
	facts.erase("november_chapter")
	opened["facts"] = facts
	_expect(opened == historical and OCTOBER.closing_scene(state) == october_scene
		and _dossier_entry(state, "october_winter_stores") == proof,
		"Новый месяц оставляет прежние календарь, запасы, расписки и оконченную сцену на своих местах")
	var snapshot := state.to_data()
	_expect(not NOVEMBER.begin(state) and not NOVEMBER.advance(state)
		and NOVEMBER.choose(state, "winter_watch", "guard_key").is_empty()
		and state.to_data() == snapshot,
		"Открытый ноябрь нельзя начать снова или пропустить первую просьбу")

func _test_first_frost_uses_real_storage_and_crossing() -> void:
	var contexts: Array[String] = []
	for route: Array in [["bread_now", "repair_ramp", 2, 2, 6, 3],
		["protect_reserve", "rotation", 3, 3, 8, 3], ["guard_reserve", "ferry", 3, 3, 8, 2]]:
		var state := _november_ready_fixture(route[0], route[1])
		_expect(NOVEMBER.begin(state), "Ноябрь начинается после каждого действительного октябрьского способа запасаться")
		var frost := NOVEMBER.case_for(state, "first_frost")
		contexts.append(str(frost.get("context", "")))
		var initial := state.to_data()
		_expect(frost.get("options", {}).has("shared_oven")
			and not frost.get("options", {}).has("lada_houses")
			and _dossier_entry(state, "november_lada_note").is_empty()
			and NOVEMBER.choose(state, "first_frost", "lada_houses").is_empty() and state.to_data() == initial,
			"Слова Лады не появляются до встречи, а бесплатный общий очаг остаётся доступен")
		var inspection := WorldState.from_data(initial)
		_expect(NOVEMBER.can_visit_castle(inspection) and not NOVEMBER.visit_castle(inspection).is_empty()
			and not NOVEMBER.lada_note(inspection).is_empty() and inspection.resources == state.resources
			and inspection.state_treasury == state.state_treasury and inspection.ruler_fatigue == state.ruler_fatigue
			and _dossier_entry(inspection, "november_lada_note").get("text") == NOVEMBER.lada_note(inspection),
			"Личный разговор даёт подлинную зацепку без списания запасов и без распоряжения")
		inspection = WorldState.from_data(inspection.to_data())
		var inspected := inspection.to_data()
		_expect(not NOVEMBER.can_visit_castle(inspection) and NOVEMBER.visit_castle(inspection).is_empty()
			and inspection.to_data() == inspected
			and NOVEMBER.case_for(inspection, "first_frost").get("options", {}).has("lada_houses"),
			"После загрузки список Лады уже известен и не выдаётся повторно")
		var tired := WorldState.from_data(initial)
		tired.incapacitated_periods = 1
		tired.state_treasury = 0
		tired.resources["wood"] = 0
		tired.resources["grain"] = 0
		_expect(not NOVEMBER.can_visit_castle(tired) and NOVEMBER.visit_castle(tired).is_empty()
			and NOVEMBER.case_for(tired, "first_frost").get("options", {}).get("shared_oven", {}).get("enabled", false),
			"Болезнь убирает личный выезд и сохраняет работающий выход при пустой казне")
		for order: Array in [["reserve_cart", 0, route[2], route[3], route[4], route[2], route[3]],
			["buy_fuel", route[5], 0, 0, 7, 0, 3], ["shared_oven", 0, 0, 0, 4, 0, 1],
			["lada_houses", 0, 0, 0, 6, 0, 1]]:
			var branch := WorldState.from_data(inspected if order[0] == "lada_houses" else initial)
			var gold := int(order[1])
			var grain := int(order[2])
			var wood := int(order[3])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["grain"] = maxi(0, grain - 1)
			branch.resources["wood"] = maxi(0, wood - 1)
			if gold + grain + wood > 0:
				var before := branch.to_data()
				_expect(NOVEMBER.choose(branch, "first_frost", order[0]).is_empty() and branch.to_data() == before,
					"Нехватка припасов блокирует частичное списание по первому морозу")
			branch.state_treasury = gold
			branch.resources["grain"] = grain
			branch.resources["wood"] = wood
			var result := NOVEMBER.choose(branch, "first_frost", order[0])
			var ordered: Dictionary = branch.facts.get("november_frost_order", {})
			_expect(not result.is_empty() and branch.state_treasury == 0
				and int(branch.resources["grain"]) == 0 and int(branch.resources["wood"]) == 0
				and int(ordered.get("grain_promised", -1)) == int(order[5])
				and int(ordered.get("wood_promised", -1)) == int(order[6])
				and int(ordered.get("households_promised", -1)) == int(order[4])
				and int(ordered.get("households_served", -1)) == 0
				and _dossier_entry(branch, "november_frost_receipt").is_empty(),
				"Октябрьская кладовая и переправа определяют точный расход, а обещание ещё не считается выдачей")
			branch = WorldState.from_data(branch.to_data())
			var prior_stock := branch.resources.duplicate(true)
			_expect(NOVEMBER.advance(branch) and NOVEMBER.week(branch) == 2 and not NOVEMBER.can_advance(branch)
				and branch.state_treasury == 0 and branch.resources == prior_stock
				and int(branch.facts["november_frost_order"]["households_served"]) == int(order[4])
				and int(branch.facts["november_frost_order"]["grain_delivered"]) == int(order[5])
				and int(branch.facts["november_frost_order"]["wood_delivered"]) == int(order[6])
				and not _dossier_entry(branch, "november_frost_receipt").is_empty(),
				"Настоящая выдача с точным количеством подтверждается только на следующей неделе")
			var after := branch.to_data()
			_expect(NOVEMBER.choose(branch, "first_frost", order[0]).is_empty()
				and not NOVEMBER.advance(branch) and branch.to_data() == after,
				"Повторный приказ не расходует запасы и не применяет подтверждённую выдачу снова")
	_expect(not contexts[0].is_empty() and contexts[0] != contexts[1] and contexts[1] != contexts[2],
		"Унаследованные амбар, караульная кладовая и разные дороги имеют собственный контекст")

func _test_winter_watch_depends_on_actual_frost_aid() -> void:
	var codas: Array[String] = []
	for aid: String in ["shared_oven", "lada_houses"]:
		var state := _november_ready_fixture()
		_expect(NOVEMBER.begin(state), "Зимний караул следует за ноябрьским снабжением")
		if aid == "lada_houses":
			_expect(not NOVEMBER.visit_castle(state).is_empty(), "Список семей должен быть получен от Лады")
		_expect(not NOVEMBER.choose(state, "first_frost", aid).is_empty()
			and NOVEMBER.case_for(state, "winter_watch").is_empty() and NOVEMBER.advance(state),
			"Зимний караул ждёт ещё не подтверждённой выдачи")
		var start := state.to_data()
		for order: Array in [["night_keeper", 2, 1, "hired_keeper", "open_night"],
			["shared_rota", 1 if aid == "shared_oven" else 0, 0, "town_and_village", "until_bell"],
			["guard_key", 0, 0, "gate_watch", "on_call"]]:
			var branch := WorldState.from_data(start)
			var gold := int(order[1])
			var wood := int(order[2])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["wood"] = maxi(0, wood - 1)
			if gold + wood > 0:
				var before := branch.to_data()
				_expect(NOVEMBER.choose(branch, "winter_watch", order[0]).is_empty() and branch.to_data() == before,
					"Казна и склад списываются вместе только при полном обеспечении решения")
			branch.state_treasury = gold
			branch.resources["wood"] = wood
			var frost: Dictionary = branch.facts.get("november_frost_order", {}).duplicate(true)
			_expect(not NOVEMBER.choose(branch, "winter_watch", order[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and NOVEMBER.closing_scene(branch).is_empty(),
				"Открытый ночью дом, общий график и ключ караула дают разные приказы с объявленными расходами")
			var watch: Dictionary = branch.facts.get("november_watch_order", {})
			_expect(watch.get("keeper") == order[3] and watch.get("access") == order[4]
				and int(watch.get("households_served", -1)) == int(frost.get("households_served", -1))
				and branch.facts.get("november_frost_order") == frost
				and not _dossier_entry(branch, "november_winter_watch").is_empty(),
				"Приказ оставляет ответственного и правило входа, сохраняя количество уже получивших помощь")
			_expect(NOVEMBER.advance(branch) and NOVEMBER.is_complete(branch) and NOVEMBER.week(branch) == 2,
				"После приказа происходит отдельное закрытие первых недель ноября")
			var scene := NOVEMBER.closing_scene(branch)
			if not scene.is_empty() and scene not in codas:
				codas.append(scene)
			if order[0] == "guard_key":
				var path := "user://test_november_close_%d.json" % OS.get_process_id()
				_expect(CampaignSaveService.save_campaign(branch, path) == OK, "Закрытие ноября записывает выбранный способ доступа")
				var saved := CampaignSaveService.load_campaign(path)
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
				if saved == null:
					_expect(false, "Завершённая ноябрьская глава восстанавливается из файла")
					continue
				var snapshot := saved.to_data()
				_expect(NOVEMBER.closing_scene(saved) == scene and NOVEMBER.is_complete(saved)
					and NOVEMBER.case_for(saved, "winter_watch").get("record", {}).get("choice") == "guard_key"
					and NOVEMBER.choose(saved, "winter_watch", "guard_key").is_empty()
					and not NOVEMBER.begin(saved) and not NOVEMBER.advance(saved) and saved.to_data() == snapshot,
					"После загрузки сохраняются финал и приказ, повтор исключён")
	_expect(codas.size() >= 3, "Финальная сцена меняется в зависимости от того, кому доверили ключ")

func _test_november_households_requires_the_previous_family() -> void:
	var absent := _november_ready_fixture()
	_expect(NOVEMBER.begin(absent) and not NOVEMBER.choose(absent, "first_frost", "shared_oven").is_empty()
		and NOVEMBER.advance(absent) and NOVEMBER.case_for(absent, "north_households").is_empty(),
		"Если северных семей не принимали, новая просьба о жилье не возникает сама")
	for shelter: String in ["rent_loft", "outer_yard", "missed"]:
		var state := _november_ready_fixture("guard_reserve", "rotation", shelter)
		_expect(NOVEMBER.begin(state) and NOVEMBER.case_for(state, "north_households").is_empty()
			and not NOVEMBER.choose(state, "first_frost", "shared_oven").is_empty() and NOVEMBER.advance(state),
			"Северные семьи приходят после первого мороза, если ранее получили пропуск")
		var october: Dictionary = state.facts.get("october_gate_shelter", {}).duplicate(true)
		var initial := state.to_data()
		for order: Array in [["lease_house", 2 if shelter == "rent_loft" else 4, 0, 1 if shelter == "rent_loft" else 2, "rented_house", "city"],
			["parish_hosts", 0, 2, 0, "parish_homes", "day_pass"], ["guild_rooms", 0, 0, 0, "guild_rooms", "city"]]:
			var branch := WorldState.from_data(initial)
			branch.state_treasury = int(order[1])
			branch.resources["grain"] = int(order[2])
			branch.resources["wood"] = int(order[3])
			_expect(NOVEMBER.case_for(branch, "north_households").has("options")
				and not NOVEMBER.choose(branch, "north_households", order[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["grain"]) == 0 and int(branch.resources["wood"]) == 0,
				"Жильё в городе, приходские дворы и бесплатная зимняя общая комната требуют разных условий")
			var receipt: Dictionary = branch.facts.get("november_household_order", {})
			var after := branch.to_data()
			_expect(receipt.get("lodging") == order[4] and receipt.get("access") == order[5]
				and receipt.get("duration") == "winter"
				and branch.facts.get("october_gate_shelter", {}) == october
				and not _dossier_entry(branch, "november_north_households").is_empty()
				and NOVEMBER.choose(branch, "north_households", order[0]).is_empty() and branch.to_data() == after,
				"Решение фиксирует зимнее жильё и оставляет старую октябрьскую расписку в истории")
		_expect(not NOVEMBER.choose(state, "winter_watch", "guard_key").is_empty() and NOVEMBER.advance(state)
			and NOVEMBER.is_complete(state) and not state.facts.has("november_household_order")
			and _dossier_entry(state, "november_north_households").is_empty()
			and NOVEMBER.case_for(state, "north_households").is_empty(),
			"Неотвеченную семейную просьбу можно оставить открытой без выдуманной выдачи и без блокировки финала")

func _november_second_week_fixture(watch: String = "guard_key", shelter: String = "", housing: String = "") -> WorldState:
	var state := _november_ready_fixture("guard_reserve", "rotation", shelter)
	_expect(NOVEMBER.begin(state) and not NOVEMBER.choose(state, "first_frost", "shared_oven").is_empty()
		and NOVEMBER.advance(state), "Поздний ноябрь начинается после подтверждённой выдачи первой недели")
	if not housing.is_empty():
		_expect(not NOVEMBER.choose(state, "north_households", housing).is_empty(),
			"Подтверждённое жильё в фикстуре возникает только из прежнего решения")
	_expect(not NOVEMBER.choose(state, "winter_watch", watch).is_empty() and not NOVEMBER.can_extend(state)
		and NOVEMBER.advance(state) and NOVEMBER.week(state) == 2 and NOVEMBER.is_complete(state),
		"Старый итог второй недели достигается обычным ходом и доступен до перехода")
	return state

func _test_late_november_resumes_an_earlier_ending() -> void:
	var fresh := WorldState.new()
	var before := fresh.to_data()
	_expect(not NOVEMBER.can_extend(fresh) and not NOVEMBER.extend(fresh) and not NOVEMBER.can_visit_barracks(fresh)
		and NOVEMBER.visit_barracks(fresh).is_empty() and fresh.to_data() == before,
		"Третью неделю нельзя начать до прохождения первых морозов")
	var legacy := _november_second_week_fixture()
	var ending := NOVEMBER.closing_scene(legacy)
	var path := "user://test_november_legacy_%d.json" % OS.get_process_id()
	_expect(CampaignSaveService.save_campaign(legacy, path) == OK, "Старый ноябрьский итог записывается обычным сохранением")
	var state := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if state == null:
		_expect(false, "Сохранение второй недели ноября должно открыться")
		return
	_expect(NOVEMBER.is_complete(state) and NOVEMBER.can_extend(state) and NOVEMBER.closing_scene(state) == ending
		and NOVEMBER.case_for(state, "night_path").is_empty() and not NOVEMBER.can_visit_barracks(state),
		"Старый итог сохраняется и не открывает новые дела без перехода")
	var historical := state.to_data()
	_expect(NOVEMBER.extend(state) and NOVEMBER.week(state) == 3 and not NOVEMBER.is_complete(state)
		and NOVEMBER.date_caption(state).contains("ноября") and NOVEMBER.current_case_id(state) == "night_path"
		and NOVEMBER.case_for(state, "night_path").has("options") and NOVEMBER.case_for(state, "winter_road").is_empty()
		and NOVEMBER.case_for(state, "lodging_register").is_empty(),
		"Продолжение открывает только текущий спор о дороге, остальные дела ждут подтверждённого результата")
	var continued := state.to_data()
	var chapter: Dictionary = continued["facts"]["november_chapter"]
	chapter["week"] = historical["facts"]["november_chapter"]["week"]
	chapter["finished"] = true
	_expect(continued == historical,
		"Переход к третьей неделе сохраняет расходы, решения первой половины ноября и старые главы")
	before = state.to_data()
	_expect(not NOVEMBER.can_extend(state) and not NOVEMBER.extend(state) and not NOVEMBER.can_advance(state)
		and not NOVEMBER.advance(state) and NOVEMBER.closing_scene(state).is_empty()
		and NOVEMBER.choose(state, "winter_watch", "guard_key").is_empty() and state.to_data() == before,
		"Третью неделю нельзя пропустить, а закрытый приказ о ключе уже не переигрывается")

func _test_night_path_visits_and_confirmed_receipts() -> void:
	var contexts: Array[String] = []
	for rule: Array in [["night_keeper", "open_night", 6], ["shared_rota", "until_bell", 5], ["guard_key", "on_call", 4]]:
		var state := _november_second_week_fixture(rule[0])
		_expect(NOVEMBER.extend(state), "Ночной путь доступен при любом принятом решении о хранителе ключа")
		var before := state.to_data()
		var terms := NOVEMBER.case_for(state, "night_path")
		contexts.append(str(terms.get("context", "")))
		_expect(NOVEMBER.can_visit_barracks(state)
			and not terms.get("options", {}).has("guard_walk")
			and NOVEMBER.choose(state, "night_path", "guard_walk").is_empty()
			and state.to_data() == before and _dossier_entry(state, "november_daren_note").is_empty(),
			"Чтение дела не выдаёт записку Дарена и не открывает его обход")
		var inspecting := WorldState.from_data(before)
		_expect(not NOVEMBER.visit_barracks(inspecting).is_empty()
			and _dossier_entry(inspecting, "november_daren_note").get("text") == NOVEMBER.daren_note(inspecting)
			and NOVEMBER.case_for(inspecting, "night_path").get("options", {}).has("guard_walk")
			and inspecting.state_treasury == state.state_treasury and inspecting.resources == state.resources,
			"Личный разговор с Дареном открывает дополнительный обход без расхода запаса")
		var after_visit := inspecting.to_data()
		_expect(not NOVEMBER.can_visit_barracks(inspecting) and NOVEMBER.visit_barracks(inspecting).is_empty()
			and inspecting.to_data() == after_visit, "Подтверждённое наблюдение записывается один раз")
		var sick := WorldState.from_data(before)
		sick.incapacitated_periods = 2
		_expect(not NOVEMBER.can_visit_barracks(sick) and NOVEMBER.visit_barracks(sick).is_empty()
			and NOVEMBER.case_for(sick, "night_path").get("options", {}).get("early_shift", {}).get("enabled", false),
			"Болезнь ограничивает личный визит, сохраняя возможность помочь бесплатно")
		for order: Array in [["light_path", 1, 2, "lit_path", rule[2]], ["boat_stove", 0, 2, "boathouse", 6],
			["early_shift", 0, 0, "early_shift", 4], ["guard_walk", 0, 0, "escort", 5]]:
			var branch := WorldState.from_data(after_visit if order[0] == "guard_walk" else before)
			branch.state_treasury = int(order[1])
			branch.resources["wood"] = int(order[2])
			branch.resources["grain"] = 0
			if int(order[2]) > 0:
				branch.resources["wood"] -= 1
				var short := branch.to_data()
				_expect(NOVEMBER.choose(branch, "night_path", order[0]).is_empty() and branch.to_data() == short,
					"Недостаток древесины блокирует распоряжение без списания монет")
				branch.resources["wood"] += 1
			if int(order[1]) > 0:
				branch.state_treasury -= 1
				var short := branch.to_data()
				_expect(NOVEMBER.choose(branch, "night_path", order[0]).is_empty() and branch.to_data() == short,
					"Недостаток монет блокирует распоряжение без списания древесины")
				branch.state_treasury += 1
			var early_watch: Dictionary = branch.facts.get("november_watch_order", {}).duplicate(true)
			_expect(not NOVEMBER.choose(branch, "night_path", order[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and int(branch.resources["grain"]) == 0 and not _dossier_entry(branch, "november_night_path").is_empty(),
				"Распоряжение о проходе в точности списывает средства и отдельно записывает решение")
			var receipt: Dictionary = branch.facts.get("november_night_path", {})
			_expect(receipt.get("watch_access") == rule[1] and receipt.get("route") == order[3]
				and int(receipt.get("people_total", -1)) == 6 and int(receipt.get("people_planned", -1)) == int(order[4])
				and int(receipt.get("people_reached", -1)) == 0 and not receipt.get("finished", true)
				and NOVEMBER.case_for(branch, "winter_road").is_empty() and not NOVEMBER.can_visit_barracks(branch)
				and _dossier_entry(branch, "november_night_receipt").is_empty(),
				"План учитывает режим ключа, но подтверждение и следующее дело ждут завершения недели")
			branch = WorldState.from_data(branch.to_data())
			_expect(NOVEMBER.advance(branch) and NOVEMBER.week(branch) == 4 and not NOVEMBER.can_advance(branch)
				and NOVEMBER.case_for(branch, "winter_road").has("options"),
				"Распоряжение сохраняется до подтверждения выдачи на четвёртой неделе")
			receipt = branch.facts.get("november_night_path", {})
			var after := branch.to_data()
			_expect(receipt.get("finished", false) and int(receipt.get("people_reached", -1)) == int(order[4])
				and not str(receipt.get("arrival_text", "")).is_empty()
				and not _dossier_entry(branch, "november_night_receipt").is_empty()
				and branch.facts.get("november_watch_order") == early_watch
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and not NOVEMBER.advance(branch) and NOVEMBER.choose(branch, "night_path", order[0]).is_empty()
				and branch.to_data() == after,
				"Подтверждается фактический проход, расход не повторяется, приказ о ключе остаётся прежним")
	_expect(not contexts[0].is_empty() and contexts[0] != contexts[1] and contexts[1] != contexts[2]
		and contexts[0] != contexts[2], "В ситуации видно, кто действительно держит ключ и кого пускают после звона")

func _test_winter_road_follows_the_night_path() -> void:
	var codas: Array[String] = []
	for route: Array in [["early_shift", "early_shift", 4], ["boat_stove", "boathouse", 6]]:
		var state := _november_second_week_fixture()
		_expect(NOVEMBER.extend(state) and not NOVEMBER.choose(state, "night_path", route[0]).is_empty()
			and NOVEMBER.advance(state) and NOVEMBER.current_case_id(state) == "winter_road",
			"Декабрьский порядок доступа опирается на сыгранную ночную дорогу и подтверждённый итог")
		var before := state.to_data()
		for order: Array in [["paid_crew", 3, "paid_workers", "late_service"],
			["shared_shifts", 1 if int(route[2]) < 6 else 0, "district_rota", "until_bell"],
			["morning_opening", 0, "day_watch", "daylight"]]:
			var branch := WorldState.from_data(before)
			var gold := int(order[1])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["grain"] = 0
			branch.resources["wood"] = 0
			if gold > 0:
				var short := branch.to_data()
				_expect(NOVEMBER.choose(branch, "winter_road", order[0]).is_empty() and branch.to_data() == short,
					"Платная смена ждёт полного обеспечения, а при пустой казне остаётся бесплатный путь")
			branch.state_treasury = gold
			var arrival: Dictionary = branch.facts.get("november_night_path", {}).duplicate(true)
			_expect(not NOVEMBER.choose(branch, "winter_road", order[0]).is_empty()
				and branch.state_treasury == 0 and NOVEMBER.closing_scene(branch).is_empty(),
				"Выбранная служба списывает объявленную цену, итог появляется после закрытия недели")
			var road: Dictionary = branch.facts.get("november_winter_road", {})
			_expect(road.get("crew") == order[2] and road.get("access") == order[3]
				and road.get("through") == "first_december_week" and road.get("prior_route") == route[1]
				and int(road.get("people_reached", -1)) == int(route[2])
				and branch.facts.get("november_night_path", {}) == arrival
				and int(branch.resources["grain"]) == 0 and int(branch.resources["wood"]) == 0
				and not _dossier_entry(branch, "november_winter_road").is_empty(),
				"В новый порядок записаны ответственный, часы и срок без повторной выдачи")
			_expect(NOVEMBER.advance(branch) and NOVEMBER.is_complete(branch) and NOVEMBER.week(branch) == 4
				and OCTOBER.is_complete(branch), "Конец ноября закрывает текущий месяц и не переигрывает октябрь")
			var scene := NOVEMBER.closing_scene(branch)
			if not scene.is_empty() and scene not in codas:
				codas.append(scene)
			if order[0] != "morning_opening" or route[0] != "early_shift":
				continue
			var path := "user://test_november_final_%d.json" % OS.get_process_id()
			_expect(CampaignSaveService.save_campaign(branch, path) == OK, "Конец месяца записывается в обычный слот")
			var saved := CampaignSaveService.load_campaign(path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if saved == null:
				_expect(false, "Закрытый ноябрь открывается из файла")
				continue
			var snapshot := saved.to_data()
			_expect(NOVEMBER.is_complete(saved) and NOVEMBER.closing_scene(saved) == scene
				and NOVEMBER.case_for(saved, "winter_road").get("record", {}).get("choice") == "morning_opening"
				and not NOVEMBER.can_extend(saved) and not NOVEMBER.begin(saved) and not NOVEMBER.advance(saved)
				and NOVEMBER.choose(saved, "winter_road", "morning_opening").is_empty()
				and saved.to_data() == snapshot,
				"Сохранение восстанавливает выбранный порядок и сцену без повторной оплаты или нового перехода")
	_expect(codas.size() >= 3, "Итог месяца показывает, как выбранные люди действительно работают на дороге")

func _test_lodging_register_follows_missed_housing() -> void:
	for route: Array in [["", "", 6, 4], ["outer_yard", "parish_hosts", 8, 6], ["outer_yard", "", 8, 4]]:
		var state := _november_second_week_fixture("guard_key", route[0], route[1])
		_expect(NOVEMBER.extend(state) and NOVEMBER.case_for(state, "lodging_register").is_empty()
			and not NOVEMBER.choose(state, "night_path", "early_shift").is_empty() and NOVEMBER.advance(state),
			"Жилищное дело конца месяца следует только после завершения ночного прохода")
		var night: Dictionary = state.facts.get("november_night_path", {})
		_expect(int(night.get("people_total", -1)) == int(route[2])
			and int(night.get("people_reached", -1)) == int(route[3]),
			"В фактическом числе прошедших учитываются семьи с пропуском и те, кому ещё его не оформили")
		if route[0].is_empty() or not route[1].is_empty():
			_expect(NOVEMBER.case_for(state, "lodging_register").is_empty(),
				"Без прежней просьбы или после подтверждённого устройства семьи новое дело не возникает")
			continue
		_expect(NOVEMBER.case_for(state, "lodging_register").has("options"),
			"Молчание во второй неделе оставляет северным семьям право на новую отсроченную просьбу")
		var initial := state.to_data()
		for order: Array in [["rent_cooperage", 3, 1, "cooperage", "city"],
			["adapt_bathhouse", 0, 2, "bath_attic", "city"],
			["guarantor_rooms", 0, 0, "guarantor_rooms", "guarantor_pass"]]:
			var branch := WorldState.from_data(initial)
			branch.state_treasury = int(order[1])
			branch.resources["wood"] = int(order[2])
			branch.resources["grain"] = 0
			_expect(not NOVEMBER.choose(branch, "lodging_register", order[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and int(branch.resources["grain"]) == 0 and not branch.facts.has("november_household_order")
				and branch.facts.get("october_gate_shelter") == state.facts.get("october_gate_shelter"),
				"Новый ночлег имеет отдельные расходы и не вписывает задним числом старое решение")
			var lodging: Dictionary = branch.facts.get("november_lodging_register", {})
			var after := branch.to_data()
			_expect(lodging.get("lodging") == order[3] and lodging.get("access") == order[4]
				and lodging.get("duration") == "winter"
				and not _dossier_entry(branch, "november_lodging_register").is_empty()
				and NOVEMBER.choose(branch, "lodging_register", order[0]).is_empty() and branch.to_data() == after,
				"Новый адрес и условия допуска подтверждаются один раз, включая путь без расходов")
		_expect(not NOVEMBER.choose(state, "winter_road", "morning_opening").is_empty(),
			"Основное дело конца ноября можно решить отдельно от ночлега")
		var rural := state.factions["rural"] as FactionState
		var disposition := rural.disposition
		var resources := state.resources.duplicate(true)
		var treasury := state.state_treasury
		_expect(NOVEMBER.advance(state) and NOVEMBER.is_complete(state), "Ноябрь завершается без оплаты пропущенной просьбы")
		var account := state.city_economy_report("november")
		var grain_before: Variant = resources["grain"]
		resources["grain"] = account.get("grain_after")
		_expect(account.get("gold_before") == treasury and account.get("grain_before") == grain_before
			and state.facts.get("november_chapter", {}).get("lodging_missed", false)
			and not state.facts.has("november_lodging_register") and rural.disposition == maxi(-100, disposition - 2)
			and state.resources == resources and state.state_treasury == account.get("gold_after"),
			"Пропущенный остаток просьбы фиксируется без оплаты или выдуманного жилья, но ухудшает доверие")

func _december_ready_fixture(road: String = "morning_opening", shelter: String = "", housing: String = "", lodging: String = "") -> WorldState:
	var state := _november_second_week_fixture("guard_key", shelter, housing)
	_expect(NOVEMBER.extend(state) and not NOVEMBER.choose(state, "night_path", "early_shift").is_empty()
		and NOVEMBER.advance(state), "Декабрь продолжает реально сыгранное ноябрьское дело о ночном проходе")
	if not lodging.is_empty():
		_expect(not NOVEMBER.choose(state, "lodging_register", lodging).is_empty(),
			"В контрольной ветке северные семьи получили зимний адрес в конце ноября")
	_expect(not NOVEMBER.choose(state, "winter_road", road).is_empty() and NOVEMBER.advance(state)
		and NOVEMBER.week(state) == 4 and NOVEMBER.is_complete(state),
		"Перед декабрём сыгран ноябрьский итог с настоящим распоряжением о дороге")
	return state

func _test_december_continues_the_completed_november_save() -> void:
	var incomplete := _november_second_week_fixture()
	var before := incomplete.to_data()
	_expect(not DECEMBER.can_begin(incomplete) and not DECEMBER.begin(incomplete)
		and DECEMBER.entries(incomplete).is_empty() and not DECEMBER.advance(incomplete)
		and incomplete.to_data() == before,
		"Итог первых недель ноября не открывает декабрь и не меняет сохранение")
	var november := _december_ready_fixture()
	var november_scene := NOVEMBER.closing_scene(november)
	var path := "user://test_december_november_%d.json" % OS.get_process_id()
	_expect(CampaignSaveService.save_campaign(november, path) == OK, "Пройденный ноябрь записывается в обычный слот")
	var state := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if state == null:
		_expect(false, "Сохранение конца ноября открывается перед переходом")
		return
	var historical := state.to_data()
	var road := _dossier_entry(state, "november_winter_road")
	_expect(not DECEMBER.is_started(state) and DECEMBER.can_begin(state) and DECEMBER.begin(state)
		and DECEMBER.is_started(state) and DECEMBER.week(state) == 1
		and DECEMBER.date_caption(state).contains("декабря") and DECEMBER.current_case_id(state) == "winter_round"
		and DECEMBER.case_for(state, "winter_round").has("options") and DECEMBER.case_for(state, "night_toll").is_empty()
		and DECEMBER.case_for(state, "winter_guarantors").is_empty() and not DECEMBER.can_advance(state),
		"Старое сохранение продолжает только первое декабрьское дело")
	var continued := state.to_data()
	(continued["facts"] as Dictionary).erase("december_chapter")
	_expect(continued == historical and not november_scene.is_empty() and NOVEMBER.closing_scene(state) == november_scene
		and _dossier_entry(state, "november_winter_road") == road,
		"Начало декабря сохраняет все прежние расходы, исход ноября и запись о дороге")
	before = state.to_data()
	_expect(not DECEMBER.can_begin(state) and not DECEMBER.begin(state) and not DECEMBER.advance(state)
		and DECEMBER.choose(state, "night_toll", "suspend_fee").is_empty() and state.to_data() == before,
		"Повторный вход и преждевременный разбор платы не меняют игру")

func _test_december_round_depends_on_actual_road_and_visit() -> void:
	for route: Array in [["paid_crew", "late_service", 1], ["shared_shifts", "until_bell", 2], ["morning_opening", "daylight", 3]]:
		var state := _december_ready_fixture(route[0])
		_expect(DECEMBER.begin(state), "Декабрь доступен при любом настоящем назначении дорожников")
		var initial := state.to_data()
		var options: Dictionary = DECEMBER.case_for(state, "winter_round").get("options", {})
		_expect(DECEMBER.can_visit_temple(state) and not options.has("parish_route")
			and DECEMBER.choose(state, "winter_round", "parish_route").is_empty()
			and _dossier_entry(state, "december_luka_note").is_empty() and state.to_data() == initial,
			"До разговора с Лукой у игрока нет записки и особого приходского маршрута")
		var inspecting := WorldState.from_data(initial)
		var note := DECEMBER.visit_temple(inspecting)
		_expect(not note.is_empty() and DECEMBER.luka_note(inspecting) == note
			and _dossier_entry(inspecting, "december_luka_note").get("text") == note
			and inspecting.resources == state.resources and inspecting.state_treasury == state.state_treasury
			and DECEMBER.case_for(inspecting, "winter_round").get("options", {}).has("parish_route"),
			"Лука лично открывает приходской маршрут без расхода ресурсов")
		var after_visit := inspecting.to_data()
		_expect(not DECEMBER.can_visit_temple(inspecting) and DECEMBER.visit_temple(inspecting).is_empty()
			and inspecting.to_data() == after_visit, "Разговор записывает подсказку один раз")
		var absent := WorldState.from_data(initial)
		var authority: Dictionary = absent.facts.get("court_authority", {})
		authority["chaplain"] = {"status": "detained"}
		absent.facts["court_authority"] = authority
		var absent_before := absent.to_data()
		_expect(not DECEMBER.can_visit_temple(absent) and DECEMBER.visit_temple(absent).is_empty()
			and absent.to_data() == absent_before
			and DECEMBER.case_for(absent, "winter_round").get("options", {}).get("dawn_round", {}).get("enabled", false),
			"При недоступном собеседнике нельзя получить его записку, но остаётся бесплатный рассветный обход")
		var missing := WorldState.from_data(initial)
		missing.characters.erase("chaplain")
		_expect(not DECEMBER.can_visit_temple(missing) and DECEMBER.visit_temple(missing).is_empty(),
			"Дело не приглашает к отсутствующему в составе персонажу")
		for order: Array in [["evening_escort", route[2], 0, 4], ["warming_stop", 0, 1, 3],
			["dawn_round", 0, 0, 2], ["parish_route", 0, 0, 3]]:
			var visited: bool = order[0] == "parish_route"
			var branch := WorldState.from_data(after_visit if visited else initial)
			var gold := int(order[1])
			var wood := int(order[2])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["wood"] = maxi(0, wood - 1)
			branch.resources["grain"] = 0
			if gold > 0 or wood > 0:
				var short := branch.to_data()
				_expect(DECEMBER.choose(branch, "winter_round", order[0]).is_empty() and branch.to_data() == short,
					"Платный обход при нехватке ресурса не подписывается")
			branch.state_treasury = gold
			branch.resources["wood"] = wood
			branch.public_health = 50
			var previous_road: Dictionary = branch.facts.get("november_winter_road", {}).duplicate(true)
			_expect(not DECEMBER.choose(branch, "winter_round", order[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0 and int(branch.resources["grain"]) == 0,
				"Распоряжение оплачивает именно объявленные расходы выбранной дороги и обхода")
			var round_order: Dictionary = branch.facts.get("december_winter_round", {})
			_expect(round_order.get("road_access") == route[1] and int(round_order.get("visits_total", 0)) == 4
				and int(round_order.get("visits_planned", 0)) == int(order[3])
				and int(round_order.get("visits_completed", -1)) == 0 and not round_order.get("finished", false)
				and not round_order.get("toll_reported", false) and int(round_order.get("toll_amount", -1)) == 0
				and branch.public_health == 50 and _dossier_entry(branch, "december_round_receipt").is_empty()
				and not _dossier_entry(branch, "december_winter_round").is_empty()
				and DECEMBER.case_for(branch, "night_toll").is_empty(),
				"Подписанный обход ещё не подтверждает посещение дворов и рассказ о плате")
			if route[0] == "morning_opening" and visited:
				var path := "user://test_december_round_signed_%d.json" % OS.get_process_id()
				_expect(CampaignSaveService.save_campaign(branch, path) == OK, "Подписанный обход записывается до смены недели")
				var loaded := CampaignSaveService.load_campaign(path)
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
				if loaded == null:
					_expect(false, "Сохранившийся до смены недели обход открывается из файла")
					continue
				branch = loaded
				_expect(DECEMBER.luka_note(branch) == note and DECEMBER.can_advance(branch)
					and branch.facts.get("november_winter_road", {}) == JSON.parse_string(JSON.stringify(previous_road))
					and _dossier_entry(branch, "december_round_receipt").is_empty(),
					"Загрузка подписанного обхода сохраняет прежнюю дорогу, сведения Луки и ждёт подтверждения выполнения")
				previous_road = branch.facts.get("november_winter_road", {}).duplicate(true)
			else:
				branch = WorldState.from_data(branch.to_data())
			_expect(DECEMBER.advance(branch) and DECEMBER.week(branch) == 2 and DECEMBER.current_case_id(branch) == "night_toll",
				"После смены недели открывается дело о плате, о которой сообщил лекарь")
			var receipt: Dictionary = branch.facts.get("december_winter_round", {})
			var after := branch.to_data()
			_expect(receipt.get("finished", false) and receipt.get("toll_reported", false)
				and int(receipt.get("toll_amount", 0)) == 1 and int(receipt.get("visits_completed", 0)) == int(order[3])
				and bool(receipt.get("toll_note_seen", false)) == visited
				and _dossier_entry(branch, "december_round_receipt").get("text") == receipt.get("arrival_text")
				and branch.public_health == 50 + int(order[3]) - 2
				and branch.facts.get("november_winter_road", {}) == previous_road
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and not DECEMBER.advance(branch) and DECEMBER.choose(branch, "winter_round", order[0]).is_empty()
				and branch.to_data() == after,
				"Только после обхода появляется подтверждение и меняется здоровье, издержки и прежняя дорога не пересчитываются")

func _test_december_toll_distinguishes_evidence_and_refunds() -> void:
	var scenes: Array[String] = []
	for visited: bool in [false, true]:
		var state := _december_ready_fixture()
		_expect(DECEMBER.begin(state), "Декабрьское разбирательство начинается с доступного обхода")
		if visited:
			_expect(not DECEMBER.visit_temple(state).is_empty(), "Записку о плате можно получить только через Луку")
		_expect(not DECEMBER.choose(state, "winter_round", "dawn_round").is_empty() and DECEMBER.advance(state),
			"Спор о плате открывается после фактического завершения обхода")
		var before := state.to_data()
		for option: Array in [["public_hearing", 2, "free_public", false, 1],
			["suspend_fee", 0, "fee_suspended", true, 0], ["contract_escort", 0, "optional_escort", true, 0]]:
			var branch := WorldState.from_data(before)
			var gold := int(option[1])
			branch.state_treasury = maxi(0, gold - 1)
			if gold > 0:
				var short := branch.to_data()
				_expect(DECEMBER.choose(branch, "night_toll", option[0]).is_empty() and branch.to_data() == short,
					"Платное слушание ждёт полной суммы, а бесплатные решения остаются возможными")
			branch.state_treasury = gold
			var visit_receipt: Dictionary = branch.facts.get("december_winter_round", {}).duplicate(true)
			var stock := branch.resources.duplicate(true)
			_expect(not DECEMBER.choose(branch, "night_toll", option[0]).is_empty()
				and branch.state_treasury == 0 and branch.resources == stock and DECEMBER.closing_scene(branch).is_empty(),
				"Режим прохода оплачивается по объявленной цене, а итог ждёт закрытия недели")
			var verdict: Dictionary = branch.facts.get("december_night_toll", {})
			_expect(verdict.get("rule") == option[2] and verdict.get("claim_open") == option[3]
				and int(verdict.get("refund", -1)) == int(option[4]) and int(verdict.get("gold_spent", -1)) == gold
				and verdict.get("evidence") == ("payer_slip" if visited else "verbal_claim")
				and branch.facts.get("december_winter_round", {}) == visit_receipt
				and not _dossier_entry(branch, "december_night_toll").is_empty(),
				"Решение различает записку, рассказ и фактическую выплату, не меняя итоги обхода")
			_expect(DECEMBER.advance(branch) and DECEMBER.is_complete(branch) and DECEMBER.week(branch) == 2,
				"Разбор платы ведёт к закрытию первых двух недель декабря")
			var scene := DECEMBER.closing_scene(branch)
			if not scene.is_empty() and scene not in scenes:
				scenes.append(scene)
			if option[0] != "suspend_fee" or not visited:
				continue
			var path := "user://test_december_end_%d.json" % OS.get_process_id()
			_expect(CampaignSaveService.save_campaign(branch, path) == OK, "Декабрьский итог сохраняется в обычный слот")
			var loaded := CampaignSaveService.load_campaign(path)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
			if loaded == null:
				_expect(false, "Закрытый декабрьский итог открывается из файла")
				continue
			var snapshot := loaded.to_data()
			var loaded_round: Dictionary = loaded.facts.get("december_winter_round", {})
			var loaded_toll: Dictionary = loaded.facts.get("december_night_toll", {})
			_expect(DECEMBER.is_complete(loaded) and DECEMBER.closing_scene(loaded) == scene
				and DECEMBER.case_for(loaded, "night_toll").get("record", {}).get("choice") == "suspend_fee"
				and loaded_round.get("arrival_text") == visit_receipt.get("arrival_text")
				and int(loaded_round.get("visits_completed", 0)) == int(visit_receipt.get("visits_completed", 0))
				and loaded_toll.get("evidence") == "payer_slip" and loaded_toll.get("claim_open") == true
				and int(loaded_toll.get("refund", -1)) == 0
				and not DECEMBER.begin(loaded) and not DECEMBER.advance(loaded)
				and DECEMBER.choose(loaded, "night_toll", "suspend_fee").is_empty() and loaded.to_data() == snapshot,
				"После загрузки режим прохода и его финальная сцена не переигрываются и не списываются заново")
	_expect(scenes.size() >= 3, "Способ разбирательства меняет финальную сцену")

func _test_december_guarantors_require_unresolved_housing() -> void:
	for route: Array in [["", "", ""], ["outer_yard", "parish_hosts", ""],
		["outer_yard", "", "guarantor_rooms"], ["outer_yard", "", ""]]:
		var state := _december_ready_fixture("morning_opening", route[0], route[1], route[2])
		_expect(DECEMBER.begin(state) and DECEMBER.case_for(state, "winter_guarantors").is_empty()
			and not DECEMBER.choose(state, "winter_round", "dawn_round").is_empty() and DECEMBER.advance(state),
			"Повторное дело о северных домах ждёт второй недели")
		if route[0].is_empty() or not route[1].is_empty() or not route[2].is_empty():
			_expect(DECEMBER.case_for(state, "winter_guarantors").is_empty(),
				"Дело не дублирует решённый ночлег и не возникает без реальных северных семей")
			continue
		_expect(DECEMBER.case_for(state, "winter_guarantors").has("options"),
			"Семьи, которые дважды не дождались ответа, приносят новое предложение")
		var before := state.to_data()
		for option: Array in [["pay_keeper", 3, 0, "drying_house", "city", "municipal_keeper"],
			["fuel_for_hosts", 0, 2, "town_hosts", "city", "none"],
			["sponsor_shifts", 0, 0, "workshop_rooms", "guarantor_pass", "guild_shifts"]]:
			var branch := WorldState.from_data(before)
			branch.state_treasury = 0
			branch.resources["wood"] = 0
			branch.resources["grain"] = 0
			if int(option[1]) > 0 or int(option[2]) > 0:
				var short := branch.to_data()
				_expect(DECEMBER.choose(branch, "winter_guarantors", option[0]).is_empty() and branch.to_data() == short,
					"При нехватке ресурса семьи не теряют возможность выбрать другое устройство ночлега")
			branch.state_treasury = int(option[1])
			branch.resources["wood"] = int(option[2])
			_expect(not DECEMBER.choose(branch, "winter_guarantors", option[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and int(branch.resources["grain"]) == 0 and branch.facts.get("november_chapter") == state.facts.get("november_chapter")
				and not branch.facts.has("november_lodging_register") and not branch.facts.has("november_household_order"),
				"У декабрьского зимнего жилья свой точный расчёт без повторной оплаты или задней даты")
			var receipt: Dictionary = branch.facts.get("december_household_order", {})
			var after := branch.to_data()
			_expect(receipt.get("lodging") == option[3] and receipt.get("access") == option[4]
				and receipt.get("work") == option[5] and receipt.get("duration") == "winter"
				and not _dossier_entry(branch, "december_winter_guarantors").is_empty()
				and DECEMBER.choose(branch, "winter_guarantors", option[0]).is_empty() and branch.to_data() == after,
				"Люди получают подтверждённое жильё один раз, включая путь без расходов")
		_expect(not DECEMBER.choose(state, "night_toll", "suspend_fee").is_empty(),
			"Разбор проезда можно закрыть независимо от решения о семьях")
		var gold := state.state_treasury
		var stock := state.resources.duplicate(true)
		var rural := state.factions["rural"] as FactionState
		var disposition := rural.disposition
		_expect(DECEMBER.advance(state) and DECEMBER.is_complete(state) and not state.facts.has("december_household_order")
			and DECEMBER.case_for(state, "winter_guarantors").is_empty()
			and state.facts.get("december_chapter", {}).get("guarantors_missed", false)
			and rural.disposition == maxi(-100, disposition - 2)
			and state.state_treasury == gold and state.resources == stock,
			"Пропуск нового дела ухудшает доверие, а казна не платит за выдуманный ночлег")

func _december_checkpoint_fixture(toll: String = "suspend_fee", visited: bool = false,
		families: bool = false, lodging: String = "") -> WorldState:
	var state := _december_ready_fixture("morning_opening", "outer_yard" if families else "")
	_expect(DECEMBER.begin(state), "Проверка конца декабря начинается с пройденного ноября")
	if visited:
		_expect(not DECEMBER.visit_temple(state).is_empty(), "Записку нужно получить в разговоре с Лукой")
	_expect(not DECEMBER.choose(state, DECEMBER.FIRST_CASE, "dawn_round").is_empty() and DECEMBER.advance(state),
		"Перед разбором жителям действительно оказали помощь")
	if not lodging.is_empty():
		_expect(not DECEMBER.choose(state, "winter_guarantors", lodging).is_empty(),
			"Предыдущее решение о семьях принимают до завершения второй недели")
	_expect(not DECEMBER.choose(state, DECEMBER.SECOND_CASE, toll).is_empty() and DECEMBER.advance(state),
		"Сохранение прежней версии завершается после решения о ночной плате")
	return state

func _test_late_december_resumes_the_old_checkpoint() -> void:
	var state := _december_checkpoint_fixture("suspend_fee", true, true)
	var halfway_scene := DECEMBER.closing_scene(state)
	var path := "user://test_december_checkpoint_%d.json" % OS.get_process_id()
	_expect(CampaignSaveService.save_campaign(state, path) == OK, "Старый итог декабря записывается в обычный слот")
	var loaded := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if loaded == null:
		_expect(false, "Старый итог декабря открывается из файла")
		return
	var history := loaded.to_data()
	var december: Dictionary = history["facts"]["december_chapter"].duplicate(true)
	var gate_record := _dossier_entry(loaded, "december_night_toll")
	_expect(DECEMBER.week(loaded) == 2 and DECEMBER.is_complete(loaded) and DECEMBER.can_continue(loaded)
		and not halfway_scene.is_empty() and DECEMBER.closing_scene(loaded) == halfway_scene
		and DECEMBER.case_for(loaded, DECEMBER.THIRD_CASE).is_empty()
		and DECEMBER.case_for(loaded, DECEMBER.FINAL_CASE).is_empty()
		and not DECEMBER.advance(loaded) and loaded.to_data() == history,
		"Итог из старой версии остаётся доступен, пока игрок не начал третью неделю")
	_expect(DECEMBER.continue_month(loaded) and DECEMBER.week(loaded) == 3 and not DECEMBER.is_complete(loaded)
		and DECEMBER.date_caption(loaded) == "3-я неделя декабря"
		and DECEMBER.current_case_id(loaded) == DECEMBER.THIRD_CASE
		and DECEMBER.case_for(loaded, DECEMBER.SHELTER_CASE).has("options"),
		"Продолжение открывает актуальное происшествие у ворот и пропущенное дело о семьях")
	var continued := loaded.to_data()
	var progress: Dictionary = continued["facts"]["december_chapter"]
	_expect(progress.get("records") == december.get("records")
		and progress.get("luka_note") == december.get("luka_note")
		and progress.get("guarantors_missed") == december.get("guarantors_missed")
		and _dossier_entry(loaded, "december_night_toll") == gate_record,
		"Смена недели хранит старые решения, записку Луки и запись о пропущенной просьбе")
	continued["facts"]["december_chapter"] = december
	_expect(continued == history, "Возобновление не пересчитывает траты и никогда не переписывает факты других дел")
	var after := loaded.to_data()
	_expect(not DECEMBER.can_continue(loaded) and not DECEMBER.continue_month(loaded)
		and not DECEMBER.can_advance(loaded) and not DECEMBER.advance(loaded)
		and DECEMBER.choose(loaded, DECEMBER.FINAL_CASE, "morning_deliveries").is_empty()
		and DECEMBER.closing_scene(loaded).is_empty() and loaded.to_data() == after,
		"Продолжение нельзя открыть повторно, а дело четвёртой недели пока закрыто")

func _test_december_key_handover_preserves_the_toll_evidence() -> void:
	var contexts: Array[String] = []
	for rule: Array in [["public_hearing", true, "payer_slip", false],
		["suspend_fee", false, "neighbor_heard_lantern", true],
		["contract_escort", false, "verbal_claim", true]]:
		var state := _december_checkpoint_fixture(rule[0], rule[1])
		_expect(DECEMBER.continue_month(state), "Три решения о плате позволяют продолжить историю у ворот")
		var entry := DECEMBER.case_for(state, DECEMBER.THIRD_CASE)
		var context: String = entry.get("context", "")
		if not context.is_empty() and not contexts.has(context):
			contexts.append(context)
		var before := state.to_data()
		var old_toll: Dictionary = state.facts.get("december_night_toll", {}).duplicate(true)
		var former_dossier := _dossier_entry(state, "december_night_toll")
		for order: Array in [["extend_watch", 2, "late_service", "gate_watch"],
			["handover_at_gate", 0, "until_bell", "gate_watch"],
			["emergency_bell", 0, "emergency_only", "guardhouse_watch"]]:
			var branch := WorldState.from_data(before)
			var cost := int(order[1])
			if cost > 0:
				branch.state_treasury = cost - 1
				var short := branch.to_data()
				_expect(DECEMBER.choose(branch, DECEMBER.THIRD_CASE, order[0]).is_empty() and branch.to_data() == short,
					"Продление караула требует всей суммы и не меняет ничего при отказе")
			branch.state_treasury = cost
			var stock := branch.resources.duplicate(true)
			_expect(not DECEMBER.choose(branch, DECEMBER.THIRD_CASE, order[0]).is_empty()
				and branch.state_treasury == 0 and branch.resources == stock and DECEMBER.can_advance(branch),
				"Режим дежурства действует сразу и списывает только указанную сумму")
			var receipt: Dictionary = branch.facts.get("december_gate_handover", {})
			_expect(receipt.get("access") == order[2] and receipt.get("key_keeper") == order[3]
				and int(receipt.get("gold_spent", -1)) == cost and receipt.get("claim_open") == rule[3]
				and receipt.get("claim_evidence") == rule[2] and branch.facts.get("december_night_toll") == old_toll
				and _dossier_entry(branch, "december_night_toll") == former_dossier
				and not _dossier_entry(branch, "december_gate_handover").is_empty(),
				"График дежурства, показания и старая выплата фиксируются раздельно")
			var pending := _december_obligation(branch, "Жалоба на ночной сбор")
			_expect(pending.is_empty() == (not rule[3])
				and (rule[0] != "suspend_fee" or pending.contains("Кому отдали монету, она не видела")),
				"Выплаченная монета закрывает прежнюю просьбу, а новая свидетельница не опознаёт получателя")
			var after := branch.to_data()
			_expect(DECEMBER.choose(branch, DECEMBER.THIRD_CASE, order[0]).is_empty() and branch.to_data() == after,
				"Подписанный приказ о ключе нельзя подписать снова")
	_expect(contexts.size() == 3, "После разных решений о плате Марек объясняет, что известно по каждому делу")

func _test_december_pedestrian_gate_requires_daren_visit() -> void:
	var state := _december_checkpoint_fixture()
	var before := state.to_data()
	_expect(not DECEMBER.can_visit_barracks(state) and DECEMBER.visit_barracks(state).is_empty()
		and state.to_data() == before and DECEMBER.continue_month(state),
		"Разговор в казармах открывается только на третьей неделе")
	before = state.to_data()
	_expect(DECEMBER.can_visit_barracks(state)
		and not DECEMBER.case_for(state, DECEMBER.THIRD_CASE).get("options", {}).has("pedestrian_wicket")
		and DECEMBER.choose(state, DECEMBER.THIRD_CASE, "pedestrian_wicket").is_empty()
		and _dossier_entry(state, "december_daren_note").is_empty() and state.to_data() == before,
		"До разговора нельзя подписать приказ о калитке, подсказки ещё нет в досье")
	var detained := WorldState.from_data(before)
	var authority: Dictionary = detained.facts.get("court_authority", {})
	authority["daren"] = {"status": "detained"}
	detained.facts["court_authority"] = authority
	var detained_before := detained.to_data()
	var absent := WorldState.from_data(before)
	absent.characters.erase("daren")
	_expect(not DECEMBER.can_visit_barracks(detained) and DECEMBER.visit_barracks(detained).is_empty()
		and detained.to_data() == detained_before and not DECEMBER.can_visit_barracks(absent)
		and DECEMBER.visit_barracks(absent).is_empty(),
		"При недоступном Дарене совет получить нельзя, остаются карты дежурства")
	var note := DECEMBER.visit_barracks(state)
	_expect(not note.is_empty() and DECEMBER.daren_note(state) == note
		and _dossier_entry(state, "december_daren_note").get("text") == note
		and DECEMBER.case_for(state, DECEMBER.THIRD_CASE).get("options", {}).has("pedestrian_wicket")
		and state.state_treasury == before.get("state_treasury") and state.resources == before.get("resources"),
		"Личный разговор сохраняет подсказку и открывает бесплатный пеший проход")
	var visited := state.to_data()
	state = WorldState.from_data(visited)
	_expect(not DECEMBER.can_visit_barracks(state) and DECEMBER.visit_barracks(state).is_empty()
		and DECEMBER.daren_note(state) == note and state.to_data() == visited
		and not DECEMBER.choose(state, DECEMBER.THIRD_CASE, "pedestrian_wicket").is_empty()
		and state.facts.get("december_gate_handover", {}).get("access") == "late_foot"
		and state.state_treasury == visited.get("state_treasury"),
		"Сохранённый разговор не проигрывается второй раз, калитка открывается без оплаты")

func _test_december_shelter_records_actual_winter_addresses() -> void:
	for route: Array in [[false, ""], [true, "sponsor_shifts"], [true, ""]]:
		var state := _december_checkpoint_fixture("suspend_fee", false, route[0], route[1])
		_expect(not DECEMBER.case_for(state, DECEMBER.SHELTER_CASE).has("options") and DECEMBER.continue_month(state),
			"Сушильня закрывается только после перехода к третьей неделе")
		if not route[0] or not route[1].is_empty():
			_expect(DECEMBER.case_for(state, DECEMBER.SHELTER_CASE).is_empty(),
				"Новое дело не выдумывает семьи и не повторяет уже назначенное жильё")
			continue
		_expect(DECEMBER.case_for(state, DECEMBER.SHELTER_CASE).has("options") and not DECEMBER.can_advance(state),
			"Семьям можно помочь до решения основного дела, но это не заменяет приказ о воротах")
		var before := state.to_data()
		for option: Array in [["rent_dyers_house", 3, 0, 2], ["repair_old_guardroom", 0, 2, 2], ["keep_clinic_room", 0, 0, 1]]:
			var branch := WorldState.from_data(before)
			var gold := int(option[1])
			var wood := int(option[2])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["wood"] = maxi(0, wood - 1)
			if gold > 0 or wood > 0:
				var short := branch.to_data()
				_expect(DECEMBER.choose(branch, DECEMBER.SHELTER_CASE, option[0]).is_empty() and branch.to_data() == short,
					"При нехватке ресурса жильё ещё не записывают и ничего не списывают")
			branch.state_treasury = gold
			branch.resources["wood"] = wood
			var grain := int(branch.resources["grain"])
			_expect(not DECEMBER.choose(branch, DECEMBER.SHELTER_CASE, option[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and int(branch.resources["grain"]) == grain and not DECEMBER.can_advance(branch),
				"Каждое устройство жилья расходует только названный ресурс")
			var receipt: Dictionary = branch.facts.get("december_shelter_after_drying", {})
			var housed := int(option[3])
			_expect(receipt.get("choice") == option[0] and int(receipt.get("housed_for_winter", 0)) == housed
				and int(receipt.get("households_total", 0)) == 2
				and receipt.get("temporary_until") == ("new_year" if housed == 1 else "")
				and not branch.facts.has("december_household_order")
				and not _dossier_entry(branch, "december_shelter_after_drying").is_empty(),
				"Запись различает жильё до весны и временный ночлег, сохраняя прежний пропуск")
			var pending := _december_obligation(branch, "Ночлег семей с севера")
			_expect(pending.is_empty() if housed == 2 else pending.contains("Другую приняли до Нового года"),
				"В списке остаётся ровно та просьба о жилье, которой ещё нужно решение")
			var after := branch.to_data()
			_expect(DECEMBER.choose(branch, DECEMBER.SHELTER_CASE, option[0]).is_empty() and branch.to_data() == after,
				"Договор жилья и расходы записываются один раз")
		_expect(not DECEMBER.choose(state, DECEMBER.THIRD_CASE, "handover_at_gate").is_empty(),
			"Дежурство можно назначить независимо от просьбы о жилье")
		var treasury := state.state_treasury
		var stock := state.resources.duplicate(true)
		var rural := state.factions["rural"] as FactionState
		var disposition := rural.disposition
		_expect(DECEMBER.advance(state) and DECEMBER.week(state) == 4
			and state.facts.get("december_chapter", {}).get("shelter_missed", false)
			and not state.facts.has("december_shelter_after_drying") and rural.disposition < disposition
			and _december_obligation(state, "Ночлег семей с севера").contains("Сушильня теперь работает по ночам")
			and state.state_treasury == treasury and state.resources == stock,
			"При пропуске жилья открывается последняя неделя с ухудшением доверия и без выдуманной оплаты")
		var after := state.to_data()
		_expect(not DECEMBER.advance(state) and DECEMBER.choose(state, DECEMBER.SHELTER_CASE, "keep_clinic_room").is_empty()
			and state.to_data() == after,
			"Пропуск закрывает прошение и не применяет санкцию повторно")

func _test_december_reserve_depends_on_gate_access_and_closes_once() -> void:
	var endings: Array[String] = []
	for route: Array in [["extend_watch", "late_service", 2], ["handover_at_gate", "until_bell", 3],
		["emergency_bell", "emergency_only", 3], ["pedestrian_wicket", "late_foot", 3]]:
		var state := _december_checkpoint_fixture("suspend_fee")
		_expect(DECEMBER.continue_month(state), "Проверка зимнего запаса начинает третью неделю")
		if route[0] == "pedestrian_wicket":
			_expect(not DECEMBER.visit_barracks(state).is_empty(), "Пеший проход требует состоявшегося разговора")
		_expect(not DECEMBER.choose(state, DECEMBER.THIRD_CASE, route[0]).is_empty()
			and DECEMBER.advance(state) and DECEMBER.week(state) == DECEMBER.FINAL_WEEK,
			"Размещение зимнего запаса открывается после фактического решения о ночном карауле")
		var before := state.to_data()
		var gate_record: Dictionary = state.facts.get("december_gate_handover", {}).duplicate(true)
		var winter_round: Dictionary = state.facts.get("december_winter_round", {}).duplicate(true)
		var toll: Dictionary = state.facts.get("december_night_toll", {}).duplicate(true)
		for order: Array in [["rent_storehouse", route[2], 0, "relief_and_baker"],
			["parish_reserve", 0, 3, "relief_only"], ["morning_deliveries", 0, 0, "daylight_deliveries"]]:
			var branch := WorldState.from_data(before)
			var gold := int(order[1])
			var grain := int(order[2])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["grain"] = maxi(0, grain - 1)
			if gold > 0 or grain > 0:
				var short := branch.to_data()
				_expect(DECEMBER.choose(branch, DECEMBER.FINAL_CASE, order[0]).is_empty() and branch.to_data() == short,
					"Зимний запас нельзя утвердить при недостаче объявленных денег или зерна")
			branch.state_treasury = gold
			branch.resources["grain"] = grain
			var wood := int(branch.resources["wood"])
			_expect(not DECEMBER.choose(branch, DECEMBER.FINAL_CASE, order[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["grain"]) == 0
				and int(branch.resources["wood"]) == wood and DECEMBER.can_advance(branch)
				and DECEMBER.closing_scene(branch).is_empty(),
				"Зимний запас списывает точную цену после выбора, а сцена ждёт окончания недели")
			var receipt: Dictionary = branch.facts.get("december_winter_reserve", {})
			_expect(receipt.get("choice") == order[0] and receipt.get("gate_access") == route[1]
				and receipt.get("supply_access") == order[3] and receipt.get("through") == "first_january_week"
				and branch.facts.get("december_gate_handover") == gate_record
				and branch.facts.get("december_winter_round") == winter_round
				and branch.facts.get("december_night_toll") == toll
				and _december_obligation(branch, "Снабжение другого берега").contains("конца первой недели января")
				and not _dossier_entry(branch, "december_winter_reserve").is_empty(),
				"Январский запас хранит условия осмысленного выбора, не изменяя прошлые записи")
			if order[0] == "parish_reserve" and route[1] == "until_bell":
				var path := "user://test_december_reserve_%d.json" % OS.get_process_id()
				_expect(CampaignSaveService.save_campaign(branch, path) == OK,
					"Подписанное последнее распоряжение сохраняется до подведения итогов")
				var loaded := CampaignSaveService.load_campaign(path)
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
				if loaded == null:
					_expect(false, "Загрузка в конце декабря открывает незавершённую неделю")
					continue
				branch = loaded
				_expect(DECEMBER.week(branch) == DECEMBER.FINAL_WEEK and DECEMBER.can_advance(branch)
					and DECEMBER.closing_scene(branch).is_empty() and branch.state_treasury == 0
					and int(branch.resources["grain"]) == 0
					and branch.facts.get("december_winter_reserve") == JSON.parse_string(JSON.stringify(receipt)),
					"Загрузка не списывает ресурсы повторно и хранит подготовленный запас")
			_expect(DECEMBER.advance(branch) and DECEMBER.is_complete(branch) and DECEMBER.week(branch) == 4,
				"После последнего распоряжения конец декабря достигается обычным ходом")
			var scene := DECEMBER.closing_scene(branch)
			if not scene.is_empty() and not endings.has(scene):
				endings.append(scene)
			var after := branch.to_data()
			var restored := WorldState.from_data(after)
			_expect(not scene.is_empty() and DECEMBER.closing_scene(restored) == scene
				and not DECEMBER.can_continue(restored) and not DECEMBER.continue_month(restored)
				and not DECEMBER.can_advance(restored) and not DECEMBER.advance(restored)
				and DECEMBER.choose(restored, DECEMBER.FINAL_CASE, order[0]).is_empty()
				and restored.to_data() == after,
				"Эпилог переживает загрузку, не открывает пройденные дела и не берёт оплату снова")
	_expect(endings.size() >= 3, "Три способа обеспечить жителей дают разные наблюдаемые развязки месяца")

func _december_obligation(state: WorldState, title: String) -> String:
	for entry: Dictionary in CHAPTER_OBLIGATIONS.entries(state):
		if entry.get("title") == title:
			return str(entry.get("text", ""))
	return ""

func _december_fourth_week_fixture(toll: String = "suspend_fee", gate: String = "handover_at_gate",
		reserve: String = "morning_deliveries", housing: String = "") -> WorldState:
	var guarantors := "sponsor_shifts" if housing == "december_guarantors" else ""
	var state := _december_checkpoint_fixture(toll, true, not housing.is_empty(), guarantors)
	_expect(DECEMBER.continue_month(state), "Перед январём нужно пройти третью неделю декабря")
	if gate == "pedestrian_wicket":
		_expect(not DECEMBER.visit_barracks(state).is_empty(), "Позднюю калитку открывает настоящий разговор с Дареном")
	_expect(not DECEMBER.choose(state, DECEMBER.THIRD_CASE, gate).is_empty(),
		"Январская развязка зависит от настоящего распоряжения о воротах")
	if housing in ["keep_clinic_room", "repair_old_guardroom"]:
		_expect(not DECEMBER.choose(state, DECEMBER.SHELTER_CASE, housing).is_empty(),
			"Декабрьский срок жилья появляется после фактического решения")
	_expect(DECEMBER.advance(state) and not DECEMBER.choose(state, DECEMBER.FINAL_CASE, reserve).is_empty(),
		"Январский запас возникает после подписанного декабрьского распоряжения")
	return state

func _january_fixture(toll: String = "suspend_fee", gate: String = "handover_at_gate",
		reserve: String = "morning_deliveries", housing: String = "") -> WorldState:
	var state := _december_fourth_week_fixture(toll, gate, reserve, housing)
	_expect(DECEMBER.advance(state) and JANUARY.begin(state), "Январь начинается после сформированного итога декабря")
	return state

func _test_january_requires_a_completed_december_save() -> void:
	var state := _december_fourth_week_fixture()
	var before := state.to_data()
	_expect(not JANUARY.can_begin(state) and not JANUARY.begin(state) and JANUARY.entries(state).is_empty()
		and JANUARY.choose(state, JANUARY.FIRST_CASE, "hand_carry_flour").is_empty() and not JANUARY.advance(state)
		and state.to_data() == before,
		"Подписанного зимнего запаса недостаточно, пока игрок не подвёл итоги декабря")
	_expect(DECEMBER.advance(state) and DECEMBER.is_complete(state), "Итог из старой версии создаётся обычным ходом")
	var path := "user://test_january_december_%d.json" % OS.get_process_id()
	_expect(CampaignSaveService.save_campaign(state, path) == OK, "Декабрьский итог сохраняется в обычный слот")
	var loaded := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if loaded == null:
		_expect(false, "Старый декабрьский итог должен открыться с диска")
		return
	var legacy := loaded.to_data()
	var coda := DECEMBER.closing_scene(loaded)
	_expect(JANUARY.can_begin(loaded) and JANUARY.begin(loaded) and JANUARY.week(loaded) == 1
		and JANUARY.is_started(loaded) and not JANUARY.is_complete(loaded)
		and JANUARY.current_case_id(loaded) == JANUARY.FIRST_CASE
		and JANUARY.case_for(loaded, JANUARY.FIRST_CASE).has("options")
		and JANUARY.case_for(loaded, JANUARY.FINAL_CASE).is_empty()
		and not JANUARY.can_advance(loaded) and DECEMBER.closing_scene(loaded) == coda,
		"В старом сохранении открывается первая неделя, а прежний итог остаётся доступен")
	var started := loaded.to_data()
	var former := started.duplicate(true)
	(former["facts"] as Dictionary).erase("january_chapter")
	_expect(former == legacy and not JANUARY.begin(loaded) and not JANUARY.advance(loaded) and loaded.to_data() == started,
		"Переход не дублирует месяц, не переписывает факты и не списывает прошлые расходы")

func _test_january_supply_confirms_real_delivery_once() -> void:
	var contexts: Array[String] = []
	for route: Array in [
		["rent_storehouse", "extend_watch", "relief_and_baker", 2, 1, 2],
		["parish_reserve", "pedestrian_wicket", "relief_only", 3, 0, 2],
		["morning_deliveries", "emergency_bell", "daylight_deliveries", 3, 0, 1],
		["morning_deliveries", "pedestrian_wicket", "daylight_deliveries", 3, 0, 2]
	]:
		var state := _january_fixture("public_hearing", route[1], route[0])
		var first := JANUARY.case_for(state, JANUARY.FIRST_CASE)
		var context := str(first.get("context", ""))
		if not context.is_empty() and not contexts.has(context):
			contexts.append(context)
		var base := state.to_data()
		var reserve: Dictionary = state.facts["december_winter_reserve"].duplicate(true)
		for order: Array in [
			["clear_ascent", route[3], 0, 2, 3],
			["parish_carriers", 0, 3, route[4], 3],
			["hand_carry_flour", 0, 0, 1, route[5]]
		]:
			var branch := WorldState.from_data(base)
			var gold := int(order[1])
			var grain := int(order[2])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["grain"] = maxi(0, grain - 1)
			if gold > 0 or grain > 0:
				var short := branch.to_data()
				_expect(JANUARY.choose(branch, JANUARY.FIRST_CASE, order[0]).is_empty() and branch.to_data() == short,
					"Январскую помощь нельзя оплатить при недостаче денег или зерна")
			branch.state_treasury = gold
			branch.resources["grain"] = grain
			var order_before := branch.public_order
			var health_before := branch.public_health
			var signed := JANUARY.choose(branch, JANUARY.FIRST_CASE, order[0])
			var receipt: Dictionary = branch.facts.get(JANUARY_SUPPLY.FACT, {})
			_expect(not signed.is_empty() and not receipt.get("finished", true)
				and int(receipt.get("bakeries_supplied", -1)) == 0 and int(receipt.get("households_supplied", -1)) == 0
				and receipt.get("december_supply") == route[2] and branch.state_treasury == 0
				and int(branch.resources["grain"]) == 0 and branch.public_order == order_before
				and branch.public_health == health_before and JANUARY.can_advance(branch)
				and JANUARY_SUPPLY.arrival(branch).is_empty()
				and _dossier_entry(branch, "january_supply_receipt").is_empty()
				and not _december_obligation(branch, "Снабжение другого берега").is_empty()
				and JANUARY.case_for(branch, JANUARY.FINAL_CASE).is_empty(),
				"Указ оплачивается сразу, но исполнение и его следствия ещё не подтверждены")
			_expect(JANUARY.advance(branch) and JANUARY.week(branch) == 2 and not JANUARY.can_advance(branch)
				and receipt.get("finished", false) and int(receipt.get("bakeries_supplied", -1)) == int(order[3])
				and int(receipt.get("households_supplied", -1)) == int(order[4])
				and _dossier_entry(branch, "january_supply_receipt").get("text") == JANUARY_SUPPLY.arrival(branch)
				and not JANUARY_SUPPLY.arrival(branch).is_empty() and branch.facts["december_winter_reserve"] == reserve
				and _december_obligation(branch, "Снабжение другого берега").is_empty()
				and JANUARY.case_for(branch, JANUARY.FINAL_CASE).has("options"),
				"В начале второй недели известны доставленные продукты и работа пекарен по фактическому маршруту")
			var after := branch.to_data()
			JANUARY_SUPPLY.finish(branch)
			_expect(not JANUARY.advance(branch) and JANUARY.choose(branch, JANUARY.FIRST_CASE, order[0]).is_empty()
				and branch.to_data() == after,
				"Подтверждённая доставка не выдаётся снова даже при повторном исполнении")
	_expect(contexts.size() >= 3, "Три декабрьских распоряжения дают разные причины январских перебоев")

func _test_january_toll_updates_the_current_claim_only() -> void:
	for route: Array in [["public_hearing", false, ""], ["suspend_fee", true, "neighbor_heard_lantern"],
		["contract_escort", true, "payer_slip"]]:
		var state := _january_fixture(route[0])
		var entry := JANUARY.case_for(state, JANUARY.TOLL_CASE)
		if not route[1]:
			_expect(entry.is_empty() and not JANUARY_TOLL.pending(state),
				"Жалоба с уже возвращённой монетой не заводится во второй раз")
			continue
		var options: Dictionary = entry.get("options", {})
		_expect(options.has("check_watch_book") and options.has("treasury_refund")
			and options.has("carriers_refund") == (route[0] == "contract_escort"),
			"Возчики предлагают оплату только там, где действительно нанимали проводников")
		for choice_id: String in options:
			var branch := WorldState.from_data(state.to_data())
			var old_hearing: Dictionary = branch.facts["december_night_toll"].duplicate(true)
			var old_gate: Dictionary = branch.facts["december_gate_handover"].duplicate(true)
			branch.state_treasury = 0
			var is_cash := choice_id == "treasury_refund"
			if is_cash:
				var short := branch.to_data()
				_expect(JANUARY.choose(branch, JANUARY.TOLL_CASE, choice_id).is_empty() and branch.to_data() == short,
					"Из пустой казны нельзя вернуть монету")
				branch.state_treasury = 1
			var closed := choice_id != "check_watch_book"
			var source: String = {"treasury_refund": "treasury", "carriers_refund": "carriers"}.get(choice_id, "")
			var outcome := JANUARY.choose(branch, JANUARY.TOLL_CASE, choice_id)
			var current: Dictionary = branch.facts.get(JANUARY_TOLL.FACT, {})
			_expect(not outcome.is_empty() and branch.state_treasury == 0 and current.get("claim_open") == (not closed)
				and int(current.get("refund", -1)) == int(closed) and current.get("refund_source") == source
				and current.get("finding") == "recipient_unidentified" and current.get("prior_evidence") == route[2]
				and current.get("evidence") == (route[2] if closed else "watch_stock_no_entry")
				and branch.facts["december_night_toll"] == old_hearing and branch.facts["december_gate_handover"] == old_gate
				and not _dossier_entry(branch, JANUARY_TOLL.FACT).is_empty()
				and _december_obligation(branch, "Жалоба на ночной сбор").is_empty() == closed,
				"Уточнение меняет состояние жалобы без выдуманного виновного и без исправления прежней записи")
			var after := branch.to_data()
			_expect(JANUARY.choose(branch, JANUARY.TOLL_CASE, choice_id).is_empty() and branch.to_data() == after,
				"Решение по монете невозможно повторить или списать повторно")
		_expect(not JANUARY.choose(state, JANUARY.FIRST_CASE, "hand_carry_flour").is_empty()
			and JANUARY.advance(state) and state.facts.get("january_chapter", {}).get("toll_missed", false)
			and not state.facts.has(JANUARY_TOLL.FACT) and JANUARY.case_for(state, JANUARY.TOLL_CASE).is_empty(),
			"Пропуск оставляет жалобу открытой, но не рисует подтверждённое расследование")

func _test_january_housing_depends_on_the_old_addresses() -> void:
	for route: Array in [["", 0], ["december_guarantors", 0], ["repair_old_guardroom", 0],
		["keep_clinic_room", 1], ["missed", 2]]:
		var state := _january_fixture("public_hearing", "handover_at_gate", "morning_deliveries", route[0])
		_expect(JANUARY.case_for(state, JANUARY.SHELTER_CASE).is_empty()
			and not JANUARY.choose(state, JANUARY.FIRST_CASE, "hand_carry_flour").is_empty()
			and JANUARY.advance(state),
			"Проверка январского ночлега открывается после первой недели")
		var entry := JANUARY.case_for(state, JANUARY.SHELTER_CASE)
		var needed := int(route[1])
		_expect(JANUARY_SHELTER.remaining_households(state) == needed and entry.is_empty() == (needed == 0),
			"Январь различает отсутствие старой просьбы, постоянный адрес, истёкший временный срок и две пропущенные семьи")
		if needed == 0:
			continue
		var former: Dictionary = state.facts.get("december_shelter_after_drying", {}).duplicate(true)
		for choice: Array in [["heating_allowance", 2 * needed, 0, false], ["use_market_quarters", 0, 0, false],
			["refit_watch_room", 0, 1, true]]:
			var branch := WorldState.from_data(state.to_data())
			var gold := int(choice[1])
			var wood := int(choice[2])
			var borrowed := bool(choice[3])
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["wood"] = maxi(0, wood - 1)
			if gold > 0 or wood > 0:
				var short := branch.to_data()
				_expect(JANUARY.choose(branch, JANUARY.SHELTER_CASE, choice[0]).is_empty() and branch.to_data() == short,
					"Ночлег не оформляется при нехватке объявленных денег или дерева")
			branch.state_treasury = gold
			branch.resources["wood"] = wood
			var outcome := JANUARY.choose(branch, JANUARY.SHELTER_CASE, choice[0])
			var receipt: Dictionary = branch.facts.get(JANUARY_SHELTER.FACT, {})
			_expect(not outcome.is_empty() and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and int(receipt.get("households_in_need", -1)) == needed
				and int(receipt.get("housed_for_winter", -1)) == (2 - needed if borrowed else 2)
				and int(receipt.get("temporary_households", -1)) == (needed if borrowed else 0)
				and receipt.get("temporary_until") == ("third_january_week" if borrowed else "")
				and receipt.get("open") == borrowed and branch.facts.get("december_shelter_after_drying", {}) == former
				and not _dossier_entry(branch, JANUARY_SHELTER.FACT).is_empty()
				and _december_obligation(branch, "Ночлег семей с севера").is_empty() == (not borrowed),
				"Только устойчивый адрес закрывает обязанность, а временная комната сохраняет срок и число семей")
		_expect(not JANUARY.choose(state, JANUARY.FINAL_CASE, "guild_credit").is_empty() and JANUARY.advance(state)
			and state.facts.get("january_chapter", {}).get("shelter_missed", false)
			and not state.facts.has(JANUARY_SHELTER.FACT)
			and not _december_obligation(state, "Ночлег семей с севера").is_empty(),
			"Пропущенный январский ночлег оставляет реальную невыполненную обязанность")

func _test_january_bread_follows_supply_and_survives_reload() -> void:
	var endings: Array[String] = []
	for supply: Array in [["parish_carriers", 0], ["hand_carry_flour", 1], ["clear_ascent", 2]]:
		var state := _january_fixture("public_hearing")
		_expect(not JANUARY.choose(state, JANUARY.FIRST_CASE, supply[0]).is_empty() and JANUARY.advance(state),
			"Условия участия пекарей зависят от подтверждённой январской доставки")
		for choice: Array in [["buy_family_bread", 2, 0, 3], ["exchange_for_firewood", 0, 2, 3],
			["guild_credit", 0, 0, 1 + int(supply[1])]]:
			var branch := WorldState.from_data(state.to_data())
			var gold := int(choice[1])
			var wood := int(choice[2])
			var credit: bool = choice[0] == "guild_credit"
			var actual: Dictionary = branch.facts[JANUARY_SUPPLY.FACT].duplicate(true)
			branch.state_treasury = maxi(0, gold - 1)
			branch.resources["wood"] = maxi(0, wood - 1)
			if gold > 0 or wood > 0:
				var short := branch.to_data()
				_expect(JANUARY.choose(branch, JANUARY.FINAL_CASE, choice[0]).is_empty() and branch.to_data() == short,
					"Договор с пекарями нельзя оплатить при заявленной недостаче")
			branch.state_treasury = gold
			branch.resources["wood"] = wood
			var signed := JANUARY.choose(branch, JANUARY.FINAL_CASE, choice[0])
			var agreement: Dictionary = branch.facts.get(JANUARY_BAKERY.FACT, {})
			_expect(not signed.is_empty() and branch.state_treasury == 0 and int(branch.resources["wood"]) == 0
				and int(agreement.get("bakeries_supplied", -1)) == int(supply[1])
				and int(agreement.get("families_served", -1)) == int(choice[3])
				and int(agreement.get("families_total", -1)) == 3
				and int(agreement.get("bread_credit_families", -1)) == (int(choice[3]) if credit else 0)
				and agreement.get("credit_due") == ("third_january_week_monday" if credit else "")
				and branch.facts[JANUARY_SUPPLY.FACT] == actual and JANUARY.closing_scene(branch).is_empty()
				and not _dossier_entry(branch, JANUARY_BAKERY.FACT).is_empty(),
				"Раздача хлеба и срок долга соответствуют выбранной договорённости и числу пекарен")
			_expect(JANUARY.advance(branch) and JANUARY.is_complete(branch),
				"Вторая неделя завершается после решения по хлебу")
			var coda := JANUARY.closing_scene(branch)
			if not coda.is_empty() and not endings.has(coda):
				endings.append(coda)
			if credit and int(supply[1]) == 1:
				var path := "user://test_january_finale_%d.json" % OS.get_process_id()
				_expect(CampaignSaveService.save_campaign(branch, path) == OK, "Готовый итог января записывается на диск")
				var loaded := CampaignSaveService.load_campaign(path)
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
				if loaded == null:
					_expect(false, "Сохранённый итог января должен открыться с диска")
					continue
				branch = loaded
			var after := branch.to_data()
			_expect(not coda.is_empty() and JANUARY.closing_scene(branch) == coda
				and not JANUARY.begin(branch) and not JANUARY.advance(branch)
				and JANUARY.choose(branch, JANUARY.FINAL_CASE, choice[0]).is_empty()
				and branch.to_data() == after,
				"Готовая сцена переживает загрузку без повторной оплаты или сброса")
	_expect(endings.size() >= 3, "Каждый вид соглашения даёт наблюдаемую развязку вместо одной общей сцены")

func _january_midmonth_fixture(supply: String = "hand_carry_flour", bread: String = "guild_credit",
		housing: String = "", shelter: String = "") -> WorldState:
	var state := _january_fixture("public_hearing", "handover_at_gate", "morning_deliveries", housing)
	_expect(not JANUARY.choose(state, JANUARY.FIRST_CASE, supply).is_empty() and JANUARY.advance(state),
		"К середине января должна быть подтверждена прежняя доставка")
	if not shelter.is_empty():
		_expect(not JANUARY.choose(state, JANUARY.SHELTER_CASE, shelter).is_empty(),
			"Прежний январский ночлег должен следовать настоящему решению")
	_expect(not JANUARY.choose(state, JANUARY.FINAL_CASE, bread).is_empty() and not JANUARY.can_continue(state)
		and JANUARY.advance(state), "Прежний январский итог появляется после закрытия второй недели")
	return state

func _reload_late_january(state: WorldState, checkpoint: String) -> WorldState:
	var path := "user://test_late_january_%s_%d.json" % [checkpoint, OS.get_process_id()]
	_expect(CampaignSaveService.save_campaign(state, path) == OK, "Январский слот должен записываться в обычный файл")
	var restored := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_expect(restored != null, "Январский слот должен открываться после записи")
	return restored

func _test_late_january_continues_the_old_checkpoint() -> void:
	var state := _january_midmonth_fixture("clear_ascent", "guild_credit", "keep_clinic_room", "refit_watch_room")
	var old_ending := JANUARY.closing_scene(state)
	state = _reload_late_january(state, "week_two")
	if state == null:
		return
	var historical := state.to_data()
	var chapter: Dictionary = historical["facts"][JANUARY.FACT].duplicate(true)
	var old_dossier := _dossier_entry(state, JANUARY_BAKERY.FACT)
	_expect(JANUARY.week(state) == 2 and JANUARY.is_complete(state) and JANUARY.can_continue(state)
		and not old_ending.is_empty() and JANUARY.closing_scene(state) == old_ending and not JANUARY.advance(state)
		and JANUARY.case_for(state, JANUARY.THIRD_CASE).is_empty() and state.to_data() == historical,
		"Старый итог второй недели сначала открывается без перехода и без пересчёта истории")
	_expect(JANUARY.continue_month(state) and JANUARY.week(state) == 3 and not JANUARY.is_complete(state)
		and JANUARY.date_caption(state) == "3-я неделя января" and JANUARY.year(state) == 1249
		and state.calendar.year == 1248 and JANUARY.current_case_id(state) == JANUARY.THIRD_CASE
		and JANUARY.case_for(state, JANUARY.THIRD_CASE).has("options") and JANUARY.closing_scene(state).is_empty(),
		"Продолжение открывает актуальное происшествие у пристани и сохраняет календарь прежнего года")
	var after := state.to_data()
	var progress: Dictionary = after["facts"][JANUARY.FACT]
	_expect(progress.get("records") == chapter.get("records") and _dossier_entry(state, JANUARY_BAKERY.FACT) == old_dossier,
		"Прежние распоряжения и запись о хлебе доступны после перехода")
	after["facts"][JANUARY.FACT] = chapter
	_expect(after == historical, "Открытие третьей недели не стирает прежние факты и ничего не списывает")
	var active := state.to_data()
	_expect(not JANUARY.can_continue(state) and not JANUARY.continue_month(state) and not JANUARY.can_advance(state)
		and not JANUARY.advance(state) and JANUARY.case_for(state, JANUARY.LAST_CASE).is_empty()
		and JANUARY.case_for(state, JANUARY.LATE_SHELTER_CASE).is_empty() and state.to_data() == active,
		"Переход не дублируется, и дела четвёртой недели пока закрыты")

func _test_january_miron_visit_unlocks_the_market_offer() -> void:
	var state := _january_midmonth_fixture()
	_expect(not JANUARY.can_visit_market(state) and JANUARY.visit_market(state).is_empty()
		and JANUARY.continue_month(state), "Встреча на рынке открывается только на третьей неделе")
	var before := state.to_data()
	_expect(JANUARY.can_visit_market(state) and JANUARY.miron_note(state).is_empty()
		and not JANUARY.case_for(state, JANUARY.THIRD_CASE).get("options", {}).has("market_double_shift")
		and JANUARY.choose(state, JANUARY.THIRD_CASE, "market_double_shift").is_empty()
		and _dossier_entry(state, "january_miron_note").is_empty() and state.to_data() == before,
		"Предложение Мирона и его записка требуют состоявшегося разговора")
	var detained := WorldState.from_data(before)
	var authority: Dictionary = detained.facts.get("court_authority", {})
	authority["miron"] = {"status": "detained"}
	detained.facts["court_authority"] = authority
	var absent := WorldState.from_data(before)
	absent.characters.erase("miron")
	_expect(not JANUARY.can_visit_market(detained) and JANUARY.visit_market(detained).is_empty()
		and not JANUARY.can_visit_market(absent) and JANUARY.visit_market(absent).is_empty(),
		"Рынок не подставляет отсутствующего или задержанного Мирона в разговор")
	var note := JANUARY.visit_market(state)
	_expect(not note.is_empty() and JANUARY.miron_note(state) == note
		and _dossier_entry(state, "january_miron_note").get("text") == note
		and JANUARY.case_for(state, JANUARY.THIRD_CASE).get("options", {}).has("market_double_shift")
		and state.state_treasury == before.get("state_treasury") and state.resources == before.get("resources"),
		"Встреча сохраняет услышанное и даёт новый выбор без расхода припасов")
	state = _reload_late_january(state, "miron")
	if state == null:
		return
	var resources := state.resources.duplicate(true)
	var gold := state.state_treasury
	_expect(not JANUARY.can_visit_market(state) and JANUARY.visit_market(state).is_empty()
		and JANUARY.miron_note(state) == note and not JANUARY.choose(state, JANUARY.THIRD_CASE, "market_double_shift").is_empty()
		and state.state_treasury == gold and state.resources == resources,
		"Сохранённое предложение остаётся доступным без повторной встречи и расхода ресурсов")

func _test_january_wages_confirm_the_actual_bread_repayment() -> void:
	for route: Array in [["parish_carriers", "exchange_for_firewood", 0], ["parish_carriers", "guild_credit", 1],
		["hand_carry_flour", "guild_credit", 2], ["clear_ascent", "guild_credit", 3]]:
		var base := _january_midmonth_fixture(route[0], route[1])
		_expect(JANUARY.continue_month(base), "Разбор расчёта начинается только после подписанного договора о хлебе")
		for order: Array in [["treasury_advance", 3, 0, 3, 3], ["trade_wharf_fodder", 0, 2, 2, 2],
			["one_paid_shift", 0, 0, 1, 0], ["market_double_shift", 0, 0, 2, 0]]:
			var state := WorldState.from_data(base.to_data())
			var credit := int(route[2])
			var gold := int(order[1])
			var grain := int(order[2])
			var first_payments := int(order[3])
			var wage_advances := int(order[4])
			var pledged_bread: Variant = JSON.parse_string(JSON.stringify(state.facts[JANUARY_BAKERY.FACT]))
			if order[0] == "market_double_shift":
				_expect(not JANUARY.visit_market(state).is_empty(), "Работа на рыночной разгрузке возможна после разговора")
			if gold > 0 or grain > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["grain"] = maxi(0, grain - 1)
				var short := state.to_data()
				_expect(JANUARY.choose(state, JANUARY.THIRD_CASE, order[0]).is_empty() and state.to_data() == short,
					"При нехватке объявленного аванса или зерна не меняется ни казна, ни список выплат")
			state.state_treasury = gold
			state.resources["grain"] = grain
			var outcome := JANUARY.choose(state, JANUARY.THIRD_CASE, order[0])
			var planned: Dictionary = state.facts.get(JANUARY_PAYDAY.FACT, {})
			_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["grain"]) == 0
				and JANUARY.can_advance(state) and not planned.get("finished", true)
				and int(planned.get("wage_families_paid", -1)) == 0 and int(planned.get("bread_remaining", -1)) == credit
				and JANUARY_PAYDAY.arrival(state).is_empty() and _dossier_entry(state, "january_payday_receipt").is_empty()
				and _december_obligation(state, "Расчёт за хлеб").is_empty() == (credit == 0)
				and JANUARY.case_for(state, JANUARY.LAST_CASE).is_empty(),
				"Подписанный аванс не считается выданным заранее и не закрывает старый хлебный долг")
			if credit == 3 and order[0] == "one_paid_shift":
				state = _reload_late_january(state, "payday_order")
				if state == null:
					continue
				_expect(JANUARY.week(state) == 3 and JANUARY.can_advance(state) and state.state_treasury == 0
					and JANUARY_PAYDAY.arrival(state).is_empty(), "Подписанный приказ переживает загрузку до расчёта")
			var bread_repaid := mini(first_payments, credit)
			var guarantor := int(order[0] == "one_paid_shift" and credit > bread_repaid)
			var bread_remaining := credit - bread_repaid - guarantor
			var wages_left := 3 - wage_advances
			_expect(JANUARY.advance(state) and JANUARY.week(state) == JANUARY.FINAL_WEEK
				and JANUARY.current_case_id(state) == JANUARY.LAST_CASE and not JANUARY.can_advance(state),
				"Подтверждённый расчёт открывает четвёртую неделю и её основное дело")
			var receipt: Dictionary = state.facts.get(JANUARY_PAYDAY.FACT, {})
			var report := JANUARY_PAYDAY.arrival(state)
			_expect(receipt.get("finished", false) and int(receipt.get("wage_families_paid", -1)) == first_payments
				and int(receipt.get("wage_advances_paid", -1)) == wage_advances
				and int(receipt.get("wage_families_still_owed", -1)) == wages_left
				and int(receipt.get("bread_repaid", -1)) == bread_repaid
				and int(receipt.get("bread_guarantor_paid", -1)) == guarantor
				and int(receipt.get("bread_remaining", -1)) == bread_remaining
				and receipt.get("bread_due") == ("fourth_january_week_wednesday" if bread_remaining > 0 else "")
				and receipt.get("wages_due") == ("fourth_january_week_wednesday" if wages_left > 0 else "")
				and JSON.parse_string(JSON.stringify(state.facts[JANUARY_BAKERY.FACT])) == pledged_bread,
				"Расчёт %s при долге за хлеб у %d семей должен менять только соответствующие долги" % [order[0], credit])
			_expect(not report.is_empty() and JANUARY.payday_arrival(state) == report
				and _dossier_entry(state, "january_payday_receipt").get("text") == report
				and _december_obligation(state, "Расчёт на пристани").is_empty() == (wages_left == 0)
				and _december_obligation(state, "Расчёт за хлеб").is_empty() == (bread_remaining == 0),
				"Текущие долги берутся из подтверждённого отчёта, а не из обещания предыдущей недели")
			var final := state.to_data()
			JANUARY_PAYDAY.finish(state)
			_expect(not JANUARY.advance(state) and JANUARY.choose(state, JANUARY.THIRD_CASE, order[0]).is_empty()
				and state.to_data() == final, "Выплаты, реакции и погашение долга нельзя применить повторно")

func _january_last_week_fixture(housing: String = "", shelter: String = "",
		payday: String = "one_paid_shift") -> WorldState:
	var state := _january_midmonth_fixture("clear_ascent", "guild_credit", housing, shelter)
	_expect(JANUARY.continue_month(state) and JANUARY.case_for(state, JANUARY.LATE_SHELTER_CASE).is_empty()
		and not JANUARY.choose(state, JANUARY.THIRD_CASE, payday).is_empty() and JANUARY.advance(state),
		"Повторное дело о ночлеге и порядок у причала ждут фактического расчёта третьей недели")
	return state

func _test_january_housing_return_preserves_prior_addresses() -> void:
	for route: Array in [["", "", 0], ["keep_clinic_room", "use_market_quarters", 0],
		["keep_clinic_room", "refit_watch_room", 1], ["missed", "refit_watch_room", 2], ["missed", "", 2]]:
		var state := _january_last_week_fixture(route[0], route[1])
		var need := int(route[2])
		_expect(JANUARY_LATE_SHELTER.remaining_households(state) == need
			and JANUARY.case_for(state, JANUARY.LATE_SHELTER_CASE).is_empty() == (need == 0),
			"Дело появляется для одной или двух семей только при истёкшем ночлеге или пропущенной просьбе")
		if need == 0:
			continue
		var former := JSON.stringify(state.facts.get(JANUARY_SHELTER.FACT, {}))
		for order: Array in [["rent_ropeyard_rooms", 1 + need, 0, need, ""],
			["workshop_market_place", 0, 0, need, "covered_february_stall"], ["parish_host_room", 0, 1, 1, ""]]:
			var copy := WorldState.from_data(state.to_data())
			var gold := int(order[1])
			var grain := int(order[2])
			var housed := int(order[3])
			if gold > 0 or grain > 0:
				copy.state_treasury = maxi(0, gold - 1)
				copy.resources["grain"] = maxi(0, grain - 1)
				var short := copy.to_data()
				_expect(JANUARY.choose(copy, JANUARY.LATE_SHELTER_CASE, order[0]).is_empty()
					and copy.to_data() == short, "Без денег или зерна новый адрес записать нельзя")
			copy.state_treasury = gold
			copy.resources["grain"] = grain
			var outcome := JANUARY.choose(copy, JANUARY.LATE_SHELTER_CASE, order[0])
			var receipt: Dictionary = copy.facts.get(JANUARY_LATE_SHELTER.FACT, {})
			_expect(not outcome.is_empty() and copy.state_treasury == 0 and int(copy.resources["grain"]) == 0
				and int(receipt.get("households_in_need", -1)) == need and int(receipt.get("newly_housed", -1)) == housed
				and int(receipt.get("housed_for_winter", -1)) == 2 - need + housed
				and int(receipt.get("remaining_households", -1)) == need - housed
				and receipt.get("open") == (need > housed) and receipt.get("concession") == order[4]
				and JSON.stringify(copy.facts.get(JANUARY_SHELTER.FACT, {})) == former
				and not _dossier_entry(copy, JANUARY_LATE_SHELTER.FACT).is_empty() and not JANUARY.can_advance(copy),
				"Новый адрес учитывает прежде устроенные семьи и оставляет неподтверждённое жильё открытым")
			_expect(_december_obligation(copy, "Ночлег семей с севера").is_empty() == (need == housed)
				and _december_obligation(copy, "Место на февральском торге").is_empty() == (order[4] == ""),
				"Общий список отмечает реальное жильё и отдельное обещание места на торге")
			var after := copy.to_data()
			_expect(JANUARY.choose(copy, JANUARY.LATE_SHELTER_CASE, order[0]).is_empty() and copy.to_data() == after,
				"Повторно отдать торговое место или заплатить за один адрес нельзя")

func _test_january_market_closes_the_month_and_settles_receipts() -> void:
	var endings: Array[String] = []
	for route: Array in [["treasury_advance", 2, 3], ["trade_wharf_fodder", 3, 2], ["one_paid_shift", 3, 0]]:
		var base := _january_last_week_fixture("keep_clinic_room", "refit_watch_room", route[0])
		var options: Dictionary = JANUARY.case_for(base, JANUARY.LAST_CASE).get("options", {})
		_expect(options.size() == 3 and not JANUARY.can_advance(base) and JANUARY.closing_scene(base).is_empty()
			and JANUARY.case_for(base, JANUARY.LATE_SHELTER_CASE).has("options"),
			"После расчёта доступны три договора о причале и отдельное дело о северной семье")
		for order: Array in [["public_scales", route[1], 0], ["rebuild_landing", 0, 2], ["carrier_first_slot", 0, 0]]:
			var state := WorldState.from_data(base.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			var advances := int(route[2])
			var earlier: Dictionary = state.facts.get(JANUARY_PAYDAY.FACT, {}).duplicate(true)
			var previous_balance := int(earlier.get("bread_remaining", -1))
			if gold > 0 or wood > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["wood"] = maxi(0, wood - 1)
				var short := state.to_data()
				_expect(JANUARY.choose(state, JANUARY.LAST_CASE, order[0]).is_empty() and state.to_data() == short,
					"При нехватке оговорённой платы договор не подписывается, расписки не исчезают")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var supply_record := _dossier_entry(state, "january_payday_receipt")
			var signed := JANUARY.choose(state, JANUARY.LAST_CASE, order[0])
			var result: Dictionary = state.facts.get(JANUARY_MARKET.FACT, {})
			_expect(not signed.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and int(result.get("wage_families_settled", -1)) == 3 and int(result.get("advance_count", -1)) == advances
				and int(result.get("wage_balance_families", -1)) == 3 - advances
				and int(result.get("bread_repaid_at_wharf", -1)) == previous_balance
				and int(result.get("wages_remaining", -1)) == 0 and int(result.get("bread_remaining", -1)) == 0
				and result.get("schedule") == order[0] and result.get("through") == "first_february_week",
				"Договор закрывает только оставшиеся долги, а плата назначает новый порядок причала")
			_expect(state.facts.get(JANUARY_PAYDAY.FACT) == earlier and _dossier_entry(state, "january_payday_receipt") == supply_record
				and not _dossier_entry(state, JANUARY_MARKET.FACT).is_empty()
				and _december_obligation(state, "Расчёт на пристани").is_empty()
				and _december_obligation(state, "Расчёт за хлеб").is_empty()
				and not _december_obligation(state, "Порядок у причала в феврале").is_empty(),
				"Прежние расписки остаются в досье, а завершённый расчёт уступает место новому соглашению")
			_expect(JANUARY.can_advance(state) and JANUARY.closing_scene(state).is_empty()
				and JANUARY.advance(state) and JANUARY.is_complete(state) and JANUARY.week(state) == JANUARY.FINAL_WEEK
				and state.facts.get(JANUARY.FACT, {}).get("late_housing_missed", false)
				and not state.facts.has(JANUARY_LATE_SHELTER.FACT)
				and not _december_obligation(state, "Ночлег семей с севера").is_empty(),
				"Итог месяца сохраняет бездействие по просроченному ночлегу и не выдумывает новый адрес")
			var ending := JANUARY.closing_scene(state)
			if not ending.is_empty() and not endings.has(ending):
				endings.append(ending)
			if route[0] == "one_paid_shift" and order[0] == "carrier_first_slot":
				state = _reload_late_january(state, "month_end")
				if state == null:
					continue
			var after := state.to_data()
			_expect(not ending.is_empty() and JANUARY.closing_scene(state) == ending
				and not JANUARY.can_continue(state) and not JANUARY.continue_month(state) and not JANUARY.advance(state)
				and JANUARY.choose(state, JANUARY.LAST_CASE, order[0]).is_empty() and state.to_data() == after,
				"Готовый январский финал переживает загрузку без повторного договора или списания")
	_expect(endings.size() >= 3, "Порядок у причала даёт разные наблюдаемые концовки января")

func _february_previous_month(schedule: String = "carrier_first_slot", with_stall: bool = false) -> WorldState:
	var housing := "keep_clinic_room" if with_stall else ""
	var shelter := "refit_watch_room" if with_stall else ""
	var state := _january_last_week_fixture(housing, shelter)
	if with_stall:
		_expect(not JANUARY.choose(state, JANUARY.LATE_SHELTER_CASE, "workshop_market_place").is_empty(),
			"Обещание мастерской возникает из настоящего январского решения о жилье")
	_expect(not JANUARY.choose(state, JANUARY.LAST_CASE, schedule).is_empty(),
		"Февральское испытание зависит от реального договора о причале")
	return state

func _reload_february(state: WorldState, checkpoint: String) -> WorldState:
	var path := "user://test_february_%s_%d.json" % [checkpoint, OS.get_process_id()]
	_expect(CampaignSaveService.save_campaign(state, path) == OK, "Февральский ход должен записываться в обычный слот")
	var restored := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_expect(restored != null, "Февральский слот должен открываться после записи")
	return restored

func _test_february_requires_a_completed_january_save() -> void:
	var state := _february_previous_month()
	var before := state.to_data()
	_expect(not FEBRUARY.can_begin(state) and not FEBRUARY.begin(state) and not FEBRUARY.advance(state)
		and FEBRUARY.entries(state).is_empty() and state.to_data() == before,
		"Подписанного договора о причале недостаточно до завершения января")
	_expect(JANUARY.advance(state) and JANUARY.is_complete(state), "Январский итог создаётся обычным ходом")
	state = _reload_february(state, "january")
	if state == null:
		return
	var historical := state.to_data()
	var ending := JANUARY.closing_scene(state)
	_expect(FEBRUARY.can_begin(state) and FEBRUARY.begin(state) and FEBRUARY.is_started(state)
		and FEBRUARY.current_case_id(state) == FEBRUARY.FIRST_CASE and FEBRUARY.entries(state).size() == 1
		and FEBRUARY.date_caption(state) == "1-я неделя февраля" and FEBRUARY.year(state) == 1249
		and state.calendar.year == 1248 and JANUARY.closing_scene(state) == ending,
		"Первое февральское дело открывается на прежнем сохранении и оставляет январский итог доступным")
	var started := state.to_data()
	var stripped := started.duplicate(true)
	(stripped["facts"] as Dictionary).erase(FEBRUARY.FACT)
	_expect(stripped == historical and not FEBRUARY.begin(state) and not FEBRUARY.advance(state)
		and FEBRUARY.case_for(state, FEBRUARY.SECOND_CASE).is_empty()
		and FEBRUARY.choose(state, "unknown", "unknown").is_empty() and state.to_data() == started,
		"Старт не меняет прежние данные, не записывает посторонние решения и не пропускает первую неделю")

func _test_february_trial_confirms_local_loads_and_prior_terms() -> void:
	for route: Array in [["public_scales", 2, false, 0], ["rebuild_landing", 0, true, 0], ["carrier_first_slot", 2, false, 2]]:
		var base := _february_previous_month(route[0])
		_expect(JANUARY.advance(base) and FEBRUARY.begin(base), "Первый опыт должен следовать завершённому январскому соглашению")
		var historic_plan: Variant = JSON.parse_string(JSON.stringify(base.facts[JANUARY_MARKET.FACT]))
		var historic_entry := _dossier_entry(base, JANUARY_MARKET.FACT)
		for order: Array in [["hire_porters", 2, 0, 3], ["use_dry_yard", 0, 1, 2], ["divide_load", 0, 0, 2 if route[2] else 1]]:
			var state := WorldState.from_data(base.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			if gold > 0 or wood > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["wood"] = maxi(0, wood - 1)
				var short := state.to_data()
				_expect(FEBRUARY.choose(state, FEBRUARY.FIRST_CASE, order[0]).is_empty() and state.to_data() == short,
					"Без согласованной оплаты не появляются разгрузка, запись или частичное списание")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var result := FEBRUARY.choose(state, FEBRUARY.FIRST_CASE, order[0])
			var plan: Dictionary = state.facts.get(FEBRUARY_TRIAL.FACT, {})
			_expect(not result.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and not plan.get("finished", true) and int(plan.get("local_loads_unloaded", -1)) == 0
				and FEBRUARY.arrival(state).is_empty() and _dossier_entry(state, "february_trial_receipt").is_empty()
				and not _december_obligation(state, "Порядок у причала в феврале").is_empty() and FEBRUARY.can_advance(state),
				"Подписанная разгрузка списывает только смету и ещё не подтверждает исполнение договора")
			if route[0] == "carrier_first_slot" and order[0] == "divide_load":
				state = _reload_february(state, "signed_trial")
				if state == null:
					continue
				_expect(FEBRUARY.can_advance(state) and FEBRUARY.arrival(state).is_empty(),
					"Загрузка подписанного приказа не подтверждает выполнение раньше времени")
			_expect(FEBRUARY.advance(state) and FEBRUARY.week(state) == 2 and not FEBRUARY.can_advance(state)
				and FEBRUARY.current_case_id(state) == FEBRUARY.SECOND_CASE, "Исполнение открывает вторую неделю")
			var receipt: Dictionary = state.facts.get(FEBRUARY_TRIAL.FACT, {})
			var report := FEBRUARY.arrival(state)
			var source := "severin_scales" if route[0] == "carrier_first_slot" else "city_scales"
			_expect(receipt.get("finished", false) and receipt.get("january_schedule") == route[0]
				and int(receipt.get("local_loads_unloaded", -1)) == int(order[3])
				and int(receipt.get("local_loads_total", -1)) == 3 and int(receipt.get("early_unloadings", -1)) == route[1]
				and receipt.get("parallel_landing") == route[2] and int(receipt.get("carrier_paid_shifts", -1)) == route[3]
				and receipt.get("weight_source") == source and not report.is_empty()
				and _dossier_entry(state, "february_trial_receipt").get("text") == report,
				"Донесение подтверждает принятые возы, смены, весы и исполнение январских условий")
			var after := state.to_data()
			FEBRUARY_TRIAL.finish(state)
			_expect(JSON.parse_string(JSON.stringify(state.facts[JANUARY_MARKET.FACT])) == historic_plan
				and _dossier_entry(state, JANUARY_MARKET.FACT) == historic_entry
				and _december_obligation(state, "Порядок у причала в феврале").is_empty()
				and FEBRUARY.choose(state, FEBRUARY.FIRST_CASE, order[0]).is_empty() and state.to_data() == after,
				"Отчёт завершает первое обязательство и бережёт прежнюю запись без повторной разгрузки")

func _february_at_weights(with_stall: bool = false) -> WorldState:
	var state := _february_previous_month("carrier_first_slot", with_stall)
	_expect(JANUARY.advance(state) and FEBRUARY.begin(state)
		and not FEBRUARY.choose(state, FEBRUARY.FIRST_CASE, "divide_load").is_empty() and FEBRUARY.advance(state),
		"Даже бесплатный способ разгрузки довозит до весов хотя бы воз с шерстью")
	return state

func _test_february_weights_and_marta_evidence() -> void:
	var base := _february_at_weights()
	var before := base.to_data()
	_expect(FEBRUARY.can_visit_granary(base) and FEBRUARY.marta_note(base).is_empty()
		and not FEBRUARY.case_for(base, FEBRUARY.SECOND_CASE).get("options", {}).has("known_empty_sack")
		and FEBRUARY.choose(base, FEBRUARY.SECOND_CASE, "known_empty_sack").is_empty()
		and _dossier_entry(base, "february_marta_note").is_empty() and base.to_data() == before,
		"Совет о весе тары и запись в досье требуют реальной встречи")
	var absent := WorldState.from_data(before)
	absent.characters.erase("granary_keeper")
	_expect(not FEBRUARY.can_visit_granary(absent) and FEBRUARY.visit_granary(absent).is_empty(),
		"Вместо отсутствующей Марты разговор не подставляет лишнего персонажа")
	var note := FEBRUARY.visit_granary(base)
	_expect(not note.is_empty() and note == FEBRUARY.marta_note(base)
		and _dossier_entry(base, "february_marta_note").get("text") == note
		and not FEBRUARY.can_visit_granary(base) and FEBRUARY.visit_granary(base).is_empty(),
		"О состоявшемся разговоре остаётся запись, и повторно сведения не начисляются")
	base = _reload_february(base, "marta")
	if base == null:
		return
	_expect(FEBRUARY.marta_note(base) == note and _dossier_entry(base, "february_marta_note").get("text") == note
		and FEBRUARY.case_for(base, FEBRUARY.SECOND_CASE).get("options", {}).has("known_empty_sack"),
		"Известный вес пустого мешка переживает сохранение вместе с новым решением")
	var trial := JSON.stringify(base.facts[FEBRUARY_TRIAL.FACT])
	for order: Array in [["city_reweigh", 2, 0, 0, "city_reweigh"], ["covered_weighing", 0, 2, 0, "covered_bench"],
		["hold_disputed_sack", 0, 0, 1, "disputed_sack"], ["known_empty_sack", 0, 0, 0, "agreed_tare"]]:
		var state := WorldState.from_data(base.to_data())
		var gold := int(order[1])
		var wood := int(order[2])
		if gold > 0 or wood > 0:
			state.state_treasury = maxi(0, gold - 1)
			state.resources["wood"] = maxi(0, wood - 1)
			var short := state.to_data()
			_expect(FEBRUARY.choose(state, FEBRUARY.SECOND_CASE, order[0]).is_empty() and state.to_data() == short,
				"Отказ в недоступной поверке не меняет ни расход, ни имеющееся свидетельство")
		state.state_treasury = gold
		state.resources["wood"] = wood
		var outcome := FEBRUARY.choose(state, FEBRUARY.SECOND_CASE, order[0])
		var receipt: Dictionary = state.facts.get(FEBRUARY_WEIGHTS.FACT, {})
		_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
			and receipt.get("rule") == order[4] and receipt.get("marta_reviewed", false)
			and int(receipt.get("sacks_total", -1)) == 3 and int(receipt.get("released_sacks", -1)) == 3 - int(order[3])
			and int(receipt.get("pending_sacks", -1)) == int(order[3]) and receipt.get("weight_source") == "severin_scales"
			and not _dossier_entry(state, FEBRUARY_WEIGHTS.FACT).is_empty()
			and JSON.stringify(state.facts[FEBRUARY_TRIAL.FACT]) == trial and FEBRUARY.can_advance(state),
			"Решение о мешках опирается на прежние весы, хранит фактическую выдачу и не переписывает разгрузку")

func _february_at_market(with_stall: bool, weights: String = "hold_disputed_sack") -> WorldState:
	var state := _february_at_weights(with_stall)
	_expect(not FEBRUARY.choose(state, FEBRUARY.SECOND_CASE, weights).is_empty() and FEBRUARY.advance(state)
		and FEBRUARY.current_case_id(state) == FEBRUARY.THIRD_CASE, "Зимний торг наступает после решения о шерсти")
	return state

func _test_february_market_honors_the_old_stall_promise() -> void:
	for promised: bool in [false, true]:
		var base := _february_at_market(promised)
		var old_housing := JSON.stringify(base.facts.get(JANUARY_LATE_SHELTER.FACT, {}))
		_expect(_december_obligation(base, "Место на февральском торге").is_empty() == (not promised),
			"Действующее обещание места требует прошлого договора о жилье")
		for order: Array in [["repair_market_roof", 0, 2, 3, 0, 0], ["rent_inn_gallery", 2, 0, 2 if promised else 3, 0, int(promised)],
			["rotate_market_places", 0, 0, 0 if promised else 1, 3 if promised else 2, 0]]:
			var state := WorldState.from_data(base.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			if gold > 0 or wood > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["wood"] = maxi(0, wood - 1)
				var short := state.to_data()
				_expect(FEBRUARY.choose(state, FEBRUARY.THIRD_CASE, order[0]).is_empty() and state.to_data() == short,
					"Нехватка припасов не отнимает прежнее право мастерской")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var outcome := FEBRUARY.choose(state, FEBRUARY.THIRD_CASE, order[0])
			var receipt: Dictionary = state.facts.get(FEBRUARY_MARKET.FACT, {})
			var full := int(receipt.get("sellers_full_day", -1))
			var shared := int(receipt.get("sellers_shared", -1))
			_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and receipt.get("workshop_promised") == promised and receipt.get("workshop_stall_delivered") == promised
				and full == int(order[3]) and shared == int(order[4]) and int(receipt.get("sellers_uncovered", -1)) == int(order[5])
				and full + int(shared > 0) + int(promised) <= int(receipt.get("covered_stalls", -1))
				and receipt.get("market_roof_repaired") == (order[0] == "repair_market_roof")
				and not _dossier_entry(state, FEBRUARY_MARKET.FACT).is_empty()
				and _december_obligation(state, "Место на февральском торге").is_empty()
				and JSON.stringify(state.facts.get(JANUARY_LATE_SHELTER.FACT, {})) == old_housing,
				"Решение об укрытии не отдаёт одно место дважды и исполняет только реальное старое обещание")

func _test_february_charter_preserves_prior_settlements() -> void:
	var endings: Array[String] = []
	for route: Array in [["hold_disputed_sack", "rotate_market_places", 2, 1], ["city_reweigh", "repair_market_roof", 1, 0]]:
		var base := _february_at_market(true, route[0])
		_expect(not FEBRUARY.choose(base, FEBRUARY.THIRD_CASE, route[1]).is_empty() and FEBRUARY.advance(base)
			and FEBRUARY.current_case_id(base) == FEBRUARY.FINAL_CASE and not FEBRUARY.can_advance(base),
			"Новый порядок причала обсуждают после весов и торга")
		var weights := JSON.stringify(base.facts[FEBRUARY_WEIGHTS.FACT])
		var market := JSON.stringify(base.facts[FEBRUARY_MARKET.FACT])
		for order: Array in [["public_watch", route[2], 0], ["alternate_landing", 0, 2], ["carrier_bond", 0, 0]]:
			var state := WorldState.from_data(base.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			if gold > 0 or wood > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["wood"] = maxi(0, wood - 1)
				var short := state.to_data()
				_expect(FEBRUARY.choose(state, FEBRUARY.FINAL_CASE, order[0]).is_empty() and state.to_data() == short,
					"Неподъёмная смета не записывает договор и не закрывает спорный мешок")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var settlement := _dossier_entry(state, FEBRUARY_WEIGHTS.FACT)
			var outcome := FEBRUARY.choose(state, FEBRUARY.FINAL_CASE, order[0])
			var receipt: Dictionary = state.facts.get(FEBRUARY_CHARTER.FACT, {})
			var settled := int(route[3]) if order[0] == "public_watch" else 0
			var pending := int(route[3]) - settled
			_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and receipt.get("schedule") == order[0] and receipt.get("through") == "first_march_week"
				and receipt.get("ends_at_icebreak", false) and int(receipt.get("settled_wool_sacks", -1)) == settled
				and int(receipt.get("pending_sacks", -1)) == pending
				and int(receipt.get("local_loads_unloaded", -1)) == 1
				and receipt.get("market_roof_ready") == (route[1] == "repair_market_roof")
				and not _dossier_entry(state, FEBRUARY_CHARTER.FACT).is_empty()
				and _dossier_entry(state, FEBRUARY_WEIGHTS.FACT) == settlement
				and JSON.stringify(state.facts[FEBRUARY_WEIGHTS.FACT]) == weights
				and JSON.stringify(state.facts[FEBRUARY_MARKET.FACT]) == market,
				"Весенний порядок учитывает принятые возы, действующий торг и только подтверждённое закрытие спора")
			_expect(FEBRUARY.closing_scene(state).is_empty() and FEBRUARY.advance(state)
				and FEBRUARY.is_complete(state) and FEBRUARY.week(state) == FEBRUARY.FINAL_WEEK
				and FEBRUARY.entries(state).size() == 4, "Подписанное последнее решение завершает месяц одним ходом")
			var coda := FEBRUARY.closing_scene(state)
			if not coda.is_empty() and not endings.has(coda):
				endings.append(coda)
			if route[0] == "hold_disputed_sack" and order[0] == "carrier_bond":
				state = _reload_february(state, "month_end")
				if state == null:
					continue
			var after := state.to_data()
			_expect(not coda.is_empty() and FEBRUARY.closing_scene(state) == coda
				and not FEBRUARY.begin(state) and not FEBRUARY.advance(state)
				and FEBRUARY.choose(state, FEBRUARY.FINAL_CASE, order[0]).is_empty()
				and state.to_data() == after,
				"Концовка и траты переживают повторную загрузку без возобновления старых дел")
	_expect(endings.size() >= 3, "Три договора о причале дают наблюдаемо разные концовки")

func _march_previous_month(schedule: String = "carrier_bond") -> WorldState:
	var state := _february_at_market(true)
	_expect(not FEBRUARY.choose(state, FEBRUARY.THIRD_CASE, "rotate_market_places").is_empty() and FEBRUARY.advance(state)
		and not FEBRUARY.choose(state, FEBRUARY.FINAL_CASE, schedule).is_empty(),
		"Март продолжает настоящий договор о причале в феврале")
	return state

func _march_reload(state: WorldState, checkpoint: String) -> WorldState:
	var path := "user://test_march_%s_%d.json" % [checkpoint, OS.get_process_id()]
	_expect(CampaignSaveService.save_campaign(state, path) == OK, "Мартовский ход должен записываться в обычный слот")
	var restored := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_expect(restored != null, "Мартовский слот должен открываться после записи")
	return restored

func _march_historical_facts(state: WorldState) -> String:
	var historical := {}
	for key: String in state.facts:
		if key != "city_economy_reports" and not key.begins_with("march_"):
			historical[key] = state.facts[key]
	var account_history: Dictionary = state.facts.get("city_economy_reports", {}).duplicate(true)
	account_history.erase("march")
	if not account_history.is_empty():
		historical["city_economy_reports"] = account_history
	return JSON.stringify(JSON.parse_string(JSON.stringify(historical)))

func _test_march_requires_a_completed_february_save() -> void:
	var state := _march_previous_month()
	var before := state.to_data()
	_expect(not MARCH.can_begin(state) and not MARCH.begin(state) and not MARCH.advance(state)
		and MARCH.entries(state).is_empty() and state.to_data() == before,
		"Подписанный договор не начинает март до завершения февраля")
	_expect(FEBRUARY.advance(state) and FEBRUARY.is_complete(state), "Предыдущее решение закрывается обычным ходом")
	state = _march_reload(state, "february_ending")
	if state == null:
		return
	var historical := _march_historical_facts(state)
	var ending := FEBRUARY.closing_scene(state)
	_expect(MARCH.can_begin(state) and MARCH.begin(state) and MARCH.is_started(state)
		and MARCH.week(state) == 1 and MARCH.current_case_id(state) == MARCH.FIRST_CASE
		and MARCH.entries(state).size() == 1 and MARCH.year(state) == 1249 and state.calendar.year == 1248
		and MARCH.date_caption(state) == "1-я неделя марта" and FEBRUARY.closing_scene(state) == ending
		and _march_historical_facts(state) == historical,
		"После загрузки март сохраняет старую дату, развязку и все прежние записи")
	var started := state.to_data()
	_expect(not MARCH.begin(state) and not MARCH.advance(state) and not MARCH.can_visit_castle(state)
		and MARCH.case_for(state, MARCH.SECOND_CASE).is_empty() and MARCH.choose(state, "unknown", "unknown").is_empty()
		and state.to_data() == started, "Старт, следующий ход и встреча не срабатывают раньше времени")

func _test_march_ice_confirms_actual_shifts_and_saved_cargo() -> void:
	for route: Array in [["public_watch", 2, 1, 1, 0, false], ["alternate_landing", 1, 0, 0, 0, true],
		["carrier_bond", 1, 1, 0, 1, false]]:
		var base := _march_previous_month(route[0])
		_expect(FEBRUARY.advance(base) and MARCH.begin(base), "Ледоход следует завершённой февральской истории")
		var old_charter := _dossier_entry(base, FEBRUARY_CHARTER.FACT)
		for order: Array in [["save_medicines", 0, 0, 2, 0, 0], ["save_seed", 0, 2, 0, 3, 0], ["save_households", 1, 0, 0, 0, 2]]:
			var state := WorldState.from_data(base.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			if gold > 0 or wood > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["wood"] = maxi(0, wood - 1)
				var short := state.to_data()
				_expect(MARCH.choose(state, MARCH.FIRST_CASE, order[0]).is_empty() and state.to_data() == short,
					"Недоступная перевозка не списывает часть средств и не подтверждает закрытие")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var outcome := MARCH.choose(state, MARCH.FIRST_CASE, order[0])
			var plan: Dictionary = state.facts.get(MARCH_ICE.FACT, {})
			_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and not plan.get("finished", true) and MARCH.can_advance(state) and MARCH.arrival(state).is_empty()
				and _dossier_entry(state, "march_ice_receipt").is_empty()
				and not _december_obligation(state, "Порядок у причала до ледохода").is_empty(),
				"Распоряжение оплачено, но само закрытие, вывоз и донесение ещё не подтверждены")
			if route[0] == "alternate_landing" and order[0] == "save_seed":
				state = _march_reload(state, "signed_cart")
				if state == null:
					continue
				_expect(MARCH.can_advance(state) and MARCH.arrival(state).is_empty(),
					"Подписанное распоряжение загружается до подтверждения доставки")
			_expect(MARCH.advance(state) and MARCH.week(state) == 2 and not MARCH.can_advance(state)
				and MARCH.current_case_id(state) == MARCH.SECOND_CASE, "Донесение открывает дело второй недели")
			var receipt: Dictionary = state.facts.get(MARCH_ICE.FACT, {})
			var report := MARCH.arrival(state)
			_expect(receipt.get("february_schedule") == route[0] and receipt.get("finished", false)
				and receipt.get("closed_early", false) and receipt.get("closure_day") == "wednesday"
				and int(receipt.get("tuesday_local_loads", -1)) == int(route[1])
				and int(receipt.get("tuesday_upstream_loads", -1)) == 1
				and int(receipt.get("early_shifts_held", -1)) == int(route[2])
				and int(receipt.get("early_shifts_cancelled", -1)) == int(route[3])
				and int(receipt.get("carrier_paid_shifts", -1)) == int(route[4])
				and receipt.get("portable_ramps_saved") == route[5]
				and int(receipt.get("medicine_crates_saved", -1)) == int(order[3])
				and int(receipt.get("seed_sacks_saved", -1)) == int(order[4])
				and int(receipt.get("households_goods_saved", -1)) == int(order[5])
				and int(receipt.get("households_displaced", -1)) == 2 and not report.is_empty()
				and _dossier_entry(state, "march_ice_receipt").get("text") == report
				and _december_obligation(state, "Порядок у причала до ледохода").is_empty()
				and _dossier_entry(state, FEBRUARY_CHARTER.FACT) == old_charter,
				"Донесение точно отражает вторник, отменённый четверг, фактический груз и февральский договор")
			var after := state.to_data()
			MARCH_ICE.finish(state)
			_expect(MARCH.choose(state, MARCH.FIRST_CASE, order[0]).is_empty() and state.to_data() == after,
				"Вывоз, оплата и реакции применяются ровно один раз")

func _march_at_relief(schedule: String = "carrier_bond", order: String = "save_households") -> WorldState:
	var state := _march_previous_month(schedule)
	_expect(FEBRUARY.advance(state) and MARCH.begin(state) and not MARCH.choose(state, MARCH.FIRST_CASE, order).is_empty()
		and MARCH.advance(state), "Вторая неделя требует фактического подтверждения закрытия причала")
	return state

func _test_march_shelter_depends_on_actual_rescue_and_lada_visit() -> void:
	var base := _march_at_relief()
	var before := base.to_data()
	_expect(MARCH.can_visit_castle(base) and MARCH.lada_note(base).is_empty()
		and not MARCH.case_for(base, MARCH.SECOND_CASE).get("options", {}).has("castle_guest_rooms")
		and MARCH.choose(base, MARCH.SECOND_CASE, "castle_guest_rooms").is_empty()
		and _dossier_entry(base, "march_lada_note").is_empty() and base.to_data() == before,
		"Гостевые комнаты и заметка в досье требуют реальной встречи с Ладой")
	var absent := WorldState.from_data(before)
	absent.characters.erase("sister")
	_expect(not MARCH.can_visit_castle(absent) and MARCH.visit_castle(absent).is_empty()
		and MARCH.case_for(absent, MARCH.SECOND_CASE).get("options", {}).has("neighbour_rooms"),
		"При отсутствии Лады продолжают действовать другие варианты жилья")
	var note := MARCH.visit_castle(base)
	_expect(not note.is_empty() and _dossier_entry(base, "march_lada_note").get("text") == note
		and not MARCH.can_visit_castle(base) and MARCH.visit_castle(base).is_empty(), "Беседу нельзя повторно записать в досье")
	base = _march_reload(base, "lada")
	if base == null:
		return
	var rescue := JSON.stringify(base.facts[MARCH_ICE.FACT])
	var old_housing := _dossier_entry(base, JANUARY_LATE_SHELTER.FACT)
	_expect(MARCH.lada_note(base) == note and MARCH.case_for(base, MARCH.SECOND_CASE).get("options", {}).has("castle_guest_rooms"),
		"Загрузка сохраняет найденное жильё и настоящий разговор")
	for order: Array in [["rent_upper_rooms", 2, 0, 2, 2, ""], ["prepare_watch_store", 0, 1, 1, 2, "third_march_week"],
		["neighbour_rooms", 0, 0, 1, 1, ""], ["castle_guest_rooms", 0, 0, 2, 2, ""]]:
		var state := WorldState.from_data(base.to_data())
		var gold := int(order[1])
		var wood := int(order[2])
		if gold > 0 or wood > 0:
			state.state_treasury = maxi(0, gold - 1)
			state.resources["wood"] = maxi(0, wood - 1)
			var short := state.to_data()
			_expect(MARCH.choose(state, MARCH.SECOND_CASE, order[0]).is_empty() and state.to_data() == short,
				"Жильё по недоступной цене не появляется и не портит прежнюю запись")
		state.state_treasury = gold
		state.resources["wood"] = wood
		var result := MARCH.choose(state, MARCH.SECOND_CASE, order[0])
		var receipt: Dictionary = state.facts.get(MARCH_RELIEF.FACT, {})
		_expect(not result.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
			and int(receipt.get("households_total", -1)) == 2 and int(receipt.get("stable_households", -1)) == int(order[3])
			and int(receipt.get("warm_households", -1)) == int(order[4])
			and int(receipt.get("remaining_households", -1)) == 2 - int(order[3]) and receipt.get("temporary_until") == order[5]
			and _dossier_entry(state, JANUARY_LATE_SHELTER.FACT) == old_housing and JSON.stringify(state.facts[MARCH_ICE.FACT]) == rescue
			and not _dossier_entry(state, MARCH_RELIEF.FACT).is_empty() and MARCH.can_advance(state),
			"Жилые места, стоимость и срок точно следуют распоряжению о новых пострадавших семьях")
	var no_bedding := _march_at_relief("carrier_bond", "save_medicines")
	var store: Dictionary = MARCH.case_for(no_bedding, MARCH.SECOND_CASE).get("options", {}).get("prepare_watch_store", {})
	_expect(int(store.get("cost", {}).get("wood", -1)) == 2, "Без спасённых постелей подготовка караулки требует двух мер древесины")

func _march_at_ferry(schedule: String = "carrier_bond", relief: String = "neighbour_rooms") -> WorldState:
	var state := _march_at_relief(schedule, "save_medicines")
	_expect(not MARCH.choose(state, MARCH.SECOND_CASE, relief).is_empty() and MARCH.advance(state)
		and MARCH.current_case_id(state) == MARCH.THIRD_CASE,
		"Переправа обсуждается после распоряжения о ночлеге")
	return state

func _test_march_ferry_trades_free_access_for_cargo_capacity() -> void:
	for schedule: String in ["carrier_bond", "alternate_landing"]:
		var base := _march_at_ferry(schedule)
		var relief := JSON.stringify(base.facts[MARCH_RELIEF.FACT])
		for order: Array in [["hire_public_ferry", 3, 0, "city", 3, 1, 3],
			["district_turns", 0, 1 if schedule == "alternate_landing" else 2, "districts", 2, 2, 2],
			["boatmen_contract", 0, 0, "boatmen", 1, 3, 1]]:
			var state := WorldState.from_data(base.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			if gold > 0 or wood > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["wood"] = maxi(0, wood - 1)
				var short := state.to_data()
				_expect(MARCH.choose(state, MARCH.THIRD_CASE, order[0]).is_empty() and state.to_data() == short,
					"Недостаток средств не создаёт неподтверждённую переправу")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var outcome := MARCH.choose(state, MARCH.THIRD_CASE, order[0])
			var receipt: Dictionary = state.facts.get(MARCH_FERRY.FACT, {})
			_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and receipt.get("schedule") == order[0] and receipt.get("operator") == order[3]
				and int(receipt.get("passenger_groups_carried", -1)) == int(order[4])
				and int(receipt.get("cargo_lots_carried", -1)) == int(order[5]) and int(receipt.get("free_passengers", -1)) == int(order[6])
				and receipt.get("through") == "end_of_march" and not str(receipt.get("safety_control", "")).is_empty()
				and JSON.stringify(state.facts[MARCH_RELIEF.FACT]) == relief and not _dossier_entry(state, MARCH_FERRY.FACT).is_empty(),
				"Договор о пароме учитывает сохранённые сходни, место для людей, грузы и право отменить опасную отправку")
			var after := state.to_data()
			_expect(MARCH.choose(state, MARCH.THIRD_CASE, order[0]).is_empty() and state.to_data() == after,
				"Записанный договор не списывает плату повторно")

func _test_march_crossing_carries_actual_results_into_april() -> void:
	var endings: Array[String] = []
	for route: Array in [["alternate_landing", "prepare_watch_store", "district_turns", 2, 1, 2, 2],
		["alternate_landing", "prepare_watch_store", "hire_public_ferry", 1, 1, 3, 1],
		["carrier_bond", "rent_upper_rooms", "boatmen_contract", 2, 0, 1, 3]]:
		var base := _march_at_ferry(route[0], route[1])
		_expect(not MARCH.choose(base, MARCH.THIRD_CASE, route[2]).is_empty() and MARCH.advance(base)
			and MARCH.current_case_id(base) == MARCH.FINAL_CASE, "Весенний договор опирается на фактическую работу парома")
		var historic := _march_historical_facts(base)
		var housing := JSON.stringify(JSON.parse_string(JSON.stringify(base.facts[MARCH_RELIEF.FACT])))
		var ferry := JSON.stringify(JSON.parse_string(JSON.stringify(base.facts[MARCH_FERRY.FACT])))
		for order: Array in [["city_survey", 2, 0], ["upper_landing", 0, route[3]], ["carrier_survey", 0, 0]]:
			var state := WorldState.from_data(base.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			if gold > 0 or wood > 0:
				state.state_treasury = maxi(0, gold - 1)
				state.resources["wood"] = maxi(0, wood - 1)
				var short := state.to_data()
				_expect(MARCH.choose(state, MARCH.FINAL_CASE, order[0]).is_empty() and state.to_data() == short,
					"Недоступное соглашение не закрывает месяц и не переписывает фактический отчёт")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var outcome := MARCH.choose(state, MARCH.FINAL_CASE, order[0])
			var receipt: Dictionary = state.facts.get(MARCH_BRIDGE.FACT, {})
			var freight_funded: bool = route[2] == "hire_public_ferry"
			var duty := _december_obligation(state, "Весенняя переправа")
			_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and receipt.get("schedule") == order[0] and receipt.get("through") == "second_april_week"
				and receipt.get("upper_landing_ready") == (order[0] == "upper_landing")
				and receipt.get("portable_ramps_reused") == (order[0] == "upper_landing" and int(route[3]) == 1)
				and receipt.get("city_ferry_freight_funded") == freight_funded
				and duty.contains("заранее внесли плату") == freight_funded
				and int(receipt.get("remaining_households", -1)) == int(route[4])
				and int(receipt.get("passenger_groups_carried", -1)) == int(route[5])
				and int(receipt.get("cargo_lots_carried", -1)) == int(route[6])
				and not _dossier_entry(state, MARCH_BRIDGE.FACT).is_empty(),
				"Апрельская запись сохраняет реальный исход первых рейсов, ночлег и оставшуюся работу")
			_expect(MARCH.closing_scene(state).is_empty() and MARCH.advance(state) and MARCH.is_complete(state)
				and MARCH.week(state) == MARCH.FINAL_WEEK and MARCH.entries(state).size() == 4,
				"Март заканчивается только после последнего распоряжения и отдельного перехода")
			var coda := MARCH.closing_scene(state)
			if not coda.is_empty() and not endings.has(coda):
				endings.append(coda)
			if route[0] == "alternate_landing" and order[0] == "carrier_survey":
				state = _march_reload(state, "ending")
				if state == null:
					continue
			var after := state.to_data()
			_expect(not coda.is_empty() and MARCH.closing_scene(state) == coda and _march_historical_facts(state) == historic
				and JSON.stringify(JSON.parse_string(JSON.stringify(state.facts[MARCH_RELIEF.FACT]))) == housing
				and JSON.stringify(JSON.parse_string(JSON.stringify(state.facts[MARCH_FERRY.FACT]))) == ferry
				and not MARCH.advance(state) and MARCH.choose(state, MARCH.FINAL_CASE, order[0]).is_empty()
				and state.to_data() == after, "Итоги загружаются без повторной оплаты или переписывания прежнего месяца")
	_expect(endings.size() >= 3, "Договор о переправе даёт три разные развязки марта")

func _autumn_finale_fixture(rule: String = "law", own_payment: bool = false, earlier_proof: bool = false) -> WorldState:
	var state := WorldState.new()
	if earlier_proof:
		while state.calendar.cycle < 3:
			state.advance_period()
		_expect(state.story_timeline.choose(state, "dead_prince_order", "quiet"), "Осенняя проверка опирается на реальный выбор о поиске писца")
		_expect(not state.conversations.choose(state, "secretary", "keep_copy").is_empty(), "Марек должен действительно сохранить копию ранних приказов")
		while state.calendar.cycle < 9:
			state.advance_period()
		_expect(state.story_timeline.choose(state, "savva_at_chapel", "arrest"), "Раннее подтверждение подлога должно появляться из показаний Саввы")
	if own_payment:
		while state.calendar.cycle < 13:
			state.advance_period()
		_expect(state.story_timeline.choose(state, "fathers_ledger", "continue_scheme"), "Собственный расход князя требует реальной оплаты перевозчику")
	while state.calendar.cycle < 17:
		state.advance_period()
	if not rule.is_empty():
		_expect(state.story_timeline.choose(state, "night_of_second_seal", "capital"), "Осенняя сцена должна следовать сыгранной Ночи второй печати")
		_expect(not NIGHT_ORDERS.choose(state, "sealed").is_empty(), "Проверку ночной грамоты нужно провести до осеннего продолжения")
	state.advance_period()
	if not rule.is_empty():
		_expect(state.story_timeline.choose(state, "new_rule", rule), "Порядок осеннего суда должен определяться настоящим финальным решением")
	if own_payment:
		_expect(not COUNCIL_VERDICT.choose(state, "register_own_payment").is_empty(), "Княжеский вызов должен следовать регистрации собственной расписки")
	state.advance_period()
	_expect(state.calendar.cycle == 19 and state.campaign_outcome.generated, "Фикстура должна завершить летнюю главу обычным переходом периода")
	return state

func _autumn_rural_frontier_fixture(gate_choice: String = "families", rule: String = "law", own_payment: bool = false, summer_grain: int = 0) -> WorldState:
	var state := _witness_household_fixture("seal", "mediate", 9)
	_expect(state.story_timeline.choose(state, "savva_at_chapel", "safe_passage"), "Для осенней просьбы суд сначала получает показания Саввы")
	state.advance_period()
	_expect(state.story_timeline.choose(state, "grain_restitution", "court"), "Найденное зерно должно реально попасть под судебную печать")
	state.advance_period()
	state.advance_period()
	_expect(state.story_timeline.choose(state, "grain_debt_hearing", "creditor"), "Старосты возвращаются после настоящего решения отдать зерно мельнику")
	state.advance_period()
	_expect(state.story_timeline.choose(state, "rural_repair", "winter_credit"), "Грамота об осенней выдаче должна быть действительно подписана")
	if own_payment:
		_expect(state.story_timeline.choose(state, "fathers_ledger", "continue_scheme"), "Расписка князя должна быть оплачена до осеннего продолжения общего дела")
	while state.calendar.cycle < 17:
		state.advance_period()
	_expect(state.story_timeline.choose(state, "night_of_second_seal", "capital"), "Просьба у северных ворот следует сыгранной ночной тревоге")
	state.advance_period()
	_expect(state.story_timeline.choose(state, "new_rule", rule), "Осенние дела наследуют выбранный порядок суда")
	if own_payment:
		_expect(not COUNCIL_VERDICT.choose(state, "register_own_payment").is_empty(), "Перед осенним продолжением собственный расход действительно передан суду")
	# Проверяем реальную границу запасов: месячное содержание исчерпает запас,
	# а принятая до этого мука не должна оказаться в амбаре второй раз.
	state.council.appointments.clear()
	state.development.levels["granary"] = 1
	state.technology.unlocked.clear()
	state.resources["grain"] = summer_grain
	_expect(state.story_timeline.choose(state, "north_gate_relief", gate_choice), "Первый пропуск у ворот должен быть настоящим летним выбором")
	state.advance_period()
	_expect(state.calendar.cycle == 19 and state.facts.has("autumn_grain_delivery"), "Выдача по грамоте фиксируется реальным осенним расчётом")
	return state

func _test_autumn_weeks_require_a_recorded_predecessor_and_do_not_backdate_it() -> void:
	var early := WorldState.new()
	var before := early.to_data()
	_expect(AUTUMN_COUNCIL.week(early) == 1 and not AUTUMN_COUNCIL.can_advance_week(early)
		and not AUTUMN_COUNCIL.advance_week(early) and early.to_data() == before,
		"Осенняя неделя начинается с первой, но до окончания летней главы её нельзя продвинуть")
	var no_followup := _autumn_finale_fixture("law")
	_expect(not AUTUMN_COUNCIL.can_advance_week(no_followup), "Нерешённые первые осенние дела сами по себе не создают новую неделю")
	_expect(not AUTUMN_COUNCIL.choose(no_followup, "court", "return_guard").is_empty(), "Обычное распоряжение караулу должно исполняться на первой неделе")
	before = no_followup.to_data()
	_expect(not AUTUMN_COUNCIL.advance_week(no_followup) and no_followup.to_data() == before,
		"Если ни одно дело не обещает продолжения, пустая неделя не должна создаваться")
	var legacy := _autumn_finale_fixture("law", true)
	_expect(not AUTUMN_COUNCIL.choose(legacy, "court", "answer_payment").is_empty()
		and legacy.facts["autumn_council"]["court"].get("week") == 1,
		"Первая осенняя расписка сохраняет фактическую неделю решения")
	_expect(AUTUMN_COUNCIL.case_for(legacy, "payment_hearing").is_empty() and AUTUMN_COUNCIL.can_advance_week(legacy),
		"Лодочник не должен появляться в ту же неделю, когда его только вызвали")
	var saved := legacy.to_data()
	saved["facts"].erase("autumn_week")
	saved["facts"]["autumn_council"]["court"].erase("week")
	legacy = WorldState.from_data(saved)
	_expect(AUTUMN_COUNCIL.week(legacy) == 1 and AUTUMN_COUNCIL.case_for(legacy, "payment_hearing").is_empty(),
		"Старое сохранение без недели даты и квитанции должно считаться первой неделей")
	_expect(AUTUMN_COUNCIL.advance_week(legacy) and AUTUMN_COUNCIL.week(legacy) == 2
		and not AUTUMN_COUNCIL.case_for(legacy, "payment_hearing").is_empty(),
		"После загрузки старой квитанции продолжение открывается обычным переходом недели")
	saved["facts"]["autumn_week"] = 2
	saved["facts"]["autumn_council"].erase("court")
	var without_record := WorldState.from_data(saved)
	_expect(AUTUMN_COUNCIL.case_for(without_record, "payment_hearing").is_empty()
		and not AUTUMN_COUNCIL.can_advance_week(without_record),
		"Одного оставшегося сюжетного флага недостаточно: продолжению нужна сохранённая квитанция предшественника")
	var late := _autumn_rural_frontier_fixture("cargo", "law", true)
	_expect(not AUTUMN_COUNCIL.choose(late, "court", "answer_payment").is_empty()
		and AUTUMN_COUNCIL.advance_week(late), "Княжеское дело открывает вторую неделю, пока другие дела ещё ждут")
	_expect(not AUTUMN_COUNCIL.choose(late, "north_gate", "families_admitted").is_empty()
		and late.facts["autumn_council"]["north_gate"].get("week") == 2,
		"Первое дело, отложенное до второй недели, должно сохранять вторую неделю, а не дату начала главы")
	_expect(AUTUMN_COUNCIL.case_for(late, "family_permits").is_empty(), "Только что выданные на второй неделе пропуска не должны истекать немедленно")
	_expect(not AUTUMN_COUNCIL.choose(late, "payment_hearing", "close_account").is_empty()
		and AUTUMN_COUNCIL.advance_week(late) and AUTUMN_COUNCIL.week(late) == 3,
		"Продолжение позднего решения должно ждать именно следующей, третьей недели")
	_expect(not AUTUMN_COUNCIL.case_for(late, "family_permits").is_empty()
		and not AUTUMN_COUNCIL.choose(late, "family_permits", "day_access").is_empty(),
		"Продление поздних пропусков остаётся играбельным на третьей неделе")
	late = WorldState.from_data(late.to_data())
	before = late.to_data()
	_expect(AUTUMN_COUNCIL.week(late) == 3 and not AUTUMN_COUNCIL.can_advance_week(late)
		and not AUTUMN_COUNCIL.advance_week(late) and late.to_data() == before,
		"Сохранённая дата не сбрасывается, а без запланированного продолжения четвёртая неделя не появляется")

func _test_second_autumn_week_opens_parallel_accounts_with_atomic_costs() -> void:
	var state := _autumn_rural_frontier_fixture("cargo", "law", true)
	var summer := state.campaign_outcome.to_data()
	var timeline := state.story_timeline.to_data()
	var evidence := SEAL_CASE_FILE.entries(state)
	_expect(not AUTUMN_COUNCIL.choose(state, "court", "answer_payment").is_empty()
		and not AUTUMN_COUNCIL.choose(state, "north_gate", "families_admitted").is_empty()
		and not AUTUMN_COUNCIL.choose(state, "relief", "miller_credit").is_empty()
		and not AUTUMN_COUNCIL.choose(state, "miller_bill", "first_receipts").is_empty(),
		"Три продолжения должны вытекать из независимых реально исполненных решений первой недели")
	var followups: Array[String] = ["payment_hearing", "family_permits", "market_receipts"]
	for case_id: String in followups:
		_expect(AUTUMN_COUNCIL.case_for(state, case_id).is_empty(), "Сцена «%s» не должна открываться до следующей недели" % case_id)
	_expect(AUTUMN_COUNCIL.pending_count(state) == 0 and AUTUMN_COUNCIL.can_advance_week(state),
		"Исполненные первые дела отделены от ещё не наступивших встреч")
	var treasury := state.state_treasury
	var grain := int(state.resources["grain"])
	_expect(AUTUMN_COUNCIL.advance_week(state) and AUTUMN_COUNCIL.pending_count(state) == 3
		and state.calendar.cycle == 19 and state.state_treasury == treasury and int(state.resources["grain"]) == grain,
		"Переход открывает три параллельных дела, не повторяя летнюю экономику или поставки")
	for case_id: String in followups:
		_expect(not AUTUMN_COUNCIL.case_for(state, case_id).is_empty(), "На второй неделе должна быть доступна сцена «%s»" % case_id)
	var poor := WorldState.from_data(state.to_data())
	poor.state_treasury = 1
	var before := poor.to_data()
	_expect(AUTUMN_COUNCIL.choose(poor, "payment_hearing", "contract_public_watch").is_empty() and poor.to_data() == before,
		"Новый договор лодок требует две новые монеты; неудача не переписывает старую выплату")
	poor.state_treasury = 0
	before = poor.to_data()
	_expect(AUTUMN_COUNCIL.choose(poor, "family_permits", "city_stay").is_empty()
		and AUTUMN_COUNCIL.choose(poor, "market_receipts", "make_up_shortfall").is_empty()
		and poor.to_data() == before, "Пустая казна блокирует оплату обхода и доплату мельнику атомарно")
	var carried := WorldState.from_data(state.to_data())
	var carried_gold := carried.state_treasury
	_expect(not AUTUMN_COUNCIL.choose(carried, "market_receipts", "carry_shortfall").is_empty()
		and carried.state_treasury == carried_gold
		and carried.facts["autumn_relief_detail"].get("tolls_paid") == 1
		and carried.facts["autumn_relief_detail"].get("remaining_cost") == 2
		and carried.facts["autumn_relief_detail"].get("payment") == "first_receipts",
		"Частичная выплата направляет одну реальную монету пошлины мельнику, сохраняет долг в две монеты и не кредитует казну")
	carried = WorldState.from_data(carried.to_data())
	before = carried.to_data()
	_expect(AUTUMN_COUNCIL.choose(carried, "market_receipts", "carry_shortfall").is_empty() and carried.to_data() == before,
		"Одни и те же первые пошлины нельзя применить к счёту дважды после загрузки")
	_expect(not AUTUMN_COUNCIL.choose(state, "payment_hearing", "contract_public_watch").is_empty()
		and state.state_treasury == treasury - 2 and state.facts.get("autumn_payment_resolution") == "registered_watch",
		"Недельное дежурство лодок оформляет новый договор и списывает ровно две монеты")
	_expect(not AUTUMN_COUNCIL.choose(state, "family_permits", "city_stay").is_empty()
		and state.state_treasury == treasury - 3 and state.facts.get("autumn_permit_resolution") == "city_stay",
		"Подтверждённый ночлег в городе оплачивает отдельный обход писаря одной монетой")
	_expect(not AUTUMN_COUNCIL.choose(state, "market_receipts", "make_up_shortfall").is_empty()
		and state.state_treasury == treasury - 5 and int(state.resources["grain"]) == grain
		and state.facts["autumn_relief_detail"].get("payment") == "paid"
		and state.facts["autumn_relief_detail"].get("remaining_cost") == 0,
		"Мельник получает одну пошлину и только недостающие две монеты из казны, без повторного зерна")
	_expect(state.campaign_outcome.to_data() == summer and state.story_timeline.to_data() == timeline
		and SEAL_CASE_FILE.entries(state) == evidence, "Новая осенняя неделя не переписывает летний снимок, хронологию и известные доказательства")
	state = WorldState.from_data(state.to_data())
	for case_id: String in followups:
		var entry := AUTUMN_COUNCIL.case_for(state, case_id)
		_expect(entry.has("record") and entry["record"].get("week") == 2 and entry["record"].get("cycle") == 19,
			"После загрузки каждое продолжение хранит реальную осеннюю неделю отдельно от последнего летнего периода")
	before = state.to_data()
	_expect(AUTUMN_COUNCIL.choose(state, "payment_hearing", "close_account").is_empty()
		and AUTUMN_COUNCIL.choose(state, "family_permits", "day_access").is_empty()
		and AUTUMN_COUNCIL.choose(state, "market_receipts", "make_up_shortfall").is_empty()
		and AUTUMN_COUNCIL.pending_count(state) == 0 and not AUTUMN_COUNCIL.advance_week(state)
		and state.to_data() == before, "Исполненные продолжения не меняются альтернативой, не повторяют расходы и не создают пустую неделю")
	var single_measure := _autumn_rural_frontier_fixture("cargo", "law", false, 3)
	_expect(single_measure.facts.get("autumn_grain_delivery") == 2, "Частичная летняя выдача должна оставить ровно одну меру к довозу")
	_expect(not AUTUMN_COUNCIL.choose(single_measure, "relief", "miller_credit").is_empty()
		and not AUTUMN_COUNCIL.choose(single_measure, "miller_bill", "first_receipts").is_empty()
		and AUTUMN_COUNCIL.advance_week(single_measure), "Один оставшийся мешок также создаёт реальное продолжение счёта")
	treasury = single_measure.state_treasury
	_expect(not AUTUMN_COUNCIL.choose(single_measure, "market_receipts", "close_from_tolls").is_empty()
		and single_measure.state_treasury == treasury
		and single_measure.facts["autumn_relief_detail"].get("remaining_cost") == 0
		and single_measure.facts.get("autumn_market_resolution") == "tolls_settled",
		"Если долг равен одной монете, пошлина закрывает его без дополнительного списания казны")

func _test_second_autumn_clerk_review_keeps_the_record_and_proof_separate() -> void:
	var base := _autumn_finale_fixture("purge", false, true)
	for first_choice: String in ["review_closed_list", "allow_family_visits"]:
		var state := WorldState.from_data(base.to_data())
		_expect(not AUTUMN_COUNCIL.choose(state, "court", first_choice).is_empty()
			and AUTUMN_COUNCIL.case_for(state, "clerk_review").is_empty()
			and AUTUMN_COUNCIL.advance_week(state), "Пересмотр дела писца ждёт неделю после передачи списка или подтверждённого свидания")
		var initial := state.to_data()
		for choice: String in ["release_on_summons", "hold_for_hearing"]:
			var branch := WorldState.from_data(initial)
			var summer := branch.campaign_outcome.to_data()
			var timeline := branch.story_timeline.to_data()
			var evidence := SEAL_CASE_FILE.entries(branch)
			var treasury := branch.state_treasury
			var grain := int(branch.resources["grain"])
			var prisoners := branch.justice.prisoners
			var pending := AUTUMN_COUNCIL.pending_count(branch)
			_expect(not AUTUMN_COUNCIL.choose(branch, "clerk_review", choice).is_empty()
				and branch.facts.get("autumn_clerk_resolution") == ("released_on_summons" if choice == "release_on_summons" else "held_for_hearing"),
				"Отпуск под вызов и ожидание отдельного слушания дают разные результаты после обоих предшественников")
			_expect(branch.state_treasury == treasury and int(branch.resources["grain"]) == grain and branch.justice.prisoners == prisoners,
				"Проверка отдельного писца не должна создавать вымышленные расходы, зерно или менять несвязанные тюремные дела")
			_expect(branch.campaign_outcome.to_data() == summer and branch.story_timeline.to_data() == timeline
				and SEAL_CASE_FILE.entries(branch) == evidence and branch.facts.get("second_seal_order_proof") == true
				and NIGHT_ORDERS.confirmed(branch), "Освобождение или отдельное слушание писца не меняет подтверждённый подлог и прежний эпилог")
			branch = WorldState.from_data(branch.to_data())
			var before := branch.to_data()
			_expect(AUTUMN_COUNCIL.case_for(branch, "clerk_review").get("record", {}).get("week") == 2
				and AUTUMN_COUNCIL.pending_count(branch) == pending - 1
				and AUTUMN_COUNCIL.choose(branch, "clerk_review", choice).is_empty() and branch.to_data() == before,
				"Пересмотр записывается на второй неделе и не применяется повторно после сохранения")

func _test_autumn_council_waits_for_a_generated_chapter_and_legacy_load() -> void:
	var early := WorldState.new()
	while early.calendar.cycle < 18:
		early.advance_period()
	var before := early.to_data()
	_expect(AUTUMN_COUNCIL.entries(early).is_empty() and AUTUMN_COUNCIL.pending_count(early) == 0,
		"Осенние дела не должны открываться до конца восемнадцатого периода")
	_expect(AUTUMN_COUNCIL.choose(early, "court", "copy_shift_orders").is_empty() and early.to_data() == before,
		"Попытка осеннего выбора летом должна быть полностью инертной")
	var not_generated := WorldState.from_data(before)
	not_generated.calendar.advance()
	_expect(not not_generated.campaign_outcome.generated and AUTUMN_COUNCIL.entries(not_generated).is_empty(),
		"Одного номера периода недостаточно без сформированного итога главы")
	early.advance_period()
	_expect(early.facts.get("new_rule") == "old_order_survived"
		and AUTUMN_COUNCIL.case_for(early, "court").get("options", {}).has("copy_shift_orders"),
		"Пропущенный финал должен открывать продолжение старого порядка")
	var saved := early.to_data()
	saved["facts"].erase("new_rule")
	var legacy := WorldState.from_data(saved)
	_expect(AUTUMN_COUNCIL.case_for(legacy, "court").get("options", {}).has("keep_internal_checks"),
		"Старое сохранение без поля нового порядка должно давать безопасное продолжение после загрузки")
	var pending := AUTUMN_COUNCIL.pending_count(legacy)
	_expect(not AUTUMN_COUNCIL.choose(legacy, "court", "copy_shift_orders").is_empty()
		and AUTUMN_COUNCIL.pending_count(legacy) == pending - 1,
		"Выбранное осеннее дело должно закрывать ровно одну ожидающую запись")
	legacy = WorldState.from_data(legacy.to_data())
	before = legacy.to_data()
	_expect(AUTUMN_COUNCIL.case_for(legacy, "court").has("record")
		and AUTUMN_COUNCIL.choose(legacy, "court", "keep_internal_checks").is_empty()
		and legacy.to_data() == before, "После загрузки нельзя заменить уже исполненное осеннее решение")
	_expect(AUTUMN_COUNCIL.choose(legacy, "unknown", "copy_shift_orders").is_empty()
		and legacy.to_data() == before, "Неизвестное осеннее дело не должно менять игру")

func _test_autumn_public_law_keeps_the_princes_expense_on_the_record() -> void:
	var state := _autumn_finale_fixture("law", true)
	_expect(state.facts.get("own_payment_registered") == true, "К осени князь должен иметь реальный судебный вызов по своей выплате")
	var entry := AUTUMN_COUNCIL.case_for(state, "court")
	_expect(str(entry.get("context", "")).contains("по вашей подписи")
		and (entry.get("options", {}) as Dictionary).has("answer_payment"),
		"Осенняя сцена открытого суда должна помнить личную расписку, а не подменять её делом караула")
	for choice: String in ["answer_payment", "call_carrier_first"]:
		var branch := WorldState.from_data(state.to_data())
		var summer := branch.campaign_outcome.to_data()
		var proof := SEAL_CASE_FILE.entries(branch)
		var timeline := branch.story_timeline.to_data()
		var treasury := branch.state_treasury
		var reply := AUTUMN_COUNCIL.choose(branch, "court", choice)
		_expect(not reply.is_empty() and branch.facts.get("autumn_court_detail") == ("own_payment_answered" if choice == "answer_payment" else "carrier_called"),
			"Князь может дать показание сам или сперва вызвать перевозчика")
		_expect(branch.state_treasury == treasury and branch.facts.get("own_payment_registered") == true,
			"Осенний ответ суду не должен повторно списывать прежние шесть монет или стирать расход")
		_expect(branch.campaign_outcome.to_data() == summer and branch.story_timeline.to_data() == timeline
			and SEAL_CASE_FILE.entries(branch) == proof, "Осенняя сцена не переписывает летний итог, прошлые решения и доказательства")
		var record: Dictionary = branch.facts.get("autumn_council", {}).get("court", {})
		_expect(record.get("cycle") == 19 and record.get("outcome") == reply
			and not (record.get("reactions", []) as Array).is_empty(), "Результат осеннего ответа должен хранить текст, период и реальные отклики")
		branch = WorldState.from_data(branch.to_data())
		var before := branch.to_data()
		_expect(AUTUMN_COUNCIL.choose(branch, "court", choice).is_empty() and branch.to_data() == before,
			"Повтор после загрузки не должен второй раз применять отклики собственного слушания")
	var ill := WorldState.from_data(state.to_data())
	ill.incapacitated_periods = 1
	var before_ill := ill.to_data()
	_expect(not AUTUMN_COUNCIL.case_for(ill, "court").get("options", {}).get("answer_payment", {}).get("enabled", true)
		and AUTUMN_COUNCIL.choose(ill, "court", "answer_payment").is_empty() and ill.to_data() == before_ill,
		"Недееспособный князь не может лично явиться в суд, а отказ не меняет сохранение")

func _test_autumn_amnesty_counts_returned_grain_only_once() -> void:
	var state := _autumn_finale_fixture("mercy")
	_expect(NIGHT_ORDERS.confirmed(state), "Амнистия должна наследовать проведённую сверку, не создавать её заново")
	for choice: String in ["release", "verify"]:
		var branch := WorldState.from_data(state.to_data())
		var summer := branch.campaign_outcome.to_data()
		var review: Dictionary = (branch.facts.get("night_order_review", {}) as Dictionary).duplicate(true)
		var grain := int(branch.resources["grain"])
		var treasury := branch.state_treasury
		var order := branch.public_order
		var reply := AUTUMN_COUNCIL.choose(branch, "court", choice)
		var expected_grain := grain + (2 if choice == "release" else 0)
		_expect(not reply.is_empty() and branch.resources["grain"] == expected_grain and branch.state_treasury == treasury,
			"Амнистия принимает две меры только при реальной выдаче в княжеский амбар; опись не считается доходом")
		_expect(branch.public_order == (mini(100, order + 1) if choice == "release" else order),
			"Наблюдаемые последствия освобождения и ожидания проверки должны различаться")
		_expect(branch.facts.get("night_order_review") == review and branch.campaign_outcome.to_data() == summer,
			"Показания лодочников не должны задним числом менять летнее доказательство или финальную сцену")
		branch = WorldState.from_data(branch.to_data())
		var before := branch.to_data()
		_expect(AUTUMN_COUNCIL.choose(branch, "court", "release").is_empty() and branch.to_data() == before,
			"Сохранение не должно позволять повторно принять возвращённое лодочниками зерно")
		var receipts := branch.consequence_log.filter(func(note: Dictionary) -> bool: return note.get("kind") == "autumn_council" and note.get("case") == "court")
		_expect(receipts.size() == 1, "Осенняя амнистия должна оставлять ровно одну запись решения")

func _test_autumn_closed_court_confirms_the_visit_without_inventing_a_verdict() -> void:
	var state := _autumn_finale_fixture("purge", false, true)
	_expect(state.facts.get("second_seal_order_proof") == true and NIGHT_ORDERS.confirmed(state),
		"Закрытое осеннее дело может следовать отдельно доказанному раннему подлогу и ночной грамоте")
	for choice: String in ["review_closed_list", "allow_family_visits"]:
		var branch := WorldState.from_data(state.to_data())
		var summer := branch.campaign_outcome.to_data()
		var evidence := SEAL_CASE_FILE.entries(branch)
		var review: Dictionary = (branch.facts.get("night_order_review", {}) as Dictionary).duplicate(true)
		var daren := branch.characters["daren"] as CharacterState
		var trust := daren.trust
		var reply := AUTUMN_COUNCIL.choose(branch, "court", choice)
		_expect(not reply.is_empty() and branch.facts.get("autumn_court_detail") == ("sealed_review" if choice == "review_closed_list" else "family_visit"),
			"Передача закрытого списка и допуск семьи должны приводить к разным исполненным действиям")
		_expect(daren.trust == trust + (-2 if choice == "review_closed_list" else 2),
			"Дарен должен различать внешнюю проверку его списка и сохранение списка у него")
		if choice == "allow_family_visits":
			_expect(reply.contains("поговорила с ним при дежурном") and reply.contains("Список по-прежнему у него"),
				"Разрешённое свидание должно состояться под надзором и не выдаваться за открытие списка или оправдание")
		_expect(branch.facts.get("second_seal_order_proof") == true and branch.facts.get("night_order_review") == review
			and SEAL_CASE_FILE.entries(branch) == evidence and branch.campaign_outcome.to_data() == summer,
			"Решение о семейном посещении не должно создавать или стирать доказательства и летний снимок")
		branch = WorldState.from_data(branch.to_data())
		var before := branch.to_data()
		_expect(AUTUMN_COUNCIL.choose(branch, "court", choice).is_empty() and branch.to_data() == before,
			"После загрузки нельзя повторно исполнить семейный допуск или переписать его проверкой списка")

func _test_autumn_relief_and_gate_choices_remain_independent_resource_actions() -> void:
	var state := _autumn_rural_frontier_fixture("families")
	_expect(state.facts.get("north_gate_followup") == "cargo_on_hold" and AUTUMN_COUNCIL.pending_count(state) == 3,
		"К осени суд, недостающая выдача Гавриле и удержанный обоз должны оставаться тремя отдельными делами")
	var summer := state.campaign_outcome.to_data()
	var pending := AUTUMN_COUNCIL.pending_count(state)
	var before := state.to_data()
	_expect(not AUTUMN_COUNCIL.case_for(state, "relief").get("options", {}).get("dispatch", {}).get("enabled", true)
		and AUTUMN_COUNCIL.choose(state, "relief", "dispatch").is_empty() and state.to_data() == before,
		"Нельзя отправить недостающее зерно из пустого запаса или записать несостоявшуюся выдачу")
	var poor := WorldState.from_data(state.to_data())
	poor.state_treasury = 1
	before = poor.to_data()
	_expect(not AUTUMN_COUNCIL.case_for(poor, "north_gate").get("options", {}).get("cargo_stored", {}).get("enabled", true)
		and AUTUMN_COUNCIL.choose(poor, "north_gate", "cargo_stored").is_empty() and poor.to_data() == before,
		"Недостаток монет блокирует частное хранение без потери зерна и без записи решения")
	var stored := WorldState.from_data(state.to_data())
	var storage_gold := stored.state_treasury
	_expect(not AUTUMN_COUNCIL.choose(stored, "north_gate", "cargo_stored").is_empty()
		and stored.state_treasury == storage_gold - 2 and int(stored.resources["grain"]) == 0,
		"Частное хранение стоит две монеты и не превращает удержанную муку в княжеский доход")
	var grain := int(state.resources["grain"])
	_expect(not AUTUMN_COUNCIL.choose(state, "north_gate", "cargo_admitted").is_empty()
		and int(state.resources["grain"]) == grain + StoryTimeline.NORTH_GATE_FLOUR,
		"Новый осенний досмотр действительно принимает четыре меры муки один раз")
	_expect(AUTUMN_COUNCIL.pending_count(state) == pending - 1 and not AUTUMN_COUNCIL.case_for(state, "relief").has("record"),
		"Решение у ворот не должно автоматически решать вопрос деревенской выдачи")
	var treasury := state.state_treasury
	grain = int(state.resources["grain"])
	_expect(not AUTUMN_COUNCIL.choose(state, "relief", "dispatch").is_empty()
		and int(state.resources["grain"]) == grain - StoryTimeline.RURAL_GRAIN_SHARE and state.state_treasury == treasury - 1,
		"Поздняя помощь списывает ровно остаток по грамоте и одну монету за подводы")
	_expect(state.facts.get("autumn_grain_delivery") == 0 and state.facts.get("north_gate_followup") == "cargo_on_hold"
		and state.campaign_outcome.to_data() == summer, "Поздние выдача и досмотр не подменяют факты и снимок на конец лета")
	state = WorldState.from_data(state.to_data())
	before = state.to_data()
	_expect(AUTUMN_COUNCIL.choose(state, "north_gate", "cargo_admitted").is_empty()
		and AUTUMN_COUNCIL.choose(state, "relief", "dispatch").is_empty() and state.to_data() == before,
		"Два независимых исполненных дела должны оставаться закрытыми после roundtrip")
	var families := _autumn_rural_frontier_fixture("cargo", "mercy")
	_expect(families.facts.get("north_gate_followup") == "families_waiting", "Ранее принятая мука не должна сама разрешать допуск семей")
	before = families.to_data()
	_expect(AUTUMN_COUNCIL.choose(families, "north_gate", "families_supplied").is_empty() and families.to_data() == before,
		"Семьям нельзя обещать две меры при пустом запасе")
	_expect(not AUTUMN_COUNCIL.choose(families, "court", "release").is_empty() and int(families.resources["grain"]) == 2,
		"Возвращённое по амнистии зерно действительно доступно для другого осеннего дела")
	_expect(not AUTUMN_COUNCIL.choose(families, "north_gate", "families_supplied").is_empty() and int(families.resources["grain"]) == 0,
		"Хлеб семьям списывает ровно две меры после независимого возврата зерна")
	var admitted := _autumn_rural_frontier_fixture("cargo")
	grain = int(admitted.resources["grain"])
	_expect(not AUTUMN_COUNCIL.choose(admitted, "north_gate", "families_admitted").is_empty() and int(admitted.resources["grain"]) == grain,
		"Именной допуск меняет положение семей без фиктивной выдачи хлеба")
	var missed := _autumn_finale_fixture("law")
	_expect(missed.facts.get("north_gate_relief") == "missed"
		and AUTUMN_COUNCIL.case_for(missed, "north_gate").get("options", {}).has("late_cargo"),
		"Пропущенное летнее решение должно оставлять отдельный поздний выбор, а не терять семьи и обоз")
	var late_summer := missed.campaign_outcome.to_data()
	for choice: String in ["late_cargo", "late_shelter"]:
		var branch := WorldState.from_data(missed.to_data())
		grain = int(branch.resources["grain"])
		var waiting := AUTUMN_COUNCIL.pending_count(branch)
		_expect(not AUTUMN_COUNCIL.choose(branch, "north_gate", choice).is_empty()
			and int(branch.resources["grain"]) == grain + (StoryTimeline.NORTH_GATE_FLOUR if choice == "late_cargo" else -2),
			"Поздний приём обоза даёт четыре меры, а поздний кров расходует только две меры княжеского зерна")
		_expect(branch.facts.get("north_gate_relief") == "missed" and branch.campaign_outcome.to_data() == late_summer
			and AUTUMN_COUNCIL.pending_count(branch) == waiting - 1,
			"Осенняя помощь не переписывает пропуск летом и закрывает ровно одно ожидающее дело")
		if choice == "late_shelter":
			_expect(branch.facts.get("north_shelter_result") == "outer_yard",
				"При позднем размещении люди получают реальный кров снаружи, без неподтверждённого допуска в город")
		branch = WorldState.from_data(branch.to_data())
		before = branch.to_data()
		_expect(AUTUMN_COUNCIL.choose(branch, "north_gate", choice).is_empty() and branch.to_data() == before,
			"Позднее решение нельзя повторить ради второй выдачи муки или второго расхода на кров")
	missed.resources["grain"] = 0
	before = missed.to_data()
	_expect(AUTUMN_COUNCIL.choose(missed, "north_gate", "late_shelter").is_empty() and missed.to_data() == before,
		"Поздний кров также требует реальный запас хлеба, а невозможное решение инертно")

func _test_autumn_miller_invoice_follows_only_actual_credit_delivery() -> void:
	var state := _autumn_rural_frontier_fixture()
	_expect(AUTUMN_COUNCIL.case_for(state, "miller_bill").is_empty(), "До заказа в долг у князя нет счёта мельника")
	var treasury := state.state_treasury
	var grain := int(state.resources["grain"])
	var pending := AUTUMN_COUNCIL.pending_count(state)
	_expect(not AUTUMN_COUNCIL.choose(state, "relief", "miller_credit").is_empty()
		and state.state_treasury == treasury and int(state.resources["grain"]) == grain,
		"Обоз мельника идёт к Гавриле и создаёт реальный долг без фиктивного прироста княжеских ресурсов")
	var delivery: Dictionary = state.facts.get("autumn_relief_detail", {})
	_expect(delivery.get("status") == "delivered_on_credit" and delivery.get("future_cost") == StoryTimeline.RURAL_GRAIN_SHARE
		and not AUTUMN_COUNCIL.case_for(state, "miller_bill").is_empty() and AUTUMN_COUNCIL.pending_count(state) == pending,
		"Подтверждённая доставка закрывает просьбу старост и открывает отдельный счёт, сохраняя число незаконченных дел")
	state = WorldState.from_data(state.to_data())
	var poor := WorldState.from_data(state.to_data())
	poor.state_treasury = 0
	var before := poor.to_data()
	_expect(not AUTUMN_COUNCIL.case_for(poor, "miller_bill").get("options", {}).get("pay_now", {}).get("enabled", true)
		and AUTUMN_COUNCIL.choose(poor, "miller_bill", "pay_now").is_empty() and poor.to_data() == before,
		"Невозможная оплата счёта не должна обнулять долг или добавлять квитанцию")
	for choice: String in ["pay_now", "first_receipts"]:
		var branch := WorldState.from_data(state.to_data())
		var summer := branch.campaign_outcome.to_data()
		treasury = branch.state_treasury
		grain = int(branch.resources["grain"])
		var cost := int(branch.facts["autumn_relief_detail"]["future_cost"])
		_expect(not AUTUMN_COUNCIL.choose(branch, "miller_bill", choice).is_empty(), "Счёт допускает немедленный расчёт или назначение первых пошлин")
		_expect(branch.state_treasury == treasury - (cost if choice == "pay_now" else 0) and int(branch.resources["grain"]) == grain,
			"Мельник получает ровно договорную оплату; обещанные пошлины ещё не означают расход или повторную доставку")
		_expect(branch.facts["autumn_relief_detail"].get("payment") == ("paid" if choice == "pay_now" else "first_receipts")
			and branch.campaign_outcome.to_data() == summer, "Оплата и назначение будущих поступлений хранят разные состояния, не переписывая лето")
		branch = WorldState.from_data(branch.to_data())
		before = branch.to_data()
		_expect(AUTUMN_COUNCIL.case_for(branch, "miller_bill").has("record")
			and AUTUMN_COUNCIL.choose(branch, "miller_bill", choice).is_empty() and branch.to_data() == before,
			"Оплаченный или урегулированный счёт не должен повторно списывать деньги после загрузки")

func _test_miron_hearing_promise_can_be_kept_or_repaired() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 7:
		state.advance_period()
	var unpromised := WorldState.from_data(state.to_data())
	_expect(not state.conversations.choose(state, "miron", "hear_in_public").is_empty(),
		"Игрок может пообещать Мирону лично выслушать тех, кто пожаловался")
	var rural := state.factions["rural"] as FactionState
	var before := rural.disposition
	var fulfilled := WorldState.from_data(state.to_data())
	fulfilled.story_timeline.choose(fulfilled, "market_speech", "answer")
	_expect((fulfilled.factions["rural"] as FactionState).disposition == before + 2,
		"Когда просители выступили при князе, старосты должны запомнить, что обещание исполнено")
	var repairs := {"miron_hear_at_court": "heard_at_court", "miron_file_separately": "filed_separately"}
	for market_choice: String in ["listen", "disperse", "neglected"]:
		var branch := WorldState.from_data(state.to_data())
		if market_choice != "neglected":
			branch.story_timeline.choose(branch, "market_speech", market_choice)
		if market_choice == "listen":
			_expect((branch.factions["rural"] as FactionState).disposition == before - 1,
				"После тайного визита старосты всё ещё ждут обещанного открытого ответа")
		_expect(not POLITICAL_BRIEF.miron_pledge_open(branch), "Мирон даст сторонам время после площади")
		while branch.calendar.cycle < 9:
			branch.advance_period()
		_expect(POLITICAL_BRIEF.miron_pledge_open(branch) and branch.period_report.get("miron_pledge", false),
			"Если обещанный разговор не состоялся, Мирон должен вернуться к нему в девятом периоде")
		for option_id: String in repairs:
			var played := WorldState.from_data(branch.to_data())
			var reply: String = played.conversations.choose(played, "miron", option_id)
			_expect(not reply.is_empty() and played.facts.get("miron_pledge_repair") == repairs[option_id] and not POLITICAL_BRIEF.miron_pledge_open(played),
				"Выбранный способ принять жалобы должен дать реплику и закрыть повторный выбор")
			played = WorldState.from_data(played.to_data())
			_expect(not POLITICAL_BRIEF.miron_pledge_open(played) and not played.facts.get("miron_public_witnesses", false),
				"Загрузка сохраняет решение, приглашать старшин нужно отдельно")
			if market_choice != "listen":
				_expect(("public_witnesses" in played.conversations.available_options("miron", played)) == (option_id == "miron_hear_at_court"),
					"После разгона или пропуска новая встреча со старшинами возможна, если просителей выслушали вместе")
			if market_choice == "disperse":
				_test_miron_hearing_payoff(played, option_id == "miron_hear_at_court")
		while branch.advance_period():
			pass
		_expect(str(branch.campaign_outcome.obligations).contains("Жалобы, которые Мирон обещал передать"),
			"Просьба должна остаться открытой в эпилоге, когда её так и не приняли")
	unpromised.story_timeline.choose(unpromised, "market_speech", "disperse")
	while unpromised.calendar.cycle < 9:
		unpromised.advance_period()
	while fulfilled.calendar.cycle < 9:
		fulfilled.advance_period()
	_expect(not POLITICAL_BRIEF.miron_pledge_open(unpromised) and not POLITICAL_BRIEF.miron_pledge_open(fulfilled),
		"Мирон не должен заново предъявлять обещание, которого не было или которое уже сдержали")

func _test_miron_hearing_payoff(state: WorldState, heard_together: bool) -> void:
	if heard_together:
		_expect(not state.conversations.choose(state, "miron", "public_witnesses").is_empty(),
			"После разговора можно отдельно договориться о сверке ночных приказов при свидетелях")
	while state.calendar.cycle < 16:
		state.advance_period()
	state.story_timeline.choose(state, "divided_command", "joint")
	state.advance_period()
	state.story_timeline.choose(state, "night_of_second_seal", "expose")
	var night := state.story_timeline.outcome("night_of_second_seal")
	_expect(night.contains("Мирон привёл на площадь двух цеховых старшин") == heard_together,
		"Подготовленные старшины должны появляться при оглашении ночных приказов")
	while state.advance_period():
		pass
	var ending := str(state.campaign_outcome.summary_lines)
	var cue := "Судья выслушал троих просителей" if heard_together else "Писец принял жалобы по отдельности"
	_expect(ending.contains(cue) and ending.contains("требовали две подписи")
		and ending.contains("Двое цеховых старшин") == heard_together,
		"Эпилог должен показывать, как приняли жалобы, кто проверял приказы и как действовал штаб")
	_expect(not str(state.campaign_outcome.obligations).contains("Жалобы, которые Мирон обещал передать"),
		"Принятые жалобы уже не должны числиться среди невыполненных обещаний")

func _test_political_directions_record_actual_reactions() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 17:
		state.advance_period()
	_expect(state.conversations.choose(state, "miron", "ask_open_register").is_empty(),
		"Совет об открытом реестре не должен опережать ночное столкновение")
	state.story_timeline.choose(state, "night_of_second_seal", "capital")
	state.advance_period()
	var fatigue := state.ruler_fatigue
	var contacts := {"miron": "ask_open_register", "secretary": "ask_mercy_for_testimony", "daren": "ask_closed_inquiry"}
	for person_id: String in contacts:
		_expect(not state.conversations.choose(state, person_id, contacts[person_id]).is_empty(),
			"После ночного дела советник должен объяснить свою позицию")
	_expect(state.ruler_fatigue == fatigue and not state.facts.has("new_rule"),
		"Такие вопросы не меняют указ и не добавляют усталость")
	var by_choice := {"law": ["nobility", "guilds"], "mercy": ["clergy", "rural"], "purge": ["guilds", "military"]}
	for choice_id: String in by_choice:
		var branch := WorldState.from_data(state.to_data())
		_expect(branch.story_timeline.choose(branch, "new_rule", choice_id) and not COUNCIL_VERDICT.terms(branch).is_empty(),
			"После любого нового порядка слушание остаётся отдельным решением")
		var reactions: Array = branch.story_timeline.resolved["new_rule"].get("reactions", [])
		var groups := reactions.map(func(reaction: Dictionary) -> Variant: return reaction["faction_id"])
		_expect(groups == by_choice[choice_id], "У разных указов должны быть разные реальные отклики групп")
		for reaction: Dictionary in reactions:
			_expect(reaction["reason"] == (branch.factions[reaction["faction_id"]] as FactionState).latest_reaction(),
				"Квитанция должна показывать фактическую реакцию, записанную при выборе")
		_expect(not branch.story_timeline.choose(branch, "new_rule", choice_id)
			and branch.conversations.choose(branch, "miron", "ask_open_register").is_empty(),
			"Повторное принятие указа и подготовительный разговор закрываются")
		branch = WorldState.from_data(branch.to_data())
		var record := branch.story_timeline.resolved_history().filter(func(entry: Dictionary) -> bool: return entry["event_id"] == "new_rule")
		_expect(record.size() == 1 and record[0].get("reactions", []) == reactions,
			"После загрузки в летописи должны остаться отклики на выбранный указ")
		branch.advance_period()
		for reaction: Dictionary in reactions:
			_expect(reaction in branch.period_report.get("faction_reactions", []),
				"Отклики на решение должны попасть в подробности сводки")

func _test_location_conversations_are_stateful() -> void:
	var state := WorldState.new()
	var people: Array[String] = state.conversations.people_at("castle", state)
	_expect(people == ["spouse", "sister", "secretary", "borin"], "В тронном зале должны находиться четыре постоянных собеседника")
	var trust_before := (state.characters["spouse"] as CharacterState).trust
	var response: String = state.conversations.choose(state, "spouse", "share")
	_expect(not response.is_empty(), "Личный разговор должен возвращать осмысленный ответ")
	_expect((state.characters["spouse"] as CharacterState).trust == trust_before + 2, "Разговор должен менять отношение персонажа")
	_expect("share" not in state.conversations.available_options("spouse"), "Обсуждённая тема не должна сразу повторяться")
	var restored := WorldState.from_data(state.to_data())
	_expect("share" not in restored.conversations.available_options("spouse"), "Память разговора должна сохраняться вместе с кампанией")
	_expect(restored.conversations.last_response("spouse") == response, "Повторная встреча после загрузки должна напоминать последний ответ")
	_expect(state.conversations.people_at("temple", state) == ["chaplain"], "До встречи в храме должен быть только настоятель")
	state.facts["savva_fate"] = "in_guard_custody"
	_expect("savva" not in state.conversations.people_at("temple", state), "Арестованный Савва не должен появляться во дворе храма")
	state.facts["savva_fate"] = "voluntary_witness"
	_expect("savva" in state.conversations.people_at("temple", state), "Добровольный свидетель должен быть доступен после встречи")
	state.facts["vardan_stance"] = "open_enemy"
	_expect(state.conversations.people_at("embassy", state) == ["envoy"], "Объявленный враг не должен ждать князя во дворе послов")
	state.facts["vardan_stance"] = "inside_council"
	_expect("vardan" in state.conversations.people_at("embassy", state), "После сделки Вардан должен быть доступен для разговора")
	_expect(state.conversations.choose(state, "aglaia", "guest").is_empty(), "Нельзя обсуждать приезжего до получения зацепки")
	state.facts["aglaia_grey_guest"] = true
	_expect(not state.conversations.choose(state, "aglaia", "guest").is_empty(), "Полученная зацепка должна открывать вопрос о приезжем")

func _test_calendar_has_eighteen_cycles() -> void:
	var calendar := CampaignCalendar.new()
	var advances := 0
	while calendar.advance():
		advances += 1
	_expect(advances == 18, "Демоверсия должна содержать 18 переходов, получено %d" % advances)
	_expect(calendar.is_demo_complete(), "Календарь должен завершить демоверсию")

func _test_failed_spending_is_atomic() -> void:
	var state := WorldState.new()
	var before := state.state_treasury
	_expect(not state.spend_state(before + 1, "невозможный расход"), "Недоступный расход должен быть отклонён")
	_expect(state.state_treasury == before, "Отклонённый расход не должен менять казну")
	_expect(state.consequence_log.is_empty(), "Отклонённый расход не должен попадать в журнал")

func _test_grain_investigation_uses_delegate_method() -> void:
	var state := WorldState.new()
	_expect(state.assign_grain_investigation("captain"), "Капитан должен принимать поручение")
	_expect(not state.assign_grain_investigation("agent"), "Одно дело нельзя одновременно поручить второму человеку")
	_expect(state.grain_crisis.stage == GrainCrisis.Stage.INVESTIGATING, "Расследование должно начаться")
	state.advance_period()
	_expect(state.grain_crisis.stage == GrainCrisis.Stage.FINDINGS_READY, "Капитан должен вернуться через один цикл")
	_expect(state.grain_crisis.findings.back().contains("дорога"), "Военный должен сообщить о дороге и охране")

func _test_opening_decision_is_composite_and_atomic() -> void:
	var state := WorldState.new()
	var decision := state.opening_decision
	_expect(decision.choose_funeral("solemn"), "Должен приниматься план похорон")
	_expect(decision.choose_grain("full"), "Должен приниматься способ помощи")
	decision.choose_funding("state")
	var gold_before := state.state_treasury
	var grain_before := int(state.resources["grain"])
	_expect(decision.resolve(state), "Составное решение с достаточными ресурсами должно выполняться")
	_expect(state.state_treasury == gold_before - 12, "Казна должна оплатить церемонию и обоз")
	_expect(int(state.resources["grain"]) == grain_before - 18, "Большой обоз должен расходовать зерно")
	_expect(not decision.resolve(state), "Решение нельзя выполнить повторно")
	_expect(state.state_treasury == gold_before - 12, "Повтор не должен списывать деньги")

	var poor_state := WorldState.new()
	poor_state.family_treasury = 2
	poor_state.opening_decision.choose_funeral("grand")
	poor_state.opening_decision.choose_grain("purchase")
	poor_state.opening_decision.choose_funding("family")
	var family_before := poor_state.family_treasury
	_expect(not poor_state.opening_decision.resolve(poor_state), "Недостаток личных денег должен блокировать подпись")
	_expect(poor_state.family_treasury == family_before, "Отклонённое решение не должно менять личные средства")

func _test_opening_decision_creates_social_memory() -> void:
	var state := WorldState.new()
	var spouse: CharacterState = state.characters["spouse"]
	var sister: CharacterState = state.characters["sister"]
	var rural: FactionState = state.factions["rural"]
	var spouse_trust_before := spouse.trust
	var rural_before := rural.disposition
	state.opening_decision.choose_funeral("grand")
	state.opening_decision.choose_grain("defer")
	state.opening_decision.choose_funding("family")
	_expect(state.opening_decision.resolve(state), "Решение из личных средств должно выполняться")
	_expect(spouse.memories.size() == 2, "Супруга должна помнить похороны и расход семейных денег")
	_expect(spouse.trust < spouse_trust_before, "Расход семейных денег без отдельного согласования должен снижать доверие")
	_expect(sister.memories.size() == 1, "Сестра должна запомнить ответ голодающей области")
	_expect(rural.disposition < rural_before, "Откладывание помощи должно ухудшать отношение области")
	_expect(state.opening_decision.observed_reactions(state).size() == 3, "Игрок должен получить краткие наблюдаемые реакции")

func _test_followup_conversation_remembers_response() -> void:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("solemn")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.choose_funding("family")
	state.opening_decision.resolve(state)
	_expect(state.opening_followup.status == OpeningFollowup.Status.AVAILABLE, "После решения должен открыться личный разговор")
	_expect(state.opening_followup.actor_id == "spouse", "Расход семейных средств должна обсудить супруга")
	var before := (state.characters["spouse"] as CharacterState).memories.size()
	_expect(state.opening_followup.choose(state, "apologize"), "Доступный ответ должен завершать разговор")
	_expect((state.characters["spouse"] as CharacterState).memories.size() == before + 1, "Ответ должен остаться в памяти собеседника")
	_expect(not state.opening_followup.choose(state, "duty"), "Нельзя ответить в завершённом разговоре второй раз")

func _test_opening_context_branches_into_second_seal_story() -> void:
	for choice_id: String in OpeningDecision.FUNERAL_PLANS:
		_expect(not str(OpeningDecision.FUNERAL_PLANS[choice_id].get("description", "")).is_empty(), "План похорон %s должен объяснять содержание решения" % choice_id)
	for choice_id: String in OpeningDecision.GRAIN_RESPONSES:
		_expect(not str(OpeningDecision.GRAIN_RESPONSES[choice_id].get("description", "")).is_empty(), "Ответ области %s должен объяснять практический смысл" % choice_id)

	var delayed := WorldState.new()
	delayed.opening_decision.choose_funeral("solemn")
	delayed.opening_decision.choose_grain("defer")
	delayed.opening_decision.choose_funding("state")
	_expect(delayed.opening_decision.resolve(delayed), "Решение дождаться проверки должно выполняться")
	_expect(delayed.opening_followup.spoken_text.contains("уехали без зерна"), "Лада должна обсуждать конкретный отказ в помощи")
	_expect("verify_first" in delayed.opening_followup.response_ids, "Ответы Ладе должны соответствовать задержке обоза")

	var relieved := WorldState.new()
	relieved.opening_decision.choose_funeral("solemn")
	relieved.opening_decision.choose_grain("partial")
	relieved.opening_decision.choose_funding("state")
	_expect(relieved.opening_decision.resolve(relieved), "Частичная помощь должна выполняться")
	_expect(relieved.opening_followup.spoken_text.contains("отправляешь зерно"), "Лада должна признавать уже принятое решение о помощи")
	_expect("investigate" in relieved.opening_followup.response_ids, "После помощи разговор должен вести к расследованию недостачи")
	relieved.advance_period()
	var roof := relieved.story_timeline.contextual_definition(relieved, "granary_roof")
	var roof_text := str(roof["summary"])
	_expect(roof_text.contains("Ближние деревни уже получили восемь мер") and roof_text.contains("остались мешки для других выдач"),
		"Протечка должна угрожать оставшемуся запасу после доставки обоза")
	relieved.advance_period()
	_expect("dead_prince_order" in relieved.story_timeline.available_events(relieved.calendar.cycle), "На третьем цикле должен появляться приказ с печатью умершего князя")
	_expect(relieved.story_timeline.choose(relieved, "dead_prince_order", "quiet"), "Должно быть можно начать тихое расследование второй печати")
	_expect(str(relieved.facts.get("second_seal_investigation", "")) == "quiet", "Выбор должен сохранять направление расследования")

func _test_lowland_wagons_reserve_supplies_and_close_once() -> void:
	var state := WorldState.new()
	_expect(not LOWLAND_RELIEF.available(state), "Дело об обозе не должно открываться до первых распоряжений")
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.resolve(state)
	_expect(not LOWLAND_RELIEF.available(state), "Маршруты обоза должны открываться со второго периода")
	state.advance_period()
	_expect(LOWLAND_RELIEF.available(state), "После частичной выдачи Гавриле нужен следующий обоз")
	_expect(LOWLAND_RELIEF.tracking(state).get("stops") == ["granary"], "До взвешивания указатель направляет к Марте")
	_expect(LOWLAND_RELIEF.case_for(state, "borin").is_empty(), "Посторонний придворный не должен предлагать способы доставки")
	_expect(LOWLAND_RELIEF.choose(state, "granary_keeper", "relief_send_court").is_empty(), "Нельзя отправить княжеские подводы до взвешивания")
	_expect(LOWLAND_RELIEF.choose(state, "zlata", "relief_send_river").is_empty(), "Речной договор нельзя заключить с Яриной")
	var saved := state.to_data()
	for route: String in ["court", "guild"]:
		var branch := WorldState.from_data(saved)
		var person := "granary_keeper" if route == "court" else "zlata"
		var gold := branch.state_treasury
		var grain := int(branch.resources["grain"])
		var wood := int(branch.resources["wood"])
		if route == "court":
			_expect(not LOWLAND_RELIEF.choose(branch, person, "relief_weigh").is_empty(), "Марта должна записать вес запасов")
			branch = WorldState.from_data(branch.to_data())
			_expect(branch.state_treasury == gold and branch.resources["grain"] == grain, "Взвешивание не должно списывать запасы")
			_expect((LOWLAND_RELIEF.case_for(branch, person)["options"] as Dictionary).has("relief_send_court"), "После загрузки взвешивание должно открывать отправку")
			_expect(LOWLAND_RELIEF.tracking(branch).get("stops") == ["granary", "market", "embassy"], "После взвешивания указатель должен показать три места отправки")
		var option := "relief_send_%s" % route
		_expect(not LOWLAND_RELIEF.choose(branch, person, option).is_empty(), "Выбранный обоз должен отправиться")
		_expect(branch.state_treasury == gold - (2 if route == "court" else 0)
			and branch.resources["grain"] == grain - 6 and branch.resources["wood"] == wood - (3 if route == "guild" else 0),
			"Подводы списывают только ресурсы для выбранного маршрута")
		branch = WorldState.from_data(branch.to_data())
		_expect(LOWLAND_RELIEF.choose(branch, person, option).is_empty()
			and LOWLAND_RELIEF.choose(branch, "vardan", "relief_send_river").is_empty(), "Один заказ должен закрыть все пути повторной отправки")
		var arrival := 3 if route == "court" else 4
		while branch.calendar.cycle < arrival:
			_expect(not bool((branch.facts.get("lowland_relief", {}) as Dictionary).get("delivered", false)), "Обоз не должен прибывать раньше назначенного периода")
			branch.advance_period()
		_expect((branch.facts.get("lowland_relief", {}) as Dictionary).get("delivered") == true, "Обоз должен прибыть в свой срок после загрузки")
		_expect(str(branch.period_report["notes"]).contains("Зерно у Гаврилы"), "Вести о доставке должны появляться в сводке")
		branch.advance_period()
		branch.advance_period()
		branch = WorldState.from_data(branch.to_data())
		_expect(LOWLAND_RELIEF.tracking(branch).get("stage") == "receipt", "К расписке можно вернуться после других дел и загрузки")
		_expect(LOWLAND_RELIEF.choose(branch, "granary_keeper", "relief_read_receipt").contains("шесть мер"), "Подтверждение доставки должно ждать у Марты")
		_expect(not LOWLAND_RELIEF.available(branch) and not branch.facts.has("vardan_relief_leverage"), "Наземные подводы закрывают дело без речного долга")
		_expect(not branch.facts.has("bridge_receipt_found"), "Новая доставка не должна раскрывать бумаги пропавшего зимнего обоза")
	var poor := WorldState.from_data(saved)
	poor.resources["wood"] = 2
	var grain := int(poor.resources["grain"])
	_expect(LOWLAND_RELIEF.choose(poor, "zlata", "relief_send_guild").is_empty() and poor.resources["grain"] == grain,
		"Нехватка дерева не должна частично списывать зерно")
	var full := WorldState.new()
	full.opening_decision.choose_funeral("modest")
	full.opening_decision.choose_grain("full")
	full.opening_decision.resolve(full)
	full.advance_period()
	_expect(not LOWLAND_RELIEF.available(full), "Деревни, которым уже отправили полный обоз, не требуют повторной выдачи")
	while state.calendar.cycle < 6:
		state.advance_period()
	_expect(not LOWLAND_RELIEF.available(state) and LOWLAND_RELIEF.choose(state, "vardan", "relief_send_river").is_empty(), "После крайнего срока отправку нельзя согласовать")
	_expect(str(state.period_report["notes"]).contains("Гаврила больше не ждёт обоз"), "Если князь тянет со сроком, решение деревень должно попасть в сводку")

func _test_lowland_river_credit_matures_after_delivery() -> void:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("defer")
	state.opening_decision.resolve(state)
	state.advance_period()
	state.state_treasury = 0
	state.resources["grain"] = 0
	_expect(not LOWLAND_RELIEF.choose(state, "vardan", "relief_send_river").is_empty(), "Вардан должен доставлять собственное зерно в долг")
	_expect(state.state_treasury == 0 and state.resources["grain"] == 0 and not state.facts.has("vardan_relief_leverage"),
		"Договор не списывает запасы и не даёт влияния до прибытия")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	_expect(state.facts.get("vardan_relief_leverage") == "supplied", "После доставки деревни должны знать, кто выдал зерно")
	_expect((state.facts.get("lowland_relief", {}) as Dictionary).get("credit") == "open", "После доставки должен появиться счёт")
	var highlights := str(state.period_report.get("highlights", []))
	_expect(highlights.contains("расписка Гаврилы") and highlights.contains("Вардан ждёт 5 монет до середины апреля"),
		"Краткая сводка о доставке должна сразу показать расписку и срок расчёта")
	_expect(LOWLAND_RELIEF.choose(state, "vardan", "relief_repay").is_empty(), "Пустая казна не должна закрывать долг")
	var snapshot := state.to_data()
	var paid := WorldState.from_data(snapshot)
	paid.state_treasury = 5
	_expect(not LOWLAND_RELIEF.choose(paid, "vardan", "relief_repay").is_empty() and paid.state_treasury == 0,
		"Расплата должна списать пять монет")
	paid = WorldState.from_data(paid.to_data())
	paid.state_treasury = 5
	_expect(LOWLAND_RELIEF.choose(paid, "vardan", "relief_repay").is_empty() and paid.state_treasury == 5,
		"Закрытый счёт не должен оплачиваться повторно после загрузки")
	_expect(paid.facts.get("vardan_relief_leverage") == "supplied" and LOWLAND_RELIEF.case_for(paid, "vardan").is_empty(),
		"Расплата освобождает причал, а память о помощи остаётся")
	var consent := WorldState.from_data(snapshot)
	_expect(not LOWLAND_RELIEF.choose(consent, "vardan", "relief_grant_berth").is_empty()
		and consent.facts.get("vardan_relief_leverage") == "berth" and LOWLAND_RELIEF.case_for(consent, "vardan").is_empty(),
		"Личное согласие на приоритет у причала должно закрывать счёт")
	while state.calendar.cycle < 5:
		state.advance_period()
	_expect(LOWLAND_RELIEF.available(state), "В последний день долг ещё можно оплатить")
	_expect(LOWLAND_RELIEF.tracking(state).get("stops") == ["embassy"], "В последний день указатель должен напомнить о расчёте")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	_expect(state.facts.get("vardan_relief_leverage") == "berth" and LOWLAND_RELIEF.tracking(state).get("stage") == "receipt",
		"Просрочка должна запустить заранее согласованный приоритет у причала")
	_expect(not LOWLAND_RELIEF.choose(state, "granary_keeper", "relief_read_receipt").is_empty() and not LOWLAND_RELIEF.available(state),
		"Закрытый счёт должен оставить расписку, а её чтение завершает дело")
	state.advance_period()
	var market := state.story_timeline.contextual_definition(state, "market_speech")
	_expect(str(market["summary"]).contains("его лодки теперь пропускают к причалу первыми"),
		"На рынке должны услышать о приоритете, который дал князь")
	while state.calendar.cycle < 15:
		state.advance_period()
	var bargain := state.story_timeline.contextual_definition(state, "vardan_offer")
	_expect(str(bargain["summary"]).contains("дали моим лодкам место"), "Вардан должен помнить, что князь дал ему причал")
	state.story_timeline.choose(state, "vardan_offer", "refuse")
	_expect(state.story_timeline.outcome("vardan_offer").contains("Весной мне отвечали его лодочники"),
		"Отказ в совете должен вернуться вопросом Гаврилы о следующей доставке")

func _test_story_events_unlock_and_resolve_once() -> void:
	var state := WorldState.new()
	_expect(state.story_timeline.available_events(state.calendar.cycle).is_empty(), "Событие не должно открываться раньше срока")
	state.advance_period()
	var available := state.story_timeline.available_events(state.calendar.cycle)
	_expect(available == ["granary_roof"], "На втором цикле должна открыться протечка амбара")
	var treasury_before := state.state_treasury
	_expect(state.story_timeline.choose(state, "granary_roof", "repair"), "Доступное событие должно принимать решение")
	_expect(state.state_treasury == treasury_before - 5, "Срочный ремонт должен оплачиваться из казны")
	_expect(not state.story_timeline.choose(state, "granary_roof", "inspect"), "Решённое событие нельзя разыграть повторно")
	_expect(state.story_timeline.available_events(state.calendar.cycle).is_empty(), "Решённое событие должно исчезать из очереди")
	var poor_state := WorldState.new()
	poor_state.state_treasury = 2
	poor_state.advance_period()
	_expect(not poor_state.story_timeline.choose(poor_state, "granary_roof", "repair"), "Недоступный платный вариант должен блокироваться")
	_expect(poor_state.state_treasury == 2, "Отклонённый вариант не должен списывать часть суммы")
	_expect(poor_state.story_timeline.choose(poor_state, "granary_roof", "inspect"), "При нехватке денег должен оставаться осмысленный бесплатный путь")

func _test_act_two_characters_remember_causal_choices() -> void:
	var workshop := WorldState.new()
	while workshop.calendar.cycle < 4:
		workshop.advance_period()
	_expect(workshop.story_timeline.choose(workshop, "smiths_dispute", "mediate"), "На четвёртом цикле должна открываться проверка оружейного двора")
	_expect(bool(workshop.facts.get("zlata_met", false)), "Проверка счетов должна знакомить игрока со Яриной")
	_expect((workshop.characters["zlata"] as CharacterState).respect == 10, "Ярина должна запомнить доверенную ей независимую проверку")
	var missing_order := WorldState.from_data(workshop.to_data())
	missing_order.facts["second_seal_investigation"] = "trail_cold"
	missing_order.advance_period()
	_expect(missing_order.facts.get("missing_armory_payment", false) and not _reports_contain(missing_order.story_timeline, "одной рукой"),
		"Без копии грамоты Ярина может найти платёж, но Мареку не с чем сверить росчерк")
	workshop.facts["second_seal_investigation"] = "quiet"
	workshop.advance_period()
	_expect(bool(workshop.facts.get("missing_armory_payment", false)), "Проверка Ярины должна через ход найти пропавший платёж")
	_expect(_reports_contain(workshop.story_timeline, "одной рукой"), "Отчёт Ярины должен логично связать платёж с поддельным приказом")

	var letter := WorldState.new()
	while letter.calendar.cycle < 5:
		letter.advance_period()
	var compared := WorldState.from_data(letter.to_data())
	compared.story_timeline.choose(compared, "aglaia_letter", "question")
	compared.advance_period()
	_expect(str(SEAL_CASE_FILE.entries(compared)).contains("Два показания") and not compared.facts.has("aglaia_guest_alias"),
		"Раздельные показания должны раскрывать расхождение без имени приезжего")
	_expect(letter.story_timeline.choose(letter, "aglaia_letter", "deal"), "Дело письма должно позволять заключить частную сделку с Аглаей")
	_expect((letter.characters["aglaia"] as CharacterState).trust == 4, "Аглая должна помнить оказанное доверие")
	letter.advance_period()
	_expect(bool(letter.facts.get("aglaia_grey_guest", false)), "Аглая должна через ход передать обещанное имя")
	_expect(_reports_contain(letter.story_timeline, "северными монетами"), "Сведения Аглаи должны давать конкретную зацепку, а не абстрактную награду")
	var alias := str(letter.facts.get("aglaia_guest_alias", ""))
	_expect(not alias.is_empty() and str(SEAL_CASE_FILE.entries(letter)).contains(alias), "Имя со слов Аглаи должно попадать в досье")

	var speech := WorldState.new()
	while speech.calendar.cycle < 7:
		speech.advance_period()
	_expect(speech.story_timeline.choose(speech, "market_speech", "disperse"), "Мирное собрание должно допускать силовой разгон")
	var miron := speech.characters["miron"] as CharacterState
	_expect(miron.grievance == 8 and miron.resentment == 8, "Мирон должен накапливать конкретную обиду после разгона")
	var restored := WorldState.from_data(speech.to_data())
	var restored_miron := restored.characters["miron"] as CharacterState
	_expect(restored_miron.grievance == 8, "Причина будущего конфликта Мирона должна сохраняться")
	_expect(restored.characters.size() >= WorldState.CORE_CAST.size(), "Сохранение должно содержать полный постоянный состав персонажей")

func _test_aglaia_talk_follows_the_forged_order() -> void:
	var state := WorldState.new()
	var introduction: String = state.conversations.begin_visit("aglaia", state)
	_expect(introduction.contains("Аглая Лис") and introduction.contains("Дом семи фонарей"), "При знакомстве князь должен услышать имя и занятие Аглаи")
	var known := WorldState.from_data(state.to_data())
	_expect(known.conversations.begin_visit("aglaia", known).is_empty(), "Аглая не должна представляться повторно после загрузки")
	_expect(state.conversations.decision_cases("aglaia", state).is_empty(), "На первом ходу Аглая не должна требовать беседы без повода")
	_expect(state.conversations.decision_cases("borin", state).is_empty(), "Сверку казначейских книг не нужно открывать в день похорон")
	while state.calendar.cycle < 3:
		state.advance_period()
	_expect(state.conversations.decision_cases("aglaia", state).is_empty(), "Одной даты недостаточно, пока князь не начал проверять грамоту")
	_expect(state.story_timeline.choose(state, "dead_prince_order", "quiet"), "Проверка спорной грамоты должна иметь начало")
	var cases: Array[Dictionary] = state.conversations.decision_cases("aglaia", state)
	_expect(cases.size() == 1 and str(cases[0]["brief"]).contains("Милену") and str(cases[0]["brief"]).contains("заверить копию накладной"), "Первая просьба должна объяснять, кто что услышал и зачем нужно поговорить")
	_expect(not state.conversations.choose(state, "aglaia", "meet_with_witness").is_empty(), "Аглае можно предложить беседу при писце")
	while state.calendar.cycle < 5:
		state.advance_period()
	var letter := str(state.story_timeline.contextual_definition(state, "aglaia_letter")["summary"])
	_expect(letter.contains("Милену") and letter.contains("письмо") and letter.contains("номера накладных")
		and letter.contains("Марек") and letter.contains("выдать мешки"),
		"Когда появляется письмо, игрок должен узнать у кого оно было, что в нём нашли и что Марек проверяет")

func _reports_contain(timeline: StoryTimeline, fragment: String) -> bool:
	for report: Dictionary in timeline.reports:
		if str(report.get("title", "")).contains(fragment) or str(report.get("text", "")).contains(fragment):
			return true
	return false

func _test_middle_act_connects_clues_family_and_fathers_legacy() -> void:
	var state := WorldState.new()
	state.facts["missing_armory_payment"] = true
	state.facts["aglaia_grey_guest"] = true
	while state.calendar.cycle < 9:
		state.advance_period()
	var chapel := state.story_timeline.contextual_definition(state, "savva_at_chapel")
	_expect(str(chapel.get("summary", "")).contains("оружейной ведомости") and str(chapel.get("summary", "")).contains("северные монеты"), "Встреча с Саввой должна явно собирать ранее найденные улики")
	_expect(state.story_timeline.choose(state, "savva_at_chapel", "safe_passage"), "Савве должно быть можно гарантировать безопасный допрос")
	_expect(str(state.facts.get("second_seal_holder", "")) == "vardan", "Показания Саввы должны логично вывести расследование на Вардана")
	_expect((state.characters["savva"] as CharacterState).trust == 6, "Добровольная явка должна улучшать доверие Саввы с учётом исходного отношения")
	while state.calendar.cycle < 11:
		state.advance_period()
	_expect(state.story_timeline.choose(state, "family_warning", "double_guard"), "Угроза семье должна давать защитный вариант без использования ребёнка как приманки")
	_expect(str(state.facts.get("family_security", "")) == "new_guard", "Решение по семье должно сохраняться для дальнейшей развилки")
	state.advance_period()
	_expect(state.calendar.cycle == 12 and state.story_timeline.choose(state, "tikhon_pump", "field_test"), "Пустой период должен быть заполнен практическим испытанием Тихона")
	_expect(str(state.facts.get("tikhon_pump", "")) == "field_tested", "Испытание изобретения должно давать измеримый, но не идеальный результат")
	while state.calendar.cycle < 13:
		state.advance_period()
	_expect(state.story_timeline.choose(state, "fathers_ledger", "inner_circle"), "Книгу отца должно быть можно передать узкому кругу")
	_expect((state.characters["spouse"] as CharacterState).trust == 31, "Доверие Аделы должно учитывать и охрану семьи, и доверенную тайну")
	state.advance_period()
	_expect(state.calendar.cycle == 14 and state.story_timeline.choose(state, "aglaia_invitation", "decline"), "Личный соблазн должен позволять осознанно выбрать семью вместо разведывательной выгоды")
	_expect((state.characters["spouse"] as CharacterState).trust == 35, "Проведённый с семьёй вечер должен быть значимым для отношений, а не пустой кнопкой")
	while state.calendar.cycle < 15:
		state.advance_period()
	var offer := state.story_timeline.contextual_definition(state, "vardan_offer")
	_expect(str(offer.get("summary", "")).contains("Я могу рассказать, когда и у кого была печать") and str(offer.get("summary", "")).contains("если он ещё жив"), "Защищённый Савва должен предложить свои показания, не зная судьбы брата")
	_expect(state.story_timeline.choose(state, "vardan_offer", "refuse"), "Игрок должен иметь возможность отказаться легализовать власть Вардана")
	state.advance_period()
	_expect(state.calendar.cycle == 16 and state.story_timeline.choose(state, "divided_command", "joint"), "Перед кризисом игрок должен сам определить цепь командования")
	while state.calendar.cycle < 17:
		state.advance_period()
	var crisis := state.story_timeline.contextual_definition(state, "night_of_second_seal")
	_expect(str(crisis.get("summary", "")).contains("Подпись Радомира есть. Моей нет") and str(crisis.get("summary", "")).contains("склад"), "Финальный кризис должен связать ложные распоряжения со складами и выбранной цепью командования")
	_expect(state.story_timeline.choose(state, "night_of_second_seal", "capital"), "В финальном кризисе должно быть можно разделить командование с Радомиром")
	_expect(str(state.facts.get("second_seal_crisis", "")) == "capital_held", "Финальный выбор должен сохранять конкретный исход для эпилога")
	_expect((state.characters["radomir"] as CharacterState).trust == 32, "Доверие Радомира должно учитывать и допуск к книге отца, и самостоятельное командование границей")
	state.advance_period()
	_expect(state.calendar.cycle == 18 and state.story_timeline.choose(state, "new_rule", "law"), "Последний ход должен решать устройство власти после победы, а не обрываться сразу после боя")
	_expect(str(state.facts.get("new_rule", "")) == "public_law", "Финальное политическое решение должно попасть в эпилог")

func _test_chapter_tracks_what_the_prince_can_know() -> void:
	var state := WorldState.new()
	var opening := state.opening_decision
	_expect(opening.choose_funeral("modest") and opening.choose_grain("partial") and opening.choose_funding("state") and opening.resolve(state),
		"Новая кампания должна начинаться с решений о похоронах и новой помощи")
	_expect(state.opening_followup.contextual_spoken_text(state).contains("В зимней книге") and state.opening_followup.choose(state, "investigate"),
		"Лада должна отличать новый обоз от пропавшего зимнего")
	_expect(not state.conversations.choose(state, "envoy", "envoy_written_first").is_empty(), "С Илвой можно заранее выбрать формат будущих переговоров")
	_expect(not str(SEAL_CASE_FILE.entries(state)).contains("Вардан"), "В деле нельзя называть Вардана до показаний")
	var steps: Array[Dictionary] = [
		{"cycle": 2, "choices": {"granary_roof": "inspect"}},
		{"cycle": 3, "choices": {"dead_prince_order": "quiet"}},
		{"cycle": 4, "choices": {"east_gate_witness": "seal", "smiths_dispute": "mediate"}},
		{"cycle": 5, "choices": {"aglaia_letter": "question"}},
		{"cycle": 6, "choices": {"border_courier": "envoy"}},
		{"cycle": 7, "choices": {"market_speech": "listen"}},
		{"cycle": 8, "choices": {"border_consequence": "reopen_talks"}},
		{"cycle": 9, "choices": {"savva_at_chapel": "safe_passage"}},
		{"cycle": 10, "choices": {"grain_restitution": "court", "fever_outbreak": "clinics"}},
		{"cycle": 11, "choices": {"family_warning": "double_guard", "fever_recovery": "well_watch", "northern_terms": "joint_ledger"}},
		{"cycle": 12, "choices": {"tikhon_pump": "field_test", "grain_debt_hearing": "creditor"}},
		{"cycle": 13, "choices": {"rural_repair": "winter_credit", "fathers_ledger": "inner_circle"}},
		{"cycle": 14, "choices": {"aglaia_invitation": "decline", "pump_charter": "open_plans"}},
		{"cycle": 15, "choices": {"vardan_offer": "counterfeit"}},
		{"cycle": 16, "choices": {"divided_command": "joint"}},
		{"cycle": 17, "choices": {"night_of_second_seal": "expose"}},
		{"cycle": 18, "choices": {"new_rule": "law", "north_gate_relief": "families"}}
	]
	for step: Dictionary in steps:
		while state.calendar.cycle < int(step["cycle"]):
			_expect(state.advance_period(), "Кампания должна продвигаться по календарю")
		if state.calendar.cycle == 9:
			state = WorldState.from_data(state.to_data())
			var arrest := WorldState.from_data(state.to_data())
			_expect(arrest.story_timeline.choose(arrest, "savva_at_chapel", "arrest"), "Савву можно взять под стражу")
			arrest.advance_period()
			_expect(not bool(arrest.facts.get("second_seal_order_proof", false)) and "grain_restitution" not in arrest.story_timeline.available_events(10),
				"Без сумки и копии реестра задержание не должно подменять доказательства и открывать склад")
		if state.calendar.cycle == 12:
			_expect(state.facts.get("grain_restitution_result") == "registered", "Суд принимает мешки до рассмотрения долга")
			var public_witness := WorldState.from_data(state.to_data())
			_expect(not public_witness.conversations.choose(public_witness, "zlata", "forge_witness_open").is_empty(), "На открытой сверке Левко узнаваем мастерами")
			_expect(public_witness.facts.get("forge_witness") == "open" and not public_witness.conversations.choose(public_witness, "zlata", "forge_witness_after").is_empty(),
				"За открытым показанием должен следовать разговор о его последствиях")
			_expect(not state.conversations.choose(state, "zlata", "forge_witness_seal").is_empty()
				and state.conversations.choose(state, "zlata", "forge_witness_open").is_empty(),
				"Марек хранит показание Левко отдельно, если ему уже обещали закрытый разговор")
		var choices: Dictionary = step["choices"]
		for event_id: String in choices:
			_expect(state.story_timeline.choose(state, event_id, choices[event_id]), "В этом порядке должно открываться дело %s" % event_id)
	_expect(bool(state.facts.get("second_seal_order_proof", false)) and state.facts.get("second_seal_custody") == "judges",
		"После показаний и обмена у судей должны быть подтверждение подлога и печать")
	_expect(state.facts.get("ilya_reply") == "unconfirmed" and str(SEAL_CASE_FILE.entries(state)).contains("Свидетеля, который видел бы его в лодке"),
		"Расписка после задержания не подтверждает, что Илья действительно переправился")
	_expect(state.facts.get("river_night_help") == "well_crews" and state.story_timeline.outcome("night_of_second_seal").contains("верхний колодец"),
		"После обхода колодцев люди квартала должны помогать у склада в ночь кризиса")
	_expect(state.facts.get("ledger_disclosed_night") == true, "Публичное решение о ночных грамотах должно открыть и книгу выплат")
	var hearing := COUNCIL_VERDICT.terms(state)
	var context := str(hearing.get("context", ""))
	_expect(context.contains("Кто послал гонца, мы ещё не знаем") and context.contains("подтверждает прежние выплаты"),
		"В финале подтвердить подлог, не выдавая книгу платежей за доказательство личной вины")
	_expect(not COUNCIL_VERDICT.choose(state, "handle_vardan").is_empty(), "Судьи должны принять решение до эпилога")
	state.advance_period()
	_expect(state.campaign_outcome.generated and state.facts.has("autumn_grain_delivery") and state.facts.get("north_gate_followup") == "cargo_cleared",
		"Эпилог должен учесть и осеннее обещание деревням, и ранее заключённый договор о досмотре")
	_expect(WorldState.from_data(state.to_data()).campaign_outcome.closing_scene.contains("Самуил"), "Сцена эпилога запоминает обещание возчику")

func _test_fathers_agreement_has_a_public_or_private_cost() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 13:
		state.advance_period()
	var without_payments := WorldState.from_data(state.to_data())
	_expect(state.story_timeline.choose(state, "fathers_ledger", "continue_scheme"), "Тайный договор требует решения и расхода")
	while state.calendar.cycle < 17:
		state.advance_period()
		without_payments.advance_period()
	var public := WorldState.from_data(state.to_data())
	var briefing := public.story_timeline.contextual_definition(public, "night_of_second_seal")
	_expect(str(briefing["summary"]).contains("возобновили плату"), "Князь знает условие перевозчика до приказа")
	_expect(state.story_timeline.choose(state, "night_of_second_seal", "border")
		and without_payments.story_timeline.choose(without_payments, "night_of_second_seal", "border"), "Решение у ворот работает с договором и без него")
	_expect(state.facts.get("quiet_crossing_help") == true and state.facts.get("northern_crossing") == "held"
		and without_payments.facts.get("northern_crossing") == "contested",
		"Старая договорённость меняет исход на ещё не занятой переправе")
	_expect(public.story_timeline.choose(public, "night_of_second_seal", "expose")
		and public.facts.get("renewed_payment_disclosed") == true
		and not public.facts.has("quiet_crossing_help"), "Оглашение лишает частной помощи и открывает вторую, собственную выплату князя")
	while public.calendar.cycle < 18:
		public.advance_period()
	var without_receipt := WorldState.from_data(without_payments.to_data())
	without_receipt.advance_period()
	_expect(without_receipt.story_timeline.choose(without_receipt, "new_rule", "law")
		and not COUNCIL_VERDICT.terms(without_receipt).get("options", {}).has("register_own_payment"),
		"Без своей выплаты нельзя записать в суде расход только по старой книге")
	_expect(public.story_timeline.choose(public, "new_rule", "law"), "Князь может установить открытый суд после оглашения книги")
	var treasury := public.state_treasury
	var referral := COUNCIL_VERDICT.choose(public, "register_own_payment")
	_expect(referral.contains("шесть монет перевозчику") and public.facts.get("own_payment_registered") == true
		and public.state_treasury == treasury, "Суд должен записать фактический расход князя без повторной оплаты")
	public = WorldState.from_data(public.to_data())
	_expect(COUNCIL_VERDICT.choose(public, "register_own_payment").is_empty(), "Передачу собственной расписки нельзя повторить после загрузки")
	public.advance_period()
	_expect(public.campaign_outcome.generated and str(public.campaign_outcome.summary_lines).contains("в открытое дело и выдали князю вызов"),
		"Эпилог должен показать последствие передачи собственной расписки судьям")

func _test_every_story_choice_has_working_outcome() -> void:
	for event_id: String in StoryTimeline.DEFINITIONS:
		var event: Dictionary = StoryTimeline.DEFINITIONS[event_id]
		for choice_id: String in (event.get("choices", {}) as Dictionary):
			var state := WorldState.new()
			state.state_treasury = 999
			state.calendar.cycle = int(event.get("cycle", 1))
			if event_id == "scout_report":
				state.story_timeline.resolved["border_courier"] = {"choice": "scouts", "cycle": 6}
			if event_id == "border_consequence":
				state.story_timeline.resolved["border_courier"] = {"choice": "envoy", "cycle": 6}
			if event_id == "new_rule":
				state.story_timeline.resolved["night_of_second_seal"] = {"choice": "capital", "cycle": 17}
			if event_id == "east_gate_witness":
				state.story_timeline.resolved["granary_roof"] = {"choice": "inspect", "cycle": 2}
			if event_id == "milena_account":
				state.story_timeline.resolved["aglaia_letter"] = {"choice": "guard", "cycle": 5, "followup_applied": true}
			if event_id == "grain_restitution":
				state.story_timeline.resolved["east_gate_witness"] = {"choice": "seal", "cycle": 4}
				state.story_timeline.resolved["savva_at_chapel"] = {"choice": "safe_passage", "cycle": 9}
			if event_id == "grain_debt_hearing":
				state.story_timeline.resolved["grain_restitution"] = {"choice": "court", "cycle": 10}
				state.facts["grain_restitution_result"] = "registered"
			if event_id == "rural_repair":
				state.story_timeline.resolved["grain_debt_hearing"] = {"choice": "creditor", "cycle": 12}
			if event_id == "fever_recovery":
				state.story_timeline.resolved["fever_outbreak"] = {"choice": "quarantine", "cycle": 10}
			if event_id == "pump_charter":
				state.story_timeline.resolved["tikhon_pump"] = {"choice": "field_test", "cycle": 12}
				state.facts["tikhon_pump"] = "field_tested"
			if event_id == "northern_terms":
				state.story_timeline.resolved["border_consequence"] = {"choice": "reopen_talks", "cycle": 8, "inspection_offered": true}
			if event_id == "north_gate_relief":
				state.story_timeline.resolved["night_of_second_seal"] = {"choice": "capital", "cycle": 17}
			if event_id == "north_shelter":
				state.story_timeline.resolved["north_gate_relief"] = {"choice": "families", "cycle": 18}
			_expect(state.story_timeline.choose(state, event_id, choice_id), "Ветка %s:%s должна разыгрываться без скрытой блокировки" % [event_id, choice_id])
			_expect(not state.story_timeline.outcome(event_id).is_empty(), "Ветка %s:%s должна давать понятный непосредственный итог" % [event_id, choice_id])

func _test_questions_do_not_replace_decisions() -> void:
	var choices := ["share", "comfort_children", "duty"]
	for option_id: String in choices:
		var state := WorldState.new()
		var reply: String = state.conversations.choose(state, "spouse", option_id)
		var fatigue := state.ruler_fatigue
		var trust := (state.characters["spouse"] as CharacterState).trust
		_expect(not reply.is_empty(), "Адела должна ответить на принятое решение")
		for alternative: String in choices:
			_expect(state.conversations.choose(state, "spouse", alternative).is_empty(), "После выбора должны закрываться все варианты семейного разговора")
		_expect(not state.conversations.choose(state, "spouse", "listen").is_empty(), "Уточняющий вопрос должен остаться доступным")
		_expect(state.ruler_fatigue == fatigue and (state.characters["spouse"] as CharacterState).trust == trust,
			"Уточнение не должно тратить силы или менять отношения")
		var restored := WorldState.from_data(state.to_data())
		_expect(restored.conversations.latest_decision("spouse").get("response") == reply, "Вопрос не должен стирать итог после загрузки")
		_expect(restored.conversations.decision_cases("spouse", restored).is_empty(), "Закрытое дело не должно открываться после загрузки")

func _test_forge_request_changes_the_grain_route() -> void:
	var state := WorldState.new()
	var cases: Array[Dictionary] = state.conversations.decision_cases("forge_master", state)
	_expect(cases.size() == 1 and str(cases[0]["brief"]).contains("ножи от плугов") and str(cases[0]["brief"]).contains("заслонка"),
		"Кузнец должен объяснить два заказа до того, как игрок выберет")
	var fatigue := state.ruler_fatigue
	_expect(state.conversations.choose(state, "forge_master", "damage").contains("дорогу к складам"), "Вопрос должен объяснять, чем может помешать поломка")
	_expect(state.ruler_fatigue == fatigue and not state.facts.has("forge_priorities"), "Уточнение не должно выбирать заказ или тратить силы")
	var dam := WorldState.from_data(state.to_data())
	var tools := WorldState.from_data(state.to_data())
	_expect(dam.conversations.choose(dam, "forge_master", "forge_water_parts").contains("заслонка поднимается"), "После ремонта плотины Глеб должен сообщить результат")
	_expect(tools.conversations.choose(tools, "forge_master", "forge_tools").contains("деревянный упор"), "После починки плугов Глеб должен сообщить, как плотники удержали заслонку")
	_expect(dam.conversations.choose(dam, "forge_master", "forge_tools").is_empty(), "Решение кузнеца нельзя заменить другим заказом")
	dam = WorldState.from_data(dam.to_data())
	_expect(dam.conversations.choose(dam, "forge_master", "forge_route_after_repair").contains("к сухим складам"), "Глеб должен помнить ремонт после загрузки")
	_expect(tools.conversations.choose(tools, "forge_master", "forge_route_after_repair").is_empty(), "В ветке с плугами нельзя узнать о несостоявшемся ремонте")
	for branch in [dam, tools]:
		branch.advance_period()
		_expect(branch.story_timeline.choose(branch, "granary_roof", "relocate"), "Из затопляемого амбара можно вывезти зерно после любого заказа")
	_expect(int(dam.resources["grain"]) - int(tools.resources["grain"]) == 2, "Проезд у плотины должен сберечь два мешка при перевозке")

func _test_opening_evidence_creates_a_distinct_branch() -> void:
	var state := WorldState.new()
	state.facts["father_warned_of_traitor"] = true
	var bridge: String = state.conversations.choose(state, "sister", "ask_bridge_closure")
	_expect(bridge.contains("понедельник") and bridge.contains("во вторник") and not state.facts.has("bridge_receipt_found"),
		"Лада должна объяснять расхождение дат, пока накладную ещё предстоит найти")
	state.advance_period()
	var repair := WorldState.from_data(state.to_data())
	state.story_timeline.choose(state, "granary_roof", "inspect")
	repair.story_timeline.choose(repair, "granary_roof", "repair")
	state.advance_period()
	repair.advance_period()
	_expect(str(state.story_timeline.contextual_definition(state, "dead_prince_order")["summary"]).contains("Восточные ворота"),
		"Улика из амбара должна менять рассказ о грамоте")
	state.advance_period()
	repair.advance_period()
	_expect("east_gate_witness" not in repair.story_timeline.available_events(4), "Путь к свидетелю должен зависеть от найденной бумаги")
	_expect(state.facts.get("granary_roof") == "water_damage" and int(state.resources["grain"]) < int(repair.resources["grain"]), "Спасение бумаги должно иметь цену при отсутствии ремонта")
	_expect(state.story_timeline.choose(state, "east_gate_witness", "seal"), "Найденного свидетеля должно быть можно выслушать")
	while state.calendar.cycle < 9:
		state.advance_period()
	_expect(state.story_timeline.choose(state, "savva_at_chapel", "safe_passage"), "После показаний должно быть можно встретиться с Саввой")
	_expect(state.facts.get("second_seal_order_proof") == true, "Независимые свидетельства должны давать альтернативный путь к доказательству")

func _test_first_winter_audit_uses_the_recovered_receipt() -> void:
	var opening := WorldState.new()
	opening.opening_decision.choose_funeral("modest")
	opening.opening_decision.choose_grain("partial")
	opening.opening_decision.resolve(opening)
	var early := WorldState.from_data(opening.to_data())
	_expect(early.opening_followup.choose(early, "delegate") and not early.facts.get("independent_grain_audit_conducted", false),
		"Обещание Ладе до находки бумаги не считается выполненной сверкой")
	early = WorldState.from_data(early.to_data())
	early.advance_period()
	var roof := early.story_timeline.contextual_definition(early, "granary_roof")
	_expect(str(roof["choices"]["inspect"]).contains("судебному писцу"), "В амбаре должен появиться способ исполнить обещание Ладе")
	var repair := WorldState.from_data(early.to_data())
	_expect(repair.story_timeline.choose(repair, "granary_roof", "repair") and not repair.facts.has("independent_grain_audit_conducted"),
		"Починка крыши сама по себе не подтверждает зимнюю выдачу")
	_expect(early.story_timeline.choose(early, "granary_roof", "inspect"), "Князь может поручить писцу сверить спасённые накладные")
	var late := WorldState.from_data(opening.to_data())
	late.advance_period()
	late.story_timeline.choose(late, "granary_roof", "inspect")
	_expect(late.opening_followup.choose(late, "delegate"), "Уже найденную бумагу тоже можно передать судебному писцу")
	for branch: WorldState in [early, late]:
		_expect(branch.facts.get("independent_grain_audit_conducted", false) and not branch.facts.get("second_seal_order_proof", false),
			"Сверка исполняет обещание и не доказывает авторство ночных приказов")
		_expect(str(SEAL_CASE_FILE.entries(branch)).contains("Старосты получили копию сверки"), "В материалах дела должно быть видно, кто сверил записи и получил копию")
		var group := branch.factions["rural"] as FactionState
		var disposition := group.disposition
		_expect(branch.opening_followup.register_winter_grain_check(branch).is_empty() and group.disposition == disposition,
			"Повторное открытие дела не должно повторно засчитывать сверку")

func _test_winter_convoy_methods_preserve_distinct_evidence() -> void:
	var state := WorldState.new()
	state.advance_period()
	_expect(WINTER_CONVOY.tracking(state).is_empty() and not WINTER_CONVOY.samuil_present(state),
		"Поиск зимнего обоза открывается только после находки накладной")
	_expect(state.story_timeline.choose(state, "granary_roof", "inspect"), "Игрок может спасти накладную при протечке")
	var tracking := WINTER_CONVOY.tracking(state)
	var stops: Array = tracking.get("stops", [])
	_expect(tracking.get("stage") == "search" and stops.size() == 2 and "barracks" in stops and "castle" in stops,
		"После находки карта предлагает два места поиска Самуила")
	var snapshot := state.to_data()
	for route: Array in [["daren", "winter_guard", "gate", "public"], ["sister", "winter_lada", "family", "seal"]]:
		var investigation := WorldState.from_data(snapshot)
		var person_id: String = route[0]
		var first_choice: String = route[1]
		var method: String = route[2]
		var testimony: String = route[3]
		var case_data := WINTER_CONVOY.case_for(investigation, person_id)
		_expect(case_data.get("id") == "winter_convoy" and case_data.get("options", {}).has(first_choice),
			"У собеседника должен открываться действительный способ поиска")
		_expect(not investigation.conversations.choose(investigation, person_id, first_choice).is_empty()
			and investigation.facts.get("winter_convoy_method") == method,
			"Выбранный способ поиска должен записываться через разговор")
		var alternative_person := "sister" if person_id == "daren" else "daren"
		var alternative_choice := "winter_lada" if person_id == "daren" else "winter_guard"
		_expect(investigation.conversations.choose(investigation, alternative_person, alternative_choice).is_empty()
			and investigation.facts.get("winter_convoy_method") == method,
			"Поздний разговор не должен заменять согласованный способ поиска")
		var file := str(SEAL_CASE_FILE.entries(investigation))
		_expect(file.contains("Караульная книга Восточных ворот") == (method == "gate") and not file.contains("Подмена распоряжения подтверждена"),
			"Папка должна хранить только найденный источником документ без преждевременного вывода")
		_expect(WINTER_CONVOY.tracking(investigation).get("stage") == "waiting"
			and "samuil" not in investigation.conversations.people_at("temple", investigation),
			"До назначенного периода Самуил не должен появляться во дворе храма")
		investigation = WorldState.from_data(investigation.to_data())
		while investigation.calendar.cycle < investigation.story_timeline.opening_cycle("east_gate_witness"):
			investigation.advance_period()
		var audience := WINTER_CONVOY.tracking(investigation)
		_expect(audience.get("stage") == "audience" and audience.get("stops") == ["temple"]
			and "samuil" in investigation.conversations.people_at("temple", investigation),
			"После загрузки в назначенный период карта и сцена должны вести к Самуилу")
		_expect(str(investigation.period_report.get("highlights", [])).contains("Самуил ждёт в храме"),
			"Краткая сводка должна сообщить о встрече в тот период, когда она открылась")
		_expect(not investigation.conversations.choose(investigation, "samuil", "winter_testimony_" + testimony).is_empty(),
			"Самуила можно выслушать в храме")
		var decision: Dictionary = investigation.story_timeline.resolved.get("east_gate_witness", {})
		_expect(decision.get("choice") == testimony and investigation.facts.get("bridge_testimony") == ("public" if testimony == "public" else "sealed"),
			"Разговор на карте должен записывать ту же судьбу показания, что и канцелярия")
		_expect(not investigation.story_timeline.choose(investigation, "east_gate_witness", "refuse")
			and WINTER_CONVOY.tracking(investigation).is_empty()
			and "samuil" not in investigation.conversations.people_at("temple", investigation),
			"После показаний канцелярия, карта и состав храма должны отразить закрытие дела")
		_expect(investigation.facts.get("bridge_witness_refuge") == ("safe_house" if method == "family" else null),
			"Лада может исполнить обещание укрыть семью после согласия на закрытые показания")
		_expect(not investigation.facts.get("second_seal_order_proof", false),
			"Показания Самуила не должны преждевременно доказывать подлог")
		while investigation.calendar.cycle < 9:
			investigation.advance_period()
		var before_savva := investigation.to_data()
		_expect(investigation.story_timeline.choose(investigation, "savva_at_chapel", "safe_passage")
			and investigation.facts.get("second_seal_order_proof") == true,
			"Только после разговора с Саввой запись должна помочь доказать, что приказы подложные")
		_expect(bool(investigation.facts.get("bridge_gate_log_matched", false)) == (method == "gate"),
			"Сверка караульной книги должна принадлежать только способу поиска через Дарена")
		if method == "gate":
			file = str(SEAL_CASE_FILE.entries(investigation))
			_expect(file.contains("Подмена распоряжения подтверждена") and file.contains("Кто её устроил, пока неизвестно"),
				"Выписка и показания подтверждают подлог, а не имя виновного")
			var arrest := WorldState.from_data(before_savva)
			_expect(arrest.story_timeline.choose(arrest, "savva_at_chapel", "arrest")
				and not arrest.facts.get("bridge_gate_log_matched", false) and not arrest.facts.get("second_seal_order_proof", false),
				"Задержание Саввы не должно подменять сверку независимых показаний")

func _test_winter_convoy_chancery_invitation_uses_the_temple_meeting() -> void:
	var state := WorldState.new()
	state.advance_period()
	_expect(not WINTER_CONVOY.can_invite_from_chancery(state) and WINTER_CONVOY.invite_from_chancery(state).is_empty(),
		"Без накладной канцелярия не может позвать Самуила")
	_expect(state.story_timeline.choose(state, "granary_roof", "inspect") and WINTER_CONVOY.can_invite_from_chancery(state),
		"После находки накладной канцелярия может пригласить возчика")
	var uninvited := WorldState.from_data(state.to_data())
	_expect(not WINTER_CONVOY.invite_from_chancery(state).is_empty() and WINTER_CONVOY.tracking(state).get("stage") == "waiting",
		"Ранняя записка должна назначить встречу на предусмотренный период")
	state = WorldState.from_data(state.to_data())
	_expect(state.facts.get("winter_convoy_method") == "secretary" and not WINTER_CONVOY.samuil_present(state)
		and not state.facts.has("bridge_gate_log_copied") and not state.facts.has("bridge_witness_refuge"),
		"После загрузки приглашение остаётся отдельным способом, без ранней встречи, выписки и укрытия")
	var before_testimony := str(SEAL_CASE_FILE.entries(state))
	_expect(before_testimony.contains("Канцелярия передала Самуилу приглашение в храм")
		and not before_testimony.contains("Караульная книга Восточных ворот") and not before_testimony.contains("Закрытое показание"),
		"В материалах дела записывается только отправленное приглашение")
	while state.calendar.cycle < 4:
		state.advance_period()
	var event := state.story_timeline.contextual_definition(state, WINTER_CONVOY.WITNESS_EVENT)
	var case_data := WINTER_CONVOY.case_for(state, "samuil")
	_expect(WINTER_CONVOY.samuil_present(state) and event.get("location") == "Храмовый двор"
		and case_data.get("brief") == event.get("summary"),
		"На четвёртом ходу Самуил появляется в храме, и разговор открывает ту же запись, что в летописи")
	var fatigue := state.ruler_fatigue
	var funds := state.state_treasury
	var witness_facts := state.facts.duplicate(true)
	var question: String = state.conversations.choose(state, "samuil", "ask_about_ruta_debt")
	_expect(question.contains("мельнице") and state.conversations.question_options("samuil", state).has("ask_about_bridge_entry")
		and state.ruler_fatigue == fatigue and state.state_treasury == funds and state.facts == witness_facts
		and not state.story_timeline.resolved.has(WINTER_CONVOY.WITNESS_EVENT),
		"До выбора можно узнать о долге Руты без расхода сил, денег и записи показания")
	_expect(not state.conversations.choose(state, "samuil", "winter_testimony_seal").is_empty()
		and state.story_timeline.resolved.get(WINTER_CONVOY.WITNESS_EVENT, {}).get("choice") == "seal"
		and state.facts.get("bridge_testimony") == "sealed" and not state.facts.has("bridge_witness_refuge"),
		"Закрытое показание в храме должно завершить дело без обещанного Ладой укрытия")
	_expect(WINTER_CONVOY.invite_from_chancery(state).is_empty() and WINTER_CONVOY.tracking(state).is_empty(),
		"После показания нельзя снова послать приглашение")
	while uninvited.calendar.cycle <= uninvited.story_timeline.deadline_cycle(WINTER_CONVOY.WITNESS_EVENT):
		uninvited.advance_period()
	_expect(WINTER_CONVOY.invite_from_chancery(uninvited).is_empty() and not uninvited.facts.has("winter_convoy_method"),
		"После отъезда Самуила просроченное приглашение не должно менять ход дела")

func _test_winter_convoy_respects_the_canonical_deadline() -> void:
	var state := WorldState.new()
	state.advance_period()
	var repaired := WorldState.from_data(state.to_data())
	repaired.story_timeline.choose(repaired, "granary_roof", "repair")
	_expect(WINTER_CONVOY.tracking(repaired).is_empty(), "Ремонт амбара не должен выдавать неполученную улику")
	state.story_timeline.choose(state, "granary_roof", "inspect")
	var deadline := state.story_timeline.deadline_cycle("east_gate_witness")
	while state.calendar.cycle < deadline:
		state.advance_period()
	_expect(not state.conversations.choose(state, "sister", "winter_lada").is_empty()
		and WINTER_CONVOY.samuil_present(state),
		"Выбранный в последний доступный период путь должен сразу привести к Самуилу")
	var direct := WorldState.from_data(state.to_data())
	_expect(direct.story_timeline.choose(direct, "east_gate_witness", "public")
		and WINTER_CONVOY.tracking(direct).is_empty(),
		"Канцелярия сохраняет действие над тем же показанием и закрывает путь на карте")
	state.advance_period()
	_expect(state.story_timeline.resolved.get("east_gate_witness", {}).get("choice") == "neglected"
		and WINTER_CONVOY.tracking(state).is_empty()
		and state.conversations.choose(state, "samuil", "winter_testimony_seal").is_empty(),
		"После истечения срока Самуил уезжает, а обещание нельзя принять задним числом")

func _witness_household_fixture(testimony: String, smiths_choice: String = "mediate", cycle: int = 10) -> WorldState:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.resolve(state)
	state.advance_period()
	state.story_timeline.choose(state, "granary_roof", "inspect")
	while state.calendar.cycle < 4:
		state.advance_period()
	state.story_timeline.choose(state, "east_gate_witness", testimony)
	state.story_timeline.choose(state, "smiths_dispute", smiths_choice)
	while state.calendar.cycle < cycle:
		state.advance_period()
	return state

func _test_witness_household_requires_a_real_account() -> void:
	var refused := _witness_household_fixture("refuse")
	refused.facts["bridge_testimony"] = "public"
	_expect(WITNESS_HOUSEHOLD.tracking(refused).is_empty()
		and "ruta" not in refused.conversations.people_at("temple", refused),
		"Слух о показании не должен создавать встречу после отказа Самуила")
	var state := _witness_household_fixture("seal", "mediate", 9)
	_expect(WITNESS_HOUSEHOLD.tracking(state).is_empty(), "До середины главы Рута ещё не просит вмешиваться")
	state.advance_period()
	_expect(WITNESS_HOUSEHOLD.tracking(state).get("stage") == "meet"
		and "ruta" in state.conversations.people_at("temple", state),
		"В храме должна появиться дочь свидетеля, которого ранее действительно выслушали")
	_expect(state.conversations.choose(state, "ruta", "witness_pay").is_empty()
		and state.conversations.choose(state, "zlata", "witness_ask_yarina").is_empty(),
		"Герои не принимают распоряжений, пока Рута не объяснила просьбу")
	_expect(not state.conversations.choose(state, "ruta", "witness_listen").is_empty(),
		"Рута должна рассказать свою часть истории")
	var waiting := WorldState.from_data(state.to_data())
	var elsewhere := WorldState.from_data(state.to_data())
	elsewhere.characters.erase("chaplain")
	_expect(elsewhere.conversations.choose(elsewhere, "ruta", "witness_mediate").is_empty()
		and WITNESS_HOUSEHOLD.tracking(elsewhere).get("stage") == "choose",
		"Без Луки нельзя заключить договор через храм, а остальные пути остаются доступны")
	while waiting.calendar.cycle < 14:
		waiting.advance_period()
	var record: Dictionary = waiting.facts.get("witness_household", {})
	_expect(record.get("choice") == "missed"
		and waiting.conversations.choose(waiting, "ruta", "witness_pay").is_empty(),
		"Если князь откладывает помощь, распоряжение нельзя оплатить задним числом")
	_expect(waiting.facts.get("bridge_testimony") == "sealed",
		"Просьба о помощи не меняет статус закрытого показания")

func _test_witness_household_keeps_its_three_promises_distinct() -> void:
	var state := _witness_household_fixture("public", "seize")
	state.conversations.choose(state, "ruta", "witness_listen")
	var snapshot := state.to_data()
	for route: Array in [["witness_mediate", "mediation"], ["witness_pay", "paid"], ["witness_work", "work"]]:
		var branch := WorldState.from_data(snapshot)
		var option_id: String = route[0]
		var result: String = route[1]
		if result == "paid":
			branch.state_treasury = 4
			_expect(branch.conversations.choose(branch, "ruta", option_id).is_empty() and branch.state_treasury == 4,
				"Недостаток монет не должен списывать часть суммы")
			branch.state_treasury = 5
		elif result == "work":
			_expect(branch.conversations.choose(branch, "ruta", option_id).is_empty(),
				"Работа открывается, когда Ярина действительно её предложила")
			_expect(not branch.conversations.choose(branch, "zlata", "witness_ask_yarina").is_empty(),
				"О работе должно быть можно договориться на рынке")
			branch.resources["wood"] = 1
			_expect(branch.conversations.choose(branch, "ruta", option_id).is_empty() and branch.resources["wood"] == 1,
				"После реквизиции цеху нужны две меры дерева, частичного расхода быть не должно")
			branch.resources["wood"] = 2
		var coins := branch.state_treasury
		var wood := int(branch.resources["wood"])
		_expect(not branch.conversations.choose(branch, "ruta", option_id).is_empty(),
			"Подготовленный вариант помощи должен приниматься")
		_expect(branch.state_treasury == coins - (5 if result == "paid" else 0)
			and branch.resources["wood"] == wood - (2 if result == "work" else 0),
			"Расходы должны соответствовать выбранному способу помощи")
		var record: Dictionary = branch.facts.get("witness_household", {})
		_expect(record.get("choice") == result and not record.get("settled", false)
			and WITNESS_HOUSEHOLD.tracking(branch).get("stage") == "pending",
			"До следующего периода карта должна показывать обещание, а не исполнение")
		branch = WorldState.from_data(branch.to_data())
		_expect(branch.conversations.choose(branch, "ruta", "witness_mediate").is_empty()
			and branch.conversations.choose(branch, "ruta", "witness_read_reply").is_empty(),
			"Загрузка не должна разрешать второе распоряжение или преждевременный ответ")
		branch.advance_period()
		_expect(branch.facts.get("witness_household", {}).get("settled", false)
			and WITNESS_HOUSEHOLD.tracking(branch).get("stage") == "reply",
			"Через период должен стать доступен разговор о том, что изменилось")
		var reply: String = branch.conversations.choose(branch, "ruta", "witness_read_reply")
		_expect(not reply.is_empty() and branch.facts.get("witness_household", {}).get("read_reply", false)
			and WITNESS_HOUSEHOLD.tracking(branch).is_empty()
			and branch.conversations.choose(branch, "ruta", "witness_read_reply").is_empty(),
			"После ответа Руты дело закрывается один раз")

func _test_witness_household_hearing_respects_sealed_accounts() -> void:
	const RUTA_REVIEW_ENTRY := {
		"kind": "contact", "title": "Выслушать Руту в храме", "target": "temple",
		"person_id": "ruta", "topic": "witness_household"
	}
	for testimony: String in ["seal", "public"]:
		var branch := _witness_household_fixture(testimony)
		branch.conversations.choose(branch, "ruta", "witness_listen")
		branch.conversations.choose(branch, "ruta", "witness_pay")
		branch.advance_period()
		_expect(WITNESS_HOUSEHOLD.tracking(branch).get("stage") == "reply"
			and RUTA_REVIEW_ENTRY not in CHAPTER_REVIEW.entries(branch),
			"Ответ Руты доступен в храме, а список последних дел предназначен для конца главы")
		while branch.calendar.cycle < 17:
			branch.advance_period()
		branch.story_timeline.choose(branch, "night_of_second_seal", "capital")
		branch.advance_period()
		branch.story_timeline.choose(branch, "new_rule", "law")
		var hearing := COUNCIL_VERDICT.terms(branch)
		var context := str(hearing.get("context", ""))
		_expect(not hearing.is_empty(), "Выбор открытого порядка должен открыть слушание")
		_expect(context.contains("Расписка о закрытии долга"),
			"Судьи должны увидеть расписку как отдельный расход")
		_expect(str(SEAL_CASE_FILE.entries(branch)).contains("Показание записали до оплаты"),
			"Досье показывает порядок событий, когда дата распоряжения об оплате известна")
		if testimony == "seal":
			_expect(context.contains("под отдельной печатью") and not context.contains("Рута") and not context.contains("Самуил"),
				"Расход на помощь не должен раскрывать имена закрытых свидетелей на слушании")
		else:
			_expect(context.contains("после показаний"),
				"При открытых показаниях судьи должны отличить оплату долга от проверки приказов")
			_expect(context.contains("Оплата — июнь 1248 · начало месяца"),
				"В слушании указывается дата выдачи денег из казны")
			var legacy := WorldState.from_data(branch.to_data())
			var household: Dictionary = legacy.facts[WITNESS_HOUSEHOLD.CASE_ID]
			household.erase("decision_cycle")
			var legacy_context := str(COUNCIL_VERDICT.terms(legacy).get("context", ""))
			_expect(legacy_context.contains("проверить даты") and not legacy_context.contains("Оплата —"),
				"Если дата выдачи денег не записана, судья просит проверить даты")
			var legacy_file := str(SEAL_CASE_FILE.entries(legacy))
			_expect(legacy_file.contains("Расписка о закрытии долга") and not legacy_file.contains("Показание записали до оплаты"),
				"Дата подтверждения долга сама по себе не доказывает, когда выдали деньги")
		_expect(not branch.facts.get("second_seal_order_proof", false),
			"Уплата долга не создаёт доказательства подлога")
		_expect(CHAPTER_REVIEW.entries(branch).count(RUTA_REVIEW_ENTRY) == 1,
			"Последние дела должны один раз предложить незавершённый разговор с Рутой в храме")
		var heard := WorldState.from_data(branch.to_data())
		_expect(not heard.conversations.choose(heard, "ruta", "witness_read_reply").is_empty()
			and RUTA_REVIEW_ENTRY not in CHAPTER_REVIEW.entries(heard),
			"После разговора ответ Руты исчезает из списка последних дел")
		branch.advance_period()
		_expect(branch.campaign_outcome.generated
			and str(branch.campaign_outcome.summary_lines).contains("Рута")
			and str(branch.campaign_outcome.summary_lines).contains("расписку")
			and RUTA_REVIEW_ENTRY not in CHAPTER_REVIEW.entries(branch),
			"Эпилог показывает, что случилось с Рутой и её распиской")

func _test_recovered_grain_reaches_its_chosen_destination_once() -> void:
	const CASE_ID := "grain_restitution"
	var state := WorldState.new()
	state.advance_period()
	state.story_timeline.choose(state, "granary_roof", "inspect")
	while state.calendar.cycle < 4:
		state.advance_period()
	state.story_timeline.choose(state, "east_gate_witness", "seal")
	while state.calendar.cycle < 9:
		state.advance_period()
	var interrupted := WorldState.from_data(state.to_data())
	interrupted.story_timeline.choose(interrupted, "savva_at_chapel", "arrest")
	interrupted.advance_period()
	_expect(CASE_ID not in interrupted.story_timeline.available_events(10), "После ареста Саввы без сверки склад не должен появляться")
	state.story_timeline.choose(state, "savva_at_chapel", "safe_passage")
	_expect(CASE_ID not in state.story_timeline.available_events(9), "Мареку нужен период для проверки склада после встречи")
	state.advance_period()
	_expect(CASE_ID in state.story_timeline.available_events(10) and str(state.period_report["notes"]).contains("Нашли часть пропавшего зерна"),
		"Найденное зерно должно открыть дело и появиться в сводке")
	for choice_id: String in ["villages", "reserve", "court"]:
		var branch := WorldState.from_data(state.to_data())
		branch.state_treasury = 0
		var grain := int(branch.resources["grain"])
		_expect(branch.story_timeline.choose(branch, CASE_ID, choice_id), "Распоряжение должно быть доступно с пустой казной")
		_expect(not branch.facts.has("grain_restitution_result") and int(branch.resources["grain"]) == grain, "Подтверждение отправки не должно мгновенно менять запас")
		branch = WorldState.from_data(branch.to_data())
		_expect(not branch.story_timeline.choose(branch, CASE_ID, "reserve"), "Сохранённое распоряжение нельзя повторить")
		branch.advance_period()
		var expected: String = {"villages": "delivered", "reserve": "in_reserve", "court": "registered"}[choice_id]
		_expect(branch.facts.get("grain_restitution_result") == expected, "Каждый из трёх приказов должен дать собственный итог")
		_expect(int(branch.resources["grain"]) == grain + (6 if choice_id == "reserve" else 0), "Только решение об амбаре увеличивает княжеский запас")
		_expect(str(SEAL_CASE_FILE.entries(branch)).contains("Зерно со старого обоза"), "В досье должен остаться фактический исход")
		var report_count := branch.story_timeline.reports.filter(func(report: Dictionary) -> bool: return report["title"] == "Что стало с зерном с речного склада").size()
		branch.advance_period()
		_expect(report_count == 1 and branch.story_timeline.reports.filter(func(report: Dictionary) -> bool: return report["title"] == "Что стало с зерном с речного склада").size() == 1,
			"Донесение по одному приказу должно появиться ровно один раз")
	while state.calendar.cycle < 18:
		state.advance_period()
	var older_save := WorldState.from_data(state.to_data())
	_expect(older_save.story_timeline.choose(older_save, CASE_ID, "villages"), "Позднее сохранение должно позволять распорядиться зерном до конца главы")
	older_save.advance_period()
	_expect(str(older_save.campaign_outcome.summary_lines).contains("довезли шесть мер зерна"), "Последнее распоряжение должно успеть попасть в эпилог")
	state.advance_period()
	_expect(state.facts.get("grain_restitution_result") == "missed", "При пропуске до конца главы мешки должны выйти из распоряжения двора")

func _milling_restitution_fixture() -> WorldState:
	var state := _witness_household_fixture("seal", "mediate", 9)
	_expect(state.story_timeline.choose(state, "savva_at_chapel", "safe_passage"), "Склад должен появиться после реальных показаний Саввы")
	state.advance_period()
	return state

func _dossier_entry(state: WorldState, entry_id: String) -> Dictionary:
	for entry: Dictionary in SEAL_CASE_FILE.entries(state):
		if entry.get("id") == entry_id:
			return entry
	return {}

func _test_millers_claim_follows_confirmed_direct_restitution() -> void:
	var initial := _milling_restitution_fixture().to_data()
	for route: String in ["villages", "reserve", "court"]:
		var state := WorldState.from_data(initial)
		_expect(state.story_timeline.choose(state, "grain_restitution", route), "Князь может оформить распоряжение по найденным мешкам")
		_expect(MILLERS_CLAIM.terms(state).is_empty() and not MILLERS_CLAIM.outstanding(state),
			"Подпись о перемещении мешков ещё не открывает отдельный счёт")
		state.advance_period()
		if route == "court":
			_expect(MILLERS_CLAIM.terms(state).is_empty() and _dossier_entry(state, "milling_invoice").is_empty(),
				"Опечатанные мешки и счёт по ним остаются в одном судебном деле")
			continue
		var custody := _dossier_entry(state, "grain_custody")
		_expect(not MILLERS_CLAIM.terms(state).is_empty() and MILLERS_CLAIM.outstanding(state) and not custody.is_empty()
			and not _dossier_entry(state, "milling_invoice").is_empty(), "После прямой выдачи подтверждённый старый счёт виден отдельно от маршрута зерна")
		var poor := WorldState.from_data(state.to_data())
		poor.state_treasury = 3
		poor.resources["grain"] = 2
		var before := poor.to_data()
		_expect(MILLERS_CLAIM.choose(poor, "pay_now").is_empty() and MILLERS_CLAIM.choose(poor, "settle_in_grain").is_empty()
			and poor.to_data() == before, "Недоступную оплату за помол нельзя частично списать")
		for option: String in ["pay_now", "defer_to_autumn", "settle_in_grain"]:
			var branch := WorldState.from_data(state.to_data())
			branch.state_treasury = 4
			branch.resources["grain"] = 7
			_expect(not MILLERS_CLAIM.choose(branch, option).is_empty(), "Каждый подготовленный способ расчёта должен быть доступен")
			var record: Dictionary = branch.facts.get(MILLERS_CLAIM.CASE_ID, {})
			var status: String = {"pay_now": "paid", "defer_to_autumn": "autumn_debt", "settle_in_grain": "grain_settlement"}[option]
			var deferred := option == "defer_to_autumn"
			_expect(record.get("status") == status and record.get("amount") == (4 if deferred else 0)
				and MILLERS_CLAIM.outstanding(branch) == deferred, "Остаток счёта зависит от фактического расчёта")
			_expect(branch.state_treasury == (0 if option == "pay_now" else 4) and int(branch.resources["grain"]) == (4 if option == "settle_in_grain" else 7)
				and _dossier_entry(branch, "grain_custody") == custody, "Расчёт мельнику списывает только свои ресурсы и сохраняет запись о шести мерах")
			var reloaded := WorldState.from_data(branch.to_data())
			before = reloaded.to_data()
			_expect(MILLERS_CLAIM.choose(reloaded, option).is_empty() and reloaded.to_data() == before,
				"К выбранному летнему расчёту нельзя вернуться за второй выплатой")

func _test_autumn_milling_repayment_respects_balances_and_the_summer_record() -> void:
	var initial := _milling_restitution_fixture().to_data()
	for path: Array in [
		["villages", "", 10, true], ["reserve", "defer_to_autumn", 10, true], ["villages", "", 18, true],
		["villages", "pay_now", 10, false], ["reserve", "settle_in_grain", 10, false],
		["court", "", 10, false], ["", "", 10, false]
	]:
		var state := WorldState.from_data(initial)
		while state.calendar.cycle < int(path[2]):
			state.advance_period()
		if not str(path[0]).is_empty():
			_expect(state.story_timeline.choose(state, "grain_restitution", path[0]), "Летний приказ должен оставаться доступен в свой срок")
			if int(path[2]) < 18:
				state.advance_period()
		if not str(path[1]).is_empty():
			state.state_treasury = 4
			state.resources["grain"] = 7
			_expect(not MILLERS_CLAIM.choose(state, path[1]).is_empty(), "Летняя договорённость должна быть оформлена до осени")
		while state.calendar.cycle < 18:
			state.advance_period()
		_expect(AUTUMN_COUNCIL.case_for(state, "miller_work").is_empty(), "Осенний расчёт не доступен до конца главы")
		state.advance_period()
		state = WorldState.from_data(state.to_data())
		var autumn_available := not AUTUMN_COUNCIL.case_for(state, "miller_work").is_empty()
		_expect(state.calendar.cycle == 19 and state.campaign_outcome.generated and autumn_available == bool(path[3]),
			"Осенью можно разобрать только оставшийся счёт после подтверждённого прямого перемещения зерна")
		_expect(AUTUMN_COUNCIL.case_for(state, "miller_bill").is_empty() and MILLERS_CLAIM.terms(state).is_empty(),
			"Старый долг не должен открывать счёт за новый осенний обоз или повторять летнее дело")
		if not bool(path[3]):
			continue
		var custody := _dossier_entry(state, "grain_custody")
		var summer := state.campaign_outcome.to_data()
		for option: Array in [["pay_now", "paid", 4, 0], ["installments", "installments", 2, 2], ["extend", "extended", 0, 4]]:
			var branch := WorldState.from_data(state.to_data())
			var paid := int(option[2])
			if paid > 0:
				branch.state_treasury = paid - 1
				var before := branch.to_data()
				_expect(AUTUMN_COUNCIL.choose(branch, "miller_work", option[0]).is_empty() and branch.to_data() == before,
					"Осенняя выплата требует всю сумму выбранного взноса")
			branch.state_treasury = paid
			var grain := int(branch.resources["grain"])
			_expect(not AUTUMN_COUNCIL.choose(branch, "miller_work", option[0]).is_empty(),
				"Совет должен принять выбранный осенний расчёт при достаточной казне")
			var receipt: Dictionary = branch.facts.get(MILLERS_CLAIM.CASE_ID, {}).get("autumn_payment", {})
			_expect(receipt.get("status") == option[1] and receipt.get("paid") == paid and receipt.get("remaining") == option[3]
				and branch.state_treasury == 0 and int(branch.resources["grain"]) == grain,
				"Осенний расчёт записывает точный взнос и остаток без перемещения зерна")
			_expect(not custody.is_empty() and _dossier_entry(branch, "grain_custody") == custody
				and not _dossier_entry(branch, "milling_invoice").is_empty() and branch.campaign_outcome.to_data() == summer,
				"Поздний расчёт меняет отдельный счёт, сохраняя исход найденных мешков и эпилог")
			branch = WorldState.from_data(branch.to_data())
			var after := branch.to_data()
			_expect(AUTUMN_COUNCIL.case_for(branch, "miller_work").has("record")
				and MILLERS_CLAIM.outstanding(branch) == (int(option[3]) > 0)
				and AUTUMN_COUNCIL.choose(branch, "miller_work", option[0]).is_empty() and branch.to_data() == after,
				"После загрузки видны остаток и записанное решение, повторная выплата невозможна")

func _test_grain_debt_hearing_has_distinct_settlements_and_deadlines() -> void:
	const HEARING := "grain_debt_hearing"
	var state := WorldState.new()
	while state.calendar.cycle < 10:
		state.advance_period()
	state.story_timeline.resolved["east_gate_witness"] = {"choice": "seal", "cycle": 4}
	state.story_timeline.resolved["savva_at_chapel"] = {"choice": "safe_passage", "cycle": 9}
	var late := WorldState.from_data(state.to_data())
	var direct := WorldState.from_data(state.to_data())
	direct.story_timeline.choose(direct, "grain_restitution", "villages")
	direct.advance_period()
	direct.advance_period()
	_expect(HEARING not in direct.story_timeline.available_events(12), "Прямая выдача не должна открывать суд о ещё опечатанном зерне")
	state.story_timeline.choose(state, "grain_restitution", "court")
	state.advance_period()
	_expect(state.facts.get("grain_restitution_result") == "registered" and HEARING not in state.story_timeline.available_events(11), "Сначала судьи должны принять зерно и проверить расписку")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	_expect(HEARING in state.story_timeline.available_events(12) and state.story_timeline.deadline_cycle(HEARING) == 18,
		"Слушание должно открыться после проверки и оставаться доступным до эпилога")
	_expect(str(state.period_report["notes"]).contains("Кому отдать зерно со спорного склада"), "Сводка должна сообщить о готовности судей")
	for option: String in ["split", "villages", "creditor"]:
		var branch := WorldState.from_data(state.to_data())
		branch.state_treasury = 0
		var rural := branch.factions["rural"] as FactionState
		var approval := rural.disposition
		var grain := int(branch.resources["grain"])
		if option == "villages":
			_expect(not branch.story_timeline.choose(branch, HEARING, option) and not branch.facts.has("grain_debt_verdict"), "Оплату при пустой казне следует блокировать без побочных эффектов")
			branch.state_treasury = 4
		_expect(branch.story_timeline.choose(branch, HEARING, option) and branch.facts.get("grain_debt_verdict") == option, "Каждое решение суда должно записывать отдельный итог")
		_expect(branch.state_treasury == 0 and int(branch.resources["grain"]) == grain, "Монеты списываются только при оплате, найденное зерно уходит сторонам")
		var impact: int = {"split": 2, "villages": 4, "creditor": -4}[option]
		_expect(rural.disposition == approval + impact, "Отношение деревень должно зависеть от их доли")
		var reloaded := WorldState.from_data(branch.to_data())
		_expect(not reloaded.story_timeline.choose(reloaded, HEARING, "split") and reloaded.facts.get("grain_debt_verdict") == option, "После загрузки решение должно сохраняться без повторной выплаты")
	var last_hearing := WorldState.from_data(state.to_data())
	while last_hearing.calendar.cycle < 18:
		last_hearing.advance_period()
	_expect(last_hearing.story_timeline.choose(last_hearing, HEARING, "creditor"), "В последний период суд ещё может отдать зерно мельнику")
	last_hearing.advance_period()
	var last_hearing_obligations := str(last_hearing.campaign_outcome.obligations)
	_expect(last_hearing_obligations.contains("Просьба старост о зерне") and not last_hearing_obligations.contains("Зерно под печатью судей"),
		"После позднего вердикта открытым остаётся вопрос о новой выдаче старостам")
	while state.calendar.cycle < 19:
		state.advance_period()
	_expect(state.facts.get("grain_debt_verdict") == "unheard", "Если слушание успело открыться, пропуск должен остаться в летописи")
	while late.calendar.cycle < 18:
		late.advance_period()
	_expect(str(late.story_timeline.contextual_definition(late, "grain_restitution")["summary"]).contains("после конца лета"), "Последний период должен предупредить, что суд не успеет заслушать дело")
	late.story_timeline.choose(late, "grain_restitution", "court")
	late.advance_period()
	_expect(late.facts.get("grain_restitution_result") == "registered" and not late.facts.has("grain_debt_verdict"), "Если дело только зарегистрировали, эпилог не должен считать слушание пропущенным")
	var late_referral_obligations := str(late.campaign_outcome.obligations)
	_expect(late_referral_obligations.contains("Зерно под печатью судей") and not late_referral_obligations.contains("Просьба старост о зерне"),
		"Переданное судьям зерно остаётся самостоятельным открытым делом")

func _test_late_registered_grain_has_playable_autumn_ruling() -> void:
	const CASE_ID := "sealed_grain"
	var initial := _milling_restitution_fixture().to_data()
	for route: Array in [["court", 10, "", true], ["court", 18, "", true], ["court", 10, "split", false], ["reserve", 10, "", false]]:
		var state := WorldState.from_data(initial)
		while state.calendar.cycle < int(route[1]):
			state.advance_period()
		_expect(state.story_timeline.choose(state, "grain_restitution", route[0]), "Князь по-прежнему может распорядиться найденным грузом до конца августа")
		if not str(route[2]).is_empty():
			while state.calendar.cycle < 12:
				state.advance_period()
			_expect(state.story_timeline.choose(state, "grain_debt_hearing", route[2]), "Летний суд урегулирует счёт до сентября")
		while state.calendar.cycle < 18:
			state.advance_period()
		_expect(AUTUMN_COUNCIL.case_for(state, CASE_ID).is_empty(), "Сентябрьское заседание не подменяет летнее")
		state.advance_period()
		state = WorldState.from_data(state.to_data())
		var case_open := not AUTUMN_COUNCIL.case_for(state, CASE_ID).is_empty()
		_expect(case_open == bool(route[3]), "Осенью судьи разбирают только опечатанное зерно без летнего вердикта")
		if not case_open:
			continue
		var summer := state.campaign_outcome.to_data()
		var custody := _dossier_entry(state, "grain_custody")
		_expect(_dossier_entry(state, "autumn_grain_custody").is_empty() and AUTUMN_COUNCIL.coda(state).is_empty(),
			"Пока мешки под печатью и ждут решения, осенней расписки и заключительной сцены нет")
		for ruling: Array in [["split", 3, 0], ["villages", 6, 4], ["creditor", 0, 0]]:
			var branch := WorldState.from_data(state.to_data())
			branch.state_treasury = 0
			var grain := int(branch.resources["grain"])
			if int(ruling[2]) > 0:
				var before := branch.to_data()
				_expect(AUTUMN_COUNCIL.choose(branch, CASE_ID, ruling[0]).is_empty() and branch.to_data() == before,
					"Без четырёх монет суд не списывает частичную оплату")
				branch.state_treasury = int(ruling[2])
			_expect(not AUTUMN_COUNCIL.choose(branch, CASE_ID, ruling[0]).is_empty(), "Суд может оформить выбранное распределение")
			var verdict: Dictionary = branch.facts.get("autumn_grain_verdict", {})
			_expect(verdict.get("choice") == ruling[0] and int(verdict.get("village_shares", -1)) == int(ruling[1])
				and int(verdict.get("miller_shares", -1)) == 6 - int(ruling[1]) and int(verdict.get("coins_paid", -1)) == int(ruling[2])
				and branch.state_treasury == 0 and int(branch.resources["grain"]) == grain,
				"Опечатанные шесть мер уходят сторонам без прибавки в княжеский амбар")
			_expect(branch.campaign_outcome.to_data() == summer and _dossier_entry(branch, "grain_custody") == custody
				and not str(CHAPTER_OBLIGATIONS.entries(branch)).contains("Зерно под печатью судей"),
				"Осенняя выдача закрывает текущее обязательство и оставляет летнюю историю")
			var autumn_custody := _dossier_entry(branch, "autumn_grain_custody")
			var receipt_phrase: String = {"split": "Три получил Гаврила", "villages": "Казна отдельно заплатила", "creditor": "мельник получил все шесть мер"}[ruling[0]]
			_expect(str(autumn_custody.get("text", "")).contains(receipt_phrase),
				"В досье появляется отдельная сентябрьская расписка с фактическим распределением")
			var resumed := WorldState.from_data(branch.to_data())
			_expect(AUTUMN_COUNCIL.case_for(resumed, CASE_ID).has("record")
				and _dossier_entry(resumed, "autumn_grain_custody") == autumn_custody
				and AUTUMN_COUNCIL.choose(resumed, CASE_ID, "split").is_empty(), "Осеннее распоряжение нельзя повторить после загрузки")
			_expect(AUTUMN_COUNCIL.case_for(resumed, "relief").is_empty(), "Гаврила не возвращается с новым списком в день суда")
			if ruling[0] == "creditor":
				_expect(AUTUMN_COUNCIL.advance_week(resumed) and AUTUMN_COUNCIL.week(resumed) == 2,
					"После выдачи всей доли мельнику Гавриле назначают отдельную встречу на следующую неделю")
				_expect(not AUTUMN_COUNCIL.choose(resumed, "relief", "miller_credit").is_empty()
					and int(resumed.facts.get("autumn_relief_detail", {}).get("amount", 0)) == 3
					and not AUTUMN_COUNCIL.case_for(resumed, "miller_bill").is_empty(),
					"Осенние три меры и счёт за новую доставку возникают отдельно от старого груза")
			else:
				_expect(not AUTUMN_COUNCIL.can_advance_week(resumed), "При выдаче для деревень не появляется пустая неделя под ту же просьбу")

func _test_autumn_relief_after_direct_delivery_or_reserve() -> void:
	var summer := _milling_restitution_fixture()
	while summer.calendar.cycle < 18:
		summer.advance_period()
	_expect(AUTUMN_COUNCIL.coda(summer).is_empty(), "Заключительная сцена относится к сыгранной осени")
	var delivered := WorldState.from_data(summer.to_data())
	_expect(delivered.story_timeline.choose(delivered, "grain_restitution", "villages"), "Поздний прямой возврат остаётся доступен")
	delivered.advance_period()
	_expect(delivered.facts.get("grain_restitution_result") == "delivered"
		and AUTUMN_COUNCIL.case_for(delivered, "relief").is_empty(),
		"После доставки всех зимних мешков старосты не возвращаются с просьбой о трёх мерах из запаса")
	_expect(summer.story_timeline.choose(summer, "grain_restitution", "reserve")
		and not summer.facts.has("grain_restitution_result") and AUTUMN_COUNCIL.case_for(summer, "relief").is_empty(),
		"Подписанный приказ пока не означает, что склад уже передал мешки в запас")
	summer.advance_period()
	var reserve := WorldState.from_data(summer.to_data())
	var terms := AUTUMN_COUNCIL.case_for(reserve, "relief")
	var custody := _dossier_entry(reserve, "grain_custody")
	_expect(reserve.facts.get("grain_restitution_result") == "in_reserve"
		and terms.get("options", {}).has("hold_reserve") and str(terms.get("context", "")).contains("старого счёта за помол")
		and str(CHAPTER_OBLIGATIONS.entries(reserve)).contains("Зерно из общего запаса")
		and AUTUMN_COUNCIL.coda(reserve).is_empty(),
		"После подтверждения груза Гаврила приходит за отдельной осенней выдачей")
	for shortage: Array in [[0, 3], [1, 2]]:
		var poor := WorldState.from_data(reserve.to_data())
		poor.state_treasury = int(shortage[0])
		poor.resources["grain"] = int(shortage[1])
		var before := poor.to_data()
		_expect(AUTUMN_COUNCIL.choose(poor, "relief", "dispatch").is_empty() and poor.to_data() == before,
			"Недостача монеты на подводы или трёх мер зерна не должна списывать остальное")
	for choice: Array in [["dispatch", "delivered", 3, 0, 1, 3], ["miller_credit", "delivered_on_credit", 3, 3, 0, 2], ["hold_reserve", "reserve_held", 0, 0, 0, -3]]:
		var branch := WorldState.from_data(reserve.to_data())
		var choice_id := str(choice[0])
		var pickup := choice_id == "dispatch"
		var credit := choice_id == "miller_credit"
		var starting_grain := 3 if pickup else (0 if credit else 5)
		var rural := branch.factions["rural"] as FactionState
		var previous_disposition := rural.disposition
		branch.state_treasury = int(choice[4])
		branch.resources["grain"] = starting_grain
		_expect(not AUTUMN_COUNCIL.choose(branch, "relief", choice_id).is_empty(),
			"Можно исполнить выдачу по выбранному варианту и отказаться без расходов")
		var delivery: Dictionary = branch.facts.get("autumn_relief_detail", {})
		_expect(delivery.get("status") == choice[1] and int(delivery.get("amount", -1)) == int(choice[2])
			and int(delivery.get("future_cost", -1)) == int(choice[3]) and branch.state_treasury == 0
			and int(branch.resources["grain"]) == starting_grain - (3 if pickup else 0)
			and rural.disposition == previous_disposition + int(choice[5])
			and _dossier_entry(branch, "grain_custody") == custody and _dossier_entry(branch, "autumn_grain_custody").is_empty(),
			"Расходы и выдача записываются отдельно от шести зимних мер и судебной расписки")
		_expect(AUTUMN_COUNCIL.case_for(branch, "miller_bill").is_empty() != credit
			and not AUTUMN_COUNCIL.case_for(branch, "miller_work").is_empty()
			and not str(CHAPTER_OBLIGATIONS.entries(branch)).contains("Зерно из общего запаса")
			and AUTUMN_COUNCIL.coda(branch).is_empty(),
			"Только новый груз создаёт второй счёт. Пока прежний расчёт открыт, заключительной сцены нет")
		_expect(not AUTUMN_COUNCIL.choose(branch, "court", "keep_internal_checks").is_empty()
			and not AUTUMN_COUNCIL.choose(branch, "miller_work", "extend").is_empty(),
			"Оба осенних вопроса можно закрыть решениями при пустой казне")
		if credit:
			_expect(not AUTUMN_COUNCIL.choose(branch, "miller_bill", "first_receipts").is_empty()
				and AUTUMN_COUNCIL.pending_count(branch) == 0 and AUTUMN_COUNCIL.can_advance_week(branch)
				and AUTUMN_COUNCIL.coda(branch).is_empty(),
				"Назначенный следующий торг задерживает заключительную сцену даже при пустом списке дел")
			_expect(AUTUMN_COUNCIL.advance_week(branch)
				and not AUTUMN_COUNCIL.choose(branch, "market_receipts", "carry_shortfall").is_empty()
				and int(branch.facts["autumn_relief_detail"].get("remaining_cost", 0)) == 2
				and int(branch.facts[MILLERS_CLAIM.CASE_ID]["autumn_payment"]["remaining"]) == 4,
				"Сборы торга уменьшают новый долг за доставку и оставляют старый счёт за помол")
		var resumed := WorldState.from_data(branch.to_data())
		var coda := AUTUMN_COUNCIL.coda(resumed)
		_expect(not AUTUMN_COUNCIL.has_pending_business(resumed)
			and coda.contains("не выдали ни одной" if choice_id == "hold_reserve" else "вся партия дошла")
			and AUTUMN_COUNCIL.choose(resumed, "relief", choice_id).is_empty(),
			"После исполнения всех осенних решений заключительная сцена показывает фактический итог и переживает загрузку")
		_expect(str(CHAPTER_OBLIGATIONS.entries(resumed)).contains("Просьба старост о зерне") == (choice_id == "hold_reserve"),
			"Отказ в осенней выдаче сохраняет просьбу старост в журнале, оплаченная выдача её закрывает")

func _test_rural_repair_can_be_funded_with_grain_or_a_signed_commitment() -> void:
	const CASE_ID := "rural_repair"
	var state := WorldState.new()
	while state.calendar.cycle < 12:
		state.advance_period()
	state.story_timeline.resolved["grain_restitution"] = {"choice": "court", "cycle": 10}
	state.facts["grain_restitution_result"] = "registered"
	var split := WorldState.from_data(state.to_data())
	split.story_timeline.choose(split, "grain_debt_hearing", "split")
	split.advance_period()
	_expect(CASE_ID not in split.story_timeline.available_events(13), "Уже получившие долю старосты не должны возвращаться с этой просьбой")
	_expect(state.story_timeline.choose(state, "grain_debt_hearing", "creditor"), "Решение отдать зерно мельнику должно быть доступно")
	var verdict_file := str(SEAL_CASE_FILE.entries(state))
	_expect(verdict_file.contains("мельник получил все шесть мер") and verdict_file.contains("Старосты ждут ответа"),
		"В досье должны быть отдельно решение суда и открытая просьба старост")
	_expect(CASE_ID not in state.story_timeline.available_events(12), "Гавриле нужен период, чтобы собрать список дворов")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	_expect(CASE_ID in state.story_timeline.available_events(13), "Список дворов должен появиться после загрузки")
	state.state_treasury = 0
	state.resources["grain"] = 2
	_expect(not state.story_timeline.choose(state, CASE_ID, "public_receipts") and int(state.resources["grain"]) == 2, "Нельзя списать зерно сверх запаса")
	var credit := WorldState.from_data(state.to_data())
	_expect(credit.story_timeline.choose(credit, CASE_ID, "winter_credit") and int(credit.resources["grain"]) == 2, "Осенняя очередь должна быть доступна без расхода")
	_expect(str(SEAL_CASE_FILE.entries(credit)).contains("Расписка о получении ещё не поступила"),
		"Грамота об осенней очереди ещё не подтверждает выдачу")
	var direct := WorldState.from_data(state.to_data())
	direct.resources["grain"] = 3
	_expect(direct.story_timeline.choose(direct, CASE_ID, "public_receipts") and int(direct.resources["grain"]) == 0, "Немедленная выдача должна расходовать ровно три меры")
	direct = WorldState.from_data(direct.to_data())
	_expect(direct.facts.get("rural_repair") == "public_receipts" and not direct.story_timeline.choose(direct, CASE_ID, "winter_credit"), "Выданное зерно нельзя повторно заменить грамотой после загрузки")
	var compensation_file := str(SEAL_CASE_FILE.entries(direct))
	_expect(compensation_file.contains("мельник получил все шесть мер") and compensation_file.contains("деревням выдали три меры из княжеского запаса"),
		"Новая выдача не должна подменять первоначальное решение о шести мерах")
	while direct.advance_period():
		pass
	_expect(not str(direct.campaign_outcome.obligations).contains("Просьба старост о зерне"), "Исполненная выдача снимает просьбу старост с повестки")
	while state.advance_period():
		pass
	_expect(state.facts.get("rural_repair") == "missed", "Пропуск просьбы старост должен остаться в итогах главы")
	_expect(str(SEAL_CASE_FILE.entries(state)).contains("Гаврила ушёл без зерна и без грамоты"),
		"Досье должно отличать пропущенную просьбу от назначенной выдачи")
	_expect(str(state.campaign_outcome.obligations).contains("Просьба старост о зерне"),
		"Если Гаврила ушёл без помощи, его просьба остаётся открытой в эпилоге")

func _test_autumn_grain_fulfills_the_commitment_once() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 17:
		state.advance_period()
	state.story_timeline.choose(state, "night_of_second_seal", "capital")
	state.facts["grain_restitution_result"] = "registered"
	state.facts["grain_debt_verdict"] = "creditor"
	state.facts["rural_repair"] = "winter_credit"
	var cases: Array[Dictionary] = state.conversations.decision_cases("miron", state)
	_expect(str(cases).contains("грамоту Гаврилы"), "Мирон должен связать порядок проверки с осенней грамотой")
	state.conversations.choose(state, "miron", "weigh_grain_in_public")
	state.advance_period()
	_expect(not state.facts.has("autumn_grain_delivery"), "Грамота не должна расходовать зерно до начала осени")
	state.council.appointments.clear()
	state.development.levels["granary"] = 1
	state.technology.unlocked.clear()
	for summer_stock: int in [0, 7, 9]:
		var branch := WorldState.from_data(state.to_data())
		branch.resources["grain"] = summer_stock
		branch.advance_period()
		var expected := clampi(summer_stock - 5, 0, 3)
		var balance := maxi(0, summer_stock - 5) - expected
		_expect(branch.facts.get("autumn_grain_delivery") == expected and branch.resources["grain"] == balance,
			"Выдача должна использовать остаток после месячного расчёта и списывать только фактическое количество")
		_expect(str(branch.period_report["notes"]).contains("Первая осенняя выдача"), "После выдачи должна появиться сводка")
		var delivery_note := "выдали ноль мер" if expected == 0 else "выдали %d из трёх мер княжеского запаса" % expected
		_expect(str(SEAL_CASE_FILE.entries(branch)).contains(delivery_note),
			"В досье указывается фактическая осенняя выдача даже при пустом запасе")
		var obligations := str(branch.campaign_outcome.obligations)
		_expect(not obligations.contains("Просьба старост о зерне") and obligations.contains("Осенняя выдача зерна") == (expected < 3),
			"После осенней выдачи в эпилоге остаётся только недостача по грамоте")
		if expected > 0:
			_expect(str(branch.period_report["notes"]).contains("поставил гирю"), "Осенняя выдача должна учитывать порядок, согласованный с Мироном")
		branch = WorldState.from_data(branch.to_data())
		branch.story_timeline.settle_autumn_delivery(branch)
		_expect(branch.resources["grain"] == balance and branch.facts.get("autumn_grain_delivery") == expected, "Автосохранение не должно приводить к повторной выдаче")

func _test_autumn_reserve_protects_grain_for_the_signed_commitment() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 18:
		state.advance_period()
	state.council.appointments.clear()
	state.development.levels["granary"] = 1
	state.technology.unlocked.clear()
	state.resources["grain"] = 2
	_expect(state.story_timeline.autumn_reserve_available(state) == 0 and not state.story_timeline.reserve_autumn_grain(state, 1)
		and state.resources["grain"] == 2, "Зерно откладывают только под действующую осеннюю грамоту")
	state.facts["rural_repair"] = "winter_credit"
	state.incapacitated_periods = 1
	_expect(state.story_timeline.autumn_reserve_available(state) == 0 and not state.story_timeline.reserve_autumn_grain(state, 1),
		"Распоряжение о новом резерве недоступно, пока князь болен")
	state.incapacitated_periods = 0
	_expect(str(CHAPTER_REVIEW.entries(state)).contains("отложено 0 из 3 мер"),
		"Перед эпилогом игроку предлагают отложить зерно, пока в амбаре есть свободный запас")
	_expect(state.story_timeline.autumn_reserve_available(state) == 2
		and not state.story_timeline.reserve_autumn_grain(state, -1)
		and not state.story_timeline.reserve_autumn_grain(state, 0)
		and not state.story_timeline.reserve_autumn_grain(state, 3) and state.resources["grain"] == 2,
		"Недопустимый размер резерва не изменяет амбар")
	_expect(state.story_timeline.reserve_autumn_grain(state, 2) and state.resources["grain"] == 0
		and state.story_timeline.autumn_reserved_grain(state) == 2 and state.story_timeline.autumn_reserve_available(state) == 0,
		"Две отложенные меры сразу списываются из доступного зерна")
	_expect(not str(CHAPTER_REVIEW.entries(state)).contains("autumn_reserve"),
		"При пустом свободном запасе список последних дел не предлагает невыполнимое распоряжение")
	state = WorldState.from_data(state.to_data())
	state.story_timeline.settle_autumn_delivery(state)
	_expect(state.story_timeline.autumn_reserved_grain(state) == 2 and state.resources["grain"] == 0
		and not state.facts.has("autumn_grain_delivery"), "Загрузка сохраняет отдельный резерв до наступления осени")
	var topped_up := WorldState.from_data(state.to_data())
	topped_up.resources["grain"] = 6
	_expect(topped_up.story_timeline.autumn_reserve_available(topped_up) == 1
		and not topped_up.story_timeline.reserve_autumn_grain(topped_up, 2)
		and topped_up.story_timeline.reserve_autumn_grain(topped_up, 1) and topped_up.resources["grain"] == 5
		and topped_up.story_timeline.autumn_reserve_available(topped_up) == 0,
		"Можно пополнить резерв до трёх мер, а приказ сверх этого предела отклоняется")
	topped_up.advance_period()
	_expect(topped_up.facts.get("autumn_grain_delivery") == 3 and topped_up.resources["grain"] == 0,
		"Полный резерв выдаётся даже тогда, когда месячный расход исчерпал свободный запас")
	var surplus := WorldState.from_data(state.to_data())
	surplus.resources["grain"] = 8
	surplus.advance_period()
	_expect(surplus.facts.get("autumn_grain_delivery") == 3 and surplus.resources["grain"] == 2,
		"В осеннюю выдачу берут из свободного запаса только недостающую меру")
	state.advance_period()
	_expect(state.facts.get("autumn_grain_delivery") == 2 and state.resources["grain"] == 0
		and state.story_timeline.autumn_reserved_grain(state) == 0 and state.story_timeline.autumn_reserve_available(state) == 0,
		"При пустом амбаре старосты получают сохранённые две меры, после чего резерв закрывается")
	var reserve_changes: Array = state.period_report["changes"].filter(func(change: Dictionary) -> bool:
		return change["id"] == "autumn_grain_reserved")
	_expect(reserve_changes.size() == 1 and reserve_changes[0]["before"] == 2 and reserve_changes[0]["after"] == 0
		and str(state.period_report["notes"]).contains("открыли отдельный ларь"),
		"Осенняя сводка показывает выдачу из ранее отложенного зерна")
	state = WorldState.from_data(state.to_data())
	var report_count := state.story_timeline.reports.size()
	state.story_timeline.settle_autumn_delivery(state)
	_expect(not state.story_timeline.reserve_autumn_grain(state, 1) and state.facts.get("autumn_grain_delivery") == 2
		and state.resources["grain"] == 0 and state.story_timeline.reports.size() == report_count,
		"После загрузки эпилога нельзя сделать повторную выдачу или распоряжение о резерве")

func _test_riverside_recovery_follows_the_actual_outbreak() -> void:
	const CASE_ID := "fever_recovery"
	var state := WorldState.new()
	while state.calendar.cycle < 10:
		state.advance_period()
	state.story_timeline.choose(state, "fever_outbreak", "quarantine")
	_expect(CASE_ID not in state.story_timeline.available_events(10), "Двор должен получить новый доклад после первой реакции на горячку")
	state.advance_period()
	_expect(CASE_ID in state.story_timeline.available_events(11) and str(state.period_report["notes"]).contains("Что нужно речному кварталу"), "Сводка должна сообщить о новом решении")
	_expect(str(state.story_timeline.contextual_definition(state, CASE_ID)["summary"]).contains("Оцепление жилых улиц"), "Описание должно учитывать ранее введённое оцепление")
	state.state_treasury = 0
	state.public_health = 60
	var grain := int(state.resources["grain"])
	var poor := WorldState.from_data(state.to_data())
	poor.resources["grain"] = 3
	_expect(not poor.story_timeline.choose(poor, CASE_ID, "bread_rosters") and poor.resources["grain"] == 3, "Нельзя отправить больше зерна, чем есть в амбаре")
	for option: String in ["well_watch", "bread_rosters", "reopen_trade"]:
		var branch := WorldState.from_data(state.to_data())
		_expect(branch.story_timeline.choose(branch, CASE_ID, option), "Каждое распоряжение о помощи должно работать без монет")
		_expect(branch.resources["grain"] == grain - (4 if option == "bread_rosters" else 0) and not branch.facts.has("fever_recovery"), "Выдача списывает зерно сразу, последствие требует периода")
		branch = WorldState.from_data(branch.to_data())
		branch.advance_period()
		var expected_health: int = {"well_watch": 63, "bread_rosters": 61, "reopen_trade": 56}[option]
		_expect(branch.facts.get("fever_recovery") == option and branch.public_health == expected_health, "Доклад должен учитывать выбранное действие после загрузки")
		_expect(branch.state_treasury == (5 if option == "reopen_trade" else 0), "Пошлина должна появиться только при открытии грузового двора")
		_expect(str(branch.period_report["notes"]).contains("Донесение из речного квартала"), "Последствие должно быть видно в итогах следующего периода")
		if option == "well_watch":
			branch.state_treasury = 3
			_expect(branch.story_timeline.choose(branch, "tikhon_pump", "field_test") and branch.public_health == 67, "Осмотр колодцев должен улучшать испытание насоса")
		while branch.calendar.cycle < 17:
			branch.advance_period()
		branch.resources["grain"] = 20
		_expect(branch.story_timeline.choose(branch, "night_of_second_seal", "border"), "Приказы у ворот должны исполняться и после горячки")
		var expected_aid: String = {"well_watch": "well_crews", "bread_rosters": "bread_neighbors", "reopen_trade": "gate_register"}[option]
		_expect(branch.facts.get("river_night_help") == expected_aid and branch.resources["grain"] == (12 if option == "well_watch" else 11),
			"Подготовка квартала должна менять помощь у горящих складов и фактическую потерю зерна")
	var supervised := WorldState.from_data(state.to_data())
	supervised.technology.unlocked.append("sanitation")
	supervised.story_timeline.choose(supervised, CASE_ID, "reopen_trade")
	supervised.advance_period()
	_expect(supervised.public_health == 59, "Изученная санитария должна снижать ущерб при возобновлении погрузки")

func _test_pump_charter_has_distinct_monthly_results() -> void:
	const CASE_ID := "pump_charter"
	var state := WorldState.new()
	while state.calendar.cycle < 12:
		state.advance_period()
	var ended := WorldState.from_data(state.to_data())
	ended.story_timeline.choose(ended, "tikhon_pump", "dismiss")
	state.story_timeline.choose(state, "tikhon_pump", "workshop")
	while state.calendar.cycle < 14:
		state.advance_period()
		ended.advance_period()
	_expect(CASE_ID not in state.story_timeline.available_events(14), "Лицензия не должна появляться до окончания работы в литейной")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	ended.advance_period()
	_expect(CASE_ID in state.story_timeline.available_events(15) and state.facts.get("tikhon_pump") == "workshop_ready",
		"Договор должен появляться после доработки насоса, даже если игрок загрузился раньше")
	_expect(CASE_ID not in ended.story_timeline.available_events(15), "Отказ от насоса не должен создавать действующее устройство")
	var shared := WorldState.from_data(state.to_data())
	var licensed := WorldState.from_data(state.to_data())
	shared.public_health = 60
	licensed.public_health = 60
	_expect(shared.story_timeline.choose(shared, CASE_ID, "open_plans") and licensed.story_timeline.choose(licensed, CASE_ID, "guild_license"), "Оба договора о насосе должны быть доступны")
	shared.advance_period()
	licensed.advance_period()
	_expect(shared.public_health == licensed.public_health + 1 and licensed.state_treasury == shared.state_treasury + 2,
		"Открытые чертежи и лицензия должны по-разному работать при месячном расчёте")
	_expect(str(licensed.period_report["notes"]).contains("лицензия на насос +2"), "Плату цеха должно быть видно в месячной сводке")
	_expect(str(shared.period_report["notes"]).contains("Вклад в здоровье жителей при расчёте +2"), "Первая сводка должна объяснять, какая часть прибавки связана с насосом")
	while licensed.advance_period():
		pass
	var pump_reports := licensed.story_timeline.reports.filter(func(report: Dictionary) -> bool: return report["title"] == "Первый отчёт о работе насоса")
	_expect(pump_reports.size() == 1 and str(licensed.period_report["notes"]).contains("лицензия на насос +2"), "Лицензия должна приносить плату каждый месяц, а отчёт о запуске появляться один раз")

func _test_epilogue_preserves_pending_obligations() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 18:
		state.advance_period()
	state.facts["debt_to_family"] = 7
	state.facts["rural_repair"] = "winter_credit"
	state.facts["grain_restitution_result"] = "registered"
	state.resources["grain"] = 0
	state.council.appointments.clear()
	state.development.levels["granary"] = 1
	state.technology.unlocked.clear()
	var fulfilled := WorldState.from_data(state.to_data())
	fulfilled.facts.erase("debt_to_family")
	fulfilled.facts["grain_debt_verdict"] = "villages"
	fulfilled.resources["grain"] = 10
	fulfilled.advance_period()
	_expect(fulfilled.campaign_outcome.obligations.is_empty(), "Исполненные обязательства не должны появляться среди открытых")
	state.advance_period()
	var records := str(state.campaign_outcome.obligations)
	for title: String in ["Семейная расписка", "Осенняя выдача зерна", "Зерно под печатью судей"]:
		_expect(records.contains(title), "В эпилоге должно быть открытое дело «%s»" % title)
	var snapshot := state.to_data()
	var legacy := snapshot.duplicate(true)
	legacy["campaign_outcome"].erase("obligations")
	var restored := WorldState.from_data(legacy)
	_expect(restored.campaign_outcome.obligations == state.campaign_outcome.obligations, "Старое сохранение должно восстановить открытые дела из финальных фактов")
	legacy["facts"].erase("autumn_grain_delivery")
	legacy["facts"]["north_gate_relief"] = "cargo"
	restored = WorldState.from_data(legacy)
	var restored_records := str(restored.campaign_outcome.obligations)
	_expect(restored_records.contains("нет расписки о выдаче") and restored_records.contains("семьи ещё ждут допуска"), "Раннее сохранение должно отличать неизвестный исход от исполненного обязательства")
	snapshot["facts"].erase("debt_to_family")
	restored = WorldState.from_data(snapshot)
	_expect(restored.campaign_outcome.obligations == state.campaign_outcome.obligations, "Список на конец главы должен храниться как снимок")

func _test_authority_changes_cast_and_records_fallout() -> void:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.resolve(state)
	var occupied := state.justice.prisoners
	var custody := COURT_AUTHORITY.choose(state, "borin", "detain")
	_expect(not custody.is_empty() and state.justice.prisoners == occupied + 1, "Задержание должно занимать реальную камеру")
	_expect("borin" not in state.conversations.people_at("castle", state) and state.council.appointments["steward"] == "",
		"Задержанный казначей должен исчезнуть из зала и совета")
	_expect(not state.council.appoint(state, "steward", "borin"), "Задержанного нельзя назначить на должность")
	state.advance_period()
	_expect(_reports_contain(state.story_timeline, "Доклад судей"), "Доклад о задержании должен прийти в следующем периоде")
	COURT_AUTHORITY.choose(state, "borin", "release")
	_expect(state.justice.prisoners == occupied and "borin" in state.conversations.people_at("castle", state), "Освобождение должно вернуть персонажа в город")
	COURT_AUTHORITY.choose(state, "forge_master", "secret_removal")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	_expect("forge_master" not in state.conversations.people_at("smithy", state) and state.facts.get("court_order_exposed", false),
		"Тайный приказ должен пережить загрузку, менять состав локации и допускать огласку")

func _test_opening_promises_have_followthrough() -> void:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("solemn")
	state.opening_decision.choose_grain("purchase")
	state.opening_decision.choose_funding("family")
	state.opening_decision.resolve(state)
	var reactions := state.opening_decision.observed_reactions(state)
	var local_grain := int(state.resources["grain"])
	state.opening_followup.choose(state, "promise")
	var debt := int(state.facts.get("debt_to_family", 0))
	var treasury := state.state_treasury
	var family := state.family_treasury
	_expect(debt > 0 and not state.opening_followup.settle_family_debt(state, "repay").is_empty(), "Семейное обещание должно позволять вернуть заём")
	_expect(state.state_treasury == treasury - debt and state.family_treasury == family + debt, "Выплата семейного долга должна переводить ровно сумму долга")
	state.advance_period()
	_expect(state.facts.get("opening_grain_dispatch") == "contracted", "Покупка не должна мгновенно считаться доставкой")
	state.advance_period()
	_expect(state.facts.get("opening_grain_dispatch") == "delivered" and _reports_contain(state.story_timeline, "Сарнский обоз прибыл"),
		"О прибытии купленного обоза должен сообщить отдельный отчёт")
	_expect(int(state.resources["grain"]) == local_grain and state.opening_decision.observed_reactions(state) == reactions,
		"Покупка не тратит местное зерно, поздние решения не переписывают летопись похорон")

func _test_family_correspondence_tracks_promises_and_safeguards() -> void:
	var evacuated := WorldState.new()
	while evacuated.calendar.cycle < 11:
		evacuated.advance_period()
	evacuated.story_timeline.choose(evacuated, "family_warning", "evacuate")
	_expect(FAMILY_CORRESPONDENCE.terms(evacuated).is_empty(), "Письмо не должно появляться в момент отъезда")
	evacuated.advance_period()
	var listened := WorldState.from_data(evacuated.to_data())
	_expect(not FAMILY_CORRESPONDENCE.choose(listened, "listen").is_empty(), "Уехавшую семью должно быть можно выслушать через Ладу")
	_expect(FAMILY_CORRESPONDENCE.choose(listened, "guarantee").is_empty(), "Ответ на письмо нельзя заменить другим после отправки")
	listened = WorldState.from_data(listened.to_data())
	listened.advance_period()
	_expect(listened.facts.get("family_letter_reply") == "trust_through_lada" and str(SEAL_CASE_FILE.entries(listened)).contains("Смена у детской"),
		"Выслушав Аделу, игрок получает её показание после доставки ответа")
	FAMILY_CORRESPONDENCE.choose(evacuated, "guarantee")
	evacuated.advance_period()
	_expect(evacuated.facts.get("family_letter_reply") == "awaiting_guards", "Обещание без проверяемых условий не должно возвращать семью")
	while evacuated.calendar.cycle < 16:
		evacuated.advance_period()
	evacuated.story_timeline.choose(evacuated, "divided_command", "joint")
	evacuated.advance_period()
	_expect(evacuated.facts.get("family_letter_reply") == "ready_to_discuss", "После решения о совместной проверке Адела должна пересмотреть ответ")
	_expect("spouse" not in evacuated.conversations.people_at("castle", evacuated), "Согласие на проверку не должно переносить семью во дворец")

func _test_family_guard_review_waits_for_the_night() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 11:
		state.advance_period()
	_expect(state.story_timeline.choose(state, "family_warning", "evacuate"), "На семейной линии сначала нужно вывести детей из замка")
	state.advance_period()
	_expect(not FAMILY_CORRESPONDENCE.choose(state, "guarantee").is_empty(), "После отъезда князь должен письменно открыть возможность проверки")
	while state.calendar.cycle < 16:
		state.advance_period()
	var public_law := WorldState.from_data(state.to_data())
	_expect(state.story_timeline.choose(state, "divided_command", "joint"), "Общий штаб даёт проверяемое распоряжение о карауле")
	state.advance_period()
	_expect(not FAMILY_CORRESPONDENCE.choose(state, "share_guard_copy").is_empty(), "Лада должна принять распоряжение о сверке с дневной встречей")
	state.advance_period()
	_expect(state.facts.has("family_guard_review_due") and not state.facts.has("family_guard_review_result"),
		"Семья не должна приезжать, пока исход ночной тревоги ещё не записан")
	var safe := WorldState.from_data(state.to_data())
	_expect(FAMILY_CORRESPONDENCE.choose(safe, "invite_guard_review").is_empty(), "Загрузка сохраняет отправленное распоряжение, в том числе отложенное")
	_expect(safe.story_timeline.choose(safe, "night_of_second_seal", "capital"), "Игрок ещё может восстановить караул")
	safe.advance_period()
	_expect(safe.facts.get("family_guard_review_result") == "day_visit"
		and str(safe.campaign_outcome.summary_lines).contains("привезла детей на день")
		and "spouse" not in safe.conversations.people_at("castle", safe),
		"Когда проверка подтверждена, Адела привозит семью на встречу, сохраняя ночлег за городом")
	state.advance_period()
	_expect(state.facts.get("second_seal_crisis") == "command_collapsed" and state.facts.get("family_guard_review_result") == "unverified"
		and not str(state.campaign_outcome.summary_lines).contains("привезла детей на день"),
		"Провал охраны должен сорвать визит, даже если его предложили до ночи")
	_expect(public_law.story_timeline.choose(public_law, "divided_command", "daren"), "Назначение городских смен отдельно ещё не открывает проверку")
	public_law.advance_period()
	_expect(public_law.story_timeline.choose(public_law, "night_of_second_seal", "capital"), "Город должен пережить ночь перед слушанием")
	public_law.advance_period()
	_expect(FAMILY_CORRESPONDENCE.terms(public_law).is_empty() and public_law.story_timeline.choose(public_law, "new_rule", "law"),
		"В последнем периоде только открытый реестр позволяет выполнить обещание")
	_expect(not FAMILY_CORRESPONDENCE.choose(public_law, "invite_guard_review").is_empty(), "Сверку без встречи можно назначить в последний период")
	public_law.advance_period()
	_expect(public_law.facts.get("family_guard_review_result") == "reviewed"
		and str(public_law.campaign_outcome.summary_lines).contains("сверил книгу с караулом")
		and not str(public_law.campaign_outcome.summary_lines).contains("привезла детей на день"),
		"Проверка по открытому реестру должна дойти до эпилога, не назначая встречу с детьми")

func _test_family_conversations_close_with_different_outcomes() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 11:
		state.advance_period()
	var guards := WorldState.from_data(state.to_data())
	guards.story_timeline.choose(guards, "family_warning", "double_guard")
	_expect(not guards.conversations.choose(guards, "spouse", "introduce_guards").is_empty(), "После смены охраны князь должен иметь возможность познакомить детей с караулом")
	_expect(guards.conversations.choose(guards, "spouse", "ask_adela_to_introduce_guards").is_empty() and guards.facts.get("family_guard_handoff") == "introduced",
		"Знакомство должно закрывать противоположное распоряжение")
	_expect(not guards.conversations.choose(guards, "spouse", "new_guard_at_home").is_empty(), "Вопрос о реакции детей должен остаться доступным")
	state.story_timeline.choose(state, "family_warning", "bait")
	_expect(not state.conversations.choose(state, "spouse", "apologize_to_elina").is_empty() and state.facts.get("family_bait_repair") == "owned",
		"Последствие должно фиксировать личное признание ответственности")
	_expect(state.conversations.choose(state, "spouse", "defer_explaining_to_child").is_empty(), "Последствия разговора с ребёнком должны быть взаимоисключающими")

func _test_council_hearing_requires_evidence_to_keep_vardan_in_custody() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 14:
		state.advance_period()
	state.story_timeline.choose(state, "aglaia_invitation", "attend")
	state.advance_period()
	state.story_timeline.choose(state, "vardan_offer", "counterfeit")
	state.advance_period()
	_expect(state.facts.get("vardan_stance") == "in_custody" and not state.facts.get("second_seal_order_proof", false),
		"Вечер у Аглаи позволяет задержать Вардана даже без доказательств подделки")
	state.advance_period()
	state.story_timeline.choose(state, "night_of_second_seal", "capital")
	state.advance_period()
	_expect(COUNCIL_VERDICT.terms(state).is_empty(), "Слушание должно открываться только после принятия порядка разбирательства")
	state.story_timeline.choose(state, "new_rule", "law")
	var prisoners := state.justice.prisoners
	var restored := WorldState.from_data(state.to_data())
	restored.facts["second_seal_order_proof"] = true
	_expect(not COUNCIL_VERDICT.choose(restored, "handle_vardan").is_empty() and restored.facts.get("vardan_stance") == "in_custody" and restored.justice.prisoners == prisoners,
		"Доказанная подделка оставляет Вардана под стражей до проверки передачи печати")
	_expect(not COUNCIL_VERDICT.choose(state, "handle_vardan").is_empty() and state.facts.get("vardan_stance") == "released_for_hearing",
		"При недостатке улик Вардана отпускают под обязательство явиться")
	_expect(state.facts.get("second_seal_custody") == "judges" and state.justice.prisoners == prisoners - 1,
		"Освобождение уменьшает число задержанных и оставляет улику в описи судей")
	var reloaded := WorldState.from_data(state.to_data())
	_expect(COUNCIL_VERDICT.choose(reloaded, "publish_record").is_empty(), "После загрузки выбранное распоряжение нельзя заменить")
	reloaded.advance_period()
	_expect(str(reloaded.campaign_outcome.summary_lines).contains("Вардан освобождён до слушания"), "Книга главы должна помнить исход слушания после загрузки")

func _test_council_hearing_separates_charges_and_records_inaction() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 17:
		state.advance_period()
	state.story_timeline.choose(state, "night_of_second_seal", "capital")
	state.advance_period()
	state.story_timeline.choose(state, "new_rule", "law")
	var published := WorldState.from_data(state.to_data())
	_expect(COUNCIL_VERDICT.choose(published, "publish_record").contains("расхожд"), "Без надёжной сверки нужно огласить только расхождения")
	var petition := WorldState.from_data(state.to_data())
	petition.facts["court_order_exposed"] = true
	_expect(not COUNCIL_VERDICT.choose(petition, "separate_claims").is_empty() and petition.facts.get("court_petition_referred") == true,
		"Прошение семьи должно получить отдельную запись о княжеском приказе")
	petition.advance_period()
	_expect(petition.campaign_outcome.continuation_hook.contains("приняли прошение"), "В эпилоге должно быть видно, дошло ли прошение до судей")
	state.advance_period()
	var verdict: Dictionary = state.facts.get("council_verdict", {})
	_expect(verdict.get("choice") == "passed_over" and COUNCIL_VERDICT.terms(state).is_empty(), "Глава должна записать, если совет разошёлся без распоряжения")

func _test_night_order_review_distinguishes_the_evidence() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 3:
		state.advance_period()
	state.story_timeline.choose(state, "dead_prince_order", "quiet")
	state.conversations.choose(state, "secretary", "keep_copy")
	while state.calendar.cycle < 9:
		state.advance_period()
	state.story_timeline.choose(state, "savva_at_chapel", "arrest")
	_expect(state.facts.get("second_seal_order_proof") == true and NIGHT_ORDERS.terms(state).is_empty(),
		"Прежняя подмена уже проверена, но до Ночи отдельная сверка открываться не должна")
	while state.calendar.cycle < 17:
		state.advance_period()
	for route: Array in [["capital", "sealed", true], ["border", "open", false]]:
		var branch := WorldState.from_data(state.to_data())
		var stand: String = route[0]
		var mode: String = route[1]
		var verified: bool = route[2]
		_expect(branch.story_timeline.choose(branch, "night_of_second_seal", stand) and not NIGHT_ORDERS.confirmed(branch),
			"Даже уцелевшие ночные бумаги надо сверить отдельно")
		var guilds := branch.factions["guilds"] as FactionState
		var military := branch.factions["military"] as FactionState
		var guild_disposition := guilds.disposition
		var military_disposition := military.disposition
		var review := NIGHT_ORDERS.choose(branch, mode)
		_expect(not review.is_empty() and NIGHT_ORDERS.confirmed(branch) == verified,
			"Бумаги отбитого склада подтверждают подмену, а остатки после пожара могут её не подтвердить")
		if mode == "sealed":
			_expect(military.disposition == military_disposition + 1 and review.contains("запечатал список караульных"),
				"Закрытая сверка оставляет имена у писца")
		else:
			_expect(guilds.disposition == guild_disposition - 1 and review.contains("Старшины услышали вывод"),
				"Открытая сверка даёт городу увидеть, что спорных бумаг не хватает")
		branch = WorldState.from_data(branch.to_data())
		var record: Dictionary = branch.facts.get("night_order_review", {})
		var status := "Одна подмена подтверждена" if verified else "Сверка не дала достаточных сведений"
		_expect(record.get("choice") == mode and record.get("outcome") == review and NIGHT_ORDERS.choose(branch, mode).is_empty()
			and str(SEAL_CASE_FILE.entries(branch)).contains(status), "После загрузки в досье должен остаться фактический итог сверки")
		branch.advance_period()
		_expect(branch.story_timeline.choose(branch, "new_rule", "law"), "Порядок слушаний можно выбрать после ночной сверки")
		var hearing := str(COUNCIL_VERDICT.terms(branch).get("context", ""))
		_expect(hearing.contains("Прежний подлог") or hearing.contains("Подлог в прежнем деле"),
			"Суд должен отличать прежний подлог от ночной грамоты")
		_expect(hearing.contains("Имена караульных хранятся отдельно под печатью") == (mode == "sealed"),
			"Суд должен помнить, как хранятся имена караульных")
		var verdict := COUNCIL_VERDICT.choose(branch, "publish_record")
		var conclusion := "признали подложным" if verified else "пока не признали подложным"
		_expect(verdict.contains(conclusion) and (not verified or not verdict.contains("пока не признали подложным")),
			"Суд оглашает только тот вывод о ночной грамоте, который удалось подтвердить")
		branch.advance_period()
		var summary := str(branch.campaign_outcome.summary_lines)
		var audience_note := "Имена караульных хранятся у писца под печатью" if mode == "sealed" else "Старшины слышали вывод сверки"
		_expect(summary.contains(audience_note), "В эпилоге остаётся выбранный порядок оглашения ночной сверки")
	var closed := WorldState.from_data(state.to_data())
	closed.story_timeline.choose(closed, "night_of_second_seal", "capital")
	closed.advance_period()
	closed.story_timeline.choose(closed, "new_rule", "purge")
	_expect(NIGHT_ORDERS.choose(closed, "open").is_empty() and not NIGHT_ORDERS.choose(closed, "sealed").is_empty(),
		"Закрытая проверка не оглашает имена, но оставляет способ сверить найденную бумагу")

func _test_vardan_compensation_reaches_hearing_and_epilogue() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 15:
		state.advance_period()
	var refused := WorldState.from_data(state.to_data())
	refused.story_timeline.choose(refused, "vardan_offer", "refuse")
	refused.advance_period()
	_expect(not refused.period_report.get("vardan_compensation", false), "Встреча по условиям сделки не открывается после отказа")
	_expect(state.story_timeline.choose(state, "vardan_offer", "accept"), "Вардан должен передать печать по принятой сделке")
	_expect(not _has_vardan_compensation(state), "Заявления о старом грузе не должны появляться в ту же минуту, что сделка")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	_expect(_has_vardan_compensation(state) and state.period_report.get("vardan_compensation", false),
		"На следующем ходу после сделки разговор и переход из сводки должны открыться даже после загрузки")
	_expect(str(state.period_report.get("notes", [])).contains("Первый досмотр после сделки"), "Дарен должен доложить, что проверил новые рейсы")
	var branches := [
		["fund_quay_compensation", "two_paid", "Два хозяина приняли возмещение", "Двое купцов получили", "Двое хозяев складов получили"],
		["hear_quay_claims", "claims_registered", "Судьи приняли три заявления", "Судьи приняли каждое требование отдельно", "Судьи записали отдельные требования"],
		["", "", "", "распоряжения ещё нет", "Пострадавшие ещё ждут решения"]
	]
	for branch: Array in branches:
		var played := WorldState.from_data(state.to_data())
		if not str(branch[0]).is_empty():
			var gold := played.state_treasury
			var grain := int(played.resources["grain"])
			_expect(not played.conversations.choose(played, "vardan", branch[0]).is_empty() and not _has_vardan_compensation(played),
				"Принятое распоряжение должно закрыть все варианты данного разговора")
			_expect(gold == played.state_treasury and grain == int(played.resources["grain"]), "Частное возмещение не расходует казну и княжеское зерно")
			_expect(not played.facts.has("vardan_compensation_result"), "Распоряжение и выдача возмещения должны быть разными событиями")
		played = WorldState.from_data(played.to_data())
		played.advance_period()
		_expect(played.facts.get("vardan_compensation_result", "") == branch[1], "Результат распоряжения должен исполниться на следующем ходу после загрузки")
		if not str(branch[2]).is_empty():
			_expect(str(played.period_report.get("notes", [])).contains(branch[2]), "Сводка должна назвать точный исход по пропавшим грузам")
		played.story_timeline.choose(played, "night_of_second_seal", "capital")
		_expect(not _has_vardan_compensation(played), "Ночная тревога закрывает частный разговор по прежним рейсам")
		played.advance_period()
		_expect(not str(played.period_report.get("notes", [])).contains("Первый досмотр после сделки"), "Досмотр должен подтверждаться одним отчётом")
		if not str(branch[2]).is_empty():
			_expect(not str(played.period_report.get("notes", [])).contains(branch[2]), "Отчёт по потерям не должен появляться повторно")
		played.story_timeline.choose(played, "new_rule", "law")
		var hearing := COUNCIL_VERDICT.terms(played)
		var context := str(hearing.get("context", ""))
		_expect(context.contains(branch[3]) and context.contains("На ночные приказы гарантия не распространяется"),
			"Судьи должны отличать выплаты за прежние рейсы от расследования ночных приказов")
		_expect(not COUNCIL_VERDICT.choose(played, "handle_vardan").is_empty(), "После сделки Вардан должен согласиться объяснить судьям происхождение оттиска")
		played.advance_period()
		_expect(str(played.campaign_outcome.summary_lines).contains(branch[4]) and played.facts.get("second_seal_custody") == "crown",
			"Итог должен сохранить решение по убыткам и то, у кого осталась печать")

func _has_vardan_compensation(state: WorldState) -> bool:
	for entry: Dictionary in state.conversations.decision_cases("vardan", state):
		if entry["id"] == CharacterConversations.VARDAN_COMPENSATION_CASE:
			return true
	return false

func _test_late_audiences_reach_the_epilogue() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 15:
		state.advance_period()
	state.story_timeline.choose(state, "vardan_offer", "accept")
	state.advance_period()
	state.story_timeline.choose(state, "divided_command", "radomir")
	state.advance_period()
	state.story_timeline.choose(state, "night_of_second_seal", "capital")
	_expect(not state.conversations.choose(state, "miron", "weigh_grain_in_public").is_empty(), "После тревоги Мирон должен принять распоряжение о выдаче зерна")
	_expect(state.conversations.choose(state, "miron", "issue_ward_grain_receipts").is_empty(), "Выбранный порядок выдачи должен закрыть альтернативное решение")
	_expect(not state.conversations.choose(state, "daren", "pair_night_watch").is_empty(), "Дарен должен выслушать распоряжение о карауле")
	_expect(not state.conversations.choose(state, "vardan", "keep_city_quay_keys").is_empty(), "Вардан после сделки должен выслушать распоряжение о причале")
	while state.calendar.cycle < 19:
		state.advance_period()
	var ending := str(state.campaign_outcome.summary_lines)
	for detail in ["у весов", "у городского писца", "свидетелях обеих служб"]:
		_expect(ending.contains(detail), "Эпилог должен учитывать распоряжение из личного разговора: %s" % detail)

func _test_exchange_resolves_before_the_crisis() -> void:
	var base := WorldState.new()
	while base.calendar.cycle < 15:
		base.advance_period()
	var snapshots := base.to_data()
	var accepted := WorldState.from_data(snapshots)
	accepted.facts["savva_fate"] = "voluntary_witness"
	accepted.facts["second_seal_holder"] = "vardan"
	accepted.story_timeline.choose(accepted, "vardan_offer", "accept")
	_expect(accepted.facts.get("second_seal_custody") == "crown" and not accepted.facts.has("second_seal_holder"),
		"Возвращённая печать не должна одновременно считаться у Вардана")
	_expect(not accepted.facts.has("ilya_reply"), "Савва не должен получить письмо в ту же минуту, когда заключена сделка")
	accepted = WorldState.from_data(accepted.to_data())
	accepted.advance_period()
	_expect(accepted.facts.get("ilya_reply") == "letter" and str(SEAL_CASE_FILE.entries(accepted)).contains("почерк брата"),
		"Сделка должна дать Савве весть от брата даже после загрузки накануне")
	for prepared in [true, false]:
		var state := WorldState.from_data(snapshots)
		state.facts["second_seal_order_proof"] = prepared
		_expect(state.story_timeline.choose(state, "vardan_offer", "counterfeit"), "Обмен должен быть доступен по сюжету")
		state = WorldState.from_data(state.to_data())
		state.advance_period()
		var expected := "in_custody" if prepared else "escaped_exchange"
		_expect(state.facts.get("vardan_stance") == expected, "Обмен должен завершаться после загрузки, учитывая собранные улики")
		var night := state.story_timeline.contextual_definition(state, "night_of_second_seal")
		var expected_note := "под стражей" if prepared else "сорванного обмена"
		_expect(str(night["summary"]).contains(expected_note), "Кризис должен учитывать исход обмена")

func _test_fighting_and_recall_have_distinct_endings() -> void:
	var base := WorldState.new()
	while base.calendar.cycle < 17:
		base.advance_period()
	var recalled := WorldState.from_data(base.to_data())
	recalled.army.begin_border_battle("ambush")
	recalled.story_timeline.choose(recalled, "night_of_second_seal", "capital")
	_expect(recalled.facts.get("northern_patrol_recalled") == true and recalled.army.turn == 0,
		"Армия на позициях должна быть отозвана без выдуманного боя")
	var won := WorldState.from_data(base.to_data())
	won.army.begin_border_battle("ambush")
	won.army.start_combat()
	for turn in range(6):
		if won.army.status != ArmyState.BattleStatus.FIGHTING:
			break
		won.army.issue_order("retinue", "advance")
		won.army.issue_order("archers", "volley")
		won.army.issue_order("cavalry", "flank")
		won.army.resolve_turn()
	_expect(won.army.status == ArmyState.BattleStatus.VICTORY, "Победа должна быть достижима обычными приказами")
	won.story_timeline.choose(won, "night_of_second_seal", "capital")
	_expect(won.facts.get("northern_crossing") == "held" and not won.facts.get("northern_patrol_recalled", false),
		"Стратегический выбор не должен стирать выигранное столкновение")

func _test_diplomacy_and_workshop_issue_actual_reports() -> void:
	var state := WorldState.new()
	state.facts["envoy_meetings"] = "written_first"
	while state.calendar.cycle < 6:
		state.advance_period()
	state.story_timeline.choose(state, "border_courier", "envoy")
	while state.calendar.cycle < 8:
		state.advance_period()
	state.story_timeline.choose(state, "border_consequence", "reopen_talks")
	while state.calendar.cycle < 12:
		state.advance_period()
	_expect(state.facts.get("northern_negotiation") == "stand_down", "Подготовленные переговоры должны закончиться ответом соседа")
	state.story_timeline.choose(state, "tikhon_pump", "workshop")
	while state.calendar.cycle < 15:
		state.advance_period()
	_expect(state.facts.get("tikhon_pump") == "workshop_ready" and _reports_contain(state.story_timeline, "Тихон закончил"),
		"Оплата литейной должна через месяц давать готовый результат")

func _test_case_file_only_contains_discovered_evidence() -> void:
	var state := WorldState.new()
	_expect(SEAL_CASE_FILE.entries(state).is_empty(), "Папка расследования не должна заранее раскрывать зацепки")
	state.facts["father_warned_of_traitor"] = true
	state.advance_period()
	state.story_timeline.choose(state, "granary_roof", "inspect")
	var entries := SEAL_CASE_FILE.entries(state)
	_expect(entries.size() == 2 and entries[0]["status"] == "Требуется проверка" and entries[1]["status"] == "Документ",
		"Необходимо различать рассказ отца и спасённый документ")
	_expect("Вардан" not in str(entries), "К ранним уликам нельзя добавлять ещё не раскрытые имена")

func _test_renaming_preserves_save_roles_and_existing_text() -> void:
	var state := WorldState.new()
	var data := state.to_data()
	data.erase("text_revision")
	var old_spouse := WorldState.LEGACY_NAMES.find_key("Адела") as String
	var old_craftswoman := WorldState.LEGACY_NAMES.find_key("Ярина") as String
	data["characters"]["spouse"]["display_name"] = "Княгиня " + old_spouse
	data["characters"]["zlata"]["display_name"] = old_craftswoman + " Радич"
	data["opening_followup"]["spoken_text"] = old_spouse + " ждёт, когда " + old_craftswoman + " вернётся."
	var loaded := WorldState.from_data(data)
	_expect(loaded.characters["spouse"].display_name == "Княгиня Адела" and loaded.characters["zlata"].display_name == "Ярина Радич",
		"В старых сохранениях заменяются отображаемые имена, а идентификаторы остаются")
	_expect(loaded.opening_followup.spoken_text == "Адела ждёт, когда Ярина вернётся.", "Имена должны обновляться и в уже записанном диалоге")
	data["text_revision"] = 2
	data["characters"]["spouse"]["display_name"] = "Княгиня Анна"
	data["opening_followup"]["spoken_text"] = "Лада отвезёт письмо Анне."
	var previous_revision := WorldState.from_data(data)
	_expect(previous_revision.characters["spouse"].display_name == "Княгиня Адела" and previous_revision.opening_followup.spoken_text == "Лада отвезёт письмо Аделе.",
		"Предыдущий вариант имени и его падежи тоже должны обновляться при загрузке")

func _test_campaign_conversation_payoffs() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 3:
		state.advance_period()
	_expect(state.conversations.pending_story_topics(state).is_empty(), "Марек не должен звать на разговор до решения о печати")
	_expect(state.story_timeline.choose(state, "dead_prince_order", "quiet"), "Тихая проверка должна открыть разговор с Мареком")
	_expect(not state.conversations.choose(state, "secretary", "keep_copy").is_empty(), "Марек должен подготовить копию книги")
	while state.calendar.cycle < 6:
		state.advance_period()
	state.story_timeline.choose(state, "border_courier", "envoy")
	_expect(not state.conversations.choose(state, "radomir", "handover").is_empty(), "Радомир должен подготовить связных")
	state.advance_period()
	state.story_timeline.choose(state, "market_speech", "listen")
	_expect(not state.conversations.choose(state, "miron", "public_witnesses").is_empty(), "После встречи на площади Мирон должен найти свидетелей")
	while state.calendar.cycle < 9:
		state.advance_period()
	state = WorldState.from_data(state.to_data())
	state.story_timeline.choose(state, "savva_at_chapel", "arrest")
	_expect(bool(state.facts.get("second_seal_order_proof", false)), "Копия Марека должна сохранить проверяемую улику после исчезновения сумки Саввы")
	while state.calendar.cycle < 17:
		state.advance_period()
	var night := state.story_timeline.contextual_definition(state, "night_of_second_seal")
	_expect(str(night["summary"]).contains("Связные") and str(night["summary"]).contains("цеховых старшин"), "Подготовка в городе должна быть заметна во время кризиса")
	var border := WorldState.from_data(state.to_data())
	var grain := int(border.resources["grain"])
	_expect(border.story_timeline.choose(border, "night_of_second_seal", "border"), "Оборона границы должна разрешаться")
	_expect(int(border.resources["grain"]) == maxi(0, grain - 4), "Связные должны уменьшить потери зерна")
	var without_witnesses := WorldState.from_data(state.to_data())
	without_witnesses.facts.erase("miron_public_witnesses")
	(without_witnesses.characters["miron"] as CharacterState).respect = 0
	without_witnesses.story_timeline.choose(without_witnesses, "night_of_second_seal", "expose")
	_expect(without_witnesses.story_timeline.outcome("night_of_second_seal").contains("как однажды подменили грамоту")
		and not NIGHT_ORDERS.confirmed(without_witnesses),
		"Прежняя подмена должна помочь уговорить караул остаться у складов до новой сверки")
	(state.characters["miron"] as CharacterState).respect = 0
	_expect(state.story_timeline.choose(state, "night_of_second_seal", "expose"), "У игрока должна оставаться возможность обнародовать улики")
	_expect(state.story_timeline.outcome("night_of_second_seal").contains("двух цеховых старшин"), "Свидетели должны изменить исход даже при низком уважении Мирона")

func _test_finale_resolves_before_epilogue() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 18:
		state.advance_period()
	_expect("new_rule" not in state.story_timeline.available_events(18), "Совет о послевоенном устройстве не должен открываться до исхода кризиса")
	state.advance_period()
	_expect(state.campaign_outcome.generated and state.facts.get("new_rule") == "old_order_survived", "Пропущенный финал должен разрешиться до эпилога")
	_expect(not state.story_timeline.can_choose(state, "new_rule", "law"), "Нельзя менять исход после эпилога")

func _test_delayed_border_reply_keeps_decision_window() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 7:
		state.advance_period()
	_expect(state.story_timeline.choose(state, "border_courier", "envoy"), "Гонцу можно ответить во втором периоде")
	state.advance_period()
	_expect("border_consequence" not in state.story_timeline.available_events(8), "Посольство не должно возвращаться раньше срока")
	state.advance_period()
	state.advance_period()
	_expect("border_consequence" in state.story_timeline.available_events(10), "После возвращения посольства у князя должно быть два периода для решения")
	state.advance_period()
	_expect(state.story_timeline.resolved.get("border_consequence", {}).get("choice") == "neglected", "Просрочка должна наступить по истечении обоих периодов")

func _test_northern_terms_change_the_crossing_without_rewriting_the_battle() -> void:
	const CASE_ID := "northern_terms"
	var state := WorldState.new()
	state.conversations.choose(state, "envoy", "envoy_written_first")
	while state.calendar.cycle < 6:
		state.advance_period()
	state.story_timeline.choose(state, "border_courier", "envoy")
	while state.calendar.cycle < 8:
		state.advance_period()
	state.story_timeline.choose(state, "border_consequence", "reopen_talks")
	var refusal := WorldState.from_data(state.to_data())
	refusal.diplomacy.relations["north_march"] = -25
	while state.calendar.cycle < 10:
		state.advance_period()
		refusal.advance_period()
	_expect(CASE_ID not in state.story_timeline.available_events(10), "В день отвода войск договор ещё не готов")
	state.advance_period()
	refusal.advance_period()
	_expect(CASE_ID in state.story_timeline.available_events(11) and CASE_ID not in refusal.story_timeline.available_events(11), "Предложение о проверке должно зависеть от ответа Отмара")
	var legacy := state.to_data()
	legacy["story_timeline"]["resolved"]["border_consequence"].erase("inspection_offered")
	state = WorldState.from_data(legacy)
	_expect(CASE_ID in state.story_timeline.available_events(11), "Старое сохранение с принятым отводом должно открыть новые условия")
	for option: String in ["joint_ledger", "sealed_manifests", "refused_access"]:
		var branch := WorldState.from_data(state.to_data())
		_expect(branch.story_timeline.choose(branch, CASE_ID, option), "Каждый способ проверки должен работать")
		branch = WorldState.from_data(branch.to_data())
		_expect(not branch.story_timeline.choose(branch, CASE_ID, "joint_ledger"), "Подписанные условия нельзя заменить после загрузки")
		while branch.calendar.cycle < 17:
			branch.advance_period()
		branch.story_timeline.choose(branch, "night_of_second_seal", "capital")
		_expect(branch.facts.get("northern_crossing") == ("held" if option == "joint_ledger" else "contested"), "Сверка на месте должна отличаться от одних бумаг")
		branch.advance_period()
		branch.story_timeline.choose(branch, "north_gate_relief", "families")
		branch.advance_period()
		_expect(branch.facts.get("north_gate_followup") == ("cargo_cleared" if option == "joint_ledger" else "cargo_on_hold"),
			"Совместный журнал должен помочь пропустить муку после семей")
	while state.calendar.cycle < 17:
		state.advance_period()
	_expect(state.facts.get("northern_terms") == "ignored", "Оставленный договор должен закрыться до ночной тревоги")

func _test_north_gate_relief_changes_supply_or_shelter() -> void:
	const CASE_ID := "north_gate_relief"
	var state := WorldState.new()
	while state.calendar.cycle < 17:
		state.advance_period()
	state.army.status = ArmyState.BattleStatus.DEFEAT
	state.facts["northern_negotiation"] = "stand_down"
	state.facts["northern_terms"] = "joint_ledger"
	state.story_timeline.choose(state, "night_of_second_seal", "capital")
	_expect(state.facts.get("northern_crossing") == "lost" and CASE_ID not in state.story_timeline.available_events(17), "Договор не должен стирать поражение, а очередь у ворот появляется позже")
	state.advance_period()
	_expect(str(state.story_timeline.contextual_definition(state, CASE_ID)["summary"]).contains("у стен Ардена"), "После поражения помощь должна происходить у городских ворот")
	for option: String in ["families", "cargo"]:
		var branch := WorldState.from_data(state.to_data())
		var grain := int(branch.resources["grain"])
		_expect(branch.story_timeline.choose(branch, CASE_ID, option), "У ворот должен быть доступен выбор порядка")
		_expect(branch.resources["grain"] == grain + (4 if option == "cargo" else 0), "Первая очередь обоза должна пополнить запас, а пропуск семей оставляет груз ждать")
		_expect(branch.facts.get("north_gate_relief") == option and branch.facts.get("northern_crossing") == "lost", "Решение у ворот не должно менять исход у переправы")
		var reinforced := WorldState.from_data(branch.to_data())
		var order := reinforced.public_order
		_expect(not reinforced.conversations.choose(reinforced, "daren", "reinforce_north_gate").is_empty() and reinforced.public_order == order - 2, "Усиление должно забирать дозор с рынка")
		reinforced = WorldState.from_data(reinforced.to_data())
		if option == "families":
			reinforced.resources["grain"] = 0
			reinforced.council.appointments.clear()
			reinforced.development.levels["granary"] = 1
			reinforced.technology.unlocked.clear()
			reinforced.facts["rural_repair"] = "winter_credit"
		reinforced.advance_period()
		branch.advance_period()
		_expect(branch.facts.get("north_gate_followup") == ("cargo_on_hold" if option == "families" else "families_waiting"), "При нехватке сведений вторая очередь должна ждать")
		_expect(reinforced.facts.get("north_gate_followup") == ("cargo_cleared" if option == "families" else "families_sheltered"), "Усиленная смена должна завершить вторую проверку после загрузки")
		_expect(str(reinforced.period_report["notes"]).contains("Вторая смена у северных ворот"), "У итога должна быть отдельная запись в сводке")
		if option == "families":
			_expect(reinforced.facts.get("autumn_grain_delivery") == 3 and reinforced.resources["grain"] == 1, "Мука, принятая второй сменой, должна попасть в осеннюю выдачу")
		reinforced = WorldState.from_data(reinforced.to_data())
		var final_stock := int(reinforced.resources["grain"])
		reinforced.story_timeline.settle_north_gate(reinforced)
		_expect(reinforced.resources["grain"] == final_stock, "Загрузка эпилога не должна повторно принимать обоз")
	state.advance_period()
	_expect(state.facts.get("north_gate_relief") == "missed", "Ожидание у ворот должно отразиться в итогах, если решение пропущено")

func _test_north_shelter_follows_the_gate_check() -> void:
	const CASE_ID := "north_shelter"
	var state := WorldState.new()
	while state.calendar.cycle < 17:
		state.advance_period()
	state.story_timeline.choose(state, "night_of_second_seal", "capital")
	state.advance_period()
	_expect(CASE_ID not in state.story_timeline.available_events(18), "Сначала игрок должен решить, кого пропустить")
	state.story_timeline.choose(state, "north_gate_relief", "cargo")
	_expect(CASE_ID in state.story_timeline.available_events(18), "После решения у ворот остаётся время выбрать жильё")
	state.state_treasury = 0
	state.resources["grain"] = 0
	_expect(not state.story_timeline.choose(state, CASE_ID, "public_house"), "Нельзя выдать хлеб из пустого амбара")
	var parishes := WorldState.from_data(state.to_data())
	_expect(parishes.story_timeline.choose(parishes, CASE_ID, "parish_hosts"), "Старосты должны принять семьи и без запаса")
	parishes.advance_period()
	_expect(parishes.facts.get("north_shelter_result") == "parish_homes" and parishes.facts.get("north_gate_followup") == "families_waiting", "Расселение в приходах не должно подменять допуск в город")
	var yard := WorldState.from_data(state.to_data())
	yard.resources["grain"] = 2
	_expect(yard.story_timeline.choose(yard, CASE_ID, "public_house") and yard.resources["grain"] == 0, "Хлеб на ночлег должен списываться ровно один раз")
	var city_yard := WorldState.from_data(yard.to_data())
	city_yard.conversations.choose(city_yard, "daren", "reinforce_north_gate")
	city_yard.advance_period()
	_expect(city_yard.facts.get("north_shelter_result") == "city_yard", "Семьи, которых пропустили второй сменой, должны получить ночлег в городе")
	yard = WorldState.from_data(yard.to_data())
	yard.advance_period()
	_expect(yard.facts.get("north_shelter_result") == "outer_yard", "Семьям без пропуска нужен доступный ночлег снаружи")
	_expect(str(yard.period_report["notes"]).contains("Ночлег для семей"), "Сводка должна показать, куда отвели семьи")
	var saved := WorldState.from_data(yard.to_data())
	saved.story_timeline.settle_north_gate(saved)
	_expect(saved.story_timeline.reports == yard.story_timeline.reports, "Загрузка эпилога не должна повторять расселение")
	state.advance_period()
	_expect(state.facts.get("north_shelter_result") == "unassigned", "Временный ночлег должен остаться без продолжения при пропуске")

func _test_late_night_preserves_gate_relief_and_shelter() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 18:
		state.advance_period()
	_expect("north_gate_relief" not in state.story_timeline.available_events(18)
		and state.story_timeline.choose(state, "night_of_second_seal", "capital"),
		"Очередь у ворот не должна появляться раньше Ночи, которую ещё можно разыграть в последнем периоде")
	_expect(state.story_timeline.choose(state, "north_gate_relief", "families")
		and state.story_timeline.choose(state, "north_shelter", "parish_hosts"),
		"Последняя Ночь должна оставить оба решения доступными до эпилога")
	state = WorldState.from_data(state.to_data())
	state.advance_period()
	_expect(state.campaign_outcome.generated and state.facts.get("north_gate_relief") == "families"
		and state.facts.get("north_shelter_result") == "parish_homes",
		"При поздней Ночи эпилог учитывает как порядок у ворот, так и согласованный ночлег")

func _test_personal_choices_follow_location_and_health() -> void:
	var state := WorldState.new()
	while state.calendar.cycle < 10:
		state.advance_period()
	_expect(state.story_timeline.choose(state, "fever_outbreak", "clinics"), "Лечебницы должны открыть возможность подготовить испытание")
	var prepared := WorldState.from_data(state.to_data())
	var discouraged := WorldState.from_data(state.to_data())
	_expect(not prepared.conversations.choose(prepared, "tikhon", "prepare_trial").is_empty(), "Подготовка насоса должна быть доступна через разговор в школе")
	_expect(not discouraged.conversations.choose(discouraged, "tikhon", "mock").is_empty(), "Тихон должен запомнить насмешку")
	for trial: WorldState in [state, prepared, discouraged]:
		while trial.calendar.cycle < 12:
			trial.advance_period()
		trial.public_health = 50
		_expect(trial.story_timeline.choose(trial, "tikhon_pump", "field_test"), "Испытание должно работать при разных отношениях с Тихоном")
	_expect(prepared.public_health == 55 and state.public_health == 53 and discouraged.public_health == 51, "Подготовка и недоверие должны давать разные результаты испытания")
	var family := WorldState.new()
	while family.calendar.cycle < 11:
		family.advance_period()
	_expect(family.story_timeline.choose(family, "family_warning", "evacuate"), "Семью должно быть можно вывезти из столицы")
	_expect("spouse" not in family.conversations.people_at("castle", family), "Адела не должна оставаться во дворце после отъезда")
	while family.calendar.cycle < 14:
		family.advance_period()
	family.story_timeline.choose(family, "aglaia_invitation", "decline")
	_expect(family.story_timeline.outcome("aglaia_invitation").contains("написали Аделе"), "После отъезда отказ от вечера должен возвращать к семье через письмо")

func _test_location_content_references() -> void:
	var state := WorldState.new()
	for location_id: String in CITY_MAP.HOTSPOTS:
		_expect(LOCATION_CATALOG.has_location(location_id), "Для точки %s нужна сцена" % location_id)
	for location_id: String in state.conversations.LOCATION_CAST:
		var location := LOCATION_CATALOG.definition(location_id)
		var hotspots: Dictionary = location.get("hotspots", {})
		for person_id: String in state.conversations.LOCATION_CAST[location_id]:
			_expect(state.characters.has(person_id) and hotspots.has(person_id), "Для %s нужны персонаж и место в сцене %s" % [person_id, location_id])
			_expect(not state.conversations.profile(person_id).is_empty(), "У %s должен быть профиль для разговора" % person_id)
			for data: Dictionary in state.conversations.OPTIONS.get(person_id, {}).values():
				var required_event := str(data.get("requires_event", ""))
				var closing_event := str(data.get("closes_after", ""))
				if not required_event.is_empty():
					var choices: Dictionary = state.story_timeline.definition(required_event).get("choices", {})
					_expect(not choices.is_empty(), "У реплики %s нет исходного события %s" % [person_id, required_event])
					for choice: String in data.get("requires_choices", []):
						_expect(choice == "neglected" or choices.has(choice), "Реплика %s ссылается на неизвестное решение %s" % [person_id, choice])
				if not closing_event.is_empty():
					_expect(not state.story_timeline.definition(closing_event).is_empty(), "У реплики %s неизвестное событие закрытия %s" % [person_id, closing_event])

func _test_city_dilemmas_offer_distinct_free_choices() -> void:
	var sample := WorldState.new()
	for person_id: String in sample.conversations.CITY_CASES:
		var definition: Dictionary = sample.conversations.CITY_CASES[person_id]
		for option_id: String in definition["options"]:
			var state := WorldState.new()
			state.state_treasury = 0
			state.calendar.cycle = int(definition["start_cycle"])
			state.facts.merge(definition.get("requires_facts", {}))
			var event_id := str(definition.get("requires_event", ""))
			if not event_id.is_empty():
				state.story_timeline.resolved[event_id] = {"choice": definition["requires_choices"][0]}
			var option: Dictionary = definition["options"][option_id]
			_expect(not state.conversations.city_case_brief(person_id, state).is_empty(), "Игроку должен быть понятен повод для разговора с %s" % person_id)
			var before_fatigue := state.ruler_fatigue
			var response: String = state.conversations.choose(state, person_id, option_id)
			_expect(not response.is_empty() and state.state_treasury == int(option.get("gold_change", 0)), "При пустой казне должен работать вариант %s" % option_id)
			_expect(state.ruler_fatigue == before_fatigue + 1, "Разговор должен расходовать один пункт усталости")
			_expect(state.facts.get(definition["fact"]) == option["outcome"], "Ответ должен сохранять свой исход")
			var loaded := WorldState.from_data(state.to_data())
			_expect(loaded.conversations.last_response(person_id) == response, "Избранный вариант разговора должен сохраняться")
			_expect(str(loaded.conversations.city_case_brief(person_id, loaded)).is_empty(), "Завершённое дело не должно предлагать противоположный выбор после загрузки")

func _test_period_report_tracks_actual_changes() -> void:
	var opening_delivery := {
		"partial": "Ближние деревни получили восемь мер",
		"full": "приняли и в ближних, и в дальних деревнях",
		"purchase": "Купцы получили заказ",
		"defer": "Старосты уехали без нового зерна"
	}
	for choice_id: String in opening_delivery:
		var opening := WorldState.new()
		opening.opening_decision.choose_funeral("modest")
		opening.opening_decision.choose_grain(choice_id)
		opening.opening_decision.resolve(opening)
		opening.advance_period()
		var first_report := str(opening.period_report["highlights"])
		_expect(first_report.contains(opening_delivery[choice_id]) and first_report.contains("вода добралась до мешков")
			and first_report.contains("накладные зимнего обоза"),
			"Первая сводка должна показать фактический итог помощи и новое дело о протечке для варианта %s" % choice_id)
		_expect(first_report.contains("Новую доставку в дальние деревни") == (choice_id in ["partial", "defer"]),
			"Путь к Марте нужен только если дальние деревни ещё ждут решения")
		if choice_id == "purchase":
			opening.advance_period()
			_expect(str(opening.period_report["highlights"]).contains("привезли деревням оплаченное зерно"),
				"Сводка должна различать заказ купцам и фактическую доставку")
	var state := WorldState.new()
	_expect(state.period_report.is_empty(), "У новой кампании не должно быть отчёта за несыгранный период")
	state.advance_period()
	_expect(str(state.period_report["notes"]).contains("Вода в старом амбаре"), "В сводке должно появляться доступное после перехода дело")
	state.advance_period()
	var gold_before := state.state_treasury
	state.advance_period()
	var exact_delta := false
	for change: Dictionary in state.period_report["changes"]:
		if change["id"] == "state_treasury":
			exact_delta = change["before"] == gold_before and change["after"] == state.state_treasury
	_expect(exact_delta and state.period_report["cycle"] == state.calendar.cycle, "Сводка должна показывать фактическую разницу за последний переход")
	_expect(str(state.period_report["notes"]).contains("обычные сборы +8"), "Рядом с итогом казны должны быть видны источники месячного расчёта")
	state.dismiss_period_report()
	var data := state.to_data()
	var restored := WorldState.from_data(data)
	_expect(restored.period_report.get("dismissed") == true and restored.period_report.get("cycle") == state.calendar.cycle, "Сводка и факт закрытия должны сохраняться")
	_expect(restored.period_archive.size() == 2 and restored.period_archive[0]["cycle"] == 2, "Должны сохраняться прежние сводки в порядке ходов")
	data.erase("period_report")
	data.erase("period_archive")
	_expect(WorldState.from_data(data).period_report.is_empty(), "Старые сохранения без сводки должны загружаться")

func _test_story_history_preserves_choices_and_results() -> void:
	var state := WorldState.new()
	state.calendar.cycle = 2
	_expect(state.story_timeline.choose(state, "granary_roof", "inspect"), "Первое решение должно попасть в летопись")
	state.calendar.cycle = 3
	_expect(state.story_timeline.choose(state, "dead_prince_order", "public"), "Второе решение должно попасть в летопись")
	var history := state.story_timeline.resolved_history(6)
	_expect(history.size() == 2, "Летопись должна показывать все решения в пределах установленного лимита")
	_expect(str(history[0].get("event_id", "")) == "dead_prince_order", "Летопись должна начинаться с самого свежего решения")
	_expect(history[0].get("choice") == state.story_timeline.definition("dead_prince_order")["choices"]["public"], "Летопись должна хранить понятный текст выбранного действия")
	_expect(not str(history[0].get("outcome", "")).is_empty(), "Из летописи должен повторно открываться фактический результат")
	_expect(state.story_timeline.resolved_history(1).size() == 1, "Компактная летопись должна соблюдать лимит и не превращаться в полотно")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.story_timeline.resolved_history(6).size() == 2, "Летопись решений должна сохраняться вместе с кампанией")

func _test_neglected_events_and_border_branch() -> void:
	var neglected := WorldState.new()
	var grain_before := int(neglected.resources["grain"])
	neglected.advance_period()
	neglected.advance_period()
	neglected.advance_period()
	_expect(str((neglected.story_timeline.resolved["granary_roof"] as Dictionary).get("choice")) == "neglected", "Просроченная авария должна разрешаться сама")
	_expect(int(neglected.resources["grain"]) < grain_before, "Игнорирование крыши должно портить зерно")
	_expect(neglected.story_timeline.unread_reports().size() == 1, "Просроченное дело должно создавать постоянный отчёт")
	neglected.story_timeline.mark_reports_read()
	_expect(neglected.story_timeline.unread_reports().is_empty(), "Открытый отчёт должен отмечаться прочитанным")

	var border := WorldState.new()
	for step in range(5): border.advance_period()
	_expect(border.calendar.cycle == 6, "Пограничный гонец должен появиться на шестом цикле")
	_expect(border.story_timeline.choose(border, "border_courier", "scouts"), "Должно быть можно отправить дозор")
	border.advance_period()
	border.advance_period()
	_expect(bool(border.facts.get("northern_scouts_returned", false)), "Дозор должен вернуться через два периода")
	_expect("scout_report" in border.story_timeline.available_events(border.calendar.cycle), "Возвращение дозора должно открыть новую военную развилку")
	_expect(border.story_timeline.unread_reports().size() >= 1, "Возвращение дозора должно сопровождаться видимым отчётом")

func _test_campaign_generates_a_stateful_outcome() -> void:
	var state := WorldState.new()
	state.facts["northern_posture"] = "ambush"
	while state.advance_period():
		pass
	_expect(state.calendar.is_demo_complete(), "Кампания должна дойти до эпилога")
	_expect(state.campaign_outcome.generated, "В конце кампании должен формироваться итог")
	_expect(state.campaign_outcome.summary_lines.size() == 4, "Итог должен охватывать страну, семью, границу и распределение власти")
	_expect(state.campaign_outcome.continuation_hook.contains("ловушка"), "Пограничная стратегия должна менять зацепку продолжения")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.campaign_outcome.generated, "Сформированный эпилог должен сохраняться")
	_expect(restored.campaign_outcome.continuation_hook == state.campaign_outcome.continuation_hook, "Вариант продолжения не должен меняться после загрузки")

func _test_council_appointments_affect_government() -> void:
	var state := WorldState.new()
	_expect(state.council.appointments["steward"] == "borin", "Княжество должно начинать с унаследованным управляющим")
	_expect(state.council.appointments["physician"] == "", "Часть должностей должна быть вакантна")
	var fatigue_before := state.ruler_fatigue
	_expect(state.council.appoint(state, "steward", "vesna"), "Совместимого кандидата можно назначить")
	_expect(not state.council.appoint(state, "marshal", "mira"), "Лекаря нельзя назначить воеводой")
	_expect(state.ruler_fatigue == fatigue_before + 2, "Кадровое решение должно расходовать внимание правителя")
	var treasury_before := state.state_treasury
	state.calendar.period = CampaignCalendar.Period.END
	state.advance_period()
	_expect(state.state_treasury == treasury_before + 11, "Состав совета должен менять месячную экономику")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.council.appointments["steward"] == "vesna", "Назначения должны сохраняться")

func _test_council_candidates_have_visible_tradeoffs() -> void:
	for candidate_id: String in CouncilState.CANDIDATES:
		var candidate: Dictionary = CouncilState.CANDIDATES[candidate_id]
		for field in ["temperament", "strength", "risk", "connections"]:
			_expect(not str(candidate.get(field, "")).is_empty(), "У кандидата %s должно быть заполнено поле %s" % [candidate_id, field])

func _test_physician_changes_epidemic_outcome() -> void:
	var prepared := WorldState.new()
	prepared.council.appoint(prepared, "physician", "mira")
	while prepared.calendar.cycle < 10: prepared.advance_period()
	var prepared_before := prepared.public_health
	_expect(prepared.story_timeline.choose(prepared, "fever_outbreak", "clinics"), "При эпидемии можно открыть лечебницы")
	_expect(prepared.public_health == prepared_before + 8, "Опытный лекарь должен повысить эффективность лечебниц")

	var unprepared := WorldState.new()
	while unprepared.calendar.cycle < 10: unprepared.advance_period()
	var unprepared_before := unprepared.public_health
	unprepared.story_timeline.choose(unprepared, "fever_outbreak", "clinics")
	_expect(unprepared.public_health == unprepared_before + 3, "Без главы службы лечебницы должны работать хуже, но не быть бесполезными")
	_expect(prepared.story_timeline.outcome("fever_outbreak") != unprepared.story_timeline.outcome("fever_outbreak"), "Игрок должен увидеть различие в ходе лечения")

func _test_governance_policies_change_monthly_results() -> void:
	var state := WorldState.new()
	var guilds_before := (state.factions["guilds"] as FactionState).disposition
	_expect(state.policies.enact(state, "labor", "extended"), "Рабочий режим должен изменяться указом")
	_expect(not state.policies.enact(state, "labor", "extended"), "Повтор уже действующего указа должен отклоняться")
	_expect((state.factions["guilds"] as FactionState).disposition < guilds_before, "Удлинение труда должно вызывать реакцию цехов")
	state.policies.enact(state, "mobilization", "total")
	var gold_before := state.state_treasury
	var health_before := state.public_health
	var weapons_before := int(state.resources["weapons"])
	state.calendar.period = CampaignCalendar.Period.END
	state.advance_period()
	_expect(state.state_treasury == gold_before + 6, "Трудовая и мобилизационная политика должны менять доход")
	_expect(state.public_health == health_before - 2, "Удлинённый труд должен постепенно снижать здоровье")
	_expect(int(state.resources["weapons"]) == weapons_before + 4, "Всеобщая мобилизация должна ускорять вооружение")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.policies.active["mobilization"] == "total", "Действующие правила должны сохраняться")

func _test_governance_rules_explain_each_choice() -> void:
	for category_id: String in GovernancePolicy.CATEGORIES:
		var category: Dictionary = GovernancePolicy.CATEGORIES[category_id]
		_expect(not str(category.get("sphere", "")).is_empty(), "У правила %s должна быть указана сфера" % category_id)
		_expect(not str(category.get("question", "")).is_empty(), "У правила %s должен быть понятный вопрос" % category_id)
		for option_id: String in category["options"]:
			_expect(not str((category["descriptions"] as Dictionary).get(option_id, "")).is_empty(), "Вариант %s:%s должен иметь объяснение" % [category_id, option_id])

func _test_justice_cases_use_evidence_and_capacity() -> void:
	var state := WorldState.new()
	var guilds_before := (state.factions["guilds"] as FactionState).disposition
	_expect(state.justice.judge(state, "market_thief", "release"), "Суд должен позволять освободить человека при слабых уликах")
	_expect(not state.justice.judge(state, "market_thief", "labor"), "Одно дело нельзя решить дважды")
	_expect((state.factions["guilds"] as FactionState).disposition == guilds_before - 1, "Решение суда должно вызывать объяснимую реакцию")
	state.justice.prisoners = state.justice.prison_capacity
	_expect(not state.justice.judge(state, "river_smuggler", "prison"), "Переполненная тюрьма должна блокировать заключение")
	_expect(state.justice.judge(state, "river_smuggler", "informant"), "При переполнении должен оставаться альтернативный путь")
	_expect(bool(state.facts.get("river_informant", false)), "Вербовка должна создавать разведывательный ресурс")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.justice.informants == ["vardan"], "Осведомители должны сохраняться")

func _test_diplomacy_prices_intelligence_and_pressure() -> void:
	var state := WorldState.new()
	var grain_before := int(state.resources["grain"])
	var price_before := state.diplomacy.pack_price("velgrad", "grain")
	_expect(state.diplomacy.buy_pack(state, "velgrad", "grain"), "С соседом должна заключаться реальная товарная сделка")
	_expect(int(state.resources["grain"]) == grain_before + 10, "Сделка должна доставлять оговорённый товар")
	_expect(state.diplomacy.pack_price("velgrad", "grain") <= price_before, "Успешная торговля не должна ухудшать следующую цену")

	var weak := WorldState.new()
	weak.resources["weapons"] = 0
	weak.public_order = 0
	weak.diplomacy.threaten(weak, "velgrad")
	_expect(weak.diplomacy.last_action("velgrad") == "threat_failed", "Пустая угроза сильному соседу должна проваливаться")

	state.council.appoint(state, "intelligence", "tibor")
	_expect(state.diplomacy.spy(state, "velgrad"), "Глава тайной канцелярии должен открывать разведку")
	_expect(state.diplomacy.spy(state, "velgrad"), "Повторная разведка должна уточнять сведения")
	_expect(state.diplomacy.can_sabotage(state, "velgrad"), "Диверсия должна требовать достаточной разведки")
	_expect(state.diplomacy.sabotage(state, "velgrad"), "Подготовленная диверсия должна выполняться")
	var restored := WorldState.from_data(state.to_data())
	_expect(bool(restored.facts.get("sabotage_velgrad", false)), "Проведённая операция должна сохраняться в мире")

func _test_neighbors_have_distinct_political_interests() -> void:
	var leaders: Dictionary = {}
	for neighbor_id: String in DiplomacyState.NEIGHBORS:
		var neighbor: Dictionary = DiplomacyState.NEIGHBORS[neighbor_id]
		for field in ["leader", "goal", "fear", "character"]:
			_expect(not str(neighbor.get(field, "")).is_empty(), "У соседа %s должно быть заполнено поле %s" % [neighbor_id, field])
		leaders[str(neighbor["leader"])] = true
	_expect(leaders.size() == DiplomacyState.NEIGHBORS.size(), "У соседних государств должны быть разные правители")

func _test_development_projects_use_workers_and_complete() -> void:
	var state := WorldState.new()
	var gold_before := state.state_treasury
	_expect(state.development.start(state, "granary"), "Доступный проект должен начинаться прямо из объекта")
	_expect(state.state_treasury == gold_before - 12, "Строительство должно сразу резервировать утверждённую стоимость")
	_expect(state.development.change_workers("granary", 20), "Свободных работников можно направить на стройку")
	_expect(int(state.development.active_projects["granary"]["workers"]) == 30, "Назначение работников должно быть явным")
	for month in range(3): state.development.advance_month(state)
	_expect(not state.development.active_projects.has("granary"), "Набравший объём работ проект должен завершаться")
	_expect(state.development.levels["granary"] == 2, "Завершение должно повышать реальный уровень объекта")
	_expect(state.story_timeline.unread_reports().size() >= 1, "О завершении должен приходить постоянный отчёт")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.development.levels["granary"] == 2, "Уровни построек должны сохраняться")

	var poor := WorldState.new()
	poor.state_treasury = 0
	var wood_before := int(poor.resources["wood"])
	_expect(not poor.development.start(poor, "school"), "Недоступное строительство должно блокироваться")
	_expect(int(poor.resources["wood"]) == wood_before, "Отклонённый проект не должен частично списывать материалы")

func _test_army_uses_unit_specific_simultaneous_orders() -> void:
	var state := WorldState.new()
	_expect(state.army.begin_border_battle("ambush"), "Пограничное решение должно запускать боевую сцену")
	_expect(state.army.status == ArmyState.BattleStatus.DEPLOYMENT, "Перед боем должна быть отдельная расстановка")
	_expect(state.army.deploy("archers", 1), "Лучников можно растянуть в одну линию")
	_expect(not state.army.deploy("archers", 4), "Глубина строя не должна выходить за сетку расстановки")
	state.army.start_combat()
	_expect(not state.army.issue_order("archers", "advance"), "Лучникам нельзя отдавать пехотную команду")
	_expect(state.army.issue_order("archers", "volley"), "Лучникам доступен прицельный залп")
	_expect(state.army.issue_order("retinue", "shield"), "Дружине доступен щитовой строй")
	_expect(not state.army.ready_to_resolve(), "Ход не должен завершаться, пока конница ждёт приказа")
	_expect(state.army.issue_order("cavalry", "flank"), "Коннице доступен обход фланга")
	var enemy_before := int(state.army.enemy["spears"]["count"]) + int(state.army.enemy["bows"]["count"])
	_expect(state.army.resolve_turn(), "Все приказы должны исполняться одним тактическим ходом")
	var enemy_after := int(state.army.enemy["spears"]["count"]) + int(state.army.enemy["bows"]["count"])
	_expect(enemy_after < enemy_before, "Залп и фланговый удар должны наносить видимые потери")
	_expect(state.army.battle_log.size() == 1, "Ход должен оставлять понятный журнал потерь и приказов")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.army.battle_log.size() == 1, "Состояние незавершённого боя должно сохраняться")
	_expect(restored.army.order_forecast("archers", "suppress").get("target_id") == "bows"
		and int(restored.army.enemy["bows"]["count"]) > 0, "Пока вражеские стрелки держат строй, они остаются целью лучников")
	restored.army.enemy["bows"]["morale"] = 10
	var target: Variant = restored.army.order_forecast("archers", "suppress").get("target_id")
	_expect(target == "spears", "После бегства вражеских стрелков прицел должен перейти на отряд в строю")
	_expect(restored.army.issue_order("archers", "suppress") and restored.army.issue_order("retinue", "shield")
		and restored.army.issue_order("cavalry", "flank") and restored.army.resolve_turn(),
		"Перенос цели не отменяет исполнение одновременных приказов")
	var round_report: Dictionary = restored.army.battle_log.back()
	_expect(round_report["order_targets"].get("archers") == target and round_report["enemy_losses"].get("bows") == 0
		and int(round_report["enemy_losses"].get(target, 0)) > 0, "Подсказка, анимация и журнал должны указывать на отряд, получивший залп")
	var deployed := ArmyState.new()
	deployed.begin_border_battle("ambush")
	deployed.deploy("cavalry", 3)
	_expect(deployed.redeploy("cavalry", 0) and deployed.formation_lane("cavalry") == 0
		and deployed.formation_lane("retinue") == 2, "Клик по занятому флангу меняет два отряда местами")
	var reopened := ArmyState.new()
	reopened.load_data(deployed.to_data())
	_expect(reopened.formation_lane("cavalry") == 0 and reopened.friendly["cavalry"]["depth"] == 3,
		"Сохранение должно хранить позицию и глубину строя отдельно")
	reopened.start_combat()
	_expect(not reopened.redeploy("cavalry", 1) and reopened.order_forecast("cavalry", "flank")["target_id"] == "spears"
		and reopened.order_forecast("retinue", "advance")["target_id"] == "bows",
		"Расстановка меняет прогноз обеих целей и закрывается после начала боя")
	var tactics := ArmyState.new()
	tactics.begin_border_battle("ambush")
	tactics.start_combat()
	tactics.issue_order("archers", "volley")
	_expect(tactics.set_order_target("archers", "bows") and tactics.order_forecast("archers")["target_id"] == "bows",
		"Ручная цель залпа должна изменить прогноз")
	_expect(not tactics.plan_movement("cavalry", Vector2i(1, 0)) and tactics.plan_movement("cavalry", Vector2i(2, 1))
		and tactics.formation_cell("cavalry") == Vector2i(2, 0) and not tactics.resolve_turn(),
		"До завершения хода позиция прежняя, занятая клетка недоступна, остальных ещё ждут")
	var checkpoint := JSON.parse_string(JSON.stringify(tactics.to_data())) as Dictionary
	tactics.load_data(checkpoint)
	_expect(tactics.order_forecast("archers")["target_id"] == "bows" and tactics.order_forecast("cavalry")["cell"] == Vector2i(2, 1),
		"Сохранение должно хранить намеченную цель и клетку до исполнения")
	tactics.issue_order("retinue", "shield")
	_expect(tactics.resolve_turn() and tactics.formation_cell("cavalry") == Vector2i(2, 1),
		"Когда приказы готовы, перемещение и залп выполняются одним ходом")
	var executed: Dictionary = tactics.battle_log.back()
	_expect(executed["order_targets"]["archers"] == "bows" and executed["enemy_losses"]["bows"] > 0
		and executed["enemy_losses"]["spears"] == 0 and executed["movements"]["cavalry"]["to"] == [2, 1],
		"В журнале должны остаться выбранная цель залпа и фактическая новая клетка")
	tactics.load_data(checkpoint)
	_expect(tactics.withdraw_from_battle() and tactics.status == ArmyState.BattleStatus.RETREATED
		and tactics.pending_orders.is_empty() and not tactics.to_data().has("pending_targets")
		and not tactics.to_data().has("pending_movements") and tactics.battle_log.is_empty(),
		"При отводе войска отменяются намеченные цели и перемещения без исполнения хода")

func _test_campaign_guide_tracks_real_actions() -> void:
	var state := WorldState.new()
	_expect(state.guide.completed_count(state) == 0, "Новая кампания должна начинаться с понятных невыполненных целей")
	state.assign_grain_investigation("captain")
	_expect(state.guide.completed_count(state) == 1, "Поручение расследования должно автоматически закрывать соответствующую цель")
	state.council.appoint(state, "physician", "mira")
	_expect(state.guide.completed_count(state) == 2, "Назначение чиновника должно учитываться без отдельной галочки")
	state.guide.intro_seen = true
	state.guide.prologue_seen = true
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.guide.intro_seen, "Просмотр введения должен сохраняться")
	_expect(restored.guide.prologue_seen, "Сцена передачи власти должна показываться только один раз за кампанию")
	_expect(restored.guide.completed_count(restored) == 2, "Цели должны восстанавливаться из реального состояния мира")

func _test_technology_progress_and_practical_bonuses() -> void:
	var state := WorldState.new()
	_expect(state.technology.start(state, "crop_rotation"), "Школа должна начинать выбранное исследование")
	_expect(not state.technology.start(state, "sanitation"), "Нельзя вести два крупных исследования одновременно")
	for month in range(6): state.technology.advance_month(state)
	_expect("crop_rotation" in state.technology.unlocked, "Накопленные знания должны завершать исследование")
	var grain_before := int(state.resources["grain"])
	state.calendar.period = CampaignCalendar.Period.END
	state.advance_period()
	_expect(int(state.resources["grain"]) == grain_before - 2, "Аграрная технология должна уменьшать месячные потери зерна")
	var restored := WorldState.from_data(state.to_data())
	_expect("crop_rotation" in restored.technology.unlocked, "Открытые технологии должны сохраняться")

	var logistics := WorldState.new()
	logistics.technology.unlocked.append("field_logistics")
	logistics.army.begin_border_battle("fortified")
	logistics.army.supplies += logistics.technology.campaign_supply_bonus()
	_expect(logistics.army.supplies == 90, "Походные ведомости должны давать армии дополнительный провиант")

func _test_population_migration_and_rebellion_pressure() -> void:
	var stable := WorldState.new()
	stable.public_health = 80
	stable.public_order = 80
	(stable.factions["rural"] as FactionState).disposition = 20
	var stable_before := stable.population.residents
	stable.population.advance_month(stable)
	_expect(stable.population.residents > stable_before, "Безопасное и здоровое княжество должно привлекать переселенцев")

	var harsh := WorldState.new()
	harsh.public_health = 30
	harsh.public_order = 25
	(harsh.factions["rural"] as FactionState).disposition = -25
	harsh.policies.active["mobilization"] = "total"
	harsh.policies.active["labor"] = "extended"
	var harsh_before := harsh.population.residents
	for month in range(7): harsh.population.advance_month(harsh)
	_expect(harsh.population.residents < harsh_before, "Болезни, мобилизация и тяжёлый труд должны вызывать эмиграцию")
	_expect(harsh.population.rebellion_active, "Длительное высокое давление должно приводить к организованному бунту")
	_expect(harsh.story_timeline.unread_reports().size() >= 1, "Начало бунта должно сопровождаться постоянным отчётом")
	var restored := WorldState.from_data(harsh.to_data())
	_expect(restored.population.rebellion_active, "Состояние бунта должно сохраняться")

func _test_ruler_overwork_causes_temporary_incapacity() -> void:
	var state := WorldState.new()
	state.ruler_fatigue = 95
	state.ruler_health = 35
	state.advance_period()
	_expect(not state.can_govern(), "Переутомлённый князь с низким здоровьем должен временно слечь")
	_expect(state.incapacitated_periods == 2, "Болезнь должна иметь понятный срок восстановления")
	_expect(not state.council.appoint(state, "physician", "mira"), "Во время болезни нельзя лично назначать чиновников")
	_expect(state.story_timeline.unread_reports().size() >= 1, "Болезнь должна сопровождаться постоянным объяснением")
	state.advance_period()
	state.advance_period()
	_expect(state.can_govern(), "После восстановления личное управление должно возвращаться")
	_expect(state.ruler_fatigue < 75, "Вынужденный отдых должен заметно снижать усталость")
	var restored := WorldState.from_data(state.to_data())
	_expect(restored.ruler_health == state.ruler_health, "Здоровье правителя должно сохраняться")

func _test_atomic_autosave_fallback() -> void:
	var state := WorldState.new()
	state.state_treasury = 77
	var auto_path := "user://test_autosave_%d.json" % OS.get_process_id()
	var manual_path := "user://test_absent_manual_%d.json" % OS.get_process_id()
	_expect(CampaignSaveService.save_campaign(state, auto_path) == OK, "Автосохранение должно записываться атомарно")
	var loaded := CampaignSaveService.load_latest(manual_path, auto_path)
	_expect(loaded != null and loaded.state_treasury == 77, "Автосохранение должно полностью восстанавливать состояние")
	state.state_treasury = 85
	_expect(CampaignSaveService.save_campaign(state, auto_path) == OK, "Новый файл должен заменить старое автосохранение")
	var temporary_file := "%s.%d.tmp" % [auto_path, OS.get_process_id()]
	_expect(not FileAccess.file_exists(temporary_file), "После успешной записи не должен оставаться временный файл")
	var temp_as_dir := ProjectSettings.globalize_path(temporary_file)
	_expect(DirAccess.make_dir_absolute(temp_as_dir) == OK, "Тест должен смоделировать занятый временный путь")
	state.state_treasury = 99
	_expect(CampaignSaveService.save_campaign(state, auto_path) != OK, "Запись в занятый временный путь должна вернуть ошибку")
	loaded = CampaignSaveService.load_latest(manual_path, auto_path)
	_expect(loaded != null and loaded.state_treasury == 85, "Неудачная запись должна оставить предыдущее сохранение")
	DirAccess.remove_absolute(temp_as_dir)
	var damaged := FileAccess.open(auto_path, FileAccess.WRITE)
	_expect(damaged != null, "Должна быть доступна имитация повреждения нового файла")
	if damaged != null:
		var malformed := state.to_data()
		malformed["army"]["friendly"] = "incomplete"
		damaged.store_string(JSON.stringify(malformed))
		damaged.close()
		var recovered := CampaignSaveService.get_record(auto_path)
		_expect(recovered["recovered"] and recovered["state"] != null and recovered["state"].state_treasury == 77,
			"Проверка вложенных полей должна открыть целую запасную копию вместо повреждённой записи")
		_expect(CampaignSaveService.save_campaign(state, auto_path) == OK,
			"После восстановления можно снова записать рабочее автосохранение")
		var backup := CampaignSaveService.load_campaign(auto_path + CampaignSaveService.BACKUP_SUFFIX)
		_expect(backup != null and backup.state_treasury == 77,
			"Повреждённый файл не должен заменить исправную запасную копию")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(auto_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(auto_path + CampaignSaveService.BACKUP_SUFFIX))

func _test_latest_save_preserves_the_manual_slot() -> void:
	var manual_path := "user://test_manual_chapter_%d.json" % OS.get_process_id()
	var auto_path := "user://test_auto_chapter_%d.json" % OS.get_process_id()
	var state := WorldState.new()
	state.state_treasury = 77
	_expect(CampaignSaveService.save_campaign(state, manual_path) == OK, "У игрока должна быть отдельная ручная точка возврата")
	OS.delay_msec(2)
	state.advance_period()
	state.state_treasury = 79
	_expect(CampaignSaveService.save_campaign(state, auto_path) == OK, "После хода должно записаться новое автосохранение")
	var manual := CampaignSaveService.load_campaign(manual_path)
	var latest := CampaignSaveService.load_latest(manual_path, auto_path)
	_expect(manual != null and manual.calendar.cycle == 1 and manual.state_treasury == 77,
		"Продолжение с автосохранения не должно скрывать или переписывать ручной слот")
	_expect(CampaignSaveService.latest_save_path(manual_path, auto_path) == auto_path
		and latest != null and latest.calendar.cycle == 2 and latest.state_treasury == 79,
		"Продолжение должно брать свежий период из автосохранения, даже если ручное существует")
	OS.delay_msec(2)
	var earlier_branch := WorldState.new()
	earlier_branch.state_treasury = 92
	_expect(CampaignSaveService.save_campaign(earlier_branch, manual_path) == OK, "Можно вручную записать новую ветку на более раннем ходе")
	latest = CampaignSaveService.load_latest(manual_path, auto_path)
	_expect(CampaignSaveService.latest_save_path(manual_path, auto_path) == manual_path
		and latest != null and latest.calendar.cycle == 1 and latest.state_treasury == 92,
		"Свежесть сейва определяется временем записи: ранний ход может быть новой веткой")
	var legacy := FileAccess.open(auto_path, FileAccess.WRITE)
	_expect(legacy != null, "Должна быть доступна запись старого формата")
	if legacy != null:
		legacy.store_string(JSON.stringify(state.to_data()))
		legacy.close()
	var legacy_copy := CampaignSaveService.load_campaign(auto_path)
	_expect(legacy_copy != null and legacy_copy.state_treasury == 79,
		"Сохранение до добавления времени записи должно загружаться из своего слота")
	var damaged := FileAccess.open(manual_path, FileAccess.WRITE)
	if damaged != null:
		damaged.store_string("incomplete")
		damaged.close()
	_expect(CampaignSaveService.latest_save_path(manual_path, auto_path) == auto_path,
		"Незавершённая запись не должна перекрывать рабочее старое сохранение")
	damaged = FileAccess.open(manual_path, FileAccess.WRITE)
	if damaged != null:
		var damaged_data := earlier_branch.to_data()
		damaged_data["calendar"] = "incomplete"
		damaged_data[CampaignSaveService.SAVE_TIME_KEY] = str(int(Time.get_unix_time_from_system() * 1000000.0))
		damaged.store_string(JSON.stringify(damaged_data))
		damaged.close()
	latest = CampaignSaveService.load_latest(manual_path, auto_path)
	_expect(CampaignSaveService.load_campaign(manual_path) == null
		and CampaignSaveService.latest_save_path(manual_path, auto_path) == auto_path
		and latest != null and latest.state_treasury == 79,
		"Свежий слот с повреждённым календарём не должен перекрывать рабочее старое сохранение")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(manual_path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(auto_path))

func _test_battle_view_builds_animated_formations() -> void:
	var army := ArmyState.new()
	army.begin_border_battle("ambush")
	army.start_combat()
	army.issue_order("retinue", "advance")
	army.issue_order("archers", "volley")
	army.issue_order("cavalry", "flank")
	army.resolve_turn()
	_expect(IllustratedBattleView.FRIENDLY_CELLS.size() == 3, "Боевое поле должно содержать три отдельные наши формации")
	_expect(IllustratedBattleView.ENEMY_CELLS.size() == 3, "Боевое поле должно содержать три отдельные вражеские формации")
	_expect((army.battle_log.back()["orders"] as Dictionary).get("archers") == "volley", "Анимация должна получать фактически выполненный приказ лучников")

func _test_save_round_trip() -> void:
	var state := WorldState.new()
	state.advance_period()
	state.assign_grain_investigation("agent")
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.choose_funding("state")
	state.opening_decision.resolve(state)
	state.story_timeline.choose(state, "granary_roof", "inspect")
	state.spend_state(7, "ремонт ворот")
	var path := "user://test_campaign.json"
	_expect(CampaignSaveService.save_campaign(state, path) == OK, "Тестовое сохранение должно записываться")
	var loaded := CampaignSaveService.load_campaign(path)
	_expect(loaded != null, "Тестовое сохранение должно загружаться")
	if loaded != null:
		_expect(loaded.calendar.cycle == state.calendar.cycle, "Цикл должен сохраняться")
		_expect(loaded.state_treasury == state.state_treasury, "Казна должна сохраняться")
		_expect(loaded.grain_crisis.delegate_id == "agent", "Назначенный расследователь должен сохраняться")
		_expect(loaded.grain_crisis.stage == GrainCrisis.Stage.INVESTIGATING, "Состояние расследования должно сохраняться")
		_expect(loaded.opening_decision.funeral_plan == "modest", "Выбор церемонии должен сохраняться")
		_expect(loaded.opening_decision.grain_response == "partial", "Выбор помощи должен сохраняться")
		_expect((loaded.characters["spouse"] as CharacterState).memories.size() == 1, "Память персонажа должна сохраняться")
		_expect((loaded.factions["rural"] as FactionState).known_reasons.size() == 1, "Причина реакции группы должна сохраняться")
		_expect(loaded.opening_followup.status == OpeningFollowup.Status.AVAILABLE, "Незавершённый личный разговор должен сохраняться")
		_expect(loaded.story_timeline.resolved.has("granary_roof"), "Решённое календарное событие должно сохраняться")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _spring_start_after_march(schedule: String = "carrier_survey", cart: String = "save_medicines") -> WorldState:
	var february_route: String = {
		"city_survey": "public_watch", "upper_landing": "alternate_landing", "carrier_survey": "carrier_bond"
	}[schedule]
	var state := _march_previous_month(february_route)
	state.state_treasury = 20
	state.resources["wood"] = 20
	state.resources["grain"] = 20
	_expect(FEBRUARY.advance(state) and MARCH.begin(state)
		and _spring_complete_week(MARCH, state, cart)
		and _spring_complete_week(MARCH, state, "prepare_watch_store")
		and _spring_complete_week(MARCH, state, "hire_public_ferry")
		and not MARCH.choose(state, MARCH.FINAL_CASE, schedule).is_empty(),
		"Апрельская проверка начинает с действительно подписанного мартовского договора")
	return state

func _test_end_to_end_when_resources_run_out() -> void:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.choose_funding("family")
	_expect(state.opening_decision.resolve(state), "Кампания должна начинаться с обычного первого распоряжения")
	state.opening_followup.choose(state, "promise")
	_expect(int(state.facts.get("debt_to_family", 0)) > 0, "В семейной книге осталась расписка за похороны")
	var evacuated := ""
	while state.advance_period():
		if state.calendar.cycle == state.story_timeline.opening_cycle("family_warning"):
			var branch := WorldState.from_data(state.to_data())
			_expect(branch.story_timeline.choose(branch, "family_warning", "evacuate")
				and state.story_timeline.choose(state, "family_warning", "double_guard"),
				"В первой книге князь может оставить семью в замке под новой охраной или вывезти её")
			evacuated = str(branch.facts.get("family_security", ""))
	state.state_treasury = 0
	state.resources["grain"] = 0
	state.resources["wood"] = 0

	var autumn_steps := 0
	while AUTUMN_COUNCIL.has_pending_business(state) and autumn_steps < 12:
		var resolved := false
		for entry: Dictionary in AUTUMN_COUNCIL.entries(state):
			var choice := _first_available_choice(entry)
			if not choice.is_empty():
				resolved = not AUTUMN_COUNCIL.choose(state, entry["id"], choice).is_empty() or resolved
		if not resolved and not AUTUMN_COUNCIL.advance_week(state):
			break
		autumn_steps += 1
	if AUTUMN_COUNCIL.has_pending_business(state):
		_expect(false, "С пустой казной должно оставаться решение для каждого сентябрьского дела")
		return

	var december_receipt: Dictionary = {}
	var december_accounts: Dictionary = {}
	for chapter: GDScript in [OCTOBER, NOVEMBER, DECEMBER, JANUARY, FEBRUARY, MARCH, APRIL, MAY, JUNE, JULY, AUGUST,
			SEPTEMBER_1249, OCTOBER_1249, NOVEMBER_1249, DECEMBER_1249, JANUARY_1250]:
		if not chapter.begin(state):
			_expect(false, "После сохранения предыдущего месяца должна открываться глава «%s»" % chapter.TITLE)
			return
		for week_number in range(1, 5):
			state.state_treasury = 0
			state.resources["grain"] = 0
			state.resources["wood"] = 0
			state.resources["stone"] = 0
			if chapter == JUNE and week_number == JUNE.FINAL_WEEK:
				_check_june_family_debt_is_payable(state)
			if chapter == DECEMBER_1249 and week_number == DECEMBER_1249.FINAL_WEEK:
				_check_december1249_guest_room(state, evacuated)
			var case_id: String = chapter.current_case_id(state)
			var choice := _first_available_choice(chapter.case_for(state, case_id))
			if chapter == JANUARY_1250:
				choice = ["receive_delegates", "show_limits", "publish_finding", "keep_court_register"][week_number - 1]
				if week_number == JANUARY_1250.FINAL_WEEK:
					_check_january1250_village_choice(state)
			if choice.is_empty() or chapter.choose(state, case_id, choice).is_empty():
				_expect(false, "Глава «%s», неделя %d требует недоступного распоряжения" % [chapter.TITLE, week_number])
				return
			if chapter == DECEMBER_1249 and week_number == DECEMBER_1249.FINAL_WEEK:
				_expect(not JANUARY_1250.can_begin(state), "Подписанное декабрьское решение ждёт закрытия недели перед январём")
			if not chapter.advance(state):
				_expect(false, "Глава «%s», неделя %d не продвинулась после подписи" % [chapter.TITLE, week_number])
				return
			if week_number == 2 and chapter in [OCTOBER, NOVEMBER, DECEMBER, JANUARY]:
				var continued: bool = chapter.extend(state) if chapter in [OCTOBER, NOVEMBER] else chapter.continue_month(state)
				if not continued:
					_expect(false, "Середина главы «%s» должна позволять открыть третью неделю" % chapter.TITLE)
					return
		var closing: String = chapter.closing_scene(state)
		state = _spring_reload(state, "full_campaign_%s" % chapter.FACT)
		if state == null:
			return
		_expect(chapter.is_complete(state) and not closing.is_empty() and chapter.closing_scene(state) == closing,
			"Загрузка сохраняет завершённую главу «%s»" % chapter.TITLE)
		if chapter == DECEMBER_1249:
			december_receipt = state.facts["december1249_year_end"].duplicate(true)
			december_accounts = state.city_economy_report("december1249").duplicate(true)
			_expect(JANUARY_1250.can_begin(state) and state.can_start_long_term_work(),
				"Завершённое декабрьское сохранение открывает финал и оставляет доступ к городским работам")
	_expect(JANUARY.is_complete(state) and DECEMBER_1249.is_complete(state) and JANUARY_1250.is_complete(state)
		and JANUARY_1250.week(state) == JANUARY_1250.FINAL_WEEK and JANUARY_1250.year(state) == 1250
		and not JANUARY_1250.can_advance(state) and not state.city_economy_report("january").is_empty()
		and not state.city_economy_report("january1250").is_empty() and not december_accounts.is_empty()
		and state.facts["december1249_year_end"] == december_receipt
		and state.city_economy_report("december1249") == december_accounts,
		"При пустой казне кампания доходит до окончания января 1250 года, сохранив декабрьские итоги и оба январских расчёта")
	state.state_treasury = 100
	state.resources["wood"] = 100
	state.resources["stone"] = 100
	var finished := state.to_data()
	_expect(not state.can_start_long_term_work() and not state.development.start(state, "school")
		and not state.technology.start(state, "crop_rotation") and state.to_data() == finished,
		"После окончания кампании деньги и материалы нельзя потратить на проекты без следующего хода")

func _check_january1250_village_choice(source: WorldState) -> void:
	const CASE := JANUARY_1250.FINAL_CASE
	var by_court := WorldState.from_data(source.to_data())
	var by_villages := WorldState.from_data(source.to_data())
	var original := source.to_data()
	var options: Dictionary = JANUARY_1250.case_for(by_villages, CASE).get("options", {})
	_expect(not options.has("give_village_copy") and JANUARY_1250.can_visit(by_villages, "castle")
		and not JANUARY_1250.visit(by_villages, "castle").is_empty()
		and JANUARY_1250.visit(by_villages, "castle").is_empty(),
		"Выбор деревенской копии открывает отдельный разговор с Ладой, который можно записать только один раз")
	var village_seal := JANUARY_1250.choose(by_villages, CASE, "give_village_copy")
	var court_seal := JANUARY_1250.choose(by_court, CASE, "keep_court_register")
	if village_seal.is_empty() or court_seal.is_empty():
		_expect(false, "Лада и судьи предлагают разные способы хранить грамоту даже при пустой казне")
		return
	var village_outcome: Dictionary = by_villages.facts.get("january1250_finale", {})
	var court_outcome: Dictionary = by_court.facts.get("january1250_finale", {})
	_expect(village_outcome.get("ending_id") == "give_village_copy"
		and court_outcome.get("ending_id") == "keep_court_register"
		and village_outcome.get("register_custodian") != court_outcome.get("register_custodian")
		and not JANUARY_1250.is_complete(by_villages) and not JANUARY_1250.is_complete(by_court),
		"Выбор меняет хранителя грамоты. Финальная дата ждёт закрытия недели")
	by_villages = _spring_reload(by_villages, "january1250_last_seal_signed")
	if by_villages == null:
		return
	var signed := by_villages.to_data()
	_expect(JANUARY_1250.choose(by_villages, CASE, "keep_court_register").is_empty()
		and by_villages.to_data() == signed and JANUARY_1250.advance(by_villages) and JANUARY_1250.advance(by_court)
		and not JANUARY_1250.advance(by_villages)
		and JANUARY_1250.closing_scene(by_villages) != JANUARY_1250.closing_scene(by_court)
		and source.to_data() == original,
		"После загрузки поставленную печать нельзя заменить или зачесть снова. Разные хранители меняют концовку")

func _check_june_family_debt_is_payable(source: WorldState) -> void:
	var state := WorldState.from_data(source.to_data())
	var debt := int(state.facts.get("debt_to_family", 0))
	var family := state.family_treasury
	var no_funds := state.to_data()
	_expect(debt > 0 and JUNE.choose(state, JUNE.FINAL_CASE, "repay_family_receipt").is_empty()
		and state.to_data() == no_funds, "Семейную расписку нельзя погасить с пустой казной")
	state.state_treasury = debt
	_expect(not JUNE.choose(state, JUNE.FINAL_CASE, "repay_family_receipt").is_empty()
		and state.state_treasury == 0 and state.family_treasury == family + debt
		and int(state.facts.get(JUNE_SETTLEMENT.FACT, {}).get("family_repaid", 0)) == debt,
		"Июньская сверка позволяет вернуть семье ровно тот заём, который был взят на похороны")
	var obligations := CHAPTER_OBLIGATIONS.entries(state).filter(func(entry: Dictionary) -> bool:
		return entry.get("title") == "Семейная расписка")
	_expect(obligations.is_empty() and state.facts.get("family_debt_status") == "repaid",
		"После возврата денег семейная расписка уходит из открытых дел")

func _test_city_work_resumes_on_actual_story_months() -> void:
	var state := WorldState.new()
	state.opening_decision.choose_funeral("modest")
	state.opening_decision.choose_grain("partial")
	state.opening_decision.resolve(state)
	while state.advance_period():
		pass
	_expect(not AUTUMN_COUNCIL.choose(state, "court", "copy_shift_orders").is_empty(),
		"Строительство и исследование продолжаются после реальных летних решений")
	if not state.development.start(state, "school") or not state.development.change_workers("school", 25) \
			or not state.technology.start(state, "crop_rotation") or not OCTOBER.begin(state):
		_expect(false, "Перед открытием октября должны быть доступны стройка, рабочие и исследование")
		return
	var september := state.city_work_report("september").duplicate()
	var september_research := state.technology.progress
	_expect(september.size() == 2 and int(state.development.active_projects["school"]["progress"]) == 35
		and september_research == state.technology.monthly_output(state) and not OCTOBER.begin(state),
		"Переход из сентября один раз учитывает рабочих и продвижение исследования")
	state.incapacitated_periods = 2
	state.ruler_fatigue = 95
	state.ruler_health = 35
	_play_october_first_half(state, "double_sign")
	state = _spring_reload(state, "october_work_midpoint")
	if state == null:
		return
	_expect(state.can_govern() and state.ruler_health > 35 and state.ruler_fatigue < 95,
		"Две обычные сюжетные недели дают больному князю восстановиться и вернуться к личным решениям")
	_expect(state.city_work_report("september") == september and state.city_work_report("october").is_empty()
		and state.city_economy_report("september").is_empty() and state.city_economy_report("october").is_empty()
		and int(state.development.active_projects["school"]["progress"]) == 35 and state.technology.progress == september_research,
		"Середина октября и загрузка сохраняют прежний прогресс, до конца месяца нового начисления нет")
	if not OCTOBER.extend(state) or not _spring_complete_week(OCTOBER, state, "rotation") \
			or not _spring_complete_week(OCTOBER, state, "guard_reserve"):
		_expect(false, "Ежемесячный отчёт должен появляться после обычных решений третьей и четвёртой недель")
		return
	var october := state.city_work_report("october").duplicate()
	var economy := state.city_economy_report("october").duplicate(true)
	var october_research := state.technology.progress
	_expect(october.size() == 2 and not state.development.active_projects.has("school")
		and int(state.development.levels["school"]) == 1 and october_research > september_research,
		"Полное завершение октября заканчивает школу и продвигает исследование")
	_expect(not economy.is_empty() and int(economy["gold_after"]) == state.state_treasury
		and int(economy["grain_after"]) == int(state.resources["grain"])
		and not economy["gold_sources"].is_empty() and not economy["grain_sources"].is_empty(),
		"Октябрьский расчёт показывает фактические месячные изменения казны и зерна с их источниками")
	state = _spring_reload(state, "october_work_finished")
	if state == null:
		return
	_expect(not OCTOBER.advance(state) and state.city_work_report("october") == october
		and state.city_economy_report("october") == economy and state.state_treasury == int(economy["gold_after"])
		and state.development.completed_history.size() == 1 and state.technology.progress == october_research,
		"Загрузка конца октября не тратит второй месяц на ту же стройку и исследование")

func _first_available_choice(entry: Dictionary) -> String:
	for choice: String in entry.get("options", {}):
		if entry["options"][choice].get("enabled", true):
			return choice
	return ""

func _spring_complete_week(chapter: GDScript, state: WorldState, choice_id: String) -> bool:
	var case_id: String = chapter.current_case_id(state)
	return not chapter.choose(state, case_id, choice_id).is_empty() and chapter.advance(state)

func _spring_reload(state: WorldState, checkpoint: String) -> WorldState:
	var path := "user://test_spring_%s_%d.json" % [checkpoint, OS.get_process_id()]
	_expect(CampaignSaveService.save_campaign(state, path) == OK, "Весеннее решение записывается в обычный слот")
	var restored := CampaignSaveService.load_campaign(path)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_expect(restored != null, "Весенний слот открывается после сохранения")
	return restored

func _spring_archive(state: WorldState, include_april: bool = false) -> String:
	var historical := {}
	for key: String in state.facts:
		if key != "city_economy_reports" and not key.begins_with("may_") and (include_april or not key.begins_with("april_")):
			historical[key] = state.facts[key]
	var account_history: Dictionary = state.facts.get("city_economy_reports", {}).duplicate(true)
	account_history.erase("may")
	if not include_april:
		account_history.erase("april")
	if not account_history.is_empty():
		historical["city_economy_reports"] = account_history
	return JSON.stringify(JSON.parse_string(JSON.stringify(historical)))

func _test_april_starts_only_after_march_ending() -> void:
	var state := _spring_start_after_march()
	var before := state.to_data()
	_expect(not APRIL.can_begin(state) and not APRIL.begin(state) and not APRIL.advance(state)
		and APRIL.entries(state).is_empty() and not MAY.can_begin(state) and state.to_data() == before,
		"Подписанный весенний договор не перескакивает через мартовский финал")
	_expect(MARCH.advance(state) and MARCH.is_complete(state), "Март заканчивается обычным переходом")
	var archive := _spring_archive(state)
	var ending := MARCH.closing_scene(state)
	state = _spring_reload(state, "march_ending")
	if state == null:
		return
	_expect(APRIL.can_begin(state) and APRIL.begin(state) and APRIL.week(state) == 1
		and APRIL.year(state) == 1249 and APRIL.date_caption(state) == "1-я неделя апреля"
		and APRIL.current_case_id(state) == APRIL.FIRST_CASE and APRIL.entries(state).size() == 1
		and MARCH.closing_scene(state) == ending and _spring_archive(state) == archive,
		"Апрель открывается из мартовского сохранения и оставляет старые решения на их датах")
	var opened := state.to_data()
	_expect(not APRIL.begin(state) and not APRIL.advance(state) and APRIL.case_for(state, APRIL.SECOND_CASE).is_empty()
		and APRIL.choose(state, APRIL.SECOND_CASE, "keep_april_ferry").is_empty()
		and not MAY.begin(state) and state.to_data() == opened, "Переходы и чужие решения недоступны раньше времени")

func _test_april_freight_reports_deliveries_only_after_the_week() -> void:
	for route: Array in [["city_survey", "save_seed", 2], ["upper_landing", "save_households", 1],
		["carrier_survey", "save_medicines", 1]]:
		var source := _spring_start_after_march(route[0], route[1])
		_expect(MARCH.advance(source) and APRIL.begin(source), "Апрельская перевозка начинается после мартовского итога")
		var archive := _spring_archive(source)
		for order: Array in [["hire_seed_boat", 2, 0, 3, 0], ["repair_field_tools", 0, 2, 1, 3],
			["split_seed_stock", 0, 0, route[2], 0]]:
			var state := WorldState.from_data(source.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			state.state_treasury = maxi(0, gold - 1)
			state.resources["wood"] = maxi(0, wood - 1)
			if gold > 0 or wood > 0:
				var short := state.to_data()
				_expect(APRIL.choose(state, APRIL.FIRST_CASE, order[0]).is_empty() and state.to_data() == short,
					"Нехватка объявленных средств не создаёт апрельскую поставку")
			state.state_treasury = gold
			state.resources["wood"] = wood
			_expect(not APRIL.choose(state, APRIL.FIRST_CASE, order[0]).is_empty() and APRIL.can_advance(state)
				and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and APRIL.arrival(state).is_empty() and _dossier_entry(state, "april_freight_receipt").is_empty()
				and not state.facts[APRIL_FREIGHT.FACT].get("finished", true),
				"Подписанная перевозка списывает объявленную цену, фактическое донесение приходит в конце недели")
			if route[0] == "city_survey" and order[0] == "split_seed_stock":
				state = _spring_reload(state, "signed_april_freight")
				if state == null:
					continue
				_expect(APRIL.can_advance(state) and APRIL.arrival(state).is_empty(), "Подписанная подвозка переживает загрузку до исполнения")
			_expect(APRIL.advance(state) and APRIL.week(state) == 2 and APRIL.current_case_id(state) == APRIL.SECOND_CASE,
				"Фактическая поставка открывает второе апрельское дело")
			var receipt: Dictionary = state.facts.get(APRIL_FREIGHT.FACT, {})
			_expect(receipt.get("finished", false) and int(receipt.get("seed_groups_supplied", -1)) == int(order[3])
				and int(receipt.get("seed_groups_total", -1)) == 3 and int(receipt.get("tool_groups_served", -1)) == int(order[4])
				and receipt.get("first_wednesday_held", false) and receipt.get("severin_first_freight") == (route[0] == "carrier_survey")
				and receipt.get("upper_landing_used") == (route[0] == "upper_landing")
				and receipt.get("freight_prepaid", false) and not APRIL.arrival(state).is_empty()
				and _dossier_entry(state, "april_freight_receipt").get("text") == APRIL.arrival(state)
				and _spring_archive(state) == archive,
				"Донесение подтверждает реальное исполнение мартовского договора и число получателей")
			var after := state.to_data()
			APRIL_FREIGHT.finish(state)
			_expect(APRIL.choose(state, APRIL.FIRST_CASE, order[0]).is_empty() and not APRIL.advance(state) and state.to_data() == after,
				"Апрельская перевозка и её последствия применяются один раз")

func _spring_april_at_survey(schedule: String, freight: String = "split_seed_stock") -> WorldState:
	var state := _spring_start_after_march(schedule)
	_expect(MARCH.advance(state) and APRIL.begin(state) and _spring_complete_week(APRIL, state, freight),
		"Апрельский обмер предъявляют после фактического подтверждения первой недели")
	return state

func _test_april_survey_uses_the_march_contract() -> void:
	for schedule: String in ["city_survey", "upper_landing", "carrier_survey"]:
		var source := _spring_april_at_survey(schedule)
		var archive := _spring_archive(source)
		var options: Dictionary = APRIL.case_for(source, APRIL.SECOND_CASE).get("options", {})
		_expect(options.has("publish_estimate") == (schedule != "upper_landing")
			and options.has("fund_independent_estimate") == (schedule != "city_survey")
			and options.has("keep_april_ferry") and options.has("mark_high_bank"),
			"Готовую смету можно опубликовать только после действительного мартовского заказа")
		for order: Array in [["publish_estimate", 0, 0], ["keep_april_ferry", 0, 0],
			["mark_high_bank", 0, 1], ["fund_independent_estimate", 2, 0]]:
			if not options.has(order[0]):
				continue
			var state := WorldState.from_data(source.to_data())
			var gold := int(order[1])
			var wood := int(order[2])
			state.state_treasury = maxi(0, gold - 1)
			state.resources["wood"] = maxi(0, wood - 1)
			if gold > 0 or wood > 0:
				var short := state.to_data()
				_expect(APRIL.choose(state, APRIL.SECOND_CASE, order[0]).is_empty() and state.to_data() == short,
					"Непосильный обмер или разметка не меняет документы")
			state.state_treasury = gold
			state.resources["wood"] = wood
			var outcome := APRIL.choose(state, APRIL.SECOND_CASE, order[0])
			var survey: Dictionary = state.facts.get(APRIL_SURVEY.FACT, {})
			_expect(not outcome.is_empty() and state.state_treasury == 0 and int(state.resources["wood"]) == 0
				and survey.get("survey_available") == (schedule != "upper_landing" or order[0] == "fund_independent_estimate")
				and survey.get("public_estimate") == (order[0] in ["publish_estimate", "fund_independent_estimate"])
				and survey.get("bank_marked") == (order[0] == "mark_high_bank") and survey.get("ferry_term_completed", false)
				and int(survey.get("priority_crossings_completed", -1)) == (2 if schedule == "carrier_survey" else 0)
				and not _dossier_entry(state, APRIL_SURVEY.FACT).is_empty() and _spring_archive(state) == archive,
				"Обмер, публикация и временный паром дают разные результаты без переписывания мартовского договора")

func _test_april_homes_and_sowing_are_separate_and_keep_prior_records() -> void:
	var source := _spring_april_at_survey("city_survey", "repair_field_tools")
	_expect(_spring_complete_week(APRIL, source, "publish_estimate"), "Апрель устанавливает порядок следующего дела")
	var old_housing := _spring_archive(source)
	var old_freight := JSON.stringify(source.facts[APRIL_FREIGHT.FACT])
	for home: Array in [["hire_house_carpenter", 3, 0, 2, "", ""], ["lend_repair_timber", 0, 2, 1, "first_may_week", ""],
		["take_workshop_room", 0, 0, 1, "end_may", "municipal_shed"]]:
		var state := WorldState.from_data(source.to_data())
		state.state_treasury = int(home[1])
		state.resources["wood"] = int(home[2])
		_expect(_spring_complete_week(APRIL, state, home[0]) and state.state_treasury == 0 and int(state.resources["wood"]) == 0
			and APRIL.current_case_id(state) == APRIL.FINAL_CASE, "После осмотра двух домов игра переходит к севу")
		var housing: Dictionary = state.facts.get(APRIL_HOMES.FACT, {})
		_expect(int(housing.get("houses_inspected", -1)) == 2 and int(housing.get("households_returned", -1)) == int(home[3])
			and int(housing.get("households_housed", -1)) == 2 and int(housing.get("repair_pending", -1)) == 2 - int(home[3])
			and housing.get("temporary_until") == home[4] and housing.get("lodging_concession") == home[5]
			and _spring_archive(state) == old_housing and not _dossier_entry(state, APRIL_HOMES.FACT).is_empty(),
			"Подтверждённое возвращение домой, временное жильё и старые записи остаются раздельными")
		for sowing: Array in [["hire_shared_teams", 3, 0, 2, 3, 2], ["lend_sowing_seed", 0, 2, 3, 3, 3],
			["alternate_teams", 0, 0, 2, 2, 2]]:
			var branch := WorldState.from_data(state.to_data())
			branch.state_treasury = int(sowing[1])
			branch.resources["grain"] = int(sowing[2])
			_expect(not APRIL.choose(branch, APRIL.FINAL_CASE, sowing[0]).is_empty()
				and branch.state_treasury == 0 and int(branch.resources["grain"]) == 0
				and APRIL.closing_scene(branch).is_empty() and not MAY.can_begin(branch),
				"План сева не выдаёт себя за окончание апреля или фактический посев")
			var pact: Dictionary = branch.facts.get(APRIL_SOWING.FACT, {})
			_expect(int(pact.get("seed_groups", -1)) == int(sowing[3]) and int(pact.get("teams_assigned", -1)) == int(sowing[4])
				and int(pact.get("groups_ready", -1)) == int(sowing[5]) and int(pact.get("groups_waiting", -1)) == 3 - int(sowing[5])
				and pact.get("public_register", false) and pact.get("work_through") == "first_may_week"
				and not branch.facts.has(MAY_FIELDS.FACT) and JSON.stringify(branch.facts[APRIL_FREIGHT.FACT]) == old_freight
				and JSON.stringify(branch.facts[APRIL_HOMES.FACT]) == JSON.stringify(housing),
				"Апрельский план учитывает доставленные инструменты, семена и реальную очередь упряжек")
			_expect(APRIL.advance(branch) and APRIL.is_complete(branch) and not APRIL.closing_scene(branch).is_empty()
				and MAY.can_begin(branch), "Май ждёт отдельного апрельского финала")

func _spring_start_after_april(freight: String, pact: String, housing: String = "take_workshop_room") -> WorldState:
	var state := _spring_april_at_survey("carrier_survey", freight)
	_expect(_spring_complete_week(APRIL, state, "keep_april_ferry")
		and _spring_complete_week(APRIL, state, housing)
		and _spring_complete_week(APRIL, state, pact) and MAY.begin(state),
		"Май начинается после подтверждённого плана сева и апрельского итога")
	return state

func _test_may_sowing_waits_for_a_completed_april_and_real_work() -> void:
	for route: Array in [["repair_field_tools", "hire_shared_teams", 2, 1, "take_workshop_room"],
		["repair_field_tools", "lend_sowing_seed", 3, 0, "lend_repair_timber"],
		["hire_seed_boat", "alternate_teams", 2, 0, "take_workshop_room"]]:
		var source := _spring_start_after_april(route[0], route[1], route[4])
		var archive := _spring_archive(source, true)
		var ready := int(route[2])
		var loan := int(route[3])
		var repair_followup: bool = route[4] == "lend_repair_timber"
		var terms: Dictionary = MAY.case_for(source, MAY.FIRST_CASE).get("options", {})
		_expect(MAY.week(source) == 1 and MAY.year(source) == 1249 and MAY.date_caption(source) == "1-я неделя мая"
			and not MAY.begin(source) and not MAY.can_visit_market(source)
			and terms.has("lend_reserve_seed") == (loan > 0),
			"Семенной заём доступен лишь готовым упряжкам, у которых пока нет семян")
		for order: Array in [["hire_seed_teams", 3, 0, mini(3, ready + 1)], ["lend_reserve_seed", 0, loan, ready + loan],
			["sow_ready_fields", 0, 0, ready]]:
			if not terms.has(order[0]):
				continue
			var state := WorldState.from_data(source.to_data())
			var gold := int(order[1])
			var grain := int(order[2])
			state.state_treasury = maxi(0, gold - 1)
			state.resources["grain"] = maxi(0, grain - 1)
			if gold > 0 or grain > 0:
				var short := state.to_data()
				_expect(MAY.choose(state, MAY.FIRST_CASE, order[0]).is_empty() and state.to_data() == short,
					"Нехватка средств не начинает сев и не выдаёт семена")
			state.state_treasury = gold
			state.resources["grain"] = grain
			_expect(not MAY.choose(state, MAY.FIRST_CASE, order[0]).is_empty()
				and state.state_treasury == 0 and int(state.resources["grain"]) == 0 and MAY.arrival(state).is_empty()
				and not state.facts[MAY_FIELDS.FACT].get("finished", true)
				and not state.facts[MAY_FIELDS.FACT].get("river_house_rechecked", false)
				and _dossier_entry(state, "may_fields_receipt").is_empty(), "Список работ до конца недели не считается подтверждением сева")
			if order[0] == "lend_reserve_seed":
				state = _spring_reload(state, "signed_may_work")
				if state == null:
					continue
				_expect(MAY.can_advance(state) and MAY.arrival(state).is_empty(), "Автосохранение восстанавливает поручение до фактического сева")
			_expect(MAY.advance(state) and MAY.week(state) == 2 and MAY.current_case_id(state) == MAY.SECOND_CASE,
				"После фактического сева приходит дело о межевой полосе")
			var fields: Dictionary = state.facts.get(MAY_FIELDS.FACT, {})
			var loan_groups := int(order[2])
			_expect(fields.get("finished", false) and int(fields.get("fields_sown", -1)) == int(order[3])
				and int(fields.get("april_groups_ready", -1)) == ready and int(fields.get("loan_groups", -1)) == loan_groups
				and fields.get("loan_due") == ("autumn_measure" if loan_groups > 0 else "")
				and fields.get("river_house_rechecked") == repair_followup
				and int(fields.get("river_households_returned", -1)) == (2 if repair_followup else 0)
				and not MAY.arrival(state).is_empty() and _dossier_entry(state, "may_fields_receipt").get("text") == MAY.arrival(state)
				and _spring_archive(state, true) == archive,
				"В книге появляются фактический посев и только реально выданные в долг семена")
			var after := state.to_data()
			MAY_FIELDS.finish(state)
			_expect(MAY.choose(state, MAY.FIRST_CASE, order[0]).is_empty() and not MAY.advance(state) and state.to_data() == after,
				"Подтверждённый сев и семенной заём не применяются повторно")

func _spring_may_at_boundary() -> WorldState:
	var state := _spring_start_after_april("split_seed_stock", "alternate_teams")
	_expect(_spring_complete_week(MAY, state, "sow_ready_fields"), "Сведения о межевой полосе появляются после подтверждённого сева")
	return state

func _test_may_boundary_visit_unlocks_an_agreement_without_inventing_title() -> void:
	var source := _spring_may_at_boundary()
	var options: Dictionary = MAY.case_for(source, MAY.SECOND_CASE).get("options", {})
	_expect(not options.has("witness_line_agreement") and MAY.can_visit_market(source)
		and _dossier_entry(source, "may_miron_note").is_empty(), "До разговора на рынке нет записи Мирона и отдельного соглашения")
	var detained := WorldState.from_data(source.to_data())
	var authority: Dictionary = detained.facts.get("court_authority", {})
	authority["miron"] = {"status": "detained"}
	detained.facts["court_authority"] = authority
	_expect(not MAY.can_visit_market(detained) and MAY.visit_market(detained).is_empty(), "Отсутствующего Мирона принять невозможно")
	var note := MAY.visit_market(source)
	_expect(not note.is_empty() and MAY.miron_note(source) == note and not MAY.can_visit_market(source)
		and MAY.visit_market(source).is_empty() and _dossier_entry(source, "may_miron_note").get("text") == note,
		"Рыночный разговор появляется в досье после действительной встречи, один раз")
	source = _spring_reload(source, "miron_seen")
	if source == null:
		return
	_expect(MAY.miron_note(source) == note and MAY.case_for(source, MAY.SECOND_CASE).get("options", {}).has("witness_line_agreement"),
		"Запись Мирона и открытое соглашение переживают загрузку")
	var before := _spring_archive(source, true)
	for order: Array in [["survey_borders", 2, 0, 2, true, "", false],
		["loan_common_strip", 0, 1, 2, false, "second_june_week", false],
		["restore_old_line", 0, 0, 1, false, "second_june_week", false],
		["witness_line_agreement", 0, 0, 2, false, "second_june_week", true]]:
		var state := WorldState.from_data(source.to_data())
		state.state_treasury = int(order[1])
		state.resources["grain"] = int(order[2])
		_expect(_spring_complete_week(MAY, state, order[0]) and MAY.week(state) == 3
			and state.state_treasury == 0 and int(state.resources["grain"]) == 0 and not MAY.can_visit_market(state),
			"Договор и фактический обмер получают свой результат и закрывают встречу")
		var rights: Dictionary = state.facts.get(MAY_RIGHTS.FACT, {})
		_expect(rights.get("rule") == order[0] and int(rights.get("families_settled", -1)) == int(order[3])
			and rights.get("boundary_confirmed") == order[4] and rights.get("temporary_until") == order[5]
			and rights.get("lease_payment_due") == order[6] and rights.get("miron_reviewed", false)
			and not _dossier_entry(state, MAY_RIGHTS.FACT).is_empty() and _spring_archive(state, true) == before,
			"Временный доступ и подтверждённая межа остаются разными, запись об оплате появляется только по выбранному договору")

func _test_may_work_and_settlement_preserve_the_spring_record() -> void:
	var source := _spring_may_at_boundary()
	var archive := _spring_archive(source, true)
	var open_housing := CHAPTER_OBLIGATIONS.entries(source).filter(
		func(entry: Dictionary) -> bool: return entry.get("title") == "Второй дом на Речной улице")
	_expect(open_housing.size() == 1 and str(open_housing[0]["text"]).contains("до конца мая"),
		"Пока май продолжается, временная комната остаётся у семьи до конца месяца")
	for land_option: String in ["restore_old_line", "witness_line_agreement"]:
		var land_state := WorldState.from_data(source.to_data())
		if land_option == "witness_line_agreement":
			_expect(not MAY.visit_market(land_state).is_empty(), "Зачёт работы доступен после услышанного предложения Мирона")
		_expect(_spring_complete_week(MAY, land_state, land_option), "Общие работы опираются на решение по меже")
		for work: Array in [["hire_ditch_crew", 3, 2, 0], ["estate_team", 0, 2, 1], ["village_ditch_rota", 0, 1, 0]]:
			var state := WorldState.from_data(land_state.to_data())
			state.state_treasury = int(work[1])
			_expect(_spring_complete_week(MAY, state, work[0]) and state.state_treasury == 0 and MAY.week(state) == 4,
				"Майские работы дают результат и переход к последнему договору")
			var common: Dictionary = state.facts.get(MAY_WORK.FACT, {})
			_expect(int(common.get("segments_cleared", -1)) == int(work[2]) and int(common.get("segments_total", -1)) == 2
				and int(common.get("estate_credit_days", -1)) == int(work[3]) and not _dossier_entry(state, MAY_WORK.FACT).is_empty(),
				"Объём работ и обещанная июньская смена различаются по решению")
			var options: Dictionary = MAY.case_for(state, MAY.FINAL_CASE).get("options", {})
			_expect(options.has("lease_work_credit") == (land_option == "witness_line_agreement"),
				"Июньский зачёт возможен только при действительном зерновом обязательстве")
			for order: Array in [["public_upkeep", 2, "city"], ["common_rota", 0, "village_rota"], ["lease_work_credit", 0, "lease_credit"]]:
				if not options.has(order[0]):
					continue
				var branch := WorldState.from_data(state.to_data())
				branch.state_treasury = int(order[1])
				_expect(not MAY.choose(branch, MAY.FINAL_CASE, order[0]).is_empty() and branch.state_treasury == 0
					and MAY.closing_scene(branch).is_empty() and MAY.advance(branch) and MAY.is_complete(branch),
					"Итог мая появляется только после подписания и завершения недели")
				var settlement: Dictionary = branch.facts.get(MAY_SETTLEMENT.FACT, {})
				_expect(settlement.get("maintenance") == order[2] and settlement.get("through") == "second_june_week"
					and settlement.get("path_open", false) and int(settlement.get("segments_remaining", -1)) == 2 - int(work[2])
					and int(settlement.get("estate_credit_days", -1)) == int(work[3])
					and settlement.get("lease_credit_recorded") == (order[0] == "lease_work_credit")
					and _spring_archive(branch, true) == archive and not _dossier_entry(branch, MAY_SETTLEMENT.FACT).is_empty(),
					"Новый договор сохраняет расчистку, ещё не выполненные работы, расходы и реальные сроки")
				var ending := MAY.closing_scene(branch)
				if work[0] == "village_ditch_rota" and order[0] == "lease_work_credit":
					branch = _spring_reload(branch, "may_ending")
					if branch == null:
						continue
				var obligations := CHAPTER_OBLIGATIONS.entries(branch)
				var expired_housing := obligations.filter(
					func(entry: Dictionary) -> bool: return entry.get("title") == "Второй дом на Речной улице")
				_expect(expired_housing.size() == 1 and str(expired_housing[0]["text"]).contains("закончились")
					and str(expired_housing[0]["text"]).contains("Новый ночлег семье не подтвердили"),
					"После окончания мая в обязательствах виден истёкший срок, пока у семьи нет нового адреса")
				if land_option == "restore_old_line":
					var land_review := obligations.filter(func(entry: Dictionary) -> bool:
						return entry.get("title") in ["Граница пашни", "Временное пользование полосой"])
					_expect(land_review.size() == 1 and land_review[0]["title"] == "Граница пашни"
						and str(land_review[0]["text"]).contains("вторую неделю июня")
						and _dossier_entry(branch, MAY_RIGHTS.FACT).get("status") == "Разбор назначили на вторую неделю июня",
						"Одно июньское разбирательство должно быть одним обязательством с тем же сроком в досье")
				var after := branch.to_data()
				_expect(not ending.is_empty() and MAY.closing_scene(branch) == ending and MAY.week(branch) == MAY.FINAL_WEEK
					and MAY.entries(branch).size() == 4 and not MAY.begin(branch) and not MAY.advance(branch)
					and MAY.choose(branch, MAY.FINAL_CASE, order[0]).is_empty() and branch.to_data() == after,
					"Итоги мая и принятые условия сохраняются, распоряжения не применяются повторно")

func _june_may_signed(land_order: String, housing_order: String = "take_workshop_room") -> WorldState:
	var state := _spring_start_after_april("split_seed_stock", "alternate_teams", housing_order)
	_expect(_spring_complete_week(MAY, state, "sow_ready_fields"), "Сев должен быть подтверждён перед июньскими делами")
	if land_order == "witness_line_agreement":
		_expect(not MAY.visit_market(state).is_empty(), "На майском рынке семьи дают согласие на уговор")
	var road_order := "lease_work_credit" if land_order == "witness_line_agreement" else "common_rota"
	_expect(_spring_complete_week(MAY, state, land_order)
		and _spring_complete_week(MAY, state, "village_ditch_rota")
		and not MAY.choose(state, MAY.FINAL_CASE, road_order).is_empty(),
		"Июньская проверка продолжает подписанные майские правила о меже и дороге")
	return state

func _test_june_upgrades_a_completed_may_save() -> void:
	var state := _june_may_signed("restore_old_line")
	var before := state.to_data()
	_expect(not JUNE.can_begin(state) and not JUNE.begin(state) and not JUNE.advance(state)
		and not JUNE.can_visit(state, "embassy") and JUNE.entries(state).is_empty() and state.to_data() == before,
		"Июнь открывается только после завершения мая, одной подписи под последним договором недостаточно")
	_expect(MAY.advance(state) and MAY.is_complete(state), "Май завершается обычным переходом перед обновлением версии")
	state.facts.erase("city_economy_reports")
	state = _spring_reload(state, "june_legacy_may")
	if state == null:
		return
	var may_ending := MAY.closing_scene(state)
	var may_book: Dictionary = state.facts.get(MAY.FACT, {}).duplicate(true)
	var gold := state.state_treasury
	var grain := int(state.resources["grain"])
	_expect(JUNE.can_begin(state) and JUNE.begin(state) and JUNE.week(state) == 1 and JUNE.year(state) == 1249
		and JUNE.date_caption(state) == "1-я неделя июня" and JUNE.current_case_id(state) == JUNE.FIRST_CASE
		and JUNE.entries(state).size() == 1 and not JUNE.begin(state) and not JUNE.advance(state)
		and JUNE.case_for(state, JUNE.SECOND_CASE).is_empty() and state.can_start_long_term_work(),
		"Старое майское сохранение открывает июнь с первой недели, сохраняя возможность начинать работы")
	_expect(state.state_treasury == gold and int(state.resources["grain"]) == grain
		and state.facts.get(MAY.FACT, {}) == may_book and MAY.closing_scene(state) == may_ending
		and state.city_economy_report("may").is_empty() and state.city_economy_report("june").is_empty(),
		"Обновление не пересчитывает майские деньги, решения или прошлые итоги")

func _test_june_crossing_visits_and_delivery_survive_reload() -> void:
	var state := _june_may_signed("restore_old_line")
	_expect(MAY.advance(state) and JUNE.begin(state), "Майский дорожный договор запускает июньский объезд")
	state.state_treasury = 0
	var declined := state.to_data()
	_expect(JUNE.case_for(state, JUNE.FIRST_CASE).get("options", {}).has("upper_road_detour")
		and not JUNE.case_for(state, JUNE.FIRST_CASE).get("options", {}).has("clear_stone_outlet")
		and JUNE.choose(state, JUNE.FIRST_CASE, "hire_road_crew").is_empty()
		and JUNE.visit(state, "market").is_empty() and state.to_data() == declined,
		"Дорогой найм и чужая локация не создают запись и не открывают найденный у дороги вариант")
	var detour := WorldState.from_data(state.to_data())
	_expect(_spring_complete_week(JUNE, detour, "upper_road_detour"), "В объезд можно отправить груз без денег и визита")
	var detour_result: Dictionary = detour.facts.get(JUNE_CROSSING.FACT, {})
	var note := JUNE.visit(state, "embassy")
	_expect(not note.is_empty() and not JUNE.can_visit(state, "embassy")
		and JUNE.visit(state, "embassy").is_empty()
		and JUNE.case_for(state, JUNE.FIRST_CASE).get("options", {}).has("clear_stone_outlet"),
		"Осмотр на карте один раз открывает бесплатную расчистку каменного стока")
	_expect(not JUNE.choose(state, JUNE.FIRST_CASE, "clear_stone_outlet").is_empty()
		and not state.facts.get(JUNE_CROSSING.FACT, {}).get("finished", true)
		and JUNE.arrival(state).is_empty() and _dossier_entry(state, "june_crossing_register").is_empty(),
		"Подписанный наряд ещё не считается исполненным и не появляется вместо донесения")
	state = _spring_reload(state, "june_crossing_signed")
	if state == null:
		return
	_expect(JUNE.advance(state) and JUNE.week(state) == 2, "Подписанный до загрузки наряд выполняется при завершении недели")
	var crossing: Dictionary = state.facts.get(JUNE_CROSSING.FACT, {})
	_expect(crossing.get("finished", false) and crossing.get("passable", false)
		and int(crossing.get("freight_delivered", 0)) > int(detour_result.get("freight_delivered", 3))
		and not detour_result.get("passable", true) and not JUNE.arrival(state).is_empty()
		and not _dossier_entry(state, "june_crossing_register").is_empty() and state.state_treasury == 0,
		"Расчистка и объезд оставляют разные дороги и груз, даже при пустой казне")
	var finished := state.to_data()
	JUNE_CROSSING.finish(state)
	_expect(not JUNE.advance(state) and JUNE.choose(state, JUNE.FIRST_CASE, "clear_stone_outlet").is_empty()
		and state.to_data() == finished, "Донесение и выгрузка не повторяются после следующей недели")

func _test_june_boundary_holds_prior_agreements() -> void:
	for route: Array in [["restore_old_line", "record_witnessed_line"], ["witness_line_agreement", "record_witnessed_line"],
		["loan_common_strip", "record_witnessed_line"], ["survey_borders", "record_access_path"]]:
		var state := _june_may_signed(route[0])
		var may_rights: Dictionary = state.facts.get(MAY_RIGHTS.FACT, {}).duplicate(true)
		_expect(MAY.advance(state) and JUNE.begin(state) and _spring_complete_week(JUNE, state, "upper_road_detour"),
			"Разбор межи следует за майским распоряжением и первой июньской неделей")
		var options: Dictionary = JUNE.case_for(state, JUNE.SECOND_CASE).get("options", {})
		_expect(JUNE.can_visit(state, "market") and not options.has(route[1])
			and options.has("measure_boundary") == (route[0] != "survey_borders"),
			"Проведённая в мае межа не отправляется на платный повторный обмер")
		state.state_treasury = 0
		var declined := state.to_data()
		_expect(JUNE.choose(state, JUNE.SECOND_CASE, "measure_boundary").is_empty() and state.to_data() == declined,
			"Разбор не берёт деньги, которых у казны нет")
		_expect(not JUNE.visit(state, "market").is_empty() and _spring_complete_week(JUNE, state, route[1]),
			"Согласие, услышанное на рынке, позволяет закрыть июньскую встречу без платы")
		var boundary: Dictionary = state.facts.get(JUNE_BOUNDARY.FACT, {})
		var unresolved := CHAPTER_OBLIGATIONS.entries(state).filter(func(entry: Dictionary) -> bool:
			return entry.get("title") in ["Граница пашни", "Временное пользование полосой"])
		_expect(boundary.get("settled", false) and int(boundary.get("families_settled", 0)) == 2
			and (route[0] != "survey_borders" or boundary.get("boundary_confirmed", false))
			and state.facts.get(MAY_RIGHTS.FACT, {}) == may_rights and state.state_treasury == 0 and unresolved.is_empty(),
			"Завершённый разбор снимает один открытый срок и сохраняет старое майское распоряжение")

func _test_june_housing_and_finale_follow_actual_state() -> void:
	var endings: Array[String] = []
	for route: Array in [["take_workshop_room", "hall_until_harvest", 1, "close_open_account"],
		["take_workshop_room", "use_salvaged_beams", 2, "publish_reconciled_ledger"],
		["hire_house_carpenter", "divide_shed_storage", 2, "publish_reconciled_ledger"]]:
		var state := _june_may_signed("restore_old_line", route[0])
		_expect(MAY.advance(state) and JUNE.begin(state) and _spring_complete_week(JUNE, state, "upper_road_detour")
			and _spring_complete_week(JUNE, state, "agree_crop_rights"),
			"Срок старой комнаты проверяется после короткого прохождения первых двух недель")
		state.state_treasury = 0
		state.resources["grain"] = 0
		var attempt := state.to_data()
		_expect(JUNE.choose(state, JUNE.THIRD_CASE, "pay_river_carpenter").is_empty() and state.to_data() == attempt,
			"Для ремонта выбранный расход нужен только в ветке найма")
		if route[1] != "hall_until_harvest":
			_expect(not JUNE.case_for(state, JUNE.THIRD_CASE).get("options", {}).has(route[1])
				and not JUNE.visit(state, "granary").is_empty(),
				"Вариант с осмотром сарая появляется после посещения и зависит от состояния дома")
		_expect(_spring_complete_week(JUNE, state, route[1]), "Третья неделя заканчивается бесплатным решением про дом или склад")
		var housing: Dictionary = state.facts.get(JUNE_HOUSING.FACT, {})
		_expect(int(housing.get("returned", 0)) == route[2] and int(housing.get("housed", 0)) == 2
			and int(housing.get("repair_pending", -1)) == 2 - int(route[2]),
			"Сухой ночлег сам по себе не считается возвращением в отремонтированный дом")
		var before := state.to_data()
		if route[1] == "use_salvaged_beams":
			var surplus := WorldState.from_data(before)
			surplus.resources["grain"] = 2
			_expect(not JUNE.choose(surplus, JUNE.FINAL_CASE, "deliver_grain_balance").is_empty()
				and int(surplus.resources["grain"]) == 0
				and int(surplus.facts.get(JUNE_SETTLEMENT.FACT, {}).get("grain_delivered", 0)) == 2,
				"Июньская выдача из общего запаса записывает ровно две меры нового зерна")
		_expect(JUNE.choose(state, JUNE.FINAL_CASE, "deliver_grain_balance").is_empty()
			and state.to_data() == before and not JUNE.choose(state, JUNE.FINAL_CASE, route[3]).is_empty()
			and JUNE.closing_scene(state).is_empty() and JUNE.advance(state),
			"Семейный финал появляется после подписи и завершения недели; без зерна можно подвести честный итог")
		var finale: Dictionary = state.facts.get(JUNE_SETTLEMENT.FACT, {})
		var ending := JUNE.closing_scene(state)
		var accounts := state.city_economy_report("june").duplicate(true)
		_expect(not ending.is_empty() and finale.get("choice") == route[3] and int(finale.get("grain_delivered", -1)) == 0
			and not accounts.is_empty() and int(accounts["gold_before"]) == 0 and state.can_start_long_term_work(),
			"Июньский городской расчёт выполняется только при закрытии, а в княжестве ещё можно начинать работы")
		endings.append(ending)
		state = _spring_reload(state, "june_finale_%s" % route[1])
		if state == null:
			continue
		var saved := state.to_data()
		state.finish_story_month("june")
		_expect(JUNE.is_complete(state) and JUNE.entries(state).size() == 4 and not JUNE.can_visit(state, "granary")
			and not JUNE.advance(state) and JUNE.closing_scene(state) == ending
			and state.city_economy_report("june") == accounts and state.to_data() == saved,
			"Итоги июня и месячный расчёт переживают загрузку и не повторяют выдачу")
	_expect(endings.size() == 3 and endings[0] != endings[1],
		"Решения о ночлеге и открытии книги ведут к различимым финальным сценам")

func _summer_june_signed() -> WorldState:
	var state := _june_may_signed("restore_old_line")
	if not MAY.advance(state) or not JUNE.begin(state) or JUNE.visit(state, "embassy").is_empty() \
			or not _spring_complete_week(JUNE, state, "clear_stone_outlet") \
			or not _spring_complete_week(JUNE, state, "agree_crop_rights") \
			or not _spring_complete_week(JUNE, state, "hall_until_harvest") \
			or JUNE.choose(state, JUNE.FINAL_CASE, "close_open_account").is_empty():
		_expect(false, "Летней главе предшествуют завершённые дела мая и подписанные дела июня")
		return null
	return state

func _test_july_opens_after_june_and_routes_cargo_after_the_turn() -> void:
	var state := _summer_june_signed()
	if state == null:
		return
	var pending := state.to_data()
	_expect(not JULY.can_begin(state) and not JULY.begin(state) and not JULY.advance(state)
		and not AUGUST.can_begin(state) and state.to_data() == pending,
		"Подписанный июньский итог ещё не открывает июль и август")
	_expect(JUNE.advance(state), "Переход после июньского решения завершает первую книгу")
	state = _spring_reload(state, "july_from_june")
	if state == null:
		return
	state.state_treasury = 0
	var june_book: Dictionary = state.facts[JUNE.FACT].duplicate(true)
	var june_ledger := state.city_economy_report("june").duplicate(true)
	_expect(JULY.can_begin(state) and JULY.begin(state) and JULY.date_caption(state) == "1-я неделя июля"
		and JULY.year(state) == 1249 and state.can_start_long_term_work()
		and state.facts[JUNE.FACT] == june_book and state.city_economy_report("june") == june_ledger,
		"Прямое продолжение из июньского слота хранит первую книгу и её расчёт")
	var unvisited := state.to_data()
	_expect(JULY.visit(state, "temple").is_empty()
		and JULY.choose(state, JULY.FIRST_CASE, "charter_extra_boat").is_empty()
		and JULY.choose(state, JULY.FIRST_CASE, "split_consignment").is_empty() and state.to_data() == unvisited,
		"Казна без денег и пропущенная встреча не позволяют нанять лодку или разделить груз по непроверенным накладным")
	_expect(JULY.can_visit(state, "granary") and not JULY.visit(state, "granary").is_empty(),
		"Посещение амбаров с Мартой открывает отдельный маршрут для уже привезённой муки")
	var inspected := state.to_data()
	_expect(not JULY.can_visit(state, "granary") and JULY.visit(state, "granary").is_empty()
		and state.to_data() == inspected and not JULY.choose(state, JULY.FIRST_CASE, "split_consignment").is_empty()
		and not state.facts.get(JULY_TRIAL.FACT, {}).get("finished", true) and JULY.arrival(state).is_empty(),
		"Осмотр и подпись записываются один раз, груз отмечается прибывшим после завершения недели")
	state = _spring_reload(state, "july_split_departure")
	if state == null:
		return
	_expect(JULY.advance(state) and JULY.week(state) == 2, "Переход довозит подписанный обоз после загрузки")
	var trial: Dictionary = state.facts.get(JULY_TRIAL.FACT, {})
	var completed := state.to_data()
	JULY_TRIAL.finish(state)
	_expect(trial.get("finished", false) and trial.get("route") == "split" and int(trial.get("delivered", 0)) == 3
		and not JULY.arrival(state).is_empty() and not JULY.advance(state) and state.state_treasury == 0
		and state.to_data() == completed,
		"Три партии по проверенному маршруту учитываются один раз, отдельный рейс без платы")

func _test_july_contract_preserves_verified_quota_and_diplomacy() -> void:
	var state := _summer_june_signed()
	if state == null:
		return
	state.diplomacy.relations["north_march"] = -11
	if not JUNE.advance(state) or not JULY.begin(state) or not _spring_complete_week(JULY, state, "road_convoy") \
			or JULY.visit(state, "barracks").is_empty() or not _spring_complete_week(JULY, state, "take_attested_copy"):
		_expect(false, "Три первых июльских дела доводят проверенное требование до переговоров с писцами")
		return
	state.state_treasury = 0
	var paid := WorldState.from_data(state.to_data())
	_expect(_spring_complete_week(JULY, paid, "ask_fixed_fee"), "Запросить цену пропусков можно без денег")
	var unpaid := paid.to_data()
	_expect(JULY.choose(paid, JULY.FINAL_CASE, "pay_for_transit").is_empty() and paid.to_data() == unpaid,
		"Предложение писца само по себе не забирает из казны пошлину")
	paid.state_treasury = 5
	_expect(not JULY.choose(paid, JULY.FINAL_CASE, "pay_for_transit").is_empty() and paid.state_treasury == 2
		and paid.facts.get(JULY_COMPACT.FACT, {}).get("mode") == "paid"
		and int(paid.facts.get(JULY_COMPACT.FACT, {}).get("quota", 0)) == 3,
		"Одна выплата в три монеты оплачивает три пропуска, не половину старого сбора и не повторную плату")
	if JULY.visit(state, "embassy").is_empty() or not _spring_complete_week(JULY, state, "propose_clerk_exchange"):
		_expect(false, "Сверка с Илвой подтверждает готовность писцов проверять первый воз")
		return
	var domestic := WorldState.from_data(state.to_data())
	var standing := int(state.diplomacy.relations["north_march"])
	var merchandise_quote := state.diplomacy.pack_price("north_march", "wood")
	var history_size := state.diplomacy.action_history.size()
	_expect(not AUGUST.can_begin(state) and not JULY.choose(state, JULY.FINAL_CASE, "seal_reciprocal_register").is_empty()
		and not AUGUST.can_begin(state), "После подписи ещё нужно закрыть июль, прежде чем начинать пробный августовский рейс")
	state = _spring_reload(state, "july_signed_compact")
	if state == null:
		return
	var signed := state.to_data()
	var contract: Dictionary = state.facts.get(JULY_COMPACT.FACT, {})
	_expect(contract.get("signed", false) and contract.get("mode") == "reciprocal" and int(contract.get("quota", 0)) == 3
		and contract.get("review_first_load", false) and int(contract.get("legacy_toll_due", 0)) > 0
		and int(state.diplomacy.relations["north_march"]) > standing
		and state.diplomacy.action_history.size() == history_size + 1 and state.diplomacy.pack_price("north_march", "wood") < merchandise_quote
		and JULY.choose(state, JULY.FINAL_CASE, "seal_reciprocal_register").is_empty() and state.to_data() == signed,
		"Обмен пропусками меняет цену, не оплачивает старую задержку и не повторяет дипломатическое событие после загрузки")
	_expect(_spring_complete_week(JULY, domestic, "publish_domestic_schedule")
		and domestic.facts.get(JULY_COMPACT.FACT, {}).get("mode") == "domestic"
		and not domestic.facts.get(JULY_COMPACT.FACT, {}).get("signed", true)
		and domestic.diplomacy.action_history.size() == history_size
		and JULY.advance(state) and AUGUST.begin(state) and AUGUST.begin(domestic),
		"Илва может готовить проезд, но князь сохраняет право отказаться и открыть август без соглашения")
	var open_foreign: Dictionary = AUGUST.case_for(state, AUGUST.FIRST_CASE)
	var open_local: Dictionary = AUGUST.case_for(domestic, AUGUST.FIRST_CASE)
	_expect(AUGUST.date_caption(state) == "1-я неделя августа" and AUGUST.year(state) == 1249
		and not open_foreign.is_empty() and not open_local.is_empty() and open_foreign.get("context") != open_local.get("context")
		and state.city_economy_report("july").size() > 0 and state.city_economy_report("august").is_empty(),
		"Состоявшийся и отвергнутый договор начинают реальные разные августовские подвозы")

func _test_august_local_and_northern_convoys_have_distinct_finances() -> void:
	var state := _summer_june_signed()
	if state == null:
		return
	state.diplomacy.relations["north_march"] = -24
	if not JUNE.advance(state) or not JULY.begin(state) or not _spring_complete_week(JULY, state, "river_carriers") \
			or not _spring_complete_week(JULY, state, "ask_warrant") or JULY.visit(state, "embassy").is_empty() \
			or not _spring_complete_week(JULY, state, "propose_clerk_exchange"):
		_expect(false, "Речная поставка и встреча с Илвой открывают обе летние торговые линии")
		return
	var local := WorldState.from_data(state.to_data())
	if not _spring_complete_week(JULY, state, "seal_reciprocal_register") or not AUGUST.begin(state) \
			or not _spring_complete_week(JULY, local, "publish_domestic_schedule") or not AUGUST.begin(local):
		_expect(false, "Июльское соглашение и самостоятельный график завершают первую часть торга")
		return
	state.state_treasury = 0
	local.state_treasury = 0
	var witnessed := WorldState.from_data(state.to_data())
	witnessed.diplomacy.relations["north_march"] = -10
	_expect(_spring_complete_week(AUGUST, witnessed, "honor_compact")
		and int(witnessed.facts.get(AUGUST_CONVOY.FACT, {}).get("delivered", 0)) == 3 and witnessed.state_treasury == 3,
		"Совместная сверка писцов помогает всем трём возам пройти заставу даже при прохладных отношениях")
	_expect(not AUGUST.case_for(local, AUGUST.FIRST_CASE).get("options", {}).has("honor_compact")
		and AUGUST.visit(local, "granary") != "" and _spring_complete_week(AUGUST, local, "split_local_transfers"),
		"Без пропусков нельзя ехать по договору, а сверка у Марты открывает разделённый местный подвоз")
	_expect(not AUGUST.choose(state, AUGUST.FIRST_CASE, "honor_compact").is_empty()
		and state.state_treasury == 0 and AUGUST.arrival(state).is_empty(),
		"Подписанный августовский рейс ещё не начисляет деньги за места на торгу")
	state = _spring_reload(state, "august_signed_departure")
	if state == null:
		return
	_expect(AUGUST.advance(state), "Пропуска и отправленный рейс сохраняются до первого торга")
	var foreign_trip: Dictionary = state.facts.get(AUGUST_CONVOY.FACT, {})
	var local_trip: Dictionary = local.facts.get(AUGUST_CONVOY.FACT, {})
	var completed := state.to_data()
	AUGUST_CONVOY.finish(state)
	_expect(int(foreign_trip.get("ordered", 0)) == 3 and int(foreign_trip.get("delivered", 0)) == 2
		and foreign_trip.get("compact_delay", false) and state.state_treasury == 2
		and int(local_trip.get("delivered", 0)) == 3 and local.state_treasury == 0
		and not AUGUST.arrival(state).is_empty() and state.to_data() == completed,
		"При настороженной заставе одна партия задерживается, а местный смешанный рейс довозит весь груз ценой утренних сборов")

func _test_exports_restore_monthly_receipts_and_refuse_hostile_buyers() -> void:
	var state := _summer_june_signed()
	if state == null:
		return
	var buyer := "north_march"
	state.state_treasury = 0
	state.resources["tools"] = 15
	state.diplomacy.relations[buyer] = -12
	var june_offer := state.diplomacy.export_offer(state, buyer)
	var june_price := int(june_offer.get("gold", 0))
	_expect(june_offer.get("good_id") == "tools" and int(june_offer.get("quantity", 0)) == 5
		and state.diplomacy.sell_pack(state, buyer) == june_offer and state.state_treasury == june_price
		and int(state.resources["tools"]) == 10,
		"Продажа одной июньской партии даёт казне ровно указанную цену за пять инструментов")
	state = _spring_reload(state, "june_export")
	if state == null:
		return
	var june_entry: Dictionary = state.diplomacy.action_history.back() if not state.diplomacy.action_history.is_empty() else {}
	var before := state.to_data()
	_expect(june_entry.get("kind") == "export" and june_entry.get("neighbor") == buyer and june_entry.get("trade_month") == "1249-06"
		and int(june_entry.get("gold", 0)) == june_price and state.diplomacy.sell_pack(state, buyer).is_empty()
		and state.to_data() == before,
		"Загрузка сохраняет июньский расчёт и месячный предел покупателя")
	state.resources["grain"] = 5
	_expect(str(state.diplomacy.export_offer(state, "sarna").get("reason", "нет предложения")).is_empty(),
		"Июньская поставка Марке не занимает отдельный заказ Сарны")
	if not JUNE.advance(state) or not JULY.begin(state):
		_expect(false, "Летняя торговая проверка открывает июль обычным переходом")
		return
	state.diplomacy.relations[buyer] = -40
	var hostile := state.to_data()
	_expect(not str(state.diplomacy.export_offer(state, buyer).get("reason", "")).is_empty()
		and state.diplomacy.sell_pack(state, buyer).is_empty() and state.to_data() == hostile,
		"В новом месяце враждебная Марка отказывается покупать, сохраняя товар в Ардене")
	state.diplomacy.relations[buyer] = 20
	var july_offer := state.diplomacy.export_offer(state, buyer)
	var july_price := int(july_offer.get("gold", 0))
	var gold_before := state.state_treasury
	var tools_before := int(state.resources["tools"])
	_expect(july_price > june_price and state.diplomacy.sell_pack(state, buyer) == july_offer
		and state.state_treasury == gold_before + july_price and int(state.resources["tools"]) == tools_before - 5
		and state.diplomacy.action_history.back().get("trade_month") == "1249-07",
		"Улучшенные отношения повышают июльскую цену, а новая покупка получает отдельную расписку")

func _test_autumn1249_transitions_keep_the_two_years_separate() -> void:
	var state := _summer_june_signed()
	if state == null:
		return
	if not JUNE.advance(state):
		_expect(false, "Семейное дело должно завершить июнь перед осенней проверкой")
		return
	for chapter: GDScript in [JULY, AUGUST]:
		if not chapter.begin(state):
			_expect(false, "К осени ведут обычные решения июля и августа")
			return
		for week_number in range(1, 5):
			var case_id: String = chapter.current_case_id(state)
			var choice := _first_available_choice(chapter.case_for(state, case_id))
			if choice.is_empty() or chapter.choose(state, case_id, choice).is_empty():
				_expect(false, "Летние решения подписываются перед переходом к осени")
				return
			if chapter == AUGUST and week_number == AUGUST.FINAL_WEEK:
				break
			if not chapter.advance(state):
				_expect(false, "Подписанное летнее дело переводит игру к следующей неделе")
				return
	state = _spring_reload(state, "august_signed_autumn1249")
	if state == null:
		return
	var waiting := state.to_data()
	_expect(not SEPTEMBER_1249.can_begin(state) and not SEPTEMBER_1249.begin(state)
		and not OCTOBER_1249.begin(state) and state.to_data() == waiting,
		"До завершения последней недели августа осеннее событие не открывается и ничего не списывает")
	if not AUGUST.advance(state):
		_expect(false, "Подписанный август предыдущей версии можно завершить после загрузки")
		return
	var old_october := state.city_economy_report("october").duplicate(true)
	var old_august: Dictionary = state.facts[AUGUST.FACT].duplicate(true)
	var buyer := "sarna"
	state.resources["grain"] = 20
	_expect(not state.diplomacy.sell_pack(state, buyer).is_empty()
		and state.diplomacy.action_history.back().get("trade_month") == "1249-08",
		"Последняя продажа перед началом осени записывается за август")
	if not SEPTEMBER_1249.begin(state):
		_expect(false, "Завершённый август теперь открывает сентябрь 1249 года")
		return
	_expect(SEPTEMBER_1249.year(state) == 1249 and SEPTEMBER_1249.date_caption(state) == "1-я неделя сентября"
		and state.can_start_long_term_work() and state.city_economy_report("september1249").is_empty()
		and not state.diplomacy.sell_pack(state, buyer).is_empty()
		and state.diplomacy.action_history.back().get("trade_month") == "1249-09",
		"Сентябрь 1249 года обновляет покупателя, но открытие главы ещё не проводит месячный расчёт")
	for week_number in range(1, 5):
		var case_id: String = SEPTEMBER_1249.current_case_id(state)
		var choice := _first_available_choice(SEPTEMBER_1249.case_for(state, case_id))
		if choice.is_empty() or not _spring_complete_week(SEPTEMBER_1249, state, choice):
			_expect(false, "Сентябрьское дело %d открывает следующий этап осени" % week_number)
			return
	state = _spring_reload(state, "september1249_complete")
	if state == null:
		return
	_expect(state.city_economy_report("october") == old_october
		and state.facts[AUGUST.FACT] == old_august and not state.city_economy_report("september1249").is_empty(),
		"Сентябрьский расчёт 1249 года не заменяет старый октябрьский расчёт и сохраняет августовские решения")
	if not OCTOBER_1249.begin(state):
		_expect(false, "Октябрь 1249 года начинается после закрытия сентябрьских дел")
		return
	_expect(OCTOBER_1249.year(state) == 1249 and OCTOBER_1249.date_caption(state) == "1-я неделя октября"
		and state.city_economy_report("october1249").is_empty(),
		"Новый октябрь открывается отдельной датой без преждевременного месячного расчёта")
	_check_october1249_custom_reserve(state, buyer)

func _check_october1249_custom_reserve(state: WorldState, buyer: String) -> void:
	state.resources["grain"] = 8
	var fresh := state.to_data()
	var plan := {"winter": 4, "villages": 1, "bakers": 1}
	_expect(OCTOBER_1249_RESERVE.capacity(state) == 6
		and not OCTOBER_1249_RESERVE.set_plan(state, {"winter": 3, "villages": 3, "bakers": 1})
		and not OCTOBER_1249_RESERVE.set_plan(state, {"winter": -1, "villages": 2, "bakers": 1})
		and not OCTOBER_1249_RESERVE.set_plan(state, {"winter": 1.5, "villages": 0, "bakers": 0})
		and state.to_data() == fresh,
		"План не принимает лишнее зерно, отрицательные и дробные меры")
	_expect(OCTOBER_1249_RESERVE.set_plan(state, plan) and OCTOBER_1249_RESERVE.plan(state) == plan
		and int(state.resources["grain"]) == 8,
		"Раскладка реальных мер сохраняется черновиком и не тратит зерно без подписи")
	var ring_fenced := WorldState.from_data(state.to_data())
	_expect(not OCTOBER_1249.choose(ring_fenced, OCTOBER_1249.FIRST_CASE, "custom_plan").is_empty()
		and int(ring_fenced.resources["grain"]) == 2 and ring_fenced.diplomacy.sell_pack(ring_fenced, buyer).is_empty(),
		"Опечатанные меры сразу уходят из свободного запаса и не продаются как доступное зерно")
	var sold := state.diplomacy.sell_pack(state, buyer)
	if sold.is_empty() or int(state.resources["grain"]) != 3:
		_expect(false, "Октябрь 1249 года разрешает новую продажу пяти мер из общего запаса")
		return
	_expect(state.diplomacy.action_history.back().get("trade_month") == "1249-10",
		"Новая продажа получает октябрьскую дату 1249 года в журнале")
	var stale := state.to_data()
	var options: Dictionary = OCTOBER_1249.case_for(state, OCTOBER_1249.FIRST_CASE).get("options", {})
	_expect(not options.get("custom_plan", {}).get("enabled", false)
		and OCTOBER_1249.choose(state, OCTOBER_1249.FIRST_CASE, "custom_plan").is_empty() and state.to_data() == stale,
		"Часть зерна продана. Устаревший черновик нельзя подписать или молча заменить нулевым")
	plan = {"winter": 1, "villages": 1, "bakers": 1}
	_expect(OCTOBER_1249_RESERVE.set_plan(state, plan), "В новом черновике можно распределить три оставшиеся меры")
	state = _spring_reload(state, "october1249_draft")
	if state == null:
		return
	_expect(OCTOBER_1249_RESERVE.plan(state) == plan and int(state.resources["grain"]) == 3,
		"Черновик переживает обычную загрузку без списания запасов")
	if OCTOBER_1249.choose(state, OCTOBER_1249.FIRST_CASE, "custom_plan").is_empty():
		_expect(false, "Подпись подтверждает точную исправленную раскладку")
		return
	var signed: Dictionary = state.facts.get(OCTOBER_1249_RESERVE.FACT, {})
	_expect(int(state.resources["grain"]) == 0 and not signed.get("finished", true)
		and OCTOBER_1249.arrival(state).is_empty() and not OCTOBER_1249_RESERVE.set_plan(state, plan),
		"Подписанный приказ немедленно забирает зерно и запрещает правки, доставку подтвердят позже")
	state = _spring_reload(state, "october1249_reserved_stock")
	if state == null:
		return
	_expect(OCTOBER_1249.choose(state, OCTOBER_1249.FIRST_CASE, "custom_plan").is_empty() and OCTOBER_1249.advance(state),
		"Загрузка подписанного приказа позволяет прочесть результат без повторного списания")
	var arrival: Dictionary = state.facts.get(OCTOBER_1249_RESERVE.FACT, {})
	var delivered := state.to_data()
	OCTOBER_1249_RESERVE.finish(state)
	_expect(arrival.get("finished", false) and int(arrival.get("winter_reserved", -1)) == 1
		and int(arrival.get("villages_delivered", -1)) == 1 and int(arrival.get("bakers_delivered", -1)) == 1
		and not OCTOBER_1249.arrival(state).is_empty() and not OCTOBER_1249.advance(state) and state.to_data() == delivered,
		"Опечатанный запас, сельская помощь и выдача пекарям учитываются по одному разу, в разных строках")
	_check_winter1249_from_october(ring_fenced, buyer)

func _check_winter1249_from_october(state: WorldState, buyer: String) -> void:
	if not OCTOBER_1249.advance(state) or not _spring_complete_week(OCTOBER_1249, state, "open_parish_hall") \
			or not _spring_complete_week(OCTOBER_1249, state, "send_to_arbiters") \
			or OCTOBER_1249.choose(state, OCTOBER_1249.FINAL_CASE, "keep_reserve_under_seal").is_empty():
		_expect(false, "С ноября можно продолжить октябрьское дело, когда ночлег временный, жалоба открыта и зимние мешки опечатаны")
		return
	state = _spring_reload(state, "october1249_signed_winter")
	if state == null:
		return
	var waiting := state.to_data()
	_expect(not NOVEMBER_1249.can_begin(state) and not NOVEMBER_1249.begin(state)
		and not DECEMBER_1249.begin(state) and state.to_data() == waiting,
		"Подписанный октябрьский приказ не открывает ноябрь, пока игрок не завершил последнюю неделю")
	if not OCTOBER_1249.advance(state) or not NOVEMBER_1249.begin(state):
		_expect(false, "После завершения той же записи открывается ноябрь 1249 года")
		return
	var october: Dictionary = state.facts[OCTOBER_1249.FACT].duplicate(true)
	var october_reserve: Dictionary = state.facts[OCTOBER_1249_RESERVE.FACT].duplicate(true)
	var previous_economy: Dictionary = state.facts["city_economy_reports"].duplicate(true)
	var old_november: Dictionary = state.facts[NOVEMBER.FACT].duplicate(true)
	var old_december: Dictionary = state.facts[DECEMBER.FACT].duplicate(true)
	_expect(NOVEMBER_1249.year(state) == 1249 and NOVEMBER_1249.date_caption(state) == "1-я неделя ноября"
		and state.winter_grain_remaining() == 4 and state.can_start_long_term_work()
		and state.city_economy_report("november1249").is_empty(),
		"Ноябрь наследует четыре запечатанные меры, но ещё не проводит месячный расчёт")
	state.resources["grain"] = 0
	var no_trade := state.to_data()
	_expect(state.diplomacy.sell_pack(state, buyer).is_empty() and state.to_data() == no_trade,
		"Запечатанные октябрьские меры нельзя продать как свободное зерно в ноябре")
	state.resources["grain"] = 20
	_expect(not state.diplomacy.sell_pack(state, buyer).is_empty()
		and state.diplomacy.action_history.back().get("trade_month") == "1249-11",
		"Ноябрьская продажа получает новую запись за 1249 год")
	state.resources["grain"] = 0
	var diverted := WorldState.from_data(state.to_data())
	diverted.facts[JUNE_CROSSING.FACT]["passable"] = false
	diverted.technology.unlocked.erase("field_logistics")
	_expect(_spring_complete_week(NOVEMBER_1249, diverted, "open_winter_seal"), "Ноябрьский подвоз возможен и по узкому объезду")
	var near_bank: Dictionary = diverted.facts.get(NOVEMBER_1249_SUPPLY.FACT, {})
	_expect(int(near_bank.get("winter_returned", -1)) == 1 and int(near_bank.get("winter_drawn", -1)) == 1
		and diverted.winter_grain_remaining() == 3 and int(diverted.resources["grain"]) == 0,
		"По узкой дороге дошла одна мера, вторая вернулась под печать и не пополнила свободный запас")
	state = _check_november1249_sealed_delivery(state)
	if state == null:
		return

	if not _spring_complete_week(NOVEMBER_1249, state, "keep_watch_room_temporary") \
			or not _spring_complete_week(NOVEMBER_1249, state, "defer_for_witness") \
			or NOVEMBER_1249.choose(state, NOVEMBER_1249.FINAL_CASE, "share_hearths").is_empty():
		_expect(false, "Временный ночлег, перенос слушания и общие печи остаются доступными без новых покупок")
		return
	var hearing: Dictionary = state.facts.get("november1249_hearing", {})
	var flue: Dictionary = state.facts.get("november1249_smoke", {})
	_expect(hearing.get("hearing_open", false) and hearing.get("hearing_due") == "first_december_week"
		and flue.get("repair_pending", false) and not DECEMBER_1249.begin(state)
		and state.city_economy_report("november1249").is_empty(),
		"Подпись ноября оставляет заявленные долги и не проводит декабрьский расчёт до конца недели")
	if not NOVEMBER_1249.advance(state) or not DECEMBER_1249.begin(state):
		_expect(false, "Декабрь 1249 года открывается после ноябрьского отчёта")
		return
	_check_december1249_reserve(state, buyer)
	for month: String in previous_economy:
		_expect(state.city_economy_report(month) == previous_economy[month],
			"Новые месяцы сохраняют прежнюю ведомость: %s" % month)
	_expect(state.facts[NOVEMBER.FACT] == old_november and state.facts[DECEMBER.FACT] == old_december
		and state.facts[OCTOBER_1249.FACT] == october and state.facts[OCTOBER_1249_RESERVE.FACT] == october_reserve,
		"Зимние выдачи меняют текущий остаток, сохраняя исходные осенние решения и главы 1248 года")

func _check_november1249_sealed_delivery(state: WorldState) -> WorldState:
	if NOVEMBER_1249.choose(state, NOVEMBER_1249.FIRST_CASE, "open_winter_seal").is_empty():
		_expect(false, "Ноябрьское распоряжение может отправить зерно прямо из опечатанного запаса")
		return null
	var load_order: Dictionary = state.facts[NOVEMBER_1249_SUPPLY.FACT]
	_expect(int(load_order.get("winter_loaded", -1)) == 2 and state.winter_grain_remaining() == 2
		and int(state.resources["grain"]) == 0 and not load_order.get("finished", true)
		and NOVEMBER_1249.arrival(state).is_empty(),
		"В момент подписи две меры отложены на отправку, а подтверждённой выдачи ещё нет")
	state = _spring_reload(state, "november1249_signed_delivery")
	if state == null:
		return null
	var signed := state.to_data()
	_expect(NOVEMBER_1249.choose(state, NOVEMBER_1249.FIRST_CASE, "open_winter_seal").is_empty()
		and state.to_data() == signed and NOVEMBER_1249.advance(state),
		"Загруженное распоряжение выполняется без второй подписи и второго вскрытия запаса")
	var delivered: Dictionary = state.facts[NOVEMBER_1249_SUPPLY.FACT]
	var received := state.to_data()
	NOVEMBER_1249_SUPPLY.finish(state)
	_expect(delivered.get("finished", false) and int(delivered.get("winter_drawn", -1)) == 2
		and int(delivered.get("winter_returned", -1)) == 0 and state.winter_grain_remaining() == 2
		and int(state.resources["grain"]) == 0 and not NOVEMBER_1249.arrival(state).is_empty()
		and not NOVEMBER_1249.advance(state) and state.to_data() == received,
		"На открытой дороге подтверждаются обе меры. Их нельзя учесть повторно через отчёт о прибытии")
	return state

func _check_december1249_reserve(state: WorldState, buyer: String) -> void:
	_expect(DECEMBER_1249.year(state) == 1249 and DECEMBER_1249.date_caption(state) == "1-я неделя декабря"
		and not state.city_economy_report("november1249").is_empty() and state.city_economy_report("december1249").is_empty(),
		"Декабрь начинается с новой даты и проведённой ноябрьской ведомости")
	state.resources["grain"] = 20
	_expect(not state.diplomacy.sell_pack(state, buyer).is_empty()
		and state.diplomacy.action_history.back().get("trade_month") == "1249-12",
		"Декабрь открывает покупателю новый месяц даже после ноябрьской сделки")
	state.state_treasury = 20
	if DECEMBER_1249.choose(state, DECEMBER_1249.FIRST_CASE, "hire_chimney_crew").is_empty():
		_expect(false, "После оставленного ремонта декабрьская артель открывает обе пекарни")
		return
	var fuel: Dictionary = state.facts.get("december1249_fuel", {})
	_expect(not fuel.get("finished", true) and not fuel.get("hearing_witness_arrived", false)
		and DECEMBER_1249.case_for(state, DECEMBER_1249.SECOND_CASE).is_empty(),
		"Свидетель не считается прибывшим после подписи первого декабрьского распоряжения")
	if not DECEMBER_1249.advance(state):
		_expect(false, "Декабрьское распоряжение выполняется после завершения первой недели")
		return
	_expect(not fuel.get("repair_pending", true) and int(fuel.get("bakeries_operating", -1)) == 2
		and state.state_treasury == 18 and fuel.get("hearing_witness_arrived", false),
		"Две монеты платят за устранение поломки один раз. Раздатчик пришёл к слушанию в конце недели")
	_check_december1249_bread_appeal(WorldState.from_data(state.to_data()))
	var grain := int(state.resources["grain"])
	if not _spring_complete_week(DECEMBER_1249, state, "open_winter_reserve"):
		_expect(false, "Декабрьская выдача может использовать только ещё доступный опечатанный запас")
		return
	var bread: Dictionary = state.facts.get("december1249_bread", {})
	_expect(int(bread.get("winter_drawn", -1)) == 2 and int(bread.get("bread_groups_served", -1)) == 3
		and state.winter_grain_remaining() == 0 and int(state.resources["grain"]) == grain,
		"Две пекарни используют оставшиеся две меры и отдельно учитывают долю жителей без расхода свободного зерна")
	_expect(not bread.get("prior_hearing_closed", false) and _has_winter_bread_appeal(state),
		"Выдача хлеба из амбара сама по себе не закрывает старую жалобу")
	if not _spring_complete_week(DECEMBER_1249, state, "preserve_open_case") \
			or not _spring_complete_week(DECEMBER_1249, state, "appoint_village_deputies"):
		_expect(false, "Без новых расходов свидетельство и зимний учёт можно оставить открытыми на будущий срок")
		return
	var review: Dictionary = state.facts.get("december1249_year_end", {})
	_expect(review.get("bread_hearing_open", false) and not review.get("bread_hearing_closed_in_december", true),
		"Итоговый совет указывает, что старую жалобу так и не успели разобрать")
	var done := state.to_data()
	state.finish_story_month("november1249")
	state.finish_story_month("december1249")
	_expect(DECEMBER_1249.is_complete(state) and not DECEMBER_1249.closing_scene(state).is_empty()
		and not state.city_economy_report("december1249").is_empty() and state.winter_grain_remaining() == 0
		and _has_winter_bread_appeal(state) and not DECEMBER_1249.advance(state)
		and state.can_start_long_term_work() and JANUARY_1250.can_begin(state) and state.to_data() == done,
		"Финал декабря сохраняет пустой зимний отсек. Повторный отчёт не пересчитывает ресурсы и стройку")
	var january := WorldState.from_data(state.to_data())
	january.resources["grain"] = 20
	_expect(january.diplomacy.sell_pack(january, buyer).is_empty() and JANUARY_1250.begin(january)
		and not january.diplomacy.sell_pack(january, buyer).is_empty()
		and january.diplomacy.action_history.back().get("trade_month") == "1250-01"
		and january.diplomacy.sell_pack(january, buyer).is_empty(),
		"Январская квота открывается новой главой один раз, отдельно от декабря и января предыдущего года")

func _check_december1249_bread_appeal(state: WorldState) -> void:
	var november_hearing: Dictionary = state.facts["november1249_hearing"].duplicate(true)
	var balance := state.winter_grain_remaining()
	var grain := int(state.resources["grain"])
	var treasury := state.state_treasury
	if not _spring_complete_week(DECEMBER_1249, state, "hear_waiting_claimants"):
		_expect(false, "Пришедшего к декабрьскому сроку раздатчика можно выслушать при заявителях старой жалобы")
		return
	var bread: Dictionary = state.facts.get("december1249_bread", {})
	_expect(bread.get("prior_hearing_closed", false) and state.facts["november1249_hearing"] == november_hearing
		and int(bread.get("bread_groups_served", -1)) == 2 and not _has_winter_bread_appeal(state)
		and state.winter_grain_remaining() == balance and int(state.resources["grain"]) == grain
		and state.state_treasury == treasury,
		"Слушание закрывает отдельную жалобу и сохраняет прежнюю запись. Пекарни выдают обычные две партии без новых затрат")
	state = _spring_reload(state, "december1249_bread_appeal_closed")
	if state == null:
		return
	_expect(_spring_complete_week(DECEMBER_1249, state, "preserve_open_case")
		and _spring_complete_week(DECEMBER_1249, state, "appoint_village_deputies"),
		"После слушания можно отдельно продолжить дело о старом обозе и закончить декабрь")
	var review: Dictionary = state.facts.get("december1249_year_end", {})
	_expect(not review.get("bread_hearing_open", true) and review.get("bread_hearing_closed_in_december", false)
		and state.facts.get("december1249_testimony", {}).get("review_due") == "second_january_week"
		and state.facts["november1249_hearing"] == november_hearing and not _has_winter_bread_appeal(state),
		"В итогах декабря закрытая жалоба больше не числится открытой. Сверка зимнего обоза остаётся отдельным январским делом")

func _has_winter_bread_appeal(state: WorldState) -> bool:
	for obligation: Dictionary in CHAPTER_OBLIGATIONS.entries(state):
		if obligation.get("title") == "Ноябрьская жалоба о хлебе":
			return true
	return false

func _check_december1249_guest_room(source: WorldState, evacuated: String) -> void:
	const CASE := DECEMBER_1249.FINAL_CASE
	const ROOM := "open_family_guest_room"
	var state := WorldState.from_data(source.to_data())
	var lodging: Dictionary = state.facts["november1249_lodging"]
	var pending := int(lodging["winter_housing_pending"])
	var treasury := state.state_treasury
	var family := state.family_treasury
	_expect(state.facts.get("family_security") == "new_guard" and pending > 0
		and not DECEMBER_1249.case_for(state, CASE).get("options", {}).has(ROOM),
		"Адела остаётся в замке после смены караула. Предложение о комнате требует разговора")
	var away := WorldState.from_data(state.to_data())
	away.facts["family_security"] = evacuated
	_expect(evacuated == "country_cloister" and not DECEMBER_1249.can_visit(away, "castle")
		and not DECEMBER_1249.case_for(away, CASE).get("options", {}).has(ROOM),
		"Если семью вывезли в монастырь, Аделы в замке нет и предложения от её имени не появляется")
	var settled := WorldState.from_data(state.to_data())
	settled.facts["november1249_lodging"]["winter_housing_pending"] = 0
	_expect(not DECEMBER_1249.visit(settled, "castle").is_empty()
		and not DECEMBER_1249.case_for(settled, CASE).get("options", {}).has(ROOM),
		"С Аделой можно поговорить и после устройства всех семей. Дополнительной комнаты тогда не предлагают")
	if DECEMBER_1249.visit(state, "castle").is_empty() or DECEMBER_1249.choose(state, CASE, ROOM).is_empty():
		_expect(false, "Личная встреча открывает комнату для семьи, которой ещё нужно жильё")
		return
	state = _spring_reload(state, "december1249_family_guest_room")
	if state == null:
		return
	var review: Dictionary = state.facts.get("december1249_year_end", {})
	var adela := state.characters["spouse"] as CharacterState
	_expect(state.state_treasury == treasury and state.family_treasury == family - 1
		and int(review.get("family_gold_paid", 0)) == 1 and int(review.get("winter_housing_pending", -1)) == pending - 1
		and adela.memories.back().get("kind") == "december1249_year_end"
		and not DECEMBER_1249.note_for(state, CASE).is_empty()
		and DECEMBER_1249.choose(state, CASE, ROOM).is_empty() and DECEMBER_1249.advance(state),
		"Сохранение оставляет одну трату из семейной казны, заселение одной семьи и память Аделы")
