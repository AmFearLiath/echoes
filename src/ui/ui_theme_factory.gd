class_name UiThemeFactory
extends RefCounted

## Hochwertiges kosmisches Glas-UI-Theme gemaess der verbindlichen neuen Referenzgrafik:
## Tiefes Weltraum-Blau/Violett, leuchtende Cyan-/Violett-Kanten, weiche Glanzschatten
## und klare visuelle Hierarchie ohne generische Standard-Godot-Controls.

const BG_PANEL := Color(0.036, 0.048, 0.122, 0.84)
const BG_PANEL_ALT := Color(0.052, 0.068, 0.165, 0.90)
const BG_GLASS_DARK := Color(0.024, 0.032, 0.092, 0.82)
const BG_BUTTON := Color(0.064, 0.084, 0.190, 0.82)
const BG_BUTTON_HOVER := Color(0.118, 0.152, 0.325, 0.94)
const BG_BUTTON_ACTIVE := Color(0.140, 0.180, 0.425, 0.96)
const BG_BUTTON_PRIMARY := Color(0.175, 0.155, 0.440, 0.94)
const BG_BUTTON_DISABLED := Color(0.038, 0.048, 0.105, 0.52)

const BORDER_SUBTLE := Color(0.32, 0.42, 0.74, 0.46)
const BORDER_ACTIVE := Color(0.42, 0.86, 1.0, 0.92)
const BORDER_VIOLET := Color(0.64, 0.46, 1.0, 0.86)
const BORDER_GLOW := Color(0.50, 0.74, 1.0, 0.78)

const TEXT_PRIMARY := Color(0.94, 0.96, 1.0, 1.0)
const TEXT_SECONDARY := Color(0.68, 0.76, 0.90, 1.0)
const TEXT_MUTED := Color(0.46, 0.54, 0.70, 0.88)
const TEXT_CYAN := Color(0.44, 0.92, 1.0, 1.0)
const TEXT_VIOLET := Color(0.78, 0.62, 1.0, 1.0)
const TEXT_GOLD := Color(1.0, 0.86, 0.52, 1.0)
const TEXT_TEAL := Color(0.40, 0.94, 0.80, 1.0)


static func create_panel_style(radius: int = 12, border_col: Color = BORDER_SUBTLE, bg_col: Color = BG_PANEL, with_glow: bool = true) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	if with_glow:
		sb.shadow_color = Color(border_col.r * 0.45, border_col.g * 0.45, border_col.b * 0.65, 0.24)
		sb.shadow_size = 10
	return sb


static func create_glass_card_style(radius: int = 14, border_col: Color = BORDER_GLOW, bg_col: Color = BG_PANEL) -> StyleBoxFlat:
	var sb := create_panel_style(radius, border_col, bg_col, true)
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.shadow_size = 14
	sb.shadow_color = Color(0.32, 0.48, 0.96, 0.26)
	return sb


static func create_pill_style(tone: String = "cyan") -> StyleBoxFlat:
	var bg := Color(0.10, 0.26, 0.36, 0.72)
	var border := Color(0.40, 0.86, 1.0, 0.68)
	match tone:
		"teal":
			bg = Color(0.08, 0.30, 0.28, 0.78)
			border = Color(0.36, 0.92, 0.76, 0.76)
		"violet":
			bg = Color(0.20, 0.14, 0.40, 0.78)
			border = Color(0.68, 0.50, 1.0, 0.76)
		"amber":
			bg = Color(0.34, 0.20, 0.10, 0.78)
			border = Color(1.0, 0.74, 0.38, 0.78)
		"magenta":
			bg = Color(0.32, 0.10, 0.28, 0.78)
			border = Color(0.96, 0.42, 0.82, 0.76)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	return sb


static func get_pill_text_color(tone: String) -> Color:
	match tone:
		"teal":
			return Color(0.56, 0.98, 0.86, 1.0)
		"violet":
			return Color(0.84, 0.74, 1.0, 1.0)
		"amber":
			return Color(1.0, 0.86, 0.56, 1.0)
		"magenta":
			return Color(1.0, 0.68, 0.92, 1.0)
		_:
			return Color(0.64, 0.94, 1.0, 1.0)


