# ECHOES – Simulationsdurchlauf: Vom ersten Echo zum eigenständigen Phänomen

**Dokument:** Konzeptioneller End-to-End-Test der frühen Universumssimulation  
**Version:** 0.1  
**Status:** Konzeptuell konsolidierter Validierungsfall – die fünf im Durchlauf erkannten Grundsatzfragen sind durch abgestimmte Systemregeln beantwortet; konkrete Parameter, Formeln und technische Umsetzung bleiben offen  
**Zuordnung:** Game Design / Simulationsarchitektur / Gameplay  
**Grundlagen:** `FOUNDATION.md`, `THE_SILENCE.md`, `FIRST_ECHO.md`, `THE_AWAKENING.md`, `RESONANCE_SYSTEM.md`, `ENERGY_FLOW_SYSTEM.md`, `PHENOMENON_SYSTEM.md`, `DISCOVERY_AND_KNOWLEDGE_SYSTEM.md`, `GAMEPLAY.md`, `PLAYER_INTERACTION_MODEL.md`, `SIMULATION_ARCHITECTURE.md`  
**Zweck:** Dieses Dokument spielt einen kleinen, zusammenhängenden Ausschnitt der ECHOES-Simulation durch. Es prüft, ob Echo, Frequenz, Resonanz, Energiefluss, Phänomenentstehung, Spielerwissen und Einflussnahme logisch ineinandergreifen.

---

## 1. Ziel und Abgrenzung

Der Durchlauf untersucht eine zentrale Frage:

**Wie kann aus einer zunächst unbekannten Manifestation durch nachvollziehbare Wechselwirkungen ein eigenständiges Phänomen entstehen, ohne dass der Spieler ein fertiges Ergebnis auswählt oder die Simulation Energie aus dem Nichts erzeugt?**

Der Ablauf beginnt nach dem Ursprungsgeschehen:

- THE SILENCE ist vergangen.
- THE FIRST EXISTENCE ist spontan und unabhängig vom Spieler entstanden.
- THE FIRST ECHO ist als erste erkennbare Veränderung dieser Existenz aufgetreten.
- Der Spieler kann beobachten und – sobald geeignete Bedingungen bestehen – Einfluss nehmen.

THE FIRST EXISTENCE und THE FIRST ECHO werden in diesem Szenario weder nachträglich verursacht noch als Spielerbelohnung behandelt.

### 1.1 Was dieser Test leisten soll

- Die fachliche Trennung zwischen Echo, Frequenz, Resonanz, Energie, Prozess, Muster und Phänomen überprüfen.
- Die Entstehung einer Resonanz aus tatsächlich vorhandenen Eigenschaften nachvollziehbar machen.
- Einen Energiefluss mit klarer Quelle und Senke abbilden.
- Prüfen, wann ein Resonanzmuster noch kein Phänomen ist und wann eine eigenständige Manifestation entsteht.
- Simulationsrealität und Spielerwissen getrennt halten.
- Spielerhandlungen einfach halten und trotzdem sinnvolle Experimente ermöglichen.
- Fehlende Regeln und konzeptionelle Lücken sichtbar machen.

### 1.2 Was dieser Test ausdrücklich nicht festlegt

- Keine endgültigen Frequenz- oder Resonanzformeln.
- Keine festen Zahlenwerte oder universellen Schwellenwerte.
- Keine verpflichtende Reihenfolge für jedes Universum.
- Keine neue allgemeingültige Phänomenfamilie.
- Keine neue Ressource namens Resonanz.
- Keine automatische Energieerzeugung durch Resonanz.
- Keine Pflicht, dass jede Resonanz ein Phänomen hervorbringt.
- Keine finale UI- oder Animationsspezifikation.

Die Bezeichnungen in diesem Szenario sind verständliche Arbeitsnamen. Sie sind keine zusätzlichen kanonischen Klassen oder fest vorgegebenen Schöpfungsrezepte.

---

## 2. Ausgangslage

### 2.1 Bereits vorhandener Zustand

Der Spieler befindet sich in einer frühen Phase von The Awakening. Die erste Existenz und das erste Echo sind bereits vorhanden. Ihre ursprüngliche Natur ist noch nicht vollständig verstanden.

Das Universum besitzt eine kleine, lokal begrenzte Menge an Manifestationen. Für diesen Test wird angenommen:

- THE FIRST ECHO ist weiterhin vorhanden.
- Seine Veränderung zeigt über einen beobachtbaren Zeitraum ein wiederkehrendes Merkmal.
- Eine zweite Echo-Manifestation kann unter geeigneten Bedingungen entstehen.
- Die lokale Umgebung erlaubt eine Wechselwirkung zwischen beiden Manifestationen.
- Ein separater Energieprozess mit einem bereits vorhandenen, nachvollziehbar gebundenen Energiebestand ist als Testbedingung vorhanden. Dieser Bestand geht im Modell auf das energetische Potenzial des kosmischen Anfangszustands zurück und wurde durch einen späteren Prozess verfügbar beziehungsweise gebunden.

