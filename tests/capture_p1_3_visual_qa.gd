extends SceneTree

## Grafische & spielerische Qualitaetssicherung (15 Pflicht-Screenshots gemaess P1.3 Abschnitt 21)
## sowie reale Vulkan-Forward+-Performance-Messung (2 / 10 / 50 / 200 Manifestationen)
## mit allen aktiven P1.3-Gameplay-Systemen.

var _phase: int = 0
var _frame: int = 0
var _out_dir: String = ""
var _qa_db_path: String = "user://echoes_p13_visual_qa_tmp.db"
var _main_node: Node = null
var _bench_world: WorldView = null
var _bench_counts: Array[int] = [2, 10, 50, 200]
var _bench_idx: int = 0
var _bench_start_usec: int = 0
var _bench_frames: int = 0


func _process(_delta: float) -> bool:
	_frame += 1
	if _phase == 0:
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
			_main_node.engine.initialize_default_universe(20261208, "univ_p13_qa_slot", "Erstes Universum")
			_main_node._clear_selection()
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.45, -1.2), 11.4)
			_main_node.hud.start_intro_sequence()
			_main_node.hud.sync_from_engine()
		elif _frame == 10:
			# 1. Neuer Spieleinstieg (Atmosphaerisches Intro)
			_save_shot("echoes_p1_3_01_new_game_intro.png")
			_main_node.hud.finish_intro_sequence()
			_main_node.engine.set_onboarding_dismissed(true)
			_main_node.engine.step_ticks(22)
			_main_node.hud.sync_from_engine()
		elif _frame == 18:
			# 2. Erste Manifestationen (freie Weltansicht)
			_save_shot("echoes_p1_3_02_first_manifestations.png")
			_main_node.engine.set_onboarding_dismissed(false)
			_main_node.hud.sync_from_engine()
		elif _frame == 24:
			# 3. Erstes Tutorial (Live-Action-Schritt [1/5])
			_save_shot("echoes_p1_3_03_first_tutorial.png")
			_main_node._select_instance("manif_resonance_node_001", true)
			_main_node._on_investigate_requested("manif_resonance_node_001")
			_main_node.hud.focus_panel.set_inspection_expanded(true)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(0.6, 0.2, -0.4), 8.8)
		elif _frame == 34:
			# 4. Untersuchung einer Manifestation (aufgedeckte Eigenschaften & Vertiefung)
			_save_shot("echoes_p1_3_04_investigation.png")
			_main_node.hud.focus_panel.set_inspection_expanded(false)
			_main_node.hud.focus_panel._set_tab("relationships")
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.0, 0.45, -1.1), 10.6)
		elif _frame == 44:
			# 5. Analyse einer Beziehung & Energiefluss
			_save_shot("echoes_p1_3_05_relationship_analysis.png")
			_main_node.hud._on_activity_selected("experiment")
			var echo_f: float = _main_node.engine.state.get_instance("manif_harmonic_echo_002").frequency_hz
			_main_node._on_experiment_requested("manif_resonance_node_001", "manif_harmonic_echo_002", "hyp_strengthen_resonance", echo_f)
			_main_node.engine.step_ticks(ExperimentSystem.EVAL_TICKS + 2)
			_main_node.hud.activity_workspace.refresh_content(true)
			_main_node.hud.sync_from_engine()
		elif _frame == 52:
			# 6. Experimentieroberflaeche mit realem Vorher->Nachher-Versuchsprotokoll
			_save_shot("echoes_p1_3_06_experiment_ui.png")
			_main_node.hud.activity_workspace.close_workspace()
			_main_node.hud.focus_panel._set_tab("properties")
			_main_node.hud.focus_panel.set_influence_open(true)
			_main_node.hud.focus_panel._inf_slider.value = 0.620
			_main_node.hud.focus_panel._update_influence_preview()
		elif _frame == 58:
			# 7. Spielerinteraktion mit Frequenzanpassung & Erwartungsvorschau
			_save_shot("echoes_p1_3_07_frequency_tuning.png")
			_main_node.hud.focus_panel.set_influence_open(false)
			_main_node.engine.state.get_instance("manif_resonance_node_001").energy_potential = 122.0
			_main_node.engine.state.get_instance("manif_harmonic_echo_002").energy_potential = 74.0
			_main_node.engine.step_ticks(2)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.0, 0.45, -1.1), 11.2)
			_main_node._on_frequency_tune_requested("manif_resonance_node_001", 0.618)
			_main_node.world_view._impulse_renderer._process(0.58)
		elif _frame == 62:
			# 8. Ausgesendeter raeumlicher kosmischer Impuls (0 Ringe!)
			_save_shot("echoes_p1_3_08_emitted_impulse.png")
			_main_node.world_view._impulse_renderer._process(0.68)
		elif _frame == 66:
			# 9. Sichtbare kausale Reaktion der Partner-Manifestation
			_save_shot("echoes_p1_3_09_partner_reaction.png")
			_main_node.hud.set_insights_panel_visible(true)
			_main_node.hud.set_journal_tab("insights")
		elif _frame == 72:
			# 10. Neue Erkenntnis & 3-Tab-Journal
			_save_shot("echoes_p1_3_10_new_insight_journal.png")
			_main_node.hud.set_insights_panel_visible(false)
			# Alle 7 Aktivitaeten freischalten (durch reale Stabilisierung + Gestaltung + Erweiterung)
			_main_node.engine.state.get_instance("manif_resonance_node_001").stability = 0.55
			_main_node.engine.step_ticks(2)
			_main_node._on_stabilize_requested("manif_resonance_node_001")
			_main_node._on_shape_align_requested("manif_resonance_node_001", "manif_harmonic_echo_002")
			_main_node.hud._on_activity_selected("expand")
			_main_node.hud.sync_from_engine()
		elif _frame == 80:
			# 11. Freigeschaltete Aktivitaeten (alle 7 Bereiche aktiv!)
			_save_shot("echoes_p1_3_11_unlocked_activities.png")
			_main_node.hud.activity_workspace.close_workspace()
			_main_node.hud._toggle_chronicle()
		elif _frame == 86:
			# 12. Kausale, filterbare Ereignis-Chronik
			_save_shot("echoes_p1_3_12_event_chronicle.png")
			_main_node.hud._toggle_chronicle()
			# Alle 3 aeusseren Sektoren fuer reiches Universum erschliessen & als Multi-Slot speichern!
			_main_node._on_save_requested()
			_main_node._on_expand_sector_requested()
			_main_node._on_expand_sector_requested()
			_main_node._on_expand_sector_requested()
			_main_node.engine.step_ticks(12)
			_main_node._on_save_new_slot_requested()
			_main_node.hud._toggle_save_slots()
		elif _frame == 94:
			# 13. Gespeicherter Spielstand (Multi-Slot-Spielstandmenue mit 2 Universen)
			_save_shot("echoes_p1_3_13_saved_universe_slots.png")
			var active_uid: String = _main_node.engine.state.universe_id
			_main_node._on_load_slot_requested(active_uid)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(-0.6, 0.5, -1.6), 16.5)
			_main_node.hud.set_insights_panel_visible(true)
			_main_node.hud.set_journal_tab("journey")
		elif _frame == 104:
			# 14. Wiederhergestellter Spielstand (inkl. Spielerreise Phase VI)
			_save_shot("echoes_p1_3_14_restored_universe.png")
			_main_node.hud.set_insights_panel_visible(false)
			_main_node._clear_selection()
			_main_node.engine.set_onboarding_dismissed(true)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(-0.6, 0.5, -1.6), 17.8)
			_main_node.hud.sync_from_engine()
		elif _frame == 116:
			# 15. Gesamtansicht mit mehreren Manifestationen verschiedener Phaenomenfamilien
			_save_shot("echoes_p1_3_15_multi_manifestations_overview.png")
			# Hauptszene fuer den GPU-Benchmark sauber parken (vermeidet WASAPI-Teardown-Race)
			if _main_node.soundscape != null:
				_main_node.soundscape.set_audio_enabled(false)
				_main_node.soundscape.set_process(false)
			_main_node.set_process(false)
			_main_node.world_view.visible = false
			_main_node.world_view.set_process(false)
			_main_node.hud.visible = false
			_main_node.world_view.camera_rig.camera.current = false
			_phase = 1
			_frame = 0
			_bench_idx = 0
	elif _phase == 1:
		# Reale Vulkan-Forward+-Performance-Messung fuer 2 / 10 / 50 / 200 Manifestationen
		if _frame == 3:
			_spawn_bench_world(_bench_counts[_bench_idx])
			_bench_frames = 0
			_bench_start_usec = 0
		elif _frame == 7:
			_bench_start_usec = Time.get_ticks_usec()
			_bench_frames = 0
		elif _frame > 7:
			_bench_frames += 1
			if _bench_frames >= 25:
				var elapsed_ms := float(Time.get_ticks_usec() - _bench_start_usec) / 1000.0
				var avg_ms := elapsed_ms / float(_bench_frames)
				var fps := 1000.0 / maxf(0.001, avg_ms)
				var diag := _bench_world.get_visual_diagnostics()
				print(
					"  [VulkanPerfP13] %3d manifestations | %.2f ms/frame (%.1f FPS) | motes=%d | filaments=%d | lod=%s"
					% [
						_bench_counts[_bench_idx],
						avg_ms,
						fps,
						int(diag["total_mote_particles"]),
						int(diag["total_filament_branches"]),
						JSON.stringify(diag["lod_counts"]),
					]
				)
				_bench_world.queue_free()
				_bench_world = null
				_bench_idx += 1
				if _bench_idx >= _bench_counts.size():
					var gp := ProjectSettings.globalize_path(_qa_db_path)
					if FileAccess.file_exists(gp):
						DirAccess.remove_absolute(gp)
					quit(0)
					return true
				_frame = 0
	return false


