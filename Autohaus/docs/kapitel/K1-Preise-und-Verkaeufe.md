# K1 – Preise und Verkäufe (Realismus)

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Status:** Vorschlag (Claude). Alle Zahlen sind **Platzhalter**, aber jede ist aus den Recherchen R1 und R2 begründet oder ausdrücklich als Schätzung markiert.

**Dateien dieses Kapitels**

| Datei | Inhalt |
|---|---|
| `docs/kapitel/K1-Preise-und-Verkaeufe.md` | dieses Dokument |
| `daten/preismodell.json` | alle Parameter, maschinenlesbar, je Gruppe `_quelle`, je Einzelwert `_quellen` |
| `tools/preissim.py` | Formeln als importierbare Funktionen, Betriebssimulation, Prüfungen, Kommandozeile |
| `tools/test_preissim.py` | 80 Tests (Monotonie, Randfälle, Determinismus, Zielbereiche, Exploitschutz) |
| `daten/kanon_vorschlaege/k1_preismodell.json` | 14 Ereignisse, 9 Statistiken, 8 Schnittstellen, 1 Ort als Kanon-Ergänzung |

**Wie man die Zahlen dieses Kapitels selbst nachprüft** (Python 3.13, nur Standardbibliothek):

```
cd Autohaus
python3 tools/preissim.py --beispiele     # die Beispiele aus Abschnitt 15
python3 tools/preissim.py --anker         # Probe gegen die belegten Marktzahlen (Abschnitt 16.1)
python3 tools/preissim.py --strategien    # Strategievergleich (Abschnitt 16.2)
python3 tools/preissim.py --stufen        # Fortschrittsstufen (Abschnitt 17)
python3 tools/preissim.py --preisfenster  # Kalibrierprobe für die Elastizität k (Abschnitt 16.4)
python3 tools/preissim.py --pruefe        # alle Prüfungen, Exit-Code 0 = in Ordnung
python3 -m unittest tools.test_preissim   # alle Tests
```

**Kennzeichnung im Text:** **BELEGT** = Zahl aus einer Quelle in R1/R2 (mit Verweis, z. B. „R1 Q14“). **ABGELEITET** = aus belegten Zahlen gerechnet. **SCHÄTZUNG** = von mir gesetzt, begründet, aber ohne Quelle. **FREI** = reine Spielregel. Alles in diesem Kapitel ist **Vorschlag (Claude)**, solange der Projektinhaber es nicht bestätigt.

---

## Inhalt

1. Grundprinzipien
2. Zeitkompression: Marktzeit statt schneller Uhr
3. Zwei Preise: Angebotspreis und Transaktionspreis
4. Die Marktwert-Formel V
5. Zustand je Bauteil, Mängel und Historie
6. Preisspannen: wo man zu welchem Preis kauft und verkauft
7. Top-down-Kalkulation: der maximale Einkaufspreis
8. Kostenmodell
9. Verkaufswahrscheinlichkeit und Standzeit
10. Verhandlungsnachlass und Zahlungsbereitschaft
11. Kennzahlen mit Zielbereichen
12. Marktreaktionen: Trends, Saison, Ereignisse, Schocks
13. Preisbildung bei Mängeln und Betrug
14. Schutz vor Exploits und Inflation
15. Zwölf vollständig durchgerechnete Beispiele
16. Ergebnisse der Simulation
17. Fortschrittsreferenz und Belohnungsdeckel
18. Schnittstellen
19. Parametertabelle
20. Offene Kalibrierung
21. Kanon-Ergänzungen und Abgleich mit anderen Kapiteln

---

## 1. Grundprinzipien

**1.1 Realismus dort, wo er Spaß macht – und eine ehrliche Abweichung dort, wo er frustriert.**
Die wichtigste Einzelzahl der ganzen Recherche ist unbequem: Der deutsche Kfz-Handel verdient nach allen Kosten nur **1,0 bis 1,4 Prozent vom Umsatz** (BELEGT, R1 Q15, Q16; R2 §16: 1,1 Prozent). Der Grund ist ebenfalls belegt: Jedes Fahrzeug kostet rund **25 Euro je Standtag** (R1 Q13, Q14), und es steht im Mittel **55 bis 56 Tage** (R1 Q11). Das sind rund **1.400 Euro Standkosten je Fahrzeug** – mehr als die meisten Händler am Auto verdienen.

Ein Spiel, in dem der Spieler 15 Prozent je Auto behält, wäre **zehnfach zu großzügig** (R1 §3.3). Ein Spiel mit 1,1 Prozent wäre unspielbar, weil ein einziger Fehlkauf den ganzen Monat ruiniert (R2 §20.2). Dieses Kapitel nimmt deshalb die **echten Kostenstrukturen** (Standkosten, Aufbereitung, Gewährleistung, Steuer, Personal) und zielt auf die **Branchen-Zielgröße von 3 Prozent** Umsatzrendite statt auf den Ist-Wert von 1,1 Prozent (BELEGT als Zielgröße, R2 §16, Quelle 46). Der Zielkorridor ist **2 bis 4 Prozent**; ab 6 Prozent warnt die Prüfung, ab 8 Prozent schlägt sie fehl (R1 §5.3: „mehr als 5 Prozent ist zu großzügig“).

**1.2 Die Zeit ist der größte Kostenblock, nicht das Material.** (R2 §16) Daraus folgt die zentrale Spielerfahrung: Ein Auto, das steht, frisst Geld. Jede Entscheidung – Preis, Aufbereitung, Reparatur, Inseratsqualität – wirkt über die **Standzeit** auf den Gewinn. Das ist die eingebaute, realistische **Senke**, die eine unendliche passive Geldquelle verhindert.

**1.3 Deterministisch und erklärbar.** Jede Zahl entsteht aus einer Formel mit benannten Faktoren. Zufall gibt es nur über den **Seed** (gleicher Seed, gleiches Spiel) und nie ohne **benannte Ursache** (Spritpreis, Zinsanstieg, Rückruf …). Im Spiel kann der Spieler jeden Marktwert aufklappen und sieht dieselbe Faktorenliste, die in Abschnitt 15 steht. Die Kunden-KI benutzt **dieselben** Formeln und Preislabels wie der Spieler – keine Sonderrechte (Kanon-Leitplanke).

**1.4 Meisterschaft statt Glück.** Der Sog entsteht aus lernbaren Hebeln: genauer prüfen (kleinerer Schätzfehler), schneller aufbereiten (kürzere Standzeit), besser inserieren (höhere Sichtbarkeit), Saison und Region nutzen, top-down kalkulieren. Kein Hebel ist ein Würfel. Wo das Modell „Glück“ hat (welcher Tag ein Käufer kommt), ist der Erwartungswert sichtbar („erwartete Standzeit 56 Markttage“).

**1.5 Was bewusst NICHT abgebildet wird.** Echte Marken und echte Schwacke-Werte (Lizenzfragen), Echtzeit-Marktdaten, glücksspielartige Preisbildung, juristisch exakter merkantiler Minderwert, Farbe als Wertfaktor (der belegte Farbeffekt ist eine Scheinkorrelation mit der Laufleistung, R1 §2.4), Vorbesitzerzahl als Preisfaktor (nicht belegt, R1 §2.6; sie wirkt auf Vertrauen und Hinweise, nicht auf den Preis). Stadtpolitik bleibt zurückgestellt.

---

## 2. Zeitkompression: Marktzeit statt schneller Uhr

**Problem.** 56 echte Standtage passen nicht in eine Sitzung von 30 bis 90 Minuten. Das Vorbild beschleunigt die Uhr (rund eine Spielminute je Echtsekunde) und erzeugt damit Hektik – laut der Spielaufnahme des Inhabers kippt die Stimmung nach Minute 12.

**Lösung (Kanon `welt.marktzeit`, R1 §5.6).** Nicht die Uhr wird schneller, sondern die **Marktzeit** wird komprimiert. Ein **Spieltag** (Morgen, Tag, Abend; pausierbar, ohne Echtzeitdruck) enthält **7 Markttage**. Ein Markttag entspricht einem echten Tag Marktgeschehen.

| Größe | Wert | Herkunft |
|---|---|---|
| Marktzeitfaktor Z | 7 Markttage je Spieltag (einstellbar 3–10) | Kanon, R1 §5.6 |
| Spieljahr | 336 Spieltage = 12 Spielmonate × 28 | Kanon |
| Marktjahr | 336 Markttage = 12 Marktmonate × 28 | Festlegung K1 |
| Marktjahre je Spieljahr | 2.352 / 336 = **7** | ABGELEITET |
| Spielwoche | 7 Spieltage = 49 Markttage = 1,75 Marktmonate | ABGELEITET |

**Was in welcher Uhr läuft** (`preismodell.json` → `zeit.in_marktzeit` / `zeit.in_spielzeit`):

* **Marktzeit:** Standzeit, Standkosten, Verkaufswahrscheinlichkeit, Marktindex und Ursachen, Löhne, Miete, Versicherung, Werbung, Kreditzinsen, Inseratsgebühren, Ertragsteuer (je Marktquartal).
* **Spielzeit (Kalender):** Jahreszeit und Saisonfaktor, Fahrzeugalter, Quartalsabschluss, Steuerperiode im Kalender, Hauptquest – und die Kosten des **Winterlagers** für abgemeldete, nicht inserierte Fahrzeuge (Abschnitt 12.4).

**Warum das stimmt:** Alle Geldbeträge werden in Marktzeit gerechnet. Ein Auto, das 8 Spieltage steht, steht 56 Markttage und kostet 56 × 25 = 1.400 Euro Standkosten – genau wie in der Wirklichkeit. Die Wirtschaft stimmt also je Fahrzeug, obwohl nur 8 Spieltage vergehen. **Jahresraten** (Wertverlust, Zins) werden durch die 336 Markttage eines **Marktjahres** geteilt, nicht durch die 2.352 Markttage eines Spieljahres – sonst wären die Standkosten siebenfach zu klein (der Test `test_jahresraten_werden_durch_das_marktjahr_geteilt` sichert das ab).

**Sichtbarkeit:** Das Spiel zeigt immer beide Zahlen: „Tag 6 · 42 Markttage inseriert · 1.050 € Standkosten“. Keine versteckte Umrechnung (Kanon).

**Folge für den Wertverlust:** Das Fahrzeugalter läuft im Kalender. Ein Auto altert also in 56 Markttagen nur um 8 Spieltage. Der Wertverlust während der Standzeit wird deshalb **nicht** über das Alter, sondern **als Teil der Standkosten** verbucht (Abschnitt 8.1) – genau so, wie ihn die DAT-Standkosten auch enthalten (R1 Q13: „Wertverlust während der Standzeit“).

---

## 3. Zwei Preise: Angebotspreis und Transaktionspreis

**Der Widerspruch, der zur Mechanik wird** (R1 §1.1, R2 W2):

| Größe | Wert | Quelle |
|---|---|---|
| durchschnittlich **gezahlter** Preis aller 2025 in Deutschland verkauften Gebrauchtwagen | **18.310 €** | DAT-Report 2026 (R1 Q1) – BELEGT |
| durchschnittlicher **Angebotspreis** auf AutoScout24, 2025 | **27.787 €** | AutoScout24 (R1 Q2) – BELEGT |

Beide Zahlen stimmen. Die Lücke von rund 9.500 Euro hat zwei Ursachen:

1. **Mischungseffekt (der größere Teil):** Der DAT-Wert enthält alle Privatverkäufe, auch die vielen alten, billigen Autos, die nie in einem Händlerinserat erscheinen. Der Angebotspreis beschreibt den Händler-Onlinebestand mit einem Medianalter von 3,8 Jahren (R1 Q43).
2. **Verhandlungspuffer (der kleinere Teil):** Auf dem Schild steht mehr, als gezahlt wird. Üblich sind 2 bis 6 Prozent Nachlass (SCHÄTZUNG aus R1 §3.6).

**Im Spiel gibt es deshalb zwei getrennte Zahlen für jedes Fahrzeug:**

| Begriff | Formel | Bedeutung |
|---|---|---|
| **Marktwert V** | Abschnitt 4 | der erzielbare **Transaktionspreis**: „was das Auto wert ist“ |
| **Inseratsniveau I** | I = V × (1 + 0,05) | wo vergleichbare Fahrzeuge **ausgeschrieben** sind: „was auf dem Schild steht“ |

Der Inseratspuffer von **5 Prozent** (Bereich 3–6 Prozent) ist SCHÄTZUNG aus dem üblichen Nachlass. Die Segment-Anker des Kanons wurden aus Angebotspreisen zurückgerechnet und liegen deshalb auf dem **Inseratsniveau**; die Formel rechnet sie mit dem Faktor N = 1/1,05 = **0,952** auf das Transaktionsniveau herunter (`niveau.faktor_anker_zu_marktwert`).

**Was der Spieler sieht** (Marktbericht am Abend, Ereignis `marktbericht_erstellt`): „Kompaktklasse: inseriert im Schnitt 19.300 €. Tatsächlich erzielt: 18.400 €.“ Der Spieler lernt daraus die echte Marktlogik: Das Schild ist ein Verhandlungsangebot, kein Wert.

**Preislabels mit offenen Schwellen.** Die Börsen halten ihre Schwellen geheim (R1 Q38). Das Spiel macht sie öffentlich; Bezugsgröße ist das Inseratsniveau I, die Abweichung a = (Preis − I) / I:

| Label (Kanon-ID) | Abweichung a |
|---|---|
| `toppreis` | a ≤ −10 % |
| `guter_preis` | −10 % < a ≤ −4 % |
| `fairer_preis` | −4 % < a ≤ +4 % |
| `erhoeht` | +4 % < a ≤ +12 % |
| `hoch` | a > +12 % |

Spieler und Kunden-KI sehen **dieselbe** Regel (R1 §5.4).

---

## 4. Die Marktwert-Formel V

### 4.1 Überblick

Der Marktwert wird in drei Schritten gebildet. Jeder Faktor ist eine Zahl um 1,0 (1,0 = neutral).

**Schritt 1 – Grundwert G** (was ein Auto dieses Segments, Alters und dieser Laufleistung grundsätzlich wert ist):

```
G = Anker(Segment) × N × f_Alter × f_km
falls fahrbereit:  G = max(G, Bodenwert)
```

**Schritt 2 – Wert vor Mängeln W** (alles, was den Wert dieses einen Autos besonders macht):

```
W = G × f_Optik × f_Ausstattung × f_Antrieb × f_Marke × f_Saison × f_Region × f_Historie × f_Nachfrage
```

**Schritt 3 – Marktwert V** (bekannte technische Mängel werden als Euro-Betrag abgezogen):

```
V = max( Schrottwert ;  W − min( Mängelabzug ; 0,75 × W ) )
I = V × 1,05            (Inseratsniveau)
```

Die Kanon-Schnittstelle `marktwert(fahrzeug, tag)` liefert V **und** alle Teilfaktoren, damit das Spiel jede Zahl erklären kann.

### 4.2 Segment-Anker und Niveau

Die Anker stehen im Kanon (`segmente.neupreis_anker_eur`): Kleinstwagen 18.000, Kleinwagen 24.000, Kompaktklasse 36.000, Mittelklasse 48.000, Obere Mittelklasse 62.000, Oberklasse 115.000, SUV/Geländewagen 55.000, Transporter 45.000, Cabrio/Roadster 55.000, Sportwagen/Coupé 75.000 Euro. Vier davon sind laut Kanon Schätzungen; die Probe in Abschnitt 16.1 prüft sie gegen die belegten Segmentpreise (R1 Q9, Q10).

### 4.3 Alterskurve mit Bodenwert

Die Kurve rechnet den **relativen** Verfall je Jahr (vom Restwert, nicht vom Neupreis), weil nur das eine Kurve ergibt, die bei alten Autos nicht negativ wird (R1 §1.2).

| Abschnitt | Verfall je Jahr (Referenz) | Herkunft |
|---|---|---|
| Jahr 1 | **24 %** | BELEGT (R1 Q3: 24 %, Q5: bis 25 %) |
| Jahr 2 bis 5 | 12 % | SCHÄTZUNG, geprüft gegen DAT-BEV 49 % nach 3 Jahren (R1 Q25) |
| Jahr 6 bis 12 | 8 % | SCHÄTZUNG (R1 Q3: „danach 5–6 %“, Q7: 5–8 %) |
| ab Jahr 13 | 5 % | SCHÄTZUNG |

Die Rate wird mit drei Faktoren multipliziert (alle im JSON):

* **Wertverlustklasse des Segments** (Kanon): sehr langsam 0,78 · langsam 0,85 · mittel 1,00 · schnell 1,15 · sehr schnell 1,30.
* **Antrieb:** Elektro 1,30 bis Jahr 4, danach 0,80 (R1 Q25: Restwerte stabilisieren sich) · Vollhybrid 0,85 (R1 Q8: bestes Segment) · Diesel 1,03 · Plug-in 1,15 · Autogas 1,10.
* **Wertverlusttendenz der Marke** (Kanon): 0,88 bis 1,12.

**Referenzkurve Kompaktklasse, Benzin** (aus `alterskurve()` ausgegeben):

| Alter | 0 | 1 | 2 | 3 | 5 | 8 | 10 | 12 | 15 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|
| Restwert | 1,000 | 0,760 | 0,669 | 0,589 | 0,456 | 0,355 | 0,300 | 0,254 | 0,218 | 0,169 |

Zum Nachrechnen: 0,76 × 0,88 = 0,6688; × 0,88 = 0,5885; Jahr 6 bis 8: 0,4558 × 0,92³ = 0,3549.

**Bodenwert** (R1 §4 Plausibilitätskontrolle, R1 §5.1): Ein fahrbereites Auto fällt nicht unter seinen Nutzwert. Ein 15 Jahre alter Golf mit 157.000 km kostet privat noch rund 8.600 Euro (R1 Q37), die reine Kurve gäbe viel weniger.

```
Schrottwert = 1,2 % × Anker, mindestens 250 €, höchstens 1.500 €
Bodenwert   = 1.200 € × Nutzwertfaktor(Segment) + Schrottwert      (nur wenn fahrbereit)
```

Nutzwertfaktor: Kleinstwagen 0,7 · Kleinwagen 0,9 · Kompakt/Mittelklasse 1,0 · Obere Mittelklasse 0,9 · Oberklasse 0,8 · SUV 1,3 · Transporter 1,6 · Cabrio/Sportwagen 1,4 (SCHÄTZUNG: ein alter Transporter bleibt nutzbar, ein alter Kleinstwagen kaum).

**Oldtimer:** Ab 30 Jahren steigt der Wert um 1,2 Prozent je Jahr, höchstens auf das 1,45-Fache – aber **nur** in Zustandsstufe 1 bis 2 und nur bei Sportwagen, Cabrio, SUV/Geländewagen und Transporter. Begründung: Der Deutsche Oldtimer-Index stieg nur um 1,85 Prozent (R1 Q22), einzelne Youngtimer verloren bis 52 Prozent (R1 Q24). **Alte Autos sind keine sichere Geldanlage.**

### 4.4 Kilometerfaktor

```
Norm = 14.000 km × Alter
Δ = km − Norm
Δ ≤ 0:  f_km = 1 + min(12 % ; 1 % × |Δ| / 10.000)
Δ > 0:  f_km = 1 − 1,5 % × (Teil von Δ bis 150.000 km)/10.000 − 2,5 % × (Teil darüber)/10.000
Schwellen: je −2 % bei 100.000, 150.000 und 200.000 km
Untergrenze: 0,45
```

Herkunft: 1–2 Prozent je 10.000 km (R1 Q6), linear bis 150.000 km und danach steiler (R1 Q7), Schwellen bei 100.000 und 150.000 km (R1 Q7; 200.000 ist Fortschreibung). Die Normlaufleistung 14.000 km/Jahr ist SCHÄTZUNG, gegengerechnet am Median 3,8 Jahre / 48.500 km (R1 Q43) = 12.800 km/Jahr.

**Beispiel 8 Jahre alt (Norm 112.000 km):**

| km | 60.000 | 90.000 | 99.999 | 100.000 | 112.000 | 132.000 | 149.999 | 150.000 | 200.000 |
|---|---|---|---|---|---|---|---|---|---|
| f_km | 1,052 | 1,022 | 1,012 | **0,992** | 0,980 | 0,951 | 0,924 | **0,906** | 0,770 |

Der Sprung von 99.999 auf 100.000 km ist Absicht: Der Spieler lernt, **vor** der Schwelle zu verkaufen (R1 §5.1).

### 4.5 Ausstattung

Ausstattung wird in allen Quellen genannt, aber nirgends beziffert (R1 §2.3). Deshalb wenige Gruppen mit kleinen Zuschlägen (alle SCHÄTZUNG):

| Gruppe | Zuschlag |
|---|---|
| basis | 0 % |
| komfort | +3,0 % |
| sicherheit | +2,5 % |
| infotainment | +2,0 % |
| zugkraft (Anhängerkupplung, Allrad) | +2,5 % |
| winter | +2,0 % |
| optik | +1,5 % |
| sonderaufbau (nur Transporter, SUV) | +3,5 % |

```
f_Ausstattung = 1 + min(12 % ; Σ Zuschläge) × max(0,25 ; 1 − 0,06 × Alter)
```

Ausstattung altert: Mit 8 Jahren wirkt nur noch die Hälfte (1 − 0,48 = 0,52). Beispiel B1: Komfort 3 % × 0,52 = **+1,56 %** → f = 1,0156. Die größere Wirkung der Ausstattung liegt bewusst in der **Nachfrage je Kundentyp** (Kapitel K2), nicht im Preis.

### 4.6 Antrieb

| Antrieb | Preisfaktor | Standzeitfaktor (Abschnitt 9) |
|---|---|---|
| Benzin | 1,00 | 1,00 |
| Diesel | 0,96 (in der Umweltzone Grauthal-Mitte zusätzlich × 0,92) | 0,90 |
| Mild-Hybrid | 1,01 | 1,00 |
| Vollhybrid | 1,05 | 1,06 |
| Plug-in-Hybrid | 0,95 | 0,85 |
| Elektro | 1,00 | 1,12 |
| Autogas | 0,93 | 0,80 |

Preisfaktoren sind SCHÄTZUNG aus den Angebotspreisen je Antrieb (R1 Q9). Die Standzeitfaktoren sind BELEGT: E-Autos stehen rund 4 Tage kürzer (53 gegen 59 Tage, R1 Q25), Diesel länger (86 bis 98 Tage Bestandsdauer, R1 Q14, R2 §16).

**Batteriezustand** (Elektro, Plug-in, Vollhybrid): belegt gut × 1,05 · belegt mittel × 0,98 · **unbelegt × 0,88** · belegt schwach × 0,78. Der unklare Batteriezustand gilt als größtes Kaufhemmnis (R1 §2.5, Inhalt der Meldung ungeprüft). Spielwirkung: Ein Batteriezertifikat ist eine lohnende Investition (Beispiel B6/B7: **2.905 Euro** Unterschied im Marktwert).

### 4.7 Marke

Die Marken sind erfunden (Kanon). Preisfaktoren: Vorlander 1,00 · Mirell 0,99 · Berghauer 1,02 · Kaldra 0,94 · Nirako 1,04 · Valtor 1,01 · Torrek 1,06 · Nuvolt 0,97 (FREI, dienen der Lesbarkeit). Die Teilepreisklasse der Marke (Kanon) wirkt auf die Reparaturkosten: niedrig 0,85 · mittel 1,00 · hoch 1,25 · sehr hoch 1,60.

### 4.8 Saison

```
f_Saison(Segment, Monat) = 1 + Amplitude × cos( 2π × (Monat − Hochmonat) / 12 )
```

