class_name DevVisualShowcase
extends Node3D

## Interne visuelle Testumgebung fuer ECHOES P1.2 (Aufgabe N).
## Nicht Teil der normalen Spieler-UI – dient der systematischen Entwicklung und
## vergleichenden Pruefung aller 7 offiziellen Phaenomenfamilien, Zustaende,
## Resonanz-/Energiefluss-Schichten und Detailstufen (LOD).
## Start: Godot_v4.7.2-stable_win64.exe --path F:\Echoes -s res://tools/run_visual_showcase.gd

var world_view: WorldView
var _showcase_state: UniverseState
var _showcase_defs: DefinitionRepository
var _hud_layer: CanvasLayer
var _panel: PanelContainer
var _lbl_status: Label
var _forced_lod: int = -1
var _show_resonance: bool = true
var _show_energy: bool = true
var _paused: bool = false


func _ready() -> void:
	world_view = WorldView.new()
	world_view.name = "ShowcaseWorldView"
	add_child(world_view)

	_build_showcase_universe()
	_build_dev_controls()

	world_view.camera_rig.focus_on_position(Vector3(0.0, 0.2, 0.0), 17.5)
	world_view.camera_rig._target_yaw = 0.0
	world_view.camera_rig._target_pitch = -0.22


func _build_showcase_universe() -> void:
	_showcase_defs = DefinitionRepository.new()
	_showcase_state = UniverseState.new()
	_showcase_state.universe_id = "dev_visual_showcase"

	var all_profiles := VisualProfileRegistry.get_all_profile_ids()
	var spacing := 4.4
	var start_x := -float(all_profiles.size() - 1) * spacing * 0.5

	for i in range(all_profiles.size()):
		var pid := all_profiles[i]
		var profile := VisualProfileRegistry.get_profile(pid)
		var def_id := "showcase_%s" % pid
		var def_cols: Dictionary = profile["default_colors"]
		var fake_def := {
			"id": def_id,
			"name_key": pid,
			"category_key": String(profile["family_key"]),
			"description_key": pid,
			"visual_profile": {
				"profile_id": pid,
				"core_color": String(def_cols["core"]),
				"accent_color": String(def_cols["accent"]),
				"secondary_color": String(def_cols["secondary"]),
				"base_radius": 0.92,
				"ring_count": 2,
			},
			"base_properties": {
				"frequency_hz": 0.72,
				"resonance": 0.82,
				"stability": 0.84,
				"intensity": 0.72,
				"coherence": 0.85,
				"energy_potential": 110.0,
			},
		}
		_showcase_defs._definitions[def_id] = fake_def

		var inst := ManifestationInstance.create_from_definition(
			"show_%02d_%s" % [i, pid],
			fake_def,
			Vector3(start_x + float(i) * spacing, 0.0, 0.0),
			float(i) * 0.7
		)
		_showcase_state.add_instance(inst)

	# Demo-Resonanzbeziehung + aktiver Energiefluss zwischen Typ 1 (Resonanz) und Typ 2 (Echo)
	var ids := _showcase_state.get_sorted_instance_ids()
	if ids.size() >= 2:
		_showcase_state.add_relationship("rel_show_01", ids[0], ids[1], "REL_TYPE_HARMONIC_COUPLING", 0.84, 0.92, 0.88, "resonating")
		_showcase_state.energy_flows.append({
			"flow_id": "flow_show_01",
			"relationship_id": "rel_show_01",
			"source_id": ids[0],
			"target_id": ids[1],
			"rate_per_sec": 1.35,
			"last_transferred": 0.135,
			"total_transferred": 12.0,
			"state": "active",
		})

	var dummy_engine := SimulationEngine.new(_showcase_defs)
	dummy_engine.state = _showcase_state
	world_view.rebuild_from_state(dummy_engine)


