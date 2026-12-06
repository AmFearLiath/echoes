# ECHOES – Systemmodell

**Dokument:** Ontologie und Zusammenwirken der Simulationssysteme  
**Version:** 0.4  
**Status:** Arbeitsentwurf – mit Resonanz-, Phänomen-, Ressourcen- und Evolutionskonzept abgeglichen  
**Geltungsbereich:** Grundlagen, Eigenschaften, Prozesse, Ressourcen, Phänomene und Zustände der Universumssimulation

---

## 1. Zweck und Einordnung

Dieses Dokument beschreibt, aus welchen grundlegenden Elementen die Simulation von ECHOES besteht und wie diese Elemente miteinander interagieren.

Das Ziel ist kein starrer Produktionsbaum. ECHOES soll ein dynamisches System sein, in dem aus einfachen Grundbedingungen komplexe und teilweise unerwartete Entwicklungen entstehen.

Das Systemmodell bildet die fachliche Grundlage für spätere Detailkonzepte und die technische Architektur. Es legt Begriffe, Beziehungen und Grundregeln fest, ohne bereits jede Formel, jedes Balancing oder jede konkrete Implementierung vorwegzunehmen.

### 1.1 Verhältnis zu anderen Dokumenten

- `FOUNDATION.md` beschreibt Vision, Identität und grundlegende Designprinzipien.
- `GAMEPLAY.md` beschreibt die Spielerrolle, Interaktionen und das Zusammenspiel zwischen Spieler und autonomer Simulation.
- `DEVELOPMENT_STANDARDS.md` beschreibt verbindliche technische und organisatorische Entwicklungsregeln.
- Dieses Dokument beschreibt das fachliche Modell der Simulation.
- `MULTIVERSE.md` wird später Universen, Spielmodi, Regelwerke und deren Beziehungen behandeln.
- `THE_SILENCE.md` wird später den konkreten Einstieg und die ersten Spielminuten ausarbeiten.

### 1.2 Kennzeichnung des Entscheidungsstands

- **Festgelegt:** Bereits gemeinsam beschlossen und Bestandteil des Projektfundaments.
- **Arbeitsmodell:** Eine konkrete Struktur, die sich aus den Beschlüssen ableitet und als Grundlage für die weitere Ausarbeitung dient.
- **Vorschlag:** Eine empfohlene, aber noch nicht abschließend bestätigte Mechanik.
- **Offen:** Muss vor der entsprechenden Implementierung weiter definiert werden.

---

## 2. Das Grundmodell der Existenz

Die Simulation unterscheidet sechs fachliche Kategorien. Sie sind nicht als sechs aufeinanderfolgende Produktionsstufen zu verstehen.

1. **Grundlagen:** Fundamentale Elemente, auf denen Existenz und Entwicklung beruhen.
2. **Eigenschaften:** Merkmale, die Grundlagen, Ressourcen und Phänomene beschreiben.
3. **Prozesse:** Vorgänge, durch die sich Elemente und Zustände verändern.
4. **Ressourcen:** Spielmechanisch nutzbare Größen und Bestände.
5. **Phänomene:** Bestehende Manifestationen, die im Universum auftreten und interagieren.
6. **Zustände:** Momentane oder überdauernde Beschreibungen des Zustands eines Elements oder Phänomens.

Diese Kategorien beantworten unterschiedliche Fragen:

| Kategorie | Leitfrage |
|---|---|
| Grundlagen | Worauf beruht Existenz? |
| Eigenschaften | Was zeichnet etwas aus? |
| Prozesse | Was geschieht und wodurch verändert es sich? |
| Ressourcen | Was kann angesammelt, übertragen oder eingesetzt werden? |
| Phänomene | Was manifestiert sich im Universum? |
| Zustände | In welchem Zustand befindet sich etwas gerade? |

Ein konkretes Objekt kann mehreren Kategorien zugeordnet sein, ohne dass diese Kategorien miteinander vermischt werden. Ein Phänomen besitzt beispielsweise Eigenschaften, durchläuft Prozesse, hat einen aktuellen Zustand und kann Ressourcen erzeugen oder verbrauchen.

---

## 3. Die sechs Grundlagen

Die sechs Grundlagen sind das konzeptionelle Fundament der Existenz in ECHOES. Sie bilden keine starre Hierarchie und müssen nicht alle in jedem Prozess vorkommen.

### 3.1 Echo

**Status: Festgelegt**

Ein Echo ist eine erkennbare Manifestation beziehungsweise Veränderung einer bereits vorhandenen Existenz. Es ist nicht die Ursache oder der Schöpfer dieser Existenz.

THE FIRST EXISTENCE entsteht zuvor spontan und ohne bekannten Auslöser aus dem ursprünglichen Zustand THE SILENCE. THE FIRST ECHO ist die erste erkennbare Manifestation dieser Existenz.

Eigenschaften und Rolle:

- Echos können individuelle Merkmale besitzen.
- Echos können ein Frequenzprofil ausbilden, sobald ihre Eigenschaften eine entsprechende Beschreibung zulassen. Ein Frequenzprofil ist keine zwingende Voraussetzung für die Existenz eines Echos.
- Echos können miteinander interagieren.
- Echos können verstärkt, abgeschwächt, verändert oder gebündelt werden.
- Echos bilden den ersten beobachtbaren Ansatzpunkt für die nachfolgenden Wechselwirkungen.
- Echo kann in späteren Spielmechaniken als grundlegende Ressource auftreten; die Existenz eines Echos und ein verbrauchbarer Echo-Bestand müssen dabei getrennt modelliert werden.

Ein Echo ist nicht mit seiner Frequenz gleichzusetzen. Das Echo ist die Manifestation beziehungsweise das Element; die Frequenz beschreibt eine seiner Eigenschaften.

**Arbeitsmodell:** Ein Echo erhält eine eindeutige Identität und ein eigenes Eigenschaftsprofil. Ob alle Echos eigenständige persistente Objekte sein müssen oder in größeren Mengen statistisch zusammengefasst werden können, wird technisch später entschieden.

### 3.2 Frequenz

**Status: Festgelegt**

Die Frequenz beschreibt eine charakteristische Schwingung beziehungsweise ein Schwingungsprofil eines Echos oder Phänomens.

