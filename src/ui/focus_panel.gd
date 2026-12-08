class_name FocusPanel
extends PanelContainer

## Kontextabhaengiges rechtes Informations- & Interaktionspanel gemaess der neuen Referenzgrafik:
## - Kosmisches Portrait-Banner oben + kompakte Kopf-Steuerung (Expertenansicht, Pin, Schliessen)
## - Manifestationsname + farbige qualitative Zustands-Pills ([Harmonisch] [Stabil] [Reaktiv])
## - Verstaendliche Beschreibung ohne technische Zahlenwand in der normalen Spieleransicht
## - Direkte "Interaktionen"-Buttons (Resonanzimpuls senden, Verbinden, Energie zufuehren, Modulieren/Stabilisieren)
## - Visueller "Beobachtung"-Entwicklungsstreifen (3 Stufen: Keim -> Resonant -> Entfaltet)
## - Optionale Expertenansicht ("Technische Details") & Tabs fuer Beziehungen / Verlauf / Rohwerte

signal close_requested()
signal pin_toggled(pinned: bool)
signal investigate_requested(instance_id: String)
signal frequency_tune_requested(instance_id: String, target_frequency_hz: float)
signal relationship_target_clicked(target_instance_id: String)
signal relationships_tab_opened(instance_id: String)
signal technical_mode_toggled(enabled: bool)
signal activity_shortcut_requested(activity_id: String, instance_id: String)
signal direct_interaction_requested(action_id: String, instance_id: String)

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

# Kopfbereich & Portrait
var _portrait_banner: ManifestationPortraitBanner
var _btn_tech: Button
var _btn_pin: Button
var _btn_close: Button
var _name_label: Label
var _category_label: Label
var _status_label: Label
var _tech_meta_label: Label
var _pills_row: HFlowContainer
var _overview_label: Label
var _desc_label: Label
var _outcome_box: PanelContainer
var _outcome_label: Label

# Interaktionen-Block (wie Referenzgrafik!)
var _interactions_hdr: Label
var _interactions_box: VBoxContainer
var _last_interactions_sig: String = ""

# Beobachtung (3-stufiger Entwicklungsstreifen wie Referenzgrafik!)
var _obs_hdr: Label
var _obs_banners: Array[ManifestationPortraitBanner] = []
var _obs_stage_labels: Array[Label] = []

# Kompakte Reiter fuer vertiefte Einsicht (Beziehungen / Verlauf / Eigenschaften)
var _btn_tab_props: Button
var _btn_tab_rels: Button
var _btn_tab_hist: Button
var _props_container: VBoxContainer
var _rels_container: VBoxContainer
var _hist_container: VBoxContainer
var _hist_items_box: VBoxContainer

# Kompatible Live-Property-Referenzen (bleiben fuer Expertenansicht & Live-Sync-Tests voll aktiv!)
var _prop_key_labels: Dictionary = {}
var _prop_interp_labels: Dictionary = {}
var _prop_val_labels: Dictionary = {}
var _prop_trend_labels: Dictionary = {}
var _prop_bars: Dictionary = {}
var _flow_summary_box: PanelContainer
var _flow_summary_label: Label

var _rel_signature: String = ""
var _hist_signature: String = ""
var _pills_signature: String = ""

# Inline Feinabstimmung (Frequenz-Tuner)
var _influence_box: PanelContainer
var _inf_header: Label
var _inf_hint: Label
var _inf_slider: HSlider
var _inf_value_label: Label
var _inf_harmony_label: Label
var _inf_expect_label: Label
var _btn_inf_apply: Button
var _btn_inf_cancel: Button