static func create_button_style(bg_col: Color, border_col: Color, radius: int = 8, glow: bool = false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_col
	sb.border_color = border_col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	if glow:
		sb.shadow_color = Color(border_col.r, border_col.g, border_col.b, 0.34)
		sb.shadow_size = 8
	return sb


static func style_button(btn: Button, active: bool = false, radius: int = 8) -> void:
	var normal_bg := BG_BUTTON_ACTIVE if active else BG_BUTTON
	var normal_border := BORDER_ACTIVE if active else BORDER_SUBTLE
	btn.add_theme_stylebox_override("normal", create_button_style(normal_bg, normal_border, radius, active))
	btn.add_theme_stylebox_override("hover", create_button_style(BG_BUTTON_HOVER, BORDER_ACTIVE, radius, true))
	btn.add_theme_stylebox_override("pressed", create_button_style(BG_BUTTON_ACTIVE, BORDER_ACTIVE, radius, true))
	btn.add_theme_stylebox_override("focus", create_button_style(normal_bg, BORDER_ACTIVE, radius, active))
	btn.add_theme_stylebox_override("disabled", create_button_style(BG_BUTTON_DISABLED, Color(0.22, 0.28, 0.44, 0.32), radius, false))
	btn.add_theme_color_override("font_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_color", TEXT_CYAN)
	btn.add_theme_color_override("font_pressed_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	btn.focus_mode = Control.FOCUS_NONE


static func style_primary_action_button(btn: Button, radius: int = 9) -> void:
	btn.add_theme_stylebox_override("normal", create_button_style(BG_BUTTON_PRIMARY, BORDER_VIOLET, radius, true))
	btn.add_theme_stylebox_override("hover", create_button_style(Color(0.24, 0.22, 0.56, 0.96), BORDER_ACTIVE, radius, true))
	btn.add_theme_stylebox_override("pressed", create_button_style(BG_BUTTON_ACTIVE, BORDER_ACTIVE, radius, true))
	btn.add_theme_stylebox_override("focus", create_button_style(BG_BUTTON_PRIMARY, BORDER_ACTIVE, radius, true))
	btn.add_theme_stylebox_override("disabled", create_button_style(BG_BUTTON_DISABLED, BORDER_SUBTLE, radius, false))
	btn.add_theme_color_override("font_color", TEXT_PRIMARY)
	btn.add_theme_color_override("font_hover_color", TEXT_CYAN)
	btn.add_theme_color_override("font_disabled_color", TEXT_MUTED)
	btn.focus_mode = Control.FOCUS_NONE


static func style_nav_pill(btn: Button, active: bool) -> void:
	if active:
		var sb := create_button_style(Color(0.11, 0.24, 0.46, 0.92), BORDER_ACTIVE, 16, true)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		btn.add_theme_stylebox_override("focus", sb)
		btn.add_theme_color_override("font_color", TEXT_PRIMARY)
		btn.add_theme_color_override("font_hover_color", TEXT_PRIMARY)
	else:
		var flat := StyleBoxEmpty.new()
		flat.content_margin_left = 12
		flat.content_margin_right = 12
		flat.content_margin_top = 6
		flat.content_margin_bottom = 6
		var hov := create_button_style(Color(0.10, 0.14, 0.28, 0.65), BORDER_SUBTLE, 16, false)
		hov.content_margin_left = 12
		hov.content_margin_right = 12
		btn.add_theme_stylebox_override("normal", flat)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_stylebox_override("pressed", hov)
		btn.add_theme_stylebox_override("focus", flat)
		btn.add_theme_color_override("font_color", TEXT_SECONDARY)
		btn.add_theme_color_override("font_hover_color", TEXT_PRIMARY)
	btn.focus_mode = Control.FOCUS_NONE


static func create_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 13
	theme.set_color("font_color", "Label", TEXT_PRIMARY)
	theme.set_stylebox("panel", "PanelContainer", create_panel_style())

	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.08, 0.11, 0.24, 0.92)
	bar_bg.border_color = Color(0.32, 0.44, 0.76, 0.45)
	bar_bg.set_border_width_all(1)
	bar_bg.set_corner_radius_all(5)
	theme.set_stylebox("background", "ProgressBar", bar_bg)

	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.40, 0.74, 1.0, 0.96)
	bar_fill.set_corner_radius_all(5)
	bar_fill.shadow_color = Color(0.42, 0.80, 1.0, 0.45)
	bar_fill.shadow_size = 6
	theme.set_stylebox("fill", "ProgressBar", bar_fill)

	return theme
