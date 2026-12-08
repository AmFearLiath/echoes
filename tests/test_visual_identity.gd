class_name TestVisualIdentity
extends RefCounted

## Automatisierte Tests fuer P1.2 (Cosmic Visual Identity & Immersion):
## - Alle 7 offiziellen Phaenomenfamilien im VisualProfileRegistry (keine Atommodell-Ringe!)
## - Unabhaengige Profile fuer fixture_resonance_node und fixture_harmonic_echo
## - Erweiterbarkeit ueber register_profile() ohne Renderer-Umbau
## - 6-Kanal-Zustandssynchronisation ohne Veraenderung der Simulationsdaten (Aufgabe K)
## - Visuelle Trennung Resonanzfeld vs. Energiefluss (Aufgabe F)
## - 3-stufiges Level-of-Detail (HIGH / MEDIUM / LOW) & Skalierung (2 / 10 / 50 / 200)


static func run(t: TestRunner, root_node: Node) -> void:
	print("[Suite] P1.2 Visual Identity, LOD & Rendering Separation")

	var defs := DefinitionRepository.new()
	defs.load_from_file()

	# 1. Alle 7 offiziellen Phaenomenfamilien registriert & frei von universellen Atomringen
	var all_ids := VisualProfileRegistry.get_all_profile_ids()
	t.assert_eq(all_ids.size(), 7, "VisualProfileRegistry provides all 7 official ECHOES phenomenon families")

	var archetypes: Dictionary = {}
	var movement_styles: Dictionary = {}
	for pid in all_ids:
		var prof := VisualProfileRegistry.get_profile(pid)
		t.assert_eq(bool(prof.get("uses_atom_rings", true)), false, "Profile '%s' does not rely on classic atom rings" % pid)
		archetypes[String(prof["archetype"])] = true
		movement_styles[String(prof["movement_style"])] = true
	t.assert_eq(archetypes.size(), 7, "All 7 phenomenon families have distinct 3D geometric archetypes")
	t.assert_eq(movement_styles.size(), 7, "All 7 phenomenon families have distinct movement profiles")

	# 2. Bestehende Spiel-Definitionen erhalten eindeutig unterschiedliche visuelle Profile
	var node_def := defs.get_definition("fixture_resonance_node")
	var echo_def := defs.get_definition("fixture_harmonic_echo")
	var node_pid := VisualProfileRegistry.resolve_profile_id(node_def)
	var echo_pid := VisualProfileRegistry.resolve_profile_id(echo_def)
	t.assert_eq(node_pid, "profile_resonance_structure", "fixture_resonance_node maps to profile_resonance_structure")
	t.assert_eq(echo_pid, "profile_origin_echo", "fixture_harmonic_echo maps to profile_origin_echo")
	t.assert_true(node_pid != echo_pid, "Resonance Node and Harmonic Echo use distinct visual identity profiles")

	# 3. Erweiterbarkeit: Neues Profil registrieren ohne Code-Umbau
	VisualProfileRegistry.register_profile("profile_test_custom", {
		"profile_id": "profile_test_custom",
		"family_key": "CUSTOM",
		"archetype": "anomaly_singularity",
		"uses_atom_rings": false,
		"movement_style": "phase_shift_anomaly",
		"default_colors": {"core": "#ffffff", "accent": "#4444ff", "secondary": "#ff44aa"},
	})
	var custom_resolved := VisualProfileRegistry.resolve_profile_id({"visual_profile": {"profile_id": "profile_test_custom"}})
	t.assert_eq(custom_resolved, "profile_test_custom", "Registry resolves dynamically registered custom profile")
	VisualProfileRegistry._custom_profiles.erase("profile_test_custom")

	# 4. Aufbau aller 7 Profile + strikte Trennung Visualisierung vs. Simulation + 3-stufiges LOD
	var container := Node3D.new()
	root_node.add_child(container)

	for pid in all_ids:
		var prof := VisualProfileRegistry.get_profile(pid)
		var inst := ManifestationInstance.create_from_definition("vis_test_%s" % pid, node_def, Vector3.ZERO, 0.2)
		var snap_freq := inst.frequency_hz
		var snap_res := inst.resonance
		var snap_energy := inst.energy_potential
		var snap_stab := inst.stability

		var test_def := node_def.duplicate(true)
		test_def["visual_profile"]["profile_id"] = pid
		var vis := ManifestationVisual.new()
		container.add_child(vis)
		vis.setup(inst, test_def)

		t.assert_eq(vis.profile_id, pid, "ManifestationVisual instantiates profile '%s'" % pid)
		t.assert_near(inst.frequency_hz, snap_freq, 1e-9, "Visual build does not mutate simulation frequency (%s)" % pid)
		t.assert_near(inst.resonance, snap_res, 1e-9, "Visual build does not mutate simulation resonance (%s)" % pid)
		t.assert_near(inst.energy_potential, snap_energy, 1e-9, "Visual build does not mutate simulation energy (%s)" % pid)
		t.assert_near(inst.stability, snap_stab, 1e-9, "Visual build does not mutate simulation stability (%s)" % pid)

		# 3-stufiges LOD pruefen (HIGH < 15, MEDIUM 15..28, LOW >= 28)
		var lod_h := vis.update_lod(Vector3(0, 0, 6.0))
		var lod_m := vis.update_lod(Vector3(0, 0, 20.0))
		var lod_l := vis.update_lod(Vector3(0, 0, 35.0))
		t.assert_eq(lod_h, ManifestationVisualIdentitySystem.LodLevel.HIGH, "Close distance selects LOD_HIGH (%s)" % pid)
		t.assert_eq(lod_m, ManifestationVisualIdentitySystem.LodLevel.MEDIUM, "Medium distance selects LOD_MEDIUM (%s)" % pid)
		t.assert_eq(lod_l, ManifestationVisualIdentitySystem.LodLevel.LOW, "Far distance selects LOD_LOW (%s)" % pid)
		var vm := vis.get_visual_metrics()
		t.assert_true(int(vm.get("filament_branches", 0)) >= 8, "Profile '%s' builds organic branching filament network" % pid)

	# 4b. Dynamische Impulsausbreitung (ImpulsePropagationRenderer – keine Ringe, Pause-sicher & kausale Ankunft)
	var imp_renderer := ImpulsePropagationRenderer.new()
	container.add_child(imp_renderer)
	var arrival_fired := {"ok": false}
	imp_renderer.spawn_impulse(
		Vector3.ZERO,
		0.15,
		true,
		[{"position": Vector3(4.0, 0.0, 0.0), "callback": func() -> void: arrival_fired["ok"] = true}],
		6.0
	)
	t.assert_eq(imp_renderer.get_active_impulse_count(), 1, "ImpulsePropagationRenderer spawns active volumetric impulse")
	imp_renderer.set_paused(true)
	imp_renderer._process(0.8)
	t.assert_true(not bool(arrival_fired["ok"]), "Paused ImpulsePropagationRenderer freezes visual propagation")
	imp_renderer.set_paused(false)
	imp_renderer._process(1.4)
	t.assert_true(bool(arrival_fired["ok"]), "Propagating impulse triggers causal arrival reaction upon reaching partner")
	imp_renderer._process(3.0)
	t.assert_eq(imp_renderer.get_active_impulse_count(), 0, "Completed volumetric impulses clean up automatically")

	# 4c. Entstehungs- & Aufloesungs-Uebergangsanimationen
	var trans_inst := ManifestationInstance.create_from_definition("vis_trans_01", node_def, Vector3.ZERO, 0.0)
	var trans_vis := ManifestationVisual.new()
	container.add_child(trans_vis)
	trans_vis.setup(trans_inst, node_def, true)
	t.assert_true(trans_vis.get_transition_factor() < 0.2, "Emergence transition starts condensed near 0")
	trans_vis._process(1.5)
	t.assert_near(trans_vis.get_transition_factor(), 1.0, 1e-4, "Emergence transition completes cleanly to 1.0")
	trans_vis.play_dissolution_transition(0.5)
	t.assert_true(trans_vis.is_dissolving(), "Dissolution transition enters dissolving state")

	# 4d. Prozedurale kosmische Klanglandschaft (CosmicSoundscape – streng read-only & headless-sicher)
	var sound := CosmicSoundscape.new()
	container.add_child(sound)
	var sound_eng := SimulationEngine.new(defs)
	sound_eng.initialize_default_universe(654321)
	var f_before := sound_eng.state.get_instance("manif_resonance_node_001").frequency_hz
	sound.sync_from_state(sound_eng.state)
	t.assert_near(sound_eng.state.get_instance("manif_resonance_node_001").frequency_hz, f_before, 1e-9, "CosmicSoundscape never mutates simulation state")
	var snap := sound.get_audio_snapshot()
	t.assert_true(float(snap["target_base_hz"]) >= 110.0 and float(snap["target_base_hz"]) <= 250.0, "CosmicSoundscape maps simulation frequency into harmonic audio range")
	sound.set_audio_enabled(false)
	t.assert_eq(sound.is_audio_enabled(), false, "CosmicSoundscape mute toggle works")
	sound.trigger_impulse_sound(0.65, true)
	sound.trigger_insight_chime()

	# 5. Visuelle Trennung: Resonanzfeld bleibt im Gleichgewicht sichtbar, Energiefluss-Schicht nur bei aktivem Transfer
	var efv := EnergyFlowVisual.new()
	container.add_child(efv)
	var eng := SimulationEngine.new(defs)
	eng.initialize_default_universe(771122)
	# Gleichgewicht erzwingen -> Resonanz besteht, aber Energiefluss ist dormant
	eng.state.get_instance("manif_harmonic_echo_002").energy_potential = eng.state.get_instance("manif_resonance_node_001").energy_potential
	eng.step_ticks(2)
	efv.sync_from_state(eng.state)
	var link_entry: Dictionary = efv._links["rel_harmonic_001"]
	t.assert_true(link_entry["res_root"].visible, "Resonance Field layer remains visible during energy equilibrium")
	t.assert_true(not link_entry["energy_root"].visible, "Directed Energy Transfer layer hides when energy flow is dormant")

	# Energiegefaelle erzeugen -> aktiver Energiefluss schaltet Schicht 2 sichtbar
	eng.state.get_instance("manif_resonance_node_001").energy_potential += 45.0
	eng.step_ticks(2)
	efv.sync_from_state(eng.state)
	t.assert_true(link_entry["res_root"].visible, "Resonance Field layer stays visible during active transfer")
	t.assert_true(link_entry["energy_root"].visible, "Directed Energy Transfer layer activates during real energy transfer")

	# 6. Visuelle Skalierungsmessung (2 / 10 / 50 / 200 Manifestationen: Aufbau + Sync + LOD)
	for count in [2, 10, 50, 200]:
		var scale_root := Node3D.new()
		container.add_child(scale_root)
		var t0 := Time.get_ticks_usec()
		var visuals: Array[ManifestationVisual] = []
		var insts: Array[ManifestationInstance] = []
		for i in range(count):
			var d := node_def if (i % 2 == 0) else echo_def
			var inst := ManifestationInstance.create_from_definition("scale_%d_%d" % [count, i], d, Vector3(float(i % 15) * 3.5, 0.0, float(i / 15) * 3.5), float(i) * 0.2)
			var vis := ManifestationVisual.new()
			scale_root.add_child(vis)
			vis.setup(inst, d)
			vis.update_lod(Vector3(0, 8, 22))
			visuals.append(vis)
			insts.append(inst)
		var build_ms := float(Time.get_ticks_usec() - t0) / 1000.0

		var t1 := Time.get_ticks_usec()
		for i in range(count):
			visuals[i].sync_from_instance(insts[i])
		var sync_ms := float(Time.get_ticks_usec() - t1) / 1000.0
		print("  [VisualScale] %3d manifestations: build=%.2f ms, sync=%.2f ms" % [count, build_ms, sync_ms])
		t.record_metric("vis_%d_build_ms" % count, snappedf(build_ms, 0.01))
		t.record_metric("vis_%d_sync_ms" % count, snappedf(sync_ms, 0.01))
		t.assert_true(sync_ms < 25.0, "Visual state sync for %d manifestations stays fast (< 25 ms)" % count)
		scale_root.queue_free()

	container.queue_free()
