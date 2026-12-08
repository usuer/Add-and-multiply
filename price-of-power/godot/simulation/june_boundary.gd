extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "june_boundary_hearing"
const FACT := "june_boundary"
const TITLE := "Ива и Левон у межи"

static func terms(state: WorldState) -> Dictionary:
	var land: Dictionary = state.facts.get("may_land_rights", {})
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	if state.facts.has(FACT) or land.is_empty() or not crossing.get("finished", false):
		return {}
	var options := {}
	if land.get("boundary_confirmed", false):
		if _heard_families(state):
			options["record_access_path"] = _option("Сохранить межу и записать общий проход к воде")
		options["renew_boundary_marker"] = _option("Укрепить вешку и выдать дворам копии старого обмера")
	else:
		if _heard_families(state):
			options["record_witnessed_line"] = _option("Принять границу и взаимные уступки, предложенные обоими дворами")
		var survey := {"gold": 2}
		var shortage := RESOURCE_PRICE.shortfall(survey, {"gold": state.state_treasury})
		options["measure_boundary"] = _option("Послать землемера к двум уцелевшим меткам", survey, shortage)
		options["agree_crop_rights"] = _option(_crop_rights_title(str(land.get("choice", ""))))
	return {"title": TITLE, "context": _context(state, land), "options": options}

static func visit_text(state: WorldState) -> String:
	var land: Dictionary = state.facts.get("may_land_rights", {})
	if land.get("boundary_confirmed", false):
		return "Ива и Левон встретились у рыночного колодца. Левон показывает грязь на сапогах. «Нам бы тропку от колеи до канавы. Я сегодня Ивиными всходами прошёл, иначе не подступиться». Ива кивает. «Пусть ходит вдоль вешек. Мне надо только, чтобы с возом через грядки не лезли»."
	match str(land.get("choice", "")):
		"loan_common_strip":
			return "Ива у рыночного колодца чертит пальцем на скамье. «Вот старая ива, вот поилка. Давайте от одной до другой натянем шнур, всем видно будет». Левон прикидывает длину. «Мои нынешние всходы на выгоне только не трогайте. После уборки освобожу»."
		"restore_old_line":
			return "У колодца Левон показывает Иве старую сухую борозду на своём рисунке. «Вот по эту борозду я готов отступить. Только дайте хоть до осени край над выгонной тропой, чтобы было что убирать». Ива снова смотрит на рисунок. «По борозде мне подходит. Только забор поперёк прохода не ставь»."
		_:
			return "Левон раскладывает на скамье три палочки. «Поставим вешки от старой ивы к поилке. Что уже посеяли вдвоём на крайнем ряду, пополам, даже если вешка встанет по эту сторону». Ива переставляет одну палочку. «К поилке левее. Вот так я согласна»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var land: Dictionary = state.facts["may_land_rights"]
	var maintenance: Dictionary = state.facts.get("may_settlement", {})
	var paid: Dictionary = option["cost"]
	var may_choice := str(land.get("choice", ""))
	var confirmed: bool = land.get("boundary_confirmed", false)
	var shared_harvest: bool = land.get("lease_payment_due", false)
	var lease_days_checked := shared_harvest and bool(maintenance.get("lease_credit_recorded", false))
	var outcome := ""
	var summary := ""
	var reaction := 1
	match choice_id:
		"renew_boundary_marker":
			outcome = "Плотник вбил вешку глубже по майской записи. Ива придержала её, пока Левон обминал землю каблуком. Марек выдал по копии обмера. «Пусть теперь лежит дома, а не болтается у столба», — сказала Ива."
			summary = "Майская граница сохранена. Оба двора получили копию обмера."
		"record_access_path":
			outcome = "К прежнему обмеру Марек приложил уговор о тропе вдоль вешек. К воде можно ходить пешком с обоих дворов. Ива показывает Левону место, где лучше переступить канаву. «Тут камень, держит даже после дождя»."
			summary = "Майская граница сохранена. Оба двора получили пеший проход к воде."
			reaction = 2
		"measure_boundary":
			confirmed = true
			outcome = "Землемер приложил шнур к двум камням выше паводка и при обоих дворах поставил вешки. Ива сама пошла смотреть, сколько осталось до крайнего ряда. Левон попросил вписать расстояния цифрами, чтобы после следующего дождя снова было от чего мерить."
			summary = "Границу восстановили обмером при Иве и Левоне."
			reaction = 2
		"record_witnessed_line":
			confirmed = true
			outcome = "Ива и Левон сами провели писаря по новой линии и расписались возле рисунка. «Если вешку снесёт, вот от чего мерить», — сказал Левон, показывая на отмеченные места."
			summary = "Оба двора согласовали новую межу при свидетелях."
			reaction = 2
		"agree_crop_rights":
			match may_choice:
				"loan_common_strip":
					outcome = "Посев на краю выгона оставили обоим дворам до уборки. После неё дворы освободят землю, а спорную полосу оставят под общим сенокосом. Староста начертил отдельную тропу для скота, и оба двора приняли уговор."
					summary = "Оба двора сохранят посев до уборки. Спорная полоса остаётся общим сенокосом."
				"restore_old_line":
					outcome = "Ива сохранит два ряда, которые засеяла в мае. Левон берёт три ряда выше выгонной тропы, где ещё можно сеять позднюю репу. Дальше оба будут пользоваться этими полосами по уговору. Остаток спорной земли оставили под общим сенокосом."
					summary = "Ива сохранила посев. Левон получил три свободных ряда. Спорный остаток оставили общим."
				_:
					outcome = "Оба двора согласились вести спорную полосу сообща. Ива сохранит доступ с дороги, Левон — с выгонной тропы. Староста каждый год запишет, кто что посеял, чтобы потом семьи могли поделить урожай."
					summary = "За обоими дворами закрепили совместный посев. Весенний урожай разделят после уборки."

	if confirmed and may_choice == "loan_common_strip":
		outcome += " Выгон вернут под общую пастьбу после уборки. Пока всходы за огородкой, стадо будет ходить по верхней тропе."
	elif confirmed and may_choice == "restore_old_line":
		outcome += " Майский посев Ивы сохранят до уборки. Левон получил полосу для поздней репы над выгоном, чтобы не ждать осени с пустыми руками."
	if shared_harvest:
		outcome += " С уже засеянного спорного ряда урожай отмерят обоим дворам после уборки."
		if lease_days_checked:
			outcome += " Дни у канавы сверили при обоих дворах. Писарь приложил зачёт к листу будущего раздела."
	state.state_treasury -= int(paid.get("gold", 0))
	state.public_order = mini(100, state.public_order + reaction)
	(state.factions["rural"] as FactionState).react(state.calendar.cycle, reaction, summary)
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": paid.duplicate(),
		"may_choice": may_choice,
		"settled": true,
		"boundary_confirmed": confirmed,
		"families_settled": int(land.get("families_total", 2)),
		"crop_credit_complete": lease_days_checked,
		"shared_harvest_due": shared_harvest,
		"grazing_return_due": may_choice == "loan_common_strip",
		"summary": summary
	}
	return outcome

