# ECHOES – Technische Auswertung & P0-Abnahmebericht

**Dokument:** Technische Bestandsaufnahme, Architekturentscheidungen, Persistenz-ADR und P0-Abnahme & Stabilisierung  
**Version:** 1.1  
**Stand:** 07.12.2026  
**Status:** P0 technisch, automatisiert und visuell abgenommen (Bereit für P1-Freigabe durch Auftraggeber)  
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` (Forward+ / Vulkan)

---

## 1. Statusübersicht nach Reifegrad

| Bereich | Implementiert | Erfolgreich getestet | Visuell überprüft | Noch offen |
|---|---|---|---|---|
| 3D-World-View & freie Kamera | Ja | Ja (Szenenstart, Grenzen, Presets) | Ja (Vulkan Forward+) | Controller-Navigation |
| Verbindliche UI (`UI-Reference.png`, 7 Activity-Bereiche) | Ja | Ja (UI-Contract & Live-Sync) | Ja (Screen A/B/C, Properties, Verlauf) | Heller Modus, UI-Skalierung |
| Mehrsprachigkeit (DE / EN, Laufzeitwechsel) | Ja | Ja (0 fehlende Schlüssel, Formatierung) | Ja (DE-Liveansicht geprüft) | Weitere Sprachen |
| Entkoppelter Simulationskern & Fixed-Step-Clock | Ja | Ja (10/60/144 FPS, 1×/2×, Seed, Pause) | Ja (Sim-Zeit & Live-Trends) | 24h-Offline-Nachberechnung |
| Gekoppelte Resonanz, Nullsummen-Energiefluss & Verlauf | Ja | Ja (Kausalität, Erhaltung, Chronologie) | Ja (Live-Werte & Verlauf-Tab) | Vollständiges `ResonanceSystem`/`EnergyFlowSystem` (P1) |
| JSON-Definitionen & Validierung | Ja | Ja (Positiv- & Negativtests) | Ja (Test-Fixture-Anzeige) | Erweiterte JSON-Schemata |
| SQLite-Persistenz (`godot-sqlite` v4.9) & Migration `v0→v1` | Ja | Ja (Roundtrip, Korruption, Migration, v99) | Ja (Restart-Wiederherstellung) | Multi-Slot-Auswahldialog |
| Reproduzierbare SQLite-Einrichtung (`tools/install_godot_sqlite.ps1`) | Ja | Ja (`-CheckOnly` Exit 0) | n/a | Linux/macOS Shell-Pendant |

---

## 2. P0.0 – Bestandsaufnahme der Ausgangslage

- **Repository:** `https://github.com/AmFearLiath/echoes` (Branch `main`), vollständig in `F:\Echoes` eingerichtet; bestehende Dokumentation unverändert erhalten.
- **Engine:** Godot `4.7.2.stable.official.ed1daf0bf` unter `_engine/`.
- **Start- und Testverfahren:**
  - SQLite-Prüfung/Installation: `powershell -ExecutionPolicy Bypass -File .\tools\install_godot_sqlite.ps1` (bzw. `-CheckOnly`)
  - Spielstart: `_engine\Godot_v4.7.2-stable_win64.exe --path F:\Echoes`
  - Vollständige Headless-Testsuite: `_engine\Godot_v4.7.2-stable_win64_console.exe --headless --path F:\Echoes -s res://tests/run_all_tests.gd`
  - Visuelle Live-Abnahme: `_engine\Godot_v4.7.2-stable_win64_console.exe --path F:\Echoes -s res://tests/capture_vertical_slice_preview.gd`

---

## 3. In der P0-Abnahme erkannte Fehler und durchgeführte Korrekturen

1. **Focus Panel Rebuild-Flackern & Klickverlust (`src/ui/focus_panel.gd`):**
   - *Befund:* `FocusPanel.refresh_content()` zerstörte bisher alle Kind-Widgets alle `0,12 s` per `queue_free()`. Das verursachte Layout-Unruhe, Scroll-Resets im Verlauf und mögliche Klickverluste auf Beziehungs-Schaltflächen.
   - *Korrektur:* Umstellung auf drei persistente Tab-Container (`_props_container`, `_rels_container`, `_hist_container`). Eigenschafts-Labels und Beziehungs-Schaltflächen werden flackerfrei in-place aktualisiert; der Verlauf wird nur bei echter Ereignisänderung neu aufgebaut.
