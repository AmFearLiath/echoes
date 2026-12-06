# ECHOES – Das Ressourcensystem

**Dokument:** Fachkonzept für Ressourcen, Bestände, Flüsse, Verfügbarkeit und Umwandlungen  
**Version:** 0.1  
**Status:** Arbeitsentwurf – konzeptionelle Grundregeln festgelegt; konkrete Ressourcenkataloge, Zahlenwerte und technische Umsetzung offen  
**Zuordnung:** Game Design / Simulationssysteme  
**Grundlagen:** `FOUNDATION.md`, `SYSTEM_MODEL.md`, `RESONANCE_SYSTEM.md`, `PHENOMENON_SYSTEM.md`  
**Zweck:** Dieses Dokument definiert, was in ECHOES als Ressource gilt, wie Ressourcen entstehen und wirken, wie sie sich von Eigenschaften und Energieflüssen unterscheiden und welche Rolle sie im Spielerlebnis einnehmen.

---

## 1. Leitidee

Ressourcen in ECHOES sind keine bloße Liste von Rohstoffen, die der Spieler sammeln muss, um immer größere Produktionsketten aufzubauen.

Sie sind nutzbare Bestände oder Größen, die innerhalb eines Universums aus seinen Bedingungen, Eigenschaften, Prozessen und Wechselwirkungen hervorgehen. Manche Ressourcen werden vom Spieler gezielt gesammelt oder eingesetzt. Andere wirken unmittelbar in der Simulation und werden niemals zu einem Inventargegenstand.

Das Universum ist die primäre Quelle und der eigentliche Träger seiner Ressourcen. Das Spielerinventar ist lediglich eine mögliche, nachgelagerte Form der Nutzung.

> **Ressourcen entstehen aus dem Universum. Sie sind nicht dafür da, das Universum in eine Fabrik zu verwandeln.**

Das Ressourcensystem muss die autonome Entwicklung des Universums unterstützen. Es darf sie nicht durch starre Produktionsrezepte, permanente Sammelpflichten oder künstliche Verwaltungslast ersetzen.

### 1.1 Designziele

- Ressourcen entstehen aus nachvollziehbaren natürlichen oder emergenten Prozessen.
- Ressourcen können lokal, regional, an Phänomene gebunden oder über größere Bereiche verteilt sein.
- Bestände, Flüsse und Verfügbarkeit bleiben unterscheidbar.
- Nicht jede nutzbare Größe muss gesammelt oder transportiert werden.
- Eigenschaften und Messwerte werden nicht automatisch zu Ressourcentypen.
- Energie, Resonanz und Materie behalten ihre jeweils eigene konzeptionelle Bedeutung.
- Seltene Katalysatoren und Phänomen-Essenzen bleiben außergewöhnlich.
- Der Spieler beeinflusst Ressourcenprozesse, ohne jede Einzelbewegung verwalten zu müssen.
- Ressourcenvielfalt entsteht durch relevante Unterschiede, nicht durch eine endlose Liste nahezu identischer Varianten.

### 1.2 Abgrenzung

Das Dokument beschreibt die fachlichen und spielmechanischen Regeln. Es legt noch keine endgültigen Formeln, Datenbankstrukturen, Simulationsfrequenzen, Inventargrößen oder Balancingwerte fest.

---

## 2. Was ist eine Ressource?

Eine Ressource ist ein Bestand oder eine übertragbare beziehungsweise nutzbare Größe, die innerhalb eines definierten Prozesses einen konkreten Zweck erfüllen kann.

Eine Größe gilt nicht allein deshalb als Ressource, weil sie messbar, sichtbar, selten oder interessant ist.

Für eine eigenständige Ressourcenidentität müssen folgende Fragen sinnvoll beantwortet werden können:

1. **Was ist vorhanden?** – Eine klar abgrenzbare Menge, Konzentration oder nutzbare Ausprägung.
2. **Wo und in welchem Zustand ist sie vorhanden?** – Ein Bestand mit relevanter räumlicher oder struktureller Zuordnung.
3. **Wie entsteht oder verändert sie sich?** – Ein nachvollziehbarer Prozess.
4. **Wodurch ist sie nutzbar?** – Mindestens eine konkrete Wirkung, Funktion oder Anwendung.
5. **Was unterscheidet sie von anderen Ressourcen?** – Ein relevanter Unterschied in Verhalten, Verwendung oder Wechselwirkung.

Eine Ressource kann auch dann eine Ressource sein, wenn der Spieler sie nicht direkt besitzt. Ein lokaler Energieüberschuss, eine materielle Konzentration oder ein an ein Phänomen gebundener Katalysator kann Prozesse ermöglichen, ohne jemals ins Inventar zu gelangen.

### 2.1 Ressourcenidentität und Ausprägung

Das System unterscheidet zwischen:

- **Ressourcentyp:** Allgemeine Definition einer Ressource.
- **Ressourcenausprägung:** Konkrete Variante mit bestimmten Eigenschaften oder einer bestimmten Qualität.
- **Ressourcenbestand:** Tatsächlich vorhandene Menge oder Konzentration.
- **Ressourceninstanz:** Ein individuell identifizierbares Vorkommen, sofern seine Herkunft oder Identität relevant ist.