func setup(loc: LocalizationService, engine: SimulationEngine) -> void:
	_loc = loc
	_engine = engine

	add_theme_stylebox_override("panel", UiThemeFactory.create_glass_card_style(16, Color(0.46, 0.56, 0.96, 0.65), Color(0.036, 0.045, 0.125, 0.86)))
	custom_minimum_size = Vector2(340, 440)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 8)
	scroll.add_child(root)

	# 1. Kosmisches Portrait-Banner mit ueberlagerten Mini-Icons (Experte / Pin / Schliessen)
	var banner_frame := PanelContainer.new()
	var b_sb := StyleBoxFlat.new()
	b_sb.bg_color = Color(0.02, 0.028, 0.085, 0.95)
	b_sb.border_color = Color(0.44, 0.56, 0.96, 0.55)
	b_sb.set_border_width_all(1)
	b_sb.set_corner_radius_all(10)
	b_sb.content_margin_left = 0
	b_sb.content_margin_right = 0
	b_sb.content_margin_top = 0
	b_sb.content_margin_bottom = 0
	banner_frame.add_theme_stylebox_override("panel", b_sb)
	banner_frame.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	root.add_child(banner_frame)

	var banner_stack := Control.new()
	banner_stack.custom_minimum_size = Vector2(308, 92)
	banner_frame.add_child(banner_stack)

	_portrait_banner = ManifestationPortraitBanner.new("crystalline_resonance", false, 1)
	_portrait_banner.set_anchors_preset(Control.PRESET_FULL_RECT)
	banner_stack.add_child(_portrait_banner)

	var top_btns := HBoxContainer.new()
	top_btns.anchor_left = 1.0
	top_btns.anchor_right = 1.0
	top_btns.anchor_top = 0.0
	top_btns.offset_left = -104
	top_btns.offset_right = -8
	top_btns.offset_top = 6
	top_btns.offset_bottom = 32
	top_btns.add_theme_constant_override("separation", 4)
	banner_stack.add_child(top_btns)

	_btn_tech = Button.new()
	_btn_tech.custom_minimum_size = Vector2(26, 26)
	_btn_tech.text = "⚙"
	_btn_tech.pressed.connect(_on_tech_toggled)
	UiThemeFactory.style_button(_btn_tech, false, 6)
	top_btns.add_child(_btn_tech)

	_btn_pin = Button.new()
	_btn_pin.custom_minimum_size = Vector2(26, 26)
	_btn_pin.text = "◈"
	_btn_pin.pressed.connect(_on_pin_pressed)
	UiThemeFactory.style_button(_btn_pin, false, 6)
	top_btns.add_child(_btn_pin)

	_btn_close = Button.new()
	_btn_close.custom_minimum_size = Vector2(26, 26)
	_btn_close.text = "✕"
	_btn_close.pressed.connect(func() -> void: close_requested.emit())
	UiThemeFactory.style_button(_btn_close, false, 6)
	top_btns.add_child(_btn_close)

	# 2. Name + Qualitative Zustands-Pills ([Harmonisch] [Stabil] [Reaktiv])
	_name_label = Label.new()
	_name_label.add_theme_font_size_override("font_size", 19)
	_name_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	root.add_child(_name_label)

	_pills_row = HFlowContainer.new()
	_pills_row.add_theme_constant_override("h_separation", 6)
	_pills_row.add_theme_constant_override("v_separation", 4)
	root.add_child(_pills_row)

	# Versteckte/sekundaere Typzeile (nur in Expertenansicht oder kompakt)
	var meta_row := HBoxContainer.new()
	meta_row.add_theme_constant_override("separation", 6)
	root.add_child(meta_row)

	_category_label = Label.new()
	_category_label.add_theme_font_size_override("font_size", 11)
	_category_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	meta_row.add_child(_category_label)

	_status_label = Label.new()
	_status_label.add_theme_font_size_override("font_size", 11)
	_status_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	meta_row.add_child(_status_label)

	_tech_meta_label = Label.new()
	_tech_meta_label.add_theme_font_size_override("font_size", 10)
	_tech_meta_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
	_tech_meta_label.visible = false
	root.add_child(_tech_meta_label)

	# 3. Verstaendliche, lebendige Zustandsbeschreibung (wie Referenzgrafik)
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

	# Kausales Rueckmeldungsbanner nach Interaktion
	_outcome_box = PanelContainer.new()
	_outcome_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(9, UiThemeFactory.BORDER_ACTIVE, Color(0.06, 0.14, 0.28, 0.90), false))
	_outcome_box.visible = false
	root.add_child(_outcome_box)

	_outcome_label = Label.new()
	_outcome_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outcome_label.add_theme_font_size_override("font_size", 11)
	_outcome_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	_outcome_box.add_child(_outcome_label)

	# 4. Sektion "Interaktionen" (genau wie Referenzgrafik!)
	var inter_hdr_row := HBoxContainer.new()
	inter_hdr_row.add_theme_constant_override("separation", 6)
	root.add_child(inter_hdr_row)

	var inter_ic := CosmicIcon.new("spark_energy", Vector2(14, 14), UiThemeFactory.TEXT_VIOLET)
	inter_hdr_row.add_child(inter_ic)

	_interactions_hdr = Label.new()
	_interactions_hdr.add_theme_font_size_override("font_size", 12)
	_interactions_hdr.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	inter_hdr_row.add_child(_interactions_hdr)

	_interactions_box = VBoxContainer.new()
	_interactions_box.add_theme_constant_override("separation", 6)
	root.add_child(_interactions_box)

	# Optionaler Inline-Frequenz-Tuner (wenn Spieler Feinabstimmung waehlt oder Tests ihn oeffnen)
	_build_influence_drawer(root)

	# 5. Sektion "Beobachtung" – 3-stufiger Entwicklungsstreifen (Keim -> Resonant -> Entfaltet)
	var obs_hdr_row := HBoxContainer.new()
	obs_hdr_row.add_theme_constant_override("separation", 6)
	root.add_child(obs_hdr_row)

	var obs_ic := CosmicIcon.new("eye_observe", Vector2(14, 14), UiThemeFactory.TEXT_CYAN)
	obs_hdr_row.add_child(obs_ic)

	_obs_hdr = Label.new()
	_obs_hdr.add_theme_font_size_override("font_size", 12)
	_obs_hdr.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	obs_hdr_row.add_child(_obs_hdr)

	var obs_strip := HBoxContainer.new()
	obs_strip.alignment = BoxContainer.ALIGNMENT_CENTER
	obs_strip.add_theme_constant_override("separation", 6)
	root.add_child(obs_strip)

	for st_i in range(3):
		if st_i > 0:
			var arr := Label.new()
			arr.text = "›"
			arr.add_theme_font_size_override("font_size", 16)
			arr.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
			obs_strip.add_child(arr)

		var st_v := VBoxContainer.new()
		st_v.add_theme_constant_override("separation", 2)
		obs_strip.add_child(st_v)

		var mini_b := ManifestationPortraitBanner.new("crystalline_resonance", true, st_i)
		mini_b.custom_minimum_size = Vector2(76, 54)
		st_v.add_child(mini_b)
		_obs_banners.append(mini_b)

		var st_lbl := Label.new()
		st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st_lbl.add_theme_font_size_override("font_size", 9)
		st_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		st_v.add_child(st_lbl)
		_obs_stage_labels.append(st_lbl)

	# 6. Kompakte Detail-Reiter (Beziehungen | Verlauf | Eigenschaften / Expertenwerte)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 5)
	root.add_child(tabs)

	_btn_tab_props = Button.new()
	_btn_tab_props.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_props.add_theme_font_size_override("font_size", 11)
	_btn_tab_props.pressed.connect(func() -> void: _set_tab("properties"))
	tabs.add_child(_btn_tab_props)

	_btn_tab_rels = Button.new()
	_btn_tab_rels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_rels.add_theme_font_size_override("font_size", 11)
	_btn_tab_rels.pressed.connect(func() -> void: _set_tab("relationships"))
	tabs.add_child(_btn_tab_rels)

	_btn_tab_hist = Button.new()
	_btn_tab_hist.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_tab_hist.add_theme_font_size_override("font_size", 11)
	_btn_tab_hist.pressed.connect(func() -> void: _set_tab("history"))
	tabs.add_child(_btn_tab_hist)

	_props_container = VBoxContainer.new()
	_props_container.add_theme_constant_override("separation", 5)
	root.add_child(_props_container)
	_build_properties_rows()

	_rels_container = VBoxContainer.new()
	_rels_container.add_theme_constant_override("separation", 5)
	_rels_container.visible = false
	root.add_child(_rels_container)

	_hist_container = VBoxContainer.new()
	_hist_container.add_theme_constant_override("separation", 5)
	_hist_container.visible = false
	root.add_child(_hist_container)

	_hist_items_box = VBoxContainer.new()
	_hist_items_box.add_theme_constant_override("separation", 4)
	_hist_container.add_child(_hist_items_box)

	visible = false
	_set_tab("properties")
	refresh_texts()


