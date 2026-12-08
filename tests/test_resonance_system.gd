class_name TestResonanceSystem
extends RefCounted

## Unit- und Systemtests fuer das eigenstaendige ResonanceSystem (P1 Aufgabe A):
## Entstehung, Verstaerkung, Abschwaechung, Aufloesung, Mehrfachbeziehungen,
## Frequenz-/Phasengrenzfaelle und Determinismus.


static func run(t: TestRunner) -> void:
	print("[Suite] P1 ResonanceSystem")

	var defs := DefinitionRepository.new()
	defs.load_from_file()
	var def_node := defs.get_definition("fixture_resonance_node")
	var def_echo := defs.get_definition("fixture_harmonic_echo")

	# 1. Grenzfaelle bei Frequenzharmonie & Phasenlage (inkl. 2:1-Oktavverhaeltnis)
	t.assert_near(ResonanceSystem.compute_frequency_harmony(0.70, 0.70), 1.0, 1e-6, "Identical frequencies yield harmony 1.0")
	t.assert_true(
		ResonanceSystem.compute_frequency_harmony(0.50, 1.00) > 0.95,
		"2:1 octave harmonic ratio yields high frequency harmony"
	)
	t.assert_true(
		ResonanceSystem.compute_frequency_harmony(0.25, 1.40) < 0.20,
		"Strongly dissonant frequencies yield very low harmony"
	)
	t.assert_near(ResonanceSystem.compute_phase_sync(0.0, 0.0), 1.0, 1e-6, "Aligned phase yields phase_sync 1.0")
	t.assert_near(ResonanceSystem.compute_phase_sync(0.0, PI), 0.0, 1e-6, "Opposite phase yields phase_sync 0.0")
	t.assert_near(ResonanceSystem.compute_frequency_harmony(0.0, 0.7), 0.0, 1e-6, "Zero frequency edge case safely returns 0.0")

	# 2. Entstehung einer neuen Resonanzbeziehung zwischen kompatiblen Manifestationen
	var eng_emerge := SimulationEngine.new(defs)
	eng_emerge.state = UniverseState.new()
	eng_emerge.state.seed = 10101
	var m_a := ManifestationInstance.create_from_definition("m_a", def_node, Vector3(0, 0, 0), 0.0)
	var m_b := ManifestationInstance.create_from_definition("m_b", def_echo, Vector3(3.5, 0, 0), 0.1)
	m_b.frequency_offset = 0.732 - 0.618 # gleiche Grundfrequenz -> hohe Harmonie
	m_b.frequency_hz = 0.732
	eng_emerge.state.add_instance(m_a)
	eng_emerge.state.add_instance(m_b)
	t.assert_eq(eng_emerge.state.relationships.size(), 0, "Starts with 0 relationships before emergence")

	eng_emerge.step_ticks(30) # 3.0s -> 3 Discovery-Scans
	t.assert_eq(eng_emerge.state.relationships.size(), 1, "ResonanceSystem autonomously forms new relationship")
	var formed_ev := _has_event_type(eng_emerge.state.history, "relationship_formed")
	t.assert_true(formed_ev, "Relationship formation is logged in history")

	# Raeumliche Grenze: zu weit entfernte Manifestation bildet keine Beziehung
	var m_far := ManifestationInstance.create_from_definition("m_far", def_node, Vector3(40.0, 0, 0), 0.0)
	eng_emerge.state.add_instance(m_far)
	eng_emerge.step_ticks(30)
	t.assert_eq(eng_emerge.state.relationships.size(), 1, "Distant manifestation beyond MAX_RESONANCE_DISTANCE does not form link")

	# 3. Verstaerkung, Abschwaechung & Aufloesung durch Frequenzverschiebung
	var eng_life := SimulationEngine.new(defs)
	eng_life.initialize_default_universe(20202)
	eng_life.step_ticks(5)
	var base_strength := float(eng_life.state.relationships[0]["strength"])

	# Starke Dissonanz erzwingen -> Abschwaechung und schliesslich Aufloesung
	eng_life.tune_manifestation_frequency("manif_resonance_node_001", 1.44)
	var dissonant_strength := float(eng_life.state.relationships[0]["strength"])
	t.assert_true(dissonant_strength < base_strength, "Tuning into dissonance weakens relationship immediately")

	eng_life.step_ticks(35) # > DISSOLUTION_REQUIRED_TICKS (25)
	t.assert_eq(eng_life.state.relationships.size(), 0, "Sustained dissonance dissolves relationship cleanly")
	t.assert_true(_has_event_type(eng_life.state.history, "relationship_dissolved"), "Dissolution event is logged")

	# 4. Mehrere gleichzeitige Beziehungen (3er-Cluster)
	var eng_multi := SimulationEngine.new(defs)
	eng_multi.state = UniverseState.new()
	eng_multi.state.seed = 30303
	var n1 := ManifestationInstance.create_from_definition("n1", def_node, Vector3(0, 0, 0), 0.0)
	var n2 := ManifestationInstance.create_from_definition("n2", def_node, Vector3(3.0, 0, 0), 0.2)
	var n3 := ManifestationInstance.create_from_definition("n3", def_node, Vector3(1.5, 0, 2.8), 0.4)
	eng_multi.state.add_instance(n1)
	eng_multi.state.add_instance(n2)
	eng_multi.state.add_instance(n3)
	eng_multi.step_ticks(30)
	t.assert_eq(eng_multi.state.relationships.size(), 3, "Three compatible nearby manifestations form 3 simultaneous relationships")

	# 5. Determinismus bei gleichem Seed
	var eng_multi_b := SimulationEngine.new(defs)
	eng_multi_b.state = UniverseState.new()
	eng_multi_b.state.seed = 30303
	eng_multi_b.state.add_instance(ManifestationInstance.create_from_definition("n1", def_node, Vector3(0, 0, 0), 0.0))
	eng_multi_b.state.add_instance(ManifestationInstance.create_from_definition("n2", def_node, Vector3(3.0, 0, 0), 0.2))
	eng_multi_b.state.add_instance(ManifestationInstance.create_from_definition("n3", def_node, Vector3(1.5, 0, 2.8), 0.4))
	eng_multi_b.step_ticks(30)
	t.assert_eq(eng_multi_b.state.relationships.size(), eng_multi.state.relationships.size(), "Multi-relationship emergence is deterministic")
	t.assert_near(
		float(eng_multi_b.state.relationships[0]["strength"]),
		float(eng_multi.state.relationships[0]["strength"]),
		1e-9,
		"ResonanceSystem produces deterministic relationship strengths"
	)


static func _has_event_type(history: Array[Dictionary], ev_type: String) -> bool:
	for ev in history:
		if String(ev.get("event_type", "")) == ev_type:
			return true
	return false
