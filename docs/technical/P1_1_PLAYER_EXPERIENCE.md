# ECHOES – P1.1: Das Universum verstehen und erleben

**Dokument:** Spielerlebnis-, Architektur- und Abnahmedokumentation für Phase P1.1  
**Version:** 1.0  
**Stand:** 08.12.2026  
**Status:** P1.1 implementiert, automatisiert getestet (`254/254` Tests, Exit Code `0`) und visuell (8 Vulkan-Forward+-Live-Aufnahmen) überprüft  
**Engine:** Godot `4.7.2.stable.official.ed1daf0bf` (Forward+ / Vulkan)  
**Persistenz:** SQLite via `2shady4u/godot-sqlite` v4.9 (Schema `v3`, Migration `v0 → v1 → v2 → v3`)

---

## 1. Analyse der Ausgangsprobleme (Aufgabe A)

Die technische Prüfung des P1-Stands (`1614e89`) aus Sicht eines neuen Spielers offenbarte sieben konkrete Hürden für ein intuitives Spielerlebnis:

1. **Debug- und Entwicklungsdaten in der normalen Spieleransicht:** Im `FocusPanel` erschienen interne Kennungen (`ID: manif_resonance_node_001 · P0 Test-Fixture`), gesperrte Aktionen trugen Entwicklerhinweise (`P0 gesperrt`) und die Chronik zeigte Roh-IDs.
2. **Zahlenwand statt Spielbedeutung:** Sechs Dezimalwerte ohne qualitative Einordnung ließen ECHOES wie eine wissenschaftliche Diagnosekonsole wirken.
3. **Fehlender Einstieg:** Beim Start fehlte eine subtile Orientierung, dass die sichtbaren Manifestationen lebendig, auswählbar und miteinander verbunden sind.
4. **Funktionslose gesperrte Activity-Bereiche:** `Experimentieren`, `Gestalten`, `Erhalten` und `Erweitern` waren komplett deaktiviert (`disabled = true`) und erklärten ihre Bedeutung im Universum nicht.
5. **Erkenntnis ohne Entdeckungserlebnis:** Der Erkenntnisbalken berechnete lediglich einen Analysezustand ohne greifbare, ereignisgebundene Erkenntnisse.
6. **Frequenzabstimmung ohne kausale Erklärung:** Die Bedeutung von *Harmonisch / Ausgewogen / Dissonant* sowie die konkrete Wirkung nach dem Impuls wurden noch nicht in klarer Spielersprache vermittelt.
7. **Visuelle Faszination ausbaufähig:** Manifestationskerne und Resonanzbrücke benötigten mehr räumliche Tiefe, Kontrast und organische Bewegung für einen echten kosmischen „Wow-Effekt“.

---

## 2. Subtile Spielerführung & 6-Phasen-Erlebnisablauf (Aufgaben B & H)

Statt modaler Tutorial-Fenster nutzt P1.1 einen kompakten, atmosphärischen und jederzeit über **Ausblenden** überspringbaren Einstiegshinweis oben links (`HudController._onboarding_panel`), der niemals das zentrale Diorama überdeckt und sich organisch aus dem realen Zustand ableitet (`SimulationEngine.get_current_onboarding_step()`):

1. **Wahrnehmen (`select_manifestation`):** Zwei lebendige Manifestationen und ihr verflochtener Energiefluss stehen im Mittelpunkt; subtiler Hinweis zum Anklicken.
2. **Entdecken (`investigate_manifestation`):** `FocusPanel` zeigt verständliche Eigenschaften; Hinweis auf **Manifestation untersuchen**.
3. **Verstehen (`inspect_relationship`):** Hinweis auf den Reiter **Beziehungen** (Resonanz + Energiefluss).
4. **Eingreifen (`tune_frequency`):** Hinweis auf **Frequenz beeinflussen**.
5. **Reaktion beobachten (`observe_reaction`):** Hinweis, die reale Reaktion von Verbindung und Energiefluss zu verfolgen.
6. **Erkenntnis gewinnen (`completed`):** Nach realer kausaler Reaktion verschwindet der Hinweis automatisch; der Status wird in SQLite gespeichert.

---

## 3. Die sieben Aktivitätsbereiche (Aufgabe C)

Die verbindliche Reihenfolge (`Beobachten`, `Untersuchen`, `Experimentieren`, `Beeinflussen`, `Gestalten`, `Erhalten`, `Erweitern`) bleibt exakt erhalten:

