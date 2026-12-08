class_name TopBar
extends PanelContainer

## Obere Navigations- und Zeitsteuerungsleiste (Variante "Balanced" gemaess UI-Reference.png).

signal perspective_selected(perspective: String)
signal pause_toggled()
signal time_scale_changed(new_scale: float)
signal save_requested()
signal load_requested()
signal save_slots_toggled()
signal settings_toggled()
signal journal_toggled()
signal overlays_toggled(enabled: bool)
signal audio_toggled(enabled: bool)
signal chronicle_toggled()
signal language_toggled()

var _loc: LocalizationService
var _title_label: Label
var _btn_diorama: Button
var _btn_living: Button

var _btn_slower: Button
var _btn_pause: Button
var _btn_faster: Button
var _time_flow_label: Label
var _speed_slider: HSlider
var _speed_readout: Label
var _sim_time_label: Label

var _btn_save: Button
var _btn_load: Button
var _btn_slots: Button
var _btn_overlays: Button
var _btn_audio: Button
var _btn_chronicle: Button
var _btn_journal: Button
var _btn_settings: Button
var _btn_lang: Button

var _active_perspective: String = "cosmic_diorama"
var _is_paused: bool = false
var _time_scale: float = 1.0
var _sim_time: float = 0.0
var _overlays_enabled: bool = true
var _audio_enabled: bool = true
var _updating_slider: bool = false


func setup(loc: LocalizationService) -> void:
	_loc = loc
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(0, UiThemeFactory.BORDER_SUBTLE, Color(0.03, 0.042, 0.10, 0.88)))
	custom_minimum_size = Vector2(0, 50)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 12)
	add_child(hbox)

	# Links: Logo & Darstellungsmodus (Cosmic Diorama / Living Universe)
	var left_box := HBoxContainer.new()
	left_box.add_theme_constant_override("separation", 8)
	hbox.add_child(left_box)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 18)
	_title_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	left_box.add_child(_title_label)

	var sep1 := VSeparator.new()
	left_box.add_child(sep1)

	_btn_diorama = Button.new()
	_btn_diorama.pressed.connect(func() -> void: perspective_selected.emit("cosmic_diorama"))
	left_box.add_child(_btn_diorama)

	_btn_living = Button.new()
	_btn_living.pressed.connect(func() -> void: perspective_selected.emit("living_universe"))
	left_box.add_child(_btn_living)

	var spacer_l := Control.new()
	spacer_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer_l)

	# Mitte: Zeitfluss-Steuerung
	var time_panel := PanelContainer.new()
	time_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(8, UiThemeFactory.BORDER_SUBTLE, Color(0.05, 0.07, 0.16, 0.90)))
	hbox.add_child(time_panel)

	var time_box := HBoxContainer.new()
	time_box.add_theme_constant_override("separation", 6)
	time_panel.add_child(time_box)

	_btn_slower = Button.new()
	_btn_slower.text = "<<"
	_btn_slower.pressed.connect(_on_slower_pressed)
	UiThemeFactory.style_button(_btn_slower, false, 5)
	time_box.add_child(_btn_slower)

	_btn_pause = Button.new()
	_btn_pause.text = "||"
	_btn_pause.custom_minimum_size = Vector2(36, 0)
	_btn_pause.pressed.connect(func() -> void: pause_toggled.emit())
	time_box.add_child(_btn_pause)

	_btn_faster = Button.new()
	_btn_faster.text = ">>"
	_btn_faster.pressed.connect(_on_faster_pressed)
	UiThemeFactory.style_button(_btn_faster, false, 5)
	time_box.add_child(_btn_faster)

	_time_flow_label = Label.new()
	_time_flow_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	time_box.add_child(_time_flow_label)

	_speed_slider = HSlider.new()
	_speed_slider.min_value = SimulationClock.MIN_TIME_SCALE
	_speed_slider.max_value = SimulationClock.MAX_TIME_SCALE
	_speed_slider.step = 0.25
	_speed_slider.value = 1.0
	_speed_slider.custom_minimum_size = Vector2(96, 18)
	_speed_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_speed_slider.value_changed.connect(_on_slider_changed)
	time_box.add_child(_speed_slider)

	_speed_readout = Label.new()
	_speed_readout.custom_minimum_size = Vector2(44, 0)
	_speed_readout.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	time_box.add_child(_speed_readout)

	_sim_time_label = Label.new()
	_sim_time_label.custom_minimum_size = Vector2(115, 0)
	_sim_time_label.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	time_box.add_child(_sim_time_label)

	var spacer_r := Control.new()
	spacer_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer_r)

	# Rechts: Globale Werkzeuge (Speichern, Laden, Overlays, Chronik, Sprache DE/EN)
	var right_box := HBoxContainer.new()
	right_box.add_theme_constant_override("separation", 6)
	hbox.add_child(right_box)

	_btn_save = Button.new()
	_btn_save.pressed.connect(func() -> void: save_requested.emit())
	UiThemeFactory.style_button(_btn_save, false, 6)
	right_box.add_child(_btn_save)

	_btn_load = Button.new()
	_btn_load.pressed.connect(func() -> void: load_requested.emit())
	UiThemeFactory.style_button(_btn_load, false, 6)
	right_box.add_child(_btn_load)

	_btn_slots = Button.new()
	_btn_slots.pressed.connect(func() -> void: save_slots_toggled.emit())
	UiThemeFactory.style_button(_btn_slots, false, 6)
	right_box.add_child(_btn_slots)

	_btn_overlays = Button.new()
	_btn_overlays.pressed.connect(_on_overlays_pressed)
	right_box.add_child(_btn_overlays)

	_btn_audio = Button.new()
	_btn_audio.pressed.connect(_on_audio_pressed)
	right_box.add_child(_btn_audio)

	_btn_chronicle = Button.new()
	_btn_chronicle.pressed.connect(func() -> void: chronicle_toggled.emit())
	UiThemeFactory.style_button(_btn_chronicle, false, 6)
	right_box.add_child(_btn_chronicle)

	_btn_journal = Button.new()
	_btn_journal.pressed.connect(func() -> void: journal_toggled.emit())
	UiThemeFactory.style_button(_btn_journal, false, 6)
	right_box.add_child(_btn_journal)

	_btn_settings = Button.new()
	_btn_settings.pressed.connect(func() -> void: settings_toggled.emit())
	UiThemeFactory.style_button(_btn_settings, false, 6)
	right_box.add_child(_btn_settings)

	_btn_lang = Button.new()
	_btn_lang.pressed.connect(func() -> void: language_toggled.emit())
	UiThemeFactory.style_button(_btn_lang, false, 6)
	right_box.add_child(_btn_lang)

	refresh_texts()
	update_state(_active_perspective, _is_paused, _time_scale, _sim_time)


