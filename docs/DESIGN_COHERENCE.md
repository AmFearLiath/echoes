# ECHOES – Dokumentations- und Konzeptabgleich

**Dokument:** Zentrale Orientierung für Zuständigkeiten, Begriffe und systemübergreifende Designentscheidungen  
**Version:** 1.0  
**Status:** Verbindliche Konsolidierungsgrundlage für den aktuellen Konzeptstand  
**Geltungsbereich:** Gesamtes Game Design und alle übergreifenden Simulations- und Spielerfahrungskonzepte

---

## 1. Zweck und Verbindlichkeit

Dieses Dokument hält fest, wie die einzelnen ECHOES-Konzepte zusammengehören und welche Datei für welchen Themenbereich maßgeblich ist. Es verhindert doppelte Wahrheiten, widersprüchliche Begriffe und unklare Zuständigkeiten.

Es ersetzt keine Fachkonzepte. Die jeweilige Fachdatei bleibt für ihre Detailregeln verantwortlich. Dieses Dokument definiert die gemeinsame Klammer und die Rangfolge bei Überschneidungen.

**Grundregel:** Eine fachliche Regel wird an einer maßgeblichen Stelle definiert. Andere Dokumente beschreiben nur ihre Auswirkungen und verweisen auf diese Quelle.

### 1.1 Entscheidungsstatus

- **Festgelegt:** Gemeinsame, verbindliche Designentscheidung.
- **Arbeitsmodell:** Konsistente Struktur zur weiteren Ausarbeitung; Details können noch offen sein.
- **Vorschlag:** Empfohlene, noch nicht bestätigte Ausgestaltung.
- **Offen:** Benötigt eine ausdrückliche spätere Entscheidung.
- **Technische Umsetzung:** Konkrete Implementierung innerhalb der festgelegten Design- und Architekturgrenzen.

Eine offene Detailfrage hebt eine bereits festgelegte übergeordnete Designregel nicht auf.

### 1.2 Rangfolge der Dokumente

Bei inhaltlichen Überschneidungen gilt folgende Reihenfolge:

1. **FOUNDATION.md** – Spielidentität und unveränderliche Designprinzipien.
2. **Fachkonzepte** – maßgebliche Regeln für ihr jeweiliges System.
3. **SIMULATION_ARCHITECTURE.md** und **INTERACTION_MODEL.md** – Zuständigkeiten und Zusammenarbeit zwischen Systemen.
4. **UNIVERSE_LIFECYCLE.md** und Epochenkonzepte – dramaturgische und zeitliche Einordnung der Möglichkeiten.
5. **GAMEPLAY.md**, **PLAYER_CAPABILITIES.md**, **PLAYER_INTERACTION_MODEL.md** und **PLAYER_INTERFACE_CONCEPT.md** – Spielerhandlungen, Bedienung und Darstellung.
6. **README.md** – kurze, aktuelle Projektübersicht; keine eigenständige Quelle für Detailregeln.

Dieses Dokument präzisiert die Rangfolge und dokumentiert gemeinsame Festlegungen. Es darf keine ausdrücklich abgestimmte Fachentscheidung stillschweigend verändern.

---

## 2. Verbindliche gemeinsame Designgrundlagen

### 2.1 Ursprung und erstes Echo

Die Reihenfolge des Ursprungs ist verbindlich:

1. **THE SILENCE:** metaphysischer Zustand absoluter Nichtexistenz.
2. **THE FIRST EXISTENCE:** Ohne bekannten Auslöser und ohne bewussten Schöpfungsakt ist erstmals etwas vorhanden.
3. **THE FIRST ECHO:** Die erste erkennbare Veränderung beziehungsweise Manifestation innerhalb dieser bereits vorhandenen Existenz.

THE FIRST EXISTENCE und THE FIRST ECHO entstehen unabhängig von jeder Spieleraktion. Der Spieler ist Zeuge des Ursprungs, nicht dessen Ursache. Seine Beobachtungs- und Einflussmöglichkeiten beginnen erst, nachdem etwas vorhanden und wahrnehmbar geworden ist.

