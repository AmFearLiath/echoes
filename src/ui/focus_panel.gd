class_name FocusPanel
extends PanelContainer

## Kontextbezogenes rechtes Focus Panel (Screen B, Screen C Analyse & P1 Beeinflussen).
## Zeigt ausschliesslich reale Simulationsdaten und aktualisiert Werte flackerfrei in-place.

signal close_requested()
signal pin_toggled(is_pinned: bool)
signal investigate_requested(instance_id: String)
signal frequency_tune_requested(instance_id: String, target_frequency_hz: float)
signal relationship_target_clicked(target_instance_id: String)
signal inspection_mode_changed(active: bool)

var _loc: LocalizationService
var _engine: SimulationEngine

var _current_instance_id: String = ""
var _active_tab: String = "properties" # properties | relationships | history
var _is_pinned: bool = false
var _inspection_expanded: bool = false
var _influence_open: bool = false
var _updating_tune_slider: bool = false

var _hdr_title: Label
var _btn_pin: Button
var _btn_close: Button

var _name_label: Label
var _category_label: Label
var _status_label: Label
var _knowledge_label: Label
var _id_label: Label
var _desc_label: Label

var _btn_tab_props: Button
var _btn_tab_rels: Button
var _btn_tab_hist: Button

var _props_container: VBoxContainer
var _rels_container: VBoxContainer
var _hist_container: VBoxContainer

var _prop_key_labels: Dictionary = {}
var _prop_val_labels: Dictionary = {}
var _prop_trend_labels: Dictionary = {}
var _flow_summary_label: Label

var _rel_buttons: Dictionary = {}
var _rel_signature: String = ""
var _hist_signature: String = ""

var _inspection_box: PanelContainer
var _insp_header: Label
var _insp_note: Label
var _insp_details: Label
var _btn_insp_return: Button

# P1 Beeinflussen: kompakte, intuitive Frequenz-Abstimmung direkt im Focus Panel
var _influence_box: PanelContainer
var _inf_header: Label
var _inf_hint: Label
var _inf_slider: HSlider
var _inf_value_label: Label
var _inf_harmony_label: Label
var _btn_inf_minus: Button
var _btn_inf_plus: Button
var _btn_inf_apply: Button
var _btn_inf_cancel: Button

var _actions_container: VBoxContainer
var _actions_header: Label
var _btn_investigate: Button
var _btn_influence: Button
var _locked_action_buttons: Array[Dictionary] = []


