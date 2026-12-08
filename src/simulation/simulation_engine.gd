class_name SimulationEngine
extends RefCounted

## Zentraler Simulationskern fuer ECHOES (P0 -> P1 -> P1.3).
## Koordiniert ResonanceSystem, EnergyFlowSystem, AutonomousResonanceProcess,
## InsightSystem sowie die modularen Gameplay-Systeme vollstaendig entkoppelt
## von Godot-Szenen, 3D-Visualisierung und UI.

signal tick_completed(sim_time: float, tick_count: int)
signal state_reloaded()
signal instance_analyzed(instance_id: String)
signal player_intervention_applied(instance_id: String, event_entry: Dictionary)
signal insight_unlocked(insight_entry: Dictionary)
signal activity_unlocked(activity_id: String)
signal experiment_completed(experiment_entry: Dictionary)
signal research_question_answered(question_entry: Dictionary)
signal sector_expanded(new_instance_id: String, definition_id: String)
signal manifestation_stabilized(instance_id: String)
signal manifestation_shaped(instance_id: String, mode: String)
signal goal_completed(goal_id: String)
signal tool_action_applied(tool_id: String, instance_id: String, result: Dictionary)
signal onboarding_changed()
signal pause_changed(is_paused: bool)
signal time_scale_changed(time_scale: float)
signal perspective_changed(perspective: String)

const MIN_TUNABLE_FREQ_HZ: float = 0.20
const MAX_TUNABLE_FREQ_HZ: float = 1.45
const CONDENSE_ENERGY_TRANSFER: float = 36.0
const MIN_DONOR_ENERGY_FOR_CONDENSE: float = 76.0

# Kanonische aeussere Sektor-Entdeckungen fuer "Erweitern" (deterministische Positionen)
const EXPANSION_SECTORS := [
	{"def_id": "manifestation_matter_nucleus", "offset": Vector3(-5.2, -0.6, -3.4), "phase": 0.65},
	{"def_id": "manifestation_stellar_ember", "offset": Vector3(1.8, 1.9, -6.2), "phase": 2.10},
	{"def_id": "manifestation_void_anomaly", "offset": Vector3(-4.6, 1.4, 4.2), "phase": 3.45},
]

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


func initialize_default_universe(seed_value: int = 20261206, universe_id_override: String = "univ_echoes_p0_001", slot_label_val: String = "") -> Dictionary:
	if definitions.get_all_definitions().is_empty():
		var load_res := definitions.load_from_file()
		if not load_res.ok:
			return load_res

	state = UniverseState.new()
	state.universe_id = universe_id_override
	state.slot_label = slot_label_val
	state.name_key = "APP_TITLE"
	state.seed = seed_value
	state.sim_time = 0.0
	state.tick_count = 0
	state.time_scale = 1.0
	state.is_paused = false
	state.active_perspective = "cosmic_diorama"
	state.selected_instance_id = ""
	state.unlocked_activities = ["observe", "investigate"]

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

	ResearchQuestionSystem.sync_questions(state)
	state_reloaded.emit()
	insight_system.sync_from_state(state)
	return {"ok": true, "errors": []}


func load_universe_state(new_state: UniverseState) -> void:
	state = new_state
	state.sync_event_sequence_from_history()
	clock.reset(state.sim_time, state.tick_count, state.time_scale, state.is_paused)
	resonance_system.reset_runtime_caches()
	insight_system.sync_from_state(state)
	ActivityProgressionSystem.evaluate_unlocks(state)
	ResearchQuestionSystem.sync_questions(state)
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

	# 4. Kontrollierte Experimente auswerten (O(aktive Experimente), 0 Overhead im Leerlauf)
	var finished_exps := ExperimentSystem.evaluate_running_experiments(state)
	for exp_rec in finished_exps:
		var exp_ins := insight_system.on_experiment_completed(state, exp_rec)
		for ins in exp_ins:
			insight_unlocked.emit(ins)
		experiment_completed.emit(exp_rec)

	# 5. Ereignisgebundene Erkenntnisse, Freischaltungen & Forschungsfragen pruefen
	var newly_unlocked := insight_system.evaluate_new_events(state)
	for ins in newly_unlocked:
		insight_unlocked.emit(ins)

	_sync_progression_and_questions()

	tick_completed.emit(state.sim_time, state.tick_count)
	return tick_amount