Die Testvoraussetzung isoliert den Energiefluss, ohne den Ursprung künstlich in den Testschritt zu verlagern. Der kosmische Ursprung des ersten energetischen Potenzials ist in ENERGY_FLOW_SYSTEM.md und THE_SILENCE.md festgelegt; die konkrete frühe Freisetzung und Bindung bleibt Detailarbeit.

### 2.2 Beteiligte Elemente

| Element | Rolle im Durchlauf |
|---|---|
| Echo A | Erste erkennbare Manifestation; Ausgangspunkt der Beobachtung |
| Echo B | Spätere Manifestation, die unter geeigneten Bedingungen hinzukommt |
| Frequenzprofil A und B | Beschreiben erkennbare wiederkehrende Eigenschaften beider Echos |
| Resonanzbeziehung | Wechselwirkung zwischen den frequenztragenden Echos |
| Resonanzmuster | Überdauernde, wiedererkennbare Struktur der Wechselwirkung |
| Energieprozess | Gibt einen bereits gebundenen Energiebestand nachvollziehbar frei |
| Energiesenke | Nimmt einen Teil der übertragenen Energie auf |
| Neue Manifestation | Mögliche eigenständige Phänomen-Instanz aus dem Zusammenspiel der Bedingungen |

Echo A und Echo B sind konkrete Manifestationen. Frequenzprofile sind ihre Eigenschaften. Resonanz ist eine Beziehung beziehungsweise ein Prozess. Energie ist ein Bestand oder Fluss. Das entstehende Phänomen ist eine eigenständige Manifestation. Diese Kategorien dürfen nicht ineinander aufgehen.

---

## 3. Durchlauf – Schritt für Schritt

## Schritt 1 – Das erste Echo wird beobachtet

**Simulationszustand**

THE FIRST ECHO ist bereits vorhanden. Seine Natur ist nicht vollständig klassifiziert. Es zeigt eine erkennbare Veränderung, die sich über die Zeit beobachten lässt.

Zu diesem Zeitpunkt muss noch kein vollständiges Frequenzprofil existieren. Erst wenn die Veränderung ausreichend unterscheidbare und wiederkehrende Merkmale besitzt, kann das System ein entsprechendes Profil beschreiben.

**Spielerhandlung**

Der Spieler richtet seine Aufmerksamkeit auf das Echo und beobachtet es. Er kann die Beobachtung vertiefen oder zunächst einfach abwarten.

**Rückmeldung**

- Eine Veränderung wird sichtbar oder anderweitig wahrnehmbar.
- Bei längerer Beobachtung kann eine Wiederholung oder ein Muster erkennbar werden.
- Die Oberfläche erklärt nur, was tatsächlich beobachtet wurde.
- Das Spiel behauptet nicht voreilig, dass es sich um Schall, Licht, Energie oder Materie handelt.

**Erkenntnisstand**

- Beobachtet: Eine Manifestation ist vorhanden.
- Erkannt: Eine wiederkehrende Veränderung kann identifiziert werden.
- Analysiert: Ein erstes Frequenzprofil kann entstehen, sofern die Beobachtung dafür ausreicht.

**Systemverantwortung**

- Echo-Grundlagen: Identität und Manifestation.
- Resonanzsystem: Beschreibung eines möglichen Frequenzprofils.
- Erkenntnissystem: Fortschritt des Spielerwissens.

**Prüffrage:** Kann ein Echo existieren und beobachtbar sein, ohne bereits alle später relevanten Eigenschaften besitzen zu müssen?

Erwartetes Ergebnis: Ja. Die Existenz des Echos ist nicht von einer vollständigen Klassifikation abhängig.

---

## Schritt 2 – Eine zweite Manifestation kommt hinzu

**Simulationszustand**

Unter geeigneten Bedingungen entsteht eine weitere Echo-Manifestation. Sie muss nicht identisch mit Echo A sein. Ihre Eigenschaften können ähnlich, teilweise kompatibel oder deutlich unterschiedlich ausfallen.

Die zweite Manifestation ist keine rückwirkende Veränderung des Ursprungs. Sie entsteht aus einem späteren Prozess innerhalb des bereits bestehenden Universums.

**Spielerhandlung**

Der Spieler kann Bedingungen beeinflussen, die eine weitere Manifestation begünstigen. Er wählt jedoch kein fertiges Ergebnis aus und garantiert nicht, dass eine bestimmte Echo-Ausprägung entsteht.

Alternativ kann die zweite Manifestation autonom entstehen, ohne dass der Spieler sie gezielt vorbereitet hat.