Nicht jede Ressource benötigt individuelle Instanzen. Große, homogene Bestände können aggregiert dargestellt werden. Individuelle Identitäten sind dort sinnvoll, wo Herkunft, Geschichte, besondere Eigenschaften oder Konsequenzen eine Rolle spielen.

---

## 3. Abgrenzung zu anderen Systemelementen

Die wichtigste Regel des Ressourcensystems ist die saubere Trennung unterschiedlicher Kategorien.

| Kategorie | Bedeutung | Beispiel |
|---|---|---|
| Grundlage | Fundamentales Element der Existenz | Echo, Energie, Materie |
| Eigenschaft | Beschreibt ein Element oder sein Verhalten | Frequenz, Stabilität, Dichte |
| Messwert | Quantifiziert einen Zustand oder Verlauf | Temperatur, Intensität, Konzentration |
| Prozess | Verändert Elemente oder Zustände | Verdichtung, Übertragung, Zerfall |
| Fluss | Beschreibt eine Veränderung pro Zeit | Energiezufuhr, Materietransport |
| Ressource | Nutzbarer Bestand oder nutzbare Größe | Ein abtrennbarer Materiebestand |
| Phänomen | Eigenständige Manifestation im Universum | Kristallformation, Resonanzwirbel |
| Erkenntnis | Wissen des Spielers über das Universum | Entdecktes Frequenzverhalten |

### 3.1 Eigenschaften sind keine Ressourcen

Frequenz, Amplitude, Phase, Dichte, Stabilität, Resonanzempfindlichkeit und ähnliche Werte beschreiben Eigenschaften.

Sie werden nicht gesammelt, nur weil sie numerisch dargestellt werden können.

Eine Eigenschaft kann jedoch die Qualität oder Nutzbarkeit einer Ressource bestimmen. Beispielsweise kann eine bestimmte Materieausprägung aufgrund ihrer Dichte oder Resonanzfähigkeit für einen Prozess geeignet sein.

### 3.2 Messwerte sind keine Ressourcen

Messwerte beschreiben den Zustand eines Systems. Sie können sich verändern, ohne dass dadurch ein Bestand entsteht.

Beispiele:

- Eine Temperatur ist zunächst ein Messwert.
- Eine lokale Resonanzintensität ist zunächst ein Messwert.
- Eine Wachstumsrate ist ein Messwert eines Prozesses.
- Eine Stabilitätsbewertung ist eine Zustandsbeschreibung.

Erst wenn ein messbarer Wert einen eigenständigen, nutzbaren Bestand oder eine übertragbare Größe repräsentiert, kann daraus eine Ressource werden.

### 3.3 Prozesse sind keine Ressourcen

Ein Prozess kann Ressourcen erzeugen, binden, umwandeln oder freisetzen. Der Prozess selbst ist aber kein Gegenstand, den der Spieler besitzen muss.

Eine aktive Resonanzbeziehung ist beispielsweise kein Resonanzvorrat. Ein Resonanzprodukt kann dagegen eine Ressource sein, sofern ein eigenständiger Bestand mit einer konkreten Nutzung entsteht.

### 3.4 Erkenntnisse sind Spielerwissen

Erkenntnisse gehören zum Fortschritt und Wissensstand des Spielers, nicht automatisch zum physischen Ressourcenbestand eines Universums.

Eine Entdeckung kann neue Interaktionen, Werkzeuge, Einflussmöglichkeiten oder Interpretationen freischalten. Sie muss dafür nicht als handelbarer oder verbrauchbarer Gegenstand modelliert werden.

---

## 4. Ressourcenklassen

Die folgenden Klassen ordnen Ressourcen nach ihrer Funktion und Herkunft. Sie bilden keine Produktionsstufen und keine verpflichtende Hierarchie.

### 4.1 Fundamentale Ressourcen

Fundamentale Ressourcen sind nutzbare Bestände, die unmittelbar mit den Grundlagen der Existenz verbunden sind.

Mögliche Kandidaten:

- **Echo:** Ein Echo als fundamentales Element ist nicht automatisch ein verbrauchbarer Bestand. Nur eine ausdrücklich abgrenzbare, nutzbare Echo-Ausprägung darf als Ressource behandelt werden.
- **Energie:** Ein nutzbarer Energie-Bestand oder eine verfügbare Energieform kann eine Ressource sein. Energie als allgemeines Potenzial oder als laufender Fluss ist nicht automatisch ein Inventargegenstand.
- **Materie:** Materie kann als Bestand, Konzentration oder abtrennbare Ausprägung auftreten. Nicht jede Materieform ist sammelbar oder muss es sein.
- **Bewusstsein:** Bewusstsein ist zunächst eine Organisations- und Entwicklungsform. Ein bewusstes Wesen oder Phänomen ist keine Ressource. Eine mögliche gewinnbare oder übertragbare Bewusstseinsausprägung müsste separat definiert werden und darf nicht aus der bloßen Existenz von Bewusstsein abgeleitet werden.

