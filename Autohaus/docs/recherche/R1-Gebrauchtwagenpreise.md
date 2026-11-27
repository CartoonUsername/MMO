# R1 – Realistische Gebrauchtwagenpreise und Verkäufe (Deutschland)

**Zweck:** Datengrundlage für das Wirtschaftsmodell des Spiels „Autohaus“ (Arbeitstitel). Dieses Dokument sammelt belegbare Marktzahlen und leitet daraus Spielparameter ab.
**Stand:** 2026-11-27. **Verfasser:** Claude (Recherche-Auftrag R1).
**Status:** Recherchebericht. Alle Spielparameter in Abschnitt 5 sind **Vorschlag (Claude)** und **Platzhalter**.

## 0. Wie dieses Dokument zu lesen ist

**Sicherheitsstufen der Quellen**

| Stufe | Bedeutung |
|---|---|
| **A** | Amtlich (KBA, GDV-Erhebung, Gesetz), Hersteller/Bewerter als Primärquelle (DAT, Classic Data), wissenschaftliche Studie, Primärdaten |
| **B** | Fachpresse und Branchenberichte (autohaus.de, auto-motor-und-sport, Marktberichte der Börsen mit eigener Datenbasis), Berichte über A-Quellen |
| **C** | Verbraucher-Ratgeber, Händler- und Portal-Marketing, Blogs, Affiliate, unklare Methodik |

**Kennzeichnung im Text:** `[Q12]` verweist auf die Quellentabelle in Abschnitt 6. `(Schätzung)` heißt: von mir aus den Quellen abgeleitet, nicht belegt. `(Platzhalter)` heißt: Spielzahl, die noch kalibriert werden muss.

**Ehrliche Einschränkungen dieser Recherche (bitte lesen):**
1. Es wurden **31 WebSearch-Anfragen** (deutsch und englisch) ausgeführt. Direkte Seitenabrufe waren in dieser Umgebung **gesperrt** (nur `store.steampowered.com` erreichbar). Alle Zahlen stammen daher aus **Suchergebnis-Zusammenfassungen**, nicht aus selbst geöffneten Originalseiten. Für Zahlen, die später wirklich tragend werden, muss die Originalquelle noch geprüft werden.
2. Die zentralen deutschen Primärquellen (**DAT-Report**, **Schwacke-Liste**, **Eurotax/Autovista**) sind **kostenpflichtig** und lagen nicht vor. Was hier steht, ist die Berichterstattung darüber.
3. Für mehrere wichtige Größen gibt es **keine belastbare öffentliche Zahl**: Rohertrag je Gebrauchtwagen in Deutschland, Preisstaffeln nach Standtagen, Inzahlungnahme-Abschlag in Prozent, Schwellen der Preislabels, Elastizität Preis→Anfragen. Diese Lücken stehen in Abschnitt 7 und sind in Abschnitt 5 als frei kalibrierbare Parameter gebaut.
4. Deutsche und US-Daten werden **nicht gemischt**. Wo nur US-Daten vorliegen (Segment-Wertverlust, Händler-Rohertrag), ist das ausdrücklich markiert. Der US-Markt hält Werte derzeit deutlich besser (41,8 % Verlust in 5 Jahren [Q8]) als die deutschen Faustregeln vermuten lassen (ca. 60 % [Q3]).

---

## 1. Wertverlust nach Alter

### 1.1 Marktniveau: zwei Durchschnittspreise, die sich widersprechen

Das ist der wichtigste Widerspruch der gesamten Recherche und muss im Spiel bewusst entschieden werden.

| Größe | Wert | Quelle | Stufe |
|---|---|---|---|
| Gewichteter **Transaktionspreis** aller 2025 in Deutschland verkauften Gebrauchtwagen | **18.310 €** (−1,6 % ggü. 2024) | DAT-Report 2026 [Q1] | B (über A) |
| Durchschnittlicher **Angebotspreis** auf AutoScout24, Jahr 2025 | **27.787 €** (2024: 27.782 €) | AutoScout24 [Q2] | B |
| Angebotspreis September 2026 | 26.879 € | AGPI [Q10] | B |
| Angebotspreis Oktober 2026, Elektro | 39.658 € | AGPI [Q9] | B |

**Auflösung:** Der DAT-Wert erfasst **tatsächlich gezahlte** Preise über den gesamten Markt einschließlich Privatverkäufen alter Fahrzeuge. Der AutoScout24-Wert erfasst **Inseratspreise von überwiegend Händlerfahrzeugen**. Die Lücke von ca. 9.500 € ist kein Fehler, sondern der Unterschied zwischen „was im Schaufenster steht“ und „was der Markt insgesamt zahlt“. **Für das Spiel ist das eine Kernmechanik, keine Fußnote** (siehe 5.4).

Preisreihe Gebrauchtwagen (DAT-Linie, Transaktionspreise) [Q2]:
2022: 18.800 € (+19,4 %) · 2023: 18.620 € (−1,0 %) · 2024: 18.600 € (−0,1 %) · 2025: 18.310 € (−1,6 %).
**Lesart:** Der Preissprung von 2022 (Chipmangel, Lieferzeiten) ist nicht zurückgegangen. Das Niveau ist seither praktisch eingefroren. Prognose der Portale für 2026: leichter Rückgang [Q2].

Weitere Marktgrößen:
- Halterwechsel 2025: über **6,5 Mio.** [Q41] (KBA Jan–Nov: ca. 6,0 Mio., −0,1 %).
- Medianalter angebotener Gebrauchtwagen 1. Halbjahr 2026: **3,8 Jahre**, Median-Laufleistung **48.500 km** [Q43] — Quelle unklar, als C behandeln. Das beschreibt den **Händler-Onlinebestand**, nicht den Gesamtmarkt.
- Fahrzeuge bis 24 Monate: Durchschnittspreis **42.800 €** [Q2].

### 1.2 Grundkurve: Restwert in Prozent vom Neupreis

Die Quellen sind sich im ersten Jahr einig und driften danach auseinander.

| Alter | Restwert laut Quellen | Beleg |
|---|---|---|
| Zulassung → 12 Monate | **75–76 %** (also 24–25 % Verlust) | [Q3] 24 %, [Q5] bis 25 % |
| 1 Jahr (Rechenbeispiel 35.000 €) | 68,6 % (24.000 €) | [Q4] |
| 2 Jahre | 57 % (20.000 €) | [Q4] |
| 3 Jahre | **48,6 %** [Q4] · **~50 %** [Q3] · **64–66 %** [Q5] · **50–75 %** (ING) · japanisch 55–65 %, deutsche Premium 50–60 % [Q6] | widersprüchlich |
| 4 Jahre | 41,4 % | [Q4] |
| 5 Jahre | **~40 %** (60 % Verlust) [Q3] · US-Vergleich: **58,2 %** (41,8 % Verlust) [Q8] | widersprüchlich DE/US |
| ab 5 Jahre | jährlich weitere **5–6 %** Verlust [Q3]; AutoScout24 nennt **5–8 % p. a.** [Q7] | B/C |

**Der Widerspruch bei Jahr 3 ist nicht auflösbar** und liegt an der Methodik: `[Q5]` rechnet offenbar den Verlust gegen den Listenpreis inklusive Rabatt, `[Q4]` ist eine Modellrechnung für ein konkretes Fahrzeug, `[Q6]` trennt nach Marke. Die Spannweite 48–66 % ist echt und spiegelt, dass Marke und Modell im dritten Jahr mehr ausmachen als das Alter.

**Fehlende Angabe in allen Quellen:** Was „5–6 % jährlich“ nach Jahr 5 heißt — Prozent **vom Neupreis** (absolut) oder **vom Restwert** (relativ). Ich rechne im Spielmodell relativ, weil nur das eine fallende Kurve ergibt, die bei alten Autos nicht in den negativen Bereich läuft. *(Schätzung)*

### 1.3 Restwert-Korridor je Segment (zusammengesetzte Tabelle)

**Wichtig: Diese Tabelle ist eine Zusammenstellung, keine Quelle.** Belegt sind: die Grundkurve (1.2), die US-Segmentwerte für Jahr 5 [Q8], die deutschen Antriebswerte [Q25][Q26] und die Marktpreise je Segment [Q9][Q10]. Alle Zellen ohne Quellenverweis sind **(Schätzung)**, abgeleitet aus Grundkurve plus Segmentaufschlag/-abschlag.

Restwert in % vom Neupreis, Korridor (unten–oben):

| Segment | J1 | J3 | J5 | J8 | J10 | J15 | J20+ | Anker/Beleg |
|---|---|---|---|---|---|---|---|---|
| **Kleinwagen** | 76–80 | 52–62 | 38–48 | 25–33 | 19–27 | 10–16 | 5–10 | Marktpreis 12.758 € [Q9] |
| **Kompaktklasse** | 74–78 | 48–58 | 35–45 | 23–31 | 17–24 | 8–14 | 4–9 | 19.312 € [Q9]; Golf-Index 19.912 € [Q37] |
| **Mittelklasse / Limousine / Kombi** | 72–77 | 45–55 | 32–42 | 20–28 | 15–22 | 7–12 | 4–8 | 24.777 € [Q9] |
| **SUV / Geländewagen** | 76–81 | 52–63 | 40–50 | 27–36 | 20–28 | 10–16 | 5–10 | 32.198 € [Q10]; „Trucks“ bestes Segment [Q8] |
| **Transporter / Nutzfahrzeug** | 75–80 | 50–62 | 38–50 | 26–36 | 20–29 | 11–18 | 6–12 | Modelljahr-Anker [Q40] |
| **Sportwagen / Coupé** | 78–85 | 55–70 | 42–60 | 32–50 | 26–45 | 20–40 | 15–40 | Porsche 718: 9,6 %, 911: 11,1 % Verlust in 5 J. [Q8] (US, Ausnahmen) |
| **Cabrio** | 76–82 | 50–62 | 38–50 | 27–38 | 21–32 | 14–26 | 10–25 | Saisonkurve, siehe 2.9 |
| **Oberklasse** | 68–74 | 38–48 | 25–35 | 15–22 | 10–17 | 5–10 | 3–8 | 57.656 € [Q10]; Nachfrage −11,9 % [Q9] |
| **Elektro (BEV)** | 65–73 | **30–49** | **25–43** | 15–28 | 10–22 | – | – | DAT: 49 % nach 3 J. [Q25]; Einzelmodelle bis −70 % [Q26]; US 5 J.: 42,8 % [Q8] |
| **Hybrid** | 77–82 | 55–65 | **~64,6 %** | 35–48 | 28–40 | 15–25 | 8–15 | US 5 J.: 35,4 % Verlust = bestes Segment [Q8] |
| **Youngtimer (15–29 J.)** | – | – | – | – | – | 8–25 | **U-Kurve, siehe 1.4** | [Q22][Q24] |
| **Oldtimer (30+ J.)** | – | – | – | – | – | – | **Wiederanstieg** | DOX, Durchschnittspreis 27.145 € [Q22] |