Ein Echo ist daher nicht der ursprüngliche Schöpfungsimpuls und nicht die Ursache der ersten Existenz. Es ist eine erkennbare Manifestation beziehungsweise Veränderung einer bereits vorhandenen Existenz. Spätere Echos und Echo-Ausprägungen können innerhalb der definierten Regeln auch durch Spielerhandlungen entstehen.

Die audiovisuelle Darstellung von THE FIRST EXISTENCE und THE FIRST ECHO ist eine Wahrnehmungsübersetzung für den Spieler. Sie legt nicht automatisch eine physikalische Erklärung fest.

### 2.2 Grundlagen, Eigenschaften und Manifestationen

Die sechs konzeptionellen Grundlagen sind:

- **Echo:** erkennbare Manifestation beziehungsweise Veränderung einer bereits vorhandenen Existenz.
- **Frequenz:** Eigenschaft beziehungsweise Schwingungsprofil eines Echos oder Phänomens.
- **Resonanz:** Beziehung und Wechselwirkung zwischen Frequenzen oder frequenztragenden Elementen.
- **Energie:** Potenzial für Veränderung; kann unter anderem als Zustand, Bestand, Bindung oder Fluss auftreten.
- **Materie:** eigenständige verdichtete Substanz mit Profilen, Zuständen und Organisationsformen.
- **Bewusstsein:** mögliche Organisationsform mit integrierter Informationsverarbeitung; keine Pflichtentwicklung.

Diese Grundlagen bilden keine lineare Produktionskette und sind keine sechs gewöhnlichen Ressourcen. Sie müssen nicht gleichzeitig vorhanden sein und nicht jeder Prozess benötigt alle sechs.

**Phänomene** sind eigenständige Manifestationen der Existenz. Sie können mehrere Grundlagen, Eigenschaften und Prozesse verbinden, besitzen aber eine eigene Identität. Eigenschaften, Zustände, Prozesse, Beziehungen und Ressourcen bleiben davon unterscheidbare fachliche Kategorien.

### 2.3.1 Kosmischer Energieursprung und laufende Bilanz

Die erste Energie gehört zum kosmischen Anfangszustand, der mit THE FIRST DISTURBANCE begründet wird. Dies ist eine Anfangsbedingung und keine gewöhnliche Energieproduktion innerhalb eines bereits bestehenden Universums.

Ab Beginn der regulären Simulation benötigt jede Energieänderung eine nachvollziehbare Quelle, einen vorhandenen Bestand oder eine definierte Umwandlung. Resonanz kann Energieflüsse beeinflussen, ist aber keine eigenständige Energiequelle. Die fachliche Ausarbeitung liegt ausschließlich bei ENERGY_FLOW_SYSTEM.md.

Weitere Echo-Manifestationen entstehen aus nachvollziehbaren Prozessen und besitzen eine eigene Identität. Eine bloße Zustandsänderung ist nicht automatisch ein neues Echo. Die Abgrenzung zwischen Resonanzmuster und eigenständigem Phänomen richtet sich nach PHENOMENON_SYSTEM.md.

### 2.3 Emergenz und Erklärbarkeit

ECHOES verwendet **kontrollierte Emergenz**:

- Grundbausteine und Regeln sind definiert.
- Ihre Kombination kann neue Eigenschaften, Verhaltensweisen, Beziehungen und Phänomene hervorbringen.
- Nicht jede Kombination erzeugt etwas Neues.
- Neue Ergebnisse müssen aus den Regeln und Bedingungen der Simulation hervorgehen.
- Die Simulation kennt ihren tatsächlichen Zustand unabhängig vom Wissen des Spielers.
- Der Spieler entdeckt Zusammenhänge schrittweise; Unbekanntes ist nicht gleichbedeutend mit Willkür.

Eine einzigartige Erscheinung kann einmalig bleiben, sich verändern, verschwinden oder sich zu einer stabilen neuen Phänomenart entwickeln. Eine neue Phänomenart muss nicht als fertiger Einzelfall vorprogrammiert sein, ihre Entstehung benötigt aber nachvollziehbare Regeln.

