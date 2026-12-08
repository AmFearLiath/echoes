class_name ActivityWorkspacePanel
extends PanelContainer

## Kompakter, weltfreundlicher Arbeitsbereich links fuer die spielbaren Aktivitaetsbereiche
## (Beobachten-Radar, Experimentieren, Gestalten, Erhalten, Erweitern) in P1.3.
## Haelt den zentralen 3D-Kosmos frei und veraendert niemals Simulationswerte direkt.

signal close_requested()
signal focus_instance_requested(instance_id: String)
signal toggle_mark_requested(instance_id: String)
signal experiment_requested(subject_id: String, partner_id: String, hypothesis_id: String, target_freq: float)
signal shape_align_requested(source_id: String, target_id: String)
signal shape_condense_requested(donor_id: String)
signal stabilize_requested(instance_id: String)
signal expand_sector_requested()

var _loc: LocalizationService
var _engine: SimulationEngine
var _active_mode: String = ""

var _title_lbl: Label
var _subtitle_lbl: Label
var _body_box: VBoxContainer
var _last_signature: String = ""

# Zustand fuer Experiment- & Gestalten-Auswahl
var _exp_subject_id: String = ""
var _exp_partner_id: String = ""
var _exp_hyp_id: String = "hyp_strengthen_resonance"
var _exp_target_freq: float = 0.625


func setup(loc: LocalizationService, engine: SimulationEngine) -> void:
	_loc = loc
	_engine = engine
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(12, UiThemeFactory.BORDER_ACTIVE, Color(0.032, 0.048, 0.135, 0.94)))
	visible = false

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	add_child(root)

	var hdr := HBoxContainer.new()
	root.add_child(hdr)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 15)
	_title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hdr.add_child(_title_lbl)

	var btn_close := Button.new()
	btn_close.text = "✕"
	btn_close.custom_minimum_size = Vector2(26, 24)
	btn_close.pressed.connect(func() -> void:
		visible = false
		_active_mode = ""
		close_requested.emit()
	)
	UiThemeFactory.style_button(btn_close, false, 5)
	hdr.add_child(btn_close)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_lbl.add_theme_font_size_override("font_size", 11)
	_subtitle_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	root.add_child(_subtitle_lbl)

	root.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_body_box = VBoxContainer.new()
	_body_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_body_box)


func open_mode(mode_id: String, preferred_instance_id: String = "") -> void:
	_active_mode = mode_id
	if preferred_instance_id != "" and _engine.state.instances.has(preferred_instance_id):
		_exp_subject_id = preferred_instance_id
	_ensure_valid_selections()
	visible = true
	_last_signature = ""
	refresh_content(true)


func close_workspace() -> void:
	visible = false
	_active_mode = ""


func get_active_mode() -> String:
	return _active_mode


func _ensure_valid_selections() -> void:
	if _engine == null or _engine.state == null:
		return
	var ids := _engine.state.get_sorted_instance_ids()
	if ids.is_empty():
		_exp_subject_id = ""
		_exp_partner_id = ""
		return
	if _exp_subject_id == "" or not _engine.state.instances.has(_exp_subject_id):
		if _engine.state.selected_instance_id != "" and _engine.state.instances.has(_engine.state.selected_instance_id):
			_exp_subject_id = _engine.state.selected_instance_id
		else:
			_exp_subject_id = ids[0]
	if _exp_partner_id == "" or not _engine.state.instances.has(_exp_partner_id) or _exp_partner_id == _exp_subject_id:
		_exp_partner_id = ""
		for oid in ids:
			if oid != _exp_subject_id:
				_exp_partner_id = oid
				break
	if _exp_partner_id != "":
		var p_inst := _engine.state.get_instance(_exp_partner_id)
		if p_inst != null and _exp_hyp_id == "hyp_strengthen_resonance":
			_exp_target_freq = clampf(p_inst.frequency_hz, SimulationEngine.MIN_TUNABLE_FREQ_HZ, SimulationEngine.MAX_TUNABLE_FREQ_HZ)


