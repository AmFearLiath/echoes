class_name EnergyFlowVisual
extends Node3D

## Erweiterte visuelle Trennung zwischen RESONANZ (ueberlagerte organische Nebelfelder &
## stehende synchronisierte Filamente) und ENERGIEFLUSS (gerichteter Plasma-Flusskanal mit
## Kometen-Partikeln Quelle -> Ziel) sowie sanften Entstehungs-/Aufloesungsuebergaengen (P1.2 Ext).
## Rein darstellend: liest ausschliesslich UniverseState.relationships & energy_flows.

# Schicht 1: Organisches, ueberlagertes Resonanz-Nebel- & Interferenzfeld (stehend, ohne Transportrichtung)
const RESONANCE_FIELD_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 u_color : source_color = vec4(0.46, 0.34, 1.0, 0.72);
uniform vec4 u_accent : source_color = vec4(0.28, 0.84, 1.0, 0.72);
uniform float u_strength : hint_range(0.0, 1.0) = 0.78;
uniform float u_harmony : hint_range(0.0, 1.0) = 0.80;
uniform float u_transition : hint_range(0.0, 1.0) = 1.0;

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

void fragment() {
	// Streifende Ebenen und Seitenraender sauber vor dem Quad-Rand auf 0 ausblenden
	float ndotv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float grazing = smoothstep(0.16, 0.56, ndotv);
	float cx = abs(UV.x * 2.0 - 1.0);
	float cross_fade = pow(clamp(1.0 - smoothstep(0.04, 0.86, cx), 0.0, 1.0), 2.4);
	float end_fade = pow(sin(clamp(UV.y, 0.0, 1.0) * 3.14159265), 1.65);

	// Organisch wogende Nebelstruktur mit stehenden harmonischen Interferenz-Knoten
	float t = TIME * 0.75;
	float n1 = noise2(vec2(UV.x * 3.6, UV.y * 5.8 + sin(t) * 0.5));
	float n2 = noise2(vec2(UV.x * 6.5 + (n1 - 0.5) * 1.4, UV.y * 9.5 - cos(t * 0.8) * 0.6));
	float silk = smoothstep(0.36, 0.86, n2);

	float node_count = mix(9.0, 5.0, u_harmony);
	float standing = abs(sin(UV.y * 3.14159265 * node_count)) * (0.55 + 0.45 * cos(TIME * 2.0));
	float dissonance_fray = (1.0 - u_harmony) * 0.25 * (0.5 + 0.5 * sin(UV.y * 24.0 + TIME * 8.0));

	vec3 col = mix(u_color.rgb, u_accent.rgb, silk * 0.62 + standing * 0.38);
	float density = max(0.0, n1 * 0.36 + silk * 0.54 + standing * 0.36 + dissonance_fray);
	float alpha = end_fade * cross_fade * grazing * density * (0.26 + u_strength * 0.46) * u_transition;

	ALBEDO = col * (0.76 + u_strength * 0.68);
	ALPHA = clamp(alpha, 0.0, 0.44);
}
"""

# Schicht 2: Gerichteter Energiefluss-Strom (nur bei aktivem EnergyFlowSystem-Transfer sichtbar!)
const ENERGY_STREAM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 u_color : source_color = vec4(0.35, 0.96, 1.0, 0.92);
uniform vec4 u_gold : source_color = vec4(1.0, 0.86, 0.44, 0.95);
uniform float u_flow_intensity : hint_range(0.0, 1.0) = 0.7;
uniform float u_flow_speed : hint_range(0.2, 8.0) = 2.0;
uniform float u_phase : hint_range(0.0, 6.2831853) = 0.0;
uniform float u_transition : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	float t = clamp(UV.y, 0.0, 1.0);
	float envelope = sin(t * 3.14159265);
	float angle = t * 12.5 - TIME * u_flow_speed * 2.3 + u_phase;
	float rad = (0.08 + 0.05 * sin(t * 9.0 + u_phase)) * envelope;
	VERTEX.x += cos(angle) * rad;
	VERTEX.z += sin(angle) * rad;
}

void fragment() {
	// Deutlich gerichtete gold-cyanfarbene Energiepakete wandern von Quelle (UV.y=0) nach Ziel (UV.y=1)
	float packet = pow(max(0.0, sin(UV.y * 16.0 - TIME * u_flow_speed * 4.6 + u_phase)), 3.2);
	float fine = 0.55 + 0.45 * cos(UV.y * 34.0 - TIME * u_flow_speed * 7.2);
	float end_fade = sin(clamp(UV.y, 0.0, 1.0) * 3.14159265);
	vec3 col = mix(u_color.rgb, u_gold.rgb, packet * 0.78);
	ALBEDO = col * (1.15 + u_flow_intensity * 1.15);
	ALPHA = clamp(end_fade * (0.20 + packet * 0.76 * fine) * (0.38 + u_flow_intensity * 0.62) * u_transition, 0.0, 0.88);
}
"""

