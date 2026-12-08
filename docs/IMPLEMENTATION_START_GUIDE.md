# ECHOES – Leitfaden für den Implementierungsstart

**Dokument:** Verbindlicher Start- und Umfangsleitfaden für den ersten technischen Prototyp  
**Version:** 1.0  
**Stand:** 06.12.2026  
**Status:** Implementierungsstart freigegeben – erster Prototyp, nicht vollständige Spielproduktion  
**Geltungsbereich:** Projektaufbau, technische Grundlage, erster spielbarer Vertical Slice und dessen Abnahme

---

## 1. Zweck und Freigabe

Die konzeptionelle Grundlage von ECHOES ist ausreichend ausgearbeitet, um mit der technischen Umsetzung zu beginnen. Die bisherigen systemweiten Simulationsdurchläufe haben zentrale Regeln für Entstehung, Kausalität, Energie, Materie, Emergenz, Autonomie, Identität, Fragmentierung und Verschmelzung geprüft.

Das bedeutet ausdrücklich nicht, dass jedes spätere Spielsystem bereits vollständig spezifiziert ist. Es bedeutet, dass ein erster technischer Prototyp gebaut werden kann, um Architektur, Bedienung, Darstellung und die Trennung von Simulation und Rendering praktisch zu validieren.

**Freigegeben ist der Beginn der technischen Grundlagen und eines eng begrenzten Vertical Slice. Nicht freigegeben ist die vollständige Implementierung sämtlicher Universums-, Lebens-, Bewusstseins-, Multiplayer- oder Multiversumssysteme.**

Dieser Leitfaden ist die verbindliche Arbeitsgrundlage für den ersten Implementierungsauftrag. Er ergänzt DEVELOPMENT_STANDARDS.md, ersetzt aber weder die Fachkonzepte noch die verbindliche UI-Referenz.

## 2. Maßgebliche Projektgrundlagen

Vor jeder relevanten Implementierungsentscheidung sind mindestens folgende Dokumente zu berücksichtigen:

| Dokument | Verbindlichkeit / Zweck |
|---|---|
| README.md | Projektidentität, aktuelle Werkzeuge und Projektstatus |
| docs/game-design/FOUNDATION.md | Unveränderliche Spielidentität und Designprinzipien |
| docs/DESIGN_COHERENCE.md | Zuständigkeiten, Begriffe, Dokumentrangfolge und gemeinsame Regeln |
| docs/DEVELOPMENT_STANDARDS.md | Verbindliche technische und organisatorische Entwicklungsregeln |
| docs/game-design/SYSTEM_MODEL.md | Fachliche Grundelemente und deren Beziehungen |
| docs/game-design/SIMULATION_ARCHITECTURE.md | Systemgrenzen, Kausalität, Simulation, Persistenz und Skalierung |
| docs/game-design/GAMEPLAY.md | Spielerrolle und zentrale Spielschleife |
| docs/game-design/PLAYER_CAPABILITIES.md | Die sieben festgelegten Activity-Bereiche |
| docs/game-design/PLAYER_INTERACTION_MODEL.md | Auswahl, Fokus, Untersuchung und Einflussnahme |
| docs/game-design/PLAYER_INTERFACE_CONCEPT.md | UI-Verhalten, Informationshierarchie und konkrete UI-Zustände |
| docs/game-design/UI-Reference.png | Verbindliche visuelle Referenz |

Die bestehende UI-Referenz muss direkt verwendet werden. Sie darf weder ersetzt noch durch eine neu erfundene alternative Oberfläche umgangen werden.

## 3. Ziel des ersten Prototyps

Der erste Prototyp soll eine kleine, technisch vollständige Spielerfahrung bereitstellen:

1. Das Spiel startet zuverlässig in einer 3D-Universumsansicht.
2. Der Spieler kann die Kamera frei bewegen, drehen und zoomen.
3. In der Welt existiert mindestens eine eindeutig identifizierbare Testmanifestation.
4. Der Spieler kann diese Manifestation auswählen und ihren Fokus öffnen.
5. Das Focus Panel zeigt Daten aus dem Simulationszustand und keine separat erfundenen UI-Werte.
6. Die Manifestation kann sich durch einen einfachen, nachvollziehbaren Simulationsprozess ohne permanente Spielereingabe verändern.
7. Der Spieler kann die Simulation anhalten und fortsetzen.
8. Die Darstellung liest den Simulationszustand, verändert ihn aber nicht eigenständig.
9. Der aktuelle Zustand kann gespeichert und wieder geladen werden.
10. Die Anwendung bleibt modular, testbar und für spätere Erweiterungen vorbereitet.

