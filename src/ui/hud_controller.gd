class_name HudController
extends CanvasLayer

## Koordiniert alle UI-Komponenten (Screen A <-> B <-> C) streng getrennt von Simulationslogik.
## P1.3: Integriert atmosphaerisches Intro, 6-Schritte-Tutorial + abschaltbare Kontexthinweise,
## ActivityWorkspacePanel fuer alle 7 Bereiche, filterbare kausale Chronik mit Kamerasprung,
## 3-Tab-Journal (Erkenntnisse / Forschungsfragen / Spielerreise), Multi-Slot-Spielstaende & Einstellungen.

signal perspective_requested(perspective: String)
signal pause_toggle_requested()
signal time_scale_requested(scale_value: float)
signal save_requested()
signal load_requested()
signal save_new_slot_requested()
signal new_universe_requested()
signal load_slot_requested(universe_id: String)
signal delete_slot_requested(universe_id: String)
signal save_slots_opened()
signal overlays_toggled(enabled: bool)
signal audio_toggled(enabled: bool)
signal investigate_requested(instance_id: String)
signal frequency_tune_requested(instance_id: String, target_frequency_hz: float)
signal focus_target_requested(instance_id: String)
signal relationships_tab_opened(instance_id: String)
signal focus_panel_closed()
signal onboarding_dismiss_requested()
signal intro_finished()
signal language_toggled()
signal toggle_mark_requested(instance_id: String)
signal toggle_event_bookmark_requested(event_id: String)
signal experiment_requested(subject_id: String, partner_id: String, hypothesis_id: String, target_freq: float)
signal shape_align_requested(source_id: String, target_id: String)
signal shape_condense_requested(donor_id: String)
signal stabilize_requested(instance_id: String)
signal expand_sector_requested()

var _loc: LocalizationService
var _engine: SimulationEngine
var _settings: UserSettingsService

var _root_control: Control
var top_bar: TopBar
var left_rail: LeftToolRail
var focus_panel: FocusPanel
var activity_bar: ActivityBar
var status_strip: StatusStrip
var activity_workspace: ActivityWorkspacePanel
var save_slots_panel: SaveSlotsPanel
var settings_panel: SettingsPanel

var _scale_label: Label
var _hint_label: Label
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

# P1.3: Atmosphaerische Einfuehrung (THE SILENCE -> Erste Manifestationen -> Uebergabe)
var _intro_overlay: PanelContainer
var _intro_title: Label
var _intro_body: Label
var _btn_intro_skip: Button
var _intro_active: bool = false
var _intro_beat_idx: int = 0
var _intro_beat_timer: float = 0.0

# P1.1/P1.3: Gefuehrtes Tutorial & abschaltbare kontextbezogene Hinweise
var _onboarding_panel: PanelContainer
var _onboarding_title: Label
var _onboarding_body: Label
var _btn_onboarding_skip: Button
var _hints_enabled: bool = true

# Erklaerungskarte fuer gesperrte Activity-Bereiche (zeigt Freischaltbedingung!)
var _activity_info_panel: PanelContainer
var _activity_info_title: Label
var _activity_info_status: Label
var _activity_info_desc: Label
var _activity_info_hint: Label
var _activity_info_current_id: String = ""

# P1.3: 3-Tab-Journal (Erkenntnisse | Forschungsfragen | Spielerreise)
var _insights_panel: PanelContainer
var _insights_title: Label
var _insights_subtitle: Label
var _insights_box: VBoxContainer
var _insights_tab: String = "insights"
var _btn_j_insights: Button
var _btn_j_questions: Button
var _btn_j_journey: Button
var _insights_signature: String = ""

# P1.3: Filterbare, kausale Ereignis-Chronik mit Lesezeichen & Kamerasprung
var _chronicle_panel: PanelContainer
var _chronicle_box: VBoxContainer
var _chronicle_title: Label
var _chronicle_filter: String = "all"
var _chronicle_filter_buttons: Dictionary = {}

var _camera_distance: float = 9.2


