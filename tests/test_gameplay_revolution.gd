class_name TestGameplayRevolution
extends RefCounted

## Automatisierte Verifikation fuer die Gameplay-Revolution & neue Spieleroberflaeche:
## - GoalSystem (dynamische Spielziele, 10-Schritt-Einstieg, Fortschrittsprozent)
## - ToolSystem (5 Kernwerkzeuge + 2 freischaltbare Plaetze, typabhaengige Reaktionen, Nullsummen-Erhaltung)
## - Neue Referenz-UI (TopBar-Navigation, GoalTracker, WorldOverlay-Radialmenue & Plaketten,
##   FocusPanel-Pills/Interaktionen/Beobachtung, ToolBar, ActivityBar, StatusStrip)


static func run(t: TestRunner) -> void:
	print("[Suite] Gameplay Revolution: Goals, Tools, Manifestation Reactions & Zero-Sum Actions")

	var defs := DefinitionRepository.new()
	defs.load_from_file()
	var loc := LocalizationService.new()
	loc.load_from_csv()
	loc.set_locale("de")

	var eng := SimulationEngine.new(defs)
	eng.initialize_default_universe(20261208)

	# 1. Initialzustand: Ziel 1 ("Die Resonanz erforschen"), 2 Startwerkzeuge frei, 5 gesperrt
	var g0 := GoalSystem.get_active_goal(eng.state)
	t.assert_eq(String(g0.get("id", "")), "goal_explore_resonance", "Fresh universe starts with Goal 1 (goal_explore_resonance)")
	t.assert_eq(int(g0.get("done_count", -1)), 0, "Goal 1 starts with 0 completed steps")
	t.assert_true(ToolSystem.is_tool_unlocked(eng.state, "scanner"), "Resonance Scanner is unlocked at start")
	t.assert_true(ToolSystem.is_tool_unlocked(eng.state, "impulse"), "Energy Impulse is unlocked at start")
	t.assert_true(not ToolSystem.is_tool_unlocked(eng.state, "link_generator"), "Link Generator starts locked until first scan")
	t.assert_true(not ToolSystem.is_tool_unlocked(eng.state, "sector_probe"), "Sector Probe slot 6 starts locked")
	t.assert_true(not ToolSystem.is_tool_unlocked(eng.state, "creation_catalyst"), "Creation Catalyst slot 7 starts locked")
	var start_prog := GoalSystem.compute_progress_percent(eng.state)

	# 2. Werkzeug 1: Resonanzscanner deckt Eigenschaften auf, erfuellt Schritt 1 & schaltet Verbindungsgenerator frei
	var scan_res := eng.apply_scanner_tool("manif_resonance_node_001")
	t.assert_true(bool(scan_res.get("ok", false)), "Resonance Scanner executes cleanly")
	t.assert_true(GoalSystem.evaluate_step_done(eng.state, "g1_scan"), "Scanning crystalline manifestation completes Goal 1 Step 1")
	t.assert_true(ToolSystem.is_tool_unlocked(eng.state, "link_generator"), "Scanning unlocks Link Generator tool")

	# 3. Werkzeug 2: Energieimpuls loest typabhaengige Reaktion & kausale Folge aus -> schliesst Ziel 1 ab!
	var imp_res := eng.apply_impulse_tool("manif_resonance_node_001")
	t.assert_true(bool(imp_res.get("ok", false)), "Energy Impulse tool executes cleanly")
	t.assert_eq(String(imp_res.get("reaction_key", "")), "IMPULSE_REACT_CRYSTAL", "Crystalline node emits crystalline-specific reaction")
	eng.step_ticks(8)
	t.assert_true(GoalSystem.evaluate_step_done(eng.state, "g1_impulse"), "Energy Impulse completes Goal 1 Step 2")
	t.assert_true(GoalSystem.evaluate_step_done(eng.state, "g1_observe_reaction"), "Observing causal reaction completes Goal 1 Step 3")
	t.assert_true(ToolSystem.is_tool_unlocked(eng.state, "stabilizer"), "Impulse unlocks Stabilizer tool")
	t.assert_true(ToolSystem.is_tool_unlocked(eng.state, "manipulator"), "Resonance exploration unlocks Manipulator tool")
	var g_next := GoalSystem.get_active_goal(eng.state)
	t.assert_eq(String(g_next.get("id", "")), "goal_cosmic_connections", "Completing Goal 1 automatically advances to Goal 2")

	# 4. Direkte Aktion "Energie zufuehren" wahrt strikte Nullsummen-Energieerhaltung!
	var energy_before := eng.state.get_total_energy_potential()
	var feed_res := eng.apply_feed_energy_action("manif_harmonic_echo_002", 14.0)
	t.assert_true(bool(feed_res.get("ok", false)), "Feed Energy channels energy from partner cleanly")
	var energy_after := eng.state.get_total_energy_potential()
	t.assert_near(energy_after, energy_before, 1e-5, "Feed Energy strictly conserves total universe energy (zero-sum)")

	# 5. Werkzeug 3: Verbindungsgenerator loest & knuepft reale Resonanzverbindungen
	var dis_res := eng.apply_link_generator_tool("manif_resonance_node_001", "manif_harmonic_echo_002", true)
	t.assert_true(bool(dis_res.get("ok", false)) and String(dis_res.get("mode", "")) == "dissolved", "Link Generator can dissolve existing link")
	t.assert_eq(eng.state.relationships.size(), 0, "Dissolving removes relationship from UniverseState")
	var link_res := eng.apply_link_generator_tool("manif_resonance_node_001", "manif_harmonic_echo_002", false)
	t.assert_true(bool(link_res.get("ok", false)) and String(link_res.get("mode", "")) == "created", "Link Generator creates new real resonance link")
	t.assert_eq(eng.state.relationships.size(), 1, "Created link is active in UniverseState")

	# 6. Werkzeug 4 & 5: Stabilisator & Manipulator + unterschiedliche Reaktionen pro Manifestationstyp
	eng.state.get_instance("manif_resonance_node_001").stability = 0.50
	var stab_res := eng.apply_stabilizer_tool("manif_resonance_node_001")
	t.assert_true(bool(stab_res.get("ok", false)), "Stabilizer tool executes cleanly")
	t.assert_true(eng.state.get_instance("manif_resonance_node_001").stability > 0.62, "Stabilizer noticeably raises stability")

	var mod_res := eng.apply_manipulator_tool("manif_resonance_node_001", "modulate")
	t.assert_true(bool(mod_res.get("ok", false)), "Manipulator modulates manifestation structure cleanly")

	# Sektor-Sonde erschließt neue Phaenomenfamilien & prueft typabhaengige Impulsreaktionen
	var s1 := eng.expand_universe_sector()
	var s2 := eng.expand_universe_sector()
	var s3 := eng.expand_universe_sector()
	t.assert_true(bool(s1.get("ok", false)) and bool(s2.get("ok", false)) and bool(s3.get("ok", false)), "All 3 outer sectors expand cleanly")
	var imp_matter := eng.apply_impulse_tool(String(s1["instance_id"]))
	var imp_stellar := eng.apply_impulse_tool(String(s2["instance_id"]))
	var imp_void := eng.apply_impulse_tool(String(s3["instance_id"]))
	t.assert_eq(String(imp_matter.get("reaction_key", "")), "IMPULSE_REACT_MATTER", "Matter Nucleus has distinct impulse reaction")
	t.assert_eq(String(imp_stellar.get("reaction_key", "")), "IMPULSE_REACT_STELLAR", "Stellar Ember has distinct impulse reaction")
	t.assert_eq(String(imp_void.get("reaction_key", "")), "IMPULSE_REACT_VOID", "Void Anomaly has distinct impulse reaction")

	# Kontextaktionen passen sich Zustand & Typ an (bei instabiler Leere-Anomalie wird Stabilisieren statt Modulieren angeboten)
	var void_ctx := ToolSystem.get_context_actions(eng.state, String(s3["instance_id"]), defs)
	var has_stabilize_ctx := false
	for a in void_ctx:
		if String(a["id"]) == "stabilize":
			has_stabilize_ctx = true
	t.assert_true(has_stabilize_ctx, "Radial context actions adapt dynamically to Void Anomaly state (offers Stabilize)")

	var end_prog := GoalSystem.compute_progress_percent(eng.state)
	t.assert_true(end_prog > start_prog, "Composite progress percentage rises meaningfully through real gameplay (%d%% -> %d%%)" % [start_prog, end_prog])


