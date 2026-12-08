class_name EchoesMain
extends Node

## Zentrale Einstiegsszene (Composition Root) fuer ECHOES (P0 -> P1 -> P1.3).
## Verbindet SimulationEngine, Persistence (Multi-Slot), UserSettingsService,
## WorldView, CosmicSoundscape und HudController sauber getrennt.

const DEFAULT_UNIVERSE_ID := "univ_echoes_p0_001"

var localization: LocalizationService
var definitions: DefinitionRepository
var settings: UserSettingsService
var engine: SimulationEngine
var persistence: SqlitePersistenceService

var world_view: WorldView
var hud: HudController
var soundscape: CosmicSoundscape

var _selected_id: String = ""
var _focused_id: String = ""


func _ready() -> void:
	settings = UserSettingsService.new()
	settings.load_settings()

	localization = LocalizationService.new()
	var loc_res := localization.load_from_csv()
	if not loc_res.ok:
		push_error("ECHOES: Failed to load localization: %s" % "; ".join(loc_res.errors))
	localization.set_locale(String(settings.get_value("locale")))
	localization.locale_changed.connect(_on_locale_changed)

	definitions = DefinitionRepository.new()
	var def_res := definitions.load_from_file()
	if not def_res.ok:
		push_error("ECHOES: Failed to load JSON definitions: %s" % "; ".join(def_res.errors))

	engine = SimulationEngine.new(definitions)
	persistence = SqlitePersistenceService.new()

	var startup_toast := ""
	var loaded_existing := false
	if persistence.has_saved_universe(DEFAULT_UNIVERSE_ID):
		var load_res := persistence.load_universe(DEFAULT_UNIVERSE_ID, definitions)
		if load_res.ok:
			engine.load_universe_state(load_res.state)
			startup_toast = localization.tr_key("TOAST_LOAD_OK")
			loaded_existing = true
		else:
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
	hud.setup(localization, engine, settings)
	hud.world_overlay.bind_world_view(world_view)

	soundscape = CosmicSoundscape.new()
	soundscape.name = "CosmicSoundscape"
	add_child(soundscape)
	soundscape.sync_from_state(engine.state)

	_connect_signals()
	_apply_user_settings(settings.data)

	world_view.rebuild_from_state(engine)
	world_view.camera_rig.apply_perspective_preset(engine.state.active_perspective)

	if engine.state.selected_instance_id != "" and engine.state.instances.has(engine.state.selected_instance_id):
		_select_instance(engine.state.selected_instance_id, true)

	hud.sync_from_engine()
	if startup_toast != "":
		hud.show_toast(startup_toast, 3.5)
	elif not loaded_existing and DisplayServer.get_name() != "headless" and TutorialJourneySystem.should_play_intro(engine.state):
		hud.start_intro_sequence()


