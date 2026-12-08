class_name ImpulsePropagationRenderer
extends Node3D

## Dynamische, raeumliche Impulsausbreitung fuer ECHOES (P1.2 Extension – hoechste Prioritaet).
## Ersetzt klassische Ring- und Kreiswellen vollstaendig durch mehrschichtige,
## unterschiedlich schnell propagierende kosmische Energieerscheinungen:
##  1. Dichter organischer Ursprungs-Ausbruch (Origin Plume)
##  2. Voraus-eilende, organisch verzweigte 3D-Filament-Auslaeufer (inkl. realer Zielrichtung)
##  3. Nachfolgende, domain-gewarpte volumetrische Nebelfront (keine Kreislinie!)
##  4. Entlang der Auslaeufer mitgefuehrte Lichtfragment-Partikel (MultiMesh)
##  5. Kausale Ankunftsreaktion an verbundenen Ziel-Manifestationen (erst bei realem Kontakt!)
## Rein darstellend: veraendert niemals Simulationswerte oder -geschwindigkeit.

const IMPULSE_NEBULA_FRONT_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_core_color : source_color = vec3(0.28, 0.92, 1.0);
uniform vec3 u_mid_color : source_color = vec3(0.52, 0.24, 0.96);
uniform vec3 u_outer_color : source_color = vec3(1.0, 0.72, 0.38);
uniform float u_progress : hint_range(0.0, 1.0) = 0.25;
uniform float u_turbulence : hint_range(0.0, 1.0) = 0.25;
uniform float u_seed : hint_range(0.0, 20.0) = 1.0;
uniform float u_intensity_scale : hint_range(0.2, 1.5) = 1.0;
uniform float u_billboard : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	if (u_billboard > 0.5) {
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
		p = rot * p * 2.02 + vec2(4.1, 1.9);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 0.98) {
		discard;
	}

	// Streifende 3D-Ebenen sanft ausblenden -> eliminiert alle geometrischen Schnittlinien vollstaendig!
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float grazing_fade = mix(smoothstep(0.20, 0.66, ndotv), 1.0, u_billboard);
	if (grazing_fade < 0.005) {
		discard;
	}

	float angle = atan(p.y, p.x);
	float t = TIME * 0.42;

	// Seidiges Domain-Warping bricht jede Kreisform in organische kosmische Nebelfronten auf
	vec2 q = vec2(
		fbm2(p * 2.1 + vec2(u_seed, t * 0.45)),
		fbm2(p * 2.1 + vec2(-t * 0.38, u_seed + 5.7))
	);
	float lobe_noise = fbm2(vec2(cos(angle) * 1.65 + u_seed, sin(angle) * 1.65 - u_progress * 1.1));
	float warped_r = r + (lobe_noise - 0.5) * (0.36 + u_turbulence * 0.22) + (q.x - 0.5) * 0.18;

	// Raeumlich propagierende Nebelfront mit langem organischem Nachleuchten (KEIN Ring!)
	float front_pos = 0.14 + u_progress * 0.72;
	float ahead_cut = 1.0 - smoothstep(front_pos - 0.12, front_pos + 0.22, warped_r);
	float wake_tail = smoothstep(max(0.0, front_pos - 0.58), front_pos - 0.06, warped_r);
	// Sanfter Ursprungs-Ausbruch, der den Kern nie in flaches Weiss ueberstrahlt
	float origin_burst = exp(-r * 4.2) * max(0.0, 1.0 - u_progress * 2.4) * smoothstep(0.03, 0.16, r);
	float core_relief = mix(1.0, smoothstep(0.06, 0.26, r), smoothstep(0.08, 0.30, u_progress));

	float wispy = fbm2(p * 3.1 + (q - 0.5) * 1.5 - vec2(u_progress * 1.6, u_seed));
	float silk_crest = smoothstep(0.38, 0.84, fbm2(p * 4.6 - (q - 0.5) * 1.3 + vec2(u_seed, u_progress * 1.2)));

	// Strikter weicher Randabfall vor r=0.95 -> niemals sichtbare Quad-Grenzen!
	float outer_fade = pow(clamp(1.0 - smoothstep(0.42, 0.94, r), 0.0, 1.0), 1.9);
	float life_fade = smoothstep(0.0, 0.10, u_progress) * pow(clamp(1.0 - u_progress, 0.0, 1.0), 0.90);

	float front_density = ahead_cut * wake_tail * (0.34 + wispy * 0.52 + silk_crest * 0.48) * core_relief;
	vec3 col = mix(u_core_color, u_mid_color, smoothstep(0.12, 0.65, warped_r));
	col = mix(col, u_outer_color, silk_crest * 0.52 * smoothstep(0.18, 0.78, warped_r));

	float alpha = (front_density * 0.56 + origin_burst * 0.42) * outer_fade * life_fade * grazing_fade * u_intensity_scale;
	ALBEDO = col * (0.68 + silk_crest * 0.44);
	ALPHA = clamp(alpha, 0.0, 0.34);
}
"""

const IMPULSE_FILAMENT_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec3 u_head_color : source_color = vec3(0.75, 0.98, 1.0);
uniform vec3 u_body_color : source_color = vec3(0.30, 0.90, 1.0);
uniform vec3 u_tail_color : source_color = vec3(0.70, 0.30, 1.0);
uniform float u_progress : hint_range(0.0, 1.0) = 0.3;
uniform float u_speed_mult : hint_range(0.7, 1.5) = 1.15;
uniform float u_seed : hint_range(0.0, 10.0) = 0.0;

void vertex() {
	float u = clamp(UV.x, 0.0, 1.0);
	float sway = sin(u * 8.0 - TIME * 4.5 + u_seed) * 0.08 * u;
	VERTEX.y += sway;
	VERTEX.z += cos(u * 7.0 - TIME * 3.8 + u_seed) * 0.06 * u;
}

void fragment() {
	float u = clamp(UV.x, 0.0, 1.0);
	float v = clamp(UV.y, 0.0, 1.0);
	float head = clamp(u_progress * u_speed_mult, 0.0, 1.25);
	float tail = max(0.0, head - 0.58);

	// Propagierendes Lichtfilament: leuchtende Spitze eilt voraus, Schweif loest sich langsam auf
	float ahead = 1.0 - smoothstep(head - 0.08, head + 0.04, u);
	float behind = smoothstep(tail, tail + 0.28, u);
	float tip_flare = exp(-pow((u - min(head, 0.98)) * 12.0, 2.0));
	float edge = pow(sin(v * 3.14159265), 0.75);
	float end_fade = (1.0 - smoothstep(0.84, 1.0, u)) * smoothstep(0.0, 0.05, u);
	float life = pow(clamp(1.0 - u_progress, 0.0, 1.0), 0.75);

	vec3 col = mix(u_tail_color, u_body_color, smoothstep(tail, head, u));
	col = mix(col, u_head_color, tip_flare);

	float alpha = ahead * behind * edge * end_fade * life * (0.55 + tip_flare * 0.95);
	ALBEDO = col * (1.25 + tip_flare * 1.1);
	ALPHA = clamp(alpha, 0.0, 0.92);
}
"""

