# ECHOES – The Symphony of Creation
## Das Multiversum und seine Spielmodi

**Dokument:** Multiversum und Spielmodi  
**Version:** 0.1  
**Status:** Arbeitsentwurf – grundlegende Leitlinien festgelegt, konkrete Regeln und Abläufe teilweise offen  
**Zuordnung:** Game Design  
**Zweck:** Dieses Dokument beschreibt, wie mehrere Universen innerhalb von ECHOES existieren, wie Spieler darin zusammenwirken oder konkurrieren können und wie unterschiedliche Risikostufen geschützt und transparent gestaltet werden.

---

## 1. Ziel und Geltungsbereich

Das Multiversum erweitert ECHOES um die Möglichkeit, mehrere eigenständige Universen zu erschaffen, zu entwickeln, zu teilen und miteinander in Beziehung zu setzen.

Es ist nicht lediglich eine technische Verwaltung mehrerer Spielstände. Es ist eine Erweiterung der Spielwelt und kann langfristig neue Formen des Erkundens, der Zusammenarbeit und des Wettbewerbs ermöglichen.

Das Multiversum darf die grundlegende Spielerfantasie nicht einschränken: Jedes Universum bleibt ein individueller Schöpfungsraum, dessen Entwicklung aus den Entscheidungen, Experimenten und Wechselwirkungen seiner Bewohner hervorgeht.

Dieses Dokument definiert zunächst das konzeptionelle Modell. Es legt noch keine konkrete Netzwerk-, Server- oder Synchronisationsimplementierung fest.

The Beyond beschreibt den Epochenhorizont, in dem Beziehungen zwischen eigenständigen Universen als Teil des Spielerlebnisses erfahrbar werden. Das Epochenkonzept steht in `THE_BEYOND.md`. Dieses Dokument bleibt die maßgebliche Quelle für Eigenständigkeit, Spielmodi, Berechtigungen, Schutzregeln und konkrete Multiversumsbeziehungen.

### 1.1 Leitgedanke

> Jeder Spieler kann sein eigenes Universum erschaffen. Mehrere Universen können Teil eines größeren Multiversums sein – ohne dass jede Schöpfung automatisch den Risiken anderer ausgesetzt wird.

### 1.2 Designziele

- Unterschiedliche Spielerlebnisse ermöglichen: friedliche Schöpfung, Koop, Wettbewerb und Konflikt.
- Langfristig entwickelte Universen vor unbeabsichtigter oder unerwünschter Zerstörung schützen.
- Direkten Konflikt ermöglichen, wenn alle Beteiligten bewusst einen entsprechenden Spielmodus wählen.
- Wettbewerb ermöglichen, ohne dafür das persönliche Hauptuniversum aufs Spiel setzen zu müssen.
- Mehrere Universen pro Spieler unterstützen, auch mit unterschiedlichen Spielmodi und Regelwerken.
- Das Multiversum als glaubwürdigen Bestandteil der kosmischen Spielwelt behandeln.
- Die Komplexität für Spieler möglichst gering halten.

---

## 2. Begriffe und Grundmodell

Die folgenden Begriffe müssen im gesamten Projekt eindeutig verwendet werden.

| Begriff | Bedeutung |
|---|---|
| Multiversum | Übergeordnete Gesamtheit mehrerer eigenständiger Universen und ihrer möglichen Beziehungen |
| Universum | Eigenständige Welt mit eigener Simulation, Identität, Entwicklung und persistentem Zustand |
| Spielmodus | Legt fest, welche grundsätzliche Art des Zusammenspiels gilt |
| Regelwerk | Konkrete Regeln und Parameter eines Universums oder einer Spielsitzung |
| Spielerprofil | Beschreibt die Präferenzen eines Spielers, ist aber keine Berechtigung für andere Universen |
| Eigentümer | Spieler oder Gruppe, die die Verwaltungshoheit über ein Universum besitzt |
| Teilnehmer | Spieler, der einem Universum beigetreten ist und dort definierte Rechte besitzt |
| Sitzung | Aktive gemeinsame Teilnahme mehrerer Spieler an einem Universum oder einer Herausforderung |
| Wettbewerbsuniversum | Eigenständiges Universum, das für einen zeitlich oder regelbasiert begrenzten Wettbewerb eingerichtet wird |

### 2.1 Eigenständigkeit der Universen

Jedes Universum besitzt mindestens:

- Eine stabile, eindeutige Identität.
- Einen eigenen persistenten Simulationszustand.
- Ein eigenes Regelwerk.
- Einen festgelegten Spielmodus beziehungsweise eine klar definierte Moduskonfiguration.
- Einen Eigentümer oder eine eindeutig definierte Eigentums- und Verwaltungsstruktur.
- Eine Liste der zugelassenen Spieler und ihrer Berechtigungen.
- Einen eigenen Sicherungs- und Wiederherstellungszustand.

Ein Universum muss unabhängig von anderen Universen existieren und geladen werden können.

### 2.2 Mehrere Universen pro Spieler

Ein Spieler ist nicht dauerhaft an ein einziges Universum oder einen einzigen Spielmodus gebunden.

Beispielsweise kann derselbe Spieler besitzen oder nutzen:

- Ein geschütztes Einzelspieler-Universum für langfristige Schöpfung.
- Ein gemeinsames Universum mit Freunden.
- Ein Wettbewerbsuniversum für zeitlich begrenzte Herausforderungen.
- Ein Konfliktuniversum mit ausdrücklich erlaubtem PvP.
- Weitere experimentelle Universen mit eigenen Regeln.

Die Auswahl eines riskanten Spielmodus darf niemals automatisch die Sicherheit anderer Universen verändern.

---

## 3. Universumserstellung und Spielpräferenzen

Vor der Erstellung eines Universums soll der Spieler erkennen und festlegen können, welche Art von Spielerlebnis er sucht.

Die Auswahl darf nicht als komplizierte Konfiguration mit dutzenden technischen Optionen beginnen. Stattdessen werden verständliche Spielausrichtungen angeboten. Erweiterte Regeloptionen können anschließend verfügbar sein.

### 3.1 Vorgeschlagene Spielausrichtungen

| Ausrichtung | Beschreibung | Grundsätzliches Risiko |
|---|---|---|
| Friedliche Schöpfung | Ein Spieler entwickelt sein Universum ohne feindliche Eingriffe anderer Spieler | Geschützt |
| Gemeinsame Schöpfung | Mehrere Spieler erschaffen und entwickeln ein Universum zusammen | Geschützt durch Berechtigungen |
| Indirekter Wettbewerb | Spieler vergleichen Ergebnisse, Fortschritt oder Leistungen, ohne einander direkt anzugreifen | Geschützt |
| Gebietswettbewerb | Spieler konkurrieren um definierte kosmische Einflussbereiche oder Ziele | Modusabhängig und begrenzt |
| Direkter Konflikt | Spieler können sich gegenseitig behindern oder gezielt beeinflussen | Erhöht |
| Vollständiger Konflikt | Weitreichende Eingriffe bis hin zur Vernichtung gegnerischer Schöpfungen sind Teil des Regelwerks | Sehr hoch |

Diese Ausrichtungen sind konzeptionelle Kategorien. Ihre konkreten Regeln und möglichen Untervarianten werden separat spezifiziert.

### 3.2 Spielerpräferenzen

Die Auswahl bei der Erstellung soll die bevorzugte Spielerfahrung berücksichtigen, beispielsweise:

- Möchte der Spieler allein oder mit anderen spielen?
- Soll Zusammenarbeit möglich sein?
- Ist Wettbewerb erwünscht?
- Sind direkte Eingriffe anderer Spieler erlaubt?
- Darf das eigene Universum beschädigt oder verändert werden?
- Ist vollständige Vernichtung innerhalb dieses Modus erlaubt?

Diese Präferenzen dienen der Vorauswahl geeigneter Modi und Regelwerke. Sie ersetzen nicht die verbindlichen Regeln eines konkreten Universums.

Ein Spieler darf jederzeit weitere Universen mit anderen Präferenzen erstellen oder betreten, sofern er dazu berechtigt ist.

### 3.3 Transparenz vor dem Beitritt

Vor dem Beitritt zu einem fremden Universum muss klar erkennbar sein:

- Welcher Spielmodus aktiv ist.
- Welche Handlungen erlaubt sind.
- Welche Risiken für eigene und fremde Schöpfungen bestehen.
- Welche Rechte der Spieler erhält.
- Ob und unter welchen Bedingungen Fortschritt verloren gehen kann.
- Ob das Universum dauerhaft, saisonal oder zeitlich begrenzt ist.

Es darf keine versteckte Umwandlung eines geschützten Universums in einen riskanten Spielmodus geben.

