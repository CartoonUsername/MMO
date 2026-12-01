# R7 – Benchmark der Erfolgsquoten mit echten Steam-Daten

**Stand:** 2026-11-27. **Abrufdatum aller Steam-Daten:** 2026-11-27.
**Status:** Die **Zahlen** in Abschnitt 2 bis 7 sind Primärdaten von Steam (Sicherheitsstufe **A**) bzw. daraus gerechnet. Alle **Schlüsse, Einteilungen und Empfehlungen** (besonders Abschnitt 8) sind **Vorschlag (Claude)** und jederzeit änderbar. Spielzahlen für „Autohaus“ sind **Platzhalter**.
**Reproduzierbar:** `cd /home/user/MMO/Autohaus/benchmark && python3 auswertung.py --bericht` rechnet alles offline aus `rohdaten/*.json` neu. Tests: `python3 -m unittest -v test_auswertung.py` (43 Tests, am 2026-11-27 alle grün).

---

## 1. Kurzfassung – was uns das für unsere Erfolge sagt

1. **Erfolgsquoten sind stark rechtsschief.** Über 39 Spiele und 2.563 Erfolge: Mittelwert 20,5 %, **Median nur 10,0 %**. 38,5 % aller Erfolge stehen unter 5 %, 12,3 % unter 1 %. Der typische Steam-Erfolg wird also von **einer von zehn** Besitzern freigeschaltet.
2. **Die Zahl der Erfolge sagt fast nichts über die mittlere Quote.** Korrelation Anzahl ↔ Mittelwert: Pearson **−0,06**, Spearman **−0,07** (n = 39) – praktisch null. Das war die naheliegende Erwartung, und sie ist **falsch**. Entscheidend ist nicht, *wie viele* Erfolge es gibt, sondern **welche Art**.
3. **Serien mit Stufen (1 → 10 → 50 → 100) sind der Hauptverlust.** Über 131 echte Serien in 20 Spielen: die letzte Stufe wird im Median von nur **23,9 %** derjenigen erreicht, die die erste Stufe haben. Bei über der Hälfte der Serien (51,1 %) bleiben weniger als ein Viertel übrig, bei 27,5 % weniger als ein Zehntel.
4. **Car For Sale Simulator ist ein Lehrbuchfall genau dieses Fehlers:** **82,5 % seiner 57 Erfolge stecken in 15 Zahlenserien.** Es gibt **keinen einzigen** Story-, Sammlungs- oder Herausforderungs-Erfolg. Die Serie `washcar` behält von Stufe 1 (55,9 %) bis Stufe 100 (1,0 %) noch **1,8 %** der Spieler.
5. **Der Befund des Inhabers passt genau dazu.** Von den 16 Erfolgen, die ihm bei 62,8 Stunden fehlen, sind **13 Grind-Serienstufen**. Er hat alles erledigt, was eine *Entscheidung* war, und nur noch das übrig, was eine *Wiederholung* ist. Das ist dieselbe Beobachtung wie „Stimmung kippt nach Minute 12“, nur über 62 Stunden gemessen.
6. **Es gibt belegbar bessere Vorbilder.** Acht der 39 Spiele haben höchstens 10 % ihrer Erfolge unter 5 % – darunter PowerWash Simulator 2 (**0 %** unter 5 %, seltenster Erfolg 12,3 %), Dave the Diver (3,6 %), Potionomics (0 %). Median dieser Gruppe: **43 Erfolge**, seltenster Erfolg **4,4 %**.
7. **Empfehlung in einem Satz** (Begründung in Abschnitt 8): **45 bis 55 Erfolge**, Zielverteilung **25 / 30 / 30 / 15** (über 50 % / 20–50 % / 5–20 % / unter 5 %), **Serien höchstens dreistufig und nie über 25 Wiederholungen**, seltenster Erfolg **nicht unter 3 %**, und jeder Erfolg benennt eine Sache, die man *getan* hat, nicht eine Zahl, die man *erreicht* hat.

---

## 2. Datengrundlage und Methode

### 2.1 Quellen

| Was | Endpunkt | Stufe |
|---|---|---|
| App-ID-Auflösung | `https://store.steampowered.com/api/storesearch/?term=NAME&l=german&cc=de` | A |
| Globale Freischaltquoten je Erfolg | `https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=APPID&format=json` | A |
| Gesamtzahl der Erfolge, Erscheinungsdatum, Genre, DLC-Zahl | `https://store.steampowered.com/api/appdetails?appids=APPID&l=german` | A |
| Erfolgsbeschreibungen Car For Sale Simulator (Abschnitt 7.1) | TrueAchievements, WeMod, VGTimes (per WebSearch) | **C** |

Alle Steam-Abrufe am **2026-11-27**, ohne API-Schlüssel, höchstens eine Anfrage pro Sekunde und Endpunkt. Die unveränderten Antworten liegen unter `/home/user/MMO/Autohaus/benchmark/rohdaten/<appid>.json`, jeweils mit Abrufdatum, Quell-URLs und den Suchtreffern, über die die App-ID bestimmt wurde.

### 2.2 Gegenprobe

Für **alle 39** Spiele mit Erfolgen stimmt die Anzahl der Erfolge aus dem Quoten-Endpunkt **exakt** mit dem Feld `achievements.total` der Store-Schnittstelle überein. Das sind zwei unabhängige Steam-Endpunkte; der Test `test_api_und_store_zahl_stimmen_ueberein` prüft das automatisch.

Zweite Gegenprobe: Der Inhaber hat am 2026-11-27 selbst 57 Erfolge und eine mittlere Freischaltquote von 38,5 % für Car For Sale Simulator gemessen. Unsere Rechnung ergibt **57 Erfolge** und **38,46 %**. Die Zahlen sind unabhängig voneinander entstanden und stimmen. Auch die fünf häufigsten und fünf seltensten Erfolge seiner Messung stimmen mit unseren Rohdaten überein.

### 2.3 Auswahl der Spiele

42 Spiele angefragt, **39 mit Erfolgsdaten**, davon mindestens 20 aus dem engeren Zielbereich (Handels-, Laden- und Autosimulationen). Die App-IDs wurden über die Store-Suche aufgelöst und gegen den zurückgegebenen Namen geprüft, nicht geraten.

**Drei Spiele haben keine Steam-Erfolge:** Recettear: An Item Shop's Tale (70400), Pawn Shop Simulator (1904360), Fish Shop Simulator (3298720). Bei allen drei antwortet der Quoten-Endpunkt mit HTTP 403 **und** die Store-Daten enthalten kein Feld `achievements`. Beides zusammen spricht dafür, dass es keine Erfolge gibt. *Nicht abschließend geprüft:* ein reiner Abruffehler ist nicht zu 100 % ausgeschlossen (vier Versuche mit Wartezeit blieben erfolglos).

**Ein Zweifelsfall:** Für „Supermarket Simulator“ liefert die Store-Suche zwei Apps mit identischem Namen (2670630 und 1532910). Wir haben **2670630** genommen (19,99 €, der bekannte Titel von 2024). Die Treffer-Liste liegt in der Rohdatei; die Entscheidung ist nachprüfbar und bei Bedarf korrigierbar.

### 2.4 Was diese Zahlen *nicht* sind — bitte mitlesen

- **Nenner sind alle Besitzer mit Statistiken, nicht aktive Spieler.** Wer das Spiel kauft und nie startet, zählt im Nenner mit. Alle Quoten liegen deshalb **systematisch zu niedrig**, und zwar um einen unbekannten, je Spiel unterschiedlichen Betrag. Ein guter Anhaltspunkt dafür ist der häufigste Erfolg eines Spiels (Abschnitt 3.4).
- **Spiele sind nicht vergleichbar schwer.** Civilization VI und Supermarket Simulator in einer Tabelle zu haben, hilft bei der Verteilungsform, nicht beim Einzelurteil.
- **DLC-Erfolge senken die Quote.** Sie stehen in der Liste des Hauptspiels, aber nur DLC-Besitzer können sie holen. Car For Sale Simulator hat 5 DLC, Civilization VI und Cities: Skylines sehr viele. Wie viel das ausmacht, haben wir **nicht** getrennt — die Schnittstelle sagt nicht, welcher Erfolg zu welchem DLC gehört. Das ist eine echte Lücke.
- **Alter und Preis wirken mit.** Ein zehn Jahre altes Spiel war oft in Bundles und Sales, mit entsprechend vielen Nie-Spielern.
- **Momentaufnahme.** Jeder Verkaufsschub verschiebt alle Quoten nach unten. Stand: 2026-11-27.
- **Die Typzuordnung ist geschätzt** (Abschnitt 6), nicht aus den echten Erfolgsbedingungen gelesen.