func refresh_content(force: bool = false) -> void:
	if not visible or _active_mode == "" or _engine == null or _loc == null:
		return
	_ensure_valid_selections()

	var sig := "%s|%s|%d|%d|%d|%d|%d|%s|%s|%s|%.3f" % [
		_active_mode,
		_loc.get_locale(),
		_engine.state.instances.size(),
		_engine.state.relationships.size(),
		_engine.state.experiments.size(),
		_engine.state.marked_instances.size(),
		_engine.state.expanded_sectors,
		_exp_subject_id,
		_exp_partner_id,
		_exp_hyp_id,
		_exp_target_freq,
	]
	if _active_mode == "observe" or _active_mode == "sustain":
		sig += "|%d" % int(_engine.state.sim_time * 0.5)
	elif _active_mode == "experiment":
		for e in _engine.state.experiments:
			sig += "|%s" % String(e.get("outcome", ""))
	if not force and sig == _last_signature:
		return
	_last_signature = sig

	for c in _body_box.get_children():
		c.queue_free()

	match _active_mode:
		"observe":
			_build_observe_ui()
		"experiment":
			_build_experiment_ui()
		"shape":
			_build_shape_ui()
		"sustain":
			_build_sustain_ui()
		"expand":
			_build_expand_ui()


func _build_observe_ui() -> void:
	_title_lbl.text = "◉  " + _loc.tr_key("WS_OBSERVE_TITLE")
	_subtitle_lbl.text = _loc.tr_key("WS_OBSERVE_SUBTITLE")

	var ids := _engine.state.get_sorted_instance_ids()
	for id in ids:
		var inst: ManifestationInstance = _engine.state.instances[id]
		var card := _make_card(inst.stability < 0.72)
		_body_box.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var top := HBoxContainer.new()
		cv.add_child(top)
		var name_lbl := Label.new()
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_size_override("font_size", 12)
		name_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		var disp_name := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, id)
		var mark_prefix := "★ " if _engine.state.is_instance_marked(id) else ""
		name_lbl.text = mark_prefix + disp_name
		top.add_child(name_lbl)

		var st_lbl := Label.new()
		st_lbl.add_theme_font_size_override("font_size", 11)
		st_lbl.add_theme_color_override("font_color", Color(1.0, 0.56, 0.72) if inst.stability < 0.72 else UiThemeFactory.TEXT_CYAN)
		st_lbl.text = _loc.tr_key(inst.state_key)
		top.add_child(st_lbl)

		var ov := Label.new()
		ov.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ov.add_theme_font_size_override("font_size", 11)
		ov.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		ov.text = UniverseInterpreter.describe_manifestation_overview(inst, _engine.state, _engine.definitions, _loc)
		cv.add_child(ov)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		cv.add_child(row)

		var btn_focus := Button.new()
		btn_focus.text = "◎ " + _loc.tr_key("WS_JUMP_FOCUS")
		btn_focus.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cap_id := id
		btn_focus.pressed.connect(func() -> void: focus_instance_requested.emit(cap_id))
		UiThemeFactory.style_button(btn_focus, false, 5)
		row.add_child(btn_focus)

		var btn_mark := Button.new()
		var marked := _engine.state.is_instance_marked(id)
		btn_mark.text = ("★ " + _loc.tr_key("WS_UNMARK_TOGGLE")) if marked else ("☆ " + _loc.tr_key("WS_MARK_TOGGLE"))
		btn_mark.pressed.connect(func() -> void:
			toggle_mark_requested.emit(cap_id)
			refresh_content(true)
		)
		UiThemeFactory.style_button(btn_mark, marked, 5)
		row.add_child(btn_mark)

	_body_box.add_child(HSeparator.new())
	var auto_hdr := Label.new()
	auto_hdr.text = "◔  " + _loc.tr_key("WS_OBSERVE_AUTONOMOUS_HDR")
	auto_hdr.add_theme_font_size_override("font_size", 12)
	auto_hdr.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
	_body_box.add_child(auto_hdr)

	var highlights := EventChronicleSystem.get_autonomous_highlights(_engine.state, 4)
	if highlights.is_empty():
		var emp := Label.new()
		emp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		emp.add_theme_font_size_override("font_size", 11)
		emp.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		emp.text = _loc.tr_key("WS_OBSERVE_EMPTY_AUTO")
		_body_box.add_child(emp)
	else:
		for ev in highlights:
			var hl := Label.new()
			hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			hl.add_theme_font_size_override("font_size", 11)
			hl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
			hl.text = "• [%s s] %s" % [
				_loc.format_decimal(float(ev.get("sim_time", 0.0)), 1),
				UniverseInterpreter.format_event_text(ev, _engine.state, _engine.definitions, _loc, false),
			]
			_body_box.add_child(hl)