---

## 4. Schutz- und Risikoklassen

Der Schutz langfristiger Schöpfungen ist ein zentrales Designprinzip. Wettbewerb und Konflikt sollen möglich sein, dürfen aber nicht unbemerkt auf geschützte Universen übergreifen.

### 4.1 Geschützte Universen

Geschützte Universen sind für friedliche Schöpfung, Einzelspieler und kooperative Entwicklung vorgesehen.

Grundregeln:

- Fremde Spieler können keine Schöpfungen ohne entsprechende Berechtigung verändern oder entfernen.
- Ein Beitritt allein gewährt keine Schreib- oder Verwaltungsrechte.
- Kritische Aktionen benötigen passende Berechtigungen.
- Das Regelwerk kann nicht durch Teilnehmer eigenmächtig in einen riskanteren Modus geändert werden.
- Ein geschütztes Universum wird nicht durch Wettbewerb oder Konflikte in anderen Universen gefährdet.

Auch innerhalb eines Koop-Universums können differenzierte Rechte gelten, damit nicht jeder Teilnehmer automatisch uneingeschränkte Kontrolle erhält.

### 4.2 Wettbewerbsuniversen

Wettbewerbsuniversen sind eigenständige Umgebungen für Herausforderungen und Vergleiche.

Sie können beispielsweise:

- Für eine bestimmte Dauer laufen.
- Mit identischen oder vergleichbaren Startbedingungen beginnen.
- Eigene Ressourcen- und Naturgesetzkonfigurationen verwenden.
- Bestimmte Ziele oder Bewertungskriterien besitzen.
- Nach Abschluss archiviert, zurückgesetzt oder als Schöpfung erhalten werden.

Ein Wettbewerbsuniversum darf nicht als Hintertür dienen, um das geschützte Hauptuniversum eines Teilnehmers zu verändern.

### 4.3 Konfliktuniversen

Konfliktuniversen erlauben direkte Eingriffe zwischen Spielern, soweit das aktive Regelwerk dies ausdrücklich vorsieht.

Mögliche Konfliktintensitäten:

1. **Beeinflussung:** Spieler können Prozesse oder Bedingungen anderer Teilnehmer stören.
2. **Begrenzte Beschädigung:** Bestimmte Phänomene oder Einflussbereiche können geschwächt oder verändert werden.
3. **Gebietskontrolle:** Spieler konkurrieren um definierte Einflussbereiche oder strategische Positionen.
4. **Weitreichender Konflikt:** Große Teile gegnerischer Schöpfungen können beeinträchtigt werden.
5. **Vernichtung:** Die vollständige Zerstörung eines Universums oder seiner wesentlichen Entwicklung ist möglich.

Die Liste beschreibt mögliche Abstufungen, keine bereits beschlossene Rangfolge oder fertigen Spielmodi.

### 4.4 Keine stille Risikoänderung

Ein Universum darf nicht ohne ausdrückliche Zustimmung seiner zuständigen Eigentümer und ohne klare Information der betroffenen Teilnehmer in eine höhere Risikoklasse wechseln.

Insbesondere gilt:

- Ein geschütztes Universum wird nicht automatisch zu einem PvP-Universum.
- Ein Beitritt zu einem Wettbewerb bedeutet keine Zustimmung zu Angriffen auf das Hauptuniversum.
- Ein Regelwerkswechsel muss vor seiner Aktivierung eindeutig angezeigt werden.
- Die Auswirkungen auf bestehende Spielstände müssen vorab erklärt werden.
- Eine Zustimmung darf nicht durch missverständliche oder vorausgewählte Optionen erschlichen werden.

---

## 5. Zusammenarbeit und Berechtigungen

Mehrspielerfunktionen benötigen ein nachvollziehbares Berechtigungsmodell. Eigentum, Teilnahme und tatsächliche Handlungsmöglichkeiten müssen getrennt behandelt werden.

### 5.1 Vorgeschlagene Rollen

| Rolle | Grundlegende Verantwortung |
|---|---|
| Eigentümer | Besitzt die Verwaltungshoheit über das Universum und dessen grundlegende Einstellungen |
| Administrator | Verwaltet Teilnehmer, Berechtigungen und freigegebene Universumseinstellungen |
| Mitgestalter | Darf Schöpfungen und Systeme im Rahmen seiner Rechte verändern |
| Teilnehmer | Kann das Universum erleben und freigegebene Aktionen ausführen |
| Beobachter | Kann das Universum betrachten, ohne seinen Zustand verändern zu dürfen |

