class_name FocusPanel
extends PanelContainer

## Kontextbezogenes rechtes Focus Panel (Screen B & erweiterte Screen C Analyseansicht).
## Zeigt ausschliesslich reale Simulationsdaten und trennt Beobachtung klar von Einflussnahme.

signal close_requested()
signal pin_toggled(is_pinned: bool)
signal investigate_requested(instance_id: String)
signal relationship_target_clicked(target_instance_id: String)
signal inspection_mode_changed(active: bool)

var _loc: LocalizationService
var _engine: SimulationEngine

var _current_instance_id: String = ""
var _active_tab: String = "properties" # properties | relationships | history
var _is_pinned: bool = false
var _inspection_expanded: bool = false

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

var _content_box: VBoxContainer
var _inspection_box: PanelContainer
var _insp_header: Label
var _insp_note: Label
var _insp_details: Label
var _btn_insp_return: Button

var _actions_header: Label
var _btn_investigate: Button
var _locked_action_buttons: Array[Dictionary] = []


func setup(loc: LocalizationService, engine: SimulationEngine) -> void:
	_loc = loc
	_engine = engine
	custom_minimum_size = Vector2(348, 0)
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(12, UiThemeFactory.BORDER_SUBTLE, UiThemeFactory.BG_PANEL_ALT))

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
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
	scroll.custom_minimum_size = Vector2(0, 185)
	root.add_child(scroll)

	_content_box = VBoxContainer.new()
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_content_box)

	# 5. Erweiterte Analyseansicht (Screen C – nur bei aktiver Untersuchung sichtbar)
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

	root.add_child(HSeparator.new())

	# 6. Fester Aktionsbereich am Panel-Ende (gemaess PLAYER_INTERFACE_CONCEPT.md 21.2)
	_actions_header = Label.new()
	_actions_header.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	root.add_child(_actions_header)

	_btn_investigate = Button.new()
	_btn_investigate.pressed.connect(_on_investigate_pressed)
	UiThemeFactory.style_button(_btn_investigate, true, 6)
	root.add_child(_btn_investigate)

	for lock_key in [
		"ACTION_INFLUENCE_RESONANCE",
		"ACTION_STABILIZE",
		"ACTION_EXPERIMENT",
		"ACTION_ADJUST_CONDITIONS",
	]:
		var b := Button.new()
		b.disabled = true
		UiThemeFactory.style_button(b, false, 6)
		root.add_child(b)
		_locked_action_buttons.append({"button": b, "key": lock_key})

	visible = false
	refresh_texts()


func show_instance(instance_id: String) -> void:
	_current_instance_id = instance_id
	visible = _current_instance_id != ""
	refresh_content()


func close_panel() -> void:
	visible = false
	set_inspection_expanded(false)


func is_pinned() -> bool:
	return _is_pinned


func set_inspection_expanded(expanded: bool) -> void:
	if _inspection_expanded == expanded:
		return
	_inspection_expanded = expanded
	_inspection_box.visible = expanded
	custom_minimum_size = Vector2(405 if expanded else 348, 0)
	inspection_mode_changed.emit(expanded)
	refresh_content()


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

	for item in _locked_action_buttons:
		var b: Button = item["button"]
		b.text = _loc.tr_key(String(item["key"]))
		b.tooltip_text = _loc.tr_key("ACTIVITY_UNAVAILABLE_HINT")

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
	UiThemeFactory.style_button(_btn_investigate, not analyzed, 6)

	if _inspection_expanded:
		var ap: Dictionary = def_data.get("autonomous_process", {})
		_insp_details.text = "%s\n%s\n%s" % [
			_loc.tr_key("INSPECTION_DEF_LABEL", [inst.definition_id]),
			_loc.tr_key("INSPECTION_PROCESS_LABEL", [String(ap.get("process_id", "-"))]),
			_loc.tr_key("INSPECTION_SEED_LABEL", [str(_engine.state.seed)]),
		]

	for child in _content_box.get_children():
		child.queue_free()

	if _active_tab == "properties":
		_populate_properties(inst)
	elif _active_tab == "relationships":
		_populate_relationships(inst)
	else:
		_populate_history(inst)


func _populate_properties(inst: ManifestationInstance) -> void:
	var rows := [
		["∿", _loc.tr_key("PROP_FREQUENCY"), _loc.tr_key("UNIT_HZ", [_loc.format_decimal(inst.frequency_hz, 3)])],
		["▥", _loc.tr_key("PROP_RESONANCE"), _loc.format_decimal(inst.resonance, 2)],
		["⛨", _loc.tr_key("PROP_STABILITY"), _loc.format_decimal(inst.stability, 2)],
		["☼", _loc.tr_key("PROP_INTENSITY"), _loc.format_decimal(inst.intensity, 2)],
		["◈", _loc.tr_key("PROP_COHERENCE"), _loc.format_decimal(inst.coherence, 2)],
		["⚡", _loc.tr_key("PROP_ENERGY_POTENTIAL"), _loc.format_decimal(inst.energy_potential, 1)],
	]
	for r in rows:
		var line := HBoxContainer.new()
		var lbl_k := Label.new()
		lbl_k.text = "%s  %s" % [r[0], r[1]]
		lbl_k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl_k.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		line.add_child(lbl_k)

		var lbl_v := Label.new()
		lbl_v.text = String(r[2])
		lbl_v.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		line.add_child(lbl_v)
		_content_box.add_child(line)


func _populate_relationships(inst: ManifestationInstance) -> void:
	var rels := _engine.state.get_relationships_for(inst.instance_id)
	if rels.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = _loc.tr_key("FOCUS_NO_RELATIONSHIPS")
		empty_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		_content_box.add_child(empty_lbl)
		return

	for rel in rels:
		var other_id := String(rel["target_id"]) if String(rel["source_id"]) == inst.instance_id else String(rel["source_id"])
		var other_inst := _engine.state.get_instance(other_id)
		var other_name := other_id
		if other_inst != null:
			var def_d := _engine.definitions.get_definition(other_inst.definition_id)
			other_name = _loc.tr_key(String(def_d.get("name_key", other_id)))
		var rel_label := _loc.tr_key(String(rel.get("relation_type", "")))
		var strength_str := _loc.format_decimal(float(rel.get("strength", 0.0)), 2)

		var btn := Button.new()
		btn.text = "↔ %s · %s (%s)" % [other_name, rel_label, strength_str]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.pressed.connect(func() -> void: relationship_target_clicked.emit(other_id))
		UiThemeFactory.style_button(btn, false, 6)
		_content_box.add_child(btn)


func _populate_history(inst: ManifestationInstance) -> void:
	var events := _engine.state.get_history_for(inst.instance_id, 14)
	if events.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = _loc.tr_key("FOCUS_NO_HISTORY")
		empty_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		_content_box.add_child(empty_lbl)
		return

	for ev in events:
		var t_str := _loc.format_decimal(float(ev.get("sim_time", 0.0)), 1)
		var summary := _loc.tr_key(String(ev.get("summary_key", "")))
		var lbl := Label.new()
		lbl.text = "[%s s] %s" % [t_str, summary]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		_content_box.add_child(lbl)