Frequenz ist zunächst eine Eigenschaft, keine gewöhnliche Ressource.

Mögliche Merkmale eines Frequenzprofils:

- Frequenzwert oder Frequenzbereich.
- Amplitude.
- Phase.
- Stabilität.
- Spektrum beziehungsweise Zusammensetzung.
- Veränderlichkeit über die Zeit.

Diese Merkmale sind ein Arbeitsmodell und noch keine endgültige mathematische Definition.

Frequenzen können:

- Durch Prozesse verändert werden.
- Sich überlagern.
- Kompatibel oder inkompatibel zueinander sein.
- Resonanz auslösen oder verhindern.
- Von Phänomenen erzeugt, beeinflusst oder aufgenommen werden.

**Wichtig:** Frequenzwerte dürfen nicht automatisch zu unzähligen separaten Ressourcentypen führen. Erst eine spielmechanisch relevante, erkennbare und nutzbare Unterscheidung rechtfertigt eine eigene Ressourcenidentität.

### 3.3 Resonanz

**Status: Festgelegt**

Resonanz beschreibt eine Wechselwirkung zwischen Frequenzen oder frequenztragenden Elementen.

Resonanz ist zunächst ein Vorgang beziehungsweise ein dynamischer Zustand. Unter bestimmten Bedingungen kann Resonanz messbare oder speicherbare Ergebnisse hervorbringen, die als Ressource behandelt werden.

Resonanz kann:

- Schwingungen verstärken oder abschwächen.
- Frequenzmuster verändern.
- Energieübertragungen ermöglichen.
- Materie beeinflussen.
- Prozesse stabilisieren oder destabilisieren.
- Neue Phänomene auslösen.
- Bestehende Wechselwirkungen verändern.

Resonanz ist nicht grundsätzlich positiv. Je nach Frequenzbeziehung und Umgebungsbedingungen kann sie harmonisch, neutral, destruktiv oder instabil wirken.

Die Begriffe Harmonie und Dissonanz beschreiben mögliche Arten von Wechselwirkungen, keine getrennten Grundressourcen.

### 3.4 Energie

**Status: Festgelegt**

Energie beschreibt das Potenzial, Veränderungen und Prozesse zu ermöglichen.

Energie kann:

- Durch Phänomene entstehen.
- Von Prozessen aufgenommen und verbraucht werden.
- Übertragen und gespeichert werden.
- In andere nutzbare Formen überführt werden.
- Materie und Frequenzzustände beeinflussen.
- Stabilität und Entwicklung ermöglichen.

**Arbeitsmodell:** Energie wird als Ressource mit mindestens den Merkmalen Bestand, Zufluss und Abfluss behandelt. Ob unterschiedliche Energieformen als getrennte Ressourcen oder als Varianten eines gemeinsamen Energiekonzepts modelliert werden, hängt von ihren tatsächlichen spielmechanischen Unterschieden ab.

### 3.5 Materie

**Status: Festgelegt**

Materie ist verdichtete Existenz. Sie kann aus stabilisierten Prozessen und Wechselwirkungen hervorgehen.

Materie kann:

- Unterschiedliche Eigenschaften und Zustände besitzen.
- Durch Energie und Resonanz verändert werden.
- Energie erzeugen oder binden.
- Strukturen und komplexere Phänomene ermöglichen.
- In andere Materieformen transformiert werden.
- Bestandteil von Sternen, Planeten, Kristallformationen und weiteren Phänomenen sein.

Materie ist nicht automatisch ein einzelner universeller Rohstoff. Unterschiedliche Materieprofile können sich in Dichte, Stabilität, Resonanzverhalten und weiteren Eigenschaften unterscheiden.

### 3.6 Bewusstsein

**Status: Festgelegt**

Bewusstsein beschreibt eine höher entwickelte Form organisierter Existenz.

Es kann aus ausreichend komplexen Bedingungen und Wechselwirkungen hervorgehen. Es ist nicht einfach eine weitere Stufe, die jedes Universum zwingend erreichen muss.

Bewusstsein kann:

- Informationen verarbeiten.
- Muster erkennen.
- Resonanzen beeinflussen.
- Auf Umgebungsbedingungen reagieren.
- Eigenständige Prozesse auslösen.
- Andere Phänomene beeinflussen.
- Neue Formen autonomer Entwicklung ermöglichen.

**Festgelegt:** Bewusstsein ist eine mögliche Organisationsform beziehungsweise ein Entwicklungszustand, keine gewöhnliche Ressource. Ein bewusstes Phänomen ist niemals allein aufgrund seines Bewusstseins ein Ressourcenvorkommen. Ob eine davon getrennte Bewusstseinsessenz oder ein anderer Katalysator überhaupt benötigt wird, bleibt eine offene Designfrage. Eine solche Essenz wäre eigenständig zu definieren und dürfte nicht mit dem bewussten Wesen gleichgesetzt werden.

---

## 4. Eigenschaften und Profile

Eigenschaften beschreiben, wie sich ein Element oder Phänomen verhält. Sie sind nicht automatisch Ressourcen und müssen nicht einzeln gespeichert oder dem Spieler angezeigt werden.

### 4.1 Eigenschaftsbereiche

Mögliche Eigenschaftsbereiche:

- **Schwingung:** Frequenz, Amplitude, Phase und Spektrum.
- **Energetik:** Energiegehalt, Energiefluss und Umwandlungsfähigkeit.
- **Materie:** Dichte, Zusammensetzung, Bindung und Struktur.
- **Stabilität:** Beständigkeit, Störanfälligkeit und Regenerationsfähigkeit.
- **Resonanz:** Kompatibilität, Empfindlichkeit und Verstärkungsverhalten.
- **Komplexität:** Organisationsgrad und Anzahl relevanter Wechselwirkungen.
- **Räumlichkeit:** Position, Ausdehnung, Orientierung und Einflussreichweite.
- **Autonomie:** Fähigkeit, auf Bedingungen zu reagieren und eigene Prozesse auszulösen.

Diese Liste ist erweiterbar. Sie ist keine Vorgabe, dass jedes Element alle Eigenschaften besitzen muss.

### 4.2 Profile statt unkontrollierter Einzelwerte

**Arbeitsmodell:** Zusammengehörige Eigenschaften werden in Profilen gebündelt.