func _connect_signals() -> void:
	settings.settings_changed.connect(_apply_user_settings)

	engine.tick_completed.connect(_on_sim_tick_completed)
	engine.state_reloaded.connect(_on_state_reloaded)
	engine.instance_analyzed.connect(_on_instance_analyzed)
	engine.player_intervention_applied.connect(_on_player_intervention_applied)
	engine.insight_unlocked.connect(_on_insight_unlocked)
	engine.activity_unlocked.connect(_on_activity_unlocked)
	engine.experiment_completed.connect(_on_experiment_completed)
	engine.sector_expanded.connect(_on_sector_expanded)
	engine.manifestation_stabilized.connect(_on_manifestation_stabilized)
	engine.manifestation_shaped.connect(_on_manifestation_shaped)
	engine.goal_completed.connect(_on_goal_completed)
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

	world_view.instance_selected.connect(_on_world_instance_clicked)
	world_view.instance_focus_requested.connect(_on_focus_requested)
	world_view.empty_space_clicked.connect(_on_empty_space_clicked)
	world_view.camera_distance_changed.connect(func(d: float) -> void: hud.update_camera_scale(d))

	hud.tool_selected.connect(_on_tool_selected)
	hud.context_action_triggered.connect(_on_direct_action_triggered)
	hud.direct_interaction_requested.connect(_on_direct_action_triggered)
	hud.relationship_badge_clicked.connect(_on_relationship_badge_clicked)

	hud.perspective_requested.connect(func(p: String) -> void: engine.set_active_perspective(p))
	hud.pause_toggle_requested.connect(func() -> void: engine.toggle_paused())
	hud.time_scale_requested.connect(func(s: float) -> void: engine.set_time_scale(s))
	hud.save_requested.connect(_on_save_requested)
	hud.load_requested.connect(_on_load_requested)
	hud.save_slots_opened.connect(_refresh_save_slots_ui)
	hud.save_new_slot_requested.connect(_on_save_new_slot_requested)
	hud.new_universe_requested.connect(_on_new_universe_requested)
	hud.load_slot_requested.connect(_on_load_slot_requested)
	hud.delete_slot_requested.connect(_on_delete_slot_requested)
	hud.overlays_toggled.connect(func(e: bool) -> void: world_view.set_relationships_visible(e))
	hud.audio_toggled.connect(func(e: bool) -> void: settings.set_value("audio_enabled", e, true))
	hud.investigate_requested.connect(_on_investigate_requested)
	hud.frequency_tune_requested.connect(_on_frequency_tune_requested)
	hud.focus_target_requested.connect(_on_focus_requested)
	hud.relationships_tab_opened.connect(_on_relationships_tab_opened)
	hud.focus_panel_closed.connect(_on_focus_panel_closed)
	hud.onboarding_dismiss_requested.connect(func() -> void: engine.set_onboarding_dismissed(true))
	hud.intro_finished.connect(func() -> void: engine.mark_intro_completed())
	hud.language_toggled.connect(func() -> void:
		var next_loc := "en" if localization.get_locale() == "de" else "de"
		settings.set_value("locale", next_loc, true)
	)
	hud.toggle_mark_requested.connect(func(id: String) -> void:
		engine.toggle_instance_marked(id)
		hud.sync_from_engine()
	)
	hud.toggle_event_bookmark_requested.connect(func(ev_id: String) -> void:
		engine.toggle_event_bookmarked(ev_id)
	)
	hud.experiment_requested.connect(_on_experiment_requested)
	hud.shape_align_requested.connect(_on_shape_align_requested)
	hud.shape_condense_requested.connect(_on_shape_condense_requested)
	hud.stabilize_requested.connect(_on_stabilize_requested)
	hud.expand_sector_requested.connect(_on_expand_sector_requested)


func _apply_user_settings(cfg: Dictionary) -> void:
	var target_loc := String(cfg.get("locale", "de"))
	if localization.get_locale() != target_loc:
		localization.set_locale(target_loc)
	if soundscape != null:
		soundscape.apply_volume_settings(
			bool(cfg.get("audio_enabled", true)),
			float(cfg.get("master_volume", 0.85)),
			float(cfg.get("music_volume", 0.80)),
			float(cfg.get("sfx_volume", 0.85))
		)
	if world_view != null:
		world_view.apply_graphics_settings(
			String(cfg.get("graphics_quality", "high")),
			bool(cfg.get("bloom_enabled", true)),
			float(cfg.get("particle_density", 1.0))
		)
		if world_view.camera_rig != null:
			world_view.camera_rig.apply_settings(
				float(cfg.get("camera_sensitivity", 1.0)),
				float(cfg.get("camera_speed", 1.0))
			)
	if hud != null:
		hud.apply_ui_settings(
			bool(cfg.get("hints_enabled", true)),
			bool(cfg.get("large_text", false)),
			bool(cfg.get("audio_enabled", true))
		)


func _process(delta: float) -> void:
	world_view.set_pointer_over_ui(hud.is_pointer_over_ui())
	engine.advance_realtime(delta)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k: InputEventKey = event
		if not k.pressed or k.echo:
			return
		if k.keycode == KEY_SPACE:
			if hud.is_intro_active():
				hud.finish_intro_sequence()
			else:
				engine.toggle_paused()
		elif k.keycode == KEY_ESCAPE:
			if hud.world_overlay.get_linking_source() != "":
				hud.world_overlay.set_linking_source("")
			elif hud.is_intro_active():
				hud.finish_intro_sequence()
			elif hud.nav_views.visible:
				hud.nav_views.close_view()
			elif hud.save_slots_panel.visible:
				hud.save_slots_panel.visible = false
			elif hud.settings_panel.visible:
				hud.settings_panel.visible = false
			elif hud.activity_workspace.visible:
				hud.activity_workspace.close_workspace()
			elif hud.focus_panel.visible:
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
	hud.world_overlay.set_selected_instance(_selected_id)
	hud.hide_activity_info()
	if open_panel:
		hud.focus_panel.show_instance(instance_id)
	if soundscape != null and engine.state.instances.has(instance_id):
		var inst := engine.state.get_instance(instance_id)
		var def_d := definitions.get_definition(inst.definition_id)
		soundscape.set_focused_profile(VisualProfileRegistry.resolve_profile_id(def_d))
	hud.sync_from_engine()


