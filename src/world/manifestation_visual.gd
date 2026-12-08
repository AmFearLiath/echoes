class_name ManifestationVisual
extends Node3D

## Hochwertige kosmische 3D-Darstellung einer Manifestations-Instanz (P1).
## Verwendet prozedurale Plasma- & Korona-Shader sowie Frequenz-Impulswellen.
## Liest ausschliesslich Simulationswerte – veraendert niemals Simulationslogik.

const CORE_PLASMA_SHADER := """
shader_type spatial;
render_mode blend_mix, cull_back;

uniform vec3 u_base_color : source_color = vec3(0.04, 0.015, 0.16);
uniform vec3 u_core_color : source_color = vec3(0.18, 0.88, 1.0);
uniform vec3 u_accent_color : source_color = vec3(0.56, 0.22, 0.96);
uniform vec3 u_peak_color : source_color = vec3(0.98, 0.32, 0.66);
uniform float u_resonance : hint_range(0.0, 1.0) = 0.82;
uniform float u_intensity : hint_range(0.0, 1.0) = 0.64;
uniform float u_frequency : hint_range(0.05, 2.0) = 0.73;

varying vec3 v_local_pos;

void vertex() {
	v_local_pos = normalize(VERTEX);
}

float plasma_pattern(vec3 p, float t) {
	float v = 0.0;
	v += sin(p.x * 4.6 + t * 1.15 + sin(p.y * 3.4 - t * 0.75));
	v += cos(p.y * 5.2 - t * 0.95 + cos(p.z * 4.8 + t * 0.85));
	v += sin(p.z * 4.1 + p.x * 3.3 - t * 1.35);
	return v / 3.0 * 0.5 + 0.5;
}

void fragment() {
	vec3 p = normalize(v_local_pos);
	float t = TIME * (0.40 + u_frequency * 1.05);
	float swirl1 = plasma_pattern(p * 1.45, t);
	float swirl2 = plasma_pattern(p * 2.75 + vec3(swirl1 * 1.05), -t * 0.70);
	float ridge = 1.0 - abs(swirl2 * 2.0 - 1.0);
	float filament = pow(clamp(ridge, 0.0, 1.0), 2.4);
	float body = smoothstep(0.18, 0.86, mix(swirl1, swirl2, 0.5));

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 2.1);
	float inner_core = pow(ndotv, 1.8);

	vec3 col = mix(u_base_color, u_accent_color, body * 0.92);
	col = mix(col, u_core_color, clamp(filament * (0.65 + u_resonance * 0.55) + inner_core * 0.28, 0.0, 1.0));
	col = mix(col, u_peak_color, fresnel * (0.55 + u_resonance * 0.35));

	ALBEDO = u_base_color * 0.6;
	METALLIC = 0.48;
	ROUGHNESS = 0.20;
	// Kontrollierte Emission bewahrt feine Plasma-Filamente ohne ACES-Whiteout.
	float em_boost = 0.55 + u_intensity * 0.75 + u_resonance * 0.30;
	EMISSION = col * em_boost + u_core_color * (filament * inner_core * 0.65);
}
"""

const AURA_CORONA_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;

uniform vec3 u_color : source_color = vec3(0.42, 0.78, 1.0);
uniform float u_strength : hint_range(0.0, 1.5) = 0.55;

