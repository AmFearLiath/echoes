# ECHOES – Manifestations- und Phänomentaxonomie (Visuelle Grundlage)

**Dokument:** Vollständige Bestandsaufnahme aller dokumentierten und technisch definierten Manifestationsarten in ECHOES  
**Version:** 1.0  
**Stand:** 08.12.2026  
**Verbindliche Quellen:** `docs/game-design/PHENOMENON_SYSTEM.md` (Abschnitt 5), `docs/game-design/SYSTEM_MODEL.md` (Abschnitt 7.2), `docs/game-design/FIRST_ECHO.md`, alle sieben `SIMULATION_WALKTHROUGH_*.md`, `data/definitions/manifestation_definitions.json`

---

## 1. Grundsatz: Zwei Ebenen der Taxonomie

ECHOES trennt strikt zwischen:

1. **Aktuell technisch implementierten Manifestations-Definitionen** (`data/definitions/manifestation_definitions.json`, aktiv in der spielbaren P0/P1/P1.1-Simulation).
2. **Den sieben offiziellen konzeptionellen Phänomenfamilien** aus `PHENOMENON_SYSTEM.md` (Abschnitt 5) und `SYSTEM_MODEL.md` (Abschnitt 7.2), die den langfristigen Entwicklungsrahmen bilden.

**Verbindliche Regel:** In P1.2 werden **keine neuen Manifestationstypen erfunden** und keine unfreigegebenen Simulationsmechaniken hinzugefügt. Alle visuellen Profile leiten sich ausschließlich aus den unten dokumentierten offiziellen Typen und ihren realen Eigenschaften ab.

---

## 2. Aktuell implementierte Manifestations-Definitionen (`manifestation_definitions.json`)

| Interne ID | Offizielle Bezeichnung (DE / EN) | Phänomenfamilie | Funktion im Universum | Charakteristische Eigenschaften | Typisches Verhalten & Beziehungen | Besondere Zustände | Bisherige Darstellung (P1.1) |
|---|---|---|---|---|---|---|---|
| `fixture_resonance_node` | **Resonanzknoten** / *Resonance Node* (`Energie-Struktur`) | **Resonanzphänomene** (`resonance_structure`) | Stabiler primärer Resonanz- und Energieanker im lokalen Raumkontext | Hohe Grundfrequenz (`0,732 Hz`), hohe Resonanz (`0,82`), hohe Kohärenz (`0,86`), großes Energiepotenzial (`120,0`), mittlere Stabilität (`0,78`) | Autonome harmonische Schwingung (`12 s` Periode), primäre Energiequelle gegenüber niedrigeren Potenzialen, starke gegenseitige Kopplung | `STATE_STABLE_ACTIVE`, `STATE_FLUCTUATING_ACTIVE`, `STATE_RESONANT_PEAK`, `STATE_PAUSED` | Leuchtender Plasmakern + 3 geometrische Torus-Ringe + Akkretionsscheibe *(zu ähnlich zu Atommodell)* |
| `fixture_harmonic_echo` | **Harmonisches Echo** / *Harmonic Echo* (`Resonanz-Echo`) | **Ursprüngliche Phänomene** (`origin_echo`) | Begleitende, phasenverschobene Echo-Manifestation im selben Raumkontext | Ruhigere Grundfrequenz (`0,618 Hz`), hohe Stabilität (`0,82`), geringeres Energiepotenzial (`74,0`), sanftere Intensität (`0,54`), Phase versetzt (`+1,35 rad`) | Phasenverschobene Eigenschwingung (`16 s` Periode), empfängt gerichtet Energie vom Resonanzknoten, reagiert empfindlich auf Frequenzabstimmungen | `STATE_STABLE_ACTIVE`, `STATE_FLUCTUATING_ACTIVE`, `STATE_RESONANT_PEAK`, `STATE_PAUSED` | Verkleinerte Kugel + 2 geometrische Torus-Ringe *(optisch fast nur verkleinerte Farbvariante des Resonanzknotens)* |

---

## 3. Die sieben offiziellen Phänomenfamilien (`PHENOMENON_SYSTEM.md`, Abschnitt 5)