func setup(loc: LocalizationService, engine: SimulationEngine) -> void:
	_loc = loc
	_engine = engine
	custom_minimum_size = Vector2(362, 0)
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(12, UiThemeFactory.BORDER_SUBTLE, UiThemeFactory.BG_PANEL_ALT))

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 9)
	add_child(root)

	# 1. Header (Fokus + Pin + Close)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	root.add_child(header)

	_hdr_title = Label.new()
	_hdr_title.add_theme_font_size_override("font_size", 15)
	_hdr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_hdr_title)

	_btn_pin = Button.new()
	_btn_pin.text = "📌"
	_btn_pin.pressed.connect(_on_pin_pressed)
	UiThemeFactory.style_button(_btn_pin, false, 5)
	header.add_child(_btn_pin)

	_btn_close = Button.new()
	_btn_close.text = "✕"
	_btn_close.pressed.connect(func() -> void: close_requested.emit())
	UiThemeFactory.style_button(_btn_close, false, 5)
	header.add_child(_btn_close)

	root.add_child(HSeparator.new())

	# 2. Identitaet & Grundzustand
	var id_box := VBoxContainer.new()
	id_box.add_theme_constant_override("separation", 3)
	root.add_child(id_box)

	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 18)
	_name_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	id_box.add_child(_name_label)

	_category_label = Label.new()
	_category_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	id_box.add_child(_category_label)

	var badge_row := HBoxContainer.new()
	badge_row.add_theme_constant_override("separation", 8)
	id_box.add_child(badge_row)

	_status_label = Label.new()
	_status_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	badge_row.add_child(_status_label)

	_knowledge_label = Label.new()
	_knowledge_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
	badge_row.add_child(_knowledge_label)

	_id_label = Label.new()
	_id_label.add_theme_font_size_override("font_size", 11)
	_id_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	id_box.add_child(_id_label)

	_desc_label = Label.new()
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	root.add_child(_desc_label)

	# 3. Tabs (Eigenschaften | Beziehungen | Verlauf)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	root.add_child(tabs)

	_btn_tab_props = Button.new()
	_btn_tab_props.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_props.pressed.connect(func() -> void: _set_tab("properties"))
	tabs.add_child(_btn_tab_props)

	_btn_tab_rels = Button.new()
	_btn_tab_rels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_rels.pressed.connect(func() -> void: _set_tab("relationships"))
	tabs.add_child(_btn_tab_rels)

	_btn_tab_hist = Button.new()
	_btn_tab_hist.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_hist.pressed.connect(func() -> void: _set_tab("history"))
	tabs.add_child(_btn_tab_hist)

	# 4. Scrollbarer Informationsbereich
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 175)
	root.add_child(scroll)

	var content_stack := VBoxContainer.new()
	content_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content_stack)

	_props_container = VBoxContainer.new()
	_props_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_props_container.add_theme_constant_override("separation", 6)
	content_stack.add_child(_props_container)
	_build_persistent_property_rows()

	_rels_container = VBoxContainer.new()
	_rels_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rels_container.add_theme_constant_override("separation", 6)
	_rels_container.visible = false
	content_stack.add_child(_rels_container)

	_hist_container = VBoxContainer.new()
	_hist_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hist_container.add_theme_constant_override("separation", 5)
	_hist_container.visible = false
	content_stack.add_child(_hist_container)

	# 5a. Erweiterte Analyseansicht (Screen C – nur bei aktiver Untersuchung sichtbar)
	_inspection_box = PanelContainer.new()
	_inspection_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_VIOLET, Color(0.06, 0.05, 0.16, 0.92)))
	_inspection_box.visible = false
	root.add_child(_inspection_box)

	var insp_v := VBoxContainer.new()
	insp_v.add_theme_constant_override("separation", 4)
	_inspection_box.add_child(insp_v)

	_insp_header = Label.new()
	_insp_header.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	insp_v.add_child(_insp_header)

	_insp_note = Label.new()
	_insp_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insp_note.add_theme_font_size_override("font_size", 11)
	_insp_note.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	insp_v.add_child(_insp_note)

	_insp_details = Label.new()
	_insp_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insp_details.add_theme_font_size_override("font_size", 11)
	insp_v.add_child(_insp_details)

	_btn_insp_return = Button.new()
	_btn_insp_return.pressed.connect(func() -> void: set_inspection_expanded(false))
	UiThemeFactory.style_button(_btn_insp_return, false, 5)
	insp_v.add_child(_btn_insp_return)

	# 5b. P1 Beeinflussen-Steuerung (Frequenz-Abstimmung)
	_build_influence_drawer(root)

	root.add_child(HSeparator.new())

	# 6. Fester Aktionsbereich am Panel-Ende (wird bei geoeffnetem Beeinflussen-Drawer sauber eingeklappt)
	_actions_container = VBoxContainer.new()
	_actions_container.add_theme_constant_override("separation", 5)
	root.add_child(_actions_container)

	_actions_header = Label.new()
	_actions_header.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	_actions_container.add_child(_actions_header)

	_btn_influence = Button.new()
	_btn_influence.pressed.connect(_on_influence_button_pressed)
	UiThemeFactory.style_button(_btn_influence, true, 6)
	_actions_container.add_child(_btn_influence)

	_btn_investigate = Button.new()
	_btn_investigate.pressed.connect(_on_investigate_pressed)
	UiThemeFactory.style_button(_btn_investigate, false, 6)
	_actions_container.add_child(_btn_investigate)

	for lock_key in [
		"ACTION_STABILIZE",
		"ACTION_EXPERIMENT",
		"ACTION_ADJUST_CONDITIONS",
	]:
		var b := Button.new()
		b.disabled = true
		UiThemeFactory.style_button(b, false, 6)
		_actions_container.add_child(b)
		_locked_action_buttons.append({"button": b, "key": lock_key})

	visible = false
	refresh_texts()


