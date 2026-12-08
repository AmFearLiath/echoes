class_name CosmicEnergyFieldRenderer
extends RefCounted

## Modulares System fuer weitlaeufige, volumetrische kosmische Energiefelder,
## organisch verzweigte Filamentnetzwerke und filamentgefuehrte Partikelstroeme (P1.2 Ext).
## Ersetzt geometrische Ring- und Kreisstrukturen durch mehrschichtige, organisch
## morphende Nebelschleier und verzweigte Energiebahnen – individuell je Phaenomenfamilie.
## Rein darstellend: veraendert niemals Simulationswerte.

const VOLUMETRIC_FIELD_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_inner_color : source_color = vec3(0.24, 0.92, 1.0);
uniform vec3 u_mid_color : source_color = vec3(0.56, 0.24, 0.98);
uniform vec3 u_outer_color : source_color = vec3(0.98, 0.30, 0.68);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.80;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.68;
uniform float u_instability : hint_range(0.0, 1.0) = 0.15;
uniform float u_coherence : hint_range(0.0, 1.0) = 0.85;
uniform float u_energy_density : hint_range(0.0, 1.5) = 0.85;
uniform float u_field_seed : hint_range(0.0, 20.0) = 1.0;
uniform float u_opacity_scale : hint_range(0.1, 1.5) = 0.85;
uniform float u_transition : hint_range(0.0, 1.0) = 1.0;
uniform float u_billboard : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	if (u_billboard > 0.5) {
		// Sanfte kameragerichtete Ausrichtung fuer die Haupt-Nebelschicht (PlaneMesh liegt in XZ -> +Y zur Kamera)
		vec3 scale_v = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
		mat4 mv = mat4(
			vec4(INV_VIEW_MATRIX[0].xyz * scale_v.x, 0.0),
			vec4(INV_VIEW_MATRIX[2].xyz * scale_v.y, 0.0),
			vec4(-INV_VIEW_MATRIX[1].xyz * scale_v.z, 0.0),
			MODEL_MATRIX[3]
		);
		MODELVIEW_MATRIX = VIEW_MATRIX * mv;
	}
}

