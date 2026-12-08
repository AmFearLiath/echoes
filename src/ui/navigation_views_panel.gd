class_name NavigationViewsPanel
extends PanelContainer

## Vollwertige, funktionale Ansichten fuer die obere Hauptnavigation:
## - "discoveries": Entdeckungen (Phänomen-Atlas + alle 12 Erkenntnisse mit Wissensstufen & Klick-Fokus)
## - "archive":     Archiv (Filterbare, kausale Ereignis-Chronik inkl. Lesezeichen & Klick-Fokus)
## - "goals":       Ziele (Alle Spielziele mit Schritten, Forschungsfragen & 6-Phasen-Reise)
## - "help":        Hilfe (Steuerung, Werkzeuge, Direktinteraktionen & die 7 Aktivitaetsbereiche)

signal close_requested()
signal focus_instance_requested(instance_id: String)
signal toggle_bookmark_requested(event_id: String)

var _loc: LocalizationService
var _engine: SimulationEngine
var _current_view: String = ""
var _chronicle_filter: String = "all"
var _last_signature: String = ""

var _title_icon: CosmicIcon
var _title_lbl: Label
var _sub_lbl: Label
var _btn_back: Button
var _body_box: VBoxContainer


func setup(loc: LocalizationService, engine: SimulationEngine) -> void:
	_loc = loc
	_engine = engine
	add_theme_stylebox_override("panel", UiThemeFactory.create_glass_card_style(16, UiThemeFactory.BORDER_ACTIVE, Color(0.024, 0.032, 0.098, 0.94)))
	visible = false

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	add_child(root)

	# Kopfzeile
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root.add_child(hdr)

	_title_icon = CosmicIcon.new("book_discoveries", Vector2(24, 24), UiThemeFactory.TEXT_CYAN)
	hdr.add_child(_title_icon)

	var t_v := VBoxContainer.new()
	t_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_v.add_theme_constant_override("separation", 2)
	hdr.add_child(t_v)

	_title_lbl = Label.new()
	_title_lbl.add_theme_font_size_override("font_size", 19)
	_title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	t_v.add_child(_title_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_lbl.add_theme_font_size_override("font_size", 12)
	_sub_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	t_v.add_child(_sub_lbl)

	_btn_back = Button.new()
	_btn_back.custom_minimum_size = Vector2(180, 34)
	_btn_back.pressed.connect(func() -> void: close_view())
	UiThemeFactory.style_button(_btn_back, true, 9)
	hdr.add_child(_btn_back)

	root.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_body_box = VBoxContainer.new()
	_body_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_body_box)


func open_view(view_id: String) -> void:
	_current_view = view_id
	visible = view_id != ""
	_last_signature = ""
	refresh_content(true)


func close_view() -> void:
	_current_view = ""
	visible = false
	close_requested.emit()


func get_current_view() -> String:
	return _current_view


func set_chronicle_filter(filter_id: String) -> void:
	_chronicle_filter = filter_id
	_last_signature = ""
	refresh_content(true)


func refresh_content(force: bool = false) -> void:
	if not visible or _engine == null or _loc == null or _current_view == "":
		return

	var sig := "%s|%s|%d|%d|%d|%s" % [
		_current_view,
		_loc.get_locale(),
		_engine.state.instances.size(),
		_engine.state.insights.size(),
		_engine.state.history.size(),
		_chronicle_filter,
	]
	if not force and sig == _last_signature:
		return
	_last_signature = sig

	_btn_back.text = _loc.tr_key("VIEW_BACK_TO_UNIVERSE")
	for c in _body_box.get_children():
		c.queue_free()

	match _current_view:
		"discoveries":
			_title_icon.set_icon("book_discoveries", UiThemeFactory.TEXT_CYAN)
			_title_lbl.text = "%s (%d/%d)" % [_loc.tr_key("NAV_DISCOVERIES"), _engine.state.insights.size(), InsightSystem.get_total_insight_count()]
			_sub_lbl.text = _loc.tr_key("VIEW_DISCOVERIES_SUB")
			_build_discoveries_view()
		"archive":
			_title_icon.set_icon("archive_scroll", UiThemeFactory.TEXT_CYAN)
			_title_lbl.text = _loc.tr_key("NAV_ARCHIVE")
			_sub_lbl.text = _loc.tr_key("VIEW_ARCHIVE_SUB")
			_build_archive_view()
		"goals":
			_title_icon.set_icon("goals_nodes", UiThemeFactory.TEXT_GOLD)
			_title_lbl.text = "%s · %d %%" % [_loc.tr_key("NAV_GOALS"), GoalSystem.compute_progress_percent(_engine.state)]
			_sub_lbl.text = _loc.tr_key("VIEW_GOALS_SUB")
			_build_goals_view()
		"help":
			_title_icon.set_icon("help_question", UiThemeFactory.TEXT_CYAN)
			_title_lbl.text = _loc.tr_key("VIEW_HELP_TITLE")
			_sub_lbl.text = _loc.tr_key("VIEW_HELP_SUB")
			_build_help_view()


