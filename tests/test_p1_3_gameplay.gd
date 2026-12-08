class_name TestP13Gameplay
extends RefCounted

## Umfassende P1.3-Testsuite ("From Simulation to Game"):
## - Tutorial, Intro & abschaltbare kontextbezogene Hilfen
## - Schrittweises Aufdecken verborgener Eigenschaften im FocusPanel
## - 12 Erkenntnisse ueber 7 Kategorien & 5 Wissensstufen
## - Kontrollierte Experimente (Vorher/Nachher, Hypothese bestaetigt/widerlegt, Status-Aufstieg)
## - Organische Freischaltung aller 7 Aktivitaetsbereiche & 6-Phasen-Spielerreise
## - Gestalten (Ausrichten & energieerhaltende Kondensation mit exakter Nullsummen-Bilanz)
## - Erhalten (Harmonische Stabilisierung ohne Energieerzeugung)
## - Erweitern (Entdeckung neuer Sektoren & Phaenomenfamilien + Netzwerk-Erkenntnis)
## - Kausale Ereignis-Chronik (Filter Autonom/Spieler/Markiert, Lesezeichen)
## - Dynamische Forschungsfragen (aktiv -> beantwortet)
## - SQLite Schema v4 Roundtrip, Migration v3 -> v4 & Multi-Slot-Spielstandverwaltung
## - UserSettingsService Persistenz & Sanitization
## - End-to-End 11-Schritte Vertical Slice im Live-HudController


