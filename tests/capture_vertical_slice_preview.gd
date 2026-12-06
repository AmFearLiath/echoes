extends SceneTree

## Visuelle Pruefung des laufenden P0 Vertical Slice (erstellt Screenshot fuer UI-Referenzabgleich).

var _frame: int = 0
var _main_node: Node = null


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		var packed := load("res://scenes/main.tscn") as PackedScene
		_main_node = packed.instantiate()
		root.add_child(_main_node)
		_main_node.engine.step_ticks(25)
		_main_node._select_instance("manif_resonance_node_001", true)
	elif _frame == 8:
		var img := root.get_texture().get_image()
		var out_path := OS.get_environment("TEMP").path_join("echoes_p0_live_preview.png")
		img.save_png(out_path)
		print("Saved live preview to: ", out_path)
		if _main_node != null:
			_main_node.queue_free()
		quit(0)
		return true
	return false
