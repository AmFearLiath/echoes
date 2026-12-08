extends SceneTree

## Starter fuer die interne visuelle Testumgebung (DevVisualShowcase).
## Aufruf: Godot_v4.7.2-stable_win64.exe --path F:\Echoes -s res://tools/run_visual_showcase.gd

var _started: bool = false


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		var showcase := DevVisualShowcase.new()
		root.add_child(showcase)
	return false
