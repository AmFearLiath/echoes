# ECHOES – The Symphony of Creation
## Player Interface Concept

**Dokument:** Zusammenhängendes UI-/UX-Konzept für die Spieleroberfläche  
**Version:** 0.2  
**Status:** Konzeptentwurf – Informationsarchitektur, visuelle Hierarchie und zentrale UI-Verhalten vorgeschlagen; konkrete Maße, Eingabebelegung und visuelle Assets bleiben offen  
**Zuordnung:** Game Design / UI / UX  
**Grundlagen:** `FOUNDATION.md`, `GAMEPLAY.md`, `THE_SILENCE.md`, `THE_AWAKENING.md`, `PLAYER_CAPABILITIES.md`, `PLAYER_INTERACTION_MODEL.md`  
**Zweck:** Dieses Dokument beschreibt eine zusammenhängende Benutzeroberfläche für ECHOES. Es legt fest, wie Weltansicht, Navigation, Fokus, Informationen, Werkzeuge, Zeitverlauf und Systemnavigation zusammenspielen, ohne das Universum durch ein dauerhaft sichtbares HUD zu verdrängen.

---

## 1. Leitidee

Die Benutzeroberfläche von ECHOES ist kein Kontrollzentrum, das zufällig ein Universum im Hintergrund zeigt. Sie ist eine zurückhaltende Vermittlungsschicht zwischen Spieler und Universum.

**Das Universum ist die Bühne. Die Oberfläche ist das Instrument, mit dem der Spieler es wahrnimmt und versteht.**

Daraus folgen fünf Leitprinzipien:

- **World first:** Die Welt bleibt der primäre Blickpunkt und möglichst jederzeit sichtbar.
- **Context over clutter:** Es werden nur Informationen und Aktionen eingeblendet, die im aktuellen Zusammenhang sinnvoll sind.
- **Progressive disclosure:** Komplexität wird schrittweise und bei Bedarf sichtbar, nicht von Beginn an vollständig präsentiert.
- **Clarity without certainty:** Bekannte Fakten, Beobachtungen, Hypothesen und unbekannte Informationen müssen unterscheidbar bleiben.
- **One coherent interface:** Cosmic Diorama und Living Universe verwenden dieselbe Bedienlogik und denselben Simulationszustand.

Die Oberfläche soll ruhig, präzise und hochwertig wirken. Sie darf technisch und wissenschaftlich anmuten, aber nicht wie eine sterile Verwaltungssoftware. Das visuelle Erlebnis soll die kosmische, geheimnisvolle Atmosphäre von ECHOES unterstützen.

## 2. Das Grundlayout

Die Standardansicht ist eine weitgehend freie Weltansicht. Sie besitzt keine dauerhaft offene Seitenleiste und keine permanent sichtbare Sammlung von Statusanzeigen.

Die Oberfläche besteht aus wenigen funktionalen Bereichen, die abhängig von Situation und Spielerhandlung erscheinen:

1. **World View:** Der zentrale, größte Bereich. Hier wird das Universum erlebt und direkt angesprochen.
2. **Navigation Layer:** Zurückhaltende Bedienelemente für Perspektive, Maßstab und Wechsel zwischen den Darstellungen.
3. **Focus Panel:** Kontextbezogene Informationen zum aktuell fokussierten Ziel.
4. **Tool Layer:** Werkzeuge und Aktionen, die zum aktuellen Ziel und zur gewählten Tätigkeit passen.
5. **Temporal Layer:** Zeitsteuerung und zeitbezogene Beobachtung, wenn sie benötigt werden.
6. **System Navigation:** Übergeordnete Bereiche wie bekannte Entdeckungen, Aufzeichnungen und Einstellungen. Sie werden bewusst getrennt von der unmittelbaren Weltinteraktion gehalten.

Diese Bereiche sind keine sechs permanent sichtbaren UI-Leisten. Sie beschreiben Funktionen, die je nach Situation als kompakte Elemente, Overlays oder größere Ansichten erscheinen können.

### 2.1 Visuelle Hierarchie

Die visuelle Aufmerksamkeit soll in dieser Reihenfolge gelenkt werden:

1. Universum und seine Veränderungen.
2. Aktuelles Interaktionsziel.
3. Relevante Informationen zum Ziel.
4. Verfügbare Werkzeuge und Handlungen.
5. Übergeordnete Navigation und Systemfunktionen.

Die Welt darf nicht durch Dekoration, Rahmen, Statusanzeigen oder ständig sichtbare Zahlen an Bedeutung verlieren.

### 2.2 Ruhezustand

Wenn kein Ziel ausgewählt ist und kein Werkzeug aktiv verwendet wird, bleibt die Oberfläche nahezu vollständig zurückgenommen.

Möglich sind wenige dezente Hinweise für:
- den aktuellen Darstellungsmodus,
- die grundlegende Navigation,
- den Zugriff auf übergeordnete Bereiche,
- den Zeitstatus, sofern dieser für die aktuelle Spielsituation relevant ist.

Es gibt im Ruhezustand keine dauerhaft eingeblendete Liste aller Spielerfähigkeiten, keine permanenten Ressourcenbalken und keine ständig offene Informationskonsole.

Der Ruhezustand ist kein leerer Bildschirm. Er ist der Zustand, in dem das Universum möglichst ungestört erlebt werden kann.

## 3. Die World View

Die World View ist der visuelle und funktionale Mittelpunkt. Sie zeigt den tatsächlichen Simulationszustand in der jeweils gewählten Darstellung.

Sie ist nicht bloß ein Hintergrund für UI-Elemente. Die meisten Interaktionen beginnen unmittelbar in ihr.

### 3.1 Direkte Interaktion

Der Spieler kann sichtbare und geeignete Elemente direkt ansprechen. Je nach Darstellung und Maßstab können dies sein:

- einzelne Manifestationen oder Phänomene,
- Regionen und räumliche Bereiche,
- erkennbare Beziehungen,
- laufende Prozesse,
- Ereignisse und Veränderungen.

Nicht jedes Ziel muss jederzeit direkt anklickbar sein. Bei überlagerten, sehr kleinen oder abstrakten Zielen kann eine alternative Auswahl über Kontext, Hierarchie oder eine gezielte Fokusfunktion notwendig sein.

### 3.2 Visuelle Rückmeldung

Die Welt selbst soll möglichst viel kommunizieren. Veränderungen in Ausprägung, Verhalten, Intensität, räumlicher Beziehung oder zeitlichem Verlauf müssen wahrnehmbar sein, sofern die Simulation diese Informationen tatsächlich hergibt.

UI-Markierungen dürfen die Darstellung unterstützen, aber nicht jede Veränderung mit Symbolen und Zahlen überzeichnen.

### 3.3 Maßstab und Perspektive

Die World View muss unterschiedliche Betrachtungsebenen unterstützen. Ein Wechsel des Maßstabs verändert, was der Spieler erkennen und sinnvoll ansprechen kann. Er verändert nicht automatisch den Simulationszustand.

Die konkrete Kamerasteuerung und die Übergänge zwischen Maßstäben bleiben Gegenstand späterer Prototypen.

## 4. Navigation und Darstellungswechsel

Cosmic Diorama und Living Universe sind zwei Perspektiven auf dasselbe Universum. Der Wechsel zwischen ihnen darf sich nicht wie ein Wechsel in ein anderes Spiel oder ein anderes Managementsystem anfühlen.

### 4.1 Cosmic Diorama

Cosmic Diorama vermittelt Nähe und unmittelbare Wahrnehmung.

