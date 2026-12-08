# ECHOES – P1 Technische Architektur, Implementierung & Abnahmebericht

**Dokument:** Technische Architektur- und Abnahmedokumentation für Phase P1  
**Version:** 1.0  
**Stand:** 08.12.2026  
**Status:** P1 implementiert, automatisiert getestet (200/200 Tests) und visuell (Vulkan Forward+) überprüft  
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` (Forward+ / Vulkan)  
**Persistenz:** SQLite via `2shady4u/godot-sqlite` v4.9 (Schema `v2`, abwärtskompatibel ab `v0` / `v1`)

---

## 1. Statusübersicht nach Reifegrad

| Bereich | Implementiert | Automatisiert getestet | Visuell / manuell überprüft | Noch offen |
|---|---|---|---|---|
| Eigenständiges `ResonanceSystem` (Entstehung, Verstärkung, Abschwächung, Auflösung, 2:1-Oktave) | Ja | Ja (`TestResonanceSystem`, `TestWalkthroughRegressions`) | Ja (Live-Beziehungen & 3D-Brücke) | Mehrschichtige Feldresonanzen (P2+) |
| Eigenständiges `EnergyFlowSystem` (Nullsummen-Erhaltung, Flussrichtung, Umkehr, Unterbrechung) | Ja | Ja (`TestEnergyFlowSystem`, `TestWalkthroughRegressions`) | Ja (3D-Energiepulse & FocusPanel-Flusszeile) | Energie-Dissipation in offene Felder (P2+) |
| Spielerinteraktion **Beeinflussen** (kontrollierte Frequenzanpassung) | Ja | Ja (`TestPlayerInfluence`, `TestResonanceAndUiSync`) | Ja (Frequenz-Drawer, Klangbild, 3D-Impulswelle, Verlauf) | Weitere Einfluss-Werkzeuge (P2+) |
| Walkthrough-Test-Harness & Regressionstests (Walkthrough 1 & 2) | Ja | Ja (`WalkthroughHarness`, `TestWalkthroughRegressions`) | n/a (Headless-Regression) | Walkthroughs 3–7 (Materie, Netzwerke, Fragmentierung, Verschmelzung) |
| Kosmische 3D-Visualisierung (Plasma-Shader, Korona, Nebel-Skybox, Energiefluss-Brücken, Impulswellen) | Ja | Ja (Szenenstart & Synchronisation) | Ja (3 Vulkan Forward+ Live-Aufnahmen geprüft) | Weitere Phänomentypen & Audio-Feedback |
| SQLite-Persistenz Schema `v2` & Migration `v0 → v1 → v2` | Ja | Ja (`TestPersistenceSqlite`, `TestPlayerInfluence`) | Ja (Restart-Wiederherstellung) | Multi-Slot-Auswahldialog |
| Performance-Skalierung (`2 / 50 / 200` Instanzen × `200` Ticks) | Ja | Ja (`TestPerformanceBaseline`, alle `< 500 ms`) | n/a | Skalierung `> 1000` Instanzen / LOD-Simulation |

---

## 2. Modulare Simulationsarchitektur (P1)

Die P0-Simulationsschleife wurde ohne Bruch bestehender Schnittstellen in drei klar getrennte, zyklenfreie Fachsysteme zerlegt, die von `SimulationEngine.step_ticks()` pro festem Zeitschritt (`dt = 0,1 s`) deterministisch nacheinander ausgeführt werden:

```
SimulationEngine.step_ticks()
  ├─ 1. ResonanceSystem.step(state, dt)
  │     └─ Bewertet Harmonie (Direkt + 2:1-Oktave), Phasenlage & Distanz,
  │        verwaltet Beziehungs-Lebenszyklus (emerging/active/resonating/weakening/dissolved),
  │        entdeckt neue Beziehungen über 3D-Spatial-Grid (O(N), max. 3 Kopplungen/Instanz)
  │        und akkumuliert gegenseitige Kopplungsimpulse (ohne Energiebuchung).
  ├─ 2. EnergyFlowSystem.step(state, dt)
  │     └─ Berechnet gerichtete Energieflüsse entlang aktiver Resonanzbeziehungen
  │        (Hoch → Tief), moduliert die Übertragungskapazität über Stärke/Harmonie/Phase,
  │        skaliert ausgehende Flüsse pro Quelle proportional (strikte Nullsummen-Erhaltung,
  │        kein Bestand < 0) und protokolliert Start, Umkehr und Unterbrechung.
  └─ 3. AutonomousResonanceProcess.step(state, definitions, dt)
        └─ Führt deterministische Eigenschwingung unter Berücksichtigung von
           `frequency_offset`, Kopplungsimpulsen und Energieverfügbarkeit fort
           und protokolliert Zustandsübergänge sowie Resonanzverschiebungen.
