class_name HudController
extends CanvasLayer

## Koordiniert alle UI-Komponenten (Screen A <-> B <-> C) streng getrennt von Simulationslogik.

signal perspective_requested(perspective: String)
signal pause_toggle_requested()
signal time_scale_requested(scale_value: float)
signal save_requested()
signal load_requested()
signal overlays_toggled(enabled: bool)
signal investigate_requested(instance_id: String)
signal frequency_tune_requested(instance_id: String, target_frequency_hz: float)
signal focus_target_requested(instance_id: String)
signal focus_panel_closed()
signal language_toggled()

var _loc: LocalizationService
var _engine: SimulationEngine

var _root_control: Control
var top_bar: TopBar
var left_rail: LeftToolRail
var focus_panel: FocusPanel
var activity_bar: ActivityBar
var status_strip: StatusStrip

var _scale_label: Label
var _hint_label: Label
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

var _chronicle_panel: PanelContainer
var _chronicle_box: VBoxContainer
var _chronicle_title: Label

var _camera_distance: float = 9.2


func setup(loc: LocalizationService, engine: SimulationEngine) -> void:
	_loc = loc
	_engine = engine
	layer = 10

	_root_control = Control.new()
	_root_control.name = "HudRoot"
	_root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.theme = UiThemeFactory.create_theme()
	add_child(_root_control)

	# 1. Obere Leiste
	top_bar = TopBar.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 52
	top_bar.setup(_loc)
	top_bar.perspective_selected.connect(func(p: String) -> void: perspective_requested.emit(p))
	top_bar.pause_toggled.connect(func() -> void: pause_toggle_requested.emit())
	top_bar.time_scale_changed.connect(func(s: float) -> void: time_scale_requested.emit(s))
	top_bar.save_requested.connect(func() -> void: save_requested.emit())
	top_bar.load_requested.connect(func() -> void: load_requested.emit())
	top_bar.overlays_toggled.connect(func(e: bool) -> void: overlays_toggled.emit(e))
	top_bar.chronicle_toggled.connect(_toggle_chronicle)
	top_bar.language_toggled.connect(func() -> void: language_toggled.emit())
	_root_control.add_child(top_bar)

	# 2. Linke Hover-Toolbar
	left_rail = LeftToolRail.new()
	left_rail.anchor_left = 0.0
	left_rail.anchor_top = 0.5
	left_rail.anchor_right = 0.0
	left_rail.anchor_bottom = 0.5
	left_rail.offset_left = 14
	left_rail.offset_right = 72
	left_rail.offset_top = -185
	left_rail.offset_bottom = 175
	left_rail.setup(_loc)
	left_rail.activity_selected.connect(_on_activity_selected)
	_root_control.add_child(left_rail)

	# 3. Rechtes Focus Panel (Screen B / Screen C)
	focus_panel = FocusPanel.new()
	focus_panel.anchor_left = 1.0
	focus_panel.anchor_top = 0.0
	focus_panel.anchor_right = 1.0
	focus_panel.anchor_bottom = 1.0
	focus_panel.offset_left = -366
	focus_panel.offset_right = -16
	focus_panel.offset_top = 68
	focus_panel.offset_bottom = -132
	focus_panel.setup(_loc, _engine)
	focus_panel.close_requested.connect(func() -> void:
		focus_panel.close_panel()
		focus_panel_closed.emit()
	)
	focus_panel.investigate_requested.connect(func(id: String) -> void: investigate_requested.emit(id))
	focus_panel.frequency_tune_requested.connect(func(id: String, hz: float) -> void: frequency_tune_requested.emit(id, hz))
	focus_panel.relationship_target_clicked.connect(func(id: String) -> void: focus_target_requested.emit(id))
	_root_control.add_child(focus_panel)

	# 4. Optionale Chronik-Ansicht (Simulationsprotokoll)
	_chronicle_panel = PanelContainer.new()
	_chronicle_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_SUBTLE, UiThemeFactory.BG_PANEL_ALT))
	_chronicle_panel.anchor_left = 0.0
	_chronicle_panel.anchor_top = 0.0
	_chronicle_panel.offset_left = 88
	_chronicle_panel.offset_top = 68
	_chronicle_panel.offset_right = 430
	_chronicle_panel.offset_bottom = 330
	_chronicle_panel.visible = false
	_root_control.add_child(_chronicle_panel)

	var chron_v := VBoxContainer.new()
	chron_v.add_theme_constant_override("separation", 6)
	_chronicle_panel.add_child(chron_v)

	_chronicle_title = Label.new()
	_chronicle_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	chron_v.add_child(_chronicle_title)

	var chron_scroll := ScrollContainer.new()
	chron_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chron_v.add_child(chron_scroll)

	_chronicle_box = VBoxContainer.new()
	_chronicle_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chronicle_box.add_theme_constant_override("separation", 4)
	chron_scroll.add_child(_chronicle_box)

	# 5. Untere Statusleiste (ganz unten)
	status_strip = StatusStrip.new()
	status_strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	status_strip.offset_top = -34
	status_strip.setup(_loc)
	_root_control.add_child(status_strip)

	# 6. Untere Activity Bar (7 feste Bereiche direkt ueber der Statusleiste)
	activity_bar = ActivityBar.new()
	activity_bar.anchor_left = 0.5
	activity_bar.anchor_right = 0.5
	activity_bar.anchor_top = 1.0
	activity_bar.anchor_bottom = 1.0
	activity_bar.offset_left = -520
	activity_bar.offset_right = 520
	activity_bar.offset_top = -114
	activity_bar.offset_bottom = -42
	activity_bar.setup(_loc)
	activity_bar.activity_selected.connect(_on_activity_selected)
	_root_control.add_child(activity_bar)

	# 7. Massstab-Anzeige unten links (wie in UI-Reference.png)
	var scale_box := VBoxContainer.new()
	scale_box.anchor_left = 0.0
	scale_box.anchor_top = 1.0
	scale_box.offset_left = 20
	scale_box.offset_top = -104
	scale_box.offset_right = 210
	scale_box.offset_bottom = -54
	scale_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(scale_box)

	_scale_label = Label.new()
	_scale_label.add_theme_font_size_override("font_size", 11)
	_scale_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	scale_box.add_child(_scale_label)

	var scale_line := ColorRect.new()
	scale_line.custom_minimum_size = Vector2(118, 2)
	scale_line.color = UiThemeFactory.BORDER_SUBTLE
	scale_box.add_child(scale_line)

	_hint_label = Label.new()
	_hint_label.anchor_left = 0.5
	_hint_label.anchor_right = 0.5
	_hint_label.anchor_top = 1.0
	_hint_label.anchor_bottom = 1.0
	_hint_label.offset_left = -360
	_hint_label.offset_right = 360
	_hint_label.offset_top = -136
	_hint_label.offset_bottom = -118
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.add_theme_font_size_override("font_size", 11)
	_hint_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_hint_label)

	# 8. Situative Toast-Meldung oben mittig
	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_ACTIVE, UiThemeFactory.BG_PANEL_ALT))
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 0.0
	_toast_panel.offset_left = -220
	_toast_panel.offset_right = 220
	_toast_panel.offset_top = 64
	_toast_panel.offset_bottom = 100
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	_toast_panel.add_child(_toast_label)

	refresh_all_texts()
	update_camera_scale(_camera_distance)