func _build_persistent_property_rows() -> void:
	var specs := [
		["frequency_hz", "∿", "PROP_FREQUENCY"],
		["resonance", "▥", "PROP_RESONANCE"],
		["stability", "⛨", "PROP_STABILITY"],
		["intensity", "☼", "PROP_INTENSITY"],
		["coherence", "◈", "PROP_COHERENCE"],
		["energy_potential", "⚡", "PROP_ENERGY_POTENTIAL"],
	]
	for spec in specs:
		var prop_id := String(spec[0])
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 6)

		var lbl_k := Label.new()
		lbl_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_k.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		line.add_child(lbl_k)

		var lbl_v := Label.new()
		lbl_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl_v.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		line.add_child(lbl_v)

		var lbl_t := Label.new()
		lbl_t.custom_minimum_size = Vector2(14, 0)
		lbl_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_t.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		line.add_child(lbl_t)

		_props_container.add_child(line)
		_prop_key_labels[prop_id] = {"label": lbl_k, "icon": String(spec[1]), "key": String(spec[2])}
		_prop_val_labels[prop_id] = lbl_v
		_prop_trend_labels[prop_id] = lbl_t

	# Klare, verstaendliche Energiefluss-Zeile direkt unter dem Energiepotenzial.
	_flow_summary_label = Label.new()
	_flow_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_flow_summary_label.add_theme_font_size_override("font_size", 11)
	_flow_summary_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	_props_container.add_child(_flow_summary_label)