---

## 3. Spielübergreifende Befunde

### 3.1 Verteilungsform

Alle 2.563 Erfolge aus 39 Spielen zusammengeworfen:

| Kennzahl | Wert |
|---|---|
| Mittelwert | 20,47 % |
| **Median** | **10,00 %** |
| 1. Quartil | 2,20 % |
| 3. Quartil | 31,75 % |
| Standardabweichung | 23,60 % |
| Schiefe (g1) | **+1,33** (deutlich rechtsschief) |
| unter 50 % | 86,4 % der Erfolge |
| unter 20 % | 63,0 % |
| unter 10 % | 49,8 % |
| unter 5 % | 38,5 % |
| unter 1 % | 12,3 % |

Verteilung in Klassen (Anteil aller Erfolge):

| Quote | 0–1 | 1–2 | 2–5 | 5–10 | 10–20 | 20–30 | 30–40 | 40–50 | 50–60 | 60–70 | 70–80 | 80–90 | 90–100 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Anteil | 12,3 | 10,7 | 15,5 | 11,3 | 13,2 | 10,9 | 7,1 | 5,3 | 4,2 | 3,6 | 2,6 | 2,1 | 1,0 |

**Deutung (Vorschlag):** Die Form ist kein Zufall, sondern das Abbild einer Abbruchkurve. Das größte einzelne Klumpen sitzt bei 2–5 % – das sind die Erfolge, die praktisch niemand bekommt. Dass Mittelwert (20,5) und Median (10,0) um den Faktor 2 auseinanderliegen, heißt: **ein Mittelwert allein ist für die Kalibrierung nutzlos.** Wir müssen in Stufen denken.

### 3.2 Streuung der Mittelwerte zwischen Spielen

| Kennzahl | Wert |
|---|---|
| kleinster Mittelwert | 1,15 % (Software Inc.) |
| größter Mittelwert | 48,83 % (Gas Station Simulator) |
| Median | 20,20 % |
| Standardabweichung | 12,15 Prozentpunkte |
| 1. / 3. Quartil | 11,06 / 31,93 % |

Die Spanne ist **enorm** – Faktor 42 zwischen dem freundlichsten und dem härtesten Spiel. Das ist eine Entscheidung des Entwicklers, kein Naturgesetz. *Hinweis zu Software Inc.:* 15 Erfolge, höchste Quote 7,8 %. Das ist der typische Fall „Erfolge erst Jahre nach dem Early-Access-Start eingebaut“ – die Alt-Besitzer holen sie nie nach. Warnung für uns: **Erfolge spätestens zum Release vollständig einbauen**, sonst ist die Statistik für immer kaputt.

### 3.3 Zusammenhang Anzahl der Erfolge ↔ mittlere Quote

| Vergleich | Pearson | Spearman |
|---|---|---|
| Anzahl ↔ Mittelwert | **−0,061** | **−0,066** |
| Anzahl ↔ Anteil unter 5 % | +0,239 | +0,226 |

**Ehrlicher Befund: Es gibt praktisch keinen Zusammenhang** zwischen der Zahl der Erfolge und der mittleren Quote (n = 39). Die naheliegende Vermutung „viele Erfolge = niedrigere Quoten“ lässt sich mit diesen Daten **nicht** belegen.

Ein schwacher Zusammenhang zeigt sich nur beim Anteil der sehr seltenen Erfolge (+0,24): Spiele mit langen Listen haben *etwas* mehr Erfolge unter 5 %. Auch das ist schwach und **kein Ursachenbeweis** – lange Listen stecken meist in großen, lange unterstützten Spielen mit viel DLC und vielen Gelegenheitskäufern. Vampire Survivors hat 243 Erfolge und trotzdem einen Mittelwert von 37,7 % bei nur 6,6 % unter 5 %; Software Inc. hat 15 Erfolge und einen Mittelwert von 1,15 %.

**Konsequenz für uns:** Die Gesamtzahl ist nicht das Stellrad. Wir dürfen ruhig 50 Erfolge haben – wenn es die richtigen sind.

### 3.4 Der häufigste Erfolg je Spiel: wie viele fangen überhaupt an?

| Kennzahl | Wert |
|---|---|
| Median | 76,3 % |
| kleinster | 7,8 % (Software Inc.) |
| größter | 98,3 % (Planet Zoo) |

Im Median schaffen also nur etwa **drei von vier Besitzern** die allerleichteste Hürde eines Spiels. Das rund ein Viertel, das fehlt, hat nie richtig angefangen. Diese Zahl ist die beste Schätzung dafür, wie stark alle anderen Quoten durch Nie-Spieler nach unten gezogen werden. **Rechenregel für uns:** Eine Quote von 50 % bedeutet real etwa 50/76,3 ≈ **65 % der Leute, die wirklich gespielt haben**.

Car For Sale Simulator: höchster Erfolg 88,4 %. Das ist deutlich über dem Median – der Einstieg funktioniert dort also gut. Das Problem liegt später.

### 3.5 Der seltenste Erfolg je Spiel: die 100-Prozent-Quote

| Kennzahl | Wert |
|---|---|
| Median | **1,00 %** |
| Mittelwert | 1,81 % |
| kleinster | 0,00 % (Cities: Skylines, Supermarket Together) |
| größter | 12,30 % (PowerWash Simulator 2) |
| Spiele mit seltenstem Erfolg unter 1 % | 48,7 % |
| Spiele mit seltenstem Erfolg unter 2 % | 74,4 % |

Die Quote des seltensten Erfolgs ist die **Obergrenze** für den Anteil der Besitzer mit 100 %: mehr Leute können nicht alles haben, als den schwersten Erfolg haben. In der Hälfte der untersuchten Spiele liegt diese Obergrenze **unter 1 %**.

**Deutung (Vorschlag):** 100 % ist in diesem Genre faktisch eine Nische für ein Hundertstel der Käufer. Wer – wie der Inhaber – 72 % erreicht, gehört schon zur obersten Spitze. Eine Erfolgsliste, die auf „irgendwann hat jemand alles“ hin gebaut ist, optimiert für fast niemanden. Umgekehrt ist ein seltenster Erfolg von 12,3 % (PowerWash Simulator 2) der Beleg, dass man eine Liste auch so bauen kann, dass Durchspielen realistisch bleibt.

---

## 4. Vergleichsgruppen

Die Einteilung ist eine **Einschätzung (Vorschlag)**, kein Steam-Merkmal; sie steht in `auswertung.py` unter `GRUPPEN` und ist änderbar. Für „Autohaus“ ist **handel_laden** die nächste Verwandtschaft.

| Gruppe | Spiele | Erfolge | Anzahl (Median) | Mittel (gepoolt) | Median (gepoolt) | >50 % | 20–50 % | 5–20 % | <5 % | seltenster (Median) | häufigster (Median) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **handel_laden** | 15 | 790 | 50 | 21,9 | 12,2 | 14,4 | 23,2 | 30,1 | 32,3 | 1,0 | 76,3 |
| auto_werkstatt | 7 | 365 | 57 | 20,4 | 11,4 | 13,2 | 27,1 | 22,5 | 37,3 | 0,7 | 73,8 |
| taetigkeit | 6 | 399 | 60 | 22,2 | 14,2 | 17,0 | 23,6 | 27,3 | 32,1 | 2,6 | 85,1 |
| management_gross | 7 | 648 | 44 | 9,6 | 2,2 | 5,1 | 10,0 | 17,3 | 67,6 | 0,3 | 74,3 |
| vergleich_andere | 4 | 361 | 53 | 35,0 | 29,8 | 23,8 | 43,8 | 24,1 | 8,3 | 2,7 | 75,0 |

