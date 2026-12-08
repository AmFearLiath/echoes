class_name WorldView
extends Node3D

## Zentrale 3D-World-View fuer ECHOES (Cosmic Diorama & Living Universe).
## Epische kosmische Nebel-Atmosphaere, leuchtende Resonanzbruecken und gerichtete Energiefluesse.
## Visualisiert ausschliesslich den Simulationszustand und leitet Auswahlereignisse weiter.

signal instance_hovered(instance_id: String)
signal instance_selected(instance_id: String)
signal instance_focus_requested(instance_id: String)
signal empty_space_clicked()
signal camera_distance_changed(distance: float)

const COSMIC_NEBULA_SKY_SHADER := """
shader_type sky;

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
		p = p * 2.05 + vec3(1.7, 9.2, 4.3);
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float n1 = fbm(dir * 2.5 + vec3(0.0, 0.25, 0.0));
	float n2 = fbm(dir * 5.4 + vec3(n1 * 1.6));
	float dust_lane = fbm(dir * 8.5 + vec3(n2 * 1.2));
	float band = exp(-abs(dir.y * 1.9 + sin(dir.x * 2.2 + dir.z * 1.4) * 0.36) * 2.3);

	vec3 deep_space = vec3(0.007, 0.010, 0.030);
	vec3 violet_cloud = vec3(0.12, 0.045, 0.28);
	vec3 cyan_cloud = vec3(0.025, 0.16, 0.28);
	vec3 magenta_wisp = vec3(0.24, 0.045, 0.21);
	vec3 gold_core = vec3(0.24, 0.16, 0.10);

	vec3 col = deep_space;
	col += violet_cloud * smoothstep(0.30, 0.86, n1) * (0.42 + band * 0.85);
	col += cyan_cloud * smoothstep(0.42, 0.88, n2) * (0.25 + band * 0.85);
	col += magenta_wisp * smoothstep(0.56, 0.90, n1 * n2 * 1.9) * band * 0.72;
	col += gold_core * smoothstep(0.68, 0.94, n2) * band * 0.45;
	// Feine dunkle kosmische Staubbaender fuer galaktische Tiefe
	col *= 1.0 - smoothstep(0.58, 0.85, dust_lane) * band * 0.48;

	// Feine runde funkelnde Hintergrund-Mikrosterne ohne Block-Artefakte
	vec3 sp = dir * 160.0;
	vec3 star_cell = floor(sp);
	vec3 star_f = fract(sp) - 0.5;
	float star_rnd = hash3(star_cell);
	if (star_rnd > 0.965) {
		vec3 jitter = vec3(hash3(star_cell + 11.3), hash3(star_cell + 27.1), hash3(star_cell + 43.7)) - 0.5;
		float d = length(star_f - jitter * 0.45);
		float pinpoint = smoothstep(0.14, 0.015, d);
		float twinkle = 0.72 + 0.28 * sin(TIME * (1.6 + fract(star_rnd * 97.0) * 3.2) + star_rnd * 60.0);
		vec3 star_tint = mix(vec3(0.70, 0.88, 1.0), vec3(1.0, 0.84, 0.68), fract(star_rnd * 31.0));
		col += star_tint * pinpoint * pinpoint * 1.15 * twinkle;
	}

	COLOR = col;
}
"""

var camera_rig: CosmicCameraRig
var _visuals: Dictionary = {} # instance_id -> ManifestationVisual
var _energy_flow_visual: EnergyFlowVisual
var _impulse_renderer: ImpulsePropagationRenderer
var _world_env: WorldEnvironment
var _stardust_pivot: Node3D
var _nebula_depth_pivot: Node3D
var _show_relationships: bool = true
var _forced_lod: int = -1
var _lod_update_accum: float = 0.0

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
	_setup_nebula_depth_layers()
	_setup_near_stardust()

	_energy_flow_visual = EnergyFlowVisual.new()
	_energy_flow_visual.name = "EnergyFlowVisual"
	add_child(_energy_flow_visual)

	_impulse_renderer = ImpulsePropagationRenderer.new()
	_impulse_renderer.name = "ImpulsePropagationRenderer"
	add_child(_impulse_renderer)

	camera_rig = CosmicCameraRig.new()
	camera_rig.name = "CosmicCameraRig"
	add_child(camera_rig)
	camera_rig.distance_changed.connect(func(d: float) -> void: camera_distance_changed.emit(d))


