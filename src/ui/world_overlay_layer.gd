class_name WorldOverlayLayer
extends Control

## Direkte 3D-projizierte Welt-Overlays gemaess der neuen Referenzgrafik:
## 1. Radiales Kontext-Aktionsmenue direkt um die ausgewaehlte Manifestation
##    (leuchtender Ring + 5 runde Kontext-Buttons: Untersuchen, Scannen, Verbinden, Impuls, Modulieren/Stabilisieren)
## 2. Schwebende Resonanzverbindungs-Plaketten ("Resonanzverbindung · Stark (72 %)") im 3D-Raum
## 3. Interaktiver leuchtender Verbindungsstrahl beim Knuepfen neuer Kopplungen
## 4. Dezente Steuerungslegende unten links (Maus + WASD + Shift Schnellflug)

signal context_action_triggered(action_id: String, instance_id: String)
signal locked_context_action_clicked(action_id: String, unlock_key: String)
signal relationship_badge_clicked(source_id: String, target_id: String)

const RADIAL_RADIUS := 136.0
const NODE_BTN_SIZE := Vector2(72, 72)

var _loc: LocalizationService
var _engine: SimulationEngine
var _world_view: WorldView

var _selected_id: String = ""
var _radial_center: Vector2 = Vector2.ZERO
var _radial_visible: bool = false
var _radial_alpha: float = 0.0
var _radial_buttons: Array[Dictionary] = []
var _last_action_sig: String = ""
var _pulse_time: float = 0.0

var _linking_source_id: String = ""
var _rel_badges: Array[Dictionary] = [] # [{panel, title_lbl, sub_lbl, source_id, target_id}]
var _legend_box: VBoxContainer
var _legend_labels: Dictionary = {}


func setup(loc: LocalizationService, engine: SimulationEngine) -> void:
	_loc = loc
	_engine = engine
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_controls_legend()
	refresh_texts()


func bind_world_view(wv: WorldView) -> void:
	_world_view = wv


func set_selected_instance(instance_id: String) -> void:
	if _selected_id != instance_id:
		_selected_id = instance_id
		_last_action_sig = ""
	if _selected_id == "":
		_clear_radial_buttons()
		_radial_visible = false
	else:
		_rebuild_radial_buttons()


func set_linking_source(source_id: String) -> void:
	_linking_source_id = source_id
	queue_redraw()


func get_linking_source() -> String:
	return _linking_source_id


func is_radial_visible() -> bool:
	return _radial_visible and not _radial_buttons.is_empty()


func get_radial_action_ids() -> Array[String]:
	var ids: Array[String] = []
	for item in _radial_buttons:
		ids.append(String(item["id"]))
	return ids


func sync_from_state() -> void:
	if _selected_id != "" and _engine != null and _engine.state.instances.has(_selected_id):
		_rebuild_radial_buttons()
	elif _selected_id != "":
		set_selected_instance("")
	_sync_relationship_badges()


func _process(delta: float) -> void:
	_pulse_time += delta
	_update_radial_projection(delta)
	_update_relationship_badge_positions()
	if _radial_visible or _linking_source_id != "":
		queue_redraw()


