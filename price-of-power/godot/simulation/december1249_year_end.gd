extends RefCounted

const FUEL := preload("res://simulation/december1249_fuel.gd")
const BREAD := preload("res://simulation/december1249_bread.gd")
const TESTIMONY := preload("res://simulation/december1249_testimony.gd")
const RESOURCE_PRICE := preload("res://simulation/resource_price.gd")
const CASE_ID := "december1249_final_council"
const FACT := "december1249_year_end"
const TITLE := "Последний совет года"
const LOCAL_DUE := "first_january_week"
const CHANCERY_DUE := "second_january_week"
const FAMILY_ROOM_COST := 1

static func terms(state: WorldState) -> Dictionary:
	if state.facts.has(FACT) or not state.facts.get(TESTIMONY.FACT, {}).has("choice"):
		return {}
	var current := _winter_needs(state)
	var grain := maxi(0, int(state.resources.get("grain", 0)))
	var available := {"gold": state.state_treasury, "grain": grain}
	var options := {
		"public_winter_account": _option("Оплатить копии зимней ведомости и сверять её при старостах", {"gold": 1}, available),
		"appoint_village_deputies": _option("Поручить выборным вести очередь и приносить в канцелярию расписки")
	}
	var to_issue := mini(2, mini(grain, int(current["bread_groups_total"]) - int(current["bread_groups_served"])))
	if to_issue > 0:
		options["small_winter_issue"] = _option("Отмерить зерно на хлеб семьям, которые ещё ждут", {"grain": to_issue}, available)
	if int(current["winter_housing_pending"]) > 0:
		options["fund_winter_lodging"] = _option("Снять тёплую комнату до весны для одной семьи", {"gold": 2}, available)
		var chapter: Dictionary = state.facts.get("december1249_chapter", {})
		if not str(chapter.get("ending_note", "")).is_empty():
			var room := _option("Отдать семье комнату над дворцовой кухней до весны · 1 семейная монета")
			if state.family_treasury < FAMILY_ROOM_COST:
				room["enabled"] = false
				room["reason"] = "В семейной казне нужна одна монета на дрова и постель."
			options["open_family_guest_room"] = room
	var context := _context(current, options)
	if options.has("fund_winter_lodging") and state.facts.get("family_security") in ["country_cloister", "breached"]:
		context += " После тревоги в детской Адела с детьми осталась за городом."
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var current := _winter_needs(state)
	if int(current["winter_housing_pending"]) > 0:
		return "Адела садится рядом. «Милица отнесла к кухне одеяло. Там девочка вчера заснула на лавке, пока её мать ждала Луку. Над кухней пустует гостевая комната. Одну семью я могу туда поселить до весны. На постель и дрова надо взять монету из наших денег. Гостей пока посадим в малой зале»."
	return "Адела прикрывает ставни. «Лука передал, что последняя семья из осеннего списка уже в тепле. Милица понесла к кухне одеяло и удивилась, что там никого нет. Я попросила её оставить его у повара. Может, пригодится тому, кто придёт позже»."

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var current := _winter_needs(state)
	var cost: Dictionary = option["cost"]
	var issued := int(cost.get("grain", 0))
	var housed := 0
	var family_paid := 0
	var mode := "village_deputies"
	var due := LOCAL_DUE
	var scene := ""
	var outcome := ""
	match choice_id:
		"public_winter_account":
			mode = "public_account"
			due = CHANCERY_DUE
			_react(state, "rural", 2, "Старосты получили копии зимней ведомости с тем, кто получил помощь и кто её ждёт.")
			state.public_order = mini(100, state.public_order + 2)
			outcome = "За монету писцы сделали копии зимней ведомости. Старосты сверили приёмку хлеба и список ночлега. Марек назначил следующую сверку на вторую неделю января. Выдачу по старому обозу ведут в отдельной книге."
			scene = "Гаврила складывает свой лист вдвое. «Отнесу домой. У нас за столом двое читать умеют, вслух прочтём». Марек оставляет ему ещё одну копию для соседей."
		"appoint_village_deputies":
			_react(state, "rural", 1, "Выборные от улиц ведут очередь и принесут первую сверку зимних списков в начале января.")
			outcome = "Улицы назначили выборных. Они перепишут очередь и принесут расписки в канцелярию в первую неделю января. Марек попросил жильцов показать записи тем, кто ночует далеко от амбара."
			scene = "У двери амбара выборная прижимает лист к доске. «Говори, с какого ты двора. Я тебя потом сама найду, если крик с площади не услышишь»."
		"small_winter_issue":
			mode = "chancery_relief"
			due = CHANCERY_DUE
			current["bread_groups_served"] = int(current["bread_groups_served"]) + issued
			state.public_health = mini(100, state.public_health + issued)
			_react(state, "rural", 2, "Очередь на хлеб стала короче после дополнительной выдачи из общего амбара.")
			var households := "две семьи" if issued == 1 else "четыре семьи"
			outcome = "Пекари приняли %s из общего амбара. К вечеру хлеб получили ещё %s из списка. Принятое подтвердили при выборных. Марек назначил общую сверку на вторую неделю января." % [RESOURCE_PRICE.caption(cost), households]
			scene = "У пекарни мальчик держит корзину обеими руками. «Я могу донести сам», — говорит он. Пекарь поправляет крышку и открывает следующую запись."
		"fund_winter_lodging":
			mode = "chancery_relief"
			due = CHANCERY_DUE
			housed = 1
			current["winter_housing_pending"] = int(current["winter_housing_pending"]) - housed
			_react(state, "rural", 2, "Для одной семьи сняли тёплую комнату до весны.")
			state.public_health = mini(100, state.public_health + 1)
			outcome = "Хозяйка приняла две монеты за комнату до весны. Марек отметил семью в списке жильцов и назначил следующую общую сверку на вторую неделю января."
			scene = "Хозяйка ставит у порога чугунок и протягивает ключ. «Ставни заедают. Утром позовите меня, покажу». На лестнице уже слышно, как дети спорят, куда поставить валенки."
		"open_family_guest_room":
			mode = "chancery_relief"
			due = CHANCERY_DUE
			housed = 1
			family_paid = FAMILY_ROOM_COST
			current["winter_housing_pending"] = int(current["winter_housing_pending"]) - housed
			_react(state, "rural", 2, "Одна семья получила комнату над дворцовой кухней до весны.")
			state.public_health = mini(100, state.public_health + 1)
			var adela := state.characters.get("spouse") as CharacterState
			if adela != null:
				adela.remember(state.calendar.cycle, FACT, "Вы вместе открыли семейную гостевую для жильцов, которым было негде зимовать.", {"trust": 2})
			outcome = "Адела взяла монету из семейной казны на дрова и постель. Марек вписал одну семью в дом над кухней до весны. С остальными хозяевами он сверится во вторую неделю января."
			scene = "Милица держит дверь, пока Адела заносит одеяло. «Им его сегодня отдать?» — спрашивает она. Из-за двери отзывается женщина: «Если можно, мы уже сегодня останемся»."
	state.state_treasury -= int(cost.get("gold", 0))
	state.family_treasury -= family_paid
	if issued > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) - issued
	var testimony: Dictionary = state.facts[TESTIMONY.FACT]
	var summary := _summary(current)
	var open_grain := int(state.resources.get("grain", 0))
	var sealed := state.winter_grain_remaining()
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": cost.duplicate(),
		"summary": summary,
		"closing_scene": scene + "\n\n" + summary + " " + _archive_note(testimony),
		"bread_groups_served": current["bread_groups_served"],
		"bread_groups_total": current["bread_groups_total"],
		"warm_groups_served": current["warm_groups_served"],
		"warm_groups_total": current["warm_groups_total"],
		"grain_issued": issued,
		"open_grain_remaining": open_grain,
		"winter_reserved_remaining": sealed,
		"repair_pending": current["repair_pending"],
		"bakeries_operating": current["bakeries_operating"],
		"winter_housing_pending": current["winter_housing_pending"],
		"bread_hearing_open": current["bread_hearing_open"],
		"bread_hearing_closed_in_december": current["bread_hearing_closed_in_december"],
		"households_housed": housed,
		"family_gold_paid": family_paid,
		"account_mode": mode,
		"account_due": due,
		"review_due": testimony.get("review_due", "")
	}
	if open_grain == 0 and sealed == 0:
		state.facts[FACT]["closing_scene"] += " К концу совета оба отсека амбара пусты."
	return outcome + "\n\n" + summary

