class_name ManifestationVisualIdentitySystem
extends RefCounted

## Modulares Manifestation Visual Identity System fuer ECHOES (P1.2).
## Erzeugt fuer jede der 7 offiziellen Phaenomenfamilien eine unverwechselbare
## 3D-Silhouette, Material-/Shader-Sprache, Bewegungs-Choreografie, 6-Kanal-Zustandsbindung
## und 3-stufiges Level-of-Detail (LOD 0/1/2) – streng getrennt von der Simulation.

enum LodLevel { HIGH = 0, MEDIUM = 1, LOW = 2 }

const LOD_MEDIUM_DIST := 15.0
const LOD_LOW_DIST := 28.0


## Baut die vollstaendige, typ-spezifische 3D-Struktur unterhalb von `host`.
static func build_visual_assembly(
	host: Node3D,
	profile_id: String,
	base_radius: float,
	colors: Dictionary,
	seed_int: int
) -> Dictionary:
	var profile := VisualProfileRegistry.get_profile(profile_id)
	var archetype := String(profile.get("archetype", "anomaly_singularity"))
	var core_col: Color = colors.get("core", Color(String(profile["default_colors"]["core"])))
	var accent_col: Color = colors.get("accent", Color(String(profile["default_colors"]["accent"])))
	var sec_col: Color = colors.get("secondary", Color(String(profile["default_colors"]["secondary"])))

	var assembly := {
		"profile_id": profile_id,
		"archetype": archetype,
		"movement_style": String(profile.get("movement_style", "grounded_precession")),
		"core_root": Node3D.new(),
		"structure_root": Node3D.new(),
		"detail_root": Node3D.new(),
		"motes_root": Node3D.new(),
		"animated_parts": [], # [{ node, axis, speed, base_pos, amp, phase }]
		"shader_mats": [],
		"glow_mats": [],
		"light": null,
		"light_energy_base": float(profile.get("light_energy_base", 2.2)),
		"light_range_mult": float(profile.get("light_range_mult", 10.0)),
		"base_radius": base_radius,
		"particle_count": 0,
	}

	assembly["core_root"].name = "CoreLayer"
	assembly["structure_root"].name = "StructureLayer"
	assembly["detail_root"].name = "DetailLayer"
	assembly["motes_root"].name = "MotesLayer"
	host.add_child(assembly["core_root"])
	host.add_child(assembly["structure_root"])
	host.add_child(assembly["detail_root"])
	host.add_child(assembly["motes_root"])

	match archetype:
		"resonance_lattice":
			_build_resonance_lattice(assembly, base_radius, core_col, accent_col, sec_col, seed_int)
		"echo_wave":
			_build_echo_wave(assembly, base_radius, core_col, accent_col, sec_col, seed_int)
		"matter_monolith":
			_build_matter_monolith(assembly, base_radius, core_col, accent_col, sec_col, seed_int)
		"stellar_starfire":
			_build_stellar_starfire(assembly, base_radius, core_col, accent_col, sec_col, seed_int)
		"life_colony":
			_build_life_colony(assembly, base_radius, core_col, accent_col, sec_col, seed_int)
		"consciousness_constellation":
			_build_consciousness_constellation(assembly, base_radius, core_col, accent_col, sec_col, seed_int)
		_:
			_build_anomaly_singularity(assembly, base_radius, core_col, accent_col, sec_col, seed_int)

	var light := OmniLight3D.new()
	light.name = "ManifestationLight"
	light.light_color = core_col.lerp(accent_col, 0.25)
	light.light_energy = float(assembly["light_energy_base"])
	light.omni_range = base_radius * float(assembly["light_range_mult"])
	host.add_child(light)
	assembly["light"] = light

	return assembly