Die Darstellung unterstützt insbesondere:
- räumliche Orientierung,
- direkte Auswahl sichtbarer Ziele,
- das Erleben lokaler Veränderungen,
- das Wahrnehmen räumlicher Beziehungen,
- das Beobachten einzelner Manifestationen.

Die Oberfläche bleibt hier besonders zurückhaltend. Informationen erscheinen bevorzugt in unmittelbarer Nähe zum Fokus oder in einem kompakten Kontextbereich.

### 4.2 Living Universe

Living Universe unterstützt den Überblick über größere Zusammenhänge.

Die Darstellung eignet sich insbesondere für:
- größere räumliche oder systemische Zusammenhänge,
- längerfristige Prozesse,
- Beziehungen zwischen mehreren Zielen,
- zeitliche Entwicklungen,
- Vergleiche und übergreifende Analysen.

Sie darf zusätzliche Informationsdarstellungen anbieten, ohne zu einer klassischen Tabellen- oder Verwaltungsansicht zu werden.

### 4.3 Gemeinsame Bedienlogik

Beide Darstellungen teilen:
- dieselbe Ziel- und Fokuslogik,
- dieselben bekannten Informationen,
- dieselben Werkzeuge und Handlungsmöglichkeiten, soweit sie im jeweiligen Maßstab sinnvoll sind,
- denselben Zeit- und Simulationszustand,
- dieselben Unterscheidungen zwischen Wissen, Vermutung und Unbekanntem.

Ein Ziel, das in einer Darstellung fokussiert wurde, soll beim Wechsel nach Möglichkeit wiedererkennbar bleiben. Ist es im anderen Maßstab nicht direkt darstellbar, muss die Oberfläche den Fokus nachvollziehbar übertragen oder erklären, warum dies nicht möglich ist.

## 5. Auswahl und Fokus

Auswahl und Fokus sind zentrale Orientierungspunkte. Die Oberfläche muss jederzeit verständlich machen, worauf sich die aktuelle Interaktion bezieht.

### 5.1 Drei Zustände

- **Hovered / Angesprochen:** Ein mögliches Ziel wird momentan unter dem Zeiger oder durch die Navigation hervorgehoben.
- **Selected / Ausgewählt:** Der Spieler hat das Ziel ausdrücklich ausgewählt.
- **Focused / Im Fokus:** Das Ziel ist Gegenstand der aktuellen Untersuchung oder Handlung.

Diese Zustände müssen auch ohne Farbe unterscheidbar sein, beispielsweise durch Kontur, Helligkeit, dezente Animation, Form oder Symbolik.

### 5.2 Fokus bleibt nachvollziehbar

Der Fokus darf nicht verloren gehen, nur weil der Spieler die Perspektive bewegt oder Informationen betrachtet. Der Spieler soll zwischen Weltbeobachtung und Informationsansicht wechseln können, ohne die Orientierung zu verlieren.

Wenn ein Ziel nicht mehr erreichbar, nicht mehr vorhanden oder nicht mehr eindeutig identifizierbar ist, muss der Fokuszustand nachvollziehbar aufgelöst werden. Die Oberfläche darf keinen scheinbar gültigen Fokus auf ein nicht mehr existentes Ziel vortäuschen.

### 5.3 Mehrere Ziele

Mehrere Ziele können für Vergleiche oder Beziehungsanalysen gemeinsam betrachtet werden. Die Oberfläche muss dabei klar zwischen dem primären Fokus und zusätzlich einbezogenen Zielen unterscheiden.

Eine gemeinsame Aktion auf mehrere Ziele wird nur angeboten, wenn die betreffende Handlung für diese Kombination tatsächlich sinnvoll und durch die Systemregeln unterstützt ist.

## 6. Focus Panel – der kontextbezogene Informationsbereich

Das Focus Panel ist der zentrale Ort für Informationen über das aktuelle Ziel. Es erscheint erst, wenn der Spieler ein Ziel auswählt oder fokussiert.

Als Ausgangspunkt wird ein kompakter, seitlich angeordneter Bereich vorgeschlagen. Die konkrete Seite, Breite und Position sind noch nicht festgelegt. Wichtig ist, dass das Panel die Welt nicht unnötig verdeckt und bei Bedarf vollständig geschlossen werden kann.

### 6.1 Informationsstruktur

Das Panel kann – abhängig vom Ziel – folgende Inhalte enthalten:

- Bezeichnung oder vorläufige Kennung,
- Art des Ziels,
- aktuelle bekannte Zustände,
- bekannte Eigenschaften,
- noch nicht untersuchte Merkmale,
- erkannte Beziehungen,
- laufende Prozesse,
- relevante Veränderungen oder Ereignisse,
- verfügbare Untersuchungen und Handlungen,
- erkennbare Voraussetzungen und Grenzen.

Nicht jeder Abschnitt erscheint bei jedem Ziel. Ein unbekanntes Phänomen erhält beispielsweise keine erfundenen Eigenschaften, nur damit das Panel vollständig aussieht.

### 6.2 Informationsstatus

Informationen müssen ihren Erkenntnisstatus erkennen lassen:

- **Beobachtet:** unmittelbar wahrgenommen oder erfasst.
- **Analysiert:** durch eine Untersuchung näher bestimmt.
- **Abgeleitet:** aus bekannten Zusammenhängen erschlossen.
- **Hypothese:** plausible, aber nicht bestätigte Annahme.
- **Unbekannt:** derzeit nicht bekannt oder nicht bestimmbar.

Diese Unterscheidung ist Teil der Spielmechanik und nicht nur eine optische Feinheit. ECHOES darf Unsicherheit nicht als gesicherte Tatsache darstellen.

### 6.3 Panel-Verhalten

Das Focus Panel soll:
- Informationen übersichtlich gruppieren,
- zunächst die wichtigsten Erkenntnisse zeigen,
- vertiefende Details bei Bedarf aufklappen,
- Aktionen klar von reinen Informationsansichten trennen,
- den Weltblick nicht unnötig blockieren,
- seinen Zustand beim Wechsel zwischen passenden Ansichten erhalten.

Es soll keine riesige Datenbankansicht sein, die der Spieler ständig öffnen und schließen muss.

## 7. Tool Layer – Werkzeuge im Kontext

Werkzeuge werden nicht als dauerhaft sichtbare Hauptmenüs präsentiert. Sie erscheinen passend zum aktuellen Ziel, zur gewählten Tätigkeit und zum Simulationszustand.

Die sieben Tätigkeitsbereiche aus `PLAYER_CAPABILITIES.md` bleiben die konzeptionelle Grundlage. Sie müssen jedoch nicht als sieben feste Schaltflächen im Interface auftauchen.

### 7.1 Werkzeugzugriff

Der Spieler kann ein Werkzeug auf zwei sinnvolle Arten erreichen:

- **Kontextbezogen:** Ein Ziel auswählen und aus den für dieses Ziel geeigneten Werkzeugen wählen.
- **Absichtsbasiert:** Eine Tätigkeit oder ein Werkzeug aufrufen und anschließend ein geeignetes Ziel in der Welt auswählen.

Beide Wege sollten möglich sein, damit Spieler nicht für jede Handlung dieselbe Reihenfolge einhalten müssen.

### 7.2 Werkzeuggruppen

Die bisher vorgeschlagenen Gruppen dienen der internen Ordnung und als mögliche Struktur für die Oberfläche:

- Observation
- Analysis
- Comparison
- Experimentation
- Resonance
- Configuration
- Stabilization
- Exploration

