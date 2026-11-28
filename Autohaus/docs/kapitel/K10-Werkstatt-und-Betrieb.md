# K10 – Werkstatt, Aufbereitung, Mitarbeiter und Ausbau

**Stand:** 2026-11-27 · **Regelversion:** `autohaus_regeln_v1` · **Daten:** `daten/betrieb.json` · **Prüfer:** `tools/validate_betrieb.py`, `tools/test_validate_betrieb.py` · **Kanon-Ergänzung:** `daten/kanon_vorschlaege/k10_werkstatt_betrieb.json`

**Status aller Aussagen: Vorschlag (Claude).** Bestätigt hat der Projektinhaber nur V1 bis V9 in `docs/INHABER-VORGABEN.md`. Alles in diesem Kapitel ist änderbar und als Parameter gebaut. **Alle Zahlen sind Platzhalter** und tragen ihre Herkunft: **BELEGT** (Quelle in `docs/recherche/`, mit Abschnitt), **ABGELEITET** (aus belegten Werten gerechnet), **SCHÄTZUNG** (begründet, aber ohne Quelle) oder **FESTLEGUNG** (freie Spielregel).

**Vorrang bei Geld: Kapitel K1.** Wo `daten/preismodell.json` etwas sagt, gilt K1, und dieses Kapitel übernimmt den Wert. Jede Stelle, an der K10 über K1 hinausgeht oder ihm widerspricht, ist mit **„gegen K1 abzugleichen"** gekennzeichnet und steht zusätzlich in Abschnitt 18.

**Benutzte Kanon-Teile:** `bauteile` (9, mit `typische_maengel`), `reparatur_qualitaetsstufen`, `mitarbeiterrollen` (8), `haendlerraenge` (7), `zertifikate` (6), `pruefstufen` (5), `zustandsstufen` (5), `meisterschaftsbereiche`, `reputationsachsen`, `haertegrade`, `orte`, `personen`, die Ereignisbereiche `werkstatt` (16), `mitarbeiter` (14), `ausbau` (14) und `finanzen` (17), dazu `trigger_schema` und `id_konventionen`.

**Ergänzt werden** 21 Ereignisse, 31 Statistiken, 2 Statistik-Einheiten (`stunden`, `qm`), 1 Reparatur-Qualitätsstufe (`nachbau`), 2 Orte (zwei Zweigbetriebe) und 8 Schnittstellen. **Keine neuen Personen** – der Kanon erlaubt höchstens 18, und 18 sind vergeben.

---

## 1. Worum es in diesem Kapitel geht

Zwischen dem Einkauf (K9) und dem Verkauf (K2) liegt der Betrieb. Hier entscheidet sich, ob aus einem günstig gekauften Auto ein Gewinn wird oder ein Langsteher. Und hier liegt der einzige Ort, an dem der Spieler seinen Fortschritt **sieht**, statt ihn nur auf dem Konto zu lesen: der Hof.

Das Kapitel beantwortet vier Fragen:

1. **Werkstatt:** Was wird repariert, in welcher Qualität, wie lange dauert es, und was kostet Pfusch später?
2. **Aufbereitung:** Wie viel Eindruck lohnt sich bei diesem Auto – und warum ist das eine Entscheidung und kein Minispiel?
3. **Mitarbeiter:** Wer macht die Arbeit, was darf er allein entscheiden, welche Fehler macht er, und wie wächst er?
4. **Ausbau:** Was kostet jede Stufe, wie viel Platz braucht sie, was sieht man davon – und wie viele Autos muss man danach verkaufen, nur um die neuen Fixkosten zu tragen?

Die letzte Frage ist die wichtigste, und sie hat in diesem Kapitel eine Tabelle (Abschnitt 12) und ein Prüfskript.

---

## 2. Die drei Messbefunde, die alles in diesem Kapitel steuern

Dieses Kapitel ist nicht aus Vorstellungen gebaut, sondern aus drei Zahlen. Alle drei haben **Belegstufe A** (eigene Steam-Primärdaten, 42 Spiele, 2.563 Erfolge, Abruf 2026-11-27) oder stammen aus der eigenen Simulation.

### Befund 1 – Handarbeit hält niemanden: 1,8 Prozent

Im Hauptvorbild *Car For Sale Simulator* behält die Erfolgsserie `washcar` von Stufe 1 (**55,9 Prozent** der Käufer) bis Stufe 100 (**1,0 Prozent**) noch **1,8 Prozent** der Spieler (R7 §7.4, §4.3). Zum Vergleich: Verhandeln hält von Schritt 1 auf 10 **94 Prozent**, Waschen **26 Prozent**, Tanken **21 Prozent** (R10 §D).

> 98 von 100 Spielern, die in diesem Spiel ein Auto gewaschen haben, waschen nie hundert.

**Folgerung, hart:** Es gibt in diesem Spiel **kein Wasch-Minispiel**. Keinen Schwamm, keinen Lackbalken, keine Politurbewegung mit der Maus. Es gibt die Frage „Wäsche für 45 Euro – lohnt sie sich bei diesem Auto?" R10 §S.1 Punkt 1 formuliert dieselbe Folgerung aus derselben Zahl und warnt ausdrücklich davor, die Aufbereitung später doch zur Spielertätigkeit auszubauen.

**Gegenseite, ehrlich:** In *Gas Station Simulator* hält Fegen **96 Prozent** (R10 §W1). Nicht die Handarbeit entscheidet also, sondern ob eine Rückkopplung daran hängt. Das ist der Grund, warum die Aufbereitung hier eine Entscheidung mit Zielkonflikt wird und nicht gestrichen: sie wirkt auf Preis und Standzeit, und beides ist sichtbar.

### Befund 2 – Delegation liegt hinter einer Wand: 3,1 Prozent

Bei *Supermarket Simulator* erreichen **87,9 Prozent** der Käufer den Erfolg für 100 Kassiervorgänge, aber nur **3,1 Prozent** den Erfolg „Kassierer einstellen" (`HIRE_CASHIER`). Die vierte Lizenz erreichen **29,9 Prozent**, bei *Two Point Hospital* die zweite Klinikstufe **18,6 Prozent** (R10 §J.2, Belegstufe A).

> 97 von 100 Käufern dieses Spiels haben nie erlebt, dass jemand anders die Kasse bedient.

**Folgerung:** Das ganze Wachstumsversprechen des Genres kommt bei der Mehrheit nie an. Abschnitt 7 beschreibt, wie wir den Moment früher und greifbarer machen – mit einer Zielquote von **70 Prozent** statt 3,1.

### Befund 3 – Die Werkstatt trägt den Betrieb: 37 bis 57 Prozent

