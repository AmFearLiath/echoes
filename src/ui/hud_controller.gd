class_name HudController
extends CanvasLayer

## Neue, spielerorientierte HUD-Architektur gemaess der verbindlichen Referenzgrafik:
## - Obere Hauptnavigation: ECHOES Logo | Kosmische Reise · Entdeckungen · Archiv · Ziele | ? · ⚙ · ☁
## - Oben links: Kompakte Zielanzeige ("Aktuelles Ziel" aus GoalSystem)
## - Zentrale 3D-Welt: Radiales Kontextmenue direkt an ausgewaehlten Manifestationen + schwebende Resonanz-Plaketten + Steuerungslegende
## - Rechts: Kontextbezogenes Informations- & Interaktionspanel (FocusPanel mit Portrait, Pills, Interaktionen, Beobachtung)
## - Unten Mitte: 7-Slot-Werkzeugleiste (ToolBar) direkt ueber der 7-Bereiche-Aktivitaetsleiste (ActivityBar)
## - Unten links/rechts: Zeitsteuerung (|| >> x1,0) & Fortschrittsanzeige (Fortschritt XX %)

signal nav_section_selected(section_id: String)
signal tool_selected(tool_id: String)
signal locked_tool_clicked(tool_id: String)
signal context_action_triggered(action_id: String, instance_id: String)
signal direct_interaction_requested(action_id: String, instance_id: String)
signal relationship_badge_clicked(source_id: String, target_id: String)

signal perspective_requested(perspective: String)
signal pause_toggle_requested()
signal time_scale_requested(scale_value: float)
signal save_requested()
signal load_requested()
signal save_slots_opened()
signal save_new_slot_requested()
signal new_universe_requested()
signal load_slot_requested(universe_id: String)
signal delete_slot_requested(universe_id: String)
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
var world_overlay: WorldOverlayLayer
var top_bar: TopBar
var goal_tracker: GoalTrackerPanel
var focus_panel: FocusPanel
var tool_bar: ToolBar
var activity_bar: ActivityBar
var status_strip: StatusStrip
var nav_views: NavigationViewsPanel
var activity_workspace: ActivityWorkspacePanel
var save_slots_panel: SaveSlotsPanel
var settings_panel: SettingsPanel

# Kompatible Referenzen fuer bestehende Tests & sanfte Hinweise
var left_rail: LeftToolRail
var _onboarding_panel: PanelContainer
var _onboarding_title: Label
var _onboarding_body: Label
var _btn_onboarding_skip: Button

var _activity_info_panel: PanelContainer
var _activity_info_title: Label
var _activity_info_desc: Label
var _activity_info_hint: Label
var _activity_info_current_id: String = ""

var _insights_panel: PanelContainer
var _chronicle_panel: PanelContainer

var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: float = 0.0

var _intro_overlay: PanelContainer
var _intro_title: Label
var _intro_body: Label
var _btn_intro_skip: Button
var _intro_active: bool = false
var _intro_beat_idx: int = 0
var _intro_beat_timer: float = 0.0
var _hints_enabled: bool = true
var _camera_distance: float = 9.2