*(Stufenanteile gepoolt, in Prozent aller Erfolge der Gruppe; Zeilen summieren auf 100.)*

**Befunde:**
- **Unsere Gruppe (handel_laden) ist Mittelmaß:** 32,3 % der Erfolge unter 5 %, Median 12,2 %. Bei Laden- und Händlersimulationen ist ein Drittel der Erfolge faktisch toter Inhalt.
- **Große Management-Spiele sind Ausreißer nach unten** (67,6 % unter 5 %, Median 2,2 %). Deren Maßstab dürfen wir **nicht** übernehmen: dort kommen viele Erfolge aus DLC und aus Jahren von Updates.
- **Die gelobten Spiele mit anderem Schwerpunkt** (Stardew Valley, Dave the Diver, Vampire Survivors, Papers, Please) sind die freundlichste Gruppe: nur **8,3 %** unter 5 %, 43,8 % im Mittelfeld 20–50 %. Das ist kein Zufall – diese Spiele belohnen Fortschritt in der Geschichte und im Können, nicht Wiederholungszähler.

Einzelwerte aller 39 Spiele: `benchmark/ergebnisse.json` → `spiele[].stufen_anteile`, bzw. `auswertung.py --bericht`.

---

## 5. Serien mit Stufen – die harte Zahl gegen Grind

Eine „Serie“ ist eine Gruppe von Erfolgen mit gleichem internen Namensstamm und verschiedenen Zahlen, z. B. `washcar_1` / `washcar_10` / `washcar_50` / `washcar_100`. „Verbleib“ = Quote der letzten Stufe geteilt durch Quote der ersten Stufe. 100 % heißt: wer anfängt, macht fertig.

**131 echte Serien in 20 der 39 Spiele.**

| Kennzahl | Wert |
|---|---|
| **Verbleib Median** | **23,9 %** |
| Mittelwert | 31,7 % |
| 1. / 3. Quartil | 8,9 % / 45,0 % |
| kleinster | 1,0 % |
| größter | 100,0 % |
| Serien mit Verbleib unter 25 % | **51,1 %** |
| Serien mit Verbleib unter 10 % | **27,5 %** |

**Das ist der zentrale Zahlenbeleg dieser Recherche:** Wenn man eine Zählserie einbaut, erreicht im Median nur jeder Vierte das Ende. Bei jeder vierten Serie erreicht es weniger als jeder Zehnte. Die Arbeit, die in die hohen Stufen gesteckt wird, sieht fast niemand – und die Spieler, die es versuchen, verbringen die Zeit mit Wiederholung statt mit Entscheidungen.

**Je Spiel, nach Verbleib sortiert (Auszug):**

| Spiel | Serien | Anteil der Erfolge in Serien | Verbleib (Median) | schlechteste Serie |
|---|---|---|---|---|
| Car Detailing Simulator | 2 | 12,7 % | 5,1 % | 3,5 % |
| Drug Dealer Simulator | 4 | 33,3 % | 5,8 % | 3,1 % |
| Motor Town: Behind The Wheel | 6 | 72,0 % | 6,7 % | 1,0 % |
| Shop Titans | 24 | **89,4 %** | 10,3 % | 3,9 % |
| TCG Card Shop Simulator | 10 | 66,0 % | 14,2 % | 1,9 % |
| Car Mechanic Simulator 2021 | 15 | 67,4 % | 20,7 % | 8,3 % |
| **Car For Sale Simulator** | **15** | **82,5 %** | **34,1 %** | **1,8 %** |
| Gas Station Simulator | 19 | 69,3 % | 45,7 % | 7,1 % |
| Game Dev Tycoon | 2 | 25,7 % | 64,5 % | 56,9 % |
| Vampire Survivors | 8 | 11,5 % | 77,8 % | 12,4 % |
| **Supermarket Simulator** | **1** | **13,3 %** | **96,1 %** | **96,1 %** |

**Das Gegenbeispiel ist aufschlussreich:** Supermarket Simulator hat nur **eine** Serie mit zwei Stufen (50 und 100 Kassiervorgänge), und 96,1 % derjenigen, die Stufe 1 haben, erreichen auch Stufe 2. Kurze Serien funktionieren. Vampire Survivors steckt nur 11,5 % seiner Erfolge in Serien und hält 77,8 %. Shop Titans steckt 89,4 % in Serien und hält 10,3 %.

**Regel (Vorschlag), direkt aus diesen Zahlen:** Der Anteil der Erfolge in Zählserien und der Verbleib hängen in dieser Stichprobe sichtbar gegenläufig zusammen. Wer viel in Serien steckt, verliert die Leute darin. Für uns: **Serienanteil klein halten, Stufen flach halten.**

*Einschränkung:* Serien werden am internen Namen erkannt. Serien mit uneinheitlicher Benennung werden **nicht** gefunden (der tatsächliche Serienanteil ist also eher höher), und durchnummerierte Namen wie `Ach_29` oder `TROPHY_32` werden ausdrücklich **ausgeschlossen**, weil sie nur eine Liste und keine Serie sind. Letzteres ist in `test_auswertung.py` abgesichert.

---

## 6. Typ-Heuristik – und ihre deutliche Grenze

Die Zuordnung schätzt aus dem **internen** Erfolgsnamen auf den Typ. Sicherheitsstufen: `hoch` (eindeutiges Zahlenmuster), `mittel` (Schlüsselwort), `keine` (nichtssagender Name → Typ `unklar`).

| Typ | Erfolge | Anteil | mittlere Quote |
|---|---|---|---|
| unklar | 1.602 | **62,5 %** | 18,5 % |
| serie_gross (Zahl ≥ 10) | 418 | 16,3 % | 25,9 % |
| serie_klein (Zahl 2–9) | 283 | 11,0 % | 17,4 % |
| erstmal (Zahl 1, „first“) | 135 | 5,3 % | **34,9 %** |
| sammlung | 48 | 1,9 % | **9,9 %** |
| story | 44 | 1,7 % | 27,8 % |
| herausforderung | 28 | 1,1 % | 18,9 % |
| entdeckung | 5 | 0,2 % | 23,5 % |

**Die wichtigste Aussage über diese Tabelle ist ihre Grenze: 62,5 % der Erfolge landen in `unklar`,** weil sehr viele Entwickler ihre Erfolge nur durchnummerieren (`Ach_29`, `TROPHY_32`, `achievement55`, `NEW_ACHIEVEMENT_1_12`, `CSD3_ACHIEVE_40`, `Achievement_14130004`). Aus solchen Namen ist **nichts** ableitbar. Die Tabelle taugt daher nur für eine grobe Richtung, **nicht** als belastbare Genre-Statistik der Erfolgstypen. Die Zeilen `story`, `herausforderung` und `entdeckung` sind mit 44, 28 und 5 Treffern zu dünn für eine Aussage – sie sind untererfasst, nicht selten.

Was man vorsichtig mitnehmen kann, weil es zu den Serienzahlen aus Abschnitt 5 passt:
- **Erstmal-Aktionen haben mit 34,9 % die höchste mittlere Quote** aller erkannten Typen. Sie werden gesehen.
- **Sammlungs-Erfolge haben mit 9,9 % die niedrigste.** Vollständigkeits-Forderungen („alle X“) sind teuer gebaut und selten erreicht. Wenn wir Sammlungen wollen – und der Inhaber will sie –, müssen sie **in Teilschritten** belohnen, nicht nur am Ende.
- Große Serien (25,9 %) schneiden im Mittel besser ab als kleine (17,4 %). Das klingt widersprüchlich, ist aber ein Auswahleffekt: die *erste* Stufe einer großen Serie (`buycar_1`) ist leicht und zieht den Mittelwert hoch. Für die Frage „kommt jemand an?“ ist allein die Verbleibsrechnung aus Abschnitt 5 aussagekräftig.