# ==============================================================================
# 1. RESONANZPHAENOMENE (fixture_resonance_node):
#    Facettierter Obsidian-Plasma-Kristallkern + 3 offene sichelfoermige
#    Energieboegen + schwebende Resonanz-Obelisken + stehendes Interferenzfeld.
#    KEINE geschlossenen Atommodell-Ringe!
# ==============================================================================
static func _build_resonance_lattice(
	a: Dictionary, r: float, core_col: Color, accent_col: Color, sec_col: Color, seed_int: int
) -> void:
	# Facettierter polyedrischer Plasmakern (zwei verschraenkte Kristallkoerper)
	var core_mat := VisualShaderLibrary.create_material("starfire_lattice")
	core_mat.set_shader_parameter("u_core_color", core_col)
	core_mat.set_shader_parameter("u_accent_color", accent_col)
	core_mat.set_shader_parameter("u_peak_color", sec_col)
	a["shader_mats"].append(core_mat)

	var primary_prism := MeshInstance3D.new()
	primary_prism.mesh = ManifestationGeometryBuilders.create_crystal_shard_mesh(r * 0.64, r * 1.48, 6)
	primary_prism.material_override = core_mat
	a["core_root"].add_child(primary_prism)
	a["animated_parts"].append({"node": primary_prism, "axis": Vector3(0.08, 1.0, 0.05).normalized(), "speed": 0.22, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 0.0})

	var cross_prism := MeshInstance3D.new()
	cross_prism.mesh = ManifestationGeometryBuilders.create_crystal_shard_mesh(r * 0.56, r * 1.18, 4)
	cross_prism.rotation_degrees = Vector3(54.0, 35.0, 42.0)
	cross_prism.material_override = core_mat
	a["core_root"].add_child(cross_prism)
	a["animated_parts"].append({"node": cross_prism, "axis": Vector3(-0.3, -0.8, 0.5).normalized(), "speed": 0.18, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 1.2})

	# 3 asymmetrische, OFFENE sichelfoermige Energieboegen (keine geschlossenen Ringe!)
	var arc_radii := [r * 1.18, r * 1.48, r * 1.78]
	var arc_spans := [PI * 1.18, PI * 0.96, PI * 1.08]
	var arc_tilts := [
		Vector3(18.0, 15.0, 22.0),
		Vector3(-42.0, 132.0, -28.0),
		Vector3(58.0, -95.0, 16.0),
	]
	var arc_cols := [core_col, accent_col, sec_col]
	for i in range(3):
		var arc_pivot := Node3D.new()
		arc_pivot.rotation_degrees = arc_tilts[i]
		a["structure_root"].add_child(arc_pivot)

		var arc_mesh := MeshInstance3D.new()
		arc_mesh.mesh = ManifestationGeometryBuilders.create_open_arc_mesh(
			arc_radii[i], arc_spans[i], r * 0.068, r * 0.048, 32
		)
		var arc_mat := VisualShaderLibrary.create_material("sculpted_arc")
		arc_mat.set_shader_parameter("u_glow_color", arc_cols[i])
		arc_mat.set_shader_parameter("u_phase_offset", float(i) * 2.1)
		arc_mesh.material_override = arc_mat
		arc_pivot.add_child(arc_mesh)
		a["shader_mats"].append(arc_mat)

		var spd := 0.34 - float(i) * 0.07
		var sign_v := 1.0 if (i % 2 == 0) else -1.0
		a["animated_parts"].append({
			"node": arc_pivot,
			"axis": Vector3(0.15 * sign_v, 1.0 * sign_v, 0.12).normalized(),
			"speed": spd,
			"base_pos": Vector3.ZERO,
			"amp": 0.0,
			"phase": float(i) * 1.7,
		})

	# 6 schwebende Resonanz-Obelisken im Detail-Layer (bei LOW-LOD ausblendbar)
	var obelisk_mat := StandardMaterial3D.new()
	obelisk_mat.albedo_color = Color(0.07, 0.09, 0.17)
	obelisk_mat.metallic = 0.88
	obelisk_mat.roughness = 0.15
	obelisk_mat.emission_enabled = true
	obelisk_mat.emission = core_col
	obelisk_mat.emission_energy_multiplier = 1.8
	a["glow_mats"].append(obelisk_mat)

	var obelisk_mesh := ManifestationGeometryBuilders.create_crystal_shard_mesh(r * 0.095, r * 0.42, 4)
	for k in range(6):
		var ang := float(k) * (TAU / 6.0) + 0.25
		var elev := 0.28 if (k % 2 == 0) else -0.28
		var dist := r * (1.26 if (k % 2 == 0) else 1.54)
		var pos := Vector3(cos(ang) * dist, elev * r, sin(ang) * dist)
		var ob := MeshInstance3D.new()
		ob.mesh = obelisk_mesh
		ob.material_override = obelisk_mat
		ob.position = pos
		ob.look_at_from_position(pos, Vector3.ZERO, Vector3.UP)
		a["detail_root"].add_child(ob)
		a["animated_parts"].append({
			"node": ob,
			"axis": Vector3.UP,
			"speed": 0.45,
			"base_pos": pos,
			"amp": r * 0.09,
			"phase": float(k) * 1.05,
		})

	# Stehende Interferenz-Wellenebene (vermittelt Resonanzfeld ohne Ring-Optik)
	var field := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(r * 4.5, r * 4.5)
	field.mesh = plane
	field.rotation_degrees = Vector3(12.0, 0.0, -14.0)
	var field_mat := VisualShaderLibrary.create_material("interference_field")
	field_mat.set_shader_parameter("u_inner_color", core_col)
	field_mat.set_shader_parameter("u_outer_color", accent_col)
	field.material_override = field_mat
	a["detail_root"].add_child(field)
	a["shader_mats"].append(field_mat)

	_add_mote_cloud(a, r * 1.15, r * 2.25, 18, [core_col, accent_col, sec_col], seed_int, r * 0.032)


