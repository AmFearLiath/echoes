class_name ManifestationVisual
extends Node3D

## Hochwertige, epische kosmische 3D-Darstellung einer Manifestations-Instanz (P1.1).
## Mehrschichtige prozedurale Shader: Domain-Warped 3D-Sternfeuer-Plasmakern, lebende
## Aurora-Membran, wirbelnde kosmische Resonanz-Akkretionsscheibe, dunkle Titan-Astrolab-Ringe
## mit laufenden Energierunen, facettierte Kristallknoten und Frequenz-Impulswellen.
## Rein darstellend: liest ausschliesslich Simulationswerte, veraendert niemals Simulationslogik.

const CORE_PLASMA_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_base_color : source_color = vec3(0.018, 0.008, 0.065);
uniform vec3 u_core_color : source_color = vec3(0.18, 0.90, 1.0);
uniform vec3 u_accent_color : source_color = vec3(0.54, 0.20, 0.98);
uniform vec3 u_peak_color : source_color = vec3(1.0, 0.34, 0.70);
uniform float u_resonance : hint_range(0.0, 1.0) = 0.82;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.64;
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;

varying vec3 v_local_pos;

void vertex() {
	v_local_pos = normalize(VERTEX);
}

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise3(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash3(i + vec3(0,0,0)), hash3(i + vec3(1,0,0)), f.x),
			mix(hash3(i + vec3(0,1,0)), hash3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash3(i + vec3(0,0,1)), hash3(i + vec3(1,0,1)), f.x),
			mix(hash3(i + vec3(0,1,1)), hash3(i + vec3(1,1,1)), f.x), f.y),
		f.z
	);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise3(p);
		p = p * 2.08 + vec3(3.1, 7.4, 5.2);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec3 p = normalize(v_local_pos);
	float t = TIME * (0.28 + u_frequency * 0.65);

	// 2-stufiges Domain-Warping fuer echte turbulente Sternfeuer-Plasmastroemungen
	vec3 q = vec3(
		fbm(p * 2.4 + vec3(t * 0.45, -t * 0.30, 0.0)),
		fbm(p * 2.4 + vec3(5.2, 1.3, t * 0.38)),
		fbm(p * 2.4 + vec3(-t * 0.35, 2.8, 4.1))
	);
	float f = fbm(p * 3.1 + q * 2.35 + vec3(0.0, t * 0.25, -t * 0.2));
	float ridge = 1.0 - abs(f * 2.0 - 1.0);
	float vein = pow(clamp(ridge, 0.0, 1.0), 3.6);
	float fine_arc = pow(clamp(1.0 - abs(fbm(p * 6.2 + q * 2.8 - vec3(t * 0.5)) * 2.0 - 1.0), 0.0, 1.0), 4.5);

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 2.4);
	float inner_depth = pow(ndotv, 1.6);

	// Tiefes kosmisches Obsidian-Violett kontrastiert mit gluehenden Cyan- & Magenta-Plasmaadern
	vec3 col = mix(u_base_color, u_accent_color * 0.72, smoothstep(0.26, 0.78, f));
	col = mix(col, u_core_color, clamp(vein * (0.85 + u_resonance * 0.55) + fine_arc * 0.7, 0.0, 1.0));
	col += vec3(0.85, 0.96, 1.0) * (vein * fine_arc * (0.85 + u_intensity * 0.6));
	col = mix(col, u_peak_color, fresnel * (0.65 + u_resonance * 0.35));

	ALBEDO = u_base_color * 0.45;
	METALLIC = 0.55;
	ROUGHNESS = 0.16;
	// Hoher Kontrast: dunkle Taeler bleiben tief, Adern & Kanten leuchten episch ohne Whiteout
	float em_scale = 0.36 + u_intensity * 0.48 + u_resonance * 0.24;
	EMISSION = col * em_scale + u_core_color * (vein * inner_depth * 0.62) + u_peak_color * (fresnel * 0.58);
}
"""

const AURORA_SHELL_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;

uniform vec3 u_color_a : source_color = vec3(0.22, 0.90, 1.0);
uniform vec3 u_color_b : source_color = vec3(0.85, 0.30, 0.95);
uniform float u_resonance : hint_range(0.0, 1.0) = 0.80;
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;

varying vec3 v_local;

void vertex() {
	v_local = normalize(VERTEX);
	float t = TIME * (1.2 + u_frequency * 1.8);
	float wave = sin(v_local.x * 5.0 + t) * cos(v_local.y * 5.0 - t * 0.8) * sin(v_local.z * 4.5 + t * 0.6);
	VERTEX += NORMAL * (wave * 0.022 * (0.4 + u_resonance * 0.8));
}

void fragment() {
	vec3 p = normalize(v_local);
	float t = TIME * (0.65 + u_frequency * 0.9);
	float angle = atan(p.z, p.x);
	float ribbon1 = sin(angle * 3.0 + p.y * 5.5 - t * 1.6);
	float ribbon2 = cos(angle * 5.0 - p.y * 4.0 + t * 1.2);
	float bands = smoothstep(0.35, 0.96, 0.5 + 0.5 * ribbon1 * ribbon2);

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float edge = pow(1.0 - ndotv, 1.8) * smoothstep(0.0, 0.25, ndotv);
	vec3 col = mix(u_color_a, u_color_b, 0.5 + 0.5 * sin(p.y * 3.5 + t));

	ALBEDO = col * (1.15 + u_resonance * 0.65);
	ALPHA = clamp((edge * 0.68 + bands * 0.24) * (0.35 + u_resonance * 0.55), 0.0, 0.52);
}
"""