| Segment | Amplitude | Hochmonat | Tiefmonat |
|---|---|---|---|
| Cabrio/Roadster | ±10 % | Mai | November |
| Sportwagen/Coupé | ±8 % | Juni | Dezember |
| SUV/Geländewagen | ±5 % | Dezember | Juni |
| Transporter | ±3 % | März | September |
| alle übrigen | ±2,5 % | April | Oktober |

Richtung BELEGT durch C-Quellen (R1 Q35: Cabrio im Winter günstig, SUV/Allrad im Hochsommer günstig, allgemein November bis Februar günstig); die Amplituden sind SCHÄTZUNG (R1 §2.9: keine Quelle liefert eine Monatskurve). Die Saison bewegt die **Nachfrage** 1,6-mal stärker als den Preis (Abschnitt 9), weil Händler ihre Preise langsamer anpassen als Kunden ihre Kaufabsicht (SCHÄTZUNG).

### 4.9 Region

Vier Regionen (Kanon). Grundfaktor: Grauthal-Mitte 1,03 · Walbek 0,97 · Seegrund 1,03 · Oberdorne 0,98. Liegt das Segment im **Nachfrageschwerpunkt** der Region (Kanon `nachfrage_schwerpunkt`), gilt × 1,04, sonst × 0,97; Grenzen 0,93 bis 1,07. Begründung: regionale Streuung von ±5 bis ±10 Prozent, modellabhängig (R1 Q33: Enyaq NRW gegen BW 12,7 Prozent). Beispiel Kompaktklasse: Walbek 0,97 × 1,04 = **1,0088**, Grauthal-Mitte 1,03 × 1,04 = 1,0712 → gedeckelt **1,07**.

### 4.10 Nachfrage-Index im Preis

```
roh = Marktindex(Segment, Markttag, Marke) × Antriebsindex(Antrieb, Markttag) × Trend(Segment, Spieljahr)
f_Nachfrage = 1 + 0,35 × (roh − 1)
```

Nur ein gutes Drittel einer Marktbewegung schlägt auf den Preis durch; der Rest wirkt auf die Verkaufswahrscheinlichkeit (Abschnitt 9). Marktindex, Ursachen und Trend stehen in Abschnitt 12.

### 4.11 Historie: Unfall, Tacho, Lücken, HU, Scheckheft

| Merkmal | Faktor | Herkunft |
|---|---|---|
| deklarierter Unfall: Bagatelle (Reparatur ≤ 750 €) | 1,00 | Bagatellgrenze (R1 Q19), 750 € SCHÄTZUNG |
| deklarierter Unfall: leicht / mittel / schwer | 0,92 / 0,85 / 0,75 | SCHÄTZUNG 8–25 % je Schwere (R1 §2.7) |
| Tachomanipulation **nachgewiesen** | 0,80 | SCHÄTZUNG |
| je Historienlücke | 0,97, Untergrenze 0,88 | SCHÄTZUNG (R2 §7) |
| keine gültige HU / HU überfällig / HU frisch (≤ 84 Markttage) | 0,96 / 0,94 / 1,015 | SCHÄTZUNG (R2 §6) |
| Scheckheft vollständig | 1,02 | SCHÄTZUNG (R1 Q20 nennt den Faktor, ohne Zahl) |
| Wasserschaden | 0,70 | SCHÄTZUNG (R2 §17) |
| Vorbesitzer | **wirkt nicht auf den Preis** | R1 §2.6, §5.7 |

Ein **verschwiegener** Unfall senkt V nicht – der Markt weiß nichts davon. Er wirkt über die Zahlungsbereitschaft, sobald er aufgedeckt wird (Abschnitt 10 und 13).

---

## 5. Zustand je Bauteil, Mängel und Historie

### 5.1 Die Skala

Der Kanon kennt **9 Baugruppen** und **5 Zustandsstufen** (1 neuwertig, 2 gut, 3 gebraucht, 4 mangelhaft, 5 nicht fahrbereit). Für Gebrauchtwagen gibt es keine offizielle Notenskala mit Prozentwerten (R1 §2.2); die einzige Quelle nennt +10 % für Note 1 und −40 % für Note 5 (R1 Q45, Stufe C). K1 übersetzt die Skala deshalb nicht in einen Gesamtprozentsatz, sondern trennt zwei Wirkungen.

### 5.2 Optik als Faktor

Die Optik-Baugruppen wirken prozentual, gewichtet:

| Baugruppe | Gewicht |
|---|---|
| Lack | 0,40 |
| Innenraum | 0,35 |
| Karosserie | 0,15 |
| Reifen | 0,10 |

Abschlag je Stufe: Stufe 1 −4 % (also ein Zuschlag) · Stufe 2 0 · Stufe 3 4,5 % · Stufe 4 10 % · Stufe 5 16 %.

```
f_Optik = 1 − Σ Gewicht × Abschlag(Stufe),   begrenzt auf 0,84 bis 1,06
```

Beispiel B2 (Lack 4, Innenraum 4): 1 − (0,40 × 0,10 + 0,35 × 0,10) = 1 − 0,075 = **0,925**. Kalibriert gegen die belegte Preiswirkung einer Aufbereitung von bis zu 15 Prozent (R2 §13, Quelle 78).

### 5.3 Technik als Euro-Abzug

Für jede **technische** Baugruppe (Motor, Getriebe, Fahrwerk, Bremsen, Elektrik, Karosserie) in Stufe 3 oder schlechter zieht der Markt die Reparaturkosten einer **freien Fremdwerkstatt** ab, mit Risikoaufschlag:

```
Mängelabzug = Σ Reparaturkosten(Baugruppe, Standard, freie Werkstatt) × 1,15
```

Der Aufschlag von 15 Prozent (SCHÄTZUNG) bildet ab, dass ein Käufer Risiko und Aufwand mitbezahlt haben will. Der Abzug ist auf 75 Prozent von W gedeckelt, und V fällt nie unter den Schrottwert.

### 5.4 Warum Optik und Mängel getrennt sind

Wäre „Motorschaden“ ein Prozentabschlag, dann verlöre ein teures Auto durch denselben Motorschaden mehr Euro als ein billiges – obwohl die Reparatur gleich viel kostet. Der Markt rechnet aber in Euro: „Der braucht einen Motor für 2.300 Euro.“ Die Trennung bringt drei Vorteile:

1. **Der Reparatur-Flip wird lesbar.** Der Spieler sieht: Abzug 2.634 €, eigene Reparatur 1.970 € (eigene Werkstatt, günstigerer Stundensatz) – die Differenz von 664 € ist sein Vorteil, nicht ein undurchsichtiger Prozentwert (Beispiel B3).
2. **Billige Autos mit großem Mangel sind fast wertlos** – realistisch und spielerisch klar (Beispiel B12: Rost an der Karosserie, Abzug 1.425 € bei einem Wert vor Mängeln von 1.956 €).
3. **Aufbereitung kann nie Technik heilen.** Sie hebt nur Optikstufen (Kanon-Schnittstelle `aufbereitungswirkung`); der Test `test_aufbereitung_hebt_nie_die_technik` sichert das ab.

Die Karosserie zählt zu beiden Gruppen (Kanon `bauteile.wirkung = beides`): Sie wirkt mit Gewicht 0,15 auf die Optik **und** ab Stufe 3 als Euro-Abzug.

### 5.5 Was der Spieler nicht weiß

Der Marktwert V wird immer mit dem **wahren** Zustand gerechnet. Der Spieler kennt ihn beim Einkauf nicht genau, sondern schätzt ihn. Wie genau, hängt von seiner Prüfstufe ab (Abschnitt 7.3, Kapitel K9). Im Spiel entsteht so die Kernfrage des Einkaufs: „Wie sicher bin ich mir?“ – ohne Würfel, denn mehr Prüfung kostet Geld und Zeit und verkleinert den Fehler messbar.

---

## 6. Preisspannen: wo man zu welchem Preis kauft und verkauft

### 6.1 Einkauf: erwarteter Abschlag je Quelle

Ein Angebot kommt mit einem Preis, der um einen Abschlag unter dem Marktwert V liegt:

```
Abschlag = Grundabschlag(Quelle) ± 10 Prozentpunkte (gleichverteilt, Seed)
         + Kleinbetragszuschlag
         − eigener Einkaufsdruck (Abschnitt 14)
begrenzt auf 0 bis 60 %
Angebotspreis = V × (1 − Abschlag)      bei der Händlerauktion zusätzlich + 250 € + 1 %
```

| Quelle (Kanon) | Grundabschlag | Spanne | Herkunft |
|---|---|---|---|
| Privatinserat | 25 % | 15–35 % | R1 §5.3, R2 §9: 15–35 % – BELEGT als Bandbreite (C) |
| Händlerauktion | 24 % | 14–34 % | Händlereinkaufspreis (R2 Quelle 61), Kommission ab 250 € (R2 Quelle 66) |
| Inzahlungnahme | 32 % | 22–42 % | R1 §3.7: 20–40 % – SCHÄTZUNG |
| Insolvenzposten | 36 % | 26–46 % | SCHÄTZUNG |
| Behördenverkauf | 32 % | 22–42 % | SCHÄTZUNG |
| Leasingrückgabe | 20 % | 10–30 % | SCHÄTZUNG (gepflegte, junge Fahrzeuge) |
| Händlerkollege | 12 % | 2–22 % | SCHÄTZUNG (der Kollege will auch verdienen) |
| Import | 22 % | 12–32 % | SCHÄTZUNG, plus Prüfkosten 150/350 € (R2 §12) |
| Nachlass (Erbschaft) | 30 % | 20–40 % | SCHÄTZUNG |

**Kleinbetragszuschlag** (BELEGT ist genau ein Punkt: bei Fahrzeugen um 3.000 € bietet der Händler oft nur rund die Hälfte, R1 Q31, R2 §9):

```
falls V < 9.000 €:  Abschlag += (58 % − Grundabschlag) × (1 − V / 9.000)
```

Probe: Privatinserat, V = 3.000 € → 25 % + 33 % × 0,667 = **47 %** – das trifft die belegten „rund 50 Prozent“. Bei 9.000 € und darüber entfällt der Zuschlag. Grund (R2 §9): Aufbereitung, Standkosten und Gewährleistung sind bei einem 3.000-€-Auto prozentual dramatisch höher als bei einem 30.000-€-Auto.

### 6.2 Verkauf: die Preisebenen eines Fahrzeugs

Am Beispiel B1 (Kompaktklasse, 8 Jahre, V = 12.327 €):

| Ebene | Formel | Betrag |
|---|---|---|
| Großhandelsgebot (Abgabe nach unten) | 0,82 × V − 150 € | 9.958 € |
| erwarteter Einkauf privat | V × (1 − 25 %), Spanne 15–35 % | 9.245 € (8.013 – 10.478 €) |
| erwarteter Einkauf Inzahlungnahme | V × (1 − 32 %) | 8.382 € |
| **max. Einkaufspreis des Lehrbuchhändlers** | Abschnitt 7 | **9.078 €** |
| Marktwert V = erwarteter Transaktionspreis | Abschnitt 4 | 12.327 € |
| Inseratsniveau I | V × 1,05 | 12.944 € |
| Inseratspreisvorschlag für 56 Markttage | Abschnitt 9.4 | 13.099 € |
| Zahlungsbereitschaft eines Händlerkollegen | V × (1 − 18 % Typ + 5 % Passung + 3 % Vertrauen), Abschnitt 10 | 11.095 € |

**Zwei Beobachtungen, die das Spiel tragen:**

1. Der Lehrbuchhändler darf höchstens 9.078 € zahlen, das typische Privatangebot liegt bei 9.245 € (Spanne 8.013 bis 10.478 €). **Nur rund 43 Prozent der Angebote** lohnen sich überhaupt, und um die besten davon konkurrieren Wettbewerber (Abschnitt 14). Der Einkauf ist damit eine echte Auswahl, kein Durchwinken.
2. Das Großhandelsgebot (9.958 €) liegt **über** dem maximalen Einkaufspreis. Ist der Großhandel dann nicht eine Geldmaschine? Nein: Das Gebot kommt erst ab 60 Markttagen (`grosshandel.angebot_ab_markttage`), es gibt keine Gewährleistung, aber Aufbereitung, Nebenkosten und 60 Tage Standkosten sind dann längst bezahlt. In der Simulation ist jede Großhandelsabgabe im Mittel ein Verlust (Test `test_grosshandel_ist_immer_ein_verlustausgang`).

---

## 7. Top-down-Kalkulation: der maximale Einkaufspreis

### 7.1 Die Branchenlogik

Händler rechnen „top down“: vom erzielbaren Marktpreis abwärts (R1 §3.4, TÜV Süd/WKO). Das ist die Kernkompetenz, die das Spiel beibringt.

```
Max. Einkaufspreis = V
                   − Reparatur
                   − Aufbereitung
                   − erwartete Standkosten
                   − Gewährleistungsrücklage
                   − Nebenkosten (Transport, Inserat, Prüfung, ggf. HU)
                   − Zielertrag
                   − Umsatzsteuer auf die Marge
```

### 7.2 Die Steuer macht daraus den Faktor 1,19

Mit Differenzbesteuerung (§ 25a UStG, R2 §4) steckt in der Marge (V − EK) die Umsatzsteuer **19/119 der Marge**. Nach der Steuer bleiben 100/119 der Marge. Diese müssen alle Kosten S und den Zielertrag decken:

```
(V − EK) × 100/119 = S      ⇒      EK = V − 1,19 × S
S = Reparatur + Aufbereitung + Standkosten + Gewährleistung + Nebenkosten + Zielertrag
```

Das ist exakt, keine Näherung. Das Spiel zeigt die Zeile so: „× 1,19 wegen Umsatzsteuer auf die Marge“.

### 7.3 Die Bausteine

| Baustein | Formel | Abschnitt |
|---|---|---|
| V nach Arbeit | Marktwert nach Reparatur (Technik auf Stufe 2) und Aufbereitung | 4, 8.3 |
| erwartete Standtage | Zielstandzeit 56 + Reparaturdauer + Aufbereitungsdauer | 8.1, 9 |
| Standkosten | Tagessatz × erwartete Standtage | 8.1 |
| Gewährleistung | Rücklage je Verkauf | 8.5 |
| Nebenkosten | Transport 100 € + Inseratsgebühr 22 € je 28 Markttage + Prüfkosten + HU-Erwartung (falls keine HU) + 250 € bei Auktion | 8.6 |
| **Zielertrag** | 300 € + 5,5 % × V, begrenzt auf 3 % bis 13 % von V | unten |

**Begriffe, die oft verwechselt werden** (R2 §16, Widerspruch W6):

| Begriff | Definition | Zielbereich |
|---|---|---|
| **Handelsspanne** | VK − EK | 10–20 % vom VK (R2: 5–15 %, R1: 10–20 %) |
| **Rohertrag** | Handelsspanne − Umsatzsteuer − Reparatur − Aufbereitung − Nebenkosten − Gewährleistung | real unter 7 % (R2 Quelle 47) |
| **Deckungsbeitrag je Fahrzeug** | Rohertrag − Standkosten | 1,5–4 % |
| **Zielertrag** | der geplante Deckungsbeitrag in der Top-down-Rechnung | 3–13 % von V |
| **Umsatzrendite des Betriebs** | (alle Deckungsbeiträge + Werkstatt + Zusatzgeschäft − Fixkosten − Zinsen − Ertragsteuer) / Umsatz | 2–4 % |

Hinweis zur Benennung: Im JSON heißt der Zielertrag aus historischen Gründen `einkauf.zielrohertrag_*` und die Kanon-Schnittstelle `max_einkaufspreis(fahrzeug, zielrohertrag_prozent)`. Gemeint ist immer der **Deckungsbeitrag nach Standkosten**, den der Händler mindestens behalten will.

**Warum Grundbetrag plus Anteil?** Ein fester Prozentsatz wäre bei billigen Autos absolut zu klein und bei teuren zu groß. Mit 300 € + 5,5 %:

| V | 2.000 € | 5.000 € | 10.000 € | 20.000 € | 40.000 € |
|---|---|---|---|---|---|
| Zielertrag | 260 € (13 %, Deckel) | 575 € (11,5 %) | 850 € (8,5 %) | 1.400 € (7 %) | 2.500 € (6,25 %) |

Gegenprobe: US-Händler erzielen 1.409 bis 1.634 US-Dollar Rohertrag je Gebrauchtwagen (R1 Q17). Der Zielertrag eines 20.000-€-Fahrzeugs liegt mit 1.400 € **nach** Standkosten in derselben Größenordnung – bewusst leicht darüber, weil das Spiel 3 statt 1,1 Prozent Rendite anstrebt.

### 7.4 Schätzfehler und Prüfstufe

Der Händler kennt V beim Einkauf nicht genau. Seine Schätzung weicht um einen dreieckverteilten Fehler zwischen −s und +s ab (häufig klein, selten groß):

| Prüfstufe | Kosten | Dauer | Schätzfehler s |
|---|---|---|---|
| Sichtprüfung | 0 € | 0 | ±25 % |
| Probefahrt | 0 € | 0 | ±16 % |
| Technikprüfung | 49 € | 1 Markttag | ±9 % |
| Vollcheck | 89 € | 1 Markttag | ±4 % |
| Gutachten | 299 € | 3 Markttage | ±1,5 % |

Kosten BELEGT (R2 §8: DEKRA ab 49 €, TÜV Nord 89 €, ADAC bis 299 €); „jeder vierte Händler hat Probleme bei der Preisfindung“ (R2 Quelle 60) begründet die 25 Prozent. Die Abstufung ist SCHÄTZUNG und gehört inhaltlich zu Kapitel K9. Der Händler entscheidet mit seiner Schätzung, bezahlt aber den echten Preis und verkauft zum echten Wert – genau das macht Prüfen zum wichtigsten Meisterschaftshebel im Einkauf.

---

## 8. Kostenmodell

### 8.1 Standkosten je Markttag

Belegt ist die **Summe**: rund 25 € je Pkw und Standtag (DAT-Barometer, R1 Q13, Q14; abweichend 30 €, R2 W5). Belegt ist auch die **Zusammensetzung**: Wertverlust während der Standzeit, Finanzierung, Fläche, Standschäden (R1 Q13). K1 baut die Summe aus diesen Teilen nach:

```
Satz = Stellplatz(Region) × Flächenfaktor(Rang) + 3 € Pflege und Standschäden
     + (Verfallsrate × Klassenfaktor + 7,5 % Zins) × V / 336
begrenzt auf 6 € bis 120 € je Markttag
Standkosten = Satz × Markttage
```

| Teil | Wert | Herkunft |
|---|---|---|
| Stellplatz je Markttag | Grauthal-Mitte 11 € · Seegrund 9 € · Walbek 7 € · Oberdorne 6 € | SCHÄTZUNG (Kanon: teure Flächen in der Innenstadt) |
| Flächenfaktor je Rang | Hinterhof 0,3 (geerbter eigener Hof) · Kleinhändler 0,8 · Fachhändler 1,0 · ab Vertragspartner 0,95 bis 0,80 | FREI, begründet mit dem Kanon (Eigentum gegen Miete, Mengenrabatt) |
| Pflege und Standschäden | 3 € | SCHÄTZUNG (R1 Q13 nennt den Posten ohne Zahl) |
| Verfallsrate | Rate der Alterskurve für das aktuelle Alter (12 % / 8 % / 5 %) × Klassenfaktor | aus Abschnitt 4.3 |
| Finanzierungszins | 7,5 % im Jahr | SCHÄTZUNG, identisch mit der Einkaufsfinanzierung (keine Doppelrechnung) |

**Probe am Durchschnittsfahrzeug** (Mittelklasse, 3,8 Jahre, Angebotspreis 27.787 €, also V = 27.787 / 1,05 = 26.464 €, Walbek):
7 + 3 + (12 % + 7,5 %) × 26.464 / 336 = 10 + 15,36 = **25,36 € je Markttag** – Ziel 25 € (+1,4 %). Bei 56 Markttagen: **1.420 €** gegen belegte 1.400 €.

**Folge:** Billige Autos sind billig zu halten (B2: 11,73 €/Tag), teure teuer (B9: 31,41 €/Tag). Ein 4.000-€-Auto, das 120 Tage steht, kostet trotzdem rund 1.400 € (11,50 € × 120) – bei einem Wert von 4.000 € ist das der Ruin. Das ist die realistische Bremse gegen „einfach alles kaufen“.

### 8.2 Aufbereitung

| Umfang | Kosten (Kompaktklasse) | Dauer | Wirkung | Herkunft |
|---|---|---|---|---|
| keine | 0 € | 0 | – | – |
| basis | 180 € | 3 Markttage | Lack und Innenraum um 1 Stufe, bestenfalls Stufe 2 | 3 Tage = belegter Zielwert (R2 Quelle 54) |
| standard | 450 € | 7 Markttage | Lack, Innenraum, Reifen, Karosserie um 1 Stufe, bestenfalls Stufe 2 | 250–750 € (R2 Quelle 76–78), Dauer SCHÄTZUNG |
| premium | 820 € | 12 Markttage | dieselben Baugruppen um 2 Stufen, bestenfalls Stufe 1 | bis 825 € (R2 Quelle 78) |

Segmentfaktor auf die Kosten: Kleinstwagen 0,8 bis Oberklasse 1,45 (SCHÄTZUNG). **Deckel der Preiswirkung: +15 %** (BELEGT, R2 Quelle 78: „gepflegter Gebrauchtwagen erzielt bis zu 15 Prozent mehr“). **Unwirtschaftlich**, wenn die Kosten 12 Prozent des Werts übersteigen (R2 §13: „bei niedrigpreisigen Fahrzeugen oft unwirtschaftlich“). Hebel: Je 2,5 Markttage kürzere Durchlaufzeit ein Lagerumschlag mehr im Jahr (BELEGT, R2 Quelle 55) – ein messbarer Meisterschaftsfortschritt. Fehlt eine Hebebühne, warten Fahrzeuge je 4 Markttage länger (SCHÄTZUNG; erklärt die belegte Lücke zwischen Bestands- und Inseratsdauer von 16 bis 42 Tagen, R2 §16, als Kapazitätsproblem).

### 8.3 Reparatur mit Stundensatz

```
Teile  = Teilebasis(Baugruppe) × Segmentfaktor × Markenteilefaktor × Stufenfaktor × Qualitätsfaktor
Arbeit = Stunden(Baugruppe, Stufe 4) × Stufenfaktor × Stundensatz × (1,2 bei Hochvolt-Antrieben)
Reparatur = Teile + Arbeit
Dauer = Stunden × 0,45 Markttage
```

| Größe | Werte | Herkunft |
|---|---|---|
| Stundensatz | eigene Werkstatt 55 € · frei 95 € · markengebunden 150 € · GDV-Gutachtensatz 202 € | 202 € BELEGT (R1 Q27); 95/150 € aus R2 §20.2 (SCHÄTZUNG); 55 € = Mechanikerlohn 3.100 € + 22 % Arbeitgeberanteil auf rund 6 produktive Stunden (ABGELEITET) |
| Hochvolt-Aufschlag | +20 % | Richtung BELEGT (ZDK, R2 Quelle 81), Höhe SCHÄTZUNG |
| Stufenfaktor | Stufe 1–2: 0 · 3: 0,35 · 4: 1,0 · 5: 1,8 | SCHÄTZUNG |
| Qualitätsfaktor (Kanon `reparatur_qualitaetsstufen`) | Notlösung 0,35 · Standard (Gebrauchtteil) 1,0 · Neuteil 1,55 | SCHÄTZUNG; Notlösung erhöht das Reklamationsrisiko (+20 %) |

