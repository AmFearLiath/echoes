class_name SqlitePersistenceService
extends RefCounted

## Lokaler SQLite-Persistenzdienst auf Basis von godot-sqlite (v4.9, GDExtension, MIT).
## Speichert und laedt vollstaendige Universumszustaende (Schema v2) transaktionssicher.
## Keine stillschweigende Ruecksetzung bei Ladefehlern.

const DEFAULT_DB_PATH := "user://echoes_saves.db"

var db_path: String = DEFAULT_DB_PATH


func _init(p_db_path: String = DEFAULT_DB_PATH) -> void:
	db_path = p_db_path


static func is_sqlite_available() -> bool:
	return ClassDB.class_exists(&"SQLite")


func _open_db() -> Dictionary:
	if not is_sqlite_available():
		return {
			"ok": false,
			"db": null,
			"error": "GDExtension class 'SQLite' (godot-sqlite v4.9) is not loaded. Run tools/install_godot_sqlite.ps1 to install binaries into addons/godot-sqlite/bin/."
		}

	var db: Object = ClassDB.instantiate(&"SQLite")
	db.path = db_path
	db.verbosity_level = 0
	if not db.open_db():
		return {"ok": false, "db": null, "error": "Failed to open SQLite database at %s." % db_path}

	var schema_res := SchemaMigrations.ensure_schema_and_migrate(db)
	if not schema_res.ok:
		db.close_db()
		return {"ok": false, "db": null, "error": "; ".join(schema_res.errors)}

	return {"ok": true, "db": db, "error": "", "migration": schema_res}


func save_universe(state: UniverseState, definitions: DefinitionRepository) -> Dictionary:
	var val_res := SaveValidator.validate_universe_state(state, definitions)
	if not val_res.ok:
		return {"ok": false, "errors": val_res.errors}

	var open_res := _open_db()
	if not open_res.ok:
		return {"ok": false, "errors": [open_res.error]}

	var db: Object = open_res.db
	if not db.query("BEGIN TRANSACTION;"):
		db.close_db()
		return {"ok": false, "errors": ["Failed to begin SQLite transaction."]}

	var now_iso := Time.get_datetime_string_from_system(true)
	var onboarding_steps_str := JSON.stringify(state.onboarding_steps)
	var ok: bool = db.query_with_bindings(
		"""INSERT OR REPLACE INTO universes (
			universe_id, schema_version, name_key, seed, sim_time, tick_count,
			time_scale, is_paused, active_perspective, selected_instance_id,
			onboarding_dismissed, onboarding_steps_json, updated_at
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);""",
		[
			state.universe_id,
			UniverseState.CURRENT_SCHEMA_VERSION,
			state.name_key,
			state.seed,
			state.sim_time,
			state.tick_count,
			state.time_scale,
			1 if state.is_paused else 0,
			state.active_perspective,
			state.selected_instance_id,
			1 if state.onboarding_dismissed else 0,
			onboarding_steps_str,
			now_iso,
		]
	)
	if not ok:
		var err := "Failed to write universe row: %s" % String(db.error_message)
		db.query("ROLLBACK;")
		db.close_db()
		return {"ok": false, "errors": [err]}

	for table_name in ["manifestations", "relationships", "energy_flows", "insights", "history_events"]:
		if not db.query_with_bindings("DELETE FROM %s WHERE universe_id = ?;" % table_name, [state.universe_id]):
			var err := "Failed to clear %s: %s" % [table_name, String(db.error_message)]
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	for id in state.get_sorted_instance_ids():
		var inst: ManifestationInstance = state.instances[id]
		ok = db.query_with_bindings(
			"""INSERT INTO manifestations (
				instance_id, universe_id, definition_id, pos_x, pos_y, pos_z,
				frequency_hz, frequency_offset, resonance, stability, intensity, coherence,
				energy_potential, phase, state_key, knowledge_status, updated_at_sim_time
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);""",
			[
				inst.instance_id,
				state.universe_id,
				inst.definition_id,
				inst.position.x,
				inst.position.y,
				inst.position.z,
				inst.frequency_hz,
				inst.frequency_offset,
				inst.resonance,
				inst.stability,
				inst.intensity,
				inst.coherence,
				inst.energy_potential,
				inst.phase,
				inst.state_key,
				inst.knowledge_status,
				inst.updated_at_sim_time,
			]
		)
		if not ok:
			var err := "Failed to write manifestation '%s': %s" % [inst.instance_id, String(db.error_message)]
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	for rel in state.relationships:
		ok = db.query_with_bindings(
			"""INSERT INTO relationships (
				relationship_id, universe_id, source_id, target_id, relation_type,
				strength, harmony, phase_sync, weak_ticks, pattern_state
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?);""",
			[
				String(rel["relationship_id"]),
				state.universe_id,
				String(rel["source_id"]),
				String(rel["target_id"]),
				String(rel["relation_type"]),
				float(rel.get("strength", 0.5)),
				float(rel.get("harmony", 0.78)),
				float(rel.get("phase_sync", 0.75)),
				int(rel.get("weak_ticks", 0)),
				String(rel.get("pattern_state", "active")),
			]
		)
		if not ok:
			var err := "Failed to write relationship: %s" % String(db.error_message)
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	for flow in state.energy_flows:
		ok = db.query_with_bindings(
			"""INSERT INTO energy_flows (
				flow_id, universe_id, relationship_id, source_id, target_id,
				rate_per_sec, total_transferred, state
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?);""",
			[
				String(flow["flow_id"]),
				state.universe_id,
				String(flow["relationship_id"]),
				String(flow["source_id"]),
				String(flow["target_id"]),
				float(flow.get("rate_per_sec", 0.0)),
				float(flow.get("total_transferred", 0.0)),
				String(flow.get("state", "dormant")),
			]
		)
		if not ok:
			var err := "Failed to write energy_flow: %s" % String(db.error_message)
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	for ins in state.get_sorted_insights():
		ok = db.query_with_bindings(
			"""INSERT INTO insights (
				universe_id, insight_id, unlocked_at_sim_time, trigger_event_id,
				trigger_instance_id, trigger_summary_key
			) VALUES (?, ?, ?, ?, ?, ?);""",
			[
				state.universe_id,
				String(ins["insight_id"]),
				float(ins.get("unlocked_at_sim_time", 0.0)),
				String(ins.get("trigger_event_id", "")),
				String(ins.get("trigger_instance_id", "")),
				String(ins.get("trigger_summary_key", "")),
			]
		)
		if not ok:
			var err := "Failed to write insight: %s" % String(db.error_message)
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	for ev in state.history:
		var payload_str := JSON.stringify(ev.get("payload", {}))
		ok = db.query_with_bindings(
			"""INSERT INTO history_events (
				event_id, universe_id, instance_id, sim_time, event_type, summary_key, payload_json
			) VALUES (?, ?, ?, ?, ?, ?, ?);""",
			[
				String(ev["event_id"]),
				state.universe_id,
				String(ev["instance_id"]),
				float(ev["sim_time"]),
				String(ev["event_type"]),
				String(ev["summary_key"]),
				payload_str,
			]
		)
		if not ok:
			var err := "Failed to write history event: %s" % String(db.error_message)
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	if not db.query("COMMIT;"):
		var err := "Failed to commit save transaction: %s" % String(db.error_message)
		db.query("ROLLBACK;")
		db.close_db()
		return {"ok": false, "errors": [err]}

	db.close_db()
	return {"ok": true, "errors": [], "saved_at": now_iso}


