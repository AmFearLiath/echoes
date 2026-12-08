class_name ActivityBar
extends PanelContainer

## Verbindliche untere Hauptnavigation mit exakt den sieben Aktivitaetsbereichen
## in Benennung, Reihenfolge und Funktion gemaess Referenzgrafik & PLAYER_CAPABILITIES.md.
## Verwendet gestochen scharfe prozedurale Vektor-Icons (CosmicIcon) ohne System-Emojis.

signal activity_selected(activity_id: String)

const ACTIVITIES := [
	{"id": "observe", "icon": "eye_observe", "key": "ACTIVITY_OBSERVE", "desc_key": "ACT_DESC_OBSERVE", "hint_key": "ACT_HINT_OBSERVE", "unlock_key": "ACT_UNLOCK_START"},
	{"id": "investigate", "icon": "magnifier_investigate", "key": "ACTIVITY_INVESTIGATE", "desc_key": "ACT_DESC_INVESTIGATE", "hint_key": "ACT_HINT_INVESTIGATE", "unlock_key": "ACT_UNLOCK_START"},
	{"id": "experiment", "icon": "flask_experiment", "key": "ACTIVITY_EXPERIMENT", "desc_key": "ACT_DESC_EXPERIMENT", "hint_key": "ACT_HINT_EXPERIMENT", "unlock_key": "ACT_UNLOCK_EXPERIMENT"},
	{"id": "influence", "icon": "wave_influence", "key": "ACTIVITY_INFLUENCE", "desc_key": "ACT_DESC_INFLUENCE", "hint_key": "ACT_HINT_INFLUENCE", "unlock_key": "ACT_UNLOCK_INFLUENCE"},
	{"id": "shape", "icon": "constellation_shape", "key": "ACTIVITY_SHAPE", "desc_key": "ACT_DESC_SHAPE", "hint_key": "ACT_HINT_SHAPE", "unlock_key": "ACT_UNLOCK_SHAPE"},
	{"id": "sustain", "icon": "shield_sustain", "key": "ACTIVITY_SUSTAIN", "desc_key": "ACT_DESC_SUSTAIN", "hint_key": "ACT_HINT_SUSTAIN", "unlock_key": "ACT_UNLOCK_SUSTAIN"},
	{"id": "expand", "icon": "spiral_expand", "key": "ACTIVITY_EXPAND", "desc_key": "ACT_DESC_EXPAND", "hint_key": "ACT_HINT_EXPAND", "unlock_key": "ACT_UNLOCK_EXPAND"},
]

var _loc: LocalizationService
var _buttons: Dictionary = {}
var _icons: Dictionary = {}
var _labels: Dictionary = {}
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
	var bar_sb := UiThemeFactory.create_panel_style(16, Color(0.32, 0.44, 0.78, 0.45), Color(0.028, 0.036, 0.105, 0.86), true)
	bar_sb.content_margin_left = 8
	bar_sb.content_margin_right = 8
	bar_sb.content_margin_top = 4
	bar_sb.content_margin_bottom = 4
	add_theme_stylebox_override("panel", bar_sb)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 4)
	add_child(hbox)

	for act in ACTIVITIES:
		var act_id := String(act["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(108, 54)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.pressed.connect(func() -> void: activity_selected.emit(act_id))
		hbox.add_child(btn)

		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 3)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(v)

		var c := CenterContainer.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(c)

		var ic := CosmicIcon.new(String(act["icon"]), Vector2(20, 20), UiThemeFactory.TEXT_SECONDARY)
		ic.stroke_width = 1.65
		c.add_child(ic)

		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(lbl)

		_buttons[act_id] = btn
		_icons[act_id] = ic
		_labels[act_id] = lbl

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
		var ic: CosmicIcon = _icons[act_id]
		var lbl: Label = _labels[act_id]
		var is_enabled := _unlocked_ids.has(act_id)
		var is_selected := (act_id == _active_activity and is_enabled)

		if is_selected:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.09, 0.22, 0.44, 0.88)
			sb.border_color = UiThemeFactory.BORDER_ACTIVE
			sb.set_border_width_all(1)
			sb.border_width_bottom = 3
			sb.set_corner_radius_all(10)
			sb.shadow_color = Color(0.32, 0.80, 1.0, 0.40)
			sb.shadow_size = 10
			btn.add_theme_stylebox_override("normal", sb)
			btn.add_theme_stylebox_override("hover", sb)
			btn.add_theme_stylebox_override("pressed", sb)
			btn.add_theme_stylebox_override("focus", sb)
			ic.set_icon(String(act["icon"]), UiThemeFactory.TEXT_PRIMARY)
			ic.draw_glow = true
			lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		else:
			var flat := StyleBoxEmpty.new()
			var hov := UiThemeFactory.create_button_style(Color(0.08, 0.12, 0.28, 0.72), UiThemeFactory.BORDER_SUBTLE, 10, false)
			btn.add_theme_stylebox_override("normal", flat)
			btn.add_theme_stylebox_override("hover", hov)
			btn.add_theme_stylebox_override("pressed", hov)
			btn.add_theme_stylebox_override("focus", flat)
			if is_enabled:
				ic.set_icon(String(act["icon"]), UiThemeFactory.TEXT_SECONDARY)
				ic.draw_glow = false
				lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
			else:
				ic.set_icon(String(act["icon"]), Color(0.42, 0.48, 0.64, 0.55))
				ic.draw_glow = false
				lbl.add_theme_color_override("font_color", Color(0.44, 0.50, 0.66, 0.62))
		btn.focus_mode = Control.FOCUS_NONE


func refresh_texts() -> void:
	if _loc == null:
		return
	for act in ACTIVITIES:
		var act_id := String(act["id"])
		if not _buttons.has(act_id):
			continue
		var btn: Button = _buttons[act_id]
		var lbl: Label = _labels[act_id]
		var label_txt := _loc.tr_key(String(act["key"]))
		var desc := _loc.tr_key(String(act["desc_key"]))
		var is_enabled := _unlocked_ids.has(act_id)
		lbl.text = label_txt if is_enabled else (label_txt + " ·")
		if not is_enabled:
			var req := _loc.tr_key(String(act["unlock_key"]))
			btn.tooltip_text = "%s – %s\n%s" % [label_txt, desc, req]
		else:
			btn.tooltip_text = "%s – %s" % [label_txt, desc]


func get_activity_ids() -> Array[String]:
	var ids: Array[String] = []
	for act in ACTIVITIES:
		ids.append(String(act["id"]))
	return ids