static func run_ui_revolution_tests(t: TestRunner, main_node: EchoesMain) -> void:
	print("[Suite] Gameplay Revolution UI: TopNav, GoalTracker, Radial Menu, ToolBar & FocusPanel")

	main_node.localization.set_locale("de")
	main_node.engine.initialize_default_universe(20261208)
	main_node.hud.sync_from_engine()

	# 1. Zielanzeige oben links zeigt echtes Startziel ("Die Resonanz erforschen")
	t.assert_true(main_node.hud.goal_tracker.visible, "Top-left GoalTrackerPanel is visible")
	t.assert_eq(
		main_node.hud.goal_tracker.get_displayed_goal_title(),
		main_node.localization.tr_key("GOAL_1_TITLE"),
		"GoalTracker displays localized active Goal 1 title"
	)

	# 2. Hauptnavigation wechselt zwischen allen 4 Bereichen + Hilfe (keine Platzhalter!)
	main_node.hud.top_bar._on_nav_clicked("discoveries")
	t.assert_true(main_node.hud.nav_views.visible and main_node.hud.nav_views.get_current_view() == "discoveries", "TopBar opens functional Discoveries view")
	main_node.hud.top_bar._on_nav_clicked("archive")
	t.assert_true(main_node.hud.nav_views.visible and main_node.hud.nav_views.get_current_view() == "archive", "TopBar opens functional Archive view")
	main_node.hud.top_bar._on_nav_clicked("goals")
	t.assert_true(main_node.hud.nav_views.visible and main_node.hud.nav_views.get_current_view() == "goals", "TopBar opens functional Goals view")
	main_node.hud.top_bar.help_toggle_requested.emit()
	t.assert_true(main_node.hud.nav_views.visible and main_node.hud.nav_views.get_current_view() == "help", "Help icon opens functional Help view")
	main_node.hud.top_bar._on_nav_clicked("journey")
	t.assert_true(not main_node.hud.nav_views.visible, "Cosmic Journey returns cleanly to 3D world view")

	# 3. Manifestation auswaehlen -> Radial-Kontextmenue mit 5 Direktaktionen & FocusPanel-Pills/Interaktionen
	main_node._select_instance("manif_resonance_node_001", true)
	t.assert_eq(main_node.hud.world_overlay.get_radial_action_ids().size(), 5, "Selected manifestation populates 5 radial context actions")
	t.assert_true(main_node.hud.focus_panel._pills_row.get_child_count() >= 3, "FocusPanel shows qualitative trait pill badges")
	t.assert_true(main_node.hud.focus_panel._interactions_box.get_child_count() >= 4, "FocusPanel shows direct interaction buttons")
	t.assert_eq(main_node.hud.focus_panel._obs_banners.size(), 3, "FocusPanel shows 3-stage Observation evolution strip")

	# 4. Direkte Radialaktion "scan" & "impulse" aktualisieren echtes Spielziel & schalten Werkzeuge frei
	main_node._on_direct_action_triggered("scan", "manif_resonance_node_001")
	t.assert_true(main_node.hud.tool_bar.is_tool_unlocked("link_generator"), "Scanning via radial menu unlocks Link Generator on ToolBar")
	main_node._on_direct_action_triggered("impulse", "manif_resonance_node_001")
	main_node.engine.step_ticks(10)
	main_node.hud.sync_from_engine()
	t.assert_true(main_node.hud.tool_bar.is_tool_unlocked("stabilizer"), "Impulse via radial menu unlocks Stabilizer on ToolBar")
	t.assert_eq(
		main_node.hud.goal_tracker.get_displayed_goal_title(),
		main_node.localization.tr_key("GOAL_2_TITLE"),
		"GoalTracker automatically advances to Goal 2 after completing Goal 1 steps"
	)

	# 5. ToolBar: Gesperrtes Werkzeug (Slot 7) gibt klare Freischalt-Erklaerung statt stiller Inaktivitaet
	main_node.hud.tool_bar._on_slot_pressed("creation_catalyst")
	t.assert_true(main_node.hud._toast_panel.visible, "Clicking locked tool slot shows clear unlock explanation toast")

	# 6. Untere StatusStrip Zeitsteuerung & Fortschritt
	main_node.hud.status_strip.pause_toggle_requested.emit()
	t.assert_true(main_node.engine.state.is_paused, "Bottom-left pause button toggles real simulation pause")
	main_node.hud.status_strip.pause_toggle_requested.emit()
	t.assert_true(not main_node.engine.state.is_paused, "Bottom-left pause button resumes simulation")
	t.assert_true(main_node.hud.status_strip._progress_bar.value > 0.0, "Bottom-right progress bar reflects real gameplay progress")
