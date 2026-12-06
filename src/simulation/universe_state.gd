class_name UniverseState
extends RefCounted

## Vollstaendiger, eigenstaendiger Simulationszustand eines Universums.
## Verwendet stabile IDs, versionierte Metadaten und keinerlei Szenen-Referenzen.

const CURRENT_SCHEMA_VERSION := 1
const MAX_HISTORY_ENTRIES := 120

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
# Liste von Beziehungen: { relationship_id, source_id, target_id, relation_type, strength }
var relationships: Array[Dictionary] = []
# Nachvollziehbarer Aenderungsverlauf
var history: Array[Dictionary] = []
var _event_sequence: int = 0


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


func add_relationship(
	relationship_id: String,
	source_id: String,
	target_id: String,
	relation_type: String,
	strength: float
) -> void:
	relationships.append({
		"relationship_id": relationship_id,
		"source_id": source_id,
		"target_id": target_id,
		"relation_type": relation_type,
		"strength": clampf(strength, 0.0, 1.0),
		"harmony": 0.78,
	})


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


func get_relationships_for(instance_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for rel in relationships:
		if String(rel.get("source_id", "")) == instance_id or String(rel.get("target_id", "")) == instance_id:
			out.append(rel.duplicate(true))
	return out


func get_history_for(instance_id: String, limit: int = 20) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(history.size() - 1, -1, -1):
		var entry: Dictionary = history[i]
		if instance_id == "" or String(entry.get("instance_id", "")) == instance_id:
			out.append(entry.duplicate(true))
			if out.size() >= limit:
				break
	return out
