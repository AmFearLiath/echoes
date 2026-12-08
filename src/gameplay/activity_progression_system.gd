class_name ActivityProgressionSystem
extends RefCounted

## Verwaltet die organische Freischaltung der sieben verbindlichen Aktivitaetsbereiche
## sowie die 6-Phasen-Spielerreise – ausschliesslich auf Basis realer Erkenntnisse
## und Simulationszustaende (keine kuenstlichen XP- oder Levelsysteme).

const ACTIVITY_ORDER: Array[String] = [
	"observe",
	"investigate",
	"experiment",
	"influence",
	"shape",
	"sustain",
	"expand",
]

const ACTIVITY_SPECS := {
	"observe": {
		"id": "observe",
		"icon": "◉",
		"key": "ACTIVITY_OBSERVE",
		"desc_key": "ACT_DESC_OBSERVE",
		"hint_key": "ACT_HINT_OBSERVE",
		"unlock_key": "ACT_UNLOCK_START",
	},
	"investigate": {
		"id": "investigate",
		"icon": "⌕",
		"key": "ACTIVITY_INVESTIGATE",
		"desc_key": "ACT_DESC_INVESTIGATE",
		"hint_key": "ACT_HINT_INVESTIGATE",
		"unlock_key": "ACT_UNLOCK_START",
	},
	"experiment": {
		"id": "experiment",
		"icon": "⚗",
		"key": "ACTIVITY_EXPERIMENT",
		"desc_key": "ACT_DESC_EXPERIMENT",
		"hint_key": "ACT_HINT_EXPERIMENT",
		"unlock_key": "ACT_UNLOCK_EXPERIMENT",
	},
	"influence": {
		"id": "influence",
		"icon": "∿",
		"key": "ACTIVITY_INFLUENCE",
		"desc_key": "ACT_DESC_INFLUENCE",
		"hint_key": "ACT_HINT_INFLUENCE",
		"unlock_key": "ACT_UNLOCK_INFLUENCE",
	},
	"shape": {
		"id": "shape",
		"icon": "❖",
		"key": "ACTIVITY_SHAPE",
		"desc_key": "ACT_DESC_SHAPE",
		"hint_key": "ACT_HINT_SHAPE",
		"unlock_key": "ACT_UNLOCK_SHAPE",
	},
	"sustain": {
		"id": "sustain",
		"icon": "⛨",
		"key": "ACTIVITY_SUSTAIN",
		"desc_key": "ACT_DESC_SUSTAIN",
		"hint_key": "ACT_HINT_SUSTAIN",
		"unlock_key": "ACT_UNLOCK_SUSTAIN",
	},
	"expand": {
		"id": "expand",
		"icon": "⛶",
		"key": "ACTIVITY_EXPAND",
		"desc_key": "ACT_DESC_EXPAND",
		"hint_key": "ACT_HINT_EXPAND",
		"unlock_key": "ACT_UNLOCK_EXPAND",
	},
}

const JOURNEY_PHASES := [
	{"index": 1, "id": "phase_perception", "title_key": "JOURNEY_PHASE_1_TITLE", "desc_key": "JOURNEY_PHASE_1_DESC", "next_key": "JOURNEY_PHASE_1_NEXT"},
	{"index": 2, "id": "phase_understanding", "title_key": "JOURNEY_PHASE_2_TITLE", "desc_key": "JOURNEY_PHASE_2_DESC", "next_key": "JOURNEY_PHASE_2_NEXT"},
	{"index": 3, "id": "phase_interaction", "title_key": "JOURNEY_PHASE_3_TITLE", "desc_key": "JOURNEY_PHASE_3_DESC", "next_key": "JOURNEY_PHASE_3_NEXT"},
	{"index": 4, "id": "phase_shaping", "title_key": "JOURNEY_PHASE_4_TITLE", "desc_key": "JOURNEY_PHASE_4_DESC", "next_key": "JOURNEY_PHASE_4_NEXT"},
	{"index": 5, "id": "phase_responsibility", "title_key": "JOURNEY_PHASE_5_TITLE", "desc_key": "JOURNEY_PHASE_5_DESC", "next_key": "JOURNEY_PHASE_5_NEXT"},
	{"index": 6, "id": "phase_expansion", "title_key": "JOURNEY_PHASE_6_TITLE", "desc_key": "JOURNEY_PHASE_6_DESC", "next_key": "JOURNEY_PHASE_6_NEXT"},
]


