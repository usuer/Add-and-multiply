extends Node3D

const CAPITAL_CAMERA := preload("res://world/capital_camera.gd")
const CITY_BUILDING := preload("res://world/city_building.gd")
const ILLUSTRATED_MAP := preload("res://world/illustrated_capital_map.gd")
const LOCATION_SCENE := preload("res://world/location_scene.gd")
const LOCATION_CATALOG := preload("res://world/location_catalog.gd")
const PERIOD_REPORT := preload("res://world/period_report_panel.gd")
const CAMPAIGN_HELP := preload("res://world/campaign_help.gd")
const PROLOGUE := preload("res://world/prologue_scene.gd")
const UI_SOUNDS := preload("res://world/ui_sounds.gd")
const CAPITAL_PANORAMA := preload("res://assets/art/arden_capital.png")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const SEAL_CASE_FILE := preload("res://simulation/seal_case_file.gd")
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const FAMILY_CORRESPONDENCE := preload("res://simulation/family_correspondence.gd")
const COUNCIL_VERDICT := preload("res://simulation/council_verdict.gd")
const NIGHT_ORDERS := preload("res://simulation/night_orders.gd")
const CHAPTER_REVIEW := preload("res://simulation/chapter_review.gd")
const CHAPTER_OBLIGATIONS := preload("res://simulation/chapter_obligations.gd")
const AUTUMN_COUNCIL := preload("res://simulation/autumn_council.gd")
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
const NOVEMBER_1249_CHAPTER := preload("res://simulation/november1249_chapter.gd")
const DECEMBER_1249_CHAPTER := preload("res://simulation/december1249_chapter.gd")
const JANUARY_1250_CHAPTER := preload("res://simulation/january1250_chapter.gd")
const OCTOBER_RESERVE := preload("res://simulation/october1249_reserve.gd")
const MONTHLY_CASE_BOOK := preload("res://simulation/monthly_case_book.gd")
const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
const LOWLAND_RELIEF := preload("res://simulation/lowland_relief.gd")
const WINTER_CONVOY := preload("res://simulation/winter_convoy.gd")
const WITNESS_HOUSEHOLD := preload("res://simulation/witness_household.gd")
const WINTER_EVIDENCE := {"public": "public_witness_testimony", "sealed": "witness_testimony"}
const MONTH_CHAPTER_ORDER := ["january1250", "december1249", "november1249", "october1249", "september1249", "august", "july", "june", "may", "april", "march", "february"]
const FIELD_VISIT_MONTHS := ["january1250", "december1249", "november1249", "october1249", "september1249", "august", "july", "june"]
const SECONDARY_CHAPTER_CONTACTS := {
	DECEMBER_1249_CHAPTER.THIRD_CASE: DECEMBER_1249_CHAPTER.GRAIN_AUDIT,
	JANUARY_1250_CHAPTER.SECOND_CASE: JANUARY_1250_CHAPTER.MARKET_CHECK
}
const CHAPTER_CHECKED_NOTES := {
	"testimony_note": "Показания сверены с Ладой", "grain_audit_note": "Амбарная книга сверена с Мартой",
	"gate_note": "Отметки караула сверены с Дареном", "yard_note": "Записи приёмки сверены с Мироном"
}
const MONTH_CHAPTER_PAGES := {
	"february": {
		"chapter": FEBRUARY_CHAPTER, "month": "февраль", "month_genitive": "февраля", "previous": "january", "next": "march",
		"previous_label": "← К итогам января", "receipt": "february_trial_receipt", "note": "february_marta_note",
		"arrival_name": "FebruaryTrialArrival",
		"guide": ["К делу о разгрузке", "К делу о шерсти", "К местам на торгу", "К договору о причале"]
	},
	"march": {
		"chapter": MARCH_CHAPTER, "month": "март", "month_genitive": "марта", "previous": "february", "next": "april",
		"previous_label": "← К итогам февраля", "receipt": "march_ice_receipt", "note": "march_lada_note",
		"arrival_name": "MarchIceArrival",
		"guide": ["К делу о подводе", "К делу о речной улице", "К временной переправе", "К весеннему договору"]
	},
	"april": {
		"chapter": APRIL_CHAPTER, "month": "апрель", "month_genitive": "апреля", "previous": "march", "next": "may",
		"previous_label": "← К итогам марта", "receipt": "april_freight_receipt", "arrival_name": "AprilFreightArrival",
		"guide": ["К первому рейсу", "К расчёту стоимости моста", "К домам на Речной улице", "К договору о посеве"]
	},
	"may": {
		"chapter": MAY_CHAPTER, "month": "май", "month_genitive": "мая", "previous": "april", "next": "june",
		"previous_label": "← К итогам апреля", "receipt": "may_fields_receipt", "note": "may_miron_note", "arrival_name": "MayFieldsArrival",
		"guide": ["К делу о посеве", "К спору о поле", "К работам у канав", "К решению о дороге"]
	},
	"june": {
		"chapter": JUNE_CHAPTER, "month": "июнь", "month_genitive": "июня", "previous": "may", "next": "july",
		"previous_label": "← К итогам мая", "receipt": "june_crossing_register", "arrival_name": "JuneCrossingArrival",
		"guide": ["К делу о проезде", "К разбору межи", "К семьям с Речной улицы", "К летнему решению"]
	},
	"july": {
		"chapter": JULY_CHAPTER, "month": "июль", "month_genitive": "июля", "previous": "june", "next": "august",
		"previous_label": "← К итогам июня", "receipt": "july_trial_register", "arrival_name": "JulyTrialArrival",
		"guide": ["Выбрать путь для груза", "К спорному сбору", "К переговорам с Маркой", "К договору о проезде"]
	},
	"august": {
		"chapter": AUGUST_CHAPTER, "month": "август", "month_genitive": "августа", "previous": "july", "next": "september1249",
		"previous_label": "← К итогам июля", "receipt": "august_convoy_register", "arrival_name": "AugustConvoyArrival",
		"guide": ["Выбрать путь на торг", "К делу о рыночной мерке", "К расчёту с возчиками", "К уставу торга"]
	},
	"september1249": {
		"chapter": SEPTEMBER_1249_CHAPTER, "month": "сентябрь", "month_genitive": "сентября", "previous": "august", "next": "october1249",
		"previous_label": "← К итогам августа", "receipt": "september1249_harvest_register", "arrival_name": "SeptemberHarvestArrival",
		"guide": ["К обмеру урожая", "К уговору о семенах", "К первому осеннему торгу", "К расчёту после торга"]
	},
	"october1249": {
		"chapter": OCTOBER_1249_CHAPTER, "month": "октябрь", "month_genitive": "октября", "previous": "september1249", "next": "november1249",
		"previous_label": "← К итогам сентября", "receipt": "october1249_reserve_register", "arrival_name": "OctoberReserveArrival",
		"guide": ["К раскладке зерна", "К делу о ночлеге", "К слушанию о выдаче", "К решению о зимнем запасе"]
	},
	"november1249": {
		"chapter": NOVEMBER_1249_CHAPTER, "month": "ноябрь", "month_genitive": "ноября", "previous": "october1249", "next": "december1249",
		"previous_label": "← К итогам октября", "receipt": "november1249_supply_register", "arrival_name": "November1249SupplyArrival",
		"guide": ["К обозу с мукой", "К делу о зимнем жилье", "К разбору хлебной книги", "К делу о коптящей печи"]
	},
	"december1249": {
		"chapter": DECEMBER_1249_CHAPTER, "month": "декабрь", "month_genitive": "декабря", "previous": "november1249", "next": "january1250",
		"previous_label": "← К итогам ноября", "receipt": "december1249_fuel_register", "arrival_name": "December1249FuelArrival",
		"guide": ["К делу о печах", "К выдаче хлеба", "К разбору пропавшего обоза", "К последнему совету"]
	},
	"january1250": {
		"chapter": JANUARY_1250_CHAPTER, "month": "январь", "month_genitive": "января", "previous": "december1249",
		"previous_label": "← К итогам декабря", "receipt": "january1250_assembly_register", "arrival_name": "January1250AssemblyArrival",
		"guide": ["К январской сверке", "К записям об обозе", "К решению по обозу", "К последней печати"]
	}
}
const RESERVE_DESTINATIONS := {
	"winter": "Запечатать на зиму",
	"villages": "Отправить в деревни",
	"bakers": "Выдать городским пекарям"
}
const RESERVE_COLORS := {"winter": Color("d9bd72"), "villages": Color("9db98a"), "bakers": Color("8fbfc7")}
const CASE_RECORD_LINKS := {
	"dead_prince_order": {"id": "transfer_order", "caption": "Прочитать грамоту в деле"},
	"aglaia_letter": {"id": "milena_letter", "caption": "Открыть запись о письме Милены"},
	"milena_account": {"id": "milena_letter", "caption": "Открыть запись о письме Милены"},
	"savva_at_chapel": {"id": "savva_account", "caption": "Открыть запись о встрече с Саввой"},
	"witness_hearing": {"id": "savva_account", "caption": "Открыть запись о встрече с Саввой"},
	"grain_restitution": {"id": "grain_custody", "caption": "Открыть запись о найденном зерне"},
	"grain_debt_hearing": {"id": "grain_custody", "caption": "Открыть запись о найденном зерне"},
	"rural_repair": {"id": "grain_custody", "caption": "Открыть запись о найденном зерне"},
	OCTOBER_CHAPTER.FIRST_CASE: {"id": "october_ford_witness", "caption": "Открыть копию накладной Марты"},
	OCTOBER_CHAPTER.LAST_CASE: {"id": "october_ford_review", "caption": "Открыть запись о разборе"},
	OCTOBER_CHAPTER.NEXT_CASE: {"id": "october_next_convoy", "caption": "Открыть запись о новом обозе"},
	OCTOBER_CHAPTER.FINAL_CASE: {"id": "october_winter_stores", "caption": "Открыть запись о зимнем запасе"},
	"october_flour_receipt": {"id": "october_flour_receipt", "caption": "Открыть расписку пекарей"},
	"mill_account": {"id": "october_milling_invoice", "caption": "Открыть запись о расчёте"},
	"gate_shelter": {"id": "october_gate_shelter", "caption": "Открыть запись о ночлеге"},
	"market_debt": {"id": "october_market_debt", "caption": "Открыть расписку с торга"},
	NOVEMBER_CHAPTER.FIRST_CASE: {"id": "november_first_frost", "caption": "Открыть запись о Затоне"},
	NOVEMBER_CHAPTER.SECOND_CASE: {"id": "november_winter_watch", "caption": "Открыть запись о тёплой комнате"},
	NOVEMBER_CHAPTER.THIRD_CASE: {"id": "november_night_path", "caption": "Открыть распоряжение о проходе"},
	NOVEMBER_CHAPTER.FINAL_CASE: {"id": "november_winter_road", "caption": "Открыть запись о зимней дороге"},
	"north_households": {"id": "november_north_households", "caption": "Открыть запись о зимнем жилье"},
	"lodging_register": {"id": "november_lodging_register", "caption": "Открыть запись о поручителях"},
	"november_frost_receipt": {"id": "november_frost_receipt", "caption": "Открыть расписку о доставке"},
	"november_night_receipt": {"id": "november_night_receipt", "caption": "Открыть донесение караула"},
	DECEMBER_CHAPTER.FIRST_CASE: {"id": "december_winter_round", "caption": "Открыть приказ об обходе"},
	DECEMBER_CHAPTER.SECOND_CASE: {"id": "december_night_toll", "caption": "Открыть запись о ночной плате"},
	DECEMBER_CHAPTER.THIRD_CASE: {"id": "december_gate_handover", "caption": "Открыть распоряжение о воротах"},
	DECEMBER_CHAPTER.SHELTER_CASE: {"id": "december_shelter_after_drying", "caption": "Открыть запись о новом ночлеге"},
	DECEMBER_CHAPTER.FINAL_CASE: {"id": "december_winter_reserve", "caption": "Открыть распоряжение о запасе"},
	"winter_guarantors": {"id": "december_winter_guarantors", "caption": "Открыть запись о зимнем жилье"},
	"december_round_receipt": {"id": "december_round_receipt", "caption": "Открыть донесение лекарки"},
	JANUARY_CHAPTER.FIRST_CASE: {"id": "january_supply", "caption": "Открыть распоряжение о доставке"},
	JANUARY_CHAPTER.TOLL_CASE: {"id": "january_gate_fee_review", "caption": "Открыть запись о жалобе"},
	JANUARY_CHAPTER.FINAL_CASE: {"id": "january_bread_until_payday", "caption": "Открыть договорённость с пекарями"},
	JANUARY_CHAPTER.SHELTER_CASE: {"id": "january_housing_agreement", "caption": "Открыть запись о жилье"},
	JANUARY_CHAPTER.THIRD_CASE: {"id": "january_wharf_payday", "caption": "Открыть распоряжение о расчёте"},
	JANUARY_CHAPTER.LAST_CASE: {"id": "january_market_agreement", "caption": "Открыть договор о причале"},
	JANUARY_CHAPTER.LATE_SHELTER_CASE: {"id": "january_housing_close", "caption": "Открыть запись о зимнем жилье"},
	"january_supply_receipt": {"id": "january_supply_receipt", "caption": "Открыть донесение о доставке"},
	"january_payday_receipt": {"id": "january_payday_receipt", "caption": "Открыть донесение о расчёте"},
	FEBRUARY_CHAPTER.FIRST_CASE: {"id": "february_quay_trial", "caption": "Открыть распоряжение о разгрузке"},
	FEBRUARY_CHAPTER.SECOND_CASE: {"id": "february_wool_weights", "caption": "Открыть запись о взвешивании"},
	FEBRUARY_CHAPTER.THIRD_CASE: {"id": "february_market_cover", "caption": "Открыть запись о местах на торгу"},
	FEBRUARY_CHAPTER.FINAL_CASE: {"id": "february_quay_charter", "caption": "Открыть договор до ледохода"},
	"february_trial_receipt": {"id": "february_trial_receipt", "caption": "Открыть донесение о разгрузке"},
	"february_marta_note": {"id": "february_marta_note", "caption": "Открыть запись разговора с Мартой"},
	MARCH_CHAPTER.FIRST_CASE: {"id": "march_ice_closure", "caption": "Открыть распоряжение о подводе"},
	MARCH_CHAPTER.SECOND_CASE: {"id": "march_flood_relief", "caption": "Открыть запись о семьях с речной улицы"},
	MARCH_CHAPTER.THIRD_CASE: {"id": "march_temporary_ferry", "caption": "Открыть правила временной переправы"},
	MARCH_CHAPTER.FINAL_CASE: {"id": "march_crossing_agreement", "caption": "Открыть договор о весенней переправе"},
	"march_ice_receipt": {"id": "march_ice_receipt", "caption": "Открыть донесение с причала"},
	"march_lada_note": {"id": "march_lada_note", "caption": "Открыть запись разговора с Ладой"},
	APRIL_CHAPTER.FIRST_CASE: {"id": "april_freight", "caption": "Открыть распоряжение о рейсе"},
	APRIL_CHAPTER.SECOND_CASE: {"id": "april_survey", "caption": "Открыть запись об обмере"},
	APRIL_CHAPTER.THIRD_CASE: {"id": "april_river_homes", "caption": "Открыть акт осмотра домов"},
	APRIL_CHAPTER.FINAL_CASE: {"id": "april_sowing_pact", "caption": "Открыть договор о посеве"},
	"april_freight_receipt": {"id": "april_freight_receipt", "caption": "Открыть донесение о первом рейсе"},
	MAY_CHAPTER.FIRST_CASE: {"id": "may_fields", "caption": "Открыть распоряжение о севе"},
	MAY_CHAPTER.SECOND_CASE: {"id": "may_land_rights", "caption": "Открыть запись о границе полей"},
	MAY_CHAPTER.THIRD_CASE: {"id": "may_common_work", "caption": "Открыть запись о расчистке канав"},
	MAY_CHAPTER.FINAL_CASE: {"id": "may_settlement", "caption": "Открыть соглашение о дороге к полям"},
	"may_fields_receipt": {"id": "may_fields_receipt", "caption": "Открыть донесение о севе"},
	"may_miron_note": {"id": "may_miron_note", "caption": "Открыть запись разговора с Мироном"},
	"june_crossing_register": {"id": "june_crossing_register", "caption": "Открыть запись о проезде"},
	"july_trial_register": {"id": "july_trial_register", "caption": "Открыть ведомость июльских партий"},
	JULY_CHAPTER.SECOND_CASE: {"id": "july_toll_record", "caption": "Открыть запись о спорном сборе"},
	JULY_CHAPTER.FINAL_CASE: {"id": "july_passage_order", "caption": "Открыть июльское распоряжение о проезде"},
	"august_convoy_register": {"id": "august_convoy_register", "caption": "Открыть ведомость прибытия на торг"},
	AUGUST_CHAPTER.FINAL_CASE: {"id": "august_trade_charter", "caption": "Открыть устав торга"},
	"september1249_harvest_register": {"id": "september1249_harvest_register", "caption": "Открыть ведомость урожая"},
	SEPTEMBER_1249_CHAPTER.SECOND_CASE: {"id": "september1249_seed_record", "caption": "Открыть запись о семенах"},
	SEPTEMBER_1249_CHAPTER.THIRD_CASE: {"id": "september1249_fair_record", "caption": "Открыть запись об осеннем торге"},
	SEPTEMBER_1249_CHAPTER.FINAL_CASE: {"id": "september1249_account_record", "caption": "Открыть расчёт после торга"},
	"october1249_reserve_register": {"id": "october1249_reserve_register", "caption": "Открыть ведомость выдачи зерна"},
	OCTOBER_1249_CHAPTER.SECOND_CASE: {"id": "october1249_shelter_record", "caption": "Открыть запись о ночлеге"},
	OCTOBER_1249_CHAPTER.THIRD_CASE: {"id": "october1249_hearing_record", "caption": "Открыть запись слушания"},
	OCTOBER_1249_CHAPTER.FINAL_CASE: {"id": "october1249_winter_record", "caption": "Открыть зимнее распоряжение"},
	"november1249_supply_register": {"id": "november1249_supply_register", "caption": "Открыть ведомость зимнего обоза"},
	NOVEMBER_1249_CHAPTER.SECOND_CASE: {"id": "november1249_lodging_record", "caption": "Открыть запись о зимнем жилье"},
	NOVEMBER_1249_CHAPTER.THIRD_CASE: {"id": "november1249_hearing_record", "caption": "Открыть решение по хлебной книге"},
	NOVEMBER_1249_CHAPTER.FINAL_CASE: {"id": "november1249_smoke_record", "caption": "Открыть распоряжение о печах"},
	"december1249_fuel_register": {"id": "december1249_fuel_register", "caption": "Открыть итог работы у печей"},
	DECEMBER_1249_CHAPTER.SECOND_CASE: {"id": "december1249_bread_record", "caption": "Открыть ведомость хлебной выдачи"},
	DECEMBER_1249_CHAPTER.THIRD_CASE: {"id": "december1249_testimony_record", "caption": "Открыть решение по старому обозу"},
	DECEMBER_1249_CHAPTER.FINAL_CASE: {"id": "december1249_year_end_record", "caption": "Открыть распоряжение совета"},
	"january1250_assembly_register": {"id": "january1250_assembly_register", "caption": "Открыть отчёт январской сверки"},
	JANUARY_1250_CHAPTER.SECOND_CASE: {"id": "january1250_review_record", "caption": "Открыть запись сверки об обозе"},
	JANUARY_1250_CHAPTER.THIRD_CASE: {"id": "january1250_verdict_record", "caption": "Открыть решение по обозу"},
	JANUARY_1250_CHAPTER.FINAL_CASE: {"id": "january1250_finale_record", "caption": "Открыть последнюю грамоту"},
	WITNESS_HOUSEHOLD.CASE_ID: {"id": "ruta_debt", "caption": "Открыть запись о долге Руты"}
}
const CHAPTER_VISITS := {
	OCTOBER_CHAPTER.FIRST_CASE: {
		"location": "granary", "person": "granary_keeper", "title": "Накладная у Марты",
		"caption": "К Марте в амбары", "action": "Сверить накладную с Мартой",
		"brief": "Марта откладывает книгу выдачи. «У меня здесь копия описи того груза. Давайте сверим, пока она под рукой»."
	},
	OCTOBER_CHAPTER.NEXT_CASE: {
		"location": "market", "person": "miron", "title": "Расписки у рыночных весов",
		"caption": "К Мирону на рынок", "action": "Сверить вес у Мирона",
		"brief": "Мирон машет вам у весов. «С брода принесли запись о грузе. Купец с пекарями здесь. Давайте сверим, кто за что заплатил»."
	},
	NOVEMBER_CHAPTER.FIRST_CASE: {
		"location": "castle", "person": "sister", "title": "Список дворов у Лады",
		"caption": "К Ладе в замок", "action": "Сверить список с Ладой",
		"brief": "Лада раскладывает на столе записки из Затона. «Обошла дворы утром. Сейчас покажу, у кого можно разжечь печь»."
	},
	NOVEMBER_CHAPTER.THIRD_CASE: {
		"location": "barracks", "person": "daren", "title": "Путь от причала",
		"caption": "К Дарену в казармы", "action": "Проверить проход с Дареном",
		"brief": "Дарен снимает с гвоздя мокрую карту. «Сменщик только вернулся с причала. Вот где люди застряли. Покажу, как можно их провести»."
	},
	DECEMBER_CHAPTER.FIRST_CASE: {
		"location": "temple", "person": "chaplain", "title": "Слова о ночном проходе",
		"caption": "К Луке в храм", "action": "Поговорить о ночном проходе",
		"brief": "Лука убирает свечу с края стола. «Заречные пришли утром. Рассказали, где можно пройти и что спрашивают у ворот. Садитесь, повторю по порядку»."
	},
	DECEMBER_CHAPTER.THIRD_CASE: {
		"location": "barracks", "person": "daren", "title": "Как караул передаёт ключ",
		"caption": "Спросить Дарена в казармах", "action": "Разобрать смену у ворот",
		"brief": "Дарен вешает плащ к печи. «Я сам сходил к речным воротам к смене. Вот где мы теряем время»."
	},
	JANUARY_CHAPTER.THIRD_CASE: {
		"location": "market", "person": "miron", "title": "Работа для грузчиков",
		"caption": "Спросить Мирона о работе на рынке", "action": "Узнать, кому есть работа",
		"brief": "Мирон ждёт у весов. «Старшина ищет людей на разгрузку. Если хотите помочь тем, кто ждёт денег на пристани, давайте сперва поговорим об оплате»."
	},
	FEBRUARY_CHAPTER.SECOND_CASE: {
		"location": "granary", "person": "granary_keeper", "title": "Что на самом деле взвесили",
		"caption": "К Марте в амбары", "action": "Сверить вес мешка с Мартой",
		"brief": "Марта отряхивает мешковину над коробом. «Принесли запись с пристани. Давайте покажу, что могло прибавить вес»."
	},
	MARCH_CHAPTER.SECOND_CASE: {
		"location": "castle", "person": "sister", "title": "Ночлег для семей с речной улицы",
		"caption": "Поговорить с Ладой в замке", "action": "Узнать, где можно разместить семьи",
		"brief": "Лада снимает с плеч мокрую шаль. «Была на речной улице. Обе семьи вышли. Теперь давай решим, где они будут спать»."
	},
	MAY_CHAPTER.SECOND_CASE: {
		"location": "market", "person": "miron", "title": "Где проходила старая межа",
		"caption": "Поговорить с Мироном на рынке", "action": "Сверить старую границу с Мироном",
		"brief": "Мирон дожидается у весов. «С обеих сторон говорят про одну и ту же полосу земли. Давайте покажу, где раньше была граница»."
	}
}
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const USE_3D_PLACEHOLDERS: bool = false
const SETTINGS_PATH: String = "user://settings.cfg"
const PERIOD_CASE_CAPTIONS := {
	"granary_roof": "К делу о протечке", "dead_prince_order": "К грамоте о переводе",
	"aglaia_letter": "К делу о письме", "milena_account": "К разговору о Милене",
	"market_speech": "К старостам на площади",
	"savva_at_chapel": "К записке Саввы", "grain_restitution": "К найденному зерну",
	"family_warning": "К делу о детской", "grain_debt_hearing": "К суду о зерне",
	"rural_repair": "К просьбе Гаврилы", "fathers_ledger": "К отцовской книге",
	"night_of_second_seal": "К ночной тревоге", "new_rule": "К решению о суде",
	"smiths_dispute": "К Ярине на рынок", "border_courier": "К северному гонцу",
	"scout_report": "К докладу дозора", "border_consequence": "К донесению с севера",
	"northern_terms": "К переговорам о переправе", "fever_outbreak": "К делу о горячке",
	"fever_recovery": "К жителям речного квартала", "tikhon_pump": "К насосу Тихона",
	"pump_charter": "К чертежу Тихона", "aglaia_invitation": "К приглашению Аглаи",
	"vardan_offer": "К предложению Вардана", "divided_command": "К военному совету",
	"north_gate_relief": "К северным воротам", "north_shelter": "К семьям у храма"
}
const PERIOD_MAP_CAPTIONS := {
	"relief": "Обсудить зерно для дальних деревень", "witness": "К Руте на карте", "miron": "К Мирону на рынок",
	"ruta_meeting": "К Руте в храм", "savva_hearing": "К Савве в храм",
	"relief_routes": "К перевозчикам для Гаврилы",
	"vardan": "К Вардану в посольский двор", "samuil": "К Самуилу в храм", "samuil_search": "К поиску Самуила",
	"night_review": "К сверке ночных приказов", "autumn": "К осенним решениям",
	"miller_claim": "К расчёту с мельником", "battle": "К полю боя"
}
const RULE_ADVISERS := {"miron": "ask_open_register", "secretary": "ask_mercy_for_testimony", "daren": "ask_closed_inquiry"}

var state: WorldState = WorldState.new()
var save_path: String = CampaignSaveService.SAVE_PATH
var autosave_path: String = CampaignSaveService.AUTOSAVE_PATH
var campaign_id := 1
var reserved_campaign_id := 0
var saved_progress_snapshot: Dictionary = {}
var date_label: Label
var resource_label: Label
var resource_details: Label
var resources_button: Button
var notice_label: Label
var camera_rig: CapitalCamera
var selected_building: CityBuilding
var building_panel: PanelContainer
var building_scroll: ScrollContainer
var building_close_button: Button
var battle_primary_button: Button
var battle_order_status: Label
var battle_movement_planning := false
var battle_playing_turn := false
var battle_confirming_withdrawal := false
var battle_save_error := OK
var authority_confirmation: ConfirmationDialog
var authority_selected_person: String
var authority_selected_action: String
var building_title: Label
var building_context: Label
var building_picture: TextureRect
var building_description: Label
var building_status: Label
var building_actions: VBoxContainer
var secretary_panel: PanelContainer
var secretary_case_body: VBoxContainer
var secretary_scroll: ScrollContainer
var secretary_section_label: Label
var secretary_title: Label
var secretary_close_button: Button
var secretary_introduction: Label
var resolve_opening_button: Button
var chapter_advance_button: Button
var chapter_archive_menu: MenuButton
var reserve_plan_seal: Button
var reserve_plan_status: Label
var reserve_plan_rows: Dictionary = {}
var reserve_plan_measures: Array[ColorRect] = []
var expanded_city_receipts: String = ""
var cases_button: Button
var advance_button: Button
var period_report_button: Button
var period_report_panel: Control
var period_report_index: int = 0
var campaign_help: Control
var help_button: Button
var menu_button: Button
var pause_overlay: Control
var pause_panel: PanelContainer
var pause_scroll: ScrollContainer
var pause_backdrop: TextureRect
var pause_shade: ColorRect
var pause_exit_button: Button
var pause_resume_button: Button
var pause_save_button: Button
var pause_new_button: Button
var pause_load_button: Button
var pause_main: VBoxContainer
var pause_slots: VBoxContainer
var pause_title: Label
var pause_hint: Label
var pause_status: Label
var pause_previous_focus: Control
var pause_fullscreen_button: Button
var confirm_load_campaign := 0
var startup_menu := false
var sound_button: Button
var ui_audio: AudioStreamPlayer
var sound_streams: Dictionary = {}
var sound_enabled: bool = true
var castle_section: String = "council"
var selected_person: String = "spouse"
var people_list_open: bool = false
var intro_overlay: Control
var objectives_label: Label
var guide_button: Button
var map_guide: Dictionary = {}
var tracked_task_button: Button
var task_switch_button: Button
var tracked_task_id := "relief"
var next_tracked_task_id := ""
var tracked_task_locations: Array[String] = []
var tracking_locations_shown := false
var miller_claim_return_page := "agenda"
var illustrated_map: IllustratedCapitalMap
var location_scene: Control
var selected_location_id: String = ""
var management_from_location: bool = false
var selected_story_record: Dictionary = {}
var secretary_page: String = "agenda"
var closing_case: Dictionary = {}
var closing_case_return: String = "finish_review"
var opening_step: int = 0
var agenda_section: String = ""
var dossier_return_page: String = "agenda"
var dossier_evidence_id: String = ""
var night_review_return_page: String = "agenda"
var autumn_case_id: String = ""
var october_case_id: String = ""
var november_case_id: String = ""
var december_case_id: String = ""
var january_case_id: String = ""
var month_case_id: String = ""
var obligations_return_page: String = "epilogue"
var political_return_page: String = "agenda"
var political_groups: Array[String] = []
var political_group_index: int = 0
var political_event_id := ""
var political_answer := ""
var battle_view: Control
var interface_root: VBoxContainer
var modal_shade: ColorRect
var panel_tween: Tween
var selected_army_unit: String = "retinue"
var selected_neighbor: String = ""
var diplomacy_tab: int = 0
var diplomacy_feedback: String = ""
const PEOPLE_ORDER: Array[String] = ["spouse", "sister", "secretary", "radomir", "daren", "borin", "zlata", "miron", "aglaia", "tikhon", "savva", "vardan"]
const PEOPLE_ROLES: Dictionary = {
	"spouse": "Княгиня, жена и распорядительница семейного двора",
	"sister": "Сестра князя, связанная с областными старостами",
	"secretary": "Личный секретарь и хранитель канцелярских дел",
	"radomir": "Воевода полевого войска",
	"daren": "Начальник городской стражи",
	"borin": "Казначей и распорядитель государственных счетов",
	"zlata": "Владелица мастерских и представитель городских нанимателей",
	"miron": "Бывший судья и влиятельный публичный оратор",
	"aglaia": "Хозяйка Дома семи фонарей и сети частных знакомств",
	"tikhon": "Изобретатель и мастер опытных механизмов",
	"savva": "Дворцовый писец",
	"vardan": "Речной торговец"
}

func _ready() -> void:
	get_tree().auto_accept_quit = false
	get_window().title = "Цена власти — Арденская летопись"
	_create_audio_feedback()
	_create_environment()
	_create_capital_placeholder()
	_create_camera()
	_create_ui()
	_refresh_ui("Выберите место на карте Ардена.")
	startup_menu = true
	_show_pause_menu()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if pause_overlay.visible:
			if pause_slots.visible:
				if confirm_load_campaign > 0:
					_show_load_slots(confirm_load_campaign)
				else:
					_show_pause_main()
			elif not startup_menu:
				_hide_pause_menu()
		elif campaign_help.visible:
			_close_campaign_help()
		elif intro_overlay.visible:
			_show_pause_menu()
		elif period_report_panel.visible:
			_close_period_report()
		elif building_panel.visible and battle_confirming_withdrawal:
			_set_battle_withdrawal_confirmation(false)
		elif building_panel.visible and battle_movement_planning:
			_set_battle_movement_planning(false)
		elif building_panel.visible:
			_close_building_panel()
		elif secretary_panel.visible:
			_close_secretary()
		elif location_scene != null and location_scene.visible and location_scene.dialogue_layer.visible:
			location_scene.close_dialogue()
		elif location_scene != null and location_scene.visible:
			_close_location_scene()
		else:
			_toggle_pause_menu()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and event.alt_pressed and event.keycode == KEY_ENTER:
		_toggle_fullscreen()
		get_viewport().set_input_as_handled()

func _create_environment() -> void:
	var environment := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_COLOR
	settings.background_color = Color("8fb2bd") if USE_3D_PLACEHOLDERS else Color("0d1915")
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("d9e1d0")
	settings.ambient_light_energy = 0.62
	settings.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.environment = settings
	add_child(environment)
	if not USE_3D_PLACEHOLDERS:
		return

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, -34.0, 0.0)
	sun.light_color = Color("fff0ca")
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _create_audio_feedback() -> void:
	var settings := ConfigFile.new()
	if settings.load(SETTINGS_PATH) == OK:
		sound_enabled = bool(settings.get_value("audio", "enabled", true))
	ui_audio = AudioStreamPlayer.new()
	ui_audio.volume_db = -5.0
	add_child(ui_audio)

func _play_ui_sound(sound_id: String) -> void:
	if not sound_enabled:
		return
	if sound_streams.is_empty():
		sound_streams = UI_SOUNDS.make_streams()
	if DisplayServer.get_name() == "headless" or not sound_streams.has(sound_id):
		return
	ui_audio.stream = sound_streams[sound_id]
	ui_audio.play()

func _toggle_sound() -> void:
	sound_enabled = not sound_enabled
	var settings := ConfigFile.new()
	settings.set_value("audio", "enabled", sound_enabled)
	settings.save(SETTINGS_PATH)
	_refresh_sound_caption()
	if sound_enabled:
		_play_ui_sound("decision")
	else:
		ui_audio.stop()

func _refresh_sound_caption() -> void:
	if is_instance_valid(sound_button):
		sound_button.text = "Звук: включён" if sound_enabled else "Звук: выключен"