### 2.4 Epochen und Entwicklungsfreiheit

Der Entwicklungsrahmen besteht aus einem Ursprung/Prolog und fünf benannten Entwicklungsepochen:

- **The Silence:** Ursprung und Prolog; keine reguläre Simulations- oder Gameplay-Epoche.
- **The Awakening:** erste eigentliche Entwicklungsphase; Resonanzdynamik, Energieflüsse, erste Phänomene und Autonomie.
- **The Formation:** materielle Verdichtung, Profile und komplexe Strukturen.
- **The Genesis:** eigenständige kosmische Systeme, stellare Manifestationen und Kreisläufe.
- **The Consciousness:** mögliche Entstehung bewusster Existenzformen.
- **The Beyond:** Überschreitung der bisherigen kosmischen Ordnung und multiversale Möglichkeiten.

The Silence gehört als Ursprungskapitel zum Gesamtbogen, ist aber keine reguläre Entwicklungsstufe. The Awakening ist die erste eigentliche Epoche.

Epochen sind Entwicklungsschwerpunkte und dramaturgische Orientierung, keine lineare Freischaltleiter oder künstlichen Simulationssperren. Unterschiedliche Entwicklungsstände können gleichzeitig existieren. Leben, Bewusstsein, klassische Sterne, Planeten oder Multiversumsverbindungen sind keine Pflichtziele.

### 2.5 Spielerrolle und Zugänglichkeit

Der Spieler bleibt **Observer und Resonator**: Er beobachtet, untersucht, experimentiert, beeinflusst Bedingungen, gestaltet geeignete Manifestationen, begleitet Entwicklungen und erweitert seinen Schöpfungsraum.

Er ist weder allmächtiger Controller noch permanenter Verwalter. Autonomie soll den Spieler entlasten, nicht seine Bedeutung beseitigen. Beobachtung und Untersuchung verändern den Simulationszustand nicht automatisch; Einflussnahme ist ein eigener, erkennbarer Vorgang.

Übergeordnete Leitlinie:

> **Einfach zu verstehen. Spannend zu entdecken. Tief genug zum Experimentieren.**

Die Simulation darf intern komplex sein. Spielerführung, Sprache und Bedienung bleiben verständlich und intuitiv. Keine wissenschaftlichen Vorkenntnisse, Formelsammlungen, unnötigen Messwerte oder permanente Verwaltungs-Dashboards dürfen Voraussetzung für normales Spielen werden.

### 2.6 Ressourcen, Essenzen und Wissen

Eine Ressource ist ein spielmechanisch nutzbarer Bestand oder eine nutzbare Größe. Eine Grundlage, Eigenschaft, Beziehung, ein Zustand, ein Prozess oder ein Fluss ist nicht automatisch eine Ressource.

- Energie- und Materiebestände werden von ihren Eigenschaften, Zuständen und Flüssen unterschieden.
- Frequenz ist grundsätzlich eine Eigenschaft; Resonanz grundsätzlich eine Beziehung beziehungsweise Wechselwirkung.
- Ein Echo ist nicht automatisch ein verbrauchbarer Bestand.
- Bewusstsein ist keine gewöhnliche Ressource und ein bewusstes Wesen kein Ressourcenvorkommen.
- Eine mögliche Essenz, die mit einem Phänomen oder Bewusstsein verbunden ist, wäre ein eigener, ausdrücklich definierter Katalysator. Sie darf nicht mit dem zugrunde liegenden Phänomen oder Wesen gleichgesetzt werden.
- **Ur-Essenz** ist als mögliche Meta-Fortschrittsressource vorgesehen, aber keine gewöhnliche Ressource eines Universums und keine Pflichtwährung für The Beyond.
- Erkenntnisse gehören zum Spielerwissen, nicht automatisch zum physischen Ressourcenbestand.

---

## 3. Maßgebliche Dokumente und Zuständigkeiten

### 3.1 Vision und übergreifendes Gameplay

