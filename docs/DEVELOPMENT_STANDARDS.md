# ECHOES – Entwicklungsstandards

**Dokument:** Technische und organisatorische Entwicklungsstandards  
**Version:** 1.0  
**Status:** Verbindliche Grundregeln; konkrete technische Detailentscheidungen werden in den jeweiligen Architektur- und Systemdokumenten ausgearbeitet  
**Geltungsbereich:** Gesamtes Projekt ECHOES – The Symphony of Creation

---

## 1. Zweck und Verbindlichkeit

Dieses Dokument definiert, nach welchen technischen, organisatorischen und qualitativen Grundsätzen ECHOES entwickelt wird.

Es ergänzt das [grundlegende Game-Design-Fundament](game-design/FOUNDATION.md). Während das Game-Design-Fundament beschreibt, was ECHOES ist und welches Spielerlebnis entstehen soll, beschreibt dieses Dokument, wie das Projekt aufgebaut, implementiert, dokumentiert, getestet und erweitert wird.

Die Regeln gelten für:

- Spielcode und Simulationslogik.
- Benutzeroberfläche und Bedienung.
- Datenmodelle, Spielstände und Konfigurationen.
- Grafiken, Audio und sonstige Assets.
- Einzelspieler- und Mehrspielerfunktionen.
- Entwicklungswerkzeuge und automatisierte Unterstützung.
- Dokumentation, Tests und Versionsverwaltung.

Abweichungen von verbindlichen Regeln müssen begründet und dokumentiert werden. Vorschläge und noch nicht abschließend entschiedene technische Details dürfen nicht stillschweigend als verbindliche Architektur behandelt werden.

### 1.1 Kennzeichnung von Entscheidungen

In der Projektdokumentation werden Aussagen nach ihrem Status unterschieden:

- **Festgelegt:** Gemeinsam beschlossene und verbindliche Projektentscheidung.
- **Vorgeschlagen:** Eine begründete Empfehlung, die noch bestätigt werden muss.
- **Offen:** Eine Frage, die vor der entsprechenden Implementierung geklärt werden muss.
- **Technische Umsetzung:** Eine konkrete Implementierungsentscheidung, die innerhalb der festgelegten Grundsätze getroffen wurde.

---

## 2. Sprache und Internationalisierung

**Status: Festgelegt – Mehrsprachigkeit ist von Beginn an verpflichtend.**

ECHOES wird von Anfang an für mehrere Sprachen entwickelt. Internationalisierung ist Bestandteil der Architektur und darf nicht erst nachträglich ergänzt werden.

### 2.1 Grundregeln

- Sämtliche für Spieler sichtbaren Texte müssen lokalisierbar sein.
- Keine fest eingebauten UI-Texte in Spielcode, Szenen oder UI-Komponenten.
- Texte werden über eindeutige Übersetzungsschlüssel referenziert.
- Übersetzungen werden zentral verwaltet und nicht über das Projekt verteilt dupliziert.
- Sprache und Inhalt müssen voneinander getrennt bleiben.
- Eine zur Laufzeit geänderte Sprache soll ohne Neustart des Spiels übernommen werden können.
- Fehlende Übersetzungen müssen während der Entwicklung erkennbar sein.
- Übersetzungsschlüssel müssen stabil, eindeutig und nachvollziehbar benannt werden.
- Texte dürfen nicht durch unkontrollierte Verkettung zusammengesetzt werden, wenn dadurch Grammatik, Wortstellung oder Pluralformen anderer Sprachen beeinträchtigt werden.
- Datums-, Zahlen-, Zeit-, Prozent- und Einheitenformate müssen lokalisiert werden.
- Dynamische Texte müssen Platzhalter und sprachabhängige Pluralregeln unterstützen.
- Schriftarten und UI-Layouts müssen auf unterschiedliche Zeichensätze, Textlängen und Schreibrichtungen vorbereitet sein.

### 2.2 Startsprachen

Zum Projektstart sind vorgesehen:

1. Deutsch
2. Englisch

Weitere Sprachen müssen ergänzt werden können, ohne die Spiellogik oder bestehende Inhalte umzubauen.

### 2.3 Sprache der Entwicklungsdokumentation

Die Projekt- und Entwicklungsdokumentation wird grundsätzlich auf Deutsch verfasst.

Das gilt insbesondere für:

- Game-Design-Dokumente.
- Systembeschreibungen.
- Architekturentscheidungen.
- technische Dokumentation.
- Kommentare und Erklärungen in Konfigurationsdateien.
- Aufgaben, Entwicklungspläne und Testbeschreibungen.