Beispiele:

- Frequenzprofil eines Echos.
- Materieprofil einer Verdichtung.
- Resonanzprofil eines Feldes.
- Stabilitätsprofil eines Phänomens.

Profile ermöglichen Vergleiche und Interaktionen, ohne jede Eigenschaft zu einer eigenen Ressource zu machen.

### 4.3 Relevanzfilter

Eine Eigenschaft wird nur dann zu einer sichtbaren oder spielmechanisch eigenständigen Größe, wenn sie einen erkennbaren Zweck erfüllt.

Dafür sollte mindestens eines gelten:

- Sie verändert relevante Wechselwirkungen.
- Sie beeinflusst die Entwicklung eines Phänomens.
- Sie ermöglicht eine neue Entdeckung oder Entscheidung.
- Sie beeinflusst die Nutzung oder Umwandlung einer Ressource.
- Sie ist für den Spieler verständlich beobachtbar oder experimentell erschließbar.

Rein technische Hilfswerte müssen nicht als Spielinhalt sichtbar werden.

---

## 5. Prozesse und Transformationen

Prozesse beschreiben Veränderungen. Sie verbinden die Grundlagen, Eigenschaften, Ressourcen und Phänomene miteinander.

Ein Prozess besitzt konzeptionell:

- Voraussetzungen.
- Eingangsgrößen.
- Auslösende Bedingungen.
- Eine Regel oder einen Mechanismus.
- Einen zeitlichen Verlauf.
- Ergebnisse und mögliche Nebenwirkungen.
- Einen Zustand und gegebenenfalls Abbruchbedingungen.

### 5.1 Prozessarten

Das folgende Prozessmodell ist eine fachliche Einteilung:

1. **Entstehung:** Etwas Neues manifestiert sich.
2. **Verstärkung:** Eine vorhandene Eigenschaft oder Wirkung nimmt zu.
3. **Abschwächung:** Eine Wirkung nimmt ab.
4. **Resonanzbildung:** Frequenzen treten in eine Wechselwirkung.
5. **Umwandlung:** Eigenschaften oder Ressourcen werden verändert.
6. **Verdichtung:** Aus verteilten oder instabilen Bedingungen entsteht eine konzentrierte Form.
7. **Stabilisierung:** Ein Zustand wird beständiger.
8. **Destabilisierung:** Ein Zustand verliert seine Beständigkeit.
9. **Wachstum und Evolution:** Ein Phänomen entwickelt neue Eigenschaften oder Organisationsformen.
10. **Zerfall und Auflösung:** Eine Manifestation verliert ihre Struktur oder geht in andere Formen über.
11. **Übertragung:** Energie, Einfluss oder andere übertragbare Größen wechseln ihren Wirkungsort.
12. **Kopplung:** Mehrere Phänomene oder Prozesse werden zu einem zusammenhängenden Wirkungsgefüge.

### 5.2 Prozessketten und Rückkopplungen

Prozesse können aufeinander aufbauen, parallel stattfinden und sich gegenseitig beeinflussen.

Beispiel einer möglichen Entwicklung:

1. Zwei bereits frequenztragende Echos treten unter geeigneten Bedingungen in eine Wechselwirkung.
2. Ihre Frequenzprofile ermöglichen eine Resonanzbeziehung.
3. Eine Resonanz entsteht.
4. Die Resonanz verändert die lokalen Bedingungen.
5. Energie wird gebündelt oder übertragen.
6. Unter geeigneten Bedingungen verdichtet sich Materie.
7. Eine Materie-Manifestation entsteht.
8. Das neue Phänomen beeinflusst wiederum Frequenzen und Energieflüsse.

Das Beispiel beschreibt eine mögliche Kette, keine verpflichtende Produktionsreihenfolge.

### 5.3 Rückkopplungen

Ein Prozess kann die Bedingungen verändern, die ihn selbst oder andere Prozesse beeinflussen.

Beispiele:

- Ein Phänomen erzeugt Energie, die seine weitere Entwicklung ermöglicht.
- Eine Resonanz verändert ein Frequenzprofil und damit die Resonanzbedingungen.
- Ein wachsendes Phänomen verändert seine Umgebung und beeinflusst benachbarte Phänomene.
- Bewusstsein kann Bedingungen verändern, die weitere Evolution ermöglichen.

Rückkopplungen sind ein wesentlicher Baustein emergenter Komplexität.

### 5.4 Prozesskontrolle

Der Spieler soll wichtige Prozesse beeinflussen können, ohne jeden einzelnen Simulationsschritt manuell steuern zu müssen.

Mögliche Eingriffe:

- Starten oder ermöglichen.
- Beschleunigen oder verlangsamen.
- Stabilisieren oder destabilisieren.
- Begrenzen oder priorisieren.
- Umlenken oder pausieren.

Welche Eingriffe bei welchen Prozessen sinnvoll sind, wird in den jeweiligen Systemdetails festgelegt.


### 5.5 Evolution und langfristige Entwicklung

Evolution beschreibt langfristige Veränderungen von Phänomenen und organisierten Systemen, sofern relevante Eigenschaften verändert und über Entwicklungszyklen oder stabile Kontinuität weitergegeben werden können.

Nicht jede Veränderung, jedes Wachstum und jede Anpassung ist Evolution. Evolution ist außerdem kein allgemeiner Fortschritt: Entwicklung kann zu Spezialisierung, Vereinfachung, Stabilisierung, Stagnation, Aufspaltung oder Auflösung führen.

Mögliche Träger evolutionärer Entwicklung sind:

- Phänomene mit geeigneter Kontinuität und veränderbaren Eigenschaften.
- Selbstorganisierte Strukturen und wiederkehrende Muster.
- Lebensformen mit eigenen Erhaltungs- und Weitergabemechanismen.
- Bewusstseinsformen, sofern sie eigenständige Entwicklungslinien ausbilden.

Als fachliches Grundmodell sind Variation, Weitergabe oder Erhaltung von Merkmalen sowie unterschiedliche Konsequenzen unter gegebenen Umweltbedingungen relevant. Die Mechanismen müssen nicht biologisch sein und können je nach Organisationsform variieren.

