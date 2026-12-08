class_name ManifestationInstance
extends RefCounted

## Reine Datenrepraesentation einer konkreten Manifestations-Instanz im Universum.
## Vollstaendig unabhaengig von 3D-Nodes, Materialien und UI-Steuerelementen.

var instance_id: String = ""
var definition_id: String = ""
var position: Vector3 = Vector3.ZERO

var frequency_hz: float = 0.732
var frequency_offset: float = 0.0
var resonance: float = 0.82
var stability: float = 0.78
var intensity: float = 0.64
var coherence: float = 0.86
var energy_potential: float = 120.0

var phase: float = 0.0
var state_key: String = "STATE_STABLE_ACTIVE"
var knowledge_status: String = "KNOWLEDGE_OBSERVED"
var updated_at_sim_time: float = 0.0

# Letzter protokollierter Referenzwert fuer nachvollziehbaren Aenderungsverlauf.
var last_logged_resonance: float = 0.82
# Tatsaechliche Simulationsdeltas seit dem vorigen Tick (rein fuer transparente UI-Trends & Tests).
var delta_frequency_hz: float = 0.0
var delta_resonance: float = 0.0
var delta_stability: float = 0.0
var delta_intensity: float = 0.0
var delta_coherence: float = 0.0
var delta_energy_potential: float = 0.0
# Aktueller Netto-Resonanzeinfluss durch gekoppelte Nachbar-Manifestationen.
var last_coupling_influence: float = 0.0
# Aktuelle Netto-Energieflussrate in Einheiten pro Simulationssekunde (+ Zufluss, - Abfluss).
var net_energy_flow_rate: float = 0.0
# Fluechtige Per-Tick-Arbeitsfelder (nicht persistiert, vermeiden Hot-Path-Dictionary-Allokationen).
var tick_pre_energy: float = 0.0
var tick_coupling_res: float = 0.0
var tick_coupling_freq: float = 0.0
var tick_coupling_coh: float = 0.0
var tick_coupling_stab: float = 0.0


static func create_from_definition(
	p_instance_id: String,
	definition: Dictionary,
	p_position: Vector3,
	initial_phase: float = 0.0
) -> ManifestationInstance:
	var inst := ManifestationInstance.new()
	inst.instance_id = p_instance_id
	inst.definition_id = String(definition.get("id", ""))
	inst.position = p_position
	var bp: Dictionary = definition.get("base_properties", {})
	inst.frequency_hz = float(bp.get("frequency_hz", 0.5))
	inst.frequency_offset = 0.0
	inst.resonance = float(bp.get("resonance", 0.5))
	inst.stability = float(bp.get("stability", 0.75))
	inst.intensity = float(bp.get("intensity", 0.5))
	inst.coherence = float(bp.get("coherence", 0.8))
	inst.energy_potential = float(bp.get("energy_potential", 100.0))
	inst.phase = initial_phase
	inst.state_key = "STATE_STABLE_ACTIVE"
	inst.knowledge_status = "KNOWLEDGE_OBSERVED"
	inst.updated_at_sim_time = 0.0
	inst.last_logged_resonance = inst.resonance
	return inst


func to_dict() -> Dictionary:
	return {
		"instance_id": instance_id,
		"definition_id": definition_id,
		"pos_x": position.x,
		"pos_y": position.y,
		"pos_z": position.z,
		"frequency_hz": frequency_hz,
		"frequency_offset": frequency_offset,
		"resonance": resonance,
		"stability": stability,
		"intensity": intensity,
		"coherence": coherence,
		"energy_potential": energy_potential,
		"phase": phase,
		"state_key": state_key,
		"knowledge_status": knowledge_status,
		"updated_at_sim_time": updated_at_sim_time,
	}


static func from_dict(data: Dictionary) -> ManifestationInstance:
	var inst := ManifestationInstance.new()
	inst.instance_id = String(data.get("instance_id", ""))
	inst.definition_id = String(data.get("definition_id", ""))
	inst.position = Vector3(
		float(data.get("pos_x", 0.0)),
		float(data.get("pos_y", 0.0)),
		float(data.get("pos_z", 0.0))
	)
	inst.frequency_hz = float(data.get("frequency_hz", 0.5))
	inst.frequency_offset = float(data.get("frequency_offset", 0.0))
	inst.resonance = float(data.get("resonance", 0.5))
	inst.stability = float(data.get("stability", 0.75))
	inst.intensity = float(data.get("intensity", 0.5))
	inst.coherence = float(data.get("coherence", 0.8))
	inst.energy_potential = float(data.get("energy_potential", 100.0))
	inst.phase = float(data.get("phase", 0.0))
	inst.state_key = String(data.get("state_key", "STATE_STABLE_ACTIVE"))
	inst.knowledge_status = String(data.get("knowledge_status", "KNOWLEDGE_OBSERVED"))
	inst.updated_at_sim_time = float(data.get("updated_at_sim_time", 0.0))
	inst.last_logged_resonance = inst.resonance
	return inst