# ==============================================================================
# 2. URSPRUENGLICHE PHAENOMENE (fixture_harmonic_echo):
#    Schwerelose wellenfoermige Lichtmembran + 2 offene kalligrafische
#    Spiral-Lichtbaender + schwebende Echo-Funken. NULL Ringe!
# ==============================================================================
static func _build_echo_wave(
	a: Dictionary, r: float, core_col: Color, accent_col: Color, sec_col: Color, seed_int: int
) -> void:
	# Organisch wogende, halbdurchscheinende Wellen-Membran (kein fester Kern!)
	var mem_mat := VisualShaderLibrary.create_material("echo_membrane")
	mem_mat.set_shader_parameter("u_core_color", core_col)
	mem_mat.set_shader_parameter("u_accent_color", accent_col)
	mem_mat.set_shader_parameter("u_peak_color", sec_col)
	a["shader_mats"].append(mem_mat)

	var inner_shell := MeshInstance3D.new()
	var sp1 := SphereMesh.new()
	sp1.radius = r * 0.78
	sp1.height = r * 1.24 # leicht abgeflacht/organisch asymmetrisch statt perfekter Kugel
	sp1.radial_segments = 44
	sp1.rings = 28
	inner_shell.mesh = sp1
	inner_shell.material_override = mem_mat
	a["core_root"].add_child(inner_shell)
	a["animated_parts"].append({"node": inner_shell, "axis": Vector3(0.15, 0.95, 0.25).normalized(), "speed": 0.26, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 0.4})

	# Zweite phasenverschobene aeussere Echo-Wellenhuelle
	var outer_shell := MeshInstance3D.new()
	var sp2 := SphereMesh.new()
	sp2.radius = r * 1.06
	sp2.height = r * 1.56
	sp2.radial_segments = 36
	sp2.rings = 22
	outer_shell.mesh = sp2
	outer_shell.rotation_degrees = Vector3(26.0, 0.0, -32.0)
	outer_shell.material_override = mem_mat
	a["structure_root"].add_child(outer_shell)
	a["animated_parts"].append({"node": outer_shell, "axis": Vector3(-0.2, -0.9, 0.35).normalized(), "speed": 0.19, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 2.0})

	# 2 weit geschwungene, offene kalligrafische Spiral-Lichtbaender (wie kosmische Aurora-Schleppen)
	for i in range(2):
		var rib_pivot := Node3D.new()
		rib_pivot.rotation_degrees = Vector3(22.0 if i == 0 else -34.0, float(i) * 140.0, -18.0 if i == 0 else 28.0)
		a["structure_root"].add_child(rib_pivot)

		var rib := MeshInstance3D.new()
		rib.mesh = ManifestationGeometryBuilders.create_spiral_ribbon_mesh(
			1.35, r * 0.72, r * 2.25, r * 1.65, r * 0.28, float(i) * PI, 52
		)
		var rib_mat := VisualShaderLibrary.create_material("echo_ribbon")
		rib_mat.set_shader_parameter("u_color_a", accent_col if i == 0 else core_col)
		rib_mat.set_shader_parameter("u_color_b", sec_col)
		rib.material_override = rib_mat
		rib_pivot.add_child(rib)
		a["shader_mats"].append(rib_mat)

		a["animated_parts"].append({
			"node": rib_pivot,
			"axis": Vector3(0.12, 1.0 if i == 0 else -0.85, 0.2).normalized(),
			"speed": 0.32 if i == 0 else 0.24,
			"base_pos": Vector3.ZERO,
			"amp": 0.0,
			"phase": float(i) * 2.4,
		})

	# Schwebende Echo-Lichtfunken entlang eines offenen Schleiers
	_add_mote_cloud(a, r * 0.85, r * 2.40, 22, [accent_col, core_col, sec_col, Color(0.92, 0.96, 1.0)], seed_int, r * 0.036)


