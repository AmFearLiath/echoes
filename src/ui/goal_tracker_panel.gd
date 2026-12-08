class_name GoalTrackerPanel
extends PanelContainer

## Kompakte Zielanzeige oben links ("Aktuelles Ziel") gemaess der neuen Referenzgrafik.
## Zeigt ausschliesslich reale Spielziele, Einzelschritte und Fortschritt aus GoalSystem.

signal goals_view_requested()

var _loc: LocalizationService
var _header_lbl: Label
var _title_lbl: Label
var _badge_icon: CosmicIcon
var _steps_box: VBoxContainer
var _reward_lbl: Label
var _last_signature: String = ""


func setup(loc: LocalizationService) -> void:
	_loc = loc
	add_theme_stylebox_override(
		"panel",
		UiThemeFactory.create_glass_card_style(14, Color(0.46, 0.56, 0.96, 0.65), Color(0.040, 0.048, 0.135, 0.80))
	)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Kopfzeile: Stern + "Aktuelles Ziel" / Titel + Kristall-Emblem rechts
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top)

	var star_icon := CosmicIcon.new("journey_star", Vector2(20, 20), UiThemeFactory.TEXT_GOLD)
	top.add_child(star_icon)

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 1)
	title_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(title_v)

	_header_lbl = Label.new()
	_header_lbl.add_theme_font_size_override("font_size", 11)
	_header_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_GOLD)
	title_v.add_child(_header_lbl)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	title_v.add_child(_title_lbl)

	_badge_icon = CosmicIcon.new("crystal", Vector2(32, 32), Color(0.68, 0.78, 1.0, 1.0))
	top.add_child(_badge_icon)

	_steps_box = VBoxContainer.new()
	_steps_box.add_theme_constant_override("separation", 5)
	_steps_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_steps_box)

	_reward_lbl = Label.new()
	_reward_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_reward_lbl.add_theme_font_size_override("font_size", 10)
	_reward_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	root.add_child(_reward_lbl)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			goals_view_requested.emit()


func update_from_state(state: UniverseState, force: bool = false) -> void:
	if _loc == null or state == null:
		return
	var goal := GoalSystem.get_active_goal(state)
	if goal.is_empty():
		visible = false
		return

	var sig := "%s|%s|%d" % [_loc.get_locale(), String(goal["id"]), int(goal["done_count"])]
	for st in goal["steps"]:
		sig += "|%d" % (1 if bool(st["done"]) else 0)
	if not force and sig == _last_signature:
		return
	_last_signature = sig

	_header_lbl.text = _loc.tr_key("GOAL_CARD_HEADER")
	_title_lbl.text = _loc.tr_key(String(goal["title_key"]))

	var icon_type := String(goal.get("icon", "crystal"))
	var icon_map := {
		"crystal": "crystal",
		"link": "link_nodes",
		"balance": "stabilizer_shield",
		"expand": "spiral_expand",
		"symphony": "spark_energy",
	}
	_badge_icon.set_icon(String(icon_map.get(icon_type, "crystal")), Color(0.72, 0.80, 1.0, 1.0))

	for c in _steps_box.get_children():
		c.queue_free()

	for st in goal["steps"]:
		var done := bool(st["done"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_steps_box.add_child(row)

		var ic := CosmicIcon.new("check_circle" if done else "empty_circle", Vector2(15, 15), UiThemeFactory.TEXT_TEAL if done else UiThemeFactory.TEXT_SECONDARY)
		ic.draw_glow = done
		row.add_child(ic)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.text = _loc.tr_key(String(st["label_key"]))
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_TEAL if done else UiThemeFactory.TEXT_PRIMARY)
		row.add_child(lbl)

	_reward_lbl.text = "%s %s" % [_loc.tr_key("GOAL_REWARD_PREFIX"), _loc.tr_key(String(goal["reward_key"]))]


func get_displayed_goal_title() -> String:
	return _title_lbl.text if _title_lbl != null else ""
