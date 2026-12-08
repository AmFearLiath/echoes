class_name ResonanceSystem
extends RefCounted

## Eigenstaendiges Resonanzsystem fuer ECHOES (P1).
## Verwaltet Entstehung, Verstaerkung, Abschwaechung, Aufloesung und gegenseitige
## Kopplungswirkungen von Resonanzbeziehungen – streng getrennt von der Energiebilanz.

const MAX_RESONANCE_DISTANCE: float = 12.0
const FREQ_HARMONY_SPAN_HZ: float = 0.45
const OCTAVE_HARMONY_SPAN_HZ: float = 0.12
const EMERGENCE_HARMONY_MIN: float = 0.84
const EMERGENCE_STRENGTH_MIN: float = 0.62
const EMERGENCE_REQUIRED_SCANS: int = 2
const DISSOLUTION_STRENGTH_THRESHOLD: float = 0.26
const DISSOLUTION_REQUIRED_TICKS: int = 25
const DISCOVERY_INTERVAL_TICKS: int = 10
const STRENGTH_LOG_DELTA: float = 0.12
const MAX_LINKS_PER_INSTANCE: int = 3

var auto_discovery_enabled: bool = true
# Speichert aufeinanderfolgende kompatible Scans je geordnetem Paar ("id_a|id_b" -> count).
var _emergence_candidates: Dictionary = {}


func reset_runtime_caches() -> void:
	_emergence_candidates.clear()


## Berechnet Frequenzharmonie unter Beruecksichtigung von Naehe und scharfem 2:1-Oktavverhaeltnis.
static func compute_frequency_harmony(freq_a: float, freq_b: float) -> float:
	if freq_a <= 0.0 or freq_b <= 0.0:
		return 0.0
	var direct_diff := absf(freq_a - freq_b)
	var direct_harmony := clampf(1.0 - direct_diff / FREQ_HARMONY_SPAN_HZ, 0.05, 1.0)
	var oct_diff := minf(absf(freq_a * 2.0 - freq_b), absf(freq_b * 2.0 - freq_a))
	var octave_harmony := clampf(1.0 - oct_diff / OCTAVE_HARMONY_SPAN_HZ, 0.05, 0.98)
	return maxf(direct_harmony, octave_harmony)


static func compute_phase_sync(phase_a: float, phase_b: float) -> float:
	return 0.5 + 0.5 * cos(phase_a - phase_b)


static func compute_spatial_factor(pos_a: Vector3, pos_b: Vector3) -> float:
	var dist := pos_a.distance_to(pos_b)
	if dist > MAX_RESONANCE_DISTANCE:
		return 0.0
	return clampf(1.0 - (dist / MAX_RESONANCE_DISTANCE) * 0.35, 0.45, 1.0)


static func compute_relationship_strength(
	inst_a: ManifestationInstance,
	inst_b: ManifestationInstance,
	harmony: float,
	phase_sync: float,
	spatial_factor: float
) -> float:
	if spatial_factor <= 0.0:
		return 0.0
	var mutual_coherence := (inst_a.coherence + inst_b.coherence) * 0.5
	var raw := mutual_coherence * (0.48 * harmony + 0.22 * phase_sync + 0.30 * spatial_factor)
	# Starke Dissonanz drueckt die Kopplungsstaerke deutlich herab, sodass Aufloesung moeglich ist.
	if harmony < 0.35:
		raw *= harmony / 0.35
	return clampf(raw, 0.0, 1.0)