var _front_shader: Shader
var _filament_shader: Shader
var _active_impulses: Array[Dictionary] = []
var _is_paused: bool = false
var _lod_level: int = ManifestationVisualIdentitySystem.LodLevel.HIGH
var _impulse_seq: int = 0


func _ready() -> void:
	_front_shader = Shader.new()
	_front_shader.code = IMPULSE_NEBULA_FRONT_SHADER
	_filament_shader = Shader.new()
	_filament_shader.code = IMPULSE_FILAMENT_SHADER


func set_paused(paused: bool) -> void:
	_is_paused = paused


func set_lod_level(lod: int) -> void:
	_lod_level = lod


func get_active_impulse_count() -> int:
	return _active_impulses.size()


## Loest eine raeumliche, organisch verzweigte Impulsausbreitung ab `origin_pos` aus.
## `partner_targets`: Array von { "position": Vector3, "callback": Callable } fuer reale kausale Reaktionen.
func spawn_impulse(
	origin_pos: Vector3,
	delta_freq: float,
	is_harmonic: bool,
	partner_targets: Array[Dictionary] = [],
	reach_radius: float = 6.2,
	intensity_scale: float = 1.0
) -> void:
	_impulse_seq += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = _impulse_seq * 7919 + int(absf(delta_freq) * 10000.0)

	var root_node := Node3D.new()
	root_node.name = "CosmicImpulse_%d" % _impulse_seq
	root_node.position = origin_pos
	add_child(root_node)

	# Harmonische vs. dissonante / abwaerts gerichtete Impulse klar unterscheidbar!
	var col_core := Color(0.26, 0.94, 1.0) if is_harmonic else Color(0.96, 0.30, 0.82)
	var col_mid := Color(0.52, 0.28, 1.0) if is_harmonic else Color(0.58, 0.14, 0.90)
	var col_outer := Color(1.0, 0.76, 0.40) if is_harmonic else Color(1.0, 0.44, 0.62)
	var turbulence := 0.22 if is_harmonic else 0.72
	var duration := 2.05 if is_harmonic else 2.35
	var intensity_boost := clampf(0.75 + absf(delta_freq) * 1.1, 0.75, 1.25)

	# 1. Eine kameragerichtete + zwei gekippte volumetrische Nebelfronten (NULL harte Kanten!)
	var front_mats: Array[ShaderMaterial] = []
	var front_tilts := [
		Vector3(0.0, 0.0, 0.0),
		Vector3(-42.0, rng.randf_range(0.0, 180.0), 22.0),
		Vector3(48.0, rng.randf_range(0.0, 180.0), -28.0),
	]
	var front_layers := 2 if _lod_level == ManifestationVisualIdentitySystem.LodLevel.LOW else 3
	for i in range(front_layers):
		var fm := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		var span := reach_radius * (1.85 - float(i) * 0.18) * intensity_boost
		plane.size = Vector2(span, span)
		fm.mesh = plane
		fm.rotation_degrees = front_tilts[i]
		var mat := ShaderMaterial.new()
		mat.shader = _front_shader
		mat.set_shader_parameter("u_core_color", col_core)
		mat.set_shader_parameter("u_mid_color", col_mid)
		mat.set_shader_parameter("u_outer_color", col_outer)
		mat.set_shader_parameter("u_progress", 0.0)
		mat.set_shader_parameter("u_turbulence", turbulence)
		mat.set_shader_parameter("u_seed", rng.randf_range(0.5, 18.0))
		mat.set_shader_parameter("u_intensity_scale", intensity_scale * (0.95 if i == 0 else 0.62))
		mat.set_shader_parameter("u_billboard", 1.0 if i == 0 else 0.0)
		fm.material_override = mat
		root_node.add_child(fm)
		front_mats.append(mat)

	# 2. Voraus-eilende, organisch verzweigte 3D-Filament-Auslaeufer (erreichen reale Nachbarn!)
	var fil_mats: Array[ShaderMaterial] = []
	var all_paths: Array[Array] = []
	var radial_count := 6 if _lod_level == ManifestationVisualIdentitySystem.LodLevel.LOW else 10

	# Zuerst zielgerichtete Auslaeufer in Richtung realer gekoppelter Partner-Manifestationen
	for pt_info in partner_targets:
		var target_pos: Vector3 = pt_info["position"]
		var to_target := target_pos - origin_pos
		var dist := to_target.length()
		if dist < 0.2:
			continue
		var dir := to_target / dist
		for k in range(3):
			var spread := Vector3(rng.randf_range(-0.22, 0.22), rng.randf_range(-0.18, 0.18), rng.randf_range(-0.22, 0.22))
			var branch_dir := (dir + spread).normalized()
			var pts := _build_impulse_branch(Vector3.ZERO, branch_dir, dist * rng.randf_range(0.95, 1.18), 0.72 + turbulence * 0.65, rng, 15)
			all_paths.append(pts)
			_add_impulse_filament_mesh(root_node, pts, 0.18 + float(k == 0) * 0.07, col_core, col_mid, col_outer, 1.32, rng, fil_mats)
			# Feine Seitenverzweigung entlang des Partner-Auslaeufers
			var split_p: Vector3 = pts[rng.randi_range(5, 10)]
			var sub_dir := (branch_dir + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.5, 0.5), rng.randf_range(-0.6, 0.6))).normalized()
			var sub_pts := _build_impulse_branch(split_p, sub_dir, dist * 0.42, 1.15, rng, 9)
			all_paths.append(sub_pts)
			_add_impulse_filament_mesh(root_node, sub_pts, 0.09, col_core, col_mid, col_outer, 1.18, rng, fil_mats)

	# Zusaetzliche freie raeumliche Energie-Auslaeufer in alle Richtungen
	for b in range(radial_count):
		var az := float(b) * (TAU / float(radial_count)) + rng.randf_range(-0.28, 0.28)
		var el := rng.randf_range(-0.68, 0.68)
		var dir := Vector3(cos(az) * cos(el), sin(el), sin(az) * cos(el)).normalized()
		var b_len := reach_radius * rng.randf_range(0.68, 1.18) * intensity_boost
		var pts := _build_impulse_branch(Vector3.ZERO, dir, b_len, 0.85 + turbulence * 0.9, rng, 13)
		all_paths.append(pts)
		_add_impulse_filament_mesh(root_node, pts, rng.randf_range(0.11, 0.22), col_core, col_mid, col_outer, rng.randf_range(0.95, 1.35), rng, fil_mats)
		if _lod_level != ManifestationVisualIdentitySystem.LodLevel.LOW and (b % 2 == 0):
			var split_pt: Vector3 = pts[rng.randi_range(4, 8)]
			var sub_dir := (dir + Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(-0.6, 0.6), rng.randf_range(-0.7, 0.7))).normalized()
			var sub_pts := _build_impulse_branch(split_pt, sub_dir, b_len * 0.45, 1.25, rng, 8)
			all_paths.append(sub_pts)
			_add_impulse_filament_mesh(root_node, sub_pts, 0.08, col_core, col_mid, col_outer, rng.randf_range(0.9, 1.25), rng, fil_mats)

	# 3. Entlang der Auslaeufer propagierende Lichtfragment-Partikel (MultiMesh, 1 Draw-Call)
	var spark_count := 14 if _lod_level == ManifestationVisualIdentitySystem.LodLevel.LOW else 34
	var mm_inst := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var spark_mesh := CapsuleMesh.new()
	spark_mesh.radius = 0.028
	spark_mesh.height = 0.22
	spark_mesh.radial_segments = 6
	spark_mesh.rings = 3
	mm.mesh = spark_mesh
	mm.instance_count = spark_count

	var spark_seeds: Array[Dictionary] = []
	var palette := [col_core, col_outer, col_mid, Color(0.95, 0.98, 1.0)]
	for i in range(spark_count):
		spark_seeds.append({
			"path_idx": i % maxi(1, all_paths.size()),
			"lead_mult": rng.randf_range(0.75, 1.35),
			"lag": rng.randf_range(0.0, 0.25),
			"scale": rng.randf_range(0.65, 1.45),
		})
		mm.set_instance_color(i, palette[i % palette.size()] * 1.25)

	var sp_mat := StandardMaterial3D.new()
	sp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sp_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sp_mat.vertex_color_use_as_albedo = true
	mm_inst.multimesh = mm
	mm_inst.material_override = sp_mat
	root_node.add_child(mm_inst)

	# Ankunfts-Trigger fuer reale gekoppelte Nachbar-Manifestationen vorbereiten
	var arrivals: Array[Dictionary] = []
	for pt_info in partner_targets:
		var t_pos: Vector3 = pt_info["position"]
		var d := t_pos.distance_to(origin_pos)
		var arr_t := clampf(d / maxf(1.0, reach_radius * 1.35), 0.18, 0.72)
		arrivals.append({
			"trigger_progress": arr_t,
			"position": t_pos,
			"fired": false,
			"callback": pt_info.get("callback", Callable()),
			"is_harmonic": is_harmonic,
		})

	_active_impulses.append({
		"root": root_node,
		"front_mats": front_mats,
		"fil_mats": fil_mats,
		"paths": all_paths,
		"spark_mm": mm,
		"spark_seeds": spark_seeds,
		"arrivals": arrivals,
		"age": 0.0,
		"duration": duration,
	})


