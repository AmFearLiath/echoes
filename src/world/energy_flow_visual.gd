class_name EnergyFlowVisual
extends Node3D

## Klare visuelle Trennung zwischen RESONANZ (stehendes Interferenz-Wellenfeld)
## und ENERGIEFLUSS (gerichteter, partikelgetragener Energietransport Quelle -> Ziel) (P1.2 Aufgabe F).
## Rein darstellend: synchronisiert sich ausschliesslich mit UniverseState.relationships & energy_flows.

# Schicht 1: Stehendes Resonanz-Interferenzfeld (keine Transportrichtung – reine Kopplung/Gleichklang)
const RESONANCE_FIELD_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 u_color : source_color = vec4(0.48, 0.36, 1.0, 0.70);
uniform float u_strength : hint_range(0.0, 1.0) = 0.78;
uniform float u_harmony : hint_range(0.0, 1.0) = 0.80;

void fragment() {
	// UV.y = entlang der Verbindung (0..1), UV.x = quer zur Verbindung (0..1)
	float end_fade = pow(sin(clamp(UV.y, 0.0, 1.0) * 3.14159265), 1.15);
	float cross_fade = pow(sin(clamp(UV.x, 0.0, 1.0) * 3.14159265), 1.6);

	// Stehende harmonische Welle (keine gerichtete Stroemung!): Knoten schwingen symmetrisch auf der Stelle
	float node_count = mix(11.0, 6.0, u_harmony);
	float standing = abs(sin(UV.y * 3.14159265 * node_count)) * (0.55 + 0.45 * cos(TIME * 2.4));
	float harmonic_wave = 0.5 + 0.5 * sin((UV.x - 0.5) * 14.0 + sin(UV.y * 12.0) * (1.4 - u_harmony * 0.9) * cos(TIME * 2.0));
	// Bei Dissonanz unruhiges Flimmern statt ruhiger Stehwelle
	float dissonance_jitter = (1.0 - u_harmony) * 0.35 * sin(UV.y * 34.0 + TIME * 11.0);

	float alpha = end_fade * cross_fade * (0.16 + standing * 0.42 + harmonic_wave * 0.16 + dissonance_jitter) * (0.30 + u_strength * 0.55);
	ALBEDO = u_color.rgb * (0.85 + u_strength * 0.95);
	ALPHA = clamp(alpha, 0.0, 0.58);
}
"""

# Schicht 2: Gerichteter Energiefluss-Kanal (nur bei aktivem EnergyFlowSystem-Transfer sichtbar!)
const ENERGY_STREAM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 u_color : source_color = vec4(0.35, 0.96, 1.0, 0.92);
uniform float u_flow_intensity : hint_range(0.0, 1.0) = 0.7;
uniform float u_flow_speed : hint_range(0.2, 8.0) = 2.0;
uniform float u_phase : hint_range(0.0, 6.2831853) = 0.0;

void vertex() {
	float t = clamp(UV.y, 0.0, 1.0);
	float envelope = sin(t * 3.14159265);
	float angle = t * 14.0 - TIME * u_flow_speed * 2.4 + u_phase;
	float rad = 0.075 * envelope;
	VERTEX.x += cos(angle) * rad;
	VERTEX.z += sin(angle) * rad;
}

void fragment() {
	// Deutlich gerichtete Energiepakete wandern von Quelle (UV.y=0) zum Ziel (UV.y=1)
	float packet = pow(max(0.0, sin(UV.y * 18.0 - TIME * u_flow_speed * 4.5 + u_phase)), 3.0);
	float end_fade = sin(clamp(UV.y, 0.0, 1.0) * 3.14159265);
	ALBEDO = u_color.rgb * (1.2 + u_flow_intensity * 1.15);
	ALPHA = clamp(end_fade * (0.18 + packet * 0.78) * (0.35 + u_flow_intensity * 0.65), 0.0, 0.86);
}
"""

const PULSES_PER_FLOW := 12

var _res_shader: Shader
var _stream_shader: Shader
var _links: Dictionary = {}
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
			_links[rel_id] = _create_link_visual(rel_id)

		var entry: Dictionary = _links[rel_id]
		var strength := float(rel.get("strength", 0.5))
		var harmony := float(rel.get("harmony", 0.7))
		var flow: Dictionary = flows_by_rel.get(rel_id, {})
		var flow_state := String(flow.get("state", "dormant"))
		var flow_rate := float(flow.get("rate_per_sec", 0.0))

		# Richtung des gerichteten Energieflusses folgt exakt EnergyFlowSystem (source -> target)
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

	for old_id in _links.keys():
		if not active_ids.has(old_id):
			var old_root: Node3D = _links[old_id]["root"]
			old_root.queue_free()
			_links.erase(old_id)


