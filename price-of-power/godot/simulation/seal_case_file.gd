extends RefCounted

const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")
const OCTOBER_MILL := preload("res://simulation/october_mill.gd")
const OCTOBER_MARKET_DEBT := preload("res://simulation/october_market_debt.gd")
const OCTOBER_SHELTER := preload("res://simulation/october_shelter.gd")
const OCTOBER_WINTER_STORE := preload("res://simulation/october_winter_store.gd")
const NOVEMBER_FROST := preload("res://simulation/november_frost.gd")
const NOVEMBER_NIGHT_PATH := preload("res://simulation/november_gate_path.gd")
const NOVEMBER_WINTER_ROAD := preload("res://simulation/november_winter_road.gd")
const NOVEMBER_LODGING := preload("res://simulation/november_lodging_register.gd")
const DECEMBER_GATE := preload("res://simulation/december_gate.gd")
const DECEMBER_HEARING := preload("res://simulation/december_hearing.gd")
const DECEMBER_HOUSEHOLDS := preload("res://simulation/december_households.gd")
const DECEMBER_GATE_REVIEW := preload("res://simulation/december_gate_review.gd")
const DECEMBER_SHELTER := preload("res://simulation/december_shelter.gd")
const DECEMBER_WINTER_WATCH := preload("res://simulation/december_winter_watch.gd")
const JANUARY_SUPPLY := preload("res://simulation/january_supply.gd")
const JANUARY_TOLL := preload("res://simulation/january_toll.gd")
const JANUARY_BAKERY := preload("res://simulation/january_bakery.gd")
const JANUARY_SHELTER := preload("res://simulation/january_shelter.gd")
const JANUARY_PAYDAY := preload("res://simulation/january_payday.gd")
const JANUARY_HOUSING_CLOSE := preload("res://simulation/january_housing_close.gd")
const JANUARY_MARKET_CLOSE := preload("res://simulation/january_market_close.gd")
const FEBRUARY_TRIAL := preload("res://simulation/february_trial.gd")
const FEBRUARY_WEIGHTS := preload("res://simulation/february_weights.gd")
const FEBRUARY_MARKET := preload("res://simulation/february_market.gd")
const FEBRUARY_CHARTER := preload("res://simulation/february_charter.gd")
const MARCH_ICE := preload("res://simulation/march_ice.gd")
const MARCH_RELIEF := preload("res://simulation/march_relief.gd")
const MARCH_FERRY := preload("res://simulation/march_ferry.gd")
const MARCH_BRIDGE := preload("res://simulation/march_bridge.gd")
const APRIL_FREIGHT := preload("res://simulation/april_freight.gd")
const APRIL_SURVEY := preload("res://simulation/april_survey.gd")
const APRIL_RIVER_HOMES := preload("res://simulation/april_river_homes.gd")
const APRIL_SOWING_PACT := preload("res://simulation/april_sowing_pact.gd")
const MAY_FIELDS := preload("res://simulation/may_fields.gd")
const MAY_LAND_RIGHTS := preload("res://simulation/may_land_rights.gd")
const MAY_COMMON_WORK := preload("res://simulation/may_common_work.gd")
const MAY_SETTLEMENT := preload("res://simulation/may_settlement.gd")
const JUNE_CROSSING := preload("res://simulation/june_crossing.gd")
const JULY_TRIAL := preload("res://simulation/july_trial.gd")
const JULY_RECEIPT := preload("res://simulation/july_receipt.gd")
const JULY_COMPACT := preload("res://simulation/july_compact.gd")
const AUGUST_CONVOY := preload("res://simulation/august_convoy.gd")
const AUGUST_CHARTER := preload("res://simulation/august_charter.gd")
const SEPTEMBER_HARVEST := preload("res://simulation/september1249_harvest.gd")
const SEPTEMBER_SEED := preload("res://simulation/september1249_seed.gd")
const SEPTEMBER_FAIR := preload("res://simulation/september1249_fair.gd")
const SEPTEMBER_ACCOUNTS := preload("res://simulation/september1249_accounts.gd")
const OCTOBER_RESERVE := preload("res://simulation/october1249_reserve.gd")
const OCTOBER_FIRST_FROST := preload("res://simulation/october1249_shelter.gd")
const OCTOBER_RESERVE_HEARING := preload("res://simulation/october1249_hearing.gd")
const OCTOBER_WINTER_COMMITMENT := preload("res://simulation/october1249_winter.gd")
const NOVEMBER_1249_SUPPLY := preload("res://simulation/november1249_supply.gd")
const NOVEMBER_1249_LODGING := preload("res://simulation/november1249_lodging.gd")
const NOVEMBER_1249_HEARING := preload("res://simulation/november1249_hearing.gd")
const NOVEMBER_1249_SMOKE := preload("res://simulation/november1249_smoke.gd")
const DECEMBER_1249_FUEL := preload("res://simulation/december1249_fuel.gd")
const DECEMBER_1249_BREAD := preload("res://simulation/december1249_bread.gd")
const DECEMBER_1249_TESTIMONY := preload("res://simulation/december1249_testimony.gd")
const DECEMBER_1249_YEAR_END := preload("res://simulation/december1249_year_end.gd")
const JANUARY_1250_SUMMONS := preload("res://simulation/january1250_summons.gd")
const JANUARY_1250_REVIEW := preload("res://simulation/january1250_review.gd")
const JANUARY_1250_VERDICT := preload("res://simulation/january1250_verdict.gd")
const JANUARY_1250_FINALE := preload("res://simulation/january1250_finale.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")