Die Grundlagen bleiben eigenständige Konzepte. Ihre mögliche Nutzung als Ressource ändert nicht rückwirkend ihre fundamentale Bedeutung.

### 4.2 Abgeleitete Ressourcen

Abgeleitete Ressourcen entstehen aus bestimmten Prozessen, Wechselwirkungen oder Phänomenen.

Beispiele als konzeptionelle Möglichkeiten:

- Eine besondere Energieform mit eigenständigem Verhalten.
- Eine stabile oder ungewöhnliche Materieausprägung.
- Eine durch einen Prozess erzeugte Substanz.
- Ein abtrennbares Resonanzprodukt.
- Ein besonderer Zustand, der als nutzbarer Bestand erhalten werden kann.

Eine abgeleitete Ressource benötigt eine nachvollziehbare Herkunft. Ihre Definition muss erklären, welcher Prozess sie hervorbringt und weshalb sie sich von den Ausgangsgrößen unterscheidet.

### 4.3 Phänomen-Essenzen und seltene Katalysatoren

Phänomen-Essenzen sind besondere Katalysatoren, die mit außergewöhnlichen Phänomenen, seltenen Zuständen oder besonderen Ereignissen verbunden sein können.

Sie sind:

- Nicht mit dem Phänomen selbst identisch.
- Nicht bei jedem Phänomen vorhanden.
- Nicht automatisch durch Seltenheit garantiert.
- Keine gewöhnlichen Massenressourcen.
- An eine nachvollziehbare Entstehung oder Gewinnung gebunden.

Eine Essenz kann besondere Transformationen oder neue Möglichkeiten ermöglichen. Ihre Gewinnung kann Konsequenzen für das ursprüngliche Phänomen haben.

Die Detailregeln für Phänomen-Essenzen sind in `PHENOMENON_SYSTEM.md` festgelegt. Dieses Dokument beschreibt ihre Einordnung in das übergreifende Ressourcenmodell.

### 4.4 Autonom erzeugte Ressourcen

Ressourcen können als Nebenprodukt oder Ergebnis autonomer Prozesse entstehen.

Beispiele:

- Ein Phänomen setzt während seines Lebenszyklus eine nutzbare Substanz frei.
- Eine materielle Struktur wächst unter geeigneten Bedingungen.
- Ein Energieprozess erzeugt lokal einen nutzbaren Überschuss.
- Ein Ökosystem bildet einen abtrennbaren Bestand.
- Eine Transformation hinterlässt ein dauerhaftes, nutzbares Produkt.

Solche Ressourcen müssen nicht durch den Spieler initiiert werden. Das Universum kann sie selbst hervorbringen, verändern, binden oder wieder auflösen.

Autonome Entstehung bedeutet nicht unbegrenzte Verfügbarkeit. Sie unterliegt den Bedingungen und Grenzen des jeweiligen Prozesses.

---

## 5. Energie: Bestand, Fluss und Wirkung

Energie ist eine fundamentale Grundlage und zugleich eine mögliche spielmechanische Ressource. Diese Rollen dürfen nicht miteinander verwechselt werden.

Energie kann in unterschiedlichen Formen und Zuständen auftreten. Je nach Simulationsphase kann sie als gespeicherter Bestand, lokaler Überschuss, Feld, gerichteter Fluss oder gebundene Größe relevant sein.

### 5.1 Drei getrennte Betrachtungen

- **Energiezustand:** Beschreibt, welche energetischen Eigenschaften an einem Ort oder Element vorliegen.
- **Energiebestand:** Eine verfügbare oder gespeicherte Menge, die unter definierten Bedingungen genutzt werden kann.
- **Energiefluss:** Übertragung oder Veränderung von Energie pro Zeiteinheit.

Ein Energiefluss ist nicht automatisch ein Bestand. Eine hohe Flussrate bedeutet nicht zwingend, dass Energie beliebig gespeichert oder an einen anderen Ort transportiert werden kann.

### 5.2 Energie als lokale Wirkung

Energie kann unmittelbar Prozesse ermöglichen, ohne in ein Inventar aufgenommen zu werden.

Beispiele:

- Ein lokaler Energiefluss hält ein Phänomen aktiv.
- Ein Energiegefälle ermöglicht eine Transformation.
- Ein Feld beeinflusst die Entstehung oder Stabilität einer Struktur.
- Ein Phänomen nimmt Energie aus seiner Umgebung auf und gibt sie später wieder ab.

In diesen Fällen ist die Energie Teil des Universumszustands. Der Spieler kann sie beobachten, beeinflussen oder umlenken, muss sie aber nicht einsammeln.

### 5.3 Speicherbare Energie

Ein Energie-Bestand kann dann als Ressource behandelt werden, wenn Speicherung, Übertragung oder gezielte Verwendung eine eigenständige Spielentscheidung ermöglichen.

Die Speicherung muss nachvollziehbare Grenzen und Verluste besitzen, sofern diese für die betreffende Energieform relevant sind.

Es soll nicht pauschal angenommen werden, dass jede Energieform in denselben Speicher passt oder ohne Umwandlung austauschbar ist.

### 5.4 Energieerzeugung und -erhaltung