2. **Kaum wahrnehmbare Eigenschaftsänderungen im Focus Panel (`src/ui/focus_panel.gd`, `data/definitions/manifestation_definitions.json`):**
   - *Befund:* Zwei Nachkommastellen (`0,86`) und langsame Perioden (`18 s` / `24 s`) ließen reale Änderungen über mehrere Sekunden statisch erscheinen.
   - *Korrektur:* Anzeige mit 3 Nachkommastellen für `Frequenz`, `Resonanz`, `Stabilität`, `Intensität` und `Kohärenz` sowie 2 Nachkommastellen für `Energiepotenzial`, ergänzt um reale Tick-Delta-Trendindikatoren (`▲` steigend / `▼` fallend / `·` stabil/pausiert) und abgestimmte Schwingungsperioden (`12 s` / `16 s`). UI synchronisiert nun direkt auf `tick_completed` statt über einen unabhängigen Timer.
3. **Zu schwache Resonanzkopplung & nicht genutzte Verlaufs-Payloads (`src/simulation/autonomous_resonance_process.gd`, `src/simulation/manifestation_instance.gd`):**
   - *Befund:* Die ursprüngliche Kopplung beeinflusste nur einen kleinen Resonanz-Offset ohne Rückwirkung auf Frequenz, Kohärenz oder Energiepotenzial; der Verlauf zeigte nur generische Texte ohne Zahlenwerte.
   - *Korrektur:* Wechselseitige Kopplung aus Frequenz-Harmonie und Phasenausrichtung wirkt nachweisbar auf Frequenz, Resonanz, Intensität, Kohärenz, Stabilität und einen streng bilanzierten Nullsummen-Energiefluss (`sum(energy_potential)` bleibt konstant). Die Beziehungsstärke aktualisiert sich dynamisch und beeinflusst die 3D-Verbindungslinie; Verlaufseinträge zeigen nun die realen Werte und Übergänge (`Resonanzverschiebung: 0,776 (-0,047)`, `Zustandsübergang: Stabil · Aktiv → Schwankend · Aktiv`, `Resonanzkopplung verstärkt (0,840)`).
4. **Reproduzierbarkeit der SQLite-Binaries auf frischen Clones (`tools/install_godot_sqlite.ps1`, `src/persistence/sqlite_persistence_service.gd`):**
   - *Befund:* `addons/godot-sqlite/bin/` (~299 MB Multi-Plattform-Binaries) ist bewusst per `.gitignore` ausgeschlossen, wodurch auf einem frischen Clone ein reproduzierbarer Wiederherstellungsweg fehlte.
   - *Korrektur:* Idempotentes Installations- und Prüfskript `tools/install_godot_sqlite.ps1` ergänzt sowie verständliche Fehlermeldung (`TOAST_SQLITE_MISSING` / präziser Fehlertext in `SqlitePersistenceService`) bei fehlender GDExtension hinterlegt.

---

## 4. ADR – SQLite-Integration (`2shady4u/godot-sqlite` v4.9)

- **Bibliothek:** `2shady4u/godot-sqlite` **v4.9** (MIT-Lizenz, `compatibility_minimum = "4.7"`, getestet mit Godot `4.7.2-stable` Windows x86_64).
- **Schema Version 1:** `schema_meta`, `universes`, `manifestations`, `relationships`, `history_events`. Atomare Schreibvorgänge via `BEGIN TRANSACTION ... COMMIT / ROLLBACK`.
- **Installation auf frischem Clone:**
  ```powershell
  powershell -ExecutionPolicy Bypass -File .\tools\install_godot_sqlite.ps1
  ```
  Prüfung ohne Download: `powershell -ExecutionPolicy Bypass -File .\tools\install_godot_sqlite.ps1 -CheckOnly`.
- **Fehlerbehandlung:** Fehlende Bibliothek, korrupte Datensätze oder zukünftige Schemata (`v99`) werden explizit gemeldet; ein laufender Spielstand wird niemals stillschweigend verworfen.

---

## 5. Automatisierte Testergebnisse & Performance-Basiswerte

Ausführung: `_engine\Godot_v4.7.2-stable_win64_console.exe --headless --path F:\Echoes -s res://tests/run_all_tests.gd`  
**Ergebnis:** **`116 PASSED | 0 FAILED` (Exit Code `0`)**

