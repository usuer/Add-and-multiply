extends RefCounted

const BAKERY := preload("res://simulation/january_bakery.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "wharf_payday"
const FACT := "january_wharf_payday"
const TITLE := "Расчёт на пристани"
const PAYMENT_DAY := "fourth_january_week_wednesday"
const FAMILIES_TOTAL := 3
const FIRST_PAYMENTS := {
	"treasury_advance": 3,
	"trade_wharf_fodder": 2,
	"one_paid_shift": 1,
	"market_double_shift": 2
}

static func terms(state: WorldState) -> Dictionary:
	var bakery: Dictionary = state.facts.get(BAKERY.FACT, {})
	if state.facts.has(FACT) or not bakery.has("choice"):
		return {}
	var available := {"gold": state.state_treasury, "grain": int(state.resources.get("grain", 0))}
	var standard_options := {
		"treasury_advance": _option("Выдать всем троим по монете в счёт заработка", {"gold": 3}, available),
		"trade_wharf_fodder": _option("Дать корм для лошадей, чтобы на пристани выплатили два аванса", {"grain": 2}, available),
		"one_paid_shift": _option("Отдать одному грузчику оплачиваемую смену у причала")
	}
	var options := {}
	var context := _context(bakery)
	var chapter: Dictionary = state.facts.get("january_chapter", {})
	if not str(chapter.get("miron_note", "")).is_empty():
		options["market_double_shift"] = _option("Принять предложение Мирона о двух оплачиваемых сменах на рынке")
		context += " Мирон договорился с рыночным старшиной о двух оплачиваемых сменах. Если их отдать людям с пристани, обычным рыночным грузчикам в этот день работы не будет."
	options.merge(standard_options)
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(_state: WorldState) -> String:
	return "Мирон дожидается, пока у весов останется один человек. «Старшина сказал, что утром придут два воза. Готов взять двоих с пристани и заплатить по монете, когда разгрузят. Только если согласитесь, предупредите его сегодня. Те двое, что обычно работают на весах, уже собираются на смену»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var bakery: Dictionary = state.facts[BAKERY.FACT]
	var bread_credit := clampi(int(bakery.get("bread_credit_families", 0)), 0, FAMILIES_TOTAL)
	var paid: Dictionary = option["cost"]
	var outcome := ""
	match choice_id:
		"treasury_advance":
			outcome = "Марек отложил три монеты. Старший грузчиков позовёт людей по одному, чтобы каждый расписался за аванс."
		"trade_wharf_fodder":
			outcome = "Отмерили корм для пристанских лошадей. Приказчик сможет выдать двоим монеты, которые держал на покупку зерна. Третья семья ждёт денег с верхнего перевоза."
		"one_paid_shift":
			outcome = "Старший предложил одному грузчику утреннюю разгрузку. За неё купец платит сразу. Остальным придётся ждать расчёта за предыдущую работу."
			if bread_credit > 1:
				outcome += " Старшина обещал погасить ещё один долг за хлеб из цеховых денег."
		"market_double_shift":
			outcome = "Мирон отвёл двоих грузчиков к рыночному старшине. Тот пообещал выдать по монете после разгрузки. Постоянным работникам передали, что на эту смену их не позовут."
	state.state_treasury -= int(paid.get("gold", 0))
	if paid.has("grain"):
		state.resources["grain"] = int(state.resources.get("grain", 0)) - int(paid["grain"])
	state.facts[FACT] = {
		"choice": choice_id, "paid": paid.duplicate(),
		"wage_families_total": FAMILIES_TOTAL, "wage_families_planned": FIRST_PAYMENTS[choice_id], "wage_families_paid": 0,
		"wage_advances_paid": 0, "wage_families_still_owed": FAMILIES_TOTAL,
		"bread_credit_families": bread_credit, "bread_repaid": 0, "bread_guarantor_paid": 0, "bread_remaining": bread_credit,
		"bread_due": str(bakery.get("credit_due", "")), "wages_due": "", "finished": false, "arrival_text": ""
	}
	return outcome

static func finish(state: WorldState) -> void:
	var order: Dictionary = state.facts.get(FACT, {})
	if order.is_empty() or order.get("finished", false):
		return
	var advanced := int(order["wage_families_planned"])
	var credit := int(order["bread_credit_families"])
	var repaid := mini(advanced, credit)
	var guarantor_paid := 1 if order["choice"] == "one_paid_shift" and credit > repaid else 0
	var remaining := credit - repaid - guarantor_paid
	var advances := advanced if order["choice"] in ["treasury_advance", "trade_wharf_fodder"] else 0
	var wages_remaining := FAMILIES_TOTAL - advances
	var scene := ""
	match str(order["choice"]):
		"treasury_advance":
			scene = "К вечеру старший грузчиков принёс три расписки. Каждый унёс с пристани по монете."
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 2, "Задержку денег переждали с княжеским авансом все три семьи грузчиков.")
		"trade_wharf_fodder":
			scene = "Приказчик принял корм в конюшню и выдал по монете двум грузчикам. Третьего попросил зайти в среду четвёртой недели января."
			_react(state, "guilds", 1, "Пристань смогла выдать два аванса, поскольку получила корм из амбара.")
			_react(state, "rural", 1, "Две семьи с пристани получили деньги, третья пока ждёт.")
		"one_paid_shift":
			scene = "Купец расплатился с грузчиком сразу после разгрузки. Старший напомнил, что за прежний груз монета всё ещё положена каждому. За ней попросили прийти в среду четвёртой недели января."
			_react(state, "rural", -1, "Две семьи с пристани так и не получили денег к концу недели.")
		"market_double_shift":
			scene = "Двое разгрузили возы у рыночных весов и получили по монете. За прежний груз всех троих ещё должны рассчитать на пристани. У ворот рынка обычные грузчики спросили старшину, выведет ли он их на следующую смену."
			_react(state, "guilds", -1, "У рыночных грузчиков забрали две оплачиваемые смены в пользу людей с пристани.")
			_react(state, "rural", 1, "Две семьи с пристани заработали на рынке, пока ждут расчёта по старой работе.")
	if credit > 0:
		scene += "\n\n" + _bread_report(repaid, guarantor_paid, remaining, credit)
	order["wage_families_paid"] = advanced
	order["wage_advances_paid"] = advances
	order["wage_families_still_owed"] = wages_remaining
	order["wages_due"] = PAYMENT_DAY if wages_remaining > 0 else ""
	order["bread_repaid"] = repaid
	order["bread_guarantor_paid"] = guarantor_paid
	order["bread_remaining"] = remaining
	order["bread_due"] = PAYMENT_DAY if remaining > 0 else ""
	order["arrival_text"] = scene
	order["finished"] = true

