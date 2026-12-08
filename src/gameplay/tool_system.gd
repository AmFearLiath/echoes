class_name ToolSystem
extends RefCounted

## Echtes Gameplay-Werkzeug- & Kontextinteraktions-System fuer ECHOES.
## Verbindet die 5 Kernwerkzeuge (+ 2 freischaltbare Erweiterungsplaetze) sowie
## die direkten radialen Kontextaktionen an Manifestationen mit realen,
## typabhaengigen Simulationsreaktionen.

const TOOLS := [
	{
		"id": "scanner",
		"icon": "scanner_reticle",
		"name_key": "TOOL_SCANNER_NAME",
		"desc_key": "TOOL_SCANNER_DESC",
		"unlock_key": "ACT_UNLOCK_START",
		"accent": Color(0.32, 0.92, 1.0, 1.0),
		"requires_partner": false,
		"slot_index": 0,
	},
	{
		"id": "impulse",
		"icon": "impulse_wave",
		"name_key": "TOOL_IMPULSE_NAME",
		"desc_key": "TOOL_IMPULSE_DESC",
		"unlock_key": "ACT_UNLOCK_START",
		"accent": Color(0.68, 0.48, 1.0, 1.0),
		"requires_partner": false,
		"slot_index": 1,
	},
	{
		"id": "link_generator",
		"icon": "link_nodes",
		"name_key": "TOOL_LINK_NAME",
		"desc_key": "TOOL_LINK_DESC",
		"unlock_key": "TOOL_UNLOCK_LINK",
		"accent": Color(0.45, 0.85, 1.0, 1.0),
		"requires_partner": true,
		"slot_index": 2,
	},
	{
		"id": "stabilizer",
		"icon": "stabilizer_shield",
		"name_key": "TOOL_STABILIZER_NAME",
		"desc_key": "TOOL_STABILIZER_DESC",
		"unlock_key": "TOOL_UNLOCK_STABILIZER",
		"accent": Color(0.36, 0.94, 0.72, 1.0),
		"requires_partner": false,
		"slot_index": 3,
	},
	{
		"id": "manipulator",
		"icon": "manipulator_vortex",
		"name_key": "TOOL_MANIPULATOR_NAME",
		"desc_key": "TOOL_MANIPULATOR_DESC",
		"unlock_key": "TOOL_UNLOCK_MANIPULATOR",
		"accent": Color(0.86, 0.46, 0.98, 1.0),
		"requires_partner": false,
		"slot_index": 4,
	},
	{
		"id": "sector_probe",
		"icon": "spiral_expand",
		"name_key": "TOOL_PROBE_NAME",
		"desc_key": "TOOL_PROBE_DESC",
		"unlock_key": "TOOL_UNLOCK_PROBE",
		"accent": Color(0.46, 0.76, 1.0, 1.0),
		"requires_partner": false,
		"slot_index": 5,
	},
	{
		"id": "creation_catalyst",
		"icon": "spark_energy",
		"name_key": "TOOL_CATALYST_NAME",
		"desc_key": "TOOL_CATALYST_DESC",
		"unlock_key": "TOOL_UNLOCK_CATALYST",
		"accent": Color(1.0, 0.82, 0.42, 1.0),
		"requires_partner": false,
		"slot_index": 6,
	},
]


static func get_tool_spec(tool_id: String) -> Dictionary:
	for spec in TOOLS:
		if String(spec["id"]) == tool_id:
			return spec
	return {}


static func is_tool_unlocked(state: UniverseState, tool_id: String) -> bool:
	if state == null:
		return tool_id == "scanner" or tool_id == "impulse"
	match tool_id:
		"scanner", "impulse":
			return true
		"link_generator":
			return (
				state.has_insight("insight_first_observation")
				or state.has_onboarding_step("investigated_manifestation")
				or state.has_onboarding_step("tool_used_scanner")
				or state.relationships.size() >= 2
			)
		"stabilizer":
			return (
				state.has_insight("insight_first_intervention")
				or state.has_onboarding_step("applied_frequency_tune")
				or state.has_onboarding_step("tool_used_impulse")
				or state.unlocked_activities.has("sustain")
			)
		"manipulator":
			return (
				state.has_insight("insight_first_resonance")
				or state.has_insight("insight_first_intervention")
				or state.has_onboarding_step("inspected_relationship")
				or state.unlocked_activities.has("shape")
			)
		"sector_probe":
			return (
				state.unlocked_activities.has("expand")
				or state.expanded_sectors > 0
				or state.insights.size() >= 5
			)
		"creation_catalyst":
			return (
				state.expanded_sectors >= 2
				and state.insights.size() >= 8
			)
		_:
			return false


static func get_unlocked_tool_ids(state: UniverseState) -> Array[String]:
	var out: Array[String] = []
	for spec in TOOLS:
		var tid := String(spec["id"])
		if is_tool_unlocked(state, tid):
			out.append(tid)
	return out