Code-Bezeichner wie Klassen, Methoden, Variablen, Schnittstellen und APIs dürfen und sollen bei Bedarf englisch bleiben, um einheitliche technische Konventionen zu wahren.

Eigennamen und bewusst englische Begriffe der Spielwelt – beispielsweise **The Silence**, **Resonance** oder **Primordial Essence** – dürfen ihre festgelegte Form behalten. Ihre sichtbaren Beschreibungen und Erklärungen müssen lokalisierbar sein.

---

## 3. Datenhaltung und Datenformate

**Status: Festgelegt – SQLite und JSON werden gemeinsam verwendet.**

ECHOES trennt persistente Spielerdaten von Definitionen, Vorlagen und Konfigurationen.

### 3.1 SQLite – persistente Daten

SQLite ist die vorgesehene lokale Datenbank für strukturierte, dauerhafte Spieldaten.

Dazu gehören insbesondere:

- Universen und deren Metadaten.
- Spielstände und Fortschritt.
- Erschaffene Phänomene und ihre Zustände.
- Beziehungen und Verbindungen zwischen Spielobjekten.
- Entdeckungen und Freischaltungen.
- Spielerbezogene Einstellungen und Zuordnungen.
- Sitzungs- und Synchronisationsinformationen, sofern später benötigt.
- Versionsinformationen und Migrationsstände gespeicherter Daten.

Die Datenbank muss lokal und ohne externe Serverinfrastruktur funktionieren.

**Technischer Hinweis:** Godot stellt keine vollständige native SQLite-Datenbankintegration als allgemeine Standardfunktion bereit. Die konkrete Erweiterung oder Integrationsmethode wird in der technischen Architektur festgelegt und hinsichtlich Wartbarkeit, Plattformunterstützung, Lizenz und Mehrspielerfähigkeit geprüft.

### 3.2 JSON – Definitionen und Konfigurationen

JSON wird für lesbare, versionierbare und datengetriebene Definitionen verwendet.

Dazu gehören beispielsweise:

- Phänomen-Vorlagen und Phänomenklassen.
- Frequenz- und Resonanzprofile.
- Eigenschaften und mögliche Zustandsdefinitionen.
- Regeln für Wechselwirkungen und Transformationen.
- Epochen und Fortschrittsdefinitionen.
- Naturgesetze und Modifikatoren.
- Spielmodi und Regelprofile.
- Balancing-Werte.
- UI- und Inhaltsdefinitionen, sofern sie nicht besser über das Lokalisierungssystem verwaltet werden.

JSON-Dateien müssen eine nachvollziehbare Struktur besitzen. Wo erforderlich, werden Schemata oder Validierungsregeln definiert.

### 3.3 Trennung von Definition und Instanz

Eine Definition beschreibt, welche Art von Objekt existieren kann und welche grundsätzlichen Eigenschaften und Regeln gelten.

Eine Instanz ist ein konkretes, im Universum erzeugtes Objekt mit eigener Identität, Position, Entwicklung und individuellem Zustand.

Beispiel:

- Eine Phänomen-Definition beschreibt die Klasse eines Resonanzwirbels.
- Eine Phänomen-Instanz ist ein bestimmter Resonanzwirbel in einem konkreten Universum.

Definitionen und Instanzen dürfen nicht miteinander vermischt werden.

### 3.4 Keine externe Datenbankpflicht

- Das Einzelspieler-Spiel muss vollständig lokal funktionieren.
- Es wird keine externe Datenbank wie MySQL oder PostgreSQL vorausgesetzt.
- Netzwerkdienste und Cloud-Funktionen sind optionale spätere Erweiterungen.
- Eine mögliche Synchronisierung zwischen Geräten darf die lokale Spielfähigkeit nicht grundsätzlich voraussetzen oder ersetzen.

---

## 4. Architektur und Modularität

**Status: Festgelegt – Systeme werden modular und mit klaren Verantwortlichkeiten entwickelt.**

Die Architektur muss Erweiterungen ermöglichen, ohne eine unnötig komplexe oder starre Struktur aufzubauen.

### 4.1 Verantwortlichkeiten

