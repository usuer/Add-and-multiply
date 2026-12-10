extends RefCounted

const FACT := "november1249_hearing"
const CASE_ID := "november1249_bread_hearing"
const TITLE := "Кого зовут за хлебом"
const HEARING_DUE := "first_december_week"

static func terms(state: WorldState) -> Dictionary:
	var lodging: Dictionary = state.facts.get("november1249_lodging", {})
	if state.facts.has(FACT) or lodging.is_empty():
		return {}
	var prior_open := _october_hearing_open(state)
	var consulted := _consulted_lada(state)
	var context := ""
	var options := {}
	if prior_open:
		context = "В октябре две женщины нашли свои имена в списке получивших хлеб, хотя сами хлеба не брали. Судьи приняли жалобу и сняли лист с ворот. Теперь они принесли обе книги. В одной писец отметил тех, кто пришёл просить, в другой расписывались за выдачу."
		context += "\n\n«Меня из очереди сняли, а хлеба я не видела», — говорит одна из женщин. Марек может сверить строки при получателях сегодня. Судьи готовы ещё вызвать старшего раздатчика из села, чтобы тот подтвердил порядок отметок."
		options["compare_bread_lists"] = _option("Сверить две книги при получателях и вернуть пропущенные просьбы в очередь")
		options["defer_for_witness"] = _option("Дождаться раздатчика. Назначить разбор на первую неделю декабря")
		if consulted:
			context += "\n\nЛада уже принесла расписки женщин. Их можно сверить при судьях, не вывешивая имён у ворот."
			options["verify_private_receipts"] = _option("По распискам Лады сверить выдачу с каждой женщиной наедине")
	else:
		context = "Октябрьскую ведомость исправили. Сегодня у амбара другая жалоба: на одном дворе живут две семьи, а писец отвёл в новой книге только одну строку на адрес. Домовладелец уже подал просьбу за себя. Семья, снимающая угол, осталась за воротами."
		context += "\n\n«Котёл у нас свой. А в книге выходит, что нас кормит хозяин», — говорит женщина. Писец просит сказать, как записывать семьи, которые живут под чужой крышей. Новая запись даст право просить хлеб. Сама выдача будет отдельным решением."
		if int(lodging.get("temporary_households", 0)) > 0:
			context += " Лада говорит, что с тем же могут столкнуться семьи на временном ночлеге."
		options["accept_individual_requests"] = _option("Принимать просьбу каждой семьи отдельно, даже если адрес один")
		options["use_named_hosts"] = _option("Оставить запись по дворам, но вписывать каждую семью при хозяине")
		if consulted:
			context += "\n\nЛада назвала двух соседей, готовых подтвердить, кто снимает угол. Тогда семье не придётся искать хозяина для каждой просьбы."
			options["allow_attested_proxy"] = _option("Принимать отдельные просьбы по отметкам двух соседей")
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	if _october_hearing_open(state):
		return "Лада вынимает два клочка из рукава. «На одном номер просьбы. На другом — время, когда велели вернуться. Видишь, ни на одном нет отметки о выдаче. Обе женщины ждут в коридоре. Сводить их в зале опять незачем, давай читать расписки по одной»."
	return "Лада отсчитывает на чертеже два окна. «Хозяин живёт здесь, семья во второй каморке. Соседка каждый день берёт у них ребёнка, пока мать на работе. Водоноса тоже можно позвать. Этим двоим не нужно объяснять, кто у кого живёт»."

