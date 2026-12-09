extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "september1249_harvest_survey"
const FACT := "september1249_harvest"
const TITLE := "Сколько зерна привезут с полей"
const PLOT_COUNT := 3
const CART_HIRE := 2
const HARVEST_SHARE := 4

static func terms(state: WorldState) -> Dictionary:
	if state.facts.has(FACT) or not state.facts.has("august_charter"):
		return {}
	var sown := _fields_sown(state)
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	var lower_open: bool = crossing.get("passable", false)
	var options := {}
	var context := "Гаврила привёз первые снопы к городскому гумну. В мае успели засеять %d из %d полей. Теперь мерщики должны взвесить сухое зерно и принять его по книгам. С каждых четырёх принятых мер одна идёт в княжеский амбар по осеннему уговору. Майские семена по этой записи не погашают." % [sown, PLOT_COUNT]
	if sown == 0:
		context = "Гаврила принёс майский список. Ни одно из трёх полей в нём не было засеяно в срок. «На огородах люди что-то собрали. По этим полям в книге пусто. Скажите мерщику, чтобы не ждал возов зря»."
		options["measure_by_village_queue"] = _option("Сверить список и оставить сбор с этих полей пустым")
	else:
		context += "\n\n«Людей дам из тех, что и так идут с возами, — говорит Гаврила. — Пока зерно у хозяина на дворе, в амбар его не записывайте»."
		options["measure_by_village_queue"] = _option("Принять возы по деревенской очереди и взвесить зерно при разгрузке")
		if not lower_open and sown > 1:
			context += " По нижней дороге гружёные возы ещё не ходят. Из деревень готовы провести только один воз по верхнему объезду. За две монеты хозяин спуска даст наёмную телегу с подменной лошадью для остальных мешков."
			options["hire_harvest_cart"] = _option("Нанять воз для объезда и взвесить остальное зерно в эту неделю", {"gold": CART_HIRE}, state.state_treasury)
		elif lower_open:
			context += " Нижний проезд, который открыли после ливня, годится для гружёных возов."
	if _has_note(state):
		var title := "Сверить список при двух старостах и выдать им копии" if sown == 0 else "Отправить мерщиков под верхний навес и принять зерно на месте"
		options["use_upper_barn_scales"] = _option(title)
		context += " После разговора у амбаров можно проверить книгу при самих дворах и оставить им копии."
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	if _fields_sown(state) == 0:
		return "Марта переворачивает майский лист. «По этим трём полям ничего не записано. А у двух старост ещё остались свои списки. Сверим при обоих и выдадим по копии, чтобы никто зимой не приписал им недоимку»."
	var text := "Марта отодвигает пустую меру. «Под верхним навесом сухо и место под весы есть. Пусть хозяева снесут туда мешки, не надо тянуть целый воз через колею. Мерщик посчитает всё при старостах. До амбара повезём только княжескую долю»."
	if "crop_rotation" in state.technology.unlocked:
		text += " Она раскрывает тетрадь полевых писцов. «На этих полосах чередовали посевы. Попросите мерщика записать их отдельно, хочу видеть, сколько вышло»."
	return text

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var cost: Dictionary = option["cost"]
	var crossing: Dictionary = state.facts.get("june_crossing", {})
	var drainage: Dictionary = state.facts.get("may_common_work", {})
	var sown := _fields_sown(state)
	var outcome := ""
	match choice_id:
		"measure_by_village_queue":
			outcome = "Гаврила позвал старост по очереди. Мерщик открыл чистый лист и ждёт первые мешки." if sown > 0 else "Мерщик оставил три строки пустыми. Гаврила проверил их вместе с ним."
		"hire_harvest_cart":
			outcome = "Возчик принял две монеты и вывел подменную лошадь к верхнему спуску. Он заберёт мешки с нижнего поля в обход мокрой колеи."
		"use_upper_barn_scales":
			outcome = "Весы и книгу понесли под верхний навес. Старостам оставят копию каждой записи." if sown > 0 else "Старостам велели принести их списки под верхний навес. Обе записи сверят до вечера."
	state.state_treasury -= int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"fields_sown": sown,
		"lower_road_open": bool(crossing.get("passable", false)),
		"ditches_clear": int(crossing.get("segments_remaining", 2 - int(drainage.get("segments_cleared", 0)))) == 0,
		"crop_rotation": "crop_rotation" in state.technology.unlocked,
		"finished": false
	}
	return outcome

static func finish(state: WorldState) -> void:
	var work: Dictionary = state.facts.get(FACT, {})
	if work.is_empty() or work.get("finished", false):
		return
	var sown := int(work["fields_sown"])
	var measured := sown
	if work["choice"] == "measure_by_village_queue" and not work["lower_road_open"]:
		measured = mini(sown, 1)
	var crop := measured * (4 if work["crop_rotation"] else 3)
	if measured > 0 and measured == sown and work["ditches_clear"]:
		crop += 1
	@warning_ignore("integer_division")
	var crown_grain := crop / HARVEST_SHARE
	var pending := sown - measured
	var summary := "Полей учтено %d из %d засеянных. С них приняли %d мер зерна. Княжеская доля — %d." % [measured, sown, crop, crown_grain]
	if sown == 0:
		summary = "Все три поля остались без посева. Зерно с них в осеннюю книгу не внесли."
	elif pending > 0:
		summary += " Остальное зерно осталось у дворов до отдельной приёмки."
	var report := summary
	match str(work["choice"]):
		"use_upper_barn_scales":
			report = "Под верхним навесом старосты получили копии. «Теперь хоть сверим, если число в чужой книге другое», — говорит Гаврила. " + summary
		"hire_harvest_cart":
			report = "Подменный воз прошёл поверху. Последние мешки приняли перед темнотой. " + summary
	if measured > 0:
		if work["ditches_clear"] and measured == sown:
			report += " У расчищенной канавы приняли ещё одну меру хорошо просохшего зерна."
		if work["crop_rotation"]:
			report += " С полос, где чередовали посевы, взяли на меру больше с каждого учтённого поля."
	state.resources["grain"] = int(state.resources.get("grain", 0)) + crown_grain
	if work["choice"] != "measure_by_village_queue":
		var reason := "Дворы получили копии обмера и знают, какой вес приняли в городе."
		if measured == 0:
			reason = "Старосты получили копии списка, в котором за эти поля нет сбора."
		(state.factions["rural"] as FactionState).react(state.calendar.cycle, 1, reason)
	work.merge({
		"fields_measured": measured,
		"fields_pending": pending,
		"crop_measured": crop,
		"crown_grain": crown_grain,
		"finished": true,
		"summary": summary,
		"arrival_text": report
	}, true)

static func arrival(state: WorldState) -> String:
	var work: Dictionary = state.facts.get(FACT, {})
	return str(work.get("arrival_text", "")) if work.get("finished", false) else ""

static func _fields_sown(state: WorldState) -> int:
	var spring: Dictionary = state.facts.get("may_fields", {})
	return clampi(int(spring.get("fields_sown", 0)), 0, PLOT_COUNT)

static func _has_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("september1249_chapter", {})
	return not str(chapter.get("harvest_note", "")).is_empty()

static func _option(title: String, cost: Dictionary = {}, treasury: int = 0) -> Dictionary:
	var price := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}
