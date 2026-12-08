class_name EnergyFlowSystem
extends RefCounted

## Eigenstaendiges Energie- und Flusssystem fuer ECHOES (P1) gemaess ENERGY_FLOW_SYSTEM.md.
## Berechnet gerichtete Energiefluesse ueber aktive Resonanzbeziehungen mit strikter
## Nullsummen-Energieerhaltung (keine Energieerzeugung aus dem Nichts).

const FLOW_CONDUCTANCE: float = 0.045
const MAX_FLOW_RATE_PER_SEC: float = 6.0
const MIN_POTENTIAL_GRADIENT: float = 0.08
const MIN_TRANSMISSION_STRENGTH: float = 0.28


func step(universe: UniverseState, dt: float) -> void:
	if universe == null or dt <= 0.0:
		return

	var instances := universe.instances
	for inst in instances.values():
		inst.net_energy_flow_rate = 0.0

	var rels := universe.relationships
	var rel_count := rels.size()
	var prev_flows := universe.energy_flows

	# Fast-Path: wenn die Flussliste exakt 1:1 zur Beziehungsliste passt, vermeiden wir
	# Dictionary-Rebuilds und allokieren im Steady-State keine neuen Fluss-Objekte.
	var aligned := prev_flows.size() == rel_count
	if aligned:
		for i in range(rel_count):
			if prev_flows[i]["relationship_id"] != rels[i]["relationship_id"]:
				aligned = false
				break

	var flows: Array[Dictionary]
	if aligned:
		flows = prev_flows
	else:
		var prev_by_rel: Dictionary = {}
		for f in prev_flows:
			prev_by_rel[String(f["relationship_id"])] = f
		var active_rel_ids: Dictionary = {}
		flows = []
		flows.resize(rel_count)
		for i in range(rel_count):
			var rel_id := String(rels[i]["relationship_id"])
			active_rel_ids[rel_id] = true
			if prev_by_rel.has(rel_id):
				flows[i] = prev_by_rel[rel_id]
			else:
				flows[i] = {
					"flow_id": "flow_%s" % rel_id,
					"relationship_id": rel_id,
					"source_id": String(rels[i]["source_id"]),
					"target_id": String(rels[i]["target_id"]),
					"rate_per_sec": 0.0,
					"last_transferred": 0.0,
					"total_transferred": 0.0,
					"state": "none",
				}
		# Unterbrochene Fluesse durch aufgeloeste Beziehungen protokollieren.
		for old_rel_id in prev_by_rel.keys():
			if not active_rel_ids.has(old_rel_id):
				var old_flow: Dictionary = prev_by_rel[old_rel_id]
				if String(old_flow.get("state", "")) == "active":
					universe.append_history(
						String(old_flow.get("source_id", "")),
						"energy_flow_interrupted",
						"HIST_FLOW_INTERRUPTED",
						{
							"target_id": String(old_flow.get("target_id", "")),
							"relationship_id": old_rel_id,
						}
					)
		universe.energy_flows = flows

	if rel_count == 0:
		return

	# 1. Gewuenschte gerichtete Energiefluesse bestimmen (Zero-Allocation fuer ruhende Verbindungen).
	var active_indices: PackedInt32Array = PackedInt32Array()
	var desired_amounts: PackedFloat64Array = PackedFloat64Array()
	var outgoing_by_source: Dictionary = {}

	for i in range(rel_count):
		var rel: Dictionary = rels[i]
		var flow: Dictionary = flows[i]
		var a_id := String(rel["source_id"])
		var b_id := String(rel["target_id"])
		var inst_a: ManifestationInstance = instances.get(a_id, null)
		var inst_b: ManifestationInstance = instances.get(b_id, null)
		if inst_a == null or inst_b == null:
			continue

		var rel_strength := float(rel["strength"])
		var diff := inst_a.energy_potential - inst_b.energy_potential
		var from_id := a_id
		var to_id := b_id
		if diff < 0.0:
			from_id = b_id
			to_id = a_id
			diff = -diff

		var prev_state := String(flow["state"])
		var prev_source := String(flow["source_id"])

		if rel_strength < MIN_TRANSMISSION_STRENGTH:
			flow["source_id"] = from_id
			flow["target_id"] = to_id
			flow["rate_per_sec"] = 0.0
			flow["last_transferred"] = 0.0
			flow["state"] = "interrupted"
			if prev_state == "active":
				universe.append_history(
					from_id,
					"energy_flow_interrupted",
					"HIST_FLOW_INTERRUPTED",
					{"target_id": to_id, "relationship_id": String(rel["relationship_id"])}
				)
		elif diff >= MIN_POTENTIAL_GRADIENT:
			var harmony := float(rel.get("harmony", 0.5))
			var phase_sync := float(rel.get("phase_sync", 0.5))
			var transmission_factor := rel_strength * (0.40 + 0.35 * harmony + 0.25 * phase_sync)
			var rate := minf(diff * FLOW_CONDUCTANCE * transmission_factor, MAX_FLOW_RATE_PER_SEC)
			var desired := minf(rate * dt, diff * 0.5)
			if desired > 1e-6:
				# Vorab prev_state/prev_source fuer Ereignislog pruefen, bevor wir ueberschreiben.
				if prev_state != "active":
					flow["_log_event"] = 1
				elif prev_source != "" and prev_source != from_id:
					flow["_log_event"] = 2
				else:
					flow["_log_event"] = 0
				flow["source_id"] = from_id
				flow["target_id"] = to_id
				flow["state"] = "active"
				active_indices.append(i)
				desired_amounts.append(desired)
				outgoing_by_source[from_id] = float(outgoing_by_source.get(from_id, 0.0)) + desired
			else:
				flow["source_id"] = from_id
				flow["target_id"] = to_id
				flow["rate_per_sec"] = 0.0
				flow["last_transferred"] = 0.0
				flow["state"] = "dormant"
		else:
			flow["source_id"] = from_id
			flow["target_id"] = to_id
			flow["rate_per_sec"] = 0.0
			flow["last_transferred"] = 0.0
			flow["state"] = "dormant"

	if active_indices.is_empty():
		return

	# 2. Proportionale Skalierung je Quelle sichert strikte Energieerhaltung & >= 0 Bestand.
	var scale_by_source: Dictionary = {}
	for src_id in outgoing_by_source.keys():
		var src_inst: ManifestationInstance = instances.get(String(src_id), null)
		var total_out := float(outgoing_by_source[src_id])
		if src_inst == null or total_out <= 0.0:
			scale_by_source[src_id] = 0.0
		elif total_out > src_inst.energy_potential:
			scale_by_source[src_id] = src_inst.energy_potential / total_out
		else:
			scale_by_source[src_id] = 1.0

	# 3. Tatsaechliche Uebertragungen atomar anwenden (exakte Nullsummen-Buchfuehrung).
	var inv_dt := 1.0 / dt
	for k in range(active_indices.size()):
		var flow: Dictionary = flows[active_indices[k]]
		var from_id := String(flow["source_id"])
		var to_id := String(flow["target_id"])
		var scale := float(scale_by_source.get(from_id, 1.0))
		var transferred := desired_amounts[k] * scale

		var src_inst: ManifestationInstance = instances.get(from_id, null)
		var dst_inst: ManifestationInstance = instances.get(to_id, null)
		if src_inst != null and dst_inst != null and transferred > 0.0:
			src_inst.energy_potential -= transferred
			dst_inst.energy_potential += transferred
			var rate_sec := transferred * inv_dt
			src_inst.net_energy_flow_rate -= rate_sec
			dst_inst.net_energy_flow_rate += rate_sec
			flow["rate_per_sec"] = rate_sec
			flow["last_transferred"] = transferred
			flow["total_transferred"] = float(flow["total_transferred"]) + transferred

			var log_ev := int(flow.get("_log_event", 0))
			if log_ev == 1:
				universe.append_history(
					from_id,
					"energy_flow_started",
					"HIST_FLOW_STARTED",
					{
						"target_id": to_id,
						"relationship_id": String(flow["relationship_id"]),
						"rate_per_sec": snappedf(rate_sec, 0.01),
					}
				)
			elif log_ev == 2:
				universe.append_history(
					from_id,
					"energy_flow_reversed",
					"HIST_FLOW_REVERSED",
					{
						"target_id": to_id,
						"relationship_id": String(flow["relationship_id"]),
						"rate_per_sec": snappedf(rate_sec, 0.01),
					}
				)
		else:
			flow["rate_per_sec"] = 0.0
			flow["last_transferred"] = 0.0
		flow.erase("_log_event")