Die eigene Simulation `tools/preissim.py --stufen --jahre 3` (Lauf vom 2026-11-27, Strategie „lehrbuch", vier Seeds) weist den Anteil des Servicegeschäfts am Deckungsbeitrag je Händlerrang so aus:

| Rang | Tagesgewinn | Rendite | Standtage | **Werkstattanteil** |
|---|---|---|---|---|
| 1 hinterhof | 213 € | 2,15 % | 35 | **47 %** |
| 2 kleinhaendler | 866 € | 5,28 % | 36 | **56 %** |
| 3 fachhaendler | 1.417 € | 3,32 % | 39 | **37 %** |
| 4 vertragspartner | 2.002 € | 2,69 % | 45 | **46 %** |
| 5 spezialist | 4.250 € | 2,40 % | 45 | **45 %** |
| 6 haus_mit_namen | 5.591 € | 2,18 % | 47 | **57 %** |
| 7 institution | 44 € | 0,02 % | 47 | **55 %** |

Das passt zum belegten Branchenwert: Das Servicegeschäft trägt über **60 Prozent** des Deckungsbeitrags III eines Autohauses (R1 Q42, ZDK). K1 setzt als Zielband 25 bis 62 Prozent (`servicegeschaeft.anteil_am_gesamtdeckungsbeitrag_grenze`); alle sieben Werte liegen darin, und der Prüfer testet das.

**Folgerung, und sie ist der Kern dieses Kapitels:** Ein Gebrauchtwagenhof lebt nicht von Handelsspannen. Er lebt von einer besetzten Hebebühne. Wer das nicht begreift, verkauft Autos und geht pleite – genau das, was R2 §19 aus den echten Insolvenzfällen berichtet. Die Deckungsrechnung in Abschnitt 12 macht es zur Zahl.

**Und die siebte Zeile ist der Endgame-Befund:** Rang 7 verdient weniger als Rang 6, bei *mehr* Stellplätzen, *mehr* Mitarbeitern und einem vierten Standort. Dazu Abschnitt 16.

---

## 3. Die Werkstatt

### 3.1 Arbeitsplätze

Der Engpass des Betriebs ist nicht Geld und nicht Personal, sondern der **Arbeitsplatz**. Neun Arten, alle Maße in Metern, die beiden Hebebühnen-Maße und der Waschplatz **BELEGT** aus `godot/daten/hof.json`:

| Arbeitsplatz | Maße | Fläche | Lage | geeignet für | braucht | prod. Std/Markttag |
|---|---|---|---|---|---|---|
| Zwei-Säulen-Hebebühne | 4,00 × 7,00 m, 4,60 m hoch | 28,0 m² | innen | alle Baugruppen | Mechaniker, Meister | 6,0 |
| Scherenhebebühne | 4,00 × 6,00 m, 3,20 m | 24,0 m² | innen | Bremsen, Reifen, Fahrwerk | Mechaniker, Azubi | 6,0 |
| Diagnoseplatz | 3,50 × 6,00 m | 21,0 m² | innen | Elektrik, Motor, Getriebe | Meister, Mechaniker | 5,0 |
| Montageplatz am Boden | 4,00 × 7,00 m | 28,0 m² | innen | Innenraum, Elektrik, Reifen | Mechaniker, Azubi, Aufbereiter | 6,0 |
| Reifenmontage | 3,00 × 4,00 m | 12,0 m² | innen | Reifen | Azubi, Mechaniker | 6,0 |
| Waschplatz im Freien | 6,00 × 8,00 m | 48,0 m² | außen | Lack, Innenraum, Reifen | Aufbereiter, Azubi | 6,5 |
| Aufbereitungsplatz in der Halle | 5,00 × 8,00 m | 40,0 m² | innen | Lack, Innenraum, Karosserie | Aufbereiter | 6,5 |
| Abstellplatz Geruchsbehandlung | 3,00 × 6,00 m | 18,0 m² | innen | Innenraum | **niemand** | 0,0 |
| Fotoplatz | 8,00 × 12,00 m | 96,0 m² | außen | – | Aufbereiter, Verkäufer | 6,5 |

Vier Punkte, die dabei wichtig werden:

1. **Die 4,60 Meter Hallenhöhe sind kein Zierwert.** `hof.json` begründet sie ausdrücklich mit der Zwei-Säulen-Hebebühne. Die Scherenbühne braucht nur 3,20 m und passt deshalb auch in einen Anbau – das wird in Abschnitt 8 zur Entscheidung.
2. **Sechs produktive Stunden je Markttag** sind **ABGELEITET** aus K1 `servicegeschaeft._quellen`: dort steht der Rechenweg „ein Mechaniker schreibt an einem Tag rund sechs produktive Stunden". Der Aufbereiter liegt mit 6,5 darüber (SCHÄTZUNG: weniger Rüstzeit), der Werkstattmeister mit 4,0 darunter (SCHÄTZUNG: zwei Stunden gehen für Diagnose, Freigabe und Disposition weg).
3. **Der Ozonplatz ist der einzige Arbeitsplatz ohne Personalbedarf.** Das Auto steht und wird behandelt. Er kostet Liegezeit, nicht Arbeitszeit – und ist damit das Gegenbeispiel, an dem man den Unterschied lernt.
4. **Der Montageplatz am Boden ist der billigste Weg, den Engpass zu entlasten.** Wer Innenraum und Reifen vom Boden aus macht, hält die Bühne für das frei, was sie braucht. K1 `aufbereitung.wartezeit_je_fehlende_hebebuehne_markttage` bewertet eine fehlende Bühne mit **4 Markttagen** Wartezeit.

Laufend kosten die Bühnen **180 Euro je Marktjahr** für die UVV-Prüfung (SCHÄTZUNG; Hebebühnen sind in Deutschland jährlich zu prüfen – in R1 bis R12 nicht belegt, als Allgemeinwissen gesetzt, **kein Rechtsrat**, vor dem Bau prüfen lassen). Dieser Posten fehlt in K1 und ist dort nachzutragen.

### 3.2 Auftragsplanung über Tage

Das Werkstattbrett zeigt **sieben Markttage** nebeneinander, je Arbeitsplatz eine Zeile, je Auftrag einen Block mit Fertigstellungstag. Es gibt keinen Fortschrittsbalken ohne Entscheidung und keine Arbeit, die im Verborgenen abläuft (R10 §O.1 Nr. 7 nennt „Verzögerungen ohne Entscheidung" als einen der zehn Sog-Zerstörer).

Regeln:

* Ein Auftrag belegt **genau einen** Arbeitsplatz und **genau einen** Mitarbeiter (Kanon-Ereignis `werkstattauftrag_begonnen`).
* Die Reihenfolge bestimmt der Spieler – oder, wenn er sie delegiert hat, der Werkstattmeister. Nie das Spiel.
* Fehlt Kapazität, **staut es sichtbar**: `werkstattkapazitaet_erschoepft` nennt die wartenden Fahrzeuge beim Namen. Jeder Wartetag ist ein Standtag und kostet Standkosten (K1 `standkosten`: rund 25 Euro je Markttag beim Durchschnittsfahrzeug, BELEGT aus R1 §3.3).
* Fehlt ein Teil, steht der Auftrag und das Fahrzeug bleibt im Bestand. Der Kanon sagt das im Ereignis `teil_bestellt` selbst: „die Lieferzeit hält das Fahrzeug fest".
* Spitzen gehen an die **Werkstatt Kessel** gegenüber (Kanon-Ort `werkstatt_kessel`, Figur Bruno Kessel, Ereignis `fremdwerkstatt_beauftragt`): 95 Euro je Stunde statt 55, aber ohne eigene Kapazität.
* Umplanen kostet nichts. Ein halbfertiger Auftrag lässt sich pausieren, blockiert aber den Platz weiter.

**Stundensätze** (BELEGT aus K1 `reparatur.stundensatz_eur`):

| Satz | € / Stunde | Herkunft |
|---|---|---|
| eigene Werkstatt | 55 € | SCHÄTZUNG, gerechnet aus Mechanikerlohn 3.100 € plus 22 % Aufschlag |
| freie Fremdwerkstatt | 95 € | R2 §20.2 (SCHÄTZUNG) |
| markengebunden | 150 € | R2 §20.2 (SCHÄTZUNG) |
| GDV-Gutachtensatz | 202 € | **BELEGT**, R1 Q27 (Mechanik; Lack 220 €) |
| Hochvolt-Aufschlag | +20 % | BELEGT in der Richtung, R2 Quelle 81 (ZDK) |

R2 §13 ist an dieser Stelle ausdrücklich eine Lücke: **„kein belastbarer Bundesdurchschnitt gefunden"**. Belegt ist dagegen die Bewegung – der Stundensatz stieg von 2017 bis 2025 um **62 Prozent**, Ersatzteile um über **80 Prozent** seit 2016 (R2 Quelle 80). Das ist als Marktereignis interessanter als ein genauer Ausgangswert.

**Der Lehrsatz des Kapitels** steht in R2 §13, letzte Zeile, mit Belegstufe A:

> Je **2,5 Markttage** kürzere Durchlaufzeit ergeben **einen zusätzlichen Lagerumschlag** im Jahr.

Damit ist „schneller fertig werden" eine messbare, erklärbare Verbesserung – Fortschritt über Meisterschaft, nicht über Glück. Genau das, was V6 verlangt.

### 3.3 Ersatzteile: vier Qualitätsstufen

Der Kanon kennt drei Reparatur-Qualitätsstufen: `notloesung`, `standard` („Standard (Gebrauchtteil)") und `neuteil`. Damit fehlte die Stufe, die ein freier Betrieb am häufigsten wählt: das **Nachbauteil**. K10 ergänzt sie über `daten/kanon_vorschlaege/k10_werkstatt_betrieb.json` (erlaubter Weg nach `kanon.erweiterung`).

| Stufe | Teileherkunft | Kosten­faktor | Dauer­faktor | hält (Markttage) | beste Zustands­stufe | Wert­wirkung | Gewähr­leistung | Historien­beleg | offenlegungs­pflichtig |
|---|---|---|---|---|---|---|---|---|---|
| **Notlösung** | Dichtmittel, zweifelhaftes Gebrauchtteil, Einstellen statt Tauschen | **0,35** | 0,6 | **120** (60–180) | 3 | 25 % | **× 1,2** | nein | **ja** |
| **Gebrauchtteil** (Kanon: `standard`) | Teilehof, Schlachtfahrzeug, eigenes Lager | **1,00** | 1,0 | 600 (400–900) | 2 | 85 % | × 1,0 | ja | nein |
| **Nachbauteil** (neu in K10) | Teilehandel, freier Zubehörmarkt, Identteil | **1,25** | 1,0 | 1.000 (700–1.400) | 2 | 95 % | × 0,92 | ja | nein |
| **Neuteil** | Erstausrüster, Vertragslager, Bestellung mit Lieferzeit | **1,55** | 1,1 | 2.100 (1.500–3.000) | **1** | 110 % | **× 0,80** | ja | nein |

Die Kostenfaktoren 0,35 / 1,00 / 1,55 sind **BELEGT** aus K1 `reparatur.qualitaetsfaktor` und werden unverändert übernommen. Der Faktor **1,25 für `nachbau` ist SCHÄTZUNG** und steht in K1 nicht – **gegen K1 abzugleichen**.

**Die Haltbarkeiten sind die wichtigste Zahlenentscheidung des Kapitels**, und sie sind absichtlich an die Rechtsfenster gelegt (BELEGT aus R2 §2, in Markttagen gerechnet, weil ein Markttag einem echten Tag entspricht):

* **Beweislastumkehr: 12 Monate = 336 Markttage.** Innerhalb dieses Fensters muss der Händler beweisen, dass der Mangel beim Verkauf nicht da war – praktisch zahlt er.
* **Haftung: 24 Monate = 672 Markttage.**

Daraus folgt eine Reihe, die man als Spieler lernen kann:

* Die **Notlösung** hält 60 bis 180 Markttage. Sie fällt also **sicher innerhalb der Beweislast** aus. Wer sie in ein verkauftes Auto einbaut, hat die Reklamation eingeplant, ob er will oder nicht.
* Das **Gebrauchtteil** hält 400 bis 900 Markttage: meist jenseits der Beweislast, manchmal noch innerhalb der Haftung.
* Das **Nachbauteil** hält 700 bis 1.400: meist jenseits der Haftung.
* Das **Neuteil** hält 1.500 bis 3.000: sicher jenseits beider Fenster, dafür 55 Prozent teurer.

Das Prüfskript erzwingt diese Logik: Reicht die Notlösung über 336 Markttage hinaus, bricht `pruefe_teilequalitaeten` mit einem Fehler ab – denn dann verschwindet der ganze Zielkonflikt. Hält das Neuteil nicht länger als 672 Markttage, gibt es eine Warnung, weil es sich dann nie lohnt.

**Zustandsstufe 1 nach einem Neuteil** gilt ausdrücklich nur für **diese Baugruppe**, nicht für das Fahrzeug. K1 `reparatur.zielstufe_nach_reparatur` setzt für den Normalfall 2; die Stufe 1 je Baugruppe ist eine Ergänzung von K10.

### 3.4 Reparaturarten: 41 Einträge, 164 Kombinationen

Der Kanon nennt für jede der neun Baugruppen vier bis fünf `typische_maengel` – zusammen 41. K10 gibt **jedem einzelnen** eine Reparaturart mit vier Qualitätsstufen. Das Prüfskript meldet jeden Kanon-Mangel ohne Reparaturart als Fehler: Wer einen Mangel in den Kanon schreibt, muss auch sagen, wie man ihn behebt.

Die Kosten entstehen **nicht frei**, sondern aus K1:

```
teile_eur   = teile_basis_eur[bauteil]       × anteil_am_bauteilwert     × kosten_faktor[stufe]
arbeits_std = arbeitsstunden_stufe4[bauteil] × anteil_an_arbeitsstunden  × dauer_faktor[stufe]
kosten      = teile_eur + arbeits_std × stundensatz
```

`teile_basis_eur` und `arbeitsstunden_stufe4` kommen unverändert aus K1 `reparatur`. Die beiden Anteile sind die einzige Festlegung von K10: sie verteilen den Baugruppenwert auf die einzelnen Mängel. Der Prüfer rechnet jede der 164 Kombinationen nach und schlägt bei jeder Abweichung über 15 Cent an.

Ein Beispiel, vollständig durchgerechnet – Bremsscheiben mit Riefen (Baugruppe `bremsen`: 280 € Teile, 1,5 Stunden, Anteile 0,90 und 1,00):

| Stufe | Teile | Stunden | Lohn (55 €/h) | **gesamt** | hält | Folge |
|---|---|---|---|---|---|---|
| Notlösung | 88,20 € | 0,90 | 49,50 € | **137,70 €** | 120 MT | offenlegungspflichtig, Reklamationsrisiko × 1,2 |
| Gebrauchtteil | 252,00 € | 1,50 | 82,50 € | **334,50 €** | 600 MT | Zustandsstufe 2 |
| Nachbauteil | 315,00 € | 1,50 | 82,50 € | **397,50 €** | 1.000 MT | Zustandsstufe 2, Risiko × 0,92 |
| Neuteil | 390,60 € | 1,65 | 90,75 € | **481,35 €** | 2.100 MT | Zustandsstufe 1, Risiko × 0,80, Rechnungsbeleg |

Die Spanne von 138 bis 481 Euro bei **derselben** Arbeit ist die Entscheidung. Bei einem Auto für 3.500 Euro ist das Neuteil 13,8 Prozent des Verkaufspreises und damit unwirtschaftlich; bei einem für 25.000 Euro sind es 1,9 Prozent und das Argument im Verkaufsgespräch (K2).

Von den 41 Reparaturarten sind **15 HU-relevant** und **9 per Smart Repair** machbar. Die Baugruppen erben ihre Prüfstufe aus dem Kanon: ein Ölverlust am Motor ist erst ab `technikpruefung` sichtbar, Rost am Radlauf schon bei der `sichtpruefung`. Das verbindet dieses Kapitel mit K9 (Einkauf und Inspektion) – was man vor dem Kauf nicht gesehen hat, bezahlt man hier.

### 3.5 Pfusch und Spätfolgen

Die Notlösung ist erlaubt, billig und manchmal richtig: ein Auto für 1.800 Euro mit einer 480-Euro-Reparatur ist wirtschaftlich tot. Sie ist aber **nie versteckt**. Beim Auswählen steht neben dem Preis:

```
Notlösung · 138 €  ·  hält voraussichtlich 120 Markttage
                      Beweislast läuft 336 · Haftung 672
                      offenlegungspflichtig
```

Daraus folgen sechs Regeln:

1. **Fällt die Notlösung innerhalb der Beweislast aus, zahlt der Betrieb** – ohne Beweisführung. Kanon-Ereignis `gewaehrleistungsfall_geprueft` hat dafür den Parameter `innerhalb_beweislast`.
2. **K1 setzt zwei Zuschläge, und beide greifen:** `reparatur.notloesung_reklamationszuschlag` 0,2 und `gewaehrleistung.risikofaktor.je_notloesung` 0,2.
3. **Eine Notlösung an einem Technikbauteil ist offenlegungspflichtig.** Wer sie verschweigt, begeht eine Täuschung (`eigene_taeuschung_begangen`), keine Sparmaßnahme. Der Unterschied ist der ganze Punkt von F6.
4. **Die Gewichtung folgt der Streitstatistik, nicht der Schlagzeile.** R2 §18: technische Mängel **1.382 von 1.666** Fällen, Unfallschaden an zweiter Stelle, falscher Kilometerstand **26 von 1.980** (≈ 1,3 Prozent). Also trägt dieser Block das Reklamationsrisiko – nicht der viel diskutierte Tachobetrug. K1 `gewaehrleistung.reklamationsgewicht` setzt dieselbe Verteilung (Technik 0,70, Unfall 0,18, km-Stand 0,02, Sonstiges 0,10).
5. **Niemand im Betrieb trägt Pfusch gern mit.** `pfusch_angeordnet` ist mit zwei Stufen der stärkste negative Zufriedenheitsfaktor (Abschnitt 6.7). Handwerker kündigen deswegen.
6. **Die Leitplanke bleibt:** Ehrlichkeit darf nie der schwerere Weg sein. Über 50 Verkäufe gerechnet muss die Standardqualität besser abschneiden als die Notlösung. Das ist mit `tools/preissim.py` zu prüfen und steht als offener Punkt in Abschnitt 18 – **noch nicht geprüft**.

Die Ereignisfolge ist vollständig im Kanon abbildbar: `notloesung_eingebaut` → `fahrzeug_verkauft` → **`pfusch_aufgefallen`** (neu in K10) → `reklamation_eingegangen` → `gewaehrleistungsfall_geprueft` → `reklamation_bearbeitet`.

**Warum der Zeitpunkt deterministisch sein muss:** Die Haltbarkeit ist eine Zahl, die der Spieler vor der Entscheidung gesehen hat. Sie ergibt sich aus Seed, Qualitätsstufe, Baugruppe und Fahrzeugalter – nicht aus einem Würfel beim Verkauf. Sonst wäre die Notlösung ein Glücksspiel, und das verbietet die Leitplanke.

### 3.6 Smart Repair

Der Kanon führt `smart_repair` als Aufgabe der Rolle `aufbereiter`. K10 macht daraus fünf Schritte: Lackkorrektur (320 €), Delle drücken (180 €), Kratzer punktuell lackieren (220 €), Scheinwerfer aufbereiten (90 €), Sitz beim Sattler (260 €). R2 §13 belegt die Richtung – „Zusätze wie Himmel, Lackkorrektur und Geruch mehrere Hundert Euro extra" –, die Einzelpreise sind **SCHÄTZUNG**.

**Der Grundsatz in einem Satz:** Smart Repair hebt den Eindruck, nicht die Technik – und sie hebt **nie** die Offenlegungspflicht.

Vier Grenzen, drei davon belegt:

* An einem **Unfallschaden** ändert Smart Repair nichts: R2 §20.3 setzt `unfall_nicht_behebbar` auf wahr, der Wertabschlag ist dauerhaft (BGH, R2 Quelle 9 und 10).
* Ab **Reparaturkosten über 750 Euro** gilt ein Unfall als offenbarungspflichtig (K1 `historie.unfall_deklariert.bagatellgrenze_reparaturkosten_eur`; der Grenzwert ist in R2 ausdrücklich als Schätzung gekennzeichnet, weil er von Art und Kosten abhängt).
* Ein **Pauschalhinweis im Vertrag genügt nicht** (BELEGT, R2 Quelle 11; K1 setzt `pauschalhinweis_wirkt` auf falsch).
* Die Prüfstufen `vollcheck` und `gutachten` zeigen Smart Repair **zuverlässig** an – Lackschichtdicke und Farbton. Damit ist sie bei kundigen Käufern kein Versteck, sondern ein Argument: „nachgearbeitet, hier ist die Rechnung".

### 3.7 HU-Vorbereitung

**Rund jedes fünfte Fahrzeug fällt durch.** TÜV-Report 2026: 9,5 Millionen Untersuchungen, **66,1 Prozent mängelfrei**, 0,5 Prozent verkehrsunsicher, Durchfallquote (erhebliche Mängel) **20 bis 21,5 Prozent** (BELEGT, R2 §6, Quellen 32 und 33). Ein Fahrzeug ohne frische Plakette ist ein Risiko, keine Formalie.

Die Zahlen kommen vollständig aus K1 `hu`; der Prüfer vergleicht jede einzelne:

| Größe | Wert | Herkunft |
|---|---|---|
| HU inkl. AU | **163 €** (143–170 €) | BELEGT, R2 §6 (zitierter Bundesdurchschnitt) |
| Nachprüfung | **20 €** | BELEGT |
| Dauer | 1 Markttag | SCHÄTZUNG: 30 Minuten Prüfzeit plus Weg und Warten |
| Intervall | 24 Monate | BELEGT |
| Durchfallquote im Mittel | **20 %** | BELEGT |
| … nach Zustandsstufe 1/2/3/4/5 | 1 / 5 / 20 / 55 / 95 % | Mittelwert belegt, Staffelung SCHÄTZUNG |
| Nachbesserung pauschal | 280 € | SCHÄTZUNG |
| Ort | Prüfstelle Grauthal | Kanon-Ort `pruefstelle_grauthal` |

**Die Vorbereitung ist die Entscheidung.** Am Diagnoseplatz, durch den Werkstattmeister, 1,5 Stunden, **83 Euro** eigene Kosten. Sie prüft und behebt die 14 Mängel, an denen eine HU am häufigsten scheitert – Bremsen, Reifen, Fahrwerk, Leitungen, Fehlerspeicher, austretende Flüssigkeiten. Wirkung: **der Zustand wird für die Durchfallquote um eine Stufe besser gerechnet.** Ein Fahrzeug der Stufe 4 fällt dann wie Stufe 3 durch, also mit 20 statt 55 Prozent.

Die Rechnung für ein Fahrzeug der Zustandsstufe 4:

```
ohne Vorbereitung:  0,55 × (163 € Wiedervorführung + 20 € Nachprüfung + 280 € Nachbesserung + 3 Standtage)
mit Vorbereitung:    83 € + 0,20 × dasselbe
```

Bei 25 Euro Standkosten je Markttag sind die drei Standtage weitere 75 Euro. Der Erwartungswert spricht klar für die Vorbereitung – aber nur bei schlechten Fahrzeugen. Bei Zustandsstufe 2 (5 Prozent Durchfallquote) sind die 83 Euro verschenkt. **Genau das ist die Entscheidung**, und der Spieler sieht die Quote vorher.

**Ein Mangel widersteht der Vorbereitung:** durchgerosteter Unterboden an tragenden Teilen (`karosserie_rost_unterboden`). Er muss repariert werden, oder das Fahrzeug geht an den Großhandel. Das Prüfskript erzwingt, dass es mindestens einen solchen Mangel gibt – ohne ihn wäre die HU keine Entscheidung mehr, sondern eine Pflichtausgabe.

### 3.8 Teilebeschaffung und Lager

Die Lieferzeit ist der versteckte Kostenblock: Sie kostet keine Arbeitsstunde, aber Standtage.

| Herkunft | Lieferzeit (MT) | Preis­faktor | nicht lieferbar | verfügbar ab | Ort |
|---|---|---|---|---|---|
| eigenes Lager | **0** | 1,00 | 0 % | Teileregal | `teilelager_dornegg` |
| Teilehof, gebraucht | 1–4 | 1,00 | 12 % | Start | `teilehof_grasnick` |
| Teilehandel, Nachbau | 1–2 | 1,25 | 3 % | Start | – |
| Erstausrüster, neu | 2–7 | 1,55 | 5 % | Start | – |
| Sonderteil | **8–20** | 2,20 | **35 %** | Start | – |
| Teileposten ersteigert | 3–10 | **0,55** | 0 % | Teilelager-Raum | `auktionshalle_lindhafen` |

Alle Lieferzeiten und Quoten sind **SCHÄTZUNG**; belegt ist nur die Richtung über das Kanon-Ereignis `teil_nicht_lieferbar`, das die drei Auswege selbst nennt: **Notlösung, warten oder mit Mangel verkaufen**.

Zwei Entscheidungen hängen daran:

* **Das Lager.** Ein Teileregal (2.400 €) spart einen Markttag, ein Lagerraum (18.500 €) spart zwei. Dafür bindet er Kapital: Der Lagerwert wird mit **7,5 Prozent je Marktjahr** verzinst (K1 `standkosten.finanzierungszins_jahr`; dort SCHÄTZUNG). Ein Lager von 15.000 Euro kostet damit rund **94 Euro je Marktmonat** – der Preis dafür, dass kein Fahrzeug auf ein Teil wartet.
* **Der Teileposten.** 45 Prozent billiger, aber man kauft, was im Posten ist, nicht was man braucht (Kanon-Ereignis `teileposten_gekauft`). Das ist ein echter Zielkonflikt mit den Lagerkosten – und die Verbindung zur Auktion in K9.

Beim Sonderteil ist die Nichtverfügbarkeit von 35 Prozent **kein verdeckter Würfel**: Sie folgt deterministisch aus Seed und Fahrzeugalter und ist vorab am Hinweis „Teilelage schwierig" erkennbar. Bei einem Fahrzeug über 15 Jahren weiß der Spieler das, bevor er kauft. Das ist dieselbe Gestaltungsregel wie bei den Betrugsarten (R2 §20.4: mindestens zwei vorab erkennbare Hinweise).

---

## 4. Aufbereitung

### 4.1 Eindruck, nicht Technik – und keine Klickarbeit

Zwei Grundsätze stehen über allem:

> **Politur ersetzt keinen Motor.** (KONZEPT.md §6.3)
> **Waschen ist eine Entscheidung, kein Minispiel.** (Befund 1, Abschnitt 2)

Der erste ist in K1 technisch abgesichert: `aufbereitung.beste_erreichbare_stufe` je Paket und ein Preisdeckel von **15 Prozent** (BELEGT: gepflegter Gebrauchtwagen erzielt laut zitierter ADAC-Angabe bis 15 Prozent mehr, R2 Quelle 78). Das Prüfskript setzt den zweiten durch: Es prüft, dass kein Aufbereitungsschritt auf ein **Technikbauteil** wirkt, und dass jeder Schritt eine Rolle nennt, an die er delegierbar ist.

### 4.2 Die fünfzehn Schritte

| Schritt | Kosten | Std | Liege­tage | hebt | Standzeit | delegierbar ab | Platz |
|---|---|---|---|---|---|---|---|
| Außenwäsche | 45 € | 1,5 | – | Lack +1 | −2 MT | **Auszubildender** | Waschplatz |
| Innenreinigung | 135 € | 3,0 | – | Innenraum +1 | −3 MT | Auszubildender | Montageplatz |
| Politur | 120 € | 4,0 | – | Lack +1 | −4 MT | Aufbereiter | Halle |
| Felgen und Reifen | 40 € | 1,0 | – | Reifen +1 | −1 MT | Auszubildender | Waschplatz |
| Scheinwerfer aufbereiten | 90 € | 1,5 | – | Lack +1 | −1 MT | Aufbereiter | Halle |
| **Motorraumwäsche** | 60 € | 1,5 | – | – | −1 MT | Aufbereiter | Waschplatz |
| Geruchsbehandlung (Ozon) | 180 € | 1,0 | **1** | Innenraum +1 | −3 MT | Aufbereiter | Ozonplatz |
| Innenraum versiegeln | 150 € | 2,0 | – | Innenraum +1 | −2 MT | Aufbereiter | Halle |
| Dachhimmel reinigen | 250 € | 3,5 | – | Innenraum +1 | −1 MT | Aufbereiter | Halle |
| **Lackkorrektur (Smart Repair)** | 320 € | 4,0 | – | Lack +1 | −3 MT | Aufbereiter | Halle |
| Delle drücken (Smart Repair) | 180 € | 2,0 | – | Karosserie +1 | −2 MT | Aufbereiter | Halle |
| Kratzer punktuell lackieren | 220 € | 3,0 | – | Lack +1 | – | Aufbereiter | Halle |
| Sitz beim Sattler | 260 € | 0,5 | **3** | Innenraum +1 | – | Aufbereiter | – |
| **Unterboden konservieren** | 190 € | 2,5 | – | – | – | Mechaniker | Hebebühne |
| **Verkaufsfotos** | 0 € | 1,5 | – | – | −3 MT | Aufbereiter | Fotoplatz |

Belegt sind drei Preise als Spanne (R2 §13, Quelle 76): Innen 100–165 €, Politur 80–165 €, Außen 220–275 €. Die übrigen sind SCHÄTZUNG. Für die **Dauern** gibt es in Deutschland **keine Quelle** – R2 §13 nennt das ausdrücklich als Lücke („nur abhängig von Umfang und Zustand"). Alle Arbeitsstunden sind also Schätzung, aber nicht frei: sie sind gegen die vier K1-Pakete kalibriert (Abschnitt 4.3).

**Vier Schritte haben einen Zielkonflikt**, und das ist der Grund, warum sie einzeln abwählbar sind:

* **Motorraumwäsche.** Ein frisch gewaschener Motorraum verdeckt Ölspuren. Kundige Käufer, Sachverständige und die Prüfstufen `vollcheck` und `gutachten` werten ihn als **Warnzeichen** und ziehen Vertrauen ab. Er ist der einzige Schritt im Premiumpaket, der gegen einen kundigen Käufer arbeitet.
* **Unterboden konservieren.** Frischer Unterbodenschutz hält Rost auf – und verdeckt ihn genauso. Ein Gutachter bewertet eine frisch schwarz gespritzte Bodengruppe als Warnzeichen.
* **Lackkorrektur.** Hebt den Eindruck, ersetzt keine Instandsetzung, ändert nichts an der Offenlegungspflicht (Abschnitt 3.6).
* **Verkaufsfotos.** Wirken auf **Anfragen, nicht auf den Wert** – so steht es im Kanon-Ereignis `fotos_erstellt` selbst. Schöne Bilder zu einem schlecht aufbereiteten Auto erzeugen Besichtigungen, die nichts werden, und kosten Zeit. Eigene Arbeit kostet nur 1,5 Stunden; der Dienstleister kostet 60 Euro (BELEGT aus K1 `nebenkosten.fotos_dienstleister_eur`).

### 4.3 Die vier Pakete – und wie sie K1 treffen

K1 `aufbereitung.umfang` gibt vier Pakete mit Kosten und Dauer vor. K10 rechnet sie aus den Einzelschritten **nach**, nach einer Formel, die den Unterschied zwischen Arbeitszeit und Durchlaufzeit sichtbar macht:

```
dauer_markttage = aufrunden(arbeitsstunden / 6,5) + liegezeit_markttage + wartezeit
```

6,5 sind die produktiven Stunden eines Aufbereiters je Markttag. Die **Wartezeit** ist der Rest – und genau das ist die Erklärung für eine belegte Lücke: R2 §16 löst den Widerspruch W4 damit auf, dass **Bestandsdauer = Inseratsdauer + Aufbereitungszeit** ist. Die Differenz von 16 bis 42 Tagen zwischen beiden Messungen ist **nicht** Arbeitszeit, sondern Warten auf Kapazität.

| Paket | Schritte | Kosten | **K1** | Abw. | Std | Arbeit | Liege | Warten | **Dauer** | **K1** |
|---|---|---|---|---|---|---|---|---|---|---|
| keine | – | 0 € | 0 € | – | 0 | 0 | 0 | 0 | **0 MT** | 0 MT |
| basis | Wäsche, Innen | **180 €** | 180 € | **0,0 %** | 4,5 | 1 | 0 | 2 | **3 MT** | 3 MT |
| standard | + Politur, Felgen, Scheinwerfer | **430 €** | 450 € | **−4,4 %** | 11,0 | 2 | 0 | 5 | **7 MT** | 7 MT |
| premium | + Motorraum, Ozon, Versiegelung | **820 €** | 820 € | **0,0 %** | 15,5 | 3 | 1 | 8 | **12 MT** | 12 MT |

**Alle drei Dauern treffen K1 genau**, zwei der drei Kosten ebenfalls. Der Prüfer erlaubt bei den Kosten 15 Prozent Toleranz und bei den Dauern **keine**. Das ist nicht Zufall, sondern das Ergebnis: Die Schätzungen für die Arbeitsstunden wurden so gewählt, dass die Formel die belegten K1-Werte reproduziert. Damit ist die Formel überprüfbar statt dekorativ.

Zu lesen ist die Tabelle so: Das Premiumpaket kostet 15,5 Arbeitsstunden – aber **12 Markttage**, weil 8 davon Warten sind. Wer eine zweite Bühne hat, verkürzt das. Und je 2,5 gesparte Markttage ist ein Lagerumschlag mehr im Jahr.

### 4.4 Der Zielkonflikt mit Zahlen

K1 `aufbereitung.unwirtschaftlich_ab_kostenanteil` setzt **12 Prozent** des Marktwerts als Grenze. Daraus ergibt sich eine Tabelle, die das Spiel vor der Entscheidung zeigt:

| Marktwert | basis 180 € | standard 430 € | premium 820 € |
|---|---|---|---|
| 2.000 € | 9,0 % | **21,5 %** | **41,0 %** |
| 4.000 € | 4,5 % | 10,8 % | **20,5 %** |
| 8.000 € | 2,3 % | 5,4 % | 10,3 % |
| 18.000 € | 1,0 % | 2,4 % | 4,6 % |
| 35.000 € | 0,5 % | 1,2 % | 2,3 % |

Beim 2.000-Euro-Auto ist schon das Standardpaket ein Verlust. Beim 35.000-Euro-Auto ist das Premiumpaket fast gratis – und hebt den Preis um bis zu 15 Prozent, also bis zu 5.250 Euro. **Das ist die ganze Entscheidung**, und sie ist bei jedem Fahrzeug eine andere. Dazu kommt die zweite Seite: Das Premiumpaket kostet 12 Markttage, spart aber nur rund 12 Markttage Standzeit. Netto also null – der Gewinn liegt allein im Preis, nicht in der Zeit. Beim Basispaket ist es umgekehrt: 3 Markttage Aufwand gegen 5 Markttage gespart.

Die Aufbereitung ist ausdrücklich **delegierbar ab der ersten Stunde**: Außenwäsche, Innenreinigung und Felgen stehen in der Spalte „delegierbar ab" beim **Auszubildenden** – der niedrigsten Rolle. Das ist die Verbindung zu Abschnitt 7.

---

## 5. Mitarbeiter

### 5.1 Rollen, Gehälter und Vollkosten

Die acht Rollen stehen im Kanon, mit Aufgaben, Wirkung und `historie_quelle`. K10 fügt die Zahlen hinzu. Die Spalte **K1** ist der verbindliche Wert aus `preismodell.json`; die Spanne ist der Korridor, in dem er liegen muss, und der Prüfer vergleicht sie gegen die Größenordnungen aus R2 §15.

| Rolle | Spanne €/Monat | **K1** | +22 % AG | Std/Woche | Urlaub | Krank | prod. Std/MT | Belegstärke |
|---|---|---|---|---|---|---|---|---|
| Verkäufer (Fixum) | 1.800–2.600 | 2.100 | **2.562** | 40 | 24 | 6 | 6,0 | belegt, 2 Widersprüche |
| Einkäufer | 3.000–4.200 | 3.600 | **4.392** | 40 | 24 | 6 | 6,0 | **keine Quelle** |
| Werkstattmeister | 3.100–4.300 | 3.600 | **4.392** | 40 | 30 | 7 | 4,0 | belegt, 1 Widerspruch |
| Mechaniker | 2.800–4.000 | 3.100 | **3.782** | 38 | 28 | 8 | 6,0 | belegt, unsicher |
| Aufbereiter | 2.783–4.302 | 2.900 | **3.538** | 38 | 28 | 8 | 6,5 | **am besten belegt** |
| Buchhaltung | 3.000–4.000 | 3.300 | **4.026** | 30 | 24 | 6 | 5,0 | keine Quelle |
| Auszubildender | 900–1.300 | 1.150 | **1.403** | 38 | 30 | 12 | 4,0 | keine Quelle |
| Hofleitung | 3.200–4.600 | 3.400 | **4.148** | 45 | 30 | 5 | 4,0 | keine Quelle |

**Was belegt ist und was nicht**, ehrlich aufgeschlüsselt:

* **Aufbereiter: 2.783 bis 4.302 €/Monat**, Einstieg 2.783 bis 3.522 € (R2 §15, Quelle 87, Belegstufe B). Das ist die einzige Rolle mit einer klaren, direkt verwendbaren Monatsspanne. K1 setzt 2.900 € – knapp über dem Einstieg.
* **Verkäufer: Widerspruch W8.** Bundesweit rund **48.700 €/Jahr** (41.200–58.700), abweichend rund **62.072 €** – Faktor 1,27 Unterschied. Dazu **Widerspruch W9** beim Modell: eine Branchenbefragung nennt je 50 Prozent Fixum und Erfolgsanteil, eine andere Quelle ein Fixum von nur 10 bis 25 Prozent. K1 folgt der 50/50-Angabe: 2.100 € Fixum plus **10 Prozent des Rohertrags**, mindestens 100 € je Fahrzeug (eine Schulungsunterlage nennt 150 €/Gebrauchtwagen, R2 Quelle 94). Der Mindestlohn gilt auch dann, wenn das Fixum allein darunter liegt (R2 Quelle 93).
* **Werkstattmeister: Widerspruch W10.** Kfz-Meister Berlin rund **42.700 €/Jahr** (35.100–51.400), das sind 3.558 €/Monat; abweichend **5.177 €/Monat** ≈ 62.000 €/Jahr. K1 setzt 3.600 € und liegt damit auf dem belegten Mittelwert.
* **Mechaniker: belegt, aber unsicher.** Tarif 20 bis 24 €/Stunde, in R2 ausdrücklich als „Tabellenauszug schwer lesbar, unsicher" gekennzeichnet (Quelle 88). Bei 167 Stunden im Monat wären das **3.340 bis 4.008 €**. **K1 setzt 3.100 € und liegt damit unter dem unteren Tarifrand** – gegen K1 abzugleichen (Abschnitt 18). Die Tarifbindung gilt ohnehin nur bei Verbands- oder Gewerkschaftszugehörigkeit.
* **Einkäufer und Buchhaltung: Lücke.** R2 §15 sagt es selbst: „Für Einkäufer und Buchhaltung wurden keine Gehaltsquellen gefunden." Die Schätzung dort lautet Einkäufer analog Verkäufer-Fixum plus Erfolgsanteil, Buchhaltung 3.200–4.000 €.
* **Auszubildender und Hofleitung: keine Quelle in R1 bis R12.** Der Kanon sagt nur „Ausbildungsvergütung, niedrigste Stufe" und „Monatsgehalt, höchste Stufe".
* **Arbeitgeberaufschlag 22 Prozent: SCHÄTZUNG** (R2 §20.3). Er deckt Sozialabgaben, Berufsgenossenschaft und Umlagen; deshalb stehen diese Posten **nicht** zusätzlich in den laufenden Kosten.

**Die Gegenprobe:** Im Mittel kosten die acht Rollen **42.364 € je Mitarbeiter und Marktjahr**. Belegt sind rund **55.000 €** (R2 Quelle 90) – wir liegen bei 77 Prozent. Das passt, weil der Durchschnitt hier den Auszubildenden mit 1.403 € mitzählt, den die Branchenkennzahl nicht enthält. Ohne ihn wären es 48.300 €, also 88 Prozent. Der Prüfer gibt eine Warnung, wenn der Wert unter 50 oder über 120 Prozent rutscht.

**Die zweite Gegenprobe, und sie ist die wichtigere:** R2 Quelle 90 belegt, dass Personalkosten **57 Prozent des Rohertrags** ausmachen (in Karosserie- und Lackbetrieben). K1 führt das als `warnschwelle_personalkosten_anteil_rohertrag` – wird sie überschritten, warnt die Buchhaltung. Das ist die früheste Warnung vor dem Überwachsen, lange vor der Liquiditätskrise.

### 5.2 Einstellung und Bewerbungsgespräch

Das Bewerbungsgespräch ist **kein Würfelwurf und kein Rätsel**. Der Lebenslauf ist eine Arbeitshistorie derselben Art, die der eigene Betrieb schreibt – man kann sie lesen, prüfen und auf Widersprüche abklopfen, genau wie eine Fahrzeughistorie. Das ist die inhaltliche Brücke zum Alleinstellungsmerkmal des Spiels (KONZEPT.md §6.1).

Unterlagen: Arbeitshistorie der letzten Stelle (Vorgänge, Baugruppen, Nacharbeitsquote), Gehaltswunsch, Erfahrungsjahre, Zeugnis mit Lücken.

| Frage | deckt auf | zuverlässig |
|---|---|---|
| „Was war in dieser Lücke?" | Krankheit, Kündigung oder geschönte Angabe – dieselbe Mechanik wie `historienluecke_gefunden` beim Fahrzeug | nein |
| „Wie oft musste nachgearbeitet werden?" | die Nacharbeitsquote der letzten Stelle | nein |
| „Was war Ihr teuerster Fehler?" | ob er Fehler einräumt – der beste Hinweis auf die spätere Fehlerquote | nein |
| **Probearbeit anbieten** | alles – kostet aber einen halben Markttag und 70 Euro | **ja** |

**Die Regel ist dieselbe wie bei den Betrugsarten** (R2 §20.4, verbindliche Gestaltungsregel): Jede Bewerbereigenschaft, die später Geld kostet, ist im Gespräch durch **mindestens zwei Hinweise** erkennbar und durch **eine Prüfung** zuverlässig aufzudecken. Der Reiz ist Menschenkenntnis, nicht Glück.

Je Ausschreibung kommen **1 bis 4 Bewerber** (SCHÄTZUNG). Die Zahl hängt am Ruf in der Branche (Kanon `reputationsachsen.branche`) und am Gehaltsangebot: unter dem unteren Rand der Spanne kommt höchstens einer. Ein begeisterter Mitarbeiter empfiehlt Bewerber – das ist die einzige Möglichkeit, an jemanden über Fertigkeitsstufe 3 zu kommen.

Die **Einarbeitung dauert 14 Markttage** (SCHÄTZUNG; der Kanon verlangt im Ereignis `mitarbeiter_eingearbeitet` eine Dauer, nennt aber keine). Während dieser Zeit zählt der Beitrag zu 50 Prozent und die Fehlerwahrscheinlichkeit ist **verdoppelt**. Wer in der Einarbeitung einen erfahrenen Kollegen an denselben Platz stellt, bekommt eine Zufriedenheitsstufe – und weniger Fehler.

### 5.3 Entwicklung ausschließlich aus der Arbeitshistorie

Das ist die Vorgabe aus KONZEPT.md §6.6, und sie wird hier wörtlich genommen. Der Kanon sagt es im Ereignis `arbeitsvorgang_verbucht` selbst: **„die einzige Quelle für Fertigkeiten"**.

* **Keine Stufenpunkte. Keine Verteilung im Menü. Kein Kauf von Fertigkeiten.**
* Fünf Stufen, Schwellen bei **0 / 25 / 80 / 200 / 450** anrechenbaren Vorgängen (SCHÄTZUNG).
* Angerechnet wird nur, was `zaehlt_fuer_fertigkeit` trägt, **höchstens ein Vorgang je Fahrzeug und Baugruppe** – dasselbe Rad zehnmal abzuschrauben zählt einmal – und **höchstens 6 Vorgänge je Mitarbeiter und Markttag**.
* **Gütetor gegen Nutzungs-Grind.** R9 nennt beim Mechanismus M06 („Fertigkeit wächst durch Nutzung") ausdrücklich das Risiko: absichtliches Wiederholen ohne Sinn. Darum verlangt jede Stufe zusätzlich eine Nacharbeitsquote unter 25 / 15 / 8 / 4 Prozent **und** mindestens 2 / 4 / 6 / 8 verschiedene Baugruppen in der Historie.
* **Kein Verfall.** Fertigkeiten fallen nie zurück (R8 §H: Rückschläge dürfen Fortschritt verlangsamen, nie löschen). Sichtbar ist die **Verlaufskurve der letzten 20 Vorgänge** (R9 M11), nicht ein Punktstand.
* **Anzeige als Lebenslauf, nicht als Zahl** (R9 M08): „142 Transporter bewertet, davon 11 Fehlkäufe". Die Stufe wird daraus abgeleitet und steht klein daneben.

**Der Deckel, und er ist eine Leitplanke:** Kein Mitarbeiter wird in einem Bereich besser als **90 Prozent des Bestwerts des Spielers**. R9 begründet das bei M42 so klar, dass es hier nur zitiert werden muss: „KI-Mitarbeiter, der besser verkauft als der Spieler, nimmt das Spiel weg." Der Prüfer erzwingt einen Wert zwischen 0 und 1.

Fähigkeitsachsen je Rolle (drei bis vier), jede mit den Kanon-Ereignissen, aus denen sie wächst:

| Rolle | Achsen |
|---|---|
| Verkäufer | Abschlussquote · erzielter Preis gegen Marktwert · Treffer bei der Fahrzeugauswahl |
| Einkäufer | Schätzgenauigkeit · Auktionsdisziplin · Standzeit der selbst gekauften Fahrzeuge |
| Werkstattmeister | Anteil bestätigter Diagnosen · mittlere Durchlaufzeit · Nacharbeitsquote nach Freigabe · HU-Bestandsquote |
| Mechaniker | Aufträge ohne Nacharbeit · Stunden gegen Vorgabezeit · Fehlerquote |
| Aufbereiter | Aufbereitungen unter drei Markttagen · Eindruckshebung je Euro · Anfragen je Inserat |
| Buchhaltung | Monatsabschlüsse ohne Fehler · Vorlauf der Liquiditätswarnung · Anteil eingegangener Forderungen |
| Auszubildender | anrechenbare Vorgänge · Aufbereitungen ohne Nacharbeit · verschiedene Baugruppen |
| Hofleitung | Bestandsmischung und Standzeit · Markttage ohne Eingriff des Inhabers · mittlere Stimmung |

Der Prüfer vergleicht jedes `waechst_aus` gegen die Kanon-Ereignisse. Eine Fähigkeit, die aus keinem Ereignis wächst, ist nicht nachvollziehbar und damit ein Fehler.

### 5.4 Was sie selbständig entscheiden dürfen

Delegation ohne Rahmen ist Kontrollverlust, Delegation mit Rahmen ist Entlastung. Jede Rolle hat beides: was sie allein darf und was sie ausdrücklich nicht darf. Der Prüfer erzwingt beide Listen – eine Rolle ohne Grenze ist ein Fehler.

| Rolle | darf selbständig | darf nicht |
|---|---|---|
| **Verkäufer** | Nachlass bis 3 % des Inseratspreises · Probefahrten vereinbaren · Zubehör bis 250 € zusagen | Gewährleistung verkürzen · Inzahlungnahme über 4.000 € allein bewerten · einen Mangel bewerten, den die Werkstatt nicht freigegeben hat |
| **Einkäufer** | bis zum gesetzten Limit bieten · Besichtigungen vereinbaren · Sicht- und Probefahrtprüfung wählen | das Limit überschreiten · Gutachten über 299 € beauftragen · Import anstoßen |
| **Werkstattmeister** | Aufträge bis 800 € freigeben · HU anmelden und vorführen · Arbeitsplätze und Reihenfolge einteilen · Gebraucht- und Nachbauteil wählen | Neuteil über 1.500 € bestellen · **eine Notlösung einbauen** · Fremdwerkstatt über 600 € beauftragen |
| **Mechaniker** | Verschleißteile bis 400 € tauschen · Reihenfolge am eigenen Platz · Teile aus dem Lager entnehmen | Teil über 400 € bestellen · Notlösung ohne ausdrückliche Anweisung · an Hochvolt-Fahrzeugen ohne Zertifikat arbeiten |
| **Aufbereiter** | Paket basis und standard entscheiden · Fotos erstellen und Inseratsbilder tauschen · Reihenfolge wählen | Paket premium anstoßen · Lackierung beauftragen · **einen offenlegungspflichtigen Mangel überdecken** |
| **Buchhaltung** | Mahnungen bis Stufe 2 · Rechnungen bis 2.000 € freigeben · Differenzbesteuerung buchen | Steuererklärung ohne Lena Dornegg abgeben · Kredit anfragen · Rücklage auflösen |
| **Auszubildender** | Wäsche, Reifen, Bremsbeläge **unter Aufsicht** · Teile ein- und auslagern | ohne Aufsicht freigeben · allein an der Hebebühne arbeiten · eine Diagnose stellen |
| **Hofleitung** | im Monatsbudget einkaufen und verkaufen · Aufgaben verteilen · Urlaub genehmigen | **den Standort über die Kostendeckung hinaus führen** · Ausbau beschließen · einstellen oder entlassen |

Drei Grenzen sind keine Zahlenschrauben, sondern Leitplanken:

1. **Die Notlösung bleibt eine Entscheidung des Inhabers.** Kein Angestellter baut Pfusch ein, weil es gerade passt. Wer pfuschen will, muss es selbst anordnen – und dann sinkt die Zufriedenheit um zwei Stufen.
2. **Der Aufbereiter darf keinen offenlegungspflichtigen Mangel überdecken.** Smart Repair ist erlaubt, Vertuschung nicht. Die Grenze liegt beim Mitarbeiter, nicht erst beim Kunden.
3. **Die Hofleitung führt den Zweigbetrieb kostendeckend, nie gewinnbringend.** Das steht wörtlich im Kanon (`mitarbeiterrollen.hofleitung`) und folgt aus der Leitplanke „keine unendliche passive Geldquelle" (R9 §5.1 nennt „Verwalter, der ohne Aufsicht Gewinn macht" ausdrücklich unter „Was wir nicht bauen"). Ein Test prüft, dass diese Grenze in den Daten steht.

### 5.5 Welche Fehler sie machen

Elf Fehlerarten, jede mit fallender Wahrscheinlichkeit über die fünf Fertigkeitsstufen, einer Folge, einem erkennbaren Zeichen und einem Kanon-Ereignis. Alle Wahrscheinlichkeiten sind **SCHÄTZUNG**.

| Fehler | Rollen | Stufe 1 → 5 | Folge | erkennbar an |
|---|---|---|---|---|
| Falsches Teil bestellt | Mechaniker, Meister, Azubi | 14 → 1,2 % | 2–7 MT Zeit | Teil passt beim Einbau nicht |
| **Nacharbeit nötig** | Mechaniker, Azubi, Aufbereiter | **22 → 1,8 %** | 40–320 €, 1–3 MT | Qualitätsfreigabe fällt durch – ohne Meister fällt es erst dem Kunden auf |
| **Diagnose daneben** | Meister, Mechaniker | **30 → 3 %** | 80–900 € | Mangel ist nach der Reparatur noch da |
| Lackschaden beim Arbeiten | Mechaniker, Azubi, Aufbereiter | 10 → 0,6 % | 120–420 € | neuer Kratzer, der auf keinem Eingangsfoto war |
| Klarlack durchgeschliffen | Aufbereiter, Azubi | 16 → 0,5 % | 220–600 € | matte Stelle an Kante oder Sicke |
| Papiere unvollständig | Buchhaltung, Verkäufer, Hofleitung | 18 → 1,2 % | Ruf und 1–5 MT | Übergabe stockt, Kunde kommt zweimal |
| Abrechnungsfehler Differenzbesteuerung | Buchhaltung | 20 → 0,8 % | 60–1.400 €, Ruf bei Behörden | Monatsabschluss zählt Fehler mit |
| **Zu teuer eingekauft** | Einkäufer | **28 → 2 %** | 200–2.200 € | Schätzabweichung wird beim Verkauf aufgelöst |
| Zu viel Nachlass gegeben | Verkäufer | 26 → 2 % | 150–1.100 € | Rohertrag unter dem Zielband |
| **Mangel nicht offengelegt** | Verkäufer, Hofleitung | 12 → 0,5 % | 0–2.600 €, Ruf | Reklamation nach dem Verkauf |
| Termin vergessen | Verkäufer, Meister, Hofleitung, Buchhaltung | 15 → 1 % | Ruf, 1–3 MT | Kunde oder Prüfstelle wartet |

**Der Grundsatz dahinter** (R8 §H): Jeder Rückschlag braucht eine Ursache, die der Spieler vorher hätte sehen können. Darum hat jede Fehlerart ein Feld `erkennbar_an`, und der Prüfer erzwingt es. Die Ursachen sind immer eine von vier: Fertigkeitsstufe, Stimmung, fehlender passender Arbeitsplatz, laufende Einarbeitung. Alle vier sind sichtbar, bevor man die Aufgabe zuweist. Die Schnittstelle `mitarbeiterfehlerrisiko` gibt sie aus.

**Ein Fehler ist besonders**, und deshalb steht er mit einem Hinweis in den Daten: „Mangel nicht offengelegt" entsteht **nur**, wenn der Spieler eine Aufgabe delegiert hat, deren Offenlegungsrahmen er nicht gesetzt hat. Wer den Rahmen setzt, bekommt diesen Fehler nicht. Die Haftung trägt dabei immer der Betrieb, nie der Angestellte – das ist die ehrliche Abbildung.

**Eingangsfotos lohnen sich zweimal:** Sie wirken auf Anfragen (Abschnitt 4.2) und sie sind der Beweis, dass der Kratzer an der Tür vorher nicht da war. Das ist keine Regel, die irgendwo steht – es ist eine, die sich aus zwei bestehenden Regeln ergibt. Genau solche Verbindungen sind der Grund, Systeme statt Listen zu bauen.

### 5.6 Arbeitszeit, Urlaub, Krankheit, Kündigung

* **Arbeitszeit:** 30 bis 45 Stunden je Woche je Rolle. Produktiv davon sind 4,0 bis 6,5 Stunden je Markttag; der Rest ist Rüstzeit, Absprache und Weg. Das Ereignis `arbeitszeit_verbucht` (neu in K10) trennt produktiv, unproduktiv und Überstunden – daraus entsteht die Statistik `produktivitaetsquote`.
* **Urlaub:** 24 bis 30 Tage je Marktjahr. Der Prüfer warnt unter 24, weil das der gesetzliche Mindesturlaub bei Sechstagewoche ist (Bundesurlaubsgesetz – in R1 bis R12 **nicht belegt**, als Allgemeinwissen gesetzt, **kein Rechtsrat**). Urlaub kostet Kapazität und erhält die Stimmung; Kanon-Ereignis `urlaub_genehmigt` sagt das selbst.
* **Krankheit:** 5 bis 12 Tage Erwartungswert je Marktjahr, beim Auszubildenden am höchsten (SCHÄTZUNG). Das neue Ereignis `krankmeldung_eingegangen` nennt die betroffenen Aufträge, damit der Spieler umplanen kann. **Wer keinen Ersatztermin erzwingt und keinen Auftrag umschiebt, gewinnt eine Zufriedenheitsstufe** – die einzige Stelle im Kapitel, an der Nachsicht sich direkt rechnet.
* **Kündigung:** Frist **28 Markttage** in beide Richtungen, also ein Marktmonat (SCHÄTZUNG; keine Quelle, kein Rechtsrat). Von selbst kündigt jemand nach 28 Markttagen in der Stimmung „kündigungsbereit", nach einer gescheiterten Gehaltsverhandlung, nach 56 Markttagen offenem Konflikt oder nach dreimal in Folge angeordnetem Pfusch. Kündigt der Inhaber mehr als zweimal in einem Marktjahr, fällt der Ruf in der Branche – und damit kommen weniger Bewerber.

### 5.7 Zufriedenheit und Konflikte

Fünf Stimmungsstufen, von „begeistert" (Wert 5) bis „kündigungsbereit" (Wert 1). Die Wirkung ist an genau zwei Stellen spürbar, nie als Verbot:

| Stufe | Wirkung |
|---|---|
| begeistert | Fehlerwahrscheinlichkeit −20 %, eine produktive Stunde mehr je Markttag, empfiehlt Bewerber |
| zufrieden | Fehlerwahrscheinlichkeit −10 % |
| neutral | keine |
| unzufrieden | Fehlerwahrscheinlichkeit +25 %, eine produktive Stunde weniger, fordert Gehalt |
| kündigungsbereit | Fehlerwahrscheinlichkeit +50 %, kündigt innerhalb von 28 Markttagen |

Zwölf Faktoren bewegen sie. Die drei stärksten:

* **Gehalt im Markt** (±2 Stufen): unter dem unteren Rand der Spanne minus zwei, über dem oberen plus eine. Die Spannen sind belegt, die Stufenwirkung ist Schätzung.
* **Pfusch angeordnet** (−2 Stufen): der stärkste negative Einzelfaktor. Handwerker tragen angeordneten Pfusch nicht lange mit.
* **Gerechte Aufgabenverteilung** (±1 Stufe): Wer dauerhaft nur die unbeliebten Vorgänge bekommt – Waschen, Kehren, Reifen –, verliert eine Stufe; abwechselnde Zuteilung gewinnt eine. Begründet mit demselben Befund, der die Aufbereitung zur Entscheidung macht: Tätigkeit ohne Entscheidung hält niemanden.

Dazu Pausenraum, passender Arbeitsplatz, Überstunden, Urlaub, Fortbildung, begleitete Einarbeitung, Krankheit ohne Druck, offener Konflikt – und **Lob**. Lob ist absichtlich schwach und gedeckelt: höchstens einmal je Mitarbeiter und Marktmonat wirksam. R3 §7 Nr. 2 warnt vor Überrechtfertigung; Lob, das zur Währung wird, verdrängt die eigene Motivation.

**Fünf Konflikte**, jeder mit benannter Ursache und mindestens zwei Lösungen. Der Prüfer erzwingt die Lösung: ein Konflikt ohne Ausweg ist kein Spielelement, sondern Schaden.

| Konflikt | Beteiligte | Ursache | Lösungen |
|---|---|---|---|
| Zuständigkeit doppelt | Meister, Mechaniker | derselbe Auftrag zweimal zugewiesen | schriftlich festlegen · Auftragsbrett statt Zuruf |
| **Pfusch gegen Handwerksstolz** | Meister, Verkäufer | Verkauf will raus, Werkstatt will fertig machen | Freigabe erzwingen (Meister −2 Stufen) · fertigstellen (+2 bis 4 MT Standzeit) · Mangel offenlegen und Preis senken |
| Provision gegen Fixum | Verkäufer, Aufbereiter | der Verkäufer verdient am Rohertrag mit, der Aufbereiter nicht – obwohl seine Arbeit den Preis hebt | Erfolgsanteil auch für die Aufbereitung · Prämie je Fahrzeug unter drei Markttagen |
| Azubi als Hilfskraft | Azubi, Meister | er macht nur Wäsche und Reifen und lernt nichts | mindestens 4 verschiedene Baugruppen je Marktmonat · Fortbildung bewilligen |
| Urlaubssperre im Sommer | Aufbereiter, Mechaniker | beide wollen in der Cabrio-Saison frei | Aushilfe für zwei Wochen · Aufträge an Kessel · Saisonplanung im Vorquartal |

Der zweite ist der interessanteste, weil er den Spieler zwingt, zwischen zwei eigenen Zielen zu wählen – Standzeit gegen Qualität –, und weil beide Wege einen Preis haben. Der vierte ist der lehrreichste: Er entsteht **automatisch** aus dem Gütetor der Lernkurve. Wer den Auszubildenden nur waschen lässt, bekommt keinen Mechaniker, sondern eine Kündigung.

---

## 6. Delegation als Fortschrittsgefühl

Hier wird Befund 2 beantwortet: **3,1 Prozent** erreichen bei *Supermarket Simulator* den ersten Mitarbeiter. Unsere Zielquote ist **70 Prozent**. Der Prüfer schlägt an, wenn sie auf 3,1 Prozent oder darunter gesetzt wird – dann wäre nichts besser gemacht.

Der Grund für die Wand im Vorbild ist nicht Geheimnis, sondern Rechnung: Ein Mitarbeiter kostet dort vierstellig, und die erste Gelegenheit kommt in Spielstunde zehn. Unsere Antwort ist, die Delegation in **fünf Stufen** zu zerlegen, von denen die erste 60 Euro kostet und nichts bindet.

| Stufe | wann | Kosten | bindet | sichtbar als | Ereignis |
|---|---|---|---|---|---|
| **1 Fremdauftrag** | ab Markttag 1 | **60–480 €** | nichts | Das Auto ist zwei Tage weg und kommt fertig zurück | `fremdwerkstatt_beauftragt` |
| **2 Aushilfe halbtags** | ab Markttag 2 | **70 €/Markttag** | einen halben Markttag | Jemand steht am Waschplatz, während du im Gespräch bist | `aufgabe_delegiert` |
| **3 Festanstellung** | ab Rang kleinhaendler | 3.542–5.246 €/Monat | einen Monat Kündigungsfrist | Zweiter Name auf dem Hofschild, zweite Zeile im Lohnjournal | `mitarbeiter_eingestellt` |
| **4 Aufgabe dauerhaft** | nach dreimal Vormachen | 0 € | die Aufgabe verschwindet aus deiner Tagesliste | Die Aufgabe steht morgens nicht mehr auf deinem Zettel, sondern auf seinem | `aufgabe_delegiert` |
| **5 Hofleitung** | ab Rang spezialist | 4.148–5.612 €/Monat | einen Standort | Der erste Hof läuft ohne dich weiter – nur kostendeckend | `zweigbetrieb_eroeffnet` |

**Fünf Begründungen, warum das früher und greifbarer ist:**

1. **Stufe 1 braucht keinen Vertrag und keinen Menüpunkt.** Ein einzelner Auftrag geht an die Werkstatt Kessel gegenüber. Beide Figuren sind schon im Kanon: der Ort `werkstatt_kessel` und Bruno Kessel, „Kfz-Meister der Werkstatt gegenüber". Erreichbar in der ersten Viertelstunde, weil das erste geerbte Problemauto genau dafür da ist.
2. **Stufe 2 ist eine Person, aber keine Anstellung.** Jonas Wiegand, halbe Tage, 70 Euro, jederzeit beendbar. Der Kanon beschreibt ihn wörtlich als „Auszubildender, später Aufbereiter" – der Weg ist also angelegt, bevor dieses Kapitel ihn ausfüllt. Ziel: **vor Minute 50** (R10 §S.1 Punkt 2 nennt „Aushilfe vor Minute 50" ausdrücklich).
3. **Erst Stufe 3 ist eine Einstellung** – und sie trägt sich über die Werkstatt selbst. Die Rechnung steht in Abschnitt 12: Der Mechaniker kostet 3.782 Euro je Marktmonat und besetzt eine Hebebühne, die 7.000 Euro Deckungsbeitrag bringt. **Er verdient fast das Doppelte seiner Kosten.** Das ist kein Balancetrick, sondern folgt aus K1 `servicegeschaeft` – und es ist der Grund, warum die Einstellung sich nicht wie ein Risiko anfühlen muss.
4. **Stufe 4 ist ein Könnens-Nachweis, keine Menüoption.** Eine ganze Aufgabe geht erst dauerhaft über, nachdem der Spieler sie **dreimal selbst** gemacht hat (R9 M42 „Nachfolger einarbeiten"). Damit ist Delegation etwas, das man sich verdient, und der Moment hat Gewicht.
5. **Jede Delegation ist jederzeit zurücknehmbar** (`delegation_zurueckgenommen`). Niemand verliert den Zugriff auf eine Tätigkeit, die ihm Spaß macht. Das ist die Antwort auf R8 §Q3: Bedürfnisfrustration – das Gefühl, kontrolliert zu werden – sagt negative Folgen stärker vorher als Befriedigung die positiven.

**Der Erfolg dazu** heißt „Der erste Handgriff, den ein anderer macht", hat den Trigger `{"form": "ereignis", "ereignis": "aufgabe_delegiert", "anzahl": 1}` und eine Zielquote von 70 Prozent. Er ist der Einstiegserfolg dieses Kapitels. Messbar wird er nach Veröffentlichung mit demselben Verfahren, mit dem die 42 Vergleichsspiele gemessen wurden (R10 §S.3) – also keine Behauptung, sondern eine Wette mit Prüftermin.

---

## 7. Der Ausbau des Autohauses

### 7.1 Die Fläche ist die harte Grenze

Das Grundstück hat **46,0 × 34,0 m = 1.564 m²** (BELEGT aus `godot/daten/hof.json`). Darauf müssen Stellplätze, Fahrgassen, Gebäude, Waschplatz und Fotoplatz unterkommen. Die Fahrgasse bei 90-Grad-Aufstellung ist 6,00 m breit, die Einfahrt 7,00 m.

Die Stellplatzmaße sind ebenfalls belegt aus `hof.json`: Standard 2,50 × 5,00 m (12,5 m²), Ausstellung 2,75 × 5,50 m (15,1 m²), Transporter 3,00 × 6,50 m (19,5 m²), barrierefrei 3,50 × 5,00 m (17,5 m²). `hof.json` weist selbst darauf hin, dass Stellplatzmaße in Deutschland Ländersache sind (Garagenverordnungen) und die Werte vor dem Bau gegen die Landesbauordnung zu prüfen sind.

**Daraus folgt die wichtigste Rechnung des Ausbaus:** Auf 1.564 m² sind **31 Verkaufsplätze** unterzubringen – genau die Zahl, die `hof.json` mit vier Reihen vorsieht. K1 `fortschritt_referenz` verlangt aber **44** für Rang 7. Die Lücke von 13 Plätzen ist auf diesem Grundstück nicht zu schließen.

Die Antwort ist die teuerste Einzelentscheidung des Kapitels: **das Nachbargrundstück**. 620 m² für 98.000 Euro (158 €/m², SCHÄTZUNG; keine Quelle in R1 bis R12 nennt Grundstückspreise, aber der Kanon beschreibt Walbek ausdrücklich als Gewerbeviertel mit „günstige Flächen"). Damit wächst der Hof auf **2.184 m²**, und 44 Plätze plus fünfte Hebebühne passen.

Diese Stufe ist bewusst so gebaut, dass sie **wehtut**: 60 Spieltage Abwicklung, kein unmittelbarer Ertrag, und sie steht vor dem Rang, der sie braucht. Wer sie zu früh kauft, hat 98.000 Euro in Fläche gebunden, die leer liegt. Wer sie zu spät kauft, kommt nicht über 31 Plätze.

### 7.2 Vierzig Ausbaustufen

Die Stufen sind absichtlich klein. R10 Regel 15 verlangt „Ausbau in viele kleine Stufen statt wenige große", Zielwert Haltequote **über 75 Prozent je Stufe** (belegt aus dem Vergleich: *Gas Station Simulator* 67–85 Prozent gegen *TCG Card Shop* 33–61 Prozent). Darum sind die beiden Bestandsreihen aus `hof.json` in je zwei Stufen geteilt – 6 und 4 Plätze statt einmal 10.

Die ersten vier Stufen, die in der ersten Spielstunde erreichbar sein müssen:

| Stufe | Kosten | Tage | Fläche | sichtbar als |
|---|---|---|---|---|
| **Achter Ausstellungsplatz** | **180 €** | **1** | 15,1 m² | Eine frische weiße Markierung, und vorn stehen acht statt sieben Autos |
| Hofschild an der Straße | 900 € | 2 | 2,4 m² | Der eigene Name steht an der Straße, zwei Meter breit, beleuchtet |
| Aktenablage im Büro | 1.900 € | 2 | 6,0 m² innen | Ordner mit Fahrzeugnummern statt Schuhkarton auf dem Schreibtisch |
| Teileregal | 2.400 € | 2 | 18,0 m² innen | Ein Regal mit beschrifteten Teilen statt eines Haufens hinter der Garage |

**180 Euro und ein Tag.** Das ist die erste sichtbare Vergrößerung, und sie ist absichtlich billiger als eine Tankfüllung im Vorbild. R10 Regel 14 verlangt sie in der ersten Spielstunde; ein Test prüft, dass sie höchstens 500 Euro kostet und höchstens einen Tag dauert.

Die großen Stufen, zum Vergleich:

| Stufe | Kosten | Tage | Fläche | besonders |
|---|---|---|---|---|
| Werkstatthalle | 96.000 € | **70** | 144 m² | 16 × 9 × 4,60 m, zwei Tore; im Winter wird weitergearbeitet |
| **Schauraum** | **210.000 €** | **120** | 126 m² | Vier Autos im Trockenen, sichtbar von der Straße. Teuerste Stufe, längste Bauzeit |
| Nachbargrundstück | 98.000 € | 60 | **+620 m²** | Der Zaun fällt. Zum ersten Mal ist wieder Platz |
| Werkstattanbau | 68.000 € | 40 | 108 m² | Aufbereitung und Werkstatt haben getrennte Plätze |
| Eigenes Büro | 54.000 € | 45 | 63 m² | Verträge werden nicht mehr auf der Motorhaube unterschrieben |
| Glasfront | 48.000 € | 20 | – | Abends leuchtet der Schauraum in die Straße |
| Nebengebäude | 42.000 € | 30 | 70 m² | Zehn mal sieben Meter für Lager und Pausenraum |

Alle Baukosten sind **SCHÄTZUNG ohne jede Quelle** – 667 €/m² für die Halle, 1.667 €/m² für den Schauraum (mehr wegen Glas, Boden und Heizung), 857 €/m² für das Büro, 600 €/m² für das Nebengebäude. Sie sind vor dem Bau durch echte Angebote zu ersetzen; das steht in Abschnitt 18.

**Drei Stufen haben einen eingebauten Zielkonflikt:**

* **Wartebereich im Schauraum** (9.800 €): Sitzgruppe, Kaffeemaschine, Urkundenwand – und **ein Auto weniger im Schauraum**. `hof.json` gibt für den Schauraum „Platz für 4 Fahrzeuge innen, etwa 30 Quadratmeter je Fahrzeug" an; der Wartebereich belegt einen davon. Bei vier Innenplätzen ist das ein Viertel der Ausstellungsfläche gegen eine höhere Abschlussquote.
* **Pausenraum** (12.400 €): bringt kein Geld, sondern eine Zufriedenheitsstufe für alle. Der einzige Ausbau, der ausschließlich auf Menschen wirkt.
* **Altgarage umgebaut** (16.800 €): Die Garage, in der alles anfing, bekommt die fünfte Hebebühne. Walters alter Werkzeugschrank bleibt an der Wand. Das ist die Stufe, die den Kreis schließt – und zugleich die einzige Möglichkeit, fünf Bühnen unterzubringen.

### 7.3 Gebäude und Innennutzung

Sechs Gebäude, drei davon mit Maßen aus `hof.json` (der Prüfer vergleicht sie). Die Innennutzung muss in die Gebäudefläche passen, und auch das prüft das Skript:

| Gebäude | Maße | Fläche | belegt | frei | Inhalt |
|---|---|---|---|---|---|
| Altgarage | 6,0 × 9,0 m | 54,0 m² | 28,0 | 26,0 | fünfte Hebebühne (nach dem Hallenbau) |
| **Werkstatt** | 16,0 × 9,0 m | **144,0 m²** | **117,0** | 27,0 | Bühnen 1–3, Diagnoseplatz, Reifenmontage |
| Werkstattanbau | 12,0 × 9,0 m | 108,0 m² | 82,0 | 26,0 | Bühne 4, Aufbereitungsplatz, Ozonplatz |
| **Schauraum** | 14,0 × 9,0 m | **126,0 m²** | 30,0 | 96,0 | Wartebereich; die restlichen 96 m² sind drei Innenplätze |
| Büro | 7,0 × 9,0 m | 63,0 m² | 18,0 | 45,0 | Aktenablage, Historienarchiv, Chronikwand |
| Nebengebäude | 10,0 × 7,0 m | 70,0 m² | 66,0 | 4,0 | Teilelager-Raum, Pausenraum |

Die Werkstatthalle ist mit 117 von 144 m² der engste Fall – 27 m² bleiben für Wege und Werkbank. **Dass die vierte Bühne dort nicht mehr hineinpasst, ist die Begründung für den Anbau, und die wiederum für das Nachbargrundstück.** Die Abhängigkeitskette ist also nicht willkürlich, sondern aus den Maßen gerechnet.

Zwei Umzüge sind in den Daten vermerkt: Die erste Hebebühne zieht mit dem Hallenbau aus der Altgarage in die Halle, und das Teileregal geht im Lagerraum auf. Beides hält die Flächenbilanz ehrlich.

### 7.4 Flächenbilanz je Rang

| Rang | Plätze | **K1** | Bühnen | **K1** | Grundstück | Gebäude | Außen | **frei** | Investition | Bauzeit |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 hinterhof | 7 | 7 | 1 | 1 | 1.564 m² | 54 m² | 106 m² | **89,8 %** | 0 € | 0 Tage |
| 2 kleinhaendler | 14 | 14 | 1 | 1 | 1.564 m² | 54 m² | 248 m² | 80,7 % | 24.080 € | 24 Tage |
| 3 fachhaendler | 24 | 24 | 2 | 2 | 1.564 m² | 198 m² | 429 m² | 59,9 % | 153.180 € | 120 Tage |
| 4 vertragspartner | 36 | 36 | 3 | 3 | **2.184 m²** | 306 m² | 697 m² | 54,1 % | 405.480 € | 276 Tage |
| 5 spezialist | 36 | 36 | 3 | 3 | 2.184 m² | 376 m² | 697 m² | 50,9 % | 485.980 € | 336 Tage |
| 6 haus_mit_namen | 40 | 40 | 4 | 4 | 2.184 m² | 565 m² | 747 m² | 39,9 % | 812.580 € | 531 Tage |
| 7 institution | 44 | 44 | 5 | 5 | 2.184 m² | 565 m² | 797 m² | **37,6 %** | 845.180 € | 560 Tage |

**Alle sieben Ränge treffen die Stellplatz- und Hebebühnenzahlen aus K1 `fortschritt_referenz` genau.** Das ist kein Zufall, sondern der Grund, warum die Reihen geteilt wurden – und der Prüfer erzwingt es bei jeder Änderung.

Die letzte Spalte links ist die interessante: **37,6 Prozent freie Fläche am Ende.** Das ist kein Verschwendungsfehler, sondern sind die Fahrgassen. Drei Stellplatzreihen brauchen bei 6,00 m Gassenbreite und rund 40 m Länge zusammen etwa 720 m², dazu die Nachbarreihe. Wer die freie Fläche weiter zubaut, kann keine Autos mehr bewegen – auch das ist eine Grenze, die aus den Maßen folgt und nicht aus einer Zahl im Menü.

Die Bauzeiten summieren sich auf **560 Spieltage** – bei 336 Spieltagen je Spieljahr (K1 `zeit.spieltage_je_jahr`) also über ein Jahr und acht Monate reiner Bauzeit, wenn nichts parallel läuft. Das ist Absicht: Der Ausbau soll die lange Linie des Spiels sein, nicht eine Einkaufsliste.

### 7.5 Standorte und Expansion

Ab Rang 5 wächst der Betrieb nicht mehr am selben Hof. K1 sagt den Grund selbst: „ein einzelner Hof in einer Stadt mit 182.000 Einwohnern sättigt den Markt, und der Grenzgewinn des 60. Stellplatzes ist kleiner als die Kosten des Personals, das ihn betreut."

| Standort | Region | Kosten | Tage | Plätze | Bühnen | Nachfrage | Stellplatz €/MT | Preis |
|---|---|---|---|---|---|---|---|---|
| **Hof Dornegg** | Walbek | 0 € (geerbt) | – | 44 | 5 | **1,00** | **7 €** | 0,97 |
| Zweigbetrieb Grauthal-Mitte | Grauthal-Mitte | 340.000 € | 120 | 22 | 2 | **1,12** | **11 €** | **1,03** |
| Zweigbetrieb Oberdorne | Oberdorne | 165.000 € | 90 | 30 | 2 | **0,74** | **6 €** | 0,98 |
| Zweigbetrieb Seegrund | Seegrund | 295.000 € | 100 | 18 | 2 | 0,82 | 9 € | 1,03 |

Alle Faktoren sind **BELEGT aus K1 `region`** und werden vom Prüfer verglichen. Die Reihenfolge folgt K1 `fortschritt_referenz`: Grauthal-Mitte ab Rang 5, Oberdorne ab 6, Seegrund ab 7.

**Jeder Standort hat Vorteil und Nachteil**, und der Prüfer erzwingt beides – sonst wäre die Wahl keine Entscheidung:

* **Grauthal-Mitte:** höchste Nachfrage (1,12) und höchster Preisfaktor (1,03) der vier Regionen – aber teuerste Fläche (11 statt 7 Euro je Stellplatz und Markttag, also 57 Prozent mehr), kleinstes Grundstück, und die Umweltzone macht Diesel schwer verkäuflich.
* **Oberdorne:** billigste Fläche (6 Euro) und reichlich davon (2.400 m², also mehr als der Hauptstandort) – aber die niedrigste Nachfrage (0,74). Dafür Allradnachfrage im Winter und der Klassikerkreis.
* **Seegrund:** höchste Preise je Fahrzeug – aber starke Saisonwirkung. Im Winter steht der Hof.

Die beiden neuen Orte `zweigbetrieb_grauthal` und `zweigbetrieb_oberdorne` sind Kanon-Ergänzungen von K10; `zweigbetrieb_seegrund` steht schon im Kanon, mit der Beschreibung „läuft unter Hofleitung kostendeckend, nie gewinnbringend". **Diese Leitplanke gilt für alle drei.**

### 7.6 Zertifikate und Händlerränge

Die sechs Zertifikate des Kanons werden hier an Ausbaustufen gebunden. Sie öffnen **Zugang**, nie höhere Gewinne oder Preise – das sagt das Kanon-Ereignis `haendlerrang_erreicht` ausdrücklich über die Ränge, und für Zertifikate gilt dasselbe.

| Zertifikat | braucht | Kosten | Tage | öffnet (Kanon) |
|---|---|---|---|---|
| Geprüftes Haus | Glasfront, Historienarchiv | 2.400 € | 14 | Vertrauenskunden, Pressebericht, Franchise-Alternative |
| Historienprüfer | Historienarchiv | 1.800 € | 21 | Historienfälle, Zusammenarbeit mit Ilka Marosch |
| Hochvolt-Berechtigung | Diagnoseplatz, Halle | 3.200 € | 10 | Arbeiten an Elektrofahrzeugen, Batterieprüfung |
| Nutzfahrzeugbetrieb | Transporterreihe, dritte Bühne | 4.600 € | 28 | Flottenverträge, Sonderaufbauten (Bauhof Renk) |
| Klassikerbetrieb | Altgarage umgebaut, Lagerraum | 3.900 € | 35 | Oldtimerkreis, Gutachten, Museum |
| Importhandel | breite Einfahrt, eigenes Büro | 2.100 € | 14 | Auslandseinkauf, COC-Abwicklung |

Die Kosten sind durchweg SCHÄTZUNG. Die **Voraussetzungen** sind der eigentliche Inhalt: Man kann keinen Nutzfahrzeugbetrieb führen, ohne Plätze zu haben, auf denen ein Kastenwagen steht. Damit hängen Zertifikate am Hof und nicht an einem Zähler – das ist R9 M02 („Zertifikate als Zugangsschlüssel: Prüfung statt Zähler").

Das Hochvolt-Zertifikat ist das einzige, das eine **Rolle** braucht (Werkstattmeister oder Mechaniker). Ohne es darf niemand an Elektrofahrzeugen arbeiten, und der Prüfer der Reparaturarten weiß das.

---

## 8. Laufende Kosten

K1 ist hier führend. K10 übernimmt die fünf Betriebsposten unverändert je Händlerrang und ergänzt vier Posten, die in K1 fehlen und dort nachzutragen sind. Die ergänzten Posten sind mit `zusaetzlich_zu_k1` gekennzeichnet und bleiben **aus der Deckungsrechnung heraus**, damit nichts doppelt zählt.

| Posten | Spanne €/Marktmonat | skaliert mit | Herkunft |
|---|---|---|---|
| Gebäude und Büro | 350 – 9.500 | Händlerrang | Schätzung (K1) |
| Versicherung | 150 – 1.350 | Händlerrang | Schätzung (K1) |
| Software und Telefon | 110 – 880 | Händlerrang | Schätzung (K1) |
| Werbung | 90 – 2.400 | Händlerrang | Schätzung (K1) |
| Steuerberatung | 160 – 760 | Händlerrang | Schätzung (K1); im Spiel ist das Lena Dornegg |
| **Löhne mit Aufschlag** | 0 – 25.010 | Mitarbeiter | **belegt mit Widersprüchen** (R2 §15) |
| **Entnahme des Inhabers** | 1.600 – 4.400 | Händlerrang | **Festlegung K1** |
| UVV-Prüfung der Bühnen | 0 – 65 | Arbeitsplätze | Schätzung, *fehlt in K1* |
| Entsorgung Altöl und Altreifen | 40 – 320 | Werkstattaufträge | Schätzung, *fehlt in K1* |
| Wasser und Abwasser | 0 – 180 | Aufbereitungen | Schätzung, *fehlt in K1* |
| Kapitalbindung Teilelager | 0 – 95 | Lagerwert | abgeleitet (7,5 % je Marktjahr), *fehlt in K1* |

Zwei Posten verdienen eine Erklärung.

**Die Stellplatzmiete steht absichtlich nicht hier.** Sie steckt in den Standkosten je Fahrzeug (K1 `standkosten`), weil sie mit dem Bestand atmet und nicht mit dem Rang. Der geerbte Hof in der Walbeker Straße ist Eigentum und kostet nur Pflege – K1 setzt dafür den Rangfaktor 0,3 für den Hinterhof.

**Die Entnahme des Inhabers ist eine Festlegung von K1 mit einer Begründung, die man kennen muss:** Ohne diesen Posten wäre die Arbeit des Inhabers gratis, und der geerbte Hinterhof erzielte **9,4 Prozent Umsatzrendite** – mehr als das Dreifache der Branchen-Zielgröße von 3 Prozent (R1 §3.3). Keine Quelle nennt die Privatentnahme eines selbständigen Händlers; R2 §15 belegt nur Angestelltengehälter. Die Entnahme steigt mit der Stufe, weil der Inhaber größer wohnt – das ist die Verbindung zu K5 (Wohnung, Privatleben). Und sie ist, wie Abschnitt 10 zeigt, der unangenehmste Ausweg aus einer Liquiditätsenge.

---

## 9. Die Deckungsrechnung: Wie viele Autos trägt jede Stufe?

Das ist die eine Rechnung, um die es in diesem Kapitel geht, und sie ist absichtlich **eine einzige Division**:

```
nötige Verkäufe je Marktmonat = Fixkosten je Marktmonat / Deckungsbeitrag je Fahrzeug
```

Der Vergleichswert kommt aus dem Grafik-Grundgerüst (`godot/README.md`): **12.600 Euro** Fixkosten im Monat, **671 Euro** Deckungsbeitrag je Fahrzeug, also **18,8 Verkäufe**. Das Prüfskript rechnet genau diesen Fall mit derselben Funktion nach und bricht ab, wenn das Ergebnis nicht 18,78 ist. Ein Test prüft zusätzlich die Randfälle: ohne Deckungsbeitrag gibt es keine Antwort (nicht null, sondern „nicht beantwortbar"), ohne Fixkosten null Verkäufe.

Abgerechnet wird je **Marktmonat** = 28 Markttage = 4 Spieltage (K1 `zeit`). Eine Spielwoche enthält 1,75 Marktmonate.

### 9.1 Die Tabelle

| Ausbaustand | Pl | Büh | MA | Betrieb | Löhne | Entnahme | **Fixkosten** | Werkstatt | **Rest** | nötig (DB 671) | nötig (DB 4 %) | **möglich** | trägt sich |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 hinterhof | 7 | 1 | 0 | 860 | 0 | 1.000 | **1.860 €** | 1.400 € | 460 € | 0,7 | 1,6 | 3,8 | ja |
| 2 kleinhaendler | 14 | 1 | 1 | 1.850 | 3.782 | 2.200 | **7.832 €** | 7.000 € | 832 € | 1,2 | 2,2 | 7,3 | ja |
| 3 fachhaendler | 24 | 2 | 3 | 3.950 | 11.102 | 2.800 | **17.852 €** | 14.000 € | 3.852 € | 5,7 | 6,8 | 13,0 | ja |
| 4 vertragspartner | 36 | 3 | 4 | 6.110 | 14.884 | 3.400 | **24.394 €** | 21.000 € | 3.394 € | 5,1 | 4,4 | 18,5 | ja |
| 5 spezialist | 36 | 3 | 4 | 8.440 | 14.884 | 4.000 | **27.324 €** | 21.000 € | 6.324 € | 9,4 | 5,6 | 39,5 | ja |
| 6 haus_mit_namen | 40 | 4 | 5 | 9.450 | 18.666 | 4.600 | **32.716 €** | 28.000 € | 4.716 € | 7,0 | 3,1 | 56,8 | ja |
| 7 institution | 44 | 5 | 6 | 10.400 | 22.448 | 5.200 | **38.048 €** | 35.000 € | 3.048 € | 4,5 | 2,0 | 64,1 | ja |

„Werkstatt" ist der Deckungsbeitrag der **besetzten** Bühnen: 250 Euro je Bühne und Markttag (K1 `servicegeschaeft`: 95 Euro Stundensatz × 6 produktive Stunden, abzüglich rund 31 Prozent Teileeinsatz und rund 140 Euro Werkstatt-Gemeinkosten; der Mechanikerlohn steht in den Fixkosten und wird nicht noch einmal abgezogen). Ohne Mechaniker bringt eine Bühne nur 20 Prozent davon. „Rest" ist, was die Fahrzeugmarge noch tragen muss. „Möglich" sind die Verkäufe, die K1 `fortschritt_referenz` für diesen Rang ausweist, umgerechnet auf den Marktmonat.


> **Stand nach der Stufen-Neuauslegung (2026-11-28):** Die Tabelle oben ist neu gerechnet (`validate_betrieb.py --deckung`); Abschnitt 9.2 beschreibt noch den ursprünglichen Stand. Geändert in K1 und hier in den Ausbauständen:
> - **Je Hebebühne ein Mechaniker.** Eine leere Bühne kostet Platz und bringt nichts; der Befund „Drittens" unten (zweite Bühne ohne zweiten Mechaniker) ist damit in die Referenzbesetzung übernommen.
> - **Kein Pflicht-Verkäufer** in den Referenzstufen. Der Verkäufer wirkt jetzt im Modell (+25 Prozent Verkaufswahrscheinlichkeit, Provision je Verkauf), trägt sich mit V8-Margen aber erst bei mehr Menge; im Spiel bleibt er eine Einstellungsoption.
> - **Werkstatt 250 Euro** je besetzter Bühne und Markttag (Begründung berichtigt, siehe oben), **Inhaberentnahme** 1.000 Euro auf dem Hinterhof, danach steigend um 600 Euro je Stufe, **Betriebskosten** von Haus mit Namen und Institution wachsen ungefähr wie die Stellplätze, und Zweigbetriebe tragen Betriebskosten nach ihrer Regionsgröße.
> - **Ergebnis:** Alle Ausbaustände tragen sich, und der Gewinn steigt mit jeder Stufe: Tagesgewinn laut K1 `fortschritt_referenz` 308 € → 656 € → 986 € → 1.264 € → 2.185 € → 2.953 € → 4.157 € (Hinterhof bis Institution). Vorher verdiente der Kleinhändler mehr als der Fachhändler.

### 9.2 Was die Tabelle lehrt

**Erstens: Die Werkstatt trägt zwischen 42 und 69 Prozent der Fixkosten.** Auf Stufe 1 deckt sie allein 1.400 der 2.460 Euro, auf Stufe 2 sogar 7.000 von 8.632 – also 81 Prozent. Ohne eine besetzte Bühne ist der Betrieb auf keiner Stufe zu halten. Das ist Befund 3 in Zahlen.

**Zweitens: Der erste Mechaniker verdient fast das Doppelte seiner Kosten.** Er kostet 3.782 Euro je Marktmonat und hebt den Werkstattbeitrag von 1.400 auf 7.000 Euro, also um **5.600 Euro**. Netto bringt er 1.818 Euro. Das ist die Rechnung, die die Einstellung von einer Mutprobe in eine Entscheidung verwandelt – und es ist der sachliche Grund dafür, dass Befund 2 (3,1 Prozent) bei uns nicht eintreten muss.

**Drittens: Die zweite Hebebühne allein bringt nichts.** Auf Stufe 3 sind zwei Bühnen gebaut, aber nur ein Mechaniker da – der Werkstattbeitrag bleibt bei 7.000 Euro, während die Fixkosten um 5.438 Euro steigen. Deshalb ist Stufe 3 der einzige Rang in der Mitte, der sich nicht trägt. Ein Test hält das fest: `werkstattbeitrag(1, ["mechaniker"])` und `werkstattbeitrag(2, ["mechaniker"])` müssen gleich sein. **Der Engpass ist der Mensch, nicht der Platz** – und umgekehrt bringt ein dritter Mechaniker an einer Bühne auch nichts.

**Viertens, und das ist ein Befund, nicht ein Entwurf: Zwei Ausbaustände tragen sich mit K1s eigenen Zahlen nicht.** Auf Stufe 1 bräuchte man 3,7 Verkäufe, möglich sind 2,1. Auf Stufe 3 bräuchte man 12,4, möglich sind 10,4. Das gilt, wenn man den **oberen** Rand von K1 `kennzahlen.deckungsbeitrag_je_fahrzeug_prozent_ziel` nimmt (4,0 Prozent). Mit dem Wert des Grafik-Grundgerüsts (671 Euro, entspricht 6,6 Prozent) tragen sich beide knapp. **Einer der drei Werte ist falsch**, und die Entscheidung gehört zu K1. Der Prüfer gibt dafür eine Warnung mit allen drei Zahlen aus, statt sie zu verstecken.

**Fünftens: Von Stufe 4 an sinkt die Zahl der nötigen Verkäufe, obwohl die Fixkosten steigen.** Von 11,5 auf 7,7, weil die Fahrzeuge teurer werden und die Marge je Fahrzeug mitwächst. Das ist der Grund, warum sich Aufstieg lohnt – und zugleich der Grund, warum Stufe 7 trotzdem nicht mehr trägt als Stufe 6 (Abschnitt 13).

### 9.3 Wie die Zahl im Spiel vorkommt

Nicht als Menüpunkt, sondern an zwei Stellen:

* **Im Abendbericht**, als eine der fünf Zahlen: „Fixkosten gedeckt: 14,2 von 10,4 Verkäufen – noch 3,8". Mit Vergleich zum Vortag und einem Satz Ursache (R10 Regel 5 und 7: Restwege in Stückzahlen und Worten, nicht als nackter Bruch).
* **Vor jeder Ausbauentscheidung** (Ereignis `ausbau_geplant`): „Nach dieser Stufe brauchst du 12,4 statt 4,4 Verkäufe im Marktmonat, nur für die Fixkosten." Das ist die Vorwarnung, die Abschnitt 10 trägt.

Das neue Ereignis `fixkostendeckung_berechnet` schreibt sie je Marktmonat in die Historie, mit `gedeckt` als Wahrheitswert. Daraus entstehen die Statistik `serie_marktmonate_fixkosten_gedeckt` und ein Erfolg.

---

## 10. Die Gefahr des Überwachsens

> **Die Verlustbedingung ist nicht zu wenig Umsatz, sondern zu wenig Liquidität.**

Das ist die belegte Kernlehre aus R2 §19: Ein Händler meldete Rekordverkäufe, expandierte Anfang 2026 weiter – und war dennoch insolvent (Quellen 110 und 111). Dazu der Vorwurf, Banken hätten Fahrzeugbriefe zurückgehalten und Lücken seien damit überbrückt worden; R2 kennzeichnet das ausdrücklich als **ungeklärt**. R2 zieht daraus die Regel selbst: „Die Verlustbedingung darf nicht ‚zu wenig Umsatz' sein."

**Die Mechanik, die das abbildet, besteht aus vier Teilen:**

1. **Ausbau wird sofort und voll bezahlt.** Der Schauraum kostet 210.000 Euro auf einen Schlag.
2. **Während der Bauzeit fällt Kapazität aus.** 120 Spieltage Schauraumbau heißen, dass die vordere Ausstellungsreihe Baustelle ist – also die Plätze, an denen die besten Autos stehen.
3. **Die Fixkosten steigen mit dem Rang, sobald die Stufe fertig ist** – der Ertrag erst, wenn der Bestand gewachsen ist. Und mehr Bestand braucht mehr Kapital, das gerade im Beton steckt.
4. **Die Bank behält Fahrzeugbriefe als Sicherheit** (Kanon-Ereignis `fahrzeugbrief_einbehalten`): Dann braucht jeder Verkauf ihre Freigabe und dauert länger. Das macht aus einem Finanzierungsproblem ein Standzeitproblem.

**Vier Vorwarnungen, und sie kommen früh:**

* Jede Ausbauplanung zeigt die neue Deckungsrechnung, bevor man zahlt.
* `liquiditaetswarnung` nennt die Tage bis zur Zahlungsunfähigkeit **und mindestens drei Vorschläge**. Der Kanon beschreibt es als „die einzige echte Verlustbedingung des Spiels" – und als Frühwarnung, nicht als Urteil.
* Warnschwelle bei Personalkosten über **57 Prozent des Rohertrags** (BELEGT, R2 Quelle 90).
* Kein Rückschlag ohne vorher sichtbare Ursache (R8 §H). Rückschläge verlangsamen, sie löschen nie.

**Fünf Auswege**, und der Prüfer erzwingt mindestens drei, weil ein Rückschlag nie allein stehen darf (R10 Regel 6):

1. Langsteher an den Großhandel abgeben – mit Verlust, aber sofortigem Geld.
2. Kreditrahmen erweitern bei Sibel Arlan (Regionalbank Grauthal) – mit Zins und Briefeinbehalt.
3. Ausbau pausieren: Ein halbfertiger Bau kostet nichts weiter, blockiert aber die Fläche.
4. Aufbereitungspaket zurückstufen, Neuteile durch Gebrauchtteile ersetzen, Fremdaufträge einstellen.
5. **Die Entnahme kürzen** – die ehrlichste und unangenehmste Maßnahme, und die Brücke zu K5.

Die Härtegrade des Kanons stufen die Schärfe: `ruhig` warnt sehr früh und kennt keine Frist mit Verlust, `standard` setzt Zinsdruck ohne Scheitern, `haendler` erlaubt das Scheitern an einer Kreditfrist, `jahr_eins` ist Szenariohärte ohne Kredit und ohne Mitarbeiter.

**Und dann kommt das Lehrstück:** Wer die Enge übersteht, bekommt nicht nur sein Geld zurück, sondern einen Eintrag. Das neue Ereignis `liquiditaetskrise_ueberwunden` hält den tiefsten Stand, die ergriffenen Maßnahmen und die Ursache fest; der Erfolg dazu heißt „Durch die Enge" mit einer Zielquote von 25 Prozent. Damit ist die Krise kein Scheitern, sondern eine Geschichte – und das ist der Unterschied zwischen einem Rückschlag, der bindet, und einem, der vertreibt.

---

## 11. Tagesablauf im Betrieb

Drei Phasen mit je eigener Aufgabe (R10 Regel 1): morgens **entscheiden**, tagsüber **umsetzen**, abends **verstehen**.

**Morgen – entscheiden.** Werkstattbrett für sieben Markttage ordnen · je neuem Fahrzeug Reparaturumfang und Teilequalität je Mangel · je Fahrzeug Aufbereitungspaket oder einzelne Schritte oder nichts · Teile bestellen oder aus dem Lager nehmen · Aufgaben zuweisen und Delegationsrahmen freigeben · HU anmelden oder vorbereiten. Zielmaß: **keine 30 Sekunden ohne Entscheidung**, alle 10 bis 20 Sekunden eine Mikroentscheidung (R10 §K, Belegstufe A).

**Tag – umsetzen.** Rückmeldungen kommen herein: Diagnose bestätigt oder widerlegt · Teil nicht lieferbar · Nacharbeit angeordnet, Qualitätsfreigabe verweigert · Kapazität erschöpft, Fahrzeuge warten · Krankmeldung, Konflikt, Gehaltsforderung. **Keine Pop-ups im Spielfluss** – Ereignisse sammeln sich (R2 §20.6 Punkt 4; der Inhaber hat Pop-ups am Vorbild markiert).

**Abend – verstehen.** Höchstens **fünf Zahlen**, jede mit Vergleich zum Vortag und einem Satz Ursache (R10 Regel 5):

1. Mittlere Durchlaufzeit in Markttagen
2. Nacharbeitsquote
3. Werkstattanteil am Deckungsbeitrag (Zielband 25 bis 62 Prozent)
4. Fixkostendeckung: nötige gegen tatsächliche Verkäufe
5. Mittlere Stimmung der Mannschaft

Danach genau **eine** Vorschau auf morgen (Regel 3), in der ersten Spielstunde immer etwas Neues (Regel 4). Ein Test prüft, dass es wirklich höchstens fünf Zahlen sind.

---

## 12. Meisterschaft und Erfolge

Zwei der sieben Kanon-Meisterschaftsbereiche gehören in dieses Kapitel. Beide sind Leitern aus **gemessenem Können**, nicht aus Spielzeit.

| Bereich | Stufe 1 | 2 | 3 | 4 | **5** |
|---|---|---|---|---|---|
| **Werkstatt** (Durchlaufzeit, Markttage) | ≤ 12 | ≤ 10 | ≤ 7 | ≤ 5 | **≤ 3** |
| Werkstatt (Nacharbeitsquote) | ≤ 25 % | ≤ 15 % | ≤ 8 % | ≤ 4 % | **≤ 1 %** |
| **Diagnose** (Trefferquote) | ≥ 40 % | ≥ 55 % | ≥ 70 % | ≥ 82 % | **≥ 92 %** |

**Stufe 5 der Werkstattleiter ist belegt**, nicht erfunden: Drei Markttage ist der internationale Zielwert für die Recon-Durchlaufzeit (R2 Quelle 54, Belegstufe A). K1 setzt 7 Markttage als Normalfall – das ist Stufe 3. Die übrigen Stufen sind Schätzung.

**Die Diagnoseleiter ist das Unterscheidungsmerkmal.** R9 stellt in der Anmerkung zu Gruppe B fest: **kein** einziges der 53 gemessenen Spiele bewirbt eine Meisterschaftsleiste für Schätz- oder Diagnosegenauigkeit. Gleichzeitig zeigt *Stardew Valley*, dass „Fertigkeit durch Nutzung" ankommt – der Erfolg für alle fünf Fertigkeiten auf Maximum liegt bei 18,1 Prozent, über dem Spielmedian von 16,4 Prozent.

**Zehn Erfolgsentwürfe** mit Trigger nach dem Kanon-Schema. Alle zehn sind von `kanon_lib.pruefe_trigger` geprüft; ein Test stellt das sicher. Die endgültige Liste gehört zu K3, hier stehen nur die Entwürfe mit ihrer Zielquote:

| Arbeitstitel | Trigger (gekürzt) | Ziel | Begründung |
|---|---|---|---|
| **Der erste Handgriff, den ein anderer macht** | `aufgabe_delegiert` × 1 | **70 %** | gegen 3,1 % beim Vorbild – Einstiegserfolg |
| Drei Tage bis zur Linie | `serie_aufbereitung_schnell` ≥ 10 | 35 % | belegter Zielwert 3 Tage |
| Fixkosten gedeckt | `serie_marktmonate_fixkosten_gedeckt` ≥ 12 | 30 % | macht die Deckungsrechnung zum Ziel |
| Jeder Platz belegt | `bestgenutzte_flaeche_prozent` ≥ 60 | 28 % | Fläche gut zu nutzen ist Können |
| Durch die Enge | `liquiditaetskrise_ueberwunden` × 1 | 25 % | Rückschlag mit Teilziel dahinter |
| Ohne Nacharbeit | `serie_auftraege_ohne_nacharbeit` ≥ 25 | 22 % | Können statt Menge |
| Vorbereitet | 20 HU-Vorbereitungen **und** Durchfallquote ≤ 10 % | 20 % | halbe belegte Quote als Können |
| **Kein Pfusch** | 50 Verkäufe **und** `notloesungen` = 0 | 18 % | Menge nur mit Qualitätsbedingung |
| Keiner geht | ein Spieljahr ohne Eigenkündigung | 15 % | Selbstbegrenzung statt Mehrarbeit |
| Fünf Bühnen | `arbeitsplatz_gebaut` × 5 | 12 % | höchstens vierstufige Zählserie |

Drei Regeln, die hier mitlaufen: **Kein Erfolg gibt Spielstärke** (R3 §7 Nr. 2) – K1 setzt `erfolge_geldbelohnung_eur` auf 0. **Kein Betrugs-Erfolg früher oder leichter als seine ehrliche Entsprechung** (R3 §7 Nr. 11) – in diesem Kapitel gibt es deshalb keinen Erfolg für Notlösungen, sondern einen für ihre Vermeidung. **Keine reinen Zählleiter-Erfolge**: 82,5 Prozent der Erfolge des Vorbilds stecken in 15 Zahlenserien, unser Zielwert ist 0 (R7 §4, R10 Regel 13). „Fünf Bühnen" ist die einzige Zählbedingung und endet bei 5.

---

## 13. Endgame nach 30 Stunden

**Die Frage:** Was trägt, wenn Rang 7 erreicht ist?

**Die Antwort gibt die Simulation selbst**, und sie ist unangenehm: `tools/preissim.py --stufen --jahre 3` weist für Rang 6 einen Tagesgewinn von **5.591 Euro** bei 2,18 Prozent Rendite aus, für Rang 7 nur noch **44 Euro** bei 0,02 Prozent – bei *mehr* Stellplätzen, *mehr* Mitarbeitern und einem vierten Standort. Die in K1 hinterlegte Referenz (Lauf über drei Spieljahre, andere Parameter) zeigt denselben Knick schwächer: Rang 6 bringt 2.161 Euro, Rang 7 nur 1.792 Euro. **Der 60. Stellplatz trägt weniger, als das Personal kostet, das ihn betreut.**

> Das Endgame fragt nicht „wie groß", sondern „wie gut". Vergrößerung ist ab Rang 6 keine Antwort mehr.

Sieben Inhalte, die danach tragen:

1. **Durchlaufzeit als Selbstvergleich.** 3 Markttage und 12 Lagerumschläge im Marktjahr sind belegte internationale Spitzenwerte (R2 Quelle 54), in Deutschland bei 55 bis 98 Standtagen unerreicht. K1 führt sie ausdrücklich als `standzeit_markttage_meisterschaft` und `lagerumschlag_meisterschaft` – Meisterschaftsziel, nicht Startzustand.
2. **Der Hof als Ausdruck.** Chronikwand, Rekordtafel, Museumsstück im Schauraum – Belohnung ohne Spielstärke (R9 Gruppe H und M13). Das Museumsstück kostet entgangenen Erlös; der Kanon hat dafür schon den Parameter.
3. **Mitarbeiterlaufbahnen als geschriebene Bogen.** Jonas Wiegand vom Auszubildenden zum Aufbereiter zum Werkstattmeister. Der Kanon legt diesen Weg in der Personenbeschreibung bereits an. Jede Stufe eine Szene, kein Zähler (R4 §6.4).
4. **Szenarien mit festem Startwert.** „Übernimm einen Hof mit neun Problemautos und zwei Hebebühnen, ohne Kredit" (R9 M43). Jedes Szenario bringt **eine neue Regel** mit – ohne das tragen Szenarien nicht.
5. **Härtegrad `jahr_eins`** als Szenariohärte: kein Kredit, kein Mitarbeiter, feste Startlage.
6. **Quartalsziele ohne Neuanfang**, je Quartal eine neue Regel (R9 M30, R4 §6.2). Nicht der Two-Point-Fehler, jedes Kapitel von null.
7. **Der Zweigbetrieb als Gegenvorschlag zum Neustart** (R9 M41): zweiter Hof mit eigener Lage, der erste läuft unter Hofleitung weiter – ausdrücklich nur kostendeckend.

**Was wir ausdrücklich nicht bauen**, mit Zahl:

| Nicht gebaut | Grund |
|---|---|
| Prestige mit Übertrag | entwertet den ersten Durchgang; beim Genre-Nachbarn messen die Prestige-Erfolge **0,9 / 0,3 / 0,1 Prozent** (R9 §5.1) |
| Dynastie und Generationswechsel | **3,2 Prozent** Beteiligung bei dem Spiel, das es als Hauptversprechen bewirbt |
| Verwalter, der ohne Aufsicht Gewinn macht | Leitplanke „keine unendliche passive Geldquelle" |
| Globale Vollständigkeitsprozentzahl | kippt das Spielgefühl ins Pflichtgefühl (R3 §4.5) |
| Wasch-, Polier- oder Schraub-Minispiel | **1,8 Prozent** Haltequote (Befund 1) |

---

## 14. Offene Punkte, Widersprüche und was noch nicht geprüft ist

**Widersprüche, die eine Entscheidung brauchen:**

1. **K1 kennzahlen gegen K1 fortschritt_referenz.** Mit dem oberen Rand von `deckungsbeitrag_je_fahrzeug_prozent_ziel` (4,0 Prozent) tragen sich die Ausbaustände `hinterhof` (3,7 nötige gegen 2,1 mögliche Verkäufe) und `fachhaendler` (12,4 gegen 10,4) nicht, obwohl `fortschritt_referenz` dort Gewinn ausweist. Mit dem Wert des Grafik-Grundgerüsts (671 Euro = 6,6 Prozent) tragen sich beide knapp. **Einer der drei Werte ist falsch; die Entscheidung gehört zu K1.**
2. **Die zweite Hebebühne ohne zweiten Mechaniker bringt nach dem Modell nichts.** In K1 `fortschritt_referenz` hat Rang 3 zwei Bühnen und einen Mechaniker. Entweder ist die zweite Bühne dort zu früh, oder der Beitrag einer unbesetzten Bühne ist höher als die 20 Prozent, die K1 ansetzt.
3. **Der Mechanikerlohn.** K1 setzt 3.100 Euro je Marktmonat; der belegte Tarif von 20 bis 24 Euro je Stunde ergäbe bei 167 Stunden 3.340 bis 4.008 Euro. K1 liegt unter dem unteren Tarifrand – allerdings ist die Tarifangabe in R2 selbst als unsicher gekennzeichnet.
4. **Die Stufe `nachbau` fehlt in K1** `reparatur.qualitaetsfaktor`. Faktor 1,25 ist frei gesetzt.
5. **Vier laufende Kostenposten fehlen in K1** (UVV-Prüfung, Entsorgung, Wasser, Kapitalbindung Teilelager). Sie sind dort nachzutragen und bleiben bis dahin aus der Deckungsrechnung heraus.

**Befunde am Grafik-Grundgerüst** (nicht von K10 zu ändern, dem Grundgerüst zu melden):

6. Die drei Gebäude in `godot/daten/hof.json` stehen bei z = 26,5 m und sind 9,0 m tief, reichen also bis z = **35,5 m** – **1,5 m über die Grundstücktiefe von 34,0 m hinaus**. Der Prüfer meldet das als Hinweis für alle drei.
7. Die Werkstattplätze liegen mit Mittelpunkt z = 29,0 m und 7,0 m Länge von z = 25,5 bis 32,5 m, beginnen also **1,0 m vor der Hallenvorderkante**.
8. `hof.json` hat 31 Verkaufsplätze (8 + 10 + 10 + 3), K1 verlangt 44. K10 löst das über das Nachbargrundstück mit 13 weiteren Plätzen; `hof.json` kennt diese Reihen nicht.
9. **Namensunterschied:** Das Grundgerüst nennt „Rohertrag" (17,8 Prozent), was K1 „Handelsspanne" nennt, und „Deckungsbeitrag" (6,6 Prozent), was K1 näher am „Rohertrag" liegt. Das ist kein Rechenfehler, aber eine Verwechslungsquelle in der Oberfläche.

**Befund an `tools/kanon_lib.py`:**

10. `lade_kanon` verlangt auf **jedem** ergänzten Eintrag ein Feld `id`, während die eigene ID-Prüfung `_pruefe_ids` für `schnittstellen` das Feld `name` auswertet. K10 setzt deshalb beide Felder. Das ist eine Unstimmigkeit in kanon_lib und dort zu beheben.
11. `daten/kanon_vorschlaege/u1_bedienkonzept.json` enthielt am 2026-11-27 eine doppelte Ereignis-ID (`schnellverkauf_genutzt`), wodurch `tools/kanon_check.py` abbrach. **Stand 2026-11-28 behoben** (von U1, nicht von K10): `kanon_check.py` läuft fehlerfrei. `validate_betrieb.py` behält den nachsichtigen Lader für den Fall, dass eine fremde Vorschlagsdatei wieder bricht.

**Schätzungen ohne jede Quelle**, die vor dem Bau zu ersetzen sind:

12. Baukosten je Quadratmeter (Halle 667 €, Schauraum 1.667 €, Büro 857 €, Nebengebäude 600 €), Grundstückspreis 158 €/m², alle Preise für Hebebühnen und Geräte.
13. Alle Haltbarkeiten der Teilequalitäten. Sie tragen die ganze Pfusch-Mechanik.
14. Alle Arbeitsstunden für Reparatur und Aufbereitung. R2 §13 nennt die Lücke ausdrücklich; die Werte sind gegen die vier K1-Pakete kalibriert, aber nicht belegt.
15. Kündigungsfristen, Urlaubsanspruch, Berufsgenossenschaft, Betriebssicherheitsverordnung und Abscheiderpflicht sind als Allgemeinwissen gesetzt. **Kein Rechtsrat**; vor Veröffentlichung fachlich prüfen lassen (R2 §0, R5 §11).

**Was noch nicht geprüft ist, und das ist die wichtigste Zeile dieses Abschnitts:**

16. **Die Leitplanke „Ehrlichkeit darf nie der schwerere Weg sein" ist für dieses Kapitel nicht nachgerechnet.** Über 50 Verkäufe muss die Standardqualität besser abschneiden als die Notlösung. Das braucht einen Lauf von `tools/preissim.py` mit beiden Strategien – er liegt **nicht** vor. Bis dahin ist die Kalibrierung der Haltbarkeiten eine Behauptung.
17. Die Zielquoten der zehn Erfolge sind Wetten. Messbar erst nach Veröffentlichung, mit dem Verfahren aus R10 §S.3.
18. Die Haltequote je Ausbaustufe (Zielwert über 75 Prozent) ist nicht simulierbar, sondern nur am Prototyp messbar.

---

## 15. Prüfung: was wirklich gelaufen ist

Alle Angaben sind echte Ergebnisse vom 2026-11-28, nicht Absichten.

**`python3 tools/validate_betrieb.py`** (aus dem Projektordner `Autohaus/`) → **0 Fehler, 2 Warnungen, 15 Hinweise**, Rückgabewert 0.

Die zwei Warnungen sind Befund 1 aus Abschnitt 14: „trägt sich nicht" für `hinterhof` und `fachhaendler`. Die frühere dritte Warnung (Abbruch von `kanon_lib.lade_kanon` an `u1_bedienkonzept.json`, Punkt 11) ist entfallen, weil U1 die Datei korrigiert hat. Keine Warnung betrifft einen Fehler in `betrieb.json`. Aus einem anderen Arbeitsordner gestartet findet das Skript die Daten nicht und meldet drei Fehler „Datei fehlt" – es ist vom Projektordner aus aufzurufen.

**`python3 tools/test_validate_betrieb.py`** → **143 Tests, alle grün**, Laufzeit 0,29 s.

Die Tests prüfen in vier Gruppen:

* **Echte Daten** (8 Tests): Gesamtlauf ohne Fehler, Kopf vollständig, UTF-8, LF-Zeilenenden, keine Umlaute in IDs, Deckungstabelle enthält den Vergleichswert.
* **Deckungsrechnung** (13 Tests): 12.600 / 671 = 18,78 · Randfälle ohne Deckungsbeitrag und ohne Fixkosten · Monotonie in beide Richtungen · Fixkosten je Rang gegen K1 · Löhne mit Arbeitgeberaufschlag · Werkstattbeitrag mit und ohne Mechaniker · **mehr Mechaniker als Bühnen bringt nichts** · **zweite Bühne ohne zweiten Mechaniker ändert nichts** · Werkstattanteil im K1-Zielband für alle sieben Ränge.
* **Kaputte Daten** (84 Tests): Für jede Prüfung ein absichtlich falscher Datensatz, der anschlagen **muss** – Zyklus im Ausbau, unerreichbare Stufe, Stufe ohne Ausbaustand, Voraussetzung erst später gebaut, Stellplätze gegen K1, überbelegtes Gebäude, negative freie Fläche, Gehaltsspanne außerhalb R2, K1-Lohn außerhalb der eigenen Spanne, nicht sinkende Fehlerwahrscheinlichkeit, Mitarbeiter besser als der Spieler, verfallende Fertigkeiten, Paketkosten über 15 Prozent daneben, Paketdauer gegen K1, Aufbereitung auf einem Technikbauteil, Notlösung über das Beweislastfenster hinaus, Trigger auf unbekannte Statistik, HU gegen K1, Konflikt ohne Lösung, Delegationsquote nicht besser als 3,1 Prozent, und 64 weitere.
* **Leitplanken** (12 Tests): Aufbereitung hebt nie die Technik · kein Wasch-Minispiel und der Zahlenbeleg steht im Text · erste Delegation höchstens 200 Euro und ab Markttag 1 · Zielquote über 3,1 Prozent · Hofleitung nur kostendeckend · jeder Erfolg mit Begründung · Einstiegserfolg über 50 Prozent vorhanden · jede Ausbaustufe sichtbar · erste Ausbaustufe höchstens 500 Euro und ein Tag · **jede Zahl hat eine Herkunft** · offene Punkte benannt · K1-Abgleich benannt.
* **Toleranter Lader und Kanon-Vorschlag** (14 Tests): kaputte Fremddatei gibt Warnung statt Abbruch · fehlende Datei, kaputtes JSON und Liste statt Objekt sind Fehler · `--nur-kanon` lässt Vorschläge weg · nur erlaubte Schlüssel · jeder Eintrag hat eine ID · keine doppelten IDs gegen den Kanon · **keine neuen Personen** · jede Statistik nennt ihre Ereignisse · jedes Ereignis hat Bereich, Beschreibung und typisierte Parameter · **`pruefe_kanon` läuft mit K10 fehlerfrei durch**.

**`tools/preissim.py --stufen --jahre 3`** → gelaufen, Ergebnis in Abschnitt 2 und 13. Werkstattanteil 37 bis 57 Prozent, Rang 7 bei 0,02 Prozent Rendite.

**`tools/kanon_check.py`** → **IN ORDNUNG: keine Fehler gefunden** (Lauf 2026-11-28, alle acht Vorschlagsdateien einschließlich `k10_werkstatt_betrieb.json`). Zusätzlich prüft ein Test die eigene Vorschlagsdatei separat gegen `pruefe_kanon`: **0 Fehler**.

---

## 16. Schnittstellen und Kanon-Ergänzungen

Acht Schnittstellen für den Regelkern, alle in `daten/kanon_vorschlaege/k10_werkstatt_betrieb.json`:

| Name | Parameter | Rückgabe |
|---|---|---|
| `werkstattkapazitaet` | Tag, Arbeitsplatzart | freie und belegte Plätze, wartende Fahrzeuge, Wartezeit in Markttagen |
| `reparaturplan` | Fahrzeug, Befunde, Budget | je Mangel eine Reparaturart mit Qualitätsstufe, Kosten, Stunden, Haltbarkeit, Offenlegungsfolge |
| `aufbereitungsplan` | Fahrzeug, Marktwert | mögliche Schritte mit Kosten, Stunden, Wirkung – und ab welchem Kostenanteil es unwirtschaftlich wird |
| `mitarbeiterfehlerrisiko` | Mitarbeiter, Vorgang | Fehlerwahrscheinlichkeit je Art **mit den Ursachen**, die sie treiben |
| `delegationsrahmen` | Mitarbeiter, Aufgabe | was er allein darf, was Freigabe braucht, was verboten ist |
| `ausbaukosten` | Stufe, Standort | Kosten, Bauzeit, Platzbedarf, Kapazitätsausfall, neue laufende Kosten, sichtbare Veränderung |
| `fixkostendeckung` | Ausbaustand, Deckungsbeitrag | Fixkosten, Werkstattbeitrag, nötige Verkäufe – eine Division |
| `flaechenbilanz` | Standort | Grundstück, Gebäudegrundfläche, belegte Außenfläche, freie Fläche, Innennutzung je Gebäude |

Dazu **21 Ereignisse** (darunter `teilequalitaet_gewaehlt`, `pfusch_aufgefallen`, `smart_repair_durchgefuehrt`, `nacharbeit_angeordnet`, `hu_vorbereitung_durchgefuehrt`, `arbeitsplatz_gebaut`, `ausbau_geplant`, `flaeche_erschoepft`, `grundstueck_zugekauft`, `aufgabe_delegiert`, `krankmeldung_eingegangen`, `fixkostendeckung_berechnet`, `liquiditaetskrise_ueberwunden`), **31 Statistiken**, **2 Statistik-Einheiten** (`stunden`, `qm`), **1 Reparatur-Qualitätsstufe** (`nachbau`) und **2 Orte**.

**Keine neuen Personen.** Der Kanon erlaubt höchstens 18, und mit den beiden Ergänzungen aus W1 sind 18 vergeben. Dieses Kapitel arbeitet mit den vorhandenen Figuren – Jonas Wiegand als erste Aushilfe, Bruno Kessel als Fremdwerkstatt, Greta Dornegg für den Hof, Lena Dornegg für die Steuer, Ilka Marosch für Gutachten und Sibel Arlan für den Kredit. Ein Test prüft, dass keine Person hinzukommt.