func _setup_environment() -> void:
	var env := Environment.new()
	var sky_shader := Shader.new()
	sky_shader.code = COSMIC_NEBULA_SKY_SHADER
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = sky_shader
	var sky := Sky.new()
	sky.sky_material = sky_mat

	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.10, 0.12, 0.26)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.74
	env.glow_strength = 0.92
	env.glow_bloom = 0.26
	env.glow_hdr_threshold = 0.88

	_world_env = WorldEnvironment.new()
	_world_env.name = "CosmicWorldEnvironment"
	_world_env.environment = env
	add_child(_world_env)


func apply_graphics_settings(quality: String, bloom_enabled: bool, particle_density: float) -> void:
	if quality == "low":
		set_forced_lod(ManifestationVisualIdentitySystem.LodLevel.LOW)
	elif quality == "medium":
		set_forced_lod(ManifestationVisualIdentitySystem.LodLevel.MEDIUM)
	else:
		set_forced_lod(-1)
	if _world_env != null and _world_env.environment != null:
		_world_env.environment.glow_enabled = bloom_enabled
	if _stardust_pivot != null:
		_stardust_pivot.visible = particle_density >= 0.65


func _setup_lighting() -> void:
	var cyan_rim := DirectionalLight3D.new()
	cyan_rim.name = "CyanRimLight"
	cyan_rim.light_color = Color(0.32, 0.88, 1.0)
	cyan_rim.light_energy = 1.45
	cyan_rim.rotation_degrees = Vector3(-35.0, -45.0, 0.0)
	add_child(cyan_rim)

	var violet_fill := DirectionalLight3D.new()
	violet_fill.name = "VioletFillLight"
	violet_fill.light_color = Color(0.58, 0.28, 1.0)
	violet_fill.light_energy = 0.95
	violet_fill.rotation_degrees = Vector3(28.0, 135.0, 0.0)
	add_child(violet_fill)

	var magenta_accent := OmniLight3D.new()
	magenta_accent.name = "MagentaAccentLight"
	magenta_accent.light_color = Color(0.95, 0.22, 0.65)
	magenta_accent.light_energy = 2.4
	magenta_accent.omni_range = 28.0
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
	mm.instance_count = 860

	var rng := RandomNumberGenerator.new()
	rng.seed = 42019
	var palette := [
		Color(0.80, 0.92, 1.0),
		Color(0.68, 0.56, 1.0),
		Color(1.0, 0.82, 0.68),
		Color(0.42, 0.95, 1.0),
		Color(1.0, 0.55, 0.85),
	]

	for i in range(mm.instance_count):
		var theta := rng.randf_range(0.0, TAU)
		var phi := acos(rng.randf_range(-1.0, 1.0))
		var dist := rng.randf_range(42.0, 165.0)
		var pos := Vector3(
			dist * sin(phi) * cos(theta),
			dist * cos(phi),
			dist * sin(phi) * sin(theta)
		)
		var s := rng.randf_range(0.32, 1.55)
		var xform := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), pos)
		mm.set_instance_transform(i, xform)
		var col: Color = palette[i % palette.size()] * rng.randf_range(0.55, 1.45)
		mm.set_instance_color(i, col)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	multi_inst.multimesh = mm
	multi_inst.material_override = mat
	add_child(multi_inst)