**Was an dieser Tabelle unsicher ist:** Die Segment-Spreizung für Jahr 8 bis 20 ist durchweg **(Schätzung)**. Keine der gefundenen Quellen gibt deutsche Restwerte jenseits von Jahr 5 je Segment an. Die Sportwagen-Zeile ist besonders heikel: die niedrigen Porsche-Werte sind **Extremfälle von zwei Modellen im US-Markt** und dürfen nicht auf „Sportwagen“ allgemein übertragen werden — ein Massen-Coupé verliert eher wie die Mittelklasse.

### 1.4 Oldtimer und Youngtimer: U-Kurve

- **Deutscher Oldtimer-Index (DOX, VDA):** Stand 1.1.2025 bei **2.985 Punkten, +1,85 %** zum Vorjahr [Q22]. Eine Fortschreibung für 2026 war nicht zu finden; die Quelle merkt an, dass die **Inflation den Wertzuwachs aufzehrt** — nominal plus, real etwa null. **Bestand:** **923.538** historische Fahrzeuge Anfang 2026, **+4 %** [Q23]; eine zweite Meldung nennt „über 822.500 Autos“ (Unterschied vermutlich Pkw gegen alle Fahrzeugarten, **nicht geprüft**).
- **Keine Einbahnstraße nach oben:** Suzuki Vitara (Zustand 2) fiel Okt 2025 → Okt 2026 von **7.500 € auf 5.900 €, −21,3 %** [Q24]; BMW „Barockengel“ gegenüber 2019 um fast **20 %** gefallen; einzelne Youngtimer in 5 Jahren **bis −52 %** [Q24]. **Lehre:** Der Wiederanstieg betrifft **wenige Modelle in gutem Zustand**, nicht „alte Autos“ — das Spiel darf Klassiker nicht zur sicheren Geldanlage machen.

---

## 2. Preistreiber im Einzelnen

### 2.1 Kilometerstand

| Aussage | Wert | Quelle | Stufe |
|---|---|---|---|
| Faustregel Wertabschlag | **1–2 % des aktuellen Marktwerts je 10.000 km** (bei 20.000 € also 200–400 €) | [Q6] | C |
| Kurvenform | linear bis ca. **150.000 km**, danach steiler | [Q7] | C |
| Schwellen mit Wertknick | **10.000 / 50.000 / 100.000 km** (zusätzlich 150.000 km) | [Q7] | C |
| Gegenposition | lässt sich „mathematisch nicht berechnen“, keine gültige Faustformel | [Q7]/Fairgarage | C |
| Durchschnittliche Jahresfahrleistung Pkw Deutschland | **nicht belegt gefunden** — Erfahrungswert 13.000–15.000 km | – | Lücke |

**Hinweis:** Die Jahresfahrleistung ist eine KBA-/Statistik-Größe, die ich in dieser Recherche **nicht sauber belegen konnte**. Als Spielvorgabe nutze ich 14.000 km/Jahr *(Schätzung, zu prüfen)* — konsistent mit dem Median 3,8 Jahre / 48.500 km [Q43], was 12.800 km/Jahr ergibt.

### 2.2 Zustandsnoten

Das etablierte Fünf-Noten-Schema stammt aus dem **Oldtimer-Bereich (Classic Data)** [Q21], nicht aus der normalen Gebrauchtwagenbewertung:

| Note | Bedeutung [Q21] | Wertwirkung |
|---|---|---|
| 1 | makellos, Zustand wie bei Erstauslieferung, keine Mängel an Technik und Optik | bis **+10 %** [Q45] (nur eine C-Quelle) |
| 2 | guter Zustand, geringe Gebrauchsspuren | Referenz |
| 3 | gebrauchter, fahrbereiter Zustand | moderater Abschlag |
| 4 | mangelhaft, erheblicher Reparaturbedarf | deutlicher Abschlag |
| 5 | restaurierungsbedürftig, nicht fahrbereit, Arbeiten in allen Baugruppen | bis **−40 %** [Q45] (nur eine C-Quelle) |

**Ehrlich:** Für **DAT und Schwacke** fand ich **keine veröffentlichte Notenskala** mit Prozentabschlägen. DAT arbeitet mit Zustandsangaben wie „normal“ [Q21]. Die ±10 %/−40 %-Werte [Q45] stehen auf einer einzigen C-Quelle und sind **nicht bestätigt**. Für das Spiel ist das unkritisch (eigene Skala, siehe 5.2), für Realismus-Behauptungen aber zu dünn.

### 2.3 Ausstattung

Ausstattung wird in allen Quellen als Wertfaktor **genannt, aber nicht quantifiziert** [Q20]; ein DAT-Experte nennt als relevant Marke, Klasse, Modell, Motor, Zahl der Vorbesitzer und Ausstattung [Q20]. **Lücke:** Kein Beleg für den Werterhalt einzelner Extras (Automatik, Anhängerkupplung, Navigation, Leder, Assistenz). Dass hochpreisige Sonderausstattung bei Gebrauchten kaum vergütet wird, ist Branchenwissen, **in dieser Recherche aber nicht belegbar**.

### 2.4 Farbe

Die beste gefundene Zahl, und ein Lehrstück über Scheinkorrelation:

- mobile.de-Analyse (1,2–1,4 Mio. Inserate): **silberne Autos ca. 25 % unter dem Durchschnittspreis** — aber die Quelle löst das selbst auf: silberne Fahrzeuge hatten im Schnitt **16.500 km mehr** (+25,6 %) auf der Uhr [Q20]. Der Farbeffekt ist also **überwiegend ein Kilometer- und Alterseffekt**. Rot liegt bei 25.909 € im Schnitt, **−13 %** [Q20].
- Die Stichprobengröße wird in zwei Artikeln unterschiedlich angegeben (1,2 Mio. gegen 1,4 Mio.) [Q20] — gleiche Analyse, unsaubere Berichterstattung.

**Folgerung:** Ein echter, isolierter Farbeffekt ist **nicht belegt**. Im Spiel sollte Farbe die **Nachfrage je Kundentyp** verändern (Geschmack), nicht pauschal den Wert.

### 2.5 Antrieb und Trends bis 2026

| Antrieb | Angebotspreis Okt 2026 [Q9] | Restwert/Trend |
|---|---|---|
| Elektro (BEV) | **39.658 €** (+1,7 % zum Vormonat) | DAT: Restwert 3-jähriger BEV im Dezember **49 %**; **vier Monate in Folge steigend**, Mai–Aug **+1,4 Prozentpunkte** [Q25] |
| Hybrid | **37.164 €** | bestes Werterhalt-Segment im US-Vergleich (35,4 % Verlust/5 J.) [Q8] |
| Diesel | **26.788 €** | Standzeiten historisch länger (86 Tage) [Q14] |
| Benzin | nicht in der Tabelle | Standzeit 82 Tage [Q14] |

**Die E-Auto-Lage ist uneindeutig, und das ist belegbar:**
- Gegen den Marktrend **steigen** gebrauchte E-Auto-Preise 2026 [Q9], auch weil hohe Spritpreise sie attraktiver machen [Q25].
- Gleichzeitig verlieren E-Autos im Direktvergleich zum Verbrenner stärker: Einzelmodelle **bis −70 % in 3 Jahren** [Q26], US-Durchschnitt **−57,2 % in 5 Jahren** [Q8], und ein Restwert-Gap von rund **6.400 €** gegenüber vergleichbaren Verbrennern [Q26].
- Die **Neuwagenförderung drückt die Gebrauchtpreise** von oben [Q25].
- E-Autos verkaufen sich schneller: Standtage von 59 auf **53 Tage** gesunken, rund **4 Tage schneller** als Verbrenner [Q25]; Besitzumschreibungen BEV September 2026 **+36,1 %** [Q10]. Als größtes Kaufhemmnis gilt der **unklare Batteriezustand** (Titel einer autohaus.de-Meldung in den Suchergebnissen, Inhalt **nicht geprüft**, daher ohne Quellennummer).

**Für das Spiel ist genau dieser Widerspruch der interessante Teil:** hohe Abschreibung bei Neuheit, aber schneller Umschlag und stabile Nachfrage im Gebrauchtmarkt — ein echtes Abwägungsproblem für den Händler.

### 2.6 Vorbesitzerzahl

Wird als Faktor genannt [Q20], **nirgends quantifiziert**. Keine Quelle gibt einen Abschlag je zusätzlichem Vorbesitzer. Spielwert daher frei wählbar *(Schätzung)*.

### 2.7 Unfallfahrzeuge

