class_name CampaignGuide
extends Resource

@export var intro_seen: bool = false
@export var prologue_seen: bool = false

func next_step(state: WorldState) -> Dictionary:
	var cycle := state.calendar.cycle
	if state.calendar.is_demo_complete():
		return {}
	if not state.can_govern():
		var caption := "Завершить первый период" if cycle == 1 else "Завершить период"
		return _step("Князь пока болен. Завершите период, чтобы дать ему время восстановиться.", caption, "advance")
	if cycle > 5:
		return {}
	var decision := state.opening_decision
	if decision.status != OpeningDecision.Status.RESOLVED:
		if decision.funeral_plan.is_empty():
			return _step("Марек ждёт решения о похоронах.", "К первым решениям", "secretary")
		if decision.grain_response.is_empty():
			return _step("Гаврила ждёт ответа. Решите, какую помощь получат деревни.", "К первым решениям", "secretary")
		return _step("Выберите, кто оплатит расходы, и скрепите решения печатью.", "К первым решениям", "secretary")
	if cycle == 1:
		if state.opening_followup.status == OpeningFollowup.Status.AVAILABLE:
			if state.opening_followup.actor_id == "spouse":
				return _step("Адела хочет поговорить о расходах семьи. Разговор можно отложить.", "Поговорить с Аделой", "secretary")
			return _step("Лада хочет обсудить помощь деревням. Разговор можно отложить.", "Поговорить с Ладой", "secretary")
		return _step("При переходе пройдёт около десяти дней. В сводке будет видно, что стало с первыми распоряжениями.", "Завершить первый период", "advance")
	if "granary_roof" in state.story_timeline.available_events(cycle):
		if not state.conversations.case_for_story_event("granary_keeper", state, "granary_roof").is_empty():
			return _step("В старом амбаре течёт крыша. Марта покажет, что под угрозой.", "К делу о протечке", "roof")
		return _step("В старом амбаре течёт крыша. Распоряжение можно отдать через канцелярию.", "К делу о протечке", "roof")
	if state.grain_crisis.stage == GrainCrisis.Stage.REPORTED:
		return _step("В управлении амбаром можно поручить проверку недостачи.", "К проверке зерна", "granary")
	if state.grain_crisis.stage == GrainCrisis.Stage.FINDINGS_READY:
		return _step("Проверка недостачи завершилась. В управлении амбаром ждёт отчёт.", "К отчёту о зерне", "granary")
	return {}

func _step(text: String, caption: String, action: String) -> Dictionary:
	return {"text": text, "caption": caption, "action": action}

func objectives(state: WorldState) -> Array[Dictionary]:
	return [
		{"title": "Принять первое составное решение", "done": state.opening_decision.status == OpeningDecision.Status.RESOLVED},
		{"title": "Поручить проверку зерновых книг", "done": state.grain_crisis.stage != GrainCrisis.Stage.REPORTED},
		{"title": "Разобрать первое городское происшествие", "done": state.story_timeline.resolved.has("granary_roof")},
		{"title": "Укомплектовать одну вакансию совета", "done": not state.council.appointment_history.is_empty()}
	]

func completed_count(state: WorldState) -> int:
	var result := 0
	for objective: Dictionary in objectives(state):
		if bool(objective["done"]): result += 1
	return result

func to_data() -> Dictionary:
	return {"intro_seen": intro_seen, "prologue_seen": prologue_seen}

func load_data(data: Dictionary) -> void:
	intro_seen = bool(data.get("intro_seen", false))
	prologue_seen = bool(data.get("prologue_seen", false))