func _setup_near_stardust() -> void:
	_stardust_pivot = Node3D.new()
	_stardust_pivot.name = "CosmicStardust"
	add_child(_stardust_pivot)

	var dust_mm_inst := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var speck := SphereMesh.new()
	speck.radius = 0.024
	speck.height = 0.048
	speck.radial_segments = 6
	speck.rings = 4
	mm.mesh = speck
	mm.instance_count = 180

	var rng := RandomNumberGenerator.new()
	rng.seed = 90817
	var colors := [
		Color(0.35, 0.90, 1.0, 0.55),
		Color(0.72, 0.42, 1.0, 0.50),
		Color(1.0, 0.52, 0.80, 0.45),
		Color(0.88, 0.94, 1.0, 0.45),
	]
	for i in range(mm.instance_count):
		var pos := Vector3(
			rng.randf_range(-16.0, 18.0),
			rng.randf_range(-7.0, 8.0),
			rng.randf_range(-16.0, 14.0)
		)
		var s := rng.randf_range(0.45, 1.35)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * s), pos))
		mm.set_instance_color(i, colors[i % colors.size()])

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.vertex_color_use_as_albedo = true
	dust_mm_inst.multimesh = mm
	dust_mm_inst.material_override = mat
	_stardust_pivot.add_child(dust_mm_inst)


func _setup_nebula_depth_layers() -> void:
	# Dezente 3D-Tiefen-Nebelschleier in groesserer Entfernung fuer echte Parallax-Raumtiefe (Aufgabe H)
	_nebula_depth_pivot = Node3D.new()
	_nebula_depth_pivot.name = "CosmicDepthLayers"
	add_child(_nebula_depth_pivot)

	var veil_shader := Shader.new()
	veil_shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec3 u_tint : source_color = vec3(0.18, 0.09, 0.36);