const ACCRETION_DISC_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_inner_color : source_color = vec3(0.30, 0.94, 1.0);
uniform vec3 u_outer_color : source_color = vec3(0.62, 0.24, 0.98);
uniform vec3 u_highlight_color : source_color = vec3(1.0, 0.42, 0.72);
uniform float u_resonance : hint_range(0.0, 1.0) = 0.80;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.64;
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x),
		mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float r = length(uv);
	if (r > 1.0 || r < 0.22) {
		discard;
	}

	float theta = atan(uv.y, uv.x);
	float t = TIME * (0.38 + u_frequency * 0.75);

	// Logarithmische Galaxie-/Resonanz-Spiralarme
	float spiral_a = 0.5 + 0.5 * sin(theta * 3.0 - log(r + 0.04) * 8.5 - t * 1.4);
	float spiral_b = 0.5 + 0.5 * cos(theta * 5.0 - log(r + 0.08) * 12.0 + t * 0.9);
	float dust = noise2(vec2(theta * 2.5 - t * 0.4, r * 9.0 - t * 0.6));
	float rings = 0.65 + 0.35 * sin(r * 28.0 - t * 2.2);

	float arms = pow(mix(spiral_a, spiral_b, 0.42), 1.65) * (0.55 + 0.45 * dust) * rings;

	// Seidiger radialer Ein- und Ausblendverlauf ohne harte Kanten
	float inner_fade = smoothstep(0.22, 0.38, r);
	float outer_fade = pow(clamp(1.0 - smoothstep(0.45, 1.0, r), 0.0, 1.0), 1.75);
	float inner_ring_hot = exp(-pow((r - 0.34) * 11.0, 2.0)) * 0.9;

	vec3 col = mix(u_inner_color, u_outer_color, smoothstep(0.28, 0.88, r));
	col = mix(col, u_highlight_color, spiral_b * smoothstep(0.32, 0.78, r) * 0.48);
	col += u_inner_color * inner_ring_hot * 0.9;

	float alpha = (arms * 0.78 + inner_ring_hot * 0.55) * inner_fade * outer_fade * (0.55 + u_resonance * 0.50);
	ALBEDO = col * (1.10 + u_intensity * 0.95);
	ALPHA = clamp(alpha, 0.0, 0.74);
}
"""

const ORBITAL_RING_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_metal_color : source_color = vec3(0.09, 0.10, 0.17);
uniform vec3 u_glow_color : source_color = vec3(0.25, 0.90, 1.0);
uniform float u_resonance : hint_range(0.0, 1.0) = 0.80;
uniform float u_pulse_speed : hint_range(0.1, 4.0) = 1.2;
uniform float u_phase_offset : hint_range(0.0, 6.28) = 0.0;

void fragment() {
	// Laufende Energie-Impulse und feine Gravurlinien entlang des Metallrings
	float travel_a = pow(max(0.0, sin(UV.x * 6.2831853 * 2.0 - TIME * u_pulse_speed * 2.2 + u_phase_offset)), 8.0);
	float travel_b = pow(max(0.0, sin(UV.x * 6.2831853 * 6.0 + TIME * u_pulse_speed * 1.4)), 10.0) * 0.55;
	float groove = smoothstep(0.36, 0.50, abs(sin(UV.y * 3.14159265 * 2.0)));
	float circuit = (0.14 + travel_a * 1.35 + travel_b * 0.8) * (0.45 + 0.55 * groove);

	ALBEDO = u_metal_color;
	METALLIC = 0.90;
	ROUGHNESS = 0.20;
	EMISSION = u_glow_color * circuit * (0.75 + u_resonance * 1.15);
}
"""

