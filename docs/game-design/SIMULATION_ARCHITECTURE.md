# ECHOES – The Symphony of Creation
## Die übergeordnete Simulationsarchitektur

**Dokument:** Fachliche Gesamtarchitektur der Universumssimulation  
**Version:** 0.1  
**Status:** Arbeitsentwurf  
**Geltungsbereich:** Zusammenspiel der Existenz-, Resonanz-, Energie-, Phänomen-, Lebens-, Evolutions- und Bewusstseinssysteme  
**Zweck:** Gemeinsames Architekturmodell für eine konsistente, nachvollziehbare und skalierbare Simulation des ECHOES-Universums.

---

## 1. Zweck und Einordnung

ECHOES besteht aus mehreren fachlich eigenständigen Systemen. Jedes dieser Systeme beschreibt einen bestimmten Aspekt der Existenz und Entwicklung des Universums:

- Grundlagen und Eigenschaften beschreiben, worauf Existenz beruht und wodurch etwas charakterisiert wird.
- Resonanz beschreibt Wechselwirkungen zwischen frequenztragenden Elementen.
- Energie beschreibt das Potenzial für Veränderungen sowie dessen Entstehung, Bindung, Übertragung und Umwandlung.
- Prozesse beschreiben konkrete Vorgänge und Veränderungen.
- Phänomene beschreiben eigenständige Manifestationen im Universum.
- Leben und Evolution beschreiben organisierte, sich erhaltende und verändernde Lebensformen.
- Bewusstsein und Intelligenz beschreiben komplexe Formen der Wahrnehmung, Informationsverarbeitung, Identität und eigenständigen Einflussnahme.
- Das Universumssystem beschreibt räumliche Beziehungen, kosmische Bedingungen und übergreifende Regeln.

Diese Systeme dürfen nicht als voneinander getrennte Simulationen verstanden werden. Sie bilden gemeinsam ein zusammenhängendes Wirkungsgefüge.

Das Ziel dieses Dokuments ist, ihre Zuständigkeiten und Beziehungen zu ordnen. Es soll verhindern, dass mehrere Systeme dieselbe Verantwortung übernehmen, fachliche Begriffe vermischt werden oder neue Mechaniken unbeabsichtigt widersprüchliche Regeln erzeugen.

Dieses Dokument definiert eine fachliche Architektur. Es ist noch keine technische Klassen-, Komponenten-, Datenbank- oder Godot-Architektur. Konkrete Algorithmen, Formeln, Datenstrukturen und Performance-Budgets bleiben späteren Konzepten und technischen Entscheidungen vorbehalten.

### 1.1 Verhältnis zu anderen Dokumenten

- `FOUNDATION.md` definiert Vision, Identität und grundlegende Designprinzipien.
- `SYSTEM_MODEL.md` beschreibt die Ontologie aus Grundlagen, Eigenschaften, Prozessen, Ressourcen, Phänomenen und Zuständen.
- `RESONANCE_SYSTEM.md` präzisiert Frequenzbeziehungen, Resonanzarten, Muster, Felder und Netzwerke.
- `ENERGY_FLOW_SYSTEM.md` beschreibt Energieformen, Bestände, Flüsse, Quellen, Senken, Speicherung und Umwandlung.
- `PHENOMENON_SYSTEM.md` beschreibt Identität, Entstehung, Lebenszyklus, Verhalten und Wechselwirkungen von Phänomenen.
- `EVOLUTION_AND_LIFE_SYSTEM.md` beschreibt Leben, Reproduktion, Vererbung, Anpassung, Evolution und Ökosysteme.
- `CONSCIOUSNESS_AND_INTELLIGENCE_SYSTEM.md` beschreibt Bewusstsein, Intelligenz, Wahrnehmung, Gedächtnis, Identität und autonome Entscheidungsfähigkeit.
- `MULTIVERSE.md` beschreibt die Beziehungen zwischen Universen, Spielmodi und Regelwerken.
- `DEVELOPMENT_STANDARDS.md` definiert verbindliche Entwicklungs- und Architekturgrundsätze.
- `SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md` prüft exemplarisch die Kausalität und Zuständigkeitsgrenzen zwischen Echo, Resonanz, Energiefluss, Phänomenentstehung und Spielerwissen. Es ist ein Validierungsfall, keine zusätzliche Quelle für allgemeine Systemregeln.
- `SIMULATION_WALKTHROUGH_ALTERNATIVE_PATH.md` prüft einen materiell geprägten Emergenzweg, der ohne starke Resonanzkopplung auskommt. Auch dieser Durchlauf ist ein Validierungsfall und keine zusätzliche Quelle für allgemeine Systemregeln.
- `SIMULATION_WALKTHROUGH_COMPOSITE_EMERGENCE.md` prüft, ob mehrere bereits eigenständige Phänomene gemeinsam eine neue, nicht additive Eigenschaft und gegebenenfalls eine neue Phänomen-Instanz hervorbringen können. Auch dieser Durchlauf ist ein Validierungsfall und keine zusätzliche Quelle für allgemeine Systemregeln.
- `SIMULATION_WALKTHROUGH_PHENOMENON_NETWORK.md` prüft die Ausbreitung lokaler Wechselwirkungen in einem Netzwerk mehrerer eigenständiger Phänomene, einschließlich Verzweigung, Begrenzung und möglicher Netzwerk-Emergenz. Auch dieser Durchlauf ist ein Validierungsfall und keine zusätzliche Quelle für allgemeine Systemregeln.

Dieses Dokument ersetzt keines dieser Fachkonzepte. Es beschreibt, wie sie gemeinsam funktionieren sollen.

### 1.2 Kennzeichnung des Entscheidungsstands

- **Festgelegt:** Bereits Bestandteil des gemeinsam beschlossenen Projektfundaments.
- **Arbeitsmodell:** Eine aus bestehenden Entscheidungen abgeleitete Architekturstruktur.
- **Vorschlag:** Eine empfohlene Regel, die noch bestätigt oder angepasst werden muss.
- **Offen:** Benötigt eine spätere fachliche oder technische Entscheidung.

---

## 2. Architekturprinzipien

Die Gesamtarchitektur folgt den grundlegenden Designprinzipien von ECHOES.

### 2.1 Ein Universum, mehrere fachliche Perspektiven

Die Systeme simulieren nicht jeweils ihre eigene Welt. Sie betrachten denselben Universumszustand aus unterschiedlichen fachlichen Perspektiven.

Ein Phänomen kann beispielsweise gleichzeitig:

- Eine eigenständige Identität besitzen.
- Ein bestimmtes Frequenzprofil aufweisen.
- An Resonanzbeziehungen beteiligt sein.
- Energie aufnehmen und abgeben.
- Materie enthalten oder verändern.
- Lebensprozesse ermöglichen.
- Bewusstsein hervorbringen oder selbst bewusst sein.

Diese Aspekte gehören zusammen, bleiben aber fachlich unterscheidbar.

### 2.2 Klare Zuständigkeiten

Jedes System besitzt eine eindeutige fachliche Verantwortung. Ein System darf Informationen anderer Systeme verwenden, aber nicht deren Kernaufgaben übernehmen.

Beispiele:

- Das Resonanzsystem entscheidet über Resonanzbeziehungen und deren Wirkungen, nicht über die Energiebilanz.
- Das Energiesystem entscheidet über Energiebewegungen und -zustände, nicht darüber, ob ein Phänomen bewusst ist.
- Das Phänomensystem verwaltet die Identität und den Lebenszyklus einer Manifestation, nicht die mathematische Definition jeder Resonanz.
- Das Evolutionssystem verwaltet Lebenslinien und vererbbare Veränderungen, nicht die allgemeine Identität jedes Phänomens.
- Das Bewusstseinssystem beschreibt Wahrnehmung, Gedächtnis und Entscheidungsfähigkeit, nicht die allgemeine Simulation sämtlicher autonomer Prozesse.

### 2.3 Emergenz statt Produktionsrezepte

Neue Entwicklungen entstehen aus dem Zusammenspiel von Eigenschaften, Beziehungen, Prozessen, räumlichen Bedingungen und zeitlichen Verläufen.

Die Architektur darf nicht voraussetzen, dass jede Entwicklung als festes Rezept definiert ist.

Gezielte Schöpfung bleibt möglich. Sie ergänzt die emergente Simulation, ersetzt sie aber nicht.

### 2.4 Nachvollziehbare Kausalität

Jede relevante Veränderung muss auf Bedingungen, Ereignisse und Prozesse zurückgeführt werden können.