Der Prototyp soll das Grundgefühl von ECHOES vermitteln: ein kosmisches Diorama, das nicht nur betrachtet wird, sondern eigenständig auf nachvollziehbare Weise lebt.

## 4. Umsetzungsphasen

### P0.0 – Repository- und Projektprüfung

Vor Änderungen:

- Bestehendes Repository vollständig prüfen.
- Vorhandene Godot-Projektdateien, Szenen, Skripte, Assets, Add-ons und Konfigurationen identifizieren.
- Bestehende Implementierungen erhalten und erweitern; keine pauschalen Neuaufbauten.
- Prüfen, ob Godot 4.7.2 tatsächlich verfügbar und für das Projekt eingerichtet ist.
- Start-, Export- und Testverfahren dokumentieren.
- Eine knappe technische Bestandsaufnahme erstellen.

**Abnahme:** Das Projekt ist nachvollziehbar eingerichtet, startet in einer unveränderten Ausgangslage und vorhandene Arbeit wurde nicht überschrieben.

### P0.1 – Technisches Grundgerüst und World View

Umsetzen:

- Saubere Godot-Projektstruktur mit nachvollziehbaren Verantwortlichkeiten.
- Einstiegsszene und zentrale World View.
- 3D-Kamera mit freier Navigation, Rotation und Zoom.
- Eine einfache, performante kosmische Testszene ohne unnötige Asset-Abhängigkeiten.
- Grundlegende Beleuchtung und visuelle Orientierung.
- UI-Grundstruktur gemäß UI-Reference.png und PLAYER_INTERFACE_CONCEPT.md.
- Dunkle Standarddarstellung; die festgelegte UI-Struktur bleibt erhalten.
- Alle sieben Activity-Bereiche bleiben in ihrer festgelegten Benennung, Reihenfolge und Funktion unangetastet. Im ersten Prototyp dürfen noch nicht implementierte Aktionen klar als nicht verfügbar behandelt werden; es dürfen keine neuen Activity-Bereiche erfunden werden.

**Abnahme:** Start, Kameranavigation und Darstellung funktionieren stabil. Die UI-Grundstruktur ist erkennbar an der Referenz ausgerichtet.

### P0.2 – Simulationskern und erste Interaktion

Umsetzen:

- Simulationszustand als eigenständige Datenstruktur, unabhängig von Godot-Visuals und Szenenbäumen.
- Eindeutige IDs für Universum und Simulationsinstanzen.
- Trennung von Definitionen und konkreten Instanzen.
- Mindestens ein datengetriebenes Testobjekt beziehungsweise eine Testmanifestation.
- Auswahl, Fokus und Inspektion über das festgelegte Interaktionsmodell.
- Ein kleiner, deterministischer Prozess, der den Zustand einer Manifestation verändert.
- Ein nachvollziehbarer Ereignis- oder Änderungsverlauf für diesen Prozess.
- Pause und Fortsetzen der Simulationszeit.

Die Testmanifestation ist ein technischer Fixture und darf nicht als endgültig festgelegte Phänomenfamilie oder als neue Spielregel ausgegeben werden.

**Abnahme:** Ein Simulationszustand kann ohne Rendering getestet werden. Die sichtbare Darstellung entspricht diesem Zustand. Ein Simulationsprozess kann unabhängig von der Bildrate fortschreiten.

### P0.3 – Persistenz und Datenvalidierung

Umsetzen:

- JSON für Definitionen, Vorlagen und Konfigurationen.
- SQLite für persistente Spielerdaten, Universen, Instanzen und Fortschritt gemäß DEVELOPMENT_STANDARDS.md.
- Vor Auswahl einer Godot-SQLite-Erweiterung deren Godot-Kompatibilität, Plattformunterstützung, Lizenz, Wartbarkeit und Installationsweg prüfen und die Entscheidung dokumentieren.
- Versionierte Datenstrukturen und einen klaren Migrationsansatz vorbereiten.
- Speichern und Laden eines vollständigen minimalen Universumszustands.
- Validierung eingehender JSON-Definitionen und geladener Daten.
- Verständliche Fehlerbehandlung bei beschädigten, unvollständigen oder inkompatiblen Daten.
- Keine stillschweigende Rücksetzung auf einen leeren Spielstand bei Ladefehlern.

