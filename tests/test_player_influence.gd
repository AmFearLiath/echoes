class_name TestPlayerInfluence
extends RefCounted

## Tests fuer die erste Spielerinteraktion ("Beeinflussen" – Frequenzanpassung, P1 Aufgabe C):
## Kausale Konsequenzen auf Resonanz, Partner, Energiefluss, Historie, Persistenz & UI.


static func run(t: TestRunner) -> void:
	print("[Suite] P1 Player Influence (Frequency Tuning)")

	var defs := DefinitionRepository.new()
	defs.load_from_file()

	# 1. Frequenzanpassung hin zu Harmonie verstaerkt Resonanz & Energiefluss kausal
	var eng_base := SimulationEngine.new(defs)
	eng_base.initialize_default_universe(80808)
	eng_base.step_ticks(20)

	var eng_tuned := SimulationEngine.new(defs)
	eng_tuned.initialize_default_universe(80808)
	var tune_res := eng_tuned.tune_manifestation_frequency("manif_resonance_node_001", 0.620)
	t.assert_true(tune_res.ok, "tune_manifestation_frequency succeeds for valid manifestation")
	t.assert_near(float(tune_res.new_frequency), 0.620, 1e-6, "Returns exact tuned frequency")

	# Historie enthaelt vollstaendige Eingriffsdaten
	var has_intervention := false
	var ev_payload: Dictionary = {}
	for ev in eng_tuned.state.history:
		if String(ev.get("event_type", "")) == "player_intervention":
			has_intervention = true
			ev_payload = ev.get("payload", {})
			break
	t.assert_true(has_intervention, "Player frequency intervention is logged in history")
	t.assert_true(ev_payload.has("old_frequency") and ev_payload.has("new_frequency"), "Intervention payload records old and new frequency")

	eng_tuned.step_ticks(20)
	var rel_base := float(eng_base.state.relationships[0]["strength"])
	var rel_tuned := float(eng_tuned.state.relationships[0]["strength"])
	t.assert_true(rel_tuned > rel_base, "Tuning closer to partner causally strengthens resonance relationship")

	var flow_base := float(eng_base.state.energy_flows[0]["total_transferred"])
	var flow_tuned := float(eng_tuned.state.energy_flows[0]["total_transferred"])
	t.assert_true(flow_tuned > flow_base, "Stronger resonance from player tuning causally increases transferred energy")

	var partner_base := eng_base.state.get_instance("manif_harmonic_echo_002").resonance
	var partner_tuned := eng_tuned.state.get_instance("manif_harmonic_echo_002").resonance
	t.assert_true(absf(partner_tuned - partner_base) > 0.005, "Partner manifestation reacts causally to player frequency tuning")

	# 2. Frequenzanpassung in Dissonanz -> Aufloesung -> Zurueckstimmen -> Wiederentstehung!
	eng_tuned.tune_manifestation_frequency("manif_resonance_node_001", 1.44)
	eng_tuned.step_ticks(35)
	t.assert_eq(eng_tuned.state.relationships.size(), 0, "Dissonant player tuning causes link dissolution")
	t.assert_eq(eng_tuned.state.energy_flows.size(), 0, "Link dissolution interrupts energy flow")

	# Zurueckstimmen auf Partnerfrequenz -> neue Beziehung entsteht autonom
	var echo_freq := eng_tuned.state.get_instance("manif_harmonic_echo_002").frequency_hz
	eng_tuned.tune_manifestation_frequency("manif_resonance_node_001", echo_freq)
	eng_tuned.step_ticks(30)
	t.assert_eq(eng_tuned.state.relationships.size(), 1, "Re-tuning into harmony autonomously reforms resonance relationship")
	t.assert_eq(eng_tuned.state.energy_flows.size(), 1, "Reformed relationship reignites directed energy flow")

	# 3. Persistenz von frequency_offset, player_intervention und energy_flows in SQLite
	if SqlitePersistenceService.is_sqlite_available():
		var db_path := "user://test_echoes_p1_influence.db"
		var global_path := ProjectSettings.globalize_path(db_path)
		if FileAccess.file_exists(global_path):
			DirAccess.remove_absolute(global_path)

		var svc := SqlitePersistenceService.new(db_path)
		var save_res := svc.save_universe(eng_tuned.state, defs)
		t.assert_true(save_res.ok, "SQLite saves P1 state including frequency_offset, energy_flows, and interventions")

		var load_res := svc.load_universe(eng_tuned.state.universe_id, defs)
		t.assert_true(load_res.ok, "SQLite loads P1 state cleanly")
		var loaded: UniverseState = load_res.state
		t.assert_near(
			loaded.get_instance("manif_resonance_node_001").frequency_offset,
			eng_tuned.state.get_instance("manif_resonance_node_001").frequency_offset,
			1e-6,
			"Player frequency_offset persists across Save/Load"
		)
		t.assert_eq(loaded.energy_flows.size(), 1, "Active energy_flows persist across Save/Load")
		t.assert_near(
			float(loaded.energy_flows[0]["total_transferred"]),
			float(eng_tuned.state.energy_flows[0]["total_transferred"]),
			1e-5,
			"Cumulative energy flow total_transferred persists across Save/Load"
		)
		var loaded_has_intervention := false
		for ev in loaded.history:
			if String(ev.get("event_type", "")) == "player_intervention":
				loaded_has_intervention = true
				break
		t.assert_true(loaded_has_intervention, "Player intervention history persists across Save/Load")

		if FileAccess.file_exists(global_path):
			DirAccess.remove_absolute(global_path)