Eine echte Typ-Statistik würde die **lokalisierten Namen und Beschreibungen** aller Erfolge brauchen. Die liefert nur `GetSchemaForGame`, und das verlangt einen Steam-API-Schlüssel (Abruf am 2026-11-27 ohne Schlüssel: HTTP 400). **Offene Lücke**, mit Schlüssel in einer Stunde zu schließen.

---

## 7. Car For Sale Simulator im Detail (App 2248760)

**Stammdaten (Store, 2026-11-27):** Red Axe Games, Erscheinungsdatum 1. Nov. 2024, 16,99 $ (gerade −20 % auf 13,59 $), Genres Indie/Simulationen, **5 DLC**, **57 Erfolge**.
**Quoten:** Mittelwert 38,46 %, Median 41,0 %, Minimum 0,9 %, Maximum 88,4 %.
**Stufenverteilung:** über 50 % → 31,6 %, 20–50 % → 36,8 %, 5–20 % → 19,3 %, unter 5 % → **12,3 %**.

Gegen die Vergleichsgruppe steht Car For Sale Simulator damit **gut** da (handel_laden: nur 14,4 % über 50 %, 32,3 % unter 5 %). Das ist wichtig für die Einordnung: **Das Problem dieses Spiels sind nicht zu harte Erfolge, sondern wofür sie vergeben werden.** Eine freundliche Quotenverteilung mit langweiligem Inhalt ist kein Vorbild.

### 7.1 Alle 57 Erfolge

Spalte „Beschreibung“: **A** = lokalisierter Name direkt aus den Store-Daten (Primärquelle, 10 Erfolge). **C** = aus Drittdatenbanken per WebSearch, unsicher. **(abgeleitet)** = aus dem internen Namen geschlossen, **nicht** belegt.

| # | interner Name | Quote % | Typ (geschätzt) | Beschreibung / Herkunft |
|---|---|---|---|---|
| 1 | `fraud` | 88,4 | Entdeckung/Lehrmoment¹ | „Get Scammed Once“ – einmal betrogen werden (**C**, WeMod; dort ~89 %) |
| 2 | `buycar_1` | 87,9 | Erstmal | „First Purchase“ – erstes Auto kaufen (**A** + C) |
| 3 | `sellcar_1` | 82,4 | Erstmal | „First Sale“ (**A**) |
| 4 | `repaircar_1` | 80,0 | Erstmal | „First Car repair“ (**A**) |
| 5 | `bargain_1` | 75,8 | Erstmal | erstes Mal verhandeln (abgeleitet) |
| 6 | `bargain_10` | 71,0 | Serie (10) | 10× verhandeln (abgeleitet) |
| 7 | `paintcar_1` | 69,8 | Erstmal | erstes Auto lackieren (abgeleitet; „Paint Pro“-Reihe **C**) |
| 8 | `tuningcar_1` | 67,5 | Erstmal | „First Tune!“ – erstes Auto tunen (**C**, TrueAchievements) |
| 9 | `buycar_10` | 63,7 | Serie (10) | „Buy 10 Cars“ (**A**) |
| 10 | `driift_start` | 62,1 | Erstmal | „First Drift!“ (**C**) – Schreibfehler im internen Namen |
| 11 | `sellcar_10` | 61,5 | Serie (10) | „Sell 10 Cars“ (**A**) |
| 12 | `towcar_1` | 60,9 | Erstmal | erstes Auto abschleppen (abgeleitet) |
| 13 | `decoration_1` | 59,4 | Erstmal | erste Dekoration aufstellen (abgeleitet; „Master Decorator“-Reihe **C**) |
| 14 | `tuningcar_10` | 58,9 | Serie (10) | 10 Autos tunen (abgeleitet) |
| 15 | `hireEmployee` | 58,0 | unklar | ersten Mitarbeiter anstellen (abgeleitet) |
| 16 | `bargain_50` | 57,9 | Serie (50) | 50× verhandeln (abgeleitet) |
| 17 | `repaircar_10` | 56,8 | Serie (10) | „Fix 10 Cars“ (**A**) |
| 18 | `washcar_1` | 55,9 | Erstmal | erstes Auto waschen (abgeleitet) |
| 19 | `bargain_100` | 49,9 | Serie (100) | 100× verhandeln (abgeleitet) |
| 20 | `changePlateNumber` | 48,8 | unklar | Kennzeichen wechseln (abgeleitet) |
| 21 | `expertise_1` | 47,7 | Erstmal | erstes Gutachten/erste Prüfung (abgeleitet) |
| 22 | `decoration_10` | 46,5 | Serie (10) | 10 Dekorationen (abgeleitet) |
| 23 | `drift_start2` | 46,3 | Serie (2) | zweite Drift-Stufe (abgeleitet) |
| 24 | `buyahouse` | 46,1 | unklar → **Privatleben** | ein Haus kaufen (abgeleitet) |
| 25 | `buycar_50` | 45,1 | Serie (50) | „Buy 50 cars“ (**A**) |
| 26 | `sellcar_50` | 44,0 | Serie (50) | „Sell 50 Cars“ (**A**) |
| 27 | `officeUG_2` | 43,1 | Serie (2) | Büro-Ausbaustufe 2 (abgeleitet) |
| 28 | `paintcar_10` | 42,0 | Serie (10) | 10 Autos lackieren (abgeleitet) |
| 29 | `tuningcar_50` | 41,0 | Serie (50) | „Tuning Master“-Reihe (**C**) |
| 30 | `gascar_1` | 40,8 | Erstmal | erstes Auto tanken (abgeleitet) |
| 31 | `dragRace_1Race` | 39,5 | Erstmal | erstes Dragrace fahren (abgeleitet) |
| 32 | `decoration_100` | 35,1 | Serie (100) | 100 Dekorationen (abgeleitet) |
| 33 | `officeUG_3` | 34,2 | Serie (3) | Büro-Ausbaustufe 3 (abgeleitet) |
| 34 | `dragRace_1Win` | 34,0 | Erstmal | erstes Dragrace gewinnen (abgeleitet) |
| 35 | `buycar_100` | 30,5 | Serie (100) | „Buy 100 cars“ (**A**) |
| 36 | `tuningcar_100` | 30,4 | Serie (100) | 100 Autos tunen (abgeleitet) |
| 37 | `sellcar_100` | 28,6 | Serie (100) | „Sell 100 Cars“ (**A**) |
| 38 | `repaircar_50` | 28,5 | Serie (50) | 50 Autos reparieren (abgeleitet) |
| 39 | `auction_1PutCar` | 20,8 | Erstmal | erstes Auto in die Auktion geben (abgeleitet; „Auction Master“ **C**) |
| 40 | `sellmetal_10` | 18,0 | Serie (10) | 10× verschrotten (abgeleitet) |
| 41 | `paintcar_50` | 17,8 | Serie (50) | 50 Autos lackieren (abgeleitet) |
| 42 | `washcar_10` | 14,6 | Serie (10) | 10 Autos waschen (abgeleitet) |
| 43 | `dragRace_10Race` | 13,5 | Serie (10) | 10 Dragraces (abgeleitet) |
| 44 | `repaircar_100` | 12,9 | Serie (100) | 100 Autos reparieren (abgeleitet) |
| 45 | `dragRace_10Win` | 11,6 | Serie (10) | 10 Dragraces gewinnen (abgeleitet) |
| 46 | `busted` | 10,5 | unklar → Entdeckung | erwischt werden (abgeleitet; Beschreibung **nicht gefunden**) |
| 47 | `dragRace_1WinCar` | 9,5 | Erstmal | Auto im Dragrace gewinnen (abgeleitet) |
| 48 | `gascar_10` | 8,7 | Serie (10) | 10× tanken (abgeleitet) |
| 49 | `paintcar_100` | 8,7 | Serie (100) | 100 Autos lackieren (abgeleitet) |
| 50 | `stole_1car` | 6,8 | Erstmal | „First Theft!“ – erstes Auto stehlen (**C**, TrueAchievements) |
| 51 | `gascar_50` | 4,6 | Serie (50) | 50× tanken (abgeleitet) |
| 52 | `sellmetal_100` | 4,3 | Serie (100) | 100× verschrotten (abgeleitet) |
| 53 | `gascar_100` | 4,3 | Serie (100) | 100× tanken (abgeleitet) |
| 54 | `washcar_50` | 2,0 | Serie (50) | 50 Autos waschen (abgeleitet) |
| 55 | `auction_10PutCar` | 1,7 | Serie (10) | 10 Autos in die Auktion (abgeleitet) |
| 56 | `washcar_100` | 1,0 | Serie (100) | 100 Autos waschen (abgeleitet) |
| 57 | `stole_10car` | 0,9 | Serie (10) | 10 Autos stehlen (abgeleitet) |

