extends SceneTree

## Visuelle & funktionale Live-Abnahme fuer ECHOES P1.1 (Vulkan Forward+).
## Spielt den vollstaendigen 6-Phasen-Erlebnisablauf durch und erzeugt 8 Screenshots:
## 1. Erster Spielstart (Einstieg & episches Diorama)
## 2. Ausgewählte Manifestation (verstaendliche Spieleransicht ohne Debug-Daten)
## 3. Untersuchung einer Resonanzbeziehung & Energiefluss
## 4. Geoeffnete Frequenzabstimmung (Erwartungsvorschau & Klangbild)
## 5. Sichtbare Reaktion des Universums (3D-Doppelwelle & kausales Ergebnisbanner)
## 6. Erkenntnis-Uebersicht (freigeschaltete Erkenntnisse & Ausloeser)
## 7. Semantische Ereignishistorie nach dem Eingriff
## 8. Erklaerungskarte eines kuenftigen Activity-Bereichs

var _frame: int = 0
var _main_node: Node = null
var _out_dir: String = ""


func _process(_delta: float) -> bool:
	_frame += 1
	if _frame == 1:
		_out_dir = OS.get_environment("TEMP")
		var packed := load("res://scenes/main.tscn") as PackedScene
		_main_node = packed.instantiate()
		root.add_child(_main_node)
		# Deterministischer frischer Start (ohne bestehende lokale User-DB zu ueberschreiben)
		_main_node.engine.initialize_default_universe(20261208)
		_main_node.engine.step_ticks(30) # 3.0 s -> lebendige Schwingung & aktiver Energiefluss
		_main_node._clear_selection()
		_main_node.world_view.camera_rig.focus_on_position(Vector3(2.0, 0.35, -1.1), 11.4)
		_main_node.hud.sync_from_engine()
	elif _frame == 10:
		_save_shot("echoes_p1_1_shot1_first_start.png")
		# Phase 2: Manifestation auswaehlen
		_main_node._select_instance("manif_resonance_node_001", true)
		_main_node.world_view.camera_rig.focus_on_position(Vector3(1.5, 0.25, -0.8), 9.6)
	elif _frame == 18:
		_save_shot("echoes_p1_1_shot2_selected_manifestation.png")
		# Phase 3: Untersuchen & Beziehungen-Tab oeffnen
		_main_node._on_investigate_requested("manif_resonance_node_001")
		_main_node.hud.focus_panel.set_inspection_expanded(false)
		_main_node.hud.focus_panel._set_tab("relationships")
	elif _frame == 26:
		_save_shot("echoes_p1_1_shot3_relationship_energy.png")
		# Phase 4: Frequenzabstimmung oeffnen und harmonische Vorschau zeigen
		_main_node.hud.focus_panel._set_tab("properties")
		_main_node.hud.focus_panel.set_influence_open(true)
		var echo_freq: float = _main_node.engine.state.get_instance("manif_harmonic_echo_002").frequency_hz
		_main_node.hud.focus_panel._inf_slider.value = echo_freq
		_main_node.hud.focus_panel._update_influence_preview()
	elif _frame == 34:
		_save_shot("echoes_p1_1_shot4_frequency_tuning.png")
		# Phase 5: Impuls anwenden -> 3D-Doppel-Impulswelle + kausale Reaktion + Erkenntnis
		_main_node.world_view.camera_rig.focus_on_position(Vector3(0.2, 0.1, -0.2), 7.2)
		_main_node.hud.focus_panel._on_influence_apply_pressed()
		_main_node.hud.focus_panel.set_influence_open(false)
		_main_node.hud.focus_panel._set_tab("relationships")
	elif _frame == 41:
		_save_shot("echoes_p1_1_shot5_universe_reaction.png")
		# Phase 6: Erkenntnis-Uebersicht oeffnen
		_main_node.world_view.camera_rig.focus_on_position(Vector3(2.0, 0.35, -1.1), 11.0)
		_main_node.hud.set_insights_panel_visible(true)
	elif _frame == 49:
		_save_shot("echoes_p1_1_shot6_insights_overview.png")
		# Phase 7: Semantische Ereignishistorie nach dem Eingriff
		_main_node.hud.set_insights_panel_visible(false)
		_main_node.engine.step_ticks(20)
		_main_node.hud.focus_panel._set_tab("history")
	elif _frame == 57:
		_save_shot("echoes_p1_1_shot7_history_after_impulse.png")
		# Phase 8: Kuenftigen Activity-Bereich ("Experimentieren") anklicken -> Erklaerungskarte
		_main_node.hud._on_activity_selected("experiment")
	elif _frame == 64:
		_save_shot("echoes_p1_1_shot8_locked_activity_info.png")
		if _main_node != null:
			_main_node.queue_free()
		quit(0)
		return true
	return false


func _save_shot(filename: String) -> void:
	var img := root.get_texture().get_image()
	var full_path := _out_dir.path_join(filename)
	img.save_png(full_path)
	print("Saved screenshot: ", full_path)