uniform float u_opacity : hint_range(0.0, 0.4) = 0.14;
void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float r = length(uv);
	float cloud = smoothstep(1.0, 0.08, r);
	float wisp = 0.65 + 0.35 * sin(uv.x * 3.8 + sin(uv.y * 3.2) * 1.4);
	ALBEDO = u_tint * wisp;
	ALPHA = clamp(cloud * cloud * wisp * u_opacity, 0.0, 0.25);
}
"""
	var layer_specs := [
		[Vector3(-18.0, 6.0, -34.0), Vector2(36.0, 22.0), Color(0.18, 0.08, 0.40), 0.13, Vector3(8.0, 22.0, -10.0)],
		[Vector3(24.0, -5.0, -40.0), Vector2(42.0, 24.0), Color(0.05, 0.22, 0.38), 0.12, Vector3(-6.0, -28.0, 12.0)],
		[Vector3(4.0, 14.0, -52.0), Vector2(54.0, 30.0), Color(0.28, 0.08, 0.30), 0.10, Vector3(12.0, 4.0, 6.0)],
		[Vector3(-26.0, -9.0, 26.0), Vector2(38.0, 22.0), Color(0.08, 0.18, 0.36), 0.10, Vector3(-8.0, 145.0, -8.0)],
	]
	for spec in layer_specs:
		var mi := MeshInstance3D.new()
		var plane := QuadMesh.new()
		plane.size = spec[1]
		mi.mesh = plane
		mi.position = spec[0]
		mi.rotation_degrees = spec[4]
		var mat := ShaderMaterial.new()
		mat.shader = veil_shader
		mat.set_shader_parameter("u_tint", spec[2])
		mat.set_shader_parameter("u_opacity", float(spec[3]))
		mi.material_override = mat
		_nebula_depth_pivot.add_child(mi)


func _process(delta: float) -> void:
	if _stardust_pivot != null:
		_stardust_pivot.rotate_y(0.010 * delta)
	if _nebula_depth_pivot != null:
		_nebula_depth_pivot.rotate_y(0.0025 * delta)

	# Gedrosselte LOD-Aktualisierung (4x/Sek statt pro Frame) fuer maximale Skalierbarkeit (Aufgabe L)
	_lod_update_accum += delta
	if _lod_update_accum >= 0.25:
		_lod_update_accum = 0.0
		update_all_lods()


func set_forced_lod(lod: int) -> void:
	_forced_lod = lod
	update_all_lods()


func update_all_lods() -> void:
	if camera_rig == null or camera_rig.camera == null:
		return
	var cam_pos := camera_rig.camera.global_position
	for vis in _visuals.values():
		vis.update_lod(cam_pos, _forced_lod)
	if _energy_flow_visual != null:
		var flow_lod := _forced_lod
		if flow_lod < 0:
			var dist := camera_rig.get_distance()
			flow_lod = ManifestationVisualIdentitySystem.LodLevel.LOW if dist >= ManifestationVisualIdentitySystem.LOD_LOW_DIST else ManifestationVisualIdentitySystem.LodLevel.HIGH
		_energy_flow_visual.set_lod_level(flow_lod)
		if _impulse_renderer != null:
			_impulse_renderer.set_lod_level(flow_lod)


func set_paused_visuals(paused: bool) -> void:
	if _impulse_renderer != null:
		_impulse_renderer.set_paused(paused)


func get_visual_diagnostics() -> Dictionary:
	var total_particles := 0
	var total_filaments := 0
	var lod_counts := {0: 0, 1: 0, 2: 0}
	var profiles: Array[String] = []
	for vis in _visuals.values():
		var m: Dictionary = vis.get_visual_metrics()
		total_particles += int(m["particle_count"])
		total_filaments += int(m.get("filament_branches", 0))
		var lvl := int(m["lod_level"])
		lod_counts[lvl] = int(lod_counts.get(lvl, 0)) + 1
		var pid := String(m["profile_id"])
		if not profiles.has(pid):
			profiles.append(pid)
	return {
		"visual_count": _visuals.size(),
		"distinct_profiles": profiles,
		"total_mote_particles": total_particles,
		"total_filament_branches": total_filaments,
		"active_impulses": _impulse_renderer.get_active_impulse_count() if _impulse_renderer != null else 0,
		"lod_counts": lod_counts,
	}


func set_pointer_over_ui(over_ui: bool) -> void:
	_pointer_over_ui = over_ui


func set_relationships_visible(visible_flag: bool) -> void:
	_show_relationships = visible_flag
	if _energy_flow_visual != null:
		_energy_flow_visual.visible = visible_flag


## Loest die neue raeumliche kosmische Impulsausbreitung aus (ersetzt alle Ringwellen!).
func trigger_intervention_feedback(
	instance_id: String,
	delta_freq: float,
	partner_ids: Array[String] = [],
	is_harmonic: bool = true
) -> void:
	if _impulse_renderer == null or not _visuals.has(instance_id):
		return
	var src_vis: ManifestationVisual = _visuals[instance_id]
	var partner_targets: Array[Dictionary] = []
	for pid in partner_ids:
		if _visuals.has(pid):
			var p_vis: ManifestationVisual = _visuals[pid]
			partner_targets.append({
				"position": p_vis.global_position,
				"callback": Callable(),
			})
	_impulse_renderer.spawn_impulse(src_vis.global_position, delta_freq, is_harmonic, partner_targets, 6.4)


func trigger_partner_reaction(partner_id: String, is_strengthened: bool) -> void:
	if _impulse_renderer != null and partner_id != "" and _visuals.has(partner_id):
		var partner_vis: ManifestationVisual = _visuals[partner_id]
		_impulse_renderer.spawn_target_reaction_flare(partner_vis.global_position, is_strengthened)


func rebuild_from_state(engine: SimulationEngine) -> void:
	for vis in _visuals.values():
		vis.queue_free()
	_visuals.clear()

	for id in engine.state.get_sorted_instance_ids():
		var inst: ManifestationInstance = engine.state.instances[id]
		var def_data := engine.definitions.get_definition(inst.definition_id)
		var visual := ManifestationVisual.new()
		add_child(visual)
		visual.setup(inst, def_data, false)
		_visuals[id] = visual

	sync_from_state(engine)


func sync_from_state(engine: SimulationEngine) -> void:
	var live_ids: Dictionary = {}
	for id in engine.state.instances.keys():
		live_ids[id] = true
		var inst: ManifestationInstance = engine.state.instances[id]
		if _visuals.has(id):
			_visuals[id].sync_from_instance(inst)
		else:
			# Dynamisch neu entstandene Manifestation kondensiert organisch aus Energie!
			var def_data := engine.definitions.get_definition(inst.definition_id)
			var visual := ManifestationVisual.new()
			add_child(visual)
			visual.setup(inst, def_data, engine.state.tick_count > 1)
			_visuals[id] = visual

	# Aufgeloeste Manifestationen spielen sanfte Aufloesungsanimation vor queue_free()
	for old_id in _visuals.keys():
		if not live_ids.has(old_id):
			var old_vis: ManifestationVisual = _visuals[old_id]
			_visuals.erase(old_id)
			old_vis.play_dissolution_transition(1.15)

	if _energy_flow_visual != null:
		_energy_flow_visual.visible = _show_relationships
		_energy_flow_visual.sync_from_state(engine.state)

	_refresh_visual_indicators()


func set_selection_and_focus(selected_id: String, focused_id: String) -> void:
	_selected_id = selected_id
	_focused_id = focused_id
	_refresh_visual_indicators()


func focus_camera_on_instance(instance_id: String) -> void:
	if _visuals.has(instance_id):
		var vis: ManifestationVisual = _visuals[instance_id]
		camera_rig.focus_on_position(vis.global_position, 7.2)


func project_instance_to_screen(instance_id: String) -> Dictionary:
	if camera_rig == null or camera_rig.camera == null or not _visuals.has(instance_id):
		return {"visible": false, "pos": Vector2.ZERO}
	var vis: ManifestationVisual = _visuals[instance_id]
	var world_p := vis.global_position
	if camera_rig.camera.is_position_behind(world_p):
		return {"visible": false, "pos": Vector2.ZERO}
	return {"visible": true, "pos": camera_rig.camera.unproject_position(world_p)}


func project_relationship_midpoint(source_id: String, target_id: String) -> Dictionary:
	if camera_rig == null or camera_rig.camera == null:
		return {"visible": false, "pos": Vector2.ZERO}
	if not _visuals.has(source_id) or not _visuals.has(target_id):
		return {"visible": false, "pos": Vector2.ZERO}
	var p_a: Vector3 = (_visuals[source_id] as ManifestationVisual).global_position
	var p_b: Vector3 = (_visuals[target_id] as ManifestationVisual).global_position
	var mid := (p_a + p_b) * 0.5 + Vector3(0.0, 0.35, 0.0)
	if camera_rig.camera.is_position_behind(mid):
		return {"visible": false, "pos": Vector2.ZERO}
	return {"visible": true, "pos": camera_rig.camera.unproject_position(mid)}


func trigger_tool_visual_feedback(tool_id: String, instance_id: String, partner_id: String = "", is_harmonic: bool = true) -> void:
	if not _visuals.has(instance_id):
		return
	var vis: ManifestationVisual = _visuals[instance_id]
	var origin := vis.global_position
	var partners: Array[String] = []
	if partner_id != "" and _visuals.has(partner_id):
		partners.append(partner_id)

	match tool_id:
		"scanner":
			if _impulse_renderer != null:
				_impulse_renderer.spawn_target_reaction_flare(origin, true)
		"impulse":
			trigger_intervention_feedback(instance_id, 0.14 if is_harmonic else -0.18, partners, is_harmonic)
		"link_generator":
			trigger_intervention_feedback(instance_id, 0.16, partners, true)
		"stabilizer":
			if _impulse_renderer != null:
				_impulse_renderer.spawn_target_reaction_flare(origin, true)
		"manipulator":
			trigger_intervention_feedback(instance_id, 0.12, partners, true)
		"feed_energy":
			if partner_id != "" and _visuals.has(partner_id):
				trigger_intervention_feedback(partner_id, 0.18, [instance_id], true)
			elif _impulse_renderer != null:
				_impulse_renderer.spawn_target_reaction_flare(origin, true)
		_:
			if _impulse_renderer != null:
				_impulse_renderer.spawn_target_reaction_flare(origin, is_harmonic)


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
