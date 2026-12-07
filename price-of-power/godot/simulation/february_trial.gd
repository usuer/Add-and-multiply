extends RefCounted

const JANUARY_MARKET := preload("res://simulation/january_market_close.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "first_unloading"
const FACT := "february_quay_trial"
const TITLE := "Три воза к торгу"
const LOCAL_LOADS := 3

static func terms(state: WorldState) -> Dictionary:
	var schedule := _january_schedule(state)
	if schedule.is_empty() or state.facts.has(FACT):
		return {}
	var available := {"gold": state.state_treasury, "wood": int(state.resources.get("wood", 0))}
	return {
		"title": TITLE,
		"context": _context(schedule),
		"options": {
			"hire_porters": _option("Нанять ещё двоих грузчиков к торгу", {"gold": 2}, available),
			"use_dry_yard": _option("Настелить доски во дворе у весов и принимать там мешки", {"wood": 1}, available),
			"divide_load": _option("Принять помощь Ремига и разгрузить то, что успеет его бригада")
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var schedule := _january_schedule(state)
	var cost: Dictionary = option["cost"]
	var planned := 0
	var outcome := ""
	match choice_id:
		"hire_porters":
			planned = LOCAL_LOADS
			outcome = "Приказчик позвал двух подённых грузчиков. Они помогут разобрать местные возы к торгу, как только на причале освободится место. Писарь отложил им по монете."
		"use_dry_yard":
			planned = 2
			outcome = "Дворник отвёл под мешки крытый угол рядом с весами. Туда настелют доски, чтобы ставить груз с двух возов под навес, пока очередь у причала движется."
		"divide_load":
			planned = 2 if schedule == "rebuild_landing" else 1
			outcome = "Ремиг позвал помощников со своего воза. Начнут с шерсти для красильни: её ждут к открытию торга. За остальные возы берутся, только если останется время."
	state.state_treasury -= int(cost.get("gold", 0))
	if cost.has("wood"):
		state.resources["wood"] = int(state.resources.get("wood", 0)) - int(cost["wood"])
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"january_schedule": schedule,
		"local_loads_total": LOCAL_LOADS,
		"local_loads_planned": planned,
		"local_loads_unloaded": 0,
		"weight_source": "",
		"dry_staging": false,
		"early_unloadings": 0,
		"parallel_landing": false,
		"carrier_paid_shifts": 0,
		"finished": false,
		"arrival_text": ""
	}
	return outcome

static func finish(state: WorldState) -> void:
	var trial: Dictionary = state.facts.get(FACT, {})
	if trial.is_empty() or trial.get("finished", false):
		return
	var actual := int(trial["local_loads_planned"])
	var schedule := str(trial["january_schedule"])
	var scene := ""
	match schedule:
		"public_scales":
			scene = "Городские весы открылись к рассвету в оба обещанных утра. Писарь принимал возы по очереди."
		"rebuild_landing":
			scene = "Возы разбирали на двух настилах одновременно. К городским весам мешки везли по одному."
		"carrier_first_slot":
			scene = "Северин разгрузился первым в оба утра и оплатил обе смены. Местные подошли следом к его весам. Писарь записал показания при возчиках."
	match str(trial["choice"]):
		"hire_porters":
			scene += " Двое нанятых людей перенесли остаток груза. Все три мастерские получили товары к открытию торга."
		"use_dry_yard":
			scene += " Два воза разгрузили во дворе. Мешки убрали с мокрых камней на доски под навесом. Третий воз пропустил утренний торг."
		"divide_load":
			scene += " Ремиг с помощниками разгрузил воз с шерстью для красильни."
			if actual == 2:
				scene += " На втором настиле успели принять ещё один воз. Последний к открытию торга опоздал."
			else:
				scene += " Два других воза ещё стояли у причала, когда на торгу открыли ряды."
	scene += " К началу торга разобрали %d из %d местных возов." % [actual, LOCAL_LOADS]
	trial["local_loads_unloaded"] = actual
	trial["weight_source"] = "severin_scales" if schedule == "carrier_first_slot" else "city_scales"
	trial["dry_staging"] = trial["choice"] == "use_dry_yard"
	trial["early_unloadings"] = 0 if schedule == "rebuild_landing" else 2
	trial["parallel_landing"] = schedule == "rebuild_landing"
	trial["carrier_paid_shifts"] = 2 if schedule == "carrier_first_slot" else 0
	trial["arrival_text"] = scene
	trial["finished"] = true
	var guilds := state.factions["guilds"] as FactionState
	match actual:
		3:
			state.public_order = mini(100, state.public_order + 1)
			guilds.react(state.calendar.cycle, 2, "Местные мастерские получили все три груза к открытию торга.")
		2:
			guilds.react(state.calendar.cycle, 1, "Два груза пришли к торгу. Третья мастерская открыла прилавок позже.")
		1:
			guilds.react(state.calendar.cycle, -1, "Только красильня успела получить свой груз к началу торга.")

static func arrival(state: WorldState) -> String:
	var trial: Dictionary = state.facts.get(FACT, {})
	return str(trial.get("arrival_text", "")) if trial.get("finished", false) else ""

static func _january_schedule(state: WorldState) -> String:
	var agreement: Dictionary = state.facts.get(JANUARY_MARKET.FACT, {})
	if agreement.get("through") != "first_february_week":
		return ""
	var schedule := str(agreement.get("schedule", ""))
	return schedule if schedule in ["public_scales", "rebuild_landing", "carrier_first_slot"] else ""

static func _context(schedule: String) -> String:
	var opening: String = {
		"public_scales": "В первое пробное утро городской писарь открыл весы к рассвету. Ремиг с местным возом пришёл вторым и успел заехать, пока городские ворота ещё только открывали.",
		"rebuild_landing": "В первое пробное утро у причала одновременно разгрузили две телеги. К городским весам пошли по очереди, как договаривались в январе.",
		"carrier_first_slot": "В первое пробное утро воз Северина приняли первым, как договорились в январе. Северин выставил свои весы при городском писаре, а после разгрузки расплатился с людьми. Второе раннее место тоже обещано ему."
	}[schedule]
	var request := "К следующему торгу ждут ещё три небольших воза с товарами мастерских. Первый везёт мешки шерсти для красильни Ганны. Двоих грузчиков сняли на ремонт обледенелого схода. Ремиг показывает на мешки. «Шерсть сверху. Я с людьми её сниму. За другие возы не ручаюсь»."
	if schedule == "rebuild_landing":
		request += " На свободном втором настиле одна из мастерских может помочь разобрать ещё один воз своими силами."
	return opening + "\n\n" + request + "\n\nМожно нанять двоих на подмогу или настелить доски в крытом дворе у весов. Там поместится груз с двух возов."

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(),
		"reason": shortage,
		"cost": cost
	}
