# ECHOES – Technische Auswertung & Architekturdokumentation (P0)

**Dokument:** Technische Bestandsaufnahme, Architekturentscheidungen, Persistenz-ADR und P0.5-Auswertung  
**Version:** 1.0  
**Stand:** 06.12.2026  
**Status:** Technische Umsetzung (P0 abgeschlossen – Vertical Slice spielbar und verifiziert)  
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` (Forward+ / Vulkan)

---

## 1. P0.0 – Bestandsaufnahme der Ausgangslage

Vor Beginn der Implementierung wurde das zentrale Repository (`https://github.com/AmFearLiath/echoes`, Branch `main`) vollständig in den lokalen Projektordner `F:\Echoes` übernommen und geprüft:

- **Vorhandene Dokumentation:** `README.md`, `docs/IMPLEMENTATION_START_GUIDE.md`, `docs/DEVELOPMENT_STANDARDS.md`, `docs/DESIGN_COHERENCE.md`, 34 Fach- und Walkthrough-Konzepte unter `docs/game-design/` sowie die verbindliche visuelle Referenz `docs/game-design/UI-Reference.png`.
- **Engine-Umgebung:** Godot 4.7.2 liegt lokal unter `_engine/Godot_v4.7.2-stable_win64.exe` und `_engine/Godot_v4.7.2-stable_win64_console.exe` vor (verifiziert via `--version`).
- **Ausgangs-Codebasis:** Im Repository existierten zuvor noch keine Godot-Projektdateien (`project.godot`, Szenen, Skripte oder Tests). Alle bestehenden Dokumente blieben unverändert erhalten.
- **Start- und Testverfahren:**
  - Spielstart: `_engine\Godot_v4.7.2-stable_win64.exe --path F:\Echoes`
  - Automatisierte Headless-Tests: `_engine\Godot_v4.7.2-stable_win64_console.exe --headless --path F:\Echoes -s res://tests/run_all_tests.gd`
  - Live-Screenshot-Abnahme: `_engine\Godot_v4.7.2-stable_win64_console.exe --path F:\Echoes -s res://tests/capture_vertical_slice_preview.gd`

---

## 2. Architekturentscheidungen (Technische Umsetzung)

### 2.1 Modulare Projektstruktur und strikte Trennung

| Schicht | Pfad | Verantwortung |
|---|---|---|
| Daten & Konfiguration | `data/definitions/`, `data/localization/` | Versionierte JSON-Definitionen (`schema_version: 1`) und DE/EN-Übersetzungstabelle (`translations.csv`) |
| Kern-Dienste | `src/core/` | `LocalizationService` (Laufzeit-Sprachwechsel, Zahlenformate, Missing-Key-Warnung), `DefinitionRepository` (JSON-Lader & Validator) |
| Simulationskern | `src/simulation/` | Reine `RefCounted`-Klassen ohne Godot-Node- oder Rendering-Abhängigkeit (`SimulationClock`, `ManifestationInstance`, `AutonomousResonanceProcess`, `UniverseState`, `SimulationEngine`) |
| Persistenz | `src/persistence/` | `SqlitePersistenceService`, `SchemaMigrations` (`v0 → v1`), `SaveValidator` |
| 3D-World-View | `src/world/` | `CosmicCameraRig`, `ManifestationVisual` (rein lesend), `WorldView` (Licht, Sternenfeld, Picking, Beziehungslinien) |
| Benutzeroberfläche | `src/ui/` | `UiThemeFactory`, `TopBar`, `LeftToolRail`, `ActivityBar`, `StatusStrip`, `FocusPanel`, `HudController` |
| Einstieg / Komposition | `src/app/main.gd`, `scenes/main.tscn` | Verdrahtet Simulation, Persistenz, 3D-Ansicht und UI ohne eigene fachliche Simulationsregeln |
| Tests | `tests/` | Headless-Test-Runner für Simulation, Validierung, SQLite, Migration, Lokalisierung, Performance und Szenenstart |

