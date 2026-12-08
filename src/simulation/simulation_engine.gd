class_name SimulationEngine
extends RefCounted

## Zentraler Simulationskern fuer ECHOES (P1).
## Koordiniert ResonanceSystem, EnergyFlowSystem und AutonomousResonanceProcess
## vollstaendig entkoppelt von Godot-Szenen, 3D-Visualisierung und UI.

signal tick_completed(sim_time: float, tick_count: int)
signal state_reloaded()
signal instance_analyzed(instance_id: String)
signal player_intervention_applied(instance_id: String, event_entry: Dictionary)
signal insight_unlocked(insight_entry: Dictionary)
signal onboarding_changed()
signal pause_changed(is_paused: bool)
signal time_scale_changed(time_scale: float)
signal perspective_changed(perspective: String)

const MIN_TUNABLE_FREQ_HZ: float = 0.20
const MAX_TUNABLE_FREQ_HZ: float = 1.45

var definitions: DefinitionRepository
var clock: SimulationClock
var resonance_system: ResonanceSystem
var energy_flow_system: EnergyFlowSystem
var process: AutonomousResonanceProcess
var insight_system: InsightSystem
var state: UniverseState


func _init(p_definitions: DefinitionRepository = null) -> void:
	definitions = p_definitions if p_definitions != null else DefinitionRepository.new()
	clock = SimulationClock.new()
	resonance_system = ResonanceSystem.new()
	energy_flow_system = EnergyFlowSystem.new()
	process = AutonomousResonanceProcess.new()
	insight_system = InsightSystem.new()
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
	resonance_system.reset_runtime_caches()
	insight_system.reset()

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
		var init_harmony := ResonanceSystem.compute_frequency_harmony(primary.frequency_hz, secondary.frequency_hz)
		var init_phase_sync := ResonanceSystem.compute_phase_sync(primary.phase, secondary.phase)
		state.add_relationship(
			"rel_harmonic_001",
			primary.instance_id,
			secondary.instance_id,
			"REL_TYPE_HARMONIC_COUPLING",
			0.81,
			init_harmony,
			init_phase_sync,
			"active"
		)

	state_reloaded.emit()
	insight_system.sync_from_state(state)
	return {"ok": true, "errors": []}


func load_universe_state(new_state: UniverseState) -> void:
	state = new_state
	state.sync_event_sequence_from_history()
	clock.reset(state.sim_time, state.tick_count, state.time_scale, state.is_paused)
	resonance_system.reset_runtime_caches()
	insight_system.sync_from_state(state)
	pause_changed.emit(state.is_paused)
	time_scale_changed.emit(state.time_scale)
	perspective_changed.emit(state.active_perspective)
	state_reloaded.emit()
	onboarding_changed.emit()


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

		for inst in state.instances.values():
			inst.tick_pre_energy = inst.energy_potential

		# 1. Resonanzbeziehungen & Kopplungsimpulse auswerten (ResonanceSystem)
		resonance_system.step(state, dt)
		# 2. Gerichtete Energiefluesse mit strikter Erhaltung ausfuehren (EnergyFlowSystem)
		energy_flow_system.step(state, dt)
		# 3. Intrinsische Manifestationsentwicklung + Kopplungs-/Energierueckkopplung
		process.step(state, definitions, dt)

	var newly_unlocked := insight_system.evaluate_new_events(state)
	for ins in newly_unlocked:
		insight_unlocked.emit(ins)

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
	if instance_id != "" and state.mark_onboarding_step("selected_manifestation"):
		onboarding_changed.emit()


## Meldet, dass der Spieler die Beziehungen / Energiefluesse einer Manifestation betrachtet hat.
func notify_relationship_examined(instance_id: String) -> Array[Dictionary]:
	if instance_id == "" or not state.instances.has(instance_id):
		return []
	if state.mark_onboarding_step("inspected_relationship"):
		onboarding_changed.emit()
	var unlocked := insight_system.on_relationship_examined(state, instance_id)
	for ins in unlocked:
		insight_unlocked.emit(ins)
	return unlocked


func mark_onboarding_step(step_id: String) -> void:
	if state.mark_onboarding_step(step_id):
		onboarding_changed.emit()


func set_onboarding_dismissed(dismissed: bool) -> void:
	if state.onboarding_dismissed == dismissed:
		return
	state.onboarding_dismissed = dismissed
	onboarding_changed.emit()


## Ermittelt die aktuelle, rein aus echtem Spielzustand abgeleitete Orientierungsphase (0..6).
func get_current_onboarding_step() -> String:
	if state.onboarding_dismissed:
		return "completed"
	if not state.has_onboarding_step("selected_manifestation"):
		return "select_manifestation"
	if not state.has_insight("insight_first_observation"):
		return "investigate_manifestation"
	if not state.has_onboarding_step("inspected_relationship") and not state.has_insight("insight_first_resonance"):
		return "inspect_relationship"
	if not state.has_insight("insight_first_intervention"):
		return "tune_frequency"
	if not state.has_insight("insight_harmonic_amplification") and not state.has_insight("insight_resonance_boundary"):
		return "observe_reaction"
	return "completed"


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
	state.mark_onboarding_step("investigated_manifestation")
	var unlocked := insight_system.on_instance_investigated(state, instance_id)
	for ins in unlocked:
		insight_unlocked.emit(ins)
	instance_analyzed.emit(instance_id)
	onboarding_changed.emit()
	return true


