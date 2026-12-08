class_name SchemaMigrations
extends RefCounted

## Versioniertes SQLite-Datenbankschema (v3) und kontrolliertes Migrationssystem (v0 -> v1 -> v2 -> v3).
## Schuetzt bestehende Spielstaende und lehnt inkompatible zukuenftige Schemata sauber ab.

const CURRENT_DB_VERSION := 3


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
			# Legacy-v0-Datenbank schrittweise auf v1, v2 und v3 migrieren.
			var m01 := _migrate_v0_to_v1(db)
			if not m01.ok:
				result.errors.append_array(m01.errors)
				return result
			var m12 := _migrate_v1_to_v2(db)
			if not m12.ok:
				result.errors.append_array(m12.errors)
				return result
			var m23 := _migrate_v2_to_v3(db)
			if not m23.ok:
				result.errors.append_array(m23.errors)
				return result
			result.ok = true
			result.migrated_from = 0
			result.current_version = CURRENT_DB_VERSION
			return result
		else:
			var create_res := _create_v3_schema(db)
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

	var ensure_res := _create_v3_tables_only(db)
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


static func _create_v3_schema(db: Object) -> Dictionary:
	var table_res := _create_v3_tables_only(db)
	if not table_res.ok:
		return table_res
	if not db.query_with_bindings(
		"INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', ?);",
		[str(CURRENT_DB_VERSION)]
	):
		return {"ok": false, "errors": ["Failed to record schema_version: %s" % String(db.error_message)]}
	return {"ok": true, "errors": []}


static func _create_v3_tables_only(db: Object) -> Dictionary:
	var statements := [
		"""CREATE TABLE IF NOT EXISTS universes (
			universe_id TEXT PRIMARY KEY,
			schema_version INTEGER NOT NULL,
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
			updated_at TEXT NOT NULL
		);""",
		"""CREATE TABLE IF NOT EXISTS manifestations (
			instance_id TEXT PRIMARY KEY,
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
			updated_at_sim_time REAL NOT NULL
		);""",
		"""CREATE TABLE IF NOT EXISTS relationships (
			relationship_id TEXT PRIMARY KEY,
			universe_id TEXT NOT NULL,
			source_id TEXT NOT NULL,
			target_id TEXT NOT NULL,
			relation_type TEXT NOT NULL,
			strength REAL NOT NULL,
			harmony REAL NOT NULL DEFAULT 0.78,
			phase_sync REAL NOT NULL DEFAULT 0.75,
			weak_ticks INTEGER NOT NULL DEFAULT 0,
			pattern_state TEXT NOT NULL DEFAULT 'active'
		);""",
		"""CREATE TABLE IF NOT EXISTS energy_flows (
			flow_id TEXT PRIMARY KEY,
			universe_id TEXT NOT NULL,
			relationship_id TEXT NOT NULL,
			source_id TEXT NOT NULL,
			target_id TEXT NOT NULL,
			rate_per_sec REAL NOT NULL,
			total_transferred REAL NOT NULL,
			state TEXT NOT NULL
		);""",
		"""CREATE TABLE IF NOT EXISTS insights (
			universe_id TEXT NOT NULL,
			insight_id TEXT NOT NULL,
			unlocked_at_sim_time REAL NOT NULL,
			trigger_event_id TEXT NOT NULL,
			trigger_instance_id TEXT NOT NULL,
			trigger_summary_key TEXT NOT NULL,
			PRIMARY KEY (universe_id, insight_id)
		);""",
		"""CREATE TABLE IF NOT EXISTS history_events (
			event_id TEXT PRIMARY KEY,
			universe_id TEXT NOT NULL,
			instance_id TEXT NOT NULL,
			sim_time REAL NOT NULL,
			event_type TEXT NOT NULL,
			summary_key TEXT NOT NULL,
			payload_json TEXT NOT NULL
		);""",
	]
	for sql in statements:
		if not db.query(sql):
			return {"ok": false, "errors": ["Schema DDL error: %s" % String(db.error_message)]}
	return {"ok": true, "errors": []}


## Kontrollierte Migration von v0-Altschema auf v1 innerhalb einer Transaktion.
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

	if not db.query("UPDATE universes SET schema_version = 1;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to update universe schema_version to 1."]}

	if not db.query_with_bindings(
		"INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', '1');",
		[]
	):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to set schema_version = 1."]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to commit migration v0->v1."]}

	return {"ok": true, "errors": []}


## Kontrollierte Migration von P0-Schema v1 auf P1-Schema v2 (frequency_offset, Beziehungen, energy_flows).
static func _migrate_v1_to_v2(db: Object) -> Dictionary:
	if not db.query("BEGIN TRANSACTION;"):
		return {"ok": false, "errors": ["Failed to start migration v1->v2 transaction."]}

	var alter_statements: Array[String] = []
	if _has_table(db, "manifestations"):
		if not _has_column(db, "manifestations", "frequency_offset"):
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

	var create_res := _create_v3_tables_only(db)
	if not create_res.ok:
		db.query("ROLLBACK;")
		return create_res

	if not db.query("UPDATE universes SET schema_version = 2;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to update universe schema_version to 2."]}

	if not db.query_with_bindings(
		"INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', '2');",
		[]
	):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to set migrated schema_version 2."]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to commit migration v1->v2."]}

	return {"ok": true, "errors": []}


## Kontrollierte Migration von P1-Schema v2 auf P1.1-Schema v3 (Erkenntnisse & Einstiegsorientierung).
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

	var create_res := _create_v3_tables_only(db)
	if not create_res.ok:
		db.query("ROLLBACK;")
		return create_res

	if not db.query("UPDATE universes SET schema_version = 3;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to update universe schema_version to 3."]}

	if not db.query_with_bindings(
		"INSERT OR REPLACE INTO schema_meta (key, value) VALUES ('schema_version', ?);",
		[str(CURRENT_DB_VERSION)]
	):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to set migrated schema_version 3."]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		return {"ok": false, "errors": ["Failed to commit migration v2->v3."]}

	return {"ok": true, "errors": []}
