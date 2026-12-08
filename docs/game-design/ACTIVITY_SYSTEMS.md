# ECHOES – Die sieben Aktivitätsbereiche (Activity Systems)

**Dokument:** Funktionale Ausgestaltung, Freischaltung und Zusammenspiel aller 7 Aktivitätsbereiche  
**Grundlagen:** `PLAYER_CAPABILITIES.md`, `PLAYER_INTERACTION_MODEL.md`, `UI-Reference.png`  
**Zentrale Implementierung:** `src/gameplay/activity_progression_system.gd`, `src/ui/activity_bar.gd`, `src/ui/activity_workspace_panel.gd`

---

## 1. Grundsatz: Sieben verbindliche Bereiche, null Platzhalter

Die sieben Aktivitätsbereiche bleiben exakt in ihrer verbindlichen Reihenfolge und Benennung gemäß `UI-Reference.png` erhalten. Jeder Bereich besitzt in P1.3 eine reale, an die Simulation gebundene Gameplay-Funktion sowie eine transparente Freischaltbedingung, die dem Spieler bei gesperrtem Zustand klar erklärt wird.

---

## 2. Übersicht aller sieben Aktivitätsbereiche

| # | Bereich | Freischaltbedingung | Reale P1.3-Gameplay-Funktion |
|---|---|---|---|
| 1 | **Beobachten (`observe`)** | Von Beginn an verfügbar | **Beobachtungs-Radar:** Zeigt den Zustand aller bekannten Manifestationen, hebt autonome Veränderungen hervor, ermöglicht das Markieren interessanter Phänomene (`★`) und direkten Kamerasprung zu jedem Objekt. |
| 2 | **Untersuchen (`investigate`)** | Von Beginn an verfügbar | **Vertiefte Analyse:** Deckt verborgene innere Eigenschaften (`Stabilität`, `Kohärenz`, `Energiepotenzial`) auf, schaltet detaillierte Prozess- und Beziehungsanalysen im Focus Panel frei und vergleicht Frequenzprofile. |
| 3 | **Experimentieren (`experiment`)** | `insight_first_observation` + `insight_first_resonance` | **Kontrolliertes Experimentierlabor (`ExperimentSystem`):** Auswahl von Subjekt & Vergleichspartner, Hypothesenwahl (Verstärkung / Grenze / Energiefluss), Vorher-Snapshot, realer Impuls und kausale Vorher-/Nachher-Auswertung mit dauerhaftem Versuchsprotokoll. |
| 4 | **Beeinflussen (`influence`)** | `insight_first_observation` (in direkter Simulation stets verifizierbar) | **Gezielte Frequenz- & Impulssteuerung:** Stufenlose Frequenzabstimmung mit ehrlicher Harmonie-Erwartungsvorschau, räumlicher 5-Schichten-Impulsausbreitung und kausaler Partnerreaktion. |
| 5 | **Gestalten (`shape`)** | `insight_harmonic_amplification` oder `insight_controlled_experiment` | **Kosmische Resonanzgestaltung:** (a) *Harmonische Kopplungs-Ausrichtung* zweier Manifestationen zur Anbahnung einer realen Resonanzbrücke; (b) *Energieerhaltende Kondensation* einer neuen Resonanz-Manifestation aus realem Energieüberschuss einer Spender-Manifestation (exakte Nullsummen-Erhaltung!). |
| 6 | **Erhalten (`sustain`)** | `insight_resonance_boundary` oder instabile Manifestation (`stability < 0.75`) oder `>= 3` Erkenntnisse | **Struktur- & Stabilitätsbewahrung:** Echtzeit-Überwachung gefährdeter Manifestationen und schwächelnder Bindungen sowie gezielte *Harmonische Stabilisierung* (dämpft Frequenzdrift & stärkt Kohärenz/Stabilität innerhalb der Simulationsregeln ohne Energie zu erzeugen). |
| 7 | **Erweitern (`expand`)** | `>= 4` Erkenntnisse oder aktive Gestaltung/Stabilisierung (`insight_harmonic_shaping` / `insight_structural_preservation`) | **Horizont-Erweiterung:** Erschließt äußere kosmische Sektoren und entdeckt dort bereits autonom entstandene Phänomenfamilien (`Materie-Formation`, `Stellare Glut`, `Gravitations-Anomalie`) inklusive weicher Emergenz-Animation und eigener Energiefeld-Identität. |

---

## 3. Abgrenzung späterer P2-Vertiefungen

Folgende langfristige Ausbaustufen bleiben bewusst späteren Phasen (P1.4 / P2) vorbehalten und werden nicht als fertige Features vorgetäuscht:
- Freies 3D-Verschieben von Manifestationen per Drag-and-Drop im Raum.
- Vollständige Materie-Verdichtungsketten, Lebens- und Bewusstseins-Evolution (`EVOLUTION_AND_LIFE_SYSTEM.md`).
- Autonome Multiversums-Übergänge (`MULTIVERSE.md`).
