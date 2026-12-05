extends RefCounted

const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const COURT_AUTHORITY := preload("res://simulation/court_authority.gd")
const FIRST_CASE := "ford_shipment"
const LAST_CASE := "ford_review"
const SHIPMENT_FACT := "october_ford_shipment"
const REVIEW_FACT := "october_ford_review"
const FLOUR := 4
const ESCORT_COST := 3
const HEARING_COST := 2
const BAKERS_SHARE := 2

static func terms(state: WorldState, case_id: String, previous: Dictionary, visited: bool) -> Dictionary:
	var supplies := state.resources.duplicate()
	supplies["gold"] = state.state_treasury
	if case_id == FIRST_CASE and not state.facts.has(SHIPMENT_FACT):
		return {
			"title": "Обоз с мукой у брода",
			"context": _shipment_context(state, visited),
			"options": {
				"escort": _option("Перевезти муку вьюками под охраной", {"gold": ESCORT_COST}, supplies),
				"reserve": _option("Выдать зерно со склада за рекой. Муку придержать до сверки", {"grain": FLOUR}, supplies),
				"hold": _option("Оставить обоз под навесом. Взять помощь местных пекарей")
			}
		}
	if case_id != LAST_CASE or previous.is_empty() or state.facts.has(REVIEW_FACT):
		return {}
	var options := {
		"public_hearing": _option("Собрать открытый разбор. Вызвать обоих писцов и плотника", {"gold": HEARING_COST}, supplies),
		"double_sign": _option("Вернуть воз. Впредь требовать две подписи при перегрузке"),
		"guild_bond": _option("Передать приём груза пекарскому цеху под его поручительство")
	}
	if visited:
		options["compare_receipts"] = _option("Принести обе весовые записи и сверить их при Дарене")
	return {"title": "Чья подпись за муку", "context": _review_context(state, previous, visited), "options": options}

static func choose(state: WorldState, case_id: String, choice_id: String, previous: Dictionary, visited: bool) -> String:
	var option: Dictionary = terms(state, case_id, previous, visited).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	if case_id == FIRST_CASE:
		return _choose_shipment(state, choice_id)
	if case_id == LAST_CASE:
		return _choose_review(state, choice_id, previous)
	return ""

static func visit_text(state: WorldState) -> String:
	var history: Dictionary = state.facts.get(SHIPMENT_FACT, {})
	var text := "Марта достаёт два листа. «Я взвесила муку до брода. Вот моя запись, а вот та, что принесли из-под навеса. На ней те же четыре клейма и тот же вес. Видишь помету плотника? Ось треснула, мешки перенесли на другой воз. Этой строки караул у себя не нашёл»."
	if history.get("choice") == "escort":
		text += " Марта кладёт рядом расписку пекарей за полученную муку."
	elif history.get("choice") in ["reserve", "hold"]:
		text += " Спорные мешки всё ещё под навесом. Листы можно будет предъявить на разборе."
	return text

static func closing_scene(previous: Dictionary, record: Dictionary) -> String:
	var text := ""
	match str(record.get("choice", "")):
		"public_hearing":
			text = "У ворот прибивают копию решения. Ремиг читает её по складам, ведя пальцем по строчке. Когда доходит до своего имени, просит писца сделать ещё одну копию для нанимателя."
		"double_sign":
			text = "У брода ждёт следующий воз. Караульный расписывается первым и подаёт перо возчику. Ремиг проезжает мимо с пустой телегой. Наниматель всё ещё удерживает его плату."
		"guild_bond":
			text = "На пустом столе у брода лежат цеховые весы. Старшина пекарей первым узнал, когда подойдёт следующий обоз. Караульный узнаёт это от него."
		"compare_receipts":
			text = "К вечеру Ремиг заезжает за платой. Наниматель сравнивает две копии и отсчитывает всё за неделю. Дарен велит подшить к книге ещё одну копию. «К следующей смене положите её у весов»."
	if previous.get("choice") == "hold" and not text.is_empty():
		text += " За рекой снова пекут каждый день. Соседи, которым не хватило хлеба в первую ночь, запомнили, кто с ними поделился."
	return text