Überraschende Ergebnisse sind erwünscht. Willkürliche Ergebnisse sind es nicht.

Der Spieler soll bei Bedarf untersuchen können:

- Was hat sich verändert?
- Welche Bedingungen waren beteiligt?
- Welcher Prozess hat die Veränderung ausgelöst?
- Welche Systeme waren daran beteiligt?
- Welche Auswirkungen sind daraus entstanden?

### 2.5 Simulation vor Darstellung

Der Zustand des Universums existiert unabhängig davon, ob ein Phänomen gerade sichtbar gerendert wird.

Grafik, Audio und Benutzeroberfläche stellen Simulationszustände dar. Sie sind nicht die Quelle der fachlichen Wahrheit.

### 2.6 Autonomie ohne Kontrollverlust

Das Universum darf eigenständig Prozesse fortführen und neue Entwicklungen hervorbringen. Autonomie muss jedoch innerhalb nachvollziehbarer Regeln stattfinden.

Bestehende Schöpfungen dürfen nicht durch unverständliche oder unkontrollierbare Abläufe willkürlich verloren gehen.

---

## 3. Gemeinsames fachliches Grundmodell

Die Architektur unterscheidet sieben zentrale Kategorien. Sie bauen nicht als lineare Produktionsstufen aufeinander auf.

| Kategorie | Fachliche Bedeutung | Zuständige Ebene |
|---|---|---|
| Grundlage | Fundamentales Element der Existenz | Existenzmodell |
| Eigenschaft | Merkmal und Profil eines Elements oder Phänomens | Eigenschaftsmodell |
| Beziehung | Verbindung oder Wechselwirkung zwischen Elementen | Beziehungs- und Resonanzmodell |
| Prozess | Vorgang, der Zustände oder Beziehungen verändert | Prozessmodell |
| Ressource | Spielmechanisch nutzbarer Bestand oder Fluss | Ressourcen- und Energiemodell |
| Phänomen | Eigenständige Manifestation im Universum | Phänomenmodell |
| Zustand | Momentane oder überdauernde Verfassung | Zustandsmodell |

Diese Kategorien sind nicht exklusiv. Ein Phänomen besitzt Eigenschaften, steht in Beziehungen, durchläuft Prozesse und kann Ressourcen erzeugen oder binden.

### 3.1 Grundlagen und Eigenschaften

Die sechs Grundlagen bleiben:

- Echo
- Frequenz
- Resonanz
- Energie
- Materie
- Bewusstsein

Ihre Rollen sind unterschiedlich:

- Echo ist eine erkennbare Manifestation beziehungsweise Veränderung einer bereits vorhandenen Existenz. Es ist nicht der Ursprung von THE FIRST EXISTENCE und nicht automatisch eine Ressource; nur ein ausdrücklich abgrenzbarer nutzbarer Bestand kann als Ressource gelten.
- Frequenz ist eine Eigenschaft beziehungsweise ein Profil.
- Resonanz ist eine Wechselwirkung und ein dynamischer Zustand; bestimmte Ergebnisse können messbar oder nutzbar werden.
- Energie ist das Potenzial für Veränderungen und kann als Ressource geführt werden.
- Materie ist verdichtete Existenz und kann unterschiedliche Profile und Zustände besitzen.
- Bewusstsein ist eine Organisations- und Existenzform; eine mögliche Bewusstseinsessenz wäre davon getrennt zu behandeln.

Die Grundlagen sind keine sechs getrennten Lager und keine feste Produktionskette.

### 3.2 Eigenschaften und Profile

Eigenschaften beschreiben das Verhalten eines Elements oder Phänomens. Beispiele sind Frequenz, Amplitude, Phase, Stabilität, Dichte, Resonanzkompatibilität, Komplexität und räumliche Ausdehnung.

Eigenschaften werden nicht automatisch zu Ressourcen oder sichtbaren Spielerwerten.

Ein Profil bündelt zusammengehörige Eigenschaften. Die konkrete Profilstruktur richtet sich nach dem jeweiligen Fachsystem.

### 3.3 Beziehungen

Beziehungen verbinden Elemente, Phänomene oder Prozesse.

Sie können unter anderem ausdrücken:

- Eine Resonanzbeziehung.
- Einen Energiefluss.
- Eine räumliche Einflussbeziehung.
- Eine Lebensgemeinschaft.
- Eine Abhängigkeit.
- Eine Kommunikation.
- Eine Herkunfts- oder Abstammungsbeziehung.

Eine Beziehung ist nicht automatisch ein Phänomen. Sie kann jedoch dauerhaft werden, eigene Wirkungen entfalten und unter geeigneten Bedingungen zur Grundlage einer eigenständigen Manifestation werden.

### 3.4 Prozesse

Prozesse beschreiben Veränderungen. Sie besitzen fachlich Voraussetzungen, Auslöser, beteiligte Elemente, Wirkungen, zeitlichen Verlauf und Ergebnisse.

Ein Prozess kann mehrere Systeme betreffen. Seine fachliche Verantwortung muss trotzdem eindeutig bleiben.

### 3.5 Ressourcen

Ressourcen sind nur solche Größen, die einen konkreten spielmechanischen Nutzen besitzen und angesammelt, übertragen, gebunden, umgewandelt oder eingesetzt werden können.

Bestand, Fluss und Verfügbarkeit bleiben getrennte Größen.

Nicht jede Grundlage, Eigenschaft, Beziehung oder jeder Prozess ist eine Ressource.

---

## 4. Zuständigkeiten der Simulationssysteme

Die folgende Aufteilung bildet das zentrale Architekturmodell.

### 4.1 Existenz- und Eigenschaftsmodell

**Verantwortung:**

- Fachliche Definition der Grundlagen.
- Eigenschaften und Profile.
- Identität von Elementen und Profilen.
- Zulässige Eigenschaftsänderungen.
- Gemeinsame Begriffe und Klassifikationen.

**Nicht verantwortlich für:**

- Resonanzberechnungen.
- Energiebilanzen.
- Phänomen-Lebenszyklen.
- Evolutionäre Entscheidungen.
- Bewusstseins- oder Intelligenzbewertungen.

Das Existenzmodell liefert die fachlichen Eigenschaften, auf denen andere Systeme aufbauen.

### 4.2 Resonanzsystem

**Verantwortung:**

- Erkennen und Bewerten möglicher Resonanzbeziehungen.
- Resonanzereignisse und wiederkehrende Resonanzen.
- Resonanzmuster, Felder und Netzwerke.
- Verstärkung, Abschwächung, Stabilisierung und Destabilisierung.
- Resonanzbedingte Veränderungen von Eigenschaften.
- Resonanzbedingte Möglichkeiten für Energieübertragung und Emergenz.

**Nicht verantwortlich für:**

- Die endgültige Energiebilanz.
- Die Identität neu entstehender Phänomene.
- Die allgemeine Ressourcenverwaltung.
- Die Entscheidung, ob eine Lebensform bewusst ist.

Das Resonanzsystem meldet fachlich begründete Wirkungen und mögliche Prozessauslöser. Andere Systeme behandeln die jeweiligen Konsequenzen in ihrer eigenen Zuständigkeit.

### 4.3 Energiesystem

**Verantwortung:**

- Energiequellen und Energiesenken.
- Energiezustände.
- Bestände und Verfügbarkeit.
- Energieflüsse und Übertragung.
- Speicherung und Bindung.
- Umwandlung und Energiebilanz.
- Energetische Engpässe und Kapazitäten.

**Nicht verantwortlich für:**

- Die Entstehung einer Resonanzbeziehung.
- Die Identität eines Phänomens.
- Die Definition von Leben oder Bewusstsein.
- Die allgemeine Entscheidung, welche Entwicklung spielerisch sinnvoll ist.

Das Energiesystem muss jede relevante Energieänderung nachvollziehbar bilanzieren. Eine Resonanzverstärkung darf beispielsweise nicht ohne definierte Quelle oder Umwandlung als neu entstandene Energie verbucht werden.

### 4.4 Prozess- und Transformationsmodell

**Verantwortung:**

- Fachliche Beschreibung laufender Vorgänge.
- Voraussetzungen und Auslöser.
- Beteiligte Elemente und Beziehungen.
- Prozesszustände und zeitlicher Verlauf.
- Ergebnisse, Nebenwirkungen und Abbruchbedingungen.
- Kausale Verknüpfung aufeinanderfolgender Vorgänge.

Das Prozessmodell ist die verbindende Ablaufebene. Es ist kein zusätzliches Fachsystem, das die Regeln anderer Systeme neu definiert.

