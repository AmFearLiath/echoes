class_name InsightSystem
extends RefCounted

## Ereignisgebundenes Erkenntnissystem fuer ECHOES (P1.1 -> P1.3).
## Vergibt echte, einmalige Erkenntnisse ueber 7 Kategorien und 5 Wissensstufen
## ausschliesslich auf Basis realer Simulationszustaende, Untersuchungen,
## kontrollierter Experimente und kausaler Spielereingriffe.

const CORE_P1_1_INSIGHT_IDS: Array[String] = [
	"insight_first_observation",
	"insight_first_resonance",
	"insight_energy_flow",
	"insight_first_intervention",
	"insight_harmonic_amplification",
	"insight_resonance_boundary",
]

const CATEGORIES: Array[String] = [
	"manifestations",
	"resonance",
	"energy",
	"relationships",
	"transformations",
	"autonomous",
	"structures",
]

const INSIGHT_CATALOG := [
	{
		"id": "insight_first_observation",
		"category": "manifestations",
		"default_stage": "investigated",
		"title_key": "INSIGHT_FIRST_OBS_TITLE",
		"desc_key": "INSIGHT_FIRST_OBS_DESC",
		"trigger_key": "INSIGHT_FIRST_OBS_TRIGGER",
		"unlocks_key": "INSIGHT_FIRST_OBS_UNLOCKS",
		"icon": "◎",
	},
	{
		"id": "insight_first_resonance",
		"category": "relationships",
		"default_stage": "investigated",
		"title_key": "INSIGHT_FIRST_RES_TITLE",
		"desc_key": "INSIGHT_FIRST_RES_DESC",
		"trigger_key": "INSIGHT_FIRST_RES_TRIGGER",
		"unlocks_key": "INSIGHT_FIRST_RES_UNLOCKS",
		"icon": "↔",
	},
	{
		"id": "insight_energy_flow",
		"category": "energy",
		"default_stage": "understood",
		"title_key": "INSIGHT_ENERGY_FLOW_TITLE",
		"desc_key": "INSIGHT_ENERGY_FLOW_DESC",
		"trigger_key": "INSIGHT_ENERGY_FLOW_TRIGGER",
		"unlocks_key": "INSIGHT_ENERGY_FLOW_UNLOCKS",
		"icon": "⚡",
	},
	{
		"id": "insight_first_intervention",
		"category": "resonance",
		"default_stage": "understood",
		"title_key": "INSIGHT_FIRST_INT_TITLE",
		"desc_key": "INSIGHT_FIRST_INT_DESC",
		"trigger_key": "INSIGHT_FIRST_INT_TRIGGER",
		"unlocks_key": "INSIGHT_FIRST_INT_UNLOCKS",
		"icon": "∿",
	},
	{
		"id": "insight_harmonic_amplification",
		"category": "resonance",
		"default_stage": "understood",
		"title_key": "INSIGHT_HARMONIC_AMP_TITLE",
		"desc_key": "INSIGHT_HARMONIC_AMP_DESC",
		"trigger_key": "INSIGHT_HARMONIC_AMP_TRIGGER",
		"unlocks_key": "INSIGHT_HARMONIC_AMP_UNLOCKS",
		"icon": "✦",
	},
	{
		"id": "insight_resonance_boundary",
		"category": "resonance",
		"default_stage": "understood",
		"title_key": "INSIGHT_RES_BOUNDARY_TITLE",
		"desc_key": "INSIGHT_RES_BOUNDARY_DESC",
		"trigger_key": "INSIGHT_RES_BOUNDARY_TRIGGER",
		"unlocks_key": "INSIGHT_RES_BOUNDARY_UNLOCKS",
		"icon": "◇",
	},
	{
		"id": "insight_autonomous_rhythm",
		"category": "autonomous",
		"default_stage": "observed",
		"title_key": "INSIGHT_AUTONOMOUS_TITLE",
		"desc_key": "INSIGHT_AUTONOMOUS_DESC",
		"trigger_key": "INSIGHT_AUTONOMOUS_TRIGGER",
		"unlocks_key": "INSIGHT_AUTONOMOUS_UNLOCKS",
		"icon": "◔",
	},
	{
		"id": "insight_controlled_experiment",
		"category": "resonance",
		"default_stage": "experimentally_confirmed",
		"title_key": "INSIGHT_EXPERIMENT_TITLE",
		"desc_key": "INSIGHT_EXPERIMENT_DESC",
		"trigger_key": "INSIGHT_EXPERIMENT_TRIGGER",
		"unlocks_key": "INSIGHT_EXPERIMENT_UNLOCKS",
		"icon": "⚗",
	},
	{
		"id": "insight_harmonic_shaping",
		"category": "structures",
		"default_stage": "understood",
		"title_key": "INSIGHT_SHAPING_TITLE",
		"desc_key": "INSIGHT_SHAPING_DESC",
		"trigger_key": "INSIGHT_SHAPING_TRIGGER",
		"unlocks_key": "INSIGHT_SHAPING_UNLOCKS",
		"icon": "❖",
	},
	{
		"id": "insight_structural_preservation",
		"category": "transformations",
		"default_stage": "understood",
		"title_key": "INSIGHT_PRESERVATION_TITLE",
		"desc_key": "INSIGHT_PRESERVATION_DESC",
		"trigger_key": "INSIGHT_PRESERVATION_TRIGGER",
		"unlocks_key": "INSIGHT_PRESERVATION_UNLOCKS",
		"icon": "⛨",
	},
	{
		"id": "insight_cosmic_expansion",
		"category": "manifestations",
		"default_stage": "observed",
		"title_key": "INSIGHT_EXPANSION_TITLE",
		"desc_key": "INSIGHT_EXPANSION_DESC",
		"trigger_key": "INSIGHT_EXPANSION_TRIGGER",
		"unlocks_key": "INSIGHT_EXPANSION_UNLOCKS",
		"icon": "⛶",
	},
	{
		"id": "insight_emergent_network",
		"category": "relationships",
		"default_stage": "understood",
		"title_key": "INSIGHT_NETWORK_TITLE",
		"desc_key": "INSIGHT_NETWORK_DESC",
		"trigger_key": "INSIGHT_NETWORK_TRIGGER",
		"unlocks_key": "INSIGHT_NETWORK_UNLOCKS",
		"icon": "✧",
	},
]