func setup(loc: LocalizationService, engine: SimulationEngine, settings_svc: UserSettingsService = null) -> void:
	_loc = loc
	_engine = engine
	_settings = settings_svc
	layer = 10

	_root_control = Control.new()
	_root_control.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.theme = UiThemeFactory.create_theme()
	add_child(_root_control)

	# 0. Direkt in den 3D-Raum projizierte Overlays (Radial-Kontextmenue, Resonanz-Plaketten, Steuerungslegende)
	world_overlay = WorldOverlayLayer.new()
	world_overlay.setup(_loc, _engine)
	world_overlay.context_action_triggered.connect(func(aid: String, iid: String) -> void: context_action_triggered.emit(aid, iid))
	world_overlay.locked_context_action_clicked.connect(_on_locked_context_action)
	world_overlay.relationship_badge_clicked.connect(func(s: String, t: String) -> void: relationship_badge_clicked.emit(s, t))
	_root_control.add_child(world_overlay)

	# 1. Obere Hauptnavigation (Kosmische Reise | Entdeckungen | Archiv | Ziele | ? ⚙ ☁)
	top_bar = TopBar.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 52
	top_bar.setup(_loc)
	top_bar.nav_section_selected.connect(_on_nav_section_selected)
	top_bar.help_toggle_requested.connect(func() -> void: _toggle_nav_view("help"))
	top_bar.settings_toggle_requested.connect(_toggle_settings_panel)
	top_bar.save_slots_toggle_requested.connect(_toggle_save_slots)
	top_bar.perspective_requested.connect(func(p: String) -> void: perspective_requested.emit(p))
	top_bar.pause_toggle_requested.connect(func() -> void: pause_toggle_requested.emit())
	top_bar.time_scale_requested.connect(func(s: float) -> void: time_scale_requested.emit(s))
	top_bar.save_requested.connect(func() -> void: save_requested.emit())
	top_bar.load_requested.connect(func() -> void: load_requested.emit())
	top_bar.overlays_toggled.connect(func(e: bool) -> void: overlays_toggled.emit(e))
	top_bar.audio_toggled.connect(func(e: bool) -> void: audio_toggled.emit(e))
	top_bar.language_toggled.connect(func() -> void: language_toggled.emit())
	_root_control.add_child(top_bar)

	# 2. Zielanzeige oben links ("Aktuelles Ziel" wie Referenzgrafik!)
	goal_tracker = GoalTrackerPanel.new()
	goal_tracker.anchor_left = 0.0
	goal_tracker.anchor_top = 0.0
	goal_tracker.offset_left = 18
	goal_tracker.offset_top = 64
	goal_tracker.offset_right = 338
	goal_tracker.offset_bottom = 224
	goal_tracker.setup(_loc)
	goal_tracker.goals_view_requested.connect(func() -> void: _on_nav_section_selected("goals"))
	_root_control.add_child(goal_tracker)

	# 3. Rechtes Informations- & Interaktionspanel (FocusPanel wie Referenzgrafik!)
	focus_panel = FocusPanel.new()
	focus_panel.anchor_left = 1.0
	focus_panel.anchor_top = 0.0
	focus_panel.anchor_right = 1.0
	focus_panel.anchor_bottom = 1.0
	focus_panel.offset_left = -362
	focus_panel.offset_right = -18
	focus_panel.offset_top = 64
	focus_panel.offset_bottom = -82
	focus_panel.setup(_loc, _engine)
	focus_panel.close_requested.connect(func() -> void:
		focus_panel.close_panel()
		focus_panel_closed.emit()
	)
	focus_panel.investigate_requested.connect(func(id: String) -> void: investigate_requested.emit(id))
	focus_panel.frequency_tune_requested.connect(func(id: String, hz: float) -> void: frequency_tune_requested.emit(id, hz))
	focus_panel.relationship_target_clicked.connect(func(id: String) -> void: focus_target_requested.emit(id))
	focus_panel.relationships_tab_opened.connect(func(id: String) -> void: relationships_tab_opened.emit(id))
	focus_panel.direct_interaction_requested.connect(func(aid: String, iid: String) -> void: direct_interaction_requested.emit(aid, iid))
	focus_panel.activity_shortcut_requested.connect(_on_focus_activity_shortcut)
	_root_control.add_child(focus_panel)

	# 4. Arbeitsbereich links (unterhalb der Zielanzeige) fuer Experimentieren / Gestalten / Erhalten / Erweitern / Beobachten
	activity_workspace = ActivityWorkspacePanel.new()
	activity_workspace.anchor_left = 0.0
	activity_workspace.anchor_top = 0.0
	activity_workspace.anchor_bottom = 1.0
	activity_workspace.offset_left = 18
	activity_workspace.offset_right = 368
	activity_workspace.offset_top = 236
	activity_workspace.offset_bottom = -236
	activity_workspace.setup(_loc, _engine)
	activity_workspace.focus_instance_requested.connect(func(id: String) -> void: focus_target_requested.emit(id))
	activity_workspace.toggle_mark_requested.connect(func(id: String) -> void: toggle_mark_requested.emit(id))
	activity_workspace.experiment_requested.connect(func(s: String, p: String, h: String, f: float) -> void: experiment_requested.emit(s, p, h, f))
	activity_workspace.shape_align_requested.connect(func(s: String, t: String) -> void: shape_align_requested.emit(s, t))
	activity_workspace.shape_condense_requested.connect(func(d: String) -> void: shape_condense_requested.emit(d))
	activity_workspace.stabilize_requested.connect(func(id: String) -> void: stabilize_requested.emit(id))
	activity_workspace.expand_sector_requested.connect(func() -> void: expand_sector_requested.emit())
	_root_control.add_child(activity_workspace)

	# 5. Kompatible sanfte Onboarding-Referenz (hinterlegt unter Zielanzeige; wird durch Zielkarte ergaenzt)
	_build_onboarding_whisper()
	_build_activity_info_panel()

	# 6. Werkzeugleiste (ToolBar) unten mittig direkt ueber der ActivityBar (wie Referenzgrafik!)
	tool_bar = ToolBar.new()
	tool_bar.anchor_left = 0.5
	tool_bar.anchor_right = 0.5
	tool_bar.anchor_top = 1.0
	tool_bar.anchor_bottom = 1.0
	tool_bar.offset_left = -412
	tool_bar.offset_right = 412
	tool_bar.offset_top = -150
	tool_bar.offset_bottom = -82
	tool_bar.setup(_loc)
	tool_bar.tool_selected.connect(func(tid: String) -> void: tool_selected.emit(tid))
	tool_bar.locked_tool_clicked.connect(_on_locked_tool_clicked)
	_root_control.add_child(tool_bar)

	# 7. Untere Aktivitaets-Hauptnavigation (exakt 7 Bereiche, sicher ab 1280x720)
	activity_bar = ActivityBar.new()
	activity_bar.anchor_left = 0.5
	activity_bar.anchor_right = 0.5
	activity_bar.anchor_top = 1.0
	activity_bar.anchor_bottom = 1.0
	activity_bar.offset_left = -402
	activity_bar.offset_right = 402
	activity_bar.offset_top = -72
	activity_bar.offset_bottom = -10
	activity_bar.setup(_loc)
	activity_bar.activity_selected.connect(_on_activity_selected)
	_root_control.add_child(activity_bar)

	# 8. Untere Ecken: Zeitsteuerung (links) & Fortschrittsanzeige (rechts)
	status_strip = StatusStrip.new()
	status_strip.set_anchors_preset(Control.PRESET_FULL_RECT)
	status_strip.setup(_loc)
	status_strip.insights_toggle_requested.connect(func() -> void: _on_nav_section_selected("goals"))
	status_strip.pause_toggle_requested.connect(func() -> void: pause_toggle_requested.emit())
	status_strip.time_scale_requested.connect(func(s: float) -> void: time_scale_requested.emit(s))
	_root_control.add_child(status_strip)

	# 9. Vollwertige Ansichten fuer obere Navigation (Entdeckungen / Archiv / Ziele / Hilfe)
	nav_views = NavigationViewsPanel.new()
	nav_views.anchor_left = 0.5
	nav_views.anchor_right = 0.5
	nav_views.anchor_top = 0.0
	nav_views.anchor_bottom = 1.0
	nav_views.offset_left = -460
	nav_views.offset_right = 460
	nav_views.offset_top = 66
	nav_views.offset_bottom = -92
	nav_views.setup(_loc, _engine)
	nav_views.close_requested.connect(func() -> void:
		top_bar.set_active_nav("journey")
		goal_tracker.visible = true
		tool_bar.visible = true
		world_overlay.visible = true
		if _engine != null and _engine.state.selected_instance_id != "" and _engine.state.instances.has(_engine.state.selected_instance_id):
			focus_panel.visible = true
	)
	nav_views.focus_instance_requested.connect(func(id: String) -> void: focus_target_requested.emit(id))
	nav_views.toggle_bookmark_requested.connect(func(ev_id: String) -> void: toggle_event_bookmark_requested.emit(ev_id))
	_root_control.add_child(nav_views)

	# Kompatibilitaets-Aliase fuer Tests, die _insights_panel / _chronicle_panel / left_rail pruefen
	_insights_panel = nav_views
	_chronicle_panel = nav_views
	left_rail = LeftToolRail.new()
	left_rail.visible = false
	left_rail.setup(_loc)
	_root_control.add_child(left_rail)

	# 10. Spielstaende (Multi-Slot) & Einstellungen (zentrierte Glas-Overlays)
	save_slots_panel = SaveSlotsPanel.new()
	save_slots_panel.anchor_left = 0.5
	save_slots_panel.anchor_right = 0.5
	save_slots_panel.anchor_top = 0.5
	save_slots_panel.anchor_bottom = 0.5
	save_slots_panel.offset_left = -255
	save_slots_panel.offset_right = 255
	save_slots_panel.offset_top = -225
	save_slots_panel.offset_bottom = 225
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
	settings_panel.offset_left = -255
	settings_panel.offset_right = 255
	settings_panel.offset_top = -260
	settings_panel.offset_bottom = 260
	if _settings != null:
		settings_panel.setup(_loc, _settings)
	_root_control.add_child(settings_panel)

	# 11. Situatives Toast-Banner oben mittig
	_toast_panel = PanelContainer.new()
	_toast_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_glass_card_style(12, UiThemeFactory.BORDER_ACTIVE, Color(0.036, 0.056, 0.165, 0.92)))
	_toast_panel.anchor_left = 0.5
	_toast_panel.anchor_right = 0.5
	_toast_panel.anchor_top = 0.0
	_toast_panel.offset_left = -275
	_toast_panel.offset_right = 275
	_toast_panel.offset_top = 64
	_toast_panel.offset_bottom = 104
	_toast_panel.visible = false
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root_control.add_child(_toast_panel)

	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	_toast_panel.add_child(_toast_label)

	# 12. Atmosphaerisches Intro-Overlay (THE SILENCE)
	_build_intro_overlay()
	get_viewport().size_changed.connect(_update_responsive_layout)
	_update_responsive_layout()
	refresh_all_texts()