Teilebasis (Kompaktklasse, Stufe 4) und Arbeitsstunden: Motor 1.800 € / 8,0 h · Getriebe 1.400 € / 6,5 h · Karosserie 900 € / 7,0 h · Elektrik 650 € / 3,5 h · Lack 500 € / 5,0 h · Fahrwerk 420 € / 3,0 h · Reifen 380 € / 0,8 h · Innenraum 300 € / 2,0 h · Bremsen 280 € / 1,5 h (alle SCHÄTZUNG; Kapitel K10 verteilt diese Baugruppenwerte auf die 41 Einzelmängel des Kanons).

**Gegenprobe:** Ein Motorschaden an einer Vorlander-Kompaktklasse (Teilepreise niedrig, 0,85) kostet in der eigenen Werkstatt 1.800 × 0,85 + 8 × 55 = **1.970 €**, in der freien Werkstatt 1.530 + 8 × 95 = 2.290 €. Der durchschnittliche Pkw-Sachschaden liegt laut GDV bei rund 4.600 € (R1 Q27) – ein Motortausch an einem Mittelklassewagen liegt mit 1.800 × 1,2 + 8 × 95 = 2.920 € plausibel darunter.

### 8.4 Hauptuntersuchung (HU)

Gebühr **163 €** (Bandbreite 143–170 €), Nachprüfung 20 €, Intervall 24 Monate, Durchfallquote im Mittel **20 Prozent** (alle BELEGT, R2 §6). Für ein Fahrzeug ohne gültige HU rechnet die Kalkulation den Erwartungswert:

```
HU-Erwartung = 163 € + Quote(schlechteste Technikstufe) × ( max(280 € ; teuerste offene Reparatur) + 20 € )
Quote: Stufe 1: 1 % · 2: 5 % · 3: 20 % · 4: 55 % · 5: 95 %
```

Die Staffelung ist SCHÄTZUNG um den belegten Mittelwert; die HU prüft Technik, nicht Optik. 280 € ist der Kleinkram (Bremsen, Licht, Reifen), der eine HU am häufigsten scheitern lässt (SCHÄTZUNG).

### 8.5 Gewährleistungsrücklage

Rechtslage (R2 §2, §3): Haftung **2 Jahre**, beim Händler an Verbraucher auf **1 Jahr** verkürzbar, aber nicht ausschließbar; Beweislastumkehr 12 Monate. Wie Händler ihr Risiko zurückstellen, ist nicht belegt (R1 §3.5) – die Garantieprodukte für 150 bis 400 € je Jahr (R1 Q28) geben die Größenordnung.

```
Grundbetrag = 1,5 % × VK, mindestens 220 €, höchstens 600 €
Risiko = 1,0 + 0,09 × (Alter − 8, falls positiv) + 0,10 je Technikbaugruppe in Stufe 3
       + 0,35 je Technikbaugruppe in Stufe 4+ + 0,20 je Notlösung − 0,25 bei voller Offenlegung
         begrenzt auf 0,6 bis 3,0
Rücklage = Grundbetrag × Risiko × (0,7 bei verkürzter Gewährleistung)
```

Das Alter trägt den größten Zuschlag, weil technische Mängel der mit Abstand häufigste Streitgrund sind (1.382 von 1.666 Fällen, R2 §18). **Offenlegung zahlt sich aus:** Wer alle Mängel benennt, senkt sein Risiko um ein Viertel. Beispiel B1: 220 € × 0,75 = **165 €**.

### 8.6 Nebenkosten, Inserat, Auktion, Import

| Posten | Betrag | Herkunft |
|---|---|---|
| Transport selbst | 100 € | R2 Quelle 75 |
| Transport Dienstleister | 160 € je 100 km, mindestens 400 € | SCHÄTZUNG aus 400–2.500 € |
| Inseratsgebühr Onlinebörse / Anzeigenblatt | 22 € / 12 € je Marktmonat (28 Markttage) | SCHÄTZUNG; nötig als Exploitschutz |
| Kurzzeitkennzeichen | 90 € | BELEGT gesamt 60–150 € (R2 Quelle 24, 25) |
| Zulassung als Dienstleistung | 110 € | SCHÄTZUNG (R2 §5: Lücke) |
| Auktionskommission | 250 € + 1 % des Zuschlags | ab 250 €, rund 300 € bei 10.000 € (R2 Quelle 66, Stufe C) |
| Importprüfung mit / ohne COC | 150 € / 350 € | R2 §12 |
| Fotos durch Dienstleister | 60 € | FREI |

### 8.7 Steuern, vereinfacht

**Umsatzsteuer: Differenzbesteuerung nach § 25a UStG** (R2 §4, BELEGT):

```
Marge = VK − EK
Umsatzsteuer = Marge × 19/119   (negative Marge ⇒ 0)
Reparaturkosten mindern die Marge NICHT.
```

Rechenbeispiel aus R2 §4, mit dem Modell nachgerechnet (Test `test_differenzbesteuerung_trifft_das_rechenbeispiel_aus_r2`): EK 8.000 €, VK 10.000 € → Marge 2.000 € → USt **319,33 €** → Marge nach Steuer 1.680,67 €. Bei Verkäufen an Händlerkollegen, Firmenflotten und Exporthändler wäre Regelbesteuerung möglich (`steuern.regelbesteuerung_moeglich_bei`); das ist eine Option für Kapitel K2, nicht der Normalfall.

**Ertragsteuer:** vereinfacht **30 Prozent** auf das positive Quartalsergebnis (Marktquartal), **Verluste werden vorgetragen**. Ohne Verlustvortrag läge der effektive Satz in schwankenden Betrieben über 80 Prozent (Fehler im ersten Simulationsentwurf). Das ist eine bewusste Vereinfachung auf eine Zeile – **keine Steuerberatung**.

### 8.8 Finanzierung und Zinsen

| Größe | Wert | Herkunft |
|---|---|---|
| Einkaufsfinanzierung (in den Standkosten) | 7,5 % im Jahr | SCHÄTZUNG |
| Betriebsmittelkredit | 8,9 % + 0,4 Prozentpunkte je 10 % Auslastung, höchstens 18 % | SCHÄTZUNG, FREI (Deckel) |
| Kreditlinie | 60 % des Bestandswerts + 150 % des Eigenkapitals | SCHÄTZUNG (R2 Quelle 111: Briefeinbehalt als Sicherheit) |
| Vermittlungsprovision Kundenfinanzierung | 200–600 € je Vertrag, Quote 25 %, **nur einmalig** | SCHÄTZUNG (R2 §10: Lücke); Leitplanke: nie laufend |
| Liquiditätswarnung | unter einem Marktmonat Fixkosten | FREI; fehlende Liquidität ist der belegte Insolvenzgrund (R2 Quelle 110, 111) |

### 8.9 Fixkosten des Betriebs

Je Marktmonat (28 Markttage), verbucht je Markttag:

| Posten | Hinterhof | Kleinhändler | Fachhändler | Vertragspartner | Spezialist | Haus mit Namen | Institution |
|---|---|---|---|---|---|---|---|
| Gebäude und Büro | 350 | 900 | 2.200 | 3.600 | 5.200 | 7.000 | 9.500 |
| Versicherung | 150 | 260 | 450 | 640 | 820 | 1.050 | 1.350 |
| Software und Telefon | 110 | 190 | 320 | 440 | 560 | 700 | 880 |
| Werbung | 90 | 260 | 600 | 950 | 1.300 | 1.800 | 2.400 |
| Buchhaltung extern | 160 | 240 | 380 | 480 | 560 | 640 | 760 |
| **Privatentnahme des Inhabers** | 1.600 | 3.000 | 2.800 | 3.200 | 3.600 | 4.000 | 4.400 |

Löhne je Rolle und Marktmonat (R2 §15, §20.3): Mechaniker 3.100 € · Aufbereiter 2.900 € · Verkäufer 2.100 € Fixum + 10 % Provision auf den Rohertrag · Einkäufer 3.600 € · Werkstattmeister 3.600 € · Buchhaltung 3.300 € · Hofleitung 3.400 € · Auszubildender 1.150 €; Arbeitgeberanteil +22 %. Warnschwelle: Personalkosten über 57 Prozent des Rohertrags (BELEGT, R2 Quelle 90).

**Warum die Privatentnahme eine Kostenzeile ist:** Die Arbeit des Inhabers ist nicht gratis. Ohne diese Zeile rechnet sich ein Ein-Personen-Hof zu gut; mit ihr verdient der Hinterhof nach Entnahme genau so wenig, wie es ein echter Kleinsthändler tut (Festlegung K1).

### 8.10 Werkstatt und Zusatzgeschäft als zweite Säule

Das Servicegeschäft trägt in einem deutschen Autohaus **über 60 Prozent** des Deckungsbeitrags (BELEGT, R1 Q42, ZDK). K1 rechnet es deshalb mit, auch wenn es inhaltlich zu K6/K10 gehört:

```
Werkstatt-Deckungsbeitrag = 250 € je besetzter Hebebühne und Markttag
(ohne Mechaniker oder Meister: 20 % davon, der Inhaber schraubt selbst)
```

Herleitung (ABGELEITET): 95 €/h freier Satz × rund 6 produktive Stunden = rund 570 € Umsatz je Tag; nach Lohn und Teileeinsatz bleiben knapp 45 Prozent, also rund 250 €. Zielanteil am gesamten Deckungsbeitrag 45 Prozent, erlaubter Korridor 25 bis 68 Prozent.

Zusatzgeschäft je Verkauf: Garantieprodukt mit Abschlussquote 35 %, Erlös 150–600 € je nach Preis, 60 % davon eigener Aufwand; Finanzierungsprovision siehe 8.8. Beide fallen **einmalig** beim Verkauf an – nie als Dauereinnahme.

---

## 9. Verkaufswahrscheinlichkeit und Standzeit

### 9.1 Die Formel

Für jedes inserierte Fahrzeug gilt je Markttag eine Verkaufswahrscheinlichkeit p (R1 §5.5):

```
a = (Inseratspreis − I) / I                    Preisabweichung vom Inseratsniveau
p = p0 × Nachfrage × Sichtbarkeit × Reputation × Preisklasse × Antrieb × Zustand × exp(−k × a)
begrenzt auf 0,05 × p0 bis 0,25
über 1,3 × I fällt p auf die Untergrenze (Exploitschutz)
erwartete Standzeit = 1 / p   Markttage
```

| Parameter | Wert | Herkunft |
|---|---|---|
| **p0** | **0,018** (= 1/56) | BELEGT: Standzeit 55–56 Tage (R1 Q11) |
| **k** | **10** (Bereich 6–14) | SCHÄTZUNG: aus „privat dreimal so viele Anfragen“ zurückgerechnet (R1 Q37: ln 3 / 0,10 ≈ 11). **Offen zu kalibrieren** (Abschnitt 20) |
| Preisklasse | 0 €: 1,15 · 10.000 €: 1,12 · 15.000 €: 1,05 · 20.000 €: 1,00 · 25.000 €: 0,92 · **30.000 €: 0,66** · 40.000 €: 0,55 · 60.000 €: 0,45 · 120.000 €: 0,35 (linear dazwischen) | BELEGT als Richtung: drei Viertel der Anfragen unter 25.000 €, deutlicher Knick über 30.000 € (R1 Q36, Österreich) |
| Antrieb | siehe Abschnitt 4.6 | BELEGT (R1 Q14, Q25) |
| Zustand (schlechteste Baugruppe) | 1: 1,08 · 2: 1,00 · 3: 0,90 · 4: 0,65 · 5: 0,30 | SCHÄTZUNG |
| Reputation | 0,85 bis 1,15 | FREI (Deckel, damit Reputation den Markt nicht ersetzt) |

### 9.2 Die Kurve, die das Spiel trägt

Mit k = 10 und sonst neutralen Faktoren:

| Preis zum Inseratsniveau | −15 % | −10 % | −8 % | −5 % | −4 % | **±0** | +4 % | +5 % | +8 % | +10 % | +12 % | +15 % |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| exp(−10 a) | 4,48 | 2,72 | 2,23 | 1,65 | 1,49 | **1,00** | 0,67 | 0,61 | 0,45 | 0,37 | 0,30 | 0,22 |
| erwartete Standzeit (Markttage) | 12,5 | 20,6 | 25,2 | 34,0 | 37,5 | **56** | 83,5 | 92,3 | 124,6 | 152,2 | 185,9 | 251,0 |

Das trifft die Vorgabe aus R1 §5.5 („10 % darunter ≈ 19 Tage, 10 % darüber ≈ 152 Tage“). **Jede Preisentscheidung wird spürbar, ohne Zufall:** 4 Prozent mehr auf dem Schild kosten 27 Standtage, also bei 20 €/Tag rund 550 € – fast so viel, wie die 4 Prozent bei einem 13.000-€-Auto einbringen (520 €). Das Optimum liegt flach nahe dem fairen Preis; die Simulation in Abschnitt 16.4 bestätigt das.

### 9.3 Nachfrage

```
Nachfrage = Grundniveau 1,0
          × Regionsniveau (Grauthal-Mitte 1,12 · Walbek 1,00 · Seegrund 0,82 · Oberdorne 0,74)
          × Schwerpunkt (1,08, wenn das Segment im Nachfrageschwerpunkt der Region liegt)
          × Saison der Nachfrage = 1 + (f_Saison − 1) × 1,6
          × Ursachenwirkung     = 1 + (Marktindex − 1) × 1,5
          × Trend(Segment, Spieljahr)
          × Marktsättigung (Abschnitt 14)
mindestens 0,15
```

Kanon-Schnittstelle: `nachfrage(segment, region, tag)` → in `preissim.py` die Funktion `nachfrage_index`. Regionsniveaus sind SCHÄTZUNG aus dem Kanon-Charakter der Regionen (Kaufkraft, Durchgangsverkehr).

### 9.4 Sichtbarkeit und Inseratsqualität

```
Sichtbarkeit = min(1,12 ; Σ Kanalgewichte) × Fotofaktor × (0,95, falls Historie nicht offengelegt)
               × (0,93, falls Beschreibung unvollständig)
Kanäle: Hof 0,25 · Onlinebörse 0,75 · Flottenvertrag 0,25 · Stammkunde 0,12 · Anzeigenblatt 0,08 · Großhandel 0
Fotos: ab 10 → 1,00 · 1 bis 9 → 0,88 · keine → 0,70
```

**Normierung:** Das Referenzinserat (Hof plus Onlinebörse, mindestens 10 Fotos, Historie offengelegt, Beschreibung vollständig) hat **genau den Faktor 1,0**. Nur so gilt p0 = 1/56 wirklich für die belegte Standzeit, denn die 55 bis 56 Tage sind die Standzeit **ordentlich inserierter** Börsenfahrzeuge (Test `test_referenzinserat_hat_genau_den_sichtbarkeitsfaktor_eins`). Mehr Kanäle bringen höchstens +12 Prozent (Deckel gegen Inserat-Spam); ein Fahrzeug ohne Fotos, nur auf dem Hof und ohne Offenlegung muss rund 18 Prozent unter das Inseratsniveau, um dieselbe Standzeit zu erreichen.

**Inseratspreisvorschlag** (Kanon-Schnittstelle `inseratspreis_vorschlag`): Das Spiel rechnet den Preis, der genau die Zielstandzeit trifft:

```
p_basis = p bei a = 0
a_Ziel  = ln(p_basis × 56) / k          begrenzt auf ±25 %
Vorschlag = I × (1 + a_Ziel)
```

Beispiel B1: p_basis = 0,018 × 1,0368 (Nachfrage) × 1,0788 (Preisklasse) = 0,02013 → a = ln(0,02013 × 56)/10 = +1,2 % → Vorschlag 12.944 × 1,012 = **13.099 €**.

### 9.5 Standtagsschwellen und Risikobestand

* **30 / 60 / 90 Markttage:** Erinnerung zur Preisanpassung (US-Praxis, R1 §3.2, als Ratgeber übernommen), Ereignis `standtagsschwelle_erreicht`.
* **Ab 60 Markttagen:** Großhandelsgebot verfügbar (0,82 × V − 150 €).
* **Ab 90 Markttagen: Risikobestand** (BELEGT als einzige deutsche Stufe, R1 Q13: von 38 auf 18 Prozent gesunken). Zielwert: höchstens 18 Prozent der Fahrzeuge.

**In der Simulation** zieht jeder Verkauf seinen Verkaufstag aus der geometrischen Verteilung mit der Rate p (deterministisch über den Seed). Nach jeder Preissenkung wird neu gezogen. Der Erwartungswert ist immer 1/p – im Spiel sichtbar als „erwartete Standzeit“.

---

## 10. Verhandlungsnachlass und Zahlungsbereitschaft

### 10.1 Nachlass auf den Inseratspreis

Für den **tatsächlich gewährten** Nachlass gibt es keine belastbare Zahl; belegt sind nur Obergrenzen („bis 10 Prozent“, Barzahlung „bis 5 Prozent“, R1 §3.6, Q32). Die Behauptung „bis 30 Prozent“ ist mit der Branchenrendite unvereinbar und wird verworfen (R1 §3.6). K1 setzt deshalb eine **Dreieckverteilung** (SCHÄTZUNG aus „2 bis 6 Prozent normal, 8 bis 10 Prozent Ausnahme“):

```
Nachlass = Dreieck(min 0 % ; häufigster Wert 3,5 % ; max 10 %)
         + Standtagszuschlag (kumulativ: ab 30 Markttagen +1,5 %, ab 60 +3,0 %, ab 90 +5,0 %)
         + Kundentypzuschlag
begrenzt auf 0 bis 12 %
```

| Kennzahl der Dreieckverteilung | Wert |
|---|---|
| Mittelwert | (0 + 3,5 + 10) / 3 = **4,5 %** |
| Median | 4,3 % |
| 10 % / 25 % / 75 % / 90 % der Fälle unter | 1,9 % / 3,0 % / 6,0 % / 7,5 % |

Kundentypzuschlag (SCHÄTZUNG aus Kanon `kundentypen.merkmale`): Exporthändler +5 % · Händlerkollege +4 % · Schnäppchenjäger +2 % · Firmenflotte +1,5 % · misstrauischer Prüfer +1 % · Erstkäufer −0,5 % · Rentnerpaar −1 % · Enthusiast −1 % · Oldtimer-Sammler −1,5 %.

**Beispiel:** Median-Kunde, Schnäppchenjäger, 65 Standtage: 4,3 % + 1,5 % + 3,0 % + 2,0 % = **10,8 %**. Derselbe Kunde nach 90 Tagen: 4,3 + 9,5 + 2,0 = 15,8 % → gedeckelt auf **12 %**. Lange Standzeit wird also doppelt teuer: Standkosten **und** Nachlass.

Diese Verteilung ist die Grundlage; **das eigentliche Verhandlungsgespräch gestaltet Kapitel K2** (`daten/verhandlung.json`). K1 liefert dafür die Grenzen: den Nachlass, der im Mittel „normal“ ist, und die harte Obergrenze von 12 Prozent.

### 10.2 Zahlungsbereitschaft eines Kunden

Kanon-Schnittstelle `zahlungsbereitschaft(kunde, fahrzeug, tag)`:

```
ZB = V × (1 + Kundentyp-Aufschlag + Passungsbonus + Vertrauensbonus)
Passungsbonus = 10 % × Passung (0 bis 1; wie gut das Auto zum Kunden passt, aus K2)
Vertrauensbonus = Offenlegung +2 % + Gutachten +2 % + frische HU +1 % + Garantie +2 %, höchstens +6 %
                  aufgedecktes Verschweigen −15 %, verkürzte Gewährleistung −1 %
mit Budget: ZB ≤ Budget (mit Finanzierung ≤ 1,15 × Budget)
```

Kundentyp-Aufschlag (SCHÄTZUNG): Oldtimer-Sammler +9 % · Enthusiast +7 % · Rückgabe-Trickser +5 % · Rentnerpaar +4 % · Familie +1 % · Berufspendler und Handwerksbetrieb 0 · Pflege-/Lieferdienst −1 % · Firmenflotte, Fahrschule, Unentschlossener −2 % · Erstkäufer −3 % · misstrauischer Prüfer −5 % · Schnäppchenjäger −8 % · Händlerkollege −18 % · Exporthändler −22 %.

**Beispiel B1** (V = 12.327 €, Historie offengelegt, HU frisch, Passung 0,5 → Passungsbonus 5 %, Vertrauen 3 %):

| Kundentyp | Rechnung | ZB |
|---|---|---|
| Rentnerpaar | 12.327 × (1 + 0,04 + 0,05 + 0,03) | 13.807 € |
| Familie | 12.327 × 1,09 | 13.437 € |
| Schnäppchenjäger | 12.327 × 1,00 | 12.327 € |
| Händlerkollege | 12.327 × 0,90 | 11.095 € |
| Exporthändler | 12.327 × 0,86 | 10.602 € |
| Familie mit 11.000 € Budget und Finanzierung | min(13.437 ; 1,15 × 11.000) | 12.650 € |

**Verkaufspreis in der Simulation:** VK = Inseratspreis × (1 − Nachlass), aber höchstens max(ZB ; 0,8 × Inseratspreis). Bei B1 mit Inseratspreis 13.099 € und Median-Nachlass 4,3 % wird die Familie bei **12.536 €** handelseinig – knapp über V. Das ist der Mechanismus, der V als „erzielten Preis“ wahr macht.

---

## 11. Kennzahlen mit Zielbereichen

Diese Kennzahlen sieht der Spieler im Monatsbericht, und an ihnen prüft die Simulation die Wirtschaft. Zielbereiche stehen in `preismodell.json` → `kennzahlen`.

| Kennzahl | Zielbereich | Begründung | Meisterschaft |
|---|---|---|---|
| Handelsspanne (VK − EK) / VK | 10–20 % | R1 Q30 (10–20 %), R2 Quelle 48 (5–15 %) | – |
| Rohertrag / VK | 4–7 % | R2 Quelle 47: „unter 7 Prozent“ | – |
| Deckungsbeitrag je Fahrzeug / VK | 1,5–4 % | ABGELEITET: Rohertrag minus rund 1.400 € Standkosten | – |
| Umsatzrendite Fahrzeuggeschäft | 0,8–2,5 % | R1 Q15/Q16 (1,0–1,4 %), leicht angehoben | – |
| **Umsatzrendite Betrieb** | **2–4 %** | Branchen-Zielgröße 3 % (R2 Quelle 46); Warnung ab 6 %, Fehler ab 8 % (R1 §5.3) | – |
| mittlere Standzeit | 30–70 Markttage | Inseratsdauer 55–56 (R1 Q11), Bestandsdauer 72–98 (R2 §16); billige Autos stehen kürzer (R1 Q36) | **30** (NADA, R2 Quelle 54) |
| Anteil über 90 Markttage | höchstens 18 % | BELEGT (R1 Q13) | – |
| Lagerumschlag je Marktjahr | 4–9 | DE abgeleitet 3,7–6,6, AU 7–8 (R2 §16) | **12** (NADA, R2 Quelle 54) |
| Standkosten je Verkauf | 500–1.700 € | 56 × 25 € = 1.400 € (R1 §3.3) | – |
| Werkstattanteil am Deckungsbeitrag | 25–68 % (Ziel 45 %) | über 60 % im Autohaus (R1 Q42) | – |
| Rohertrag je Fahrzeug | unter 3.500 € (Fehlergrenze) | US 1.409–1.634 $ (R1 Q17) | – |
| Tagesgewinn je Stufe | siehe Abschnitt 17 | Simulation | – |

