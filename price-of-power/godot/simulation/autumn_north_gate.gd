extends RefCounted

const TITLE := "Северные ворота осенью"
const STORAGE_COST := 2
const SHELTER_GRAIN := 2

static func terms(state: WorldState) -> Dictionary:
	var facts := state.facts
	if facts.has("autumn_gate_detail"):
		return {}
	var followup := str(facts.get("north_gate_followup", ""))
	var relief := str(facts.get("north_gate_relief", ""))
	if relief == "missed":
		var shortage := "В амбаре меньше двух мер зерна." if int(state.resources.get("grain", 0)) < SHELTER_GRAIN else ""
		return {
			"title": TITLE,
			"context": "В августе караул ждал вашего распоряжения и не пропустил ни семьи, ни обоз. Возчики возвращаются к воротам в последний раз. Если сегодня муку не примут, они отвезут её на соседний торг. У Лады остался список людей, которые ночуют под навесом. Писарь один: либо сейчас сверит груз, либо уедет с Ладой записывать семьи в сторожевом дворе.",
			"options": {
				"late_cargo": _option("Принять обоз после сверки и оставить семьи ждать допуска"),
				"late_shelter": _option("Разместить семьи в сторожевом дворе · 2 меры зерна", shortage)
			}
		}
	if followup == "cargo_on_hold" and relief != "cargo":
		var shortage := "В казне меньше двух монет." if state.state_treasury < STORAGE_COST else ""
		return {
			"title": TITLE,
			"context": "Мука всё ещё под навесом. В книге заставы стоит имя первого возчика. Его напарник говорит, что сменил его на переправе. Покупатель приехал со своей половиной накладной и просит их обоих подойти к весам. Возчики согласны ждать в сухом складе, если двор оплатит место и даст им копию описи.",
			"options": {
				"cargo_admitted": _option("Сверить накладные при обоих возчиках и принять муку"),
				"cargo_stored": _option("Оставить муку под частной описью · 2 монеты за хранение", shortage)
			}
		}
	if followup != "families_waiting" and not (followup.is_empty() and relief == "cargo"):
		return {}
	var shortage := "В амбаре меньше двух мер зерна." if int(state.resources.get("grain", 0)) < SHELTER_GRAIN else ""
	var context := "Муку уже приняли в городской амбар. У нескольких семей всё ещё нет пропусков. Староста из северного квартала предлагает записать имена и адреса тех, кто готов принять людей на неделю. Лада может устроить выдачу хлеба и снаружи, пока писарь ищет поручителей."
	var supplies := "Дать хлеб семьям во внешнем дворе · 2 меры зерна"
	match str(facts.get("north_shelter_result", "")):
		"parish_homes":
			context = "Муку уже приняли в городской амбар. Семьи ночуют у приходских хозяев, но за лекарством и работой им всё ещё нужен пропуск в город. Староста предлагает выписать недельные пропуска по адресам хозяев. Лада готова развезти хлеб по тем же адресам, если допуск придётся отложить."
			supplies = "Отвезти хлеб по приходским адресам · 2 меры зерна"
		"outer_yard":
			context = "Семьи уже ночуют в сторожевом дворе. «Сегодня у нас хлеб есть, — говорит Лада. — На следующие дни надо решить». Староста нашёл в городе дворы, готовые принять семьи на неделю под запись. Можно впустить людей по именным пропускам или пополнить запас хлеба в сторожевом дворе."
			supplies = "Пополнить запас хлеба в сторожевом дворе · 2 меры зерна"
	return {
		"title": TITLE,
		"context": context,
		"options": {
			"families_admitted": _option("Выдать именные пропуска на неделю под поручительство"),
			"families_supplied": _option(supplies, shortage)
		}
	}

static func choose(state: WorldState, choice_id: String) -> String:
	var options: Dictionary = terms(state).get("options", {})
	var option: Dictionary = options.get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var result := ""
	match choice_id:
		"late_cargo":
			state.resources["grain"] = int(state.resources.get("grain", 0)) + StoryTimeline.NORTH_GATE_FLOUR
			_react(state, "guilds", 2, "Купцы успели сдать муку после сверки накладных.")
			_react(state, "rural", -2, "Семьи снова встретили ночь у закрытых ворот.")
			result = "Писарь сверил накладные с книгой заставы. Четыре меры муки приняли в амбар до отъезда возчиков. К вечеру караул закрыл ворота. Лада пересчитала людей под навесом и попросила утром прислать кого-нибудь для записи в сторожевом дворе."
		"late_shelter":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - SHELTER_GRAIN
			state.facts["north_shelter_result"] = "outer_yard"
			_react(state, "rural", 3, "Караул записал семьи. Они получили кров и муку для хлеба.")
			_react(state, "guilds", -1, "Возчикам пришлось увезти муку на другой торг после второй задержки.")
			result = "Писарь сверил список Лады. В сторожевом дворе развели огонь и выдали две меры зерна пекарям. Возчики ждать не стали: свернули с дороги к городу и повезли муку на соседний торг. Семьи ночуют под крышей, пропуска в город им ещё не выписали."
		"cargo_admitted":
			state.resources["grain"] = int(state.resources.get("grain", 0)) + StoryTimeline.NORTH_GATE_FLOUR
			_react(state, "guilds", 2, "Купцы увидели запись о смене возчика и приняли результат досмотра.")
			result = "Первый возчик узнал телегу и подтвердил, кому передал упряжь. Край принесённой покупателем накладной совпал с обрывком, который хранился у обоза. Писарь внёс смену возчика в книгу. После досмотра четыре меры муки приняли в амбар."
		"cargo_stored":
			state.state_treasury -= STORAGE_COST
			_react(state, "guilds", 1, "Возчики получили копию описи и сухое место для груза до повторной проверки.")
			result = "Возчики и покупатель расписались на двух копиях описи. Две монеты заплатили за место в сухом частном складе. Мука осталась у хозяев груза. Писарь попросил обе стороны принести исправленную накладную перед выдачей."
		"families_admitted":
			_react(state, "rural", 3, "Семьям, за которых поручились местные хозяева, выдали недельные пропуска.")
			result = "Караульный вписал в пропуска имена и адреса. Хозяева подписали, кого принимают у себя. У ворот мать спросила, можно ли теперь дойти с сыном до лекаря. Писарь показал ей дату на листе: до конца недели этого пропуска хватит."
		"families_supplied":
			state.resources["grain"] = int(state.resources.get("grain", 0)) - SHELTER_GRAIN
			_react(state, "rural", 2, "Семьям отпустили хлеб из княжеского запаса на время проверки.")
			if state.facts.get("north_shelter_result") == "parish_homes":
				result = "Из амбара выдали две меры зерна. Лада велела развезти хлеб по приходским адресам. Пропусков ещё нет. У хозяйки последнего двора она оставила срок, когда вернётся писарь за именами поручителей."
			else:
				result = "Лада велела отвезти две меры зерна к пекарям и раздать хлеб по списку. Во внешнем дворе поставили ещё две скамьи для семей. Писарь оставил книгу допуска открытой: за частью людей ещё никто не поручился."
	state.facts["autumn_gate_detail"] = choice_id
	return result

static func _option(title: String, reason: String = "") -> Dictionary:
	return {"title": title, "enabled": reason.is_empty(), "reason": reason}

static func _react(state: WorldState, faction_id: String, amount: int, reason: String) -> void:
	var faction := state.factions[faction_id] as FactionState
	faction.react(state.calendar.cycle, amount, reason)
