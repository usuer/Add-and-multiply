class_name CampaignGuide
extends Resource

@export var intro_seen: bool = false
@export var prologue_seen: bool = false

func next_instruction(state: WorldState) -> String:
	var cycle := state.calendar.cycle
	if cycle > 5 or state.calendar.is_demo_complete():
		return ""
	var decision := state.opening_decision
	if decision.status != OpeningDecision.Status.RESOLVED:
		if decision.funeral_plan.is_empty():
			return "Откройте «Дела секретаря». Марек ждёт решения о похоронах."
		if decision.grain_response.is_empty():
			return "В канцелярии решите, сколько зерна отправить в деревни."
		return "Проверьте расходы в канцелярии и скрепите решение печатью."
	if cycle == 1:
		if state.opening_followup.status == OpeningFollowup.Status.AVAILABLE:
			var person := "Аделу" if state.opening_followup.actor_id == "spouse" else "Ладу"
			return "В канцелярии можно выслушать %s. Когда будете готовы, завершите период." % person
		return "Завершите период, чтобы увидеть первый ответ на ваши распоряжения."
	if "granary_roof" in state.story_timeline.available_events(cycle):
		return "В старом амбаре течь. Откройте «Дела секретаря», чтобы решить, что спасать."
	if state.grain_crisis.stage == GrainCrisis.Stage.REPORTED:
		return "Зайдите в «Амбары» и откройте «Управление местом», чтобы поручить проверку зерновых книг."
	if state.grain_crisis.stage == GrainCrisis.Stage.FINDINGS_READY:
		return "Откройте отчёт о зерне в управлении амбарами."
	return ""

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
