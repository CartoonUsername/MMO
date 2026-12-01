# R6 – Wettbewerber und deren Schwächen

**Zweck:** Belegte Antwort auf die Frage, was die Vorbilder falsch machen – als Grundlage für Abschnitt 14.1 des Konzepts („Was läuft in den Vorbildern falsch?") und für die Qualitätsziele in Abschnitt 10.
**Stand:** 2026-11-27. **Verfasser:** Claude (Recherche-Auftrag R6).
**Status:** Recherchebericht. Alle Spielparameter in Abschnitt 13 sind **Vorschlag (Claude)** und **Platzhalter**.

---

## 0. Wie dieses Dokument zu lesen ist

### 0.1 Sicherheitsstufen der Quellen

| Stufe | Bedeutung |
|---|---|
| **A** | Primärdaten: von mir selbst abgerufene Steam-Schnittstellen (Rezensionszahlen, Erfolgsquoten, Patchnotizen, Preise, Kategorien). Nachprüfbar, Rohdaten liegen im Repository. |
| **B** | Fachpresse, Datenbanken mit eigener Erhebung (z. B. gamepressure). |
| **C** | Einzelne Spielerstimmen, Forenbeiträge, Suchzusammenfassungen ohne Originalprüfung, Blogs. |

`[Q7]` verweist auf die Quellentabelle in Abschnitt 14. **(Schätzung)** heißt: von mir abgeleitet, nicht belegt. **(Platzhalter)** heißt: Spielzahl, die noch kalibriert werden muss.

### 0.2 Belegstärke der Befunde

Jeder Befund in den Abschnitten 7 bis 11 trägt eine Belegstärke. **stark** = eigene Steam-Primärdaten, große Stichprobe (n ≥ 1.000), über mehrere Spiele oder über die Zeit bestätigt. **mittel** = eigene Primärdaten mit kleiner Stichprobe (n = 50–1.000), oder Primärdaten plus eine unabhängige Bestätigung. **schwach** = einzelne Spielerstimmen, eine einzige Suchzusammenfassung, oder eine Beobachtung des Inhabers ohne Gegenprobe – **nicht als Tatsache behandeln**.

### 0.3 Ehrliche Einschränkungen dieser Recherche (bitte zuerst lesen)

Diese Punkte entscheiden darüber, wie belastbar der Bericht ist. Sie sind wichtiger als jede einzelne Zahl darin.

1. **Rezensionstexte waren NICHT abrufbar.** Der in der Aufgabe genannte Endpunkt `store.steampowered.com/appreviews/<ID>` antwortet in dieser Umgebung **durchgängig mit HTTP 302** auf die Steam-Startseite – mit Browser-Header (`Mozilla/5.0`), mit vollständigem Chrome-Header-Satz, mit `Referer` und `X-Requested-With`, mit Alterskontroll-Cookies, mit URL-kodiertem Cursor (`%2A`), mit und ohne Schrägstrich am Ende, über HTTP und HTTPS. Die Gegenprobe mit **AppID 440 (Team Fortress 2)** und **2670630** ergibt ebenfalls 302 – der Endpunkt ist also generell gesperrt, nicht spielbezogen. Der Pfad `/api/appreviews/` antwortet mit `HTTP 403 {"success":false,"error":"access denied"}`. Kontrollabrufe auf `appdetails` und `appreviewhistogram` liefern im selben Durchgang **HTTP 200**, es lag also nicht an Netz oder Kennung. Nachprüfbares Protokoll: `/home/user/MMO/Autohaus/benchmark/rezensionen/_sperrprobe.json` [Q11]. (Zur Vorsicht beim Nachprüfen: Programmbibliotheken folgen Weiterleitungen standardmäßig und melden dann **200** mit der Startseite im Rumpf. Ein erster Probelauf von mir hatte genau diesen Fehler; das gespeicherte Protokoll folgt Weiterleitungen bewusst nicht.) **Die geforderte thematische Auswertung von mindestens 200 negativen und 200 positiven Rezensionstexten war damit unmöglich.** Es wurde kein einziger Rezensionstext ausgewertet.
2. **`steamcommunity.com` ist ebenfalls gesperrt**, für `curl` wie für das Abrufwerkzeug (`getaddrinfo ENOTFOUND`). Damit fiel auch der zweite Weg zu Rezensionstexten weg.
3. **Nur 2 von mindestens 12 geforderten Websuchen konnten ausgeführt werden.** Das Suchbudget dieses Arbeitslaufs (200 Anfragen, geteilt mit allen parallel laufenden Rechercheaufträgen) war nach der zweiten Anfrage erschöpft. Beide ausgeführten Anfragen liefen im Modus `extended` und betrafen Car For Sale Simulator. **Für alle anderen Spiele fehlt die qualitative Außensicht vollständig.** Die Methodik-Vorgabe des Auftrags ist damit nicht erfüllt; das ist eine Lücke, keine Interpretation.
4. **Was stattdessen erhoben wurde, ist belastbarer als Suchzusammenfassungen, aber anders.** Drei Steam-Schnittstellen waren erreichbar und wurden für **33 AppIDs** vollständig ausgewertet (Rohdaten: `/home/user/MMO/Autohaus/benchmark/rezensionen/`, 4,0 MB, 33 Dateien):
   - `appdetails` – Preis, Veröffentlichung, Entwickler, DLC-Liste, Kategorien, Sprachen, Mindestanforderungen,
   - `appreviewhistogram` – **positive und negative Rezensionen je Monat über die gesamte Lebensdauer** (das ist der Kern dieses Berichts),
   - `ISteamNews/GetNewsForApp` – vollständige Ankündigungs- und Patchhistorie,
   - `GetGlobalAchievementPercentagesForApp` – Anteil der Spieler, die jeden Erfolg erreicht haben.
5. **Die Monatsquoten ersetzen die Textauswertung nur teilweise.** Sie zeigen **wann** und **wie stark** die Stimmung kippt, und die Patchnotizen zeigen **was der Entwickler danach reparierte**. Sie zeigen **nicht**, was Spieler in eigenen Worten bemängeln. Wo dieser Bericht ein *Warum* nennt, ist es entweder aus der zeitlichen Kopplung erschlossen (dann steht „(Schätzung)" oder Belegstärke *mittel*) oder aus den zwei Websuchen (Belegstärke *schwach*).
6. **Methodischer Hinweis zur Rezensionssumme:** Die Summe der Monatsrollups liegt bei allen 19 prüfbaren Spielen **2,5 % bis 10,7 % über** Steams eigener Gesamtzahl (`recommendations.total`), im Median ca. +5,4 %. Ursache vermutlich: Steam zählt abgezogene, themenfremde und über Gratis-Schlüssel erzeugte Rezensionen nicht mit (Schätzung). Die Abweichung ist in der Richtung konsistent, deshalb bleiben **Vergleiche und Quoten gültig**; absolute Zahlen in diesem Bericht sind als „Histogrammsumme" zu lesen und können um ca. 5 % über der auf der Steam-Seite angezeigten Zahl liegen.
7. **Das Feld `recent` im Histogramm überlappt die letzten Monatsrollups** (Tagesdaten der letzten 30 Tage). Alle Zahlen hier stammen ausschließlich aus `rollups`, um Doppelzählung zu vermeiden. Ein erster Auswertungsdurchgang hatte diesen Fehler; er ist korrigiert.
8. **Keine Verkaufszahlen, keine Spielerzahlen.** SteamSpy, SteamDB und vergleichbare Dienste sind gesperrt. Rezensionszahlen sind hier der einzige Erfolgsmaßstab. Die gängige Faustregel „Verkäufe ≈ Rezensionen × 30 bis × 80" wurde **nicht** angewandt, weil sie für dieses Genre nicht belegt ist.
9. **Auswertungsskripte** liegen im Scratchpad: `sammle_r6.py` (Erhebung), `auswerten_r6.py` (Grundauswertung), `tiefer_r6.py` (Tiefenauswertung), jeweils unter `/tmp/claude-0/-home-user-MMO/14c4740b-6fa9-55dd-93ea-af9a505e1284/scratchpad/`. Nur Standardbibliothek, wiederholbar.

---

## 1. Erhebungsumfang

**33 AppIDs**, davon 28 Spiele und 5 DLC. Abrufdatum durchgehend 2026-11-27.

| Gruppe | Spiele | Zweck |
|---|---|---|
| **Autohandel** | Car For Sale Simulator, Car For Sale Together, Car Dealership Simulator 1 + 2, Used Car Dealer Simulator, Car Trader Simulator, Auto Dealership Tycoon, Motorcycle For Sale Simulator | direkte Konkurrenz |
| **Werkstatt / Auto** | Car Mechanic Simulator 2018 + 2021, Car Detailing Simulator, Junkyard Simulator, Junkyard Builder, Biker Garage, Car Tuning Garage Simulator, My Summer Car, Motor Town | angrenzend, teils Qualitätsvorbild |
| **Laden / Handel** | Supermarket Simulator, Supermarket Together, TCG Card Shop Simulator, Gas Station Simulator, Pawn Shop Simulator, Fish Shop Simulator, Internet Cafe Simulator 2, Metawork – Antique Shop Simulator | gleiche Spielschleife, anderes Thema |
| **Qualitätsvergleich** | PowerWash Simulator, House Flipper 1 + 2 | was „sehr gut bewertet" in diesem Marktsegment bedeutet |

Damit sind die in der Aufgabe geforderten „mindestens 8 weitere" Spiele mit 27 weiteren Titeln deutlich übererfüllt; die Kategorien Pfandleiher und Antiquitäten sind mit je einem Titel vertreten (beide sehr kleine Stichprobe).

---

## 2. Überblick: alle erhobenen Spiele

Alle Zahlen Stufe **A** (eigener Abruf, 2026-11-27). `Rez.ges` = Histogrammsumme aller Sprachen über die gesamte Lebensdauer. `pos%` = Anteil positiver Rezensionen.

### 2.1 Gruppe Autohandel – die direkte Konkurrenz

| Spiel | AppID | Preis | Veröffentlicht | Rez.ges | negativ | pos% | DLC | Entwickler |
|---|---|---|---|---|---|---|---|---|
| **Car For Sale Simulator** | 2248760 | 16,49 € | 01.11.2024 (EA ab 18.05.2023) | 21.900 | 4.687 | **78,6 %** | 5 | Red Axe Games |
| Car Dealership Simulator 2 | 3616550 | 14,79 € | 26.09.2025 (Early Access) | 2.592 | 800 | **69,1 %** | 0 | Quadfix Games |
| Car Dealership Simulator | 2141690 | 9,75 € | 09.05.2023 | 1.920 | 535 | **72,1 %** | 0 | Quadfix Games |
| Car Trader Simulator | 689980 | 9,75 € | 04.11.2020 | 499 | 138 | **72,3 %** | 0 | – |
| Auto Dealership Tycoon | 393920 | k. A. | k. A. (2015) | 182 | 91 | **50,0 %** | 0 | – |
| Motorcycle For Sale Simulator | 3721530 | 7,79 € | 12.11.2026 | 80 | 14 | **82,5 %** | 0 | UNIQ Games |
| Car For Sale Together | 3765640 | k. A. | angekündigt 2027 | – | – | – | 0 | Red Core Interactive |
| Used Car Dealer Simulator | 4763810 | k. A. | angekündigt 2027 | – | – | – | 1 | Lotwise Games |

**Der zentrale Befund steht schon hier:** Kein einziges Autohandels-Spiel erreicht 83 % positive Rezensionen. Der Marktführer liegt bei 78,6 %, der Zweitgrößte bei 69,1 %.

### 2.2 Gruppe Werkstatt und Auto

| Spiel | AppID | Preis | Veröffentlicht | Rez.ges | negativ | pos% | DLC |
|---|---|---|---|---|---|---|---|
| My Summer Car | 516750 | 14,99 € | 08.01.2025 (EA ab 2016) | 118.464 | 7.419 | **93,7 %** | 0 |
| Car Mechanic Simulator 2018 | 645630 | 19,50 € | 28.07.2017 | 51.418 | 4.578 | **91,1 %** | 21 |
| Car Mechanic Simulator 2021 | 1190000 | 24,50 € | 11.08.2021 | 39.473 | 1.878 | **95,2 %** | 21 |
| Motor Town: Behind The Wheel | 1369670 | 19,50 € | 17.12.2021 | 9.620 | 682 | **92,9 %** | 0 |
| Junkyard Simulator | 671970 | 19,50 € | 13.10.2021 (EA) | 2.334 | 996 | **57,3 %** | 0 |
| Car Detailing Simulator | 1433570 | 13,29 € | 13.04.2022 | 1.216 | 311 | **74,4 %** | 2 |
| Biker Garage: Mechanic Simulator | 989770 | 20,99 € | 28.11.2019 | 495 | 174 | **64,8 %** | 5 |
| Junkyard Builder | 3339330 | 14,79 € | 08.04.2026 | 245 | 90 | **63,3 %** | 0 |
| Car Tuning Garage Simulator | 3700840 | 5,19 € | 06.08.2025 | 6 | 1 | 83,3 % (n=6) | 0 |

### 2.3 Gruppe Laden und Handel

| Spiel | AppID | Preis | Veröffentlicht | Rez.ges | negativ | pos% | DLC |
|---|---|---|---|---|---|---|---|
| Supermarket Together | 2709570 | kostenlos | 09.08.2024 | 108.069 | 6.519 | **94,0 %** | 1 |
| Supermarket Simulator | 2670630 | 19,99 € | 19.06.2025 (EA ab 02.2024) | 83.580 | 7.009 | **91,6 %** | 6 |
| TCG Card Shop Simulator | 3070070 | 20,49 € | 14.09.2026 (EA ab 09.2024) | 51.714 | 2.114 | **95,9 %** | 0 |
| Gas Station Simulator | 1149620 | 19,50 € | 15.09.2021 | 25.756 | 3.514 | **86,4 %** | 7 |
| Internet Cafe Simulator 2 | 1563180 | 19,50 € | 07.01.2022 | 13.710 | 3.635 | **73,5 %** | 0 |
| Fish Shop Simulator | 3298720 | 11,79 € | 01.04.2025 | 43 | 14 | 67,4 % (n=43) | 0 |
| Metawork – Antique Shop Simulator | 3796630 | 12,79 € | 16.08.2025 (EA) | 12 | 9 | 25,0 % (n=12) | 0 |
| Pawn Shop Simulator | 1904360 | k. A. | unveröffentlicht | – | – | – | 1 |

### 2.4 Gruppe Qualitätsvergleich

| Spiel | AppID | Preis | Veröffentlicht | Rez.ges | negativ | pos% | DLC |
|---|---|---|---|---|---|---|---|
| House Flipper | 613100 | 24,50 € | 17.05.2018 | 100.174 | 6.475 | **93,5 %** | 10 |
| PowerWash Simulator | 1290000 | 24,99 € | 14.07.2022 | 53.975 | 1.912 | **96,5 %** | 15 |
| House Flipper 2 | 1190970 | 37,49 € | 14.12.2023 | 17.904 | 2.605 | **85,5 %** | 5 |

---

## 3. Der Qualitätsgraben – der wichtigste Einzelbefund

Gruppenmittel, gewichtet nach Rezensionszahl, nur Spiele mit n ≥ 50 (Stufe **A**):

| Gruppe | Spiele | Rezensionen gesamt | gewichtet pos% | Median je Spiel | Spanne |
|---|---|---|---|---|---|
| **Autohandel** | 6 | **27.173** | **76,9 %** | **72,2 %** | 50,0 – 82,5 % |
| Werkstatt / Auto | 8 | 223.265 | 92,8 % | 82,8 % | 57,3 – 95,2 % |
| Laden / Handel | 5 | 282.829 | 91,9 % | 91,6 % | 73,5 – 95,9 % |
| Qualitätsvergleich | 3 | 172.053 | 93,6 % | 93,5 % | 85,5 – 96,5 % |

**Lesart, und das ist die Geschäftsgrundlage für „Autohaus":**

- Die **Spielschleife ist dieselbe** wie bei den Ladensimulationen (einkaufen, auszeichnen, verkaufen, ausbauen, Personal). Supermarket Simulator und TCG Card Shop Simulator beweisen, dass diese Schleife **91 bis 96 %** Zustimmung und **50.000 bis 108.000 Rezensionen** tragen kann.
- Die **Autohandels-Gruppe erreicht nur 76,9 %** und zusammen **27.173 Rezensionen** – also etwa ein Zehntel des Ladensegments, obwohl das Thema Auto populärer ist.
- Der Abstand von **rund 15 Prozentpunkten** zwischen gleicher Schleife mit Supermarkt und gleicher Schleife mit Autos ist **nicht durch das Thema erklärbar**. Er ist Ausführungsqualität.
- **Es gibt im Autohandel keinen qualitativen Marktführer.** Die Lücke „gut gemachte Autohändler-Simulation" ist messbar offen. Das ist die direkte Bestätigung von Konzept-Abschnitt 16 („Markt voll, Klone") mit einer wichtigen Korrektur: Der Markt ist **mengenmäßig** voll, **qualitativ** aber leer.

**Belegstärke: stark.** 6 Spiele, 27.173 Rezensionen gegen 13 Spiele, 678.147 Rezensionen; Richtung über alle Einzelspiele konsistent.

**Gegenprobe und Vorbehalt:** Die Gruppenzuordnung habe ich selbst vorgenommen; ein anderer Zuschnitt (z. B. Motor Town zum Autohandel) verschiebt die Gruppenmittel um einige Prozentpunkte. Der Befund „kein Autohandels-Spiel über 83 %" ist davon **nicht** betroffen, weil er auf Einzelspielen beruht.

---

## 4. Car For Sale Simulator im Detail

### 4.1 Stammdaten

| Merkmal | Wert | Quelle |
|---|---|---|
| Entwickler | Red Axe Games | [Q1] |
| Preis | 16,49 € | [Q1] |
| Early Access | 18.05.2023 bis 31.10.2024 | [Q3] |
| Version 1.0 | 01.11.2024 | [Q1], [Q4] |
| Rezensionen | 21.900 (Histogramm) / 20.552 (Steam-Zählung) | [Q1], [Q3] |
| pos% gesamt | 78,6 % | [Q3] |
| DLC | 5 (4 veröffentlicht, 1 angekündigt) | [Q1] |
| Erfolge | 57 | [Q5] |
| Genres | Indie, Simulation | [Q1] |
| Mindestanforderung | i5-2500, 8 GB RAM | [Q1] |
| Sprachen | 20+ einschließlich Deutsch, **keine Vollaudio-Kennzeichnung** | [Q1] |
| Ankündigungen | 131 (01.2023 bis 08.2026) | [Q4] |

### 4.2 Der Bruch zum 1.0-Release – harter Beleg

Dies ist der am besten belegte Einzelbefund des gesamten Berichts.

| Zeitraum | Rezensionen | pos% | Monatsmedian | Spanne der Monate |
|---|---|---|---|---|
| **Early Access 05/2023 – 10/2024** | 14.564 | **85,9 %** | 82,3 % | 75,9 – 95,5 % |
| **Ab Version 1.0 11/2024 – 11/2026** | 7.336 | **64,0 %** | 67,3 % | 49,6 – 87,4 % |

Die Monate um den Umbruch:

| Monat | pos% | n | Ereignis |
|---|---|---|---|
| 2024-07 | 82,9 % | 421 | |
| 2024-08 | 79,5 % | 312 | |
| 2024-09 | 75,9 % | 303 | 16.09. „DevLog 6 – Full Access Announcement" |
| 2024-10 | 81,6 % | 256 | |
| **2024-11** | **55,6 %** | **1.517** | **01.11. Version 1.0**; 04.11. HotFix; 12.11. BugFix |
| 2024-12 | 67,3 % | 621 | |
| 2025-01 | 53,1 % | 490 | 02.01. Autodieb-System; 06./17./31.01. HotFix; 24.01. „Optimization & Bug Fix" |
| 2025-02 | 67,0 % | 285 | |
| 2025-03 | 64,1 % | 343 | |

**Was die Zahlen zeigen:** Die Zustimmung bricht im Release-Monat um **26 Prozentpunkte** ein (81,6 → 55,6 %), bei gleichzeitig **sechsfachem Rezensionsaufkommen** (256 → 1.517). Das ist die typische Signatur eines missglückten Übergangs von Early Access zu 1.0. **Das Spiel hat sich bis heute, zwei Jahre später, nicht erholt:** der Median der Monate ab 1.0 liegt bei 67,3 % gegenüber 82,3 % vorher. Die schlechtesten Monate überhaupt liegen alle nach dem Release: 2025-05 mit 50 % (n=230), 2026-03 mit 52 % (n=371), 2025-01 mit 53 % (n=490).

**Belegstärke: stark** (n = 21.900, klare zeitliche Kopplung an ein datiertes Ereignis).

**Was die Zahlen NICHT zeigen:** warum. Dafür nur zwei Suchbelege (Stufe C, Belegstärke schwach): Spieler berichten im offiziellen Ankündigungsbeitrag zum 1.0 innerhalb von Stunden, Entwickler hätten „das Spiel ruiniert", die neue Karte sehe gut aus, aber „einige Hauptfunktionen" seien „super fehlerhaft" geworden [Q6]. Ein Forenthema „Update '1.0' broke the build system" berichtet, **bestehende Büro-Layouts seien verloren** gegangen und Fundamente ließen sich nach dem Wiederaufbau nicht mehr auf den Baubereichen ausrichten – „barely playable anymore" [Q7]. Das passt zur Richtung der Zahlen, ist aber eine Handvoll Einzelstimmen, keine Auszählung.

**Wichtig für die Einordnung:** Der Inhaber hat das Spiel also mit hoher Wahrscheinlichkeit **in seinem schlechtesten Zustand** erlebt, nicht in dem, der die 20.000 Rezensionen überwiegend erzeugt hat.

### 4.3 Vergleich: so geht ein 1.0-Release richtig

TCG Card Shop Simulator verließ Early Access am **14.09.2026** – dieselbe Art Übergang, zwei Jahre später, anderes Ergebnis:

| Spiel | Monat vor 1.0 | 1.0-Monat | 2 Monate danach | Einbruch | Erholung |
|---|---|---|---|---|---|
| **Car For Sale Simulator** | 81,6 % (10/2024) | **55,6 %** (11/2024) | 53,1 % (01/2025) | **−26 Pp.** | **keine** (Median 67 % über 24 Monate) |
| **TCG Card Shop Simulator** | 94,1 % (08/2026) | **87,0 %** (09/2026) | 97,6 % (11/2026) | −7 Pp. | **vollständig in 2 Monaten** |

TCG veröffentlichte zum 1.0 zusätzlich eine **„1.0 Update FAQ"** am selben Tag wie das Update [Q8] und einen Inhalts-Nachschlag („Ghostly Halloween Update 1.03") sechs Wochen später; der Monat danach ist mit 1.932 Rezensionen bei 97,6 % der beste seit zwei Jahren.