func _sync_progression_and_questions() -> void:
	var new_acts := ActivityProgressionSystem.evaluate_unlocks(state)
	for act_id in new_acts:
		activity_unlocked.emit(act_id)
	var answered_q := ResearchQuestionSystem.sync_questions(state)
	for q in answered_q:
		research_question_answered.emit(q)
	var done_goals := GoalSystem.sync_completed_goals(state)
	for gid in done_goals:
		var g_title_key := "GOAL_1_TITLE"
		for gspec in GoalSystem.GOALS:
			if String(gspec["id"]) == gid:
				g_title_key = String(gspec["title_key"])
				break
		state.append_history(
			state.selected_instance_id,
			"goal_completed",
			"HIST_GOAL_COMPLETED",
			{"goal_id": gid, "title_key": g_title_key},
			"insight",
			"insight"
		)
		goal_completed.emit(gid)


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


func notify_relationship_examined(instance_id: String) -> Array[Dictionary]:
	if instance_id == "" or not state.instances.has(instance_id):
		return []
	if state.mark_onboarding_step("inspected_relationship"):
		onboarding_changed.emit()
	var unlocked := insight_system.on_relationship_examined(state, instance_id)
	for ins in unlocked:
		insight_unlocked.emit(ins)
	_sync_progression_and_questions()
	return unlocked


func mark_onboarding_step(step_id: String) -> void:
	if state.mark_onboarding_step(step_id):
		onboarding_changed.emit()


func mark_intro_completed() -> void:
	if not state.intro_completed:
		state.intro_completed = true
		onboarding_changed.emit()


func set_onboarding_dismissed(dismissed: bool) -> void:
	if state.onboarding_dismissed == dismissed:
		return
	state.onboarding_dismissed = dismissed
	if dismissed:
		state.intro_completed = true
	onboarding_changed.emit()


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
	if not state.has_insight("insight_harmonic_amplification") and not state.has_insight("insight_resonance_boundary") and not state.has_insight("insight_controlled_experiment"):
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
	_sync_progression_and_questions()
	instance_analyzed.emit(instance_id)
	onboarding_changed.emit()
	return true