func _create_link_visual(rel_id: String) -> Dictionary:
	var link_root := Node3D.new()
	link_root.name = "ResonanceAndFlow_%s" % rel_id
	add_child(link_root)

	# --- SCHICHT 1: Stehendes Resonanz-Interferenzfeld (gekreuzte transparente Wellenbaender) ---
	var res_root := Node3D.new()
	res_root.name = "ResonanceFieldLayer"
	link_root.add_child(res_root)

	var res_mat := ShaderMaterial.new()
	res_mat.shader = _res_shader

	var quad_mesh := QuadMesh.new()
	quad_mesh.size = Vector2(0.72, 1.0)
	for idx in range(2):
		var ribbon := MeshInstance3D.new()
		ribbon.mesh = quad_mesh
		ribbon.rotation_degrees.y = 0.0 if idx == 0 else 90.0
		ribbon.material_override = res_mat
		res_root.add_child(ribbon)

	# --- SCHICHT 2: Gerichteter Energiefluss (Helix-Strom + Kometen-Energiepulse) ---
	var energy_root := Node3D.new()
	energy_root.name = "EnergyTransferLayer"
	link_root.add_child(energy_root)

	var stream_meshes: Array[MeshInstance3D] = []
	var stream_mats: Array[ShaderMaterial] = []
	for h in range(2):
		var sm := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.015
		cyl.bottom_radius = 0.015
		cyl.height = 1.0
		cyl.radial_segments = 6
		cyl.rings = 28
		sm.mesh = cyl

		var mat := ShaderMaterial.new()
		mat.shader = _stream_shader
		mat.set_shader_parameter("u_phase", float(h) * PI)
		sm.material_override = mat
		energy_root.add_child(sm)
		stream_meshes.append(sm)
		stream_mats.append(mat)

	# MultiMesh fuer gerichtete Kometen-Energiepulse (nur 1 Draw-Call je Verbindung!)
	var pulse_mm_inst := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cap := CapsuleMesh.new()
	cap.radius = 0.026
	cap.height = 0.20
	cap.radial_segments = 6
	cap.rings = 3
	mm.mesh = cap
	mm.instance_count = PULSES_PER_FLOW
	var pulse_mat := StandardMaterial3D.new()
	pulse_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pulse_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pulse_mat.albedo_color = Color(1.0, 0.88, 0.52, 0.96)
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

	# Resonanz-Wellenfeld skaliert quer mit Staerke
	var field_width := 0.65 + strength * 0.95
	res_root.transform = Transform3D(Basis(x_axis * field_width, dir * dist, z_axis * field_width), mid)

	# Resonanzfarbe: Violett-Magenta (dissonant) -> kuehles Violett-Cyan (harmonisch)
	var res_col := Color(0.84, 0.24, 0.78).lerp(Color(0.36, 0.76, 1.0), harmony)
	var res_mat: ShaderMaterial = entry["res_mat"]
	res_mat.set_shader_parameter("u_color", res_col)
	res_mat.set_shader_parameter("u_strength", strength)
	res_mat.set_shader_parameter("u_harmony", harmony)

	# Gerichtete Energiefluss-Schicht: warmes Gold-Tuerkis hebt sich sofort vom kuehlen Resonanzfeld ab!
	var stream_basis := Basis(x_axis, dir * dist, z_axis)
	for sm in entry["stream_meshes"]:
		sm.transform = Transform3D(stream_basis, mid)

	var flow_norm := clampf(flow_rate / 2.2, 0.15, 1.0)
	var flow_col := Color(0.35, 0.96, 1.0).lerp(Color(1.0, 0.86, 0.45), 0.52)
	var speed := 1.0 + clampf(flow_rate * 1.1, 0.0, 4.5)
	for smat in entry["stream_mats"]:
		smat.set_shader_parameter("u_color", flow_col)
		smat.set_shader_parameter("u_flow_intensity", flow_norm)
		smat.set_shader_parameter("u_flow_speed", speed)

	var pulse_mat: StandardMaterial3D = entry["pulse_mat"]
	pulse_mat.albedo_color = flow_col.lightened(0.28)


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
	if _lod_level == ManifestationVisualIdentitySystem.LodLevel.LOW:
		return

	for entry in _links.values():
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
			var arc := sin(t * PI) * 0.11
			var ang := t * TAU * 1.4 * strand + float(i) * 0.85
			var pos := src_pos.lerp(dst_pos, t) + (side * cos(ang) + ortho * sin(ang)) * arc
			var next_t := minf(1.0, t + 0.03)
			var next_ang := next_t * TAU * 1.4 * strand + float(i) * 0.85
			var next_pos := src_pos.lerp(dst_pos, next_t) + (side * cos(next_ang) + ortho * sin(next_ang)) * (sin(next_t * PI) * 0.11)

			var tangent := (next_pos - pos).normalized()
			if tangent.length_squared() < 0.001:
				tangent = dir
			var t_ref := Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
			var tx := t_ref.cross(tangent).normalized()
			var tz := tangent.cross(tx).normalized()
			var s_fade := maxf(0.22, sin(t * PI) * pulse_scale)
			mm.set_instance_transform(i, Transform3D(Basis(tx * s_fade, tangent * s_fade * 1.25, tz * s_fade), pos))