# Записи идут по ходу раскрытия дела: старый обоз, новые приказы, свидетели,
# найденное зерно и лишь затем расчёты прежнего князя. Наличие записи в папке
# не превращает слова свидетеля или содержание спорной бумаги в доказанный факт.
static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var facts := state.facts
	if facts.get("father_warned_of_traitor", false):
		var bridge_note := "В книге выдачи сказано, что зимний обоз с зерном для Долинной области проехал по мосту во вторник. По письму плотников, доски сняли ещё в понедельник. Телеги не могли проехать по мосту во вторник.\n\nПодпись в книге похожа на отцовскую. Отец сказал, что этой записи не подписывал. Он попросил выяснить, куда ушли возы."
		if facts.has("forge_priorities"):
			bridge_note += "\n\nГлеб просил починить заслонку плотины. Она защищает от воды другую дорогу, к сухим складам."
		if not facts.get("bridge_receipt_found", false):
			bridge_note += "\n\nУ Лады можно уточнить даты. Накладная зимнего обоза могла уцелеть среди старых бумаг."
		result.append(_entry("Слова отца", "Требуется проверка", bridge_note, "bridge_warning"))
	if facts.get("bridge_receipt_found", false):
		var receipt_note := "Когда протекла крыша амбара, из кладовки вынесли накладную зимнего обоза. В ней указано, что во вторник зерно приняли у Восточных ворот. Под записью стоит подпись возчика Самуила.\n\nВ книге выдачи тот же груз числится на мосту в Долинную область. По накладной можно проверить, где обоз разгрузили. Кто забрал зерно после разгрузки, в бумаге не указано."
		if facts.get("independent_grain_audit_conducted", false):
			receipt_note += "\n\nСудебный писец сверил обе записи. Старосты получили копию сверки."
		var testimony := str(facts.get("bridge_testimony", ""))
		var witness_record: Dictionary = state.story_timeline.resolved.get("east_gate_witness", {})
		if testimony == "document_only":
			receipt_note += "\n\nВы отпустили Самуила без показания. Накладная осталась у Марека."
		elif str(witness_record.get("choice", "")) == "neglected":
			receipt_note += "\n\nСамуил уехал из Ардена до того, как Марек записал его показание. Накладная осталась у Марека."
		elif testimony.is_empty():
			match str(facts.get("winter_convoy_method", "")):
				"gate": receipt_note += "\n\nДарен снял выписку из книги караула. Самуила позвали на встречу к храму."
				"family": receipt_note += "\n\nЛада договорилась о встрече у храма через дочь Самуила. Показания ещё нет."
				"secretary": receipt_note += "\n\nКанцелярия передала Самуилу приглашение в храм и копию накладной. Показания ещё нет."
				_: receipt_note += "\n\nПодпись даёт Мареку имя человека, которого можно расспросить о разгрузке."
		else:
			receipt_note += "\n\nРассказ Самуила о разгрузке Марек записал отдельно."
		result.append(_entry("Накладная из старого амбара", "Документ", receipt_note, "convoy_receipt"))
	if facts.get("bridge_gate_log_copied", false):
		var gate_note := "Дарен снял выписку из книги караула. У Восточных ворот во вторник разгрузили телегу. Караул записал её метку и номер проездного пропуска."
		if facts.get("bridge_gate_log_matched", false):
			gate_note += "\n\nСамуил узнал телегу по метке. В списке Саввы под тем же номером записан приказ о выдаче зерна. По выписке видно, что в книге караула этот номер стоял у обычного пропуска."
		else:
			gate_note += "\n\nМетка поможет опознать телегу. В записи есть место и день разгрузки, имя получателя караул не записал."
		result.append(_entry("Караульная книга Восточных ворот", "Выписка", gate_note, "gate_log"))
	if facts.get("grain_report_read", "") != "" and not state.grain_crisis.findings.is_empty():
		result.append(_entry("Отчёт по амбарам", "Донесение", "Источник: ответ исполнителя, которого вы послали проверить зерновое дело.\nВывод исполнителя: %s\nГраница вывода: это отчёт о его проверке, а не готовый ответ о том, кто выпускал ночные приказы." % state.grain_crisis.findings.back()))
	if facts.get("second_seal_investigation") in ["quiet", "public", "guard_detained"]:
		result.append(_entry("Грамота о переводе Ильи", "Документ", "Караул вывел Илью Луня по грамоте о переводе. В другой тюрьме его не видели. На грамоте стоит дата после смерти князя и оттиск его дорожной печати. Этой печатью обычно заверяли пропуска обозов.\n\nКто передал грамоту караулу, в самой бумаге не указано. Дворцовый писец Савва, брат Ильи, в тот день не вышел на службу.", "transfer_order"))
	elif facts.get("second_seal_investigation") == "trail_cold":
		result.append(_entry("Грамота о переводе Ильи", "След оборвался", "Караул вывел Илью Луня по грамоте, датированной после смерти князя. Семья его брата Саввы ушла из дома. В печи остались обгоревшие черновики.\n\nКто написал приказ и кто принёс его караулу, пока установить не удалось.", "transfer_order"))
	match str(facts.get("bridge_testimony", "")):
		"sealed":
			var witness_note := "Самуил описал Мареку свою телегу и человека, который забрал зерно у Восточных ворот. Кому служил этот человек, возчик не знает. Имя Самуила хранится под печатью до суда."
			if facts.get("bridge_witness_refuge") == "safe_house":
				witness_note += "\n\nЛада укрыла Самуила и его дочь у мельничихи. Связь с семьёй держит Марек."
			result.append(_entry("Показание возчика", "Закрытое показание", witness_note, "witness_testimony"))
		"public":
			var witness_note := "У Восточных ворот Самуил показал старшинам свою подпись и описал человека, который ждал телегу. Теперь эти сведения ходят по городу. Если те же подробности найдутся в письме, важно установить, когда его написали."
			if facts.get("bridge_gate_log_copied", false) and not facts.get("bridge_gate_log_matched", false):
				witness_note += "\n\nУ Марека есть выписка из книги ворот. Для сверки номера пропуска нужен список распоряжений, который мог сохранить Савва."
			result.append(_entry("Объяснение возчика", "Публичное показание", witness_note, "public_witness_testimony"))
	var household := _ruta_debt_entry(state)
	if not household.is_empty():
		result.append(household)
	if facts.get("missing_armory_payment", false):
		var payment := "Ярина сверила платёж за кузнечный заказ с княжескими счетами. Строку о получателе дописали после сдачи ведомости. Возчиков с таким именем в списке дворов нет."
		if facts.get("armory_order_mark_similarity", false):
			payment += " Марек заметил похожий росчерк на грамоте о переводе Ильи. Кого искать, лучше спросить у писца, принимавшего счёт."
		result.append(_entry("Платёж за кузнечный заказ", "Сверка двух книг", payment))
	var letter := _letter_entry(str(facts.get("aglaia_letter", "")), bool(facts.get("aglaia_witness_silent", false)))
	if not letter.is_empty():
		match str(facts.get("milena_account", "")):
			"voluntary": letter["text"] += "\n\nМилена сказала судье, что гость передал ей уже сложенный лист у лестницы. Кто написал письмо, она не видела. Судья снял вечерние явки."
			"closed": letter["text"] += "\n\nПо вашему распоряжению вечерние явки отменили. Письмо и запись караульного остались в деле."
			"lapsed": letter["text"] += "\n\nСрок вечерних явок истёк. Письмо и запись караульного остались в деле. Судья с Миленой не говорил."
		letter["id"] = "milena_letter"
		result.append(letter)
	if facts.get("aglaia_grey_guest", false):
		var guest_alias := str(facts.get("aglaia_guest_alias", ""))
		if not guest_alias.is_empty():
			var account := "По записке Аглаи, постоялец назвался торговцем по имени %s. Он расспрашивал о дворцовых писцах и заплатил за комнату северными монетами. Названное имя ещё нужно проверить." % guest_alias
			if facts.get("aglaia_alias_match", false):
				account += "\n\nТем же именем расписались за воз в списке Саввы. Сам Савва того человека не видел."
			result.append(_entry("Приезжий из дома Аглаи", "Имя повторилось в списке" if facts.get("aglaia_alias_match", false) else "Со слов Аглаи", account))
		elif facts.get("aglaia_letter") == "statements_compared":
			result.append(_entry("Приезжий из дома Аглаи", "Два показания", "В записи Милены гость в сером плаще подал ей лист у лестницы. Аглая запомнила такой плащ, но видела лист на столе рядом с платой за комнату. Писец сохранил обе записи. Неясно, один ли это лист. Имени гостя никто не назвал."))
		else:
			result.append(_entry("Приезжий из дома Аглаи", "Зацепка", "Аглая сообщила, что гость расспрашивал о писцах и платил северными монетами. Кто он и по чьей просьбе пришёл, пока неизвестно."))
	var savva_proof := _savva_proof_entry(facts)
	if not savva_proof.is_empty():
		result.append(savva_proof)
	var savva_account := _savva_statement_entry(facts)
	if not savva_account.is_empty():
		if savva_proof.is_empty():
			savva_account["id"] = "savva_account"
		result.append(savva_account)
	var custody := str(facts.get("second_seal_custody", ""))
	var grain_restitution := _grain_restitution_entry(state)
	if not grain_restitution.is_empty():
		result.append(grain_restitution)
	var autumn_grain := _autumn_grain_entry(facts)
	if not autumn_grain.is_empty():
		result.append(autumn_grain)
	var milling := _milling_invoice_entry(state)
	if not milling.is_empty():
		result.append(milling)
	if facts.get("family_letter_reply") == "trust_through_lada":
		result.append(_entry("Смена у детской", "Со слов Аделы", "Адела передала через Ладу: незнакомца заметили, пока двое сменщиков спорили у кухни. Надо сверить время с журналом караула. Пока ясно, в какую смену он прошёл, а помог ли ему кто-то из караульных — нет."))
	var ledger := str(facts.get("fathers_ledger", ""))
	match ledger:
		"stolen_page":
			result.append(_entry("Архив старого князя", "Часть утрачена", "Осмотр книги: последняя страница вырвана. На уцелевших листах есть прежние расчёты, но всю цепочку получателей восстановить нельзя.\nГраница вывода: недостающий лист не доказывает, кто его забрал и кто изготовил новые приказы."))
		"published", "inner_circle", "network_reactivated":
			result.append(_entry("Книга отцовских выплат", "Документ", "В старой книге записаны расчёты с северными офицерами, старостами и «В. Речным», в том числе выдачи зерна. Это записи об обязательствах прежнего двора, а не новые приказы от вашего имени.\nПока неизвестно: кто подготовил ночные грамоты после смерти отца. Получатель прежней выплаты и автор нового подлога — не обязательно один человек; их связь нужно доказывать отдельно."))
	match custody:
		"crown": result.append(_entry("Вторая печать", "Предмет возвращён", "Передача подтверждена: Вардан отдал печать при свидетелях. Теперь она находится в замке.\nГраница вывода: владение предметом после его возвращения не отвечает, кто и когда заверял им прежние грамоты. Эти приказы остаются отдельным предметом проверки."))
		"judges": result.append(_entry("Вторая печать", "В описи судей", "Передача подтверждена: после задержания Вардана печать приняли при свидетелях и внесли в судебную опись.\nДля слушания есть предмет и запись о его приёме. Обвинение в изготовлении конкретных приказов всё равно требует документов и показаний."))
		"unknown": result.append(_entry("Вторая печать", "Местонахождение неизвестно", "Известно: сделка сорвалась. После неё никто не подтвердил, у кого остался предмет.\nНе считать печать возвращённой. Сохранившиеся бумаги и показания можно оценивать отдельно от её поисков."))
	if facts.get("vardan_stance") == "inside_council":
		result.append(_vardan_claims_entry(facts))
	match str(facts.get("ilya_reply", "")):
		"letter":
			result.append(_entry("Илья после перевода", "Письмо, почерк опознан", "После сделки Вардан передал Ладе письмо. Савва узнал почерк брата. Илья писал с другого берега и просил пока не ждать его домой. Адреса нет. Письмо говорит, что он был жив, когда писал. Где он сейчас, неизвестно."))
		"unconfirmed":
			result.append(_entry("Илья после перевода", "Расписка лодочника", "У Вардана нашли расписку об оплате речной переправы для Ильи Луня. Свидетеля, который видел бы его в лодке, пока не нашли."))
	var review: Dictionary = facts.get("night_order_review", {})
	match str(review.get("result", "")):
		"confirmed":
			result.append(_entry("Приказы ночной тревоги", "Одна подмена подтверждена", str(review.get("outcome", ""))))
		"incomplete":
			result.append(_entry("Приказы ночной тревоги", "Сверка не дала достаточных сведений", str(review.get("outcome", ""))))
		_:
			if facts.has("second_seal_crisis"):
				result.append(_entry("Приказы ночной тревоги", "Отдельная сверка не проведена",
					"Мареку нужно проверить бумаги о сменах и складах, которые предъявили в ночь тревоги. Ранний подлог и прежние выплаты не устанавливают, кто отправил эти грамоты."))
	_add_october_records(result, state)
	_add_november_records(result, state)
	_add_december_records(result, state)
	_add_january_records(result, state)
	_add_february_records(result, state)
	_add_march_records(result, state)
	_add_april_records(result, state)
	_add_may_records(result, state)
	_add_june_records(result, state)
	_add_summer_records(result, state)
	_add_september1249_records(result, state.facts)
	_add_october1249_records(result, state.facts)
	_add_november1249_records(result, state.facts)
	_add_december1249_records(result, state.facts)
	_add_january1250_records(result, state.facts)
	return result