Resonanz, Ressourcen, Energieflüsse und Umweltbedingungen können Entwicklung beeinflussen. Sie erzeugen aber nicht automatisch Evolution. Der Spieler verändert Bedingungen und mögliche Selektionsfaktoren, ohne ein bestimmtes Ergebnis garantieren zu können.

Die allgemeinen Regeln langfristiger Evolution und Entwicklungslinien sind in `EVOLUTION_SYSTEM.md` beschrieben. Lebensentstehung, lebensspezifische Entwicklung, Reproduktion, Vererbung und Ökosysteme werden in `EVOLUTION_AND_LIFE_SYSTEM.md` konkretisiert. Die Definition von Bewusstsein und Intelligenz liegt bei `CONSCIOUSNESS_AND_INTELLIGENCE_SYSTEM.md`.

---

## 6. Ressourcenmodell

Ressourcen sind nutzbare Bestände oder Größen, die innerhalb eines definierten Prozesses einen konkreten Zweck erfüllen können. Sie können angesammelt, übertragen, umgewandelt, gebunden, freigesetzt oder eingesetzt werden.

Nicht jede Grundlage, Eigenschaft, jeder Messwert oder Prozess ist eine Ressource. Eine Größe wird nur dann als eigenständige Ressource geführt, wenn sie einen nachvollziehbaren Bestand oder eine nutzbare Ausprägung besitzt und sich daraus ein relevanter spielmechanischer Zweck ergibt.

Die verbindlichen Detailregeln zu Ressourcenidentität, Beständen, Flüssen, Verfügbarkeit, Gewinnung und Besitz sind in `RESOURCE_SYSTEM.md` festgelegt. Erkenntnisse bleiben Spielerwissen und werden im `DISCOVERY_AND_KNOWLEDGE_SYSTEM.md` verwaltet.

### 6.1 Abgrenzung der Kategorien

Das System unterscheidet:

- **Grundlagen:** Fundamentale Elemente der Existenz.
- **Eigenschaften:** Merkmale, die Elemente und ihr Verhalten beschreiben.
- **Messwerte:** Quantifizierte Zustände oder Verläufe.
- **Prozesse:** Vorgänge, die Elemente oder Zustände verändern.
- **Flüsse:** Übertragungen oder Veränderungen pro Zeiteinheit.
- **Ressourcen:** Nutzbare Bestände oder nutzbare Größen.
- **Erkenntnisse:** Wissen des Spielers über das Universum.

Eine Eigenschaft wie Frequenz, ein Messwert wie Resonanzintensität oder eine aktive Resonanzbeziehung wird nicht allein durch ihre Messbarkeit zu einer Ressource.

### 6.2 Ressourcenklassen

Das übergreifende Arbeitsmodell unterscheidet:

1. **Fundamentale Ressourcen:** Nutzbare Bestände, die mit Grundlagen wie Energie oder Materie verbunden sein können. Die Grundlage selbst ist nicht automatisch ein sammelbarer Bestand.
2. **Abgeleitete Ressourcen:** Bestände, die aus nachvollziehbaren Prozessen und Wechselwirkungen hervorgehen.
3. **Phänomen-Essenzen und seltene Katalysatoren:** Besondere, nicht garantierte Katalysatoren, die vom Phänomen selbst getrennt bleiben.
4. **Autonom erzeugte Ressourcen:** Bestände, die durch natürliche oder autonome Prozesse entstehen, ohne dass der Spieler sie direkt erzeugen muss.

Diese Klassen sind keine Produktionsstufen und keine verpflichtende Reihenfolge.

### 6.3 Bestand, Fluss und Verfügbarkeit

Für jede relevante Ressource sind drei Aspekte getrennt zu betrachten:

- **Bestand:** Die aktuell vorhandene Menge innerhalb eines Bezugsbereichs.
- **Fluss:** Zu- oder Abnahme beziehungsweise Übertragung pro Zeiteinheit.
- **Verfügbarkeit:** Der Anteil eines Bestands, der unter den aktuellen Bedingungen tatsächlich genutzt werden kann.

Eine Ressource kann lokal konzentriert, global verteilt, in einem Phänomen gebunden oder für einen bestimmten Prozess ungeeignet sein. Ein global vorhandener Bestand bedeutet daher nicht automatisch lokale Verfügbarkeit.

### 6.4 Energie, Materie und Resonanz

Energie kann als Zustand, Feld, Bestand oder Fluss auftreten. Ein Energiefluss ist nicht automatisch speicherbar oder ein Inventargegenstand. Speicherbare Energie wird nur dann als Spielerressource behandelt, wenn Speicherung oder gezielte Nutzung eine eigenständige Spielentscheidung ermöglicht.

Materie kann als verteilte Konzentration, gebundener Bestandteil einer Struktur oder abtrennbarer Bestand auftreten. Sie ist kein automatisch einheitlicher Rohstoff.

Resonanz bleibt eine Beziehung beziehungsweise Wechselwirkung. Ein Resonanzprodukt kann nur dann Ressource sein, wenn ein eigenständiger, nutzbarer Bestand entsteht. Nicht jede Resonanz erzeugt ein solches Produkt.

Ein Echo ist nicht automatisch ein verbrauchbarer Echo-Bestand. Bewusstsein ist nicht automatisch ein sammelbarer Gegenstand. Erkenntnisse gehören grundsätzlich zum Spielerwissen und nicht zum physischen Ressourcenbestand.

### 6.5 Herkunft, Umwandlung und Lebenszyklus

Ressourcen entstehen aus nachvollziehbaren Prozessen. Sie können akkumulieren, gebunden, übertragen, umgewandelt, verbraucht, freigesetzt oder aufgelöst werden.

Ihre Herkunft kann relevant sein, wenn sie Verhalten, Qualität, Seltenheit oder Konsequenzen beeinflusst. Nicht jeder gewöhnliche Bestand benötigt eine individuelle Historie.

Gewinnung und Umwandlung können Auswirkungen auf Phänomene und Prozesse haben. Diese Konsequenzen müssen aus den Systemregeln hervorgehen und dürfen nicht als willkürliche Strafe eingesetzt werden.

### 6.6 Ressourcen und Spielerbesitz

Das System trennt:

- Universumsbestand.
- Lokale oder phänomengebundene Bestände.
- Tatsächlich vom Spieler gewonnene Bestände.
- Ressourcen in Übertragung oder Transport.