void fragment() {
	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	// Sanfte kosmische Korona ohne harte Kanten oder Ueberstrahlung des Kerns
	float halo = pow(1.0 - ndotv, 2.8) * smoothstep(0.0, 0.32, ndotv) * 1.9;
	float pulse = 0.92 + 0.08 * sin(TIME * 2.2);
	ALBEDO = u_color * (0.95 + u_strength * 0.55);
	ALPHA = clamp(halo * u_strength * 0.52 * pulse, 0.0, 0.38);
}
"""

var instance_id: String = ""
var _base_radius: float = 0.95
var _core_color: Color = Color("#64e8ff")
var _accent_color: Color = Color("#b46bff")
var _secondary_color: Color = Color("#ff4da6")

var _core_mesh: MeshInstance3D
var _core_shader_mat: ShaderMaterial
var _aura_mesh: MeshInstance3D
var _aura_shader_mat: ShaderMaterial
var _core_light: OmniLight3D
var _rings: Array[Node3D] = []
var _ring_speeds: Array[Vector3] = []
var _ring_accent_mats: Array[StandardMaterial3D] = []
var _motes_pivot: Node3D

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
	_build_orbital_rings(ring_count)
	_build_energy_motes()
	_build_pick_collider()
	_build_state_indicators()
	sync_from_instance(inst)


func _build_core() -> void:
	_core_mesh = MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = _base_radius * 0.58
	sphere.height = _base_radius * 1.16
	sphere.radial_segments = 48
	sphere.rings = 32
	_core_mesh.mesh = sphere

	var core_shader := Shader.new()
	core_shader.code = CORE_PLASMA_SHADER
	_core_shader_mat = ShaderMaterial.new()
	_core_shader_mat.shader = core_shader
	_core_shader_mat.set_shader_parameter("u_base_color", Color(0.05, 0.015, 0.18))
	_core_shader_mat.set_shader_parameter("u_core_color", _core_color)
	_core_shader_mat.set_shader_parameter("u_accent_color", _accent_color)
	_core_shader_mat.set_shader_parameter("u_peak_color", _secondary_color)
	_core_mesh.material_override = _core_shader_mat
	add_child(_core_mesh)

	_aura_mesh = MeshInstance3D.new()
	var aura_sphere := SphereMesh.new()
	aura_sphere.radius = _base_radius * 0.92
	aura_sphere.height = _base_radius * 1.84
	aura_sphere.radial_segments = 36
	aura_sphere.rings = 24
	_aura_mesh.mesh = aura_sphere

	var aura_shader := Shader.new()
	aura_shader.code = AURA_CORONA_SHADER
	_aura_shader_mat = ShaderMaterial.new()
	_aura_shader_mat.shader = aura_shader
	_aura_shader_mat.set_shader_parameter("u_color", _core_color.lerp(_accent_color, 0.45))
	_aura_shader_mat.set_shader_parameter("u_strength", 0.55)
	_aura_mesh.material_override = _aura_shader_mat
	add_child(_aura_mesh)

	_core_light = OmniLight3D.new()
	_core_light.light_color = _core_color
	_core_light.light_energy = 2.8
	_core_light.omni_range = _base_radius * 8.5
	add_child(_core_light)


func _build_orbital_rings(ring_count: int) -> void:
	var tilts := [
		Vector3(0.58, 0.30, 0.0),
		Vector3(-0.82, 0.44, 0.52),
		Vector3(0.32, -0.94, -0.36),
	]
	var speeds := [
		Vector3(0.0, 0.38, 0.12),
		Vector3(-0.24, 0.14, 0.28),
		Vector3(0.16, -0.22, -0.10),
	]
	var accent_colors := [_core_color, _accent_color, _secondary_color]

	for i in range(ring_count):
		var ring_pivot := Node3D.new()
		ring_pivot.name = "OrbitalRing_%d" % (i + 1)
		ring_pivot.rotation = tilts[i % tilts.size()]
		add_child(ring_pivot)

		var radius := _base_radius * (1.16 + float(i) * 0.42)
		var torus := TorusMesh.new()
		torus.inner_radius = radius - 0.044
		torus.outer_radius = radius + 0.044
		torus.rings = 72
		torus.ring_segments = 18

		var metal_mat := StandardMaterial3D.new()
		metal_mat.albedo_color = Color(0.055 + i * 0.014, 0.048, 0.095 + i * 0.022)
		metal_mat.metallic = 0.86
		metal_mat.roughness = 0.20
		metal_mat.emission_enabled = true
		metal_mat.emission = accent_colors[i % accent_colors.size()]
		metal_mat.emission_energy_multiplier = 0.22

		var ring_mesh := MeshInstance3D.new()
		ring_mesh.mesh = torus
		ring_mesh.scale = Vector3(1.0, 0.52, 1.0)
		ring_mesh.material_override = metal_mat
		ring_pivot.add_child(ring_mesh)

		# Feine gefertigte Artefakt-Klammern an jedem Ring (wie im Blender-Resonance-Core).
		var clamp_count := 4 if i != 1 else 3
		var clamp_box := BoxMesh.new()
		clamp_box.size = Vector3(0.11, 0.075, 0.16)
		for c in range(clamp_count):
			var angle := (TAU / float(clamp_count)) * float(c)
			var clamp_node := MeshInstance3D.new()
			clamp_node.mesh = clamp_box
			clamp_node.position = Vector3(cos(angle) * radius, 0.0, sin(angle) * radius)
			clamp_node.rotation.y = -angle
			clamp_node.material_override = metal_mat
			ring_pivot.add_child(clamp_node)

		# Schmaler innerer Energiekanal am Ring.
		var accent_torus := TorusMesh.new()
		accent_torus.inner_radius = radius - 0.060
		accent_torus.outer_radius = radius - 0.046
		accent_torus.rings = 72
		accent_torus.ring_segments = 10

		var accent_mat := StandardMaterial3D.new()
		accent_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		accent_mat.albedo_color = accent_colors[i % accent_colors.size()]
		accent_mat.emission_enabled = true
		accent_mat.emission = accent_colors[i % accent_colors.size()]
		accent_mat.emission_energy_multiplier = 2.2

		var accent_mesh := MeshInstance3D.new()
		accent_mesh.mesh = accent_torus
		accent_mesh.material_override = accent_mat
		ring_pivot.add_child(accent_mesh)

		_rings.append(ring_pivot)
		_ring_speeds.append(speeds[i % speeds.size()])
		_ring_accent_mats.append(accent_mat)


func _build_energy_motes() -> void:
	_motes_pivot = Node3D.new()
	_motes_pivot.name = "EnergyMotes"
	add_child(_motes_pivot)

	var mote_colors := [_core_color, _accent_color, _secondary_color]
	for i in range(16):
		var angle := (TAU / 16.0) * float(i)
		var elev := sin(float(i) * 1.7) * 0.95
		var dist := _base_radius * (1.30 + fmod(float(i) * 0.37, 1.35))

		var mote := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.028 + fmod(float(i) * 0.011, 0.028)
		s.height = s.radius * 2.0
		s.radial_segments = 10
		s.rings = 8
		mote.mesh = s
		mote.position = Vector3(cos(angle) * dist, elev, sin(angle) * dist)
		if i % 3 == 0:
			mote.scale = Vector3(0.45, 2.2, 0.45)
			mote.rotation = Vector3(0.4, angle, 0.5)

		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_color = mote_colors[i % mote_colors.size()] * 1.25
		mote.material_override = mat
		_motes_pivot.add_child(mote)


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
	_hover_ring = _create_indicator_ring(_base_radius * 2.35, 0.015, Color(0.55, 0.88, 1.0, 0.55))
	_hover_ring.visible = false
	add_child(_hover_ring)

	_selection_reticle = Node3D.new()
	_selection_reticle.name = "SelectionReticle"
	_selection_reticle.visible = false
	var sel_ring := _create_indicator_ring(_base_radius * 2.52, 0.020, Color(0.70, 0.92, 1.0, 0.82))
	_selection_reticle.add_child(sel_ring)
	for i in range(4):
		var marker := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.24, 0.030, 0.030)
		marker.mesh = box
		var a := (TAU / 4.0) * float(i) + PI * 0.25
		var d := _base_radius * 2.62
		marker.position = Vector3(cos(a) * d, 0.0, sin(a) * d)
		marker.rotation.y = -a
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(0.85, 0.96, 1.0)
		marker.material_override = m
		_selection_reticle.add_child(marker)
	add_child(_selection_reticle)

	_focus_ring = _create_indicator_ring(_base_radius * 2.75, 0.016, Color(0.76, 0.52, 1.0, 0.72))
	_focus_ring.rotation = Vector3(0.45, 0.0, 0.25)
	_focus_ring.visible = false
	add_child(_focus_ring)


func _create_indicator_ring(radius: float, thickness: float, color: Color) -> MeshInstance3D:
	var mesh_inst := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius - thickness
	torus.outer_radius = radius + thickness
	torus.rings = 64
	torus.ring_segments = 8
	mesh_inst.mesh = torus

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mesh_inst.material_override = mat
	return mesh_inst


## Visuelle Frequenz-Impulswelle nach bewusster Spieler-Abstimmung.
func trigger_frequency_ripple(delta_freq: float) -> void:
	var col := Color(0.32, 0.95, 1.0, 0.9) if delta_freq >= 0.0 else Color(0.88, 0.35, 1.0, 0.9)
	var ripple_mesh := _create_indicator_ring(_base_radius * 0.95, 0.028, col)
	var mat := ripple_mesh.material_override as StandardMaterial3D
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	add_child(ripple_mesh)
	_ripples.append({"node": ripple_mesh, "mat": mat, "age": 0.0, "color": col})


func sync_from_instance(inst: ManifestationInstance) -> void:
	position = inst.position
	_visual_intensity = inst.intensity
	_visual_resonance = inst.resonance
	_visual_frequency = inst.frequency_hz

	var blended := _accent_color.lerp(_core_color, clampf(inst.resonance, 0.0, 1.0))
	if inst.state_key == "STATE_RESONANT_PEAK":
		blended = blended.lerp(Color(1.0, 0.72, 0.45), 0.28)

	_core_shader_mat.set_shader_parameter("u_resonance", inst.resonance)
	_core_shader_mat.set_shader_parameter("u_intensity", inst.intensity)
	_core_shader_mat.set_shader_parameter("u_frequency", inst.frequency_hz)
	_core_shader_mat.set_shader_parameter("u_core_color", blended)

	_aura_shader_mat.set_shader_parameter("u_color", blended)
	_aura_shader_mat.set_shader_parameter("u_strength", 0.35 + inst.coherence * 0.45)
	_aura_mesh.scale = Vector3.ONE * (0.94 + inst.resonance * 0.16)

	_core_light.light_color = blended
	_core_light.light_energy = 1.9 + inst.intensity * 2.4

	for mat in _ring_accent_mats:
		mat.emission_energy_multiplier = 1.5 + inst.intensity * 1.8


func set_interaction_state(hovered: bool, selected: bool, focused: bool) -> void:
	_is_hovered = hovered
	_is_selected = selected
	_is_focused = focused
	_hover_ring.visible = hovered and not selected
	_selection_reticle.visible = selected
	_focus_ring.visible = focused


func _process(delta: float) -> void:
	# Rein kosmetische Darstellung: Rotationsgeschwindigkeit spiegelt Frequenz & Resonanz wider.
	var speed_factor := 0.45 + _visual_frequency * 0.65 + _visual_resonance * 0.45
	for i in range(_rings.size()):
		var s := _ring_speeds[i] * speed_factor * delta
		_rings[i].rotate_x(s.x)
		_rings[i].rotate_y(s.y)
		_rings[i].rotate_z(s.z)

	_motes_pivot.rotate_y(0.18 * speed_factor * delta)
	if _selection_reticle.visible:
		_selection_reticle.rotate_y(0.26 * delta)
	if _focus_ring.visible:
		_focus_ring.rotate_z(-0.22 * delta)

	# Frequenz-Impulswellen animieren und sauber entfernen.
	for i in range(_ripples.size() - 1, -1, -1):
		var r: Dictionary = _ripples[i]
		var age := float(r["age"]) + delta
		r["age"] = age
		var t := age / 1.15
		var node: MeshInstance3D = r["node"]
		if t >= 1.0:
			node.queue_free()
			_ripples.remove_at(i)
			continue
		var eased := 1.0 - pow(1.0 - t, 3.0)
		node.scale = Vector3.ONE * (1.0 + eased * 2.6)
		var mat: StandardMaterial3D = r["mat"]
		var base_c: Color = r["color"]
		mat.albedo_color = Color(base_c.r, base_c.g, base_c.b, (1.0 - t) * 0.85)