func _rebuild_radial_buttons() -> void:
	if _engine == null or _selected_id == "" or not _engine.state.instances.has(_selected_id):
		_clear_radial_buttons()
		return
	var actions := ToolSystem.get_context_actions(_engine.state, _selected_id, _engine.definitions)
	var sig := _selected_id + "|" + _loc.get_locale()
	for a in actions:
		sig += "|%s:%d:%d" % [String(a["id"]), 1 if bool(a["unlocked"]) else 0, 1 if bool(a["recommended"]) else 0]
	if sig == _last_action_sig:
		return
	_last_action_sig = sig

	_clear_radial_buttons()

	for a in actions:
		var aid := String(a["id"])
		var unlocked := bool(a["unlocked"])
		var rec := bool(a["recommended"])
		var unlock_key := String(a["unlock_key"])

		var btn := Button.new()
		btn.custom_minimum_size = NODE_BTN_SIZE
		btn.size = NODE_BTN_SIZE
		btn.focus_mode = Control.FOCUS_NONE

		var normal_border := UiThemeFactory.BORDER_ACTIVE if rec else (Color(0.56, 0.58, 0.98, 0.78) if unlocked else Color(0.32, 0.36, 0.54, 0.42))
		var normal_bg := Color(0.065, 0.082, 0.215, 0.88) if unlocked else Color(0.036, 0.044, 0.110, 0.65)
		btn.add_theme_stylebox_override("normal", UiThemeFactory.create_button_style(normal_bg, normal_border, 36, rec))
		btn.add_theme_stylebox_override("hover", UiThemeFactory.create_button_style(Color(0.14, 0.18, 0.40, 0.95), UiThemeFactory.BORDER_ACTIVE, 36, true))
		btn.add_theme_stylebox_override("pressed", UiThemeFactory.create_button_style(UiThemeFactory.BG_BUTTON_ACTIVE, UiThemeFactory.BORDER_ACTIVE, 36, true))
		btn.add_theme_stylebox_override("focus", UiThemeFactory.create_button_style(normal_bg, UiThemeFactory.BORDER_ACTIVE, 36, rec))

		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 2)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(v)

		var c := CenterContainer.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(c)

		var ic_col := UiThemeFactory.TEXT_CYAN if rec else (UiThemeFactory.TEXT_PRIMARY if unlocked else UiThemeFactory.TEXT_MUTED)
		var ic := CosmicIcon.new(String(a["icon"]) if unlocked else "lock_padlock", Vector2(22, 22), ic_col)
		ic.stroke_width = 1.65
		c.add_child(ic)

		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.text = _loc.tr_key(String(a["label_key"]))
		lbl.add_theme_font_size_override("font_size", 10)
		lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY if unlocked else UiThemeFactory.TEXT_MUTED)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(lbl)

		if unlocked:
			btn.pressed.connect(func() -> void: context_action_triggered.emit(aid, _selected_id))
			btn.tooltip_text = lbl.text
		else:
			btn.pressed.connect(func() -> void: locked_context_action_clicked.emit(aid, unlock_key))
			btn.tooltip_text = "%s\n%s" % [lbl.text, _loc.tr_key(unlock_key)]

		add_child(btn)
		_radial_buttons.append({
			"id": aid,
			"button": btn,
			"angle_rad": deg_to_rad(float(a["angle_deg"])),
			"recommended": rec,
			"unlocked": unlocked,
		})


func _clear_radial_buttons() -> void:
	for item in _radial_buttons:
		var btn: Button = item["button"]
		if is_instance_valid(btn):
			btn.queue_free()
	_radial_buttons.clear()


func _update_radial_projection(delta: float) -> void:
	if _selected_id == "" or _world_view == null or _engine == null or not _engine.state.instances.has(_selected_id):
		_radial_visible = false
		_radial_alpha = 0.0
		return

	var screen_info := _world_view.project_instance_to_screen(_selected_id)
	if not bool(screen_info.get("visible", false)):
		_radial_visible = false
		for item in _radial_buttons:
			(item["button"] as Button).visible = false
		return

	var vp_size := get_viewport_rect().size
	var raw_pos: Vector2 = screen_info["pos"]
	# Sicher im freien Spielbereich halten (nicht unter TopBar, FocusPanel rechts oder ToolBar unten)
	var clamped := Vector2(
		clampf(raw_pos.x, 220.0, maxf(240.0, vp_size.x - 490.0)),
		clampf(raw_pos.y, 210.0, maxf(230.0, vp_size.y - 295.0))
	)
	if not _radial_visible:
		_radial_center = clamped
	else:
		_radial_center = _radial_center.lerp(clamped, clampf(delta * 16.0, 0.0, 1.0))

	_radial_visible = true
	_radial_alpha = lerpf(_radial_alpha, 1.0, clampf(delta * 12.0, 0.0, 1.0))

	for item in _radial_buttons:
		var btn: Button = item["button"]
		var ang: float = item["angle_rad"]
		var pos := _radial_center + Vector2(cos(ang), sin(ang)) * RADIAL_RADIUS - NODE_BTN_SIZE * 0.5
		btn.position = pos
		btn.visible = true
		btn.modulate.a = _radial_alpha