Nicht jede Ressource muss gesammelt, gespeichert, transportiert oder gehandelt werden. Viele Ressourcen wirken unmittelbar im Universum und ermöglichen Prozesse, ohne jemals ins Spielerinventar zu gelangen.

### 6.7 Leitregeln

- Ressourcen entstehen aus dem Universum und nicht aus einer bloßen Liste von Produktionsrezepten.
- Eigenschaften, Messwerte, Prozesse und Flüsse werden nicht automatisch zu Ressourcentypen.
- Ressourcentypen benötigen einen relevanten funktionalen Unterschied.
- Autonome Prozesse können Ressourcen ohne direkte Spielereingabe hervorbringen oder verändern.
- Ressourcenvielfalt darf nicht in Mikromanagement oder künstliche Ressourcensenken münden.
- Das Universum bleibt die primäre Quelle und der eigentliche Träger seiner Ressourcen.

Die konkrete Klassifikation, Profile, Gewinnung, Speicherung, Automatisierung und spätere Handelsregeln sind in `RESOURCE_SYSTEM.md` beschrieben.

---

## 7. Phänomene – die Manifestationen im Universum

Phänomene sind die im Universum existierenden Manifestationen von Grundlagen, Eigenschaften und Prozessen.

Sie sind keine gewöhnlichen Gebäude oder austauschbaren Ressourcenvorkommen. Sie können eigenständige Identitäten, Lebenszyklen und Wechselwirkungen besitzen.

### 7.1 Grundlegende Merkmale

Ein Phänomen kann besitzen:

- Eindeutige Identität.
- Phänomenklasse oder Definition.
- Räumliche Position und Ausdehnung.
- Eigenschaftsprofile.
- Aktuellen Zustand.
- Zugehörige Prozesse.
- Beziehungen zu anderen Phänomenen.
- Ressourcenbestände oder Ressourcenflüsse.
- Entwicklungs- und Evolutionsgeschichte.
- Autonomiegrad.

Welche Merkmale tatsächlich benötigt werden, hängt von der jeweiligen Phänomenklasse ab.

### 7.2 Vorgeschlagene Phänomenfamilien

Die folgenden Familien sind eine Strukturierung des bisherigen Konzepts und noch keine abschließende Taxonomie.

1. **Ursprüngliche Phänomene:** frühe Echos und Manifestationen der Existenz sowie – sofern entsprechende Eigenschaften entstanden sind – elementare Frequenzfelder. Impulse können als zeitlich begrenzte Ereignisse auftreten, sind aber nicht mit THE FIRST EXISTENCE oder THE FIRST ECHO gleichzusetzen.
2. **Resonanzphänomene:** Resonanzwirbel, harmonische Muster, Resonanzfelder.
3. **Materiephänomene:** Materiewolken, Verdichtungen, Kristallformationen.
4. **Stellare Phänomene:** Sterne, stellare Energiequellen, Gravitationsphänomene.
5. **Lebensphänomene:** Organismen, Lebensräume, autonome Evolutionssysteme.
6. **Bewusstseinsphänomene:** Bewusstseinsformen und intelligente autonome Systeme.
7. **Unbekannte Phänomene:** Neu entdeckte Manifestationen, die noch keiner bekannten Familie zugeordnet sind.

Phänomenfamilien dienen der Orientierung und Klassifizierung. Sie dürfen die Entstehung neuartiger Phänomene nicht künstlich begrenzen.

### 7.3 Phänomen-Definition und Phänomen-Instanz

Eine Phänomen-Definition beschreibt eine mögliche Klasse mit ihren allgemeinen Regeln und Eigenschaften.

Eine Phänomen-Instanz ist ein konkretes Exemplar in einem Universum.

Die Definition legt beispielsweise fest:

- Welche Eigenschaften grundsätzlich vorkommen können.
- Welche Prozesse möglich sind.
- Welche Wechselwirkungen unterstützt werden.
- Welche Zustände und Übergänge existieren können.
- Welche Ressourcen erzeugt, gebunden oder verbraucht werden können.

Die Instanz enthält ihren individuellen Zustand, ihre Position, ihre Werte und ihre Entwicklung.

### 7.4 Lebenszyklus

**Arbeitsmodell:** Ein Phänomen kann einen Lebenszyklus durchlaufen:

1. Bedingungen entstehen.
2. Eine Manifestation wird ausgelöst.
3. Das Phänomen bildet sich aus.
4. Es erreicht einen stabilen oder aktiven Zustand.
5. Es interagiert mit seiner Umgebung.
6. Es entwickelt sich, verändert sich oder reproduziert bestimmte Muster.
7. Es kann sich transformieren, zerfallen oder auflösen.

Nicht jedes Phänomen muss alle Phasen durchlaufen. Manche können dauerhaft bestehen, andere sind kurzlebig oder zyklisch.

### 7.5 Autonomie

Phänomene können unterschiedliche Grade an Eigenständigkeit besitzen.

Mögliche Stufen:

- **Reaktiv:** Reagiert auf äußere Bedingungen.
- **Aktiv:** Führt unter bestimmten Bedingungen eigene Prozesse aus.
- **Adaptiv:** Passt Eigenschaften oder Verhalten an veränderte Bedingungen an.
- **Evolutiv:** Entwickelt neue Eigenschaften oder Organisationsformen.
- **Autonom:** Kann komplexe Prozesse und Wechselwirkungen eigenständig koordinieren.

Diese Stufen sind eine mögliche Klassifizierung, keine bereits festgelegte technische Implementierung.

---

## 8. Phänomen-Essenzen

**Status: Grundidee festgelegt; genaue Mechanik offen.**

Phänomen-Essenzen sind seltene und wertvolle Katalysatoren, die mit außergewöhnlichen Phänomenen oder besonderen Ereignissen verbunden sind.

Sie sind nicht mit dem Phänomen selbst gleichzusetzen.

### 8.1 Grundprinzip

- Ein Phänomen kann dauerhaft im Universum bestehen bleiben.
- Eine Essenz kann aus ihm hervorgehen oder durch ein besonderes Ereignis verfügbar werden.
- Die Gewinnung einer Essenz muss nicht zwangsläufig das Phänomen zerstören.
- Eine Essenz kann begrenzt, selten oder einmalig sein.
- Essenzen sollen besondere Entscheidungen und Entwicklungen ermöglichen.