### 2.2 Simulationszeit und Bildratenunabhängigkeit

- **Technische Umsetzung:** `SimulationClock` verwendet einen festen Simulationsschritt (`FIXED_STEP_SEC = 0.1 s`) mit Akkumulator und `time_scale` (`0.25x–4.0x`).
- **Verifikation:** Identische Seeds bei simulierten 10 FPS, 60 FPS und 144 FPS über 5,0 s Simulationszeit liefern bitidentische Tick-Zahlen (`50`), Frequenzen, Resonanzen und Zustände.
- **Technische Annahme (offen für spätere Phasen):** Die endgültige Tick- und Ereignisarchitektur für große Universen sowie 24h-Offline-Nachberechnung bleibt bewusst offen und wird erst bei wachsender Systemzahl verfeinert.

### 2.3 Trennung von Definitionen und Test-Fixtures

- Alle P0-Manifestationen (`fixture_resonance_node`, `fixture_harmonic_echo`) stammen aus `data/definitions/manifestation_definitions.json` und sind ausdrücklich mit `"is_test_fixture": true` gekennzeichnet.
- Sie stellen technische Prüfinhalte dar und legen keine endgültigen Phänomenfamilien oder Spielregeln fest.

### 2.4 Mehrsprachigkeit (DE / EN)

- Sämtliche sichtbaren UI-Texte werden über eindeutige Schlüssel in `data/localization/translations.csv` geführt und über `LocalizationService` geladen.
- Laufzeitwechsel zwischen Deutsch und Englisch funktioniert ohne Neustart (Schaltfläche `DE`/`EN` in der oberen Leiste), inklusive sprachgerechter Zahlenformatierung (`0,732 Hz` / `100.000 km` in DE vs. `0.732 Hz` / `100,000 km` in EN).
- Fehlende Schlüssel werden im Entwicklungsbetrieb sichtbar als `[MISSING:<key>]` markiert und per `push_warning` gemeldet.

### 2.5 Multiplayer-Vorbereitung ohne Netzwerk-Overhead

- Jedes Universum und jede Manifestation besitzt stabile String-IDs (`univ_echoes_p0_001`, `manif_resonance_node_001`, `rel_harmonic_001`, `evt_000001`).
- Beziehungen referenzieren ausschließlich IDs, niemals Node-Pfade.
- Simulationszustand, Zeitquelle und Verlaufsereignisse sind vollständig von der lokalen Darstellung entkoppelt, sodass eine spätere autoritative Host-Instanz sauber aufsetzen kann.

---

## 3. ADR – SQLite-Integration für Godot 4.7.2 (P0.3)

- **Gewählte Lösung:** `2shady4u/godot-sqlite` **v4.9** (GDExtension) unter `addons/godot-sqlite/`.
- **Prüfkriterien:**
  - **Godot-Kompatibilität:** `gdsqlite.gdextension` deklariert offiziell `compatibility_minimum = "4.7"`, nativ getestet mit Godot `4.7.2-stable` unter Windows x86_64.
  - **Plattformunterstützung:** Vorkompilierte Binärdateien für Windows, Linux, macOS, Android, iOS und Web.
  - **Lizenz:** MIT-Lizenz (vollständig kompatibel mit offenen und kommerziellen Projekten).
  - **Wartbarkeit & Installationsweg:** Aktiv gepflegtes Standard-Addon im Godot-Ökosystem; offizielles GitHub-Release (`v4.9`, veröffentlicht 09.08.2026) direkt als GDExtension ohne Eigenkompilierung nutzbar.
- **Datenbankschema (Version 1):**
  - Tabellen: `schema_meta`, `universes`, `manifestations`, `relationships`, `history_events`.
  - Alle Schreibvorgänge laufen atomar in `BEGIN TRANSACTION ... COMMIT / ROLLBACK`.
  - **Validierung & Fehlerbehandlung:** `SaveValidator` prüft Pflichtfelder, Wertebereiche, Definitionsreferenzen und Beziehungsintegrität. Fehlerhafte oder inkompatible Daten (z. B. zukünftiges Schema `v99` oder manipulierte Werte) werden explizit abgelehnt; bestehende Zustände werden niemals stillschweigend auf leer zurückgesetzt.
  - **Migration:** `SchemaMigrations` enthält eine getestete Migrationsroutine `v0 → v1` innerhalb einer SQLite-Transaktion.

