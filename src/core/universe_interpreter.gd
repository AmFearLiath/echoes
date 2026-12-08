class_name UniverseInterpreter
extends RefCounted

## Uebersetzt reale Simulationsdaten in verstaendliche, atmosphaerische Spielersprache (P1.1).
## Alle Aussagen beruhen streng auf nachvollziehbaren Schwellenwerten der echten Simulation.
## Trennt sauber zwischen Spieleransicht und optionalen technischen Details.


## Liefert den lokalisierten Spielernamen einer Manifestation (niemals interne Roh-IDs).
static func get_instance_display_name(
	state: UniverseState,
	definitions: DefinitionRepository,
	loc: LocalizationService,
	instance_id: String
) -> String:
	if state == null or definitions == null or loc == null or instance_id == "":
		return ""
	var inst := state.get_instance(instance_id)
	if inst == null:
		return loc.tr_key("MANIF_UNKNOWN_NAME")
	var def_data := definitions.get_definition(inst.definition_id)
	var name_key := String(def_data.get("name_key", ""))
	if name_key == "":
		return loc.tr_key("MANIF_UNKNOWN_NAME")
	return loc.tr_key(name_key)


## Verstaendliche, schwellenwertbasierte Einordnung der 6 Manifestations-Eigenschaften.
static func interpret_property(prop_id: String, value: float, loc: LocalizationService) -> Dictionary:
	match prop_id:
		"frequency_hz":
			var ratio := clampf((value - 0.20) / 1.25, 0.0, 1.0)
			if value < 0.45:
				return {"label": loc.tr_key("INTERP_FREQ_LOW"), "ratio": ratio, "tone": "calm"}
			if value <= 0.90:
				return {"label": loc.tr_key("INTERP_FREQ_BALANCED"), "ratio": ratio, "tone": "good"}
			return {"label": loc.tr_key("INTERP_FREQ_HIGH"), "ratio": ratio, "tone": "vivid"}
		"resonance":
			var ratio := clampf(value, 0.0, 1.0)
			if value >= 0.88:
				return {"label": loc.tr_key("INTERP_RES_PEAK"), "ratio": ratio, "tone": "peak"}
			if value >= 0.70:
				return {"label": loc.tr_key("INTERP_RES_STRONG"), "ratio": ratio, "tone": "good"}
			if value >= 0.45:
				return {"label": loc.tr_key("INTERP_RES_MODERATE"), "ratio": ratio, "tone": "calm"}
			return {"label": loc.tr_key("INTERP_RES_WEAK"), "ratio": ratio, "tone": "warn"}
		"stability":
			var ratio := clampf(value, 0.0, 1.0)
			if value >= 0.75:
				return {"label": loc.tr_key("INTERP_STAB_STEADY"), "ratio": ratio, "tone": "good"}
			if value >= 0.55:
				return {"label": loc.tr_key("INTERP_STAB_WAVERING"), "ratio": ratio, "tone": "calm"}
			return {"label": loc.tr_key("INTERP_STAB_UNREST"), "ratio": ratio, "tone": "warn"}
		"intensity":
			var ratio := clampf(value, 0.0, 1.0)
			if value >= 0.75:
				return {"label": loc.tr_key("INTERP_INT_RADIANT"), "ratio": ratio, "tone": "peak"}
			if value >= 0.45:
				return {"label": loc.tr_key("INTERP_INT_VIVID"), "ratio": ratio, "tone": "good"}
			return {"label": loc.tr_key("INTERP_INT_GENTLE"), "ratio": ratio, "tone": "calm"}
		"coherence":
			var ratio := clampf(value, 0.0, 1.0)
			if value >= 0.80:
				return {"label": loc.tr_key("INTERP_COH_HIGH"), "ratio": ratio, "tone": "good"}
			if value >= 0.55:
				return {"label": loc.tr_key("INTERP_COH_ORDERED"), "ratio": ratio, "tone": "calm"}
			return {"label": loc.tr_key("INTERP_COH_LOOSE"), "ratio": ratio, "tone": "warn"}
		"energy_potential":
			var ratio := clampf(value / 150.0, 0.0, 1.0)
			if value >= 100.0:
				return {"label": loc.tr_key("INTERP_ENERGY_HIGH"), "ratio": ratio, "tone": "peak"}
			if value >= 50.0:
				return {"label": loc.tr_key("INTERP_ENERGY_MEDIUM"), "ratio": ratio, "tone": "good"}
			return {"label": loc.tr_key("INTERP_ENERGY_LOW"), "ratio": ratio, "tone": "warn"}
	return {"label": "", "ratio": 0.5, "tone": "calm"}