**Rückmeldung**

Das Spiel macht die neue Manifestation wahrnehmbar und zeigt ihre Beziehung zu bekannten Elementen erst dann, wenn diese tatsächlich beobachtet oder untersucht wurde.

**Erkenntnisstand**

- Echo B wird zunächst als neue Erscheinung beobachtet.
- Durch Untersuchung können Unterschiede und Gemeinsamkeiten zu Echo A erkannt werden.
- Ein eigenes Frequenzprofil wird nur dann beschrieben, wenn die Eigenschaften dies zulassen.

**Systemverantwortung**

- Simulations- und Prozessmodell: Entstehungsbedingungen.
- Echo-Grundlagen: Identität und Eigenschaften der neuen Manifestation.
- Erkenntnissystem: Vergleich und Einordnung.

**Prüffrage:** Kann eine neue Manifestation entstehen, ohne dass das Spiel dafür eine feste Kombination oder ein Rezept voraussetzt?

Erwartetes Ergebnis: Ja. Das Ergebnis folgt aus den vorhandenen Bedingungen und Regeln.

---

## Schritt 3 – Eine Resonanzbeziehung entsteht

**Simulationszustand**

Echo A und Echo B besitzen nun ausreichend beschreibbare Frequenzprofile. Ihre Eigenschaften, zeitliche Abstimmung und räumliche Beziehung ermöglichen eine Wechselwirkung.

Das Resonanzsystem betrachtet nicht nur die Nähe einzelner Frequenzwerte. Relevant können unter anderem sein:

- Verhältnis und Überlagerung der Frequenzprofile.
- Amplitude und Phase.
- Stabilität und Modulation.
- Räumliche Nähe und Ausrichtung.
- Vorhandene Felder und andere Umgebungsbedingungen.

Die Resonanz entsteht nur, wenn die Gesamtkonfiguration eine relevante Wechselwirkung ermöglicht.

**Spielerhandlung**

Der Spieler kann die Beziehung beobachten und untersuchen. Wenn geeignete Werkzeuge bereits verfügbar sind, kann er beispielsweise die räumliche Anordnung oder bestimmte beeinflussbare Bedingungen verändern.

Er muss keine Frequenzwerte manuell berechnen oder dauerhaft feinjustieren.

**Mögliche Ergebnisse**

- Keine relevante Resonanz.
- Eine kurze Resonanzwirkung.
- Abschwächung oder Verstärkung einzelner Eigenschaften.
- Eine vorübergehende Stabilisierung oder Destabilisierung.
- Eine Veränderung der Frequenzprofile.

Nicht jede Resonanz ist positiv und nicht jede führt zu einer neuen Manifestation.

**Erkenntnisstand**

Der Spieler kann zunächst nur eine auffällige Wechselwirkung beobachten. Erst eine passende Untersuchung erlaubt eine belastbarere Aussage über die beteiligten Eigenschaften und ihre Beziehung.

**Systemverantwortung**

- Resonanzsystem: Beziehung, Resonanzzustand und Resonanzwirkung.
- Simulationsarchitektur: zeitliche und räumliche Auswertung.
- Erkenntnissystem: sichtbare und bekannte Zusammenhänge.

**Prüffrage:** Kann Resonanz als eigenständige Wechselwirkung auftreten, ohne automatisch als Ressource oder Phänomen klassifiziert zu werden?

Erwartetes Ergebnis: Ja.

---

## Schritt 4 – Aus einem Ereignis wird ein Resonanzmuster

**Simulationszustand**

Die Resonanz tritt unter vergleichbaren Bedingungen wiederholt auf oder bleibt über einen relevanten Zeitraum bestehen. Ihre Wechselwirkung wird dadurch als zusammenhängende Struktur erkennbar.

Ein wiederkehrendes Resonanzmuster besitzt beispielsweise:

- Erkennbare beteiligte Elemente.
- Eine wiederkehrende Wechselwirkungsstruktur.
- Eigene Stabilitätsbedingungen.
- Wiederholbare Wirkungen.
- Einen zeitlichen Verlauf.

Das Muster ist weiterhin nicht automatisch ein eigenständiges Phänomen.

**Spielerhandlung**

Der Spieler kann die Entwicklung beobachten und vergleichen. Er kann prüfen, ob das Muster bei veränderten Bedingungen bestehen bleibt, sich abschwächt oder eine andere Form annimmt.

**Rückmeldung**

Die Oberfläche zeigt eine erkennbare Beziehung zwischen Echo A und Echo B. Eine verständliche Beschreibung reicht aus, etwa:

> Die beiden Manifestationen beeinflussen sich wiederholt. Ihre Wechselwirkung bleibt unter den aktuellen Bedingungen bestehen.

