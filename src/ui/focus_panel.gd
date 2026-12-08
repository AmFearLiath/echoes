class_name FocusPanel
extends PanelContainer

## Rechtes Focus Panel gemaess UI-Reference.png und P1.1 Player Experience:
## - Standardmaessig klare, menschlich verstaendliche Spieleransicht (visuelle Balken,
##   schwellenwertbasierte Einordnung, lebendige Ein-Satz-Uebersicht, semantischer Verlauf).
## - Optionale "Technische Details"-Ansicht (exakte Zahlen, interne ID, Debug-Metadaten,
##   vollstaendige Roh-Oszillationen) sauber abgetrennt.
## - Keine Test-Fixture- oder Debug-Bezeichnungen in der normalen Spieleransicht!

signal close_requested()
signal pin_toggled(pinned: bool)
signal investigate_requested(instance_id: String)
signal frequency_tune_requested(instance_id: String, target_frequency_hz: float)
signal relationship_target_clicked(target_instance_id: String)
signal relationships_tab_opened(instance_id: String)
signal technical_mode_toggled(enabled: bool)
signal activity_shortcut_requested(activity_id: String, instance_id: String)

var _loc: LocalizationService
var _engine: SimulationEngine
var _current_instance_id: String = ""
var _active_tab: String = "properties"
var _is_pinned: bool = false
var _inspection_expanded: bool = false
var _influence_open: bool = false
var _updating_tune_slider: bool = false
var _technical_mode: bool = false
var _history_show_all: bool = false

# Kopfbereich
var _hdr_title: Label
var _btn_tech: Button
var _btn_pin: Button
var _btn_close: Button
var _name_label: Label
var _category_label: Label
var _status_label: Label
var _tech_meta_label: Label
var _overview_label: Label
var _desc_label: Label

# Kausales Rueckmeldungsbanner nach Frequenz-Impuls
var _outcome_box: PanelContainer
var _outcome_label: Label

# Tab-Leiste
var _btn_tab_props: Button
var _btn_tab_rels: Button
var _btn_tab_hist: Button

# Persistente Tab-Container (flackerfreies In-Place-Update)
var _scroll: ScrollContainer
var _props_container: VBoxContainer
var _rels_container: VBoxContainer
var _hist_container: VBoxContainer
var _hist_filter_row: HBoxContainer
var _btn_hist_important: Button
var _btn_hist_all: Button
var _hist_items_box: VBoxContainer

var _prop_key_labels: Dictionary = {}
var _prop_interp_labels: Dictionary = {}
var _prop_val_labels: Dictionary = {}
var _prop_trend_labels: Dictionary = {}
var _prop_bars: Dictionary = {}
var _flow_summary_box: PanelContainer
var _flow_summary_label: Label

var _rel_cards: Dictionary = {}
var _rel_signature: String = ""
var _hist_signature: String = ""

var _inspection_box: PanelContainer
var _insp_header: Label
var _insp_note: Label
var _insp_details: Label
var _btn_insp_return: Button

