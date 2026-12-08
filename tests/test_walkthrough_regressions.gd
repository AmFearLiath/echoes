class_name TestWalkthroughRegressions
extends RefCounted

## Fachliche Regressionstests abgeleitet aus den verbindlichen Simulationsdurchlaeufen:
## 1. SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md
## 2. SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md


static func run(t: TestRunner) -> void:
	print("[Suite] P1 Walkthrough Regressions (Walkthrough 1 & 2)")
	_run_walkthrough_1_first_resonance(t)
	_run_walkthrough_2_autonomous_system(t)


## Walkthrough 1: Vom ersten Echo ueber Resonanzentstehung zum bilanzierten Energiefluss.
static func _run_walkthrough_1_first_resonance(t: TestRunner) -> void:
	var h := WalkthroughHarness.new()
	h.create_empty_scenario("wt1_first_resonance", 100101)

	# Schritt 1: Erstes Echo A existiert bereits (unabhaengig vom Spieler) mit gebundenem Energiebestand.
	var echo_a := h.spawn_manifestation("echo_a", "fixture_resonance_node", Vector3(0.0, 0.0, 0.0), 115.0, 0.72, 0.0)
	t.assert_eq(echo_a.knowledge_status, "KNOWLEDGE_OBSERVED", "WT1: Echo A starts observed without forced classification")
	h.run_seconds(2.0)
	t.assert_eq(h.engine.state.relationships.size(), 0, "WT1: Single echo alone forms no resonance relationship")
	t.assert_near(echo_a.energy_potential, 115.0, 1e-6, "WT1: Single echo does not generate energy out of nothing")

	# Schritt 2: Zweite Manifestation Echo B kommt im lokalen Raum hinzu.
	var echo_b := h.spawn_manifestation("echo_b", "fixture_harmonic_echo", Vector3(3.6, 0.4, -1.2), 45.0, 0.70, 0.15)
	var total_energy_after_spawn := h.engine.state.get_total_energy_potential()

	# Schritt 3 & 4: Resonanzbeziehung entsteht autonom und stabilisiert sich als Muster.
	h.run_seconds(4.0)
	t.assert_eq(h.engine.state.relationships.size(), 1, "WT1: Resonance relationship emerges autonomously between Echo A and Echo B")
	t.assert_true(h.has_event("relationship_formed"), "WT1: Relationship emergence recorded in history")
	var rel: Dictionary = h.engine.state.relationships[0]
	t.assert_true(float(rel["strength"]) >= 0.55, "WT1: Emergent resonance pattern reaches sustained strength")

	# Schritt 5: Resonanz oeffnet gerichteten Energiefluss Echo A -> Echo B bei strikter Bilanz.
	t.assert_eq(h.engine.state.energy_flows.size(), 1, "WT1: Resonance enables directed energy flow")
	var flow: Dictionary = h.engine.state.energy_flows[0]
	t.assert_eq(String(flow["source_id"]), "echo_a", "WT1: Energy originates from identifiable source Echo A")
	t.assert_eq(String(flow["target_id"]), "echo_b", "WT1: Energy flows to identifiable sink Echo B")
	t.assert_true(h.has_event("energy_flow_started"), "WT1: Energy flow onset recorded in history")
	t.assert_true(echo_b.energy_potential > 45.0, "WT1: Sink Echo B actually absorbs transferred energy")
	t.assert_near(
		h.engine.state.get_total_energy_potential(),
		total_energy_after_spawn,
		1e-5,
		"WT1: Resonance opens transmission without creating new energy"
	)

	# Trennung von Spielerwissen und Simulationsrealitaet: Analyse veraendert keine Physikwerte.
	var freq_before := echo_a.frequency_hz
	var energy_before := echo_a.energy_potential
	h.engine.investigate_instance("echo_a")
	t.assert_eq(echo_a.knowledge_status, "KNOWLEDGE_ANALYZED", "WT1: Player investigation advances knowledge status")
	t.assert_near(echo_a.frequency_hz, freq_before, 1e-9, "WT1: Investigation leaves frequency untouched")
	t.assert_near(echo_a.energy_potential, energy_before, 1e-9, "WT1: Investigation leaves energy balance untouched")


## Walkthrough 2: Mehrere Manifestationen, Energiefluesse, Rueckkopplung & selbstregulierende Autonomie.
static func _run_walkthrough_2_autonomous_system(t: TestRunner) -> void:
	var h := WalkthroughHarness.new()
	h.create_empty_scenario("wt2_autonomous_microsystem", 200202)

	# 3-Knoten-Mikrosystem: Energiequelle (150), Resonanzvermittler (85), aufnehmende Formation (30).
	var reservoir := h.spawn_manifestation("wt2_reservoir", "fixture_resonance_node", Vector3(0.0, 0.0, 0.0), 150.0, 0.74, 0.0)
	var mediator := h.spawn_manifestation("wt2_mediator", "fixture_harmonic_echo", Vector3(3.8, 0.5, 0.0), 85.0, 0.72, 0.25)
	var formation := h.spawn_manifestation("wt2_formation", "fixture_harmonic_echo", Vector3(7.4, -0.3, 0.8), 30.0, 0.73, 0.50)

	var total_energy_start := h.engine.state.get_total_energy_potential()
	var formation_int_start := formation.intensity

	# Autonomer Lauf ohne jegliche Spielereingabe (zuerst 6s, dann weitere 19s = 25s gesamt)
	h.run_seconds(6.0)
	t.assert_true(h.engine.state.relationships.size() >= 2, "WT2: Autonomous microsystem forms multi-node resonance network")
	t.assert_true(h.engine.state.energy_flows.size() >= 2, "WT2: Multiple simultaneous directed energy flows become active")

	var early_flow_rate := 0.0
	for f in h.engine.state.energy_flows:
		early_flow_rate += float(f.get("rate_per_sec", 0.0))
	t.assert_true(early_flow_rate > 0.5, "WT2: Early autonomous system exhibits strong active energy throughput")

	# Weiterer autonomer Verlauf (19s): Rueckkopplung, Energieausgleich, keine Perpetuum-Mobile-Inflation.
	h.run_seconds(19.0)
	var late_flow_rate := 0.0
	for f in h.engine.state.energy_flows:
		late_flow_rate += float(f.get("rate_per_sec", 0.0))

	t.assert_near(
		h.engine.state.get_total_energy_potential(),
		total_energy_start,
		1e-4,
		"WT2: Autonomous microsystem conserves total energy strictly (no perpetual motion)"
	)
	t.assert_true(reservoir.energy_potential < 150.0, "WT2: Reservoir depletes measurably as energy flows outward")
	t.assert_true(formation.energy_potential > 30.0, "WT2: Receiving formation accumulates energy autonomously")
	t.assert_true(
		not is_equal_approx(formation.intensity, formation_int_start),
		"WT2: Energy inflow feeds back into receiving formation properties"
	)
	t.assert_true(
		late_flow_rate < early_flow_rate,
		"WT2: Energy throughput self-regulates downward as potential gradient narrows"
	)
	t.assert_true(
		h.engine.state.history.size() >= 6,
		"WT2: Autonomous microsystem produces rich chronological history without player input"
	)
