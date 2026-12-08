class_name ExperimentSystem
extends RefCounted

## Kontrolliertes Experimentiersystem fuer ECHOES (P1.3 – Aktivitaetsbereich "Experimentieren").
## Fuehrt echte Hypothesen-Experimente direkt ueber die unveraenderte Simulation aus:
## Vorher-Snapshot -> gezielter Eingriff -> Auswertung ueber reale Simulationsticks ->
## ehrliches Ergebnis (bestaetigt / widerlegt / ueberraschend) + dauerhafte Protokollierung.

const EVAL_TICKS := 15
const MAX_STORED_EXPERIMENTS := 24

const HYPOTHESES := [
	{
		"id": "hyp_strengthen_resonance",
		"title_key": "EXP_HYP_STRENGTHEN_TITLE",
		"desc_key": "EXP_HYP_STRENGTHEN_DESC",
	},
	{
		"id": "hyp_test_boundary",
		"title_key": "EXP_HYP_BOUNDARY_TITLE",
		"desc_key": "EXP_HYP_BOUNDARY_DESC",
	},
	{
		"id": "hyp_accelerate_flow",
		"title_key": "EXP_HYP_FLOW_TITLE",
		"desc_key": "EXP_HYP_FLOW_DESC",
	},
]


static func get_hypothesis_spec(hyp_id: String) -> Dictionary:
	for h in HYPOTHESES:
		if String(h["id"]) == hyp_id:
			return h
	return HYPOTHESES[0]


static func capture_snapshot(state: UniverseState, subject_id: String, partner_id: String) -> Dictionary:
	var snap := {
		"frequency_hz": 0.0,
		"partner_frequency_hz": 0.0,
		"harmony": 0.0,
		"strength": 0.0,
		"flow_rate": 0.0,
		"stability": 0.0,
		"coherence": 0.0,
		"has_link": false,
	}
	if state == null:
		return snap
	var subj := state.get_instance(subject_id)
	if subj == null:
		return snap
	snap["frequency_hz"] = snappedf(subj.frequency_hz, 0.001)
	snap["stability"] = snappedf(subj.stability, 0.001)
	snap["coherence"] = snappedf(subj.coherence, 0.001)

	var resolved_partner := partner_id
	if resolved_partner == "":
		var rels := state.get_relationships_for(subject_id)
		if not rels.is_empty():
			var r0: Dictionary = rels[0]
			resolved_partner = String(r0["target_id"]) if String(r0["source_id"]) == subject_id else String(r0["source_id"])

	var part := state.get_instance(resolved_partner)
	if part != null:
		snap["partner_frequency_hz"] = snappedf(part.frequency_hz, 0.001)
		snap["harmony"] = snappedf(ResonanceSystem.compute_frequency_harmony(subj.frequency_hz, part.frequency_hz), 0.001)
		var rel := state.get_relationship_between(subject_id, resolved_partner)
		if not rel.is_empty():
			snap["has_link"] = true
			snap["strength"] = snappedf(float(rel.get("strength", 0.0)), 0.001)
			snap["harmony"] = snappedf(float(rel.get("harmony", snap["harmony"])), 0.001)
			var rel_id := String(rel.get("relationship_id", ""))
			for fl in state.energy_flows:
				if String(fl.get("relationship_id", "")) == rel_id and String(fl.get("state", "")) == "active":
					snap["flow_rate"] = snappedf(float(fl.get("rate_per_sec", 0.0)), 0.001)
					break
	return snap


static func register_experiment(
	state: UniverseState,
	subject_id: String,
	partner_id: String,
	hypothesis_id: String,
	target_freq: float,
	before_snap: Dictionary,
	trigger_event_id: String
) -> Dictionary:
	var exp_id := state.generate_next_experiment_id()
	var rec := {
		"experiment_id": exp_id,
		"subject_id": subject_id,
		"partner_id": partner_id,
		"hypothesis_key": hypothesis_id,
		"target_freq": snappedf(target_freq, 0.001),
		"before_snapshot": before_snap.duplicate(true),
		"after_snapshot": {},
		"outcome": "running",
		"created_at_sim_time": snappedf(state.sim_time, 0.01),
		"completed_at_sim_time": -1.0,
		"start_tick": state.tick_count,
		"trigger_event_id": trigger_event_id,
	}
	state.experiments.append(rec)
	if state.experiments.size() > MAX_STORED_EXPERIMENTS:
		state.experiments.pop_front()
	return rec


