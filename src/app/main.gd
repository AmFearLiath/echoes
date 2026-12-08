class_name EchoesMain
extends Node

## Zentrale Einstiegsszene (Composition Root) fuer den ECHOES P0 Vertical Slice.
## Verbindet SimulationEngine, Persistence, WorldView und HudController sauber getrennt.

const DEFAULT_UNIVERSE_ID := "univ_echoes_p0_001"

var localization: LocalizationService
var definitions: DefinitionRepository
var engine: SimulationEngine
var persistence: SqlitePersistenceService

var world_view: WorldView
var hud: HudController
var soundscape: CosmicSoundscape

var _selected_id: String = ""
var _focused_id: String = ""
var _ui_refresh_accum: float = 0.0


func _ready() -> void:
	localization = LocalizationService.new()
	var loc_res := localization.load_from_csv()
	if not loc_res.ok:
		push_error("ECHOES: Failed to load localization: %s" % "; ".join(loc_res.errors))
	localization.locale_changed.connect(_on_locale_changed)

	definitions = DefinitionRepository.new()
	var def_res := definitions.load_from_file()
	if not def_res.ok:
		push_error("ECHOES: Failed to load JSON definitions: %s" % "; ".join(def_res.errors))

	engine = SimulationEngine.new(definitions)
	persistence = SqlitePersistenceService.new()

	var startup_toast := ""
	if persistence.has_saved_universe(DEFAULT_UNIVERSE_ID):
		var load_res := persistence.load_universe(DEFAULT_UNIVERSE_ID, definitions)
		if load_res.ok:
			engine.load_universe_state(load_res.state)
			startup_toast = localization.tr_key("TOAST_LOAD_OK")
		else:
			# Keine stillschweigende Ueberschreibung beschaedigter Speicherstaende.
			engine.initialize_default_universe()
			startup_toast = localization.tr_key("TOAST_LOAD_FAIL", ["; ".join(load_res.errors)])
	else:
		engine.initialize_default_universe()

	world_view = WorldView.new()
	world_view.name = "WorldView"
	add_child(world_view)

	hud = HudController.new()
	hud.name = "HudController"
	add_child(hud)
	hud.setup(localization, engine)

	soundscape = CosmicSoundscape.new()
	soundscape.name = "CosmicSoundscape"
	add_child(soundscape)
	soundscape.sync_from_state(engine.state)

	_connect_signals()

	world_view.rebuild_from_state(engine)
	world_view.camera_rig.apply_perspective_preset(engine.state.active_perspective)

	if engine.state.selected_instance_id != "" and engine.state.instances.has(engine.state.selected_instance_id):
		_select_instance(engine.state.selected_instance_id, true)

	hud.sync_from_engine()
	if startup_toast != "":
		hud.show_toast(startup_toast, 3.5)


func _connect_signals() -> void:
	engine.tick_completed.connect(_on_sim_tick_completed)
	engine.state_reloaded.connect(_on_state_reloaded)
	engine.instance_analyzed.connect(_on_instance_analyzed)
	engine.player_intervention_applied.connect(_on_player_intervention_applied)
	engine.insight_unlocked.connect(_on_insight_unlocked)
	engine.onboarding_changed.connect(func() -> void: hud.sync_from_engine())
	engine.pause_changed.connect(func(p: bool) -> void:
		if world_view != null:
			world_view.set_paused_visuals(p)
		if soundscape != null:
			soundscape.set_paused(p)
		hud.sync_from_engine()
	)
	engine.time_scale_changed.connect(func(_s: float) -> void: hud.sync_from_engine())
	engine.perspective_changed.connect(_on_perspective_changed)

	world_view.instance_selected.connect(func(id: String) -> void: _select_instance(id, true))
	world_view.instance_focus_requested.connect(_on_focus_requested)
	world_view.empty_space_clicked.connect(_on_empty_space_clicked)
	world_view.camera_distance_changed.connect(func(d: float) -> void: hud.update_camera_scale(d))

	hud.perspective_requested.connect(func(p: String) -> void: engine.set_active_perspective(p))
	hud.pause_toggle_requested.connect(func() -> void: engine.toggle_paused())
	hud.time_scale_requested.connect(func(s: float) -> void: engine.set_time_scale(s))
	hud.save_requested.connect(_on_save_requested)
	hud.load_requested.connect(_on_load_requested)
	hud.overlays_toggled.connect(func(e: bool) -> void: world_view.set_relationships_visible(e))
	hud.audio_toggled.connect(func(e: bool) -> void:
		if soundscape != null:
			soundscape.set_audio_enabled(e)
	)
	hud.investigate_requested.connect(_on_investigate_requested)
	hud.frequency_tune_requested.connect(_on_frequency_tune_requested)
	hud.focus_target_requested.connect(_on_focus_requested)
	hud.relationships_tab_opened.connect(_on_relationships_tab_opened)
	hud.focus_panel_closed.connect(_on_focus_panel_closed)
	hud.onboarding_dismiss_requested.connect(func() -> void: engine.set_onboarding_dismissed(true))
	hud.language_toggled.connect(func() -> void: localization.toggle_locale())


