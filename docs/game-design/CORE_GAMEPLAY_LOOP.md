# ECHOES – Core Gameplay Loop (P1.3)

**Dokument:** Konkretisierung des spielbaren Kernkreislaufs auf Basis der realen Simulation  
**Grundlagen:** `FOUNDATION.md`, `GAMEPLAY.md`, `PLAYER_INTERACTION_MODEL.md`, `SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md`, `SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md`  
**Status:** Verbindliche Implementierungsgrundlage für P1.3

---

## 1. Leitprinzip: Simulation als Quelle der Wahrheit

Der Core Game Loop von ECHOES entsteht unmittelbar aus den vorhandenen Simulationssystemen (`ResonanceSystem`, `EnergyFlowSystem`, `AutonomousResonanceProcess`). Das Universum läuft eigenständig weiter – auch ohne Spielereingaben. Der Spieler ist kein allmächtiger Manager, sondern ein **Observer und Resonator**, der Zusammenhänge wahrnimmt, überprüft und gezielt Bedingungen mitgestaltet.

---

## 2. Der zusammenhängende 11-Schritte-Gameplay-Kreislauf

Der abstrakte Rahmen **Observe → Discover → Influence → Evolve → Expand** aus `GAMEPLAY.md` wird in P1.3 als spielbarer, zirkulärer Kreislauf umgesetzt:

```mermaid
flowchart LR
    A["1. Beobachten<br/>Autonome Dynamik wahrnehmen"] --> B["2. Auffaelligkeit entdecken<br/>Manifestation oder Wandel markieren"]
    B --> C["3. Untersuchen<br/>Verborgene Eigenschaften aufdecken"]
    C --> D["4. Zusammenhaenge erkennen<br/>Resonanz & Energiefluss analysieren"]
    D --> E["5. Hypothese bilden<br/>Offene Forschungsfrage formulieren"]
    E --> F["6. Experimentieren<br/>Kontrollierten Test durchfuehren"]
    F --> G["7. Auswerten<br/>Vorher/Nachher real vergleichen"]
    G --> H["8. Gezielt beeinflussen<br/>Frequenz, Impuls & Ausrichtung"]
    H --> I["9. Reaktion & Chronik<br/>Kausale Folgen & Erkenntnis"]
    I --> J["10. Gestalten & Erhalten<br/>Strukturen aufbauen & stabilisieren"]
    J --> K["11. Erweitern<br/>Neue Sektoren & Familien erschliessen"]
    K --> A
```

### Verbindende Mechaniken zwischen den Schritten
- **Keine isolierten Menüs:** Jede Tätigkeit speist die nächste. Eine *Beobachtung* führt zur *Untersuchung*; eine *Untersuchung* enthüllt tiefere Eigenschaften und schaltet *Beeinflussen* sowie *Experimentieren* frei; bestätigte *Experimente* und *Erkenntnisse* erschließen *Gestalten*, *Erhalten* und *Erweitern*.
- **Echte Konsequenzen statt Scheinbelohnungen:** Nicht jede Aktion muss sofort Punkte auslösen. Auch ein widerlegtes Experiment (z. B. das Aufbrechen einer Bindung unter Dissonanz) erzeugt eine reale Erkenntnis (`insight_resonance_boundary`) und wird dauerhaft in der Chronik dokumentiert.
- **Reine Beobachtung bleibt gleichwertig:** Das Universum erzeugt autonome Zustandsübergänge, Resonanzverschiebungen und Energieflüsse (`insight_autonomous_rhythm`), die auch ohne aktive Eingriffe erforschbar sind.

---

## 3. Abgrenzung (Was der Loop ausdrücklich vermeidet)

- Keine künstlichen Erfahrungspunkte (XP) oder Stufenbalken.
- Keine klassischen Bauplätze, Fabriken oder linearen Produktionsketten.
- Keine erfundenen Ressourcen ohne Verankerung im Nullsummen-`EnergyFlowSystem`.
- Keine geskripteten Scheinreaktionen: Jede Vorher-/Nachher-Auswertung stammt aus echten Simulationsticks.
