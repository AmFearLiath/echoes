class_name AutonomousResonanceProcess
extends RefCounted

## Deterministischer autonomer Simulationsprozess fuer P0.
## Berechnet kontinuierliche harmonische Schwingungen, gekoppelte Resonanz
## und Zustandsuebergaenge in O(N + R) rein auf Datenebene (ohne Rendering-Abhaengigkeit).


func step(universe: UniverseState, definitions: DefinitionRepository, dt: float) -> void:
	if universe == null or definitions == null or dt <= 0.0:
		return

	# Sortierte ID-Reihenfolge garantiert strikten Determinismus unabhaengig von Dictionary-Reihenfolge.
	var ids := universe.get_sorted_instance_ids()
	var prev_resonances: Dictionary = {}
	for id in ids:
		var inst: ManifestationInstance = universe.instances[id]
		prev_resonances[id] = inst.resonance

	# Adjazenzliste einmal pro Tick aufbauen: O(N + R) statt O(N * R).
	var coupling_by_id: Dictionary = {}
	for rel in universe.relationships:
		var s_id := String(rel.get("source_id", ""))
		var t_id := String(rel.get("target_id", ""))
		var strength := float(rel.get("strength", 0.5))
		if prev_resonances.has(s_id) and prev_resonances.has(t_id):
			var bonus_for_s := (float(prev_resonances[t_id]) - 0.5) * strength * 0.08
			var bonus_for_t := (float(prev_resonances[s_id]) - 0.5) * strength * 0.08
			coupling_by_id[s_id] = float(coupling_by_id.get(s_id, 0.0)) + bonus_for_s
			coupling_by_id[t_id] = float(coupling_by_id.get(t_id, 0.0)) + bonus_for_t

	var def_cache: Dictionary = {}
	for id in ids:
		var inst: ManifestationInstance = universe.instances[id]
		var def_id := inst.definition_id
		if not def_cache.has(def_id):
			def_cache[def_id] = definitions.get_definition(def_id)
		var def_data: Dictionary = def_cache[def_id]
		if def_data.is_empty():
			continue
		var coupling_bonus := float(coupling_by_id.get(id, 0.0))
		_step_instance(universe, inst, def_data, coupling_bonus, dt)

	# Beziehungsstaerken einmal pro Tick anhand aktueller Kohaerenz aktualisieren.
	for rel in universe.relationships:
		var s_id := String(rel.get("source_id", ""))
		var t_id := String(rel.get("target_id", ""))
		if universe.instances.has(s_id) and universe.instances.has(t_id):
			var src: ManifestationInstance = universe.instances[s_id]
			var dst: ManifestationInstance = universe.instances[t_id]
			rel["strength"] = clampf((src.coherence + dst.coherence) * 0.5 * 0.92, 0.1, 1.0)


func _step_instance(
	universe: UniverseState,
	inst: ManifestationInstance,
	def_data: Dictionary,
	coupling_bonus: float,
	dt: float
) -> void:
	var bp: Dictionary = def_data.get("base_properties", {})
	var ap: Dictionary = def_data.get("autonomous_process", {})

	var base_freq := float(bp.get("frequency_hz", 0.732))
	var base_res := float(bp.get("resonance", 0.86))
	var base_stab := float(bp.get("stability", 0.78))
	var base_int := float(bp.get("intensity", 0.64))
	var base_coh := float(bp.get("coherence", 0.91))
	var base_energy := float(bp.get("energy_potential", 120.0))

	var period := maxf(1.0, float(ap.get("frequency_period_sec", 18.0)))
	var freq_amp := float(ap.get("frequency_drift_amplitude", 0.04))
	var res_amp := float(ap.get("resonance_amplitude", 0.07))
	var int_amp := float(ap.get("intensity_pulse_amplitude", 0.10))
	var coh_coupling := float(ap.get("coherence_coupling", 0.05))
	var energy_amp := float(ap.get("energy_flux_amplitude", 4.0))
	var log_threshold := float(ap.get("log_threshold", 0.05))

	# Deterministische Phasenfortschreibung aus Simulationszeit und Seed-Offset.
	var angular_vel := TAU / period
	inst.phase = fmod(inst.phase + angular_vel * dt, TAU * 1000.0)
	var seed_offset := float((universe.seed % 997)) * 0.001

	var wave_primary := sin(inst.phase + seed_offset)
	var wave_harmonic := cos(inst.phase * 0.5 + seed_offset * 2.0)

	inst.frequency_hz = maxf(0.05, base_freq + wave_primary * freq_amp)
	inst.resonance = clampf(base_res + wave_primary * res_amp + coupling_bonus, 0.05, 1.0)
	inst.intensity = clampf(base_int + wave_harmonic * int_amp, 0.05, 1.0)
	inst.coherence = clampf(base_coh + (wave_primary * wave_harmonic) * coh_coupling, 0.05, 1.0)
	inst.stability = clampf(base_stab - absf(wave_primary) * 0.06 + (inst.coherence - 0.8) * 0.15, 0.1, 1.0)
	# Energiepotenzial schwankt bilanziert um das Ausgangspotenzial (keine unbegrenzte Energieerzeugung).
	inst.energy_potential = maxf(0.0, base_energy + wave_harmonic * energy_amp)
	inst.updated_at_sim_time = universe.sim_time

	var new_state := _evaluate_state(inst)
	if new_state != inst.state_key:
		var old_state := inst.state_key
		inst.state_key = new_state
		universe.append_history(
			inst.instance_id,
			"state_transition",
			"HIST_STATE_TRANSITION",
			{"from": old_state, "to": new_state, "resonance": snappedf(inst.resonance, 0.001)}
		)

	if absf(inst.resonance - inst.last_logged_resonance) >= log_threshold:
		var delta_res := inst.resonance - inst.last_logged_resonance
		inst.last_logged_resonance = inst.resonance
		universe.append_history(
			inst.instance_id,
			"resonance_shift",
			"HIST_RESONANCE_SHIFT",
			{"resonance": snappedf(inst.resonance, 0.001), "delta": snappedf(delta_res, 0.001)}
		)


func _evaluate_state(inst: ManifestationInstance) -> String:
	if inst.resonance >= 0.90:
		return "STATE_RESONANT_PEAK"
	if inst.stability < 0.74:
		return "STATE_FLUCTUATING_ACTIVE"
	return "STATE_STABLE_ACTIVE"
