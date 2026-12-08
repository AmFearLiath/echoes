class_name ActivityBar
extends PanelContainer

## Verbindliche untere Activity Bar mit exakt den sieben festgelegten Activity-Bereichen
## in Benennung, Reihenfolge und Funktion gemaess UI-Reference.png und PLAYER_CAPABILITIES.md.
## P1.3: Freischaltzustaende werden dynamisch aus ActivityProgressionSystem synchronisiert.

signal activity_selected(activity_id: String)

const ACTIVITIES := [
	{"id": "observe", "icon": "◉", "key": "ACTIVITY_OBSERVE", "desc_key": "ACT_DESC_OBSERVE", "hint_key": "ACT_HINT_OBSERVE", "unlock_key": "ACT_UNLOCK_START"},
	{"id": "investigate", "icon": "⌕", "key": "ACTIVITY_INVESTIGATE", "desc_key": "ACT_DESC_INVESTIGATE", "hint_key": "ACT_HINT_INVESTIGATE", "unlock_key": "ACT_UNLOCK_START"},
	{"id": "experiment", "icon": "△", "key": "ACTIVITY_EXPERIMENT", "desc_key": "ACT_DESC_EXPERIMENT", "hint_key": "ACT_HINT_EXPERIMENT", "unlock_key": "ACT_UNLOCK_EXPERIMENT"},
	{"id": "influence", "icon": "∿", "key": "ACTIVITY_INFLUENCE", "desc_key": "ACT_DESC_INFLUENCE", "hint_key": "ACT_HINT_INFLUENCE", "unlock_key": "ACT_UNLOCK_INFLUENCE"},
	{"id": "shape", "icon": "❖", "key": "ACTIVITY_SHAPE", "desc_key": "ACT_DESC_SHAPE", "hint_key": "ACT_HINT_SHAPE", "unlock_key": "ACT_UNLOCK_SHAPE"},
	{"id": "sustain", "icon": "⛨", "key": "ACTIVITY_SUSTAIN", "desc_key": "ACT_DESC_SUSTAIN", "hint_key": "ACT_HINT_SUSTAIN", "unlock_key": "ACT_UNLOCK_SUSTAIN"},
	{"id": "expand", "icon": "⛶", "key": "ACTIVITY_EXPAND", "desc_key": "ACT_DESC_EXPAND", "hint_key": "ACT_HINT_EXPAND", "unlock_key": "ACT_UNLOCK_EXPAND"},
]

var _loc: LocalizationService
var _buttons: Dictionary = {}
var _active_activity: String = "observe"
var _unlocked_ids: Array[String] = ["observe", "investigate"]


static func get_activity_spec(activity_id: String) -> Dictionary:
	for act in ACTIVITIES:
		if String(act["id"]) == activity_id:
			return act
	return {}


func is_activity_unlocked(activity_id: String) -> bool:
	return _unlocked_ids.has(activity_id)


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
		btn.pressed.connect(func() -> void: activity_selected.emit(act_id))
		hbox.add_child(btn)
		_buttons[act_id] = btn

	set_active_activity(_active_activity)
	refresh_texts()


func sync_unlocked_activities(state: UniverseState) -> void:
	_unlocked_ids.clear()
	for act in ACTIVITIES:
		var act_id := String(act["id"])
		if ActivityProgressionSystem.is_activity_unlocked(state, act_id):
			_unlocked_ids.append(act_id)
	set_active_activity(_active_activity)
	refresh_texts()


func set_active_activity(activity_id: String) -> void:
	_active_activity = activity_id
	for act in ACTIVITIES:
		var act_id := String(act["id"])
		if not _buttons.has(act_id):
			continue
		var btn: Button = _buttons[act_id]
		var is_enabled := _unlocked_ids.has(act_id)
		UiThemeFactory.style_button(btn, act_id == _active_activity and is_enabled, 7)
		if not is_enabled:
			btn.modulate = Color(0.76, 0.78, 0.92, 0.65)
		else:
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0)


func refresh_texts() -> void:
	if _loc == null:
		return
	for act in ACTIVITIES:
		var act_id := String(act["id"])
		if not _buttons.has(act_id):
			continue
		var btn: Button = _buttons[act_id]
		var label := _loc.tr_key(String(act["key"]))
		var desc := _loc.tr_key(String(act["desc_key"]))
		var is_enabled := _unlocked_ids.has(act_id)
		if not is_enabled:
			var req := _loc.tr_key(String(act["unlock_key"]))
			btn.text = "%s ◇\n%s" % [String(act["icon"]), label]
			btn.tooltip_text = "%s – %s\n%s" % [label, desc, req]
		else:
			btn.text = "%s\n%s" % [String(act["icon"]), label]
			btn.tooltip_text = "%s – %s" % [label, desc]


func get_activity_ids() -> Array[String]:
	var ids: Array[String] = []
	for act in ACTIVITIES:
		ids.append(String(act["id"]))
	return ids