static func _shipment_context(state: WorldState, visited: bool) -> String:
	var context := "Разлив снёс настил городского моста к пекарням на другом берегу. Торговцы попытались провезти четыре меры муки через брод. Там их остановил караул. В книге один воз, а на дороге другой. Мешки пока сухие."
	match str(state.facts.get("autumn_court_detail", "")):
		"guard_returned", "shift_register":
			context += " Караульный ссылается на порядок сверки, который вы ввели в сентябре."
		"guard_on_leave":
			context += " На посту сменщик. Прежнего караульного вы отстранили в сентябре."
	context += "\n\n«До темноты по одной вьючной лошади ещё пройдём, — говорит возчик Ремиг. — Телегу оставлю. Только дайте людей к броду»."
	context += " У Марты есть запас зерна на том берегу." if COURT_AUTHORITY.is_present(state, "granary_keeper") else " Княжеский запас есть на том берегу."
	context += " Если оставить обоз у караула и сохранить этот запас, местные пекари поделятся двумя мерами муки."
	if visited:
		context += " У вас есть весовые листы Марты с пометкой о перегрузке. Караул ещё не сверил их со своей книгой."
	return context

static func _review_context(state: WorldState, previous: Dictionary, visited: bool) -> String:
	var context := ""
	match str(previous.get("choice", "")):
		"escort":
			context = "Пекарни получили четыре меры муки на вьюках. Караул удержал пустой воз до проверки."
		"reserve":
			context = "Пекарям выдали четыре меры княжеского зерна. Воз и четыре меры купеческой муки остаются под навесом у брода."
		"hold":
			context = "Пекари поделились двумя мерами своих запасов. В первую ночь хлеба хватило не всем. Воз и четыре меры купеческой муки всё ещё под навесом."
	context += "\n\nРемиг просит вернуть воз и дать справку для нанимателя. Тот удержал плату за задержку. Начальник поста говорит, что его люди сверяли номер телеги, как велено."
	if previous.get("choice") == "escort":
		context += " Старшина пекарей предлагает поручиться за Ремига. Взамен просит доверить его цеху приём следующих обозов."
	else:
		context += " Старшина пекарей возьмёт этот груз под поручительство, если его цеху доверят приём и следующих обозов."
	if visited:
		context += " У Марты две записи с тем же весом и теми же клеймами. По ним можно проверить, что именно перегрузили."
	elif state.facts.get("new_rule") == "public_law":
		context += " Ремиг просит разобрать спор при старшинах, как вы разрешили после дела о печати."
	return context

static func _choose_shipment(state: WorldState, choice_id: String) -> String:
	var record := {"choice": choice_id, "merchant_delivered": 0, "reserve_dispatched": 0, "bakers_contributed": 0}
	var result := ""
	match choice_id:
		"escort":
			state.state_treasury -= ESCORT_COST
			record["merchant_delivered"] = FLOUR
			_react(state, "rural", 3, "Четыре меры купеческой муки дошли до пекарен до темноты.")
			_react(state, "guilds", 1, "Торговцы смогли сдать муку, сохранив спорную накладную для проверки.")
			result = "Лошадей вели по одной. Последние мешки попали к пекарям до темноты. Они расписались за четыре меры. Марек отдельно записал три монеты за людей и вьюки. Пустую телегу оставили караулу до проверки."
		"reserve":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - FLOUR
			record["reserve_dispatched"] = FLOUR
			_react(state, "rural", 2, "Пекари получили четыре меры зерна со склада на своём берегу.")
			_react(state, "military", 1, "Караул получил время сверить запись о телеге, пока пекари получили другой запас.")
			var clerk := "Марта отпустила" if COURT_AUTHORITY.is_present(state, "granary_keeper") else "Амбарный писец отпустил"
			result = "%s со склада четыре меры зерна. На том берегу их отвезли прямо к мельнице. Купеческую муку внесли в опись и оставили сухой под навесом. Ни мешки, ни телега через брод не пошли." % clerk
		"hold":
			record["bakers_contributed"] = BAKERS_SHARE
			_react(state, "rural", -2, "Двух мер от пекарей не хватило на все дворы до следующей выдачи.")
			_react(state, "guilds", -1, "Купеческий воз задержали на неделю. Пекари открыли собственные запасы.")
			result = "Пекари отмерили две меры из своих запасов и растопили одну печь. Когда у двери закончился хлеб, в очереди ещё стояли люди. Четыре меры из обоза остались под навесом. Казна ничего не потратила."
	state.facts[SHIPMENT_FACT] = record
	return result