# P1.1 Beeinflussen: verstaendliche Frequenz-Abstimmung mit ehrlicher Erwartungsvorschau
var _influence_box: PanelContainer
var _inf_header: Label
var _inf_hint: Label
var _inf_low_label: Label
var _inf_high_label: Label
var _inf_slider: HSlider
var _inf_value_label: Label
var _inf_harmony_label: Label
var _inf_expect_label: Label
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

	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(12, UiThemeFactory.BORDER_SUBTLE, UiThemeFactory.BG_PANEL))
	custom_minimum_size = Vector2(368, 420)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	add_child(root)

	# 1. Kopfleiste
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 5)
	root.add_child(header)

	_hdr_title = Label.new()
	_hdr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hdr_title.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	header.add_child(_hdr_title)

	_btn_tech = Button.new()
	_btn_tech.custom_minimum_size = Vector2(28, 26)
	_btn_tech.text = "⚙"
	_btn_tech.pressed.connect(_on_tech_toggled)
	UiThemeFactory.style_button(_btn_tech, false, 5)
	header.add_child(_btn_tech)

	_btn_pin = Button.new()
	_btn_pin.custom_minimum_size = Vector2(28, 26)
	_btn_pin.text = "📌"
	_btn_pin.pressed.connect(_on_pin_pressed)
	UiThemeFactory.style_button(_btn_pin, false, 5)
	header.add_child(_btn_pin)

	_btn_close = Button.new()
	_btn_close.custom_minimum_size = Vector2(28, 26)
	_btn_close.text = "✕"
	_btn_close.pressed.connect(func() -> void: close_requested.emit())
	UiThemeFactory.style_button(_btn_close, false, 5)
	header.add_child(_btn_close)

	root.add_child(HSeparator.new())

	# 2. Objektkopf (sauber spielerorientiert; interne IDs nur im Technikmodus)
	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 19)
	_name_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	root.add_child(_name_label)

	var sub_row := HBoxContainer.new()
	sub_row.add_theme_constant_override("separation", 8)
	root.add_child(sub_row)

	_category_label = Label.new()
	_category_label.add_theme_font_size_override("font_size", 12)
	_category_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	sub_row.add_child(_category_label)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 12)
	_status_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	sub_row.add_child(_status_label)

	# Technische Metadaten-Zeile (standardmaessig ausgeblendet – niemals in Spieleransicht!)
	_tech_meta_label = Label.new()
	_tech_meta_label.add_theme_font_size_override("font_size", 10)
	_tech_meta_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	_tech_meta_label.visible = false
	root.add_child(_tech_meta_label)

	# Lebendige Ein-Satz-Einordnung aus realen Simulationswerten
	_overview_label = Label.new()
	_overview_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_overview_label.add_theme_font_size_override("font_size", 12)
	_overview_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	root.add_child(_overview_label)

	_desc_label = Label.new()
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_desc_label.add_theme_font_size_override("font_size", 11)
	_desc_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	root.add_child(_desc_label)

	# Kausales Ergebnisbanner nach einem Frequenzimpuls
	_outcome_box = PanelContainer.new()
	_outcome_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(7, UiThemeFactory.BORDER_ACTIVE, Color(0.06, 0.14, 0.24, 0.92)))
	_outcome_box.visible = false
	root.add_child(_outcome_box)

	_outcome_label = Label.new()
	_outcome_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outcome_label.add_theme_font_size_override("font_size", 11)
	_outcome_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	_outcome_box.add_child(_outcome_label)

	# 3. Drei verbindliche Tabs: Eigenschaften | Beziehungen | Verlauf
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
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

	# 4. Scrollbarer Inhaltsbereich mit persistenten Tab-Containern
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_scroll)

	var scroll_root := VBoxContainer.new()
	scroll_root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_root.add_theme_constant_override("separation", 6)
	_scroll.add_child(scroll_root)

	_props_container = VBoxContainer.new()
	_props_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_props_container.add_theme_constant_override("separation", 6)
	scroll_root.add_child(_props_container)
	_build_property_rows()

	_rels_container = VBoxContainer.new()
	_rels_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rels_container.add_theme_constant_override("separation", 7)
	_rels_container.visible = false
	scroll_root.add_child(_rels_container)

	_hist_container = VBoxContainer.new()
	_hist_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hist_container.add_theme_constant_override("separation", 6)
	_hist_container.visible = false
	scroll_root.add_child(_hist_container)

	_hist_filter_row = HBoxContainer.new()
	_hist_filter_row.add_theme_constant_override("separation", 6)
	_hist_container.add_child(_hist_filter_row)

	_btn_hist_important = Button.new()
	_btn_hist_important.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_hist_important.pressed.connect(func() -> void:
		_history_show_all = false
		_hist_signature = ""
		refresh_content()
	)
	_hist_filter_row.add_child(_btn_hist_important)

	_btn_hist_all = Button.new()
	_btn_hist_all.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_hist_all.pressed.connect(func() -> void:
		_history_show_all = true
		_hist_signature = ""
		refresh_content()
	)
	_hist_filter_row.add_child(_btn_hist_all)

	_hist_items_box = VBoxContainer.new()
	_hist_items_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hist_items_box.add_theme_constant_override("separation", 5)
	_hist_container.add_child(_hist_items_box)

	# 5a. Vertiefte Untersuchung
	_inspection_box = PanelContainer.new()
	_inspection_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_ACTIVE, UiThemeFactory.BG_PANEL_ALT))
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

	# 5b. P1.1 Beeinflussen-Steuerung (Frequenz-Abstimmung mit ehrlicher Erwartungsvorschau)
	_build_influence_drawer(root)

	root.add_child(HSeparator.new())

	# 6. Fester Aktionsbereich am Panel-Ende (klappt bei geoeffnetem Drawer sauber ein)
	_actions_container = VBoxContainer.new()
	_actions_container.add_theme_constant_override("separation", 5)
	root.add_child(_actions_container)

	_actions_header = Label.new()
	_actions_header.add_theme_font_size_override("font_size", 11)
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

	for spec in [
		{"act": "experiment", "key": "ACTION_EXPERIMENT_NOW", "locked_key": "ACTION_EXPERIMENT"},
		{"act": "sustain", "key": "ACTION_STABILIZE_NOW", "locked_key": "ACTION_STABILIZE"},
		{"act": "shape", "key": "ACTION_SHAPE_NOW", "locked_key": "ACTION_ADJUST_CONDITIONS"},
	]:
		var act_id := String(spec["act"])
		var b := Button.new()
		b.pressed.connect(func() -> void:
			if _current_instance_id != "":
				activity_shortcut_requested.emit(act_id, _current_instance_id)
		)
		UiThemeFactory.style_button(b, false, 6)
		_actions_container.add_child(b)
		_locked_action_buttons.append({"button": b, "act": act_id, "key": String(spec["key"]), "locked_key": String(spec["locked_key"])})

	visible = false
	refresh_texts()