# ==============================================================================
# 3. MATERIEPHAENOMENE (P2-ready / Visual Showcase):
#    Asymmetrischer mineralischer Akkretions-Monolith aus verschachtelten
#    Basalt-/Kristallbloecken + langsam driftende Gesteinssplitter. NULL Ringe!
# ==============================================================================
static func _build_matter_monolith(
	a: Dictionary, r: float, core_col: Color, accent_col: Color, sec_col: Color, seed_int: int
) -> void:
	var rock_mat := VisualShaderLibrary.create_material("matter_basalt")
	rock_mat.set_shader_parameter("u_rock_color", accent_col)
	rock_mat.set_shader_parameter("u_vein_color", core_col)
	a["shader_mats"].append(rock_mat)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_int + 303
	var cluster_pivot := Node3D.new()
	a["core_root"].add_child(cluster_pivot)
	a["animated_parts"].append({"node": cluster_pivot, "axis": Vector3(0.2, 1.0, 0.1).normalized(), "speed": 0.09, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 0.0})

	# 7 asymmetrisch verschachtelte Basalt-/Kristall-Segmente bilden einen massiven Monolithen
	for i in range(7):
		var shard := MeshInstance3D.new()
		var s_rad := r * (0.68 if i == 0 else rng.randf_range(0.28, 0.52))
		var s_h := r * (1.55 if i == 0 else rng.randf_range(0.65, 1.25))
		shard.mesh = ManifestationGeometryBuilders.create_crystal_shard_mesh(s_rad, s_h, 5 + (i % 3))
		shard.material_override = rock_mat
		if i > 0:
			var ang := float(i) * (TAU / 6.0) + rng.randf_range(-0.25, 0.25)
			shard.position = Vector3(cos(ang) * r * 0.42, rng.randf_range(-0.35, 0.35) * r, sin(ang) * r * 0.42)
			shard.rotation_degrees = Vector3(rng.randf_range(-45.0, 45.0), rng.randf_range(0.0, 180.0), rng.randf_range(-45.0, 45.0))
		cluster_pivot.add_child(shard)

	# 10 abgeloeste, traege driftende Gesteinssplitter
	var small_mesh := ManifestationGeometryBuilders.create_crystal_shard_mesh(r * 0.14, r * 0.28, 4)
	for k in range(10):
		var ang := float(k) * (TAU / 10.0) + rng.randf_range(-0.2, 0.2)
		var dist := r * rng.randf_range(1.18, 1.95)
		var pos := Vector3(cos(ang) * dist, rng.randf_range(-0.6, 0.6) * r, sin(ang) * dist)
		var deb := MeshInstance3D.new()
		deb.mesh = small_mesh
		deb.material_override = rock_mat
		deb.position = pos
		deb.rotation_degrees = Vector3(rng.randf_range(0, 180), rng.randf_range(0, 180), rng.randf_range(0, 180))
		a["structure_root"].add_child(deb)
		a["animated_parts"].append({
			"node": deb,
			"axis": Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized(),
			"speed": rng.randf_range(0.08, 0.22),
			"base_pos": pos,
			"amp": r * 0.05,
			"phase": float(k) * 0.9,
		})

	_add_mote_cloud(a, r * 1.1, r * 2.1, 12, [core_col, sec_col], seed_int, r * 0.024)


