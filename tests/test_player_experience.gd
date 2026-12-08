class_name TestPlayerExperience
extends RefCounted

## Umfassende P1.1-Testsuite (Aufgabe L):
## - Erster Spielstart & kontextbezogene Einstiegsorientierung (inkl. Ueberspringen)
## - Verstaendliche Eigenschaftsinterpretationen (DE & EN)
## - Frequenzabstimmung: Erwartungsvorschau & echte kausale Rueckmeldung
## - Ereignisgebundenes Erkenntnissystem & strikte Duplikatvermeidung
## - Semantische 5-Kategorien-Historie & Rauschfilter
## - SQLite-Persistenz (Schema v3) & Migration v2 -> v3
## - Trennung von Spieleransicht und Technischen Details (kein P0 Test-Fixture in Spieleransicht)
## - Interaktive Erklaerung gesperrter Activity-Bereiche


static func run(t: TestRunner) -> void:
	print("[Suite] P1.1 Player Experience, Insights & Schema v3")

	var defs := DefinitionRepository.new()
	defs.load_from_file()
	var loc := LocalizationService.new()
	loc.load_from_csv()
	loc.set_locale("de")

	# 1. Erster Spielstart & Orientierungsphasen
	var eng := SimulationEngine.new(defs)
	eng.initialize_default_universe(445566)
	t.assert_eq(eng.get_current_onboarding_step(), "select_manifestation", "Fresh universe starts onboarding at select_manifestation")
	t.assert_eq(eng.state.insights.size(), 0, "Fresh universe starts with 0 insights")

	# 2. Auswahl -> Untersuchung -> Erkenntnis #1 (keine Duplikate!)
	eng.set_selected_instance_id("manif_resonance_node_001")
	t.assert_eq(eng.get_current_onboarding_step(), "investigate_manifestation", "Selecting manifestation advances onboarding to investigate_manifestation")

	var inv_ok := eng.investigate_instance("manif_resonance_node_001")
	t.assert_true(inv_ok, "Investigating manifestation succeeds")
	t.assert_true(eng.state.has_insight("insight_first_observation"), "Investigation unlocks insight_first_observation")
	var count_after_obs := eng.state.insights.size()
	# Erneutes Ausloesen darf keine Duplikate erzeugen
	eng.investigate_instance("manif_harmonic_echo_002")
	t.assert_eq(eng.state.insights.size(), count_after_obs, "Second investigation does not duplicate insight_first_observation")
	t.assert_eq(eng.get_current_onboarding_step(), "inspect_relationship", "Onboarding advances to inspect_relationship")

	# 3. Laufende Simulation erzeugt aktiven Energiefluss -> Betrachten der Beziehungen schaltet 2 Erkenntnisse frei
	eng.step_ticks(20)
	eng.notify_relationship_examined("manif_resonance_node_001")
	t.assert_true(eng.state.has_insight("insight_first_resonance"), "Examining real relationship unlocks insight_first_resonance")
	t.assert_true(eng.state.has_insight("insight_energy_flow"), "Examining active energy flow unlocks insight_energy_flow")
	var count_after_rel := eng.state.insights.size()
	eng.notify_relationship_examined("manif_resonance_node_001")
	t.assert_eq(eng.state.insights.size(), count_after_rel, "Re-examining relationship never duplicates insights")
	t.assert_eq(eng.get_current_onboarding_step(), "tune_frequency", "Onboarding advances to tune_frequency")

	# 4. Eigenschaftsinterpretationen (DE & EN, schwellenwertbasiert)
	var interp_stab_de := UniverseInterpreter.interpret_property("stability", 0.82, loc)
	t.assert_eq(String(interp_stab_de["label"]), loc.tr_key("INTERP_STAB_STEADY"), "High stability maps to steady DE interpretation")
	var interp_res_de := UniverseInterpreter.interpret_property("resonance", 0.91, loc)
	t.assert_eq(String(interp_res_de["label"]), loc.tr_key("INTERP_RES_PEAK"), "High resonance maps to peak DE interpretation")
	loc.set_locale("en")
	var interp_stab_en := UniverseInterpreter.interpret_property("stability", 0.82, loc)
	t.assert_eq(String(interp_stab_en["label"]), loc.tr_key("INTERP_STAB_STEADY"), "High stability maps to steady EN interpretation")
	loc.set_locale("de")

	# 5. Frequenz-Erwartungsvorschau & echte kausale Rueckmeldung + Erkenntnis #4 & #5
	var inst := eng.state.get_instance("manif_resonance_node_001")
	var echo := eng.state.get_instance("manif_harmonic_echo_002")
	var preview_harm := UniverseInterpreter.describe_tuning_preview(echo.frequency_hz, inst, eng.state, defs, loc)
	t.assert_eq(String(preview_harm["quality_key"]), "HARMONY_STRONG", "Tuning preview toward partner predicts strong harmony")
	var preview_dis := UniverseInterpreter.describe_tuning_preview(1.44, inst, eng.state, defs, loc)
	t.assert_eq(String(preview_dis["quality_key"]), "HARMONY_DISSONANT", "Tuning preview far from partner predicts dissonance")

	var tune_harm := eng.tune_manifestation_frequency("manif_resonance_node_001", echo.frequency_hz)
	t.assert_true(tune_harm.ok, "Harmonic frequency tuning succeeds")
	t.assert_true(eng.state.has_insight("insight_first_intervention"), "Player tuning unlocks insight_first_intervention")
	t.assert_true(
		eng.state.has_insight("insight_harmonic_amplification"),
		"Strengthening link via tuning unlocks insight_harmonic_amplification"
	)
	var outcome_harm := UniverseInterpreter.describe_intervention_outcome(tune_harm, eng.state, defs, loc)
	t.assert_true(outcome_harm != "", "Causal outcome description is generated from real before/after state")
	t.assert_eq(eng.get_current_onboarding_step(), "completed", "Completing full experiential arc completes onboarding")

	# 6. Dissonanter Eingriff loest reale Grenze der Resonanz aus -> Erkenntnis #6
	eng.tune_manifestation_frequency("manif_resonance_node_001", 1.44)
	eng.step_ticks(30)
	t.assert_true(eng.state.has_insight("insight_resonance_boundary"), "Real weakening/dissolution unlocks insight_resonance_boundary")
	var all_core_unlocked := true
	for cid in InsightSystem.CORE_P1_1_INSIGHT_IDS:
		if not eng.state.has_insight(cid):
			all_core_unlocked = false
	t.assert_true(all_core_unlocked, "All 6 core P1.1 insights unlocked through genuine simulation events")

	# 7. Semantische Ereigniskategorien & Rauschfilter
	t.assert_eq(UniverseInterpreter.classify_event("player_intervention"), "player", "Classifies player_intervention as player")
	t.assert_eq(UniverseInterpreter.classify_event("insight_unlocked"), "insight", "Classifies insight_unlocked as insight")
	t.assert_eq(UniverseInterpreter.classify_event("relationship_strengthened"), "resonance", "Classifies relationship_strengthened as resonance")
	t.assert_eq(UniverseInterpreter.classify_event("energy_flow_started"), "energy_flow", "Classifies energy_flow_started as energy_flow")
	t.assert_true(
		not UniverseInterpreter.is_player_significant_event({"event_type": "resonance_shift", "payload": {"delta": 0.046}}),
		"Tiny autonomous micro-oscillations are filtered out of calm player history"
	)
	var sem_text := UniverseInterpreter.format_event_text(
		{"event_type": "player_intervention", "instance_id": "manif_resonance_node_001", "payload": {"old_frequency": 0.78, "new_frequency": 0.62}},
		eng.state,
		defs,
		loc,
		false
	)
	t.assert_true(not sem_text.contains("manif_resonance_node_001"), "Semantic player event text hides internal instance IDs")

	# 8. Onboarding-Ueberspringen & SQLite Schema v3 Persistenz + Migration v2 -> v3
	eng.set_onboarding_dismissed(true)
	t.assert_true(eng.state.onboarding_dismissed, "Onboarding can be dismissed explicitly")

	if SqlitePersistenceService.is_sqlite_available():
		var db_v3 := "user://test_echoes_p1_1_v3.db"
		var global_v3 := ProjectSettings.globalize_path(db_v3)
		if FileAccess.file_exists(global_v3):
			DirAccess.remove_absolute(global_v3)

		var svc := SqlitePersistenceService.new(db_v3)
		var save_res := svc.save_universe(eng.state, defs)
		t.assert_true(save_res.ok, "SQLite v3 saves insights and onboarding_state cleanly")

		var load_res := svc.load_universe(eng.state.universe_id, defs)
		t.assert_true(load_res.ok, "SQLite v3 loads insights and onboarding_state cleanly")
		var loaded: UniverseState = load_res.state
		t.assert_eq(loaded.insights.size(), eng.state.insights.size(), "All unlocked insights persist across Save/Load")
		t.assert_eq(loaded.onboarding_dismissed, true, "Dismissed onboarding flag persists across Save/Load")
		t.assert_true(loaded.has_onboarding_step("applied_frequency_tune"), "Completed onboarding milestones persist across Save/Load")

		# Weiterlaufen nach Laden erzeugt keine doppelten Erkenntnisse
		var eng_reloaded := SimulationEngine.new(defs)
		eng_reloaded.load_universe_state(loaded)
		eng_reloaded.step_ticks(15)
		t.assert_eq(eng_reloaded.state.insights.size(), loaded.insights.size(), "Post-load simulation produces zero duplicate insights")

		if FileAccess.file_exists(global_v3):
			DirAccess.remove_absolute(global_v3)

		# Migration v2 -> v3 pruefen
		var db_v2 := "user://test_echoes_migration_v2.db"
		var global_v2 := ProjectSettings.globalize_path(db_v2)
		if FileAccess.file_exists(global_v2):
			DirAccess.remove_absolute(global_v2)

		var raw_v2: Object = ClassDB.instantiate(&"SQLite")
		raw_v2.path = db_v2
		raw_v2.open_db()
		raw_v2.query("CREATE TABLE schema_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);")
		raw_v2.query("INSERT INTO schema_meta VALUES ('schema_version', '2');")
		raw_v2.query("CREATE TABLE universes (universe_id TEXT PRIMARY KEY, schema_version INTEGER NOT NULL, name_key TEXT NOT NULL, seed INTEGER NOT NULL, sim_time REAL NOT NULL, tick_count INTEGER NOT NULL, time_scale REAL NOT NULL, is_paused INTEGER NOT NULL, active_perspective TEXT NOT NULL, selected_instance_id TEXT NOT NULL, updated_at TEXT NOT NULL);")
		raw_v2.query("CREATE TABLE manifestations (instance_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, definition_id TEXT NOT NULL, pos_x REAL NOT NULL, pos_y REAL NOT NULL, pos_z REAL NOT NULL, frequency_hz REAL NOT NULL, frequency_offset REAL NOT NULL DEFAULT 0.0, resonance REAL NOT NULL, stability REAL NOT NULL, intensity REAL NOT NULL, coherence REAL NOT NULL, energy_potential REAL NOT NULL, phase REAL NOT NULL, state_key TEXT NOT NULL, knowledge_status TEXT NOT NULL, updated_at_sim_time REAL NOT NULL);")
		raw_v2.query("CREATE TABLE relationships (relationship_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, source_id TEXT NOT NULL, target_id TEXT NOT NULL, relation_type TEXT NOT NULL, strength REAL NOT NULL, harmony REAL NOT NULL DEFAULT 0.78, phase_sync REAL NOT NULL DEFAULT 0.75, weak_ticks INTEGER NOT NULL DEFAULT 0, pattern_state TEXT NOT NULL DEFAULT 'active');")
		raw_v2.query("CREATE TABLE energy_flows (flow_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, relationship_id TEXT NOT NULL, source_id TEXT NOT NULL, target_id TEXT NOT NULL, rate_per_sec REAL NOT NULL, total_transferred REAL NOT NULL, state TEXT NOT NULL);")
		raw_v2.query("CREATE TABLE history_events (event_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, instance_id TEXT NOT NULL, sim_time REAL NOT NULL, event_type TEXT NOT NULL, summary_key TEXT NOT NULL, payload_json TEXT NOT NULL);")
		raw_v2.query("INSERT INTO universes VALUES ('univ_v2_p1', 2, 'APP_TITLE', 5555, 5.0, 50, 1.0, 0, 'cosmic_diorama', '', '2026-12-08');")
		raw_v2.query("INSERT INTO manifestations VALUES ('manif_v2_1', 'univ_v2_p1', 'fixture_resonance_node', 0, 0, 0, 0.72, 0.02, 0.85, 0.80, 0.65, 0.88, 115.0, 0.4, 'STATE_STABLE_ACTIVE', 'KNOWLEDGE_OBSERVED', 5.0);")
		raw_v2.close_db()

		var mig_v2_svc := SqlitePersistenceService.new(db_v2)
		var mig_v2_res := mig_v2_svc.load_universe("univ_v2_p1", defs)
		t.assert_true(mig_v2_res.ok, "P1 v2 SQLite database migrates cleanly to P1.1 v3")
		t.assert_eq(int(mig_v2_res.migration.get("migrated_from", -1)), 2, "Migration reports source version 2")
		t.assert_eq(int(mig_v2_res.migration.get("current_version", 0)), SchemaMigrations.CURRENT_DB_VERSION, "Migration reaches current schema version")
		t.assert_eq(mig_v2_res.state.insights.size(), 0, "Migrated v2 save initializes empty insights dictionary cleanly")
		t.assert_eq(mig_v2_res.state.onboarding_dismissed, false, "Migrated v2 save defaults onboarding_dismissed to false")

		if FileAccess.file_exists(global_v2):
			DirAccess.remove_absolute(global_v2)