Die Rollen sind ein Ausgangspunkt. Die endgültige Rechteverteilung muss anhand konkreter Aktionen spezifiziert werden.

### 5.2 Rechte statt pauschaler Vertrauensstufen

Berechtigungen sollen sich auf konkrete Aktionen beziehen können, beispielsweise:

- Phänomene erschaffen.
- Phänomene verändern oder entfernen.
- Energie und Ressourcen übertragen.
- Naturgesetze verändern.
- Universumsregeln bearbeiten.
- Teilnehmer einladen oder entfernen.
- Sicherungen erstellen oder wiederherstellen.
- Wettbewerbe starten oder beenden.

Nicht jede Rolle muss alle Rechte besitzen. Ein Mitgestalter könnte beispielsweise Phänomene erschaffen, aber keine grundlegenden Naturgesetze oder Zugriffsrechte ändern.

### 5.3 Gemeinsame Schöpfung

Kooperative Universen sollen echte gemeinsame Gestaltung ermöglichen.

- Mehrere Spieler können gleichzeitig an einem Universum arbeiten.
- Die Schöpfungen und Beiträge der Teilnehmer bleiben Teil desselben Universums.
- Änderungen müssen nachvollziehbar sein.
- Konflikte bei gleichzeitigen Änderungen müssen kontrolliert behandelt werden.
- Das System soll Beiträge sichtbar machen können, ohne daraus zwangsläufig eine Rangliste zu machen.

Wie Beiträge, Eigentum an einzelnen Phänomenen oder gemeinsame Verantwortung im Detail behandelt werden, bleibt offen.

---

## 6. Wettbewerb ohne Zerstörungszwang

Wettbewerb soll eine eigenständige Spielerfahrung sein und nicht automatisch auf Vernichtung hinauslaufen.

### 6.1 Indirekter Wettbewerb

Mögliche Vergleichsziele:

- Entwicklung eines Universums innerhalb einer bestimmten Zeit.
- Erreichen bestimmter Komplexitäts- oder Evolutionsstufen.
- Entdeckung seltener Phänomene.
- Erzeugung besonderer Resonanzmuster.
- Effizienz oder Stabilität bestimmter kosmischer Prozesse.
- Bewältigung einer gemeinsamen Herausforderung.

Die Bewertung muss zum jeweiligen Szenario passen. ECHOES soll nicht alle Formen der Schöpfung auf eine einzige Punktzahl reduzieren.

### 6.2 Gebietswettbewerb

Ein Wettbewerb kann sich auf bestimmte kosmische Einflussbereiche oder Ziele konzentrieren.

Dabei gilt:

- Der Wettbewerb muss räumlich und regeltechnisch klar begrenzt sein.
- Eine Niederlage muss nicht die Vernichtung des gesamten Universums bedeuten.
- Der Besitz oder Einfluss auf einen Bereich kann wechseln, ohne dass andere Bereiche automatisch betroffen sind.
- Die Regeln müssen vor Beginn bekannt sein.

Da Domains keine Grundstücke oder Bauplätze sind, dürfen solche Wettbewerbe nicht einfach ein klassisches Territorien- oder Städtebauprinzip übernehmen. Sie müssen aus den kosmischen Einfluss- und Wechselwirkungsregeln von ECHOES entstehen.

### 6.3 Zeitlich begrenzte Herausforderungen

Für Wettbewerbe können separate Universen mit definierten Startbedingungen eingerichtet werden.

Nach Abschluss kann ein solches Universum:

- Als abgeschlossene Herausforderung archiviert werden.
- Für eine erneute Runde zurückgesetzt werden.
- Als dauerhafte Schöpfung weitergeführt werden.
- In einen anderen Modus überführt werden, sofern dies ausdrücklich vorgesehen und für alle Beteiligten transparent ist.

Die Auswirkungen eines Abschlusses auf Belohnungen, Entdeckungen oder das persönliche Hauptuniversum sind noch festzulegen.

---

## 7. Direkter Konflikt und PvP

Direkter Konflikt ist eine optionale Spielweise. Er ist weder Voraussetzung für Multiplayer noch ein unausweichlicher Bestandteil des Multiversums.

### 7.1 Grundregeln