func _build_properties_rows() -> void:
	var rows := [
		{"id": "frequency_hz", "key": "PROP_FREQUENCY", "max": 1.5},
		{"id": "resonance", "key": "PROP_RESONANCE", "max": 1.0},
		{"id": "stability", "key": "PROP_STABILITY", "max": 1.0},
		{"id": "intensity", "key": "PROP_INTENSITY", "max": 1.0},
		{"id": "coherence", "key": "PROP_COHERENCE", "max": 1.0},
		{"id": "energy_potential", "key": "PROP_ENERGY", "max": 160.0},
	]
	for spec in rows:
		var pid := String(spec["id"])
		var row_box := VBoxContainer.new()
		row_box.add_theme_constant_override("separation", 2)
		_props_container.add_child(row_box)

		var top_line := HBoxContainer.new()
		top_line.add_theme_constant_override("separation", 5)
		row_box.add_child(top_line)

		var kl := Label.new()
		kl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kl.add_theme_font_size_override("font_size", 11)
		kl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		top_line.add_child(kl)

		var il := Label.new()
		il.add_theme_font_size_override("font_size", 11)
		il.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		top_line.add_child(il)

		var vl := Label.new()
		vl.add_theme_font_size_override("font_size", 10)
		vl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		vl.visible = false
		top_line.add_child(vl)

		var tl := Label.new()
		tl.custom_minimum_size = Vector2(12, 0)
		tl.add_theme_font_size_override("font_size", 10)
		top_line.add_child(tl)

		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = float(spec["max"])
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 4)
		row_box.add_child(bar)

		_prop_key_labels[pid] = kl
		_prop_interp_labels[pid] = il
		_prop_val_labels[pid] = vl
		_prop_trend_labels[pid] = tl
		_prop_bars[pid] = bar

	_flow_summary_box = PanelContainer.new()
	_flow_summary_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(7, UiThemeFactory.BORDER_SUBTLE, Color(0.05, 0.08, 0.18, 0.80), false))
	_props_container.add_child(_flow_summary_box)

	_flow_summary_label = Label.new()
	_flow_summary_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_flow_summary_label.add_theme_font_size_override("font_size", 11)
	_flow_summary_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	_flow_summary_box.add_child(_flow_summary_label)

	# In normaler Spieleransicht bleiben technische Eigenschaftszeilen kompakt verborgen,
	# bis Expertenansicht oder Untersuchung aktiv ist (P0/P1.1 Tests lesen dennoch live aus!)
	_props_container.visible = false


