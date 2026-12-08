class_name TestEnergyFlowSystem
extends RefCounted

## Unit- und Systemtests fuer das eigenstaendige EnergyFlowSystem (P1 Aufgabe B):
## Energieaustausch, strikte Energieerhaltung, mehrere gleichzeitige Fluesse,
## Resonanzabhaengigkeit, Flussumkehr, Unterbrechung, Grenzwerte, Determinismus & Persistenz.


static func run(t: TestRunner) -> void:
	print("[Suite] P1 EnergyFlowSystem")

	var defs := DefinitionRepository.new()
	defs.load_from_file()
	var def_node := defs.get_definition("fixture_resonance_node")
	var def_echo := defs.get_definition("fixture_harmonic_echo")

	# 1. Gerichteter Energieaustausch & strikte Energieerhaltung
	var eng := SimulationEngine.new(defs)
	eng.initialize_default_universe(40404)
	var e_total_before := eng.state.get_total_energy_potential()
	var e1_before := eng.state.get_instance("manif_resonance_node_001").energy_potential
	var e2_before := eng.state.get_instance("manif_harmonic_echo_002").energy_potential

	eng.step_ticks(40) # 4.0 s
	var e_total_after := eng.state.get_total_energy_potential()
	var e1_after := eng.state.get_instance("manif_resonance_node_001").energy_potential
	var e2_after := eng.state.get_instance("manif_harmonic_echo_002").energy_potential

	t.assert_near(e_total_after, e_total_before, 1e-6, "EnergyFlowSystem strictly conserves total universe energy")
	t.assert_true(e1_after < e1_before, "Higher-potential source loses energy")
	t.assert_true(e2_after > e2_before, "Lower-potential target gains energy")
	t.assert_eq(eng.state.energy_flows.size(), 1, "Tracks active directed EnergyFlow entry")
	t.assert_eq(String(eng.state.energy_flows[0]["source_id"]), "manif_resonance_node_001", "Flow direction matches high->low source")
	t.assert_eq(String(eng.state.energy_flows[0]["target_id"]), "manif_harmonic_echo_002", "Flow direction matches high->low target")
	t.assert_true(float(eng.state.energy_flows[0]["total_transferred"]) > 0.5, "Cumulative energy transfer increases accurately")
	t.assert_true(eng.state.get_instance("manif_resonance_node_001").net_energy_flow_rate < 0.0, "Source reports negative net flow rate")
	t.assert_true(eng.state.get_instance("manif_harmonic_echo_002").net_energy_flow_rate > 0.0, "Target reports positive net flow rate")

	# 2. Mehrere gleichzeitige Fluesse aus einer Quelle + Grenzwert (keine negative Energie)
	var eng_multi := SimulationEngine.new(defs)
	eng_multi.state = UniverseState.new()
	eng_multi.state.seed = 50505
	var src := ManifestationInstance.create_from_definition("src", def_node, Vector3(0, 0, 0), 0.0)
	src.energy_potential = 100.0
	var sink_a := ManifestationInstance.create_from_definition("sink_a", def_echo, Vector3(3.0, 0, 0), 0.0)
	sink_a.energy_potential = 10.0
	var sink_b := ManifestationInstance.create_from_definition("sink_b", def_echo, Vector3(-3.0, 0, 0), 0.0)
	sink_b.energy_potential = 20.0
	eng_multi.state.add_instance(src)
	eng_multi.state.add_instance(sink_a)
	eng_multi.state.add_instance(sink_b)
	eng_multi.state.add_relationship("r1", "src", "sink_a", "REL_TYPE_HARMONIC_COUPLING", 0.85, 0.9, 0.9)
	eng_multi.state.add_relationship("r2", "src", "sink_b", "REL_TYPE_HARMONIC_COUPLING", 0.85, 0.9, 0.9)

	var multi_total_start := eng_multi.state.get_total_energy_potential()
	eng_multi.step_ticks(60)
	t.assert_near(eng_multi.state.get_total_energy_potential(), multi_total_start, 1e-5, "Multi-flow strictly conserves total energy")
	t.assert_true(sink_a.energy_potential > 10.0 and sink_b.energy_potential > 20.0, "Both simultaneous sinks receive energy")
	t.assert_true(src.energy_potential >= 0.0, "Source energy never drops below 0")

	# 3. Resonanzstaerke beeinflusst Energieflussrate direkt
	var eng_hi := SimulationEngine.new(defs)
	eng_hi.initialize_default_universe(60606)
	eng_hi.tune_manifestation_frequency("manif_resonance_node_001", 0.62) # hohe Harmonie mit Echo (0.618)
	eng_hi.step_ticks(10)
	var rate_hi := float(eng_hi.state.energy_flows[0]["rate_per_sec"])

	var eng_lo := SimulationEngine.new(defs)
	eng_lo.initialize_default_universe(60606)
	eng_lo.tune_manifestation_frequency("manif_resonance_node_001", 1.05) # geringe Harmonie
	eng_lo.step_ticks(10)
	var rate_lo := float(eng_lo.state.energy_flows[0]["rate_per_sec"])
	t.assert_true(rate_hi > rate_lo, "Stronger resonance yields higher energy flow rate than weaker resonance")

	# 4. Flussumkehr bei invertiertem Potenzialgefaelle
	var eng_rev := SimulationEngine.new(defs)
	eng_rev.initialize_default_universe(70707)
	eng_rev.step_ticks(5)
	t.assert_eq(String(eng_rev.state.energy_flows[0]["source_id"]), "manif_resonance_node_001", "Initial flow runs node -> echo")
	eng_rev.state.get_instance("manif_resonance_node_001").energy_potential = 30.0
	eng_rev.state.get_instance("manif_harmonic_echo_002").energy_potential = 150.0
	eng_rev.step_ticks(5)
	t.assert_eq(String(eng_rev.state.energy_flows[0]["source_id"]), "manif_harmonic_echo_002", "Flow direction reverses when gradient inverts")
	var has_rev := false
	for ev in eng_rev.state.history:
		if String(ev.get("event_type", "")) == "energy_flow_reversed":
			has_rev = true
			break
	t.assert_true(has_rev, "Flow reversal is recorded in history")

	# 5. Unterbrochene Beziehung stoppt Energiefluss sauber
	eng_rev.state.relationships.clear()
	var e_before_break := eng_rev.state.get_instance("manif_harmonic_echo_002").energy_potential
	eng_rev.step_ticks(10)
	t.assert_near(
		eng_rev.state.get_instance("manif_harmonic_echo_002").energy_potential,
		e_before_break,
		1e-6,
		"Removed relationship stops energy transfer completely"
	)
	t.assert_eq(eng_rev.state.energy_flows.size(), 0, "Cleared relationships remove active flows")