static func arrival(state: WorldState) -> String:
	var order: Dictionary = state.facts.get(FACT, {})
	return str(order.get("arrival_text", "")) if order.get("finished", false) else ""

static func _context(bakery: Dictionary) -> String:
	var text := "В понедельник трое грузчиков пришли на пристань. Каждому причитается по монете за последнюю разгрузку. Деньги застряли на верхнем перевозе: ночью переправу зажало льдом. Старший грузчиков обещает расчёт в среду на будущей неделе. «Я сам сказал им прийти сегодня. Хоть кому-то нужно выдать деньги до среды»."
	var bread_credit := clampi(int(bakery.get("bread_credit_families", 0)), 0, FAMILIES_TOTAL)
	if bread_credit > 0:
		var families: String = ["", "одной семье", "двум семьям", "трём семьям"][bread_credit]
		text += " Пекарь ждёт плату за хлеб, который дал в долг %s. Люди обещали отдать деньги с получки." % families
	else:
		text += " За хлеб с прошлой недели семьи уже ничего не должны. Теперь у них кончаются дрова и припасы."
	text += "\n\nКазна может выдать по монете всем троим. На пристани отложили две монеты на корм лошадям: если взять зерно из амбара, эти деньги можно выдать людям. Ещё есть одна оплачиваемая разгрузка у причала. Старший отдаст её человеку, которому деньги нужны раньше всех."
	return text

static func _bread_report(repaid: int, guarantor_paid: int, remaining: int, credit: int) -> String:
	var text := "Пекарь получил плату за хлеб по %d из %d записей." % [repaid + guarantor_paid, credit]
	if guarantor_paid > 0:
		text += " Одну запись закрыл старшина, как поручился на прошлой неделе."
	if remaining > 0:
		text += " Остальную плату пекарь ждёт к среде четвёртой недели января."
	return text

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