- **Aktiv nutzbar:** `Beobachten`, `Untersuchen`, `Beeinflussen` (bei Klick ohne Auswahl erscheint ein dezenter Kontext-Hinweis).
- **Künftige Bereiche (`Experimentieren`, `Gestalten`, `Erhalten`, `Erweitern`):** Visuell mit einem dezenten `◇`-Symbol als kommende Schöpfungsbereiche markiert, jedoch bewusst **anklickbar**. Ein Klick öffnet eine kompakte Erklärungskarte über der Activity Bar (`HudController.show_activity_info()`), die Zweck, Status (*„Teil des wachsenden Universums (folgt später)“*) und Perspektive des Bereichs klar erklärt.

---

## 4. Verständliche Spieleransicht vs. Technische Details (Aufgaben D, E, G, I, J)

Mit `UniverseInterpreter` (`src/core/universe_interpreter.gd`) und dem umgebauten `FocusPanel` (`src/ui/focus_panel.gd`) werden Spielerinformationen konsequent von technischen Daten getrennt:

- **Spieleransicht (Standard):**
  - Lebendige Ein-Satz-Übersicht aus realen Werten (*„Relativ stabil mit ausgeprägter Resonanz – verbunden mit Harmonisches Echo.“*).
  - Visuelle Balken + schwellenwertbasierte Einordnung aller 6 Eigenschaften (z. B. *„Relativ stabiler Zustand“*, *„Starker Resonanzhöhepunkt“*, *„Hohe innere Ordnung“*) + Trendpfeile (`▲`/`▼`) + klare Energiefluss-Karte (*„⚡ Energie fließt hinüber zu Harmonisches Echo“*).
  - **Null Debug-Daten:** Weder `P0 Test-Fixture` noch interne Instanz-IDs erscheinen in der normalen Spieleransicht.
- **Technische Details (`⚙`-Schaltfläche im FocusPanel-Kopf):**
  - Blendet auf Wunsch exakt synchronisierte Zahlen (`0,783 Hz`, `0,947`, `116,05`), interne ID, Entwicklungs-Datensatz-Markierung, Flussraten (`−0,94/s`) sowie ungefilterte Roh-Oszillationen im Verlauf ein.
- **Frequenzabstimmung (`Frequenz abstimmen`):**
  - Qualitative Skala (`Tief` ↔ `Hoch`), `Klangbild`-Anzeige (`Harmonisch` / `Ausgewogen` / `Dissonant`) und **ehrliche Erwartungstendenz** (*„Erwartete Tendenz: Gleichklang mit Harmonisches Echo dürfte sich verstärken…“*).
  - Nach **Impuls anwenden** erscheint ein kausales Ergebnisbanner direkt aus echten Vorher/Nachher-Simulationswerten (*„Wirkung: Dein Impuls hat die Verbindung zu Harmonisches Echo spürbar verstärkt.“*).
- **Semantische Ereignishistorie (5 Kategorien):**
  - Unterscheidet farblich zwischen `Impuls`, `Erkenntnis`, `Resonanz`, `Energie` und `Autonom`.
  - Standardfilter **Wichtiges** blendet kleinteilige Mikro-Oszillationen aus; **Alle** bzw. der Technikmodus zeigen sämtliche Einträge.

---

## 5. Ereignisgebundenes Erkenntnissystem (`InsightSystem`, Aufgabe F)

`src/simulation/insight_system.gd` implementiert 6 echte, einmalige Erkenntnisse ohne Punkte- oder Achievement-Mechanik:

| ID | Titel (DE) | Realer Auslöser in der Simulation |
|---|---|---|
| `insight_first_observation` | *Das innere Wesen* | Untersuchung einer Manifestation (`investigate_instance`) |
| `insight_first_resonance` | *Kosmischer Gleichklang* | Erkunden einer aktiven Resonanzverbindung / autonome Neubildung |
| `insight_energy_flow` | *Strom des Potenzials* | Beobachten eines aktiven gerichteten Energieflusses / Flussumkehr |
| `insight_first_intervention` | *Der erste Impuls* | Anwenden einer eigenen Frequenzabstimmung (`tune_manifestation_frequency`) |
| `insight_harmonic_amplification` | *Verstärkter Gleichklang* | Nachweisbare Verstärkung einer Verbindung / Flussrate nach eigenem Impuls |
| `insight_resonance_boundary` | *Grenze der Resonanz* | Reale Abschwächung, Auflösung oder Flussunterbrechung nach Dissonanz |

- **Duplikatfreiheit:** `UniverseState.unlock_insight()` verhindert Mehrfachvergaben streng; `InsightSystem.sync_from_state()` verhindert doppelte Auswertung nach Save/Load.
- **Darstellung:** Klick auf `☆ Entdeckungen X/6` oder `Erkenntnis` in der Statusleiste öffnet die Erkenntnis-Übersicht mit Beschreibung, realem Auslöser und noch unentdeckten Prinzipien; neue Erkenntnisse erscheinen oben mittig als dezentes goldenes Banner (`✦ Neue Erkenntnis: …`).

