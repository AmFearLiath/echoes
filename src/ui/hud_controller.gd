class_name HudController
extends CanvasLayer

## Koordiniert alle UI-Komponenten (Screen A <-> B <-> C) streng getrennt von Simulationslogik.
## P1.1: Ergaenzt subtilen ueberspringbaren Einstieg, erklaerende Activity-Info-Karte,
## Erkenntnis-Uebersicht und semantische Chronik ohne Ueberladung.

signal perspective_requested(perspective: String)
signal pause_toggle_requested()
signal time_scale_requested(scale_value: float)
signal save_requested()
signal load_requested()
signal overlays_toggled(enabled: bool)
signal audio_toggled(enabled: bool)
signal investigate_requested(instance_id: String)
signal frequency_tune_requested(instance_id: String, target_frequency_hz: float)
signal focus_target_requested(instance_id: String)
signal relationships_tab_opened(instance_id: String)
signal focus_panel_closed()
signal onboarding_dismiss_requested()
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

# P1.1: Dezenter, kontextbezogener, ueberspringbarer Einstiegshinweis
var _onboarding_panel: PanelContainer
var _onboarding_title: Label
var _onboarding_body: Label
var _btn_onboarding_skip: Button

# P1.1: Erklaerungs-Karte fuer die 7 Activity-Bereiche (insbesondere kuenftige Bereiche)
var _activity_info_panel: PanelContainer
var _activity_info_title: Label
var _activity_info_status: Label
var _activity_info_desc: Label
var _activity_info_hint: Label
var _activity_info_current_id: String = ""

# P1.1: Erkenntnis-Uebersicht (ueber Statusleiste aufrufbar)
var _insights_panel: PanelContainer
var _insights_title: Label
var _insights_subtitle: Label
var _insights_box: VBoxContainer
var _insights_signature: String = ""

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
	top_bar.audio_toggled.connect(func(e: bool) -> void: audio_toggled.emit(e))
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
	focus_panel.offset_left = -384
	focus_panel.offset_right = -16
	focus_panel.offset_top = 64
	focus_panel.offset_bottom = -124
	focus_panel.setup(_loc, _engine)
	focus_panel.close_requested.connect(func() -> void:
		focus_panel.close_panel()
		focus_panel_closed.emit()
	)
	focus_panel.investigate_requested.connect(func(id: String) -> void: investigate_requested.emit(id))
	focus_panel.frequency_tune_requested.connect(func(id: String, hz: float) -> void: frequency_tune_requested.emit(id, hz))
	focus_panel.relationship_target_clicked.connect(func(id: String) -> void: focus_target_requested.emit(id))
	focus_panel.relationships_tab_opened.connect(func(id: String) -> void: relationships_tab_opened.emit(id))
	_root_control.add_child(focus_panel)

	# 4a. Dezenter Einstiegshinweis oben links (ueberlagert niemals das zentrale Diorama)
	_build_onboarding_whisper()

	# 4b. Optionale Chronik-Ansicht (semantisch aufbereitet, ohne Roh-IDs)
	_chronicle_panel = PanelContainer.new()
	_chronicle_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_SUBTLE, UiThemeFactory.BG_PANEL_ALT))
	_chronicle_panel.anchor_left = 0.0
	_chronicle_panel.anchor_top = 0.0
	_chronicle_panel.offset_left = 88
	_chronicle_panel.offset_top = 68
	_chronicle_panel.offset_right = 450
	_chronicle_panel.offset_bottom = 350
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
	_chronicle_box.add_theme_constant_override("separation", 5)
	chron_scroll.add_child(_chronicle_box)

	# 4c. Erkenntnis-Uebersicht (unten links ueber der Statusleiste)
	_build_insights_panel()

	# 4d. Erklaerungskarte fuer die 7 Activity-Bereiche (ueber der Activity Bar)
	_build_activity_info_panel()

	# 5. Untere Statusleiste (ganz unten)
	status_strip = StatusStrip.new()
	status_strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	status_strip.offset_top = -34
	status_strip.setup(_loc)
	status_strip.insights_toggle_requested.connect(_toggle_insights_panel)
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

	# 8. Situative Toast- / Entdeckungs-Meldung oben mittig
	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_ACTIVE, UiThemeFactory.BG_PANEL_ALT))
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 0.0
	_toast_panel.offset_left = -260
	_toast_panel.offset_right = 260
	_toast_panel.offset_top = 62
	_toast_panel.offset_bottom = 100
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	_toast_panel.add_child(_toast_label)

	refresh_all_texts()
	update_camera_scale(_camera_distance)


