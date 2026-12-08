class_name ManifestationVisual
extends Node3D

## Schlanker 3D-Host fuer eine Manifestations-Instanz (P1.2).
## Delegiert Silhouette, Materialien, 6-Kanal-Zustandssynchronisation, Bewegung und
## 3-stufiges Level-of-Detail vollstaendig an ManifestationVisualIdentitySystem.
## Rein darstellend: veraendert niemals Simulationsdaten.

var instance_id: String = ""
var profile_id: String = ""
var _base_radius: float = 0.95
var _assembly: Dictionary = {}
var _lod_level: int = ManifestationVisualIdentitySystem.LodLevel.HIGH
var _forced_lod: int = -1

# Dezente, silhouettenschonende Auswahl- & Fokus-Indikatoren (Aufgabe J)
var _hover_brackets: Node3D
var _selection_brackets: Node3D
var _focus_halo: MeshInstance3D

# Aktive Frequenz- & Reaktions-Impulswellen
var _ripples: Array[Dictionary] = []

var _is_hovered: bool = false
var _is_selected: bool = false
var _is_focused: bool = false
var _anim_time: float = 0.0
var _visual_frequency: float = 0.732
var _visual_stability: float = 0.78
var _visual_coherence: float = 0.86


func setup(inst: ManifestationInstance, definition: Dictionary) -> void:
	instance_id = inst.instance_id
	name = "Visual_%s" % instance_id
	position = inst.position

	var vp: Dictionary = definition.get("visual_profile", {})
	profile_id = VisualProfileRegistry.resolve_profile_id(definition)
	_base_radius = float(vp.get("base_radius", 0.95))

	var profile := VisualProfileRegistry.get_profile(profile_id)
	var def_cols: Dictionary = profile.get("default_colors", {})
	var colors := {
		"core": Color(String(vp.get("core_color", def_cols.get("core", "#35e8ff")))),
		"accent": Color(String(vp.get("accent_color", def_cols.get("accent", "#9b5cff")))),
		"secondary": Color(String(vp.get("secondary_color", def_cols.get("secondary", "#ff4da6")))),
	}

	_assembly = ManifestationVisualIdentitySystem.build_visual_assembly(
		self, profile_id, _base_radius, colors, instance_id.hash()
	)
	_build_pick_collider()
	_build_state_indicators()
	sync_from_instance(inst)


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
	# Dezente 4-Segment-Auswahlklammern verfaelschen niemals die Silhouette der Manifestation
	_hover_brackets = _create_corner_brackets(_base_radius * 2.05, Color(0.50, 0.92, 1.0, 0.45), 0.34)
	_hover_brackets.visible = false
	add_child(_hover_brackets)

	_selection_brackets = _create_corner_brackets(_base_radius * 2.18, Color(0.38, 0.96, 1.0, 0.85), 0.48)
	_selection_brackets.visible = false
	add_child(_selection_brackets)

	# Subtiler Fokus-Schimmer nur am aeusseren Rand (kein dicker knallpinker Ring mehr!)
	_focus_halo = _create_thin_arc_ring(_base_radius * 2.38, 0.012, Color(0.72, 0.50, 1.0, 0.42))
	_focus_halo.rotation_degrees = Vector3(18.0, 0.0, -14.0)
	_focus_halo.visible = false
	add_child(_focus_halo)


func _create_corner_brackets(radius: float, col: Color, arc_span: float) -> Node3D:
	var root_node := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = col

	var seg_mesh := ManifestationGeometryBuilders.create_open_arc_mesh(radius, arc_span, 0.022, 0.014, 12)
	for i in range(4):
		var seg := MeshInstance3D.new()
		seg.mesh = seg_mesh
		seg.rotation.y = float(i) * (PI * 0.5)
		seg.material_override = mat
		root_node.add_child(seg)
	return root_node


