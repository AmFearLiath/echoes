class_name TestPersistenceSqlite
extends RefCounted

## Prueft SQLite-Integration (godot-sqlite v4.9): Speichern, Laden, Integritaetspruefung,
## Fehlerbehandlung bei beschaedigten Daten sowie Schema-Migration v0 -> v1 und Versionsablehnung.


static func run(t: TestRunner) -> void:
	print("[Suite] SQLite Persistence & Migrations")

	t.assert_true(SqlitePersistenceService.is_sqlite_available(), "godot-sqlite GDExtension 'SQLite' class is loaded")
	if not SqlitePersistenceService.is_sqlite_available():
		return

	var defs := DefinitionRepository.new()
	defs.load_from_file()

	# 1. Save / Load Roundtrip in isolierter Test-DB
	var test_db_path := "user://test_echoes_roundtrip.db"
	_remove_file_if_exists(test_db_path)

	var eng1 := SimulationEngine.new(defs)
	eng1.initialize_default_universe(998877)
	eng1.step_ticks(65) # 6.5 s
	eng1.set_time_scale(2.0)
	eng1.set_paused(true)
	eng1.set_active_perspective("living_universe")
	eng1.set_selected_instance_id("manif_resonance_node_001")
	eng1.investigate_instance("manif_resonance_node_001")

	var service := SqlitePersistenceService.new(test_db_path)
	var save_res := service.save_universe(eng1.state, defs)
	t.assert_true(save_res.ok, "SQLite save_universe succeeds")
	t.assert_true(service.has_saved_universe("univ_echoes_p0_001"), "Saved universe is detected in SQLite")

	var load_res := service.load_universe("univ_echoes_p0_001", defs)
	t.assert_true(load_res.ok, "SQLite load_universe succeeds")
	var restored: UniverseState = load_res.state
	t.assert_eq(restored.seed, 998877, "Restored seed matches")
	t.assert_eq(restored.tick_count, 65, "Restored tick_count matches")
	t.assert_near(restored.sim_time, 6.5, 1e-6, "Restored sim_time matches")
	t.assert_eq(restored.is_paused, true, "Restored paused flag matches")
	t.assert_near(restored.time_scale, 2.0, 1e-6, "Restored time_scale matches")
	t.assert_eq(restored.active_perspective, "living_universe", "Restored perspective matches")
	t.assert_eq(restored.selected_instance_id, "manif_resonance_node_001", "Restored selection ID matches")
	t.assert_eq(restored.instances.size(), 2, "Restored manifestation count matches")
	t.assert_eq(restored.relationships.size(), 1, "Restored relationship count matches")
	var orig_rel: Dictionary = eng1.state.relationships[0]
	var rest_rel: Dictionary = restored.relationships[0]
	t.assert_eq(rest_rel["relationship_id"], orig_rel["relationship_id"], "Restored relationship_id matches")
	t.assert_eq(rest_rel["source_id"], orig_rel["source_id"], "Restored relationship source_id matches")
	t.assert_eq(rest_rel["target_id"], orig_rel["target_id"], "Restored relationship target_id matches")
	t.assert_near(float(rest_rel["strength"]), float(orig_rel["strength"]), 1e-6, "Restored dynamic relationship strength matches")
	t.assert_eq(restored.history.size(), eng1.state.history.size(), "Restored exact history event count matches")
	t.assert_eq(restored.history[0]["event_id"], eng1.state.history[0]["event_id"], "Restored oldest history event_id matches")
	t.assert_eq(
		restored.history[restored.history.size() - 1]["event_id"],
		eng1.state.history[eng1.state.history.size() - 1]["event_id"],
		"Restored latest history event_id matches"
	)
	t.assert_eq(
		restored.history[restored.history.size() - 1]["event_type"],
		eng1.state.history[eng1.state.history.size() - 1]["event_type"],
		"Restored latest history event_type matches"
	)

	var orig_p := eng1.state.get_instance("manif_resonance_node_001")
	var rest_p := restored.get_instance("manif_resonance_node_001")
	t.assert_near(rest_p.frequency_hz, orig_p.frequency_hz, 1e-6, "Restored frequency_hz matches")
	t.assert_near(rest_p.resonance, orig_p.resonance, 1e-6, "Restored resonance matches")
	t.assert_eq(rest_p.knowledge_status, "KNOWLEDGE_ANALYZED", "Restored knowledge_status matches")

	# Weiterlaufen nach dem Laden bleibt konsistent
	var eng2 := SimulationEngine.new(defs)
	eng2.load_universe_state(restored)
	eng2.set_paused(false)
	eng2.step_ticks(15)
	eng1.set_paused(false)
	eng1.step_ticks(15)
	t.assert_near(
		eng2.state.get_instance("manif_resonance_node_001").resonance,
		eng1.state.get_instance("manif_resonance_node_001").resonance,
		1e-6,
		"Post-load simulation continues identically to original run"
	)

	# 2. Korrupte Daten im DB-Stand werden klar abgelehnt (keine stille Ruecksetzung)
	var corrupt_db: Object = ClassDB.instantiate(&"SQLite")
	corrupt_db.path = test_db_path
	corrupt_db.open_db()
	corrupt_db.query("UPDATE manifestations SET resonance = 9.99 WHERE instance_id = 'manif_resonance_node_001';")
	corrupt_db.close_db()

	var corrupt_load := service.load_universe("univ_echoes_p0_001", defs)
	t.assert_true(not corrupt_load.ok, "Corrupted manifestation value in SQLite is rejected by SaveValidator")
	t.assert_true(corrupt_load.errors.size() > 0, "Corrupted load reports explicit validation error")
	_remove_file_if_exists(test_db_path)

	# 3. Migration v0 -> v1 pruefen
	var mig_db_path := "user://test_echoes_migration_v0.db"
	_remove_file_if_exists(mig_db_path)
	var v0_db: Object = ClassDB.instantiate(&"SQLite")
	v0_db.path = mig_db_path
	v0_db.open_db()
	v0_db.query("CREATE TABLE universes (universe_id TEXT PRIMARY KEY, name_key TEXT NOT NULL, seed INTEGER NOT NULL, sim_time REAL NOT NULL, tick_count INTEGER NOT NULL, time_scale REAL NOT NULL, is_paused INTEGER NOT NULL);")
	v0_db.query("CREATE TABLE manifestations (instance_id TEXT PRIMARY KEY, universe_id TEXT NOT NULL, definition_id TEXT NOT NULL, pos_x REAL NOT NULL, pos_y REAL NOT NULL, pos_z REAL NOT NULL, frequency_hz REAL NOT NULL, resonance REAL NOT NULL, stability REAL NOT NULL, intensity REAL NOT NULL, coherence REAL NOT NULL, phase REAL NOT NULL, state_key TEXT NOT NULL);")
	v0_db.query("INSERT INTO universes VALUES ('univ_legacy', 'APP_TITLE', 1234, 3.0, 30, 1.0, 0);")
	v0_db.query("INSERT INTO manifestations VALUES ('manif_legacy_1', 'univ_legacy', 'fixture_resonance_node', 0, 0, 0, 0.73, 0.85, 0.79, 0.65, 0.90, 0.5, 'STATE_STABLE_ACTIVE');")
	v0_db.close_db()

	var mig_service := SqlitePersistenceService.new(mig_db_path)
	var mig_load := mig_service.load_universe("univ_legacy", defs)
	t.assert_true(mig_load.ok, "Legacy v0 SQLite database migrates cleanly to v1")
	t.assert_eq(int(mig_load.migration.get("migrated_from", -1)), 0, "Migration reports source version 0")
	t.assert_eq(mig_load.state.active_perspective, "cosmic_diorama", "Migrated universe receives default active_perspective")
	t.assert_eq(mig_load.state.get_instance("manif_legacy_1").knowledge_status, "KNOWLEDGE_OBSERVED", "Migrated instance receives default knowledge_status")
	_remove_file_if_exists(mig_db_path)

	# 4. Zukuenftige Schemaversion (v99) wird kontrolliert abgelehnt
	var future_db_path := "user://test_echoes_future_v99.db"
	_remove_file_if_exists(future_db_path)
	var f_db: Object = ClassDB.instantiate(&"SQLite")
	f_db.path = future_db_path
	f_db.open_db()
	f_db.query("CREATE TABLE schema_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);")
	f_db.query("INSERT INTO schema_meta VALUES ('schema_version', '99');")
	f_db.close_db()

	var future_service := SqlitePersistenceService.new(future_db_path)
	var future_load := future_service.load_universe("univ_any", defs)
	t.assert_true(not future_load.ok, "Unsupported future SQLite schema v99 is cleanly rejected")
	_remove_file_if_exists(future_db_path)


static func _remove_file_if_exists(user_path: String) -> void:
	var global_path := ProjectSettings.globalize_path(user_path)
	if FileAccess.file_exists(global_path):
		DirAccess.remove_absolute(global_path)
