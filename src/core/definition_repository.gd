class_name DefinitionRepository
extends RefCounted

## Laedt und validiert versionierte JSON-Definitionen fuer Manifestationen.
## Strenge Trennung zwischen Definition (Vorlage) und Instanz (konkretes Objekt).

const DEFAULT_DEFINITIONS_PATH := "res://data/definitions/manifestation_definitions.json"
const SUPPORTED_SCHEMA_VERSION := 1

var _definitions: Dictionary = {}
var _schema_version: int = 0
var _last_errors: Array[String] = []


func load_from_file(path: String = DEFAULT_DEFINITIONS_PATH) -> Dictionary:
	_last_errors.clear()
	if not FileAccess.file_exists(path):
		var err := "Definition file not found: %s" % path
		_last_errors.append(err)
		return {"ok": false, "errors": _last_errors.duplicate(), "definitions": {}}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		var err := "Unable to open definition file: %s" % path
		_last_errors.append(err)
		return {"ok": false, "errors": _last_errors.duplicate(), "definitions": {}}

	return load_from_json_string(file.get_as_text())


func load_from_json_string(raw_json: String) -> Dictionary:
	_last_errors.clear()
	var json := JSON.new()
	var parse_err := json.parse(raw_json)
	if parse_err != OK:
		_last_errors.append("JSON syntax error at line %d: %s" % [json.get_error_line(), json.get_error_message()])
		return {"ok": false, "errors": _last_errors.duplicate(), "definitions": {}}
	var parsed: Variant = json.data
	if typeof(parsed) != TYPE_DICTIONARY:
		_last_errors.append("Root JSON payload must be an object.")
		return {"ok": false, "errors": _last_errors.duplicate(), "definitions": {}}

	var root: Dictionary = parsed
	var validation := validate_payload(root)
	if not validation.ok:
		_last_errors = validation.errors
		return {"ok": false, "errors": _last_errors.duplicate(), "definitions": {}}

	_definitions.clear()
	_schema_version = int(root["schema_version"])
	for def_entry in root["definitions"]:
		var d: Dictionary = def_entry
		_definitions[String(d["id"])] = d.duplicate(true)

	return {"ok": true, "errors": [], "definitions": _definitions.duplicate(true)}


func validate_payload(root: Dictionary) -> Dictionary:
	var errors: Array[String] = []
	if not root.has("schema_version") or not _is_numeric(root["schema_version"]):
		errors.append("Missing or non-numeric 'schema_version'.")
	else:
		var version := int(root["schema_version"])
		if version < 1 or version > SUPPORTED_SCHEMA_VERSION:
			errors.append("Unsupported definition schema_version: %d (supported: 1..%d)." % [version, SUPPORTED_SCHEMA_VERSION])

	if not root.has("definitions") or typeof(root["definitions"]) != TYPE_ARRAY:
		errors.append("Missing or invalid 'definitions' array.")
		return {"ok": false, "errors": errors}

	var defs: Array = root["definitions"]
	if defs.is_empty():
		errors.append("'definitions' array must contain at least one definition.")

	var seen_ids: Dictionary = {}
	for i in range(defs.size()):
		var entry: Variant = defs[i]
		if typeof(entry) != TYPE_DICTIONARY:
			errors.append("Definition at index %d must be an object." % i)
			continue
		var d: Dictionary = entry
		_validate_single_definition(d, i, seen_ids, errors)

	return {"ok": errors.is_empty(), "errors": errors}


func _validate_single_definition(d: Dictionary, index: int, seen_ids: Dictionary, errors: Array[String]) -> void:
	var prefix := "definitions[%d]" % index
	for req_str in ["id", "name_key", "category_key", "description_key"]:
		if not d.has(req_str) or typeof(d[req_str]) != TYPE_STRING or String(d[req_str]).strip_edges() == "":
			errors.append("%s: missing or empty string field '%s'." % [prefix, req_str])

	if d.has("id") and typeof(d["id"]) == TYPE_STRING:
		var def_id := String(d["id"])
		if seen_ids.has(def_id):
			errors.append("%s: duplicate definition id '%s'." % [prefix, def_id])
		seen_ids[def_id] = true

	if not d.has("visual_profile") or typeof(d["visual_profile"]) != TYPE_DICTIONARY:
		errors.append("%s: missing object 'visual_profile'." % prefix)
	else:
		var vp: Dictionary = d["visual_profile"]
		if not vp.has("base_radius") or not _is_numeric(vp["base_radius"]) or float(vp["base_radius"]) <= 0.0:
			errors.append("%s.visual_profile: 'base_radius' must be > 0." % prefix)

	if not d.has("base_properties") or typeof(d["base_properties"]) != TYPE_DICTIONARY:
		errors.append("%s: missing object 'base_properties'." % prefix)
	else:
		var bp: Dictionary = d["base_properties"]
		if not bp.has("frequency_hz") or not _is_numeric(bp["frequency_hz"]) or float(bp["frequency_hz"]) <= 0.0:
			errors.append("%s.base_properties: 'frequency_hz' must be > 0." % prefix)
		for unit_field in ["resonance", "stability", "intensity", "coherence"]:
			if not bp.has(unit_field) or not _is_numeric(bp[unit_field]):
				errors.append("%s.base_properties: missing numeric '%s'." % [prefix, unit_field])
			else:
				var val := float(bp[unit_field])
				if val < 0.0 or val > 1.0:
					errors.append("%s.base_properties: '%s' must be in [0.0, 1.0], got %s." % [prefix, unit_field, str(val)])
		if not bp.has("energy_potential") or not _is_numeric(bp["energy_potential"]) or float(bp["energy_potential"]) < 0.0:
			errors.append("%s.base_properties: 'energy_potential' must be >= 0." % prefix)

	if not d.has("autonomous_process") or typeof(d["autonomous_process"]) != TYPE_DICTIONARY:
		errors.append("%s: missing object 'autonomous_process'." % prefix)
	else:
		var ap: Dictionary = d["autonomous_process"]
		if not ap.has("process_id") or typeof(ap["process_id"]) != TYPE_STRING or String(ap["process_id"]).strip_edges() == "":
			errors.append("%s.autonomous_process: missing string 'process_id'." % prefix)
		if not ap.has("frequency_period_sec") or not _is_numeric(ap["frequency_period_sec"]) or float(ap["frequency_period_sec"]) <= 0.0:
			errors.append("%s.autonomous_process: 'frequency_period_sec' must be > 0." % prefix)


func _is_numeric(value: Variant) -> bool:
	var t := typeof(value)
	return t == TYPE_INT or t == TYPE_FLOAT


func get_definition(definition_id: String) -> Dictionary:
	return _definitions.get(definition_id, {})


func has_definition(definition_id: String) -> bool:
	return _definitions.has(definition_id)


func get_all_definitions() -> Dictionary:
	return _definitions.duplicate(true)


func get_schema_version() -> int:
	return _schema_version


func get_last_errors() -> Array[String]:
	return _last_errors.duplicate()