func _build_experiment_ui() -> void:
	_title_lbl.text = "△  " + _loc.tr_key("WS_EXPERIMENT_TITLE")
	_subtitle_lbl.text = _loc.tr_key("WS_EXPERIMENT_SUBTITLE")

	var ids := _engine.state.get_sorted_instance_ids()
	if ids.is_empty():
		return

	var setup_card := _make_card(false)
	_body_box.add_child(setup_card)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	setup_card.add_child(sv)

	# Subjekt-Auswahl
	var subj_row := HBoxContainer.new()
	sv.add_child(subj_row)
	var subj_lbl := Label.new()
	subj_lbl.text = _loc.tr_key("WS_EXP_SUBJECT")
	subj_lbl.custom_minimum_size = Vector2(118, 0)
	subj_lbl.add_theme_font_size_override("font_size", 11)
	subj_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	subj_row.add_child(subj_lbl)

	var subj_opt := OptionButton.new()
	subj_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sel_subj_idx := 0
	for i in range(ids.size()):
		var disp := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, ids[i])
		subj_opt.add_item(disp, i)
		if ids[i] == _exp_subject_id:
			sel_subj_idx = i
	subj_opt.select(sel_subj_idx)
	subj_opt.item_selected.connect(func(idx: int) -> void:
		if idx >= 0 and idx < ids.size():
			_exp_subject_id = ids[idx]
			refresh_content(true)
	)
	subj_row.add_child(subj_opt)

	# Vergleichspartner-Auswahl
	var part_ids: Array[String] = []
	for oid in ids:
		if oid != _exp_subject_id:
			part_ids.append(oid)
	if not part_ids.is_empty():
		var part_row := HBoxContainer.new()
		sv.add_child(part_row)
		var part_lbl := Label.new()
		part_lbl.text = _loc.tr_key("WS_EXP_PARTNER")
		part_lbl.custom_minimum_size = Vector2(118, 0)
		part_lbl.add_theme_font_size_override("font_size", 11)
		part_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		part_row.add_child(part_lbl)

		var part_opt := OptionButton.new()
		part_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sel_p_idx := 0
		for i in range(part_ids.size()):
			part_opt.add_item(UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, part_ids[i]), i)
			if part_ids[i] == _exp_partner_id:
				sel_p_idx = i
		part_opt.select(sel_p_idx)
		part_opt.item_selected.connect(func(idx: int) -> void:
			if idx >= 0 and idx < part_ids.size():
				_exp_partner_id = part_ids[idx]
				refresh_content(true)
		)
		part_row.add_child(part_opt)

	# Hypothesen-Auswahl
	var hyp_lbl := Label.new()
	hyp_lbl.text = _loc.tr_key("WS_EXP_HYPOTHESIS")
	hyp_lbl.add_theme_font_size_override("font_size", 11)
	hyp_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	sv.add_child(hyp_lbl)

	for hyp in ExperimentSystem.HYPOTHESES:
		var hid := String(hyp["id"])
		var hb := Button.new()
		hb.text = _loc.tr_key(String(hyp["title_key"]))
		hb.tooltip_text = _loc.tr_key(String(hyp["desc_key"]))
		hb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		hb.pressed.connect(func() -> void:
			_exp_hyp_id = hid
			var p_inst := _engine.state.get_instance(_exp_partner_id)
			if p_inst != null:
				if hid == "hyp_strengthen_resonance" or hid == "hyp_accelerate_flow":
					_exp_target_freq = clampf(p_inst.frequency_hz, SimulationEngine.MIN_TUNABLE_FREQ_HZ, SimulationEngine.MAX_TUNABLE_FREQ_HZ)
				else:
					_exp_target_freq = clampf(1.38 if p_inst.frequency_hz < 0.85 else 0.24, SimulationEngine.MIN_TUNABLE_FREQ_HZ, SimulationEngine.MAX_TUNABLE_FREQ_HZ)
			refresh_content(true)
		)
		UiThemeFactory.style_button(hb, hid == _exp_hyp_id, 5)
		sv.add_child(hb)

	var hyp_desc := Label.new()
	hyp_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hyp_desc.add_theme_font_size_override("font_size", 11)
	hyp_desc.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	hyp_desc.text = _loc.tr_key(String(ExperimentSystem.get_hypothesis_spec(_exp_hyp_id)["desc_key"]))
	sv.add_child(hyp_desc)

	# Testfrequenz-Regler
	var freq_row := HBoxContainer.new()
	sv.add_child(freq_row)
	var flbl := Label.new()
	flbl.text = _loc.tr_key("WS_EXP_TARGET_FREQ")
	flbl.add_theme_font_size_override("font_size", 11)
	flbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	freq_row.add_child(flbl)

	var fval := Label.new()
	fval.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fval.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fval.add_theme_font_size_override("font_size", 11)
	fval.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	fval.text = _loc.tr_key("UNIT_HZ", [_loc.format_decimal(_exp_target_freq, 3)])
	freq_row.add_child(fval)

	var fslider := HSlider.new()
	fslider.min_value = SimulationEngine.MIN_TUNABLE_FREQ_HZ
	fslider.max_value = SimulationEngine.MAX_TUNABLE_FREQ_HZ
	fslider.step = 0.01
	fslider.value = _exp_target_freq
	fslider.value_changed.connect(func(v: float) -> void:
		_exp_target_freq = v
		fval.text = _loc.tr_key("UNIT_HZ", [_loc.format_decimal(v, 3)])
	)
	sv.add_child(fslider)

	var run_btn := Button.new()
	run_btn.text = _loc.tr_key("WS_EXP_RUN")
	run_btn.pressed.connect(func() -> void:
		experiment_requested.emit(_exp_subject_id, _exp_partner_id, _exp_hyp_id, _exp_target_freq)
		refresh_content(true)
	)
	UiThemeFactory.style_button(run_btn, true, 6)
	sv.add_child(run_btn)

	# Versuchsprotokoll (Vorher -> Nachher)
	var log_hdr := Label.new()
	log_hdr.text = "✦  " + _loc.tr_key("WS_EXP_LOG_HDR")
	log_hdr.add_theme_font_size_override("font_size", 12)
	log_hdr.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	_body_box.add_child(log_hdr)

	if _engine.state.experiments.is_empty():
		var emp := Label.new()
		emp.text = _loc.tr_key("WS_EXP_EMPTY")
		emp.add_theme_font_size_override("font_size", 11)
		emp.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		_body_box.add_child(emp)
	else:
		for i in range(_engine.state.experiments.size() - 1, maxi(-1, _engine.state.experiments.size() - 6), -1):
			var rec: Dictionary = _engine.state.experiments[i]
			var ecard := _make_card(false)
			_body_box.add_child(ecard)
			var evb := VBoxContainer.new()
			evb.add_theme_constant_override("separation", 3)
			ecard.add_child(evb)

			var outcome := String(rec.get("outcome", "running"))
			var out_lbl := Label.new()
			out_lbl.add_theme_font_size_override("font_size", 12)
			var subj_n := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, String(rec.get("subject_id", "")))
			var hyp_t := _loc.tr_key(String(ExperimentSystem.get_hypothesis_spec(String(rec.get("hypothesis_key", "")))["title_key"]))
			out_lbl.text = "%s · %s [%s]" % [subj_n, hyp_t, _loc.tr_key("EXP_OUTCOME_%s" % outcome.to_upper())]
			out_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN if outcome == "confirmed" else (Color(1.0, 0.56, 0.72) if outcome == "refuted" else Color(1.0, 0.86, 0.52)))
			out_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			evb.add_child(out_lbl)

			var bs: Dictionary = rec.get("before_snapshot", {})
			var as_d: Dictionary = rec.get("after_snapshot", {})
			var cmp := Label.new()
			cmp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cmp.add_theme_font_size_override("font_size", 10)
			cmp.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
			if outcome == "running" or as_d.is_empty():
				cmp.text = "%s → %s Hz" % [_loc.format_decimal(float(bs.get("frequency_hz", 0.0)), 3), _loc.format_decimal(float(rec.get("target_freq", 0.0)), 3)]
			else:
				cmp.text = "Harmonie: %s → %s | Bindung: %s → %s | Fluss: %s → %s/s" % [
					_loc.format_decimal(float(bs.get("harmony", 0.0)), 2),
					_loc.format_decimal(float(as_d.get("harmony", 0.0)), 2),
					_loc.format_decimal(float(bs.get("strength", 0.0)), 2),
					_loc.format_decimal(float(as_d.get("strength", 0.0)), 2),
					_loc.format_decimal(float(bs.get("flow_rate", 0.0)), 2),
					_loc.format_decimal(float(as_d.get("flow_rate", 0.0)), 2),
				]
			evb.add_child(cmp)


