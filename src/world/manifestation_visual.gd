class_name ManifestationVisual
extends Node3D

## Reine 3D-Darstellungskomponente einer Manifestations-Instanz.
## Liest ausschliesslich Simulationswerte – veraendert niemals Simulationslogik.

var instance_id: String = ""
var _base_radius: float = 0.95
var _core_color: Color = Color("#64e8ff")
var _accent_color: Color = Color("#b46bff")
var _secondary_color: Color = Color("#ff4da6")

var _core_mesh: MeshInstance3D
var _core_mat: StandardMaterial3D
var _aura_mesh: MeshInstance3D
var _aura_mat: StandardMaterial3D
var _core_light: OmniLight3D
var _rings: Array[Node3D] = []
var _ring_speeds: Array[Vector3] = []
var _motes_pivot: Node3D

var _hover_ring: MeshInstance3D
var _selection_reticle: Node3D
var _focus_ring: MeshInstance3D

var _is_hovered: bool = false
var _is_selected: bool = false
var _is_focused: bool = false
var _visual_intensity: float = 0.64
var _visual_resonance: float = 0.86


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
	sphere.radius = _base_radius * 0.56
	sphere.height = _base_radius * 1.12
	sphere.radial_segments = 36
	sphere.rings = 24
	_core_mesh.mesh = sphere

	_core_mat = StandardMaterial3D.new()
	_core_mat.albedo_color = Color(0.05, 0.02, 0.16)
	_core_mat.metallic = 0.62
	_core_mat.roughness = 0.16
	_core_mat.emission_enabled = true
	_core_mat.emission = _core_color
	_core_mat.emission_energy_multiplier = 2.6
	_core_mesh.material_override = _core_mat
	add_child(_core_mesh)

	_aura_mesh = MeshInstance3D.new()
	var aura_sphere := SphereMesh.new()
	aura_sphere.radius = _base_radius * 0.72
	aura_sphere.height = _base_radius * 1.44
	aura_sphere.radial_segments = 28
	aura_sphere.rings = 18
	_aura_mesh.mesh = aura_sphere

	_aura_mat = StandardMaterial3D.new()
	_aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_aura_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_aura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_aura_mat.albedo_color = Color(_accent_color.r, _accent_color.g, _accent_color.b, 0.18)
	_aura_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_aura_mesh.material_override = _aura_mat
	add_child(_aura_mesh)

	_core_light = OmniLight3D.new()
	_core_light.light_color = _core_color
	_core_light.light_energy = 2.4
	_core_light.omni_range = _base_radius * 7.5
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

		var radius := _base_radius * (1.15 + float(i) * 0.42)
		var torus := TorusMesh.new()
		torus.inner_radius = radius - 0.045
		torus.outer_radius = radius + 0.045
		torus.rings = 64
		torus.ring_segments = 18

		var metal_mat := StandardMaterial3D.new()
		metal_mat.albedo_color = Color(0.06 + i * 0.015, 0.05, 0.10 + i * 0.02)
		metal_mat.metallic = 0.82
		metal_mat.roughness = 0.22
		metal_mat.emission_enabled = true
		metal_mat.emission = accent_colors[i % accent_colors.size()]
		metal_mat.emission_energy_multiplier = 0.35

		var ring_mesh := MeshInstance3D.new()
		ring_mesh.mesh = torus
		ring_mesh.scale = Vector3(1.0, 0.55, 1.0)
		ring_mesh.material_override = metal_mat
		ring_pivot.add_child(ring_mesh)

		# Schmaler innerer Energiekanal am Ring.
		var accent_torus := TorusMesh.new()
		accent_torus.inner_radius = radius - 0.062
		accent_torus.outer_radius = radius - 0.046
		accent_torus.rings = 64
		accent_torus.ring_segments = 10

		var accent_mat := StandardMaterial3D.new()
		accent_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		accent_mat.albedo_color = accent_colors[i % accent_colors.size()]
		accent_mat.emission_enabled = true
		accent_mat.emission = accent_colors[i % accent_colors.size()]
		accent_mat.emission_energy_multiplier = 2.4

		var accent_mesh := MeshInstance3D.new()
		accent_mesh.mesh = accent_torus
		accent_mesh.material_override = accent_mat
		ring_pivot.add_child(accent_mesh)

		_rings.append(ring_pivot)
		_ring_speeds.append(speeds[i % speeds.size()])