func _on_slower_pressed() -> void:
	time_scale_changed.emit(maxf(SimulationClock.MIN_TIME_SCALE, _time_scale - 0.25))


func _on_faster_pressed() -> void:
	time_scale_changed.emit(minf(SimulationClock.MAX_TIME_SCALE, _time_scale + 0.25))


func _on_slider_changed(val: float) -> void:
	if _updating_slider:
		return
	time_scale_changed.emit(val)


func _on_overlays_pressed() -> void:
	_overlays_enabled = not _overlays_enabled
	UiThemeFactory.style_button(_btn_overlays, _overlays_enabled, 6)
	overlays_toggled.emit(_overlays_enabled)


func _on_audio_pressed() -> void:
	_audio_enabled = not _audio_enabled
	UiThemeFactory.style_button(_btn_audio, _audio_enabled, 6)
	refresh_texts()
	audio_toggled.emit(_audio_enabled)


func set_audio_button_state(enabled: bool) -> void:
	_audio_enabled = enabled
	UiThemeFactory.style_button(_btn_audio, _audio_enabled, 6)
	refresh_texts()


func update_state(perspective: String, paused: bool, time_scale: float, sim_time: float) -> void:
	_active_perspective = perspective
	_is_paused = paused
	_time_scale = time_scale
	_sim_time = sim_time

	UiThemeFactory.style_button(_btn_diorama, perspective == "cosmic_diorama", 6)
	UiThemeFactory.style_button(_btn_living, perspective == "living_universe", 6)
	UiThemeFactory.style_button(_btn_pause, not paused, 5)
	UiThemeFactory.style_button(_btn_overlays, _overlays_enabled, 6)
	UiThemeFactory.style_button(_btn_audio, _audio_enabled, 6)

	_btn_pause.text = "▶" if paused else "||"
	_updating_slider = true
	_speed_slider.value = time_scale
	_updating_slider = false

	_speed_readout.text = _loc.tr_key("TIME_SPEED_FORMAT", [_loc.format_decimal(time_scale, 2)])
	_sim_time_label.text = _loc.tr_key("TIME_SIM_LABEL", [_loc.format_decimal(sim_time, 1)])


func refresh_texts() -> void:
	_title_label.text = _loc.tr_key("APP_TITLE")
	_btn_diorama.text = _loc.tr_key("MODE_COSMIC_DIORAMA")
	_btn_living.text = _loc.tr_key("MODE_LIVING_UNIVERSE")
	_time_flow_label.text = _loc.tr_key("TIME_FLOW")
	_btn_save.text = "◈ " + _loc.tr_key("UTIL_SAVE")
	_btn_load.text = "↺ " + _loc.tr_key("UTIL_LOAD")
	_btn_slots.text = "◈"
	_btn_slots.tooltip_text = _loc.tr_key("UTIL_SAVES")
	_btn_overlays.text = "◎"
	_btn_overlays.tooltip_text = _loc.tr_key("UTIL_OVERLAYS")
	_btn_audio.text = "♪" if _audio_enabled else "✕♪"
	_btn_audio.tooltip_text = _loc.tr_key("UTIL_AUDIO_ON" if _audio_enabled else "UTIL_AUDIO_OFF")
	_btn_chronicle.text = "☰"
	_btn_chronicle.tooltip_text = _loc.tr_key("UTIL_ARCHIVE")
	_btn_journal.text = "✦"
	_btn_journal.tooltip_text = _loc.tr_key("UTIL_JOURNAL")
	_btn_settings.text = "⚙"
	_btn_settings.tooltip_text = _loc.tr_key("UTIL_SETTINGS")
	_btn_lang.text = _loc.get_locale().to_upper()
	_btn_lang.tooltip_text = _loc.tr_key("UTIL_LANGUAGE")
	update_state(_active_perspective, _is_paused, _time_scale, _sim_time)