static func run(t: TestRunner) -> void:
	print("[Suite] P1.3 Core Gameplay, Progression, Chronicle, Multi-Slot v4 & Settings")

	var defs := DefinitionRepository.new()
	defs.load_from_file()
	var loc := LocalizationService.new()
	loc.load_from_csv()
	loc.set_locale("de")

	# 1. Startzustand: Nur Beobachten & Untersuchen aktiv; Experiment/Gestalten/Erhalten/Erweitern gesperrt
	var eng := SimulationEngine.new(defs)
	eng.initialize_default_universe(20261208, "univ_p13_test", "Test-Universum")
	t.assert_true(TutorialJourneySystem.should_play_intro(eng.state), "Brand-new universe qualifies for atmospheric intro")
	t.assert_true(ActivityProgressionSystem.is_activity_unlocked(eng.state, "observe"), "Observe unlocked at start")
	t.assert_true(ActivityProgressionSystem.is_activity_unlocked(eng.state, "investigate"), "Investigate unlocked at start")
	t.assert_true(not ActivityProgressionSystem.is_activity_unlocked(eng.state, "experiment"), "Experiment starts locked before understanding")
	t.assert_true(not ActivityProgressionSystem.is_activity_unlocked(eng.state, "shape"), "Shape starts locked")
	t.assert_true(not ActivityProgressionSystem.is_activity_unlocked(eng.state, "expand"), "Expand starts locked")
	t.assert_eq(int(ActivityProgressionSystem.get_player_journey_phase(eng.state)["index"]), 1, "Starts in Journey Phase I (Perception)")
	t.assert_true(eng.state.research_questions.has("rq_first_phenomenon"), "First open research question generated automatically")

	# 2. Auswahl & Untersuchung -> Erkenntnis #1 + Phase II + Beeinflussen freigeschaltet
	eng.mark_intro_completed()
	t.assert_true(not TutorialJourneySystem.should_play_intro(eng.state), "Intro does not replay after completion")
	eng.set_selected_instance_id("manif_resonance_node_001")
	eng.investigate_instance("manif_resonance_node_001")
	t.assert_true(eng.state.has_insight("insight_first_observation"), "Investigation unlocks insight_first_observation")
	t.assert_true(ActivityProgressionSystem.is_activity_unlocked(eng.state, "influence"), "First observation unlocks Influence")
	t.assert_eq(int(ActivityProgressionSystem.get_player_journey_phase(eng.state)["index"]), 2, "Advances to Journey Phase II (Understanding)")
	t.assert_eq(String(eng.state.research_questions["rq_first_phenomenon"]["status"]), "answered", "First research question answered via investigation")

	# 3. Autonome Entwicklung & Beziehung betrachten -> Experimentieren freigeschaltet + Phase III
	eng.step_ticks(30)
	eng.notify_relationship_examined("manif_resonance_node_001")
	t.assert_true(eng.state.has_insight("insight_first_resonance"), "Examining relationship unlocks insight_first_resonance")
	t.assert_true(ActivityProgressionSystem.is_activity_unlocked(eng.state, "experiment"), "Observation + Resonance unlocks Experiment")
	t.assert_eq(int(ActivityProgressionSystem.get_player_journey_phase(eng.state)["index"]), 3, "Advances to Journey Phase III (Interaction)")

	# 4. Kontrolliertes Experiment (Vorher/Nachher) -> bestaetigt + Statusaufstieg + Gestalten freigeschaltet
	var echo_freq := eng.state.get_instance("manif_harmonic_echo_002").frequency_hz
	var exp_res := eng.start_experiment("manif_resonance_node_001", "manif_harmonic_echo_002", "hyp_strengthen_resonance", echo_freq)
	t.assert_true(exp_res.ok, "Controlled experiment starts cleanly on live simulation")
	t.assert_eq(eng.state.experiments.size(), 1, "Experiment is recorded in UniverseState.experiments")
	t.assert_eq(String(eng.state.experiments[0]["outcome"]), "running", "Experiment begins in running state")
	eng.step_ticks(ExperimentSystem.EVAL_TICKS + 2)
	t.assert_true(String(eng.state.experiments[0]["outcome"]) != "running", "Experiment finishes evaluation after real ticks")
	t.assert_true(eng.state.has_insight("insight_controlled_experiment"), "Completing experiment unlocks insight_controlled_experiment")
	t.assert_eq(
		String(eng.state.insights["insight_controlled_experiment"]["knowledge_stage"]),
		"experimentally_confirmed",
		"Experiment insight carries experimentally_confirmed knowledge stage"
	)
	t.assert_true(ActivityProgressionSystem.is_activity_unlocked(eng.state, "shape"), "Experiment unlocks Shape")
	t.assert_eq(int(ActivityProgressionSystem.get_player_journey_phase(eng.state)["index"]), 4, "Advances to Journey Phase IV (Shaping)")

	# 5. Gestalten: Harmonische Ausrichtung & Energieerhaltende Kondensation (exakte Nullsumme!)
	var energy_before_condense := eng.state.get_total_energy_potential()
	var align_res := eng.shape_resonance_alignment("manif_resonance_node_001", "manif_harmonic_echo_002")
	t.assert_true(align_res.ok, "Shaping resonance alignment succeeds")
	t.assert_true(eng.state.has_insight("insight_harmonic_shaping"), "Shaping unlocks insight_harmonic_shaping")
	var cond_res := eng.shape_condense_manifestation("manif_resonance_node_001", "fixture_harmonic_echo")
	t.assert_true(cond_res.ok, "Condensing manifestation from excess donor energy succeeds")
	var energy_after_condense := eng.state.get_total_energy_potential()
	t.assert_near(energy_after_condense, energy_before_condense, 1e-5, "Condensing manifestation strictly preserves total universe energy (zero-sum!)")
	t.assert_eq(eng.state.instances.size(), 3, "Universe now has 3 manifestations after condensation")

	# 6. Erhalten: Instabile Manifestation erkennen & harmonisch stabilisieren (0 Energieerzeugung!)
	var energy_before_stab := eng.state.get_total_energy_potential()
	eng.state.get_instance("manif_resonance_node_001").stability = 0.42
	eng.step_ticks(2)
	t.assert_true(ActivityProgressionSystem.is_activity_unlocked(eng.state, "sustain"), "Unstable structure unlocks Sustain")
	var stab_res := eng.stabilize_manifestation("manif_resonance_node_001")
	t.assert_true(stab_res.ok, "Harmonic stabilization succeeds")
	t.assert_true(float(stab_res.after_stability) > 0.55, "Stabilization demonstrably raises stability")
	t.assert_near(eng.state.get_total_energy_potential(), energy_before_stab, 1e-5, "Stabilization never creates energy from nothing")
	t.assert_true(eng.state.has_insight("insight_structural_preservation"), "Stabilization unlocks insight_structural_preservation")

	# 7. Erweitern: Alle 3 aeusseren Sektoren mit neuen Phaenomenfamilien entdecken + Phase VI
	t.assert_true(ActivityProgressionSystem.is_activity_unlocked(eng.state, "expand"), "Sufficient insights/shaping unlock Expand")
	var exp1 := eng.expand_universe_sector()
	t.assert_true(exp1.ok, "Expanding outer sector 1 succeeds")
	t.assert_eq(String(exp1.definition_id), "manifestation_matter_nucleus", "Sector 1 discovers Matter Nucleus family")
	t.assert_true(eng.state.has_insight("insight_cosmic_expansion"), "Expanding sector unlocks insight_cosmic_expansion")
	t.assert_eq(int(ActivityProgressionSystem.get_player_journey_phase(eng.state)["index"]), 6, "Reaches Journey Phase VI (Expansion)")
	var exp2 := eng.expand_universe_sector()
	var exp3 := eng.expand_universe_sector()
	var exp4 := eng.expand_universe_sector()
	t.assert_true(exp2.ok and exp3.ok, "Sectors 2 (Stellar Ember) and 3 (Void Anomaly) discover cleanly")
	t.assert_true(not exp4.ok, "Exploring beyond defined outer sectors fails gracefully")
	t.assert_eq(eng.state.instances.size(), 6, "Universe contains 6 distinct manifestations after shaping + 3 expansions")

	# 8. Kausale Chronik (Filter Autonom / Spieler / Erkenntnis / Markiert & Lesezeichen)
	var player_evs := EventChronicleSystem.query_events(eng.state, "player", "", false, 30)
	var auto_evs := EventChronicleSystem.query_events(eng.state, "autonomous", "", false, 30)
	var ins_evs := EventChronicleSystem.query_events(eng.state, "insight", "", false, 30)
	t.assert_true(not player_evs.is_empty(), "Chronicle records player-originated events")
	t.assert_true(not auto_evs.is_empty(), "Chronicle records autonomous-originated events")
	t.assert_true(not ins_evs.is_empty(), "Chronicle records insight-originated events")
	var first_ev_id := String(player_evs[0]["event_id"])
	var bm_on := eng.toggle_event_bookmarked(first_ev_id)
	t.assert_true(bm_on, "Chronicle event can be bookmarked")
	var marked_evs := EventChronicleSystem.query_events(eng.state, "bookmarked", "", false, 10)
	t.assert_eq(marked_evs.size(), 1, "Bookmarked chronicle filter returns exactly bookmarked event")

	eng.toggle_instance_marked("manif_resonance_node_001")
	t.assert_true(eng.state.is_instance_marked("manif_resonance_node_001"), "Manifestation can be marked in Observe radar")

	# 9. Kontextbezogene Hilfen abschaltbar
	var hint_off := TutorialJourneySystem.get_contextual_hint(eng.state, "manif_resonance_node_001", false)
	t.assert_true(hint_off.is_empty(), "Contextual hints return empty when disabled in settings")

	# 10. UserSettingsService Persistenz & Sanitization
	var cfg_path := "user://test_echoes_p13_settings.cfg"
	var cfg_global := ProjectSettings.globalize_path(cfg_path)
	if FileAccess.file_exists(cfg_global):
		DirAccess.remove_absolute(cfg_global)
	var us := UserSettingsService.new(cfg_path)
	us.set_value("master_volume", 0.55, true)
	us.set_value("graphics_quality", "medium", true)
	us.set_value("hints_enabled", false, true)
	us.set_value("camera_sensitivity", 99.0, true) # clamp auf 2.0
	var us2 := UserSettingsService.new(cfg_path)
	us2.load_settings()
	t.assert_near(float(us2.get_value("master_volume")), 0.55, 1e-4, "UserSettings persists master_volume")
	t.assert_eq(String(us2.get_value("graphics_quality")), "medium", "UserSettings persists graphics_quality")
	t.assert_eq(bool(us2.get_value("hints_enabled")), false, "UserSettings persists hints_enabled toggle")
	t.assert_near(float(us2.get_value("camera_sensitivity")), 2.0, 1e-4, "UserSettings clamps out-of-range camera_sensitivity")
	if FileAccess.file_exists(cfg_global):
		DirAccess.remove_absolute(cfg_global)

	# 11. SQLite Schema v4 Roundtrip, Multi-Slot-Verwaltung & Migration v3 -> v4
	if SqlitePersistenceService.is_sqlite_available():
		var db_v4 := "user://test_echoes_p13_v4.db"
		var global_v4 := ProjectSettings.globalize_path(db_v4)
		if FileAccess.file_exists(global_v4):
			DirAccess.remove_absolute(global_v4)

		var svc := SqlitePersistenceService.new(db_v4)
		var s1 := svc.save_universe(eng.state, defs)
		t.assert_true(s1.ok, "SQLite v4 saves full P1.3 universe state cleanly")

		# Zweiten Spielstand-Slot anlegen
		var eng_b := SimulationEngine.new(defs)
		eng_b.initialize_default_universe(777111, "univ_slot_second", "Zweites Universum")
		eng_b.step_ticks(12)
		var s2 := svc.save_universe(eng_b.state, defs)
		t.assert_true(s2.ok, "SQLite v4 saves second multi-slot universe cleanly")

		var slots := svc.list_saved_universes()
		t.assert_eq(slots.size(), 2, "list_saved_universes returns both saved slots with metadata")

		var l1 := svc.load_universe("univ_p13_test", defs)
		t.assert_true(l1.ok, "SQLite v4 loads full P1.3 universe state cleanly")
		var rest: UniverseState = l1.state
		t.assert_eq(rest.slot_label, "Test-Universum", "Restored slot_label matches")
		t.assert_eq(rest.instances.size(), 6, "Restored all 6 manifestations including shaped & expanded sectors")
		t.assert_eq(rest.experiments.size(), 1, "Restored experiment log persists cleanly")
		t.assert_eq(rest.expanded_sectors, 3, "Restored expanded_sectors count matches")
		t.assert_true(rest.intro_completed, "Restored intro_completed flag matches")
		t.assert_true(rest.is_instance_marked("manif_resonance_node_001"), "Restored marked manifestation persists")
		t.assert_true(rest.unlocked_activities.has("expand"), "Restored unlocked_activities persist cleanly")
		t.assert_eq(EventChronicleSystem.query_events(rest, "bookmarked", "", false, 10).size(), 1, "Restored bookmarked chronicle event persists")
		t.assert_eq(String(rest.research_questions["rq_first_phenomenon"]["status"]), "answered", "Restored answered research question persists")

		var del_res := svc.delete_universe("univ_slot_second")
		t.assert_true(del_res.ok, "Deleting second save slot succeeds")
		t.assert_eq(svc.list_saved_universes().size(), 1, "Only 1 slot remains after delete_universe")

		if FileAccess.file_exists(global_v4):
			DirAccess.remove_absolute(global_v4)

		# Migration v3 -> v4 pruefen
		var db_v3 := "user://test_echoes_mig_v3_v4.db"
		var global_v3 := ProjectSettings.globalize_path(db_v3)
		if FileAccess.file_exists(global_v3):
			DirAccess.remove_absolute(global_v3)
		var raw3: Object = ClassDB.instantiate(&"SQLite")
		raw3.path = db_v3
		raw3.open_db()
		raw3.query("CREATE TABLE schema_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);")
		raw3.query("INSERT INTO schema_meta VALUES ('schema_version', '3');")
		raw3.query("CREATE TABLE universes (universe_id TEXT PRIMARY KEY, schema_version INTEGER NOT NULL, name_key TEXT NOT NULL, seed INTEGER NOT NULL, sim_time REAL NOT NULL, tick_count INTEGER NOT NULL, time_scale REAL NOT NULL, is_paused INTEGER NOT NULL, active_perspective TEXT NOT NULL, selected_instance_id TEXT NOT NULL, onboarding_dismissed INTEGER NOT NULL DEFAULT 0, onboarding_steps_json TEXT NOT NULL DEFAULT '[]', updated_at TEXT NOT NULL);")
		raw3.query("CREATE TABLE manifestations (instance_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, definition_id TEXT NOT NULL, pos_x REAL NOT NULL, pos_y REAL NOT NULL, pos_z REAL NOT NULL, frequency_hz REAL NOT NULL, frequency_offset REAL NOT NULL DEFAULT 0.0, resonance REAL NOT NULL, stability REAL NOT NULL, intensity REAL NOT NULL, coherence REAL NOT NULL, energy_potential REAL NOT NULL, phase REAL NOT NULL, state_key TEXT NOT NULL, knowledge_status TEXT NOT NULL, updated_at_sim_time REAL NOT NULL);")
		raw3.query("CREATE TABLE relationships (relationship_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, source_id TEXT NOT NULL, target_id TEXT NOT NULL, relation_type TEXT NOT NULL, strength REAL NOT NULL, harmony REAL NOT NULL DEFAULT 0.78, phase_sync REAL NOT NULL DEFAULT 0.75, weak_ticks INTEGER NOT NULL DEFAULT 0, pattern_state TEXT NOT NULL DEFAULT 'active');")
		raw3.query("CREATE TABLE energy_flows (flow_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, relationship_id TEXT NOT NULL, source_id TEXT NOT NULL, target_id TEXT NOT NULL, rate_per_sec REAL NOT NULL, total_transferred REAL NOT NULL, state TEXT NOT NULL);")
		raw3.query("CREATE TABLE insights (universe_id TEXT NOT NULL, insight_id TEXT NOT NULL, unlocked_at_sim_time REAL NOT NULL, trigger_event_id TEXT NOT NULL, trigger_instance_id TEXT NOT NULL, trigger_summary_key TEXT NOT NULL, PRIMARY KEY (universe_id, insight_id));")
		raw3.query("CREATE TABLE history_events (event_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, instance_id TEXT NOT NULL, sim_time REAL NOT NULL, event_type TEXT NOT NULL, summary_key TEXT NOT NULL, payload_json TEXT NOT NULL);")
		raw3.query("INSERT INTO universes VALUES ('univ_v3_old', 3, 'APP_TITLE', 9001, 4.0, 40, 1.0, 0, 'cosmic_diorama', '', 0, '[\"selected_manifestation\"]', '2026-12-08');")
		raw3.query("INSERT INTO manifestations VALUES ('manif_v3_1', 'univ_v3_old', 'fixture_resonance_node', 0, 0, 0, 0.73, 0.0, 0.84, 0.80, 0.64, 0.86, 118.0, 0.3, 'STATE_STABLE_ACTIVE', 'KNOWLEDGE_ANALYZED', 4.0);")
		raw3.query("INSERT INTO insights VALUES ('univ_v3_old', 'insight_first_observation', 2.0, 'evt_000001', 'manif_v3_1', 'INSIGHT_FIRST_OBS_TRIGGER');")
		raw3.close_db()

		var mig3_svc := SqlitePersistenceService.new(db_v3)
		var mig3_res := mig3_svc.load_universe("univ_v3_old", defs)
		t.assert_true(mig3_res.ok, "P1.2 v3 database migrates cleanly to P1.3 v4")
		t.assert_eq(int(mig3_res.migration.get("migrated_from", -1)), 3, "Migration reports source version 3")
		t.assert_eq(int(mig3_res.migration.get("current_version", 0)), 4, "Migration upgrades to target version 4")
		t.assert_true(mig3_res.state.has_insight("insight_first_observation"), "Migrated v3->v4 preserves existing insights")
		if FileAccess.file_exists(global_v3):
			DirAccess.remove_absolute(global_v3)


