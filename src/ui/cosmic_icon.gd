class_name CosmicIcon
extends Control

## Prozedurale, gestochen scharfe Vektor-Icons fuer die neue ECHOES-Oberflaeche.
## Zeichnet duenne leuchtende Linien- & Geometrie-Symbole direkt ueber CanvasItem
## (keine System-Emojis, aufloesungsunabhaengig, abgestimmt auf die visuelle Referenz).

var icon_name: String = "eye_observe"
var icon_color: Color = Color(0.76, 0.92, 1.0, 1.0)
var glow_color: Color = Color(0.32, 0.78, 1.0, 0.28)
var stroke_width: float = 1.6
var draw_glow: bool = true


func _init(p_icon: String = "eye_observe", p_size: Vector2 = Vector2(20, 20), p_color: Color = Color(0.78, 0.93, 1.0, 1.0)) -> void:
	icon_name = p_icon
	icon_color = p_color
	glow_color = Color(p_color.r, p_color.g, p_color.b, 0.26)
	custom_minimum_size = p_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_icon(p_icon: String, p_color: Color = Color(-1, 0, 0, 0)) -> void:
	icon_name = p_icon
	if p_color.r >= 0.0:
		icon_color = p_color
		glow_color = Color(p_color.r, p_color.g, p_color.b, 0.28)
	queue_redraw()