**Warum das Fahrzeuggeschäft allein nicht trägt (Begründung für die Werkstatt als zweite Säule):** Nach den belegten Kosten bleiben im Fahrzeughandel rund 1 Prozent (R1 Q15). Mit Inhaberentnahme und Fixkosten eines kleinen Hofs ist das Fahrzeuggeschäft in der Simulation sogar leicht negativ (Abschnitt 16.2). Erst der Deckungsbeitrag der Werkstatt hebt den Betrieb auf die Zielrendite von 3 Prozent – genau wie in der Wirklichkeit, wo das Servicegeschäft über 60 Prozent des Deckungsbeitrags trägt (R1 Q42). Das ist kein Fehler, sondern die belegte Branchenstruktur; im Spiel wird daraus die Entscheidung „Hebebühne oder Stellplatz?“ (Kapitel K10).

---

## 12. Marktreaktionen: Trends, Saison, Ereignisse, Schocks

### 12.1 Grundwelle

Jedes Segment hat eine ruhige Eigenbewegung: ein gebremster Zufallsweg in Marktwochen mit Schrittweite 0,5 Prozent und Rückkehr zur Mitte (8 Prozent der Abweichung je Woche), begrenzt auf 0,88 bis 1,12. Begründung: Die deutsche Preisreihe bewegte sich 2023 bis 2025 um −1,0, −0,1 und −1,6 Prozent im Jahr (R1 §1.1); 2 Prozent je Marktmonat ist der ruhige Normalfall (SCHÄTZUNG). Zufall nur über den Seed.

### 12.2 Benannte Ursachen

Jede größere Bewegung hat einen Namen, eine Dauer und eine Wirkung je Segment, Antrieb oder Marke (`marktindex.ursachen`). Höchstens 3 gleichzeitig (FREI: mehr ist im Marktbericht nicht lesbar).

| Ursache | Wirkung | Dauer (Markttage) | je Marktjahr | Herkunft |
|---|---|---|---|---|
| `spritpreis_hoch` | Elektro +5 %, Vollhybrid +3 %, Kleinwagen +3 %, Diesel −2 %, SUV −4 % | 56–168 | 1,2 | BELEGT (R1 Q25) |
| `zinsanstieg` | alle −3 %, Oberklasse −5 %, Obere Mittelklasse −4 % | 84–252 | 0,6 | SCHÄTZUNG |
| `neuwagenfoerderung` | Elektro −6 %, Plug-in −3 % | 112–336 | 0,4 | BELEGT (R1 Q25: Förderung drückt Gebrauchtpreise) |
| `rueckruf` | eine Marke −7 % | 28–84 | 0,8 | SCHÄTZUNG |
| `messe_in_lindhafen` | Sportwagen +5 %, Cabrio +4 %, Oberklasse +3 % | 14–28 | 1,0 | FREI (planbare Gelegenheit) |
| `umweltzone_verschaerft` | Diesel −8 % | 168–672 | 0,25 | SCHÄTZUNG (Kanon: Umweltzone Grauthal-Mitte) |
| `konjunkturdelle` | alle −4 %, Kleinwagen +2 %, Kleinstwagen +3 % | 168–504 | 0,3 | BELEGT (R2 Quelle 112, 113) |
| `bestandsaufbau_im_handel` | alle −2,5 % | 84–196 | 0,7 | BELEGT (R1 Q44) |
| `winterandrang_allrad` | SUV +5 %, Transporter +2 % | 28–70 | 0,9 | BELEGT (C, R1 Q35) |
| `pendlerwelle` | Kompaktklasse +3 %, Kleinwagen +3 %, Diesel +2 % | 28–84 | 0,8 | FREI (Kanon: Walbeker Pendler) |

**Wirkung:** Auf den Preis wirkt eine Ursache nur zu 35 Prozent (Abschnitt 4.10), auf die Nachfrage zu 150 Prozent (Abschnitt 9.3). Eine Ursache ist also vor allem ein **Tempo-Signal**: „Spritpreise hoch – gebrauchte E-Autos gehen gerade schnell.“ Ereignisse `marktursache_begonnen` und `marktursache_beendet` machen sie im Spiel sichtbar; der Marktbericht nennt sie beim Namen.

### 12.3 Trends über Spieljahre

`nachfrage.segmenttrend_je_spieljahr`, begrenzt auf 0,8 bis 1,2 über die ganze Spielzeit: Oberklasse −4 % und SUV −3,5 % je Spieljahr (BELEGT als Richtung: Nachfrage Oktober 2026 −11,9 % bzw. −10,1 %, R1 Q9), Obere Mittelklasse −2 %, Kleinwagen +1,5 %, Kleinstwagen und Transporter +1 %, Kompaktklasse +0,5 %, Mittelklasse −0,5 % (SCHÄTZUNG, Summe nahe null, damit der Gesamtmarkt nicht wegdriftet).

### 12.4 Saison und die Nebenwirkung der Zeitkompression

Die Saison läuft im **Kalender**, die Standkosten in **Marktzeit** (Abschnitt 2). Ein Spielmonat enthält 196 Markttage. Daraus folgt eine wichtige, ehrlich zu benennende Eigenschaft:

> **Saisonarbitrage über Lagerhaltung trägt nicht.** Wer im November ein Cabrio kauft und bis Mai stehen lässt, zahlt für 6 Spielmonate = 1.176 Markttage Standkosten: 1.176 × 18,14 € = **21.338 €**. Der Saisongewinn beträgt 15.759 − 13.320 = **2.439 €** (Beispiele B4/B5).

Das widerspricht dem Kanon-Hinweis zur Schnittstelle `saisonfaktor` („Cabrio im Winter kaufen und im Mai verkaufen muss eine lernbare Strategie sein“, aus R1 §5.7) und ist erst durch die Simulation sichtbar geworden. K1 löst es mit einer neuen, konfigurierbaren Regel (**Vorschlag Claude**, `preismodell.json` → `winterlager`, Funktion `winterlager()`):

**Winterlager.** Ein abgemeldetes, nicht inseriertes Fahrzeug nimmt nicht am Markt teil. Seine Kosten laufen deshalb in **Spielzeit** (Kalender), nicht in Marktzeit:

```
Lagerkosten = 3 € × Spieltage  +  7,5 % × Einkaufspreis × Spieltage / 336  +  150 € Ein- und Auslagern
Mindestdauer 28 Spieltage · Lagerplätze je Rang: 2 (Hinterhof, die Scheune) bis 12 · kein Verkauf aus dem Lager
Wertverlust nur über die Alterskurve (das Alter läuft im Kalender), nicht zusätzlich
```

**Probe** (Funktion `saisonlager_rechnung`, Cabrio aus B4, Einkauf im November zum typischen Privatpreis von 9.990 €, Verkauf im Mai nach 168 Spieltagen Lager):

| Weg | Marktwert beim Verkauf | USt auf die Marge | Lagerkosten | Deckungsbeitrag |
|---|---|---|---|---|
| sofort im November verkaufen | 13.320 € | 532 € | – | 719 € |
| einlagern, im Mai verkaufen | 15.158 € (ein halbes Jahr älter) | 825 € | 504 + 375 + 150 = 1.029 € | 1.163 € |
| **Vorteil des Lagers** | | | | **+444 €** |

Gegenprobe Kompaktklasse (B1, Einkauf 9.078 €, November bis April): Saisonplus nur 2,5 %, Vorteil **−683 €**. Und ein aktiver Händler macht mit denselben rund 10.000 € Kapital in 168 Spieltagen rund 20 Umschläge zu je rund 1.000 € Deckungsbeitrag. **Das Winterlager ist damit lernbar und lohnend, aber nie dominant** – genau die Rolle, die der Kanon verlangt. Die Tests `test_winterlager_laeuft_in_spielzeit_mit_mindestdauer_und_knappen_plaetzen` und `test_cabrio_im_winter_lagern_ist_lernbar_aber_nicht_dominant` sichern das ab. Ohne Lager wirkt die Saison als **Sortimentsentscheidung**: Im November sind Cabrios billiger, aber die Nachfrage liegt 16 Prozent unter dem Mittel; im Mai ist es umgekehrt.

### 12.5 Schocks

Ein Schock ist eine Ursache mit großer Wirkung und langer Dauer (Konjunkturdelle, verschärfte Umweltzone). Schutzregeln: Marktindex nie unter 0,88 oder über 1,12; nie mehr als 3 Ursachen gleichzeitig; jede Ursache wird **angekündigt**, sobald sie beginnt, und ihr Ende ist aus der Dauer abschätzbar. Ein Schock darf einen Spielstand nicht ohne Gegenmittel ruinieren: Großhandel als garantierter Ausgang (Abschnitt 6.2), Kreditlinie mit Zinsdeckel (8.8), Liquiditätswarnung einen Marktmonat vorher.

---

## 13. Preisbildung bei Mängeln und Betrug

### 13.1 Bekannte Mängel

Bekannte technische Mängel senken V um die Reparaturkosten einer freien Werkstatt × 1,15 (Abschnitt 5.3). Der Spieler kann daran verdienen, wenn er **billiger repariert, als der Markt abzieht** (eigene Werkstatt 55 €/h gegen 95 €/h) – siehe Beispiel B3. Er verliert, wenn er einen Mangel übersieht (Schätzfehler, Abschnitt 7.4).

### 13.2 Verborgene Mängel

Ein verborgener Mangel steckt im **wahren** Zustand, nicht im geschätzten. Der Händler zahlt beim Einkauf zu viel und erfährt es spätestens beim Verkauf. Nach dem Verkauf greift die Gewährleistung: Ein Mangel, der in den ersten 12 Monaten auftritt, gilt als bei Übergabe vorhanden (Beweislastumkehr, R2 §2). Die Rücklage in 8.5 ist der Erwartungswert dieser Fälle; den einzelnen Fall (Reklamation, Nacherfüllung, Rücktritt) gestalten K2 und K10.

### 13.3 Unfallwagen

Ein Unfall über Bagatellniveau macht ein Fahrzeug **dauerhaft** zum Unfallwagen, auch nach fachgerechter Reparatur (R2 §2, Quelle 9, 10). Offen deklariert: Faktor 0,92 / 0,85 / 0,75 je Schwere. Ein pauschaler Hinweis „nicht als unfallfrei verkauft“ reicht nicht (LG Köln, R2 Quelle 11); im Modell wirkt ein Pauschalhinweis deshalb **nicht** (`historie.unfall_deklariert.pauschalhinweis_wirkt = false`).

### 13.4 Tachomanipulation

Belegt ist nur, dass niemand die Quote kennt (1,99 bis 30 Prozent, R1 §2.8; R2 W7). Im Spiel ist sie ein **Designparameter**: 12 % bei Privatinseraten, 8 % bei Inzahlungnahmen, 2 % bei Auktionen, 1 % bei Leasingrückgaben (R2 §20.4; R1 §5.8 schlug 4 % vor – K1 folgt R2, weil 12 % die Hinweise im Spiel überhaupt erst lernbar macht). Typischer Rückdreh 40.000 bis 120.000 km.

**Der Mehrerlös entsteht von selbst aus dem Kilometerfaktor** – es gibt keinen eigenen „Betrugsbonus“. Beispiel B10 (Kompaktklasse, 10 Jahre, angezeigt 70.000 km, echt 170.000 km):

| Fall | f_km | Marktwert |
|---|---|---|
| Markt glaubt 70.000 km | 1,070 | 10.510 € |
| wahrer Stand 170.000 km | 0,898 | 8.820 € |
| Manipulation nachgewiesen (zusätzlich × 0,80) | 0,898 | 7.056 € |

Mehrerlös für den Fälscher: 10.510 − 8.820 = **1.690 €**. Wer das Auto ungeprüft kauft und später überführt wird, verliert 10.510 − 7.056 = **3.454 €** Marktwert. Gegenprobe gegen „rund 3.000 € Mehrerlös“ (R2 Quelle 96, 97, Stufe C): Die Probe mit 80.000 km Rückdreh an einer Mittelklasse ergibt 2.070 € (−31 %, Abschnitt 16.1). Die belegte Zahl ist schwach und stammt aus einer alten Schadensschätzung; K1 lässt die Abweichung bewusst stehen, statt einen Betrugsbonus einzubauen.

### 13.5 Der Spieler als Betrüger

Im Hauptvorbild ist „Betrug“ der häufigste Erfolg (88,4 Prozent der Spieler), und nur 10,5 Prozent werden erwischt. Das ist genau die Anreizlage, die K1 **nicht** nachbauen darf. Die Preisseite dazu:

* **Verschweigen bringt Geld – kurzfristig.** B8 mit verschwiegenem Unfall: V steigt von 11.736 € auf 13.807 € (+2.071 €), weil der Markt den Unfall nicht kennt.
* **Aufgedeckt kostet es mehr, als es brachte.** Zahlungsbereitschaft −15 Prozentpunkte, Rückabwicklung bei arglistiger Täuschung (R2 §2: auch ein Privatverkäufer haftet bei Arglist), Gewährleistungsrisiko ohne den Offenlegungsabschlag (+0,25 im Risikofaktor), Reputation.
* **Gewinnschwelle** (Vorschlag, die Aufdeckungswahrscheinlichkeit q liefert K9 aus Prüfstufen und Hinweisen, die Folgen liefert K2):

```
Erwartungswert(Verschweigen) = (1 − q) × Mehrerlös − q × Verlust_bei_Aufdeckung
lohnt sich nicht, wenn  q > Mehrerlös / (Mehrerlös + Verlust_bei_Aufdeckung)
```

Beispiel B8 mit einem geschätzten Verlust bei Aufdeckung von rund 4.500 € (Mehrerlös weg 2.071 € + 56 weitere Standtage zu 19,83 € = 1.110 € + zweimal Transport 200 € + Wiederverkauf als bekannter Unfallwagen mit Vertrauensabschlag rund 1.100 €; SCHÄTZUNG): Schwelle q > 2.071 / 6.571 = **32 Prozent**. Die Gestaltungsregel aus R2 §20.4 – jede Betrugsart hat mindestens zwei vorab erkennbare Hinweise und eine Prüfstufe, die sie sicher aufdeckt – muss also eine Aufdeckungsquote **deutlich über 32 Prozent** ergeben (Vorbild: 10,5 Prozent). Diese Zahl ist die Vorgabe von K1 an K2 und K9.

### 13.6 Wasserschaden

Faktor 0,70, wenn bekannt (SCHÄTZUNG). Spätfolgen 14 bis 60 Tage nach dem Verkauf (R2 §20.4), Offenlegungspflicht (R2 Quelle 102). Verschwiegen wie in 13.5.

---

## 14. Schutz vor Exploits und Inflation

Leitplanken: keine unendliche passive Geldquelle, kein sinnloses Wiederholen, kein Pay-to-win. K1 setzt sie mit **Senken**, **Deckeln**, **abnehmenden Erträgen** und **Marktsättigung** um. Jede Zeile ist durch einen Test abgesichert.

| Exploit | Schutz | Parameter | Test |
|---|---|---|---|
| Massenverkauf in einem Segment | **Marktsättigung**: eigene Verkäufe der letzten 28 Markttage senken die Nachfrage: f = 1 / (1 + 1,4 × Verkäufe / Markttiefe der Region), mindestens 0,45 | `exploitschutz.marktsaettigung_*` | `test_marktsaettigung_senkt_die_nachfrage_und_hat_eine_untergrenze` |
| Segment leerkaufen | **Einkaufsdruck**: je eigenem Kauf im Segment (28 Markttage) 1,2 % weniger Abschlag, höchstens 25 % | `einkauf.einkaufsaufschlag_bei_eigener_nachfrage` | `test_einkaufsaufschlag_bei_eigener_nachfrage_ist_gedeckelt` |
| alles in ein Segment | **Bestandsdeckel**: höchstens 40 % des Bestands in einem Segment | `exploitschutz.bestandsdeckel_gleiche_segment_region` | Strategievergleich |
| Mondpreise | über 1,3 × Inseratsniveau fällt p auf die Untergrenze | `exploitschutz.inseratspreis_deckel_faktor` | `test_ueberteuertes_inserat_faellt_auf_die_untergrenze` |
| Inserat-Spam auf allen Kanälen | Sichtbarkeit höchstens 1,12; jede Börse kostet Gebühr je Marktmonat | `sichtbarkeit.summe_deckel`, `nebenkosten.inseratsgebuehr_*` | `test_inseratsspam_bringt_hoechstens_den_sichtbarkeitsdeckel` |
| Unterbieten löst alles | Unterbieten verkürzt die Standzeit, kostet aber Ertrag; das Optimum liegt flach am fairen Preis | k = 10 | `test_unterbieten_ist_nicht_geschenkt_und_ueberbieten_tut_weh` |
| Kreditspirale | Kreditlinie an Bestand und Eigenkapital gebunden, Zins steigt mit Auslastung, Deckel 18 % | `finanzierung.*` | `test_zinssatz_und_auslastung_sind_gedeckelt` |
| Großhandel als Geldmaschine | Gebot 82 % von V − 150 €, erst ab 60 Markttagen, nach allen Kosten im Mittel Verlust | `grosshandel.*` | `test_grosshandel_ist_immer_ein_verlustausgang` |
| Lager als Versteck vor den Standkosten | Winterlager nur ab 28 Spieltagen, 2 bis 12 Plätze je Rang, kein Verkauf aus dem Lager, Kosten wachsen je Spieltag | `winterlager.*` | `test_winterlager_laeuft_in_spielzeit_mit_mindestdauer_und_knappen_plaetzen` |
| Geld ohne Spielen | keine Offline-Einnahmen; jede Einnahme braucht einen Verkauf oder eine besetzte Hebebühne | `exploitschutz.keine_offline_einnahmen` | `test_keine_offline_einnahmen_und_keine_geldquelle_ohne_senke` |
| Provision als Dauereinnahme | Finanzierungs- und Garantieprovision nur einmalig je Verkauf | `finanzierung.provision_nur_einmalig` | dito |
| Erfolge als Geldquelle | **Erfolge geben nie Geld** (0 €) | `belohnungsdeckel.erfolge_geldbelohnung_eur` | `test_erfolge_geben_niemals_geld` |
| Quests als Geldquelle | Questgeld je Stufe gedeckelt (Abschnitt 17) | `belohnungsdeckel.*` | `test_belohnungsdeckel_bleibt_unter_dem_wochengewinn` |
| unbegrenztes Wachstum an einem Hof | ab Stufe 5 wächst der Betrieb nur über weitere Standorte; jeder Standort muss sich selbst tragen | `exploitschutz.zweigbetrieb_nur_kostendeckend` | `test_keine_strategie_waechst_unbegrenzt` |
| Kundenansturm | höchstens 6 bis 55 Kunden je Spieltag (nach Rang) | `exploitschutz.kundenstrom_deckel_je_spieltag` | (für K2) |
| zu großzügige Wirtschaft | Prüfung schlägt ab 8 % Umsatzrendite fehl | `kennzahlen.umsatzrendite_betrieb_fehler_ab` | `test_pruefung_erkennt_eine_zu_grosszuegige_wirtschaft` |

**Senken** (wohin das Geld abfließt): Standkosten, Fixkosten, Umsatzsteuer auf die Marge, Ertragsteuer, Kreditzinsen, Gewährleistungsfälle, Reklamationen, Reparatur, Aufbereitung, Inseratsgebühren, HU, Prüfkosten, Großhandelsverlust.

**Wettbewerb als natürlicher Deckel:** Ein Angebot weit unter dem eigenen Grenzpreis ist oft schon weg: Wahrscheinlichkeit = 4 Prozent je Prozentpunkt Vorteil, höchstens 88 Prozent, je Händlerrang 4 Prozent weniger (Einkäufer, Kontakte). Das ist kein Würfel gegen den Spieler, sondern lesbar: „Das Auto war schon verkauft, als du angerufen hast“ (Ereignis `wettbewerber_war_schneller`). Ohne diese Regel kaufte ein disziplinierter Spieler nur das beste Zehntel des Marktes und verdiente unrealistisch viel.

**Inflation:** Es gibt keine allgemeine Preisinflation über die Spieljahre; Trends sind je Segment gedeckelt (0,8 bis 1,2), der Marktindex bleibt zwischen 0,88 und 1,12. Belohnungen sind an den Wochengewinn der Stufe gebunden, nicht an einen festen Eurobetrag – so bleibt ihr Wert über das ganze Spiel gleich spürbar.

---

## 15. Zwölf vollständig durchgerechnete Beispiele

Alle Beispiele erzeugt `python3 tools/preissim.py --beispiele`; jede Zahl unten stammt aus diesem Lauf und ist zusätzlich von Hand nachgerechnet. Die Rechnung läuft intern ungerundet; in den Zwischenschritten kann deshalb in der letzten Stelle ±1 € Rundungsdifferenz auftreten. Gemeinsame Annahmen: Referenzinserat (Hof plus Onlinebörse, 12 Fotos, Historie offengelegt), Seed „beispiel“ (Marktindex im Oktober 1,0; in B4/B5 weicht er ab), eigene Werkstatt (55 €/h), Rang Fachhändler (Flächenfaktor 1,0), Zielstandzeit 56 Markttage, Sichtprüfung (0 € Prüfkosten). „EK max“ ist der höchste Preis, bei dem der Zielertrag noch erreicht wird. Rohertrag und Deckungsbeitrag sind für den Fall gerechnet, dass genau zu EK max gekauft und genau zu V verkauft wird.

### B1 – Lehrbuchfall: Kompaktklasse, 8 Jahre, Zustand gut (Oktober, Walbek)

Vorlander, Benzin, 112.000 km, Ausstattung Basis plus Komfort, Scheckheft, HU vor 40 Markttagen.

1. **Grundwert:** 36.000 × 0,952 × 0,3549 (Alter 8) × 0,980 (km genau auf Norm 112.000, aber über der 100.000er-Schwelle: −2 %) = **11.920 €**. Bodenwert 1.200 + 432 = 1.632 € liegt darunter.
2. **Faktoren:** Optik 1,000 · Ausstattung 1,0156 (3 % × 0,52) · Antrieb 1,000 · Marke 1,000 · Saison Oktober 0,975 · Region Walbek, Schwerpunkt Kompakt 1,0088 · Historie 1,0353 (Scheckheft 1,02 × HU frisch 1,015) · Nachfrage 1,000.
3. **W** = 11.920 × 1,0156 × 0,975 × 1,0088 × 1,0353 = **12.327 €**; keine Mängel → **V = 12.327 €**, I = 12.944 €.
4. **Kosten:** Reparatur 0 · Aufbereitung standard 450 € · Standtage 56 + 7 = 63 · Satz 7 + 3 + (8 % + 7,5 %) × 12.327 / 336 = 15,69 € → Standkosten **988 €** · Gewährleistung 220 × (1 − 0,25) = **165 €** · Nebenkosten 100 + 22 × 63/28 = **150 €** · Zielertrag 300 + 5,5 % × 12.327 = **978 €** (7,9 %).
5. **S** = 0 + 450 + 988 + 165 + 150 + 978 = 2.731 € → **EK max = 12.327 − 1,19 × 2.731 = 9.078 €**.
6. **Ergebnis:** Handelsspanne 3.250 € (26,4 %) · USt 3.250 × 19/119 = 519 € · Rohertrag 3.250 − 519 − 450 − 150 − 165 = **1.966 €** (16,0 %) · Deckungsbeitrag 1.966 − 988 = **978 €** = Zielertrag. ✔
7. **Verkauf:** Inseratsvorschlag 13.099 € (Label `fairer_preis`, +1,2 % zum Niveau), erwartete Standzeit 56 Markttage = 8 Spieltage.

