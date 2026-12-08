extends RefCounted

const HOUSING := preload("res://simulation/june_housing.gd")
const SEALED_GRAIN := preload("res://simulation/autumn_sealed_grain.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "june_summer_accounts"
const FACT := "june_settlement"
const TITLE := "Что останется в книге старого князя"
const SUMMER_GRAIN := 2

static func terms(state: WorldState) -> Dictionary:
	var housing: Dictionary = state.facts.get(HOUSING.FACT, {})
	if state.facts.has(FACT) or housing.is_empty():
		return {}
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	var context := "Марек приносит книгу, которую отец велел вам открыть у его постели. Старая запись гласит: зерно для Долинной области доставили по мосту. По письму плотников мост в тот день был закрыт."
	context += "\n\nЛада кладёт рядом позднейшие расписки. «%s Гаврила ждёт внизу. Что ему дать увезти от нас?»" % _winter_account(state.facts)
	context += "\n\nМарек предлагает вывесить сверенную выписку или раздать её только участникам дела, а бумаги оставить у судей. Гаврила может принять две меры из нынешнего запаса для дворов, которым не хватило семян и хлеба."
	var options := {
		"publish_reconciled_ledger": _option("Огласить результаты сверки и вывесить выписку для старост"),
		"deliver_grain_balance": _option("Выдать Гавриле зерно из нынешнего запаса по новой расписке", {"grain": SUMMER_GRAIN}, available),
		"close_open_account": _option("Передать бумаги судьям, дать выписки сторонам и оставить зерно в запасе")
	}
	var debt := _family_debt(state.facts)
	if debt > 0:
		context += " В отдельной книге всё ещё открыт долг перед семьёй, %s. Можно провести возврат при закрытии счетов." % RESOURCE_PRICE.caption({"gold": debt})
		options["repay_family_receipt"] = _option("Закрыть семейную расписку и дать старостам выписку по зерну", {"gold": debt}, available)
	return {"title": TITLE, "context": context, "options": options}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var summary := ""
	var outcome := ""
	var ending := ""
	var grain_delivered := 0
	var family_repaid := 0
	match choice_id:
		"publish_reconciled_ledger":
			summary = "Старосты получили открытую сверку старой выдачи. Новых выплат из амбара не было."
			outcome = "Марек вслух прочёл, что подтверждают расписки и чего в них нет. Гаврила остановил его на первой строке: «Тут написано, что нам выдали. Прочти рядом, отчего по мосту тогда никто не ехал». Обе строки переписали на лист для площади. Личные показания остались у судей."
			ending = "Утром старосты читают выписку у ворот. Кто-то просит переписать цифры, чтобы показать дома. Гаврила дожидается копии. «За это могу ответить, — говорит он. — Прочее пусть каждый спросит сам»."
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Старосты получили общую выписку. В ней подтверждённые выдачи и старое обещание стоят отдельно.")
			_react(state, "nobility", -1, "Двор выставил старые счета и свои решения на общее обозрение.")
		"deliver_grain_balance":
			grain_delivered = SUMMER_GRAIN
			summary = "Гаврила принял две меры из нынешнего запаса. Выдачу записали отдельно от зимнего обоза."
			outcome = "При Ладе отмерили две меры. Гаврила взвесил мешки и расписался за них от имени дворов. «Эти два я могу обещать людям. На тот зимний воз не записывай». Марек завёл новую строку. Амбар остался беднее на две меры."
			ending = "Гаврила подгоняет воз к выходу с рассветом. Лада несёт ему копию о выдаче, но он уже берёт вожжи. «В карман сунь. Дома спросят, что я привёз, потом покажу»."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 3, "Старосты получили две меры из нынешнего запаса по отдельной расписке.")
		"close_open_account":
			summary = "Участники получили выписки. Подлинники остались у судей, запас амбара сохранился."
			outcome = "Гаврила сверил свою выписку и попросил ещё одну для дальнего села. Марек отдал подлинники судебному писцу. Нового зерна амбар не выдавал. Гаврила забрал бумаги. «Повезу ответ. На пустой воз за хлебом людей больше звать не буду»."
			ending = "Судебный писец принёс печать на копии расписок. Гаврила уехал с бумагами. На площади старост, которых он не застал, всё ещё спрашивают, отчего воз пустой."
			_react(state, "rural", -1, "Двор ответил на старый счёт частными выписками. Новых припасов старосты не получили.")
			_react(state, "nobility", 1, "Подлинники спорной выдачи передали судьям, сохранив запас амбара.")
		"repay_family_receipt":
			family_repaid = _family_debt(state.facts)
			_repay_family(state, family_repaid)
			summary = "Казна полностью вернула семейный заём. Старостам выдали выписку по зерну."
			outcome = "Марек отделил семейную расписку от книги выдачи зерна. Дом принял %s, и в обеих книгах отметили возврат. Гаврила получил заверенную выписку по своему делу. Мешков по ней в этот раз не выдавали." % RESOURCE_PRICE.caption(cost)
			ending = "Семейную расписку закрыли при свидетелях. Лада вручила Гавриле выписку. Он сложил её вдвое. «Свою книгу у себя уберу. Когда будет хлеб, пошлю за ним без лишних разговоров»."
			_react(state, "rural", 1, "Гаврила получил заверенную сверку зимней записи, пригодную для разговора со старостами.")
	state.state_treasury -= int(cost.get("gold", 0))
	if grain_delivered > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - grain_delivered
	var public_ledger := choice_id == "publish_reconciled_ledger"
	var closing := "\n\n".join([ending, _regional_scene(state.facts), _family_scene(state, family_repaid)])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"grain_delivered": grain_delivered,
		"family_repaid": family_repaid,
		"public_ledger": public_ledger,
		"summary": summary,
		"winter_account": _winter_account(state.facts),
		"closing_scene": closing
	}
	return outcome