func _build_onboarding_whisper() -> void:
	_onboarding_panel = PanelContainer.new()
	_onboarding_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_ACTIVE, Color(0.035, 0.055, 0.145, 0.88)))
	_onboarding_panel.anchor_left = 0.0
	_onboarding_panel.anchor_top = 0.0
	_onboarding_panel.offset_left = 88
	_onboarding_panel.offset_top = 64
	_onboarding_panel.offset_right = 438
	_onboarding_panel.offset_bottom = 158
	_onboarding_panel.visible = false
	_root_control.add_child(_onboarding_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_onboarding_panel.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)

	_onboarding_title = Label.new()
	_onboarding_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_onboarding_title.add_theme_font_size_override("font_size", 13)
	_onboarding_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hdr.add_child(_onboarding_title)

	_btn_onboarding_skip = Button.new()
	_btn_onboarding_skip.flat = true
	_btn_onboarding_skip.add_theme_font_size_override("font_size", 11)
	_btn_onboarding_skip.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	_btn_onboarding_skip.pressed.connect(func() -> void: onboarding_dismiss_requested.emit())
	hdr.add_child(_btn_onboarding_skip)

	_onboarding_body = Label.new()
	_onboarding_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_onboarding_body.add_theme_font_size_override("font_size", 11)
	_onboarding_body.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	v.add_child(_onboarding_body)


func _build_activity_info_panel() -> void:
	_activity_info_panel = PanelContainer.new()
	_activity_info_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_ACTIVE, Color(0.04, 0.058, 0.155, 0.94)))
	_activity_info_panel.anchor_left = 0.5
	_activity_info_panel.anchor_right = 0.5
	_activity_info_panel.anchor_top = 1.0
	_activity_info_panel.anchor_bottom = 1.0
	_activity_info_panel.offset_left = -275
	_activity_info_panel.offset_right = 275
	_activity_info_panel.offset_top = -286
	_activity_info_panel.offset_bottom = -142
	_activity_info_panel.visible = false
	_root_control.add_child(_activity_info_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_activity_info_panel.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)

	_activity_info_title = Label.new()
	_activity_info_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_activity_info_title.add_theme_font_size_override("font_size", 14)
	_activity_info_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hdr.add_child(_activity_info_title)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(26, 24)
	close_btn.pressed.connect(func() -> void: hide_activity_info())
	UiThemeFactory.style_button(close_btn, false, 5)
	hdr.add_child(close_btn)

	_activity_info_status = Label.new()
	_activity_info_status.add_theme_font_size_override("font_size", 11)
	_activity_info_status.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
	v.add_child(_activity_info_status)

	_activity_info_desc = Label.new()
	_activity_info_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_activity_info_desc.add_theme_font_size_override("font_size", 12)
	_activity_info_desc.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	v.add_child(_activity_info_desc)

	_activity_info_hint = Label.new()
	_activity_info_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_activity_info_hint.add_theme_font_size_override("font_size", 11)
	_activity_info_hint.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	v.add_child(_activity_info_hint)


func _build_insights_panel() -> void:
	_insights_panel = PanelContainer.new()
	_insights_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(12, UiThemeFactory.BORDER_ACTIVE, Color(0.032, 0.048, 0.132, 0.95)))
	_insights_panel.anchor_left = 0.0
	_insights_panel.anchor_top = 1.0
	_insights_panel.anchor_bottom = 1.0
	_insights_panel.offset_left = 88
	_insights_panel.offset_right = 492
	_insights_panel.offset_top = -476
	_insights_panel.offset_bottom = -130
	_insights_panel.visible = false
	_root_control.add_child(_insights_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_insights_panel.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)

	_insights_title = Label.new()
	_insights_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_insights_title.add_theme_font_size_override("font_size", 15)
	_insights_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	hdr.add_child(_insights_title)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(26, 24)
	close_btn.pressed.connect(func() -> void: _insights_panel.visible = false)
	UiThemeFactory.style_button(close_btn, false, 5)
	hdr.add_child(close_btn)

	_insights_subtitle = Label.new()
	_insights_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insights_subtitle.add_theme_font_size_override("font_size", 11)
	_insights_subtitle.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	v.add_child(_insights_subtitle)

	v.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)

	_insights_box = VBoxContainer.new()
	_insights_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_insights_box.add_theme_constant_override("separation", 7)
	scroll.add_child(_insights_box)