Ein technisches Diagramm oder eine Detailanalyse darf ergänzend angeboten werden, ist aber keine Voraussetzung für das Verständnis.

**Systemverantwortung**

- Resonanzsystem: Übergang vom Resonanzereignis zum wiederkehrenden beziehungsweise dauerhaften Muster.
- Phänomensystem: Abgrenzung zwischen Muster und eigenständiger Manifestation.

**Prüffrage:** Kann ein stabiles Resonanzmuster bestehen, ohne dass daraus ein neues Phänomen entsteht?

Erwartetes Ergebnis: Ja. Ein Muster bleibt zunächst eine Struktur von Wechselwirkungen.

---

## Schritt 5 – Ein Energiefluss wird ermöglicht

**Wichtige Trennung:** Die Resonanz kann einen Energiefluss ermöglichen, beeinflussen oder stabilisieren. Sie erzeugt aber nicht automatisch neue Energie.

**Simulationszustand**

Für diesen Test existiert bereits ein separater Energieprozess mit einem nachvollziehbar gebundenen Energiebestand. Unter den aktuellen Bedingungen kann dieser Prozess einen Teil des Bestands freisetzen.

Die Resonanzbeziehung beeinflusst die Übertragung zwischen Quelle und Senke. Ein Energiefluss entsteht nur, wenn die dafür erforderlichen Bedingungen erfüllt sind.

Jeder Energiefluss besitzt mindestens:

- Eine identifizierbare Quelle.
- Eine identifizierbare Senke beziehungsweise ein Ziel.
- Eine Richtung.
- Eine Intensität pro Zeiteinheit.
- Einen Zustand.
- Eine nachvollziehbare Wirkung.

**Spielerhandlung**

Der Spieler beobachtet, dass die Resonanz nicht nur die beteiligten Echos verändert, sondern auch eine Energieübertragung begleitet oder ermöglicht.

Er kann die Quelle, den Weg und die Wirkung untersuchen. Eine direkte Manipulation ist nur möglich, wenn passende Spielerfähigkeiten bereits verfügbar sind.

**Simulationsbilanz**

- Der gebundene Bestand der Quelle nimmt um die freigesetzte Menge ab.
- Die übertragene Energie wird als Energie in Übertragung geführt.
- Die Senke nimmt die tatsächlich angekommene Menge auf.
- Verluste oder Umwandlungen dürfen nur auftreten, wenn dafür eine definierte Regel existiert.
- Resonanzverstärkung darf nicht als zusätzlicher Energiegewinn verbucht werden.

**Systemverantwortung**

- Energiesystem: Bestand, Freisetzung, Quelle, Senke, Übertragung und Bilanz.
- Resonanzsystem: Einfluss der Wechselwirkung auf die Übertragungsbedingungen.
- Phänomensystem: Zustand und Wirkung beteiligter Manifestationen.

**Prüffrage:** Kann die Resonanz die Übertragung verändern, ohne selbst als unbegrenzte Energiequelle zu fungieren?

Erwartetes Ergebnis: Ja. Die Energie stammt aus dem bereits vorhandenen Bestand beziehungsweise einem ausdrücklich definierten Umwandlungsprozess.

---

## Schritt 6 – Eine neue Manifestation bildet sich

**Simulationszustand**

Das Resonanzmuster, der Energiefluss und die lokalen Bedingungen wirken über einen relevanten Zeitraum zusammen. Dadurch verändert sich die Umgebung der beteiligten Echos.

Eine neue Struktur beginnt sich abzuzeichnen. Sie kann zunächst instabil oder nur vorübergehend sichtbar sein.

Für diesen Beispieldurchlauf entwickelt sich daraus eine eigenständige Manifestation. Der Arbeitsname lautet **Resonanzgebilde**.

Dieser Name bezeichnet ausschließlich das Ergebnis dieses Beispiels. Er ist keine vorab festgelegte Phänomenklasse und kein Rezept für zukünftige Universen.

**Mögliche Entstehungsmerkmale**

- Eine eigene, räumlich erkennbare Manifestation.
- Ein individuelles Eigenschaftsprofil.
- Eine nachvollziehbare Herkunft aus dem lokalen Wechselwirkungsgefüge.
- Ein eigener Zustand und zeitlicher Verlauf.
- Eine Wirkung auf die beteiligten Echos oder die Umgebung.
- Eine gewisse Beständigkeit, die nicht ausschließlich von einer einzelnen Spieleraktion abhängt.

**Wichtige Abgrenzung**

Das Resonanzgebilde wird nur dann als eigenständiges Phänomen geführt, wenn es eine hinreichend eigenständige Identität und Manifestation besitzt.