func _build_influence_drawer(parent: VBoxContainer) -> void:
	_influence_box = PanelContainer.new()
	_influence_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_ACTIVE, Color(0.05, 0.08, 0.20, 0.95)))
	_influence_box.visible = false
	parent.add_child(_influence_box)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_influence_box.add_child(v)

	_inf_header = Label.new()
	_inf_header.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	v.add_child(_inf_header)

	_inf_hint = Label.new()
	_inf_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inf_hint.add_theme_font_size_override("font_size", 11)
	_inf_hint.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	v.add_child(_inf_hint)

	var ctrl_row := HBoxContainer.new()
	ctrl_row.add_theme_constant_override("separation", 6)
	v.add_child(ctrl_row)

	_btn_inf_minus = Button.new()
	_btn_inf_minus.text = "−"
	_btn_inf_minus.custom_minimum_size = Vector2(28, 0)
	_btn_inf_minus.pressed.connect(func() -> void: _nudge_tune_slider(-0.04))
	UiThemeFactory.style_button(_btn_inf_minus, false, 5)
	ctrl_row.add_child(_btn_inf_minus)

	_inf_slider = HSlider.new()
	_inf_slider.min_value = SimulationEngine.MIN_TUNABLE_FREQ_HZ
	_inf_slider.max_value = SimulationEngine.MAX_TUNABLE_FREQ_HZ
	_inf_slider.step = 0.005
	_inf_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inf_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_inf_slider.value_changed.connect(_on_tune_slider_changed)
	ctrl_row.add_child(_inf_slider)

	_btn_inf_plus = Button.new()
	_btn_inf_plus.text = "+"
	_btn_inf_plus.custom_minimum_size = Vector2(28, 0)
	_btn_inf_plus.pressed.connect(func() -> void: _nudge_tune_slider(0.04))
	UiThemeFactory.style_button(_btn_inf_plus, false, 5)
	ctrl_row.add_child(_btn_inf_plus)

	var readout_row := HBoxContainer.new()
	v.add_child(readout_row)

	_inf_value_label = Label.new()
	_inf_value_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inf_value_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	readout_row.add_child(_inf_value_label)

	_inf_harmony_label = Label.new()
	_inf_harmony_label.add_theme_font_size_override("font_size", 12)
	readout_row.add_child(_inf_harmony_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	v.add_child(btn_row)

	_btn_inf_apply = Button.new()
	_btn_inf_apply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_inf_apply.pressed.connect(_on_influence_apply_pressed)
	UiThemeFactory.style_button(_btn_inf_apply, true, 5)
	btn_row.add_child(_btn_inf_apply)

	_btn_inf_cancel = Button.new()
	_btn_inf_cancel.pressed.connect(func() -> void: set_influence_open(false))
	UiThemeFactory.style_button(_btn_inf_cancel, false, 5)
	btn_row.add_child(_btn_inf_cancel)


func show_instance(instance_id: String) -> void:
	var changed := _current_instance_id != instance_id
	if changed:
		_rel_signature = ""
		_hist_signature = ""
	_current_instance_id = instance_id
	visible = _current_instance_id != ""
	if changed and _influence_open:
		_sync_slider_to_instance()
	refresh_content()


func close_panel() -> void:
	visible = false
	set_inspection_expanded(false)
	set_influence_open(false)


func is_pinned() -> bool:
	return _is_pinned


func set_inspection_expanded(expanded: bool) -> void:
	if _inspection_expanded == expanded:
		return
	_inspection_expanded = expanded
	_inspection_box.visible = expanded
	if expanded:
		set_influence_open(false)
	custom_minimum_size = Vector2(410 if expanded else 362, 0)
	inspection_mode_changed.emit(expanded)
	refresh_content()


func set_influence_open(open_flag: bool) -> void:
	if _influence_open == open_flag:
		return
	_influence_open = open_flag
	_influence_box.visible = open_flag
	if _actions_container != null:
		_actions_container.visible = not open_flag
	if open_flag:
		set_inspection_expanded(false)
		_sync_slider_to_instance()
	refresh_content()


func _sync_slider_to_instance() -> void:
	if _engine == null or _current_instance_id == "":
		return
	var inst := _engine.state.get_instance(_current_instance_id)
	if inst == null:
		return
	_updating_tune_slider = true
	_inf_slider.value = clampf(inst.frequency_hz, SimulationEngine.MIN_TUNABLE_FREQ_HZ, SimulationEngine.MAX_TUNABLE_FREQ_HZ)
	_updating_tune_slider = false
	_update_influence_preview()


func _nudge_tune_slider(delta_hz: float) -> void:
	_inf_slider.value = clampf(_inf_slider.value + delta_hz, SimulationEngine.MIN_TUNABLE_FREQ_HZ, SimulationEngine.MAX_TUNABLE_FREQ_HZ)


func _on_tune_slider_changed(_val: float) -> void:
	if _updating_tune_slider:
		return
	_update_influence_preview()


func _update_influence_preview() -> void:
	if _loc == null or _engine == null or _current_instance_id == "":
		return
	var preview_freq := float(_inf_slider.value)
	_inf_value_label.text = _loc.tr_key("UNIT_HZ", [_loc.format_decimal(preview_freq, 3)])

	# Intuitives qualitatives Klangbild gegenueber dem naechsten/verbundenen Nachbarn berechnen.
	var best_harmony := -1.0
	var inst := _engine.state.get_instance(_current_instance_id)
	if inst != null:
		for other_id in _engine.state.instances.keys():
			if other_id == _current_instance_id:
				continue
			var other: ManifestationInstance = _engine.state.instances[other_id]
			if ResonanceSystem.compute_spatial_factor(inst.position, other.position) <= 0.0:
				continue
			var h := ResonanceSystem.compute_frequency_harmony(preview_freq, other.frequency_hz)
			if h > best_harmony:
				best_harmony = h

	if best_harmony < 0.0:
		_inf_harmony_label.text = ""
	elif best_harmony >= 0.82:
		_inf_harmony_label.text = _loc.tr_key("INFLUENCE_PREVIEW_HARMONY", [_loc.tr_key("HARMONY_STRONG")])
		_inf_harmony_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	elif best_harmony >= 0.48:
		_inf_harmony_label.text = _loc.tr_key("INFLUENCE_PREVIEW_HARMONY", [_loc.tr_key("HARMONY_MODERATE")])
		_inf_harmony_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
	else:
		_inf_harmony_label.text = _loc.tr_key("INFLUENCE_PREVIEW_HARMONY", [_loc.tr_key("HARMONY_DISSONANT")])
		_inf_harmony_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.72))