## Spawnt eine lokale volumetrische Zielreaktion (Nebel-Aufleuchten + sympathische Filamente – KEIN Ring!).
func spawn_target_reaction_flare(target_pos: Vector3, is_strengthened: bool) -> void:
	spawn_impulse(target_pos, 0.08 if is_strengthened else -0.08, is_strengthened, [], 2.9, 0.56)


func _process(delta: float) -> void:
	if _is_paused or _active_impulses.is_empty():
		return

	var idx := _active_impulses.size() - 1
	while idx >= 0:
		var imp: Dictionary = _active_impulses[idx]
		imp["age"] = float(imp["age"]) + delta
		var progress := clampf(float(imp["age"]) / float(imp["duration"]), 0.0, 1.0)

		if progress >= 1.0:
			var r_node: Node3D = imp["root"]
			r_node.queue_free()
			_active_impulses.remove_at(idx)
			idx -= 1
			continue

		for fmat in imp["front_mats"]:
			fmat.set_shader_parameter("u_progress", progress)
		for lmat in imp["fil_mats"]:
			lmat.set_shader_parameter("u_progress", progress)

		# Lichtfragmente entlang der Auslaeufer mitfuehren
		var mm: MultiMesh = imp["spark_mm"]
		var paths: Array = imp["paths"]
		var seeds: Array = imp["spark_seeds"]
		if not paths.is_empty():
			for i in range(seeds.size()):
				var sd: Dictionary = seeds[i]
				var pts: Array = paths[int(sd["path_idx"])]
				var u := clampf(progress * float(sd["lead_mult"]) - float(sd["lag"]), 0.0, 0.999)
				var f_idx := u * float(pts.size() - 1)
				var i0 := clampi(int(floor(f_idx)), 0, pts.size() - 2)
				var frac := f_idx - float(i0)
				var p0: Vector3 = pts[i0]
				var p1: Vector3 = pts[i0 + 1]
				var pos := p0.lerp(p1, frac)
				var tangent := (p1 - p0).normalized()
				if tangent.length_squared() < 0.0001:
					tangent = Vector3.UP
				var ref := Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
				var tx := ref.cross(tangent).normalized()
				var tz := tangent.cross(tx).normalized()
				var s_fade := sin(u * PI) * (1.0 - progress) * float(sd["scale"])
				if s_fade < 0.05:
					mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.001), pos))
				else:
					mm.set_instance_transform(i, Transform3D(Basis(tx * s_fade, tangent * s_fade * 1.3, tz * s_fade), pos))

		# Kausale Ankunftsreaktion an real verbundenen Zielmanifestationen ausloesen
		for arr in imp["arrivals"]:
			if not bool(arr["fired"]) and progress >= float(arr["trigger_progress"]):
				arr["fired"] = true
				spawn_target_reaction_flare(arr["position"], bool(arr["is_harmonic"]))
				var cb: Callable = arr["callback"]
				if cb.is_valid():
					cb.call()

		idx -= 1