¹ **Bemerkenswert und nicht abschließend geklärt:** `fraud` ist mit 88,4 % der **häufigste** Erfolg – häufiger als „erstes Auto kaufen“ (87,9 %). Wenn „betrogen werden“ ein Kauf voraussetzte, könnte seine Quote die von `buycar_1` nicht übersteigen. Entweder wird er in einem vorgeschalteten, fast unvermeidlichen Moment vergeben (Tutorial/Skriptszene), oder die Zuordnung von WeMod ist falsch. **Offen.** Wenn die erste Lesart stimmt, ist das ein starkes Designsignal: *Das Erste, was dieses Spiel belohnt, ist dass man hereingelegt wird* – ein Lehrmoment, kein Grind. Dazu Abschnitt 8.6.

**Widersprüche in den Drittquellen, ausdrücklich benannt:** WeMod listet **64** Erfolge und einen Eintrag „Stole 100 Car“; Steam-API und Store sagen beide **57** und `stole_10car`. Wir halten uns an die Steam-Zahlen (zwei unabhängige amtliche Endpunkte, Stufe A) und betrachten die WeMod-Liste als veraltet oder DLC-vermischt. Außerdem laufen Drittdatenbanken unter dem alten Titel „Car For Sale Simulator 2023“; das Spiel wurde umbenannt, die App-ID 2248760 ist dieselbe.

### 7.2 Typverteilung – der eigentliche Befund

| Typ | Anzahl | Anteil | mittlere Quote | Median | kleinste | größte |
|---|---|---|---|---|---|---|
| **serie_gross** | **32** | **56,1 %** | 28,6 | 28,6 | 0,9 | 71,0 |
| erstmal | 17 | 29,8 % | 53,0 | 59,4 | 6,8 | 87,9 |
| unklar | 5 | 8,8 % | 50,4 | 48,8 | 10,5 | 88,4 |
| serie_klein | 3 | 5,3 % | 41,2 | 43,1 | 34,2 | 46,3 |
| **story** | **0** | **0 %** | – | – | – | – |
| **sammlung** | **0** | **0 %** | – | – | – | – |
| **herausforderung** | **0** | **0 %** | – | – | – | – |

**Das ist die Kernaussage über das Vorbild.** Von 57 Erfolgen sind:
- **35 Serienstufen** (61,4 %) – reine Zählererfolge,
- **17 Erstmal-Aktionen** (29,8 %) – „mach X zum ersten Mal“,
- **5 Einzelfälle** (`fraud`, `hireEmployee`, `changePlateNumber`, `buyahouse`, `busted`),
- **0 Story-, 0 Sammlungs-, 0 Herausforderungs-Erfolge.**

Es gibt also **keine einzige Hauptquest-Belohnung, keine Sammlung, keine Meisterschaftsprüfung**. Das Spiel kennt genau zwei Belohnungsformen: *„zum ersten Mal“* und *„nochmal, nur öfter“*. Nach den ersten Stunden sind alle Erstmal-Aktionen weg und es bleibt nur die zweite Form übrig. Genau da kippt die Stimmung.

Der Inhaber will Erfolge zum **Privatleben** der Spielfigur. Im Vorbild gibt es dafür **genau einen** Erfolg: `buyahouse` (46,1 %). Das ist die ganze „Privatleben“-Abteilung. Hier liegt eine offensichtliche, unbesetzte Fläche.

### 7.3 Die 15 Serien

| Serie | Stufen | erste Stufe % | letzte Stufe % | Abfall (Pp) | **Verbleib** |
|---|---|---|---|---|---|
| `washcar` | 4 (1/10/50/100) | 55,9 | 1,0 | 54,9 | **1,8 %** |
| `auction_#PutCar` | 2 (1/10) | 20,8 | 1,7 | 19,1 | **8,2 %** |
| `gascar` | 4 | 40,8 | 4,3 | 36,5 | **10,5 %** |
| `paintcar` | 4 | 69,8 | 8,7 | 61,1 | 12,5 % |
| `stole_#car` | 2 | 6,8 | 0,9 | 5,9 | 13,2 % |
| `repaircar` | 4 | 80,0 | 12,9 | 67,1 | 16,1 % |
| `sellmetal` | 2 (10/100) | 18,0 | 4,3 | 13,7 | 23,9 % |
| `dragRace_#Win` | 2 | 34,0 | 11,6 | 22,4 | 34,1 % |
| `dragRace_#Race` | 2 | 39,5 | 13,5 | 26,0 | 34,2 % |
| `buycar` | 4 | 87,9 | 30,5 | 57,4 | 34,7 % |
| `sellcar` | 4 | 82,4 | 28,6 | 53,8 | 34,7 % |
| `tuningcar` | 4 | 67,5 | 30,4 | 37,1 | 45,0 % |
| `decoration` | 3 (1/10/100) | 59,4 | 35,1 | 24,3 | 59,1 % |
| `bargain` | 4 | 75,8 | 49,9 | 25,9 | **65,8 %** |
| `officeUG` | 2 (2/3) | 43,1 | 34,2 | 8,9 | **79,4 %** |

**Hier liegt alles beieinander, was man über Grind wissen muss.** Zwei Serien stehen oben und unten:

- **`bargain` (verhandeln) hält 65,8 %.** Verhandeln ist die *Kerntätigkeit*; es passiert bei jedem Geschäft von selbst und ist jedes Mal anders. Der Zähler misst hier echtes Spielen.
- **`washcar` (waschen) hält 1,8 %.** Waschen ist eine *Nebentätigkeit* mit immer gleichem Ablauf. 100 Autos zu waschen ist Arbeit ohne Entscheidung. 98 von 100 Spielern, die ein Auto gewaschen haben, waschen nie 100.

Dazu passt `gascar` (tanken, 10,5 %) und `auction_#PutCar` (8,2 %). Die Serien, die scheitern, hängen an Handgriffen; die Serien, die funktionieren, hängen an Entscheidungen.

**Regel (Vorschlag):** Ein Zähler darf nur auf eine Tätigkeit gesetzt werden, die **bei normalem, gutem Spiel ohnehin** so oft vorkommt. Alles andere erzeugt Arbeit, die niemand macht.

### 7.4 Abbruchstellen in der Quotenkurve

Die Kurve verläuft bemerkenswert **glatt** – nur drei Sprünge über 5 Prozentpunkte zwischen benachbarten Erfolgen:

| Position | von | nach | Sprung |
|---|---|---|---|
| 38 | `repaircar_50` (28,5) | `auction_1PutCar` (20,8) | 7,7 Pp |
| 18 | `washcar_1` (55,9) | `bargain_100` (49,9) | 6,0 Pp |
| 2 | `buycar_1` (87,9) | `sellcar_1` (82,4) | 5,5 Pp |