### 8.2 Mögliche Gewinnungsarten

**Vorschläge zur späteren Prüfung:**

- Natürliche Absonderung durch einen außergewöhnlichen Prozess.
- Gewinnung während eines seltenen Entwicklungsstadiums.
- Extraktion mit möglichen Auswirkungen auf Stabilität oder Entwicklung.
- Entstehung als Nebenprodukt einer besonderen Wechselwirkung.
- Entdeckung nach Abschluss einer außergewöhnlichen Evolution.
- Einmalige Essenzfreisetzung bei Transformation oder Auflösung eines Phänomens.

### 8.3 Mögliche Verwendungen

- Freischalten besonderer Phänomenklassen.
- Ermöglichen außergewöhnlicher Transformationen.
- Erschaffen oder verändern besonderer kosmischer Eigenschaften.
- Entdecken oder beeinflussen seltener Naturgesetze.
- Auslösen einzigartiger Wechselwirkungen.
- Ermöglichen besonderer Entwicklungen.

### 8.4 Wert und Konsequenzen

Essenzen sollen wertvoll sein, weil sie seltene Möglichkeiten eröffnen – nicht nur, weil ihre Zahl künstlich begrenzt ist.

Ihre Gewinnung und Verwendung muss nachvollziehbare Konsequenzen besitzen. Das System soll keine Routine fördern, bei der bedeutende Phänomene nur als Rohstoffquelle betrachtet werden.

**Offen:** Ob Essenzen universumsgebunden, handelbar, teilbar, übertragbar oder multiversell nutzbar sein können, wird im Multiversum- und Wirtschaftskonzept entschieden.

---

## 9. Zustandsmodell

Zustände beschreiben, wie sich ein Element, Prozess oder Phänomen zu einem bestimmten Zeitpunkt verhält.

Ein Zustand ist nicht automatisch eine eigene Objektklasse oder Ressource.

### 9.1 Zustandsbereiche

Mögliche Zustandsbereiche:

- **Existenz:** Nicht manifestiert, entstehend, vorhanden, aufgelöst.
- **Stabilität:** Stabil, schwankend, instabil, kollabierend.
- **Aktivität:** Inaktiv, ruhend, aktiv, überlastet.
- **Entwicklung:** Unentwickelt, wachsend, transformierend, evolutiv.
- **Resonanz:** Ungebunden, harmonisch, gekoppelt, dissonant.
- **Autonomie:** Reaktiv, aktiv, adaptiv, autonom.

Diese Begriffe sind Beispiele für Zustandswerte. Die endgültigen Zustandsautomaten werden je System festgelegt.

### 9.2 Zustandsübergänge

Zustandswechsel erfolgen durch definierte Bedingungen und Prozesse.

Beispiele:

- Ein instabiles Phänomen wird durch Energiezufuhr stabilisiert.
- Eine Resonanz überschreitet eine Schwelle und löst eine Manifestation aus.
- Ein Phänomen entwickelt durch anhaltende Wechselwirkungen neue Eigenschaften.
- Ein Prozess pausiert, weil eine notwendige Ressource nicht verfügbar ist.

Zustandsübergänge müssen nachvollziehbar sein. Ein Zustand darf nicht ohne definierte Ursache wechseln.

### 9.3 Zustand und Historie

Der aktuelle Zustand allein erklärt nicht immer, wie ein Phänomen entstanden ist.

**Arbeitsmodell:** Für relevante Ereignisse wird eine begrenzte, nachvollziehbare Historie geführt. Sie kann beispielsweise Entstehung, Transformationen, Entdeckungen und wichtige Wechselwirkungen enthalten.

Eine vollständige Protokollierung jedes Simulationsschritts ist nicht vorgesehen. Umfang und Aufbewahrung der Historie müssen Performance und Speicherbedarf berücksichtigen.

---

## 10. Räumliche Beziehungen und Einfluss

Der Raum ist ein freier Schöpfungsraum. Phänomene können grundsätzlich überall entstehen und positioniert werden.

Räumliche Beziehungen können die Wechselwirkungen beeinflussen.

### 10.1 Räumliche Merkmale

- Position.
- Orientierung.
- Ausdehnung.
- Entfernung.
- Einflussreichweite.
- Überlappung.
- Räumliche Verbindung.

### 10.2 Lokale und globale Wechselwirkungen

Lokale Wechselwirkungen entstehen zwischen Phänomenen in räumlicher Nähe oder innerhalb überlappender Einflussbereiche.

Globale Wechselwirkungen können über größere Entfernungen entstehen, wenn geeignete Bedingungen oder Verbindungen vorhanden sind.

### 10.3 Einfluss statt Bauplatzlogik

Domains sind keine Grundstücke. Sie können als emergente Einflussbereiche aus Eigenschaften, Phänomenen und Beziehungen hervorgehen.

Ein Bereich kann beispielsweise durch starke Resonanz, hohe Materiedichte oder komplexe Lebensprozesse geprägt werden.

**Offen:** Das genaue räumliche Wirkungsmodell, Distanzen, Ausbreitung, Dämpfung und mögliche nichtlokale Verbindungen werden in einem eigenen Raum- und Wechselwirkungsmodell festgelegt.

---

## 11. Wechselwirkungen und Synergien

Wechselwirkungen sind die Verbindung zwischen den Kategorien des Systemmodells.

Sie können Eigenschaften verändern, Prozesse auslösen, Ressourcen erzeugen und Phänomene hervorbringen.

### 11.1 Grundformen

- Grundlage beeinflusst Grundlage.
- Eigenschaft beeinflusst Eigenschaft.
- Prozess verändert Eigenschaft oder Zustand.
- Phänomen erzeugt oder verändert Ressourcen.
- Phänomen beeinflusst anderes Phänomen.
- Ressource ermöglicht oder begrenzt einen Prozess.
- Zustand verändert die möglichen Reaktionen eines Elements.
- Räumliche Beziehung verändert Stärke oder Möglichkeit einer Wechselwirkung.

### 11.2 Beispiele für mögliche Synergien

Die folgenden Beispiele illustrieren das Modell und sind keine abschließend festgelegten Rezepte:

| Kombination | Mögliche Wirkung |
|---|---|
| Resonanz + Materie | Veränderung oder Stabilisierung der Materieverdichtung |
| Materie + stellare Energie | Auslösung oder Förderung stellarer Prozesse |
| Stellarenergie + Leben | Einfluss auf Entwicklung und Lebensbedingungen |
| Resonanz + Leben | Förderung komplexer biologischer oder bewusstseinsnaher Muster |
| Materie + unbekanntes Phänomen | Entstehung neuer Materialeigenschaften |
| Bewusstsein + Resonanz | Gezielte Veränderung komplexer Resonanzmuster |

### 11.3 Synergien sind bedingt

Eine Kombination darf nicht automatisch immer dasselbe Ergebnis liefern.

Das Ergebnis kann abhängig sein von:

- Eigenschaften und Profilen.
- Intensität und Dauer.
- Räumlicher Beziehung.
- Vorhandenen Phänomenen.
- Aktuellen Zuständen.
- Naturgesetzen.
- Verfügbaren Ressourcen.
- Bereits aktiven Prozessen.

Dadurch entstehen Experimente und Entdeckungen, ohne dass Ergebnisse beliebig oder unerklärlich werden.

---

## 12. Emergenz und Entdeckung

Emergenz entsteht, wenn das Zusammenspiel verständlicher Regeln Ergebnisse hervorbringt, die nicht als einzelne starre Spielskripte vorgegeben sein müssen.

### 12.1 Grundregeln

- Ergebnisse müssen aus nachvollziehbaren Bedingungen entstehen.
- Zufall darf Variation erzeugen, aber keine willkürliche Spielwelt.
- Ähnliche Bedingungen sollen vergleichbare Ergebnisse ermöglichen.
- Relevante Abweichungen müssen auf Eigenschaften, Zustände oder Umgebungsbedingungen zurückführbar sein.
- Neue Ergebnisse dürfen bestehende Regeln erweitern, aber nicht beliebig außer Kraft setzen.

### 12.2 Entdeckungsarten

**Arbeitsmodell:**

- **Bekannte Zusammenhänge:** Dem Spieler bereits bekannte Wechselwirkungen.
- **Experimentelle Entdeckungen:** Neue Kombinationen oder Bedingungen, die der Spieler selbst herausfindet.
- **Verborgene Entdeckungen:** Seltene Ergebnisse, die besondere Konfigurationen, Zeitpunkte oder Naturgesetze voraussetzen.
- **Emergente Entdeckungen:** Unerwartete, aber regelkonforme Ergebnisse aus dem Zusammenspiel bereits bekannter Systeme.

### 12.3 Nachvollziehbarkeit

Eine Entdeckung soll nicht nur als Meldung erscheinen. Der Spieler soll möglichst verstehen können:

- Welche Bedingungen beteiligt waren.
- Welche Eigenschaften eine Rolle spielten.
- Welcher Prozess das Ergebnis ausgelöst hat.
- Ob das Ergebnis reproduzierbar ist.
- Welche neuen Möglichkeiten daraus entstehen.

Nicht alle Details müssen sofort offengelegt werden. Entdeckung darf Geheimnisse bewahren, soll aber nicht willkürlich wirken.

---

## 13. Autonome Simulation und Spielerinteraktion

Die Simulation entwickelt sich eigenständig, bleibt aber durch den Spieler beeinflussbar.

### 13.1 Autonome Entwicklung

- Phänomene führen definierte Prozesse aus.
- Prozesse reagieren auf Ressourcen und Umgebungsbedingungen.
- Wechselwirkungen können weitere Prozesse auslösen.
- Zustände verändern sich über die Simulationszeit.
- Neue Phänomene können entstehen.
- Entwicklungslinien können sich autonom verändern, aufspalten, stagnieren oder verschwinden.
- Das Universum kann komplexer werden, ohne dass jede Entwicklung manuell gestartet werden muss.

### 13.2 Rolle des Spielers

Der Spieler kann:

- Neue Bedingungen schaffen.
- Phänomene direkt beeinflussen.
- Ressourcen und Energie gezielt einsetzen.
- Prozesse lenken.
- Wechselwirkungen untersuchen.
- Instabilitäten kontrollieren.
- Entwicklungen beschleunigen oder begrenzen.

### 13.3 Verständlichkeit und Schutz

- Kritische Zustände müssen erkennbar sein.
- Ressourcenengpässe sollen Prozesse verlangsamen oder pausieren, statt willkürlich Fortschritt zu vernichten.
- Bestehende Schöpfungen werden durch normale autonome Entwicklung nicht unkontrolliert zerstört.
- Zerstörung und irreversible Verluste benötigen klar definierte Regeln und müssen zum jeweiligen Spielmodus passen.
- Die Spielmodi und Regelwerke können bewusst andere Risikoprofile festlegen.

---

## 14. Zeit, Fortschritt und Offline-Entwicklung

Das Systemmodell muss zeitabhängige Prozesse unterstützen, ohne die Simulation an die Bildrate zu binden.

### 14.1 Simulationszeit

- Prozesse besitzen zeitliche Verläufe.
- Produktions- und Verbrauchsraten beziehen sich auf Simulationszeit.
- Die Darstellung kann unabhängig davon mit einer anderen Bildrate laufen.
- Simulationsschritte müssen in geeigneten Intervallen berechnet werden können.
- Ereignisse und Zustandsübergänge müssen zeitlich nachvollziehbar sein.

### 14.2 Offline-Fortschritt

**Vorläufige Projektentscheidung aus dem bisherigen Konzept:** Begrenzter Offline-Fortschritt mit maximal 24 Stunden.

Die konkrete Nachberechnung ist noch offen.

Sie muss berücksichtigen:

- Aktive und pausierte Prozesse.
- Ressourcenbestände und verfügbare Kapazitäten.
- Zustandsübergänge.
- Begrenzungen und Stabilitätsbedingungen.
- Autonome Entwicklungen.
- Schutz vor unkontrolliertem Verlust.
- Spätere Multiplayer- und Zeitkonflikte.

Nicht jeder Simulationsschritt muss während der Offline-Zeit einzeln ausgeführt werden. Eine geeignete Nachberechnung muss dieselben fachlichen Regeln berücksichtigen.

---

## 15. Systembeziehungen im Überblick