Ein Prozess kann Resonanz, Energie, Materie und Phänomene gemeinsam betreffen. Die fachlichen Regeln und Zustandsänderungen werden weiterhin von den zuständigen Systemen verantwortet.

### 4.5 Phänomensystem

**Verantwortung:**

- Phänomen-Definitionen und Phänomen-Instanzen.
- Eindeutige Identität und Herkunft.
- Räumliche Position und Ausdehnung.
- Individuelle Eigenschaftsprofile.
- Lebenszyklus und Manifestationszustände.
- Beziehungen zu anderen Phänomenen.
- Zuordnung aktiver Prozesse.
- Fragmentierung, Verschmelzung und Transformation, soweit für die Phänomenidentität relevant.

**Nicht verantwortlich für:**

- Allgemeine Resonanzformeln.
- Energiebilanzierung.
- Vererbungsregeln von Lebenslinien.
- Wahrnehmungs- und Gedächtnisprozesse bewusster Entitäten.

Ein Phänomen ist die eigenständige Manifestation. Es ist nicht mit den Prozessen gleichzusetzen, die in ihm stattfinden oder durch es ausgelöst werden.

### 4.6 Evolutions- und Lebenssysteme

Die fachliche Verantwortung ist in zwei miteinander verbundene, aber klar abgegrenzte Konzepte unterteilt.

**Übergreifendes Evolutionsmodell – `EVOLUTION_SYSTEM.md`:**

- Langfristige Entwicklung geeigneter Phänomene und Organisationsformen.
- Veränderung und Weitergabe von Eigenschaften.
- Variation, Anpassung und Selektionsbedingungen.
- Entwicklungslinien, Verzweigung und unterschiedliche Evolutionsverläufe.
- Stabilisierung, Spezialisierung, Vereinfachung, Stagnation und Auflösung.
- Evolution als möglicher Prozess, nicht als Pflichtentwicklung oder allgemeiner Fortschrittswert.

**Lebensspezifisches Modell – `EVOLUTION_AND_LIFE_SYSTEM.md`:**

- Definition und Organisation von Lebensformen.
- Bedingungen und Entstehung von Leben.
- Lebensprozesse und Selbsterhaltung.
- Wachstum und individuelle Entwicklung.
- Lebensspezifische Reproduktion, Vererbung, Variation und Anpassung.
- Lebensgemeinschaften, Lebensräume und Ökosysteme.
- Lebenszyklen, Dormanz und Aussterben.

**Nicht verantwortlich für:**

- Allgemeine Phänomenidentität.
- Allgemeine Energie- oder Resonanzregeln.
- Die Definition von Bewusstsein und Intelligenz.

Das allgemeine Evolutionsmodell definiert die übergreifenden Prinzipien. Das Lebenssystem wendet sie auf Lebensformen an und ergänzt lebensspezifische Mechanismen. Leben ist eine besondere Form organisierter Existenz. Nicht jedes autonome Phänomen ist lebendig, und nicht jede Lebensform muss bewusst oder intelligent sein.

### 4.7 Bewusstseins- und Intelligenzsystem

**Verantwortung:**

- Wahrnehmung und Informationsaufnahme.
- Gedächtnis und Erfahrung.
- Selbstmodell und Identitätskontinuität.
- Informationsverarbeitung und Intelligenzprofile.
- Entscheidungsfähigkeit, Absichten und interne Ziele.
- Kommunikation und Beziehungen.
- Bewusste oder intelligente autonome Handlungen.

**Nicht verantwortlich für:**

- Allgemeine Autonomie aller Phänomene.
- Allgemeine Lebens- und Evolutionsregeln.
- Energie- und Resonanzberechnungen.

Nicht jedes autonome Verhalten benötigt Bewusstsein. Regelbasierte Reaktionen und Selbstregulation bleiben auch ohne ein bewusstes Entscheidungsmodell möglich.

### 4.8 Universums- und Raumkontext

**Verantwortung:**

- Räumliche Beziehungen und Koordinaten.
- Entfernung, Ausdehnung und Orientierung.
- Räumliche Einflussbereiche.
- Domains und ihre dynamischen Eigenschaften.
- Realms und deren spezifische Bedingungen.
- Kosmische Gesetze und universumsweite Rahmenbedingungen.
- Zuordnung von Zuständen und Phänomenen zu einem Universum.

Domains sind keine Grundstücke oder Bauzonen. Sie sind dynamische Einflussregionen, die aus Phänomenen, Beziehungen und Bedingungen hervorgehen können.

### 4.9 Entdeckungs- und Wissenssystem

**Arbeitsmodell:** Das Entdeckungs- und Wissenssystem führt den Wissensstand des Spielers über das Universum.

Es verwaltet:

- Beobachtete Ereignisse.
- Bekannte und vermutete Eigenschaften.
- Entdeckte Beziehungen und Wechselwirkungen.
- Experimentierhistorie.
- Klassifizierungen und Unsicherheiten.
- Reproduzierbare Erkenntnisse.

Es bestimmt nicht, was in der Simulation tatsächlich existiert. Es beschreibt, was der Spieler darüber weiß.

Ein unbekanntes Phänomen bleibt intern regelbasiert und besitzt seine tatsächlichen Eigenschaften, auch wenn der Spieler sie noch nicht kennt.

---

## 5. Zusammenarbeit und Abhängigkeitsrichtung

Die Systeme arbeiten eng zusammen, aber ihre Zuständigkeiten bleiben getrennt.

### 5.1 Fachliche Abhängigkeiten

Das folgende Modell beschreibt Beziehungen, keine starre Ausführungsreihenfolge:

```mermaid
flowchart TD
    U["Universums- und Raumkontext"]
    E["Existenz- und Eigenschaftsmodell"]
    R["Resonanzsystem"]
    N["Energiesystem"]
    P["Prozess- und Transformationsmodell"]
    F["Phänomensystem"]
    L["Lebens- und Evolutionssystem"]
    C["Bewusstseins- und Intelligenzsystem"]
    K["Entdeckungs- und Wissenssystem"]

    U --> R
    U --> N
    U --> P
    E --> R
    E --> N
    E --> F
    R <--> P
    N <--> P
    P <--> F
    F <--> L
    L <--> C
    F <--> C
    R --> K
    N --> K
    P --> K
    F --> K
    L --> K
    C --> K
```

Die bidirektionalen Beziehungen bedeuten fachliche Rückkopplung, nicht beliebige direkte gegenseitige Datenänderung.

### 5.2 Keine gegenseitige Zuständigkeitsübernahme

Ein System darf Ergebnisse anderer Systeme anfordern oder auf Ereignisse reagieren. Es darf aber nicht deren interne Regeln duplizieren.

Beispiele:

- Ein Lebensprozess fordert Energie an. Das Energiesystem entscheidet über Verfügbarkeit und Übertragung.
- Eine Resonanzbeziehung verändert die Stabilität eines Phänomens. Das Resonanzsystem meldet die Wirkung; das Phänomensystem übernimmt den resultierenden Zustandswechsel.
- Eine Lebensform verändert ihre vererbbaren Eigenschaften. Das Evolutionssystem verwaltet die Vererbung; das Eigenschaftsmodell beschreibt die resultierenden Profile.
- Ein bewusstes Phänomen nimmt ein Ereignis wahr. Das Bewusstseinssystem verarbeitet die Information; es erzeugt nicht selbst das Ereignis.

### 5.3 Rückkopplungen sind ausdrücklich erlaubt

Die Architektur ist kein gerichteter Produktionsbaum. Rückkopplungen gehören zum Kern des Spiels.

Sie müssen jedoch über nachvollziehbare Vorgänge entstehen:

1. Ein System meldet eine fachlich begründete Wirkung.
2. Ein Prozess wird ausgelöst oder fortgesetzt.
3. Zuständige Systeme prüfen ihre jeweiligen Bedingungen.
4. Zustandsänderungen werden übernommen.
5. Neue Ereignisse können weitere Prozesse auslösen.

So können Kreisläufe entstehen, ohne dass Systeme ihre Zuständigkeiten vermischen.

---

## 6. Einheitliches Modell für Ereignisse und Prozesse

Die Architektur benötigt eine gemeinsame Sprache dafür, was geschieht und wodurch es geschieht.

### 6.1 Ereignis

Ein Ereignis beschreibt etwas, das zu einem bestimmten Simulationszeitpunkt eingetreten ist.

Beispiele:

- Eine Resonanzbeziehung ist entstanden.
- Ein Energiefluss hat begonnen.
- Ein Phänomen hat einen neuen Zustand erreicht.
- Eine Lebensform hat sich reproduziert.
- Eine neue Eigenschaft wurde beobachtet.
- Eine bewusste Entität hat eine Entscheidung getroffen.

Ein Ereignis ist eine feststellbare Tatsache. Es ist nicht automatisch ein laufender Prozess.

### 6.2 Prozess

Ein Prozess beschreibt einen Vorgang, der über einen Zeitraum Bedingungen prüft, Zustände verändert oder Ergebnisse hervorbringt.

Ein Prozess kann:

- Durch ein Ereignis ausgelöst werden.
- Durch dauerhaft erfüllte Bedingungen aktiv bleiben.
- Mehrere Ereignisse hervorbringen.
- Pausieren, fortgesetzt oder abgebrochen werden.
- Von anderen Prozessen beeinflusst werden.

### 6.3 Zustandsänderung

Eine Zustandsänderung ist das fachlich gültige Ergebnis eines Vorgangs.

Sie muss der Zuständigkeit des jeweiligen Systems entsprechen. Ein Prozess kann beispielsweise eine Energieübertragung anfordern; die Änderung der Energiemenge wird jedoch vom Energiesystem verbucht.

### 6.4 Gemeinsamer Ablauf

**Arbeitsmodell:** Ein typischer Vorgang folgt diesem Muster:

1. **Beobachtbare Bedingung:** Eine relevante Veränderung oder Bedingung wird erkannt.
2. **Ereignis:** Das Ereignis wird fachlich beschrieben.
3. **Prüfung:** Betroffene Systeme prüfen ihre Zuständigkeit und Voraussetzungen.
4. **Prozess:** Ein passender Prozess wird gestartet, fortgeführt oder beendet.
5. **Wirkung:** Die zuständigen Systeme berechnen ihre jeweiligen Ergebnisse.
6. **Zustandsänderung:** Gültige Änderungen werden übernommen.
7. **Folgeereignisse:** Neue relevante Tatsachen werden veröffentlicht.
8. **Entdeckung:** Das Wissenssystem aktualisiert gegebenenfalls den Erkenntnisstand des Spielers.

Nicht jeder Vorgang benötigt alle Schritte. Ein rein visueller oder geringfügiger Zustandswechsel muss keine umfangreiche Ereigniskette erzeugen.

### 6.5 Ereignisse sind keine versteckte zweite Simulation

Das Ereignismodell dient der Kommunikation und Nachvollziehbarkeit. Es darf nicht zu einer zweiten, parallel gepflegten Wahrheit führen.

Der aktuelle Zustand bleibt maßgeblich. Ereignisse dokumentieren, wie dieser Zustand zustande kam.

---

## 7. Zusammenspiel anhand zentraler Entwicklungsszenarien

Die Architektur muss nicht nur theoretisch sauber sein. Sie muss konkrete emergente Abläufe ermöglichen.

### 7.1 Resonanz führt zu einer neuen Manifestation

1. Echos oder andere frequenztragende Elemente besitzen individuelle Frequenzprofile.
2. Das Resonanzsystem erkennt unter geeigneten räumlichen und zeitlichen Bedingungen eine Wechselwirkung.
3. Die Resonanz verändert Eigenschaften oder lokale Bedingungen.
4. Das Energiesystem prüft, ob Energie übertragen, gebunden oder durch einen definierten Prozess umgewandelt wird.
5. Das Prozessmodell verbindet die relevanten Vorgänge und verfolgt ihre Entwicklung.
6. Das Phänomensystem prüft, ob eine eigenständige Manifestation entstanden ist.
7. Bei ausreichender Eigenständigkeit wird eine Phänomen-Instanz mit eigener Identität angelegt.
8. Das Entdeckungs- und Wissenssystem kann das Ereignis als neue Erkenntnis erfassen.

Wichtig: Resonanz allein erzeugt nicht automatisch Energie oder ein neues Phänomen. Die tatsächlichen Bedingungen und Wirkungen entscheiden.

### 7.2 Ein Phänomen wird zur Energiequelle

1. Ein Phänomen besitzt eine Definition und ein individuelles Profil.
2. Ein aktiver Prozess ermöglicht eine Energieabgabe oder Energieumwandlung.
3. Das Energiesystem registriert die Quelle und prüft die Bilanz.
4. Energie wird als Bestand oder Fluss verfügbar.
5. Andere Phänomene oder Prozesse können Energie aufnehmen.
6. Die Energieverwendung kann wiederum Eigenschaften und Zustände beeinflussen.

Das Phänomen bleibt als eigenständige Manifestation bestehen. Seine Energieabgabe ist nicht mit seiner Identität gleichzusetzen.

### 7.3 Aus Lebensprozessen entsteht Evolution

1. Ein Lebensphänomen besitzt eine organisierte Struktur und geeignete Lebensbedingungen.
2. Das Evolutionssystem verwaltet Selbsterhaltung, Wachstum und mögliche Reproduktion.
3. Energie- und Materieanforderungen werden mit den zuständigen Systemen abgeglichen.
4. Neue Instanzen können mit vererbten und variierten Eigenschaften entstehen.
5. Das Evolutionssystem bewertet Entwicklung und Beziehungen über Generationen.
6. Neue Eigenschaften verändern die Interaktionen der Lebensformen mit ihrer Umgebung.
7. Daraus können neue ökologische Beziehungen und weitere Phänomene entstehen.

Leben muss nicht automatisch zu Bewusstsein führen. Unterschiedliche Linien können unterschiedliche Organisationsformen entwickeln.

### 7.4 Aus komplexer Organisation entsteht Bewusstsein

1. Eine Lebensform oder ein anderes Phänomen entwickelt eine geeignete innere Organisation.
2. Wahrnehmung, Informationsintegration, zeitliche Kontinuität und weitere Bedingungen können sich herausbilden.
3. Das Bewusstseinssystem prüft die jeweils relevanten qualitativen Voraussetzungen.
4. Neue Fähigkeiten können schrittweise oder durch qualitative Übergänge entstehen.
5. Gedächtnis, Selbstmodell, Entscheidungsfähigkeit und Intelligenz können sich unabhängig voneinander entwickeln.
6. Ein bewusstes Phänomen kann neue Handlungen und Prozesse auslösen.
7. Diese Handlungen wirken über die zuständigen Resonanz-, Energie-, Phänomen- und Evolutionssysteme auf das Universum zurück.

Es gibt keinen einzelnen Bewusstseinsknopf und keine verpflichtende lineare Evolutionsstufe.

### 7.5 Bewusstsein verändert die Bedingungen seiner eigenen Entwicklung

Ein bewusstes Phänomen kann seine Umgebung beeinflussen und dadurch neue Bedingungen für sich selbst oder andere Phänomene schaffen.

Die Rückkopplung kann beispielsweise so verlaufen:

- Wahrnehmung erkennt eine Veränderung.
- Informationsverarbeitung bewertet die Situation.
- Eine Entscheidung wird getroffen.
- Ein Prozess wird ausgelöst.
- Resonanz- oder Energiebedingungen verändern sich.
- Andere Phänomene reagieren.
- Das Ergebnis wird wahrgenommen und kann gelernt werden.

Die Architektur muss solche Kreisläufe zulassen, ohne Bewusstsein zum allmächtigen Steuerungssystem zu machen.


### 7.6 Aus Energiefluss, Resonanz und Materie entsteht ein autonomes Mikrosystem

Der zweite systemübergreifende Validierungsfall beschreibt, wie mehrere Phänomene ohne permanente Spieleranweisungen ein lokales dynamisches System bilden können.

Der Ablauf verbindet:

1. Einen gebundenen Energiebestand aus dem kosmischen Anfangspotenzial und einen definierten Freisetzungsprozess.
2. Bestehende Echo-Manifestationen und ein daraus hervorgegangenes Resonanzmuster.
3. Resonanzabhängige Energieübertragung mit durchgängiger Energiebilanz.
4. Ein eigenständiges Resonanzphänomen.
5. Materielle Verdichtung und eine mögliche zweite Phänomen-Instanz.
6. Rückkopplungen zwischen Phänomenen, Resonanzbedingungen und Energieverfügbarkeit.
7. Autonome Fortführung, Ruhe und Veränderung bei begrenzten Beständen.

Die Rückkopplung verändert Bedingungen und Übertragungskapazitäten. Sie erzeugt keine Energie und ist kein geschlossener Perpetuum-mobile-Kreislauf. Selbstorganisation ist nicht automatisch Leben oder Bewusstsein.