func _on_world_instance_clicked(instance_id: String) -> void:
	# 1. Wenn Verbindungsmodus aktiv ist, knuepfe sofort die Resonanzverbindung zum Ziel!
	var link_src := hud.world_overlay.get_linking_source()
	if link_src != "":
		hud.world_overlay.set_linking_source("")
		if link_src != instance_id:
			_execute_link_generator(link_src, instance_id)
			return
	# 2. Wenn bereits ausgewaehlt, wende das ausgeruestete Werkzeug direkt an (reaktionsschnelles Spielgefuehl)
	if _selected_id == instance_id:
		var equipped := hud.tool_bar.get_active_tool()
		if equipped == "link_generator":
			_begin_linking_mode(instance_id)
			return
		elif equipped in ["scanner", "impulse", "stabilizer", "manipulator"]:
			_apply_equipped_tool(equipped, instance_id)
			return
	_select_instance(instance_id, true)


func _on_tool_selected(tool_id: String) -> void:
	hud.world_overlay.set_linking_source("")
	if tool_id == "sector_probe":
		_on_expand_sector_requested()
		return
	if tool_id == "creation_catalyst":
		var donor := _selected_id if _selected_id != "" else (engine.state.get_sorted_instance_ids()[0] if not engine.state.instances.is_empty() else "")
		if donor != "":
			_on_shape_condense_requested(donor)
		return
	if _selected_id != "" and engine.state.instances.has(_selected_id):
		if tool_id == "link_generator":
			_begin_linking_mode(_selected_id)
		else:
			var spec := ToolSystem.get_tool_spec(tool_id)
			hud.show_toast(localization.tr_key("TOOL_EQUIPPED_HINT", [localization.tr_key(String(spec.get("name_key", "")))]), 2.4)
	else:
		var spec := ToolSystem.get_tool_spec(tool_id)
		hud.show_toast(localization.tr_key("TOOL_EQUIPPED_HINT", [localization.tr_key(String(spec.get("name_key", "")))]), 2.6)


func _on_direct_action_triggered(action_id: String, instance_id: String) -> void:
	if instance_id == "" or not engine.state.instances.has(instance_id):
		return
	hud.world_overlay.set_linking_source("")
	match action_id:
		"investigate":
			_on_investigate_requested(instance_id)
			hud.focus_panel.set_inspection_expanded(true)
			if world_view != null:
				world_view.trigger_tool_visual_feedback("scanner", instance_id)
		"scan":
			_apply_equipped_tool("scanner", instance_id)
		"impulse":
			_apply_equipped_tool("impulse", instance_id)
		"connect":
			if engine.state.instances.size() == 2:
				# Bei exakt 2 Manifestationen direkt mit dem Partner verbinden/staerken
				var partner := ""
				for id in engine.state.get_sorted_instance_ids():
					if id != instance_id:
						partner = id
						break
				if partner != "":
					_execute_link_generator(instance_id, partner)
			else:
				_begin_linking_mode(instance_id)
		"feed_energy":
			var res := engine.apply_feed_energy_action(instance_id)
			if bool(res.get("ok", false)):
				var donor_id := String(res.get("donor_id", ""))
				if world_view != null:
					world_view.sync_from_state(engine)
					world_view.trigger_tool_visual_feedback("feed_energy", instance_id, donor_id, true)
				if soundscape != null:
					soundscape.trigger_impulse_sound(0.76, true)
				var donor_n := UniverseInterpreter.get_instance_display_name(engine.state, definitions, localization, donor_id)
				var tgt_n := UniverseInterpreter.get_instance_display_name(engine.state, definitions, localization, instance_id)
				var msg := localization.tr_key("TOAST_ENERGY_FED", [donor_n, tgt_n])
				hud.focus_panel.show_intervention_outcome(msg)
				hud.show_toast(msg, 3.4)
				hud.sync_from_engine()
			else:
				hud.show_toast(localization.tr_key("TOAST_NO_ENERGY_PARTNER"), 2.8)
		"stabilize":
			_apply_equipped_tool("stabilizer", instance_id)
		"modulate":
			_apply_equipped_tool("manipulator", instance_id)
		_:
			pass