static func run_ui_experience_tests(t: TestRunner, main_node: EchoesMain) -> void:
	print("[Suite] P1.1 UI Separation, Onboarding & Locked Activities")

	main_node.localization.set_locale("de")
	main_node.engine.initialize_default_universe(20261208)
	main_node.hud.sync_from_engine()

	# 1. Erster Spielstart zeigt subtilen Einstiegshinweis
	t.assert_true(main_node.hud._onboarding_panel.visible, "Fresh start displays subtle onboarding whisper")

	# 2. Gesperrte Activity-Bereiche sind interaktiv und zeigen Erklaerungskarte statt toter Buttons
	main_node.hud._on_activity_selected("experiment")
	t.assert_true(main_node.hud._activity_info_panel.visible, "Clicking future activity 'experiment' opens explanatory Activity Info card")
	t.assert_true(
		main_node.hud._activity_info_desc.text.strip_edges() != "",
		"Activity Info card explains purpose of future activity domain"
	)

	# 3. Spieleransicht vs. Technische Details (kein P0 Test-Fixture in normaler Spieleransicht!)
	main_node._select_instance("manif_resonance_node_001", true)
	var interp_ui := main_node.hud.focus_panel.get_displayed_interpretation_texts()
	t.assert_true(not bool(interp_ui["tech_meta_visible"]), "Technical metadata / Test-Fixture label is hidden in default Player View")
	t.assert_true(String(interp_ui["overview"]) != "", "FocusPanel displays human-readable living overview sentence")
	t.assert_true(String(interp_ui["stability"]) != "", "FocusPanel displays human-readable stability interpretation")
	t.assert_true(
		not main_node.hud.focus_panel._prop_val_labels["resonance"].visible,
		"Raw numeric telemetry stays hidden until Technical Details mode is enabled"
	)

	# Umschalten auf Technische Details blendet Zahlen & ID sauber ein und wieder aus
	main_node.hud.focus_panel.set_technical_mode(true)
	t.assert_true(main_node.hud.focus_panel._tech_meta_label.visible, "Technical Details toggle reveals internal metadata")
	t.assert_true(main_node.hud.focus_panel._prop_val_labels["resonance"].visible, "Technical Details toggle reveals raw numeric values")
	main_node.hud.focus_panel.set_technical_mode(false)
	t.assert_true(not main_node.hud.focus_panel._tech_meta_label.visible, "Returning to Player View hides technical metadata again")

	# 4. Beziehungen-Tab oeffnen loest echte Erkenntnis aus & Insights-Panel laesst sich oeffnen
	main_node.engine.step_ticks(20)
	main_node.hud.focus_panel._set_tab("relationships")
	t.assert_true(main_node.engine.state.has_insight("insight_first_resonance"), "Opening Relationships tab unlocks insight_first_resonance")
	main_node.hud.set_insights_panel_visible(true)
	t.assert_true(main_node.hud._insights_panel.visible, "Insights overview panel opens cleanly")
	main_node.hud.set_insights_panel_visible(false)

	# 5. Onboarding laesst sich explizit ausblenden
	main_node.hud.onboarding_dismiss_requested.emit()
	t.assert_true(not main_node.hud._onboarding_panel.visible, "Dismissing onboarding hides whisper immediately")