static func get_tool_tier(state: UniverseState, tool_id: String) -> int:
	if state == null or not is_tool_unlocked(state, tool_id):
		return 0
	var count := 0
	for ev in state.history:
		var et := String(ev.get("event_type", ""))
		if tool_id == "scanner" and (et == "analyzed" or et == "tool_scan"):
			count += 1
		elif tool_id == "impulse" and (et == "player_intervention" or et == "tool_impulse"):
			count += 1
		elif tool_id == "link_generator" and (et == "player_link_created" or et == "player_shaping_align"):
			count += 1
		elif tool_id == "stabilizer" and et == "player_stabilization":
			count += 1
		elif tool_id == "manipulator" and (et == "tool_modulation" or et == "energy_channeled" or et == "manifestation_condensed"):
			count += 1
		elif tool_id == "sector_probe" and et == "sector_discovered":
			count += 1
		elif tool_id == "creation_catalyst" and et == "manifestation_condensed":
			count += 1
	return 2 if count >= 2 else 1


## Kontextabhaengige 5 radiale Direktaktionen rund um eine ausgewaehlte Manifestation.
## Reihenfolge (im Uhrzeigersinn ab 12 Uhr):
##   Top: Untersuchen | Rechts-Oben: Verbinden | Rechts-Unten: Modulieren/Stabilisieren
##   Links-Unten: Impuls | Links-Oben: Scannen
static func get_context_actions(state: UniverseState, instance_id: String, defs: DefinitionRepository) -> Array[Dictionary]:
	var inst := state.get_instance(instance_id) if state != null else null
	if inst == null:
		return []

	var def_data := defs.get_definition(inst.definition_id) if defs != null else {}
	var profile := VisualProfileRegistry.resolve_profile_id(def_data)
	var is_analyzed := inst.knowledge_status == "KNOWLEDGE_ANALYZED"
	var needs_stabilize := inst.stability < 0.68 or profile == "profile_unknown_anomaly"

	var bottom_right_id := "stabilize" if needs_stabilize else "modulate"
	var bottom_right_icon := "stabilizer_shield" if needs_stabilize else "sliders_modulate"
	var bottom_right_key := "CTX_STABILIZE" if needs_stabilize else "CTX_MODULATE"
	var bottom_right_unlocked := is_tool_unlocked(state, "stabilizer") if needs_stabilize else is_tool_unlocked(state, "manipulator")
	var bottom_right_unlock_key := "TOOL_UNLOCK_STABILIZER" if needs_stabilize else "TOOL_UNLOCK_MANIPULATOR"

	return [
		{
			"id": "investigate",
			"angle_deg": -90.0,
			"icon": "eye_observe",
			"label_key": "CTX_INVESTIGATE",
			"unlocked": true,
			"unlock_key": "ACT_UNLOCK_START",
			"recommended": not is_analyzed,
		},
		{
			"id": "connect",
			"angle_deg": -18.0,
			"icon": "link_nodes",
			"label_key": "CTX_CONNECT",
			"unlocked": is_tool_unlocked(state, "link_generator"),
			"unlock_key": "TOOL_UNLOCK_LINK",
			"recommended": is_analyzed and state.relationships.is_empty(),
		},
		{
			"id": bottom_right_id,
			"angle_deg": 48.0,
			"icon": bottom_right_icon,
			"label_key": bottom_right_key,
			"unlocked": bottom_right_unlocked,
			"unlock_key": bottom_right_unlock_key,
			"recommended": needs_stabilize and bottom_right_unlocked,
		},
		{
			"id": "impulse",
			"angle_deg": 132.0,
			"icon": "impulse_wave",
			"label_key": "CTX_IMPULSE",
			"unlocked": is_tool_unlocked(state, "impulse"),
			"unlock_key": "ACT_UNLOCK_START",
			"recommended": is_analyzed and not state.has_onboarding_step("applied_frequency_tune"),
		},
		{
			"id": "scan",
			"angle_deg": 198.0,
			"icon": "scanner_reticle",
			"label_key": "CTX_SCAN",
			"unlocked": is_tool_unlocked(state, "scanner"),
			"unlock_key": "ACT_UNLOCK_START",
			"recommended": not is_analyzed,
		},
	]


