class_name GoalSystem
extends RefCounted

## Echtes, vollstaendig simulationsgestuetztes Spielziel- & Einstiegs-System fuer ECHOES.
## Steuert die kompakte Zielanzeige oben links ("Aktuelles Ziel"), den Reiter "Ziele"
## sowie die 10-schrittige erste zusammenhaengende Spielphase ohne statische Fake-Texte.

const GOALS := [
	{
		"id": "goal_explore_resonance",
		"title_key": "GOAL_1_TITLE",
		"desc_key": "GOAL_1_DESC",
		"reward_key": "GOAL_1_REWARD",
		"icon": "crystal",
		"steps": [
			{"id": "g1_scan", "label_key": "GOAL_1_STEP_1"},
			{"id": "g1_impulse", "label_key": "GOAL_1_STEP_2"},
			{"id": "g1_observe_reaction", "label_key": "GOAL_1_STEP_3"},
		],
	},
	{
		"id": "goal_cosmic_connections",
		"title_key": "GOAL_2_TITLE",
		"desc_key": "GOAL_2_DESC",
		"reward_key": "GOAL_2_REWARD",
		"icon": "link",
		"steps": [
			{"id": "g2_connect", "label_key": "GOAL_2_STEP_1"},
			{"id": "g2_experiment", "label_key": "GOAL_2_STEP_2"},
			{"id": "g2_insights", "label_key": "GOAL_2_STEP_3"},
		],
	},
	{
		"id": "goal_balance_or_transform",
		"title_key": "GOAL_3_TITLE",
		"desc_key": "GOAL_3_DESC",
		"reward_key": "GOAL_3_REWARD",
		"icon": "balance",
		"steps": [
			{"id": "g3_decision", "label_key": "GOAL_3_STEP_1"},
			{"id": "g3_energy_channel", "label_key": "GOAL_3_STEP_2"},
			{"id": "g3_consequence", "label_key": "GOAL_3_STEP_3"},
		],
	},
	{
		"id": "goal_expand_cosmos",
		"title_key": "GOAL_4_TITLE",
		"desc_key": "GOAL_4_DESC",
		"reward_key": "GOAL_4_REWARD",
		"icon": "expand",
		"steps": [
			{"id": "g4_probe_sector", "label_key": "GOAL_4_STEP_1"},
			{"id": "g4_scan_new", "label_key": "GOAL_4_STEP_2"},
			{"id": "g4_link_families", "label_key": "GOAL_4_STEP_3"},
		],
	},
	{
		"id": "goal_symphony_of_creation",
		"title_key": "GOAL_5_TITLE",
		"desc_key": "GOAL_5_DESC",
		"reward_key": "GOAL_5_REWARD",
		"icon": "symphony",
		"steps": [
			{"id": "g5_all_sectors", "label_key": "GOAL_5_STEP_1"},
			{"id": "g5_condense", "label_key": "GOAL_5_STEP_2"},
			{"id": "g5_archive", "label_key": "GOAL_5_STEP_3"},
		],
	},
]


static func evaluate_step_done(state: UniverseState, step_id: String) -> bool:
	if state == null:
		return false
	match step_id:
		"g1_scan":
			for inst in state.instances.values():
				if inst.knowledge_status == "KNOWLEDGE_ANALYZED":
					return true
			return state.has_insight("insight_first_observation") or state.has_onboarding_step("tool_used_scanner")
		"g1_impulse":
			return (
				state.has_insight("insight_first_intervention")
				or state.has_onboarding_step("applied_frequency_tune")
				or state.has_onboarding_step("tool_used_impulse")
			)
		"g1_observe_reaction":
			if not evaluate_step_done(state, "g1_impulse"):
				return false
			return (
				state.has_insight("insight_first_resonance")
				or state.has_insight("insight_harmonic_amplification")
				or state.has_insight("insight_resonance_boundary")
				or state.has_onboarding_step("inspected_relationship")
				or _has_event_after_player_impulse(state)
			)
		"g2_connect":
			return (
				state.has_onboarding_step("tool_used_link_generator")
				or state.has_insight("insight_first_resonance")
				or _has_event_type(state, "player_link_created")
				or _has_event_type(state, "player_shaping_align")
			)
		"g2_experiment":
			for exp in state.experiments:
				if String(exp.get("status", "")) == "completed":
					return true
			return state.has_insight("insight_controlled_experiment")
		"g2_insights":
			return state.insights.size() >= 4
		"g3_decision":
			return (
				state.has_onboarding_step("tool_used_stabilizer")
				or state.has_onboarding_step("tool_used_manipulator")
				or _has_event_type(state, "player_stabilization")
				or _has_event_type(state, "tool_modulation")
				or _has_event_type(state, "player_shaping_align")
			)
		"g3_energy_channel":
			return (
				state.has_onboarding_step("energy_channeled")
				or _has_event_type(state, "energy_channeled")
				or _has_event_type(state, "manifestation_condensed")
				or state.has_insight("insight_energy_flow")
			)
		"g3_consequence":
			return (
				evaluate_step_done(state, "g3_decision")
				and (
					state.has_insight("insight_preservation_balance")
					or state.has_insight("insight_conscious_shaping")
					or state.insights.size() >= 6
				)
			)
		"g4_probe_sector":
			return state.expanded_sectors >= 1
		"g4_scan_new":
			for inst in state.instances.values():
				if inst.instance_id.begins_with("manif_sector_") and inst.knowledge_status == "KNOWLEDGE_ANALYZED":
					return true
			return false
		"g4_link_families":
			for rel in state.relationships:
				var s := state.get_instance(String(rel.get("source_id", "")))
				var t := state.get_instance(String(rel.get("target_id", "")))
				if s != null and t != null and s.definition_id != t.definition_id:
					if s.instance_id.begins_with("manif_sector_") or t.instance_id.begins_with("manif_sector_"):
						return true
			return state.relationships.size() >= 2
		"g5_all_sectors":
			return state.expanded_sectors >= 3
		"g5_condense":
			return _has_event_type(state, "manifestation_condensed")
		"g5_archive":
			return state.insights.size() >= 9
		_:
			return false