func _create_capital_placeholder() -> void:
	_add_box("Valley", Vector3(62.0, 0.8, 48.0), Vector3(0.0, -0.6, 0.0), Color("6f8a55"))
	_add_box("River", Vector3(8.0, 0.18, 52.0), Vector3(17.0, 0.0, 0.0), Color("4c8da0"))

	# Unified stone perimeter.
	_add_box("NorthWall", Vector3(34.0, 2.5, 1.2), Vector3(-4.0, 1.25, -15.0), Color("a99b7e"))
	_add_box("SouthWall", Vector3(34.0, 2.5, 1.2), Vector3(-4.0, 1.25, 15.0), Color("a99b7e"))
	_add_box("WestWall", Vector3(1.2, 2.5, 31.0), Vector3(-21.0, 1.25, 0.0), Color("a99b7e"))
	_add_box("EastWallTop", Vector3(1.2, 2.5, 12.0), Vector3(13.0, 1.25, -9.5), Color("a99b7e"))
	_add_box("EastWallBottom", Vector3(1.2, 2.5, 12.0), Vector3(13.0, 1.25, 9.5), Color("a99b7e"))

	# Palace-castle and functional city blocks.
	_add_building(&"castle", "Замок Ардена", "Дворец княжеской семьи, канцелярия и последний рубеж обороны.", Vector3(-11.0, 0.0, -4.0), Vector3(9.0, 7.0, 8.0), Color("7d6d5d"))
	_add_building(&"keep", "Донжон", "Внутренняя башня, архив и защищённые запасы на случай прорыва стен.", Vector3(-11.0, 0.0, -4.0), Vector3(4.0, 11.0, 4.0), Color("66594c"))
	_add_building(&"barracks", "Казармы", "Гарнизон столицы, обучение ополчения и размещение военных запасов.", Vector3(-3.0, 0.0, 8.0), Vector3(7.0, 3.8, 4.0), Color("806b53"))
	_add_building(&"smithy", "Кузница", "Производит инструменты и вооружение, потребляя древесину и обработанное железо.", Vector3(6.0, 0.0, 8.0), Vector3(5.0, 3.0, 4.0), Color("624f42"))
	_add_building(&"granary", "Княжеский амбар", "Государственные запасы зерна. Недостача в областных книгах требует расследования.", Vector3(6.0, 0.0, -7.0), Vector3(6.0, 4.0, 4.0), Color("9b7b4f"))
	_add_building(&"market", "Городской рынок", "Главное место торговли, найма и распространения слухов.", Vector3(-1.0, 0.0, 0.0), Vector3(8.0, 1.4, 6.0), Color("b49568"))
	_add_building(&"temple", "Храм", "Центр прихода, помощи больным и регистрации семейных событий.", Vector3(7.0, 0.0, 1.0), Vector3(5.0, 6.0, 5.0), Color("aea287"))
	_add_building(&"embassy", "Двор иностранных послов", "Здесь принимают соседские миссии, заключают сделки и собирают сведения о чужих дворах.", Vector3(-14.0, 0.0, 9.0), Vector3(5.0, 3.5, 4.0), Color("8d765f"))
	_add_building(&"school", "Старая приходская школа", "Небольшая школа уже работает при писцовой палате, но ей не хватает учителей и отдельного здания.", Vector3(-7.0, 0.0, 11.0), Vector3(4.0, 2.7, 3.0), Color("9a8567"))

	# Quarry remains outside the defended city.
	_add_box("Quarry", Vector3(10.0, 0.7, 8.0), Vector3(-26.0, 0.0, 17.0), Color("807b70"))

func _add_building(id: StringName, title: String, details: String, ground_position: Vector3, size: Vector3, color: Color) -> void:
	var building := CITY_BUILDING.new() as CityBuilding
	building.configure(id, title, details, size, color, USE_3D_PLACEHOLDERS)
	building.position = ground_position
	building.selected.connect(_on_building_selected)
	add_child(building)

func _add_box(node_name: String, size: Vector3, world_position: Vector3, color: Color) -> void:
	if not USE_3D_PLACEHOLDERS:
		return
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	mesh.material = material
	mesh_instance.mesh = mesh
	mesh_instance.position = world_position
	add_child(mesh_instance)

func _create_camera() -> void:
	camera_rig = CAPITAL_CAMERA.new()
	camera_rig.position = Vector3(-2.0, 0.0, 8.0)
	add_child(camera_rig)

func _create_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 12)
	layer.add_child(margin)

	var root := VBoxContainer.new()
	interface_root = root
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", _hud_style(Color("122620")))
	root.add_child(header)

	var header_content := VBoxContainer.new()
	header_content.add_theme_constant_override("separation", 4)
	header.add_child(header_content)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	header_content.add_child(header_row)

	var title_column := VBoxContainer.new()
	title_column.custom_minimum_size.x = 215
	header_row.add_child(title_column)

	var title := Label.new()
	title.text = "АРДЕНСКОЕ КНЯЖЕСТВО"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color("d9bd72"))
	title_column.add_child(title)

	date_label = Label.new()
	date_label.add_theme_font_size_override("font_size", 22)
	date_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_column.add_child(date_label)

	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(header_spacer)
	cases_button = Button.new()
	cases_button.text = "Дела секретаря · 1"
	cases_button.custom_minimum_size = Vector2(145, 42)
	cases_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	cases_button.pressed.connect(_open_secretary)
	header_row.add_child(cases_button)

	advance_button = Button.new()
	advance_button.text = "Завершить период"
	advance_button.custom_minimum_size = Vector2(170, 42)
	_style_hud_action(advance_button)
	advance_button.pressed.connect(_on_advance_period)
	header_row.add_child(advance_button)
	menu_button = Button.new()
	menu_button.text = "Меню"
	menu_button.custom_minimum_size = Vector2(78, 42)
	menu_button.tooltip_text = "Сохранение, загрузка, новая кампания и выход · Esc"
	menu_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	menu_button.pressed.connect(_toggle_pause_menu)
	header_row.add_child(menu_button)

	resource_label = Label.new()
	resource_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resource_label.custom_minimum_size.y = 32
	resource_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resource_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	resource_label.add_theme_font_size_override("font_size", 14)
	var resource_row := HBoxContainer.new()
	header_content.add_child(resource_row)
	resource_row.add_child(resource_label)
	resources_button = Button.new()
	resources_button.text = "Показатели"
	resources_button.toggle_mode = true
	resources_button.custom_minimum_size = Vector2(108, 32)
	resources_button.tooltip_text = "Семейные средства, здоровье, жители и другие ресурсы"
	resources_button.toggled.connect(func(expanded: bool): resource_details.visible = expanded)
	resource_row.add_child(resources_button)
	resource_details = Label.new()
	resource_details.visible = false
	resource_details.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	resource_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resource_details.add_theme_font_size_override("font_size", 14)
	header_content.add_child(resource_details)

	illustrated_map = ILLUSTRATED_MAP.new() as IllustratedCapitalMap
	illustrated_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	illustrated_map.size_flags_vertical = Control.SIZE_EXPAND_FILL
	illustrated_map.custom_minimum_size = Vector2(0, 420)
	illustrated_map.building_selected.connect(_on_illustrated_building_selected)
	root.add_child(illustrated_map)

	var objectives_panel := PanelContainer.new()
	objectives_panel.add_theme_stylebox_override("panel", _hud_style(Color("1d3228")))
	root.add_child(objectives_panel)
	var guide_row := HBoxContainer.new()
	guide_row.add_theme_constant_override("separation", 10)
	objectives_panel.add_child(guide_row)
	objectives_label = Label.new()
	objectives_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objectives_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	objectives_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objectives_label.add_theme_font_size_override("font_size", 17)
	guide_row.add_child(objectives_label)
	guide_button = Button.new()
	guide_button.text = "К первым решениям"
	guide_button.custom_minimum_size = Vector2(174, 42)
	_style_hud_action(guide_button)
	guide_button.pressed.connect(_follow_campaign_guide)
	guide_row.add_child(guide_button)
	var task_row := HBoxContainer.new()
	objectives_panel.add_child(task_row)
	tracked_task_button = Button.new()
	tracked_task_button.name = "TrackedTask"
	tracked_task_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tracked_task_button.custom_minimum_size.y = 42
	tracked_task_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tracked_task_button.add_theme_color_override("font_disabled_color", Color("d6cfba"))
	tracked_task_button.tooltip_text = "Показать нужные места на карте"
	tracked_task_button.pressed.connect(_show_tracked_task)
	task_row.add_child(tracked_task_button)
	task_switch_button = Button.new()
	task_switch_button.name = "SwitchTask"
	task_switch_button.custom_minimum_size = Vector2(145, 42)
	task_switch_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	task_switch_button.tooltip_text = "Переключить дело на карте"
	task_switch_button.pressed.connect(_switch_tracked_task)
	task_row.add_child(task_switch_button)

	var footer := PanelContainer.new()
	footer.add_theme_stylebox_override("panel", _hud_style(Color("122620")))
	root.add_child(footer)
	var footer_row := HBoxContainer.new()
	footer_row.add_theme_constant_override("separation", 14)
	footer.add_child(footer_row)
	notice_label = Label.new()
	notice_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notice_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice_label.add_theme_color_override("font_color", Color("c4d2c2"))
	footer_row.add_child(notice_label)
	help_button = Button.new()
	help_button.text = "Как играть"
	help_button.custom_minimum_size = Vector2(100, 34)
	help_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	help_button.pressed.connect(_show_campaign_help)
	footer_row.add_child(help_button)
	period_report_button = Button.new()
	period_report_button.text = "Итоги периода"
	period_report_button.custom_minimum_size = Vector2(145, 34)
	period_report_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	period_report_button.pressed.connect(_open_period_report)
	footer_row.add_child(period_report_button)
	location_scene = LOCATION_SCENE.new()
	location_scene.visible = false
	location_scene.z_index = 50
	location_scene.back_requested.connect(_close_location_scene)
	location_scene.person_selected.connect(_open_character_dialogue)
	location_scene.option_selected.connect(_choose_character_dialogue)
	location_scene.new_case_requested.connect(_open_character_dialogue)
	location_scene.contact_requested.connect(_visit_story_contact)
	location_scene.management_requested.connect(_open_location_management)
	layer.add_child(location_scene)
	# Godot uses sibling order for GUI hit testing, regardless of z_index.
	_create_modal_shade(layer)
	_create_building_panel(layer)
	_create_secretary_panel(layer)
	period_report_panel = PERIOD_REPORT.new()
	period_report_panel.z_index = 80
	period_report_panel.dismiss_requested.connect(_close_period_report)
	period_report_panel.secretary_requested.connect(_open_report_secretary)
	period_report_panel.map_followup_requested.connect(_open_report_map_followup)
	period_report_panel.archive_step_requested.connect(_step_period_report)
	layer.add_child(period_report_panel)
	_create_intro_overlay(layer)
	campaign_help = CAMPAIGN_HELP.new()
	campaign_help.z_index = 110
	campaign_help.dismiss_requested.connect(_close_campaign_help)
	layer.add_child(campaign_help)
	_create_pause_menu(layer)

func _create_modal_shade(layer: CanvasLayer) -> void:
	modal_shade = ColorRect.new()
	modal_shade.visible = false
	modal_shade.color = Color(0.01, 0.02, 0.018, 0.78)
	modal_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	modal_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_shade.z_index = 60
	modal_shade.gui_input.connect(_on_modal_shade_input)
	layer.add_child(modal_shade)

func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.065, 0.052, 0.995)
	style.border_color = Color("b99b54")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(0, 0, 0, 0.72)
	style.shadow_size = 18
	style.content_margin_left = 8
	style.content_margin_top = 8
	style.content_margin_right = 8
	style.content_margin_bottom = 8
	return style

func _hud_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("435950")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	return style

func _style_hud_action(button: Button) -> void:
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for variant: String in ["normal", "hover", "pressed"]:
		var fill: Color = {"normal": Color("c1a669"), "hover": Color("e1c383"), "pressed": Color("a68a55")}[variant]
		var style := _hud_style(fill)
		style.border_color = Color("e3cb96")
		button.add_theme_stylebox_override(variant, style)
	button.add_theme_color_override("font_color", Color("17221d"))
	button.add_theme_color_override("font_hover_color", Color("17221d"))
	button.add_theme_color_override("font_pressed_color", Color("17221d"))
	button.add_theme_color_override("font_focus_color", Color("17221d"))

func _create_intro_overlay(layer: CanvasLayer) -> void:
	intro_overlay = PROLOGUE.new()
	intro_overlay.z_index = 110
	intro_overlay.finished.connect(_finish_intro)
	intro_overlay.burial_finished.connect(_finish_burial)
	intro_overlay.contact_met.connect(_meet_in_prologue)
	intro_overlay.menu_requested.connect(_show_pause_menu)
	layer.add_child(intro_overlay)

func _create_pause_menu(layer: CanvasLayer) -> void:
	pause_overlay = Control.new()
	pause_overlay.visible = false
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.z_index = 120
	layer.add_child(pause_overlay)
	pause_backdrop = TextureRect.new()
	pause_backdrop.texture = CAPITAL_PANORAMA
	pause_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pause_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pause_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(pause_backdrop)
	pause_shade = ColorRect.new()
	pause_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(pause_shade)
	pause_panel = PanelContainer.new()
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	pause_panel.add_theme_stylebox_override("panel", _panel_style())
	pause_overlay.add_child(pause_panel)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 20)
	pause_panel.add_child(margin)
	pause_scroll = ScrollContainer.new()
	pause_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pause_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	pause_scroll.follow_focus = true
	margin.add_child(pause_scroll)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pause_scroll.add_child(column)
	var marker := Label.new()
	marker.text = "АРДЕНСКОЕ КНЯЖЕСТВО"
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.modulate = Color("d9bd72")
	column.add_child(marker)
	pause_title = Label.new()
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_title.add_theme_font_size_override("font_size", 30)
	column.add_child(pause_title)
	pause_hint = Label.new()
	pause_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_hint.modulate = Color("b9c2b3")
	column.add_child(pause_hint)
	pause_main = VBoxContainer.new()
	pause_main.add_theme_constant_override("separation", 10)
	column.add_child(pause_main)
	pause_main.add_child(HSeparator.new())
	pause_resume_button = _add_pause_button(pause_main, "Продолжить", _resume_from_menu)
	pause_save_button = _add_pause_button(pause_main, "Сохранить кампанию", _on_save)
	pause_load_button = _add_pause_button(pause_main, "Загрузить сохранение", _show_load_slots)
	pause_new_button = _add_pause_button(pause_main, "Новая кампания", _start_from_menu)
	pause_fullscreen_button = _add_pause_button(pause_main, "", _toggle_fullscreen)
	sound_button = _add_pause_button(pause_main, "", _toggle_sound)
	_refresh_sound_caption()
	pause_exit_button = _add_pause_button(pause_main, "Сохранить и выйти", _on_exit_requested)
	pause_slots = VBoxContainer.new()
	pause_slots.add_theme_constant_override("separation", 10)
	pause_slots.hide()
	column.add_child(pause_slots)
	pause_status = Label.new()
	pause_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pause_status.modulate = Color("d9bd72")
	column.add_child(pause_status)
	pause_overlay.resized.connect(_layout_pause_panel)
	pause_panel.minimum_size_changed.connect(_layout_pause_panel, CONNECT_DEFERRED)
	_layout_pause_panel()

func _layout_pause_panel() -> void:
	var room := (pause_overlay.size - Vector2(28, 28)).max(Vector2.ZERO)
	var card := Vector2(minf(460.0, room.x), minf(610.0, room.y))
	pause_panel.size = card
	pause_panel.position = (pause_overlay.size - card) * 0.5

func _add_pause_button(container: VBoxContainer, title: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size.y = 46
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.pressed.connect(action)
	container.add_child(button)
	return button

func _set_pause_focus(container: VBoxContainer) -> void:
	var focus_order: Array[Button] = []
	for control: Node in container.get_children():
		if control is Button and control.visible and not control.disabled:
			focus_order.append(control)
	for index in range(focus_order.size()):
		var button := focus_order[index]
		var previous := button.get_path_to(focus_order[posmod(index - 1, focus_order.size())])
		var next := button.get_path_to(focus_order[(index + 1) % focus_order.size()])
		button.focus_previous = previous
		button.focus_neighbor_top = previous
		button.focus_next = next
		button.focus_neighbor_bottom = next
		button.focus_neighbor_left = NodePath(".")
		button.focus_neighbor_right = NodePath(".")
	if not focus_order.is_empty():
		focus_order[0].grab_focus()

func _toggle_pause_menu() -> void:
	if pause_overlay.visible:
		_hide_pause_menu()
	else:
		_show_pause_menu()

func _show_pause_menu() -> void:
	_refresh_fullscreen_caption()
	pause_previous_focus = get_viewport().gui_get_focus_owner()
	if intro_overlay.visible:
		intro_overlay.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	pause_overlay.visible = true
	_show_pause_main()

func _show_pause_main() -> void:
	confirm_load_campaign = 0
	pause_slots.hide()
	pause_main.show()
	var library := _list_campaign_records() if startup_menu else {}
	var latest := _latest_campaign_record(library)
	var first_start := startup_menu and library.is_empty()
	pause_backdrop.visible = startup_menu
	pause_shade.color = Color(0.01, 0.02, 0.018, 0.38 if startup_menu else 0.88)
	pause_title.text = "Цена власти" if startup_menu else "Игровое меню"
	pause_title.add_theme_font_size_override("font_size", 44 if startup_menu else 30)
	if first_start:
		pause_hint.text = "1248 год. Тяжело больной князь зовёт наследника. У него к вам последняя просьба."
	elif startup_menu:
		pause_hint.text = "Записи требуют проверки. Откройте список сохранений." if latest.is_empty() else _resume_caption(latest)
	else:
		pause_hint.text = "Кампания %d · %s" % [campaign_id, _campaign_date(state)]
	pause_resume_button.text = "Продолжить кампанию" if startup_menu else "Продолжить"
	pause_resume_button.visible = not startup_menu or not latest.is_empty()
	pause_load_button.visible = not first_start
	pause_save_button.visible = not startup_menu and not intro_overlay.visible
	pause_new_button.show()
	pause_new_button.text = "Начать кампанию" if first_start else "Новая кампания"
	pause_exit_button.text = "Выйти из игры" if startup_menu or intro_overlay.visible else "Сохранить и выйти"
	pause_status.text = ""
	if startup_menu:
		_style_hud_action(pause_new_button if latest.is_empty() else pause_resume_button)
	else:
		for variant: String in ["normal", "hover", "pressed"]:
			pause_resume_button.remove_theme_stylebox_override(variant)
			pause_new_button.remove_theme_stylebox_override(variant)
		for variant: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			pause_resume_button.remove_theme_color_override(variant)
			pause_new_button.remove_theme_color_override(variant)
	_set_pause_focus(pause_main)
	pause_scroll.set_deferred("scroll_vertical", 0)

func _hide_pause_menu() -> void:
	pause_overlay.visible = false
	intro_overlay.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	if is_instance_valid(pause_previous_focus) and pause_previous_focus.is_visible_in_tree():
		pause_previous_focus.grab_focus()
	elif intro_overlay.visible:
		intro_overlay.next_button.grab_focus()
	pause_previous_focus = null

func _resume_from_menu() -> void:
	if startup_menu:
		_pause_load()
	else:
		_hide_pause_menu()

func _start_from_menu() -> void:
	_play_ui_sound("click")
	if startup_menu:
		_start_new_campaign()
		return
	var description := "Новая кампания получит отдельные сохранения. К прежней можно вернуться из меню загрузки."
	if _has_unsaved_progress():
		description = "Новая кампания получит отдельные сохранения. Запишите текущие решения через меню, если хотите к ним вернуться."
	_show_pause_subpage("Начать новую кампанию?", description)
	_add_pause_button(pause_slots, "Начать новую кампанию", _start_new_campaign)
	_cancelable_pause_page()

func _show_pause_subpage(title: String, description: String) -> void:
	if not pause_overlay.visible:
		_show_pause_menu()
	pause_main.hide()
	pause_slots.show()
	confirm_load_campaign = 0
	pause_title.text = title
	pause_title.add_theme_font_size_override("font_size", 28)
	pause_hint.text = description
	pause_status.text = ""
	for child in pause_slots.get_children():
		pause_slots.remove_child(child)
		child.queue_free()
	pause_scroll.set_deferred("scroll_vertical", 0)

func _cancelable_pause_page() -> void:
	var back := _add_pause_button(pause_slots, "В меню", _show_pause_main)
	_set_pause_focus(pause_slots)
	back.grab_focus()

func _active_campaign_paths() -> Dictionary:
	return CampaignSaveService.campaign_paths(save_path, autosave_path, campaign_id)

func _campaign_records(id: int) -> Array[Dictionary]:
	var paths := CampaignSaveService.campaign_paths(save_path, autosave_path, id)
	var records: Array[Dictionary] = []
	for kind: String in ["manual", "auto"]:
		var record := CampaignSaveService.get_record(paths[kind])
		record["campaign"] = id
		record["automatic"] = kind == "auto"
		records.append(record)
	return records

func _list_campaign_records() -> Dictionary:
	var library := {}
	for id: int in CampaignSaveService.campaign_ids(save_path, autosave_path):
		library[id] = _campaign_records(id)
	return library

func _latest_campaign_record(library: Dictionary) -> Dictionary:
	var latest := {}
	for records: Array in library.values():
		for record: Dictionary in records:
			if record.get("state") != null and (latest.is_empty() or record["timestamp"] > latest["timestamp"]):
				latest = record
	return latest

func _resume_caption(record: Dictionary) -> String:
	var date := "Кампания %d · %s" % [record["campaign"], _campaign_date(record["state"])]
	return date + "\nПродолжение с запасной копии" if record["recovered"] else date

func _show_load_slots(preferred_campaign: int = 0) -> void:
	var library := _list_campaign_records()
	var selected := preferred_campaign if preferred_campaign > 0 else campaign_id
	if not library.has(selected) or (startup_menu and preferred_campaign == 0):
		var latest := _latest_campaign_record(library)
		if not latest.is_empty():
			selected = int(latest["campaign"])
		elif not library.is_empty():
			selected = int(library.keys()[0])
	if library.is_empty():
		library[selected] = _campaign_records(selected)
	_render_load_slots(library, selected)

func _render_load_slots(library: Dictionary, selected: int) -> void:
	const HINT := "Выберите запись, с которой хотите продолжить."
	_show_pause_subpage("Загрузить кампанию", HINT if library.size() > 1 else "Кампания %d\n%s" % [selected, HINT])
	if library.size() > 1:
		var picker := OptionButton.new()
		picker.name = "SaveCampaignPicker"
		picker.custom_minimum_size.y = 42
		picker.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for id: int in library:
			var caption := "Кампания %d" % id
			if not startup_menu and id == campaign_id:
				caption += " · текущая"
			picker.add_item(caption, id)
		picker.select(picker.get_item_index(selected))
		picker.item_selected.connect(func(index: int): _render_load_slots(library, picker.get_item_id(index)))
		pause_slots.add_child(picker)
	var records: Array[Dictionary] = library[selected]
	var latest := _latest_campaign_record({selected: records})
	for record: Dictionary in [records[1], records[0]]:
		var automatic: bool = record["automatic"]
		var caption := "Автосохранение" if automatic else "Ручное сохранение"
		var saved: WorldState = record.get("state")
		if saved == null:
			caption += "\nЗапись не читается" if record["exists"] else "\nНет записи"
		else:
			caption += "\n"
			if record["recovered"]:
				caption += "Запасная копия · "
			caption += _campaign_date(saved)
			if record["path"] == latest.get("path"):
				caption += " · последнее"
		var button := _add_pause_button(pause_slots, caption, _pause_load.bind(record["path"], selected))
		button.name = "SaveRecordAuto" if automatic else "SaveRecordManual"
		button.disabled = saved == null
	_add_pause_button(pause_slots, "В меню", _show_pause_main)
	_set_pause_focus(pause_slots)

func _pause_load(path: String = "", id: int = 0) -> void:
	if path.is_empty():
		_complete_pause_load(path, id)
		return
	var record := CampaignSaveService.get_record(path)
	if record.get("state") == null:
		pause_status.text = "Запись не читается. Выберите другое сохранение."
		return
	id = campaign_id if id <= 0 else id
	var latest := _latest_campaign_record({id: _campaign_records(id)})
	var older := int(record["timestamp"]) < int(latest.get("timestamp", 0))
	var unsaved := _has_unsaved_progress()
	if not older and not unsaved:
		_complete_pause_load(path, id)
		return
	var description := "Вы выбрали более раннюю запись кампании %d." % id if older else ""
	if unsaved:
		description += " " if older else ""
		description += "При переходе несохранённые решения текущей кампании будут потеряны."
	if older:
		description += " Отдельная кампания оставит прежние записи на месте."
	_show_pause_subpage("Загрузить эту запись?", description)
	confirm_load_campaign = id
	if older:
		_add_pause_button(pause_slots, "Открыть как отдельную кампанию", _complete_pause_load.bind(path, id, true)).name = "SaveForkCampaign"
	var caption := "Загрузить без сохранения" if unsaved else "Загрузить запись"
	_add_pause_button(pause_slots, caption, _complete_pause_load.bind(path, id)).name = "SaveConfirmLoad"
	var cancel := _add_pause_button(pause_slots, "К сохранениям", _show_load_slots.bind(id))
	cancel.name = "SaveCancelLoad"
	_set_pause_focus(pause_slots)
	cancel.grab_focus()

func _complete_pause_load(path: String, id: int, fork: bool = false) -> void:
	if _on_load(path, id, fork):
		pause_previous_focus = null
		_hide_pause_menu()

func _show_campaign_help() -> void:
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	campaign_help.open()

func _close_campaign_help() -> void:
	if not campaign_help.visible:
		return
	campaign_help.hide()
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	help_button.grab_focus()

func _toggle_fullscreen() -> void:
	var window := get_window()
	window.mode = Window.MODE_WINDOWED if window.mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN] else Window.MODE_FULLSCREEN
	_refresh_fullscreen_caption()

func _refresh_fullscreen_caption() -> void:
	if not is_instance_valid(pause_fullscreen_button):
		return
	var fullscreen := get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]
	pause_fullscreen_button.text = "Оконный режим" if fullscreen else "На весь экран"

func _show_intro() -> void:
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	intro_overlay.restart()

func _intro_next() -> void:
	intro_overlay.advance()

func _meet_in_prologue(person_id: String) -> void:
	state.facts["prologue_met_%s" % person_id] = true

func _finish_intro() -> void:
	state.guide.intro_seen = true
	state.guide.prologue_seen = true
	if intro_overlay.saw_bridge_account:
		state.facts["father_warned_of_traitor"] = true
	intro_overlay.visible = false
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	if state.opening_decision.status != OpeningDecision.Status.RESOLVED:
		_open_secretary()
		return
	if _resume_opening_burial():
		return
	_refresh_ui("Перед вами карта Ардена, столицы княжества.")
	if guide_button.is_visible_in_tree():
		guide_button.grab_focus()
	else:
		cases_button.grab_focus()

func _create_building_panel(layer: CanvasLayer) -> void:
	building_panel = PanelContainer.new()
	building_panel.visible = false
	building_panel.add_theme_stylebox_override("panel", _panel_style())
	building_panel.z_index = 70
	layer.add_child(building_panel)

	var panel_margin := MarginContainer.new()
	panel_margin.add_theme_constant_override("margin_left", 22)
	panel_margin.add_theme_constant_override("margin_top", 20)
	panel_margin.add_theme_constant_override("margin_right", 22)
	panel_margin.add_theme_constant_override("margin_bottom", 20)
	building_panel.add_child(panel_margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 9)
	panel_margin.add_child(column)

	var top_row := HBoxContainer.new()
	column.add_child(top_row)
	building_context = Label.new()
	building_context.text = "ГОРОДСКОЙ ОБЪЕКТ"
	building_context.modulate = Color("d9bd72")
	building_context.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	building_context.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(building_context)
	building_close_button = Button.new()
	building_close_button.pressed.connect(_close_building_panel)
	top_row.add_child(building_close_button)
	battle_primary_button = Button.new()
	battle_primary_button.visible = false
	battle_primary_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_primary_button.custom_minimum_size.y = 44
	_style_hud_action(battle_primary_button)
	battle_primary_button.add_theme_color_override("font_disabled_color", Color("bfc7ba"))
	battle_primary_button.pressed.connect(_use_battle_primary_action)
	column.add_child(battle_primary_button)
	battle_order_status = Label.new()
	battle_order_status.name = "BattleOrderStatus"
	battle_order_status.visible = false
	battle_order_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(battle_order_status)
	building_scroll = ScrollContainer.new()
	building_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	building_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	building_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE
	building_scroll.follow_focus = true
	column.add_child(building_scroll)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 9)
	building_scroll.add_child(details)
	building_picture = TextureRect.new()
	building_picture.custom_minimum_size = Vector2(0, 170)
	building_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	building_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	building_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.add_child(building_picture)
	building_title = Label.new()
	building_title.add_theme_font_size_override("font_size", 25)
	building_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(building_title)
	building_status = Label.new()
	building_status.modulate = Color("d9bd72")
	building_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(building_status)
	building_description = Label.new()
	building_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	building_description.custom_minimum_size = Vector2(0, 54)
	details.add_child(building_description)
	building_actions = VBoxContainer.new()
	building_actions.add_theme_constant_override("separation", 7)
	building_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_child(building_actions)
	get_viewport().size_changed.connect(_layout_building_panel)
	# Wrapped text can briefly report its height before the panel width has been assigned.
	building_panel.minimum_size_changed.connect(_layout_building_panel, CONNECT_DEFERRED)
	_layout_building_panel()

func _layout_building_panel() -> void:
	var viewport_rect := get_viewport().get_visible_rect()
	var panel_size := Vector2(minf(460, viewport_rect.size.x - 56), minf(650, viewport_rect.size.y - 32))
	var show_battle := battle_view != null and battle_view.visible
	if show_battle:
		panel_size.x = minf(panel_size.x, viewport_rect.size.x * 0.42)
		panel_size.y = viewport_rect.size.y - 36.0
	building_picture.custom_minimum_size.y = minf(170, panel_size.y * 0.26)
	building_panel.size = panel_size
	building_panel.position = viewport_rect.position + Vector2(viewport_rect.size.x - panel_size.x - 28, (viewport_rect.size.y - panel_size.y) * 0.5)
	building_panel.pivot_offset = panel_size * 0.5
	if show_battle:
		var vertical_margin := (viewport_rect.size.y - panel_size.y) * 0.5
		battle_view.offset_left = 28
		battle_view.offset_right = -panel_size.x - 44
		battle_view.offset_top = vertical_margin
		battle_view.offset_bottom = -vertical_margin

func _create_secretary_panel(layer: CanvasLayer) -> void:
	secretary_panel = PanelContainer.new()
	secretary_panel.visible = false
	secretary_panel.set_anchors_preset(Control.PRESET_CENTER)
	secretary_panel.position = Vector2(-430, -350)
	secretary_panel.size = Vector2(860, 700)
	secretary_panel.add_theme_stylebox_override("panel", _panel_style())
	secretary_panel.z_index = 70
	layer.add_child(secretary_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_bottom", 24)
	secretary_panel.add_child(margin)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var top := HBoxContainer.new()
	root.add_child(top)
	var heading := Label.new()
	secretary_section_label = heading
	heading.text = "КАНЦЕЛЯРИЯ"
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color("d9bd72"))
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(heading)
	chapter_archive_menu = MenuButton.new()
	chapter_archive_menu.name = "ChapterArchiveMenu"
	chapter_archive_menu.text = "Летопись"
	chapter_archive_menu.tooltip_text = "Открыть текущий или уже пройденный месяц"
	chapter_archive_menu.get_popup().index_pressed.connect(_open_archived_chapter)
	chapter_archive_menu.hide()
	top.add_child(chapter_archive_menu)
	secretary_close_button = Button.new()
	secretary_close_button.text = "Вернуться к карте"
	secretary_close_button.pressed.connect(_close_secretary)
	top.add_child(secretary_close_button)

	secretary_title = Label.new()
	secretary_title.text = "Похороны князя и просьба об открытии амбаров"
	secretary_title.add_theme_font_size_override("font_size", 27)
	secretary_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(secretary_title)
	secretary_introduction = Label.new()
	secretary_introduction.text = "Два срочных решения требуют вашей печати."
	secretary_introduction.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	secretary_introduction.modulate = Color("b9c2b3")
	root.add_child(secretary_introduction)

	secretary_scroll = ScrollContainer.new()
	secretary_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	secretary_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	secretary_scroll.follow_focus = true
	root.add_child(secretary_scroll)
	secretary_case_body = VBoxContainer.new()
	secretary_case_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	secretary_case_body.add_theme_constant_override("separation", 12)
	secretary_scroll.add_child(secretary_case_body)

	resolve_opening_button = Button.new()
	resolve_opening_button.text = "Скрепить решение печатью"
	resolve_opening_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	resolve_opening_button.custom_minimum_size = Vector2(0, 48)
	resolve_opening_button.pressed.connect(_resolve_opening_decision)
	root.add_child(resolve_opening_button)

	chapter_advance_button = Button.new()
	chapter_advance_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chapter_advance_button.custom_minimum_size.y = 48
	chapter_advance_button.pressed.connect(_advance_from_chapter_footer)
	chapter_advance_button.hide()
	root.add_child(chapter_advance_button)
	reserve_plan_seal = Button.new()
	reserve_plan_seal.name = "ReservePlanSeal"
	reserve_plan_seal.text = "Скрепить раскладку печатью"
	reserve_plan_seal.custom_minimum_size.y = 48
	reserve_plan_seal.pressed.connect(_seal_reserve_plan)
	reserve_plan_seal.hide()
	root.add_child(reserve_plan_seal)

func _open_secretary() -> void:
	_play_ui_sound("click")
	_close_period_report()
	building_panel.visible = false
	_hide_battle_view()
	illustrated_map.visible = true
	illustrated_map.hold_view()
	secretary_panel.visible = true
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	secretary_close_button.grab_focus()
	modal_shade.visible = true
	selected_story_record.clear()
	agenda_section = ""
	var decision := state.opening_decision
	opening_step = 0 if not OpeningDecision.FUNERAL_PLANS.has(decision.funeral_plan) else (1 if not OpeningDecision.GRAIN_RESPONSES.has(decision.grain_response) else 2)
	secretary_page = "agenda"
	var latest_month := _latest_month_page(state)
	if not latest_month.is_empty():
		secretary_page = latest_month + "_chapter"
	elif JANUARY_CHAPTER.is_started(state):
		secretary_page = "january_chapter"
	elif DECEMBER_CHAPTER.is_started(state):
		secretary_page = "december_chapter"
	elif NOVEMBER_CHAPTER.is_started(state):
		secretary_page = "november_chapter"
	elif OCTOBER_CHAPTER.is_started(state):
		secretary_page = "october_chapter"
	elif state.campaign_outcome.generated:
		secretary_page = "epilogue"
	dossier_return_page = "agenda"
	_reveal_panel(secretary_panel)
	_refresh_secretary_case()
	secretary_scroll.set_deferred("scroll_vertical", 0)

func _close_secretary() -> void:
	var was_open := secretary_panel.visible
	secretary_panel.visible = false
	modal_shade.visible = building_panel.visible
	if was_open:
		interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
		cases_button.grab_focus()

