class_name CosmicCameraRig
extends Node3D

## Freie 3D-Kamera fuer ECHOES (Orbit, Pan, Zoom und Fokusuebergang).
## Veraendert niemals den Simulationszustand – reine Wahrnehmungsperspektive.

signal distance_changed(distance: float)

const MIN_DISTANCE := 2.6
const MAX_DISTANCE := 42.0
const MIN_PITCH_RAD := -1.38
const MAX_PITCH_RAD := 1.38
const ORBIT_SENSITIVITY := 0.0065
const PAN_SENSITIVITY := 0.0018
const ZOOM_FACTOR := 0.14
const KEYBOARD_PAN_SPEED := 7.5
const SMOOTH_SPEED := 9.0

var camera: Camera3D

var _target_pivot: Vector3 = Vector3.ZERO
var _current_pivot: Vector3 = Vector3.ZERO
var _target_yaw: float = 0.62
var _current_yaw: float = 0.62
var _target_pitch: float = -0.34
var _current_pitch: float = -0.34
var _target_distance: float = 9.2
var _current_distance: float = 9.2

var _is_orbiting: bool = false
var _is_panning: bool = false
var _last_reported_distance: float = -1.0
var _sensitivity_mult: float = 1.0
var _speed_mult: float = 1.0


func apply_settings(sensitivity_mult: float, speed_mult: float) -> void:
	_sensitivity_mult = clampf(sensitivity_mult, 0.5, 2.0)
	_speed_mult = clampf(speed_mult, 0.5, 2.0)


func _ready() -> void:
	camera = Camera3D.new()
	camera.name = "MainCamera3D"
	camera.fov = 48.0
	camera.near = 0.08
	camera.far = 450.0
	add_child(camera)
	camera.make_current()
	_apply_transform()


func _process(delta: float) -> void:
	_handle_keyboard_pan(delta)

	# Bildratenunabhaengige exponentielle Daempfung fuer ruhige, hochwertige Kamerafuehrung (Aufgabe I)
	var t := 1.0 - exp(-SMOOTH_SPEED * _speed_mult * delta)
	_current_pivot = _current_pivot.lerp(_target_pivot, t)
	_current_yaw = lerpf(_current_yaw, _target_yaw, t)
	_current_pitch = lerpf(_current_pitch, _target_pitch, t)
	_current_distance = lerpf(_current_distance, _target_distance, t)

	_apply_transform()

	if absf(_current_distance - _last_reported_distance) > 0.05:
		_last_reported_distance = _current_distance
		distance_changed.emit(_current_distance)


func _handle_keyboard_pan(delta: float) -> void:
	var move_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move_dir.y += 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move_dir.y -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move_dir.x += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move_dir.x -= 1.0

	if move_dir != Vector2.ZERO:
		move_dir = move_dir.normalized()
		var cam_basis := camera.global_transform.basis
		var right := cam_basis.x
		var forward := -cam_basis.z
		forward.y = 0.0
		if forward.length_squared() < 0.001:
			forward = Vector3.FORWARD
		forward = forward.normalized()
		right.y = 0.0
		right = right.normalized()
		var boost := 2.6 if Input.is_key_pressed(KEY_SHIFT) else 1.0
		var speed := KEYBOARD_PAN_SPEED * _speed_mult * boost * (_current_distance / 10.0)
		_target_pivot += (right * move_dir.x + forward * move_dir.y) * speed * delta

	if Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_EQUAL):
		_target_distance = clampf(_target_distance * (1.0 - 0.9 * delta), MIN_DISTANCE, MAX_DISTANCE)
	if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_MINUS):
		_target_distance = clampf(_target_distance * (1.0 + 0.9 * delta), MIN_DISTANCE, MAX_DISTANCE)


func handle_world_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_is_orbiting = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_is_panning = mb.pressed
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_target_distance = clampf(_target_distance * (1.0 - ZOOM_FACTOR), MIN_DISTANCE, MAX_DISTANCE)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_target_distance = clampf(_target_distance * (1.0 + ZOOM_FACTOR), MIN_DISTANCE, MAX_DISTANCE)
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event
		if _is_orbiting:
			_target_yaw -= mm.relative.x * ORBIT_SENSITIVITY * _sensitivity_mult
			_target_pitch = clampf(_target_pitch - mm.relative.y * ORBIT_SENSITIVITY * _sensitivity_mult, MIN_PITCH_RAD, MAX_PITCH_RAD)
		elif _is_panning:
			var cam_basis := camera.global_transform.basis
			var pan_scale := _current_distance * PAN_SENSITIVITY * _sensitivity_mult
			_target_pivot -= cam_basis.x * mm.relative.x * pan_scale
			_target_pivot += cam_basis.y * mm.relative.y * pan_scale


func focus_on_position(world_pos: Vector3, desired_distance: float = -1.0) -> void:
	_target_pivot = world_pos
	if desired_distance > 0.0:
		_target_distance = clampf(desired_distance, MIN_DISTANCE, MAX_DISTANCE)


func apply_perspective_preset(perspective: String) -> void:
	if perspective == "living_universe":
		_target_distance = clampf(21.5, MIN_DISTANCE, MAX_DISTANCE)
		_target_pitch = -0.52
	else:
		_target_distance = clampf(9.2, MIN_DISTANCE, MAX_DISTANCE)
		_target_pitch = -0.34


func get_distance() -> float:
	return _current_distance


func _apply_transform() -> void:
	var cos_p := cos(_current_pitch)
	var offset := Vector3(
		sin(_current_yaw) * cos_p,
		-sin(_current_pitch),
		cos(_current_yaw) * cos_p
	) * _current_distance
	camera.global_position = _current_pivot + offset
	camera.look_at(_current_pivot, Vector3.UP)