func _sync_relationship_badges() -> void:
	if _engine == null or _loc == null:
		return
	var active_rels := _engine.state.relationships
	while _rel_badges.size() > active_rels.size():
		var popped: Dictionary = _rel_badges.pop_back()
		var p: PanelContainer = popped["panel"]
		if is_instance_valid(p):
			p.queue_free()

	while _rel_badges.size() < active_rels.size():
		var panel := PanelContainer.new()
		var sb := UiThemeFactory.create_panel_style(14, Color(0.42, 0.78, 1.0, 0.58), Color(0.032, 0.048, 0.135, 0.84), true)
		sb.content_margin_left = 10
		sb.content_margin_right = 12
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		panel.add_theme_stylebox_override("panel", sb)
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(panel)

		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(h)

		var ic_wrap := PanelContainer.new()
		var ic_sb := StyleBoxFlat.new()
		ic_sb.bg_color = Color(0.08, 0.24, 0.36, 0.88)
		ic_sb.border_color = UiThemeFactory.BORDER_ACTIVE
		ic_sb.set_border_width_all(1)
		ic_sb.set_corner_radius_all(14)
		ic_sb.content_margin_left = 4
		ic_sb.content_margin_right = 4
		ic_sb.content_margin_top = 4
		ic_sb.content_margin_bottom = 4
		ic_wrap.add_theme_stylebox_override("panel", ic_sb)
		ic_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(ic_wrap)

		var ic := CosmicIcon.new("impulse_wave", Vector2(16, 16), UiThemeFactory.TEXT_CYAN)
		ic_wrap.add_child(ic)

		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(v)

		var t_lbl := Label.new()
		t_lbl.add_theme_font_size_override("font_size", 11)
		t_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		v.add_child(t_lbl)

		var s_lbl := Label.new()
		s_lbl.add_theme_font_size_override("font_size", 10)
		s_lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
		v.add_child(s_lbl)

		var badge_idx := _rel_badges.size()
		panel.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (ev as InputEventMouseButton).pressed:
				if badge_idx < _rel_badges.size():
					relationship_badge_clicked.emit(String(_rel_badges[badge_idx]["source_id"]), String(_rel_badges[badge_idx]["target_id"]))
		)

		_rel_badges.append({
			"panel": panel,
			"title_lbl": t_lbl,
			"sub_lbl": s_lbl,
			"source_id": "",
			"target_id": "",
		})

	for i in range(active_rels.size()):
		var rel: Dictionary = active_rels[i]
		var entry: Dictionary = _rel_badges[i]
		entry["source_id"] = String(rel.get("source_id", ""))
		entry["target_id"] = String(rel.get("target_id", ""))
		var strength := clampf(float(rel.get("strength", 0.5)), 0.0, 1.0)
		var pct := int(round(strength * 100.0))
		(entry["title_lbl"] as Label).text = _loc.tr_key("WORLD_REL_BADGE_TITLE")
		var sub_key := "WORLD_REL_STRONG" if strength >= 0.65 else ("WORLD_REL_BALANCED" if strength >= 0.35 else "WORLD_REL_FRAGILE")
		(entry["sub_lbl"] as Label).text = _loc.tr_key(sub_key, [pct])


func _update_relationship_badge_positions() -> void:
	if _world_view == null or _engine == null:
		return
	var vp_size := get_viewport_rect().size
	var placed_rects: Array[Rect2] = []
	for entry in _rel_badges:
		var panel: PanelContainer = entry["panel"]
		var sid := String(entry["source_id"])
		var tid := String(entry["target_id"])
		var mid_info := _world_view.project_relationship_midpoint(sid, tid)
		if not bool(mid_info.get("visible", false)):
			panel.visible = false
			continue
		var p: Vector2 = mid_info["pos"]
		var b_size := panel.size if panel.size.x > 10.0 else Vector2(180.0, 44.0)
		var target_pos := p + Vector2(-b_size.x * 0.5, -56.0)
		# Wenn Radial-Menue offen ist, Abstand halten damit nichts ueberlappt
		if _radial_visible and (target_pos + b_size * 0.5).distance_to(_radial_center) < RADIAL_RADIUS + 82.0:
			var push_dir := ((target_pos + b_size * 0.5) - _radial_center).normalized()
			if push_dir.length_squared() < 0.01:
				push_dir = Vector2(-1.0, -0.35).normalized()
			target_pos = _radial_center + push_dir * (RADIAL_RADIUS + 94.0) - b_size * 0.5
		# De-Overlap zwischen mehreren Resonanz-Plaketten
		for prev_r in placed_rects:
			var cur_r := Rect2(target_pos, b_size)
			if cur_r.intersects(prev_r.grow(6.0)):
				target_pos.y = prev_r.position.y - b_size.y - 8.0
		target_pos.x = clampf(target_pos.x, 18.0, maxf(24.0, vp_size.x - 410.0 - b_size.x))
		target_pos.y = clampf(target_pos.y, 68.0, maxf(80.0, vp_size.y - 210.0))
		panel.position = target_pos
		panel.visible = true
		placed_rects.append(Rect2(target_pos, b_size))


