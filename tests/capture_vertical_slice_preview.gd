extends SceneTree

## Visuelle & funktionale Live-Abnahme des P1 Vertical Slice (Vulkan Forward+).
## Erzeugt aktuelle Screenshots der kosmischen 3D-Shader, gerichteten Energiefluesse,
## des Beeinflussen-Frequenzreglers, des 3D-Ripple-Feedbacks und des Verlaufs.

var _frame: int = 0
var _main_node: Node = null


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		var packed := load("res://scenes/main.tscn") as PackedScene
		_main_node = packed.instantiate()
		root.add_child(_main_node)
		# Frischer deterministischer Abnahmelauf (ohne bestehende lokale User-DB zu ueberschreiben)
		_main_node.engine.initialize_default_universe(20261206)
		_main_node._select_instance("manif_resonance_node_001", true)
		_main_node.engine.step_ticks(35) # 3.5 s autonome Entwicklung & aktiver Energiefluss
		# Weitwinkel-Ansicht auf beide Manifestationen + gerichteten Energiefluss
		_main_node.world_view.camera_rig.focus_on_position(Vector3(2.1, 0.35, -1.2), 11.2)
		_main_node.hud.focus_panel.set_influence_open(true)
		_main_node.hud.focus_panel._inf_slider.value = 0.625
		_main_node.hud.focus_panel._update_influence_preview()
	elif _frame == 12:
		var img1 := root.get_texture().get_image()
		var out1 := OS.get_environment("TEMP").path_join("echoes_p1_verified_diorama_influence.png")
		img1.save_png(out1)
		print("Saved P1 diorama + influence preview: ", out1)

		# Frequenzanpassung ausloesen -> 3D-Frequenzwelle + kausale Staerkung + Verlaufseintrag
		_main_node.world_view.camera_rig.focus_on_position(Vector3(0.0, 0.0, 0.0), 6.2)
		_main_node.hud.focus_panel._on_influence_apply_pressed()
		_main_node.hud.focus_panel.set_influence_open(false)
		_main_node.hud.focus_panel._set_tab("relationships")
	elif _frame == 20:
		var img2 := root.get_texture().get_image()
		var out2 := OS.get_environment("TEMP").path_join("echoes_p1_verified_ripple_relationships.png")
		img2.save_png(out2)
		print("Saved P1 ripple + relationships preview: ", out2)

		_main_node.engine.step_ticks(25)
		_main_node._on_investigate_requested("manif_resonance_node_001")
		_main_node.hud.focus_panel.set_inspection_expanded(false)
		_main_node.hud.focus_panel._set_tab("history")
	elif _frame == 26:
		var img3 := root.get_texture().get_image()
		var out3 := OS.get_environment("TEMP").path_join("echoes_p1_verified_history.png")
		img3.save_png(out3)
		print("Saved P1 history preview: ", out3)
		if _main_node != null:
			_main_node.queue_free()
		quit(0)
		return true
	return false
