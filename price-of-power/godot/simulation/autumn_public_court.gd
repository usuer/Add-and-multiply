extends RefCounted

const NIGHT_ORDERS := preload("res://simulation/night_orders.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const LEAVE_COST := 2

static func terms(state: WorldState) -> Dictionary:
	if state.facts.get("new_rule") != "public_law":
		return {}
	if state.facts.get("own_payment_registered", false):
		return {
			"title": "Княжеский вызов",
			"context": "Писарь открывает дело о шести монетах перевозчику, выплаченных по вашей подписи. «Суд хочет знать, за что вы заплатили. Можете ответить при старшинах сегодня или получить копию дела и сперва выслушать перевозчика».",
			"options": {
				"answer_payment": {"title": "Сесть перед судьёй и объяснить выплату при старшинах", "enabled": state.can_govern(),
					"reason": "Князь пока не может явиться. Можно запросить бумаги и вызов перевозчика." if not state.can_govern() else ""},
				"call_carrier_first": {"title": "Принять копию дела и попросить сперва вызвать перевозчика", "enabled": true}
			}
		}
	var context := "У дверей суда ждёт караульный, который принял ночную грамоту у склада. На этот пост его пока не ставят. Он спрашивает, может ли вернуться на смену. "
	if NIGHT_ORDERS.confirmed(state):
		context += "Одну грамоту уже признали подложной. Кто её принёс и что видел сам караульный, выясняют отдельно."
	else:
		context += "Суду ещё нужны бумаги и свидетели, чтобы восстановить, по какому приказу сняли смену."
	if state.facts.get("vardan_stance") == "released_for_hearing":
		context += " Вардан обязался явиться по вызову. Судья просит выслушать его и караульного по отдельности."
	elif state.facts.get("vardan_hearing") == "voluntary_testimony":
		context += " Вардан согласился ответить на вопросы о печати. Караульного судья хочет выслушать отдельно."
	var wage := RESOURCE_PRICE.caption({"gold": LEAVE_COST})
	var shortfall := RESOURCE_PRICE.shortfall({"gold": LEAVE_COST}, {"gold": state.state_treasury})
	return {
		"title": "Смена у речного склада",
		"context": context,
		"options": {
			"return_guard": {"title": "Вернуть караульного на склад со вторым проверяющим", "enabled": true},
			"grant_guard_leave": {
				"title": "Выдать жалованье и оставить караульного вне смены · %s" % wage,
				"enabled": shortfall.is_empty(),
				"reason": shortfall
			}
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	match choice_id:
		"answer_payment":
			state.facts["autumn_court_detail"] = "own_payment_answered"
			_react(state, "guilds", 2, "Князь сам объяснил расход в открытом заседании.")
			_react(state, "nobility", -1, "Некоторых вассалов тревожит, что князь дал показания на тех же условиях, что и другие плательщики.")
			var outcome := "Вы садитесь перед судьёй и подтверждаете подпись. «Заплатил, чтобы перевозчик держал лодки для княжеских людей». Писарь зачитывает ваши слова при старшинах и принимает поправку: имя перевозчика и условия ещё предстоит сверить с его показанием."
			if state.facts.get("quiet_crossing_help", false):
				outcome += " К протоколу приложили донесение о том, что лодки отвели к вашему берегу."
			return outcome
		"call_carrier_first":
			state.facts["autumn_court_detail"] = "carrier_called"
			_react(state, "nobility", 1, "Суд дал плательщику копию дела до допроса. Вассалы просят так же заранее показывать бумаги их поверенным.")
			_react(state, "guilds", -1, "Старшины пришли услышать объяснение князя, а заседание началось с передачи бумаг и вызова перевозчика.")
			return "Писарь вручил вам копию дела. Судья подписал вызов перевозчику и отдал его гонцу. «Спросим, за что он получил шесть монет. Потом снова позовём вас». У выхода объявили, почему объяснение князя отложено."
		"return_guard":
			state.facts["autumn_court_detail"] = "guard_returned"
			_react(state, "guilds", 2, "Караульный вернулся к складу, а приказы у дверей теперь сверяют два человека.")
			_react(state, "military", -1, "Воевода выделил дополнительного проверяющего к речному складу, хотя люди нужны на других постах.")
			return "К вечерней смене караульный вернулся к дверям склада. Второй караульный держит выписку из открытого реестра, и они сверяют новые приказы вместе. Судья записал, что возвращение на пост не решает вопрос о ночной грамоте."
		"grant_guard_leave":
			state.facts["autumn_court_detail"] = "guard_on_leave"
			state.state_treasury -= LEAVE_COST
			_react(state, "military", 2, "Караульному выдали жалованье, пока он ждёт повторного опроса.")
			_react(state, "guilds", -1, "Хозяевам складов пока приходится ждать ответа о снятой ночной смене.")
			return "Писарь выдал караульному две монеты за время до повторного опроса. Щита и ключей у него пока нет. Судья отделил его первое показание и послал за соседом по посту: прежде чем свести рассказы, выслушает обоих порознь."
	return ""

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