**Deutung (Vorschlag):** Eine glatte Kurve ohne Stufen bedeutet: es gibt **keine Tore**, an denen Spieler hängenbleiben – sie **sickern gleichmäßig weg**. Das ist der Fingerabdruck eines Spiels ohne Struktur: kein Kapitel, kein Abschnitt, kein Ziel, an dem sich jemand festhält. Ein Spiel mit Hauptquest hätte sichtbare Stufen an den Kapitelgrenzen.

Die Stelle bei Position 38 ist dennoch aufschlussreich: Dort endet das Kerngeschäft (kaufen/reparieren/verkaufen/tunen) und dahinter liegen nur noch Nebensysteme – Auktion, Verschrotten, Waschen, Tanken, Stehlen. **Ab etwa Erfolg 38 von 57 wird aus dem Spiel eine Resteliste.**

### 7.5 Wo der Inhaber steht – und was das bedeutet

Angabe des Inhabers: **41 von 57 Erfolgen (72 %) bei 62,8 Stunden.** Nimmt man an, dass er die 41 häufigsten hat (bei 72 % und 62,8 Stunden plausibel, aber **nicht geprüft** – die Steam-Daten sagen nichts über ein einzelnes Konto), dann liegt seine Grenze bei **17,8 %** Quote, und es fehlen ihm:

`washcar_10` (14,6) · `dragRace_10Race` (13,5) · `repaircar_100` (12,9) · `dragRace_10Win` (11,6) · `busted` (10,5) · `dragRace_1WinCar` (9,5) · `gascar_10` (8,7) · `paintcar_100` (8,7) · `stole_1car` (6,8) · `gascar_50` (4,6) · `sellmetal_100` (4,3) · `gascar_100` (4,3) · `washcar_50` (2,0) · `auction_10PutCar` (1,7) · `washcar_100` (1,0) · `stole_10car` (0,9)

**13 der 16 fehlenden Erfolge sind Grind-Serienstufen.** Nur drei sind etwas anderes (`busted`, `dragRace_1WinCar`, `stole_1car`), und auch die hängen an Nebensystemen.

**Das ist die wichtigste Einzelbeobachtung dieser Recherche.** Ein Spieler mit 62,8 Stunden – weit über dem, was die meisten Käufer investieren – hat alles erledigt, was eine Entscheidung war. Was ihn noch halten könnte, ist ausschließlich Wiederholung. Ihm ist nicht der Inhalt ausgegangen, sondern **die Art von Inhalt**. Dass die Stimmung in seiner Aufnahme nach Minute 12 kippt und dass er bei 72 % stehen bleibt, sind dasselbe Problem in zwei Zeitmaßstäben.

### 7.6 Was wir daraus für Pacing und Grind-Vermeidung lernen

1. **Der Einstieg ist nicht das Problem.** 88,4 % holen den ersten Erfolg (Genre-Median 76,3 %). Das Onboarding von Car For Sale Simulator funktioniert; die ersten acht Erfolge liegen alle über 67 %. Diese Dichte in den ersten Minuten sollten wir **übernehmen**.
2. **Nach der Erstmal-Phase bricht die Struktur weg.** Alle 17 Erstmal-Aktionen sind nach wenigen Stunden erledigt. Danach existiert keine zweite Fortschrittsform. Wir brauchen für die Stunden 5 bis 50 etwas anderes als Zähler – dort gehören Hauptquest, Nebenquests, Spezialisierung und Sammlung hin.
3. **Zähler auf Nebentätigkeiten sind verbrannte Arbeit.** `washcar_100` erreicht 1,0 %. Jede Stunde Entwicklungszeit für solche Erfolge ist an 99 % der Käufer vorbei investiert.
4. **Zähler auf Kerntätigkeiten funktionieren.** `bargain` hält 65,8 %. Wenn gezählt wird, dann das, was man sowieso tut.
5. **Vier Stufen sind zu viele.** Von den sieben vierstufigen Serien halten fünf unter 35 %. Die zweistufige `officeUG` hält 79,4 %, die einzige Serie in Supermarket Simulator 96,1 %.
6. **Eine glatte Quotenkurve ist ein Warnzeichen**, kein gutes Zeichen: sie zeigt gleichmäßiges Wegsickern statt erreichbarer Ziele.
7. **Privatleben ist unbesetzt.** Ein einziger Erfolg (`buyahouse`, 46,1 %) – und der wird von fast der Hälfte geholt, obwohl er mit dem Autohandel nichts zu tun hat. Das ist ein Hinweis darauf, dass Spieler so etwas gerne annehmen.
8. **Der häufigste Erfolg belohnt einen Fehler** (`fraud`, betrogen werden, 88,4 % – unsichere Zuordnung, siehe 7.1). Falls das stimmt: Spieler nehmen Erfolge für *Lehrmomente* bereitwillig an. Ein Erfolg muss keine Leistung sein; „du hast begriffen, wie dieses Spiel dich reinlegt“ reicht.

---

## 8. Kalibrierungsempfehlung für die Erfolge in „Autohaus“

Alles in diesem Abschnitt ist **Vorschlag (Claude, autorisiert)**: konfigurierbar bauen, im Dokument kennzeichnen, jederzeit änderbar. Die Zahlen sind **Platzhalter**, aber jeweils aus den Daten begründet.

### 8.1 Zielverteilung der Seltenheit

Drei Maßstäbe aus den Daten, dann unser Ziel:

| Stufe | alle 39 Spiele (gepoolt) | Gruppe handel_laden | die 8 gut getakteten Spiele¹ | **Ziel „Autohaus“** |
|---|---|---|---|---|
| über 50 % | 13,6 % | 14,4 % | 27,0 % | **25 %** (≈ 12 Erfolge) |
| 20–50 % | 23,4 % | 23,2 % | 42,3 % | **30 %** (≈ 15 Erfolge) |
| 5–20 % | 24,5 % | 30,1 % | 26,5 % | **30 %** (≈ 15 Erfolge) |
| unter 5 % | **38,5 %** | **32,3 %** | **4,2 %** | **15 %** (≈ 8 Erfolge) |

¹ Spiele mit höchstens 10 % der Erfolge unter 5 % (n = 551 Erfolge): PowerWash Simulator 2, Dave the Diver, Vampire Survivors, Internet Cafe Simulator 2, PowerWash Simulator, Potionomics, PlateUp!, Papers, Please. Einzelwerte in `ergebnisse.json`.

**Begründung:** Wir orientieren uns bewusst **nicht** am Genre-Durchschnitt, sondern zwischen Durchschnitt und Bestgruppe. Ein Drittel toter Erfolge (wie in unserer Gruppe üblich) ist verschwendete Arbeit; 4 % wie bei den Besten ist für ein Spiel mit Langzeitzielen zu glatt – ein paar echte Spitzen soll es geben. **15 % unter 5 %** heißt bei 50 Erfolgen: 8 Erfolge sind für die Spitze, 42 sind für normale Spieler erreichbar.

Die vier Stufen sind bewusst grob. Wichtiger als das Treffen der Prozentzahlen ist die **Reihenfolge**: Die oberste Stufe muss die ersten 30 bis 60 Minuten abdecken, die unterste darf nicht an Wiederholungszählern hängen.

### 8.2 Sinnvolle Gesamtzahl

**Empfehlung: 45 bis 55 Erfolge zum Release, mit Platz für Erweiterungen.**

Begründung aus den Daten:
- Median der Gruppe handel_laden: **50**. Car For Sale Simulator: 57. Median der acht gut getakteten Spiele: **43**.
- Die Zahl selbst wirkt nicht auf die Quoten (Abschnitt 3.3, Korrelation −0,06). Wir brauchen also keine künstliche Begrenzung.
- **Wichtiger als die Zahl: vollständig zum Release.** Software Inc. (15 Erfolge, Mittelwert 1,15 %, höchste Quote 7,8 %) zeigt, was passiert, wenn Erfolge erst nach Jahren Early Access kommen: die Statistik ist dauerhaft kaputt und die Alt-Besitzer holen nichts nach.
- Spätere Erweiterungen sollen eigene Erfolge mitbringen. Dann aber bitte nachrechnen: DLC-Erfolge senken die sichtbare Gesamtquote (Abschnitt 2.4).