**Lehre:** Ein typisches Privatangebot (−25 %) läge bei 9.245 € und damit 167 € **über** EK max. Der Händler muss verhandeln oder das nächste Angebot nehmen.

### B2 – Billigfahrzeug: Kleinwagen, 13 Jahre, Lack und Innenraum schlecht (Oktober, Walbek)

Kaldra, Benzin, 168.000 km, keine gültige HU, Lack 4, Innenraum 4, Bremsen 3.

1. **Grundwert:** 24.000 × 0,952 × 0,2598 × 0,9738 = **5.780 €** (Norm 182.000 km, also 14.000 km unter Norm: +1,4 %, aber Schwellen 100.000 und 150.000: × 0,98²). Bodenwert 1.368 € darunter.
2. **Faktoren:** Optik 1 − (0,40 × 0,10 + 0,35 × 0,10) = 0,925 · Marke Kaldra 0,94 · Saison 0,975 · Region 1,0088 · Historie 0,96 (keine HU).
3. **W** = 5.780 × 0,925 × 0,94 × 0,975 × 1,0088 × 0,96 = 4.746 €; Mängelabzug Bremsen (Stufe 3, freie Werkstatt): Teile 280 × 0,85 × 0,85 × 0,35 = 70,8 € + Arbeit 1,5 h × 0,35 × 95 € = 49,9 € = 120,7 € × 1,15 = **139 €** → **V vorher = 4.607 €**.
4. **Arbeit:** Bremsen in eigener Werkstatt 70,8 + 28,9 = **100 €**; Basisaufbereitung 180 × 0,85 = **153 €** hebt Lack und Innenraum auf Stufe 3 → Optik 0,966 → **V nach Arbeit = 4.957 €** (rechnet den HU-Abschlag 0,96 noch mit, also konservativ).
5. **Kosten:** Standtage 56 + 3 + 0,2 = 59,2 · Satz 7 + 3 + (5 % × 0,85 + 7,5 %) × 4.957 / 336 = 11,73 € → **695 €** · Gewährleistung: 1,5 % × 4.957 = 74 € → Minimum 220 € × Risiko (1 + 0,09 × 5 − 0,25 = 1,20) = **264 €** · Nebenkosten 100 + 46,5 + HU-Erwartung (163 + 5 % × (280 + 20) = 178 €) = **325 €** · Zielertrag 300 + 273 = **573 €** (11,6 %).
6. **S** = 100 + 153 + 695 + 264 + 325 + 573 = 2.109 € → **EK max = 4.957 − 1,19 × 2.109 = 2.448 €**.
7. **Ergebnis:** Handelsspanne 2.510 € (**50,6 %**) · USt 401 € · Rohertrag 1.268 € (25,6 %) · Deckungsbeitrag 573 €.

**Lehre:** EK max entspricht einem Abschlag von 46,9 % auf den Marktwert vor Arbeit. Erwartet wird bei einem 4.600-€-Auto ein Abschlag von 25 % + 33 % × (1 − 4.607/9.000) = 41,1 % (Spanne 31–51 %). Nur rund jedes fünfte Angebot lohnt sich. Genau das ist die belegte „Hälfte des Werts“ bei Billigautos (R1 Q31) – die Kosten fallen in Euro an, nicht in Prozent.

### B3 – Reparatur-Flip: Kompaktklasse, 9 Jahre, Motorschaden (Oktober, Walbek)

Vorlander (Teilepreise niedrig), Benzin, 126.000 km, Motor Stufe 4, alles andere Stufe 2.

1. **Grundwert:** 36.000 × 0,952 × 0,3265 × 0,980 = **10.966 €**.
2. **W** = 10.966 × 0,975 × 1,0088 = **10.786 €** (Historie 1,0: weder Scheckheft noch frische HU).
3. **Mängelabzug Motor:** freie Werkstatt 1.800 × 0,85 + 8 h × 95 € = 1.530 + 760 = 2.290 € × 1,15 = **2.634 €** → **V vorher = 8.153 €**.
4. **Reparatur eigene Werkstatt:** 1.530 + 8 × 55 = **1.970 €**, Dauer 8 × 0,45 = 3,6 Markttage → **V nach Arbeit = 10.786 €**.
5. **Kosten:** Standtage 56 + 7 + 3,6 = 66,6 · Satz 14,98 € → **997 €** · Gewährleistung 220 × (1 + 0,09 − 0,25) = **185 €** · Nebenkosten **152 €** · Aufbereitung **450 €** · Zielertrag **893 €**.
6. **S** = 1.970 + 450 + 997 + 185 + 152 + 893 = 4.648 € → **EK max = 10.786 − 5.531 = 5.255 €**.
7. **Ergebnis:** Spanne 5.531 € (51,3 %) · USt 883 € · Rohertrag 1.891 € · Deckungsbeitrag 893 €.

**Lehre:** Der Werkstattvorteil (2.634 − 1.970 = 664 €) allein trägt das Geschäft nicht. EK max liegt 35,5 % unter dem schon geminderten Marktwert von 8.153 €. Unter 9.000 € greift der Kleinbetragszuschlag (+3,1 Punkte privat); damit schafft das ein Privatangebot nur selten (rund jedes achte, Spanne 18–38 %), eine Inzahlungnahme in knapp der Hälfte der Fälle (24–44 %), ein Insolvenzposten in fast zwei Dritteln (28–48 %). **Der Reparatur-Flip ist eine Frage der Einkaufsquelle.** Wichtig: Die Reparatur mindert die Umsatzsteuer nicht (§ 25a, R2 §4) – die 883 € USt fallen auf die volle Marge.

### B4 – Saisonkauf: Cabrio, 11 Jahre, im November (Seegrund)

Mirell, Benzin, 118.000 km, Basis plus Komfort plus Optik.

1. **Grundwert:** 55.000 × 0,952 × 0,2542 × 1,0153 (36.000 km unter Norm 154.000: +3,6 %, Schwelle 100.000: × 0,98) = **13.516 €**.
2. **Faktoren:** Ausstattung 1 + 4,5 % × 0,34 = 1,0153 · Marke 0,99 · **Saison November 0,900** · Region Seegrund, Schwerpunkt Cabrio 1,03 × 1,04 = 1,0712 → Deckel **1,07** · Nachfrage: Marktindex des Seeds im November 1,052 → 1 + 0,35 × 0,052 = **1,0182**.
3. **V** = 13.516 × 1,0153 × 0,99 × 0,90 × 1,07 × 1,0182 = **13.320 €**.
4. **Kosten:** Aufbereitung 450 × 1,25 = **563 €** · Satz 9 + 3 + 0,155 × 13.320 / 336 = 18,14 € × 63 = **1.143 €** · Gewährleistung 220 × (1 + 0,27 − 0,25) = **224 €** · Nebenkosten **150 €** · Zielertrag **1.033 €**.
5. **EK max** = 13.320 − 1,19 × 3.112 = **9.617 €**.
6. **Ergebnis:** Spanne 3.703 € (27,8 %) · Rohertrag 2.176 € · Deckungsbeitrag 1.033 €.
7. **Verkauf im November:** Nachfrage 0,80 (Saison der Nachfrage 1 + (0,90 − 1) × 1,6 = 0,84; Region Seegrund 0,82 × 1,08). Damit die Standzeit 56 Markttage bleibt, muss der Preis 1,5 % **unter** das Niveau: Vorschlag 13.776 €.

### B5 – Saisonverkauf: dasselbe Cabrio im Mai

Gleiches Fahrzeug, Monat Mai.

1. **Saison Mai 1,100**, Marktindex im Mai 0,959 → Nachfragefaktor 1 + 0,35 × (−0,041) = 0,9856 → **V = 15.759 €** (+18,3 % gegenüber November).
2. **Kosten:** Satz 19,27 € × 63 = 1.214 € · Gewährleistung 236 × 1,02 = 241 € · Zielertrag 1.167 €.
3. **EK max = 15.759 − 1,19 × 3.334 = 11.792 €** · Spanne 3.967 € · Deckungsbeitrag 1.167 €.
4. Nachfrage 0,96 → Inseratsvorschlag genau auf dem Niveau (16.555 €).

**Lehre aus B4 und B5 zusammen:** Der Saisonunterschied beträgt 2.439 €. Das Auto ein halbes Spieljahr **auf dem Hof** stehen zu lassen kostet aber 1.176 Markttage × 18,14 € = **21.338 €**. Erst das **Winterlager** (Kosten in Spielzeit, Abschnitt 12.4) macht daraus ein kleines, lernbares Plus von 444 € (Einkauf 9.990 €, Verkauf im Mai zu 15.158 €, weil das Auto dann ein halbes Jahr älter ist).

### B6 – Elektro mit Batteriezertifikat: Nuvolt Kompakt, 3 Jahre (Oktober, Grauthal-Mitte)

42.000 km, Batterie „belegt gut“, Basis, Komfort, Infotainment, HU vor 30 Markttagen.

1. **Grundwert:** 36.000 × 0,952 × 0,4662 × 1,000 = **15.979 €**. Alter: Jahr 1 Verlust 24 % × 1,3 (Elektro) × 1,06 (Nuvolt, Tendenz schnell) = 33,1 %; Jahr 2 und 3 je 12 % × 1,3 × 1,06 = 16,5 % → 0,669 × 0,835² = **0,4662**. Gegenprobe ohne Markenfaktor: **0,4901** gegen DAT **49 %** (R1 Q25). ✔
2. **Faktoren:** Ausstattung 1 + 5 % × 0,82 = 1,041 · Antrieb 1,00 × Batterie 1,05 = **1,050** · Marke 0,97 · Saison 0,975 · Region 1,07 (Deckel) · Historie 1,015 (HU frisch).
3. **V** = 15.979 × 1,041 × 1,05 × 0,97 × 0,975 × 1,07 × 1,015 = **17.940 €**.
4. **Kosten:** Satz 11 + 3 + (12 % + 7,5 %) × 17.940 / 336 = 24,41 € × 63 = **1.538 €** · Aufbereitung 450 · Gewährleistung 1,5 % × 17.940 = 269 € × 0,75 = **202 €** · Nebenkosten 150 · Zielertrag **1.287 €**.
5. **EK max = 17.940 − 1,19 × 3.626 = 13.625 €** · Spanne 4.315 € (24,1 %) · Deckungsbeitrag 1.287 €.
6. **Verkauf:** Nachfrage 1,12 (Grauthal-Mitte) × 1,08 (Kompaktklasse ist dort Schwerpunkt) × 0,96 (Saison Oktober) = 1,16, Antriebsfaktor Elektro 1,12 → das Auto darf 2,8 % **über** dem Niveau stehen und erreicht trotzdem 56 Markttage: Vorschlag **19.368 €**.

### B7 – Derselbe Wagen ohne Batteriebeleg

Einziger Unterschied: Batterie „unbelegt“ → Antriebsfaktor 0,88 statt 1,05.

* **V = 15.035 €** (−2.905 €), EK max **11.076 €** (−2.549 €), Deckungsbeitrag 1.127 €.

**Lehre:** Ein Batteriezertifikat ist in der Kalkulation 2.549 € Einkaufsspielraum wert. Wenn eine Batterieprüfung (Kapitel K9) ein paar hundert Euro kostet, ist sie eine der lohnendsten Investitionen im Spiel – das Kaufhemmnis „unklarer Batteriezustand“ (R1 §2.5) wird zur lernbaren Mechanik.

### B8 – Unfallwagen mit Historienlücke: Valtor Obere Mittelklasse, Diesel, Umweltzone (Oktober, Grauthal-Mitte)

6 Jahre, 168.000 km, Basis, Komfort, Sicherheit, mittlerer Unfall (4.600 € Reparatur, offengelegt), eine Historienlücke.

1. **Grundwert:** 62.000 × 0,952 × 0,3045 × 0,8221 = **14.775 €**. Alter: Wertverlustklasse „schnell“ 1,15 × Diesel 1,03 × Markentendenz Valtor. Kilometer: Norm 84.000, Δ 84.000, davon 66.000 km bis zur 150.000er-Marke zu 1,5 % und 18.000 km darüber zu 2,5 %: 9,9 % + 4,5 % = 14,4 % → 0,856 × 0,98² (Schwellen 100.000, 150.000) = **0,8221**.
2. **Faktoren:** Ausstattung 1 + 5,5 % × 0,64 = 1,0352 · Antrieb Diesel 0,96 × Umweltzone 0,92 = **0,8832** · Marke 1,01 · Saison 0,975 · Region 1,07 · **Historie 0,85 (Unfall mittel) × 0,97 (Lücke) = 0,8245**.
3. **V** = 14.775 × 1,0352 × 0,8832 × 1,01 × 0,975 × 1,07 × 0,8245 = **11.736 €**.
4. **Kosten:** Aufbereitung 450 × 1,2 = **540 €** · Satz 11 + 3 + (8 % × 1,15 + 7,5 %) × 11.736 / 336 = 19,83 € × 63 = **1.249 €** · Gewährleistung **165 €** · Nebenkosten **150 €** · Zielertrag **945 €**.
5. **EK max = 11.736 − 1,19 × 3.050 = 8.107 €** · Spanne 3.629 € · Deckungsbeitrag 945 €.

**Lehre:** Unfall, Lücke, Diesel in der Umweltzone und 168.000 km nehmen diesem Auto zusammen rund 40 Prozent gegenüber einem sauberen Benziner gleichen Alters. Verschwiegen wäre V 13.807 € (Abschnitt 13.5) – mit allen Folgen.

### B9 – Qualitätsfall: Nirako Mittelklasse, Vollhybrid, 5 Jahre, Scheckheft (Oktober, Grauthal-Mitte)

70.000 km (genau Norm), Reifen Stufe 3, HU vor 20 Markttagen, Premiumaufbereitung.

1. **Grundwert:** 48.000 × 0,952 × 0,5632 × 1,000 = **25.738 €** (Vollhybrid verliert langsamer: 0,85 auf die Rate).
2. **Faktoren:** Optik 1 − 0,10 × 0,045 = 0,9955 · Ausstattung 1,0385 · Antrieb Vollhybrid 1,05 × Batterie „belegt mittel“ (Standardwert ohne Angabe) 0,98 = **1,029** · Marke Nirako 1,04 · Saison 0,975 · Region 0,9991 (Mittelklasse kein Schwerpunkt in Grauthal-Mitte: 1,03 × 0,97) · Historie 1,0353.
3. **V vorher = 28.717 €**. Premiumaufbereitung (820 × 1,1 = **902 €**, 12 Markttage) hebt Lack, Innenraum, Karosserie und Reifen um zwei Stufen, bestenfalls auf Stufe 1 (Optik 1,04) → **V nach Arbeit = 30.001 €** (+4,5 %, unter dem Deckel von 15 %).
4. **Kosten:** Satz 11 + 3 + (12 % + 7,5 %) × 30.001 / 336 = 31,41 € × 68 = **2.136 €** · Gewährleistung 1,5 % × 30.001 = 450 € × 0,75 = **338 €** · Nebenkosten **153 €** · Zielertrag 300 + 1.650 = **1.950 €** (6,5 %).
5. **EK max = 30.001 − 1,19 × 5.479 = 23.481 €** · Spanne 6.520 € (21,7 %) · Rohertrag 4.086 € · Deckungsbeitrag 1.950 €.
6. **Verkauf:** Über 30.000 € knickt die Nachfrage (Preisklassenfaktor **0,64**, R1 Q36). Trotz Nachfrage 1,08 und Hybridfaktor 1,06 muss das Auto 3,0 % **unter** das Niveau, damit es 56 Markttage schafft: Vorschlag 30.550 €.

**Lehre:** Teure Autos bringen absolut am meisten (1.950 €), binden aber 23.481 € Kapital und kosten 31 € je Tag. Der Nachfrageknick über 30.000 € verhindert, dass „immer teurer einkaufen“ die dominante Strategie wird (R1 §5.7).

### B10 – Tachofall: Kompaktklasse, 10 Jahre, angezeigt 70.000 km, echt 170.000 km (Oktober, Walbek)

1. **Was der Markt glaubt:** Norm 140.000 km, angezeigt 70.000 → +7 % (unter dem Deckel von 12 %) → f_km **1,070**; Historie 0,97 (eine Lücke). Grundwert 36.000 × 0,952 × 0,3004 × 1,07 = **11.016 €** → V = 11.016 × 0,975 × 1,0088 × 0,97 = **10.510 €**.
2. **Wahr:** 170.000 km → Δ 30.000: 10.000 km × 1,5 % + 20.000 km × 2,5 % = 6,5 % → 0,935 × 0,98² = **0,898** → **V = 8.820 €**.
3. **Kalkulation, wenn der Händler dem Tacho glaubt:** Basisaufbereitung 180 € · Standkosten 14,85 € × 59 = 876 € · Gewährleistung 220 × 0,93 = 205 € · Nebenkosten 146 € · Zielertrag 878 € → **EK max = 10.510 − 1,19 × 2.285 = 7.790 €**.
4. **Was wirklich passiert:** Er verkauft zu 8.820 € statt 10.510 €. Sein Deckungsbeitrag sinkt von 878 € auf 878 − 1.690 × 100/119 = **−542 €**. Fliegt die Manipulation auf (× 0,80), ist V nur noch 7.056 €.

**Lehre:** Die Technikprüfung (49 €, Schätzfehler ±9 %) oder der Abgleich mit dem HU-Kilometerstand (R2 Quelle 95) hätte den Fall zu einem Bruchteil des Schadens aufgedeckt. Betrug ist im Modell ein Risiko, das man **durch Können** senkt.

### B11 – Nutzfahrzeug: Berghauer Transporter, Diesel, 9 Jahre, 196.000 km (Oktober, Oberdorne)

Basis, Zugkraft, Sonderaufbau.

1. **Grundwert:** 45.000 × 0,952 × 0,4032 × 0,8154 = **14.083 €** (Transporter „langsam“ 0,85; Norm 126.000, Δ 70.000: 24.000 × 1,5 % + 46.000 × 2,5 % = 15,1 % → 0,849 × 0,98² = 0,8154). Bodenwert 1.200 × 1,6 + 540 = 2.460 €.
2. **Faktoren:** Ausstattung 1 + 6 % × 0,46 = 1,0276 · Antrieb Diesel 0,96 · Marke 1,02 · Saison Transporter Oktober 0,974 · Region Oberdorne, Schwerpunkt Transporter 0,98 × 1,04 = 1,0192.
3. **V** = 14.083 × 1,0276 × 0,96 × 1,02 × 0,974 × 1,0192 = **14.068 €**.
4. **Kosten:** Basisaufbereitung 180 × 1,2 = **216 €** · Satz 6 + 3 + (8 % × 0,85 + 7,5 %) × 14.068 / 336 = 14,99 € × 59 = **884 €** · Gewährleistung 220 × 0,84 = **185 €** · Nebenkosten **146 €** · Zielertrag **1.074 €**.
5. **EK max = 14.068 − 1,19 × 2.505 = 11.087 €** · Spanne 2.981 € (21,2 %) · Deckungsbeitrag 1.074 €.
6. **Verkauf:** Oberdorne hat wenig Nachfrage (0,74, mit Schwerpunkt 0,80); der Wagen muss 3,1 % unter das Niveau (14.310 €), um 56 Markttage zu erreichen. Diesel-Standzeitfaktor 0,90 wirkt zusätzlich.

**Lehre:** Ein Transporter mit fast 200.000 km ist auf dem Land mehr wert als die Laufleistung vermuten lässt (hoher Bodenwert, Schwerpunkt), aber er verkauft sich langsamer. Billige Stellfläche (6 €) gleicht das teilweise aus.

### B12 – Bodenwertfall: Kaldra Kleinstwagen, 18 Jahre, Rost (Oktober, Walbek) – nicht handelbar

205.000 km, keine HU, Karosserie Stufe 4, Lack 4, Innenraum 3; keine Reparatur, keine Aufbereitung.

1. **Grundwert:** 18.000 × 0,952 × 0,1506 × 0,9854 = **2.543 €**; Bodenwert 1.200 × 0,7 + 250 = 1.090 € darunter.
2. **Faktoren:** Optik 1 − (0,40 × 0,10 + 0,35 × 0,045 + 0,15 × 0,10) = 0,9293 · Marke 0,94 · Saison 0,975 · Region 0,97 × 0,97 = 0,9409 · Historie 0,96 → **W = 1.956 €**.
3. **Mängelabzug Karosserie** (Stufe 4, frei): 900 × 0,75 × 0,85 + 7 × 95 = 574 + 665 = 1.239 € × 1,15 = **1.425 €** → **V = 531 €** (über dem Schrottwert von 250 €).
4. **Kosten:** Standkosten 10,20 € × 56 = **571 €** · Gewährleistung 220 × (1 + 0,90 + 0,35 − 0,25 = 2,0) = **440 €** · Nebenkosten 100 + 44 + HU-Erwartung 163 + 55 % × (959 + 20) = 701 € → **845 €** · Zielertrag 13 % × 531 = **69 €**.
5. **EK max = 531 − 1,19 × 1.926 = −1.760 €** → **nicht handelbar.**

**Lehre:** Kein Einkaufspreis rettet dieses Geschäft; selbst geschenkt verliert der Händler. Das Spiel zeigt dann klar: „Nicht handelbar – Kosten übersteigen den Marktwert. Möglich: Export, Teileverwertung, Schrott.“ So entsteht keine Falle, in der der Spieler ein wertloses Auto „billig“ kauft.

### Übersicht der zwölf Beispiele

| Nr | Fahrzeug | V nach Arbeit | EK max | Spanne | Rohertrag | Deckungsbeitrag | Standkosten |
|---|---|---|---|---|---|---|---|
| B1 | Kompakt, 8 J. | 12.327 € | 9.078 € | 26,4 % | 1.966 € | 978 € | 988 € |
| B2 | Kleinwagen, 13 J. | 4.957 € | 2.448 € | 50,6 % | 1.268 € | 573 € | 695 € |
| B3 | Kompakt, Motorschaden | 10.786 € | 5.255 € | 51,3 % | 1.891 € | 893 € | 997 € |
| B4 | Cabrio, November | 13.320 € | 9.617 € | 27,8 % | 2.176 € | 1.033 € | 1.143 € |
| B5 | Cabrio, Mai | 15.759 € | 11.792 € | 25,2 % | 2.381 € | 1.167 € | 1.214 € |
| B6 | Elektro, Batterie belegt | 17.940 € | 13.625 € | 24,1 % | 2.825 € | 1.287 € | 1.538 € |
| B7 | Elektro, ohne Beleg | 15.035 € | 11.076 € | 26,3 % | 2.559 € | 1.127 € | 1.432 € |
| B8 | Unfall, Diesel, Umweltzone | 11.736 € | 8.107 € | 30,9 % | 2.195 € | 945 € | 1.249 € |
| B9 | Vollhybrid, Premium | 30.001 € | 23.481 € | 21,7 % | 4.086 € | 1.950 € | 2.136 € |
| B10 | Tacho (geglaubt) | 10.510 € | 7.790 € | 25,9 % | 1.754 € | 878 € | 876 € |
| B11 | Transporter, Land | 14.068 € | 11.087 € | 21,2 % | 1.958 € | 1.074 € | 884 € |
| B12 | Kleinstwagen, Rost | 531 € | −1.760 € | – | – | – | 571 € |

**Muster:** Die Handelsspanne in Prozent fällt mit dem Preis (B2/B3 über 50 %, B9 22 %), der Deckungsbeitrag in Euro steigt mit dem Preis. Beides ist belegt (R2 §9: bei Billigautos „prozentual dramatisch mehr“) und erzeugt die zentrale Abwägung des Spiels: viele kleine, schnelle Geschäfte mit wenig Kapital gegen wenige große mit viel Kapital und Nachfrageknick.