**Folgerung (Belegstärke mittel, 2 Fälle):** Der 1.0-Übergang ist der gefährlichste Moment im Leben einer solchen Simulation. Entscheidend scheint nicht die Menge neuer Inhalte zu sein, sondern **ob bestehende Spielstände und Bauwerke den Übergang überleben** und ob der Entwickler die Änderungen vorab erklärt.

### 4.4 Der Erfolgs-Trichter – wo die Spieler aussteigen

Anteil aller Spieler mit Erfolgsstatistik, die den jeweiligen Erfolg erreicht haben (Stufe **A**, [Q5]). Die Erfolgsnamen sind sprechend, deshalb lesbar als Trichter:

| Rang | Erfolg | Anteil | Deutung |
|---|---|---|---|
| 1 | `fraud` | **88,4 %** | **Betrug ist der häufigste Erfolg des Spiels** |
| 2 | `buycar_1` | 87,9 % | erstes Auto gekauft |
| 3 | `sellcar_1` | **82,4 %** | erstes Auto verkauft – Kernschleife einmal geschlossen |
| 4 | `repaircar_1` | 80,0 % | erste Reparatur |
| 5 | `bargain_1` | 75,8 % | erste Verhandlung |
| 7 | `paintcar_1` | 69,9 % | erste Lackierung |
| 9 | `buycar_10` | 63,8 % | zehntes Auto gekauft |
| 11 | `sellcar_10` | 61,5 % | zehntes Auto verkauft |
| 15 | `hireEmployee` | 58,0 % | erster Mitarbeiter |
| 21 | `expertise_1` | 47,7 % | erstes Gutachten |
| 24 | `buyahouse` | 46,1 % | Haus gekauft (Privatleben!) |
| 35 | `buycar_100` | 30,5 % | hundertstes Auto |
| 37 | `sellcar_100` | 28,6 % | hundertster Verkauf |
| 39 | `auction_1PutCar` | **20,8 %** | **erstes Auto in die Auktion gestellt** |
| 46 | `busted` | 10,5 % | erwischt worden |
| 50 | `stole_1car` | 6,8 % | Auto gestohlen |
| 57 | `stole_10car` | 0,9 % | – |

