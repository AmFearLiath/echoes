extends SceneTree

## Visuelle & funktionale Live-Abnahme des finalen P0 Vertical Slice (Vulkan Forward+).
## Erzeugt aktuelle Screenshots der Eigenschaften- (mit Live-Trends) und Verlaufsansicht.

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
		_main_node.engine.step_ticks(45) # 4.5 s autonome Entwicklung & Kopplung
	elif _frame == 6:
		var img1 := root.get_texture().get_image()
		var out1 := OS.get_environment("TEMP").path_join("echoes_p0_verified_properties.png")
		img1.save_png(out1)
		print("Saved properties preview: ", out1)
		# Jetzt Verlauf-Tab pruefen (inkl. Zustandsuebergaenge & Resonanzverschiebungen)
		_main_node.engine.step_ticks(45) # 9.0 s gesamt -> mehrere Ereignisse
		_main_node._on_investigate_requested("manif_resonance_node_001")
		_main_node.hud.focus_panel.set_inspection_expanded(false)
		_main_node.hud.focus_panel._set_tab("history")
	elif _frame == 12:
		var img2 := root.get_texture().get_image()
		var out2 := OS.get_environment("TEMP").path_join("echoes_p0_verified_history.png")
		img2.save_png(out2)
		print("Saved history preview: ", out2)
		if _main_node != null:
			_main_node.queue_free()
		quit(0)
		return true
	return false
