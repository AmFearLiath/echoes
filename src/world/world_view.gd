class_name WorldView
extends Node3D

## Zentrale 3D-World-View fuer ECHOES (Cosmic Diorama & Living Universe).
## Visualisiert ausschliesslich den Simulationszustand und leitet Auswahlereignisse weiter.

signal instance_hovered(instance_id: String)
signal instance_selected(instance_id: String)
signal instance_focus_requested(instance_id: String)
signal empty_space_clicked()
signal camera_distance_changed(distance: float)

var camera_rig: CosmicCameraRig
var _visuals: Dictionary = {} # instance_id -> ManifestationVisual
var _relationship_mesh_inst: MeshInstance3D
var _relationship_mesh: ImmediateMesh
var _relationship_mat: StandardMaterial3D
var _show_relationships: bool = true

var _hovered_id: String = ""
var _selected_id: String = ""
var _focused_id: String = ""
var _pointer_over_ui: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _press_time_msec: int = 0
var _last_click_time_msec: int = 0
var _last_click_id: String = ""


func _ready() -> void:
	_setup_environment()
	_setup_lighting()
	_setup_starfield()
	_setup_relationship_layer()

	camera_rig = CosmicCameraRig.new()
	camera_rig.name = "CosmicCameraRig"
	add_child(camera_rig)
	camera_rig.distance_changed.connect(func(d: float) -> void: camera_distance_changed.emit(d))


func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.022, 0.055)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.08, 0.10, 0.22)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_strength = 0.75
	env.glow_bloom = 0.18
	env.glow_hdr_threshold = 1.05

	var world_env := WorldEnvironment.new()
	world_env.name = "CosmicWorldEnvironment"
	world_env.environment = env
	add_child(world_env)


func _setup_lighting() -> void:
	var cyan_rim := DirectionalLight3D.new()
	cyan_rim.name = "CyanRimLight"
	cyan_rim.light_color = Color(0.32, 0.88, 1.0)
	cyan_rim.light_energy = 1.35
	cyan_rim.rotation_degrees = Vector3(-35.0, -45.0, 0.0)
	add_child(cyan_rim)

	var violet_fill := DirectionalLight3D.new()
	violet_fill.name = "VioletFillLight"
	violet_fill.light_color = Color(0.58, 0.28, 1.0)
	violet_fill.light_energy = 0.85
	violet_fill.rotation_degrees = Vector3(28.0, 135.0, 0.0)
	add_child(violet_fill)

	var magenta_accent := OmniLight3D.new()
	magenta_accent.name = "MagentaAccentLight"
	magenta_accent.light_color = Color(0.95, 0.22, 0.65)
	magenta_accent.light_energy = 2.0
	magenta_accent.omni_range = 24.0
	magenta_accent.position = Vector3(-5.5, -3.0, -5.0)
	add_child(magenta_accent)


func _setup_starfield() -> void:
	var multi_inst := MultiMeshInstance3D.new()
	multi_inst.name = "CosmicStarfield"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var star_sphere := SphereMesh.new()
	star_sphere.radius = 0.14
	star_sphere.height = 0.28
	star_sphere.radial_segments = 6
	star_sphere.rings = 4
	mm.mesh = star_sphere
	mm.instance_count = 720

	var rng := RandomNumberGenerator.new()
	rng.seed = 42019
	var palette := [
		Color(0.75, 0.88, 1.0),
		Color(0.62, 0.58, 1.0),
		Color(1.0, 0.82, 0.72),
		Color(0.45, 0.92, 1.0),
	]

	for i in range(mm.instance_count):
		var theta := rng.randf_range(0.0, TAU)
		var phi := acos(rng.randf_range(-1.0, 1.0))
		var dist := rng.randf_range(48.0, 160.0)
		var pos := Vector3(
			dist * sin(phi) * cos(theta),
			dist * cos(phi),
			dist * sin(phi) * sin(theta)
		)
		var s := rng.randf_range(0.35, 1.45)
		var xform := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), pos)
		mm.set_instance_transform(i, xform)
		var col: Color = palette[i % palette.size()] * rng.randf_range(0.45, 1.15)
		mm.set_instance_color(i, col)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	multi_inst.multimesh = mm
	multi_inst.material_override = mat
	add_child(multi_inst)


func _setup_relationship_layer() -> void:
	_relationship_mesh = ImmediateMesh.new()
	_relationship_mesh_inst = MeshInstance3D.new()
	_relationship_mesh_inst.name = "RelationshipOverlays"
	_relationship_mesh_inst.mesh = _relationship_mesh
	_relationship_mat = StandardMaterial3D.new()
	_relationship_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_relationship_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_relationship_mat.albedo_color = Color(0.45, 0.78, 1.0, 0.58)
	_relationship_mesh_inst.material_override = _relationship_mat
	add_child(_relationship_mesh_inst)