Sie sind keine endgültige Menüstruktur. Einzelne Werkzeuge können später anders gruppiert oder zusammengeführt werden, wenn dies die Bedienung verständlicher macht.

### 7.3 Werkzeugdarstellung

Ein Werkzeug soll auf einen Blick vermitteln:
- welchen Zweck es erfüllt,
- worauf es angewendet werden kann,
- welche Informationen oder Parameter benötigt werden,
- ob es nur Informationen erfasst oder den Simulationszustand verändert,
- welche Grenzen oder Voraussetzungen gelten.

Ein Werkzeug darf keine Handlung anbieten, die im aktuellen Zustand nicht möglich ist. Nicht verfügbare Werkzeuge können bei Bedarf als entdeckbare oder noch nicht nutzbare Möglichkeiten sichtbar werden, müssen dann aber eindeutig als solche gekennzeichnet sein.

## 8. Analyse- und Spezialansichten

Nicht jede Untersuchung lässt sich sinnvoll in einem kleinen Panel darstellen. Manche Tätigkeiten benötigen eine temporäre, größere Informationsansicht.

Solche Ansichten sind Erweiterungen der World View, keine separaten Spielmodi.

### 8.1 Analyseansicht

Eine Analyseansicht kann Eigenschaften, Zustände und Messwerte eines Ziels vertiefen. Sie soll nur Werte zeigen, die das Simulationsmodell tatsächlich bereitstellt oder die durch eine Untersuchung ermittelt wurden.

### 8.2 Beziehungsansicht

Die Beziehungsansicht macht vorhandene Wechselwirkungen zwischen Zielen sichtbar. Sie kann beispielsweise Verbindungen, Abhängigkeiten oder Resonanzbeziehungen hervorheben.

Nicht bekannte Beziehungen dürfen nicht als Tatsachen erscheinen. Unsichere Verbindungen müssen als Hypothesen gekennzeichnet werden.

### 8.3 Vergleichsansicht

Die Vergleichsansicht stellt mehrere Ziele oder Zustände gegenüber. Sie soll Unterschiede und Gemeinsamkeiten verständlich machen, ohne den Spieler mit einer ungefilterten Datentabelle zu überfordern.

### 8.4 Verlaufsansicht

Die Verlaufsansicht macht Veränderungen über Zeit nachvollziehbar. Sie kann Momentaufnahmen, Entwicklungen und Ereignisse gegenüberstellen.

Die konkrete Visualisierung – etwa Diagramm, Verlaufsspur oder Zustandsvergleich – hängt von der jeweiligen Information ab und wird später festgelegt.

### 8.5 Rückkehr zur Welt

Jede Spezialansicht muss einen klaren Weg zurück zur normalen Weltansicht bieten. Der Spieler soll dabei seinen aktuellen Fokus und den Kontext nicht unnötig verlieren.

## 9. Einflussnahme und Experimente

Ein Eingriff verändert den Simulationszustand. Die Benutzeroberfläche muss deshalb klar zwischen einer Untersuchung und einer tatsächlichen Einflussnahme unterscheiden.

### 9.1 Ablauf

Ein typischer Eingriff folgt diesem Muster:

1. Ziel oder Beziehung auswählen.
2. Eine passende Einflussmöglichkeit wählen.
3. Benötigte Parameter oder Bedingungen festlegen.
4. Voraussetzungen, Grenzen und mögliche Auswirkungen prüfen.
5. Eingriff ausdrücklich ausführen.
6. Reaktion in der Welt beobachten und bei Bedarf weiter untersuchen.

Nicht jeder Eingriff benötigt alle sechs Schritte als separate UI-Seiten. Einfache Handlungen dürfen unmittelbar möglich sein.

### 9.2 Parameter und Rückmeldung

Parameter sollen verständlich benannt und in ihrem Zusammenhang erklärt werden. Die Oberfläche soll keine scheinpräzisen Zahlen oder Vorhersagen erzeugen, wenn das zugrunde liegende System diese Genauigkeit nicht besitzt.

Bei komplexen Wechselwirkungen kann die Oberfläche auf Unsicherheit hinweisen und bekannte Einflussfaktoren nennen, statt ein garantiertes Ergebnis zu versprechen.

### 9.3 Konsequenzen sichtbar machen

Vor einem folgenreichen Eingriff muss erkennbar sein, dass der Spieler den Zustand des Universums verändern wird. Nach dem Eingriff muss die Rückmeldung unterscheiden zwischen:
- der tatsächlich ausgeführten Handlung,
- der unmittelbar eingetretenen Veränderung,
- späteren Reaktionen,
- autonomen Entwicklungen, die zeitgleich stattfinden.

Eine pauschale Undo-Funktion wird nicht vorausgesetzt. Die Oberfläche darf irreversible oder langfristige Konsequenzen nicht als folgenlose UI-Aktion darstellen.

## 10. Zeit und Verlauf

Zeit ist Teil des Gameplays und muss kontrollierbar sowie beobachtbar sein. Ihre konkrete Steuerung ist noch offen.

### 10.1 Zurückhaltende Zeitsteuerung

Zeitsteuerung soll verfügbar sein, ohne permanent den Bildschirm zu dominieren. Sie kann als kompakte Leiste oder als temporär eingeblendeter Bereich erscheinen.

Mögliche Funktionen sind:
- Simulation pausieren und fortsetzen,
- Zeitverlauf anpassen,
- zeitliche Veränderungen gezielt beobachten.

Ob und welche Geschwindigkeitsstufen angeboten werden, muss durch das Gameplay- und Simulationsdesign entschieden werden.

### 10.2 Zeitbezogene Rückmeldung

Die Oberfläche muss klar unterscheiden, ob eine Veränderung:
- gerade beobachtet wird,
- während eines längeren Zeitraums entstanden ist,
- durch einen Spielereingriff ausgelöst wurde,
- autonom durch die Simulation entstanden ist.

Verlauf und Zeitsteuerung sollen Beobachtung unterstützen und nicht zu einem permanenten Beschleunigungswerkzeug werden, das den Spieler zum Überspringen interessanter Entwicklungen verleitet.

## 11. System Navigation und Wissen

Übergeordnete Funktionen gehören nicht in die unmittelbare Interaktion mit einem Ziel. Sie werden über eine zurückhaltende Systemnavigation erreicht.

Mögliche Bereiche:

- **Discoveries:** bekannte Entdeckungen und identifizierte Phänomene.
- **Records:** Beobachtungen, Ereignisse und gespeicherte Untersuchungen.
- **Knowledge:** erkannte Zusammenhänge, bestätigte Erkenntnisse und offene Hypothesen.
- **Experiments:** vom Spieler angelegte oder dokumentierte Experimente.
- **Settings:** Einstellungen und Bedienoptionen.

Diese Bereiche sind eine konzeptionelle Sammlung, keine endgültige Navigationsliste. Ihre tatsächliche Notwendigkeit und Abgrenzung muss sich aus dem Spielablauf ergeben.

### 11.1 Wissen statt bloßer Sammlung

Das Wissenssystem soll nicht nur eine Liste freigeschalteter Einträge sein. Es soll zeigen, was der Spieler herausgefunden hat, wie sicher eine Erkenntnis ist und welche Fragen noch offen sind.

Entdeckungen dürfen nicht automatisch als vollständiges Wissen gelten. Ein Phänomen zu identifizieren bedeutet nicht, alle seine Eigenschaften oder Wechselwirkungen verstanden zu haben.

### 11.2 Spielerwissen und Simulationszustand

