# ECHOES – Fortschritt, Erkenntnisse & Forschungsfragen

**Dokument:** Konkretes Erkenntnis-, Entdeckungs- und Zielsystem für P1.3  
**Grundlagen:** `DISCOVERY_AND_KNOWLEDGE_SYSTEM.md`, `GAMEPLAY.md`, `SYSTEM_MODEL.md`  
**Zentrale Implementierung:** `src/simulation/insight_system.gd`, `src/gameplay/research_question_system.gd`, `src/gameplay/activity_progression_system.gd`

---

## 1. Erkenntnissystem mit realem Wissensstatus

Jede Erkenntnis in ECHOES ist fest an ein nachvollziehbares Simulations- oder Untersuchungsereignis gebunden und wird dauerhaft im SQLite-Spielstand (Schema `v4`) gespeichert.

### 1.1 Erkenntniskategorien (7 Domänen)
1. **Manifestationen (`manifestations`)** – Natur und Familien kosmischer Erscheinungen.
2. **Resonanz (`resonance`)** – Frequenzharmonie, Verstärkung, Grenzen und Experimente.
3. **Energie (`energy`)** – Gerichteter Energiefluss und strikte Energieerhaltung.
4. **Beziehungen (`relationships`)** – Kopplungen und Mehrknoten-Netzwerke.
5. **Transformationen (`transformations`)** – Stabilität, Fluktuation und strukturelle Erhaltung.
6. **Autonome Prozesse (`autonomous`)** – Eigenständige Dynamik ohne Spielereingriff.
7. **Kosmische Strukturen (`structures`)** – Bewusst geformte und gekoppelte Gebilde.

### 1.2 Erkenntnisstufen
In Einklang mit `DISCOVERY_AND_KNOWLEDGE_SYSTEM.md` unterscheidet das System ehrlich zwischen:
- **Unbekannt (`unknown`):** Noch nicht registriert.
- **Beobachtet (`observed`):** Im Universum wahrgenommen (z. B. Manifestation sichtbar, aber tiefere Eigenschaften noch verdeckt).
- **Untersucht (`investigated`):** Durch gezielte Analyse bestimmt (`KNOWLEDGE_ANALYZED`).
- **Verstanden (`understood`):** Kausaler Zusammenhang durch Simulation oder Eingriff nachvollzogen.
- **Experimentell bestätigt (`experimentally_confirmed`):** Durch ein kontrolliertes Vorher-/Nachher-Experiment im `ExperimentSystem` verifiziert.

### 1.3 Katalog der 12 simulationsgebundenen Erkenntnisse (P1.3)

| ID | Kategorie | Auslöser in der realen Simulation | Eröffnete Perspektive |
|---|---|---|---|
| `insight_first_observation` | Manifestationen | Erste Untersuchung einer Manifestation | Schaltet *Beeinflussen* & tiefere Eigenschaftsanalyse frei |
| `insight_first_resonance` | Beziehungen | Betrachtung oder Entstehung einer realen Resonanzbeziehung | Zusammen mit Beobachtung: schaltet *Experimentieren* frei |
| `insight_energy_flow` | Energie | Wahrnehmung eines realen gerichteten Energieflusses (`rate > 0`) | Vertieft Verständnis von Quelle/Senke |
| `insight_first_intervention` | Resonanz | Erster realer Frequenzimpuls des Spielers | Dokumentiert unmittelbare Wirksamkeit |
| `insight_harmonic_amplification` | Resonanz | Reale Stärkung einer Resonanzkopplung durch Eingriff | Schaltet *Gestalten* frei |
| `insight_resonance_boundary` | Resonanz | Reale Schwächung oder Auflösung einer Kopplung unter Dissonanz | Schaltet *Erhalten* frei |
| `insight_autonomous_rhythm` | Autonome Prozesse | Beobachtung eines autonomen Zustandsübergangs ohne Spielereingriff | Belegt Eigenleben des Universums |
| `insight_controlled_experiment` | Resonanz | Abschluss eines kontrollierten Vorher-/Nachher-Experiments | Schaltet *Gestalten* frei & hebt Status auf *Experimentell bestätigt* |
| `insight_harmonic_shaping` | Strukturen | Erfolgreiche Ausrichtung oder Kondensation über *Gestalten* | Dokumentiert verantwortliche Strukturbildung |
| `insight_structural_preservation` | Transformationen | Erfolgreiche Stabilisierung einer gefährdeten Manifestation über *Erhalten* | Dokumentiert Bewahrung komplexer Strukturen |
| `insight_cosmic_expansion` | Manifestationen | Erschließung eines neuen kosmischen Sektors über *Erweitern* | Dokumentiert neue Phänomenfamilien im Universum |
| `insight_emergent_network` | Beziehungen | Simultanes Bestehen von `>= 3` Manifestationen und `>= 2` Resonanzbindungen | Dokumentiert vernetzte kosmische Dynamik |