func setup(loc: LocalizationService, engine: SimulationEngine, settings: UserSettingsService = null) -> void:
	_loc = loc
	_engine = engine
	_settings = settings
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
	top_bar.save_slots_toggled.connect(_toggle_save_slots)
	top_bar.overlays_toggled.connect(func(e: bool) -> void: overlays_toggled.emit(e))
	top_bar.audio_toggled.connect(func(e: bool) -> void: audio_toggled.emit(e))
	top_bar.chronicle_toggled.connect(_toggle_chronicle)
	top_bar.journal_toggled.connect(_toggle_insights_panel)
	top_bar.settings_toggled.connect(_toggle_settings)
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
	focus_panel.activity_shortcut_requested.connect(_on_focus_activity_shortcut)
	_root_control.add_child(focus_panel)

	# 4a. Kompakter Arbeitsbereich links fuer aktive Aktivitaeten (Beobachten/Experiment/Gestalten/Erhalten/Erweitern)
	activity_workspace = ActivityWorkspacePanel.new()
	activity_workspace.anchor_left = 0.0
	activity_workspace.anchor_top = 0.0
	activity_workspace.anchor_bottom = 1.0
	activity_workspace.offset_left = 84
	activity_workspace.offset_right = 468
	activity_workspace.offset_top = 64
	activity_workspace.offset_bottom = -128
	activity_workspace.setup(_loc, _engine)
	activity_workspace.focus_instance_requested.connect(func(id: String) -> void: focus_target_requested.emit(id))
	activity_workspace.toggle_mark_requested.connect(func(id: String) -> void: toggle_mark_requested.emit(id))
	activity_workspace.experiment_requested.connect(func(s: String, p: String, h: String, f: float) -> void: experiment_requested.emit(s, p, h, f))
	activity_workspace.shape_align_requested.connect(func(s: String, t: String) -> void: shape_align_requested.emit(s, t))
	activity_workspace.shape_condense_requested.connect(func(d: String) -> void: shape_condense_requested.emit(d))
	activity_workspace.stabilize_requested.connect(func(id: String) -> void: stabilize_requested.emit(id))
	activity_workspace.expand_sector_requested.connect(func() -> void: expand_sector_requested.emit())
	activity_workspace.close_requested.connect(func() -> void: _refresh_onboarding_whisper())
	_root_control.add_child(activity_workspace)

	# 4b. Dezenter Tutorial- & Kontexthinweis oben links
	_build_onboarding_whisper()

	# 4c. Erweiterte filterbare Ereignis-Chronik
	_build_chronicle_panel()

	# 4d. 3-Tab-Journal (Erkenntnisse | Forschungsfragen | Spielerreise)
	_build_insights_panel()

	# 4e. Erklaerungskarte fuer gesperrte Activity-Bereiche
	_build_activity_info_panel()

	# 4f. Spielstaende & Einstellungen (kompakte zentrierte Overlays)
	save_slots_panel = SaveSlotsPanel.new()
	save_slots_panel.anchor_left = 0.5
	save_slots_panel.anchor_right = 0.5
	save_slots_panel.anchor_top = 0.5
	save_slots_panel.anchor_bottom = 0.5
	save_slots_panel.offset_left = -245
	save_slots_panel.offset_right = 245
	save_slots_panel.offset_top = -220
	save_slots_panel.offset_bottom = 220
	save_slots_panel.setup(_loc)
	save_slots_panel.quick_save_requested.connect(func() -> void: save_requested.emit())
	save_slots_panel.save_new_slot_requested.connect(func() -> void: save_new_slot_requested.emit())
	save_slots_panel.new_universe_requested.connect(func() -> void: new_universe_requested.emit())
	save_slots_panel.load_slot_requested.connect(func(uid: String) -> void: load_slot_requested.emit(uid))
	save_slots_panel.delete_slot_requested.connect(func(uid: String) -> void: delete_slot_requested.emit(uid))
	_root_control.add_child(save_slots_panel)

	settings_panel = SettingsPanel.new()
	settings_panel.anchor_left = 0.5
	settings_panel.anchor_right = 0.5
	settings_panel.anchor_top = 0.5
	settings_panel.anchor_bottom = 0.5
	settings_panel.offset_left = -245
	settings_panel.offset_right = 245
	settings_panel.offset_top = -255
	settings_panel.offset_bottom = 255
	if _settings != null:
		settings_panel.setup(_loc, _settings)
	_root_control.add_child(settings_panel)

	# 5. Untere Statusleiste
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

	# 7. Massstab-Anzeige unten links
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
	_toast_panel.offset_left = -270
	_toast_panel.offset_right = 270
	_toast_panel.offset_top = 62
	_toast_panel.offset_bottom = 102
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	_toast_panel.add_child(_toast_label)

	# 9. Atmosphaerisches Intro-Overlay (unten mittig schwebend, laesst Kosmos frei!)
	_build_intro_overlay()

	refresh_all_texts()
	update_camera_scale(_camera_distance)