func _build_discoveries_view() -> void:
	# 1. Entdeckte Phaenomene (klickbar zum Fokussieren!)
	_add_section_header(_loc.tr_key("VIEW_DISCOVERIES_PHENOMENA"))
	var phen_grid := GridContainer.new()
	phen_grid.columns = 3
	phen_grid.add_theme_constant_override("h_separation", 8)
	phen_grid.add_theme_constant_override("v_separation", 8)
	_body_box.add_child(phen_grid)

	for inst_id in _engine.state.get_sorted_instance_ids():
		var inst := _engine.state.get_instance(inst_id)
		var def_d := _engine.definitions.get_definition(inst.definition_id)
		var profile := VisualProfileRegistry.resolve_profile_id(def_d)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_SUBTLE, Color(0.042, 0.056, 0.150, 0.88), false))
		phen_grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 5)
		card.add_child(cv)

		var mini := ManifestationPortraitBanner.new(profile, true, ToolSystem.get_evolution_stage(inst, _engine.state))
		mini.custom_minimum_size = Vector2(0, 56)
		cv.add_child(mini)

		var n_lbl := Label.new()
		n_lbl.text = _loc.tr_key(String(def_d.get("name_key", "")))
		n_lbl.add_theme_font_size_override("font_size", 13)
		n_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		cv.add_child(n_lbl)

		var d_lbl := Label.new()
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d_lbl.text = UniverseInterpreter.describe_manifestation_overview(inst, _engine.state, _engine.definitions, _loc)
		d_lbl.add_theme_font_size_override("font_size", 11)
		d_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		cv.add_child(d_lbl)

		var focus_btn := Button.new()
		focus_btn.text = _loc.tr_key("ACTIVITY_OBSERVE")
		focus_btn.pressed.connect(func() -> void:
			close_view()
			focus_instance_requested.emit(inst_id)
		)
		UiThemeFactory.style_button(focus_btn, false, 7)
		cv.add_child(focus_btn)

	# 2. Alle 12 Erkenntnisse (freigeschaltet + Ausblick)
	_add_section_header(_loc.tr_key("VIEW_DISCOVERIES_INSIGHTS"))
	var ins_grid := GridContainer.new()
	ins_grid.columns = 2
	ins_grid.add_theme_constant_override("h_separation", 8)
	ins_grid.add_theme_constant_override("v_separation", 8)
	_body_box.add_child(ins_grid)

	for def_entry in InsightSystem.INSIGHT_CATALOG:
		var ins_id := String(def_entry.get("id", ""))
		var unlocked := _engine.state.has_insight(ins_id)
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var border := UiThemeFactory.BORDER_ACTIVE if unlocked else Color(0.24, 0.30, 0.50, 0.36)
		var bg := Color(0.052, 0.082, 0.20, 0.90) if unlocked else Color(0.028, 0.036, 0.095, 0.65)
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, border, bg, false))
		ins_grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var top := HBoxContainer.new()
		cv.add_child(top)

		var tl := Label.new()
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.text = _loc.tr_key(String(def_entry.get("title_key", ""))) if unlocked else "◇  ???"
		tl.add_theme_font_size_override("font_size", 12)
		tl.add_theme_color_override("font_color", UiThemeFactory.TEXT_GOLD if unlocked else UiThemeFactory.TEXT_MUTED)
		top.add_child(tl)

		if unlocked:
			var stg := String(_engine.state.insights[ins_id].get("knowledge_stage", "understood"))
			var sl := Label.new()
			sl.text = _loc.tr_key("KNOWLEDGE_STAGE_%s" % stg.to_upper())
			sl.add_theme_font_size_override("font_size", 10)
			sl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
			top.add_child(sl)

		var body := Label.new()
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_theme_font_size_override("font_size", 11)
		body.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY if unlocked else UiThemeFactory.TEXT_MUTED)
		body.text = _loc.tr_key(String(def_entry.get("desc_key", ""))) if unlocked else _loc.tr_key(String(def_entry.get("unlocks_key", "")))
		cv.add_child(body)