- Jedes größere System besitzt eine klar definierte Aufgabe.
- Zuständigkeiten dürfen nicht unkontrolliert zwischen Systemen dupliziert werden.
- Systeme kommunizieren über definierte Schnittstellen und nachvollziehbare Ereignisse.
- Abhängigkeiten müssen bewusst gestaltet und möglichst gering gehalten werden.
- Änderungen an einem System dürfen keine versteckten Seiteneffekte in anderen Systemen erzeugen.
- Gemeinsame Funktionen werden zentral bereitgestellt, wenn dadurch tatsächlich Duplikate und Inkonsistenzen vermieden werden.

Beispiele für fachliche Systeme sind:

- Existenz- und Eigenschaftssystem.
- Frequenz- und Resonanzsystem.
- Ressourcenverwaltung.
- Phänomensystem.
- Evolutions- und Prozesssystem.
- Universumssystem.
- Schöpfungs- und Interaktionssystem.
- Entdeckungs- und Fortschrittssystem.
- Speicher- und Datenverwaltung.
- Benutzeroberfläche und Darstellung.

Diese Aufzählung ist eine fachliche Orientierung und noch keine endgültige technische Modulstruktur.

### 4.2 Trennung von Simulation und Darstellung

**Die Simulation ist unabhängig von der grafischen Darstellung.**

- Die Existenz und der Zustand eines Phänomens dürfen nicht davon abhängen, ob es gerade sichtbar ist.
- Simulationsregeln dürfen nicht in rein visuellen Komponenten versteckt sein.
- Darstellungskomponenten lesen Simulationszustände und visualisieren sie.
- Visuelle Effekte dürfen keine unbeabsichtigten Änderungen an der Spielmechanik auslösen.
- Die Simulation muss grundsätzlich auch ohne gerenderte Szene testbar sein.

Diese Trennung ist eine zentrale Voraussetzung für Skalierbarkeit, reproduzierbare Tests, Offline-Fortschritt und spätere Synchronisation.

### 4.3 Keine unnötige Abstraktion

Modularität bedeutet nicht, jedes kleine Detail in ein eigenes Framework zu verwandeln.

- Abstraktionen müssen einen konkreten Nutzen besitzen.
- Keine generischen Systeme ohne tatsächlichen Anwendungsfall.
- Keine unnötigen Schichten oder Weiterleitungen.
- Neue Architekturkomplexität muss durch Wartbarkeit, Wiederverwendung, Testbarkeit oder Erweiterbarkeit gerechtfertigt sein.

---

## 5. Datengetriebene Spielentwicklung

**Status: Festgelegt – Inhalte und Regeln sollen möglichst über Daten erweiterbar sein.**

Neue Spielinhalte sollen möglichst durch Definitionen und Konfigurationen ergänzt werden können, statt für jede Variante neue Sonderlogik zu benötigen.

Dazu gehören insbesondere:

- Neue Phänomenklassen und Vorlagen.
- Neue Eigenschaften und Frequenzprofile.
- Resonanz- und Wechselwirkungsregeln.
- Ressourcenprofile und Klassifizierungen.
- Epochen, Entdeckungen und Freischaltungen.
- Naturgesetze und Modifikatoren.
- Spielmodi und benutzerdefinierte Regelwerke.

Die Spiellogik bleibt für allgemeine Berechnungen und Regeln verantwortlich. Daten beschreiben die konkreten Inhalte und Parameter.

### 5.1 Validierung

- Externe oder bearbeitbare Definitionen müssen beim Laden validiert werden.
- Fehlende Pflichtfelder und ungültige Werte müssen verständlich gemeldet werden.
- Ungültige Definitionen dürfen nicht unbemerkt zu inkonsistenten Spielzuständen führen.
- Fehlerhafte optionale Inhalte sollen nach Möglichkeit isoliert behandelt werden können.
- Datenformate und Definitionen müssen versionierbar sein.

### 5.2 Grenzen der Datengetriebenheit

Nicht jede komplexe Mechanik muss vollständig in JSON abgebildet werden. Komplexe Algorithmen gehören in geeignete Code-Komponenten. JSON definiert deren Parameter, Regeln und Inhalte, soweit dies sinnvoll und sicher möglich ist.

---

## 6. Multiplayerfähigkeit und Multiversum

**Status: Festgelegt – Multiplayerfähigkeit wird von Beginn an architektonisch berücksichtigt. Die konkrete Multiplayer-Implementierung ist noch nicht freigegeben.**

ECHOES wird zunächst als vollständiges Einzelspieler-Spiel entwickelt. Die Architektur darf jedoch keine unnötigen Hindernisse für spätere Mehrspielerfunktionen schaffen.

