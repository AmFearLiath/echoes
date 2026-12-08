extends SceneTree

## Visuelle QA-Capture fuer die neue ECHOES-Spieleroberflaeche (Gameplay-Revolution):
## Erfasst alle zentralen Spielansichten & Aufloesungen in echtem Vulkan 1.4 Forward+
## und prueft reale GPU-Performance mit aktiver neuer HUD-Architektur.

var _frame: int = 0
var _out_dir: String = ""
var _qa_db_path: String = "user://echoes_ui_rev_qa_tmp.db"
var _main_node: Node = null
var _bench_start_usec: int = 0
var _bench_frames: int = 0


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		_out_dir = OS.get_environment("TEMP")
		var gp := ProjectSettings.globalize_path(_qa_db_path)
		if FileAccess.file_exists(gp):
			DirAccess.remove_absolute(gp)

		var packed := load("res://scenes/main.tscn") as PackedScene
		_main_node = packed.instantiate()
		root.add_child(_main_node)
		_main_node.persistence = SqlitePersistenceService.new(_qa_db_path)
		_main_node.localization.set_locale("de")
		_main_node.engine.initialize_default_universe(20261208, "univ_ui_rev_qa", "Kosmische Reise")
		_main_node.engine.set_onboarding_dismissed(true)
		_main_node.hud.clear_toast()
		# Alle 3 aeusseren Sektoren erschliessen fuer reiche, mehrfarbige kosmische Kulisse wie Referenz!
		_main_node.engine.expand_universe_sector()
		_main_node.engine.expand_universe_sector()
		_main_node.engine.expand_universe_sector()
		# Startzustand wie Referenz: Kristalline Manifestation gescannt, alle 5 Kernwerkzeuge frei, Schritt 1 erledigt!
		_main_node.engine.apply_scanner_tool("manif_resonance_node_001")
		_main_node.engine.state.mark_onboarding_step("tool_used_impulse")
		_main_node.engine.state.onboarding_steps.erase("tool_used_impulse")
		# Stabilisator & Manipulator sichtbar freischalten fuer volles 5-Werkzeuge-Referenzbild
		_main_node.engine.state.unlock_insight("insight_first_resonance", "", "manif_resonance_node_001", "")
		_main_node.engine.state.unlocked_activities.assign(["observe", "investigate", "experiment", "influence", "shape", "sustain", "expand"])
		_main_node.engine.step_ticks(14)
		_main_node.world_view.sync_from_state(_main_node.engine)
		_main_node._select_instance("manif_resonance_node_001", true)
		_main_node.hud.activity_bar.set_active_activity("investigate")
		_main_node.hud.tool_bar.set_active_tool("scanner")
		_main_node.hud.clear_toast()
		_main_node.world_view.camera_rig.focus_on_position(Vector3(0.4, 0.3, -1.0), 12.2)
		_main_node.hud.sync_from_engine()

	elif _frame == 14:
		# 1. Hauptansicht gemaess Referenzgrafik (1600x900): Radialmenue, Zielkarte, FocusPanel, ToolBar, ActivityBar, Fortschritt, Resonanz-Plakette
		_save_shot("echoes_rev_01_reference_main_hud.png")
		# Energieimpuls ausloesen fuer sichtbare organische Filament-Ausbreitung!
		_main_node._on_direct_action_triggered("impulse", "manif_resonance_node_001")
		_main_node.world_view._impulse_renderer._process(0.55)

	elif _frame == 20:
		# 2. Aktive Impuls-Ausbreitung & kausale Reaktion + aktualisierte Zielkarte (Ziel 2!)
		_save_shot("echoes_rev_02_impulse_and_goal_progress.png")
		_main_node.hud.top_bar._on_nav_clicked("discoveries")

	elif _frame == 26:
		# 3. Navigationsansicht "Entdeckungen" (Phaenomen-Atlas + Erkenntnisse)
		_save_shot("echoes_rev_03_nav_discoveries.png")
		_main_node.hud.top_bar._on_nav_clicked("archive")

	elif _frame == 32:
		# 4. Navigationsansicht "Archiv" (Kausale filterbare Chronik)
		_save_shot("echoes_rev_04_nav_archive.png")
		_main_node.hud.top_bar._on_nav_clicked("goals")

	elif _frame == 38:
		# 5. Navigationsansicht "Ziele" (Spielziele, Forschungsfragen & 6-Phasen-Reise)
		_save_shot("echoes_rev_05_nav_goals.png")
		_main_node.hud.top_bar.help_toggle_requested.emit()

	elif _frame == 44:
		# 6. Navigationsansicht "Hilfe" (?)
		_save_shot("echoes_rev_06_nav_help.png")
		_main_node.hud.top_bar._on_nav_clicked("journey")
		_main_node.hud._on_activity_selected("experiment")

	elif _frame == 50:
		# 7. Aktivitaetsbereich "Experimentieren" + Expertenansicht im FocusPanel
		_main_node.hud.focus_panel.set_technical_mode(true)
		_save_shot("echoes_rev_07_experiment_and_expert_view.png")
		_main_node.hud.focus_panel.set_technical_mode(false)
		_main_node.hud.activity_workspace.close_workspace()
		# Aufloesungstest: 1280x720 (HD)
		DisplayServer.window_set_size(Vector2i(1280, 720))

	elif _frame == 58:
		# 8. Responsive Layout-Pruefung bei 1280x720
		_save_shot("echoes_rev_08_responsive_720p.png")
		DisplayServer.window_set_size(Vector2i(1600, 900))
		_bench_start_usec = Time.get_ticks_usec()
		_bench_frames = 0

	elif _frame > 58:
		_bench_frames += 1
		if _bench_frames >= 30:
			var elapsed_ms := float(Time.get_ticks_usec() - _bench_start_usec) / 1000.0
			var avg_ms := elapsed_ms / float(_bench_frames)
			var fps := 1000.0 / maxf(0.001, avg_ms)
			print("  [VulkanRevPerf] 5 families + Full New HUD | %.2f ms/frame (%.1f FPS)" % [avg_ms, fps])
			if _main_node.soundscape != null:
				_main_node.soundscape.set_audio_enabled(false)
			var gp := ProjectSettings.globalize_path(_qa_db_path)
			if FileAccess.file_exists(gp):
				DirAccess.remove_absolute(gp)
			quit(0)
			return true
	return false


func _save_shot(filename: String) -> void:
	var img := root.get_texture().get_image()
	var full_path := _out_dir.path_join(filename)
	img.save_png(full_path)
	print("Saved Rev QA shot: ", full_path)