**Abnahme:** Ein gespeicherter Zustand lässt sich nach einem Neustart wiederherstellen. IDs, Beziehungen, Simulationszustand und relevante Historie bleiben konsistent.

### P0.4 – Erster integrierter Vertical Slice

Der gesamte Ablauf wird zusammengeführt:

**Spielstart → Universum betrachten → Kamera bewegen → Manifestation auswählen → Informationen untersuchen → autonome Zustandsänderung beobachten → Simulation pausieren/fortsetzen → speichern → neu starten → gespeicherten Zustand laden.**

**Abnahme:** Der Ablauf funktioniert durchgängig ohne manuelle Eingriffe in Dateien oder Debug-Werkzeuge.

### P0.5 – Technische Auswertung

Nach dem ersten Vertical Slice:

- Architektur und Modulgrenzen bewerten.
- Simulations- und Rendering-Leistung getrennt messen.
- Datenmodell und Persistenz prüfen.
- UI-Verhalten mit der verbindlichen Referenz abgleichen.
- Erkenntnisse und technische Entscheidungen dokumentieren.
- Konkrete nächste Ausbaustufe vorschlagen, bevor umfangreiche Fachsysteme implementiert werden.

## 5. Verbindliche Architektur- und Designleitplanken

### 5.1 Simulation vor Darstellung

- Simulationsregeln gehören nicht in visuelle Nodes, Animationen oder UI-Skripte.
- Das Entfernen oder Ausblenden einer Darstellung darf keine Simulationsinstanz löschen.
- Die Simulation muss ohne geöffnete World View und ohne Rendering testbar sein.
- Rendering und UI konsumieren Simulationsdaten über definierte Schnittstellen.

### 5.2 Zeit und Reproduzierbarkeit

- Simulationszeit ist von der Bildrate getrennt.
- Kein fachlicher Prozess darf ausschließlich über _process(delta) oder eine vergleichbare Frame-Schleife gesteuert werden.
- Zeitabhängige Prozesse verwenden eine zentrale, kontrollierte Zeitquelle.
- Zufallsentscheidungen müssen bei Tests über Seeds reproduzierbar sein.
- Die endgültige Tick- und Ereignisarchitektur bleibt eine dokumentationspflichtige technische Entscheidung. Keine unnötig komplexe Universal-Engine vor dem ersten Bedarf bauen.

### 5.3 Daten und Identitäten

- Definitionen und Instanzen bleiben getrennt.
- Instanzen besitzen stabile, eindeutige IDs.
- Beziehungen verweisen auf IDs und nicht auf flüchtige Szenen- oder Node-Pfade.
- Persistente Daten erhalten eine Versionskennung.
- Fachsysteme behalten ihre Zuständigkeit; kein einzelnes Manager-Skript darf sämtliche Simulationsregeln übernehmen.

### 5.4 Mehrsprachigkeit

- Deutsch und Englisch sind von Beginn an vorzubereiten.
- Sichtbare Texte erhalten Übersetzungsschlüssel.
- Keine fest eingebauten UI-Texte in Szenen oder Spielcode.
- Sprache und Spiellogik bleiben getrennt.
- Fehlende Übersetzungen müssen im Entwicklungsbetrieb auffallen.

### 5.5 Multiplayer und spätere Erweiterungen

- Stabile IDs, getrennte Simulationszeit und nachvollziehbare Zustandsänderungen werden von Anfang an berücksichtigt.
- P0 implementiert weder Netzwerkspiel noch Serverbetrieb, Accounts oder Synchronisation.
- Die Vorbereitung darf keine unnötigen Multiplayer-Abstraktionsschichten erzeugen.
- Einzelspieler muss lokal und vollständig funktionieren.

### 5.6 UI und Bedienung