const PULSES_PER_FLOW := 18

var _res_shader: Shader
var _stream_shader: Shader
var _links: Dictionary = {}
var _dissolving_links: Array[Dictionary] = []
var _anim_time: float = 0.0
var _show_resonance_layer: bool = true
var _show_energy_layer: bool = true
var _lod_level: int = ManifestationVisualIdentitySystem.LodLevel.HIGH


func _ready() -> void:
	_res_shader = Shader.new()
	_res_shader.code = RESONANCE_FIELD_SHADER
	_stream_shader = Shader.new()
	_stream_shader.code = ENERGY_STREAM_SHADER


func set_layers_visible(resonance_vis: bool, energy_vis: bool) -> void:
	_show_resonance_layer = resonance_vis
	_show_energy_layer = energy_vis
	for entry in _links.values():
		_apply_visibility(entry)


func set_lod_level(lod: int) -> void:
	_lod_level = lod
	for entry in _links.values():
		_apply_visibility(entry)


func sync_from_state(state: UniverseState) -> void:
	if state == null:
		return

	var flows_by_rel: Dictionary = {}
	for flow in state.energy_flows:
		flows_by_rel[String(flow.get("relationship_id", ""))] = flow

	var active_ids: Dictionary = {}
	for rel in state.relationships:
		var rel_id := String(rel.get("relationship_id", ""))
		var a_id := String(rel.get("source_id", ""))
		var b_id := String(rel.get("target_id", ""))
		var inst_a := state.get_instance(a_id)
		var inst_b := state.get_instance(b_id)
		if inst_a == null or inst_b == null:
			continue
		active_ids[rel_id] = true

		if not _links.has(rel_id):
			var animate_in := state.tick_count > 1
			_links[rel_id] = _create_link_visual(rel_id, animate_in)

		var entry: Dictionary = _links[rel_id]
		var strength := float(rel.get("strength", 0.5))
		var harmony := float(rel.get("harmony", 0.7))
		var flow: Dictionary = flows_by_rel.get(rel_id, {})
		var flow_state := String(flow.get("state", "dormant"))
		var flow_rate := float(flow.get("rate_per_sec", 0.0))

		var from_pos := inst_a.position
		var to_pos := inst_b.position
		if not flow.is_empty():
			var f_src := state.get_instance(String(flow.get("source_id", "")))
			var f_dst := state.get_instance(String(flow.get("target_id", "")))
			if f_src != null and f_dst != null:
				from_pos = f_src.position
				to_pos = f_dst.position

		entry["src_pos"] = from_pos
		entry["dst_pos"] = to_pos
		entry["strength"] = strength
		entry["harmony"] = harmony
		entry["flow_rate"] = flow_rate
		entry["flow_state"] = flow_state

		_update_link_geometry(entry)
		_apply_visibility(entry)

	# Aufgeloeste Beziehungen weich ueber 0.85s aufloesen statt abrupt abzuschneiden
	for old_id in _links.keys():
		if not active_ids.has(old_id):
			var entry: Dictionary = _links[old_id]
			entry["dissolve_t"] = 1.0
			_dissolving_links.append(entry)
			_links.erase(old_id)