## Bildet eine lebendige Ein-Satz-Zusammenfassung aus realen Simulationswerten & Beziehungen.
static func describe_manifestation_overview(
	inst: ManifestationInstance,
	state: UniverseState,
	definitions: DefinitionRepository,
	loc: LocalizationService
) -> String:
	if inst == null or state == null or loc == null:
		return ""
	var stab_part := loc.tr_key("SUMMARY_STAB_STEADY") if inst.stability >= 0.75 else loc.tr_key("SUMMARY_STAB_WAVERING")
	var res_part := loc.tr_key("SUMMARY_RES_STRONG") if inst.resonance >= 0.72 else loc.tr_key("SUMMARY_RES_CALM")
	var rels := state.get_relationships_for(inst.instance_id)
	if rels.is_empty():
		return loc.tr_key("SUMMARY_OVERVIEW_SOLO", [stab_part, res_part])
	var rel: Dictionary = rels[0]
	var partner_id := String(rel["target_id"]) if String(rel["source_id"]) == inst.instance_id else String(rel["source_id"])
	var partner_name := get_instance_display_name(state, definitions, loc, partner_id)
	return loc.tr_key("SUMMARY_OVERVIEW_LINKED", [stab_part, res_part, partner_name])


## Beschreibt die reale Qualitaet einer Resonanzbeziehung in verstaendlicher Sprache.
static func describe_relationship_quality(rel: Dictionary, loc: LocalizationService) -> Dictionary:
	var strength := float(rel.get("strength", 0.5))
	var harmony := float(rel.get("harmony", 0.5))
	var pattern := String(rel.get("pattern_state", "active"))
	if pattern == "weakening" or strength < ResonanceSystem.DISSOLUTION_STRENGTH_THRESHOLD:
		return {
			"badge": loc.tr_key("REL_QUALITY_WEAKENING"),
			"explain": loc.tr_key("REL_EXPLAIN_WEAKENING"),
			"tone": "warn",
		}
	if harmony >= 0.82 and strength >= 0.72:
		return {
			"badge": loc.tr_key("REL_QUALITY_HARMONIC"),
			"explain": loc.tr_key("REL_EXPLAIN_HARMONIC"),
			"tone": "peak",
		}
	if harmony >= 0.48:
		return {
			"badge": loc.tr_key("REL_QUALITY_BALANCED"),
			"explain": loc.tr_key("REL_EXPLAIN_BALANCED"),
			"tone": "good",
		}
	return {
		"badge": loc.tr_key("REL_QUALITY_STRAINED"),
		"explain": loc.tr_key("REL_EXPLAIN_STRAINED"),
		"tone": "warn",
	}


## Ehrliche, nicht-versprechende Erwartungsvorschau fuer die Frequenzabstimmung.
static func describe_tuning_preview(
	preview_freq: float,
	inst: ManifestationInstance,
	state: UniverseState,
	definitions: DefinitionRepository,
	loc: LocalizationService
) -> Dictionary:
	if inst == null or state == null or loc == null:
		return {"quality_key": "HARMONY_MODERATE", "tone": "calm", "explanation": ""}

	var best_partner_id := ""
	var best_harmony := -1.0
	var current_harmony := -1.0
	for other_id in state.instances.keys():
		if String(other_id) == inst.instance_id:
			continue
		var other: ManifestationInstance = state.instances[other_id]
		if ResonanceSystem.compute_spatial_factor(inst.position, other.position) <= 0.0:
			continue
		var h := ResonanceSystem.compute_frequency_harmony(preview_freq, other.frequency_hz)
		if h > best_harmony:
			best_harmony = h
			best_partner_id = String(other_id)
			current_harmony = ResonanceSystem.compute_frequency_harmony(inst.frequency_hz, other.frequency_hz)

	if best_partner_id == "":
		return {
			"quality_key": "HARMONY_MODERATE",
			"tone": "calm",
			"explanation": loc.tr_key("INFLUENCE_EXPECT_SOLO"),
		}

	var partner_name := get_instance_display_name(state, definitions, loc, best_partner_id)
	var existing_rel := state.get_relationship_between(inst.instance_id, best_partner_id)
	if best_harmony >= 0.82:
		var exp_key := "INFLUENCE_EXPECT_STRENGTHEN" if not existing_rel.is_empty() else "INFLUENCE_EXPECT_FORM"
		return {
			"quality_key": "HARMONY_STRONG",
			"tone": "peak",
			"explanation": loc.tr_key(exp_key, [partner_name]),
		}
	if best_harmony >= 0.48:
		var exp_key := "INFLUENCE_EXPECT_MODERATE_UP" if best_harmony > current_harmony + 0.04 else "INFLUENCE_EXPECT_MODERATE"
		return {
			"quality_key": "HARMONY_MODERATE",
			"tone": "good",
			"explanation": loc.tr_key(exp_key, [partner_name]),
		}
	var dis_key := "INFLUENCE_EXPECT_WEAKEN" if not existing_rel.is_empty() else "INFLUENCE_EXPECT_DISSONANT"
	return {
		"quality_key": "HARMONY_DISSONANT",
		"tone": "warn",
		"explanation": loc.tr_key(dis_key, [partner_name]),
	}