| Datei | Maßgebliche Verantwortung |
|---|---|
| `FOUNDATION.md` | Spielidentität, Vision, Kernprinzipien und Anti-Ziele |
| `GAMEPLAY.md` | Core Loop, Spielweisen, Motivation, Progression und Spielmodi |
| `UNIVERSE_LIFECYCLE.md` | Gesamtbogen vom Ursprung bis The Beyond; Verhältnis der Epochen |
| `DISCOVERY_AND_KNOWLEDGE_SYSTEM.md` | Kontrollierte Emergenz aus Sicht des Wissens, Erkenntnisstatus und Entdeckungsarchiv |

### 3.2 Simulationsgrundlagen und Fachsysteme

| Datei | Maßgebliche Verantwortung |
|---|---|
| `SYSTEM_MODEL.md` | Gemeinsame Ontologie: Grundlagen, Eigenschaften, Zustände, Prozesse, Ressourcen und Phänomene |
| `INTERACTION_MODEL.md` | Systemübergreifende Wechselwirkungen, Kausalität und fachliche Zuständigkeitsgrenzen |
| `SIMULATION_ARCHITECTURE.md` | Architekturprinzipien, Datenhoheit, Ereignisse, Prozesse, Zeit, Persistenz und Skalierung |
| `RESONANCE_SYSTEM.md` | Frequenzprofile, Resonanzbeziehungen, Muster, Felder und resonanzbezogene Wirkungen |
| `ENERGY_FLOW_SYSTEM.md` | Energieformen, Quellen, Senken, Bestände, Flüsse, Speicherung, Umwandlung und Bilanz |
| `MATTER_SYSTEM.md` | Materieprofile, Materiezustände, Organisationsformen, Verdichtung und Transformation |
| `PHENOMENON_SYSTEM.md` | Phänomenidentität, Definitionen und Instanzen, Entstehung, Lebenszyklus, Verhalten und Autonomie |
| `EVOLUTION_SYSTEM.md` | Systemübergreifende Regeln langfristiger Evolution und Entwicklungslinien |
| `EVOLUTION_AND_LIFE_SYSTEM.md` | Lebensentstehung, Lebensformen, Reproduktion, Vererbung, Ökosysteme und Anwendung evolutionärer Regeln auf Leben |
| `CONSCIOUSNESS_AND_INTELLIGENCE_SYSTEM.md` | Bewusstsein, Wahrnehmung, Gedächtnis, Informationsverarbeitung, Intelligenz und Identität |
| `RESOURCE_SYSTEM.md` | Ressourcenidentität, Bestände, Flüsse, Verfügbarkeit, Gewinnung, Nutzung und Besitz |
| `MULTIVERSE.md` | Eigenständigkeit von Universen, Realms, Verbindungen, Berechtigungen, Schutz und Spielmodi |

Systemübergreifende Prüfszenarien validieren das Zusammenspiel dieser Fachkonzepte, ersetzen sie aber nicht. Die dokumentierten Durchläufe sind [SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md](game-design/SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md), [SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md](game-design/SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md), [SIMULATION_WALKTHROUGH_ALTERNATIVE_PATH.md](game-design/SIMULATION_WALKTHROUGH_ALTERNATIVE_PATH.md), [SIMULATION_WALKTHROUGH_COMPOSITE_EMERGENCE.md](game-design/SIMULATION_WALKTHROUGH_COMPOSITE_EMERGENCE.md), [SIMULATION_WALKTHROUGH_PHENOMENON_NETWORK.md](game-design/SIMULATION_WALKTHROUGH_PHENOMENON_NETWORK.md) und [SIMULATION_WALKTHROUGH_FRAGMENTATION_AND_IDENTITY.md](game-design/SIMULATION_WALKTHROUGH_FRAGMENTATION_AND_IDENTITY.md) und [SIMULATION_WALKTHROUGH_FUSION_AND_TRANSFORMATION.md](game-design/SIMULATION_WALKTHROUGH_FUSION_AND_TRANSFORMATION.md).

### 3.3 Epochenkonzepte