func _update_responsive_layout() -> void:
	var vp := get_viewport()
	if vp == null or focus_panel == null:
		return
	var w := vp.get_visible_rect().size.x
	if w < 1420.0:
		focus_panel.offset_bottom = -162
		focus_panel.offset_left = -336
	else:
		focus_panel.offset_bottom = -82
		focus_panel.offset_left = -362


func _build_intro_overlay() -> void:
	_intro_overlay = PanelContainer.new()
	_intro_overlay.add_theme_stylebox_override("panel", UiThemeFactory.create_glass_card_style(16, UiThemeFactory.BORDER_ACTIVE, Color(0.024, 0.034, 0.105, 0.90)))
	_intro_overlay.anchor_left = 0.5
	_intro_overlay.anchor_right = 0.5
	_intro_overlay.anchor_top = 1.0
	_intro_overlay.anchor_bottom = 1.0
	_intro_overlay.offset_left = -310
	_intro_overlay.offset_right = 310
	_intro_overlay.offset_top = -275
	_intro_overlay.offset_bottom = -168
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
	_intro_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_GOLD)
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


func _build_onboarding_whisper() -> void:
	# Dezenter Zusatzhinweis direkt unterhalb der Zielkarte (nur wenn aktiv & keine Seitendrawer offen)
	_onboarding_panel = PanelContainer.new()
	_onboarding_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(11, UiThemeFactory.BORDER_SUBTLE, Color(0.034, 0.048, 0.135, 0.84), false))
	_onboarding_panel.anchor_left = 0.0
	_onboarding_panel.anchor_top = 0.0
	_onboarding_panel.offset_left = 18
	_onboarding_panel.offset_top = 234
	_onboarding_panel.offset_right = 338
	_onboarding_panel.offset_bottom = 322
	_onboarding_panel.visible = false
	_root_control.add_child(_onboarding_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	_onboarding_panel.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)

	_onboarding_title = Label.new()
	_onboarding_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_onboarding_title.add_theme_font_size_override("font_size", 12)
	_onboarding_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hdr.add_child(_onboarding_title)

	_btn_onboarding_skip = Button.new()
	_btn_onboarding_skip.flat = true
	_btn_onboarding_skip.add_theme_font_size_override("font_size", 10)
	_btn_onboarding_skip.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	_btn_onboarding_skip.pressed.connect(func() -> void: onboarding_dismiss_requested.emit())
	hdr.add_child(_btn_onboarding_skip)

	_onboarding_body = Label.new()
	_onboarding_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_onboarding_body.add_theme_font_size_override("font_size", 11)
	_onboarding_body.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	v.add_child(_onboarding_body)