## Wertet laufende Experimente nach realen Simulationsticks aus (O(aktive Experimente)).
static func evaluate_running_experiments(state: UniverseState) -> Array[Dictionary]:
	var completed: Array[Dictionary] = []
	if state == null or state.experiments.is_empty():
		return completed

	for rec in state.experiments:
		if String(rec.get("outcome", "")) != "running":
			continue
		var elapsed_ticks := state.tick_count - int(rec.get("start_tick", 0))
		if elapsed_ticks < EVAL_TICKS:
			continue

		var subj_id := String(rec.get("subject_id", ""))
		var part_id := String(rec.get("partner_id", ""))
		var hyp := String(rec.get("hypothesis_key", "hyp_strengthen_resonance"))
		var before_s: Dictionary = rec.get("before_snapshot", {})
		var after_s := capture_snapshot(state, subj_id, part_id)
		var outcome := _evaluate_hypothesis(hyp, before_s, after_s)

		rec["after_snapshot"] = after_s
		rec["outcome"] = outcome
		rec["completed_at_sim_time"] = snappedf(state.sim_time, 0.01)

		state.append_history(
			subj_id,
			"experiment_completed",
			"HIST_EXPERIMENT_COMPLETED",
			{
				"experiment_id": String(rec["experiment_id"]),
				"partner_id": part_id,
				"hypothesis_key": hyp,
				"outcome": outcome,
				"before_harmony": float(before_s.get("harmony", 0.0)),
				"after_harmony": float(after_s.get("harmony", 0.0)),
				"before_strength": float(before_s.get("strength", 0.0)),
				"after_strength": float(after_s.get("strength", 0.0)),
				"before_flow": float(before_s.get("flow_rate", 0.0)),
				"after_flow": float(after_s.get("flow_rate", 0.0)),
			},
			"player",
			"experiment",
			String(rec.get("trigger_event_id", ""))
		)
		completed.append(rec.duplicate(true))
	return completed


static func _evaluate_hypothesis(hyp: String, before_s: Dictionary, after_s: Dictionary) -> String:
	var b_h := float(before_s.get("harmony", 0.0))
	var a_h := float(after_s.get("harmony", 0.0))
	var b_s := float(before_s.get("strength", 0.0))
	var a_s := float(after_s.get("strength", 0.0))
	var b_f := float(before_s.get("flow_rate", 0.0))
	var a_f := float(after_s.get("flow_rate", 0.0))
	var b_link := bool(before_s.get("has_link", false))
	var a_link := bool(after_s.get("has_link", false))

	match hyp:
		"hyp_strengthen_resonance":
			if (not b_link and a_link) or (a_s - b_s) >= 0.025 or (a_h - b_h) >= 0.055 or (a_h >= 0.88 and a_s >= b_s - 0.01):
				return "confirmed"
			if (b_s - a_s) >= 0.06 or (b_h - a_h) >= 0.08:
				return "refuted"
			return "surprising"
		"hyp_test_boundary":
			if (b_link and not a_link) or (b_s - a_s) >= 0.06 or (b_h - a_h) >= 0.12 or a_h < 0.42:
				return "confirmed"
			if (a_s - b_s) >= 0.03 or (a_h - b_h) >= 0.06:
				return "refuted"
			return "surprising"
		"hyp_accelerate_flow":
			if (a_f - b_f) >= 0.04 or (b_f <= 0.005 and a_f > 0.02):
				return "confirmed"
			if (b_f - a_f) >= 0.05:
				return "refuted"
			return "surprising"
	return "surprising"
