class_name StatusStrip
extends PanelContainer

## Untere Statusleiste gemaess UI-Reference.png:
## Zeigt reale Kennzahlen aus dem Simulations- und Erkenntniszustand sowie die aktuelle
## Spielerreise-Phase (P1.3). Klick oeffnet das Erkenntnis- & Forschungsjournal.

signal insights_toggle_requested()

var _loc: LocalizationService
var _btn_discoveries: Button
var _lbl_phenomena: Label
var _lbl_resonances: Label
var _btn_journey: Button
var _btn_knowledge: Button
var _knowledge_bar: ProgressBar
var _lbl_percent: Label

var _last_metrics: Dictionary = {
	"discoveries": 0,
	"total_insights": 12,
	"phenomena": 0,
	"resonances": 0,
	"knowledge_percent": 0,
	"journey_phase_index": 1,
	"journey_phase_title_key": "JOURNEY_PHASE_1_TITLE",
}


func setup(loc: LocalizationService) -> void:
	_loc = loc
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(0, UiThemeFactory.BORDER_SUBTLE, Color(0.024, 0.034, 0.082, 0.92)))
	custom_minimum_size = Vector2(0, 34)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 16)
	add_child(hbox)

	_btn_discoveries = Button.new()
	_btn_discoveries.flat = true
	_btn_discoveries.pressed.connect(func() -> void: insights_toggle_requested.emit())
	_btn_discoveries.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hbox.add_child(_btn_discoveries)

	_lbl_phenomena = Label.new()
	hbox.add_child(_lbl_phenomena)

	_lbl_resonances = Label.new()
	hbox.add_child(_lbl_resonances)

	var spacer_l := Control.new()
	spacer_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer_l)

	_btn_journey = Button.new()
	_btn_journey.flat = true
	_btn_journey.pressed.connect(func() -> void: insights_toggle_requested.emit())
	_btn_journey.add_theme_color_override("font_color", Color(1.0, 0.86, 0.52))
	hbox.add_child(_btn_journey)

	var spacer_r := Control.new()
	spacer_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer_r)

	_btn_knowledge = Button.new()
	_btn_knowledge.flat = true
	_btn_knowledge.pressed.connect(func() -> void: insights_toggle_requested.emit())
	_btn_knowledge.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	hbox.add_child(_btn_knowledge)

	_knowledge_bar = ProgressBar.new()
	_knowledge_bar.min_value = 0
	_knowledge_bar.max_value = 100
	_knowledge_bar.show_percentage = false
	_knowledge_bar.custom_minimum_size = Vector2(165, 10)
	_knowledge_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hbox.add_child(_knowledge_bar)

	_lbl_percent = Label.new()
	_lbl_percent.custom_minimum_size = Vector2(42, 0)
	_lbl_percent.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	hbox.add_child(_lbl_percent)

	refresh_texts()


func update_metrics(metrics: Dictionary) -> void:
	_last_metrics = metrics.duplicate(true)
	refresh_texts()


func refresh_texts() -> void:
	if _loc == null:
		return
	var disc := int(_last_metrics.get("discoveries", 0))
	var total_ins := int(_last_metrics.get("total_insights", InsightSystem.get_total_insight_count()))
	_btn_discoveries.text = "☆  %s  %d/%d" % [_loc.tr_key("STATUS_DISCOVERIES"), disc, total_ins]
	_btn_discoveries.tooltip_text = _loc.tr_key("INSIGHTS_STATUS_HINT")
	_lbl_phenomena.text = "◎  %s  %d" % [_loc.tr_key("STATUS_PHENOMENA"), int(_last_metrics.get("phenomena", 0))]
	_lbl_resonances.text = "∿  %s  %d" % [_loc.tr_key("STATUS_RESONANCES"), int(_last_metrics.get("resonances", 0))]
	var phase_key := String(_last_metrics.get("journey_phase_title_key", "JOURNEY_PHASE_1_TITLE"))
	_btn_journey.text = "✦  %s" % _loc.tr_key(phase_key)
	_btn_journey.tooltip_text = _loc.tr_key("INSIGHTS_STATUS_HINT")
	_btn_knowledge.text = _loc.tr_key("STATUS_KNOWLEDGE")
	_btn_knowledge.tooltip_text = _loc.tr_key("INSIGHTS_STATUS_HINT")
	var pct := int(_last_metrics.get("knowledge_percent", 0))
	_knowledge_bar.value = pct
	_lbl_percent.text = "%d %%" % pct