| # | Profil-Schlüssel | Offizielle Phänomenfamilie | Beispiele laut Konzept | Funktion & Verhalten im Universum | Charakteristische Eigenschaften | Typische Beziehungen | Offene Designentscheidungen |
|---|---|---|---|---|---|---|---|
| 1 | `profile_origin_echo` | **Ursprüngliche Phänomene** | Verdichtete Echo-Impulse, elementare Frequenzmanifestationen, ursprüngliche Schwingungsstrukturen (`fixture_harmonic_echo`) | Erste unterscheidbare Veränderungen der Existenz; Ausgangspunkt früher Wechselwirkungen | Leicht, phasenverschoben, wellenartig, empfindlich auf Frequenzänderungen, nicht zwingend fest geformt | Frequenzkopplung mit Resonanzphänomenen, Energieaufnahme oder -weitergabe | Exakte physikalische Natur von THE FIRST ECHO bleibt bewusst offen (`FIRST_ECHO.md`) |
| 2 | `profile_resonance_structure` | **Resonanzphänomene** | Resonanzknoten, Resonanzwirbel, harmonische Strukturen, eigenständige Resonanzfelder (`fixture_resonance_node`, Walkthrough 1 & 2) | Bündeln, verstärken und modulieren Schwingungen; öffnen Kanäle für gerichtete Energieflüsse | Hohe Kohärenz, ausgeprägte Interferenzmuster, rhythmische Ausbreitung, stark gekoppelt | Wechselseitige Kopplung, Netzwerke (Walkthrough 5), Rückkopplung mit Energieflüssen | Übergang von Muster zu eigenständigem Phänomen bleibt qualitativ (4 Kriterien) |
| 3 | `profile_matter_formation` | **Materiephänomene** | Materiewolken, Kristallformationen, Materiecluster, „Wandernde Formation“ (Walkthrough 3) | Verdichtete, organisierte Existenz; verändert lokale Bedingungen auch ohne starke Resonanz | Dichte, Bindung, feste oder geschichtete Struktur, Trägheit, materielle Beständigkeit | Materie-Umgebung-Austausch, Synergie mit Resonanzgebilden (Walkthrough 4 „Grenzgeflecht“) | Konkrete Materieformeln und Materialklassen folgen erst in P2 (`MATTER_SYSTEM.md`) |
| 4 | `profile_stellar_phenomenon` | **Stellare Phänomene** | Sterne, stellare Energiequellen, Gravitationsphänomene | Großräumige Energie- und Strahlungszentren, prägen ganze Raumregionen | Sehr hohe Energieabgabe, Konvektion, gewaltige räumliche Ausdehnung, Gravitationswirkung | Großräumige Energiezufuhr, Prägung benachbarter Materie- und Lebensphänomene | Genaue Gravitations- und Sternlebenszyklusregeln sind noch offen |
| 5 | `profile_life_phenomenon` | **Lebensphänomene** | Einfache Lebensformen, organisierte Lebensgemeinschaften, autonome Evolutionssysteme | Selbstorganisierte, anpassungsfähige Existenz mit Wachstum, Stoffwechsel und Weitergabe | Organische Asymmetrie, Wachstum, Anpassungsfähigkeit, zelluläre oder symbiotische Struktur | Abhängigkeit von Energie/Materie, Koexistenz, ökologische Rückkopplungen | Biologische und nicht-biologische Ausprägungen erst in späteren Phasen (`EVOLUTION_AND_LIFE_SYSTEM.md`) |
| 6 | `profile_consciousness_phenomenon` | **Bewusstseinsphänomene** | Primitive Bewusstseinsformen, komplexe intelligente Entitäten, kollektive Bewusstseinsstrukturen | Verarbeiten Informationen, erkennen Muster und beeinflussen Resonanzen eigenständig | Hoher Organisationsgrad, vernetzte innere Struktur, zielgerichtete Signale, nicht-physische Präzision | Gezielte Beeinflussung von Resonanzmustern und anderen Phänomenen | Entstehungsschwellen und mögliche Bewusstseinsessenzen sind offen (`CONSCIOUSNESS_AND_INTELLIGENCE_SYSTEM.md`) |
| 7 | `profile_unknown_anomaly` | **Unbekannte Phänomene** | Neu entdeckte, noch unklassifizierte Manifestationen (`PHENOMENON_SYSTEM.md` 5.7) | Verkörpern das Mysterium des Universums; fordern Untersuchung und Entdeckung heraus | Fremdartig, gebrochene Symmetrie, räumliche Verzerrung, schwer einzuordnende Signatur | Unerwartete, aber intern regelbasierte Wechselwirkungen | Übergang von „Unbekannt“ zu erkannter Familie über das Wissenssystem |

---

## 4. Arbeitsnamen in den Simulation Walkthroughs (Abgrenzung)

Die Durchläufe 3–7 verwenden bewusst **Arbeitsnamen für konkrete Beispielinstanzen** (*Wandernde Formation*, *Grenzgeflecht*, *Resonanzgebilde A/C*, *Materielle Formation D*). Wie in den Walkthroughs ausdrücklich festgelegt, begründen diese Arbeitsnamen **keine zusätzlichen kanonischen Phänomenfamilien**, sondern ordnen sich den oben genannten sieben Familien zu.