static func _choose_review(state: WorldState, choice_id: String, previous: Dictionary) -> String:
	var record := {"choice": choice_id, "merchant_delivered": FLOUR, "driver_cleared": false, "register": ""}
	var result := ""
	match choice_id:
		"public_hearing":
			state.state_treasury -= HEARING_COST
			record["driver_cleared"] = true
			record["register"] = "public"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "guilds", 2, "Копию решения о задержке воза выдали при старшинах.")
			_react(state, "military", -1, "Начальнику поста пришлось объяснить пропуск записи при горожанах.")
			result = "Плотник показал треснувшую ось. Один писец подтвердил перегрузку, второй признал, что пропустил строку, когда переписывал список. Ремиг получил бумагу для нанимателя. Суд выбрал писца для разбора будущих споров. Две монеты ушли на вызов свидетелей."
		"double_sign":
			record["register"] = "joint"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "military", 2, "Караул сохранил досмотр. Смену телеги теперь вместе подтверждают караульный и возчик.")
			result = "Телегу вернули Ремигу. У брода положили новую книгу и оставили место для двух подписей. Писец прочитал ему копию приказа. «По следующему рейсу всё будет записано. По этому я не знаю, что сказать твоему хозяину»."
		"guild_bond":
			record["register"] = "guild"
			_react(state, "guilds", 3, "Пекарский цех получил право принимать муку у брода под своё поручительство.")
			_react(state, "military", -2, "Караул проверяет проезд, но доверяет весу по записи пекарского цеха.")
			result = "Старшина пекарей подписал поручительство и вернул Ремигу воз. «К нанимателю схожу с тобой. Завтра весы будут здесь». Дарен оставил караул у брода. Сколько муки приняли, ему теперь сообщает цех."
		"compare_receipts":
			record["driver_cleared"] = true
			record["register"] = "weight_receipt"
			_react(state, "guilds", 2, "Весовые записи подтвердили, что возчик сменил телегу без подмены груза.")
			_react(state, "military", 1, "Дарен получил независимую запись о грузе и сохраняет людей на посту.")
			result = "Дарен сверил клейма и вес на обоих листах. Помета плотника объяснила замену воза. Дарен заверил копию для нанимателя Ремига. Кто пропустил строку в книге ворот, он проверит в своей смене. Отныне караул подшивает отдельную весовую запись при каждой перегрузке."
	if previous.get("choice") != "escort":
		result += " Четыре меры задержанной муки наконец приняли пекари."
	state.facts[REVIEW_FACT] = record
	return result

static func _option(title: String, costs: Dictionary = {}, supplies: Dictionary = {}) -> Dictionary:
	var price := RESOURCE_PRICE.caption(costs)
	var shortage := RESOURCE_PRICE.shortfall(costs, supplies)
	return {
		"title": title if price.is_empty() else "%s · %s" % [title, price],
		"enabled": shortage.is_empty(),
		"reason": shortage
	}

static func _react(state: WorldState, faction_id: String, change: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, change, reason)
