class_name SchemaMigrations
extends RefCounted

## Versioniertes SQLite-Datenbankschema (v4) und kontrolliertes Migrationssystem
## (v0 -> v1 -> v2 -> v3 -> v4). Schuetzt bestehende Spielstaende und lehnt
## inkompatible zukuenftige Schemata sauber ab.

const CURRENT_DB_VERSION := 4


static func ensure_schema_and_migrate(db: Object) -> Dictionary:
	var result := {"ok": false, "migrated_from": -1, "current_version": 0, "errors": []}

	if not db.query("CREATE TABLE IF NOT EXISTS schema_meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);"):
		result.errors.append("Failed to create schema_meta table: %s" % String(db.error_message))
		return result

	var existing_version := _read_schema_version(db)
	if existing_version == -2:
		result.errors.append("Corrupted schema_version value in schema_meta.")
		return result

	if existing_version > CURRENT_DB_VERSION:
		result.errors.append(
			"Incompatible newer database schema version %d (supported up to %d)." % [existing_version, CURRENT_DB_VERSION]
		)
		return result

	if existing_version == -1:
		if _has_table(db, "universes"):
			for step_fn in [_migrate_v0_to_v1, _migrate_v1_to_v2, _migrate_v2_to_v3, _migrate_v3_to_v4]:
				var m_res: Dictionary = step_fn.call(db)
				if not m_res.ok:
					result.errors.append_array(m_res.errors)
					return result
			result.ok = true
			result.migrated_from = 0
			result.current_version = CURRENT_DB_VERSION
			return result
		else:
			var create_res := _create_v4_schema(db)
			if not create_res.ok:
				result.errors.append_array(create_res.errors)
				return result
			result.ok = true
			result.migrated_from = -1
			result.current_version = CURRENT_DB_VERSION
			return result

	var original_version := existing_version
	if existing_version == 0:
		var m01 := _migrate_v0_to_v1(db)
		if not m01.ok:
			result.errors.append_array(m01.errors)
			return result
		existing_version = 1

	if existing_version == 1:
		var m12 := _migrate_v1_to_v2(db)
		if not m12.ok:
			result.errors.append_array(m12.errors)
			return result
		existing_version = 2

	if existing_version == 2:
		var m23 := _migrate_v2_to_v3(db)
		if not m23.ok:
			result.errors.append_array(m23.errors)
			return result
		existing_version = 3

	if existing_version == 3:
		var m34 := _migrate_v3_to_v4(db)
		if not m34.ok:
			result.errors.append_array(m34.errors)
			return result
		existing_version = 4

	var ensure_res := _create_v4_tables_only(db)
	if not ensure_res.ok:
		result.errors.append_array(ensure_res.errors)
		return result

	result.ok = true
	result.migrated_from = original_version
	result.current_version = CURRENT_DB_VERSION
	return result


static func _read_schema_version(db: Object) -> int:
	if not db.query("SELECT value FROM schema_meta WHERE key = 'schema_version';"):
		return -1
	var rows: Array = db.query_result
	if rows.is_empty():
		return -1
	var raw := String(rows[0].get("value", "")).strip_edges()
	if not raw.is_valid_int():
		return -2
	return raw.to_int()


static func _has_table(db: Object, table_name: String) -> bool:
	if not db.query_with_bindings(
		"SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?;",
		[table_name]
	):
		return false
	return not db.query_result.is_empty()


static func _has_column(db: Object, table_name: String, col_name: String) -> bool:
	if not db.query("PRAGMA table_info(%s);" % table_name):
		return false
	for row in db.query_result:
		if String(row.get("name", "")) == col_name:
			return true
	return false


static func _create_v4_schema(db: Object) -> Dictionary:
	var table_res := _create_v4_tables_only(db)
	if not table_res.ok:
		return table_res
	if not db.query_with_bindings(
		"INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', ?);",
		[str(CURRENT_DB_VERSION)]
	):
		return {"ok": false, "errors": ["Failed to record schema_version: %s" % String(db.error_message)]}
	return {"ok": true, "errors": []}