static func _add_december_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("december_chapter", {})
	if chapter.is_empty():
		return
	var note := str(chapter.get("luka_note", ""))
	if not note.is_empty():
		result.append(_entry("Записка Луки о врачебном обходе", "Записано после разговора", note, "december_luka_note"))
	var records: Dictionary = chapter.get("records", {})
	var round_order: Dictionary = records.get(DECEMBER_GATE.CASE_ID, {})
	if not round_order.is_empty():
		result.append(_entry(str(round_order["title"]), "Распоряжение об обходе", str(round_order["outcome"]), "december_winter_round"))
		var receipt: Dictionary = state.facts.get(DECEMBER_GATE.FACT, {})
		var arrival := str(receipt.get("arrival_text", ""))
		if receipt.get("finished", false) and not arrival.is_empty():
			result.append(_entry("Отчёт о декабрьской помощи", "Помощь подтверждена", arrival, "december_round_receipt"))
	_add_chapter_record(result, records, DECEMBER_HEARING.CASE_ID, DECEMBER_HEARING.FACT, "Решение о ночном проходе")
	_add_chapter_record(result, records, DECEMBER_HOUSEHOLDS.CASE_ID, "december_winter_guarantors", "Назначено место ночлега")
	var daren_note := str(chapter.get("daren_note", ""))
	if not daren_note.is_empty():
		result.append(_entry("Записка Дарена о речных воротах", "Записано после разговора", daren_note, "december_daren_note"))
	var gate_order: Dictionary = records.get(DECEMBER_GATE_REVIEW.CASE_ID, {})
	if not gate_order.is_empty():
		var finding := str(gate_order["outcome"])
		var handover: Dictionary = state.facts.get(DECEMBER_GATE_REVIEW.FACT, {})
		if handover.get("claim_evidence") == "neighbor_heard_lantern":
			finding += "\n\nМарек записал показание соседки о старом сборе. Она слышала слова «за фонарь». Кому отдали монету, она не видела."
		result.append(_entry(str(gate_order["title"]), "Установлен порядок передачи ключа", finding, DECEMBER_GATE_REVIEW.FACT))
	var shelter: Dictionary = state.facts.get(DECEMBER_SHELTER.FACT, {})
	var shelter_status := "Жильё закреплено до весны"
	if shelter.get("temporary_until") == "new_year":
		shelter_status = "Одной семье ещё нужен зимний адрес"
	_add_chapter_record(result, records, DECEMBER_SHELTER.CASE_ID, DECEMBER_SHELTER.FACT, shelter_status)
	_add_chapter_record(result, records, DECEMBER_WINTER_WATCH.CASE_ID, DECEMBER_WINTER_WATCH.FACT, "Назначен порядок снабжения")

static func _add_january_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("january_chapter", {})
	var miron_note := str(chapter.get("miron_note", ""))
	var records: Dictionary = chapter.get("records", {})
	if records.is_empty() and miron_note.is_empty():
		return
	_add_chapter_record(result, records, JANUARY_SUPPLY.CASE_ID, JANUARY_SUPPLY.FACT, "Поручение о доставке")
	var supply: Dictionary = state.facts.get(JANUARY_SUPPLY.FACT, {})
	var arrival := str(supply.get("arrival_text", ""))
	if records.has(JANUARY_SUPPLY.CASE_ID) and supply.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Отчёт о январской доставке", "Список получателей сверили", arrival, "january_supply_receipt"))
	var toll: Dictionary = state.facts.get(JANUARY_TOLL.FACT, {})
	var toll_status := "Жалоба остаётся открытой" if toll.get("claim_open", true) else "Монету вернули"
	_add_chapter_record(result, records, JANUARY_TOLL.CASE_ID, JANUARY_TOLL.FACT, toll_status)
	var bakery: Dictionary = state.facts.get(JANUARY_BAKERY.FACT, {})
	var bakery_status := "Получатели хлеба записаны"
	if int(bakery.get("bread_credit_families", 0)) > 0:
		bakery_status = "Записан срок возврата долга"
	_add_chapter_record(result, records, JANUARY_BAKERY.CASE_ID, JANUARY_BAKERY.FACT, bakery_status)
	var shelter: Dictionary = state.facts.get(JANUARY_SHELTER.FACT, {})
	var shelter_status := "Жильё закреплено до весны"
	if shelter.get("open", false):
		shelter_status = "Дали временный ночлег"
	_add_chapter_record(result, records, JANUARY_SHELTER.CASE_ID, JANUARY_SHELTER.FACT, shelter_status)
	if not miron_note.is_empty():
		result.append(_entry("Записка Мирона об оплате на пристани", "Записано после разговора", miron_note, "january_miron_note"))
	_add_chapter_record(result, records, JANUARY_PAYDAY.CASE_ID, JANUARY_PAYDAY.FACT, "Распоряжение о выплатах")
	var payday: Dictionary = state.facts.get(JANUARY_PAYDAY.FACT, {})
	var payment_report := str(payday.get("arrival_text", ""))
	if records.has(JANUARY_PAYDAY.CASE_ID) and payday.get("finished", false) and not payment_report.is_empty():
		result.append(_entry("Отчёт о расчёте на пристани", "Книгу выплат сверили", payment_report, "january_payday_receipt"))
	var late_housing: Dictionary = state.facts.get(JANUARY_HOUSING_CLOSE.FACT, {})
	var late_housing_status := "Для одной семьи жильё ещё ищут" if late_housing.get("open", false) else "Жильё закреплено до весны"
	_add_chapter_record(result, records, JANUARY_HOUSING_CLOSE.CASE_ID, JANUARY_HOUSING_CLOSE.FACT, late_housing_status)
	_add_chapter_record(result, records, JANUARY_MARKET_CLOSE.CASE_ID, JANUARY_MARKET_CLOSE.FACT, "Распорядок на первую неделю февраля")

