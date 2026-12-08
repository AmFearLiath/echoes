class_name TestResonanceAndUiSync
extends RefCounted

## Gezielte Abnahmetests fuer Aufgabe A, B, C, D & F:
## - Kausale Resonanzinteraktion zwischen beiden Manifestationen
## - Energieerhaltung bei gekoppeltem Fluss
## - Dynamische Beziehungsstaerke & Ereigniserfassung
## - Zeitgeschwindigkeits- & Seed-Reproduzierbarkeit
## - Live-Synchronisation zwischen Simulationszustand und FocusPanel-UI


static func run_simulation_coupling_tests(t: TestRunner) -> void:
	print("[Suite] Coupled Resonance, Conservation & Reproducibility")

	var defs := DefinitionRepository.new()
	defs.load_from_file()

	# 1. Kausaler Nachweis: Aenderung einer Manifestation wirkt nachweisbar auf den Partner
	var eng_coupled := SimulationEngine.new(defs)
	eng_coupled.initialize_default_universe(133742)

	var eng_uncoupled := SimulationEngine.new(defs)
	eng_uncoupled.initialize_default_universe(133742)
	eng_uncoupled.state.relationships.clear()

	var total_energy_start := (
		eng_coupled.state.get_instance("manif_resonance_node_001").energy_potential
		+ eng_coupled.state.get_instance("manif_harmonic_echo_002").energy_potential
	)
	var initial_rel_strength := float(eng_coupled.state.relationships[0]["strength"])

	eng_coupled.step_ticks(80) # 8.0 Sim-Sekunden
	eng_uncoupled.step_ticks(80)

	var c1 := eng_coupled.state.get_instance("manif_resonance_node_001")
	var u1 := eng_uncoupled.state.get_instance("manif_resonance_node_001")
	var c2 := eng_coupled.state.get_instance("manif_harmonic_echo_002")

	t.assert_true(
		absf(c1.resonance - u1.resonance) > 0.005,
		"Coupled relationship causally alters primary manifestation resonance"
	)
	t.assert_true(
		absf(c1.frequency_hz - u1.frequency_hz) > 0.001,
		"Coupled relationship causally alters primary manifestation frequency_hz"
	)
	t.assert_true(
		absf(c1.energy_potential - u1.energy_potential) > 0.05,
		"Coupled relationship transfers energy potential between manifestations"
	)
	t.assert_true(
		absf(c1.last_coupling_influence) > 0.001,
		"Primary manifestation records non-zero coupling influence from partner"
	)

	# 2. Strikte Nullsummen-Energiebilanz (keine freie Energieerzeugung)
	var total_energy_end := c1.energy_potential + c2.energy_potential
	t.assert_near(
		total_energy_end,
		total_energy_start,
		1e-5,
		"Total energy potential across coupled manifestations is strictly conserved"
	)

	# 3. Dynamische Beziehungsstaerke
	var updated_rel_strength := float(eng_coupled.state.relationships[0]["strength"])
	t.assert_true(
		not is_equal_approx(updated_rel_strength, initial_rel_strength),
		"Relationship strength dynamically evolves during autonomous simulation"
	)

	# 4. Direkte Partner-Stoerung propagiert kausal zum verbundenen Knoten
	var eng_perturbed := SimulationEngine.new(defs)
	eng_perturbed.initialize_default_universe(133742)
	eng_perturbed.state.get_instance("manif_harmonic_echo_002").phase += 1.6
	eng_perturbed.state.get_instance("manif_harmonic_echo_002").resonance = 0.22
	eng_perturbed.step_ticks(20)

	var eng_baseline := SimulationEngine.new(defs)
	eng_baseline.initialize_default_universe(133742)
	eng_baseline.step_ticks(20)

	t.assert_true(
		absf(
			eng_perturbed.state.get_instance("manif_resonance_node_001").resonance
			- eng_baseline.state.get_instance("manif_resonance_node_001").resonance
		) > 0.002,
		"Perturbing Harmonic Echo causally changes Resonance Node via coupling"
	)

	# 5. Reproduzierbarkeit: Identischer Seed liefert identische Werte & Verlauf
	var eng_repeat := SimulationEngine.new(defs)
	eng_repeat.initialize_default_universe(133742)
	eng_repeat.step_ticks(80)

	var r1 := eng_repeat.state.get_instance("manif_resonance_node_001")
	t.assert_near(r1.frequency_hz, c1.frequency_hz, 1e-9, "Same seed reproduces exact frequency_hz")
	t.assert_near(r1.resonance, c1.resonance, 1e-9, "Same seed reproduces exact resonance")
	t.assert_near(r1.energy_potential, c1.energy_potential, 1e-9, "Same seed reproduces exact energy_potential")
	t.assert_eq(eng_repeat.state.history.size(), eng_coupled.state.history.size(), "Same seed reproduces exact history count")

	# 6. Ereigniserfassung & chronologische Sortierung im Verlauf
	var eng_long := SimulationEngine.new(defs)
	eng_long.initialize_default_universe(20261206)
	eng_long.step_ticks(180) # 18 Sim-Sekunden -> voller Schwingungszyklus
	var has_shift := false
	var has_transition := false
	var prev_time := -1.0
	var monotonic := true
	for ev in eng_long.state.history:
		var ev_t := float(ev.get("sim_time", 0.0))
		if ev_t < prev_time:
			monotonic = false
		prev_time = ev_t
		var et := String(ev.get("event_type", ""))
		if et == "resonance_shift":
			has_shift = true
		elif et == "state_transition":
			has_transition = true

	t.assert_true(monotonic, "Recorded history events are strictly chronologically ordered")
	t.assert_true(has_shift, "Autonomous simulation records resonance_shift events")
	t.assert_true(has_transition, "Autonomous simulation records state_transition events")

	# 7. Zeitgeschwindigkeit (2.0x vs 1.0x liefert identischen Zustand bei gleicher Tick-Anzahl)
	var eng_fast := SimulationEngine.new(defs)
	eng_fast.initialize_default_universe(555001)
	eng_fast.set_time_scale(2.0)
	var fast_ticks := eng_fast.advance_realtime(1.0) # 2.0 Sim-Sek = 20 Ticks
	t.assert_eq(fast_ticks, 20, "2.0x time_scale executes 20 fixed ticks per 1.0s real delta")

	var eng_norm := SimulationEngine.new(defs)
	eng_norm.initialize_default_universe(555001)
	eng_norm.set_time_scale(1.0)
	var norm_ticks := eng_norm.advance_realtime(1.0) + eng_norm.advance_realtime(1.0)
	t.assert_eq(norm_ticks, 20, "1.0x time_scale executes 20 fixed ticks over 2.0s real delta")
	t.assert_near(
		eng_fast.state.get_instance("manif_resonance_node_001").resonance,
		eng_norm.state.get_instance("manif_resonance_node_001").resonance,
		1e-9,
		"2.0x and 1.0x produce identical state at identical tick count"
	)