### 6.1 Grundmodell

- Das Multiversum ist die übergeordnete Struktur.
- Jedes Universum besitzt einen eigenständigen Simulationszustand.
- Ein Universum kann allein oder gemeinsam von mehreren Spielern entwickelt werden.
- Ein Universum muss unabhängig von einer aktiven Multiplayer-Sitzung existieren können.
- Spielmodus und Regelwerk bestimmen, welche Interaktionen innerhalb eines Universums erlaubt sind.
- Verschiedene Universen können später über definierte Mechanismen miteinander interagieren.

### 6.2 Architektonische Vorbereitung

- Spielobjekte erhalten stabile, eindeutige Identitäten.
- Zustandsänderungen müssen nachvollziehbar und übertragbar sein.
- Simulationszeit und Darstellungstakt werden voneinander getrennt.
- Spieleridentität, Eigentum und Berechtigungen werden als eigenständige Konzepte behandelt.
- Systeme dürfen nicht grundsätzlich davon ausgehen, dass nur ein Spieler existiert.
- Die Simulation muss eine spätere autoritative Instanz beziehungsweise einen autoritativen Host unterstützen können.
- Lokale Einzelspieler-Simulation darf durch die Vorbereitung nicht unnötig verkompliziert werden.

### 6.3 Spielmodi und Regelwerke

Vorgesehene Spielausrichtungen sind unter anderem:

- Solo und friedliche Schöpfung.
- Gemeinsame Schöpfung und Koop.
- Indirekter Wettbewerb.
- Direkter Konflikt und PvP.
- Vollständiger Konflikt einschließlich möglicher Vernichtung.
- Experimentelle und benutzerdefinierte Spielvarianten.

Die konkreten Modi, Konfliktregeln, Siegbedingungen, Schutzmechanismen und Konsequenzen werden in einem eigenen Multiversum- und Spielmodusdokument ausgearbeitet.

### 6.4 Freiheit und Transparenz

- Spieler müssen vor dem Beitritt erkennen können, welche Regeln und Risiken in einem Universum gelten.
- Geschützte, risikobehaftete und auf vollständige Vernichtung ausgelegte Universen müssen klar unterscheidbar sein.
- Bestehende Spielstände dürfen nicht unbemerkt in einen anderen Risikotyp überführt werden.
- Eigentums- und Zugriffsrechte müssen nachvollziehbar sein.
- Multiplayer darf kein Pflichtbestandteil des Einzelspieler-Erlebnisses werden.

### 6.5 Sicherheit

Sobald Netzwerkfunktionen implementiert werden, dürfen Client-Angaben nicht ungeprüft als vertrauenswürdig behandelt werden.

- Kritische Spielzustände müssen server- oder hostseitig validiert werden.
- Berechtigungen müssen vor schreibenden Aktionen geprüft werden.
- Netzwerkdaten müssen validiert und begrenzt werden.
- Fehlerhafte oder manipulierte Eingaben dürfen keine beliebigen Spielzustände erzeugen.
- Die konkrete Sicherheitsarchitektur wird vor der Implementierung von Onlinefunktionen spezifiziert.

---

## 7. Spielstände, Datensicherheit und Migrationen

Spielstände sind dauerhafte Spielerwerte und müssen entsprechend geschützt werden.

### 7.1 Speicherregeln

- Spielstände müssen eindeutig identifizierbar sein.
- Jedes Universum besitzt eine eigene persistente Identität.
- Spielzustand und temporäre Darstellungsdaten werden getrennt behandelt.
- Speichervorgänge müssen gegen unvollständige Schreibvorgänge abgesichert sein.
- Fehler beim Speichern müssen verständlich gemeldet werden.
- Automatische Sicherungen und mehrere Speicherstände sollen unterstützt werden.
- Kritische Daten dürfen nicht ausschließlich im Arbeitsspeicher existieren.

### 7.2 Versionierung und Migration

- Jede persistente Datenstruktur erhält eine nachvollziehbare Versionskennung.
- Änderungen am Speicherformat benötigen bei Bedarf Migrationsroutinen.
- Bestehende Spielstände dürfen durch Updates nicht ohne Warnung unbrauchbar werden.
- Migrationen müssen nachvollziehbar und möglichst testbar sein.
- Vor risikoreichen Migrationen muss eine Sicherungsmöglichkeit bestehen.
- Rückwärts- und Vorwärtskompatibilität werden je nach Änderung ausdrücklich bewertet und dokumentiert.