Bleibt es lediglich eine wiederkehrende Wechselwirkung ohne eigenständige Identität, ist es weiterhin ein Resonanzmuster. Die bloße Sichtbarkeit oder Dauer einer Erscheinung reicht nicht automatisch für eine neue Phänomen-Instanz.

**Systemverantwortung**

- Resonanzsystem: liefert das bestehende Muster und dessen Wechselwirkungen.
- Energiesystem: stellt den nachvollziehbaren Energiefluss bereit.
- Prozessmodell: führt die lokale Veränderung aus.
- Phänomensystem: entscheidet anhand der definierten Identitäts- und Manifestationsmerkmale, ob eine eigenständige Phänomen-Instanz entstanden ist.

**Prüffrage:** Kann das Ergebnis aus dem Zusammenspiel der Systeme hervorgehen, ohne dass eine feste Rezeptliste die konkrete Erscheinung vorgibt?

Erwartetes Ergebnis: Ja. Die Regeln definieren mögliche Bedingungen; die konkrete Ausprägung ergibt sich aus dem tatsächlichen Verlauf.

---

## Schritt 7 – Das neue Phänomen entwickelt Eigenständigkeit

**Simulationszustand**

Das Resonanzgebilde besitzt nun eine eigene Identität. Es kann auf Veränderungen seiner Umgebung reagieren und selbst weitere Wechselwirkungen beeinflussen.

Es muss nicht dauerhaft Energie aufnehmen und nicht permanent aktiv sein. Es kann seinen Zustand verändern, ruhen oder sich unter veränderten Bedingungen weiterentwickeln.

Seine Existenz ist nicht automatisch an die fortgesetzte Anwesenheit des Spielers gebunden.

**Spielerhandlung**

Der Spieler kann:

- Das neue Phänomen untersuchen.
- Seine Eigenschaften und Herkunft nachvollziehen.
- Seine Beziehungen zu Echo A und Echo B beobachten.
- Die Entwicklung weiterverfolgen.
- Unter geeigneten Bedingungen Einfluss nehmen.
- Es bewusst unangetastet lassen.

**Rückmeldung**

Der Spieler erhält zunächst eine verständliche Beschreibung der neuen Erscheinung. Weitere Eigenschaften werden erst durch Beobachtung und Untersuchung bekannt.

Beispiel:

> Aus der wiederkehrenden Wechselwirkung ist eine eigenständige Manifestation hervorgegangen. Sie besitzt inzwischen ein eigenes Verhalten und beeinflusst ihre Umgebung.

**Erkenntnisstand**

- Beobachtet: Eine neue Erscheinung ist vorhanden.
- Erkannt: Sie besitzt eine eigene Identität.
- Analysiert: Eigenschaften, Zustände und Beziehungen werden untersucht.
- Abgeleitet: Der Spieler erkennt mögliche Zusammenhänge mit dem zuvor beobachteten Resonanzmuster.
- Hypothese: Noch ungeklärte Ursachen oder Wirkungen bleiben als Vermutung gekennzeichnet.

**Prüffrage:** Kann das Universum nach der Entstehung eigenständig weiterarbeiten, ohne dass der Spieler permanent Prozesse verwalten muss?

Erwartetes Ergebnis: Ja.

---

## 4. Gesamter Ablauf im Überblick

```mermaid
flowchart TD
    A["THE FIRST EXISTENCE ist vorhanden"]
    B["THE FIRST ECHO wird wahrnehmbar"]
    C["Wiederkehrende Eigenschaften werden beobachtet"]
    D["Frequenzprofil wird beschreibbar"]
    E["Eine weitere Echo-Manifestation entsteht"]
    F["Zwei Profile ermöglichen eine Resonanzbeziehung"]
    G["Resonanzereignis"]
    H["Wiederkehrendes / dauerhaftes Resonanzmuster"]
    I["Vorhandener Energieprozess gibt gebundene Energie frei"]
    J["Resonanz beeinflusst den Energiefluss"]
    K["Lokale Bedingungen verändern sich"]
    L["Neue Manifestation beginnt"]
    M{"Eigenständige Identität und Wirkung?"}
    N["Resonanzmuster bleibt bestehen"]
    O["Eigenständiges Phänomen manifestiert sich"]
    P["Autonome Entwicklung und neue Wechselwirkungen"]

    A --> B --> C --> D
    D --> E
    D --> F
    E --> F
    F --> G --> H
    H --> I --> J --> K --> L --> M
    M -->|Nein| N
    M -->|Ja| O --> P
    N --> H
```

Das Diagramm stellt einen möglichen Entwicklungsweg dar. Es ist keine Pflichtkette. Insbesondere können Resonanzmuster ohne Energiefluss bestehen, Energieflüsse ohne neue Phänomene auftreten und Phänomene über andere Wechselwirkungen entstehen.

---

## 5. Alternative Verläufe und Abbruchbedingungen

