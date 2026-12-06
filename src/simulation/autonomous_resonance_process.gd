class_name AutonomousResonanceProcess
extends RefCounted

## Deterministischer autonomer Simulationsprozess fuer P0.
## Berechnet kontinuierliche harmonische Schwingungen, wechselseitige Resonanzkopplung,
## bilanzierte Energieausgleichsfluesse und Zustandsuebergaenge in O(N + R)
## rein auf Datenebene (vollstaendig entkoppelt von Rendering und UI).


func step(universe: UniverseState, definitions: DefinitionRepository, dt: float) -> void:
	if universe == null or definitions == null or dt <= 0.0:
		return

	# Sortierte ID-Reihenfolge garantiert strikten Determinismus unabhaengig von Dictionary-Reihenfolge.
	var ids := universe.get_sorted_instance_ids()
	var prev_snap: Dictionary = {}
	for id in ids:
		var inst: ManifestationInstance = universe.instances[id]
		prev_snap[id] = {
			"frequency_hz": inst.frequency_hz,
			"resonance": inst.resonance,
			"stability": inst.stability,
			"intensity": inst.intensity,
			"coherence": inst.coherence,
			"energy_potential": inst.energy_potential,
			"phase": inst.phase,
		}

	# Wechselseitige Kopplung einmal pro Tick ueber alle Beziehungen auswerten: O(N + R).
	var coupling_res_by_id: Dictionary = {}
	var coupling_freq_by_id: Dictionary = {}
	var coupling_coh_by_id: Dictionary = {}
	var coupling_energy_flux_by_id: Dictionary = {}

	for rel in universe.relationships:
		var s_id := String(rel.get("source_id", ""))
		var t_id := String(rel.get("target_id", ""))
		if not prev_snap.has(s_id) or not prev_snap.has(t_id):
			continue
		var s_prev: Dictionary = prev_snap[s_id]
		var t_prev: Dictionary = prev_snap[t_id]

		var s_freq := float(s_prev["frequency_hz"])
		var t_freq := float(t_prev["frequency_hz"])
		var s_res := float(s_prev["resonance"])
		var t_res := float(t_prev["resonance"])
		var s_phase := float(s_prev["phase"])
		var t_phase := float(t_prev["phase"])
		var s_energy := float(s_prev["energy_potential"])
		var t_energy := float(t_prev["energy_potential"])

		# Frequenz-Harmonie und Phasenausrichtung bestimmen die Kopplungswirkung.
		var freq_diff := absf(s_freq - t_freq)
		var harmony := clampf(1.0 - freq_diff / 0.45, 0.15, 1.0)
		var phase_sync := 0.5 + 0.5 * cos(s_phase - t_phase)
		var rel_strength := float(rel.get("strength", 0.5))

		# Gegenseitiger Resonanz- und Frequenz-Einfluss (Zustandsaenderung eines Partners wirkt auf den anderen).
		var res_pull_s := ((t_res - 0.5) * 0.18 + (phase_sync - 0.5) * 0.08) * rel_strength * harmony
		var res_pull_t := ((s_res - 0.5) * 0.18 + (phase_sync - 0.5) * 0.08) * rel_strength * harmony
		coupling_res_by_id[s_id] = float(coupling_res_by_id.get(s_id, 0.0)) + res_pull_s
		coupling_res_by_id[t_id] = float(coupling_res_by_id.get(t_id, 0.0)) + res_pull_t

		var freq_pull_s := (t_freq - s_freq) * 0.12 * rel_strength * harmony
		var freq_pull_t := (s_freq - t_freq) * 0.12 * rel_strength * harmony
		coupling_freq_by_id[s_id] = float(coupling_freq_by_id.get(s_id, 0.0)) + freq_pull_s
		coupling_freq_by_id[t_id] = float(coupling_freq_by_id.get(t_id, 0.0)) + freq_pull_t

		var coh_pull := (phase_sync - 0.5) * 0.10 * rel_strength * harmony
		coupling_coh_by_id[s_id] = float(coupling_coh_by_id.get(s_id, 0.0)) + coh_pull
		coupling_coh_by_id[t_id] = float(coupling_coh_by_id.get(t_id, 0.0)) + coh_pull

		# Bilanzierter Nullsummen-Energiefluss (Delta wird exakt von Quelle abgezogen und Ziel gutgeschrieben).
		var energy_diff := s_energy - t_energy
		var flux := clampf(energy_diff * 0.04 * rel_strength * phase_sync * dt, -0.6, 0.6)
		coupling_energy_flux_by_id[s_id] = float(coupling_energy_flux_by_id.get(s_id, 0.0)) - flux
		coupling_energy_flux_by_id[t_id] = float(coupling_energy_flux_by_id.get(t_id, 0.0)) + flux

	var def_cache: Dictionary = {}
	for id in ids:
		var inst: ManifestationInstance = universe.instances[id]
		var def_id := inst.definition_id
		if not def_cache.has(def_id):
			def_cache[def_id] = definitions.get_definition(def_id)
		var def_data: Dictionary = def_cache[def_id]
		if def_data.is_empty():
			continue
		var res_coupling := float(coupling_res_by_id.get(id, 0.0))
		var freq_coupling := float(coupling_freq_by_id.get(id, 0.0))
		var coh_coupling := float(coupling_coh_by_id.get(id, 0.0))
		var energy_flux := float(coupling_energy_flux_by_id.get(id, 0.0))
		_step_instance(
			universe,
			inst,
			def_data,
			prev_snap[id],
			res_coupling,
			freq_coupling,
			coh_coupling,
			energy_flux,
			dt
		)

	# Beziehungsstaerken & Harmonie einmal pro Tick anhand aktualisierter Werte fortschreiben.
	for rel in universe.relationships:
		var s_id := String(rel.get("source_id", ""))
		var t_id := String(rel.get("target_id", ""))
		if universe.instances.has(s_id) and universe.instances.has(t_id):
			var src: ManifestationInstance = universe.instances[s_id]
			var dst: ManifestationInstance = universe.instances[t_id]
			var prev_strength := float(rel.get("strength", 0.5))
			var freq_diff := absf(src.frequency_hz - dst.frequency_hz)
			var harmony := clampf(1.0 - freq_diff / 0.45, 0.15, 1.0)
			var phase_sync := 0.5 + 0.5 * cos(src.phase - dst.phase)
			var new_strength := clampf(
				((src.coherence + dst.coherence) * 0.5) * (0.45 + 0.35 * harmony + 0.20 * phase_sync),
				0.10,
				1.0
			)
			rel["strength"] = new_strength
			rel["harmony"] = harmony

			# Relevante Verstaerkungsspitze der Kopplung nachvollziehbar protokollieren.
			if prev_strength < 0.84 and new_strength >= 0.84:
				universe.append_history(
					s_id,
					"coupling_surge",
					"HIST_COUPLING_SURGE",
					{"partner_id": t_id, "strength": snappedf(new_strength, 0.001)}
				)