| Größe | Wert | Quelle | Stufe |
|---|---|---|---|
| **Merkantiler Minderwert**, Faustregel | **ca. 10 % der Reparaturkosten** | [Q19] | C |
| Methode über Verhältnis Reparaturkosten zu Wiederbeschaffungswert | Klassen 10–30 / 30–60 / 60–90 %; Beispiel: 6 % Minderwert = 2.460 € | [Q19]/Verivox | C |
| **Bagatellgrenze** | unter ca. 10 % Reparaturkosten-Verhältnis wird meist **kein** Minderwert anerkannt | [Q19] | C |
| Rechtslage | Rechtsprechung **uneinheitlich**, Festsetzung im Ermessen des Sachverständigen | [Q19] | C |
| „Unfallfrei“ | zulässig, solange **kein erheblicher Schaden**; Bagatellschaden schadet der Bezeichnung nicht | [Q19] | C |
| Marktabschlag beim Weiterverkauf | „nur ein Bruchteil“, „deutlich niedriger“ — **nicht in Prozent beziffert** | [Q19] | C |

**Wichtige Unterscheidung für das Spiel:** Der *merkantile Minderwert* (Schadenrecht, ~10 % der Reparaturkosten) ist **nicht** derselbe wie der *Marktabschlag für ein deklariertes Unfallfahrzeug*. Letzterer ist in den Quellen nicht quantifiziert. Mein Vorschlag: 8–25 % je Schwere *(Schätzung)*.

### 2.8 Tachomanipulation

Hier klaffen die Zahlen um einen **Faktor 15** auseinander — die Spannweite ist die Erkenntnis:

| Methodik | Anteil manipulierter Fahrzeuge | Quelle |
|---|---|---|
| Stichprobe geprüfter Fahrzeuge (carVertical 2025) | **1,99 %** (andere Auswertung: 1,7 %, bzw. 1,9 %) | [Q18] |
| Diagnosedaten-Verdacht (TÜV Nord / Carly) | **11,5 %** in Deutschland (Europa ca. 10 %) | [Q18] |
| Schätzung Polizei | **~30 %** aller jährlich den Besitzer wechselnden Gebrauchtwagen | [Q18] |
| Schätzung Dekra | „jeder dritte Gebrauchtwagen“ | [Q18] |

**Preiseffekt** (auch widersprüchlich):
- carVertical: manipulierte Stände erhöhen den Preis in Deutschland im Schnitt um **49,3 %** [Q18].
- ADAC-Schätzung (über Berliner Zeitung): Käufer zahlen **36 % zu viel**; Gesamtschaden **über 1 Mrd. €** [Q18].
- Besonders betroffen: hochpreisige Modelle, am häufigsten manipuliert laut carVertical der **Audi A8** [Q18]. **Auch junge Gebrauchte** sind betroffen [Q18].

**Auflösung:** Die gemessenen ~2 % stammen aus einer **selbstselektierten Stichprobe** (wer eine Historienprüfung kauft, ist schon misstrauisch oder vorsichtig) und erfassen nur, was die Datenbank sieht. Die 30 % sind eine **Schätzung ohne systematische Prüfung**. Realistisch liegt die Wahrheit dazwischen; **belegbar ist keine Zahl**.

### 2.9 Saisonalität

Belegt nur durch **C-Quellen (Ratgeber)**, inhaltlich aber plausibel und untereinander konsistent:

| Fahrzeugtyp | Günstigster Kaufzeitpunkt | Quelle |
|---|---|---|
| Gebrauchtwagen allgemein | **November bis Februar** (auch: Oktober–Dezember) | [Q35] |
| Cabrio / Sportwagen | **Winter** (Nachfrage saisonal niedrig); Preise ziehen im Frühjahr/Sommer an | [Q35] |
| SUV / Allrad | **Hochsommer** (Nachfrage steigt mit dem ersten Schnee) | [Q35] |
| Verhandlungsdruck | **Monats-, Quartals- und Jahresende** | [Q35] |
| Gegenposition | März/April ist wegen hoher Konkurrenz teuer | [Q35] |

**Keine Quelle liefert eine Preiskurve nach Monat.** Die Amplitude ist unbekannt. Mein Vorschlag für das Spiel: ±8–12 % für Cabrio/Sportwagen, ±4–6 % für SUV/Allrad, ±2–3 % für den Rest *(Schätzung)*.

### 2.10 Regionale Unterschiede

| Befund | Wert | Quelle |
|---|---|---|
| Spannweite je Modell über die Bundesländer | **2.000–4.000 €** (Golf bis 2.000 €, Audi A6 bis 3.000 €) | [Q33] |
| Konkretes Beispiel Škoda Enyaq | NRW **27.870 €** vs. Baden-Württemberg **31.407 €** (Differenz 3.537 €, **12,7 %**) | [Q33] |
| Golf-Index mobile.de | Norden günstig, **Osten teuer**; Bayern 22.699 €, Berlin 22.417 € günstig, Brandenburg besonders hoch | [Q34] |
| Teuerste Region für gebrauchte SUV | Hamburg | [Q33] |
| Erklärung | Bevölkerungszahl und -dichte, **Kaufkraft**, regional unterschiedliches Angebot | [Q34] |
| Sparpotenzial laut Überschrift | „oft zehn Prozent“ | [Q33] |

**Widerspruch:** Die Golf-Daten (Bayern/Berlin günstig) sind älter als die Enyaq-Daten und gelten für ein anderes Modell. Eine allgemeine Regel „Stadt teurer als Land“ ist **nicht belegt**. Belastbar ist nur: **regionale Streuung um grob ±5 bis ±10 % existiert und ist modellabhängig.**

---

## 3. Händlerseite

### 3.1 Spanne Einkauf zu Verkauf, Rohertrag

**Das ist die größte Datenlücke der Recherche.** Für Deutschland gibt es keinen öffentlichen Rohertrag je Gebrauchtwagen.

| Größe | Wert | Quelle | Stufe |
|---|---|---|---|
| Marge Gebrauchtwagen (Richtwert) | **10–20 %** | [Q30] | C |
| Verhandlungsspielraum gewerblicher Verkäufer | ca. **20 %** | [Q30] | C |
| Inzahlungnahme kleiner Fahrzeuge (ca. 3.000 €) | Händler bietet oft nur **~50 %** des Werts | [Q31] | C |
| Kein fester Prozentsatz | Händler ziehen laut ACE **keinen festen Prozentsatz** ab; hängt vom Fahrzeugwert ab | [Q30-Umfeld] | B |
| Händler haben selbst Probleme bei der Preisfindung | **jeder vierte**; 21 % nennen die Margenberechnung als Hürde | [Q30-Umfeld] | B |

**Branchenrendite als Gegenprobe (das ist die belastbare Ebene):**

| Kennzahl | Wert | Quelle |
|---|---|---|
| Umsatzrendite vor Steuern, Kfz-Handel | von **1,6 % auf 1,1 %** gefallen (2025) | [Q15] |
| Große Autohändler („Megadealer“) | von 1,8 % auf **1,4 %**; Markenhandel **1,0 %** | [Q16] |
| Ertragsquelle | **Servicegeschäft trägt über 60 %** des Deckungsbeitrags III | [Q42] |

**US-Vergleichswerte (nicht auf Deutschland übertragbar, aber die einzigen Zahlen je Fahrzeug):**

| Kennzahl | Wert | Quelle |
|---|---|---|
| Rohertrag je Gebrauchtwagen, 2. Quartal 2026 (Presidio/NCM) | **1.409 $** (−10,0 % im Jahresvergleich) | [Q17] |
| Rohertrag je Gebrauchtwagen, 2. Quartal 2026 (Haig Partners) | **1.634 $** (−2,0 %) | [Q17] |
| 1. Quartal 2025 | 1.410 $ (+1,3 %) | [Q17] |

Die beiden US-Quellen weichen um **16 %** voneinander ab (unterschiedliche Stichproben) [Q17] — ein guter Beleg dafür, dass selbst dort kein kanonischer Wert existiert.

**Zentrale Erkenntnis für das Spiel:** Der Bruttoaufschlag je Fahrzeug liegt bei grob 10–20 %, die **Netto**rendite des Betriebs aber bei **1,0–1,4 % vom Umsatz** [Q15][Q16]. Die Differenz frisst Standkosten, Aufbereitung, Gewährleistung, Personal, Fläche. Ein Spiel, in dem der Spieler 15 % je Auto behält, ist um einen Faktor 10 zu großzügig.

### 3.2 Standzeiten

Die Zahlen hängen stark davon ab, **wer** sie erhebt und **was** gezählt wird (Inserat-Tage vs. Bestand-Tage):

| Quelle / Zeitpunkt | Standzeit | Stufe |
|---|---|---|
| AutoScout24, Juni 2025 | **55 Tage** | B [Q11] |
| AutoScout24, September 2025 und 2026 | **56 Tage** (2 Tage kürzer als Vorjahr) | B [Q11] |
| mobile.de, 2024 (Händlerinserate) | **60,2 Tage** | B [Q12] |
| mobile.de, Anfang 2025 (alle Inserate) | **102,5 Tage** (+6,9 % ggü. Dez 2024) | B [Q12] |
| AutoScout24, Q4 2023 | **101 Tage** | B [Q12] |
| DAT-Barometer: Benziner / Diesel | **82 / 86 Tage** | B [Q14] |
| Elektro vs. Verbrenner | **53 statt 59 Tage**, ca. 4 Tage schneller | B [Q25] |
| **Risikobestand** (> 90 Tage) | von 38 % auf **18 %** gesunken (Erhebung ca. 2022) | B [Q13] |

**Trend 2026:** Standtage steigen seit Mai wieder [Q11]; Bestände steigen, Preise sinken [Q44].

