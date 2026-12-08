class_name EnergyFlowVisual
extends Node3D

## Visualisiert aktive Resonanzbruecken und gerichtete Energiefluss-Impulse im 3D-Raum.
## Rein darstellend: liest ausschliesslich reale Relationships & EnergyFlows aus UniverseState.

const BRIDGE_SHADER_CODE := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;

uniform vec4 u_color : source_color = vec4(0.35, 0.88, 1.0, 0.75);
uniform float u_strength : hint_range(0.0, 1.0) = 0.8;
uniform float u_flow_speed : hint_range(-6.0, 6.0) = 1.5;

void fragment() {
	// Sanfte axiale Pulswelle entlang der Verbindung (UV.y = 0..1)
	float wave = 0.55 + 0.45 * sin(UV.y * 18.0 - TIME * u_flow_speed * 3.0);
	float edge_fade = sin(UV.y * 3.14159265);
	float rim = 1.0 - abs(dot(NORMAL, VIEW));
	float core_glow = pow(clamp(1.0 - rim, 0.0, 1.0), 1.4);
	float alpha = edge_fade * core_glow * (0.20 + u_strength * 0.65) * wave;
	ALBEDO = u_color.rgb * (1.2 + u_strength * 1.4);
	ALPHA = clamp(alpha, 0.0, 0.92);
}
"""

const PULSES_PER_FLOW := 7

var _bridge_shader: Shader
var _links: Dictionary = {} # relationship_id -> { root, bridge_mesh, bridge_mat, pulses: Array, src_pos, dst_pos, rate, state }
var _anim_time: float = 0.0


func _ready() -> void:
	_bridge_shader = Shader.new()
	_bridge_shader.code = BRIDGE_SHADER_CODE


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

	var bridge_mesh := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.045
	cyl.bottom_radius = 0.045
	cyl.height = 1.0
	cyl.radial_segments = 12
	cyl.rings = 8
	bridge_mesh.mesh = cyl

	var bridge_mat := ShaderMaterial.new()
	bridge_mat.shader = _bridge_shader
	bridge_mesh.material_override = bridge_mat
	link_root.add_child(bridge_mesh)

	var pulses: Array[MeshInstance3D] = []
	var pulse_sphere := SphereMesh.new()
	pulse_sphere.radius = 0.055
	pulse_sphere.height = 0.11
	pulse_sphere.radial_segments = 10
	pulse_sphere.rings = 8

	var pulse_mat := StandardMaterial3D.new()
	pulse_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pulse_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pulse_mat.albedo_color = Color(0.55, 0.96, 1.0, 0.95)

	for i in range(PULSES_PER_FLOW):
		var p := MeshInstance3D.new()
		p.mesh = pulse_sphere
		p.material_override = pulse_mat
		p.visible = false
		link_root.add_child(p)
		pulses.append(p)

	return {
		"root": link_root,
		"bridge_mesh": bridge_mesh,
		"bridge_mat": bridge_mat,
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
	if dist < 0.05:
		bridge_mesh.visible = false
		return
	bridge_mesh.visible = true

	var mid := (src_pos + dst_pos) * 0.5
	var dir := diff / dist
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
	var x_axis := up.cross(dir).normalized()
	var z_axis := dir.cross(x_axis).normalized()
	var thickness := 0.55 + float(entry["strength"]) * 1.15
	var basis := Basis(x_axis * thickness, dir * dist, z_axis * thickness)
	bridge_mesh.transform = Transform3D(basis, mid)

	var harmony := float(entry["harmony"])
	var strength := float(entry["strength"])
	# Farbe vermittelt intuitiv Harmonie: Violett (schwach/dissonant) -> Cyan (harmonisch) -> Gold-Cyan (Resonanzhoch)
	var col := Color(0.58, 0.28, 0.96).lerp(Color(0.24, 0.92, 1.0), harmony)
	if strength >= 0.85:
		col = col.lerp(Color(1.0, 0.76, 0.45), 0.35)

	var bridge_mat: ShaderMaterial = entry["bridge_mat"]
	bridge_mat.set_shader_parameter("u_color", col)
	bridge_mat.set_shader_parameter("u_strength", strength)
	var speed := 0.8 + clampf(float(entry["flow_rate"]) * 0.8, 0.0, 3.8)
	bridge_mat.set_shader_parameter("u_flow_speed", speed)

	var pulse_mat: StandardMaterial3D = entry["pulse_mat"]
	pulse_mat.albedo_color = col.lightened(0.32)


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
		var side := Vector3.UP
		if dist > 0.05:
			var dir := diff / dist
			var ref := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
			side = dir.cross(ref).normalized()

		var travel_speed := clampf(0.22 + flow_rate * 0.18, 0.18, 1.25)
		var pulse_scale := clampf(0.65 + flow_rate * 0.25, 0.65, 1.45)

		for i in range(pulses.size()):
			var p: MeshInstance3D = pulses[i]
			p.visible = show_pulses
			if not show_pulses:
				continue
			var t := fmod(_anim_time * travel_speed + float(i) / float(pulses.size()), 1.0)
			# Sanfte kosmische Bogenbahn von Quelle -> Ziel fuer sofort erkennbare Flussrichtung.
			var arc := sin(t * PI) * 0.22
			var spiral_angle := t * TAU + float(i) * 1.1
			var offset := (side * cos(spiral_angle) + Vector3.UP * sin(spiral_angle)) * arc
			p.position = src_pos.lerp(dst_pos, t) + offset
			var size_fade := sin(t * PI) * pulse_scale
			p.scale = Vector3.ONE * maxf(0.2, size_fade)