var _last_history_event_id: String = ""
var _pending_intervention_eval: bool = false
var _intervention_instance_id: String = ""
var _intervention_before_strength: float = -1.0
var _intervention_before_flow: float = -1.0


static func get_definition(insight_id: String) -> Dictionary:
	for entry in INSIGHT_CATALOG:
		if String(entry["id"]) == insight_id:
			return entry
	return {}


static func get_total_insight_count() -> int:
	return INSIGHT_CATALOG.size()


static func get_stage_key(stage: String) -> String:
	match stage:
		"observed":
			return "INSIGHT_STAGE_OBSERVED"
		"investigated":
			return "INSIGHT_STAGE_INVESTIGATED"
		"understood":
			return "INSIGHT_STAGE_UNDERSTOOD"
		"experimentally_confirmed":
			return "INSIGHT_STAGE_CONFIRMED"
		_:
			return "INSIGHT_STAGE_UNKNOWN"


static func get_category_key(cat: String) -> String:
	match cat:
		"manifestations":
			return "INSIGHT_CAT_MANIFESTATIONS"
		"resonance":
			return "INSIGHT_CAT_RESONANCE"
		"energy":
			return "INSIGHT_CAT_ENERGY"
		"relationships":
			return "INSIGHT_CAT_RELATIONSHIPS"
		"transformations":
			return "INSIGHT_CAT_TRANSFORMATIONS"
		"autonomous":
			return "INSIGHT_CAT_AUTONOMOUS"
		"structures":
			return "INSIGHT_CAT_STRUCTURES"
		_:
			return "INSIGHT_CAT_RESONANCE"


func reset() -> void:
	_last_history_event_id = ""
	_pending_intervention_eval = false
	_intervention_instance_id = ""
	_intervention_before_strength = -1.0
	_intervention_before_flow = -1.0


func sync_from_state(state: UniverseState) -> void:
	reset()
	if state == null or state.history.is_empty():
		return
	_last_history_event_id = String(state.history[state.history.size() - 1].get("event_id", ""))


func on_instance_investigated(state: UniverseState, instance_id: String) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked
	var inst := state.get_instance(instance_id)
	if inst == null:
		return unlocked

	if not state.has_insight("insight_first_observation"):
		var ev := state.unlock_insight(
			"insight_first_observation",
			_latest_event_id(state),
			instance_id,
			"INSIGHT_FIRST_OBS_TRIGGER"
		)
		if not ev.is_empty():
			unlocked.append(ev)

	# Untersuchen einer neu entdeckten Sektor-Manifestation hebt deren Erkenntnisstatus an
	if state.has_insight("insight_cosmic_expansion") and not inst.definition_id.begins_with("fixture_"):
		state.upgrade_insight_stage("insight_cosmic_expansion", "investigated")

	_sync_cursor(state)
	return unlocked