func _build_shape_ui() -> void:
	_title_lbl.text = "❖  " + _loc.tr_key("WS_SHAPE_TITLE")
	_subtitle_lbl.text = _loc.tr_key("WS_SHAPE_SUBTITLE")

	var ids := _engine.state.get_sorted_instance_ids()
	if ids.is_empty():
		return

	# Modus 1: Harmonische Kopplung ausrichten
	if ids.size() >= 2:
		var c1 := _make_card(false)
		_body_box.add_child(c1)
		var v1 := VBoxContainer.new()
		v1.add_theme_constant_override("separation", 6)
		c1.add_child(v1)

		var subj_n := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, _exp_subject_id)
		var part_n := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, _exp_partner_id)
		var info := Label.new()
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_font_size_override("font_size", 11)
		info.text = "%s ↔ %s" % [subj_n, part_n]
		v1.add_child(info)

		var btn_align := Button.new()
		btn_align.text = _loc.tr_key("WS_SHAPE_ALIGN_BTN")
		btn_align.pressed.connect(func() -> void:
			shape_align_requested.emit(_exp_subject_id, _exp_partner_id)
			refresh_content(true)
		)
		UiThemeFactory.style_button(btn_align, true, 6)
		v1.add_child(btn_align)

	# Modus 2: Energieerhaltende Kondensation
	var c2 := _make_card(false)
	_body_box.add_child(c2)
	var v2 := VBoxContainer.new()
	v2.add_theme_constant_override("separation", 6)
	c2.add_child(v2)

	var hint := Label.new()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	hint.text = _loc.tr_key("WS_SHAPE_CONDENSE_HINT")
	v2.add_child(hint)

	var best_donor := ""
	var best_e := -1.0
	for id in ids:
		var inst: ManifestationInstance = _engine.state.instances[id]
		if inst.energy_potential > best_e:
			best_e = inst.energy_potential
			best_donor = id

	var btn_cond := Button.new()
	btn_cond.text = _loc.tr_key("WS_SHAPE_CONDENSE_BTN")
	btn_cond.disabled = best_e < SimulationEngine.MIN_DONOR_ENERGY_FOR_CONDENSE
	var cap_donor := best_donor
	btn_cond.pressed.connect(func() -> void:
		shape_condense_requested.emit(cap_donor)
		refresh_content(true)
	)
	UiThemeFactory.style_button(btn_cond, not btn_cond.disabled, 6)
	v2.add_child(btn_cond)