**Die 90-Tage-Grenze ist die einzige belegte „Stufe“** im deutschen Markt [Q13]. Preisstaffeln nach 30/60/90 Tagen fand ich nur in einem **US-Ratgeber** (0–30 Tage Premiumpreis, 31–60 Tage erste Anpassung, Tag 90 Wholesale-Entscheidung, Beispiel 500–1.000 $ Anpassung bei Tag 45) [Q13-Umfeld] — **kein deutscher Marktstandard**.

### 3.3 Standkosten pro Tag

| Quelle | Wert | Stufe |
|---|---|---|
| DAT-Barometer, Juni 2026 | **~25 € pro Pkw und Standtag** | B [Q14] |
| DAT-Barometer, ca. 2022 | 25 €/Tag | B [Q13] |
| autohaus.de (Bezug „2025“) | **30 €/Tag**, Vorjahr 23 € | B [Q14] |
| Historische DAT-Werte | 22 € (Juni 2021), 28 € (April 2020), 27 € (Dieselkrise) | B [Q14] |
| Händler-Kalkulationsvorlage | 25 €/Tag bei 75 Tagen Standzeit | C [Q13-Umfeld] |
| Übersetzter Leitfaden (US-Bezug) | 15–22 €/Tag | C [Q13-Umfeld] |

**Zusammensetzung** [Q13]: Wertverlust während der Standzeit, laufende Finanzierungskosten, Miete der Lagerfläche, Beseitigung von Standschäden.

**Rechnung, die alles erklärt** *(meine Rechnung, Schätzung)*: 56 Tage × 25 €/Tag = **1.400 € Standkosten je Fahrzeug**. Bei einem Bruttoaufschlag von 15 % auf ein 16.000-€-Einkaufsfahrzeug (2.400 €) bleiben nach Standkosten **1.000 €** — vor Aufbereitung, Reparatur, Gewährleistung und Gemeinkosten. **Das passt exakt zur Branchenrendite von 1,0–1,4 %** [Q15][Q16] und ist damit die wichtigste Zahl dieses Dokuments für das Spiel.

### 3.4 Aufbereitung und Reparatur

| Posten | Wert | Quelle | Stufe |
|---|---|---|---|
| Aufbereitung, Kalkulationsbeispiel Praxis | **400 €** (zusätzlich 700 € Instandsetzung) | [Q13-Umfeld] | C |
| Aufbereitung, übersetzter Leitfaden (Währung unklar, wohl USD) | 800–1.500, bei älteren Fahrzeugen 2.500–4.000 | [Q13-Umfeld] | C |
| **Stundenverrechnungssatz Werkstatt, Deutschland 2024 (GDV)** | **202 €/h** Mechanik/Elektrik/Karosserie, **220 €/h** Lack | [Q27] | B (über A) |
| Entwicklung | erstmals über 200 €; **+50 %** ggü. 2017; nach anderer Zählung **+62 %** seit 2017 | [Q27] | B |
| 2025 | +7,5 % (nur Sekundärquelle, unsicher) | [Q27] | C |
| Durchschnittlicher Pkw-Sachschaden (GDV) | **~4.600 €** (Jahr in der Quelle nicht genannt) | [Q27] | B |
| E-Autos | ZDK verteidigt **höhere Stundensätze**; andere Quelle: Werkstattkosten insgesamt nicht höher | [Q27] | B |
| Freie Werkstätten | häufig niedrigere Sätze | [Q27] | C |

**Kalkulationslogik des Handels** (TÜV Süd / WKO) [Q13-Umfeld]: **„top down“ vom Marktpreis abwärts** — Marktpreis minus Wertverlust während Lieferzeit und Standzeit minus Reparatur- und Aufbereitungskosten minus Transaktionskosten = möglicher Einkaufspreis. **Das ist genau die Mechanik, die das Spiel dem Spieler beibringen sollte.**

### 3.5 Gewährleistung und Garantie

| Größe | Wert | Quelle | Stufe |
|---|---|---|---|
| **Gesetzliche Gewährleistung** beim Händlerverkauf an Verbraucher | grundsätzlich **2 Jahre**, per Vertragsklausel auf **1 Jahr** verkürzbar | [Q29] | B |
| Kosten für den Käufer | **keine** (gesetzliche Pflicht des Händlers) | [Q29] | B |
| Gebrauchtwagengarantie (Zusatzprodukt), ADAC-Zahlen | **150–400 € pro Jahr** | [Q28] | C |
| Andere Bandbreite | ca. **100–300 € pro Jahr**, abhängig von Alter, Modell, Zustand | [Q28] | C |
| Konkrete Beispiele | ca. **160 €** (VW Golf, Basis) bis **475 €** (Passat, Komfort) | [Q28] | C |
| Leistungsdeckel | **2.500 €** (Basis) bis **7.500–10.000 €** (Premium) | [Q28] | C |
| Selbstbeteiligung | 0 / 100 / 300 / 500 € wählbar | [Q28] | C |

**Lücke:** Wie Händler ihre Gewährleistungsrisiken **bilanziell zurückstellen** und welcher Betrag je Fahrzeug anfällt, war **nicht zu finden**. Dafür bräuchte man ZDK-Daten oder HGB-Fachliteratur.

### 3.6 Verhandlungsnachlass

Die Quellenlage ist **schlecht** — lauter Obergrenzen, kein Durchschnitt:

| Aussage | Wert | Quelle | Stufe |
|---|---|---|---|
| Gebrauchtwagen-Rabatt (über ADAC-Studie berichtet) | **bis 10 %**; online ca. **5 Prozentpunkte** mehr als beim Händler | [Q30-Umfeld] | C |
| Kommerzielle Seite | „bis zu 30 %“ plus Barzahlungsrabatt „bis 15 %“ | [Q30] | C (unglaubwürdig) |
| Barzahlungsrabatt, konservativ | **bis 5 %** | [Q32] | C |
| Spielraum gewerblicher Verkäufer | ca. 20 % | [Q30] | C |
| ADAC-Test mit 100 Verhandlungen | nur Tipps indexiert, **keine Zahlen auffindbar** | [Q30-Umfeld] | – |

**Ehrliche Einordnung:** Für den **tatsächlich im Schnitt gewährten** Nachlass auf einen Gebrauchtwagen gibt es in dieser Recherche **keine belastbare Zahl**. Plausibel und branchenkonsistent (abgeleitet aus dem Rohertrag von 10–20 % und der Rendite von ~1 %): **2–6 % vom Inseratspreis als Normalfall, 8–10 % als Ausnahme** *(Schätzung)*. Die 30 %-Behauptung ist mit der Branchenrendite **unvereinbar** und als Werbung zu verwerfen.

### 3.7 Inzahlungnahme

| Aussage | Beleg | Stufe |
|---|---|---|
| Händler ist **nicht verpflichtet**, in Zahlung zu nehmen oder einen bestimmten Preis zu zahlen | [Q30-Umfeld] | C |
| Entscheidende Größe ist die **Händlermarge**: Differenz zwischen Wiederverkaufswert und Inzahlungnahme-Angebot | [Q30-Umfeld] | C |
| Günstige Fahrzeuge (~3.000 €): Angebot oft **~50 %** des Werts | [Q31] | C |
| **Widerspruch:** eine Quelle sagt, Inzahlungnahme lohnt eher für alte Fahrzeuge mit hoher Laufleistung; eine andere sagt das Gegenteil (geringer Wiederverkaufswert = unattraktiv für den Händler) | [Q30-Umfeld] | C |
| Referenz für die Bewertung | Schwacke-Liste | [Q30-Umfeld] | C |

**Kein Prozentwert belegt.** Vorschlag: Inzahlungnahme-Abschlag 20–40 % unter Marktwert, nach unten steigend (bei Kleinbeträgen bis 50 % [Q31]) *(Schätzung)*.

### 3.8 Preisbewertungs-Labels der Börsen

| Befund | Beleg | Stufe |
|---|---|---|
| AutoScout24 hat **fünf Labels**: „Sehr guter Preis“, „Guter Preis“, „Fairer Preis“, „Erhöhter Preis“, „Hoher Preis“ | [Q39] | C (Anbieter) |
| mobile.de nutzt Labels wie „TOP-PREIS“ / „sehr guter Preis“ gegen die aktuelle Marktlage | [Q38] | B |
| Datenbasis mobile.de: über **2.000.000 Marktwerte**, tägliche Schätzung | [Q38] | C (Anbieter) |
| **Die Prozent-Schwellen werden nicht veröffentlicht** | [Q38] | B |
| Einstufung kann „mal in die nächst höhere oder niedrigere Bewertung“ rutschen (Unsicherheit der Modelle) | [Q39] | C |

**Für das Spiel:** Eigene Labels mit **transparenten** Schwellen definieren (siehe 5.4). Das ist nicht nur ehrlicher, sondern spielerisch besser, weil der Spieler die Regel lernen kann.

### 3.9 Zusammenhang Preis → Anfragen → Verkaufsdauer

| Befund | Wert | Quelle | Stufe |
|---|---|---|---|
| Nachfrageverteilung | **~3/4 aller Anfragen** auf Fahrzeuge **unter 25.000 €**; spürbarer Knick **über 30.000 €** | [Q36] | B |
| Privat vs. Händler | 3–5 Jahre alter VW Golf erhält privat **dreimal so viele Anfragen** wie beim Händler | [Q37] | C |
| Privatmarkt-Preise | **+34 % seit 2021** | [Q37] | B/C (Portal-Eigenanalyse) |
| Anbieterbehauptung | Standzeiten über 45 Tage als Zeichen nicht marktgerechter Einstiegspreise | [Q38-Umfeld] | C (Werbung) |
| Nachfrage je Segment, Okt 2026 | SUV/Geländewagen **−10,1 %**, Oberklasse **−11,9 %** | [Q9] | B |

