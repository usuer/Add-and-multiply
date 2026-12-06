extends RefCounted

const HEARING := preload("res://simulation/december_hearing.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "gate_handover"
const FACT := "december_gate_handover"
const TITLE := "Ключ от речных ворот"
const EXTRA_WATCH_COST := 2

static func terms(state: WorldState) -> Dictionary:
	var hearing: Dictionary = state.facts.get(HEARING.FACT, {})
	if state.facts.has(FACT) or str(hearing.get("rule", "")) not in ["free_public", "fee_suspended", "optional_escort"]:
		return {}
	var options := {
		"extend_watch": _option("Оплатить дежурство у ворот: обычный проход ещё час после звона", EXTRA_WATCH_COST, state.state_treasury),
		"handover_at_gate": _option("Передавать ключ у ворот и сохранить часы прохода до звона"),
		"emergency_bell": _option("После звона звать дежурного колоколом только для срочной помощи")
	}
	var context := _context(str(hearing["rule"]))
	var chapter: Dictionary = state.facts.get("december_chapter", {})
	if not str(chapter.get("daren_note", "")).is_empty():
		options["pedestrian_wicket"] = _option("Оставить калитку для пеших ещё на час после звона")
		context += " Дарен показал калитку, которую может открыть пешим ночной часовой. Дополнительной смены для этого не нужно."
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var text := "Дарен показывает на плане калитку рядом с воротами. «Часовой и так остаётся тут после звона. Если велишь, пусть ещё час пропускает пеших через калитку. Ключ ему передадим на посту. Воз сюда не пролезет, а обе створки больших ворот одному не открыть»."
	match str(state.facts.get("daren_watch_repair", "")):
		"paired_posts":
			text += " «Ключ примем при обоих, при стражнике и дружиннике. Тут старый приказ в силе»."
		"retained_shifts":
			text += " «При передаче будут двое, как ты велел. Распишутся оба, даже за маленький ключ»."
	return text

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var hearing: Dictionary = state.facts[HEARING.FACT]
	var claim_evidence := str(hearing.get("evidence", "verbal_claim"))
	if hearing["rule"] == "fee_suspended":
		claim_evidence = "neighbor_heard_lantern"
	var access := ""
	var key_keeper := "gate_watch"
	var gold := int(option["gold"])
	var outcome := ""
	match choice_id:
		"extend_watch":
			access = "late_service"
			state.public_order = mini(100, state.public_order + 2)
			_react(state, "rural", 2, "Вечерним возам дали ещё час бесплатного прохода через речные ворота.")
			outcome = "За две монеты начальник караула поставил человека у ворот на дополнительный час. Уходящий отдаст ему ключ на месте. После вечернего звона люди и возы смогут пройти бесплатно ещё час."
		"handover_at_gate":
			access = "until_bell"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "guilds", 1, "Возчики знают, до какого часа ключ остаётся у речных ворот.")
			outcome = "Начальник караула переставил конец обхода. Сменщики теперь встречаются у ворот, где один отдаёт ключ другому. Проход бесплатный до звона. Поздним возам придётся ждать рассвета."
		"emergency_bell":
			access = "emergency_only"
			key_keeper = "guardhouse_watch"
			_react(state, "military", 1, "Ночной ключ у дежурного караульни. У ворот открывают только по срочному вызову.")
			outcome = "Днём сменщики передают ключ у ворот. После звона он у ночного дежурного в караульне. Для срочной помощи звонят в колокол и ждут, пока дежурный дойдёт. Обычные возы проходят утром. За открытие ворот платы нет."
		"pedestrian_wicket":
			access = "late_foot"
			state.public_order = mini(100, state.public_order + 1)
			_react(state, "rural", 1, "Те, кто идёт пешком, могут бесплатно пройти через калитку ещё час после звона.")
			outcome = "Ночному часовому оставили ключ от калитки. Пеших пропустят бесплатно ещё час после звона. Большие ворота закроют к звону, и поздним возам придётся ждать до утра."
	state.state_treasury -= gold
	state.facts[FACT] = {
		"choice": choice_id,
		"access": access,
		"key_keeper": key_keeper,
		"current_incident": "key_returned_early",
		"gold_spent": gold,
		"claim_open": bool(hearing.get("claim_open", true)),
		"claim_evidence": claim_evidence
	}
	return outcome

static func _context(rule: String) -> String:
	var text := "Вчера трое жителей возвращались домой за реку. Ворота заперли до вечернего звона, и им пришлось ждать на холоде. Дежурный унёс ключ в караульню, пока его сменщик ещё был на обходе. У ворот остался дозорный без ключа."
	match rule:
		"free_public":
			text += " Утром женщина, которой вы вернули монету, пришла с одним из троих. «Плату вчера не просили. Мы просто не могли пройти»."
		"fee_suspended":
			text += " К Мареку пришла соседка женщины, подавшей жалобу. Про ту монету она слышала слова «за фонарь», но не видела, кому её отдали. А вчера она сама стояла у запертых ворот. Денег с неё не требовали."
		"optional_escort":
			text += " Проводник тоже ждал у ворот с возчиками. «От спуска я их довёл. Ключей у меня нет, хоть плати мне, хоть нет». Кто тогда взял монету с жительницы, он не знает."
	text += "\n\nНачальник караула ждёт распоряжения: кто будет держать ключ и когда можно открывать ворота. Обычный проход остаётся бесплатным."
	return text

static func _option(title: String, gold: int = 0, treasury: int = 0) -> Dictionary:
	var cost := {"gold": gold}
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, {"gold": treasury})
	return {
		"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "gold": gold
	}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