func set_pointer_over_ui(over_ui: bool) -> void:
	_pointer_over_ui = over_ui


func set_relationships_visible(visible_flag: bool) -> void:
	_show_relationships = visible_flag
	if _relationship_mesh_inst != null:
		_relationship_mesh_inst.visible = visible_flag


func rebuild_from_state(engine: SimulationEngine) -> void:
	for vis in _visuals.values():
		vis.queue_free()
	_visuals.clear()

	for id in engine.state.get_sorted_instance_ids():
		var inst: ManifestationInstance = engine.state.instances[id]
		var def_data := engine.definitions.get_definition(inst.definition_id)
		var visual := ManifestationVisual.new()
		add_child(visual)
		visual.setup(inst, def_data)
		_visuals[id] = visual

	sync_from_state(engine)


func sync_from_state(engine: SimulationEngine) -> void:
	for id in engine.state.instances.keys():
		var inst: ManifestationInstance = engine.state.instances[id]
		if _visuals.has(id):
			_visuals[id].sync_from_instance(inst)
		else:
			var def_data := engine.definitions.get_definition(inst.definition_id)
			var visual := ManifestationVisual.new()
			add_child(visual)
			visual.setup(inst, def_data)
			_visuals[id] = visual

	_update_relationship_lines(engine.state)
	_refresh_visual_indicators()


func _update_relationship_lines(state: UniverseState) -> void:
	_relationship_mesh.clear_surfaces()
	if not _show_relationships or state.relationships.is_empty():
		return

	var avg_strength := 0.0
	var drawn := 0
	_relationship_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	for rel in state.relationships:
		var src := state.get_instance(String(rel.get("source_id", "")))
		var dst := state.get_instance(String(rel.get("target_id", "")))
		if src == null or dst == null:
			continue
		_relationship_mesh.surface_add_vertex(src.position)
		_relationship_mesh.surface_add_vertex(dst.position)
		avg_strength += float(rel.get("strength", 0.5))
		drawn += 1
	_relationship_mesh.surface_end()
	if drawn > 0 and _relationship_mat != null:
		var s := clampf(avg_strength / float(drawn), 0.1, 1.0)
		var col := Color(0.38, 0.62, 1.0).lerp(Color(0.55, 0.96, 1.0), s)
		_relationship_mat.albedo_color = Color(col.r, col.g, col.b, 0.28 + s * 0.65)


func set_selection_and_focus(selected_id: String, focused_id: String) -> void:
	_selected_id = selected_id
	_focused_id = focused_id
	_refresh_visual_indicators()


func focus_camera_on_instance(instance_id: String) -> void:
	if _visuals.has(instance_id):
		var vis: ManifestationVisual = _visuals[instance_id]
		camera_rig.focus_on_position(vis.global_position, 7.2)


func _refresh_visual_indicators() -> void:
	for id in _visuals.keys():
		var vis: ManifestationVisual = _visuals[id]
		vis.set_interaction_state(id == _hovered_id, id == _selected_id, id == _focused_id)


func _unhandled_input(event: InputEvent) -> void:
	if _pointer_over_ui:
		return

	camera_rig.handle_world_input(event)

	if event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		var hit_id := _raycast_instance(mm.position)
		if hit_id != _hovered_id:
			_hovered_id = hit_id
			_refresh_visual_indicators()
			instance_hovered.emit(_hovered_id)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_press_pos = mb.position
				_press_time_msec = Time.get_ticks_msec()
			else:
				if mb.position.distance_to(_press_pos) < 8.0:
					var hit_id := _raycast_instance(mb.position)
					if hit_id != "":
						var now := Time.get_ticks_msec()
						if hit_id == _last_click_id and (now - _last_click_time_msec) < 380:
							instance_focus_requested.emit(hit_id)
							_last_click_time_msec = 0
						else:
							instance_selected.emit(hit_id)
							_last_click_id = hit_id
							_last_click_time_msec = now
					else:
						empty_space_clicked.emit()


func _raycast_instance(screen_pos: Vector2) -> String:
	if camera_rig == null or camera_rig.camera == null:
		return ""
	var from := camera_rig.camera.project_ray_origin(screen_pos)
	var to := from + camera_rig.camera.project_ray_normal(screen_pos) * 200.0
	var query := PhysicsRayQueryParameters3D.create(from, to)
	var space_state := get_world_3d().direct_space_state
	if space_state == null:
		return ""
	var hit := space_state.intersect_ray(query)
	if hit.is_empty():
		return ""
	var collider: Object = hit.get("collider", null)
	if collider != null and collider.has_meta("instance_id"):
		return String(collider.get_meta("instance_id"))
	return ""
