class_name SqlitePersistenceService
extends RefCounted

## Lokaler SQLite-Persistenzdienst auf Basis von godot-sqlite (v4.9, GDExtension, MIT).
## Speichert und laedt vollstaendige Universumszustaende (Schema v4) inkl. Multi-Slot-Verwaltung
## transaktionssicher. Keine stillschweigende Ruecksetzung bei Ladefehlern.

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
	var ok: bool = db.query_with_bindings(
		"""INSERT OR REPLACE INTO universes (
			universe_id, schema_version, slot_label, name_key, seed, sim_time, tick_count,
			time_scale, is_paused, active_perspective, selected_instance_id,
			onboarding_dismissed, onboarding_steps_json, unlocked_activities_json,
			marked_instances_json, expanded_sectors, intro_completed, updated_at
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);""",
		[
			state.universe_id,
			UniverseState.CURRENT_SCHEMA_VERSION,
			state.slot_label,
			state.name_key,
			state.seed,
			state.sim_time,
			state.tick_count,
			state.time_scale,
			1 if state.is_paused else 0,
			state.active_perspective,
			state.selected_instance_id,
			1 if state.onboarding_dismissed else 0,
			JSON.stringify(state.onboarding_steps),
			JSON.stringify(state.unlocked_activities),
			JSON.stringify(state.marked_instances),
			state.expanded_sectors,
			1 if state.intro_completed else 0,
			now_iso,
		]
	)
	if not ok:
		var err := "Failed to write universe row: %s" % String(db.error_message)
		db.query("ROLLBACK;")
		db.close_db()
		return {"ok": false, "errors": [err]}

	for table_name in ["manifestations", "relationships", "energy_flows", "insights", "experiments", "research_questions", "history_events"]:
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
				universe_id, insight_id, category, knowledge_stage, unlocked_at_sim_time,
				trigger_event_id, trigger_instance_id, trigger_summary_key
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?);""",
			[
				state.universe_id,
				String(ins["insight_id"]),
				String(ins.get("category", "resonance")),
				String(ins.get("knowledge_stage", "understood")),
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

	for exp in state.experiments:
		ok = db.query_with_bindings(
			"""INSERT INTO experiments (
				universe_id, experiment_id, subject_id, partner_id, hypothesis_key,
				target_freq, before_json, after_json, outcome, created_at_sim_time,
				completed_at_sim_time, start_tick, trigger_event_id
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);""",
			[
				state.universe_id,
				String(exp.get("experiment_id", "")),
				String(exp.get("subject_id", "")),
				String(exp.get("partner_id", "")),
				String(exp.get("hypothesis_key", "")),
				float(exp.get("target_freq", 0.7)),
				JSON.stringify(exp.get("before_snapshot", {})),
				JSON.stringify(exp.get("after_snapshot", {})),
				String(exp.get("outcome", "running")),
				float(exp.get("created_at_sim_time", 0.0)),
				float(exp.get("completed_at_sim_time", -1.0)),
				int(exp.get("start_tick", 0)),
				String(exp.get("trigger_event_id", "")),
			]
		)
		if not ok:
			var err := "Failed to write experiment: %s" % String(db.error_message)
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	for q_key in state.research_questions.keys():
		var q: Dictionary = state.research_questions[q_key]
		ok = db.query_with_bindings(
			"""INSERT INTO research_questions (
				universe_id, question_id, status, completed_at_sim_time, related_instance_id
			) VALUES (?, ?, ?, ?, ?);""",
			[
				state.universe_id,
				String(q.get("question_id", q_key)),
				String(q.get("status", "active")),
				float(q.get("completed_at_sim_time", -1.0)),
				String(q.get("related_instance_id", "")),
			]
		)
		if not ok:
			var err := "Failed to write research_question: %s" % String(db.error_message)
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	for ev in state.history:
		var payload_str := JSON.stringify(ev.get("payload", {}))
		ok = db.query_with_bindings(
			"""INSERT INTO history_events (
				event_id, universe_id, instance_id, sim_time, event_type, summary_key,
				payload_json, origin, category, caused_by_event_id, bookmarked
			) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?);""",
			[
				String(ev["event_id"]),
				state.universe_id,
				String(ev["instance_id"]),
				float(ev["sim_time"]),
				String(ev["event_type"]),
				String(ev["summary_key"]),
				payload_str,
				String(ev.get("origin", EventChronicleSystem.get_origin_for_event_type(String(ev["event_type"])))),
				String(ev.get("category", EventChronicleSystem.get_category_for_event_type(String(ev["event_type"])))),
				String(ev.get("caused_by_event_id", "")),
				1 if bool(ev.get("bookmarked", false)) else 0,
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


## Listet alle gespeicherten Spielstaende inkl. Metadaten fuer das Multi-Slot-Spielstandmenue auf.
func list_saved_universes() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var open_res := _open_db()
	if not open_res.ok:
		return out
	var db: Object = open_res.db
	var sql := """
		SELECT u.universe_id, u.slot_label, u.seed, u.sim_time, u.tick_count, u.updated_at,
			(SELECT COUNT(*) FROM manifestations m WHERE m.universe_id = u.universe_id) AS phenomena_count,
			(SELECT COUNT(*) FROM insights i WHERE i.universe_id = u.universe_id) AS insights_count,
			(SELECT COUNT(*) FROM relationships r WHERE r.universe_id = u.universe_id) AS resonances_count
		FROM universes u
		ORDER BY u.updated_at DESC, u.universe_id ASC;
	"""
	if db.query(sql):
		for row in db.query_result:
			out.append({
				"universe_id": String(row.get("universe_id", "")),
				"slot_label": String(row.get("slot_label", "")),
				"seed": int(row.get("seed", 0)),
				"sim_time": float(row.get("sim_time", 0.0)),
				"tick_count": int(row.get("tick_count", 0)),
				"updated_at": String(row.get("updated_at", "")),
				"phenomena_count": int(row.get("phenomena_count", 0)),
				"insights_count": int(row.get("insights_count", 0)),
				"resonances_count": int(row.get("resonances_count", 0)),
			})
	db.close_db()
	return out


func delete_universe(universe_id: String) -> Dictionary:
	if universe_id.strip_edges() == "":
		return {"ok": false, "errors": ["Empty universe_id."]}
	var open_res := _open_db()
	if not open_res.ok:
		return {"ok": false, "errors": [open_res.error]}
	var db: Object = open_res.db
	if not db.query("BEGIN TRANSACTION;"):
		db.close_db()
		return {"ok": false, "errors": ["Failed to begin delete transaction."]}

	for table_name in ["manifestations", "relationships", "energy_flows", "insights", "experiments", "research_questions", "history_events", "universes"]:
		if not db.query_with_bindings("DELETE FROM %s WHERE universe_id = ?;" % table_name, [universe_id]):
			var err := "Failed to delete from %s: %s" % [table_name, String(db.error_message)]
			db.query("ROLLBACK;")
			db.close_db()
			return {"ok": false, "errors": [err]}

	if not db.query("COMMIT;"):
		db.query("ROLLBACK;")
		db.close_db()
		return {"ok": false, "errors": ["Failed to commit delete transaction."]}
	db.close_db()
	return {"ok": true, "errors": []}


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
	state.slot_label = String(u.get("slot_label", ""))
	state.name_key = String(u.get("name_key", "APP_TITLE"))
	state.seed = int(u.get("seed", 0))
	state.sim_time = float(u.get("sim_time", 0.0))
	state.tick_count = int(u.get("tick_count", 0))
	state.time_scale = float(u.get("time_scale", 1.0))
	state.is_paused = int(u.get("is_paused", 0)) != 0
	state.active_perspective = String(u.get("active_perspective", "cosmic_diorama"))
	state.selected_instance_id = String(u.get("selected_instance_id", ""))
	state.onboarding_dismissed = int(u.get("onboarding_dismissed", 0)) != 0
	state.expanded_sectors = int(u.get("expanded_sectors", 0))
	state.intro_completed = int(u.get("intro_completed", 0)) != 0

	var parsed_steps: Variant = JSON.parse_string(String(u.get("onboarding_steps_json", "[]")))
	if typeof(parsed_steps) == TYPE_ARRAY:
		for step_v in parsed_steps:
			state.mark_onboarding_step(String(step_v))

	var parsed_acts: Variant = JSON.parse_string(String(u.get("unlocked_activities_json", "[\"observe\",\"investigate\"]")))
	if typeof(parsed_acts) == TYPE_ARRAY:
		state.unlocked_activities.clear()
		for act_v in parsed_acts:
			var a_str := String(act_v)
			if a_str != "" and not state.unlocked_activities.has(a_str):
				state.unlocked_activities.append(a_str)

	var parsed_marks: Variant = JSON.parse_string(String(u.get("marked_instances_json", "[]")))
	if typeof(parsed_marks) == TYPE_ARRAY:
		for mk_v in parsed_marks:
			var m_str := String(mk_v)
			if m_str != "" and not state.marked_instances.has(m_str):
				state.marked_instances.append(m_str)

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
			var def_e := InsightSystem.get_definition(ins_id)
			state.insights[ins_id] = {
				"insight_id": ins_id,
				"category": String(row.get("category", def_e.get("category", "resonance"))),
				"knowledge_stage": String(row.get("knowledge_stage", def_e.get("default_stage", "understood"))),
				"unlocked_at_sim_time": float(row.get("unlocked_at_sim_time", 0.0)),
				"trigger_event_id": String(row.get("trigger_event_id", "")),
				"trigger_instance_id": String(row.get("trigger_instance_id", "")),
				"trigger_summary_key": String(row.get("trigger_summary_key", "")),
			}

	if db.query_with_bindings("SELECT * FROM experiments WHERE universe_id = ? ORDER BY created_at_sim_time ASC;", [universe_id]):
		for row in db.query_result:
			var b_parsed: Variant = JSON.parse_string(String(row.get("before_json", "{}")))
			var a_parsed: Variant = JSON.parse_string(String(row.get("after_json", "{}")))
			state.experiments.append({
				"experiment_id": String(row.get("experiment_id", "")),
				"subject_id": String(row.get("subject_id", "")),
				"partner_id": String(row.get("partner_id", "")),
				"hypothesis_key": String(row.get("hypothesis_key", "")),
				"target_freq": float(row.get("target_freq", 0.7)),
				"before_snapshot": b_parsed if typeof(b_parsed) == TYPE_DICTIONARY else {},
				"after_snapshot": a_parsed if typeof(a_parsed) == TYPE_DICTIONARY else {},
				"outcome": String(row.get("outcome", "surprising")),
				"created_at_sim_time": float(row.get("created_at_sim_time", 0.0)),
				"completed_at_sim_time": float(row.get("completed_at_sim_time", -1.0)),
				"start_tick": int(row.get("start_tick", 0)),
				"trigger_event_id": String(row.get("trigger_event_id", "")),
			})

	if db.query_with_bindings("SELECT * FROM research_questions WHERE universe_id = ?;", [universe_id]):
		for row in db.query_result:
			var qid := String(row.get("question_id", ""))
			if qid != "":
				state.research_questions[qid] = {
					"question_id": qid,
					"status": String(row.get("status", "active")),
					"completed_at_sim_time": float(row.get("completed_at_sim_time", -1.0)),
					"related_instance_id": String(row.get("related_instance_id", "")),
				}

	if not db.query_with_bindings("SELECT * FROM history_events WHERE universe_id = ? ORDER BY event_id ASC;", [universe_id]):
		var err := "Query error reading history_events: %s" % String(db.error_message)
		db.close_db()
		return {"ok": false, "found": true, "state": null, "errors": [err]}

	for row in db.query_result:
		var parsed_payload: Variant = JSON.parse_string(String(row.get("payload_json", "{}")))
		var payload_dict: Dictionary = parsed_payload if typeof(parsed_payload) == TYPE_DICTIONARY else {}
		var ev_type := String(row.get("event_type", ""))
		state.history.append({
			"event_id": String(row.get("event_id", "")),
			"instance_id": String(row.get("instance_id", "")),
			"sim_time": float(row.get("sim_time", 0.0)),
			"event_type": ev_type,
			"summary_key": String(row.get("summary_key", "")),
			"payload": payload_dict,
			"origin": String(row.get("origin", EventChronicleSystem.get_origin_for_event_type(ev_type))),
			"category": String(row.get("category", EventChronicleSystem.get_category_for_event_type(ev_type))),
			"caused_by_event_id": String(row.get("caused_by_event_id", "")),
			"bookmarked": int(row.get("bookmarked", 0)) != 0,
		})

	state.sync_event_sequence_from_history()
	db.close_db()

	var val_res := SaveValidator.validate_universe_state(state, definitions)
	if not val_res.ok:
		return {"ok": false, "found": true, "state": null, "errors": val_res.errors}

	return {"ok": true, "found": true, "state": state, "errors": [], "migration": open_res.get("migration", {})}