func _spawn_bench_world(count: int) -> void:
	_bench_world = WorldView.new()
	root.add_child(_bench_world)
	var defs := DefinitionRepository.new()
	defs.load_from_file()
	var eng := SimulationEngine.new(defs)
	eng.state = UniverseState.new()
	var def_ids := [
		"fixture_resonance_node",
		"fixture_harmonic_echo",
		"manifestation_matter_nucleus",
		"manifestation_stellar_ember",
		"manifestation_void_anomaly",
	]
	var cols := int(ceil(sqrt(float(count))))
	for i in range(count):
		var d := defs.get_definition(def_ids[i % def_ids.size()])
		var pos := Vector3(float(i % cols - cols / 2) * 4.6, float((i % 3) - 1) * 1.4, float(i / cols - cols / 2) * 4.6)
		var inst := ManifestationInstance.create_from_definition("bp13_%03d" % i, d, pos, float(i) * 0.25)
		eng.state.add_instance(inst)
		if i > 0 and i % 4 == 0:
			eng.state.add_relationship("bp13rel_%03d" % i, "bp13_%03d" % (i - 1), "bp13_%03d" % i, "REL_TYPE_HARMONIC_COUPLING", 0.78, 0.85, 0.8, "active")
	eng.step_ticks(3)
	_bench_world.rebuild_from_state(eng)
	_bench_world.camera_rig.camera.make_current()
	_bench_world.camera_rig.focus_on_position(Vector3.ZERO, 12.0 + float(cols) * 2.4)
	_bench_world.update_all_lods()


func _save_shot(filename: String) -> void:
	var img := root.get_texture().get_image()
	var full_path := _out_dir.path_join(filename)
	img.save_png(full_path)
	print("Saved P1.3 QA shot: ", full_path)