func _on_influence_button_pressed() -> void:
	if _current_instance_id == "":
		return
	set_influence_open(not _influence_open)


func _on_influence_apply_pressed() -> void:
	if _current_instance_id == "":
		return
	frequency_tune_requested.emit(_current_instance_id, float(_inf_slider.value))


func _on_pin_pressed() -> void:
	_is_pinned = not _is_pinned
	UiThemeFactory.style_button(_btn_pin, _is_pinned, 5)
	pin_toggled.emit(_is_pinned)


func _on_investigate_pressed() -> void:
	if _current_instance_id == "":
		return
	investigate_requested.emit(_current_instance_id)
	set_inspection_expanded(true)


func _set_tab(tab_name: String) -> void:
	_active_tab = tab_name
	_props_container.visible = (_active_tab == "properties")
	_rels_container.visible = (_active_tab == "relationships")
	_hist_container.visible = (_active_tab == "history")
	refresh_content()


func refresh_texts() -> void:
	_hdr_title.text = "◎  " + _loc.tr_key("FOCUS_TITLE")
	_btn_pin.tooltip_text = _loc.tr_key("FOCUS_PIN_TOOLTIP")
	_btn_close.tooltip_text = _loc.tr_key("FOCUS_CLOSE_TOOLTIP")
	_btn_tab_props.text = _loc.tr_key("FOCUS_TAB_PROPERTIES")
	_btn_tab_rels.text = _loc.tr_key("FOCUS_TAB_RELATIONSHIPS")
	_btn_tab_hist.text = _loc.tr_key("FOCUS_TAB_HISTORY")
	_actions_header.text = _loc.tr_key("FOCUS_SECTION_ACTIONS")
	_insp_header.text = _loc.tr_key("INSPECTION_HEADER")
	_insp_note.text = _loc.tr_key("INSPECTION_READONLY_NOTE")
	_btn_insp_return.text = _loc.tr_key("INSPECTION_RETURN")

	_inf_header.text = "∿  " + _loc.tr_key("INFLUENCE_TITLE")
	_inf_hint.text = _loc.tr_key("INFLUENCE_HINT")
	_btn_inf_apply.text = _loc.tr_key("INFLUENCE_APPLY")
	_btn_inf_cancel.text = _loc.tr_key("INFLUENCE_CANCEL")
	_btn_influence.text = "∿  " + _loc.tr_key("ACTION_INFLUENCE_RESONANCE_P1")

	for prop_id in _prop_key_labels.keys():
		var info: Dictionary = _prop_key_labels[prop_id]
		var lbl: Label = info["label"]
		lbl.text = "%s  %s" % [String(info["icon"]), _loc.tr_key(String(info["key"]))]

	for item in _locked_action_buttons:
		var b: Button = item["button"]
		b.text = _loc.tr_key(String(item["key"]))
		b.tooltip_text = _loc.tr_key("ACTIVITY_UNAVAILABLE_HINT")

	_rel_signature = ""
	_hist_signature = ""
	refresh_content()