func _refresh_secretary_case() -> void:
	secretary_section_label.text = "КАНЦЕЛЯРИЯ"
	chapter_advance_button.hide()
	reserve_plan_seal.hide()
	reserve_plan_rows.clear()
	reserve_plan_measures.clear()
	_refresh_chapter_archive()
	for child in secretary_case_body.get_children():
		secretary_case_body.remove_child(child)
		child.queue_free()
	var month := secretary_page.get_slice("_", 0)
	if MONTH_CHAPTER_PAGES.has(month):
		var section := secretary_page.get_slice("_", 1)
		if section == "chapter":
			_add_month_chapter(month)
			return
		if section == "case":
			_add_month_chapter_case(month)
			return
	match secretary_page:
		"october1249_reserve_plan":
			_add_reserve_plan()
			return
		"dossier":
			_add_seal_dossier()
			return
		"political_brief":
			_add_political_brief()
			return
		"epilogue":
			_add_campaign_outcome()
			return
		"autumn_council":
			_add_autumn_council()
			return
		"autumn_case":
			_add_autumn_case()
			return
		"october_chapter":
			_add_october_chapter()
			return
		"october_case":
			_add_october_case()
			return
		"november_chapter":
			_add_november_chapter()
			return
		"november_case":
			_add_november_case()
			return
		"december_chapter":
			_add_december_chapter()
			return
		"december_case":
			_add_december_case()
			return
		"january_chapter":
			_add_january_chapter()
			return
		"january_case":
			_add_january_case()
			return
		"miller_claim":
			_add_millers_claim()
			return
		"obligations":
			_add_chapter_obligations()
			return
		"finish_review":
			_add_chapter_review()
			return
		"closing_case":
			_add_closing_case()
			return
		"hearing":
			_add_council_hearing()
			return
		"night_review":
			_add_night_review()
			return
		"winter_search":
			_add_winter_search()
			return
		"opening_receipt":
			_add_opening_receipt()
			return
		"opening_conversation":
			_add_opening_conversation()
			return
	_add_selected_story_result()
	if state.campaign_outcome.generated:
		_add_secretary_page_link("Читать итог первой главы", "epilogue")
	var decision := state.opening_decision
	if decision.status == OpeningDecision.Status.RESOLVED:
		var available_count := _secretary_story_events().size()
		secretary_title.text = "Дела княжеской канцелярии"
		var miller_claim_pending := not MILLERS_CLAIM.terms(state).is_empty()
		if miller_claim_pending:
			available_count += 1
		secretary_introduction.text = "Новых дел: %d. Первым показано ближайшее; остальные можно открыть ниже." % available_count if available_count > 0 else "На этот период новых распоряжений нет."
		if state.army.status in [ArmyState.BattleStatus.DEPLOYMENT, ArmyState.BattleStatus.FIGHTING]:
			var battle_route := Button.new()
			battle_route.text = "К полю боя"
			battle_route.custom_minimum_size.y = 44
			battle_route.pressed.connect(_open_active_battle)
			secretary_case_body.add_child(battle_route)
		if not state.campaign_outcome.generated:
			var winter := WINTER_CONVOY.tracking(state)
			if winter.get("stage") == "search":
				_add_secretary_button("Разыскать Самуила", _show_winter_search)
			elif winter.get("stage") == "audience":
				_add_secretary_button("К Самуилу в храм", _visit_samuil)
			elif winter.get("stage") == "waiting":
				_add_secretary_button("Проверить дату встречи", _show_winter_search)
			if state.can_govern() and WITNESS_HOUSEHOLD.ruta_present(state):
				_add_secretary_button("К Руте в храм", _visit_ruta)
			_add_available_story_events()
			if miller_claim_pending:
				_add_secretary_button(MILLERS_CLAIM.TITLE, _open_millers_claim)
			if selected_story_record.get("event_id") != "night_of_second_seal":
				_add_night_review_link()
			_add_council_hearing_link()
			var followup_available := state.opening_followup.status == OpeningFollowup.Status.AVAILABLE
			var first_conversation := followup_available and state.calendar.cycle == 1
			if first_conversation:
				secretary_introduction.text = "Марек унёс распоряжения. У вашей семьи остался вопрос к вам."
				_add_opening_followup()
			if (followup_available and not first_conversation) or not state.opening_followup.family_debt_terms(state).is_empty() or not FAMILY_CORRESPONDENCE.terms(state).is_empty():
				_add_agenda_toggle("family", "Семейные дела")
				if agenda_section == "family":
					if not first_conversation:
						_add_opening_followup()
					_add_family_debt()
					_add_family_letter()
			var contacts: Array[Dictionary] = state.conversations.pending_story_topics(state)
			var event_id := str(selected_story_record.get("event_id", ""))
			contacts = contacts.filter(func(contact: Dictionary) -> bool: return not _topic_follows_event(contact, event_id))
			if not contacts.is_empty():
				_add_agenda_toggle("contacts", "Разговоры · %d" % contacts.size())
				if agenda_section == "contacts":
					_add_pending_story_topics(contacts)
		var unread := state.story_timeline.unread_reports().size()
		if unread > 0:
			_add_agenda_toggle("reports", "Новые донесения · %d" % unread)
			if agenda_section == "reports":
				_add_unread_reports()
		if not SEAL_CASE_FILE.entries(state).is_empty():
			var file := Button.new()
			file.text = "Материалы дела о печати"
			file.pressed.connect(_set_seal_dossier.bind(true))
			secretary_case_body.add_child(file)
		if state.calendar.cycle > 1:
			_add_secretary_button("Позиции в Ардене", _open_political_brief)
		_add_agenda_toggle("history", "Летопись и прочитанные донесения")
		if agenda_section == "history":
			_add_story_history()
			_add_read_reports()
		resolve_opening_button.visible = false
		return
	_add_opening_visit(decision)

func _add_opening_visit(decision: OpeningDecision) -> void:
	secretary_title.text = "Первые решения нового князя"
	var step_titles := ["Похороны", "Помощь деревням", "Оплата и подпись"]
	secretary_introduction.text = "Шаг %d из 3 · %s" % [opening_step + 1, step_titles[opening_step]]
	resolve_opening_button.text = "Скрепить решение печатью"
	match opening_step:
		0:
			_add_secretary_text("Теперь, когда ваш отец умер, вам нужно распорядиться о похоронах. Марек, ваш секретарь, ждёт у двери. «Государь, кого звать на службу? Если хотите увидеть старост из областей, я пошлю за ними сегодня. За один день до нас они не доберутся».")
			_add_choice_section(OpeningDecision.FUNERAL_PLANS, decision.funeral_plan, _choose_funeral)
		1:
			_add_opening_grain_request()
			_add_choice_section(OpeningDecision.GRAIN_RESPONSES, decision.grain_response, _choose_grain)
		2:
			_add_opening_payment(decision)
	if opening_step > 0:
		_add_secretary_button("← Назад к предыдущему шагу", _set_opening_step.bind(opening_step - 1))
	if opening_step < 2:
		var selected := decision.funeral_plan if opening_step == 0 else decision.grain_response
		if not selected.is_empty():
			_add_secretary_button("Продолжить с выбранным решением →", _set_opening_step.bind(opening_step + 1))
	resolve_opening_button.visible = opening_step == 2
	resolve_opening_button.disabled = not decision.can_resolve(state)

func _add_opening_payment(decision: OpeningDecision) -> void:
	var funeral: Dictionary = OpeningDecision.FUNERAL_PLANS[decision.funeral_plan]
	var aid: Dictionary = OpeningDecision.GRAIN_RESPONSES[decision.grain_response]
	var funeral_cost := RESOURCE_PRICE.caption({"gold": funeral["cost"]})
	var aid_cost := RESOURCE_PRICE.caption({"gold": aid["gold"], "grain": aid["grain"]})
	_add_secretary_text("%s · %s\n%s · %s" % [funeral["title"], funeral_cost, aid["title"], "без расходов" if aid_cost.is_empty() else aid_cost])
	var total := {"gold": decision.required_gold(), "grain": decision.required_grain()}
	_add_secretary_text("Всего · %s" % RESOURCE_PRICE.caption(total), Color("d9bd72"))
	var grain_source := " Зерно выдадут из княжеского амбара." if decision.required_grain() > 0 else ""
	_add_secretary_text("Выберите, откуда взять монеты на оба распоряжения. Расход спишется после подписи." + grain_source)
	for source: String in ["state", "family"]:
		var funds := state.state_treasury if source == "state" else state.family_treasury
		var title := "Государственная казна" if source == "state" else "Личные средства семьи"
		var balance := RESOURCE_PRICE.caption({"gold": funds}) if funds > 0 else "0 монет"
		var missing := RESOURCE_PRICE.shortfall({"gold": decision.required_gold()}, {"gold": funds})
		var caption := "%s · %s" % [title, balance]
		if decision.funding_source == source:
			caption += " · выбрано"
		if not missing.is_empty():
			caption += "\n" + missing
		var button := _add_secretary_button(caption, _choose_funding.bind(source))
		button.toggle_mode = true
		button.set_pressed_no_signal(decision.funding_source == source)
		button.disabled = not missing.is_empty()
	var chosen_funds := state.state_treasury if decision.funding_source == "state" else state.family_treasury
	var reason := RESOURCE_PRICE.shortfall(total, {"gold": chosen_funds, "grain": state.resources.get("grain", 0)})
	if not state.can_govern():
		reason = "Князю нужно восстановиться."
	if not reason.is_empty():
		_add_secretary_text(reason, Color("e8b190"))

func _add_opening_grain_request() -> void:
	_add_secretary_text("Ваша сестра Лада привела Гаврилу, старосту из Долинной области. «Зимой нам обещали зерно, а телеги так и не пришли. В ближних деревнях ещё делятся мукой. В дальних уже нечего молоть. Мне завтра домой. Вы пришлёте зерно сейчас?»")
	_add_secretary_text("Смотрительница амбаров Марта может отправить новое зерно. Пропавший зимний обоз — отдельное дело.")
	const ASK := "Спросить Гаврилу о зимнем обозе"
	var question := Button.new()
	question.text = ASK
	question.toggle_mode = true
	question.alignment = HORIZONTAL_ALIGNMENT_LEFT
	question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	question.custom_minimum_size.y = 44
	secretary_case_body.add_child(question)
	var answer := "«В книге у двора записано, что телеги проехали по мосту во вторник. Я ждал их с двумя соседями до темноты. Ни одной не видели. Плотники ещё накануне сняли доски с проезда. Телегу по такому мосту не проведёшь»."
	if state.facts.get("father_warned_of_traitor", false):
		answer += " Лада просит оставить у Марека письмо плотников, которое вам показал отец."
	else:
		answer += " Марек просит Гаврилу назвать соседей и принести письмо плотников."
	var reply := _add_secretary_text(answer, Color("d9bd72"))
	reply.name = "OpeningGrainQuestionReply"
	reply.hide()
	question.toggled.connect(func(expanded: bool):
		reply.visible = expanded
		question.text = "Свернуть ответ Гаврилы" if expanded else ASK
	)

func _set_opening_step(step: int) -> void:
	opening_step = step
	secretary_close_button.grab_focus()
	_refresh_secretary_case()
	_refresh_map_guidance()
	secretary_scroll.set_deferred("scroll_vertical", 0)


func _add_unread_reports() -> void:
	var reports := state.story_timeline.unread_reports()
	if reports.is_empty():
		return
	var heading := Label.new()
	heading.text = "ПОСЛЕДСТВИЯ · %d" % reports.size()
	heading.modulate = Color("e0a96b")
	secretary_case_body.add_child(heading)
	for report: Dictionary in reports:
		var title := Label.new()
		title.text = str(report.get("title", "Новый отчёт"))
		title.add_theme_font_size_override("font_size", 19)
		secretary_case_body.add_child(title)
		var body := Label.new()
		body.text = str(report.get("text", ""))
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		secretary_case_body.add_child(body)
	var read := Button.new()
	read.text = "Отметить отчёты прочитанными"
	read.pressed.connect(func():
		state.story_timeline.mark_reports_read()
		_refresh_secretary_case()
	)
	secretary_case_body.add_child(read)
	secretary_case_body.add_child(HSeparator.new())

func _add_opening_followup() -> void:
	var followup := state.opening_followup
	if followup.status != OpeningFollowup.Status.AVAILABLE:
		return
	var actor: CharacterState = state.characters[followup.actor_id]
	var dialogue_body := secretary_case_body
	if secretary_page == "opening_conversation":
		dialogue_body = _add_family_portrait(followup.actor_id, actor)
	else:
		dialogue_body.add_child(HSeparator.new())
		var heading := _add_secretary_text("%s · %s" % [followup.title, actor.display_name])
		heading.add_theme_font_size_override("font_size", 20)
	var speech := Label.new()
	speech.text = followup.contextual_spoken_text(state)
	speech.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	speech.add_theme_font_size_override("font_size", 18)
	dialogue_body.add_child(speech)
	for response_id: String in followup.response_ids:
		_add_secretary_button(followup.response_title(response_id), _choose_opening_followup.bind(response_id))

func _add_family_portrait(person_id: String, actor: CharacterState) -> VBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	secretary_case_body.add_child(row)
	var portrait := CharacterActor.new()
	portrait.name = "FamilyPortrait"
	portrait.configure(person_id, actor.display_name, "", false)
	portrait.set_speaking(true)
	portrait.custom_minimum_size = Vector2(154, 154)
	portrait.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(portrait)
	var speech := VBoxContainer.new()
	speech.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(speech)
	return speech

func _open_opening_conversation() -> void:
	if not secretary_panel.visible:
		_open_secretary()
	_set_secretary_page("opening_conversation")

func _add_opening_conversation() -> void:
	var followup := state.opening_followup
	var actor := state.characters[followup.actor_id] as CharacterState
	secretary_section_label.text = "СЕМЕЙНЫЕ ПОКОИ"
	secretary_title.text = followup.title
	secretary_introduction.text = "%s · %s" % [actor.display_name, "ваша жена" if followup.actor_id == "spouse" else "ваша сестра"]
	resolve_opening_button.hide()
	match followup.status:
		OpeningFollowup.Status.AVAILABLE:
			_add_opening_followup()
			_add_secretary_button("Отложить разговор", _close_secretary)
		OpeningFollowup.Status.RESOLVED:
			var speech := _add_family_portrait(followup.actor_id, actor)
			var received := Label.new()
			received.name = "StoryResult"
			received.text = followup.closing_text
			received.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			received.add_theme_font_size_override("font_size", 18)
			speech.add_child(received)
			_add_secretary_button("К карте Ардена", _leave_first_decisions)

func _choose_opening_followup(response_id: String) -> void:
	if state.opening_followup.choose(state, response_id):
		if secretary_page == "opening_conversation":
			_autosave_with_notice("Разговор завершён.")
			_set_secretary_page("opening_conversation")
			return
		_show_story_record({"title": state.opening_followup.title, "outcome": state.opening_followup.closing_text})
		_autosave_with_notice("Разговор завершён.")

func _secretary_story_events() -> Array[String]:
	var available := state.story_timeline.available_events(state.calendar.cycle)
	available.erase(WINTER_CONVOY.WITNESS_EVENT)
	return available

func _add_available_story_events() -> void:
	var available := _secretary_story_events()
	if available.is_empty():
		return
	if selected_story_record.get("fresh", false):
		_add_secretary_button("Открыть следующее дело →", _resume_secretary_agenda)
		return
	var divider := HSeparator.new()
	secretary_case_body.add_child(divider)
	var agenda_heading := Label.new()
	agenda_heading.text = "Ближайшее дело"
	agenda_heading.modulate = Color("d9bd72")
	secretary_case_body.add_child(agenda_heading)
	available.sort_custom(func(a: String, b: String) -> bool:
		var left := state.story_timeline.deadline_cycle(a)
		var right := state.story_timeline.deadline_cycle(b)
		return left < right if left != right else state.story_timeline.opening_cycle(a) < state.story_timeline.opening_cycle(b))
	_add_story_event_card(available[0])
	if available.size() == 1:
		return
	_add_agenda_toggle("other", "Другие дела · %d" % (available.size() - 1))
	if agenda_section == "other":
		for event_id: String in available.slice(1):
			var event := state.story_timeline.contextual_definition(state, event_id)
			var entry := {"kind": "event", "title": event["title"], "target": event_id}
			_add_secretary_button(str(entry["title"]), _open_closing_case.bind(entry, "agenda"))

func _resume_secretary_agenda() -> void:
	selected_story_record.clear()
	_set_secretary_page("agenda")

func _add_agenda_toggle(section: String, caption: String) -> void:
	var button := _add_secretary_button(("▾  " if agenda_section == section else "▸  ") + caption, _toggle_agenda_section.bind(section))
	button.name = "Agenda_" + section

func _toggle_agenda_section(section: String) -> void:
	agenda_section = "" if agenda_section == section else section
	_refresh_secretary_case()
	var button := secretary_case_body.get_node_or_null("Agenda_" + section) as Button
	if button != null:
		button.grab_focus()

func _add_story_event_card(event_id: String) -> void:
	var event := state.story_timeline.contextual_definition(state, event_id)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _card_style())
	secretary_case_body.add_child(card)
	var card_margin := MarginContainer.new()
	card_margin.add_theme_constant_override("margin_left", 16)
	card_margin.add_theme_constant_override("margin_top", 12)
	card_margin.add_theme_constant_override("margin_right", 16)
	card_margin.add_theme_constant_override("margin_bottom", 14)
	card.add_child(card_margin)
	var card_content := VBoxContainer.new()
	card_content.add_theme_constant_override("separation", 8)
	card_margin.add_child(card_content)
	var event_title := Label.new()
	event_title.text = "%s · %s" % [event["title"], event["location"]]
	event_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	event_title.add_theme_font_size_override("font_size", 20)
	card_content.add_child(event_title)
	var summary := Label.new()
	summary.text = event["summary"]
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.modulate = Color("c7d0c3")
	card_content.add_child(summary)
	var last_cycle := state.story_timeline.deadline_cycle(event_id)
	if state.calendar.cycle >= last_cycle:
		var deadline := Label.new()
		deadline.text = "Последний период для ответа"
		deadline.modulate = Color("e0a96b")
		card_content.add_child(deadline)
	for choice_id: String in event["choices"]:
		var choice := Button.new()
		choice.text = str(event["choices"][choice_id])
		var cost := {
			"gold": state.story_timeline.choice_gold_cost(event_id, choice_id),
			"grain": state.story_timeline.choice_grain_cost(event_id, choice_id)
		}
		var price := RESOURCE_PRICE.caption(cost)
		if not price.is_empty():
			choice.text += " · " + price
		var reason := RESOURCE_PRICE.shortfall(cost, {"gold": state.state_treasury, "grain": state.resources.get("grain", 0)})
		if not state.can_govern():
			reason = "Князю нужно восстановиться."
		if not reason.is_empty():
			choice.text += "\n" + reason
		choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice.custom_minimum_size = Vector2(0, 40)
		choice.disabled = not state.story_timeline.can_choose(state, event_id, choice_id)
		choice.pressed.connect(_choose_story_event.bind(event_id, choice_id))
		card_content.add_child(choice)
	if POLITICAL_BRIEF.CASE_GROUPS.has(event_id):
		_add_secretary_button("Кто чего добивается →", _open_political_brief.bind(event_id))

func _add_story_history() -> void:
	var history := state.story_timeline.resolved_history(6)
	history.append_array(state.conversations.decision_history())
	var miller_claim: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	if miller_claim.has("choice"):
		history.append({"cycle": int(miller_claim["cycle"]), "title": MILLERS_CLAIM.TITLE,
			"choice": miller_claim["title"], "outcome": miller_claim["outcome"]})
	history.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["cycle"]) > int(b["cycle"]))
	var night_review: Dictionary = state.facts.get("night_order_review", {})
	if not night_review.is_empty():
		history.push_front({"cycle": int(night_review["cycle"]), "title": NIGHT_ORDERS.TITLE, "choice": night_review["choice_title"],
			"outcome": night_review["outcome"], "reactions": night_review.get("reactions", [])})
	var verdict: Dictionary = state.facts.get("council_verdict", {})
	if not verdict.is_empty():
		history.push_front({"cycle": int(verdict["cycle"]), "title": "Дело о подложных приказах", "choice": verdict["title"], "outcome": verdict["outcome"], "reactions": verdict.get("reactions", [])})
	var autumn_records: Dictionary = state.facts.get("autumn_council", {})
	var autumn_history := autumn_records.values()
	autumn_history.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("sequence", 0)) < int(b.get("sequence", 0)))
	for record: Dictionary in autumn_history:
		history.push_front({"cycle": int(record["cycle"]), "title": record["title"], "choice": record["choice_title"],
			"date": AUTUMN_COUNCIL.date_caption(int(record.get("week", 1))),
			"outcome": record["outcome"], "reactions": record.get("reactions", [])})
	for chapter: GDScript in [OCTOBER_CHAPTER, NOVEMBER_CHAPTER, DECEMBER_CHAPTER, JANUARY_CHAPTER, FEBRUARY_CHAPTER, MARCH_CHAPTER, APRIL_CHAPTER, MAY_CHAPTER]:
		var chapter_history: Array[Dictionary] = []
		for entry: Dictionary in chapter.entries(state):
			if entry.has("record"):
				chapter_history.append(entry["record"])
		chapter_history.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["sequence"]) < int(b["sequence"]))
		for record: Dictionary in chapter_history:
			history.push_front({"cycle": int(record["cycle"]), "title": record["title"], "choice": record["choice_title"],
				"date": chapter.caption_for_week(int(record["week"])),
				"outcome": record["outcome"], "reactions": record.get("reactions", [])})
	if history.size() > 6:
		history.resize(6)
	if state.opening_followup.status == OpeningFollowup.Status.RESOLVED:
		history.append({"cycle": 1, "title": state.opening_followup.title, "choice": "Личный разговор", "outcome": state.opening_followup.closing_text})
	history.append({"cycle": 1, "title": "Первые решения нового князя", "choice": "Похороны и помощь области", "outcome": _opening_result_text()})
	secretary_case_body.add_child(HSeparator.new())
	var heading := Label.new()
	heading.text = "ЛЕТОПИСЬ РЕШЕНИЙ · ПОСЛЕДНИЕ %d" % history.size()
	heading.modulate = Color("d9bd72")
	secretary_case_body.add_child(heading)
	var explanation := Label.new()
	explanation.text = "Нажмите запись, чтобы снова увидеть уже известный результат."
	explanation.modulate = Color("aebbad")
	secretary_case_body.add_child(explanation)
	for record: Dictionary in history:
		var entry := Button.new()
		var date := str(record.get("date", "Ход %d" % int(record["cycle"])))
		entry.text = "%s · %s\n%s" % [date, str(record["title"]), str(record["choice"])]
		entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.custom_minimum_size = Vector2(0, 58)
		entry.tooltip_text = str(record["outcome"])
		entry.pressed.connect(_show_story_record.bind(record))
		secretary_case_body.add_child(entry)

func _add_read_reports() -> void:
	var recent: Array[Dictionary] = []
	var reports := state.story_timeline.reports
	for index in range(reports.size() - 1, -1, -1):
		if bool(reports[index].get("read", false)):
			recent.append(reports[index])
		if recent.size() >= 6:
			break
	if recent.is_empty():
		return
	var heading := Label.new()
	heading.text = "ПРОЧИТАННЫЕ ОТЧЁТЫ"
	heading.modulate = Color("d9bd72")
	secretary_case_body.add_child(heading)
	for report: Dictionary in recent:
		var title := str(report.get("title", "Отчёт"))
		var entry := Button.new()
		entry.text = "Ход %d · %s" % [int(report.get("cycle", 0)), title]
		entry.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		entry.custom_minimum_size.y = 40
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.pressed.connect(_show_story_record.bind({"title": title, "outcome": str(report.get("text", ""))}))
		secretary_case_body.add_child(entry)

func _show_story_record(record: Dictionary) -> void:
	selected_story_record = record.duplicate()
	_refresh_secretary_case()
	secretary_scroll.set_deferred("scroll_vertical", 0)

func _add_selected_story_result() -> void:
	if selected_story_record.is_empty():
		return
	var title := Label.new()
	title.text = str(selected_story_record["title"])
	title.add_theme_font_size_override("font_size", 20)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	secretary_case_body.add_child(title)
	var result := Label.new()
	result.name = "StoryResult"
	result.text = str(selected_story_record["outcome"])
	result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	secretary_case_body.add_child(result)
	_add_political_reactions(selected_story_record.get("reactions", []))

	var event_id := str(selected_story_record.get("event_id", ""))
	if event_id == "night_of_second_seal" and selected_story_record.get("fresh", false):
		_add_night_review_link()
	if event_id == "granary_roof":
		var winter := WINTER_CONVOY.tracking(state)
		if not winter.is_empty():
			_add_secretary_button("Открыть дело о зимнем обозе", _show_winter_search)
		if winter.get("stage") == "search":
			if not (winter.get("stops", []) as Array).is_empty():
				_add_secretary_button("Искать Самуила на карте", _show_task_on_map.bind("winter"))
	var evidence := _available_record_link(event_id)
	if not evidence.is_empty():
		_add_secretary_button(evidence["caption"], _set_seal_dossier.bind(true, secretary_page, evidence["id"]))
	if event_id == "new_rule" and not COUNCIL_VERDICT.terms(state).is_empty():
		var return_page := closing_case_return if secretary_page == "closing_case" else "agenda"
		var hearing := {"kind": "hearing", "title": COUNCIL_VERDICT.TITLE}
		_add_secretary_button("К слушанию о второй печати →", _open_closing_case.bind(hearing, return_page))
	if event_id == "rural_repair" and not state.calendar.is_demo_complete() and state.story_timeline.has_autumn_grain_commitment(state):
		_add_secretary_button("К зерну для Гаврилы →", _open_granary_management)
	if not event_id.is_empty():
		for topic: Dictionary in state.conversations.pending_story_topics(state):
			if _topic_follows_event(topic, event_id):
				_add_story_contact_button(topic)

func _topic_follows_event(topic: Dictionary, event_id: String) -> bool:
	var option := str(topic.get("option_id", ""))
	return not event_id.is_empty() and not option.is_empty() and state.conversations.option(str(topic["person_id"]), option).get("requires_event") == event_id

func _add_pending_story_topics(topics: Array[Dictionary]) -> void:
	for topic: Dictionary in topics:
		_add_story_contact_button(topic)

func _add_story_contact_button(topic: Dictionary) -> void:
	var requested := str(topic.get("option_id", ""))
	if requested.is_empty():
		requested = str(topic["case_id"])
	_add_secretary_button(str(topic["label"]), _visit_story_contact.bind(str(topic["location_id"]), str(topic["person_id"]), requested))

func _add_family_debt() -> void:
	var terms := state.opening_followup.family_debt_terms(state)
	if terms.is_empty():
		return
	var title := Label.new()
	title.text = str(terms["title"])
	title.add_theme_font_size_override("font_size", 19)
	secretary_case_body.add_child(title)
	var context := Label.new()
	context.text = str(terms["context"])
	context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	secretary_case_body.add_child(context)
	for choice_id: String in terms["options"]:
		var option: Dictionary = terms["options"][choice_id]
		var button := Button.new()
		button.text = str(option["title"])
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = not option["enabled"]
		button.pressed.connect(_settle_family_debt.bind(choice_id))
		secretary_case_body.add_child(button)

func _settle_family_debt(choice_id: String) -> void:
	var outcome := state.opening_followup.settle_family_debt(state, choice_id)
	if not outcome.is_empty():
		_autosave_with_notice("Решение о семейном долге записано.")
		_show_story_record({"title": "Семейное обещание", "outcome": outcome})

func _add_family_letter() -> void:
	var terms := FAMILY_CORRESPONDENCE.terms(state)
	if terms.is_empty():
		return
	var heading := Label.new()
	heading.text = str(terms["title"])
	heading.add_theme_font_size_override("font_size", 19)
	secretary_case_body.add_child(heading)
	var context := Label.new()
	context.text = str(terms["context"])
	context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	secretary_case_body.add_child(context)
	for choice_id: String in terms["options"]:
		var choice := Button.new()
		choice.text = str(terms["options"][choice_id])
		choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choice.custom_minimum_size.y = 40
		choice.disabled = not state.can_govern()
		choice.pressed.connect(_reply_to_family_letter.bind(choice_id))
		secretary_case_body.add_child(choice)

func _reply_to_family_letter(choice_id: String) -> void:
	var letter := FAMILY_CORRESPONDENCE.terms(state)
	var response := FAMILY_CORRESPONDENCE.choose(state, choice_id)
	if response.is_empty():
		return
	_autosave_with_notice("Ответ Аделе передан через Ладу.")
	_show_story_record({"title": str(letter.get("title", "Ответ Аделе")), "outcome": response})

func _set_seal_dossier(open: bool, return_page: String = "agenda", evidence_id: String = "") -> void:
	dossier_return_page = return_page
	dossier_evidence_id = evidence_id
	_set_secretary_page("dossier" if open else return_page)

func _set_secretary_page(page: String) -> void:
	secretary_page = page
	secretary_close_button.grab_focus()
	_refresh_secretary_case()
	secretary_scroll.set_deferred("scroll_vertical", 0)