Die Benutzeroberfläche bildet das Wissen des Spielers ab, nicht automatisch den vollständigen internen Zustand der Simulation. Sie darf unbekannte Zusammenhänge nicht offenlegen, nur weil die Simulation sie intern kennt.

## 12. Meldungen und Ereignisse

ECHOES benötigt Rückmeldungen, aber keine dauerhafte Flut von Benachrichtigungen.

Meldungen sollen nur dann prominent erscheinen, wenn sie für die aktuelle Aufmerksamkeit des Spielers relevant sind.

Beispiele:
- Eine laufende Untersuchung wurde abgeschlossen.
- Eine zuvor beobachtete Entwicklung hat einen neuen Zustand erreicht.
- Eine wichtige Veränderung wurde registriert.
- Ein Eingriff konnte nicht wie vorgesehen ausgeführt werden.
- Ein autonomer Prozess hat eine relevante Veränderung hervorgebracht.

Meldungen sollen kurz sein und bei Bedarf zu den zugehörigen Details führen. Sie dürfen keine künstlichen Aufgaben erzeugen oder den Spieler ständig aus der Beobachtung reißen.

Wichtige Ereignisse können zusätzlich in Records nachvollziehbar bleiben.

## 13. Visuelle Sprache

Die visuelle Gestaltung soll die Atmosphäre von ECHOES unterstützen: kosmisch, geheimnisvoll, ruhig und zugleich präzise.

### 13.1 Grundcharakter

- Dunkle, zurückhaltende Oberflächen.
- Klare Typografie und gut lesbare Informationshierarchie.
- Dezente Licht- und Leuchteffekte als Akzent, nicht als Dauerdekoration.
- Transparente oder leicht abgesetzte Flächen, wenn sie die Welt sichtbar lassen.
- Gezielte Animationen für Zustandswechsel und Rückmeldung.
- Zurückhaltende Rahmen und Trennlinien.

Die Oberfläche soll hochwertig und eigenständig wirken. Sie soll weder wie ein gewöhnliches Sci-Fi-Cockpit noch wie ein klassisches Strategiespiel-HUD aussehen.

### 13.2 Farbe und Bedeutung

Farben dürfen Zustände unterstützen, aber niemals alleinige Informationsträger sein.

Beispielsweise können unterschiedliche visuelle Akzente für Fokus, Analyse, Resonanz oder Warnungen eingesetzt werden. Die endgültige Farbzuordnung wird erst mit einem visuellen Designsystem festgelegt.

### 13.3 Bewegung

Animationen dienen der Orientierung und Rückmeldung:
- Panels erscheinen und verschwinden ruhig.
- Fokuswechsel sind nachvollziehbar.
- Analyse-Overlays bauen sich gezielt auf.
- Zustandsänderungen werden nicht mit unnötigen Effekten überzeichnet.

Die UI-Bewegung darf die Bewegungen und Veränderungen des Universums nicht imitieren, wenn dadurch beide Ebenen visuell miteinander konkurrieren.

### 13.4 Typografie und Informationsdichte

Bezeichnungen, Werte und Beschreibungen müssen auch bei komplexen Informationen gut lesbar bleiben. Technische Kennungen dürfen vorhanden sein, sollen aber nicht die verständliche Bezeichnung ersetzen.

Die Oberfläche bevorzugt kurze, klare Aussagen. Vertiefende Erklärungen sind bei Bedarf erreichbar.

## 14. Responsivität und Barrierefreiheit

Die Oberfläche muss mit unterschiedlichen Eingabegeräten und Bildschirmformaten funktionieren.

Zu berücksichtigen sind:
- Maus und Tastatur,
- Controller,
- anpassbare Eingabebelegung,
- alternative Bedienwege für zeitkritische Aktionen,
- skalierbare UI-Größe,
- ausreichende Kontraste,
- Zustandsunterscheidung ohne alleinige Farbcodierung,
- lesbare Texte und klare Fokusführung,
- einstellbare Kamerageschwindigkeit,
- visuelle und akustische Rückmeldung, soweit sinnvoll.

Controller-Bedienung soll nicht einfach eine Maus mit virtuellem Cursor nachbilden. Eine kontextbezogene Fokusnavigation kann für Ziele, Panels und Werkzeuge besser geeignet sein.

Die konkreten Eingabebelegungen werden erst festgelegt, wenn die Kerninteraktionen prototypisch getestet wurden.

## 15. Die Oberfläche im Spieleinstieg

Die Benutzeroberfläche muss die Dramaturgie von THE SILENCE respektieren.

### 15.1 THE SILENCE

Während THE SILENCE existiert keine spielerische Interaktionsoberfläche. Es gibt keine Statusanzeigen, keine Menüs und keine Aufforderung, etwas auszulösen.

Die erste Existenz und das erste Echo entstehen unabhängig vom Spieler. Die Oberfläche darf nicht suggerieren, dass ein Eingabebefehl diese Ereignisse verursacht hat.

### 15.2 Erste Wahrnehmung

Nach der ersten erkennbaren Manifestation kann die Oberfläche sehr zurückhaltend eine Möglichkeit zur Beobachtung vermitteln. Sie soll den Spieler nicht mit einem vollständigen HUD oder einer Werkzeugliste konfrontieren.

### 15.3 Erste Untersuchung

Sobald der Spieler ein Ziel fokussieren kann, erscheint ein reduzierter Informationsbereich. Zunächst werden nur tatsächlich bekannte Informationen angezeigt.

### 15.4 Erste Einflussnahme

Ein Werkzeug zur Einflussnahme wird erst dann eingeführt, wenn ein geeigneter Zustand und eine nachvollziehbare Möglichkeit zur Veränderung existieren.

Die Einführung soll aus der Situation heraus verständlich werden. Ein kurzer kontextbezogener Hinweis ist möglich, ein großes Tutorialfenster ist nicht erforderlich.

### 15.5 Organisches Wachstum

Mit dem Fortschritt werden weitere Informations- und Werkzeugmöglichkeiten verfügbar. Die Oberfläche wächst funktional, aber nicht als ständig sichtbare Ansammlung zusätzlicher Leisten.

## 16. Beispielhafte Nutzungssituationen

Die folgenden Situationen beschreiben das Zusammenspiel der UI-Bereiche. Sie sind keine festgelegten Tutorialskripte.

### 16.1 Ein unbekanntes Phänomen entdecken

- Der Spieler nimmt eine ungewöhnliche Veränderung in der World View wahr.
- Das Ziel wird angesprochen und ausgewählt.
- Eine dezente Fokusdarstellung macht das Ziel kenntlich.
- Das Focus Panel zeigt eine vorläufige Kennung und wenige bekannte Beobachtungen.
- Eine passende Untersuchung wird angeboten.
- Nach der Analyse werden neue Erkenntnisse ergänzt und als analysiert gekennzeichnet.

### 16.2 Eine Resonanzbeziehung untersuchen

- Der Spieler fokussiert eine erkennbare Beziehung oder wählt zwei miteinander verbundene Ziele.
- Die Beziehungsansicht hebt die vorhandene Verbindung hervor.
- Bekannte Eigenschaften und Unsicherheiten werden sichtbar.
- Ein Vergleich kann Unterschiede oder Veränderungen über Zeit zeigen.
- Eine Einflussnahme wird nur angeboten, wenn sie durch den aktuellen Zustand und die Systemregeln möglich ist.

### 16.3 Eine Entwicklung über längere Zeit beobachten

