extends RefCounted

const TITLE := "Кто принёс писцу грамоту"
const OPTIONS := {
	"release_on_summons": {"title": "Отпустить писца домой под расписку о явке", "enabled": true},
	"hold_for_hearing": {"title": "Оставить писца в караульной до очной ставки", "enabled": true}
}

static func terms(state: WorldState) -> Dictionary:
	var prior := str(state.facts.get("autumn_court_detail", ""))
	if prior not in ["sealed_review", "family_visit"] or state.facts.has("autumn_clerk_resolution"):
		return {}
	var context := ""
	if prior == "sealed_review":
		context = "Судья нашёл в закрытом списке имя писца Клима и запросил приказ о его задержании. В приказе сказано: он переписал распоряжение увести караул со склада. Рядом судья положил журнал канцелярии. Клим действительно принял грамоту. Кто её составил, в журнале не записали."
	else:
		context = "На свидании Клим объяснил сестре, за что его держат. «Ночью принесли приказ снять караул со склада. Я внёс его в книгу. Попроси Марека найти запись. Там стоит час, когда ко мне пришёл посыльный». Марек нашёл строку и показал её судье. Список задержанных остался у Дарена."
	context += "\n\nДарен привёл посыльного. Тот говорит, что забрал лист со стола и не видел, кто его положил. Дарен просит оставить Клима до очной ставки. Сестра готова отвезти брата домой и привести по первому вызову."
	return {"title": TITLE, "context": context, "options": OPTIONS.duplicate(true)}

static func choose(state: WorldState, choice_id: String) -> String:
	var choices: Dictionary = terms(state).get("options", {})
	if not choices.has(choice_id):
		return ""
	var daren := state.characters["daren"] as CharacterState
	if choice_id == "release_on_summons":
		state.facts["autumn_clerk_resolution"] = "released_on_summons"
		daren.remember(state.calendar.cycle, "autumn_clerk_released", "Вы отпустили писца Клима домой и оставили вызов на очную ставку.", {"trust": -2})
		(state.factions["guilds"] as FactionState).react(state.calendar.cycle, 2, "Семья Клима получила расписку о вызове и забрала его из караульной.")
		return "Клим подписал, что придёт по вызову. Сестра забрала копию. Дежурный отдал ему пояс и открыл дверь. К работе с приказами Клим пока не вернётся. Судья ещё должен выслушать его и посыльного вместе."
	state.facts["autumn_clerk_resolution"] = "held_for_hearing"
	daren.remember(state.calendar.cycle, "autumn_clerk_held", "Вы оставили Клима под стражей, пока судья не выслушает его и посыльного вместе.", {"respect": 1})
	(state.factions["military"] as FactionState).react(state.calendar.cycle, 1, "Стража сохранила надзор до очной ставки. Судья потребовал записать время слушания.")
	(state.factions["guilds"] as FactionState).react(state.calendar.cycle, -1, "Писца оставили в караульной, хотя книга подтверждает пока только приём грамоты.")
	return "Клим остался в караульной. Судья велел завтра привести Клима и посыльного в один зал. Сестре выдали записку с часом встречи. «Дайте ему знать, что я буду у дверей», — попросила она."