func _build_property_rows() -> void:
	var specs := [
		["frequency_hz", "∿", "PROP_FREQUENCY"],
		["resonance", "▥", "PROP_RESONANCE"],
		["stability", "⊞", "PROP_STABILITY"],
		["intensity", "☼", "PROP_INTENSITY"],
		["coherence", "◈", "PROP_COHERENCE"],
		["energy_potential", "⚡", "PROP_ENERGY_POTENTIAL"],
	]
	for spec in specs:
		var prop_id := String(spec[0])
		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 2)
		_props_container.add_child(card)

		var top_row := HBoxContainer.new()
		top_row.add_theme_constant_override("separation", 6)
		card.add_child(top_row)

		var lbl_k := Label.new()
		lbl_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_k.add_theme_font_size_override("font_size", 12)
		lbl_k.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		top_row.add_child(lbl_k)

		var lbl_interp := Label.new()
		lbl_interp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl_interp.add_theme_font_size_override("font_size", 12)
		lbl_interp.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		top_row.add_child(lbl_interp)

		# Exakter technischer Zahlenwert: immer live synchronisiert, nur im Technikmodus eingeblendet
		var lbl_v := Label.new()
		lbl_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		lbl_v.add_theme_font_size_override("font_size", 11)
		lbl_v.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		lbl_v.visible = _technical_mode
		top_row.add_child(lbl_v)

		var lbl_t := Label.new()
		lbl_t.custom_minimum_size = Vector2(14, 0)
		lbl_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl_t.add_theme_font_size_override("font_size", 11)
		top_row.add_child(lbl_t)

		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 100.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 5)
		card.add_child(bar)

		_prop_key_labels[prop_id] = {"label": lbl_k, "icon": String(spec[1]), "key": String(spec[2])}
		_prop_interp_labels[prop_id] = lbl_interp
		_prop_val_labels[prop_id] = lbl_v
		_prop_trend_labels[prop_id] = lbl_t
		_prop_bars[prop_id] = bar

	# Klare, verstaendliche Energiefluss-Karte direkt unter dem Energiepotenzial
	_flow_summary_box = PanelContainer.new()
	_flow_summary_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(6, UiThemeFactory.BORDER_SUBTLE, Color(0.04, 0.08, 0.18, 0.85)))
	_props_container.add_child(_flow_summary_box)

	_flow_summary_label = Label.new()
	_flow_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_flow_summary_label.add_theme_font_size_override("font_size", 11)
	_flow_summary_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	_flow_summary_box.add_child(_flow_summary_label)


func _build_influence_drawer(parent: VBoxContainer) -> void:
	_influence_box = PanelContainer.new()
	_influence_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_ACTIVE, Color(0.05, 0.08, 0.20, 0.95)))
	_influence_box.visible = false
	parent.add_child(_influence_box)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	_influence_box.add_child(v)

	_inf_header = Label.new()
	_inf_header.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	v.add_child(_inf_header)

	_inf_hint = Label.new()
	_inf_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inf_hint.add_theme_font_size_override("font_size", 11)
	_inf_hint.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	v.add_child(_inf_hint)

	var scale_row := HBoxContainer.new()
	v.add_child(scale_row)

	_inf_low_label = Label.new()
	_inf_low_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inf_low_label.add_theme_font_size_override("font_size", 10)
	_inf_low_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	scale_row.add_child(_inf_low_label)

	_inf_high_label = Label.new()
	_inf_high_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_inf_high_label.add_theme_font_size_override("font_size", 10)
	_inf_high_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	scale_row.add_child(_inf_high_label)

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

	_inf_harmony_label = Label.new()
	_inf_harmony_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inf_harmony_label.add_theme_font_size_override("font_size", 12)
	readout_row.add_child(_inf_harmony_label)

	_inf_value_label = Label.new()
	_inf_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_inf_value_label.add_theme_font_size_override("font_size", 11)
	_inf_value_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	readout_row.add_child(_inf_value_label)

	_inf_expect_label = Label.new()
	_inf_expect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inf_expect_label.add_theme_font_size_override("font_size", 11)
	_inf_expect_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	v.add_child(_inf_expect_label)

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
	if _current_instance_id != instance_id:
		_current_instance_id = instance_id
		_rel_signature = ""
		_hist_signature = ""
		_outcome_box.visible = false
	visible = true
	if _influence_open:
		_sync_slider_to_instance()
	refresh_content()