- Der Spieler fokussiert einen Prozess oder eine Region.
- Die Verlaufsansicht zeigt bekannte Zustandsänderungen.
- Zeitsteuerung kann vorübergehend eingeblendet werden.
- Der Spieler pausiert, verlangsamt oder beschleunigt die Simulation, sofern diese Funktionen vorgesehen sind.
- Nach der Beobachtung kehrt er zur Weltansicht zurück, ohne seinen Fokus zu verlieren.

### 16.4 Bewusst nicht eingreifen

- Der Spieler erkennt eine Entwicklung und untersucht ihre Bedingungen.
- Das Interface zeigt verfügbare Einflussmöglichkeiten, aber auch, dass keine Handlung erforderlich ist.
- Der Spieler schließt das Panel und beobachtet weiter.
- Die Simulation entwickelt sich autonom.

Nicht-Handeln muss ein vollwertiger und verständlicher Umgang mit dem Universum bleiben.

## 17. Was die Oberfläche ausdrücklich vermeiden soll

- Ein dauerhaft sichtbares HUD mit zahlreichen Balken, Symbolen und Zahlen.
- Eine klassische Ressourcen- oder Produktionsverwaltung als Hauptbedienung.
- Eine permanente Liste aller möglichen Spieleraktionen.
- Menüs, die unabhängig vom aktuellen Ziel dieselben Aktionen anbieten.
- Informationsfenster, die die Welt vollständig verdecken.
- Unbekannte Werte, die durch Platzhalterzahlen oder scheinpräzise Schätzungen ersetzt werden.
- Die Vermischung von Beobachtung, Analyse, Hypothese und gesicherter Erkenntnis.
- Die Vermischung von Informationsansicht und tatsächlichem Eingriff.
- Ein eigenes UI- und Interaktionssystem für jede Darstellungsform.
- Ständige Benachrichtigungen, künstliche Aufgaben oder aufdringliche Tutorialhinweise.
- Eine Bedienung, die den Spieler zu permanenter Aktivität zwingt.

## 18. Offene Design- und Prototyping-Fragen

Die folgenden Punkte sind bewusst noch nicht endgültig entschieden:

1. Wo genau liegen Focus Panel und Systemnavigation, und wie verhalten sie sich bei unterschiedlichen Bildschirmformaten?
2. Soll das Focus Panel standardmäßig rechts erscheinen oder sich dynamisch an die aktuelle Situation anpassen?
3. Wie werden Ziele ausgewählt, die räumlich dicht beieinanderliegen oder sich überlagern?
4. Wie wird der Wechsel zwischen Cosmic Diorama und Living Universe visuell und funktional vermittelt?
5. Welche Analyse- und Spezialansichten benötigen tatsächlich eine eigene größere Darstellung?
6. Welche Werkzeuge werden direkt im Kontext angeboten und welche über einen allgemeinen Werkzeugzugriff?
7. Wie wird die Zeitsteuerung integriert, ohne dauerhaft Aufmerksamkeit zu beanspruchen?
8. Wie werden mehrere gleichzeitig laufende Untersuchungen und Experimente dargestellt?
9. Welche Informationen müssen dauerhaft sichtbar bleiben, wenn überhaupt?
10. Wie unterscheiden sich Maus-/Tastatur- und Controller-Navigation im Detail?

Diese Fragen sollen nicht isoliert am Schreibtisch entschieden werden. Sie müssen anhand eines frühen UI-Prototyps mit typischen Spielsituationen überprüft werden.

## 19. Abnahmekriterien für einen ersten UI-Prototyp

Ein erster Prototyp gilt als konzeptionell erfolgreich, wenn:

- die Weltansicht ohne offene Panels klar und atmosphärisch wirkt,
- ein Spieler ein sichtbares Ziel direkt ansprechen und fokussieren kann,
- Auswahl und Fokus eindeutig unterscheidbar sind,
- das Focus Panel nur relevante Informationen und Aktionen zeigt,
- bekannte, abgeleitete, vermutete und unbekannte Informationen unterscheidbar sind,
- eine Untersuchung möglich ist, ohne den Simulationszustand unbeabsichtigt zu verändern,
- ein Eingriff als tatsächliche Zustandsänderung klar erkennbar ist,
- eine größere Analyseansicht geöffnet und wieder verlassen werden kann, ohne die Orientierung zu verlieren,
- Cosmic Diorama und Living Universe dieselbe Interaktionslogik verwenden,
- die Oberfläche auch bei mehreren sichtbaren Zielen übersichtlich bleibt,
- die Welt nicht durch permanente UI-Elemente verdrängt wird.

## 20. Visuelle Referenz

Die Datei [`UI-Reference.png`](UI-Reference.png) ist die **verbindliche visuelle Referenz** für die Grundstruktur und gestalterische Ausrichtung der ECHOES-Oberfläche.

Die räumliche Anordnung, die Activity-Bereiche und die grundlegende visuelle Hierarchie der Referenz bilden die verbindliche Grundlage für die weitere Gestaltung. Die bereits gemeinsam abgestimmten Entscheidungen in diesem Dokument konkretisieren das Verhalten und die Informationsdarstellung. Sie dürfen die Referenz nicht stillschweigend ersetzen oder ihre grundlegende Struktur verändern.

Die Grafik ist keine abschließende Pixel-, Animations- oder Responsive-Spezifikation. Konkrete Maße, technische Details und spätere notwendige Abweichungen müssen im UI-Prototyping ausdrücklich dokumentiert und begründet werden. Beispielhafte Messwerte, Fortschrittsanzeigen oder Aktionsleisten in der Grafik sind keine automatisch beschlossenen Spielmechaniken oder Ressourcenanzeigen.

Die sieben Activity-Bereiche werden in ihrer vorhandenen Benennung und Funktion beibehalten. Sie werden weder eigenmächtig umbenannt noch um zusätzliche Bereiche erweitert.

![Verbindliche UI-Referenz für ECHOES](UI-Reference.png)


## 21. Zusammenfassung

Die Benutzeroberfläche von ECHOES folgt einem einfachen Grundgedanken:

> **Der Spieler sieht zuerst das Universum. Er richtet seine Aufmerksamkeit auf etwas. Die Oberfläche hilft ihm zu verstehen, was er sieht, und bietet passende Möglichkeiten, damit zu interagieren.**

Die World View bleibt im Mittelpunkt. Fokus und Kontext liefern Orientierung. Werkzeuge erscheinen situativ. Spezialansichten vertiefen Erkenntnisse, ohne eigene Spielmodi zu bilden. Zeit und Systemnavigation bleiben erreichbar, drängen sich aber nicht permanent auf.

So kann die Oberfläche mit der Komplexität des Universums wachsen, ohne selbst zum komplexen Hindernis zu werden.


## 22. Konkrete UI-Zustände

Die folgenden drei Situationen konkretisieren das gemeinsame Grundlayout. Sie sind keine drei unabhängigen Interfaces und keine getrennten Spielmodi. Header, Navigation, World View und Activity Bar behalten ihre festgelegte Bedienlogik. Je nach Spielerhandlung verändert sich lediglich die Informations- und Interaktionsebene.

### 21.1 Screen A – Freie Beobachtung

**Zweck:** Das Universum ohne ausgewähltes Ziel betrachten und seine autonome Entwicklung wahrnehmen.

