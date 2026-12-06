class_name ActivityBar
extends PanelContainer

## Verbindliche untere Activity Bar mit exakt den sieben festgelegten Activity-Bereichen
## in Benennung, Reihenfolge und Funktion gemaess UI-Reference.png und PLAYER_CAPABILITIES.md.

signal activity_selected(activity_id: String)

const ACTIVITIES := [
	{"id": "observe", "icon": "◉", "key": "ACTIVITY_OBSERVE", "enabled": true},
	{"id": "investigate", "icon": "⌕", "key": "ACTIVITY_INVESTIGATE", "enabled": true},
	{"id": "experiment", "icon": "⚗", "key": "ACTIVITY_EXPERIMENT", "enabled": false},
	{"id": "influence", "icon": "∿", "key": "ACTIVITY_INFLUENCE", "enabled": false},
	{"id": "shape", "icon": "❖", "key": "ACTIVITY_SHAPE", "enabled": false},
	{"id": "sustain", "icon": "⛨", "key": "ACTIVITY_SUSTAIN", "enabled": false},
	{"id": "expand", "icon": "⛶", "key": "ACTIVITY_EXPAND", "enabled": false},
]

var _loc: LocalizationService
var _buttons: Dictionary = {}
var _active_activity: String = "observe"


func setup(loc: LocalizationService) -> void:
	_loc = loc
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_SUBTLE, Color(0.035, 0.048, 0.115, 0.88)))

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	add_child(hbox)

	for act in ACTIVITIES:
		var act_id := String(act["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(138, 56)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.disabled = not bool(act["enabled"])
		btn.pressed.connect(func() -> void: activity_selected.emit(act_id))
		hbox.add_child(btn)
		_buttons[act_id] = btn

	set_active_activity(_active_activity)
	refresh_texts()


func set_active_activity(activity_id: String) -> void:
	_active_activity = activity_id
	for act in ACTIVITIES:
		var act_id := String(act["id"])
		var btn: Button = _buttons[act_id]
		UiThemeFactory.style_button(btn, act_id == _active_activity, 7)


func refresh_texts() -> void:
	for act in ACTIVITIES:
		var act_id := String(act["id"])
		var btn: Button = _buttons[act_id]
		var label := _loc.tr_key(String(act["key"]))
		btn.text = "%s\n%s" % [String(act["icon"]), label]
		if not bool(act["enabled"]):
			btn.tooltip_text = _loc.tr_key("ACTIVITY_UNAVAILABLE_HINT")
		else:
			btn.tooltip_text = label


func get_activity_ids() -> Array[String]:
	var ids: Array[String] = []
	for act in ACTIVITIES:
		ids.append(String(act["id"]))
	return ids