---

## 16. Ergebnisse der Simulation

**Was simuliert wird.** `tools/preissim.py` lässt einen Betrieb Markttag für Markttag laufen: Einmal je Marktwoche kommen Angebote aus allen Segmenten (Anzahl nach Markttiefe und Rang) und aus der Auktionshalle; die Strategie prüft jedes Angebot mit ihrer Prüfstufe (Schätzfehler), rechnet top-down ihren Grenzpreis, verliert Schnäppchen an Wettbewerber, kauft im Rahmen von Liquidität, Kreditlinie und Reserve, repariert, bereitet auf, inseriert, senkt an den Schwellen 30/60/90 den Preis, verkauft mit Nachlass an einen Kunden, gibt Ladenhüter an den Großhandel ab, zahlt Standkosten, Fixkosten, Zinsen, Inseratsgebühren und Ertragsteuer und verdient an der Werkstatt. Alles deterministisch über den Seed.

**Lauf, dessen Ergebnisse hier stehen:** 2026-11-28, Seeds `saat-1` bis `saat-4`, je 3 Spieljahre (= 21 Marktjahre), Region Walbek. Ausgeführt mit `--anker`, `--strategien` (Stufen Hinterhof, Fachhändler, Vertragspartner), `--stufen`, `--preisfenster` und `--pruefe`; die erweiterten Kennzahlen (Standzeitverteilung, Kapitalkurve) stammen aus einem Auswertungsskript, das dieselben Funktionen aufruft. **Simulierte Fahrzeuggeschäfte:** 56.648 im Strategievergleich der Stufe Fachhändler (Pflichtwert ≥ 20.000), dazu 11.991 (Hinterhof) und 93.558 (Vertragspartner).

### 16.1 Probe gegen die belegten Marktzahlen

`python3 tools/preissim.py --anker` (Region, Saison und Marke neutralisiert, Medianalter 3,8 Jahre nach R1 Q43):

| Anker | belegt | Modell | Abweichung | Quelle |
|---|---|---|---|---|
| Kleinwagen, Segmentmittel (Angebot) | 12.758 € | 14.129 € | +10,7 % | R1 Q9 |
| Kompaktklasse, Segmentmittel | 19.312 € | 19.120 € | −1,0 % | R1 Q9 |
| Mittelklasse, Segmentmittel | 24.777 € | 25.494 € | +2,9 % | R1 Q9 |
| Obere Mittelklasse, Segmentmittel | 29.578 € | 28.157 € | −4,8 % | R1 Q9 |
| Oberklasse, Segmentmittel (junger Bestand, 2,5 J.) | 57.656 € | 56.068 € | −2,8 % | R1 Q10 |
| SUV und Geländewagen, Segmentmittel | 32.198 € | 33.509 € | +4,1 % | R1 Q10 |
| Transporter, Modelljahr 2023 | 26.700 € | 28.874 € | +8,1 % | R1 Q40 (Stufe C) |
| Restwert 3-jähriger BEV | 49 % | 49,0 % | ±0,0 % | R1 Q25 |
| Restwert nach 1 Jahr, Kompaktklasse | 76 % | 76,0 % | ±0,0 % | R1 Q3 |
| Privater Golf, 15 Jahre, 157.000 km (Inseratsniveau) | 8.600 € | 7.803 € | −9,3 % | R1 Q37 |
| Standkosten je Markttag, Durchschnittsfahrzeug | 25 € | 25,36 € | +1,4 % | R1 Q13, Q14 |
| Standkosten je Fahrzeug bei 56 Markttagen | 1.400 € | 1.420 € | +1,4 % | R1 §3.3 |
| Standzeit zum Inseratsniveau, bereinigt | 56 | 55,6 | −0,8 % | R1 Q11 |
| Standzeit desselben Wagens am Standort Walbek | 56 | 51,6 | −7,9 % | Walbek ist Schwerpunkt der Kompaktklasse |
| Kilometerabschlag je 10.000 km (ohne Schwelle) | 1–2 % | 1,50 % | im Band | R1 Q6 |
| Mehrerlös Tachomanipulation (80.000 km, Mittelklasse) | ≈ 3.000 € | 2.070 € | −31,0 % | R2 Quelle 96, 97 (Stufe C) |

**Bewertung:** 15 von 16 Proben liegen innerhalb von ±11 Prozent, mittlere Abweichung unter 15 Prozent. Die einzige Warnung der Prüfung betrifft den Tacho-Mehrerlös – die belegte Zahl ist selbst schwach (alte Schadensschätzung, Stufe C), und K1 baut bewusst keinen Betrugsbonus ein (Abschnitt 13.4). Der Kleinwagen liegt 10,7 % zu hoch; Kandidat für die Nachkalibrierung des Kanon-Ankers (24.000 €), die der Kanon ausdrücklich K1 überlässt.

### 16.2 Strategievergleich auf der Stufe Fachhändler

24 Stellplätze, 2 Hebebühnen, Aufbereiter und Mechaniker, Eigenkapital 130.000 €, Preisband 4.500 bis 24.000 €. Die sieben geforderten Strategien plus die Referenz `lehrbuch`:

| Strategie | Verhalten |
|---|---|
| `lehrbuch` | Top-down-Disziplin, Vollcheck, Standardaufbereitung, repariert was sich rechnet, inseriert zum Vorschlagspreis, 1,5 Marktmonate Reserve |
| `billigkauf_flipper` | nur Fahrzeuge bis 9.000 €, Sichtprüfung, keine Reparatur, Basisaufbereitung, 6 Fotos, keine Offenlegung |
| `qualitaetsfokus` | nur ab 9.000 €, höchstens 10 Jahre, Zustand ≤ 3, Gutachten, Premiumaufbereitung, +5 % Preis, Geduld |
| `reparatur_flip` | kauft gezielt Fahrzeuge mit Technikmängeln und setzt sie instand |
| `preisdruecker` | kauft 8 % unter der eigenen Grenze, inseriert 8 % unter Niveau, Probefahrt statt Prüfung |
| `inserat_spam` | alle Kanäle, 20 Fotos, +12 % Preis |
| `auktions_arbitrage` | kauft nur Auktion, Insolvenz, Behörde, Leasingrückläufer; inseriert 3 % unter Niveau |
| `kredithebel` | Kreditlinie voll, Reserve 0,15 Marktmonate, kauft 2 % über der eigenen Grenze |

**Ertrag und Rendite** (Mittel über 4 Seeds; „Rendite Fahrzeuggeschäft“ = Ergebnis ohne Werkstatt und Zusatzgeschäft):

| Strategie | Geschäfte | Spanne | Rohertrag | Rohertrag/Fz | DB/VK | Standkosten/Verkauf | Rendite Betrieb | Rendite Fahrzeuggeschäft | Werkstattanteil | Wochengewinn | Pleiten |
|---|---|---|---|---|---|---|---|---|---|---|---|
| lehrbuch | 10.511 | 29,5 % | 14,1 % | 2.311 € | 8,3 % | 954 € | **3,32 %** | −1,66 % | 37 % | 9.918 € | 0 |
| billigkauf_flipper | 370 | 30,8 % | 14,5 % | 938 € | 4,4 % | 654 € | −23,51 % | −53,20 % | 87 % | −946 € | 4 |
| qualitaetsfokus | 5.106 | 31,1 % | 15,7 % | 2.954 € | 7,5 % | 1.540 € | −0,28 % | −8,23 % | 50 % | 2.357 € | 1 |
| reparatur_flip | 9.975 | 31,2 % | 13,7 % | 2.170 € | 7,8 % | 941 € | 2,64 % | −2,70 % | 41 % | 7.246 € | 0 |
| preisdruecker | 11.367 | 22,1 % | 13,6 % | 1.871 € | 10,1 % | 492 € | **4,40 %** | −1,04 % | 35 % | 11.914 € | 0 |
| inserat_spam | 277 | 24,7 % | 15,9 % | 2.129 € | 3,7 % | 1.856 € | −13,81 % | −27,52 % | 80 % | −730 € | 4 |
| auktions_arbitrage | 8.048 | 26,4 % | 10,7 % | 1.726 € | 5,8 % | 788 € | 0,61 % | −5,71 % | 52 % | 1.395 € | 0 |
| kredithebel | 10.994 | 28,5 % | 12,9 % | 2.016 € | 7,0 % | 932 € | 2,36 % | −2,63 % | 42 % | 7.023 € | 0 |

**Standzeitverteilung** (Markttage, Anteil der verkauften Fahrzeuge):

| Strategie | Mittel | Median | 90-%-Wert | 0–14 | 15–29 | 30–59 | 60–89 | ≥ 90 | Umschlag je Marktjahr | Belegung |
|---|---|---|---|---|---|---|---|---|---|---|
| lehrbuch | 39 | 34 | 84 | 21 % | 19 % | 30 % | 17 % | 8 % | 5,2 | 60 % |
| billigkauf_flipper | 44 | 39 | 88 | 12 % | 22 % | 24 % | 37 % | 0 % | 0,2 | 2 % |
| qualitaetsfokus | 59 | 55 | 128 | 14 % | 12 % | 26 % | 20 % | 25 % | 2,5 | 44 % |
| reparatur_flip | 39 | 33 | 84 | 20 % | 19 % | 29 % | 17 % | 8 % | 4,9 | 57 % |
| preisdruecker | 22 | 18 | 56 | 29 % | 24 % | 20 % | 10 % | 0 % | 5,6 | 36 % |
| inserat_spam | 90 | 93 | 158 | 6 % | 9 % | 17 % | 15 % | 48 % | 0,1 | 4 % |
| auktions_arbitrage | 30 | 26 | 67 | 28 % | 22 % | 28 % | 11 % | 2 % | 4,0 | 36 % |
| kredithebel | 39 | 34 | 84 | 21 % | 19 % | 30 % | 17 % | 8 % | 5,5 | 63 % |

**Kapitalkurve** (Eigenkapital am Ende jedes Spieljahres, Mittel über 4 Seeds; bei einer Pleite bleibt der Stand am Tag der Zahlungsunfähigkeit stehen, und die Jahresreihe endet mit dem letzten Jahr, das alle Seeds erreicht haben):

| Strategie | Start | nach Jahr 1 | nach Jahr 2 | nach Jahr 3 | Faktor | Jahresergebnis J1 / J2 / J3 | Wachstum J3/J2 |
|---|---|---|---|---|---|---|---|
| lehrbuch | 130.000 € | 599.438 € | 1.085.270 € | 1.570.750 € | 12,2 | 444.688 / 486.913 / 496.525 € | 1,03 |
| billigkauf_flipper | 130.000 € | −2.581 € | −2.581 € | −2.581 € | – | −136.197 € (J1) | – |
| qualitaetsfokus | 130.000 € | 190.164 € | 341.383 € | 478.295 € | 3,8 | 41.631 € (J1) | 0,81 |
| reparatur_flip | 130.000 € | 504.832 € | 844.373 € | 1.199.976 € | 9,3 | 345.676 / 339.846 / 357.844 € | 1,12 |
| preisdruecker | 130.000 € | 660.073 € | 1.231.284 € | 1.815.322 € | 14,2 | 526.988 / 571.226 / 617.402 € | 1,08 |
| inserat_spam | 130.000 € | 33.200 € | 33.200 € | 33.200 € | – | −105.123 € (J1) | – |
| auktions_arbitrage | 130.000 € | 153.037 € | 247.244 € | 343.501 € | 2,7 | 9.442 / 84.051 / 107.399 € | 1,40 |
| kredithebel | 130.000 € | 438.503 € | 791.937 € | 1.154.611 € | 8,9 | 283.083 / 350.658 / 377.597 € | 1,08 |

**Was die Tabellen zeigen:**

1. **Kein unbegrenztes Wachstum.** Die Kapitalkurven steigen **linear**, nicht exponentiell: Das Jahresergebnis bleibt von Jahr 2 zu Jahr 3 nahezu gleich (Wachstum 0,81 bis 1,40; Fehlergrenze der Prüfung 2,5). Mehr Geld allein bringt an einem Hof nichts – Stellplätze, Markttiefe, Sättigung und Bestandsdeckel begrenzen den Umsatz. Wachstum entsteht nur über den nächsten Rang (Abschnitt 17).
2. **Keine Strategie ist unrealistisch ertragreich.** Höchste Rendite: `preisdruecker` mit 4,40 % (Warnschwelle 6 %, Fehlergrenze 8 %). Er dreht schnell (22 Tage, kein Fahrzeug über 90 Tage) und kauft hart ein – das ist die belegte Lehre der Branche („je 2,5 Tage schneller ein Umschlag mehr“, R2 Quelle 55; NADA-Ziel 30 Tage). Er ist besser als `lehrbuch`, aber nicht um Welten (+1,1 Prozentpunkte), und er setzt Einkaufsdisziplin voraus: Er kauft nur 8 Prozent unter seiner eigenen Grenze.
3. **Spam und Billigflip scheitern, wie sie sollen.** `inserat_spam` steht im Mittel 90 Tage (48 % über 90), zahlt Gebühren auf allen Kanälen und geht in allen vier Seeds pleite. `billigkauf_flipper` kauft auf dieser Stufe kaum etwas (Preisband ab 4.500 €, Filter bis 9.000 €) und trägt mit Sichtprüfung (±25 % Schätzfehler) und ohne Reparatur das Personal eines Fachhändlers nicht.
4. **Qualität ist kein Selbstläufer.** `qualitaetsfokus` verdient je Fahrzeug am meisten (2.954 €), steht aber 59 Tage, hat 25 % Risikobestand und bindet viel Kapital; eine Pleite in vier Seeds. Der Nachfrageknick über 30.000 € (R1 Q36) wirkt.
5. **Kredithebel lohnt sich nicht.** Mehr Kredit bringt mehr Bestand (Belegung 63 %), aber die Zinsen und der Kauf über der eigenen Grenze kosten mehr, als der zusätzliche Umsatz bringt (2,36 % gegen 3,32 %).
6. **Die Werkstatt trägt.** Ohne Werkstatt und Zusatzgeschäft wäre jede Strategie negativ (Spalte „Rendite Fahrzeuggeschäft“); die Werkstatt liefert bei `lehrbuch` 37 % des Deckungsbeitrags. Das entspricht der belegten Branchenstruktur (R1 Q42), aber die Marge je Fahrzeug ist zu hoch – siehe 16.5.

### 16.3 Dieselben Strategien auf anderen Stufen

| Strategie | Hinterhof: Rendite / Pleiten | Fachhändler: Rendite / Pleiten | Vertragspartner: Rendite / Pleiten |
|---|---|---|---|
| lehrbuch | 2,15 % / **1** | 3,32 % / 0 | 2,69 % / 0 |
| billigkauf_flipper | −9,39 % / 4 | −23,51 % / 4 | −17,72 % / 4 |
| qualitaetsfokus | −68,05 % / 4 (Preisband bis 11.000 €, fast nichts kaufbar) | −0,28 % / 1 | 1,29 % / 0 |
| reparatur_flip | 4,07 % / 0 | 2,64 % / 0 | 2,41 % / 0 |
| preisdruecker | **6,11 %** / 0 (Warnung) | 4,40 % / 0 | 4,60 % / 0 |
| inserat_spam | −26,32 % / 4 | −13,81 % / 4 | −9,35 % / 4 |
| auktions_arbitrage | −7,47 % / 4 (4 Auktionsangebote je Woche) | 0,61 % / 0 | 1,13 % / 0 |
| kredithebel | 4,13 % / 0 | 2,36 % / 0 | 1,91 % / 0 |

**Zwei ehrliche Befunde:**

* **Auf dem Hinterhof geht `lehrbuch` in einem von vier Seeds pleite** (`saat-2`, Spieltag 130, nach nur 36 Verkäufen), obwohl das Eigenkapital noch positiv ist: Das Geld steckt in Fahrzeugen, die Kreditlinie ist klein. Der Simulationsbot kennt keinen Notverkauf an den Großhandel – ein Spieler hätte ihn. Für das Spiel heißt das: Auf Stufe 1 muss die Liquiditätswarnung früh kommen und der Notverkauf im Tutorial gezeigt werden (Minute-12-Befund: früher Frust ist das größte Risiko). Offener Punkt 2 in Abschnitt 20. Ohne diesen Seed erreicht `lehrbuch` auf dem Hinterhof 4,5 %.
* **`preisdruecker` überschreitet auf dem Hinterhof die Warnschwelle** (6,11 % > 6 %), bleibt aber unter der Fehlergrenze. Auf einem Hof mit 7 Plätzen, ohne Personal und mit eigener Fläche ist schneller Umschlag besonders wertvoll. Das ist realistisch und als Lehre gewollt, sollte aber im Playtest beobachtet werden.

### 16.4 Kalibrierprobe für die Elastizität k

`python3 tools/preissim.py --preisfenster`: Strategie `lehrbuch`, Fachhändler, nur der Auszeichnungspreis wird verschoben, alles andere bleibt gleich.

| Preis zum Niveau | Standtage | Rohertrag/Fz | Umschlag | Belegung | Rendite | Wochengewinn | Geschäfte |
|---|---|---|---|---|---|---|---|
| −12 % | 14 | 1.264 € | 6,8 | 29 % | 1,72 % | 6.232 € | 13.628 |
| −8 % | 21 | 1.711 € | 6,4 | 40 % | 2,86 % | 10.181 € | 12.890 |
| −4 % | 30 | 2.034 € | 5,8 | 51 % | **3,28 %** | **10.749 €** | 11.707 |
| ±0 % | 39 | 2.299 € | 5,2 | 60 % | 3,22 % | 9.558 € | 10.443 |
| +4 % | 49 | 2.469 € | 4,6 | 67 % | 2,65 % | 6.930 € | 9.220 |
| +8 % | 61 | 2.272 € | 0,6 | 10 % | −4,67 % | −912 € | 1.133 |
| +12 % | 63 | 2.499 € | 0,2 | 4 % | −16,01 % | −821 € | 383 |

**Lesart:** Das Optimum liegt **flach** zwischen −4 % und ±0 %: Wer ein wenig unter dem Niveau auszeichnet, verdient am meisten, wer 8 % darunter geht, verschenkt fast ein Drittel des Rohertrags je Fahrzeug. Überbieten ist ab +8 % ruinös (lange Standzeit, Nachlass, Pleiten). Genau diese Form verlangt die Kanon-Schnittstelle `verkaufswahrscheinlichkeit_markttag` („Unterbieten verkürzt stark, Überbieten verlängert stark“). k = 10 ist damit **plausibel**, aber nicht bewiesen: Ob sich 4 Prozent Preisunterschied für einen Menschen spürbar anfühlen, zeigt nur der Playtest.

### 16.5 Kennzahlen gegen Zielbereiche (Lehrbuch, Fachhändler)

| Kennzahl | Ziel | Simulation | Urteil |
|---|---|---|---|
| Umsatzrendite Betrieb | 2–4 % | 3,32 % | ✔ |
| mittlere Standzeit | 30–70 Markttage | 39 | ✔ |
| Anteil über 90 Markttage | ≤ 18 % | 8 % | ✔ |
| Lagerumschlag je Marktjahr | 4–9 | 5,2 | ✔ |
| Standkosten je Verkauf | 500–1.700 € | 954 € | ✔ |
| Werkstattanteil am Deckungsbeitrag | 25–68 % | 37 % | ✔ |
| Rohertrag je Fahrzeug | < 3.500 € (Fehlergrenze) | 2.311 € | ✔, aber rund 50 % über US 1.409–1.634 $ |
| Handelsspanne | 10–20 % | 29,5 % | ✘ zu hoch |
| Rohertrag / VK | 4–7 % | 14,1 % | ✘ zu hoch (Fehlergrenze der Prüfung 15,4 %) |
| Deckungsbeitrag je Fahrzeug / VK | 1,5–4 % | 8,3 % | ✘ zu hoch |
| Rendite Fahrzeuggeschäft | 0,8–2,5 % | −1,66 % | ✘ zu niedrig |

**Ehrliche Einordnung:** Der Betrieb als Ganzes trifft die Zielrendite, aber **die Verteilung stimmt nicht**: Je Fahrzeug bleibt zu viel hängen, und die Fixkosten (einschließlich der Inhaberentnahme) fressen es wieder auf. Zwei Ursachen lassen sich beziffern:

* **Der simulierte Bestand ist billiger als der Markt.** Mittlerer Verkaufspreis beim Fachhändler rund 16.300 €, beim Hinterhof rund 9.200 € – der Marktdurchschnitt liegt bei 18.310 € (Transaktion) bzw. 27.787 € (Angebot). Die Prozentspanne fällt mit dem Preis (Abschnitt 15). Für marktübliche Fahrzeuge liefert dieselbe Top-down-Rechnung **20,6 %** (Mittelklasse, 22.300 €) und **17,1 %** (SUV, 36.400 €) – also im belegten Band.
* **Die Zielrendite von 3 statt 1,1 Prozent** (Abschnitt 1.1) muss irgendwo herkommen. Sie kommt derzeit aus der Fahrzeugmarge statt aus niedrigeren Fixkosten.

Das ist der wichtigste offene Kalibrierpunkt (Abschnitt 20, Punkt 1). K1 ändert die Einkaufsabschläge und Fixkosten bewusst **nicht allein**, weil K9 (`validate_inspektion.py`) und K10 (`validate_betrieb.py`) genau diese Werte gegen `preismodell.json` prüfen und die Kalibrierung gemeinsam erfolgen muss.

### 16.6 Ergebnis der Prüfung

`python3 tools/preissim.py --pruefe` (alle acht Strategien, Fachhändler, 4 Seeds, 3 Spieljahre, Ankerprobe, Determinismus):

```
Simulierte Fahrzeuggeschaefte: 56648
WARNUNG: Anker 'Mehrerloes Tachomanipulation (80.000 km zurueck, Mittelklasse)': Abweichung -31.0% ueber 25 Prozent

IN ORDNUNG: keine Fehler, 1 Warnungen          (Exit-Code 0, Laufzeit 2 min 55 s)
```

`python3 -m unittest tools.test_preissim`:

```
Ran 80 tests in 154.399s

OK
```

**Andere Prüfer, die `preismodell.json` oder `preissim.py` lesen** (alle aus dem Ordner `Autohaus` gestartet, Lauf 2026-11-28 nach den Änderungen dieses Kapitels): `validate_betrieb.py` (K10) in Ordnung, 0 Fehler · `validate_inspektion.py` (K9) in Ordnung · `validate_daten.py` 0 Fehler · `test_verhandlungssim` (K2), `test_validate_betrieb`, `test_validate_inspektion`, `test_validate_daten`, `test_kanon`: 451 Tests, **1 Fehlschlag**, und der liegt nicht in K1: `test_kanon.test_schnittstellen_ohne_zahlen` beanstandet die Schnittstelle `reparaturplan` in `kanon_vorschlaege/k10_werkstatt_betrieb.json` (der Kapitelverweis „K10“ wird von der Verweisregel des Tests nicht erkannt). Zwei Beanstandungen desselben Tests in `k1_preismodell.json` (Zahlen in den Hinweisen von `inseratsniveau`, `zielrohertrag`, `bodenwert`, `verhandlungsnachlass`; falscher Bereich der Statistik `belegung_mittel`) wurden in diesem Durchgang behoben.

---

## 17. Fortschrittsreferenz und Belohnungsdeckel

### 17.1 Erwarteter Gewinn je Fortschrittsstufe