static func closing_scene(state: WorldState) -> String:
	var settlement: Dictionary = state.facts.get(FACT, {})
	return str(settlement.get("closing_scene", ""))

static func _winter_account(facts: Dictionary) -> String:
	var recovered: Dictionary = facts.get(SEALED_GRAIN.FACT, {})
	if not recovered.is_empty():
		match str(recovered.get("choice", "")):
			"villages": return "Суд выдал старостам все шесть найденных мер. Счёт мельника погасили."
			"split": return "Суд разделил шесть найденных мер. Три получил Гаврила, три пошли мельнику за помол."
			"creditor": return "Суд отдал все шесть найденных мер мельнику. В старой книге нельзя написать, что их получили деревни."
	match str(facts.get("grain_debt_verdict", "")):
		"villages": return "Суд велел выдать Гавриле все шесть мер, найденных на речном складе."
		"split": return "Суд поделил найденное зерно между Гаврилой и мельником поровну."
		"creditor": return "Найденное зерно ушло мельнику в счёт старого помола."
	match str(facts.get("grain_restitution_result", "")):
		"delivered": return "Гаврила принял шесть мер с речного склада. За эту выдачу у него есть расписка."
		"in_reserve": return "Шесть найденных мер приняли в общий запас. По этой записи деревням ничего не выдали."
		"registered": return "Шесть найденных мер опечатали. Приказа выдать их деревням в деле нет."
		"missed": return "Мельник смолол те мешки. У Гаврилы осталась накладная."
	if facts.get("bridge_receipt_found", false):
		return "Накладная указывает Восточные ворота. Из неё видно, где разгрузили воз. Кто получил мешки оттуда, в ней не записано."
	return "Письмо плотников опровергает проезд по мосту. Подтверждённой выдачи зимнего груза в книге нет."

static func _regional_scene(facts: Dictionary) -> String:
	var crossing: Dictionary = facts.get("june_crossing", {})
	var land: Dictionary = facts.get("june_boundary", {})
	var housing: Dictionary = facts.get(HOUSING.FACT, {})
	var road := "По нижней дороге снова едут телеги."
	if not crossing.get("passable", false):
		road = "Возам всё ещё приходится идти в объезд по верхней дороге."
	var boundary := "Ива и Левон показали соседям, где теперь проходит межа."
	if not land.get("boundary_confirmed", false):
		boundary = "Ива и Левон договорились, где нынче работать. После уборки им ещё раз предстоит сесть с писцом."
	var home := "На Речной улице вечером горят окна обоих домов."
	if int(housing.get("returned", 0)) < HOUSING.HOUSEHOLDS:
		home = "У возчика в окнах темно. Семья пока ночует при приходе."
		if housing.get("residence") == "lower_city_house":
			home = "Возчик идёт домой с пристани на одну улицу дальше. Теперь его ждут в нижнем городе."
	return "К концу июня. %s %s %s" % [road, boundary, home]

static func _family_scene(state: WorldState, family_repaid: int) -> String:
	var family_away: bool = state.facts.get("family_security") in ["country_cloister", "breached"]
	var left_unpaid := _family_debt(state.facts)
	if family_away:
		var letter := "Лада отдаёт вам письмо Аделы. «Всеволод взялся резать коня из новой чурки. Всё спрашивает, как твой отец делал гриву. Пришли ему ответ, даже если навестить не успеешь»."
		if left_unpaid > 0:
			return letter + " Внизу она просит сообщить, к какому сроку дом получит долг."
		if family_repaid > 0:
			return letter + " Внизу она приписала, что получила возврат из казны."
		return letter
	if left_unpaid > 0:
		return "Адела закрывает расходную книгу у вас на глазах. «За уроки Всеволода я заплатила. Сколько ещё ждать возврата, скажешь завтра? А сегодня зайди к детям. Он снова делает коня и не знает, с чего взяться за гриву»."
	if family_repaid > 0:
		return "Вечером Адела показывает вам отметку о возврате в семейном счёте. «Учителю на следующее полугодие хватит. Пойдём к детям? Всеволод взял новую чурку. Хочет, чтобы ты показал, как дед резал гриву»."
	return "Адела зовёт вас к детям. Всеволод держит на коленях липовую чурку, Милица собирает стружки у двери. «Покажи, как дед делал гриву», — говорит он. Вы садитесь рядом и поворачиваете деревяшку в его руках."

static func _family_debt(facts: Dictionary) -> int:
	return 0 if facts.get("family_debt_status") == "repaid" else maxi(0, int(facts.get("debt_to_family", 0)))

static func _repay_family(state: WorldState, amount: int) -> void:
	state.family_treasury += amount
	state.facts["debt_to_family"] = 0
	state.facts["family_debt_status"] = "repaid"
	var spouse := state.characters["spouse"] as CharacterState
	spouse.remember(state.calendar.cycle, "family_debt_repaid", "Казна вернула семейный заём при закрытии июньских счетов.", {"trust": 5})
	state.consequence_log.append({"cycle": state.calendar.cycle, "kind": "family_debt_settled", "choice": "repay", "amount": amount})

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
