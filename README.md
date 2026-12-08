# ECHOES – The Symphony of Creation

> **Jedes Universum ist eine Geschichte seiner eigenen Entstehung.**

ECHOES ist eine grafisch anspruchsvolle **Incremental-Sandbox-Simulation**, in der der Spieler ein lebendiges Universum erschafft, entdeckt und beobachtet.

Der Ursprung von ECHOES ist THE SILENCE: absolute Nichtexistenz. Ohne bekannten Auslöser entsteht spontan die erste Existenz. Ihre erste erkennbare Veränderung wird zum THE FIRST ECHO. Aus Echos, Frequenzen, Resonanzen, Energie, Materie und Bewusstsein entwickeln sich neue Formen der Existenz. Das Universum wartet nicht einfach auf Eingaben: Es entwickelt sich eigenständig anhand seiner Bedingungen und Wechselwirkungen.

ECHOES ist kein gewöhnliches Idle-Spiel, kein Städtebau-, Fabrik- oder Tycoon-Spiel. Es ist eine offene kosmische Schöpfungs-Sandbox, deren Systeme durch Experimente und emergente Wechselwirkungen immer neue Möglichkeiten hervorbringen.

## Projektstatus

**Aktuelle Phase:** Gameplay-Revolution & Neue Spieleroberfläche (auf Basis von P1.3) implementiert, automatisiert getestet (`479/479` Tests, Exit Code `0`) und grafisch in Vulkan 1.4 Forward+ (`88,6–91,7 FPS` bei 5 Phänomenfamilien + vollständiger neuer Glas-HUD, `1600×900` & `1280×720` überlappungsfrei geprüft) verifiziert  
**Implementierung:** Godot 4.7.2, vollständig neu gestaltete kosmische Spieleroberfläche gemäß neuer visueller Referenz: kompakte Hauptnavigation (*Kosmische Reise*, *Entdeckungen*, *Archiv*, *Ziele*, Hilfe `?`, Einstellungen `⚙`, Multi-Slot-Spielstände `☁`), dynamische Zielanzeige oben links (`GoalSystem` / `GoalTrackerPanel` mit 10-schrittiger erster Spielphase), 3D-projiziertes radiales 5-Aktionen-Kontextmenü direkt um ausgewählte Manifestationen & schwebende `Resonanzverbindung`-Plaketten (`WorldOverlayLayer`), spielerorientiertes `FocusPanel` (kosmisches Portrait-Banner, qualitative Zustands-Pills, direkte Interaktionen, 3-stufige *Beobachtung* & optionale Expertenansicht), 7-Slot-Werkzeugleiste (`ToolSystem` / `ToolBar`: *Resonanzscanner*, *Energieimpuls*, *Verbindungsgenerator*, *Stabilisator*, *Manipulator* + 2 freischaltbare Plätze mit typabhängigen Reaktionen & Nullsummen-Erhaltung), alle 7 Aktivitätsbereiche mit prozeduralen Vektor-Icons (`CosmicIcon`), Zeitsteuerung & Gesamtfortschritt (`StatusStrip`), `Shift`-Schnellflug, ringfreie kosmische Energiefelder (5 spielbare Phänomenfamilien), SQLite-Persistenz Schema `v4`, reale Nutzereinstellungen, prozedurale Klanglandschaft und vollständige DE/EN-Lokalisierung  
**Noch offen:** Menschlicher Erstspieler-Durchlauf (5–15-Minuten-Spieltest) & reale Hörprüfung der Klanglandschaft; P2-Systeme (freie 3D-Drag-and-Drop-Platzierung beim Gestalten, spielerische Langzeit-Fusion/Fragmentierung, biologische & bewusste Emergenz, Controller-Navigation)  
**Design-Grundlage:** [Game-Design-Fundament](docs/game-design/FOUNDATION.md)  
**P1.3 Gameplay-Dokumentation:** [Core Gameplay Loop](docs/game-design/CORE_GAMEPLAY_LOOP.md) · [Player Journey](docs/game-design/PLAYER_JOURNEY.md) · [Progression & Discovery](docs/game-design/PROGRESSION_AND_DISCOVERY.md) · [Tutorial & Onboarding](docs/game-design/TUTORIAL_AND_ONBOARDING.md) · [Activity Systems](docs/game-design/ACTIVITY_SYSTEMS.md) · [Event Chronicle](docs/game-design/EVENT_CHRONICLE.md)  
**Implementierungsstart:** [IMPLEMENTATION_START_GUIDE.md](docs/IMPLEMENTATION_START_GUIDE.md)  
**Konzeptabgleich und Dokumentationsübersicht:** [DESIGN_COHERENCE.md](docs/DESIGN_COHERENCE.md)  
**Visuelle Dokumentation:** [manifestation-visual-taxonomy.md](docs/visual/manifestation-visual-taxonomy.md) · [manifestation-visual-identity.md](docs/visual/manifestation-visual-identity.md) · [cosmic-energy-fields.md](docs/visual/cosmic-energy-fields.md) · [impulse-propagation-visualization.md](docs/visual/impulse-propagation-visualization.md) · [resonance-and-energy-visualization.md](docs/visual/resonance-and-energy-visualization.md) · [cosmic-rendering-architecture.md](docs/visual/cosmic-rendering-architecture.md)  
**Technische Berichte:** [P0](docs/technical/P0_TECHNICAL_ASSESSMENT.md) · [P1](docs/technical/P1_TECHNICAL_ARCHITECTURE.md) · [P1.1](docs/technical/P1_1_PLAYER_EXPERIENCE.md) · [P1.2](docs/technical/P1_2_VISUAL_IMPLEMENTATION.md) · [P1.2 Extension](docs/technical/P1_2_COSMIC_ENERGY_FIELDS.md) · [P1.3 Plan](docs/technical/P1_3_IMPLEMENTATION_PLAN.md) · [P1.3 Bewertung](docs/technical/P1_3_IMPLEMENTATION_ASSESSMENT.md)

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