Energie darf nicht willkürlich als kostenlose Belohnung aus einem Prozess erscheinen.

Jede Erzeugung, Übertragung, Bindung, Freisetzung oder Umwandlung muss im fachlichen Modell nachvollziehbar sein. Ob und wie das Spiel dabei eine vereinfachte Bilanzierung verwendet, ist eine technische und spielmechanische Detailentscheidung.

Das System darf Energieflüsse vereinfachen, aber nicht widersprüchlich darstellen.

---

## 6. Materie und stoffliche Ressourcen

Materie ist nicht automatisch ein einheitlicher Rohstoff. Sie kann unterschiedliche Zusammensetzungen, Strukturen, Bindungen und Eigenschaften besitzen.

### 6.1 Materie als universeller Bestand

Materie kann im Universum als:

- Verteilte Konzentration.
- Verdichtete Struktur.
- Bestandteil eines Phänomens.
- Gebundener Bestandteil einer größeren Formation.
- Freier oder abtrennbarer Bestand.

auftreten.

Die räumliche Verteilung und Bindung sind entscheidend dafür, ob und wie Materie nutzbar ist.

### 6.2 Stoffliche Ressourcen

Eine stoffliche Ressource ist eine Materieausprägung, deren Eigenschaften eine konkrete Nutzung ermöglichen.

Eine Ressource kann sich durch folgende Merkmale unterscheiden:

- Zusammensetzung.
- Dichte und Struktur.
- Stabilität.
- Reinheit oder Verunreinigung.
- Reaktionsverhalten.
- Resonanzverhalten.
- Herkunft und Entstehungsgeschichte.

Nicht jede Eigenschaft muss als eigener Wert sichtbar werden. Entscheidend ist, ob sie eine relevante Wirkung besitzt.

### 6.3 Bindung und Gewinnung

Materie kann frei verfügbar, in einer Formation gebunden oder Bestandteil eines aktiven Phänomens sein.

Eine Gewinnung kann daher unterschiedliche Folgen haben:

- Ein Teilbestand wird abgetrennt.
- Eine Struktur verliert Stabilität.
- Ein Prozess wird verlangsamt oder beendet.
- Ein Phänomen verändert seine Eigenschaften.
- Eine bisher gebundene Ressource wird freigesetzt.

Extraktion ist damit eine mögliche Interaktion und nicht automatisch ein folgenloser Klick auf ein Vorkommen.

---

## 7. Resonanzbezogene Ressourcen

Resonanz ist eine Beziehung beziehungsweise Wechselwirkung und keine gewöhnliche Ressource.

Das Resonanzsystem unterscheidet bereits zwischen Resonanzbeziehung, Resonanzwirkung, Resonanzzustand, Resonanzmuster, Resonanzfeld, Resonanznetzwerk und einem möglichen Resonanzprodukt.

### 7.1 Was keine Ressource ist

- Eine aktive Resonanzbeziehung.
- Ein Frequenzprofil.
- Eine Resonanzintensität als bloßer Messwert.
- Ein Resonanzfeld allein aufgrund seiner Existenz.
- Eine harmonische oder dissonante Wechselwirkung.

Diese Elemente können Prozesse beeinflussen und spielmechanisch wichtig sein, ohne als Bestand gesammelt zu werden.

### 7.2 Wann ein Resonanzprodukt eine Ressource sein kann

Ein Resonanzprodukt kann als Ressource gelten, wenn:

- Es als eigenständiger Bestand entsteht.
- Es von der aktiven Resonanzbeziehung unterscheidbar ist.
- Es eine nachvollziehbare Herkunft besitzt.
- Es gespeichert, übertragen, gebunden oder gezielt eingesetzt werden kann.
- Seine Nutzung einen eigenständigen Zweck erfüllt.

Nicht jede Resonanz erzeugt ein solches Produkt. Die Entstehung darf nicht als garantierte Belohnung jeder Wechselwirkung verstanden werden.

### 7.3 Resonanzstrukturen

Ein Resonanzmuster oder Resonanzfeld ist nicht automatisch abbaubar. Es kann als eigenständiges Phänomen bestehen und unmittelbar Prozesse ermöglichen.

Nur eine tatsächlich abtrennbare oder speicherbare Ausprägung darf als Ressource geführt werden. Die Extraktion kann die ursprüngliche Struktur verändern oder auflösen.

---

## 8. Ressourcenentstehung und Lebenszyklus

Ressourcen entstehen, bestehen und verändern sich im Rahmen der Universumsprozesse. Nicht jede Ressource durchläuft alle Phasen.

### 8.1 Mögliche Lebenszyklusphasen

1. **Entstehung:** Ein Prozess bringt einen neuen Bestand hervor.
2. **Akkumulation:** Ein Bestand wächst oder konzentriert sich.
3. **Bindung:** Eine Ressource wird Bestandteil eines Phänomens oder Prozesses.
4. **Verfügbarkeit:** Die Ressource kann unter den gegebenen Bedingungen genutzt werden.
5. **Übertragung:** Ein Bestand oder Teilbestand wird räumlich oder systemisch verlagert.
6. **Umwandlung:** Eine Ressource wird in eine andere Form überführt.
7. **Verbrauch:** Ein Prozess nutzt eine Ressource und verändert dadurch den Bestand.
8. **Freisetzung:** Eine zuvor gebundene Ressource wird wieder verfügbar.
9. **Zerfall oder Auflösung:** Ein Bestand verliert seine bisherige Form oder Identität.

