class_name WalkthroughHarness
extends RefCounted

## Wiederverwendbare Testinfrastruktur fuer fachliche Simulationsdurchlaeufe (Walkthroughs 1-7).
## Erzeugt reproduzierbare Ausgangszustaende, fuehrt kontrollierte Zeitlaeufe aus
## und prueft Kausalitaet, Energieerhaltung und Ereignishistorie.

var definitions: DefinitionRepository
var engine: SimulationEngine
var initial_total_energy: float = 0.0


func _init() -> void:
	definitions = DefinitionRepository.new()
	definitions.load_from_file()
	engine = SimulationEngine.new(definitions)


func create_empty_scenario(universe_id: String, seed_value: int) -> void:
	engine.state = UniverseState.new()
	engine.state.universe_id = universe_id
	engine.state.seed = seed_value
	engine.clock.reset(0.0, 0, 1.0, false)
	engine.resonance_system.reset_runtime_caches()
	initial_total_energy = 0.0


func spawn_manifestation(
	instance_id: String,
	definition_id: String,
	pos: Vector3,
	initial_energy: float,
	target_freq_hz: float = -1.0,
	initial_phase: float = 0.0
) -> ManifestationInstance:
	var def_data := definitions.get_definition(definition_id)
	var inst := ManifestationInstance.create_from_definition(instance_id, def_data, pos, initial_phase)
	inst.energy_potential = initial_energy
	if target_freq_hz > 0.0:
		var base_f := float(def_data.get("base_properties", {}).get("frequency_hz", target_freq_hz))
		inst.frequency_offset = target_freq_hz - base_f
		inst.frequency_hz = target_freq_hz
	engine.state.add_instance(inst)
	engine.state.append_history(instance_id, "initialized", "HIST_INITIALIZED", {"definition_id": definition_id})
	initial_total_energy = engine.state.get_total_energy_potential()
	return inst


func run_seconds(sim_seconds: float) -> void:
	var ticks := int(round(sim_seconds / SimulationClock.FIXED_STEP_SEC))
	engine.step_ticks(ticks)


func has_event(event_type: String, instance_id: String = "") -> bool:
	for ev in engine.state.history:
		if String(ev.get("event_type", "")) != event_type:
			continue
		if instance_id == "" or String(ev.get("instance_id", "")) == instance_id:
			return true
	return false


func count_events(event_type: String) -> int:
	var n := 0
	for ev in engine.state.history:
		if String(ev.get("event_type", "")) == event_type:
			n += 1
	return n