**Layout und Darstellung:**
- Die World View nimmt den größtmöglichen verfügbaren Raum ein.
- Es ist kein Focus Panel geöffnet.
- Die linke Toolbar verwendet das Verhalten **Hover**: Im Ruhezustand bleibt sie weitgehend verborgen; eine schmale Aktivierungszone am linken Rand ermöglicht das Einblenden. Bei aktiver Werkzeugauswahl und geöffneten Untermenüs bleibt sie sichtbar. Eine kurze Verzögerung beim Ausblenden verhindert Flackern. Auf Touch-Geräten wird ein expliziter Umschalter verwendet.
- Die Activity Bar zeigt die sieben bereits in der UI-Referenz festgelegten Aktivitätsbereiche dauerhaft mit **Icons und Labels**. Es werden hierdurch keine zusätzlichen Aktivitätsbereiche oder neuen Bezeichnungen eingeführt.
- Der Header folgt der Variante **Balanced**: Universumsbezeichnung und Logo links, Darstellungsmodus gut erreichbar und Zeitsteuerung sowie globale Funktionen rechts. Er bleibt zurückhaltend und wird nicht zu einem Status-Dashboard.
- Situative Hinweise dürfen auf interessante Ereignisse aufmerksam machen, ohne die Welt dauerhaft mit Markierungen zu überziehen.

**Verhalten:**
- Kamera und Maßstab können frei angepasst werden.
- Hover hebt ein geeignetes Ziel dezent hervor und kann eine knappe Kontextinformation anzeigen.
- Auswahl, Fokus und bloßes Ansprechen bleiben visuell unterscheidbar.
- Die Simulation entwickelt sich autonom weiter.
- Das Schließen situativer UI-Elemente verändert nicht den Simulationszustand.

**Vorgeschlagene Mausinteraktionen:**
- Linksklick: Ziel auswählen.
- Doppelklick: Ziel fokussieren.
- Mausrad: Maßstab ändern.
- Gedrückte Maustaste: Kamera entsprechend der später festgelegten Eingabebelegung bewegen.
- Hover: Ziel dezent hervorheben.
- Rechtsklick: passende Kontextaktionen aufrufen, sofern vorhanden.
- Escape: aktuelle Auswahl oder Interaktion verlassen.

Die konkrete Eingabebelegung bleibt bis zum Prototyping offen. Controller und alternative Eingabegeräte benötigen gleichwertige, gerätegerechte Bedienwege.

### 21.2 Screen B – Phänomen im Fokus

**Zweck:** Ein ausgewähltes Phänomen verständlich machen und passende nächste Interaktionen anbieten, während die World View sichtbar und aktiv bleibt.

**Focus Panel – verbindliche Festlegung:**
- Position: rechts.
- Breite: **Standard**. Das Panel bietet ein ausgewogenes Verhältnis zwischen Weltansicht und Informationen. Seine Breite bleibt beim Wechsel zwischen Phänomenen stabil, damit das Layout nicht springt.
- Informationsdarstellung: **Hybrid**. Identität, Grundzustand und wichtigste bekannte Eigenschaften sind unmittelbar sichtbar. Vertiefende Informationen werden in aufklappbaren Bereichen organisiert.
- Aktionen: **Both**. Eine kontextabhängige Hauptaktion sitzt an einer festen Position am Panel-Ende. Weitere Aktionen erscheinen direkt bei den zugehörigen Informationsbereichen.

**Informationsstruktur:**
1. Identität: Bezeichnung oder vorläufige Kennung, Symbol, Phänomenklasse und Entdeckungsstatus.
2. Grundzustand: die wichtigsten tatsächlich bekannten Zustände und Eigenschaften.
3. Vertiefung: aufklappbare Bereiche für detaillierte Eigenschaften, Beziehungen, Wechselwirkungen und Historie.
4. Aktionen: verfügbare Untersuchungen und Einflussmöglichkeiten, abhängig von Ziel, Erkenntnisstand und Voraussetzungen.

Die Inhalte sind phänomenabhängig. Es werden keine leeren Standardfelder oder erfundenen Werte angezeigt. Beobachtete, analysierte, abgeleitete, vermutete und unbekannte Informationen bleiben unterscheidbar.

**Verhalten:**
- Die Auswahl eines Phänomens öffnet das Panel.
- Die Auswahl eines anderen Phänomens tauscht die Inhalte aus, ohne die Panelbreite oder das Grundlayout unnötig zu verändern.
- Eine anklickbare Beziehung kann das verbundene Phänomen fokussieren.
- Das Schließen des Panels und das Aufheben der Auswahl sind getrennte Aktionen. Das Panel kann geschlossen werden, während das Ziel ausgewählt bleibt.
- Eine gestartete vertiefende Untersuchung führt zu Screen C.
- Neue Erkenntnisse können den betroffenen Informationsbereich dezent hervorheben.

Das Focus Panel ist ein dynamisches Informations- und Interaktionszentrum, kein statischer Eigenschaften-Inspektor.

### 21.3 Screen C – Aktive Untersuchung

**Zweck:** Eine gezielte Untersuchung durchführen und Ergebnisse, Zusammenhänge sowie neue Erkenntnisse nachvollziehbar darstellen.

Screen C übernimmt das gemeinsame Grundlayout und die Bedienlogik von Screen A und B. Die Untersuchungsoberfläche ersetzt nicht die World View und bildet keinen separaten Spielmodus.

**Verbindliche Festlegung – dynamische Kombination:**

Die räumliche Darstellung richtet sich nach dem tatsächlichen Informationsbedarf der Untersuchung:

- **Einfache Untersuchungen:** Das Focus Panel wird erweitert und nimmt die zusätzlichen Untersuchungsinformationen auf. Die World View bleibt möglichst groß.
- **Umfangreiche Untersuchungen:** Eine zusätzliche zentrale Analysefläche wird eingeblendet. Das rechte Panel behält die Informationen zum Untersuchungsziel sowie die verfügbaren Steuerungsmöglichkeiten.
- **Rückkehr:** Wenn die zusätzliche Analysefläche nicht mehr benötigt wird, wird sie geschlossen und die Oberfläche kehrt zur normalen Fokusansicht zurück.

Die Erweiterung erfolgt fließend. Untersuchungsziel, Auswahl, Kontext und bisherige Ergebnisse bleiben beim Wechsel zwischen den Darstellungen erhalten. Die zusätzliche Fläche darf die Welt nur so weit verdrängen, wie es für die konkrete Untersuchung erforderlich ist.

**Inhaltliche Bereiche:**

1. **Untersuchungsziel:** Das untersuchte Phänomen, eine Beziehung, ein Prozess oder eine Region. Bei mehreren Zielen ist ein primäres Ziel eindeutig gekennzeichnet.
2. **Untersuchungsmethode:** Eine passende Methode, abhängig von Ziel, Spielerfähigkeiten, Voraussetzungen und bisherigem Erkenntnisstand.
3. **Ergebnisse:** Je nach Methode Messwerte, Eigenschaften, Resonanzmuster, Beziehungsdarstellungen, zeitliche Verläufe oder erkannte Veränderungen.
4. **Erkenntnisse und nächste Möglichkeiten:** Neue bestätigte Erkenntnisse, offene Hypothesen und gegebenenfalls freigeschaltete weiterführende Untersuchungen.

**Beispielhafte Untersuchungsmethoden:**
- Beobachtung von Verhalten und Veränderungen.
- Messung bestimmter Eigenschaften.
- Resonanzanalyse von Frequenzen und Mustern.
- Beziehungsanalyse von Wechselwirkungen und Abhängigkeiten.
- Verlaufsanalyse über einen Zeitraum.

Diese Beispiele beschreiben mögliche Untersuchungsarten und sind keine abschließend festgelegte Werkzeugliste.