Diese Phasen sind keine verpflichtende lineare Kette. Eine Ressource kann zyklisch entstehen, gebunden und freigesetzt werden oder dauerhaft in einem Phänomen verbleiben.

### 8.2 Herkunft und Rückverfolgbarkeit

Die Herkunft einer Ressource kann spielmechanisch relevant sein.

Sie kann erklären:

- Unter welchen Bedingungen sie entstanden ist.
- Welches Phänomen oder welcher Prozess sie hervorgebracht hat.
- Welche Eigenschaften sie besitzt.
- Warum sie selten oder ungewöhnlich ist.
- Welche Konsequenzen ihre Gewinnung haben kann.

Nicht jeder gewöhnliche Bestand benötigt eine vollständige individuelle Historie. Die Simulation soll nur dort Herkunftsdaten erhalten, wo sie für Verhalten, Entdeckung oder Entscheidungen relevant sind.

### 8.3 Keine künstliche Erzeugung

Ressourcen dürfen nicht allein deshalb entstehen, weil ein Spieler einen Produktionsknopf betätigt.

Ein Spieler kann Bedingungen schaffen, Prozesse initiieren oder Wechselwirkungen beeinflussen. Die eigentliche Entstehung ergibt sich aus den Regeln des Universums.

Direkte Erzeugung durch den Spieler ist nur dann sinnvoll, wenn sie als bewusste Ausnahme und passende Fähigkeit definiert wird.

---

## 9. Bestand, Fluss, Konzentration und Verfügbarkeit

Diese Begriffe sind zentral und müssen in der Simulation getrennt bleiben.

### 9.1 Bestand

Der Bestand beschreibt die aktuell vorhandene Menge einer Ressource innerhalb eines definierten Bezugsbereichs.

Ein Bestand kann global, regional, lokal, in einem Phänomen gebunden oder im Spielerbesitz vorhanden sein.

### 9.2 Fluss

Ein Fluss beschreibt, wie schnell ein Bestand zu- oder abnimmt oder von einem Ort zu einem anderen übertragen wird.

Beispiele:

- Zufluss.
- Abfluss.
- Erzeugungsrate.
- Verbrauchsrate.
- Transportfluss.
- Umwandlungsrate.

Ein positiver Fluss erzeugt nicht zwingend einen dauerhaft wachsenden Bestand. Zufluss und Abfluss können sich ausgleichen.

### 9.3 Konzentration und Verteilung

Eine Ressource kann über einen großen Bereich verteilt oder an einem Ort konzentriert sein.

Die Gesamtmenge kann gleich bleiben, während sich ihre lokale Nutzbarkeit deutlich verändert.

Eine Konzentration ist nicht automatisch eine andere Ressource. Sie kann eine räumliche Ausprägung desselben Ressourcentyps sein.

### 9.4 Verfügbarkeit

Verfügbarkeit beschreibt, welcher Anteil eines Bestands unter den aktuellen Bedingungen tatsächlich genutzt werden kann.

Ein Bestand kann beispielsweise:

- Räumlich unerreichbar sein.
- In einer Struktur gebunden sein.
- Für einen bestimmten Prozess ungeeignet sein.
- Erst nach einer Transformation nutzbar werden.
- Durch andere Prozesse beansprucht sein.

Die Simulation muss zwischen „existiert“ und „steht dem Spieler oder einem Prozess zur Verfügung“ unterscheiden.

---

## 10. Ressourcenprofile, Qualität und Varianten

Ressourcen desselben Typs können sich in ihrer Ausprägung unterscheiden.

### 10.1 Profilmerkmale

Je nach Ressourcentyp können relevant sein:

- Qualität.
- Reinheit.
- Stabilität.
- Dichte.
- Zusammensetzung.
- Energetischer Zustand.
- Resonanzverhalten.
- Herkunft.
- Alter oder Entwicklungszustand.
- Bindung an ein Phänomen.

Nicht jedes Profil benötigt alle Merkmale.

### 10.2 Varianten statt Ressourcenschwemme

Unterschiede sollen nur dann zu eigenen Ressourcentypen führen, wenn sie eigenständige Auswirkungen besitzen.

Wenn zwei Bestände dieselben grundlegenden Verwendungen und Wechselwirkungen besitzen, aber beispielsweise unterschiedliche Reinheit aufweisen, kann ein gemeinsamer Ressourcentyp mit unterschiedlichen Qualitätsprofilen sinnvoller sein.

Eine neue Ressourcenidentität ist gerechtfertigt, wenn Verhalten, Verwendung oder Umwandlungsregeln wesentlich anders sind.

### 10.3 Qualität ist nicht automatisch Wert

Eine höhere Qualität bedeutet nicht zwangsläufig, dass eine Ressource in jeder Situation besser ist.

Eine ungewöhnliche oder instabile Variante kann für einen bestimmten Prozess geeigneter sein als eine stabile Standardvariante.

