# ECHOES – Visuelle Trennung: Resonanz, Energiefluss und Impulse

**Phase:** P1.2 Extension  
**Zentrale Implementierung:** `src/world/energy_flow_visual.gd`, `src/world/impulse_propagation_renderer.gd`

---

## 1. Drei klar getrennte visuelle Phänomenklassen

Ein zentrales Ziel der visuellen Sprache von ECHOES ist, dass ein Spieler ohne Text-Erklärung auf den ersten Blick unterscheiden kann, **was** zwischen zwei Manifestationen geschieht:

| Phänomenklasse | Simulationsquelle | Visuelle Formsprache | Bewegung | Farbsignatur |
|---|---|---|---|---|
| **1. Resonanzwechselwirkung** | `UniverseState.relationships` | Weiches, überlagertes kosmisches Nebel- und Interferenzfeld aus 3 gekreuzten Ebenen (`RESONANCE_FIELD_SHADER`) | **Stehend / atmend** – harmonische Interferenzknoten ohne Transportrichtung | Tiefes Violett-Indigo & Cyan (bei Dissonanz unruhig flackerndes Magenta) |
| **2. Aktiver Energiefluss** | `UniverseState.energy_flows` (`state == "active"`, `rate_per_sec > 0.01`) | 3 verflochtene Plasma-Ströme (`ENERGY_STREAM_SHADER`) + `18` gerichtete Kometen-Partikel (`MultiMesh`) | **Klar gerichtet** von `source_id → target_id`; Tempo proportional zu `rate_per_sec` | Warmes leuchtendes Gold-Bernstein mit hellen Cyan-Spitzen |
| **3. Kosmischer Impuls** | Spieler-Eingriff (`tune_manifestation_frequency`) | Räumlich expandierende Nebelfront + weit verzweigte 3D-Filamente + kausale Zielreaktion (`ImpulsePropagationRenderer`) | **Transiente räumliche Ausbreitung** vom Ursprung in den Raum & zu Partnern | Cyan-Violett-Gold (harmonisch) bzw. Magenta-Violett-Rosé (dissonant) |

---

## 2. Verhalten im energetischen Gleichgewicht vs. Energiegefälle

- **Energetisches Gleichgewicht (`rate_per_sec ≈ 0` / `state != "active"`):** Die Energiefluss-Schicht (`EnergyTransferLayer`) wird automatisch vollständig ausgeblendet. Sichtbar bleibt ausschließlich das ruhige, stehende Resonanz-Nebelfeld (`ResonanceFieldLayer`).
- **Aktives Energiegefälle (`EnergyFlowSystem` aktiv):** Über dem stehenden Resonanzfeld zeichnen sich deutlich die warmen gold-cyanfarbenen, verflochtenen Energieströme und gerichteten Kometenfunken ab, die unmissverständlich die reale Flussrichtung (`Quelle → Ziel`) zeigen.

---

## 3. Qualitätssicherung gegen Ebenen- und Schnittartefakte

Die Resonanz-Nebelschicht (`RESONANCE_FIELD_SHADER`) nutzt drei gezielte Verfahren für eine vollständig organische Einbettung in den Raum:
1. **Quintisches Rauschen** verhindert Gitter- oder Blockstrukturen im Nebel.
2. **Strikter Quer-Randabfall (`cross_fade`)** erreicht bereits bei `86 %` der Ebenenbreite exakt `0.0`, sodass niemals rechteckige Quad-Kanten über oder unter einer Resonanzbrücke sichtbar werden.
3. **Grazing-Angle-Fade (`smoothstep(0.16, 0.56, ndotv)`)** blendet Ebenen bei streifendem Blickwinkel weich aus.

---

## 4. Entstehungs- und Auflösungsübergänge von Beziehungen

- Neu entstehende Resonanzbeziehungen blenden ihre Nebel- und Energiefluss-Schichten weich über `0,90 s` ein (`u_transition: 0.05 → 1.0`).
- Aufgelöste Beziehungen werden nicht abrupt abgeschnitten, sondern lösen sich über `0,85 s` sanft in den Raum auf, bevor ihre 3D-Knoten entfernt werden.
