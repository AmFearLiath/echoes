class_name UniverseState
extends RefCounted

## Vollstaendiger, eigenstaendiger Simulationszustand eines Universums (P1.1 Schema v3).
## Verwendet stabile IDs, versionierte Metadaten und keinerlei Szenen-Referenzen.

const CURRENT_SCHEMA_VERSION := 3
const MAX_HISTORY_ENTRIES := 160

var schema_version: int = CURRENT_SCHEMA_VERSION
var universe_id: String = "univ_echoes_p0_001"
var name_key: String = "APP_TITLE"
var seed: int = 20261206
var sim_time: float = 0.0
var tick_count: int = 0
var time_scale: float = 1.0
var is_paused: bool = false
var active_perspective: String = "cosmic_diorama"
var selected_instance_id: String = ""

# Mapping: instance_id (String) -> ManifestationInstance
var instances: Dictionary = {}
# Liste von Beziehungen: { relationship_id, source_id, target_id, relation_type, strength, harmony, phase_sync, weak_ticks, pattern_state }
var relationships: Array[Dictionary] = []
# Liste aktiver/dokumentierter Energiefluesse (verwaltet von EnergyFlowSystem)
var energy_flows: Array[Dictionary] = []
# Freigeschaltete echte Erkenntnisse: insight_id -> { insight_id, unlocked_at_sim_time, trigger_event_id, trigger_instance_id, trigger_summary_key }
var insights: Dictionary = {}
# Sanfte Einstiegs-Orientierung (persistierbar & ueberspringbar)
var onboarding_dismissed: bool = false
var onboarding_steps: Array[String] = []
# Nachvollziehbarer Aenderungsverlauf
var history: Array[Dictionary] = []
var _event_sequence: int = 0
var _rel_sequence: int = 1


func add_instance(instance: ManifestationInstance) -> void:
	instances[instance.instance_id] = instance


func get_instance(instance_id: String) -> ManifestationInstance:
	return instances.get(instance_id, null)


func get_sorted_instance_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in instances.keys():
		ids.append(String(key))
	ids.sort()
	return ids


func generate_next_relationship_id() -> String:
	_rel_sequence += 1
	return "rel_harmonic_%03d" % _rel_sequence


func add_relationship(
	relationship_id: String,
	source_id: String,
	target_id: String,
	relation_type: String,
	strength: float,
	harmony: float = 0.78,
	phase_sync: float = 0.75,
	pattern_state: String = "active",
	weak_ticks: int = 0
) -> void:
	relationships.append({
		"relationship_id": relationship_id,
		"source_id": source_id,
		"target_id": target_id,
		"relation_type": relation_type,
		"strength": clampf(strength, 0.0, 1.0),
		"harmony": clampf(harmony, 0.0, 1.0),
		"phase_sync": clampf(phase_sync, 0.0, 1.0),
		"weak_ticks": maxi(0, weak_ticks),
		"pattern_state": pattern_state,
		"last_logged_strength": clampf(strength, 0.0, 1.0),
	})
	_sync_rel_sequence_for_id(relationship_id)


func remove_relationship(relationship_id: String) -> Dictionary:
	for i in range(relationships.size()):
		if String(relationships[i].get("relationship_id", "")) == relationship_id:
			var removed: Dictionary = relationships[i]
			relationships.remove_at(i)
			return removed
	return {}


func get_relationship_between(id_a: String, id_b: String) -> Dictionary:
	for rel in relationships:
		var s := String(rel.get("source_id", ""))
		var t := String(rel.get("target_id", ""))
		if (s == id_a and t == id_b) or (s == id_b and t == id_a):
			return rel
	return {}


func append_history(
	instance_id: String,
	event_type: String,
	summary_key: String,
	payload: Dictionary = {}
) -> Dictionary:
	_event_sequence += 1
	var entry := {
		"event_id": "evt_%06d" % _event_sequence,
		"instance_id": instance_id,
		"sim_time": snappedf(sim_time, 0.01),
		"event_type": event_type,
		"summary_key": summary_key,
		"payload": payload.duplicate(true),
	}
	history.append(entry)
	if history.size() > MAX_HISTORY_ENTRIES:
		history.pop_front()
	return entry


func sync_event_sequence_from_history() -> void:
	var max_seq := 0
	for entry in history:
		var ev_id := String(entry.get("event_id", ""))
		if ev_id.begins_with("evt_"):
			var num := ev_id.substr(4).to_int()
			if num > max_seq:
				max_seq = num
	_event_sequence = max_seq
	for rel in relationships:
		_sync_rel_sequence_for_id(String(rel.get("relationship_id", "")))


func _sync_rel_sequence_for_id(rel_id: String) -> void:
	if rel_id.begins_with("rel_harmonic_"):
		var num := rel_id.substr(13).to_int()
		if num > _rel_sequence:
			_rel_sequence = num


func get_relationships_for(instance_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for rel in relationships:
		if String(rel.get("source_id", "")) == instance_id or String(rel.get("target_id", "")) == instance_id:
			out.append(rel.duplicate(true))
	return out


func get_energy_flows_for(instance_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for flow in energy_flows:
		if String(flow.get("source_id", "")) == instance_id or String(flow.get("target_id", "")) == instance_id:
			out.append(flow.duplicate(true))
	return out


func get_history_for(instance_id: String, limit: int = 24) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(history.size() - 1, -1, -1):
		var entry: Dictionary = history[i]
		if instance_id == "" or String(entry.get("instance_id", "")) == instance_id:
			out.append(entry.duplicate(true))
			if out.size() >= limit:
				break
	return out


func get_total_energy_potential() -> float:
	var total := 0.0
	for inst in instances.values():
		total += inst.energy_potential
	return total


func has_insight(insight_id: String) -> bool:
	return insights.has(insight_id)


func unlock_insight(
	insight_id: String,
	trigger_event_id: String = "",
	trigger_instance_id: String = "",
	trigger_summary_key: String = ""
) -> Dictionary:
	if insight_id == "" or insights.has(insight_id):
		return {}
	var entry := {
		"insight_id": insight_id,
		"unlocked_at_sim_time": snappedf(sim_time, 0.01),
		"trigger_event_id": trigger_event_id,
		"trigger_instance_id": trigger_instance_id,
		"trigger_summary_key": trigger_summary_key,
	}
	insights[insight_id] = entry
	append_history(
		trigger_instance_id,
		"insight_unlocked",
		"HIST_INSIGHT_UNLOCKED",
		{"insight_id": insight_id, "trigger_summary_key": trigger_summary_key}
	)
	return entry.duplicate(true)


func get_sorted_insights() -> Array[Dictionary]:
	var list: Array[Dictionary] = []
	for key in insights.keys():
		list.append(insights[key].duplicate(true))
	list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ta := float(a.get("unlocked_at_sim_time", 0.0))
		var tb := float(b.get("unlocked_at_sim_time", 0.0))
		if is_equal_approx(ta, tb):
			return String(a.get("insight_id", "")) < String(b.get("insight_id", ""))
		return ta < tb
	)
	return list


func has_onboarding_step(step_id: String) -> bool:
	return onboarding_steps.has(step_id)


func mark_onboarding_step(step_id: String) -> bool:
	if step_id == "" or onboarding_steps.has(step_id):
		return false
	onboarding_steps.append(step_id)
	return true