```

### Zentrale Architekturregeln (eingehalten)
- **Keine zirkulären Abhängigkeiten:** `ResonanceSystem`, `EnergyFlowSystem` und `AutonomousResonanceProcess` operieren ausschließlich auf `UniverseState` und `ManifestationInstance`; es gibt keinerlei Verweis auf `Node3D`, Materialien, Kamera oder UI.
- **Kausale Trennung:** Resonanz öffnet und moduliert Energieflüsse, erzeugt jedoch keine Energie aus dem Nichts. Alle Änderungen an Energiepotenzialen erfolgen über exakt bilanzierte Übertragungen im `EnergyFlowSystem`.
- **Zero-Allocation-Hotpath:** Flüchtige Per-Tick-Kopplungsfelder auf `ManifestationInstance` (`tick_coupling_*`, `tick_pre_energy`), In-Place-Aktualisierung von `universe.energy_flows` im Steady-State sowie gecachte Definitions-Parameter-Arrays vermeiden unnötige Dictionary-Allokationen pro Tick.

---

## 3. Fachsysteme im Detail

### 3.1 `ResonanceSystem` (`src/simulation/resonance_system.gd`)
- **Frequenzharmonie (`compute_frequency_harmony`):** Kombiniert direkte Frequenzannäherung (`FREQ_HARMONY_SPAN_HZ = 0,45 Hz`) mit einem scharfen **2:1-Oktav-Resonanzpeak** (`OCTAVE_HARMONY_SPAN_HZ = 0,12 Hz`), sodass sowohl Unisono als auch präzise Oktaven hoch resonant sind, während starke Verstimmungen (z. B. `1,44 Hz` vs. `0,62 Hz`) zuverlässig in Dissonanz (`harmony = 0,05`) fallen.
- **Lebenszyklus:**
  - *Entstehung:* Periodischer 3D-Zellgrid-Scan alle 10 Ticks (sowie unmittelbar nach Spielereingriffen). Kompatible Paare (`harmony >= 0,84`, `strength >= 0,62`) innerhalb `MAX_RESONANCE_DISTANCE = 12,0` bilden nach 2 aufeinanderfolgenden Scans eine neue Beziehung (`relationship_formed`). Pro Manifestation begrenzt `MAX_LINKS_PER_INSTANCE = 3` die Kopplungsdichte auf ein natürliches Konstellationsnetz (`O(N)`).
  - *Verstärkung / Abschwächung:* Signifikante Änderungen (`>= 0,12`) sowie Kopplungsspitzen (`>= 0,84`) werden im Verlauf protokolliert.
  - *Auflösung:* Fällt die Stärke unter `0,26` (`weakening`) und verbleibt dort für `25` Ticks, wird die Beziehung sauber entfernt (`relationship_dissolved`).

### 3.2 `EnergyFlowSystem` (`src/simulation/energy_flow_system.gd`)
- **Richtung:** Ausschließlich kausal vom höheren zum niedrigeren `energy_potential` (ab Mindestgefälle `MIN_POTENTIAL_GRADIENT = 0,08`).
- **Modulation:** `transmission_factor = strength * (0,40 + 0,35 * harmony + 0,25 * phase_sync)`; unterhalb `MIN_TRANSMISSION_STRENGTH = 0,28` wird der Fluss unterbrochen (`interrupted`).
- **Strikte Energieerhaltung:** Bei mehreren gleichzeitigen Abflüssen derselben Quelle skaliert `scale_by_source` alle ausgehenden Übertragungen proportional, sobald die Summe das verfügbare `energy_potential` übersteigen würde. Die Gesamtenergie $\sum E_i$ bleibt auf Maschinengenauigkeit (`< 1e-5`) konstant; kein Wert fällt unter `0`.
- **Rückkopplung:** Energieverfügbarkeit relativ zum Grundpotenzial wirkt begrenzt und stabil auf `intensity` und `stability` zurück (entsprechend Walkthrough 2).

### 3.3 Erste Spielerinteraktion: **Beeinflussen** (`src/simulation/simulation_engine.gd`, `src/ui/focus_panel.gd`)
- **Aktivitätsbereich:** `Beeinflussen` ist in `ActivityBar` und `LeftToolRail` freigeschaltet; alle 7 verbindlichen Activity-Bereiche (`Beobachten`, `Untersuchen`, `Experimentieren`, `Beeinflussen`, `Gestalten`, `Erhalten`, `Erweitern`) bleiben unverändert in Struktur und Reihenfolge erhalten.
- **Bedienung (ohne Fachjargon):** Im `FocusPanel` öffnet **Frequenz beeinflussen** einen kompakten Abstimmungsbereich (`0,20 – 1,45 Hz`) mit Schieberegler, `−`/`+`-Feinjustage, laienverständlicher Echtzeit-Klangbild-Vorschau (`Harmonisch` / `Ausgewogen` / `Dissonant`) und expliziter Schaltfläche **Impuls anwenden**. Bei geöffnetem Drawer wird der untere Aktionsblock sauber ausgeblendet, sodass kein Panel-Überlauf entsteht.
- **Kausale Wirkung:** `tune_manifestation_frequency()` aktualisiert `frequency_offset` dauerhaft, bewertet Beziehungen sofort neu, löst eine 3D-Frequenz-Impulswelle (`trigger_frequency_ripple`) aus und protokolliert `player_intervention` mit alter/neuer Frequenz sowie Delta im Verlauf.

---

## 4. Persistenz Schema `v2` & Migrationen

- **Schema-Erweiterung (`src/persistence/schema_migrations.gd`):**
  - `manifestations`: neue Spalte `frequency_offset REAL NOT NULL DEFAULT 0.0`
  - `relationships`: neue Spalten `harmony`, `phase_sync`, `weak_ticks`, `pattern_state`
  - Neue Tabelle `energy_flows` (`flow_id`, `universe_id`, `relationship_id`, `source_id`, `target_id`, `rate_per_sec`, `last_transferred`, `total_transferred`, `state`)
- **Abwärtskompatible Migrationen:** Transaktionale Pfade `v0 → v1 → v2` und `v1 → v2` automatisiert verifiziert; zukünftige Schemata (`v99`) und korrupte Daten (`energy_potential < 0`, ungültige Fluss-Referenzen) werden durch `SaveValidator` explizit abgewiesen.

---

## 5. Kosmische 3D-Visualisierung (Vulkan Forward+)

- **Manifestationskerne (`src/world/manifestation_visual.gd`):** Prozeduraler 3D-Plasma-Shader (`CORE_PLASMA_SHADER`) auf Basis objektlokaler Sphärenkoordinaten (`varying vec3 v_local_pos`) mit tiefem Indigo-Violett, animierten Cyan-Filamenten, Magenta-Fresnel-Kanten und kontrollierter Emission ohne ACES-Whiteout; weiche additive Korona (`AURA_CORONA_SHADER`); drei metallische Orbitalringe mit Artefakt-Klammern, 16 Energie-Motes und expandierender Frequenz-Impulswelle bei Spieler-Eingriffen.
- **Resonanzbrücken & Energieflüsse (`src/world/energy_flow_visual.gd`):** Leuchtende Plasma-Brücken zwischen gekoppelten Manifestationen sowie je 7 animierte, additiv leuchtende Energiepulse pro aktivem Fluss, die sichtbar in Flussrichtung (`source → target`) wandern und deren Geschwindigkeit/Helligkeit an `rate_per_sec` gekoppelt ist.
- **Umgebung (`src/world/world_view.gd`):** Prozedurale kosmische Nebel-Skybox (`COSMIC_NEBULA_SKY_SHADER`), 860 Sterne via `MultiMeshInstance3D` und abgestimmtes ACES-Bloom.

---

## 6. Automatisierte Tests & Performance-Vergleich

Ausführung: `_engine\Godot_v4.7.2-stable_win64_console.exe --headless --path F:\Echoes -s res://tests/run_all_tests.gd`  
**Ergebnis:** **`200 PASSED | 0 FAILED` (Exit Code `0`)**