func _apply_equipped_tool(tool_id: String, instance_id: String) -> void:
	match tool_id:
		"scanner":
			var res := engine.apply_scanner_tool(instance_id)
			if bool(res.get("ok", false)):
				if world_view != null:
					world_view.sync_from_state(engine)
					world_view.trigger_tool_visual_feedback("scanner", instance_id)
				if soundscape != null:
					soundscape.trigger_insight_chime()
				hud.show_toast(localization.tr_key("TOAST_SCAN_DONE"), 3.0)
				hud.sync_from_engine()
		"impulse":
			var res := engine.apply_impulse_tool(instance_id)
			if bool(res.get("ok", false)):
				var partner_id := String(res.get("partner_id", ""))
				if world_view != null:
					world_view.sync_from_state(engine)
					world_view.trigger_tool_visual_feedback("impulse", instance_id, partner_id, true)
				if soundscape != null:
					soundscape.trigger_impulse_sound(float(res.get("new_frequency", 0.72)), true)
				var react_txt := localization.tr_key(String(res.get("reaction_key", "IMPULSE_REACT_CRYSTAL")))
				hud.focus_panel.show_intervention_outcome(react_txt)
				hud.show_toast(react_txt, 3.6)
				hud.sync_from_engine()
		"stabilizer":
			var res := engine.apply_stabilizer_tool(instance_id)
			if bool(res.get("ok", false)):
				var pid := String(res.get("partner_id", ""))
				if world_view != null:
					world_view.sync_from_state(engine)
					world_view.trigger_tool_visual_feedback("stabilizer", instance_id, pid, true)
				if soundscape != null:
					soundscape.trigger_stabilize_cue()
				hud.focus_panel.show_intervention_outcome(localization.tr_key("TOAST_STABILIZED"))
				hud.show_toast(localization.tr_key("TOAST_STABILIZED"), 3.2)
				hud.sync_from_engine()
		"manipulator":
			var res := engine.apply_manipulator_tool(instance_id, "modulate")
			if bool(res.get("ok", false)):
				var pid := String(res.get("partner_id", ""))
				if world_view != null:
					world_view.sync_from_state(engine)
					world_view.trigger_tool_visual_feedback("manipulator", instance_id, pid, true)
				if soundscape != null:
					soundscape.trigger_impulse_sound(float(res.get("new_frequency", 0.75)), true)
				var inst_n := UniverseInterpreter.get_instance_display_name(engine.state, definitions, localization, instance_id)
				var msg := localization.tr_key("TOAST_MODULATED", [inst_n])
				hud.focus_panel.show_intervention_outcome(msg)
				hud.show_toast(msg, 3.2)
				hud.sync_from_engine()


func _begin_linking_mode(source_id: String) -> void:
	hud.world_overlay.set_linking_source(source_id)
	hud.show_toast(localization.tr_key("TOOL_LINK_PROMPT"), 3.8)


func _execute_link_generator(source_id: String, target_id: String) -> void:
	var res := engine.apply_link_generator_tool(source_id, target_id)
	if bool(res.get("ok", false)):
		if world_view != null:
			world_view.sync_from_state(engine)
			world_view.trigger_tool_visual_feedback("link_generator", source_id, target_id, true)
		if soundscape != null:
			soundscape.trigger_activity_unlock_cue()
		var n_a := UniverseInterpreter.get_instance_display_name(engine.state, definitions, localization, source_id)
		var n_b := UniverseInterpreter.get_instance_display_name(engine.state, definitions, localization, target_id)
		var key := "TOAST_LINK_CREATED" if String(res.get("mode", "")) == "created" else "TOAST_LINK_STRENGTHENED"
		var msg := localization.tr_key(key, [n_a, n_b])
		hud.focus_panel.show_intervention_outcome(msg)
		hud.show_toast(msg, 3.6, true)
		hud.sync_from_engine()


func _on_relationship_badge_clicked(source_id: String, _target_id: String) -> void:
	if source_id != "" and engine.state.instances.has(source_id):
		_select_instance(source_id, true)
		hud.focus_panel._set_tab("relationships")