func on_relationship_examined(state: UniverseState, instance_id: String) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked

	var rels := state.get_relationships_for(instance_id)
	if not rels.is_empty() and not state.has_insight("insight_first_resonance"):
		var ev := state.unlock_insight(
			"insight_first_resonance",
			_latest_event_id(state),
			instance_id,
			"INSIGHT_FIRST_RES_TRIGGER"
		)
		if not ev.is_empty():
			unlocked.append(ev)

	var flows := state.get_energy_flows_for(instance_id)
	for f in flows:
		if String(f.get("state", "")) == "active" and float(f.get("rate_per_sec", 0.0)) > 0.01:
			if not state.has_insight("insight_energy_flow"):
				var ev2 := state.unlock_insight(
					"insight_energy_flow",
					_latest_event_id(state),
					instance_id,
					"INSIGHT_ENERGY_FLOW_TRIGGER"
				)
				if not ev2.is_empty():
					unlocked.append(ev2)
			break

	_sync_cursor(state)
	return unlocked


func on_player_intervention(
	state: UniverseState,
	instance_id: String,
	event_id: String,
	before_strength: float,
	after_strength: float,
	before_flow: float
) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked

	if not state.has_insight("insight_first_intervention"):
		var ev := state.unlock_insight(
			"insight_first_intervention",
			event_id,
			instance_id,
			"INSIGHT_FIRST_INT_TRIGGER"
		)
		if not ev.is_empty():
			unlocked.append(ev)

	if before_strength >= 0.0 and after_strength >= 0.0:
		if (after_strength - before_strength) >= 0.035 and not state.has_insight("insight_harmonic_amplification"):
			var ev_amp := state.unlock_insight(
				"insight_harmonic_amplification",
				event_id,
				instance_id,
				"INSIGHT_HARMONIC_AMP_TRIGGER"
			)
			if not ev_amp.is_empty():
				unlocked.append(ev_amp)
		elif (before_strength - after_strength) >= 0.12 and not state.has_insight("insight_resonance_boundary"):
			var ev_dis := state.unlock_insight(
				"insight_resonance_boundary",
				event_id,
				instance_id,
				"INSIGHT_RES_BOUNDARY_TRIGGER"
			)
			if not ev_dis.is_empty():
				unlocked.append(ev_dis)

	_pending_intervention_eval = true
	_intervention_instance_id = instance_id
	_intervention_before_strength = before_strength
	_intervention_before_flow = before_flow
	_sync_cursor(state)
	return unlocked


func on_experiment_completed(state: UniverseState, exp_record: Dictionary) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null or exp_record.is_empty():
		return unlocked
	var subj_id := String(exp_record.get("subject_id", ""))
	var ev_id := _latest_event_id(state)
	if not state.has_insight("insight_controlled_experiment"):
		var u := state.unlock_insight(
			"insight_controlled_experiment",
			ev_id,
			subj_id,
			"INSIGHT_EXPERIMENT_TRIGGER",
			"resonance",
			"experimentally_confirmed"
		)
		if not u.is_empty():
			unlocked.append(u)
	# Zugehoerige Resonanz-/Energie-Erkenntnisse auf "experimentell bestaetigt" anheben
	var hyp := String(exp_record.get("hypothesis_key", ""))
	if String(exp_record.get("outcome", "")) == "confirmed":
		if hyp == "hyp_strengthen_resonance":
			state.upgrade_insight_stage("insight_first_resonance", "experimentally_confirmed")
			state.upgrade_insight_stage("insight_harmonic_amplification", "experimentally_confirmed")
		elif hyp == "hyp_test_boundary":
			state.upgrade_insight_stage("insight_resonance_boundary", "experimentally_confirmed")
		elif hyp == "hyp_accelerate_flow":
			state.upgrade_insight_stage("insight_energy_flow", "experimentally_confirmed")
	_sync_cursor(state)
	return unlocked


func on_shaping_applied(state: UniverseState, instance_id: String, event_id: String) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked
	if not state.has_insight("insight_harmonic_shaping"):
		var u := state.unlock_insight("insight_harmonic_shaping", event_id, instance_id, "INSIGHT_SHAPING_TRIGGER")
		if not u.is_empty():
			unlocked.append(u)
	_check_network_insight(state, instance_id, event_id, unlocked)
	_sync_cursor(state)
	return unlocked


func on_stabilization_applied(state: UniverseState, instance_id: String, event_id: String) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked
	if not state.has_insight("insight_structural_preservation"):
		var u := state.unlock_insight("insight_structural_preservation", event_id, instance_id, "INSIGHT_PRESERVATION_TRIGGER")
		if not u.is_empty():
			unlocked.append(u)
	_sync_cursor(state)
	return unlocked


func on_sector_expanded(state: UniverseState, new_instance_id: String, event_id: String) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked
	if not state.has_insight("insight_cosmic_expansion"):
		var u := state.unlock_insight("insight_cosmic_expansion", event_id, new_instance_id, "INSIGHT_EXPANSION_TRIGGER")
		if not u.is_empty():
			unlocked.append(u)
	_check_network_insight(state, new_instance_id, event_id, unlocked)
	_sync_cursor(state)
	return unlocked