### Neue & erweiterte P1-Testsuiten
1. `TestResonanceSystem` – Harmonie-Grenzfälle (Unisono, 2:1-Oktave, Dissonanz, Phasenlage, Nullfrequenz), autonome Beziehungsentstehung, Distanzgrenze, Abschwächung & Auflösung, 3er-Cluster, Seed-Determinismus.
2. `TestEnergyFlowSystem` – Gerichteter Fluss (`Hoch → Tief`), strikte Nullsummen-Erhaltung über 80 Ticks, Resonanz-Modulation, proportionale Skalierung bei konkurrierenden Abflüssen ohne negative Energie, Flussumkehr & Unterbrechung.
3. `TestPlayerInfluence` – Kausale Stärkung/Schwächung/Auflösung/Wiederentstehung durch Frequenzanpassung, Partner-Reaktion, Verlaufs-Payload, SQLite-Persistenz von `frequency_offset`, `energy_flows` und `player_intervention`.
4. `TestWalkthroughRegressions` (`WalkthroughHarness`) – Automatisierte Regressionstests für `SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md` (Walkthrough 1) und `SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md` (Walkthrough 2).
5. `TestPersistenceSqlite` – Erweitert um Migration `v1 → v2` sowie `v2`-Roundtrip für `frequency_offset` und `energy_flows`.
6. `TestResonanceAndUiSync` – Erweitert um Live-`energy_flow_summary`-Anzeige und End-to-End-Frequenzanpassung über den `FocusPanel`-Drawer.