func close_panel() -> void:
	visible = false
	_inspection_expanded = false
	_influence_open = false
	_inspection_box.visible = false
	_influence_box.visible = false
	_outcome_box.visible = false
	if _actions_container != null:
		_actions_container.visible = true


func is_pinned() -> bool:
	return _is_pinned


func is_technical_mode() -> bool:
	return _technical_mode


func set_technical_mode(enabled: bool) -> void:
	if _technical_mode == enabled:
		return
	_technical_mode = enabled
	UiThemeFactory.style_button(_btn_tech, _technical_mode, 5)
	for lbl_v in _prop_val_labels.values():
		lbl_v.visible = _technical_mode
	_tech_meta_label.visible = _technical_mode
	_rel_signature = ""
	_hist_signature = ""
	refresh_texts()
	technical_mode_toggled.emit(_technical_mode)


func show_intervention_outcome(outcome_text: String) -> void:
	if outcome_text.strip_edges() == "":
		_outcome_box.visible = false
		return
	_outcome_label.text = outcome_text
	_outcome_box.visible = true


func set_inspection_expanded(expanded: bool) -> void:
	_inspection_expanded = expanded
	_inspection_box.visible = expanded
	if expanded:
		_influence_open = false
		_influence_box.visible = false
	_sync_actions_visibility()
	refresh_content()


func set_influence_open(open_flag: bool) -> void:
	_influence_open = open_flag
	_influence_box.visible = open_flag
	if open_flag:
		_inspection_expanded = false
		_inspection_box.visible = false
		_sync_slider_to_instance()
	_sync_actions_visibility()
	refresh_content()


func _sync_actions_visibility() -> void:
	if _actions_container != null:
		_actions_container.visible = (not _influence_open) and (not _inspection_expanded)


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
	_inf_value_label.visible = _technical_mode

	var inst := _engine.state.get_instance(_current_instance_id)
	var preview := UniverseInterpreter.describe_tuning_preview(preview_freq, inst, _engine.state, _engine.definitions, _loc)
	var q_key := String(preview.get("quality_key", "HARMONY_MODERATE"))
	var tone := String(preview.get("tone", "calm"))
	_inf_harmony_label.text = _loc.tr_key("INFLUENCE_PREVIEW_HARMONY", [_loc.tr_key(q_key)])
	if tone == "peak":
		_inf_harmony_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	elif tone == "warn":
		_inf_harmony_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.72))
	else:
		_inf_harmony_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)
	_inf_expect_label.text = String(preview.get("explanation", ""))


func _on_tech_toggled() -> void:
	set_technical_mode(not _technical_mode)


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
	if _active_tab == "relationships" and _current_instance_id != "":
		relationships_tab_opened.emit(_current_instance_id)
	refresh_content()


func refresh_texts() -> void:
	_hdr_title.text = "◎  " + _loc.tr_key("FOCUS_TITLE")
	_btn_tech.tooltip_text = _loc.tr_key("TECH_DETAILS_HIDE" if _technical_mode else "TECH_DETAILS_SHOW")
	_btn_pin.tooltip_text = _loc.tr_key("FOCUS_PIN_TOOLTIP")
	_btn_close.tooltip_text = _loc.tr_key("FOCUS_CLOSE_TOOLTIP")
	_btn_tab_props.text = _loc.tr_key("FOCUS_TAB_PROPERTIES")
	_btn_tab_rels.text = _loc.tr_key("FOCUS_TAB_RELATIONSHIPS")
	_btn_tab_hist.text = _loc.tr_key("FOCUS_TAB_HISTORY")
	_btn_hist_important.text = _loc.tr_key("HIST_FILTER_IMPORTANT")
	_btn_hist_all.text = _loc.tr_key("HIST_FILTER_ALL")
	_actions_header.text = _loc.tr_key("FOCUS_SECTION_ACTIONS")
	_insp_header.text = _loc.tr_key("INSPECTION_HEADER")
	_insp_note.text = _loc.tr_key("INSPECTION_READONLY_NOTE")
	_btn_insp_return.text = _loc.tr_key("INSPECTION_RETURN")

	_inf_header.text = "∿  " + _loc.tr_key("INFLUENCE_TITLE")
	_inf_hint.text = _loc.tr_key("INFLUENCE_HINT")
	_inf_low_label.text = _loc.tr_key("INFLUENCE_SCALE_LOW")
	_inf_high_label.text = _loc.tr_key("INFLUENCE_SCALE_HIGH")
	_btn_inf_apply.text = _loc.tr_key("INFLUENCE_APPLY")
	_btn_inf_cancel.text = _loc.tr_key("INFLUENCE_CANCEL")
	_btn_influence.text = "∿  " + _loc.tr_key("ACTION_INFLUENCE_RESONANCE_P1")

	for prop_id in _prop_key_labels.keys():
		var info: Dictionary = _prop_key_labels[prop_id]
		var lbl: Label = info["label"]
		lbl.text = "%s  %s" % [String(info["icon"]), _loc.tr_key(String(info["key"]))]
		lbl.tooltip_text = UniverseInterpreter.get_property_explanation(String(prop_id), _loc)
		lbl.mouse_filter = Control.MOUSE_FILTER_STOP

	_refresh_context_action_buttons()

	_rel_signature = ""
	_hist_signature = ""
	refresh_content()


