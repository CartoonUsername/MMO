# Kapitel 2 – Fahrzeugkatalog: die 64 Modelle, die das Spiel tragen

**Stand:** 2026-11-27 · **Regelversion:** `autohaus_regeln_v1` · **Daten:** `daten/fahrzeuge.json`
**Prüfung:** `tools/validate_fahrzeuge.py` · **Namensprüfung:** `docs/kapitel/02a-Markenpruefung.md`
**Ergänzungen zum Kanon:** `daten/kanon_vorschlaege/w2_fahrzeugkatalog.json`

**Status:** *Vorschlag (Claude, autorisiert nach CLAUDE.md).* Bestätigt durch den Projektinhaber sind nur die Vorgaben V1 bis V9 (`docs/INHABER-VORGABEN.md`). **Alle Zahlen in diesem Kapitel und in der Katalogdatei sind Platzhalter**: begründet aus R1 und R2, aber nicht gemessen und ausdrücklich zum Ändern gebaut. **Alle Marken, Modelle, Orte und Personen sind frei erfunden** (Abschnitt 11).

---

## 1. Was dieser Katalog ist – und was er nicht ist

Der Katalog ist die **Warenliste des Spiels**. Er sagt, welche Autos es gibt, wie sie heißen, wie sie kaputtgehen und für wen sie interessant sind. Er ist damit die Grundlage von vier Dingen gleichzeitig:

1. dem **Einkauf** – was überhaupt im Angebot auftauchen kann,
2. der **Bewertung** – woran man ein gutes von einem schlechten Exemplar unterscheidet,
3. der **Enzyklopädie** – dem Wissen, das sich durch Arbeit füllt und beim nächsten Kauf nützt (R9 M14, Rang 11 der Top 25),
4. der **Sammlung** – den Album-Achsen mit bekannten Leerstellen (R9 M12, Rang 16).

| Der Katalog enthält | Der Katalog enthält nicht |
|---|---|
| 64 Modelle zu den 8 Kanon-Marken, mit Bauzeitraum, Karosserieformen, Antrieben | Den Preis eines konkreten Fahrzeugs am Stichtag (→ K1, `daten/preismodell.json`) |
| Neupreis damals und heutigen Vergleichspreis als **Anker** | Die Wertverlustkurve selbst, Kilometer-, Zustands- und Saisonfaktoren (→ K1) |
| Typische Mängel je Modell mit Alters- und Kilometerabhängigkeit und Kostenspanne | Die Werkstattlogik: Kapazität, Dauer, Qualitätsstufen (→ K6) |
| Beliebtheit je Kundentyp und Region als Zahl von 0 bis 5 | Das Verhandlungsgespräch (→ K2, R11/R12) |
| Rollen (Einsteigerauto, Falle, Geheimtipp, …), Seltenheit, Sammlerstatus | Die Erfolgs- und Questliste (→ K3, K4) |
| Die Mängelformel als **Datenvertrag** | Die Umsetzung der Formel (→ Regelkern) |

**Die Trennlinie ist bewusst scharf:** Dieses Kapitel liefert *Eigenschaften*, K1 liefert *Preise*. Sonst stehen am Ende zwei Wahrheiten über denselben Wagen in zwei Dateien. Die einzigen Zahlen, die der Katalog selbst verantwortet, sind die beiden Neupreis-Anker je Modell, die Mängelwahrscheinlichkeiten und die Reparaturkostenspannen – und jede davon wird gegen den Kanon und gegen R1/R2 geprüft.

---

## 2. Die Zahlen des Katalogs (wirklich nachgerechnet)

`tools/validate_fahrzeuge.py` rechnet diese Werte bei jedem Lauf selbst nach; der Block `zaehlung` in der Datei muss übereinstimmen, sonst ist es ein Fehler.

| Größe | Wert |
|---|---|
| Modelle | **64** (gefordert 55–75) |
| Modelle je Marke | Vorlander 10, Nirako 9, Valtor 9, Mirell 8, Berghauer 8, Kaldra 8, Torrek 6, Nuvolt 6 (gefordert 6–10) |
| Besetzte Segmente | **10 von 10** – Kleinwagen 10, Kompaktklasse 10, Mittelklasse 10, SUV/Geländewagen 9, Obere Mittelklasse 5, Cabrio/Roadster 5, Sportwagen/Coupé 5, Transporter 5, Oberklasse 3, Kleinstwagen 2 |
| Besetzte Antriebe | **7 von 7** – Benzin 51 Modelle, Diesel 32, Mild-Hybrid 10, Elektro 9, Vollhybrid 6, Plug-in 5, Autogas 4 |
| Besetzte Karosserieformen | **10 von 10** – Schrägheck 17, Limousine 16, Kombi 11, Coupé 7, SUV 6, Cabrio 6, Pritsche 4, Geländewagen 3, Kastenwagen 3, Hochdachkombi 3 |
| Baujahrzehnte ohne Lücke | **8 von 8** – 1950er 2, 1960er 3, 1970er 4, 1980er 8, 1990er 17, 2000er 29, 2010er 46, 2020er 33 (ein Modell zählt in jedes Jahrzehnt, in dem es gebaut wurde) |
| Typische Mängel | **320**, genau 5 je Modell |
| Mängel je Baugruppe | Elektrik 74, Bremsen 43, Motor 42, Innenraum 42, Karosserie 31, Fahrwerk 25, Lack 23, Getriebe 21, Reifen 19 |
| Sammlerfahrzeuge | **15 von 64 = 23,4 %** (Youngtimer 8, Kultmodell 4, Oldtimer 3) |
| Rollen | Brot und Butter 14, Risiko 14, Traumauto 13, Geheimtipp 10, Sammlerstück 10, **Falle 9**, Nutzfahrzeug 7, Einsteigerauto 6 |
| Modelle mit Problemjahrgang | 8 |
| Modelle mit mehreren Generationen | 4 (Kurant, Veldo, Trutz, Ostral) |

**Eine Zahl, die beim Prüfen aufgefallen ist und die nicht geplant war:** Von 320 Mängeln hängen **74 an der Elektrik** – mehr als an Motor und Getriebe zusammen. Das ist kein Fehler, sondern das Ergebnis zweier Entscheidungen: der Komfort- und Premiummarken (Mirell, Valtor) und der Elektro- und Hybridfahrzeuge. Es passt zu R2 Abschnitt 18, wo technische Mängel 1.382 von 1.755 Schiedsstellenfällen ausmachen. Es bedeutaber auch: die Prüfstufe `vollcheck` (die einzige, die Elektrikmängel aufdeckt) ist im Spiel wertvoller als jede andere – und das muss K9 (Einkauf und Inspektion) in den Preisen der Prüfstufen abbilden.

**Und eine zweite:** `validate_fahrzeuge.py` meldet **8 Einzelreparaturen, die mehr als 60 Prozent des Gebrauchtwerts kosten** – sieben davon sind der Tausch einer **Hochvoltbatterie**. Der Elektrobereich ist strukturell riskant, nicht nur bei den Modellen, die ausdrücklich als Falle gedacht sind.

---

## 3. Aufbau einer Modellzeile

```json
{ "id": "vorlander_veldo", "marke": "vorlander", "name": "Veldo",
  "segment": "kompaktklasse", "karosserieformen": ["schraegheck", "kombi"],
  "bauzeitraum": { "von": 2001, "bis": 2019, "generationen": [ … ] },
  "neupreis_eur_damals": 23900, "neupreis_heute_vergleich": 33000,
  "antriebe": [ { "antrieb": "benzin", "leistung_kw": 90, "leistung_ps": 122,
                  "verbrauch": { "wert": 6.2, "einheit": "l_100km" } }, … ],
  "typische_jahresfahrleistung_km": 15000, "wertverlust_klasse": "mittel",
  "zuverlaessigkeit": 4, "typische_maengel": [ … ], "unterhaltskosten": { … },
  "beliebtheit": { "kundentypen": { … }, "regionen": { … } },
  "besonderheiten": [ … ], "seltenheit": "haeufig", "sammlerstatus": "nein",
  "rollen": ["brot_und_butter"], "charakter": "Das Auto, mit dem der Hof Geld verdient …" }
```

Die vollständige Felddokumentation steht **in der Datei selbst**, unter `felder` – damit sie nicht veralten kann, wenn dieses Kapitel nicht mitgepflegt wird.

### 3.1 Die Mängelformel (Datenvertrag, nicht Programmcode)

```
p = min(p_max,
        p_basis
      + p_je_jahr      × max(0, Alter − ab_alter_jahre)
      + p_je_10000_km  × max(0, (km − ab_km) / 10000))
```

Unterhalb von `ab_alter_jahre` **und** `ab_km` ist `p = 0`. Gezogen wird **einmal bei der Erzeugung des Fahrzeugs, aus dem Seed** – nicht während des Spiels. Das ist wichtig für die Leitplanke „deterministisch mit Seed": derselbe Seed ergibt denselben Wagen mit denselben Mängeln, und ein Nachladen des Spielstands kann einen Mangel nicht wegwürfeln.

Jeder Mangel nennt außerdem `pruefbar_ab_stufe` (Kanon: Sichtprüfung, Probefahrt, Technikprüfung, Vollcheck, Gutachten). Daraus entsteht die eigentliche Entscheidung beim Einkauf: **Welche Prüfstufe lohnt sich bei diesem Modell?** Ein Kaldra Tavo hat seinen teuersten Mangel im Motor (`technikpruefung`), ein Mirell Velmara im Fahrwerk (`probefahrt`) – wer beim Velmara nur eine Technikprüfung kauft, hat 80 Euro für die falsche Information bezahlt.

### 3.2 Zwei Neupreise, und warum

`neupreis_eur_damals` ist der Preis zur Bauzeit, `neupreis_heute_vergleich` der Preis eines vergleichbaren Neuwagens heute. Der zweite ist die **Bezugsgröße für alle Wertkurven** (R1 Abschnitt 1.3 rechnet Restwerte in Prozent vom Neupreis). Der erste ist für die Enzyklopädie und für das Gespräch: „Der Wagen hat 1973 mal 28.600 Euro gekostet" ist ein Satz, der Kunden bewegt.

Beide hängen über einen dokumentierten **Deflator** zusammen (Platzhalter, keine belegte Reihe), damit die Prüfung sie nachrechnen kann:

```
neupreis_eur_damals ≈ neupreis_heute_vergleich / Deflator(Mitte des Bauzeitraums)
```

Toleranz der Prüfung: 25 Prozent. Der Deflator steht in `daten/fahrzeuge.json` unter `deflator` (1955: 7,0 … 2025: 1,03) und ist **ausdrücklich eine Erfindung** – er mischt Kaufkraft und Fahrzeugpreisentwicklung und ist nicht belegt. Er dient nur der inneren Stimmigkeit.

### 3.3 Was die Prüfung sicherstellt

| Prüfung | Grenze | Begründung |
|---|---|---|
| Neupreis gegen Segment-Anker | Fehler außerhalb 0,5–2,0 ×, Warnung außerhalb 0,6–1,8 × | Die Anker stehen im Kanon mit Quellenangabe (R1 Q9/Q10). Eine Premiummarke darf das 1,5-Fache kosten, aber nicht das Dreifache. |
| Reparaturkosten gegen Fahrzeugwert | **Fehler**, wenn eine Einzelreparatur teurer ist als 30 % des heutigen Neupreises | 30 % ist der Restwert eines Fahrzeugs in der Mitte seines Lebens (R1 Abschnitt 1.3, Jahr 5–8). Eine Reparatur, die teurer ist als das Auto, ist kein Mangel, sondern ein Totalschaden. |
| dieselbe Grenze bei 60 % | **Hinweis**, kein Fehler | Bei den Fallen-Modellen ist das die Absicht. Der Hinweis macht sie zählbar. |
| Jedes Segment, jedes Jahrzehnt besetzt | Fehler bei einer Lücke | Sonst hat eine Sammelachse ein Feld, das kein Spieler füllen kann – genau der Fehler, den R9 M12 verbietet. |
| Segment passt zur Marke | Fehler | Der Kanon legt fest, in welchen Segmenten eine Marke baut. Ein Torrek-Transporter wäre ein Widerspruch zum Markencharakter. |
| Modellname steht in `02a-Markenpruefung.md` | Warnung | Zwingt die Namensprüfung mitzuwachsen. |

---

## 4. Die acht Marken

Charakter, Preisklasse, Wertverlust, Zuverlässigkeit und Teilepreise stehen im Kanon (`daten/kanon.json`, Liste `marken`) und sind hier **nicht geändert**, nur ausgefüllt. Spalte „Zuv" ist die Zuverlässigkeit 1–5 (5 ist am besten), „Preis heute" der Vergleichspreis eines Neuwagens in Euro.

### 4.1 Vorlander – die heimische Volumenmarke

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Unauffällig, robust, überall Ersatzteile, nichts Besonderes. Gut, weil langweilig. Niemand schwärmt, niemand warnt. |
| **Preisklasse / Teilepreise / Zielgruppe** | mittel / niedrig – Berufspendler, Familien, Fahrschulen, Handwerk. Der Kunde, der ein Auto braucht, nicht eines will. |
| **Rolle im Spiel** | Das **Brot-und-Butter-Geschäft**. Schnell verkauft, kleine Marge, kaum Überraschungen. Hier lernt der Spieler die Rechnung. |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Kurant | Kleinwagen | Schrägheck | 1994–2009 | 20.500 | Benzin, Diesel | 11.000 | mittel | 4 | häufig | – | Einsteigerauto |
| Veldo | Kompaktklasse | Schrägheck, Kombi | 2001–2019 | 33.000 | Benzin, Diesel, Mild-Hybrid | 15.000 | mittel | 4 | häufig | – | Brot und Butter |
| Marnot | Mittelklasse | Limousine, Kombi | 1996–2012 | 43.000 | Benzin, Diesel, Autogas | 22.000 | mittel | 4 | verbreitet | – | Brot und Butter |
| Kastral | Transporter | Kastenwagen, Pritsche | 2003–2021 | 41.000 | Diesel | 28.000 | langsam | 4 | verbreitet | – | Nutzfahrzeug |
| Brondt | Transporter | Hochdachkombi | 2008–2022 | 38.000 | Benzin, Diesel | 24.000 | langsam | 3 | verbreitet | – | Nutzfahrzeug |
| Tilmar | Kleinwagen | Schrägheck | 2013–2026 | 23.000 | Benzin, Mild-Hybrid | 12.000 | mittel | 4 | häufig | – | Einsteigerauto, Brot und Butter |
| **Welmar** | Mittelklasse | Limousine | 2009–2021 | 45.000 | Benzin, Diesel | 34.000 | schnell | 3 | verbreitet | – | **Falle** |
| **Hespen** | Kompaktklasse | Limousine, Schrägheck | 1984–1996 | 29.000 | Benzin, Diesel | 9.000 | langsam | 3 | selten | Youngtimer | **Geheimtipp**, Sammlerstück |
| Orbin | Kompaktklasse | Kombi | 2017–2026 | 35.000 | Benzin, Diesel, Mild-Hybrid | 26.000 | mittel | 4 | häufig | – | Brot und Butter |
| **Dalmen** | Mittelklasse | Kombi | 1992–2003 | 41.000 | Benzin, Diesel | 18.000 | sehr langsam | 5 | selten | Youngtimer | **Geheimtipp** |

### 4.2 Mirell – Komfort mit Elektronik

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Weiches Fahrwerk, viel Elektronik, schöne Innenräume. Kunden lieben die Probefahrt, die Elektrik macht nach acht Jahren Arbeit. Gespalten: begehrt beim Kunden, gefürchtet in der Werkstatt. |
| **Preisklasse / Teilepreise / Zielgruppe** | mittel bis hoch / hoch – Rentnerpaare, Firmenflotten, Komfortsucher, Unentschlossene – und Schnäppchenjäger, die den Verfall nicht einrechnen. |
| **Rolle im Spiel** | Die **Risikomarke der Mittelschicht**. Ein gutes Exemplar bringt die beste Marge des Mittelfelds; ein schlechtes bindet Geld in einer Luftfederung. |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Velmara** | Obere Mittelklasse | Limousine, Kombi | 2004–2016 | 70.000 | Benzin, Diesel | 24.000 | sehr schnell | 2 | verbreitet | – | **Falle**, Risiko |
| Ondrav | Mittelklasse | Limousine | 1998–2010 | 52.000 | Benzin, Diesel | 19.000 | schnell | 2 | verbreitet | – | Risiko |
| **Serafel** | Cabrio/Roadster | Cabrio | 2002–2014 | 62.000 | Benzin, Diesel | 9.000 | schnell | 2 | selten | – | **Falle**, Traumauto |
| Castrade | Obere Mittelklasse | Limousine | 1984–1995 | 58.000 | Benzin, Diesel | 11.000 | langsam | 2 | selten | Youngtimer | Risiko, Sammlerstück |
| Malvoit | Mittelklasse | Kombi | 2011–2023 | 56.000 | Benzin, Diesel, Plug-in | 21.000 | schnell | 3 | verbreitet | – | Risiko |
| Lirande | Cabrio/Roadster | Cabrio | 2015–2026 | 64.000 | Benzin, Mild-Hybrid | 8.000 | mittel | 3 | verbreitet | – | Traumauto |
| **Celvora** | Obere Mittelklasse | Limousine | 2016–2026 | 74.000 | Vollhybrid, Benzin | 18.000 | langsam | 4 | verbreitet | – | **Geheimtipp**, Brot und Butter |
| Solvarde | Mittelklasse | Coupé | 1994–2004 | 54.000 | Benzin | 10.000 | langsam | 3 | selten | Youngtimer | Sammlerstück |

### 4.3 Berghauer – Nutzfahrzeug und Allrad

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Laut, durstig, unzerstörbar. Im Umland begehrt, in der Umweltzone unverkäuflich. Hervorragend bei Handwerk und Landwirtschaft, gleichgültig in der Stadt. |
| **Preisklasse / Teilepreise / Zielgruppe** | mittel / mittel – Handwerksbetriebe, Firmenflotten, Pflegedienste, Exporthändler, Klassikerkreis Oberdorne. |
| **Rolle im Spiel** | Die **Regions- und Saisonmarke**. Dieselben Fahrzeuge sind in Oberdorne im Dezember fast zum Neupreis gesucht und in Grauthal-Mitte nicht zu verkaufen. Hier lernt der Spieler den Standort. |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Trutz** | SUV/Geländewagen | Geländewagen | 1958–1984 | 52.000 | Benzin, Diesel | 5.000 | sehr langsam | 5 | sehr selten | **Kultmodell** | **Sammlerstück** |
| **Felsgang** | SUV/Geländewagen | Geländewagen, Pritsche | 1986–2004 | 50.000 | Benzin, Diesel | 13.000 | langsam | 4 | selten | Youngtimer | **Geheimtipp** |
| Kargstein | SUV/Geländewagen | SUV | 2005–2020 | 54.000 | Benzin, Diesel | 18.000 | langsam | 4 | verbreitet | – | Brot und Butter |
| Haldrik | Transporter | Kastenwagen | 2000–2016 | 43.000 | Diesel, Autogas | 26.000 | langsam | 4 | verbreitet | – | Nutzfahrzeug |
| Urwang | Transporter | Pritsche | 2010–2024 | 46.000 | Diesel | 22.000 | langsam | 4 | verbreitet | – | Nutzfahrzeug |
| Stollgrat | SUV/Geländewagen | SUV | 2018–2026 | 58.000 | Mild-Hybrid, Diesel | 17.000 | langsam | 4 | verbreitet | – | Traumauto |
| **Grobach** | Kompaktklasse | Hochdachkombi | 1996–2010 | 34.000 | Benzin, Diesel | 14.000 | langsam | 4 | selten | – | **Geheimtipp** |
| **Lastwang** | Transporter | Kastenwagen, Pritsche | 1974–1992 | 40.000 | Benzin, Diesel | 9.000 | sehr langsam | 3 | sehr selten | Oldtimer | **Sammlerstück**, Nutzfahrzeug |