## Hauptschritt pro Simulations-Tick: akkumuliert Kopplungsimpulse direkt auf den Instanzen.
func step(universe: UniverseState, dt: float) -> void:
	if universe == null or dt <= 0.0:
		return

	var instances := universe.instances
	for inst in instances.values():
		inst.tick_coupling_res = 0.0
		inst.tick_coupling_freq = 0.0
		inst.tick_coupling_coh = 0.0
		inst.tick_coupling_stab = 0.0

	# 1. Bestehende Beziehungen auswerten (Staerke, Harmonie, Phasenlage, Lebenszyklus, Kopplungsimpulse)
	var to_dissolve: Array[String] = []
	for rel in universe.relationships:
		var rel_id := String(rel["relationship_id"])
		var s_id := String(rel["source_id"])
		var t_id := String(rel["target_id"])
		var src: ManifestationInstance = instances.get(s_id, null)
		var dst: ManifestationInstance = instances.get(t_id, null)
		if src == null or dst == null:
			to_dissolve.append(rel_id)
			continue

		var prev_strength := float(rel["strength"])
		var prev_logged := float(rel.get("last_logged_strength", prev_strength))
		var harmony := compute_frequency_harmony(src.frequency_hz, dst.frequency_hz)
		var phase_sync := compute_phase_sync(src.phase, dst.phase)
		var spatial := compute_spatial_factor(src.position, dst.position)
		var new_strength := compute_relationship_strength(src, dst, harmony, phase_sync, spatial)

		rel["harmony"] = harmony
		rel["phase_sync"] = phase_sync
		rel["strength"] = new_strength

		# Gegenseitige Kopplungsimpulse berechnen (ohne Energie direkt zu verbuchen).
		var factor := new_strength * harmony
		var phase_term := (phase_sync - 0.5) * 0.08
		src.tick_coupling_res += ((dst.resonance - 0.5) * 0.18 + phase_term) * factor
		dst.tick_coupling_res += ((src.resonance - 0.5) * 0.18 + phase_term) * factor
		var freq_delta := (dst.frequency_hz - src.frequency_hz) * 0.12 * factor
		src.tick_coupling_freq += freq_delta
		dst.tick_coupling_freq -= freq_delta
		var coh_pull := (phase_sync - 0.5) * 0.10 * factor
		src.tick_coupling_coh += coh_pull
		dst.tick_coupling_coh += coh_pull
		var stab_pull := (harmony - 0.55) * 0.06 * new_strength
		src.tick_coupling_stab += stab_pull
		dst.tick_coupling_stab += stab_pull

		# Lebenszyklus: Verstaerkung, Abschwaechung und Aufloesung pruefen.
		if new_strength < DISSOLUTION_STRENGTH_THRESHOLD:
			var weak_ticks := int(rel.get("weak_ticks", 0)) + 1
			rel["weak_ticks"] = weak_ticks
			rel["pattern_state"] = "weakening"
			if weak_ticks >= DISSOLUTION_REQUIRED_TICKS:
				to_dissolve.append(rel_id)
		else:
			rel["weak_ticks"] = 0
			if new_strength >= 0.80:
				rel["pattern_state"] = "resonating"
			elif new_strength >= 0.45:
				rel["pattern_state"] = "active"
			else:
				rel["pattern_state"] = "emerging"

		if prev_strength < 0.84 and new_strength >= 0.84:
			universe.append_history(
				s_id,
				"coupling_surge",
				"HIST_COUPLING_SURGE",
				{"partner_id": t_id, "relationship_id": rel_id, "strength": snappedf(new_strength, 0.001)}
			)

		if new_strength - prev_logged >= STRENGTH_LOG_DELTA:
			rel["last_logged_strength"] = new_strength
			universe.append_history(
				s_id,
				"relationship_strengthened",
				"HIST_REL_STRENGTHENED",
				{"partner_id": t_id, "relationship_id": rel_id, "strength": snappedf(new_strength, 0.001)}
			)
		elif prev_logged - new_strength >= STRENGTH_LOG_DELTA:
			rel["last_logged_strength"] = new_strength
			universe.append_history(
				s_id,
				"relationship_weakened",
				"HIST_REL_WEAKENED",
				{"partner_id": t_id, "relationship_id": rel_id, "strength": snappedf(new_strength, 0.001)}
			)

	# Aufgeloeste Beziehungen sauber entfernen und protokollieren.
	for diss_id in to_dissolve:
		var removed := universe.remove_relationship(diss_id)
		if not removed.is_empty():
			var s_id := String(removed.get("source_id", ""))
			var t_id := String(removed.get("target_id", ""))
			universe.append_history(
				s_id,
				"relationship_dissolved",
				"HIST_REL_DISSOLVED",
				{"partner_id": t_id, "relationship_id": diss_id}
			)

	# 2. Periodische Entdeckung neuer Resonanzbeziehungen via Raeumlichem Grid (O(N)).
	if auto_discovery_enabled and universe.tick_count > 0 and (universe.tick_count % DISCOVERY_INTERVAL_TICKS) == 0:
		_scan_for_new_relationships(universe)


## Sofortige Neubewertung nach bewusstem Spielereingriff (z. B. Frequenzanpassung).
func evaluate_relationships_now(universe: UniverseState) -> void:
	if universe == null:
		return
	for rel in universe.relationships:
		var src := universe.get_instance(String(rel.get("source_id", "")))
		var dst := universe.get_instance(String(rel.get("target_id", "")))
		if src == null or dst == null:
			continue
		var harmony := compute_frequency_harmony(src.frequency_hz, dst.frequency_hz)
		var phase_sync := compute_phase_sync(src.phase, dst.phase)
		var spatial := compute_spatial_factor(src.position, dst.position)
		rel["harmony"] = harmony
		rel["phase_sync"] = phase_sync
		rel["strength"] = compute_relationship_strength(src, dst, harmony, phase_sync, spatial)
	if auto_discovery_enabled:
		_scan_for_new_relationships(universe)


