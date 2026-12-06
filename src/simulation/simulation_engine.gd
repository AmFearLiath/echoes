class_name SimulationEngine
extends RefCounted

## Zentraler Simulationskern fuer ECHOES (P0).
## Vollstaendig entkoppelt von Godot-Szenen, 3D-Visualisierung und UI.
## Kann headless und bildratenunabhaengig ausgefuehrt und getestet werden.

signal tick_completed(sim_time: float, tick_count: int)
signal state_reloaded()
signal instance_analyzed(instance_id: String)
signal pause_changed(is_paused: bool)
signal time_scale_changed(time_scale: float)
signal perspective_changed(perspective: String)

var definitions: DefinitionRepository
var clock: SimulationClock
var process: AutonomousResonanceProcess
var state: UniverseState


func _init(p_definitions: DefinitionRepository = null) -> void:
	definitions = p_definitions if p_definitions != null else DefinitionRepository.new()
	clock = SimulationClock.new()
	process = AutonomousResonanceProcess.new()
	state = UniverseState.new()


func initialize_default_universe(seed_value: int = 20261206) -> Dictionary:
	if definitions.get_all_definitions().is_empty():
		var load_res := definitions.load_from_file()
		if not load_res.ok:
			return load_res

	state = UniverseState.new()
	state.universe_id = "univ_echoes_p0_001"
	state.name_key = "APP_TITLE"
	state.seed = seed_value
	state.sim_time = 0.0
	state.tick_count = 0
	state.time_scale = 1.0
	state.is_paused = false
	state.active_perspective = "cosmic_diorama"
	state.selected_instance_id = ""

	clock.reset(0.0, 0, 1.0, false)

	var primary_def := definitions.get_definition("fixture_resonance_node")
	if primary_def.is_empty():
		return {"ok": false, "errors": ["Missing required definition 'fixture_resonance_node'."]}

	var primary := ManifestationInstance.create_from_definition(
		"manif_resonance_node_001",
		primary_def,
		Vector3(0.0, 0.0, 0.0),
		0.0
	)
	state.add_instance(primary)
	state.append_history(primary.instance_id, "initialized", "HIST_INITIALIZED", {"definition_id": primary.definition_id})

	var secondary_def := definitions.get_definition("fixture_harmonic_echo")
	if not secondary_def.is_empty():
		var secondary := ManifestationInstance.create_from_definition(
			"manif_harmonic_echo_002",
			secondary_def,
			Vector3(4.2, 0.9, -2.4),
			1.35
		)
		state.add_instance(secondary)
		state.append_history(secondary.instance_id, "initialized", "HIST_INITIALIZED", {"definition_id": secondary.definition_id})
		state.add_relationship(
			"rel_harmonic_001",
			primary.instance_id,
			secondary.instance_id,
			"REL_TYPE_HARMONIC_COUPLING",
			0.81
		)

	state_reloaded.emit()
	return {"ok": true, "errors": []}


func load_universe_state(new_state: UniverseState) -> void:
	state = new_state
	state.sync_event_sequence_from_history()
	clock.reset(state.sim_time, state.tick_count, state.time_scale, state.is_paused)
	pause_changed.emit(state.is_paused)
	time_scale_changed.emit(state.time_scale)
	perspective_changed.emit(state.active_perspective)
	state_reloaded.emit()


func advance_realtime(real_delta: float) -> int:
	var ticks := clock.accumulate_and_consume_ticks(real_delta)
	if ticks <= 0:
		return 0
	return step_ticks(ticks)


func step_ticks(tick_amount: int) -> int:
	if tick_amount <= 0:
		return 0
	for _i in range(tick_amount):
		var dt := clock.advance_one_tick()
		state.sim_time = clock.sim_time
		state.tick_count = clock.tick_count
		process.step(state, definitions, dt)
	tick_completed.emit(state.sim_time, state.tick_count)
	return tick_amount


func set_paused(paused: bool) -> void:
	if state.is_paused == paused:
		return
	state.is_paused = paused
	clock.set_paused(paused)
	pause_changed.emit(paused)


func toggle_paused() -> bool:
	set_paused(not state.is_paused)
	return state.is_paused


func set_time_scale(scale_value: float) -> void:
	clock.set_time_scale(scale_value)
	state.time_scale = clock.time_scale
	time_scale_changed.emit(state.time_scale)


func set_active_perspective(perspective: String) -> void:
	if perspective != "cosmic_diorama" and perspective != "living_universe":
		return
	if state.active_perspective == perspective:
		return
	state.active_perspective = perspective
	perspective_changed.emit(perspective)


func set_selected_instance_id(instance_id: String) -> void:
	if instance_id != "" and not state.instances.has(instance_id):
		return
	state.selected_instance_id = instance_id


## Reine Wissens-/Untersuchungsaktion: markiert eine Manifestation als analysiert,
## ohne deren physikalische Simulationswerte zu veraendern.
func investigate_instance(instance_id: String) -> bool:
	var inst := state.get_instance(instance_id)
	if inst == null:
		return false
	if inst.knowledge_status == "KNOWLEDGE_ANALYZED":
		return false
	inst.knowledge_status = "KNOWLEDGE_ANALYZED"
	state.append_history(instance_id, "analyzed", "HIST_ANALYZED", {"knowledge_status": inst.knowledge_status})
	instance_analyzed.emit(instance_id)
	return true


func get_summary_metrics() -> Dictionary:
	var total_phenomena := state.instances.size()
	var analyzed_count := 0
	for inst in state.instances.values():
		if inst.knowledge_status == "KNOWLEDGE_ANALYZED":
			analyzed_count += 1
	var knowledge_ratio := 0.0
	if total_phenomena > 0:
		# Beobachtete Manifestationen zaehlen als Basiswahrnehmung (20%), voll analysierte als 100%.
		var score := 0.0
		for inst in state.instances.values():
			score += 1.0 if inst.knowledge_status == "KNOWLEDGE_ANALYZED" else 0.25
		knowledge_ratio = clampf(score / float(total_phenomena), 0.0, 1.0)
	return {
		"discoveries": analyzed_count,
		"phenomena": total_phenomena,
		"resonances": state.relationships.size(),
		"knowledge_percent": int(round(knowledge_ratio * 100.0)),
	}