static func _create_v4_tables_only(db: Object) -> Dictionary:
	var statements := [
		"""CREATE TABLE IF NOT EXISTS universes (
			universe_id TEXT PRIMARY KEY,
			schema_version INTEGER NOT NULL,
			slot_label TEXT NOT NULL DEFAULT '',
			name_key TEXT NOT NULL,
			seed INTEGER NOT NULL,
			sim_time REAL NOT NULL,
			tick_count INTEGER NOT NULL,
			time_scale REAL NOT NULL,
			is_paused INTEGER NOT NULL,
			active_perspective TEXT NOT NULL,
			selected_instance_id TEXT NOT NULL,
			onboarding_dismissed INTEGER NOT NULL DEFAULT 0,
			onboarding_steps_json TEXT NOT NULL DEFAULT '[]',
			unlocked_activities_json TEXT NOT NULL DEFAULT '["observe","investigate"]',
			marked_instances_json TEXT NOT NULL DEFAULT '[]',
			expanded_sectors INTEGER NOT NULL DEFAULT 0,
			intro_completed INTEGER NOT NULL DEFAULT 0,
			updated_at TEXT NOT NULL
		);""",
		"""CREATE TABLE IF NOT EXISTS manifestations (
			instance_id TEXT NOT NULL,
			universe_id TEXT NOT NULL,
			definition_id TEXT NOT NULL,
			pos_x REAL NOT NULL,
			pos_y REAL NOT NULL,
			pos_z REAL NOT NULL,
			frequency_hz REAL NOT NULL,
			frequency_offset REAL NOT NULL DEFAULT 0.0,
			resonance REAL NOT NULL,
			stability REAL NOT NULL,
			intensity REAL NOT NULL,
			coherence REAL NOT NULL,
			energy_potential REAL NOT NULL,
			phase REAL NOT NULL,
			state_key TEXT NOT NULL,
			knowledge_status TEXT NOT NULL,
			updated_at_sim_time REAL NOT NULL,
			PRIMARY KEY (universe_id, instance_id)
		);""",
		"""CREATE TABLE IF NOT EXISTS relationships (
			relationship_id TEXT NOT NULL,
			universe_id TEXT NOT NULL,
			source_id TEXT NOT NULL,
			target_id TEXT NOT NULL,
			relation_type TEXT NOT NULL,
			strength REAL NOT NULL,
			harmony REAL NOT NULL DEFAULT 0.78,
			phase_sync REAL NOT NULL DEFAULT 0.75,
			weak_ticks INTEGER NOT NULL DEFAULT 0,
			pattern_state TEXT NOT NULL DEFAULT 'active',
			PRIMARY KEY (universe_id, relationship_id)
		);""",
		"""CREATE TABLE IF NOT EXISTS energy_flows (
			flow_id TEXT NOT NULL,
			universe_id TEXT NOT NULL,
			relationship_id TEXT NOT NULL,
			source_id TEXT NOT NULL,
			target_id TEXT NOT NULL,
			rate_per_sec REAL NOT NULL,
			total_transferred REAL NOT NULL,
			state TEXT NOT NULL,
			PRIMARY KEY (universe_id, flow_id)
		);""",
		"""CREATE TABLE IF NOT EXISTS insights (
			universe_id TEXT NOT NULL,
			insight_id TEXT NOT NULL,
			category TEXT NOT NULL DEFAULT 'resonance',
			knowledge_stage TEXT NOT NULL DEFAULT 'understood',
			unlocked_at_sim_time REAL NOT NULL,
			trigger_event_id TEXT NOT NULL,
			trigger_instance_id TEXT NOT NULL,
			trigger_summary_key TEXT NOT NULL,
			PRIMARY KEY (universe_id, insight_id)
		);""",
		"""CREATE TABLE IF NOT EXISTS experiments (
			universe_id TEXT NOT NULL,
			experiment_id TEXT NOT NULL,
			subject_id TEXT NOT NULL,
			partner_id TEXT NOT NULL,
			hypothesis_key TEXT NOT NULL,
			target_freq REAL NOT NULL,
			before_json TEXT NOT NULL,
			after_json TEXT NOT NULL,
			outcome TEXT NOT NULL,
			created_at_sim_time REAL NOT NULL,
			completed_at_sim_time REAL NOT NULL,
			start_tick INTEGER NOT NULL DEFAULT 0,
			trigger_event_id TEXT NOT NULL DEFAULT '',
			PRIMARY KEY (universe_id, experiment_id)
		);""",
		"""CREATE TABLE IF NOT EXISTS research_questions (
			universe_id TEXT NOT NULL,
			question_id TEXT NOT NULL,
			status TEXT NOT NULL,
			completed_at_sim_time REAL NOT NULL,
			related_instance_id TEXT NOT NULL,
			PRIMARY KEY (universe_id, question_id)
		);""",
		"""CREATE TABLE IF NOT EXISTS history_events (
			event_id TEXT NOT NULL,
			universe_id TEXT NOT NULL,
			instance_id TEXT NOT NULL,
			sim_time REAL NOT NULL,
			event_type TEXT NOT NULL,
			summary_key TEXT NOT NULL,
			payload_json TEXT NOT NULL,
			origin TEXT NOT NULL DEFAULT 'autonomous',
			category TEXT NOT NULL DEFAULT 'state',
			caused_by_event_id TEXT NOT NULL DEFAULT '',
			bookmarked INTEGER NOT NULL DEFAULT 0,
			PRIMARY KEY (universe_id, event_id)
		);""",
	]
	for sql in statements:
		if not db.query(sql):
			return {"ok": false, "errors": ["Schema DDL error: %s" % String(db.error_message)]}
	return {"ok": true, "errors": []}