`python3 tools/preissim.py --stufen` (Strategie `lehrbuch`, 4 Seeds, 3 Spieljahre je Stufe). Diese Werte stehen in `preismodell.json` → `fortschritt_referenz` und sind die Grundlage für jede Geldbelohnung in Quests (K4) und jede Vergleichsgröße in Erfolgen (K3). Tages- und Wochengewinn sind **Betriebsergebnisse nach allen Kosten, nach Privatentnahme und nach Ertragsteuer**, je Spieltag bzw. Spielwoche (7 Spieltage).

| Stufe | Rang | Standorte | Plätze je Standort | EK Start | Aufstieg bei EK | Tagesgewinn | Wochengewinn | Verkäufe je Spielwoche | Rendite | Standtage | Werkstattanteil |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | Hinterhof | 1 | 7 | 18.000 € | 55.000 € | 213 € | 1.493 € | 3,7 | 2,15 % | 35 | 47 % |
| 2 | Kleinhändler | 1 | 14 | 55.000 € | 130.000 € | 866 € | 6.063 € | 9,8 | 5,28 % | 36 | 56 % |
| 3 | Fachhändler | 1 | 24 | 130.000 € | 280.000 € | 1.417 € | 9.918 € | 18,2 | 3,32 % | 39 | 37 % |
| 4 | Vertragspartner | 1 | 36 | 280.000 € | 640.000 € | 2.002 € | 14.011 € | 27,4 | 2,69 % | 45 | 46 % |
| 5 | Spezialist | 2 | 36 | 640.000 € | 1.140.000 € | 4.250 € | 29.750 € | 58,6 | 2,40 % | 45 | 45 % |
| 6 | Haus mit Namen | 3 | 40 | 1.140.000 € | 1.760.000 € | 5.591 € | 39.135 € | 86,8 | 2,18 % | 47 | 57 % |
| 7 | Institution | 3 | 44 | 1.760.000 € | – | 6.070 € | 42.487 € | 97,4 | 2,06 % | 48 | 62 % |

Die Simulation vom 2026-11-28 reproduziert die in `preismodell.json` eingetragenen Werte genau (Tagesgewinn je Stufe identisch).

**Lesart:**

* Der Gewinn wächst mit dem Rang **sublinear**: Von Stufe 3 auf 7 steigt das Start-Eigenkapital auf das 13,5-Fache, der Tagesgewinn nur auf das 4,3-Fache. Die Rendite fällt von 3,3 auf 2,1 Prozent – größere Betriebe verdienen mehr, aber nicht prozentual besser (belegt: Megadealer 1,4 % gegen Markenhandel 1,0 %, R1 Q16).
* Ab Stufe 5 wächst der Betrieb **nur noch über weitere Standorte**. Ein einzelner Hof in einer Stadt mit 182.000 Einwohnern sättigt den Markt (Kanon); der 60. Stellplatz bringt weniger, als das Personal kostet. Das ist die eingebaute Wachstumsgrenze gegen „Aufkaufen und Monopol“.
* Kleinhändler (5,28 %) liegt über dem Zielband, aber unter der Warnschwelle: ein bewusst belohnender erster Aufstieg (mehr Plätze, erster Mechaniker). Playtest beobachten.

**Tempo des Aufstiegs** (rein rechnerisch: Abstand zum nächsten Eigenkapital-Ziel geteilt durch den Tagesgewinn; Vorschlag zur Abstimmung mit K6 und K8):

| Aufstieg | fehlendes Eigenkapital | Tagesgewinn | Spieltage | Spielwochen |
|---|---|---|---|---|
| 1 → 2 | 37.000 € | 213 € | 174 | 25 |
| 2 → 3 | 75.000 € | 866 € | 87 | 12 |
| 3 → 4 | 150.000 € | 1.417 € | 106 | 15 |
| 4 → 5 | 360.000 € | 2.002 € | 180 | 26 |
| 5 → 6 | 500.000 € | 4.250 € | 118 | 17 |
| 6 → 7 | 620.000 € | 5.591 € | 111 | 16 |
| **gesamt** | | | **776** | **111** (≈ 2,3 Spieljahre) |

Auffällig ist der **lange erste Abschnitt** (174 Spieltage auf dem Hinterhof). Mit Blick auf den Minute-12-Befund ist das der Abschnitt, in dem Quests, Hauptquest und Erfolge den Sog tragen müssen – nicht das Geld. Ob der Abschnitt kürzer werden soll (niedrigeres Aufstiegsziel 1 → 2), entscheidet K8 mit dem Playtest.

### 17.2 Belohnungsdeckel

`preismodell.json` → `belohnungsdeckel`:

* **Erfolge geben nie Geld** (0 €). Belohnung sind Eintrag, Rekordtafel, Enzyklopädie, Titel und Album (Kanon-Leitplanke: Erfolge und Privatleben verändern nie Geld, Preise, Marktwerte, Kundenverhalten oder Fertigkeiten).
* **Quests dürfen Geld geben, aber gedeckelt als Anteil am Wochengewinn der aktuellen Stufe:**

| Art | Anteil am Wochengewinn | Hinterhof | Kleinhändler | Fachhändler | Vertragspartner | Spezialist | Haus mit Namen | Institution |
|---|---|---|---|---|---|---|---|---|
| Tagesziel | 5 % | 75 € | 303 € | 496 € | 701 € | 1.488 € | 1.957 € | 2.124 € |
| kleine Nebenquest | 15 % | 224 € | 909 € | 1.488 € | 2.102 € | 4.463 € | 5.870 € | 6.373 € |
| Wochenlage | 25 % | 373 € | 1.516 € | 2.480 € | 3.503 € | 7.438 € | 9.784 € | 10.622 € |
| große Nebenquest | 35 % | 523 € | 2.122 € | 3.471 € | 4.904 € | 10.413 € | 13.697 € | 14.870 € |
| Quartalsziel | 40 % | 597 € | 2.425 € | 3.967 € | 5.604 € | 11.900 € | 15.654 € | 16.995 € |
| Hauptquest-Kapitel | 60 % | 896 € | 3.638 € | 5.951 € | 8.407 € | 17.850 € | 23.481 € | 25.492 € |
| **harte Obergrenze je Einzelbelohnung** (große Nebenquest, auf 50 € gerundet) | | **500 €** | **2.100 €** | **3.450 €** | **4.900 €** | **10.400 €** | **13.700 €** | **14.850 €** |

Rechenweg: Wochengewinn × Anteil, z. B. Fachhändler 9.918 € × 35 % = 3.471 € → auf 50 € gerundet 3.450 €. Vorschlag K1 zur Anwendung: Die harte Obergrenze gilt für **jede einzelne** Geldbelohnung außer Hauptquest-Kapitel und Quartalsziel (die selten sind und ausdrücklich höher liegen dürfen). Sachbelohnungen (Kontakt, Lagerplatz, Werkzeug, Prüfgerät) sind Geld vorzuziehen (`sachbelohnung_statt_geld_bevorzugt`).

**Warum diese Deckel:** Eine Questbelohnung von 35 Prozent des Wochengewinns ist spürbar (ein paar Spieltage Arbeit), aber sie ersetzt das Handeln nicht. Würde eine Quest auf dem Hinterhof 5.000 € zahlen, wäre sie mehr wert als drei Spielwochen Handel – das Spiel würde zur Questjagd und die Wirtschaft verlöre ihre Bedeutung. Weil die Deckel an den Wochengewinn gebunden sind, bleiben sie über alle Stufen gleich spürbar und passen sich jeder Nachkalibrierung automatisch an (`--schreibe-referenz`).

---

## 18. Schnittstellen

Was andere Kapitel bei K1 fragen dürfen. Die Namen der linken Spalte sind die Kanon-Schnittstellen (`daten/kanon.json` → `schnittstellen`) bzw. die Ergänzungen in `daten/kanon_vorschlaege/k1_preismodell.json`; rechts steht die Python-Funktion in `tools/preissim.py`, die die Antwort heute rechnet. Jede Funktion gibt neben dem Ergebnis alle Teilfaktoren zurück, damit das Spiel jede Zahl erklären kann.

| Schnittstelle | Funktion | Rückgabe | Wer fragt |
|---|---|---|---|
| `marktwert(fahrzeug, tag)` | `marktwert` | V, I, alle Faktoren, Mängelposten, Boden- und Schrottwert, Marktursachen | alle; K2 (Verhandlung), K9 (Einkauf), K10 (Werkstatt), K3 (Statistiken) |
| `inseratspreis_vorschlag(fahrzeug, tag, ziel_standzeit)` | `inseratspreis_vorschlag` | Preis, Label, erwartete Standzeit und Standkosten | K2, Oberfläche (Preisschild) |
| `preislabel(inseratspreis, bezug)` | `preislabel` | eines der fünf Labels, Abweichung | K2 (Kunden-KI), Oberfläche |
| `verkaufswahrscheinlichkeit_markttag(fahrzeug, preis, tag)` | `verkaufswahrscheinlichkeit` | p je Markttag, Abweichung, Label | K6 (Tagesablauf), K2 (Kundenstrom) |
| `standzeit_prognose(fahrzeug, preis)` | `standzeit_prognose` | erwartete Markttage, Standkosten | Oberfläche, K9 |
| `standkosten(markttage, fahrzeug)` | `standkosten` | Satz je Markttag, Summe, Zerlegung | K6, K10 (Wartezeit der Werkstatt), K3 |
| `max_einkaufspreis(fahrzeug, zielrohertrag_prozent)` | `max_einkaufspreis` | EK max, alle Bausteine, Spanne, „handelbar“ | K9 (Prüfgrenze), K2 (Einkaufsgespräch) |
| `nachfrage(segment, region, tag)` | `nachfrage_index` | Faktor, Ursachen, Sättigung, Saison, Region | K2 (Kundenstrom), K6 |
| `saisonfaktor(segment, monat)` | `saisonfaktor` | Faktor | K4 (Saisonquests), Marktbericht |
| `regionsfaktor(segment, region)` | `regionsfaktor` | Faktor | K10 (Standortwahl), K9 (Fernkauf) |
| `marktindex(segment, tag, seed)` | `marktindex` | Wert, Liste der aktiven Ursachen, Trend | Marktbericht, K4 (Ereignisquests) |
| `reparaturkosten(fahrzeug, bauteil, qualitaetsstufe)` | `reparaturkosten` | Teile, Arbeit, Summe, Stunden, Dauer, Stufe danach | K10, K9 |
| `aufbereitungswirkung(fahrzeug, umfang)` | `aufbereitungswirkung` | Kosten, Dauer, Wert vorher/nachher, „unwirtschaftlich“ | K10 |
| `gewaehrleistungsrisiko(fahrzeug, verkauf)` | `gewaehrleistungsrisiko` | Rücklage, Risikofaktor, Haftungs- und Beweislastmonate | K2 (Verkaufsvertrag), K10 (Reklamation) |
| `differenzbesteuerung(einkauf, verkauf)` | `differenzbesteuerung` | Marge, USt, die eine Abrechnungszeile | Abrechnung, K3 |
| `zahlungsbereitschaft(kunde, fahrzeug, tag)` | `zahlungsbereitschaft` | ZB, Typaufschlag, Passungs- und Vertrauensbonus, Budgetgrenze | **K2** (Grundlage der Verhandlung) |
| `inseratsniveau` (Ergänzung) | `inseratsniveau` | I | K2, Marktbericht |
| `zielrohertrag` (Ergänzung) | `zielrohertrag` | Zielertrag in € und % | K9, Oberfläche |
| `maengelabzug` (Ergänzung) | `maengelabzug` | Abzug je Baugruppe | K9, K10 |
| `bodenwert` (Ergänzung) | `bodenwert` | Boden- und Schrottwert | K9, K10 (Verwertung) |
| `hu_erwartungskosten` (Ergänzung) | `hu_erwartungskosten` | Gebühr, Quote, Erwartungswert | K9, K10 |
| `verhandlungsnachlass` (Ergänzung) | `verhandlungsnachlass` | Nachlass als Anteil | K2 (Grenzen) |
| `standortgroesse` (Ergänzung) | Logik in `Betrieb.__init__` | Plätze, Bühnen, Personal je Region | K10 |
| `winterlager` (Ergänzung, neu) | `winterlager`, `saisonlager_rechnung` | Lagerkosten, Plätze; Vergleich sofort gegen Saison | K4 (Saisonquests), K10 (Lagerfläche) |

**Was K1 von anderen Kapiteln braucht:** Aufdeckungswahrscheinlichkeit je Betrugsart (K9; Vorgabe deutlich über 32 %, Abschnitt 13.5) · Verhandlungsablauf und Passung (K2) · Werkstattkapazität und Wartezeit (K10) · Länge eines Spieltags in Minuten (K6, für das Tempo in 17.1) · Reputation (K2/K3, Faktor 0,85 bis 1,15).

**Leitplanke für alle Aufrufer:** Keine Schnittstelle darf von Erfolgen oder Privatleben beeinflusst werden (Kanon). Die Kunden-KI ruft dieselben Funktionen auf wie die Spieleranzeige.

---

## 19. Parametertabelle

Kurzform der wichtigsten Parameter. **Jeder** Parameter mit Einzelbegründung steht in `daten/preismodell.json` (Gruppenfeld `_quelle`, Einzelfeld `_quellen`); der Test `test_jeder_parameter_nennt_seine_herkunft` stellt sicher, dass über jeder Zahl eine Herkunft steht. Herkunft: **B** = belegt, **A** = abgeleitet aus Belegen, **S** = Schätzung, **F** = frei (Spielregel).

| Gruppe | Parameter | Wert | Herkunft |
|---|---|---|---|
| zeit | Marktzeitfaktor | 7 (3–10) | F (Kanon) |
| zeit | Markttage je Marktjahr | 336 | F (K1) |
| niveau | Inseratspuffer | 5 % (3–6 %) | S aus R1 §3.6 |
| niveau | Anker → Transaktion | 0,952 | A |
| alterskurve | Verlust Jahr 1 | 24 % | B (R1 Q3, Q5) |
| alterskurve | Verfall J2–5 / J6–12 / ab J13 | 12 % / 8 % / 5 % | S, geprüft an R1 Q25 |
| alterskurve | Klassenfaktoren | 0,78 / 0,85 / 1,00 / 1,15 / 1,30 | S |
| alterskurve | Elektro bis J4 / ab J5 | 1,30 / 0,80 | A (R1 Q25, Q26) |
| alterskurve | Vollhybrid | 0,85 | A (R1 Q8) |
| alterskurve | Oldtimer ab 30 J., +1,2 %/J., Deckel 1,45 | – | S (R1 Q22, Q24) |
| bodenwert | Basis, Schrottanteil | 1.200 €, 1,2 % (250–1.500 €) | S (R1 §5.1, Anker 7) |
| kilometer | Norm | 14.000 km/J. | S (R1 Q43: 12.800) |
| kilometer | Abschlag bis / ab 150.000 km | 1,5 % / 2,5 % je 10.000 km | B (R1 Q6, Q7) |
| kilometer | Schwellen | 100.000 / 150.000 / 200.000 km, je −2 % | B (Q7) / S (200.000) |
| zustand | Optikgewichte | Lack 0,40 · Innen 0,35 · Karosserie 0,15 · Reifen 0,10 | S |
| zustand | Optikabschlag je Stufe | −4 / 0 / 4,5 / 10 / 16 % | S, kalibriert an R2 Quelle 78 |
| zustand | Mängelabzug | Reparatur frei × 1,15, Deckel 75 % | S |
| ausstattung | Zuschläge, Deckel, Alterung | 1,5–3,5 %, 12 %, −6 %/J. | S (R1 §2.3: nicht beziffert) |
| antrieb | Preisfaktoren | 0,93–1,05 | S (R1 Q9) |
| antrieb | Batterie unbelegt | 0,88 | S (R1 §2.5) |
| antrieb | Diesel Umweltzone | 0,92 | S |
| marke | Preis- / Teilefaktoren | 0,94–1,06 / 0,85–1,60 | F / S |
| saison | Amplituden | Cabrio 10 % · Sport 8 % · SUV 5 % · Transporter 3 % · Rest 2,5 % | S (Richtung B, R1 Q35) |
| saison | Nachfrage-Verstärkung | 1,6 | S |
| region | Grundfaktoren, Schwerpunkt | 0,97–1,03, +4 % / −3 %, Grenzen 0,93–1,07 | S (R1 Q33, Q34) |
| region | Nachfrage je Region | 0,74–1,12 | S |
| region | Stellplatz je Markttag | 6–11 € | S, kalibriert auf 25 €/Tag |
| nachfrage | Preiselastizität auf den Wert | 0,35 | S |
| nachfrage | Preisklassenfaktor | 1,15 … 0,66 (30.000 €) … 0,35 | A (R1 Q36) |
| nachfrage | Segmenttrends | −4 % … +1,5 % je Spieljahr | B (SUV, Oberklasse, R1 Q9) / S |
| marktindex | Grenzen, Grundschwankung | 0,88–1,12, 2 %/Marktmonat | S (R1 §1.1) |
| marktindex | 10 Ursachen | siehe 12.2 | B/S/F je Ursache |
| historie | Unfall leicht / mittel / schwer | 0,92 / 0,85 / 0,75 | S (R1 §2.7) |
| historie | Bagatellgrenze | 750 € | S |
| historie | Tacho nachgewiesen | 0,80 | S |
| historie | Tachoquote privat / Auktion | 12 % / 2 % | F (R2 §20.4) |
| historie | Lücke, HU, Scheckheft, Wasser | 0,97 / 0,94–1,015 / 1,02 / 0,70 | S |
| preislabel | Schwellen | −10 / −4 / +4 / +12 % | F, offen (R1 Q38) |
| verkaufswahrscheinlichkeit | p0 | 0,018 | B (R1 Q11) |
| verkaufswahrscheinlichkeit | k | 10 (6–14) | S (R1 Q37), **offen** |
| verkaufswahrscheinlichkeit | Antriebsfaktoren | Elektro 1,12 · Diesel 0,90 | B (R1 Q14, Q25) |
| verkaufswahrscheinlichkeit | Zustandsfaktoren | 1,08 … 0,30 | S |
| verkaufswahrscheinlichkeit | Sichtbarkeit Kanäle, Fotos, Deckel | Hof 0,25 · Börse 0,75 …, Deckel 1,12 | S |
| verkaufswahrscheinlichkeit | Risikobestand | 90 Markttage | B (R1 Q13) |
| nachlass | Dreieck | 0 / 3,5 / 10 %, Obergrenze 12 % | S (R1 §3.6) |
| nachlass | Barzahlung max. | 5 % | B (C-Quelle, R1 Q32) |
| zahlungsbereitschaft | Kundentypen | −22 % … +9 % | S |
| standkosten | Pflege, Zins | 3 €/Tag, 7,5 % | S |
| standkosten | Prüfwert | 25 €/Tag, 1.400 €/Fahrzeug | B (R1 Q13, Q14) |
| reparatur | Stundensätze | 55 / 95 / 150 / 202 € | A / S / S / B (R1 Q27) |
| reparatur | Hochvolt | +20 % | S (Richtung B, R2 Quelle 81) |
| reparatur | Qualität Notlösung / Neuteil | 0,35 / 1,55 | S |
| aufbereitung | Basis / Standard / Premium | 180 / 450 / 820 € | B als Spanne (R2 Quelle 76–78) |
| aufbereitung | Dauer | 3 / 7 / 12 Markttage | B (3 Tage, R2 Quelle 54) / S |
| aufbereitung | Preiswirkung max. | 15 % | B (R2 Quelle 78) |
| hu | Gebühr, Nachprüfung, Quote | 163 €, 20 €, 20 % | B (R2 §6) |
| gewaehrleistung | Haftung, Beweislast | 24 (12) Monate, 12 Monate | B (R2 §2) |
| gewaehrleistung | Rücklage | 1,5 % VK, 220–600 € × Risiko | S (R1 Q28) |
| gewaehrleistung | Reklamationsgewichte | Technik 0,70 · Unfall 0,18 · km 0,02 | B (R2 §18) |
| nebenkosten | Auktionskommission | 250 € + 1 % | B (C-Quelle, R2 Quelle 66) |
| nebenkosten | Inseratsgebühr | 22 € je Marktmonat | S |
| steuern | USt in der Marge | 19/119 | B (§ 25a UStG, R2 §4) |
| steuern | Ertragsteuer vereinfacht | 30 % je Quartal, Verlustvortrag | S |
| einkauf | Zielertrag | 300 € + 5,5 %, 3–13 % | S, geprüft an R1 Q17 |
| einkauf | Abschlag privat / Auktion / Inzahlungnahme | 25 / 24 / 32 % ± 10 | S (R1 §5.3, R2 §9) |
| einkauf | Kleinbetrag | bis 58 % unter 9.000 € | A (R1 Q31) |
| einkauf | Schätzfehler je Prüfstufe | 25 / 16 / 9 / 4 / 1,5 % | S (Richtung B, R2 Quelle 60) |
| einkauf | Prüfkosten | 0 / 0 / 49 / 89 / 299 € | B (R2 §8) |
| grosshandel | Gebot | 82 % von V − 150 €, ab 60 Markttagen | S |
| winterlager | Lagerplatz, Zins, Ein-/Auslagern | 3 €/Spieltag, 7,5 %/Jahr auf den EK, 150 € | S (neu, Vorschlag) |
| winterlager | Mindestdauer, Plätze | 28 Spieltage, 2–12 | F |
| fixkosten | Löhne | Mechaniker 3.100 € … +22 % | B (R2 §15, §20.3) |
| fixkosten | Betrieb, Inhaberentnahme | siehe 8.9 | S / F |
| finanzierung | Zinsen, Kreditlinie | 8,9 % + Auslastung, Deckel 18 %; 60 % Bestand + 150 % EK | S / F |
| finanzierung | Vermittlungsprovision | 200–600 €, einmalig | S (R2 §10) |
| servicegeschaeft | DB je besetzter Bühne | 250 € je Markttag | A (R2 Quelle 79, R1 Q27) |
| kennzahlen | Zielbänder | siehe Abschnitt 11 | B/A |
| exploitschutz | Sättigung k, Fenster, Untergrenze | 1,4, 28 Markttage, 0,45 | F, simuliert |
| exploitschutz | Bestandsdeckel, Mondpreisgrenze | 40 %, 1,3 × I | F |
| wettbewerb | Abgriff | 4 % je Prozentpunkt, Deckel 88 %, −4 % je Rang | F |
| belohnungsdeckel | Erfolge, Questanteile | 0 €, 5–60 % des Wochengewinns | F (Kanon-Leitplanke) |

---

## 20. Offene Kalibrierung

Was erst Playtest, gekaufte Daten oder die gemeinsame Kalibrierung mit anderen Kapiteln zeigen. Die Liste steht auch maschinenlesbar in `preismodell.json` → `offene_kalibrierung`.

