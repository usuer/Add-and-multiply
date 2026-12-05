extends RefCounted

const COUNCIL_VERDICT := preload("res://simulation/council_verdict.gd")
const NIGHT_ORDERS := preload("res://simulation/night_orders.gd")
const FAMILY_CORRESPONDENCE := preload("res://simulation/family_correspondence.gd")
const WITNESS_HOUSEHOLD := preload("res://simulation/witness_household.gd")
const MILLERS_CLAIM := preload("res://simulation/millers_claim.gd")

static func entries(state: WorldState) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var calendar := state.calendar
	if calendar.month_index != CampaignCalendar.MONTH_NAMES.size() - 1 or calendar.period != CampaignCalendar.Period.END or not state.can_govern():
		return result
	for event_id: String in state.story_timeline.available_events(calendar.cycle):
		var event := state.story_timeline.contextual_definition(state, event_id)
		for choice_id: String in event["choices"]:
			if state.story_timeline.can_choose(state, event_id, choice_id):
				result.append({"kind": "event", "title": event["title"], "target": event_id})
				break
	var night_review := NIGHT_ORDERS.terms(state)
	if not night_review.is_empty():
		result.append({"kind": "night_review", "title": night_review["title"]})
	if not MILLERS_CLAIM.terms(state).is_empty():
		result.append({"kind": "miller_claim", "title": MILLERS_CLAIM.TITLE})
	var hearing := COUNCIL_VERDICT.terms(state)
	if not hearing.is_empty():
		result.append({"kind": "hearing", "title": hearing["title"]})
	var letter := FAMILY_CORRESPONDENCE.terms(state)
	if not letter.is_empty():
		result.append({"kind": "family_letter", "title": letter["title"]})
	var debt := state.opening_followup.family_debt_terms(state)
	for option: Dictionary in (debt.get("options", {}) as Dictionary).values():
		if option["enabled"]:
			result.append({"kind": "family_debt", "title": debt["title"]})
			break
	if state.opening_followup.status == OpeningFollowup.Status.AVAILABLE:
		result.append({"kind": "opening_followup", "title": state.opening_followup.title})
	if WITNESS_HOUSEHOLD.tracking(state).get("stage") == "reply":
		result.append({"kind": "contact", "title": "Выслушать Руту в храме", "target": "temple", "person_id": "ruta", "topic": WITNESS_HOUSEHOLD.CASE_ID})
	if state.story_timeline.autumn_reserve_available(state) > 0:
		var reserved := state.story_timeline.autumn_reserved_grain(state)
		var title := "Амбар · для дворов Гаврилы отложено %d из %d мер" % [reserved, StoryTimeline.RURAL_GRAIN_SHARE]
		result.append({"kind": "autumn_reserve", "title": title})
	var contacts := {}
	for lead: Dictionary in state.conversations.pending_story_topics(state):
		var topic := str(lead.get("case_id", ""))
		var person_id := str(lead["person_id"])
		var key := "%s:%s" % [person_id, topic]
		if topic.is_empty() or contacts.has(key):
			continue
		contacts[key] = true
		result.append({"kind": "contact", "title": lead["label"], "target": lead["location_id"], "person_id": person_id, "topic": topic})
	return result