static func closing_scene(state: WorldState) -> String:
	return str(state.facts.get(FACT, {}).get("closing_scene", ""))

static func _winter_needs(state: WorldState) -> Dictionary:
	var fuel: Dictionary = state.facts.get(FUEL.FACT, {})
	var bread: Dictionary = state.facts.get(BREAD.FACT, {})
	var lodging: Dictionary = state.facts.get("november1249_lodging", {})
	var october: Dictionary = state.facts.get("october1249_winter", {})
	var november_hearing: Dictionary = state.facts.get("november1249_hearing", {})
	var closed_in_december := bool(bread.get("prior_hearing_closed", false))
	var total := maxi(0, int(bread.get("bread_groups_total", 0)))
	var warm_total := maxi(0, int(fuel.get("warm_groups_total", 0)))
	return {
		"bread_groups_served": clampi(int(bread.get("bread_groups_served", 0)), 0, total),
		"bread_groups_total": total,
		"warm_groups_served": clampi(int(fuel.get("warm_groups_served", 0)), 0, warm_total),
		"warm_groups_total": warm_total,
		"repair_pending": bool(fuel.get("repair_pending", false)),
		"bakeries_operating": int(fuel.get("bakeries_operating", 0)),
		"winter_housing_pending": maxi(0, int(lodging.get("winter_housing_pending", october.get("winter_housing_pending", 0)))),
		"bread_hearing_open": bool(november_hearing.get("hearing_open", false)) and not closed_in_december,
		"bread_hearing_closed_in_december": closed_in_december
	}