func refresh_content() -> void:
	UiThemeFactory.style_button(_btn_tab_props, _active_tab == "properties", 5)
	UiThemeFactory.style_button(_btn_tab_rels, _active_tab == "relationships", 5)
	UiThemeFactory.style_button(_btn_tab_hist, _active_tab == "history", 5)
	UiThemeFactory.style_button(_btn_hist_important, not _history_show_all, 4)
	UiThemeFactory.style_button(_btn_hist_all, _history_show_all, 4)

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
	_status_label.text = "·  ◉ %s · %s" % [_loc.tr_key(active_state_key), _loc.tr_key(inst.knowledge_status)]

	# Technische Metadaten (ID & ggf. Entwicklungs-Hinweis) erscheinen NUR im Technikmodus!
	var meta_parts := [_loc.tr_key("TECH_ID_LABEL", [inst.instance_id])]
	if bool(def_data.get("is_test_fixture", false)):
		meta_parts.append(_loc.tr_key("TECH_DEBUG_BADGE"))
	_tech_meta_label.text = " · ".join(meta_parts)
	_tech_meta_label.visible = _technical_mode

	_overview_label.text = UniverseInterpreter.describe_manifestation_overview(inst, _engine.state, _engine.definitions, _loc)
	_desc_label.text = _loc.tr_key(String(def_data.get("description_key", "")))

	var is_analyzed := inst.knowledge_status == "KNOWLEDGE_ANALYZED"
	_btn_investigate.text = "⌕  " + _loc.tr_key("ACTION_INVESTIGATE_DONE" if is_analyzed else "ACTION_INVESTIGATE_NOW")
	UiThemeFactory.style_button(_btn_investigate, not is_analyzed, 6)
	_refresh_context_action_buttons()

	_update_properties_in_place(inst)
	if _active_tab == "relationships":
		_update_relationships(inst)
	elif _active_tab == "history":
		_update_history(inst)

	if _influence_open:
		_update_influence_preview()

	if _inspection_expanded:
		var ap: Dictionary = def_data.get("autonomous_process", {})
		var insp_lines := [
			_overview_label.text,
			_flow_summary_label.text,
		]
		if _technical_mode:
			insp_lines.append(_loc.tr_key("INSPECTION_DEF_LABEL", [inst.definition_id]))
			insp_lines.append(_loc.tr_key("INSPECTION_PROCESS_LABEL", [String(ap.get("process_id", "-"))]))
			insp_lines.append(_loc.tr_key("INSPECTION_SEED_LABEL", [str(_engine.state.seed)]))
		_insp_details.text = "\n".join(insp_lines)


func _refresh_context_action_buttons() -> void:
	if _engine == null or _loc == null:
		return
	var inf_unlocked := ActivityProgressionSystem.is_activity_unlocked(_engine.state, "influence")
	_btn_influence.disabled = false
	_btn_influence.modulate = Color(1.0, 1.0, 1.0, 1.0) if inf_unlocked else Color(0.84, 0.86, 0.96, 0.78)
	_btn_influence.tooltip_text = _loc.tr_key("ACT_HINT_INFLUENCE" if inf_unlocked else "ACT_UNLOCK_INFLUENCE")

	for item in _locked_action_buttons:
		var act_id := String(item["act"])
		var b: Button = item["button"]
		var unlocked := ActivityProgressionSystem.is_activity_unlocked(_engine.state, act_id)
		b.disabled = not unlocked
		if unlocked:
			b.text = _loc.tr_key(String(item["key"]))
			b.modulate = Color(1.0, 1.0, 1.0, 1.0)
			var spec := ActivityProgressionSystem.get_spec(act_id)
			b.tooltip_text = _loc.tr_key(String(spec.get("desc_key", "")))
		else:
			b.text = "◇ " + _loc.tr_key(String(item["locked_key"]))
			b.modulate = Color(0.76, 0.78, 0.92, 0.62)
			var spec := ActivityProgressionSystem.get_spec(act_id)
			b.tooltip_text = _loc.tr_key(String(spec.get("unlock_key", "ACT_STATUS_LOCKED")))


