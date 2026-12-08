# ECHOES – Dynamische Impulsausbreitung

**Phase:** P1.2 Extension (höchste visuelle Priorität)  
**Zentrale Implementierung:** `src/world/impulse_propagation_renderer.gd`, angebunden über `WorldView.trigger_intervention_feedback()` und `Main._on_frequency_tune_requested()`

---

## 1. Problemstellung & Zielbild

Klassische Ring- oder Torus-Schockwellen wirken bei Spieler-Eingriffen wie technische Radar- oder Sci-Fi-UI-Signale statt wie ein lebendiges kosmisches Phänomen.

Die neue **dynamische Impulsausbreitung (`ImpulsePropagationRenderer`)** ersetzt sämtliche Ring-, Kreis- und Scheibenwellen vollständig. Jeder Spieler-Impuls – insbesondere beim Abstimmen einer Manifestationsfrequenz – manifestiert sich als mehrschichtige, räumlich propagierende kosmische Energiebewegung, die vom Ursprung ausgeht, den Raum durchwandert und bei real gekoppelten Partner-Manifestationen kausale Reaktionen auslöst.

---

## 2. Fünf gekoppelte Ausbreitungsschichten

Jeder ausgelöste Impuls kombiniert fünf unterschiedlich schnell propagierende visuelle Komponenten:

1. **Organischer Ursprungs-Ausbruch (Origin Plume):** Weiche, kurzzeitige Energieverdichtung rund um die Ursprungsmanifestation mit zentraler Kern-Aussparung, sodass der Manifestationskern jederzeit klar lesbar bleibt.
2. **Vorauseilende, verzweigte 3D-Filament-Ausläufer (`IMPULSE_FILAMENT_SHADER`):** Schnelle, spitz zulaufende Lichtbahnen mit leuchtender Frontspitze und weich abklingendem Schweif. Neben freien räumlichen Ausläufern in alle Richtungen werden gezielt verzweigte Energiearme in Richtung real gekoppelter Partner-Manifestationen ausgesendet.
3. **Nachfolgende volumetrische Nebelfront (`IMPULSE_NEBULA_FRONT_SHADER`):** Eine kameragerichtete sowie zwei schräg im Raum stehende, domain-gewarpte kosmische Nebelschichten (mit Grazing-Angle-Fade und striktem Randabfall vor `r = 0.94`), die ohne jede Ringkante wie eine lebendige kosmische Lichtwolke durch den Raum strömen.
4. **Mitgeführte Lichtfragment-Partikel (`MultiMeshInstance3D`):** Bis zu `34` gestreckte Energie-Funken (im `LOW`-LOD reduziert auf `14`), die in einem einzigen Draw-Call entlang der tatsächlichen Filament-Bahnen mitreisen.
5. **Kausale Zielreaktion (`spawn_target_reaction_flare`):** Sobald die räumliche Ausbreitungsfront die Distanz zu einer real gekoppelten Partner-Manifestation erreicht (`trigger_progress = clamp(d / (reach * 1.35), 0.18, 0.72)`), zündet am Ziel eine sanfte, lokale volumetrische Aufleucht- und Filamentreaktion – streng zeitlich verzögert und niemals als sofortiges Aufblinken oder Ringwelle.

---

## 3. Unterscheidung harmonischer vs. dissonanter Impulse

Die visuelle Signatur spiegelt unmittelbar das reale Ergebnis des Eingriffs wider:

| Impulsart | Farbpalette | Turbulenz & Struktur | Dauer |
|---|---|---|---|
| **Harmonisch / Resonanz stärkend** | Elektrisches Cyan → tiefes Kosmos-Violett → warmes Gold-Akzentlicht | Ruhige, fließende Nebelfront (`u_turbulence = 0.22`), geschwungene kohärente Filamente | `2,05 s` |
| **Dissonant / Resonanz schwächend** | Leuchtendes Magenta → tiefes Violett → unruhiges Rosé-Bernstein | Stark verwirbelte Front (`u_turbulence = 0.72`), stärker gekrümmte, unruhige Ausläufer | `2,35 s` |

---

## 4. Pausenverhalten, LOD & strikte Simulationstrennung

- **Pausen-Sicherheit:** `WorldView.set_paused_visuals(paused)` friert aktive Impulsausbreitungen sofort exakt in ihrer aktuellen Phase ein, sobald die Simulation pausiert wird, und setzt sie beim Fortsetzen nahtlos fort.
- **LOD-Skalierung:** Bei `LOD LOW` werden Nebelfront-Schichten (`3 → 2`), radiale Filamente (`10 → 6`) und Funken-Partikel (`34 → 14`) automatisch reduziert.
- **Keine Simulationsbeeinflussung:** `ImpulsePropagationRenderer` ist rein darstellend. Weder Ausbreitungsgeschwindigkeit noch Zielreaktions-Timing verändern Simulationswerte, Ticks, Resonanzstärken oder Energieflüsse.