func _build_influence_drawer(parent: VBoxContainer) -> void:
	_influence_box = PanelContainer.new()
	_influence_box.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_ACTIVE, Color(0.048, 0.078, 0.20, 0.94), false))
	_influence_box.visible = false
	parent.add_child(_influence_box)

	var iv := VBoxContainer.new()
	iv.add_theme_constant_override("separation", 5)
	_influence_box.add_child(iv)

	_inf_header = Label.new()
	_inf_header.add_theme_font_size_override("font_size", 12)
	_inf_header.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	iv.add_child(_inf_header)

	_inf_hint = Label.new()
	_inf_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inf_hint.add_theme_font_size_override("font_size", 10)
	_inf_hint.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	iv.add_child(_inf_hint)

	_inf_slider = HSlider.new()
	_inf_slider.min_value = SimulationEngine.MIN_TUNABLE_FREQ_HZ
	_inf_slider.max_value = SimulationEngine.MAX_TUNABLE_FREQ_HZ
	_inf_slider.step = 0.005
	_inf_slider.value_changed.connect(func(_v: float) -> void:
		if not _updating_tune_slider:
			_update_influence_preview()
	)
	iv.add_child(_inf_slider)

	_inf_value_label = Label.new()
	_inf_value_label.add_theme_font_size_override("font_size", 10)
	_inf_value_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	_inf_value_label.visible = false
	iv.add_child(_inf_value_label)

	_inf_harmony_label = Label.new()
	_inf_harmony_label.add_theme_font_size_override("font_size", 11)
	_inf_harmony_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	iv.add_child(_inf_harmony_label)

	_inf_expect_label = Label.new()
	_inf_expect_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inf_expect_label.add_theme_font_size_override("font_size", 10)
	_inf_expect_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	iv.add_child(_inf_expect_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	iv.add_child(btn_row)

	_btn_inf_apply = Button.new()
	_btn_inf_apply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_inf_apply.pressed.connect(_on_influence_apply_pressed)
	UiThemeFactory.style_primary_action_button(_btn_inf_apply, 7)
	btn_row.add_child(_btn_inf_apply)

	_btn_inf_cancel = Button.new()
	_btn_inf_cancel.pressed.connect(func() -> void: set_influence_open(false))
	UiThemeFactory.style_button(_btn_inf_cancel, false, 7)
	btn_row.add_child(_btn_inf_cancel)


func show_instance(instance_id: String) -> void:
	var changed := _current_instance_id != instance_id
	_current_instance_id = instance_id
	if changed:
		_inspection_expanded = false
		_influence_open = false
		_influence_box.visible = false
		_outcome_box.visible = false
		_rel_signature = ""
		_hist_signature = ""
		_pills_signature = ""
		_last_interactions_sig = ""
	visible = instance_id != ""
	refresh_content()


func close_panel() -> void:
	_current_instance_id = ""
	_inspection_expanded = false
	_influence_open = false
	_influence_box.visible = false
	_outcome_box.visible = false
	visible = false


func is_pinned() -> bool:
	return _is_pinned


func is_technical_mode() -> bool:
	return _technical_mode


func set_technical_mode(enabled: bool) -> void:
	_technical_mode = enabled
	UiThemeFactory.style_button(_btn_tech, _technical_mode, 6)
	_tech_meta_label.visible = _technical_mode
	_inf_value_label.visible = _technical_mode
	for pid in _prop_val_labels.keys():
		(_prop_val_labels[pid] as Label).visible = _technical_mode
	if _technical_mode:
		_props_container.visible = (_active_tab == "properties")
	_hist_signature = ""
	refresh_content()
	technical_mode_toggled.emit(_technical_mode)


func set_inspection_expanded(expanded: bool) -> void:
	_inspection_expanded = expanded
	if expanded:
		_set_tab("properties")
		_props_container.visible = true
	refresh_content()


func set_influence_open(open_drawer: bool) -> void:
	_influence_open = open_drawer
	_influence_box.visible = open_drawer
	if open_drawer and _engine != null and _current_instance_id != "":
		var inst := _engine.state.get_instance(_current_instance_id)
		if inst != null:
			_updating_tune_slider = true
			_inf_slider.value = inst.frequency_hz
			_updating_tune_slider = false
			_update_influence_preview()


func show_intervention_outcome(text: String) -> void:
	if text.strip_edges() == "":
		_outcome_box.visible = false
		return
	_outcome_label.text = text
	_outcome_box.visible = true


func _on_tech_toggled() -> void:
	set_technical_mode(not _technical_mode)


func _on_pin_pressed() -> void:
	_is_pinned = not _is_pinned
	UiThemeFactory.style_button(_btn_pin, _is_pinned, 6)
	pin_toggled.emit(_is_pinned)


func _on_influence_apply_pressed() -> void:
	if _current_instance_id == "":
		return
	frequency_tune_requested.emit(_current_instance_id, float(_inf_slider.value))
	set_influence_open(false)


func _update_influence_preview() -> void:
	if _engine == null or _loc == null or _current_instance_id == "":
		return
	var inst := _engine.state.get_instance(_current_instance_id)
	if inst == null:
		return
	var target_hz := float(_inf_slider.value)
	_inf_value_label.text = _loc.tr_key("UNIT_HZ", [_loc.format_decimal(target_hz, 3)])
	var preview := UniverseInterpreter.describe_tuning_preview(target_hz, inst, _engine.state, _engine.definitions, _loc)
	_inf_harmony_label.text = String(preview.get("harmony_text", ""))
	_inf_expect_label.text = String(preview.get("expectation_text", ""))


func _set_tab(tab_id: String) -> void:
	_active_tab = tab_id
	UiThemeFactory.style_button(_btn_tab_props, tab_id == "properties", 6)
	UiThemeFactory.style_button(_btn_tab_rels, tab_id == "relationships", 6)
	UiThemeFactory.style_button(_btn_tab_hist, tab_id == "history", 6)
	# In normaler Spieleransicht bleiben Roh-Eigenschaftszeilen dezent (sichtbar in Expertenansicht oder nach explizitem Klick auf "Eigenschaften")
	_props_container.visible = (tab_id == "properties") and (_technical_mode or _inspection_expanded)
	_rels_container.visible = (tab_id == "relationships")
	_hist_container.visible = (tab_id == "history")
	if tab_id == "relationships" and _current_instance_id != "":
		relationships_tab_opened.emit(_current_instance_id)
	refresh_content()


func refresh_content() -> void:
	if _engine == null or _loc == null or _current_instance_id == "":
		return
	var inst := _engine.state.get_instance(_current_instance_id)
	if inst == null:
		close_panel()
		return

	var def_data := _engine.definitions.get_definition(inst.definition_id)
	var profile := VisualProfileRegistry.resolve_profile_id(def_data)
	var stage := ToolSystem.get_evolution_stage(inst, _engine.state)

	# 1. Portrait & 3-Stufen-Beobachtung aktualisieren
	_portrait_banner.set_visual_state(profile, maxf(0.45, inst.resonance), stage, true)
	for st_i in range(3):
		_obs_banners[st_i].set_visual_state(profile, 0.55 + float(st_i) * 0.2, st_i, st_i == stage)
		_obs_stage_labels[st_i].add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN if st_i == stage else UiThemeFactory.TEXT_MUTED)

	# 2. Kopfzeile & Qualitative Pills
	_name_label.text = _loc.tr_key(String(def_data.get("name_key", "APP_TITLE")))
	_category_label.text = _loc.tr_key(String(def_data.get("category_key", "")))
	_status_label.text = "· %s" % _loc.tr_key(inst.state_key)
	_tech_meta_label.text = "ID: %s | Def: %s | Tick: %d" % [inst.instance_id, inst.definition_id, _engine.state.tick_count]

	var pills := ToolSystem.get_trait_pills(inst, _engine.state, _engine.definitions)
	var p_sig := _loc.get_locale()
	for p in pills:
		p_sig += "|%s:%s" % [String(p["key"]), String(p["tone"])]
	if p_sig != _pills_signature:
		_pills_signature = p_sig
		for c in _pills_row.get_children():
			c.queue_free()
		for p in pills:
			var pill := PanelContainer.new()
			pill.add_theme_stylebox_override("panel", UiThemeFactory.create_pill_style(String(p["tone"])))
			var pl := Label.new()
			pl.text = _loc.tr_key(String(p["key"]))
			pl.add_theme_font_size_override("font_size", 11)
			pl.add_theme_color_override("font_color", UiThemeFactory.get_pill_text_color(String(p["tone"])))
			pill.add_child(pl)
			_pills_row.add_child(pill)

	# 3. Lebendige Beschreibung (ohne Zahlenwand)
	_overview_label.text = UniverseInterpreter.describe_manifestation_overview(inst, _engine.state, _engine.definitions, _loc)
	_desc_label.text = _loc.tr_key(String(def_data.get("description_key", "")))

	# 4. Direkte Interaktionen-Sektion (wie Referenzgrafik!)
	_rebuild_interactions(inst)

	# 5. Live-Property-Werte stets aktuell halten (fuer Expertenansicht & P0/P1.1 Sync-Tests!)
	_update_property_rows(inst)

	if _active_tab == "relationships":
		_update_relationships_tab(inst)
	elif _active_tab == "history":
		_update_history_tab(inst)