func refresh_content() -> void:
	UiThemeFactory.style_button(_btn_tab_props, _active_tab == "properties", 5)
	UiThemeFactory.style_button(_btn_tab_rels, _active_tab == "relationships", 5)
	UiThemeFactory.style_button(_btn_tab_hist, _active_tab == "history", 5)

	if _engine == null or _current_instance_id == "":
		return

	var inst := _engine.state.get_instance(_current_instance_id)
	if inst == null:
		visible = false
		return

	var def_data := _engine.definitions.get_definition(inst.definition_id)
	_name_label.text = _loc.tr_key(String(def_data.get("name_key", "")))
	_category_label.text = _loc.tr_key(String(def_data.get("category_key", "")))
	var active_state_key := "STATE_PAUSED" if _engine.state.is_paused else inst.state_key
	_status_label.text = "◉ " + _loc.tr_key(active_state_key)
	_knowledge_label.text = "· " + _loc.tr_key(inst.knowledge_status)

	var fixture_tag := (" · " + _loc.tr_key("FOCUS_FIXTURE_BADGE")) if bool(def_data.get("is_test_fixture", false)) else ""
	_id_label.text = _loc.tr_key("FOCUS_INSTANCE_ID", [inst.instance_id]) + fixture_tag
	_desc_label.text = _loc.tr_key(String(def_data.get("description_key", "")))

	var analyzed := inst.knowledge_status == "KNOWLEDGE_ANALYZED"
	_btn_investigate.text = "⌕  " + _loc.tr_key("ACTION_INVESTIGATE_DONE" if analyzed else "ACTION_INVESTIGATE_NOW")
	UiThemeFactory.style_button(_btn_investigate, not analyzed and not _influence_open, 6)
	UiThemeFactory.style_button(_btn_influence, _influence_open, 6)

	if _inspection_expanded:
		var ap: Dictionary = def_data.get("autonomous_process", {})
		_insp_details.text = "%s\n%s\n%s" % [
			_loc.tr_key("INSPECTION_DEF_LABEL", [inst.definition_id]),
			_loc.tr_key("INSPECTION_PROCESS_LABEL", [String(ap.get("process_id", "-"))]),
			_loc.tr_key("INSPECTION_SEED_LABEL", [str(_engine.state.seed)]),
		]

	if _influence_open:
		_update_influence_preview()

	_update_properties_in_place(inst)
	_update_relationships_in_place(inst)
	_update_history_if_changed(inst)


func _update_properties_in_place(inst: ManifestationInstance) -> void:
	var paused := _engine.state.is_paused
	_set_prop_display("frequency_hz", _loc.tr_key("UNIT_HZ", [_loc.format_decimal(inst.frequency_hz, 3)]), 0.0 if paused else inst.delta_frequency_hz, 0.0001)
	_set_prop_display("resonance", _loc.format_decimal(inst.resonance, 3), 0.0 if paused else inst.delta_resonance, 0.0001)
	_set_prop_display("stability", _loc.format_decimal(inst.stability, 3), 0.0 if paused else inst.delta_stability, 0.0001)
	_set_prop_display("intensity", _loc.format_decimal(inst.intensity, 3), 0.0 if paused else inst.delta_intensity, 0.0001)
	_set_prop_display("coherence", _loc.format_decimal(inst.coherence, 3), 0.0 if paused else inst.delta_coherence, 0.0001)
	_set_prop_display("energy_potential", _loc.format_decimal(inst.energy_potential, 2), 0.0 if paused else inst.delta_energy_potential, 0.0005)
	_update_flow_summary(inst)


func _update_flow_summary(inst: ManifestationInstance) -> void:
	var flows := _engine.state.get_energy_flows_for(inst.instance_id)
	var lines: Array[String] = []
	for f in flows:
		var f_state := String(f.get("state", "dormant"))
		var src_id := String(f.get("source_id", ""))
		var dst_id := String(f.get("target_id", ""))
		var rate := float(f.get("rate_per_sec", 0.0))
		var partner_id := dst_id if src_id == inst.instance_id else src_id
		var partner_name := _resolve_instance_name(partner_id)
		if f_state == "active" and rate > 0.005:
			var r_str := _loc.format_decimal(rate, 2)
			if src_id == inst.instance_id:
				lines.append("⚡ %s" % _loc.tr_key("FLOW_OUT_SHORT", [r_str, partner_name]))
			else:
				lines.append("⚡ %s" % _loc.tr_key("FLOW_IN_SHORT", [r_str, partner_name]))
		elif f_state == "interrupted":
			lines.append("⚡ %s: %s" % [_loc.tr_key("PROP_ENERGY_FLOW"), _loc.tr_key("FLOW_INTERRUPTED")])

	if lines.is_empty():
		_flow_summary_label.text = "⚡ %s: %s" % [_loc.tr_key("PROP_ENERGY_FLOW"), _loc.tr_key("FLOW_DORMANT")]
		_flow_summary_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	else:
		_flow_summary_label.text = "\n".join(lines)
		_flow_summary_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)