func _on_goal_completed(goal_id: String) -> void:
	var title_key := "GOAL_1_TITLE"
	for g in GoalSystem.GOALS:
		if String(g["id"]) == goal_id:
			title_key = String(g["title_key"])
			break
	hud.show_toast(localization.tr_key("TOAST_GOAL_DONE", [localization.tr_key(title_key)]), 4.4, true)
	if soundscape != null:
		soundscape.trigger_activity_unlock_cue()
	hud.sync_from_engine()


func _on_focus_requested(instance_id: String) -> void:
	_select_instance(instance_id, true)
	world_view.focus_camera_on_instance(instance_id)


func _on_focus_panel_closed() -> void:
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
	hud.world_overlay.set_selected_instance("")
	hud.world_overlay.set_linking_source("")
	hud.focus_panel.close_panel()
	if soundscape != null:
		soundscape.set_focused_profile("")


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
		_emit_impulse_feedback_for_tune(instance_id, res)
		var outcome_text := UniverseInterpreter.describe_intervention_outcome(res, engine.state, definitions, localization)
		if outcome_text != "":
			hud.focus_panel.show_intervention_outcome(outcome_text)
			if Array(res.get("unlocked_insights", [])).is_empty():
				hud.show_toast(outcome_text, 3.8)
		else:
			var hz_str := localization.format_decimal(float(res.new_frequency), 3)
			hud.show_toast(localization.tr_key("TOAST_FREQ_TUNED", [hz_str]))


func _emit_impulse_feedback_for_tune(instance_id: String, res: Dictionary) -> void:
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
		soundscape.trigger_impulse_sound(float(res.get("new_frequency", 0.7)), is_harmonic)


func _on_experiment_requested(subject_id: String, partner_id: String, hypothesis_id: String, target_freq: float) -> void:
	var res := engine.start_experiment(subject_id, partner_id, hypothesis_id, target_freq)
	if res.ok:
		var tune_res: Dictionary = res.get("tune_result", {})
		_emit_impulse_feedback_for_tune(subject_id, tune_res)
		hud.show_toast(localization.tr_key("TOAST_EXPERIMENT_STARTED"), 3.2)
		hud.sync_from_engine()


func _on_experiment_completed(exp_rec: Dictionary) -> void:
	var outcome := String(exp_rec.get("outcome", "surprising"))
	var out_label := localization.tr_key("EXP_OUTCOME_%s" % outcome.to_upper())
	hud.show_toast(localization.tr_key("TOAST_EXPERIMENT_DONE", [out_label]), 4.0, outcome == "confirmed")
	if soundscape != null:
		soundscape.trigger_experiment_cue(outcome)
	hud.sync_from_engine()


func _on_shape_align_requested(source_id: String, target_id: String) -> void:
	var res := engine.shape_resonance_alignment(source_id, target_id)
	if res.ok:
		if world_view != null:
			world_view.sync_from_state(engine)
			world_view.trigger_intervention_feedback(source_id, 0.14, [target_id], true)
		if soundscape != null:
			soundscape.trigger_impulse_sound(float(res.get("new_frequency", 0.7)), true)
		hud.show_toast(localization.tr_key("TOAST_SHAPED_ALIGN"), 3.4, true)
		hud.sync_from_engine()


func _on_shape_condense_requested(donor_id: String) -> void:
	var res := engine.shape_condense_manifestation(donor_id)
	if res.ok:
		if world_view != null:
			world_view.sync_from_state(engine)
			var new_id := String(res.get("instance_id", ""))
			world_view.trigger_intervention_feedback(donor_id, 0.22, [new_id], true)
			world_view.focus_camera_on_instance(new_id)
		if soundscape != null:
			soundscape.trigger_expansion_cue()
		hud.show_toast(localization.tr_key("TOAST_SHAPED_CONDENSE"), 3.6, true)
		hud.sync_from_engine()


func _on_stabilize_requested(instance_id: String) -> void:
	var res := engine.stabilize_manifestation(instance_id)
	if res.ok:
		var partner_ids: Array[String] = []
		var pid := String(res.get("partner_id", ""))
		if pid != "":
			partner_ids.append(pid)
		if world_view != null:
			world_view.sync_from_state(engine)
			world_view.trigger_intervention_feedback(instance_id, 0.10, partner_ids, true)
		if soundscape != null:
			soundscape.trigger_stabilize_cue()
		hud.show_toast(localization.tr_key("TOAST_STABILIZED"), 3.4)
		hud.sync_from_engine()