Das System soll Eigenschaften und Eignung beschreiben, nicht jede Ressource in eine einfache Rangliste pressen.

---

## 11. Räumliche und systemische Zuordnung

Ressourcen gehören zunächst zum Universum und zu den Bedingungen, unter denen sie existieren.

### 11.1 Lokale Ressourcen

Lokale Ressourcenbestände befinden sich in einem bestimmten Bereich oder sind an ein Phänomen gebunden.

Sie können unmittelbar auf ihre Umgebung wirken und lokale Prozesse ermöglichen.

### 11.2 Regionale und globale Bestände

Regionale Bestände umfassen mehrere lokale Vorkommen oder einen zusammenhängenden Bereich. Globale Bestände beschreiben eine übergreifende Menge, sofern eine solche Aggregation sinnvoll ist.

Eine globale Anzeige darf lokale Verfügbarkeit nicht verschleiern. Eine Ressource kann im Universum insgesamt reichlich vorhanden, am benötigten Ort aber nicht verfügbar sein.

### 11.3 Gebundene Ressourcen

Ein Teil einer Ressource kann in Phänomenen, Strukturen oder Prozessen gebunden sein.

Gebundene Ressourcen sind nicht automatisch extrahierbar. Ihre Freisetzung kann Bedingungen und Konsequenzen besitzen.

### 11.4 Keine künstlichen Bauzonen

Die räumliche Zuordnung von Ressourcen soll keine klassischen Grundstücke, Bauplätze oder starren Produktionszonen erzwingen.

Position, Entfernung, Ausdehnung und lokale Bedingungen können die Nutzung beeinflussen. Sie sollen aus dem Universumsmodell entstehen und nicht als künstliche Fabriklogistik eingeführt werden.

---

## 12. Spielerinteraktion und Besitz

Der Spieler kann Ressourcen beobachten, beeinflussen, gewinnen, speichern, übertragen oder einsetzen. Diese Möglichkeiten sind nicht für jede Ressource identisch.

### 12.1 Vier Nutzungsebenen

1. **Direkte Wirkung:** Eine Ressource wirkt im Universum, ohne gesammelt zu werden.
2. **Beeinflussung:** Der Spieler verändert Verfügbarkeit, Fluss, Bindung oder Entstehungsbedingungen.
3. **Gewinnung:** Ein Bestand oder Teilbestand wird gezielt aus seinem bisherigen Zusammenhang gelöst.
4. **Besitz und Einsatz:** Eine gewonnene Ressource wird gespeichert, transportiert oder für eine definierte Anwendung genutzt.

Diese Ebenen sind keine Pflichtabfolge. Viele Ressourcen bleiben dauerhaft auf den ersten beiden Ebenen.

### 12.2 Universumsbestand und Spielerinventar

Das System trennt:

- **Universumsbestand:** Alles, was innerhalb des Universums existiert.
- **Lokaler Bestand:** Ein räumlich oder phänomenbezogen zugeordneter Teil.
- **Spielerbestand:** Ressourcen, die der Spieler tatsächlich gewonnen und unter seiner Kontrolle gespeichert hat.
- **Transportbestand:** Ressourcen, die sich gerade in einer Übertragung oder einem Transportprozess befinden.

Ein Spieler besitzt nicht automatisch alles, was er beobachten oder beeinflussen kann.

### 12.3 Gewinnung mit Konsequenzen

Die Gewinnung kann folgenlos sein, muss es aber nicht.

Mögliche Auswirkungen:

- Verringerung eines lokalen Bestands.
- Veränderung eines Phänomens.
- Unterbrechung eines Prozesses.
- Freisetzung anderer Ressourcen.
- Verlust einer stabilisierenden Struktur.
- Entstehung neuer Bedingungen.

Konsequenzen sollen aus den tatsächlichen Regeln hervorgehen und nicht willkürlich als Strafe eingesetzt werden.

### 12.4 Inventar und Verwaltung

Das Inventar ist eine Komfort- und Besitzfunktion, kein Abbild des gesamten Universums.

Es soll:

- Relevante gewonnene Ressourcen übersichtlich darstellen.
- Varianten und Qualitäten verständlich gruppieren.
- Herkunftsinformationen dort zeigen, wo sie Bedeutung besitzen.
- Unnötige Einzelverwaltung vermeiden.
- Keine endlose Liste kleinster Ressourcensplitter erzwingen.

Die konkrete Inventarstruktur, Kapazität und Bedienung bleibt dem späteren UI- und Technikdesign vorbehalten.

---

## 13. Automatisierung und autonome Prozesse

Automatisierung in ECHOES soll aus dem Verständnis und der Beeinflussung natürlicher Prozesse hervorgehen.

Der Spieler kann Bedingungen etablieren, die Ressourcenflüsse lenken oder bestimmte Ergebnisse begünstigen. Das Universum soll anschließend möglichst selbständig weiterarbeiten können.

### 13.1 Prozesssteuerung statt Fabrikverwaltung

Mögliche Eingriffe:

- Einen vorhandenen Fluss umlenken.
- Eine Ressource an einem Ort konzentrieren.
- Eine Bindung oder Freisetzung ermöglichen.
- Einen Prozess stabilisieren.
- Eine Umwandlung begünstigen.
- Einen Prozess priorisieren oder begrenzen.

Das sind Eingriffe in die Dynamik des Universums, keine Pflicht zum Aufbau klassischer Produktionsketten.

### 13.2 Automatisierung bleibt optional

Der Spieler soll Ressourcenprozesse aktiv begleiten können, muss es aber nicht.

Ein einmal eingerichteter Prozess kann autonom fortbestehen, solange seine Bedingungen erfüllt sind. Wichtige Veränderungen werden hervorgehoben, statt jede kleine Bestandsänderung als Verwaltungsaufgabe zu melden.

### 13.3 Keine künstlichen Ressourcensenken

Ressourcen dürfen nicht nur deshalb regelmäßig verbraucht werden, damit der Spieler dauerhaft etwas nachproduzieren muss.

Verbrauch ist dann sinnvoll, wenn er einen nachvollziehbaren Prozess oder eine echte Entscheidung repräsentiert.

---

## 14. Multiplayer und Handel

Das Ressourcenmodell muss spätere Mehrspielerformen ermöglichen, ohne den Einzelspieler auf ein Handelssystem auszurichten.

### 14.1 Universumsgebundene Bestände

Ressourcen gehören zunächst zu einem Universum oder einer konkreten Ausprägung darin.

Ob sie zwischen Universen übertragen werden können, hängt von den späteren Regeln des Multiversums ab. Eine universelle Übertragbarkeit wird nicht vorausgesetzt.

### 14.2 Handelbare Ressourcen

Nur Ressourcen, die tatsächlich gewonnen, übertragen und besessen werden können, kommen als Handelsobjekte infrage.

Aktive Resonanzbeziehungen, lokale Energieflüsse, Phänomene oder Erkenntnisse sind nicht automatisch handelbar.

### 14.3 Handel ist kein Grundprinzip

Handel kann in bestimmten Spielmodi eine zusätzliche Interaktion sein. Er darf nicht zur Voraussetzung werden, um ein Universum sinnvoll entwickeln zu können.

Konkrete Handelsregeln, Eigentumsrechte, Multiplayer-Ökonomie und Transfergrenzen werden in den entsprechenden Multiplayer- und Multiversum-Dokumenten definiert.

---

## 15. Informationsdarstellung und Entdeckung

Das Ressourcensystem muss den Unterschied zwischen tatsächlicher Existenz, Beobachtung und Verständnis abbilden.

Eine Ressource kann vorhanden sein, bevor der Spieler sie kennt oder richtig einordnet.

### 15.1 Informationsstufen

Die Oberfläche kann Informationen stufenweise zugänglich machen:

- **Wahrnehmung:** Eine ungewöhnliche Konzentration oder Wirkung wird sichtbar.
- **Identifikation:** Der Spieler erkennt eine Ressource oder eine vorläufige Ressourcenklasse.
- **Analyse:** Eigenschaften, Herkunft und Verhalten werden untersucht.
- **Verständnis:** Entstehungsbedingungen und Nutzungsmöglichkeiten werden nachvollziehbar.
- **Anwendung:** Der Spieler kann die Ressource gezielt einsetzen oder ihre Prozesse beeinflussen.

Nicht jede Ressource muss alle Stufen besitzen.

### 15.2 Unbekannte Ressourcen

Unbekannt bedeutet nicht, dass die Simulation intern keine Eigenschaften besitzt.

Die tatsächlichen Eigenschaften und Prozesse existieren unabhängig vom Wissensstand des Spielers. Die Oberfläche zeigt nur, was bereits beobachtet oder erschlossen wurde.

### 15.3 Übersicht statt Zahlenflut

Die Darstellung soll sich auf spielrelevante Informationen konzentrieren:

- Was ist vorhanden?
- Wo befindet es sich?
- Wie verändert sich der Bestand?
- Ist es verfügbar oder gebunden?
- Was beeinflusst seine Entstehung oder Nutzung?
- Welche Konsequenzen hat ein Eingriff?

Detailwerte können in Analyseansichten verfügbar sein, müssen aber nicht permanent im HUD erscheinen.

---

## 16. Verbindliche Designregeln

Für alle Ressourcen in ECHOES gelten folgende Grundsätze:

1. Eine Ressource benötigt einen nachvollziehbaren spielmechanischen Zweck.
2. Eigenschaften, Messwerte, Prozesse und Flüsse sind nicht automatisch Ressourcen.
3. Ein Bestand ist von seinem Fluss und seiner Verfügbarkeit zu unterscheiden.
4. Energie ist nicht pauschal ein sammelbarer Inventargegenstand.
5. Materie ist keine automatisch einheitliche Rohstoffkategorie.
6. Ein Echo ist nicht automatisch ein verbrauchbarer Echo-Bestand.
7. Frequenzprofile sind Eigenschaften, keine gewöhnlichen Ressourcen.
8. Resonanz ist eine Beziehung beziehungsweise Wechselwirkung, kein gewöhnlicher Ressourcenbestand.
9. Ein Resonanzprodukt entsteht nur unter geeigneten Bedingungen und nicht bei jeder Resonanz.
10. Bewusstsein und Erkenntnis sind nicht automatisch physische Ressourcen.
11. Phänomen-Essenzen bleiben seltene, eigenständige Katalysatoren.
12. Nicht jede Ressource muss gesammelt, gespeichert oder transportiert werden.
13. Autonome Prozesse dürfen Ressourcen ohne direkte Spielereingabe hervorbringen oder verändern.
14. Gewinnung und Umwandlung müssen nachvollziehbare Bedingungen und mögliche Konsequenzen besitzen.
15. Ressourcenvarianten werden nur dann zu eigenen Typen, wenn ihr Unterschied spielmechanisch relevant ist.
16. Das Universum bleibt die primäre Quelle und der eigentliche Träger seiner Ressourcen.
17. Inventar und Transport bilden nur einen Teil des Ressourcenmodells ab.
18. Automatisierung soll Prozesse vereinfachen und nicht in Mikromanagement ausarten.
19. Es gibt keine künstlichen Ressourcensenken allein zur Beschäftigung des Spielers.
20. Ressourcenvielfalt darf die Übersichtlichkeit und Zugänglichkeit des Spiels nicht zerstören.

---

## 17. Offene Detailentscheidungen

Die folgenden Fragen bleiben bewusst für spätere Detail- und Technikphasen offen:

- Welche konkreten Ressourcen werden im ersten spielbaren Ausschnitt benötigt?
- Welche Ressourcen benötigen individuelle Instanzen und welche können aggregiert werden?
- Wie werden lokale und globale Bestände in der Simulation bilanziert?
- Welche Energieformen und Speichermechaniken sind tatsächlich spielrelevant?
- Welche Materieausprägungen benötigen eigene Ressourcentypen?
- Welche Resonanzprodukte sind sinnvoll und unter welchen Bedingungen entstehen sie?
- Welche Ressourcen können extrahiert, transportiert oder gehandelt werden?
- Wie werden Herkunft und Historie ressourcenschonend gespeichert?
- Wie werden Ressourcenflüsse in unterschiedlichen Simulations- und Darstellungsstufen aktualisiert?
- Wie werden Verfügbarkeit, Entfernung und Transport ohne klassische Logistiküberlastung abgebildet?
- Welche Ressourcendetails werden dem Spieler zu welchem Erkenntnisstand angezeigt?

Diese offenen Fragen dürfen die verbindlichen konzeptionellen Regeln dieses Dokuments nicht stillschweigend aufheben.

---

## 18. Zusammenspiel mit den übrigen Systemen

| System | Beziehung zum Ressourcensystem |
|---|---|
| Grundlagen | Können als nutzbare Bestände auftreten, bleiben aber in ihrer fundamentalen Bedeutung eigenständig |
| Eigenschaften | Beschreiben Ressourcen und beeinflussen ihre Nutzung |
| Prozesse | Erzeugen, binden, übertragen, verbrauchen oder verändern Ressourcen |
| Resonanz | Kann Ressourcenflüsse und abgeleitete Ressourcen ermöglichen |
| Phänomene | Können Ressourcen enthalten, erzeugen, nutzen oder freisetzen |
| Evolution | Kann neue Ressourcenprofile und Nutzungsmöglichkeiten hervorbringen |
| Erkenntnis | Macht Ressourcen und ihre Eigenschaften für den Spieler verständlich |
| Spielerinteraktion | Beeinflusst Bedingungen, gewinnt oder nutzt ausgewählte Ressourcen |
| Multiversum | Definiert, ob und wie Ressourcen zwischen Universen übertragen werden können |

Keines dieser Systeme ist eine reine Unterfunktion des Ressourcensystems. Ressourcen sind ein Bestandteil des Universumsmodells und müssen mit den übrigen Systemen zusammenarbeiten.

---

## 19. Zusammenfassung

Das Ressourcensystem von ECHOES beschreibt nutzbare Bestände und Größen, die aus den Bedingungen und Prozessen eines Universums hervorgehen.

Es trennt konsequent zwischen fundamentalen Grundlagen, Eigenschaften, Messwerten, Prozessen, Energieflüssen und tatsächlichen Ressourcen. Energie, Materie, Echo und Bewusstsein können in bestimmten Zusammenhängen Ressourcenrollen übernehmen, sind aber nicht pauschal mit sammelbaren Gegenständen gleichzusetzen.

Ressourcen können lokal wirken, an Phänomene gebunden sein, autonom entstehen, umgewandelt oder freigesetzt werden. Nur ein Teil davon muss jemals in den Besitz des Spielers gelangen.

Der Spieler beobachtet und beeinflusst diese Dynamik. Er muss das Universum nicht in eine Fabrik verwandeln und nicht jeden Bestand permanent verwalten.

> **Ein lebendiges Universum produziert nicht für den Spieler. Es entwickelt sich – und der Spieler lernt, seine Möglichkeiten zu verstehen und zu beeinflussen.**

---

*Ende des Arbeitsentwurfs – RESOURCE_SYSTEM.md*