static func _context(current: Dictionary, options: Dictionary) -> String:
	var text := "В последний вечер года Гаврила ждёт у стола с зимними списками. «Мне завтра по дворам идти. Кого звать за хлебом, а кому ещё искать ночлег?» Марек просит утвердить январскую сверку."
	text += "\n\n" + _summary(current)
	if options.has("small_winter_issue"):
		text += " У пекарей ещё есть время на одну выдачу из свободного амбарного зерна."
	if options.has("fund_winter_lodging"):
		text += " Хозяйка дома над воротами готова принять одну семью до весны за две монеты."
	if options.has("open_family_guest_room"):
		text += " Адела предложила отдать одну комнату над дворцовой кухней."
	return text

static func _summary(current: Dictionary) -> String:
	var text := "Хлеб получили %d из %d семей декабрьского списка. Согреться у печей смогли жители %d из %d улиц." % [
		int(current["bread_groups_served"]) * BREAD.HOUSEHOLDS_PER_GROUP,
		int(current["bread_groups_total"]) * BREAD.HOUSEHOLDS_PER_GROUP,
		int(current["warm_groups_served"]), int(current["warm_groups_total"])]
	if int(current["winter_housing_pending"]) > 0:
		text += " Семей, которым ещё нужно жильё до весны, — %d." % int(current["winter_housing_pending"])
	if current["repair_pending"]:
		text += " Ноябрьский дымоход ещё ждёт ремонта."
	if current["bread_hearing_open"]:
		text += " Жалоба на октябрьскую выдачу по-прежнему у судей."
	elif current["bread_hearing_closed_in_december"]:
		text += " Разбор октябрьской выдачи закончен при раздатчике."
	return text

static func _archive_note(testimony: Dictionary) -> String:
	if testimony.get("record_corrected", false):
		return "В книге старой выдачи теперь стоит отметка о противоречии. Кто распорядился грузом после разгрузки, всё ещё неизвестно."
	if testimony.get("excerpt_published", false):
		return "Старосты увезли подтверждённую выписку о старом обозе. Остальная часть дела остаётся у Марека."
	return "Следующую сверку по старому обозу ждут во вторую неделю января."

static func _option(title: String, cost: Dictionary = {}, available: Dictionary = {}) -> Dictionary:
	var caption := RESOURCE_PRICE.caption(cost)
	var shortage := RESOURCE_PRICE.shortfall(cost, available)
	return {"title": title if caption.is_empty() else "%s · %s" % [title, caption],
		"enabled": shortage.is_empty(), "reason": shortage, "cost": cost}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	(state.factions[faction_id] as FactionState).react(state.calendar.cycle, amount, reason)