func _build_intro_overlay() -> void:
	_intro_overlay = PanelContainer.new()
	_intro_overlay.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(14, UiThemeFactory.BORDER_ACTIVE, Color(0.022, 0.032, 0.095, 0.88)))
	_intro_overlay.anchor_left = 0.5
	_intro_overlay.anchor_right = 0.5
	_intro_overlay.anchor_top = 1.0
	_intro_overlay.anchor_bottom = 1.0
	_intro_overlay.offset_left = -310
	_intro_overlay.offset_right = 310
	_intro_overlay.offset_top = -268
	_intro_overlay.offset_bottom = -154
	_intro_overlay.visible = false
	_root_control.add_child(_intro_overlay)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_intro_overlay.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)

	_intro_title = Label.new()
	_intro_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_intro_title.add_theme_font_size_override("font_size", 16)
	_intro_title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56))
	hdr.add_child(_intro_title)

	_btn_intro_skip = Button.new()
	_btn_intro_skip.flat = true
	_btn_intro_skip.add_theme_font_size_override("font_size", 11)
	_btn_intro_skip.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	_btn_intro_skip.pressed.connect(finish_intro_sequence)
	hdr.add_child(_btn_intro_skip)

	_intro_body = Label.new()
	_intro_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_intro_body.add_theme_font_size_override("font_size", 13)
	_intro_body.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	v.add_child(_intro_body)


func start_intro_sequence() -> void:
	_intro_active = true
	_intro_beat_idx = 0
	_intro_beat_timer = 0.0
	_apply_intro_beat(0)
	_intro_overlay.visible = true
	_onboarding_panel.visible = false
	if _hint_label != null:
		_hint_label.visible = false
	clear_toast()


func finish_intro_sequence() -> void:
	if not _intro_active:
		return
	_intro_active = false
	_intro_overlay.visible = false
	if _hint_label != null:
		_hint_label.visible = true
	intro_finished.emit()
	_refresh_onboarding_whisper()


func clear_toast() -> void:
	_toast_timer = 0.0
	if _toast_panel != null:
		_toast_panel.visible = false


func is_intro_active() -> bool:
	return _intro_active


func _apply_intro_beat(idx: int) -> void:
	if idx < 0 or idx >= TutorialJourneySystem.INTRO_BEATS.size():
		finish_intro_sequence()
		return
	var beat: Dictionary = TutorialJourneySystem.INTRO_BEATS[idx]
	_intro_title.text = "✦  " + _loc.tr_key(String(beat["title_key"]))
	_intro_body.text = _loc.tr_key(String(beat["body_key"]))
	_btn_intro_skip.text = _loc.tr_key("INTRO_SKIP")


func _build_onboarding_whisper() -> void:
	_onboarding_panel = PanelContainer.new()
	_onboarding_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_ACTIVE, Color(0.035, 0.055, 0.145, 0.88)))
	_onboarding_panel.anchor_left = 0.0
	_onboarding_panel.anchor_top = 0.0
	_onboarding_panel.offset_left = 88
	_onboarding_panel.offset_top = 64
	_onboarding_panel.offset_right = 446
	_onboarding_panel.offset_bottom = 166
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