---

## 8. Simulation, Zeit und Performance

ECHOES muss auch mit einer großen Zahl von Phänomenen, Beziehungen und autonomen Prozessen stabil funktionieren.

### 8.1 Simulationsregeln

- Die Simulationslogik darf nicht an die Bildrate gekoppelt sein.
- Zeitabhängige Prozesse müssen über ein definiertes Zeitmodell laufen.
- Berechnungen müssen reproduzierbar und testbar sein, soweit die jeweilige Mechanik dies erfordert.
- Zufall muss kontrolliert und bei Bedarf über Seeds reproduzierbar gemacht werden.
- Nicht sichtbare Phänomene müssen nicht zwangsläufig mit derselben Detailtiefe wie sichtbare Phänomene berechnet werden.
- Die Simulation darf keine unnötigen Berechnungen pro Frame durchführen.
- Zeitliche Aktualisierungsintervalle und Detailstufen müssen je nach System sinnvoll gewählt werden.

### 8.2 Skalierung

- Wiederverwendung und Instanzierung werden dort eingesetzt, wo sie technisch sinnvoll sind.
- Große Mengen ähnlicher Objekte müssen effizient verarbeitet und dargestellt werden können.
- LOD und Sichtbarkeitsbereiche werden berücksichtigt.
- Partikel, Lichtquellen, Shader und volumetrische Effekte müssen kontrollierbar sein.
- Simulation und Rendering müssen unabhängig optimierbar bleiben.
- Speicherverbrauch und Rechenaufwand müssen bei wachsenden Universen überwacht werden.

### 8.3 Qualitätsprofile

Vorgesehen sind folgende Grafikprofile:

- **Cinematic:** Höhere visuelle Qualität und umfangreichere Effekte.
- **Balanced:** Ausgewogenes Verhältnis zwischen Darstellung und Leistung.
- **Performance:** Reduzierte Effekte und geringere Hardwareanforderungen.

Die Profile müssen relevante Einstellungen zentral steuern. Einzelne Effekte sollen bei Bedarf zusätzlich manuell angepasst werden können.

### 8.4 Zielhardware und Messbarkeit

Die vorhandene Entwicklungs-Hardware dient als frühe praktische Testbasis. Daraus wird jedoch nicht automatisch die endgültige Mindest- oder Zielhardware abgeleitet.

Performance-Anforderungen und Budgets müssen anhand realer Messungen und repräsentativer Szenarien festgelegt werden.

---

## 9. Benutzeroberfläche und Bedienung

Die 3D-Welt bleibt das Zentrum des Spielerlebnisses.

### 9.1 Grundregeln

- UI und Spiellogik werden getrennt entwickelt.
- UI-Komponenten müssen modular und wiederverwendbar sein.
- Die Oberfläche zeigt kontextbezogene Informationen und vermeidet unnötige Überladung.
- Alle sichtbaren Texte sind lokalisierbar.
- Unterschiedliche Auflösungen und Seitenverhältnisse werden unterstützt.
- Eingaben und Aktionen müssen konsistent und nachvollziehbar sein.
- Wichtige Ereignisse und Zustände der Welt müssen verständlich vermittelt werden.

### 9.2 Visuelle Leitlinien

- Dunkles Design ist die Standarddarstellung.
- Ein heller Darstellungsmodus soll als Alternative möglich sein.
- Visuelle Effekte und Animationen müssen kontrollierbar bleiben.
- Die Benutzeroberfläche darf die kosmische Welt nicht unnötig verdecken.
- Lesbarkeit und Bedienbarkeit haben Vorrang vor rein dekorativen Effekten.

### 9.3 Barrierefreiheit

Barrierefreiheit wird bei der Gestaltung berücksichtigt und nicht erst am Ende ergänzt.

Zu prüfen und schrittweise umzusetzen sind unter anderem:

- Skalierbare UI-Größen.
- Ausreichende Kontraste.
- Verständliche Symbole und zusätzliche Textinformationen.
- Anpassbare Eingabebelegung.
- Reduzierbare Bewegungs- und Partikeleffekte.
- Einstellungen für Audio und visuelle Rückmeldungen.
- Bedienbarkeit mit unterschiedlichen Eingabemethoden.

---

## 10. Codequalität und Programmierregeln

### 10.1 Lesbarkeit