Der vollständige Validierungsfall und seine Alternativverläufe stehen in `SIMULATION_WALKTHROUGH_AUTONOMOUS_SYSTEM.md`. Er ergänzt den ersten Test `SIMULATION_WALKTHROUGH_FIRST_RESONANCE.md`, ersetzt aber keine der Fachsysteme.

### 7.7 Ein materieller Emergenzweg ohne starke Resonanzkopplung

Der dritte systemübergreifende Validierungsfall prüft, ob Materieprofile, Energieverfügbarkeit, räumliche Bedingungen und Prozesse gemeinsam eine eigenständige Entwicklung ermöglichen, ohne dass Resonanz dafür die tragende Ursache ist.

Der Ablauf verbindet:

1. Unterschiedliche lokale Bedingungen und materielle Ausgangsprofile.
2. Einen vorhandenen Energiebestand und einen von starker Resonanz unabhängigen Freisetzungs- oder Umwandlungsprozess.
3. Materielle Verdichtung und Organisation auf Grundlage der jeweiligen Profile und Zustände.
4. Eine Formation, die ihre Umgebung beeinflussen kann, ohne automatisch ein Phänomen zu sein.
5. Die gesonderte Prüfung der vier Kriterien für eine eigenständige Phänomen-Instanz.
6. Rückkopplungen, autonome Fortführung und mögliche Ruhe- oder Endzustände.

Der Test belegt nicht, dass Resonanz unwichtig wäre. Er prüft, dass sie nicht zur notwendigen Universalerklärung für jede Emergenz wird. Energie- und Materiebestände bleiben in ihren jeweiligen Fachsystemen bilanziert; Rückkopplung ist keine Selbstversorgung.

Der vollständige Validierungsfall und seine Alternativverläufe stehen in `SIMULATION_WALKTHROUGH_ALTERNATIVE_PATH.md`. Er ergänzt die beiden vorherigen Durchläufe und ersetzt keine der Fachsysteme.

### 7.8 Zusammengesetzte Emergenz aus mehreren eigenständigen Phänomenen

Der vierte systemübergreifende Validierungsfall prüft, ob die wechselseitige Interaktion bereits eigenständiger Phänomene eine neue Eigenschaft hervorbringen kann, die nicht auf die isolierten Wirkungen der Beteiligten reduzierbar ist.

Der Ablauf unterscheidet drei Ebenen:

1. Die Identitäten und individuellen Zustände der beteiligten Ausgangsphänomene.
2. Eine neue emergente Eigenschaft oder Beziehung, die aus ihrer konkreten Wechselwirkung hervorgeht.
3. Eine mögliche neue Phänomen-Instanz, falls die gemeinsame Manifestation die vier Identitätskriterien des Phänomensystems erfüllt.

Eine additive Überlagerung, räumliche Nähe oder einseitige Beeinflussung genügt nicht als Nachweis zusammengesetzter Emergenz. Die Ausgangsphänomene behalten ihre Identität, sofern kein eigener Identitätsverlust begründet ist. Das Interaktionsmodell koordiniert Beziehungen; das Phänomensystem entscheidet über die Identität einer neuen Manifestation.

Der vollständige Validierungsfall und seine Alternativverläufe stehen in `SIMULATION_WALKTHROUGH_COMPOSITE_EMERGENCE.md`. Er ergänzt die drei vorherigen Durchläufe und ersetzt keine der Fachsysteme.


---

## 8. Ressourcen, Energie und Erhaltung der Kausalität

Ressourcen sind ein wichtiger Teil des Spiels, dürfen aber nicht die gesamte Simulation dominieren.

### 8.1 Ressource ist nicht gleich Grundlage

Eine Grundlage kann in bestimmten Zusammenhängen als Ressource auftreten, ohne dass jede ihrer Ausprägungen automatisch als Bestand verwaltet wird.

Beispiele:

- Frequenz bleibt grundsätzlich Eigenschaft.
- Resonanz bleibt grundsätzlich Wechselwirkung.
- Bewusstsein bleibt eine Organisations- und Existenzform.
- Eine Resonanzmessgröße oder eine eigenständige Bewusstseinsessenz kann nur dann als Ressource gelten, wenn sie als separater nutzbarer Bestand ausdrücklich definiert wurde. Eine Bewusstseinsessenz ist bislang nicht beschlossen und bleibt eine offene Designfrage.

### 8.2 Energie als besonders streng bilanzierte Größe

Energie besitzt eine besondere Rolle, weil zahlreiche Prozesse von ihr abhängen.

Jede relevante Energieänderung muss fachlich zugeordnet werden können:

- Entstehung durch eine definierte Quelle oder Umwandlung.
- Übertragung zwischen Quelle und Ziel.
- Aufnahme oder Bindung.
- Speicherung und Freisetzung.
- Umwandlung.
- Verbrauch beziehungsweise Übergang in einen anderen Zustand.

Die Simulation benötigt keine vollständige reale Physik. Sie benötigt aber eine konsistente Bilanz innerhalb ihres eigenen Regelwerks.

### 8.3 Herkunft und Verwendung

Für relevante Ressourcen soll nachvollziehbar bleiben:

- Woher sie stammen.
- Durch welchen Prozess sie entstanden sind.
- Wo sie verfügbar sind.
- Wodurch sie gebunden oder verbraucht werden.
- Welche Umwandlungen stattgefunden haben.

Nicht jede einzelne Kleinstmenge muss dauerhaft einzeln verfolgt werden. Die notwendige Detailtiefe hängt von der spielmechanischen Bedeutung ab.

### 8.4 Keine unkontrollierte Ressourceninflation

### 8.5 Kosmologischer Anfangszustand und laufende Energiekausalität

Der erste energetische Zustand gehört zur kosmologischen Anfangsbedingung des Universums. THE FIRST DISTURBANCE begründet den Anfangszustand; er wird nicht als gewöhnlicher Produktionsprozess innerhalb der späteren Simulation behandelt.

Mit Beginn der regulären Simulation gilt die normale Kausalitäts- und Bilanzpflicht: Jede weitere Energieänderung muss auf einen vorhandenen Bestand, eine identifizierbare Quelle oder eine definierte Umwandlung zurückgeführt werden können. Das Energiesystem führt die Bilanz. Andere Systeme dürfen energetische Prozesse auslösen oder beeinflussen, aber keine Energie unabhängig hinzufügen oder verbuchen.

Insbesondere ist Resonanz ein möglicher Einfluss auf Übertragung, Freisetzung und Umwandlungsbedingungen – keine eigenständige Energiequelle. Die fachliche Detailregel steht in ENERGY_FLOW_SYSTEM.md und RESONANCE_SYSTEM.md.



Eine neue Ressourcenidentität entsteht nur, wenn sie einen eigenständigen spielerischen Zweck erfüllt.

Unterschiedliche Profile, Qualitäten oder Zustände sollen nicht automatisch neue Einträge in einer endlosen Ressourcenliste erzeugen.

---

## 9. Raum, Domains und globale Wechselwirkungen

Die räumliche Simulation bildet den gemeinsamen Kontext aller Systeme.

### 9.1 Freier Schöpfungsraum

Der Raum besitzt keine vorgegebenen Bauplätze oder künstlichen Grundstücksgrenzen.

Phänomene können grundsätzlich überall entstehen, positioniert werden und miteinander interagieren.

### 9.2 Räumliche Beziehungen

Position, Entfernung, Ausrichtung, Ausdehnung und Einflussreichweite können Auswirkungen auf Wechselwirkungen haben.

Die räumliche Nähe allein garantiert keine Resonanz, Energieübertragung oder andere Interaktion. Die jeweiligen Eigenschaften und Bedingungen bleiben entscheidend.

### 9.3 Domains

Domains sind dynamische Einflussregionen, die durch Phänomene, Beziehungen, Prozesse und kosmische Bedingungen geprägt werden.

Sie können:

- Natürlich entstehen.
- Sich ausdehnen oder zurückbilden.
- Überlagern und verschmelzen.
- Unterschiedliche Eigenschaften vereinen.
- Andere Bereiche beeinflussen.
- Neue Wechselwirkungen begünstigen.

Domains sind keine Container, in die Phänomene einsortiert werden müssen. Ein Phänomen kann mehrere Einflussbereiche prägen oder von mehreren Domains beeinflusst werden.

### 9.4 Globale Beziehungen

Weitreichende Wechselwirkungen müssen möglich bleiben.

Resonanznetzwerke, ausgedehnte Felder oder andere kosmische Beziehungen können Phänomene verbinden, die räumlich weit voneinander entfernt sind.