Ein glaubwürdiges System muss auch dann konsistent bleiben, wenn die erwartete Entwicklung nicht eintritt.

### 5.1 Keine Resonanz

Die Frequenzprofile oder Umgebungsbedingungen ermöglichen keine relevante Wechselwirkung.

**Ergebnis:** Die Echos bleiben eigenständige Manifestationen. Es entsteht keine Resonanzbeziehung.

### 5.2 Flüchtiges Resonanzereignis

Eine Wechselwirkung tritt kurz auf, kann sich aber nicht wiederholen oder stabilisieren.

**Ergebnis:** Ein Resonanzereignis wird registriert. Es entsteht kein dauerhaftes Muster.

### 5.3 Resonanzmuster ohne Energiefluss

Die Resonanz bleibt bestehen, aber es gibt keine geeignete Energiequelle, keine Senke oder keine nutzbare Übertragungsbedingung.

**Ergebnis:** Das Resonanzmuster existiert weiter. Es wird keine Energieübertragung erfunden.

### 5.4 Energiefluss ohne neue Phänomenentstehung

Ein vorhandener Energiefluss verändert Zustände oder Eigenschaften, erreicht aber keine Bedingungen für eine eigenständige neue Manifestation.

**Ergebnis:** Die Veränderung bleibt eine Wirkung innerhalb bestehender Systeme.

### 5.5 Instabile Manifestation

Eine neue Erscheinung beginnt, kann aber keine eigenständige Identität oder Beständigkeit ausbilden.

**Ergebnis:** Sie bleibt vorübergehend, verändert sich oder löst sich über nachvollziehbare Prozesse auf. Sie wird nicht künstlich als dauerhaftes Phänomen klassifiziert.

### 5.6 Spieler greift nicht ein

Der Spieler beobachtet nur oder verlässt den Fokusbereich.

**Ergebnis:** Bereits autonome Prozesse laufen nach ihren Bedingungen weiter. Nicht jede Entwicklung benötigt eine Spieleraktion.

---

## 6. Was der Spieler verstehen muss – und was nicht

Die interne Simulation kann mehrere Profile, Zustände und Wechselwirkungen gleichzeitig berechnen. Die normale Spielerfahrung darf diese Komplexität nicht als Pflichtwissen voraussetzen.

Der Spieler muss verstehen können:

- Zwei Manifestationen beeinflussen sich.
- Die Wechselwirkung wiederholt sich oder bleibt bestehen.
- Eine Energiequelle gibt Energie ab und etwas anderes nimmt sie auf.
- Die Bedingungen verändern sich.
- Eine neue Erscheinung ist entstanden und besitzt eigenes Verhalten.

Der Spieler muss nicht verstehen:

- Die vollständige mathematische Resonanzberechnung.
- Jede interne Profilkomponente.
- Jede Energiezustandsänderung.
- Die vollständige Kausalgraph-Struktur.
- Alle Simulationsparameter und Schwellenwerte.

Detailinformationen können in Untersuchungen und optionalen Analyseansichten verfügbar sein. Sie dürfen die grundlegende Spielhandlung nicht blockieren.

### 6.1 UI- und Interaktionsprinzip

Die Welt bleibt der primäre Interaktionsraum. Der Spieler fokussiert eine Manifestation, beobachtet Veränderungen und erhält kontextbezogene Möglichkeiten.

Die Oberfläche zeigt:

- Was sich sichtbar verändert hat.
- Welche Beziehung bereits bekannt ist.
- Welche Untersuchung sinnvoll sein könnte.
- Ob ein Vorgang aktiv, stabil, instabil oder beendet ist.
- Welche Erkenntnisse bestätigt und welche noch Hypothesen sind.

Die Oberfläche zeigt nicht automatisch sämtliche internen Werte. Die verbindliche UI-Referenz und die sieben Activity-Bereiche bleiben unangetastet.

---

## 7. Systemverantwortlichkeiten im Durchlauf

| System | Verantwortet | Verantwortet ausdrücklich nicht |
|---|---|---|
| Echo-Grundlagen | Identität und Manifestation von Echos | Resonanzberechnung oder Energiehaushalt |
| Frequenz-/Resonanzsystem | Frequenzprofile, Beziehungen, Resonanzereignisse und Muster | Erzeugung beliebiger Energie |
| Energiesystem | Energiequellen, Bestände, Flüsse, Senken und Bilanz | Resonanzkompatibilität |
| Prozessmodell | Zeitliche Ausführung konkreter Veränderungen | Spielerwissen oder UI-Darstellung |
| Phänomensystem | Identität, Manifestation, Zustand und Lebenszyklus eigenständiger Phänomene | Allgemeine Resonanz- und Energieberechnung |
| Erkenntnis- und Wissenssystem | Wahrnehmung, Untersuchung und Spielerwissen | Tatsächliche Simulationszustände |
| Spielerinteraktion | Auswahl, Fokus, Untersuchung und erlaubte Eingriffe | Willkürliche Veränderung der Simulationsregeln |
| Simulationsarchitektur | Zusammenspiel und Konsistenz der Systeme | Fachliche Sonderregeln einzelner Systeme |