func _build_chronicle_panel() -> void:
	_chronicle_panel = PanelContainer.new()
	_chronicle_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_ACTIVE, Color(0.030, 0.044, 0.128, 0.95)))
	_chronicle_panel.anchor_left = 0.0
	_chronicle_panel.anchor_top = 0.0
	_chronicle_panel.anchor_bottom = 1.0
	_chronicle_panel.offset_left = 84
	_chronicle_panel.offset_top = 64
	_chronicle_panel.offset_right = 510
	_chronicle_panel.offset_bottom = -132
	_chronicle_panel.visible = false
	_root_control.add_child(_chronicle_panel)

	var chron_v := VBoxContainer.new()
	chron_v.add_theme_constant_override("separation", 6)
	_chronicle_panel.add_child(chron_v)

	var hdr := HBoxContainer.new()
	chron_v.add_child(hdr)

	_chronicle_title = Label.new()
	_chronicle_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chronicle_title.add_theme_font_size_override("font_size", 15)
	_chronicle_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hdr.add_child(_chronicle_title)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(26, 24)
	close_btn.pressed.connect(func() -> void:
		_chronicle_panel.visible = false
		_refresh_onboarding_whisper()
	)
	UiThemeFactory.style_button(close_btn, false, 5)
	hdr.add_child(close_btn)

	var filter_flow := HFlowContainer.new()
	filter_flow.add_theme_constant_override("h_separation", 4)
	filter_flow.add_theme_constant_override("v_separation", 4)
	chron_v.add_child(filter_flow)

	for pair in [
		["all", "CHRON_FILTER_ALL"],
		["autonomous", "CHRON_FILTER_AUTO"],
		["player", "CHRON_FILTER_PLAYER"],
		["resonance", "CHRON_FILTER_RES"],
		["energy", "CHRON_FILTER_ENERGY"],
		["insight", "CHRON_FILTER_INSIGHT"],
		["bookmarked", "CHRON_FILTER_MARKED"],
	]:
		var fid := String(pair[0])
		var b := Button.new()
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(func() -> void:
			_chronicle_filter = fid
			_refresh_chronicle()
		)
		filter_flow.add_child(b)
		_chronicle_filter_buttons[fid] = {"button": b, "key": String(pair[1])}

	chron_v.add_child(HSeparator.new())

	var chron_scroll := ScrollContainer.new()
	chron_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chron_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	chron_v.add_child(chron_scroll)

	_chronicle_box = VBoxContainer.new()
	_chronicle_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chronicle_box.add_theme_constant_override("separation", 5)
	chron_scroll.add_child(_chronicle_box)


func _build_activity_info_panel() -> void:
	_activity_info_panel = PanelContainer.new()
	_activity_info_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_ACTIVE, Color(0.04, 0.058, 0.155, 0.94)))
	_activity_info_panel.anchor_left = 0.5
	_activity_info_panel.anchor_right = 0.5
	_activity_info_panel.anchor_top = 1.0
	_activity_info_panel.anchor_bottom = 1.0
	_activity_info_panel.offset_left = -285
	_activity_info_panel.offset_right = 285
	_activity_info_panel.offset_top = -292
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
	_activity_info_hint.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	v.add_child(_activity_info_hint)


func _build_insights_panel() -> void:
	_insights_panel = PanelContainer.new()
	_insights_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(12, UiThemeFactory.BORDER_ACTIVE, Color(0.032, 0.048, 0.132, 0.95)))
	_insights_panel.anchor_left = 0.0
	_insights_panel.anchor_top = 0.0
	_insights_panel.anchor_bottom = 1.0
	_insights_panel.offset_left = 84
	_insights_panel.offset_right = 524
	_insights_panel.offset_top = 64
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
	close_btn.pressed.connect(func() -> void:
		_insights_panel.visible = false
		_refresh_onboarding_whisper()
	)
	UiThemeFactory.style_button(close_btn, false, 5)
	hdr.add_child(close_btn)

	# 3-Tab-Leiste: Erkenntnisse | Forschungsfragen | Spielerreise
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 5)
	v.add_child(tabs)

	_btn_j_insights = Button.new()
	_btn_j_insights.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_j_insights.pressed.connect(func() -> void: set_journal_tab("insights"))
	tabs.add_child(_btn_j_insights)

	_btn_j_questions = Button.new()
	_btn_j_questions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_j_questions.pressed.connect(func() -> void: set_journal_tab("questions"))
	tabs.add_child(_btn_j_questions)

	_btn_j_journey = Button.new()
	_btn_j_journey.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_j_journey.pressed.connect(func() -> void: set_journal_tab("journey"))
	tabs.add_child(_btn_j_journey)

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


func set_journal_tab(tab_name: String) -> void:
	_insights_tab = tab_name
	_insights_signature = ""
	_refresh_insights_panel()


func _close_left_drawers_except(keep: String) -> void:
	if keep != "workspace":
		activity_workspace.close_workspace()
	if keep != "chronicle":
		_chronicle_panel.visible = false
	if keep != "insights":
		_insights_panel.visible = false
	if keep != "info":
		hide_activity_info()


func _on_focus_activity_shortcut(activity_id: String, instance_id: String) -> void:
	if not ActivityProgressionSystem.is_activity_unlocked(_engine.state, activity_id):
		show_activity_info(activity_id)
		return
	_close_left_drawers_except("workspace")
	activity_bar.set_active_activity(activity_id)
	left_rail.set_active_activity(activity_id)
	activity_workspace.open_mode(activity_id, instance_id)
	_refresh_onboarding_whisper()


