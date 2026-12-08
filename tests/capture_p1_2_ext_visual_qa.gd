extends SceneTree

## Grafische Qualitaetssicherung & reale Vulkan-Forward+-Performance-Messung fuer
## ECHOES P1.2 Extension (Cosmic Energy Fields, Volumetric Filaments & Dynamic Impulse Propagation).
## Erzeugt alle 10 geforderten Visual-QA-Screenshots sowie reale Framezeit-Benchmarks (2/10/50/200).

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
		if _frame == 1:
			_out_dir = OS.get_environment("TEMP")
			var packed := load("res://scenes/main.tscn") as PackedScene
			_main_node = packed.instantiate()
			root.add_child(_main_node)
			_main_node.engine.initialize_default_universe(20261208)
			_main_node.engine.set_onboarding_dismissed(true)
			_main_node.engine.step_ticks(35)
			_main_node._clear_selection()
			_main_node.hud.sync_from_engine()
			# Shot 1: Einzelne Manifestation mit vollstaendig sichtbarem volumetrischem Energiefeld
			_main_node.world_view.camera_rig.focus_on_position(Vector3(0.0, 0.0, 0.0), 7.4)
			_main_node.world_view.update_all_lods()
		elif _frame == 12:
			_save_shot("echoes_p1_2_ext_01_single_energy_field.png")
			# Shot 9: Nahaufnahme der Filament- & Nebelstrukturen
			_main_node.world_view.camera_rig.focus_on_position(Vector3(0.5, 0.1, 0.0), 4.2)
		elif _frame == 22:
			_save_shot("echoes_p1_2_ext_09_filament_nebula_closeup.png")
			# Shot 2 & 8: Zwei unterschiedliche Manifestationstypen + aktiver gerichteter Energiefluss
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.45, -1.2), 11.2)
			_main_node.world_view._energy_flow_visual.set_layers_visible(true, true)
		elif _frame == 34:
			_save_shot("echoes_p1_2_ext_02_two_types_compare.png")
			# Aktiver Energiefluss hervorgehoben (fokussiert auf Bruecke & beide Partner)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.45, -1.2), 8.2)
		elif _frame == 44:
			_save_shot("echoes_p1_2_ext_08_active_energy_flow.png")
			# Shot 7: Reine Resonanzwechselwirkung im energetischen Gleichgewicht (Fluss-Schicht automatisch aus!)
			var n1 = _main_node.engine.state.get_instance("manif_resonance_node_001")
			var n2 = _main_node.engine.state.get_instance("manif_harmonic_echo_002")
			n2.energy_potential = n1.energy_potential
			_main_node.engine.step_ticks(2)
			_main_node.world_view.sync_from_state(_main_node.engine)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.45, -1.2), 9.4)
		elif _frame == 54:
			_save_shot("echoes_p1_2_ext_07_resonance_interaction.png")
			# Energiegefaelle wiederherstellen & dynamischen kosmischen Impuls ausloesen!
			_main_node.engine.state.get_instance("manif_resonance_node_001").energy_potential = 122.0
			_main_node.engine.state.get_instance("manif_harmonic_echo_002").energy_potential = 74.0
			_main_node.engine.step_ticks(2)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.0, 0.45, -1.1), 11.4)
			_main_node._on_frequency_tune_requested("manif_resonance_node_001", 0.625)
			# Impuls gezielt auf frische Ausbruchsphase (~0.28s) vorspulen
			_main_node.world_view._impulse_renderer._process(0.28)
		elif _frame == 57:
			_save_shot("echoes_p1_2_ext_04_impulse_fresh.png")
			# Impuls gezielt auf mittlere Ausbreitungsphase (+0.52s) vorspulen
			_main_node.world_view._impulse_renderer._process(0.52)
		elif _frame == 60:
			_save_shot("echoes_p1_2_ext_05_impulse_propagating.png")
			# Impuls bis zur kausalen Ankunft & Zielreaktion am Partner (+0.62s) vorspulen
			_main_node.world_view._impulse_renderer._process(0.62)
		elif _frame == 63:
			_save_shot("echoes_p1_2_ext_06_impulse_interaction.png")
			# Shot 10: Fernansicht des gesamten Systems (LOD aktiv)
			_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.45, -1.2), 29.5)
			_main_node.world_view.update_all_lods()
		elif _frame == 75:
			_save_shot("echoes_p1_2_ext_10_far_overview.png")
			# Hauptszene nur ausblenden & Audio sauber stoppen (vermeidet Godot-4.7-Vulkan/WASAPI-Teardown-Race im selben SceneTree)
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
	elif _phase == 1:
		# Shot 3: Alle 7 offiziellen Phaenomenfamilien mit ihren typabhaengigen Energiefeldern!
		if _frame == 2:
			_showcase = DevVisualShowcase.new()
			root.add_child(_showcase)
			_showcase.set_ui_visible(false)
			_showcase.world_view.camera_rig.camera.make_current()
			_showcase.world_view.camera_rig.focus_on_position(Vector3(0.0, 0.1, 0.0), 22.8)
			_showcase.world_view.camera_rig._target_yaw = 0.0
			_showcase.world_view.camera_rig._target_pitch = -0.20
			_showcase.set_lod(0)
		elif _frame == 16:
			_save_shot("echoes_p1_2_ext_03_multi_fields_7_families.png")
			_showcase.queue_free()
			_showcase = null
			_phase = 2
			_frame = 0
			_bench_idx = 0
	elif _phase == 2:
		if _frame == 4:
			_spawn_bench_world(_bench_counts[_bench_idx])
			_bench_frames = 0
			_bench_start_usec = 0
		elif _frame == 8:
			_bench_start_usec = Time.get_ticks_usec()
			_bench_frames = 0
		elif _frame > 8:
			_bench_frames += 1
			if _bench_frames >= 25:
				var elapsed_ms := float(Time.get_ticks_usec() - _bench_start_usec) / 1000.0
				var avg_ms := elapsed_ms / float(_bench_frames)
				var fps := 1000.0 / maxf(0.001, avg_ms)
				var diag := _bench_world.get_visual_diagnostics()
				print(
					"  [VulkanPerfExt] %3d manifestations | %.2f ms/frame (%.1f FPS) | motes=%d | filaments=%d | lod=%s"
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
		var pos := Vector3(float(i % cols - cols / 2) * 4.6, float((i % 3) - 1) * 1.4, float(i / cols - cols / 2) * 4.6)
		var inst := ManifestationInstance.create_from_definition("bext_%03d" % i, d, pos, float(i) * 0.25)
		eng.state.add_instance(inst)
		if i > 0 and i % 4 == 0:
			eng.state.add_relationship("berel_%03d" % i, "bext_%03d" % (i - 1), "bext_%03d" % i, "REL_TYPE_HARMONIC_COUPLING", 0.78, 0.85, 0.8, "active")
	eng.step_ticks(3)
	_bench_world.rebuild_from_state(eng)
	_bench_world.camera_rig.focus_on_position(Vector3.ZERO, 12.0 + float(cols) * 2.4)
	_bench_world.update_all_lods()


func _save_shot(filename: String) -> void:
	var img := root.get_texture().get_image()
	var full_path := _out_dir.path_join(filename)
	img.save_png(full_path)
	print("Saved P1.2 Ext QA shot: ", full_path)