float hash2(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	// Quintische Interpolation verhindert jegliche Block- oder Gitterkanten
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(hash2(i), hash2(i + vec2(1.0, 0.0)), u.x),
		mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm2(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	for (int i = 0; i < 4; i++) {
		v += a * noise2(p);
		p = rot * p * 2.02 + vec2(3.7, 2.1);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 0.99) {
		discard;
	}

	// Sanftes Ausblenden schraeger Ebenen bei streifendem Blickwinkel -> NULL harte Linien!
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float grazing_fade = mix(smoothstep(0.18, 0.62, ndotv), 1.0, u_billboard);
	if (grazing_fade < 0.005) {
		discard;
	}

	float t = TIME * (0.14 + u_frequency * 0.28);
	float angle = atan(p.y, p.x);

	// Seidiges Domain-Warping bricht jede Kreisform in organische Nebelarme auf
	vec2 q = vec2(
		fbm2(p * 1.85 + vec2(t * 0.32, u_field_seed)),
		fbm2(p * 1.85 + vec2(-t * 0.26, u_field_seed + 4.3))
	);
	float warp_amp = 0.28 + u_instability * 0.30;
	float cloud = fbm2(p * 2.35 + (q - 0.5) * (1.25 + warp_amp) - vec2(t * 0.22, -t * 0.16));

	// Sanfte seidige Nebelfilamente ohne scharfe Gitterfalten
	float wisp_a = smoothstep(0.32, 0.82, fbm2(p * 3.4 + (q - 0.5) * 1.45 + vec2(t * 0.24, u_field_seed * 0.7)));
	float wisp_b = smoothstep(0.42, 0.88, fbm2(p * 5.2 - (q - 0.5) * 1.35 - vec2(t * 0.34, u_field_seed)));
	float silk_web = wisp_a * 0.68 + wisp_b * 0.42;

	// Asymmetrische, weich verlaufende Energie-Auslaeufer statt rundem Rand
	float lobe = fbm2(vec2(cos(angle) * 1.45 + u_field_seed, sin(angle) * 1.45 + t * 0.18));
	float radial_edge = r / max(0.44, 0.58 + lobe * 0.38 + (q.x - 0.5) * 0.18);
	float outer_mask = pow(clamp(1.0 - smoothstep(0.24, 0.96, radial_edge), 0.0, 1.0), 1.85);
	float hard_border = pow(clamp(1.0 - smoothstep(0.68, 0.96, r), 0.0, 1.0), 1.6);
	// Kern bleibt klar lesbar (weiche zentrale Aussparung verhindert Weiss-Ueberstrahlung)
	float core_clear = smoothstep(0.11, 0.32, r);

	float wave_flow = 0.72 + 0.28 * sin(r * 6.5 - t * 2.2 + q.y * 3.6 * (1.15 - u_coherence * 0.4));

	vec3 col = mix(u_inner_color, u_mid_color, smoothstep(0.18, 0.60, radial_edge));
	col = mix(col, u_outer_color, smoothstep(0.44, 0.90, radial_edge) * (0.50 + cloud * 0.50));
	col += u_inner_color * silk_web * (0.38 + u_resonance * 0.32);

	float density = (cloud * 0.48 + silk_web * 0.52) * wave_flow * outer_mask * hard_border * core_clear;
	float alpha = density * grazing_fade * u_opacity_scale * (0.28 + u_resonance * 0.26 + u_energy_density * 0.12) * u_transition;

	ALBEDO = col * (0.62 + u_intensity * 0.52);
	ALPHA = clamp(alpha, 0.0, 0.38);
}
"""

const FILAMENT_NET_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_root_color : source_color = vec3(0.32, 0.95, 1.0);
uniform vec3 u_tip_color : source_color = vec3(0.84, 0.34, 1.0);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.80;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.68;
uniform float u_instability : hint_range(0.0, 1.0) = 0.15;
uniform float u_coherence : hint_range(0.0, 1.0) = 0.85;
uniform float u_branch_phase : hint_range(0.0, 12.0) = 0.0;
uniform float u_transition : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	// Organisches, fliessendes Wiegen entlang des Filaments (UV.x = 0 am Kern .. 1 an der Spitze)
	float u = clamp(UV.x, 0.0, 1.0);
	float t = TIME * (0.75 + u_frequency * 1.15);
	float sway_amp = (0.045 + u_instability * 0.11) * u * u;
	float wave_a = sin(u * 5.2 - t * 1.45 + u_branch_phase);
	float wave_b = cos(u * 4.1 + t * 1.10 - u_branch_phase * 0.7);
	VERTEX.x += wave_a * sway_amp;
	VERTEX.y += wave_b * sway_amp * 0.85;
	VERTEX.z += sin(u * 6.4 - t * 1.65 + u_branch_phase * 1.3) * sway_amp * 0.7;
}

void fragment() {
	float u = clamp(UV.x, 0.0, 1.0);
	float v = clamp(UV.y, 0.0, 1.0);
	float t = TIME * (0.9 + u_frequency * 1.6);

	// Sanftes Ein- und Auslaufen an Wurzel, Spitze und Seitenraendern
	float root_fade = smoothstep(0.0, 0.12, u);
	float tip_fade = pow(clamp(1.0 - smoothstep(0.45, 1.0, u), 0.0, 1.0), 1.35);
	float edge_fade = pow(sin(v * 3.14159265), 0.85);

	// Wandernde Lichtimpulse entlang des Filaments + organisches Verdichten/Aufloesen
	float pulse = pow(max(0.0, sin(u * 10.0 - t * 2.6 + u_branch_phase)), 3.2);
	float life_breath = 0.42 + 0.58 * sin(TIME * (0.45 + u_frequency * 0.35) + u_branch_phase * 1.7 + u * 2.5);
	float coh_boost = mix(life_breath, 0.72 + 0.28 * life_breath, u_coherence);

	vec3 col = mix(u_root_color, u_tip_color, pow(u, 0.75));
	col += vec3(0.85, 0.96, 1.0) * pulse * 0.65;

	float alpha = root_fade * tip_fade * edge_fade * coh_boost * (0.28 + pulse * 0.68) * (0.45 + u_resonance * 0.55) * u_transition;
	ALBEDO = col * (0.92 + u_intensity * 1.05);
	ALPHA = clamp(alpha, 0.0, 0.85);
}
"""

static var _field_shader: Shader = null
static var _filament_shader: Shader = null

# Typspezifische Energie- & Filamentprofile fuer alle 7 offiziellen Phaenomenfamilien
const FIELD_PROFILES := {
	"profile_resonance_structure": {
		"field_scale": 5.8,
		"veil_count": 3,
		"primary_branches": 7,
		"sub_branches_per_primary": 2,
		"reach_mult": 3.4,
		"curl": 0.95,
		"width_mult": 0.13,
		"opacity": 0.92,
		"stream_particles": 26,
	},
	"profile_origin_echo": {
		"field_scale": 5.4,
		"veil_count": 3,
		"primary_branches": 5,
		"sub_branches_per_primary": 2,
		"reach_mult": 3.3,
		"curl": 1.45,
		"width_mult": 0.16,
		"opacity": 0.88,
		"stream_particles": 24,
	},
	"profile_matter_formation": {
		"field_scale": 4.0,
		"veil_count": 2,
		"primary_branches": 4,
		"sub_branches_per_primary": 1,
		"reach_mult": 2.3,
		"curl": 0.55,
		"width_mult": 0.10,
		"opacity": 0.62,
		"stream_particles": 14,
	},
	"profile_stellar_phenomenon": {
		"field_scale": 6.6,
		"veil_count": 3,
		"primary_branches": 8,
		"sub_branches_per_primary": 2,
		"reach_mult": 3.8,
		"curl": 1.25,
		"width_mult": 0.18,
		"opacity": 0.96,
		"stream_particles": 28,
	},
	"profile_life_phenomenon": {
		"field_scale": 5.0,
		"veil_count": 2,
		"primary_branches": 6,
		"sub_branches_per_primary": 2,
		"reach_mult": 3.0,
		"curl": 1.30,
		"width_mult": 0.11,
		"opacity": 0.78,
		"stream_particles": 22,
	},
	"profile_consciousness_phenomenon": {
		"field_scale": 5.5,
		"veil_count": 2,
		"primary_branches": 7,
		"sub_branches_per_primary": 2,
		"reach_mult": 3.2,
		"curl": 0.65,
		"width_mult": 0.085,
		"opacity": 0.74,
		"stream_particles": 22,
	},
	"profile_unknown_anomaly": {
		"field_scale": 5.2,
		"veil_count": 3,
		"primary_branches": 6,
		"sub_branches_per_primary": 2,
		"reach_mult": 3.1,
		"curl": 1.65,
		"width_mult": 0.12,
		"opacity": 0.84,
		"stream_particles": 20,
	},
}


static func _get_field_shader() -> Shader:
	if _field_shader == null:
		_field_shader = Shader.new()
		_field_shader.code = VOLUMETRIC_FIELD_SHADER
	return _field_shader


static func _get_filament_shader() -> Shader:
	if _filament_shader == null:
		_filament_shader = Shader.new()
		_filament_shader.code = FILAMENT_NET_SHADER
	return _filament_shader


## Baut das vollstaendige volumetrische Energiefeld + verzweigte Filamentnetzwerk
## + filamentgefuehrte Partikelstroeme in die bestehende Assembly-Hierarchie ein.
static func build_energy_field(
	assembly: Dictionary,
	profile_id: String,
	base_radius: float,
	core_col: Color,
	accent_col: Color,
	sec_col: Color,
	seed_int: int
) -> Dictionary:
	var cfg: Dictionary = FIELD_PROFILES.get(profile_id, FIELD_PROFILES["profile_unknown_anomaly"])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_int ^ 0x51A7F3

	var field_root := Node3D.new()
	field_root.name = "CosmicEnergyFieldRoot"
	assembly["structure_root"].add_child(field_root)

	var filament_root := Node3D.new()
	filament_root.name = "VolumetricFilamentNetwork"
	assembly["structure_root"].add_child(filament_root)

	var sub_filament_root := Node3D.new()
	sub_filament_root.name = "SecondaryFilamentBranches"
	assembly["detail_root"].add_child(sub_filament_root)

	var field_mats: Array[ShaderMaterial] = []
	var filament_paths: Array[Array] = []

	# 1. Mehrschichtige, asymmetrisch gekippte volumetrische Nebelschleier (keine flachen Kreise!)
	var veil_count := int(cfg["veil_count"])
	var field_size := base_radius * float(cfg["field_scale"])
	var veil_tilts := [
		Vector3(16.0, 12.0, -18.0),
		Vector3(-48.0, 58.0, 26.0),
		Vector3(64.0, -44.0, 14.0),
	]
	for i in range(veil_count):
		var veil := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		var s := field_size * (1.0 - float(i) * 0.14)
		plane.size = Vector2(s, s)
		veil.mesh = plane
		veil.rotation_degrees = veil_tilts[i % veil_tilts.size()] + Vector3(
			rng.randf_range(-10.0, 10.0),
			rng.randf_range(-20.0, 20.0),
			rng.randf_range(-10.0, 10.0)
		)
		var mat := ShaderMaterial.new()
		mat.shader = _get_field_shader()
		mat.set_shader_parameter("u_inner_color", core_col)
		mat.set_shader_parameter("u_mid_color", accent_col)
		mat.set_shader_parameter("u_outer_color", sec_col)
		mat.set_shader_parameter("u_field_seed", rng.randf_range(0.5, 16.0))
		mat.set_shader_parameter("u_opacity_scale", float(cfg["opacity"]) * (0.95 if i == 0 else 0.62))
		mat.set_shader_parameter("u_billboard", 1.0 if i == 0 else 0.0)
		veil.material_override = mat
		# Erstes Nebelfeld bleibt auch bei MEDIUM/LOW sichtbar; zusaetzliche Ebenen in detail_root
		if i == 0:
			field_root.add_child(veil)
		else:
			assembly["detail_root"].add_child(veil)
		field_mats.append(mat)
		assembly["shader_mats"].append(mat)

		assembly["animated_parts"].append({
			"node": veil,
			"axis": Vector3(rng.randf_range(-0.2, 0.2), 1.0 if (i % 2 == 0) else -0.8, rng.randf_range(-0.2, 0.2)).normalized(),
			"speed": 0.055 + float(i) * 0.025,
			"base_pos": Vector3.ZERO,
			"amp": 0.0,
			"phase": float(i) * 2.1,
		})

	# 2. Organisch verzweigtes 3D-Filamentnetzwerk (Primaer- & Sekundaer-Verzweigungen)
	var primary_count := int(cfg["primary_branches"])
	var sub_count := int(cfg["sub_branches_per_primary"])
	var reach := base_radius * float(cfg["reach_mult"])
	var curl := float(cfg["curl"])
	var rib_w := base_radius * float(cfg["width_mult"])

	for b in range(primary_count):
		var az := float(b) * (TAU / float(primary_count)) + rng.randf_range(-0.34, 0.34)
		var el := rng.randf_range(-0.62, 0.62)
		var dir := Vector3(cos(az) * cos(el), sin(el), sin(az) * cos(el)).normalized()
		var branch_len := reach * rng.randf_range(0.72, 1.18)
		var pts := _generate_organic_branch_points(
			dir * (base_radius * 0.42),
			dir,
			branch_len,
			curl,
			rng,
			14
		)
		filament_paths.append(pts)

		var primary_mesh := _create_tapered_ribbon_along_points(pts, rib_w * rng.randf_range(0.75, 1.35))
		var p_node := MeshInstance3D.new()
		p_node.mesh = primary_mesh
		var p_mat := ShaderMaterial.new()
		p_mat.shader = _get_filament_shader()
		p_mat.set_shader_parameter("u_root_color", core_col.lerp(accent_col, 0.25 if (b % 2 == 0) else 0.55))
		p_mat.set_shader_parameter("u_tip_color", sec_col if (b % 2 == 0) else accent_col)
		p_mat.set_shader_parameter("u_branch_phase", rng.randf_range(0.0, 10.0))
		p_node.material_override = p_mat
		filament_root.add_child(p_node)
		field_mats.append(p_mat)
		assembly["shader_mats"].append(p_mat)

		# Feine verzweigte Seitenfilamente (in detail_root fuer sauberes LOD!)
		for s in range(sub_count):
			var split_idx := rng.randi_range(4, 8)
			var origin_pt: Vector3 = pts[split_idx]
			var base_tan := (pts[mini(pts.size() - 1, split_idx + 1)] - pts[maxi(0, split_idx - 1)]).normalized()
			var rand_axis := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)).normalized()
			var sub_dir := (base_tan * 0.68 + rand_axis * 0.65).normalized()
			var sub_len := branch_len * rng.randf_range(0.36, 0.62)
			var sub_pts := _generate_organic_branch_points(origin_pt, sub_dir, sub_len, curl * 1.25, rng, 9)
			filament_paths.append(sub_pts)

			var sub_node := MeshInstance3D.new()
			sub_node.mesh = _create_tapered_ribbon_along_points(sub_pts, rib_w * rng.randf_range(0.42, 0.68))
			var sub_mat := ShaderMaterial.new()
			sub_mat.shader = _get_filament_shader()
			sub_mat.set_shader_parameter("u_root_color", accent_col)
			sub_mat.set_shader_parameter("u_tip_color", sec_col.lerp(core_col, 0.35))
			sub_mat.set_shader_parameter("u_branch_phase", rng.randf_range(0.0, 10.0))
			sub_node.material_override = sub_mat
			sub_filament_root.add_child(sub_node)
			field_mats.append(sub_mat)
			assembly["shader_mats"].append(sub_mat)

	# Langsame organische Gesamt-Drift des Filamentnetzes
	assembly["animated_parts"].append({
		"node": filament_root,
		"axis": Vector3(0.12, 1.0, -0.08).normalized(),
		"speed": 0.045,
		"base_pos": Vector3.ZERO,
		"amp": 0.0,
		"phase": 0.5,
	})
	assembly["animated_parts"].append({
		"node": sub_filament_root,
		"axis": Vector3(0.12, 1.0, -0.08).normalized(),
		"speed": 0.045,
		"base_pos": Vector3.ZERO,
		"amp": 0.0,
		"phase": 0.5,
	})

	# 3. Filament-gefuehrter Partikelstrom (MultiMesh, 1 Draw-Call!)
	var stream_count := int(cfg["stream_particles"])
	var stream_mm_inst := MultiMeshInstance3D.new()
	stream_mm_inst.name = "FilamentStreamParticles"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var spark := CapsuleMesh.new()
	spark.radius = base_radius * 0.020
	spark.height = base_radius * 0.13
	spark.radial_segments = 6
	spark.rings = 3
	mm.mesh = spark
	mm.instance_count = stream_count

	var stream_seeds: Array[Dictionary] = []
	var palette := [core_col, accent_col, sec_col, Color(0.92, 0.97, 1.0)]
	for i in range(stream_count):
		var path_idx := i % maxi(1, filament_paths.size())
		stream_seeds.append({
			"path_idx": path_idx,
			"offset": rng.randf_range(0.0, 1.0),
			"speed": rng.randf_range(0.16, 0.42),
			"scale": rng.randf_range(0.55, 1.35),
		})
		mm.set_instance_color(i, palette[i % palette.size()] * rng.randf_range(0.85, 1.35))

	var p_mat := StandardMaterial3D.new()
	p_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	p_mat.vertex_color_use_as_albedo = true
	stream_mm_inst.multimesh = mm
	stream_mm_inst.material_override = p_mat
	assembly["motes_root"].add_child(stream_mm_inst)
	assembly["particle_count"] = int(assembly["particle_count"]) + stream_count

	return {
		"field_root": field_root,
		"filament_root": filament_root,
		"sub_filament_root": sub_filament_root,
		"field_mats": field_mats,
		"filament_paths": filament_paths,
		"stream_mm": mm,
		"stream_mm_inst": stream_mm_inst,
		"stream_seeds": stream_seeds,
	}


