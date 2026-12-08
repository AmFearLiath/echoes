# ECHOES – Visuelle Identitätsmatrix & Bildsprache (P1.2)

**Dokument:** Visuelle Konzeptmatrix, Abkehr von der Atommodell-Optik und zustandsabhängige Kanalzuordnung  
**Version:** 1.0  
**Stand:** 08.12.2026  
**Grundlage:** [manifestation-visual-taxonomy.md](manifestation-visual-taxonomy.md)

---

## 1. Leitprinzip: Abkehr von der Atommodell-Optik

In P0–P1.1 teilten alle Manifestationen denselben Grundaufbau (*leuchtende Kugel + 2–3 geschlossene Torus-Ringe*). Dadurch wirkten unterschiedliche Phänomenarten lediglich wie Farb- und Größenvarianten eines klassischen Atommodells.

**P1.2 bricht diese Monotonie vollständig auf:**
- **Keine universellen geschlossenen Atomringe mehr.**
- Jede der sieben offiziellen Phänomenfamilien erhält eine eigene **Silhouette**, ein eigenes **Material-/Shader-Profil**, eine eigene **Strukturgeometrie** und ein eigenes **Bewegungsverhalten**.
- Auch **ohne Farbe, Namen oder Zahlen** sind die Typen anhand ihrer Form und Bewegung sofort unterscheidbar.

---

## 2. Visuelle Konzeptmatrix aller sieben Phänomenfamilien

| Profil-ID | Familie (Aktive Zuordnung) | Unverwechselbare Silhouette | Struktur statt Atomringen | Material & Shader | Eigenständiges Bewegungsverhalten | Lichtcharakteristik |
|---|---|---|---|---|---|---|
| `profile_resonance_structure` | **Resonanzphänomene** (`fixture_resonance_node`) | **Monumentaler polyedrischer Resonanz-Anker:** Facettierter Obsidian-Quarz-Kristallkern (Oktaeder/Ikosaeder-Prismen) mit glühenden Plasmarissen | **3 asymmetrisch offene magnetische Energiebögen** (Halbmond-Sicheln) + schwebende Resonanz-Obelisken + stehende Interferenz-Wellenebene *(keine geschlossenen Ringe)* | Dunkles metallisches Obsidian-Material + 3D-fBM-Sternfeuer-Plasma in Frakturen + Interferenz-Wellen-Shader | Würdevolles, geerdetes Struktur-Atmen + gegenläufige Präzession der Energiebögen + radiale Stehwellen-Pulse synchron zu `frequency_hz` | Tiefes inneres Cyan-Violett-Licht + scharfe Reflexe auf Kristallkanten + ruhiger Interferenzschein |
| `profile_origin_echo` | **Ursprüngliche Phänomene** (`fixture_harmonic_echo`) | **Schwerelose wellenförmige Lichtmembran:** Organisch geschwungene, halbdurchscheinende Welle ohne massiven Festkern | **Null Ringe!** Stattdessen **zwei offene kalligrafische Spiral-Lichtbänder** (fließende Echo-Schleppen) + schwebende Phasen-Funkenwolke | Transparenter, flüssig-leuchtender Wellenmembran-Shader (Vertex-Undulation + Fresnel-Wellenbänder) + additiver Lichtband-Shader | Schwereloses, flüssiges Wogen, sanftes Dehnen & Zusammenziehen, elegante Spiral-Drift der Echo-Bänder | Weiches, ätherisches Violett-Türkis-Leuchten ohne harte Kanten, sanfte Phasen-Wellen |
| `profile_matter_formation` | **Materiephänomene** *(Showcase / P2-ready)* | **Asymmetrischer mineralischer Akkretions-Monolith:** Verbund aus 7 unregelmäßig verschachtelten, kantigen Basalt-/Kristall-Fragmenten | **Keine Ringe!** Umkreist von **abgelösten, langsam driftenden Gesteins- und Kristallsplittern** + matter Staubschleier | Schweres, raues, anisotropes Obsidian-Basalt-Material mit feinen glühenden Mineraladern (PBR + geringe Emission) | Träge, massereiche Eigenrotation; Fragmente driften schwerfällig mit minimaler Vibration – strahlt Dichte und Masse aus | Gedämpftes inneres Bernstein-/Kupfer-Glimmen aus tiefen Gesteinsspalten, kaum äußerer Bloom |
| `profile_stellar_phenomenon` | **Stellare Phänomene** *(Showcase / P2-ready)* | **Turbulente konvektive Sternen-Photosphäre** mit dramatischen **koronalen Plasma-Protuberanzen** | **Asymmetrische koronale Plasma-Bögen (Flares)** + weit ausladende, wirbelnde galaktische Akkretionsscheibe | Hochkontrastiger 3D-fBM-Konvektions-Granulations-Shader (Gold-Weiß-Orange-Karmesin) + volumetrischer Korona-Shader | Kochende Oberflächenkonvektion, rhythmisch aufsteigende Sonnen-Protuberanzen, kraftvolle Spiralströmung | Intensives warmes Sternenlicht mit weiter räumlicher Ausleuchtung und sanfter Korona |
| `profile_life_phenomenon` | **Lebensphänomene** *(Showcase / P2-ready)* | **Biolumineszente organische Zellkolonie:** Asymmetrische, weich verbundene Membrankapseln mit verzweigten symbiotischen Tentakeln/Fäden | **Organische geschwungene Wachstumstriebe & Sporen-Cluster** (vollständig biologisch/nicht-geometrisch) | Transluzenter Zytoplasma-Biolumineszenz-Shader (Smaragd-Türkis-Violett) mit innerem Zellkern-Schimmer | Langsames organisches Atmen, wellenförmiges Wiegen der Tentakel, aufsteigende biolumineszente Sporen | Sanftes, pulsierendes Bio-Leuchten aus dem Inneren der Zellkörper |
| `profile_consciousness_phenomenon` | **Bewusstseinsphänomene** *(Showcase / P2-ready)* | **Schwebende neuronale Lichtkonstellation:** Präzise angeordnete schwebende Kristall-Polyeder ohne zentralen Materieklumpen | **Verknüpfte synaptische Lichtfäden** zwischen 7 schwebenden Knotenpunkten + feine geometrische Wahrnehmungsebenen | Hochreines, irisierendes Glas-/Lichtgitter-Material (Silber-Cyan-Gold) mit raschen Signalimpulsen entlang der Kanten | Präzise, schwerelose Schwebe-Choreografie; synchronisierte Gedanken-Lichtimpulse laufen durch das Netz | Klares, fokussiertes Signallicht mit scharfen Impulsspitzen und minimalem Nebel |
| `profile_unknown_anomaly` | **Unbekannte Phänomene** *(Showcase / P2-ready)* | **Gebrochene Singularitäts-Anomalie:** Invertierter dunkler Ereigniskern, umgeben von versetzten, schräg gekippten Raumverzerrungs-Scherben | **Asymmetrisch versetzte, diskontinuierliche Raumzeit-Fragmente** + verzerrter Linsen-Horizont | Dunkler Absorptionskern mit scharfem invertiertem Fresnel-Rand (Tiefschwarz → Elektrisches Magenta/Eisweiß) + Glitch-/Phasensprung-Shader | Unstete, fremdartige Phasen-Verschiebungen, plötzliche kleine Orientierungssprünge und asymmetrisches Atmen | Kontrastreicher Lichtsaum um einen lichtschluckenden Kern – sofort als fremdartige Anomalie erkennbar |