## P1/P1.3 Spielerinteraktion (Aktivitaetsbereich "Beeinflussen"):
## Kontrollierte Frequenzanpassung einer Manifestation mit kausaler Wirkung.
func tune_manifestation_frequency(instance_id: String, target_frequency_hz: float) -> Dictionary:
	var inst := state.get_instance(instance_id)
	if inst == null:
		return {"ok": false, "error": "Unknown manifestation instance: %s" % instance_id}

	var clamped_target := clampf(target_frequency_hz, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	var old_freq := inst.frequency_hz
	var delta_freq := clamped_target - old_freq
	if absf(delta_freq) < 0.001:
		return {"ok": false, "error": "Frequency change below minimum threshold."}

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
	_sync_progression_and_questions()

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


## P1.3 Aktivitaetsbereich "Experimentieren":
## Startet ein kontrolliertes Hypothesen-Experiment direkt auf dem echten Simulationskern.
func start_experiment(
	subject_id: String,
	partner_id: String,
	hypothesis_id: String,
	target_frequency_hz: float
) -> Dictionary:
	if not state.instances.has(subject_id):
		return {"ok": false, "error": "Unknown subject instance."}
	var resolved_partner := partner_id
	if resolved_partner == "" or not state.instances.has(resolved_partner) or resolved_partner == subject_id:
		for other_id in state.get_sorted_instance_ids():
			if other_id != subject_id:
				resolved_partner = other_id
				break

	var before_snap := ExperimentSystem.capture_snapshot(state, subject_id, resolved_partner)
	var subj := state.get_instance(subject_id)
	var test_freq := clampf(target_frequency_hz, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	if absf(test_freq - subj.frequency_hz) < 0.01:
		test_freq = clampf(subj.frequency_hz + (0.05 if subj.frequency_hz < 1.3 else -0.05), MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)

	var tune_res := tune_manifestation_frequency(subject_id, test_freq)
	if not tune_res.ok:
		return tune_res

	var trigger_ev_id := String(tune_res.get("event", {}).get("event_id", ""))
	var exp_rec := ExperimentSystem.register_experiment(
		state,
		subject_id,
		resolved_partner,
		hypothesis_id,
		test_freq,
		before_snap,
		trigger_ev_id
	)
	return {
		"ok": true,
		"experiment": exp_rec,
		"tune_result": tune_res,
	}


## P1.3 Aktivitaetsbereich "Gestalten" (Modus 1):
## Richtet Frequenz & Phase einer Manifestation harmonisch an einem Partner aus,
## sodass das echte ResonanceSystem eine stabile Resonanzbruecke ausbilden/staerken kann.
func shape_resonance_alignment(source_id: String, target_id: String) -> Dictionary:
	var src := state.get_instance(source_id)
	var dst := state.get_instance(target_id)
	if src == null or dst == null or source_id == target_id:
		return {"ok": false, "error": "Invalid source or target manifestation for shaping."}
	if ResonanceSystem.compute_spatial_factor(src.position, dst.position) <= 0.0:
		return {"ok": false, "error": "Target is outside resonance distance."}

	var mid_freq := clampf(lerpf(src.frequency_hz, dst.frequency_hz, 0.72), MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	var def_data := definitions.get_definition(src.definition_id)
	var base_freq := float(def_data.get("base_properties", {}).get("frequency_hz", src.frequency_hz))
	src.frequency_offset = clampf(mid_freq - base_freq, -0.95, 0.95)
	src.frequency_hz = mid_freq
	# Sanfte Phasenannaeherung ohne physikalische Regelverletzung
	src.phase = lerpf(src.phase, dst.phase, 0.55)
	src.updated_at_sim_time = state.sim_time

	var ev := state.append_history(
		source_id,
		"player_shaping",
		"HIST_PLAYER_SHAPING_ALIGN",
		{"partner_id": target_id, "aligned_frequency": snappedf(mid_freq, 0.001)},
		"player",
		"player"
	)

	# Sofortige zweifache Resonanzauswertung (erlaubt reale Brueckenbildung bei hoher Harmonie)
	resonance_system.evaluate_relationships_now(state)
	resonance_system.evaluate_relationships_now(state)

	var unlocked := insight_system.on_shaping_applied(state, source_id, String(ev.get("event_id", "")))
	for ins in unlocked:
		insight_unlocked.emit(ins)
	_sync_progression_and_questions()
	manifestation_shaped.emit(source_id, "align")
	return {"ok": true, "event": ev, "partner_id": target_id, "new_frequency": mid_freq}


## P1.3 Aktivitaetsbereich "Gestalten" (Modus 2):
## Kondensiert eine neue Manifestation aus realem Energieueberschuss eines Spenders
## unter strikter Nullsummen-Energieerhaltung (Spender verliert exakt E, neue Manifestation erhaelt E).
func shape_condense_manifestation(donor_id: String, definition_id: String = "fixture_harmonic_echo") -> Dictionary:
	var donor := state.get_instance(donor_id)
	if donor == null:
		return {"ok": false, "error": "Unknown donor manifestation."}
	if donor.energy_potential < MIN_DONOR_ENERGY_FOR_CONDENSE:
		return {"ok": false, "error": "Insufficient donor energy potential for condensation."}
	var def_data := definitions.get_definition(definition_id)
	if def_data.is_empty():
		return {"ok": false, "error": "Unknown definition '%s'." % definition_id}

	var idx := state.instances.size()
	var angle := float(idx) * 1.65 + 0.45
	var pos := donor.position + Vector3(cos(angle) * 4.8, sin(angle * 0.7) * 1.1, sin(angle) * 4.8)
	var new_id := state.generate_next_instance_id("manif_shaped")
	var new_inst := ManifestationInstance.create_from_definition(new_id, def_data, pos, donor.phase * 0.8)

	# STRIKTE NULLSUMMEN-ENERGIEERHALTUNG!
	donor.energy_potential -= CONDENSE_ENERGY_TRANSFER
	new_inst.energy_potential = CONDENSE_ENERGY_TRANSFER
	new_inst.frequency_hz = clampf(donor.frequency_hz * 0.96, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	var base_f := float(def_data.get("base_properties", {}).get("frequency_hz", new_inst.frequency_hz))
	new_inst.frequency_offset = clampf(new_inst.frequency_hz - base_f, -0.95, 0.95)
	new_inst.updated_at_sim_time = state.sim_time
	state.add_instance(new_inst)

	var ev := state.append_history(
		new_id,
		"manifestation_condensed",
		"HIST_MANIFESTATION_CONDENSED",
		{"donor_id": donor_id, "definition_id": definition_id, "transferred_energy": CONDENSE_ENERGY_TRANSFER},
		"player",
		"manifestation"
	)

	resonance_system.evaluate_relationships_now(state)
	resonance_system.evaluate_relationships_now(state)

	var unlocked := insight_system.on_shaping_applied(state, new_id, String(ev.get("event_id", "")))
	for ins in unlocked:
		insight_unlocked.emit(ins)
	_sync_progression_and_questions()
	manifestation_shaped.emit(new_id, "condense")
	return {"ok": true, "instance_id": new_id, "donor_id": donor_id, "event": ev}


## P1.3 Aktivitaetsbereich "Erhalten":
## Harmonische Stabilisierung einer schwankenden oder gefaehrdeten Manifestation
## (daempft Frequenzspannung, staerkt Kohaerenz & Stabilitaet ohne Energie zu erzeugen).
func stabilize_manifestation(instance_id: String) -> Dictionary:
	var inst := state.get_instance(instance_id)
	if inst == null:
		return {"ok": false, "error": "Unknown manifestation instance."}

	var before_stab := inst.stability
	var before_coh := inst.coherence
	var def_data := definitions.get_definition(inst.definition_id)
	var base_freq := float(def_data.get("base_properties", {}).get("frequency_hz", inst.frequency_hz))

	# Wenn ein Nachbar existiert, sanft in Richtung stabiler Harmonie daempfen
	var target_freq := base_freq
	var rels := state.get_relationships_for(instance_id)
	var partner_id := ""
	if not rels.is_empty():
		var r0: Dictionary = rels[0]
		partner_id = String(r0["target_id"]) if String(r0["source_id"]) == instance_id else String(r0["source_id"])
		var partner := state.get_instance(partner_id)
		if partner != null:
			target_freq = lerpf(inst.frequency_hz, partner.frequency_hz, 0.45)

	inst.frequency_hz = clampf(lerpf(inst.frequency_hz, target_freq, 0.55), MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	inst.frequency_offset = clampf(inst.frequency_hz - base_freq, -0.95, 0.95)
	inst.coherence = clampf(inst.coherence + 0.14, 0.10, 0.98)
	inst.stability = clampf(inst.stability + 0.18, 0.15, 0.98)
	inst.updated_at_sim_time = state.sim_time
	if inst.stability >= 0.75 and inst.state_key == "STATE_FLUCTUATING_ACTIVE":
		inst.state_key = "STATE_STABLE_ACTIVE"

	var ev := state.append_history(
		instance_id,
		"player_stabilization",
		"HIST_PLAYER_STABILIZED",
		{
			"before_stability": snappedf(before_stab, 0.001),
			"after_stability": snappedf(inst.stability, 0.001),
			"before_coherence": snappedf(before_coh, 0.001),
			"after_coherence": snappedf(inst.coherence, 0.001),
			"partner_id": partner_id,
		},
		"player",
		"player"
	)

	resonance_system.evaluate_relationships_now(state)
	var unlocked := insight_system.on_stabilization_applied(state, instance_id, String(ev.get("event_id", "")))
	for ins in unlocked:
		insight_unlocked.emit(ins)
	_sync_progression_and_questions()
	manifestation_stabilized.emit(instance_id)
	return {"ok": true, "event": ev, "partner_id": partner_id, "after_stability": inst.stability}


## P1.3 Aktivitaetsbereich "Erweitern":
## Erschliesst den naechsten kosmischen Sektor und entdeckt eine dort autonom bestehende Phaenomenfamilie.
func expand_universe_sector() -> Dictionary:
	if state.expanded_sectors >= EXPANSION_SECTORS.size():
		return {"ok": false, "error": "All currently observable outer sectors have been explored."}

	var spec: Dictionary = EXPANSION_SECTORS[state.expanded_sectors]
	var def_id := String(spec["def_id"])
	var def_data := definitions.get_definition(def_id)
	if def_data.is_empty():
		return {"ok": false, "error": "Missing expansion definition '%s'." % def_id}

	state.expanded_sectors += 1
	var new_id := state.generate_next_instance_id("manif_sector")
	var inst := ManifestationInstance.create_from_definition(new_id, def_data, spec["offset"], float(spec["phase"]))
	inst.updated_at_sim_time = state.sim_time
	state.add_instance(inst)

	var ev := state.append_history(
		new_id,
		"sector_discovered",
		"HIST_SECTOR_DISCOVERED",
		{"sector_index": state.expanded_sectors, "definition_id": def_id},
		"player",
		"manifestation"
	)

	resonance_system.evaluate_relationships_now(state)
	var unlocked := insight_system.on_sector_expanded(state, new_id, String(ev.get("event_id", "")))
	for ins in unlocked:
		insight_unlocked.emit(ins)
	_sync_progression_and_questions()
	sector_expanded.emit(new_id, def_id)
	return {"ok": true, "instance_id": new_id, "definition_id": def_id, "sector_index": state.expanded_sectors, "event": ev}


func toggle_instance_marked(instance_id: String) -> bool:
	return state.toggle_instance_marked(instance_id)


func toggle_event_bookmarked(event_id: String) -> bool:
	return EventChronicleSystem.toggle_bookmark(state, event_id)


# ============================================================================
# Gameplay-Werkzeug- & Kontextinteraktions-Schnittstellen (UI -> Gameplay -> Sim)
# ============================================================================

## Werkzeug 1: Resonanzscanner – scannt Manifestation, deckt verborgene Eigenschaften auf,
## schaltet Erkenntnisse frei und hebt latente Wechselwirkungen hervor.
func apply_scanner_tool(instance_id: String) -> Dictionary:
	var inst := state.get_instance(instance_id)
	if inst == null:
		return {"ok": false, "error": "Unknown manifestation instance."}
	var first_scan := inst.knowledge_status != "KNOWLEDGE_ANALYZED"
	investigate_instance(instance_id)
	state.mark_onboarding_step("tool_used_scanner")
	var rels := state.get_relationships_for(instance_id)
	if not rels.is_empty():
		notify_relationship_examined(instance_id)
	if not first_scan:
		state.append_history(
			instance_id,
			"tool_scan",
			"HIST_ANALYZED",
			{"definition_id": inst.definition_id, "resonance": snappedf(inst.resonance, 0.001)},
			"insight",
			"insight"
		)
	_sync_progression_and_questions()
	var res := {
		"ok": true,
		"tool_id": "scanner",
		"instance_id": instance_id,
		"first_scan": first_scan,
		"relationship_count": rels.size(),
	}
	tool_action_applied.emit("scanner", instance_id, res)
	return res


## Werkzeug 2: Energieimpuls – sendet einen gezielten Resonanzimpuls mit
## manifestationstyp-spezifischer Reaktion (kein blosser Schieberegler!).
func apply_impulse_tool(instance_id: String, target_frequency_hz: float = -1.0) -> Dictionary:
	var inst := state.get_instance(instance_id)
	if inst == null:
		return {"ok": false, "error": "Unknown manifestation instance."}

	var def_data := definitions.get_definition(inst.definition_id)
	var profile := VisualProfileRegistry.resolve_profile_id(def_data)

	# Partner bestimmen, um harmonische Zielrichtung zu berechnen
	var partner_id := ""
	var rels := state.get_relationships_for(instance_id)
	if not rels.is_empty():
		var r0: Dictionary = rels[0]
		partner_id = String(r0["target_id"]) if String(r0["source_id"]) == instance_id else String(r0["source_id"])
	else:
		for other_id in state.get_sorted_instance_ids():
			if other_id != instance_id:
				partner_id = other_id
				break

	var chosen_hz := target_frequency_hz
	if chosen_hz < 0.0:
		var partner := state.get_instance(partner_id) if partner_id != "" else null
		if partner != null:
			# Sanfte harmonische Annaeherung (oder Resonanz-Akzentuierung bei bereits hohem Gleichklang)
			var diff := absf(inst.frequency_hz - partner.frequency_hz)
			if diff > 0.025:
				chosen_hz = lerpf(inst.frequency_hz, partner.frequency_hz, 0.72)
			else:
				chosen_hz = clampf(partner.frequency_hz + 0.045, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
		else:
			chosen_hz = clampf(inst.frequency_hz + 0.08, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)

	var tune_res := tune_manifestation_frequency(instance_id, chosen_hz)
	if not bool(tune_res.get("ok", false)):
		return tune_res

	# Typ-spezifische physische Reaktion der Manifestation (kein Energie-Cheating!)
	var reaction_key := "IMPULSE_REACT_CRYSTAL"
	match profile:
		"profile_resonance_structure":
			inst.coherence = clampf(inst.coherence + 0.05, 0.1, 0.99)
			inst.resonance = clampf(inst.resonance + 0.06, 0.05, 0.99)
			reaction_key = "IMPULSE_REACT_CRYSTAL"
		"profile_origin_echo":
			inst.resonance = clampf(inst.resonance + 0.08, 0.05, 0.99)
			inst.phase = fposmod(inst.phase + 0.35, TAU)
			reaction_key = "IMPULSE_REACT_ECHO"
		"profile_matter_formation":
			inst.stability = clampf(inst.stability + 0.07, 0.15, 0.99)
			reaction_key = "IMPULSE_REACT_MATTER"
		"profile_stellar_phenomenon":
			inst.intensity = clampf(inst.intensity + 0.09, 0.10, 0.99)
			reaction_key = "IMPULSE_REACT_STELLAR"
		"profile_unknown_anomaly":
			inst.phase = fposmod(inst.phase + 0.85, TAU)
			inst.stability = clampf(inst.stability - 0.04, 0.20, 0.99)
			reaction_key = "IMPULSE_REACT_VOID"
		_:
			inst.resonance = clampf(inst.resonance + 0.05, 0.05, 0.99)

	state.mark_onboarding_step("tool_used_impulse")
	resonance_system.evaluate_relationships_now(state)
	_sync_progression_and_questions()

	tune_res["tool_id"] = "impulse"
	tune_res["reaction_key"] = reaction_key
	tune_res["profile"] = profile
	if String(tune_res.get("partner_id", "")) == "" and partner_id != "":
		tune_res["partner_id"] = partner_id
	tool_action_applied.emit("impulse", instance_id, tune_res)
	return tune_res


## Werkzeug 3: Verbindungsgenerator – knuepft eine neue reale Resonanzverbindung
## zwischen zwei beliebigen Manifestationen oder staerkt eine bestehende Kopplung.
func apply_link_generator_tool(source_id: String, target_id: String, dissolve_existing: bool = false) -> Dictionary:
	var src := state.get_instance(source_id)
	var dst := state.get_instance(target_id)
	if src == null or dst == null or source_id == target_id:
		return {"ok": false, "error": "Two distinct manifestations are required for linking."}

	var existing := state.get_relationship_between(source_id, target_id)
	if dissolve_existing and not existing.is_empty():
		var removed := state.remove_relationship(String(existing.get("relationship_id", "")))
		var ev_dis := state.append_history(
			source_id,
			"player_link_dissolved",
			"HIST_LINK_DISSOLVED",
			{"partner_id": target_id, "relationship_id": String(removed.get("relationship_id", ""))},
			"player",
			"resonance"
		)
		energy_flow_system.step(state, 0.1)
		_sync_progression_and_questions()
		var res_dis := {"ok": true, "tool_id": "link_generator", "mode": "dissolved", "partner_id": target_id, "event": ev_dis}
		tool_action_applied.emit("link_generator", source_id, res_dis)
		return res_dis

	# Frequenzen sanft in gemeinsamen Resonanzkorridor fuehren
	var mid_hz := clampf((src.frequency_hz + dst.frequency_hz) * 0.5, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	src.frequency_hz = lerpf(src.frequency_hz, mid_hz, 0.65)
	dst.frequency_hz = lerpf(dst.frequency_hz, mid_hz, 0.55)
	var src_def := definitions.get_definition(src.definition_id)
	var dst_def := definitions.get_definition(dst.definition_id)
	src.frequency_offset = clampf(src.frequency_hz - float(src_def.get("base_properties", {}).get("frequency_hz", src.frequency_hz)), -0.95, 0.95)
	dst.frequency_offset = clampf(dst.frequency_hz - float(dst_def.get("base_properties", {}).get("frequency_hz", dst.frequency_hz)), -0.95, 0.95)

	var harmony := ResonanceSystem.compute_frequency_harmony(src.frequency_hz, dst.frequency_hz)
	var phase_sync := ResonanceSystem.compute_phase_sync(src.phase, dst.phase)
	var mode := "strengthened"
	if existing.is_empty():
		mode = "created"
		var new_rel_id := state.generate_next_relationship_id()
		state.add_relationship(
			new_rel_id,
			source_id,
			target_id,
			"REL_TYPE_HARMONIC_COUPLING",
			clampf(0.58 + harmony * 0.28, 0.45, 0.95),
			harmony,
			phase_sync,
			"active"
		)
	else:
		for rel in state.relationships:
			if String(rel.get("relationship_id", "")) == String(existing.get("relationship_id", "")):
				rel["strength"] = clampf(float(rel.get("strength", 0.5)) + 0.16, 0.25, 0.99)
				rel["harmony"] = maxf(float(rel.get("harmony", 0.5)), harmony)
				rel["pattern_state"] = "resonant_peak" if float(rel["strength"]) >= 0.85 else "active"
				break

	state.mark_onboarding_step("tool_used_link_generator")
	var ev := state.append_history(
		source_id,
		"player_link_created",
		"HIST_LINK_CREATED",
		{"partner_id": target_id, "mode": mode, "harmony": snappedf(harmony, 0.001)},
		"player",
		"resonance"
	)
	resonance_system.evaluate_relationships_now(state)
	energy_flow_system.step(state, 0.1)
	var unlocked_rel := insight_system.on_relationship_examined(state, source_id)
	for ins in unlocked_rel:
		insight_unlocked.emit(ins)
	var unlocked_shape := insight_system.on_shaping_applied(state, source_id, String(ev.get("event_id", "")))
	for ins in unlocked_shape:
		insight_unlocked.emit(ins)
	_sync_progression_and_questions()

	var res := {
		"ok": true,
		"tool_id": "link_generator",
		"mode": mode,
		"source_id": source_id,
		"partner_id": target_id,
		"harmony": harmony,
		"event": ev,
	}
	tool_action_applied.emit("link_generator", source_id, res)
	manifestation_shaped.emit(source_id, "link")
	return res


## Werkzeug 4: Stabilisator – daempft Schwankungen und bewahrt instabile Zustaende.
func apply_stabilizer_tool(instance_id: String) -> Dictionary:
	var res := stabilize_manifestation(instance_id)
	if bool(res.get("ok", false)):
		state.mark_onboarding_step("tool_used_stabilizer")
		_sync_progression_and_questions()
		res["tool_id"] = "stabilizer"
		tool_action_applied.emit("stabilizer", instance_id, res)
	return res


## Werkzeug 5: Manipulator – moduliert Struktur, Phase und Schwingungscharakter einer Manifestation.
func apply_manipulator_tool(instance_id: String, mode: String = "modulate") -> Dictionary:
	var inst := state.get_instance(instance_id)
	if inst == null:
		return {"ok": false, "error": "Unknown manifestation instance."}

	if mode == "condense":
		var cond := shape_condense_manifestation(instance_id)
		if bool(cond.get("ok", false)):
			state.mark_onboarding_step("tool_used_manipulator")
			_sync_progression_and_questions()
			cond["tool_id"] = "manipulator"
			tool_action_applied.emit("manipulator", instance_id, cond)
		return cond

	var def_data := definitions.get_definition(inst.definition_id)
	var base_freq := float(def_data.get("base_properties", {}).get("frequency_hz", inst.frequency_hz))
	var old_freq := inst.frequency_hz
	# Struktur-Modulation: hebt innere Ordnung & schaltet in eine harmonisch reichere Schwingungsmode
	var shift := 0.065 if inst.frequency_hz <= base_freq else -0.055
	inst.frequency_hz = clampf(inst.frequency_hz + shift, MIN_TUNABLE_FREQ_HZ, MAX_TUNABLE_FREQ_HZ)
	inst.frequency_offset = clampf(inst.frequency_hz - base_freq, -0.95, 0.95)
	inst.coherence = clampf(inst.coherence + 0.09, 0.12, 0.99)
	inst.intensity = clampf(inst.intensity + 0.07, 0.12, 0.99)
	inst.phase = fposmod(inst.phase + 0.62, TAU)
	inst.updated_at_sim_time = state.sim_time
	if inst.resonance >= 0.72 and inst.coherence >= 0.80:
		inst.state_key = "STATE_RESONANCE_PEAK"

	state.mark_onboarding_step("tool_used_manipulator")
	var ev := state.append_history(
		instance_id,
		"tool_modulation",
		"HIST_TOOL_MODULATED",
		{
			"old_frequency": snappedf(old_freq, 0.001),
			"new_frequency": snappedf(inst.frequency_hz, 0.001),
			"coherence": snappedf(inst.coherence, 0.001),
		},
		"player",
		"player"
	)
	resonance_system.evaluate_relationships_now(state)
	var unlocked := insight_system.on_shaping_applied(state, instance_id, String(ev.get("event_id", "")))
	for ins in unlocked:
		insight_unlocked.emit(ins)
	_sync_progression_and_questions()

	var partner_id := ""
	var rels := state.get_relationships_for(instance_id)
	if not rels.is_empty():
		var r0: Dictionary = rels[0]
		partner_id = String(r0["target_id"]) if String(r0["source_id"]) == instance_id else String(r0["source_id"])

	var res := {
		"ok": true,
		"tool_id": "manipulator",
		"mode": "modulate",
		"instance_id": instance_id,
		"partner_id": partner_id,
		"new_frequency": inst.frequency_hz,
		"event": ev,
	}
	tool_action_applied.emit("manipulator", instance_id, res)
	manifestation_shaped.emit(instance_id, "modulate")
	return res


## Direkte Kontextaktion "Energie zufuehren":
## Kanalisiert real existierende Energie vom energiereichsten Partner zur Ziel-Manifestation
## unter strikter Nullsummen-Energieerhaltung!
func apply_feed_energy_action(target_id: String, amount: float = 12.0) -> Dictionary:
	var target := state.get_instance(target_id)
	if target == null:
		return {"ok": false, "error": "Unknown target manifestation."}

	var best_donor: ManifestationInstance = null
	for inst in state.instances.values():
		if inst.instance_id == target_id:
			continue
		if inst.energy_potential > 28.0:
			if best_donor == null or inst.energy_potential > best_donor.energy_potential:
				best_donor = inst

	if best_donor == null:
		return {"ok": false, "error": "No partner manifestation has transferable energy reserve."}

	var transfer := clampf(amount, 4.0, best_donor.energy_potential - 20.0)
	if transfer <= 0.5:
		return {"ok": false, "error": "Insufficient transferable energy."}

	# STRIKTE NULLSUMMEN-ENERGIEERHALTUNG!
	best_donor.energy_potential -= transfer
	target.energy_potential += transfer
	target.intensity = clampf(target.intensity + 0.08, 0.1, 0.99)
	target.resonance = clampf(target.resonance + 0.05, 0.05, 0.99)
	target.updated_at_sim_time = state.sim_time
	best_donor.updated_at_sim_time = state.sim_time

	state.mark_onboarding_step("energy_channeled")
	var ev := state.append_history(
		target_id,
		"energy_channeled",
		"HIST_ENERGY_CHANNELED",
		{"donor_id": best_donor.instance_id, "partner_id": best_donor.instance_id, "amount": snappedf(transfer, 0.01)},
		"player",
		"energy"
	)
	resonance_system.evaluate_relationships_now(state)
	energy_flow_system.step(state, 0.1)
	_sync_progression_and_questions()

	var res := {
		"ok": true,
		"tool_id": "feed_energy",
		"target_id": target_id,
		"donor_id": best_donor.instance_id,
		"partner_id": best_donor.instance_id,
		"transferred": transfer,
		"event": ev,
	}
	tool_action_applied.emit("feed_energy", target_id, res)
	return res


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
	var journey := ActivityProgressionSystem.get_player_journey_phase(state)
	return {
		"discoveries": unlocked_insights,
		"total_insights": total_insights,
		"analyzed": analyzed_count,
		"phenomena": total_phenomena,
		"resonances": state.relationships.size(),
		"knowledge_percent": int(round(knowledge_ratio * 100.0)),
		"progress_percent": GoalSystem.compute_progress_percent(state),
		"journey_phase_index": int(journey.get("index", 1)),
		"journey_phase_title_key": String(journey.get("title_key", "JOURNEY_PHASE_1_TITLE")),
	}