func _rebuild_interactions(inst: ManifestationInstance) -> void:
	var actions := ToolSystem.get_panel_interactions(_engine.state, inst.instance_id, _engine.definitions)
	var sig := "%s|%s|%s" % [inst.instance_id, _loc.get_locale(), inst.knowledge_status]
	for a in actions:
		sig += "|%s:%d:%d" % [String(a["id"]), 1 if bool(a["primary"]) else 0, 1 if bool(a["unlocked"]) else 0]
	if sig == _last_interactions_sig:
		return
	_last_interactions_sig = sig

	for c in _interactions_box.get_children():
		c.queue_free()

	for a in actions:
		var aid := String(a["id"])
		var is_primary := bool(a["primary"])
		var unlocked := bool(a["unlocked"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 38)
		btn.disabled = not unlocked
		if is_primary and unlocked:
			UiThemeFactory.style_primary_action_button(btn, 10)
		else:
			UiThemeFactory.style_button(btn, false, 10)
		if not unlocked and String(a["unlock_key"]) != "":
			btn.tooltip_text = _loc.tr_key(String(a["unlock_key"]))
		btn.pressed.connect(func() -> void: direct_interaction_requested.emit(aid, inst.instance_id))
		_interactions_box.add_child(btn)

		var row := HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pad := MarginContainer.new()
		pad.set_anchors_preset(Control.PRESET_FULL_RECT)
		pad.add_theme_constant_override("margin_left", 12)
		pad.add_theme_constant_override("margin_right", 12)
		pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(pad)
		pad.add_child(row)

		var ic := CosmicIcon.new(String(a["icon"]) if unlocked else "lock_padlock", Vector2(18, 18), UiThemeFactory.TEXT_CYAN if is_primary else UiThemeFactory.TEXT_SECONDARY)
		row.add_child(ic)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.text = _loc.tr_key(String(a["label_key"]))
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY if unlocked else UiThemeFactory.TEXT_MUTED)
		row.add_child(lbl)


