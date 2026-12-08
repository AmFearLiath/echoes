class_name SettingsPanel
extends PanelContainer

## Funktionales Einstellungsmenue fuer ECHOES (P1.3):
## Audio, Grafik/LOD/Bloom/Partikeldichte, Kamera, Simulationstempo, Sprache, Hilfen & Barrierefreiheit.
## Jede Option ist direkt an UserSettingsService und echte Systeme gebunden.

signal close_requested()

var _loc: LocalizationService
var _settings: UserSettingsService
var _updating: bool = false

var _title_lbl: Label
var _body: VBoxContainer
var _btn_reset: Button


func setup(loc: LocalizationService, settings: UserSettingsService) -> void:
	_loc = loc
	_settings = settings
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

	root.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	_body = VBoxContainer.new()
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation", 8)
	scroll.add_child(_body)

	_btn_reset = Button.new()
	_btn_reset.pressed.connect(func() -> void:
		_settings.reset_to_defaults(true)
		rebuild()
	)
	UiThemeFactory.style_button(_btn_reset, false, 6)
	root.add_child(_btn_reset)

	rebuild()


func rebuild() -> void:
	if _loc == null or _settings == null:
		return
	_updating = true
	_title_lbl.text = "⚙  " + _loc.tr_key("SETTINGS_TITLE")
	_btn_reset.text = "↺ " + _loc.tr_key("SETTINGS_RESET")

	for c in _body.get_children():
		c.queue_free()

	# 1. Audio
	_add_section_header("SETTINGS_SEC_AUDIO")
	_add_toggle("SETTINGS_AUDIO_ENABLE", "audio_enabled")
	_add_slider("SETTINGS_MASTER_VOL", "master_volume", 0.0, 1.0, 0.05)
	_add_slider("SETTINGS_MUSIC_VOL", "music_volume", 0.0, 1.0, 0.05)
	_add_slider("SETTINGS_SFX_VOL", "sfx_volume", 0.0, 1.0, 0.05)

	# 2. Grafik & Effekte
	_add_section_header("SETTINGS_SEC_GRAPHICS")
	_add_quality_picker()
	_add_slider("SETTINGS_PARTICLES", "particle_density", 0.5, 1.0, 0.05)
	_add_toggle("SETTINGS_BLOOM", "bloom_enabled")

	# 3. Kamera & Simulation
	_add_section_header("SETTINGS_SEC_CAMERA")
	_add_slider("SETTINGS_CAM_SENS", "camera_sensitivity", 0.5, 2.0, 0.1)
	_add_slider("SETTINGS_CAM_SPEED", "camera_speed", 0.5, 2.0, 0.1)
	_add_slider("SETTINGS_SIM_SPEED", "default_time_scale", 0.25, 4.0, 0.25)

	# 4. UI & Barrierefreiheit
	_add_section_header("SETTINGS_SEC_UI")
	_add_language_row()
	_add_toggle("SETTINGS_HINTS", "hints_enabled")
	_add_toggle("SETTINGS_LARGE_TEXT", "large_text")

	_updating = false


func _add_section_header(key: String) -> void:
	var lbl := Label.new()
	lbl.text = "✦  " + _loc.tr_key(key)
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	_body.add_child(lbl)


func _add_toggle(label_key: String, setting_key: String) -> void:
	var cb := CheckBox.new()
	cb.text = _loc.tr_key(label_key)
	cb.button_pressed = bool(_settings.get_value(setting_key))
	cb.toggled.connect(func(v: bool) -> void:
		if not _updating:
			_settings.set_value(setting_key, v, true)
	)
	_body.add_child(cb)


func _add_slider(label_key: String, setting_key: String, min_v: float, max_v: float, step_v: float) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	_body.add_child(box)

	var row := HBoxContainer.new()
	box.add_child(row)

	var lbl := Label.new()
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	lbl.text = _loc.tr_key(label_key)
	row.add_child(lbl)

	var cur_val := float(_settings.get_value(setting_key))
	var val_lbl := Label.new()
	val_lbl.add_theme_font_size_override("font_size", 11)
	val_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	val_lbl.text = _loc.format_decimal(cur_val, 2)
	row.add_child(val_lbl)

	var sl := HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step_v
	sl.value = cur_val
	sl.value_changed.connect(func(v: float) -> void:
		val_lbl.text = _loc.format_decimal(v, 2)
		if not _updating:
			_settings.set_value(setting_key, v, true)
	)
	box.add_child(sl)


func _add_quality_picker() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_body.add_child(row)

	var lbl := Label.new()
	lbl.text = _loc.tr_key("SETTINGS_QUALITY")
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	row.add_child(lbl)

	var cur := String(_settings.get_value("graphics_quality"))
	for pair in [["high", "SETTINGS_QUALITY_HIGH"], ["medium", "SETTINGS_QUALITY_MEDIUM"], ["low", "SETTINGS_QUALITY_LOW"]]:
		var q_id := String(pair[0])
		var b := Button.new()
		b.text = _loc.tr_key(String(pair[1]))
		b.pressed.connect(func() -> void:
			_settings.set_value("graphics_quality", q_id, true)
			rebuild()
		)
		UiThemeFactory.style_button(b, cur == q_id, 5)
		row.add_child(b)


func _add_language_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	_body.add_child(row)

	var lbl := Label.new()
	lbl.text = _loc.tr_key("SETTINGS_LANG")
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	row.add_child(lbl)

	var cur_loc := _loc.get_locale()
	for lc in ["de", "en"]:
		var b := Button.new()
		b.text = lc.to_upper()
		b.pressed.connect(func() -> void:
			_settings.set_value("locale", lc, true)
		)
		UiThemeFactory.style_button(b, cur_loc == lc, 5)
		row.add_child(b)