- Klassen, Methoden, Variablen und Schnittstellen erhalten aussagekräftige Namen.
- Code folgt einheitlichen Formatierungs- und Benennungskonventionen.
- Methoden sollen klar abgegrenzte Aufgaben erfüllen.
- Unnötig komplexe Kontrollflüsse sind zu vermeiden.
- Magische Zahlen und verstreute Konfigurationswerte sind zu vermeiden.
- Gemeinsame Regeln und Konstanten werden an geeigneter Stelle zentral definiert.

### 10.2 Fehlerbehandlung

- Fehler müssen nachvollziehbar behandelt werden.
- Fehler dürfen nicht stillschweigend verschluckt werden.
- Fehlermeldungen sollen Ursache und betroffenen Kontext erkennen lassen.
- Erwartbare Fehlerfälle müssen von Programmierfehlern unterschieden werden.
- Fehler in optionalen Systemen sollen nach Möglichkeit nicht das gesamte Spiel zum Absturz bringen.
- Kritische Datenfehler dürfen nicht durch scheinbar erfolgreiche Standardwerte verdeckt werden.

### 10.3 Kommentare und Dokumentation

- Kommentare erklären vor allem Gründe, Zusammenhänge und nicht offensichtliche Entscheidungen.
- Öffentliche Schnittstellen und komplexe Algorithmen werden dokumentiert.
- Nicht mehr zutreffende Kommentare müssen bei Änderungen angepasst werden.
- Dokumentation darf dem tatsächlichen Implementierungsstand nicht widersprechen.
- Code-Bezeichner bleiben grundsätzlich englisch; erklärende Kommentare und technische Dokumentation werden auf Deutsch verfasst.

### 10.4 Vollständigkeit

- Neue Funktionen müssen vollständig in die bestehende Projektstruktur integriert werden.
- Notwendige Aufrufe, Signale, Ereignisse, Schnittstellen und Fehlerbehandlungen dürfen nicht ausgelassen werden.
- Keine Platzhalterimplementierungen als vermeintlich fertige Funktionen.
- Nicht implementierte Funktionen müssen ausdrücklich als solche gekennzeichnet sein.
- Bestehende Funktionalität darf nicht ohne dokumentierten Grund entfernt oder ersetzt werden.

---

## 11. Tests und Qualitätssicherung

Tests sind Bestandteil der Entwicklung und keine optionale Abschlussarbeit.

### 11.1 Testebenen

- **Unit-Tests:** Einzelne Berechnungen, Regeln und Komponenten.
- **Integrationstests:** Zusammenspiel mehrerer Systeme.
- **Simulationstests:** Entwicklung und Wechselwirkungen über definierte Zeiträume.
- **Datenvalidierung:** Definitionen, Konfigurationen und gespeicherte Daten.
- **Regressionstests:** Schutz bereits funktionierender Abläufe.
- **Performance-Tests:** Rechenzeit, Speicherverbrauch und Darstellung bei repräsentativer Last.

### 11.2 Besondere Testbereiche

Besonders wichtige Systeme müssen reproduzierbar getestet werden können:

- Frequenz- und Resonanzberechnungen.
- Ressourcenentstehung und Umwandlung.
- Phänomenentwicklung und autonome Prozesse.
- Räumliche Wechselwirkungen.
- Simulationszeit und Offline-Fortschritt.
- Speichern, Laden und Migration.
- Spätere Synchronisation und Berechtigungen.

### 11.3 Abnahmekriterien

Eine Funktion gilt nicht allein deshalb als fertig, weil sie in einem einzelnen Testlauf sichtbar funktioniert.

Vor Abschluss müssen mindestens geprüft werden:

- Erwartetes Verhalten.
- Fehler- und Grenzfälle.
- Integration in bestehende Systeme.
- Datenpersistenz, sofern relevant.
- Lokalisierung, sofern sichtbare Texte betroffen sind.
- Performance-Auswirkungen, sofern relevant.
- Dokumentation und nachvollziehbarer Entwicklungsstand.

---

## 12. Grafik, Audio und externe Ressourcen

### 12.1 Werkzeuge und Zuständigkeiten

Als aktuelle Arbeitsgrundlage sind vorgesehen:

- **Godot 4.7.2:** Spiel, Simulation, Darstellung, Interaktion und Audiointegration.
- **Blender 4.2.3 LTS:** 3D-Modelle, Geometrie, Materialien und Animationen.
- **Google Antigravity mit Gemini Neon:** Entwicklungsumgebung und KI-gestützte Entwicklungsarbeit.