- PvP findet nur in Universen statt, deren Regelwerk es ausdrücklich erlaubt.
- Die Konfliktintensität muss vor dem Beitritt erkennbar sein.
- Geschützte Universen bleiben von PvP in anderen Universen getrennt.
- Konflikthandlungen müssen den Regeln des Universums entsprechen.
- Kritische Aktionen und ihre Folgen müssen nachvollziehbar sein.
- Die vollständige Vernichtung darf nur in einem ausdrücklich dafür vorgesehenen Modus möglich sein.

### 7.2 Konflikt als kosmische Wechselwirkung

PvP muss nicht ausschließlich aus direktem Angriff oder Zerstörung bestehen.

Mögliche Formen sind:

- Resonanzmuster destabilisieren.
- Energieflüsse beeinflussen oder umlenken.
- Kosmische Einflussbereiche kontrollieren.
- Entwicklungsbedingungen verändern.
- Phänomene schwächen oder blockieren.
- Eigene Phänomene gegen gegnerische Wechselwirkungen schützen.

Diese Beispiele sind Designmöglichkeiten. Ihre Balance, Gegenmaßnahmen und konkreten Regeln sind noch offen.

### 7.3 Vollständige Vernichtung

Ein Modus mit vollständiger Vernichtung ist eine bewusste Hochrisiko-Spielvariante.

Vor dem Eintritt muss unmissverständlich klar sein:

- Was zerstört werden kann.
- Ob ein Universum vollständig verloren gehen kann.
- Ob Sicherungen oder Wiederherstellung vorgesehen sind.
- Welche Konsequenzen eine Niederlage hat.
- Ob der Modus dauerhaft oder nur für eine Sitzung gilt.

Eine solche Spielweise darf nicht mit einem geschützten oder gewöhnlichen Koop-Universum vermischt werden.

---

## 8. Beziehungen zwischen Universen

Das Multiversum soll langfristig mehr sein als eine Liste unabhängiger Spielstände. Beziehungen zwischen Universen können neue Entdeckungen und Spielmöglichkeiten eröffnen.

Diese Funktionen sind Erweiterungsideen und noch keine Voraussetzung für die erste spielbare Version.

### 8.1 Eigenständigkeit bleibt erhalten

Universen bleiben grundsätzlich getrennte Simulationen.

Eine Beziehung zwischen zwei Universen bedeutet nicht automatisch, dass ihre Zustände, Ressourcen oder Risiken miteinander verschmelzen.

### 8.2 Mögliche Verbindungen

Langfristig denkbare Formen:

- **Beobachtung:** Ein Spieler kann ein anderes Universum betrachten, ohne es zu verändern.
- **Austausch:** Definierte Informationen, Entdeckungen oder Inhalte können geteilt werden.
- **Resonanzverbindung:** Zwei Universen können über eine besondere kosmische Beziehung miteinander verbunden werden.
- **Übergang:** Spieler können über einen ausdrücklich vorgesehenen Mechanismus zwischen Universen wechseln.
- **Multiversale Ereignisse:** Mehrere Universen können an einer gemeinsamen Herausforderung oder einem Ereignis teilnehmen.

Jede Verbindung benötigt ein eigenes Regelwerk. Insbesondere darf eine Verbindung nicht unbemerkt Schreibrechte oder Konfliktrisiken übertragen.

### 8.3 Universumsübergreifende Ressourcen und Entdeckungen

Ein Austausch von Ressourcen, Phänomen-Essenzen oder Entdeckungen könnte langfristig interessante Spielmechaniken ermöglichen.

Dabei müssen folgende Fragen geklärt werden:

- Welche Inhalte dürfen übertragen werden?
- Werden sie kopiert, übertragen oder nur als Wissen freigeschaltet?
- Können Regelwerke inkompatibel sein?
- Können Übertragungen das Gleichgewicht eines Universums verändern?
- Welche Rechte benötigt ein Spieler dafür?

Bis diese Fragen geklärt sind, gilt: Es gibt keinen automatischen universumsübergreifenden Ressourcentransfer.

---

## 9. Persistenz, Sicherung und Wiederherstellung

Da Universen langfristige Schöpfungen darstellen, müssen ihre Daten besonders geschützt werden.

### 9.1 Getrennte Spielstände

- Jedes Universum besitzt einen eigenen persistenten Zustand.
- Der Zustand eines Universums darf nicht versehentlich in einen anderen Spielstand geschrieben werden.
- Wettbewerbs- und Konfliktuniversen müssen klar von geschützten Hauptuniversen getrennt bleiben.
- Temporäre Sitzungsdaten dürfen nicht mit dem dauerhaften Universumszustand verwechselt werden.

