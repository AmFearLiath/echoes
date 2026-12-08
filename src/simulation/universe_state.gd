class_name UniverseState
extends RefCounted

## Vollstaendiger, eigenstaendiger Simulationszustand eines Universums (P1.3 Schema v4).
## Verwendet stabile IDs, versionierte Metadaten und keinerlei Szenen-Referenzen.

const CURRENT_SCHEMA_VERSION := 4
const MAX_HISTORY_ENTRIES := 220

var schema_version: int = CURRENT_SCHEMA_VERSION
var universe_id: String = "univ_echoes_p0_001"
var slot_label: String = ""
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
# Freigeschaltete echte Erkenntnisse: insight_id -> { insight_id, category, knowledge_stage, unlocked_at_sim_time, trigger_event_id, trigger_instance_id, trigger_summary_key }
var insights: Dictionary = {}
# P1.3: Kontrollierte Experimente (aktiv & abgeschlossen)
var experiments: Array[Dictionary] = []
# P1.3: Dynamische offene & beantwortete Forschungsfragen: question_id -> { question_id, status, completed_at_sim_time, related_instance_id }
var research_questions: Dictionary = {}
# P1.3: Organisch freigeschaltete Aktivitaetsbereiche & Beobachtungs-Markierungen
var unlocked_activities: Array[String] = ["observe", "investigate"]
var marked_instances: Array[String] = []
var expanded_sectors: int = 0
var intro_completed: bool = false
# Sanfte Einstiegs-Orientierung (persistierbar & ueberspringbar)
var onboarding_dismissed: bool = false
var onboarding_steps: Array[String] = []
# Nachvollziehbarer Aenderungsverlauf (Chronik inkl. origin, category, caused_by_event_id, bookmarked)
var history: Array[Dictionary] = []
var _event_sequence: int = 0
var _rel_sequence: int = 1
var _exp_sequence: int = 0
var _inst_sequence: int = 2


func add_instance(instance: ManifestationInstance) -> void:
	instances[instance.instance_id] = instance
	_sync_inst_sequence_for_id(instance.instance_id)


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


func generate_next_experiment_id() -> String:
	_exp_sequence += 1
	return "exp_%04d" % _exp_sequence


func generate_next_instance_id(prefix: String = "manif_emergent") -> String:
	_inst_sequence += 1
	var candidate := "%s_%03d" % [prefix, _inst_sequence]
	while instances.has(candidate):
		_inst_sequence += 1
		candidate = "%s_%03d" % [prefix, _inst_sequence]
	return candidate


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
	payload: Dictionary = {},
	origin: String = "",
	category: String = "",
	caused_by_event_id: String = "",
	bookmarked: bool = false
) -> Dictionary:
	_event_sequence += 1
	var resolved_origin := origin if origin != "" else EventChronicleSystem.get_origin_for_event_type(event_type)
	var resolved_category := category if category != "" else EventChronicleSystem.get_category_for_event_type(event_type)
	var entry := {
		"event_id": "evt_%06d" % _event_sequence,
		"instance_id": instance_id,
		"sim_time": snappedf(sim_time, 0.01),
		"event_type": event_type,
		"summary_key": summary_key,
		"payload": payload.duplicate(true),
		"origin": resolved_origin,
		"category": resolved_category,
		"caused_by_event_id": caused_by_event_id,
		"bookmarked": bookmarked,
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
	for exp in experiments:
		var eid := String(exp.get("experiment_id", ""))
		if eid.begins_with("exp_"):
			var enum_v := eid.substr(4).to_int()
			if enum_v > _exp_sequence:
				_exp_sequence = enum_v
	for inst_id in instances.keys():
		_sync_inst_sequence_for_id(String(inst_id))


func _sync_rel_sequence_for_id(rel_id: String) -> void:
	if rel_id.begins_with("rel_harmonic_"):
		var num := rel_id.substr(13).to_int()
		if num > _rel_sequence:
			_rel_sequence = num


func _sync_inst_sequence_for_id(inst_id: String) -> void:
	var parts := inst_id.split("_")
	if not parts.is_empty():
		var tail := parts[parts.size() - 1]
		if tail.is_valid_int():
			var n := tail.to_int()
			if n > _inst_sequence:
				_inst_sequence = n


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
	trigger_summary_key: String = "",
	category: String = "",
	knowledge_stage: String = ""
) -> Dictionary:
	if insight_id == "" or insights.has(insight_id):
		return {}
	var def_entry := InsightSystem.get_definition(insight_id)
	var resolved_cat := category if category != "" else String(def_entry.get("category", "resonance"))
	var resolved_stage := knowledge_stage if knowledge_stage != "" else String(def_entry.get("default_stage", "understood"))
	var entry := {
		"insight_id": insight_id,
		"category": resolved_cat,
		"knowledge_stage": resolved_stage,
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
		{"insight_id": insight_id, "trigger_summary_key": trigger_summary_key, "category": resolved_cat},
		"insight",
		"insight",
		trigger_event_id
	)
	return entry.duplicate(true)


func upgrade_insight_stage(insight_id: String, new_stage: String) -> bool:
	if not insights.has(insight_id):
		return false
	var order := {"unknown": 0, "observed": 1, "investigated": 2, "understood": 3, "experimentally_confirmed": 4}
	var cur_stage := String(insights[insight_id].get("knowledge_stage", "understood"))
	if int(order.get(new_stage, 0)) > int(order.get(cur_stage, 0)):
		insights[insight_id]["knowledge_stage"] = new_stage
		return true
	return false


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


func is_instance_marked(instance_id: String) -> bool:
	return marked_instances.has(instance_id)


func toggle_instance_marked(instance_id: String) -> bool:
	if instance_id == "" or not instances.has(instance_id):
		return false
	if marked_instances.has(instance_id):
		marked_instances.erase(instance_id)
		return false
	marked_instances.append(instance_id)
	return true