func _build_activity_info_panel() -> void:
	_activity_info_panel = PanelContainer.new()
	_activity_info_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_glass_card_style(12, UiThemeFactory.BORDER_VIOLET, Color(0.036, 0.048, 0.145, 0.94)))
	_activity_info_panel.anchor_left = 0.5
	_activity_info_panel.anchor_right = 0.5
	_activity_info_panel.anchor_top = 1.0
	_activity_info_panel.anchor_bottom = 1.0
	_activity_info_panel.offset_left = -245
	_activity_info_panel.offset_right = 245
	_activity_info_panel.offset_top = -275
	_activity_info_panel.offset_bottom = -164
	_activity_info_panel.visible = false
	_root_control.add_child(_activity_info_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	_activity_info_panel.add_child(v)

	var hdr := HBoxContainer.new()
	v.add_child(hdr)

	_activity_info_title = Label.new()
	_activity_info_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_activity_info_title.add_theme_font_size_override("font_size", 14)
	_activity_info_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
	hdr.add_child(_activity_info_title)

	var close_b := Button.new()
	close_b.text = "✕"
	close_b.custom_minimum_size = Vector2(26, 24)
	close_b.pressed.connect(hide_activity_info)
	UiThemeFactory.style_button(close_b, false, 5)
	hdr.add_child(close_b)

	_activity_info_desc = Label.new()
	_activity_info_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_activity_info_desc.add_theme_font_size_override("font_size", 12)
	_activity_info_desc.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	v.add_child(_activity_info_desc)

	_activity_info_hint = Label.new()
	_activity_info_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_activity_info_hint.add_theme_font_size_override("font_size", 11)
	_activity_info_hint.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	v.add_child(_activity_info_hint)


func start_intro_sequence() -> void:
	_intro_active = true
	_intro_beat_idx = 0
	_intro_beat_timer = 0.0
	_apply_intro_beat(0)
	_intro_overlay.visible = true
	_onboarding_panel.visible = false
	clear_toast()


func finish_intro_sequence() -> void:
	if not _intro_active:
		return
	_intro_active = false
	_intro_overlay.visible = false
	intro_finished.emit()
	_refresh_onboarding_whisper()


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


func _on_nav_section_selected(section_id: String) -> void:
	hide_activity_info()
	save_slots_panel.visible = false
	settings_panel.visible = false
	top_bar.set_active_nav(section_id)
	if section_id == "journey":
		nav_views.visible = false
		nav_views._current_view = ""
		goal_tracker.visible = true
		tool_bar.visible = true
		world_overlay.visible = true
		if _engine != null and _engine.state.selected_instance_id != "" and _engine.state.instances.has(_engine.state.selected_instance_id):
			focus_panel.visible = true
	else:
		clear_toast()
		activity_workspace.close_workspace()
		goal_tracker.visible = false
		tool_bar.visible = false
		world_overlay.visible = false
		focus_panel.visible = false
		nav_views.open_view(section_id)
	nav_section_selected.emit(section_id)
	_refresh_onboarding_whisper()


func _toggle_nav_view(view_id: String) -> void:
	if nav_views.visible and nav_views.get_current_view() == view_id:
		_on_nav_section_selected("journey")
	else:
		_on_nav_section_selected(view_id)


func _toggle_save_slots() -> void:
	var will_open := not save_slots_panel.visible
	settings_panel.visible = false
	nav_views.visible = false
	top_bar.set_active_nav("journey")
	save_slots_panel.visible = will_open
	if will_open:
		save_slots_opened.emit()


func _toggle_settings() -> void:
	_toggle_settings_panel()


func _toggle_settings_panel() -> void:
	var will_open := not settings_panel.visible
	save_slots_panel.visible = false
	nav_views.visible = false
	top_bar.set_active_nav("journey")
	settings_panel.visible = will_open
	if will_open:
		settings_panel.rebuild()


func _toggle_chronicle() -> void:
	_toggle_nav_view("archive")


func set_insights_panel_visible(vis: bool) -> void:
	if vis:
		_on_nav_section_selected("discoveries")
	else:
		_on_nav_section_selected("journey")


func set_journal_tab(tab_id: String) -> void:
	if tab_id == "journey" or tab_id == "questions":
		_on_nav_section_selected("goals")
	else:
		_on_nav_section_selected("discoveries")


func set_chronicle_filter(filter_id: String) -> void:
	nav_views.set_chronicle_filter(filter_id)


func _on_activity_selected(activity_id: String) -> void:
	if not activity_bar.is_activity_unlocked(activity_id):
		show_activity_info(activity_id)
		return

	hide_activity_info()
	if nav_views.visible:
		_on_nav_section_selected("journey")

	activity_bar.set_active_activity(activity_id)
	left_rail.set_active_activity(activity_id)

	match activity_id:
		"observe":
			if activity_workspace.visible and activity_workspace.get_mode() == "observe":
				activity_workspace.close_workspace()
			else:
				activity_workspace.open_mode("observe")
		"investigate":
			activity_workspace.close_workspace()
			tool_bar.set_active_tool("scanner")
			tool_selected.emit("scanner")
			if focus_panel.visible:
				focus_panel.set_inspection_expanded(true)
			elif _engine.state.selected_instance_id != "":
				focus_panel.show_instance(_engine.state.selected_instance_id)
				focus_panel.set_inspection_expanded(true)
			else:
				show_toast(_loc.tr_key("ACT_HINT_INVESTIGATE"), 2.8)
		"experiment":
			activity_workspace.open_mode("experiment")
		"influence":
			activity_workspace.close_workspace()
			tool_bar.set_active_tool("impulse")
			tool_selected.emit("impulse")
			if focus_panel.visible:
				focus_panel.set_influence_open(true)
			elif _engine.state.selected_instance_id != "":
				focus_panel.show_instance(_engine.state.selected_instance_id)
				focus_panel.set_influence_open(true)
			else:
				show_toast(_loc.tr_key("ACT_HINT_INFLUENCE"), 2.8)
		"shape":
			if tool_bar.is_tool_unlocked("link_generator"):
				tool_bar.set_active_tool("link_generator")
			activity_workspace.open_mode("shape")
		"sustain":
			if tool_bar.is_tool_unlocked("stabilizer"):
				tool_bar.set_active_tool("stabilizer")
			activity_workspace.open_mode("sustain")
		"expand":
			activity_workspace.open_mode("expand")
	_refresh_onboarding_whisper()


func _on_focus_activity_shortcut(activity_id: String, _instance_id: String) -> void:
	_on_activity_selected(activity_id)


func _on_locked_tool_clicked(tool_id: String) -> void:
	var spec := ToolSystem.get_tool_spec(tool_id)
	if spec.is_empty():
		return
	show_toast("%s – %s" % [_loc.tr_key(String(spec["name_key"])), _loc.tr_key(String(spec["unlock_key"]))], 3.4)
	locked_tool_clicked.emit(tool_id)


func _on_locked_context_action(_action_id: String, unlock_key: String) -> void:
	show_toast(_loc.tr_key(unlock_key), 3.2)


func show_activity_info(activity_id: String) -> void:
	var spec := ActivityBar.get_activity_spec(activity_id)
	if spec.is_empty():
		return
	_activity_info_current_id = activity_id
	_activity_info_title.text = _loc.tr_key(String(spec["key"]))
	_activity_info_desc.text = _loc.tr_key(String(spec["desc_key"]))
	_activity_info_hint.text = _loc.tr_key(String(spec["unlock_key"]))
	_activity_info_panel.visible = true


func hide_activity_info() -> void:
	_activity_info_current_id = ""
	if _activity_info_panel != null:
		_activity_info_panel.visible = false


func show_toast(message: String, duration: float = 3.2, highlight: bool = false) -> void:
	_toast_label.text = message
	_toast_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_GOLD if highlight else UiThemeFactory.TEXT_PRIMARY)
	_toast_panel.visible = true
	_toast_timer = duration