func _on_expand_sector_requested() -> void:
	var res := engine.expand_universe_sector()
	if res.ok:
		var new_id := String(res.get("instance_id", ""))
		if world_view != null:
			world_view.sync_from_state(engine)
			world_view.focus_camera_on_instance(new_id)
		if soundscape != null:
			soundscape.trigger_expansion_cue()
		var disp := UniverseInterpreter.get_instance_display_name(engine.state, definitions, localization, new_id)
		hud.show_toast(localization.tr_key("TOAST_SECTOR_EXPANDED", [disp]), 4.2, true)
		hud.sync_from_engine()


func _on_sector_expanded(_new_id: String, _def_id: String) -> void:
	if world_view != null:
		world_view.sync_from_state(engine)
	hud.sync_from_engine()


func _on_manifestation_stabilized(_instance_id: String) -> void:
	hud.sync_from_engine()


func _on_manifestation_shaped(_instance_id: String, _mode: String) -> void:
	if world_view != null:
		world_view.sync_from_state(engine)
	hud.sync_from_engine()


func _on_activity_unlocked(activity_id: String) -> void:
	var spec := ActivityProgressionSystem.get_spec(activity_id)
	if not spec.is_empty():
		var act_label := localization.tr_key(String(spec["key"]))
		hud.show_toast(localization.tr_key("TOAST_ACTIVITY_UNLOCKED", [act_label]), 4.2, true)
	if soundscape != null:
		soundscape.trigger_activity_unlock_cue()
	hud.sync_from_engine()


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


func _refresh_save_slots_ui() -> void:
	if persistence != null and hud != null:
		hud.save_slots_panel.populate_slots(persistence.list_saved_universes(), engine.state.universe_id)


func _on_save_requested() -> void:
	if not SqlitePersistenceService.is_sqlite_available():
		hud.show_toast(localization.tr_key("TOAST_SQLITE_MISSING"), 5.0)
		return
	var res := persistence.save_universe(engine.state, definitions)
	if res.ok:
		hud.show_toast(localization.tr_key("TOAST_SAVE_OK"))
		if hud.save_slots_panel.visible:
			_refresh_save_slots_ui()
	else:
		hud.show_toast(localization.tr_key("TOAST_SAVE_FAIL", ["; ".join(res.errors)]), 4.0)


func _on_save_new_slot_requested() -> void:
	if not SqlitePersistenceService.is_sqlite_available():
		hud.show_toast(localization.tr_key("TOAST_SQLITE_MISSING"), 5.0)
		return
	var stamp := Time.get_ticks_msec() % 100000
	var new_uid := "univ_slot_%05d" % stamp
	engine.state.universe_id = new_uid
	engine.state.slot_label = "Universum #%05d" % stamp
	_on_save_requested()


func _on_new_universe_requested() -> void:
	var new_seed := int(Time.get_unix_time_from_system()) % 999999 + 1000
	engine.initialize_default_universe(new_seed, DEFAULT_UNIVERSE_ID, "")
	hud.save_slots_panel.visible = false
	hud.show_toast(localization.tr_key("SAVES_NEW_STARTED"), 3.0)
	if DisplayServer.get_name() != "headless":
		hud.start_intro_sequence()


func _on_load_requested() -> void:
	_on_load_slot_requested(engine.state.universe_id)


func _on_load_slot_requested(universe_id: String) -> void:
	if not SqlitePersistenceService.is_sqlite_available():
		hud.show_toast(localization.tr_key("TOAST_SQLITE_MISSING"), 5.0)
		return
	if not persistence.has_saved_universe(universe_id):
		hud.show_toast(localization.tr_key("TOAST_LOAD_EMPTY"))
		return
	var res := persistence.load_universe(universe_id, definitions)
	if res.ok:
		engine.load_universe_state(res.state)
		hud.save_slots_panel.visible = false
		hud.show_toast(localization.tr_key("TOAST_LOAD_OK"))
	else:
		hud.show_toast(localization.tr_key("TOAST_LOAD_FAIL", ["; ".join(res.errors)]), 4.5)


func _on_delete_slot_requested(universe_id: String) -> void:
	var res := persistence.delete_universe(universe_id)
	if res.ok:
		hud.show_toast(localization.tr_key("SAVES_DELETED"), 2.6)
		_refresh_save_slots_ui()


func _on_locale_changed(_new_locale: String) -> void:
	if hud != null:
		hud.refresh_all_texts()
		hud.show_toast(localization.tr_key("TOAST_LANG_SWITCHED"), 2.0)
