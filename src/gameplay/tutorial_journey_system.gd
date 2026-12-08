class_name TutorialJourneySystem
extends RefCounted

## Koordiniert die atmosphaerische Einfuehrung (THE SILENCE -> Erste Wahrnehmung),
## das gefuehrte Live-Action-Tutorial (6 Schritte) und abschaltbare kontextbezogene Hilfen.

const INTRO_BEATS := [
	{"duration": 2.2, "title_key": "INTRO_BEAT_1_TITLE", "body_key": "INTRO_BEAT_1_BODY"},
	{"duration": 2.4, "title_key": "INTRO_BEAT_2_TITLE", "body_key": "INTRO_BEAT_2_BODY"},
	{"duration": 2.6, "title_key": "INTRO_BEAT_3_TITLE", "body_key": "INTRO_BEAT_3_BODY"},
]

const TUTORIAL_STEPS := {
	"select_manifestation": {
		"index": 1,
		"total": 5,
		"title_key": "ONBOARD_SELECT_TITLE",
		"body_key": "ONBOARD_SELECT_TEXT",
	},
	"investigate_manifestation": {
		"index": 2,
		"total": 5,
		"title_key": "ONBOARD_INVESTIGATE_TITLE",
		"body_key": "ONBOARD_INVESTIGATE_TEXT",
	},
	"inspect_relationship": {
		"index": 3,
		"total": 5,
		"title_key": "ONBOARD_RELATIONSHIP_TITLE",
		"body_key": "ONBOARD_RELATIONSHIP_TEXT",
	},
	"tune_frequency": {
		"index": 4,
		"total": 5,
		"title_key": "ONBOARD_INFLUENCE_TITLE",
		"body_key": "ONBOARD_INFLUENCE_TEXT",
	},
	"observe_reaction": {
		"index": 5,
		"total": 5,
		"title_key": "ONBOARD_OBSERVE_TITLE",
		"body_key": "ONBOARD_OBSERVE_TEXT",
	},
}


static func get_step_info(step_id: String) -> Dictionary:
	return TUTORIAL_STEPS.get(step_id, {})


static func should_play_intro(state: UniverseState) -> bool:
	if state == null:
		return false
	if state.intro_completed or state.onboarding_dismissed:
		return false
	return state.tick_count <= 2 and state.insights.is_empty() and state.onboarding_steps.is_empty()


## Liefert genau einen dezenten kontextbezogenen Hinweis, wenn er zur aktuellen Situation passt
## (vollstaendig abschaltbar ueber hints_enabled).
static func get_contextual_hint(
	state: UniverseState,
	selected_id: String,
	hints_enabled: bool
) -> Dictionary:
	if not hints_enabled or state == null:
		return {}

	# 1. Ausgewaehlte Manifestation ist noch nicht untersucht -> Untersuchung vorschlagen
	if selected_id != "":
		var inst := state.get_instance(selected_id)
		if inst != null and inst.knowledge_status == "KNOWLEDGE_OBSERVED":
			return {
				"id": "hint_investigate_selected",
				"title_key": "CTX_HINT_INVESTIGATE_TITLE",
				"body_key": "CTX_HINT_INVESTIGATE_BODY",
				"action_activity": "investigate",
			}
		if inst != null and inst.stability < 0.68 and ActivityProgressionSystem.is_activity_unlocked(state, "sustain"):
			return {
				"id": "hint_stabilize_selected",
				"title_key": "CTX_HINT_STABILIZE_TITLE",
				"body_key": "CTX_HINT_STABILIZE_BODY",
				"action_activity": "sustain",
			}

	# 2. Instabile Manifestation irgendwo im Universum entdeckt
	if ActivityProgressionSystem.is_activity_unlocked(state, "sustain") and not state.has_insight("insight_structural_preservation"):
		for inst in state.instances.values():
			if inst.stability < 0.70:
				return {
					"id": "hint_unstable_detected",
					"title_key": "CTX_HINT_UNSTABLE_TITLE",
					"body_key": "CTX_HINT_UNSTABLE_BODY",
					"action_activity": "sustain",
				}

	# 3. Experimentieren frisch freigeschaltet, aber noch kein Experiment abgeschlossen
	if ActivityProgressionSystem.is_activity_unlocked(state, "experiment") and not state.has_insight("insight_controlled_experiment"):
		return {
			"id": "hint_try_experiment",
			"title_key": "CTX_HINT_EXPERIMENT_TITLE",
			"body_key": "CTX_HINT_EXPERIMENT_BODY",
			"action_activity": "experiment",
		}

	# 4. Erweitern verfuegbar und noch unerschlossene Sektoren vorhanden
	if ActivityProgressionSystem.is_activity_unlocked(state, "expand") and state.expanded_sectors == 0:
		return {
			"id": "hint_try_expand",
			"title_key": "CTX_HINT_EXPAND_TITLE",
			"body_key": "CTX_HINT_EXPAND_BODY",
			"action_activity": "expand",
		}

	return {}
