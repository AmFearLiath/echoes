class_name TestSimulationCore
extends RefCounted

## Prueft: Simulation ohne Rendering, Bildratenunabhaengigkeit, Determinismus,
## Pause/Fortsetzen sowie reine Analyse ohne Simulationsveraenderung.


static func run(t: TestRunner) -> void:
	print("[Suite] Simulation Core")

	# 1. Simulation ohne Rendering / SceneTree
	var engine := SimulationEngine.new()
	var init_res := engine.initialize_default_universe(20261206)
	t.assert_true(init_res.ok, "SimulationEngine initializes default universe headless")
	t.assert_eq(engine.state.instances.size(), 2, "Default universe creates 2 test manifestations")

	var primary := engine.state.get_instance("manif_resonance_node_001")
	t.assert_true(primary != null, "Primary manifestation has stable ID")
	var initial_freq := primary.frequency_hz
	var initial_res := primary.resonance

	engine.step_ticks(40) # 4.0 Simulationssekunden
	t.assert_near(engine.state.sim_time, 4.0, 1e-6, "Sim time advances accurately by fixed step")
	t.assert_true(not is_equal_approx(primary.frequency_hz, initial_freq), "Autonomous process changes frequency_hz")
	t.assert_true(not is_equal_approx(primary.resonance, initial_res), "Autonomous process changes resonance")
	t.assert_true(engine.state.history.size() >= 2, "Autonomous process records traceable history")

	# 2. Pause & Fortsetzen
	engine.set_paused(true)
	var paused_ticks := engine.advance_realtime(2.5)
	t.assert_eq(paused_ticks, 0, "Paused simulation executes 0 ticks")
	t.assert_near(engine.state.sim_time, 4.0, 1e-6, "Paused simulation does not advance sim_time")

	engine.set_paused(false)
	var resumed_ticks := engine.advance_realtime(0.5)
	t.assert_eq(resumed_ticks, 5, "Resumed simulation advances 5 ticks for 0.5s at 1.0x")

	# 3. Bildratenunabhaengigkeit (10 FPS vs 60 FPS vs 144 FPS fuer exakt 5.0 s)
	var sim_10fps := SimulationEngine.new()
	sim_10fps.initialize_default_universe(777123)
	for _i in range(50):
		sim_10fps.advance_realtime(0.1)

	var sim_60fps := SimulationEngine.new()
	sim_60fps.initialize_default_universe(777123)
	for _i in range(300):
		sim_60fps.advance_realtime(1.0 / 60.0)

	var sim_144fps := SimulationEngine.new()
	sim_144fps.initialize_default_universe(777123)
	for _i in range(720):
		sim_144fps.advance_realtime(1.0 / 144.0)

	t.assert_eq(sim_10fps.state.tick_count, 50, "10 FPS run executes 50 ticks for 5.0s")
	t.assert_eq(sim_60fps.state.tick_count, 50, "60 FPS run executes 50 ticks for 5.0s")
	t.assert_eq(sim_144fps.state.tick_count, 50, "144 FPS run executes 50 ticks for 5.0s")

	var p10 := sim_10fps.state.get_instance("manif_resonance_node_001")
	var p60 := sim_60fps.state.get_instance("manif_resonance_node_001")
	var p144 := sim_144fps.state.get_instance("manif_resonance_node_001")
	t.assert_near(p10.resonance, p60.resonance, 1e-9, "10 FPS vs 60 FPS resonance matches deterministically")
	t.assert_near(p10.resonance, p144.resonance, 1e-9, "10 FPS vs 144 FPS resonance matches deterministically")
	t.assert_near(p10.frequency_hz, p60.frequency_hz, 1e-9, "10 FPS vs 60 FPS frequency matches deterministically")
	t.assert_eq(p10.state_key, p144.state_key, "10 FPS vs 144 FPS state_key matches")

	# 4. Untersuchung aendert Wissensstatus, aber nicht die physischen Simulationswerte
	var before_freq := p10.frequency_hz
	var before_res := p10.resonance
	var analyzed := sim_10fps.investigate_instance("manif_resonance_node_001")
	t.assert_true(analyzed, "Investigate marks instance as analyzed")
	t.assert_eq(p10.knowledge_status, "KNOWLEDGE_ANALYZED", "Knowledge status transitions to KNOWLEDGE_ANALYZED")
	t.assert_near(p10.frequency_hz, before_freq, 1e-9, "Investigation does not alter frequency_hz")
	t.assert_near(p10.resonance, before_res, 1e-9, "Investigation does not alter resonance")