func _add_secretary_page_link(caption: String, page: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 40
	if page == "dossier":
		button.pressed.connect(_set_seal_dossier.bind(true, secretary_page))
	elif page == "obligations":
		button.pressed.connect(_open_chapter_obligations.bind(secretary_page))
	else:
		button.pressed.connect(_set_secretary_page.bind(page))
	secretary_case_body.add_child(button)

func _add_council_hearing_link() -> void:
	var terms := COUNCIL_VERDICT.terms(state)
	if terms.is_empty():
		return
	_add_secretary_page_link("Слушание о второй печати · решение до конца главы", "hearing")

func _add_night_review_link() -> void:
	if not NIGHT_ORDERS.terms(state).is_empty():
		_add_secretary_button("Сверить ночные приказы", _open_night_review.bind(secretary_page))

func _open_night_review(return_page: String = "agenda") -> void:
	_close_period_report()
	if not secretary_panel.visible:
		_open_secretary()
	night_review_return_page = return_page
	selected_story_record.clear()
	_set_secretary_page("night_review")

func _add_night_review() -> void:
	var terms := NIGHT_ORDERS.terms(state)
	var reviewed: Dictionary = state.facts.get("night_order_review", {})
	secretary_title.text = NIGHT_ORDERS.TITLE
	secretary_introduction.text = "Что установлено о грамотах, которые предъявили в ночь тревоги."
	resolve_opening_button.visible = false
	var back_caption := "← К делам канцелярии"
	match night_review_return_page:
		"finish_review": back_caption = "← К последним решениям"
		"hearing", "closing_case": back_caption = "← К распоряжению о деле"
		"dossier": back_caption = "← К материалам дела"
	_add_secretary_page_link(back_caption, night_review_return_page)
	if not reviewed.is_empty():
		_add_secretary_text(str(reviewed["outcome"]))
		_add_political_reactions(reviewed.get("reactions", []))
		return
	if terms.is_empty():
		_add_secretary_text("Сверка сейчас недоступна.")
		return
	_add_secretary_text(str(terms["context"]))
	for choice_id: String in terms["options"]:
		var option: Dictionary = terms["options"][choice_id]
		var caption := str(option["title"])
		if not str(option.get("reason", "")).is_empty():
			caption += "\n" + str(option["reason"])
		var choice := _add_secretary_button(caption, _choose_night_review.bind(choice_id))
		choice.disabled = not option["enabled"]

func _choose_night_review(choice_id: String) -> void:
	if not NIGHT_ORDERS.choose(state, choice_id).is_empty():
		_play_ui_sound("decision")
		_autosave_with_notice("Сверка ночных приказов внесена в материалы дела.")
		_set_secretary_page("night_review")

func _add_council_hearing() -> void:
	var terms := COUNCIL_VERDICT.terms(state)
	var verdict: Dictionary = state.facts.get("council_verdict", {})
	secretary_title.text = str(terms.get("title", COUNCIL_VERDICT.TITLE))
	secretary_introduction.text = "После вашего распоряжения судьи вернулись к ночным грамотам. Решите, что делать с делом, до конца главы." if verdict.is_empty() else "Распоряжение внесено в летопись."
	resolve_opening_button.visible = false
	if secretary_page == "closing_case" and closing_case_return == "finish_review":
		_add_secretary_page_link("← К последним решениям", "finish_review")
	else:
		_add_secretary_page_link("← К делам канцелярии", "agenda")
	if not verdict.is_empty():
		_add_secretary_text(str(verdict["title"]), Color("d9bd72"))
		_add_secretary_text(str(verdict["outcome"]))
		_add_political_reactions(verdict.get("reactions", []))
		return
	if terms.is_empty():
		_add_secretary_text("Сейчас дело недоступно.")
		return
	_add_secretary_text(str(terms["context"]))
	_add_night_review_link()
	if not SEAL_CASE_FILE.entries(state).is_empty():
		_add_secretary_page_link("Свериться с материалами дела", "dossier")
	for choice_id: String in terms["options"]:
		var option: Dictionary = terms["options"][choice_id]
		var choice := Button.new()
		choice.text = str(option["title"])
		choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice.custom_minimum_size.y = 44
		choice.disabled = not bool(option.get("enabled", true))
		choice.pressed.connect(_choose_council_verdict.bind(choice_id))
		secretary_case_body.add_child(choice)

func _add_secretary_text(text: String, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.modulate = color
	secretary_case_body.add_child(label)
	return label

func _add_secretary_button(caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size.y = 44
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(callback)
	secretary_case_body.add_child(button)
	return button

func _choose_council_verdict(choice_id: String) -> void:
	var outcome := COUNCIL_VERDICT.choose(state, choice_id)
	if not outcome.is_empty():
		_play_ui_sound("decision")
		_autosave_with_notice("Распоряжение судей записано.")
		_set_secretary_page(secretary_page)

func _add_political_reactions(reactions: Array) -> void:
	if reactions.is_empty():
		return
	_add_secretary_text("Реакции на решение", Color("d9bd72"))
	for reaction: Dictionary in reactions:
		_add_secretary_text("%s · %s" % [reaction["title"], reaction["reason"]])

func _open_political_brief(event_id: String = "") -> void:
	political_return_page = secretary_page
	political_event_id = event_id
	political_answer = ""
	political_groups.assign(POLITICAL_BRIEF.CASE_GROUPS.get(event_id, POLITICAL_BRIEF.INTERESTS.keys()))
	political_groups = political_groups.filter(func(group_id: String) -> bool: return state.factions.has(group_id))
	political_group_index = 0
	_set_secretary_page("political_brief")

func _add_political_brief() -> void:
	secretary_title.text = "Позиции в Ардене"
	secretary_introduction.text = "Выберите, чьи интересы и недавние реакции хотите узнать."
	resolve_opening_button.visible = false
	var back_caption := "← К делам канцелярии" if political_return_page == "agenda" else "← Вернуться к разговору"
	_add_secretary_page_link(back_caption, political_return_page)
	if political_groups.is_empty():
		return
	var picker := OptionButton.new()
	picker.name = "PoliticalGroupPicker"
	picker.custom_minimum_size.y = 44
	for group_id: String in political_groups:
		picker.add_item((state.factions[group_id] as FactionState).display_name)
	picker.selected = political_group_index
	picker.item_selected.connect(_select_political_group)
	secretary_case_body.add_child(picker)
	var group_id := political_groups[political_group_index]
	var faction := state.factions[group_id] as FactionState
	_add_secretary_text(str(POLITICAL_BRIEF.INTERESTS[group_id]))
	if faction.known_reasons.is_empty():
		_add_secretary_text("На ваши распоряжения ещё не поступало откликов от этой группы.", Color("b9c2b3"))
	else:
		_add_secretary_text("Последние отклики", Color("d9bd72"))
		for index in range(faction.known_reasons.size() - 1, maxi(-1, faction.known_reasons.size() - 4), -1):
			_add_secretary_text(str(faction.known_reasons[index].get("reason", "")))
	if political_event_id == "new_rule" and state.can_govern():
		_add_rule_advisers()

func _add_rule_advisers() -> void:
	_add_secretary_text("Советы по делу", Color("d9bd72"))
	if not political_answer.is_empty():
		_add_secretary_text(political_answer).name = "PoliticalAnswer"
	for person_id: String in RULE_ADVISERS:
		var option_id: String = RULE_ADVISERS[person_id]
		var question: Dictionary = state.conversations.question_options(person_id, state).get(option_id, {})
		if not question.is_empty():
			var button := _add_secretary_button(str(question["title"]), _ask_rule_adviser.bind(person_id, option_id))
			button.name = option_id

func _ask_rule_adviser(person_id: String, option_id: String) -> void:
	var response: String = state.conversations.choose(state, person_id, option_id)
	if response.is_empty():
		return
	var adviser := state.characters[person_id] as CharacterState
	political_answer = "%s\n%s" % [adviser.display_name, response]
	_refresh_secretary_case()
	secretary_case_body.get_node(option_id).grab_focus()
	secretary_scroll.call_deferred("ensure_control_visible", secretary_case_body.get_node("PoliticalAnswer"))

func _select_political_group(index: int) -> void:
	political_group_index = index
	_refresh_secretary_case()
	secretary_case_body.get_node("PoliticalGroupPicker").grab_focus()

func _add_seal_dossier() -> void:
	var monthly_records := dossier_return_page.get_slice("_", 0) in ["november", "december", "january"] + MONTH_CHAPTER_ORDER
	secretary_title.text = "Канцелярские записи" if monthly_records else "Дело о второй печати"
	secretary_introduction.text = "Выберите запись, чтобы посмотреть, что известно и что ещё предстоит выяснить."
	resolve_opening_button.visible = false
	var back := Button.new()
	match dossier_return_page:
		"hearing", "closing_case": back.text = "← К распоряжению о деле"
		"winter_search": back.text = "← К делу о зимнем обозе"
		"miller_claim": back.text = "← К счёту мельника"
		"autumn_case":
			back.text = "← К осеннему расчёту" if autumn_case_id == "miller_work" else "← К осеннему решению"
		"october_case": back.text = "← К октябрьскому делу"
		"october_chapter": back.text = "← К делам октября"
		"november_case": back.text = "← К ноябрьскому делу"
		"november_chapter": back.text = "← К делам ноября"
		"december_case": back.text = "← К декабрьскому делу"
		"december_chapter": back.text = "← К делам декабря"
		"january_case": back.text = "← К январскому делу"
		"january_chapter": back.text = "← К делам января"
		"february_case": back.text = "← К февральскому делу"
		"february_chapter": back.text = "← К делам февраля"
		"march_case": back.text = "← К мартовскому делу"
		"march_chapter": back.text = "← К делам марта"
		"april_case": back.text = "← К апрельскому делу"
		"april_chapter": back.text = "← К делам апреля"
		"may_case": back.text = "← К майскому делу"
		"may_chapter": back.text = "← К делам мая"
		"june_case": back.text = "← К июньскому делу"
		"june_chapter": back.text = "← К делам июня"
		"july_case": back.text = "← К июльскому делу"
		"july_chapter": back.text = "← К делам июля"
		"august_case": back.text = "← К августовскому делу"
		"august_chapter": back.text = "← К делам августа"
		"september1249_case": back.text = "← К сентябрьскому делу"
		"september1249_chapter": back.text = "← К делам сентября"
		"october1249_case": back.text = "← К октябрьскому делу"
		"october1249_chapter": back.text = "← К делам октября"
		"november1249_case": back.text = "← К ноябрьскому делу"
		"november1249_chapter": back.text = "← К делам ноября"
		"december1249_case": back.text = "← К декабрьскому делу"
		"december1249_chapter": back.text = "← К делам декабря"
		"january1250_case": back.text = "← К январскому делу"
		"january1250_chapter": back.text = "← К делам января"
		_: back.text = "← К делам канцелярии"
	back.pressed.connect(_set_secretary_page.bind(dossier_return_page))
	secretary_case_body.add_child(back)
	back.grab_focus()
	var is_grain_record := dossier_evidence_id in ["grain_custody", "milling_invoice", "autumn_grain_custody"]
	if not is_grain_record and (dossier_return_page != "winter_search" or WINTER_CONVOY.tracking(state).is_empty()):
		_add_seal_dossier_next_step()
	var entries := SEAL_CASE_FILE.entries(state)
	if entries.is_empty():
		return
	var picker := OptionButton.new()
	picker.name = "SealDossierEvidence"
	picker.custom_minimum_size.y = 44
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var selected := 0
	for index in entries.size():
		var entry: Dictionary = entries[index]
		picker.add_item(str(entry["title"]))
		if not dossier_evidence_id.is_empty() and entry.get("id") == dossier_evidence_id:
			selected = index
	picker.select(selected)
	secretary_case_body.add_child(picker)
	var status := _add_secretary_text(str(entries[selected]["status"]), Color("d9bd72"))
	var detail := _add_secretary_text(str(entries[selected]["text"]))
	status.name = "SealEvidenceStatus"
	detail.name = "SealEvidenceText"
	var followup := VBoxContainer.new()
	secretary_case_body.add_child(followup)
	_refresh_grain_dossier_followup(followup, str(entries[selected]["id"]))
	picker.item_selected.connect(func(index: int):
		status.text = str(entries[index]["status"])
		detail.text = str(entries[index]["text"])
		_refresh_grain_dossier_followup(followup, str(entries[index]["id"]))
	)

func _refresh_grain_dossier_followup(container: VBoxContainer, evidence_id: String) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
	if evidence_id not in ["grain_custody", "milling_invoice", "autumn_grain_custody"]:
		return
	var caption := ""
	var action := Callable()
	var timeline := state.story_timeline
	if state.calendar.is_demo_complete():
		var case_id := "miller_work" if evidence_id == "milling_invoice" else "sealed_grain"
		var autumn_case := AUTUMN_COUNCIL.case_for(state, case_id)
		if not autumn_case.is_empty() and dossier_return_page != "autumn_case":
			caption = str(autumn_case["title"])
			action = _open_autumn_case.bind(case_id)
	elif not MILLERS_CLAIM.terms(state).is_empty():
		caption = MILLERS_CLAIM.TITLE
		action = _open_millers_claim
	else:
		for event_id: String in ["grain_debt_hearing", "rural_repair"]:
			var opening := timeline.opening_cycle(event_id)
			var due := maxi(opening, state.calendar.cycle)
			if due > timeline.deadline_cycle(event_id) or event_id not in timeline.available_events(due):
				continue
			if opening <= state.calendar.cycle:
				caption = PERIOD_CASE_CAPTIONS[event_id]
				action = _open_case_route.bind(event_id)
			else:
				var date := CampaignCalendar.new()
				date.load_data(state.calendar.to_data())
				for step in range(state.calendar.cycle, opening):
					date.advance()
				var label := Label.new()
				var appointment := "Слушание" if event_id == "grain_debt_hearing" else "Встреча с Гаврилой"
				label.text = "%s · %s" % [appointment, date.display_date()]
				label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				container.add_child(label)
				return
			break
		if caption.is_empty() and timeline.has_autumn_grain_commitment(state):
			caption = "К осеннему запасу для деревень"
			action = _open_granary_management
	if action.is_valid():
		_add_secretary_button(caption, action).reparent(container)

func _add_seal_dossier_next_step() -> void:
	if not NIGHT_ORDERS.terms(state).is_empty():
		_add_night_review_link()
		return
	var winter := WINTER_CONVOY.tracking(state)
	if winter.get("stage") == "audience":
		_add_secretary_button("К Самуилу в храм", _visit_samuil)
		return
	if winter.get("stage") == "search":
		_add_secretary_button("Разыскать Самуила", _show_winter_search)
		return
	if winter.get("stage") == "waiting":
		_add_secretary_button("Проверить дату встречи", _show_winter_search)
		return
	var cases := state.story_timeline.available_events(state.calendar.cycle)
	for event_id: String in ["night_of_second_seal", "grain_restitution", "grain_debt_hearing", "savva_at_chapel", "milena_account", "aglaia_letter", "dead_prince_order"]:
		if event_id in cases:
			_add_secretary_button(PERIOD_CASE_CAPTIONS[event_id], _open_case_route.bind(event_id))
			return
	if _savva_hearing_available():
		_add_secretary_button("К Савве в храм", _visit_savva_hearing)

func _visit_story_contact(location_id: String, person_id: String, requested_topic: String) -> void:
	_close_secretary()
	_open_location_scene(location_id)
	_open_character_dialogue(person_id, requested_topic)

func _show_winter_search() -> void:
	_close_period_report()
	if location_scene.visible:
		_close_location_scene()
	if not secretary_panel.visible:
		_open_secretary()
	selected_story_record.clear()
	if not WINTER_CONVOY.tracking(state).is_empty():
		tracked_task_id = "winter"
		_refresh_map_guidance()
	_set_secretary_page("winter_search")

func _open_winter_evidence(evidence_id: String) -> void:
	_show_winter_search()
	_set_seal_dossier(true, "winter_search", evidence_id)

func _open_case_evidence(evidence_id: String) -> void:
	_close_location_scene()
	_open_secretary()
	_set_seal_dossier(true, "agenda", evidence_id)

func _available_record_link(case_id: String) -> Dictionary:
	var link: Dictionary = CASE_RECORD_LINKS.get(case_id, {})
	if not link.is_empty():
		for entry: Dictionary in SEAL_CASE_FILE.entries(state):
			if entry.get("id") == link["id"]:
				return link
	return {}

func _add_winter_search() -> void:
	secretary_title.text = "Пропавший зимний обоз"
	secretary_introduction.text = "По книге обоз проехал по мосту. По накладной с подписью Самуила зерно приняли у Восточных ворот."
	resolve_opening_button.visible = false
	_add_secretary_page_link("← К делам канцелярии", "agenda")
	_add_selected_story_result()
	var winter := WINTER_CONVOY.tracking(state)
	var stage := str(winter.get("stage", ""))
	if not stage.is_empty():
		_add_secretary_text(str(winter["status"]))
		var deadline := str(winter.get("deadline_date", ""))
		if not deadline.is_empty() and stage != "unavailable":
			_add_secretary_text("Успеть поговорить · %s включительно" % deadline, Color("d9bd72"))
	match stage:
		"audience":
			if state.can_govern():
				_add_secretary_button("К Самуилу в храм", _visit_samuil)
		"search":
			var stops: Array = winter.get("stops", [])
			if state.can_govern():
				if "barracks" in stops:
					_add_secretary_button("К Дарену за выпиской караула", _visit_story_contact.bind("barracks", "daren", WINTER_CONVOY.CASE_ID))
				if "castle" in stops:
					_add_secretary_button("К Ладе за помощью с семьёй возчика", _visit_story_contact.bind("castle", "sister", WINTER_CONVOY.CASE_ID))
			if WINTER_CONVOY.can_invite_from_chancery(state):
				_add_secretary_button("Пригласить Самуила через канцелярию", _invite_samuil)
			if not stops.is_empty():
				_add_secretary_button("Искать Самуила на карте", _show_task_on_map.bind("winter"))
		"waiting":
			if "dead_prince_order" in state.story_timeline.available_events(state.calendar.cycle):
				_add_secretary_button("К грамоте о переводе", _open_case_route.bind("dead_prince_order"))
	_add_secretary_button("Накладная из старого амбара", _set_seal_dossier.bind(true, "winter_search", "convoy_receipt"))
	var evidence_id := str(WINTER_EVIDENCE.get(state.facts.get("bridge_testimony", ""), ""))
	if not evidence_id.is_empty():
		_add_secretary_button("Открыть запись о показании", _set_seal_dossier.bind(true, "winter_search", evidence_id))

func _invite_samuil() -> void:
	var response := WINTER_CONVOY.invite_from_chancery(state)
	if response.is_empty():
		return
	tracked_task_id = "winter"
	_autosave_with_notice("Канцелярия передала приглашение.")
	_show_story_record({"title": "Приглашение Самуилу", "outcome": response})

func _visit_samuil() -> void:
	if not WINTER_CONVOY.samuil_present(state):
		return
	_close_period_report()
	tracked_task_id = "winter"
	_visit_story_contact("temple", "samuil", WINTER_CONVOY.CASE_ID)

func _visit_ruta() -> void:
	if not state.can_govern() or not WITNESS_HOUSEHOLD.ruta_present(state):
		return
	_close_period_report()
	tracked_task_id = "witness"
	_visit_story_contact("temple", "ruta", WITNESS_HOUSEHOLD.CASE_ID)

func _savva_hearing_available() -> bool:
	return state.can_govern() and not _find_dialogue_case(state.conversations.decision_cases("savva", state), "witness_hearing").is_empty()

func _visit_savva_hearing() -> void:
	if not _savva_hearing_available():
		return
	_close_period_report()
	_visit_story_contact("temple", "savva", "witness_hearing")

func _open_active_battle() -> void:
	_close_period_report()
	_close_secretary()
	_on_illustrated_building_selected(&"barracks", true)

func _card_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045, 0.105, 0.078, 0.96)
	style.border_color = Color(0.38, 0.48, 0.32, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	return style

func _choose_story_event(event_id: String, choice_id: String) -> void:
	if state.story_timeline.choose(state, event_id, choice_id):
		_play_ui_sound("decision")
		var record: Dictionary = state.story_timeline.resolved[event_id]
		_autosave_with_notice("Распоряжение записано в летописи.")
		_show_story_record({"title": record["title"], "outcome": record["outcome"], "event_id": event_id, "fresh": true, "reactions": record.get("reactions", [])})

func _open_millers_claim(return_page: String = "agenda") -> void:
	_close_period_report()
	if not secretary_panel.visible:
		_open_secretary()
	miller_claim_return_page = return_page
	_set_secretary_page("miller_claim")

func _add_millers_claim() -> void:
	secretary_title.text = MILLERS_CLAIM.TITLE
	secretary_introduction.text = "Расчёт за зимний помол"
	resolve_opening_button.hide()
	var back := "← К последним решениям" if miller_claim_return_page == "finish_review" else "← К делам канцелярии"
	_add_secretary_page_link(back, miller_claim_return_page)
	var receipt: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	if receipt.has("outcome"):
		secretary_introduction.text = "Решение скреплено"
		_add_secretary_text(str(receipt["title"]), Color("d9bd72"))
		_add_secretary_text(str(receipt["outcome"])).name = "MillersClaimResult"
	else:
		var terms := MILLERS_CLAIM.terms(state)
		if terms.is_empty():
			return
		_add_secretary_text(str(terms["context"]))
		for choice_id: String in terms["options"]:
			var option: Dictionary = terms["options"][choice_id]
			var caption: String = option["title"]
			if not option["reason"].is_empty():
				caption += "\n" + str(option["reason"])
			_add_secretary_button(caption, _choose_millers_claim.bind(choice_id)).disabled = not option["enabled"]
	_add_secretary_button("Открыть запись о счёте мельника", _set_seal_dossier.bind(true, "miller_claim", "milling_invoice"))

func _choose_millers_claim(choice_id: String) -> void:
	if MILLERS_CLAIM.choose(state, choice_id).is_empty():
		return
	_play_ui_sound("decision")
	_autosave_with_notice("Распоряжение о помоле записано.")
	_set_secretary_page("miller_claim")

func _add_campaign_outcome() -> void:
	var outcome := state.campaign_outcome
	var coda := AUTUMN_COUNCIL.coda(state)
	secretary_title.text = "Итог первой главы"
	secretary_introduction.text = outcome.title
	resolve_opening_button.visible = false
	if not coda.is_empty():
		_add_secretary_text(coda)
		if OCTOBER_CHAPTER.can_begin(state):
			_add_secretary_button("Начать вторую главу", _begin_october_chapter)
		elif OCTOBER_CHAPTER.is_started(state):
			_add_secretary_page_link("К октябрьской переправе", "october_chapter")
		if not outcome.closing_scene.is_empty():
			var summer := _add_secretary_text(outcome.closing_scene)
			summer.hide()
			var show_summer := _add_secretary_button("Как закончился август", func(): summer.visible = not summer.visible)
			secretary_case_body.move_child(show_summer, summer.get_index())
	elif not outcome.closing_scene.is_empty():
		_add_secretary_text(outcome.closing_scene)
	if not AUTUMN_COUNCIL.entries(state).is_empty():
		var caption := "К осенним решениям" if AUTUMN_COUNCIL.has_pending_business(state) else "Итоги осенних решений"
		_add_secretary_page_link(caption, "autumn_council")
	var obligations := CHAPTER_OBLIGATIONS.entries(state)
	if not obligations.is_empty():
		_add_secretary_page_link("Открытые дела · %d" % obligations.size(), "obligations")
	const TOPICS := ["Княжество", "Семья", "Северная граница", "Порядок у власти"]
	if not outcome.summary_lines.is_empty():
		var topics := OptionButton.new()
		topics.name = "EpilogueTopics"
		topics.custom_minimum_size.y = 44
		for index in mini(outcome.summary_lines.size(), TOPICS.size()):
			topics.add_item(TOPICS[index])
		secretary_case_body.add_child(topics)
		var summary := _add_secretary_text(outcome.summary_lines[0])
		topics.item_selected.connect(func(index: int): summary.text = outcome.summary_lines[index])
	if not state.facts.has("autumn_council") and not outcome.continuation_hook.is_empty():
		secretary_case_body.add_child(HSeparator.new())
		_add_secretary_text(outcome.continuation_hook, Color("e0a96b"))
	_add_secretary_page_link("Открыть летопись и донесения", "agenda")

func _open_autumn_council() -> void:
	_close_period_report()
	if not secretary_panel.visible:
		_open_secretary()
	_set_secretary_page("autumn_council")

func _add_autumn_council() -> void:
	secretary_title.text = AUTUMN_COUNCIL.TITLE
	secretary_introduction.text = AUTUMN_COUNCIL.date_caption(AUTUMN_COUNCIL.week(state))
	resolve_opening_button.visible = false
	_add_secretary_page_link("← К итогу главы", "epilogue")
	var records: Array[Dictionary] = []
	for entry: Dictionary in AUTUMN_COUNCIL.entries(state):
		if entry.has("record"):
			records.append(entry)
		else:
			_add_secretary_button(str(entry["title"]), _open_autumn_case.bind(str(entry["id"])))
	if AUTUMN_COUNCIL.can_advance_week(state):
		_add_secretary_text("Некоторые дела можно будет рассмотреть через неделю. К отложенным просьбам можно вернуться.")
		_add_secretary_button("К следующей неделе сентября", _advance_autumn_week)
	var obligations := CHAPTER_OBLIGATIONS.entries(state)
	if not obligations.is_empty():
		_add_secretary_page_link("Открытые дела · %d" % obligations.size(), "obligations")
	if not records.is_empty():
		secretary_case_body.add_child(HSeparator.new())
		_add_secretary_text("Принятые решения", Color("d9bd72"))
		records.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["record"]["sequence"]) > int(b["record"]["sequence"]))
		for entry: Dictionary in records:
			_add_secretary_button(str(entry["title"]) + " · решение записано", _open_autumn_case.bind(str(entry["id"])))

func _advance_autumn_week() -> void:
	if not AUTUMN_COUNCIL.advance_week(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Совет вернулся к назначенным делам.")
	_set_secretary_page("autumn_council")

func _open_autumn_case(case_id: String) -> void:
	autumn_case_id = case_id
	_set_secretary_page("autumn_case")

func _add_autumn_case() -> void:
	var entry := AUTUMN_COUNCIL.case_for(state, autumn_case_id)
	secretary_title.text = str(entry.get("title", AUTUMN_COUNCIL.TITLE))
	var record: Dictionary = entry.get("record", {})
	secretary_introduction.text = AUTUMN_COUNCIL.date_caption(int(record.get("week", 1)) if not record.is_empty() else AUTUMN_COUNCIL.week(state))
	resolve_opening_button.visible = false
	_add_secretary_page_link("← К осенним решениям", "autumn_council")
	if entry.is_empty():
		return
	if autumn_case_id == "miller_work":
		_add_secretary_button("Открыть запись о счёте мельника", _set_seal_dossier.bind(true, "autumn_case", "milling_invoice"))
	if autumn_case_id == "sealed_grain":
		var evidence_id := "grain_custody" if record.is_empty() else "autumn_grain_custody"
		_add_secretary_button("Открыть запись о найденном зерне", _set_seal_dossier.bind(true, "autumn_case", evidence_id))
	if not record.is_empty():
		_add_case_result(record, "AutumnCaseResult")
		if not AUTUMN_COUNCIL.coda(state).is_empty():
			_add_secretary_page_link("← К итогу главы", "epilogue")
		return
	_add_secretary_text(str(entry["context"]))
	_add_case_options(entry["options"], _choose_autumn_option)

func _choose_autumn_option(choice_id: String) -> void:
	if AUTUMN_COUNCIL.choose(state, autumn_case_id, choice_id).is_empty():
		return
	_play_ui_sound("decision")
	_autosave_with_notice("Осеннее распоряжение записано.")
	_set_secretary_page("autumn_case")

func _add_case_result(record: Dictionary, result_name: String) -> void:
	_add_secretary_text(str(record["choice_title"]), Color("d9bd72"))
	_add_secretary_text(str(record["outcome"])).name = result_name
	_add_case_changes(record.get("changes", []))
	_add_political_reactions(record.get("reactions", []))

func _add_case_changes(indicators: Array) -> void:
	var changes := PackedStringArray()
	for change: Dictionary in indicators:
		changes.append("%s %d → %d" % [change["label"], int(change["before"]), int(change["after"])])
	if not changes.is_empty():
		_add_secretary_text(" · ".join(changes), Color("d9bd72"))

func _add_case_options(options: Dictionary, choose: Callable) -> void:
	for choice_id: String in options:
		var option: Dictionary = options[choice_id]
		var caption := str(option["title"])
		if not str(option.get("reason", "")).is_empty():
			caption += "\n" + str(option["reason"])
		_add_secretary_button(caption, choose.bind(choice_id)).disabled = not option.get("enabled", true)

func _begin_october_chapter() -> void:
	if not OCTOBER_CHAPTER.begin(state):
		return
	_autosave_with_notice("Началась вторая глава.")
	_set_secretary_page("october_chapter")

func _add_october_chapter() -> void:
	var complete := OCTOBER_CHAPTER.is_complete(state)
	var current_week := OCTOBER_CHAPTER.week(state)
	secretary_title.text = OCTOBER_CHAPTER.TITLE
	if complete:
		secretary_title.text = "Итог первых недель октября" if current_week == 2 else "Итог октября"
	secretary_introduction.text = OCTOBER_CHAPTER.date_caption(state)
	resolve_opening_button.hide()
	var previous_cases: Array[Dictionary] = []
	var optional_pending := false
	for entry: Dictionary in OCTOBER_CHAPTER.entries(state):
		var case_id: String = entry["id"]
		if entry.has("record"):
			previous_cases.append(entry)
		else:
			_add_secretary_button(str(entry["title"]), _open_october_case.bind(case_id))
			optional_pending = optional_pending or case_id != OCTOBER_CHAPTER.current_case_id(state)
	if complete:
		_add_secretary_text(OCTOBER_CHAPTER.closing_scene(state)).name = "OctoberClosingScene"
		if OCTOBER_CHAPTER.can_extend(state):
			_add_secretary_button("Продолжить до конца октября", _extend_october_chapter)
		else:
			if NOVEMBER_CHAPTER.can_begin(state):
				_add_secretary_button("Начать ноябрь", _begin_november_chapter)
			elif NOVEMBER_CHAPTER.is_started(state):
				_add_secretary_page_link("К делам ноября", "november_chapter")
			var receipt := _available_record_link("october_flour_receipt")
			if not receipt.is_empty():
				_add_secretary_button(receipt["caption"], _set_seal_dossier.bind(true, "october_chapter", receipt["id"]))
			_add_city_work_report("october")
	elif OCTOBER_CHAPTER.can_advance(state):
		if optional_pending:
			var pending_text: String = {
				1: "Мельник уйдёт без расчёта. Долг останется в книге.",
				2: "Просьба о ночлеге останется в открытых делах.",
				3: "Мельник огласит расписку на торге, если двор оставит его без ответа."
			}.get(current_week, "")
			_add_secretary_text(pending_text, Color("d9bd72"))
		var next := "Подвести итог октября" if current_week in [2, OCTOBER_CHAPTER.FINAL_WEEK] else "К следующей неделе октября"
		_add_secretary_button(next, _advance_october_chapter)
	if current_week == 1:
		_add_city_work_report("september")
	for message: String in OCTOBER_CHAPTER.missed_requests(state):
		_add_secretary_text(message, Color("d9bd72"))
	if not previous_cases.is_empty():
		_add_secretary_text("Принятые решения", Color("d9bd72"))
		previous_cases.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["record"]["sequence"]) > int(b["record"]["sequence"]))
		for entry: Dictionary in previous_cases:
			_add_secretary_button(str(entry["title"]) + " · решение записано", _open_october_case.bind(entry["id"]))
	var obligations := CHAPTER_OBLIGATIONS.entries(state)
	if not obligations.is_empty():
		_add_secretary_page_link("Открытые дела · %d" % obligations.size(), "obligations")
	_add_secretary_page_link("← К финалу первой главы", "epilogue")

func _open_october_case(case_id: String) -> void:
	if not secretary_panel.visible:
		_open_secretary()
	october_case_id = case_id
	_set_secretary_page("october_case")

func _add_october_case() -> void:
	var entry := OCTOBER_CHAPTER.case_for(state, october_case_id)
	secretary_title.text = str(entry.get("title", OCTOBER_CHAPTER.TITLE))
	var record: Dictionary = entry.get("record", {})
	secretary_introduction.text = OCTOBER_CHAPTER.caption_for_week(int(record.get("week", OCTOBER_CHAPTER.week(state))))
	resolve_opening_button.hide()
	_add_secretary_page_link("← К делам октября", "october_chapter")
	if entry.is_empty():
		return
	if not record.is_empty():
		_add_case_result(record, "OctoberCaseResult")
	else:
		_add_secretary_text(str(entry["context"]))
		if _chapter_visit_available(october_case_id):
			_add_secretary_button(CHAPTER_VISITS[october_case_id]["caption"], _visit_chapter_contact.bind(october_case_id))
		_add_case_options(entry["options"], _choose_october_option)
	var evidence := _available_record_link(october_case_id)
	if not evidence.is_empty():
		_add_secretary_button(evidence["caption"], _set_seal_dossier.bind(true, "october_case", evidence["id"]))
	if october_case_id == OCTOBER_CHAPTER.NEXT_CASE and not OCTOBER_CHAPTER.market_note(state).is_empty():
		_add_secretary_button("Открыть запись у рыночных весов", _set_seal_dossier.bind(true, "october_case", "october_market_note"))

func _choose_october_option(choice_id: String) -> void:
	if OCTOBER_CHAPTER.choose(state, october_case_id, choice_id).is_empty():
		return
	_play_ui_sound("decision")
	_autosave_with_notice("Распоряжение записано.")
	_set_secretary_page("october_case")

