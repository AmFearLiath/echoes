class_name InsightSystem
extends RefCounted

## Ereignisgebundenes Erkenntnissystem fuer ECHOES (P1.1).
## Vergibt echte, einmalige Erkenntnisse ausschliesslich auf Basis realer
## Simulationszustaende, Beobachtungen und kausaler Spielereingriffe.
## Kein Achievement-Punktesystem, keine Duplikate, keine UI-Abhaengigkeiten.

const INSIGHT_CATALOG := [
	{
		"id": "insight_first_observation",
		"title_key": "INSIGHT_FIRST_OBS_TITLE",
		"desc_key": "INSIGHT_FIRST_OBS_DESC",
		"trigger_key": "INSIGHT_FIRST_OBS_TRIGGER",
		"icon": "◎",
	},
	{
		"id": "insight_first_resonance",
		"title_key": "INSIGHT_FIRST_RES_TITLE",
		"desc_key": "INSIGHT_FIRST_RES_DESC",
		"trigger_key": "INSIGHT_FIRST_RES_TRIGGER",
		"icon": "↔",
	},
	{
		"id": "insight_energy_flow",
		"title_key": "INSIGHT_ENERGY_FLOW_TITLE",
		"desc_key": "INSIGHT_ENERGY_FLOW_DESC",
		"trigger_key": "INSIGHT_ENERGY_FLOW_TRIGGER",
		"icon": "⚡",
	},
	{
		"id": "insight_first_intervention",
		"title_key": "INSIGHT_FIRST_INT_TITLE",
		"desc_key": "INSIGHT_FIRST_INT_DESC",
		"trigger_key": "INSIGHT_FIRST_INT_TRIGGER",
		"icon": "∿",
	},
	{
		"id": "insight_harmonic_amplification",
		"title_key": "INSIGHT_HARMONIC_AMP_TITLE",
		"desc_key": "INSIGHT_HARMONIC_AMP_DESC",
		"trigger_key": "INSIGHT_HARMONIC_AMP_TRIGGER",
		"icon": "✦",
	},
	{
		"id": "insight_resonance_boundary",
		"title_key": "INSIGHT_RES_BOUNDARY_TITLE",
		"desc_key": "INSIGHT_RES_BOUNDARY_DESC",
		"trigger_key": "INSIGHT_RES_BOUNDARY_TRIGGER",
		"icon": "◇",
	},
]

var _last_history_event_id: String = ""
var _pending_intervention_eval: bool = false
var _intervention_instance_id: String = ""
var _intervention_before_strength: float = -1.0
var _intervention_before_flow: float = -1.0


static func get_definition(insight_id: String) -> Dictionary:
	for entry in INSIGHT_CATALOG:
		if String(entry["id"]) == insight_id:
			return entry
	return {}


static func get_total_insight_count() -> int:
	return INSIGHT_CATALOG.size()


func reset() -> void:
	_last_history_event_id = ""
	_pending_intervention_eval = false
	_intervention_instance_id = ""
	_intervention_before_strength = -1.0
	_intervention_before_flow = -1.0


## Synchronisiert den internen Cursor nach dem Laden eines gespeicherten Zustands,
## damit bestehende Historie nicht doppelt ausgewertet wird.
func sync_from_state(state: UniverseState) -> void:
	reset()
	if state == null or state.history.is_empty():
		return
	_last_history_event_id = String(state.history[state.history.size() - 1].get("event_id", ""))


## Prueft nach einer gezielten Untersuchung einer Manifestation reale Erkenntnisse.
func on_instance_investigated(state: UniverseState, instance_id: String) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked
	var inst := state.get_instance(instance_id)
	if inst == null:
		return unlocked

	if not state.has_insight("insight_first_observation"):
		var ev := state.unlock_insight(
			"insight_first_observation",
			_latest_event_id(state),
			instance_id,
			"INSIGHT_FIRST_OBS_TRIGGER"
		)
		if not ev.is_empty():
			unlocked.append(ev)

	# Wenn die untersuchte Manifestation bereits aktive Beziehungen / Energiefluesse besitzt,
	# pruefen wir auch diese realen Phaenomene nicht kuenstlich – Beziehungen/Fluesse werden
	# beim bewussten Betrachten oder realen Simulationsereignis erkannt.
	_sync_cursor(state)
	return unlocked


## Prueft beim bewussten Betrachten von Resonanzbeziehungen / Energiefluessen reale Daten.
func on_relationship_examined(state: UniverseState, instance_id: String) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked

	var rels := state.get_relationships_for(instance_id)
	if not rels.is_empty() and not state.has_insight("insight_first_resonance"):
		var ev := state.unlock_insight(
			"insight_first_resonance",
			_latest_event_id(state),
			instance_id,
			"INSIGHT_FIRST_RES_TRIGGER"
		)
		if not ev.is_empty():
			unlocked.append(ev)

	var flows := state.get_energy_flows_for(instance_id)
	for f in flows:
		if String(f.get("state", "")) == "active" and float(f.get("rate_per_sec", 0.0)) > 0.01:
			if not state.has_insight("insight_energy_flow"):
				var ev2 := state.unlock_insight(
					"insight_energy_flow",
					_latest_event_id(state),
					instance_id,
					"INSIGHT_ENERGY_FLOW_TRIGGER"
				)
				if not ev2.is_empty():
					unlocked.append(ev2)
			break

	_sync_cursor(state)
	return unlocked


