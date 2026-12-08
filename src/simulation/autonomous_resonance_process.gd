class_name AutonomousResonanceProcess
extends RefCounted

## Intrinsischer autonomer Entwicklungsprozess der Manifestationen (P1).
## Verarbeitet Eigenschwingungen sowie Kopplungsimpulse des ResonanceSystem und
## Energieverfuegbarkeit ohne eigene Energie- oder Beziehungs-Buchfuehrung.


func step(
	universe: UniverseState,
	definitions: DefinitionRepository,
	dt: float
) -> void:
	if universe == null or definitions == null or dt <= 0.0:
		return

	var ids := universe.get_sorted_instance_ids()
	var instances := universe.instances
	var seed_offset := float((universe.seed % 997)) * 0.001
	var sim_time := universe.sim_time
	var param_cache: Dictionary = {}

	for id in ids:
		var inst: ManifestationInstance = instances[id]
		var def_id := inst.definition_id
		var params: PackedFloat64Array
		if param_cache.has(def_id):
			params = param_cache[def_id]
		else:
			var def_data := definitions.get_definition(def_id)
			if def_data.is_empty():
				param_cache[def_id] = PackedFloat64Array()
				continue
			var bp: Dictionary = def_data.get("base_properties", {})
			var ap: Dictionary = def_data.get("autonomous_process", {})
			params = PackedFloat64Array([
				float(bp.get("frequency_hz", 0.732)),
				float(bp.get("resonance", 0.82)),
				float(bp.get("stability", 0.78)),
				float(bp.get("intensity", 0.64)),
				float(bp.get("coherence", 0.86)),
				maxf(1.0, float(bp.get("energy_potential", 100.0))),
				TAU / maxf(1.0, float(ap.get("frequency_period_sec", 12.0))),
				float(ap.get("frequency_drift_amplitude", 0.068)),
				float(ap.get("resonance_amplitude", 0.11)),
				float(ap.get("intensity_pulse_amplitude", 0.14)),
				float(ap.get("coherence_coupling", 0.09)),
				float(ap.get("log_threshold", 0.045)),
			])
			param_cache[def_id] = params

		if params.is_empty():
			continue

		var prev_freq := inst.frequency_hz
		var prev_res := inst.resonance
		var prev_stab := inst.stability
		var prev_int := inst.intensity
		var prev_coh := inst.coherence

		var base_freq := maxf(0.10, params[0] + inst.frequency_offset)
		var res_coupling := inst.tick_coupling_res
		var freq_coupling := inst.tick_coupling_freq
		var coh_coupling_ext := inst.tick_coupling_coh
		var stab_coupling_ext := inst.tick_coupling_stab

		# Deterministische Phasenfortschreibung aus Simulationszeit und Seed-Offset.
		inst.phase = fmod(inst.phase + params[6] * dt, TAU * 1000.0)
		var wave_primary := sin(inst.phase + seed_offset)
		var wave_harmonic := cos(inst.phase * 0.5 + seed_offset * 2.0)

		# Rueckkopplung der Energieverfuegbarkeit auf Intensitaet und Stabilitaet (Walkthrough 2).
		var base_energy := params[5]
		var energy_ratio := clampf((inst.energy_potential - base_energy) / base_energy, -0.5, 0.5)
		var energy_int_feedback := energy_ratio * 0.16
		var energy_stab_feedback := energy_ratio * 0.08

		inst.last_coupling_influence = res_coupling
		inst.frequency_hz = maxf(0.05, base_freq + wave_primary * params[7] + freq_coupling)
		inst.resonance = clampf(params[1] + wave_primary * params[8] + res_coupling, 0.05, 1.0)
		inst.intensity = clampf(params[3] + wave_harmonic * params[9] + res_coupling * 0.35 + energy_int_feedback, 0.05, 1.0)
		inst.coherence = clampf(params[4] + (wave_primary * wave_harmonic) * params[10] + coh_coupling_ext, 0.05, 1.0)
		inst.stability = clampf(
			params[2] - absf(wave_primary) * 0.08 + (inst.coherence - 0.78) * 0.22 + stab_coupling_ext + energy_stab_feedback,
			0.10,
			1.0
		)
		inst.updated_at_sim_time = sim_time

		inst.delta_frequency_hz = inst.frequency_hz - prev_freq
		inst.delta_resonance = inst.resonance - prev_res
		inst.delta_stability = inst.stability - prev_stab
		inst.delta_intensity = inst.intensity - prev_int
		inst.delta_coherence = inst.coherence - prev_coh
		inst.delta_energy_potential = inst.energy_potential - inst.tick_pre_energy

		var new_state := "STATE_STABLE_ACTIVE"
		if inst.resonance >= 0.88:
			new_state = "STATE_RESONANT_PEAK"
		elif inst.stability < 0.75:
			new_state = "STATE_FLUCTUATING_ACTIVE"
		if new_state != inst.state_key:
			var old_state := inst.state_key
			inst.state_key = new_state
			universe.append_history(
				inst.instance_id,
				"state_transition",
				"HIST_STATE_TRANSITION",
				{"from": old_state, "to": new_state, "resonance": snappedf(inst.resonance, 0.001)}
			)

		if absf(inst.resonance - inst.last_logged_resonance) >= params[11]:
			var delta_res := inst.resonance - inst.last_logged_resonance
			inst.last_logged_resonance = inst.resonance
			universe.append_history(
				inst.instance_id,
				"resonance_shift",
				"HIST_RESONANCE_SHIFT",
				{"resonance": snappedf(inst.resonance, 0.001), "delta": snappedf(delta_res, 0.001)}
			)
