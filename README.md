# ECHOES – The Symphony of Creation

> **Jedes Universum ist eine Geschichte seiner eigenen Entstehung.**

ECHOES ist eine grafisch anspruchsvolle **Incremental-Sandbox-Simulation**, in der der Spieler ein lebendiges Universum erschafft, entdeckt und beobachtet.

Der Ursprung von ECHOES ist THE SILENCE: absolute Nichtexistenz. Ohne bekannten Auslöser entsteht spontan die erste Existenz. Ihre erste erkennbare Veränderung wird zum THE FIRST ECHO. Aus Echos, Frequenzen, Resonanzen, Energie, Materie und Bewusstsein entwickeln sich neue Formen der Existenz. Das Universum wartet nicht einfach auf Eingaben: Es entwickelt sich eigenständig anhand seiner Bedingungen und Wechselwirkungen.

ECHOES ist kein gewöhnliches Idle-Spiel, kein Städtebau-, Fabrik- oder Tycoon-Spiel. Es ist eine offene kosmische Schöpfungs-Sandbox, deren Systeme durch Experimente und emergente Wechselwirkungen immer neue Möglichkeiten hervorbringen.

## Projektstatus

**Aktuelle Phase:** P1.2 – Cosmic Visual Identity & Immersion implementiert, automatisiert getestet (`332/332` Tests, Exit Code `0`) und grafisch in Vulkan 1.4 Forward+ (`145+ FPS` bei 200 Manifestationen) überprüft  
**Implementierung:** Godot 4.7.2, modulares `ManifestationVisualIdentitySystem` mit 7 eigenständigen 3D-Profilen für alle offiziellen Phänomenfamilien ohne klassische Atommodell-Ringe (aktiv im Spiel: `profile_resonance_structure` & `profile_origin_echo`; alle 7 Familien in der internen Testumgebung `tools/run_visual_showcase.gd`), strikte 6-Kanal-Zustandsbindung, getrennte visuelle Schichten für Resonanzfeld und gerichteten Energiefluss, 3-stufiges LOD, spielerorientiertes `FocusPanel` (Spieleransicht vs. Technische Details), `InsightSystem`, `ResonanceSystem` & `EnergyFlowSystem` (Nullsummen-Erhaltung), SQLite-Persistenz Schema `v3` (`godot-sqlite` v4.9 via `tools/install_godot_sqlite.ps1`)  
**Noch offen:** Menschliche Erstspieler-Abnahme (5-Minuten-Test); P2-Systeme (materielle Emergenz, weitere Activity-Bereiche, Multi-Slot-Speicherverwaltung, prozedurales Audio)  
**Design-Grundlage:** [Game-Design-Fundament](docs/game-design/FOUNDATION.md)  
**Implementierungsstart:** [IMPLEMENTATION_START_GUIDE.md](docs/IMPLEMENTATION_START_GUIDE.md)  
**Konzeptabgleich und Dokumentationsübersicht:** [DESIGN_COHERENCE.md](docs/DESIGN_COHERENCE.md)  
**Manifestationstaxonomie & Visuelle Identität:** [manifestation-visual-taxonomy.md](docs/visual/manifestation-visual-taxonomy.md) · [manifestation-visual-identity.md](docs/visual/manifestation-visual-identity.md) · [cosmic-rendering-architecture.md](docs/visual/cosmic-rendering-architecture.md)  
**Technische Berichte:** [P0](docs/technical/P0_TECHNICAL_ASSESSMENT.md) · [P1](docs/technical/P1_TECHNICAL_ARCHITECTURE.md) · [P1.1](docs/technical/P1_1_PLAYER_EXPERIENCE.md) · [P1.2](docs/technical/P1_2_VISUAL_IMPLEMENTATION.md)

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