func _build_archive_view() -> void:
	var filter_row := HFlowContainer.new()
	filter_row.add_theme_constant_override("h_separation", 6)
	filter_row.add_theme_constant_override("v_separation", 6)
	_body_box.add_child(filter_row)

	var filters := [
		{"id": "all", "key": "CHRON_FILTER_ALL"},
		{"id": "autonomous", "key": "CHRON_FILTER_AUTO"},
		{"id": "player", "key": "CHRON_FILTER_PLAYER"},
		{"id": "resonance", "key": "CHRON_FILTER_RES"},
		{"id": "energy", "key": "CHRON_FILTER_ENERGY"},
		{"id": "insight", "key": "CHRON_FILTER_INSIGHT"},
		{"id": "bookmarked", "key": "CHRON_FILTER_MARKED"},
	]
	for f in filters:
		var fid := String(f["id"])
		var btn := Button.new()
		btn.text = _loc.tr_key(String(f["key"]))
		btn.pressed.connect(func() -> void: set_chronicle_filter(fid))
		UiThemeFactory.style_button(btn, _chronicle_filter == fid, 7)
		filter_row.add_child(btn)

	var events := EventChronicleSystem.query_events(_engine.state, _chronicle_filter, "", false, 45)
	if events.is_empty():
		var emp := Label.new()
		emp.text = _loc.tr_key("HIST_NONE")
		emp.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		_body_box.add_child(emp)
		return

	for ev in events:
		var ev_id := String(ev.get("event_id", ""))
		var inst_id := String(ev.get("instance_id", ""))
		var origin := String(ev.get("origin", "autonomous"))
		var marked := bool(ev.get("bookmarked", false))
		var cause_id := String(ev.get("caused_by_event_id", ""))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(9, UiThemeFactory.BORDER_SUBTLE, Color(0.038, 0.052, 0.135, 0.88), false))
		_body_box.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var tv := VBoxContainer.new()
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.add_theme_constant_override("separation", 2)
		row.add_child(tv)

		var badge_key := "CHRON_BADGE_PLAYER" if origin == "player" else ("CHRON_BADGE_INSIGHT" if origin == "insight" else "CHRON_BADGE_AUTO")
		var col := UiThemeFactory.TEXT_CYAN if origin == "player" else (UiThemeFactory.TEXT_GOLD if origin == "insight" else UiThemeFactory.TEXT_PRIMARY)

		var main_l := Label.new()
		main_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		main_l.add_theme_font_size_override("font_size", 12)
		main_l.add_theme_color_override("font_color", col)
		main_l.text = "[%s s] %s %s" % [
			_loc.format_decimal(float(ev.get("sim_time", 0.0)), 1),
			_loc.tr_key(badge_key),
			UniverseInterpreter.format_event_text(ev, _engine.state, _engine.definitions, _loc, false),
		]
		tv.add_child(main_l)

		if cause_id != "":
			var cl := Label.new()
			cl.text = _loc.tr_key("CHRON_CAUSAL_LINK", [cause_id])
			cl.add_theme_font_size_override("font_size", 10)
			cl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
			tv.add_child(cl)

		if inst_id != "" and _engine.state.instances.has(inst_id):
			var jump := Button.new()
			jump.text = "◉"
			jump.custom_minimum_size = Vector2(30, 28)
			jump.tooltip_text = _loc.tr_key("CHRON_JUMP_HINT")
			jump.pressed.connect(func() -> void:
				close_view()
				focus_instance_requested.emit(inst_id)
			)
			UiThemeFactory.style_button(jump, false, 6)
			row.add_child(jump)

		var bm := Button.new()
		bm.text = "★" if marked else "☆"
		bm.custom_minimum_size = Vector2(30, 28)
		bm.pressed.connect(func() -> void:
			toggle_bookmark_requested.emit(ev_id)
			_last_signature = ""
			refresh_content(true)
		)
		UiThemeFactory.style_button(bm, marked, 6)
		row.add_child(bm)