### 8.3 Rolle von Serien mit Fortschrittsanzeige

Serien sind **nicht** grundsätzlich schlecht – `bargain` hält 65,8 %, `officeUG` 79,4 %, die Serie in Supermarket Simulator 96,1 %. Sie sind schlecht, wenn sie falsch gesetzt sind. Regeln (Vorschlag):

1. **Höchstens zwei Stufen pro Serie, in Ausnahmefällen drei.** Datenbeleg: von den sieben vierstufigen Serien in Car For Sale Simulator halten fünf unter 35 %; die zweistufige hält 79,4 %. Über alle Spiele: Verbleib-Median 23,9 %.
2. **Keine Stufe über 25 Wiederholungen.** Die 50er- und 100er-Stufen des Vorbilds liegen fast alle unter 10 % (`washcar_50` 2,0, `washcar_100` 1,0, `gascar_100` 4,3, `sellmetal_100` 4,3, `paintcar_100` 8,7, `gascar_50` 4,6).
3. **Zähler nur auf Kerntätigkeiten**, die bei gutem Spiel ohnehin anfallen: Autos kaufen, verkaufen, verhandeln, prüfen. **Nie** auf Handgriffe wie Waschen, Tanken, Polieren.
4. **Fortschrittsanzeige ist Pflicht, nicht Zierde.** Steam zeigt Fortschritt nur, wenn wir ihn melden. Ein unsichtbarer Zähler ist eine versteckte Aufgabe. Der Fortschritt soll **im Spiel** sichtbar sein (Geschäftsbuch/Statistikseite), nicht nur im Steam-Overlay.
5. **Höchstens ein Viertel aller Erfolge in Serien.** Car For Sale Simulator: 82,5 % in Serien (Verbleib 34,1 %). Shop Titans: 89,4 % (10,3 %). Vampire Survivors: 11,5 % (77,8 %). Supermarket Simulator: 13,3 % (96,1 %). Der Zusammenhang ist in dieser Stichprobe deutlich.
6. **Stufen über eine Zahlenschwelle hinaus ersetzen durch Qualitätsschwellen.** Statt „verkaufe 100 Autos“ besser „verkaufe ein Auto mit über 40 % Gewinn, ohne einen Mangel zu verschweigen“. Das ist eine Entscheidung, keine Wiederholung – und es passt zum Alleinstellungsmerkmal Fahrzeughistorie (KONZEPT §6.1).

### 8.4 Erwartung für den letzten Erfolg und die 100-Prozent-Quote

| Maßstab | Wert |
|---|---|
| seltenster Erfolg, Median aller 39 Spiele | **1,00 %** |
| seltenster Erfolg, Median handel_laden | 1,00 % |
| Spiele mit seltenstem Erfolg unter 1 % | 48,7 % |
| seltenster Erfolg, Median der 8 gut getakteten Spiele | **4,35 %** |
| bester Wert im Feld (PowerWash Simulator 2) | 12,30 % |
| **Ziel „Autohaus“: seltenster Erfolg** | **nicht unter 3 %** |

**Erwartungsmanagement, klar gesagt:** Die 100-Prozent-Quote ist **immer kleiner oder gleich** der Quote des seltensten Erfolgs. Bei einem Zielwert von 3 % heißt das: **höchstens 3 von 100 Besitzern** werden alles haben, realistisch 1 bis 2. Das ist in diesem Genre das erreichbare Maximum und liegt bereits über dem Median (1,0 %).

Daraus folgt eine Designregel: **Die Erfolgsliste darf nicht auf 100 % hin entworfen werden.** Sie muss bei **60 bis 75 %** befriedigend sein – das ist der Bereich, in dem engagierte Spieler wie der Inhaber (72 %) landen. Konkret:
- Der **letzte Erfolg** soll eine erkennbare Meisterschaft sein (ein schweres, aber faires Ziel), **kein** Zähler. Der seltenste Erfolg des Vorbilds ist „10 Autos stehlen“ (0,9 %) – eine Wiederholung auf einem Nebensystem. Das ist der schlechtest mögliche Abschluss einer Liste.
- Es soll **keine Erfolge geben, die vom Zufall allein abhängen**, und keine, die nur mit sehr viel Zeit erreichbar sind (Leitplanke: kein sinnloses Wiederholen).
- **Vorsicht bei verpassbaren Erfolgen:** nichts, was nach einer bestimmten Entscheidung für immer unerreichbar ist, ohne dass der Spieler es vorher wissen konnte. Nicht in dieser Recherche belegt, aber eine bekannte Quelle von Frust – und mit unserem deterministischen Regelkern (KONZEPT §11) ohnehin gut vermeidbar.

### 8.5 Warnung vor Grind-Erfolgen, mit Zahlenbeleg

Zum Vorlegen, wenn die Versuchung kommt, „noch eine 100er-Stufe“ einzubauen:

| Beleg | Zahl |
|---|---|
| Verbleib bis zur letzten Serienstufe, Median über 131 Serien | **23,9 %** |
| Anteil der Serien, bei denen weniger als ein Viertel ankommt | **51,1 %** |
| Anteil der Serien, bei denen weniger als ein Zehntel ankommt | **27,5 %** |
| `washcar_1` → `washcar_100` in Car For Sale Simulator | 55,9 % → **1,0 %** (Verbleib 1,8 %) |
| `gascar_1` → `gascar_100` | 40,8 % → **4,3 %** |
| `paintcar_1` → `paintcar_100` | 69,8 % → **8,7 %** |
| Anteil Grind-Serienstufen an den 57 Erfolgen des Vorbilds | **61,4 %** |
| Davon, die der Inhaber bei 62,8 Stunden **nicht** hat | 13 von 16 fehlenden Erfolgen |
| Spiel mit dem höchsten Serienanteil (Shop Titans, 89,4 %) – Verbleib | 10,3 % |
| Spiel mit dem niedrigsten Serienanteil (Supermarket Simulator, 13,3 %) – Verbleib | 96,1 % |

**In einem Satz:** Ein 100er-Grind-Erfolg wird von etwa 1 bis 9 % der Käufer erreicht; dieselbe Entwicklungszeit in eine Nebenquest oder einen Privatleben-Erfolg gesteckt erreicht, nach dem Maßstab der Erstmal-Aktionen (mittlere Quote 34,9 %) und der gut getakteten Spiele, ein Vielfaches davon.

### 8.6 Daraus abgeleitete Zusammensetzung (Skizze, Platzhalter)

Nur als Rahmen für die Erfolgsliste selbst; die gehört in eine eigene Ausarbeitung. Verteilung auf **50** Erfolge:

| Art | Anzahl | Zielstufe | Begründung aus den Daten |
|---|---|---|---|
| Erste Schritte (erstes Auto kaufen, prüfen, reparieren, verkaufen, verhandeln) | 8 | über 50 % | Vorbild macht das richtig: erste acht Erfolge alle über 67 % |
| Lehrmomente (ersten versteckten Mangel entdeckt, erstmal selbst hereingefallen, erste Reklamation überlebt) | 4 | 30–60 % | `fraud` ist mit 88,4 % der häufigste Erfolg des Vorbilds |
| Hauptquest-Abschnitte (Kapitelenden) | 6 | 15–45 % | Vorbild hat **0** davon; glatte Quotenkurve = keine Ziele (7.4) |
| Nebenquests (Hochzeitsauto, Firmenflotte, Klassiker-Suche) | 8 | 10–40 % | Vorbild hat **0** davon |
| Meisterschaft/Herausforderung (Gewinnspanne, Ehrlichkeitsquote, Gutachten ohne Fehler) | 6 | 5–25 % | Qualitätsschwellen statt Zähler (8.3 Punkt 6) |
| Sammlung mit Teilschritten (Fahrzeugtypen, Marken, Spezialisierungen) | 6 | 10–35 % | Sammlungen haben die niedrigste mittlere Quote (9,9 %) → **nur** mit Teilschritten |
| **Privatleben** (erste Wohnung, Umzug, Führerschein-Erweiterung, eigenes Auto behalten, Urlaub) | 6 | 20–55 % | Vorbild hat **einen** (`buyahouse`, 46,1 %) – und der wird gut angenommen |
| Zählserien, höchstens zweistufig, nur Kerngeschäft | 4 | 25–60 % | `bargain` hält 65,8 %, `washcar` 1,8 % |
| Entdeckung/Humor | 2 | 5–30 % | im Feld stark untererfasst, im Vorbild praktisch nicht vorhanden |

