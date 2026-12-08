extends RefCounted

const RIVER_HOMES := preload("res://simulation/april_river_homes.gd")
const FIELDS := preload("res://simulation/may_fields.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "june_room_review"
const FACT := "june_housing"
const TITLE := "Ключи от комнаты на Речной улице"
const HOUSEHOLDS := RIVER_HOMES.HOUSEHOLDS

static func terms(state: WorldState) -> Dictionary:
	var homes: Dictionary = state.facts.get(RIVER_HOMES.FACT, {})
	var boundary: Dictionary = state.facts.get("june_boundary", {})
	if state.facts.has(FACT) or not boundary.get("settled", false) or homes.is_empty():
		return {}
	var context := ""
	var options := {}
	var inspected := _has_visit_note(state)
	if _returned_households(state, homes) == HOUSEHOLDS:
		context = "Обе семьи уже дома. На Речной улице просят решить, что держать в сухом городском сарае. Он рядом с водой: туда удобно свозить доски и жерди для быстрого ремонта. Хозяин мастерской готов платить за один отсек. Другие мастера просят оставить сарай общим."
		options = {
			"reserve_common_shed": _option("Сохранить сарай для общих ремонтных запасов"),
			"lease_shed_bay": _option("Сдать мастерской один отсек до осеннего торга")
		}
		if inspected:
			context += "\n\nПри осмотре вы проверили боковую дверь. Если разделить сарай, ремонтные запасы можно выдавать через отдельный вход."
			options["divide_shed_storage"] = _option("Открыть боковой вход и разделить склад между мастерскими и бригадой")
	else:
		context = _repair_context(homes)
		options = {
			"pay_river_carpenter": _option("Оплатить ремонт дома и принять работу при возчике", 4, state.state_treasury),
			"hire_for_public_shed": _option("Дать мастерской отсек сарая до осеннего торга в счёт ремонта дома"),
			"hall_until_harvest": _option("Поселить семью в доме при приходе до жатвы. Ремонт отложить")
		}
		if int(state.development.levels.get("housing", 0)) >= 2:
			context += "\n\nВ нижнем городе достроили жилые дома. В одном из них есть свободное жильё. Возчик готов переехать насовсем, если двор позволит ему заселиться раньше других просителей."
			options["assign_new_city_house"] = _option("Отдать семье жильё в новом доме нижнего города")
		if inspected:
			context += "\n\nУцелевшие балки, которые вы осмотрели во дворе, можно поставить вместо сгнивших. За работу мастер просит передать ему старое железо из дома."
			options["use_salvaged_beams"] = _option("Сменить опоры уцелевшими балками и отдать мастеру старое железо")
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var homes: Dictionary = state.facts.get(RIVER_HOMES.FACT, {})
	if homes.is_empty():
		return ""
	if _returned_households(state, homes) == HOUSEHOLDS:
		return "Возчик отодвигает пустую бочку, и за ней видна боковая дверь сарая. «Щеколду надо сменить, а дверь целая. Мастеров можно пускать через двор, а за досками пусть идут с улицы. Не будут телеги у одного входа толкаться»."
	return "Возчик подставляет к полатям табурет. Под крышей сарая лежат две балки, снятые ещё до паводка. Плотник простукивает их обухом. «Эти сухие. Поставлю вместо опор. Мне отдай только старые скобы из-под пола, а то железо нынче дорогое»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var homes: Dictionary = state.facts[RIVER_HOMES.FACT]
	var returned := _returned_households(state, homes)
	var old_workshop_room: bool = homes.get("temporary_until") == "end_may"
	var residence := "river_house"
	var plan := ""
	var temporary_until := ""
	var gain := 0
	var outstanding := ""
	var summary := ""
	var outcome := ""
	match choice_id:
		"reserve_common_shed":
			plan = "public_store"
			summary = "Обе семьи дома. Сарай оставили для бригады и общих запасов."
			outcome = "Для бригады расчистили оба отсека. Возчик повесил на крюк запасную связку жердей. «В следующий паводок за телегой до крепости ехать не придётся»."
			_react(state, "rural", 1, "Доски на случай паводка оставили у Речной улицы в общем доступе.")
		"lease_shed_bay":
			plan = "rented_bay"
			gain = 2
			temporary_until = "autumn_fair"
			outstanding = "Мастерская внесла две монеты за один отсек сарая. Вернуть отсек городу нужно к осеннему торгу."
			summary = "Обе семьи дома. Город получил две монеты за временную аренду отсека."
			outcome = "Хозяин мастерской пересчитал две монеты на пороге и унёс расписку. Общие доски сложили в соседнем отсеке. Старший бригады попросил вписать день, когда место вернут: к осеннему торгу."
			_react(state, "guilds", 1, "Мастерская заранее внесла плату за один отсек городского сарая.")
			_react(state, "rural", -1, "У ремонтной бригады осталась половина места под запас на случай паводка.")
		"divide_shed_storage":
			plan = "shared_storage"
			summary = "Обе семьи дома. Запасы и мастерские получили свои входы в общий сарай."
			outcome = "Мастер сменил щеколду на боковой двери. С улицы теперь выдают доски ремонтной бригаде, со двора работают мастера. Они сами записали вечернюю очередь и оставили место для одной телеги."
			_react(state, "guilds", 1, "Сарай оставили общим, с отдельным проходом для мастеров.")
			_react(state, "rural", 1, "У ремонтной бригады свой выход к запасам. Её не задерживает очередь мастерских.")
		"pay_river_carpenter":
			plan = "public_store"
			returned = HOUSEHOLDS
			summary = "Дом починили за счёт казны. Обе семьи вернулись на Речную улицу."
			outcome = "Плотник сменил опоры и при возчике прошёл по всему полу. Только потом получил четыре монеты. Возчик позвал семью: «Тащите сундук. На этот раз ключ от нашего дома»."
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "rural", 2, "Казна оплатила опоры повреждённого дома. Возчик и семья вернулись на Речную улицу.")
		"hire_for_public_shed":
			plan = "rented_bay"
			returned = HOUSEHOLDS
			temporary_until = "autumn_fair"
			outstanding = "Обе семьи дома. За ремонт мастерской дали один отсек сарая до осеннего торга. Тогда отсек снова должен стать общим."
			summary = "Обе семьи дома. Мастерская получила отсек в счёт работы, до осеннего торга."
			outcome = "Мастерская прислала двух плотников. Когда мастер принял новые опоры, возчик перенёс вещи домой. В книге у Марека одна оплата: мастерская до осеннего торга занимает один отсек, второй остаётся общим."
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "rural", 1, "Семья возчика вернулась домой после ремонта силами мастерской.")
			_react(state, "guilds", -1, "Отсек снова уступили одной мастерской. Остальным местом придётся делиться.")
		"hall_until_harvest":
			plan = "public_store"
			residence = "parish_house"
			temporary_until = "until_harvest"
			outstanding = "Опоры второго дома ещё не сменили. Семья принята в приходском доме до жатвы. На этот срок там меньше мест для приезжих."
			summary = "Одна семья дома, семья возчика в приходском доме до жатвы. Ремонт отложен."
			outcome = "Приход отдал семье комнату рядом с кладовой до жатвы. Лука сам перенёс туда лавку. «У себя они смогут растопить печь, когда пол укрепят. Паломников пока буду селить в общей горнице»."
			_react(state, "rural", -1, "У семьи есть сухая комната до жатвы. Свой дом возчик пока открыть не может.")
		"assign_new_city_house":
			plan = "public_store"
			residence = "lower_city_house"
			summary = "Семья переехала в готовый новый дом. Повреждённое жильё закрыли."
			outcome = "В нижнем городе возчик расписался за ключ и перевёз сундук. Следующему просителю велели ждать, пока освободится другое жильё. Плотник заколотил вход в старый дом, чтобы туда никто не полез. «Отсюда мне дальше к причалу, зато дети в сухом доме», — сказал возчик."
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "rural", 1, "Семье выделили уже построенное жильё. Дворы из общей очереди ждут следующего свободного дома.")
		"use_salvaged_beams":
			plan = "public_store"
			returned = HOUSEHOLDS
			summary = "Опоры заменили уцелевшими балками. Обе семьи дома, сарай остался общим."
			outcome = "Плотник сменил опоры уцелевшими балками, проверил пол и забрал старые скобы. Возчик впустил детей первым. «В печке холодно, зато своя. Сейчас растопим»."
			state.public_health = mini(100, state.public_health + 1)
			_react(state, "rural", 2, "Опоры заменили уцелевшим деревом. Возчик вернулся домой, сарай остался общим.")
	if old_workshop_room:
		outcome += "\n\nМайские условия закрыли отдельно: ключ от комнаты вернули хозяину, старое право на весь сарай погасили."
	var cost: Dictionary = option["cost"]
	state.state_treasury += gain - int(cost.get("gold", 0))
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"rent_received": gain,
		"returned": returned,
		"housed": HOUSEHOLDS,
		"residence": residence,
		"repair_pending": HOUSEHOLDS - returned,
		"workshop_claim_closed": old_workshop_room,
		"temporary_until": temporary_until,
		"shed_use": plan,
		"outstanding": outstanding,
		"summary": summary
	}
	return outcome