func _on_activity_selected(activity_id: String) -> void:
	if activity_id == "select" or activity_id == "observe":
		_activity_info_panel.visible = false
		activity_bar.set_active_activity("observe")
		left_rail.set_active_activity(activity_id)
		focus_panel.set_inspection_expanded(false)
		focus_panel.set_influence_open(false)
	elif activity_id == "investigate":
		_activity_info_panel.visible = false
		activity_bar.set_active_activity("investigate")
		left_rail.set_active_activity("investigate")
		if _engine.state.selected_instance_id != "":
			focus_panel.show_instance(_engine.state.selected_instance_id)
			focus_panel.set_inspection_expanded(true)
		else:
			show_toast(_loc.tr_key("ACT_SELECT_FIRST"), 2.4)
	elif activity_id == "influence":
		_activity_info_panel.visible = false
		activity_bar.set_active_activity("influence")
		left_rail.set_active_activity("influence")
		if _engine.state.selected_instance_id != "":
			focus_panel.show_instance(_engine.state.selected_instance_id)
			focus_panel.set_influence_open(true)
		else:
			show_toast(_loc.tr_key("ACT_SELECT_FIRST"), 2.4)
	else:
		# Kuenftige Activity-Bereiche erklaeren ihre Bedeutung im Universum statt tot zu wirken
		show_activity_info(activity_id)


func show_activity_info(activity_id: String) -> void:
	var spec := ActivityBar.get_activity_spec(activity_id)
	if spec.is_empty():
		return
	if _activity_info_panel.visible and _activity_info_current_id == activity_id:
		hide_activity_info()
		return
	_activity_info_current_id = activity_id
	var is_enabled := bool(spec.get("enabled", false))
	_activity_info_title.text = "%s  %s" % [String(spec["icon"]), _loc.tr_key(String(spec["key"]))]
	_activity_info_status.text = _loc.tr_key("ACT_STATUS_ACTIVE" if is_enabled else "ACT_STATUS_FUTURE")
	_activity_info_status.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN if is_enabled else UiThemeFactory.TEXT_VIOLET)
	_activity_info_desc.text = _loc.tr_key(String(spec["desc_key"]))
	_activity_info_hint.text = _loc.tr_key(String(spec["hint_key"]))
	_activity_info_panel.visible = true
	if _hint_label != null:
		_hint_label.visible = false


func hide_activity_info() -> void:
	_activity_info_panel.visible = false
	if _hint_label != null:
		_hint_label.visible = true


func _toggle_insights_panel() -> void:
	set_insights_panel_visible(not _insights_panel.visible)


func set_insights_panel_visible(visible_flag: bool) -> void:
	_insights_panel.visible = visible_flag
	if visible_flag:
		_insights_signature = ""
		_refresh_insights_panel()


func _refresh_insights_panel() -> void:
	var unlocked_count := _engine.state.insights.size()
	var total_count := InsightSystem.get_total_insight_count()
	_insights_title.text = "✦  %s (%d/%d)" % [_loc.tr_key("INSIGHTS_PANEL_TITLE"), unlocked_count, total_count]
	_insights_subtitle.text = _loc.tr_key("INSIGHTS_PANEL_SUBTITLE")

	var sig := "%d|%s" % [unlocked_count, _loc.get_locale()]
	if sig == _insights_signature:
		return
	_insights_signature = sig

	for c in _insights_box.get_children():
		c.queue_free()

	for def_entry in InsightSystem.INSIGHT_CATALOG:
		var ins_id := String(def_entry["id"])
		var is_unlocked := _engine.state.has_insight(ins_id)

		var card := PanelContainer.new()
		var border := UiThemeFactory.BORDER_ACTIVE if is_unlocked else UiThemeFactory.BORDER_SUBTLE
		var bg := Color(0.055, 0.088, 0.21, 0.92) if is_unlocked else Color(0.025, 0.035, 0.095, 0.72)
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, border, bg))
		_insights_box.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var title_lbl := Label.new()
		title_lbl.add_theme_font_size_override("font_size", 12)
		if is_unlocked:
			title_lbl.text = "%s  %s" % [String(def_entry["icon"]), _loc.tr_key(String(def_entry["title_key"]))]
			title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56))
		else:
			title_lbl.text = "◇  %s" % _loc.tr_key("INSIGHTS_LOCKED_TITLE")
			title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		cv.add_child(title_lbl)

		var desc_lbl := Label.new()
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_size_override("font_size", 11)
		if is_unlocked:
			desc_lbl.text = _loc.tr_key(String(def_entry["desc_key"]))
			desc_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		else:
			desc_lbl.text = _loc.tr_key("INSIGHTS_LOCKED_DESC")
			desc_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		cv.add_child(desc_lbl)

		if is_unlocked:
			var trig_lbl := Label.new()
			trig_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			trig_lbl.add_theme_font_size_override("font_size", 10)
			trig_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
			trig_lbl.text = _loc.tr_key("INSIGHTS_TRIGGER_LABEL", [_loc.tr_key(String(def_entry["trigger_key"]))])
			cv.add_child(trig_lbl)