func clear_toast() -> void:
	_toast_timer = 0.0
	if _toast_panel != null:
		_toast_panel.visible = false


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


func _refresh_onboarding_whisper() -> void:
	if _engine == null or _onboarding_panel == null:
		return
	if _intro_active or nav_views.visible or activity_workspace.visible or _engine.state.onboarding_dismissed:
		_onboarding_panel.visible = false
		return

	var step := _engine.get_current_onboarding_step()
	if step != "completed":
		var info := TutorialJourneySystem.get_step_info(step)
		if info.is_empty():
			_onboarding_panel.visible = false
			return
		_onboarding_title.text = "✦  [%d/%d] %s" % [int(info["index"]), int(info.get("total", 5)), _loc.tr_key(String(info["title_key"]))]
		_onboarding_body.text = _loc.tr_key(String(info["body_key"]))
		_btn_onboarding_skip.text = _loc.tr_key("ONBOARD_DISMISS")
		_onboarding_panel.visible = true
		return

	if _hints_enabled:
		var hint := TutorialJourneySystem.get_contextual_hint(_engine.state, _engine.state.selected_instance_id, _hints_enabled)
		if not hint.is_empty():
			_onboarding_title.text = "◎  " + _loc.tr_key(String(hint["title_key"]))
			_onboarding_body.text = _loc.tr_key(String(hint["body_key"]))
			_btn_onboarding_skip.text = _loc.tr_key("ONBOARD_DISMISS")
			_onboarding_panel.visible = true
			return

	_onboarding_panel.visible = false