Trichterstufen: 18 von 57 Erfolgen erreichen ≥ 50 % der Spieler, 38 von 57 ≥ 25 %, 50 von 57 ≥ 5 %.

**Drei Befunde daraus:**

1. **17,6 % der Spieler schließen die Kernschleife nie einmal.** `sellcar_1` steht bei 82,4 % – fast jeder sechste Käufer verkauft nie ein einziges Auto. Zum Vergleich: Supermarket Simulator erreicht mit `50_CHECKOUTS` **91,5 %**, also 50 abgewickelte Kassiervorgänge bei mehr Spielern, als CFSS für einen einzigen Verkauf erreicht. **Belegstärke: stark.**
2. **Die Haltequote vom ersten zum zehnten Mal liegt bei 73–75 %** (`buycar_1` → `buycar_10`: 73 %; `sellcar_1` → `sellcar_10`: 75 %). Supermarket Simulator hält von 50 auf 100 Kassiervorgänge **96 %**. Das heißt: CFSS verliert ein Viertel der Spieler zwischen dem ersten und dem zehnten Durchlauf der Kernschleife – also genau in der Phase, in der laut der Aufnahme des Inhabers die Stimmung kippt (Minute 12). **Belegstärke: stark** für die Quote, **mittel** für die Verknüpfung mit Minute 12.
3. **`fraud` mit 88,4 % ist der häufigste Erfolg überhaupt** – häufiger als „erstes Auto gekauft". Betrug ist im Spiel also nicht ein riskanter Nebenweg, sondern der Normalfall und offenbar unmittelbar am Anfang erreichbar. **Für „Autohaus" ist das eine Warnung**: Konzept-Abschnitt 6.5 will „Grauzone erlaubt, aber mit Risiko". Bei CFSS ist das Risiko erkennbar zu klein – `busted` erreichen nur 10,5 %, also etwa jeder achte der 88,4 %, die betrügen. **Belegstärke: stark** für die Zahlen, **mittel** für die Deutung „Risiko zu klein" (die Erfolge sagen nichts über die Höhe der Strafe).

**Kalibrierung des Inhabers:** Mit **41 von 57 Erfolgen** bei 62,8 Stunden liegt der Inhaber unterhalb der Seltenheitsgrenze von ca. **17,8 %** (der 41.-häufigste Erfolg ist `paintcar_50` mit 17,8 %). Der Median aller 57 Erfolge liegt bei 41,1 %. **Der Inhaber gehört damit zu einer kleinen Spitzengruppe der Spielerschaft.** Seine 10 „nervt"-Marker sind deshalb besonders wertvoll (er kennt das Spiel gründlich), aber sie beschreiben **nicht** das Erleben der Mehrheit, die nach wenigen Stunden aufhört. Beide Blickwinkel müssen getrennt bleiben.

### 4.5 Was der Entwickler selbst reparierte – Patchnotizen-Themen

Anteil der 131 Ankündigungen, die das jeweilige Thema erwähnen (Stufe **A**, [Q4]). **Lesart: Ein hoher Wert belegt, dass das Thema ein Problem WAR, nicht wie viele Spieler es bemerkt haben.**

| Thema | Anteil der Ankündigungen |
|---|---|
| Fehler allgemein (`bug`, `fix`, `issue`) | **63 %** (83 von 131) |
| Absturz / Stabilität (`crash`, `freeze`) | **36 %** (47) |
| Fahrzeuge / neue Inhalte | 24 % (31) |
| Wirtschaft / Preise / Balance | **21 %** (28) |
| Leistung / Ruckeln (`fps`, `optimization`, `stutter`, `lag`) | **20 %** (26) |
| Benutzeroberfläche | 17 % (22) |
| KI / Kunden | 12 % (16) |
| Übersetzung / Sprache | 8 % (10) |
| Mehrspieler / Netzwerk | 8 % (10) |
| Spielstand / Speichern | 4 % (5) |

**Deutung:** Fast zwei Drittel aller Mitteilungen dieses Entwicklers über dreieinhalb Jahre drehen sich um Fehlerbehebung, über ein Drittel um Abstürze, ein Fünftel um Leistung. Das stützt die Beobachtung des Inhabers („Spiel ruckelte") und die Suchzusammenfassung („freezing, crashes, black screens, lag; poorly optimized, auch auf starken PCs") [Q2] aus zwei unabhängigen Richtungen. **Belegstärke: stark** für „Stabilität und Leistung waren über die gesamte Laufzeit ein Dauerproblem".

Zum Vergleich Car Dealership Simulator 2 (26 Ankündigungen): Fahrzeuge/Inhalte **73 %**, Fehler 58 %, KI/Kunden 42 %, Wirtschaft 35 %, Leistung 31 %. Supermarket Simulator (88 Ankündigungen): KI/Kunden 40 %, Absturz 34 %, Wirtschaft 34 %, Benutzeroberfläche 26 %, Leistung 23 %, Spielstand 23 %, Übersetzung 19 %, Mehrspieler 22 %.

### 4.6 DLC- und Update-Politik

| DLC | AppID | Preis | Veröffentlicht | Rez. | pos% |
|---|---|---|---|---|---|
| Super Sports DLC | 2679810 | 2,99 € | 23.10.2025 | 60 | 76,7 % |
| PickUp & SUV | 3400430 | 2,99 € | 10.12.2025 | 20 | 57,1 % |
| Japanese Pack | 3400450 | 3,15 € | 24.04.2026 | 22 | 90,0 % |
| Classic Pack | 3400460 | 3,15 € | 09.09.2026 | 11 | **16,7 %** |
| Commercial Vehicles | 5368550 | k. A. | angekündigt | – | – |

**Basispreis 16,49 € + 12,28 € DLC = 28,77 € für den vollen Umfang**, ein fünftes Paket noch unbepreist. Alle vier DLC sind Fahrzeugpakete, erschienen in einem Fenster von elf Monaten (10/2025 bis 09/2026) – also **ein Jahr nach dem 1.0-Release**, mitten in der Phase der schlechten Bewertungen.

Die DLC-Bewertungen sind **durchweg schlechter als das Hauptspiel** (78,6 %), zwei davon deutlich (57,1 % und 16,7 %). **Belegstärke: schwach bis mittel** – die Stichproben sind mit n = 11 bis 60 sehr klein, aber die Richtung ist bei 3 von 4 DLC gleich.

Dazu passt eine Einzelstimme aus der Suche, die „ads all over this game for the dev's other projects" und „built-in ads for DLC" bemängelt [Q2] (Stufe C, Belegstärke schwach). Teilweise stützen lässt sich das aus den Ankündigungstiteln: Red Axe Games bewarb in den eigenen Kanälen des Spiels mehrfach andere eigene Titel – „Steam Next Fest – Drive Thru Simulator / Grimstone Survivors" (18.10.2024), „Motorcycle For Sale Simulator – Demo Out Now!" (13.10.2025), „Car For Sale Together – Coming Very Soon!" (04.03.2026). **Belegstärke: mittel** für die Querbewerbung selbst, **schwach** für Werbung im Spiel.