Das ergibt **Serienanteil 8 %** (4 von 50) statt 82,5 % beim Vorbild, und **keinen einzigen** Erfolg, der eine Tätigkeit mehr als 25-mal verlangt.

---

## 9. Grenzen dieser Recherche – was fehlt und was nicht geprüft ist

**Lücken in den Daten:**
1. **Keine lokalisierten Namen und Beschreibungen** für die meisten Erfolge. `GetSchemaForGame` braucht einen Steam-API-Schlüssel (Abruf ohne Schlüssel am 2026-11-27: HTTP 400). Deshalb sind 62,5 % aller Erfolge als Typ `unklar` eingestuft und die Beschreibungen in Abschnitt 7.1 größtenteils **abgeleitet statt belegt**. **Mit einem kostenlosen Steam-Schlüssel schließbar.**
2. **DLC-Erfolge nicht herausgerechnet.** Die Schnittstelle sagt nicht, welcher Erfolg zu welchem DLC gehört. Spiele mit viel DLC (Car For Sale Simulator: 5, Civilization VI, Cities: Skylines) haben dadurch systematisch zu niedrige Quoten. Umfang des Effekts: **unbekannt**.
3. **Keine Spielzeitdaten.** Wir wissen, *wie viele* einen Erfolg haben, nicht *wann* oder nach wie vielen Stunden. Alle Aussagen über „Pacing“ und „Abbruchstellen“ sind daher **Schlüsse aus der Quotenreihenfolge**, nicht gemessene Verläufe. Die Reihenfolge der Quoten ist ein guter, aber kein perfekter Ersatz für die Reihenfolge im Spiel.
4. **Keine Daten über Nicht-Erfolgs-Abbrüche.** Wer aufhört, ohne einen Erfolg zu verpassen, ist unsichtbar.
5. **Nur 39 Spiele.** Für die Gruppenvergleiche sind das 4 bis 15 Spiele je Gruppe – genug für eine Richtung, zu wenig für belastbare Gruppenstatistik.
6. **Keine Prüfung gegen Rezensionen oder Verkaufszahlen.** Ob freundliche Erfolgsquoten mit besseren Bewertungen zusammenhängen, ist mit diesen Daten **nicht** untersucht. Das wäre die nächste sinnvolle Frage.

**Ausdrücklich nicht geprüft / unsicher:**
- Ob `fraud` wirklich „einmal betrogen werden“ bedeutet (Abschnitt 7.1, Fußnote). Die Quote über der von `buycar_1` ist auffällig und ungeklärt.
- Die Beschreibung von `busted` – **nicht gefunden**.
- Ob der Inhaber tatsächlich die 41 häufigsten Erfolge hat (Abschnitt 7.5). Die Annahme ist plausibel, aber Steam-Globaldaten sagen nichts über ein einzelnes Konto. Das lässt sich in zwei Minuten klären, indem er seine Erfolgsseite ansieht – und es würde Abschnitt 7.5 von „plausibel“ auf „belegt“ heben.
- Ob die drei Spiele ohne Quoten wirklich keine Erfolge haben (Abschnitt 2.3).
- Die Zuordnung „Supermarket Simulator = App 2670630“ bei zwei gleichnamigen Apps (Abschnitt 2.3).
- WeMod nennt 64 Erfolge für Car For Sale Simulator, Steam 57. Wir folgen Steam; der Widerspruch ist **nicht** aufgeklärt.
- Die Gruppeneinteilung in Abschnitt 4 ist eine **Einschätzung**, kein Steam-Merkmal.

**Was aus dieser Recherche belastbar ist:** die Quoten selbst (zwei unabhängige Steam-Endpunkte, konsistent, mit der Eigenmessung des Inhabers übereinstimmend), die Verteilungsform, die Serien-Verbleibsrechnung für Serien mit erkennbaren Namen, und die Tatsache, dass Car For Sale Simulator keine Story-, Sammlungs- und Herausforderungs-Erfolge hat (das folgt aus den internen Namen und ist am Vorhandensein der 10 lokalisierten Store-Namen gegengeprüft).

---

## 10. Dateien und Quellen

**Erzeugte Dateien:**
- `/home/user/MMO/Autohaus/docs/recherche/R7-Erfolgsquoten-Benchmark.md` – dieses Dokument
- `/home/user/MMO/Autohaus/benchmark/rohdaten/<appid>.json` – 42 Rohdatensätze, Abruf 2026-11-27, mit Quell-URLs und App-ID-Auflösung
- `/home/user/MMO/Autohaus/benchmark/auswertung.py` – Auswertung, offline, nur Standardbibliothek
- `/home/user/MMO/Autohaus/benchmark/ergebnisse.json` – Ergebnis der Auswertung
- `/home/user/MMO/Autohaus/benchmark/test_auswertung.py` – 43 Tests (am 2026-11-27 alle grün)

**Steam-Endpunkte (Stufe A, alle am 2026-11-27 abgerufen):**
- `https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=APPID&format=json`
- `https://store.steampowered.com/api/appdetails?appids=APPID&l=german`
- `https://store.steampowered.com/api/storesearch/?term=NAME&l=german&cc=de`

**Drittquellen für Erfolgsbeschreibungen (Stufe C, per WebSearch am 2026-11-27):**
- TrueAchievements – Einzelseiten zu „First Purchase“, „First Theft“, „First Tune“, „First Drift“, „Paint Pro“, „Tuning Master“, „Master Decorator“, „Auction Master“: https://www.trueachievements.com/a614521/first-purchase-achievement , https://www.trueachievements.com/a614576/first-theft-achievement , https://www.trueachievements.com/a614558/first-tune-achievement , https://www.trueachievements.com/a614534/first-drift-achievement , https://www.trueachievements.com/a614545/paint-pro-achievement , https://www.trueachievements.com/a614561/tuning-master-achievement , https://www.trueachievements.com/a614533/master-decorator-achievement , https://www.trueachievements.com/a614575/auction-master-achievement
- WeMod – Erfolgsliste „Car For Sale Simulator 2023“ (nennt 64 Erfolge, Widerspruch zu Steam): https://www.wemod.com/cheats/car-for-sale-simulator-2023-trainers/achievements
- VGTimes – Erfolgsliste (russisch): https://vgtimes.ru/games/car-for-sale-simulator-2023/achievements-and-trophies/
- TrueAchievements – „Car Mechanic Simulator 2021: Grindy/repetitive achievements“ (Belegstelle dafür, dass Grind-Erfolge in diesem Genre als eigenes Problem gelten): https://www.trueachievements.com/game/Car-Mechanic-Simulator-2021/walkthrough/5

**Nicht erreichbar / nicht genutzt:** `GetSchemaForGame` (API-Schlüssel nötig, HTTP 400). Direktabrufe sind in dieser Umgebung nur für `store.steampowered.com` und `api.steampowered.com` möglich; alle anderen Hosts sind gesperrt, Drittquellen daher nur über WebSearch-Zusammenfassungen und entsprechend als Stufe C geführt.

**Bezug zum Konzept:** KONZEPT.md §7 (Fortschritt ohne sinnloses Wiederholen), §6.1 (Fahrzeughistorie als Quelle für Qualitätsschwellen statt Zähler), §6.8 (Ereignisse und Aufträge), §9 (Onboarding, erste 15 Minuten), §10 (Qualitätsziele messbar machen). Abschnitt 8 dieses Dokuments ist der Zahlenunterbau für §7.