**Typischer Ablauf:**
1. Der Spieler startet eine Untersuchung aus dem Focus Panel oder einem passenden Kontext.
2. Die Untersuchungsoberfläche wird in der für den Umfang geeigneten Darstellung geöffnet.
3. Das Ziel bleibt in der World View erkennbar hervorgehoben.
4. Der Spieler wählt eine verfügbare Methode und legt bei Bedarf Parameter oder Umfang fest.
5. Die Untersuchung wird ausdrücklich gestartet.
6. Ergebnisse werden entsprechend der Methode dargestellt – schrittweise oder nach Abschluss.
7. Erkenntnisse werden mit ihrem jeweiligen Wissensstatus festgehalten.
8. Der Spieler kann weiter untersuchen oder zur normalen Fokusansicht zurückkehren.

**Klare Trennung von Untersuchung und Einflussnahme:**

Beobachten, Messen und Analysieren verändern den Simulationszustand nicht automatisch. Eine Einflussnahme muss als eigener Vorgang erkennbar sein und ausdrücklich ausgelöst werden. Die Oberfläche muss tatsächliche Veränderungen von bloßen Messergebnissen, Interpretationen und zeitgleich autonom entstandenen Entwicklungen unterscheiden.

### 21.4 Übergänge zwischen den drei Situationen

Die drei Screens bilden einen zusammenhängenden Interaktionsfluss:

- **A → B:** Ein Ziel wird in der World View ausgewählt oder fokussiert; das Focus Panel erscheint.
- **B → A:** Das Panel wird geschlossen oder die Auswahl aufgehoben. Diese beiden Vorgänge bleiben unterscheidbar.
- **B → C:** Eine Untersuchung wird aus dem Kontext des fokussierten Ziels gestartet.
- **C → B:** Die Untersuchung wird verlassen; Fokus und bisheriger Kontext bleiben erhalten.
- **C → A:** Der Spieler beendet die Fokusinteraktion und kehrt zur freien Beobachtung zurück.

Keiner dieser Übergänge darf einen unnötigen Szenenwechsel, einen Verlust des Simulationskontexts oder einen unbeabsichtigten Eingriff in das Universum verursachen.

### 21.5 Zusammenfassung der festgelegten UI-Entscheidungen

| Bereich | Festlegung |
|---|---|
| Header | Balanced |
| Linke Toolbar | Hover |
| Activity Bar | Icons + Labels |
| Screen A | Freie Beobachtung, kein offenes Focus Panel |
| Screen B – Panelbreite | Standard |
| Screen B – Informationsdarstellung | Hybrid |
| Screen B – Aktionen | Both: feste Hauptaktion und kontextbezogene Aktionen |
| Screen C – Untersuchungsfläche | Dynamische Kombination aus erweitertem Panel und zusätzlicher zentraler Analysefläche |

Die konkreten Pixelmaße, Animationstiming, responsiven Grenzwerte und finalen visuellen Assets bleiben Gegenstand des UI-Prototypings. Die hier festgehaltenen Verhaltens- und Layoutentscheidungen bilden die konzeptionelle Grundlage dafür.


### 21.6 Focus Panel – Accordion und Beziehungsdarstellung

**Verbindliche Festlegungen:**

- Vertiefende Informationsbereiche werden als unabhängig aufklappbare Bereiche (Accordion) dargestellt.
- Mehrere Bereiche dürfen gleichzeitig geöffnet sein.
- Beim erstmaligen Öffnen eines Focus Panels sind die wesentlichen Bereiche geöffnet: Grundzustand und Eigenschaften. Beziehungen sowie Entwicklung und Historie sind zunächst geschlossen.
- Der Zustand der Bereiche soll beim Wechsel zwischen Phänomenen sinnvoll erhalten bleiben.
- Neue Erkenntnisse können den jeweils betroffenen Bereich dezent hervorheben.
- Bereiche ohne verfügbare Informationen werden nicht als leere Standardfelder angezeigt.
- Der Informationsbereich zwischen Header und Aktionsbereich ist scrollbar. Phänomen-Header und Aktionsbereich bleiben erreichbar und sollen beim Scrollen sichtbar bleiben.

**Beziehungsdarstellung im Focus Panel:**

Bekannte Beziehungen werden als kompakte, nach Relevanz sortierte Liste dargestellt. Ein Eintrag kann den Namen des verbundenen Phänomens, den bekannten Beziehungstyp und – sofern tatsächlich ermittelt – die Stärke der Verbindung zeigen. Die Stärke darf nur visualisiert werden, wenn das zugrunde liegende Wissen eine solche Aussage unterstützt.

Ein Klick auf einen Beziehungseintrag kann das verbundene Phänomen fokussieren. Umfangreiche Netzwerke und komplexe Zusammenhänge gehören in die Analysefläche von Screen C und nicht in die kompakte Beziehungsübersicht des Focus Panels.

### 21.7 Screen C – Analysefläche und Visualisierungen

**Dynamische räumliche Aufteilung:**

Die World View und die Analysefläche teilen sich den verfügbaren Raum abhängig vom tatsächlichen Informationsbedarf:

- Bei einfachen Beobachtungen und Messungen bleibt die World View dominant.
- Bei Untersuchungen mit mehreren Messwerten oder Zusammenhängen erhält die Analysefläche mehr Raum.
- Bei komplexen Analysen kann die Analysefläche dominant werden; die World View bleibt jedoch als räumlicher und visueller Bezugspunkt sichtbar.
- Übergänge erfolgen fließend und ohne Verlust von Untersuchungsziel, Auswahl, Kontext oder bisherigen Ergebnissen.

**Kontextabhängige Visualisierung:**

ECHOES wählt zunächst automatisch eine zur Untersuchung und zur verfügbaren Datenlage passende Darstellung. Alternative Darstellungen können angeboten werden, wenn sie einen tatsächlichen zusätzlichen Erkenntniswert liefern. Es wird keine Auswahlmöglichkeit angeboten, wenn eine alternative Darstellung für die vorhandenen Daten nicht sinnvoll ist.

Mögliche Darstellungsformen sind beispielsweise Resonanzkurven, Beziehungsnetzwerke, Zeitverläufe und Spektralanalysen. Diese Beispiele sind keine abschließende oder verbindliche Liste.

Visualisierungen sollen als modulare, wiederverwendbare Komponenten konzipiert werden. Unterschiedliche Untersuchungen sollen möglichst vorhandene Darstellungskomponenten mit jeweils passenden Daten verwenden können. Die konkrete Komponentenbibliothek und ihr Umfang bleiben der späteren technischen Planung vorbehalten.

### 21.8 Untersuchungen – Dauer, Parallelität und Kapazität

Untersuchungen können je nach Umfang und Methode sofortige oder länger laufende Vorgänge sein:

- **Sofortige Untersuchungen:** liefern ihre Ergebnisse unmittelbar und belegen keinen dauerhaften Untersuchungsslot.
- **Laufende Untersuchungen:** benötigen Simulationszeit und können Ergebnisse sowie Erkenntnisse schrittweise bereitstellen. Sie belegen jeweils einen Untersuchungsslot.

Eine laufende Untersuchung ist ein eigenständiger Simulationsprozess und nicht an die gerade geöffnete Benutzeroberfläche gebunden. Sie läuft weiter, wenn der Spieler Screen C oder das Focus Panel verlässt, ein anderes Phänomen untersucht oder zur freien Beobachtung zurückkehrt. Das Schließen der Analysefläche oder der Wechsel des Screens bricht sie nicht ab.