func _build_sustain_ui() -> void:
	_title_lbl.text = "⛨  " + _loc.tr_key("WS_SUSTAIN_TITLE")
	_subtitle_lbl.text = _loc.tr_key("WS_SUSTAIN_SUBTITLE")

	var any_warn := false
	for id in _engine.state.get_sorted_instance_ids():
		var inst: ManifestationInstance = _engine.state.instances[id]
		var is_warn := inst.stability < 0.75
		if is_warn:
			any_warn = true
		var card := _make_card(is_warn)
		_body_box.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var disp := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, id)
		var interp := UniverseInterpreter.interpret_property("stability", inst.stability, _loc)
		var hdr := Label.new()
		hdr.text = "%s · %s" % [disp, String(interp.get("label", ""))]
		hdr.add_theme_font_size_override("font_size", 12)
		hdr.add_theme_color_override("font_color", Color(1.0, 0.56, 0.74) if is_warn else UiThemeFactory.TEXT_PRIMARY)
		cv.add_child(hdr)

		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.value = clampf(inst.stability * 100.0, 0.0, 100.0)
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 6)
		cv.add_child(bar)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		cv.add_child(row)

		var cap_id := id
		var btn_stab := Button.new()
		btn_stab.text = _loc.tr_key("WS_SUSTAIN_BTN")
		btn_stab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_stab.pressed.connect(func() -> void:
			stabilize_requested.emit(cap_id)
			refresh_content(true)
		)
		UiThemeFactory.style_button(btn_stab, is_warn, 5)
		row.add_child(btn_stab)

		var btn_f := Button.new()
		btn_f.text = "◎"
		btn_f.pressed.connect(func() -> void: focus_instance_requested.emit(cap_id))
		UiThemeFactory.style_button(btn_f, false, 5)
		row.add_child(btn_f)

	if not any_warn:
		var ok_lbl := Label.new()
		ok_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ok_lbl.add_theme_font_size_override("font_size", 11)
		ok_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		ok_lbl.text = "✦ " + _loc.tr_key("WS_SUSTAIN_HEALTHY")
		_body_box.add_child(ok_lbl)