---

## 6. Epische kosmische 3D-Visualisierung (Vulkan Forward+)

- **Manifestationen (`src/world/manifestation_visual.gd`):**
  - 2-stufig domain-gewarptes 3D-fBM-Sternfeuer im Plasmakern (hoher Kontrast zwischen tiefen Obsidian-Tälern und glühenden Cyan-/Magenta-Plasmaadern ohne ACES-Whiteout).
  - Atmende äußere **Aurora-Energiehülle** mit prozeduralem Vertex-Displacement.
  - Wirbelnde **kosmische Akkretions-/Resonanzscheibe** mit logarithmischen Galaxie-Spiralarmen.
  - Dunkle **Obsidian-Titan-Astrolab-Ringe** mit laufenden Energie-Runen-Impulsen (`ORBITAL_RING_SHADER`), filigranen Begleitringen und facettierten Oktaeder-Kristallknoten.
  - 28 zweischichtige Energie-Motes und Doppel-Frequenz-Impulswellen bei Spielereingriffen.
- **Resonanzbrücken (`src/world/energy_flow_visual.gd`):** Plasmakern-Kanal + zwei gegenläufig verflochtene **GPU-Vertex-Helix-Energiefäden** + 16 tangentenausgerichtete Kometen-Energiepulse (`Quelle → Ziel`).
- **Umgebung (`src/world/world_view.gd`):** Mehrschichtige Galaxie-Nebel-Skybox mit dunklen Staublinien und runden funkelnden Mikro-Sternen, 860 Parallax-Sternen und 180 schwebenden nahen Sternenstaub-Partikeln.

---

## 7. SQLite-Persistenz Schema `v3` & Migrationen (Aufgabe K)

- `SchemaMigrations.CURRENT_DB_VERSION = 3` mit transaktionaler Kette `v0 → v1 → v2 → v3`.
- Neue Tabelle `insights` (`universe_id`, `insight_id`, `unlocked_at_sim_time`, `trigger_event_id`, `trigger_instance_id`, `trigger_summary_key`).
- Neue Spalten auf `universes`: `onboarding_dismissed`, `onboarding_steps_json`.
- Vollständige Validierung in `SaveValidator`; bestehende `v0`-, `v1`- und `v2`-Datenbanken werden sicher migriert, `v99` kontrolliert abgelehnt.

---

## 8. Automatisierte Tests, Performance & Visuelle Prüfung

- **Automatisierte Testsuite (`res://tests/run_all_tests.gd`):** **`254 PASSED | 0 FAILED` (Exit Code `0`)**, inklusive neuer Suite `TestPlayerExperience` (Start/Onboarding, Eigenschaftsinterpretation DE/EN, Spieler- vs. Technikansicht, gesperrte Activity-Bereiche, Frequenz-Vorschau/Wirkung, alle 6 Erkenntnisse + Duplikatfreiheit, semantische Historie, SQLite `v3` Roundtrip & Migration `v2 → v3`).
- **Performance (200 Ticks Headless):**
  - `2` Instanzen: `3,78 ms` (`18,9 µs/Tick`)
  - `50` Instanzen: `90,85 ms` (`454,3 µs/Tick`)
  - `200` Instanzen: `377,88 ms` (`1889,4 µs/Tick`) – kein Leistungsabfall gegenüber P1 (`364–381 ms`).
- **Visuelle Live-Prüfung (Vulkan 1.4 Forward+):** Alle 8 Phasen-Screenshots (`echoes_p1_1_shot1_first_start.png` bis `echoes_p1_1_shot8_locked_activity_info.png`) erzeugt und auf Überläufe, Lesbarkeit, Zustände und Ästhetik geprüft; gefundener 18-px-Abstandsüberlapp bei der Activity-Info-Karte behoben und nachverifiziert.

---

## 9. Bekannte Einschränkungen & Status des Fünf-Minuten-Tests

- **Bekannte Einschränkungen:** Ein fester Speicher-Slot (`univ_echoes_p0_001`); noch keine prozedurale Klanglandschaft; die 4 künftigen Activity-Bereiche sind erklärend integriert, aber fachlich P2+ vorbehalten.
- **Ehrlicher Hinweis zum Fünf-Minuten-Test:** Der vollständige 6-Phasen-Erlebnisablauf wurde automatisiert sowie per 8-Schritt-Live-Vulkan-Durchlauf technisch und visuell verifiziert; ein **echter unbegleiteter Fünf-Minuten-Test durch eine menschliche Person, die ECHOES noch nie gesehen hat**, steht noch aus und sollte als finale Abnahme durch den Auftraggeber erfolgen.