### 9.2 Sicherungen

Für wichtige Universen sollen Sicherungen möglich sein.

Zu klären sind:

- Automatische und manuelle Sicherungspunkte.
- Aufbewahrungsdauer und Anzahl der Sicherungen.
- Wiederherstellung nach technischen Fehlern.
- Wiederherstellung nach Konflikten, sofern das Regelwerk dies vorsieht.
- Schutz vor unberechtigter Wiederherstellung oder Manipulation.

Eine Wiederherstellung darf nicht als heimliche Möglichkeit dienen, einen ausdrücklich vereinbarten Wettbewerb oder Konflikt folgenlos rückgängig zu machen. Das konkrete Verhalten hängt vom Modus ab und muss vorab festgelegt sein.

### 9.3 Nachvollziehbarkeit

Wichtige Zustandsänderungen sollen protokolliert werden können, insbesondere:

- Änderungen am Regelwerk.
- Änderungen an Berechtigungen.
- Beitritte und Austritte.
- Kritische Eingriffe in Phänomene.
- Start und Abschluss von Wettbewerben.
- Sicherungen und Wiederherstellungen.

Umfang und Aufbewahrung solcher Protokolle sind noch offen.

---

## 10. Technische Leitplanken – ohne Vorwegnahme der Implementierung

Die folgenden Punkte sind konzeptionelle Anforderungen an die spätere Architektur. Sie legen keine konkrete Netzwerkbibliothek oder Servertechnik fest.

- Jedes Universum muss eine eigenständige Identität und einen eigenständigen Simulationszustand besitzen.
- Simulation und Darstellung bleiben getrennt.
- Spieleridentität, Universumseigentum und Berechtigungen sind getrennte Konzepte.
- Schreibende Aktionen müssen anhand des aktiven Regelwerks und der Berechtigungen geprüft werden.
- Netzwerkdaten dürfen nicht ungeprüft als vertrauenswürdig behandelt werden.
- Zustandsänderungen müssen nachvollziehbar und bei Bedarf synchronisierbar sein.
- Der Einzelspielermodus muss ohne aktive Netzwerkverbindung vollständig funktionieren.
- Die Architektur darf keine unnötige Multiplayer-Komplexität in die erste spielbare Version bringen.
- Spielstände und Regelwerke benötigen Versionierung und Migrationsmöglichkeiten.
- Universumsübergreifende Funktionen müssen explizit definierte Schnittstellen besitzen.

Die konkrete Host-/Server-Architektur, Synchronisationsstrategie, Konfliktauflösung und Sicherheitsarchitektur werden erst spezifiziert, wenn die zugrunde liegenden Simulations- und Spielregeln ausreichend definiert sind.

---

## 11. Umfang und Entwicklungsreihenfolge

Das Multiversum ist Teil der langfristigen Vision. Daraus folgt nicht, dass alle Mehrspielerfunktionen bereits in der ersten Entwicklungsphase umgesetzt werden müssen.

### 11.1 Frühe Entwicklungsphase

Zunächst wird ECHOES als vollständiges Einzelspieler-Erlebnis entwickelt.

Dabei werden konzeptionell und architektonisch vorbereitet:

- Eindeutige Universumsidentität.
- Eigenständige Universumszustände.
- Getrennte Spielstände.
- Datenmodell für Spielmodus und Regelwerk.
- Trennung von Spieleridentität, Eigentum und Berechtigungen.
- Nachvollziehbare Zustandsänderungen.

### 11.2 Spätere Ausbaustufen

Eine mögliche Reihenfolge für spätere Mehrspielerfunktionen:

1. Universen teilen und als Beobachter betreten.
2. Gemeinsame Schöpfung in geschützten Koop-Universen.
3. Indirekte Wettbewerbe und zeitlich begrenzte Herausforderungen.
4. Begrenzte Gebietswettbewerbe.
5. Direkter Konflikt in dafür vorgesehenen Universen.
6. Universumsübergreifende Verbindungen und Ereignisse.

Diese Reihenfolge ist ein Vorschlag und kein verbindlicher Implementierungsplan.

---

## 12. Zentrale Designregeln