Solche Beziehungen sind Teil der Simulation und keine künstliche Infrastruktur, die der Spieler zwingend errichten muss.

### 9.5 Realms

Ein Realm bildet einen eigenen kosmischen Kontext mit spezifischen Bedingungen und Regeln.

Die fachlichen Simulationssysteme bleiben grundsätzlich dieselben. Ein Realm kann jedoch andere Parameter, Naturgesetze, verfügbare Phänomenklassen oder Wechselwirkungsmöglichkeiten definieren.

---

## 10. Zeit, Simulationsfortschritt und Aktualisierung

Das Universum muss unabhängig von der Bildrate funktionieren. Die Architektur soll sowohl kontinuierliche Entwicklungen als auch seltene, ereignisbasierte Vorgänge ermöglichen.

### 10.1 Simulation ist nicht Bildrate

Die Darstellung kann mit unterschiedlichen Bildraten laufen. Simulationsfortschritt darf dadurch nicht schneller oder langsamer werden.

Visuelle Effekte dürfen den Zustand der Simulation nicht definieren.

### 10.2 Unterschiedliche zeitliche Anforderungen

Nicht jeder Vorgang muss gleich häufig aktualisiert werden.

Beispiele:

- Ein schneller Resonanzimpuls benötigt möglicherweise eine zeitnahe Auswertung.
- Ein stabiler Energiefluss kann über einen Zeitraum aggregiert werden.
- Langsame evolutionäre Veränderungen benötigen keine Aktualisierung in jedem kurzen Simulationsintervall.
- Eine seltene Bewusstseinsentscheidung kann ereignis- oder bedarfsorientiert verarbeitet werden.

### 10.3 Ereignisorientierte und zeitbasierte Verarbeitung

**Arbeitsmodell:** ECHOES kombiniert zwei Arten der Aktualisierung:

- **Ereignisorientiert:** Eine relevante Zustandsänderung löst unmittelbar oder zeitnah weitere Prüfungen aus.
- **Zeitbasiert:** Laufende Prozesse entwickeln sich über definierte Simulationsintervalle weiter.

Keines der beiden Modelle ersetzt das andere.

### 10.4 Keine endgültige Tick-Architektur

Dieses Dokument legt noch keine feste Tickrate, Prioritätswarteschlange oder konkrete Update-Reihenfolge fest.

Die technische Architektur muss später entscheiden, wie Simulationsintervalle, Ereignisse, Prozessfortschritt und unterschiedliche Detailstufen effizient umgesetzt werden.

Dabei gelten folgende Anforderungen:

- Ergebnisse dürfen nicht von der Bildrate abhängen.
- Zeitabhängige Prozesse müssen reproduzierbar bleiben.
- Gleichzeitige Veränderungen benötigen definierte Konfliktregeln.
- Rückkopplungen dürfen keine unkontrollierten Endlosschleifen erzeugen.
- Langsame Prozesse dürfen bei vereinfachter Simulation keine unplausiblen Ergebnisse liefern.

### 10.5 Offline-Fortschritt

Offline-Fortschritt ist grundsätzlich vorgesehen; die bisherige Präferenz sieht eine Begrenzung auf maximal 24 Stunden vor.

Die konkrete Nachberechnung ist offen. Sie muss Prozesse und Ressourcenflüsse konsistent fortsetzen, ohne für jede vergangene Sekunde sämtliche Details vollständig simulieren zu müssen.

---

## 11. Autonomie und Entscheidungsmodelle

Autonomie ist eine Eigenschaft unterschiedlicher Systeme und nicht gleichbedeutend mit künstlicher Intelligenz.

### 11.1 Mehrere Autonomieformen

Die Architektur unterscheidet:

- **Passive Wirkung:** Ein Element beeinflusst seine Umgebung aufgrund seiner Eigenschaften.
- **Reaktive Autonomie:** Ein Phänomen reagiert auf definierte Bedingungen.
- **Selbstregulation:** Ein Phänomen stabilisiert bestimmte eigene Zustände.
- **Adaptive Entwicklung:** Ein System verändert Eigenschaften oder Verhalten aufgrund von Bedingungen und Erfahrungen.
- **Intelligente Entscheidung:** Eine bewusste oder entsprechend organisierte Entität bewertet Situationen und wählt Handlungen.

Diese Formen können sich überschneiden, sind aber nicht identisch.

### 11.2 Keine KI-Pflicht

Nicht jedes Phänomen und nicht jede Lebensform benötigt ein eigenes Entscheidungsmodell, Gedächtnis oder KI-System.

Die meisten autonomen Abläufe sollen mit nachvollziehbaren, datengetriebenen Regeln funktionieren.

Komplexere Entscheidungsmodelle sind dort sinnvoll, wo sie einen tatsächlichen spielerischen Mehrwert erzeugen.

### 11.3 Grenzen der Autonomie

Autonome Systeme dürfen:

- Neue Prozesse auslösen.
- Bestehende Bedingungen verändern.
- Sich anpassen und entwickeln.
- Beziehungen aufbauen oder verändern.
- Neue Phänomene begünstigen.

Sie dürfen nicht ohne nachvollziehbare Regeln und angemessenen Spielkontext bestehende Schöpfungen willkürlich vernichten.

### 11.5 Autonomie als selbstständige Prozessfortführung

Ein Prozess gilt als autonom, wenn er nach seinem Start anhand seiner eigenen Zustände, Eigenschaften und Umgebungsbedingungen weiterlaufen kann, ohne fortlaufende Spieleranweisungen zu benötigen. Autonomie setzt weder Bewusstsein noch Intelligenz voraus.

Autonome Prozesse bleiben begrenzt und regelgebunden. Sie können aktiv bleiben, ruhen, sich verändern oder enden, wenn ihre Voraussetzungen entfallen. Ihre Auswirkungen müssen kausal nachvollziehbar sein. Der Spieler kann relevante Bedingungen beeinflussen, muss aber nicht jeden Prozess permanent beaufsichtigen.

### 11.4 Spielerintervention

Der Spieler kann – abhängig von System und Situation – Prozesse beeinflussen, beschleunigen, verlangsamen, stabilisieren, umlenken, begrenzen oder pausieren.

Die Eingriffsmöglichkeiten sollen die Autonomie nicht ersetzen. Sie geben dem Spieler Einfluss auf die Bedingungen und kritische Entwicklungen.

---

## 12. Entdeckungen, Beobachtung und Erklärbarkeit

Das Universum besitzt einen tatsächlichen Zustand. Der Spieler kennt davon zunächst nur einen Teil.

### 12.1 Tatsächlicher Zustand und Spielerwissen

Die Simulation muss zwischen zwei Ebenen unterscheiden:

- **Weltzustand:** Was im Universum tatsächlich existiert und geschieht.
- **Wissenszustand:** Was der Spieler beobachtet, verstanden, vermutet oder entdeckt hat.

Ein unbekanntes Phänomen besitzt intern bereits seine Eigenschaften und Regeln. Der Spieler muss sie jedoch erst untersuchen.

### 12.2 Entdeckung als Erkenntnisprozess

Eine Entdeckung kann neue Eigenschaften, Beziehungen, Prozessmöglichkeiten oder Phänomenklassen offenbaren.

Sie ist nicht zwangsläufig eine abstrakte Freischaltung.

### 12.3 Kausale Historie

Relevante Entwicklungen sollen eine nachvollziehbare Herkunft besitzen.

Das Spiel muss bei Bedarf die Kette aus Ausgangsbedingungen, Wechselwirkungen, Prozessen und Zustandsänderungen untersuchbar machen.

Die Historie muss nicht jede interne Berechnung dauerhaft speichern. Sie muss jedoch ausreichend Informationen bewahren, um bedeutende Entdeckungen und Veränderungen verständlich zu machen.

### 12.4 Erklärbarkeit ohne Informationsüberladung

Die 3D-Welt bleibt das Zentrum des Spiels.

Informationen sollen kontextbezogen bereitgestellt werden:

- Bei Auswahl eines Phänomens: Identität, Zustand, wichtige Eigenschaften und aktive Prozesse.
- Bei Auswahl einer Resonanzbeziehung: Beteiligte Profile, Wirkung und Stabilität.
- Bei Auswahl eines Energieflusses: Quelle, Ziel, Intensität und Verfügbarkeit.
- Bei einer Lebensform: Entwicklung, Lebensbedingungen und Beziehungen.
- Bei einem Bewusstseinsphänomen: Wahrnehmung, Gedächtnis und bekannte Fähigkeiten, soweit entdeckt.