static func _context(state: WorldState, land: Dictionary) -> String:
	if land.get("boundary_confirmed", false):
		var confirmed_text := "Иве и Левону уже отмерили землю в мае. Теперь дождь расшатал вешку. Оба двора хотят вернуть её на место по старому обмеру. «Всё по книге, только забейте глубже», — просит Ива."
		if _heard_families(state):
			confirmed_text += " У колодца оба согласились оставить пешую тропу к воде вдоль прежней границы."
		return confirmed_text
	var context := "В мае паводок сдвинул камень на границе между посевами Ивы и Левона. Они пришли на разбор к обещанному сроку."
	match str(land.get("choice", "")):
		"loan_common_strip":
			context += " Оба двора успели посеять на общем выгоне. Староста просит решить, когда они освободят его для скота и кому достанется старая полоса."
		"restore_old_line":
			context += " До разбора сеяла только Ива. Левон просит участок под позднюю репу. «Мне бы до осени с пустыми руками не остаться»."
		_:
			context += " Оба двора успели посеять сообща. Они просят закрепить порядок пользования землёй и дать им отдельно убрать уже засеянный спорный ряд."
	context += "\n\nЗемлемер за две монеты восстановит старую межу при обоих дворах. Староста может вместо обмера записать уговор о посеве и пользовании землёй."
	if _heard_families(state):
		context += " На рынке вы услышали, где сами дворы готовы провести линию и на чём каждый готов уступить."
	return context

static func _crop_rights_title(may_choice: String) -> String:
	match may_choice:
		"loan_common_strip":
			return "Оставить дворам посев на выгоне до уборки, а спорную полосу сделать общей"
		"restore_old_line":
			return "Оставить Иве посев и выделить Левону свободные ряды выше выгона"
		_:
			return "Закрепить совместное пользование полосой по уговору двух дворов"

static func _heard_families(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("june_chapter", {})
	return not str(chapter.get("boundary_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, shortage: String = "") -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	return {
		"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost
	}