func _on_activity_selected(activity_id: String) -> void:
	if activity_id == "select" or activity_id == "observe":
		activity_bar.set_active_activity("observe")
		left_rail.set_active_activity(activity_id)
		focus_panel.set_inspection_expanded(false)
		focus_panel.set_influence_open(false)
	elif activity_id == "investigate":
		activity_bar.set_active_activity("investigate")
		left_rail.set_active_activity("investigate")
		if _engine.state.selected_instance_id != "":
			focus_panel.show_instance(_engine.state.selected_instance_id)
			focus_panel.set_inspection_expanded(true)
	elif activity_id == "influence":
		activity_bar.set_active_activity("influence")
		left_rail.set_active_activity("influence")
		if _engine.state.selected_instance_id != "":
			focus_panel.show_instance(_engine.state.selected_instance_id)
			focus_panel.set_influence_open(true)


func _toggle_chronicle() -> void:
	_chronicle_panel.visible = not _chronicle_panel.visible
	if _chronicle_panel.visible:
		_refresh_chronicle()


func _refresh_chronicle() -> void:
	_chronicle_title.text = "☰  " + _loc.tr_key("UTIL_ARCHIVE")
	for c in _chronicle_box.get_children():
		c.queue_free()
	var events := _engine.state.get_history_for("", 18)
	for ev in events:
		var lbl := Label.new()
		lbl.text = "[%s s] %s – %s" % [
			_loc.format_decimal(float(ev.get("sim_time", 0.0)), 1),
			String(ev.get("instance_id", "")),
			_loc.tr_key(String(ev.get("summary_key", ""))),
		]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		_chronicle_box.add_child(lbl)


func show_toast(message: String, duration: float = 2.8) -> void:
	_toast_label.text = message
	_toast_panel.visible = true
	_toast_timer = duration


func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			_toast_panel.visible = false


func is_pointer_over_ui() -> bool:
	var vp := get_viewport()
	if vp == null:
		return false
	var hovered := vp.gui_get_hovered_control()
	return hovered != null


func update_camera_scale(distance: float) -> void:
	_camera_distance = distance
	var km_value := int(round(distance * 10800.0))
	_scale_label.text = _loc.tr_key("SCALE_LABEL", [_loc.format_integer(km_value)])


func sync_from_engine() -> void:
	top_bar.update_state(
		_engine.state.active_perspective,
		_engine.state.is_paused,
		_engine.state.time_scale,
		_engine.state.sim_time
	)
	status_strip.update_metrics(_engine.get_summary_metrics())
	if focus_panel.visible:
		focus_panel.refresh_content()
	if _chronicle_panel.visible:
		_refresh_chronicle()


func refresh_all_texts() -> void:
	top_bar.refresh_texts()
	left_rail.refresh_texts()
	activity_bar.refresh_texts()
	status_strip.refresh_texts()
	focus_panel.refresh_texts()
	_hint_label.text = _loc.tr_key("HINT_CONTROLS")
	update_camera_scale(_camera_distance)
	if _chronicle_panel.visible:
		_refresh_chronicle()