static func get_spec(activity_id: String) -> Dictionary:
	return ACTIVITY_SPECS.get(activity_id, {})


static func is_activity_unlocked(state: UniverseState, activity_id: String) -> bool:
	if activity_id == "observe" or activity_id == "investigate":
		return true
	if state == null:
		return false
	if state.unlocked_activities.has(activity_id):
		return true
	return _meets_unlock_condition(state, activity_id)


static func _meets_unlock_condition(state: UniverseState, activity_id: String) -> bool:
	if state == null:
		return false
	match activity_id:
		"observe", "investigate":
			return true
		"influence":
			return state.has_insight("insight_first_observation") or state.has_insight("insight_first_intervention")
		"experiment":
			return (
				(state.has_insight("insight_first_observation") and state.has_insight("insight_first_resonance"))
				or state.has_insight("insight_controlled_experiment")
			)
		"shape":
			return (
				state.has_insight("insight_harmonic_amplification")
				or state.has_insight("insight_controlled_experiment")
				or state.has_insight("insight_harmonic_shaping")
			)
		"sustain":
			return (
				state.has_insight("insight_resonance_boundary")
				or state.has_insight("insight_structural_preservation")
				or _has_endangered_structure(state)
				or state.insights.size() >= 3
			)
		"expand":
			return (
				state.insights.size() >= 4
				or state.has_insight("insight_harmonic_shaping")
				or state.has_insight("insight_structural_preservation")
				or state.has_insight("insight_cosmic_expansion")
			)
	return false


static func _has_endangered_structure(state: UniverseState) -> bool:
	for inst in state.instances.values():
		if inst.stability < 0.72:
			return true
	for rel in state.relationships:
		if String(rel.get("pattern_state", "")) == "weakening" or float(rel.get("strength", 1.0)) < 0.35:
			return true
	return false


## Prueft alle 7 Bereiche gegen den realen Universumszustand und schaltet erfuellte dauerhaft frei.
static func evaluate_unlocks(state: UniverseState) -> Array[String]:
	var newly_unlocked: Array[String] = []
	if state == null:
		return newly_unlocked

	# Grundlegende Bereiche sicherstellen (stille Basis, kein Spam-Eintrag beim Start)
	for base_id in ["observe", "investigate"]:
		if not state.unlocked_activities.has(base_id):
			state.unlocked_activities.append(base_id)

	for act_id in ACTIVITY_ORDER:
		if state.unlocked_activities.has(act_id):
			continue
		if _meets_unlock_condition(state, act_id):
			state.unlocked_activities.append(act_id)
			newly_unlocked.append(act_id)
			state.append_history(
				"",
				"activity_unlocked",
				"HIST_ACTIVITY_UNLOCKED",
				{"activity_id": act_id},
				"insight",
				"insight",
				""
			)
	return newly_unlocked


## Berechnet die aktuelle Spielerreise-Phase (Phase I..VI) direkt aus realen thematischen Meilensteinen.
static func get_player_journey_phase(state: UniverseState) -> Dictionary:
	if state == null:
		return JOURNEY_PHASES[0]
	if state.expanded_sectors > 0 or state.has_insight("insight_cosmic_expansion"):
		return JOURNEY_PHASES[5]
	if is_activity_unlocked(state, "sustain") and (
		state.has_insight("insight_structural_preservation")
		or state.has_insight("insight_resonance_boundary")
		or state.has_insight("insight_harmonic_shaping")
	):
		return JOURNEY_PHASES[4]
	if is_activity_unlocked(state, "shape"):
		return JOURNEY_PHASES[3]
	if is_activity_unlocked(state, "experiment") or state.has_insight("insight_first_intervention"):
		return JOURNEY_PHASES[2]
	if state.has_insight("insight_first_observation"):
		return JOURNEY_PHASES[1]
	return JOURNEY_PHASES[0]