## Kontextbezogene Hauptinteraktionen fuer das rechte Informationspanel.
static func get_panel_interactions(state: UniverseState, instance_id: String, defs: DefinitionRepository) -> Array[Dictionary]:
	var inst := state.get_instance(instance_id) if state != null else null
	if inst == null:
		return []

	var def_data := defs.get_definition(inst.definition_id) if defs != null else {}
	var profile := VisualProfileRegistry.resolve_profile_id(def_data)
	var is_analyzed := inst.knowledge_status == "KNOWLEDGE_ANALYZED"
	var has_partner := state.instances.size() >= 2

	var items: Array[Dictionary] = []

	if not is_analyzed:
		items.append({
			"id": "scan",
			"icon": "scanner_reticle",
			"label_key": "PANEL_ACT_SCAN",
			"primary": true,
			"unlocked": true,
			"unlock_key": "",
		})

	items.append({
		"id": "impulse",
		"icon": "impulse_wave",
		"label_key": "PANEL_ACT_IMPULSE",
		"primary": is_analyzed,
		"unlocked": is_tool_unlocked(state, "impulse"),
		"unlock_key": "ACT_UNLOCK_START",
	})

	items.append({
		"id": "connect",
		"icon": "link_nodes",
		"label_key": "PANEL_ACT_CONNECT",
		"primary": false,
		"unlocked": has_partner and is_tool_unlocked(state, "link_generator"),
		"unlock_key": "TOOL_UNLOCK_LINK",
	})

	items.append({
		"id": "feed_energy",
		"icon": "spark_energy",
		"label_key": "PANEL_ACT_FEED_ENERGY",
		"primary": false,
		"unlocked": has_partner and is_tool_unlocked(state, "manipulator"),
		"unlock_key": "TOOL_UNLOCK_MANIPULATOR",
	})

	if inst.stability < 0.72 or profile == "profile_unknown_anomaly":
		items.append({
			"id": "stabilize",
			"icon": "stabilizer_shield",
			"label_key": "PANEL_ACT_STABILIZE",
			"primary": false,
			"unlocked": is_tool_unlocked(state, "stabilizer"),
			"unlock_key": "TOOL_UNLOCK_STABILIZER",
		})
	else:
		items.append({
			"id": "modulate",
			"icon": "sliders_modulate",
			"label_key": "PANEL_ACT_MODULATE",
			"primary": false,
			"unlocked": is_tool_unlocked(state, "manipulator"),
			"unlock_key": "TOOL_UNLOCK_MANIPULATOR",
		})

	return items


## Qualitative Zustands-Pills (z. B. [Harmonisch] [Stabil] [Reaktiv]) fuer die normale Spieleransicht.
static func get_trait_pills(inst: ManifestationInstance, state: UniverseState, defs: DefinitionRepository) -> Array[Dictionary]:
	if inst == null:
		return []
	var pills: Array[Dictionary] = []

	# 1. Resonanz- / Harmonie-Qualitaet
	var rels := state.get_relationships_for(inst.instance_id) if state != null else []
	var avg_harmony := 0.0
	if not rels.is_empty():
		for r in rels:
			avg_harmony += float(r.get("harmony", 0.6))
		avg_harmony /= float(rels.size())
	if avg_harmony >= 0.68 or inst.resonance >= 0.72:
		pills.append({"key": "TRAIT_HARMONIC", "tone": "teal"})
	elif avg_harmony > 0.0 and avg_harmony < 0.45:
		pills.append({"key": "TRAIT_DISSONANT", "tone": "amber"})
	else:
		pills.append({"key": "TRAIT_PULSING", "tone": "cyan"})

	# 2. Stabilitaet
	if inst.stability >= 0.76:
		pills.append({"key": "TRAIT_STABLE", "tone": "cyan"})
	elif inst.stability >= 0.52:
		pills.append({"key": "TRAIT_DYNAMIC", "tone": "violet"})
	else:
		pills.append({"key": "TRAIT_UNSTABLE", "tone": "amber"})

	# 3. Charakter / Reaktivitaet (manifestationstyp- & energiebasiert)
	var def_data := defs.get_definition(inst.definition_id) if defs != null else {}
	var profile := VisualProfileRegistry.resolve_profile_id(def_data)
	if profile == "profile_unknown_anomaly":
		pills.append({"key": "TRAIT_ANOMALOUS", "tone": "magenta"})
	elif profile == "profile_stellar_phenomenon":
		pills.append({"key": "TRAIT_RADIANT", "tone": "amber"})
	elif profile == "profile_matter_formation":
		pills.append({"key": "TRAIT_CONDENSED", "tone": "teal"})
	elif inst.energy_potential >= 110.0:
		pills.append({"key": "TRAIT_ENERGETIC", "tone": "violet"})
	else:
		pills.append({"key": "TRAIT_REACTIVE", "tone": "violet"})

	return pills


## Ermittelt die 3-stufige Entwicklungsphase einer Manifestation fuer den Bereich "Beobachtung".
static func get_evolution_stage(inst: ManifestationInstance, state: UniverseState) -> int:
	if inst == null:
		return 0
	var rel_count := state.get_relationships_for(inst.instance_id).size() if state != null else 0
	var analyzed := inst.knowledge_status == "KNOWLEDGE_ANALYZED"
	if analyzed and rel_count >= 1 and (inst.resonance >= 0.78 or inst.coherence >= 0.84):
		return 2
	if analyzed or rel_count >= 1 or inst.resonance >= 0.55:
		return 1
	return 0