func _build_controls_legend() -> void:
	_legend_box = VBoxContainer.new()
	_legend_box.anchor_left = 0.0
	_legend_box.anchor_top = 1.0
	_legend_box.anchor_bottom = 1.0
	_legend_box.offset_left = 20
	_legend_box.offset_top = -224
	_legend_box.offset_right = 230
	_legend_box.offset_bottom = -68
	_legend_box.add_theme_constant_override("separation", 5)
	_legend_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_legend_box)

	_add_mouse_legend_row("mouse_lmb", "CTRL_ACTION")
	_add_mouse_legend_row("mouse_rmb", "CTRL_ROTATE")
	_add_mouse_legend_row("mouse_wheel", "CTRL_ZOOM")
	_add_keys_legend_row(["W", "A", "S", "D"], "CTRL_MOVE")
	_add_keys_legend_row(["Shift"], "CTRL_FAST")


func _add_mouse_legend_row(icon_id: String, text_key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_legend_box.add_child(row)

	var ic := CosmicIcon.new(icon_id, Vector2(18, 18), UiThemeFactory.TEXT_SECONDARY)
	ic.draw_glow = false
	row.add_child(ic)

	var lbl := Label.new()
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	row.add_child(lbl)
	_legend_labels[text_key] = lbl


func _add_keys_legend_row(keys: Array[String], text_key: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_legend_box.add_child(row)

	for k in keys:
		var cap := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.07, 0.16, 0.72)
		sb.border_color = Color(0.48, 0.58, 0.84, 0.62)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 5
		sb.content_margin_right = 5
		sb.content_margin_top = 1
		sb.content_margin_bottom = 1
		cap.add_theme_stylebox_override("panel", sb)
		cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(cap)

		var kl := Label.new()
		kl.text = k
		kl.add_theme_font_size_override("font_size", 10)
		kl.add_theme_color_override("font_color", UiThemeFactory.TEXT_PRIMARY)
		cap.add_child(kl)

	var lbl := Label.new()
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	row.add_child(lbl)
	_legend_labels[text_key] = lbl


func set_legend_visible(vis: bool) -> void:
	if _legend_box != null:
		_legend_box.visible = vis


func refresh_texts() -> void:
	if _loc == null:
		return
	for k in _legend_labels.keys():
		(_legend_labels[k] as Label).text = _loc.tr_key(String(k))
	_last_action_sig = ""
	if _selected_id != "":
		_rebuild_radial_buttons()
	_sync_relationship_badges()


func _draw() -> void:
	# 1. Leuchtender radialer Kontext-Halo um die ausgewaehlte Manifestation (wie Referenzgrafik!)
	if _radial_visible and _radial_alpha > 0.02:
		var a := _radial_alpha
		var pulse := 0.85 + 0.15 * sin(_pulse_time * 2.4)
		# Aeusserer zarter Glanzkreis
		draw_arc(_radial_center, RADIAL_RADIUS, 0.0, TAU, 72, Color(0.45, 0.72, 1.0, 0.20 * a * pulse), 6.0, true)
		# Zweifarbiger Haupt-Ring (oben Cyan -> unten Gold/Violett wie Referenz!)
		draw_arc(_radial_center, RADIAL_RADIUS, -PI * 0.95, 0.15, 48, Color(0.42, 0.90, 1.0, 0.68 * a), 1.8, true)
		draw_arc(_radial_center, RADIAL_RADIUS, 0.15, PI * 1.05, 48, Color(0.95, 0.74, 0.48, 0.62 * a), 1.8, true)
		# Feine Lichtpunkte auf dem Ring
		for i in range(6):
			var ang := float(i) * TAU / 6.0 + _pulse_time * 0.22
			var pt := _radial_center + Vector2(cos(ang), sin(ang)) * RADIAL_RADIUS
			draw_circle(pt, 2.4, Color(0.75, 0.96, 1.0, 0.55 * a))

	# 2. Interaktiver Verbindungsstrahl vom Quell-Objekt zum Mauszeiger
	if _linking_source_id != "" and _world_view != null:
		var src_info := _world_view.project_instance_to_screen(_linking_source_id)
		if bool(src_info.get("visible", false)):
			var p0: Vector2 = src_info["pos"]
			var p1: Vector2 = get_local_mouse_position()
			draw_line(p0, p1, Color(0.42, 0.88, 1.0, 0.25), 7.0, true)
			draw_line(p0, p1, Color(0.68, 0.96, 1.0, 0.88), 2.0, true)
			draw_circle(p0, 6.0, Color(0.44, 0.92, 1.0, 0.92))
			draw_circle(p1, 5.0, Color(0.78, 0.62, 1.0, 0.92))