| Datei | Maßgebliche Verantwortung |
|---|---|
| `THE_SILENCE.md` | Ursprung, THE FIRST EXISTENCE, THE FIRST ECHO und Dramaturgie des Prologs |
| `THE_AWAKENING.md` | Erste eigentliche Entwicklungsphase und erste autonome Dynamik |
| `THE_FORMATION.md` | Materielle Verdichtung und komplexe Strukturen |
| `THE_GENESIS.md` | Kosmische Manifestationen und Kreisläufe |
| `THE_CONSCIOUSNESS.md` | Dramaturgie und Bedeutung möglicher bewusster Existenz |
| `THE_BEYOND.md` | Multiversaler Entwicklungshorizont und neue Schöpfungsmöglichkeiten |

Epochenkonzepte beschreiben, wann und wie Möglichkeiten im Spielerlebnis sichtbar werden. Sie definieren nicht erneut die fachlichen Regeln der jeweiligen Systeme.

### 3.4 Spielerfähigkeiten, Interaktion und UI

| Datei | Maßgebliche Verantwortung |
|---|---|
| `PLAYER_CAPABILITIES.md` | Was der Spieler tun kann: sieben grundlegende Tätigkeitsbereiche und deren Vermittlung |
| `PLAYER_INTERACTION_MODEL.md` | Wie der Spieler Ziele auswählt, fokussiert, untersucht und beeinflusst |
| `PLAYER_INTERFACE_CONCEPT.md` | UI-Struktur, Screens, Focus Panel, Activity Bar, Untersuchungsansichten und UI-Verhalten |

Die sieben Tätigkeitsbereiche bleiben in ihrer abgestimmten Form erhalten: **Observe, Investigate, Experiment, Influence, Shape, Sustain und Expand**. Ihre Namen und Funktionen werden nicht eigenmächtig verändert oder durch zusätzliche Bereiche ergänzt.

### 3.5 Technische und organisatorische Regeln

| Datei | Maßgebliche Verantwortung |
|---|---|
| `DEVELOPMENT_STANDARDS.md` | Verbindliche Entwicklungs-, Qualitäts-, Dokumentations- und Organisationsstandards |
| `../IMPLEMENTATION_START_GUIDE.md` | Freigegebener Umfang, Phasen, Leitplanken und Abnahmekriterien für den ersten technischen Prototyp (P0) |

Die Entwicklungsstandards sind keine Quelle für neue Gameplay-Regeln. Technische Entscheidungen müssen die festgelegte Spielerfahrung unterstützen. Der Implementierungsstart-Leitfaden konkretisiert den ersten freigegebenen Prototyp, ohne offene spätere Systeme vorzeitig festzulegen.

---

## 4. Auflösung vermeintlicher Dubletten

### 4.1 Phänomendokumente

- `PHENOMENON_SYSTEM.md` ist das alleinige maßgebliche Fachkonzept.
- `PHENOMENA_SYSTEM.md` bleibt als Kompatibilitäts- und Wegweiserdatei bestehen und verweist auf das maßgebliche Dokument.
- Neue Phänomenregeln werden ausschließlich in `PHENOMENON_SYSTEM.md` gepflegt.

### 4.2 Evolutionsdokumente

Die Dokumente werden nicht zusammengelegt:

- `EVOLUTION_SYSTEM.md` beschreibt die systemübergreifenden Regeln langfristiger Evolution. Es gilt für geeignete Phänomene und Organisationsformen, nicht nur für biologische Lebensformen.
- `EVOLUTION_AND_LIFE_SYSTEM.md` konkretisiert Leben und Lebensprozesse. Es verwendet die allgemeinen Evolutionsregeln, definiert aber lebensspezifische Mechanismen wie Reproduktion, Vererbung, Ökosysteme und Lebenszyklen.

Bei allgemeinen Evolutionsregeln ist `EVOLUTION_SYSTEM.md` maßgeblich. Bei der Definition und Simulation von Leben ist `EVOLUTION_AND_LIFE_SYSTEM.md` maßgeblich.

### 4.3 Interaktionsdokumente

Die Dokumente werden nicht zusammengelegt:

- `INTERACTION_MODEL.md` beschreibt die Zusammenarbeit der Simulationssysteme.
- `PLAYER_INTERACTION_MODEL.md` beschreibt die Bedienung und Einflussnahme des Spielers.

Das eine Dokument darf keine Bedienregeln festlegen; das andere darf keine fachlichen Simulationsregeln neu definieren.

### 4.4 Gameplay, Fähigkeiten und UI

- `GAMEPLAY.md` beschreibt den übergeordneten Spielablauf und die Motivation.
- `PLAYER_CAPABILITIES.md` beschreibt die Tätigkeiten und Möglichkeiten des Spielers.
- `PLAYER_INTERACTION_MODEL.md` beschreibt die Bedienlogik.
- `PLAYER_INTERFACE_CONCEPT.md` beschreibt die konkrete Informations- und Oberflächenstruktur.

Überschneidungen dürfen zur Einordnung kurz wiederholt werden. Maßgebliche Detailregeln werden jedoch nicht dupliziert.

---

## 5. Verbindliche fachliche Zuständigkeitsgrenzen

| Thema | Zuständiges Dokument/System | Andere Systeme dürfen |
|---|---|---|
| Frequenzprofil | Resonanzsystem / Frequenzmodell | Profile nutzen und Veränderungen anfordern |
| Resonanzbeziehung und Resonanzwirkung | Resonanzsystem | Folgen in eigenen Zuständigkeiten übernehmen |
| Energiequelle, Bestand, Fluss und Bilanz | Energiesystem | Energiebedarf oder Energieübertragung anfordern |
| Materieprofil, Zustand und Organisationsform | Materiesystem | Materielle Bedingungen beeinflussen |
| Phänomenidentität, Instanz und Lebenszyklus | Phänomensystem | Veränderungen anfordern oder auf Ereignisse reagieren |
| Evolution allgemeiner Entwicklungslinien | Evolutionssystem | Entwicklungsbedingungen bereitstellen |
| Lebensentstehung und Lebensprozesse | Evolutions- und Lebenssystem | Energie, Materie und Resonanz gemäß Fachsystemen nutzen |
| Bewusstsein und Informationsverarbeitung | Bewusstseins- und Intelligenzsystem | Wahrnehmungs- und Handlungswirkungen auslösen |
| Ressourcenidentität und Besitz | Ressourcensystem | Ressourcen erzeugen, verwenden oder übertragen lassen |
| Spielerwissen und Entdeckungsstatus | Erkenntnis- und Wissenssystem | Beobachtungen und Ergebnisse melden |
| Universums-, Realm- und Multiversumsregeln | Universums-/Multiversumskonzept | Bedingungen und Berechtigungen beachten |

**Keine doppelte Buchführung:** Ein System kann eine Wirkung verursachen oder anfordern, aber den fachlichen Kernbestand eines anderen Systems nicht unabhängig führen. Insbesondere wird Energie genau einmal im Energiesystem bilanziert.

---

## 6. Verbindliche UI-Referenz

Die Datei `docs/game-design/UI-Reference.png` ist die verbindliche visuelle Referenz für das ECHOES-Interface.

- Bestehende Anordnung und die darin erkennbaren Activity-Bereiche bleiben die Grundlage.
- Die sieben Activity-Bereiche werden weder eigenmächtig umbenannt noch funktional neu erfunden.
- Die abgestimmten Verhaltensentscheidungen in `PLAYER_INTERFACE_CONCEPT.md` konkretisieren die Referenz.
- Eine notwendige Abweichung wird ausdrücklich dokumentiert und begründet.
- Das Referenzbild wird nicht durch ein neu generiertes oder ersatzweise angenommenes Bild ersetzt.

Die Referenz ist verbindlich für die gestalterische Ausrichtung, nicht automatisch ein endgültiger Pixel-, Animations- oder Responsive-Spezifikationsplan. Solche Details werden im Prototyping präzisiert, ohne die abgestimmte Grundstruktur stillschweigend zu verändern.

---

## 7. Offene Entscheidungen – bewusst noch nicht festgelegt