---

## 4. P0.5 – Performance- und Qualitätsauswertung

### 4.1 Getrennte Bewertung: Simulation vs. Rendering

Während des ersten Performance-Durchlaufs identifizierte der automatisierte Benchmark eine `O(N · R)`-Schleife beim Abgleich von Beziehungen pro Instanz (`200 Instanzen × 200 Ticks: 1569,41 ms`). Durch Einführung einer einmaligen Adjazenz-Vorberechnung pro Tick (`O(N + R)`) wurde die Simulationsleistung um den Faktor **~9×** verbessert:

| Testszenario (Headless Simulation, 200 Ticks = 20 Sim-Sek.) | Gesamtzeit | Zeit pro Tick |
|---|---|---|
| 2 Instanzen (P0 Standard-Universum) | `1,92 ms` | `9,6 µs` |
| 50 Instanzen | `42,46 ms` | `212,3 µs` |
| 200 Instanzen | `174,46 ms` | `872,3 µs` |

- **Rendering-Bewertung:** Im Vulkan-Forward+-Betrieb (RTX 3060 Laptop GPU, 1600×900) nutzt das Hintergrund-Sternenfeld eine einzelne `MultiMeshInstance3D` (720 Sterne, 1 Draw Call); die Manifestationen nutzen leichte prozedurale Primitiven und eine gemeinsame `ImmediateMesh`-Ebene für Beziehungslinien. Keine Simulationslogik läuft im Rendering-Pfad.

### 4.2 Abgleich mit `UI-Reference.png` und `PLAYER_INTERFACE_CONCEPT.md`

Der Live-Screenshot der laufenden Godot-Anwendung wurde direkt mit `docs/game-design/UI-Reference.png` abgeglichen:

- **Header (Balanced):** Logo `ECHOES`, Perspektivwechsel (`Cosmic Diorama` / `Living Universe`), zentrale Zeitfluss-Steuerung (`<<`, `||`, `>>`, Regler, Faktor, Sim-Zeit) und globale Werkzeuge (`Speichern`, `Laden`, Overlays, Chronik, `DE/EN`) rechts.
- **Linke Toolbar (Hover):** Dezent im Ruhezustand, blendet bei Hover weich ein (Auswahl + 7 Activity-Symbole).
- **Focus Panel (Rechts, Standardbreite, Hybrid):** Identität, Status & Wissensstatus (`Beobachtet` / `Analysiert`), Beschreibung, Tabs (`Eigenschaften`, `Beziehungen`, `Verlauf`), ausklappbare Read-Only-Untersuchungsansicht (Screen C) sowie feste Aktionen am Panel-Ende. Schließen des Panels erhält die Auswahl; `Escape` oder Klick ins Leere löst die Auswahl auf.
- **Activity Bar (Unten):** Alle sieben verbindlichen Bereiche exakt in Reihenfolge und Benennung (`Beobachten`, `Untersuchen`, `Experimentieren`, `Beeinflussen`, `Gestalten`, `Erhalten`, `Erweitern`), nicht implementierte P0-Bereiche klar als inaktiv mit Hinweis markiert.
- **Statusleiste (Ganz unten):** Zeigt ausschließlich reale Zähler aus `SimulationEngine.get_summary_metrics()`.

---

## 5. Ergebnis der Test- und Abnahmematrix

Ausgeführt mit `Godot_v4.7.2-stable_win64_console.exe --headless --path F:\Echoes -s res://tests/run_all_tests.gd`:
**Ergebnis: `83 PASSED | 0 FAILED` (Exit Code `0`).**