func _build_expand_ui() -> void:
	_title_lbl.text = "⛶  " + _loc.tr_key("WS_EXPAND_TITLE")
	_subtitle_lbl.text = _loc.tr_key("WS_EXPAND_SUBTITLE")

	var explored := _engine.state.expanded_sectors
	var total := SimulationEngine.EXPANSION_SECTORS.size()

	var prog := Label.new()
	prog.text = _loc.tr_key("WS_EXPAND_PROGRESS", [explored, total])
	prog.add_theme_font_size_override("font_size", 12)
	prog.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	_body_box.add_child(prog)

	if explored < total:
		var btn_exp := Button.new()
		btn_exp.text = _loc.tr_key("WS_EXPAND_BTN")
		btn_exp.pressed.connect(func() -> void:
			expand_sector_requested.emit()
			refresh_content(true)
		)
		UiThemeFactory.style_button(btn_exp, true, 6)
		_body_box.add_child(btn_exp)
	else:
		var done := Label.new()
		done.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		done.add_theme_font_size_override("font_size", 11)
		done.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		done.text = "✦ " + _loc.tr_key("WS_EXPAND_DONE")
		_body_box.add_child(done)

	# Entdeckte Phaenomene im Universum anzeigen
	for id in _engine.state.get_sorted_instance_ids():
		var inst: ManifestationInstance = _engine.state.instances[id]
		var def_d := _engine.definitions.get_definition(inst.definition_id)
		var card := _make_card(false)
		_body_box.add_child(card)
		var row := HBoxContainer.new()
		card.add_child(row)
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.text = "%s (%s)" % [
			_loc.tr_key(String(def_d.get("name_key", ""))),
			_loc.tr_key(String(def_d.get("category_key", ""))),
		]
		row.add_child(lbl)
		var cap_id := id
		var bf := Button.new()
		bf.text = "◎"
		bf.pressed.connect(func() -> void: focus_instance_requested.emit(cap_id))
		UiThemeFactory.style_button(bf, false, 4)
		row.add_child(bf)


func _make_card(highlight_warn: bool) -> PanelContainer:
	var card := PanelContainer.new()
	var border := Color(0.95, 0.42, 0.68, 0.85) if highlight_warn else UiThemeFactory.BORDER_SUBTLE
	var bg := Color(0.06, 0.05, 0.14, 0.90) if highlight_warn else Color(0.04, 0.06, 0.16, 0.85)
	card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, border, bg))
	return card