func _advance_october_chapter() -> void:
	if not OCTOBER_CHAPTER.advance(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Распоряжение внесено в летопись." if OCTOBER_CHAPTER.is_complete(state) else OCTOBER_CHAPTER.date_caption(state))
	_set_secretary_page("october_chapter")

func _extend_october_chapter() -> void:
	if not OCTOBER_CHAPTER.extend(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("С переправы пришёл новый обоз.")
	_set_secretary_page("october_chapter")

func _chapter_visit_available(case_id: String, location_id: String = "") -> bool:
	var month := _field_visit_month(case_id)
	if not month.is_empty():
		var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
		var contact := _chapter_contact(case_id, location_id)
		return not contact.is_empty() and case_id == chapter.current_case_id(state) and chapter.can_visit(state, contact["location"])
	match case_id:
		OCTOBER_CHAPTER.FIRST_CASE: return OCTOBER_CHAPTER.can_visit_granary(state)
		OCTOBER_CHAPTER.NEXT_CASE: return OCTOBER_CHAPTER.can_visit_market(state)
		NOVEMBER_CHAPTER.FIRST_CASE: return NOVEMBER_CHAPTER.can_visit_castle(state)
		NOVEMBER_CHAPTER.THIRD_CASE: return NOVEMBER_CHAPTER.can_visit_barracks(state)
		DECEMBER_CHAPTER.FIRST_CASE: return DECEMBER_CHAPTER.can_visit_temple(state)
		DECEMBER_CHAPTER.THIRD_CASE: return DECEMBER_CHAPTER.can_visit_barracks(state)
		JANUARY_CHAPTER.THIRD_CASE: return JANUARY_CHAPTER.can_visit_market(state)
		FEBRUARY_CHAPTER.SECOND_CASE: return FEBRUARY_CHAPTER.can_visit_granary(state)
		MARCH_CHAPTER.SECOND_CASE: return MARCH_CHAPTER.can_visit_castle(state)
		MAY_CHAPTER.SECOND_CASE: return MAY_CHAPTER.can_visit_market(state)
	return false

func _field_visit_month(case_id: String) -> String:
	for month: String in FIELD_VISIT_MONTHS:
		var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
		if chapter.VISITS.has(case_id):
			return month
	return ""

func _chapter_contact(case_id: String, location_id: String = "") -> Dictionary:
	var secondary: Dictionary = SECONDARY_CHAPTER_CONTACTS.get(case_id, {})
	if not location_id.is_empty() and location_id == secondary.get("location"):
		return secondary
	var month := _field_visit_month(case_id)
	var contact: Dictionary = CHAPTER_VISITS.get(case_id, {})
	if not month.is_empty():
		var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
		contact = chapter.VISITS[case_id]
	return contact if location_id.is_empty() or contact.get("location") == location_id else {}

func _chapter_contacts(case_id: String) -> Array[Dictionary]:
	var primary := _chapter_contact(case_id)
	if primary.is_empty():
		return []
	if SECONDARY_CHAPTER_CONTACTS.has(case_id):
		return [primary, SECONDARY_CHAPTER_CONTACTS[case_id]]
	return [primary]

func _visit_chapter_contact(case_id: String, location_id: String = "") -> void:
	if not _chapter_visit_available(case_id, location_id):
		return
	_close_secretary()
	_open_location_scene(_chapter_contact(case_id, location_id)["location"])
	_show_chapter_contact(case_id, location_id)

func _show_chapter_contact(case_id: String, location_id: String = "") -> void:
	var visit := _chapter_contact(case_id, location_id)
	var person_id: String = visit["person"]
	var character: CharacterState = state.characters[person_id]
	var profile: Dictionary = state.conversations.profile(person_id, state)
	var month := _field_visit_month(case_id)
	var note := ""
	if not month.is_empty():
		var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
		note = MONTHLY_CASE_BOOK.contact_note(state, chapter.FACT, visit)
	match case_id:
		OCTOBER_CHAPTER.FIRST_CASE: note = OCTOBER_CHAPTER.granary_note(state)
		OCTOBER_CHAPTER.NEXT_CASE: note = OCTOBER_CHAPTER.market_note(state)
		NOVEMBER_CHAPTER.FIRST_CASE: note = NOVEMBER_CHAPTER.lada_note(state)
		NOVEMBER_CHAPTER.THIRD_CASE: note = NOVEMBER_CHAPTER.daren_note(state)
		DECEMBER_CHAPTER.FIRST_CASE: note = DECEMBER_CHAPTER.luka_note(state)
		DECEMBER_CHAPTER.THIRD_CASE: note = DECEMBER_CHAPTER.daren_note(state)
		JANUARY_CHAPTER.THIRD_CASE: note = JANUARY_CHAPTER.miron_note(state)
		FEBRUARY_CHAPTER.SECOND_CASE: note = FEBRUARY_CHAPTER.marta_note(state)
		MARCH_CHAPTER.SECOND_CASE: note = MARCH_CHAPTER.lada_note(state)
		MAY_CHAPTER.SECOND_CASE: note = MAY_CHAPTER.miron_note(state)
	var next_action := {"caption": visit["action"], "callback": _inspect_chapter_evidence.bind(case_id, location_id)}
	if not note.is_empty():
		var caption: String = {
			NOVEMBER_CHAPTER.FIRST_CASE: "Вернуться к делу о Затоне",
			NOVEMBER_CHAPTER.THIRD_CASE: "Вернуться к делу о проходе",
			DECEMBER_CHAPTER.FIRST_CASE: "Вернуться к делу о лекарке",
			DECEMBER_CHAPTER.THIRD_CASE: "Вернуться к делу о ключе",
			JANUARY_CHAPTER.THIRD_CASE: "Вернуться к расчёту на пристани",
			FEBRUARY_CHAPTER.SECOND_CASE: "Вернуться к делу о шерсти",
			MARCH_CHAPTER.SECOND_CASE: "Вернуться к делу о речной улице",
			MAY_CHAPTER.SECOND_CASE: "Вернуться к делу о полосе"
		}.get(case_id, visit.get("return", "Вернуться к делу о переправе"))
		next_action = {"caption": caption, "callback": _return_from_chapter_contact.bind(case_id)}
	location_scene.show_dialogue(person_id, character, profile, {
		"case": {"id": case_id, "title": visit["title"], "brief": visit["brief"] if note.is_empty() else ""},
		"answer": note, "next_action": next_action
	})

func _inspect_chapter_evidence(case_id: String, location_id: String = "") -> void:
	if not _chapter_visit_available(case_id, location_id):
		return
	var month := _field_visit_month(case_id)
	var note := ""
	if not month.is_empty():
		var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
		note = chapter.visit(state, _chapter_contact(case_id, location_id)["location"])
	match case_id:
		OCTOBER_CHAPTER.FIRST_CASE: note = OCTOBER_CHAPTER.visit_granary(state)
		OCTOBER_CHAPTER.NEXT_CASE: note = OCTOBER_CHAPTER.visit_market(state)
		NOVEMBER_CHAPTER.FIRST_CASE: note = NOVEMBER_CHAPTER.visit_castle(state)
		NOVEMBER_CHAPTER.THIRD_CASE: note = NOVEMBER_CHAPTER.visit_barracks(state)
		DECEMBER_CHAPTER.FIRST_CASE: note = DECEMBER_CHAPTER.visit_temple(state)
		DECEMBER_CHAPTER.THIRD_CASE: note = DECEMBER_CHAPTER.visit_barracks(state)
		JANUARY_CHAPTER.THIRD_CASE: note = JANUARY_CHAPTER.visit_market(state)
		FEBRUARY_CHAPTER.SECOND_CASE: note = FEBRUARY_CHAPTER.visit_granary(state)
		MARCH_CHAPTER.SECOND_CASE: note = MARCH_CHAPTER.visit_castle(state)
		MAY_CHAPTER.SECOND_CASE: note = MAY_CHAPTER.visit_market(state)
	if note.is_empty():
		return
	_autosave_with_notice("Запись приложена к делу.")
	_show_chapter_contact(case_id, location_id)

func _return_from_chapter_contact(case_id: String) -> void:
	_close_location_scene()
	var month := _field_visit_month(case_id)
	if not month.is_empty():
		_open_month_chapter_case(month, case_id)
	elif case_id == MAY_CHAPTER.SECOND_CASE:
		_open_month_chapter_case("may", case_id)
	elif case_id == MARCH_CHAPTER.SECOND_CASE:
		_open_month_chapter_case("march", case_id)
	elif case_id == FEBRUARY_CHAPTER.SECOND_CASE:
		_open_month_chapter_case("february", case_id)
	elif case_id == JANUARY_CHAPTER.THIRD_CASE:
		_open_january_case(case_id)
	elif case_id in [DECEMBER_CHAPTER.FIRST_CASE, DECEMBER_CHAPTER.THIRD_CASE]:
		_open_december_case(case_id)
	elif case_id in [NOVEMBER_CHAPTER.FIRST_CASE, NOVEMBER_CHAPTER.THIRD_CASE]:
		_open_november_case(case_id)
	else:
		_open_october_case(case_id)

func _begin_november_chapter() -> void:
	if not NOVEMBER_CHAPTER.begin(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("В Арден пришли первые морозы.")
	_set_secretary_page("november_chapter")

func _add_november_chapter() -> void:
	var complete := NOVEMBER_CHAPTER.is_complete(state)
	var current_week := NOVEMBER_CHAPTER.week(state)
	secretary_title.text = NOVEMBER_CHAPTER.TITLE
	if complete:
		secretary_title.text = "Итог первых недель ноября" if current_week == 2 else "Итог ноября"
	secretary_introduction.text = NOVEMBER_CHAPTER.date_caption(state)
	resolve_opening_button.hide()
	if complete:
		_add_secretary_text(NOVEMBER_CHAPTER.closing_scene(state)).name = "NovemberClosingScene"
		if NOVEMBER_CHAPTER.can_extend(state):
			_add_secretary_button("Продолжить до конца ноября", _extend_november_chapter)
		elif DECEMBER_CHAPTER.can_begin(state):
			_add_secretary_button("Начать декабрь", _begin_december_chapter)
		elif DECEMBER_CHAPTER.is_started(state):
			_add_secretary_page_link("К делам декабря", "december_chapter")
		if current_week == NOVEMBER_CHAPTER.FINAL_WEEK:
			_add_city_work_report("november")
	var arrival := ""
	match current_week:
		2: arrival = NOVEMBER_CHAPTER.frost_arrival(state)
		NOVEMBER_CHAPTER.FINAL_WEEK: arrival = NOVEMBER_CHAPTER.night_arrival(state)
	if not complete and not arrival.is_empty():
		_add_secretary_text(arrival).name = "NovemberArrival"
	var receipt_key := "november_night_receipt" if current_week == NOVEMBER_CHAPTER.FINAL_WEEK else "november_frost_receipt"
	var receipt := _available_record_link(receipt_key)
	if not receipt.is_empty():
		_add_secretary_button(receipt["caption"], _set_seal_dossier.bind(true, "november_chapter", receipt["id"]))
	var previous_cases: Array[Dictionary] = []
	var optional_pending := false
	for entry: Dictionary in NOVEMBER_CHAPTER.entries(state):
		if entry.has("record"):
			previous_cases.append(entry)
		else:
			_add_secretary_button(str(entry["title"]), _open_november_case.bind(entry["id"]))
			optional_pending = optional_pending or entry["id"] != NOVEMBER_CHAPTER.current_case_id(state)
	if NOVEMBER_CHAPTER.can_advance(state):
		if optional_pending:
			var pending_text := "Семьи у заставы всё ещё ждут решения о зимнем жилье."
			if current_week == NOVEMBER_CHAPTER.FINAL_WEEK:
				pending_text = "Комнаты придерживают до конца недели. Без ответа новые поручители отдадут их другим."
			_add_secretary_text(pending_text, Color("d9bd72"))
		var caption: String = {
			2: "Подвести итог первых недель",
			NOVEMBER_CHAPTER.FINAL_WEEK: "Подвести итог ноября"
		}.get(current_week, "К следующей неделе ноября")
		_add_secretary_button(caption, _advance_november_chapter)
	_add_chapter_history(previous_cases, _open_november_case)
	var obligations := CHAPTER_OBLIGATIONS.entries(state)
	if not obligations.is_empty():
		_add_secretary_page_link("Открытые дела · %d" % obligations.size(), "obligations")
	_add_secretary_page_link("← К итогам октября", "october_chapter")

func _open_november_case(case_id: String) -> void:
	if not secretary_panel.visible:
		_open_secretary()
	november_case_id = case_id
	_set_secretary_page("november_case")

func _add_november_case() -> void:
	if not _add_month_case(NOVEMBER_CHAPTER, november_case_id, "november", _choose_november_option):
		return
	if november_case_id == NOVEMBER_CHAPTER.FIRST_CASE and not NOVEMBER_CHAPTER.lada_note(state).is_empty():
		_add_secretary_button("Открыть список Лады", _set_seal_dossier.bind(true, "november_case", "november_lada_note"))
	if november_case_id == NOVEMBER_CHAPTER.THIRD_CASE and not NOVEMBER_CHAPTER.daren_note(state).is_empty():
		_add_secretary_button("Открыть записку Дарена", _set_seal_dossier.bind(true, "november_case", "november_daren_note"))

func _add_month_case(chapter: GDScript, case_id: String, month: String, choose: Callable) -> bool:
	var entry: Dictionary = chapter.case_for(state, case_id)
	secretary_title.text = str(entry.get("title", chapter.TITLE))
	var record: Dictionary = entry.get("record", {})
	secretary_introduction.text = chapter.caption_for_week(int(record.get("week", chapter.week(state))))
	if month.ends_with("1249") or month == "january1250":
		secretary_introduction.text += " · %d" % chapter.year(state)
	resolve_opening_button.hide()
	_add_secretary_page_link(_month_back_caption(month), month + "_chapter")
	if entry.is_empty():
		return false
	if not record.is_empty():
		_add_case_result(record, month.to_pascal_case() + "CaseResult")
	else:
		_add_secretary_text(str(entry["context"]))
		var contacts := _chapter_contacts(case_id)
		if SECONDARY_CHAPTER_CONTACTS.has(case_id):
			var pending := contacts.any(func(contact: Dictionary) -> bool: return _chapter_visit_available(case_id, contact["location"]))
			if pending:
				_add_secretary_text("Можно расспросить людей перед решением или принять его по тем сведениям, которые уже есть.", Color("d9bd72")).name = "ConvoyInvestigationGuide"
		for contact: Dictionary in contacts:
			var location: String = contact["location"]
			if _chapter_visit_available(case_id, location):
				var visit := _add_secretary_button(contact["caption"], _visit_chapter_contact.bind(case_id, location))
				if contact == DECEMBER_1249_CHAPTER.GRAIN_AUDIT:
					visit.name = "December1249GrainAuditVisit"
				elif contact == JANUARY_1250_CHAPTER.MARKET_CHECK:
					visit.name = "January1250MarketVisit"
				elif month in FIELD_VISIT_MONTHS:
					visit.name = month.to_pascal_case() + "Visit"
			elif SECONDARY_CHAPTER_CONTACTS.has(case_id) and not MONTHLY_CASE_BOOK.contact_note(state, chapter.FACT, contact).is_empty():
				_add_secretary_text(CHAPTER_CHECKED_NOTES[contact["note_key"]], Color("9db98a")).name = "ConvoyCheck" + location.capitalize()
		var options: Dictionary = entry["options"]
		if case_id == OCTOBER_1249_CHAPTER.FIRST_CASE and options.has("custom_plan"):
			_add_secretary_button("Распределить зерно вручную", _set_secretary_page.bind("october1249_reserve_plan")).name = "OpenReservePlan"
			options = options.duplicate()
			options.erase("custom_plan")
		_add_case_options(options, choose)
	var evidence := _available_record_link(case_id)
	if not evidence.is_empty():
		_add_secretary_button(evidence["caption"], _set_seal_dossier.bind(true, month + "_case", evidence["id"]))
	return true

func _add_reserve_plan() -> void:
	secretary_title.text = "Распределить зерно"
	secretary_introduction.text = "За неделю можно отмерить до шести мер. Разложите зерно по назначению и скрепите раскладку печатью."
	resolve_opening_button.hide()
	_add_secretary_page_link("← К вариантам выдачи", "october1249_case")
	for destination: String in RESERVE_DESTINATIONS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		secretary_case_body.add_child(row)
		var title := Label.new()
		title.text = RESERVE_DESTINATIONS[destination]
		title.modulate = RESERVE_COLORS[destination]
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(title)
		var less := Button.new()
		less.name = "Reserve" + destination.capitalize() + "Decrease"
		less.text = "−"
		less.tooltip_text = "Убрать одну меру"
		less.custom_minimum_size = Vector2(48, 48)
		less.pressed.connect(_adjust_reserve_plan.bind(destination, -1))
		row.add_child(less)
		var amount := Label.new()
		amount.add_theme_font_size_override("font_size", 22)
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		amount.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		amount.custom_minimum_size.x = 34
		row.add_child(amount)
		var more := Button.new()
		more.name = "Reserve" + destination.capitalize() + "Increase"
		more.text = "+"
		more.tooltip_text = "Назначить одну меру"
		more.custom_minimum_size = Vector2(48, 48)
		more.pressed.connect(_adjust_reserve_plan.bind(destination, 1))
		row.add_child(more)
		reserve_plan_rows[destination] = {"amount": amount, "less": less, "more": more}
	var meter := HBoxContainer.new()
	meter.name = "ReservePlanMeter"
	meter.add_theme_constant_override("separation", 6)
	secretary_case_body.add_child(meter)
	for _index in OCTOBER_RESERVE.WEEKLY_MEASURES:
		var measure := ColorRect.new()
		measure.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		measure.custom_minimum_size.y = 9
		meter.add_child(measure)
		reserve_plan_measures.append(measure)
	reserve_plan_status = _add_secretary_text("", Color("d9bd72"))
	reserve_plan_status.name = "ReservePlanStatus"
	_add_secretary_button("Сбросить раскладку", _reset_reserve_plan).name = "ResetReservePlan"
	reserve_plan_seal.show()
	_refresh_reserve_plan_controls()

func _refresh_reserve_plan_controls() -> void:
	var plan := OCTOBER_RESERVE.plan(state)
	var capacity := OCTOBER_RESERVE.capacity(state)
	var stock := int(state.resources.get("grain", 0))
	var allocated := int(plan["winter"]) + int(plan["villages"]) + int(plan["bakers"])
	var filled: Array[String] = []
	for destination: String in RESERVE_DESTINATIONS:
		var row: Dictionary = reserve_plan_rows[destination]
		var amount := int(plan[destination])
		row["amount"].text = str(amount)
		row["less"].disabled = amount == 0
		row["more"].disabled = allocated >= capacity
		for _unit in amount:
			filled.append(destination)
	for index in reserve_plan_measures.size():
		var measure := reserve_plan_measures[index]
		if index < filled.size():
			measure.color = RESERVE_COLORS[filled[index]]
			measure.tooltip_text = RESERVE_DESTINATIONS[filled[index]]
		else:
			measure.color = Color("3c4c43") if index < capacity else Color("202a25")
			measure.tooltip_text = "Свободная мера" if index < capacity else "Меры нет в амбаре"
	var available: Dictionary = OCTOBER_1249_CHAPTER.case_for(state, OCTOBER_1249_CHAPTER.FIRST_CASE)
	var option: Dictionary = available.get("options", {}).get("custom_plan", {})
	reserve_plan_seal.disabled = not option.get("enabled", false)
	reserve_plan_status.text = "Назначено %d из %d · в открытом запасе после печати %d" % [allocated, capacity, stock - allocated]
	var reason := str(option.get("reason", ""))
	if not reason.is_empty():
		reserve_plan_status.text += "\n" + reason

func _adjust_reserve_plan(destination: String, delta: int) -> void:
	var plan := OCTOBER_RESERVE.plan(state)
	plan[destination] = int(plan[destination]) + delta
	OCTOBER_RESERVE.set_plan(state, plan)
	_refresh_reserve_plan_controls()

func _reset_reserve_plan() -> void:
	OCTOBER_RESERVE.set_plan(state, {"winter": 0, "villages": 0, "bakers": 0})
	_refresh_reserve_plan_controls()

func _seal_reserve_plan() -> void:
	if not _choose_month_chapter_option("custom_plan", "october1249"):
		_refresh_reserve_plan_controls()

func _month_back_caption(month: String) -> String:
	var genitive: String = MONTH_CHAPTER_PAGES.get(month, {}).get("month_genitive", "")
	if genitive.is_empty():
		genitive = {"october": "октября", "november": "ноября", "december": "декабря", "january": "января"}.get(month, "")
	return "← К делам " + genitive

func _refresh_chapter_archive() -> void:
	chapter_archive_menu.visible = OCTOBER_CHAPTER.is_started(state)
	if not chapter_archive_menu.visible:
		return
	var popup := chapter_archive_menu.get_popup()
	popup.clear()
	for month: String in MONTH_CHAPTER_ORDER:
		var page: Dictionary = MONTH_CHAPTER_PAGES[month]
		var chapter: GDScript = page["chapter"]
		if chapter.is_started(state):
			_add_archive_month(popup, str(page["month"]).capitalize(), chapter.year(state), month + "_chapter")
	var early_months := [
		["Январь", "january_chapter", JANUARY_CHAPTER],
		["Декабрь", "december_chapter", DECEMBER_CHAPTER],
		["Ноябрь", "november_chapter", NOVEMBER_CHAPTER],
		["Октябрь", "october_chapter", OCTOBER_CHAPTER]
	]
	for entry: Array in early_months:
		var chapter: GDScript = entry[2]
		if chapter.is_started(state):
			var year := JANUARY_CHAPTER.year(state) if entry[1] == "january_chapter" else state.calendar.year
			_add_archive_month(popup, entry[0], year, entry[1])
	popup.add_separator()
	_add_archive_month(popup, "Итоги первой главы ·", state.calendar.year, "epilogue")

func _add_archive_month(popup: PopupMenu, month: String, year: int, page: String) -> void:
	var index := popup.item_count
	popup.add_item("%s %d" % [month, year])
	popup.set_item_metadata(index, page)

func _open_archived_chapter(index: int) -> void:
	_set_secretary_page(str(chapter_archive_menu.get_popup().get_item_metadata(index)))

func _add_chapter_history(previous_cases: Array[Dictionary], open_case: Callable) -> void:
	if previous_cases.is_empty():
		return
	_add_secretary_text("Принятые решения", Color("d9bd72"))
	previous_cases.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["record"]["sequence"]) > int(b["record"]["sequence"]))
	for entry: Dictionary in previous_cases:
		_add_secretary_button(str(entry["title"]) + " · решение записано", open_case.bind(entry["id"]))

func _choose_november_option(choice_id: String) -> void:
	if NOVEMBER_CHAPTER.choose(state, november_case_id, choice_id).is_empty():
		return
	_play_ui_sound("decision")
	_autosave_with_notice("Распоряжение записано.")
	_set_secretary_page("november_case")

func _advance_november_chapter() -> void:
	if not NOVEMBER_CHAPTER.advance(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Итог внесён в летопись." if NOVEMBER_CHAPTER.is_complete(state) else NOVEMBER_CHAPTER.date_caption(state))
	_set_secretary_page("november_chapter")

func _extend_november_chapter() -> void:
	if not NOVEMBER_CHAPTER.extend(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("С речных ворот принесли весть о ночном проходе.")
	_set_secretary_page("november_chapter")

func _begin_december_chapter() -> void:
	if not DECEMBER_CHAPTER.begin(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Наступил декабрь.")
	_set_secretary_page("december_chapter")

func _add_december_chapter() -> void:
	var complete := DECEMBER_CHAPTER.is_complete(state)
	var current_week := DECEMBER_CHAPTER.week(state)
	secretary_title.text = DECEMBER_CHAPTER.TITLE
	if complete:
		secretary_title.text = "Итоги декабря" if current_week == DECEMBER_CHAPTER.FINAL_WEEK else "Итог первых недель декабря"
	secretary_introduction.text = DECEMBER_CHAPTER.date_caption(state)
	resolve_opening_button.hide()
	if complete:
		_add_secretary_text(DECEMBER_CHAPTER.closing_scene(state)).name = "DecemberClosingScene"
		if DECEMBER_CHAPTER.can_continue(state):
			_add_secretary_button("Перейти к третьей неделе", _continue_december_chapter).name = "DecemberContinue"
		elif JANUARY_CHAPTER.can_begin(state):
			_add_secretary_button("Начать январь", _begin_january_chapter).name = "JanuaryBegin"
		elif JANUARY_CHAPTER.is_started(state):
			_add_secretary_page_link("К делам января", "january_chapter")
		if current_week == DECEMBER_CHAPTER.FINAL_WEEK:
			_add_city_work_report("december")
	elif current_week == 2:
		var arrival := DECEMBER_CHAPTER.round_arrival(state)
		if not arrival.is_empty():
			_add_secretary_text(arrival).name = "DecemberArrival"
		var receipt := _available_record_link("december_round_receipt")
		if not receipt.is_empty():
			_add_secretary_button(receipt["caption"], _set_seal_dossier.bind(true, "december_chapter", receipt["id"]))
	var previous_cases: Array[Dictionary] = []
	var optional_pending := false
	for entry: Dictionary in DECEMBER_CHAPTER.entries(state):
		if entry.has("record"):
			previous_cases.append(entry)
		else:
			_add_secretary_button(str(entry["title"]), _open_december_case.bind(entry["id"]))
			optional_pending = optional_pending or entry["id"] != DECEMBER_CHAPTER.current_case_id(state)
	if DECEMBER_CHAPTER.can_advance(state):
		if optional_pending:
			var pending_text := "Семьи у сушильни ещё ждут решения о зимнем жилье."
			if current_week == 3:
				pending_text = "Семьи уходят из сушильни. Если перейти к следующей неделе сейчас, зимнего жилья у них ещё не будет."
			_add_secretary_text(pending_text, Color("d9bd72"))
		var caption: String = {
			2: "Подвести итог двух недель",
			3: "К четвёртой неделе декабря",
			DECEMBER_CHAPTER.FINAL_WEEK: "Подвести итоги декабря"
		}.get(current_week, "К следующей неделе декабря")
		_add_secretary_button(caption, _advance_december_chapter).name = "DecemberAdvance"
	_add_chapter_history(previous_cases, _open_december_case)
	var obligations := CHAPTER_OBLIGATIONS.entries(state)
	if not obligations.is_empty():
		_add_secretary_page_link("Открытые дела · %d" % obligations.size(), "obligations")
	_add_secretary_page_link("← К итогам ноября", "november_chapter")

func _open_december_case(case_id: String) -> void:
	if not secretary_panel.visible:
		_open_secretary()
	december_case_id = case_id
	_set_secretary_page("december_case")

func _add_december_case() -> void:
	if not _add_month_case(DECEMBER_CHAPTER, december_case_id, "december", _choose_december_option):
		return
	if december_case_id in [DECEMBER_CHAPTER.FIRST_CASE, DECEMBER_CHAPTER.SECOND_CASE] and not DECEMBER_CHAPTER.luka_note(state).is_empty():
		_add_secretary_button("Открыть запись разговора с Лукой", _set_seal_dossier.bind(true, "december_case", "december_luka_note"))
	if december_case_id == DECEMBER_CHAPTER.THIRD_CASE and not DECEMBER_CHAPTER.daren_note(state).is_empty():
		_add_secretary_button("Открыть запись разговора с Дареном", _set_seal_dossier.bind(true, "december_case", "december_daren_note"))

func _choose_december_option(choice_id: String) -> void:
	if DECEMBER_CHAPTER.choose(state, december_case_id, choice_id).is_empty():
		return
	_play_ui_sound("decision")
	_autosave_with_notice("Распоряжение записано.")
	_set_secretary_page("december_case")

func _advance_december_chapter() -> void:
	if not DECEMBER_CHAPTER.advance(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Итог внесён в летопись." if DECEMBER_CHAPTER.is_complete(state) else DECEMBER_CHAPTER.date_caption(state))
	_set_secretary_page("december_chapter")

func _continue_december_chapter() -> void:
	if not DECEMBER_CHAPTER.continue_month(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice(DECEMBER_CHAPTER.date_caption(state))
	_set_secretary_page("december_chapter")

func _begin_january_chapter() -> void:
	if not JANUARY_CHAPTER.begin(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Наступил январь %d года." % JANUARY_CHAPTER.year(state))
	if secretary_panel.visible:
		_set_secretary_page("january_chapter")
	else:
		_open_secretary()

func _add_january_chapter() -> void:
	var complete := JANUARY_CHAPTER.is_complete(state)
	var current_week := JANUARY_CHAPTER.week(state)
	secretary_title.text = JANUARY_CHAPTER.TITLE
	if complete:
		secretary_title.text = "Итоги января" if current_week == JANUARY_CHAPTER.FINAL_WEEK else "Итоги первых недель января"
	secretary_introduction.text = "%s · %d" % [JANUARY_CHAPTER.date_caption(state), JANUARY_CHAPTER.year(state)]
	resolve_opening_button.hide()
	if complete:
		_add_secretary_text(JANUARY_CHAPTER.closing_scene(state)).name = "JanuaryClosingScene"
		if JANUARY_CHAPTER.can_continue(state):
			_add_secretary_button("Перейти к третьей неделе января", _continue_january_chapter).name = "JanuaryContinue"
		elif FEBRUARY_CHAPTER.can_begin(state):
			_add_secretary_button("Начать февраль", _begin_month_chapter.bind("february")).name = "FebruaryBegin"
		elif FEBRUARY_CHAPTER.is_started(state):
			_add_secretary_page_link("К делам февраля", "february_chapter")
		if current_week == JANUARY_CHAPTER.FINAL_WEEK:
			_add_city_work_report("january")
	elif current_week == 2:
		_add_secretary_text(JANUARY_CHAPTER.arrival(state)).name = "JanuaryArrival"
		_add_case_changes(JANUARY_CHAPTER.delivery_changes(state))
	elif current_week == JANUARY_CHAPTER.FINAL_WEEK:
		_add_secretary_text(JANUARY_CHAPTER.payday_arrival(state)).name = "JanuaryPaydayArrival"
		_add_case_changes(JANUARY_CHAPTER.payday_changes(state))
	var history: Array[Dictionary] = []
	var optional_pending := false
	for entry: Dictionary in JANUARY_CHAPTER.entries(state):
		if entry.has("record"):
			history.append(entry)
		else:
			_add_secretary_button(str(entry["title"]), _open_january_case.bind(entry["id"]))
			optional_pending = optional_pending or entry["id"] != JANUARY_CHAPTER.current_case_id(state)
	if JANUARY_CHAPTER.can_advance(state):
		if optional_pending:
			var pending := "Если закончить неделю сейчас, семьи, которым пришлось съехать, останутся без зимнего жилья."
			if current_week == 1:
				pending = "Если закончить неделю сейчас, жалоба на плату останется без ответа."
			_add_secretary_text(pending, Color("d9bd72"))
		var caption: String = {
			1: "Ко второй неделе января", 2: "Подвести итоги двух недель",
			3: "К четвёртой неделе января", JANUARY_CHAPTER.FINAL_WEEK: "Подвести итоги января"
		}[current_week]
		_add_secretary_button(caption, _advance_january_chapter).name = "JanuaryAdvance"
	if current_week == 2:
		_add_chapter_record_link("january_supply_receipt", "january_chapter")
	elif current_week == JANUARY_CHAPTER.FINAL_WEEK:
		_add_chapter_record_link("january_payday_receipt", "january_chapter")
	_add_chapter_history(history, _open_january_case)
	var obligations := CHAPTER_OBLIGATIONS.entries(state)
	if not obligations.is_empty():
		_add_secretary_page_link("Открытые дела · %d" % obligations.size(), "obligations")
	_add_secretary_page_link("← К итогам декабря", "december_chapter")

func _open_january_case(case_id: String) -> void:
	if not secretary_panel.visible:
		_open_secretary()
	january_case_id = case_id
	_set_secretary_page("january_case")

func _add_january_case() -> void:
	if not _add_month_case(JANUARY_CHAPTER, january_case_id, "january", _choose_january_option):
		return
	if january_case_id == JANUARY_CHAPTER.FIRST_CASE:
		_add_chapter_record_link("january_supply_receipt", "january_case")
	elif january_case_id == JANUARY_CHAPTER.THIRD_CASE:
		_add_chapter_record_link("january_payday_receipt", "january_case")
		if not JANUARY_CHAPTER.miron_note(state).is_empty():
			_add_secretary_button("Открыть запись разговора с Мироном", _set_seal_dossier.bind(true, "january_case", "january_miron_note"))

func _add_chapter_record_link(record_id: String, return_page: String) -> void:
	var receipt := _available_record_link(record_id)
	if not receipt.is_empty():
		_add_secretary_button(receipt["caption"], _set_seal_dossier.bind(true, return_page, receipt["id"]))

func _choose_january_option(choice_id: String) -> void:
	if JANUARY_CHAPTER.choose(state, january_case_id, choice_id).is_empty():
		return
	_play_ui_sound("decision")
	_autosave_with_notice("Распоряжение записано.")
	_set_secretary_page("january_case")

func _advance_january_chapter() -> void:
	if not JANUARY_CHAPTER.advance(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Итоги внесены в летопись." if JANUARY_CHAPTER.is_complete(state) else JANUARY_CHAPTER.date_caption(state))
	_set_secretary_page("january_chapter")

func _continue_january_chapter() -> void:
	if not JANUARY_CHAPTER.continue_month(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice(JANUARY_CHAPTER.date_caption(state))
	if secretary_panel.visible:
		_set_secretary_page("january_chapter")
	else:
		_open_secretary()

func _begin_month_chapter(month: String) -> void:
	var page: Dictionary = MONTH_CHAPTER_PAGES[month]
	var chapter: GDScript = page["chapter"]
	if not chapter.begin(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Наступил %s %d года." % [page["month"], chapter.year(state)])
	if secretary_panel.visible:
		_set_secretary_page(month + "_chapter")
	else:
		_open_secretary()

func _add_month_chapter(month: String) -> void:
	var page: Dictionary = MONTH_CHAPTER_PAGES[month]
	var chapter: GDScript = page["chapter"]
	var complete: bool = chapter.is_complete(state)
	var current_case: String = chapter.current_case_id(state)
	var entry: Dictionary = chapter.case_for(state, current_case)
	var is_winter := month in ["november1249", "december1249", "january1250"]
	secretary_title.text = "Итоги " + str(page["month_genitive"]) if complete else chapter.TITLE
	if complete and month == "january1250":
		secretary_title.text = "Итог Арденской летописи"
	secretary_introduction.text = "%s · %d" % [chapter.date_caption(state), chapter.year(state)]
	resolve_opening_button.hide()
	if is_winter and entry.has("options"):
		_add_secretary_button(str(entry["title"]), _open_month_chapter_case.bind(month, current_case)).name = "CurrentWinterCase"
		if chapter.week(state) <= 2:
			_add_secretary_text("Зерно без печати — %d   ·   Под зимней печатью — %d" % [
				int(state.resources.get("grain", 0)), state.winter_grain_remaining()
			], Color("d9bd72")).name = "CurrentWinterStock"
	if complete:
		if month == "january1250":
			_add_secretary_text(JANUARY_1250_CHAPTER.LAST.ending_caption(state), Color("d9bd72")).name = "CampaignEndingTitle"
		_add_secretary_text(chapter.closing_scene(state)).name = month.to_pascal_case() + "ClosingScene"
		if month == "june":
			_add_secretary_text("Конец первой книги", Color("d9bd72")).name = "FirstBookEndNotice"
		elif month == "august":
			_add_secretary_text("Летняя глава завершена", Color("d9bd72")).name = "SummerEndNotice"
		elif month == "december1249":
			_add_secretary_text("Летопись %d года завершена." % chapter.year(state), Color("d9bd72")).name = "YearEndNotice"
		var next_month := str(page.get("next", ""))
		if not next_month.is_empty():
			var next_page: Dictionary = MONTH_CHAPTER_PAGES[next_month]
			var next_chapter: GDScript = next_page["chapter"]
			if next_chapter.can_begin(state):
				_add_secretary_button("Начать " + str(next_page["month"]), _begin_month_chapter.bind(next_month)).name = next_month.to_pascal_case() + "Begin"
			elif next_chapter.is_started(state):
				_add_secretary_page_link("К делам " + str(next_page["month_genitive"]), next_month + "_chapter")
		elif month == "january1250":
			_add_secretary_text("Кампания завершена. Решения и ведомости доступны в летописи.", Color("d9bd72")).name = "CampaignEndNotice"
		_add_city_work_report(month)
	elif chapter.week(state) == 2:
		_add_secretary_text(chapter.arrival(state)).name = page["arrival_name"]
		_add_case_changes(chapter.trial_changes(state))
	if not is_winter and entry.has("options"):
		_add_secretary_button(str(entry["title"]), _open_month_chapter_case.bind(month, current_case))
	if chapter.can_advance(state):
		_add_month_chapter_advance_button(month)
	if chapter.week(state) == 2:
		_add_chapter_record_link(page["receipt"], month + "_chapter")
	var obligations := CHAPTER_OBLIGATIONS.entries(state)
	if not obligations.is_empty():
		_add_secretary_page_link("Открытые дела · %d" % obligations.size(), "obligations")
	var history: Array[Dictionary] = chapter.entries(state).filter(func(item: Dictionary) -> bool: return item.has("record"))
	_add_chapter_history(history, func(case_id: String): _open_month_chapter_case(month, case_id))
	_add_secretary_page_link(page["previous_label"], str(page["previous"]) + "_chapter")

func _add_city_work_report(month: String) -> void:
	_add_city_economy_report(month)
	var report := state.city_work_report(month)
	if report.is_empty():
		return
	var lines := PackedStringArray()
	for item: Variant in report:
		lines.append(str(item))
	_add_secretary_text("Городские работы", Color("d9bd72"))
	_add_secretary_text("\n".join(lines)).name = "CityWorkReport"

func _add_city_economy_report(month: String) -> void:
	var report := state.city_economy_report(month)
	if report.is_empty():
		return
	var caption := "Казна %d → %d  ·  Зерно %d → %d" % [report["gold_before"], report["gold_after"],
		report["grain_before"], report["grain_after"]]
	var expanded := expanded_city_receipts == month
	var toggle := _add_secretary_button(("▾ " if expanded else "▸ ") + caption, _toggle_city_economy_report.bind(month))
	toggle.name = "MonthlyEconomySummary"
	toggle.tooltip_text = "Показать или скрыть месячные поступления и расходы"
	if not expanded:
		return
	_add_economy_sources("Казна", report["gold_sources"])
	_add_economy_sources("Зерно", report["grain_sources"])
	if int(report.get("gold_unpaid", 0)) > 0:
		_add_secretary_text("Казна не покрыла весь расход. Без оплаты осталось монет — %d." % report["gold_unpaid"], Color("d9bd72"))
	if int(report.get("grain_unissued", 0)) > 0:
		_add_secretary_text("Запаса не хватило на всю выдачу. Не выдано мер — %d." % report["grain_unissued"], Color("d9bd72"))

func _add_economy_sources(resource_name: String, sources: Dictionary) -> void:
	var lines := PackedStringArray()
	for source: String in sources:
		lines.append("%s %+d" % [source, int(sources[source])])
	_add_secretary_text(resource_name + " · " + ", ".join(lines) if not lines.is_empty() else resource_name + " · без движения")

func _toggle_city_economy_report(month: String) -> void:
	expanded_city_receipts = "" if expanded_city_receipts == month else month
	_refresh_secretary_case()
	var toggle := secretary_case_body.get_node_or_null("MonthlyEconomySummary") as Button
	if toggle != null:
		toggle.grab_focus()

func _open_month_chapter_case(month: String, case_id: String) -> void:
	if not secretary_panel.visible:
		_open_secretary()
	month_case_id = case_id
	_set_secretary_page(month + "_case")

func _add_month_chapter_case(month: String) -> void:
	var page: Dictionary = MONTH_CHAPTER_PAGES[month]
	var chapter: GDScript = page["chapter"]
	if not _add_month_case(chapter, month_case_id, month, _choose_month_chapter_option.bind(month)):
		return
	if month_case_id == chapter.current_case_id(state) and chapter.can_advance(state):
		_add_month_chapter_advance_button(month)
	if month_case_id == chapter.FIRST_CASE:
		_add_chapter_record_link(page["receipt"], month + "_case")
	elif month_case_id == chapter.SECOND_CASE and page.has("note"):
		_add_chapter_record_link(page["note"], month + "_case")

func _choose_month_chapter_option(choice_id: String, month: String) -> bool:
	var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
	if chapter.choose(state, month_case_id, choice_id).is_empty():
		return false
	_play_ui_sound("decision")
	_autosave_with_notice("Распоряжение записано.")
	_set_secretary_page(month + "_case")
	return true

func _add_month_chapter_advance_button(month: String) -> void:
	var page: Dictionary = MONTH_CHAPTER_PAGES[month]
	var chapter: GDScript = page["chapter"]
	var captions := ["Ко второй неделе ", "К третьей неделе ", "К четвёртой неделе ", "Подвести итоги "]
	var caption: String = captions[chapter.week(state) - 1] + str(page["month_genitive"])
	if month in FIELD_VISIT_MONTHS:
		chapter_advance_button.name = month.to_pascal_case() + "Advance"
		chapter_advance_button.text = caption
		chapter_advance_button.show()
		return
	_add_secretary_button(caption, _advance_month_chapter.bind(month)).name = month.to_pascal_case() + "Advance"

func _advance_from_chapter_footer() -> void:
	if chapter_advance_button.is_visible_in_tree():
		_advance_month_chapter(secretary_page.get_slice("_", 0))

func _advance_month_chapter(month: String) -> void:
	var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
	if not chapter.advance(state):
		return
	_play_ui_sound("period")
	_autosave_with_notice("Итоги внесены в летопись." if chapter.is_complete(state) else chapter.date_caption(state))
	_set_secretary_page(month + "_chapter")

func _autosave_with_notice(notice: String) -> void:
	var error := _write_autosave()
	if error != OK:
		notice += " Автосохранение не записалось (%s)." % error_string(error)
	_refresh_ui(notice)

func _write_autosave() -> Error:
	var error := CampaignSaveService.save_campaign(state, _active_campaign_paths()["auto"])
	if error == OK:
		_capture_saved_progress()
	return error

func _open_chapter_obligations(return_page: String) -> void:
	obligations_return_page = return_page
	_set_secretary_page("obligations")

func _add_chapter_obligations() -> void:
	secretary_title.text = "Открытые дела"
	secretary_introduction.text = "Какие дела ещё ждут решения или исполнения."
	resolve_opening_button.visible = false
	var back := "← К осенним решениям" if obligations_return_page == "autumn_council" else "← К итогу главы"
	if obligations_return_page.ends_with("_chapter"):
		back = _month_back_caption(obligations_return_page.get_slice("_", 0))
	_add_secretary_page_link(back, obligations_return_page)
	for entry: Dictionary in CHAPTER_OBLIGATIONS.entries(state):
		secretary_case_body.add_child(HSeparator.new())
		_add_secretary_text(str(entry["title"]), Color("d9bd72"))
		_add_secretary_text(str(entry["text"]))

func _add_chapter_review() -> void:
	var entries := CHAPTER_REVIEW.entries(state)
	secretary_title.text = "Последние решения главы"
	secretary_introduction.text = "Выберите дело, чтобы открыть его. Разговоры и решения доступны до конца главы."
	resolve_opening_button.visible = false
	var finish := Button.new()
	finish.text = "Завершить главу" if entries.is_empty() else "Завершить главу без этих решений"
	finish.custom_minimum_size.y = 44
	finish.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	finish.pressed.connect(_on_advance_period.bind(true))
	secretary_case_body.add_child(finish)
	for entry: Dictionary in entries:
		_add_secretary_button(str(entry["title"]), _open_closing_case.bind(entry))

func _open_closing_case(entry: Dictionary, return_page: String = "finish_review") -> void:
	if entry["kind"] == "night_review":
		_open_night_review(return_page)
		return
	if entry["kind"] == "autumn_reserve":
		_open_granary_management()
		return
	if entry["kind"] == "miller_claim":
		_open_millers_claim(return_page)
		return
	if entry["kind"] == "contact":
		_visit_story_contact(str(entry["target"]), str(entry["person_id"]), str(entry["topic"]))
		return
	closing_case = entry
	closing_case_return = return_page
	selected_story_record.clear()
	_set_secretary_page("closing_case")

func _add_closing_case() -> void:
	if closing_case["kind"] == "hearing":
		_add_council_hearing()
		return
	secretary_title.text = "Последние решения главы"
	if closing_case_return == "agenda":
		secretary_title.text = str(closing_case["title"])
	secretary_introduction.text = ""
	resolve_opening_button.visible = false
	_add_secretary_page_link("← К делам канцелярии" if closing_case_return == "agenda" else "← К последним решениям", closing_case_return)
	_add_selected_story_result()
	match str(closing_case["kind"]):
		"event":
			var event_id := str(closing_case["target"])
			if event_id in state.story_timeline.available_events(state.calendar.cycle):
				_add_story_event_card(event_id)
		"family_debt": _add_family_debt()
		"family_letter": _add_family_letter()
		"opening_followup": _add_opening_followup()

func _add_choice_section(choices: Dictionary, selected_id: String, callback: Callable) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	secretary_case_body.add_child(row)
	for choice_id: String in choices:
		var button := Button.new()
		var option: Dictionary = choices[choice_id]
		var cost := RESOURCE_PRICE.caption({"gold": option.get("gold", option.get("cost", 0)), "grain": option.get("grain", 0)})
		var caption := "%s · %s" % [option["title"], "Без расходов" if cost.is_empty() else cost]
		if selected_id == choice_id:
			caption += " · выбрано"
		button.text = "%s\n%s" % [caption, option["description"]]
		button.custom_minimum_size = Vector2(0, 62)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = selected_id == choice_id
		button.pressed.connect(callback.bind(choice_id))
		row.add_child(button)

func _choose_funeral(plan_id: String) -> void:
	if state.opening_decision.choose_funeral(plan_id):
		_set_opening_step(1)

func _choose_grain(response_id: String) -> void:
	if state.opening_decision.choose_grain(response_id):
		_set_opening_step(2)

func _choose_funding(source: String) -> void:
	state.opening_decision.choose_funding(source)
	_refresh_secretary_case()
	if not resolve_opening_button.disabled:
		resolve_opening_button.grab_focus()
	else:
		secretary_close_button.grab_focus()

func _resolve_opening_decision() -> void:
	if not state.opening_decision.resolve(state):
		_refresh_ui("Не хватает выбранного источника средств или зерна")
		_refresh_secretary_case()
		return
	state.facts["opening_burial_pending"] = true
	_play_ui_sound("decision")
	_autosave_with_notice("Распоряжения подписаны.")
	_resume_opening_burial()

func _resume_opening_burial() -> bool:
	var decision := state.opening_decision
	if not state.facts.get("opening_burial_pending", false) or decision.status != OpeningDecision.Status.RESOLVED \
			or not OpeningDecision.FUNERAL_PLANS.has(decision.funeral_plan):
		return false
	if not secretary_panel.visible:
		_open_secretary()
	_set_secretary_page("opening_receipt")
	intro_overlay.show_burial(decision.funeral_plan)
	return true

func _finish_burial() -> void:
	state.facts.erase("opening_burial_pending")
	state.facts["burial_seen"] = true
	_autosave_with_notice("Похороны завершились.")
	_set_secretary_page("opening_receipt")

func _add_opening_receipt() -> void:
	secretary_title.text = "Распоряжения подписаны"
	secretary_introduction.text = "Похороны завершились. Марек принёс запись о том, что вы подписали до службы."
	resolve_opening_button.hide()
	_add_secretary_text(state.opening_decision.observed_outcome).name = "StoryResult"
	if state.opening_followup.status == OpeningFollowup.Status.AVAILABLE:
		var caption := "Поговорить с Аделой" if state.opening_followup.actor_id == "spouse" else "Поговорить с Ладой"
		_add_secretary_button(caption, _open_opening_conversation)
	_add_secretary_button("К карте Ардена", _leave_first_decisions)
	var reactions := state.opening_decision.observed_reactions(state)
	if not reactions.is_empty():
		var toggle := Button.new()
		toggle.text = "Как приняли распоряжения"
		toggle.alignment = HORIZONTAL_ALIGNMENT_LEFT
		toggle.custom_minimum_size.y = 44
		toggle.toggle_mode = true
		secretary_case_body.add_child(toggle)
		var details := _add_secretary_text("\n\n".join(reactions))
		details.hide()
		toggle.toggled.connect(func(expanded: bool): details.visible = expanded)

func _leave_first_decisions() -> void:
	_close_secretary()
	if guide_button.is_visible_in_tree():
		guide_button.grab_focus()

func _opening_result_text() -> String:
	var lines: Array[String] = [state.opening_decision.observed_outcome]
	lines.append_array(state.opening_decision.observed_reactions(state))
	return "\n".join(lines)

func _on_building_selected(building: CityBuilding) -> void:
	if selected_building != null:
		selected_building.set_highlighted(false)
	selected_building = building
	if building.building_id == &"castle":
		castle_section = "council"
		people_list_open = false
	selected_building.set_highlighted(true)
	camera_rig.focus_on(building.focus_point())
	building_panel.visible = true
	secretary_panel.visible = false
	modal_shade.visible = true
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	var show_battle := building.building_id == &"barracks" and state.army.status != ArmyState.BattleStatus.NONE and not state.is_campaign_complete()
	if show_battle:
		_ensure_battle_view()
		battle_view.show()
		interface_root.hide()
	else:
		_hide_battle_view()
	var show_overview := not show_battle and building.building_id != &"embassy"
	building_picture.visible = show_overview
	building_title.visible = show_overview
	building_status.visible = show_overview
	building_description.visible = show_overview
	building_close_button.text = "← В локацию" if management_from_location else "← К городу"
	building_close_button.grab_focus()
	building_title.text = building.display_name
	building_context.text = "ПОГРАНИЧНОЕ СТОЛКНОВЕНИЕ" if show_battle else _building_context(building.building_id)
	if show_overview:
		var location_id := String(building.building_id)
		building_picture.texture = _location_artwork(location_id, LOCATION_CATALOG.definition(location_id))
	building_status.text = building.building_status
	building_description.text = building.description
	_refresh_building_actions()
	_layout_building_panel()
	building_scroll.scroll_vertical = 0
	_reveal_panel(building_panel, not show_battle)

func _reveal_panel(panel: Control, animate_scale: bool = true) -> void:
	if panel_tween != null and panel_tween.is_running():
		panel_tween.kill()
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.975, 0.975) if animate_scale else Vector2.ONE
	panel.modulate.a = 0.0
	panel_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if animate_scale:
		panel_tween.tween_property(panel, "scale", Vector2.ONE, 0.18)
	panel_tween.tween_property(panel, "modulate:a", 1.0, 0.16)

func _building_context(building_id: StringName) -> String:
	return {
		&"castle": "ВЛАСТЬ И УПРАВЛЕНИЕ",
		&"keep": "АРХИВ И ПОСЛЕДНИЙ РУБЕЖ",
		&"barracks": "ГАРНИЗОН И ОБОРОНА",
		&"smithy": "РЕМЕСЛО И ВООРУЖЕНИЕ",
		&"granary": "ЗАПАСЫ И СНАБЖЕНИЕ",
		&"market": "ТОРГОВЛЯ И ГОРОЖАНЕ",
		&"temple": "ОБЩИНА И ЗДОРОВЬЕ",
		&"embassy": "СОСЕДНИЕ ГОСУДАРСТВА",
		&"school": "ОБРАЗОВАНИЕ И ЗНАНИЯ"
	}.get(building_id, "ГОРОДСКОЙ ОБЪЕКТ")

func _on_illustrated_building_selected(building_id: StringName, open_battle: bool = false) -> void:
	_play_ui_sound("click")
	var show_battle := building_id == &"barracks" and state.army.status != ArmyState.BattleStatus.NONE \
		and (open_battle or not NOVEMBER_CHAPTER.is_started(state))
	if LOCATION_CATALOG.has_location(String(building_id)) and not show_battle:
		_open_location_scene(String(building_id))
		return
	for child: Node in get_children():
		if child is CityBuilding and (child as CityBuilding).building_id == building_id:
			if building_id != &"barracks" or state.army.status == ArmyState.BattleStatus.NONE:
				illustrated_map.focus_on(building_id)
			_on_building_selected(child as CityBuilding)
			return

func _open_location_scene(location_id: String) -> void:
	var definition: Dictionary = LOCATION_CATALOG.definition(location_id)
	if definition.is_empty():
		return
	illustrated_map.hold_view()
	selected_location_id = location_id
	management_from_location = false
	building_panel.visible = false
	_hide_battle_view()
	secretary_panel.visible = false
	modal_shade.visible = false
	var texture := _location_artwork(location_id, definition)
	var title := str(definition["title"])
	var hotspots := definition.get("hotspots", {}) as Dictionary
	var people: Array[String] = state.conversations.people_at(location_id, state)
	var profiles: Dictionary = {}
	for person_id: String in people:
		profiles[person_id] = state.conversations.profile(person_id, state)
	location_scene.configure(location_id, title, texture, hotspots, people, state.characters, profiles)
	location_scene.visible = true
	_play_ui_sound("click")

func _location_artwork(location_id: String, definition: Dictionary) -> Texture2D:
	var path := str(definition.get("texture", ""))
	if not path.is_empty():
		return load(path) as Texture2D
	return illustrated_map.preview_for(StringName(location_id))

func _close_location_scene() -> void:
	var previous_location := selected_location_id
	location_scene.close_dialogue()
	location_scene.visible = false
	location_scene.set_navigation_enabled(true)
	selected_location_id = ""
	management_from_location = false
	illustrated_map.visible = true
	if previous_location.is_empty() or interface_root.focus_behavior_recursive == Control.FOCUS_BEHAVIOR_DISABLED:
		return
	if not illustrated_map.restore_marker_focus(previous_location):
		var fallback := tracked_task_button if tracked_task_button.visible and not tracked_task_button.disabled else cases_button
		fallback.grab_focus()

func _open_character_dialogue(person_id: String, requested_topic: String = "") -> void:
	if not location_scene.visible or person_id not in state.conversations.people_at(selected_location_id, state):
		return
	var main_case := _current_month_case_id()
	var visit := _chapter_contact(main_case, selected_location_id)
	if requested_topic.is_empty() and visit.get("person") == person_id and _chapter_visit_available(main_case, selected_location_id):
		_show_chapter_contact(main_case, selected_location_id)
		return
	var cases: Array[Dictionary] = state.conversations.decision_cases(person_id, state)
	var case_data := _find_dialogue_case(cases, requested_topic)
	if case_data.is_empty() and not cases.is_empty():
		case_data = cases[0]
	_show_character_dialogue(person_id, case_data, "", cases, state.conversations.begin_visit(person_id, state))
	_play_ui_sound("click")

func _choose_character_dialogue(person_id: String, option_id: String) -> void:
	if not location_scene.dialogue_layer.visible or location_scene.active_person != person_id:
		return
	var cases: Array[Dictionary] = state.conversations.decision_cases(person_id, state)
	var chosen_case := _find_dialogue_case(cases, option_id)
	if not chosen_case.is_empty() and str(chosen_case["id"]) != location_scene.active_case_id:
		return
	var response: String = state.conversations.choose(state, person_id, option_id)
	if response.is_empty():
		return
	if person_id not in state.conversations.people_at(selected_location_id, state):
		location_scene.remove_person(person_id)
	if option_id.begins_with("winter_"):
		tracked_task_id = "winter"
	elif option_id.begins_with("relief_"):
		tracked_task_id = "relief"
	elif chosen_case.get("id") == WITNESS_HOUSEHOLD.CASE_ID:
		tracked_task_id = "witness"
	if option_id in ["relief_weigh", "relief_read_receipt", "witness_listen", "witness_ask_yarina", "witness_read_reply"]:
		var updated: Array[Dictionary] = state.conversations.decision_cases(person_id, state)
		var next_contact := WITNESS_HOUSEHOLD.next_contact(state, person_id) if option_id == "witness_ask_yarina" else {}
		var next_action := {}
		if option_id == "relief_weigh" and (LOWLAND_RELIEF.tracking(state).get("stops", []) as Array).size() > 1:
			next_action = {"caption": "Сравнить перевозчиков на карте", "callback": _show_task_on_map.bind("relief")}
		elif option_id == "witness_read_reply":
			next_action = _investigation_dialogue_followup(WITNESS_HOUSEHOLD.CASE_ID, option_id)
		_show_character_dialogue(person_id, _find_dialogue_case(updated, location_scene.active_case_id), response, updated, "", next_contact, next_action)
		if option_id.begins_with("witness_"):
			_autosave_with_notice("Запись обновлена.")
		else:
			_refresh_ui("Запись обновлена.")
		_play_ui_sound("click")
		return
	if chosen_case.is_empty():
		_show_character_dialogue(person_id, _find_dialogue_case(cases, location_scene.active_case_id), response, cases)
		_play_ui_sound("click")
		return
	var remaining: Array[Dictionary] = state.conversations.decision_cases(person_id, state)
	var case_id := str(chosen_case["id"])
	var next_action := _investigation_dialogue_followup(case_id, option_id)
	var canonical := CharacterConversations.STORY_EVENT_CONTACTS.has(case_id)
	var result_text := response if canonical or case_id in [WINTER_CONVOY.CASE_ID, WITNESS_HOUSEHOLD.CASE_ID, "witness_hearing"] else ""
	var story_receipt := {}
	if canonical:
		var record: Dictionary = state.story_timeline.resolved[case_id]
		story_receipt = {"title": record["choice_title"]}
	_show_character_dialogue(person_id, {}, result_text, remaining, "", {}, next_action, story_receipt)
	_play_ui_sound("decision")
	_autosave_with_notice("Решение записано в летописи.")

func _investigation_dialogue_followup(case_id: String, option_id: String) -> Dictionary:
	if case_id == "granary_roof" and not WINTER_CONVOY.tracking(state).is_empty():
		tracked_task_id = "winter"
		return {"caption": "Открыть дело о зимнем обозе", "callback": _show_winter_search}
	var record_link := _available_record_link(case_id)
	if not record_link.is_empty():
		return {"caption": record_link["caption"], "callback": _open_case_evidence.bind(record_link["id"])}
	if case_id != WINTER_CONVOY.CASE_ID:
		return {}
	if option_id.begins_with(WINTER_CONVOY.TESTIMONY_PREFIX):
		var evidence_id := str(WINTER_EVIDENCE.get(state.facts.get("bridge_testimony", ""), ""))
		if evidence_id.is_empty():
			return {"caption": "Вернуться к накладной", "callback": _open_winter_evidence.bind("convoy_receipt")}
		return {"caption": "Открыть запись о показании", "callback": _open_winter_evidence.bind(evidence_id)}
	if state.can_govern() and WINTER_CONVOY.samuil_present(state):
		return {"caption": "К Самуилу в храм", "callback": _visit_samuil}
	return {"caption": "Проверить дату встречи", "callback": _show_winter_search}

func _find_dialogue_case(cases: Array[Dictionary], topic: String) -> Dictionary:
	if not topic.is_empty():
		for case_data: Dictionary in cases:
			if case_data["id"] == topic or case_data["options"].has(topic):
				return case_data
	return {}

func _show_character_dialogue(person_id: String, case_data: Dictionary, answer: String, cases: Array[Dictionary], introduction: String = "", next_contact: Dictionary = {}, next_action: Dictionary = {}, receipt: Dictionary = {}) -> void:
	if receipt.is_empty() and case_data.is_empty() and (answer.is_empty() or location_scene.active_case_id.is_empty()):
		receipt = state.conversations.latest_decision(person_id)
	var other_cases: Array[Dictionary] = []
	for entry: Dictionary in cases:
		if entry["id"] != case_data.get("id", ""):
			other_cases.append(entry)
	if case_data.get("id") == WITNESS_HOUSEHOLD.CASE_ID:
		next_contact = WITNESS_HOUSEHOLD.next_contact(state, person_id)
	var view := {
		"case": case_data,
		"introduction": introduction,
		"questions": state.conversations.question_options(person_id, state),
		"receipt": receipt,
		"answer": answer,
		"next_contact": next_contact,
		"next_action": next_action,
		"can_reply": state.can_govern(),
		"other_cases": other_cases
	}
	var profile: Dictionary = state.conversations.profile(person_id, state).duplicate()
	if state.calendar.cycle <= 2 and state.facts.get("prologue_met_%s" % person_id, false):
		match person_id:
			"secretary":
				profile["prompt"] = "Марек, с которым вы говорили у храма, перенёс книгу отца в канцелярию. Он держит её под рукой, пока старосты ждут ответа."
			"radomir":
				profile["prompt"] = "Радомир сдержал слово, данное у храма. Караулы не меняются до конца похорон, а воевода принёс список людей на воротах."
			"spouse":
				profile["prompt"] = "Адела вернулась из храма к детям. Она ждёт, что вы исполните её просьбу и зайдёте к ним перед приёмом."
	location_scene.show_dialogue(person_id, state.characters[person_id], profile, view)

func _open_location_management(location_id: String) -> void:
	for child: Node in get_children():
		if child is CityBuilding and String((child as CityBuilding).building_id) == location_id:
			management_from_location = true
			location_scene.set_navigation_enabled(false)
			_on_building_selected(child as CityBuilding)
			return

func _open_granary_management() -> void:
	_close_secretary()
	_open_location_scene("granary")
	_open_location_management("granary")

func _on_modal_shade_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if building_panel.visible:
			_close_building_panel()
		elif secretary_panel.visible:
			_close_secretary()

func _ensure_battle_view() -> void:
	if battle_view != null: return
	var battle_script := load("res://world/illustrated_battle_view.gd")
	battle_view = battle_script.new() as Control
	battle_view.visible = false
	battle_view.z_index = 65
	battle_view.connect("friendly_unit_selected", _on_battle_unit_selected)
	battle_view.connect("deployment_lane_selected", _on_battle_deployment_lane_selected)
	battle_view.connect("enemy_target_selected", _on_battle_enemy_target_selected)
	battle_view.connect("combat_cell_selected", _on_battle_combat_cell_selected)
	battle_view.connect("turn_playback_finished", _finish_battle_playback)
	battle_view.connect("combat_sound_requested", _play_ui_sound)
	var layer := building_panel.get_parent()
	layer.add_child(battle_view)
	layer.move_child(battle_view, building_panel.get_index())
	battle_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _hide_battle_view() -> void:
	interface_root.show()
	battle_movement_planning = false
	battle_confirming_withdrawal = false
	if battle_playing_turn:
		building_actions.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
		building_actions.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	battle_playing_turn = false
	if battle_view != null:
		battle_view.hide()
		battle_view.cancel_playback()
		battle_view.set_movement_planning(false)
		_set_battle_field_input(true)

func _on_battle_unit_selected(unit_id: String) -> void:
	if battle_playing_turn or state.is_campaign_complete():
		return
	battle_movement_planning = false
	selected_army_unit = unit_id
	if building_panel.visible and selected_building != null and selected_building.building_id == &"barracks":
		_refresh_building_actions()
		building_scroll.set_deferred("scroll_vertical", 0)

func _on_battle_deployment_lane_selected(lane: int) -> void:
	if not state.is_campaign_complete() and state.army.redeploy(selected_army_unit, lane):
		_refresh_building_actions()

func _on_battle_enemy_target_selected(target_id: String) -> void:
	if battle_playing_turn or battle_movement_planning or state.is_campaign_complete():
		return
	if state.army.set_order_target(selected_army_unit, target_id):
		_play_ui_sound("click")
		_refresh_building_actions()
		building_scroll.set_deferred("scroll_vertical", 0)

func _on_battle_combat_cell_selected(cell: Vector2i) -> void:
	if not battle_movement_planning or battle_playing_turn or state.is_campaign_complete():
		return
	if state.army.plan_movement(selected_army_unit, cell):
		_play_ui_sound("click")
		_set_battle_movement_planning(false)

func _refresh_building_actions() -> void:
	battle_primary_button.visible = false
	battle_order_status.visible = false
	for child in building_actions.get_children():
		building_actions.remove_child(child)
		child.queue_free()
	if selected_building == null:
		return
	if state.is_campaign_complete():
		var record := Label.new()
		record.text = "Кампания завершена. Итоговые решения доступны в летописи."
		record.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(record)
		return
	if selected_building.building_id == &"barracks" and (state.can_govern() or _battle_in_progress()):
		_add_army_actions()
		return
	if not state.can_govern():
		var illness := Label.new()
		illness.text = "Князь болен. Осматривать сведения можно после восстановления; действующие стройки, указы и поручения продолжают исполняться. Осталось периодов: %d." % state.incapacitated_periods
		illness.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		illness.modulate = Color("e0a96b")
		building_actions.add_child(illness)
		return
	if selected_building.building_id == &"castle":
		var show_overview := castle_section != "people"
		building_picture.visible = show_overview
		building_status.visible = show_overview
		building_description.visible = show_overview
		_add_castle_navigation()
		if castle_section == "council": _add_council_actions()
		elif castle_section == "policies": _add_policy_actions()
		elif castle_section == "justice": _add_justice_actions()
		else: _add_people_actions()
		return
	if selected_building.building_id == &"embassy":
		_add_diplomacy_actions()
		return
	if selected_building.building_id == &"granary":
		if not state.calendar.is_demo_complete() and state.story_timeline.has_autumn_grain_commitment(state):
			_add_autumn_grain_actions()
		if OCTOBER_1249_CHAPTER.is_started(state):
			_add_october_reserve_actions()
	var project_id := _project_for_building(selected_building.building_id)
	if not project_id.is_empty():
		_add_development_actions(project_id)
	if selected_building.building_id == &"school":
		_add_technology_actions()
	if selected_building.building_id == &"granary":
		var heading := Label.new()
		heading.text = "ДЕЛО О НЕХВАТКЕ ЗЕРНА"
		heading.modulate = Color("d9bd72")
		building_actions.add_child(heading)
		var crisis_text := Label.new()
		crisis_text.text = state.grain_crisis.status_text(state.calendar.cycle)
		crisis_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(crisis_text)
		if state.grain_crisis.stage == GrainCrisis.Stage.REPORTED:
			for delegate_id: String in GrainCrisis.DELEGATES:
				var delegate: Dictionary = GrainCrisis.DELEGATES[delegate_id]
				var button := Button.new()
				var duration := "1 период" if delegate["duration"] == 1 else "%d периода" % delegate["duration"]
				button.text = "Поручить: %s · %s\n%s" % [delegate["name"], duration, delegate["assignment"]]
				button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				button.alignment = HORIZONTAL_ALIGNMENT_LEFT
				button.custom_minimum_size.y = 54
				button.pressed.connect(_assign_grain_investigation.bind(delegate_id))
				building_actions.add_child(button)
		elif state.grain_crisis.stage == GrainCrisis.Stage.FINDINGS_READY:
			var record := Button.new()
			record.text = "Принять отчёт к сведению"
			record.pressed.connect(_read_grain_report)
			building_actions.add_child(record)
	else:
		var inspect_button := Button.new()
		inspect_button.text = "Осмотреть объект"
		inspect_button.disabled = not state.can_start_long_term_work()
		inspect_button.pressed.connect(_inspect_selected_building)
		building_actions.add_child(inspect_button)

func _add_autumn_grain_actions() -> void:
	var reserved := state.story_timeline.autumn_reserved_grain(state)
	var target := StoryTimeline.RURAL_GRAIN_SHARE
	var heading := Label.new()
	heading.text = "Грамота Гаврилы · отложено %d из %d мер" % [reserved, target]
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	heading.modulate = Color("d9bd72")
	building_actions.add_child(heading)
	var context := Label.new()
	context.text = "Отложенное зерно сразу вычитается из общего запаса. Осенью его передадут дворам из списка."
	context.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	building_actions.add_child(context)
	if reserved == target:
		return
	var available := state.story_timeline.autumn_reserve_available(state)
	var reserve := Button.new()
	reserve.name = "AutumnGrainReserve"
	reserve.text = "Отложить · %s" % RESOURCE_PRICE.caption({"grain": available}) if available > 0 else "Отложить зерно · свободного зерна нет"
	reserve.disabled = available == 0
	reserve.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reserve.custom_minimum_size.y = 42
	reserve.pressed.connect(_reserve_autumn_grain.bind(available))
	building_actions.add_child(reserve)
	if available > 1:
		var reserve_one := Button.new()
		reserve_one.text = "Отложить только одну меру"
		reserve_one.custom_minimum_size.y = 42
		reserve_one.pressed.connect(_reserve_autumn_grain.bind(1))
		building_actions.add_child(reserve_one)

func _add_october_reserve_actions() -> void:
	var stock := Label.new()
	stock.name = "WinterGrainStock"
	stock.text = "Открытый запас · %d\nОпечатано на зиму · %d" % [int(state.resources.get("grain", 0)), state.winter_grain_remaining()]
	stock.modulate = Color("d9bd72")
	building_actions.add_child(stock)
	var entry := OCTOBER_1249_CHAPTER.case_for(state, OCTOBER_1249_CHAPTER.FIRST_CASE)
	if entry.get("options", {}).has("custom_plan"):
		var plan := Button.new()
		plan.name = "GranaryReservePlan"
		plan.text = "К раскладке зерна"
		plan.custom_minimum_size.y = 42
		plan.pressed.connect(_open_reserve_from_granary)
		building_actions.add_child(plan)

func _open_reserve_from_granary() -> void:
	_close_building_panel()
	_close_location_scene()
	_open_month_chapter_case("october1249", OCTOBER_1249_CHAPTER.FIRST_CASE)
	_set_secretary_page("october1249_reserve_plan")

func _reserve_autumn_grain(amount: int) -> void:
	if not state.story_timeline.reserve_autumn_grain(state, amount):
		return
	_play_ui_sound("decision")
	_refresh_ui("Зерно отложено для дворов из списка Гаврилы.")
	_refresh_building_actions()
	var reserve := building_actions.get_node_or_null("AutumnGrainReserve") as Button
	if reserve != null and not reserve.disabled:
		reserve.grab_focus()
	else:
		building_close_button.grab_focus()

func _project_for_building(building_id: StringName) -> String:
	return {&"granary": "granary", &"smithy": "smithy", &"market": "housing", &"temple": "clinic", &"school": "school"}.get(building_id, "")

func _add_development_actions(project_id: String) -> void:
	var definition: Dictionary = DevelopmentState.PROJECTS[project_id]
	var level := int(state.development.levels.get(project_id, 0))
	var heading := Label.new()
	heading.text = "%s · уровень %d" % [definition["title"], level]
	heading.modulate = Color("d9bd72")
	building_actions.add_child(heading)
	var can_plan_work := state.can_start_long_term_work()
	var benefit: String = {
		"housing": "Новый уровень приносит 2 дополнительные монеты в месяц.",
		"granary": "Новый уровень сохраняет 2 дополнительные меры зерна в месяц.",
		"school": "Новый уровень даёт 3 очка исследования и 1 монету в месяц."
	}.get(project_id, "")
	if can_plan_work and not benefit.is_empty():
		var explanation := Label.new()
		explanation.text = benefit
		explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(explanation)
	if not can_plan_work:
		var archive := Label.new()
		archive.text = "Летопись завершена. Здесь можно посмотреть состояние работ."
		archive.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(archive)
	if state.development.active_projects.has(project_id):
		var project: Dictionary = state.development.active_projects[project_id]
		var workers := int(project["workers"])
		var progress := Label.new()
		progress.text = "Ход работ: %d/%d · работников %d" % [project["progress"], project["target"], workers]
		if can_plan_work:
			var months := ceili(float(int(project["target"]) - int(project["progress"])) / maxi(1, workers))
			progress.text += "\nПримерно %d мес. при текущем темпе" % months if workers > 0 else "\nРаботы ждут назначения работников"
			progress.text += " · свободно %d" % state.development.available_workers()
		progress.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(progress)
		if can_plan_work:
			var workforce := HBoxContainer.new()
			building_actions.add_child(workforce)
			for delta: int in [-5, 5]:
				var button := Button.new()
				button.text = "−5 работников" if delta < 0 else "+5 работников"
				button.disabled = (delta < 0 and workers < 5) or (delta > 0 and state.development.available_workers() < 5)
				button.pressed.connect(_change_project_workers.bind(project_id, delta))
				workforce.add_child(button)
	elif can_plan_work:
		var start := Button.new()
		start.text = "Начать строительство\n" + RESOURCE_PRICE.caption(definition)
		var shortfall := RESOURCE_PRICE.shortfall(definition, state.resources.merged({"gold": state.state_treasury}))
		if not shortfall.is_empty():
			start.text += "\n" + shortfall
		start.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		start.custom_minimum_size.y = 42
		start.disabled = not state.development.can_start(state, project_id)
		start.pressed.connect(_start_project.bind(project_id))
		building_actions.add_child(start)
	building_actions.add_child(HSeparator.new())

func _start_project(project_id: String) -> void:
	if state.development.start(state, project_id):
		_refresh_ui("Строительство начато. Рабочих можно перераспределять прямо здесь.")
		_refresh_building_actions()

func _change_project_workers(project_id: String, delta: int) -> void:
	if state.can_start_long_term_work() and state.development.change_workers(project_id, delta):
		_refresh_ui("Число работников на проекте изменено.")
		_refresh_building_actions()

func _add_technology_actions() -> void:
	var heading := Label.new()
	heading.text = "ИССЛЕДОВАНИЯ"
	heading.modulate = Color("d9bd72")
	building_actions.add_child(heading)
	if not state.technology.active_research.is_empty():
		var technology_id := state.technology.active_research
		var technology: Dictionary = TechnologyState.TECHNOLOGIES[technology_id]
		var active := Label.new()
		active.text = "%s · %d из %d очков исследования · +%d в месяц" % [technology["title"], state.technology.progress, technology["cost"], state.technology.monthly_output(state)]
		active.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(active)
	elif state.can_start_long_term_work():
		for technology_id: String in TechnologyState.TECHNOLOGIES:
			if technology_id in state.technology.unlocked: continue
			var technology: Dictionary = TechnologyState.TECHNOLOGIES[technology_id]
			var description := Label.new()
			description.text = "%s — %s" % [technology["title"], technology["description"]]
			description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			description.modulate = Color("b9c2b3")
			building_actions.add_child(description)
			var start := Button.new()
			var months := ceili(float(technology["cost"]) / state.technology.monthly_output(state))
			start.text = "Исследовать · около %d мес. при текущем темпе" % months
			start.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			start.pressed.connect(_start_research.bind(technology_id))
			building_actions.add_child(start)
	if not state.technology.unlocked.is_empty():
		var unlocked := Label.new()
		var names: Array[String] = []
		for technology_id: String in state.technology.unlocked: names.append(str(TechnologyState.TECHNOLOGIES[technology_id]["title"]))
		unlocked.text = "Внедрено: " + ", ".join(names)
		unlocked.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(unlocked)
	building_actions.add_child(HSeparator.new())

func _start_research(technology_id: String) -> void:
	if state.technology.start(state, technology_id):
		_refresh_ui("Исследование начато. Его скорость зависит от уровня школы.")
		_refresh_building_actions()

func _add_castle_navigation() -> void:
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 6)
	building_actions.add_child(navigation)
	for section: String in ["council", "people", "policies", "justice"]:
		var button := Button.new()
		button.text = {"council": "Совет", "people": "Люди", "policies": "Правила", "justice": "Суд"}[section]
		button.disabled = castle_section == section
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_set_castle_section.bind(section))
		navigation.add_child(button)
	building_actions.add_child(HSeparator.new())

func _set_castle_section(section: String) -> void:
	castle_section = section
	people_list_open = false
	_refresh_building_actions()
	if section == "people":
		building_actions.get_node("PeoplePicker").call_deferred("grab_focus")

func _add_people_actions() -> void:
	var heading := Label.new()
	heading.text = "ЛЮДИ ВОКРУГ ВЛАСТИ"
	heading.modulate = Color("d9bd72")
	building_actions.add_child(heading)
	if not state.characters.has(selected_person) or selected_person not in PEOPLE_ORDER:
		selected_person = "spouse"
	var person: CharacterState = state.characters[selected_person]
	var picker := _people_button("Свернуть список ↑" if people_list_open else "Выбрать человека ↓")
	picker.name = "PeoplePicker"
	picker.pressed.connect(_toggle_people_list)
	building_actions.add_child(picker)
	if people_list_open:
		for person_id: String in PEOPLE_ORDER:
			if not state.characters.has(person_id):
				continue
			var candidate := state.characters[person_id] as CharacterState
			var item := _people_button(candidate.display_name + (" · открыта карточка" if person_id == selected_person else ""))
			item.pressed.connect(_select_person.bind(person_id))
			building_actions.add_child(item)
		return

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _card_style())
	building_actions.add_child(card)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	card.add_child(margin)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	margin.add_child(content)
	var name_label := Label.new()
	name_label.text = person.display_name
	name_label.add_theme_font_size_override("font_size", 22)
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(name_label)
	var role := Label.new()
	role.text = str(PEOPLE_ROLES.get(selected_person, "Участник княжеского двора"))
	role.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	role.modulate = Color("c7d0c3")
	content.add_child(role)
	var relation := Label.new()
	relation.text = "Наблюдаемое отношение: %s" % _visible_relationship(person)
	relation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	relation.modulate = Color("d9bd72")
	content.add_child(relation)
	content.add_child(HSeparator.new())
	var memory_heading := Label.new()
	memory_heading.text = "ЧТО ЭТОТ ЧЕЛОВЕК ПОМНИТ"
	memory_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	memory_heading.modulate = Color("b9c2b3")
	content.add_child(memory_heading)
	if person.memories.is_empty():
		var empty := Label.new()
		empty.text = "Заметных личных решений между вами пока не было."
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(empty)
	else:
		var first := maxi(0, person.memories.size() - 3)
		for index in range(person.memories.size() - 1, first - 1, -1):
			var memory: Dictionary = person.memories[index]
			var line := Label.new()
			line.text = "Ход %d · %s" % [int(memory.get("cycle", 0)), str(memory.get("summary", ""))]
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			content.add_child(line)

func _people_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size.y = 44
	return button

func _toggle_people_list() -> void:
	people_list_open = not people_list_open
	_refresh_building_actions()
	building_actions.get_node("PeoplePicker").call_deferred("grab_focus")

func _select_person(person_id: String) -> void:
	selected_person = person_id
	people_list_open = false
	_refresh_building_actions()
	building_actions.get_node("PeoplePicker").call_deferred("grab_focus")

func _visible_relationship(person: CharacterState) -> String:
	if person.resentment >= 15 or person.trust <= -12:
		return "Открытое недоверие. У этого человека есть причины действовать против вас."
	if person.resentment >= 6 or person.trust < 0:
		return "Настороженность. Прежние решения ещё помнят."
	if person.trust >= 28 and person.respect >= 25:
		return "Устойчивая личная и политическая опора."
	if person.trust >= 12 or person.respect >= 18:
		return "Рабочее доверие, которое ещё можно потерять."
	return "Вы присматриваетесь друг к другу."

func _add_policy_actions() -> void:
	var heading := Label.new()
	heading.text = "ПРАВИЛА КНЯЖЕСТВА"
	heading.modulate = Color("d9bd72")
	building_actions.add_child(heading)
	var note := Label.new()
	note.text = "Указы действуют со следующего месячного расчёта. Реакции людей зависят от их положения и интересов."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	building_actions.add_child(note)
	for category_id: String in GovernancePolicy.CATEGORIES:
		var category: Dictionary = GovernancePolicy.CATEGORIES[category_id]
		var current := str(state.policies.active[category_id])
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _card_style())
		building_actions.add_child(card)
		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 14)
		margin.add_theme_constant_override("margin_top", 12)
		margin.add_theme_constant_override("margin_right", 14)
		margin.add_theme_constant_override("margin_bottom", 14)
		card.add_child(margin)
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 7)
		margin.add_child(content)
		var sphere := Label.new()
		sphere.text = str(category["sphere"])
		sphere.modulate = Color("d9bd72")
		content.add_child(sphere)
		var category_label := Label.new()
		category_label.text = str(category["title"])
		category_label.add_theme_font_size_override("font_size", 19)
		category_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		content.add_child(category_label)
		var question := Label.new()
		question.text = str(category["question"])
		question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		question.modulate = Color("b9c2b3")
		content.add_child(question)
		var active_rule := Label.new()
		active_rule.text = "Действует: %s\n%s" % [category["options"][current], category["descriptions"][current]]
		active_rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		active_rule.add_theme_stylebox_override("normal", _active_rule_style())
		content.add_child(active_rule)
		for option_id: String in category["options"]:
			if option_id == current: continue
			var button := Button.new()
			button.text = "%s\n%s" % [category["options"][option_id], category["descriptions"][option_id]]
			button.custom_minimum_size = Vector2(0, 58)
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			button.pressed.connect(_enact_policy.bind(category_id, option_id))
			content.add_child(button)

func _active_rule_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.18, 0.10, 0.92)
	style.border_color = Color("8da567")
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	style.content_margin_left = 10
	style.content_margin_top = 8
	style.content_margin_right = 10
	style.content_margin_bottom = 8
	return style

func _enact_policy(category_id: String, option_id: String) -> void:
	if state.policies.enact(state, category_id, option_id):
		_refresh_ui("Новый указ вступил в силу: %s" % GovernancePolicy.CATEGORIES[category_id]["options"][option_id])
		_refresh_building_actions()

func _add_justice_actions() -> void:
	var heading := Label.new()
	heading.text = "СУД И ТЮРЬМА · %d/%d МЕСТ" % [state.justice.prisoners, state.justice.prison_capacity]
	heading.modulate = Color("d9bd72")
	building_actions.add_child(heading)
	_add_authority_actions()
	var cases := state.justice.available_cases()
	if cases.is_empty():
		var empty := Label.new()
		empty.text = "Неразобранных дел сейчас нет."
		building_actions.add_child(empty)
		return
	for case_id: String in cases:
		var court_case: Dictionary = JusticeState.CASES[case_id]
		var title := Label.new()
		title.text = "%s · %s" % [court_case["name"], court_case["charge"]]
		title.add_theme_font_size_override("font_size", 17)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(title)
		var evidence := Label.new()
		evidence.text = "Доказательства: %s" % court_case["evidence"]
		evidence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		evidence.modulate = Color("b9c2b3")
		building_actions.add_child(evidence)
		for option_id: String in court_case["options"]:
			var button := Button.new()
			button.text = str(court_case["options"][option_id])
			button.disabled = not state.justice.can_judge(case_id, option_id)
			button.pressed.connect(_judge_case.bind(case_id, option_id))
			building_actions.add_child(button)
		building_actions.add_child(HSeparator.new())

func _add_authority_actions() -> void:
	var eligible := COURT_AUTHORITY.eligible_people(state)
	if eligible.is_empty():
		return
	var heading := Label.new()
	heading.text = "Распоряжения о чиновниках"
	heading.add_theme_font_size_override("font_size", 18)
	building_actions.add_child(heading)
	for person_id: String in eligible:
		var person := state.characters[person_id] as CharacterState
		var label := Label.new()
		label.text = "%s · %s" % [person.display_name, COURT_AUTHORITY.status_text(state, person_id)]
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(label)
		var actions := COURT_AUTHORITY.options(state, person_id)
		for action_id: String in actions:
			var action: Dictionary = actions[action_id]
			var button := Button.new()
			button.text = str(action["title"])
			button.tooltip_text = str(action["context"])
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			button.disabled = not action["enabled"]
			button.pressed.connect(_confirm_authority_action.bind(person_id, action_id))
			building_actions.add_child(button)
		building_actions.add_child(HSeparator.new())

func _confirm_authority_action(person_id: String, action_id: String) -> void:
	var action: Dictionary = COURT_AUTHORITY.options(state, person_id).get(action_id, {})
	if not action.get("enabled", false):
		return
	if authority_confirmation == null:
		authority_confirmation = ConfirmationDialog.new()
		authority_confirmation.ok_button_text = "Подтвердить приказ"
		authority_confirmation.cancel_button_text = "Отмена"
		authority_confirmation.confirmed.connect(_apply_authority_action)
		add_child(authority_confirmation)
	authority_selected_person = person_id
	authority_selected_action = action_id
	var person := state.characters[person_id] as CharacterState
	authority_confirmation.title = str(action["title"])
	authority_confirmation.dialog_text = "%s\n%s" % [person.display_name, action["context"]]
	authority_confirmation.popup_centered(Vector2i(520, 200))

func _apply_authority_action() -> void:
	var result := COURT_AUTHORITY.choose(state, authority_selected_person, authority_selected_action)
	if result.is_empty():
		return
	_refresh_ui(result)
	_refresh_building_actions()
	var outcome := Label.new()
	outcome.text = result
	outcome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outcome.modulate = Color("e8ca8b")
	building_actions.add_child(outcome)
	building_actions.move_child(outcome, 0)

func _judge_case(case_id: String, option_id: String) -> void:
	if state.justice.judge(state, case_id, option_id):
		_refresh_ui(state.justice.outcome(case_id))
		_refresh_building_actions()

func _add_diplomacy_actions() -> void:
	if selected_neighbor.is_empty():
		selected_neighbor = "north_march" if JULY_CHAPTER.is_started(state) else "velgrad"
	var selection := HBoxContainer.new()
	building_actions.add_child(selection)
	var picker := OptionButton.new()
	picker.name = "DiplomacyNeighborPicker"
	picker.custom_minimum_size.y = 42
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var names := {"velgrad": "Велеград", "sarna": "Сарна", "north_march": "Северная марка"}
	for id: String in DiplomacyState.NEIGHBORS:
		var index := picker.item_count
		picker.add_item(names[id])
		picker.set_item_metadata(index, id)
		if id == selected_neighbor:
			picker.select(index)
	picker.item_selected.connect(func(index: int): _select_diplomacy_neighbor(str(picker.get_item_metadata(index))))
	selection.add_child(picker)
	var treasury := Label.new()
	treasury.name = "DiplomacyTreasury"
	treasury.text = "Казна %d" % state.state_treasury
	treasury.modulate = Color("d9bd72")
	treasury.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	selection.add_child(treasury)
	var tabs := TabBar.new()
	tabs.name = "DiplomacyTabs"
	tabs.add_tab("Торговля")
	tabs.add_tab("Переговоры")
	tabs.current_tab = diplomacy_tab
	tabs.tab_changed.connect(_select_diplomacy_tab)
	building_actions.add_child(tabs)
	if not diplomacy_feedback.is_empty():
		var feedback := Label.new()
		feedback.name = "DiplomacyFeedback"
		feedback.text = diplomacy_feedback
		feedback.modulate = Color("e8ca8b")
		feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(feedback)
	var neighbor_id := selected_neighbor
	var neighbor: Dictionary = DiplomacyState.NEIGHBORS[neighbor_id]
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _card_style())
	building_actions.add_child(card)
	var card_margin := MarginContainer.new()
	card_margin.add_theme_constant_override("margin_left", 14)
	card_margin.add_theme_constant_override("margin_top", 12)
	card_margin.add_theme_constant_override("margin_right", 14)
	card_margin.add_theme_constant_override("margin_bottom", 14)
	card.add_child(card_margin)
	var card_content := VBoxContainer.new()
	card_content.add_theme_constant_override("separation", 7)
	card_margin.add_child(card_content)
	var title := Label.new()
	title.text = "%s · %s" % [neighbor["name"], state.diplomacy.relation_label(neighbor_id)]
	title.add_theme_font_size_override("font_size", 18)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card_content.add_child(title)
	_add_diplomatic_terms(card_content, neighbor_id)
	if diplomacy_tab == 0:
		_add_diplomacy_trade(card_content, neighbor_id, neighbor["goods"])
	else:
		_add_diplomacy_negotiations(card_content, neighbor_id, neighbor)

func _add_diplomacy_negotiations(card_content: VBoxContainer, neighbor_id: String, neighbor: Dictionary) -> void:
	var leader := Label.new()
	leader.text = str(neighbor["leader"])
	leader.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	leader.modulate = Color("d9bd72")
	card_content.add_child(leader)
	var profile := Label.new()
	profile.text = "%s\nИзвестно о войске: %s" % [neighbor["character"], state.diplomacy.known_strength(neighbor_id)]
	profile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	profile.modulate = Color("b9c2b3")
	card_content.add_child(profile)
	if int(state.diplomacy.intelligence.get(neighbor_id, 0)) >= 1:
		var intent := Label.new()
		intent.text = "Их интерес: %s\nИх опасение: %s" % [neighbor["goal"], neighbor["fear"]]
		intent.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		intent.modulate = Color("c7d0c3")
		card_content.add_child(intent)
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 4)
	card_content.add_child(actions)
	var spy := Button.new()
	spy.text = "Разведать\n%s" % RESOURCE_PRICE.caption({"gold": DiplomacyState.SPY_COST})
	spy.tooltip_text = "Разведка уточняет силы соседа. Нужен назначенный советник по разведке или осведомитель."
	if int(state.diplomacy.intelligence.get(neighbor_id, 0)) >= DiplomacyState.MAX_INTELLIGENCE:
		spy.tooltip_text = "Сведения об этом соседе уже собраны."
	spy.disabled = not state.diplomacy.can_spy(state, neighbor_id)
	spy.pressed.connect(_spy_neighbor.bind(neighbor_id))
	actions.add_child(spy)
	var threaten := Button.new()
	threaten.text = "Надавить"
	threaten.tooltip_text = "Можно потребовать уступки в цене. Угроза осложнит отношения с соседом."
	threaten.pressed.connect(_threaten_neighbor.bind(neighbor_id))
	actions.add_child(threaten)
	var sabotage := Button.new()
	sabotage.text = "Диверсия\n%s" % RESOURCE_PRICE.caption({"gold": DiplomacyState.SABOTAGE_COST})
	sabotage.tooltip_text = "Нужны подробные сведения. Действия разведки могут сорвать сотрудничество."
	sabotage.disabled = not state.diplomacy.can_sabotage(state, neighbor_id)
	sabotage.pressed.connect(_sabotage_neighbor.bind(neighbor_id))
	actions.add_child(sabotage)