const AURA_CORONA_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;

uniform vec3 u_color : source_color = vec3(0.36, 0.78, 1.0);
uniform float u_strength : hint_range(0.0, 1.5) = 0.55;

void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float halo = pow(1.0 - ndotv, 3.0) * smoothstep(0.0, 0.30, ndotv) * 1.85;
	float pulse = 0.92 + 0.08 * sin(TIME * 2.0);
	ALBEDO = u_color * (0.85 + u_strength * 0.55);
	ALPHA = clamp(halo * u_strength * 0.44 * pulse, 0.0, 0.34);
}
"""

var instance_id: String = ""
var _base_radius: float = 0.95
var _core_color: Color = Color("#64e8ff")
var _accent_color: Color = Color("#b46bff")
var _secondary_color: Color = Color("#ff4da6")

var _core_mesh: MeshInstance3D
var _core_shader_mat: ShaderMaterial
var _aurora_mesh: MeshInstance3D
var _aurora_shader_mat: ShaderMaterial
var _disc_mesh: MeshInstance3D
var _disc_shader_mat: ShaderMaterial
var _aura_mesh: MeshInstance3D
var _aura_shader_mat: ShaderMaterial
var _core_light: OmniLight3D
var _rings: Array[Node3D] = []
var _ring_speeds: Array[Vector3] = []
var _ring_shader_mats: Array[ShaderMaterial] = []
var _crystal_mats: Array[StandardMaterial3D] = []
var _motes_pivot: Node3D
var _motes_outer_pivot: Node3D

var _hover_ring: MeshInstance3D
var _selection_reticle: Node3D
var _focus_ring: MeshInstance3D

# Aktive Frequenz-Impulswellen nach Spielereingriff ("Beeinflussen")
var _ripples: Array[Dictionary] = []

var _is_hovered: bool = false
var _is_selected: bool = false
var _is_focused: bool = false
var _visual_intensity: float = 0.64
var _visual_resonance: float = 0.82
var _visual_frequency: float = 0.732


func setup(inst: ManifestationInstance, definition: Dictionary) -> void:
	instance_id = inst.instance_id
	name = "Visual_%s" % instance_id
	position = inst.position

	var vp: Dictionary = definition.get("visual_profile", {})
	_base_radius = float(vp.get("base_radius", 0.95))
	_core_color = Color(String(vp.get("core_color", "#64e8ff")))
	_accent_color = Color(String(vp.get("accent_color", "#b46bff")))
	_secondary_color = Color(String(vp.get("secondary_color", "#ff4da6")))
	var ring_count := clampi(int(vp.get("ring_count", 3)), 1, 3)

	_build_core()
	_build_accretion_disc()
	_build_orbital_rings(ring_count)
	_build_energy_motes()
	_build_pick_collider()
	_build_state_indicators()
	sync_from_instance(inst)


func _build_core() -> void:
	# 1. Innerer Sternfeuer-Plasmakern
	_core_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = _base_radius * 0.56
	sphere.height = _base_radius * 1.12
	sphere.radial_segments = 56
	sphere.rings = 36
	_core_mesh.mesh = sphere

	var core_shader := Shader.new()
	core_shader.code = CORE_PLASMA_SHADER
	_core_shader_mat = ShaderMaterial.new()
	_core_shader_mat.shader = core_shader
	_core_shader_mat.set_shader_parameter("u_base_color", Color(0.018, 0.008, 0.068))
	_core_shader_mat.set_shader_parameter("u_core_color", _core_color)
	_core_shader_mat.set_shader_parameter("u_accent_color", _accent_color)
	_core_shader_mat.set_shader_parameter("u_peak_color", _secondary_color)
	_core_mesh.material_override = _core_shader_mat
	add_child(_core_mesh)

	# 2. Lebende atmende Aurora-Energiehuelle
	_aurora_mesh = MeshInstance3D.new()
	var aurora_sphere := SphereMesh.new()
	aurora_sphere.radius = _base_radius * 0.67
	aurora_sphere.height = _base_radius * 1.34
	aurora_sphere.radial_segments = 44
	aurora_sphere.rings = 28
	_aurora_mesh.mesh = aurora_sphere

	var aurora_shader := Shader.new()
	aurora_shader.code = AURORA_SHELL_SHADER
	_aurora_shader_mat = ShaderMaterial.new()
	_aurora_shader_mat.shader = aurora_shader
	_aurora_shader_mat.set_shader_parameter("u_color_a", _core_color)
	_aurora_shader_mat.set_shader_parameter("u_color_b", _secondary_color)
	_aurora_mesh.material_override = _aurora_shader_mat
	add_child(_aurora_mesh)

	# 3. Aeussere atmosphaerische Fresnel-Korona
	_aura_mesh = MeshInstance3D.new()
	var aura_sphere := SphereMesh.new()
	aura_sphere.radius = _base_radius * 1.04
	aura_sphere.height = _base_radius * 2.08
	aura_sphere.radial_segments = 36
	aura_sphere.rings = 24
	_aura_mesh.mesh = aura_sphere

	var aura_shader := Shader.new()
	aura_shader.code = AURA_CORONA_SHADER
	_aura_shader_mat = ShaderMaterial.new()
	_aura_shader_mat.shader = aura_shader
	_aura_shader_mat.set_shader_parameter("u_color", _core_color.lerp(_accent_color, 0.35))
	_aura_mesh.material_override = _aura_shader_mat
	add_child(_aura_mesh)

	_core_light = OmniLight3D.new()
	_core_light.light_color = _core_color.lerp(_accent_color, 0.25)
	_core_light.light_energy = 3.2
	_core_light.omni_range = _base_radius * 11.5
	add_child(_core_light)


func _build_accretion_disc() -> void:
	_disc_mesh = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	var disc_size := _base_radius * 4.4
	plane.size = Vector2(disc_size, disc_size)
	_disc_mesh.mesh = plane
	_disc_mesh.rotation_degrees = Vector3(14.0, 0.0, -18.0)

	var disc_shader := Shader.new()
	disc_shader.code = ACCRETION_DISC_SHADER
	_disc_shader_mat = ShaderMaterial.new()
	_disc_shader_mat.shader = disc_shader
	_disc_shader_mat.set_shader_parameter("u_inner_color", _core_color)
	_disc_shader_mat.set_shader_parameter("u_outer_color", _accent_color)
	_disc_shader_mat.set_shader_parameter("u_highlight_color", _secondary_color)
	_disc_mesh.material_override = _disc_shader_mat
	add_child(_disc_mesh)


func _build_orbital_rings(ring_count: int) -> void:
	var radii := [_base_radius * 1.08, _base_radius * 1.46, _base_radius * 1.88]
	var tilts := [
		Vector3(24.0, 0.0, 16.0),
		Vector3(-44.0, 32.0, -26.0),
		Vector3(64.0, -48.0, 22.0),
	]
	var speeds := [
		Vector3(0.08, 0.42, 0.06),
		Vector3(-0.18, -0.28, 0.14),
		Vector3(0.11, 0.21, -0.15),
	]
	var accents := [_core_color, _accent_color, _secondary_color]

	var ring_shader := Shader.new()
	ring_shader.code = ORBITAL_RING_SHADER

	for i in range(ring_count):
		var ring_pivot := Node3D.new()
		ring_pivot.name = "OrbitalRing_%d" % i
		ring_pivot.rotation_degrees = tilts[i]
		add_child(ring_pivot)

		# Geformter dunkler Titan-Astrolab-Ring mit laufenden Energierunen
		var ring_mesh := MeshInstance3D.new()
		var torus := TorusMesh.new()
		var r := float(radii[i])
		var tube := _base_radius * (0.044 - float(i) * 0.006)
		torus.inner_radius = maxf(0.1, r - tube)
		torus.outer_radius = r + tube
		torus.rings = 80
		torus.ring_segments = 20
		ring_mesh.mesh = torus

		var ring_mat := ShaderMaterial.new()
		ring_mat.shader = ring_shader
		ring_mat.set_shader_parameter("u_metal_color", Color(0.08, 0.095, 0.165))
		ring_mat.set_shader_parameter("u_glow_color", accents[i])
		ring_mat.set_shader_parameter("u_pulse_speed", 1.1 + float(i) * 0.35)
		ring_mat.set_shader_parameter("u_phase_offset", float(i) * 2.1)
		ring_mesh.material_override = ring_mat
		ring_pivot.add_child(ring_mesh)
		_ring_shader_mats.append(ring_mat)

		# Filigraner paralleler Lichtfaden-Begleitring fuer architektonische Tiefe
		var filigree_mesh := MeshInstance3D.new()
		var fil_torus := TorusMesh.new()
		var r_fil := r + tube * 2.2
		fil_torus.inner_radius = maxf(0.05, r_fil - tube * 0.22)
		fil_torus.outer_radius = r_fil + tube * 0.22
		fil_torus.rings = 72
		fil_torus.ring_segments = 10
		filigree_mesh.mesh = fil_torus

		var fil_mat := StandardMaterial3D.new()
		fil_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fil_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		fil_mat.albedo_color = accents[i] * Color(1.0, 1.0, 1.0, 0.42)
		filigree_mesh.material_override = fil_mat
		ring_pivot.add_child(filigree_mesh)

		# Schwebende facettierte Kristallknoten (Oktaeder-Prismen) als harmonische Anker
		var crystal_mat := StandardMaterial3D.new()
		crystal_mat.albedo_color = Color(0.08, 0.11, 0.20)
		crystal_mat.metallic = 0.85
		crystal_mat.roughness = 0.14
		crystal_mat.emission_enabled = true
		crystal_mat.emission = accents[i]
		crystal_mat.emission_energy_multiplier = 2.4
		_crystal_mats.append(crystal_mat)

		var node_count := 4 if i < 2 else 6
		for k in range(node_count):
			var angle := float(k) * (TAU / float(node_count)) + float(i) * 0.45
			var crystal_holder := Node3D.new()
			crystal_holder.position = Vector3(cos(angle) * r, 0.0, sin(angle) * r)
			crystal_holder.rotation.y = -angle
			ring_pivot.add_child(crystal_holder)

			var c_size := _base_radius * (0.075 - float(i) * 0.012)
			var top_pyr := MeshInstance3D.new()
			var cone_top := CylinderMesh.new()
			cone_top.top_radius = 0.002
			cone_top.bottom_radius = c_size
			cone_top.height = c_size * 1.45
			cone_top.radial_segments = 4
			top_pyr.mesh = cone_top
			top_pyr.position.y = c_size * 0.72
			top_pyr.material_override = crystal_mat
			crystal_holder.add_child(top_pyr)

			var bot_pyr := MeshInstance3D.new()
			var cone_bot := CylinderMesh.new()
			cone_bot.top_radius = c_size
			cone_bot.bottom_radius = 0.002
			cone_bot.height = c_size * 1.45
			cone_bot.radial_segments = 4
			bot_pyr.mesh = cone_bot
			bot_pyr.position.y = -c_size * 0.72
			bot_pyr.material_override = crystal_mat
			crystal_holder.add_child(bot_pyr)

		_rings.append(ring_pivot)
		_ring_speeds.append(speeds[i])


func _build_energy_motes() -> void:
	_motes_pivot = Node3D.new()
	_motes_pivot.name = "EnergyMotesInner"
	add_child(_motes_pivot)

	_motes_outer_pivot = Node3D.new()
	_motes_outer_pivot.name = "EnergyMotesOuter"
	add_child(_motes_outer_pivot)

	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = _base_radius * 0.036
	mote_mesh.height = _base_radius * 0.072
	mote_mesh.radial_segments = 8
	mote_mesh.rings = 6

	var palette := [_core_color, _accent_color, _secondary_color, Color(0.88, 0.96, 1.0)]
	var rng := RandomNumberGenerator.new()
	rng.seed = instance_id.hash()

	for i in range(28):
		var m := MeshInstance3D.new()
		m.mesh = mote_mesh
		var theta := rng.randf_range(0.0, TAU)
		var elev := rng.randf_range(-0.65, 0.65)
		var is_outer := i >= 16
		var dist := _base_radius * (rng.randf_range(1.75, 2.55) if is_outer else rng.randf_range(1.05, 1.75))
		m.position = Vector3(cos(theta) * cos(elev), sin(elev) * 0.65, sin(theta) * cos(elev)) * dist
		var s := rng.randf_range(0.55, 1.45)
		m.scale = Vector3.ONE * s

		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_color = palette[i % palette.size()] * rng.randf_range(0.85, 1.35)
		m.material_override = mat
		if is_outer:
			_motes_outer_pivot.add_child(m)
		else:
			_motes_pivot.add_child(m)


func _build_pick_collider() -> void:
	var body := StaticBody3D.new()
	body.name = "PickBody"
	body.set_meta("instance_id", instance_id)
	var shape_node := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = _base_radius * 1.95
	shape_node.shape = sphere_shape
	body.add_child(shape_node)
	add_child(body)


func _build_state_indicators() -> void:
	_hover_ring = _create_indicator_torus(_base_radius * 2.18, 0.015, Color(0.55, 0.94, 1.0, 0.72))
	_hover_ring.visible = false
	add_child(_hover_ring)

	_selection_reticle = Node3D.new()
	_selection_reticle.name = "SelectionReticle"
	_selection_reticle.visible = false
	add_child(_selection_reticle)

	var sel_ring := _create_indicator_torus(_base_radius * 2.28, 0.022, Color(0.45, 0.96, 1.0, 0.95))
	_selection_reticle.add_child(sel_ring)
	for i in range(4):
		var tick := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(_base_radius * 0.24, 0.022, 0.022)
		tick.mesh = box
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.55, 0.98, 1.0)
		tick.material_override = mat
		var angle := float(i) * (PI * 0.5)
		var r := _base_radius * 2.42
		tick.position = Vector3(cos(angle) * r, 0.0, sin(angle) * r)
		tick.rotation.y = -angle
		_selection_reticle.add_child(tick)

	_focus_ring = _create_indicator_torus(_base_radius * 2.58, 0.018, Color(0.76, 0.45, 1.0, 0.85))
	_focus_ring.rotation_degrees = Vector3(32.0, 0.0, -24.0)
	_focus_ring.visible = false
	add_child(_focus_ring)


func _create_indicator_torus(radius: float, tube: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = maxf(0.05, radius - tube)
	torus.outer_radius = radius + tube
	torus.rings = 72
	torus.ring_segments = 12
	mi.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = col
	mi.material_override = mat
	return mi


func sync_from_instance(inst: ManifestationInstance) -> void:
	position = inst.position
	_visual_intensity = inst.intensity
	_visual_resonance = inst.resonance
	_visual_frequency = inst.frequency_hz

	var core_scale := 0.90 + inst.intensity * 0.22
	if _core_mesh != null:
		_core_mesh.scale = Vector3.ONE * core_scale
	if _aurora_mesh != null:
		_aurora_mesh.scale = Vector3.ONE * (core_scale * 1.02)
	if _core_shader_mat != null:
		_core_shader_mat.set_shader_parameter("u_resonance", inst.resonance)
		_core_shader_mat.set_shader_parameter("u_intensity", inst.intensity)
		_core_shader_mat.set_shader_parameter("u_frequency", inst.frequency_hz)
	if _aurora_shader_mat != null:
		_aurora_shader_mat.set_shader_parameter("u_resonance", inst.resonance)
		_aurora_shader_mat.set_shader_parameter("u_frequency", inst.frequency_hz)
	if _disc_shader_mat != null:
		_disc_shader_mat.set_shader_parameter("u_resonance", inst.resonance)
		_disc_shader_mat.set_shader_parameter("u_intensity", inst.intensity)
		_disc_shader_mat.set_shader_parameter("u_frequency", inst.frequency_hz)
	if _aura_shader_mat != null:
		_aura_shader_mat.set_shader_parameter("u_strength", 0.35 + inst.resonance * 0.72)
	if _core_light != null:
		_core_light.light_energy = 2.4 + inst.intensity * 2.8 + inst.resonance * 1.1
	for ring_mat in _ring_shader_mats:
		ring_mat.set_shader_parameter("u_resonance", inst.resonance)
	for c_mat in _crystal_mats:
		c_mat.emission_energy_multiplier = 1.6 + inst.resonance * 2.2


## Loest eine epische Doppel-Frequenz-Impulswelle aus, sobald der Spieler die Frequenz abstimmt.
func trigger_frequency_ripple(delta_freq: float) -> void:
	var primary_col := Color(0.32, 0.96, 1.0, 0.95) if delta_freq >= 0.0 else Color(0.96, 0.44, 0.92, 0.95)
	var secondary_col := Color(0.74, 0.46, 1.0, 0.78)
	for layer_idx in range(2):
		var col := primary_col if layer_idx == 0 else secondary_col
		var ripple := _create_indicator_torus(_base_radius * (0.95 + float(layer_idx) * 0.25), 0.045 - float(layer_idx) * 0.012, col)
		ripple.rotation_degrees = Vector3(12.0 + float(layer_idx) * 28.0, float(layer_idx) * 35.0, -14.0 * float(layer_idx))
		add_child(ripple)
		_ripples.append({
			"node": ripple,
			"mat": ripple.material_override,
			"age": -float(layer_idx) * 0.14,
			"duration": 1.45,
			"color": col,
		})


func set_interaction_state(hovered: bool, selected: bool, focused: bool) -> void:
	_is_hovered = hovered
	_is_selected = selected
	_is_focused = focused
	if _hover_ring != null:
		_hover_ring.visible = _is_hovered and not _is_selected
	if _selection_reticle != null:
		_selection_reticle.visible = _is_selected
	if _focus_ring != null:
		_focus_ring.visible = _is_focused


func _process(delta: float) -> void:
	var speed_mult := 0.55 + _visual_frequency * 0.85
	for i in range(_rings.size()):
		var ring := _rings[i]
		var spd := _ring_speeds[i] * speed_mult
		ring.rotate_x(spd.x * delta)
		ring.rotate_y(spd.y * delta)
		ring.rotate_z(spd.z * delta)

	if _disc_mesh != null:
		_disc_mesh.rotate_y((0.08 + _visual_frequency * 0.14) * delta)
	if _motes_pivot != null:
		_motes_pivot.rotate_y(0.24 * speed_mult * delta)
		_motes_pivot.rotate_x(0.06 * delta)
	if _motes_outer_pivot != null:
		_motes_outer_pivot.rotate_y(-0.15 * speed_mult * delta)
		_motes_outer_pivot.rotate_z(0.05 * delta)
	if _selection_reticle != null and _selection_reticle.visible:
		_selection_reticle.rotate_y(0.32 * delta)
	if _focus_ring != null and _focus_ring.visible:
		_focus_ring.rotate_z(-0.24 * delta)

	# Aktive Frequenz-Impulswellen expandieren und ausblenden
	var idx := _ripples.size() - 1
	while idx >= 0:
		var r: Dictionary = _ripples[idx]
		r["age"] = float(r["age"]) + delta
		var age := float(r["age"])
		var node: MeshInstance3D = r["node"]
		if age < 0.0:
			node.visible = false
			idx -= 1
			continue
		node.visible = true
		var t := age / float(r["duration"])
		if t >= 1.0:
			node.queue_free()
			_ripples.remove_at(idx)
		else:
			var scale_v := 1.0 + t * 3.8
			node.scale = Vector3(scale_v, 1.0, scale_v)
			var mat: StandardMaterial3D = r["mat"]
			var base_col: Color = r["color"]
			mat.albedo_color = Color(base_col.r, base_col.g, base_col.b, (1.0 - t) * (1.0 - t) * 0.95)
		idx -= 1
