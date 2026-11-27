# R9 – Katalog von Fortschritts-, Meisterschafts- und Sammelmechaniken (ohne Glücksspiel)

**Stand:** 2026-11-27. **Auftrag:** mindestens 50 konkrete Mechaniken aus Spielen, je mit Beispiel, Funktionsweise, bedientem Antrieb, Risiken, Eignung für unsere Händlersimulation und Aufwand; dazu Bewertung der Lücken bei den Vorbildern und eine priorisierte Top-25-Empfehlung. **Enthalten:** 68 Mechaniken in 17 Gruppen (M01–M68).
**Status aller Gestaltungsaussagen:** *Vorschlag (Claude)*. Alle Spielzahlen sind **Platzhalter**.
**Leitplanken (eingehalten):** kein Glücksspiel, kein Pay-to-win, keine Zufallskisten, keine unendliche passive
Geldquelle, kein sinnloses Wiederholen.

---

## 0. Methodik, Datenbasis und harte Grenzen

### 0.1 Was verlangt war und was tatsächlich ging – ehrlich

**Die Methodikvorgabe „mindestens 12 WebSearch-Anfragen" ist in diesem Lauf NICHT erfüllt.** Der erste Suchversuch wurde mit der Meldung abgewiesen, das Web-Suchbudget dieses Durchlaufs sei aufgebraucht (Grenze: 200 Suchen pro Durchlauf, geteilt von allen parallel laufenden Recherchen R1–R8). **Anzahl durchgeführter WebSearch-Anfragen: 0.** Umgehungen über curl, Browser, Leseproxys oder Archivdienste sind ausdrücklich verboten und wurden nicht versucht.

Damit diese Datei trotzdem belastbar ist, habe ich die Beleglage auf drei andere Füße gestellt:

| Ersatzquelle | Umfang | Stufe |
|---|---|---|
| **Eigene Primärdatenerhebung über die beiden erreichbaren Steam-Hosts** (3 Endpunkte, kein Schlüssel nötig) | 53 Spiele Store-Daten, 22 Spiele vollständige Erfolgsquoten, 40 Namensauflösungen | **A** |
| **Parallelrecherchen im selben Ordner** (R1, R2, R3, R4, R7, R8) | deren Befunde und Quellentabellen, von mir *nicht* nachgeprüft | A/B/C wie dort angegeben |
| **Eigenes Fachwissen** (Modellstand Mai 2026) für Mechaniken, die ich über die Steam-Schnittstellen nicht belegen kann | ca. 20 der 68 Zeilen | **ungeprüft** |

**Konsequenz für den Leser:** Jede Mechanikzeile trägt ein Belegzeichen. Wer dieser Datei nur das glauben will, was
belegt ist, liest ■ und □ und überspringt ○.

### 0.2 Belegzeichen (Legende)

| Zeichen | Bedeutung | Nachprüfbarkeit |
|---|---|---|
| **■** | eigene Messung über die Steam-Schnittstellen am 2026-11-27 (Erfolgsquoten, Erfolgsanzahl, Kategorie-Merkmale) | voll, Endpunkt in Quelle Q1/Q2 |
| **□** | wörtlicher Text des Entwicklers auf der Steam-Seite, am 2026-11-27 abgerufen. Belegt, **was beworben wird**, nicht wie es sich spielt | voll für den Wortlaut |
| **○** | eigenes Fachwissen, in diesem Lauf **nicht** per Quelle geprüft. Als Anregung lesen, nicht als Beleg | keine |
| **▲** | Befund einer Parallelrecherche (R1–R8), dort mit Quelle belegt, von mir nicht nachgeprüft | mittelbar |

### 0.3 Spalten des Katalogs

- **Antrieb** – nach der in R8 verwendeten Einordnung: *Kompetenz* (sichtbares Besserwerden), *Autonomie* (selbst
  gewählte Ziele), *Verbundenheit* (Figuren, Erinnerung), *Vollständigkeit* (Sammeltrieb), *Status* (Rang, Titel),
  *Neugier*, *Ausdruck*, *Ordnung*, *Selbstvergleich*, *Planungslust*.
- **Eignung** – *hoch* = passt zur Kernschleife aus KONZEPT.md §5 ohne neue Großsysteme; *mittel* = passt, braucht ein
  eigenes System; *niedrig* = widerspricht einer Leitplanke oder dem Spielgefühl.
- **Aufwand** – eigene Schätzung, Platzhalter: **S** = 1–3 Personentage, **M** = 1–3 Wochen, **L** = über ein Monat
  (jeweils Regeln, Oberfläche und Tests zusammen, ohne Kunstinhalte).

### 0.4 Erhobene Daten (reproduzierbar)

Alle Abrufe 2026-11-27. Skripte im Scratchpad, nur Standardbibliothek:
`/tmp/claude-0/-home-user-MMO/14c4740b-6fa9-55dd-93ea-af9a505e1284/scratchpad/`
(`verify.py`, `resolve.py`, `details.py`, `snip.py`, `ach.py`, `q.py`, Rohdaten `details.json`, `ach_summary.json`).

Nicht funktioniert hat der Rezensions-Endpunkt `store.steampowered.com/appreviews/<id>?json=1`: er liefert eine
**leere Antwort** (0 Bytes, zweimal versucht, mit und ohne Browser-Kennung). Rezensionszahlen stehen in dieser Datei
deshalb **nicht**; wo sie gebraucht werden, verweise ich auf R3/R7.

---

## 1. Primärdatenbefunde, die den Katalog steuern

Diese fünf Messungen sind in R3/R7 **nicht** enthalten (die messen Verteilungen ganzer Erfolgslisten; ich messe die
Beteiligung an *einzelnen Mechaniktypen*) und sie entscheiden mehrere Empfehlungen weiter unten.

### 1.1 Ausstattungsmatrix: welche Stützmechaniken die Vorbilder überhaupt haben (■)

Maschinenlesbare Steam-Kategorien, eigene Messung über Q2. „J" = vorhanden.

| Spiel | Erfolge | Ranglisten | Statistiken | Workshop | Editor | Käufe im Spiel |
|---|---|---|---|---|---|---|
| **Car For Sale Simulator** | 57 | **J** | **J** | – | – | – |
| **Supermarket Simulator** | 15 | – | – | – | – | – |
| **Car Mechanic Simulator 2021** | 46 | – | **J** | **J** | **J** | – |
| Car Dealer Simulator (2025) | 212 | – | – | – | – | – |
| Gas Station Simulator | 101 | – | – | – | – | – |
| PowerWash Simulator | 100 | – | – | – | – | – |
| Dorfromantik | 85 | **J** | – | – | – | – |
| Mini Metro | 73 | **J** | – | **J** | – | – |
| Mini Motorways | 170 | **J** | – | – | – | – |
| Slay the Spire | 46 | **J** | **J** | **J** | – | – |
| Monster Hunter: World | 100 | **J** | **J** | – | – | – |
| Euro Truck Simulator 2 | 114 | – | – | **J** | **J** | – |
| Cities: Skylines | 135 | – | – | **J** | **J** | – |
| Factorio | 88 | – | – | – | **J** | – |
| House Flipper 2 | 60 | – | – | – | **J** | – |
| Elite Dangerous | **0** | – | – | – | – | **J** |
| Trackmania | **0** | – | – | – | – | – |
| Recettear | **0** | – | – | – | – | – |

**Drei Befunde.** (1) *Supermarket Simulator* hat von den vier Stützmechaniken **keine einzige** – kein Statistik-,
kein Rangliste-, kein Mod-Unterbau. (2) *Car For Sale Simulator* hat Ranglisten **und** Statistiken bereits aktiv –
unser Vorbild besitzt also Werkzeuge, die es im Spiel kaum nutzt. (3) *Elite Dangerous* ist in dieser Auswahl das
einzige Spiel mit Käufen im Spiel und hat **null** Steam-Erfolge: Erfolge sind kein Pflichtbestandteil des Genres
(deckt sich mit ▲R3 zu *Recettear*).

### 1.2 Wie schnell Stufenleitern zerfallen – sechs Serien aus vier Spielen (■)

| Serie | Spiel | Stufen und Quoten | Gesamtabfall |
|---|---|---|---|
| `questmaster_00…05` | Dorfromantik | 11,5 → 10,8 → 9,7 → 7,4 → 6,0 → **4,8 %** | **2,4×** |
| `TROPHY_41 → 42 → 43` | PowerWash Simulator | 62,7 → 60,2 → **55,8 %** | **1,1×** |
| `…_champion_completed` je Region | Wartales | 51,3 → 28,2 → 24,0 → 15,0 → **11,8 %** | 4,3× |
| `ACH_CardCollector1…5` | TCG Card Shop Simulator | 83,9 → 43,1 → 14,4 → 7,0 → **1,7 %** | **49×** |
| `Vintageprestige1…3` | Car Dealer Simulator | 0,9 → 0,3 → **0,1 %** | 9× |
| `AchBronze/SilverSkellyTrophy` | Hades | 12,4 → **7,3 %** | 1,7× |

**Das ist die wichtigste Zahl dieser Datei.** ▲R3 hat an *Car For Sale Simulator* die Regel abgeleitet: eine Zählserie trägt nur, wenn die gezählte Handlung im Kern der Schleife liegt (`bargain` fällt 2×, `washcar` 56×). Meine Messung bestätigt das an einem **zweiten, unabhängigen Spiel**: Dorfromantiks Quest-Leiter fällt über **sechs** Stufen nur um Faktor 2,4, weil Quests dort jede Partie betreffen.

**Aber sie bestätigt es nicht vollständig** – siehe Widerspruch W2 in Abschnitt 4: Die Sammelleiter von *TCG Card Shop Simulator* betrifft ebenfalls die Kerntätigkeit (Karten sammeln ist der Spielzweck) und fällt trotzdem um Faktor 49. Der Unterschied liegt vermutlich in der **Schrittweite** (Kartenzahl je Stufe wächst steil), nicht in der Tätigkeit. **Folgerung, konservativ:** Nicht die Tätigkeit allein entscheidet, sondern Tätigkeit **und** Schrittweite. Eine Leiter ist nur dann flach, wenn beide stimmen.