func _update_property_rows(inst: ManifestationInstance) -> void:
	var is_analyzed := inst.knowledge_status == "KNOWLEDGE_ANALYZED"
	var values := {
		"frequency_hz": inst.frequency_hz,
		"resonance": inst.resonance,
		"stability": inst.stability,
		"intensity": inst.intensity,
		"coherence": inst.coherence,
		"energy_potential": inst.energy_potential,
	}
	var veiled_props := ["stability", "coherence", "energy_potential"]

	for pid in values.keys():
		var val := float(values[pid])
		var bar: ProgressBar = _prop_bars[pid]
		var vl: Label = _prop_val_labels[pid]
		var il: Label = _prop_interp_labels[pid]
		var tl: Label = _prop_trend_labels[pid]

		if pid == "frequency_hz":
			vl.text = _loc.tr_key("UNIT_HZ", [_loc.format_decimal(val, 3)])
		elif pid == "energy_potential":
			vl.text = _loc.format_decimal(val, 2)
		else:
			vl.text = _loc.format_decimal(val, 3)

		var is_veiled := (not is_analyzed) and (not _technical_mode) and veiled_props.has(pid)
		if is_veiled:
			il.text = _loc.tr_key("PROP_UNEXAMINED")
			il.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
			bar.value = 0.0
			tl.text = "◇"
		else:
			var interp := UniverseInterpreter.interpret_property(pid, val, _loc)
			il.text = String(interp.get("label", ""))
			il.add_theme_color_override("font_color", Color(interp.get("color", UiThemeFactory.TEXT_PRIMARY)))
			bar.value = clampf(val, bar.min_value, bar.max_value)
			var delta_v := _get_inst_delta(inst, pid)
			tl.text = "▲" if delta_v > 0.0004 else ("▼" if delta_v < -0.0004 else "·")

	var flows := _engine.state.get_energy_flows_for(inst.instance_id)
	if flows.is_empty():
		_flow_summary_label.text = _loc.tr_key("FLOW_NONE")
	else:
		var f0: Dictionary = flows[0]
		var is_out := String(f0.get("source_id", "")) == inst.instance_id
		var partner_id := String(f0.get("target_id", "")) if is_out else String(f0.get("source_id", ""))
		var partner_name := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, partner_id)
		_flow_summary_label.text = "⚡ " + _loc.tr_key("SEM_FLOW_OUT" if is_out else "SEM_FLOW_IN", [partner_name])