static func choose(state: WorldState, choice_id: String) -> String:
	if not terms(state).get("options", {}).get(choice_id, {}).get("enabled", false):
		return ""
	var prior_open := _october_hearing_open(state)
	var hearing_open := choice_id == "defer_for_witness"
	var access_rule := ""
	var summary := ""
	var outcome := ""
	match choice_id:
		"compare_bread_lists":
			access_rule = "separate_waiting_list"
			summary = "Книги сверили при получателях. Обе пропущенные просьбы внесли в список ожидающих."
			outcome = "Марек читает номера по строкам. Судья кладёт перед женщинами список выдачи. Их подписей там нет. Вы велите вернуть обе просьбы в очередь и дать каждой номер новой записи. «С этим я и завтра приду. Теперь меня найдут», — говорит та, что стояла у двери."
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Получатели увидели записи и добились, чтобы их просьбы снова приняли.")
		"defer_for_witness":
			access_rule = "pending_witness"
			summary = "Судьи оставили оба списка под печатью и вызвали раздатчика на первую неделю декабря."
			outcome = "Марек выдаёт женщинам отметку о принятой жалобе. Старосте посылают вызов для раздатчика. До его приезда у обеих по-прежнему нет подтверждения на выдачу. Одна из них спрашивает день. Судья отвечает: «В первую неделю декабря. За точным часом пусть придёт мой посыльный»."
			_react(state, "rural", -1, "Две просьбы пока не вернули в очередь. Люди ждут вызова свидетеля.")
			_react(state, "nobility", 1, "Судьи оставили вывод открытым до показаний раздатчика.")
		"verify_private_receipts":
			access_rule = "private_receipts"
			summary = "Судьи сверили расписки наедине. Обе просьбы снова в очереди."
			outcome = "Лада приводит женщин по одной. Одну расписку писец сверяет дважды. Судья диктует по строке для каждой просьбы и отдаёт женщинам копии. У ворот повесили только число исправлений. Сами просьбы теперь можно найти по номерам."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Судьи нашли исключённые просьбы по распискам и выдали женщинам копии.")
		"accept_individual_requests":
			access_rule = "individual_requests"
			summary = "Семьи, снимающие угол, могут подать свою просьбу по общему адресу."
			outcome = "Писец заводит вторую строку по тому же двору и просит женщину назвать, сколько человек у неё за столом. Ей дают собственный номер. Марек оставляет у окна помощника: теперь проверять выдачу придётся по семьям, а книга станет длиннее."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Съёмщики получили свою очередь и могут обратиться за хлебом сами.")
		"use_named_hosts":
			access_rule = "named_hosts"
			summary = "В книге оставили запись по дворам. Хозяин назовёт каждую живущую у него семью."
			outcome = "Марек посылает за хозяином двора. Тот подтверждает, чья семья живёт во второй каморке, и писец вписывает её рядом с первой. В других дворах придётся ждать, пока хозяева сами придут подтвердить своих жильцов."
			_react(state, "nobility", 1, "У хозяев дворов осталось право подтверждать, кто живёт по их адресу.")
			_react(state, "rural", -1, "Чтобы встать в очередь, жильцам придётся ждать хозяина двора.")
		"allow_attested_proxy":
			access_rule = "neighbor_witnesses"
			summary = "Жильцы могут подать свою просьбу при двух соседях."
			outcome = "Соседка и водонос приходят вместе. Марек спрашивает каждого, где живёт семья. Оба называют одну дверь. Женщина остаётся у писца, а свидетели возвращаются к делам. Теперь другие семьи тоже могут прийти со своими свидетелями."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Для самостоятельной просьбы жильцам достаточно двух соседей, которые их знают.")
	state.facts[FACT] = {
		"choice": choice_id,
		"hearing_closed": not hearing_open,
		"hearing_open": hearing_open,
		"hearing_due": HEARING_DUE if hearing_open else "",
		"prior_hearing_open": prior_open,
		"access_rule": access_rule,
		"summary": summary
	}
	return outcome

static func _october_hearing_open(state: WorldState) -> bool:
	var hearing: Dictionary = state.facts.get("october1249_hearing", {})
	var winter: Dictionary = state.facts.get("october1249_winter", {})
	return bool(hearing.get("hearing_open", winter.get("hearing_open", false)))

static func _consulted_lada(state: WorldState) -> bool:
	var month: Dictionary = state.facts.get("november1249_chapter", {})
	return not str(month.get("hearing_note", "")).is_empty()

static func _option(title: String) -> Dictionary:
	return {"title": title, "enabled": true, "reason": "", "cost": {}}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
