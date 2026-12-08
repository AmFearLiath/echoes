class_name ManifestationPortraitBanner
extends Control

## Prozedurales kosmisches Portrait- & Entwicklungsstufen-Banner fuer das rechte FocusPanel.
## Rendert eine atmosphaerische, typ-spezifische Lichtstruktur (Kristallblueten, Echo-Membran,
## Materie-Cluster, Sternenglut, Leere-Anomalie) passend zur neuen Referenzgrafik.

var profile_id: String = "crystalline_resonance"
var intensity: float = 0.8
var stage_index: int = 1 # 0=Keim, 1=Resonant, 2=Entfaltet
var compact_mode: bool = false
var highlighted: bool = false
var _phase: float = 0.0


func _init(p_profile: String = "crystalline_resonance", p_compact: bool = false, p_stage: int = 1) -> void:
	profile_id = p_profile
	compact_mode = p_compact
	stage_index = p_stage
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(68, 56) if compact_mode else Vector2(320, 96)


func set_visual_state(p_profile: String, p_intensity: float = 0.8, p_stage: int = 1, p_highlighted: bool = false) -> void:
	var changed := (profile_id != p_profile) or (stage_index != p_stage) or (highlighted != p_highlighted) or absf(intensity - p_intensity) > 0.04
	profile_id = p_profile
	intensity = clampf(p_intensity, 0.2, 1.0)
	stage_index = clampi(p_stage, 0, 2)
	highlighted = p_highlighted
	if changed:
		queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_phase += delta * 0.9
	queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var c := size * 0.5
	var base_r := minf(size.x, size.y) * (0.42 if compact_mode else 0.58)

	# Tiefes kosmisches Hintergrundfeld
	var bg_col := Color(0.025, 0.032, 0.095, 0.92)
	if compact_mode:
		bg_col = Color(0.045, 0.062, 0.165, 0.72) if highlighted else Color(0.022, 0.030, 0.082, 0.55)
	draw_rect(rect, bg_col, true)

	var primary := Color(0.42, 0.88, 1.0, 1.0)
	var secondary := Color(0.70, 0.42, 1.0, 1.0)
	var core := Color(0.92, 0.98, 1.0, 1.0)

	match profile_id:
		"profile_origin_echo":
			primary = Color(0.56, 0.86, 1.0, 1.0)
			secondary = Color(0.84, 0.52, 0.98, 1.0)
		"profile_matter_formation":
			primary = Color(1.0, 0.78, 0.44, 1.0)
			secondary = Color(0.54, 0.88, 0.86, 1.0)
		"profile_stellar_phenomenon":
			primary = Color(1.0, 0.74, 0.28, 1.0)
			secondary = Color(1.0, 0.36, 0.24, 1.0)
			core = Color(1.0, 0.96, 0.76, 1.0)
		"profile_unknown_anomaly":
			primary = Color(0.88, 0.30, 0.82, 1.0)
			secondary = Color(0.36, 0.14, 0.68, 1.0)
			core = Color(0.04, 0.02, 0.08, 1.0)

	var scale_stage := 0.72 + float(stage_index) * 0.16
	var r := base_r * scale_stage

	# Weiche Nebel-Aura (keine harten geometrischen Ringe!)
	draw_circle(c, r * 1.45, Color(secondary.r, secondary.g, secondary.b, 0.14 * intensity))
	draw_circle(c + Vector2(-r * 0.42, 0.0), r * 0.95, Color(primary.r, primary.g, primary.b, 0.12 * intensity))
	draw_circle(c + Vector2(r * 0.42, 0.0), r * 0.95, Color(secondary.r, secondary.g, secondary.b, 0.12 * intensity))

	# Organische strahlende Filamente / Kristallfacetten je nach Profil
	if profile_id == "profile_resonance_structure" or profile_id == "crystalline_resonance":
		var petals := 5 + stage_index * 2
		for i in range(petals):
			var spread := (float(i) / float(maxi(1, petals - 1)) - 0.5) * 2.15
			var ang := -PI * 0.5 + spread + sin(_phase + float(i)) * 0.04
			var len_p := r * (1.28 - absf(spread) * 0.26)
			var dir := Vector2(cos(ang), sin(ang))
			var side := Vector2(-dir.y, dir.x) * (r * 0.20)
			var base_p := c + Vector2(0.0, r * 0.38)
			var tip := base_p + dir * len_p
			var poly := PackedVector2Array([base_p, base_p + dir * len_p * 0.45 + side, tip, base_p + dir * len_p * 0.45 - side])
			var tint := primary.lerp(secondary, absf(spread) * 0.65)
			draw_colored_polygon(poly, Color(tint.r, tint.g, tint.b, 0.48 + intensity * 0.32))
			draw_polyline(poly + PackedVector2Array([base_p]), Color(core.r, core.g, core.b, 0.78), 1.1, true)
		draw_circle(c + Vector2(0.0, r * 0.16), r * 0.32, Color(core.r, core.g, core.b, 0.52))
	elif profile_id == "profile_origin_echo":
		for layer in range(2 + stage_index):
			var pts := PackedVector2Array()
			var rr := r * (0.48 + float(layer) * 0.26)
			for s in range(29):
				var a := float(s) * TAU / 28.0
				var wob := 1.0 + 0.14 * sin(a * 3.0 + _phase + float(layer))
				pts.append(c + Vector2(cos(a) * rr * 1.18 * wob, sin(a) * rr * 0.88 * wob))
			var tint := primary.lerp(secondary, float(layer) / 3.0)
			draw_polyline(pts, Color(tint.r, tint.g, tint.b, 0.72), 1.5, true)
		draw_circle(c, r * 0.34, Color(core.r, core.g, core.b, 0.45))
	elif profile_id == "profile_stellar_phenomenon":
		for ray in range(8 + stage_index * 3):
			var a := float(ray) * TAU / float(8 + stage_index * 3) + _phase * 0.35
			var p1 := c + Vector2(cos(a), sin(a)) * r * 0.52
			var p2 := c + Vector2(cos(a + 0.22), sin(a + 0.22)) * r * 1.18
			draw_line(p1, p2, Color(secondary.r, secondary.g, secondary.b, 0.68), 1.8, true)
		draw_circle(c, r * 0.68, Color(primary.r, primary.g, primary.b, 0.85))
		draw_circle(c, r * 0.42, Color(core.r, core.g, core.b, 0.92))
	elif profile_id == "profile_unknown_anomaly":
		for shard in range(6 + stage_index * 2):
			var a := float(shard) * TAU / float(6 + stage_index * 2) - _phase * 0.4
			var p0 := c + Vector2(cos(a), sin(a)) * r * 0.78
			var p1 := c + Vector2(cos(a + 0.32), sin(a + 0.32)) * r * 1.24
			draw_line(p0, p1, Color(primary.r, primary.g, primary.b, 0.78), 1.6, true)
		draw_circle(c, r * 0.74, Color(primary.r, primary.g, primary.b, 0.36))
		draw_circle(c, r * 0.56, core)
		draw_arc(c, r * 0.58, 0.0, TAU, 28, primary, 1.8, true)
	else:
		# Materie-Keim: facettierter Polyeder-Kern
		var sides := 6 + stage_index
		var pts := PackedVector2Array()
		for i in range(sides):
			var a := float(i) * TAU / float(sides) + _phase * 0.25
			pts.append(c + Vector2(cos(a), sin(a)) * r * 0.84)
		draw_colored_polygon(pts, Color(primary.r, primary.g, primary.b, 0.46))
		draw_polyline(pts + PackedVector2Array([pts[0]]), core, 1.4, true)
		draw_circle(c, r * 0.32, Color(secondary.r, secondary.g, secondary.b, 0.70))

	# Feine Hintergrund-Sterne im Banner
	if not compact_mode:
		for st in range(14):
			var sx := fmod(float(st * 73 + 19), maxf(10.0, size.x - 12.0)) + 6.0
			var sy := fmod(float(st * 41 + 11), maxf(10.0, size.y - 12.0)) + 6.0
			draw_circle(Vector2(sx, sy), 1.2, Color(0.85, 0.94, 1.0, 0.45))

	# Dezenter Rahmen fuer kompakte Entwicklungs-Karten
	if compact_mode:
		var bcol := UiThemeFactory.BORDER_ACTIVE if highlighted else Color(0.36, 0.44, 0.74, 0.42)
		draw_rect(rect.grow(-0.5), bcol, false, 1.5 if highlighted else 1.0)