| Nr | Was | Warum offen | Wie prüfen |
|---|---|---|---|
| 1 | **Marge je Fahrzeug gegen Fixkosten** | Betrieb trifft 3,3 %, aber Spanne 29,5 % statt 10–20 %, Rohertrag 14,1 % statt < 7 %, Fahrzeuggeschäft allein −1,7 % (16.5) | gemeinsam mit K9/K10: Abschläge und Zielertrag senken, Fixkosten senken, bis die Bänder passen |
| 2 | **Liquidität auf Stufe 1** | `lehrbuch` in 1 von 4 Seeds pleite (Spieltag 130), weil der Bot keinen Notverkauf kennt | Bot um Notverkauf erweitern; im Spiel Liquiditätswarnung und Notverkauf im Tutorial |
| 3 | **Winterlager** (neu) | Ohne Lager trägt keine Saisonstrategie (12.4); das Lager ist ein Vorschlag mit geschätzten Kosten | Playtest: Ist ein Vorteil von rund 440 € je Cabrio lohnend genug, um gelernt zu werden? Entscheidung des Projektinhabers |
| 4 | Preiselastizität k = 10 | in keiner Quelle; aus „dreimal so viele Anfragen“ zurückgerechnet (R1 Q37) | Playtest: Fühlt sich −5 % spürbar an, ohne dass Unterbieten alles löst? Preisfenster (16.4) |
| 5 | Rohertrag je Gebrauchtwagen in Deutschland | größte Datenlücke beider Recherchen | DAT-Report 2026 oder ZDK-Branchendaten kaufen |
| 6 | Aufteilung der Standkosten | belegt ist nur die Summe von rund 25 € | Gegenprobe an Händlerkalkulationen; Verhalten der Billigfahrzeuge |
| 7 | durchschnittlicher Nachlass | nur Obergrenzen belegt | ADAC-Studie im Original; K2-Simulation |
| 8 | Restwerte ab Jahr 8 | keine deutsche Quelle jenseits von Jahr 5 | eigene Auswertung öffentlicher Inserate |
| 9 | Werkstattanteil | über 60 % gilt für Markenbetriebe, nicht für einen reinen Gebrauchtwagenhof | Playtest: zweite Säule oder Pflichtaufgabe? |
| 10 | Marktzeitfaktor 7 | Kanon-Festlegung; bestimmt die Zahl der Geschäfte je Spieljahr und die Saisonwirkung | Sitzungslänge 30–90 Minuten gegen Zahl der Entscheidungen (K6) |
| 11 | Inseratsgebühren | keine Quelle, nur Exploitschutz | Strategie `inserat_spam` (scheitert, 16.2) |
| 12 | Tachoquote | 1,99 bis 30 %, keine belastbar | bewusst offener Designparameter |
| 13 | Aufdeckungsquote bei Betrug | Gewinnschwelle rund 32 % (13.5), Vorbild 10,5 % | gemeinsame Simulation mit K2 und K9 |
| 14 | Kleinwagen-Anker | Modell +10,7 % über dem belegten Segmentpreis (16.1) | Kanon-Anker 24.000 € auf rund 22.000 € prüfen |
| 15 | Wartezeit fehlender Hebebühnen | Parameter vorhanden (4 Markttage), im Bot noch nicht simuliert | Bot erweitern; beantwortet auch die K10-Frage nach der zweiten Bühne |
| 16 | Tempo des ersten Aufstiegs | 174 Spieltage auf dem Hinterhof (17.1) | K8 und Playtest |

---

## 21. Kanon-Ergänzungen und Abgleich mit anderen Kapiteln

### 21.1 Ergänzungen in `daten/kanon_vorschlaege/k1_preismodell.json`

Der Kanon selbst wurde **nicht** geändert. `python3 tools/kanon_check.py` meldet nach den Ergänzungen: keine Fehler.

* **14 Ereignisse:** `marktbericht_erstellt` · `marktursache_begonnen` · `marktursache_beendet` · `preisschild_gesetzt` · `preis_gesenkt` · `standtagsschwelle_erreicht` · `grosshandel_abgegeben` · `wettbewerber_war_schneller` · `schaetzung_bestaetigt` · `ertragsteuer_gezahlt` · `kreditlinie_bewegt` · `standort_eroeffnet` · **neu:** `fahrzeug_eingelagert` · `fahrzeug_ausgelagert`.
* **9 Statistiken:** `handelsspanne_mittel` · `rohertrag_mittel` · `standtage_mittel` · `fahrzeuge_ueber_90_markttage` · `belegung_mittel` · `schaetzfehler_mittel` · `wettbewerber_schneller_anzahl` · `werkstatt_deckungsbeitrag` · `inhaberentnahme_gesamt` (plus Einheit `eur_je_tag`).
* **8 Schnittstellen:** `inseratsniveau` · `zielrohertrag` · `maengelabzug` · `bodenwert` · `hu_erwartungskosten` · `verhandlungsnachlass` · `standortgroesse` · **neu:** `winterlager`.
* **1 Ort:** `grosshandelsplatz_dorneufer` (Walbek) – der garantierte Ausgang nach unten braucht einen sichtbaren Ort.

### 21.2 Abgleich mit K9 (Einkauf und Inspektion)

K9 wurde gegen `preismodell.json` abgeglichen, bevor dieses Dokument vorlag. Bestätigt: Prüfkosten, Schätzfehler je Stufe, Auktionskommission und die Abschläge aller Einkaufsquellen stammen aus K1 und werden von `validate_inspektion.py` verglichen. Zu den zwei Punkten, die K9 offen gelassen hat:
* **Zielertrags-Beispiele (K9 §9.1):** Maßgeblich ist Abschnitt 7.3 dieses Kapitels (300 € + 5,5 % von V, 3–13 %). „Zielrohertrag“ in K9 meint denselben Deckungsbeitrag nach Standkosten.
* **Unwissensabschlag der Onlineauktion (K9 §10.3):** K1 rechnet die Unsicherheit über den Schätzfehler der Prüfstufe (Abschnitt 7.4); bei einer Auktion ohne Besichtigung gilt der Fehler der Sichtprüfung (±25 %). Ein zusätzlicher pauschaler Abschlag ist aus K1-Sicht nicht nötig, darf aber als Spielerentscheidung (Sicherheitsabstand) bestehen.

### 21.3 Abgleich mit K10 (Werkstatt und Betrieb)

* **K10 Frage 1 – Deckungsbeitrag je Fahrzeug:** Das Band 1,5–4 % in `kennzahlen` ist die **reale** Referenz; die Simulation liegt mit 8,3 % (Fachhändler) bzw. 9,9 % (Hinterhof ohne den Pleite-Seed) deutlich darüber (Abschnitt 16.5). Für die Deckungsrechnung in K10 empfiehlt K1, mit dem **simulierten** Wert zu rechnen, bis Punkt 1 der Offenen Kalibrierung gelöst ist. Entscheidung: Band bleibt als Realitätsanker stehen, die Abweichung ist dokumentiert.
* **K10 Frage 2 – zweite Hebebühne ohne zweiten Mechaniker:** Im Bot bringt sie tatsächlich nichts, weil der Werkstattbeitrag nur besetzte Bühnen zählt und die Wartezeit fehlender Bühnen noch nicht simuliert ist (Offene Kalibrierung 15). Im Spiel verkürzt sie die Wartezeit (`aufbereitung.wartezeit_je_fehlende_hebebuehne_markttage` = 4) – das muss der Bot noch abbilden, bevor die Stufe 3 endgültig zwei Bühnen bekommt.
* **UVV-Prüfung der Hebebühnen (180 € je Marktjahr):** fehlt in K1 und wird bei der nächsten Kalibrierung in `fixkosten` aufgenommen; die Wirkung ist kleiner als 0,1 Prozentpunkte Rendite.
* **Qualitätsstufe `nachbau` (Faktor 1,25):** K1 übernimmt den Vorschlag aus K10 inhaltlich; er wird in `reparatur.qualitaetsfaktor` ergänzt, sobald der Kanon die vierte Stufe aufnimmt.

### 21.4 Abgleich mit K2 (Verhandlung)

`tools/verhandlungssim.py` importiert `preissim` und nutzt `preislabel`, `max_einkaufspreis`, `erzeuge_angebot` und das Inseratsniveau. Die K2-Tests laufen nach den Änderungen dieses Kapitels weiter durch (Abschnitt 16.6). K1 gibt K2 vor: Nachlass im Mittel 4,5 %, harte Obergrenze 12 %, Zahlungsbereitschaft nach 10.2, Aufdeckung von Betrug deutlich über 32 %.

### 21.5 Was in diesem Durchgang geändert wurde

Gegenüber dem Stand vom 2026-11-27 (vor dem Abbruch der Sitzung) sind hinzugekommen: dieses Dokument; die Regel **Winterlager** (`preismodell.json` → `winterlager`, `zeit.in_spielzeit`, Funktionen `winterlager` und `saisonlager_rechnung`, zwei Tests); drei neue Einträge in `offene_kalibrierung` (Marge gegen Fixkosten, Liquidität Stufe 1, Aufdeckungsquote) und die Überarbeitung des Eintrags „Saisonamplituden“; in `k1_preismodell.json` zwei Ereignisse und eine Schnittstelle. Alle übrigen Zahlen sind unverändert; `fortschritt_referenz` und `belohnungsdeckel` wurden neu nachgerechnet und stimmen mit der Datei überein.

---

## 22. V8-Kalibrierung (2026-11-28)

**Anlass.** Inhaber-Vorgabe V8 (`docs/INHABER-VORGABEN.md`): Rohertrag je Fahrzeug 10 bis 18 Prozent vom Verkaufspreis, Umsatzrendite des Betriebs 1,0 bis 1,4 Prozent nach allen Kosten. Vor der Kalibrierung lag der Lehrbuch-Händler (Fachhändler, 4 Seeds) bei **29,6 Prozent Spanne** und **3,2 Prozent Umsatzrendite**, der Deckungsbeitrag je Fahrzeug bei 1.365 € statt rund 320 € in der V8-Musterrechnung.

### 22.1 Was falsch war und was geändert ist

| Nr. | Befund | Art | Änderung |
|---|---|---|---|
| 1 | Der Bot konnte sich die günstigsten Angebote aussuchen und realisierte rund 30 Prozent Abschlag; echte Händler erzielen 10 bis 20 Prozent (R1 3.1). | zu großzügig | Angebotsabschläge × 0,9 (`einkauf.abschlag_erwartet`), Konkurrenz-Abgriff 0,04 → 0,06 (`wettbewerb`) |
| 2 | Der geplante Zielrohertrag (300 € + 5,5 Prozent ≈ 1.290 €) lag weit über dem V8-Deckungsbeitrag. | zu großzügig | 200 € + 1,5 Prozent (≈ 470 € bei 18.000 €), abgeleitet aus V8: Deckungsbeitrag = Fixkostenanteil + 1 Prozent Gewinn |
| 3 | Der Werkstattbeitrag zog den Mechanikerlohn ab, der schon in den Fixkosten steht. | Rechenfehler | 250 → 350 € je besetzter Bühne und Markttag; abgezogen werden Teile und rund 40 € Werkstatt-Gemeinkosten |
| 4 | Die Umsatzrendite bezog sich nur auf den Fahrzeugumsatz, obwohl das Ergebnis die Werkstatt enthält. | Definitionsfehler | Nenner ist jetzt der Gesamtumsatz einschließlich Werkstatt (`gesamtumsatz_eur`), wie in der Branchenstatistik |
| 5 | Ein eigener Aufbereiter kostete rund 3.500 € im Monat, sparte aber je Fahrzeug nichts. | Modelllücke | Mit eigenem Aufbereiter kostet die Aufbereitung je Fahrzeug nur das Material (35 Prozent), gleiches Prinzip wie der Satz der eigenen Werkstatt |
| 6 | Die Prüfung erlaubte 2 bis 4 Prozent Rendite; Rückfälle wären nur Warnungen gewesen. | Prüflücke | Ziel 1,0 bis 1,4 Prozent; weit außerhalb ist ein **Fehler**; neue Prüfung der Spanne je Preisband (`v8_preisbaender`), das V8-Referenzband 15.000 bis 25.000 € ist hart |
| 7 | Die Wachstumsprüfung meldete bei zwei Spieljahren das Anlaufjahr als „unbegrenztes Wachstum" (Faktor 11 statt 0,84 mit drei Jahren). | Messartefakt | Wachstum wird erst ab drei Jahren bewertet |

Jede geänderte Zahl trägt ihre Begründung und den alten Wert in `preismodell.json` am Wert selbst. `fortschritt_referenz` und `belohnungsdeckel` sind mit `--schreibe-referenz` neu gerechnet.

### 22.2 Ergebnis (echter Lauf, 4 Seeds, 3 Spieljahre, 57.669 Geschäfte)

`preissim.py --pruefe`: **0 Fehler**, 3 Warnungen. `test_preissim`: 80 Tests OK.

| Preisband | Verkäufe | Spanne (VK − EK − Reparatur) | Staffel | DB je Fahrzeug |
|---|---|---|---|---|
| 3.000 bis 8.000 € | 1.675 | 30,9 % | 22–35 % ✓ | 294 € |
| 8.000 bis 15.000 € | 5.175 | 21,9 % | 14–22 % ✓ | 496 € |
| **15.000 bis 25.000 € (V8-Referenz)** | 4.345 | **17,3 %** | **10–18 % ✓** | 935 € |
| über 25.000 € | 85 | 20,6 % | 8–12 % ✗ (Warnung) | 2.408 € |

| Strategie | Umsatzrendite | Pleiten (von 4) | vorher |
|---|---|---|---|
| lehrbuch | **0,92 %** (V8: 1,0–1,4, knapp darunter, Warnung) | 0 | 3,32 % |
| reparatur_flip | 0,94 % | 0 | |
| preisdruecker | 2,97 % (Meisterschaft, Branchenziel rund 3 %) | 0 | 4,40 % |
| kredithebel | 0,14 % | 1 | 2,36 % |
| auktions_arbitrage | −0,49 % | **2** | 0,61 % |
| qualitaetsfokus | −50,4 % | **4** | −0,28 % |
| billigkauf_flipper, inserat_spam | stark negativ | 4 | schon vorher Fallen |

### 22.3 Offene Punkte

* **V8-1 Spanne der teuren Fahrzeuge.** Über 25.000 € liegt die Spanne bei rund 21 statt 8 bis 12 Prozent (85 Verkäufe, Warnung). Die Kosten je Fahrzeug steigen dort mit dem Wert (Standkosten, Teile), der Zielrohertrag ist auf 6 Prozent gedeckelt; zu klären mit mehr Fahrzeugen dieser Klasse ab Vertragspartner.
* ~~**V8-2 Ausbaustufen neu auslegen.**~~ **Erledigt in Abschnitt 23.** Die Stufen (`fortschritt_referenz`, K10 Ausbaustände) sind auf die alten Margen ausgelegt. Mit V8-Margen verdient der **Kleinhändler mehr als der Fachhändler** (Tagesgewinn 826 € gegen 395 €), weil der Fachhändler höhere Fixkosten, aber dieselbe Werkstatt mit einem Mechaniker hat; beim Kleinhändler deckt die Werkstatt die Fixkosten schon allein. Vorschlag: zweite Bühne nur mit zweitem Mechaniker, Werkstatt-Gemeinkosten als eigener Posten je Bühne, Personal je Stufe neu ausrichten. Das ist eine Entscheidung über das Fortschrittsgefühl und gehört mit K10 zusammen.
* ~~**V8-3 Spielbare Strategien.**~~ **Erledigt in Abschnitt 23.** Qualitätsfokus und Auktions-Arbitrage tragen sich nicht mehr. Beide haben höhere Kosten je Fahrzeug (Gutachten 299 €, Premiumaufbereitung 820 €, Auktionskommission) und weniger Stückzahl; mit dünnen Margen reicht das nicht. Ohne Gegenmaßnahme bleibt im Spiel praktisch ein Weg (Lehrbuch und seine Abwandlungen). Vorschlag: strategieabhängiger Zielrohertrag (wer teurer prüft, plant mehr Marge ein) und ein Preisaufschlag für nachweislich geprüfte Fahrzeuge.
* ~~**V8-4 Werkstattbeitrag 350 €**~~ **Erledigt in Abschnitt 23 (wieder 250 €).** ist eine Schätzung mit einem bewusst kleinen Abschlag für Gemeinkosten; mit 250 € gingen Fachhändler und Vertragspartner pleite, mit 390 € lag der Werkstattanteil über der belegten Obergrenze von 68 Prozent. Der richtige Wert hängt an V8-2.
* **Folgen in anderen Kapiteln, schon nachgezogen:** K9 Preisfaktoren der Einkaufsquellen, K10 Deckungstabelle (jetzt tragen sich alle Stufen), K4 Questdeckel (alle 42 Knoten, keine Belohnung über dem Deckel), K2 Verhandlung (P10-Grenze 15 → 20 Prozent, begründet in `verhandlungssim.py`).

---

## 23. Stufen und Strategien neu ausgelegt (2026-11-28)

**Anlass.** Nach der V8-Kalibrierung (Abschnitt 22) verdiente der Kleinhändler mehr als der Fachhändler, die beiden obersten Stufen gingen pleite, und Qualitätsfokus und Auktionshandel trugen sich nicht mehr. Die Ursachen waren überwiegend Modellfehler, die die alten, zu hohen Margen verdeckt hatten. Alles hier ist **Vorschlag (Claude)** im Rahmen der Entscheidungsbefugnis; jede Zahl trägt Begründung und alten Wert in `preismodell.json`.

### 23.1 Was falsch war

| Nr. | Befund | Änderung |
|---|---|---|
| 1 | **Gutachten wurde nie vermerkt.** Qualitätsfokus zahlte 299 € je Fahrzeug, der Vertrauensbonus beim Kunden kam nie an. | `gutachten_vorhanden` wird beim Kauf gesetzt |
| 2 | **Vertrauen wirkte nicht auf den Verkauf.** Offene Historie, Gutachten, frische HU und Garantie hoben nur die Zahlungsbereitschaft, ein geprüfter Wagen stand so lange wie ein ungeprüfter. | `vertrauensbonus()` hebt auch das Inseratsniveau, an dem die Preisabweichung gemessen wird (gleiche Werte, gleicher Deckel 6 Prozent) |
| 3 | **Der Verkäufer war reine Kosten.** Er verkaufte kein Auto schneller, die Provision aus den Daten wurde nie gebucht. | +25 Prozent Verkaufswahrscheinlichkeit je Verkäufer (Deckel +50), Provision 10 Prozent des Rohertrags je Verkauf |
| 4 | **Zweigbetriebe zahlten volle Betriebskosten.** Der Hof in Oberdorne trug Gebäude, Werbung und Versicherung eines Haupthauses und ging als einziger Standort pleite. | Betriebskosten skalieren mit der Regionsgröße wie Stellplätze und Personal |
| 5 | **Leere Hebebühnen** in fünf von sieben Referenzstufen. | Je Hebebühne ein Mechaniker |
| 6 | **Pflicht-Verkäufer**, der sich mit V8-Margen nicht trägt. | Nicht mehr in der Referenzbesetzung, im Spiel weiter einstellbar |
| 7 | **Inhaberentnahme fiel** vom Kleinhändler (3.000 €) zum Fachhändler (2.800 €). | Hinterhof 1.300 €, danach steigend um 600 € je Stufe (2.200 bis 5.200 €) |
| 9 | **Kein Notverkauf.** In der Geldklemme hielt der Händler an unverkauften Autos fest, bis er zahlungsunfähig war. | Bei leerem Konto und ausgeschöpfter Kreditlinie geht das am längsten stehende Auto an den Großhandel (`finanzierung.notverkauf_an_grosshandel`) |
| 10 | **Der erste Hof war nicht überlebensfähig.** 18.000 € Startkapital reichen nicht für sieben Plätze; mit 1.600 € Entnahme ging der Hinterhof in zwei von sechs Startvarianten im ersten Jahr pleite. | Entnahme auf dem Hinterhof 1.300 €, genau Lebenshaltung plus Nebenkosten der Hofwohnung aus K5 (der Erbe wohnt über der Werkstatt, Weltbibel); dazu entfällt die Liquiditätsreserve bei leerem Hof. Alle 16 geprüften Startvarianten überleben |
| 8 | **Betriebskosten** von Haus mit Namen und Institution wuchsen um je rund 33 Prozent, die Stellplätze um 10. | Wachsen jetzt ungefähr wie die Stellplätze (Schätzung) |

Dadurch kann der Werkstattbeitrag wieder auf **250 €** je besetzter Bühne und Markttag (mit berichtigter Begründung: Lohn nicht abgezogen, dafür rund 140 € Werkstatt-Gemeinkosten), und der Zielrohertrag auf **150 € + 1 Prozent** – praktisch die V8-Musterrechnung (rund 330 € bei 18.000 €).

### 23.2 Ergebnis (echter Lauf, `preissim.py --pruefe`, 4 Seeds, 3 Spieljahre)

**0 Fehler**, 76.718 Geschäfte; alle 16 Prüfer ohne Fehler, Testsammlung 1.332 Tests OK. Tagesgewinn je Stufe (`fortschritt_referenz`, neu geschrieben):

| Hinterhof | Kleinhändler | Fachhändler | Vertragspartner | Spezialist | Haus mit Namen | Institution |
|---|---|---|---|---|---|---|
| 260 € | 656 € | 986 € | 1.264 € | 2.185 € | 2.953 € | 4.157 € |

Jede Stufe verdient mehr als die davor, keine geht pleite (Test `test_jede_stufe_verdient_mehr_als_die_davor`).

| Strategie | Umsatzrendite | Pleiten (von 4) | vor 23 |
|---|---|---|---|
| lehrbuch | 1,90 % | 0 | 0,92 % |
| qualitaetsfokus | 2,86 % | 0 | −50,4 %, 4 Pleiten |
| reparatur_flip | 1,78 % | 0 | 0,94 % |
| preisdruecker | 3,27 % | 0 | 2,97 % |
| auktions_arbitrage | 1,02 % | 0 | −0,49 %, 2 Pleiten |
| kredithebel | 1,31 % | 0 | 0,14 %, 1 Pleite |
| billigkauf_flipper, inserat_spam | negativ | 4 | absichtliche Fallen |

Spanne im V8-Referenzband (15.000 bis 25.000 €): **17,4 Prozent** (Staffel 10 bis 18). Neue Prüfregel: jede Strategie in `kennzahlen.spielbare_strategien` darf in keinem Lauf pleitegehen.

### 23.3 Offene Punkte

* **Lehrbuch-Rendite 1,90 Prozent** liegt über V8 (1,0 bis 1,4); Warnung, kein Fehler. Grund ist gewollt: Der ehrliche, offenlegende Händler verkauft jetzt schneller. Weiter senken ließe sie sich nur mit einem Zielrohertrag unter der V8-Musterrechnung. Im Spieltest prüfen, ob der Normalfall eines echten Spielers eher beim Lehrbuch oder darunter liegt.
* **Meisterschaft in der Verhandlung** liegt 19,1 Prozent vor dem Lehrbuch (K2-Grenze 20 Prozent) – knapp; im Spieltest beobachten.
* **Wirkung von Vertrauen und Verkäufer** (6 Prozent Deckel, +25 Prozent je Verkäufer) ist Schätzung; die Richtung ist belegt (R2 Abschnitt 14), die Höhe nicht.
* **V8-1** (Spanne über 25.000 €) bleibt offen.
* **Vertrauen und Marktdurchschnitt.** Die Standzeit-Eichung aus R1 (56 Tage) gilt für den Markt ohne Vertrauenswirkung; ein vollständig offenlegender Händler verkauft schneller. Ein Versuch, nur Vertrauen über der Offenlegung zählen zu lassen, ließ die Stufenleiter einbrechen (Spezialist mit Verlust) und wurde zurückgenommen. Die Eichungstests rechnen ausdrücklich ohne Vertrauenswirkung, ein eigener Test prüft, dass Offenlegung schneller verkauft.
* **Folgen in anderen Kapiteln, schon nachgezogen:** K10 Ausbaustände, laufende Kosten und Deckungstabelle (alle Stände tragen sich); K4 Questdeckel (alle Belohnungen passen unverändert; der Test rechnet die Deckel jetzt aus K1 nach); K5 Hofwohnung 250 statt 380 € laufende Kosten; K2 Kennzahlen im Text.