static func _returned_households(state: WorldState, homes: Dictionary) -> int:
	var fields: Dictionary = state.facts.get(FIELDS.FACT, {})
	return maxi(int(homes.get("households_returned", 0)), int(fields.get("river_households_returned", 0)))

static func _repair_context(homes: Dictionary) -> String:
	var opening := "Семья возчика всё ещё ждёт разрешения вернуться домой. В доме нужно заменить две опоры."
	if homes.get("temporary_until") == "end_may":
		opening = "В мае семья возчика жила у мастерской. Срок этой комнаты и временного права мастерской на городской сарай уже закончился. Семья вынесла вещи к соседям, а в собственном доме у них всё ещё негодные опоры."
	return opening + "\n\n«У соседей места на всех нет, — говорит возчик. — Дети спят у стены, сундук стоит во дворе. Скажите, куда нести его завтра». Плотник просит четыре монеты. Хозяин мастерской берётся прислать людей за один отсек сухого сарая до осеннего торга. Лука может приютить семью до жатвы, если ремонт пока оставить."

static func _has_visit_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("june_chapter", {})
	return not str(chapter.get("housing_note", "")).is_empty()

static func _option(title: String, gold: int = 0, available: int = 0) -> Dictionary:
	var cost := {"gold": gold} if gold > 0 else {}
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": available})
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
