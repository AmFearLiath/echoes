class_name ResearchQuestionSystem
extends RefCounted

## Dynamische, simulationsgebundene offene Forschungsfragen fuer ECHOES (P1.3).
## Keine kuenstlichen Sammelquests: jede Frage entsteht aus dem realen Zustand
## des Universums, bleibt optional und beantwortet sich durch echte Erkenntnisse.

const QUESTION_CATALOG := [
	{
		"id": "rq_first_phenomenon",
		"horizon": "short",
		"title_key": "RQ_FIRST_PHEN_TITLE",
		"desc_key": "RQ_FIRST_PHEN_DESC",
		"reward_hint_key": "RQ_FIRST_PHEN_HINT",
	},
	{
		"id": "rq_resonance_bridge",
		"horizon": "short",
		"title_key": "RQ_RES_BRIDGE_TITLE",
		"desc_key": "RQ_RES_BRIDGE_DESC",
		"reward_hint_key": "RQ_RES_BRIDGE_HINT",
	},
	{
		"id": "rq_harmonic_experiment",
		"horizon": "medium",
		"title_key": "RQ_EXPERIMENT_TITLE",
		"desc_key": "RQ_EXPERIMENT_DESC",
		"reward_hint_key": "RQ_EXPERIMENT_HINT",
	},
	{
		"id": "rq_resonance_boundary",
		"horizon": "challenge",
		"title_key": "RQ_BOUNDARY_TITLE",
		"desc_key": "RQ_BOUNDARY_DESC",
		"reward_hint_key": "RQ_BOUNDARY_HINT",
	},
	{
		"id": "rq_preserve_stability",
		"horizon": "reactive",
		"title_key": "RQ_PRESERVE_TITLE",
		"desc_key": "RQ_PRESERVE_DESC",
		"reward_hint_key": "RQ_PRESERVE_HINT",
	},
	{
		"id": "rq_expand_horizon",
		"horizon": "long",
		"title_key": "RQ_EXPAND_TITLE",
		"desc_key": "RQ_EXPAND_DESC",
		"reward_hint_key": "RQ_EXPAND_HINT",
	},
	{
		"id": "rq_emergent_network",
		"horizon": "long",
		"title_key": "RQ_NETWORK_TITLE",
		"desc_key": "RQ_NETWORK_DESC",
		"reward_hint_key": "RQ_NETWORK_HINT",
	},
]


static func get_spec(question_id: String) -> Dictionary:
	for q in QUESTION_CATALOG:
		if String(q["id"]) == question_id:
			return q
	return {}


## Synchronisiert offene & beantwortete Forschungsfragen streng aus dem realen UniverseState.
static func sync_questions(state: UniverseState) -> Array[Dictionary]:
	var newly_answered: Array[Dictionary] = []
	if state == null:
		return newly_answered

	for spec in QUESTION_CATALOG:
		var qid := String(spec["id"])
		var should_be_active := _is_question_relevant(state, qid)
		var is_answered := _is_question_answered(state, qid)

		if not state.research_questions.has(qid):
			if should_be_active or is_answered:
				state.research_questions[qid] = {
					"question_id": qid,
					"status": "answered" if is_answered else "active",
					"completed_at_sim_time": snappedf(state.sim_time, 0.01) if is_answered else -1.0,
					"related_instance_id": _find_related_instance(state, qid),
				}
				if is_answered:
					newly_answered.append(state.research_questions[qid].duplicate(true))
		else:
			var rec: Dictionary = state.research_questions[qid]
			if String(rec.get("status", "active")) != "answered" and is_answered:
				rec["status"] = "answered"
				rec["completed_at_sim_time"] = snappedf(state.sim_time, 0.01)
				newly_answered.append(rec.duplicate(true))
	return newly_answered


static func _is_question_relevant(state: UniverseState, qid: String) -> bool:
	match qid:
		"rq_first_phenomenon":
			return true
		"rq_resonance_bridge":
			return state.has_insight("insight_first_observation") or not state.relationships.is_empty()
		"rq_harmonic_experiment":
			return ActivityProgressionSystem.is_activity_unlocked(state, "experiment") or state.has_insight("insight_first_resonance")
		"rq_resonance_boundary":
			return state.has_insight("insight_first_intervention") or state.has_insight("insight_controlled_experiment")
		"rq_preserve_stability":
			if ActivityProgressionSystem.is_activity_unlocked(state, "sustain"):
				return true
			for inst in state.instances.values():
				if inst.stability < 0.74:
					return true
			return false
		"rq_expand_horizon":
			return ActivityProgressionSystem.is_activity_unlocked(state, "expand") or state.insights.size() >= 3
		"rq_emergent_network":
			return ActivityProgressionSystem.is_activity_unlocked(state, "shape") or state.instances.size() >= 3
	return false


static func _is_question_answered(state: UniverseState, qid: String) -> bool:
	match qid:
		"rq_first_phenomenon":
			return state.has_insight("insight_first_observation")
		"rq_resonance_bridge":
			return state.has_insight("insight_first_resonance")
		"rq_harmonic_experiment":
			return state.has_insight("insight_controlled_experiment") or state.has_insight("insight_harmonic_amplification")
		"rq_resonance_boundary":
			return state.has_insight("insight_resonance_boundary")
		"rq_preserve_stability":
			return state.has_insight("insight_structural_preservation")
		"rq_expand_horizon":
			return state.has_insight("insight_cosmic_expansion")
		"rq_emergent_network":
			return state.has_insight("insight_emergent_network") or (state.instances.size() >= 3 and state.relationships.size() >= 2)
	return false


static func _find_related_instance(state: UniverseState, qid: String) -> String:
	if state == null or state.instances.is_empty():
		return ""
	if qid == "rq_preserve_stability":
		var lowest_id := ""
		var lowest_stab := 2.0
		for inst in state.instances.values():
			if inst.stability < lowest_stab:
				lowest_stab = inst.stability
				lowest_id = inst.instance_id
		return lowest_id
	var ids := state.get_sorted_instance_ids()
	return ids[0]
