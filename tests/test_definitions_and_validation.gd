class_name TestDefinitionsAndValidation
extends RefCounted

## Prueft JSON-Definitionsvalidierung: gueltige, unvollstaendige, fehlerhafte und inkompatible Daten.


static func run(t: TestRunner) -> void:
	print("[Suite] JSON Definitions & Validation")

	var repo := DefinitionRepository.new()
	var ok_res := repo.load_from_file()
	t.assert_true(ok_res.ok, "Production manifestation_definitions.json passes validation")
	t.assert_true(repo.has_definition("fixture_resonance_node"), "Contains fixture_resonance_node")
	t.assert_true(repo.has_definition("fixture_harmonic_echo"), "Contains fixture_harmonic_echo")

	# Ungueltiges JSON
	var bad_syntax := repo.load_from_json_string("{ not valid json")
	t.assert_true(not bad_syntax.ok, "Malformed JSON is rejected")
	t.assert_true(bad_syntax.errors.size() > 0, "Malformed JSON reports error details")

	# Nicht unterstuetzte Schemaversion
	var bad_version := repo.load_from_json_string('{"schema_version": 99, "definitions": []}')
	t.assert_true(not bad_version.ok, "Unsupported schema_version 99 is rejected")

	# Wert ausserhalb [0.0, 1.0] und negative Frequenz
	var bad_values := repo.load_from_json_string("""{
		"schema_version": 1,
		"definitions": [{
			"id": "invalid_node",
			"name_key": "A",
			"category_key": "B",
			"description_key": "C",
			"visual_profile": {"base_radius": 1.0},
			"base_properties": {
				"frequency_hz": -0.5,
				"resonance": 1.8,
				"stability": 0.5,
				"intensity": 0.5,
				"coherence": 0.5,
				"energy_potential": 10.0
			},
			"autonomous_process": {"process_id": "test", "frequency_period_sec": 10.0}
		}]
	}""")
	t.assert_true(not bad_values.ok, "Out-of-range resonance and negative frequency are rejected")
	t.assert_true(bad_values.errors.size() >= 2, "Reports both validation errors clearly")

	# Doppelte IDs
	var dup_ids := repo.load_from_json_string("""{
		"schema_version": 1,
		"definitions": [
			{
				"id": "dup_1", "name_key": "A", "category_key": "B", "description_key": "C",
				"visual_profile": {"base_radius": 1.0},
				"base_properties": {"frequency_hz": 0.5, "resonance": 0.5, "stability": 0.5, "intensity": 0.5, "coherence": 0.5, "energy_potential": 10.0},
				"autonomous_process": {"process_id": "test", "frequency_period_sec": 10.0}
			},
			{
				"id": "dup_1", "name_key": "A", "category_key": "B", "description_key": "C",
				"visual_profile": {"base_radius": 1.0},
				"base_properties": {"frequency_hz": 0.5, "resonance": 0.5, "stability": 0.5, "intensity": 0.5, "coherence": 0.5, "energy_potential": 10.0},
				"autonomous_process": {"process_id": "test", "frequency_period_sec": 10.0}
			}
		]
	}""")
	t.assert_true(not dup_ids.ok, "Duplicate definition IDs are rejected")
