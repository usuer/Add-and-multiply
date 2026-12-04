class_name CampaignGuide
extends Resource

@export var intro_seen: bool = false
@export var prologue_seen: bool = false

func next_step(state: WorldState) -> Dictionary:
	var cycle := state.calendar.cycle
	if cycle > 5 or state.calendar.is_demo_complete():
		return {}
	var decision := state.opening_decision
	if decision.status != OpeningDecision.Status.RESOLVED:
		if decision.funeral_plan.is_empty():
			return _step("Марек ждёт решения о похоронах. Затем вы решите, как помочь деревням.", "К первым решениям", "secretary")
		if decision.grain_response.is_empty():
			return _step("Похороны выбраны. Решите, сколько зерна отправить в деревни.", "К первым решениям", "secretary")
		return _step("Выберите, откуда оплатить расходы, и скрепите оба решения печатью.", "К первым решениям", "secretary")
	if cycle == 1:
		if state.can_govern() and state.opening_followup.status == OpeningFollowup.Status.AVAILABLE:
			if state.opening_followup.actor_id == "spouse":
				return _step("Адела хочет поговорить о расходах семьи. Разговор можно отложить.", "Поговорить с Аделой", "secretary")
			return _step("Лада ждёт вашего ответа о деревнях. Разговор можно отложить.", "Поговорить с Ладой", "secretary")
		return _step("Один период — треть месяца. Завершите его, чтобы увидеть сводку и узнать, дошла ли помощь.", "Завершить первый период", "advance")
	if "granary_roof" in state.story_timeline.available_events(cycle):
		return _step("В старом амбаре течь. Марек ждёт вашего решения.", "К делу о протечке", "roof")
	if state.grain_crisis.stage == GrainCrisis.Stage.REPORTED:
		return _step("В амбаре можно поручить проверку запасов и узнать, почему деревням не хватает зерна.", "К проверке зерна", "granary")
	if state.grain_crisis.stage == GrainCrisis.Stage.FINDINGS_READY:
		return _step("Проверка запасов завершена. Отчёт ждёт в амбаре.", "К отчёту о зерне", "granary")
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