Ein System darf Informationen anderer Systeme verwenden, aber nicht deren fachliche Verantwortung übernehmen.

---

## 8. Akzeptanzkriterien für diesen Simulationsdurchlauf

Der Durchlauf gilt konzeptionell als konsistent, wenn alle folgenden Aussagen zutreffen:

- THE FIRST EXISTENCE und THE FIRST ECHO entstehen unabhängig vom Spieler.
- Ein Echo kann existieren, bevor sein Frequenzprofil vollständig beschreibbar ist.
- Eine zweite Manifestation kann aus geeigneten Bedingungen hervorgehen, ohne ein festes Rezept zu benötigen.
- Resonanz setzt ausreichend beschreibbare frequenztragende Elemente und relevante Wechselwirkungsbedingungen voraus.
- Resonanzereignis, Resonanzmuster und eigenständiges Phänomen bleiben unterscheidbar.
- Ein Resonanzmuster wird nicht allein wegen seiner Dauer zum Phänomen.
- Der erste energetische Bestand geht auf den kosmischen Anfangszustand zurück; spätere Energieflüsse besitzen nachvollziehbare Quellen und Senken.
- Resonanz erzeugt nicht automatisch neue Energie.
- Gebundene, freigesetzte, übertragene und aufgenommene Energie bleiben bilanzierbar.
- Eine neue Manifestation entsteht nur aus nachvollziehbaren Bedingungen und Prozessen.
- Nicht jede Resonanz und nicht jeder Energiefluss muss ein neues Phänomen erzeugen.
- Simulationsrealität und Spielerwissen bleiben getrennt.
- Der Spieler kann die Entwicklung beobachten und beeinflussen, muss sie aber nicht permanent steuern.
- Die Oberfläche vermittelt die wesentlichen Zusammenhänge ohne wissenschaftliche Vorkenntnisse.
- Alternative Verläufe bleiben gültig und führen nicht zu willkürlichen Bestrafungen.

---

## 9. Geklärte Grundsatzfragen und verbleibende Detailarbeit

Der Durchlauf hat fünf Grundsatzfragen sichtbar gemacht. Sie sind nun durch die zuständigen Fachkonzepte beantwortet. Offen bleiben nur konkrete Parameter, Balancing-Werte, Algorithmen und technische Datenstrukturen.

### 9.1 Ursprung der ersten verfügbaren Energie – geklärt

Die erste Energie gehört zum kosmischen Anfangszustand. THE FIRST DISTURBANCE begründet den ersten energetischen Zustand des entstehenden Universums. Das ist eine kosmologische Anfangsbedingung und keine gewöhnliche Energieproduktion innerhalb eines bereits laufenden Universums.

Ab Beginn der regulären Simulation gelten die normalen Bilanzregeln: Jede weitere Energieänderung benötigt eine identifizierbare Quelle, einen vorhandenen Bestand oder eine definierte Umwandlung. THE FIRST EXISTENCE ist nicht mit Energie gleichzusetzen; THE FIRST ECHO erzeugt nicht automatisch Energie.

Maßgebliche Quelle: ENERGY_FLOW_SYSTEM.md, Abschnitt 6.5.

### 9.2 Entstehung späterer Echo-Manifestationen – geklärt

Weitere Echos entstehen, wenn ein Prozess aus einer bestehenden Existenz oder Manifestation eine neue, unterscheidbare Veränderung hervorbringt. Das kann durch Zustandsänderung, Wechselwirkung, Energie- oder Materieprozesse, Resonanz oder autonome kosmische Vorgänge geschehen. Eine Resonanz ist keine Pflichtvoraussetzung.

Jede neue Echo-Manifestation besitzt eine eigene Identität und Herkunft. Eine bloße Zustandsänderung derselben Manifestation erzeugt dagegen kein neues Echo.

Maßgebliche Quelle: FIRST_ECHO.md, Abschnitt 6.1.

### 9.3 Mindestmerkmale eines eigenständigen Phänomens – geklärt

Eine Erscheinung wird als Phänomen-Instanz geführt, wenn sie eine unterscheidbare Manifestation, eine eigene Identität, mindestens eine eigenständige Wirkung und zeitliche Kontinuität besitzt. Kontinuität kann auch durch eigenständige Entwicklung oder Selbsterneuerung entstehen; eine lange Lebensdauer ist keine Pflicht. Dauer oder visuelle Auffälligkeit allein reichen nicht aus.

