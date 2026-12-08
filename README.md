# ECHOES – The Symphony of Creation

> **Jedes Universum ist eine Geschichte seiner eigenen Entstehung.**

ECHOES ist eine grafisch anspruchsvolle **Incremental-Sandbox-Simulation**, in der der Spieler ein lebendiges Universum erschafft, entdeckt und beobachtet.

Der Ursprung von ECHOES ist THE SILENCE: absolute Nichtexistenz. Ohne bekannten Auslöser entsteht spontan die erste Existenz. Ihre erste erkennbare Veränderung wird zum THE FIRST ECHO. Aus Echos, Frequenzen, Resonanzen, Energie, Materie und Bewusstsein entwickeln sich neue Formen der Existenz. Das Universum wartet nicht einfach auf Eingaben: Es entwickelt sich eigenständig anhand seiner Bedingungen und Wechselwirkungen.

ECHOES ist kein gewöhnliches Idle-Spiel, kein Städtebau-, Fabrik- oder Tycoon-Spiel. Es ist eine offene kosmische Schöpfungs-Sandbox, deren Systeme durch Experimente und emergente Wechselwirkungen immer neue Möglichkeiten hervorbringen.

## Projektstatus

**Aktuelle Phase:** P1.2 Extension – Cosmic Energy Fields, Volumetric Filaments & Dynamic Impulse Propagation implementiert, automatisiert getestet (`349/349` Tests, Exit Code `0`) und grafisch in Vulkan 1.4 Forward+ (`10/10` QA-Screenshots, `185,6 FPS` bei 50 und `80,1 FPS` bei 200 Manifestationen) überprüft  
**Implementierung:** Godot 4.7.2, vollständig ringfreie visuelle Sprache (`CosmicEnergyFieldRenderer` mit Quintic-Domain-Warping-Nebelschleiern, verzweigten 3D-Filamentnetzwerken und filamentgeführten `MultiMesh`-Partikelströmen für alle 7 offiziellen Phänomenfamilien), neue räumliche 5-Schichten-Impulsausbreitung (`ImpulsePropagationRenderer` inkl. Partner-Ausläufern, kausaler Zielreaktion und Pausen-Sync), artefaktfrei getrennte Schichten für Resonanzfeld und gold-cyanfarbenen gerichteten Energiefluss, organische Entstehungs-/Auflösungsübergänge, prozedurale kosmische Echtzeit-Klanglandschaft (`CosmicSoundscape` mit `♪`-Stummschalter in der TopBar), spielerorientiertes `FocusPanel`, `InsightSystem`, `ResonanceSystem` & `EnergyFlowSystem` (Nullsummen-Erhaltung), SQLite-Persistenz Schema `v3` (`godot-sqlite` v4.9 via `tools/install_godot_sqlite.ps1`)  
**Noch offen:** Menschliche Erstspieler-Abnahme (5-Minuten-Test) & reale Hörprüfung der prozeduralen Klanglandschaft; P2-Systeme (materielle Emergenz, weitere Activity-Bereiche, Multi-Slot-Speicherverwaltung)  
**Design-Grundlage:** [Game-Design-Fundament](docs/game-design/FOUNDATION.md)  
**Implementierungsstart:** [IMPLEMENTATION_START_GUIDE.md](docs/IMPLEMENTATION_START_GUIDE.md)  
**Konzeptabgleich und Dokumentationsübersicht:** [DESIGN_COHERENCE.md](docs/DESIGN_COHERENCE.md)  
**Visuelle Dokumentation:** [manifestation-visual-taxonomy.md](docs/visual/manifestation-visual-taxonomy.md) · [manifestation-visual-identity.md](docs/visual/manifestation-visual-identity.md) · [cosmic-energy-fields.md](docs/visual/cosmic-energy-fields.md) · [impulse-propagation-visualization.md](docs/visual/impulse-propagation-visualization.md) · [resonance-and-energy-visualization.md](docs/visual/resonance-and-energy-visualization.md) · [cosmic-rendering-architecture.md](docs/visual/cosmic-rendering-architecture.md)  
**Technische Berichte:** [P0](docs/technical/P0_TECHNICAL_ASSESSMENT.md) · [P1](docs/technical/P1_TECHNICAL_ARCHITECTURE.md) · [P1.1](docs/technical/P1_1_PLAYER_EXPERIENCE.md) · [P1.2](docs/technical/P1_2_VISUAL_IMPLEMENTATION.md) · [P1.2 Extension](docs/technical/P1_2_COSMIC_ENERGY_FIELDS.md)

Das Fundament dokumentiert die gemeinsam festgelegten Designentscheidungen, Leitprinzipien, das angestrebte Spielerlebnis und die Grenzen des Projekts. Die Zuständigkeiten der Fachkonzepte, verbindliche gemeinsame Regeln und der Umgang mit Überschneidungen sind in [DESIGN_COHERENCE.md](docs/DESIGN_COHERENCE.md) zusammengeführt. Der [Implementierungsstart-Leitfaden](docs/IMPLEMENTATION_START_GUIDE.md) grenzt den freigegebenen ersten Prototyp von späteren, noch auszuarbeitenden Systemen ab.

## Die fünf Säulen

1. **Schöpfung** – Kosmische Phänomene frei erschaffen, positionieren und beeinflussen.
2. **Entdeckung** – Durch Experimente mit Eigenschaften und Wechselwirkungen neue Ressourcen und Phänomene entdecken.
3. **Evolution** – Das Universum unter dem Einfluss des Spielers eigenständig entwickeln lassen.
4. **Emergenz** – Komplexe Ergebnisse aus nachvollziehbaren Regeln und Wechselwirkungen entstehen lassen.
5. **Incremental Progression** – Das Universum und seine Möglichkeiten erweitern, ohne einen einzigen Weg vorzuschreiben.

## Designphilosophie

> Wir erschaffen nicht einfach Ressourcen. Wir erschaffen die Bedingungen, unter denen neue Formen der Existenz möglich werden.

## Entwicklungsprinzipien

- Das 3D-Universum ist der eigentliche Spielraum und nicht bloß ein Hintergrund.
- Keine konventionellen Bauplätze, Fabriken oder starren Produktionsketten.
- Der Spieler ist eine schöpferische Präsenz und kein klassischer Avatar.
- Systeme sollen modular, erweiterbar und nachvollziehbar sein.
- Der visuelle Anspruch muss mit Skalierbarkeit und Performance vereinbar bleiben.
- Designentscheidungen müssen die offene Identität von ECHOES bewahren.

## Geplante Werkzeuge und Technologien

Als aktuelle Grundlage sind **Godot 4.7.2** für das Spiel, **Blender 4.2.3 LTS** für 3D-Assets und **Google Antigravity mit Gemini Neon** als Entwicklungsumgebung vorgesehen. Dies beschreibt den derzeitigen Projektstand und noch keine abgeschlossene technische Architektur.

---

*Dieses Repository ist die zentrale Dokumentationsquelle für Design und Entwicklung von ECHOES.*
