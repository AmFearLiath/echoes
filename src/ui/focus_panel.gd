class_name FocusPanel
extends PanelContainer

## Kontextbezogenes rechtes Focus Panel (Screen B & erweiterte Screen C Analyseansicht).
## Zeigt ausschliesslich reale Simulationsdaten und aktualisiert Werte flackerfrei in-place.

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

var _props_container: VBoxContainer
var _rels_container: VBoxContainer
var _hist_container: VBoxContainer

# Persistente Labels fuer flackerfreie In-Place-Updates im Eigenschaften-Tab.
var _prop_key_labels: Dictionary = {}
var _prop_val_labels: Dictionary = {}
var _prop_trend_labels: Dictionary = {}

# Persistente Buttons fuer Beziehungen (verhindert Klickverlust durch staendiges queue_free).
var _rel_buttons: Dictionary = {}
var _rel_signature: String = ""
var _hist_signature: String = ""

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
	custom_minimum_size = Vector2(356, 0)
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

	# 4. Scrollbarer Informationsbereich mit drei getrennten, persistenten Containern
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 188)
	root.add_child(scroll)

	var content_stack := VBoxContainer.new()
	content_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content_stack)

	_props_container = VBoxContainer.new()
	_props_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_props_container.add_theme_constant_override("separation", 7)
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


func show_instance(instance_id: String) -> void:
	if _current_instance_id != instance_id:
		_rel_signature = ""
		_hist_signature = ""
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
	custom_minimum_size = Vector2(410 if expanded else 356, 0)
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
	UiThemeFactory.style_button(_btn_investigate, not analyzed, 6)

	if _inspection_expanded:
		var ap: Dictionary = def_data.get("autonomous_process", {})
		_insp_details.text = "%s\n%s\n%s" % [
			_loc.tr_key("INSPECTION_DEF_LABEL", [inst.definition_id]),
			_loc.tr_key("INSPECTION_PROCESS_LABEL", [String(ap.get("process_id", "-"))]),
			_loc.tr_key("INSPECTION_SEED_LABEL", [str(_engine.state.seed)]),
		]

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
		var other_inst := _engine.state.get_instance(other_id)
		var other_name := other_id
		if other_inst != null:
			var def_d := _engine.definitions.get_definition(other_inst.definition_id)
			other_name = _loc.tr_key(String(def_d.get("name_key", other_id)))
		var rel_label := _loc.tr_key(String(rel.get("relation_type", "")))
		var strength_str := _loc.format_decimal(float(rel.get("strength", 0.0)), 3)
		var harmony_str := _loc.format_decimal(float(rel.get("harmony", 0.8)), 2)
		var detail := _loc.tr_key("REL_COUPLING_DETAIL", [strength_str, harmony_str])
		var btn: Button = _rel_buttons[rel_id]
		btn.text = "↔ %s\n   %s · %s" % [other_name, rel_label, detail]


func _update_history_if_changed(inst: ManifestationInstance) -> void:
	var events := _engine.state.get_history_for(inst.instance_id, 18)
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
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		_hist_container.add_child(lbl)


func _format_history_entry(ev: Dictionary) -> String:
	var ev_type := String(ev.get("event_type", ""))
	var payload: Dictionary = ev.get("payload", {})
	if ev_type == "resonance_shift" and payload.has("resonance") and payload.has("delta"):
		var res_str := _loc.format_decimal(float(payload["resonance"]), 3)
		var d_val := float(payload["delta"])
		var d_sign := "+" if d_val >= 0.0 else ""
		var d_str := d_sign + _loc.format_decimal(d_val, 3)
		return _loc.tr_key("HIST_RESONANCE_SHIFT_DETAIL", [res_str, d_str])
	if ev_type == "state_transition" and payload.has("from") and payload.has("to"):
		var from_str := _loc.tr_key(String(payload["from"]))
		var to_str := _loc.tr_key(String(payload["to"]))
		return _loc.tr_key("HIST_STATE_TRANSITION_DETAIL", [from_str, to_str])
	if ev_type == "coupling_surge" and payload.has("strength"):
		var s_str := _loc.format_decimal(float(payload["strength"]), 3)
		return _loc.tr_key("HIST_COUPLING_SURGE", [s_str])
	return _loc.tr_key(String(ev.get("summary_key", "")))


## Liefert die aktuell im Eigenschaften-Tab dargestellten Texte (fuer UI-Konsistenztests).
func get_displayed_property_texts() -> Dictionary:
	var out: Dictionary = {}
	for prop_id in _prop_val_labels.keys():
		var lbl: Label = _prop_val_labels[prop_id]
		out[prop_id] = lbl.text
	return out