Grenzfälle bleiben zunächst als unklassifizierte Manifestation, Prozess oder Muster bestehen.

Maßgebliche Quelle: PHENOMENON_SYSTEM.md, Abschnitt 3.1.

### 9.4 Energiefluss und Resonanzwirkung – geklärt

Resonanz kann einen Energiefluss ermöglichen, blockieren, stabilisieren, abschwächen, umlenken oder seine Kapazität beeinflussen. Sie kann außerdem einen Freisetzungs- oder Umwandlungsprozess auslösen, sofern dafür ein vorhandener Bestand und eine definierte Regel existieren.

Resonanz ist jedoch keine eigenständige Energiequelle. Das Energiesystem verbucht jede tatsächliche Energieänderung und hält die Bilanz konsistent.

Maßgebliche Quelle: RESONANCE_SYSTEM.md, Abschnitt 5.6.1, sowie ENERGY_FLOW_SYSTEM.md.

### 9.5 Zeitliche Stabilität und Autonomie – geklärt

Stabilität bedeutet, dass eine Struktur oder ein Phänomen seine identitätsprägenden Merkmale unter bestimmten Bedingungen bewahrt. Stabilität ist kein Stillstand und keine Garantie ewiger Existenz. Ein Muster kann stabil sein, ohne ein Phänomen zu werden.

Ein Prozess ist autonom, wenn er nach seinem Start anhand eigener Zustände, Eigenschaften und Umgebungsbedingungen ohne fortlaufende Spieleranweisung weiterläuft. Autonomie ist begrenzt und regelgebunden. Sie kann ruhen, sich verändern oder enden, wenn ihre Voraussetzungen entfallen. Der Spieler muss solche Prozesse nicht permanent beaufsichtigen.

Maßgebliche Quellen: RESONANCE_SYSTEM.md, Abschnitt 8, PHENOMENON_SYSTEM.md, Abschnitt 8, und SIMULATION_ARCHITECTURE.md.

### 9.6 Verbleibende Detailarbeit

- Konkrete Regeln und Daten für die frühe Bereitstellung des Anfangspotenzials.
- Welche frühen Phänomene oder Prozesse das vorhandene Potenzial zuerst nutzbar machen.
- Numerische beziehungsweise qualitative Gewichtung von Resonanz und Übertragungskapazität.
- Technische Erkennung von Eigenstruktur, Identität und Kontinuität einer Manifestation.
- Simulationsintervalle, Ereignisprotokollierung und Performance-Grenzen.

Diese Punkte sind keine offenen Grundsatzentscheidungen. Sie gehören in die spätere Balancing-, Detail- und Implementierungsphase.

---

## 10. Ergebnis und nächste Schritte

Der Simulationsdurchlauf bestätigt das grundlegende Zusammenspiel der Konzepte auf konzeptioneller Ebene:

1. Ein Echo kann wahrnehmbar sein, bevor alle seine Eigenschaften bekannt sind.
2. Frequenzprofile ermöglichen Resonanzbeziehungen, ohne mit ihnen identisch zu sein.
3. Resonanz kann Muster und weitere Prozesse hervorbringen.
4. Energieflüsse benötigen eine eigene, nachvollziehbare Quelle und Senke.
5. Ein Resonanzmuster ist nicht automatisch ein Phänomen.
6. Ein neues Phänomen entsteht erst, wenn eine eigenständige Manifestation mit eigener Identität und Wirkung vorliegt.
7. Der Spieler entdeckt die Zusammenhänge schrittweise und muss die Simulation nicht permanent verwalten.

**Bewertung:** Das übergeordnete Systemmodell ist für diesen Ablauf grundsätzlich tragfähig. Der Durchlauf ist jedoch noch kein Beweis für eine vollständig geschlossene Simulation. Insbesondere der Ursprung der ersten verfügbaren Energie und die konkreten Bedingungen späterer Echo-Manifestationen müssen weiter ausgearbeitet werden.

### Empfohlene Reihenfolge der nächsten Arbeit

1. Die beschlossenen Grundregeln in einem vereinfachten, datengetriebenen Simulationsmodell zusammenführen.
2. Beispielzustände und alternative Verläufe als reproduzierbare Testfälle definieren.
3. Qualitative Regeln anschließend mit vorsichtigen Parametern und Balancing-Werten konkretisieren.
4. Prüfen, ob die Spieleroberfläche die Ergebnisse weiterhin ohne wissenschaftliche Vorkenntnisse verständlich vermittelt.

> **Das Ziel ist nicht, eine festgelegte Kette abzuspielen. Das Ziel ist, Regeln zu schaffen, aus denen viele unterschiedliche, aber nachvollziehbare Entwicklungen entstehen können.**

---

*Ende des konzeptionellen Simulationsdurchlaufs.*