**Es gibt keine veröffentlichte Elastizität** (x % unter Marktpreis → y % mehr Anfragen → z Tage kürzere Standzeit). Der 3×-Anfragen-Wert [Q37] ist der einzige Anhaltspunkt und vergleicht Privat- mit Händlerangeboten, nicht Preisniveaus. Im Spiel muss die Elastizität daher **selbst gesetzt und per Bot-Simulation kalibriert** werden (siehe 5.5).

---

## 4. Zehn reale Preisanker (Plausibilitätskontrolle)

Nur Werte, die eine Quelle trägt. **Achtung: Mischung aus Angebots- und Transaktionspreisen**, Spalte „Art“ beachten.

| Nr | Klasse / Modell | Alter | km | Preis | Art | Datum | Quelle |
|---|---|---|---|---|---|---|---|
| 1 | Kleinwagen (Segmentmittel) | gemischt | – | **12.758 €** | Angebot | Okt 2026 | [Q9] |
| 2 | Kompaktklasse (Segmentmittel) | gemischt | – | **19.312 €** | Angebot | Okt 2026 | [Q9] |
| 3 | Mittelklasse (Segmentmittel) | gemischt | – | **24.777 €** | Angebot | Okt 2026 | [Q9] |
| 4 | Obere Mittelklasse (Segmentmittel) | gemischt | – | **29.578 €** | Angebot | Okt 2026 | [Q9] |
| 5 | Oberklasse (Segmentmittel) | gemischt | – | **57.656 €** | Angebot | Sep 2026 | [Q10] |
| 6 | SUV / Geländewagen (Segmentmittel) | gemischt | – | **32.198 €** | Angebot | Sep 2026 | [Q10] |
| 7 | VW Golf, Privatverkauf | **15 Jahre** | **157.000 km** | **~8.600 €** | Angebot privat | undatiert | [Q37] |
| 8 | VW Golf (Golf-Index, Markt) | gemischt | – | **19.912 €** | Angebot | „Vorjahr“ | [Q37] |
| 9 | Škoda Enyaq (Elektro), NRW / BW | gemischt | – | **27.870 € / 31.407 €** | Angebot | 2026 | [Q33] |
| 10 | Ford Transit, Modelljahr 2023 / 2024 | 2–3 J. | – | **~26.700 € / ~32.000 €** | Angebot | 25.07.2026 | [Q40] |
| 11 | VW Transporter, Modelljahr 2021 / 2018 | 5 / 8 J. | – | **~24.000 € / ~18.000 €** | Angebot | undatiert | [Q40] |
| 12 | Suzuki Vitara (Youngtimer, Zustand 2) | – | – | **7.500 € → 5.900 €** (−21,3 %) | Marktwert-Gutachten | Okt 2025→Okt 2026 | [Q24] |
| 13 | Oldtimer (30+ Jahre), Mittel | 30+ | – | **~27.145 €** | Angebot | – | [Q22-Umfeld, ÖAMTC: **Österreich**] |
| 14 | Alle Gebrauchtwagen, 3–5 Jahre | 3–5 J. | – | **~31.958 €** | Angebot | März (Jahr unklar) | [Q2, **Österreich**] |
| 15 | Alle Gebrauchtwagen, 10–20 Jahre | 10–20 J. | – | **~12.181 €** | Angebot | März (Jahr unklar) | [Q2, **Österreich**] |
| 16 | Fahrzeuge bis 24 Monate | ≤2 J. | – | **42.800 €** | – | 2025/26 | [Q2] |
| 17 | **Alle verkauften Gebrauchtwagen (Transaktion!)** | gemischt | – | **18.310 €** | **Transaktion** | Jahr 2025 | [Q1] |

**Bewusst mehr als 10 Anker**, weil einzelne davon (7, 11, 13–15) schwache Quellen oder fremde Märkte haben und sich gegenseitig stützen müssen. **Nicht verwendbar als Anker:** die Polo-/Passat-Preise aus einem Ranking von 2019 und der Golf-Wert „26.258 € in Schleswig-Holstein“ (2024-Daten, regional verzerrt) — beide zu alt bzw. zu speziell.

**Plausibilitätskontrolle:** Anker 1–6 (Angebot, Händlerbestand, Median ~3,8 Jahre [Q43]) liegen systematisch **40–60 % über** Anker 17 (Transaktion, alle Fahrzeuge, alle Alter). Anker 7 (15 Jahre, 157.000 km, 8.600 €) liegt bei grob **30–35 % des damaligen Neupreises** eines Golf, die Grundkurve in 1.3 nennt für die Kompaktklasse in Jahr 15 aber nur 8–14 % — **ein echter Treffer der Kontrolle: meine geschätzte Kurve fällt bei alten Fahrzeugen zu steil.** Grund ist der Preissprung von 2022 (+19,4 % [Q2]), der alte Gebrauchte dauerhaft angehoben hat. **Korrektur in 5.1 eingearbeitet (Bodenwert).**

---

## 5. Folgerungen für das Spiel

Alles in diesem Abschnitt ist **Vorschlag (Claude)**, konfigurierbar, mit Platzhalterzahlen.

### 5.1 Preisformel (deterministisch, Seed-basiert)

```
Marktwert = Neupreis(Segment, Modell)
          × Alterskurve(Alter, Segment)      # 1.3, mit Bodenwert
          × Kilometerfaktor(km, Alter)
          × Zustandsfaktor(Note)
          × Ausstattungsfaktor
          × Antriebsfaktor(Antrieb, Spieljahr)
          × Historienfaktor(Unfall, Vorbesitzer, Lücken)
          × Saisonfaktor(Segment, Monat)
          × Regionsfaktor(Standort)
          × Marktindex(Segment, Monat, Seed)
```

**Alterskurve (Platzhalter, Kompaktklasse als Referenz):** Jahr 1 = 0,76 (belegt [Q3]); Jahr 2–5 relativer Verfall **12 % p. a.** → J3 ≈ 0,59, J5 ≈ 0,46; Jahr 6–12 **8 % p. a.** → J10 ≈ 0,31; Jahr 13+ **5 % p. a.** mit `max(Restwert, Bodenwert)`.
- **Bodenwert = 1.200 € + Schrottwert** *(Platzhalter)*. Begründung: ein fahrfähiges Auto fällt nicht unter seinen Nutzwert; Anker 7 belegt, dass ein 15 Jahre alter Golf mit 157.000 km noch ~8.600 € kostet [Q37].
- **Segmentfaktoren** auf den jährlichen Verfall: SUV/Transporter/Hybrid ×0,85 (langsamer), Oberklasse ×1,25, BEV ×1,30 in den ersten 4 Jahren und ×0,80 danach (abgeleitet aus [Q25]: Restwerte stabilisieren sich).

**Kilometerfaktor:** −1,5 % je 10.000 km über der Normlaufleistung von **14.000 km/Jahr**, linear bis 150.000 km, danach **−2,5 %** je 10.000 km [Q6][Q7]. Zusätzlich sichtbare **Schwellen bei 100.000 und 150.000 km** (je −2 % Sprung) [Q7] — spielerisch wertvoll, weil der Spieler lernt, vor der Schwelle zu verkaufen.

### 5.2 Eigene Zustandsskala (statt DAT/Schwacke nachzubauen)

Weil für Gebrauchtwagen keine offizielle Skala mit Prozenten belegbar ist (2.2), eine eigene mit **ehrlichen** Werten:

| Note | Beschreibung | Faktor |
|---|---|---|
| 1 | neuwertig | ×1,08 |
| 2 | gut, geringe Gebrauchsspuren | ×1,00 (Referenz) |
| 3 | gebraucht, fahrbereit, sichtbare Spuren | ×0,88 |
| 4 | mangelhaft, erheblicher Reparaturbedarf | ×0,65 |
| 5 | nicht fahrbereit, restaurierungsbedürftig | ×0,40 |

Gestützt auf die Spannweite +10 % bis −40 % [Q45] (nur C-Quelle, daher ausdrücklich Platzhalter).

### 5.3 Händler-Kalkulation „top down“ (Kernmechanik)

Direkt aus der Branchenlogik [Q13-Umfeld] übernommen — der Spieler rechnet **vom erzielbaren Marktpreis nach unten**:

```
Max. Einkaufspreis = Marktwert
                   − erwartete Reparaturkosten
                   − Aufbereitung
                   − erwartete Standkosten (Standzeit × Tagessatz)
                   − Gewährleistungsrückstellung
                   − Zielrohertrag
```

**Platzhalter-Parameter:**

| Parameter | Wert | Begründung/Quelle |
|---|---|---|
| Standkosten | **25 €/Spieltag** (einstellbar 20–30) | DAT-Barometer [Q13][Q14] |
| Aufbereitung | **250–600 €** je nach Alter/Zustand | Praxisbeispiel 400 € [Q13-Umfeld] |
| Werkstatt-Stundensatz Markenbetrieb | **200 €/h**, freie Werkstatt **120–150 €/h** | GDV 202 € [Q27] |
| Gewährleistungsrückstellung | **1,5 % vom VK**, min. 150 €, max. 400 € | Garantieprodukte 150–400 €/Jahr [Q28] |
| Zielrohertrag (Brutto) | **10–18 %** vom VK | [Q30] und US 1.400–1.650 $ [Q17] |
| Einkaufsabschlag privat | **15–25 %** unter Marktwert | [Q30][Q31] |
| Inzahlungnahme-Abschlag | **20–40 %** (Kleinbeträge bis 50 %) | [Q31] *(Schätzung)* |
| Inseratsaufschlag (Verhandlungspuffer) | **+3 bis +6 %** auf Marktwert | *(Schätzung)* |
| Üblicher Nachlass | **2–6 %** vom Inserat, Ausnahme bis 10 % | [Q30-Umfeld][Q32] *(Schätzung)* |

