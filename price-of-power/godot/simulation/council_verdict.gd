extends RefCounted

const TITLE := "Слушание о второй печати"
const HEARING_RULES := ["public_law", "conditional_amnesty", "secret_purge"]

static func terms(state: WorldState) -> Dictionary:
	if state.calendar.is_demo_complete() or state.facts.has("council_verdict") or not _hearing_ordered(state):
		return {}
	var evidence := _evidence(state)
	var enabled := state.can_govern()
	var publication := "Огласить, что установлено о ночных грамотах"
	if state.facts.get("new_rule") == "secret_purge":
		publication = "Опубликовать вывод о грамотах без имён свидетелей"
	var separation := "Отдельно передать судьям бумаги о прежних выплатах"
	if evidence["petition"]:
		separation = "Передать судьям и прошение семьи погибшего чиновника"
	elif not evidence["ledger_complete"]:
		separation = "Выделить проверку прежних выплат в отдельное дело"
	return {
		"title": TITLE,
		"context": _brief(evidence),
		"options": {
			"publish_record": {"title": publication, "enabled": enabled},
			"handle_vardan": {"title": _vardan_action(evidence), "enabled": enabled},
			"separate_claims": {"title": separation, "enabled": enabled}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var hearing := terms(state)
	var choices: Dictionary = hearing.get("options", {})
	var choice: Dictionary = choices.get(choice_id, {})
	if not choice.get("enabled", false):
		return ""
	var evidence := _evidence(state)
	var result := ""
	match choice_id:
		"publish_record": result = _publish(state, evidence)
		"handle_vardan": result = _hear_vardan(state, evidence)
		"separate_claims": result = _separate_claims(state, evidence)
	state.add_fatigue(2)
	_record(state, choice_id, str(choice["title"]), result)
	return result

static func update(state: WorldState) -> void:
	if not state.calendar.is_demo_complete() or state.facts.has("council_verdict") or not _hearing_ordered(state):
		return
	var result := "Складской караульный ждёт у дверей до конца. «Другую смену мне уже дали. Я хотел только услышать, чей приказ исполнил». Писарь возвращает ему пропуск: из зала за весь вечер не вынесли решения."
	match str(state.facts.get("vardan_stance", "")):
		"in_custody": result += " Вардан остаётся под стражей в ожидании отдельного решения о слушании."
		"inside_council": result += " Условия сделки с Варданом остаются в силе."
	_record(state, "passed_over", "Не назначать дальнейшее слушание", result)

static func _hearing_ordered(state: WorldState) -> bool:
	return state.facts.get("new_rule") in HEARING_RULES

static func _evidence(state: WorldState) -> Dictionary:
	var household: Dictionary = state.facts.get("witness_household", {})
	var witness: Dictionary = state.story_timeline.resolved.get("east_gate_witness", {})
	return {
		"proof": bool(state.facts.get("second_seal_order_proof", false)),
		"ledger": str(state.facts.get("fathers_ledger", "")),
		"ledger_complete": state.facts.get("fathers_ledger") in ["published", "inner_circle", "network_reactivated"],
		"ledger_disclosed_night": bool(state.facts.get("ledger_disclosed_night", false)) or bool(state.facts.get("renewed_payment_disclosed", false)),
		"ledger_legacy_disclosure": state.facts.get("second_seal_crisis") == "false_orders_rejected" and not state.facts.has("ledger_disclosed_night"),
		"petition": bool(state.facts.get("court_order_exposed", false)),
		"sealed_account": state.facts.get("bridge_testimony") == "sealed",
		"public_account": state.facts.get("bridge_testimony") == "public",
		"repaid_witness_debt": household.get("choice") == "paid" and bool(household.get("settled", false)),
		"witness_cycle": int(witness.get("cycle", 0)),
		"payment_cycle": int(household.get("decision_cycle", 0)),
		"year": state.calendar.year,
		"saved_copy": bool(state.facts.get("marek_copy_saved", false)),
		"stance": str(state.facts.get("vardan_stance", "")),
		"seal": str(state.facts.get("second_seal_custody", ""))
	}

static func _brief(evidence: Dictionary) -> String:
	var result := "Складской караульный кладёт перед судьёй ключи и ночную грамоту. «Я сам ему отпер. Если завтра опять принесут такую, что мне проверять?» Марек просит его подождать, пока писец примет решение князя."
	if evidence["proof"]:
		result += "\nМарек пододвигает судьям проверенные грамоты. «Эти распоряжения канцелярия не выпускала. Кто послал гонца, мы ещё не знаем»."
		if evidence["saved_copy"]:
			result += " На копии книги, которую вы велели оставить, видны настоящие назначения номеров из подложных грамот."
	else:
		result += "\n«Одни приказы принесли, других у меня нет, — говорит Марек. — Я ещё не могу поручиться за весь список. И кто послал гонцов, мы пока не знаем»."
	if evidence["sealed_account"]:
		result += " Лист с показанием возчика он оставляет в запечатанном пакете."
	result += _household_brief(evidence)
	match str(evidence["ledger"]):
		"published":
			result += " Отцовская расходная книга лежит отдельно: она подтверждает прежние выплаты, но ничего не говорит о том, кто давал приказы этой ночью."
		"inner_circle", "network_reactivated":
			if evidence["ledger_disclosed_night"]:
				result += " «На площади уже слышали, что книга подтверждает прежние выплаты, — говорит Марек. — Для суда я отложил её отдельно. В ней нет распоряжений, принесённых в ту ночь»."
			elif evidence["ledger_legacy_disclosure"]:
				result += " Книга вашего отца подтверждает прежние выплаты. Марек предлагает рассматривать их отдельно от ночных грамот."
			else:
				result += " Марек обращается к вам вполголоса. «Книга вашего отца подтверждает прежние выплаты. Я оставил её у себя. Если захотите отдать её судьям, запишем это отдельно от ночных грамот»."
		"stolen_page":
			result += " Прежние выплаты будут разбирать по уцелевшим листам: последняя страница отцовской книги исчезла."
	match str(evidence["stance"]):
		"in_custody":
			result += "\nДарен ждёт у двери. Вардана держат под стражей и пока не привели в зал."
			if evidence["seal"] == "judges":
				result += " Изъятая печать уже в описи судей."
		"inside_council":
			result += "\nВардан сидит у стола как советник. «На вопросы отвечу. Но прежде прочтите, что вы обещали моим людям, когда я принёс печать»."
		"escaped_exchange":
			result += "\nПосле сорванного обмена Вардана в зале нет. Дарен не подтверждает, что его нашли."
		_:
			result += "\nВардана на слушании нет."
	if evidence["petition"]:
		result += "\nЗа дверью ждут родные погибшего чиновника. Они слышали, что его увели по приказу из замка, и просят судей проверить это отдельно."
	return result

static func _household_brief(evidence: Dictionary) -> String:
	if not evidence["repaid_witness_debt"]:
		return ""
	if evidence["sealed_account"]:
		return "\nКазначей передаёт судьям второй пакет под отдельной печатью. «Расписка о закрытии долга. Прошу хранить в расходном деле». Имена из пакета в зале не читают."
	if not evidence["public_account"]:
		return ""
	var result := "\nСтаршина спрашивает, зачем казна платила за человека, который рассказал о телеге. Марек кладёт перед судьёй две бумаги. «Расписка о закрытии долга. Пять монет получил кредитор»."
	var witness_cycle := int(evidence["witness_cycle"])
	var payment_cycle := int(evidence["payment_cycle"])
	if witness_cycle > 0 and payment_cycle > witness_cycle:
		result += " «Деньги выдали после показаний. Вот даты». Показание — %s. Оплата — %s. Судья отдаёт расписку писцу, который ведёт дело о расходах." % [
			_record_date(witness_cycle, int(evidence["year"])), _record_date(payment_cycle, int(evidence["year"]))]
	else:
		result += " Судья просит отдельно проверить даты и передаёт расписку писцу по расходам."
	return result

static func _record_date(cycle: int, year: int) -> String:
	var date := CampaignCalendar.new()
	date.year = year
	for _period in range(1, cycle):
		if not date.advance():
			break
	return date.display_date().to_lower()

static func _vardan_action(evidence: Dictionary) -> String:
	match str(evidence["stance"]):
		"in_custody":
			return "Оставить Вардана под стражей до проверки передачи печати" if evidence["proof"] else "Освободить Вардана под обязательство явиться к судьям"
		"inside_council":
			return "Соблюсти сделку и попросить Вардана дать показания добровольно"
	return "Вызвать Вардана на слушание по ночным грамотам" if evidence["proof"] else "Сначала вызвать свидетелей по ночным грамотам"

static func _publish(state: WorldState, evidence: Dictionary) -> String:
	var result := ""
	if state.facts.get("new_rule") == "secret_purge":
		result = "Марек дал глашатаю только короткую выписку. Когда один из старшин попросил полный протокол, писец прикрыл его ладонью: «Имена остались у судей»."
	else:
		result = "Глашатай прочитал протокол старшинам, пока те ждали у дверей зала."
	if evidence["proof"]:
		result += " Когда Марек дочитал номер, караульный попросил дать ему выписку. «Меня после этого сняли с поста. Отнесу старшине, пока у него в книге на меня всё ещё записана та ночь». Имени заказчика в выписке нет."
	else:
		result += " Марек велел читать только строки, где удалось проверить расхождения, и список ещё не найденных подлинников. Старшина потребовал имя виновного. Марек показал ему пустое место для подписи судьи."
	if evidence["petition"]:
		result += " Родные чиновника услышали оглашение, однако ответа на своё прошение в выписке не нашли."
	_react(state, "guilds", 3 if evidence["proof"] else 1, "Двор огласил, какие распоряжения проверены и какие ещё требуют сверки.")
	return result

static func _hear_vardan(state: WorldState, evidence: Dictionary) -> String:
	match str(evidence["stance"]):
		"in_custody":
			if evidence["proof"]:
				_react(state, "guilds", 2, "Судьи назначили проверку обстоятельств передачи печати и сохранили меру задержания.")
				return "Дарен услышал, что Вардан остаётся под стражей, и потянулся за протоколом. Судья не отдал лист. «Сначала выпиши, кто видел передачу печати. Подделку мы установили. Кто послал грамоты, ещё нет»."
			state.facts["vardan_stance"] = "released_for_hearing"
			state.justice.prisoners = maxi(0, state.justice.prisoners - 1)
			_react(state, "guilds", -2, "Вардана освободили до слушания. Владельцы разграбленных складов требуют объяснений.")
			var release := "У дверей тюрьмы Вардан расписался, что явится по вызову. Дарен выдал ему копию и снял караул."
			if evidence["seal"] == "judges":
				release += " Печать ему не вернули. Она осталась у судей."
			return release + " Один из хозяев складов проводил его до ступеней: «Теперь хоть дату суда вывесьте. Чтобы он знал и чтобы мы знали»."
		"inside_council":
			state.facts["vardan_hearing"] = "voluntary_testimony"
			var vardan := state.characters["vardan"] as CharacterState
			vardan.remember(state.calendar.cycle, "council_hearing", "Вы сохранили условия сделки и предложили ему ответить на вопросы о печати.", {"trust": 2})
			_react(state, "guilds", -1, "Вардан сохранит место в совете, пока судьи спрашивают его об условиях передачи печати.")
			return "Марек прочёл условия сделки. Вардан остался на месте и согласился ответить, когда и кому передал печать. Старшина перебил его: «Гарантии я слышал. Кто ответит за мой склад?» Судья записал вопрос, не меняя условий сделки."
	if evidence["proof"]:
		state.facts["vardan_hearing"] = "summons_issued"
		return "Гонцу дали вызов для Вардана. Старшины начали спрашивать, когда его приведут. «Мы назначили дату, — ответил судья. — Гонец ещё не вернулся. Явку не обещаю»."
	state.facts["vardan_hearing"] = "witnesses_first"
	return "Марек поставил у дверей писца. «Если вам ночью дали грамоту, принесите сам лист. Скажите, кто её принёс». Судьи сперва соберут эти показания, потом решат, вызывать ли Вардана."

static func _separate_claims(state: WorldState, evidence: Dictionary) -> String:
	if evidence["petition"]:
		state.facts["court_petition_referred"] = true
		var miron := state.characters["miron"] as CharacterState
		miron.remember(state.calendar.cycle, "council_hearing", "Вы позволили судьям проверить приказ из собственного замка.", {"respect": 4})
		_react(state, "guilds", 3, "Судьи приняли отдельное прошение семьи погибшего чиновника, не закрыв дело о ночных грамотах.")
		return "Судья вышел в коридор и принял прошение у родных. «Вот наше имя на расписке. Дату слушания пока не обещаю». Марек завёл отдельное дело о приказе из замка. Ночные грамоты остались у другого писца."
	var result := "Марек разложил бумаги по двум коробам. «Сюда кладите то, что принесли ночью. Сюда — всё о старых выплатах»."
	if evidence["ledger_complete"]:
		result += " Марек тянется закрыть короб с книгой вашего отца, но судья просит оставить его на столе. «Дома, которые получали деньги, могут прислать поверенных. Ваш дом пусть тоже пришлёт». За ночными грамотами он послал другого писца."
	else:
		result += " За прежними расписками пошлют в архив. До их получения в новом деле судья велел оставить пробелы, сколько бы имён ни называли в зале."
	_react(state, "nobility", -2, "Суд проверит прежние выплаты отдельно от подложных грамот.")
	return result

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	var faction := state.factions[faction_id] as FactionState
	faction.react(state.calendar.cycle, amount, reason)

static func _record(state: WorldState, choice: String, title: String, outcome: String) -> void:
	var stance := str(state.facts.get("vardan_stance", ""))
	state.facts["council_verdict"] = {
		"cycle": state.calendar.cycle, "choice": choice, "title": title, "outcome": outcome,
		"epilogue": _ending_note(state, choice, stance), "vardan_stance": stance
	}
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "council_verdict", "choice": choice, "outcome": outcome})

static func _ending_note(state: WorldState, choice: String, stance: String) -> String:
	match choice:
		"publish_record":
			if state.facts.get("second_seal_order_proof", false):
				return "Судьи огласили, какие ночные грамоты были подложными. Имя заказчика ещё не установлено."
			return "Судьи огласили расхождения в бумагах. Дело осталось без обвинения."
		"handle_vardan":
			match stance:
				"released_for_hearing": return "Вардан освобождён до слушания. Он обязался явиться по вызову."
				"in_custody": return "Вардан остаётся под стражей до слушания о передаче печати."
				"inside_council": return "Вардан согласился дать показания, сохранив место и условия сделки."
			if state.facts.get("vardan_hearing") == "summons_issued":
				return "Вардану выписали вызов. Его явка пока не подтверждена."
			return "Суд сначала собирает свидетельства о ночных грамотах. Вардана ещё не вызвали."
		"separate_claims":
			if state.facts.get("court_petition_referred", false):
				return "Судьи приняли отдельное прошение о приказе из княжеского замка."
			return "Прежние платежи и ночные грамоты записаны как два разных дела."
	return "Совет не распорядился об уликах. Марек пока оставил протокол без вывода."