static func _add_february_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("february_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	_add_chapter_record(result, records, FEBRUARY_TRIAL.CASE_ID, FEBRUARY_TRIAL.FACT, "Распоряжение о разгрузке")
	var trial: Dictionary = state.facts.get(FEBRUARY_TRIAL.FACT, {})
	var arrival := str(trial.get("arrival_text", ""))
	if records.has(FEBRUARY_TRIAL.CASE_ID) and trial.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Отчёт о первой февральской разгрузке", "Список принятых возов сверили", arrival, "february_trial_receipt"))
	var note := str(chapter.get("marta_note", ""))
	if not note.is_empty():
		result.append(_entry("Записка Марты о весе шерсти", "Записано после разговора", note, "february_marta_note"))
	var weights: Dictionary = state.facts.get(FEBRUARY_WEIGHTS.FACT, {})
	var weight_status := "Спорный мешок оставили до сверки" if int(weights.get("pending_sacks", 0)) > 0 else "Все три мешка выдали"
	_add_chapter_record(result, records, FEBRUARY_WEIGHTS.CASE_ID, FEBRUARY_WEIGHTS.FACT, weight_status)
	var market: Dictionary = state.facts.get(FEBRUARY_MARKET.FACT, {})
	var market_status := "Январское обещание выполнено" if market.get("workshop_stall_delivered", false) else "Места распределили"
	_add_chapter_record(result, records, FEBRUARY_MARKET.CASE_ID, FEBRUARY_MARKET.FACT, market_status)
	var charter: Dictionary = state.facts.get(FEBRUARY_CHARTER.FACT, {})
	var charter_status := "Спорный мешок выдали, порядок разгрузки утверждён" if int(charter.get("settled_wool_sacks", 0)) > 0 else "Порядок разгрузки утверждён"
	_add_chapter_record(result, records, FEBRUARY_CHARTER.CASE_ID, FEBRUARY_CHARTER.FACT, charter_status)

static func _add_march_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("march_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	_add_chapter_record(result, records, MARCH_ICE.CASE_ID, MARCH_ICE.FACT, "Распоряжение о последней подводе")
	var ice: Dictionary = state.facts.get(MARCH_ICE.FACT, {})
	var arrival := str(ice.get("arrival_text", ""))
	if records.has(MARCH_ICE.CASE_ID) and ice.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Отчёт о вывозе перед ледоходом", "Вывезенное подтвердили", arrival, "march_ice_receipt"))
	var note := str(chapter.get("lada_note", ""))
	if not note.is_empty():
		result.append(_entry("Записка Лады о семьях с низкого берега", "Записано после разговора", note, "march_lada_note"))
	var relief: Dictionary = state.facts.get(MARCH_RELIEF.FACT, {})
	var relief_status := "Обеим семьям дали жильё до конца марта"
	if int(relief.get("remaining_households", 0)) > 0:
		relief_status = "Одной семье ещё нужна комната"
		if relief.get("temporary_until") == "third_march_week":
			relief_status = "Одной семье дали временную комнату"
	_add_chapter_record(result, records, MARCH_RELIEF.CASE_ID, MARCH_RELIEF.FACT, relief_status)
	_add_chapter_record(result, records, MARCH_FERRY.CASE_ID, MARCH_FERRY.FACT, "Первый день переправы подтверждён")
	var crossing: Dictionary = state.facts.get(MARCH_BRIDGE.FACT, {})
	var crossing_status := "Весенний порядок переправы согласован"
	if crossing.get("upper_landing_ready", false):
		crossing_status = "Верхний спуск к воде готов"
	elif crossing.get("survey_due") == "second_april_week":
		crossing_status = "Назначен срок подготовки сметы"
	_add_chapter_record(result, records, MARCH_BRIDGE.CASE_ID, MARCH_BRIDGE.FACT, crossing_status)

static func _add_april_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("april_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	_add_chapter_record(result, records, APRIL_FREIGHT.CASE_ID, APRIL_FREIGHT.FACT, "Распоряжение о семенах и подвозе")
	var freight: Dictionary = state.facts.get(APRIL_FREIGHT.FACT, {})
	var arrival := str(freight.get("arrival_text", ""))
	if records.has(APRIL_FREIGHT.CASE_ID) and freight.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Отчёт о первом апрельском подвозе", "Доставку подтвердили", arrival, "april_freight_receipt"))
	var survey: Dictionary = state.facts.get(APRIL_SURVEY.FACT, {})
	var survey_status := "Порядок переправы сверили"
	if survey.get("public_estimate", false):
		survey_status = "Расчёт стоимости обнародован"
	elif survey.get("survey_available", false):
		survey_status = "Расчёт стоимости приняли"
	_add_chapter_record(result, records, APRIL_SURVEY.CASE_ID, APRIL_SURVEY.FACT, survey_status)
	var homes: Dictionary = state.facts.get(APRIL_RIVER_HOMES.FACT, {})
	var homes_status := "Обе семьи вернулись в свои дома"
	if int(homes.get("repair_pending", 0)) > 0:
		homes_status = "Одной семье дали временную комнату"
	_add_chapter_record(result, records, APRIL_RIVER_HOMES.CASE_ID, APRIL_RIVER_HOMES.FACT, homes_status)
	_add_chapter_record(result, records, APRIL_SOWING_PACT.CASE_ID, APRIL_SOWING_PACT.FACT, "Условия начала сева согласовали")

static func _add_may_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("may_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	_add_chapter_record(result, records, MAY_FIELDS.CASE_ID, MAY_FIELDS.FACT, "Распоряжение о посеве")
	var fields: Dictionary = state.facts.get(MAY_FIELDS.FACT, {})
	var arrival := str(fields.get("arrival_text", ""))
	if records.has(MAY_FIELDS.CASE_ID) and fields.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Отчёт о посеве на трёх полях", "Старосты подтвердили посев", arrival, "may_fields_receipt"))
	var note := str(chapter.get("miron_note", ""))
	if not note.is_empty():
		result.append(_entry("Записка Мирона о спорной полосе", "Записано после разговора", note, "may_miron_note"))
	var land: Dictionary = state.facts.get(MAY_LAND_RIGHTS.FACT, {})
	var land_status := "Условия пользования землёй записали"
	if land.get("boundary_confirmed", false):
		land_status = "Границу подтвердили"
	elif land.get("rule") == "restore_old_line" and land.get("temporary_until") == "second_june_week":
		land_status = "Разбор назначили на вторую неделю июня"
	elif land.get("temporary_until") == "second_june_week":
		land_status = "Записали срок временного порядка до конца второй недели июня"
	_add_chapter_record(result, records, MAY_LAND_RIGHTS.CASE_ID, MAY_LAND_RIGHTS.FACT, land_status)
	_add_chapter_record(result, records, MAY_COMMON_WORK.CASE_ID, MAY_COMMON_WORK.FACT, "Общие работы подтвердили")
	_add_chapter_record(result, records, MAY_SETTLEMENT.CASE_ID, MAY_SETTLEMENT.FACT, "Срок содержания полевой дороги записали")

static func _add_june_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("june_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	var crossing: Dictionary = state.facts.get(JUNE_CROSSING.FACT, {})
	var arrival := str(crossing.get("arrival_text", ""))
	if records.has(JUNE_CROSSING.CASE_ID) and crossing.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Июньская запись о подвозе", "Записано после ливня", arrival, "june_crossing_register"))

static func _add_summer_records(result: Array[Dictionary], state: WorldState) -> void:
	var july: Dictionary = state.facts.get("july_chapter", {})
	var july_records: Dictionary = july.get("records", {})
	var arrival := JULY_TRIAL.arrival(state)
	if july_records.has(JULY_TRIAL.CASE_ID) and not arrival.is_empty():
		result.append(_entry("Запись о подвозе на июльский торг", "Подтверждена при разгрузке", arrival, "july_trial_register"))
	var receipt: Dictionary = state.facts.get(JULY_RECEIPT.FACT, {})
	var receipt_status := "Ответ двора"
	if int(receipt.get("toll_paid", 0)) > 0:
		receipt_status = "Расписка об уплате"
	elif receipt.get("proof", false):
		receipt_status = "Заверенная копия требования"
	_add_chapter_record(result, july_records, JULY_RECEIPT.CASE_ID, "july_toll_record", receipt_status)
	var compact: Dictionary = state.facts.get(JULY_COMPACT.FACT, {})
	var july_status := "Пропуска до конца августа" if compact.get("signed", false) else "Подвоз своим берегом"
	_add_chapter_record(result, july_records, JULY_COMPACT.CASE_ID, "july_passage_order", july_status)
	var august: Dictionary = state.facts.get("august_chapter", {})
	var august_records: Dictionary = august.get("records", {})
	var convoy_arrival := AUGUST_CONVOY.arrival(state)
	if august_records.has(AUGUST_CONVOY.CASE_ID) and not convoy_arrival.is_empty():
		result.append(_entry("Запись о подвозе на августовский торг", "Сверено по прибывшему грузу", convoy_arrival, "august_convoy_register"))
	var charter: Dictionary = state.facts.get(AUGUST_CHARTER.FACT, {})
	var august_status := "Договор до первого осеннего торга" if charter.get("signed", false) else "Порядок осенней разгрузки"
	_add_chapter_record(result, august_records, AUGUST_CHARTER.CASE_ID, "august_trade_charter", august_status)

static func _add_september1249_records(result: Array[Dictionary], facts: Dictionary) -> void:
	var chapter: Dictionary = facts.get("september1249_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	var harvest: Dictionary = facts.get(SEPTEMBER_HARVEST.FACT, {})
	var arrival := str(harvest.get("arrival_text", ""))
	if records.has(SEPTEMBER_HARVEST.CASE_ID) and harvest.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Ведомость обмера урожая", "Сентябрь 1249 года · отчёт первой недели", arrival, "september1249_harvest_register"))
	_add_chapter_record(result, records, SEPTEMBER_SEED.CASE_ID, "september1249_seed_record", "Сентябрь 1249 года · записи старост")
	_add_chapter_record(result, records, SEPTEMBER_FAIR.CASE_ID, "september1249_fair_record", "Сентябрь 1249 года · первый осенний торг")
	_add_chapter_record(result, records, SEPTEMBER_ACCOUNTS.CASE_ID, "september1249_account_record", "Сентябрь 1249 года · расчёт после торга")

static func _add_october1249_records(result: Array[Dictionary], facts: Dictionary) -> void:
	var chapter: Dictionary = facts.get("october1249_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	var reserve: Dictionary = facts.get(OCTOBER_RESERVE.FACT, {})
	var arrival := str(reserve.get("arrival_text", ""))
	if records.has(OCTOBER_RESERVE.CASE_ID) and reserve.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Ведомость осенней выдачи", "Октябрь 1249 года · проверка амбарного запаса", arrival, "october1249_reserve_register"))
	_add_chapter_record(result, records, OCTOBER_FIRST_FROST.CASE_ID, "october1249_shelter_record", "Октябрь 1249 года · распоряжение о жилье")
	_add_chapter_record(result, records, OCTOBER_RESERVE_HEARING.CASE_ID, "october1249_hearing_record", "Октябрь 1249 года · разбор ведомости")
	_add_chapter_record(result, records, OCTOBER_WINTER_COMMITMENT.CASE_ID, "october1249_winter_record", "Октябрь 1249 года · порядок зимней выдачи")

static func _add_november1249_records(result: Array[Dictionary], facts: Dictionary) -> void:
	var chapter: Dictionary = facts.get("november1249_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	var supply: Dictionary = facts.get(NOVEMBER_1249_SUPPLY.FACT, {})
	var arrival := str(supply.get("arrival_text", ""))
	if records.has(NOVEMBER_1249_SUPPLY.CASE_ID) and supply.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Расписка о ноябрьском подвозе", "Ноябрь 1249 года · подтверждённая приёмка", arrival, "november1249_supply_register"))
	_add_chapter_record(result, records, NOVEMBER_1249_LODGING.CASE_ID, "november1249_lodging_record", "Ноябрь 1249 года · распоряжение о жилье")
	_add_chapter_record(result, records, NOVEMBER_1249_HEARING.CASE_ID, "november1249_hearing_record", "Ноябрь 1249 года · разбор выдачи хлеба")
	_add_chapter_record(result, records, NOVEMBER_1249_SMOKE.CASE_ID, "november1249_smoke_record", "Ноябрь 1249 года · распоряжение о пекарне")

static func _add_december1249_records(result: Array[Dictionary], facts: Dictionary) -> void:
	var chapter: Dictionary = facts.get("december1249_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	var fuel: Dictionary = facts.get(DECEMBER_1249_FUEL.FACT, {})
	var arrival := str(fuel.get("arrival_text", ""))
	if records.has(DECEMBER_1249_FUEL.CASE_ID) and fuel.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Ведомость топлива и печей", "Декабрь 1249 года · подтверждённая приёмка", arrival, "december1249_fuel_register"))
	_add_chapter_record(result, records, DECEMBER_1249_BREAD.CASE_ID, "december1249_bread_record", "Декабрь 1249 года · выдача хлеба")
	_add_chapter_record(result, records, DECEMBER_1249_TESTIMONY.CASE_ID, "december1249_testimony_record", "Декабрь 1249 года · сверка пути зимнего обоза")
	_add_chapter_record(result, records, DECEMBER_1249_YEAR_END.CASE_ID, "december1249_year_end_record", "Декабрь 1249 года · итоговый совет")

static func _add_january1250_records(result: Array[Dictionary], facts: Dictionary) -> void:
	var chapter: Dictionary = facts.get("january1250_chapter", {})
	var records: Dictionary = chapter.get("records", {})
	var summons: Dictionary = facts.get(JANUARY_1250_SUMMONS.FACT, {})
	var arrival := str(summons.get("arrival_text", ""))
	if records.has(JANUARY_1250_SUMMONS.CASE_ID) and summons.get("finished", false) and not arrival.is_empty():
		result.append(_entry("Протокол приёмки от старост", "Январь 1250 года · сверка зимних списков", arrival, "january1250_assembly_register"))
	_add_chapter_record(result, records, JANUARY_1250_REVIEW.CASE_ID, "january1250_review_record", "Январь 1250 года · вывод сверки")
	_add_chapter_record(result, records, JANUARY_1250_VERDICT.CASE_ID, "january1250_verdict_record", "Январь 1250 года · решение о старом обозе")
	_add_chapter_record(result, records, JANUARY_1250_FINALE.CASE_ID, "january1250_finale_record", "Январь 1250 года · последняя грамота")

static func _add_chapter_record(result: Array[Dictionary], records: Dictionary, case_id: String, entry_id: String, status: String) -> void:
	var record: Dictionary = records.get(case_id, {})
	if not record.is_empty():
		result.append(_entry(str(record["title"]), status, str(record["outcome"]), entry_id))

static func _add_november_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("november_chapter", {})
	if chapter.is_empty():
		return
	var note := str(chapter.get("lada_note", ""))
	if not note.is_empty():
		result.append(_entry("Записка Лады о дворах у реки", "Записано после разговора", note, "november_lada_note"))
	var records: Dictionary = chapter.get("records", {})
	var frost: Dictionary = records.get(NOVEMBER_FROST.CASE_ID, {})
	if not frost.is_empty():
		result.append(_entry(str(frost["title"]), "Распоряжение о выдаче", str(frost["outcome"]), "november_first_frost"))
		var delivery: Dictionary = state.facts.get(NOVEMBER_FROST.FACT, {})
		var arrival := str(delivery.get("arrival_text", ""))
		if delivery.get("finished", false) and not arrival.is_empty():
			result.append(_entry("Расписка о ноябрьской выдаче", "Приёмка подтверждена", arrival, "november_frost_receipt"))
	var watch: Dictionary = records.get("winter_watch", {})
	if not watch.is_empty():
		result.append(_entry(str(watch["title"]), "Назначены ответственные", str(watch["outcome"]), "november_winter_watch"))
	var households: Dictionary = records.get("north_households", {})
	if not households.is_empty():
		result.append(_entry(str(households["title"]), "Распоряжение о ночлеге", str(households["outcome"]), "november_north_households"))
	var daren_note := str(chapter.get("daren_note", ""))
	if not daren_note.is_empty():
		result.append(_entry("Записка Дарена о ночной дороге", "Записано после разговора", daren_note, "november_daren_note"))
	var path: Dictionary = records.get(NOVEMBER_NIGHT_PATH.CASE_ID, {})
	if not path.is_empty():
		result.append(_entry(str(path["title"]), "Распоряжение о проходе", str(path["outcome"]), "november_night_path"))
		var confirmed: Dictionary = state.facts.get(NOVEMBER_NIGHT_PATH.FACT, {})
		var arrival := str(confirmed.get("arrival_text", ""))
		if confirmed.get("finished", false) and not arrival.is_empty():
			result.append(_entry("Отчёт о ночном проходе", "Итог подтверждён", arrival, "november_night_receipt"))
	var road: Dictionary = records.get(NOVEMBER_WINTER_ROAD.CASE_ID, {})
	if not road.is_empty():
		result.append(_entry(str(road["title"]), "Назначены работы на декабрь", str(road["outcome"]), "november_winter_road"))
	var lodging: Dictionary = records.get(NOVEMBER_LODGING.CASE_ID, {})
	if not lodging.is_empty():
		result.append(_entry(str(lodging["title"]), "Назначено место ночлега", str(lodging["outcome"]), "november_lodging_register"))

static func _add_october_records(result: Array[Dictionary], state: WorldState) -> void:
	var chapter: Dictionary = state.facts.get("october_chapter", {})
	if chapter.is_empty():
		return
	var witness := str(chapter.get("granary_note", ""))
	if not witness.is_empty():
		result.append(_entry("Весовая записка Марты", "Найдена при осмотре груза", witness, "october_ford_witness"))
	var records: Dictionary = chapter.get("records", {})
	var review: Dictionary = records.get("ford_review", {})
	if not review.is_empty():
		var title := str(review.get("title", "Октябрьская переправа"))
		result.append(_entry(title, "Октябрьское решение", str(review["outcome"]), "october_ford_review"))
	var milling := _october_milling_entry(state)
	if not milling.is_empty():
		result.append(milling)
	var shelter := _october_shelter_entry(state.facts)
	if not shelter.is_empty():
		result.append(shelter)
	var market_note := str(chapter.get("market_note", ""))
	if not market_note.is_empty():
		result.append(_entry("Записка с рынка о новом обозе", "Записано на рынке", market_note, "october_market_note"))
	var convoy: Dictionary = records.get("next_ford_convoy", {})
	if not convoy.is_empty():
		result.append(_entry(str(convoy["title"]), "Распоряжение об обозе", str(convoy["outcome"]), "october_next_convoy"))
	var fair := _october_market_debt_entry(state.facts)
	if not fair.is_empty():
		result.append(fair)
	var winter: Dictionary = records.get("winter_stores", {})
	if not winter.is_empty():
		result.append(_entry(str(winter["title"]), "Распоряжение о зимних запасах", str(winter["outcome"]), "october_winter_stores"))
	var intake: Dictionary = state.facts.get(OCTOBER_WINTER_STORE.FACT, {})
	var received := int(intake.get("merchant_flour_received", 0))
	if received > 0:
		var amount := RESOURCE_PRICE.caption({"grain": received}).replace("зерна", "муки")
		var receipt := "К концу четвёртой недели купец довёз остаток из обоза. Покупатели сверили вес. В расписке — %s." % amount
		result.append(_entry("Расписка о последней партии муки", "Доставлено покупателям", receipt, "october_flour_receipt"))

static func _october_milling_entry(state: WorldState) -> Dictionary:
	const TITLE := "Октябрьский расчёт за зимний помол"
	const ID := "october_milling_invoice"
	var payment: Dictionary = state.facts.get(OCTOBER_MILL.FACT, {})
	match str(payment.get("status", "")):
		"paid":
			var amount := _milling_coins(int(payment["paid"]))
			return _entry(TITLE, "Счёт закрыт", "Мельник получил остаток по сентябрьской расписке. Расход казны в октябре — %s." % amount, ID)
		"grain_settlement":
			var amount := RESOURCE_PRICE.caption({"grain": int(payment["grain"])})
			return _entry(TITLE, "Счёт закрыт зерном", "Мельник принял зерно из княжеского амбара в счёт остатка по сентябрьской расписке. В расходной книге — %s." % amount, ID)
		"acknowledged":
			var remaining := _milling_coins(int(payment.get("remaining", OCTOBER_MILL.outstanding_balance(state))))
			return _entry(TITLE, "Просрочка признана", "Марек выдал работникам копию записи о долге. Остаток к выплате — %s. Нового срока в записи нет." % remaining, ID)
	return {}

static func _october_market_debt_entry(facts: Dictionary) -> Dictionary:
	const TITLE := "Зимний помол. Запись октябрьского торга"
	const ID := "october_market_debt"
	var payment: Dictionary = facts.get(OCTOBER_MARKET_DEBT.FACT, {})
	match str(payment.get("status", "")):
		"treasury_paid":
			var amount := _milling_coins(int(payment["treasury_paid"]))
			return _entry(TITLE, "Казна закрыла счёт", "Мельник получил деньги на торге и вернул расписку. По старому счёту расход казны — %s." % amount, ID)
		"guild_settled":
			var amount := _milling_coins(int(payment["guild_paid"]))
			var fairs := int(payment["stall_market_days"])
			return _entry(TITLE, "Цех закрыл счёт", "Мельник расписался в получении. Хлебный цех внёс %s и получил княжескую лавку без платы на %d ближайших торга." % [amount, fairs], ID)
		"unpaid":
			var remaining := _milling_coins(int(payment["remaining"]))
			return _entry(TITLE, "Счёт остаётся открытым", "Марек подтвердил сумму при старшинах на торге. Мельник не получил платы. Остаток — %s." % remaining, ID)
	return {}

static func _october_shelter_entry(facts: Dictionary) -> Dictionary:
	const TITLE := "Октябрьские пропуска семей"
	const ID := "october_gate_shelter"
	var lodging: Dictionary = facts.get(OCTOBER_SHELTER.FACT, {})
	match str(lodging.get("lodging", "")):
		"town_house":
			return _entry(TITLE, "Городской адрес", "В октябрьских пропусках указан дом при лекарне. Семьи могут ночевать в городе до конца месяца.", ID)
		"parish_homes":
			return _entry(TITLE, "Дневной вход", "Лада записала семьи у приходских хозяев. Писарь выдал дневные пропуска и отметил у караула, кто ходит к лекарю.", ID)
		"guard_yard":
			return _entry(TITLE, "Доступ к лекарю с рассвета", "Ночлег остался в сторожевом дворе. Караул пропускает записанных к лекарю раньше общей очереди.", ID)
	return {}

static func _savva_proof_entry(facts: Dictionary) -> Dictionary:
	if not facts.get("second_seal_order_proof", false):
		return {}
	var note := "Марек подтвердил подмену одного из ранних распоряжений. Кто составил ложную грамоту, пока неизвестно."
	if facts.get("bridge_gate_log_matched", false):
		note = "Самуил опознал свою телегу. Номер её проездного пропуска совпал с номером приказа о зерне в списке Саввы. Канцелярия такого приказа не выдавала. Подмена распоряжения подтверждена. Кто её устроил, пока неизвестно."
	elif facts.get("marek_copy_saved", false):
		note = "Марек проверил номера, которые передал Савва. В сохранённой копии реестра под ними стоят обычные проездные пропуска. Номера использовали для подложных приказов. Кто их заказал, по копии не узнать."
	elif facts.get("bridge_testimony") == "sealed" and facts.get("savva_fate") in ["protected_witness", "voluntary_witness"]:
		note = "Марек сопоставил закрытое показание возчика, накладную и список Саввы. Савва узнал груз у Восточных ворот и признал, что переписал строку о нём. Марек установил, какое распоряжение подменили. Кто велел принять зерно, ещё выясняют."
	return _entry("Подложные приказы до ночной тревоги", "Подтверждено сверкой", note, "savva_account")

static func _savva_statement_entry(facts: Dictionary) -> Dictionary:
	var fate := str(facts.get("savva_fate", ""))
	var named: bool = facts.get("second_seal_holder") == "vardan" or bool(facts.get("savva_named_vardan", false))
	var custody_known: bool = facts.get("second_seal_custody") in ["crown", "judges", "unknown"]
	var title := "Показание Саввы" if custody_known else "Вторая печать"
	if custody_known and facts.get("second_seal_order_proof", false):
		return {}
	match fate:
		"in_guard_custody":
			var account := "На допросе Савва повторил номера грамот по памяти."
			if named:
				account = "На допросе Савва назвал Вардана Речного и повторил номера грамот по памяти."
			return _entry(title, "Со слов задержанного Саввы", account + " Сумку с его бумагами унесли у часовни. Где тогда была печать, из показания неясно.")
		"protected_witness":
			if named:
				return _entry(title, "Со слов Саввы", "Савва признался у часовни, что взял печать, чтобы вывести брата. По его словам, Вардан Речной заплатил за перевозку. После выстрела Савву увели люди Радомира. Саму печать у часовни не видели.")
		"voluntary_witness":
			if named:
				return _entry(title, "Со слов Саввы", "Савва сам пришёл к Мареку и предъявил список грамот. Он сказал, что Вардан Речной потребовал две грамоты за помощь Илье и оставил печать у себя. На встрече печать не предъявили.")
		"vanished":
			return _entry("Встреча у часовни", "Встреча не состоялась", "Посыльный нашёл у часовни золу и кровь на ступени. Саввы там не было. Марек не получил его бумаг или показаний.")
	if named:
		return _entry(title, "Со слов Саввы", "Савва назвал Вардана Речного в рассказе о побеге Ильи. Саму печать при разговоре не предъявили.")
	return {}

static func _ruta_debt_entry(state: WorldState) -> Dictionary:
	const TITLE := "Долг семьи Самуила"
	const ID := "ruta_debt"
	var household: Dictionary = state.facts.get("witness_household", {})
	var choice := str(household.get("choice", ""))
	if not household.get("heard", false) and choice not in ["paid", "mediation", "work"]:
		return {}
	if choice == "paid" and household.get("settled", false):
		var repayment := "Мельник расписался в получении пяти монет от казны. В расходной книге этот счёт записан отдельно от показания о телеге."
		var witness_cycle := int(state.story_timeline.resolved.get("east_gate_witness", {}).get("cycle", 0))
		if witness_cycle > 0 and int(household.get("decision_cycle", 0)) > witness_cycle:
			repayment += " Показание записали до оплаты."
		if state.facts.get("bridge_testimony") == "sealed":
			repayment += " Имена остаются у писца под отдельной печатью."
		return _entry("Расписка о закрытии долга", "Отдельный расход", repayment, ID)
	if household.get("read_reply", false):
		match choice:
			"mediation": return _entry(TITLE, "Договор о взносах", "Рута показала договор Луки с мельником. Мельник вернул её в смену и удерживает по монете из жалованья. Выплаты ещё идут.", ID)
			"work": return _entry(TITLE, "Первый взнос уплачен", "Рута получила первую плату у Ярины и отнесла взнос мельнику. Мельник выписал расписку на её имя. Остаток долга ещё предстоит выплатить.", ID)
			"missed": return _entry(TITLE, "Срок прошёл", "Рута устроилась у родных в соседнем приходе и отправляет мельнику по монете, когда может. Она сказала, что долг ещё остался.", ID)
	match choice:
		"mediation": return _entry(TITLE, "Поручено Луке", "Лука взял копию расписки, чтобы договориться с мельником о выплате по частям. Ответ Руты ещё не записан.", ID)
		"paid": return _entry(TITLE, "Оплата назначена", "Писец взял из казны пять монет для мельника. Расписка о получении ещё не поступила.", ID)
		"work": return _entry(TITLE, "Рута приняла работу", "Рута согласилась работать у Ярины. Первый взнос она собирается отнести мельнику из жалованья. Ответ Руты ещё не записан.", ID)
		"missed": return _entry(TITLE, "Срок прошёл", "Срок по расписке прошёл. Двор не дал распоряжения о помощи. Подтверждения выплаты нет.", ID)
	return _entry(TITLE, "Ждёт решения", "Рута показала расписку на пять монет. Мельник требует вернуть весь зимний долг сразу. Рута просит помочь договориться о выплатах или найти работу.", ID)

static func _vardan_claims_entry(facts: Dictionary) -> Dictionary:
	const TITLE := "Сделка с Варданом и прежние грузы"
	const TERMS := "За возвращённую печать Вардан получил место в совете. Князь обещал не преследовать лодочников за саму перевозку прежних грузов. Требования о потерях и проверка ночных приказов остаются в силе."
	match str(facts.get("vardan_compensation_result", "")):
		"two_paid":
			return _entry(TITLE, "Две выдачи подтверждены", TERMS + "\nДвое купцов получили в общей сложности шесть мер зерна Вардана по своим соглашениям. Требование третьего купца всё ещё у судей. Выдача не показывает, кто разослал ночные приказы.")
		"claims_registered":
			return _entry(TITLE, "Требования зарегистрированы", TERMS + "\nСудьи записали требования по отдельности и выдали расписки. Убытки ещё предстоит проверить. Зерно пока не выдавали.")
	match str(facts.get("vardan_compensation", "")):
		"settlement":
			return _entry(TITLE, "Согласовано возмещение", TERMS + "\nВардан обещал шесть мер своего зерна купцам, которые подтвердят потери и согласятся уладить спор напрямую. Записи о выдаче пока нет. Кто разослал ночные приказы, эта договорённость не устанавливает.")
		"individual_claims":
			return _entry(TITLE, "Требования у судей", TERMS + "\nСудьи принимают требования по отдельности. Размер каждого убытка ещё предстоит проверить. Заранее зерно не выдавали.")
	return _entry(TITLE, "Требования ждут решения", TERMS + "\nКак купцам возместят убытки, пока не решено.")

static func _letter_entry(result: String, witness_silent: bool) -> Dictionary:
	const TITLE := "Письмо из рукава Милены"
	const NUMBERS := "Караул нашёл у Милены лист с номерами зерновых накладных и припиской «принять второй рукой»."
	match result:
		"statements_compared":
			return _entry(TITLE, "Показания записаны", NUMBERS + " Писец отдельно записал слова Милены и Аглаи. По листу ещё предстоит проверить, о каком обозе шла речь.")
		"aglaia_searching":
			return _entry(TITLE, "Письмо осталось у стражи", NUMBERS + " Дарен сохранил его, когда отпустил Милену. Аглая взялась выяснить, под каким именем гость снял комнату.")
		"with_guard":
			var note := NUMBERS + " Письмо хранится у Дарена."
			if witness_silent:
				note += "\n\nКараульный записал, что Милена взяла лист у гостя. Имени в записи нет."
			return _entry(TITLE, "Письмо у Дарена", note)
		"lost":
			return _entry(TITLE, "Оригинал пропал", "Тюремная опись отмечает, что у Милены приняли письмо. Сам лист исчез, а номера накладных в опись не внесли.")
	return {}

static func _grain_restitution_entry(state: WorldState) -> Dictionary:
	const TITLE := "Зерно со старого обоза"
	const ID := "grain_custody"
	const EVIDENCE := "После рассказов Самуила и Саввы Марек сверил бирки на мешках у речного склада. Там нашли шесть мер зерна из зимнего обоза.\n\n"
	var facts := state.facts
	match str(facts.get("grain_restitution_result", "")):
		"delivered": return _entry(TITLE, "Доставка подтверждена", EVIDENCE + "Старосты расписались за все шесть мер и записали, сколько получил каждый двор.", ID)
		"in_reserve": return _entry(TITLE, "Принято в запас", EVIDENCE + "Амбарный писец принял все шесть мер в княжеский запас. Расписки о доставке в деревни нет.", ID)
		"registered":
			match str(facts.get("grain_debt_verdict", "")):
				"split": return _entry(TITLE, "Разделено по решению суда", EVIDENCE + "По решению суда три меры выдали деревням, три мельнику в счёт старого долга за помол.", ID)
				"villages": return _entry(TITLE, "Выдано деревням по решению суда", EVIDENCE + "Деревни получили все шесть мер. За помол казна отдельно заплатила мельнику четыре монеты.", ID)
				"creditor":
					var verdict := "По решению суда мельник получил все шесть мер в счёт долга за помол."
					return _entry(TITLE, "Выдано в счёт долга", EVIDENCE + verdict + "\n\n" + _rural_compensation_note(facts), ID)
				"unheard": return _entry(TITLE, "Слушание не состоялось", EVIDENCE + "Судьи приняли бумаги. Распоряжения о выдаче к концу лета не поступило. Мешки остались под печатью суда.", ID)
			return _entry(TITLE, "Передано на рассмотрение", EVIDENCE + "Судьи опечатали мешки. Мельник требует их по расписке за помол, старосты просят выдать зерно деревням. Решения ещё нет.", ID)
		"missed": return _entry(TITLE, "Распоряжение не принято", EVIDENCE + "Пока двор не распорядился зерном, мельник пустил мешки в помол. Старостам передали копию накладной. Само зерно уже не вернуть.", ID)
	var order: Dictionary = state.story_timeline.resolved.get("grain_restitution", {})
	if order.get("choice") in ["villages", "reserve", "court"]:
		return _entry(TITLE, "Распоряжение подписано", EVIDENCE + str(order.get("outcome", "")), ID)
	return {}

static func _autumn_grain_entry(facts: Dictionary) -> Dictionary:
	var verdict: Dictionary = facts.get("autumn_grain_verdict", {})
	var text := ""
	match str(verdict.get("choice", "")):
		"split":
			text = "В сентябре суд выпустил шесть мер из-под печати. Три получил Гаврила для деревень. Мельник забрал три и закрыл счёт за помол."
		"villages":
			text = "В сентябре суд выдал деревням все шесть мер из-под печати. Казна отдельно заплатила мельнику четыре монеты."
		"creditor":
			text = "В сентябре мельник получил все шесть мер из-под печати и закрыл счёт за помол. Просьба Гаврилы о новой выдаче ведётся отдельно."
	if text.is_empty():
		return {}
	return _entry("Осеннее решение о зимних мешках", "Выдано по решению суда", text, "autumn_grain_custody")

static func _milling_invoice_entry(state: WorldState) -> Dictionary:
	const TITLE := "Старый счёт мельника за помол"
	const ID := "milling_invoice"
	var claim: Dictionary = state.facts.get(MILLERS_CLAIM.CASE_ID, {})
	var receipt: Dictionary = claim.get("autumn_payment", {})
	var amount := int(claim.get("amount", MILLERS_CLAIM.WORK_DEBT))
	var paid := int(receipt.get("paid", 0))
	var remaining := maxi(0, int(receipt.get("remaining", amount - paid)))
	match str(receipt.get("status", "")):
		"paid":
			var text := "Расходная книга подтверждает, что осенью казна закрыла зимний счёт за помол."
			if paid > 0:
				text += " Последняя выплата — %s." % _milling_coins(paid)
			return _entry(TITLE, "Счёт закрыт осенью", text, ID)
		"installments":
			var text := "Мельник согласился на выплату по частям. Остаток счёта — %s." % _milling_coins(remaining)
			if paid > 0:
				text += " В расходной книге первый взнос — %s." % _milling_coins(paid)
			return _entry(TITLE, "Часть выплачена осенью", text, ID)
		"extended":
			return _entry(TITLE, "Мельник дал отсрочку", "Мельник согласился подождать с оплатой за зимний помол. Остаток по расписке — %s." % _milling_coins(remaining), ID)
	match str(claim.get("status", "")):
		"paid": return _entry(TITLE, "Оплачено из казны", "В расходной книге записано, что мельник получил четыре монеты за зимний помол. Запись об оплате ведётся отдельно от накладной обоза.", ID)
		"autumn_debt": return _entry(TITLE, "Оплата обещана осенью", "Марек записал обязательство казны за зимний помол. Сумма к оплате — %s. Расписки о получении денег пока нет." % _milling_coins(amount), ID)
		"grain_settlement": return _entry(TITLE, "Оплачено зерном", "Мельник принял три меры из княжеского запаса за зимний помол и закрыл счёт. Выдачу записали отдельной строкой.", ID)
	if MILLERS_CLAIM.outstanding(state):
		return _entry(TITLE, "Требует решения", "В канцелярии осталась расписка мельника за зимний помол. Как рассчитаться за работу, ещё не решили.", ID)
	return {}

static func _milling_coins(amount: int) -> String:
	if amount == 1:
		return "одна монета"
	return "%d %s" % [amount, "монеты" if amount in [2, 3, 4] else "монет"]

static func _rural_compensation_note(facts: Dictionary) -> String:
	match str(facts.get("rural_repair", "")):
		"public_receipts":
			return "Позже деревням выдали три меры из княжеского запаса по открытой ведомости."
		"winter_credit":
			var delivered := int(facts.get("autumn_grain_delivery", -1))
			if delivered < 0:
				var reserved := clampi(int(facts.get("autumn_grain_reserved", 0)), 0, StoryTimeline.RURAL_GRAIN_SHARE)
				if reserved > 0:
					return "Двор дал деревням первую очередь на осеннюю выдачу. В отдельном ларе уже отложено %d из трёх мер." % reserved
				return "Двор дал деревням первую очередь на осеннюю выдачу до трёх мер. Расписка о получении ещё не поступила."
			if delivered == 0:
				return "К осенней выдаче запас оказался пуст. В книге записали, что по грамоте выдали ноль мер."
			return "Осенью по грамоте деревням выдали %d из трёх мер княжеского запаса." % delivered
		"missed":
			return "Гаврила ушёл без зерна и без грамоты об осенней выдаче."
	return "Старосты ждут ответа на просьбу о зерне из княжеского запаса."

static func _entry(title: String, status: String, text: String, id: String = "") -> Dictionary:
	var entry := {"title": title, "status": status, "text": text}
	if not id.is_empty():
		entry["id"] = id
	return entry