func _update_relationships_tab(inst: ManifestationInstance) -> void:
	var rels := _engine.state.get_relationships_for(inst.instance_id)
	var sig := "%s|%d|%s" % [inst.instance_id, rels.size(), _loc.get_locale()]
	for r in rels:
		sig += "|%s:%.2f" % [String(r.get("relationship_id", "")), float(r.get("strength", 0.0))]
	if sig == _rel_signature:
		return
	_rel_signature = sig

	for c in _rels_container.get_children():
		c.queue_free()

	if rels.is_empty():
		var emp := Label.new()
		emp.text = _loc.tr_key("REL_NONE")
		emp.add_theme_font_size_override("font_size", 11)
		emp.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		_rels_container.add_child(emp)
		return

	for rel in rels:
		var partner_id := String(rel["target_id"]) if String(rel["source_id"]) == inst.instance_id else String(rel["source_id"])
		var partner_name := UniverseInterpreter.get_instance_display_name(_engine.state, _engine.definitions, _loc, partner_id)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(9, UiThemeFactory.BORDER_SUBTLE, Color(0.05, 0.075, 0.175, 0.85), false))
		_rels_container.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var p_btn := Button.new()
		p_btn.text = "↔  %s" % partner_name
		p_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		p_btn.pressed.connect(func() -> void: relationship_target_clicked.emit(partner_id))
		UiThemeFactory.style_button(p_btn, false, 6)
		cv.add_child(p_btn)

		var desc := UniverseInterpreter.describe_relationship_quality(rel, _loc)
		var sl := Label.new()
		sl.text = "%s (%d %%)" % [String(desc["badge"]), int(round(float(rel.get("strength", 0.0)) * 100.0))]
		sl.add_theme_font_size_override("font_size", 11)
		sl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		cv.add_child(sl)