func _update_properties_in_place(inst: ManifestationInstance) -> void:
	var paused := _engine.state.is_paused
	var is_analyzed := inst.knowledge_status == "KNOWLEDGE_ANALYZED"
	var hidden_until_analyzed := ["stability", "coherence", "energy_potential"]
	var values := {
		"frequency_hz": [inst.frequency_hz, _loc.tr_key("UNIT_HZ", [_loc.format_decimal(inst.frequency_hz, 3)]), inst.delta_frequency_hz, 0.0005],
		"resonance": [inst.resonance, _loc.format_decimal(inst.resonance, 3), inst.delta_resonance, 0.0005],
		"stability": [inst.stability, _loc.format_decimal(inst.stability, 3), inst.delta_stability, 0.0005],
		"intensity": [inst.intensity, _loc.format_decimal(inst.intensity, 3), inst.delta_intensity, 0.0005],
		"coherence": [inst.coherence, _loc.format_decimal(inst.coherence, 3), inst.delta_coherence, 0.0005],
		"energy_potential": [inst.energy_potential, _loc.format_decimal(inst.energy_potential, 2), inst.delta_energy_potential, 0.005],
	}
	for prop_id in values.keys():
		var entry: Array = values[prop_id]
		var raw_val := float(entry[0])
		var formatted_val := String(entry[1])
		var delta_val := float(entry[2])
		var eps := float(entry[3])

		var interp := UniverseInterpreter.interpret_property(prop_id, raw_val, _loc)
		var veiled := (not is_analyzed) and (not _technical_mode) and hidden_until_analyzed.has(prop_id)
		var lbl_interp: Label = _prop_interp_labels[prop_id]
		if veiled:
			lbl_interp.text = "◇ " + _loc.tr_key("PROP_UNEXAMINED")
			lbl_interp.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		else:
			lbl_interp.text = String(interp.get("label", ""))
			var tone := String(interp.get("tone", "calm"))
			if tone == "peak":
				lbl_interp.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
			elif tone == "warn":
				lbl_interp.add_theme_color_override("font_color", Color(1.0, 0.56, 0.74))
			elif tone == "good":
				lbl_interp.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
			else:
				lbl_interp.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)

		var lbl_v: Label = _prop_val_labels[prop_id]
		lbl_v.text = formatted_val
		lbl_v.visible = _technical_mode

		var bar: ProgressBar = _prop_bars[prop_id]
		bar.value = 0.0 if veiled else (float(interp.get("ratio", 0.5)) * 100.0)

		var lbl_t: Label = _prop_trend_labels[prop_id]
		if paused or absf(delta_val) < eps:
			lbl_t.text = "·"
			lbl_t.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		elif delta_val > 0.0:
			lbl_t.text = "▲"
			lbl_t.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		else:
			lbl_t.text = "▼"
			lbl_t.add_theme_color_override("font_color", UiThemeFactory.TEXT_VIOLET)

	# Verstaendliche Energiefluss-Zusammenfassung (plus Rate im Technikmodus)
	var flows := _engine.state.get_energy_flows_for(inst.instance_id)
	var flow_parts: Array[String] = []
	for f in flows:
		var f_state := String(f.get("state", "dormant"))
		var rate := float(f.get("rate_per_sec", 0.0))
		if f_state == "active" and rate > 0.01:
			var is_out := String(f.get("source_id", "")) == inst.instance_id
			var partner_id := String(f.get("target_id", "")) if is_out else String(f.get("source_id", ""))
			var partner_name := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, partner_id)
			var base_str := _loc.tr_key("FLOW_HUMAN_OUT" if is_out else "FLOW_HUMAN_IN", [partner_name])
			if _technical_mode:
				var sign_str := "−" if is_out else "+"
				base_str += " (%s%s/s)" % [sign_str, _loc.format_decimal(rate, 2)]
			flow_parts.append("⚡ " + base_str)
		elif f_state == "interrupted":
			flow_parts.append("⚡ " + _loc.tr_key("FLOW_HUMAN_INTERRUPTED"))
	if flow_parts.is_empty():
		_flow_summary_label.text = "⚡ " + _loc.tr_key("FLOW_HUMAN_DORMANT")
		_flow_summary_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	else:
		_flow_summary_label.text = "\n".join(flow_parts)
		_flow_summary_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)


