class_name EnergyFlowVisual
extends Node3D

## Epische 3D-Visualisierung aktiver Resonanzbruecken und gerichteter Energiefluesse (P1.1).
## Kombiniert einen leuchtenden Plasmakern-Kanal mit zwei gegenlaeufig verflochtenen
## GPU-Helix-Energiefaeden und 16 gerichteten Kometen-Energiepulsen (Quelle -> Ziel).
## Rein darstellend: liest ausschliesslich reale Relationships & EnergyFlows aus UniverseState.

const CORE_BRIDGE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 u_color : source_color = vec4(0.28, 0.92, 1.0, 0.85);
uniform float u_strength : hint_range(0.0, 1.0) = 0.8;
uniform float u_flow_speed : hint_range(-6.0, 6.0) = 1.6;

void fragment() {
	// Doppelt ueberlagerte Plasmastroemung von Quelle (UV.y=0) nach Ziel (UV.y=1)
	float w1 = 0.55 + 0.45 * sin(UV.y * 22.0 - TIME * u_flow_speed * 3.4);
	float w2 = 0.65 + 0.35 * cos(UV.y * 42.0 + UV.x * 6.2831853 * 2.0 - TIME * u_flow_speed * 5.2);
	float edge_fade = pow(sin(UV.y * 3.14159265), 0.75);
	float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	float core_glow = pow(clamp(1.0 - rim, 0.0, 1.0), 1.5);
	float alpha = edge_fade * core_glow * (0.18 + u_strength * 0.62) * w1 * w2;
	ALBEDO = u_color.rgb * (1.15 + u_strength * 1.45);
	ALPHA = clamp(alpha, 0.0, 0.88);
}
"""

const HELIX_FILAMENT_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 u_color : source_color = vec4(0.68, 0.44, 1.0, 0.75);
uniform float u_strength : hint_range(0.0, 1.0) = 0.8;
uniform float u_flow_speed : hint_range(-6.0, 6.0) = 1.8;
uniform float u_phase : hint_range(0.0, 6.2831853) = 0.0;
uniform float u_helix_radius : hint_range(0.02, 0.45) = 0.14;

void vertex() {
	// UV.y laeuft entlang der Brueckenachse (0..1); sanftes Verjuengen an beiden Endpunkten
	float t = clamp(UV.y, 0.0, 1.0);
	float envelope = sin(t * 3.14159265);
	float angle = t * 18.849556 - TIME * u_flow_speed * 2.2 + u_phase;
	VERTEX.x += cos(angle) * u_helix_radius * envelope;
	VERTEX.z += sin(angle) * u_helix_radius * envelope;
}

void fragment() {
	float pulse = 0.45 + 0.55 * sin(UV.y * 16.0 - TIME * u_flow_speed * 4.2 + u_phase);
	float end_fade = sin(UV.y * 3.14159265);
	ALBEDO = u_color.rgb * (1.1 + u_strength * 1.25);
	ALPHA = clamp(end_fade * pulse * (0.18 + u_strength * 0.52), 0.0, 0.72);
}
"""

const PULSES_PER_FLOW := 16

var _core_shader: Shader
var _helix_shader: Shader
var _links: Dictionary = {}
var _anim_time: float = 0.0


func _ready() -> void:
	_core_shader = Shader.new()
	_core_shader.code = CORE_BRIDGE_SHADER
	_helix_shader = Shader.new()
	_helix_shader.code = HELIX_FILAMENT_SHADER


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

		# Richtung des visuellen Energieflusses entspricht exakt EnergyFlowSystem (source -> target).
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

		_update_bridge_geometry(entry)

	# Aufgeloeste Beziehungen sauber entfernen.
	for old_id in _links.keys():
		if not active_ids.has(old_id):
			var old_root: Node3D = _links[old_id]["root"]
			old_root.queue_free()
			_links.erase(old_id)