# ==============================================================================
# 4. STELLARE PHAENOMENE (P2-ready / Visual Showcase):
#    Turbulente konvektive Sternen-Photosphäre + asymmetrische koronale
#    Sonnen-Protuberanzen (Flare-Boegen) + galaktische Akkretionsspirale.
# ==============================================================================
static func _build_stellar_starfire(
	a: Dictionary, r: float, core_col: Color, accent_col: Color, sec_col: Color, seed_int: int
) -> void:
	var star_mat := VisualShaderLibrary.create_material("stellar_photosphere")
	star_mat.set_shader_parameter("u_mid_color", accent_col)
	star_mat.set_shader_parameter("u_hot_color", sec_col)
	a["shader_mats"].append(star_mat)

	var star := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = r * 0.88
	sp.height = r * 1.76
	sp.radial_segments = 48
	sp.rings = 32
	star.mesh = sp
	star.material_override = star_mat
	a["core_root"].add_child(star)
	a["animated_parts"].append({"node": star, "axis": Vector3(0.05, 1.0, 0.08).normalized(), "speed": 0.14, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 0.0})

	# 4 asymmetrische koronale Sonnen-Protuberanzen (Plasma-Bogen-Flares)
	var flare_mat := VisualShaderLibrary.create_material("echo_ribbon")
	flare_mat.set_shader_parameter("u_color_a", core_col)
	flare_mat.set_shader_parameter("u_color_b", accent_col)
	a["shader_mats"].append(flare_mat)

	for i in range(4):
		var pts: Array[Vector3] = []
		var ang_base := float(i) * (TAU / 4.0) + 0.35
		var elev_tilt := (float(i % 2) * 2.0 - 1.0) * 0.48
		for s in range(15):
			var u := float(s) / 14.0
			var span := (u - 0.5) * 1.05
			var arch := sin(u * PI) * r * (0.68 + float(i % 2) * 0.25)
			var rad := r * 0.82 + arch
			var a_cur := ang_base + span
			pts.append(Vector3(cos(a_cur) * rad, sin(u * PI) * elev_tilt * r, sin(a_cur) * rad))
		var flare := MeshInstance3D.new()
		flare.mesh = ManifestationGeometryBuilders.create_curved_tube_mesh(pts, r * 0.055, r * 0.025, 6)
		flare.material_override = flare_mat
		a["structure_root"].add_child(flare)

	# Weite wirbelnde stellare Akkretionsscheibe (exklusiv fuer stellare Phaenomene!)
	var disc := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(r * 5.2, r * 5.2)
	disc.mesh = plane
	disc.rotation_degrees = Vector3(16.0, 0.0, -14.0)
	var disc_mat := VisualShaderLibrary.create_material("accretion_spiral")
	disc_mat.set_shader_parameter("u_inner_color", core_col)
	disc_mat.set_shader_parameter("u_outer_color", accent_col)
	disc.material_override = disc_mat
	a["detail_root"].add_child(disc)
	a["shader_mats"].append(disc_mat)
	a["animated_parts"].append({"node": disc, "axis": Vector3.UP, "speed": 0.16, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 0.0})

	_add_mote_cloud(a, r * 1.25, r * 2.6, 20, [core_col, accent_col, sec_col], seed_int, r * 0.032)


# ==============================================================================
# 5. LEBENSPHAENOMENE (P2-ready / Visual Showcase):
#    Biolumineszente organische Zellkolonie + geschwungene symbiotische
#    Tentakel/Wachstumstriebe + aufsteigende Sporen. NULL Geometrie-Ringe!
# ==============================================================================
static func _build_life_colony(
	a: Dictionary, r: float, core_col: Color, accent_col: Color, sec_col: Color, seed_int: int
) -> void:
	var bio_mat := VisualShaderLibrary.create_material("life_cytoplasm")
	bio_mat.set_shader_parameter("u_outer_color", accent_col)
	bio_mat.set_shader_parameter("u_inner_color", core_col)
	bio_mat.set_shader_parameter("u_accent_color", sec_col)
	a["shader_mats"].append(bio_mat)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_int + 505

	# 5 asymmetrisch verbundene, organisch atmende Zellkapseln
	var cell_specs := [
		[Vector3(0.0, 0.0, 0.0), r * 0.56],
		[Vector3(r * 0.52, r * 0.24, r * 0.18), r * 0.38],
		[Vector3(-r * 0.48, -r * 0.18, r * 0.28), r * 0.34],
		[Vector3(r * 0.12, -r * 0.46, -r * 0.32), r * 0.30],
		[Vector3(-r * 0.26, r * 0.44, -r * 0.26), r * 0.28],
	]
	for i in range(cell_specs.size()):
		var cell := MeshInstance3D.new()
		var sp := SphereMesh.new()
		var rad := float(cell_specs[i][1])
		sp.radius = rad
		sp.height = rad * 1.85
		sp.radial_segments = 28
		sp.rings = 18
		cell.mesh = sp
		cell.position = cell_specs[i][0]
		cell.material_override = bio_mat
		a["core_root"].add_child(cell)
		a["animated_parts"].append({
			"node": cell,
			"axis": Vector3(0.1, 1.0, 0.1).normalized(),
			"speed": 0.12,
			"base_pos": cell_specs[i][0],
			"amp": r * 0.06,
			"phase": float(i) * 1.3,
		})

	# 6 geschwungene symbiotische Tentakel / organische Wachstumstriebe
	for t_idx in range(6):
		var ang := float(t_idx) * (TAU / 6.0) + rng.randf_range(-0.2, 0.2)
		var pts: Array[Vector3] = []
		for s in range(12):
			var u := float(s) / 11.0
			var dist := r * (0.42 + u * 1.65)
			var curl := ang + sin(u * PI * 1.8) * 0.65
			var y := (u * u - 0.35) * r * (1.1 if (t_idx % 2 == 0) else -1.1)
			pts.append(Vector3(cos(curl) * dist, y, sin(curl) * dist))
		var tendril := MeshInstance3D.new()
		tendril.mesh = ManifestationGeometryBuilders.create_curved_tube_mesh(pts, r * 0.095, r * 0.012, 6)
		tendril.material_override = bio_mat
		a["structure_root"].add_child(tendril)
		a["animated_parts"].append({
			"node": tendril,
			"axis": Vector3(0.2, 1.0, -0.15).normalized(),
			"speed": 0.14 if (t_idx % 2 == 0) else -0.11,
			"base_pos": Vector3.ZERO,
			"amp": 0.0,
			"phase": float(t_idx) * 0.85,
		})

	_add_mote_cloud(a, r * 0.9, r * 2.2, 20, [core_col, accent_col, sec_col], seed_int, r * 0.034)