func _process(delta: float) -> void:
	world_view.set_pointer_over_ui(hud.is_pointer_over_ui())

	engine.advance_realtime(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k: InputEventKey = event
		if not k.pressed or k.echo:
			return
		if k.keycode == KEY_SPACE:
			engine.toggle_paused()
		elif k.keycode == KEY_ESCAPE:
			if hud.focus_panel.visible:
				hud.focus_panel.close_panel()
				_focused_id = ""
			else:
				_clear_selection()
		elif k.keycode == KEY_S and k.ctrl_pressed:
			_on_save_requested()
		elif k.keycode == KEY_L and k.ctrl_pressed:
			_on_load_requested()


func _select_instance(instance_id: String, open_panel: bool) -> void:
	_selected_id = instance_id
	_focused_id = instance_id if open_panel else ""
	engine.set_selected_instance_id(instance_id)
	world_view.set_selection_and_focus(_selected_id, _focused_id)
	hud.hide_activity_info()
	if open_panel:
		hud.focus_panel.show_instance(instance_id)
	hud.sync_from_engine()


func _on_focus_requested(instance_id: String) -> void:
	_select_instance(instance_id, true)
	world_view.focus_camera_on_instance(instance_id)


func _on_focus_panel_closed() -> void:
	# Schliessen des Panels behaelt die Auswahl bei (PLAYER_INTERFACE_CONCEPT.md 21.2).
	_focused_id = ""
	world_view.set_selection_and_focus(_selected_id, _focused_id)


func _on_empty_space_clicked() -> void:
	if hud.focus_panel.is_pinned():
		return
	_clear_selection()


func _clear_selection() -> void:
	_selected_id = ""
	_focused_id = ""
	engine.set_selected_instance_id("")
	world_view.set_selection_and_focus("", "")
	hud.focus_panel.close_panel()


func _on_sim_tick_completed(_sim_time: float, _tick_count: int) -> void:
	if world_view != null:
		world_view.sync_from_state(engine)
	if soundscape != null:
		soundscape.sync_from_state(engine.state)
	if hud != null:
		hud.sync_from_engine()


func _on_state_reloaded() -> void:
	if world_view != null:
		world_view.rebuild_from_state(engine)
		world_view.camera_rig.apply_perspective_preset(engine.state.active_perspective)
	if hud != null:
		if engine.state.selected_instance_id != "" and engine.state.instances.has(engine.state.selected_instance_id):
			_select_instance(engine.state.selected_instance_id, true)
		else:
			_clear_selection()
		hud.sync_from_engine()


func _on_investigate_requested(instance_id: String) -> void:
	var changed := engine.investigate_instance(instance_id)
	if changed:
		hud.show_toast(localization.tr_key("TOAST_INVESTIGATED"))
	hud.sync_from_engine()


func _on_instance_analyzed(_instance_id: String) -> void:
	hud.sync_from_engine()


func _on_frequency_tune_requested(instance_id: String, target_frequency_hz: float) -> void:
	var res := engine.tune_manifestation_frequency(instance_id, target_frequency_hz)
	if res.ok:
		var partner_id := String(res.get("partner_id", ""))
		var before_s := float(res.get("before_strength", -1.0))
		var after_s := float(res.get("after_strength", -1.0))
		var is_harmonic := (after_s >= before_s) if (before_s >= 0.0 and after_s >= 0.0) else (float(res.get("after_harmony", 0.7)) >= 0.65)
		var delta_freq := float(res.get("event", {}).get("payload", {}).get("delta_frequency", 0.0))
		var partner_ids: Array[String] = []
		if partner_id != "":
			partner_ids.append(partner_id)
		if world_view != null:
			world_view.trigger_intervention_feedback(instance_id, delta_freq, partner_ids, is_harmonic)
		if soundscape != null:
			soundscape.trigger_impulse_sound(float(res.new_frequency), is_harmonic)
		var outcome_text := UniverseInterpreter.describe_intervention_outcome(res, engine.state, definitions, localization)
		if outcome_text != "":
			hud.focus_panel.show_intervention_outcome(outcome_text)
			if Array(res.get("unlocked_insights", [])).is_empty():
				hud.show_toast(outcome_text, 3.8)
		else:
			var hz_str := localization.format_decimal(float(res.new_frequency), 3)
			hud.show_toast(localization.tr_key("TOAST_FREQ_TUNED", [hz_str]))


func _on_relationships_tab_opened(instance_id: String) -> void:
	engine.notify_relationship_examined(instance_id)
	hud.sync_from_engine()


func _on_insight_unlocked(insight_entry: Dictionary) -> void:
	var ins_id := String(insight_entry.get("insight_id", ""))
	var def_entry := InsightSystem.get_definition(ins_id)
	if not def_entry.is_empty():
		var title := localization.tr_key(String(def_entry["title_key"]))
		hud.show_toast(localization.tr_key("INSIGHTS_TOAST_NEW", [title]), 4.4, true)
	if soundscape != null:
		soundscape.trigger_insight_chime()
	hud.sync_from_engine()


func _on_player_intervention_applied(_instance_id: String, _event_entry: Dictionary) -> void:
	if world_view != null:
		world_view.sync_from_state(engine)
	if soundscape != null:
		soundscape.sync_from_state(engine.state)
	if hud != null:
		hud.sync_from_engine()


func _on_perspective_changed(perspective: String) -> void:
	world_view.camera_rig.apply_perspective_preset(perspective)
	var key := "TOAST_MODE_LIVING" if perspective == "living_universe" else "TOAST_MODE_DIORAMA"
	hud.show_toast(localization.tr_key(key), 2.0)
	hud.sync_from_engine()


func _on_save_requested() -> void:
	if not SqlitePersistenceService.is_sqlite_available():
		hud.show_toast(localization.tr_key("TOAST_SQLITE_MISSING"), 5.0)
		return
	var res := persistence.save_universe(engine.state, definitions)
	if res.ok:
		hud.show_toast(localization.tr_key("TOAST_SAVE_OK"))
	else:
		hud.show_toast(localization.tr_key("TOAST_SAVE_FAIL", ["; ".join(res.errors)]), 4.0)


func _on_load_requested() -> void:
	if not SqlitePersistenceService.is_sqlite_available():
		hud.show_toast(localization.tr_key("TOAST_SQLITE_MISSING"), 5.0)
		return
	if not persistence.has_saved_universe(engine.state.universe_id):
		hud.show_toast(localization.tr_key("TOAST_LOAD_EMPTY"))
		return
	var res := persistence.load_universe(engine.state.universe_id, definitions)
	if res.ok:
		engine.load_universe_state(res.state)
		hud.show_toast(localization.tr_key("TOAST_LOAD_OK"))
	else:
		# Bestehender Zustand im Speicher bleibt bei Ladefehler unveraendert erhalten.
		hud.show_toast(localization.tr_key("TOAST_LOAD_FAIL", ["; ".join(res.errors)]), 4.5)


func _on_locale_changed(_new_locale: String) -> void:
	hud.refresh_all_texts()
	hud.show_toast(localization.tr_key("TOAST_LANG_SWITCHED"), 2.0)