func _create_thin_arc_ring(radius: float, tube: float, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = maxf(0.05, radius - tube)
	torus.outer_radius = radius + tube
	torus.rings = 64
	torus.ring_segments = 8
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
	_visual_frequency = inst.frequency_hz
	_visual_stability = inst.stability
	_visual_coherence = inst.coherence
	if not _assembly.is_empty():
		ManifestationVisualIdentitySystem.apply_simulation_state(_assembly, inst)


func update_lod(camera_position: Vector3, forced_lod: int = -1) -> int:
	_forced_lod = forced_lod
	if _assembly.is_empty():
		return ManifestationVisualIdentitySystem.LodLevel.HIGH
	var dist := global_position.distance_to(camera_position)
	_lod_level = ManifestationVisualIdentitySystem.apply_lod(_assembly, dist, _forced_lod)
	return _lod_level


func get_lod_level() -> int:
	return _lod_level


func get_visual_metrics() -> Dictionary:
	return {
		"profile_id": profile_id,
		"lod_level": _lod_level,
		"particle_count": int(_assembly.get("particle_count", 0)),
		"animated_parts": Array(_assembly.get("animated_parts", [])).size(),
	}


## Frequenz-Impulswelle bei bewusster Abstimmung durch den Spieler (Aufgabe J).
func trigger_frequency_ripple(delta_freq: float) -> void:
	var primary_col := Color(0.28, 0.96, 1.0, 0.88) if delta_freq >= 0.0 else Color(0.96, 0.42, 0.88, 0.88)
	var secondary_col := Color(0.68, 0.44, 1.0, 0.68)
	for layer_idx in range(2):
		var col := primary_col if layer_idx == 0 else secondary_col
		var ripple := _create_thin_arc_ring(_base_radius * (1.0 + float(layer_idx) * 0.22), 0.028 - float(layer_idx) * 0.008, col)
		ripple.rotation_degrees = Vector3(14.0 + float(layer_idx) * 24.0, float(layer_idx) * 32.0, -12.0 * float(layer_idx))
		add_child(ripple)
		_ripples.append({
			"node": ripple,
			"mat": ripple.material_override,
			"age": -float(layer_idx) * 0.14,
			"duration": 1.45,
			"color": col,
		})


## Dezenter Echo-Reaktionsimpuls, wenn eine verbundene Nachbar-Manifestation kausal reagiert (Aufgabe J).
func trigger_resonance_reaction_pulse(is_strengthened: bool) -> void:
	var col := Color(0.45, 0.98, 0.92, 0.78) if is_strengthened else Color(0.98, 0.46, 0.72, 0.78)
	var ripple := _create_thin_arc_ring(_base_radius * 1.15, 0.020, col)
	ripple.rotation_degrees = Vector3(-18.0, 22.0, 14.0)
	add_child(ripple)
	_ripples.append({
		"node": ripple,
		"mat": ripple.material_override,
		"age": -0.18,
		"duration": 1.35,
		"color": col,
	})


func set_interaction_state(hovered: bool, selected: bool, focused: bool) -> void:
	_is_hovered = hovered
	_is_selected = selected
	_is_focused = focused
	if _hover_brackets != null:
		_hover_brackets.visible = _is_hovered and not _is_selected
	if _selection_brackets != null:
		_selection_brackets.visible = _is_selected
	if _focus_halo != null:
		_focus_halo.visible = _is_focused


func _process(delta: float) -> void:
	_anim_time += delta
	if not _assembly.is_empty():
		ManifestationVisualIdentitySystem.animate_assembly(
			_assembly,
			delta,
			_anim_time,
			_visual_frequency,
			_visual_stability,
			_visual_coherence,
			_lod_level
		)

	if _selection_brackets != null and _selection_brackets.visible:
		_selection_brackets.rotate_y(0.24 * delta)
	if _focus_halo != null and _focus_halo.visible:
		_focus_halo.rotate_y(-0.18 * delta)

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
			var scale_v := 1.0 + t * 3.4
			node.scale = Vector3(scale_v, 1.0, scale_v)
			var mat: StandardMaterial3D = r["mat"]
			var base_col: Color = r["color"]
			mat.albedo_color = Color(base_col.r, base_col.g, base_col.b, (1.0 - t) * (1.0 - t) * 0.85)
		idx -= 1