## P1/P1.1 Spielerinteraktion (Aktivitaetsbereich "Beeinflussen"):
## Kontrollierte Frequenzanpassung einer Manifestation mit kausaler Wirkung
## auf Resonanzbeziehungen, Nachbarn, Energiefluesse und Erkenntnissystem.
func tune_manifestation_frequency(instance_id: String, target_frequency_hz: float) -> Dictionary:
	var inst := state.get_instance(instance_id)
	if inst == null:
		return {"ok": false, "error": "Unknown manifestation instance: %s" % instance_id}

	var clamped_target := clampf(target_frequency_hz, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	var old_freq := inst.frequency_hz
	var delta_freq := clamped_target - old_freq
	if absf(delta_freq) < 0.001:
		return {"ok": false, "error": "Frequency change below minimum threshold."}

	# Vorher-Snapshot der staerksten verbundenen Beziehung fuer ehrliche kausale Rueckmeldung
	var primary_rel_id := ""
	var partner_id := ""
	var before_strength := -1.0
	var before_harmony := -1.0
	var before_flow := 0.0
	for rel in state.relationships:
		var s := String(rel.get("source_id", ""))
		var t_id := String(rel.get("target_id", ""))
		if s == instance_id or t_id == instance_id:
			var st := float(rel.get("strength", 0.0))
			if st > before_strength:
				before_strength = st
				before_harmony = float(rel.get("harmony", 0.0))
				primary_rel_id = String(rel.get("relationship_id", ""))
				partner_id = t_id if s == instance_id else s
	for fl in state.energy_flows:
		if String(fl.get("source_id", "")) == instance_id or String(fl.get("target_id", "")) == instance_id:
			before_flow = maxf(before_flow, float(fl.get("rate_per_sec", 0.0)))

	var old_offset := inst.frequency_offset
	var def_data := definitions.get_definition(inst.definition_id)
	var base_def_freq := float(def_data.get("base_properties", {}).get("frequency_hz", old_freq))

	# Offset relativ zur Definitions-Grundfrequenz nachfuehren, damit die Anpassung dauerhaft wirkt.
	inst.frequency_offset = clampf(clamped_target - base_def_freq, -0.95, 0.95)
	inst.frequency_hz = clamped_target
	inst.delta_frequency_hz = delta_freq
	inst.updated_at_sim_time = state.sim_time

	var event_entry := state.append_history(
		instance_id,
		"player_intervention",
		"HIST_PLAYER_FREQ_TUNED",
		{
			"property": "frequency_hz",
			"old_frequency": snappedf(old_freq, 0.001),
			"new_frequency": snappedf(clamped_target, 0.001),
			"delta_frequency": snappedf(delta_freq, 0.001),
			"old_offset": snappedf(old_offset, 0.001),
			"new_offset": snappedf(inst.frequency_offset, 0.001),
		}
	)

	# Unmittelbare Neubewertung der Resonanzbeziehungen (kausale Konsequenz aus Regeln).
	resonance_system.evaluate_relationships_now(state)

	var after_strength := -1.0
	var after_harmony := -1.0
	if primary_rel_id != "":
		for rel in state.relationships:
			if String(rel.get("relationship_id", "")) == primary_rel_id:
				after_strength = float(rel.get("strength", 0.0))
				after_harmony = float(rel.get("harmony", 0.0))
				break
	elif partner_id == "":
		# Naechsten Nachbarn fuer Harmonie-Kontext pruefen
		for other_id in state.instances.keys():
			if String(other_id) == instance_id:
				continue
			var other: ManifestationInstance = state.instances[other_id]
			if ResonanceSystem.compute_spatial_factor(inst.position, other.position) > 0.0:
				var h := ResonanceSystem.compute_frequency_harmony(inst.frequency_hz, other.frequency_hz)
				if h > after_harmony:
					after_harmony = h
					partner_id = String(other_id)

	state.mark_onboarding_step("applied_frequency_tune")
	var unlocked := insight_system.on_player_intervention(
		state,
		instance_id,
		String(event_entry.get("event_id", "")),
		before_strength,
		after_strength,
		before_flow
	)
	for ins in unlocked:
		insight_unlocked.emit(ins)

	player_intervention_applied.emit(instance_id, event_entry)
	onboarding_changed.emit()
	return {
		"ok": true,
		"event": event_entry,
		"new_frequency": clamped_target,
		"partner_id": partner_id,
		"before_strength": before_strength,
		"after_strength": after_strength,
		"before_harmony": before_harmony,
		"after_harmony": after_harmony,
		"unlocked_insights": unlocked,
	}


func get_summary_metrics() -> Dictionary:
	var total_phenomena := state.instances.size()
	var analyzed_count := 0
	for inst in state.instances.values():
		if inst.knowledge_status == "KNOWLEDGE_ANALYZED":
			analyzed_count += 1
	var unlocked_insights := state.insights.size()
	var total_insights := InsightSystem.get_total_insight_count()
	var insight_ratio := float(unlocked_insights) / float(maxi(1, total_insights))
	var analysis_ratio := float(analyzed_count) / float(maxi(1, total_phenomena))
	var knowledge_ratio := clampf(insight_ratio * 0.80 + analysis_ratio * 0.20, 0.0, 1.0)
	return {
		"discoveries": unlocked_insights,
		"total_insights": total_insights,
		"analyzed": analyzed_count,
		"phenomena": total_phenomena,
		"resonances": state.relationships.size(),
		"knowledge_percent": int(round(knowledge_ratio * 100.0)),
	}