func _set_prop_display(prop_id: String, formatted_val: String, delta_val: float, eps: float) -> void:
	var val_lbl: Label = _prop_val_labels[prop_id]
	val_lbl.text = formatted_val
	var tr_lbl: Label = _prop_trend_labels[prop_id]
	if delta_val > eps:
		tr_lbl.text = "▲"
		tr_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	elif delta_val < -eps:
		tr_lbl.text = "▼"
		tr_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
	else:
		tr_lbl.text = "·"
		tr_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)


func _update_relationships_in_place(inst: ManifestationInstance) -> void:
	var rels := _engine.state.get_relationships_for(inst.instance_id)
	var flows_by_rel: Dictionary = {}
	for f in _engine.state.energy_flows:
		flows_by_rel[String(f.get("relationship_id", ""))] = f

	var sig_parts: Array[String] = [_loc.get_locale(), inst.instance_id]
	for rel in rels:
		sig_parts.append(String(rel.get("relationship_id", "")))
	var sig := "|".join(sig_parts)

	if sig != _rel_signature:
		_rel_signature = sig
		_rel_buttons.clear()
		for child in _rels_container.get_children():
			child.queue_free()

		if rels.is_empty():
			var empty_lbl := Label.new()
			empty_lbl.text = _loc.tr_key("FOCUS_NO_RELATIONSHIPS")
			empty_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
			_rels_container.add_child(empty_lbl)
			return

		for rel in rels:
			var rel_id := String(rel.get("relationship_id", ""))
			var other_id := String(rel["target_id"]) if String(rel["source_id"]) == inst.instance_id else String(rel["source_id"])
			var btn := Button.new()
			btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.pressed.connect(func() -> void: relationship_target_clicked.emit(other_id))
			UiThemeFactory.style_button(btn, false, 6)
			_rels_container.add_child(btn)
			_rel_buttons[rel_id] = btn

	for rel in rels:
		var rel_id := String(rel.get("relationship_id", ""))
		if not _rel_buttons.has(rel_id):
			continue
		var other_id := String(rel["target_id"]) if String(rel["source_id"]) == inst.instance_id else String(rel["source_id"])
		var other_name := _resolve_instance_name(other_id)
		var state_label := _loc.tr_key(_pattern_state_key(String(rel.get("pattern_state", "active"))))
		var strength_str := _loc.format_decimal(float(rel.get("strength", 0.0)), 3)
		var harmony_str := _loc.format_decimal(float(rel.get("harmony", 0.78)), 2)
		var detail := _loc.tr_key("REL_COUPLING_DETAIL", [strength_str, harmony_str])

		var flow_line := ""
		if flows_by_rel.has(rel_id):
			var f: Dictionary = flows_by_rel[rel_id]
			var rate := float(f.get("rate_per_sec", 0.0))
			if String(f.get("state", "")) == "active" and rate > 0.005:
				var arrow := "→" if String(f.get("source_id", "")) == inst.instance_id else "←"
				var total_str := _loc.format_decimal(float(f.get("total_transferred", 0.0)), 1)
				flow_line = "\n   ⚡ %s %s/s (%s)" % [arrow, _loc.format_decimal(rate, 2), _loc.tr_key("FLOW_TOTAL_LABEL", [total_str])]

		var btn: Button = _rel_buttons[rel_id]
		btn.text = "↔ %s · %s\n   %s%s" % [other_name, state_label, detail, flow_line]


