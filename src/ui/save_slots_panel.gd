class_name SaveSlotsPanel
extends PanelContainer

## Uebersichtliches Multi-Slot-Spielstandmenue fuer ECHOES (P1.3):
## Aktuellen Stand speichern, neuen Slot anlegen, Spielstand laden/fortsetzen,
## neues Universum starten und Spielstaende gezielt loeschen.

signal close_requested()
signal quick_save_requested()
signal save_new_slot_requested()
signal new_universe_requested()
signal load_slot_requested(universe_id: String)
signal delete_slot_requested(universe_id: String)

var _loc: LocalizationService
var _title_lbl: Label
var _sub_lbl: Label
var _btn_quick: Button
var _btn_new_slot: Button
var _btn_new_univ: Button
var _slots_box: VBoxContainer
var _last_slots: Array[Dictionary] = []


func setup(loc: LocalizationService) -> void:
	_loc = loc
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(12, UiThemeFactory.BORDER_ACTIVE, Color(0.028, 0.042, 0.125, 0.97)))
	visible = false

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	var hdr := HBoxContainer.new()
	root.add_child(hdr)

	_title_lbl = Label.new()
	_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_lbl.add_theme_font_size_override("font_size", 16)
	_title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hdr.add_child(_title_lbl)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(28, 26)
	close_btn.pressed.connect(func() -> void:
		visible = false
		close_requested.emit()
	)
	UiThemeFactory.style_button(close_btn, false, 5)
	hdr.add_child(close_btn)

	_sub_lbl = Label.new()
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub_lbl.add_theme_font_size_override("font_size", 11)
	_sub_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	root.add_child(_sub_lbl)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 6)
	root.add_child(act_row)

	_btn_quick = Button.new()
	_btn_quick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_quick.pressed.connect(func() -> void: quick_save_requested.emit())
	UiThemeFactory.style_button(_btn_quick, true, 6)
	act_row.add_child(_btn_quick)

	_btn_new_slot = Button.new()
	_btn_new_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_new_slot.pressed.connect(func() -> void: save_new_slot_requested.emit())
	UiThemeFactory.style_button(_btn_new_slot, false, 6)
	act_row.add_child(_btn_new_slot)

	_btn_new_univ = Button.new()
	_btn_new_univ.pressed.connect(func() -> void: new_universe_requested.emit())
	UiThemeFactory.style_button(_btn_new_univ, false, 6)
	root.add_child(_btn_new_univ)

	root.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_slots_box = VBoxContainer.new()
	_slots_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slots_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_slots_box)

	refresh_texts()


func populate_slots(slots: Array[Dictionary], active_universe_id: String = "") -> void:
	_last_slots = slots.duplicate(true)
	for c in _slots_box.get_children():
		c.queue_free()

	if slots.is_empty():
		var emp := Label.new()
		emp.text = _loc.tr_key("SAVES_EMPTY")
		emp.add_theme_font_size_override("font_size", 11)
		emp.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		_slots_box.add_child(emp)
		return

	for sl in slots:
		var uid := String(sl.get("universe_id", ""))
		var is_cur := uid == active_universe_id
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(
			8,
			UiThemeFactory.BORDER_ACTIVE if is_cur else UiThemeFactory.BORDER_SUBTLE,
			Color(0.05, 0.085, 0.20, 0.92) if is_cur else Color(0.035, 0.05, 0.13, 0.86)
		))
		_slots_box.add_child(card)

		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 4)
		card.add_child(cv)

		var top := HBoxContainer.new()
		cv.add_child(top)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var s_label := String(sl.get("slot_label", "")).strip_edges()
		lbl.text = (s_label if s_label != "" else uid) + ("  ✦" if is_cur else "")
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN if is_cur else UiThemeFactory.TEXT_PRIMARY)
		top.add_child(lbl)

		var ts := Label.new()
		ts.text = String(sl.get("updated_at", "")).replace("T", " ")
		ts.add_theme_font_size_override("font_size", 10)
		ts.add_theme_color_override("font_color", UiThemeFactory.TEXT_MUTED)
		top.add_child(ts)

		var meta := Label.new()
		meta.add_theme_font_size_override("font_size", 11)
		meta.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
		meta.text = _loc.tr_key("SAVES_SLOT_META", [
			_loc.format_decimal(float(sl.get("sim_time", 0.0)), 1),
			int(sl.get("phenomena_count", 0)),
			int(sl.get("insights_count", 0)),
			int(sl.get("resonances_count", 0)),
		])
		cv.add_child(meta)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		cv.add_child(row)

		var cap_uid := uid
		var btn_load := Button.new()
		btn_load.text = "↺ " + _loc.tr_key("SAVES_BTN_LOAD")
		btn_load.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_load.pressed.connect(func() -> void: load_slot_requested.emit(cap_uid))
		UiThemeFactory.style_button(btn_load, false, 5)
		row.add_child(btn_load)

		var btn_del := Button.new()
		btn_del.text = "✕ " + _loc.tr_key("SAVES_BTN_DELETE")
		btn_del.pressed.connect(func() -> void: delete_slot_requested.emit(cap_uid))
		UiThemeFactory.style_button(btn_del, false, 5)
		row.add_child(btn_del)


func refresh_texts() -> void:
	if _loc == null:
		return
	_title_lbl.text = "◈  " + _loc.tr_key("SAVES_TITLE")
	_sub_lbl.text = _loc.tr_key("SAVES_SUBTITLE")
	_btn_quick.text = _loc.tr_key("SAVES_BTN_QUICK_SAVE")
	_btn_new_slot.text = _loc.tr_key("SAVES_BTN_NEW_SLOT")
	_btn_new_univ.text = _loc.tr_key("SAVES_BTN_NEW_UNIVERSE")