func _refresh_onboarding_whisper() -> void:
	if _engine == null or _onboarding_panel == null:
		return
	var step := _engine.get_current_onboarding_step()
	if step == "completed" or _chronicle_panel.visible:
		_onboarding_panel.visible = false
		return

	var title_key := ""
	var text_key := ""
	match step:
		"select_manifestation":
			title_key = "ONBOARD_SELECT_TITLE"
			text_key = "ONBOARD_SELECT_TEXT"
		"investigate_manifestation":
			title_key = "ONBOARD_INVESTIGATE_TITLE"
			text_key = "ONBOARD_INVESTIGATE_TEXT"
		"inspect_relationship":
			title_key = "ONBOARD_RELATIONSHIP_TITLE"
			text_key = "ONBOARD_RELATIONSHIP_TEXT"
		"tune_frequency":
			title_key = "ONBOARD_INFLUENCE_TITLE"
			text_key = "ONBOARD_INFLUENCE_TEXT"
		"observe_reaction":
			title_key = "ONBOARD_OBSERVE_TITLE"
			text_key = "ONBOARD_OBSERVE_TEXT"
		_:
			_onboarding_panel.visible = false
			return

	_onboarding_title.text = "✦  " + _loc.tr_key(title_key)
	_onboarding_body.text = _loc.tr_key(text_key)
	_btn_onboarding_skip.text = _loc.tr_key("ONBOARD_SKIP")
	_onboarding_panel.visible = true


func _toggle_chronicle() -> void:
	_chronicle_panel.visible = not _chronicle_panel.visible
	if _chronicle_panel.visible:
		_refresh_chronicle()
	_refresh_onboarding_whisper()


func _refresh_chronicle() -> void:
	_chronicle_title.text = "☰  " + _loc.tr_key("UTIL_ARCHIVE")
	for c in _chronicle_box.get_children():
		c.queue_free()
	var events := _engine.state.get_history_for("", 22)
	var include_tech := focus_panel.is_technical_mode()
	var shown := 0
	for ev in events:
		if not include_tech and not UniverseInterpreter.is_player_significant_event(ev):
			continue
		var lbl := Label.new()
		var text := UniverseInterpreter.format_event_text(ev, _engine.state, _engine.definitions, _loc, include_tech)
		lbl.text = "[%s s] %s" % [_loc.format_decimal(float(ev.get("sim_time", 0.0)), 1), text]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 11)
		var cat := UniverseInterpreter.classify_event(String(ev.get("event_type", "")))
		if cat == "insight":
			lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
		elif cat == "player":
			lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		else:
			lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		_chronicle_box.add_child(lbl)
		shown += 1
		if shown >= 14:
			break


func show_toast(message: String, duration: float = 3.2, is_discovery: bool = false) -> void:
	_toast_label.text = message
	if is_discovery:
		_toast_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.54))
	else:
		_toast_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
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
	_refresh_onboarding_whisper()
	if focus_panel.visible:
		focus_panel.refresh_content()
	if _chronicle_panel.visible:
		_refresh_chronicle()
	if _insights_panel.visible:
		_refresh_insights_panel()


func refresh_all_texts() -> void:
	top_bar.refresh_texts()
	left_rail.refresh_texts()
	activity_bar.refresh_texts()
	status_strip.refresh_texts()
	focus_panel.refresh_texts()
	_hint_label.text = _loc.tr_key("HINT_CONTROLS")
	update_camera_scale(_camera_distance)
	_refresh_onboarding_whisper()
	if _activity_info_panel.visible and _activity_info_current_id != "":
		var cur := _activity_info_current_id
		_activity_info_panel.visible = false
		show_activity_info(cur)
	if _chronicle_panel.visible:
		_refresh_chronicle()
	if _insights_panel.visible:
		_insights_signature = ""
		_refresh_insights_panel()