func _scan_for_new_relationships(universe: UniverseState) -> void:
	var ids := universe.get_sorted_instance_ids()
	if ids.size() < 2:
		return

	# Vorhandene Paare und Kopplungsgrad je Manifestation fuer O(1)-Lookup indizieren.
	var existing_pairs: Dictionary = {}
	var degree: Dictionary = {}
	for rel in universe.relationships:
		var a := String(rel.get("source_id", ""))
		var b := String(rel.get("target_id", ""))
		existing_pairs[_pair_key(a, b)] = true
		degree[a] = int(degree.get(a, 0)) + 1
		degree[b] = int(degree.get(b, 0)) + 1

	# Nur Manifestationen mit freier Kopplungskapazitaet in das raeumliche Grid aufnehmen.
	var instances := universe.instances
	var active_ids: Array[String] = []
	var grid: Dictionary = {}
	for id in ids:
		if int(degree.get(id, 0)) >= MAX_LINKS_PER_INSTANCE:
			continue
		active_ids.append(id)
		var inst: ManifestationInstance = instances[id]
		var cell := Vector3i(
			int(floor(inst.position.x / MAX_RESONANCE_DISTANCE)),
			int(floor(inst.position.y / MAX_RESONANCE_DISTANCE)),
			int(floor(inst.position.z / MAX_RESONANCE_DISTANCE))
		)
		if not grid.has(cell):
			grid[cell] = []
		grid[cell].append(id)

	if active_ids.size() < 2:
		_emergence_candidates.clear()
		return

	var seen_this_scan: Dictionary = {}
	for id_a in active_ids:
		if int(degree.get(id_a, 0)) >= MAX_LINKS_PER_INSTANCE:
			continue
		var inst_a: ManifestationInstance = instances[id_a]
		var base_cell := Vector3i(
			int(floor(inst_a.position.x / MAX_RESONANCE_DISTANCE)),
			int(floor(inst_a.position.y / MAX_RESONANCE_DISTANCE)),
			int(floor(inst_a.position.z / MAX_RESONANCE_DISTANCE))
		)
		var saturated_a := false
		for dx in [-1, 0, 1]:
			if saturated_a:
				break
			for dy in [-1, 0, 1]:
				if saturated_a:
					break
				for dz in [-1, 0, 1]:
					var neighbor_cell := base_cell + Vector3i(dx, dy, dz)
					if not grid.has(neighbor_cell):
						continue
					for id_b in grid[neighbor_cell]:
						if id_a >= id_b:
							continue
						if int(degree.get(id_b, 0)) >= MAX_LINKS_PER_INSTANCE:
							continue
						var pk := _pair_key(id_a, id_b)
						if existing_pairs.has(pk):
							continue
						var inst_b: ManifestationInstance = instances[id_b]
						var spatial := compute_spatial_factor(inst_a.position, inst_b.position)
						if spatial <= 0.0:
							continue
						var harmony := compute_frequency_harmony(inst_a.frequency_hz, inst_b.frequency_hz)
						var phase_sync := compute_phase_sync(inst_a.phase, inst_b.phase)
						var strength := compute_relationship_strength(inst_a, inst_b, harmony, phase_sync, spatial)
						if harmony >= EMERGENCE_HARMONY_MIN and strength >= EMERGENCE_STRENGTH_MIN:
							seen_this_scan[pk] = true
							var count := int(_emergence_candidates.get(pk, 0)) + 1
							_emergence_candidates[pk] = count
							if count >= EMERGENCE_REQUIRED_SCANS:
								_emergence_candidates.erase(pk)
								var rel_id := universe.generate_next_relationship_id()
								universe.add_relationship(
									rel_id,
									id_a,
									id_b,
									"REL_TYPE_HARMONIC_COUPLING",
									strength,
									harmony,
									phase_sync,
									"emerging"
								)
								existing_pairs[pk] = true
								degree[id_a] = int(degree.get(id_a, 0)) + 1
								degree[id_b] = int(degree.get(id_b, 0)) + 1
								universe.append_history(
									id_a,
									"relationship_formed",
									"HIST_REL_FORMED",
									{"partner_id": id_b, "relationship_id": rel_id, "strength": snappedf(strength, 0.001)}
								)
								if int(degree[id_a]) >= MAX_LINKS_PER_INSTANCE:
									saturated_a = true
									break

	# Nicht mehr kompatible Kandidaten zuruecksetzen.
	for pk in _emergence_candidates.keys():
		if not seen_this_scan.has(pk):
			_emergence_candidates.erase(pk)


static func _pair_key(a: String, b: String) -> String:
	return ("%s|%s" % [a, b]) if a < b else ("%s|%s" % [b, a])