Eine globale Übersicht darf existieren, soll aber keine permanente Zahlenwand erzeugen.

---

## 13. Schutzregeln und Umgang mit Instabilität

Emergente Entwicklung darf Risiken und Konsequenzen besitzen. Sie darf jedoch nicht in unverständlichen Verlustmechaniken enden.

### 13.1 Grundregeln

- Bestehender Fortschritt wird nicht ohne nachvollziehbaren Prozess vernichtet.
- Kritische Instabilitäten müssen rechtzeitig erkennbar sein.
- Ressourcen verschwinden nicht ohne definierte Ursache.
- Autonome Prozesse besitzen verständliche Voraussetzungen.
- Wichtige Entwicklungen müssen beobachtbar und beeinflussbar sein.
- Irreversible Folgen benötigen einen klaren und angemessenen Spielkontext.

### 13.2 Instabilität ist nicht automatisch Zerstörung

Instabilität kann ein Übergang, eine Transformation oder eine neue Entwicklung ermöglichen.

Sie muss nicht automatisch zum Verlust eines Phänomens führen.

### 13.3 Konsequenzen bleiben möglich

Schutz bedeutet nicht, dass jede Entscheidung folgenlos ist.

Der Spieler darf Risiken eingehen und mit unerwarteten Ergebnissen konfrontiert werden. Entscheidend ist, dass Ursache, Risiko und mögliche Konsequenzen verständlich bleiben und nicht willkürlich eintreten.

---

## 14. Persistenz und Simulationsidentität

Das Universum muss auch über längere Zeiträume konsistent bleiben.

### 14.1 Persistente Identitäten

Wichtige Instanzen benötigen eine stabile Identität, die Zustandsänderungen und Speichervorgänge überdauert.

Dazu gehören insbesondere:

- Phänomen-Instanzen.
- Lebenslinien und wichtige Lebensformen.
- Bewusstseinsformen und deren Identitätskontinuität.
- Bedeutende Beziehungen.
- Laufende oder pausierte Prozesse, sofern sie fortgesetzt werden müssen.
- Entdeckungen und relevante Historie.

### 14.2 Definitionen und Instanzen

Die Trennung aus den Entwicklungsstandards bleibt verbindlich:

- JSON eignet sich für Definitionen, Profile, Regeln und Konfigurationen.
- SQLite dient der persistenten Speicherung strukturierter Instanz- und Spielstandsdaten.

Das konkrete Schema und die Aufteilung einzelner Datentypen sind technische Entscheidungen und werden hier nicht vorweggenommen.

### 14.3 Simulation und Darstellung getrennt speichern

Ein Simulationszustand darf nicht davon abhängen, ob ein 3D-Modell, Partikelsystem oder Audioeffekt geladen ist.

Visuelle und akustische Ressourcen können aus dem fachlichen Zustand abgeleitet und bei Bedarf geladen oder vereinfacht dargestellt werden.

### 14.4 Historie und Speicherumfang

Nicht jede interne Berechnung muss dauerhaft protokolliert werden.

Persistiert werden sollen insbesondere Informationen, die für Identität, Fortsetzung, Kausalität, Entdeckungen und relevante Spielerentscheidungen erforderlich sind.

Die genaue Historientiefe bleibt offen.

---

## 15. Skalierung und Performance

Die Simulation muss mit wachsenden Universen, zahlreichen Phänomenen und komplexen Beziehungen umgehen können.

Die Zielhardware und Qualitätsprofile sind in den Entwicklungsstandards beschrieben. Die Architektur muss diese Randbedingungen berücksichtigen.

### 15.1 Fachliche Genauigkeit und visuelle Detailstufe

Die Simulationsgenauigkeit und die Darstellungsqualität sind getrennte Größen.

Ein weit entferntes Phänomen kann visuell stark vereinfacht werden, ohne dass seine fachliche Identität verloren geht.

### 15.2 Unterschiedliche Simulationsdetailstufen

**Arbeitsmodell:** Nicht jeder Vorgang benötigt jederzeit dieselbe Detailtiefe.

Mögliche Vereinfachungen:

- Zusammenfassung vieler ähnlicher Instanzen.
- Aggregation stabiler oder weit entfernter Prozesse.
- Geringere Aktualisierungsfrequenz bei langsamen Entwicklungen.
- Ereignisorientierte Verarbeitung statt permanenter Einzelprüfung.
- Vereinfachte Darstellung nicht zentraler Phänomene.
- Detaillierte Berechnung bei Beobachtung oder relevanten Interaktionen.

Solche Vereinfachungen müssen die fachlich relevanten Ergebnisse erhalten.

### 15.3 Keine Simulation allein für die Kamera

Die Kamera darf beeinflussen, welche Details dargestellt werden. Sie darf aber nicht bestimmen, ob ein Phänomen existiert oder ob ein wichtiger Prozess tatsächlich stattfindet.

### 15.4 Begrenzung von Komplexität

Die Architektur muss verhindern, dass:

- Jede kleine Eigenschaftsänderung eine unendliche Ereigniskette auslöst.
- Resonanznetzwerke unbegrenzt redundante Beziehungen erzeugen.
- Autonome Systeme unkontrolliert neue Instanzen hervorbringen.
- Gedächtnis- und Historienbestände unbegrenzt wachsen.
- Unwichtige Prozesse dauerhaft dieselbe Rechenleistung beanspruchen.

Die konkreten Grenzwerte und Optimierungsverfahren bleiben technische und spielmechanische Entscheidungen.

---

## 16. Architekturregeln für neue Systeme und Inhalte

Jede zukünftige Mechanik muss in das bestehende Gesamtmodell eingeordnet werden.

Vor der Aufnahme eines neuen Systems oder einer neuen Phänomenklasse sind folgende Fragen zu beantworten:

1. Welches fachliche Problem löst sie?
2. Welche bestehende Zuständigkeit ist betroffen?
3. Ist es eine Grundlage, Eigenschaft, Beziehung, ein Prozess, eine Ressource, ein Phänomen oder ein Zustand?
4. Welche bestehenden Systeme liefern Voraussetzungen?
5. Welche Systeme übernehmen die resultierenden Zustandsänderungen?
6. Welche Ereignisse und Rückkopplungen können entstehen?
7. Wie bleiben Herkunft und Auswirkungen nachvollziehbar?
8. Welche Daten müssen persistent sein?
9. Welche Auswirkungen entstehen auf Performance und Simulationsumfang?
10. Welche Informationen benötigt der Spieler tatsächlich?

Ein neues System ist nur dann sinnvoll, wenn eine eigenständige fachliche Verantwortung besteht. Andernfalls sollte die Mechanik einem vorhandenen System zugeordnet werden.

### 16.1 Keine doppelten Wahrheiten

Eine Information darf nicht von mehreren Systemen unabhängig als maßgeblicher Zustand geführt werden.

Beispiel: Der Energiebestand eines Phänomens wird nicht gleichzeitig im Phänomensystem und im Energiesystem unabhängig berechnet. Das Phänomensystem kann auf den Bestand verweisen oder ihn kontextuell darstellen; die fachliche Bilanz bleibt beim Energiesystem.

### 16.2 Keine versteckten Sonderregeln

Sonderfälle müssen fachlich dokumentiert und in die zuständigen Regeln eingeordnet werden.

Ein Phänomen darf nicht allein deshalb besondere Simulationsrechte erhalten, weil seine Implementierung gerade einfacher wäre.

### 16.3 Datengetriebene Erweiterbarkeit

Neue Phänomen-Definitionen, Profile und Regelvarianten sollen möglichst über Daten ergänzt werden können.

Datengetriebenheit darf jedoch nicht dazu führen, dass komplexe Fachlogik als unübersichtliche Konfiguration oder unkontrollierte Skriptmenge endet.

---

## 17. Akzeptanzkriterien der Gesamtarchitektur

Die übergeordnete Simulationsarchitektur erfüllt ihre Aufgabe, wenn:

