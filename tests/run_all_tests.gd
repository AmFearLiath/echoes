extends SceneTree

## Zentrale Headless-Testausfuehrung fuer ECHOES P0.
## Aufruf: Godot_v4.7.2-stable_win64_console.exe --headless --path F:\Echoes -s res://tests/run_all_tests.gd

var _started: bool = false


func _process(_delta: float) -> bool:
	if _started:
		return false
	_started = true
	_run_all()
	return true


func _run_all() -> void:
	print("============================================================")
	print("ECHOES P0 + P1 + P1.1 + P1.2 + P1.3 – Automated Verification Suite (Godot %s)" % Engine.get_version_info().string)
	print("============================================================")

	var runner := TestRunner.new()
	TestSimulationCore.run(runner)
	TestResonanceAndUiSync.run_simulation_coupling_tests(runner)
	TestResonanceSystem.run(runner)
	TestEnergyFlowSystem.run(runner)
	TestPlayerInfluence.run(runner)
	TestPlayerExperience.run(runner)
	TestP13Gameplay.run(runner)
	TestGameplayRevolution.run(runner)
	TestWalkthroughRegressions.run(runner)
	TestDefinitionsAndValidation.run(runner)
	TestPersistenceSqlite.run(runner)
	TestLocalizationAndUiContract.run(runner)
	TestPerformanceBaseline.run(runner)
	_run_scene_boot_and_camera_test(runner)

	print("------------------------------------------------------------")
	print("TOTAL PASSED: %d | TOTAL FAILED: %d" % [runner.passed, runner.failed])
	print("METRICS: %s" % JSON.stringify(runner.metrics))
	if runner.failed > 0:
		for f in runner.failures:
			printerr("  ", f)
		quit(1)
		return
	print("ALL P0 + P1 + P1.1 + P1.2 + P1.3 CHECKS PASSED.")
	quit(0)


func _run_scene_boot_and_camera_test(t: TestRunner) -> void:
	print("[Suite] Main Scene Boot & Camera Rig")
	var packed := load("res://scenes/main.tscn") as PackedScene
	t.assert_true(packed != null, "scenes/main.tscn loads cleanly as PackedScene")
	if packed == null:
		return

	var main_node := packed.instantiate()
	root.add_child(main_node)
	t.assert_true(main_node.engine != null, "Main scene initializes SimulationEngine")
	t.assert_true(main_node.world_view != null, "Main scene creates WorldView")
	t.assert_true(main_node.world_view.camera_rig != null, "WorldView creates CosmicCameraRig")
	t.assert_true(main_node.hud != null, "Main scene creates HudController")

	# Kameragrenzen & Perspektiv-Presets pruefen
	var rig: CosmicCameraRig = main_node.world_view.camera_rig
	rig.focus_on_position(Vector3(1.0, 2.0, 3.0), 0.1) # unter MIN_DISTANCE -> clamp
	rig.apply_perspective_preset("living_universe")
	rig.apply_perspective_preset("cosmic_diorama")
	t.assert_true(rig.camera != null, "Camera3D is instantiated inside CosmicCameraRig")

	# Auswahl -> Fokus -> Analyse -> Panel schliessen (Auswahl bleibt!) -> Abwahl
	main_node._select_instance("manif_resonance_node_001", true)
	t.assert_true(main_node.hud.focus_panel.visible, "Selecting manifestation opens FocusPanel")
	main_node._on_investigate_requested("manif_resonance_node_001")
	t.assert_eq(
		main_node.engine.state.get_instance("manif_resonance_node_001").knowledge_status,
		"KNOWLEDGE_ANALYZED",
		"Investigate action updates instance knowledge status in Vertical Slice"
	)
	main_node._on_focus_panel_closed()
	t.assert_true(main_node._selected_id == "manif_resonance_node_001", "Closing panel keeps selection")
	t.assert_eq(main_node._focused_id, "", "Closing panel clears active focus state")
	main_node._clear_selection()
	t.assert_eq(main_node._selected_id, "", "Clearing selection resets selected_id")

	# Laufzeit-Sprachwechsel im vollstaendigen Vertical Slice
	main_node.localization.set_locale("en")
	t.assert_eq(main_node.localization.get_locale(), "en", "Runtime locale switch to EN works")
	main_node.localization.set_locale("de")
	t.assert_eq(main_node.localization.get_locale(), "de", "Runtime locale switch back to DE works")

	# Live FocusPanel-Synchronisation & Tab-Pruefung auf echter Einstiegsszene
	TestResonanceAndUiSync.run_ui_sync_tests(t, main_node)
	TestPlayerExperience.run_ui_experience_tests(t, main_node)
	TestP13Gameplay.run_ui_vertical_slice_tests(t, main_node)
	TestGameplayRevolution.run_ui_revolution_tests(t, main_node)
	TestVisualIdentity.run(t, root)

	main_node.queue_free()