**Zielbild für die Bilanz (aus 3.3 abgeleitet, als Balance-Test):** Ein durchschnittlicher Verkauf soll nach **allen** Kosten **4–8 % vom Verkaufspreis** als Deckungsbeitrag liefern, und der Betrieb nach Gemeinkosten **1–3 % Umsatzrendite** erreichen [Q15][Q16]. **Automatisierter Bot-Test:** Wenn eine Bot-Saison mehr als 5 % Umsatzrendite erzielt, ist die Wirtschaft zu großzügig.

### 5.4 Zwei Preisniveaus sichtbar machen (aus dem DAT/AutoScout24-Widerspruch)

Der Widerspruch aus 1.1 ist die beste Spielidee dieser Recherche:
- **Inseratspreis** (was auf dem Hof steht) und **Transaktionspreis** (was gezahlt wird) sind **zwei getrennte Zahlen** im Spiel.
- Der Marktbericht am Abend zeigt **beide**: „Durchschnittlicher Inseratspreis Kompaktklasse: 19.300 €. Tatsächlich erzielt: 17.800 €.“ Der Spieler lernt daraus die echte Marktlogik.
- **Eigene Preislabels mit offenen Schwellen** (anders als die Börsen, die ihre Schwellen geheim halten [Q38]): ≤ −10 % **Toppreis**, −10 bis −4 % **guter Preis**, −4 bis +4 % **fairer Preis**, +4 bis +12 % **erhöht**, > +12 % **hoch**. Das Label ist für Spieler und Kunden-KI **dieselbe** Regel (keine Sonderrechte für die KI, Blueprint-Prinzip).

### 5.5 Standzeit und Preiselastizität (der Suchtfaktor ohne Glücksspiel)

**Verkaufswahrscheinlichkeit je Spieltag je Fahrzeug:**

```
p_tag = p0 × exp(−k × Preisabweichung) × Nachfragefaktor(Segment, Monat, Marktindex) × Reputationsfaktor
```

| Parameter | Platzhalter | Begründung |
|---|---|---|
| `p0` | **0,018** (= 1/56) | Durchschnittliche Standzeit 55–56 Tage [Q11] |
| `k` | **10** (einstellbar 6–14) | Aus „privat 3× so viele Anfragen“ [Q37] zurückgerechnet: 10 % unter Marktpreis ≈ 3× Rate (ln 3 / 0,10 ≈ 11). **Grobe Schätzung, Kalibrierung per Bot-Simulation nötig.** |
| Nachfragedeckel | Fahrzeuge **über 30.000 €** erhalten Faktor ×0,6 | Nachfrageknick über 30.000 € [Q36]; 3/4 der Anfragen unter 25.000 € [Q36] |
| Risikomarke | ab **Tag 90** Warnung und Vorschlag „Abgabe an Großhandel“ | Risikobestand > 90 Tage [Q13] |
| Preisstufen-Erinnerung | Tag **30** / **60** / **90** | US-Praxis, als Ratgeber ins Spiel übernommen [Q13-Umfeld] |

Daraus folgt automatisch: Marktpreis → ~56 Tage; 10 % darunter → ~19 Tage; 10 % darüber → ~152 Tage. **Diese Kurve ist der Kern des Spiels** — sie macht jede Preisentscheidung spürbar, ohne Zufall.

### 5.6 Zeitkompression (ehrlich dokumentieren)

**Problem:** 56 Tage echte Standzeit sind in einer 30–90-Minuten-Sitzung nicht abbildbar. Das Vorbild löst das mit ca. 1 Spielminute je Echtsekunde, was laut Aufnahmen des Inhabers Hektik erzeugt.

**Vorschlag:** Nicht die Uhr beschleunigen, sondern die **Marktzeit** komprimieren. Ein **Spieltag** besteht aus drei Phasen (Morgen/Tag/Abend), pausierbar, ohne Echtzeitdruck.
- **Zeitraffer-Faktor Z = 7** *(einstellbar 3–10)*: Die Standzeituhr läuft 7× schneller als die Spieltage, 56 Marktzeittage = **8 Spieltage**. **Alle Geldbeträge werden in Marktzeit gerechnet** (Standkosten 56 × 25 € = 1.400 € je Fahrzeug), damit die Wirtschaft stimmt, auch wenn nur 8 Spieltage vergehen.
- Im Spiel steht beides sichtbar: „Tag 6 · 42 Markttage inseriert · 1.050 € Standkosten“. **Keine versteckte Umrechnung.**

### 5.7 Was das Spiel abbilden soll, und was nicht

**Abbilden (hoher Spielwert, belegte Mechanik):**
1. **Top-down-Kalkulation** vom Marktpreis (3.4) — die Kernkompetenz eines Händlers.
2. **Standkosten als dominierende Senke** (3.3) — löst die Forderung „keine unendliche passive Geldquelle“ sauber und realistisch.
3. **Preis↔Standzeit-Kurve** (5.5) — spürbar, lernbar, kein Zufall; dazu der **Nachfragedeckel über 30.000 €** (3.9), damit „immer teurer einkaufen“ keine Dominanzstrategie wird.
4. **Historie und Tachobetrug** (2.8) — belegtes Marktphänomen, trägt das Alleinstellungsmerkmal aus KONZEPT.md §6.1.
5. **Zwei Preisniveaus** Inserat gegen Transaktion (5.4).
6. **Saisonalität** je Segment (2.9) — Cabrio im Winter kaufen und im Mai verkaufen ist eine echte, lernbare Strategie; **regionale Streuung** ±5–10 % (2.10) begründet Standortwahl und Fernkauf.
7. **Antriebs-Dilemma BEV** (2.5): hohe Abschreibung, aber schneller Umschlag und steigende Nachfrage.

**Vereinfachen:**
- **Farbe** nur als Geschmacksfaktor je Kundentyp, **nicht** als Wertfaktor — der belegte Farbeffekt ist eine Scheinkorrelation (2.4). Ebenso die **Vorbesitzerzahl** als Vertrauens- und Historiensignal statt als Preisformel-Faktor (kein Beleg, 2.6).
- **Ausstattung** auf 5–8 Gruppen reduzieren statt Einzelteile (kein Beleg für Einzelwerte, 2.3); **Zustandsnoten** als eigene 5er-Skala statt DAT/Schwacke-Nachbau (5.2).
- **Merkantiler Minderwert** nicht juristisch nachbauen; ein Marktabschlag je Schadenschwere genügt (2.7).

**Nicht abbilden:**
- Echte Marken, echte Schwacke-Werte (Lizenz- und Rechtsfragen, KONZEPT.md §13).
- Echtzeit-Marktdaten (Entscheidung §14.3 im Konzept: nachvollziehbar statt echt).
- Glücksspielartige Preisbildung. Der Marktindex läuft über **Seed + sichtbare Ursachen** (Spritpreis, Zinsen, Messe, Rückruf), damit jede Preisbewegung erklärbar bleibt.

### 5.8 Welche Zahlen unsicher sind (Rangliste für Nacharbeit)

Die vollständige Lückenliste steht in Abschnitt 7. Nach Wirkung auf das Spiel geordnet, sind die vier kritischsten: (1) **Rohertrag je Gebrauchtwagen in Deutschland** — bestimmt das ganze Geldgleichgewicht, nur über den gekauften DAT-Report oder die ZDK-Branchendaten zu schließen; (2) **Preiselastizität `k`** (5.5) — entscheidet, ob Preisentscheidungen Spaß machen, per Bot-Simulation gegen die Zielstandzeit von 56 Tagen zu kalibrieren; (3) **durchschnittlicher Verhandlungsnachlass** — prägt jedes Kundengespräch, bräuchte die ADAC-Studie im Original; (4) **Restwerte je Segment ab Jahr 8** — die gesamte untere Markthälfte, über Schwacke/Eurotax oder eine eigene Inseratsauswertung. Die **Tachomanipulations-Quote** bleibt wegen der Spannweite 2–30 % absichtlich offener Parameter (Vorschlag: 4 % bei Privatangeboten, 1 % bei Auktionen).

---

## 6. Quellentabelle

Stufe nach dem Schema aus Abschnitt 0. „Abruf“ = Datum der Suchanfrage (27.11.2026 für alle), „Datum“ = Datum der Quelle, soweit erkennbar. **Alle Quellen wurden über WebSearch-Zusammenfassungen erfasst, nicht durch eigenen Seitenabruf** (siehe Abschnitt 0, Punkt 1).