static func evaluate_all_goals(state: UniverseState) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for g in GOALS:
		var step_states: Array[Dictionary] = []
		var done_count := 0
		for st in g["steps"]:
			var done := evaluate_step_done(state, String(st["id"]))
			if done:
				done_count += 1
			step_states.append({
				"id": String(st["id"]),
				"label_key": String(st["label_key"]),
				"done": done,
			})
		var total: int = g["steps"].size()
		results.append({
			"id": String(g["id"]),
			"title_key": String(g["title_key"]),
			"desc_key": String(g["desc_key"]),
			"reward_key": String(g["reward_key"]),
			"icon": String(g["icon"]),
			"steps": step_states,
			"done_count": done_count,
			"total_count": total,
			"completed": done_count >= total,
		})
	return results


static func get_active_goal(state: UniverseState) -> Dictionary:
	var all_goals := evaluate_all_goals(state)
	for g in all_goals:
		if not bool(g["completed"]):
			return g
	return all_goals[all_goals.size() - 1] if not all_goals.is_empty() else {}


static func sync_completed_goals(state: UniverseState) -> Array[String]:
	if state == null:
		return []
	var newly_completed: Array[String] = []
	for g in evaluate_all_goals(state):
		if bool(g["completed"]):
			var flag := "goal_done_%s" % String(g["id"])
			if state.mark_onboarding_step(flag):
				newly_completed.append(String(g["id"]))
	return newly_completed


## Gesamter Spielfortschritt (0..100 %) fuer die Fortschrittsanzeige unten rechts.
## Kombiniert reale erledigte Zielschritte, Erkenntnisse, freigeschaltete Werkzeuge,
## Aktivitaetsbereiche und erschlossene Sektoren.
static func compute_progress_percent(state: UniverseState) -> int:
	if state == null:
		return 0
	var goals := evaluate_all_goals(state)
	var step_done := 0
	var step_total := 0
	for g in goals:
		step_done += int(g["done_count"])
		step_total += int(g["total_count"])
	var goal_ratio := float(step_done) / float(maxi(1, step_total))

	var insight_ratio := float(state.insights.size()) / float(maxi(1, InsightSystem.get_total_insight_count()))
	var tool_ratio := float(ToolSystem.get_unlocked_tool_ids(state).size()) / float(maxi(1, ToolSystem.TOOLS.size()))
	var act_ratio := float(state.unlocked_activities.size()) / 7.0
	var sector_ratio := float(state.expanded_sectors) / 3.0

	var combined := clampf(
		goal_ratio * 0.35
		+ insight_ratio * 0.30
		+ tool_ratio * 0.15
		+ act_ratio * 0.10
		+ sector_ratio * 0.10,
		0.0,
		1.0
	)
	return int(round(combined * 100.0))


static func _has_event_type(state: UniverseState, event_type: String) -> bool:
	for ev in state.history:
		if String(ev.get("event_type", "")) == event_type:
			return true
	return false


static func _has_event_after_player_impulse(state: UniverseState) -> bool:
	var seen_impulse := false
	for ev in state.history:
		var et := String(ev.get("event_type", ""))
		if et == "player_intervention" or et == "tool_impulse":
			seen_impulse = true
		elif seen_impulse and et in [
			"relationship_strengthened",
			"relationship_weakened",
			"relationship_formed",
			"energy_flow_started",
			"energy_flow_intensified",
			"state_transition",
			"resonance_shift",
		]:
			return true
	return false
