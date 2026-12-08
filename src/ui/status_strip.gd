class_name StatusStrip
extends Control

## Untere Eck-Elemente gemaess der neuen Referenzgrafik:
## - Unten links: Leuchtender runder Pause/Play-Button (|| / ▶), Geschwindigkeitsbutton (>>) & "x1,0"
## - Unten rechts: Schlanke Fortschrittsanzeige ("Fortschritt   42 %") mit Cyan-Violett-Balken

signal insights_toggle_requested()
signal pause_toggle_requested()
signal time_scale_requested(scale_value: float)

const SPEED_PRESETS := [0.5, 1.0, 2.0, 4.0]

var _loc: LocalizationService
var _btn_pause: Button
var _pause_icon: CosmicIcon
var _btn_speed: Button
var _speed_lbl: Label

var _progress_card: PanelContainer
var _progress_title_lbl: Label
var _progress_pct_lbl: Label
var _progress_bar: ProgressBar

var _is_paused: bool = false
var _time_scale: float = 1.0
var _last_metrics: Dictionary = {}


func setup(loc: LocalizationService) -> void:
	_loc = loc
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# 1. Zeitsteuerung unten links (wie Referenzgrafik: [||] [>>] x1,0)
	var time_box := HBoxContainer.new()
	time_box.anchor_left = 0.0
	time_box.anchor_top = 1.0
	time_box.anchor_bottom = 1.0
	time_box.offset_left = 18
	time_box.offset_top = -54
	time_box.offset_right = 210
	time_box.offset_bottom = -12
	time_box.add_theme_constant_override("separation", 10)
	add_child(time_box)

	_btn_pause = Button.new()
	_btn_pause.custom_minimum_size = Vector2(36, 36)
	_btn_pause.pressed.connect(func() -> void: pause_toggle_requested.emit())
	UiThemeFactory.style_button(_btn_pause, true, 18)
	time_box.add_child(_btn_pause)

	var p_center := CenterContainer.new()
	p_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	p_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_btn_pause.add_child(p_center)

	_pause_icon = CosmicIcon.new("pause", Vector2(16, 16), UiThemeFactory.TEXT_PRIMARY)
	p_center.add_child(_pause_icon)

	_btn_speed = Button.new()
	_btn_speed.custom_minimum_size = Vector2(32, 32)
	_btn_speed.pressed.connect(_on_cycle_speed)
	UiThemeFactory.style_button(_btn_speed, false, 16)
	time_box.add_child(_btn_speed)

	var s_center := CenterContainer.new()
	s_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_btn_speed.add_child(s_center)

	var ff_icon := CosmicIcon.new("fast_forward", Vector2(15, 15), UiThemeFactory.TEXT_SECONDARY)
	s_center.add_child(ff_icon)

	_speed_lbl = Label.new()
	_speed_lbl.text = "x1,0"
	_speed_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_speed_lbl.add_theme_font_size_override("font_size", 13)
	_speed_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	time_box.add_child(_speed_lbl)

	# 2. Fortschrittsanzeige unten rechts (wie Referenzgrafik: "Fortschritt  42 %" + Balken)
	_progress_card = PanelContainer.new()
	_progress_card.anchor_left = 1.0
	_progress_card.anchor_right = 1.0
	_progress_card.anchor_top = 1.0
	_progress_card.anchor_bottom = 1.0
	_progress_card.offset_left = -208
	_progress_card.offset_right = -14
	_progress_card.offset_top = -56
	_progress_card.offset_bottom = -12
	var p_sb := UiThemeFactory.create_panel_style(12, Color(0.32, 0.44, 0.78, 0.42), Color(0.028, 0.036, 0.102, 0.80), true)
	p_sb.content_margin_left = 12
	p_sb.content_margin_right = 12
	p_sb.content_margin_top = 7
	p_sb.content_margin_bottom = 8
	_progress_card.add_theme_stylebox_override("panel", p_sb)
	_progress_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_progress_card.gui_input.connect(_on_progress_clicked)
	add_child(_progress_card)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 5)
	pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_card.add_child(pv)

	var p_row := HBoxContainer.new()
	p_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pv.add_child(p_row)

	_progress_title_lbl = Label.new()
	_progress_title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_title_lbl.add_theme_font_size_override("font_size", 11)
	_progress_title_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
	p_row.add_child(_progress_title_lbl)

	_progress_pct_lbl = Label.new()
	_progress_pct_lbl.text = "0 %"
	_progress_pct_lbl.add_theme_font_size_override("font_size", 11)
	_progress_pct_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	p_row.add_child(_progress_pct_lbl)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 0.0
	_progress_bar.show_percentage = false
	_progress_bar.custom_minimum_size = Vector2(176, 7)
	_progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pv.add_child(_progress_bar)

	refresh_texts()


func _on_cycle_speed() -> void:
	var next_scale := 1.0
	for i in range(SPEED_PRESETS.size()):
		if _time_scale < SPEED_PRESETS[i] - 0.05:
			next_scale = SPEED_PRESETS[i]
			break
		if i == SPEED_PRESETS.size() - 1:
			next_scale = SPEED_PRESETS[0]
	time_scale_requested.emit(next_scale)


func _on_progress_clicked(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			insights_toggle_requested.emit()


func update_time_controls(is_paused: bool, time_scale: float) -> void:
	_is_paused = is_paused
	_time_scale = time_scale
	if _pause_icon != null:
		_pause_icon.set_icon("play" if is_paused else "pause", UiThemeFactory.TEXT_PRIMARY)
		UiThemeFactory.style_button(_btn_pause, not is_paused, 18)
	if _speed_lbl != null and _loc != null:
		_speed_lbl.text = "x%s" % _loc.format_decimal(time_scale, 1)


func update_metrics(metrics: Dictionary) -> void:
	_last_metrics = metrics
	refresh_texts()


func refresh_texts() -> void:
	if _loc == null:
		return
	var pct := int(_last_metrics.get("progress_percent", _last_metrics.get("knowledge_percent", 0)))
	if _progress_title_lbl != null:
		_progress_title_lbl.text = _loc.tr_key("PROGRESS_LABEL")
	if _progress_pct_lbl != null:
		_progress_pct_lbl.text = "%d %%" % pct
	if _progress_bar != null:
		_progress_bar.value = float(pct)
	if _speed_lbl != null:
		_speed_lbl.text = "x%s" % _loc.format_decimal(_time_scale, 1)
	if _progress_card != null:
		var phase_key := String(_last_metrics.get("journey_phase_title_key", "JOURNEY_PHASE_1_TITLE"))
		var disc := int(_last_metrics.get("discoveries", 0))
		var tot := int(_last_metrics.get("total_insights", 12))
		_progress_card.tooltip_text = "%s · %d/%d %s" % [
			_loc.tr_key(phase_key),
			disc,
			tot,
			_loc.tr_key("STATUS_DISCOVERIES"),
		]