### 1.3 Wie viele Spieler ein Kampagnenende überhaupt sehen (■)

| Erfolg | Spiel | Quote |
|---|---|---|
| `GSS_ACH_72_GAME_COMPLETE` | Gas Station Simulator | **29,9 %** |
| `achiv_unlock_allupgrade_stage1` | Car Mechanic Simulator 2021 | 14,7 % |
| `achiv_finish_allmissions_stage1` (alle Handgeschriebenen) | Car Mechanic Simulator 2021 | **4,1 %** |
| `kings_to_the_seventh_generation` (7 Generationen) | Crusader Kings III | 3,2 % |
| `ACHIEVEMENT_100` | Forza Horizon 5 | 4,2 % |

**Spannweite des Kampagnenabschlusses in diesem Genre: 4 bis 30 %.** Begründung der Spannweite: Die beiden Endpunkte messen Unterschiedliches – *Gas Station Simulator* zählt das Ende einer vorgegebenen Aufbaukette, *Car Mechanic Simulator 2021* das Abarbeiten **aller** handgeschriebenen Aufträge (ein strengerer Maßstab). Für unsere Planung nehme ich **15–25 %** an (Mitte der Spanne, nach unten korrigiert, weil unsere Hauptquest laut ▲R4 fünf bis sieben Abschnitte haben soll und damit länger ist als eine Aufbaukette). **Das ist eine Schätzung, kein Messwert.**

### 1.4 Tages- und Wochenziele: Beteiligung 39–48 % (■)

*Mini Motorways*: `dailychallenge.submitscore` **47,6 %**, `weeklychallenge.submitscore` **39,1 %** – bei 170 Erfolgen mit Median 8,2 %. Beide Werte liegen weit über dem Median des Spiels; freiwillige Tages- und Wochenaufgaben werden also **überdurchschnittlich** angenommen. Einschränkung, die man mitlesen muss: Der Erfolg heißt „submitscore" und belegt **einmaliges** Teilnehmen, **nicht** Wiederkehren. Als Bindungsbeleg taugt er nicht.

### 1.5 Der Warnfall direkt im eigenen Genre (■)