func _on_activity_selected(activity_id: String) -> void:
	if activity_id == "select":
		_close_left_drawers_except("")
		activity_bar.set_active_activity("observe")
		left_rail.set_active_activity("select")
		focus_panel.set_inspection_expanded(false)
		focus_panel.set_influence_open(false)
		_refresh_onboarding_whisper()
		return

	if not ActivityProgressionSystem.is_activity_unlocked(_engine.state, activity_id):
		show_activity_info(activity_id)
		return

	hide_activity_info()
	activity_bar.set_active_activity(activity_id)
	left_rail.set_active_activity(activity_id)

	match activity_id:
		"observe":
			focus_panel.set_inspection_expanded(false)
			focus_panel.set_influence_open(false)
			if activity_workspace.visible and activity_workspace.get_active_mode() == "observe":
				activity_workspace.close_workspace()
			else:
				_close_left_drawers_except("workspace")
				activity_workspace.open_mode("observe", _engine.state.selected_instance_id)
		"investigate":
			_close_left_drawers_except("")
			if _engine.state.selected_instance_id != "":
				focus_panel.show_instance(_engine.state.selected_instance_id)
				focus_panel.set_inspection_expanded(true)
			else:
				show_toast(_loc.tr_key("ACT_SELECT_FIRST"), 2.4)
		"influence":
			_close_left_drawers_except("")
			if _engine.state.selected_instance_id != "":
				focus_panel.show_instance(_engine.state.selected_instance_id)
				focus_panel.set_influence_open(true)
			else:
				show_toast(_loc.tr_key("ACT_SELECT_FIRST"), 2.4)
		"experiment", "shape", "sustain", "expand":
			if activity_workspace.visible and activity_workspace.get_active_mode() == activity_id:
				activity_workspace.close_workspace()
			else:
				_close_left_drawers_except("workspace")
				activity_workspace.open_mode(activity_id, _engine.state.selected_instance_id)
	_refresh_onboarding_whisper()


func show_activity_info(activity_id: String) -> void:
	var spec := ActivityBar.get_activity_spec(activity_id)
	if spec.is_empty():
		return
	if _activity_info_panel.visible and _activity_info_current_id == activity_id:
		hide_activity_info()
		return
	_activity_info_current_id = activity_id
	var is_enabled := ActivityProgressionSystem.is_activity_unlocked(_engine.state, activity_id)
	_activity_info_title.text = "%s  %s" % [String(spec["icon"]), _loc.tr_key(String(spec["key"]))]
	_activity_info_status.text = _loc.tr_key("ACT_STATUS_ACTIVE" if is_enabled else "ACT_STATUS_LOCKED")
	_activity_info_status.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN if is_enabled else UiThemeFactory.TEXT_VIOLET)
	_activity_info_desc.text = _loc.tr_key(String(spec["desc_key"]))
	var unlock_key := String(spec.get("unlock_key", spec["hint_key"]))
	_activity_info_hint.text = _loc.tr_key(String(spec["hint_key"]) if is_enabled else unlock_key)
	_activity_info_panel.visible = true
	if _hint_label != null:
		_hint_label.visible = false


func hide_activity_info() -> void:
	_activity_info_panel.visible = false
	if _hint_label != null:
		_hint_label.visible = true


func _toggle_save_slots() -> void:
	settings_panel.visible = false
	save_slots_panel.visible = not save_slots_panel.visible
	if save_slots_panel.visible:
		save_slots_opened.emit()


func _toggle_settings() -> void:
	save_slots_panel.visible = false
	settings_panel.visible = not settings_panel.visible
	if settings_panel.visible:
		settings_panel.rebuild()


func _toggle_insights_panel() -> void:
	set_insights_panel_visible(not _insights_panel.visible)


func set_insights_panel_visible(visible_flag: bool) -> void:
	if visible_flag:
		_close_left_drawers_except("insights")
	_insights_panel.visible = visible_flag
	if visible_flag:
		_insights_signature = ""
		_refresh_insights_panel()
	_refresh_onboarding_whisper()


