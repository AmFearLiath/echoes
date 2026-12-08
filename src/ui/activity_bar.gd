class_name ActivityBar
extends PanelContainer

## Verbindliche untere Activity Bar mit exakt den sieben festgelegten Activity-Bereichen
## in Benennung, Reihenfolge und Funktion gemaess UI-Reference.png und PLAYER_CAPABILITIES.md.
## Auch kuenftige Bereiche bleiben anklickbar und erklaeren ihre Rolle im Universum (P1.1).

signal activity_selected(activity_id: String)

const ACTIVITIES := [
	{"id": "observe", "icon": "◉", "key": "ACTIVITY_OBSERVE", "desc_key": "ACT_DESC_OBSERVE", "hint_key": "ACT_HINT_OBSERVE", "enabled": true},
	{"id": "investigate", "icon": "⌕", "key": "ACTIVITY_INVESTIGATE", "desc_key": "ACT_DESC_INVESTIGATE", "hint_key": "ACT_HINT_INVESTIGATE", "enabled": true},
	{"id": "experiment", "icon": "⚗", "key": "ACTIVITY_EXPERIMENT", "desc_key": "ACT_DESC_EXPERIMENT", "hint_key": "ACT_HINT_EXPERIMENT", "enabled": false},
	{"id": "influence", "icon": "∿", "key": "ACTIVITY_INFLUENCE", "desc_key": "ACT_DESC_INFLUENCE", "hint_key": "ACT_HINT_INFLUENCE", "enabled": true},
	{"id": "shape", "icon": "❖", "key": "ACTIVITY_SHAPE", "desc_key": "ACT_DESC_SHAPE", "hint_key": "ACT_HINT_SHAPE", "enabled": false},
	{"id": "sustain", "icon": "⛨", "key": "ACTIVITY_SUSTAIN", "desc_key": "ACT_DESC_SUSTAIN", "hint_key": "ACT_HINT_SUSTAIN", "enabled": false},
	{"id": "expand", "icon": "⛶", "key": "ACTIVITY_EXPAND", "desc_key": "ACT_DESC_EXPAND", "hint_key": "ACT_HINT_EXPAND", "enabled": false},
]

var _loc: LocalizationService
var _buttons: Dictionary = {}
var _active_activity: String = "observe"


static func get_activity_spec(activity_id: String) -> Dictionary:
	for act in ACTIVITIES:
		if String(act["id"]) == activity_id:
			return act
	return {}


static func is_activity_enabled(activity_id: String) -> bool:
	var spec := get_activity_spec(activity_id)
	return bool(spec.get("enabled", false))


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
		# Alle 7 Bereiche bleiben interaktiv, damit der Spieler auch kuenftige Bereiche verstehen kann.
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
		var is_enabled := bool(act["enabled"])
		UiThemeFactory.style_button(btn, act_id == _active_activity and is_enabled, 7)
		if not is_enabled:
			btn.modulate = Color(0.76, 0.78, 0.92, 0.68)
		else:
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0)


func refresh_texts() -> void:
	for act in ACTIVITIES:
		var act_id := String(act["id"])
		var btn: Button = _buttons[act_id]
		var label := _loc.tr_key(String(act["key"]))
		var desc := _loc.tr_key(String(act["desc_key"]))
		if not bool(act["enabled"]):
			btn.text = "%s ◇\n%s" % [String(act["icon"]), label]
			btn.tooltip_text = "%s – %s" % [label, desc]
		else:
			btn.text = "%s\n%s" % [String(act["icon"]), label]
			btn.tooltip_text = "%s – %s" % [label, desc]


func get_activity_ids() -> Array[String]:
	var ids: Array[String] = []
	for act in ACTIVITIES:
		ids.append(String(act["id"]))
	return ids