Das folgende Schema zeigt die konzeptionellen Beziehungen. Pfeile stehen für mögliche Einflüsse und keine starre Produktionsreihenfolge.

```mermaid
flowchart TD
    F[Grundlagen] --> P[Eigenschaften und Profile]
    P --> X[Prozesse und Wechselwirkungen]
    X --> S[Zustandsänderungen]
    X --> R[Ressourcen entstehen oder verändern sich]
    X --> H[Phänomene manifestieren sich]
    H --> P
    H --> X
    H --> R
    R --> X
    S --> X
    H --> S
    H --> V[Evolution und langfristige Entwicklung]
    V --> P
    V --> H
    V --> E[Entdeckungen]
    E --> C[Spielerentscheidungen]
    C --> X
    C --> H
```

Die Darstellung ist bewusst vereinfacht. In der tatsächlichen Simulation bestehen wechselseitige Beziehungen und parallele Prozesse.

### 15.1 Zentrale Erkenntnis

Ein Phänomen ist nicht einfach das Endprodukt einer Ressourcenproduktion. Es kann gleichzeitig:

- Manifestation eines Prozesses sein.
- Eigenschaften besitzen.
- Ressourcen erzeugen oder binden.
- Andere Prozesse auslösen.
- Seine Umgebung verändern.
- Sich autonom entwickeln.
- Neue Entdeckungen ermöglichen.

Damit wird das Universum zu einem zusammenhängenden System und nicht zu einer Ansammlung unabhängiger Produktionsobjekte.

---

## 16. Leitregeln für die spätere Implementierung

Aus dem Systemmodell ergeben sich folgende fachliche Regeln:

1. Grundlagen, Eigenschaften, Prozesse, Ressourcen, Phänomene und Zustände bleiben begrifflich getrennt.
2. Keine Eigenschaft wird automatisch zu einer Ressource.
3. Keine Wechselwirkung muss zwangsläufig eine neue Ressource erzeugen.
4. Ressourcenidentitäten benötigen einen nachvollziehbaren spielmechanischen Nutzen.
5. Phänomene besitzen eine eigenständige Identität und können über ihre Lebensdauer hinweg bestehen.
6. Phänomen-Essenzen sind vom Phänomen selbst getrennt.
7. Prozesse benötigen definierte Voraussetzungen und nachvollziehbare Ergebnisse.
8. Zustandsübergänge müssen durch Regeln oder Ereignisse begründet sein.
9. Emergenz entsteht aus nachvollziehbaren Wechselwirkungen.
10. Zufall darf Vielfalt erzeugen, aber keine willkürlichen Ergebnisse.
11. Autonome Entwicklung darf bestehende Schöpfungen nicht unkontrolliert vernichten.
12. Die Simulation bleibt unabhängig von der grafischen Darstellung.
13. Die Datenstruktur muss neue Eigenschaften, Ressourcen und Phänomene ermöglichen, ohne unkontrollierte Sonderfälle zu erzeugen.
14. Spielmodi und Regelwerke dürfen unterschiedliche Konsequenzen festlegen, ohne das grundlegende Existenzmodell zu duplizieren.

---

## 17. Offene Fragen und nächste Ausarbeitung

Dieses Dokument schafft das gemeinsame Begriffs- und Beziehungsmodell. Für eine belastbare Implementierung müssen unter anderem folgende Punkte weiter ausgearbeitet werden:

### 17.1 Mathematisches Modell

- Wie werden Frequenz, Amplitude, Phase und Spektrum konkret repräsentiert?
- Wie wird Resonanzkompatibilität berechnet?
- Wie werden Verstärkung, Dämpfung und Dissonanz modelliert?
- Wie entstehen stabile oder instabile Zustände?
- Wie werden Wechselwirkungen reproduzierbar berechnet?

### 17.2 Ressourcen

- Welche Ressourcen existieren in der ersten Spielphase konkret?
- Wann wird ein Eigenschaftsprofil zu einer eigenständigen Ressourcenidentität?
- Wie werden Ressourcen global, lokal oder phänomengebunden verwaltet?
- Wie funktionieren Übertragung, Speicherung und Durchsatz?
- Wie werden seltene Essenzen gewonnen und verwendet?

### 17.3 Phänomene

- Welche Phänomene sind für den Einstieg erforderlich?
- Welche Lebenszyklen und Zustandsautomaten benötigt jede Phänomenfamilie?
- Wie werden autonome Entwicklungsgrade definiert?
- Wie entstehen neue Phänomenklassen?
- Wie werden Identität und Historie gespeichert?

### 17.4 Simulation

- Wie werden Prozesse zeitlich getaktet?
- Wie werden große Mengen von Phänomenen effizient simuliert?
- Wie funktionieren lokale und globale Wechselwirkungen?
- Wie werden Offline-Fortschritt und Nachberechnung umgesetzt?
- Welche Ereignisse müssen dauerhaft gespeichert werden?

### 17.5 Spielerführung

- Welche Eigenschaften sind sichtbar?
- Welche Informationen werden erst durch Experimente entdeckt?
- Wie erklärt das Spiel komplexe Wechselwirkungen?
- Wie bleibt die Bedienung trotz emergenter Komplexität zugänglich?

Diese Fragen werden in den folgenden Detaildokumenten beantwortet. Bis dahin sind die entsprechenden Aussagen als Arbeitsmodell oder offen zu behandeln.

---

## 18. Nächster Design-Meilenstein

Nach dem Systemmodell wird der Einstieg **The Silence → The Awakening** konkret ausgearbeitet.

Dafür wird zunächst ein bewusst kleiner, vollständig nachvollziehbarer Ausschnitt des Modells ausgewählt:

- Das erste Echo.
- Seine bis dahin ausgebildeten Eigenschaften und – sofern vorhanden – sein Frequenzprofil.
- Die erste Resonanz.
- Die erste Energieveränderung.
- Das erste Phänomen.
- Der erste autonome Prozess.
- Die erste Entdeckung.

Der Einstieg soll zeigen, dass das Systemmodell funktioniert und ein emotionales Erlebnis erzeugt. Er soll nicht versuchen, bereits alle späteren Grundlagen und Phänomenfamilien einzuführen.

---

*Ende des Systemmodells – Arbeitsentwurf Version 0.3.*