**Car Dealer Simulator** (App 2404880, 29.05.2025, Autohändler-Simulation, also unser unmittelbarer Nachbar): **212 Erfolge, Median 1,7 %, Maximum 95,6 %, Minimum 0,0 %.** Das ist eine schlechtere Kalibrierung als alle 33 in ▲R3 gemessenen Spiele außer *Software Inc.* Der Store-Text bewirbt genau unsere Schleife (□ „your task is to buy low, fix up, and sell high. Over time, as you master your initial challenges, you'll have the chance to take over the business"). Die Prestige-Kette dort liegt bei 0,9 / 0,3 / 0,1 %.

**Lehre:** Der Fehler „viele Erfolge, fast alle unerreichbar" wird in unserem Genre **gerade jetzt** gemacht. Das ist kein Altlastenproblem von 2015.

---

## 2. Der Katalog: 68 Mechaniken in 17 Gruppen

### Gruppe A – Ränge und Titel

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M01 | **Händlerrang mit Beförderungsstufen** | Deep Rock Galactic □ „work your way up the ranks and become a star employee" | Feste, benannte Stufen; Aufstieg durch Kerntätigkeit; jede Stufe öffnet **Zugang** (Quellen, Auktionen, Kundengruppen), nicht Stärke | Status, Kompetenz | Rang als Pflichtgefühl; zu große Stufenabstände erzeugen Grind | **hoch** | M |
| M02 | **Zertifikate/Lizenzen als Zugangsschlüssel** | Elite Dangerous □ „develop your skills and knowledge, and earn the right to stand tall among the ranks"; Führerscheinprüfungen in Rennspielen ○ | Nicht Zähler, sondern **Prüfung**: eine Aufgabe muss gekonnt werden (z. B. 5 Bewertungen unter 5 % Abweichung ⇒ Gutachter-Schein) | Kompetenz, Status | Prüfungsangst; Sperre für schwächere Spieler ⇒ Wiederholung ohne Kosten nötig | **hoch** | M |
| M03 | **Frei wählbarer Titel zum Anzeigen** | Siegel/Titel in Online-Rollenspielen ○ | Erworbene Titel sind anzeigbar (Schild am Tor, Briefkopf, Visitenkarte) | Status, Ausdruck | wirkungslos ohne Ort zum Zeigen; im Einzelspieler schwächer | mittel | S |
| M04 | **Verbands-/Zunftmitgliedschaft mit Rechten und Pflichten** | Fraktionen in Wartales ○/□ | Beitritt gibt Regeln (Mindestgarantie, Preisbindung) und Vorteile (Auktionszugang, Schlichtung) | Status, Verbundenheit | Mitgliedschaft als Zwang; Verwaltungsaufwand im Spiel | mittel | M |
| M05 | **Ruf-Matrix getrennt vom Rang** | Elite Dangerous □ „reputation"; KONZEPT.md §6.5 | Mehrere unabhängige Rufachsen (Käufer, Verkäufer, Branche, Behörde) statt einer Zahl | Status, Ordnung | unverständlich, wenn zu viele Achsen; Rufverlust als 2–3× wirkender Rückschlag (▲R8) | **hoch** | M |

**Anmerkung zur Gruppe.** Ränge sind die billigste Form von Fortschritt, die sich nicht wie Grind anfühlt – **wenn**
die Stufe Zugang statt Stärke gibt. Das Vorbild *Car For Sale Simulator* hat keinen Rang (■ Erfolgsliste besteht zu
89 % aus Zählserien, ▲R3), und *Supermarket Simulator* ersetzt ihn durch eine reine Stufennummer (▲R3: zwei Erfolge
fressen dort fast die gesamte Spielzeit).

### Gruppe B – Meisterschaftsleisten (Fähigkeiten wachsen durch Nutzung und Arbeitshistorie)

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M06 | **Fertigkeit wächst durch Nutzung** | Stardew Valley □ „Improve your skills over time … you'll level up in 5 different areas"; ■ `MasterOfTheFiveWays` 18,1 %; Kingdom Come □ „Improve your skills, earn new perks" | Jede ausgeführte Handlung schreibt in ihre Fertigkeit; keine freien Punkte | Kompetenz | **Nutzungs-Grind** (absichtliches Wiederholen ohne Sinn) | **hoch** | M |
| M07 | **Trefferquote der eigenen Schätzung als Leiste** | kein Vorbild im Genre gefunden ○; ▲R8 F1 | Spieler schätzt vor jedem Kauf; Abweichung wird gemessen, Verlauf der letzten 20 Bewertungen sichtbar | Kompetenz, Selbstvergleich | Zahlenangst bei Einsteigern ⇒ Anzeige abschaltbar | **sehr hoch** | S–M |
| M08 | **Arbeitshistorie als Lebenslauf (Spieler und Mitarbeiter)** | KONZEPT.md §6.6; kein Genre-Vorbild gefunden ○ | Ereignisliste statt Zahlenstand: „142 Transporter bewertet, davon 11 Fehlkäufe" – Fertigkeit wird daraus **abgeleitet** | Kompetenz, Ordnung | Datenmenge im Speicherstand; schwer zu erklären | **hoch** | M |
| M09 | **Teilfertigkeiten je Fahrzeugklasse oder Marke** | Car Mechanic Simulator 2021 □ „Skills and garage upgrade system"; Waffenränge in Jagdspielen ○ | Spezialisierung entsteht aus dem eigenen Bestand, nicht aus einer Auswahl im Menü | Kompetenz, Autonomie | Zwang zur Monokultur (nur noch eine Klasse kaufen) | **hoch** | M |
| M10 | **Sofortige Abweichungsanzeige (bewusstes Üben)** | ▲R8 K.2 | Nach Inspektion: „du 8.200, Marktwert 9.050, 9 % zu niedrig" – Zahl **und** Einordnung, informierend formuliert | Kompetenz | belehrender Ton; Überjustifizierung bei Lob-Formulierung (▲R8 F.1) | **sehr hoch** | S |
| M11 | **Verlaufskurve statt Punktstand** | Handicap-Logik im Sport ○ | Angezeigt wird die Entwicklung über die letzten N Vorgänge, nicht ein Gesamtwert | Kompetenz, Selbstvergleich | Kurve kann auch abwärts zeigen ⇒ nie mit Strafe verbinden | **hoch** | S |

**Anmerkung zur Gruppe.** Hier liegt unser eigentliches Unterscheidungsmerkmal. **Kein** einziges der 53 gemessenen
Spiele bewirbt eine Meisterschaftsleiste für **Schätzgenauigkeit**. *Stardew Valley* zeigt aber, dass „Fertigkeit
durch Nutzung" ankommt: der Erfolg für alle fünf Fertigkeiten auf Maximum liegt bei 18,1 % – über dem Spielmedian
von 16,4 % (■), also **überdurchschnittlich** angenommen.

### Gruppe C – Sammlungen und Enzyklopädien

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M12 | **Fahrzeugkatalog mit bekannten Leerstellen (Album)** | Hot Wheels Unleashed □ „Collect the best vehicles"; Tierlexika in Sammelspielen ○ | Alle Felder sind von Anfang an **sichtbar und benannt**: Karosserieform je erfundener Marke, ein Wagen je Baujahrzehnt | Vollständigkeit, Ordnung | **■ Warnung:** Sammelleitern können so steil fallen wie Zählleitern (TCG CSS 83,9→1,7 %) | **hoch** | M |
| M13 | **Museum/Schauraum: Stücke ausstellen statt verkaufen** | Stardew Valley □ „Donate artifacts and minerals to the local museum"; Projektauto in CMS2021 □ | Ausgestellte Autos sind aus dem Verkauf heraus – echte Abwägung zwischen Geld und Sammlung | Vollständigkeit, Ausdruck | gebundenes Kapital kann Einsteiger ruinieren ⇒ Ausstellplätze begrenzt und rückholbar | **hoch** | M |
| M14 | **Enzyklopädie, die sich durch Arbeit füllt** | Bestiarien in Aufbauspielen ○; Dave the Diver □ „collected" | Jedes bearbeitete Modell trägt echtes Wissen ein: typische Mängel, Teilepreise, Nachfragekurve. Das Wissen **nützt** beim nächsten Kauf | Neugier, Kompetenz | Nachschlagewerk als Hausaufgabe; Textmenge | **sehr hoch** | M |
| M15 | **Kundenporträts / Stammkundenkartei** | ▲R4 §6.3 Personenkette; Figurensammlungen in Laden-Simulationen ○ | Jeder wiederkehrende Kunde bekommt eine Karte mit Vorlieben, Geschichte, vergangenen Geschäften | Verbundenheit, Vollständigkeit | Schreibaufwand; Karten wirken leer, wenn generiert | **hoch** | M |
| M16 | **Fundliste von Besonderheiten (Scheunenfunde)** | Car Mechanic Simulator 2021 □ „Barn finds", „Junkyard hunts" | Endliche, benannte Liste besonderer Fahrzeuge, die **über Hinweise** auffindbar sind – nicht über Würfel | Neugier, Vollständigkeit | **Glücksspielnähe**, wenn der Fund zufällig ist ⇒ nur deterministische Hinweise (Historienlücke, Inseratstext, Ortsgerücht) | **sehr hoch** | M |
| M17 | **Sammelalbum für Teile, Motoren, Ausstattungen** | ○ | Zweite, feinere Sammelachse unterhalb der Fahrzeuge | Vollständigkeit | Zettelwirtschaft; konkurriert mit M12 um Aufmerksamkeit | mittel | S |
| M18 | **Vollständigkeitsanzeige – bewusst klein gehalten** | ▲R3 §4.5 (Kritik an der Perfektions-Anzeige in Stardew Valley); ■ Terraria `ALL_TOWN_SLIMES` 6,0 % | Vollständigkeit **nur je Set** anzeigen, **keine** globale Gesamtprozentzahl | Vollständigkeit | kippt Entspannung in Pflicht; ▲R3: „den optimalen Weg zu suchen ist das Gegenteil von …" | mittel | S |
| M19 | **Set-Abschluss belohnt ausdrücklich ohne Spielstärke** | PowerWash Simulator, Kosmetik-Kopplung ▲R3 §4.5; Deep Rock Galactic □ „thousands of cosmetics" | Abschluss gibt Dekoration, Platzierung im Schauraum, Eintrag in der Chronik | Vollständigkeit, Ausdruck | wirkt billig, wenn die Kosmetik nicht sichtbar ist | **hoch** | S |

**Anmerkung zur Gruppe.** ▲R8 F4 argumentiert, eine Sammlung mit **bekannten** Leerstellen bediene das
Kontrollbedürfnis besser als eine Zufallsziehung. Meine Messung kann das weder bestätigen noch widerlegen (W2), zeigt
aber: *wie* man die Stufen schneidet, entscheidet mehr als *dass* es eine Sammlung ist. **Deshalb: viele kleine Sets
(6–12 Felder) statt einer großen Leiter.**

### Gruppe D – Rekorde und Bestleistungen

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M20 | **Persönliche Bestleistung je Kennzahl** | PowerWash Simulator □ „beat your best scores in Challenge Mode"; Dorfromantik □ „To beat the highscore" | Bestmarke für Tagesgewinn, Marge, kürzeste Standzeit, längste Serie ohne Reklamation | Selbstvergleich | Jagd auf eine einzige Kennzahl verengt das Spiel ⇒ mehrere, gleichwertige Marken | **hoch** | S |
| M21 | **Bestwert je Szenario (wiederholbar)** | PowerWash Simulator □ „Time Challenge … Water Challenge"; Medaillenzeiten in Rennspielen ○ | Gleiche Startlage, mehrfach spielbar, beste eigene Leistung bleibt stehen | Selbstvergleich, Kompetenz | Wiederholungszwang bei Perfektionisten | mittel | M |
| M22 | **Übungsplatz mit Messwert** | ■ Hades Trainingspuppen-Trophäen 12,4 % / 7,3 % | Abgetrennter Ort zum Üben (Bewerten, Verhandeln) mit Punktwert ohne Geldfolge | Kompetenz | **■ geringe Beteiligung** (7–13 %) ⇒ klein halten, nicht ausbauen | mittel | S |
| M23 | **Serie, die nichts wegnimmt** | ■ Gegenbeispiel: `bargain`-Serie in CFSS fällt nur 2× (▲R3) | „14 Geschäfte ohne Reklamation" wird als Bestmarke festgehalten; ein Abbruch **löscht nichts** | Selbstvergleich | Serienabbruch wirkt 2–3× stärker negativ als der Fortschritt positiv (▲R8 N.3) | **hoch** | S |

### Gruppe E – Hall of Fame und Statistikseiten

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M24 | **Statistikseite mit Verlauf** | ■ Statistik-Merkmal aktiv bei CFSS, CMS2021, Project Hospital, Slay the Spire, Monster Hunter: World | Eigene Zahlen über Zeit: Marge, Standzeit, Trefferquote, Reklamationsquote, Umschlag | Ordnung, Kompetenz | Zahlenfriedhof ohne Einordnung ⇒ immer Vergleich zum eigenen Mittel | **hoch** | S–M |
| M25 | **Hall of Fame der eigenen Geschäfte** | ○ | Die zehn besten Verkäufe **mit Geschichte**: welches Auto, welcher Kunde, welches Argument | Verbundenheit, Status | wirkt leer, wenn nur Zahlen stehen | **hoch** | S |
| M26 | **Jahresrückblick / Chronik** | ○ (Jahresrückblicke in Medien-Diensten) | Am Jahresende: eine Seite mit dem markantesten Geschäft, dem größten Fehler, der Entwicklung | Ordnung, Identität | Kitsch; Datenschutzfreiheit unproblematisch, weil alles lokal | **hoch** | M |
| M27 | **Fahrzeug-Lebenslauf nach dem Verkauf** | baut auf KONZEPT.md §6.1 ○ | Verkaufte Autos tauchen wieder auf: beim Kunden gesehen, später erneut im Markt, mit der eigenen Reparatur in der Historie | Verbundenheit, Neugier | Rechenlast; kann als Vorwurf wirken, wenn nur Mängel zurückkommen | **hoch** | M |

### Gruppe F – Zielleitern und Zielstapel

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M28 | **Drei gleichzeitige Ziele unterschiedlicher Länge** | ▲R8 K.1; ■ Wartales Regionen-Kette 51,3→11,8 % | Immer sichtbar: das nächstfertige, ein mittleres, ein langfristiges. Nach jedem Abschluss rückt eins nach | Planungslust, Kompetenz | **Hamsterrad**, wenn Ziele erzeugt statt ausgewählt werden (▲R8 V8) | **sehr hoch** | M |
| M29 | **Stufenziel mit neuer Regel je Stufe** | ▲R4 Bauart B (Szenarienkette); ■ Two Point Campus Median 9,4 % | Jede Stufe bringt eine **neue Regel** (Leasing, Flotte, Umweltzone), nicht eine höhere Zahl | Neugier, Kompetenz | ▲R4: „fast alle Szenarien haben die gleichen Ziele" ⇒ Wiederholungsgefühl | **hoch** | L |
| M30 | **Quartalsziele ohne Neuanfang** | ▲R4 §6.3 | Abschnittsziele mit wechselndem Schwerpunkt, aber der Betrieb bleibt bestehen | Planungslust | Ziel wirkt beliebig, wenn es nicht aus dem Bestand folgt | **hoch** | M |
| M31 | **Endlicher, handgeschriebener Zielkatalog** | ▲R8 V8 | Feste Zielliste in Daten, Auswahl nach Lage; **kein** Generator | Autonomie | Katalog muss groß genug sein (Platzhalter: 120–200 Ziele) | **hoch** | M |

### Gruppe G – Tages- und Wochenziele ohne Strafe

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M32 | **Tagesziel aus dem laufenden Bestand** | ■ Mini Motorways Tagesaufgabe 47,6 % Beteiligung; □ „Compete … in Daily and Weekly Challenges" | „Heute: ein Auto über Marktwert verkaufen" – abgeleitet aus dem, was ohnehin auf dem Hof steht. **Spieltag, nicht Kalendertag** | Planungslust | **Echtzeitfenster = FOMO** (▲R8 V1) ⇒ ausgeschlossen | **hoch** | S |
| M33 | **Wochenlage mit festem Startwert** | Slay the Spire □ „Daily Climbs allow you to compare yourself with every other player"; KONZEPT.md §6.8 | Alle Spieler bekommen denselben Hof, dieselben Angebote; Ergebnis vergleichbar | Selbstvergleich, Kompetenz | Sozialvergleich demotiviert Schwächere (▲R8 I) ⇒ freiwillig, außerhalb der Kampagne | **hoch** | M |
| M34 | **Auftragsbuch mit Ablehnbarkeit** | ▲R4 §2.2 | Aufträge liegen im Buch, verfallen **nicht** mit Strafe, Ablehnen ist folgenlos | Autonomie | zu viele offene Aufträge erzeugen Listendruck ⇒ Deckel (Platzhalter: 5 gleichzeitig) | **hoch** | S |

### Gruppe H – Meilensteinbelohnungen (Inhalte, Dekoration, Komfort statt Macht)

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M35 | **Inhalt statt Macht** | PlateUp! □ „additional content and challenges unlocked through progression" | Meilenstein öffnet neue Einkaufsquelle, neuen Kundentyp, neue Regel – keine Zahlenerhöhung | Neugier | Inhaltsbedarf wächst; Freischaltung kann zur Mauer werden | **sehr hoch** | M |
| M36 | **Dekoration und Kosmetik** | Deep Rock Galactic □ „Unlock thousands of cosmetics"; PowerWash-Kopplung ▲R3 | Schilder, Lackierungen, Möbel, Kaffeemaschine im Wartebereich | Ausdruck | ohne Sichtbarkeit wirkungslos | **hoch** | S |
| M37 | **Komfort-Freischaltungen** | ○ | Bedienhilfen als Belohnung: Mehrfachauszeichnung, Filter, Schnellbewertung, Sortiervorlagen | Kompetenz, Ordnung | **Gefahr:** Komfort, der vorher fehlte, fühlt sich wie künstliche Bremse an ⇒ nur **zusätzlichen** Komfort freischalten | **hoch** | S |
| M38 | **Räumliche Freischaltung** | ■ Gas Station Simulator (Median 54,6 %, freundlichste gemessene Verteilung); CFSS/SMS Ausbau | Neue Halle, zweite Hebebühne, zweiter Standort | Planungslust | Standortwechsel entwertet die alte Gestaltung ⇒ Mitnehmen erlauben | **hoch** | M |

### Gruppe I – Prestige, Neustart, Dynastie und Generationswechsel

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M39 | **Prestige mit Übertrag (Neustart mit Bonus)** | ■ Rogue Legacy 29 Erfolge, Median 24,2 %; Aufstiegs-Schleifen in Leerlaufspielen ○ | Neustart behält einen Teil (Wissen, Album, Rang), Geld fällt weg | Kompetenz, Ordnung | **entwertet den ersten Durchgang**; Nähe zum Leerlauf-Genre; widerspricht „keine unendliche Geldquelle", wenn der Bonus multipliziert | **niedrig** | M |
| M40 | **Dynastie / Generationswechsel** | Crusader Kings III □ „lead your dynasty … spans generations"; ■ `kings_to_the_seventh_generation` **3,2 %** | Nachfolger übernimmt den Betrieb mit Erbe, Schulden und Ruf | Verbundenheit, Identität | ■ sehr geringe Beteiligung an Generationenzielen; Bruch mitten im Spielstand | **niedrig** | L |
| M41 | **Zweigbetrieb statt Neustart** *(eigener Gegenvorschlag)* | ○ | Statt Neuanfang: ein **zweiter Hof** mit eigener Lage und eigenen Regeln, der alte läuft unter einem Verwalter weiter (ohne Gewinn ohne Aufsicht, siehe Leitplanke) | Planungslust, Autonomie | Verwaltungslast; Gefahr passiver Geldquelle ⇒ Verwalter nur kostendeckend | **hoch** | M |
| M42 | **Nachfolger einarbeiten** | ○; KONZEPT.md §6.6 Mitarbeiter mit Arbeitshistorie | Ein Mitarbeiter übernimmt eine Aufgabe dauerhaft, **nachdem** der Spieler sie ihm vorgemacht hat (seine Historie lernt aus den eigenen Geschäften) | Verbundenheit, Kompetenz | KI-Mitarbeiter, der besser verkauft als der Spieler, nimmt das Spiel weg ⇒ immer schlechter als der Spieler-Bestwert | **hoch** | M |

**Anmerkung zur Gruppe, ausdrücklich warnend.** Beide klassischen Formen (M39, M40) messen in meinen Daten **schlecht**:
CK3-Generationenziel 3,2 %, `Vintageprestige` in *Car Dealer Simulator* 0,9/0,3/0,1 % (■). **Einschränkung:** Eine
Erfolgsquote misst, wie viele den **Erfolg** haben, nicht wie viele die **Mechanik** nutzen – wer dreimal prestigt,
ohne den Erfolg zu holen, ist unsichtbar. Der Befund ist ein Warnsignal, kein Beweis (W6).

### Gruppe J – Szenarien und Herausforderungen mit festem Startwert

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M43 | **Szenario mit festem Startwert und Zielbedingung** | Transport Fever 2 □ „3 exclusive scenarios across all landscape types to challenge your skills"; Factorio □ „interesting challenges in the form of Scenarios" | Vorgegebene Lage („übernimm einen Hof mit 9 Problemautos und 4.000 € Schulden"), klares Ziel, kein Aufbau von null | Kompetenz, Planungslust | ▲R4: Szenarien tragen nur, wenn jedes **eine neue Regel** mitbringt | **sehr hoch** | M |
| M44 | **Tageslage / Wochenlage identisch für alle** | Slay the Spire □ Daily Climb; Spelunky 2 □ „randomized challenges" (mit geteiltem Seed ○) | Derselbe Startwert für alle Spieler eines Zeitraums, Ergebnis vergleichbar | Selbstvergleich | braucht Online-Teil für den Vergleich; sonst bleibt der Reiz halb | **hoch** | M |
| M45 | **Startwert teilen** | Dorfromantik □ Highscore-Jagd; Seed-Weitergabe in Aufbauspielen ○ | Spieler gibt „Lage 4711" weiter; Freund spielt genau denselben Hof | Verbundenheit, Selbstvergleich | nur sinnvoll, wenn der Regelkern wirklich deterministisch ist (KONZEPT.md §11 – gegeben) | **hoch** | S |
| M46 | **Härtegrade als Regeln, nicht als Zahlen** | Mini Metro □ „Normal mode for quick scored games, Endless for stress-free sandbox play, and Extreme for the ultimate challenge … Creative mode"; Frostpunk □ 3 Modi | Statt „Kunden zahlen 20 % weniger": „keine Gewährleistungsrückstellung", „nur Barzahlung", „kein Gutachter" | Autonomie, Kompetenz | Regelvielfalt vervielfacht Testaufwand | **sehr hoch** | M |

### Gruppe K – Optionale Ranglisten

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M47 | **Rangliste nur in der Wochenlage** | ■ Steam-Ranglisten aktiv bei CFSS, Dorfromantik, Mini Metro, Mini Motorways, Slay the Spire, Monster Hunter: World | Vergleich ausschließlich dort, wo alle dieselbe Lage hatten; nie im Kampagnenfluss (▲R8 V4) | Selbstvergleich, Status | Bestenlisten werden manipuliert ⇒ Ergebnis muss aus dem Replay nachrechenbar sein | **hoch** | S |
| M48 | **Freundesvergleich statt Weltliste** | ○ | Nur die eigene Freundesliste, keine globale Spitze | Verbundenheit | kleine Freundeslisten ⇒ leer | mittel | S |
| M49 | **Perzentil statt Platz** | ○ | „besser als 62 % der Teilnehmer" statt „Platz 18.422" | Selbstvergleich | Perzentil wirkt beschönigend; bei kleinen Teilnehmerzahlen unsinnig | **hoch** | S |

### Gruppe L – Foto- und Sammelmomente

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M50 | **Fotomodus mit Albumseite** | Euro Truck Simulator 2 □ „Capture the best moments … Try to get your own screenshot on this list!"; Fotomodi in Rennspielen ○ | Bild wird im Spiel gespeichert und an das Fahrzeug in der Historie gehängt | Ausdruck, Verbundenheit | Aufwand für Kamerasteuerung und Beleuchtung | mittel | M |
| M51 | **Erinnerungsstück je besonderem Geschäft** | ○ | Der Schlüsselanhänger des ersten verkauften Klassikers hängt im Büro an der Wand | Verbundenheit | nur wirksam, wenn das Büro sichtbar ist | **hoch** | S |
| M52 | **Teilbarer Abschlussbericht als Bild** | Mini Motorways □ „Export GIFs of your city layouts to share with your friends" | Monatsbericht/Jahreschronik als Bild exportierbar | Status, Ausdruck | Werbenutzen, aber kein Spielnutzen | mittel | S |

### Gruppe M – Autohaus-Gestaltung als Ausdruck

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M53 | **Freies Platzieren mit spürbarer Wirkung** | Planet Zoo □ „let your imagination run wild in the freedom of Sandbox mode"; KONZEPT.md §6.6 | Platzierung ändert Kundenlauf, Aufmerksamkeit, Verweildauer – nicht nur die Optik | Ausdruck, Planungslust | voller Bauteil-Editor ist der teuerste Posten im ganzen Katalog | mittel | L |
| M54 | **Schaufenster-Inszenierung (Platz = Aufmerksamkeit)** | TCG Card Shop Simulator □ „Organize shelves and card packs to make the customer shopping experience smooth"; SMS Regale ○ | Wenige, gute Plätze: was vorne steht, wird gesehen; das ist eine Entscheidung, keine Dekoration | Planungslust, Ausdruck | Optimierungsdruck („nur noch der beste Platz zählt") | **sehr hoch** | M |
| M55 | **Eigenes Logo, Schild, Hausfarben** | Euro Truck Simulator 2 □ „Upload and use your custom avatar and license plate" | Name, Farbe, Schriftzug, Logo aus Bausteinen; erscheint auf Schild, Rechnung, Kennzeichenhalter | Ausdruck, Identität | Missbrauch (anstößige Logos) bei Teilbarkeit | **hoch** | S |

### Gruppe N – Endgame und Sandkasten nach der Kampagne

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M56 | **Endlosmodus nach der Kampagne** | Frostpunk □ „the new Endless Mode that increases the replayability of the game"; CMS2021 □ „Endless gameplay" | Nach dem Ende läuft der Betrieb weiter, Ziele kommen aus dem offenen Zielkatalog | Autonomie | Leerlauf, wenn nur noch Zahlen wachsen | **sehr hoch** | S–M |
| M57 | **Sandkasten mit allem frei** | Planet Zoo □ Sandbox; Mini Metro □ Creative mode | Alles freigeschaltet, kein Geldzwang – zum Bauen und Ausprobieren | Ausdruck, Autonomie | entwertet Freischaltungen, wenn von Anfang an offen ⇒ erst nach Kampagne | **hoch** | S |
| M58 | **Selbstgesetzte Ziele als Spielweise** | ▲R8 K.1 („offene" Zielebene) | Spieler legt Regeln für sich fest: „nur ehrlich", „nur Transporter", „nie über 5.000 € einkaufen" – das Spiel zählt mit | Autonomie, Kompetenz | ohne Mitzählen bleibt es Fantasie ⇒ Spiel muss die Regel prüfen können | **sehr hoch** | M |
| M59 | **Neue Rolle nach der Kampagne** | ○ | Gutachter, Auktionator oder Ausbilder werden: dieselbe Welt, andere Aufgabe und andere Kennzahlen | Neugier, Kompetenz | fast ein zweites Spiel; Umfangsrisiko | mittel | L |

**Anmerkung zur Gruppe – „was motiviert nach 30 Stunden?"** Der Inhaber hat **62,8 Stunden** in *Car For Sale Simulator* und 41 von 57 Erfolgen (72 %) ▲. Das Spiel hat ihn also deutlich über 30 Stunden gehalten, und dennoch kippte die Stimmung in der Aufnahme nach Minute 12 ▲. **Das ist kein Widerspruch:** Stundenzahl misst Gewohnheit, Marker messen Erleben. Für das Endgame heißt das: Die Antwort nach 30 Stunden darf nicht „mehr vom Gleichen mit größeren Zahlen" sein, sondern muss aus M56–M59 kommen (offene Ziele, neue Rolle, Sandkasten, Szenarien).

### Gruppe O – Mod- und Szenario-Editor

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M60 | **Daten als offene Dateien** | ■ Editor-Merkmal aktiv bei CMS2021, ETS2, Cities: Skylines, Factorio, House Flipper 2 – **nicht** bei CFSS und SMS; KONZEPT.md §11 | Fahrzeuge, Kunden, Marken, Ziele liegen als JSON; Spieler können sie ersetzen | Ausdruck, Autonomie | Mod-Fahrzeuge brechen die Wirtschaft ⇒ Mods markieren, Ranglisten ausschließen | **hoch** | M |
| M61 | **Workshop-Anbindung** | ■ Workshop aktiv bei CMS2021, Terraria, Planet Zoo, CK3, Mini Metro, Cities: Skylines – **nicht** bei CFSS, SMS, Car Dealer Simulator | Hochladen und Abonnieren im Spiel | Verbundenheit, Ausdruck | Betreuungsaufwand; Rechtsfragen bei nachgebauten echten Marken (KONZEPT.md §13) | mittel | M |
| M62 | **Szenario-Editor für Spieler** | Factorio □ „in-game Map Editor … even add your own custom script"; Transport Fever 2 □ „in-game map editor" | Spieler bauen Startlagen und Zielbedingungen und teilen sie | Ausdruck, Planungslust | teuer; nur sinnvoll, wenn Szenarien (M43) schon stehen | mittel | L |

### Gruppe P – Saisons ohne FOMO

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M63 | **Saison als dauerhaft bleibender Inhaltsblock** | **Deep Rock Galactic □ wörtlich:** „features six full seasons of additional content on top of the base game, and it's all free. No time-limited battlepasses, no FOMO shop rotations, no gated content." | Saison bringt Inhalte, die **dauerhaft** bleiben und jederzeit nachspielbar sind | Neugier | Erwartungshaltung auf Nachschub | **sehr hoch** | M |
| M64 | **Jahreszeiten als Marktrhythmus im Spiel** | Stardew Valley □ „seasonal festivals"; ▲R1 §2.9 Saisonalität der Gebrauchtwagenpreise | Cabrio im Sommer, Allrad im Winter, Messe im Frühjahr – wiederkehrend, planbar, nie verpassbar | Planungslust | Wiederholung über Jahre; **Gegenbeispiel**: Forza Horizon 5 □ „dynamic seasons change the world every week. Keep coming back" = genau die FOMO-Form, die wir nicht wollen | **sehr hoch** | M |
| M65 | **Erfolgs-Sets je Erweiterung getrennt** | ▲R3 §1.7; ■ Warnung: Two Point Campus DLC-Erfolge bei 1,6–2,2 % | Jede Erweiterung bekommt eine **eigene** Erfolgsliste, damit die Hauptliste nicht verwässert | Ordnung | Steam-Technik muss früh richtig aufgesetzt werden | **hoch** | S |

### Gruppe Q – Erfolge mit Fortschrittsanzeige

| Nr | Mechanik | Beispiel (Beleg) | Funktionsweise | Antrieb | Risiken | Eignung | Aufw. |
|---|---|---|---|---|---|---|---|
| M66 | **Fortschrittsstatistik an jedem mehrstufigen Erfolg** | ▲R3 §1.4 (Steamworks-Fortschrittsstatistiken); ■ Statistik-Merkmal bei CFSS bereits aktiv | „7 von 20" steht direkt am Erfolg, im Spiel **und** im Steam-Überblick | Planungslust, Ordnung | ohne Deckel wird jede Leiste zur Grind-Einladung | **sehr hoch** | S |
| M67 | **Bedingung im Klartext, Teilschritte sichtbar** | ○; ▲R3 §2.3 (verstecktes Verlangen wird gehasst) | Kein Rätselraten: der Erfolg sagt, was er will, und zeigt, was fehlt | Kompetenz | nimmt Entdeckungserfolgen den Reiz ⇒ 3–5 echte Geheimerfolge ausnehmen | **hoch** | S |
| M68 | **Keine versteckten Erfolge für Pflichtinhalte** | ▲R3 §1.3 | Verstecken nur für Scherz- und Entdeckungserfolge, nie für Kampagne oder Sammlung | Ordnung | – | **hoch** | S |

---

## 3. Was bei den Vorbildern fehlt oder schwach ist

### 3.1 Gruppenweise Bewertung (■ für Ausstattungsmerkmale, ▲ für Befunde aus R3/R7, ○ sonst)

„vorhanden" = im Spiel erkennbar umgesetzt, „schwach" = vorhanden, aber ohne Wirkung oder mit Grind erkauft.

| Gruppe | Car For Sale Simulator | Supermarket Simulator | Car Mechanic Simulator 2021 |
|---|---|---|---|
| A Ränge und Titel | **fehlt** (keine Rangstruktur; 89 % Zählserien ▲R3) | schwach (Ladenstufe als reine Zahl ▲R3) | schwach (Garagenstufen □) |
| B Meisterschaft durch Nutzung | **fehlt** | **fehlt** | vorhanden (□ „Skills and garage upgrade system") |
| C Sammlung / Enzyklopädie | schwach (□ „Build a larger and more diverse collection", aber kein Album mit Leerstellen) | **fehlt** | **vorhanden und stark** (□ Barn finds, Junkyard hunts, 72 Autos) |
| D Rekorde / Bestleistungen | **fehlt** | **fehlt** | schwach (□ „Race track with time trial") |
| E Statistikseiten / Chronik | schwach (■ Statistik-Merkmal aktiv, im Spiel kaum sichtbar) | **fehlt** (■ kein Statistik-Merkmal) | schwach (■ Statistik-Merkmal aktiv) |
| F Zielstapel | **fehlt** (Zielsystem = Erfolgsliste) | **fehlt** | schwach (□ „randomly-generated orders" = Generator, kein Katalog) |
| G Tages-/Wochenziele | **fehlt** | **fehlt** | **fehlt** |
| H Meilensteine ohne Macht | schwach (Ausbau = mehr Kapazität) | schwach | vorhanden (Werkzeug, Hallen) |
| I Prestige / Dynastie | **fehlt** | **fehlt** | **fehlt** |
| J Szenarien mit festem Startwert | **fehlt** | **fehlt** | **fehlt** |
| K Optionale Ranglisten | schwach (■ Ranglisten-Merkmal aktiv, ohne erkennbare Rolle) | **fehlt** | **fehlt** |
| L Foto-/Sammelmomente | **fehlt** | **fehlt** | schwach (Projektauto als Schaustück □) |
| M Gestaltung als Ausdruck | schwach (Dekorationserfolge: `decoration_1/10/100` ▲R7) | vorhanden (Regalplanung) | schwach |
| N Endgame / Sandkasten | **fehlt** | **fehlt** | vorhanden (□ „Endless gameplay") |
| O Mod-/Szenario-Editor | **fehlt** (■ kein Workshop, kein Editor) | **fehlt** (■ keines von beiden) | **vorhanden** (■ Workshop **und** Editor) |
| P Saisons ohne FOMO | **fehlt** | **fehlt** | **fehlt** |
| Q Erfolge mit Fortschrittsanzeige | schwach (■ Statistiken aktiv; Serien ohne sichtbare Leiste ▲R3) | **fehlt** | schwach |

### 3.2 Die Lücke in drei Sätzen

1. **Alle drei Vorbilder haben kein Können-Maß.** Es gibt nichts, was besser wird außer Geld und Bestand. Genau dort
   setzt Gruppe B an, und dort ist die Konkurrenz leer: **keines der 53 gemessenen Spiele** bewirbt eine
   Meisterschaftsleiste für Preiseinschätzung (■/□).
2. **Alle drei haben keine Zielarchitektur.** Das Zielsystem ist die Steam-Erfolgsliste – bei *Car For Sale
   Simulator* zu 89 % aus Zählserien ▲R3, bei *Car Dealer Simulator* (Nachbar, 2025) mit **Median 1,7 %** ■. Gruppe F
   und G fehlen komplett.
3. **Nur *Car Mechanic Simulator 2021* hat einen Unterbau für Langlebigkeit** (Sammlung, Mods, Editor, Endlosmodus ■/□).
   Es ist damit das stärkste Vorbild für den Teil nach Stunde 30 – und ausgerechnet das Spiel, das unserem Thema am
   nächsten liegt, ohne unsere Händlerschleife zu sein.

---

## 4. Widersprüche und unsichere Zahlen

### 4.1 Widersprüche, ausdrücklich benannt

| Nr | Widerspruch | Beteiligte Befunde | Bewertung |
|---|---|---|---|
| **W1** | „Weniger Erfolge = erreichbarer" gegen „Anzahl ist nicht das Problem" | ▲R3 §4.2 (drei Nachfolger senkten die Anzahl und hoben den Median) gegen meine Messung: PowerWash 100 Erfolge/Median 31,8 %, Mini Motorways 170/8,2 %, Car Dealer Simulator 212/**1,7 %**, Software Inc. 15/0,4 % ▲ | **Beide Seiten haben recht, die Formulierung ist falsch.** Nicht die Anzahl entscheidet, sondern die **Platzierung der leichten Stufen**. Unsere Regel bleibt: Anzahl mittel (▲R3/R7), aber jeder Erfolg mit sichtbarer Leiste (M66) |
| **W2** | „Sammlung mit bekannten Leerstellen bindet besser als Zufall" gegen gemessenem Steilabfall einer Sammelleiter | ▲R8 F4 gegen ■ `ACH_CardCollector1…5` 83,9→1,7 % | **Unaufgelöst.** Die Erfolgsquote misst die **oberste Stufe**, nicht den Nutzen der Sammlung. Konservative Folgerung: Sammlungen ja, aber in **kleinen Sets**, nicht als eine Leiter mit sehr großen Schritten |
| **W3** | Regel „Leitern nur auf Kerntätigkeiten" erklärt nicht alle Fälle | ■ Dorfromantik Quest-Leiter 2,4× (Kerntätigkeit, flach) gegen ■ TCG-Sammelleiter 49× (ebenfalls Kerntätigkeit, steil) | **Regel muss verschärft werden:** Tätigkeit **und** Schrittweite. Platzhalter-Regel: jede Stufe darf höchstens das **Doppelte** der vorigen verlangen |
| **W4** | Kampagnenabschluss 4,1 % gegen 29,9 % | ■ CMS2021 gegen ■ Gas Station Simulator | Unterschiedliche Maßstäbe (alle Handaufträge gegen Aufbaukette). Keine Zahl ist falsch; als **Spannweite** verwenden |
| **W5** | Tages-/Wochenziele „stark angenommen" gegen „kein Bindungsbeleg" | ■ 47,6 % / 39,1 % Beteiligung gegen Bedeutung des Erfolgsnamens („submitscore" = einmal) | Teilnahme belegt, Wiederkehr **nicht**. Keine Planung auf Bindung stützen |
| **W6** | Prestige/Dynastie „beliebt in anderen Genres" gegen gemessener Beteiligung | □ CK3 bewirbt Dynastie als Hauptversprechen gegen ■ 3,2 % beim 7-Generationen-Ziel | Erfolgsquote ≠ Mechaniknutzung. **Warnsignal, kein Beweis** – und für uns reicht es, M39/M40 auf „niedrig" zu setzen |
| **W7** | Unser Vorbild hat Ranglisten und Statistiken bereits – und trotzdem kippt die Stimmung | ■ CFSS mit Ranglisten- und Statistik-Merkmal gegen ▲ Marker des Inhabers (7 von 10 „nervt" nach Minute 12) | **Keine Kausalaussage möglich.** Lehre: Das technische Vorhandensein eines Merkmals sagt nichts über seine Wirkung. Merkmale müssen im Spiel **sichtbar** sein, sonst zählen sie nicht |

### 4.2 Unsichere Zahlen als Spannweite, mit Begründung

| Größe | Spannweite | Begründung |
|---|---|---|
| Kampagnenabschluss in unserem Spiel | **15–25 %** | gemessene Genre-Spanne 4–30 % (■, 1.3); nach unten korrigiert, weil unsere Hauptquest nach ▲R4 fünf bis sieben Abschnitte hat |
| Erwartete Quote der **obersten** Stufe jeder Leiter | **1–5 %** | sechs gemessene Leitern enden bei 0,1 / 1,7 / 4,8 / 7,3 / 12,2 / 55,8 % – die vier langen Leitern enden alle unter 5 % (■) |
| Einmalige Teilnahme an einem freiwilligen Tages-/Wochenziel | **35–50 %** | ein gemessenes Spiel, zwei Werte (47,6 / 39,1 %) ■; Übertragbarkeit auf ein Aufbauspiel **ungeprüft** |
| Anteil Spieler, die eine Sammlung vollenden | **2–15 %** | ■ `ALL_TOWN_SLIMES` 6,0 %, `MasterOfTheFiveWays` 18,1 %, `CardCollector5` 1,7 %, `COLLECTOR` (Slay the Spire) 64,0 % – **extrem streuend**, abhängig davon, wie viel die Sammlung verlangt |
| Aufwand der Gruppen A–Q zusammen | **grob 6–11 Personenmonate** | Summe der S/M/L-Schätzungen für die Top 25, mit 30 % Aufschlag für Tests und Oberfläche. **Reine Schätzung**, nicht aus Vergleichsprojekten abgeleitet |

---

## 5. Priorisierte Empfehlung: Top 25 mit Reihenfolge

**Reihenfolgelogik:** Was im **Regelkern ohne Grafik** testbar ist (KONZEPT.md §11, Meilenstein M1), kommt zuerst –
es ist billig, früh messbar und trägt den Sog allein. Dann die sichtbare Schicht (M2), dann die Tiefe (M3), dann
Langlebigkeit (M4/nach Release).

| Rang | Nr | Mechanik | Warum gerade diese | Meilenstein | Aufw. | Abhängig von |
|---|---|---|---|---|---|---|
| 1 | M07 | Trefferquote der Schätzung als Leiste | Das einzige Unterscheidungsmerkmal, das **kein** gemessenes Spiel hat; macht „Können statt Zeit" messbar | M1 | S–M | Preisformel ▲R1 |
| 2 | M10 | Sofortige Abweichungsanzeige | Ohne Rückmeldung gibt es kein Besserwerden; Voraussetzung für Rang 1 | M1 | S | – |
| 3 | M28 | Drei gleichzeitige Ziele, eines fast fertig | Trägt die Sitzung; ▲R8 nennt es als Hauptpfeiler. Ohne das bleibt der Rest Zierde | M1 | M | M31 |
| 4 | M31 | Endlicher, handgeschriebener Zielkatalog | Verhindert das Hamsterrad, das ein Generator erzeugt (Leitplanke „kein sinnloses Wiederholen") | M1 | M | – |
| 5 | M66 | Fortschrittsanzeige an jedem mehrstufigen Erfolg | Billigste Maßnahme mit der größten Wirkung gegen das Grind-Gefühl der Vorbilder | M1 | S | – |
| 6 | M20 | Persönliche Bestleistungen | Selbstvergleich statt Sozialvergleich; vier Zeilen Code, dauerhafte Wirkung | M1 | S | M24 |
| 7 | M06 | Fertigkeit wächst durch Nutzung | Passt zur Konzeptentscheidung „keine Stufenpunkte" (§6.6); im Kern testbar | M1 | M | M08 |
| 8 | M08 | Arbeitshistorie als Lebenslauf | Datenfundament für M06, M09, M24, M25, M27 – früh bauen, sonst teuer nachrüsten | M1 | M | – |
| 9 | M32 | Tagesziel aus dem Bestand (Spieltag) | ■ höchste gemessene Beteiligung aller freiwilligen Ziele; ohne Echtzeitfenster | M1 | S | M31 |
| 10 | M34 | Auftragsbuch mit Ablehnbarkeit | Macht Ziele freiwillig statt zur Pflicht; Voraussetzung für Autonomie | M1 | S | M31 |
| 11 | M14 | Enzyklopädie, die sich durch Arbeit füllt | Sammeln, das **nützt** – der sauberste Ersatz für Zufallsreize im ganzen Katalog | M1–M2 | M | M08 |
| 12 | M24 | Statistikseite mit Verlauf | Macht alles Vorherige sichtbar; ■ unser Vorbild hat die Technik, nutzt sie aber nicht | M2 | S–M | M08 |
| 13 | M01 | Händlerrang mit Beförderungsstufen | Gibt dem Fortschritt einen Namen; Stufen öffnen **Zugang**, nicht Stärke | M2 | M | M05 |
| 14 | M02 | Zertifikate als Zugangsschlüssel | Prüfung statt Zähler – die direkte Antwort auf 89 % Zählserien im Vorbild | M2 | M | M07 |
| 15 | M37 | Komfort-Freischaltungen | Starke Belohnung ohne Spielstärke; Leitplanke „kein Pay-to-win" bleibt unberührt | M2 | S | – |
| 16 | M12 | Album mit bekannten Leerstellen | Sammeltrieb ohne Zufall; **kleine Sets** wegen W2/W3 | M2 | M | M14 |
| 17 | M16 | Fundliste mit Hinweisen statt Würfeln | Ersetzt die Zufallsjagd der Vorbilder durch Lernbarkeit; nutzt die Fahrzeughistorie (§6.1) | M2–M3 | M | M14, Historie |
| 18 | M25 | Hall of Fame der eigenen Geschäfte | Erinnerung bindet stärker als Zahlen; sehr billig auf Basis von M08 | M2 | S | M08 |
| 19 | M13 | Museum / Schauraum | Echte Abwägung Geld gegen Sammlung; nutzt die Hof-Ansicht (Variante A) | M3 | M | M12 |
| 20 | M15 | Kundenkartei | Verbindet Privatleben und Geschäft (Wunsch des Inhabers); Grundlage der Personenketten ▲R4 | M3 | M | – |
| 21 | M30 | Quartalsziele ohne Neuanfang | Struktur für die lange Strecke, ohne den Two-Point-Fehler „jedes Kapitel von null" ▲R4 | M3 | M | M31 |
| 22 | M43 | Szenarien mit festem Startwert | Wiederspielbarkeit ohne neue Inhalte; nutzt den deterministischen Kern (§11) | M3 | M | Seed-Kern |
| 23 | M46 | Härtegrade als Regeln | Breite Zielgruppe ohne Zahlenschrauben; ▲R4 zeigt, dass Zeitdruck einen Teil der Spieler vertreibt | M3 | M | M43 |
| 24 | M56 + M58 | Endlosmodus mit selbstgesetzten Zielen | Die Antwort auf „was nach 30 Stunden?" – und die billigste davon | M4 | M | M31, M43 |
| 25 | M60 | Daten als offene Dateien | ■ CMS2021 hat Workshop und Editor, unsere beiden Hauptvorbilder haben beides nicht; §11 plant es ohnehin | M4 | M | Datenformat |

**Knapp nicht in den Top 25, aber empfohlen, sobald Luft ist:** M05 (Ruf-Matrix, eigentlich Pflicht, liegt aber im
Wirtschaftsteil), M23 (Serie, die nichts wegnimmt), M33 (Wochenlage), M47/M49 (Rangliste nur dort, mit Perzentil),
M55 (eigenes Logo), M63 (Saison als bleibender Block), M65 (getrennte Erfolgs-Sets je Erweiterung), M41 (Zweigbetrieb).

### 5.1 Was wir ausdrücklich NICHT bauen

| Nicht bauen | Grund |
|---|---|
| **M39 Prestige mit Übertrag** | entwertet den ersten Durchgang, Nähe zum Leerlauf-Genre; ■ 0,9/0,3/0,1 % beim Genre-Nachbarn |
| **M40 Dynastie / Generationswechsel** | ■ 3,2 % Beteiligung bei dem Spiel, das es als Hauptversprechen bewirbt; hoher Aufwand (L), hohes Risiko |
| **Zufällige Scheunenfunde** | Glücksspielmechanik im Gewand des Sammelns – Leitplanke. Ersatz: M16 mit Hinweisen |
| **Globale Rangliste im Kampagnenfluss** | ▲R8 V4; Sozialvergleich demotiviert die Mehrheit. Nur M47 in der Wochenlage |
| **Globale Vollständigkeitsprozentzahl** | ▲R3 §4.5: kippt das Spielgefühl ins Pflichtgefühl |
| **Saison mit Echtzeitfenster / Kampfpass** | FOMO-Mechanik; □ *Deep Rock Galactic* bewirbt ausdrücklich das Gegenteil, *Forza Horizon 5* zeigt die unerwünschte Form |
| **Verwalter, der ohne Aufsicht Gewinn macht** | Leitplanke „keine unendliche passive Geldquelle"; bei M41 nur kostendeckend |

---

## 6. Folgerungen für das Spiel (konkrete Gestaltungsvorschläge)

Alles *Vorschlag (Claude)*, alle Zahlen **Platzhalter**.

### 6.1 Eine Übersichtsseite „Werdegang" statt fünf Menüs

Eine Seite, vier Spalten, über eine Taste erreichbar:

| Spalte | Inhalt | Mechaniken |
|---|---|---|
| **Können** | Trefferquote (letzte 20 Bewertungen), Verhandlungsergebnis gegen Marktwert, Fertigkeiten je Klasse | M06, M07, M09, M11 |
| **Ziele** | drei Ziele: nächstfertig, mittel, langfristig + Tagesziel | M28, M30, M32 |
| **Sammlung** | Album, Enzyklopädie, Fundliste, Museum – jeweils „x von y" | M12, M14, M16, M13 |
| **Geschichte** | Bestmarken, Hall of Fame, Chronik, Rang und Zertifikate | M20, M25, M26, M01, M02 |

### 6.2 Händlerrang: konkrete Ausgestaltung

Sieben Stufen (Platzhalter): *Hinterhof · Kleinhändler · Fachhändler · Vertragspartner · Spezialist · Haus mit Namen ·
Institution*. Aufstieg braucht **drei verschiedene Nachweise** gleichzeitig (nie nur eine Zahl), Beispiel Stufe 3:

- 25 Verkäufe mit Reklamationsquote unter 10 % (Ergebnis, nicht Menge),
- Trefferquote im Mittel unter 10 % Abweichung über 20 Bewertungen (**Können**),
- ein Zertifikat aus M02.

Jede Stufe öffnet **Zugang**: Händlerauktion, Importe, Flottenkunden, Leasing, Oldtimer-Kreis. **Keine Stufe erhöht
Gewinne oder Preise.**

### 6.3 Meisterschaft aus der Arbeitshistorie (Platzhalter-Formel)

```
Fertigkeit(Klasse) = f( Zahl bewerteter Fahrzeuge der Klasse,
                        mittlere Schätzabweichung der letzten 20,
                        Anteil später bestätigter Mängeldiagnosen )
```
Deckel: höchstens **5 Vorgänge je Spieltag** zählen in eine Fertigkeit (gegen Nutzungs-Grind). **Kein Verfall**
(▲R8 V1/V6). Angezeigt wird die **Kurve**, nicht die Zahl.

### 6.4 Das Album: sechs Sammelachsen, kleine Sets

Je Achse 6–12 Felder, alle Felder von Anfang an sichtbar und benannt (Regel aus W2/W3):
1. Karosserieformen je erfundener Marke · 2. ein Fahrzeug je Baujahrzehnt · 3. Antriebsarten ·
4. Besonderheiten (Erstbesitz, lückenlose Historie, Werksfarbe) · 5. Berufsfahrzeuge · 6. Fundliste (M16).
**Keine** Gesamtprozentzahl über alle Achsen. Abschluss gibt Dekoration, Schauraumplatz und einen Chronikeintrag.

### 6.5 Zielstapel: die Anzeigeregel

Immer genau drei Ziele sichtbar, eines **über 50 %** fertig. Beschriftung nach der in ▲R8 genannten Regel: unter 50 %
„3 von 8 geschafft", über 50 % „noch 2 bis …". Nach einem Rückschlag rückt bevorzugt ein **nahes** Ziel nach.
Ziele kommen aus dem endlichen Katalog (M31) – die Auswahl darf auswählen, nie erzeugen.

### 6.6 Wochenlage mit festem Startwert

Jede Spielwoche eine Lage mit gleicher Nummer für alle (deterministischer Kern, §11): gleicher Hof, gleiche Angebote,
gleiche Kunden. Bewertung über **drei** Kennzahlen (Gewinn, Kundenzufriedenheit, Ehrlichkeit), nicht über eine.
Rangliste freiwillig, als **Perzentil** (M49), nachrechenbar aus dem Replay. Belohnung nur Kosmetik und Chronikeintrag.

### 6.7 Prestige-Ersatz: der Zweigbetrieb

Statt Neustart ein **zweiter Hof** mit eigener Lage, eigenen Regeln (z. B. Küste: Cabrios, Salzschäden) und eigenem
Zielstapel. Der erste Hof läuft unter einem Verwalter weiter, **kostendeckend, nicht gewinnbringend**. Album, Rang,
Enzyklopädie und Chronik gelten für beide Höfe gemeinsam – der Fortschritt wird nicht zurückgesetzt.

### 6.8 Endgame: vier Antworten auf „was nach 30 Stunden?"

1. **Offene Ziele** mit mitzählender Prüfung (M58): „nur ehrlich", „nur Transporter", „nie über 5.000 € einkaufen".
2. **Szenarien** mit festem Startwert, jedes mit einer neuen Regel (M43, M46).
3. **Sammlung** vollenden – aber in kleinen Sets, mit sichtbaren Lücken (M12, M16).
4. **Neue Rolle** als Fernziel (M59, Aufwand L, erst nach Release prüfen).

### 6.9 Messbare Zielwerte (damit „besser" nachprüfbar bleibt)

| Ziel | Messwert (Platzhalter) | Herkunft |
|---|---|---|
| Kein Erfolg im Keller | **kein** Erfolg unter 2 % Freischaltquote | ■ Gegenbild: Car Dealer Simulator Median 1,7 % |
| Einstieg erreicht fast alle | häufigster Erfolg ≥ 80 % | ▲R7; ■ Gas Station Simulator 93,9 % |
| Kampagne abgeschlossen | 15–25 % | ■ Spanne 4–30 % (1.3) |
| Anteil reiner Mengenschwellen | **0 %** | ▲R8 N.3 (Vorbild: 84–89 %) |
| Leiterstufen | jede Stufe höchstens **doppelt** so viel wie die vorige | W3 |
| Album: erste Seite | ≥ 80 % der Spieler schließen mindestens ein Set ab | eigene Setzung, aus Spanne 2–15 % für **vollständige** Sammlungen abgeleitet |
| Tages-/Wochenziel | ≥ 35 % nehmen mindestens einmal teil | ■ 39,1–47,6 % (1.4) |
| Stimmung | in Prototypsitzungen kein Kippen wie bei Minute 12 des Vorbilds; Markerverfahren des Inhabers ab M2 | ▲ Aufnahme des Inhabers |

---

## 7. Quellentabelle

**Stufen:** A = Primärdaten/amtlich/Studie · B = Fachpresse/Entwicklerbericht · C = Blog/unklar · ungeprüft = in
diesem Lauf nicht belegt. **Alle Abrufe 2026-11-27.**

| Nr | Titel / URL | Datum | Stufe | Belegt |
|---|---|---|---|---|
| Q1 | Steam Web API, Erfolgsquoten · `https://api.steampowered.com/ISteamUserStats/GetGlobalAchievementPercentagesForApp/v2/?gameid=<id>` | 2026-11-27 | **A** | Alle ■-Quoten: 22 Spiele vollständig, u. a. Dorfromantik-, TCG-, Wartales-, PowerWash-, Prestige-Leitern; Kampagnenquoten; Tages-/Wochenbeteiligung |
| Q2 | Steam Store API, Spieldaten · `https://store.steampowered.com/api/appdetails?appids=<id>&l=english&cc=de` | 2026-11-27 | **A** | 53 Spiele: Name, Erscheinungsdatum, Erfolgsanzahl, Kategorie-Merkmale (Ranglisten, Statistiken, Workshop, Editor, Käufe im Spiel), Entwicklertexte (alle □-Zitate) |
| Q3 | Steam Store API, Namensauflösung · `https://store.steampowered.com/api/storesearch/?term=<text>&l=english&cc=de` | 2026-11-27 | **A** | Zuordnung von 40 Spielnamen zu App-Nummern (u. a. Car Dealer Simulator 2404880, Gas Station Simulator 1149620) |
| Q4 | Steam Store, Rezensions-Endpunkt · `https://store.steampowered.com/appreviews/<id>?json=1` | 2026-11-27 | – | **Fehlgeschlagen:** leere Antwort, zweimal. Keine Rezensionszahlen in dieser Datei |
| Q5 | Deep Rock Galactic · `https://store.steampowered.com/app/548430/` | 2026-11-27 | A (Wortlaut) | „six full seasons … all free. No time-limited battlepasses, no FOMO shop rotations, no gated content"; „work your way up the ranks"; „thousands of cosmetics" |
| Q6 | Car Mechanic Simulator 2021 · `https://store.steampowered.com/app/1190000/` | 2026-11-27 | A (Wortlaut) | Merkmalsliste: „Car Auctions / Barn finds / Junkyard hunts / Handcrafted story missions / Skills and garage upgrade system / Endless gameplay / Race track with time trial" |
| Q7 | Stardew Valley · `https://store.steampowered.com/app/413150/` | 2026-11-27 | A (Wortlaut) | „Donate artifacts and minerals to the local museum"; „level up in 5 different areas"; „catching every fish and becoming a local legend"; „seasonal festivals" |
| Q8 | Mini Motorways · `https://store.steampowered.com/app/1127500/` | 2026-11-27 | A (Wortlaut) | „Unlock new maps and achievements as you achieve mastery"; „Export GIFs … to share"; „Compete against other players in Daily and Weekly Challenges" |
| Q9 | Slay the Spire · `https://store.steampowered.com/app/646570/` | 2026-11-27 | A (Wortlaut) | „Daily Climbs allow you to compare yourself with every other player in the world"; „Custom mode" |
| Q10 | Dorfromantik · `https://store.steampowered.com/app/1455840/` | 2026-11-27 | A (Wortlaut) | „To beat the highscore, you need to carefully plan and strategically place your tiles" |
| Q11 | Mini Metro · `https://store.steampowered.com/app/287980/` | 2026-11-27 | A (Wortlaut) | „Normal mode for quick scored games, Endless for stress-free sandbox play, and Extreme for the ultimate challenge … Creative mode" |
| Q12 | Frostpunk · `https://store.steampowered.com/app/323190/` | 2026-11-27 | A (Wortlaut) | „the new Endless Mode that increases the replayability of the game"; Szenario nachgeliefert |
| Q13 | PowerWash Simulator · `https://store.steampowered.com/app/1290000/` | 2026-11-27 | A (Wortlaut) | „beat your best scores in Challenge Mode … Time Challenge … Water Challenge" |
| Q14 | Transport Fever 2 · `https://store.steampowered.com/app/1066780/` | 2026-11-27 | A (Wortlaut) | „Free play …, while campaign mode …"; „3 exclusive scenarios … to challenge your skills"; „in-game map editor" |
| Q15 | Factorio · `https://store.steampowered.com/app/427520/` | 2026-11-27 | A (Wortlaut) | „challenges in the form of Scenarios"; „in-game Map Editor … add your own custom script" |
| Q16 | Euro Truck Simulator 2 · `https://store.steampowered.com/app/227300/` | 2026-11-27 | A (Wortlaut) | „Try to get your own screenshot on this list!"; „custom avatar and license plate"; „World of Trucks is an optional service, registration … isn't required" |
| Q17 | Crusader Kings III · `https://store.steampowered.com/app/1158310/` | 2026-11-27 | A (Wortlaut) | „lead your dynasty to greatness … spans generations"; „prestige"; „claim lands, titles and vassals" |
| Q18 | Forza Horizon 5 · `https://store.steampowered.com/app/1551360/` | 2026-11-27 | A (Wortlaut) | „dynamic seasons change the world every week. Keep coming back for new events, challenges, collectibles, and rewards" (FOMO-Gegenbeispiel) |
| Q19 | Car Dealer Simulator · `https://store.steampowered.com/app/2404880/` | 2026-11-27 | A (Wortlaut + ■) | „buy low, fix up, and sell high. Over time, as you master your initial challenges…"; 212 Erfolge, Median 1,7 % |
| Q20 | TCG Card Shop Simulator · `https://store.steampowered.com/app/3070070/` | 2026-11-27 | A (Wortlaut + ■) | „Open the booster packs yourself and collect the cards"; „Organize shelves"; Sammelleiter 83,9→1,7 % |
| Q21 | Planet Zoo · `https://store.steampowered.com/app/703080/` | 2026-11-27 | A (Wortlaut) | „globe-trotting campaign or … the freedom of Sandbox mode" |
| Q22 | PlateUp! · `https://store.steampowered.com/app/1599600/` | 2026-11-27 | A (Wortlaut) | „additional content and challenges unlocked through progression" |
| Q23 | Hot Wheels Unleashed · `https://store.steampowered.com/app/1271700/` | 2026-11-27 | A (Wortlaut) | „Collect the best vehicles …"; „the most exciting track editor ever" |
| Q24 | Elite Dangerous · `https://store.steampowered.com/app/359320/` | 2026-11-27 | A (Wortlaut + ■) | „develop your skills and knowledge, and earn the right to stand tall among the ranks"; 0 Steam-Erfolge, Käufe im Spiel |
| Q25 | Big Ambitions · `https://store.steampowered.com/app/1331550/` | 2026-11-27 | A (Wortlaut) | „risk it all at the casinos"; „ensure you get enough sleep and stay healthy and happy" (Privatleben vorhanden, Glücksspiel ebenfalls) |
| Q26 | R3 – Erfolge gut gestalten · `/home/user/MMO/Autohaus/docs/recherche/R3-Erfolge-Design.md` | 2026-11-27 | ▲ (A/B/C dort) | Zählserien-Analyse CFSS, 33-Spiele-Messung, Nachfolger-Vergleich, Steamworks-Regeln, DLC-Hypothese |
| Q27 | R7 – Benchmark der Erfolgsquoten · `…/R7-Erfolgsquoten-Benchmark.md` | 2026-11-27 | ▲ (A) | Vollständige CFSS-Erfolgsliste, Serien, Abbruchstellen, Kalibrierungsempfehlung |
| Q28 | R8 – Psychologie des Erfolgssogs · `…/R8-Psychologie-Erfolgssog.md` | 2026-11-27 | ▲ (A/B) | Zielebenen, Zielgradient, Small-Area-Regel, Faktor 2–3 bei Rückschlägen, Überjustifizierung, Verbote V1–V8 |
| Q29 | R4 – Quests, Story, Privatleben · `…/R4-Quests-Story-Privatleben.md` | 2026-11-27 | ▲ (B/C) | Fünf Kampagnen-Bauarten, Szenarienketten-Kritik, Nebenquest-Arten, Personenkette, Historien-Fall |
| Q30 | R1 – Gebrauchtwagenpreise · `…/R1-Gebrauchtwagenpreise.md` | 2026-11-27 | ▲ (A/B) | Saisonalität, Standzeit und Preiselastizität als Grundlage für M07, M64 |
| Q31 | R2 – Händlerpraxis und Recht · `…/R2-Haendlerpraxis-und-Recht.md` | 2026-11-27 | ▲ (A/B) | Zertifikate, Gewährleistung, Kennzahlen als Inhalt für M02, M05, M24 |
| Q32 | KONZEPT.md · `/home/user/MMO/Autohaus/docs/KONZEPT.md` | 2026-11-27 | – (eigenes Dokument) | §5 Kernschleife, §6.1 Historie, §6.6 Mitarbeiter/Ausbau, §6.8 Wochenherausforderung, §7 Fortschritt, §11 Determinismus |
| Q33 | Eigenes Fachwissen des Modells (Stand Mai 2026) | – | **ungeprüft** | Alle mit ○ markierten Zeilen: M03, M04, M08 (Vorbildlosigkeit), M11, M17, M22-Vergleiche, M25, M26, M27, M41, M42, M45, M48, M49, M51, M58, M59 u. a. |

---

## 8. Lücken, Ungeprüftes und was als Nächstes zu tun ist

### 8.1 Ausdrücklich fehlend

1. **Null Websuchen** (Abschnitt 0.1). Damit fehlt diese Datei vollständig: Fachpresse zu Fortschrittssystemen,
   Entwickler-Rückblicke (GDC, Blogs), Spielerdiskussionen zu Rangsystemen, akademische Arbeiten zu Sammelmotivation
   im Spiel. **Die Methodikvorgabe ist nicht erfüllt; die Datei ist damit schwächer belegt als R1–R8.**
2. **Keine Rezensionszahlen** (Q4 fehlgeschlagen). Aussagen „kommerziell erfolgreich" sind deshalb nicht belegt.
3. **Keine Erfolgs-Klartextnamen.** Die offene Schnittstelle liefert nur technische Bezeichner. Bei kryptischen Namen
   (`TROPHY_32`, `AchBronzeSkellyTrophy`) ist die **Zuordnung zu einer Mechanik eine Vermutung**, nicht gemessen.
   Besonders unsicher: die PowerWash-`TROPHY_41/42/43`-Kette (ich lese die Nummerierung als Fortschrittskette; belegt
   ist nur, dass die Bezeichner so aufeinander folgen).
4. **Deep Rock Galactic, Monster Hunter, Forza:** Die Rang- und Beförderungssysteme sind über die offene
   Schnittstelle **nicht** auffindbar (keine passenden Bezeichner). Belegt ist nur der Werbetext.
5. **Keine Beteiligungsdaten für Sammlungen ohne Erfolg.** Wer ein Album füllt, ohne dass ein Erfolg daran hängt,
   ist unsichtbar. Alle Sammelzahlen in dieser Datei sind deshalb **Untergrenzen**.
6. **Übertragbarkeit ungeprüft.** Tages- und Wochenbeteiligung stammt aus **einem** Spiel (Mini Motorways), und das
   ist ein Puzzlespiel, kein Aufbauspiel.
7. **Aufwandsschätzungen S/M/L** sind nicht aus Vergleichsprojekten abgeleitet, sondern geschätzt (0.3).
8. **Prestige/Dynastie-Bewertung** beruht auf Erfolgsquoten, die die Mechaniknutzung nur mittelbar messen (W6).

### 8.2 Nächste Schritte (Vorschlag)

1. **Diese Datei nachbelegen**, sobald Websuchen wieder möglich sind: zwölf Suchen zu Rangsystemen, Sammelmotivation,
   Prestige-Kritik, Saison-Modellen ohne FOMO, Mod-Nutzung in Simulationen.
2. **Zielkatalog als eigene Datei** entwerfen (120–200 Ziele, endlich, handgeschrieben) – das ist Rang 4 der Top 25
   und blockiert vier weitere Ränge.
3. **ADR anlegen:** „Sog über Können, Ziele und Sammlung – kein Zufall, kein Druck", mit R8 und dieser Datei als
   Begründung, und mit der Liste aus 5.1 als ausdrücklichem Ausschluss.
4. **M07 und M10 in Meilenstein M1 aufnehmen** (KONZEPT.md §15): Schätzung eingeben, Abweichung messen, Verlauf
   führen – ohne Grafik testbar, mit Replay-Test prüfbar.
5. **Leiterregel in den Regelkern als Prüfung einbauen:** kein mehrstufiges Ziel, dessen Stufe mehr als das Doppelte
   der vorigen verlangt (W3), automatisch testbar gegen die Zieldatei.
6. **Markerverfahren des Inhabers** ab M2 auf jede Prototypsitzung anwenden und die Zielwerte aus 6.9 messen.
