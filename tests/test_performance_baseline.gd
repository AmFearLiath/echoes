class_name TestPerformanceBaseline
extends RefCounted

## Misst die reine Simulations-Performance getrennt vom Rendering (P0.5 Basiswerte)
## fuer 2, 50 und 200 Manifestations-Instanzen ueber jeweils 200 Ticks (20 Sim-Sekunden).


static func run(t: TestRunner) -> void:
	print("[Suite] Simulation Performance Baseline")

	var defs := DefinitionRepository.new()
	defs.load_from_file()
	var base_def := defs.get_definition("fixture_resonance_node")

	for count in [2, 50, 200]:
		var engine := SimulationEngine.new(defs)
		engine.state = UniverseState.new()
		engine.state.seed = 424242
		engine.clock.reset(0.0, 0, 1.0, false)

		for i in range(count):
			var inst := ManifestationInstance.create_from_definition(
				"perf_inst_%04d" % i,
				base_def,
				Vector3(float(i % 10) * 3.0, 0.0, float(i / 10) * 3.0),
				float(i) * 0.17
			)
			engine.state.add_instance(inst)
			if i > 0 and i % 4 == 0:
				engine.state.add_relationship(
					"perf_rel_%04d" % i,
					"perf_inst_%04d" % (i - 1),
					"perf_inst_%04d" % i,
					"REL_TYPE_HARMONIC_COUPLING",
					0.75
				)

		var start_usec := Time.get_ticks_usec()
		engine.step_ticks(200)
		var elapsed_usec := Time.get_ticks_usec() - start_usec
		var ms_total := float(elapsed_usec) / 1000.0
		var us_per_tick := float(elapsed_usec) / 200.0
		print("  [Perf] %3d instances x 200 ticks: %.2f ms total (%.1f us/tick)" % [count, ms_total, us_per_tick])
		t.record_metric("sim_%d_inst_200ticks_ms" % count, snappedf(ms_total, 0.01))
		t.record_metric("sim_%d_inst_us_per_tick" % count, snappedf(us_per_tick, 0.1))
		# Grosszuegige Sicherheitsgrenze: 200 Instanzen x 200 Ticks deutlich unter 500 ms.
		t.assert_true(ms_total < 500.0, "Simulation throughput for %d instances stays fast (< 500 ms / 200 ticks)" % count)