**Die Serienstrategie ist erkennbar:** ein Erfolg, dann vier Fahrzeug-DLC, ein eigenständiges Motorrad-Spiel (7,79 €), ein Mehrspieler-Nachfolger unter neuem Studionamen (Red Core Interactive). Für „Autohaus" bestätigt das Konzept-Abschnitt 12 (Einmalkauf, kostenlose große Updates) als echtes Unterscheidungsmerkmal.

---

## 5. Die übrigen Autohandels-Spiele

**Car Dealership Simulator (2141690, Quadfix Games, 09.05.2023, 9,75 €, 72,1 %, n=1.920).** Stetiger Verfall statt Einbruch: Monatsmedian 80,9 %, aber die Reihe fällt von 86 % (09/2022) über 65 % (01/2023) auf 25–50 % in den Monaten 2026 (allerdings n < 10, nicht belastbar). Der schlechteste belastbare Monat ist 05/2023 mit 55 % (n=106) – der Monat der Vollveröffentlichung („Car Dealership Simulator 1.2 Full Released"). **Nur 16 Ankündigungen in drei Jahren**, die letzten beiden bewerben den Nachfolger. Nur **12 Erfolge**; die ersten zwei erreichen 84,6 % / 84,1 %, der dritte 68,5 %, danach fällt es auf 41 %. **Sprachen: nur Englisch und Türkisch** – kein Deutsch. **Befund (mittel):** Das Spiel wurde nach einem Jahr inhaltlich aufgegeben und durch einen Nachfolger ersetzt.

**Car Dealership Simulator 2 (3616550, 26.09.2025, 14,79 €, 69,1 %, n=2.592).** Seit 14 Monaten in Early Access, **sehr fleißiger Takt** (26 Ankündigungen, Versionen 0.9.1 bis 0.9.5, Auktionssystem als Schwerpunkt 08–09/2026), Patchnotizen-Themen: Inhalte 73 %, KI/Kunden 42 %, Wirtschaft 35 %. **Trotzdem bleibt die Zustimmung bei 67,2 % Median und erreicht keinen einzigen Monat über 80 %.** Schlechteste Monate 12/2025 (60 %, n=213) und 09/2025 (62 %, n=149). **Befund (stark):** Fleißige Updates allein heben die Bewertung nicht. Das Spiel hat **keine** Komfort- oder Qualitätsmerkmale bei Steam eingetragen (kein Steam Cloud, keine Controllerunterstützung, kein Mehrspieler) – es ist das kargste Angebot der ganzen Erhebung.

**Car Trader Simulator (689980, 04.11.2020, 9,75 €, 72,3 %, n=499).** 123 Ankündigungen, aber die Titel bewerben überwiegend fremde Spiele und Bündel desselben Publishers („Donut Trader", „Paleontology Simulator", „Builder Simulator"). Letzte Mitteilung 06/2022. **Befund (mittel):** aufgegeben; Beispiel für Publisher-Querbewerbung als Ersatz für Pflege.

**Auto Dealership Tycoon (393920, 2015, 50,0 %, n=182).** Das schlechteste Ergebnis der Erhebung, letzte sinnvolle Mitteilung 2018. Historischer Beleg dafür, dass das Thema seit über zehn Jahren versucht wird.

**Motorcycle For Sale Simulator (3721530, UNIQ Games, 12.11.2026, 7,79 €, 82,5 %, n=80).** Erst zwei Wochen alt, deshalb **nicht belastbar**, aber mit 82,5 % der beste Wert der Gruppe. Auffällig: **8 Entwicklertagebücher vor dem Start** und **drei Updates in den ersten zwei Wochen** („Update 1: Bus Stops, Buyer Types, mph and 4 Fixes", „Update 2: MotoBank, Shelf Stocker, Horn and 1 Fix", „Update 3: Kawasagi R2H and 3 Fixes"). Einziges Spiel der Gruppe mit **Steam-Bestenlisten**. **Befund (schwach, n=80):** Vorab-Kommunikation plus sofortige kleine Updates scheinen dem Start zu helfen; zur Bestätigung in drei Monaten nachsehen.

**Car For Sale Together (3765640, Red Core Interactive, angekündigt 2027).** Der Mehrspieler-Nachfolger. Nur 6 Ankündigungen seit 03/2026, davon 4 Entwicklertagebücher. **Mindestanforderung RTX 20xx und Ryzen 5 5600** – deutlich höher als beim Vorgänger (i5-2500), was zur Leistungskritik passt. Hat **volle Controllerunterstützung** und Online-Koop eingetragen, aber **kein Steam Cloud**.

**Used Car Dealer Simulator (4763810, Lotwise Games, 2027).** Noch unveröffentlicht. Bemerkenswert: einzige Ankündigung ist „**Free Used Car Dealer Simulator keys: claim now, play on launch day**" (10/2026) – Gratis-Schlüssel als Startmarketing. Trägt das Merkmal „Spielbar ohne zeitgesteuerte Eingabe".

---

## 6. Was die erfolgreichen Nachbarn anders machen

### 6.1 Komfort- und Qualitätsmerkmale (Steam-Kategorien, Stufe A)

X = vom Entwickler eingetragen.

| Spiel | pos% | Steam Cloud | Jederzeit speichern | Schwierigkeit einstellbar | ohne Zeitdruck spielbar | Kamera­komfort | volle Controller | Workshop |
|---|---|---|---|---|---|---|---|---|
| **TCG Card Shop Simulator** | **95,9 %** | X | **X** | . | **X** | **X** | X | . |
| PowerWash Simulator | 96,5 % | X | . | . | . | . | X | . |
| Car Mechanic Simulator 2021 | 95,2 % | X | . | . | . | . | . | **X** |
| Supermarket Together | 94,0 % | X | . | . | . | . | . | . |
| My Summer Car | 93,7 % | X | . | . | . | . | . | . |
| House Flipper | 93,5 % | X | . | . | . | . | X | **X** |
| Supermarket Simulator | 91,6 % | X | . | . | . | . | X | . |
| Car Mechanic Simulator 2018 | 91,1 % | X | . | . | . | . | . | **X** |
| Gas Station Simulator | 86,4 % | X | . | . | . | . | X | . |
| House Flipper 2 | 85,5 % | X | **X** | . | **X** | . | X | . |
| **Car For Sale Simulator** | **78,6 %** | X | **.** | **.** | **.** | **.** | **.** | **.** |
| Car Detailing Simulator | 74,4 % | . | . | . | . | . | X | . |
| Internet Cafe Simulator 2 | 73,5 % | . | . | . | . | . | . | . |
| Car Dealership Simulator | 72,1 % | **.** | . | . | . | . | . | . |
| Car Dealership Simulator 2 | 69,1 % | **.** | . | . | . | . | . | . |
| Junkyard Simulator | 57,3 % | X | . | . | . | . | . | . |
| Metawork – Antique Shop | 25,0 % | . | **X** | **X** | **X** | . | . | . |

**Befunde:**

1. **Steam Cloud trennt die Gruppen fast vollständig.** Von den **11 Spielen über 85 %** (n ≥ 50) führen es **11 von 11**. Von den **11 Spielen unter 85 %** führen es nur **3 von 11** – und keines der fünf reinen Autohandels-Spiele unter 85 % außer Car For Sale Simulator selbst. **Belegstärke: stark.** Steam Cloud ist kein Spielinhalt, sondern ein Versprechen: Spielstände gehen nicht verloren. **Gegenbeispiel, das die Grenze zeigt:** Car For Sale Simulator *hat* Steam Cloud und steht trotzdem bei 78,6 %; Junkyard Simulator hat es und steht bei 57,3 %. Steam Cloud ist also eine **notwendige, keine hinreichende** Bedingung.
2. **Die beiden bestbewerteten Spiele der Erhebung sind die mit den meisten Komfortmerkmalen.** TCG Card Shop Simulator (95,9 %) ist das einzige Spiel mit *Kamerakomfort*, *jederzeit speichern*, *ohne Zeitdruck spielbar*, *eigene Lautstärkeregelung* **und** voller Controllerunterstützung. **Belegstärke: mittel** – Zusammenhang, nicht Ursache; gut gepflegte Spiele tragen beides ein.
3. **Car For Sale Simulator hat von diesen Merkmalen keines** außer Steam Cloud. Kein „jederzeit speichern", kein „ohne Zeitdruck spielbar", keine volle Controllerunterstützung. Das passt unmittelbar zu zwei Beobachtungen des Inhabers: der **Spieltag von ca. 1 Spielminute je Echtsekunde** und die **starke Bewegungsunschärfe**. Beides sind Komfortmängel, für die es bei Steam eigene Kennzeichen gibt, die das Spiel nicht führt.
4. **Gegenbeispiel, das vor Überinterpretation schützt:** Metawork – Antique Shop Simulator trägt drei Komfortmerkmale und steht bei **25,0 %** (n=12). Komfortmerkmale allein retten nichts.
5. **Workshop/Mod-Unterstützung haben nur die drei langlebigen Titel** (CMS 2018, CMS 2021, House Flipper) – alle über 91 % und alle mit 10 bis 21 DLC über viele Jahre. Konzept-Abschnitt 11 („Mod-Möglichkeit als späteres Ziel") ist damit gestützt. **Belegstärke: mittel.**

### 6.2 Aufmerksamkeitsverfall

| Spiel | Start | Spitzenmonat | letzter Monat | Rest von der Spitze |
|---|---|---|---|---|
| TCG Card Shop Simulator | 09/2024 n=6.367 | 10/2024 n=13.697 | 11/2026 n=1.932 | **14,1 %** |
| Car Dealership Simulator 2 | 09/2025 n=149 | 10/2025 n=595 | 11/2026 n=59 | 9,9 % |
| **Car For Sale Simulator** | 05/2023 n=1.032 | 11/2023 n=2.206 | 11/2026 n=95 | **4,3 %** |
| Supermarket Simulator | 02/2024 n=2.730 | 03/2024 n=16.494 | 11/2026 n=437 | 2,6 % |

**Lesart:** Rezensionsaufkommen ist ein grober Ersatz für Aufmerksamkeit (Schätzung, nicht belegt). TCG hält nach 26 Monaten noch 14,1 % seiner Spitze, CFSS nach 42 Monaten nur 4,3 %. Supermarket Simulators 2,6 % sind durch die extreme Spitze (16.494 in einem Monat) verzerrt und nicht vergleichbar. **Belegstärke: schwach** – unterschiedliche Laufzeiten, unterschiedliche Spitzenhöhen, Rezensionen sind nicht Spielerzahlen.

### 6.3 Muster erfolgreicher und misslungener Updates

**Misslungen – Supermarket Simulator, März 2026 (Belegstärke: stark).** Der Monatswert fällt von 87 % (02/2026) auf **62 %** (03/2026, n=1.912) und bleibt im April bei 75 %. Die Ankündigungsliste dieses Monats:

`02.03. Patch 1.2.0` · `06.03. DLC Release und Patch 1.2.1` ← DLC · `17.03. 1.2.2` · `19.03. 1.2.3` · `24.03. 1.2.4` · `26.03. 1.2.5` · `27.03. Hotfix 1.2.5-1` · `30.03. Hotfix 1.2.5-2` · `31.03. Hotfix 1.2.5-3` · `01.04. Hotfix 1.2.5-4` · `06.04. Patch 1.2.6` · `07.04. Patch 1.2.8`

**Zehn Patches und Hotfixes in fünf Wochen, beginnend vier Tage nach einer DLC-Veröffentlichung.** Das Muster – bezahlter Inhalt zusammen mit einem Patch, der das Hauptspiel beschädigt, dann wochenlange Notreparaturen – kostete das Spiel 25 Prozentpunkte in einem Monat. Dies ist der **zweite** unabhängige Fall in dieser Erhebung (nach CFSS 1.0), in dem ein einzelnes Ereignis die Stimmung zweistellig einbrechen lässt.

**Gelungen – TCG Card Shop Simulator (Belegstärke: mittel).** Muster: Vorankündigung des Termins einen Monat vorher (15.08.2026), **FAQ am Tag des Updates** (14.09.2026), danach Inhaltsnachschlag (28.10.2026 „Ghostly Halloween Update 1.03"). Ergebnis: Dip auf 87 %, dann 97,6 % im Folgemonat. Zusätzlich auffällig: TCG nutzt **Steam-Festivals und Rabattwochen** als eigene Ankündigungen (Best Indie Games Spring Showcase, Indie Jam, BIG Summer Showcase, Southeast Asian Games Showcase, zwei 40-%-Aktionen).

**Gelungen – Gas Station Simulator (Belegstärke: mittel).** 200 Ankündigungen, ununterbrochener Takt von 2 bis 10 Mitteilungen pro Monat über fünf Jahre, 7 DLC, Monatsmedian **86,5 %** mit auffallend geringer Streuung (schlechtester belastbarer Monat 77 %). Kein einziger zweistelliger Einbruch in fünf Jahren. Das Spiel führt außerdem **Umfragen** durch („Help us make our games better!", „What Gas Station Simulator gamer are you?").

**Gelungen – Car Mechanic Simulator 2021 (Belegstärke: stark).** Der stabilste Titel der Erhebung: Monatsmedian **95,3 %**, in 64 Monaten kein Monat unter 92 %, 39.473 Rezensionen, 21 DLC, Steam Workshop. **Das ist der Qualitätsmaßstab für „Autohaus": über fünf Jahre keine einzige schlechte Phase.**

**Zum Vergleich die Einbrüche bei House Flipper 2** (Start 12/2023 mit 85,5 % gesamt): 01/2024 nur 71 % (n=1.184), 02/2024 77 %. Ein schwacher Start lässt sich also auch bei einem erfahrenen Studio beobachten; House Flipper 1 hatte dasselbe (06/2018: 73 %, n=1.200) und erreichte später 93,5 %. **Befund (mittel): Ein schwacher Start ist heilbar – ein schlechter 1.0-Übergang nach langer Early-Access-Phase offenbar nicht** (CFSS, 24 Monate ohne Erholung).

---

## 7. Priorisierte Liste: Was die Vorbilder falsch machen

Sortiert nach Belegstärke mal Hebelwirkung für „Autohaus".

| # | Befund | Beleg | Belegstärke |
|---|---|---|---|
| **1** | **Stabilität und Leistung sind das Dauerproblem des Genres.** 36 % aller CFSS-Mitteilungen betreffen Abstürze, 20 % die Leistung; 63 % überhaupt Fehler. Bestätigt durch die Beobachtung des Inhabers (Ruckeln) und Suchzusammenfassungen („poorly optimized", auch auf starken Rechnern). | [Q1], [Q2], [Q4] | **stark** |
| **2** | **Der 1.0-Übergang wird verpatzt und ist dann nicht mehr zu heilen.** CFSS: −26 Pp. im Release-Monat, 24 Monate ohne Erholung. TCG zeigt mit −7 Pp. und vollständiger Erholung, dass es anders geht. | [Q3], [Q8] | **stark** |
| **3** | **Spielstände und Bauwerke überleben Updates nicht.** Steam Cloud: 11 von 11 Spielen über 85 % führen es, nur 3 von 11 darunter; beide Car Dealership Simulator ohne. Forenbericht zum CFSS-1.0: verlorene Büro-Layouts. | [Q1], [Q7] | **stark** (Cloud) / **schwach** (Layout-Verlust) |
| **4** | **Ein Sechstel der Käufer schließt die Kernschleife nie.** `sellcar_1` 82,4 % gegen 91,5 % für 50 Kassiervorgänge bei Supermarket Simulator. | [Q5] | **stark** |
| **5** | **Ein Viertel der Spieler steigt zwischen dem 1. und dem 10. Durchlauf aus** (Haltequote 73–75 % gegen 96 % bei Supermarket Simulator). Das ist genau das Fenster, in dem die Stimmung des Inhabers kippt (Minute 12). | [Q5] | **stark** (Quote) / **mittel** (Verknüpfung) |
| **6** | **Betrug ist der bequemste Weg, nicht der riskante.** `fraud` ist mit 88,4 % der häufigste Erfolg von CFSS, `busted` erreichen nur 10,5 %. | [Q5] | **stark** (Zahlen) / **mittel** (Deutung) |
| **7** | **Kein Komfort: keine freie Speicherung, kein Modus ohne Zeitdruck, kein Kamerakomfort, keine volle Controllerunterstützung** bei CFSS – alles vorhanden beim bestbewerteten Nachbarn TCG (95,9 %). Passt zum schnellen Spieltag (1 Spielminute/Echtsekunde) und zur starken Bewegungsunschärfe. | [Q1] | **mittel** |
| **8** | **Fleißige Updates allein genügen nicht.** Car Dealership Simulator 2: 26 Ankündigungen in 14 Monaten, 73 % davon mit neuen Inhalten – und kein einziger Monat über 80 %. | [Q3], [Q4] | **stark** |
| **9** | **DLC-Pakete werden schlechter bewertet als das Hauptspiel** (CFSS: 57,1 % und 16,7 % bei zwei von vier), und eine DLC-Veröffentlichung mit fehlerhaftem Patch kostete Supermarket Simulator 25 Pp. in einem Monat. | [Q1], [Q3], [Q9] | **mittel** (DLC-Quoten: kleine n) / **stark** (Supermarket-Fall) |
| **10** | **Lokalisierung ist unvollständig oder gemischt.** CFSS führt 20+ Sprachen einschließlich Deutsch, **ohne Vollaudio-Kennzeichnung**; der Inhaber sah teils englische, teils deutsche Menüs; 8 % der Patchnotizen betreffen Sprache. Car Dealership Simulator 1 hat **nur Englisch und Türkisch**. | [Q1], [Q2], [Q4] | **mittel** |
| **11** | **Eigene Kanäle werden zur Querbewerbung genutzt**, statt das Spiel zu pflegen: Car Trader Simulator (123 Mitteilungen, überwiegend Fremdtitel, dann aufgegeben), CFSS bewirbt drei eigene andere Titel im Spielkanal. Eine Einzelstimme beklagt Werbung im Spiel selbst. | [Q4] | **mittel** (Kanäle) / **schwach** (im Spiel) |
| **12** | **Wirtschaft und Preise wirken willkürlich.** 21 % der CFSS-Patchnotizen betreffen Preise/Balance, 35 % bei CDS2; eine Suchzusammenfassung nennt „car values and transaction prices often feel random or unreasonable". | [Q2], [Q4] | **mittel** |
| **13** | **Inhaltliche Dünne: leere Karte, wenig Fahrzeugvielfalt, Wiederholung.** Nur aus Suchzusammenfassungen; der Erfolgstrichter stützt es indirekt (starker Abfall nach dem 10. Durchlauf). | [Q2] | **schwach** |
| **14** | **Schwache Figuren, Fahrzeugmodelle und Animationen; holprige Hinweis-Pop-ups; kein echtes Tutorial.** Suchzusammenfassungen plus Beobachtung des Inhabers. | [Q2] | **schwach** |
| **15** | **Spiele werden nach ein bis zwei Jahren aufgegeben und durch einen Nachfolger ersetzt**, statt weiterentwickelt (Car Dealership Simulator → 2; CFSS → Together; Car Trader Simulator → Publisher-Bündel). | [Q4] | **mittel** |

---

## 8. Vermisste Funktionen und Spielerwünsche

**Wichtige Einschränkung:** Diese Liste konnte **nicht** aus Rezensionstexten oder Wunschlisten erhoben werden (Abschnitt 0.3, Punkte 1–3). Sie ist abgeleitet aus (a) dem, was der bestbewertete Nachbar hat und das Autohandels-Segment nicht, (b) dem Erfolgstrichter, (c) den Patchnotizen-Schwerpunkten. **Belegstärke insgesamt: mittel bis schwach. Vor einer Umsetzungsentscheidung müssen echte Spielerstimmen erhoben werden.**

| Vermisst | Herleitung | Stärke |
|---|---|---|
| **Freies Speichern, Pause, kein Zeitdruck** | TCG (95,9 %), House Flipper 2, Metawork führen es; kein Autohandels-Spiel | mittel |
| **Zuverlässige Spielstandsicherung über Updates hinweg** | Steam Cloud bei 11/11 Spielen über 85 %, 0/2 bei CDS; Layout-Verlust-Bericht | mittel |
| **Kamerakomfort und abschaltbare Bewegungsunschärfe** | nur TCG führt Kamerakomfort; Beobachtung des Inhabers | mittel |
| **Vollständige, einheitliche Lokalisierung** | gemischtsprachige Menüs beim Inhaber; 8 % Sprach-Patches; CDS1 ohne Deutsch | mittel |
| **Nachvollziehbare Preisbildung** | 21–35 % der Patchnotizen betreffen Preise/Balance | mittel |
| **Auktionen, die Spieler wirklich nutzen** | `auction_1PutCar` nur 20,8 % bei CFSS; CDS2 baut sein Auktionssystem 2026 nachträglich ein | mittel |
| **Mod-/Workshop-Unterstützung** | nur bei den drei langlebigen Titeln (alle > 91 %); in keinem Autohandels-Spiel | mittel |
| **Mehrspieler/Koop** | Supermarket Together: 108.069 Rezensionen bei 94,0 %, kostenlos; CFSS Together erst 2027 | mittel |
| **Ein Grund, nach dem zehnten Auto weiterzuspielen** | Haltequote 73–75 % gegen 96 % | stark (Problem) / schwach (Lösung) |
| **Privatleben als Fortschrittsachse** | `buyahouse` erreicht bei CFSS 46,1 % – gut die Hälfte derer, die überhaupt verkaufen; ein vom Inhaber ausdrücklich gewünschter Bereich, der bei CFSS nur rudimentär vorkommt | mittel |
| **Bestenlisten / Vergleich ohne Bezahlvorteil** | nur Motorcycle For Sale Simulator führt Steam-Bestenlisten | schwach |
| **Einstellbarer Schwierigkeitsgrad** | nur Metawork führt es; in keinem erfolgreichen Titel der Erhebung | schwach |

---

## 9. Hinweise auf Abbruchgründe in den ersten 15 Minuten

Das Hauptinteresse des Auftrags. **Direkt belegbar ist der Umfang des Abbruchs, nicht sein Grund.**

**Was belegt ist (stark, [Q5]):**

| Stufe | CFSS | Vergleich |
|---|---|---|
| Erstes Auto gekauft | 87,9 % | Supermarket: 50 Kassiervorgänge 91,5 % |
| **Erstes Auto verkauft** | **82,4 %** | TCG: Laden Stufe 1 92,4 %, erste Karte verkauft 70,4 % |
| Erste Reparatur | 80,0 % | CDS1: erste zwei Erfolge 84,6 / 84,1 % |
| Erste Verhandlung | 75,8 % | |
| Zehntes Auto gekauft | 63,8 % | |

**12,1 % der Spieler kaufen nie ein Auto. 17,6 % verkaufen nie eines.** Bei einer Kernschleife, deren erster Durchlauf laut Konzept-Abschnitt 9 in den ersten 15 Minuten abgeschlossen sein soll, heißt das: **etwa jeder sechste Käufer bricht in diesem Fenster ab** – noch vor dem ersten Erfolgserlebnis, und damit innerhalb der zweistündigen Steam-Rückgabefrist.

**Mögliche Gründe, nach Belegstärke:**

1. **Technischer Fehlstart** (mittel): 36 % der Patchnotizen betreffen Abstürze, 20 % Leistung; der Inhaber sah Ruckeln auf seinem Rechner. Ein Spiel, das in Minute 3 ruckelt oder abstürzt, verliert den Spieler vor `sellcar_1`.
2. **Zeitdruck ohne Ausweg** (mittel): 1 Spielminute je Echtsekunde bedeutet, ein 24-Stunden-Spieltag dauert 24 Echtminuten. Wer in den ersten Minuten noch die Oberfläche liest, verliert Spieltage. Kein „jederzeit speichern", kein Modus ohne Zeitdruck.
3. **Kein echtes Tutorial, holprige Hinweis-Pop-ups** (schwach): eine Suchzusammenfassung („no real tutorial") plus Beobachtung des Inhabers.
4. **Gemischtsprachige Oberfläche** (mittel): Wer ein deutsches Menü erwartet und englische Fachbegriffe zu Fahrzeugteilen vorfindet, scheitert an der ersten Kaufentscheidung.
5. **Bewegungsunschärfe und Kamera** (schwach bis mittel): standardmäßig stark, nicht als Komfortmerkmal geführt; bekannter Grund für frühzeitiges Unwohlsein.
6. **Willkürlich wirkende Preise** (mittel): Wer nicht versteht, warum ein Auto 4.000 statt 7.000 wert ist, kann die erste Entscheidung nicht treffen und bricht ab.

**Zur Beobachtung des Inhabers „Stimmung kippt nach Minute 12" (7 von 10 „nervt"-Markern danach):** Die Erfolgsdaten liefern dazu einen **Zahlenbeleg für dasselbe Fenster**, aber keine Ursachenbestätigung. Die Haltequote von 73–75 % zwischen erstem und zehntem Durchlauf sagt, dass das Spiel genau dort Spieler verliert. **Die Ursachen bleiben offen, bis der Inhaber die Zeitpunkte erklärt** – so, wie Konzept-Abschnitt 2 es bereits festhält. Dieser Bericht kann die Lücke nicht schließen.

---

## 10. Widersprüche zwischen den Quellen

Ausdrücklich zu nennen, wie im Auftrag gefordert:

1. **Rezensionszahl CFSS: 21.900 (mein Histogramm) gegen 20.552 (Steams eigene Zahl) gegen 21.234 (gamepressure [Q2]) gegen „ca. 20.500" (KONZEPT.md, Abschnitt 2).** Alle vier beziehen sich auf dasselbe Spiel. Erklärung: unterschiedliche Stichtage und unterschiedliche Zählregeln (Abschnitt 0.3, Punkt 6). **Für das Spiel folgt daraus nichts, für die Berichterstattung schon: Rezensionszahlen sind auf ±10 % genau, nicht genauer.**
2. **Bewertungslage CFSS: „Ausgeglichen" gegen „Sehr positiv".** Die Steam-Seite zeigt beides gleichzeitig – „Ausgeglichen" für alle Rezensionen, „Sehr positiv" für die neueren. Meine Monatsreihe löst den scheinbaren Widerspruch auf: gesamt 78,6 %, aber 11/2026 steht bei 87,4 % (n=95). **Beide Angaben sind richtig; die Gesamtzahl trägt die Altlast des 1.0-Debakels.**
3. **Gesamtbewertung „Mostly Positive" gegen überwiegend negative Rezensionstexte in den Suchergebnissen** [Q2]. Die Suche fand vor allem Klagen, der Aggregatwert ist positiv. **Das ist Stichprobenverzerrung der Suche**, nicht ein Widerspruch in den Daten – Suchmaschinen gewichten strittige Inhalte höher. Ein Grund, die Suchbefunde in Abschnitt 7 als *schwach* zu führen.
4. **Eine Forenstimme behauptet, das Spiel sei „aus dem Steam-Store entfernt" worden** [Q2]. **Nicht bestätigt und durch meinen eigenen Abruf widerlegt:** `appdetails` liefert am 2026-11-27 ein vollständiges, kaufbares Angebot mit Preis. **Falschinformation.**
5. **Veröffentlichungsdatum CFSS: 01.11.2024 (appdetails) gegen Histogrammbeginn 18.05.2023.** Kein Widerspruch: `release_date` nennt das 1.0-Datum, das Histogramm beginnt mit dem Early-Access-Start. Wichtig, weil die naive Lesart „2024 erschienen" die 18 Monate Early Access und damit den entscheidenden Bruch verdeckt.
6. **Der Spielname wechselt zwischen „Car For Sale Simulator" und „Car For Sale Simulator 2023"** (appdetails nennt ersteres, Community-Seiten letzteres). Dasselbe Spiel, umbenannt. Außerdem existieren ähnlich benannte, **andere** Spiele (u. a. „Car Sales Simulator", AppID 4414590, BoomBit; mehrere Mobilspiele). Deren Rezensionen wurden **nicht** verwendet.

---

## 11. Stichprobenverzerrung und Unsicherheit

**Verzerrungen, die diesen Bericht betreffen:**

1. **Rezensionen sind keine Spieler.** Nur ein kleiner, selbstgewählter Teil der Käufer schreibt eine Rezension, überdurchschnittlich oft nach starker Begeisterung oder starkem Ärger. Alle `pos%`-Werte hier beschreiben **Rezensenten**, nicht Spieler.
2. **Erfolgsquoten beziehen sich auf Besitzer mit Erfolgsstatistik**, nicht auf Käufer. Wer das Spiel nie startet, verzerrt die Quoten nach unten; Mehrfachkonten und Gratis-Schlüssel ebenfalls. Die absoluten Prozentwerte sind also **unsicher, die Verhältnisse zwischen Stufen desselben Spiels belastbar**, und Vergleiche zwischen Spielen nur mit Vorsicht.
3. **Kleine Stichproben:** Motorcycle For Sale Simulator (n=80), Metawork (n=12), Fish Shop Simulator (n=43), Car Tuning Garage (n=6), alle CFSS-DLC (n=11 bis 60). **Jede Aussage über diese Titel ist vorläufig.** Sie stehen im Bericht, weil der Auftrag Breite verlangt, nicht weil sie belastbar sind.
4. **Sprachenmischung:** Das Histogramm zählt alle Sprachen. Eine getrennte Auswertung deutscher gegen englische Rezensionen – im Auftrag gefordert – war **nicht möglich**, weil dafür der gesperrte Rezensionsendpunkt nötig wäre. Die Beobachtung des Inhabers zur deutschen Lokalisierung konnte deshalb **nicht** gegen deutschsprachige Rezensionen geprüft werden.
5. **Überlebensverzerrung bei den Vergleichsgruppen:** Ich habe bekannte, erfolgreiche Ladensimulationen ausgewählt. Die vielen gescheiterten Supermarkt-Klone fehlen. **Der Gruppenvergleich in Abschnitt 3 überschätzt deshalb die Ladengruppe.** Der Befund „kein Autohandels-Spiel über 83 %" ist davon nicht betroffen, weil er die Autohandels-Gruppe vollständig erfasst, soweit ich sie finden konnte.
6. **Nur zwei Websuchen**, beide zu einem einzigen Spiel, beide mit überwiegend negativen Treffern. **Das ist die größte Schwäche dieses Berichts.** Jede Aussage der Belegstärke *schwach* in Abschnitt 7 beruht darauf.
7. **Zeitliche Kopplung ist keine Ursache.** Dass die Stimmung im Monat eines Updates einbricht, belegt nicht, dass das Update schuld ist. Bei CFSS 11/2024 und Supermarket 03/2026 sind Zeitpunkt, Richtung, Höhe und die anschließende Hotfix-Welle so eindeutig, dass ich die Zuordnung für tragfähig halte (**mittel bis stark**); bei kleineren Ausschlägen habe ich auf Deutung verzichtet.

**Was zur Absicherung fehlt:** Auszählung echter Rezensionstexte (mindestens 200 negativ, 200 positiv, getrennt deutsch/englisch), Spielerzahlen, Rückgabequoten, Spielzeitverteilungen. Keines davon war in dieser Umgebung erreichbar.

---

## 12. Was davon in das Konzept gehört

Direkte Bezüge zu `/home/user/MMO/Autohaus/docs/KONZEPT.md`:

| Konzeptstelle | Was R6 beiträgt |
|---|---|
| **Abschnitt 14.1** („Was läuft in den Vorbildern falsch?") | Abschnitt 7 dieses Berichts ist die belegte Antwort, soweit sie ohne Rezensionstexte möglich ist. Die Frage an den Inhaber bleibt trotzdem offen – besonders zu den Zeitpunkten seiner „nervt"-Marker. |
| **Abschnitt 2** („Stimmung kippt nach Minute 12, Ursachen offen") | Zahlenbeleg für dasselbe Fenster (Haltequote 73–75 %), keine Ursachenklärung. |
| **Abschnitt 10** (Qualitätsziele) | Vorschlag, drei messbare Ziele zu ergänzen: Erfolgsquote erster Verkauf ≥ 92 %, Haltequote 1→10 ≥ 90 %, kein Monat unter 85 % Zustimmung nach Veröffentlichung. |
| **Abschnitt 12** (Einmalkauf, kostenlose Updates) | Gestützt: CFSS verlangt 28,77 € für den vollen Umfang, die DLC werden schlechter bewertet als das Hauptspiel, und eine DLC-Veröffentlichung kostete Supermarket Simulator 25 Pp. |
| **Abschnitt 16** (Risiko „Markt voll, Klone") | Zu präzisieren: mengenmäßig voll, qualitativ leer. Kein Autohandels-Spiel über 83 %. |
| **Abschnitt 6.5** (Grauzone mit Risiko) | Warnung: Bei CFSS betrügen 88,4 %, erwischt werden 10,5 %. Das Risiko muss spürbar sein, sonst ist Betrug die Standardstrategie. |
| **Abschnitt 11** (Technik, Mod-Möglichkeit) | Gestützt: Workshop nur bei den drei langlebigen Titeln, alle über 91 %. |
| **Abschnitt 15** (Meilensteine, Entscheidungsstellen) | Der 1.0-Übergang braucht eine eigene Entscheidungsstelle mit Spielstand-Migrationstest. |

---

## 13. Folgerungen für das Spiel

Alle Angaben **Vorschlag (Claude)**, Zahlen **Platzhalter**, aber aus den Befunden begründet. Jede Zeile nennt den Befund, auf den sie sich stützt.

### 13.1 Harte Qualitätsregeln (aus Befund 1, 2, 3)

| Regel | Zahl (Platzhalter) | Begründung |
|---|---|---|
| Spielstandformat versioniert, Migration **getestet**, vor jedem Update automatische Sicherung | ≥ 5 Generationen behalten | Befund 3; CFSS-Layout-Verlust; Steam Cloud bei 11/11 guten Spielen |
| **Steam Cloud ab dem ersten Veröffentlichungstag** | – | Befund 3, stärkster Einzelzusammenhang der Erhebung |
| Leistungsbudget je Szene, Messung in jedem Meilenstein | 60 fps auf GTX 1060 / 16 GB (wie Konzept 10) | Befund 1 |
| **Kein Übergang von Early Access zu 1.0 ohne Spielstand-Migrationstest** und ohne vorab veröffentlichte Änderungsliste plus FAQ am Tag des Updates | – | Befund 2; TCG-Vorbild (−7 Pp., volle Erholung) gegen CFSS (−26 Pp., keine) |
| Absturzrate | < 1 je 20 Spielstunden (wie Konzept 10) | Befund 1 |

### 13.2 Onboarding und die ersten 15 Minuten (aus Befund 4, 5, 7)

| Vorschlag | Zahl (Platzhalter) | Begründung |
|---|---|---|
| **Erster vollständiger Verkauf innerhalb von 10 Minuten**, geführt und überspringbar | Zielquote **≥ 92 %** der Spieler erreichen ihn | CFSS 82,4 %, Supermarket 91,5 % |
| **Spieltag deutlich langsamer als bei den Vorbildern**, Länge einstellbar, jederzeit pausierbar | Vorgabe 1 Spielminute je **3** Echtsekunden, einstellbar 1:1 bis 1:10 | Befund 7; CFSS 1:1 bei 1 Spielminute/Echtsekunde |
| **Modus ohne Zeitdruck** (Kunden warten, Tag läuft nur bei Aktion weiter) | – | TCG, House Flipper 2, Metawork führen „ohne Zeitdruck spielbar" |
| **Jederzeit speichern** als Steam-Merkmal eintragen | – | nur TCG (95,9 %) und House Flipper 2 unter den Spitzentiteln |
| Bewegungsunschärfe **standardmäßig aus**, Kamerakomfort-Optionen (Sichtfeld, Kopfbewegung, Erschütterung) | – | Beobachtung des Inhabers; Kamerakomfort nur bei TCG |
| Keine Hinweis-Pop-ups, die den Spielfluss unterbrechen; Erklärungen an der Stelle, an der sie gebraucht werden | – | Beobachtung des Inhabers; „no real tutorial" [Q2] |
| **Lokalisierungstest im Build**: kein fehlender Schlüssel, keine gemischte Sprache | 0 Treffer im automatischen Test (wie Konzept 10) | Befund 10 |

### 13.3 Haltekraft nach dem zehnten Auto (aus Befund 5, 8, 13)

Dies ist die schwierigste Stelle und die, an der alle Vorbilder scheitern.

| Vorschlag | Zahl (Platzhalter) | Begründung |
|---|---|---|
| **Zielgröße Haltequote 1. → 10. Verkauf** | **≥ 90 %** (Vorbilder 73–75 %, Supermarket 96 %) | Befund 5 |
| Jeder der ersten zehn Verkäufe schaltet **eine neue Entscheidung** frei, nicht nur eine größere Zahl (zweiter Einkaufskanal, Gutachten, erster Mitarbeiter, Inzahlungnahme, Garantie, Finanzierung, Spezialisierung) | 10 Freischaltungen in den ersten 10 Verkäufen | Konzept 7; Befund 8 (Inhalt allein genügt nicht) |
| **Auktion früh und verständlich**, nicht als Spätinhalt | Auktion ab Verkauf 3 verfügbar; Zielquote „erstes Auto eingeliefert" ≥ 60 % | CFSS `auction_1PutCar` nur 20,8 %; CDS2 baut Auktionen erst nachträglich ein |
| **Privatleben als zweite Fortschrittsachse** von Anfang an (Wohnung, Werkstatt daheim, Fahrzeug, Umgebung), mit eigenen Erfolgen | erste Privatentscheidung bis Verkauf 5; Zielquote „erste Wohnung" ≥ 60 % | CFSS `buyahouse` 46,1 %; ausdrücklicher Wunsch des Inhabers |
| Wiederholte gleiche Aktion mit **abnehmendem Ertrag** (Marktsättigung), Deckel pro Tag | Rückgang je Wiederholung desselben Fahrzeugtyps am Tag: −10 % Rohertrag, Boden bei 40 % | Konzept 7; Befund 13 |

### 13.4 Wirtschaft und Grauzone (aus Befund 6, 12)

| Vorschlag | Zahl (Platzhalter) | Begründung |
|---|---|---|
| **Jeder Preis erklärbar**: Aufschlüsselung sichtbar (Grundwert, Alter, Laufleistung, Zustand je Bauteil, Historie, Nachfrage, Saison) | Abweichung des Angebots vom erklärten Wert immer ausgewiesen | Befund 12; „prices feel random" [Q2] |
| **Betrug mit echtem Risiko**: Entdeckungswahrscheinlichkeit steigt mit Häufigkeit und Höhe; Folgen über Historie, Kunden, Behörden | Zielverhältnis **Betrugsversuche zu Entdeckungen ca. 3:1** (CFSS ca. 8,4:1 nach `fraud`/`busted`) | Befund 6; Konzept 6.5 |
| Grauzone darf **nie** der ertragreichste Dauerweg sein | ehrlicher Weg über 20 Spielstunden mindestens gleich ertragreich (in Bot-Simulation nachweisen) | Konzept 7, Leitplanken |
| Wirtschaft deterministisch über Seed, Ereignisse protokolliert | – | Konzept 11 |

### 13.5 Update- und Veröffentlichungspolitik (aus Befund 2, 8, 9, 11, 15)

| Vorschlag | Zahl (Platzhalter) | Begründung |
|---|---|---|
| **Ununterbrochener, ruhiger Takt** statt Schübe | 1 bis 3 Mitteilungen je Monat, dauerhaft | Gas Station Simulator: 5 Jahre, kein zweistelliger Einbruch |
| **Niemals bezahlten Inhalt zusammen mit einem riskanten Patch** veröffentlichen | DLC und Strukturpatch mindestens 2 Wochen trennen | Supermarket Simulator 03/2026: −25 Pp. |
| Vor jedem großen Update: Änderungsliste vorab, **FAQ am Tag des Updates**, Rückbaumöglichkeit auf die Vorversion | – | TCG-Vorbild |
| **Große Updates kostenlos**, Erweiterungen nur gegen echten neuen Inhalt | wie Konzept 12 | Befund 9; CFSS 28,77 € Vollpreis, DLC schlechter bewertet |
| **Keine Werbung für andere eigene Spiele im Spiel selbst** | – | Befund 11 |
| Mod-/Datenoffenheit (Fahrzeug- und Kundenlisten als Daten) als festes Ziel, nicht als „später" | – | Workshop nur bei den drei langlebigen Titeln, alle > 91 % |
| Umfragen und sichtbare Reaktion auf Rückmeldungen | 1 Umfrage je Quartal | Gas Station Simulator |

### 13.6 Messgrößen, an denen „viel besser" zu prüfen ist

Ergänzung zu Konzept-Abschnitt 10, alle aus öffentlich sichtbaren Steam-Daten später selbst nachprüfbar:

| Messgröße | Zielwert (Platzhalter) | Vorbildwerte |
|---|---|---|
| Zustimmung gesamt | **≥ 90 %** | CFSS 78,6 %; bestes Autohandels-Spiel 82,5 % (n=80); TCG 95,9 % |
| Schlechtester Monat nach Veröffentlichung | **≥ 85 %** | CFSS 49,6 %; CMS 2021 92 % |
| Einbruch im 1.0-Monat | **≤ 5 Pp.** | CFSS −26 Pp.; TCG −7 Pp. |
| Erfolgsquote „erster Verkauf" | **≥ 92 %** | CFSS 82,4 %; Supermarket 91,5 % |
| Haltequote 1. → 10. Durchlauf | **≥ 90 %** | CFSS 73–75 %; Supermarket 96 % |
| Anteil Patchnotizen mit Absturzthema im ersten Jahr | **≤ 15 %** | CFSS 36 % |
| Gemischtsprachige Texte im Release | **0** | CFSS: vom Inhaber beobachtet |

---

## 14. Quellentabelle

| Nr | Titel / URL | Datum | Stufe | Was sie belegt |
|---|---|---|---|---|
| **Q1** | Steam Store API `appdetails`, 33 AppIDs · `https://store.steampowered.com/api/appdetails?appids=<ID>&l=german&cc=de` | Abruf 2026-11-27 | **A** | Preise, Veröffentlichungsdaten, Entwickler, DLC-Listen, Kategorien (Komfortmerkmale), Sprachen, Mindestanforderungen, Kurzbeschreibungen. Rohdaten: `/home/user/MMO/Autohaus/benchmark/rezensionen/<AppID>.json` |
| **Q2** | WebSearch (extended) „Car For Sale Simulator Steam Kritik negative Bewertungen Probleme"; Treffer u. a. `https://www.gamepressure.com/games/car-for-sale-simulator-2023/zd6b50`, `https://steamcommunity.com/app/2248760/reviews/` | Suche 2026-11-27, Treffer ohne Datum | **C** (Einzelstimmen), gamepressure **B** | Qualitative Klagen: Einfrieren, Abstürze, schwarze Bilder, Ruckeln, schlechte Optimierung auch auf starken PCs; leere Karte, Wiederholung, wenig Fahrzeugvielfalt; schwache Figuren/Modelle/Animationen; „1.0 machte es schlechter"; Werbung für eigene Titel und DLC; deutsche Kritik an Übersetzung, Steuerung, fehlendem Tutorial; „Preise wirken willkürlich". Aggregat „Mostly Positive (21.234)". **Nicht im Original geprüft.** |
| **Q3** | Steam `appreviewhistogram`, 33 AppIDs · `https://store.steampowered.com/appreviewhistogram/<ID>?l=german` | Abruf 2026-11-27 | **A** | Positive und negative Rezensionen je Monat über die gesamte Lebensdauer jedes Spiels. Grundlage für Abschnitt 3, 4.2, 4.3, 5, 6.2, 6.3 |
| **Q4** | Steam Web API `ISteamNews/GetNewsForApp` · `https://api.steampowered.com/ISteamNews/GetNewsForApp/v2/?appid=<ID>&count=200&maxlength=1200` | Abruf 2026-11-27 | **A** | Vollständige Ankündigungs- und Patchhistorie: Takt, Titel, Texte. Grundlage für 4.5, 4.6, 5, 6.3 |
| **Q5** | Steam Web API `GetGlobalAchievementPercentagesForApp` · `https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v2/?gameid=<ID>` | Abruf 2026-11-27 | **A** | Anteil der Spieler je Erfolg. Grundlage für den Trichter in 4.4 und Abschnitt 9 |
| **Q6** | Steam-Ankündigung „📢 Car for Sale Simulator 2023 – 1.0 Is Now Out!" mit Kommentaren · `https://steamcommunity.com/app/2248760/eventcomments/4632608469788165216` (über Q2 gefunden, Seite selbst gesperrt) | 2024-11-01 | **C** | Spielerreaktionen innerhalb von Stunden: „Entwickler haben das Spiel ruiniert"; neue Karte gut, aber Hauptfunktionen „super buggy" |
| **Q7** | Steam-Forenthema „Update '1.0' broke the build system" · `https://steamcommunity.com/app/2248760/discussions/0/4632608817409984637/` (über Q2 gefunden, Seite selbst gesperrt) | nach 2024-11-01 | **C** | Verlorene Büro-Layouts nach dem 1.0-Update; Fundamente nicht mehr ausrichtbar; „barely playable anymore" |
| **Q8** | Ankündigungstitel TCG Card Shop Simulator, aus Q4: „1.0 Release Date Announcement" (2026-08-15), „1.0 Update FAQ" + „1.0 Update" (2026-09-14), „Ghostly Halloween Update 1.03" (2026-10-28) | 2026 | **A** | Vorbildliches Vorgehen beim 1.0-Übergang |
| **Q9** | Ankündigungsreihe Supermarket Simulator, aus Q4: Patch 1.2.0 (2026-03-02) bis Patch 1.2.8 (2026-04-21), darin „DLC Release and Patch 1.2.1" (2026-03-06) und vier Hotfixes 1.2.5-1 bis -4 | 2026 | **A** | Misslungenes Update: DLC plus fehlerhafter Patch, zehn Nachbesserungen in fünf Wochen, −25 Pp. Zustimmung |
| **Q10** | Steam Store Search API · `https://store.steampowered.com/api/storesearch/?term=<Begriff>&l=german&cc=de` | Abruf 2026-11-27 | **A** | Auflösung der AppIDs; Nachweis, dass weitere, ähnlich benannte Spiele existieren (u. a. „Car Sales Simulator" 4414590, „Pawn Shop Tycoon" 5603340, „Tokyo Pawn Shop Simulator" 5519160, „Metawork – Antique Shop Simulator" 3796630) |
| **Q11** | Eigene Sperrprobe: `store.steampowered.com/appreviews/{2248760, 440, 2670630}` → HTTP **302**, `Location: https://store.steampowered.com/`; `/api/appreviews/2248760` → HTTP **403** `{"success":false,"error":"access denied"}`; Kontrollabrufe `appdetails` und `appreviewhistogram` → HTTP **200**; `steamcommunity.com` → `getaddrinfo ENOTFOUND` | 2026-11-27 | **A** | Belegt, dass die im Auftrag geforderte Rezensionstext-Auswertung in dieser Umgebung unmöglich war, und dass es nicht an Netz oder Kennung lag (Kontrollabrufe gehen). Protokoll: `/home/user/MMO/Autohaus/benchmark/rezensionen/_sperrprobe.json` |
| **Q12** | `/home/user/MMO/Autohaus/docs/KONZEPT.md`, Abschnitt 2 und 14 | 2026-11-27 | **A** (Primärangabe des Inhabers) | Eigene Spielaufnahmen: 28 Marker in 17:46 min (3 gut, 15 Idee, 10 nervt), Kippen nach Minute 12; Ruckeln; gemischtsprachige Menüs; Spieltag ca. 1 Spielminute/Echtsekunde; starke Bewegungsunschärfe; holprige Pop-ups; 41 von 57 Erfolgen bei 62,8 Stunden |

**Zur Stufenvergabe:** Q1, Q3, Q4, Q5, Q10, Q11 sind von mir selbst abgerufene Primärdaten und damit Stufe A – das ist die stärkste Datenlage, die dieser Bericht hat. Q2, Q6, Q7 sind Suchzusammenfassungen und Einzelstimmen, deren Originalseiten ich **nicht** öffnen konnte; sie sind Stufe C und tragen nur Befunde der Belegstärke *schwach*.

---

## 15. Lücken und Ungeprüftes (ausdrücklich)

**Vom Auftrag gefordert, aber nicht geliefert:**

1. **Thematische Auswertung von ≥ 200 negativen und ≥ 200 positiven Rezensionen.** Nicht möglich, Endpunkt gesperrt (Q11). **Es wurde kein einziger Rezensionstext gelesen.** Keine Häufigkeitszählung von Kritikthemen aus Spielersicht, keine Beispielzitate aus Rezensionen (die Zitate in Q2, Q6, Q7 stammen aus Suchzusammenfassungen und Forenbeiträgen, nicht aus ausgezählten Rezensionen).
2. **Mindestens 12 Websuchen.** Nur 2 ausgeführt, Budget des Arbeitslaufs erschöpft. Dadurch fehlt die qualitative Außensicht auf **alle Spiele außer Car For Sale Simulator** vollständig.
3. **Getrennte Auswertung deutsch gegen englisch.** Nicht möglich (gleicher Endpunkt). Die Lokalisierungsfrage des Inhabers bleibt damit unbelegt außer durch seine eigene Beobachtung und 8 % Sprach-Patchnotizen.
4. **„Spielerwünsche"** im engeren Sinn (was Spieler ausdrücklich fordern). Abschnitt 8 ist eine **Ableitung**, keine Erhebung. Deutlich als mittel/schwach gekennzeichnet.
5. **Abbruchgründe in den ersten 15 Minuten.** Der **Umfang** ist belegt (12,1 % kaufen nie, 17,6 % verkaufen nie), die **Gründe** sind erschlossen. Eine Ursachenzuordnung ist ohne Rezensionstexte, Rückgabedaten oder eigene Spielertests nicht möglich.

**Weitere offene Punkte:**

6. Keine Verkaufs- oder Spielerzahlen (SteamSpy, SteamDB gesperrt). Keine Rückgabequoten, keine Spielzeitverteilungen, keine Wunschlistenzahlen.
7. Keine Preishistorie und keine Rabatttiefe – damit keine Aussage zur Preisstrategie der Vorbilder über die Zeit.
8. Pfandleiher und Antiquitäten sind mit **je einem** auswertbaren Titel vertreten (Pawn Shop Simulator unveröffentlicht, Metawork n=12). Diese Nachbarkategorie ist **praktisch nicht erhoben**.
9. Car Mechanic Simulator 2024/2025 wurde über die Store-Suche **nicht gefunden**; ob es einen neueren Teil gibt, ist offen.
10. Die Zuordnung der Spiele zu den vier Gruppen (Abschnitt 1) ist meine eigene und beeinflusst die Gruppenmittel in Abschnitt 3.
11. Die Deutung der Erfolgsnamen (`fraud`, `buycar_1`, `auction_1PutCar` …) stützt sich auf die Namen, **nicht** auf die im Spiel angezeigten Beschreibungen. `GetGlobalAchievementPercentagesForApp` liefert keine Beschreibungstexte; `GetSchemaForGame` hätte sie, braucht aber einen API-Schlüssel, der nicht vorliegt. **Einzelne Zuordnungen können falsch sein** – besonders `fraud`, dessen genaue Auslösebedingung ich nicht kenne. Der Befund „Betrug ist sehr häufig" hängt an dieser Namensdeutung.
12. Ob die Monatsrollups Rezensionen nach Schreibdatum oder nach letzter Änderung zählen, ist nicht dokumentiert. Bei nachträglich geänderten Rezensionen könnte der 1.0-Einbruch geringfügig verschoben sein. Die Höhe des Einbruchs (−26 Pp.) ist davon nicht plausibel betroffen.

**Vorschlag für den nächsten Schritt (nicht Teil dieser Aufgabe):** Die Punkte 1 bis 4 lassen sich vollständig schließen, sobald `store.steampowered.com/appreviews/` erreichbar ist – das Sammelskript ist dafür vorbereitet und müsste nur um die Cursor-Schleife ergänzt werden. Alternativ: ein eigener Spielertest von „Autohaus" mit denselben Messgrößen (13.6), dann sind eigene Primärdaten vorhanden statt fremder Rezensionen. Für die Ursachen der zehn „nervt"-Marker des Inhabers ist ohnehin **seine Erklärung der Zeitpunkte** der kürzeste Weg; keine Datenquelle ersetzt sie.