### Performance-Vergleich (200 Ticks = 20 Sim-Sek., Headless)

| Szenario | P0 Basiswert (1 Kopplung / 50 Links) | P1 Aktuell (volles `ResonanceSystem` + `EnergyFlowSystem` + Auto-Discovery bis 300 Links) | Bewertung |
|---|---|---|---|
| `2` Instanzen × `200` Ticks | `3,18 ms` (`15,9 µs/Tick`) | `3,98 ms` (`19,9 µs/Tick`) | Nahezu unverändert (~5000× Echtzeit) |
| `50` Instanzen × `200` Ticks | `68,15 ms` (`340,8 µs/Tick`) | `89,42 ms` (`447,1 µs/Tick`) | Sehr schnell (< 0,5 ms/Tick) |
| `200` Instanzen × `200` Ticks | `279,92 ms` (`1399,6 µs/Tick`) | `377,69 ms` (`1888,4 µs/Tick`) | Deutlich unter 500-ms-Schwelle (~53× Echtzeit) |

---

## 7. Bekannte Einschränkungen & Ausblick (P2)

- **Bekannte P1-Grenzen:**
  - Weiterhin ein Speicher-Slot (`univ_echoes_p0_001`) ohne Multi-Universums-Auswahldialog.
  - Die Activity-Bereiche `Experimentieren`, `Gestalten`, `Erhalten` und `Erweitern` bleiben gemäß P1-Scope sichtbar, aber bewusst gesperrt.
  - Manuelle Langzeit-Spielsession durch den Auftraggeber (subjektive Spielgefühl-Abnahme) steht noch aus.
- **Sinnvolle nächste Schritte (P2):**
  1. Neue Phänomentypen & erste materielle Emergenz (`Walkthrough 3 & 4`) unter strikter Wahrung der Energieerhaltung.
  2. Freischaltung des Bereichs **Experimentieren** (Vergleichs- oder Kontroll-Impulse) und dynamische Erzeugung neuer Manifestationen.
  3. Multi-Slot-Speicherverwaltung sowie subtile prozedurale Klanglandschaft passend zu Frequenz und Harmonie.

> **Weiterentwicklung P1.1:** Die darauf aufbauenden Verbesserungen für ein intuitives Spielerlebnis (`InsightSystem`, `UniverseInterpreter`, Spieler- vs. Technikansicht, subtiler Einstieg, SQLite Schema `v3` sowie die mehrschichtigen 3D-Shader) sind in [P1_1_PLAYER_EXPERIENCE.md](P1_1_PLAYER_EXPERIENCE.md) dokumentiert.
