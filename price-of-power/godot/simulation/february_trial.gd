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
			"hire_porters": _option("Нанять двоих грузчиков для местных возов", {"gold": 2}, available),
			"use_dry_yard": _option("Уложить доски под навесом и разгружать возы во дворе", {"wood": 1}, available),
			"divide_load": _option("Начать с шерсти и поручить разгрузку Ремигу")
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
			outcome = "Приказчик нашёл двоих у причала. Ремиг показал им, где ждут местные возы. Писарь отложил каждому по монете за смену."
		"use_dry_yard":
			planned = 2
			outcome = "Дворник отпер крытый двор у весов. Плотник показал, где настелет доски поверх луж. «Груз с двух возов уместим. Третий оставляйте в очереди»."
		"divide_load":
			planned = 2 if schedule == "rebuild_landing" else 1
			outcome = "Ремиг велел своим людям начать с Ганниной шерсти. Остальным возчикам показал место у стены. «Как закончим с этим, подойду. Дальше ничего не обещаю»."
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
			scene = "В оба утра писарь открыл городские весы к рассвету. Возы принимали по общей очереди."
		"rebuild_landing":
			scene = "Оба настила работали одновременно. После разгрузки каждая телега вставала в общую очередь к весам."
		"carrier_first_slot":
			scene = "Северин разгрузился первым в оба утра и оплатил обе смены. Местные встали следом к его весам, писарь записал вес при них."
	match str(trial["choice"]):
		"hire_porters":
			scene += " С подмогой местные успели разгрузить все возы. Ганна дождалась своей шерсти у весов, соседние мастерские забрали свой груз."
		"use_dry_yard":
			scene += " Мешки с двух возов уложили на доски во дворе. Третий простоял у причала до открытия торга."
		"divide_load":
			scene += " Ремиг с помощниками разгрузил воз с шерстью для красильни."
			if actual == 2:
				scene += " На втором настиле успели принять ещё один воз. Последний к открытию торга опоздал."
			else:
				scene += " Два других воза ещё стояли у причала, когда на торгу открыли ряды."
	scene += "\n\nК открытию торга разгрузили %d из %d местных возов." % [actual, LOCAL_LOADS]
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
		"public_scales": "По январскому договору городские весы открыли ещё до рассвета. Местный воз успел встать в очередь вторым.",
		"rebuild_landing": "В январе починили второй настил. Теперь на причале можно разбирать два воза сразу, а к весам всё равно едут по одному.",
		"carrier_first_slot": "Первое раннее место получил купец Северин, как договаривались в январе. Он привёз весы и заплатил за смену. Завтра его воз тоже пойдёт первым."
	}[schedule]
	var request := "К торгу подойдут три местных воза. Двоих грузчиков забрали чинить обледенелые сходни. Возчик Ремиг просит решить, кто примет груз. «Шерсть для красильни сверху. Её со своими ребятами сниму. За два других воза не ручаюсь»."
	if schedule == "rebuild_landing":
		request += " На втором настиле есть место, где люди из мастерской смогут разгрузиться сами."
	return opening + "\n\n" + request + "\n\nМожно нанять подмогу или уложить доски в крытом дворе у весов. Там хватит места для груза с двух возов."

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(),
		"reason": shortage,
		"cost": cost
	}