---

## 2. Schrittweises Aufdecken von Manifestations-Eigenschaften

Solange eine Manifestation lediglich im Status `KNOWLEDGE_OBSERVED` ist, zeigt die normale Spieleransicht ausschließlich unmittelbar wahrnehmbare Merkmale (Frequenz-Charakter, Resonanz-Ausstrahlung, sichtbare Intensität). Innere Kenngrößen wie **Stabilität**, **Kohärenz** und **Energiepotenzial** erscheinen zunächst ehrlich als *„Noch nicht untersucht“* und werden erst durch eine echte Untersuchung (`investigate_instance`) dauerhaft aufgedeckt. Im optionalen Modus *Technische Details* bleiben Diagnosewerte für erfahrene Spieler weiterhin transparent einsehbar.

---

## 3. Offene Forschungsfragen statt künstlicher Quests

Das `ResearchQuestionSystem` formuliert aus dem realen Zustand des Universums optionale **Forschungsfragen** (kurzfristig, mittelfristig, langfristig und situativ-reaktiv):
- Sie erzwingen keine Reihenfolge und lassen sich ignorieren.
- Jede Frage beantwortet sich ausschließlich durch reale Simulations- oder Erkenntnisfortschritte.
- Situative Fragen erscheinen dynamisch – etwa wenn eine Manifestation instabil wird oder ein neuer Sektor entdeckt wurde.

---

## 4. Dynamische Spielziele (`GoalSystem`), Werkzeug-Freischaltung & Gesamtfortschritt

Ergänzend zu den optionalen Forschungsfragen steuert `GoalSystem` (`src/gameplay/goal_system.gd`) die kompakte Zielanzeige oben links (`Aktuelles Ziel`) sowie die zusammenhängende **erste Spielphase (10 Schritte über 5 aufeinander aufbauende Ziele)**:

1. **Die Resonanz erforschen** *(Scannen → Resonanzimpuls → Reaktion beobachten)* → schaltet *Verbindungsgenerator* & *Experimentieren* frei.
2. **Kosmische Verbindungen knüpfen** *(Verbindung prüfen/knüpfen → Experiment abschließen → 4 Erkenntnisse)* → schaltet *Stabilisator*, *Manipulator* & *Gestalten* frei.
3. **Bewahren oder Wandeln** *(Bewusste Entscheidung: Stabilisieren vs. Modulieren → Energie über Brücke kanalisieren → Konsequenz erleben)* → schaltet *Erweitern* & *Sektor-Sonde* frei.
4. **Jenseits des Ursprungs** *(Äußeren Sektor sondieren → neue Phänomenfamilie scannen → zwei verschiedene Familien verbinden)*.
5. **Die Symphonie der Schöpfung** *(Alle 3 äußeren Sektoren entdecken → Struktur aus Energie kondensieren → ≥ 9 Erkenntnisse sammeln)*.

Alle Zielschritte werden ausschließlich aus realen Simulations- und Spielzuständen ausgewertet (keine statischen Fake-Checklisten). Die kombinierte **Fortschrittsanzeige** unten rechts (`0–100 %`) gewichtet reale erledigte Zielschritte (`35 %`), Erkenntnisse (`30 %`), freigeschaltete Werkzeuge (`15 %`), Aktivitätsbereiche (`10 %`) und erschlossene Sektoren (`10 %`).

