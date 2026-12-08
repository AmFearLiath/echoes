class_name EventChronicleSystem
extends RefCounted

## Kausal verknuepftes Chronik- und Abfragesystem fuer ECHOES (P1.3).
## Trennt strikt zwischen autonomen Universumsereignissen, Spielereingriffen und
## Erkenntnissen, unterstuetzt Filterung, Lesezeichen und Ruecksprung zur Manifestation.


static func get_origin_for_event_type(ev_type: String) -> String:
	match ev_type:
		"player_intervention", "player_shaping", "player_stabilization", "experiment_completed", "sector_discovered", "tool_impulse", "player_link_created", "player_link_dissolved", "energy_channeled", "tool_modulation":
			return "player"
		"insight_unlocked", "analyzed", "activity_unlocked", "tool_scan", "goal_completed":
			return "insight"
		_:
			return "autonomous"


static func get_category_for_event_type(ev_type: String) -> String:
	match ev_type:
		"initialized", "manifestation_condensed", "sector_discovered":
			return "manifestation"
		"relationship_formed", "relationship_strengthened", "relationship_weakened", "relationship_dissolved", "coupling_surge", "player_link_created", "player_link_dissolved":
			return "resonance"
		"energy_flow_started", "energy_flow_reversed", "energy_flow_interrupted", "energy_channeled":
			return "energy"
		"player_intervention", "player_shaping", "player_stabilization", "tool_impulse", "tool_modulation":
			return "player"
		"experiment_completed":
			return "experiment"
		"insight_unlocked", "analyzed", "activity_unlocked", "tool_scan", "goal_completed":
			return "insight"
		"state_transition", "resonance_shift", "stability_warning":
			return "state"
		_:
			return "state"


static func query_events(
	state: UniverseState,
	filter_mode: String = "all",
	instance_id: String = "",
	include_technical: bool = false,
	limit: int = 36
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if state == null:
		return out

	for i in range(state.history.size() - 1, -1, -1):
		var ev: Dictionary = state.history[i]
		var ev_inst := String(ev.get("instance_id", ""))
		var payload: Dictionary = ev.get("payload", {})
		var partner_id := String(payload.get("partner_id", payload.get("target_id", "")))
		if instance_id != "" and ev_inst != instance_id and partner_id != instance_id:
			continue
		if not include_technical and not UniverseInterpreter.is_player_significant_event(ev):
			continue

		var origin := String(ev.get("origin", get_origin_for_event_type(String(ev.get("event_type", "")))))
		var category := String(ev.get("category", get_category_for_event_type(String(ev.get("event_type", "")))))
		var is_marked := bool(ev.get("bookmarked", false))

		var match_filter := true
		match filter_mode:
			"autonomous":
				match_filter = (origin == "autonomous")
			"player":
				match_filter = (origin == "player")
			"resonance":
				match_filter = (category == "resonance")
			"energy":
				match_filter = (category == "energy")
			"insight":
				match_filter = (origin == "insight")
			"bookmarked":
				match_filter = is_marked
			_:
				match_filter = true

		if not match_filter:
			continue

		out.append(ev.duplicate(true))
		if out.size() >= limit:
			break
	return out


static func get_autonomous_highlights(state: UniverseState, limit: int = 5) -> Array[Dictionary]:
	return query_events(state, "autonomous", "", false, limit)


static func toggle_bookmark(state: UniverseState, event_id: String) -> bool:
	if state == null or event_id == "":
		return false
	for ev in state.history:
		if String(ev.get("event_id", "")) == event_id:
			var next_state := not bool(ev.get("bookmarked", false))
			ev["bookmarked"] = next_state
			return next_state
	return false