## Erzeugt aus echten Vorher/Nachher-Simulationswerten eine klare kausale Rueckmeldung.
static func describe_intervention_outcome(
	tune_result: Dictionary,
	state: UniverseState,
	definitions: DefinitionRepository,
	loc: LocalizationService
) -> String:
	if tune_result.is_empty() or not bool(tune_result.get("ok", false)):
		return ""
	var partner_id := String(tune_result.get("partner_id", ""))
	var partner_name := get_instance_display_name(state, definitions, loc, partner_id)
	var before_s := float(tune_result.get("before_strength", -1.0))
	var after_s := float(tune_result.get("after_strength", -1.0))
	var before_h := float(tune_result.get("before_harmony", -1.0))
	var after_h := float(tune_result.get("after_harmony", -1.0))

	if partner_name != "" and before_s >= 0.0 and after_s >= 0.0:
		if (after_s - before_s) >= 0.03 or (after_h - before_h) >= 0.08:
			return loc.tr_key("OUTCOME_STRENGTHENED", [partner_name])
		if (before_s - after_s) >= 0.08 or after_h < 0.35:
			return loc.tr_key("OUTCOME_WEAKENED", [partner_name])
		return loc.tr_key("OUTCOME_SHIFTED_LINKED", [partner_name])
	if partner_name != "" and after_h >= 0.84:
		return loc.tr_key("OUTCOME_HARMONY_ALIGNED", [partner_name])
	return loc.tr_key("OUTCOME_FREQ_ADJUSTED")


## Liefert eine verstaendliche Kurz-Erklaerung fuer jede Manifestations-Eigenschaft (P1.3).
static func get_property_explanation(prop_id: String, loc: LocalizationService) -> String:
	if loc == null:
		return ""
	match prop_id:
		"frequency_hz":
			return loc.tr_key("PROP_EXPLAIN_FREQUENCY")
		"resonance":
			return loc.tr_key("PROP_EXPLAIN_RESONANCE")
		"stability":
			return loc.tr_key("PROP_EXPLAIN_STABILITY")
		"intensity":
			return loc.tr_key("PROP_EXPLAIN_INTENSITY")
		"coherence":
			return loc.tr_key("PROP_EXPLAIN_COHERENCE")
		"energy_potential":
			return loc.tr_key("PROP_EXPLAIN_ENERGY")
	return ""


## Kategorisiert Ereignisse fuer klare Unterscheidung in Verlauf & Chronik (Aufgabe G / P1.3).
static func classify_event(ev_type: String) -> String:
	match ev_type:
		"player_intervention", "player_shaping", "player_stabilization", "experiment_completed", "sector_discovered", "manifestation_condensed", "tool_impulse", "tool_modulation":
			return "player"
		"insight_unlocked", "analyzed", "activity_unlocked", "tool_scan", "goal_completed":
			return "insight"
		"relationship_formed", "relationship_strengthened", "relationship_weakened", "relationship_dissolved", "coupling_surge", "player_link_created", "player_link_dissolved":
			return "resonance"
		"energy_flow_started", "energy_flow_reversed", "energy_flow_interrupted", "energy_channeled":
			return "energy_flow"
		_:
			return "autonomous"


## Entscheidet, ob ein Ereignis fuer die ruhige Spieleransicht relevant ist
## (filtert permanente Kleinst-Oszillationen heraus, waehrend Technische Details alles zeigen).
static func is_player_significant_event(ev: Dictionary) -> bool:
	var ev_type := String(ev.get("event_type", ""))
	if ev_type == "resonance_shift":
		var delta := absf(float(ev.get("payload", {}).get("delta", 0.0)))
		return delta >= 0.095
	return true


