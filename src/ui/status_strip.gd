class_name StatusStrip
extends PanelContainer

## Untere Statusleiste gemaess UI-Reference.png:
## Zeigt ausschliesslich reale Kennzahlen aus dem Simulations- und Wissenszustand.

var _loc: LocalizationService
var _lbl_discoveries: Label
var _lbl_phenomena: Label
var _lbl_resonances: Label
var _lbl_knowledge: Label
var _knowledge_bar: ProgressBar
var _lbl_percent: Label

var _last_metrics: Dictionary = {
	"discoveries": 0,
	"phenomena": 0,
	"resonances": 0,
	"knowledge_percent": 0,
}


func setup(loc: LocalizationService) -> void:
	_loc = loc
	add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(0, UiThemeFactory.BORDER_SUBTLE, Color(0.024, 0.034, 0.082, 0.92)))
	custom_minimum_size = Vector2(0, 34)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	add_child(hbox)

	_lbl_discoveries = Label.new()
	hbox.add_child(_lbl_discoveries)

	_lbl_phenomena = Label.new()
	hbox.add_child(_lbl_phenomena)

	_lbl_resonances = Label.new()
	hbox.add_child(_lbl_resonances)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(spacer)

	_lbl_knowledge = Label.new()
	_lbl_knowledge.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	hbox.add_child(_lbl_knowledge)

	_knowledge_bar = ProgressBar.new()
	_knowledge_bar.min_value = 0
	_knowledge_bar.max_value = 100
	_knowledge_bar.show_percentage = false
	_knowledge_bar.custom_minimum_size = Vector2(180, 10)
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
	_lbl_discoveries.text = "☆  %s  %d" % [_loc.tr_key("STATUS_DISCOVERIES"), int(_last_metrics.get("discoveries", 0))]
	_lbl_phenomena.text = "◎  %s  %d" % [_loc.tr_key("STATUS_PHENOMENA"), int(_last_metrics.get("phenomena", 0))]
	_lbl_resonances.text = "∿  %s  %d" % [_loc.tr_key("STATUS_RESONANCES"), int(_last_metrics.get("resonances", 0))]
	_lbl_knowledge.text = _loc.tr_key("STATUS_KNOWLEDGE")
	var pct := int(_last_metrics.get("knowledge_percent", 0))
	_knowledge_bar.value = pct
	_lbl_percent.text = "%d %%" % pct
