extends RefCounted

const ICE := preload("res://simulation/march_ice.gd")
const RELIEF := preload("res://simulation/march_relief.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "temporary_ferry"
const FACT := "march_temporary_ferry"
const TITLE := "Переправа после ледохода"
const PASSENGER_GROUPS := 3
const CARGO_LOTS := 3

static func terms(state: WorldState) -> Dictionary:
	var ice: Dictionary = state.facts.get(ICE.FACT, {})
	var relief: Dictionary = state.facts.get(RELIEF.FACT, {})
	if state.facts.has(FACT) or not ice.get("finished", false) or not relief.has("choice"):
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	var wood := 1 if ice.get("portable_ramps_saved", false) else 2
	return {
		"title": TITLE,
		"context": _context(ice, relief, _vardan_present(state)),
		"options": {
			"hire_public_ferry": _option("Нанять лодку за счёт города и пропускать пеших первыми", {"gold": 3}, available),
			"district_turns": _option("Обустроить посадку и дать обоим берегам места по очереди", {"wood": wood}, available),
			"boatmen_contract": _option("Поручить рейсы лодочникам за счёт возчиков. Первых пеших провезти бесплатно")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var paid: Dictionary = option["cost"]
	var passenger_groups := 0
	var cargo_lots := 0
	var operator := ""
	var safety_control := ""
	var vardan_involved := false
	var outcome := ""
	match choice_id:
		"hire_public_ferry":
			passenger_groups = 3
			cargo_lots = 1
			operator = "city"
			safety_control = "skipper_and_city"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Город оплатил переправу. Всем трём группам пеших хватило места в первый день.")
			_react(state, "guilds", -1, "Пока переправляли пеших, двое из троих владельцев товара остались ждать лодку.")
			outcome = "Город нанял лодку до конца марта. Писарь проверял списки у спуска, а лодочник и караул отвечали за то, чтобы лодка выходила только при спокойной воде. К вечеру все три группы пеших переправились бесплатно. Из трёх партий товара успели перевезти одну. Купцы сложили остальные у сторожа на ночь."
		"district_turns":
			passenger_groups = 2
			cargo_lots = 2
			operator = "districts"
			safety_control = "skipper_and_districts"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, "Оба берега получили равную очередь на переправе.")
			_react(state, "guilds", 1, "Лодка перевезла две партии товара без преимущества для одного владельца.")
			var ramp := "Плотники вернули на спуск съёмные сходни, которые убрали перед ледоходом." if int(paid["wood"]) == 1 else "Плотники восстановили площадку у нижнего спуска."
			outcome = ramp + " Старосты принимали людей и груз по очереди с обоих берегов. Каждый мог закрыть спуск со своей стороны. До темноты лодка перевезла две группы пеших без платы и две партии товара. Остальных записали на утро."
		"boatmen_contract":
			passenger_groups = 1
			cargo_lots = 3
			operator = "boatmen"
			safety_control = "skipper"
			vardan_involved = _vardan_present(state)
			_react(state, "guilds", 2, "Возчики оплатили работу лодочников и перевезли все три партии товара в первый день.")
			_react(state, "rural", -1, "Только первая группа пеших проехала без платы. Остальным придётся ждать рейса и платить по объявленной цене.")
			var signatory := "Вардан подписал условия вместе со старшиной лодочников." if vardan_involved else "Местные лодочники подписали условия при рыночном старшине."
			outcome = signatory + " Возчики оплатили рейсы, и к вечеру весь их товар был за рекой. Родственников пострадавших провезли бесплатно. Две другие группы увидели у спуска доску с ценой на следующий рейс. Лодочник прикрыл книгу. «Час запишу завтра, когда воду увижу»."
	state.state_treasury -= int(paid.get("gold", 0))
	if paid.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(paid["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": paid.duplicate(),
		"schedule": choice_id,
		"through": "end_of_march",
		"passenger_groups_total": PASSENGER_GROUPS,
		"passenger_groups_carried": passenger_groups,
		"cargo_lots_total": CARGO_LOTS,
		"cargo_lots_carried": cargo_lots,
		"operator": operator,
		"safety_control": safety_control,
		"free_passengers": passenger_groups,
		"vardan_involved": vardan_involved
	}
	return outcome

static func _context(ice: Dictionary, relief: Dictionary, vardan_present: bool) -> String:
	var text := "Сплошной лёд ушёл ниже по реке. Лодочник берётся возить пеших и мелкий товар от нижнего спуска. Телеги по-прежнему ждут на берегу. До темноты хватит времени на четыре рейса, а в очереди три группы пеших и трое владельцев товара. Первыми пришли родные тех, чьи дома затопило. Ремиг ставит на землю корзину. «Нам тоже через реку надо. Этот товар до вечера ждут на другом берегу»."
	if int(relief.get("remaining_households", 0)) > 0:
		text += " Для одной семьи Лада ещё ищет комнату. Родные идут помочь ей перенести вещи."
	var offer := "Вардан берётся собрать плату с возчиков. Их товар пойдёт сразу после первой бесплатной группы пеших." if vardan_present else "Возчики готовы сами оплатить лодочников, если их товар пойдёт первым после одной бесплатной группы пеших."
	text += "\n\nГород может нанять лодку до конца марта и сначала перевезти всех пеших. Старосты предлагают пустить своих по очереди с обоих берегов, если устроить место для посадки. %s Лодочник вправе отложить рейс, если река снова понесёт лёд." % offer
	if ice.get("portable_ramps_saved", false):
		text += " Съёмные сходни сохранились, поэтому старостам нужна всего одна связка досок."
	return text

static func _vardan_present(state: WorldState) -> bool:
	return "vardan" in state.conversations.people_at("embassy", state)

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