func _update_relationships(inst: ManifestationInstance) -> void:
	var rels := _engine.state.get_relationships_for(inst.instance_id)
	var flows := _engine.state.get_energy_flows_for(inst.instance_id)
	var flow_by_rel: Dictionary = {}
	for f in flows:
		flow_by_rel[String(f.get("relationship_id", ""))] = f

	var sig_parts: Array[String] = []
	for rel in rels:
		sig_parts.append(String(rel.get("relationship_id", "")))
	var sig := "%s|%s|%s" % ["|".join(sig_parts), str(_technical_mode), _loc.get_locale()]

	if sig != _rel_signature:
		_rel_signature = sig
		_rel_cards.clear()
		for c in _rels_container.get_children():
			c.queue_free()

		if rels.is_empty():
			var empty_lbl := Label.new()
			empty_lbl.text = _loc.tr_key("FOCUS_NO_RELATIONSHIPS")
			empty_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			empty_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
			_rels_container.add_child(empty_lbl)
			return

		for rel in rels:
			var rel_id := String(rel["relationship_id"])
			var target_id := String(rel["target_id"]) if String(rel["source_id"]) == inst.instance_id else String(rel["source_id"])

			var card := PanelContainer.new()
			card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_SUBTLE, UiThemeFactory.BG_PANEL_ALT))
			_rels_container.add_child(card)

			var cv := VBoxContainer.new()
			cv.add_theme_constant_override("separation", 4)
			card.add_child(cv)

			var title_btn := Button.new()
			title_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			title_btn.pressed.connect(func() -> void: relationship_target_clicked.emit(target_id))
			UiThemeFactory.style_button(title_btn, false, 5)
			cv.add_child(title_btn)

			var quality_lbl := Label.new()
			quality_lbl.add_theme_font_size_override("font_size", 12)
			cv.add_child(quality_lbl)

			var explain_lbl := Label.new()
			explain_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			explain_lbl.add_theme_font_size_override("font_size", 11)
			explain_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
			cv.add_child(explain_lbl)

			var flow_lbl := Label.new()
			flow_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			flow_lbl.add_theme_font_size_override("font_size", 11)
			flow_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
			cv.add_child(flow_lbl)

			var tech_lbl := Label.new()
			tech_lbl.add_theme_font_size_override("font_size", 10)
			tech_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
			tech_lbl.visible = _technical_mode
			cv.add_child(tech_lbl)

			_rel_cards[rel_id] = {
				"title_btn": title_btn,
				"quality_lbl": quality_lbl,
				"explain_lbl": explain_lbl,
				"flow_lbl": flow_lbl,
				"tech_lbl": tech_lbl,
				"target_id": target_id,
			}

	for rel in rels:
		var rel_id := String(rel["relationship_id"])
		if not _rel_cards.has(rel_id):
			continue
		var card_info: Dictionary = _rel_cards[rel_id]
		var target_id := String(card_info["target_id"])
		var target_name := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, target_id)
		var q := UniverseInterpreter.describe_relationship_quality(rel, _loc)

		var title_btn: Button = card_info["title_btn"]
		title_btn.text = "↔  %s" % target_name
		title_btn.tooltip_text = _loc.tr_key("REL_FOCUS_HINT")

		var quality_lbl: Label = card_info["quality_lbl"]
		quality_lbl.text = "◉  %s" % String(q["badge"])
		var tone := String(q["tone"])
		if tone == "peak":
			quality_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		elif tone == "warn":
			quality_lbl.add_theme_color_override("font_color", Color(1.0, 0.50, 0.72))
		else:
			quality_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)

		var explain_lbl: Label = card_info["explain_lbl"]
		explain_lbl.text = String(q["explain"])

		var flow: Dictionary = flow_by_rel.get(rel_id, {})
		var flow_lbl: Label = card_info["flow_lbl"]
		if not flow.is_empty() and String(flow.get("state", "")) == "active" and float(flow.get("rate_per_sec", 0.0)) > 0.01:
			var is_out := String(flow.get("source_id", "")) == inst.instance_id
			flow_lbl.text = "⚡  " + _loc.tr_key("FLOW_HUMAN_OUT" if is_out else "FLOW_HUMAN_IN", [target_name])
			flow_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		elif not flow.is_empty() and String(flow.get("state", "")) == "interrupted":
			flow_lbl.text = "⚡  " + _loc.tr_key("FLOW_HUMAN_INTERRUPTED")
			flow_lbl.add_theme_color_override("font_color", Color(1.0, 0.55, 0.70))
		else:
			flow_lbl.text = "⚡  " + _loc.tr_key("FLOW_HUMAN_DORMANT")
			flow_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)

		var tech_lbl: Label = card_info["tech_lbl"]
		tech_lbl.visible = _technical_mode
		if _technical_mode:
			var strength_str := _loc.format_decimal(float(rel.get("strength", 0.0)), 3)
			var harmony_str := _loc.format_decimal(float(rel.get("harmony", 0.5)), 2)
			var detail := _loc.tr_key("REL_COUPLING_DETAIL", [strength_str, harmony_str])
			if not flow.is_empty():
				detail += " · %s/s (%s)" % [
					_loc.format_decimal(float(flow.get("rate_per_sec", 0.0)), 2),
					_loc.tr_key("FLOW_TOTAL_LABEL", [_loc.format_decimal(float(flow.get("total_transferred", 0.0)), 1)]),
				]
			tech_lbl.text = detail