Die folgenden Punkte bleiben offen und dürfen nicht durch scheinbar präzise Annahmen als beschlossen dargestellt werden:

- Mathematische Detailmodelle und Schwellenwerte für Frequenz, Resonanz, Energie und Materie.
- Konkrete numerische Parameter, Balancing-Werte und technische Verfahren zur Umsetzung des festgelegten kosmischen Energieanfangs und der qualitativen Phänomenkriterien.
- Vollständige Definition der Mindestmerkmale von Leben und die Vielfalt möglicher Lebensmechanismen.
- Konkrete phänomenspezifische Identitätsmerkmale, technische Ereignisabläufe und Grenzfälle bei komplexen Mehrfachverschmelzungen; die übergeordneten Regeln für Fragmentierung, Verschmelzung und Transformation sind in den entsprechenden Validierungsfällen festgehalten.
- Konkrete Regeln für Essenzentstehung, Essenzgewinnung und ihre Konsequenzen.
- Ob und in welcher Form eine Bewusstseinsessenz spielmechanisch überhaupt benötigt wird.
- Simulationszeit, Prozessauflösung, Ereignisverarbeitung und konkrete Tick-/Update-Strategie.
- Räumliche Berechnung, Reichweiten, Domains und nichtlokale Beziehungen.
- Konkrete Mehrspielerarchitektur, Synchronisation, geteilte Erkenntnisse und Berechtigungsabläufe.
- Ressourcenökonomie, konkrete Bestände, Werte und Balancing.
- Exakte Epochenübergänge und Progressionskurven.
- Konkrete UI-Maße, Eingabebelegung, responsive Grenzwerte und finale visuelle Assets.
- Konkrete Godot-Komponenten, Datenbankschemata und technische Implementierung.

Die übergeordneten Leitplanken bleiben auch bei diesen offenen Fragen verbindlich.

---

## 8. Prüfliste für jede zukünftige Konzeptänderung

Vor dem Ergänzen oder Ändern eines Systems ist zu prüfen:

1. Welche maßgebliche Datei besitzt die Zuständigkeit?
2. Ist die Aussage bereits an anderer Stelle definiert?
3. Wird zwischen Festlegung, Arbeitsmodell, Vorschlag und offenem Punkt unterschieden?
4. Bleiben THE FIRST EXISTENCE und THE FIRST ECHO unabhängig vom Spieler?
5. Werden Grundlagen, Eigenschaften, Zustände, Prozesse, Phänomene, Ressourcen und Wissen sauber getrennt?
6. Bleiben Systemgrenzen und die einmalige Energiebilanz erhalten?
7. Entsteht Emergenz aus nachvollziehbaren Regeln statt aus willkürlichen Zufallsbelohnungen?
8. Werden Epochen als Entwicklungsschwerpunkte statt als Pflicht-Freischaltleiter behandelt?
9. Bleiben Leben, Bewusstsein, klassische kosmische Objekte und Multiversum optionale Möglichkeiten?
10. Bleibt die Spielerfahrung zugänglich und frei von unnötigem Mikromanagement?
11. Bleiben die sieben Activity-Bereiche und die UI-Referenz erhalten?
12. Sind alle betroffenen Verweise und abhängigen Dokumente aktualisiert?
13. Wurde jede Änderung nach dem Commit erneut aus GitHub abgerufen und geprüft?

---

## 9. Leitgedanke

ECHOES besitzt viele miteinander verbundene Systeme, aber nur ein Universum und eine zusammenhängende Spielerfahrung.

Jedes Fachsystem darf tief sein. Kein System darf seine Zuständigkeit unbemerkt auf andere ausweiten. Die Simulation darf emergent und autonom sein, muss aber auf nachvollziehbaren Regeln beruhen. Der Spieler soll die Ergebnisse entdecken und beeinflussen können, ohne die interne Komplexität verwalten zu müssen.

> **Ein Universum, viele zusammenwirkende Systeme – eine verständliche Spielerfahrung.**

---

*Ende des zentralen Dokumentations- und Konzeptabgleichs.*