func _add_diplomacy_trade(card_content: VBoxContainer, neighbor_id: String, goods: Dictionary) -> void:
	for good_id: String in goods:
		var trade := Button.new()
		var price := {"gold": state.diplomacy.pack_price(neighbor_id, good_id)}
		var shortfall := RESOURCE_PRICE.shortfall(price, {"gold": state.state_treasury})
		trade.text = "Купить 10 ед. %s · %s" % [_resource_name(good_id), RESOURCE_PRICE.caption(price)]
		trade.disabled = not shortfall.is_empty()
		if trade.disabled:
			trade.text += "\n" + shortfall
		trade.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		trade.custom_minimum_size.y = 42
		trade.pressed.connect(_buy_diplomatic_pack.bind(neighbor_id, good_id))
		card_content.add_child(trade)
	var offer := state.diplomacy.export_offer(state, neighbor_id)
	if offer.is_empty():
		return
	var sale := Button.new()
	sale.name = "DiplomaticExportOffer"
	sale.text = "Продать %d ед. %s · получить %s" % [offer["quantity"], _resource_name(offer["good_id"]),
		RESOURCE_PRICE.caption({"gold": offer["gold"]})]
	sale.custom_minimum_size.y = 42
	sale.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var stock := int(state.resources.get(offer["good_id"], 0))
	sale.tooltip_text = "В запасе %d ед. %s. Одна поставка этому покупателю за месяц." % [stock, _resource_name(offer["good_id"])]
	var restriction := str(offer["reason"])
	sale.disabled = not restriction.is_empty()
	if offer.has("sold_for"):
		sale.text = "Продано %d ед. %s · получено %s\nПоставка за этот месяц записана" % [offer["quantity"],
			_resource_name(offer["good_id"]), RESOURCE_PRICE.caption({"gold": offer["sold_for"]})]
		sale.add_theme_color_override("font_disabled_color", Color("d9bd72"))
	elif sale.disabled:
		sale.text += "\n" + restriction
	sale.pressed.connect(_sell_diplomatic_pack.bind(neighbor_id))
	card_content.add_child(sale)

