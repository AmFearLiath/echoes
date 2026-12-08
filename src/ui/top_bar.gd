class_name TopBar
extends PanelContainer

## Neue kompakte obere Hauptnavigation gemaess der verbindlichen Referenzgrafik:
## Links: ECHOES Logo + "The Symphony of Creation"
## Mitte: Kosmische Reise | Entdeckungen | Archiv | Ziele (reale Ansichts-Navigation)
## Rechts: Hilfe (?) | Einstellungen (⚙) | Spielstaende / Sync (☁)

signal nav_section_selected(section_id: String)
signal help_toggle_requested()
signal settings_toggle_requested()
signal save_slots_toggle_requested()

# Kompatibilitaetssignale (fuer Tastenkuerzel / interne Aufrufer / bestehende Tests)
signal perspective_requested(perspective: String)
signal pause_toggle_requested()
signal time_scale_requested(scale_value: float)
signal save_requested()
signal load_requested()
signal overlays_toggled(enabled: bool)
signal audio_toggled(enabled: bool)
signal chronicle_toggle_requested()
signal insights_toggle_requested()
signal language_toggled()

const NAV_ITEMS := [
	{"id": "journey", "icon": "journey_star", "key": "NAV_JOURNEY"},
	{"id": "discoveries", "icon": "book_discoveries", "key": "NAV_DISCOVERIES"},
	{"id": "archive", "icon": "archive_scroll", "key": "NAV_ARCHIVE"},
	{"id": "goals", "icon": "goals_nodes", "key": "NAV_GOALS"},
]

var _loc: LocalizationService
var _active_nav: String = "journey"
var _nav_buttons: Dictionary = {}
var _nav_icons: Dictionary = {}
var _nav_labels: Dictionary = {}

var _btn_help: Button
var _btn_settings: Button
var _btn_saves: Button
var _overlays_enabled: bool = true
var _audio_enabled: bool = true


func setup(loc: LocalizationService) -> void:
	_loc = loc
	var bar_style := StyleBoxFlat.new()
	bar_style.bg_color = Color(0.024, 0.032, 0.088, 0.78)
	bar_style.border_color = Color(0.32, 0.44, 0.78, 0.35)
	bar_style.border_width_bottom = 1
	bar_style.content_margin_left = 18
	bar_style.content_margin_right = 18
	bar_style.content_margin_top = 6
	bar_style.content_margin_bottom = 6
	add_theme_stylebox_override("panel", bar_style)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 14)
	add_child(hbox)

	# 1. Brand-Block links: Kosmisches Spiral-Emblem + ECHOES / The Symphony of Creation
	var brand_box := HBoxContainer.new()
	brand_box.add_theme_constant_override("separation", 10)
	hbox.add_child(brand_box)

	var logo_icon := CosmicIcon.new("echoes_logo", Vector2(30, 30), UiThemeFactory.TEXT_CYAN)
	logo_icon.stroke_width = 1.9
	brand_box.add_child(logo_icon)

	var title_v := VBoxContainer.new()
	title_v.add_theme_constant_override("separation", 0)
	brand_box.add_child(title_v)

	var title_lbl := Label.new()
	title_lbl.text = "E C H O E S"
	title_lbl.add_theme_font_size_override("font_size", 16)
	title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	title_v.add_child(title_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = "The Symphony of Creation"
	sub_lbl.add_theme_font_size_override("font_size", 10)
	sub_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	title_v.add_child(sub_lbl)

	var left_spacer := Control.new()
	left_spacer.custom_minimum_size = Vector2(28, 1)
	hbox.add_child(left_spacer)

	# 2. Zentrale Hauptnavigation (4 echte Ansichten)
	var nav_row := HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 10)
	hbox.add_child(nav_row)

	for item in NAV_ITEMS:
		var nav_id := String(item["id"])
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(148, 36)
		btn.pressed.connect(func() -> void: _on_nav_clicked(nav_id))
		nav_row.add_child(btn)

		var inner := HBoxContainer.new()
		inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.add_theme_constant_override("separation", 7)
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(inner)

		var ic := CosmicIcon.new(String(item["icon"]), Vector2(17, 17), UiThemeFactory.TEXT_CYAN)
		inner.add_child(ic)

		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(lbl)

		_nav_buttons[nav_id] = btn
		_nav_icons[nav_id] = ic
		_nav_labels[nav_id] = lbl

	var expand_spacer := Control.new()
	expand_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(expand_spacer)

	# 3. Rechte Utility-Icons: Hilfe (?), Einstellungen (⚙), Spielstaende / Sync (☁)
	var util_row := HBoxContainer.new()
	util_row.add_theme_constant_override("separation", 8)
	hbox.add_child(util_row)

	_btn_help = _make_icon_button("help_question", func() -> void: help_toggle_requested.emit())
	util_row.add_child(_btn_help)

	_btn_settings = _make_icon_button("settings_gear", func() -> void: settings_toggle_requested.emit())
	util_row.add_child(_btn_settings)

	_btn_saves = _make_icon_button("cloud_save", func() -> void: save_slots_toggle_requested.emit())
	util_row.add_child(_btn_saves)

	set_active_nav("journey")
	refresh_texts()


func _make_icon_button(icon_id: String, cb: Callable) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(36, 36)
	btn.pressed.connect(cb)
	UiThemeFactory.style_button(btn, false, 18)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(center)

	var ic := CosmicIcon.new(icon_id, Vector2(18, 18), UiThemeFactory.TEXT_PRIMARY)
	center.add_child(ic)
	return btn


func _on_nav_clicked(section_id: String) -> void:
	set_active_nav(section_id)
	nav_section_selected.emit(section_id)


func set_active_nav(section_id: String) -> void:
	_active_nav = section_id
	for item in NAV_ITEMS:
		var nid := String(item["id"])
		var is_act := (nid == _active_nav)
		var btn: Button = _nav_buttons[nid]
		var ic: CosmicIcon = _nav_icons[nid]
		var lbl: Label = _nav_labels[nid]
		UiThemeFactory.style_nav_pill(btn, is_act)
		ic.set_icon(String(item["icon"]), UiThemeFactory.TEXT_CYAN if is_act else UiThemeFactory.TEXT_SECONDARY)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY if is_act else UiThemeFactory.TEXT_SECONDARY)


func get_active_nav() -> String:
	return _active_nav


func set_audio_button_state(enabled: bool) -> void:
	_audio_enabled = enabled


func update_state(_perspective: String, _is_paused: bool, _time_scale: float, _sim_time: float) -> void:
	# Zeitsteuerung liegt jetzt kompakt links unten gemaess Referenzgrafik
	pass


func refresh_texts() -> void:
	if _loc == null:
		return
	for item in NAV_ITEMS:
		var nid := String(item["id"])
		if _nav_labels.has(nid):
			(_nav_labels[nid] as Label).text = _loc.tr_key(String(item["key"]))
	if _btn_help != null:
		_btn_help.tooltip_text = _loc.tr_key("NAV_HELP_TIP")
	if _btn_settings != null:
		_btn_settings.tooltip_text = _loc.tr_key("BTN_SETTINGS_TIP")
	if _btn_saves != null:
		_btn_saves.tooltip_text = _loc.tr_key("NAV_SAVES_TIP")