func is_pointer_over_ui() -> bool:
	var vp := get_viewport()
	if vp == null:
		return false
	var hovered := vp.gui_get_hovered_control()
	return hovered != null


func update_camera_scale(distance: float) -> void:
	_camera_distance = distance


func apply_ui_settings(hints_enabled: bool, large_text: bool, audio_enabled: bool) -> void:
	_hints_enabled = hints_enabled
	if _root_control != null and _root_control.theme != null:
		_root_control.theme.default_font_size = 15 if large_text else 13
	if top_bar != null:
		top_bar.set_audio_button_state(audio_enabled)
	if world_overlay != null:
		world_overlay.set_legend_visible(hints_enabled)
	_refresh_onboarding_whisper()


func sync_from_engine() -> void:
	top_bar.update_state(
		_engine.state.active_perspective,
		_engine.state.is_paused,
		_engine.state.time_scale,
		_engine.state.sim_time
	)
	status_strip.update_time_controls(_engine.state.is_paused, _engine.state.time_scale)
	status_strip.update_metrics(_engine.get_summary_metrics())
	goal_tracker.update_from_state(_engine.state)
	tool_bar.sync_from_state(_engine.state)
	activity_bar.sync_unlocked_activities(_engine.state)
	left_rail.sync_unlocked_activities(_engine.state)
	world_overlay.sync_from_state()
	_refresh_onboarding_whisper()
	if focus_panel.visible:
		focus_panel.refresh_content()
	if activity_workspace.visible:
		activity_workspace.refresh_content()
	if nav_views.visible:
		nav_views.refresh_content()


func refresh_all_texts() -> void:
	top_bar.refresh_texts()
	goal_tracker.update_from_state(_engine.state, true)
	tool_bar.refresh_texts()
	activity_bar.refresh_texts()
	left_rail.refresh_texts()
	status_strip.refresh_texts()
	focus_panel.refresh_texts()
	world_overlay.refresh_texts()
	save_slots_panel.refresh_texts()
	if settings_panel.visible:
		settings_panel.rebuild()
	_refresh_onboarding_whisper()
	if _intro_active:
		_apply_intro_beat(_intro_beat_idx)
	if activity_workspace.visible:
		activity_workspace.refresh_content(true)
	if nav_views.visible:
		nav_views.refresh_content(true)
	if _activity_info_panel.visible and _activity_info_current_id != "":
		show_activity_info(_activity_info_current_id)
