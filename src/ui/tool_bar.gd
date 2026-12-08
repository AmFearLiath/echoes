class_name ToolBar
extends HBoxContainer

## Dauerhaft erreichbare Werkzeugleiste am unteren Bildschirmbereich (ueber ActivityBar)
## gemaess der neuen Referenzgrafik:
## 5 kosmische Kernwerkzeuge + 2 freischaltbare Erweiterungsplaetze mit Schloss-Symbol.

signal tool_selected(tool_id: String)
signal locked_tool_clicked(tool_id: String)

var _loc: LocalizationService
var _active_tool_id: String = "scanner"
var _buttons: Dictionary = {}
var _icons: Dictionary = {}
var _labels: Dictionary = {}
var _unlocked_ids: Array[String] = ["scanner", "impulse"]
var _tool_tiers: Dictionary = {}


func setup(loc: LocalizationService) -> void:
	_loc = loc
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 8)

	for spec in ToolSystem.TOOLS:
		var tid := String(spec["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(110, 66)
		btn.pressed.connect(func() -> void: _on_slot_pressed(tid))
		add_child(btn)

		var vbox := VBoxContainer.new()
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		vbox.add_theme_constant_override("separation", 4)
		vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(vbox)

		var center := CenterContainer.new()
		center.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(center)

		var ic := CosmicIcon.new(String(spec["icon"]), Vector2(24, 24), Color(spec["accent"]))
		ic.stroke_width = 1.7
		center.add_child(ic)

		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(lbl)

		_buttons[tid] = btn
		_icons[tid] = ic
		_labels[tid] = lbl

	refresh_texts()
	_refresh_styles()


func _on_slot_pressed(tool_id: String) -> void:
	if not _unlocked_ids.has(tool_id):
		locked_tool_clicked.emit(tool_id)
		return
	set_active_tool(tool_id)
	tool_selected.emit(tool_id)


func set_active_tool(tool_id: String) -> void:
	if not _buttons.has(tool_id):
		return
	_active_tool_id = tool_id
	_refresh_styles()


func get_active_tool() -> String:
	return _active_tool_id


func is_tool_unlocked(tool_id: String) -> bool:
	return _unlocked_ids.has(tool_id)


func sync_from_state(state: UniverseState) -> void:
	_unlocked_ids = ToolSystem.get_unlocked_tool_ids(state)
	_tool_tiers.clear()
	for spec in ToolSystem.TOOLS:
		var tid := String(spec["id"])
		_tool_tiers[tid] = ToolSystem.get_tool_tier(state, tid)
	if not _unlocked_ids.has(_active_tool_id) and not _unlocked_ids.is_empty():
		_active_tool_id = _unlocked_ids[0]
	refresh_texts()
	_refresh_styles()


func _refresh_styles() -> void:
	for spec in ToolSystem.TOOLS:
		var tid := String(spec["id"])
		if not _buttons.has(tid):
			continue
		var btn: Button = _buttons[tid]
		var ic: CosmicIcon = _icons[tid]
		var lbl: Label = _labels[tid]
		var unlocked := _unlocked_ids.has(tid)
		var is_active := unlocked and (tid == _active_tool_id)

		if not unlocked:
			var lock_bg := Color(0.036, 0.044, 0.105, 0.62)
			var lock_border := Color(0.28, 0.34, 0.56, 0.35)
			btn.add_theme_stylebox_override("normal", UiThemeFactory.create_button_style(lock_bg, lock_border, 10, false))
			btn.add_theme_stylebox_override("hover", UiThemeFactory.create_button_style(Color(0.06, 0.08, 0.18, 0.78), UiThemeFactory.BORDER_SUBTLE, 10, false))
			btn.add_theme_stylebox_override("pressed", UiThemeFactory.create_button_style(lock_bg, lock_border, 10, false))
			btn.add_theme_stylebox_override("focus", UiThemeFactory.create_button_style(lock_bg, lock_border, 10, false))
			ic.set_icon("lock_padlock", UiThemeFactory.TEXT_MUTED)
			ic.draw_glow = false
			lbl.visible = false
		elif is_active:
			var act_sb := StyleBoxFlat.new()
			act_sb.bg_color = Color(0.14, 0.14, 0.36, 0.94)
			act_sb.border_color = Color(0.76, 0.54, 1.0, 0.98)
			act_sb.set_border_width_all(2)
			act_sb.set_corner_radius_all(10)
			act_sb.shadow_color = Color(0.56, 0.42, 1.0, 0.52)
			act_sb.shadow_size = 12
			btn.add_theme_stylebox_override("normal", act_sb)
			btn.add_theme_stylebox_override("hover", act_sb)
			btn.add_theme_stylebox_override("pressed", act_sb)
			btn.add_theme_stylebox_override("focus", act_sb)
			ic.set_icon(String(spec["icon"]), UiThemeFactory.TEXT_PRIMARY)
			ic.draw_glow = true
			lbl.visible = true
			lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		else:
			var norm_bg := Color(0.048, 0.062, 0.155, 0.84)
			var norm_border := Color(0.36, 0.46, 0.78, 0.54)
			btn.add_theme_stylebox_override("normal", UiThemeFactory.create_button_style(norm_bg, norm_border, 10, false))
			btn.add_theme_stylebox_override("hover", UiThemeFactory.create_button_style(UiThemeFactory.BG_BUTTON_HOVER, UiThemeFactory.BORDER_ACTIVE, 10, true))
			btn.add_theme_stylebox_override("pressed", UiThemeFactory.create_button_style(UiThemeFactory.BG_BUTTON_ACTIVE, UiThemeFactory.BORDER_ACTIVE, 10, true))
			btn.add_theme_stylebox_override("focus", UiThemeFactory.create_button_style(norm_bg, UiThemeFactory.BORDER_ACTIVE, 10, false))
			ic.set_icon(String(spec["icon"]), Color(spec["accent"]))
			ic.draw_glow = true
			lbl.visible = true
			lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		btn.focus_mode = Control.FOCUS_NONE


func refresh_texts() -> void:
	if _loc == null:
		return
	for spec in ToolSystem.TOOLS:
		var tid := String(spec["id"])
		if not _buttons.has(tid):
			continue
		var btn: Button = _buttons[tid]
		var lbl: Label = _labels[tid]
		var t_name := _loc.tr_key(String(spec["name_key"]))
		var t_desc := _loc.tr_key(String(spec["desc_key"]))
		var unlocked := _unlocked_ids.has(tid)
		var tier := int(_tool_tiers.get(tid, 1))
		lbl.text = t_name
		if unlocked:
			var tier_str := _loc.tr_key("TOOL_TIER_TAG", [tier])
			btn.tooltip_text = "%s (%s)\n%s" % [t_name, tier_str, t_desc]
		else:
			btn.tooltip_text = "%s (%s)\n%s\n%s" % [
				t_name,
				_loc.tr_key("TOOL_LOCKED_LABEL"),
				t_desc,
				_loc.tr_key(String(spec["unlock_key"])),
			]