# ==============================================================================
# 6. BEWUSSTSEINSPHAENOMENE (P2-ready / Visual Showcase):
#    Schwebende, hohle neuronale Konstellation aus 7 irisierenden Kristall-
#    Polyedern verbunden durch pulsierende synaptische Lichtfaeden.
# ==============================================================================
static func _build_consciousness_constellation(
	a: Dictionary, r: float, core_col: Color, accent_col: Color, sec_col: Color, seed_int: int
) -> void:
	var lattice_mat := VisualShaderLibrary.create_material("consciousness_lattice")
	lattice_mat.set_shader_parameter("u_signal_color", core_col)
	lattice_mat.set_shader_parameter("u_gold_color", accent_col)
	a["shader_mats"].append(lattice_mat)

	var node_positions: Array[Vector3] = [
		Vector3(0.0, r * 0.95, 0.0),
		Vector3(0.0, -r * 0.95, 0.0),
		Vector3(r * 1.15, r * 0.22, 0.0),
		Vector3(-r * 1.15, -r * 0.22, 0.0),
		Vector3(0.0, r * 0.18, r * 1.15),
		Vector3(0.0, -r * 0.18, -r * 1.15),
		Vector3(r * 0.55, r * 0.55, -r * 0.55),
	]

	var poly_mesh := ManifestationGeometryBuilders.create_crystal_shard_mesh(r * 0.24, r * 0.44, 4)
	var net_pivot := Node3D.new()
	a["core_root"].add_child(net_pivot)
	a["animated_parts"].append({"node": net_pivot, "axis": Vector3(0.08, 1.0, 0.05).normalized(), "speed": 0.18, "base_pos": Vector3.ZERO, "amp": 0.0, "phase": 0.0})

	for i in range(node_positions.size()):
		var n := MeshInstance3D.new()
		n.mesh = poly_mesh
		n.position = node_positions[i]
		n.material_override = lattice_mat
		net_pivot.add_child(n)
		a["animated_parts"].append({
			"node": n,
			"axis": Vector3(0.3, 1.0, 0.2).normalized(),
			"speed": 0.55,
			"base_pos": node_positions[i],
			"amp": r * 0.07,
			"phase": float(i) * 0.9,
		})

	# Synaptische Lichtfaeden zwischen den schwebenden Knoten (kein zentraler Klumpen!)
	var syn_mat := VisualShaderLibrary.create_material("echo_ribbon")
	syn_mat.set_shader_parameter("u_color_a", core_col)
	syn_mat.set_shader_parameter("u_color_b", accent_col)
	a["shader_mats"].append(syn_mat)

	var edges := [
		[0, 2], [0, 3], [0, 4], [0, 5], [0, 6],
		[1, 2], [1, 3], [1, 4], [1, 5],
		[2, 4], [4, 3], [3, 5], [5, 2], [6, 2], [6, 5],
	]
	for e in edges:
		var p_a := node_positions[int(e[0])]
		var p_b := node_positions[int(e[1])]
		var mid := (p_a + p_b) * 0.5 + p_a.cross(p_b).normalized() * r * 0.08
		var link := MeshInstance3D.new()
		link.mesh = ManifestationGeometryBuilders.create_curved_tube_mesh([p_a, mid, p_b], r * 0.022, r * 0.022, 5)
		link.material_override = syn_mat
		net_pivot.add_child(link)

	_add_mote_cloud(a, r * 0.6, r * 1.85, 14, [core_col, accent_col, sec_col], seed_int, r * 0.024)


