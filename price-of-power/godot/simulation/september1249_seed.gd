extends RefCounted

const HARVEST := preload("res://simulation/september1249_harvest.gd")
const CASE_ID := "september1249_seed_accounts"
const FACT := "september1249_seed"
const TITLE := "Кому и за что записали зерно"
const NEXT_PAYMENT := "fourth_october1249_week"
const HOUSEHOLD_SHARE_PER_FIELD := 2

static func terms(state: WorldState) -> Dictionary:
	var harvest: Dictionary = state.facts.get(HARVEST.FACT, {})
	if state.facts.has(FACT) or not harvest.get("finished", false):
		return {}
	var boundary: Dictionary = state.facts.get("june_boundary", {})
	var seed_due := _seed_due(state)
	var collectable := _available_return(harvest, seed_due)
	var context := "Марек оставил на столе осеннюю книгу. «Мешки по доле князя уже приняты. Теперь надо выдать дворам выписки, пока каждый может сверить свой вес»."
	var options := {}
	if seed_due > 0:
		context += " По майским распискам вернуть нужно %d мер семенного зерна. Княжеская доля с урожая в этот долг не входит." % seed_due
		if collectable > 0:
			context += " Старосты готовы вернуть часть из уже учтённого урожая, оставив дворам запас на осень."
			options["collect_seed_installment"] = _option("Принять зерно по майским распискам, оставив дворам запас")
		else:
			context += " После обмера и княжеской доли лишнего зерна у дворов пока нет."
		options["defer_seed_balance"] = _option("Оставить всё зерно у дворов и назначить новый срок возврата")
	context += _land_context(boundary)
	options["seal_local_roll"] = _option("Выдать старостам отдельные выписки по каждому двору")
	options["send_fair_extract"] = _option("Передать на торг общую выписку по весу без имён дворов")
	if _has_note(state):
		context += "\n\nМирон собрал старост и может сверить обе книги при свидетелях."
		options["witness_common_roll"] = _option("Сверить вес и расписки вместе со старостами у рыночных весов")
	return {"title": TITLE, "context": context, "options": options}

static func visit_text(state: WorldState) -> String:
	var seed_due := _seed_due(state)
	var words := "Мирон кладёт на прилавок две выписки. «Пусть каждый староста встанет рядом со своей строкой. Что привезли, отметим отдельно от того, что отдали в амбар. У весов всё видно, не придётся неделю ходить в канцелярию по одному»."
	if seed_due > 0:
		words += " Он показывает на майские листы. «И возврат семян запишем рядом. Иначе зимой опять спросят, за какой мешок вы уже расписались»."
	return words

static func choose(state: WorldState, choice_id: String) -> String:
	var option: Dictionary = terms(state).get("options", {}).get(choice_id, {})
	if not option.get("enabled", false):
		return ""
	var harvest: Dictionary = state.facts[HARVEST.FACT]
	var boundary: Dictionary = state.facts.get("june_boundary", {})
	var seed_due := _seed_due(state)
	var repaid := 0
	var witnessed := false
	var fair_extract := false
	var outcome := ""
	match choice_id:
		"collect_seed_installment":
			repaid = _available_return(harvest, seed_due)
			outcome = "Гаврила привёз мешки по майским распискам. При старостах писарь зачёл их как возврат семян и выдал расписки дворам."
		"defer_seed_balance":
			outcome = "Марек вписал новый срок в обе копии. «Пусть держат зерно у себя до холодов. Обратно с пустым возом я никого не пошлю», — говорит Гаврила."
		"seal_local_roll":
			outcome = "Писарь раздал выписки старостам по дворам. Теперь хозяин сможет сверить свой вес дома, если привезённые в город мешки в книге запишут иначе."
		"send_fair_extract":
			fair_extract = true
			outcome = "У весов на торгу вывесили общий вес принятого зерна. Имена дворов оставили в книге Марека. Пекари подходят и прикидывают, сколько мешков ещё можно ждать."
		"witness_common_roll":
			witnessed = true
			fair_extract = true
			repaid = _available_return(harvest, seed_due)
			outcome = "Мирон дождался, пока старосты пройдут по всем строкам. «Теперь каждая цифра в двух книгах одна и та же». Старосты подписали листы, и писарь вывесил выписку у весов."
	var remaining := seed_due - repaid
	if repaid > 0:
		state.resources["grain"] = int(state.resources.get("grain", 0)) + repaid
		outcome += " Возвращено мер семенного зерна — %d из %d." % [repaid, seed_due]
	if remaining > 0:
		outcome += " Невозвращённый остаток — %d мер. Его назначили к последней неделе октября." % remaining
	var share_due: bool = boundary.get("shared_harvest_due", false)
	var return_due: bool = boundary.get("grazing_return_due", false)
	if share_due:
		outcome += "\n\nУ спорного ряда писарь при обоих дворах отмерил доли Ивы и Левона, как договаривались в июне."
		if boundary.get("crop_credit_complete", false):
			outcome += " Прежде чем мерить, он открыл лист с уже зачтёнными сменами у канавы."
	if return_due:
		outcome += "\n\nПоследний посев сняли. Староста убрал временную огородку и открыл общий выгон."
	if witnessed:
		state.public_order = mini(100, state.public_order + 1)
	var summary := "Учёт урожая закрыли по общему обмеру." if witnessed else "Выписки сверили по осенней книге."
	if seed_due > 0:
		summary += " По майскому займу вернули %d из %d мер." % [repaid, seed_due]
	if share_due:
		summary += " Спорный урожай поделили между двумя дворами."
	if return_due:
		summary += " Выгон снова общий."
	var faction := "guilds" if choice_id == "send_fair_extract" else "rural"
	(state.factions[faction] as FactionState).react(state.calendar.cycle, 2 if witnessed else 1, summary)
	state.facts[FACT] = {
		"choice": choice_id,
		"paid": {},
		"seed_due": seed_due,
		"seed_repaid": repaid,
		"remaining_seed_due": remaining,
		"deadline": NEXT_PAYMENT if remaining > 0 else "",
		"shared_harvest_settled": share_due,
		"grazing_returned": return_due,
		"public_register": witnessed,
		"fair_extract": fair_extract,
		"summary": summary
	}
	return outcome

static func _seed_due(state: WorldState) -> int:
	var spring: Dictionary = state.facts.get("may_fields", {})
	return maxi(0, int(spring.get("loan_groups", 0))) if spring.get("loan_due", "") == "autumn_measure" else 0

static func _available_return(harvest: Dictionary, due: int) -> int:
	var household_stock := int(harvest["fields_measured"]) * HOUSEHOLD_SHARE_PER_FIELD
	var surplus := int(harvest["crop_measured"]) - int(harvest["crown_grain"]) - household_stock
	return clampi(surplus, 0, due)

static func _land_context(boundary: Dictionary) -> String:
	var text := ""
	if boundary.get("shared_harvest_due", false):
		text += " Ива с Левоном уже сложили снопы со спорного ряда отдельно. Ждут, пока писарь отмерит доли по июньскому уговору."
	if boundary.get("grazing_return_due", false):
		text += " С выгона сняли последние снопы. Староста ждёт распоряжения снять огородку и вернуть туда стадо."
	return text

static func _has_note(state: WorldState) -> bool:
	var chapter: Dictionary = state.facts.get("september1249_chapter", {})
	return not str(chapter.get("seed_note", "")).is_empty()

static func _option(title: String) -> Dictionary:
	return {"title": title, "enabled": true, "reason": "", "cost": {}}