Diese Angaben beschreiben den aktuellen Projektstand. Änderungen an Werkzeugen oder Versionen müssen auf Kompatibilität und Auswirkungen geprüft werden.

### 12.2 Asset-Regeln

- Assets sollen modular und wiederverwendbar aufgebaut sein.
- Herkunft und Nutzungsrechte externer Assets müssen dokumentiert werden.
- Ungeklärte oder nicht lizenzierte Ressourcen dürfen nicht in das Projekt übernommen werden.
- Modelle, Texturen, Animationen und Audio müssen hinsichtlich Qualität und Speicherbedarf optimiert werden.
- Assets sollen nach Möglichkeit für unterschiedliche Qualitätsstufen geeignet sein.
- Import- und Exportprozesse müssen nachvollziehbar bleiben.

### 12.3 Trennung von Inhalt und Mechanik

Visuelle und akustische Assets dürfen nicht die einzige Quelle spielmechanischer Informationen sein. Spielrelevante Zustände müssen in der Simulation eindeutig vorliegen und von Darstellung und Audio interpretiert werden.

---

## 13. Projektorganisation und Versionsverwaltung

**GitHub ist die zentrale Versions- und Dokumentationsquelle des Projekts.**

### 13.1 Versionsverwaltung

- Änderungen werden über nachvollziehbare Commits festgehalten.
- Commit-Nachrichten beschreiben den tatsächlichen Inhalt der Änderung.
- Größere Funktionen werden möglichst in überschaubare Entwicklungsabschnitte unterteilt.
- Unfertige Experimente werden nicht unkontrolliert in stabile Projektstände übernommen.
- Temporäre Dateien, lokale Konfigurationen, Zugangsdaten und generierte Dateien gehören nicht unkontrolliert ins Repository.
- Geheimnisse, Tokens und private Zugangsdaten dürfen niemals eingecheckt werden.

### 13.2 Dokumentationsstruktur

- Dokumente werden thematisch und nachvollziehbar abgelegt.
- Jede wichtige Architektur- oder Designentscheidung wird an einer geeigneten Stelle dokumentiert.
- Widersprüchliche Dokumentationen müssen bereinigt werden.
- Veraltete Entscheidungen dürfen nicht unkommentiert als aktuell erscheinen.
- Die zentrale Projektdokumentation ist vor einer Implementierung zu prüfen.

### 13.3 Änderungen an bestehenden Systemen

Vor einer Änderung muss die bestehende Implementierung und ihre Abhängigkeiten geprüft werden.

- Keine großflächigen Umbauten ohne konkreten Bedarf.
- Bestehende Funktionen und Schnittstellen müssen berücksichtigt werden.
- Änderungen müssen auf Seiteneffekte geprüft werden.
- Entfernte oder geänderte Funktionen müssen dokumentiert werden.
- Neue Abhängigkeiten müssen begründet und hinsichtlich Wartbarkeit, Lizenz und Plattformunterstützung geprüft werden.

---

## 14. Entwicklung mit KI-Unterstützung

KI-gestützte Werkzeuge wie Gemini Neon in Antigravity sind Entwicklungsassistenten. Sie ersetzen nicht die verbindlichen Projektentscheidungen und Dokumentationen.

### 14.1 Verbindliche Arbeitsweise

Vor einer Änderung muss das Werkzeug:

1. Die relevante Projektdokumentation lesen.
2. Die betroffenen Dateien und vorhandenen Implementierungen prüfen; bei konzeptionellen Änderungen zusätzlich die Zuständigkeits- und Konsolidierungsregeln in `docs/DESIGN_COHERENCE.md` berücksichtigen.
3. Abhängigkeiten und Auswirkungen der geplanten Änderung ermitteln.
4. Die Änderung in die bestehende Architektur einordnen.
5. Die Implementierung vollständig und konsistent durchführen.
6. Relevante Tests und Prüfungen ausführen.
7. Dokumentation und Projektstatus aktualisieren.

### 14.2 Grenzen autonomer Änderungen

- Keine eigenmächtige Änderung festgelegter Designprinzipien.
- Keine stillschweigende Ersetzung technischer Entscheidungen.
- Keine Entfernung bestehender Funktionen ohne Begründung.
- Keine erfundenen APIs oder nicht geprüften Abhängigkeiten.
- Keine als fertig ausgegebenen Platzhalter.
- Keine unnötigen Komplettumbauten.
- Offene Fragen müssen als offen dokumentiert werden, statt Annahmen als Beschlüsse auszugeben.