func _select_diplomacy_tab(index: int) -> void:
	diplomacy_tab = index
	_refresh_building_actions()
	var tabs := building_actions.get_node_or_null("DiplomacyTabs") as TabBar
	if tabs != null:
		tabs.grab_focus()

func _select_diplomacy_neighbor(neighbor_id: String) -> void:
	selected_neighbor = neighbor_id
	diplomacy_feedback = ""
	_refresh_building_actions()
	var picker := building_actions.find_child("DiplomacyNeighborPicker", true, false) as OptionButton
	if picker != null:
		picker.grab_focus()

func _add_diplomatic_terms(container: VBoxContainer, neighbor_id: String) -> void:
	if neighbor_id != "north_march":
		return
	var charter: Dictionary = state.facts.get("august_charter", {})
	var compact: Dictionary = state.facts.get("july_compact", {})
	var current := compact if charter.is_empty() else charter
	var summary := str(current.get("summary", ""))
	var fair: Dictionary = state.facts.get("september1249_fair", {})
	if not fair.is_empty() and charter.get("signed", false):
		summary = "Срок пропусков закончился после первого осеннего торга. Использовано %d из %d арденских пропусков." % [
			int(fair.get("agreed_quota_used", 0)), int(charter.get("quota", 0))]
	if summary.is_empty():
		return
	var terms := Label.new()
	terms.name = "NorthernAgreementTerms"
	terms.text = summary
	terms.modulate = Color("e8ca8b")
	terms.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	container.add_child(terms)

func _resource_name(good_id: String) -> String:
	return {"grain": "зерна", "wood": "древесины", "tools": "инструментов", "worked_iron": "железа", "weapons": "оружия"}.get(good_id, good_id)

func _buy_diplomatic_pack(neighbor_id: String, good_id: String) -> void:
	var price := state.diplomacy.pack_price(neighbor_id, good_id)
	if state.diplomacy.buy_pack(state, neighbor_id, good_id):
		_set_diplomacy_feedback("Получено 10 ед. %s · оплачено %s." % [_resource_name(good_id), RESOURCE_PRICE.caption({"gold": price})])

func _sell_diplomatic_pack(neighbor_id: String) -> void:
	var sale := state.diplomacy.sell_pack(state, neighbor_id)
	if not sale.is_empty():
		_set_diplomacy_feedback("Продано %d ед. %s · получено %s." % [sale["quantity"], _resource_name(sale["good_id"]),
			RESOURCE_PRICE.caption({"gold": sale["gold"]})])

func _spy_neighbor(neighbor_id: String) -> void:
	if state.diplomacy.spy(state, neighbor_id):
		_set_diplomacy_feedback("В донесении указаны силы соседа: %s." % state.diplomacy.known_strength(neighbor_id))

func _threaten_neighbor(neighbor_id: String) -> void:
	if state.diplomacy.threaten(state, neighbor_id):
		var succeeded := state.diplomacy.last_action(neighbor_id) == "threat_succeeded"
		var result := "Сосед снизил цены. Отношения ухудшились." if succeeded else "Сосед отказался уступить. Отношения ухудшились."
		_set_diplomacy_feedback(result)

func _sabotage_neighbor(neighbor_id: String) -> void:
	if state.diplomacy.sabotage(state, neighbor_id):
		_set_diplomacy_feedback("Действия разведки ухудшили отношения. Часть сведений о соседе потеряна.")

func _set_diplomacy_feedback(message: String) -> void:
	_autosave_with_notice(message)
	diplomacy_feedback = notice_label.text
	_refresh_building_actions()

func _add_army_actions() -> void:
	if state.army.status == ArmyState.BattleStatus.NONE:
		var quiet := Label.new()
		quiet.text = "Боевого приказа нет. Разведка и решения на северной границе могут открыть столкновение."
		quiet.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(quiet)
		return
	var active_units := state.army.active_unit_ids()
	if selected_army_unit not in active_units and not active_units.is_empty():
		selected_army_unit = active_units[0]
	battle_view.refresh(state.army, selected_army_unit)
	battle_view.set_movement_planning(battle_movement_planning)
	if battle_confirming_withdrawal:
		_add_battle_withdrawal_confirmation()
		return
	building_context.text = "ИТОГ БОЯ"
	if state.army.status == ArmyState.BattleStatus.DEPLOYMENT:
		building_context.text = "РАССТАНОВКА"
		battle_primary_button.text = "Начать бой"
		battle_primary_button.disabled = false
		battle_primary_button.visible = true
		battle_order_status.text = "Выберите отряд и место на поле. Если оно занято, отряды поменяются местами."
		battle_order_status.modulate = Color("f5d490")
		battle_order_status.visible = true
		_add_selected_army_orders()
	elif state.army.status == ArmyState.BattleStatus.FIGHTING:
		building_context.text = "ХОД %d ИЗ %d" % [state.army.turn, ArmyState.TURN_LIMIT]
		battle_primary_button.text = "Завершить ход"
		battle_primary_button.disabled = battle_movement_planning or not state.army.ready_to_resolve()
		battle_primary_button.visible = true
		var waiting := PackedStringArray()
		for unit_id: String in state.army.waiting_unit_ids():
			waiting.append(ArmyState.UNIT_NAMES[unit_id])
		battle_order_status.text = "Все приказы готовы." if waiting.is_empty() else "Ждут приказа: %s." % ", ".join(waiting)
		battle_order_status.modulate = Color("a9d8a6") if waiting.is_empty() else Color("f5d490")
		if battle_movement_planning:
			battle_order_status.text = "Выберите подсвеченную клетку. Отряд пойдёт туда в конце хода."
			battle_order_status.modulate = Color("f5d490")
		elif not state.army.battle_log.is_empty():
			battle_order_status.text = _battle_round_caption(state.army.battle_log.back()) + "\n" + battle_order_status.text
		battle_order_status.visible = true
		_add_selected_army_orders()
	if _battle_in_progress() and not state.can_govern():
		battle_order_status.text = "Воевода командует, пока князь болен.\n" + battle_order_status.text
	var stage: String = {
		ArmyState.BattleStatus.VICTORY: "Победа",
		ArmyState.BattleStatus.DEFEAT: "Поражение",
		ArmyState.BattleStatus.RETREATED: "Войско отступило"
	}.get(state.army.status, "")
	var terrain := Label.new()
	terrain.text = "%s · провиант %d" % [state.army.terrain.capitalize(), state.army.supplies] if stage.is_empty() else stage
	terrain.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	building_actions.add_child(terrain)
	if state.army.status == ArmyState.BattleStatus.VICTORY:
		var explanation := Label.new()
		explanation.text = "Два вражеских отряда покинули поле. Нападение сорвано." if state.army.victory_reason == "enemy_broke" else "Дружина удержала рубеж до конца боя."
		explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(explanation)
	elif state.army.status == ArmyState.BattleStatus.RETREATED and state.facts.get("northern_ordered_withdrawal", false):
		var explanation := Label.new()
		explanation.text = "Воевода отвёл войско к заставам по вашему приказу. Переправа осталась без арденского прикрытия."
		explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		building_actions.add_child(explanation)
	if battle_save_error != OK:
		var error := Label.new()
		error.text = "Автосохранение не записалось. Сохраните кампанию через меню."
		error.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		error.modulate = Color("e8b190")
		building_actions.add_child(error)
	if state.army.status in [ArmyState.BattleStatus.DEPLOYMENT, ArmyState.BattleStatus.FIGHTING]:
		var objective := Label.new()
		objective.text = state.army.objective_text()
		objective.tooltip_text = state.army.defence_orders_text()
		objective.mouse_filter = Control.MOUSE_FILTER_PASS
		objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		objective.modulate = Color("c7d0c3")
		building_actions.add_child(objective)
	if not state.army.battle_log.is_empty():
		_add_battle_round(state.army.battle_log.back())
	if _battle_in_progress() and not battle_movement_planning:
		var withdrawal := Button.new()
		withdrawal.name = "BattleWithdrawalButton"
		withdrawal.text = "Отвести войско"
		withdrawal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		withdrawal.custom_minimum_size.y = 42
		withdrawal.pressed.connect(_set_battle_withdrawal_confirmation.bind(true))
		building_actions.add_child(withdrawal)

func _add_battle_withdrawal_confirmation() -> void:
	building_context.text = "ОТВОД ВОЙСКА"
	battle_primary_button.text = "Подтвердить отвод"
	battle_primary_button.disabled = false
	battle_primary_button.show()
	battle_order_status.text = "Этот приказ завершит бой. Войско отойдёт к заставам, а переправа останется без прикрытия."
	battle_order_status.modulate = Color("f5d490")
	battle_order_status.show()
	var cancel := Button.new()
	cancel.name = "BattleWithdrawalCancel"
	cancel.text = "Отменить отвод"
	cancel.custom_minimum_size.y = 44
	cancel.pressed.connect(_set_battle_withdrawal_confirmation.bind(false))
	building_actions.add_child(cancel)
	cancel.grab_focus()

func _set_battle_field_input(enabled: bool) -> void:
	battle_view.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED if enabled else Control.MOUSE_BEHAVIOR_DISABLED
	battle_view.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED if enabled else Control.FOCUS_BEHAVIOR_DISABLED

func _set_battle_withdrawal_confirmation(enabled: bool) -> void:
	if battle_playing_turn or not _battle_in_progress():
		return
	battle_confirming_withdrawal = enabled
	battle_movement_planning = false
	_set_battle_field_input(not enabled)
	_refresh_building_actions()
	if not enabled:
		battle_view.focus_selected_unit()

func _withdraw_army() -> void:
	if not state.army.withdraw_from_battle():
		return
	battle_confirming_withdrawal = false
	_set_battle_field_input(true)
	state.facts["northern_ordered_withdrawal"] = true
	battle_save_error = _write_autosave()
	_refresh_ui("Воевода отвёл войско от переправы.")
	_refresh_building_actions()
	building_close_button.grab_focus()

func _battle_round_caption(round_record: Dictionary) -> String:
	return "Ход %d · наши потери %d · потери врага %d" % [
		round_record["turn"], _loss_total(round_record["friendly_losses"]), _loss_total(round_record["enemy_losses"])
	]

func _add_battle_round(round_record: Dictionary) -> void:
	var summary := Button.new()
	summary.name = "BattleRoundSummary"
	summary.text = "Разбор хода %d" % round_record["turn"] if _battle_in_progress() else _battle_round_caption(round_record)
	summary.tooltip_text = "Показать исполненные приказы и потери по отрядам"
	summary.toggle_mode = true
	summary.alignment = HORIZONTAL_ALIGNMENT_LEFT
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.custom_minimum_size.y = 42
	summary.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	building_actions.add_child(summary)
	var details := Label.new()
	details.name = "BattleRoundDetails"
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.text = _battle_round_details(round_record)
	details.hide()
	building_actions.add_child(details)
	summary.toggled.connect(func(expanded: bool):
		details.visible = expanded
		if expanded:
			building_scroll.call_deferred("ensure_control_visible", details)
	)

func _battle_round_details(round_record: Dictionary) -> String:
	var targets: Dictionary = round_record.get("order_targets", {})
	var movements: Dictionary = round_record.get("movements", {})
	var orders: Dictionary = round_record.get("orders", {})
	var lines := PackedStringArray()
	for unit_id: String in ArmyState.UNIT_NAMES:
		var order := str(orders.get(unit_id, ""))
		if order.is_empty():
			continue
		var title := str(ArmyState.ORDERS[unit_id].get(order, ArmyState.REPOSITION_TITLE))
		if movements.has(unit_id):
			var destination: Array = movements[unit_id]["to"]
			title += " → " + ArmyState.cell_caption(Vector2i(destination[0], destination[1]))
		var target := str(targets.get(unit_id, ""))
		if not target.is_empty():
			title += " → " + str(state.army.enemy.get(target, {}).get("name", target))
		lines.append("%s · %s" % [ArmyState.UNIT_NAMES[unit_id], title])
	var losses := PackedStringArray()
	for side: String in ["friendly_losses", "enemy_losses"]:
		for unit_id: String in round_record[side]:
			var lost := int(round_record[side][unit_id])
			if lost > 0:
				var name := str(ArmyState.UNIT_NAMES.get(unit_id, state.army.enemy.get(unit_id, {}).get("name", unit_id)))
				losses.append("%s −%d" % [name, lost])
	lines.append("Потери · " + (", ".join(losses) if not losses.is_empty() else "нет"))
	return "\n".join(lines)

func _add_selected_army_orders() -> void:
	var unit: Dictionary = state.army.friendly.get(selected_army_unit, {})
	if unit.is_empty() or int(unit["count"]) <= 0:
		return
	var caption := Label.new()
	caption.text = "%s\n%d бойцов · дух %d · усталость %d\n%s" % [
		ArmyState.UNIT_NAMES[selected_army_unit], unit["count"], unit["morale"], unit["fatigue"],
		ArmyState.cell_caption(state.army.formation_cell(selected_army_unit))
	]
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.modulate = Color("d9bd72")
	building_actions.add_child(caption)
	if state.army.status == ArmyState.BattleStatus.DEPLOYMENT:
		var deployment := HBoxContainer.new()
		building_actions.add_child(deployment)
		for depth: int in [1, 2, 3]:
			var depth_button := Button.new()
			depth_button.text = "%d %s" % [depth, "линия" if depth == 1 else "линии"]
			depth_button.disabled = int(unit["depth"]) == depth
			depth_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			depth_button.pressed.connect(_deploy_unit.bind(selected_army_unit, depth))
			deployment.add_child(depth_button)
		return

	var forecast := Label.new()
	forecast.name = "BattleSelectionBrief"
	var current_order := state.army.order_forecast(selected_army_unit)
	forecast.text = _army_forecast_text(current_order)
	if battle_movement_planning:
		forecast.text = "На задней линии меньше потерь от натиска, но слабее атака."
	elif current_order.get("kind") in ["advance", "fire", "flank", "charge"]:
		for enemy_id: String in ArmyState.ENEMY_TARGET_ORDER:
			if enemy_id != current_order["target_id"] and state.army.can_set_order_target(selected_army_unit, enemy_id):
				forecast.text += "\nДругую цель можно выбрать среди подсвеченных отрядов."
				break
	elif current_order.get("kind") == ArmyState.REPOSITION_ORDER and (current_order["cell"] as Vector2i).y == 1:
		forecast.text += "\nТам меньше потерь от натиска, но слабее атака."
	forecast.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	building_actions.add_child(forecast)
	var move := Button.new()
	move.name = "BattleMovementButton"
	move.text = "Отменить выбор клетки" if battle_movement_planning else "Переместить отряд"
	move.tooltip_text = "Выбрать соседнюю свободную клетку. Перемещение займёт весь ход отряда."
	move.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	move.custom_minimum_size.y = 42
	move.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	move.disabled = not battle_movement_planning and state.army.movement_options(selected_army_unit).is_empty()
	if move.disabled:
		move.tooltip_text = "Свободных соседних клеток нет. Смените выбранный отряд или выберите боевой приказ."
	move.pressed.connect(_set_battle_movement_planning.bind(not battle_movement_planning))
	building_actions.add_child(move)
	if battle_movement_planning:
		return
	for order_id: String in ArmyState.ORDERS[selected_army_unit]:
		var order := Button.new()
		order.text = str(ArmyState.ORDERS[selected_army_unit][order_id])
		order.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		order.alignment = HORIZONTAL_ALIGNMENT_LEFT
		order.tooltip_text = _army_forecast_text(state.army.order_forecast(selected_army_unit, order_id))
		order.disabled = str(state.army.pending_orders.get(selected_army_unit, "")) == order_id
		if order.disabled:
			order.text = "✓ " + order.text
		order.custom_minimum_size.y = 40
		order.pressed.connect(_issue_army_order.bind(selected_army_unit, order_id))
		building_actions.add_child(order)

func _army_forecast_text(forecast: Dictionary) -> String:
	if forecast.is_empty():
		return "Выберите приказ для этого отряда."
	var lines := PackedStringArray(["Приказ: %s" % forecast["title"]])
	if not str(forecast["target_id"]).is_empty():
		var condition := " · указана на поле" if forecast.get("target_explicit", false) else ""
		lines.append("Цель: %s%s" % [forecast["target_name"], condition])
	lines.append(str(forecast["movement"]))
	return "\n".join(lines)

func _loss_total(losses: Dictionary) -> int:
	var result := 0
	for value: int in losses.values(): result += value
	return result

func _use_battle_primary_action() -> void:
	if battle_playing_turn or battle_movement_planning or state.is_campaign_complete():
		return
	if battle_confirming_withdrawal:
		_withdraw_army()
	elif state.army.status == ArmyState.BattleStatus.DEPLOYMENT:
		_start_army_combat()
	elif state.army.status == ArmyState.BattleStatus.FIGHTING:
		_resolve_army_turn()

func _deploy_unit(unit_id: String, depth: int) -> void:
	if state.army.deploy(unit_id, depth): _refresh_building_actions()

func _start_army_combat() -> void:
	if state.army.start_combat():
		_play_ui_sound("battle")
		battle_save_error = _write_autosave()
		_refresh_ui("Бой начался. Выдайте отдельный приказ каждому боеспособному отряду.")
		_refresh_building_actions()

func _set_battle_movement_planning(enabled: bool) -> void:
	if battle_playing_turn or not battle_view.visible:
		return
	battle_movement_planning = enabled
	_refresh_building_actions()
	if enabled:
		battle_view.focus_first_movement_cell()
	else:
		battle_view.focus_selected_unit()

func _issue_army_order(unit_id: String, order_id: String) -> void:
	if battle_playing_turn or state.is_campaign_complete():
		return
	if state.army.issue_order(unit_id, order_id):
		battle_movement_planning = false
		_play_ui_sound("click")
		_refresh_building_actions()
		battle_view.focus_selected_unit()

func _resolve_army_turn() -> void:
	if battle_playing_turn or battle_view == null or not battle_view.visible or not state.army.resolve_turn():
		return
	battle_playing_turn = true
	battle_primary_button.text = "Выполняются приказы…"
	battle_primary_button.disabled = true
	battle_order_status.text = "Отряды действуют одновременно."
	building_actions.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED
	building_actions.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	battle_save_error = _write_autosave()
	_refresh_ui("Ход выполнен. Потери записаны в журнале боя.")
	battle_view.play_turn(state.army.battle_log.back())

func _finish_battle_playback() -> void:
	if not battle_playing_turn:
		return
	battle_playing_turn = false
	building_actions.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
	building_actions.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	_refresh_building_actions()
	building_scroll.set_deferred("scroll_vertical", 0)
	if not pause_overlay.visible:
		battle_view.focus_selected_unit()

func _add_council_actions() -> void:
	var heading := Label.new()
	heading.text = "СОВЕТ КНЯЗЯ"
	heading.modulate = Color("d9bd72")
	building_actions.add_child(heading)
	var explanation := Label.new()
	explanation.text = "Каждый кандидат полезен по-своему и приносит собственные обязательства. Точные последствия проявятся в работе."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.modulate = Color("b9c2b3")
	building_actions.add_child(explanation)
	for role_id: String in CouncilState.ROLES:
		var current_id := str(state.council.appointments.get(role_id, ""))
		var role_card := PanelContainer.new()
		role_card.add_theme_stylebox_override("panel", _card_style())
		building_actions.add_child(role_card)
		var role_margin := MarginContainer.new()
		role_margin.add_theme_constant_override("margin_left", 14)
		role_margin.add_theme_constant_override("margin_top", 12)
		role_margin.add_theme_constant_override("margin_right", 14)
		role_margin.add_theme_constant_override("margin_bottom", 14)
		role_card.add_child(role_margin)
		var role_content := VBoxContainer.new()
		role_content.add_theme_constant_override("separation", 7)
		role_margin.add_child(role_content)
		var role_label := Label.new()
		role_label.text = str(CouncilState.ROLES[role_id]).to_upper()
		role_label.modulate = Color("d9bd72")
		role_content.add_child(role_label)
		var incumbent := Label.new()
		incumbent.text = "Сейчас: %s" % [CouncilState.CANDIDATES[current_id]["name"] if CouncilState.CANDIDATES.has(current_id) else "должность свободна"]
		incumbent.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		role_content.add_child(incumbent)
		for candidate_id: String in state.council.candidates_for(role_id):
			if candidate_id == current_id:
				continue
			var candidate: Dictionary = CouncilState.CANDIDATES[candidate_id]
			role_content.add_child(HSeparator.new())
			var identity := HBoxContainer.new()
			identity.add_theme_constant_override("separation", 10)
			role_content.add_child(identity)
			var initials := Label.new()
			initials.text = _candidate_initials(str(candidate["name"]))
			initials.custom_minimum_size = Vector2(46, 46)
			initials.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			initials.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			initials.add_theme_font_size_override("font_size", 18)
			initials.add_theme_stylebox_override("normal", _portrait_badge_style())
			identity.add_child(initials)
			var identity_text := VBoxContainer.new()
			identity_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			identity.add_child(identity_text)
			var name_label := Label.new()
			name_label.text = str(candidate["name"])
			name_label.add_theme_font_size_override("font_size", 18)
			identity_text.add_child(name_label)
			var temperament := Label.new()
			temperament.text = str(candidate["temperament"])
			temperament.modulate = Color("b9c2b3")
			identity_text.add_child(temperament)
			for line in ["Сильная сторона: %s" % candidate["strength"], "Риск: %s" % candidate["risk"], "Связи: %s" % candidate["connections"]]:
				var detail := Label.new()
				detail.text = line
				detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				detail.modulate = Color("c7d0c3")
				role_content.add_child(detail)
			var button := Button.new()
			button.text = "Назначить на должность"
			button.custom_minimum_size = Vector2(0, 42)
			button.tooltip_text = str(candidate["profile"])
			if not COURT_AUTHORITY.is_present(state, candidate_id):
				button.text = COURT_AUTHORITY.status_text(state, candidate_id)
				button.disabled = true
			button.pressed.connect(_appoint_councillor.bind(role_id, candidate_id))
			role_content.add_child(button)