func has_saved_universe(universe_id: String = "univ_echoes_p0_001") -> bool:
	var open_res := _open_db()
	if not open_res.ok:
		return false
	var db: Object = open_res.db
	var exists := false
	if db.query_with_bindings("SELECT universe_id FROM universes WHERE universe_id = ? LIMIT 1;", [universe_id]):
		exists = not db.query_result.is_empty()
	db.close_db()
	return exists


func load_universe(universe_id: String, definitions: DefinitionRepository) -> Dictionary:
	var open_res := _open_db()
	if not open_res.ok:
		return {"ok": false, "found": false, "state": null, "errors": [open_res.error]}

	var db: Object = open_res.db
	if not db.query_with_bindings("SELECT * FROM universes WHERE universe_id = ? LIMIT 1;", [universe_id]):
		var err := "Query error reading universe: %s" % String(db.error_message)
		db.close_db()
		return {"ok": false, "found": false, "state": null, "errors": [err]}

	var u_rows: Array = db.query_result
	if u_rows.is_empty():
		db.close_db()
		return {"ok": false, "found": false, "state": null, "errors": ["No saved universe found for id '%s'." % universe_id]}

	var u: Dictionary = u_rows[0]
	var state := UniverseState.new()
	state.universe_id = String(u.get("universe_id", ""))
	state.schema_version = int(u.get("schema_version", UniverseState.CURRENT_SCHEMA_VERSION))
	state.name_key = String(u.get("name_key", "APP_TITLE"))
	state.seed = int(u.get("seed", 0))
	state.sim_time = float(u.get("sim_time", 0.0))
	state.tick_count = int(u.get("tick_count", 0))
	state.time_scale = float(u.get("time_scale", 1.0))
	state.is_paused = int(u.get("is_paused", 0)) != 0
	state.active_perspective = String(u.get("active_perspective", "cosmic_diorama"))
	state.selected_instance_id = String(u.get("selected_instance_id", ""))
	state.onboarding_dismissed = int(u.get("onboarding_dismissed", 0)) != 0
	var parsed_steps: Variant = JSON.parse_string(String(u.get("onboarding_steps_json", "[]")))
	if typeof(parsed_steps) == TYPE_ARRAY:
		for step_v in parsed_steps:
			state.mark_onboarding_step(String(step_v))

	if not db.query_with_bindings("SELECT * FROM manifestations WHERE universe_id = ? ORDER BY instance_id ASC;", [universe_id]):
		var err := "Query error reading manifestations: %s" % String(db.error_message)
		db.close_db()
		return {"ok": false, "found": true, "state": null, "errors": [err]}

	for row in db.query_result:
		var inst := ManifestationInstance.from_dict(row)
		state.add_instance(inst)

	if not db.query_with_bindings("SELECT * FROM relationships WHERE universe_id = ? ORDER BY relationship_id ASC;", [universe_id]):
		var err := "Query error reading relationships: %s" % String(db.error_message)
		db.close_db()
		return {"ok": false, "found": true, "state": null, "errors": [err]}

	for row in db.query_result:
		state.add_relationship(
			String(row.get("relationship_id", "")),
			String(row.get("source_id", "")),
			String(row.get("target_id", "")),
			String(row.get("relation_type", "")),
			float(row.get("strength", 0.5)),
			float(row.get("harmony", 0.78)),
			float(row.get("phase_sync", 0.75)),
			String(row.get("pattern_state", "active")),
			int(row.get("weak_ticks", 0))
		)

	if not db.query_with_bindings("SELECT * FROM energy_flows WHERE universe_id = ? ORDER BY flow_id ASC;", [universe_id]):
		var err := "Query error reading energy_flows: %s" % String(db.error_message)
		db.close_db()
		return {"ok": false, "found": true, "state": null, "errors": [err]}

	for row in db.query_result:
		var flow := {
			"flow_id": String(row.get("flow_id", "")),
			"relationship_id": String(row.get("relationship_id", "")),
			"source_id": String(row.get("source_id", "")),
			"target_id": String(row.get("target_id", "")),
			"rate_per_sec": float(row.get("rate_per_sec", 0.0)),
			"last_transferred": 0.0,
			"total_transferred": float(row.get("total_transferred", 0.0)),
			"state": String(row.get("state", "dormant")),
		}
		state.energy_flows.append(flow)
		var src_inst := state.get_instance(flow["source_id"])
		var dst_inst := state.get_instance(flow["target_id"])
		if src_inst != null and dst_inst != null and flow["state"] == "active":
			src_inst.net_energy_flow_rate -= float(flow["rate_per_sec"])
			dst_inst.net_energy_flow_rate += float(flow["rate_per_sec"])

	if not db.query_with_bindings("SELECT * FROM insights WHERE universe_id = ? ORDER BY unlocked_at_sim_time ASC;", [universe_id]):
		var err := "Query error reading insights: %s" % String(db.error_message)
		db.close_db()
		return {"ok": false, "found": true, "state": null, "errors": [err]}

	for row in db.query_result:
		var ins_id := String(row.get("insight_id", ""))
		if ins_id != "":
			state.insights[ins_id] = {
				"insight_id": ins_id,
				"unlocked_at_sim_time": float(row.get("unlocked_at_sim_time", 0.0)),
				"trigger_event_id": String(row.get("trigger_event_id", "")),
				"trigger_instance_id": String(row.get("trigger_instance_id", "")),
				"trigger_summary_key": String(row.get("trigger_summary_key", "")),
			}

	if not db.query_with_bindings("SELECT * FROM history_events WHERE universe_id = ? ORDER BY event_id ASC;", [universe_id]):
		var err := "Query error reading history_events: %s" % String(db.error_message)
		db.close_db()
		return {"ok": false, "found": true, "state": null, "errors": [err]}

	for row in db.query_result:
		var parsed_payload: Variant = JSON.parse_string(String(row.get("payload_json", "{}")))
		var payload_dict: Dictionary = parsed_payload if typeof(parsed_payload) == TYPE_DICTIONARY else {}
		state.history.append({
			"event_id": String(row.get("event_id", "")),
			"instance_id": String(row.get("instance_id", "")),
			"sim_time": float(row.get("sim_time", 0.0)),
			"event_type": String(row.get("event_type", "")),
			"summary_key": String(row.get("summary_key", "")),
			"payload": payload_dict,
		})

	state.sync_event_sequence_from_history()
	db.close_db()

	var val_res := SaveValidator.validate_universe_state(state, definitions)
	if not val_res.ok:
		return {"ok": false, "found": true, "state": null, "errors": val_res.errors}

	return {"ok": true, "found": true, "state": state, "errors": [], "migration": open_res.get("migration", {})}