| Nr | Titel / URL | Datum | Stufe | Was sie belegt |
|---|---|---|---|---|
| Q1 | DAT-Report 2026 – autohaus.de · https://www.autohaus.de/nachrichten/autohandel/dat-report-2026-warum-viele-pkw-halter-beim-antrieb-zoegern-3760861 | 28.01.2026 | B (über A) | Durchschnittspreis Gebrauchtwagen 2025: 18.310 €, −1,6 %; Methodik 2.598 Käufer, davon 1.306 GW |
| Q2 | Gebrauchtwagenpreise im Fokus – autoscout24.de · https://www.autoscout24.de/informieren/ratgeber/verhandeln/gebrauchtwagenpreise-im-fokus-was-kostet-ein-gebrauchtes-auto-aktuell-in-deutschland/ | o. D. (2026) | B/C | Angebotspreis 27.787 €; Preisreihe 2022–2025; bis 24 Monate 42.800 €; Prognose 2026 |
| Q3 | Wertverlust Auto – allianz.de · https://www.allianz.de/auto/kfz-versicherung/wertverlust-auto/ | o. D. | C | 24 % Verlust im 1. Jahr; ~50 % Restwert nach 3 J.; 60 % Verlust nach 5 J.; danach 5–6 % p. a. |
| Q4 | Welchen Wertverlust hat mein Auto? – mobile.de · https://www.mobile.de/verkaufen/auto/wertverlust/ | o. D. | C | Beispielkurve 35.000 €: 6 Mon. 29.000, 1 J. 24.000, 2 J. 20.000, 3 J. 17.000, 4 J. 14.500 € |
| Q5 | Wertverlust bei Neuwagen – bussgeldkatalog.org · https://www.bussgeldkatalog.org/wertverlust-neuwagen/ | o. D. | C | bis 25 % 1. Jahr; 34–36 % nach 3 Jahren (abweichend von Q3/Q4) |
| Q6 | Wertverlust Auto – autohero.com · https://www.autohero.com/de/beratung/kaufen/wertverlust-auto/ | o. D. | C | 1–2 % je 10.000 km; Restwert 3 J.: japanisch 55–65 %, deutsche Premium 50–60 % |
| Q7 | Wertverlust beim Pkw – autoscout24.at · https://www.autoscout24.at/informieren/ratgeber/auto-unterhalt/wertverlust-beim-pkw-hintergruende/ | o. D. | C | linear bis 150.000 km, danach steiler; 5–8 % p. a.; Schwellen 10/50/100 Tsd. km; Gegenposition Fairgarage |
| Q8 | Cars That Hold Their Value Study – iSeeCars (über ktla.com, moneytalksnews.com) · https://www.iseecars.com/cars-that-hold-their-value-study | 2026 (Daten 03/2025–02/2026, >950.000 Fahrzeuge) | B (**US**) | 5-Jahres-Verlust: Gesamt 41,8 %; Hybrid 35,4 %; BEV 57,2 %; Trucks bestes Segment; Porsche 718 9,6 %, 911 11,1 % |
| Q9 | AGPI Oktober – autoscout24.de · https://www.autoscout24.de/unternehmen/agpi/agpi-oktober-gegen-den-markttrend-preise-fuer-gebrauchte-elektroautos-steigen-weiter/ | Okt 2026 | B | Segmentpreise Okt 2026; Antriebspreise; Nachfrageveränderungen SUV −10,1 %, Oberklasse −11,9 % |
| Q10 | AGPI September – autoscout24.de · https://www.autoscout24.de/unternehmen/agpi/agpi-september-nachfrage-nach-gebrauchten-e-autos-steigt-deutlich-an/ | Sep 2026 | B | Oberklasse 57.656 €; SUV 32.198 €; Gesamt 26.879 €; BEV-Besitzumschreibungen +36,1 % |
| Q11 | Marktberichte Standtage – autoscout24.de / autohaus.de · https://www.autoscout24.de/unternehmen/daten/gebrauchtwagenmarkt-zeigt-sich-stabil-aber-nicht-sorgenfrei/ | 2025/2026 | B | Standzeit 55 Tage (Juni 2025), 56 Tage (Sep 2025/2026); seit Mai 2026 wieder steigend |
| Q12 | mobile.de-Analysen Standzeit – autohaus.de / promo.mobile.de · https://promo.mobile.de/sites/mq/wp-content/uploads/2025/02/mQ-Februar-2025-DE-Download.pdf | 2024/2025 | B | 60,2 Tage (Händlerinserate 2024); 102,5 Tage (+6,9 %) Anfang 2025; AutoScout24 Q4 2023: 101 Tage |
| Q13 | Gebrauchtwagen: Stillstand kostet Geld – autohaus.de · https://www.autohaus.de/nachrichten/gw-trends/gebrauchtwagen-stillstand-kostet-geld-3221430 | ca. 2022 | B (über A/DAT) | 25 €/Tag Standkosten; Risikobestand >90 Tage von 38 % auf 18 %; Zusammensetzung der Standkosten |
| Q14 | DAT-Barometer – autohaus.de · https://www.autohaus.de/nachrichten/autohandel/dat-barometer-autohaendler-blicken-skeptisch-aufs-zweite-halbjahr-3820719 | Juni 2026 | B (über A) | ~25 €/Pkw und Standtag (2026); abweichend 30 €/Tag (Vorjahr 23 €); Standzeiten Benziner 82 / Diesel 86 Tage; Historie 22–28 € |
| Q15 | Finanzkennzahlen: Händlerrendite sinkt erneut – autohaus.de · https://www.autohaus.de/nachrichten/autohandel/haendlerrendite-sinkt-erneut-3756836 | 2025/26 | B | Umsatzrendite vor Steuern von 1,6 % auf 1,1 % |
| Q16 | Große Autohändler: Mehr Umsatz, weniger Ertrag – autohaus.de · https://www.autohaus.de/nachrichten/autohandel/grosse-autohaendler-mehr-verkaeufe-mehr-umsatz-weniger-ertrag-3916941 | 2026 | B | Megadealer-Rendite 1,8 → 1,4 %; Markenhandel 1,0 % |
| Q17 | US Auto Dealer Landscape / Presidio-NCM, Haig Partners (über morningstar.com, digitaldealer.com) · https://www.morningstar.com/content/cs-assets/v3/assets/blt9415ea4cc4157833/blt5113f305f1c0e362/6a57a587a40cc2cdd8b6073d/US_Auto_Dealer_Landscape_Q2_2026.pdf | Q2 2026 | B (**US**) | Rohertrag je Gebrauchtwagen 1.409 $ (−10 %) bzw. 1.634 $ (−2 %); Q1 2025: 1.410 $ |
| Q18 | Tachomanipulation: carVertical / TÜV Nord+Carly / Polizei / Dekra / ADAC (über autohaus.de, web.de, carvertical.com, berliner-zeitung.de) · https://www.autohaus.de/nachrichten/gw-trends/risiko-modelle-im-gebrauchtwagenmarkt-audi-a8-am-haeufigsten-manipuliert-3772116 | 2025/26 | B/C | Quote 1,7–1,99 % (Stichprobe), 11,5 % (Diagnoseverdacht), ~30 % (Schätzung); Preiseffekt +49,3 % bzw. 36 %; Audi A8 am häufigsten |
| Q19 | Wertminderung / merkantiler Minderwert – bussgeldkatalog.org, verivox.de, autobild.de · https://www.bussgeldkatalog.org/wertminderung/ | o. D. | C | ~10 % der Reparaturkosten; Klassen 10–30/30–60/60–90 %; Bagatellgrenze; „unfallfrei“-Definition; Rechtsprechung uneinheitlich |
| Q20 | Farbe und Wertfaktoren – autobild.de / autohaus.de (mobile.de-Analyse) · https://www.autohaus.de/nachrichten/gw-trends/gebrauchtmarkt-silber-guenstiger-als-gruen-3459512 | o. D. | B | Silber −25 %, aber +16.500 km (Scheinkorrelation); Rot 25.909 € (−13 %); Stichprobe 1,2 bzw. 1,4 Mio.; DAT-Faktorenliste |
| Q21 | Zustandsnoten – autozeitung.de / tuvsud.com / classic-analytics.de / ADAC · https://classic-analytics.de/pdf/oldtimer-zustandsnoten.pdf | o. D. | B | Fünf-Noten-Schema (Classic Data), Definition Note 1 und 5; DAT nutzt „Zustand normal“, keine Notenskala |
| Q22 | Deutscher Oldtimer-Index (DOX, VDA) – zwischengas.com · https://www.zwischengas.com/de/news/Deutscher-Oldtimer-Index-DOX-steigt-um-1-85-Prozent-Inflation-vernichtet-Wertzuwachs.html | Stichtag 01.01.2025 | B (über A/VDA) | DOX 2.985 Punkte, +1,85 %; Inflation zehrt Zuwachs auf; keine Fortschreibung 2026 gefunden |
| Q23 | Zahl der Oldtimer erreicht Rekordwert – autohaus.de (KBA) · https://www.autohaus.de/nachrichten/autohersteller/zahl-der-oldtimer-erreicht-neuen-rekordwert-jede-menge-kulturgut-3775822 | Anfang 2026 | B (über A/KBA) | 923.538 historische Fahrzeuge, +4 %; abweichende Zählung 822.500 |
| Q24 | Youngtimer-Marktwerte (classic-analytics / Classic Data) – web.de, auto-motor-und-sport.de · https://www.auto-motor-und-sport.de/oldtimer/diese-6-youngtimer-haben-in-5-jahren-bis-zu-52-wert-verloren/ | Okt 2025–Okt 2026 | B/C | Suzuki Vitara Zustand 2: 7.500 → 5.900 € (−21,3 %); BMW „Barockengel“ −20 % seit 2019; Youngtimer bis −52 % in 5 J. |
| Q25 | DAT-Restwerte E-Autos – autohaus.de · https://www.autohaus.de/nachrichten/gw-trends/dat-spritpreise-machen-gebrauchte-e-autos-teurer-3909599 | 2026 | B (über A/DAT) | BEV-Restwert 49 % (Dez), 4 Monate in Folge steigend, +1,4 Pp Mai–Aug; Standtage 59 → 53; Förderung drückt Preise |
| Q26 | E-Autos mit bis zu 70 % Wertverlust – autobild.de · https://www.autobild.de/artikel/elektroauto-wertverlust-hoeher-als-beim-verbrenner-28587749.html | 2025/26 | C | Einzelmodelle bis −70 % nach 3 J.; Restwert-Gap ~6.400 € zum Verbrenner |
| Q27 | Stundenverrechnungssätze (GDV) – autohaus.de, auto-motor-und-sport.de · https://www.autohaus.de/nachrichten/schadenbusiness/autoreparaturen-teurer-denn-je-stundensatz-von-kfz-werkstaetten-erstmals-ueber-200-euro-3718337 | Erhebung 2024 | B (über A/GDV) | 202 €/h Mechanik, 220 €/h Lack; +50 % ggü. 2017 (anderswo +62 %); Pkw-Sachschaden ~4.600 €; ZDK zu E-Auto-Sätzen |
| Q28 | Gebrauchtwagengarantie – mobile.de Magazin, autobild.de, allianzdirect.de, vwfs.de · https://www.mobile.de/magazin/artikel/gebrauchtwagen-garantien-kosten-nutzen-51758 | o. D. | C | 150–400 €/Jahr (ADAC) bzw. 100–300 €; Beispiele 160–475 €; Deckel 2.500–10.000 €; SB 0/100/300/500 € |
| Q29 | Gebrauchtwagenkauf Mängelhaftung – finanztip.de · https://www.finanztip.de/kaufrecht/gebrauchtwagenkauf-maengelhaftung/ | o. D. | B | Gewährleistung grundsätzlich 2 Jahre, auf 1 Jahr verkürzbar; für den Käufer kostenlos |
| Q30 | Händlermarge und Verhandlungsspielraum – dasfinanzen.de, auto-motor-und-sport.de (ACE), autohaus.de · https://dasfinanzen.de/wie-viel-spielraum-hat-ein-autoverkaufer | o. D. / 2021 | C / B | Marge GW 10–20 %; Spielraum ~20 %; „bis 30 %“ (unglaubwürdig); ACE: kein fester Prozentsatz; jeder 4. Händler mit Preisfindungsproblemen |
| Q31 | Gebrauchtwagenverkauf: Händler oder privat? – autobild.de · https://www.autobild.de/artikel/gebrauchtwagenverkauf-haendler-oder-privat--8504551.html | o. D. | C | bei ~3.000-€-Fahrzeugen bietet der Händler oft nur ~50 % |
| Q32 | Autokauf verhandeln – allianzdirect.de · https://www.allianzdirect.de/kfz-versicherung/autokauf-verhandeln-ratgeber/ | o. D. | C | Barzahlungsrabatt bis 5 % |
| Q33 | Regionale Preisunterschiede – auto-motor-und-sport.de (AutoScout24-Daten) · https://www.auto-motor-und-sport.de/kompakt/gebrauchtwagenoft-zehn-prozent-sparpotenzial-bmw-einser-opel-astra-skoda-enyaq-vw-polo/ | 2026 | B | 2.000–4.000 € Spannweite je Modell; Enyaq NRW 27.870 € vs. BW 31.407 €; „oft zehn Prozent“; SUV in Hamburg teuer |
| Q34 | mobile.de „Golf-Index“ – autohaus.de · https://www.autohaus.de/nachrichten/gw-trends/mobile-de-golf-index-schnapper-im-norden-teurer-osten-3623175 | älter | B | Norden günstig, Osten teuer; Bayern 22.699 €, Berlin 22.417 €; Erklärung Kaufkraft/Dichte/Angebot |
| Q35 | Saisonalität – autohero.com, carvertical.com, kuechenfibel.de · https://www.autohero.com/de/beratung/kaufen/wann-gebrauchtwagen-kaufen/ | o. D. | C | Nov–Feb günstigste Zeit; Cabrio im Winter; SUV/Allrad im Hochsommer; Monats-/Quartalsende; Gegenposition März/April |
| Q36 | AGPI Österreich: Beim Alter kompromissbereit, beim Preis nicht – autoscout24.at · https://www.autoscout24.at/unternehmen/agpi/beim-alter-kompromissbereit-beim-preis-nicht/ | o. D. | B (**AT**) | ~3/4 aller Anfragen unter 25.000 €; deutlicher Nachfrageknick über 30.000 € |
| Q37 | Privater Gebrauchtwagenmarkt – autoscout24.de, mobiflip.de · https://www.autoscout24.de/unternehmen/daten/privater-gebrauchtwagenmarkt-daten-zeigen-preisvorteile-fuer-kaeufer-schnelle-abwicklung-fuer-verkaeufer/ | 2025/26 | B/C | Privatpreise +34 % seit 2021; Golf 3–5 J. privat 3× Anfragen; Golf privat ~8.600 €, 15 J., 157.000 km; Golf-Index 19.912 € |
| Q38 | Preisbewertung auf Autobörsen: KI mal Daumen – autohaus.de · https://www.autohaus.de/nachrichten/autohandel/ki-mal-daumen-3712100 | o. D. | B | Labels gegen Marktlage; mobile.de >2 Mio. Marktwerte täglich; **Schwellen werden nicht veröffentlicht** |
| Q39 | AutoScout24 Preisbewertung (Händlerportal) · https://www.autoscout24.de/haendlerportal/preislabels/ | o. D. | C (Anbieter) | fünf Labels „Sehr guter Preis“ bis „Hoher Preis“; Einstufung kann um eine Stufe springen |
| Q40 | Modelljahr-Preistabellen – autouncle.de · https://www.autouncle.de/de/gebrauchtwagen/VW/Transporter | 25.07.2026 u. o. D. | C | VW Transporter MJ 2021 ~24.000 €, MJ 2018 ~18.000 €, MJ 2026 ~45.600 €, −232 €/Monat; Ford Transit MJ 2023 ~26.700 €, MJ 2024 ~32.000 € |
| Q41 | Gebrauchtwagenmarkt 2025: über 6,5 Mio. Halterwechsel – autohaus.de (KBA) · https://www.autohaus.de/nachrichten/gw-trends/gebrauchtwagenmarkt-2025-mehr-als-6-5-millionen-halterwechsel-3753711 | 2025/26 | B (über A/KBA) | >6,5 Mio. Halterwechsel 2025; Jan–Nov ca. 6,0 Mio. (−0,1 %); Sep 2026 −5 % |
| Q42 | Kfz-Gewerbe Branchendaten / Autojahr 2025 – kfzgewerbe.de (ZDK), autohaus.de · https://www.kfzgewerbe.de/fileadmin/user_upload/Verband/Zahlen___Fakten/ZDK_Branchendaten_Kfz-Gewerbe_2025.pdf | 2025/26 | B (über A/ZDK) | Servicegeschäft >60 % des DB III; Umsatz leicht rückläufig; **Volltext nicht geprüft** |
| Q43 | Elektroautos legen im Gebrauchtwagenmarkt zu – mobiflip.de · https://www.mobiflip.de/elektroautos-legen-auch-im-gebrauchtwagenmarkt-zu/ | 1. Hj. 2026 | C | Medianalter 3,8 Jahre, Median 48.500 km (Datenquelle in der Meldung unklar) |
| Q44 | Gebrauchtwagenmarkt unter Druck: Bestände steigen, Preise sinken – autohaus.de · https://www.autohaus.de/nachrichten/gw-trends/ebrauchtwagenmarkt-unter-druck-bestaende-steigen-preise-sinken-3925325 | 2026 | B | Markt unter Vorjahresniveau; steigende Bestände, sinkende Preise |
| Q45 | Fahrzeugbewertung – motor.com.de · https://motor.com.de/ratgeber/fahrzeugbewertung | 2026 | C | Zustandsnote 1 bis +10 %, Note 5 bis −40 % (**einzige Quelle, unbestätigt**) |