## Formatiert ein Ereignis semantisch verstaendlich fuer Spieler (plus optionale technische Details).
static func format_event_text(
	ev: Dictionary,
	state: UniverseState,
	definitions: DefinitionRepository,
	loc: LocalizationService,
	include_technical: bool = false
) -> String:
	var ev_type := String(ev.get("event_type", ""))
	var payload: Dictionary = ev.get("payload", {})
	var inst_id := String(ev.get("instance_id", ""))
	var inst_name := get_instance_display_name(state, definitions, loc, inst_id)
	var partner_id := String(payload.get("partner_id", payload.get("target_id", payload.get("donor_id", ""))))
	var partner_name := get_instance_display_name(state, definitions, loc, partner_id)

	var text := ""
	match ev_type:
		"player_intervention":
			text = loc.tr_key("SEM_HIST_PLAYER_TUNED", [inst_name])
			if include_technical and payload.has("old_frequency") and payload.has("new_frequency"):
				text += " (%s → %s Hz)" % [
					loc.format_decimal(float(payload["old_frequency"]), 3),
					loc.format_decimal(float(payload["new_frequency"]), 3),
				]
		"player_shaping":
			text = loc.tr_key("SEM_HIST_SHAPED_ALIGN", [inst_name, partner_name])
		"manifestation_condensed":
			text = loc.tr_key("SEM_HIST_CONDENSED", [inst_name, partner_name])
		"player_stabilization":
			text = loc.tr_key("SEM_HIST_STABILIZED", [inst_name])
		"sector_discovered":
			text = loc.tr_key("SEM_HIST_SECTOR_DISCOVERED", [inst_name])
		"experiment_completed":
			var outcome := String(payload.get("outcome", "surprising"))
			var out_label := loc.tr_key("EXP_OUTCOME_%s" % outcome.to_upper())
			text = loc.tr_key("SEM_HIST_EXPERIMENT", [inst_name, out_label])
		"activity_unlocked":
			var act_spec := ActivityProgressionSystem.get_spec(String(payload.get("activity_id", "")))
			var act_label := loc.tr_key(String(act_spec.get("key", "ACTIVITY_OBSERVE")))
			text = loc.tr_key("SEM_HIST_ACTIVITY_UNLOCKED", [act_label])
		"insight_unlocked":
			var ins_id := String(payload.get("insight_id", ""))
			var ins_def := InsightSystem.get_definition(ins_id)
			var title := loc.tr_key(String(ins_def.get("title_key", "STATUS_KNOWLEDGE")))
			text = loc.tr_key("SEM_HIST_INSIGHT", [title])
		"analyzed", "tool_scan":
			text = loc.tr_key("SEM_HIST_ANALYZED", [inst_name])
		"tool_impulse":
			text = loc.tr_key("SEM_HIST_TOOL_IMPULSE", [inst_name])
		"player_link_created":
			text = loc.tr_key("SEM_HIST_LINK_CREATED", [inst_name, partner_name])
		"player_link_dissolved":
			text = loc.tr_key("SEM_HIST_LINK_DISSOLVED", [inst_name, partner_name])
		"energy_channeled":
			text = loc.tr_key("SEM_HIST_ENERGY_CHANNELED", [partner_name, inst_name])
		"tool_modulation":
			text = loc.tr_key("SEM_HIST_TOOL_MODULATED", [inst_name])
		"goal_completed":
			var g_title := loc.tr_key(String(payload.get("title_key", "GOAL_1_TITLE")))
			text = loc.tr_key("SEM_HIST_GOAL_DONE", [g_title])
		"relationship_formed":
			text = loc.tr_key("SEM_HIST_REL_FORMED", [inst_name, partner_name])
		"relationship_strengthened", "coupling_surge":
			text = loc.tr_key("SEM_HIST_REL_STRENGTHENED", [inst_name, partner_name])
			if include_technical and payload.has("strength"):
				text += " (%s)" % loc.format_decimal(float(payload["strength"]), 3)
		"relationship_weakened":
			text = loc.tr_key("SEM_HIST_REL_WEAKENED", [inst_name, partner_name])
			if include_technical and payload.has("strength"):
				text += " (%s)" % loc.format_decimal(float(payload["strength"]), 3)
		"relationship_dissolved":
			text = loc.tr_key("SEM_HIST_REL_DISSOLVED", [inst_name, partner_name])
		"energy_flow_started":
			text = loc.tr_key("SEM_HIST_FLOW_STARTED", [inst_name, partner_name])
			if include_technical and payload.has("rate_per_sec"):
				text += " (%s/s)" % loc.format_decimal(float(payload["rate_per_sec"]), 2)
		"energy_flow_reversed":
			text = loc.tr_key("SEM_HIST_FLOW_REVERSED", [inst_name, partner_name])
		"energy_flow_interrupted":
			text = loc.tr_key("SEM_HIST_FLOW_INTERRUPTED", [inst_name, partner_name])
		"state_transition":
			var to_label := loc.tr_key(String(payload.get("to", "")))
			text = loc.tr_key("SEM_HIST_STATE_CHANGE", [inst_name, to_label])
		"resonance_shift":
			var d_val := float(payload.get("delta", 0.0))
			text = loc.tr_key("SEM_HIST_RES_UP" if d_val >= 0.0 else "SEM_HIST_RES_DOWN", [inst_name])
			if include_technical and payload.has("resonance"):
				text += " (%s)" % loc.format_decimal(float(payload["resonance"]), 3)
		"initialized":
			text = loc.tr_key("SEM_HIST_INITIALIZED", [inst_name])
		_:
			text = loc.tr_key(String(ev.get("summary_key", "")))
	return text