func _build_dev_controls() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 20
	add_child(_hud_layer)

	_panel = PanelContainer.new()
	_panel.theme = UiThemeFactory.create_theme()
	_panel.add_theme_stylebox_override("panel", UiThemeFactory.create_panel_style(10, UiThemeFactory.BORDER_ACTIVE, UiThemeFactory.BG_PANEL))
	_panel.offset_left = 16
	_panel.offset_top = 16
	_panel.offset_right = 336
	_panel.offset_bottom = 320
	_hud_layer.add_child(_panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_panel.add_child(v)

	var title := Label.new()
	title.text = "ECHOES Dev Visual Showcase (7 Familien)"
	title.add_theme_color_override("font_color", UiThemeFactory.TEXT_CYAN)
	v.add_child(title)

	_lbl_status = Label.new()
	_lbl_status.add_theme_font_size_override("font_size", 11)
	_lbl_status.add_theme_color_override("font_color", UiThemeFactory.TEXT_SECONDARY)
	v.add_child(_lbl_status)

	var row_state := HBoxContainer.new()
	v.add_child(row_state)
	_add_btn(row_state, "Stabil (0.9)", func() -> void: apply_global_state(0.92, 0.82, 0.72, 0.88))
	_add_btn(row_state, "Instabil (0.2)", func() -> void: apply_global_state(0.20, 0.88, 0.85, 0.32))

	var row_lod := HBoxContainer.new()
	v.add_child(row_lod)
	_add_btn(row_lod, "LOD Auto", func() -> void: set_lod(-1))
	_add_btn(row_lod, "HIGH", func() -> void: set_lod(0))
	_add_btn(row_lod, "MED", func() -> void: set_lod(1))
	_add_btn(row_lod, "LOW", func() -> void: set_lod(2))

	var row_layers := HBoxContainer.new()
	v.add_child(row_layers)
	_add_btn(row_layers, "Resonanz An/Aus", func() -> void:
		_show_resonance = not _show_resonance
		world_view._energy_flow_visual.set_layers_visible(_show_resonance, _show_energy)
		_refresh_status()
	)
	_add_btn(row_layers, "Energiefluss An/Aus", func() -> void:
		_show_energy = not _show_energy
		world_view._energy_flow_visual.set_layers_visible(_show_resonance, _show_energy)
		_refresh_status()
	)

	var row_cam := HBoxContainer.new()
	v.add_child(row_cam)
	_add_btn(row_cam, "Alle 7 (Weit)", func() -> void: world_view.camera_rig.focus_on_position(Vector3.ZERO, 19.5))
	_add_btn(row_cam, "Nah (Fokus)", func() -> void: world_view.camera_rig.focus_on_position(Vector3(-13.2, 0.0, 0.0), 5.2))
	_add_btn(row_cam, "Pause", func() -> void:
		_paused = not _paused
		set_process_mode(Node.PROCESS_MODE_ALWAYS)
		for vis in world_view._visuals.values():
			vis.set_process(not _paused)
		_refresh_status()
	)

	_refresh_status()


func _add_btn(parent: Container, label: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	UiThemeFactory.style_button(b, false, 5)
	parent.add_child(b)


func set_ui_visible(flag: bool) -> void:
	if _hud_layer != null:
		_hud_layer.visible = flag


func set_lod(lod: int) -> void:
	_forced_lod = lod
	world_view.set_forced_lod(lod)
	_refresh_status()


func apply_global_state(stability: float, resonance: float, intensity: float, coherence: float) -> void:
	for inst in _showcase_state.instances.values():
		inst.stability = stability
		inst.resonance = resonance
		inst.intensity = intensity
		inst.coherence = coherence
	var dummy_engine := SimulationEngine.new(_showcase_defs)
	dummy_engine.state = _showcase_state
	world_view.sync_from_state(dummy_engine)
	_refresh_status()


func _refresh_status() -> void:
	var diag := world_view.get_visual_diagnostics()
	_lbl_status.text = "Profile: %d | Partikel: %d | LOD: %s | Res:%s Flow:%s" % [
		Array(diag["distinct_profiles"]).size(),
		int(diag["total_mote_particles"]),
		"Auto" if _forced_lod < 0 else str(_forced_lod),
		"ON" if _show_resonance else "OFF",
		"ON" if _show_energy else "OFF",
	]
