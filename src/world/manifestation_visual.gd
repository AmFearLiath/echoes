class_name ManifestationVisual
extends Node3D

## Schlanker 3D-Host fuer eine Manifestations-Instanz (P1.2 Extension).
## Delegiert Silhouette, volumetrisches Cosmic Energy Field, verzweigtes Filamentnetzwerk,
## 6-Kanal-Zustandssynchronisation, Bewegung und 3-stufiges LOD an ManifestationVisualIdentitySystem.
## Unterstuetzt zudem visuelle Entstehungs- und Aufloesungs-Uebergaenge ohne Simulationsaenderung.
## VOLLSTAENDIG FREI VON TORUS-RINGEN UND KREISWELLEN!

signal dissolution_finished(instance_id: String)

var instance_id: String = ""
var profile_id: String = ""
var _base_radius: float = 0.95
var _assembly: Dictionary = {}
var _lod_level: int = ManifestationVisualIdentitySystem.LodLevel.HIGH
var _forced_lod: int = -1

# Silhouettenschonende 4-Punkt-Kristall-Fokusmarker (keine geschlossenen Ringe!)
var _hover_markers: Node3D
var _selection_markers: Node3D

# Entstehungs- & Aufloesungs-Uebergang (Bonus-Wunsch: dynamische Emergenz-/Aufloesungsanimation)
var _transition_mode: String = "idle" # "idle" | "emerging" | "dissolving"
var _transition_t: float = 1.0
var _transition_duration: float = 1.25

var _is_hovered: bool = false
var _is_selected: bool = false
var _is_focused: bool = false
var _anim_time: float = 0.0
var _visual_frequency: float = 0.732
var _visual_stability: float = 0.78
var _visual_coherence: float = 0.86


func setup(inst: ManifestationInstance, definition: Dictionary, animate_emergence: bool = false) -> void:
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

	if animate_emergence:
		play_emergence_transition(1.35)


func _build_pick_collider() -> void:
	var body := StaticBody3D.new()
	body.name = "PickBody"
	body.set_meta("instance_id", instance_id)
	var shape_node := CollisionShape3D.new()
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = _base_radius * 2.15
	shape_node.shape = sphere_shape
	body.add_child(shape_node)
	add_child(body)


func _build_state_indicators() -> void:
	# Dezente 4-Punkt-Diamant-Eckmarker statt geschlossener Kreise oder Ringe
	_hover_markers = _create_corner_diamonds(_base_radius * 2.15, Color(0.50, 0.94, 1.0, 0.55), 0.11)
	_hover_markers.visible = false
	add_child(_hover_markers)

	_selection_markers = _create_corner_diamonds(_base_radius * 2.35, Color(0.38, 0.98, 1.0, 0.92), 0.16)
	_selection_markers.visible = false
	add_child(_selection_markers)


func _create_corner_diamonds(radius: float, col: Color, size_v: float) -> Node3D:
	var root_node := Node3D.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.albedo_color = col

	var shard := ManifestationGeometryBuilders.create_crystal_shard_mesh(size_v * 0.45, size_v * 1.6, 4)
	for i in range(4):
		var ang := float(i) * (PI * 0.5) + PI * 0.25
		var pos := Vector3(cos(ang) * radius, 0.0, sin(ang) * radius)
		var m := MeshInstance3D.new()
		m.mesh = shard
		m.position = pos
		m.look_at_from_position(pos, Vector3.ZERO, Vector3.UP)
		m.material_override = mat
		root_node.add_child(m)
	return root_node


func sync_from_instance(inst: ManifestationInstance) -> void:
	position = inst.position
	_visual_frequency = inst.frequency_hz
	_visual_stability = inst.stability
	_visual_coherence = inst.coherence
	if not _assembly.is_empty():
		ManifestationVisualIdentitySystem.apply_simulation_state(_assembly, inst)


## Startet eine organische visuelle Entstehungs-Uebergangsanimation (Kondensation aus Energie).
func play_emergence_transition(duration: float = 1.35) -> void:
	_transition_mode = "emerging"
	_transition_t = 0.0
	_transition_duration = maxf(0.2, duration)
	_apply_transition_visual(0.01)


## Startet eine organische visuelle Aufloesungs-Uebergangsanimation vor dem Entfernen.
func play_dissolution_transition(duration: float = 1.15) -> void:
	if _transition_mode == "dissolving":
		return
	_transition_mode = "dissolving"
	_transition_t = 1.0
	_transition_duration = maxf(0.2, duration)


func is_dissolving() -> bool:
	return _transition_mode == "dissolving"


func get_transition_factor() -> float:
	return _transition_t


func _apply_transition_visual(f: float) -> void:
	var eased := f * f * (3.0 - 2.0 * f)
	scale = Vector3.ONE * lerpf(0.18, 1.0, eased)
	if not _assembly.is_empty():
		ManifestationVisualIdentitySystem.apply_transition_factor(_assembly, eased)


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
	var ef: Dictionary = _assembly.get("energy_field", {})
	return {
		"profile_id": profile_id,
		"lod_level": _lod_level,
		"particle_count": int(_assembly.get("particle_count", 0)),
		"animated_parts": Array(_assembly.get("animated_parts", [])).size(),
		"filament_branches": Array(ef.get("filament_paths", [])).size(),
		"transition_mode": _transition_mode,
	}


func set_interaction_state(hovered: bool, selected: bool, focused: bool) -> void:
	_is_hovered = hovered
	_is_selected = selected
	_is_focused = focused
	if _hover_markers != null:
		_hover_markers.visible = _is_hovered and not _is_selected
	if _selection_markers != null:
		_selection_markers.visible = _is_selected or _is_focused


func _process(delta: float) -> void:
	_anim_time += delta
	if _transition_mode == "emerging":
		_transition_t = minf(1.0, _transition_t + delta / _transition_duration)
		_apply_transition_visual(_transition_t)
		if _transition_t >= 1.0:
			_transition_mode = "idle"
	elif _transition_mode == "dissolving":
		_transition_t = maxf(0.0, _transition_t - delta / _transition_duration)
		_apply_transition_visual(_transition_t)
		if _transition_t <= 0.0:
			_transition_mode = "idle"
			dissolution_finished.emit(instance_id)
			queue_free()
			return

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

	if _selection_markers != null and _selection_markers.visible:
		_selection_markers.rotate_y(0.28 * delta)
		var pulse := 1.0 + sin(_anim_time * 3.0) * 0.05
		_selection_markers.scale = Vector3.ONE * pulse