---

## 3. Strikte Kanalzuordnung für Zustände & Simulationswerte (Aufgabe E)

Damit nicht alle Eigenschaften gleichzeitig nur „Helligkeit“ verändern, steuert jede Simulationsgröße einen **eigenen, eindeutig lesbaren visuellen Kanal**:

| Simulationsgröße | Primärer visueller Kanal | Verhalten bei niedrigen vs. hohen Werten |
|---|---|---|
| **Frequenz (`frequency_hz`)** | **Zeitlicher Rhythmus & Takt** | Niedrig → langsame, meditative Bewegung & ruhige Wellen; Hoch → schnelle interne Pulsation, raschere Plasma-/Strukturbewegung |
| **Resonanz (`resonance`)** | **Ausdehnung & Kohärenz der Resonanzfelder** | Niedrig → zurückgezogene, enge Struktur; Hoch → weit gespannte, leuchtend synchronisierte Interferenzfelder & stärkere Kopplungssignatur |
| **Stabilität (`stability`)** | **Geometrische Ruhe vs. Verformung / Fragmentierung** | Hoch (`>= 0,75`) → ruhige, geschlossene, stabile Silhouette; Niedrig (`< 0,65`) → spürbare unruhige Verformung, leichtes Auswandern der Fragmente/Strukturen und unregelmäßige Jitter-Schwingung |
| **Intensität (`intensity`)** | **Lichtausbreitung, Emission & Partikelaktivität** | Niedrig → gedämpfte Emission, kleine Lichtreichweite; Hoch → kraftvolle innere Strahlkraft, größerer Lichtradius und lebendigere Partikelaktivität |
| **Kohärenz (`coherence`)** | **Ordnung & Synchronisation der Teilbewegungen** | Hoch (`>= 0,80`) → harmonisch ausgerichtete, synchronisierte Bahnen; Niedrig (`< 0,60`) → phasenversetzte, unregelmäßige, stärker gestreute Teilbewegungen |
| **Energiepotenzial (`energy_potential`)** | **Innere Energiedichte & Kernfüllung** | Niedrig → kühleres, zurückhaltenderes Kernvolumen; Hoch → dichtere, energiereiche Kernfüllung und kräftigere Quell-Ausstrahlung |

---

## 4. Visuelle Trennung: Resonanz vs. Energiefluss (Aufgabe F)

Resonanz (Wechselwirkung/Gleichklang) und Energiefluss (gerichtete Übertragung von Potenzial) werden in **zwei getrennten, klar unterscheidbaren visuellen Schichten** gerendert:

1. **Resonanz-Schicht (`ResonanceFieldLayer`):**
   - Breites, sanft atmendes **stehendes Interferenz-Wellenfeld** zwischen gekoppelten Manifestationen (rhythmische stehende Knotenpunkte und stehende Wellenbänder ohne Transportrichtung).
   - Farbe & Ruhe spiegeln `harmony` und `strength` wider: ruhige symmetrische Cyan-Gold-Stehwellen bei starker Harmonie; unruhige, flackernde Violett-Magenta-Interferenz bei Dissonanz/Abschwächung.
2. **Energiefluss-Schicht (`EnergyTransferLayer`):**
   - Schlanker, scharf fokussierter **gerichteter Strom** mit klar erkennbarer Bewegungsrichtung (`Quelle → Ziel`): laufende leuchtende Energie-Kometen, gerichtete Strömungsbänder und ein feiner Energie-Empfangs-Impuls am Ziel.
   - Verschwindet vollständig, wenn `flow_state != "active"` (z. B. im Gleichgewicht oder unterbrochen) – sodass der Spieler **auf einen Blick** erkennt: *„Hier besteht Resonanz, aber gerade fließt keine Energie“* vs. *„Hier strömt Energie aktiv von A nach B!“*