func _refresh_insights_panel() -> void:
	UiThemeFactory.style_button(_btn_j_insights, _insights_tab == "insights", 5)
	UiThemeFactory.style_button(_btn_j_questions, _insights_tab == "questions", 5)
	UiThemeFactory.style_button(_btn_j_journey, _insights_tab == "journey", 5)
	_btn_j_insights.text = _loc.tr_key("JOURNAL_TAB_INSIGHTS")
	_btn_j_questions.text = _loc.tr_key("JOURNAL_TAB_QUESTIONS")
	_btn_j_journey.text = _loc.tr_key("JOURNAL_TAB_JOURNEY")

	var unlocked_count := _engine.state.insights.size()
	var total_count := InsightSystem.get_total_insight_count()
	_insights_title.text = "✦  %s (%d/%d)" % [_loc.tr_key("INSIGHTS_PANEL_TITLE"), unlocked_count, total_count]

	var sig := "%s|%d|%d|%d|%s" % [
		_insights_tab,
		unlocked_count,
		_engine.state.research_questions.size(),
		_engine.state.expanded_sectors,
		_loc.get_locale(),
	]
	if sig == _insights_signature:
		return
	_insights_signature = sig

	for c in _insights_box.get_children():
		c.queue_free()

	if _insights_tab == "insights":
		_insights_subtitle.text = _loc.tr_key("INSIGHTS_PANEL_SUBTITLE")
		_populate_insights_tab()
	elif _insights_tab == "questions":
		_insights_subtitle.text = _loc.tr_key("RQ_SECTION_SUBTITLE")
		_populate_questions_tab()
	else:
		var cur_phase := ActivityProgressionSystem.get_player_journey_phase(_engine.state)
		_insights_subtitle.text = _loc.tr_key(String(cur_phase["next_key"]))
		_populate_journey_tab(int(cur_phase["index"]))


func _populate_insights_tab() -> void:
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

		var top_row := HBoxContainer.new()
		cv.add_child(top_row)

		var title_lbl := Label.new()
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_lbl.add_theme_font_size_override("font_size", 12)
		if is_unlocked:
			title_lbl.text = "%s  %s" % [String(def_entry["icon"]), _loc.tr_key(String(def_entry["title_key"]))]
			title_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56))
		else:
			title_lbl.text = "◇  %s" % _loc.tr_key("INSIGHTS_LOCKED_TITLE")
			title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		top_row.add_child(title_lbl)

		var meta_badge := Label.new()
		meta_badge.add_theme_font_size_override("font_size", 10)
		var cat_label := _loc.tr_key(InsightSystem.get_category_key(String(def_entry.get("category", "resonance"))))
		if is_unlocked:
			var rec: Dictionary = _engine.state.insights[ins_id]
			var stage_lbl := _loc.tr_key(InsightSystem.get_stage_key(String(rec.get("knowledge_stage", "understood"))))
			meta_badge.text = "%s · %s" % [cat_label, stage_lbl]
			meta_badge.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		else:
			meta_badge.text = cat_label
			meta_badge.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		top_row.add_child(meta_badge)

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
			var rec: Dictionary = _engine.state.insights[ins_id]
			var trig_lbl := Label.new()
			trig_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			trig_lbl.add_theme_font_size_override("font_size", 10)
			trig_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
			trig_lbl.text = "%s (%s s) · %s" % [
				_loc.tr_key("INSIGHTS_TRIGGER_LABEL", [_loc.tr_key(String(def_entry["trigger_key"]))]),
				_loc.format_decimal(float(rec.get("unlocked_at_sim_time", 0.0)), 1),
				_loc.tr_key(String(def_entry.get("unlocks_key", ""))),
			]
			cv.add_child(trig_lbl)


func _populate_questions_tab() -> void:
	for spec in ResearchQuestionSystem.QUESTION_CATALOG:
		var qid := String(spec["id"])
		if not _engine.state.research_questions.has(qid):
			continue
		var rec: Dictionary = _engine.state.research_questions[qid]
		var answered := String(rec.get("status", "active")) == "answered"

		var card := PanelContainer.new()
		var border := UiThemeFactory.BORDER_ACTIVE if not answered else UiThemeFactory.BORDER_SUBTLE
		var bg := Color(0.05, 0.08, 0.19, 0.92) if not answered else Color(0.025, 0.042, 0.10, 0.78)
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, border, bg))
		_insights_box.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var top := HBoxContainer.new()
		cv.add_child(top)
		var t_lbl := Label.new()
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t_lbl.add_theme_font_size_override("font_size", 12)
		t_lbl.text = ("✓  " if answered else "◎  ") + _loc.tr_key(String(spec["title_key"]))
		t_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN if answered else Color(1.0, 0.88, 0.56))
		top.add_child(t_lbl)

		var h_lbl := Label.new()
		h_lbl.add_theme_font_size_override("font_size", 10)
		h_lbl.text = "%s · %s" % [
			_loc.tr_key("RQ_HORIZON_%s" % String(spec["horizon"]).to_upper()),
			_loc.tr_key("RQ_STATUS_ANSWERED" if answered else "RQ_STATUS_ACTIVE"),
		]
		h_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		top.add_child(h_lbl)

		var d_lbl := Label.new()
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.add_theme_font_size_override("font_size", 11)
		d_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		d_lbl.text = _loc.tr_key(String(spec["desc_key"]))
		cv.add_child(d_lbl)

		var h_hint := Label.new()
		h_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h_hint.add_theme_font_size_override("font_size", 10)
		h_hint.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
		h_hint.text = _loc.tr_key(String(spec["reward_hint_key"]))
		cv.add_child(h_hint)


