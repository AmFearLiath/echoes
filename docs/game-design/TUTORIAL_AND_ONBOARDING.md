# ECHOES – Einführung, Tutorial & Kontextbezogene Hilfen

**Dokument:** Spielerlebnis der ersten Spielminuten ohne Textwand  
**Grundlagen:** `THE_SILENCE.md`, `THE_AWAKENING.md`, `PLAYER_INTERFACE_CONCEPT.md` (Abschnitt 15)  
**Zentrale Implementierung:** `src/gameplay/tutorial_journey_system.gd`, `src/ui/hud_controller.gd`

---

## 1. Atmosphärische Einführung (Spieleinstieg)

Beim Start eines **neuen Universums** (`tick_count == 0`, noch nicht abgeschlossen) lässt ECHOES zunächst das Universum für sich sprechen – ohne großes Popup-Fenster und ohne erschlagende Werte-Tabellen:

1. **Stille & kosmischer Raum (~2,2 s):** Dezente Einblendung im offenen Sternenraum (*„In der Stille zeigt sich die erste Bewegung …“*) – kein Klickzwang, der Ursprung geschieht autonom.
2. **Erste Manifestation (~2,4 s):** Die Kamera richtet sich sanft auf den entstehenden `Resonanzknoten`; sein volumetrisches Energiefeld und seine Filamente entfalten sich sichtbar.
3. **Zweite Manifestation & erste Resonanz (~2,6 s):** Das `Harmonische Echo` tritt ins Blickfeld; die stehende Resonanz-Nebelbrücke wird zwischen beiden sichtbar.
4. **Sanfte Übergabe an den Spieler:** Das dezente HUD blendet weich ein und zeigt oben links den ersten kompakten Orientierungsschritt.

Die gesamte Einführung dauert unter 8 Sekunden und kann jederzeit mit einem Klick auf *„Überspringen“* oder `Esc` beendet werden. Beim Laden eines bestehenden Spielstands wird die Einführung automatisch übersprungen.

---

## 2. Geführtes Live-Action-Tutorial (6 reale Handlungsschritte)

Statt sämtliche Schaltflächen vorab zu erklären, führt das Tutorial den Spieler Schritt für Schritt durch reale Aktionen im laufenden Universum:

| Schritt | ID | Geführte reale Aktion | Automatischer Fortschritt |
|---|---|---|---|
| 1 | `select_manifestation` | Kamera erkunden & eine Manifestation im 3D-Raum anklicken | Auswahl einer Manifestation (`selected_manifestation`) |
| 2 | `investigate_manifestation` | Im Focus Panel auf *„Jetzt untersuchen“* klicken, um verborgene Eigenschaften aufzudecken | Freischaltung von `insight_first_observation` |
| 3 | `inspect_relationship` | Im Focus Panel den Tab *„Beziehungen“* öffnen und Resonanz/Energiefluss prüfen | `inspected_relationship` / `insight_first_resonance` (schaltet *Experimentieren* frei!) |
| 4 | `tune_frequency` | Über *„Beeinflussen“* oder *„Experimentieren“* eine Frequenz anpassen und einen Impuls aussenden | `insight_first_intervention` |
| 5 | `observe_reaction` | Die räumliche Impulsausbreitung und die kausale Reaktion der Partner-Manifestation beobachten | `insight_harmonic_amplification`, `insight_resonance_boundary` oder `insight_controlled_experiment` |
| 6 | `completed` | Orientierung abgeschlossen; weiterführende Aktivitäten (*Gestalten*, *Erhalten*, *Erweitern*) erschließen sich organisch | Frei spielbares Universum |

---

## 3. Kontextbezogene Hilfen (abschaltbar)

Das System blendet nur bei konkreten, bedeutungsvollen Anlässen einen einzelnen kompakten Hinweis ein – niemals als blockierendes Dialogfenster:
- Beim Entdecken einer neuen, noch untersuchten Manifestation (Hinweis auf *Untersuchen*).
- Beim Freischalten eines neuen Aktivitätsbereichs (kurze Erklärung, was nun möglich ist).
- Bei auffälliger Instabilität oder gefährdeter Resonanzbindung (Hinweis auf *Erhalten*).
- Alle kontextbezogenen Hilfen und das Tutorial lassen sich jederzeit direkt ausblenden oder in den **Einstellungen** dauerhaft deaktivieren (`hints_enabled = false`).