- UI-Reference.png ist verbindlich.
- PLAYER_INTERFACE_CONCEPT.md konkretisiert das Verhalten.
- Die sieben Activity-Bereiche werden nicht umbenannt, verschoben, ersetzt oder erweitert.
- Keine neue Sidebar- oder HUD-Struktur ohne begründete Abstimmung.
- Die World View bleibt im Mittelpunkt.
- UI-Elemente zeigen tatsächliche Simulationsdaten und keine unabhängig gepflegten Fantasiewerte.

## 6. Was ausdrücklich noch nicht umgesetzt werden soll

Folgende Bereiche sind nicht Teil des ersten Prototyps:

- Vollständige Emergenz- und Kombinationslogik.
- Vollständiger Katalog aller Frequenzen, Resonanzen, Materieformen, Ressourcen und Phänomene.
- Vollständige Lebens-, Evolutions-, Bewusstseins- und Intelligenzsimulation.
- Vollständige Epochenprogression.
- Vollständige Domains-, Realms- und Multiversumverwaltung.
- Multiplayer, Koop, PvP, Online-Dienste oder Benutzerkonten.
- Modding- und Community-Infrastrukturen.
- Umfangreiche Produktions-, Wirtschafts- oder Automatisierungssysteme.
- Endgültiges Balancing und sämtliche numerischen Parameter.
- Aufwendige finale 3D-Assets, Effekte und Animationen.

Diese Bereiche werden nicht verworfen. Sie werden erst implementiert, wenn die technische Grundlage und die jeweiligen Fachkonzepte ausreichend vorbereitet sind.

## 7. Test- und Abnahmematrix

| Testbereich | Mindestprüfung | Erwartetes Ergebnis |
|---|---|---|
| Projektstart | Start auf sauberer Projektumgebung | Keine fehlenden Ressourcen oder Startfehler |
| Kamera | Rotation, Bewegung, Zoom und Grenzfälle | Stabile, kontrollierbare Navigation |
| Auswahl und Fokus | Auswahl, Abwahl, Fokuswechsel | UI und Weltzustand bleiben synchron |
| Simulation ohne Rendering | Simulationslauf ohne World View | Zustand entwickelt sich korrekt weiter |
| Bildratenunabhängigkeit | Gleicher Seed und gleiche Simulationszeit bei unterschiedlichen FPS | Gleiche fachliche Ergebnisse |
| Determinismus | Wiederholung eines Testlaufs mit gleichem Seed | Reproduzierbarer Verlauf, soweit vorgesehen |
| Zeitsteuerung | Pause, Fortsetzen und Zeitfortschritt | Keine unbeabsichtigten Zustandsänderungen während Pause |
| Datenvalidierung | Gültige, unvollständige und fehlerhafte Definitionen | Klare Annahme oder verständliche Ablehnung |
| Speichern und Laden | Neustart mit gespeichertem Zustand | Konsistente Wiederherstellung |
| Migration | Ältere Testdaten gegen neue Schemaversion | Kontrollierte Migration oder verständliche Ablehnung |
| Lokalisierung | Wechsel Deutsch/Englisch | Alle sichtbaren Texte werden korrekt aktualisiert |
| UI-Referenz | Vergleich mit UI-Reference.png | Struktur und sieben Activity-Bereiche bleiben erhalten |
| Performance | Repräsentative Anzahl von Testinstanzen | Messbare Basiswerte, keine unkontrollierten Frame-Berechnungen |
| Regression | Wiederholung aller zuvor bestandenen Tests | Keine unbeabsichtigten Funktionsverluste |

## 8. Arbeitsweise des Entwicklungsagenten

Der Agent arbeitet gemäß Abschnitt 14 der DEVELOPMENT_STANDARDS.md.

Zusätzlich gilt für den ersten Implementierungsauftrag:

1. Zuerst Repository, vorhandene Dateien und Dokumentation prüfen.
2. Vorhandene Implementierungen und Assets wiederverwenden, sofern sie geeignet sind.
3. Vor jeder größeren Architekturentscheidung eine kurze, nachvollziehbare Entscheidung dokumentieren.
4. Keine offenen Game-Design-Fragen eigenmächtig in verbindliche Spielregeln umwandeln.
5. Technische Annahmen ausdrücklich als Annahmen kennzeichnen.
6. Keine Platzhalter als fertig implementierte Funktionen ausgeben.
7. Jede Phase einzeln integrieren und testen.
8. Nach jeder Phase betroffene Dokumentation und Projektstatus aktualisieren.
9. Keine Dateien oder Funktionen entfernen, nur um einen schnelleren Neuaufbau zu ermöglichen.
10. Nach Abschluss einen Ergebnisbericht mit geänderten Dateien, Entscheidungen, Tests, Testergebnissen und offenen Punkten liefern.