# ==============================================================================
# 7. UNBEKANNTE PHAENOMENE (P2-ready / Visual Showcase):
#    Invertierter tiefschwarzer Ereignishorizont-Kern mit scharfem Magenta-
#    Fresnel-Saum + gebrochene, schraeg versetzte Raumzeit-Scherben.
# ==============================================================================
static func _build_anomaly_singularity(
	a: Dictionary, r: float, core_col: Color, _accent_col: Color, sec_col: Color, seed_int: int
) -> void:
	var anom_mat := VisualShaderLibrary.create_material("anomaly_horizon")
	anom_mat.set_shader_parameter("u_rim_color", core_col)
	anom_mat.set_shader_parameter("u_edge_white", sec_col)
	a["shader_mats"].append(anom_mat)

	var void_core := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = r * 0.72
	sp.height = r * 1.44
	sp.radial_segments = 40
	sp.rings = 26
	void_core.mesh = sp
	void_core.material_override = anom_mat
	a["core_root"].add_child(void_core)

	# 8 asymmetrisch gebrochene, diskontinuierliche Raumzeit-Scherben
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_int + 707
	var shard_mesh := ManifestationGeometryBuilders.create_crystal_shard_mesh(r * 0.16, r * 0.78, 3)
	for i in range(8):
		var ang := float(i) * (TAU / 8.0) + rng.randf_range(-0.32, 0.32)
		var dist := r * rng.randf_range(1.08, 1.85)
		var pos := Vector3(cos(ang) * dist, rng.randf_range(-0.75, 0.75) * r, sin(ang) * dist)
		var sh := MeshInstance3D.new()
		sh.mesh = shard_mesh
		sh.position = pos
		sh.rotation_degrees = Vector3(rng.randf_range(-70, 70), rng.randf_range(0, 180), rng.randf_range(-70, 70))
		sh.material_override = anom_mat
		a["structure_root"].add_child(sh)
		a["animated_parts"].append({
			"node": sh,
			"axis": Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized(),
			"speed": rng.randf_range(0.15, 0.48),
			"base_pos": pos,
			"amp": r * 0.14,
			"phase": float(i) * 1.5,
		})

	_add_mote_cloud(a, r * 1.0, r * 2.2, 16, [core_col, sec_col], seed_int, r * 0.028)


static func _add_mote_cloud(
	a: Dictionary, min_dist: float, max_dist: float, count: int, palette: Array, seed_int: int, mote_radius: float
) -> void:
	var mm_inst := MultiMeshInstance3D.new()
	mm_inst.name = "MoteMultiMesh"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var sp := SphereMesh.new()
	sp.radius = mote_radius
	sp.height = mote_radius * 2.0
	sp.radial_segments = 6
	sp.rings = 4
	mm.mesh = sp
	mm.instance_count = count

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_int
	for i in range(count):
		var theta := rng.randf_range(0.0, TAU)
		var elev := rng.randf_range(-0.7, 0.7)
		var dist := rng.randf_range(min_dist, max_dist)
		var pos := Vector3(cos(theta) * cos(elev), sin(elev) * 0.72, sin(theta) * cos(elev)) * dist
		var s := rng.randf_range(0.55, 1.45)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), pos))
		var col: Color = palette[i % palette.size()] * rng.randf_range(0.85, 1.30)
		mm.set_instance_color(i, col)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo = true
	mm_inst.multimesh = mm
	mm_inst.material_override = mat
	a["motes_root"].add_child(mm_inst)
	a["particle_count"] = int(a["particle_count"]) + count


## Synchronisiert die 6 sauber getrennten Simulationskanaele auf Materialien, Licht & Struktur.
static func apply_simulation_state(assembly: Dictionary, inst: ManifestationInstance) -> void:
	var instability := clampf(1.0 - inst.stability, 0.0, 1.0)
	var energy_density := clampf(inst.energy_potential / 110.0, 0.25, 1.45)

	# 1. Energiepotenzial -> innere Kernfuellung / Skalierung
	var core_root: Node3D = assembly["core_root"]
	if core_root != null:
		core_root.scale = Vector3.ONE * (0.86 + energy_density * 0.20)

	# 2. Resonanz -> Ausdehnung der aeusseren Resonanzstruktur
	var struct_root: Node3D = assembly["structure_root"]
	if struct_root != null:
		struct_root.scale = Vector3.ONE * (0.88 + inst.resonance * 0.24)

	# 3. Shader-Uniforms je Kanal (Frequenz, Resonanz, Intensitaet, Instabilitaet, Kohaerenz, Energie)
	for mat in assembly["shader_mats"]:
		var sm: ShaderMaterial = mat
		sm.set_shader_parameter("u_frequency", inst.frequency_hz)
		sm.set_shader_parameter("u_resonance", inst.resonance)
		sm.set_shader_parameter("u_intensity", inst.intensity)
		sm.set_shader_parameter("u_instability", instability)
		sm.set_shader_parameter("u_coherence", inst.coherence)
		sm.set_shader_parameter("u_energy_density", energy_density)

	for gm in assembly["glow_mats"]:
		var std: StandardMaterial3D = gm
		std.emission_energy_multiplier = 0.8 + inst.intensity * 1.9 + inst.resonance * 0.6

	# 4. Intensitaet -> lokale Lichtausbreitung
	var light: OmniLight3D = assembly["light"]
	if light != null:
		var base_e := float(assembly["light_energy_base"])
		light.light_energy = base_e * (0.55 + inst.intensity * 1.05)
		light.omni_range = float(assembly["base_radius"]) * float(assembly["light_range_mult"]) * (0.75 + inst.intensity * 0.45)