### 4.4 Kaldra – die Billigmarke

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Niedriger Neupreis, volle Garantiewerbung, dünner Lack, früher Rost, Restwert im Keller. Schlecht – und trotzdem die einzige Tür in den Markt für Erstkäufer. |
| **Preisklasse / Teilepreise / Zielgruppe** | niedrig / niedrig – Erstkäufer, Schnäppchenjäger, Lieferdienste, Rentnerpaare mit kleinem Budget. |
| **Rolle im Spiel** | Die **Lernmarke**. Hier sind die Fehler billig: ein verlorenes Geschäft kostet 800 Euro, nicht 8.000. Zugleich steht hier die härteste Rechnung des Spiels – bei 1.900 Euro Marktwert ist jede Aufbereitung über 250 Euro unwirtschaftlich (R2 Abschnitt 13: „bei niedrigpreisigen Fahrzeugen oft unwirtschaftlich"). |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Vispen | Kleinstwagen | Schrägheck | 2006–2018 | 12.500 | Benzin, Autogas | 8.000 | sehr schnell | 2 | häufig | – | Einsteigerauto |
| Minko | Kleinstwagen | Schrägheck | 2015–2026 | 13.800 | Benzin, Mild-Hybrid | 9.000 | sehr schnell | 3 | häufig | – | Einsteigerauto |
| **Tavo** | Kleinwagen | Schrägheck | 2004–2016 | 16.500 | Benzin, Diesel | 10.000 | sehr schnell | **1** | häufig | – | **Falle** |
| Rilko | Kleinwagen | Schrägheck, Kombi | 2009–2021 | 17.000 | Benzin, Diesel | 12.000 | sehr schnell | 2 | häufig | – | Brot und Butter |
| Pindo | Kompaktklasse | Schrägheck | 2012–2024 | 24.500 | Benzin, Diesel | 14.000 | sehr schnell | 2 | verbreitet | – | Risiko |
| Zamber | Kompaktklasse | Kombi | 2016–2026 | 26.000 | Benzin, Diesel, Autogas | 20.000 | sehr schnell | 2 | verbreitet | – | Nutzfahrzeug |
| **Flinka** | Kleinwagen | Schrägheck | 1997–2008 | 15.500 | Benzin | 9.000 | sehr schnell | **1** | selten | – | **Falle** |
| **Nosko** | Kleinwagen | Schrägheck | 2019–2026 | 22.000 | Elektro, Benzin | 11.000 | sehr schnell | 2 | verbreitet | – | **Falle** |

### 4.5 Nirako – der Import, der hält

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Langweilige Formen, beste Haltbarkeit, Hybrid-Pionier. Hält den Wert wie keine zweite Marke. Der beste im Katalog. Der misstrauische Prüfer findet hier nichts – das ist das Verkaufsargument. |
| **Preisklasse / Teilepreise / Zielgruppe** | mittel / mittel – Rentnerpaare, Pendler, Familien, Fahrschulen, misstrauische Prüfer, Exporthändler. |
| **Rolle im Spiel** | Die **Umschlagmarke**. Verkauft sich von selbst, bringt wenig Prozent und ist im Einkauf das eigentliche Problem: private Verkäufer kennen den Wert. Der Gegenentwurf zu Valtor (viel Marge, viel Risiko). |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Sakuno | Kleinwagen | Schrägheck | 1998–2012 | 25.000 | Benzin | 11.000 | sehr langsam | **5** | verbreitet | – | Brot und Butter |
| **Tomaki** | Kompaktklasse | Schrägheck, Limousine | 2003–2018 | 38.000 | Vollhybrid, Benzin | 16.000 | langsam | 4 | verbreitet | – | **Geheimtipp** |
| Yurano | Mittelklasse | Limousine, Kombi | 2006–2020 | 50.000 | Vollhybrid, Benzin | 19.000 | sehr langsam | **5** | verbreitet | – | Brot und Butter |
| Hokaze | SUV/Geländewagen | SUV | 2010–2024 | 58.000 | Vollhybrid, Benzin | 17.000 | langsam | **5** | verbreitet | – | Brot und Butter, Traumauto |
| Meiryu | Kompaktklasse | Schrägheck | 2016–2026 | 37.000 | Vollhybrid, Mild-Hybrid | 14.000 | langsam | **5** | häufig | – | Brot und Butter |
| **Shirano** | Mittelklasse | Coupé | 1989–1999 | 48.000 | Benzin | 9.000 | sehr langsam | 4 | sehr selten | **Kultmodell** | **Sammlerstück**, Traumauto |
| Akizuna | Kleinwagen | Schrägheck | 2013–2026 | 24.000 | Mild-Hybrid, Benzin | 10.000 | langsam | **5** | häufig | – | Einsteigerauto, Brot und Butter |
| **Ryomi** | SUV/Geländewagen | Geländewagen | 1992–2006 | 52.000 | Diesel, Benzin | 13.000 | sehr langsam | 4 | selten | Youngtimer | **Geheimtipp** |
| Kuroma | Mittelklasse | Limousine | 2019–2026 | 54.000 | Plug-in, Vollhybrid, Benzin | 18.000 | schnell | 4 | verbreitet | – | Risiko |

### 4.6 Valtor – Premium mit großen Zahlen

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Hoher Neupreis, steiler Wertverlust, teure Teile. Große Zahlen auf beiden Seiten der Rechnung. Beeindruckend und gefürchtet. Jeder will mal einen fahren, keiner will die Rechnung. |
| **Preisklasse / Teilepreise / Zielgruppe** | hoch / sehr hoch – Firmenflotten (als Dienstwagen), Enthusiasten, Exporthändler, Schnäppchenjäger mit falscher Rechnung. |
| **Rolle im Spiel** | Die **Hebelmarke**. Hier ist der Rohertrag in Euro am größten und das Kapital am längsten gebunden. Der Lehrfall für die belegte Pleiteursache: nicht fehlender Umsatz, sondern fehlende Liquidität (R2 Abschnitt 19). |
| **Offener Punkt** | Der Markenname hat in der Prüfung einen Treffer als **reale Automarke** ergeben. Umbenennungsvorschlag: `02a-Markenpruefung.md` Abschnitt 6.1. |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Regenta** | Oberklasse | Limousine | 2006–2018 | 138.000 | Diesel, Benzin | 25.000 | sehr schnell | 2 | selten | – | **Falle**, Risiko |
| Imperon | Oberklasse | Limousine | 1994–2005 | 125.000 | Benzin, Diesel | 16.000 | sehr schnell | 2 | sehr selten | Youngtimer | Risiko |
| Senvoir | Obere Mittelklasse | Limousine, Kombi | 2008–2020 | 74.000 | Diesel, Benzin | 28.000 | sehr schnell | 3 | verbreitet | – | Brot und Butter, Risiko |
| Nobila | Obere Mittelklasse | Limousine | 2017–2026 | 79.000 | Plug-in, Diesel, Mild-Hybrid | 24.000 | sehr schnell | 3 | verbreitet | – | Risiko |
| Castellis | SUV/Geländewagen | SUV | 2010–2022 | 76.000 | Diesel, Benzin, Plug-in | 20.000 | schnell | 3 | verbreitet | – | Traumauto |
| Tribun | Sportwagen/Coupé | Coupé | 2004–2016 | 98.000 | Benzin | 9.000 | schnell | 3 | selten | – | Traumauto, Risiko |
| **Legat** | Oberklasse | Limousine | 1968–1979 | 120.000 | Benzin | 5.000 | sehr langsam | 2 | sehr selten | Oldtimer | **Sammlerstück** |
| **Rondale** | SUV/Geländewagen | SUV | 2019–2026 | 95.000 | Elektro, Plug-in | 19.000 | sehr schnell | 3 | verbreitet | – | **Geheimtipp**, Risiko |
| **Orventa** | Sportwagen/Coupé | Coupé, Cabrio | 1986–1997 | 92.000 | Benzin | 7.000 | sehr langsam | 3 | sehr selten | **Kultmodell** | **Sammlerstück**, Traumauto |

### 4.7 Torrek – die Sportwagenschmiede

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Handarbeit in kleinen Serien. Liebhaberfahrzeuge mit stabilen Werten, aber wenigen Käufern und langen Standzeiten. Ehrfurcht. Wer einen Torrek auf dem Hof hat, wird in der Branche wahrgenommen. |
| **Preisklasse / Teilepreise / Zielgruppe** | hoch / sehr hoch – Enthusiasten, Oldtimer-Sammler, Händlerkollegen – fast ausschließlich Seegrund und Grauthal-Mitte. |
| **Rolle im Spiel** | Die **Geduldsmarke**. Zwei bis drei Käufer im Jahr in der ganzen Stadt. Standzeit ist hier kein Nebeneffekt, sondern die Hauptkostenstelle: 90 bis 140 Tage sind normal, das sind 2.250 bis 3.500 Euro, bevor verhandelt wird. |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Falkar** | Sportwagen/Coupé | Coupé | 1956–1968 | 105.000 | Benzin | 3.000 | sehr langsam | 2 | sehr selten | **Kultmodell** | **Sammlerstück** |
| **Grevin** | Cabrio/Roadster | Cabrio | 1974–1989 | 78.000 | Benzin | 4.000 | sehr langsam | 3 | sehr selten | Oldtimer | **Sammlerstück** |
| **Zendar** | Sportwagen/Coupé | Coupé | 1992–2005 | 110.000 | Benzin | 7.000 | sehr langsam | 3 | selten | Youngtimer | **Geheimtipp**, Traumauto |
| Ravell | Cabrio/Roadster | Cabrio | 2003–2015 | 82.000 | Benzin | 6.000 | langsam | 3 | selten | – | Traumauto |
| **Duvent** | Sportwagen/Coupé | Coupé | 2012–2024 | 125.000 | Benzin, Mild-Hybrid | 5.000 | langsam | 3 | selten | – | **Falle**, Traumauto |
| Nevril | Cabrio/Roadster | Cabrio | 2019–2026 | 98.000 | Elektro, Benzin | 4.000 | schnell | 3 | sehr selten | – | Traumauto, Risiko |

### 4.8 Nuvolt – die junge Elektromarke

| Punkt | Inhalt |
|---|---|
| **Charakter und Ruf** | Günstiger Einstieg, große Versprechen. Erste Jahre brutaler Wertverlust, danach stabil; alles hängt am belegten Batteriezustand. Modern und unklar. Niemand weiß, was ein gebrauchter Nuvolt wert ist – auch der Markt nicht. |
| **Preisklasse / Teilepreise / Zielgruppe** | mittel bis hoch / hoch – Pendler in der Umweltzone, Firmenflotten, Pflege- und Lieferdienste, Familien mit Wallbox. In Oberdorne praktisch unverkäuflich. |
| **Rolle im Spiel** | Die **Abwägungsmarke**. Hoher Wertverlust, aber kürzere Standzeit (R1 Q25: 53 statt 59 Tage) und steigende Nachfrage. Und das **Messprotokoll der Batterie** ist das wichtigste Dokument des ganzen Katalogs: mit Protokoll ein Geschäft, ohne ein Ratespiel. |
| **Offener Punkt** | Der Markenname hat in der Prüfung mehrere reale Firmen getroffen, darunter eine im Ladeinfrastruktur-Geschäft. Umbenennungsvorschlag: `02a-Markenpruefung.md` Abschnitt 6.2. |

| Modell | Segment | Form | Bauzeit | Preis heute | Antriebe | km/Jahr | Wertverlust | Zuv | Seltenheit | Sammler | Rolle |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Amperis | Kompaktklasse | Schrägheck | 2016–2026 | 42.000 | Elektro | 13.000 | schnell | 3 | verbreitet | – | Brot und Butter |
| Celvan | Kleinwagen | Schrägheck | 2019–2026 | 29.000 | Elektro | 9.000 | schnell | 3 | verbreitet | – | Einsteigerauto |
| Elenta | Mittelklasse | Limousine | 2018–2026 | 58.000 | Elektro | 22.000 | schnell | 3 | verbreitet | – | Risiko |
| Neovan | SUV/Geländewagen | SUV | 2020–2026 | 66.000 | Elektro | 16.000 | schnell | 3 | verbreitet | – | Traumauto |
| **Ostral** | Kompaktklasse | Kombi | 2013–2022 | 39.000 | Elektro | 12.000 | sehr schnell | 2 | verbreitet | – | **Falle** |
| **Bevano** | Kleinwagen | Hochdachkombi | 2015–2026 | 30.000 | Elektro | 18.000 | schnell | 3 | verbreitet | – | **Geheimtipp**, Nutzfahrzeug |

---

## 5. Wie Modelle, Mängel und Preise zusammenspielen

Die Vorgabe **V8** legt die Rechenrichtung fest: rund **10 Prozent Handelsspanne** je Fahrzeug als Normalfall, Steuern und Abgaben im Modell, und **zwei getrennt sichtbare Ebenen** – Rohertrag je Verkauf und Betriebsbilanz am Abend. R1 Abschnitt 5.3 liefert dafür die Rechnung von oben nach unten:

```
Höchster Einkaufspreis = Marktwert
                       − erwartete Reparaturkosten      ← aus diesem Katalog
                       − Aufbereitung                    ← 250–600 EUR (R1 5.3)
                       − erwartete Standkosten           ← Standzeit × 25 EUR/Tag
                       − Gewährleistungsrückstellung     ← 1,5 % vom VK, min. 150 EUR
                       − Zielrohertrag                   ← 10 % (V8)
```

**Der Katalog liefert genau einen Posten dieser Kette: die erwarteten Reparaturkosten.** Und zwar nicht als Pauschale, sondern als Summe über die typischen Mängel, jeder mit seiner Wahrscheinlichkeit aus Alter und Kilometerstand. Damit wird aus einer Faustregel eine modellabhängige Zahl – und damit wird Wissen über Modelle zu Geld. Das ist der ganze Zweck des Katalogs.

Vier Rechnungen, alle mit **angenommenen** Marktwerten (K1 rechnet sie später wirklich) und den echten Katalogzahlen:

Alle vier Rechnungen sind mit den **echten Katalogwerten** nachgerechnet: `p` kommt aus der Formel in 3.1, der Kostenwert ist die Mitte der Spanne.

### 5.1 Brot und Butter: Vorlander Veldo, Baujahr 2014, 148.000 km, 63-kW-Saugmotor

| Posten | p | Betrag | Herkunft |
|---|---|---|---|
| Marktwert (Annahme) | | 8.900 € | K1 |
| Bremsscheiben Riefen × 480 € | 0,70 | − 336 € | Katalog |
| Kupplung verschlissen × 1.140 € | 0,38 | − 436 € | Katalog |
| Stoßdämpfer müde × 750 € | 0,46 | − 345 € | Katalog |
| Fensterheber defekt × 300 € | 0,46 | − 137 € | Katalog |
| *Steuerkette: entfällt* | – | *0 €* | nur 90-kW-Turbo, Baujahr 2009–2011 |
| Aufbereitung | | − 400 € | R1 5.3 |
| Standkosten 56 Tage × 25 € | | − 1.400 € | R1 3.3 |
| Gewährleistungsrückstellung | | − 150 € | R1 5.3 |
| Zielrohertrag 10 % | | − 890 € | V8 |
| **Höchster Einkaufspreis** | | **≈ 4.806 €** | |

Das ist das Normalgeschäft, und die Zeile „Steuerkette entfällt" ist der Kern: **dasselbe Modell mit dem 90-kW-Turbo von 2010 trägt 1.200 Euro mehr Erwartung** (p = 0,71 × 1.325 €) – aus 4.806 Euro möglichem Einkauf werden 3.600. Wer den Unterschied kennt, zahlt für zwei verschiedene Autos zwei verschiedene Preise. **Und der wichtigste Hebel ist die Standzeit, nicht der Aufschlag:** 28 statt 56 Tage sind 700 Euro, also fast ein ganzer zweiter Rohertrag.

### 5.2 Die Falle: Kaldra Tavo, Baujahr 2010, 165.000 km

| Posten | p | Betrag |
|---|---|---|
| Marktwert (Annahme) | | 2.400 € |
| Zylinderkopfdichtung × 1.500 € | 0,84 (gedeckelt) | − 1.260 € |
| Rost Radlauf × 860 € | 0,86 (gedeckelt) | − 740 € |
| Schaltrucken × 995 € | 0,70 | − 697 € |
| Bremsleitung korrodiert × 500 € | 0,68 | − 340 € |
| Starterbatterie × 170 € | 0,76 | − 129 € |
| **Reparaturerwartung** | | **− 3.166 € = 132 % des Marktwerts** |
| Aufbereitung (bei diesem Wert nur die billigste) | | − 250 € |
| Standkosten 56 Tage × 25 €, Rückstellung, Zielrohertrag | | − 1.790 € |
| **Höchster Einkaufspreis** | | **≈ − 2.806 €** |

**Das Ergebnis ist negativ, und das ist der Lehrsatz.** Dieses Auto ist mit normaler Standzeit und instandgesetzt **nicht handelbar** – die Reparatur kostet mehr als der Wagen wert ist. Der Spieler hat drei ehrliche Wege: in 14 Tagen verkaufen (spart 1.050 € Standkosten), nicht reparieren und mit offengelegten Mängeln an Händler oder Export geben (spart Reparatur und Rückstellung, kostet Marge), oder **nicht kaufen**. Der vierte Weg – reparieren, verschweigen, verkaufen – bringt kurzfristig Geld und erzeugt die Reklamation, die R2 Abschnitt 18 beschreibt. Zielverhältnis Entdeckung 3:1 (Recherche-Synthese 6.8).

### 5.3 Die Premium-Falle: Valtor Regenta, Baujahr 2010, 190.000 km

| Posten | p | Betrag |
|---|---|---|
| Marktwert (Annahme) | | 11.500 € |
| Luftfederung poltert × 4.000 € | 0,84 | − 3.360 € |
| Automatik ruckelt × 4.500 € | 0,70 | − 3.150 € |
| Sensorfehler × 1.010 € | 0,86 | − 869 € |
| Ölverlust × 1.750 € | 0,59 | − 1.033 € |
| Sitzwange durchgesessen × 1.150 € | 0,74 | − 851 € |
| **Reparaturerwartung** | | **− 9.263 € = 81 % des Marktwerts** |

Dazu 90 Tage Standzeit (2.250 €), weil es in Walbek keinen Käufer gibt. **Das ist die teuerste Lektion des Spiels** – und sie ist fair: die drei großen Posten sind vorher prüfbar (Probefahrt über schlechte Straße, Probefahrt mit Lastwechsel, Vollcheck). Wer 120 Euro für den Vollcheck ausgibt, spart 7.000.

### 5.4 Der Werterhalt: Nirako Yurano, Baujahr 2016, 120.000 km

| Posten | Betrag |
|---|---|
| Marktwert (Annahme) | 17.800 € |
| Reparaturerwartung (fünf Mängel, höchstes p = 0,54 bei den Bremsscheiben) | − 1.152 € |
| Aufbereitung | − 400 € |
| Standkosten **35** Tage × 25 € | − 875 € |
| Gewährleistungsrückstellung 1,5 % | − 267 € |
| Zielrohertrag 10 % | − 1.780 € |
| **Höchster Einkaufspreis** | **≈ 13.326 €** |

Hier liegt das Problem im **Einkauf**, nicht im Verkauf: private Verkäufer dieses Modells kennen den Wert, der Abschlag von 15–25 Prozent unter Marktwert (R1 5.3) ist nicht zu holen. Die Marke verdient über den **Umschlag**: 35 Tage statt 56 sind 525 Euro gespart, und der Platz ist dreimal im Quartal frei statt zweimal.

### 5.5 Was daraus für die Oberfläche folgt

| Anzeige | Inhalt | Begründung |
|---|---|---|
| **Erwartete Reparatur** | Spanne mit Wahrscheinlichkeit, je Mangel, ab der Prüfstufe, die ihn aufdeckt | Macht den Katalog nutzbar statt nur vorhanden |
| **Mangel noch nicht geprüft** | Grau mit Hinweis „Vollcheck 120 € deckt 3 von 5 typischen Mängeln dieses Modells auf" | R9 M10: sofortige, genaue Rückmeldung ist die Bedingung dafür, dass Übung zu Können führt |
| **HU-Risiko** | Aus Rost-, Bremsen- und Beleuchtungsmängeln abgeleitet | R2 Abschnitt 6: rund jedes fünfte Fahrzeug fällt mit erheblichen Mängeln durch; eine fehlende HU ist ein Risiko, keine Formalie |
| **Standzeitprognose je Modell und Region** | Aus `beliebtheit.regionen` und der Antriebstendenz des Kanons | Die Standzeit ist der wichtigste Hebel (V8, Erläuterung Regel 1) |
| **Zwei Zahlen, immer** | Rohertrag beim Verkauf, Betriebsbilanz am Abend | V8, Regel 3 |

---

## 6. Welche Modelle welche Spielerfahrung erzeugen

Die acht Rollen sind kein Etikett, sondern eine Zusage: jedes Modell soll **eine bestimmte Erfahrung** verlässlich erzeugen. Die Prüfung erzwingt mindestens drei Modelle in den drei Rollen, auf die es dabei besonders ankommt.

| Rolle | Anzahl | Was der Spieler erlebt | Was er daran lernt |
|---|---|---|---|
| **Einsteigerauto** | 6 | Billig, einfach, verzeiht Fehler | Die Kernschleife: kaufen, aufbereiten, inserieren, verkaufen, abrechnen |
| **Brot und Butter** | 14 | Schnell verkauft, kleine Marge, kaum Überraschungen | Dass Umschlag wichtiger ist als Aufschlag |
| **Falle** | 9 | Sieht günstig aus, hat teure typische Mängel | Prüfen, rechnen, ablehnen |
| **Geheimtipp** | 10 | Im Markt unterschätzt, guter Ertrag für den, der es weiß | Dass Wissen Geld ist – der Kern der Enzyklopädie |
| **Traumauto** | 13 | Teuer, schön, lange Standzeit | Kapitalbindung und Liquidität |
| **Nutzfahrzeug** | 7 | Eigene Kundengruppe, eigene Kilometerlogik | Dass 300.000 km nicht immer ein Mangel sind |
| **Sammlerstück** | 10 | Füllt Sammelachsen; ausstellen oder verkaufen ist eine echte Abwägung | Dass Vollständigkeit etwas kostet |
| **Risiko** | 14 | Hoher Ertrag möglich, hoher Verlust möglich | Dass die Prüfstufe die Entscheidung ist |

### 6.1 Die neun Fallen – und warum sie fair sind

Eine Falle, die man nicht erkennen kann, ist Glücksspiel. Jede Falle in diesem Katalog hat deshalb **einen vorher prüfbaren Hinweis** und eine Prüfstufe, die ihn aufdeckt.

| Modell | Sieht aus wie | Hat wirklich | Prüfbarer Hinweis | Stufe |
|---|---|---|---|---|
| **Kaldra Tavo** | 1.900-€-Kleinwagen mit frischer HU | Zylinderkopfdichtung 1.100–1.900 € | Weiß-grauer Dampf nach dem Kaltstart | Technikprüfung |
| **Kaldra Flinka** | 700-€-Auto, das noch fährt | Durchgerosteter Unterboden, HU-Durchfall | Rost an Bremsleitungen und Schwellern | Technikprüfung |
| **Kaldra Nosko** | Modernes E-Auto für 7.900 € | Batterie mit gefallener Kapazität, 4.200–6.400 € | Reichweitenanzeige, Ladehistorie, Kapazitätsmessung | Vollcheck |
| **Vorlander Welmar** | Mittelklasse-Diesel für 4.900 € | Turbolader und Automatik, zusammen bis 6.500 € | Taxispuren an Griffen und Sitzwangen, Schaltqualität | Probefahrt |
| **Mirell Velmara** | Komfortlimousine für 6.800 € | Luftfederung 1.800–3.400 € | Poltern auf schlechter Straße, Niveau nach Standzeit | Probefahrt |
| **Mirell Serafel** | Cabrio im November, billig | Verdeckhydraulik 1.200–2.600 €, nasser Fußraum | Wasser in der Reserveradmulde, Geruch | Sichtprüfung |
| **Valtor Regenta** | Oberklasse für 11.500 € | 7.400 € Reparaturerwartung (siehe 5.3) | drei Mängel, alle vorher prüfbar | Probefahrt + Vollcheck |
| **Torrek Duvent** | Traumauto mit Rohertrag | 68.000 € Kapitalbindung, 90–140 Tage Standzeit | Marktbericht: zwei bis drei Käufer im Jahr | Marktbericht |
| **Nuvolt Ostral** | E-Kombi für 5.400 € | Erste Batteriebauart, 6.400–9.200 € | Baujahr! Ab 2017 ist es ein anderes Auto | Enzyklopädie |

Der **Ostral** ist der wichtigste von allen, weil er etwas lehrt, was kein Vorbild lehrt: **Generationen unterscheiden statt Modelle**. 2013–2016 ist die Batterie ohne Flüssigkeitskühlung die Falle; ab 2017 ist derselbe Modellname ein brauchbares Auto. Dasselbe Muster liegt beim **Veldo** (Steuerkette nur 2009–2011), beim **Tomaki** (Batteriegeneration nur 2003–2009) und beim **Trutz** (Hohlraumschutz erst ab 1978). Die Enzyklopädie zeigt es nach dem ersten eigenen Fall.

### 6.2 Die zehn Geheimtipps – unterschätzt, nicht versteckt

Ein Geheimtipp ist kein Zufallsfund. Er ist ein Modell, dessen **Marktpreis niedriger ist als sein Wert für eine bestimmte Kundengruppe** – und der Spieler kann diese Lücke erkennen.

| Modell | Warum unterschätzt | Wer zahlt mehr |
|---|---|---|
| Vorlander Dalmen | Hässlicher Neunziger-Kombi, Zuverlässigkeit 5, Anhängelast | Vereine, Pferdeleute, Marktbeschicker in Oberdorne |
| Vorlander Hespen | Youngtimer, den noch niemand sammelt | Klassikerkreis Oberdorne; später der Markt selbst |
| Berghauer Felsgang | In der Umweltzone unverkäuflich, im Umland im Winter fast zum Neupreis | Handwerk und Landwirtschaft Oberdorne |
| Berghauer Grobach | In der Börse falsch einsortiert („Kleintransporter") | Förster, Jäger, Vereine – nur die Allradversion |
| Mirell Celvora | Der einzige Mirell mit Werterhalt, weil als Hybrid gekauft | Rentnerpaare und Flotten in Grauthal-Mitte |
| Nirako Tomaki | Der Markt rechnet mit einem Batterietausch, der bei Generation 2 fast nie fällig wird | Pendler, Fahrschulen |
| Nirako Ryomi | Rostet, geht aber nie kaputt | Exporthändler (sofort, bar) oder Liebhaber (in sechs Wochen, mehr) |
| Valtor Rondale | Steilster Wertverlust des Katalogs, aber kürzeste Standzeit im Premiumbereich | Familien und Flotten in Grauthal-Mitte und Seegrund |
| Torrek Zendar | Neunziger-Sportwagen am Anfang des Wertanstiegs | Enthusiasten; vollständige Historie verdoppelt den Preis |
| Nuvolt Bevano | Unscheinbarer E-Hochdachkombi | Pflege- und Lieferdienste in der Umweltzone, drei Stück auf einmal |

### 6.3 Die zehn Sammlerstücke – und die ehrliche Warnung

| Modell | Status | Besonderheit |
|---|---|---|
| Torrek Falkar (1956–1968) | Kultmodell | Teuerstes Fahrzeug des Katalogs, Gutachten Pflicht; einer von zwei Wegen, die 1950er zu füllen |
| Berghauer Trutz (1958–1984) | Kultmodell | 26 Jahre fast unverändert; drei Sammelachsen auf einmal |
| Valtor Legat (1968–1979) | Oldtimer | Die U-Kurve in einem Fahrzeug: 120.000 € neu, 4.000 € als Gebrauchtwagen, heute wieder hoch |
| Berghauer Lastwang (1974–1992) | Oldtimer | Der einzige Siebziger-Nutzfahrzeugeintrag; als Hoffahrzeug oder als Ware |
| Torrek Grevin (1974–1989) | Oldtimer | Oldtimer und Cabrio zugleich – Saisonkurve verdoppelt den Unterschied |
| Valtor Orventa (1986–1997) | Kultmodell | Coupé und Cabrio in einem Modell, zwei Sammelfelder |
| Nirako Shirano (1989–1999) | Kultmodell | Das Lehrstück über Sammlerwert: vor 30 Jahren wollte es niemand |
| Mirell Castrade (1984–1995) | Youngtimer | Teilepreise wie neu, Marktwert wie Schrott: wann Reparieren falsch ist |
| Mirell Solvarde (1994–2004) | Youngtimer | Elegantes Coupé, von dem fast alle verschrottet wurden |
| Vorlander Hespen (1984–1996) | Youngtimer | Der Geheimtipp, der im Spielverlauf zum Sammlerstück wird |

**Die Warnung steht in den Daten, nicht nur im Text:** R1 Abschnitt 1.4 belegt, dass der Oldtimer-Index nominal um 1,85 Prozent gestiegen ist – während einzelne Youngtimer in einem Jahr **21,3 Prozent** und in fünf Jahren **bis 52 Prozent** verloren haben. Klassiker sind im Spiel deshalb **keine sichere Geldanlage**. Sie sind ein Kapitalposten mit Streuung, und der Wertverlauf hängt am Zustand, nicht am Alter. Wer das nicht einbaut, baut eine passive Geldquelle – und die ist durch die Leitplanken verboten.

---

## 7. Die Enzyklopädie: Sammeln, das nützt

R9 nennt die Enzyklopädie, die sich durch Arbeit füllt, auf **Rang 11 der Top 25** und als „den saubersten Ersatz für Zufallsreize im ganzen Katalog" (M14). Dieses Kapitel liefert ihren Inhalt.

### 7.1 Wie ein Eintrag entsteht

| Stufe | Auslöser | Was sichtbar wird |
|---|---|---|
| **0 – unbekannt** | – | Nur Marke, Segment, Silhouette. Kein Name, keine Mängel. |
| **1 – gesehen** | Ereignis `modell_erstmals_gehandelt` | Name, Bauzeitraum, Segment, Karosserieformen, Antriebe, Neupreis damals und heute, Charaktersatz. |
| **2 – gearbeitet** | je Mangel, der selbst gefunden oder behoben wurde (`mangel_entdeckt`, `mangel_behoben`) | Dieser eine typische Mangel mit Wahrscheinlichkeit, Kostenspanne und Prüfstufe. |
| **3 – vollständig** | Ereignis `modellwissen_vervollstaendigt` (alle 5 Mängel gesehen) | Problemjahrgänge, Generationsunterschiede, gesuchte Ausstattung, Standzeit- und Nachfragekurve je Region. |

**Der Nutzen ist der Punkt, nicht die Vollständigkeit.** Auf Stufe 3 zeigt der Einkaufsbildschirm beim nächsten Exemplar desselben Modells die erwarteten Reparaturkosten direkt in der Kalkulation an – aus Abschnitt 5.1 wird eine Zahl, die dasteht, statt einer, die man schätzt. Wer das Modell nicht kennt, schätzt weiter. Das ist Meisterschaft, die man nachrechnen kann (R9 M07, Rang 1).

### 7.2 Was die Enzyklopädie **nicht** tut

| Nicht | Begründung |
|---|---|
| Keine globale Vollständigkeitsprozentzahl | R3 Abschnitt 4.5 und R9 M18: eine Gesamtzahl kippt ein entspanntes Spiel in Pflichtgefühl. Vollständigkeit wird **nur je Set** angezeigt. |
| Keine Spielstärke als Belohnung | R3 Abschnitt 8.4: Belohnungen untergraben innere Motivation (d = −0,28 bis −0,40). Erlaubt sind Titel, Dekoration und Komfort, der **keine neue Information** liefert. |
| Kein Text, der nicht aus Arbeit entsteht | Ein Nachschlagewerk, das von Anfang an vollständig ist, ist eine Hausaufgabe, kein Sammelspiel (R9 M14, Spalte Risiken). |
| Keine Zahlen ohne Herkunft | Jeder Eintrag nennt, aus welchem eigenen Geschäft er stammt – das verbindet Wissen mit Erinnerung (R9 M25). |

---

## 8. Die Sammlung: neun Achsen, jede mit eigenem Reiz

R9 warnt ausdrücklich: **Sammelleitern können so steil fallen wie Zählleitern** (gemessen: 83,9 → 1,7 Prozent bei einem Vergleichsspiel, W2). Die Antwort ist nicht „keine Sammlung", sondern **viele kleine Sets von 6 bis 12 Feldern** statt einer großen Leiter. Sechs Achsen stehen schon im Kanon, drei kommen aus diesem Kapitel (`daten/kanon_vorschlaege/w2_fahrzeugkatalog.json`).

| Achse | Felder | Herkunft | Aufwand | Reiz | Risiko und Gegenmaßnahme |
|---|---|---|---|---|---|
| **Markensammlung** | 8 | neu (W2) | **niedrig** – alle acht Marken sind im Normalgeschäft erreichbar, Valtor und Torrek brauchen Kapital | Die erste Vollständigkeit, erreichbar vor Spielstunde 15. Der Einstieg ins Sammeln überhaupt. | Kaum. Wenn das Set zu früh fertig ist, wirkt es belanglos ⇒ Abschluss gibt einen Eintrag in der Chronik, keinen Pokal |
| **Segmentsammlung** | 10 | neu (W2) | **mittel** – Oberklasse (3 Modelle) und Sportwagen (5) kauft niemand freiwillig in den ersten Stunden | Zwingt zum Ausprobieren. Wer alle zehn Segmente gehandelt hat, hat die Preislogik des ganzen Spiels einmal angefasst. | Kleinstwagen hat nur 2 Modelle ⇒ beide müssen häufig im Angebot sein |
| **Karosserieformen** | 10 | Kanon | **mittel** – Geländewagen (3), Kastenwagen (3) und Hochdachkombi (3) sind dünn besetzt | Optisch sofort verständlich; die Sammlung sieht man auf dem Hof | Pritsche und Geländewagen hängen stark an Berghauer ⇒ Nachfrage in Oberdorne muss sie regelmäßig liefern |
| **Antriebsarten** | 7 | Kanon | **mittel bis hoch** – Autogas gibt es nur bei 4 Modellen, Plug-in bei 5 | Lehrt die Antriebswende am eigenen Hof. Der Autogas-Eintrag ist eine kleine Jagd. | Autogas ist die Engstelle ⇒ Nachrüstanlagen müssen bei Privatangeboten regelmäßig vorkommen |
| **Baujahrzehnte** | 8 | Kanon | **hoch** – die 1950er sind nur über zwei Modelle erreichbar (Trutz, Falkar), beide sehr selten und teuer | Die Achse mit dem längsten Atem und dem größten Stolz. Sie trägt bis ins Endgame. | **Die eigentliche Gefahr.** Ein Feld, das Jahre braucht, ist eine Leiter mit 1,7 Prozent Abschluss ⇒ beide 1950er-Modelle gehören auf die **Fundliste** mit deterministischen Hinweisen, nicht in den Zufall |
| **Kultmodelle** | 4 | neu (W2) | **sehr hoch** – vier sehr seltene, teure Fahrzeuge | Der Endgame-Anreiz für Sammlerspieler. | Bewusst klein gehalten: 4 Felder, nicht 12. Erweiterungen bekommen **eigene Sets** (R3 Gefahr 7) |
| **Besonderheiten** | 9 | Kanon | **mittel** – Erstbesitz, lückenlose Historie, Werksfarbe, vollständiges Scheckheft | Belohnt genaues Hinsehen statt Kaufkraft. Die beste Achse für Spieler ohne Kapital. | Hängt an der Historienmechanik (K9) ⇒ ohne sie leere Felder |
| **Berufsfahrzeuge** | 8 | Kanon | **niedrig bis mittel** – 7 Nutzfahrzeuge im Katalog, dazu der elektrische Bevano | Erreichbar nebenbei, weil Nutzfahrzeuge ohnehin Geld bringen | Kaum |
| **Fundliste** | 12 | Kanon | **hoch** – benannte Einzelfahrzeuge über Hinweise, nicht über Würfel | Die Achse, die R9 M16 ausdrücklich als Ersatz für Zufalls-Scheunenfunde nennt: „der Wagen des verstorbenen Vaters", „der Hochwasser-Posten" | **Glücksspielnähe, wenn der Fund zufällig ist.** Jeder Eintrag braucht einen deterministischen Hinweis: Historienlücke, Inseratstext, Ortsgerücht |

**Zwei Regeln, die über allen Achsen stehen:**

1. **Alle Felder sind von Anfang an sichtbar und benannt** (R9 M12). Der Spieler weiß, was fehlt. Eine Sammlung mit bekannten Leerstellen bedient das Kontrollbedürfnis besser als eine Zufallsziehung (R8 E.3) – und sie ist der Grund, warum dieses Spiel keine Zufallskisten braucht.
2. **Ausstellen statt verkaufen ist eine echte Abwägung** (R9 M13). Ein ausgestelltes Sammlerfahrzeug ist aus dem Handel und bindet Kapital; das Ereignis `kultmodell_ausgestellt` führt den Betrag mit. Ausstellplätze sind begrenzt und rückholbar, damit ein Einsteiger sich nicht selbst ruiniert.

---

## 9. Erweiterbarkeit und Mod-Fähigkeit

### 9.1 Wie ein Modell später dazukommt

Ein neues Modell ist **ein Objekt in `modelle`** und sonst nichts. Es braucht keinen Code, keine neue Liste und keine Regeländerung. Die Prüfung sagt sofort, ob es passt:

```
cd /home/user/MMO/Autohaus
python3 tools/validate_fahrzeuge.py            # 0 Fehler = das Modell ist anschlussfähig
python3 -m unittest tools.test_validate_fahrzeuge
```

Was dabei zu beachten ist:

| Regel | Grund |
|---|---|
| Segment muss in der Segmentliste der Marke stehen | Sonst widerspricht das Modell dem Markencharakter im Kanon |
| ID beginnt mit der Marken-ID und wird **nie** wiederverwendet | `kanon.json`, `id_konventionen.stabilitaet`: alte Spielstände und alte Erfolgsnachweise bleiben gültig |
| Maximal 10 Modelle je Marke | Mehr ist keine Palette, sondern eine Liste. Eine neunte Marke ist eine Kanon-Entscheidung, keine Katalog-Entscheidung |
| Neuer Modellname → Zeile in `02a-Markenpruefung.md` | Die Prüfung warnt, wenn der Name dort fehlt |
| Neue Regelwirkung → neue Regelversion | CLAUDE.md Regel 3; alte Prüfvektoren bleiben gültig |
| Erweiterungen bekommen **eigene Erfolgs- und Sammelsets** | R3 Gefahr 7: DLC-Erfolge im Hauptset drücken die Quoten der ganzen Liste |

### 9.2 Mod-Fähigkeit

`KONZEPT.md` Abschnitt 11 nennt die Mod-Möglichkeit als späteres Ziel, R9 M60 (Rang 25) nennt offene Datendateien als Merkmal, das die beiden Hauptvorbilder nicht haben. Der Katalog ist dafür schon jetzt vorbereitet:

| Eigenschaft | Stand |
|---|---|
| Reines JSON, UTF-8, LF, keine Binärformate | **fertig** |
| Jedes Feld dokumentiert – in der Datei selbst, unter `felder` | **fertig** |
| Prüfer mit klaren Fehlermeldungen, als eigenes Werkzeug aufrufbar | **fertig** (`validate_fahrzeuge.py`, Exit-Code 0 oder 1) |
| Keine Modell-ID im Programmcode – alles läuft über Kanon-IDs | **fertig** |
| Mehrere Katalogdateien zusammenführen (`fahrzeuge/*.json` statt einer Datei) | **offen**, Vorschlag: dasselbe Verfahren wie `kanon_vorschlaege/` |
| Modellbilder und 3D-Teile je Modell | **offen**, hängt an der Optik (M4) |
| Lokalisierung der Modelltexte (`charakter`, `besonderheiten`) | **offen** – siehe Abschnitt 12, offener Punkt 3 |

**Was ein Mod nicht darf:** Marken, Segmente, Bauteile oder Prüfstufen erfinden. Diese Listen sind der Kanon, und der Prüfer lehnt unbekannte IDs ab. Ein Mod, der eine neunte Marke will, liefert eine Kanon-Ergänzung mit – genau wie ein Kapitel.

---

## 10. Welche Fragen dieser Katalog den anderen Kapiteln stellt

| Schnittstelle | Frage | Antwort kommt von |
|---|---|---|
| `marktwert(fahrzeug, tag)` | Was ist dieses Exemplar heute wert? | K1, `preismodell.json` |
| `standzeit_prognose(modell, region, monat)` | Wie lange steht es? | K1 und K6, mit `beliebtheit.regionen` aus diesem Katalog |
| `reparaturkosten(mangel, qualitaetsstufe)` | Was kostet die Behebung in Notlösung, Standard, Neuteil? | K6; der Katalog liefert die Spanne für „Standard" |
| `pruefergebnis(fahrzeug, stufe)` | Welche Mängel deckt diese Prüfstufe auf? | K9; der Katalog liefert `pruefbar_ab_stufe` je Mangel |
| `nachfrage(modell, kundentyp)` | Wer will das? | K2; der Katalog liefert `beliebtheit.kundentypen` |
| `enzyklopaedie_stufe(modell)` | Wie viel weiß der Spieler? | K3/K8, aus den Ereignissen in `w2_fahrzeugkatalog.json` |

---

## 11. Abgrenzung zu realen Marken

**Alles in diesem Katalog ist erfunden.** Es gibt im Spiel keine realen Marken, keine realen Modellnamen, keine realen Logos, Schriftzüge oder Kühlergrill-Formen. Grundlage ist Vorgabe **V4**: erfundene Marken statt Lizenzen, angelehnt an reale Vorbilder, aber eigenständig.

**Was „angelehnt" heißt und was nicht:**

| Erlaubt | Nicht erlaubt |
|---|---|
| Eine Marke, die sich wie eine Volumenmarke verhält: unauffällig, robust, Teile überall | Ein Name, der mit einer realen Marke verwechselbar ist |
| Ein Geländewagen, der 26 Jahre fast unverändert gebaut wird und am Rahmen rostet | Eine Karosserielinie oder Grill-Silhouette, die ein reales Fahrzeug zitiert |
| Marktmuster: Diesel schwer in der Umweltzone, Cabrio teurer im Mai, BEV mit steilem Erstverlust | Ein reales Typenschild, ein reales Emblem, eine reale Modellbezeichnung |
| Reale **Marktzahlen** als Kalibrierung (Standkosten, Standzeit, Restwerte) | Die Behauptung, eine erfundene Marke sei eine bestimmte reale Marke |

**Was geprüft wurde:** Jeder der 72 Namen (8 Marken, 64 Modelle) ist am 2026-11-27 einmal über eine Websuche geprüft worden; das Protokoll mit Suchbegriff, Ergebnis, Risiko und Entscheidung steht in `docs/kapitel/02a-Markenpruefung.md`. **Elf Namen sind wegen eines Treffers ausgetauscht worden** – darunter „Pulsan" (zu nah an Nissan Pulsar), „Saleon" (zu nah an Saleen) und „Marnet" (es gibt ein reales Autohaus Marnet).

**Was offen ist:** Zwei **Markennamen** aus dem Kanon haben einen Treffer ergeben – **Valtor** als reale, aktive Automarke (Argentinien) und **Nuvolt** als Name mehrerer realer Firmen, darunter eine im Ladeinfrastruktur-Geschäft. Beide Markennamen stehen im Kanon und dürfen nach `00-Kanon.md` Abschnitt 14 nicht still geändert werden. Es liegen geprüfte Umbenennungsvorschläge vor (**Valdorn**, **Nuvaris**); die Entscheidung gehört dem Projektinhaber. Bis dahin benutzt der Katalog die Kanon-IDs weiter.

**Was diese Prüfung nicht ist:** keine Registerabfrage bei DPMA, EUIPO oder WIPO, keine Bildzeichenprüfung, kein Rechtsrat. Vor der Veröffentlichung ist eine echte Markenrecherche nötig (`KONZEPT.md` Abschnitt 13; Liste der Schritte in `02a-Markenpruefung.md` Abschnitt 7).

---

## 12. Offene Punkte und Risiken

| Nr | Punkt | Stand | Vorschlag |
|---|---|---|---|
| 1 | **Markennamen Valtor und Nuvolt** | Treffer in der Prüfung, Entscheidung offen | Umbenennen in Valdorn und Nuvaris; Aufwand sind drei Dateien |
| 2 | **Hochvolt-Batteriemangel fehlt im Kanon** | `kanon.bauteile` ist auf 9 Einträge festgelegt, `elektrik` kennt nur `batterie_schwach` (Starterbatterie) | `batterie_kapazitaet_gefallen` bei `bauteile[elektrik].typische_maengel` ergänzen. Bis dahin steht der Mangel als `zusatz_maengel` in `fahrzeuge.json` und wird vom Prüfer genauso streng behandelt |
| 3 | **Modelltexte sind nur deutsch** | `charakter` und `besonderheiten` haben kein `_en` | Entweder Sprachpaare im Katalog oder – besser – Lokalisierungsschlüssel (`fahrzeug.vorlander_veldo.charakter`) und die Texte in die Sprachdateien. Betrifft 64 Charaktersätze und 154 Besonderheiten; die Entscheidung gehört zu K7 |
| 4 | **Alle Zahlen sind Platzhalter, der Deflator ist erfunden** | Preise, Wahrscheinlichkeiten, Kosten, Beliebtheit; die Deflatorreihe ist keine Quelle | Kalibrieren gegen die belegten Zielgrößen: 56 Tage Standzeit, 25 €/Tag, 1,0–1,4 % Umsatzrendite (R1 5.8). Das geht erst, wenn K1 und der Bot-Test stehen |
| 5 | **74 von 320 Mängeln hängen an der Elektrik** | Nicht geplant, aber plausibel | K9 muss den Preis des Vollchecks daran messen; sonst ist eine Prüfstufe zu stark |
| 6 | **Kleinstwagen hat nur 2 Modelle** | Segmentuntergrenze knapp erfüllt | Entweder ein dritter Kaldra oder Kleinstwagen als Teil des Kleinwagensegments führen – zweiteres wäre eine Kanon-Änderung |
| 7 | **Beliebtheit ist eine Zahl, kein Verhalten** | 0–5 je Kundentyp | K2 muss daraus Nachfrage machen. Solange das fehlt, ist die Zahl eine Absichtserklärung |
| 8 | **Fremde Dateien blockieren die Kanon-Prüfung** | `kanon_vorschlaege/u1_bedienkonzept.json` benutzt den Schlüssel `kennung`, den `kanon_lib` nicht erlaubt; `k9_einkauf_inspektion.json` verweist auf ein Ereignis, das es nicht gibt | Beides gehört den jeweiligen Kapiteln. `validate_fahrzeuge.py` fällt deshalb auf `kanon.json` allein zurück **und meldet das als Warnung** – es prüft weiter, aber es verschweigt den Grund nicht |

---

## 13. Was wirklich geprüft wurde (Protokoll, 2026-11-27)

Nicht behauptet, sondern ausgeführt:

```
$ python3 tools/validate_fahrzeuge.py --kurz      $ python3 -m unittest tools.test_validate_fahrzeuge
Ergebnis: 0 Fehler, 1 Warnungen, 9 Hinweise.      Ran 109 tests in 0.206s
IN ORDNUNG: keine Fehler gefunden.                OK
```

| Lauf | Ergebnis |
|---|---|
| `tools/validate_fahrzeuge.py` | **0 Fehler**, 1 Warnung, 9 Hinweise, Exit-Code 0 |
| Die Warnung und die 9 Hinweise | Warnung: die Vorschlagsdateien anderer Kapitel ließen sich nicht zusammenführen (offener Punkt 8); mit einer Kopie ohne die fremde Datei sind es **0 Fehler, 0 Warnungen**. Hinweise: 8-mal „diese Reparatur frisst die Marge" (7-mal Hochvoltbatterie) plus die Summenzeile |
| `tools/test_validate_fahrzeuge.py` | **109 Tests, alle grün.** Darin prüfen 78 Zusicherungen und 5 Ausnahmefälle einen absichtlich eingebauten Fehler |
| `tools/validate_daten.py` (gemeinsamer Prüfer) | **0 Fehler und 0 Warnungen** zu `fahrzeuge.json` und `kanon_vorschlaege/w2_fahrzeugkatalog.json`. Die Hinweise zu diesen beiden Dateien sind Folgefehler der fremden Datei aus Punkt 8 und verschwinden in der Kopie ohne sie |
| `tools/kanon_check.py` | In einer vollständigen Kopie ohne die fremde Datei bleibt **genau ein Fehler, und er gehört K9** (`beste_hinweisquote` verweist auf ein Ereignis, das es nicht gibt). Die 4 Ereignisse, 7 Statistiken und 3 Album-Achsen aus `w2_fahrzeugkatalog.json` werden fehlerfrei eingelesen und von `pruefe_kanon` nicht beanstandet |
| `python3 -m unittest discover -s tools -t tools` | In derselben Kopie: 376 Tests, **6 Befunde – alle in `test_kanon` und `test_validate_daten`**, verursacht von K9 und K1 (`preismodell.json`: Triggerform `kosinus`). Kein Befund in W2 |

**Was die Tests abdecken** (109 Tests in 13 Gruppen): Grundlage (ein Katalog, der fehlerfrei durchläuft – ohne diese Zusicherung sagt kein Fehlertest etwas aus), IDs, Kanon-Verweise, Pflichtfelder (jedes einzeln vermisst), Antriebe, Bauzeitraum und Generationen, Preise und Kosten, Mängel, Verteilung über Marken, Segmente, Jahrzehnte und Rollen, Namensprüfung, Dateilesen (fehlende Datei, kaputtes JSON, kein UTF-8, CRLF, Liste statt Objekt) und die echte Katalogdatei.

**Was die Tests nicht abdecken:** ob die Zahlen *gut* sind. Dass ein Mirell Velmara 1.800 bis 3.400 Euro Luftfederung hat, ist eine Designentscheidung, kein prüfbarer Fakt. Das entscheidet erst der Bot-Test gegen die Zielgrößen aus R1 Abschnitt 5.8 – und danach der Spieler.

---

## 14. Nachtrag AP115 (2026-12-03): vom Kleinwagen bis zum Hypercar

**Anlass:** Inhaberwunsch V30: „aber auch die auto vielfalt vein kleinwagen bis hypercar, es sollen bis zu 300 verschiedene autos im spiel sein vorerst“. AP115 schafft den Rahmen (Segmente, Marken, Regeln, Optik) und einen Startsatz von 16 Modellen; das Auffüllen bis 300 folgt in AP116–AP118. **Vorschlag (Claude, autorisiert)**, alles änderbar.

### 14.1 Fünf neue Segmente, zwei neue Marken

Kanon-Ergänzung in `daten/kanon_vorschlaege/w14_fahrzeugvielfalt.json`; `kanon.json` bleibt unverändert. Preisanker mit Quelle je Segment (ADAC-Autokatalog und weitere, abgerufen 2026-12-03):

| Segment | Anker | Wertverlust | Wer baut es |
|---|---|---|---|
| Supersportwagen (`supersportler`) | 300.000 € | langsam | Morvanti, dazu Torrek (`marken_zusatz`) |
| Hypercar (`hypercar`) | 2.800.000 € | sehr langsam | nur Morvanti |
| Luxuslimousine (`luxuslimousine`) | 300.000 € | schnell | Halvaren, dazu Valtor |
| Pick-up (`pickup`) | 50.000 € | langsam | Berghauer, Nirako |
| Großraum-Van (`grossraumvan`) | 60.000 € | mittel | Vorlander, Mirell |

- **Morvanti:** kleine Sportwagenmanufaktur aus dem Süden, laut, schnell, eigenwillig; Teile sehr teuer, Zuverlässigkeit mittel, Wertverlust langsam.
- **Halvaren:** altes Haus, das nur große Limousinen baut; sehr zuverlässig, aber schneller Wertverlust und sehr teure Teile.
- **Oldtimer** ist bewusst kein Segment: Alter ist schon eine eigene Achse (Kanon `altersklassen`, Sammlerstatus).
- Namensprüfung: `02a-Markenpruefung.md` Abschnitt 9 (Marken) und 9.1 (16 Modellnamen, 8 verworfen).

### 14.2 Hinter einem Schalter, damit alte Spiele gleich bleiben

Alles Neue wirkt nur mit dem Schalter `fahrzeugvielfalt` im Spielmodus (Python `spiel_ref.SPIELMODUS`, Godot `KernSpiel.SPIELMODUS`). Der Stand davor heißt `SPIELMODUS_V25`. Ohne Schalter sieht der Regelkern 10 Segmente und 8 Marken in alter Reihenfolge; alte Replays, Golden-Dateien und Spielstände bleiben byte-gleich (geprüft, siehe 14.6). Mit Schalter:

- **Angebote:** Segmentmix aus `preismodell.json` `fahrzeugvielfalt.segmentgewicht`; die alten zehn Gewichte bleiben, neu kommen Pick-up 0,8 %, Großraum-Van 2,2 %, Luxuslimousine 0,4 %, Supersportwagen 0,25 %, Hypercar 0,05 % (relativ zur Summe). Die Marke wird innerhalb des Segments gleich verteilt gewählt; weil Morvanti und Halvaren **nur** in neuen Segmenten bauen, bleibt die Markenverteilung der alten Segmente gleich.
- **Verkäuflichkeit:** Die Preisklassen-Kurve geht über 120.000 € hinaus weiter nach unten (300.000 € → 0,2; 1 Mio. € → 0,08; 3 Mio. € → 0,03). Ein Hypercar ist viel wert, findet aber selten einen Käufer.
- **Regionen:** Nachfrage je Region in `welt.json` (Seegrund mag Supersportler und Hypercars, Walbek und Oberdorne Pick-ups und Vans).

### 14.3 Der Startsatz: 16 Modelle

| Name | Marke | Segment | Bauzeit | Neupreis heute | Rollen |
|---|---|---|---|---|---|
| Sabrena | Morvanti | Supersportwagen | 1971–1980 | 280.000 € | Sammlerstück, Traumauto (Oldtimer) |
| Fervida | Morvanti | Supersportwagen | 1989–1998 | 290.000 € | Sammlerstück, Risiko (Youngtimer) |
| Serravento | Morvanti | Supersportwagen | 2003–2012 | 300.000 € | Falle, Traumauto |
| Brivenza | Morvanti | Supersportwagen | 2014–2023 | 320.000 € | Traumauto, Risiko |
| Ardore | Morvanti | Hypercar | 2013–2016 | 2.400.000 € | Sammlerstück, Traumauto (Kultmodell) |
| Nerovolo | Morvanti | Hypercar | 2024–2026 | 3.200.000 € | Traumauto, Risiko |
| Aldmoor | Halvaren | Luxuslimousine | 1962–1976 | 260.000 € | Sammlerstück (Oldtimer) |
| Kestrane | Halvaren | Luxuslimousine | 1977–1990 | 270.000 € | Risiko, Sammlerstück (Youngtimer) |
| Hollinsby | Halvaren | Luxuslimousine | 1991–2002 | 280.000 € | Falle |
| Marbrook | Halvaren | Luxuslimousine | 2003–2013 | 300.000 € | Geheimtipp |
| Corlhaven | Halvaren | Luxuslimousine | 2012–2022 | 320.000 € | Falle, Traumauto |
| Brennick | Halvaren | Luxuslimousine (elektrisch) | 2021–2026 | 360.000 € | Traumauto, Risiko |
| Schurf | Berghauer | Pick-up | 1998–2026 | 48.000 € | Nutzfahrzeug, Geheimtipp |
| Iwakaze | Nirako | Pick-up | 2006–2026 | 46.000 € | Nutzfahrzeug, Brot und Butter |
| Tessmar | Vorlander | Großraum-Van | 2004–2024 | 58.000 € | Brot und Butter |
| Pavonne | Mirell | Großraum-Van | 1996–2014 | 56.000 € | Risiko, Falle |

Jedes Modell hat 3 bis 6 typische Mängel aus den Kanon-Bauteilen, Unterhaltskosten, Regionen und einen Charaktersatz. Der Katalog hat damit **80 Modelle**; `validate_fahrzeuge.py` erlaubt jetzt 55 bis 300 Modelle und 6 bis 40 je Marke und erkennt `marken_zusatz` (Stand: 0 Fehler, 0 Warnungen, 9 Hinweise). Die Jahresfahrleistung der Supersportler und Hypercars steht auf der Prüfgrenze von 3.000 km; echte Hypercars fahren oft weniger (Schätzung). Weil die neuen Modelle teurere Reparaturen haben (Hypercar-Batterie bis 160.000 €, Unterbodenrost einer Luxuslimousine bis 38.000 €), sind in `daten/inspektion.json` bei 32 Mangelarten die Spannen und die Modellzahlen aus dem Katalog neu abgeleitet (nur Anzeige und Prüfer; Replays unverändert). Nachlackierung, Farbabweichung und Querlenkerspiel der neuen Modelle folgen der Prüfstufe und Kostenart der alten Modelle.

### 14.4 Aussehen

Fünf neue Grundtypen in `godot/daten/fahrzeuge_graubox.json` (Maße an Herstellerangaben je Klasse angelehnt, gerundet, Platzhalter), zwei Markengesichter und 16 Baupläne in `daten/fahrzeug_formen.json` (Prüfer B1–B6: 80 Baupläne, 23 Formgruppen, 0 Fehler). Neue Bauform **Pick-up** in `fahrzeug_modell.gd`: Haube, Doppelkabine, Ladefläche. Der Pritschenwagen mit derselben Kanon-Karosserie bleibt Frontlenker; der Grundtyp sagt mit `karosserie`, welche Kanon-Form er darstellt. Montage: `docs/bilder/grafik/ap115-vielfalt.png`.

### 14.5 Bewusst noch nicht

- Sammelalben und Enzyklopädie kennen die neuen Segmente und Marken noch nicht als eigene Achsen.
- Wertsteigerung echter Hypercars bildet das Spiel nur über die Oldtimerregel ab (langsamste Verlustklasse statt Gewinn).
- Fahrphysik mit 900 kW ist nicht abgestimmt: `antrieb.gd` hat Klassenwerte für die fünf Segmente, der Welt-Test prüft nur, dass die errechnete Höchstgeschwindigkeit unter 450 km/h bleibt; probegefahren wurde noch keiner.
- Verkehr und Parkplätze wählen alle 80 Baupläne gleich oft, auch die seltenen; eine Gewichtung nach `seltenheit` fehlt.
- In 20 Bot-Läufen wurde kein Supersportwagen und kein Hypercar verkauft, nur eine Luxuslimousine (201 Markttage Standzeit, Deckungsbeitrag negativ); der Handel mit ihnen ist nur durch Tests (`test_fahrzeugvielfalt.py`) und das Replay geprüft, nicht durch Balance-Läufe.

### 14.6 Prüfung und Balance (2026-12-03)

- Python-Suite 1597 Tests OK, Godot-Kern 135/135, `pruefe.sh schnell` 0 rot; alte Replays und Golden-Vektoren unverändert, neues Replay `fahrzeugvielfalt` (Kauf eines Autos aus einem neuen Segment).
- **Balance** (ehrlicher Bot, 100 Spieltage = 700 Markttage, gleiche Seeds mit `SPIELMODUS_V25` und mit Schalter): Seeds 1–60 zuerst 1,1 % → 1,9 % Umsatzrendite im Median. Gegenprobe mit Seeds 61–120: 1,65 % → 1,57 %. Über alle 120 Seeds 1,39 % → 1,64 %, mittlere Differenz je Seed +0,18 Punkte (Standardfehler 0,15), mit Schalter besser in 67 von 120 Seeds. Der große Sprung auf den ersten 60 Seeds war also vor allem Streuung: Der neue Segmentmix verschiebt die Zuordnung der Zufallszahlen, jeder Seed bekommt andere Angebote. Was bleibt, ist ein kleiner Zuwachs durch etwas mehr Auswahl (Median 77 → 79 Verkäufe, Umsatz +5 % bei gleichen Fixkosten). Je Segment: Pick-ups mit Deckungsbeitrag 9,1 % und 36 Markttagen Standzeit, Vans 6,2 % und 54 Markttage (20 Seeds). Rohertrag 12,8 %, Vorsprung ehrlich vor Betrug 17,1 % (60 Seeds), alle drei Abnahmegrenzen erfüllt (Rendite ≤ 2 %).
- **Entscheidung (Vorschlag Claude, autorisiert):** jetzt nicht nachstellen, weil der Effekt kleiner als seine Messunsicherheit ist und der Katalog in AP116–AP118 noch wächst. Nach AP118 erneut mit 120 Seeds messen; liegt die Rendite mit Schalter dann dauerhaft über 1,4 %, ist der erste Hebel die Markttiefe der neuen Segmente (`nachfrage.markttiefe_je_marktmonat`), nicht der Preis.