func _step_instance(
	universe: UniverseState,
	inst: ManifestationInstance,
	def_data: Dictionary,
	prev: Dictionary,
	res_coupling: float,
	freq_coupling: float,
	coh_coupling_ext: float,
	energy_flux: float,
	dt: float
) -> void:
	var bp: Dictionary = def_data.get("base_properties", {})
	var ap: Dictionary = def_data.get("autonomous_process", {})

	var base_freq := float(bp.get("frequency_hz", 0.732))
	var base_res := float(bp.get("resonance", 0.82))
	var base_stab := float(bp.get("stability", 0.78))
	var base_int := float(bp.get("intensity", 0.64))
	var base_coh := float(bp.get("coherence", 0.86))

	var period := maxf(1.0, float(ap.get("frequency_period_sec", 12.0)))
	var freq_amp := float(ap.get("frequency_drift_amplitude", 0.068))
	var res_amp := float(ap.get("resonance_amplitude", 0.11))
	var int_amp := float(ap.get("intensity_pulse_amplitude", 0.14))
	var coh_amp := float(ap.get("coherence_coupling", 0.09))
	var log_threshold := float(ap.get("log_threshold", 0.045))

	# Deterministische Phasenfortschreibung aus Simulationszeit und Seed-Offset.
	var angular_vel := TAU / period
	inst.phase = fmod(inst.phase + angular_vel * dt, TAU * 1000.0)
	var seed_offset := float((universe.seed % 997)) * 0.001

	var wave_primary := sin(inst.phase + seed_offset)
	var wave_harmonic := cos(inst.phase * 0.5 + seed_offset * 2.0)

	inst.last_coupling_influence = res_coupling
	inst.frequency_hz = maxf(0.05, base_freq + wave_primary * freq_amp + freq_coupling)
	inst.resonance = clampf(base_res + wave_primary * res_amp + res_coupling, 0.05, 1.0)
	inst.intensity = clampf(base_int + wave_harmonic * int_amp + res_coupling * 0.35, 0.05, 1.0)
	inst.coherence = clampf(base_coh + (wave_primary * wave_harmonic) * coh_amp + coh_coupling_ext, 0.05, 1.0)
	inst.stability = clampf(base_stab - absf(wave_primary) * 0.08 + (inst.coherence - 0.78) * 0.22, 0.10, 1.0)
	# Energiepotenzial bleibt strikt bilanziert: aendert sich nur durch gekoppelten Nullsummen-Fluss.
	inst.energy_potential = maxf(0.0, float(prev["energy_potential"]) + energy_flux)
	inst.updated_at_sim_time = universe.sim_time

	inst.delta_frequency_hz = inst.frequency_hz - float(prev["frequency_hz"])
	inst.delta_resonance = inst.resonance - float(prev["resonance"])
	inst.delta_stability = inst.stability - float(prev["stability"])
	inst.delta_intensity = inst.intensity - float(prev["intensity"])
	inst.delta_coherence = inst.coherence - float(prev["coherence"])
	inst.delta_energy_potential = inst.energy_potential - float(prev["energy_potential"])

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
	if inst.resonance >= 0.88:
		return "STATE_RESONANT_PEAK"
	if inst.stability < 0.75:
		return "STATE_FLUCTUATING_ACTIVE"
	return "STATE_STABLE_ACTIVE"
