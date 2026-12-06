class_name UiThemeFactory
extends RefCounted

## Erzeugt das dunkle kosmische Standard-UI-Theme gemaess UI-Reference.png.

const BG_PANEL := Color(0.039, 0.055, 0.125, 0.86)
const BG_PANEL_ALT := Color(0.055, 0.078, 0.168, 0.90)
const BG_BUTTON := Color(0.068, 0.092, 0.195, 0.85)
const BG_BUTTON_HOVER := Color(0.115, 0.155, 0.305, 0.94)
const BG_BUTTON_ACTIVE := Color(0.145, 0.185, 0.420, 0.95)
const BG_BUTTON_DISABLED := Color(0.045, 0.058, 0.120, 0.55)

const BORDER_SUBTLE := Color(0.24, 0.34, 0.62, 0.48)
const BORDER_ACTIVE := Color(0.42, 0.78, 1.0, 0.88)
const BORDER_VIOLET := Color(0.58, 0.42, 0.96, 0.72)

const TEXT_PRIMARY := Color(0.92, 0.95, 1.0, 1.0)
const TEXT_SECONDARY := Color(0.66, 0.74, 0.88, 1.0)
const TEXT_MUTED := Color(0.45, 0.52, 0.68, 0.88)
const TEXT_CYAN := Color(0.42, 0.90, 1.0, 1.0)
const TEXT_VIOLET := Color(0.76, 0.58, 1.0, 1.0)


static func create_panel_style(radius: int = 8, border_col: Color = BORDER_SUBTLE, bg_col: Color = BG_PANEL) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


static func create_button_style(bg_col: Color, border_col: Color, radius: int = 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


static func style_button(btn: Button, active: bool = false, radius: int = 6) -> void:
	var normal_bg := BG_BUTTON_ACTIVE if active else BG_BUTTON
	var normal_border := BORDER_ACTIVE if active else BORDER_SUBTLE
	btn.add_theme_stylebox_override("normal", create_button_style(normal_bg, normal_border, radius))
	btn.add_theme_stylebox_override("hover", create_button_style(BG_BUTTON_HOVER, BORDER_ACTIVE, radius))
	btn.add_theme_stylebox_override("pressed", create_button_style(BG_BUTTON_ACTIVE, BORDER_ACTIVE, radius))
	btn.add_theme_stylebox_override("focus", create_button_style(normal_bg, BORDER_ACTIVE, radius))
	btn.add_theme_stylebox_override("disabled", create_button_style(BG_BUTTON_DISABLED, Color(0.2, 0.25, 0.4, 0.3), radius))
	btn.add_theme_color_override("font_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_color", TEXT_CYAN)
	btn.add_theme_color_override("font_pressed_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	btn.focus_mode = Control.FOCUS_NONE


static func create_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 13
	theme.set_color("font_color", "Label", TEXT_PRIMARY)
	theme.set_stylebox("panel", "PanelContainer", create_panel_style())

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.08, 0.11, 0.22, 0.9)
	bar_bg.set_corner_radius_all(4)
	theme.set_stylebox("background", "ProgressBar", bar_bg)

	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.48, 0.62, 1.0, 0.95)
	bar_fill.set_corner_radius_all(4)
	theme.set_stylebox("fill", "ProgressBar", bar_fill)

	return theme