func _create_link_visual(rel_id: String, animate_in: bool) -> Dictionary:
	var link_root := Node3D.new()
	link_root.name = "ResonanceAndFlow_%s" % rel_id
	add_child(link_root)

	# --- SCHICHT 1: Ueberlagertes organisches Resonanz-Nebelfeld (3 gekreuzte Wellenebenen) ---
	var res_root := Node3D.new()
	res_root.name = "ResonanceFieldLayer"
	link_root.add_child(res_root)

	var res_mat := ShaderMaterial.new()
	res_mat.shader = _res_shader
	res_mat.set_shader_parameter("u_transition", 0.05 if animate_in else 1.0)

	var quad_mesh := QuadMesh.new()
	quad_mesh.size = Vector2(1.35, 1.0)
	for idx in range(3):
		var ribbon := MeshInstance3D.new()
		ribbon.mesh = quad_mesh
		ribbon.rotation_degrees.y = float(idx) * 60.0
		ribbon.material_override = res_mat
		res_root.add_child(ribbon)

	# --- SCHICHT 2: Gerichteter Energiefluss (3 verflochtene Plasma-Stroeme + 18 Kometenpulse) ---
	var energy_root := Node3D.new()
	energy_root.name = "EnergyTransferLayer"
	link_root.add_child(energy_root)

	var stream_meshes: Array[MeshInstance3D] = []
	var stream_mats: Array[ShaderMaterial] = []
	for h in range(3):
		var sm := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.014 if h < 2 else 0.022
		cyl.bottom_radius = 0.014 if h < 2 else 0.022
		cyl.height = 1.0
		cyl.radial_segments = 6
		cyl.rings = 28
		sm.mesh = cyl

		var mat := ShaderMaterial.new()
		mat.shader = _stream_shader
		mat.set_shader_parameter("u_phase", float(h) * (TAU / 3.0))
		mat.set_shader_parameter("u_transition", 0.05 if animate_in else 1.0)
		sm.material_override = mat
		energy_root.add_child(sm)
		stream_meshes.append(sm)
		stream_mats.append(mat)

	var pulse_mm_inst := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cap := CapsuleMesh.new()
	cap.radius = 0.028
	cap.height = 0.22
	cap.radial_segments = 6
	cap.rings = 3
	mm.mesh = cap
	mm.instance_count = PULSES_PER_FLOW
	var pulse_mat := StandardMaterial3D.new()
	pulse_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pulse_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pulse_mat.albedo_color = Color(1.0, 0.88, 0.50, 0.96)
	pulse_mm_inst.multimesh = mm
	pulse_mm_inst.material_override = pulse_mat
	energy_root.add_child(pulse_mm_inst)

	return {
		"root": link_root,
		"res_root": res_root,
		"res_mat": res_mat,
		"energy_root": energy_root,
		"stream_meshes": stream_meshes,
		"stream_mats": stream_mats,
		"pulse_mm": mm,
		"pulse_mm_inst": pulse_mm_inst,
		"pulse_mat": pulse_mat,
		"src_pos": Vector3.ZERO,
		"dst_pos": Vector3.RIGHT,
		"strength": 0.7,
		"harmony": 0.7,
		"flow_rate": 0.0,
		"flow_state": "dormant",
		"emerge_t": 0.05 if animate_in else 1.0,
	}


func _update_link_geometry(entry: Dictionary) -> void:
	var src_pos: Vector3 = entry["src_pos"]
	var dst_pos: Vector3 = entry["dst_pos"]
	var diff := dst_pos - src_pos
	var dist := diff.length()
	var res_root: Node3D = entry["res_root"]
	var energy_root: Node3D = entry["energy_root"]
	if dist < 0.05:
		res_root.visible = false
		energy_root.visible = false
		return

	var mid := (src_pos + dst_pos) * 0.5
	var dir := diff / dist
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
	var x_axis := up.cross(dir).normalized()
	var z_axis := dir.cross(x_axis).normalized()

	var strength := float(entry["strength"])
	var harmony := float(entry["harmony"])
	var flow_rate := float(entry["flow_rate"])

	var field_width := 0.85 + strength * 1.15
	res_root.transform = Transform3D(Basis(x_axis * field_width, dir * dist, z_axis * field_width), mid)

	var res_col := Color(0.84, 0.24, 0.78).lerp(Color(0.38, 0.62, 1.0), harmony)
	var res_acc := Color(0.28, 0.92, 1.0).lerp(Color(0.95, 0.52, 1.0), 1.0 - harmony)
	var res_mat: ShaderMaterial = entry["res_mat"]
	res_mat.set_shader_parameter("u_color", res_col)
	res_mat.set_shader_parameter("u_accent", res_acc)
	res_mat.set_shader_parameter("u_strength", strength)
	res_mat.set_shader_parameter("u_harmony", harmony)

	var stream_basis := Basis(x_axis, dir * dist, z_axis)
	for sm in entry["stream_meshes"]:
		sm.transform = Transform3D(stream_basis, mid)

	var flow_norm := clampf(flow_rate / 2.0, 0.18, 1.0)
	var flow_col := Color(0.32, 0.94, 1.0).lerp(Color(1.0, 0.78, 0.32), 0.72)
	var speed := 1.05 + clampf(flow_rate * 1.15, 0.0, 4.6)
	for smat in entry["stream_mats"]:
		smat.set_shader_parameter("u_color", flow_col)
		smat.set_shader_parameter("u_gold", Color(1.0, 0.82, 0.34, 0.96))
		smat.set_shader_parameter("u_flow_intensity", flow_norm)
		smat.set_shader_parameter("u_flow_speed", speed)

	var pulse_mat: StandardMaterial3D = entry["pulse_mat"]
	pulse_mat.albedo_color = Color(1.0, 0.86, 0.44, 0.96)


