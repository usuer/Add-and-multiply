extends RefCounted

const TITLE := "Слушание о второй печати"
const HEARING_RULES := ["public_law", "conditional_amnesty", "secret_purge"]
const POLITICAL_BRIEF := preload("res://simulation/political_brief.gd")
const NIGHT_ORDERS := preload("res://simulation/night_orders.gd")

static func terms(state: WorldState) -> Dictionary:
	if state.calendar.is_demo_complete() or state.facts.has("council_verdict") or not _hearing_ordered(state):
		return {}
	var evidence := _evidence(state)
	var enabled := state.can_govern()
	var rule := str(state.facts.get("new_rule", ""))
	var publication := "Огласить, что установлено о ночных приказах"
	if rule == "secret_purge":
		publication = "Огласить вывод о приказах без имён свидетелей"
	var separation := "Отдельно передать судьям бумаги о прежних выплатах"
	if evidence["petition"]:
		separation = "Отдельно передать судьям прошение семьи погибшего чиновника"
	elif not evidence["ledger_complete"]:
		separation = "Выделить проверку прежних выплат в отдельное дело"
	var options := {
		"publish_record": {"title": publication, "enabled": enabled},
		"handle_vardan": {"title": _vardan_action(evidence), "enabled": enabled},
		"separate_claims": {"title": separation, "enabled": enabled}
	}
	if rule == "public_law" and evidence["ledger"] == "network_reactivated":
		options["register_own_payment"] = {"title": "Внести собственную выплату перевозчику в открытое дело", "enabled": enabled}
	return {
		"title": TITLE,
		"context": _brief(evidence, rule),
		"options": options
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var hearing := terms(state)
	var choices: Dictionary = hearing.get("options", {})
	var choice: Dictionary = choices.get(choice_id, {})
	if not choice.get("enabled", false):
		return ""
	var evidence := _evidence(state)
	var reactions_before := POLITICAL_BRIEF.reaction_counts(state)
	var result := ""
	match choice_id:
		"publish_record": result = _publish(state, evidence)
		"handle_vardan": result = _hear_vardan(state, evidence)
		"separate_claims": result = _separate_claims(state, evidence)
		"register_own_payment": result = _register_own_payment(state)
	state.add_fatigue(2)
	_record(state, choice_id, str(choice["title"]), result)
	state.facts["council_verdict"]["reactions"] = POLITICAL_BRIEF.reactions_since(state, reactions_before)
	return result

static func update(state: WorldState) -> void:
	if not state.calendar.is_demo_complete() or state.facts.has("council_verdict") or not _hearing_ordered(state):
		return
	var result := "Совет разошёлся без решения. Караульный забрал у писаря пропуск. «С поста меня уже сняли. Я хотел только узнать, чей приказ исполнил»."
	match str(state.facts.get("vardan_stance", "")):
		"in_custody": result += " Вардан остаётся под стражей в ожидании отдельного решения о слушании."
		"inside_council": result += " Условия сделки с Варданом остаются в силе."
	_record(state, "passed_over", "Не назначать дальнейшее слушание", result)

static func _hearing_ordered(state: WorldState) -> bool:
	return state.facts.get("new_rule") in HEARING_RULES

static func _evidence(state: WorldState) -> Dictionary:
	var household: Dictionary = state.facts.get("witness_household", {})
	var witness: Dictionary = state.story_timeline.resolved.get("east_gate_witness", {})
	var night_review: Dictionary = state.facts.get("night_order_review", {})
	return {
		"earlier_proof": bool(state.facts.get("second_seal_order_proof", false)),
		"night_order_confirmed": NIGHT_ORDERS.confirmed(state),
		"night_review_choice": str(night_review.get("choice", "")),
		"night_review_result": str(night_review.get("result", "")),
		"ledger": str(state.facts.get("fathers_ledger", "")),
		"ledger_complete": state.facts.get("fathers_ledger") in ["published", "inner_circle", "network_reactivated"],
		"ledger_disclosed_night": bool(state.facts.get("ledger_disclosed_night", false)) or bool(state.facts.get("renewed_payment_disclosed", false)),
		"ledger_legacy_disclosure": state.facts.get("second_seal_crisis") == "false_orders_rejected" and not state.facts.has("ledger_disclosed_night"),
		"own_payment_disclosed": bool(state.facts.get("renewed_payment_disclosed", false)),
		"petition": bool(state.facts.get("court_order_exposed", false)),
		"sealed_account": state.facts.get("bridge_testimony") == "sealed",
		"public_account": state.facts.get("bridge_testimony") == "public",
		"repaid_witness_debt": household.get("choice") == "paid" and bool(household.get("settled", false)),
		"witness_cycle": int(witness.get("cycle", 0)),
		"payment_cycle": int(household.get("decision_cycle", 0)),
		"year": state.calendar.year,
		"saved_copy": bool(state.facts.get("marek_copy_saved", false)),
		"stance": str(state.facts.get("vardan_stance", "")),
		"compensation": str(state.facts.get("vardan_compensation", "")),
		"compensation_result": str(state.facts.get("vardan_compensation_result", "")),
		"seal": str(state.facts.get("second_seal_custody", ""))
	}

static func _brief(evidence: Dictionary, rule: String) -> String:
	var result := "У дверей суда ждёт старшина от складов. «Караул ушёл по грамоте со знаком князя. Люди спрашивают, кто велел ему уйти». Марек спрашивает, чему дать ход первым."
	match rule:
		"public_law":
			result += "\n\nПриказы теперь сверяют по открытому реестру. В этом деле суд может огласить только то, что уже проверили."
		"conditional_amnesty":
			result += "\n\nУ рядовых участников есть три дня, чтобы назвать нанимателей и вернуть похищенное. Судьи всё ещё выясняют, кто разослал приказы."
		"secret_purge":
			result += "\n\nДарен проверяет служащих двора за закрытыми дверями. По делу о ночных приказах судьи могут дать городу выписку из протокола без имён свидетелей."
	if evidence["night_order_confirmed"]:
		result += "\n\nМарек показывает протокол сверки. «Подтвердили подмену одного ночного приказа о смене караула. Кто послал гонца, мы ещё не знаем»."
	elif evidence["night_review_result"] == "incomplete":
		result += "\n\nМарек показывает выписку о сверке. «По ночному приказу остались расхождения. Бумаг пока не хватает, чтобы подтвердить подлог. Кто послал гонца, мы ещё не знаем»."
	else:
		result += "\n\n«Ночной приказ ещё не прошёл отдельную сверку, — говорит Марек. — Кто послал гонца, мы ещё не знаем»."
	if evidence["night_review_choice"] == "sealed":
		result += " Имена караульных хранятся отдельно под печатью."
	if evidence["earlier_proof"]:
		result += " Подлог в прежнем деле о дорожной печати подтверждён отдельно."
		if evidence["saved_copy"]:
			result += " В сохранённой тогда копии книги у тех номеров стоят другие распоряжения."
	if evidence["sealed_account"]:
		result += " Закрытое показание возчика остаётся у судей под печатью."
	result += _household_brief(evidence)
	match str(evidence["ledger"]):
		"published":
			result += "\n\nРасходная книга отца подтверждает прежние выплаты. Ночных приказов в ней нет."
		"inner_circle", "network_reactivated":
			if evidence["ledger_disclosed_night"]:
				result += "\n\n«На площади уже знают, что книга отца подтверждает прежние выплаты, — говорит Марек. — Я отложил её для судей отдельно. Ночных приказов в ней нет»."
			elif evidence["ledger_legacy_disclosure"]:
				result += "\n\nКнига отца подтверждает прежние выплаты. Марек предлагает разобрать их отдельно от ночных приказов."
			else:
				result += "\n\nМарек понижает голос. «Расходная книга пока у меня. Она подтверждает прежние выплаты. Велите передать её суду, заведём отдельное дело»."
		"stolen_page":
			result += "\n\nПоследняя страница расходной книги пропала. По прежним выплатам у суда остались только уцелевшие листы."
	if rule == "public_law" and evidence["ledger"] == "network_reactivated":
		if evidence["own_payment_disclosed"]:
			result += "\n\n«Свежую расписку с вашей подписью Марек уже прочитал на площади, — говорит судья. — Если велите внести её в открытое дело, канцелярия вывесит дату. Объяснять, за что ушли деньги, будете вы»."
		else:
			result += "\n\nМарек кладёт свежую расписку отдельно от книги отца. «Эту выплату перевозчику разрешили вы. Если передадим её судьям, на разбор придётся прийти самому»."
	match str(evidence["stance"]):
		"in_custody":
			result += "\n\n«Вардан пока под стражей, — докладывает Дарен. — В зал его не привели»."
			if evidence["seal"] == "judges":
				result += " Изъятая печать уже в описи судей."
		"inside_council":
			result += "\n\nМарек зачитывает сделку с Варданом. Лодочников не станут преследовать за саму перевозку прежних грузов. Убытки разбирают отдельно. На ночные приказы гарантия не распространяется. Судьи хотят спросить Вардана, могла ли грамота появиться ещё до того, как он вернул печать."
			result += "\n\n" + _vardan_claims_brief(evidence)
		"escaped_exchange":
			result += "\n\nПосле сорванного обмена у Дарена нет вестей о Вардане."
		_:
			result += "\n\nВардана на слушании нет."
	if evidence["petition"]:
		result += "\n\nЗа дверью родные погибшего чиновника. Они просят суд выяснить, кто из замка приказал его увести."
	return result

static func _vardan_claims_brief(evidence: Dictionary) -> String:
	match str(evidence["compensation_result"]):
		"two_paid": return "Двое купцов получили в общей сложности шесть мер зерна Вардана. Третий отказался от выплаты и оставил своё требование судьям."
		"claims_registered": return "Судьи приняли каждое требование отдельно и выдали расписки. Размер убытков ещё проверяют, зерно пока не выдавали."
	match str(evidence["compensation"]):
		"settlement": return "Для купцов, которые подтвердят потери и согласятся уладить спор напрямую, Вардан обещал шесть мер своего зерна. Выдачу ещё предстоит подтвердить."
		"individual_claims": return "По вашему распоряжению судьи примут требования о потерях по одному. Зерно заранее выдавать не будут."
	return "По требованиям о старых грузах распоряжения ещё нет."

static func _household_brief(evidence: Dictionary) -> String:
	if not evidence["repaid_witness_debt"]:
		return ""
	if evidence["sealed_account"]:
		return "\n\nКазначей передаёт судьям пакет под отдельной печатью. «Расписка о закрытии долга. Храните её в расходном деле». Имена в зале не читают."
	if not evidence["public_account"]:
		return ""
	var result := "\n\nСтаршина спрашивает, зачем казна закрыла долг семьи возчика. Марек показывает судьям платёж. «Расписка о закрытии долга. Пять монет получил кредитор»."
	var witness_cycle := int(evidence["witness_cycle"])
	var payment_cycle := int(evidence["payment_cycle"])
	if witness_cycle > 0 and payment_cycle > witness_cycle:
		result += " «Деньги выдали после показаний». Показание — %s. Оплата — %s. Расписку передают писцу по расходам." % [
			_record_date(witness_cycle, int(evidence["year"])), _record_date(payment_cycle, int(evidence["year"]))]
	else:
		result += " Судья передаёт расписку писцу по расходам и просит проверить даты."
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
			return "Оставить Вардана под стражей до проверки передачи печати" if evidence["earlier_proof"] else "Освободить Вардана под обязательство явиться к судьям"
		"inside_council":
			return "Сохранить сделку и попросить Вардана объяснить оттиск на ночной грамоте"
	return "Вызвать Вардана на слушание по ночным грамотам" if evidence["night_order_confirmed"] else "Сначала вызвать свидетелей по ночным грамотам"

static func _publish(state: WorldState, evidence: Dictionary) -> String:
	var result := ""
	if state.facts.get("new_rule") == "secret_purge":
		result = "Марек дал глашатаю выписку. Старшина попросил полный протокол. «Имена остались у судей», — ответил Марек."
	else:
		result = "Глашатай прочитал протокол старшинам, пока те ждали у дверей зала."
	if evidence["night_order_confirmed"]:
		result += " Караульный услышал, что приказ со склада признали подложным, и попросил копию. «Отнесу старшине. Меня за ту ночь с поста сняли». Остальные приказы и имя заказчика суду ещё предстоит проверить."
	else:
		result += " Огласили расхождения в бумагах и объяснили, как будет идти сверка. Ночной приказ пока не признали подложным. Старшина спросил, кто виноват. «Пока нет имени, которое судья готов подписать», — сказал Марек."
	if evidence["petition"]:
		result += " Родные чиновника услышали протокол. Их прошение осталось без ответа."
	_react(state, "guilds", 3 if evidence["night_order_confirmed"] else 1, "Двор огласил, какие распоряжения проверены и какие ещё требуют сверки.")
	return result

static func _hear_vardan(state: WorldState, evidence: Dictionary) -> String:
	match str(evidence["stance"]):
		"in_custody":
			if evidence["earlier_proof"]:
				_react(state, "guilds", 2, "Судьи назначили проверку обстоятельств передачи печати и сохранили меру задержания.")
				return "Вардан остался под стражей по прежнему делу о передаче печати. Судья велел Дарену найти тех, кто её видел. «С ночным приказом будем разбираться отдельно»."
			state.facts["vardan_stance"] = "released_for_hearing"
			state.justice.prisoners = maxi(0, state.justice.prisoners - 1)
			_react(state, "guilds", -2, "Вардана освободили до слушания. Владельцы разграбленных складов требуют объяснений.")
			var release := "Дарен отпустил Вардана из тюрьмы под расписку о явке."
			if evidence["seal"] == "judges":
				release += " Печать ему не вернули. Она осталась у судей."
			return release + " У дверей хозяин склада остановил судью. «Хоть дату теперь вывесьте. Чтоб и он знал, и мы»."
		"inside_council":
			state.facts["vardan_hearing"] = "voluntary_testimony"
			var vardan := state.characters["vardan"] as CharacterState
			vardan.remember(state.calendar.cycle, "council_hearing", "Вы сохранили условия сделки и предложили ему ответить на вопросы о печати.", {"trust": 2})
			_react(state, "guilds", -1, "Вардан сохранит место в совете, пока судьи спрашивают его об условиях передачи печати.")
			return "Марек огласил условия сделки. Вардан сохранил место в совете и согласился ответить, у кого была печать до передачи и видел ли он тогда ночную грамоту. Судья записал, о чём его спросят. Пока заказчика ночных приказов не назвали."
	if evidence["night_order_confirmed"]:
		state.facts["vardan_hearing"] = "summons_issued"
		return "Судья назначил дату и отправил гонца с вызовом для Вардана. Хочет спросить, у кого была печать, когда появился подложный ночной приказ со склада. «Дату вывесим сегодня. Явку обещать пока не могу»."
	state.facts["vardan_hearing"] = "witnesses_first"
	return "Марек оставил у дверей писца. «Кому ночью дали грамоту, принесите сам лист и скажите, кто его передал». Судьи выслушают этих людей и тогда решат, звать ли Вардана."

static func _separate_claims(state: WorldState, evidence: Dictionary) -> String:
	if evidence["petition"]:
		state.facts["court_petition_referred"] = true
		var miron := state.characters["miron"] as CharacterState
		miron.remember(state.calendar.cycle, "council_hearing", "Вы позволили судьям проверить приказ из собственного замка.", {"respect": 4})
		_react(state, "guilds", 3, "Судьи приняли отдельное прошение семьи погибшего чиновника, не закрыв дело о ночных грамотах.")
		return "Судья принял прошение у родных и выдал им расписку. «Теперь у дела есть номер. Даты слушания ещё нет». Приказ из замка будет разбирать один писец, ночные грамоты — другой."
	var result := "Марек завёл два дела. В одно внёс ночные приказы, в другое — прежние выплаты."
	if evidence["ledger_complete"]:
		result += " Судья оставил расходную книгу отца на столе. «Дома, которые получали деньги, могут прислать поверенных. Ваш дом тоже»."
	else:
		result += " За старыми расписками послали в архив. Судья велел пока оставить графу получателей пустой."
	_react(state, "nobility", -2, "Суд проверит прежние выплаты отдельно от подложных грамот.")
	return result

static func _register_own_payment(state: WorldState) -> String:
	state.facts["own_payment_registered"] = true
	_react(state, "nobility", -2, "Знать недовольна, что суд в открытом заседании потребует объяснений от самого князя.")
	_react(state, "guilds", 3, "Старшины готовы дать показания о плате перевозчику, поскольку суд запросит объяснение и у самого князя.")
	return "Марек подал судьям свежую расписку с вашей подписью. Писарь записал шесть монет перевозчику и выдал две копии вызова: одну для канцелярии, другую вам в руки. «Объясните на заседании, за что вы заплатили». Прошлые расходы и ночные приказы остаются в своих папках."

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
			var account := "Судьи огласили протокол."
			if state.facts.get("new_rule") == "secret_purge":
				account = "Городу дали выписку из протокола без имён свидетелей."
			if NIGHT_ORDERS.confirmed(state):
				return account + " Подлог ночного приказа со склада подтверждён. Кто его разослал, ещё предстоит выяснить."
			return account + " Судьи перечислили расхождения в бумагах. Ночной приказ пока не признан подложным."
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
				return "Судьи приняли отдельное прошение о приказе из княжеского замка. Семья ждёт даты слушания."
			return "Прежние платежи и ночные грамоты записаны как два разных дела."
		"register_own_payment":
			return "Судьи внесли свежую выплату перевозчику в открытое дело и выдали князю вызов. Теперь ему самому предстоит объяснить расход."
	return "Новый порядок вступил в силу. Совет разошёлся, так и не решив, что делать с уликами по ночным приказам."