func _update_history_tab(inst: ManifestationInstance) -> void:
	var events := EventChronicleSystem.query_events(_engine.state, "all", inst.instance_id, _technical_mode, 10)
	var sig := "%s|%d|%s|%s" % [inst.instance_id, events.size(), _loc.get_locale(), str(_technical_mode)]
	if not events.is_empty():
		sig += "|%s" % String(events[0].get("event_id", ""))
	if sig == _hist_signature:
		return
	_hist_signature = sig

	for c in _hist_items_box.get_children():
		c.queue_free()

	for ev in events:
		var lbl := Label.new()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		var t_str := _loc.format_decimal(float(ev.get("sim_time", 0.0)), 1)
		lbl.text = "[%s s] %s" % [t_str, UniverseInterpreter.format_event_text(ev, _engine.state, _engine.definitions, _loc, _technical_mode)]
		_hist_items_box.add_child(lbl)


func refresh_texts() -> void:
	if _loc == null:
		return
	_interactions_hdr.text = _loc.tr_key("PANEL_SEC_INTERACTIONS")
	_obs_hdr.text = _loc.tr_key("PANEL_SEC_OBSERVATION")
	var stage_keys := ["PANEL_OBS_STAGE_1", "PANEL_OBS_STAGE_2", "PANEL_OBS_STAGE_3"]
	for i in range(mini(3, _obs_stage_labels.size())):
		_obs_stage_labels[i].text = _loc.tr_key(stage_keys[i])

	_btn_tab_props.text = _loc.tr_key("TAB_PROPERTIES")
	_btn_tab_rels.text = _loc.tr_key("TAB_RELATIONSHIPS")
	_btn_tab_hist.text = _loc.tr_key("TAB_HISTORY")

	var prop_keys := {
		"frequency_hz": "PROP_FREQUENCY",
		"resonance": "PROP_RESONANCE",
		"stability": "PROP_STABILITY",
		"intensity": "PROP_INTENSITY",
		"coherence": "PROP_COHERENCE",
		"energy_potential": "PROP_ENERGY",
	}
	for pid in prop_keys.keys():
		if _prop_key_labels.has(pid):
			(_prop_key_labels[pid] as Label).text = _loc.tr_key(String(prop_keys[pid]))

	_btn_tech.tooltip_text = _loc.tr_key("BTN_TECH_MODE_TIP")
	_btn_pin.tooltip_text = _loc.tr_key("BTN_PIN_TIP")
	_btn_close.tooltip_text = _loc.tr_key("BTN_CLOSE_TIP")

	_inf_header.text = _loc.tr_key("PANEL_ACT_TUNE_FINE")
	_inf_hint.text = _loc.tr_key("INFLUENCE_HINT")
	_btn_inf_apply.text = _loc.tr_key("BTN_INFLUENCE_APPLY")
	_btn_inf_cancel.text = _loc.tr_key("BTN_CANCEL")

	_rel_signature = ""
	_hist_signature = ""
	_pills_signature = ""
	_last_interactions_sig = ""
	refresh_content()


func get_displayed_property_texts() -> Dictionary:
	var out: Dictionary = {}
	for k in _prop_val_labels.keys():
		out[k] = (_prop_val_labels[k] as Label).text
	out["energy_flow_summary"] = _flow_summary_label.text if _flow_summary_label != null else ""
	return out


func get_displayed_interpretation_texts() -> Dictionary:
	var out: Dictionary = {}
	for k in _prop_interp_labels.keys():
		out[k] = (_prop_interp_labels[k] as Label).text
	out["overview"] = _overview_label.text if _overview_label != null else ""
	out["tech_meta_visible"] = _tech_meta_label.visible if _tech_meta_label != null else false
	return out


static func _get_inst_delta(inst: ManifestationInstance, pid: String) -> float:
	match pid:
		"frequency_hz":
			return inst.delta_frequency_hz
		"resonance":
			return inst.delta_resonance
		"stability":
			return inst.delta_stability
		"intensity":
			return inst.delta_intensity
		"coherence":
			return inst.delta_coherence
		"energy_potential":
			return inst.delta_energy_potential
	return 0.0