### Abgedeckte Testsuiten
1. `TestSimulationCore` – Headless-Simulation ohne Rendering, 10/60/144-FPS-Unabhängigkeit, Pause/Fortsetzen, Read-Only-Analyse.
2. `TestResonanceAndUiSync` *(neu in der P0-Abnahme)* – Kausale wechselseitige Resonanzinteraktion (gekoppelt vs. ungekoppelt, Partner-Störung), strikte Nullsummen-Energieerhaltung, dynamische Beziehungsstärke, Seed-Reproduzierbarkeit inkl. Verlauf, chronologische Ereigniserfassung (`resonance_shift`, `state_transition`), `2.0x` vs. `1.0x`-Zeitgeschwindigkeit, Live-`FocusPanel`-Datenabgleich inkl. Pause-Einfrieren und Fokuswechsel über Beziehungen.
3. `TestDefinitionsAndValidation` – Gültige JSON-Definitionen, Syntaxfehler, Schema `v99`, Wertebereichsverletzungen, doppelte IDs.
4. `TestPersistenceSqlite` *(erweitert)* – SQLite Save/Load-Roundtrip inkl. exakter Persistenz aller Beziehungen (`relationship_id`, `source_id`, `target_id`, dynamische `strength`) und aller Verlaufseinträge (`event_id`, `event_type`, Chronologie), Post-Load-Determinismus, Ablehnung korrupter DB-Werte, Migration `v0 → v1`, Ablehnung Schema `v99`.
5. `TestLocalizationAndUiContract` – DE/EN-Vollständigkeit (0 fehlende Schlüssel), Zahlenformatierung, Missing-Key-Markierung, exakte 7 Activity-Bereiche.
6. `TestPerformanceBaseline` – Getrennte Headless-Simulationsmessung.
7. `Main Scene Boot & Camera Rig` – Einstiegsszene `scenes/main.tscn`, Kamera-Grenzen, Fokus-/Auswahl-Lebenszyklus, Laufzeit-Sprachwechsel.

### Performance-Messung (Simulation getrennt vom Rendering, 200 Ticks = 20 Sim-Sek.)

| Szenario (mit wechselseitiger Kopplung & Energiefluss) | Gesamtzeit | Zeit pro Tick |
|---|---|---|
| 2 Instanzen (P0 Standard-Universum) | `3,00 ms` | `15,0 µs` |
| 50 Instanzen | `70,94 ms` | `354,7 µs` |
| 200 Instanzen | `290,04 ms` | `1450,2 µs` |

---

## 6. Bekannte Einschränkungen & Empfehlung für P1

### Bekannte Einschränkungen (P0-Scope)
- Ein fester Speicher-Slot (`univ_echoes_p0_001`) in `user://echoes_saves.db` (kein Multi-Universums-Auswahldialog).
- `tools/install_godot_sqlite.ps1` deckt Windows x86_64 direkt ab (Linux/macOS über `-AllPlatforms` oder manuelles Entpacken des v4.9-Releases).
- Fünf Activity-Bereiche (`Experimentieren`, `Beeinflussen`, `Gestalten`, `Erhalten`, `Erweitern`) sind gemäß P0-Freigabe sichtbar, aber bewusst gesperrt.

### Empfehlung für nächste Phase (P1 – abgeschlossen, siehe P1-Dokumentation)
1. Ausgliederung dedizierter Fachsysteme `ResonanceSystem` und `EnergyFlowSystem` (strikte Energiebilanz gemäß `ENERGY_FLOW_SYSTEM.md`). → **Umgesetzt in P1**
2. Erste gezielte Spieler-Einflussnahme im Bereich **Beeinflussen** (kontrollierte Frequenz-/Kopplungsanpassung mit kausaler Rückmeldung). → **Umgesetzt in P1**
3. Automatisierung der ersten beiden Fach-Walkthroughs (`SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md`, `SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md`) als Regressionstests. → **Umgesetzt in P1**

> **Hinweis:** Details zur P1-Architektur, den neuen Systemen, Schema `v2` und den 200 automatisierten Tests sind in [P1_TECHNICAL_ARCHITECTURE.md](P1_TECHNICAL_ARCHITECTURE.md) dokumentiert.