| Testbereich | Status | Nachweis |
|---|---|---|
| Projektstart | Bestanden | `scenes/main.tscn` instanziiert sauber inkl. `SimulationEngine`, `WorldView`, `CosmicCameraRig`, `HudController` |
| Kamera | Bestanden | Orbit, Pan, Zoom, Clamping-Grenzen und Perspektiv-Presets (`Cosmic Diorama` / `Living Universe`) |
| Auswahl und Fokus | Bestanden | Auswahl öffnet `FocusPanel`, Schließen erhält Auswahl, `Escape`/Leerklick löst Auswahl, Beziehungs-Klick wechselt Fokus |
| Simulation ohne Rendering | Bestanden | Vollständiger Headless-Lauf ohne `Node`-Baum |
| Bildratenunabhängigkeit | Bestanden | 10 FPS vs. 60 FPS vs. 144 FPS liefern identische Ergebnisse (`eps <= 1e-9`) |
| Determinismus | Bestanden | Gleicher Seed liefert reproduzierbare Verläufe inkl. nahtloser Fortsetzung nach Save/Load |
| Zeitsteuerung | Bestanden | Pause erzeugt exakt `0` Ticks, Fortsetzen und `time_scale` arbeiten konsistent |
| Datenvalidierung | Bestanden | Gültige JSON akzeptiert; Syntaxfehler, Schema `v99`, Werte außerhalb `[0,1]` und doppelte IDs abgelehnt |
| Speichern und Laden | Bestanden | Vollständiger SQLite-Roundtrip (Universum, Instanzen, Beziehungen, Historie) + Ablehnung korrupter DB-Daten |
| Migration | Bestanden | Altschema `v0 → v1` erfolgreich migriert; zukünftige Version `v99` sauber abgelehnt |
| Lokalisierung | Bestanden | Vollständige DE/EN-Abdeckung ohne fehlende Schlüssel, Laufzeitwechsel und Zahlenformatierung geprüft |
| UI-Referenz | Bestanden | Exakt 7 Activity-Bereiche in verbindlicher Reihenfolge; Live-Render visuell gegen `UI-Reference.png` abgeglichen |
| Performance | Bestanden | Basiswerte für 2, 50 und 200 Instanzen gemessen und O(N+R)-Skalierung bestätigt |

---

## 6. Offene Punkte und Vorschlag für nächste Entwicklungsstufe (P1)

### Offene technische Punkte
- **Multi-Slot-Speicherverwaltung:** P0 verwendet eine feste Universums-ID (`univ_echoes_p0_001`) in `user://echoes_saves.db`; für mehrere Universen/Speicherstände folgt ein Universums-Auswahldialog.
- **Controller-Navigation & skalierbare UI-Barrierefreiheit:** Eingabe-Abstraktion über Godot-`InputMap`-Aktionen und UI-Skalierungsfaktor für P1 vorbereiten.
- **Heller Darstellungsmodus & Grafikprofile (`Cinematic`, `Balanced`, `Performance`):** Theme- und Environment-Profile zentral schaltbar machen.
- **Blender-Asset-Pipeline:** Den in Blender erstellten `Resonance Core` als optimiertes `.glb`-Asset einbinden, sobald die 3D-Asset-Standards für P1 festgelegt sind.

### Vorgeschlagene nächste Ausbaustufe (P1 – Erste fachliche Resonanz & Energiebilanz)
1. Einführung eines dedizierten `ResonanceSystem` und `EnergyFlowSystem` (strikte einmalige Energiebilanz gemäß `DESIGN_COHERENCE.md` und `ENERGY_FLOW_SYSTEM.md`).
2. Erste echte Spieler-Einflussnahme im Activity-Bereich **Beeinflussen** (z. B. kontrollierte Frequenzanpassung mit Vorschau und kausaler Rückmeldung im Verlauf).
3. Umsetzung der ersten beiden fachlichen Simulationsdurchläufe (`SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md` und `SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md`) als automatisierte Regressionstests.
