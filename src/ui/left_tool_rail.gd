class_name LeftToolRail
extends Control

## Linke vertikale Werkzeugleiste mit Hover-Verhalten gemaess PLAYER_INTERFACE_CONCEPT.md (21.1)
## und UI-Reference.png (Auswahlwerkzeug + die 7 Activity-Symbole).
## P1.3: Dynamisch synchronisiert mit ActivityProgressionSystem.

signal activity_selected(activity_id: String)

const RAIL_ITEMS := [
	{"id": "select", "symbol": "➤", "key": "TOOL_SELECT"},
	{"id": "observe", "symbol": "◉", "key": "ACTIVITY_OBSERVE"},
	{"id": "investigate", "symbol": "⌕", "key": "ACTIVITY_INVESTIGATE"},
	{"id": "experiment", "symbol": "△", "key": "ACTIVITY_EXPERIMENT"},
	{"id": "influence", "symbol": "∿", "key": "ACTIVITY_INFLUENCE"},
	{"id": "shape", "symbol": "❖", "key": "ACTIVITY_SHAPE"},
	{"id": "sustain", "symbol": "⛨", "key": "ACTIVITY_SUSTAIN"},
	{"id": "expand", "symbol": "⛶", "key": "ACTIVITY_EXPAND"},
]

var _loc: LocalizationService
var _panel: PanelContainer
var _buttons: Dictionary = {}
var _active_id: String = "observe"
var _unlocked_ids: Array[String] = ["select", "observe", "investigate"]
var _is_hovered: bool = false
var _collapse_timer: float = 0.0


func setup(loc: LocalizationService) -> void:
	_loc = loc
	custom_minimum_size = Vector2(58, 360)
	mouse_filter = Control.MOUSE_FILTER_PASS

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_SUBTLE, UiThemeFactory.BG_PANEL))
	_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_entered.connect(_on_mouse_entered)
	_panel.mouse_exited.connect(_on_mouse_exited)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	for item in RAIL_ITEMS:
		var btn := Button.new()
		btn.text = String(item["symbol"])
		btn.custom_minimum_size = Vector2(36, 36)
		var item_id := String(item["id"])
		btn.pressed.connect(func() -> void: activity_selected.emit(item_id))
		btn.mouse_entered.connect(_on_mouse_entered)
		btn.mouse_exited.connect(_on_mouse_exited)
		vbox.add_child(btn)
		_buttons[item_id] = btn

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

	_panel.modulate.a = 0.42
	set_active_activity(_active_id)
	refresh_texts()


func sync_unlocked_activities(state: UniverseState) -> void:
	_unlocked_ids = ["select"]
	for item in RAIL_ITEMS:
		var id := String(item["id"])
		if id == "select":
			continue
		if ActivityProgressionSystem.is_activity_unlocked(state, id):
			_unlocked_ids.append(id)
	set_active_activity(_active_id)
	refresh_texts()


func _on_mouse_entered() -> void:
	_is_hovered = true
	_collapse_timer = 0.0


func _on_mouse_exited() -> void:
	_is_hovered = false
	_collapse_timer = 0.35


func _process(delta: float) -> void:
	var target_alpha := 0.96 if _is_hovered else 0.42
	if not _is_hovered and _collapse_timer > 0.0:
		_collapse_timer -= delta
		target_alpha = 0.96
	_panel.modulate.a = lerpf(_panel.modulate.a, target_alpha, clampf(delta * 10.0, 0.0, 1.0))


func set_active_activity(activity_id: String) -> void:
	_active_id = activity_id
	for item in RAIL_ITEMS:
		var id := String(item["id"])
		if not _buttons.has(id):
			continue
		var btn: Button = _buttons[id]
		var is_enabled := _unlocked_ids.has(id)
		UiThemeFactory.style_button(btn, id == _active_id and is_enabled, 6)
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if is_enabled else Color(0.75, 0.78, 0.92, 0.62)


func refresh_texts() -> void:
	if _loc == null:
		return
	for item in RAIL_ITEMS:
		var id := String(item["id"])
		if not _buttons.has(id):
			continue
		var btn: Button = _buttons[id]
		var label := _loc.tr_key(String(item["key"]))
		var spec := ActivityBar.get_activity_spec(id)
		if not spec.is_empty():
			btn.tooltip_text = "%s – %s" % [label, _loc.tr_key(String(spec["desc_key"]))]
		else:
			btn.tooltip_text = label
