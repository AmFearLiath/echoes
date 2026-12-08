class_name VisualShaderLibrary
extends RefCounted

## Zentraler GPU-Shader-Cache fuer das ECHOES ManifestationVisualIdentitySystem (P1.2).
## Kompiliert jeden prozeduralen Shader genau einmal fuer alle Instanzen (Skalierung bis 200+).

static var _cache: Dictionary = {}

const SHADER_SOURCES := {
	"starfire_lattice": """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_base_color : source_color = vec3(0.025, 0.015, 0.075);
uniform vec3 u_core_color : source_color = vec3(0.20, 0.92, 1.0);
uniform vec3 u_accent_color : source_color = vec3(0.56, 0.24, 0.98);
uniform vec3 u_peak_color : source_color = vec3(1.0, 0.42, 0.72);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.82;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.64;
uniform float u_instability : hint_range(0.0, 1.0) = 0.15;
uniform float u_energy_density : hint_range(0.0, 1.5) = 0.85;

varying vec3 v_local;

void vertex() {
	v_local = normalize(VERTEX);
	float t = TIME * (1.2 + u_frequency * 1.9);
	float tremor = sin(v_local.x * 9.0 + t * 2.4) * cos(v_local.y * 8.0 - t * 2.1) * u_instability * 0.06;
	VERTEX += NORMAL * tremor;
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
		p = p * 2.06 + vec3(3.1, 6.7, 4.9);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec3 p = normalize(v_local);
	float t = TIME * (0.25 + u_frequency * 0.65);
	vec3 q = vec3(
		fbm(p * 2.5 + vec3(t * 0.4, -t * 0.25, 0.0)),
		fbm(p * 2.5 + vec3(4.8, 1.6, t * 0.32)),
		fbm(p * 2.5 + vec3(-t * 0.3, 2.9, 3.7))
	);
	float f = fbm(p * 3.2 + q * (1.8 + u_instability * 1.4));
	float seam = pow(clamp(1.0 - abs(f * 2.0 - 1.0), 0.0, 1.0), 3.4);
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 2.3);

	vec3 col = mix(u_base_color, u_accent_color * 0.78, smoothstep(0.28, 0.80, f) * (0.65 + u_energy_density * 0.35));
	col = mix(col, u_core_color, clamp(seam * (0.85 + u_resonance * 0.55), 0.0, 1.0));
	col = mix(col, u_peak_color, fresnel * (0.55 + u_resonance * 0.40));

	ALBEDO = u_base_color * 0.5;
	METALLIC = 0.72;
	ROUGHNESS = 0.16;
	float em = (0.34 + u_intensity * 0.68) * (0.72 + u_energy_density * 0.35);
	EMISSION = col * em + u_core_color * (seam * 0.78 * u_energy_density);
}
""",

	"echo_membrane": """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_core_color : source_color = vec3(0.48, 0.52, 1.0);
uniform vec3 u_accent_color : source_color = vec3(0.25, 0.92, 1.0);
uniform vec3 u_peak_color : source_color = vec3(0.92, 0.42, 1.0);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.62;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.70;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.55;
uniform float u_instability : hint_range(0.0, 1.0) = 0.15;
uniform float u_coherence : hint_range(0.0, 1.0) = 0.80;

varying vec3 v_local;

void vertex() {
	v_local = normalize(VERTEX);
	float t = TIME * (0.9 + u_frequency * 1.45);
	// Organisches, schwereloses Wellen-Atmen (keine starre Kugel!)
	float stretch = sin(v_local.y * 3.2 - t) * 0.11 + cos(v_local.x * 2.8 + t * 0.85) * 0.08;
	float ripple = sin(v_local.z * 7.0 + t * 2.2) * (0.025 + u_instability * 0.075);
	VERTEX += NORMAL * (stretch * (0.6 + u_resonance * 0.5) + ripple);
}

void fragment() {
	vec3 p = normalize(v_local);
	float t = TIME * (0.7 + u_frequency * 1.15);
	float angle = atan(p.z, p.x);
	float band1 = 0.5 + 0.5 * sin(p.y * 9.0 + sin(angle * 2.0 + t) * 1.8 - t * 2.2);
	float band2 = 0.5 + 0.5 * cos(angle * 3.0 - p.y * 6.0 + t * 1.4);
	float wave = mix(band1, band1 * band2, 1.0 - u_coherence * 0.55);
	float crest = pow(clamp(wave, 0.0, 1.0), 2.2);

	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float silk_rim = pow(1.0 - ndotv, 1.75) * 1.25 + pow(ndotv, 2.2) * 0.35;

	vec3 col = mix(u_core_color, u_accent_color, crest);
	col = mix(col, u_peak_color, pow(1.0 - ndotv, 2.6) * (0.5 + u_resonance * 0.4));

	ALBEDO = col * (0.78 + u_intensity * 0.95);
	ALPHA = clamp((silk_rim * 0.52 + crest * 0.38) * (0.48 + u_resonance * 0.45), 0.0, 0.78);
}
""",

	"echo_ribbon": """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_color_a : source_color = vec3(0.32, 0.90, 1.0);
uniform vec3 u_color_b : source_color = vec3(0.84, 0.38, 1.0);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.62;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.72;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.55;

void fragment() {
	float end_fade = sin(clamp(UV.x, 0.0, 1.0) * 3.14159265);
	float edge_fade = sin(clamp(UV.y, 0.0, 1.0) * 3.14159265);
	float t = TIME * (1.2 + u_frequency * 1.8);
	float shimmer = 0.55 + 0.45 * sin(UV.x * 16.0 - t * 2.4);
	float silk = pow(end_fade, 0.85) * pow(edge_fade, 0.65);
	vec3 col = mix(u_color_a, u_color_b, UV.x);
	ALBEDO = col * (0.95 + u_intensity * 0.95);
	ALPHA = clamp(silk * shimmer * (0.35 + u_resonance * 0.55), 0.0, 0.82);
}
""",

	"sculpted_arc": """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_metal_color : source_color = vec3(0.075, 0.09, 0.16);
uniform vec3 u_glow_color : source_color = vec3(0.24, 0.92, 1.0);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.80;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.64;
uniform float u_phase_offset : hint_range(0.0, 6.28) = 0.0;

void fragment() {
	float t = TIME * (0.9 + u_frequency * 1.6);
	float pulse = pow(max(0.0, sin(UV.x * 6.2831853 * 1.5 - t * 2.2 + u_phase_offset)), 6.0);
	float edge_line = smoothstep(0.32, 0.50, abs(UV.y - 0.5) * 2.0);
	float end_glow = pow(sin(clamp(UV.x, 0.0, 1.0) * 3.14159265), 0.6);

	ALBEDO = u_metal_color;
	METALLIC = 0.92;
	ROUGHNESS = 0.18;
	EMISSION = u_glow_color * (0.20 + pulse * 1.45 + edge_line * 0.55) * end_glow * (0.65 + u_intensity * 0.75 + u_resonance * 0.45);
}
""",

	"interference_field": """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_inner_color : source_color = vec3(0.22, 0.92, 1.0);
uniform vec3 u_outer_color : source_color = vec3(0.62, 0.28, 1.0);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.80;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.64;
uniform float u_coherence : hint_range(0.0, 1.0) = 0.85;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float r = length(uv);
	if (r > 1.0 || r < 0.24) {
		discard;
	}
	float theta = atan(uv.y, uv.x);
	float t = TIME * (0.8 + u_frequency * 1.35);
	// Stehende Interferenz-Knotenpunkte statt geschlossener Ringe
	float standing_r = pow(0.5 + 0.5 * sin(r * 22.0 - t * 2.4), 2.2);
	float standing_a = 0.55 + 0.45 * cos(theta * 3.0 + sin(r * 6.0 - t) * (1.2 - u_coherence * 0.6));
	float inner_fade = smoothstep(0.24, 0.38, r);
	float outer_fade = pow(clamp(1.0 - smoothstep(0.45, 1.0, r), 0.0, 1.0), 1.9);

	vec3 col = mix(u_inner_color, u_outer_color, smoothstep(0.28, 0.92, r));
	float alpha = standing_r * standing_a * inner_fade * outer_fade * (0.28 + u_resonance * 0.46);
	ALBEDO = col * (0.90 + u_intensity * 0.75);
	ALPHA = clamp(alpha, 0.0, 0.56);
}
""",

	"matter_basalt": """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_rock_color : source_color = vec3(0.11, 0.10, 0.13);
uniform vec3 u_vein_color : source_color = vec3(0.95, 0.54, 0.22);
uniform float u_energy_density : hint_range(0.0, 1.5) = 0.70;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.50;
uniform float u_frequency : hint_range(0.05, 2.0) = 0.45;

varying vec3 v_local;

void vertex() {
	v_local = VERTEX;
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

void fragment() {
	float grain = noise3(v_local * 5.2);
	float strata = noise3(v_local * 2.4 + vec3(grain * 1.4));
	float crack = pow(clamp(1.0 - abs(strata * 2.0 - 1.0), 0.0, 1.0), 6.5);
	float breath = 0.82 + 0.18 * sin(TIME * (0.6 + u_frequency));

	ALBEDO = u_rock_color * (0.72 + grain * 0.58);
	METALLIC = 0.35;
	ROUGHNESS = 0.72 - grain * 0.20;
	EMISSION = u_vein_color * crack * (0.65 + u_intensity * 1.15) * u_energy_density * breath;
}
""",

	"stellar_photosphere": """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_deep_color : source_color = vec3(0.45, 0.08, 0.03);
uniform vec3 u_mid_color : source_color = vec3(1.0, 0.48, 0.10);
uniform vec3 u_hot_color : source_color = vec3(1.0, 0.92, 0.68);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.85;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.85;
uniform float u_instability : hint_range(0.0, 1.0) = 0.25;

varying vec3 v_local;

void vertex() {
	v_local = normalize(VERTEX);
	float t = TIME * (0.7 + u_frequency * 1.1);
	float boil = sin(v_local.x * 7.5 + t) * cos(v_local.y * 7.0 - t * 1.2) * (0.018 + u_instability * 0.045);
	VERTEX += NORMAL * boil;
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
		p = p * 2.1 + vec3(2.3, 5.1, 7.9);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec3 p = normalize(v_local);
	float t = TIME * (0.28 + u_frequency * 0.45);
	float n1 = fbm(p * 4.2 + vec3(t, -t * 0.6, t * 0.3));
	float n2 = fbm(p * 7.8 + vec3(n1 * 2.0, t * 0.5, 0.0));
	float cell = smoothstep(0.22, 0.85, mix(n1, n2, 0.55));
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float limb = pow(1.0 - ndotv, 2.0);

	vec3 col = mix(u_deep_color, u_mid_color, cell);
	col = mix(col, u_hot_color, pow(cell, 2.4));
	col = mix(col, u_mid_color * 1.2, limb * 0.65);

	ALBEDO = u_deep_color;
	ROUGHNESS = 0.4;
	EMISSION = col * (0.68 + u_intensity * 0.82);
}
""",

	"life_cytoplasm": """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_outer_color : source_color = vec3(0.08, 0.72, 0.58);
uniform vec3 u_inner_color : source_color = vec3(0.28, 1.0, 0.78);
uniform vec3 u_accent_color : source_color = vec3(0.58, 0.36, 0.96);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.55;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.72;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.62;
uniform float u_instability : hint_range(0.0, 1.0) = 0.15;

varying vec3 v_local;

void vertex() {
	v_local = normalize(VERTEX);
	float t = TIME * (1.1 + u_frequency * 1.4);
	float breathe = sin(t + v_local.y * 2.5) * 0.06 + cos(v_local.x * 4.0 - t * 0.9) * (0.03 + u_instability * 0.05);
	VERTEX += NORMAL * breathe;
}

void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 2.0);
	float nucleus = pow(ndotv, 2.6);
	float pulse = 0.78 + 0.22 * sin(TIME * (1.5 + u_frequency * 2.0) + v_local.y * 4.0);

	vec3 col = mix(u_outer_color * 0.35, u_inner_color, nucleus * 0.85);
	col = mix(col, u_accent_color, fresnel * 0.75);

	ALBEDO = u_outer_color * 0.35;
	ROUGHNESS = 0.14;
	METALLIC = 0.1;
	EMISSION = col * (0.45 + u_intensity * 0.65 + u_resonance * 0.25) * pulse;
}
""",

	"consciousness_lattice": """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_glass_color : source_color = vec3(0.14, 0.22, 0.36);
uniform vec3 u_signal_color : source_color = vec3(0.75, 0.94, 1.0);
uniform vec3 u_gold_color : source_color = vec3(1.0, 0.86, 0.54);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.90;
uniform float u_resonance : hint_range(0.0, 1.0) = 0.85;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.70;

varying vec3 v_local;

void vertex() {
	v_local = normalize(VERTEX);
}

void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - ndotv, 2.2);
	float t = TIME * (1.4 + u_frequency * 2.2);
	float scan = pow(0.5 + 0.5 * sin(v_local.y * 14.0 - t * 2.5), 5.0);
	vec3 col = mix(u_signal_color, u_gold_color, scan * 0.65 + rim * 0.35);

	ALBEDO = u_glass_color;
	METALLIC = 0.85;
	ROUGHNESS = 0.08;
	EMISSION = col * (0.42 + rim * 0.95 + scan * 0.90) * (0.65 + u_intensity * 0.55 + u_resonance * 0.30);
}
""",

	"anomaly_horizon": """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_rim_color : source_color = vec3(1.0, 0.22, 0.74);
uniform vec3 u_edge_white : source_color = vec3(0.88, 0.95, 1.0);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.80;
uniform float u_instability : hint_range(0.0, 1.0) = 0.50;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.70;

varying vec3 v_local;

void vertex() {
	v_local = normalize(VERTEX);
	float t = TIME * (1.5 + u_frequency * 2.0);
	// Gebrochene, asymmetrische Raumzeit-Verzerrung
	float step_t = floor(t * 2.5) * 0.35 + fract(t * 2.5);
	float warp = sin(v_local.x * 6.0 + step_t * 2.0) * cos(v_local.z * 5.0 - t * 1.4) * (0.05 + u_instability * 0.09);
	VERTEX += NORMAL * warp;
}

void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	// Invertierter Ereignishorizont: tiefschwarzer Kern, rasiermesserscharfer Leuchtrand
	float horizon = smoothstep(0.42, 0.04, ndotv);
	float outer_razor = pow(1.0 - ndotv, 4.2);
	float phase_band = 0.65 + 0.35 * sin(v_local.y * 18.0 - TIME * (2.0 + u_frequency * 3.0));
	vec3 rim = mix(u_rim_color, u_edge_white, outer_razor) * horizon * phase_band;

	ALBEDO = vec3(0.005, 0.003, 0.012);
	METALLIC = 0.95;
	ROUGHNESS = 0.05;
	EMISSION = rim * (1.1 + u_intensity * 1.25);
}
""",

	"accretion_spiral": """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_inner_color : source_color = vec3(1.0, 0.82, 0.44);
uniform vec3 u_outer_color : source_color = vec3(0.95, 0.32, 0.14);
uniform float u_frequency : hint_range(0.05, 2.0) = 0.85;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.80;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float r = length(uv);
	if (r > 1.0 || r < 0.24) {
		discard;
	}
	float theta = atan(uv.y, uv.x);
	float t = TIME * (0.45 + u_frequency * 0.65);
	float arm1 = 0.5 + 0.5 * sin(theta * 3.0 - log(r + 0.05) * 8.0 - t * 1.5);
	float arm2 = 0.5 + 0.5 * cos(theta * 5.0 - log(r + 0.08) * 11.0 + t);
	float spiral = pow(mix(arm1, arm2, 0.4), 1.8);
	float inner_fade = smoothstep(0.24, 0.40, r);
	float outer_fade = pow(clamp(1.0 - smoothstep(0.45, 1.0, r), 0.0, 1.0), 1.8);
	vec3 col = mix(u_inner_color, u_outer_color, smoothstep(0.30, 0.92, r));
	ALBEDO = col * (1.0 + u_intensity * 0.9);
	ALPHA = clamp(spiral * inner_fade * outer_fade * 0.65, 0.0, 0.68);
}
""",
}


static func get_shader(shader_key: String) -> Shader:
	if _cache.has(shader_key):
		return _cache[shader_key]
	if not SHADER_SOURCES.has(shader_key):
		push_error("VisualShaderLibrary: Unknown shader key '%s'" % shader_key)
		return null
	var sh := Shader.new()
	sh.code = String(SHADER_SOURCES[shader_key])
	_cache[shader_key] = sh
	return sh


static func create_material(shader_key: String) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = get_shader(shader_key)
	return mat