- Alle bestehenden Fachsysteme eine klare Zuständigkeit besitzen.
- Grundlagen, Eigenschaften, Beziehungen, Prozesse, Ressourcen, Phänomene und Zustände unterscheidbar bleiben.
- Resonanz und Energie nicht gleichgesetzt werden.
- Phänomenidentität und die darin stattfindenden Prozesse getrennt bleiben.
- Leben nicht automatisch Bewusstsein voraussetzt.
- Autonomie nicht automatisch Intelligenz voraussetzt.
- Bewusstsein nicht auf eine einzelne Ressource oder einen linearen Freischaltpunkt reduziert wird.
- Rückkopplungen und emergente Entwicklungen möglich sind.
- Energie- und Ressourcenänderungen nachvollziehbar bleiben.
- Der tatsächliche Weltzustand vom Spielerwissen getrennt ist.
- Räumliche und globale Wechselwirkungen ohne feste Bauzonen möglich bleiben.
- Die Simulation unabhängig von der Bildrate funktioniert.
- Offline-Fortschritt ohne vollständige Einzelberechnung jeder vergangenen Sekunde möglich bleibt.
- Simulation und Darstellung getrennt sind.
- Neue Systeme ergänzt werden können, ohne bestehende Verantwortlichkeiten zu duplizieren.
- Die Architektur sowohl einfache als auch komplexe Universumsentwicklungen unterstützt.

---

## 18. Offene Architekturentscheidungen

Dieses Dokument schafft einen gemeinsamen Rahmen, legt aber bewusst nicht alle Detailfragen fest.

### 18.1 Prozess- und Ereignismodell

- Wie werden Ereignisse priorisiert und zusammengefasst?
- Welche Prozesse laufen kontinuierlich, welche ereignisorientiert?
- Wie werden konkurrierende Zustandsänderungen aufgelöst?
- Wie werden zyklische Rückkopplungen erkannt und begrenzt?
- Welche Ereignisse benötigen persistente Historie?

### 18.2 Zeitmodell

- Welche Simulationsintervalle oder Zeitskalen werden benötigt?
- Wie werden Prozesse unterschiedlicher Geschwindigkeit synchronisiert?
- Wie wird Offline-Fortschritt effizient und konsistent nachberechnet?
- Wie werden zeitabhängige Zufallsvariationen reproduzierbar gehalten?

### 18.3 Zustands- und Ressourcenmodell

- Welche Ressourcen werden global, lokal oder phänomengebunden geführt?
- Welche Profile benötigen eigenständige Identitäten?
- Wie detailliert müssen Energie- und Ressourcenflüsse bilanziert werden?
- Wie werden gebundene und nicht verfügbare Ressourcen behandelt?

### 18.4 Räumliche Simulation

- Wie werden Einflussreichweiten und Feldüberlagerungen berechnet?
- Wie werden weitreichende Beziehungen effizient verwaltet?
- Wie werden Domains dynamisch erkannt und aktualisiert?
- Wie unterscheiden sich Realm-Regeln technisch und fachlich?

### 18.5 Autonomie und Emergenz

- Welche Autonomiegrade benötigen konkrete Simulationsmodelle?
- Wie werden emergente Phänomene klassifiziert?
- Wie wird die Anzahl autonom entstehender Instanzen sinnvoll begrenzt?
- Welche Formen von Instabilität und Transformation sind zulässig?

### 18.6 Persistenz und Skalierung

- Welche Instanzdaten werden in SQLite gespeichert?
- Welche Definitionen und Regeln werden als JSON verwaltet?
- Wie werden Simulationszustände versioniert und migriert?
- Welche Detailstufen und Aggregationsverfahren werden benötigt?
- Welche Performance-Budgets gelten für die Zielhardware?

Diese Fragen werden in nachfolgenden Architektur- und Technikdokumenten behandelt. Sie dürfen nicht durch beiläufige Annahmen in der Implementierung vorweggenommen werden.

---

## 19. Zentrale Architekturphilosophie

ECHOES simuliert keine Sammlung voneinander unabhängiger Mechaniken. Es simuliert ein Universum, in dem unterschiedliche Formen der Existenz miteinander verbunden sind.

Resonanz verändert Bedingungen. Energie ermöglicht Veränderungen. Prozesse führen Veränderungen aus. Phänomene manifestieren eigenständige Existenz. Leben organisiert und erhält Existenz. Evolution verändert Lebenslinien. Bewusstsein ermöglicht neue Formen der Wahrnehmung, Entscheidung und Einflussnahme.

Keines dieser Systeme erklärt allein das Universum. Erst ihr Zusammenspiel lässt neue Entwicklungen entstehen.

> **Die Architektur soll nicht festlegen, was das Universum hervorbringen muss. Sie soll die Regeln schaffen, unter denen das Universum eigenständig etwas hervorbringen kann.**

Das Ziel ist eine Simulation, deren Komplexität aus nachvollziehbaren Wechselwirkungen entsteht – und in der der Spieler nicht einfach eine Produktionskette optimiert, sondern die Entstehung und Entwicklung eines eigenen Universums erlebt.

---
---

## 20. Netzwerke aus mehreren eigenständigen Phänomenen

Ein Netzwerk aus Phänomenen ist zunächst ein Beziehungsgefüge und keine eigene Phänomen-Instanz. Lokale Wirkungen können sich entlang geeigneter Beziehungen fortsetzen, verzweigen, abschwächen oder enden. Nicht jede theoretische Verbindung wird geprüft und nicht jede Wechselwirkung erzeugt eine neue Manifestation. Eine emergente Netzwerkeigenschaft bleibt von einem möglichen Netzwerkphänomen zu unterscheiden; eine neue Instanz muss alle vier Identitätskriterien des Phänomensystems erfüllen. Energie- und Materiebilanzen verbleiben vollständig in ihren jeweiligen Fachsystemen. Der fünfte Validierungsfall ist in `SIMULATION_WALKTHROUGH_PHENOMENON_NETWORK.md` dokumentiert.

---

## 21. Fragmentierung, Identitätskontinuität und Auflösung

Netzwerkfragmentierung und Phänomenfragmentierung sind getrennte Vorgänge. Beim Zerfall eines Beziehungsnetzwerks bleiben die Identitäten der beteiligten Phänomene grundsätzlich erhalten; nur Beziehungen und daraus hervorgehende gemeinsame Eigenschaften können enden. Bei der Teilung eines einzelnen Phänomens muss das Phänomensystem entscheiden, ob eine Teilmanifestation die ursprüngliche Identität kausal nachvollziehbar fortsetzt oder ob die ursprüngliche Instanz endet und eigenständige Fragmente neue IDs erhalten. Eine Instanz-ID darf niemals vervielfältigt werden. Materie, Energie und Ressourcen werden ausschließlich in ihren jeweiligen Fachsystemen bilanziert. Ruhe, Inaktivität, Fragmentierung und Auflösung bleiben unterscheidbare Zustände. Der sechste Validierungsfall ist in `SIMULATION_WALKTHROUGH_FRAGMENTATION_AND_IDENTITY.md` dokumentiert.

---

## 22. Verschmelzung und Transformation eigenständiger Phänomene

Die Architektur muss Wechselwirkung, Kopplung, Kooperation, gemeinsame Manifestation, Verschmelzung und Transformation als unterschiedliche Vorgänge behandeln. Eine gemeinsame Wirkung oder räumliche Überlagerung beendet keine Identität. Das Interaktionsmodell verwaltet Beziehungen und Prozesse; ausschließlich das Phänomensystem entscheidet über Identitätsfortsetzung, Identitätsende und neue Instanzen.

Bei einer Verschmelzung können beide ursprünglichen Identitäten fortbestehen, eine Identität kann transformiert weitergeführt werden, beide können enden und einer neuen gemeinsamen Identität Platz machen oder der Prozess kann zunächst ohne neue Phänomen-Instanz bleiben. Eine neue Instanz benötigt die vier Phänomenkriterien sowie eine neue ID und nachvollziehbare Herkunft. Eine bestehende ID darf niemals mehreren unabhängigen Manifestationen zugeordnet werden.

Transformation eines einzelnen Phänomens erhält seine ID bei nachvollziehbarer kausaler und organisatorischer Kontinuität. Reversible Kopplung ist von irreversibler Verschmelzung zu unterscheiden. Spätere Fragmentierung folgt den Regeln des sechsten Validierungsfalls; beendete Identitäten werden nicht automatisch wiederhergestellt.

Energie-, Materie- und Ressourcenbestände werden bei Integration oder Verschmelzung ausschließlich durch die jeweiligen Fachsysteme bilanziert. Eine Verschmelzung ist kein automatisches Upgrade und garantiert weder zusätzliche Energie noch größere Stärke, Komplexität oder Bewusstsein.

Der siebte Validierungsfall SIMULATION_WALKTHROUGH_FUSION_AND_TRANSFORMATION.md prüft diese Architekturregeln anhand von Kopplung, Kooperation, Verschmelzung und Transformation.

---

---

*Ende des Arbeitsentwurfs für die übergeordnete Simulationsarchitektur.*