func _update_history(inst: ManifestationInstance) -> void:
	var all_events := _engine.state.get_history_for(inst.instance_id, 28)
	var events: Array[Dictionary] = []
	var show_all := _history_show_all or _technical_mode
	for ev in all_events:
		if show_all or UniverseInterpreter.is_player_significant_event(ev):
			events.append(ev)
			if events.size() >= 14:
				break

	var latest_id := String(events[0].get("event_id", "")) if not events.is_empty() else "none"
	var sig := "%s|%d|%s|%s|%s" % [latest_id, events.size(), str(show_all), str(_technical_mode), _loc.get_locale()]
	if sig == _hist_signature:
		return
	_hist_signature = sig

	for c in _hist_items_box.get_children():
		c.queue_free()

	if events.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = _loc.tr_key("FOCUS_NO_HISTORY")
		empty_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		_hist_items_box.add_child(empty_lbl)
		return

	for ev in events:
		var ev_type := String(ev.get("event_type", ""))
		var cat := UniverseInterpreter.classify_event(ev_type)
		var cat_label := _get_category_badge(cat)
		var summary := UniverseInterpreter.format_event_text(ev, _engine.state, _engine.definitions, _loc, _technical_mode)
		var t_str := _loc.format_decimal(float(ev.get("sim_time", 0.0)), 1)

		var item_lbl := Label.new()
		if _technical_mode:
			item_lbl.text = "[%s s · %s] %s" % [t_str, cat_label, summary]
		else:
			item_lbl.text = "• %s · %s" % [cat_label, summary]
		item_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		item_lbl.add_theme_font_size_override("font_size", 11)
		match cat:
			"player":
				item_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
			"insight":
				item_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.48))
			"resonance":
				item_lbl.add_theme_color_override("font_color", Color(0.78, 0.62, 1.0))
			"energy_flow":
				item_lbl.add_theme_color_override("font_color", Color(0.45, 0.92, 0.96))
			_:
				item_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		_hist_items_box.add_child(item_lbl)


func _get_category_badge(cat: String) -> String:
	match cat:
		"player":
			return _loc.tr_key("HIST_CAT_PLAYER")
		"insight":
			return _loc.tr_key("HIST_CAT_INSIGHT")
		"resonance":
			return _loc.tr_key("HIST_CAT_RESONANCE")
		"energy_flow":
			return _loc.tr_key("HIST_CAT_ENERGY")
		_:
			return _loc.tr_key("HIST_CAT_AUTONOMOUS")


## Liefert die exakt synchronisierten technischen Eigenschaftstexte (fuer P0/P1 Konsistenztests).
func get_displayed_property_texts() -> Dictionary:
	var out: Dictionary = {}
	for prop_id in _prop_val_labels.keys():
		var lbl: Label = _prop_val_labels[prop_id]
		out[prop_id] = lbl.text
	out["energy_flow_summary"] = _flow_summary_label.text
	return out


## Liefert die verstaendlichen Spieler-Interpretationstexte im Eigenschaften-Tab (fuer P1.1 Tests).
func get_displayed_interpretation_texts() -> Dictionary:
	var out: Dictionary = {}
	for prop_id in _prop_interp_labels.keys():
		var lbl: Label = _prop_interp_labels[prop_id]
		out[prop_id] = lbl.text
	out["overview"] = _overview_label.text
	out["energy_flow_summary"] = _flow_summary_label.text
	out["tech_meta_visible"] = _tech_meta_label.visible
	return out
