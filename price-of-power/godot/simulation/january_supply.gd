extends RefCounted

const DECEMBER_RESERVE := preload("res://simulation/december_winter_watch.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "icy_ascent"
const FACT := "january_supply"
const TITLE := "Хлеб после ледяной ночи"
const BAKERIES_TOTAL := 2
const HOUSEHOLDS_TOTAL := 3

static func terms(state: WorldState) -> Dictionary:
	var reserve: Dictionary = state.facts.get(DECEMBER_RESERVE.FACT, {})
	var opening := opening_scene(state)
	if opening.is_empty() or state.facts.has(FACT):
		return {}
	var gold := 2 if reserve.get("gate_access") == "late_service" else 3
	var options := {
		"clear_ascent": _option("Нанять людей расчистить подъём и провести возы", {"gold": gold}, state),
		"parish_carriers": _option("Выдать зерно трём дворам через заречный приход", {"grain": HOUSEHOLDS_TOTAL}, state),
		"hand_carry_flour": _option("Принять помощь Ремига и перенести муку пешком", {}, state)
	}
	var context := opening + "\n\nДвум пекарням нужна мука для следующих выпечек. У трёх дворов кончились припасы. Если расчистить подъём, пекари подвезут муку и выделят этим дворам хлеб. Приход может взять казённое зерно для раздачи. Ремиг согласен перенести часть муки пешком с двумя помощниками."
	if gold == 2:
		context += " При вечернем дежурном возы пройдут после звона, за срочную разгрузку доплачивать не придётся."
	elif reserve.get("gate_access") == "late_foot":
		context += " Помощников Ремига ещё час после звона пропустят через калитку."
	return {"title": TITLE, "context": context, "options": options}

static func opening_scene(state: WorldState) -> String:
	var reserve: Dictionary = state.facts.get(DECEMBER_RESERVE.FACT, {})
	var morning := "После оттепели за ночь заледенел подъём к речным воротам. Утром лошадь поскользнулась, и Ремиг остановил воз у подножия."
	match str(reserve.get("supply_access", "")):
		"relief_and_baker":
			return morning + " За рекой открыли снятый в декабре склад. Пекари взяли оттуда муку на утро, а часть хлеба вынесли к столу для раздачи. К следующей выпечке склад придётся пополнить."
		"relief_only":
			return morning + " В заречном приходе выдали остаток декабрьского зерна. У пекарей такого запаса не было. Один отложил выпечку и прислал Ремига узнать, когда пропустят муку."
		"daylight_deliveries":
			return morning + " По декабрьскому распорядку воз ждали к открытию ворот. У одной пекарни задержали выпечку, а для бесплатной раздачи запаса за рекой вовсе не было."
	return ""

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var reserve: Dictionary = state.facts[DECEMBER_RESERVE.FACT]
	var december_supply := str(reserve["supply_access"])
	var gate_access := str(reserve.get("gate_access", ""))
	var paid: Dictionary = option["cost"]
	var bakeries := 0
	var households := 0
	var aid_kind := "bread"
	var outcome := ""
	match choice_id:
		"clear_ascent":
			bakeries = BAKERIES_TOTAL
			households = HOUSEHOLDS_TOTAL
			outcome = "Марек выдал деньги на расчистку. Ремиг повезёт муку, как только лошадей можно будет провести по подъёму. Пекари обязались отложить хлеб для трёх дворов."
		"parish_carriers":
			bakeries = 1 if december_supply == "relief_and_baker" else 0
			households = HOUSEHOLDS_TOTAL
			aid_kind = "grain"
			outcome = "Из амбара отвесили зерно. Посыльные прихода понесут его небольшими мешками прямо к трём дворам. Воз с мукой остаётся ждать расчистки."
		"hand_carry_flour":
			bakeries = 1
			households = 1 if december_supply == "daylight_deliveries" and gate_access != "late_foot" else 2
			outcome = "Ремиг позвал двух соседей. Муку понесут небольшими мешками в ближнюю пекарню. Её хозяин передаст часть хлеба тем, кому смогут отнести в тот же день."
	state.state_treasury -= int(paid.get("gold", 0))
	if paid.has("grain"):
		state.resources["grain"] = int(state.resources.get("grain", 0)) - int(paid["grain"])
	state.facts[FACT] = {
		"choice": choice_id, "december_supply": december_supply, "gate_access": gate_access,
		"bakeries_total": BAKERIES_TOTAL, "bakeries_planned": bakeries, "bakeries_supplied": 0,
		"households_total": HOUSEHOLDS_TOTAL, "households_planned": households, "households_supplied": 0,
		"aid_kind": aid_kind, "paid": paid.duplicate(), "finished": false, "arrival_text": ""
	}
	return outcome

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var bakeries := int(order["bakeries_planned"])
	var households := int(order["households_planned"])
	var scene := ""
	match str(order["choice"]):
		"clear_ascent":
			scene = "Дорожники сбили лёд и посыпали подъём песком. Ремиг поднялся с возом, и оба пекаря получили муку. К вечеру староста разнёс обещанный хлеб."
		"parish_carriers":
			scene = "Посыльные прихода отнесли зерно по трём адресам. Воз с мукой до пекарен не дошёл."
			if bakeries > 0:
				scene += " Ближняя пекарня взяла последние мешки из декабрьского запаса."
		"hand_carry_flour":
			scene = "Ремиг с соседями донёс муку до ближней пекарни. Там испекли хлеб и оставили часть для раздачи. До дальней пекарни мешков не донесли."
			if order.get("gate_access") == "late_foot":
				scene += " С последним мешком успели в калитку после звона."
	scene += " Муку к концу недели получили %d из %d пекарен. Продукты для раздачи дошли до %d из %d дворов." % [bakeries, BAKERIES_TOTAL, households, HOUSEHOLDS_TOTAL]
	order["bakeries_supplied"] = bakeries
	order["households_supplied"] = households
	order["arrival_text"] = scene
	order["finished"] = true
	if bakeries == BAKERIES_TOTAL or bakeries == 0:
		state.public_order = clampi(state.public_order + (1 if bakeries == BAKERIES_TOTAL else -1), 0, 100)
	if households == HOUSEHOLDS_TOTAL:
		state.public_health = mini(100, state.public_health + 1)
	var guilds := state.factions["guilds"] as FactionState
	var rural := state.factions["rural"] as FactionState
	var bakery_reaction: int = [-1, 1, 2][bakeries]
	var rural_reaction: int = [-1, -1, 1, 2][households]
	guilds.react(state.calendar.cycle, bakery_reaction, "Мука дошла до %d из %d заречных пекарен." % [bakeries, BAKERIES_TOTAL])
	rural.react(state.calendar.cycle, rural_reaction, "На этой неделе продукты получили %d из %d нуждавшихся дворов." % [households, HOUSEHOLDS_TOTAL])

static func arrival(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(FACT, {})
	return str(order.get("arrival_text", "")) if order.get("finished", false) else ""

static func _option(title: String, cost: Dictionary, state: WorldState) -> Dictionary:
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
