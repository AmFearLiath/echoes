# ECHOES – Ereignis-Chronik (Event Chronicle)

**Dokument:** Lebendige, kausal verknüpfte Universumshistorie  
**Grundlagen:** `SIMULATION_WALKTHROUGH_FRAGMENTATION_AND_IDENTITY.md`, `SIMULATION_WALKTHROUGH_FUSION_AND_TRANSFORMATION.md`, `PLAYER_INTERFACE_CONCEPT.md`  
**Zentrale Implementierung:** `src/gameplay/event_chronicle_system.gd`, `src/ui/hud_controller.gd`

---

## 1. Zweck der Chronik

Das Universum von ECHOES besitzt eine eigene Geschichte. Die Ereignis-Chronik dokumentiert bedeutungsvolle Wendepunkte – niemals bloßes Tick-Rauschen – und macht dem Spieler jederzeit nachvollziehbar:
- **Was ist passiert?** (Verständliche Spielersprache ohne interne Roh-IDs)
- **Wer oder was hat es ausgelöst?** (Klare Unterscheidung zwischen `[Autonom]`, `[Spieler]` und `[Erkenntnis]`)
- **Womit hängt es zusammen?** (Kausale Verknüpfung über `caused_by_event_id`)
- **Wo im Universum ist es geschehen?** (Direkter Klick auf einen Chronik-Eintrag fokussiert die betroffene Manifestation im 3D-Raum)

---

## 2. Erfasste Ereignistypen & Herkunftsklassifikation

| Kategorie | Ereignistypen | Herkunft (`origin`) |
|---|---|---|
| **Manifestationen** | `initialized`, `manifestation_condensed`, `sector_discovered` | `autonomous` / `player` |
| **Zustände** | `state_transition`, `resonance_shift` (gefiltert nach Signifikanz), `stability_warning` | `autonomous` |
| **Resonanz & Beziehungen** | `relationship_formed`, `relationship_strengthened`, `coupling_surge`, `relationship_weakened`, `relationship_dissolved` | `autonomous` (ggf. kausal verknüpft mit Spielereingriff) |
| **Energieflüsse** | `energy_flow_started`, `energy_flow_reversed`, `energy_flow_interrupted` | `autonomous` |
| **Spielerhandlungen** | `player_intervention`, `player_shaping`, `player_stabilization`, `experiment_completed` | `player` |
| **Erkenntnisse** | `insight_unlocked`, `analyzed`, `activity_unlocked` | `insight` |

---

## 3. Filter, Markierungen & Persistenz

- **Filter:** `Alle`, `Autonom`, `Spieler`, `Resonanz`, `Energie`, `Erkenntnisse`, `Markiert` – zusätzlich im Focus Panel automatisch auf die aktuell ausgewählte Manifestation gefiltert.
- **Lesezeichen (`bookmarked`):** Der Spieler kann besonders interessante Ereignisse mit einem Stern (`★`) markieren und später über den Filter *Markiert* gezielt wiederfinden.
- **Persistenz (SQLite Schema `v4`):** Sämtliche Chronik-Metadaten (`origin`, `category`, `caused_by_event_id`, `bookmarked`) werden verlustfrei gespeichert und beim Laden wiederhergestellt.