func _candidate_initials(candidate_name: String) -> String:
	var parts := candidate_name.split(" ", false)
	var result := ""
	for part in parts.slice(0, 2):
		result += part.left(1).to_upper()
	return result

func _portrait_badge_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("263d31")
	style.border_color = Color("b99b54")
	style.set_border_width_all(2)
	style.set_corner_radius_all(23)
	return style

func _appoint_councillor(role_id: String, candidate_id: String) -> void:
	if state.council.appoint(state, role_id, candidate_id):
		_refresh_ui("Назначение утверждено: %s" % CouncilState.CANDIDATES[candidate_id]["name"])
		_refresh_building_actions()

func _assign_grain_investigation(delegate_id: String) -> void:
	if state.assign_grain_investigation(delegate_id):
		_refresh_ui("Расследование поручено: %s" % GrainCrisis.DELEGATES[delegate_id]["name"])
	_refresh_building_actions()

func _read_grain_report() -> void:
	if state.read_grain_report():
		_refresh_ui("Отчёт по амбарам принят. Его сведения пригодятся в связанных делах.")
		_refresh_building_actions()

func _inspect_selected_building() -> void:
	if selected_building != null and state.can_start_long_term_work():
		_refresh_ui("Осмотрено: %s. Новых срочных проблем не обнаружено." % selected_building.display_name)

func _close_building_panel() -> void:
	var was_battle := battle_view != null and battle_view.visible
	building_panel.visible = false
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	_hide_battle_view()
	if selected_building != null:
		selected_building.set_highlighted(false)
	selected_building = null
	if management_from_location and location_scene.visible:
		management_from_location = false
		modal_shade.visible = false
		location_scene.set_navigation_enabled(true)
		return
	modal_shade.visible = secretary_panel.visible
	illustrated_map.visible = true
	camera_rig.overview()
	if was_battle and guide_button.is_visible_in_tree() and not secretary_panel.visible:
		guide_button.grab_focus()

func _on_advance_period(finish_confirmed: bool = false) -> void:
	if period_report_panel.visible or pause_overlay.visible or intro_overlay.visible or campaign_help.visible:
		return
	if _battle_in_progress():
		_open_active_battle()
		return
	if state.opening_decision.status != OpeningDecision.Status.RESOLVED and state.can_govern():
		_open_secretary()
		return
	if not finish_confirmed and not CHAPTER_REVIEW.entries(state).is_empty():
		_open_secretary()
		_set_secretary_page("finish_review")
		return
	if finish_confirmed:
		_close_secretary()
	var advanced := state.advance_period()
	var save_error := OK
	if advanced:
		save_error = _write_autosave()
	var unread := state.story_timeline.unread_reports().size()
	var advance_message := "Период завершён"
	if unread > 0:
		advance_message = "Получено новых отчётов: %d — откройте дела секретаря" % unread
	if save_error != OK:
		advance_message = "Период завершён. Автосохранение не записалось: %s" % error_string(save_error)
	_play_ui_sound("alert" if unread > 0 else "period")
	_refresh_ui(advance_message if advanced else "Эта глава завершена. Итог можно открыть в канцелярии.")
	if building_panel.visible:
		_refresh_building_actions()
	if advanced:
		_open_period_report()

func _open_period_report() -> void:
	if state.period_report.is_empty():
		return
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED
	period_report_index = state.period_archive.size()
	_step_period_report(0)

func _step_period_report(step: int) -> void:
	var latest_index := state.period_archive.size()
	period_report_index = clampi(period_report_index + step, 0, latest_index)
	var report: Dictionary = state.period_report if period_report_index == latest_index else state.period_archive[period_report_index]
	var map_case := _period_report_map_case()
	var map_caption := str(PERIOD_MAP_CAPTIONS.get(map_case, ""))
	if map_case == "autumn" and not AUTUMN_COUNCIL.has_pending_business(state):
		map_caption = "Итоги осенних решений"
	var case_caption := str(PERIOD_CASE_CAPTIONS.get(_period_report_case(), ""))
	period_report_panel.show_report(report, period_report_index + 1, latest_index + 1, state.campaign_outcome.generated, map_caption, case_caption)

func _period_report_map_case() -> String:
	if period_report_index != state.period_archive.size():
		return ""
	if not AUTUMN_COUNCIL.entries(state).is_empty():
		return "autumn"
	if _battle_in_progress():
		return "battle"
	if state.calendar.cycle == LOWLAND_RELIEF.FIRST_PERIOD and state.can_govern():
		if LOWLAND_RELIEF.first_stop_pending(state):
			return "relief"
		if LOWLAND_RELIEF.tracking(state).get("stage") == "choose":
			return "relief_routes"
	if state.can_govern() and WINTER_CONVOY.samuil_present(state):
		return "samuil"
	if WINTER_CONVOY.tracking(state).get("stage") == "search":
		return "samuil_search"
	if not NIGHT_ORDERS.terms(state).is_empty():
		return "night_review"
	if state.period_report.get("ruta_reply", false) and WITNESS_HOUSEHOLD.tracking(state).get("stage") == "reply":
		return "witness"
	if state.can_govern() and WITNESS_HOUSEHOLD.tracking(state).get("stage") in ["meet", "choose"]:
		return "ruta_meeting"
	var savva: Dictionary = state.story_timeline.resolved.get("savva_at_chapel", {})
	if not savva.is_empty() and state.calendar.cycle == int(savva.get("cycle", 0)) + 1 and _savva_hearing_available():
		return "savva_hearing"
	if state.period_report.get("miron_pledge", false) and POLITICAL_BRIEF.miron_pledge_open(state):
		return "miron"
	if state.period_report.get("vardan_compensation", false):
		for topic: Dictionary in state.conversations.pending_story_topics(state):
			if topic.get("case_id") == CharacterConversations.VARDAN_COMPENSATION_CASE:
				return "vardan"
	if not MILLERS_CLAIM.terms(state).is_empty():
		return "miller_claim"
	return ""

func _open_report_map_followup() -> void:
	match _period_report_map_case():
		"relief":
			_close_period_report()
			tracked_task_id = "relief"
			_visit_story_contact("granary", "granary_keeper", LOWLAND_RELIEF.CASE_ID)
		"relief_routes":
			_show_task_on_map("relief")
		"witness":
			_show_task_on_map("witness")
		"ruta_meeting":
			_visit_ruta()
		"savva_hearing":
			_visit_savva_hearing()
		"miron":
			_close_period_report()
			_visit_story_contact("market", "miron", POLITICAL_BRIEF.MIRON_PLEDGE_CASE)
		"vardan":
			_close_period_report()
			_visit_story_contact("embassy", "vardan", CharacterConversations.VARDAN_COMPENSATION_CASE)
		"samuil":
			_visit_samuil()
		"samuil_search":
			_show_winter_search()
		"night_review":
			_open_night_review()
		"miller_claim":
			_open_millers_claim()
		"battle":
			_open_active_battle()
		"autumn":
			_open_autumn_council()

func _period_report_case() -> String:
	if period_report_index != state.period_archive.size():
		return ""
	return _recommended_story_case()

func _recommended_story_case(show_older: bool = false) -> String:
	if state.calendar.is_demo_complete() or not state.can_govern():
		return ""
	var timeline := state.story_timeline
	var cycle := state.calendar.cycle
	var available := timeline.available_events(cycle)
	if "night_of_second_seal" in available:
		return "night_of_second_seal"
	if "granary_roof" in available:
		return "granary_roof"
	for event_id: String in ["dead_prince_order", "milena_account", "savva_at_chapel", "family_warning"]:
		if event_id in available and cycle == timeline.deadline_cycle(event_id):
			return event_id
	for event_id: String in PERIOD_CASE_CAPTIONS:
		if event_id in available and timeline.opening_cycle(event_id) == cycle:
			return event_id
	if show_older:
		var closest := ""
		for event_id: String in available:
			if not PERIOD_CASE_CAPTIONS.has(event_id):
				continue
			if closest.is_empty() or timeline.deadline_cycle(event_id) < timeline.deadline_cycle(closest):
				closest = event_id
		return closest
	return ""

func _battle_in_progress() -> bool:
	return state.army.status in [ArmyState.BattleStatus.DEPLOYMENT, ArmyState.BattleStatus.FIGHTING]

func _open_report_secretary() -> void:
	if state.campaign_outcome.generated:
		_open_secretary()
		_set_secretary_page("epilogue")
		return
	_open_case_route(_period_report_case())

func _open_case_route(event_id: String) -> void:
	var contact: Dictionary = CharacterConversations.STORY_EVENT_CONTACTS.get(event_id, {})
	if not contact.is_empty() and not state.conversations.case_for_story_event(contact["person_id"], state, event_id).is_empty():
		_close_period_report()
		_visit_story_contact(contact["location_id"], contact["person_id"], event_id)
		return
	_open_secretary()
	if not event_id.is_empty():
		var event := state.story_timeline.contextual_definition(state, event_id)
		_open_closing_case({"kind": "event", "title": event["title"], "target": event_id}, "agenda")

func _close_period_report() -> void:
	if not period_report_panel.visible:
		return
	state.dismiss_period_report()
	period_report_panel.visible = false
	interface_root.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	period_report_button.grab_focus()

func _on_save() -> void:
	var error := CampaignSaveService.save_campaign(state, _active_campaign_paths()["manual"])
	if error == OK:
		_capture_saved_progress()
	var message := "Ручное сохранение создано в кампании %d." % campaign_id if error == OK else "Не удалось сохранить (%s)." % error_string(error)
	_refresh_ui(message)
	if pause_overlay.visible:
		pause_status.text = message

func _on_load(path: String = "", id: int = 0, fork: bool = false) -> bool:
	var destination := id if id > 0 else campaign_id
	var record: Dictionary
	if path.is_empty():
		var library := _list_campaign_records() if startup_menu else {destination: _campaign_records(destination)}
		record = _latest_campaign_record(library)
		destination = int(record.get("campaign", destination))
	else:
		record = CampaignSaveService.get_record(path)
		record["automatic"] = path == CampaignSaveService.campaign_paths(save_path, autosave_path, destination)["auto"]
	var loaded := record.get("state") as WorldState
	if loaded == null:
		const MESSAGE := "Запись не читается. Выберите другое сохранение."
		_refresh_ui(MESSAGE)
		pause_status.text = MESSAGE
		return false
	if fork:
		destination = CampaignSaveService.reserve_campaign_id(save_path, autosave_path)
		if destination == 0:
			pause_status.text = "Не удалось создать отдельную кампанию."
			return false
		var destination_path: String = CampaignSaveService.campaign_paths(save_path, autosave_path, destination)["manual"]
		var error := CampaignSaveService.save_campaign(loaded, destination_path)
		CampaignSaveService.release_campaign_id(save_path, destination)
		if error != OK:
			pause_status.text = "Не удалось записать отдельную кампанию (%s)." % error_string(error)
			return false
	_release_campaign_reservation()
	_reset_city_view()
	state = loaded
	campaign_id = destination
	_capture_saved_progress()
	startup_menu = false
	var message := "Кампания %d загружена." % campaign_id
	if fork:
		message = "Открыта отдельная кампания %d." % campaign_id
	elif record["recovered"]:
		message = "Кампания %d загружена из запасной копии." % campaign_id
	_refresh_ui(message)
	var opening_underway := state.calendar.cycle > 1 or state.opening_decision.status == OpeningDecision.Status.RESOLVED
	intro_overlay.visible = not opening_underway and (not state.guide.prologue_seen or not state.guide.intro_seen)
	if intro_overlay.visible:
		_show_intro()
	elif not _resume_opening_burial() and not OCTOBER_CHAPTER.is_started(state) and not state.period_report.is_empty() and not state.period_report.get("dismissed", false):
		_open_period_report()
	return true

func _release_campaign_reservation() -> void:
	if reserved_campaign_id > 0:
		CampaignSaveService.release_campaign_id(save_path, reserved_campaign_id)
		reserved_campaign_id = 0

func _capture_saved_progress() -> void:
	_release_campaign_reservation()
	saved_progress_snapshot = _progress_snapshot()

func _has_unsaved_progress() -> bool:
	return not startup_menu and saved_progress_snapshot != _progress_snapshot()

func _progress_snapshot() -> Dictionary:
	var snapshot := state.to_data()
	(snapshot["period_report"] as Dictionary).erase("dismissed")
	return snapshot

func _start_new_campaign() -> void:
	var id := CampaignSaveService.reserve_campaign_id(save_path, autosave_path)
	if id == 0:
		pause_status.text = "Не удалось подготовить место для сохранений."
		return
	_release_campaign_reservation()
	reserved_campaign_id = id
	campaign_id = id
	_reset_city_view()
	state = WorldState.new()
	saved_progress_snapshot = _progress_snapshot()
	startup_menu = false
	pause_previous_focus = null
	_hide_pause_menu()
	_show_intro()
	_refresh_ui("Выберите место на карте Ардена.")

func _reset_city_view() -> void:
	intro_overlay.dismiss()
	if authority_confirmation != null:
		authority_confirmation.hide()
	_close_campaign_help()
	_close_period_report()
	_close_secretary()
	_close_location_scene()
	_close_building_panel()
	battle_save_error = OK
	october_case_id = ""
	november_case_id = ""
	december_case_id = ""
	january_case_id = ""
	month_case_id = ""
	expanded_city_receipts = ""
	selected_neighbor = ""
	diplomacy_tab = 0
	diplomacy_feedback = ""
	resources_button.set_pressed_no_signal(false)
	resource_details.hide()
	tracked_task_id = "relief"
	tracking_locations_shown = false
	illustrated_map.set_tracked_locations([])
	illustrated_map.reset_overview()

func _on_exit_requested() -> void:
	if startup_menu:
		get_tree().quit()
		return
	var keep_autosave := _keep_autosave_on_exit()
	var description := "Игра создаст автосохранение перед выходом."
	if keep_autosave:
		description = "Записанный прогресс доступен в меню загрузки."
		if intro_overlay.visible and not state.guide.prologue_seen:
			description = "Вступление ещё идёт. Чтобы записать эту кампанию, сначала закончите вступление."
	_show_pause_subpage("Выйти из игры?", description)
	_add_pause_button(pause_slots, "Выйти" if keep_autosave else "Сохранить и выйти", _save_and_quit)
	_cancelable_pause_page()

func _keep_autosave_on_exit() -> bool:
	if intro_overlay.visible and not state.guide.prologue_seen:
		return true
	return not _has_unsaved_progress()

func _save_and_quit() -> void:
	var error := OK if _keep_autosave_on_exit() else _write_autosave()
	if error != OK:
		_show_pause_subpage("Автосохранение не записалось", "Вернитесь в игру, чтобы повторить сохранение, или выйдите без последних решений.")
		pause_status.text = "Код ошибки %d." % error
		_add_pause_button(pause_slots, "Выйти без сохранения", _quit_campaign)
		_cancelable_pause_page()
		return
	_quit_campaign()

func _quit_campaign() -> void:
	_release_campaign_reservation()
	get_tree().quit()

func _exit_tree() -> void:
	_release_campaign_reservation()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_close_campaign_help()
		_on_exit_requested()

func _campaign_date(campaign: WorldState) -> String:
	var latest_month := _latest_month_page(campaign)
	if not latest_month.is_empty():
		var chapter: GDScript = MONTH_CHAPTER_PAGES[latest_month]["chapter"]
		return "%s · %d" % [chapter.date_caption(campaign), chapter.year(campaign)]
	if JANUARY_CHAPTER.is_started(campaign):
		return "%s · %d" % [JANUARY_CHAPTER.date_caption(campaign), JANUARY_CHAPTER.year(campaign)]
	if DECEMBER_CHAPTER.is_started(campaign):
		return "%s · %d" % [DECEMBER_CHAPTER.date_caption(campaign), campaign.calendar.year]
	if NOVEMBER_CHAPTER.is_started(campaign):
		return "%s · %d" % [NOVEMBER_CHAPTER.date_caption(campaign), campaign.calendar.year]
	if OCTOBER_CHAPTER.is_started(campaign):
		return "%s · %d" % [OCTOBER_CHAPTER.date_caption(campaign), campaign.calendar.year]
	if campaign.campaign_outcome.generated:
		return "%s · %d" % [AUTUMN_COUNCIL.date_caption(AUTUMN_COUNCIL.week(campaign)), campaign.calendar.year]
	return campaign.calendar.display_date()

func _refresh_ui(message: String) -> void:
	var october_started := OCTOBER_CHAPTER.is_started(state)
	date_label.text = _campaign_date(state)
	resource_label.text = "Казна · %s    Зерно · %s    Усталость князя · %d/100" % [
		RESOURCE_PRICE.caption({"gold": state.state_treasury}) if state.state_treasury > 0 else "0 монет",
		RESOURCE_PRICE.caption({"grain": state.resources.get("grain", 0)}) if int(state.resources.get("grain", 0)) > 0 else "0 мер",
		state.ruler_fatigue
	]
	resource_details.text = "Семейные средства %d · Жители %d · Железо %d · Оружие %d\nЗдоровье князя %d · Здоровье жителей %d · Порядок %d · Недовольство %d" % [
		state.family_treasury,
		state.population.residents,
		int(state.resources.get("worked_iron", 0)),
		int(state.resources.get("weapons", 0)),
		state.ruler_health,
		state.public_health,
		state.public_order,
		state.population.unrest
	]
	if state.facts.has(OCTOBER_RESERVE.FACT):
		resource_details.text += "\nЗерно под зимней печатью · %d" % state.winter_grain_remaining()
	notice_label.text = message
	advance_button.visible = not october_started and (state.opening_decision.status == OpeningDecision.Status.RESOLVED or not state.can_govern())
	advance_button.disabled = state.calendar.is_demo_complete()
	var final_period := state.calendar.month_index == CampaignCalendar.MONTH_NAMES.size() - 1 and state.calendar.period == CampaignCalendar.Period.END
	if _battle_in_progress():
		advance_button.hide()
	elif advance_button.disabled:
		advance_button.text = "Глава завершена"
		advance_button.tooltip_text = "Итог главы и осенние решения доступны в канцелярии."
	elif final_period:
		advance_button.text = "Завершить главу"
		advance_button.tooltip_text = "После этого откроется эпилог. Оставшиеся решения можно принять сейчас."
	else:
		advance_button.text = "Завершить период"
		advance_button.tooltip_text = "Пройдёт треть месяца. Игра покажет итоги и создаст автосохранение."
	period_report_button.visible = not state.period_report.is_empty()
	period_report_button.text = "Сводки первой главы" if october_started else "Итоги периода"
	_refresh_map_guidance()
	if cases_button != null:
		var open_cases := state.story_timeline.available_events(state.calendar.cycle).size()
		if state.opening_decision.status != OpeningDecision.Status.RESOLVED:
			open_cases += 1
		if state.opening_followup.status == OpeningFollowup.Status.AVAILABLE:
			open_cases += 1
		if not FAMILY_CORRESPONDENCE.terms(state).is_empty():
			open_cases += 1
		if not COUNCIL_VERDICT.terms(state).is_empty():
			open_cases += 1
		if not MILLERS_CLAIM.terms(state).is_empty():
			open_cases += 1
		var latest_month := _latest_month_page(state)
		if not latest_month.is_empty():
			cases_button.text = "Дела " + str(MONTH_CHAPTER_PAGES[latest_month]["month_genitive"])
		elif JANUARY_CHAPTER.is_started(state):
			cases_button.text = "Дела января"
		elif DECEMBER_CHAPTER.is_started(state):
			cases_button.text = "Дела декабря"
		elif NOVEMBER_CHAPTER.is_started(state):
			cases_button.text = "Дела ноября"
		elif october_started:
			cases_button.text = "Дела октября"
		elif state.campaign_outcome.generated:
			cases_button.text = "Эпилог"
		elif open_cases == 0:
			cases_button.text = "Дела секретаря"
		else:
			cases_button.text = "Дела секретаря · %d" % open_cases

func _refresh_map_guidance() -> void:
	var tasks := {
		"relief": LOWLAND_RELIEF.tracking(state),
		"winter": WINTER_CONVOY.tracking(state),
		"witness": WITNESS_HOUSEHOLD.tracking(state)
	}
	var active_tasks: Array[String] = []
	for task_id: String in tasks:
		if not (tasks[task_id] as Dictionary).is_empty():
			active_tasks.append(task_id)
	if tracked_task_id not in active_tasks:
		tracked_task_id = "relief" if active_tasks.is_empty() else active_tasks[0]
	next_tracked_task_id = ""
	if active_tasks.size() > 1:
		next_tracked_task_id = active_tasks[(active_tasks.find(tracked_task_id) + 1) % active_tasks.size()]
	var task: Dictionary = tasks[tracked_task_id]
	var other: Dictionary = tasks.get(next_tracked_task_id, {})
	var topics: Array[Dictionary] = []
	if state.can_govern() and not state.calendar.is_demo_complete():
		topics = state.conversations.pending_story_topics(state)
		for event_id: String in state.story_timeline.available_events(state.calendar.cycle):
			var contact: Dictionary = CharacterConversations.STORY_EVENT_CONTACTS.get(event_id, {})
			if contact.is_empty():
				continue
			var event_case: Dictionary = state.conversations.case_for_story_event(contact["person_id"], state, event_id)
			if not event_case.is_empty():
				topics.append({"location_id": contact["location_id"], "label": event_case["title"]})
		var first_stop := LOWLAND_RELIEF.first_stop_pending(state)
		for location_id: String in LOWLAND_RELIEF.TRACKING_STOPS:
			if first_stop and location_id != "granary":
				continue
			var person_id: String = LOWLAND_RELIEF.TRACKING_STOPS[location_id]
			if person_id not in state.conversations.people_at(location_id, state):
				continue
			var stop := LOWLAND_RELIEF.case_for(state, person_id)
			if not stop.is_empty():
				topics.append({"location_id": location_id, "label": stop["title"]})
		for location_id: String in WINTER_CONVOY.TRACKING_STOPS:
			var stop := WINTER_CONVOY.case_for(state, WINTER_CONVOY.TRACKING_STOPS[location_id])
			if not stop.is_empty():
				topics.append({"location_id": location_id, "label": stop["title"]})
		for location_id: String in WITNESS_HOUSEHOLD.TRACKING_STOPS:
			var stop := WITNESS_HOUSEHOLD.case_for(state, WITNESS_HOUSEHOLD.TRACKING_STOPS[location_id])
			if not stop.is_empty():
				topics.append({"location_id": location_id, "label": stop["title"]})
	var chapter_case := _current_month_case_id()
	if chapter_case == OCTOBER_1249_CHAPTER.FIRST_CASE and not state.facts.has(OCTOBER_RESERVE.FACT):
		topics.append({"location_id": "granary", "label": "Распределение осеннего зерна"})
	for visit: Dictionary in _chapter_contacts(chapter_case):
		if _chapter_visit_available(chapter_case, visit["location"]):
			topics.append({"location_id": visit["location"], "label": visit["title"]})
	illustrated_map.update_conversation_markers(topics)

	tracked_task_locations.assign(task.get("stops", []))
	var has_task := not task.is_empty()
	map_guide = {}
	var task_is_waiting := tracked_task_locations.is_empty() and not tracking_locations_shown
	if _battle_in_progress() or OCTOBER_1249_CHAPTER.is_started(state) or not has_task or (task_is_waiting and other.is_empty()):
		map_guide = _campaign_map_step()
	var show_task := has_task and map_guide.is_empty()
	(tracked_task_button.get_parent() as Control).visible = show_task
	tracked_task_button.visible = show_task
	tracked_task_button.disabled = tracked_task_locations.is_empty() and tracked_task_id != "winter"
	task_switch_button.visible = not other.is_empty()
	task_switch_button.text = str(other.get("title", ""))
	var guide_row := objectives_label.get_parent() as Control
	guide_row.visible = not map_guide.is_empty()
	objectives_label.text = str(map_guide.get("text", ""))
	guide_button.text = str(map_guide.get("caption", ""))
	guide_button.visible = map_guide.get("action") != "advance"
	if show_task:
		tracked_task_button.text = "%s · %s" % [task["title"], task["status"]]
	(guide_row.get_parent() as Control).visible = show_task or not map_guide.is_empty()
	if tracking_locations_shown:
		illustrated_map.set_tracked_locations(tracked_task_locations)

func _current_month_case_id() -> String:
	var latest_month := _latest_month_page(state)
	if not latest_month.is_empty():
		var chapter: GDScript = MONTH_CHAPTER_PAGES[latest_month]["chapter"]
		return chapter.current_case_id(state)
	if JANUARY_CHAPTER.is_started(state):
		return JANUARY_CHAPTER.current_case_id(state)
	if DECEMBER_CHAPTER.is_started(state):
		return DECEMBER_CHAPTER.current_case_id(state)
	if NOVEMBER_CHAPTER.is_started(state):
		return NOVEMBER_CHAPTER.current_case_id(state)
	return OCTOBER_CHAPTER.current_case_id(state)

func _latest_month_page(campaign: WorldState) -> String:
	for month: String in MONTH_CHAPTER_ORDER:
		var chapter: GDScript = MONTH_CHAPTER_PAGES[month]["chapter"]
		if chapter.is_started(campaign):
			return month
	return ""

func _campaign_map_step() -> Dictionary:
	for month: String in MONTH_CHAPTER_ORDER:
		var page: Dictionary = MONTH_CHAPTER_PAGES[month]
		var chapter: GDScript = page["chapter"]
		if chapter.is_started(state):
			if chapter.is_complete(state):
				if month == "january1250":
					return {"text": "Кампания завершена.", "caption": "К итогу кампании", "action": "month_chapter"}
				var status := str(page["month"]).capitalize() + " завершён."
				return {"text": status,
					"caption": "К итогам " + str(page["month_genitive"]), "action": "month_chapter"}
			var main_case: String = chapter.current_case_id(state)
			var entry: Dictionary = chapter.case_for(state, main_case)
			if entry.has("options"):
				return {"text": entry["title"], "caption": page["guide"][chapter.week(state) - 1],
					"action": "month_case", "month": month, "case": main_case}
			return {"text": "Распоряжение записано.", "caption": "К делам недели", "action": "month_chapter"}
		if chapter.can_begin(state):
			var previous := str(MONTH_CHAPTER_PAGES.get(page["previous"], {}).get("month", "январь")).capitalize()
			return {"text": previous + " завершён.", "caption": "Начать " + str(page["month"]), "action": "begin_month", "month": month}
	if JANUARY_CHAPTER.is_started(state):
		if JANUARY_CHAPTER.can_continue(state):
			return {"text": "На пристани ждут расчёта.", "caption": "Продолжить январь", "action": "continue_january"}
		if JANUARY_CHAPTER.is_complete(state):
			return {"text": "Январь завершён.", "caption": "К итогам января", "action": "january_chapter"}
		var main_case := JANUARY_CHAPTER.current_case_id(state)
		var entry := JANUARY_CHAPTER.case_for(state, main_case)
		if entry.has("options"):
			var caption: String = {
				JANUARY_CHAPTER.FIRST_CASE: "К делу о доставке", JANUARY_CHAPTER.FINAL_CASE: "К делу о хлебе",
				JANUARY_CHAPTER.THIRD_CASE: "К расчёту на пристани", JANUARY_CHAPTER.LAST_CASE: "К переговорам о причале"
			}[main_case]
			return {"text": entry["title"], "caption": caption, "action": "january_case", "case": main_case}
		return {"text": "Распоряжение записано.", "caption": "К делам недели", "action": "january_chapter"}
	if JANUARY_CHAPTER.can_begin(state):
		return {"text": "Декабрь завершён.", "caption": "Начать январь", "action": "begin_january"}
	if DECEMBER_CHAPTER.is_started(state):
		if DECEMBER_CHAPTER.can_continue(state):
			return {"text": "У ворот сменился караул.", "caption": "Продолжить декабрь", "action": "december_chapter"}
		if DECEMBER_CHAPTER.is_complete(state):
			return {"text": "Декабрь завершён.", "caption": "К итогам декабря", "action": "december_chapter"}
		var main_case := DECEMBER_CHAPTER.current_case_id(state)
		var entry := DECEMBER_CHAPTER.case_for(state, main_case)
		if entry.has("options"):
			var caption: String = {
				DECEMBER_CHAPTER.FIRST_CASE: "К делу о лекарке",
				DECEMBER_CHAPTER.SECOND_CASE: "К делу о ночной плате",
				DECEMBER_CHAPTER.THIRD_CASE: "К делу о ключе",
				DECEMBER_CHAPTER.FINAL_CASE: "К делу о запасе"
			}[main_case]
			return {"text": entry["title"], "caption": caption, "action": "december_case", "case": main_case}
		return {"text": "Распоряжение записано.", "caption": "К делам недели", "action": "december_chapter"}
	if DECEMBER_CHAPTER.can_begin(state):
		return {"text": "За рекой ждут лекарку.", "caption": "К итогам ноября", "action": "november_chapter"}
	if NOVEMBER_CHAPTER.can_extend(state):
		return {"text": "Караул принёс новости с речных ворот.", "caption": "К продолжению ноября", "action": "november_chapter"}
	if NOVEMBER_CHAPTER.is_started(state) and not NOVEMBER_CHAPTER.is_complete(state):
		var main_case := NOVEMBER_CHAPTER.current_case_id(state)
		var entry := NOVEMBER_CHAPTER.case_for(state, main_case)
		if entry.has("options"):
			var caption: String = {
				NOVEMBER_CHAPTER.FIRST_CASE: "К делу о Затоне",
				NOVEMBER_CHAPTER.SECOND_CASE: "К делу о тёплой комнате",
				NOVEMBER_CHAPTER.THIRD_CASE: "К делу о ночном проходе",
				NOVEMBER_CHAPTER.FINAL_CASE: "К делу о зимней дороге"
			}[main_case]
			return {"text": entry["title"], "caption": caption, "action": "november_case", "case": main_case}
		return {"text": "Распоряжение записано.", "caption": "К делам недели", "action": "november_chapter"}
	if NOVEMBER_CHAPTER.can_begin(state):
		return {"text": "В Арден пришли первые морозы.", "caption": "К итогам октября", "action": "october_chapter"}
	if OCTOBER_CHAPTER.can_extend(state):
		return {"text": "К броду подходит следующий обоз.", "caption": "К продолжению октября", "action": "october_chapter"}
	if OCTOBER_CHAPTER.is_started(state) and not OCTOBER_CHAPTER.is_complete(state):
		var main_case := OCTOBER_CHAPTER.current_case_id(state)
		var entry := OCTOBER_CHAPTER.case_for(state, main_case)
		if entry.has("options"):
			var caption := "К зимнему запасу" if main_case == OCTOBER_CHAPTER.FINAL_CASE else "К делу о переправе"
			return {"text": entry["title"], "caption": caption, "action": "october_case", "case": main_case}
		return {"text": "Распоряжение записано.", "caption": "К делам недели", "action": "october_chapter"}
	if AUTUMN_COUNCIL.has_pending_business(state):
		var guidance := "В совете ждут ответа по осенним делам."
		if AUTUMN_COUNCIL.pending_count(state) == 0:
			guidance = "Следующие встречи назначены через неделю."
		return {"text": guidance, "caption": "К осенним решениям", "action": "autumn"}
	if _battle_in_progress() and not state.calendar.is_demo_complete():
		return {"text": "На севере ждут вашего приказа.", "caption": "К полю боя", "action": "battle"}
	var first_steps := state.guide.next_step(state)
	if not first_steps.is_empty():
		return first_steps
	var event_id := _recommended_story_case(true)
	if not event_id.is_empty():
		var title: String = StoryTimeline.DEFINITIONS[event_id]["title"]
		if state.calendar.cycle == state.story_timeline.deadline_cycle(event_id):
			title = "До конца периода · " + title
		return {"text": title, "caption": PERIOD_CASE_CAPTIONS[event_id], "action": "story", "event": event_id}
	if state.can_govern() and not MILLERS_CLAIM.terms(state).is_empty():
		return {"text": "Мельник ждёт расчёта за зимний помол.", "caption": "К расчёту с мельником", "action": "miller_claim"}
	return {}

func _follow_campaign_guide() -> void:
	match map_guide.get("action"):
		"begin_month":
			_begin_month_chapter(str(map_guide["month"]))
		"month_case":
			_open_month_chapter_case(str(map_guide["month"]), str(map_guide["case"]))
		"month_chapter":
			_open_secretary()
		"begin_january":
			_begin_january_chapter()
		"continue_january":
			_continue_january_chapter()
		"january_case":
			_open_january_case(str(map_guide["case"]))
		"january_chapter":
			_open_secretary()
		"december_case":
			_open_december_case(str(map_guide["case"]))
		"december_chapter":
			_open_secretary()
		"november_case":
			_open_november_case(str(map_guide["case"]))
		"november_chapter":
			_open_secretary()
		"october_case":
			_open_october_case(str(map_guide["case"]))
		"october_chapter":
			_open_secretary()
		"autumn":
			_open_autumn_council()
		"battle":
			_open_active_battle()
		"story":
			_open_case_route(str(map_guide["event"]))
		"miller_claim":
			_open_millers_claim()
		"secretary":
			if state.calendar.cycle == 1 and state.opening_followup.status == OpeningFollowup.Status.AVAILABLE:
				_open_opening_conversation()
			else:
				_open_secretary()
		"roof":
			_open_case_route("granary_roof")
		"granary":
			_open_granary_management()

func _show_tracked_task() -> void:
	if tracked_task_locations.is_empty():
		if tracked_task_id == "winter" and not WINTER_CONVOY.tracking(state).is_empty():
			_show_winter_search()
		return
	tracking_locations_shown = true
	illustrated_map.show_tracked_locations(tracked_task_locations)

func _switch_tracked_task() -> void:
	if next_tracked_task_id.is_empty():
		return
	tracked_task_id = next_tracked_task_id
	_refresh_map_guidance()
	_show_tracked_task()

func _show_task_on_map(task_id: String) -> void:
	_close_period_report()
	_close_secretary()
	if building_panel.visible:
		_close_building_panel()
	if location_scene.visible:
		_close_location_scene()
	tracked_task_id = task_id
	_refresh_map_guidance()
	_show_tracked_task()
	if not tracked_task_button.disabled:
		tracked_task_button.grab_focus()