1. **Freiwilligkeit:** Multiplayer und PvP sind optionale Spielweisen.
2. **Schutz:** Langfristige Schöpfungen werden nicht unbemerkt einem Konfliktrisiko ausgesetzt.
3. **Transparenz:** Spielmodus, Regelwerk und Risiken sind vor dem Beitritt klar erkennbar.
4. **Trennung:** Wettbewerbs- und Konfliktuniversen sind eigenständige Universen.
5. **Wahlfreiheit:** Ein Spieler kann mehrere Universen mit unterschiedlichen Spielweisen nutzen.
6. **Berechtigungen:** Teilnahme bedeutet nicht automatisch uneingeschränkte Kontrolle.
7. **Nachvollziehbarkeit:** Kritische Änderungen und Eingriffe müssen erklärbar sein.
8. **Eigenständigkeit:** Jedes Universum bleibt eine eigene Schöpfung und Simulation.
9. **Erweiterbarkeit:** Das Multiversum kann später neue Beziehungen und Spielweisen erhalten.
10. **Keine Pflichtkomplexität:** Die Vorbereitung auf Multiplayer darf das Einzelspieler-Spiel nicht unnötig belasten.

---

## 13. Offene Designfragen

Die folgenden Punkte benötigen weitere Entscheidungen, bevor konkrete Spielmodi oder technische Systeme spezifiziert werden.

### 13.1 Universumsverwaltung

- Wie viele Universen kann ein Spieler standardmäßig besitzen?
- Können Universen dauerhaft öffentlich, privat oder nur auf Einladung zugänglich sein?
- Kann ein Universum mehrere gleichberechtigte Eigentümer besitzen?
- Welche Regeln gelten, wenn der Eigentümer nicht mehr aktiv ist?

### 13.2 Koop

- Wie werden gemeinsame Schöpfungen und individuelle Beiträge behandelt?
- Können Teilnehmer eigene Phänomene besitzen oder ist alles gemeinschaftlicher Universumszustand?
- Wie werden gleichzeitige Änderungen an denselben Phänomenen aufgelöst?

### 13.3 Wettbewerb

- Welche Bewertungsformen passen zu einem Spiel ohne vorgeschriebenen Spielweg?
- Welche Belohnungen dürfen in das persönliche Hauptuniversum übernommen werden?
- Wie werden vergleichbare Startbedingungen hergestellt, ohne die kreative Freiheit zu stark einzuschränken?

### 13.4 Konflikt

- Welche konkreten Aktionen sind in den einzelnen Konfliktintensitäten erlaubt?
- Wie können Spieler Eingriffe erkennen, verhindern oder rückgängig machen?
- Welche Konsequenzen hat eine Niederlage?
- Wie wird vollständige Vernichtung technisch und spielerisch eindeutig begrenzt?

### 13.5 Multiversum

- Sind universumsübergreifende Verbindungen seltene Entdeckungen, bewusst erschaffbare Phänomene oder beides?
- Können Universen Ressourcen oder nur Wissen und Entdeckungen austauschen?
- Gibt es gemeinsame multiversale Ereignisse?
- Welche Rolle spielen Realms im Verhältnis zu eigenständigen Universen?

### 13.6 Technik

- Lokale Universen, gehostete Sitzungen oder dedizierte Server?
- Welche Synchronisationsstrategie ist für die Simulation geeignet?
- Wie werden Sicherungen und Wiederherstellungen bei Onlineuniversen abgesichert?
- Welche Daten müssen serverseitig autoritativ sein?

---

## 14. Zusammenfassung

Das Multiversum gibt ECHOES die Möglichkeit, unterschiedliche Formen des Zusammenspiels zu vereinen, ohne die Freiheit und Sicherheit individueller Schöpfungen aufzugeben.

Ein Spieler kann sein eigenes Universum in Ruhe entwickeln, gemeinsam mit Freunden ein weiteres erschaffen und sich in separaten Universen an Wettbewerben oder Konflikten beteiligen.

Kein Spieler muss sein über Wochen oder Monate entwickeltes Universum riskieren, nur um Multiplayer erleben zu können.

Gleichzeitig bleibt Raum für intensive Konflikte und sogar vollständige Vernichtung – aber ausschließlich dort, wo dies ausdrücklich Teil des gewählten Spielmodus und Regelwerks ist.

> **Das Multiversum verbindet Schöpfungen. Es nimmt ihnen nicht ihre Eigenständigkeit.**

---

*Ende des Multiversum-Dokuments.*
