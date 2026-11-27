# R10 – Das „Noch ein Tag"-Muster, Rückmeldung und Spielgefühl in Spielen ohne Glücksspiel

**Stand:** 2026-11-27 · **Verfasser:** Claude (Recherche R10 zum Projekt „Autohaus")
**Auftrag:** Welche konkreten Muster erzeugen in Tycoon-, Shop-, Aufbau- und Management-Spielen das Gefühl „noch eine Runde, noch ein Tag"? Welche Muster zerstören es? Daraus Gestaltungsregeln und eine Prüfliste für die erste Spielstunde.

**Statuskennzeichnung:** **A** = amtliche Quelle, Studie oder selbst erhobene Primärdaten · **B** = Fachpresse, Entwicklerbericht, Hochschularbeit · **C** = Blog, Wiki, Einzelstimme, unklare Herkunft · **Vorschlag (Claude)** = meine Empfehlung, nicht belegt, jederzeit änderbar · **Offen** = Datenlage fehlt · **Ungeprüft** = Aussage aus meiner Sachkenntnis, heute **nicht** mit Quelle belegt.

---

## 0. Methodische Einschränkung – bitte zuerst lesen

Diese Datei hält die Methodik **nicht** ein, die die Aufgabe verlangt. Das muss vorne stehen, nicht im Anhang.

| Verlangt | Tatsächlich | Folge |
|---|---|---|
| mindestens 12 WebSearch-Anfragen (deutsch/englisch) | **0 ausgeführt, 1 versucht** | Keine Zitate aus Spielerberichten, Rezensionen, Entwicklervorträgen oder Postmortems, die ich selbst gelesen hätte |
| kurze Zitate mit Quelle aus Rezensionen und Vorträgen | **nicht möglich** | Abschnitte H–N stützen sich auf eigene Messdaten, auf die Parallelrecherchen R3/R4/R6/R8 und – ausdrücklich gekennzeichnet – auf meine Sachkenntnis |

**Grund:** Das Websuchwerkzeug hat die einzige Anfrage mit der Meldung abgelehnt, das Budget dieses Arbeitslaufs sei aufgebraucht (Grenze 200 Suchen je Lauf, **geteilt von allen Agenten dieses Laufs**). Die Recherchen R1 bis R8 liefen vor mir in denselben Ordner und haben das Budget verbraucht (R8 allein nennt 35 Suchen, R3 und R4 ähnlich viele). Für R10 war nichts übrig. Ein Umweg über `curl`, Leseproxys oder Archivdienste ist ausdrücklich untersagt und wurde nicht versucht.

**Was ich stattdessen getan habe – und es ist nicht wenig:** Ich habe die Fragestellung auf **selbst erhobene Primärdaten** umgestellt. Über die beiden erlaubten Steam-Schnittstellen habe ich am 2026-11-27 die globalen Erfolgsquoten von **41 Spielen mit auswertbaren Daten** abgerufen (zusammen rund 3.000 Einzelerfolge) und daraus **Abbruchkurven** berechnet: Wie viele Spieler machen den zweiten, zehnten, fünfzigsten Schritt einer Tätigkeit noch mit? Das beantwortet die Kernfrage dieser Recherche – welche Muster tragen, welche brechen ab – **mit Zahlen statt mit Zitaten**. Abschnitte B bis G sind damit die belastbarsten dieser Datei; sie stehen auf Stufe **A**.

**Zweiter Fehlschlag, offen benannt:** Die Steam-Rezensionsschnittstelle (`store.steampowered.com/appreviews/<appid>?json=1`) antwortet aus dieser Umgebung durchgehend mit **HTTP 302** auf die Startseite – in fünf Varianten versucht (mit und ohne Weiterleitung, mit Sprach-, Länder- und Cookie-Angaben). Deshalb gibt es in dieser Datei **keine wörtlichen Spielerzitate**. Das ist die schmerzlichste Lücke, denn „noch ein Tag" ist ein Gefühl, über das Spieler selbst am besten Auskunft geben. Abschnitt V listet die 14 Suchanfragen, die nachzuholen sind.

---

## A. Kurzfassung – die zwölf wichtigsten Befunde

| Nr | Befund | Stufe | Quelle |
|---|---|---|---|
| 1 | **Spieler wiederholen Entscheidungen bereitwillig und Pflichtarbeit nicht.** Im selben Spiel, bei denselben Schwellen (1/10/50/100): Verhandeln hält von 1 auf 10 **94 %** der Spieler, Autowaschen **26 %**, Tanken **21 %**. Faktor 4 bis 4,5. | **A** | Q1, eigene Messung |
| 2 | **Ausbauschritte kosten weit mehr Spieler als Wiederholungen.** Supermarket Simulator: 100 Kassiervorgänge **87,9 %**, aber die vierte Lizenz **29,9 %** und „Kassierer einstellen" **3,1 %**. | **A** | Q1 |
| 3 | **Je Kapitel oder großem Abschnitt gehen 15 bis 25 % der verbleibenden Spieler verloren** – erstaunlich stabil über verschiedene Spiele (Potion Craft 74–89 % je Kapitel, DREDGE 81–91 %). Planungswert: **75–85 % Haltequote je Abschnitt**. | **A** | Q1 |
| 4 | **Die erste Abbruchkante ist riesig und sehr unterschiedlich gestaltet.** Vom ersten zum zweiten Erfolg bleiben im Median **93 %**, in den schlechtesten Fällen aber nur 35 % (House Flipper) bzw. 62 % (Two Point Hospital). | **A** | Q1 |
| 5 | **Feinstufige, früh verteilte Leitern halten am besten.** Gas Station Simulator: 101 Erfolge, Median **54,6 %** – der höchste Wert im ganzen Feld. Dagegen Two Point Hospital **2,0 %**, Cities: Skylines **1,6 %**. | **A** | Q1 |
| 6 | **Erfolgsdaten messen nicht den Sog.** Civilization VI – der Urtyp des „nur noch eine Runde" – hat den schlechtesten Wert des Feldes (Median 1,6 %, 77 % der Erfolge unter 5 %). Stardew Valleys häufigster Erfolg erreicht nur **62,6 %**. Der Sog kommt aus der **Tagesstruktur**, nicht aus Erfolgen. | **A** | Q1, Abschnitt G |
| 7 | **Pflichtarbeit ist nicht grundsätzlich schädlich – sie schadet, wenn sie neben der Entscheidungsschleife liegt.** In Gas Station Simulator halten Fegen (96 %) und Müll (90 %) gut, weil sie *die* Schleife sind; in Car For Sale Simulator bricht Waschen ein, weil es nur Beiwerk zum Handel ist. | **A/Vorschlag** | Q1, Widerspruch W1 |
| 8 | **Rückschläge wirken 2- bis 3-mal stärker als Fortschritt.** Die praktisch folgenreichste Zahl für den Abendbericht: ein roter Tag muss immer ein nahes Teilziel sichtbar lassen. | **A** | R8/Q6 (übernommen) |
| 9 | **Zielnähe beschleunigt messbar** (Kaffeekarten-Feldversuch ≈20 %), und ein geschenkter Vorsprung fast verdoppelt die Abschlussquote (34 % gegen 19 %). | **A** | R8/Q7, R8/Q8 (übernommen) |
| 10 | **Auf den Zeigarnik-Effekt sollte man nicht bauen.** Metaanalyse 2025 über 59 Arbeiten: kein Erinnerungsvorteil für Unfertiges, wohl aber eine Tendenz zur **Wiederaufnahme**. Offene Schleifen also fürs Weitermachen gestalten, nicht fürs Erinnern. | **A** | R8/Q10 (übernommen) |
| 11 | **Zufallsbelohnungen sind in Spielstudien kaum besser als feste.** Der Verzicht auf Glücksspielmechanik kostet nach Datenlage wenig. | **A** | R8/Q48 (übernommen) |
| 12 | **Mein Abruf reproduziert die Zahlen des Inhabers exakt** (alle zehn Werte, Mittel 38,46 % gegen seine 38,5 %). Die Messmethode ist damit gegengeprüft. | **A** | Q1 gegen Q6 |

---

## B. Was ich selbst gemessen habe – Methode

**Abruf am 2026-11-27**, nur Standardbibliothek von Python 3.13, nur die beiden erlaubten Hosts:

1. `api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=<appid>` – globale Freischaltquoten aller Erfolge eines Spiels, ohne Schlüssel.
2. `store.steampowered.com/api/appdetails?appids=<appid>` – Name, Erscheinungsdatum, Preis, Erfolgszahl, bis zu zehn Anzeigenamen.
3. `store.steampowered.com/api/storesearch/?term=<name>` – zur Auflösung der Appids.

**Fehler, den ich dabei gemacht und korrigiert habe:** Fünf meiner zunächst geratenen Appids waren falsch und lieferten Daten **anderer** Spiele (1066780 ist Transport Fever 2, nicht Two Point Campus; 1217060 ist Gunfire Reborn, nicht Gloomhaven; 1601970 ist Tunguska, nicht Gas Station Simulator; 2201280 und 3054890 sind Zubehörpakete). Ich habe deshalb jede Appid über die Store-Suche gegengeprüft und jede Zeile **mit dem Namen aus dem Store** benannt, nicht mit meinem Etikett. Wer meine Tabellen weiterverwendet, bekommt damit das Spiel, das wirklich gemessen wurde. Zwei Zeilen heißen deshalb „Moonlighter 2" und „Graveyard Keeper 2" – die Store-Suche liefert die Nachfolger zuerst; die Erstteile sind **nicht** gemessen.

**Was diese Daten können:** Sie zeigen, an welchem **Schritt** Spieler aussteigen, über die gesamte Käuferschaft eines Spiels.

**Was sie nicht können** – vier Einschränkungen, die jede Deutung begrenzen:

- **Keine Zeitachse.** Die Daten sagen nichts über Minuten. Die Frage „warum kippt die Stimmung nach Minute 12" ist mit ihnen **nicht** beantwortbar, nur umkreisbar.
- **Nenner ist die Käuferschaft, nicht die Spielerschaft.** Wer kauft und nie startet, drückt alle Quoten. Deshalb sind Quervergleiche zwischen Spielen schwächer als Vergleiche **innerhalb** eines Spiels.
- **Erfolgsplatzierung verzerrt alles.** Ein Spiel mit lauter Spätzielen hat niedrige Quoten, auch wenn es Spieler hervorragend hält (Stardew Valley, Civilization). Der Median misst **Erfolgsgestaltung**, nicht Bindung.
- **Nachträglich eingebaute Erfolge täuschen.** Valheim (höchster Erfolg 20,5 %) und Software Inc. (7,8 %) sind Datenartefakte: Die Erfolge kamen lange nach dem Verkaufsstart, die Altkäufer erscheinen als Abbrecher. **Beide Zeilen nicht als Bindungsmaß lesen.**

Die Unterschiede **innerhalb eines Spiels** – gleiche Spieler, gleiche Zählweise – sind von all dem kaum betroffen. Darauf stützen sich die Abschnitte D bis F, und deshalb sind sie der Kern dieser Recherche.

---

## C. Die Abbruchkante: Tabelle aller 41 gemessenen Spiele

Gelesen wird so: **„höchster"** ist der am häufigsten freigeschaltete Erfolg, meist der erste Schritt überhaupt. **„2./1."** ist die Haltequote von dort zum zweithäufigsten – das grobe Maß für die erste Kante. **„Median"** sagt, wie breit die Erfolge über die Spielerschaft streuen; hoch heißt früh und feinstufig verteilt, niedrig heißt spät und grobstufig.

| Spiel | Appid | Store-Erscheinen | Erfolge | höchster | 2. | 2./1. | Median | unter 5 % |
|---|---|---|---|---|---|---|---|---|
| Gas Station Simulator | 1149620 | 15 Sep 2021 | 101 | 93,9 % | 93,1 % | 99 % | **54,6 %** | 15 (15 %) |
| Schedule I | 3164500 | 24 Mar 2025 | 13 | 95,8 % | 88,2 % | 92 % | **51,8 %** | 0 (0 %) |
| Stacklands | 1948280 | 8 Apr 2022 | 36 | 99,1 % | 98,8 % | 100 % | **46,9 %** | 0 (0 %) |
| Moonlighter 2: The Endless Vault | 2350790 | 2 Sep 2026 | 56 | 98,1 % | 93,1 % | 95 % | **44,2 %** | 4 (7 %) |
| Car For Sale Simulator | 2248760 | 1 Nov 2024 | 57 | 88,4 % | 87,9 % | 99 % | **41,0 %** | 7 (12 %) |
| DREDGE | 1562430 | 30 Mar 2023 | 60 | 96,6 % | 78,0 % | 81 % | **37,8 %** | 0 (0 %) |
| Graveyard Keeper 2 | 4358690 | 22 Sep 2026 | 38 | 95,8 % | 93,1 % | 97 % | **35,2 %** | 0 (0 %) |
| DAVE THE DIVER | 1868140 | 28 Jun 2023 | 56 | 87,3 % | 87,2 % | 100 % | **34,1 %** | 2 (4 %) |
| Vampire Survivors | 1794680 | 20 Oct 2022 | 243 | 97,8 % | 97,2 % | 99 % | **32,4 %** | 16 (7 %) |
| Punch Club | 394310 | 8 Jan 2016 | 47 | 88,9 % | 87,4 % | 98 % | **31,3 %** | 4 (9 %) |
| Gunfire Reborn | 1217060 | 17 Nov 2021 | 134 | 97,2 % | 97,0 % | 100 % | **30,2 %** | 27 (20 %) |
| Game Dev Tycoon | 239820 | 29 Aug 2013 | 35 | 97,9 % | 96,4 % | 98 % | **27,7 %** | 8 (23 %) |
| Hollow Knight | 367520 | 24 Feb 2017 | 63 | 76,7 % | 71,3 % | 93 % | **25,0 %** | 2 (3 %) |
| TCG Card Shop Simulator | 3070070 | 14 Sep 2026 | 50 | 92,7 % | 92,4 % | 100 % | **23,6 %** | 9 (18 %) |
| Balatro | 2379780 | 20 Feb 2024 | 31 | 89,7 % | 84,3 % | 94 % | **22,4 %** | 5 (16 %) |
| Potion Craft: Alchemist Simulator | 1210320 | 13 Dec 2022 | 29 | 74,7 % | 66,8 % | 89 % | **21,6 %** | 0 (0 %) |
| Car Mechanic Simulator 2021 | 1190000 | 11 Aug 2021 | 46 | 74,3 % | 66,3 % | 89 % | **20,9 %** | 8 (17 %) |
| Spiritfarer: Farewell Edition | 972660 | 18 Aug 2020 | 39 | 65,9 % | 55,2 % | 84 % | **20,4 %** | 1 (3 %) |
| Transport Fever 2 | 1066780 | 11 Dec 2019 | 61 | 64,0 % | 58,1 % | 91 % | **20,3 %** | 12 (20 %) |
| PlateUp! | 1599600 | 4 Aug 2022 | 26 | 80,8 % | 69,6 % | 86 % | **19,0 %** | 2 (8 %) |
| Stardew Valley | 413150 | 26 Feb 2016 | 49 | 62,6 % | 57,6 % | 92 % | **16,4 %** | 12 (24 %) |
| Palworld | 1623730 | 9 Jul 2026 | 75 | 92,5 % | 81,6 % | 88 % | **15,8 %** | 15 (20 %) |
| Factorio | 427520 | 14 Aug 2020 | 88 | 64,4 % | 61,6 % | 96 % | **15,0 %** | 9 (10 %) |
| Supermarket Simulator | 2670630 | 19 Jun 2025 | 15 | 91,5 % | 87,9 % | 96 % | **14,0 %** | 4 (27 %) |
| Startup Company | 606800 | 10 Apr 2020 | 29 | 93,5 % | 85,5 % | 91 % | **13,9 %** | 6 (21 %) |
| Travellers Rest | 1139980 | 28 Jul 2020 | 55 | 53,1 % | 50,7 % | 95 % | **13,0 %** | 14 (25 %) |
| My Time at Portia | 666140 | 15 Jan 2019 | 91 | 90,9 % | 76,1 % | 84 % | **9,6 %** | 32 (35 %) |
| Two Point Campus | 1649080 | 9 Aug 2022 | 48 | 73,5 % | 71,1 % | 97 % | **9,4 %** | 19 (40 %) |
| Shop Titans | 1258080 | 5 May 2020 | 94 | 60,2 % | 59,7 % | 99 % | **9,0 %** | 29 (31 %) |
| Mini Metro | 287980 | 6 Nov 2015 | 73 | 77,3 % | 54,3 % | 70 % | **7,3 %** | 29 (40 %) |
| Frostpunk 2 | 1601580 | 20 Sep 2024 | 79 | 76,1 % | 55,6 % | 73 % | **7,2 %** | 34 (43 %) |
| Sid Meier's Civilization V | 8930 | 23 Sep 2010 | 286 | 88,5 % | 84,3 % | 95 % | **4,1 %** | 153 (53 %) |
| Oxygen Not Included | 457140 | 30 Jul 2019 | 51 | 70,7 % | 51,8 % | 73 % | **3,4 %** | 29 (57 %) |
| Cook, Serve, Delicious! 3?! | 1000030 | 14 Oct 2020 | 57 | 34,5 % | 19,7 % | 57 % | **2,7 %** | 40 (70 %) |
| House Flipper | 613100 | 17 May 2018 | 96 | 90,0 % | 31,4 % | **35 %** | **2,0 %** | 75 (78 %) |
| Two Point Hospital | 535930 | 29 Aug 2018 | 61 | 94,2 % | 58,5 % | **62 %** | **2,0 %** | 42 (69 %) |
| Sid Meier's Civilization VI | 289070 | 20 Oct 2016 | 320 | 74,3 % | 73,4 % | 99 % | **1,6 %** | 246 (77 %) |
| Cities: Skylines | 255710 | 10 Mar 2015 | 135 | 74,2 % | 60,8 % | 82 % | **1,6 %** | 105 (78 %) |
| Valheim *(Artefakt)* | 892970 | 9 Sep 2026 | 53 | 20,5 % | 16,3 % | 80 % | **1,0 %** | 42 (79 %) |
| Software Inc. *(Artefakt)* | 362620 | 1 May 2015 | 15 | 7,8 % | 2,3 % | 29 % | **0,4 %** | 14 (93 %) |

*(Tunguska: The Visitation, Appid 1601970, war ein Fehlgriff meiner Appid-Schätzung und gehört nicht zum Genre; die Zeile ist hier weggelassen, die Rohdaten liegen im Arbeitsordner.)*

**Kennzahlen des Feldes:** Median der Medianquoten **16,4 %**, Spanne 0,4 bis 54,6 %. Haltequote vom ersten zum zweiten Erfolg: Median **93 %**, Spanne 29 bis 100 %.

**Was auffällt:**

- **Cook, Serve, Delicious! 3** ist der härteste Fall: Der häufigste Erfolg erreicht nur **34,5 %** – zwei Drittel der Käufer kommen nie über den ersten Schritt. Ein Spiel mit hohem Anfangstempo und sofortiger Geschicklichkeitsanforderung.
- **House Flipper** verliert zwischen dem ersten Geld (90,0 %) und dem zweiten Schritt (31,4 %) **fast zwei Drittel**. Die Kante liegt direkt hinter dem Einstieg.
- **Two Point Hospital**: „Patient geheilt" 94,2 %, „Klinikstufe 1" 58,5 %, „ein Stern" 23,2 %, „zwei Sterne" 7,9 %. Das Sternsystem, das dem Spiel Struktur geben soll, erreicht kaum jemand. Die Parallelrecherche R4 hat dazu Fachpresse-Stimmen gesammelt („nach 5 Häusern repetitiv", „Drei-Sterne-Grind"); meine Zahlen passen dazu [R4/Q19-20, B].
- Am anderen Ende: **Gas Station Simulator** mit 101 Erfolgen und Median 54,6 %, **Stacklands** mit 36 Erfolgen und Median 46,9 % ohne einen einzigen Erfolg unter 5 %.

---

## D. Kernbefund: Spieler wiederholen Entscheidungen, nicht Pflichtarbeit

Das ist der wichtigste Fund dieser Datei, und er ist sauber, weil er **innerhalb eines Spiels** gemessen ist: dieselben Spieler, dieselbe Spielzeit, und – entscheidend – **dieselben Zählschwellen 1/10/50/100** für jede Tätigkeit. Car For Sale Simulator eignet sich dafür ideal, weil es für neun Tätigkeiten dieselbe Leiter anlegt.

| Tätigkeit | Leiter (Anzahl: Quote) | Haltequote je Stufe | 1. → letzte |
|---|---|---|---|
| **Verhandeln** | 1: 75,8 % → 10: 71,0 % → 50: 57,9 % → 100: 49,9 % | **94 %**, 82 %, 86 % | **66 %** |
| Tuning | 1: 67,5 % → 10: 58,9 % → 50: 41,0 % → 100: 30,4 % | 87 %, 70 %, 74 % | 45 % |
| Dekorieren | 1: 59,4 % → 10: 46,5 % → 100: 35,1 % | 78 %, 75 % | 59 % |
| Einkaufen | 1: 87,9 % → 10: 63,7 % → 50: 45,1 % → 100: 30,5 % | 72 %, 71 %, 68 % | 35 % |
| Verkaufen | 1: 82,4 % → 10: 61,5 % → 50: 44,0 % → 100: 28,6 % | 75 %, 72 %, 65 % | 35 % |
| Reparieren | 1: 80,0 % → 10: 56,8 % → 50: 28,5 % → 100: 12,9 % | 71 %, 50 %, 45 % | 16 % |
| Lackieren | 1: 69,8 % → 10: 42,0 % → 50: 17,8 % → 100: 8,7 % | 60 %, 42 %, 49 % | 12 % |
| **Waschen** | 1: 55,9 % → 10: 14,6 % → 50: 2,0 % → 100: 1,0 % | **26 %**, 14 %, 50 % | **2 %** |
| **Tanken** | 1: 40,8 % → 10: 8,7 % → 50: 4,6 % → 100: 4,3 % | **21 %**, 53 %, 93 % | **11 %** |

[Q1, **A**]

**Die Zahl, die man sich merken muss: 94 gegen 26 gegen 21.** Bei identischer Anforderung („mach das zehnmal") bleiben beim Verhandeln 94 % der Spieler dabei, beim Waschen 26 %, beim Tanken 21 %. Das ist ein Faktor von 4 bis 4,5 – kein Rauschen, sondern der größte Unterschied, den diese Datenlage überhaupt hergibt.

Noch deutlicher über die ganze Leiter: Von denen, die einmal verhandelt haben, verhandeln **49,9 %** hundertmal. Von denen, die einmal gewaschen haben, waschen **1,0 %** hundertmal. Waschen und Tanken sind in diesem Spiel nicht unbeliebt – sie sind **abgewählt**. Spieler erledigen sie einmal, verstehen, dass dort keine Entscheidung wartet, und lassen es.

**Interessant am Rand:** Reparieren hält von 1 auf 10 noch 71 %, bricht dann aber auf 50 % und 45 % ein – stärker als Einkaufen und Verkaufen. Erklärungsvorschlag, nicht belegt: Reparieren ist in diesem Spiel teils Entscheidung (welches Teil, welche Qualität), teils Handarbeit; mit wachsendem Betrieb lohnt es sich, Autos ohne Reparatur weiterzugeben.

### D.1 Die Gegenprobe – und sie widerspricht teilweise

Wenn „Pflichtarbeit bricht ab" ein Gesetz wäre, müsste Gas Station Simulator – ein Spiel, das fast nur aus Pflichtarbeit besteht – dasselbe Bild zeigen. Es zeigt das Gegenteil:

| Leiter | Stufen | Haltequoten | 1. → letzte |
|---|---|---|---|
| Tanken (FUEL) | 1: 88,0 % → 2: 87,3 % → 3: 78,6 % | 99 %, 90 % | 89 % |
| **Fegen** | 1: 87,1 % → 2: 83,8 % → 3: 67,9 % | **96 %**, 81 % | 78 % |
| **Müll** | 1: 88,0 % → 2: 79,0 % → 3: 66,4 % | **90 %**, 84 % | 75 % |
| Bedienen | 1: 86,4 % → 2: 78,5 % → 3: 66,8 % | 91 %, 85 % | 77 % |
| Trinkgeld | 1: 78,0 % → 2: 75,7 % → 3: 66,1 % | 97 %, 87 % | 85 % |
| Garage | 1: 73,5 % → 2: 64,9 % → 3: 56,0 % | 88 %, 86 % | 76 % |
| Waschanlage | 1: 44,6 % → 2: 33,9 % → 3: 26,5 % → 4: 17,7 % → 5: 15,4 % | 76 %, 78 %, 67 %, 87 % | 35 % |
| Auto waschen | 1: 43,2 % → 2: 34,3 % → 3: 19,1 % | 79 %, 56 % | 44 % |
| Schlösser | 1: 79,0 % → 2: 45,0 % → 3: 36,1 % | 57 %, 80 % | 46 % |
| Wohnwagen | 1: 67,1 % → 2: 44,7 % → 3: 26,6 % | 67 %, 60 % | 40 % |
| Ausbau Tankstelle | 1: 83,0 % → 2: 69,7 % → 3: 55,3 % → 4: 37,3 % | 84 %, 79 %, 67 % | 45 % |
| Ausbau Lager | 1: 81,4 % → 2: 63,8 % → 3: 48,8 % → 4: 32,6 % → 5: 27,8 % | 78 %, 76 %, 67 %, 85 % | 34 % |
| Ausbau Werkstatt | 1: 75,8 % → 2: 58,3 % → 3: 44,2 % → 4: 29,5 % → 5: 24,1 % | 77 %, 76 %, 67 %, 82 % | 32 % |
| **Beliebtheit (10 Stufen)** | 78,4 → 77,6 → 73,9 → 70,3 → 63,2 → 45,7 → 28,2 → 15,1 → 9,1 → 6,9 % | 99, 95, 95, 90, 72, 62, 54, 60, 76 % | 9 % |

[Q1, **A**]

**Wichtige Einschränkung:** Die Schwellen hinter `BROOM_01/02/03` sind **unbekannt** – sie können 1/10/50 oder 10/100/1000 bedeuten. Ein direkter Vergleich der Haltequoten zwischen den beiden Spielen ist deshalb **nicht zulässig**. Was zulässig ist: die **Rangfolge innerhalb** von Gas Station Simulator. Und dort steht Fegen oben, nicht unten.

**Die Auflösung des Widerspruchs (Vorschlag, Claude):** Nicht „Handarbeit" entscheidet, sondern **ob die Tätigkeit zur Hauptschleife gehört oder daneben liegt**. In Gas Station Simulator *ist* Fegen das Spiel; es hat eine eigene Leiter, eigene Verbesserungen, es wirkt auf Beliebtheit und Umsatz. In Car For Sale Simulator ist Waschen ein Anhängsel: Es kostet Zeit, hebt den Preis geringfügig und entscheidet nichts. **Dieselbe Handbewegung ist tragend oder lästig, je nachdem, ob eine Rückkopplung daran hängt.** Das ist die wichtigste Gestaltungsfolgerung dieser Datei und als Hypothese formuliert, weil die Schwellen fehlen.

Die Beliebtheitsleiter verdient eigene Beachtung: zehn Stufen, die ersten vier mit 99/95/95/90 % Haltequote. Das ist ein Lehrstück für sichtbares Wachstum – eine **einzige lange Leiter**, die alles andere bündelt und über die halbe Spielzeit trägt, bevor sie bei Stufe 6 bis 8 abknickt.

---

## E. Ausbauschritte kosten mehr als Wiederholungen

Supermarket Simulator hat nur 15 Erfolge, und gerade deshalb ist das Bild so scharf:

| Schlüssel | Quote | Art |
|---|---|---|
| `50_CHECKOUTS` | 91,5 % | Kernschleife |
| `100_CHECKOUTS` | 87,9 % | Kernschleife (Verdoppelung, Haltequote **96 %**) |
| `4_LICENCES` | 29,9 % | **Ausbau** |
| `DOOR_NAME` | 26,3 % | Gestaltung |
| `TAKE_LOAN` | 25,7 % | Finanzierung |
| `PAY_LOAN` | 21,3 % | Finanzierung |
| `PLAY_MUSIC` | 17,2 % | Gestaltung |
| `PAINT_WALLS` | 14,0 % | Gestaltung |
| `PAINT_FLOORS` | 11,4 % | Gestaltung |
| `HIRE_RESTOCKER` | 10,0 % | **Personal** |
| `FRONT_STYLE` | 8,3 % | Gestaltung |
| `PURCHASED_ALL_SECTIONS` | 4,7 % | **Ausbau** |
| `DOOR_POSITION` | 3,7 % | Gestaltung |
| `CATEGORY_SIGN` | 3,5 % | Gestaltung |
| `HIRE_CASHIER` | **3,1 %** | **Personal** |

[Q1, **A**]

**Lesen muss man das so:** Die Kernschleife von 50 auf 100 Kassiervorgänge zu verdoppeln kostet **4 Prozentpunkte**. Der Sprung von dort zur vierten Lizenz kostet **58 Punkte**. Und der klassische Moment, in dem ein Laden zum Betrieb wird – **jemanden einstellen** – wird von **3,1 %** erreicht. Anders gesagt: 97 von 100 Käufern dieses Spiels haben nie erlebt, dass jemand anders die Kasse bedient. Das ganze Wachstumsversprechen des Genres liegt hinter einer Wand.

Die gleiche Form bei TCG Card Shop Simulator, hier mit mehreren Leitern nebeneinander:

| Leiter | Stufen | Haltequoten |
|---|---|---|
| Inhalt freischalten (Kartenpakete) | 92,7 → 87,3 → 69,8 → 50,6 → 38,7 → 30,8 → 22,1 → 17,0 → 3,0 % | 94, 80, 72, 76, 80, 72, 77, 18 % |
| Laden-Stufe | 1: 92,4 % → 2: 56,0 % → 3: 20,1 % → 4: 6,7 % | **61 %, 36 %, 33 %** |
| Sammlung | 1: 83,9 % → 2: 43,1 % → 3: 14,4 % → 4: 7,0 % → 5: 1,6 % | 51, 33, 49, 23 % |
| Gewinn | 1: 65,6 % → 2: 23,3 % → 3: 13,0 % | 36, 56 % |
| Personal | 1: 66,2 % → 2: 22,5 % → 3: 9,1 % | 34, 40 % |
| Fläche | 1: 66,0 % → 2: 35,5 % → 3: 17,4 % | 54, 49 % |

[Q1, **A**]

Die **Inhaltsleiter** (neue Pakete) hält mit 72 bis 94 % je Stufe hervorragend – acht Stufen weit. Die **Betriebsleitern** (Laden-Stufe, Gewinn, Personal, Fläche) halten nur 33 bis 61 %. Spieler folgen gern dem Versprechen „es gibt etwas Neues zu sehen" und ungern dem Versprechen „dein Betrieb wird größer".

Gas Station Simulator zeigt, dass es anders geht: Dort halten die drei Ausbauleitern **67 bis 85 %** je Stufe, weil jede Stufe klein ist und es fünf davon gibt statt vier große.

> **Folgerung (Vorschlag, Claude):** Ausbau in **viele kleine Stufen** zerlegen, die erste innerhalb der ersten Spielstunde, und jede Stufe sofort sichtbar machen. Ein Ausbauschritt, den weniger als die Hälfte der Spieler erreicht, ist für die meisten Käufer **nicht vorhandener Inhalt**.

---

## F. Kapitel- und Tagesleitern: die 75-bis-85-Prozent-Regel

| Spiel / Leiter | Stufen | Haltequoten je Abschnitt |
|---|---|---|
| **Potion Craft**: Kapitel 1–10 | 74,7 → 58,6 → 44,9 → 34,9 → 26,0 → 21,6 → 18,3 → 16,2 → 12,7 → 6,4 % | 78, 77, 78, 74, 83, 85, 89, 78, 50 % |
| **DREDGE**: Kapitel 1–5 | 78,0 → 63,2 → 53,3 → 48,7 → 39,3 % | 81, 84, 91, 81 % |
| **PlateUp!**: Tag 20 / 25 / 30 | 20,8 → 9,9 → 5,9 % | 48, 60 % |
| **Two Point Hospital**: Sterne 1–9 | 23,2 → 7,9 → 3,7 → 2,3 → 1,7 → 1,3 → 1,1 → 0,8 → 0,7 % | 34, 47, 62, 74, 76, 85, 73, 88 % |
| **Two Point Hospital**: Klinikstufe | 58,5 → 18,6 % | 32 % |

[Q1, **A**]

**Der stabilste Befund dieser Datei:** Über zwei sehr verschiedene Spiele hinweg – ein Alchemistenladen und ein Angelspiel mit Horrorthema – liegt die Haltequote je Kapitel bei **74 bis 91 %**, Median etwa **80 %**. Potion Craft verliert von Kapitel zu Kapitel fast genau ein Fünftel, acht Kapitel lang, mit steigender Tendenz (die Treuesten bleiben). Erst das letzte Kapitel kostet die Hälfte.

**Planungswert für uns (Vorschlag):** Mit **75 bis 85 % Haltequote je Kapitel oder großem Abschnitt** rechnen. Begründung der Spannweite: zwei Spiele, zusammen 13 Abschnitte, Werte 74 bis 91 %; die Ränder sind Einzelwerte, der mittlere Bereich ist dicht besetzt. Daraus folgt für eine Hauptquest: **Nach 10 Kapiteln sind 6 bis 20 % der Käufer noch dabei.** Wer am Ende einer zehnteiligen Hauptquest etwas Wichtiges versteckt, versteckt es vor 85 von 100 Käufern.

Die Gegenrechnung bei Two Point Hospital zeigt, wie es schiefgeht: Der Weg vom ersten zum zweiten Stern hält nur **34 %**, der zweite zum dritten **47 %**. Erst danach stabilisiert sich die Kurve bei 73 bis 88 % – weil ab dort nur noch die Übriggebliebenen zählen. **Die Kante liegt ganz vorn, nicht hinten.**

---

## G. Der Widerspruch, der alles relativiert: Erfolgsdaten messen nicht den Sog

Wer nach dem „noch eine Runde"-Gefühl fragt, landet unvermeidlich bei Civilization. Und genau dort versagt mein Messinstrument:

| Spiel | Median | unter 5 % | Ruf |
|---|---|---|---|
| Civilization VI | **1,6 %** | 246 von 320 (77 %) | Urtyp des „nur noch eine Runde" |
| Civilization V | **4,1 %** | 153 von 286 (53 %) | dito |
| Stardew Valley | **16,4 %**, höchster Erfolg nur **62,6 %** | 12 von 49 | Urtyp des „noch ein Tag" |
| Gas Station Simulator | **54,6 %** | 15 von 101 | kein Urtyp von irgendetwas |

[Q1, **A**]

Die beiden Spiele, deren Sog sprichwörtlich ist, stehen in meiner Tabelle unten; ein Tankstellenspiel steht oben. **Das ist kein Fehler der Daten, sondern ihre Grenze.** Civilizations 320 Erfolge sind über Dutzende Völker, Siegarten und Schwierigkeitsstufen gestreut – sie messen Vollständigkeit, nicht Bindung. Stardews häufigster Erfolg ist kein Erster-Tag-Erfolg, sondern ein Geldziel.

**Daraus folgt die wichtigste Einsicht für unser Vorhaben:** Der Sog „noch ein Tag" entsteht aus der **Tagesstruktur** – aus dem Wechsel von Planen, Entscheiden und Abrechnen –, **nicht** aus der Erfolgsliste. Erfolge sind ein *Messinstrument* und ein *Wegweiser*; sie sind nicht der Motor. Wer den Sog über Erfolge baut, baut die Anzeige, nicht den Motor.

Umgekehrt gilt: Wenn man eine gute Tagesstruktur hat, kann man Erfolge **entlang** dieser Struktur legen, und dann messen sie etwas Sinnvolles. Genau das tut Gas Station Simulator mit seinen 101 feinstufigen Erfolgen – und erreicht damit die breiteste Verteilung des gesamten Feldes.

---

## H. Struktur eines Tages: Morgenplan, Mittagsentscheidung, Abendbilanz

**Statushinweis für diesen und die folgenden Abschnitte H bis N:** Hier verlasse ich die Messdaten. Was folgt, stützt sich auf (1) die Parallelrecherchen R3, R4, R6, R8 mit ihren dort belegten Quellen, (2) meine Messdaten, wo sie etwas hergeben, und (3) **meine Sachkenntnis über die genannten Spiele, die ich heute nicht mit Quellen belegen konnte** – diese Stellen sind mit **[ungeprüft]** markiert. Der Inhaber soll genau sehen, wo er mir glaubt und wo er nachprüfen lässt.

### H.1 Warum ein Tag überhaupt wirkt

Ein Spieltag ist eine **abgeschlossene Einheit mit Anfang und Ende**, und darin liegt der Trick: Er erzeugt einen natürlichen Haltepunkt und zugleich einen Grund, ihn zu überschreiten. Wer mitten in einem Tag aufhört, lässt etwas offen; wer einen Tag beendet, hat einen Abschluss – und bekommt sofort die Vorschau auf den nächsten. Der Spieler hört nicht auf, **weil er fertig ist**, sondern weil er einen guten Moment hätte; und genau dort setzt die Vorschau an.

Die Metaanalyse zum Zeigarnik-Effekt (2025, 59 Arbeiten) sagt dazu etwas Wichtiges und Unbequemes: Es gibt **keinen** Erinnerungsvorteil für Unfertiges, wohl aber eine Tendenz zur **Wiederaufnahme** [R8/Q10, A]. Für uns heißt das: Offene Schleifen funktionieren nicht, weil man sie *nicht vergisst*, sondern weil man sie, wenn man wieder davorsitzt, *weitermachen will*. Daraus folgt eine konkrete Regel: Die offene Schleife muss beim **Wiedereinstieg sichtbar** sein, nicht beim Aufhören. Ein „Du hast noch ein Auto in der Werkstatt"-Hinweis gehört auf den Ladebildschirm, nicht in die Abendbilanz.

### H.2 Die drei Phasen und was sie leisten müssen

Das Konzept (Abschnitt 5) legt bereits Morgen/Tag/Abend fest. Was jede Phase leisten muss, damit sie zieht:

| Phase | Aufgabe für den Spieler | Was das Spiel liefern muss | Fehler, der sie zerstört |
|---|---|---|---|
| **Morgen – Markt** | *Entscheiden, womit der Tag verbracht wird* | Begrenzte Auswahl (5 bis 8 Angebote, nicht 40), klare Preise, ein sichtbares Risiko je Angebot, ein Tagesbudget | Angebotsflut ohne Filter; alle Angebote gleich gut; kein Grund, heute statt morgen zu kaufen |
| **Tag – Hof** | *Die Entscheidung umsetzen und Kunden lesen* | Kunden mit lesbaren Absichten, Verhandlung mit mehreren Hebeln, Werkstatt mit Abwägung | Wartezeit ohne Entscheidung; Pflichtklicks; Kunden, die nur Preise prüfen |
| **Abend – Bilanz** | *Verstehen, was heute passiert ist, und sich auf morgen freuen* | Zahlen mit Vergleich zum Vortag, eine Erklärung je Zahl, **eine** Vorschau, **ein** nahes Ziel | Zahlenwand ohne Vergleich; Bilanz ohne Vorschau; drei Ziele gleichzeitig |

### H.3 Was die Vorbilder tun [ungeprüft]

- **Stardew Valley:** Der Tag beginnt im Haus; das Fernsehen liefert Wettervorhersage und Tagestipp, der Briefkasten Post. Der Tag endet beim Schlafengehen mit einer Abrechnung der Verkäufe aus der Versandkiste. Der Spieler plant also morgens mit **einer** Information (Wetter) und erfährt abends **eine** Zahl. [ungeprüft, C]
- **Civilization:** Nach dem Sieg erscheint ausdrücklich die Möglichkeit, weiterzuspielen – das Spiel benennt den eigenen Sog selbst. Jede Runde endet mit mehreren kleinen Fertigstellungen (Forschung, Bau, Grenzwachstum), die **nicht gleichzeitig** fällig werden, sodass immer etwas in zwei bis drei Runden fertig wird. [ungeprüft, C]
- **Dave the Diver:** Tagsüber tauchen, abends das Restaurant führen – zwei verschiedene Tätigkeiten im selben Tag, die einander versorgen. Die Parallelrecherche R4 hat dazu auch Kritik gesammelt: Tempo „völlig daneben", Hol-und-Bring-Aufgaben, erzwungene Minispiele [R4/Q35-37, B/C]. Das Muster ist also stark, die Ausführung umstritten.
- **Frostpunk:** Der Tag endet mit Bericht und Gesetzesentscheidung. [ungeprüft, C] Meine Messung zeigt für Frostpunk 2 eine harte erste Kante (76,1 % → 55,6 %, Median 7,2 %) – die Struktur allein genügt offenbar nicht.

---

## I. Tagesbericht, Vorschau, offene Schleifen, Zielsichtbarkeit

### I.1 Der Tagesbericht

Der Abendbericht ist der Ort, an dem aus Geschehen **Fortschritt** wird. Die Forschungslage dazu, übernommen aus R8:

- **Fortschritt in sinnvoller Arbeit ist der stärkste positive Treiber** der Stimmung; **Rückschläge wirken 2- bis 3-mal stärker negativ** als Fortschritt positiv (Tagebuchstudie, 238 Beschäftigte, ~12.000 Einträge) [R8/Q6, A].
- **Konkrete, herausfordernde Ziele mit Rückmeldung** schlagen vage Ziele deutlich (Effektstärken 0,42–0,80) [R8/Q5, A].
- **Welche Hälfte man anzeigt, entscheidet mit:** anfangs „geschafft", am Ende „noch übrig" – jeweils die kleinere Fläche [R8/Q9, A].

Daraus eine Bauvorschrift (Vorschlag, Claude):

| Element | Regel | Begründung |
|---|---|---|
| Umfang | **höchstens 5 Zahlen** auf der ersten Ebene, Details aufklappbar | Informationsflut ist ein Hauptgrund für Abbruch (Abschnitt O) |
| Vergleich | jede Zahl mit **Vortag und Wochenmittel** | eine Zahl ohne Vergleich ist keine Rückmeldung |
| Erklärung | je Zahl **ein Satz Ursache** („+180 € weil Winterreifen dazu") | macht Können lernbar statt Glück |
| Rückschlag | nie allein stehen lassen: **immer ein nahes Teilziel dahinter** | Rückschläge wirken 2- bis 3-fach [R8/Q6] |
| Vorschau | genau **eine** Sache für morgen, konkret und erreichbar | mehr als eine zerstreut |
| Dauer | **unter 15 Sekunden** lesbar, überspringbar, nachlesbar | der Bericht darf kein Tor sein |

### I.2 Zielsichtbarkeit: „nur noch zwei Verkäufe bis …"

Zwei Befunde, beide aus R8 übernommen, beide Stufe A, beide direkt umsetzbar:

- **Zielgradient:** Je näher das Ziel, desto stärker der Antrieb – im Kaffeekarten-Feldversuch beschleunigen die Kaufabstände um etwa **20 %** vom ersten zum letzten Stempel [R8/Q7, A].
- **Geschenkter Vorsprung:** Eine Karte mit 12 Feldern, von denen 2 vorab abgestempelt sind, wird bei **gleicher tatsächlicher Anforderung** von **34 %** eingelöst, eine Karte mit 10 leeren Feldern nur von **19 %** [R8/Q8, A].

Übersetzung für unser Spiel (Vorschlag):

1. Jedes Teilziel, das in **Stückzahlen** messbar ist, zeigt den Restweg als Text: „noch 2 Verkäufe bis zur Händlerlizenz". Nicht „8/10".
2. Teilziele so legen, dass **immer genau eines in ein bis drei Tagen** erreichbar ist. Nie null, nie vier.
3. Der erste Fortschrittsbalken des Spiels startet **nicht bei null** – der erste Schritt ist schon getan, weil das Tutorial ihn getan hat.
4. Anzeige umschalten: Unter 50 % „3 von 10 geschafft", über 50 % „noch 3 bis zum Ziel" [R8/Q9].

### I.3 Offene Schleifen ohne Zwang

Eine offene Schleife zieht, eine offene **Pflicht** drückt. Der Unterschied:

| Zieht (Vorschlag) | Drückt (zu vermeiden) |
|---|---|
| „Der Käufer von gestern ruft morgen zurück." | „Dein Auto rostet, wenn du nicht morgen kommst." |
| Ein Auto steht in der Werkstatt, fertig morgen Mittag. | Tagesaufgabe läuft ab, Belohnung verfällt. |
| Ein Interessent hat sich für ein Auto gemeldet, das du nicht hast. | Anmeldebonus-Reihe reißt bei einem Tag Pause. |
| Ein Gutachten kommt morgen zurück. | Zeitlich begrenztes Angebot mit Uhr. |

Die Unterscheidung ist nicht Geschmack: Bedürfnis**frustration** ist ein eigenes Konstrukt und sagt negative Folgen **stärker** vorher als Befriedigung die positiven; sie entsteht aus dem Gefühl, **kontrolliert oder gezwungen** zu werden [R8/Q3, A]. Ablaufende Tagesaufgaben sind genau das. Die Forschung zu „daily quests or daily pests" liegt in R8 als Q34 vor.

> **Leitplanke des Inhabers, hier bekräftigt:** Kein Muster in dieser Liste darf Spieler dafür bestrafen, dass sie einen Tag nicht spielen. Der Sog kommt aus Vorfreude, nicht aus Verlustangst.

---

## J. „Number go up", ehrlich dosiert – und sichtbares Wachstum

### J.1 Wo Zahlen ehrlich sind und wo nicht

Das Hochzählen von Zahlen zieht, weil es Kompetenz belegt. Es wird unehrlich, sobald die Zahl **ohne Entscheidung** wächst. Prüffrage für jede Zahl im Spiel: *Könnte der Spieler diese Zahl auch dann steigern, wenn er nicht nachdenkt?* Wenn ja, ist sie entweder ein Grind oder eine passive Geldquelle – beides ist nach Konzept Abschnitt 7 ausgeschlossen.

| Zahl | Ehrlich, wenn … | Unehrlich, wenn … |
|---|---|---|
| Kontostand | er aus Margen entsteht, die man erkennen musste | er aus Zeit entsteht (Miete, Zinsen, Leerlauf) |
| Reputation | sie aus Ehrlichkeit und Qualität entsteht | sie pro Verkauf automatisch steigt |
| Erfahrung/Können | es den **Spieler** besser schätzen lässt | es nur Werte erhöht |
| Stückzahlen | sie etwas freischalten, das neue Entscheidungen bringt | sie nur Erfolge auslösen |

Die Datenlage stützt das: Belohnungen können innere Motivation untergraben (128 Experimente, d = −0,40 bis −0,28), **positive Rückmeldung stärkt sie** [R8/Q17, A]. Erfolge wirken auf Leistung und Ausdauer, **nicht auf Spaß**; die Autoren empfehlen ausdrücklich **hohe Schwierigkeit und geringe Anzahl** [R8/Q19, A]. Und: In Car For Sale Simulator sind **48 von 57 Erfolgen (84 %) reine Zählleitern** – die Parallelrecherche R8 setzt unseren Zielwert dafür auf **0 %** [R8/J.3].

### J.2 Sichtbares Wachstum des Betriebs

Hier hat die Messung etwas Hartes zu sagen. In drei der vier gemessenen Shop-Simulationen erreicht die Mehrheit der Käufer die erste echte Betriebsvergrößerung **nie**: Supermarket Simulator `HIRE_CASHIER` 3,1 %, TCG Card Shop `ACH_Worker1` 66,2 % aber `ACH_ShopLevel2` 56,0 %, Two Point Hospital `HOSPITAL_LEVEL_2` 18,6 % [Q1, A].

Daraus (Vorschlag, Claude):

1. **Die erste sichtbare Vergrößerung gehört in die erste Spielstunde**, nicht in die fünfte. Ein zweiter Stellplatz, ein Schild, ein Scheinwerfer – etwas, das man **sieht**, wenn man den Hof betrachtet.
2. **Wachstum in Sichtstufen zerlegen**, nicht in Geldschwellen: 3 Autos → 6 → 10 → 15 Stellplätze, jede Stufe optisch deutlich.
3. **Vorher/Nachher zeigen**: beim Ausbau einmal kurz die alte Ansicht, dann die neue. Kostet wenig, wirkt stark.
4. **Mitarbeiter früh, klein anfangen**: ein Aushilfsmechaniker für halbe Tage in Stunde eins, nicht ein Vollzeitverkäufer in Stunde zehn.
5. **Eine einzige lange Leiter** als Dach über allem – nach dem Muster der Beliebtheitsleiter in Gas Station Simulator (10 Stufen, erste vier mit 90 bis 99 % Haltequote). Bei uns: **Ruf des Autohauses**, 10 Stufen, von „unbekannter Hinterhof" bis „erste Adresse der Region".

---

## K. Mikroentscheidungen, Tempo, Wartezeiten

**Der Messbefund aus Abschnitt D in einem Satz:** Spieler wiederholen das, worin eine Entscheidung steckt (94 %), und meiden das, worin keine steckt (21 bis 26 %). Daraus folgt die wichtigste Tempo-Regel: **Keine 30 Sekunden ohne Entscheidung.**

| Zeitfenster | Was in dieser Zeit passieren muss |
|---|---|
| alle **10–20 Sekunden** | eine Mikroentscheidung (Preis, Argument, Zugeständnis, Reihenfolge, annehmen/ablehnen) |
| alle **2–3 Minuten** | eine kleine Fertigstellung (Verkauf, Reparatur fertig, Teilziel) |
| alle **10–15 Minuten** | eine mittlere Fertigstellung (Tagesabschluss, Ausbaustufe, Quest-Abschnitt) |
| alle **60–90 Minuten** | ein großer Abschluss und ein guter Ausstiegspunkt |

Zur Flow-Forschung, übernommen aus R8: Die Annahme eines konstanten Gleichgewichts aus Anforderung und Können ist **nicht** optimal; eine **dynamisch leicht überfordernde** Anforderung erzeugt mehr Flow und Genuss [R8/Q11, A]. Also: Anforderung in Wellen steigen lassen, nicht als gerade Linie.

### K.1 Wartezeiten

Wartezeit ist in Simulationen unvermeidlich (Reparatur dauert, Kunden kommen nicht sofort). Entscheidend ist, **was der Spieler während der Wartezeit tun kann**:

| Umgang mit Wartezeit | Wirkung |
|---|---|
| **Parallelität** – während die Werkstatt arbeitet, kann man einkaufen, auszeichnen, verhandeln | gut: Wartezeit verschwindet aus der Wahrnehmung |
| **Zeitraffer mit Unterbrechung** – Zeit läuft schneller, hält bei Ereignissen an | gut: Spieler behält Kontrolle (Autonomie) |
| **Überbrückungstätigkeit mit Entscheidung** – Preise nachjustieren, Kunden ansprechen | gut |
| Leerlauf mit Fortschrittsbalken | schlecht: erzwungene Pause ohne Entscheidung |
| Pflichtweg über den Hof, um etwas abzuholen | schlecht: Zeitkosten ohne Entscheidung |
| Echtzeit-Warten (Reparatur dauert 4 echte Minuten) | schlecht und außerdem gegen die Leitplanken |

Das Vorbild läuft nach Beobachtung des Inhabers mit **etwa einer Spielminute je Echtsekunde** (Konzept Abschnitt 2) – ein Tag ist also in wenigen Minuten vorbei. Das erzeugt Hektik statt Sog. **Vorschlag:** Tageslänge einstellbar, Standard so, dass ein vollständiger Tag **8 bis 12 Minuten** dauert, jederzeit pausierbar, mit Zeitraffer für Leerlauf. Begründung der Spannweite: Bei 8 bis 12 Minuten passen vier bis sieben Tage in eine Sitzung von 60 bis 90 Minuten (Konzept Abschnitt 3), und jeder Tag erreicht die „mittlere Fertigstellung" aus der Tempotabelle. **Platzhalter, muss gemessen werden.**

---

## L. Spielgefühl und Juice: Ton, Animation, Zahlen, Kamera

Juice ist die Summe der kleinen Rückmeldungen, die eine Handlung spürbar machen. Für ein Verwaltungsspiel (Konzept Variante A) sind die wirksamsten Mittel billig:

| Mittel | Konkret für unser Spiel | Aufwand |
|---|---|---|
| **Ton je Handlung** | Unterschrift, Schlüsselübergabe, Kassengeräusch, Werkzeug, Türschlag – jeweils 2 bis 3 Varianten gegen Abnutzung | niedrig |
| **Zahl, die aufsteigt** | Gewinn fliegt vom Auto zum Kontostand und zählt dort hoch | niedrig |
| **Zählanimation** | Kontostand zählt in 0,4 bis 0,8 s hoch, statt zu springen | niedrig |
| **Kurze Kamerafahrt** | beim Verkauf einmal auf das Auto und den Kunden, 1,5 bis 2 s, **überspringbar** | mittel |
| **Reaktion des Kunden** | Körperhaltung, Kopfnicken, Mimik beim guten Argument | mittel |
| **Hof füllt sich** | neue Autos sichtbar auf den Plätzen, Schilder, Beleuchtung | mittel |
| **Abendlicht** | Tagesverlauf am Licht erkennbar, Abendbilanz bei warmem Licht | niedrig |
| **Bildschirmruhe nach Abschluss** | nach dem Verkauf 1 s nichts, dann die Bilanzzeile | niedrig |

**Drei Juice-Fehler, die in Simulationen besonders häufig sind (Vorschlag, Claude):**

1. **Juice auf der Pflichtarbeit statt auf der Entscheidung.** Wenn das Waschen ein befriedigendes Geräusch hat, aber die Verhandlung stumm ist, lernt der Spieler die falsche Rangordnung. Nach Abschnitt D gehört der stärkste Juice auf das Verhandeln.
2. **Nicht überspringbare Wiederholungsanimationen.** Eine 2-Sekunden-Kamerafahrt beim ersten Verkauf ist Freude, beim fünfzigsten ist sie Zeitdiebstahl. Regel: Jede Animation über 1 Sekunde ist abschaltbar **und** wird nach dem fünften Mal automatisch kürzer.
3. **Starke Bewegungsunschärfe als Standard** – im Vorbild ausdrücklich bemängelt (Konzept Abschnitt 2). Standard: aus.

---

## M. Kleine Überraschungen ohne Glücksspiel

Die Leitplanke lautet: keine Zufallskisten, keine Echtgeld-Lotterie. Sie lautet **nicht**: kein Zufall. Der Unterschied ist gestalterisch scharf zu fassen:

| Erlaubt und wirksam | Verboten |
|---|---|
| **Zufall im Angebot** – welche Autos heute auf dem Markt sind | Zufall in der **Belohnung** für eine erbrachte Leistung |
| **Zufall in der Lage** – welcher Kunde heute kommt, welches Wetter | Zufall, der mit Echtgeld beeinflussbar ist |
| **Verdeckte, aber auffindbare Information** – versteckter Mangel, der durch Prüfung sichtbar wird | Verdeckte Information, die man **nicht** prüfen kann (reines Raten) |
| **Seltene Marktfunde** – ein Klassiker im Nachlass, ein Behördenfahrzeug | Fundhäufigkeit, die von Bezahlung abhängt |

Der entscheidende Satz dazu steht in R8: **Zufallsbelohnungen sind in Spielstudien kaum besser als feste**; die Überlegenheit variabler Pläne stammt aus Tierversuchen und Glücksspielkontexten. Der Verzicht auf Glücksspielmechanik kostet nach Datenlage **wenig** [R8/Q48, A]. Und: Sammeln wird vom **Kontrollbedürfnis** getrieben, verstärkt durch sichtbare Struktur und Nähe zur Vollständigkeit – und **braucht keinen Zufall** [R8/Q16, A].

**Überraschungsvorrat für unser Spiel (Vorschlag, Platzhalter):**

1. **Marktfunde** – 1 bis 2 mal pro Spielwoche ein ungewöhnliches Angebot (Nachlass, Behördenauflösung, Umzug), klar erkennbar, nicht kaufbar durch Geld allein, sondern durch Vorbereitung (Platz, Bargeld, Lizenz).
2. **Kundengeschichten** – der Kunde, der das Auto seines Vaters sucht; die Familie, die zum dritten Mal kommt; der Händler, der dein Auto wiederverkauft. Kurz, zwei bis vier Sätze, keine Textwand.
3. **Anekdoten am Fahrzeug** – aus der Fahrzeughistorie erzeugt (Konzept 6.1): „Dieses Auto stand vier Jahre in einer Scheune." Das macht die Historie **spürbar** statt nur prüfbar.
4. **Wiedersehen** – ein Auto, das du vor 20 Tagen verkauft hast, kommt zur Inzahlungnahme zurück, mit 18.000 km mehr und einer neuen Delle. Starke Schleife, kostet fast nichts, weil die Historie ohnehin existiert.
5. **Nachrichten mit Marktwirkung** – Rückruf, Umweltzone, Spritpreis (Konzept 6.7), angekündigt am Vorabend, damit **Vorbereitung** möglich ist und nicht Pech entscheidet.

Punkt 4 ist nach meiner Einschätzung der stärkste unausgenutzte Hebel des ganzen Konzepts: Er verbindet Alleinstellungsmerkmal (Historie), Überraschung ohne Glücksspiel und Langzeitbindung in einem Mechanismus.

---

## N. Erzählerische Haken, Wiedereinstieg, Pausepunkte

### N.1 „Letztes Mal" – der Wiedereinstieg nach Pause

Dies ist der am häufigsten vernachlässigte und am billigsten zu bauende Sog-Mechanismus. Weil der Zeigarnik-Effekt die **Wiederaufnahme** begünstigt, nicht die Erinnerung [R8/Q10, A], muss das Spiel die offene Schleife beim Start **wieder vorzeigen**.

**Vorschlag (Claude), Wiedereinstiegskarte beim Laden eines Spielstands:**

| Zeile | Inhalt | Beispiel |
|---|---|---|
| 1 | Wo du stehst | „Tag 34, 12.400 € Kasse, 7 Autos auf dem Hof" |
| 2 | Was offen ist | „Der Kombi ist morgen Mittag aus der Werkstatt" |
| 3 | Was jemand will | „Frau Berger wartet auf eine Antwort zum Kleinwagen" |
| 4 | Dein nächstes Ziel | „Noch 2 Verkäufe bis zur Händlerlizenz" |
| 5 | Ein Satz Rückblick | „Letzter Tag: +820 €, bester Tag der Woche" |

Fünf Zeilen, überspringbar, in zehn Sekunden gelesen. Das ersetzt den Hintergrundtext auf dem Ladebildschirm, den das Vorbild dort stattdessen zeigt (Konzept Abschnitt 2).

### N.2 Erzählerische Haken ohne Textwand

Die Parallelrecherche R4 hat die Quest- und Erzählseite eigenständig bearbeitet; hier nur die Berührungspunkte zum Tagesrhythmus:

- **Haken an die Tagesstruktur binden**, nicht in Menüs legen: Die Hauptquest meldet sich morgens in der Post, nicht in einem Questlog.
- **Kein Hol-und-Bring zur Streckung.** Bei Dave the Diver wird genau das kritisiert: Handlung „künstlich verlängert", erzwungene Minispiele [R4/Q35, B].
- **Gegengabe-Prinzip:** „Gameplay ist Geben, Geschichte ist Gegengabe" – aus dem Spiritfarer-Vortrag auf der GDC [R4/Q39-40, B]. Für uns: Die Geschichte **belohnt** gutes Handeln, sie fordert es nicht ein.
- **Privatleben als Abendzeile**, nicht als zweites Spiel: zwei bis drei Sätze nach der Bilanz, mit gelegentlicher Wahl. Die Ausarbeitung liegt in R4.

### N.3 Pausepunkte und Autospeicherung

Sog und Respekt vor der Zeit des Spielers sind kein Widerspruch – ein Spiel, das man gut verlassen kann, kommt man lieber wieder spielen.

| Anforderung | Umsetzung (Vorschlag) |
|---|---|
| Jederzeit pausierbar | echte Pause, auch im Kundengespräch |
| Autospeicherung | bei jedem Tagesende **und** vor jeder großen Ausgabe; mehrere Generationen; Prüfsumme (Konzept 11) |
| Guter Ausstiegspunkt | nach der Abendbilanz; das Spiel sagt es: „Guter Moment zum Aufhören – morgen wartet …" |
| Kein Verlust durch Beenden | kein Fortschritt, der nur im laufenden Tag existiert |
| Kein Offline-Fortschritt | ausdrücklich nicht (Konzept 7) |

Dass ein Spiel den guten Ausstiegspunkt **selbst benennt**, klingt dem Sog entgegengesetzt. Nach der Befundlage ist es das Gegenteil: Bedürfnisfrustration – das Gefühl, kontrolliert zu werden – sagt negative Folgen stärker vorher als Befriedigung die positiven [R8/Q3, A]. Ein Spiel, das einen gehen lässt, erzeugt keine Frustration, und die Vorschau auf morgen bleibt trotzdem stehen.

---

## O. Die Gegenseite: Muster, die den Sog zerstören

### O.1 Die zehn Sog-Zerstörer

| Nr | Muster | Beleg / Kennzeichnung |
|---|---|---|
| 1 | **Pflichtkleinarbeit neben der Hauptschleife** – Tätigkeiten ohne Entscheidung und ohne Rückkopplung | **A**: Waschen 26 %, Tanken 21 % Haltequote gegen Verhandeln 94 % [Q1] |
| 2 | **Ausbau hinter einer Wand** – die erste Vergrößerung zu spät, zu teuer, zu groß | **A**: Kassierer einstellen 3,1 %; Klinikstufe 2 18,6 % [Q1] |
| 3 | **Wiederholung ohne neue Entscheidung** – derselbe Tag mit größeren Zahlen | **B**: „nach 5 Häusern repetitiv", Drei-Sterne-Grind [R4/Q19-20] |
| 4 | **Informationsflut** – 40 Angebote, 20 Kennzahlen, keine Vorsortierung | Vorschlag; stützt sich auf Abschnitt I.1 |
| 5 | **Zähigkeit** – Tageslänge zu lang, Tempo zu langsam, Wege zu weit | Vorschlag |
| 6 | **Hektik** – Tag zu kurz, alles gleichzeitig, kein Pausieren | **A (Primärangabe)**: ca. 1 Spielminute je Echtsekunde im Vorbild [Q6] |
| 7 | **Verzögerungen ohne Entscheidung** – Ladezeiten, Fortschrittsbalken, Echtzeit-Warten | **A (Primärangabe)**: Ruckeln im Vorbild [Q6]; Konzept 10 |
| 8 | **Menüchaos und Sprachmischung** – Werte ohne Tooltip, halbe Übersetzung | **A (Primärangabe)**: teils englische, teils deutsche Menüs, holpriger Hinweistext [Q6] |
| 9 | **Zählleiter-Erfolge als Fortschrittsersatz** | **A**: 84 % der Erfolge des Vorbilds sind reine Zählleitern [R8/J.3] |
| 10 | **Ablaufende Pflichten und Verlustangst** | **A**: Bedürfnisfrustration als eigener Faktor [R8/Q3]; Leitplanke des Inhabers |

### O.2 Warum die Stimmung nach 10 bis 15 Minuten kippt

Der Inhaber hat in 17:46 Minuten 28 Marker gesetzt (3 gut, 15 Idee, 10 nervt) und beobachtet, dass die Stimmung **nach Minute 12** kippt: 7 der 10 „nervt"-Marker liegen danach [Q6, A als Primärangabe].

**Was ich dazu beitragen kann, und was nicht.** Ich habe **keine** Daten mit Zeitachse. Die Frage „warum Minute 12" kann ich nicht beantworten. Was ich habe, ist eine Aussage darüber, **welche Schritte** Spieler verlieren – und die passt auffällig gut zu einer Erklärung:

1. **Minute 0 bis 5 – alles ist neu.** Jede Handlung ist eine Premiere, jede Premiere hat einen Erfolg: `buycar_1` 87,9 %, `sellcar_1` 82,4 %, `repaircar_1` 80,0 %, `bargain_1` 75,8 % [Q1]. Die ersten Schritte halten fast alle.
2. **Minute 5 bis 12 – die zweite Runde.** Dieselben Handlungen zum zweiten, dritten Mal. Jetzt zeigt sich, welche davon eine Entscheidung enthielten und welche nicht. Genau hier liegt die Kante: Waschen verliert bis zur zehnten Wiederholung **74 %** seiner Spieler, Tanken **79 %**. Die Parallelrecherche R6 hat dieselbe Stelle unabhängig gefunden: Haltequote vom ersten zum zehnten Durchlauf **73 bis 75 %**, gegen 96 % bei Supermarket Simulator [R6, A].
3. **Minute 12 bis 18 – die Erkenntnis.** Der Spieler hat die Schleife verstanden und sieht: Das Nächste ist dasselbe, nur mit größeren Zahlen. Der erste Ausbauschritt, der etwas ändern würde, ist noch weit. **Das ist der Kipppunkt** – nicht ein einzelner Ärger, sondern das Ende der Neuheit bei gleichzeitig unerreichbarem nächstem Ziel.

**Status dieser Erklärung: Hypothese (Vorschlag, Claude).** Sie passt zu drei unabhängigen Datensätzen (meine Leitern, R6s Haltequoten, die Markerverteilung des Inhabers), ist aber **nicht bewiesen**; dieselben Zahlen wären auch mit anderen Ursachen vereinbar. Zur Klärung braucht es die Erklärung der Zeitpunkte durch den Inhaber – so, wie Konzept Abschnitt 2 es schon festhält.

**Die Gegenmittel folgen aber unabhängig von der Ursache, weil sie an gemessenen Schwächen ansetzen:**

| Gegenmittel | Setzt an bei |
|---|---|
| In Minute 12 bis 20 muss **eine neue Entscheidungsart** dazukommen (nicht eine neue Zahl) | Ende der Neuheit |
| Der **erste Ausbauschritt** muss vor Minute 30 erreichbar sein | Ausbau hinter der Wand |
| Pflichtarbeit in der ersten Stunde auf **ein einziges Beispiel** begrenzen und danach delegierbar machen | Pflichtkleinarbeit |
| Jede wiederholte Handlung bekommt ab dem dritten Mal eine **Abkürzung** | Zähigkeit |
| Die Vorschau auf morgen nennt in der ersten Stunde **immer etwas Neues** | Wiederholung ohne neue Entscheidung |

---

## P. Widersprüche zwischen den Quellen

| Nr | Widerspruch | Mein Umgang |
|---|---|---|
| **W1** | **Pflichtarbeit:** In Car For Sale Simulator bricht sie dramatisch ab (Waschen 26 %), in Gas Station Simulator hält sie gut (Fegen 96 %) | Nicht „Handarbeit" ist der Faktor, sondern **Rückkopplung in die Hauptschleife**. Als Hypothese gekennzeichnet, weil die Zählschwellen bei GSS unbekannt sind (Abschnitt D.1) |
| **W2** | **Erfolgsquoten als Bindungsmaß:** Meine Tabelle setzt Gas Station Simulator oben und Civilization VI unten – entgegen jedem Ruf | Erfolgsdaten messen **Erfolgsplatzierung**, nicht Sog. Quervergleiche nur mit dieser Warnung; Kernaussagen nur **innerhalb** eines Spiels (Abschnitt G) |
| **W3** | **Zeigarnik:** Designlehre („offene Schleifen wirken") gegen Metaanalyse 2025 (kein Erinnerungsvorteil) | Metaanalyse folgen: auf **Wiederaufnahme** bauen, offene Schleife beim **Wiedereinstieg** zeigen [R8/Q10] |
| **W4** | **Flow:** konstante Anforderung gegen dynamisch leicht überfordernd | Baumann et al. folgen: Anforderung in Wellen [R8/Q11] |
| **W5** | **Erfolge und Spaß:** Gamification-Metaanalysen finden Wirkung, die Erfolgsstudie findet Leistung und Ausdauer, aber **nicht** Spaß | Erfolge als Wegweiser und Messinstrument, nicht als Spaßquelle [R8/Q19, Q20] |
| **W6** | **Dave the Diver:** sehr breite Erfolgsverteilung (Median 34,1 %, nur 2 von 56 unter 5 %) gegen Fachkritik „Tempo völlig daneben" | Beides stimmt: Die Struktur hält Spieler, einzelne Abschnitte ärgern. Für uns: Struktur übernehmen, Tempoprobleme vermeiden [Q1 gegen R4/Q35-37] |
| **W7** | **Valheim und Software Inc.:** extrem niedrige Quoten, obwohl beide erfolgreich sind | Datenartefakt (nachträglich eingebaute Erfolge), in Tabelle 1 als *(Artefakt)* gekennzeichnet und von allen Schlussfolgerungen ausgenommen |

---

## Q. Gestaltungsregeln

Alle Regeln sind **Vorschlag (Claude)**, konfigurierbar zu bauen und jederzeit änderbar. Die Stufe in Klammern sagt, worauf die Regel sich stützt.

**Tagesstruktur**

1. Jeder Tag hat drei klar getrennte Phasen mit je eigener Aufgabe: morgens **entscheiden**, tagsüber **umsetzen**, abends **verstehen**. (Vorschlag)
2. Ein vollständiger Tag dauert im Standard **8 bis 12 Minuten** (Platzhalter), einstellbar, jederzeit pausierbar. (Vorschlag)
3. Jeder Tag endet mit **genau einer** Vorschau auf morgen und **genau einem** nahen Ziel. (A: [R8/Q5, Q7])
4. In der ersten Spielstunde nennt die Vorschau **immer etwas Neues**, nie eine Wiederholung. (A: Abschnitt O.2)

**Rückmeldung**

5. Der Abendbericht zeigt höchstens **5 Zahlen**, jede mit Vergleich zum Vortag und **einem Satz Ursache**. (Vorschlag)
6. Ein Rückschlag steht **nie allein**: immer mit einem erreichbaren Teilziel dahinter. (A: Rückschläge wirken 2- bis 3-fach [R8/Q6])
7. Restwege in **Stückzahlen und Worten** anzeigen („noch 2 Verkäufe bis …"), nicht als nackter Bruch. (A: [R8/Q7])
8. Unter 50 % Fortschritt „geschafft" betonen, über 50 % „noch übrig". (A: [R8/Q9])
9. Der erste Fortschrittsbalken des Spiels startet **nicht bei null**. (A: 34 % gegen 19 % [R8/Q8])

**Wiederholung und Pflichtarbeit**

10. Jede Tätigkeit, die der Spieler mehr als dreimal tun soll, enthält eine **Entscheidung**. Hat sie keine, wird sie delegierbar, abkürzbar oder gestrichen. (**A**: 94 % gegen 21 bis 26 % [Q1])
11. Pflichtarbeit in der ersten Stunde: **ein** Beispiel, danach delegierbar. (A: Abschnitt D)
12. Ab dem dritten Mal bekommt jede wiederholte Handlung eine Abkürzung; ab dem fünften Mal verkürzt sich ihre Animation automatisch. (Vorschlag)
13. **Keine reinen Zählleiter-Erfolge.** Zielwert 0 % gegen 84 % beim Vorbild. (A: [R8/J.3, Q1])

**Wachstum**

14. Die **erste sichtbare Vergrößerung** liegt in der ersten Spielstunde, der erste Ausbauschritt vor Minute 30. (**A**: 3,1 % bzw. 18,6 % bei den Vorbildern [Q1])
15. Ausbau in **viele kleine Stufen** statt wenige große; Zielwert Haltequote **über 75 %** je Stufe. (A: GSS 67–85 % gegen TCG 33–61 % [Q1])
16. **Eine** lange Dachleiter über alles: Ruf des Autohauses, 10 Stufen. (A: Beliebtheitsleiter GSS [Q1])
17. Jede Ausbaustufe ist **am Hof sichtbar**, mit kurzem Vorher/Nachher. (Vorschlag)
18. Hauptquest mit **höchstens 6 bis 8 Abschnitten** planen und nichts Wichtiges hinter Abschnitt 5 verstecken. (**A**: 75–85 % je Abschnitt, Abschnitt F)

**Tempo und Spielgefühl**

19. Keine **30 Sekunden** ohne Entscheidung; alle 2 bis 3 Minuten eine kleine Fertigstellung. (A: Abschnitt D, K)
20. Wartezeit ist immer **parallelisierbar oder raffbar**; kein Echtzeit-Warten. (Vorschlag; Konzept 7)
21. Der stärkste Juice liegt auf der **Verhandlung**, nicht auf der Pflichtarbeit. (**A**: Abschnitt D)
22. Jede Animation über 1 Sekunde ist abschaltbar. Bewegungsunschärfe standardmäßig aus. (A: [Q6])
23. Anforderung in **Wellen** steigen lassen, nicht als gerade Linie. (A: [R8/Q11])

**Überraschung, Erzählung, Respekt**

24. Zufall nur in **Angebot und Lage**, niemals in der Belohnung für erbrachte Leistung. (A: [R8/Q48]; Leitplanke)
25. **Wiedersehen mit verkauften Autos** als wiederkehrende Überraschung aus der Fahrzeughistorie. (Vorschlag; Konzept 6.1)
26. **Wiedereinstiegskarte** mit fünf Zeilen beim Laden jedes Spielstands. (A: [R8/Q10])
27. Das Spiel **benennt gute Ausstiegspunkte** und speichert dort automatisch. (A: [R8/Q3])
28. **Keine** ablaufenden Tagesaufgaben, keine Anmeldereihen, kein Offline-Fortschritt. (Leitplanke; A: [R8/Q3, Q34])

---

## R. Prüfliste für die erste Spielstunde, Minute für Minute

**Zweck:** Diese Liste wird beim Testen mit der Uhr abgearbeitet. Jede Zeile ist eine Ja/Nein-Frage am Prototyp. **Alle Zeiten sind Platzhalter** und nach den ersten Tests zu korrigieren. Die Minutenangaben sind die *späteste* Zeit, zu der das Ereignis eingetreten sein muss.

| Minute | Der Spieler … | Das Spiel muss liefern | Prüfkriterium (messbar) |
|---|---|---|---|
| **0:00–0:30** | startet | Bild auf dem Hof, kein Logo-Zwang, kein Ladebalken über 10 s | Zeit bis zur ersten eigenen Handlung **< 30 s** |
| **0:30–1:00** | sieht seinen Hof | drei Dinge sichtbar: ein Auto, ein Kunde, ein Preisschild | Testspieler kann nach 60 s sagen, was er besitzt |
| **1:00–2:00** | macht die erste Handlung | **eine** Entscheidung, nicht ein Textfenster | erste Entscheidung **< 2 min** |
| **2:00–3:00** | bekommt die erste Rückmeldung | Ton, Zahl, sichtbare Folge | erste positive Rückmeldung **< 3 min** |
| **3:00–5:00** | prüft ein Auto | Sichtprüfung kostenlos, ein Mangel auffindbar | Testspieler findet den Mangel ohne Hilfe |
| **5:00–6:00** | verhandelt zum ersten Mal | mindestens **zwei** Hebel (Preis plus Zugeständnis) | Verhandlung **nicht** nur Preisregler |
| **6:00–7:00** | schließt den ersten Kauf ab | Kamerafahrt, Zahlenanimation, Eintrag in die Historie | erster Abschluss **< 7 min** |
| **7:00–9:00** | repariert oder bereitet auf | eine Abwägung (Notlösung/Standard/Neuteil) mit Kosten und Dauer | Kosten und Dauer **vor** der Entscheidung sichtbar |
| **9:00–10:00** | wartet erstmals | parallele Tätigkeit **oder** Zeitraffer | **keine** Leerlaufzeit über 20 s |
| **10:00–12:00** | zeichnet aus und platziert | Preisentscheidung mit sichtbarer Marktspanne | Marktspanne ohne Menüwechsel lesbar |
| **12:00–14:00** | **bekommt etwas Neues** | eine **neue Entscheidungsart** (z. B. Inzahlungnahme, Gutachten) | **kritischste Zeile der Liste**: neue Entscheidungsart **≤ 14 min** |
| **14:00–16:00** | bedient den ersten Kunden | Kunde mit lesbarer Absicht und Budget | Testspieler kann den Kundentyp benennen |
| **16:00–18:00** | macht den ersten Verkauf | voller Juice, Gewinn sichtbar hergeleitet | Marge als Rechnung sichtbar, nicht nur als Zahl |
| **18:00–20:00** | sieht das erste Teilziel | „noch 2 Verkäufe bis …", Balken **nicht** bei null | Teilziel in **1 bis 3 Tagen** erreichbar |
| **20:00–22:00** | erlebt die erste Abendbilanz | 5 Zahlen, Vergleich, Ursachen, **eine** Vorschau | Bilanz in **< 15 s** lesbar, überspringbar |
| **22:00–24:00** | beginnt Tag 2 | Wiedereinstieg kurz, offene Schleife von Tag 1 sichtbar | Tag 2 beginnt mit einer **anderen** Lage als Tag 1 |
| **24:00–28:00** | spielt Tag 2 schneller | Abkürzungen für Bekanntes greifen | Tag 2 dauert **kürzer** als Tag 1 |
| **28:00–30:00** | macht den **ersten Ausbauschritt** | sichtbare Veränderung am Hof, Vorher/Nachher | **erste sichtbare Vergrößerung ≤ 30 min** |
| **30:00–34:00** | trifft einen Betrugsfall | Hinweis fair auffindbar (Historienlücke, Widerspruch) | Testspieler kann erklären, **woran** er es erkannt hat |
| **34:00–38:00** | entscheidet moralisch | Verschweigen möglich, Risiko benannt | kein Zwang zur Unehrlichkeit, kein Nachteil für Ehrlichkeit |
| **38:00–42:00** | bekommt die erste Nebenquest | aus der Tagesstruktur heraus (Post, Kunde), nicht aus einem Menü | Quest in **einem Satz** zusammenfassbar |
| **42:00–46:00** | sieht die erste Marktbewegung | Nachricht mit Wirkung, am Vorabend angekündigt | Spieler kann sich **vorbereiten** |
| **46:00–50:00** | stellt den ersten Helfer ein | kleine Stufe (Aushilfe, halbe Tage), bezahlbar | Personalkosten und Nutzen vorher sichtbar |
| **50:00–54:00** | erlebt ein Wiedersehen oder eine Anekdote | Geschichte aus der Fahrzeughistorie erzeugt | zwei bis vier Sätze, keine Textwand |
| **54:00–58:00** | sieht die erste Hauptquest-Stufe | ein Ziel mit Bedeutung über den Tag hinaus | in **einem Satz** erklärbar, was er anstrebt |
| **58:00–60:00** | kommt an einen guten Ausstiegspunkt | Autospeicherung, benannter Haltepunkt, **eine** Vorfreude | Testspieler kann sagen, **was** er morgen tun will |

**Drei Abbruchfragen nach 60 Minuten** (wenn eine davon mit Nein beantwortet wird, ist der Prototyp nicht tragfähig):

1. Kann der Testspieler **in einem Satz** sagen, was er als Nächstes vorhat?
2. Hat er in den Minuten 12 bis 20 **etwas Neues** bekommen, nicht nur mehr vom Gleichen?
3. Hat er **mindestens dreimal** eine Entscheidung getroffen, deren Folgen er verstanden hat?

---

## S. Folgerungen für das Spiel

**Status: Vorschlag (Claude), alle Zahlen Platzhalter.** Die Nummern verweisen auf die Regeln in Abschnitt Q.

### S.1 Die fünf Änderungen mit der größten Wirkung

1. **Entscheidungsdichte vor Tätigkeitsvielfalt.** Die stärkste Messung dieser Recherche sagt: Spieler wiederholen Verhandeln (94 %) und meiden Waschen (26 %) und Tanken (21 %). **Folgerung:** Aufbereitung, Waschen, Tanken, Überführen gehören bei uns **nicht** als Spielertätigkeiten ins Spiel, sondern als **Aufträge mit Entscheidung** („Wäsche für 40 € – lohnt sich bei diesem Auto?"). Konzept 6.3 beschreibt Aufbereitung bereits als Auftrag; das ist nach dieser Datenlage richtig und sollte **nicht** später zu einer Minispiel-Tätigkeit ausgebaut werden. (Regel 10, 11)
2. **Der erste Ausbauschritt vor Minute 30.** Bei den Vorbildern erreichen 3,1 bis 18,6 % der Käufer die erste echte Betriebsvergrößerung – das Wachstumsversprechen des Genres kommt bei der Mehrheit **nie an**. Bei uns: zweiter Stellplatz oder erstes Schild in der ersten Stunde, Aushilfe vor Minute 50. (Regel 14, 15)
3. **Ruf des Autohauses als Dachleiter mit 10 Stufen.** Nach dem Muster der Beliebtheitsleiter in Gas Station Simulator (erste vier Stufen mit 90 bis 99 % Haltequote). Eine Leiter, die alles bündelt, immer sichtbar, von „unbekannter Hinterhof" bis „erste Adresse der Region". (Regel 16)
4. **Hauptquest auf 6 bis 8 Abschnitte begrenzen.** Bei 75 bis 85 % Haltequote je Abschnitt sind nach acht Abschnitten noch 10 bis 27 % der Käufer dabei. Zehn Abschnitte oder mehr verschenken Arbeit. Nichts Wichtiges hinter Abschnitt 5. (Regel 18)
5. **Wiedersehen mit verkauften Autos.** Der stärkste unausgenutzte Hebel: Er nutzt die Fahrzeughistorie (Konzept 6.1, unser Alleinstellungsmerkmal) als Quelle für Überraschung **ohne Glücksspiel** und für Langzeitbindung – und kostet fast keine zusätzliche Technik. (Regel 25)

### S.2 Änderungsvorschläge am Konzept

| Konzept-Abschnitt | Vorschlag aus dieser Recherche |
|---|---|
| **5 (Tagesablauf)** | Tageslänge Standard 8 bis 12 Minuten als Platzhalter aufnehmen; Abendbilanz auf 5 Zahlen und **eine** Vorschau festlegen |
| **6.3 (Werkstatt)** | festhalten, dass Aufbereitung **Auftrag mit Abwägung** bleibt und **nicht** zur Spielertätigkeit wird – mit dem Zahlenbeleg aus Abschnitt D |
| **6.6 (Autohaus ausbauen)** | Ausbau in viele kleine Stufen zerlegen; erste sichtbare Stufe in Stunde 1; „Ruf des Autohauses" als 10-stufige Dachleiter ergänzen |
| **7 (Fortschritt)** | Zielwert „0 % reine Zählleiter-Erfolge" und „Haltequote über 75 % je Ausbaustufe" als messbare Ziele aufnehmen |
| **9 (Onboarding)** | durch die Prüfliste in Abschnitt R ersetzen oder ergänzen; besonders die Zeile „neue Entscheidungsart ≤ 14 min" |
| **10 (Qualitätsziele)** | zwei Sog-Ziele ergänzen: „neue Entscheidungsart spätestens Minute 14" und „erste sichtbare Vergrößerung spätestens Minute 30", beide am Testspieler prüfbar |
| **neu** | Abschnitt „Wiedereinstieg": fünfzeilige Wiedereinstiegskarte beim Laden (Abschnitt N.1) |

### S.3 Was im Prototyp (M1) messbar gemacht werden sollte

Der Regelkern aus Konzept 11 ist deterministisch und ohne Grafik testbar. Damit lassen sich die Zahlen dieser Recherche **am eigenen Spiel** nachmessen, bevor Optik entsteht:

1. **Entscheidungsdichte je Minute** aus dem Protokoll zählen – Zielwert: keine 30 Sekunden ohne Entscheidung.
2. **Eigene Haltequoten** über Bot-Durchläufe je Tätigkeit berechnen; alles unter 75 % von Schritt 1 auf 10 ist ein Kandidat zum Streichen.
3. **Zeit bis zur ersten sichtbaren Vergrößerung** messen; Zielwert unter 30 Minuten.
4. **Zahl der Zählleiter-Erfolge** automatisch prüfen; Zielwert 0.
5. Nach M4 die **eigenen Steam-Erfolgsquoten** mit derselben Methode abrufen wie hier und gegen Tabelle 1 stellen. Das Skript liegt im Arbeitsordner und ist wiederverwendbar.

---

## T. Was fehlt und was ungeprüft ist

**Ehrliche Bilanz, vollständig:**

1. **Keine einzige Websuche ausgeführt** (Budget des Arbeitslaufs aufgebraucht, Abschnitt 0). Damit fehlt alles, was die Aufgabe als Belegquelle verlangt hat: Spielerberichte, Rezensionen, Entwicklervorträge, Postmortems. **Die 14 nachzuholenden Anfragen stehen in Abschnitt V.**
2. **Keine wörtlichen Zitate.** Die Steam-Rezensionsschnittstelle antwortet aus dieser Umgebung mit HTTP 302 (fünf Varianten versucht). Alle Aussagen über das *Erleben* von Spielern sind daher entweder gemessen, aus den Parallelrecherchen übernommen oder als **[ungeprüft]** gekennzeichnet.
3. **Keine Zeitachse in meinen Daten.** Die Kernfrage „warum kippt es nach Minute 12" ist mit Erfolgsquoten **nicht** beantwortbar. Abschnitt O.2 ist eine Hypothese, kein Befund.
4. **Zählschwellen unbekannt** bei allen Spielen außer Car For Sale Simulator. Deshalb ist der Vergleich der Haltequoten **zwischen** Spielen unzulässig (Widerspruch W1).
5. **Erfolgsquoten sind kein Bindungsmaß.** Nenner ist die Käuferschaft; Erfolgsplatzierung verzerrt; nachträglich eingebaute Erfolge täuschen (Abschnitt B, G, W2, W7).
6. **Zwei Spiele messe ich im Nachfolger statt im Erstteil** (Moonlighter 2, Graveyard Keeper 2), weil die Store-Suche diese zuerst liefert. Die Erstteile sind nicht gemessen.
7. **Keine Daten** zu RimWorld, Recettear, TCG Card Shop Simulator (Erstfassung), Ravenswatch – teils 403, teils keine öffentlichen Erfolge.
8. **Alle Zeit- und Zahlenangaben in Abschnitten H bis S sind Platzhalter** ohne empirische Grundlage am eigenen Spiel. Besonders die Tageslänge (8 bis 12 Minuten) und die Minutenwerte der Prüfliste sind begründete Schätzungen, keine Messwerte.
9. **Die Aussagen über Stardew Valley, Civilization und Frostpunk in H.3** stammen aus meiner Sachkenntnis und sind heute **nicht** belegt. Sie sind als **[ungeprüft]** markiert und sollten vor Verwendung in Konzepttexten geprüft werden.
10. **Nicht untersucht**, weil außerhalb des Auftrags oder in Parallelrecherchen behandelt: Erfolgsgestaltung im Detail (R3), Erfolgsquoten-Benchmark (R7), Quests und Privatleben (R4), Wettbewerber und Schwächen (R6), Psychologie des Sogs (R8). Diese Datei verweist darauf statt sie zu wiederholen.

---

## U. Quellentabelle

| Nr | Titel / URL | Datum | Stufe | Was sie belegt |
|---|---|---|---|---|
| **Q1** | **Eigener Abruf:** Steam Web API, `https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v0002/?gameid=<appid>`, 41 Spiele mit Daten, ~3.000 Einzelerfolge | **Abruf 2026-11-27** | **A (Primärdaten)** | Sämtliche Zahlen in Tabelle 1 und den Leiter-Tabellen: Abbruchkanten, Haltequoten, Mediane; Kernbefund 94 % gegen 26 % gegen 21 % |
| **Q2** | **Eigener Abruf:** `https://store.steampowered.com/api/appdetails?appids=<appid>&cc=de&l=english` | **Abruf 2026-11-27** | **A (Primärdaten)** | Store-Namen, Erscheinungsdaten, Preise, Erfolgszahl, bis zu zehn Anzeigenamen je Spiel |
| **Q3** | **Eigener Abruf:** `https://store.steampowered.com/api/storesearch/?term=<name>&cc=de&l=english` | **Abruf 2026-11-27** | **A (Primärdaten)** | Auflösung der Appids; Nachweis, dass fünf geratene Appids falsch waren (Abschnitt B) |
| **Q4** | **Eigener Fehlversuch:** `https://store.steampowered.com/appreviews/<appid>?json=1` in fünf Varianten | **2026-11-27** | **A (negatives Ergebnis)** | Schnittstelle antwortet durchgehend HTTP 302 auf die Startseite; deshalb keine Spielerzitate in dieser Datei |
| **Q5** | **Eigener Fehlversuch:** WebSearch, eine Anfrage | **2026-11-27** | **A (negatives Ergebnis)** | Ablehnung mit Hinweis auf aufgebrauchtes Budget des Arbeitslaufs (200 Suchen, von allen Agenten geteilt) |
| **Q6** | `/home/user/MMO/Autohaus/docs/KONZEPT.md`, Abschnitte 2, 5, 7, 10, 11 | 2026-11-27 | **A (Primärangabe des Inhabers)** | 28 Marker in 17:46 min (3 gut, 15 Idee, 10 nervt), Kippen nach Minute 12; ca. 1 Spielminute je Echtsekunde; Ruckeln; gemischtsprachige Menüs; starke Bewegungsunschärfe; Leitplanken und Qualitätsziele |
| **Q7** | Parallelrecherche R6, `/home/user/MMO/Autohaus/docs/recherche/R6-Wettbewerber-und-Schwaechen.md`, Abschnitte zu Q5 | 2026-11-27 | **A (dort Primärdaten)** | Haltequote 73–75 % vom ersten zum zehnten Durchlauf bei CFSS gegen 96 % bei Supermarket Simulator; unabhängige Bestätigung meines Abschnitts O.2 |
| **Q8** | Parallelrecherche R8, Q6: Amabile & Kramer, *The Progress Principle*, über HBS Working Knowledge `https://www.library.hbs.edu/working-knowledge/how-small-wins-unleash-creativity` | 2011 | **A** (übernommen, von mir nicht erneut geprüft) | Fortschritt stärkster positiver, Rückschläge stärkster negativer Treiber; Rückschläge wirken 2- bis 3-fach |
| **Q9** | Parallelrecherche R8, Q7: Kivetz, Urminsky & Zheng, „The Goal-Gradient Hypothesis Resurrected", *J. of Marketing Research*, `https://business.columbia.edu/sites/default/files-efs/pubfiles/1200/goalgradient.pdf` | 2006 | **A** (übernommen) | Zielnähe beschleunigt; Kaffeekarte ≈20 % kürzere Kaufabstände |
| **Q10** | Parallelrecherche R8, Q8: Nunes & Drèze, „The Endowed Progress Effect", *J. of Consumer Research*, `https://msbfile03.usc.edu/digitalmeasures/jnunes/intellcont/Endowed%20Progress%20Effect-1.pdf` | 2006 | **A** (übernommen) | Geschenkter Vorsprung: 34 % gegen 19 % Abschlussquote bei gleicher Anforderung |
| **Q11** | Parallelrecherche R8, Q9: Koo & Fishbach, Small-Area-Hypothese, *J. of Consumer Research*, `https://ideas.repec.org/a/oup/jconrs/doi10.1086-663827.html` | 2012 | **A** (übernommen, nur Abstract) | Anfangs „geschafft", am Ende „noch übrig" anzeigen |
| **Q12** | Parallelrecherche R8, Q10: Ghibellini & Meier, Metaanalyse Zeigarnik/Ovsiankina, *Humanities and Social Sciences Communications*, DOI 10.1057/s41599-025-05000-w | 2025 | **A** (übernommen) | 59 Arbeiten: kein Erinnerungsvorteil für Unfertiges, aber Tendenz zur Wiederaufnahme |
| **Q13** | Parallelrecherche R8, Q3: Ballou & Deterding, `https://selfdeterminationtheory.org/wp-content/uploads/2024/01/2023_BallouDeterding_IJustWanted.pdf` | 2021/2023 | **A** (übernommen) | Bedürfnisfrustration als eigenes Konstrukt; Gefühl, kontrolliert zu werden; Rolle der Erwartungssetzung |
| **Q14** | Parallelrecherche R8, Q11: Baumann, Lürig & Engeser, *Motivation and Emotion* 40, 507–519 | 2016 | **A** (übernommen) | Konstante Anforderungsbalance nicht optimal; dynamisch leicht überfordernd besser |
| **Q15** | Parallelrecherche R8, Q17: Deci, Koestner & Ryan, Metaanalyse, *Psychological Bulletin* 125(6), `https://pubmed.ncbi.nlm.nih.gov/10589297/` | 1999 | **A** (übernommen) | 128 Experimente, d = −0,40 bis −0,28; positive Rückmeldung stärkt innere Motivation |
| **Q16** | Parallelrecherche R8, Q19: Groening & Binnewies, „Achievement unlocked!", *Computers in Human Behavior* 97, 151–166 | 2019 | **A** (übernommen, nur Abstract) | 245 Teilnehmende: Leistung und Ausdauer steigen, Spaß nicht; Empfehlung hohe Schwierigkeit, geringe Anzahl |
| **Q17** | Parallelrecherche R8, Q16: Cao, Brucks & Reimann, „Seeking Structure in Collections", *J. of Consumer Research* 52(3), DOI 10.1093/jcr/ucae071 | 2025 | **A** (übernommen, nur Abstract) | Sammeln wird vom Kontrollbedürfnis getrieben; sichtbare Struktur und Nähe zur Vollständigkeit verstärken; kein Zufall nötig |
| **Q18** | Parallelrecherche R8, Q48 und Abschnitt J.3 | 2026-11-27 | **A** (übernommen) | Zufallsbelohnungen in Spielstudien kaum besser als feste; 84 % der CFSS-Erfolge sind reine Zählleitern |
| **Q19** | Parallelrecherche R4, Quellen 19–20: pcgamer.com, pcgamesn.com, newgamenetwork.com, keengamer.com zu Two Point Hospital | 2018 | **B** (übernommen) | Sternstruktur gibt Struktur, aber „gleiche Ziele", „nach 5 Häusern repetitiv", Drei-Sterne-Grind |
| **Q20** | Parallelrecherche R4, Quellen 35–37: game8.co, primagames.com, pcinvasion.com, videogamer.com, destructoid.com zu Dave the Diver | o. D. | **B/C** (übernommen) | Tempo „völlig daneben", Hol-und-Bring-Aufgaben, erzwungene Minispiele; 7 Kapitel plus Prolog, 12–25 h |
| **Q21** | Parallelrecherche R4, Quellen 39–40: Guérin, GDC-Vortrag zu Spiritfarer, `https://media.gdcvault.com`, dazu gamespot.com | 2020–2022 | **B** (übernommen) | „Gameplay ist Geben, Geschichte ist Gegengabe" |
| **Q22** | Parallelrecherche R4, Quellen 26–28: techraptor.net, gameinformer.com, steamcommunity.com zu Stardew Valley | 2016 / o. D. | **B/C** (übernommen) | Keine Bedarfsprüfung bei Quests; Herz-Ereignisse mit Wahl; Auftragstafel; Energie anfangs knapp, später bedeutungslos |
| **Q23** | **Eigene Sachkenntnis, heute nicht belegt** | — | **C (ungeprüft)** | Strukturbeschreibungen in H.3 zu Stardew Valley (Morgen-TV, Schlafabrechnung), Civilization („noch eine Runde" nach dem Sieg, versetzte Fertigstellungen), Frostpunk (Tagesbericht mit Gesetzesentscheidung) |

**Rohdaten und Skripte** (nicht Teil des Projektordners, flüchtig): `/tmp/claude-0/-home-user-MMO/14c4740b-6fa9-55dd-93ea-af9a505e1284/scratchpad/steam/steam_raw.json`, `steam_raw2.json`, `fetch_steam.py`, `fetch2.py`, `analyse.py`, `leitern.py`, `tabellen.py`. Wer die Messung wiederholen will, braucht nur die beiden Fetch-Skripte; sie laufen mit der Standardbibliothek und ohne Schlüssel.

---

## V. Nachzuholen: die nicht ausgeführten Suchanfragen

Damit der nächste Lauf nicht neu überlegen muss. **Deutsch (5):**

1. „Noch ein Tag" Spielgefühl Aufbauspiel Tagesstruktur Abendbilanz Design
2. Wirtschaftssimulation Spielerbindung erste Stunde Onboarding Kritik repetitiv
3. Supermarket Simulator Spielerkritik langweilig nach Stunden Wiederholung
4. Game Design Juice Rückmeldung Zahlen Animation Aufbauspiel deutsch
5. Simulationsspiele Kritik Pflichtaufgaben Mikromanagement nervt Rezensionen

**Englisch (9):**

6. „just one more turn" Civilization design why addictive turn structure
7. Stardew Valley „one more day" design day structure morning TV sleep screen
8. GDC talk daily loop management sim session structure end of day report
9. Supermarket Simulator reviews repetitive boring after hours criticism
10. Dave the Diver day loop pacing design postmortem interview
11. Balatro design interview „one more run" run length pacing
12. Vampire Survivors design postmortem achievement spread progression
13. Two Point Hospital star rating grind criticism campaign structure
14. game feel juice tycoon management sim feedback number animation GDC

Bei dünnen Ergebnissen `mode: extended`. Besonders wertvoll wären Entwicklervorträge zu **Gas Station Simulator** (höchster Medianwert meines Feldes, 54,6 % über 101 Erfolge) und zu **Stacklands** (46,9 %, kein Erfolg unter 5 %) – beide habe ich gemessen, über ihre Entstehung weiß ich nichts.