func evaluate_new_events(state: UniverseState) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null or state.history.is_empty():
		return unlocked

	var start_idx := 0
	if _last_history_event_id != "":
		var found := false
		for i in range(state.history.size() - 1, -1, -1):
			if String(state.history[i].get("event_id", "")) == _last_history_event_id:
				start_idx = i + 1
				found = true
				break
		if not found:
			start_idx = maxi(0, state.history.size() - 12)

	var end_idx := state.history.size()
	for i in range(start_idx, end_idx):
		var ev: Dictionary = state.history[i]
		var ev_type := String(ev.get("event_type", ""))
		var ev_id := String(ev.get("event_id", ""))
		var inst_id := String(ev.get("instance_id", ""))

		if ev_type == "relationship_formed":
			if not state.has_insight("insight_first_resonance"):
				var u1 := state.unlock_insight("insight_first_resonance", ev_id, inst_id, "INSIGHT_FIRST_RES_TRIGGER")
				if not u1.is_empty():
					unlocked.append(u1)
			if _pending_intervention_eval and not state.has_insight("insight_harmonic_amplification"):
				var u_amp := state.unlock_insight("insight_harmonic_amplification", ev_id, inst_id, "INSIGHT_HARMONIC_AMP_TRIGGER")
				if not u_amp.is_empty():
					unlocked.append(u_amp)
		elif ev_type in ["relationship_strengthened", "coupling_surge"]:
			if _pending_intervention_eval and not state.has_insight("insight_harmonic_amplification"):
				var u_amp2 := state.unlock_insight("insight_harmonic_amplification", ev_id, inst_id, "INSIGHT_HARMONIC_AMP_TRIGGER")
				if not u_amp2.is_empty():
					unlocked.append(u_amp2)
		elif ev_type in ["relationship_weakened", "relationship_dissolved", "energy_flow_interrupted"]:
			if _pending_intervention_eval and not state.has_insight("insight_resonance_boundary"):
				var u_b := state.unlock_insight("insight_resonance_boundary", ev_id, inst_id, "INSIGHT_RES_BOUNDARY_TRIGGER")
				if not u_b.is_empty():
					unlocked.append(u_b)
		elif ev_type == "energy_flow_reversed":
			if not state.has_insight("insight_energy_flow"):
				var u_f := state.unlock_insight("insight_energy_flow", ev_id, inst_id, "INSIGHT_ENERGY_FLOW_TRIGGER")
				if not u_f.is_empty():
					unlocked.append(u_f)
		elif ev_type == "state_transition":
			if not state.has_insight("insight_autonomous_rhythm") and state.tick_count >= 15:
				var u_auto := state.unlock_insight("insight_autonomous_rhythm", ev_id, inst_id, "INSIGHT_AUTONOMOUS_TRIGGER")
				if not u_auto.is_empty():
					unlocked.append(u_auto)

	if _pending_intervention_eval and _intervention_instance_id != "" and not state.has_insight("insight_harmonic_amplification"):
		var max_flow := _get_max_flow_for(state, _intervention_instance_id)
		if _intervention_before_flow >= 0.0 and (max_flow - _intervention_before_flow) >= 0.15:
			var u_f_amp := state.unlock_insight(
				"insight_harmonic_amplification",
				_latest_event_id(state),
				_intervention_instance_id,
				"INSIGHT_HARMONIC_AMP_TRIGGER"
			)
			if not u_f_amp.is_empty():
				unlocked.append(u_f_amp)

	_check_network_insight(state, "", _latest_event_id(state), unlocked)
	_sync_cursor(state)
	return unlocked


func _check_network_insight(state: UniverseState, instance_id: String, event_id: String, unlocked: Array[Dictionary]) -> void:
	if state.has_insight("insight_emergent_network"):
		return
	if state.instances.size() >= 3 and state.relationships.size() >= 2:
		var u_net := state.unlock_insight("insight_emergent_network", event_id, instance_id, "INSIGHT_NETWORK_TRIGGER")
		if not u_net.is_empty():
			unlocked.append(u_net)


func _get_max_flow_for(state: UniverseState, instance_id: String) -> float:
	var best := 0.0
	for f in state.energy_flows:
		if String(f.get("source_id", "")) == instance_id or String(f.get("target_id", "")) == instance_id:
			var r := float(f.get("rate_per_sec", 0.0))
			if r > best:
				best = r
	return best


func _latest_event_id(state: UniverseState) -> String:
	if state == null or state.history.is_empty():
		return ""
	return String(state.history[state.history.size() - 1].get("event_id", ""))


func _sync_cursor(state: UniverseState) -> void:
	if state == null or state.history.is_empty():
		return
	_last_history_event_id = String(state.history[state.history.size() - 1].get("event_id", ""))