func _build_goals_view() -> void:
	# 1. Aktive & abgeschlossene Spielziele
	_add_section_header(_loc.tr_key("VIEW_GOALS_SECTION_ACTIVE"))
	var goals := GoalSystem.evaluate_all_goals(_engine.state)
	var active_goal := GoalSystem.get_active_goal(_engine.state)
	var active_id := String(active_goal.get("id", ""))

	for g in goals:
		var gid := String(g["id"])
		var done := bool(g["completed"])
		var is_cur := gid == active_id and not done
		var card := PanelContainer.new()
		var border := UiThemeFactory.BORDER_ACTIVE if is_cur else (Color(0.32, 0.86, 0.72, 0.60) if done else UiThemeFactory.BORDER_SUBTLE)
		var bg := Color(0.056, 0.088, 0.22, 0.92) if is_cur else Color(0.036, 0.048, 0.13, 0.84)
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(11, border, bg, false))
		_body_box.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 5)
		card.add_child(cv)

		var th := HBoxContainer.new()
		cv.add_child(th)

		var tl := Label.new()
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.text = ("✓  " if done else ("✦  " if is_cur else "◇  ")) + _loc.tr_key(String(g["title_key"]))
		tl.add_theme_font_size_override("font_size", 14)
		tl.add_theme_color_override("font_color", UiThemeFactory.TEXT_TEAL if done else (UiThemeFactory.TEXT_GOLD if is_cur else UiThemeFactory.TEXT_SECONDARY))
		th.add_child(tl)

		var cnt := Label.new()
		cnt.text = "%d / %d" % [int(g["done_count"]), int(g["total_count"])]
		cnt.add_theme_font_size_override("font_size", 11)
		cnt.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		th.add_child(cnt)

		var dl := Label.new()
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.text = _loc.tr_key(String(g["desc_key"]))
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		cv.add_child(dl)

		for st in g["steps"]:
			var s_done := bool(st["done"])
			var s_row := HBoxContainer.new()
			s_row.add_theme_constant_override("separation", 7)
			cv.add_child(s_row)

			var ic := CosmicIcon.new("check_circle" if s_done else "empty_circle", Vector2(14, 14), UiThemeFactory.TEXT_TEAL if s_done else UiThemeFactory.TEXT_MUTED)
			s_row.add_child(ic)

			var sl := Label.new()
			sl.text = _loc.tr_key(String(st["label_key"]))
			sl.add_theme_font_size_override("font_size", 11)
			sl.add_theme_color_override("font_color", UiThemeFactory.TEXT_TEAL if s_done else UiThemeFactory.TEXT_PRIMARY)
			s_row.add_child(sl)

		var rew := Label.new()
		rew.text = "%s %s" % [_loc.tr_key("GOAL_REWARD_PREFIX"), _loc.tr_key(String(g["reward_key"]))]
		rew.add_theme_font_size_override("font_size", 10)
		rew.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
		cv.add_child(rew)

	# 2. Offene Forschungsfragen
	_add_section_header(_loc.tr_key("VIEW_GOALS_SECTION_RQ"))
	for spec in ResearchQuestionSystem.QUESTION_CATALOG:
		var qid := String(spec["id"])
		var rec: Dictionary = _engine.state.research_questions.get(qid, {})
		var answered := String(rec.get("status", "active")) == "answered"
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(9, UiThemeFactory.BORDER_SUBTLE, Color(0.036, 0.048, 0.125, 0.82), false))
		_body_box.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 2)
		card.add_child(cv)

		var tl := Label.new()
		tl.text = ("✓  " if answered else "◎  ") + _loc.tr_key(String(spec["title_key"]))
		tl.add_theme_font_size_override("font_size", 12)
		tl.add_theme_color_override("font_color", UiThemeFactory.TEXT_TEAL if answered else UiThemeFactory.TEXT_GOLD)
		cv.add_child(tl)

		var dl := Label.new()
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.text = _loc.tr_key(String(spec["desc_key"]))
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		cv.add_child(dl)

	# 3. 6-Phasen-Spielerreise
	_add_section_header(_loc.tr_key("VIEW_GOALS_SECTION_JOURNEY"))
	var active_phase := int(ActivityProgressionSystem.get_player_journey_phase(_engine.state).get("index", 1))
	for ph in ActivityProgressionSystem.JOURNEY_PHASES:
		var idx := int(ph["index"])
		var is_cur := idx == active_phase
		var is_done := idx < active_phase
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(9, UiThemeFactory.BORDER_ACTIVE if is_cur else UiThemeFactory.BORDER_SUBTLE, Color(0.045, 0.068, 0.175, 0.86), false))
		_body_box.add_child(card)

		var cv := VBoxContainer.new()
		card.add_child(cv)

		var tl := Label.new()
		tl.text = ("✦  " if is_cur else ("✓  " if is_done else "◇  ")) + _loc.tr_key(String(ph["title_key"]))
		tl.add_theme_font_size_override("font_size", 12)
		tl.add_theme_color_override("font_color", UiThemeFactory.TEXT_GOLD if is_cur else (UiThemeFactory.TEXT_CYAN if is_done else UiThemeFactory.TEXT_MUTED))
		cv.add_child(tl)

		var dl := Label.new()
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.text = _loc.tr_key(String(ph["desc_key"]))
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		cv.add_child(dl)