---

## 7. Lücken und Ungeprüftes (ausdrücklich)

**Nicht belegbar in dieser Recherche – im Spiel als freier Parameter gebaut:**
1. **Rohertrag je Gebrauchtwagen in Deutschland** (Euro und Prozent). Nur US-Werte [Q17] und ein C-Richtwert 10–20 % [Q30].
2. **Preisstaffeln nach Standtagen** für den deutschen Markt; belegt ist nur die 90-Tage-Risikomarke [Q13]. Ebenso fehlt die **Elastizität Preis → Anfragen → Verkaufsdauer**.
3. **Inzahlungnahme-Abschlag** in Prozent und **durchschnittlich gewährter Verhandlungsnachlass** (nur Obergrenzen, teils widersprüchlich).
4. **Prozentschwellen der Preislabels** bei mobile.de und AutoScout24 (**bewusst nicht veröffentlicht** [Q38]).
5. **Restwerte je Segment in Deutschland jenseits von Jahr 5**; ebenso der **Durchschnittspreis gebrauchter Transporter/Nutzfahrzeuge** (nur Portaldaten einzelner Modelle [Q40]).
6. **Wertwirkung einzelner Ausstattungsmerkmale, der Vorbesitzerzahl und – isoliert – der Farbe.**
7. **Marktabschlag für deklarierte Unfallfahrzeuge** in Prozent (abzugrenzen vom merkantilen Minderwert) und die **Gewährleistungsrückstellung je Fahrzeug** beim Händler.
8. **Durchschnittliche Jahresfahrleistung Pkw Deutschland** (KBA-Zahl nicht gefunden) und **Aufbereitungskosten für den deutschen Markt** (nur ein Praxisbeispiel 400 € plus ein übersetzter US-Leitfaden).
9. **DOX-Stand 2026** (nur 2025 belegt [Q22]).

**Methodisch ungeprüft:**
- Keine Originalseite wurde selbst geöffnet; alle Angaben stammen aus Suchzusammenfassungen (Abschnitt 0, Punkt 1). Die Stichprobengrößen und Erhebungszeiträume hinter [Q8], [Q18], [Q20] und [Q37] wurden nicht geprüft.
- Die Zuordnung „Classic Data“ gegen „classic-analytics“ in [Q24] ist in den Quellen widersprüchlich; die ZDK-Branchendaten 2025 [Q42] existieren, ihr Inhalt wurde nicht gelesen.
- Österreichische Werte sind in Anker 13–15 und [Q36] als solche markiert und dürfen nicht als deutsche Zahlen gelten.

**Vorschlag für den nächsten Schritt (nicht Teil dieser Aufgabe):** Die Positionen 1, 2, 4 und 7 lassen sich mit einem gekauften DAT-Report 2026 und einer eigenen, einmaligen Auswertung öffentlicher Inserate (Alter/km/Preis je Segment) weitgehend schließen. Für das Spielmodell genügt bis dahin die Kalibrierung über Bot-Simulationen gegen die **belegten** Zielgrößen: 56 Tage Standzeit, 25 €/Tag Standkosten, 1,0–1,4 % Umsatzrendite.