## Aktualisiert 3-stufiges Level-of-Detail abhaengig von der Kameraentfernung.
static func apply_lod(assembly: Dictionary, camera_distance: float, forced_lod: int = -1) -> int:
	var lod := LodLevel.HIGH
	if forced_lod >= 0:
		lod = clampi(forced_lod, LodLevel.HIGH, LodLevel.LOW)
	elif camera_distance >= LOD_LOW_DIST:
		lod = LodLevel.LOW
	elif camera_distance >= LOD_MEDIUM_DIST:
		lod = LodLevel.MEDIUM

	var detail_root: Node3D = assembly["detail_root"]
	var motes_root: Node3D = assembly["motes_root"]
	var light: OmniLight3D = assembly["light"]

	if detail_root != null:
		detail_root.visible = (lod == LodLevel.HIGH)
	if motes_root != null:
		motes_root.visible = (lod != LodLevel.LOW)
	if light != null:
		light.visible = (lod != LodLevel.LOW)

	return lod


## Fuehrt die typspezifische Bewegungs-Choreografie aus (Frequenz = Takt, Stabilitaet = Ruhe vs. Unruhe, Kohaerenz = Synchronisation).
static func animate_assembly(
	assembly: Dictionary,
	delta: float,
	anim_time: float,
	frequency_hz: float,
	stability: float,
	coherence: float,
	lod_level: int
) -> void:
	var rhythm := 0.45 + frequency_hz * 0.95
	var instability := clampf(1.0 - stability, 0.0, 1.0)
	var disorder := clampf(1.0 - coherence, 0.0, 1.0)
	var move_style := String(assembly.get("movement_style", "grounded_precession"))

	var parts: Array = assembly["animated_parts"]
	for i in range(parts.size()):
		var p: Dictionary = parts[i]
		var node: Node3D = p["node"]
		if node == null or not node.visible:
			continue
		var phase_shift := float(p["phase"]) * (1.0 + disorder * 1.4)
		var spd := float(p["speed"]) * rhythm
		var axis: Vector3 = p["axis"]

		if move_style == "phase_shift_anomaly":
			# Fremdartige diskontinuierliche Phasenspruenge fuer Unbekannte Anomalien
			var step_pulse := 1.0 + pow(maxf(0.0, sin(anim_time * 3.0 + phase_shift)), 8.0) * 2.5
			node.rotate(axis, spd * step_pulse * delta)
		else:
			node.rotate(axis, spd * delta)

		var base_pos: Vector3 = p["base_pos"]
		var amp := float(p["amp"])
		if amp > 0.0001 and lod_level != LodLevel.LOW:
			var wave := sin(anim_time * (1.4 + frequency_hz * 1.8) + phase_shift)
			var jitter := Vector3.ZERO
			if instability > 0.25:
				jitter = Vector3(
					sin(anim_time * 7.5 + float(i) * 2.1),
					cos(anim_time * 6.8 + float(i) * 1.7),
					sin(anim_time * 8.2 - float(i) * 1.3)
				) * (instability - 0.25) * 0.14
			var radial_out := base_pos.normalized() if base_pos.length_squared() > 0.001 else Vector3.UP
			node.position = base_pos + radial_out * (wave * amp + instability * amp * 1.4) + jitter

	var motes_root: Node3D = assembly["motes_root"]
	if motes_root != null and motes_root.visible:
		motes_root.rotate_y(0.16 * rhythm * delta)
		if move_style == "organic_breathing":
			motes_root.position.y = sin(anim_time * 1.1) * 0.08