func _populate_journey_tab(active_index: int) -> void:
	for ph in ActivityProgressionSystem.JOURNEY_PHASES:
		var idx := int(ph["index"])
		var is_cur := idx == active_index
		var is_done := idx < active_index
		var card := PanelContainer.new()
		var border := UiThemeFactory.BORDER_ACTIVE if is_cur else UiThemeFactory.BORDER_SUBTLE
		var bg := Color(0.06, 0.10, 0.23, 0.94) if is_cur else Color(0.028, 0.04, 0.105, 0.82)
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, border, bg))
		_insights_box.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var title := Label.new()
		title.add_theme_font_size_override("font_size", 12)
		var prefix := "✦  " if is_cur else ("✓  " if is_done else "◇  ")
		title.text = prefix + _loc.tr_key(String(ph["title_key"]))
		title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.56) if is_cur else (UiThemeFactory.TEXT_CYAN if is_done else UiThemeFactory.TEXT_MUTED))
		cv.add_child(title)

		var desc := Label.new()
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 11)
		desc.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY if (is_cur or is_done) else UiThemeFactory.TEXT_SECONDARY)
		desc.text = _loc.tr_key(String(ph["desc_key"]))
		cv.add_child(desc)


func _refresh_onboarding_whisper() -> void:
	if _engine == null or _onboarding_panel == null:
		return
	if _intro_active or _chronicle_panel.visible or _insights_panel.visible or activity_workspace.visible:
		_onboarding_panel.visible = false
		return

	var step := _engine.get_current_onboarding_step()
	if step != "completed":
		var info := TutorialJourneySystem.get_step_info(step)
		if info.is_empty():
			_onboarding_panel.visible = false
			return
		_onboarding_title.text = "✦  [%d/%d] %s" % [int(info["index"]), int(info["total"]), _loc.tr_key(String(info["title_key"]))]
		_onboarding_body.text = _loc.tr_key(String(info["body_key"]))
		_btn_onboarding_skip.text = _loc.tr_key("ONBOARD_SKIP")
		_onboarding_panel.visible = true
		return

	# Nach abgeschlossenem Tutorial: optionale, abschaltbare kontextbezogene Hilfen
	if not _hints_enabled or _engine.state.onboarding_dismissed:
		_onboarding_panel.visible = false
		return

	var ctx := TutorialJourneySystem.get_contextual_hint(_engine.state, _engine.state.selected_instance_id, _hints_enabled)
	if ctx.is_empty():
		_onboarding_panel.visible = false
		return
	_onboarding_title.text = "◎  " + _loc.tr_key(String(ctx["title_key"]))
	_onboarding_body.text = _loc.tr_key(String(ctx["body_key"]))
	_btn_onboarding_skip.text = _loc.tr_key("ONBOARD_SKIP")
	_onboarding_panel.visible = true


func _toggle_chronicle() -> void:
	if not _chronicle_panel.visible:
		_close_left_drawers_except("chronicle")
		_chronicle_panel.visible = true
		_refresh_chronicle()
	else:
		_chronicle_panel.visible = false
	_refresh_onboarding_whisper()