static func _migrate_v0_to_v1(db: Object) -> Dictionary:
	if not db.query("BEGIN TRANSACTION;"):
		return {"ok": false, "errors": ["Failed to start migration v0->v1 transaction."]}

	var alter_statements: Array[String] = []
	if _has_table(db, "universes"):
		if not _has_column(db, "universes", "schema_version"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN schema_version INTEGER NOT NULL DEFAULT 1;")
		if not _has_column(db, "universes", "active_perspective"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN active_perspective TEXT NOT NULL DEFAULT 'cosmic_diorama';")
		if not _has_column(db, "universes", "selected_instance_id"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN selected_instance_id TEXT NOT NULL DEFAULT '';")
		if not _has_column(db, "universes", "updated_at"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN updated_at TEXT NOT NULL DEFAULT '';")

	if _has_table(db, "manifestations"):
		if not _has_column(db, "manifestations", "energy_potential"):
			alter_statements.append("ALTER TABLE manifestations ADD COLUMN energy_potential REAL NOT NULL DEFAULT 100.0;")
		if not _has_column(db, "manifestations", "knowledge_status"):
			alter_statements.append("ALTER TABLE manifestations ADD COLUMN knowledge_status TEXT NOT NULL DEFAULT 'KNOWLEDGE_OBSERVED';")
		if not _has_column(db, "manifestations", "updated_at_sim_time"):
			alter_statements.append("ALTER TABLE manifestations ADD COLUMN updated_at_sim_time REAL NOT NULL DEFAULT 0.0;")

	for sql in alter_statements:
		if not db.query(sql):
			db.query("ROLLBACK;")
			return {"ok": false, "errors": ["Migration v0->v1 failed: %s" % String(db.error_message)]}

	if not db.query("UPDATE universes SET schema_version = 1;") or not db.query("INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', '1');"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to finalize migration v0->v1."]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to commit migration v0->v1."]}
	return {"ok": true, "errors": []}


static func _migrate_v1_to_v2(db: Object) -> Dictionary:
	if not db.query("BEGIN TRANSACTION;"):
		return {"ok": false, "errors": ["Failed to start migration v1->v2 transaction."]}

	var alter_statements: Array[String] = []
	if _has_table(db, "manifestations") and not _has_column(db, "manifestations", "frequency_offset"):
		alter_statements.append("ALTER TABLE manifestations ADD COLUMN frequency_offset REAL NOT NULL DEFAULT 0.0;")

	if _has_table(db, "relationships"):
		if not _has_column(db, "relationships", "harmony"):
			alter_statements.append("ALTER TABLE relationships ADD COLUMN harmony REAL NOT NULL DEFAULT 0.78;")
		if not _has_column(db, "relationships", "phase_sync"):
			alter_statements.append("ALTER TABLE relationships ADD COLUMN phase_sync REAL NOT NULL DEFAULT 0.75;")
		if not _has_column(db, "relationships", "weak_ticks"):
			alter_statements.append("ALTER TABLE relationships ADD COLUMN weak_ticks INTEGER NOT NULL DEFAULT 0;")
		if not _has_column(db, "relationships", "pattern_state"):
			alter_statements.append("ALTER TABLE relationships ADD COLUMN pattern_state TEXT NOT NULL DEFAULT 'active';")

	for sql in alter_statements:
		if not db.query(sql):
			db.query("ROLLBACK;")
			return {"ok": false, "errors": ["Migration v1->v2 failed: %s" % String(db.error_message)]}

	var create_res := _create_v4_tables_only(db)
	if not create_res.ok:
		db.query("ROLLBACK;")
		return create_res

	if not db.query("UPDATE universes SET schema_version = 2;") or not db.query("INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', '2');"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to finalize migration v1->v2."]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to commit migration v1->v2."]}
	return {"ok": true, "errors": []}


static func _migrate_v2_to_v3(db: Object) -> Dictionary:
	if not db.query("BEGIN TRANSACTION;"):
		return {"ok": false, "errors": ["Failed to start migration v2->v3 transaction."]}

	var alter_statements: Array[String] = []
	if _has_table(db, "universes"):
		if not _has_column(db, "universes", "onboarding_dismissed"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN onboarding_dismissed INTEGER NOT NULL DEFAULT 0;")
		if not _has_column(db, "universes", "onboarding_steps_json"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN onboarding_steps_json TEXT NOT NULL DEFAULT '[]';")

	for sql in alter_statements:
		if not db.query(sql):
			db.query("ROLLBACK;")
			return {"ok": false, "errors": ["Migration v2->v3 failed: %s" % String(db.error_message)]}

	var create_res := _create_v4_tables_only(db)
	if not create_res.ok:
		db.query("ROLLBACK;")
		return create_res

	if not db.query("UPDATE universes SET schema_version = 3;") or not db.query("INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', '3');"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to finalize migration v2->v3."]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to commit migration v2->v3."]}
	return {"ok": true, "errors": []}


## Kontrollierte Migration von P1.1/P1.2-Schema v3 auf P1.3-Schema v4
## (Multi-Slot-Metadaten, Freischaltungen, Experimente, Forschungsfragen & Chronik-Felder).
static func _migrate_v3_to_v4(db: Object) -> Dictionary:
	if not db.query("BEGIN TRANSACTION;"):
		return {"ok": false, "errors": ["Failed to start migration v3->v4 transaction."]}

	var alter_statements: Array[String] = []
	if _has_table(db, "universes"):
		if not _has_column(db, "universes", "slot_label"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN slot_label TEXT NOT NULL DEFAULT '';")
		if not _has_column(db, "universes", "unlocked_activities_json"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN unlocked_activities_json TEXT NOT NULL DEFAULT '[\"observe\",\"investigate\"]';")
		if not _has_column(db, "universes", "marked_instances_json"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN marked_instances_json TEXT NOT NULL DEFAULT '[]';")
		if not _has_column(db, "universes", "expanded_sectors"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN expanded_sectors INTEGER NOT NULL DEFAULT 0;")
		if not _has_column(db, "universes", "intro_completed"):
			alter_statements.append("ALTER TABLE universes ADD COLUMN intro_completed INTEGER NOT NULL DEFAULT 0;")

	if _has_table(db, "insights"):
		if not _has_column(db, "insights", "category"):
			alter_statements.append("ALTER TABLE insights ADD COLUMN category TEXT NOT NULL DEFAULT 'resonance';")
		if not _has_column(db, "insights", "knowledge_stage"):
			alter_statements.append("ALTER TABLE insights ADD COLUMN knowledge_stage TEXT NOT NULL DEFAULT 'understood';")

	if _has_table(db, "history_events"):
		if not _has_column(db, "history_events", "origin"):
			alter_statements.append("ALTER TABLE history_events ADD COLUMN origin TEXT NOT NULL DEFAULT 'autonomous';")
		if not _has_column(db, "history_events", "category"):
			alter_statements.append("ALTER TABLE history_events ADD COLUMN category TEXT NOT NULL DEFAULT 'state';")
		if not _has_column(db, "history_events", "caused_by_event_id"):
			alter_statements.append("ALTER TABLE history_events ADD COLUMN caused_by_event_id TEXT NOT NULL DEFAULT '';")
		if not _has_column(db, "history_events", "bookmarked"):
			alter_statements.append("ALTER TABLE history_events ADD COLUMN bookmarked INTEGER NOT NULL DEFAULT 0;")

	for sql in alter_statements:
		if not db.query(sql):
			db.query("ROLLBACK;")
			return {"ok": false, "errors": ["Migration v3->v4 failed: %s" % String(db.error_message)]}

	# Bestehende Single-Slot-Tabellen auf Multi-Slot-Verbundschluessel (universe_id, id) umstellen
	var rebuild_steps := [
		"""CREATE TABLE IF NOT EXISTS manifestations_v4 (
			instance_id TEXT NOT NULL, universe_id TEXT NOT NULL, definition_id TEXT NOT NULL,
			pos_x REAL NOT NULL, pos_y REAL NOT NULL, pos_z REAL NOT NULL,
			frequency_hz REAL NOT NULL, frequency_offset REAL NOT NULL DEFAULT 0.0,
			resonance REAL NOT NULL, stability REAL NOT NULL, intensity REAL NOT NULL,
			coherence REAL NOT NULL, energy_potential REAL NOT NULL, phase REAL NOT NULL,
			state_key TEXT NOT NULL, knowledge_status TEXT NOT NULL, updated_at_sim_time REAL NOT NULL,
			PRIMARY KEY (universe_id, instance_id)
		);""",
		"INSERT OR REPLACE INTO manifestations_v4 SELECT instance_id, universe_id, definition_id, pos_x, pos_y, pos_z, frequency_hz, frequency_offset, resonance, stability, intensity, coherence, energy_potential, phase, state_key, knowledge_status, updated_at_sim_time FROM manifestations;",
		"DROP TABLE manifestations;",
		"ALTER TABLE manifestations_v4 RENAME TO manifestations;",
		"""CREATE TABLE IF NOT EXISTS relationships_v4 (
			relationship_id TEXT NOT NULL, universe_id TEXT NOT NULL, source_id TEXT NOT NULL,
			target_id TEXT NOT NULL, relation_type TEXT NOT NULL, strength REAL NOT NULL,
			harmony REAL NOT NULL DEFAULT 0.78, phase_sync REAL NOT NULL DEFAULT 0.75,
			weak_ticks INTEGER NOT NULL DEFAULT 0, pattern_state TEXT NOT NULL DEFAULT 'active',
			PRIMARY KEY (universe_id, relationship_id)
		);""",
		"INSERT OR REPLACE INTO relationships_v4 SELECT relationship_id, universe_id, source_id, target_id, relation_type, strength, harmony, phase_sync, weak_ticks, pattern_state FROM relationships;",
		"DROP TABLE relationships;",
		"ALTER TABLE relationships_v4 RENAME TO relationships;",
		"""CREATE TABLE IF NOT EXISTS energy_flows_v4 (
			flow_id TEXT NOT NULL, universe_id TEXT NOT NULL, relationship_id TEXT NOT NULL,
			source_id TEXT NOT NULL, target_id TEXT NOT NULL, rate_per_sec REAL NOT NULL,
			total_transferred REAL NOT NULL, state TEXT NOT NULL,
			PRIMARY KEY (universe_id, flow_id)
		);""",
		"INSERT OR REPLACE INTO energy_flows_v4 SELECT flow_id, universe_id, relationship_id, source_id, target_id, rate_per_sec, total_transferred, state FROM energy_flows;",
		"DROP TABLE energy_flows;",
		"ALTER TABLE energy_flows_v4 RENAME TO energy_flows;",
		"""CREATE TABLE IF NOT EXISTS history_events_v4 (
			event_id TEXT NOT NULL, universe_id TEXT NOT NULL, instance_id TEXT NOT NULL,
			sim_time REAL NOT NULL, event_type TEXT NOT NULL, summary_key TEXT NOT NULL,
			payload_json TEXT NOT NULL, origin TEXT NOT NULL DEFAULT 'autonomous',
			category TEXT NOT NULL DEFAULT 'state', caused_by_event_id TEXT NOT NULL DEFAULT '',
			bookmarked INTEGER NOT NULL DEFAULT 0,
			PRIMARY KEY (universe_id, event_id)
		);""",
		"INSERT OR REPLACE INTO history_events_v4 SELECT event_id, universe_id, instance_id, sim_time, event_type, summary_key, payload_json, origin, category, caused_by_event_id, bookmarked FROM history_events;",
		"DROP TABLE history_events;",
		"ALTER TABLE history_events_v4 RENAME TO history_events;",
	]
	if _has_table(db, "manifestations") and _has_table(db, "relationships") and _has_table(db, "energy_flows") and _has_table(db, "history_events"):
		for rsql in rebuild_steps:
			if not db.query(rsql):
				db.query("ROLLBACK;")
				return {"ok": false, "errors": ["Migration v3->v4 composite PK rebuild failed: %s" % String(db.error_message)]}

	var create_res := _create_v4_tables_only(db)
	if not create_res.ok:
		db.query("ROLLBACK;")
		return create_res

	if not db.query("UPDATE universes SET schema_version = 4;") or not db.query_with_bindings(
		"INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', ?);",
		[str(CURRENT_DB_VERSION)]
	):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to set migrated schema_version 4."]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to commit migration v3->v4."]}

	return {"ok": true, "errors": []}