func _create_link_visual(rel_id: String) -> Dictionary:
	var link_root := Node3D.new()
	link_root.name = "ResonanceBridge_%s" % rel_id
	add_child(link_root)

	# 1. Innerer Plasmakern-Kanal
	var bridge_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.036
	cyl.bottom_radius = 0.036
	cyl.height = 1.0
	cyl.radial_segments = 14
	cyl.rings = 16
	bridge_mesh.mesh = cyl

	var bridge_mat := ShaderMaterial.new()
	bridge_mat.shader = _core_shader
	bridge_mesh.material_override = bridge_mat
	link_root.add_child(bridge_mesh)

	# 2. Zwei gegenlaeufig verflochtene GPU-Helix-Energiefaeden
	var helix_meshes: Array[MeshInstance3D] = []
	var helix_mats: Array[ShaderMaterial] = []
	for h in range(2):
		var hm := MeshInstance3D.new()
		var hcyl := CylinderMesh.new()
		hcyl.top_radius = 0.016
		hcyl.bottom_radius = 0.016
		hcyl.height = 1.0
		hcyl.radial_segments = 8
		hcyl.rings = 36
		hm.mesh = hcyl

		var hmat := ShaderMaterial.new()
		hmat.shader = _helix_shader
		hmat.set_shader_parameter("u_phase", float(h) * PI)
		hmat.set_shader_parameter("u_helix_radius", 0.14)
		hm.material_override = hmat
		link_root.add_child(hm)
		helix_meshes.append(hm)
		helix_mats.append(hmat)

	# 3. Gerichtete Kometen-Energiepulse (Quelle -> Ziel)
	var pulses: Array[MeshInstance3D] = []
	var pulse_mesh := CapsuleMesh.new()
	pulse_mesh.radius = 0.028
	pulse_mesh.height = 0.19
	pulse_mesh.radial_segments = 8
	pulse_mesh.rings = 4

	var pulse_mat := StandardMaterial3D.new()
	pulse_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pulse_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pulse_mat.albedo_color = Color(0.65, 0.98, 1.0, 0.96)

	for i in range(PULSES_PER_FLOW):
		var p := MeshInstance3D.new()
		p.mesh = pulse_mesh
		p.material_override = pulse_mat
		p.visible = false
		link_root.add_child(p)
		pulses.append(p)

	return {
		"root": link_root,
		"bridge_mesh": bridge_mesh,
		"bridge_mat": bridge_mat,
		"helix_meshes": helix_meshes,
		"helix_mats": helix_mats,
		"pulse_mat": pulse_mat,
		"pulses": pulses,
		"src_pos": Vector3.ZERO,
		"dst_pos": Vector3.RIGHT,
		"strength": 0.7,
		"harmony": 0.7,
		"flow_rate": 0.0,
		"flow_state": "dormant",
	}


