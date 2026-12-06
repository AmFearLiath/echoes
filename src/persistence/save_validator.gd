class_name SaveValidator
extends RefCounted

## Validiert Universums- und Manifestationsdaten vor dem Speichern und nach dem Laden.
## Verhindert inkonsistente Zustaende und meldet Fehler klar und nachvollziehbar.


static func validate_universe_state(state: UniverseState, definitions: DefinitionRepository) -> Dictionary:
	var errors: Array[String] = []
	if state == null:
		return {"ok": false, "errors": ["UniverseState is null."]}

	if state.universe_id.strip_edges() == "":
		errors.append("Universe must have a non-empty 'universe_id'.")
	if state.schema_version < 1 or state.schema_version > UniverseState.CURRENT_SCHEMA_VERSION:
		errors.append("Unsupported universe schema_version: %d." % state.schema_version)
	if state.sim_time < 0.0 or state.tick_count < 0:
		errors.append("Negative simulation time or tick_count is invalid.")
	if state.time_scale < SimulationClock.MIN_TIME_SCALE or state.time_scale > SimulationClock.MAX_TIME_SCALE:
		errors.append("time_scale out of allowed bounds: %s." % str(state.time_scale))
	if state.instances.is_empty():
		errors.append("Universe must contain at least one manifestation instance.")

	for key in state.instances.keys():
		var inst: ManifestationInstance = state.instances[key]
		if inst == null:
			errors.append("Null instance under key '%s'." % String(key))
			continue
		if inst.instance_id.strip_edges() == "" or inst.instance_id != String(key):
			errors.append("Mismatched or empty instance_id for key '%s'." % String(key))
		if inst.definition_id.strip_edges() == "":
			errors.append("Instance '%s' has empty definition_id." % inst.instance_id)
		elif definitions != null and not definitions.has_definition(inst.definition_id):
			errors.append("Instance '%s' references unknown definition_id '%s'." % [inst.instance_id, inst.definition_id])
		if inst.frequency_hz <= 0.0:
			errors.append("Instance '%s' has invalid frequency_hz <= 0." % inst.instance_id)
		for field_pair in [
			["resonance", inst.resonance],
			["stability", inst.stability],
			["intensity", inst.intensity],
			["coherence", inst.coherence],
		]:
			var val := float(field_pair[1])
			if is_nan(val) or val < 0.0 or val > 1.0:
				errors.append("Instance '%s' field '%s' out of range [0,1]: %s." % [inst.instance_id, String(field_pair[0]), str(val)])

	if state.selected_instance_id != "" and not state.instances.has(state.selected_instance_id):
		errors.append("selected_instance_id '%s' does not exist in universe." % state.selected_instance_id)

	for rel in state.relationships:
		var rel_id := String(rel.get("relationship_id", ""))
		var src := String(rel.get("source_id", ""))
		var dst := String(rel.get("target_id", ""))
		if rel_id == "":
			errors.append("Relationship has empty relationship_id.")
		if not state.instances.has(src) or not state.instances.has(dst):
			errors.append("Relationship '%s' references missing instance (%s -> %s)." % [rel_id, src, dst])

	return {"ok": errors.is_empty(), "errors": errors}