## Markiert einen realen Spielereingriff und vergibt bei unmittelbarer Reaktion direkt Erkenntnisse.
func on_player_intervention(
	state: UniverseState,
	instance_id: String,
	event_id: String,
	before_strength: float,
	after_strength: float,
	before_flow: float
) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null:
		return unlocked

	if not state.has_insight("insight_first_intervention"):
		var ev := state.unlock_insight(
			"insight_first_intervention",
			event_id,
			instance_id,
			"INSIGHT_FIRST_INT_TRIGGER"
		)
		if not ev.is_empty():
			unlocked.append(ev)

	# Sofortige reale Resonanzverstaerkung nach Frequenzanpassung pruefen
	if before_strength >= 0.0 and after_strength >= 0.0:
		if (after_strength - before_strength) >= 0.035 and not state.has_insight("insight_harmonic_amplification"):
			var ev_amp := state.unlock_insight(
				"insight_harmonic_amplification",
				event_id,
				instance_id,
				"INSIGHT_HARMONIC_AMP_TRIGGER"
			)
			if not ev_amp.is_empty():
				unlocked.append(ev_amp)
		elif (before_strength - after_strength) >= 0.12 and not state.has_insight("insight_resonance_boundary"):
			var ev_dis := state.unlock_insight(
				"insight_resonance_boundary",
				event_id,
				instance_id,
				"INSIGHT_RES_BOUNDARY_TRIGGER"
			)
			if not ev_dis.is_empty():
				unlocked.append(ev_dis)

	# Auch fuer nachfolgende Ticks (z. B. autonome Neubildung oder Aufloesung) vormerken
	_pending_intervention_eval = true
	_intervention_instance_id = instance_id
	_intervention_before_strength = before_strength
	_intervention_before_flow = before_flow
	_sync_cursor(state)
	return unlocked


## Leichtgewichtige Auswertung neuer Simulationsereignisse (O(neue Events), 0 Overhead im Steady-State).
func evaluate_new_events(state: UniverseState) -> Array[Dictionary]:
	var unlocked: Array[Dictionary] = []
	if state == null or state.history.is_empty():
		return unlocked

	var start_idx := 0
	if _last_history_event_id != "":
		var found := false
		for i in range(state.history.size() - 1, -1, -1):
			if String(state.history[i].get("event_id", "")) == _last_history_event_id:
				start_idx = i + 1
				found = true
				break
		if not found:
			start_idx = maxi(0, state.history.size() - 12)

	var end_idx := state.history.size()
	for i in range(start_idx, end_idx):
		var ev: Dictionary = state.history[i]
		var ev_type := String(ev.get("event_type", ""))
		var ev_id := String(ev.get("event_id", ""))
		var inst_id := String(ev.get("instance_id", ""))

		if ev_type == "relationship_formed":
			if not state.has_insight("insight_first_resonance"):
				var u1 := state.unlock_insight("insight_first_resonance", ev_id, inst_id, "INSIGHT_FIRST_RES_TRIGGER")
				if not u1.is_empty():
					unlocked.append(u1)
			if _pending_intervention_eval and not state.has_insight("insight_harmonic_amplification"):
				var u_amp := state.unlock_insight("insight_harmonic_amplification", ev_id, inst_id, "INSIGHT_HARMONIC_AMP_TRIGGER")
				if not u_amp.is_empty():
					unlocked.append(u_amp)
		elif ev_type in ["relationship_strengthened", "coupling_surge"]:
			if _pending_intervention_eval and not state.has_insight("insight_harmonic_amplification"):
				var u_amp2 := state.unlock_insight("insight_harmonic_amplification", ev_id, inst_id, "INSIGHT_HARMONIC_AMP_TRIGGER")
				if not u_amp2.is_empty():
					unlocked.append(u_amp2)
		elif ev_type in ["relationship_weakened", "relationship_dissolved", "energy_flow_interrupted"]:
			if _pending_intervention_eval and not state.has_insight("insight_resonance_boundary"):
				var u_b := state.unlock_insight("insight_resonance_boundary", ev_id, inst_id, "INSIGHT_RES_BOUNDARY_TRIGGER")
				if not u_b.is_empty():
					unlocked.append(u_b)
		elif ev_type == "energy_flow_reversed":
			if not state.has_insight("insight_energy_flow"):
				var u_f := state.unlock_insight("insight_energy_flow", ev_id, inst_id, "INSIGHT_ENERGY_FLOW_TRIGGER")
				if not u_f.is_empty():
					unlocked.append(u_f)

	# Nach einem Eingriff auch pruefen, ob die Flussrate real merklich gestiegen ist
	if _pending_intervention_eval and _intervention_instance_id != "" and not state.has_insight("insight_harmonic_amplification"):
		var max_flow := _get_max_flow_for(state, _intervention_instance_id)
		if _intervention_before_flow >= 0.0 and (max_flow - _intervention_before_flow) >= 0.15:
			var u_f_amp := state.unlock_insight(
				"insight_harmonic_amplification",
				_latest_event_id(state),
				_intervention_instance_id,
				"INSIGHT_HARMONIC_AMP_TRIGGER"
			)
			if not u_f_amp.is_empty():
				unlocked.append(u_f_amp)

	_sync_cursor(state)
	return unlocked


func _get_max_flow_for(state: UniverseState, instance_id: String) -> float:
	var best := 0.0
	for f in state.energy_flows:
		if String(f.get("source_id", "")) == instance_id or String(f.get("target_id", "")) == instance_id:
			var r := float(f.get("rate_per_sec", 0.0))
			if r > best:
				best = r
	return best


func _latest_event_id(state: UniverseState) -> String:
	if state == null or state.history.is_empty():
		return ""
	return String(state.history[state.history.size() - 1].get("event_id", ""))


func _sync_cursor(state: UniverseState) -> void:
	if state == null or state.history.is_empty():
		return
	_last_history_event_id = String(state.history[state.history.size() - 1].get("event_id", ""))