static func run_ui_sync_tests(t: TestRunner, main_node: EchoesMain) -> void:
	print("[Suite] FocusPanel Live Data Sync & Tab Verification")

	main_node.localization.set_locale("de")
	main_node.engine.initialize_default_universe(20261206)
	main_node._select_instance("manif_resonance_node_001", true)

	var before_ui := main_node.hud.focus_panel.get_displayed_property_texts()
	main_node.engine.step_ticks(30) # 3.0 s autonomer Fortschritt

	var inst := main_node.engine.state.get_instance("manif_resonance_node_001")
	var after_ui := main_node.hud.focus_panel.get_displayed_property_texts()

	t.assert_true(
		after_ui["frequency_hz"] != before_ui["frequency_hz"],
		"FocusPanel frequency_hz text updates visibly after autonomous ticks"
	)
	t.assert_true(
		after_ui["resonance"] != before_ui["resonance"],
		"FocusPanel resonance text updates visibly after autonomous ticks"
	)
	t.assert_true(
		after_ui["energy_potential"] != before_ui["energy_potential"],
		"FocusPanel energy_potential text updates visibly after coupled energy flux"
	)

	var expected_freq := main_node.localization.tr_key(
		"UNIT_HZ",
		[main_node.localization.format_decimal(inst.frequency_hz, 3)]
	)
	var expected_res := main_node.localization.format_decimal(inst.resonance, 3)
	var expected_energy := main_node.localization.format_decimal(inst.energy_potential, 2)
	t.assert_eq(after_ui["frequency_hz"], expected_freq, "FocusPanel frequency matches exact SimulationEngine state")
	t.assert_eq(after_ui["resonance"], expected_res, "FocusPanel resonance matches exact SimulationEngine state")
	t.assert_eq(after_ui["energy_potential"], expected_energy, "FocusPanel energy_potential matches exact SimulationEngine state")

	# Pause friert angezeigte UI-Werte vollstaendig ein
	main_node.engine.set_paused(true)
	main_node.engine.advance_realtime(2.0)
	var paused_ui := main_node.hud.focus_panel.get_displayed_property_texts()
	t.assert_eq(paused_ui["frequency_hz"], after_ui["frequency_hz"], "Paused FocusPanel frequency remains frozen")
	t.assert_eq(paused_ui["resonance"], after_ui["resonance"], "Paused FocusPanel resonance remains frozen")
	main_node.engine.set_paused(false)

	# Fokuswechsel ueber Beziehungs-Tab auf die zweite Manifestation
	main_node.hud.focus_panel._set_tab("relationships")
	main_node._on_focus_requested("manif_harmonic_echo_002")
	var inst2 := main_node.engine.state.get_instance("manif_harmonic_echo_002")
	var ui2 := main_node.hud.focus_panel.get_displayed_property_texts()
	t.assert_eq(
		ui2["resonance"],
		main_node.localization.format_decimal(inst2.resonance, 3),
		"Switching focus to Harmonic Echo updates FocusPanel to Harmonic Echo real simulation values"
	)
	main_node.hud.focus_panel._set_tab("history")
	main_node.hud.focus_panel._set_tab("properties")

	# P1 UI-Interaktion: "Beeinflussen" (Frequenzanpassung ueber FocusPanel)
	main_node._select_instance("manif_resonance_node_001", true)
	t.assert_true(
		after_ui.has("energy_flow_summary") and String(after_ui["energy_flow_summary"]) != "",
		"FocusPanel displays live energy_flow_summary row"
	)
	main_node.hud.focus_panel.set_influence_open(true)
	t.assert_true(main_node.hud.focus_panel._influence_box.visible, "Opening Influence drawer makes frequency tuner visible")
	main_node.hud.focus_panel._inf_slider.value = 0.625
	main_node.hud.focus_panel._on_influence_apply_pressed()

	var tuned_inst := main_node.engine.state.get_instance("manif_resonance_node_001")
	t.assert_near(tuned_inst.frequency_hz, 0.625, 1e-5, "FocusPanel Influence apply button updates SimulationEngine frequency")
	var tuned_ui := main_node.hud.focus_panel.get_displayed_property_texts()
	var expected_tuned_freq := main_node.localization.tr_key(
		"UNIT_HZ",
		[main_node.localization.format_decimal(0.625, 3)]
	)
	t.assert_eq(tuned_ui["frequency_hz"], expected_tuned_freq, "FocusPanel immediately reflects tuned frequency in UI")
	main_node.hud.focus_panel.set_influence_open(false)
