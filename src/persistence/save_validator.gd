class_name SaveValidator
extends RefCounted

## Validiert Universums-, Manifestations-, Beziehungs- und Energieflussdaten
## vor dem Speichern und nach dem Laden.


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
		if is_nan(inst.frequency_offset) or absf(inst.frequency_offset) > 1.5:
			errors.append("Instance '%s' has frequency_offset out of bounds: %s." % [inst.instance_id, str(inst.frequency_offset)])
		if is_nan(inst.energy_potential) or inst.energy_potential < 0.0:
			errors.append("Instance '%s' has negative energy_potential: %s." % [inst.instance_id, str(inst.energy_potential)])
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

	for flow in state.energy_flows:
		var flow_id := String(flow.get("flow_id", ""))
		var src := String(flow.get("source_id", ""))
		var dst := String(flow.get("target_id", ""))
		var rate := float(flow.get("rate_per_sec", 0.0))
		var total := float(flow.get("total_transferred", 0.0))
		if flow_id == "":
			errors.append("EnergyFlow has empty flow_id.")
		if not state.instances.has(src) or not state.instances.has(dst):
			errors.append("EnergyFlow '%s' references missing instance (%s -> %s)." % [flow_id, src, dst])
		if rate < 0.0 or total < 0.0:
			errors.append("EnergyFlow '%s' has negative rate or total_transferred." % flow_id)

	for ins_key in state.insights.keys():
		var ins: Dictionary = state.insights[ins_key]
		if String(ins.get("insight_id", "")) == "" or String(ins.get("insight_id", "")) != String(ins_key):
			errors.append("Insight entry under '%s' has mismatched insight_id." % String(ins_key))
		if float(ins.get("unlocked_at_sim_time", 0.0)) < 0.0:
			errors.append("Insight '%s' has negative unlocked_at_sim_time." % String(ins_key))

	if state.expanded_sectors < 0:
		errors.append("Negative expanded_sectors is invalid.")

	for exp in state.experiments:
		if String(exp.get("experiment_id", "")).strip_edges() == "":
			errors.append("Experiment entry has empty experiment_id.")
		var subj_id := String(exp.get("subject_id", ""))
		if subj_id != "" and not state.instances.has(subj_id):
			errors.append("Experiment '%s' references missing subject '%s'." % [String(exp.get("experiment_id", "")), subj_id])

	return {"ok": errors.is_empty(), "errors": errors}