static func run_ui_vertical_slice_tests(t: TestRunner, main_node: EchoesMain) -> void:
	print("[Suite] P1.3 UI Vertical Slice (Unveiling, Workspaces, Journal, Chronicle & Saves)")

	main_node.localization.set_locale("de")
	main_node.engine.initialize_default_universe(20261208)
	main_node.hud.sync_from_engine()

	# 1. Schrittweises Aufdecken: Vor Untersuchung zeigt Stabilitaet "Noch nicht untersucht"
	main_node._select_instance("manif_resonance_node_001", true)
	var before_inv := main_node.hud.focus_panel.get_displayed_interpretation_texts()
	t.assert_true(String(before_inv["stability"]).contains(main_node.localization.tr_key("PROP_UNEXAMINED")), "Unanalyzed manifestation veils deep stability in Player View")

	# 2. Untersuchung deckt verborgene Eigenschaften sofort auf
	main_node._on_investigate_requested("manif_resonance_node_001")
	var after_inv := main_node.hud.focus_panel.get_displayed_interpretation_texts()
	t.assert_true(not String(after_inv["stability"]).contains(main_node.localization.tr_key("PROP_UNEXAMINED")), "Investigating manifestation unveils stability in Player View")

	# 3. Beziehung pruefen schaltet Experimentieren frei -> Workspace oeffnet sich
	main_node.engine.step_ticks(20)
	main_node.hud.focus_panel._set_tab("relationships")
	main_node.hud._on_activity_selected("experiment")
	t.assert_true(main_node.hud.activity_workspace.visible, "Unlocked Experiment activity opens ActivityWorkspacePanel")
	t.assert_eq(main_node.hud.activity_workspace.get_active_mode(), "experiment", "Workspace is in experiment mode")

	# 4. 3-Tab-Journal (Erkenntnisse / Forschungsfragen / Spielerreise) & Chronik oeffnen sauber
	main_node.hud.set_insights_panel_visible(true)
	main_node.hud.set_journal_tab("questions")
	main_node.hud.set_journal_tab("journey")
	main_node.hud.set_journal_tab("insights")
	t.assert_true(main_node.hud._insights_panel.visible, "3-tab Journal switches cleanly between Insights, Questions & Journey")
	main_node.hud.set_insights_panel_visible(false)

	main_node.hud._toggle_chronicle()
	t.assert_true(main_node.hud._chronicle_panel.visible, "Chronicle panel opens cleanly")
	main_node.hud._toggle_chronicle()

	# 5. Einstellungen & Spielstandmenue oeffnen/schliessen ohne Fehler
	main_node.hud._toggle_settings()
	t.assert_true(main_node.hud.settings_panel.visible, "SettingsPanel opens cleanly")
	main_node.hud._toggle_settings()
	main_node.hud._toggle_save_slots()
	t.assert_true(main_node.hud.save_slots_panel.visible, "SaveSlotsPanel opens cleanly")
	main_node.hud._toggle_save_slots()
