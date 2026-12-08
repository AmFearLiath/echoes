extends SceneTree

## Grafische Qualitaetssicherung & reale Vulkan-Forward+-Performance-Messung fuer ECHOES P1.2.
## Erzeugt 7 aussagekraeftige Visual-QA-Screenshots (inkl. Manifestation-Unterscheidbarkeitstest
## aller 7 offiziellen Phaenomenfamilien OHNE Beschriftungen) und misst reale Framezeiten
## fuer 2, 10, 50 und 200 Manifestationen.

var _phase: int = 0
var _frame: int = 0
var _out_dir: String = ""
var _main_node: Node = null
var _showcase: DevVisualShowcase = null
var _bench_world: WorldView = null
var _bench_counts: Array[int] = [2, 10, 50, 200]
var _bench_idx: int = 0
var _bench_start_usec: int = 0
var _bench_frames: int = 0


func _process(_delta: float) -> bool:
	_frame += 1
	if _phase == 0:
		# Phase 0: Live-Spiel (Resonanzknoten vs. Harmonisches Echo, Nah, Fern, Instabil, Reaktion)
		if _frame == 1:
			_out_dir = OS.get_environment("TEMP")
			var packed := load("res://scenes/main.tscn") as PackedScene
			_main_node = packed.instantiate()
			root.add_child(_main_node)
			_main_node.engine.initialize_default_universe(20261208)
			_main_node.engine.set_onboarding_dismissed(true)
			_main_node.engine.step_ticks(35)
			_main_node._clear_selection()
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.35, -1.2), 10.6)
			_main_node.hud.sync_from_engine()
		elif _frame == 12:
			_save_shot("echoes_p1_2_qa1_live_game_diorama.png")
			# Nahansicht Resonanzknoten (profile_resonance_structure)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(0.0, 0.0, 0.0), 4.8)
			_main_node.world_view.update_all_lods()
		elif _frame == 24:
			_save_shot("echoes_p1_2_qa2_resonance_node_closeup.png")
			# Nahansicht Harmonisches Echo (profile_origin_echo – 0 Ringe!)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(4.2, 0.9, -2.4), 4.2)
			_main_node.world_view.update_all_lods()
		elif _frame == 36:
			_save_shot("echoes_p1_2_qa3_harmonic_echo_closeup.png")
			# Instabilitaetszustand + Frequenz-Reaktion beider Partner
			_main_node.engine.state.get_instance("manif_resonance_node_001").stability = 0.22
			_main_node.engine.state.get_instance("manif_resonance_node_001").coherence = 0.38
			_main_node.world_view.sync_from_state(_main_node.engine)
			_main_node._select_instance("manif_resonance_node_001", true)
			_main_node._on_frequency_tune_requested("manif_resonance_node_001", 0.62)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.0, 0.35, -1.1), 10.2)
		elif _frame == 44:
			_save_shot("echoes_p1_2_qa4_instability_and_reaction.png")
			# Fernansicht (LOD_LOW aktiv) -> Silhouetten bleiben klar unterscheidbar
			_main_node._clear_selection()
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.35, -1.2), 31.0)
			_main_node.world_view.update_all_lods()
		elif _frame == 56:
			_save_shot("echoes_p1_2_qa5_far_view_lod.png")
			_main_node.queue_free()
			_main_node = null
			_phase = 1
			_frame = 0
	elif _phase == 1:
		# Phase 1: Interne Visuelle Testumgebung – Alle 7 offiziellen Phaenomenfamilien nebeneinander!
		if _frame == 1:
			_showcase = DevVisualShowcase.new()
			root.add_child(_showcase)
			_showcase.set_ui_visible(false) # Manifestation-Unterscheidbarkeitstest OHNE Beschriftungen!
			_showcase.world_view.camera_rig.focus_on_position(Vector3(0.0, 0.1, 0.0), 21.5)
			_showcase.world_view.camera_rig._target_yaw = 0.0
			_showcase.world_view.camera_rig._target_pitch = -0.18
			_showcase.set_lod(0)
		elif _frame == 14:
			_save_shot("echoes_p1_2_qa6_all_7_families_unlabeled.png")
			# Mit Dev-UI + instabilem Zustand zur Pruefung der Testumgebung
			_showcase.set_ui_visible(true)
			_showcase.world_view.camera_rig.focus_on_position(Vector3(2.2, 0.1, 0.0), 22.5)
		elif _frame == 24:
			_save_shot("echoes_p1_2_qa7_dev_showcase_ui.png")
			_showcase.queue_free()
			_showcase = null
			_phase = 2
			_frame = 0
			_bench_idx = 0
	elif _phase == 2:
		# Phase 2: Reale Vulkan-Forward+-Rendering-Skalierung (2 / 10 / 50 / 200 Manifestationen)
		if _frame == 1:
			_spawn_bench_world(_bench_counts[_bench_idx])
			_bench_frames = 0
			_bench_start_usec = 0
		elif _frame == 4:
			# Warmup fertig -> 25 reale Vulkan-Frames messen
			_bench_start_usec = Time.get_ticks_usec()
			_bench_frames = 0
		elif _frame > 4:
			_bench_frames += 1
			if _bench_frames >= 25:
				var elapsed_ms := float(Time.get_ticks_usec() - _bench_start_usec) / 1000.0
				var avg_ms := elapsed_ms / float(_bench_frames)
				var fps := 1000.0 / maxf(0.001, avg_ms)
				var diag := _bench_world.get_visual_diagnostics()
				print(
					"  [VulkanPerf] %3d manifestations | %.2f ms/frame (%.1f FPS) | motes=%d | lod=%s"
					% [
						_bench_counts[_bench_idx],
						avg_ms,
						fps,
						int(diag["total_mote_particles"]),
						JSON.stringify(diag["lod_counts"]),
					]
				)
				_bench_world.queue_free()
				_bench_world = null
				_bench_idx += 1
				if _bench_idx >= _bench_counts.size():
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
	var node_def := defs.get_definition("fixture_resonance_node")
	var echo_def := defs.get_definition("fixture_harmonic_echo")
	var cols := int(ceil(sqrt(float(count))))
	for i in range(count):
		var d := node_def if (i % 2 == 0) else echo_def
		var pos := Vector3(float(i % cols - cols / 2) * 4.2, float((i % 3) - 1) * 1.4, float(i / cols - cols / 2) * 4.2)
		var inst := ManifestationInstance.create_from_definition("bench_%03d" % i, d, pos, float(i) * 0.25)
		eng.state.add_instance(inst)
		if i > 0 and i % 4 == 0:
			eng.state.add_relationship("brel_%03d" % i, "bench_%03d" % (i - 1), "bench_%03d" % i, "REL_TYPE_HARMONIC_COUPLING", 0.78, 0.85, 0.8, "active")
	eng.step_ticks(3)
	_bench_world.rebuild_from_state(eng)
	_bench_world.camera_rig.focus_on_position(Vector3.ZERO, 12.0 + float(cols) * 2.2)
	_bench_world.update_all_lods()


func _save_shot(filename: String) -> void:
	var img := root.get_texture().get_image()
	var full_path := _out_dir.path_join(filename)
	img.save_png(full_path)
	print("Saved Visual QA shot: ", full_path)