## Animiert die Partikelstroeme praezise entlang der tatsaechlichen Filament-Splines.
static func animate_filament_streams(
	field_data: Dictionary,
	anim_time: float,
	frequency_hz: float,
	lod_level: int
) -> void:
	if field_data.is_empty() or lod_level == ManifestationVisualIdentitySystem.LodLevel.LOW:
		return
	var mm_inst: MultiMeshInstance3D = field_data.get("stream_mm_inst", null)
	if mm_inst == null or not mm_inst.visible:
		return
	var mm: MultiMesh = field_data["stream_mm"]
	var paths: Array = field_data["filament_paths"]
	var seeds: Array = field_data["stream_seeds"]
	if paths.is_empty():
		return

	var tempo := 0.55 + frequency_hz * 0.85
	for i in range(seeds.size()):
		var sd: Dictionary = seeds[i]
		var pts: Array = paths[int(sd["path_idx"])]
		if pts.size() < 2:
			continue
		var u := fmod(anim_time * float(sd["speed"]) * tempo + float(sd["offset"]), 1.0)
		var f_idx := u * float(pts.size() - 1)
		var idx0 := clampi(int(floor(f_idx)), 0, pts.size() - 2)
		var frac := f_idx - float(idx0)
		var p0: Vector3 = pts[idx0]
		var p1: Vector3 = pts[idx0 + 1]
		var pos := p0.lerp(p1, frac)
		var tangent := (p1 - p0).normalized()
		if tangent.length_squared() < 0.0001:
			tangent = Vector3.UP
		var ref := Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
		var tx := ref.cross(tangent).normalized()
		var tz := tangent.cross(tx).normalized()
		var fade := maxf(0.15, sin(u * PI) * float(sd["scale"]))
		mm.set_instance_transform(i, Transform3D(Basis(tx * fade, tangent * fade, tz * fade), pos))