func _add_impulse_filament_mesh(
	parent: Node3D,
	pts: Array[Vector3],
	width: float,
	col_head: Color,
	col_body: Color,
	col_tail: Color,
	speed_mult: float,
	rng: RandomNumberGenerator,
	out_mats: Array[ShaderMaterial]
) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = CosmicEnergyFieldRenderer._create_tapered_ribbon_along_points(pts, width)
	var mat := ShaderMaterial.new()
	mat.shader = _filament_shader
	mat.set_shader_parameter("u_head_color", col_head.lightened(0.45))
	mat.set_shader_parameter("u_body_color", col_head)
	mat.set_shader_parameter("u_tail_color", col_body.lerp(col_tail, 0.35))
	mat.set_shader_parameter("u_progress", 0.0)
	mat.set_shader_parameter("u_speed_mult", speed_mult)
	mat.set_shader_parameter("u_seed", rng.randf_range(0.0, 10.0))
	mi.material_override = mat
	parent.add_child(mi)
	out_mats.append(mat)


func _build_impulse_branch(
	start: Vector3,
	dir: Vector3,
	total_len: float,
	curl: float,
	rng: RandomNumberGenerator,
	steps: int
) -> Array[Vector3]:
	return CosmicEnergyFieldRenderer._generate_organic_branch_points(start, dir, total_len, curl, rng, steps)
