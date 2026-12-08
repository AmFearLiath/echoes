# ECHOES – Technischer Implementierungsplan P1.3
## From Simulation to Game

**Basis:** Commit `ba91066` (P1.2 Extension, `349/349` Tests, Vulkan Forward+ `80+ FPS` bei 200 Manifestationen)  
**Ziel:** Aufbau einer zusammenhängenden, langfristig tragfähigen Spielerfahrung (Vertical Slice) unter voller Wahrung der Simulationstrennung, Energieerhaltung und P1.2-Visual-Identität.

---

## 1. Modulare Systemarchitektur (neu & erweitert)

```mermaid
flowchart TB
    subgraph Sim["Simulation Core (Single Source of Truth)"]
        SE["SimulationEngine"]
        US["UniverseState (Schema v4)"]
        RS["ResonanceSystem"]
        EFS["EnergyFlowSystem"]
        ARP["AutonomousResonanceProcess"]
        IS["InsightSystem (12 Erkenntnisse, 5 Stufen)"]
    end

    subgraph Gameplay["Gameplay Systems (src/gameplay/)"]
        AP["ActivityProgressionSystem (7 Bereiche)"]
        EX["ExperimentSystem (Vorher/Nachher)"]
        EC["EventChronicleSystem (Filter, Kausalitaet, Lesezeichen)"]
        RQ["ResearchQuestionSystem (Offene Fragen)"]
        TJ["TutorialJourneySystem (Intro, 6 Schritte, Hilfen)"]
    end

    subgraph Persistence["Persistence & Settings"]
        SQL["SqlitePersistenceService (Multi-Slot)"]
        MIG["SchemaMigrations (v0->v1->v2->v3->v4)"]
        SET["UserSettingsService (echoes_settings.cfg)"]
    end

    subgraph Presentation["Presentation (Read-Only / Input-Only)"]
        WV["WorldView + CosmicEnergyFields + ImpulseRenderer"]
        HUD["HudController + FocusPanel + ActivityWorkspace + Modals"]
        AUD["CosmicSoundscape (Typ-Stimmen + Cues)"]
    end

    SE --> US
    SE --> RS
    SE --> EFS
    SE --> ARP
    SE --> IS
    SE --> Gameplay
    Persistence --> US
    Presentation --> SE
```

---

## 2. Arbeitspakete & Dateizuordnung

1. **P1.3.1–P1.3.4 Kern-Gameplay & Progression:**
   - `data/definitions/manifestation_definitions.json`: +3 kanonische Phänomen-Definitionen (`manifestation_matter_nucleus`, `manifestation_stellar_ember`, `manifestation_void_anomaly`) für *Erweitern* & *Gestalten* (Startzustand bleibt unverändert bei 2 Manifestationen für 100 % P0–P1.2-Regressionstreue).
   - `src/simulation/universe_state.gd`: Schema `v4` (`experiments`, `research_questions`, `unlocked_activities`, `marked_instances`, `expanded_sectors`, `intro_completed`, `slot_label`, erweiterte History- & Insight-Metadaten).
   - `src/simulation/insight_system.gd`: 12 Erkenntnisse über 7 Kategorien mit 5 Wissensstufen (`unknown / observed / investigated / understood / experimentally_confirmed`).
   - `src/gameplay/activity_progression_system.gd`: Organische Freischaltung & Beschreibungen aller 7 Aktivitätsbereiche + 6-Phasen-Spielerreise.
   - `src/gameplay/experiment_system.gd`: Kontrollierte Hypothesen-Experimente auf Basis realer Simulationsticks & Vorher-/Nachher-Snapshots.
   - `src/gameplay/event_chronicle_system.gd`: Kausal verknüpfte, filterbare Chronik inkl. Autonom/Spieler-Trennung & Lesezeichen.
   - `src/gameplay/research_question_system.gd`: Dynamische, optionale Forschungsfragen aus dem realen Universumszustand.
   - `src/gameplay/tutorial_journey_system.gd`: Atmosphärische Einführung, 6-Schritte-Live-Tutorial & kontextbezogene Hilfen.
   - `src/simulation/simulation_engine.gd`: Klare, streng kontrollierte Schnittstellen für `start_experiment()`, `shape_resonance_alignment()`, `shape_condense_manifestation()` (exakte Nullsummen-Energieerhaltung!), `stabilize_manifestation()`, `expand_universe_sector()`, `toggle_instance_marked()`, `toggle_event_bookmarked()`.
2. **P1.3.5 Persistenz (v4), Multi-Slot-Spielstände, Einstellungen & Audio:**
   - `src/persistence/schema_migrations.gd` & `sqlite_persistence_service.gd` & `save_validator.gd`: Transaktionale Migration `v3 → v4`, neue Tabellen `experiments` & `research_questions`, `list_saved_universes()`, `delete_universe()`.
   - `src/core/user_settings_service.gd`: Persistente Einstellungen (Audio/Musik/SFX, Grafik/LOD/Partikeldichte/Bloom, Kamera-Sensitivität & -Tempo, Sim-Geschwindigkeit, Sprache, Hilfen, Barrierefreiheit).
   - `src/audio/cosmic_soundscape.gd`: Typ-spezifische Klangfärbungen, dezente Experiment-/Erkenntnis-/Freischalt-/Stabilisierungs-Cues & echte Lautstärkeregler.
   - `data/localization/translations.csv`: Vollständige DE & EN Lokalisierung aller neuen Schlüssel (0 fehlende Schlüssel).
3. **P1.3.5–P1.3.6 UI-Integration, Vertical Slice & QA:**
   - `src/ui/activity_workspace_panel.gd`: Kompakter, nicht-blockierender Arbeitsbereich für *Beobachten*, *Experimentieren*, *Gestalten*, *Erhalten* & *Erweitern*.
   - `src/ui/save_slots_panel.gd` & `src/ui/settings_panel.gd`: Kompakte Overlays für Spielstandverwaltung (Fortsetzen, Neu starten, Speichern, Laden, Löschen) & Einstellungen.
   - `src/ui/hud_controller.gd`, `top_bar.gd`, `activity_bar.gd`, `left_tool_rail.gd`, `focus_panel.gd`, `status_strip.gd`: Atmosphärisches Intro-Overlay, schrittweises Aufdecken von Eigenschaften, erweiterte filterbare Chronik mit Kamerasprung, Erkenntnis-/Forschungsjournal mit Spielerreise-Anzeige.
   - `tests/test_p1_3_gameplay.gd` & `tests/capture_p1_3_visual_qa.gd`: Umfassende Regressionstests + 15-Screenshot-Live-Vulkan-QA + GPU-Performance-Benchmarks (`2 / 10 / 50 / 200`).