Wenn eine technische Detailfrage den nächsten Schritt tatsächlich blockiert, soll der Agent eine konkrete Empfehlung mit Vor- und Nachteilen vorlegen. Er soll nicht wegen jeder kleinen Implementierungsentscheidung den gesamten Arbeitsfluss unterbrechen.

## 9. Verhältnis zu den bisherigen Simulationsdurchläufen

Die bisherigen sieben systemweiten Validierungsfälle bleiben fachliche Referenztests:

1. Erste Resonanz.
2. Entstehung eines autonomen Mikrosystems.
3. Alternativer materieller Emergenzweg.
4. Zusammengesetzte Emergenz aus mehreren Phänomenen.
5. Netzwerk aus eigenständigen Phänomenen.
6. Fragmentierung und Identitätskontinuität.
7. Verschmelzung und Transformation.

Sie müssen nicht vollständig implementiert sein, bevor P0 beginnen darf. Sie dienen als fachliche Regressionstests, sobald die entsprechenden Systeme schrittweise umgesetzt werden.

Weitere konzeptionelle Tests – beispielsweise Konkurrenz, Koexistenz, Symbiose oder Ressourcenknappheit – können während der Prototypentwicklung ergänzt werden. Sie sind keine pauschale Startblockade für das technische Grundgerüst.

## 10. Definition of Done für P0

P0 gilt erst dann als abgeschlossen, wenn:

- das Projekt zuverlässig startet;
- die 3D-World-View und die Kameranavigation funktionieren;
- die verbindliche UI-Grundstruktur umgesetzt ist;
- Auswahl und Fokus funktionieren;
- mindestens eine datengetriebene Testmanifestation existiert;
- ein autonomer Simulationsprozess unabhängig vom Rendering abläuft;
- Simulationszeit und Bildrate getrennt sind;
- Deutsch und Englisch technisch vorbereitet sind;
- SQLite-Persistenz und JSON-Definitionen gemäß Entwicklungsstandards integriert sind;
- Speichern und Laden erfolgreich getestet wurden;
- die Testmatrix dokumentiert und die relevanten Prüfungen bestanden sind;
- Architekturentscheidungen und offene Punkte dokumentiert sind;
- die bestehenden Game-Design-Prinzipien und sieben Activity-Bereiche unverändert eingehalten werden.

---

## 11. Freigabe für den Entwicklungsagenten

Der Entwicklungsagent darf auf Basis dieses Dokuments mit P0.0 beginnen und anschließend die Phasen P0.1 bis P0.5 schrittweise umsetzen.

**Die Freigabe gilt für einen kleinen, überprüfbaren Prototyp.** Sie ist keine Erlaubnis, sämtliche späteren Systeme vorzeitig zu implementieren oder offene Designfragen durch unbelegte Annahmen zu schließen.

> **Erst ein stabiles Fundament. Dann ein kleines lebendiges Universum. Danach lassen wir es wachsen.**

---

### Fortschrittsverweis (P0 → P1 → P1.1)

Die verbindlichen Leitplanken dieses Start-Leitfadens wurden schrittweise umgesetzt und sind in den technischen Abnahmedokumenten festgehalten:

- **P0 (Technischer Prototyp & Abnahme):** [P0_TECHNICAL_ASSESSMENT.md](technical/P0_TECHNICAL_ASSESSMENT.md)
- **P1 (ResonanceSystem, EnergyFlowSystem & Beeinflussen):** [P1_TECHNICAL_ARCHITECTURE.md](technical/P1_TECHNICAL_ARCHITECTURE.md)
- **P1.1 (Verständliches Spielerlebnis, Erkenntnissystem & epische 3D-Visualisierung):** [P1_1_PLAYER_EXPERIENCE.md](technical/P1_1_PLAYER_EXPERIENCE.md)

---

*Ende des Implementierungsstart-Leitfadens.*