func _refresh_chronicle() -> void:
	_chronicle_title.text = "☰  " + _loc.tr_key("UTIL_ARCHIVE")
	for fid in _chronicle_filter_buttons.keys():
		var info: Dictionary = _chronicle_filter_buttons[fid]
		var b: Button = info["button"]
		b.text = _loc.tr_key(String(info["key"]))
		UiThemeFactory.style_button(b, fid == _chronicle_filter, 4)

	for c in _chronicle_box.get_children():
		c.queue_free()

	var include_tech := focus_panel.is_technical_mode()
	var events := EventChronicleSystem.query_events(_engine.state, _chronicle_filter, "", include_tech, 24)
	for ev in events:
		var ev_id := String(ev.get("event_id", ""))
		var inst_id := String(ev.get("instance_id", ""))
		var origin := String(ev.get("origin", "autonomous"))
		var marked := bool(ev.get("bookmarked", false))
		var caused_by := String(ev.get("caused_by_event_id", ""))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(6, UiThemeFactory.BORDER_SUBTLE, Color(0.04, 0.058, 0.145, 0.85)))
		_chronicle_box.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 2)
		card.add_child(cv)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		cv.add_child(row)

		var badge_key := "CHRON_BADGE_PLAYER" if origin == "player" else ("CHRON_BADGE_INSIGHT" if origin == "insight" else "CHRON_BADGE_AUTO")
		var text := UniverseInterpreter.format_event_text(ev, _engine.state, _engine.definitions, _loc, include_tech)

		var btn_jump := Button.new()
		btn_jump.flat = true
		btn_jump.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn_jump.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_jump.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn_jump.add_theme_font_size_override("font_size", 11)
		btn_jump.text = "[%s s] %s %s" % [
			_loc.format_decimal(float(ev.get("sim_time", 0.0)), 1),
			_loc.tr_key(badge_key),
			text,
		]
		if origin == "insight":
			btn_jump.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
		elif origin == "player":
			btn_jump.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		else:
			btn_jump.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)

		if inst_id != "" and _engine.state.instances.has(inst_id):
			btn_jump.tooltip_text = _loc.tr_key("CHRON_JUMP_HINT")
			var cap_inst := inst_id
			btn_jump.pressed.connect(func() -> void: focus_target_requested.emit(cap_inst))
		row.add_child(btn_jump)

		var btn_star := Button.new()
		btn_star.flat = true
		btn_star.text = "★" if marked else "☆"
		btn_star.custom_minimum_size = Vector2(24, 22)
		btn_star.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45) if marked else UiThemeFactory.TEXT_MUTED)
		var cap_ev := ev_id
		btn_star.pressed.connect(func() -> void:
			toggle_event_bookmark_requested.emit(cap_ev)
			_refresh_chronicle()
		)
		row.add_child(btn_star)

		if caused_by != "":
			var clbl := Label.new()
			clbl.add_theme_font_size_override("font_size", 10)
			clbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
			clbl.text = _loc.tr_key("CHRON_CAUSAL_LINK", [caused_by])
			cv.add_child(clbl)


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
	if _intro_active:
		_intro_beat_timer += delta
		var beat: Dictionary = TutorialJourneySystem.INTRO_BEATS[_intro_beat_idx]
		if _intro_beat_timer >= float(beat["duration"]):
			_intro_beat_timer = 0.0
			_intro_beat_idx += 1
			_apply_intro_beat(_intro_beat_idx)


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


func apply_ui_settings(hints_enabled: bool, large_text: bool, audio_enabled: bool) -> void:
	_hints_enabled = hints_enabled
	if _root_control != null and _root_control.theme != null:
		_root_control.theme.default_font_size = 15 if large_text else 13
	if top_bar != null:
		top_bar.set_audio_button_state(audio_enabled)
	_refresh_onboarding_whisper()


func sync_from_engine() -> void:
	top_bar.update_state(
		_engine.state.active_perspective,
		_engine.state.is_paused,
		_engine.state.time_scale,
		_engine.state.sim_time
	)
	activity_bar.sync_unlocked_activities(_engine.state)
	left_rail.sync_unlocked_activities(_engine.state)
	status_strip.update_metrics(_engine.get_summary_metrics())
	_refresh_onboarding_whisper()
	if focus_panel.visible:
		focus_panel.refresh_content()
	if activity_workspace.visible:
		activity_workspace.refresh_content()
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
	save_slots_panel.refresh_texts()
	if settings_panel.visible:
		settings_panel.rebuild()
	_hint_label.text = _loc.tr_key("HINT_CONTROLS")
	update_camera_scale(_camera_distance)
	_refresh_onboarding_whisper()
	if _intro_active:
		_apply_intro_beat(_intro_beat_idx)
	if activity_workspace.visible:
		activity_workspace.refresh_content(true)
	if _activity_info_panel.visible and _activity_info_current_id != "":
		var cur := _activity_info_current_id
		_activity_info_panel.visible = false
		show_activity_info(cur)
	if _chronicle_panel.visible:
		_refresh_chronicle()
	if _insights_panel.visible:
		_insights_signature = ""
		_refresh_insights_panel()