func _pattern_state_key(p_state: String) -> String:
	match p_state:
		"emerging":
			return "REL_STATE_EMERGING"
		"resonating":
			return "REL_STATE_RESONATING"
		"weakening":
			return "REL_STATE_WEAKENING"
		_:
			return "REL_STATE_ACTIVE"


func _resolve_instance_name(instance_id: String) -> String:
	var other_inst := _engine.state.get_instance(instance_id)
	if other_inst != null:
		var def_d := _engine.definitions.get_definition(other_inst.definition_id)
		return _loc.tr_key(String(def_d.get("name_key", instance_id)))
	return instance_id


func _update_history_if_changed(inst: ManifestationInstance) -> void:
	var events := _engine.state.get_history_for(inst.instance_id, 20)
	var latest_id := String(events[0].get("event_id", "")) if not events.is_empty() else "none"
	var sig := "%s|%s|%d|%s" % [_loc.get_locale(), inst.instance_id, events.size(), latest_id]
	if sig == _hist_signature:
		return
	_hist_signature = sig

	for child in _hist_container.get_children():
		child.queue_free()

	if events.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = _loc.tr_key("FOCUS_NO_HISTORY")
		empty_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		_hist_container.add_child(empty_lbl)
		return

	for ev in events:
		var t_str := _loc.format_decimal(float(ev.get("sim_time", 0.0)), 1)
		var summary := _format_history_entry(ev)
		var lbl := Label.new()
		lbl.text = "[%s s] %s" % [t_str, summary]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 11)
		var ev_type := String(ev.get("event_type", ""))
		if ev_type == "player_intervention":
			lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		else:
			lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		_hist_container.add_child(lbl)


func _format_history_entry(ev: Dictionary) -> String:
	var ev_type := String(ev.get("event_type", ""))
	var payload: Dictionary = ev.get("payload", {})
	if ev_type == "player_intervention" and payload.has("old_frequency") and payload.has("new_frequency"):
		return _loc.tr_key("HIST_PLAYER_FREQ_TUNED", [
			_loc.format_decimal(float(payload["old_frequency"]), 3),
			_loc.format_decimal(float(payload["new_frequency"]), 3),
		])
	if ev_type == "resonance_shift" and payload.has("resonance") and payload.has("delta"):
		var res_str := _loc.format_decimal(float(payload["resonance"]), 3)
		var d_val := float(payload["delta"])
		var d_sign := "+" if d_val >= 0.0 else ""
		var d_str := d_sign + _loc.format_decimal(d_val, 3)
		return _loc.tr_key("HIST_RESONANCE_SHIFT_DETAIL", [res_str, d_str])
	if ev_type == "state_transition" and payload.has("from") and payload.has("to"):
		return _loc.tr_key("HIST_STATE_TRANSITION_DETAIL", [
			_loc.tr_key(String(payload["from"])),
			_loc.tr_key(String(payload["to"])),
		])
	if ev_type == "coupling_surge" and payload.has("strength"):
		return _loc.tr_key("HIST_COUPLING_SURGE", [_loc.format_decimal(float(payload["strength"]), 3)])
	if ev_type in ["relationship_formed", "relationship_strengthened", "relationship_weakened"] and payload.has("strength"):
		return _loc.tr_key(String(ev.get("summary_key", "")), [_loc.format_decimal(float(payload["strength"]), 3)])
	if ev_type in ["energy_flow_started", "energy_flow_reversed"] and payload.has("rate_per_sec"):
		return _loc.tr_key(String(ev.get("summary_key", "")), [_loc.format_decimal(float(payload["rate_per_sec"]), 2)])
	return _loc.tr_key(String(ev.get("summary_key", "")))


## Liefert die aktuell im Eigenschaften-Tab dargestellten Texte (fuer UI-Konsistenztests).
func get_displayed_property_texts() -> Dictionary:
	var out: Dictionary = {}
	for prop_id in _prop_val_labels.keys():
		var lbl: Label = _prop_val_labels[prop_id]
		out[prop_id] = lbl.text
	out["energy_flow_summary"] = _flow_summary_label.text
	return out