static func _generate_organic_branch_points(
	start_pos: Vector3,
	base_dir: Vector3,
	total_len: float,
	curl: float,
	rng: RandomNumberGenerator,
	steps: int
) -> Array[Vector3]:
	var pts: Array[Vector3] = []
	var ref := Vector3.UP if absf(base_dir.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
	var side_a := ref.cross(base_dir).normalized()
	var side_b := base_dir.cross(side_a).normalized()
	var phase_a := rng.randf_range(0.0, TAU)
	var phase_b := rng.randf_range(0.0, TAU)
	var twist_dir := 1.0 if rng.randf() > 0.5 else -1.0

	for i in range(steps):
		var u := float(i) / float(steps - 1)
		var curve_a := sin(u * PI * 1.45 + phase_a) * curl * total_len * 0.22 * u * twist_dir
		var curve_b := cos(u * PI * 1.25 + phase_b) * curl * total_len * 0.18 * u
		pts.append(start_pos + base_dir * (total_len * u) + side_a * curve_a + side_b * curve_b)
	return pts


## Erzeugt ein gekreuztes, spitz zulaufendes 3D-Volumen-Band entlang einer organischen Kurve
## (aus jedem Blickwinkel raeumlich sichtbar, null Ringgeometrie!).
static func _create_tapered_ribbon_along_points(points: Array[Vector3], base_width: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := points.size()
	if count < 2:
		return st.commit()

	for plane_pass in range(2):
		var left_pts: Array[Vector3] = []
		var right_pts: Array[Vector3] = []
		for i in range(count):
			var u := float(i) / float(count - 1)
			var p := points[i]
			var tan_v: Vector3
			if i == 0:
				tan_v = (points[1] - points[0]).normalized()
			elif i == count - 1:
				tan_v = (points[i] - points[i - 1]).normalized()
			else:
				tan_v = (points[i + 1] - points[i - 1]).normalized()
			if tan_v.length_squared() < 0.0001:
				tan_v = Vector3.UP
			var ref := Vector3.UP if absf(tan_v.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
			var side_x := ref.cross(tan_v).normalized()
			var side_y := tan_v.cross(side_x).normalized()
			var axis := side_x if plane_pass == 0 else side_y
			var w := base_width * (0.35 + 0.65 * sin(u * PI)) * (1.0 - u * 0.55)
			left_pts.append(p - axis * w * 0.5)
			right_pts.append(p + axis * w * 0.5)

		for i in range(count - 1):
			var u0 := float(i) / float(count - 1)
			var u1 := float(i + 1) / float(count - 1)
			st.set_uv(Vector2(u0, 0.0))
			st.add_vertex(left_pts[i])
			st.set_uv(Vector2(u1, 0.0))
			st.add_vertex(left_pts[i + 1])
			st.set_uv(Vector2(u1, 1.0))
			st.add_vertex(right_pts[i + 1])

			st.set_uv(Vector2(u0, 0.0))
			st.add_vertex(left_pts[i])
			st.set_uv(Vector2(u1, 1.0))
			st.add_vertex(right_pts[i + 1])
			st.set_uv(Vector2(u0, 1.0))
			st.add_vertex(right_pts[i])

	st.generate_normals()
	return st.commit()