### 14.3 Ergebnisberichte

Nach abgeschlossenen Entwicklungsaufgaben soll eine kurze, nachvollziehbare Zusammenfassung enthalten sein:

- Was wurde geändert?
- Welche Dateien und Systeme sind betroffen?
- Welche Entscheidungen oder Annahmen wurden getroffen?
- Welche Tests wurden ausgeführt und mit welchem Ergebnis?
- Was ist noch offen oder nicht umgesetzt?

---

## 15. Erweiterbarkeit und Community-Inhalte

ECHOES soll langfristig um neue Inhalte und Spielvarianten erweitert werden können.

Dazu können perspektivisch gehören:

- Zusätzliche Phänomen- und Ressourcen-Definitionen.
- Neue Resonanz- und Wechselwirkungsregeln.
- Neue Naturgesetze und Spielmodi.
- Benutzerdefinierte Universums-Regelwerke.
- Community-erstellte Inhalte und Herausforderungen.
- Austausch und Präsentation von Schöpfungen.

### 15.1 Grundregeln

- Erweiterungen sollen klar definierte Schnittstellen verwenden.
- Fremde Inhalte müssen validiert werden.
- Erweiterungen dürfen nicht ungeprüft auf interne Spielzustände zugreifen.
- Kompatibilität und Versionierung müssen berücksichtigt werden.
- Sicherheitsrelevante Regeln dürfen nicht allein durch nicht vertrauenswürdige Inhaltsdaten außer Kraft gesetzt werden.

Ein öffentliches Modding- oder Erweiterungssystem ist damit noch nicht beschlossen. Die Architektur soll spätere Möglichkeiten nicht unnötig verbauen.

---

## 16. Zentrale Entwicklungsgrundsätze

Die folgenden Regeln fassen die verbindliche Haltung des Projekts zusammen:

1. **Mehrsprachigkeit von Anfang an:** Keine nachträgliche Internationalisierung.
2. **SQLite und JSON:** Persistente Spielerdaten und Definitionen werden bewusst getrennt.
3. **Modularität:** Systeme besitzen klare Verantwortlichkeiten.
4. **Simulation vor Darstellung:** Die Welt funktioniert unabhängig vom Rendering.
5. **Datengetriebene Inhalte:** Neue Inhalte sollen möglichst ohne neue Sonderlogik ergänzt werden können.
6. **Multiplayerfähigkeit vorbereiten:** Einzelspieler bleibt vollständig, die Architektur bleibt erweiterbar.
7. **Datenbeständigkeit:** Spielstände und Fortschritt werden geschützt und versioniert.
8. **Performance bewusst gestalten:** Skalierbarkeit wird von Anfang an berücksichtigt.
9. **Qualität und Vollständigkeit:** Funktionen werden integriert, geprüft und dokumentiert.
10. **Nachvollziehbare Entscheidungen:** Festgelegtes, Vorgeschlagenes und Offenes bleibt klar unterscheidbar.
11. **Keine unnötige Komplexität:** Architektur muss einen konkreten Nutzen besitzen.
12. **Spielerfreiheit bewahren:** Technische Entscheidungen dürfen die grundlegende Designphilosophie von ECHOES nicht unbegründet einschränken.

---

## 17. Noch separat auszuarbeitende technische Entscheidungen

Dieses Dokument legt Grundsätze fest, ersetzt aber keine detaillierte technische Architektur.

Folgende Punkte werden in späteren Dokumenten konkretisiert:

- Exakte Godot-Projekt- und Modulstruktur.
- SQLite-Erweiterung beziehungsweise Integrationsmethode.
- Datenbankschema und Migrationsmechanismus.
- JSON-Schemata und Validierungsverfahren.
- Lokalisierungsformat und Übersetzungsworkflow.
- Simulationszeit, Taktung und Offline-Nachberechnung.
- Ereignis- und Kommunikationsmodell zwischen Systemen.
- Identitäts- und Zustandsmodell für Universen und Phänomene.
- Multiplayer- und Synchronisationsarchitektur.
- Host-/Servermodell und Sicherheitskonzept.
- Modding- und Erweiterungsschnittstellen.
- Konkrete Performance-Budgets und Zielhardware.

Diese Entscheidungen werden getroffen, wenn die jeweiligen Systeme ausreichend definiert sind. Sie dürfen nicht durch vorzeitige Implementierungsannahmen festgeschrieben werden.

---

*Ende der Entwicklungsstandards.*