func _draw() -> void:
	var c := size * 0.5
	var r := minf(size.x, size.y) * 0.42
	if r <= 1.0:
		return

	if draw_glow:
		draw_circle(c, r * 0.88, Color(glow_color.r, glow_color.g, glow_color.b, glow_color.a * 0.35))

	var col := icon_color
	var w := stroke_width

	match icon_name:
		"echoes_logo":
			draw_arc(c, r * 0.92, -0.5, PI * 1.45, 28, Color(0.45, 0.85, 1.0, 0.95), w * 1.15, true)
			draw_arc(c, r * 0.62, 0.8, PI * 2.15, 24, Color(0.72, 0.52, 1.0, 0.95), w * 1.05, true)
			draw_arc(c, r * 0.34, -1.2, PI * 1.2, 18, Color(0.95, 0.98, 1.0, 0.95), w * 0.95, true)
			draw_circle(c, r * 0.16, Color(0.78, 0.96, 1.0, 1.0))

		"journey_star":
			_draw_four_star(c, r * 0.95, r * 0.30, col)
			draw_circle(c + Vector2(r * 0.62, -r * 0.55), r * 0.13, col)

		"book_discoveries":
			var bw := r * 0.88
			var bh := r * 0.68
			draw_polyline(PackedVector2Array([
				c + Vector2(-bw, -bh * 0.8), c + Vector2(-bw * 0.08, -bh * 0.62),
				c + Vector2(-bw * 0.08, bh * 0.88), c + Vector2(-bw, bh * 0.72), c + Vector2(-bw, -bh * 0.8)
			]), col, w, true)
			draw_polyline(PackedVector2Array([
				c + Vector2(bw, -bh * 0.8), c + Vector2(bw * 0.08, -bh * 0.62),
				c + Vector2(bw * 0.08, bh * 0.88), c + Vector2(bw, bh * 0.72), c + Vector2(bw, -bh * 0.8)
			]), col, w, true)

		"archive_scroll":
			draw_rect(Rect2(c - Vector2(r * 0.68, r * 0.76), Vector2(r * 1.36, r * 1.52)), col, false, w)
			draw_line(c + Vector2(-r * 0.38, -r * 0.30), c + Vector2(r * 0.38, -r * 0.30), col, w, true)
			draw_line(c + Vector2(-r * 0.38, 0.02 * r), c + Vector2(r * 0.38, 0.02 * r), col, w, true)
			draw_line(c + Vector2(-r * 0.38, r * 0.34), c + Vector2(r * 0.18, r * 0.34), col, w, true)

		"goals_nodes", "constellation_shape":
			var p0 := c + Vector2(-r * 0.72, r * 0.45)
			var p1 := c + Vector2(-r * 0.15, -r * 0.62)
			var p2 := c + Vector2(r * 0.68, -r * 0.18)
			var p3 := c + Vector2(r * 0.25, r * 0.65)
			draw_line(p0, p1, col, w * 0.9, true)
			draw_line(p1, p2, col, w * 0.9, true)
			draw_line(p1, p3, col, w * 0.9, true)
			draw_line(p2, p3, col, w * 0.9, true)
			for p in [p0, p1, p2, p3]:
				draw_circle(p, r * 0.19, col)

		"help_question":
			draw_arc(c, r * 0.90, 0.0, TAU, 28, col, w, true)
			draw_arc(c + Vector2(0.0, -r * 0.18), r * 0.28, -PI * 0.95, PI * 0.35, 16, col, w, true)
			draw_line(c + Vector2(0.0, r * 0.08), c + Vector2(0.0, r * 0.26), col, w, true)
			draw_circle(c + Vector2(0.0, r * 0.50), r * 0.09, col)

		"settings_gear":
			draw_arc(c, r * 0.38, 0.0, TAU, 20, col, w, true)
			draw_arc(c, r * 0.72, 0.0, TAU, 24, Color(col.r, col.g, col.b, 0.55), w * 0.8, true)
			for i in range(8):
				var a := float(i) * TAU / 8.0
				var dir := Vector2(cos(a), sin(a))
				draw_line(c + dir * r * 0.66, c + dir * r * 0.94, col, w * 1.15, true)

		"cloud_save":
			draw_arc(c + Vector2(-r * 0.36, r * 0.12), r * 0.36, PI * 0.5, PI * 1.55, 14, col, w, true)
			draw_arc(c + Vector2(0.0, -r * 0.14), r * 0.44, PI * 1.0, PI * 2.0, 16, col, w, true)
			draw_arc(c + Vector2(r * 0.40, r * 0.14), r * 0.34, -PI * 0.55, PI * 0.5, 14, col, w, true)
			draw_line(c + Vector2(-r * 0.38, r * 0.48), c + Vector2(r * 0.42, r * 0.48), col, w, true)
			# Down arrow
			draw_line(c + Vector2(0.0, -r * 0.06), c + Vector2(0.0, r * 0.36), col, w, true)
			draw_line(c + Vector2(-r * 0.20, r * 0.18), c + Vector2(0.0, r * 0.36), col, w, true)
			draw_line(c + Vector2(r * 0.20, r * 0.18), c + Vector2(0.0, r * 0.36), col, w, true)

		"eye_observe":
			var pts_top := PackedVector2Array()
			var pts_bot := PackedVector2Array()
			for i in range(13):
				var t := float(i) / 12.0
				var x := lerpf(-r * 0.96, r * 0.96, t)
				var arch := sin(t * PI) * r * 0.56
				pts_top.append(c + Vector2(x, -arch))
				pts_bot.append(c + Vector2(x, arch))
			draw_polyline(pts_top, col, w, true)
			draw_polyline(pts_bot, col, w, true)
			draw_arc(c, r * 0.30, 0.0, TAU, 20, col, w, true)
			draw_circle(c, r * 0.11, col)

		"magnifier_investigate":
			var gc := c + Vector2(-r * 0.16, -r * 0.16)
			draw_arc(gc, r * 0.58, 0.0, TAU, 24, col, w, true)
			draw_line(gc + Vector2(r * 0.42, r * 0.42), c + Vector2(r * 0.88, r * 0.88), col, w * 1.25, true)

		"flask_experiment":
			draw_line(c + Vector2(-r * 0.28, -r * 0.84), c + Vector2(r * 0.28, -r * 0.84), col, w, true)
			draw_polyline(PackedVector2Array([
				c + Vector2(-r * 0.20, -r * 0.84),
				c + Vector2(-r * 0.20, -r * 0.28),
				c + Vector2(-r * 0.78, r * 0.74),
				c + Vector2(r * 0.78, r * 0.74),
				c + Vector2(r * 0.20, -r * 0.28),
				c + Vector2(r * 0.20, -r * 0.84),
			]), col, w, true)
			draw_line(c + Vector2(-r * 0.46, r * 0.26), c + Vector2(r * 0.46, r * 0.26), Color(col.r, col.g, col.b, 0.72), w * 0.9, true)

		"wave_influence":
			var pts := PackedVector2Array()
			for i in range(17):
				var t := float(i) / 16.0
				var x := lerpf(-r * 0.92, r * 0.92, t)
				var y := sin(t * TAU) * r * 0.44
				pts.append(c + Vector2(x, y))
			draw_polyline(pts, col, w, true)
			draw_circle(c + Vector2(-r * 0.50, -r * 0.42), r * 0.13, col)
			draw_circle(c + Vector2(r * 0.50, r * 0.42), r * 0.13, col)

		"shield_sustain", "stabilizer_shield":
			var poly := PackedVector2Array([
				c + Vector2(0.0, -r * 0.90),
				c + Vector2(r * 0.76, -r * 0.56),
				c + Vector2(r * 0.68, r * 0.18),
				c + Vector2(0.0, r * 0.92),
				c + Vector2(-r * 0.68, r * 0.18),
				c + Vector2(-r * 0.76, -r * 0.56),
				c + Vector2(0.0, -r * 0.90),
			])
			draw_polyline(poly, col, w, true)
			draw_line(c + Vector2(0.0, -r * 0.36), c + Vector2(0.0, r * 0.38), Color(col.r, col.g, col.b, 0.72), w * 0.85, true)
			draw_line(c + Vector2(-r * 0.30, 0.0), c + Vector2(r * 0.30, 0.0), Color(col.r, col.g, col.b, 0.72), w * 0.85, true)

		"spiral_expand", "manipulator_vortex":
			var prev := c
			var first := true
			for i in range(34):
				var t := float(i) / 33.0
				var ang := t * PI * 3.1
				var rad := t * r * 0.92
				var pt := c + Vector2(cos(ang), sin(ang)) * rad
				if not first:
					draw_line(prev, pt, col, w, true)
				first = false
				prev = pt
			draw_circle(c, r * 0.14, col)

		"scanner_reticle":
			draw_arc(c, r * 0.68, 0.0, TAU, 24, col, w, true)
			draw_circle(c, r * 0.15, col)
			# Corner bracket ticks
			var b := r * 0.92
			var k := r * 0.54
			draw_line(c + Vector2(-b, -k), c + Vector2(-b, -b), col, w, true)
			draw_line(c + Vector2(-b, -b), c + Vector2(-k, -b), col, w, true)
			draw_line(c + Vector2(b, -k), c + Vector2(b, -b), col, w, true)
			draw_line(c + Vector2(b, -b), c + Vector2(k, -b), col, w, true)
			draw_line(c + Vector2(-b, k), c + Vector2(-b, b), col, w, true)
			draw_line(c + Vector2(-b, b), c + Vector2(-k, b), col, w, true)
			draw_line(c + Vector2(b, k), c + Vector2(b, b), col, w, true)
			draw_line(c + Vector2(b, b), c + Vector2(k, b), col, w, true)

		"impulse_wave":
			var pts := PackedVector2Array([
				c + Vector2(-r * 0.95, 0.0),
				c + Vector2(-r * 0.54, 0.0),
				c + Vector2(-r * 0.34, -r * 0.68),
				c + Vector2(-r * 0.08, r * 0.78),
				c + Vector2(r * 0.20, -r * 0.86),
				c + Vector2(r * 0.44, r * 0.46),
				c + Vector2(r * 0.62, 0.0),
				c + Vector2(r * 0.95, 0.0),
			])
			draw_polyline(pts, col, w * 1.1, true)

		"link_nodes":
			var a := c + Vector2(-r * 0.58, r * 0.52)
			var b := c + Vector2(r * 0.58, -r * 0.52)
			draw_line(a, b, col, w * 1.1, true)
			draw_arc(a, r * 0.28, 0.0, TAU, 16, col, w, true)
			draw_arc(b, r * 0.28, 0.0, TAU, 16, col, w, true)
			draw_circle(a, r * 0.10, col)
			draw_circle(b, r * 0.10, col)

		"sliders_modulate":
			for row_i in range(3):
				var y := c.y + float(row_i - 1) * r * 0.58
				var kx := c.x + (r * 0.32 if row_i == 0 else (-r * 0.26 if row_i == 1 else r * 0.16))
				draw_line(Vector2(c.x - r * 0.86, y), Vector2(c.x + r * 0.86, y), Color(col.r, col.g, col.b, 0.72), w, true)
				draw_circle(Vector2(kx, y), r * 0.18, col)

		"spark_energy":
			_draw_four_star(c, r * 0.92, r * 0.22, col)
			draw_line(c + Vector2(-r * 0.52, -r * 0.52), c + Vector2(r * 0.52, r * 0.52), Color(col.r, col.g, col.b, 0.65), w * 0.85, true)
			draw_line(c + Vector2(r * 0.52, -r * 0.52), c + Vector2(-r * 0.52, r * 0.52), Color(col.r, col.g, col.b, 0.65), w * 0.85, true)

		"lock_padlock":
			draw_arc(c + Vector2(0.0, -r * 0.20), r * 0.40, PI, TAU, 16, col, w, true)
			draw_rect(Rect2(c + Vector2(-r * 0.58, -r * 0.12), Vector2(r * 1.16, r * 0.94)), col, false, w)
			draw_circle(c + Vector2(0.0, r * 0.26), r * 0.12, col)
			draw_line(c + Vector2(0.0, r * 0.34), c + Vector2(0.0, r * 0.56), col, w, true)

		"check_circle":
			draw_circle(c, r * 0.86, Color(0.20, 0.86, 0.78, 0.95))
			draw_polyline(PackedVector2Array([
				c + Vector2(-r * 0.40, 0.02 * r),
				c + Vector2(-r * 0.08, r * 0.36),
				c + Vector2(r * 0.44, -r * 0.32),
			]), Color(0.03, 0.06, 0.14, 1.0), w * 1.25, true)

		"empty_circle":
			draw_arc(c, r * 0.82, 0.0, TAU, 20, Color(col.r, col.g, col.b, 0.68), w, true)

		"pause":
			draw_rect(Rect2(c + Vector2(-r * 0.42, -r * 0.56), Vector2(r * 0.28, r * 1.12)), col, true)
			draw_rect(Rect2(c + Vector2(r * 0.14, -r * 0.56), Vector2(r * 0.28, r * 1.12)), col, true)

		"play":
			draw_colored_polygon(PackedVector2Array([
				c + Vector2(-r * 0.36, -r * 0.60),
				c + Vector2(r * 0.62, 0.0),
				c + Vector2(-r * 0.36, r * 0.60),
			]), col)

		"fast_forward":
			draw_polyline(PackedVector2Array([
				c + Vector2(-r * 0.56, -r * 0.48),
				c + Vector2(-r * 0.04, 0.0),
				c + Vector2(-r * 0.56, r * 0.48),
			]), col, w * 1.15, true)
			draw_polyline(PackedVector2Array([
				c + Vector2(r * 0.08, -r * 0.48),
				c + Vector2(r * 0.60, 0.0),
				c + Vector2(r * 0.08, r * 0.48),
			]), col, w * 1.15, true)

		"mouse_lmb", "mouse_rmb", "mouse_wheel":
			var mw := r * 0.62
			var mh := r * 0.88
			draw_rect(Rect2(c - Vector2(mw, mh), Vector2(mw * 2.0, mh * 2.0)), col, false, w * 0.9)
			draw_line(c + Vector2(-mw, -mh * 0.14), c + Vector2(mw, -mh * 0.14), col, w * 0.8, true)
			draw_line(c + Vector2(0.0, -mh), c + Vector2(0.0, -mh * 0.14), col, w * 0.8, true)
			if icon_name == "mouse_lmb":
				draw_rect(Rect2(c + Vector2(-mw + 1.5, -mh + 1.5), Vector2(mw - 2.0, mh * 0.86 - 2.5)), Color(0.45, 0.92, 1.0, 0.88), true)
			elif icon_name == "mouse_rmb":
				draw_rect(Rect2(c + Vector2(1.0, -mh + 1.5), Vector2(mw - 2.5, mh * 0.86 - 2.5)), Color(0.45, 0.92, 1.0, 0.88), true)
			else:
				draw_rect(Rect2(c + Vector2(-r * 0.14, -mh * 0.72), Vector2(r * 0.28, mh * 0.45)), Color(0.45, 0.92, 1.0, 0.95), true)

		"crystal":
			var pts := PackedVector2Array([
				c + Vector2(0.0, -r * 0.95),
				c + Vector2(r * 0.62, -r * 0.12),
				c + Vector2(0.0, r * 0.95),
				c + Vector2(-r * 0.62, -r * 0.12),
			])
			draw_colored_polygon(pts, Color(0.54, 0.42, 0.98, 0.42))
			draw_polyline(pts + PackedVector2Array([pts[0]]), col, w * 1.1, true)
			draw_line(c + Vector2(0.0, -r * 0.95), c + Vector2(0.0, r * 0.95), Color(0.75, 0.96, 1.0, 0.85), w * 0.85, true)

		_:
			draw_arc(c, r * 0.70, 0.0, TAU, 20, col, w, true)


func _draw_four_star(c: Vector2, outer_r: float, inner_r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(8):
		var a := float(i) * PI * 0.25 - PI * 0.5
		var rr := outer_r if i % 2 == 0 else inner_r
		pts.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, col)