func _apply_visibility(entry: Dictionary) -> void:
	var res_root: Node3D = entry["res_root"]
	var energy_root: Node3D = entry["energy_root"]
	var pulse_inst: MultiMeshInstance3D = entry["pulse_mm_inst"]
	var active_flow := (String(entry["flow_state"]) == "active" and float(entry["flow_rate"]) > 0.01)

	res_root.visible = _show_resonance_layer
	energy_root.visible = _show_energy_layer and active_flow
	if pulse_inst != null:
		pulse_inst.visible = energy_root.visible and (_lod_level != ManifestationVisualIdentitySystem.LodLevel.LOW)


func _process(delta: float) -> void:
	_anim_time += delta

	# Sanftes Aufloesen getrennter Verbindungen
	var d_idx := _dissolving_links.size() - 1
	while d_idx >= 0:
		var d_entry: Dictionary = _dissolving_links[d_idx]
		d_entry["dissolve_t"] = float(d_entry["dissolve_t"]) - delta / 0.85
		var dt_val := float(d_entry["dissolve_t"])
		if dt_val <= 0.0:
			var r_node: Node3D = d_entry["root"]
			r_node.queue_free()
			_dissolving_links.remove_at(d_idx)
		else:
			d_entry["res_mat"].set_shader_parameter("u_transition", dt_val)
			for smat in d_entry["stream_mats"]:
				smat.set_shader_parameter("u_transition", dt_val)
		d_idx -= 1

	for entry in _links.values():
		var em_t := float(entry.get("emerge_t", 1.0))
		if em_t < 1.0:
			em_t = minf(1.0, em_t + delta / 0.90)
			entry["emerge_t"] = em_t
			entry["res_mat"].set_shader_parameter("u_transition", em_t)
			for smat in entry["stream_mats"]:
				smat.set_shader_parameter("u_transition", em_t)

		if _lod_level == ManifestationVisualIdentitySystem.LodLevel.LOW:
			continue
		var pulse_inst: MultiMeshInstance3D = entry["pulse_mm_inst"]
		if pulse_inst == null or not pulse_inst.visible:
			continue

		var src_pos: Vector3 = entry["src_pos"]
		var dst_pos: Vector3 = entry["dst_pos"]
		var diff := dst_pos - src_pos
		var dist := diff.length()
		if dist < 0.05:
			continue

		var dir := diff / dist
		var ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
		var side := dir.cross(ref).normalized()
		var ortho := dir.cross(side).normalized()

		var flow_rate: float = entry["flow_rate"]
		var travel_speed := clampf(0.28 + flow_rate * 0.22, 0.22, 1.35)
		var pulse_scale := clampf(0.70 + flow_rate * 0.24, 0.65, 1.40)
		var mm: MultiMesh = entry["pulse_mm"]

		for i in range(PULSES_PER_FLOW):
			var t := fmod(_anim_time * travel_speed + float(i) / float(PULSES_PER_FLOW), 1.0)
			var strand := 1.0 if (i % 2 == 0) else -1.0
			var arc := sin(t * PI) * (0.10 + float(i % 3) * 0.035)
			var ang := t * TAU * 1.4 * strand + float(i) * 0.85
			var pos := src_pos.lerp(dst_pos, t) + (side * cos(ang) + ortho * sin(ang)) * arc
			var next_t := minf(1.0, t + 0.03)
			var next_ang := next_t * TAU * 1.4 * strand + float(i) * 0.85
			var next_pos := src_pos.lerp(dst_pos, next_t) + (side * cos(next_ang) + ortho * sin(next_ang)) * (sin(next_t * PI) * (0.10 + float(i % 3) * 0.035))

			var tangent := (next_pos - pos).normalized()
			if tangent.length_squared() < 0.001:
				tangent = dir
			var t_ref := Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
			var tx := t_ref.cross(tangent).normalized()
			var tz := tangent.cross(tx).normalized()
			var s_fade := maxf(0.22, sin(t * PI) * pulse_scale * em_t)
			mm.set_instance_transform(i, Transform3D(Basis(tx * s_fade, tangent * s_fade * 1.25, tz * s_fade), pos))