Mehrere laufende Untersuchungen dürfen parallel stattfinden. Ihre Anzahl ist durch eine begrenzte Untersuchungskapazität beschränkt:

- Zu Beginn steht eine geringe Anzahl an Untersuchungsslots zur Verfügung.
- Weitere Slots können im Verlauf durch Erkenntnisse, Entdeckungen und das wachsende Verständnis des Universums freigeschaltet werden.
- Die konkrete Anzahl, Freischaltbedingungen und Progressionskurve werden im späteren Balancing festgelegt.
- Eine abgeschlossene Untersuchung gibt ihren Slot automatisch frei.
- Eine laufende Untersuchung kann jederzeit abgebrochen werden. Bereits bestätigte Erkenntnisse bleiben erhalten; noch nicht ausgewertete Zwischenergebnisse können verloren gehen. Der Slot wird unmittelbar freigegeben.
- Ein abgebrochener Vorgang kann später erneut gestartet werden, sofern seine Voraussetzungen weiterhin erfüllt sind.

Die Untersuchungskapazität ist damit eine durch Erkenntnis und Fortschritt erweiterbare, aber bewusst begrenzte Möglichkeit. Sie soll keine willkürliche Warte- oder Beschäftigungsmechanik erzeugen.

### 21.9 Untersuchungsübersicht und Benachrichtigungen

Eine kompakte, jederzeit erreichbare Untersuchungsübersicht hält den Status aller Untersuchungsvorgänge nachvollziehbar. Sie ist kein verpflichtender eigener Verwaltungsbildschirm und soll die World View nicht verdrängen.

Die Übersicht umfasst:

- laufende Untersuchungen einschließlich ihres aktuellen Fortschritts,
- neu eingetroffene Zwischenergebnisse,
- abgeschlossene Untersuchungen,
- belegte und verfügbare Untersuchungsslots,
- den direkten Zugriff auf eine Untersuchung sowie die Möglichkeit, sie abzubrechen.

**Benachrichtigungsverhalten:**

- Neue Zwischenergebnisse werden durch dezente Hinweise signalisiert.
- Abgeschlossene Untersuchungen erhalten eine etwas deutlichere, aber nicht aufdringliche Benachrichtigung.
- Es gibt keine erzwungenen Pop-ups und keine Unterbrechung der laufenden Spieleraktivität.
- Meldungen bleiben in einer Ereignisübersicht nachvollziehbar.
- Der Spieler entscheidet selbst, wann er die Ergebnisse öffnet und betrachtet.

Die Benachrichtigungen informieren über relevante Veränderungen, ohne den Spieler ständig aus der Beobachtung des Universums herauszureißen.


## 23. Umgesetzte spielerorientierte UI-Architektur (Gameplay-Revolution)

Aufbauend auf dem Grundkonzept wurde die Benutzeroberfläche in Godot 4.7.2 gemäß der neuen verbindlichen Referenzgrafik grundlegend vom Simulations-Dashboard hin zu einer **immersiven, spielerorientierten kosmischen Oberfläche** umgebaut:

| Bereich | Implementierung | Funktionale Aufgabe |
| --- | --- | --- |
| **Obere Hauptnavigation (`TopBar`)** | `src/ui/top_bar.gd`, `src/ui/navigation_views_panel.gd` | ECHOES-Emblem + *The Symphony of Creation*; reale Ansichtsumschaltung zwischen **Kosmische Reise** (3D-Welt), **Entdeckungen** (Phänomen-Atlas & 12 Erkenntnisse), **Archiv** (filterbare kausale Chronik) und **Ziele** (Spielziele, Forschungsfragen & 6-Phasen-Reise) sowie Hilfemenü (`?`), Einstellungen (`⚙`) und Multi-Slot-Spielstandmenü (`☁`). |
| **Zielanzeige oben links (`GoalTrackerPanel`)** | `src/ui/goal_tracker_panel.gd`, `src/gameplay/goal_system.gd` | Zeigt das aktive reale Spielziel (Einstieg: *Die Resonanz erforschen*) mit Live-Checkliste, Erledigungsstatus und Freischaltvorschau; aktualisiert sich automatisch aus `UniverseState`. |
| **Direkte 3D-Welt-Overlays (`WorldOverlayLayer`)** | `src/ui/world_overlay_layer.gd` | **Radiales Kontextmenü** (leuchtender 2-Ton-Ring + 5 kreisförmige Direktaktionen direkt um die gewählte Manifestation: *Untersuchen*, *Scannen*, *Verbinden*, *Impuls*, *Modulieren* / *Stabilisieren*), schwebende **`Resonanzverbindung`-Plaketten** mit Live-Stärkeprozent im 3D-Raum, interaktiver Verbindungsstrahl und kompakte Steuerungslegende unten links (inkl. `Shift` Schnellflug). |
| **Rechtes Kontextpanel (`FocusPanel`)** | `src/ui/focus_panel.gd`, `src/ui/manifestation_portrait_banner.gd` | Prozedurales kosmisches Portrait-Banner, qualitative Zustands-Pills (`[Harmonisch]`, `[Stabil]`, `[Reaktiv]` statt Zahlenwand), verständliche Zustandsbeschreibung, direkte **Interaktionen**-Karten (*Resonanzimpuls senden*, *Verbinden*, *Energie zuführen*, *Struktur modulieren* / *Zustand stabilisieren*), 3-stufiger **Beobachtung**-Entwicklungsstreifen (*Keim › Resonant › Entfaltet*) sowie optionale **Expertenansicht** (`⚙`) für technische Rohwerte. |
| **Werkzeugleiste (`ToolBar`)** | `src/ui/tool_bar.gd`, `src/gameplay/tool_system.gd` | 5 kosmische Kernwerkzeuge (*Resonanzscanner*, *Energieimpuls*, *Verbindungsgenerator*, *Stabilisator*, *Manipulator*) + 2 freischaltbare Plätze (*Sektor-Sonde*, *Katalysator* mit Schloss-Symbol und klarer Freischaltbedingung). |
| **Untere Aktivitätsnavigation (`ActivityBar`)** | `src/ui/activity_bar.gd` | Alle 7 verbindlichen Aktivitätsbereiche (*Beobachten, Untersuchen, Experimentieren, Beeinflussen, Gestalten, Erhalten, Erweitern*) mit einheitlichen prozeduralen Vektor-Icons (`CosmicIcon`). |
| **Zeitsteuerung & Fortschritt (`StatusStrip`)** | `src/ui/status_strip.gd` | Unten links: runde Pause/Play- & Geschwindigkeitssteuerung (`||`, `>>`, `x1,0`); unten rechts: kombinierte **Fortschritt**-Anzeige (`0–100 %`). |
| **Responsives Layout** | `src/ui/hud_controller.gd` | Stabil verifiziert bei `1600×900` und `1280×720` (automatische Anpassung der `FocusPanel`-Unterkante oberhalb der `ToolBar` bei Viewport-Breite `< 1420 px`). |

---

**Verwandte Dokumente:**
- `PLAYER_CAPABILITIES.md` – Was der Spieler grundsätzlich tun kann.
- `PLAYER_INTERACTION_MODEL.md` – Wie Auswahl, Fokus, Untersuchung und Einflussnahme funktionieren.
- `GAMEPLAY.md` – Übergreifende Gameplay-Struktur.
- `THE_SILENCE.md` – Dramaturgie und Gestaltung des Spieleinstiegs.
- `THE_AWAKENING.md` – Erste eigentliche Entwicklungsphase der spielbaren Universumsentwicklung.
