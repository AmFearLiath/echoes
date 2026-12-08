class_name VisualProfileRegistry
extends RefCounted

## Deklarative Registry der visuellen Identitaetsprofile fuer alle 7 offiziellen
## ECHOES-Phaenomenfamilien (PHENOMENON_SYSTEM.md Abschnitt 5).
## Erweiterbar um neue Profile ohne Umbau des Renderers.

const BUILTIN_PROFILES := {
	"profile_resonance_structure": {
		"profile_id": "profile_resonance_structure",
		"family_key": "RESONANCE_PHENOMENA",
		"archetype": "resonance_lattice",
		"uses_atom_rings": false,
		"silhouette": "Faceted obsidian-plasma harmonic crystal anchor with 3 open crescent energy arcs and standing interference wave plane",
		"movement_style": "grounded_precession",
		"default_colors": {
			"core": "#35e8ff",
			"accent": "#9b5cff",
			"secondary": "#ff4da6",
		},
		"light_range_mult": 11.0,
		"light_energy_base": 2.4,
	},
	"profile_origin_echo": {
		"profile_id": "profile_origin_echo",
		"family_key": "ORIGIN_PHENOMENA",
		"archetype": "echo_wave",
		"uses_atom_rings": false,
		"silhouette": "Weightless undulating liquid-light wave membrane wrapped by 2 open calligraphic spiral light ribbons (zero rings)",
		"movement_style": "ethereal_undulation",
		"default_colors": {
			"core": "#7c6bff",
			"accent": "#38e8ff",
			"secondary": "#eb6bff",
		},
		"light_range_mult": 9.5,
		"light_energy_base": 1.9,
	},
	"profile_matter_formation": {
		"profile_id": "profile_matter_formation",
		"family_key": "MATTER_PHENOMENA",
		"archetype": "matter_monolith",
		"uses_atom_rings": false,
		"silhouette": "Asymmetric clustered faceted obsidian-basalt mineral monolith with glowing crevices and orbiting rock shards",
		"movement_style": "heavy_tumble",
		"default_colors": {
			"core": "#f28c38",
			"accent": "#3d3548",
			"secondary": "#ffb85c",
		},
		"light_range_mult": 6.5,
		"light_energy_base": 1.3,
	},
	"profile_stellar_phenomenon": {
		"profile_id": "profile_stellar_phenomenon",
		"family_key": "STELLAR_PHENOMENA",
		"archetype": "stellar_starfire",
		"uses_atom_rings": false,
		"silhouette": "Convective boiling starfire photosphere with asymmetric coronal flare arches and sweeping galactic accretion spiral",
		"movement_style": "convective_corona",
		"default_colors": {
			"core": "#ffd470",
			"accent": "#ff6a24",
			"secondary": "#fff0c2",
		},
		"light_range_mult": 18.0,
		"light_energy_base": 3.8,
	},
	"profile_life_phenomenon": {
		"profile_id": "profile_life_phenomenon",
		"family_key": "LIFE_PHENOMENA",
		"archetype": "life_colony",
		"uses_atom_rings": false,
		"silhouette": "Asymmetric bioluminescent cellular cluster with curving symbiotic tendrils and rising luminous spores",
		"movement_style": "organic_breathing",
		"default_colors": {
			"core": "#3ef5b8",
			"accent": "#18a88d",
			"secondary": "#9e66ff",
		},
		"light_range_mult": 9.0,
		"light_energy_base": 2.0,
	},
	"profile_consciousness_phenomenon": {
		"profile_id": "profile_consciousness_phenomenon",
		"family_key": "CONSCIOUSNESS_PHENOMENA",
		"archetype": "consciousness_constellation",
		"uses_atom_rings": false,
		"silhouette": "Hollow suspended geometric neural constellation of 7 iridescent polyhedra connected by pulsing synaptic light filaments",
		"movement_style": "neural_choreography",
		"default_colors": {
			"core": "#b8f4ff",
			"accent": "#ffd97d",
			"secondary": "#7d8fff",
		},
		"light_range_mult": 11.5,
		"light_energy_base": 2.3,
	},
	"profile_unknown_anomaly": {
		"profile_id": "profile_unknown_anomaly",
		"family_key": "UNKNOWN_PHENOMENA",
		"archetype": "anomaly_singularity",
		"uses_atom_rings": false,
		"silhouette": "Pitch-black light-absorbing singularity core with razor Fresnel horizon and fractured tilted spacetime shards",
		"movement_style": "phase_shift_anomaly",
		"default_colors": {
			"core": "#ff36b8",
			"accent": "#12061c",
			"secondary": "#e6f2ff",
		},
		"light_range_mult": 10.0,
		"light_energy_base": 2.1,
	},
}

static var _custom_profiles: Dictionary = {}


static func register_profile(profile_id: String, spec: Dictionary) -> void:
	if profile_id.strip_edges() == "":
		return
	_custom_profiles[profile_id] = spec.duplicate(true)


static func get_all_profile_ids() -> Array[String]:
	var ids: Array[String] = []
	for k in BUILTIN_PROFILES.keys():
		ids.append(String(k))
	for k in _custom_profiles.keys():
		if not ids.has(String(k)):
			ids.append(String(k))
	return ids


static func get_profile(profile_id: String) -> Dictionary:
	if _custom_profiles.has(profile_id):
		return _custom_profiles[profile_id]
	if BUILTIN_PROFILES.has(profile_id):
		return BUILTIN_PROFILES[profile_id]
	return BUILTIN_PROFILES["profile_unknown_anomaly"]


static func resolve_profile_id(definition: Dictionary) -> String:
	var vp: Dictionary = definition.get("visual_profile", {})
	var explicit_id := String(vp.get("profile_id", ""))
	if explicit_id != "" and (BUILTIN_PROFILES.has(explicit_id) or _custom_profiles.has(explicit_id)):
		return explicit_id

	var def_id := String(definition.get("id", ""))
	var cat_key := String(definition.get("category_key", ""))
	if def_id.contains("echo") or cat_key.contains("ECHO"):
		return "profile_origin_echo"
	if def_id.contains("resonance") or cat_key.contains("ENERGY_STRUCTURE") or cat_key.contains("RESONANCE"):
		return "profile_resonance_structure"
	if def_id.contains("matter") or cat_key.contains("MATTER"):
		return "profile_matter_formation"
	if def_id.contains("stellar") or cat_key.contains("STELLAR"):
		return "profile_stellar_phenomenon"
	if def_id.contains("life") or cat_key.contains("LIFE"):
		return "profile_life_phenomenon"
	if def_id.contains("conscious") or cat_key.contains("CONSCIOUS"):
		return "profile_consciousness_phenomenon"
	return "profile_unknown_anomaly"