func _update_bridge_geometry(entry: Dictionary) -> void:
	var src_pos: Vector3 = entry["src_pos"]
	var dst_pos: Vector3 = entry["dst_pos"]
	var diff := dst_pos - src_pos
	var dist := diff.length()
	var bridge_mesh: MeshInstance3D = entry["bridge_mesh"]
	var helix_meshes: Array = entry["helix_meshes"]
	if dist < 0.05:
		bridge_mesh.visible = false
		for hm in helix_meshes:
			hm.visible = false
		return
	bridge_mesh.visible = true
	for hm in helix_meshes:
		hm.visible = true

	var mid := (src_pos + dst_pos) * 0.5
	var dir := diff / dist
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
	var x_axis := up.cross(dir).normalized()
	var z_axis := dir.cross(x_axis).normalized()
	var strength := float(entry["strength"])
	var thickness := 0.55 + strength * 1.15
	var core_basis := Basis(x_axis * thickness, dir * dist, z_axis * thickness)
	bridge_mesh.transform = Transform3D(core_basis, mid)

	var helix_basis := Basis(x_axis, dir * dist, z_axis)
	for hm in helix_meshes:
		hm.transform = Transform3D(helix_basis, mid)

	var harmony := float(entry["harmony"])
	# Farbe vermittelt intuitiv Gleichklang: Violett-Magenta (dissonant) -> Cyan (harmonisch) -> Gold-Cyan (Resonanzhoch)
	var col := Color(0.76, 0.24, 0.88).lerp(Color(0.24, 0.94, 1.0), harmony)
	if strength >= 0.84:
		col = col.lerp(Color(1.0, 0.82, 0.48), 0.35)

	var speed := 0.85 + clampf(float(entry["flow_rate"]) * 0.85, 0.0, 3.8)
	var bridge_mat: ShaderMaterial = entry["bridge_mat"]
	bridge_mat.set_shader_parameter("u_color", col)
	bridge_mat.set_shader_parameter("u_strength", strength)
	bridge_mat.set_shader_parameter("u_flow_speed", speed)

	var helix_mats: Array = entry["helix_mats"]
	for h in range(helix_mats.size()):
		var hmat: ShaderMaterial = helix_mats[h]
		var h_col := col.lerp(Color(0.72, 0.36, 1.0), 0.45 if h == 0 else 0.15)
		hmat.set_shader_parameter("u_color", h_col)
		hmat.set_shader_parameter("u_strength", strength)
		hmat.set_shader_parameter("u_flow_speed", speed * (1.0 if h == 0 else 1.25))
		hmat.set_shader_parameter("u_helix_radius", 0.09 + strength * 0.12)

	var pulse_mat: StandardMaterial3D = entry["pulse_mat"]
	pulse_mat.albedo_color = col.lightened(0.38)


func _process(delta: float) -> void:
	_anim_time += delta
	for entry in _links.values():
		var pulses: Array = entry["pulses"]
		var flow_state: String = entry["flow_state"]
		var flow_rate: float = entry["flow_rate"]
		var show_pulses := (flow_state == "active" and flow_rate > 0.01)

		var src_pos: Vector3 = entry["src_pos"]
		var dst_pos: Vector3 = entry["dst_pos"]
		var diff := dst_pos - src_pos
		var dist := diff.length()
		var dir := Vector3.RIGHT
		var side := Vector3.UP
		var ortho := Vector3.FORWARD
		if dist > 0.05:
			dir = diff / dist
			var ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
			side = dir.cross(ref).normalized()
			ortho = dir.cross(side).normalized()

		var travel_speed := clampf(0.24 + flow_rate * 0.18, 0.20, 1.30)
		var pulse_scale := clampf(0.65 + flow_rate * 0.24, 0.65, 1.45)

		for i in range(pulses.size()):
			var p: MeshInstance3D = pulses[i]
			p.visible = show_pulses
			if not show_pulses:
				continue
			var t := fmod(_anim_time * travel_speed + float(i) / float(pulses.size()), 1.0)
			var strand_sign := 1.0 if (i % 2 == 0) else -1.0
			var arc := sin(t * PI) * (0.14 + float(i % 3) * 0.05)
			var spiral_angle := t * TAU * 1.5 * strand_sign + float(i) * 0.9
			var offset := (side * cos(spiral_angle) + ortho * sin(spiral_angle)) * arc
			var pos := src_pos.lerp(dst_pos, t) + offset
			var next_t := minf(1.0, t + 0.03)
			var next_arc := sin(next_t * PI) * (0.14 + float(i % 3) * 0.05)
			var next_angle := next_t * TAU * 1.5 * strand_sign + float(i) * 0.9
			var next_pos := src_pos.lerp(dst_pos, next_t) + (side * cos(next_angle) + ortho * sin(next_angle)) * next_arc

			var tangent := (next_pos - pos).normalized()
			if tangent.length_squared() > 0.001:
				var t_ref := Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
				var tx := t_ref.cross(tangent).normalized()
				var tz := tangent.cross(tx).normalized()
				var s_fade := maxf(0.22, sin(t * PI) * pulse_scale)
				p.transform = Transform3D(Basis(tx * s_fade, tangent * s_fade * 1.2, tz * s_fade), pos)
			else:
				p.position = pos