func _build_help_view() -> void:
	_add_section_header(_loc.tr_key("VIEW_HELP_SEC_CONTROLS"))
	var ctrl_card := PanelContainer.new()
	ctrl_card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_SUBTLE, Color(0.04, 0.056, 0.145, 0.86), false))
	_body_box.add_child(ctrl_card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 4)
	ctrl_card.add_child(cv)
	for line in [
		"LMB · " + _loc.tr_key("CTRL_ACTION"),
		"RMB · " + _loc.tr_key("CTRL_ROTATE"),
		"Scroll · " + _loc.tr_key("CTRL_ZOOM"),
		"W A S D · " + _loc.tr_key("CTRL_MOVE"),
		"Shift · " + _loc.tr_key("CTRL_FAST"),
		"Space · " + _loc.tr_key("BTN_PAUSE"),
	]:
		var l := Label.new()
		l.text = line
		l.add_theme_font_size_override("font_size", 12)
		l.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		cv.add_child(l)

	_add_section_header(_loc.tr_key("VIEW_HELP_SEC_TOOLS"))
	for spec in ToolSystem.TOOLS:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(9, UiThemeFactory.BORDER_SUBTLE, Color(0.038, 0.052, 0.135, 0.84), false))
		_body_box.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		row.add_child(CosmicIcon.new(String(spec["icon"]), Vector2(22, 22), Color(spec["accent"])))
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(v)
		var tl := Label.new()
		tl.text = _loc.tr_key(String(spec["name_key"]))
		tl.add_theme_font_size_override("font_size", 12)
		tl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		v.add_child(tl)
		var dl := Label.new()
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.text = _loc.tr_key(String(spec["desc_key"]))
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		v.add_child(dl)

	_add_section_header(_loc.tr_key("VIEW_HELP_SEC_ACTIVITIES"))
	for act in ActivityBar.ACTIVITIES:
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(9, UiThemeFactory.BORDER_SUBTLE, Color(0.038, 0.052, 0.135, 0.84), false))
		_body_box.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		row.add_child(CosmicIcon.new(String(act["icon"]), Vector2(20, 20), UiThemeFactory.TEXT_PRIMARY))
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(v)
		var tl := Label.new()
		tl.text = _loc.tr_key(String(act["key"]))
		tl.add_theme_font_size_override("font_size", 12)
		tl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		v.add_child(tl)
		var dl := Label.new()
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.text = _loc.tr_key(String(act["desc_key"]))
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		v.add_child(dl)


func _add_section_header(title: String) -> void:
	var lbl := Label.new()
	lbl.text = title
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	_body_box.add_child(lbl)