func _build_energy_motes() -> void:
	_motes_pivot = Node3D.new()
	_motes_pivot.name = "EnergyMotes"
	add_child(_motes_pivot)

	var mote_colors := [_core_color, _accent_color, _secondary_color]
	for i in range(12):
		var angle := (TAU / 12.0) * float(i)
		var elev := sin(float(i) * 1.7) * 0.85
		var dist := _base_radius * (1.35 + fmod(float(i) * 0.37, 1.15))

		var mote := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.032 + fmod(float(i) * 0.011, 0.028)
		s.height = s.radius * 2.0
		s.radial_segments = 10
		s.rings = 8
		mote.mesh = s
		mote.position = Vector3(cos(angle) * dist, elev, sin(angle) * dist)
		if i % 3 == 0:
			mote.scale = Vector3(0.55, 1.9, 0.55)
			mote.rotation = Vector3(0.4, angle, 0.5)

		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = mote_colors[i % mote_colors.size()]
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
	# Hover-Indikator: dezenter aeusserer Ring
	_hover_ring = _create_indicator_ring(_base_radius * 2.35, 0.015, Color(0.55, 0.88, 1.0, 0.55))
	_hover_ring.visible = false
	add_child(_hover_ring)

	# Auswahl-Indikator: Ecken-Reticle (auch ohne Farbe klar erkennbar)
	_selection_reticle = Node3D.new()
	_selection_reticle.name = "SelectionReticle"
	_selection_reticle.visible = false
	var sel_ring := _create_indicator_ring(_base_radius * 2.52, 0.024, Color(0.75, 0.94, 1.0, 0.9))
	_selection_reticle.add_child(sel_ring)
	for i in range(4):
		var marker := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.24, 0.035, 0.035)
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

	# Fokus-Indikator: zweiter geneigter Fokusring
	_focus_ring = _create_indicator_ring(_base_radius * 2.75, 0.02, Color(0.76, 0.52, 1.0, 0.85))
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


func sync_from_instance(inst: ManifestationInstance) -> void:
	position = inst.position
	_visual_intensity = inst.intensity
	_visual_resonance = inst.resonance

	var blended := _accent_color.lerp(_core_color, clampf(inst.resonance, 0.0, 1.0))
	if inst.state_key == "STATE_RESONANT_PEAK":
		blended = blended.lerp(_secondary_color, 0.35)

	_core_mat.emission = blended
	_core_mat.emission_energy_multiplier = 1.6 + inst.intensity * 2.8
	_core_light.light_color = blended
	_core_light.light_energy = 1.6 + inst.intensity * 2.2

	var aura_scale := 0.96 + inst.resonance * 0.14
	_aura_mesh.scale = Vector3.ONE * aura_scale
	_aura_mat.albedo_color = Color(blended.r, blended.g, blended.b, 0.12 + inst.coherence * 0.14)


func set_interaction_state(hovered: bool, selected: bool, focused: bool) -> void:
	_is_hovered = hovered
	_is_selected = selected
	_is_focused = focused
	_hover_ring.visible = hovered and not selected
	_selection_reticle.visible = selected
	_focus_ring.visible = focused


func _process(delta: float) -> void:
	# Rein kosmetische Darstellung der Rotation – beeinflusst keine Simulationswerte.
	var speed_factor := 0.55 + _visual_resonance * 0.85
	for i in range(_rings.size()):
		var s := _ring_speeds[i] * speed_factor * delta
		_rings[i].rotate_x(s.x)
		_rings[i].rotate_y(s.y)
		_rings[i].rotate_z(s.z)

	_motes_pivot.rotate_y(0.18 * speed_factor * delta)
	if _selection_reticle.visible:
		_selection_reticle.rotate_y(0.28 * delta)
	if _focus_ring.visible:
		_focus_ring.rotate_z(-0.24 * delta)
