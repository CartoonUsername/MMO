# K7 – Funktionskatalog

**Stand:** 2026-11-28 · **Regelversion:** `autohaus_regeln_v1` · **Daten:** `daten/funktionen.json` · **Prüfung:** `tools/validate_funktionen.py`, `tools/test_validate_funktionen.py`

**Status:** *Vorschlag (Claude, autorisiert nach `CLAUDE.md`).* Bestätigt vom Projektinhaber sind nur die Vorgaben V1 bis V9 in `docs/INHABER-VORGABEN.md`. Dieses Kapitel **entscheidet nichts neu**. Es sammelt, was die Kapitel 00 bis 06 und K1 bis K10 beschreiben, und macht daraus eine Liste von Funktionen, die man bauen, prüfen und abhaken kann. Wo die Kapitel einander widersprechen, ist das markiert und mit einem Vorschlag versehen, nicht still aufgelöst. Die offenen Fragen F1 bis F17 bleiben beim Inhaber; überall gilt ihr Standardvorschlag aus `docs/ENTSCHEIDUNGEN-OFFEN.md`. **Alle Zahlen in den Abnahmekriterien sind Platzhalter** aus den genannten Kapiteln und werden nach den ersten Spieltests korrigiert.

---

## 0. Kurzfassung

1. **188 Funktionen** in 15 Bereichen, jede mit ID, Kapitelherkunft, Meilenstein, Priorität, Abhängigkeiten und Abnahmekriterium. **129 sind Muss, 47 Soll, 12 Kann.** Jede Muss-Funktion hat ein prüfbares Abnahmekriterium mit Zahl oder Prüfwerkzeug; das Prüfskript verlangt das.
2. **Verteilung:** M1 Regelkern 43, M2 spielbarer Kern 27, M3 Tiefe 64, M4 Vertical Slice und Steam-Seite 24, M5 Demo 15, M6 Release 9, nach 1.0 nur 6 Kann-Funktionen. M3 ist der dickste Brocken; das deckt sich mit 06 (13 Personenwochen, die meisten aller Meilensteine).
3. **Gebaut ist fast nichts davon.** 125 Funktionen sind nur spezifiziert, 57 haben eine Python-Referenz (Preis-, Verhandlungs- und Prüfsimulation, Datenprüfer), 6 einen Ansatz in der Graubox (Hof, Loft-Karosserie, Lader, Kalkulation). Keine Funktion ist im Sinne ihres Abnahmekriteriums fertig.
4. **Kritischer Pfad zum ersten spielbaren Kern: 16 Glieder**, von „Godot 4.7.2“ über Kalender, Standkosten, Kostenmodell, Golden-Vektoren, Auszeichnen, Abrechnung, Handelskette, Texte über Schlüssel, Börse, Besichtigung und den geführten Einstieg bis zum Spieltest T2. Parallel und genauso lang läuft der Strang über das Verkaufsgespräch und die Inzahlungnahme. **Die V8-Kalibrierung ist der einzige Startpunkt ohne Vorgänger, der den Pfad blockiert** – sie kann heute beginnen und muss vor den Golden-Vektoren fertig sein.
5. **28 Widersprüche** zwischen Kapiteln sind markiert, darunter die vier geforderten: Margen gegen V8 (W1), erstes Kapitel K4 gegen K3 (W3), Kasse Weltbibel gegen K1 (W4), Erfolgsanzahl gegen die Steam-Grenze von 100 (W5). Zwei neue hat erst dieser Katalog sichtbar gemacht: 03 verlangt für den ersten Spieltag einen Ausbauschritt und eine Privatentscheidung, 06 nimmt Ausbau und Privatleben aus dem spielbaren Kern (W14, W15).
6. **28 Funktionen der Vorbilder** (R6) sind bewertet: 14-mal „besser“, 5-mal „haben wir“, 9-mal „bewusst nicht“.
7. **33 Entscheidungen** des Inhabers, gruppiert nach dem Meilenstein, den sie blockieren. Zehn davon blockieren M1; die wichtigste bleibt F2 (Perspektive).

---

## 1. Was dieses Kapitel ist – und wie man es liest

**Zweck.** Bis hier beschreiben 19 Kapitel und 12 Recherchen, was das Spiel sein soll. Für den Bau braucht es eine andere Form: eine Liste, in der jede Zeile eine Arbeit ist, die man anfangen und abschließen kann. Diese Liste ist der Funktionskatalog. Er ersetzt kein Kapitel; jede Zeile verweist auf das Kapitel, in dem die Funktion begründet ist.

**Die Felder einer Funktion** (`daten/funktionen.json` → `funktionen`):

| Feld | Bedeutung |
|---|---|
| `id` | Kanon-Muster mit Vorsilbe `fn_`; in den Tabellen ohne Vorsilbe |
| `name_de`, `name_en` | Arbeitsname; Englisch, damit `validate_daten.py` keine Sprachlücke meldet |
| `kapitel` | Herkunft, erstes Kapitel zuerst. Erlaubt sind die Kennungen der Dateien in `docs/kapitel/` (etwa `K1`, `03`, `04a`) und die Grunddokumente `VORGABEN`, `KONZEPT`, `ENTSCHEIDUNGEN`, `SYNTHESE` |
| `katalogbereich` | einer der 15 Bereiche aus Abschnitt 3 |
| `meilenstein` | M1 bis M6 aus `daten/meilensteine.json` (06), dazu `nach_1_0` nur für Kann-Funktionen |
| `prioritaet` | **Muss**: ohne sie ist der Meilenstein nicht abgenommen. **Soll**: gehört in den Meilenstein, darf aber bei Zeitnot eine Stufe später kommen. **Kann**: nur, wenn Zeit bleibt oder die Daten es verlangen |
| `abhaengigkeiten` | Funktionen, die vorher fertig sein müssen; nie aus einem späteren Meilenstein |
| `abnahmekriterium` | messbar: Zahl, Test oder Prüfwerkzeug. Weiche Wörter allein gelten nicht |
| `stand` | `nur_spezifiziert`, `python_referenz` (Simulation oder Prüfer vorhanden) oder `graubox_vorhanden` (Ansatz im Godot-Grundgerüst) |
| `arbeitspaket` | das Arbeitspaket aus `meilensteine.json`, in das die Funktion fällt |

**Was „Muss“ hier nicht heißt.** Muss heißt nicht „vom Inhaber bestätigt“. Bestätigt sind nur V1 bis V9. Muss heißt: Nach den Kapiteln und der Abnahme des Meilensteins in 06 fehlt ohne diese Funktion etwas, das der Meilenstein verspricht. Wer eine Muss-Funktion streichen will, streicht damit ein Abnahmekriterium aus 06 – das ist dann eine Entscheidung, keine Kürzung.

**Regeln, die der Katalog durchhält** (aus `CLAUDE.md`, den Leitplanken und R5):
- Keine Funktion verkauft Spielstärke, Zeit oder Zufall gegen Geld. Kein Pay-to-win, keine Zufallskisten, keine Echtgeld-Lotterie, keine Wartezeit gegen Geld (K8 Abschnitt 13, 16 Muster technisch und sprachlich ausgeschlossen).
- Keine unendliche passive Geldquelle: Zweigbetriebe und Hofleitung tragen sich höchstens selbst (`zweigbetrieb`, `endgame_betrieb`), Sammlung bringt keinen Ertrag (`album`).
- Kein Grind: Meisterschaft steigt mit gemessener Güte, nicht mit Wiederholung (`meisterschaft`, Abnahme: 500 schlechte Verhandlungen lassen die Stufe bei 1).
- Deterministisch mit Seed: jede Wirtschafts- und Gesprächsfunktion hat einen Spiegeltest Python gegen Godot.
- Kostenpflichtiges ist gekennzeichnet: die Steam-App-Gebühr (`steamworks`), Steuerberatung und eine Geschäftsadresse (Entscheidungen zu M4) sind **[KOSTENPFLICHTIG]**; alles andere im Katalog kommt ohne zusätzliche bezahlte Dienste aus.

---

## 2. Übersicht

### 2.1 Nach Meilenstein

| M | Ziel (aus 06) | Muss | Soll | Kann | Tragende Funktionen | Abnahme in einem Satz |
|---|---|---:|---:|---:|---|---|
| **M1** | Deterministischer Regelkern ohne Grafik, Python und Godot rechnen gleich | 40 | 3 | 0 | `v8_kalibrierung`, `golden_wirtschaft`, `handel_kern`, `verhandlung_kern`, `inzahlungnahme`, `grauzone_kern`, `replays`, `bots`, `textmodus` | Golden-Vektoren auf den Cent, drei Replays mit gleicher Prüfsumme, ehrlicher Bot in den V8-Bändern, Betrugs-Bot mindestens 5 % schlechter |
| **M2** | Erster spielbarer Kern: ein Spieltag mit Einleitung, Speichern, Laden | 21 | 6 | 0 | `hof_ansicht`, `boerse_ui`, `besichtigung_ui`, `verhandlung_ui`, `auszeichnen_ui`, `abendabschluss_ui`, `onboarding`, `spielstand`, `kern_spielbar` | 4 von 5 Fremden schließen Tag 1 ohne Hilfe ab, Inzahlungnahme vor Minute 12, höchstens 2 nervt-Marker in 30 Minuten |
| **M3** | Tiefe für die ersten zehn Stunden | 41 | 22 | 1 | `pruefstufen`, `betrugsmuster`, `werkstatt_planung`, `mitarbeiter`, `delegation`, `ausbau`, `erfolgsbuch`, `meisterschaft`, `quests_akt_1_3`, `wohnen`, `erholung`, `migration` | 7 von 10 Testern erreichen in 2 Stunden alle vier Punkte aus R5 §3.2; Lasttest 200 Fahrzeuge unter 50 ms |
| **M4** | Vertical Slice, Store-Seite, Wunschlisten-Test | 16 | 7 | 1 | `optik_slice`, `fahrzeug_hybrid`, `ton`, `lokalisierung_en`, `steam_erfolge`, `steam_cloud`, `store_seite`, `leistung` | 1.500 Wunschlisten nach 6 Wochen, 60 Bilder je Sekunde auf GTX 1060 |
| **M5** | Demo, Next Fest, Kampagne vollständig | 7 | 5 | 3 | `demo`, `akte_4_6`, `wegwahl`, `enden_epilog`, `absturzmeldung`, `balance_runde` | Demo im Median 25 Minuten, unter 1 Absturz je 20 Stunden, 10.000 Wunschlisten vor dem Termin |
| **M6** | Version 1.0 als Einmalkauf | 4 | 4 | 1 | `quartalsziele`, `release_tor`, `release_review`, `launchwoche` | alle Tests grün, jeder Demo-Stand lädt, 80 % positive Rezensionen nach 30 Tagen |
| nach 1.0 | nur Ausblick | 0 | 0 | 6 | `workshop`, `mehrspieler`, `hof_zu_fuss`, `weitere_gattungen`, `lebensweg`, `szenario_editor` | erst nach eigener Entscheidung festzulegen |

### 2.2 Nach Bereich und Meilenstein

| Bereich | M1 | M2 | M3 | M4 | M5 | M6 | n. 1.0 | Summe |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Technik und Regelkern | 10 | 1 | 1 | · | · | · | 1 | 13 |
| Preise, Kosten, Steuern | 12 | · | 1 | · | · | · | · | 13 |
| Zeit und Tagesablauf | 1 | 1 | 4 | · | · | · | · | 6 |
| Einkauf und Inspektion | 3 | · | 10 | 1 | · | · | · | 14 |
| Werkstatt und Aufbereitung | 1 | · | 6 | · | · | · | · | 7 |
| Verkauf und Verhandlung | 8 | · | 4 | · | 1 | · | · | 13 |
| Personal und Ausbau | · | 1 | 7 | · | · | 2 | · | 10 |
| Erfolge, Sammlung, Meisterschaft | · | 2 | 13 | · | 3 | 3 | 1 | 22 |
| Kampagne und Quests | · | · | 7 | · | 4 | 1 | · | 12 |
| Privatleben | · | 1 | 6 | · | 1 | · | 1 | 9 |
| Oberfläche und Bedienung | · | 17 | 2 | 3 | · | · | 1 | 23 |
| Welt und Fahrzeuge | 1 | · | · | 1 | · | · | 2 | 4 |
| Kunst und Ton | · | 2 | · | 10 | · | · | · | 12 |
| Steam und Veröffentlichung | · | · | · | 7 | 2 | 2 | · | 11 |
| Tests und Qualität | 7 | 2 | 3 | 2 | 4 | 1 | · | 19 |
| **Summe** | **43** | **27** | **64** | **24** | **15** | **9** | **6** | **188** |

**Was die Matrix zeigt.** M1 ist fast reine Technik, Wirtschaft und Verkauf – also genau der Teil, den der Inhaber heute nicht sieht. M2 ist fast reine Oberfläche: 17 von 27 Funktionen. Erst M3 bringt die Systeme, die aus einem Händlertag ein Spiel über Wochen machen (Personal, Ausbau, Erfolge, Quests, Privatleben). Kunst und Steam ballen sich in M4. Daraus folgt die wichtigste Planungsaussage dieses Kapitels: **Bis zum Ende von M2 entsteht kein einziges Fortschrittssystem außer dem Zielstapel.** Das ist gewollt (06 §4.4: Wenn der Handel im Spieltest T2 nicht trägt, ändert sich alles darüber), muss dem Inhaber aber so gesagt werden, weil er gerade nach Fortschritt gefragt hat.

### 2.3 Antwort auf die Frage des Inhabers, in Funktionen ausgedrückt

„Wird es ein Charakter- oder ein Aufbauspiel wie Clash of Clans?“ – **Eine Mischung**, und der Katalog zeigt, wo jede Hälfte steckt (K6 Abschnitt 2):
- **Charakter aus Taten:** `meisterschaft`, `meisterschaft_sichtbar`, `maengeldiagnose`, `fertigkeiten`, `spielfigur`, `erholung`, `beziehungen_privat`, `reputation`. Keine Funktion verteilt Erfahrungspunkte oder Talentbäume.
- **Hof wird ausgebaut:** `ausbau_erster_schritt` (Tag 2), `ausbau` (40 Stufen), `deckungsrechnung`, `hof_baukasten` (jede Stufe sichtbar), `zweigbetrieb`.
- **Bewusst nicht wie Clash of Clans:** kein Angreifen, keine Bauzeit gegen Geld, keine Wartezeiten in Echtzeit, keine Energie. Das prüfen `ausbau` (Abnahme: keine Echtzeitwartezeit) und K8 (`nie_energie_warten`, `nie_echtgeld`).

---

## 3. Der Katalog

Jede Tabelle ist aus `daten/funktionen.json` erzeugt (`python3 tools/validate_funktionen.py --markdown`), damit Kapitel und Datei nicht auseinanderlaufen. Reihenfolge je Bereich: Meilenstein, dann Priorität. „Abhängig von“ nennt IDs ohne Vorsilbe `fn_`.

### 3.1 Technik und Regelkern (13)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `godot_47` | Projekt auf Godot 4.7.2 | 04, 06 | Graubox auf 4.7.2 heben, README angleichen (G11). | M1 | muss | – | Bildmodus --screenshots druckt unter 4.7.2 die FERTIG-Zeile mit Datenfehler=0 und 22 Fahrzeugen. |
| `datenkopie` | Datenkopie mit Manifest | 04, 04a | tools/baue_godot_daten.py kopiert daten/ nach godot/daten/kern/ mit SHA-256 je Datei; eine Wahrheit (G8). | M1 | muss | godot_47 | Zwei Läufe ergeben dasselbe Manifest; eine geänderte Quelldatei ergibt eine andere Prüfsumme (Test). |
| `datenlader` | Datenlader ohne Ersatzwerte | 04, 04a | daten.gd liest nur die Kopie, wandelt Zahlen nach Schema (G12), setzt keine stillen Ersatzwerte (G5). | M1 | muss | datenkopie | Ein entfernter Pflichtwert erzeugt im Test einen sichtbaren Fehler mit Datei und Pfad statt einer Annahme. |
| `zufallsstrom` | Zufallsströme mit Seed | 04 | hash(seed, strom, objekt, tag, zaehler) mit SHA-256, getrennte Ströme je System. | M1 | muss | kernreinheit | 1.000 gezogene Werte sind in Python und Godot identisch. |
| `ereignisprotokoll` | Ereignisprotokoll nach Kanon | 00, 04 | Jede Zustandsänderung schreibt ein Kanon-Ereignis; nur der Kern schreibt. | M1 | muss | kalender | Test: eine unbekannte Ereignis-ID wird abgewiesen; 100 Prozent der Ereignis-IDs aus kanon.json samt Vorschlägen sind ladbar. |
| `statistik` | Statistiken aus Ereignissen | 00, 04 | Die Kanon-Statistiken werden nur aus dem Protokoll abgeleitet, nie direkt gesetzt. | M1 | muss | ereignisprotokoll | Nach einem Pflicht-Replay stimmen alle Statistiken in Python und Godot überein (0 Abweichungen). |
| `trigger` | Auswertung der Bedingungssprache | 00, 04 | Bedingungen nach trigger_schema für Erfolge, Quests, Ziele, Haken und Herausforderungen. | M1 | muss | statistik | Test: 100 Prozent der Trigger-Beispiele des Kanons werten in Godot gleich aus, wie kanon_lib.pruefe_trigger sie zulässt. |
| `graubox_kanon` | Graubox an den Kanon angleichen | 04, 05 | Zustandsskala (1 = neuwertig), Typ-IDs und Bauformen nach Kanon, Anzeige Tag und Markttage (G1 bis G3, G7). | M1 | muss | datenlader | validate_daten.py meldet die drei Graubox-Abgleichwarnungen (Bauformen, Zustandsskala) nicht mehr. |
| `handel_kern` | Handelskette im Kern | 04, 06 | kern/spiel.gd mit befehl() und schritt(): ein Tag vom Angebot bis zur Abrechnung ohne Grafik. | M1 | muss | angebote, sichtpruefung, einkaufsgespraech, werkstattauftrag, auszeichnen, abrechnung, graubox_kanon | Ein Tag aus Befehlen ergibt in Python und Godot dieselbe SHA-256-Prüfsumme des Protokolls. |
| `serialisierung` | Kernzustand speichern und laden | 04 | Schnappschuss plus Protokoll; Zustand und Abgeleitetes getrennt (04 Abschnitt 4). | M1 | muss | handel_kern | Speichern an Tag 50, Laden und Weiterspielen bis Tag 100 ergibt dieselbe Prüfsumme wie ohne Unterbrechung. |
| `spielstand` | Spielstand mit Generationen | 04 | Acht Plätze, Generationen statt Überschreiben, atomar, SHA-256, Autospeichern am Abend, freies Speichern. | M2 | muss | serialisierung | Abbruch während des Speicherns in 100 Versuchen verliert 0 Spielstände. |
| `migration` | Spielstand-Migration und Invarianten | 04 | Eingefrorener Stand je Version, Kopie vor Migration, Invariantenprüfung im Tagesabschluss. | M3 | muss | spielstand, kern_spielbar | Ein eingefrorener Spielstand der Version 1 lädt nach Migration mit 0 Invariantenfehlern. |
| `mehrspieler` | Mehrspieler oder Koop | KONZEPT, ENTSCHEIDUNGEN | Entscheidung nach dem Wunschlisten-Test (F8); deterministischer Kern hält den Weg offen. | n. 1.0 | kann | release_tor | Erst nach Entscheidung F8 festzulegen; Vorbedingung: 0 Abweichungen der Replays zwischen zwei Rechnern. |

### 3.2 Preise, Kosten, Steuern (13)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `v8_kalibrierung` | Preismodell auf V8 kalibrieren | K1, VORGABEN | Befund 1: Simulation liegt über V8. Zielrohertrag, Einkaufsabschläge und Kosten so setzen, dass V8 gilt. | M1 | muss | – | preissim.py: ehrlicher Bot-Händler erzielt im Mittel 10 bis 18 Prozent Rohertrag je Fahrzeug und 0,5 bis 2,0 Prozent Umsatzrendite über 100 Markttage. |
| `winterlager_regel` | Saison- und Winterlager-Regel | K1, K6 | Befund 2: Saison im Kalender, Standkosten in Marktzeit. K1-Vorschlag winterlager() bestätigen oder ersetzen. | M1 | muss | – | Golden-Vektor Cabrio November bis Mai liefert in Python und Godot dieselbe Summe; Lager bleibt lernbar, aber nie dominant (Test aus K1). |
| `wertformel` | Marktwertformel V | K1 | Segment, Alter mit Bodenwert, Kilometer, Ausstattung, Antrieb, Marke, Saison, Region, Nachfrage, Historie. | M1 | muss | kalender, fahrzeugkatalog, v8_kalibrierung | Die zwölf Beispiele B1 bis B12 aus K1 Abschnitt 15 stimmen als Golden-Vektoren auf den Cent. |
| `zustand_bauteile` | Zustand je Bauteil | K1, 00 | Fünf Zustandsstufen je Baugruppe; Optik als Faktor, Technik als Euro-Abzug, getrennt. | M1 | muss | datenlader | Golden-Vektor: derselbe Wagen mit Optik schlecht und Technik gut ergibt den in K1 5.4 berechneten Wert. |
| `steuer` | Differenzbesteuerung sichtbar | K1, VORGABEN | 19/119 der Marge nach Paragraf 25a UStG, Regelbesteuerung als Ausnahme; Gewerbesteuer im Monatsabschluss. | M1 | muss | kalender | V8-Musterrechnung: Marge 2.700 Euro ergibt 431 Euro Differenzsteuer, in Python und Godot gleich. |
| `standkosten` | Standkosten je Markttag | K1, VORGABEN | Der wichtigste Hebel nach V8 Regel 1, laufend sichtbar am Fahrzeug. | M1 | muss | kalender, v8_kalibrierung | V8-Musterrechnung: 56 Markttage zu 25 Euro ergeben 1.400 Euro (Platzhalter), Golden-Vektor grün. |
| `kostenmodell` | Kostenmodell des Betriebs | K1, K10 | Aufbereitung, Reparatur mit Stundensatz, HU, Gewährleistungsrücklage, Nebenkosten, Fixkosten, Kredit mit Zinsen. | M1 | muss | standkosten, steuer | Die V8-Musterrechnung endet in Python und Godot bei rund 180 Euro Gewinn je Fahrzeug (1,0 Prozent vom Umsatz). |
| `verkaufswahrscheinlichkeit` | Verkaufswahrscheinlichkeit und Standzeit | K1 | Preis gegen Marktwert, Nachfrage, Sichtbarkeit und Inseratsqualität bestimmen den Kundenstrom je Fahrzeug. | M1 | muss | wertformel | Bot mit Lehrbuchpreis erreicht im Mittel 40 bis 80 Standtage (Platzhalter, K1 Abschnitt 11); Preis über Markt verlängert, unter Markt verkürzt sie. |
| `liquiditaet` | Liquidität, Zahltag und Zahlungsunfähigkeit | K6, K1 | Zahltag alle vier Spieltage, Vorschau Kasse in sieben Tagen, Warnung je Härtegrad, Sanierung statt Abbruch im Standard. | M1 | muss | kostenmodell | Replay Pleite mit Vorwarnung: liquiditaetswarnung erscheint mindestens 5 Spieltage vor der Zahlungsunfähigkeit (Standard). |
| `abrechnung` | Tagesabrechnung im Kern | K3, 03, K1 | Abend rechnet fünf Zahlen mit Ursache und beide Ebenen; tag_abgeschlossen schreibt Invarianten. | M1 | muss | auszeichnen, liquiditaet | Summe aller Buchungen eines Tages gleich Kassenänderung (Invariante), in 100 Bot-Tagen 0 Verstöße. |
| `marktreaktionen` | Grundwelle und benannte Marktursachen | K1, K8 | Nachfrage schwankt mit Grundwelle und benannten Ursachen (etwa Umweltzone), immer mit Vorankündigung. | M1 | soll | verkaufswahrscheinlichkeit, zufallsstrom | Jede Marktursache schreibt marktursache_begonnen mindestens einen Spieltag vor ihrer Wirkung (Replay-Test). |
| `exploitschutz` | Schutz vor Exploits und Inflation | K1 | Kein Gewinn aus Sofort-Rückkauf, Kreislauf zwischen Quellen oder Quest-Belohnungen (K1 Abschnitt 14). | M1 | soll | golden_wirtschaft | Ein Bot, der kauft und sofort an den Großhandel abgibt, verliert in 100 Markttagen in jedem Seed Geld. |
| `marktschocks` | Marktschocks und Trends | K1 | Seltene Schocks mit Vorlauf, Trends über Spieljahre. | M3 | kann | marktreaktionen, kern_spielbar | Kein Schock ohne Ankündigung am Vortag; Bot-Verlust durch einen Schock höchstens 10 Prozent der Monatsmarge. |

### 3.3 Zeit und Tagesablauf (6)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `kalender` | Kalender und Marktzeit | K1, K6, 04 | Spieltag, Phase (Morgen, Tag, Abend), Markttag mit Faktor 7, 28-Markttage-Monat, Sonntag als Kurztag. | M1 | muss | kernreinheit, datenlader | Test: Tag 1 Morgen bis Abend bis Tag 2; 56 Markttage ergeben 8 Spieltage; Python und Godot gleich. |
| `zeitraffer` | Zeitraffer und Pause | K6, 03 | Stufen 2, 4, 8; hält bei jeder offenen Entscheidung; Pause in jeder Ansicht. | M2 | muss | kalender, hof_ansicht | Replay: der Zeitraffer hält bei jedem der zwölf Halteereignisse aus pacing.json (12 von 12). |
| `freischaltungen` | Freischaltreihenfolge der ersten zwei Stunden | K6 | 46 Freischaltungen, jede Viertelstunde mindestens eine neue Entscheidung je Härtegrad. | M3 | muss | kern_spielbar | validate_pacing.py meldet 0 Fehler; im Spieltest T4 bringt jeder 15-Minuten-Abschnitt im Mittel mindestens 2 neue Entscheidungen. |
| `leerlauf` | Leerlaufregeln | K6 | Neun Lagen ohne Entscheidung, jede mit mindestens einem Angebot. | M3 | muss | freischaltungen, zeitraffer | Replay: in keiner der neun Lagen läuft der Zeitraffer länger als 60 Sekunden ohne Halt oder Angebot. |
| `abschluesse` | Wochen-, Monats-, Quartals- und Jahresabschluss | K6, K3 | Sonntag als Kurztag mit Wochenabschluss, Monatsabschluss mit Gewerbesteuer und Fixkosten. | M3 | muss | abrechnung, kern_spielbar | monat_abgeschlossen wird im Replay an Spieltag 28 geschrieben; Summen gleich den Tagesabrechnungen. |
| `haertegrade` | Härtegrade als Regelsätze | K6, ENTSCHEIDUNGEN | Ruhig, Standard, Händler, Jahr eins; ändern Fristen und Folgen, nie die Preisformel (F10). | M3 | soll | liquiditaet, kern_spielbar | Golden-Vektoren der Wirtschaft sind in allen vier Härtegraden identisch; nur die Felder aus pacing.json unterscheiden sich. |

### 3.4 Einkauf und Inspektion (14)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `angebote` | Angebote aus Einkaufsquellen | K9, K1 | Im Regelkern zunächst drei Quellen (Privatinserat, Händlerkollege, Inzahlungnahme) mit Preislabel und Grenzpreis. | M1 | muss | wertformel, zufallsstrom | Derselbe Seed erzeugt in Python und Godot dieselben drei Angebote am Morgen von Tag 1. |
| `sichtpruefung` | Sichtprüfung mit Hinweiskette | K9 | Kostenlose Sichtprüfung liefert Befunde je Baugruppe; ein verborgener Mangel hat mindestens zwei erkennbare Hinweise. | M1 | muss | angebote, zustand_bauteile | validate_inspektion.py meldet 0 Fehler; jeder in M1 aktive Mangel hat in den Daten mindestens zwei Hinweise. |
| `einkaufsgespraech` | Einkaufsgespräch mit dem Verkäufer | K9, 03 | Zwei Hebel: Mangel mit Beleg ansprechen oder Preis drücken; Verkäufertypen reagieren verschieden. | M1 | muss | sichtpruefung, zahlungsbereitschaft | Im Replay senkt ein belegter Mangel den Preis stärker als bloßes Drücken bei gleichem Seed. |
| `quellen_alle` | Zwölf Einkaufsquellen | K9 | Privat, Zeitung, Auktionen, Insolvenz, Behörde, Leasing, Kollege, Import, Inzahlungnahme, Nachlass, Bekanntenkreis. | M3 | muss | angebote, kern_spielbar | Jede der zwölf Quellen liefert im Bot-Lauf über 100 Markttage mindestens ein Angebot im erwarteten Abschlagsband aus K1 6.1. |
| `pruefstufen` | Prüfstufen und Besichtigungsablauf | K9, K1 | Sicht, Technik, Vollcheck, Gutachten mit Kosten und Schätzfehler; wie viel Prüfung lohnt sich. | M3 | muss | sichtpruefung, kern_spielbar | Die drei Rechenbeispiele aus K9 9.1 stimmen als Golden-Vektoren. |
| `maengeldiagnose` | Mängeldiagnose als Können | K9, K8 | Hinweisketten, Vorhersage vor dem Werkstattauftrag, eigene Diagnosequote. | M3 | muss | pruefstufen | diagnose_bestaetigt und diagnose_widerlegt werden geschrieben; Diagnosequote ist nach 10 Diagnosen im Werdegang ablesbar. |
| `fairnessregel` | Fairnessregel für unauffindbare Mängel | K9 | Was keine Prüfstufe finden kann, trägt der Verkäufer oder eine Rücklage, nie der Spieler allein. | M3 | muss | maengeldiagnose | Kein Mangel in inspektion.json ohne Hinweis auf irgendeiner Stufe ist ohne Ausgleichsregel (Prüfskript, 0 Treffer). |
| `betrugsmuster` | Betrugserkennung | K9, K1 | Tacho, Unfall, Hochwasser, Papiere, Strohmann, Vorkasse, je zwei erkennbare Hinweise. | M3 | muss | maengeldiagnose | Jedes der sechs Muster hat mindestens zwei Hinweise; ein Bot mit voller Prüfung erkennt im Lauf mindestens 80 Prozent. |
| `historie_beweis` | Fahrzeughistorie als Beweismittel | K9, K1, K2 | Drei Analysen, Historie schließen; Historie dient im Verkauf als Beleg. | M3 | muss | maengeldiagnose | Ein geschlossener Historienfall erhöht im Golden-Vektor den Marktwert um den in K1 4.11 genannten Betrag. |
| `pruefroutinen` | Routineprüfung in einem Klick | K9, 03 | Ab zehn Besichtigungen drei Routinen; Handarbeit nur, wo sie eine Entscheidung ist. | M3 | muss | pruefstufen | Eine Routinebesichtigung braucht im Spieltest im Median höchstens 3 Klicks und 20 Sekunden. |
| `auktion` | Auktion mit KI-Händlern und Limit | K9, 03 | Behördenversteigerung früh, Händlerauktion ab Kleinhändler; Limit aus der Einkaufsgrenze, Blindgebot ohne Glück. | M3 | muss | quellen_alle | Im Bot-Lauf kauft ein Limit-Bot nie über seinem Limit; KI-Händler bieten nach festen Regeln (Replay gleich). |
| `anzeigenfloskeln` | Anzeigen lesen: zwanzig Floskeln | K9 | Floskeln als Informationsquelle mit Bedeutung und Trefferquote. | M3 | soll | quellen_alle | Jede der 20 Floskeln ist in inspektion.json an mindestens einen Befund gebunden (validate_inspektion). |
| `gutachten` | Gutachten beauftragen | K9, 01 | Ilka Marosch, Ergebnis am nächsten Morgen, prüft die eigene Diagnose. | M3 | soll | pruefstufen | gutachten_erhalten folgt gutachten_beauftragt nach festen Markttagen; Kosten stehen vorher fest. |
| `probefahrt_strecke` | Probefahrt-Strecke | K9, ENTSCHEIDUNGEN | Kurze fahrbare Strecke, überspringbar; Befunde auch ohne Fahren (F3). | M4 | kann | optik_slice, pruefstufen | Wer die Fahrt überspringt, erhält dieselben 13 Fahrverhaltens-Hinweise als Text (Test über alle Hinweise). |

### 3.5 Werkstatt und Aufbereitung (7)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `werkstattauftrag` | Werkstattauftrag mit Teilequalität | K10, K1 | Eine Reparatur mit Notlösung, Standard oder Neuteil; Kosten und Dauer stehen vorher fest. | M1 | muss | kostenmodell, zustand_bauteile | Golden-Test: Kosten und Dauer vor dem Auftrag gleichen nach Abschluss den gebuchten Werten auf den Cent und Markttag. |
| `werkstatt_planung` | Werkstattplätze und Auftragsplanung | K10, 03 | Arbeitsplätze, Planung über Tage, paralleler Ablauf in Marktzeit, nie Warten ohne Entscheidung. | M3 | muss | werkstattauftrag, kern_spielbar | validate_betrieb.py meldet 0 Fehler; zwei Aufträge auf zwei Bühnen laufen im Replay parallel. |
| `teilequalitaet` | Teilequalität, Pfusch und Spätfolgen | K10, K2 | Vier Qualitätsstufen; Notlösung führt erkennbar zu Reklamationen. | M3 | muss | werkstatt_planung | preissim-Lauf: über 50 Verkäufe schneidet Standardqualität besser ab als Notlösung (offen laut K10 14.16). |
| `reparaturkatalog` | Reparaturkatalog | K10 | 41 Reparaturarten, 164 Kombinationen mit Stunden und Teilen. | M3 | muss | werkstatt_planung | Jede Reparaturart ist im Kern ausführbar; validate_betrieb prüft 41 von 41. |
| `aufbereitung` | Aufbereitung als Paketentscheidung | K10, K1 | Vier Pakete statt Klickarbeit; Wirkung auf Eindruck, nicht auf Technik. | M3 | muss | werkstatt_planung | Die vier Pakete treffen die Werte aus K1 8.2 (Golden-Vektor); keine Aufbereitung verlangt mehr als einen Klick. |
| `smart_repair_hu` | Smart Repair und HU-Vorbereitung | K10, K1 | Kleine Schäden günstig, HU-Vorbereitung mit Ergebnis. | M3 | soll | reparaturkatalog | hu_ergebnis wird geschrieben; Kosten und Wirkung stimmen mit K1 8.4 (Golden-Vektor). |
| `teilelager` | Teilebeschaffung und Lager | K10 | Lieferzeiten, Lagerbestand, Kapitalbindung. | M3 | soll | reparaturkatalog | Ein nicht lieferbares Teil hält den Zeitraffer an und bietet mindestens zwei Alternativen. |

### 3.6 Verkauf und Verhandlung (13)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `auszeichnen` | Auszeichnen mit zwei Ebenen | K1, VORGABEN, 03 | Preis setzen; Kern liefert Handelsspanne je Fahrzeug und Bleibt-übrig nach Steuer und Kosten getrennt. | M1 | muss | golden_wirtschaft | Für die V8-Musterrechnung liefert der Kern beide Ebenen (2.700 Euro und rund 180 Euro) als getrennte Werte. |
| `kundentypen` | Sechzehn Kundentypen | K2 | Werte, Bedarf, Geduld und Einwände je Typ aus verhandlung.json. | M1 | muss | zufallsstrom, datenlader | Der Kern erzeugt jeden der 16 Typen aus den Daten; Verteilung in 1.000 Kunden weicht höchstens 3 Prozentpunkte von den Gewichten ab. |
| `zahlungsbereitschaft` | Zahlungsbereitschaft als offene Rechnung | K2, K1 | Benannte Posten statt verdeckter Zufallszahl; Untergrenze und Spanne, nachher erklärt. | M1 | muss | wertformel, kundentypen | Spiegeltest gegen verhandlungssim.py: gleiche Seeds ergeben dieselbe Zahlungsbereitschaft auf den Euro. |
| `kundenstrom` | Kundenstrom und Anzeige | K2, K6, K1 | Neun Anfragequellen; Preisschild, Preislabel, Fotos und Beschreibung wirken auf Anfragen. | M1 | muss | verkaufswahrscheinlichkeit, kundentypen | Replay erste Woche: bei Lehrbuchpreis erscheint der erste Kunde vor Ende von Spieltag 1 (Minutenplan 03, Minute 9). |
| `verhandlung_kern` | Verkaufsgespräch im Kern | K2, VORGABEN | Neun Schritte mit Bedarf, Einwand, Beleg, Zugabe statt Nachlass, Treppe der Kundenforderung, Abschluss (V9). | M1 | muss | zahlungsbereitschaft, kundenstrom, handel_kern | Spiegeltest: 1.000 Gespräche mit denselben Seeds ergeben in Godot dieselben Abschlüsse wie verhandlungssim.py; ehrliche Vorgehen gehen nie unter die Untergrenze. |
| `inzahlungnahme` | Inzahlungnahme | K2, K9, 03 | Zweite Bewertung im Gespräch; der eingetauschte Wagen kommt mit Historie und Lücke in den Bestand. | M1 | muss | verhandlung_kern, sichtpruefung | Im Replay erste Woche erscheint der eingetauschte Wagen mit eigener Historie im Bestand; Wert und Abrechnung stimmen auf den Cent. |
| `grauzone_kern` | Ehrlichkeit und Grauzone im Kern | K2, K9, K1 | Drei Stufen (offen, schweigen, täuschen); Entdeckung als Rechnung, nie als Würfel; Schalter Grauzone aus (F6). | M1 | muss | verhandlung_kern | Der Betrugs-Bot schneidet nach 100 Markttagen im Median mindestens 5 Prozent schlechter ab als der ehrliche Bot. |
| `grosshandel_abgabe` | Abgabe an den Großhandel | K1 | Notausgang für Standwagen zum Großhandelspreis, sichtbar teurer als ein Verkauf. | M1 | soll | auszeichnen | Golden-Vektor: Großhandelsabgabe eines Lehrbuchwagens ergibt weniger Bleibt-übrig als der Verkauf nach 56 Standtagen. |
| `reklamation` | Reklamation und Gewährleistung | K2, K1 | Gründe, Lösungen, Ablauf; Rücklage aus V8 wird verbraucht oder bleibt. | M3 | muss | teilequalitaet, reputation | Reklamationsquote des ehrlichen Bots liegt unter 20 Prozent; Kosten belasten die Rücklage sichtbar im Abend. |
| `gespraechsstufen` | Vier Gesprächsstufen | K2 | Voll, kurz, delegiert, Schnellverkauf: Tempo ohne Entwertung des Könnens. | M3 | muss | verhandlung_kern, kern_spielbar | Kurz- und Delegiertgespräch liegen in der Ausschöpfung höchstens beim Wert aus gespraechsstufen (Obergrenze, K2 14.2). |
| `zusatzgeschaefte` | Finanzierung, Garantie, Zusatzgeschäfte | K2, K1 | Finanzierung vermitteln, Garantie, Zubehör; nie versteckt, Abschlussblatt ehrlich. | M3 | soll | verhandlung_kern, kern_spielbar | Jedes Zusatzgeschäft erscheint als eigene Zeile in der Abrechnung; keine Rate ohne Gesamtbetrag (K2-1 Standard). |
| `einwaende_voll` | Vollständiger Einwandkatalog | K2 | 35 Einwände öffnen sich in Stufen; im Prototyp drei (K2-3). | M3 | soll | gespraechsstufen | Alle 35 Einwände haben mindestens eine ehrliche Antwort mit Beleg (validate in verhandlungssim-Tests). |
| `uebungsmodus` | Übungsmodus Verhandlung | K2 | Gespräche gegen festgelegte Kundentypen, nur Bestleistungen, keine Erfolge (K2-2). | M5 | kann | gespraechsstufen | Der Übungsmodus schreibt 0 Erfolgs-Ereignisse und ändert den Hauptspielstand nicht. |

### 3.7 Personal und Ausbau (10)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `ausbau_erster_schritt` | Erster Ausbauschritt an Tag 2 | 03, K10, K6 | Genau ein fester Schritt (Schild oder zweite Reihe), an Tag 2 bezahlbar, ohne Bauzeit; voller Ausbau in M3. | M2 | soll | hof_ansicht, abrechnung | Im Replay erste Woche ist der Schritt an Tag 2 mit der Kasse des Lehrbuchspielers bezahlbar. |
| `mitarbeiter` | Mitarbeiter einstellen | K10, 03 | Rollen, Vollkosten, Bewerbungsgespräch; Festanstellung ab Kleinhändler. | M3 | muss | werkstatt_planung | Vollkosten je Rolle entsprechen betrieb.json; im Bot-Lauf trägt ein Mechaniker sich ab der in K10 9.1 genannten Auslastung. |
| `fertigkeiten` | Fertigkeiten aus der Arbeitshistorie | K10, K8 | Wachstum nur durch erledigte Arbeit, sichtbar mit Ursache. | M3 | muss | mitarbeiter | fertigkeit_gewachsen wird nur nach passender Arbeit geschrieben (Replay); kein Kauf von Fertigkeiten möglich. |
| `delegation` | Delegationsstufen | K10, K2 | Was Mitarbeiter selbst entscheiden dürfen; Delegation als Fortschrittsgefühl, nicht als Wand. | M3 | muss | fertigkeiten | Im Spieltest T4 delegieren mindestens 6 von 10 Testern in 2 Stunden mindestens eine Aufgabe. |
| `ausbau` | Ausbau des Autohauses | K10, K6, 05 | Vierzig Stufen, Fläche als harte Grenze, sofort fertig, keine Bauzeit gegen Geld. | M3 | muss | werkstatt_planung, abrechnung | Keine Ausbaustufe hat eine Wartezeit in Echtzeit; validate_betrieb meldet 0 Fehler für 40 Stufen. |
| `deckungsrechnung` | Deckungsrechnung je Ausbaustufe | K10, K1 | Wie viele Autos trägt jede Stufe; im Ausbaubildschirm vor dem Kauf sichtbar. | M3 | muss | ausbau, mitarbeiter, v8_kalibrierung | Für jede Stufe zeigt der Bildschirm die nötigen Verkäufe je Monat; Wert gleich betrieb.json nach V8-Kalibrierung. |
| `mitarbeiteralltag` | Fehler, Urlaub, Krankheit, Zufriedenheit | K10 | Fehler mit Ursache, Abwesenheiten mit Vorlauf, Konflikte als Entscheidung. | M3 | soll | mitarbeiter | Jede Krankmeldung hält den Zeitraffer an und bietet mindestens eine Umplanung an. |
| `ueberwachsen` | Schutz vor Überwachsen | K10 | Warnung und Rückbau, wenn Fixkosten den Umschlag übersteigen. | M3 | soll | deckungsrechnung | Ein Bot, der jede Stufe sofort kauft, erhält vor der Zahlungsunfähigkeit mindestens eine Überwachsen-Warnung. |
| `zweigbetrieb` | Zweigbetriebe | K10, K3 | Bis drei Standorte, nur kostendeckend; Hofleitung ohne Ertrag ohne Aufsicht. | M6 | soll | deckungsrechnung, haendlerraenge | Ein Zweigbetrieb ohne Handlung trägt sich im Bot-Lauf höchstens selbst (Gewinn 0 bis 0,5 Prozent), nie als Geldquelle. |
| `endgame_betrieb` | Spätspiel des Betriebs | K10, K8, K3 | Spezialisierung, Hofleitung, eigene Regeln nach 30, 60 und 100 Stunden. | M6 | soll | zweigbetrieb, quartalsziele | Jede der drei Spätspielstufen aus K8 9 nennt mindestens zwei neue Entscheidungen, die im Lasttest erreichbar sind. |

### 3.8 Erfolge, Sammlung, Meisterschaft (22)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `abendvorschau` | Abendvorschau ohne Drohung | K8, 03 | Mindestens die Haken werkstatt_fertig, wiedersehen und post; nichts verfällt bei Pause. | M2 | muss | abendabschluss_ui, trigger | validate_sog.py meldet 0 Fehler; im Replay erste Woche zeigt jeder Abend mindestens einen Haken. |
| `zielstapel` | Zielstapel mit drei Zielen | K6, 03 | Kurz, mittel, lang; eines über 50 Prozent; aus endlichen Katalogen, abwählbar. | M2 | muss | trigger, texte_tr | Ab Minute 12:30 steht ein Ziel mit Restweg im Bild; Balken nicht bei null (Spieltest T2). |
| `haendlerraenge` | Sieben Händlerränge | K3, K10, K6 | Aufstieg über Nachweise (Verkäufe, Reklamationsquote, Albumset), nicht über Eigenkapital allein. | M3 | muss | trigger, kern_spielbar | Bot Lehrbuch erreicht Kleinhändler zwischen Spieltag 25 und 40 (Plan K6: 30). |
| `reputation` | Ruf auf vier Achsen | K6, K3, K2 | Ehrlichkeit, Qualität, Service, Bekanntheit; Rang ersetzt den Ruf nicht. | M3 | muss | grauzone_kern, kern_spielbar | Jede Rufänderung hat ein Ereignis mit Ursache; im Werdegang sind alle Änderungen der letzten 28 Tage ablesbar. |
| `erfolgsbuch` | Erfolgsbuch im Spiel | K3, 03 | Zwölf Gruppen mit Leiste, Fortschritt am Erfolg, Nachtragen beim Laden, keine Gesamtprozentzahl. | M3 | muss | trigger, kern_spielbar | Ein Spielstand, in dem ein Erfolg verpasst wäre, trägt ihn beim Laden nach (Replay-Test je Kernauswahl-Erfolg). |
| `erfolge_kern` | Erfolge der Kernauswahl | K3, K5 | Die 54 Erfolge mit kernauswahl aus K3 und die acht aus K5 sind aktiv. | M3 | muss | erfolgsbuch | validate_erfolge.py meldet 0 Fehler; jeder aktive Erfolg wird in einem Bot- oder Replay-Lauf mindestens einmal erreicht. |
| `meisterschaft` | Meisterschaft ohne Erfahrungspunkte | K3, K8 | Sieben Bereiche mit je vier Stufen aus gemessener Güte; Deckel gegen Nutzungs-Grind. | M3 | muss | trigger, kern_spielbar | Keine Stufe steigt durch bloße Wiederholung: Bot mit 500 schlechten Verhandlungen bleibt auf Stufe 1. |
| `zertifikate` | Sechs Zertifikate | K3, K10 | Prüfung statt Zähler, etwa Geprüftes Haus. | M3 | soll | haendlerraenge | Jedes Zertifikat hat eine Prüfbedingung mit Qualitätsanteil (validate_erfolge, 0 reine Zähler). |
| `tagesziele` | Tages- und Wochenziele ohne Pflicht | K3, K8 | Zwölf Tages- und acht Wochenziele; verfallen nicht, keine Kalendertage. | M3 | soll | zielstapel | Kein Ziel nutzt eine Bedingung aus verbotene_bedingungen (validate_sog und validate_erfolge, 0 Treffer). |
| `meisterschaft_sichtbar` | Damals und heute | K8, K9, K2 | Diagnosequote, Verhandlungsgüte und Mitarbeiterfertigkeit im Vergleich zu früher. | M3 | soll | meisterschaft, maengeldiagnose | Nach 20 Diagnosen zeigt der Werdegang die eigene Quote der ersten 10 gegen die letzten 10. |
| `bestleistungen` | Bestleistungen und Serien | K3, K8 | 14 Bestleistungen, 13 Serien über Spielvorgänge; Abbruch nimmt nichts weg. | M3 | soll | erfolgsbuch | Keine Serie zählt Kalendertage oder Anmeldungen (validate_erfolge, 0 Treffer). |
| `album` | Sammlungsalbum | K3, 02, K8 | Neun Achsen, vier Zustandsstufen je Einlage, Fundliste mit Hinweisen statt Würfel. | M3 | soll | erfolgsbuch, fahrzeugkatalog | Jede Einlage ist über einen Hinweis erreichbar; keine Einlage hängt an einer Zufallsziehung ohne Hinweis. |
| `enzyklopaedie` | Nachschlagewerk der Modelle | 02, K3 | Einträge entstehen durch Handel und Prüfung; nützliches Wissen, keine Pflicht. | M3 | soll | fahrzeugkatalog, fahrzeugakte | Ein Eintrag entsteht nach dem ersten Kauf eines Modells (Replay); 64 Einträge in den Daten. |
| `werdegang` | Werdegang, Statistik und Tagebuch | K3, 03 | Eine Seite in vier Spalten, zwei getrennte Bücher (Geschäft, Lebenshistorie). | M3 | soll | erfolgsbuch | Die Lebenshistorie enthält auch negative Einträge, aber kein Eintrag dort ist ein Steam-Erfolg (validate_erfolge). |
| `chronik` | Chronik und Rekordmoment | K8 | Dreißig Eintragstypen, Rekordmoment, später Vorjahresvergleich. | M3 | soll | werdegang | Jeder der 30 Eintragstypen hat ein auslösendes Kanon-Ereignis (validate_sog, 0 Fehler). |
| `erfolge_voll` | Alle Erfolge im Erfolgsbuch | K3, K5 | 96 aus K3 und 24 aus K5 im Spiel; Steam-Hauptset höchstens 100. | M5 | soll | erfolge_kern, akte_4_6 | validate_erfolge meldet 0 Fehler; das Steam-Hauptset enthält höchstens 100 Erfolge. |
| `herausforderungen` | Optionale Herausforderungen | K8 | Zwölf Proben, freiwillig, folgenlos abbrechbar, ohne Echtzeit, ohne Spielstärke. | M5 | soll | erfolgsbuch, hilfen_abschaltbar | validate_sog.py meldet 0 Fehler; jede Herausforderung ist im Bot-Lauf erreichbar. |
| `hall_of_fame` | Hall of Fame verkaufter Fahrzeuge | K8 | Kuratierte Erinnerung an besondere Verkäufe. | M5 | kann | chronik | hall_of_fame_eintrag wird geschrieben; die Seite zeigt höchstens die vom Spieler gewählten Einträge. |
| `szenarien` | Szenarien mit festem Startwert | K8 | Neun Szenarien mit je einer neuen Regel, eigener Spielstand. | M6 | soll | herausforderungen, haertegrade, winterlager_regel | validate_sog.py meldet 0 Fehler; jedes Szenario ist im Bot-Lauf mit seinem Seed lösbar. |
| `wiederspielwert` | Startregion, Herkunft, Startwert | K8, K5, 01 | Freies Spiel in vier Regionen, Startwert als teilbarer Code. | M6 | soll | spielfigur, haertegrade | Derselbe Startwert-Code erzeugt auf zwei Rechnern denselben Hof (Prüfsumme gleich). |
| `wochenlage` | Wochenlage als freiwilliger Vergleich | K3, K8 | Alle Lagen wählbar, Kalenderwoche nur Vorschlag, Anzeige als Perzentil. | M6 | kann | szenarien, steam_erfolge | Keine Lage verfällt; jede ist nach Ablauf ihrer Woche weiter spielbar (Test). |
| `szenario_editor` | Szenario-Editor | K8 | Eigene Szenarien aus denselben Regeln. | n. 1.0 | kann | szenarien, release_tor | Ein im Editor gebautes Szenario besteht validate_sog mit 0 Fehlern und ist im Bot-Lauf lösbar. |

### 3.9 Kampagne und Quests (12)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `auftragsbuch` | Auftragsbuch (Quest-Log) | 03, K4 | Hauptgeschichte über Post am Morgen, Nebenaufträge mit Restweg, nichts verfällt. | M3 | muss | trigger, kern_spielbar | Jeder aktive Auftrag zeigt Restweg und nächsten Schritt; 0 Aufträge mit Echtzeitfrist (validate_quests). |
| `quests_akt_1_3` | Hauptquest Akte 1 bis 3 | K4, 01 | Der Stapel auf dem Schreibtisch, Die Lücke in den Papieren, Der Kunde, der wiederkommt. | M3 | muss | auftragsbuch, figurenbeziehungen | validate_quests.py meldet 0 Fehler; ein Bot-Lauf schließt Akt 1 in der ersten Spielwoche ab. |
| `figurenbeziehungen` | Figurenbeziehungen als System | K4, 01 | Achsen statt Herzchen für 18 Figuren; Wirkung auf Angebote und Gespräche. | M3 | muss | trigger, kern_spielbar | Replay-Test: jede Achsenänderung schreibt figurenachse_geaendert mit Ursache; 0 Achsen lassen sich mit Geld kaufen. |
| `questdeckel` | Belohnungsdeckel der Quests | K4, K1 | Quests erzeugen Anlässe für Handel, keinen Ersatz; Deckel nach K1 17.2. | M3 | muss | auftragsbuch, v8_kalibrierung | validate_quests.py: kein Knoten über seinem Deckel; Summe aller Belohnungen unter dem in K4 7.3 genannten Wert. |
| `nordkranz` | Rivale Nordkranz im Markt | 01, K4 | Preiskampf, Inserate, Abwerbeversuche; jede Schwäche bespielbar. | M3 | soll | kundenstrom, kern_spielbar | Ab Tag 20 (Plan K6) erscheint im Bot-Lauf mindestens ein Preiskampf; Gegenmittel aus 01 5.2 wirken im Replay. |
| `nebenquests` | Erste Nebenquests | K4 | Ein Teil der 36 Nebenquests aus zehn Arten, zuerst Beschaffung, Rettung, Anfänger. | M3 | soll | auftragsbuch | Mindestens 12 Nebenquests sind in M3 spielbar und bestehen die Prüfliste aus K4 4.1. |
| `entscheidungen_folgen` | Entscheidungen mit Folgen | K4 | Nicht rückholbare Entscheidungen, vorher angekündigt. | M3 | soll | quests_akt_1_3 | Jede nicht rückholbare Entscheidung zeigt vorher einen Hinweis; im Replay ist die Folge im Protokoll nachweisbar. |
| `akte_4_6` | Hauptquest Akte 4 bis 6 | K4, ENTSCHEIDUNGEN | Der Rivale, Das Angebot, Abrechnung (F11: sechs Akte). | M5 | muss | quests_akt_1_3, auktion, haendlerraenge | validate_quests.py meldet 0 Fehler; ein Bot schließt Akt 6 vor Spielstunde 20 ab (Plan K6: rund 13). |
| `wegwahl` | Wegwahl Franchise oder unabhängig | K4, K1 | Keine gute und keine böse Seite; Wirkungen als Regelsatz gerechnet. | M5 | muss | akte_4_6, deckungsrechnung | preissim: Wochengewinn beider Wege liegt höchstens 5 Prozent auseinander (K4 13.1). |
| `enden_epilog` | Zwei Enden und Epilog | K4 | Ende ist nicht Spielende; danach Quartalsziele. | M5 | muss | wegwahl | Nach beiden Enden läuft das Spiel mit identischem Betriebszustand weiter (Replay, 0 Verluste). |
| `nebenquests_voll` | Alle Nebenquests | K4 | Die 36 Nebenquests aus zehn Arten. | M5 | soll | nebenquests, akte_4_6 | 36 von 36 Nebenquests bestehen die Prüfliste aus K4 4.1 und validate_quests. |
| `quartalsziele` | Quartalsziele nach der Kampagne | K4, K3, K6 | Jedes Quartal ein Ziel mit einer neuen Regel, ohne Neuanfang von null. | M6 | muss | enden_epilog, abschluesse | Mindestens 8 Quartalsziele mit je einer neuen Regel in den Daten; jedes im Bot-Lauf erreichbar. |

### 3.10 Privatleben (9)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `abendentscheidung` | Abendentscheidung (einfach) | K5, 03 | Arbeiten, ausruhen oder jemanden treffen; Wirkung nur auf Erholung, nie als Verbot. | M2 | muss | abendabschluss_ui | Alle drei Wahlen sind am Abend von Tag 1 wählbar und schreiben abend_entschieden im Protokoll. |
| `spielfigur` | Spielfigur mit Herkunft | K5, 01 | Herkunft wählbar, wählbare Anrede; wächst aus Taten, ohne Werteblock. | M3 | muss | kern_spielbar | Die drei Herkünfte ändern nur Texte und Einführung; Golden-Vektoren gleich für alle drei. |
| `wohnen` | Privatkasse und Wohnen | K5 | Privatentnahme, vier Wohnstufen, kein Upgrade-Pfad mit Spielstärke. | M3 | muss | spielfigur, abschluesse | validate_privatleben.py meldet 0 Fehler; keine Wohnstufe ändert eine Zahl der Geschäftsrechnung. |
| `erholung` | Erholung statt Bedürfnissen | K5, K2 | Vier Zustände, Wirkung auf Verhandlungsspielraum und Fehlerrisiko, nie Verbot (F12). | M3 | muss | abendentscheidung, spielfigur | Kein Zustand sperrt eine Handlung (Test über alle Befehle); Wirkung gleich gespraechskern.erholungswirkung. |
| `beziehungen_privat` | Drei Personen, Stufen als Szenen | K5, 01 | Greta, Lena, Tarek mit je drei Stufen; Figuren fangen selbst an; Vernachlässigung ist Folge, nicht Strafe. | M3 | muss | erholung | Jede Stufe ist eine geschriebene Szene in de und en; keine Stufe hängt an einem Zähler über 3. |
| `privat_schalter` | Schalter Privatleben und Inhaltshinweise | K5, ENTSCHEIDUNGEN | Voll, leicht, aus; sensible Themen mit Hinweis und abwählbar. | M3 | muss | spielfigur | Mit Privatleben aus ist der Abendabschluss ohne Privatentscheidung spielbar; Geschäftszahlen bleiben gleich (Replay). |
| `eigenes_auto` | Das eigene Auto | K5 | Zielkonflikt zwischen Fahren und Verkaufen; sagt etwas, ohne Spielstärke. | M3 | soll | wohnen | Das eigene Auto ändert keine Golden-Vektoren; jeder Wechsel steht in der Lebenshistorie. |
| `hobbys` | Hobbys und Nebeninteressen | K5 | Kleine Abendinhalte ohne Pflicht. | M5 | kann | beziehungen_privat | Kein Hobby ändert eine Geschäftszahl; jedes ist abwählbar. |
| `lebensweg` | Lebensweg als Spätspiel | K5 | Vier Wege nach 100 Stunden, klein und spät (K5 Nr. 5). | n. 1.0 | kann | beziehungen_privat, release_tor | Jeder der 4 Wege ändert keine Golden-Vektoren der Wirtschaft; validate_privatleben 0 Fehler. |

### 3.11 Oberfläche und Bedienung (23)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `texte_tr` | Texte über Schlüssel, Deutsch und Englisch | 03, 04 | Alle Texte über tr() aus ui_texte.json; Oberfläche liest nur den Kern. | M2 | muss | handel_kern | validate_ui_texte.py: kein sichtbarer Text ohne Schlüssel und 0 fehlende englische Schlüssel. |
| `hof_ansicht` | Hofansicht mit Kopfleiste | 03, 05, ENTSCHEIDUNGEN | Verwaltungsansicht A mit Kamera, die B später erlaubt (F2); Kopfleiste füllt sich schrittweise. | M2 | muss | graubox_kanon, texte_tr | Zeit vom Spielstart bis zur ersten Handlung beträgt im Median höchstens 30 Sekunden (T2). |
| `fahrzeugakte` | Fahrzeugakte mit Historie | 03, K9 | Kontextkarte und große Akte: Befunde, Historie, Standtage, beide Ebenen. | M2 | muss | hof_ansicht | Jeder Historieneintrag des Protokolls erscheint in der Akte; Test vergleicht Anzahl 1:1. |
| `boerse_ui` | Einkaufsbörse und Anzeigenliste | 03, K9 | Liste mit Preislabel, Grenzpreis und Quelle; drei Angebote am ersten Morgen. | M2 | muss | texte_tr, angebote | Im Spieltest öffnen mindestens 4 von 5 Testern ohne Hilfe ein Angebot vor Minute 1:30. |
| `besichtigung_ui` | Besichtigung und Prüfung | 03, K9 | Baugruppenliste mit Befund, Hinweis an den Reifen im Einstieg. | M2 | muss | boerse_ui, sichtpruefung | Im Spieltest finden mindestens 4 von 5 Testern den Reifenhinweis ohne Hilfe. |
| `werkstattzettel_ui` | Werkstattzettel | 03, K10 | Auftrag mit Teilequalität, Kosten und Dauer vorher, ein Klick. | M2 | muss | werkstattauftrag, texte_tr | Kosten und Dauer stehen vor dem Bestätigen im Bild; Test: angezeigte gleich gebuchte Werte. |
| `auszeichnen_ui` | Auszeichnen mit zwei Ebenen | 03, VORGABEN | Handelsspanne und Bleibt-übrig nebeneinander, Marktspanne als Band (V8). | M2 | muss | auszeichnen, texte_tr | Beide Zahlen stehen gleichzeitig im Bild; Test: angezeigte Werte gleich den Kernwerten der Musterrechnung (2.700 und rund 180 Euro). |
| `verhandlung_ui` | Verhandlungsbildschirm | 03, K2 | Stimmung als Wort, Belege als Argumente, Zugaben, Inzahlungnahme, Zurücklesen; kein Schieberegler. | M2 | muss | verhandlung_kern, inzahlungnahme, texte_tr | Die Inzahlungnahme als neue Entscheidungsart erscheint im Median vor Spielminute 12 (T2). |
| `abendabschluss_ui` | Abendabschluss | 03, K3, VORGABEN | Fünf Zahlen mit Ursache, Betriebsbilanz nach allen Kosten, Kasse in sieben Tagen. | M2 | muss | abrechnung, texte_tr | Jede der 5 Zahlen hat eine anklickbare Ursache; Test: Summen gleich den Kernwerten. |
| `onboarding` | Geführter Einstieg 15 Minuten | 03, K6 | Minutenplan 03 Abschnitt 12: Gretas Zettel, drei Angebote, Reifen, Gespräch, Kauf, Reparatur, zwei Ebenen, Kunde, Inzahlungnahme in Minute 11, Abend. | M2 | muss | boerse_ui, besichtigung_ui, werkstattzettel_ui, auszeichnen_ui, verhandlung_ui, zeitraffer, abendvorschau, zielstapel, abendentscheidung, fahrzeugakte | Mindestens 4 von 5 Fremden schließen den ersten Spieltag ohne Hilfe ab; neue Entscheidungsart im Median vor Minute 12. |
| `hauptmenue` | Hauptmenü und Spielstandauswahl | 03, 04 | Neues Spiel, Fortsetzen, Laden, Einstellungen; kein Logo-Zwang. | M2 | muss | spielstand, texte_tr | Vom Programmstart bis Hof beim Fortsetzen höchstens 2 Klicks und 15 Sekunden auf dem Referenzrechner. |
| `einstellungen` | Einstellungen und Komfort | 03, 05 | Bewegungsunschärfe aus (Standard), Lautstärken getrennt, Tageslänge, Schriftgröße, Tasten frei belegbar. | M2 | muss | hauptmenue | Jede Einstellung überlebt einen Neustart (Test); Bewegungsunschärfe ist bei Erststart aus. |
| `steuerung_maus` | Maus und Tastatur | 03 | Ansichten auf 1 bis 8, Kamerablicke auf Umschalt, alles frei belegbar (03 O2). | M2 | muss | hof_ansicht | Jede der 19 Ansichten der Bildschirmlandkarte ist mit einer Taste erreichbar; Belegung überlebt Neustart (Test). |
| `wiedereinstieg` | Morgenbrief und Wiedereinstiegskarte | 03, K8 | Beim Laden: was zuletzt geschah, was heute ansteht; Tag 2 beginnt mit anderer Lage. | M2 | soll | spielstand, abendvorschau | Beim Laden erscheint die Karte mit mindestens drei Zeilen aus dem Protokoll des Vortags (Test). |
| `hilfe` | Hilfe an jeder Zahl | 03 | F1 und Fragezeichen erklären jede Zahl und jede Vereinfachung (F7). | M2 | soll | texte_tr | Jede Zahl der Kopfleiste und des Abendabschlusses hat einen Hilfeschlüssel (validate_ui_texte, 0 Lücken). |
| `rueckmeldung` | Rückmeldung und Spielgefühl | 03, 05 | Kauf rollt auf den Platz, Handschlag, Geräusch zur Handlung; jede Handlung mit sichtbarer Folge. | M2 | soll | hof_ansicht | Im Spieltest T2 vergeht im Mittel keine Spanne über 30 Sekunden ohne Entscheidung (Messdatei). |
| `barrierefreiheit_basis` | Barrierefreiheit Grundstufe | 03, 05 | Schriftgröße, keine Information nur über Farbe, Bewegungsreduktion. | M2 | soll | einstellungen | Farbsehschwäche-Prüfung aus 05 meldet 0 Zustände, die nur über Farbe unterscheidbar sind. |
| `privat_ui` | Privatleben-Bildschirm | 03, K5 | Taste 8, abends Teil des Abschlusses. | M3 | muss | beziehungen_privat, wohnen | Alle Privatlebenstexte über Schlüssel; validate_ui_texte meldet 0 Lücken. |
| `hilfen_abschaltbar` | Hilfen einzeln abschaltbar | K6, K8, ENTSCHEIDUNGEN | Marktwertanzeige, Preisvorschlag und weitere Hilfen einzeln aus (F10). | M3 | soll | einstellungen, kern_spielbar | Jede Hilfe aus pacing.json hat einen eigenen Schalter; Abschalten ändert keine Golden-Vektoren. |
| `lokalisierung_en` | Englisch vollständig | 03, 06 | Alle Texte in Englisch, gegengelesen. | M4 | muss | spieltest_t4, texte_tr | tools/validate_daten.py --streng meldet 0 Fehler und 0 Warnungen. |
| `controller_deck` | Controller und Steam Deck | 03, 04 | Volle Controllerunterstützung, Deck-Bedienung, Bildschirmtastatur. | M4 | soll | oberflaeche_theme | Der erste Spieltag ist nur mit Controller spielbar; auf dem Steam Deck mindestens 30 Bilder je Sekunde. |
| `barrierefreiheit_voll` | Barrierefreiheit vollständig | 03, 05 | Kontrast, Farbsehschwäche, Bewegung, Bildschirmleser soweit Godot es trägt. | M4 | soll | barrierefreiheit_basis, oberflaeche_theme | Maschinelle Kontrast- und Farbsehprüfung aus 05 meldet für alle 19 Ansichten 0 Befunde. |
| `hof_zu_fuss` | Hof zu Fuß (Perspektive B) | ENTSCHEIDUNGEN, 05 | Nur wenn F2 es verlangt; Kamera und Modelle sind dafür vorbereitet. | n. 1.0 | kann | optik_slice, release_tor | Erst nach Entscheidung F2 festzulegen; Vorbedingung: Hofansicht zu Fuß mit mindestens 60 Bildern je Sekunde auf GTX 1060. |

### 3.12 Welt und Fahrzeuge (4)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `fahrzeugkatalog` | Fahrzeugkatalog mit Gattung | 02, K1 | 64 Modelle der acht erfundenen Marken mit Mängelformel; Datenfeld Gattung ab M1, Inhalt nur Pkw (F9). | M1 | muss | datenlader | validate_fahrzeuge.py meldet 0 Fehler; der Kern erzeugt aus jedem der 64 Modelle ein gültiges Fahrzeug. |
| `markennamen` | Offene Markennamen klären | 02a, 02 | Valtor (Risiko hoch) und Nuvolt (mittel) umbenennen oder bestätigen. | M4 | muss | spieltest_t4 | 02a führt für alle acht Marken das Risiko niedrig oder eine bestätigte Ausnahme; fahrzeuge.json und Kanon nutzen die neuen Namen. |
| `workshop` | Mods und Workshop | 02, K8 | Offene Datendateien, Modelle nachliefern, später Workshop. | n. 1.0 | kann | release_tor | Ein Mod mit einem neuen Modell lädt ohne Codeänderung und besteht validate_fahrzeuge (0 Fehler). |
| `weitere_gattungen` | Weitere Fahrzeuggattungen | 02, ENTSCHEIDUNGEN | Motorräder, Transporterflotten, Oldtimer als eigene Gattung (F9); Datenfeld existiert ab M1. | n. 1.0 | kann | fahrzeugkatalog, release_tor | Eine zweite Gattung lädt mit 0 Fehlern in validate_fahrzeuge, alte Spielstände laden mit 0 Migrationsfehlern. |

### 3.13 Kunst und Ton (12)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `fahrzeug_backen` | Fahrzeuge zu einem Mesh backen | 04, 05 | Loft-Karosserie zu einem Mesh, gemeinsame Materialien, Messmodus. | M2 | muss | graubox_kanon | Die Hofübersicht mit 25 Fahrzeugen braucht höchstens 600 Draw Calls. |
| `stil_platzhalter` | Platzhalter-Stil Modellhof | 05, ENTSCHEIDUNGEN | Richtung A aus 05 als Graubox-Stil: Palette, Licht, lesbare Silhouetten (F13). | M2 | soll | hof_ansicht | Kontrastprüfung aus 05 Abschnitt 13 meldet 0 Paare unter 4,5 zu 1 für Text auf Flächen. |
| `optik_slice` | Vertical-Slice-Optik | 05, ENTSCHEIDUNGEN | Stil Modellhof endgültig (F13): Karosserien Loft plus Teile, Hof, Licht, Oberflächen-Theme. | M4 | muss | spieltest_t4, fahrzeug_backen | Alle Assets der Asset-Liste M1 bis M4 aus 05 Abschnitt 16 haben Herkunft und Lizenz (validate_assets, 0 Fehler). |
| `fahrzeug_hybrid` | Karosserien Loft plus Teile | 05 | Detailstufen, Lackfarben, modulare Teile je Bauform. | M4 | muss | optik_slice | Jede Bauform des Kanons hat ein Modell in drei Detailstufen; 25 Fahrzeuge bleiben unter 600 Draw Calls. |
| `hof_baukasten` | Hof als Modulbaukasten | 05, K10 | Jede Ausbaustufe verändert den Hof sichtbar; Gebäude aus Wand- und Dachbaukasten. | M4 | muss | optik_slice, ausbau | Jede der 40 Ausbaustufen hat eine sichtbare Änderung (Bildmodus-Vergleich, 40 von 40). |
| `oberflaeche_theme` | Oberflächen-Theme | 05, 03 | Einheitliches Theme für alle Bildschirme der Landkarte. | M4 | muss | optik_slice | Alle 19 Ansichten der Bildschirmlandkarte nutzen das Theme; Kontrastprüfung 0 Befunde. |
| `ton` | Ton und Rückmeldegeräusche | 05 | Umgebung je Tages- und Jahreszeit, Rückmeldegeräusche, Werkstatt, wortlose Kundenlaute; keine Vertonung. | M4 | muss | optik_slice | Jede Ton-Datei steht in der Lizenzliste mit Herkunft; 0 Dateien ohne Lizenz (validate_assets). |
| `kapselbilder` | Kapselbilder und Store-Material | 05, 06 | Kapselbilder in allen Pflichtmaßen, 5 Screenshots, Trailer. | M4 | muss | optik_slice | Steamworks meldet 0 fehlende Pflichtbilder für die Store-Seite. |
| `abnutzung` | Abnutzung sichtbar | 05, K1 | Schichten für Schmutz, Rost, Kratzer je Zustandsstufe, lesbar. | M4 | soll | fahrzeug_hybrid | Im Spieltest T5 ordnen mindestens 8 von 10 Testern fünf Fahrzeuge nach Optikzustand richtig. |
| `figuren` | Figuren und Kunden | 05, 01 | Brustbilder mit Haltung je Stimmung; Grundkörper mit geprüfter Lizenz. | M4 | soll | optik_slice | Jeder der 16 Kundentypen hat ein Brustbild mit mindestens drei Haltungen. |
| `licht_jahreszeit` | Licht und Jahreszeiten | 05, K1 | Licht je Tageszeit, Jahreszeit folgt dem Kalender ohne Regelwirkung. | M4 | soll | optik_slice, winterlager_regel | Vier Lichtzustände je Tag und vier Jahreszeiten sind im Bildmodus abrufbar; 60 Bilder je Sekunde bleiben. |
| `musik` | Musik | 05, ENTSCHEIDUNGEN | Eigene, Stock- oder Auftragsmusik nach Lizenzweg (05 O3). | M4 | soll | ton | Jedes Musikstück hat einen schriftlichen Lizenznachweis für kommerzielle Nutzung und Steam. |

### 3.14 Steam und Veröffentlichung (11)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `spielname` | Spielname festlegen | 06, 01a, ENTSCHEIDUNGEN | Drei Vorschläge mit Prüfung bei DPMA, EUIPO und Steam-Suche (F14). | M4 | muss | spieltest_t4 | Der gewählte Name hat in der dokumentierten Suche 0 identische Treffer in Klasse 9 und 41 und auf Steam. |
| `steam_erfolge` | Steam-Erfolge anbinden | K3, 04, 06 | Erfolge aus dem Erfolgsbuch spiegeln, Nachtragen beim Laden, Fortschritt nur bei Stufenwechsel. | M4 | muss | erfolge_kern, steamworks | Beim Laden fehlende Steam-Erfolge werden zu 100 Prozent nachgetragen. |
| `steam_cloud` | Steam Cloud | 04, 06 | Auto-Cloud auf den stabilen Spielstandordner. | M4 | muss | spielstand, steamworks | Ein Spielstand von Rechner A lädt auf Rechner B mit gleicher Prüfsumme (Test mit Testkonto). |
| `steamworks` | Steamworks einrichten | 06 | Konto, Steuer- und Bankangaben, App-Gebühr [KOSTENPFLICHTIG, 100 US-Dollar laut 06], Inhaltsfragebogen, GodotSteam. | M4 | muss | spielname | Die App-ID existiert, ein Testbuild lädt über Steam auf einem Testkonto. |
| `recht` | Impressum, Datenschutz, KI-Angabe | 06, 05 | Impressum, Datenschutzhinweis, KI-Kennzeichnung nach Steam-Fragebogen; kein Rechtsrat, fachlich prüfen lassen. | M4 | muss | steamworks | Alle Punkte aus 06 Abschnitt 10 sind als erledigt oder als bewusst offen mit Grund dokumentiert. |
| `store_seite` | Store-Seite de und en | 06 | Beschreibung, Bilder, Trailer, KI-Angabe; Wunschlisten-Test. | M4 | muss | kapselbilder, recht, steamworks | Nach mindestens 6 Wochen öffentlicher Store-Seite stehen mindestens 1.500 Wunschlisten. |
| `marketing` | Marketing ohne Budget | 06 | Entwicklertagebuch, Kurzvideos, Community-Konten, Presseliste. | M4 | soll | store_seite | Bis Ende M4 sind mindestens 6 Entwicklertagebuch-Einträge veröffentlicht (Platzhalter aus 06 Abschnitt 8). |
| `demo` | Demo als eigene App | 06, ENTSCHEIDUNGEN | Erster Spieltag plus Tag 2 bis 3, Spielstand ins Vollspiel übernehmbar (F16: Demo statt Early Access). | M5 | muss | store_seite, kern_spielbar, steam_cloud | Die Demo wird im Median mindestens 25 Minuten gespielt; ein Demo-Spielstand lädt im Vollspiel mit 0 Fehlern. |
| `nextfest` | Steam Next Fest | 06 | Anmeldung, Livestream, Demo-Update, Ankündigungen. | M5 | soll | demo | Während des Next Fest kommen mindestens 3.000 Wunschlisten hinzu. |
| `release_review` | Build-Review und Preis | 06, ENTSCHEIDUNGEN | Review bei Valve, Preis (F15 Platzhalter 19,99 Euro), Launch-Rabatt, Pressekeys. | M6 | muss | release_tor | Valve gibt den Build frei; der Preis ist in Steamworks gesetzt und in 06 dokumentiert. |
| `launchwoche` | Launchwoche und Korrekturen | 06 | Zwei Wochen Korrekturen, Antworten auf Rezensionen. | M6 | muss | release_review | Nach 30 Tagen sind mindestens 80 Prozent der Steam-Rezensionen positiv; Rückerstattungsquote höchstens 10 Prozent. |

### 3.15 Tests und Qualität (19)

| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |
|---|---|---|---|---|---|---|---|
| `testlaeufer` | Godot-Testläufer | 04 | Eigener Läufer für tests/test_*.gd, headless, Exit-Code 0 oder 1. | M1 | muss | godot_47 | godot --headless -s tests/laeufer.gd endet von selbst; ein absichtlich falscher Test ergibt Exit-Code 1. |
| `kernreinheit` | Kernreinheitsprüfung | 04 | tools/pruefe_kernreinheit.py sucht in godot/kern/ nach randi, Time, Autoload- und Knotenzugriffen. | M1 | muss | testlaeufer | Ein eingebautes randi() wird gefunden; im echten Kern meldet das Skript 0 verbotene Aufrufe. |
| `golden_wirtschaft` | Golden-Vektoren der Wirtschaft | 04, 06 | tools/erzeuge_golden.py schreibt die Fälle, kalkulation.gd wird reine Anzeige (G4 bis G6). | M1 | muss | wertformel, zustand_bauteile, steuer, kostenmodell, zufallsstrom, winterlager_regel | Alle Golden-Vektoren einschließlich der V8-Musterrechnung stimmen in Python und Godot auf den Cent. |
| `replays` | Drei Pflicht-Replays | 04, 06 | Erste Woche nach Onboarding, Pleite mit Vorwarnung, 100 Tage Bot-Händler. | M1 | muss | verhandlung_kern, inzahlungnahme, serialisierung, liquiditaet | Die drei Replays ergeben in Python und Godot dieselbe SHA-256-Prüfsumme. |
| `bots` | Balance-Bots | 06, K1, K2 | Ehrlich, Betrüger, Schnellverkäufer, Lagerhalter, untätig; 100 Markttage, viele Seeds. | M1 | muss | grauzone_kern, replays | Untätiger Bot verliert Geld, ehrlicher Bot liegt in den V8-Bändern, Betrugs-Bot mindestens 5 Prozent darunter (je 50 Seeds). |
| `textmodus` | Textmodus für Tester | 06, K6 | tools/spiele_text.py: ein Spieltag im Terminal auf der Python-Referenz, Wochen vor den Bildschirmen. | M1 | muss | verhandlung_kern | Ein Tester spielt Tag 1 im Terminal ohne Absturz durch; jede Eingabe erzeugt eine sichtbare Folge. |
| `spieltest_t1` | Spieltest T1 im Textmodus | 06, VORGABEN | Fünf Tester, 20 Minuten Textmodus, Frage nach den zwei Ebenen. | M1 | muss | textmodus | Mindestens 4 von 5 Testern erklären nach 20 Minuten Rohertrag und Bleibt-übrig richtig. |
| `spieltest_t2` | Spieltests T2 und T3 | 06 | Je fünf Fremde, Änderungen nach RITE, nervt-Marker (F1). | M2 | muss | onboarding, hauptmenue, fahrzeug_backen, einstellungen, steuerung_maus | In den ersten 30 Minuten setzen Tester im Mittel höchstens 2 nervt-Marker. |
| `kern_spielbar` | Spielbarer Kern abgenommen | 06, KONZEPT | Abnahme von M2: ein Spieltag mit Kaufen, Reparieren, Verhandeln, Verkaufen, Abend; die genaue Einleitung. | M2 | muss | spieltest_t2 | Alle sieben Abnahmekriterien von M2 in meilensteine.json sind erfüllt und im Testbericht belegt. |
| `lasttest` | Lasttest drei Spieljahre | 04 | 200 Fahrzeuge, Protokollgröße, Tagesabschlussdauer. | M3 | muss | migration, abschluesse | Ein Tagesabschluss im Lasttest mit 200 Fahrzeugen dauert höchstens 50 Millisekunden. |
| `balance_alle` | Balance-Bots über alle Systeme | 06, K6 | Bots mit Personal, Ausbau, Quests und Privatleben. | M3 | muss | bots, deckungsrechnung, reklamation, quests_akt_1_3, erholung | Ein Bot ohne Handlung verliert über 100 Markttage Geld; ehrlicher Bot bleibt in allen Rängen in den V8-Bändern. |
| `spieltest_t4` | Spieltest T4 | 06 | Acht bis zehn Fremde je zwei Stunden. | M3 | muss | balance_alle, freischaltungen, erfolge_kern, privat_ui, delegation, auktion | Mindestens 7 von 10 Testern erreichen in 2 Stunden alle vier Punkte aus R5 Abschnitt 3.2; mindestens 69 Prozent erreichen den ersten Tagesabschluss. |
| `leistung` | Leistungsmessung | 04, 06 | Referenzrechner GTX 1060 und Steam Deck, Messmodus. | M4 | muss | optik_slice | Die Hofübersicht läuft auf GTX 1060 bei 1080p mit mindestens 60 Bildern je Sekunde. |
| `spieltest_t5` | Spieltest T5 Mehrtagestest | 06 | Zehn Fremde, mehrere Tage. | M4 | muss | optik_slice, lokalisierung_en | Mindestens 6 von 10 Testern spielen an einem zweiten Tag freiwillig weiter. |
| `absturzmeldung` | Absturzmeldung beim Neustart | 04, 06 | Lokaler Bericht, Versand nur nach Rückfrage. | M5 | muss | demo | Die gemessene Absturzrate liegt unter 1 Absturz je 20 Spielstunden. |
| `feedback` | Rückmeldungen einarbeiten | 06 | Demo und Next Fest auswerten, Fehler beheben. | M5 | muss | demo | Es gibt 0 offene Fehler der Schwere Absturz oder Spielstandverlust. |
| `balance_runde` | Balance-Runde mit Demo-Daten | 06, K1 | Bots und Demo-Daten gegen V8 und Haltekurven. | M5 | muss | feedback, balance_alle | Ehrlicher Bot bleibt in den V8-Bändern; Quoten der ersten zehn Erfolge mit derselben Methode wie R7 nachgerechnet. |
| `telemetrie_lokal` | Lokale Messdatei mit Opt-in | 06, K8, ENTSCHEIDUNGEN | Nichts verlässt den Rechner ohne getrenntes Opt-in (F17); kein Fremd-SDK. | M5 | soll | demo | Ohne Opt-in öffnet das Spiel 0 Netzverbindungen außer Steam (Netzprotokoll im Test). |
| `release_tor` | Release-Tor | 06, 04 | Alle Tests, Migration über Demo- und Beta-Stände, Lokalisierung streng. | M6 | muss | balance_runde, quartalsziele, erfolge_kern | Alle automatischen Tests in Python und Godot laufen mit 0 Fehlschlägen; jeder eingefrorene Demo- und Beta-Stand lädt mit 0 Fehlern. |

---

## 4. Der kritische Pfad zum ersten spielbaren Kern

**Ziel** ist `kern_spielbar`: alle sieben Abnahmekriterien von M2 erfüllt. Der Pfad ist die längste Abhängigkeitskette dorthin (nach Zahl der Glieder, maschinell nachgerechnet). Er sagt nicht, was am längsten dauert, sondern was **nacheinander** geschehen muss; alles andere lässt sich daneben bauen.

| Nr | Funktion | M | Stand heute | Was man danach sehen oder ausführen kann |
|---|---|---|---|---|
| 1 | `godot_47` | M1 | Graubox läuft unter 4.7.2 ohne Fehler (05, 06) | FERTIG-Zeile des Bildmodus unter 4.7.2 |
| 2 | `testlaeufer` | M1 | fehlt | `godot --headless` mit Exit-Code |
| 3 | `kernreinheit` | M1 | fehlt | Prüfskript findet ein eingebautes `randi()` |
| 4 | `kalender` | M1 | fehlt (Graubox kennt nur Tage) | Tag 1 Morgen bis Tag 2, 56 Markttage = 8 Spieltage |
| 5 | `standkosten` | M1 | Python-Referenz, wartet auf V8 | 56 × 25 € = 1.400 € als Golden-Vektor |
| 6 | `kostenmodell` | M1 | Python-Referenz, wartet auf V8 | Musterrechnung endet bei rund 180 € |
| 7 | `golden_wirtschaft` | M1 | fehlt | alle Fälle auf den Cent, `kalkulation.gd` nur noch Anzeige |
| 8 | `auszeichnen` | M1 | fehlt im Kern | beide Ebenen als getrennte Kernwerte |
| 9 | `abrechnung` | M1 | fehlt | Invariante Buchungen = Kassenänderung |
| 10 | `handel_kern` | M1 | fehlt | ein Tag aus Befehlen, gleiche Prüfsumme in Python und Godot |
| 11 | `texte_tr` | M2 | Sprachdatei vorhanden (291 Texte), Oberfläche liest sie nicht | 0 Texte ohne Schlüssel |
| 12 | `boerse_ui` | M2 | fehlt | drei Angebote am ersten Morgen |
| 13 | `besichtigung_ui` | M2 | fehlt | Reifenhinweis wird gefunden |
| 14 | `onboarding` | M2 | fehlt – das ist die „genaue Einleitung“, die der Inhaber vermisst | Minutenplan 03 §12 läuft ab |
| 15 | `spieltest_t2` | M2 | – | fünf Fremde, nervt-Marker gezählt |
| 16 | `kern_spielbar` | M2 | – | Abnahme M2 |

**Gleich lang und deshalb ebenso kritisch** ist der Strang über das Gespräch: `handel_kern` → `verhandlung_kern` → `inzahlungnahme` → `verhandlung_ui` → `onboarding`. Verzögert sich das Verkaufsgespräch um eine Woche, verschiebt sich der spielbare Kern um eine Woche, auch wenn die Börse fertig ist.

**Der Startpunkt, der nicht auf dem Pfad liegt und ihn trotzdem hält:** `v8_kalibrierung` hat keinen Vorgänger, aber `standkosten`, `wertformel` und `golden_wirtschaft` hängen an ihr. Solange Befund 1 offen ist, darf kein Golden-Vektor eingefroren werden – sonst friert man falsche Margen ein und muss nach `CLAUDE.md` Regel 3 eine neue Regelversion aufmachen. **Vorschlag: Kalibrierung und Winterlager-Regel als Erstes, parallel zu Schritt 1 bis 4.** Beides ist Python-Arbeit und braucht kein Godot.

**Nebenstränge, die bis Schritt 14 fertig sein müssen**, aber keinen Pfad verlängern: `fahrzeug_backen` (600 Draw Calls), `spielstand` (100 Abbrüche, 0 Verluste), `hauptmenue`, `einstellungen`, `steuerung_maus`, `zeitraffer`, `zielstapel`, `abendvorschau`, `abendentscheidung`, `werkstattzettel_ui`, `auszeichnen_ui`, `fahrzeugakte`.

**Was der Inhaber zum ersten Mal wann in der Hand hat:**
- nach `textmodus` (M1, vor Schritt 11): einen ganzen Spieltag im Terminal – Kaufen, Reparieren, Verhandeln mit Einwand und Beleg, Inzahlungnahme, Abend mit zwei Ebenen. Hier lässt sich die Frage „Charakter oder Aufbau“ zum ersten Mal am lebenden Objekt beantworten.
- nach Schritt 14: die Einleitung im Bild, so wie 06 §4.3 sie beschreibt.

**Was bewusst nicht vor dem Kern gebaut wird** (06 §4.4, hier als Funktionen): `mitarbeiter`, `ausbau` (außer dem einen Schritt an Tag 2), `wohnen`, `beziehungen_privat`, `quests_akt_1_3`, `erfolgsbuch`, `steam_erfolge`, `optik_slice`, `musik`.

---

## 5. Widersprüche zwischen den Kapiteln

Jede Zeile ist gemeldet, nicht entschieden. Der Vorschlag ist der Weg, den der Katalog bis zu einer Antwort annimmt; er ist in `daten/funktionen.json` → `widersprueche` mit den betroffenen Funktionen verknüpft. „blockiert“ nennt den Meilenstein, vor dessen Abnahme die Frage geklärt sein muss. W1, W3, W4 und W5 sind die in der Aufgabe genannten, W14 und W15 sind durch diesen Katalog neu sichtbar geworden.

| Nr | Kapitel | Widerspruch | Vorschlag zur Auflösung | blockiert |
|---|---|---|---|---|
| W1 `margen_v8` | K1 ↔ VORGABEN | Die Simulation ergibt 29,5 Prozent Handelsspanne, 14,1 Prozent Rohertrag und 3,32 Prozent Umsatzrendite; V8 verlangt rund 10 Prozent Spanne (10 bis 18) und rund 1 Prozent Rendite. | V8 gilt. Kalibrierung als erstes M1-Paket vor allen Golden-Vektoren; K2, K6, K8, K10 rechnen bis dahin mit V8 statt mit fortschritt_referenz. | M1 |
| W2 `winterlager` | K1 ↔ K6 | Die Saison läuft im Kalender, Standkosten laufen in Marktzeit; Saisonarbitrage trägt ohne Sonderregel nicht. K1 schlägt winterlager() vor, K6 und K8 sparen Saisonszenarien aus. | K1-Regel winterlager() (Kosten in Spielzeit, Mindestdauer, knappe Plätze) als Standard übernehmen und im Paket ap_v8_kalibrierung mit einem Golden-Vektor festschreiben; Saisonszenarien danach. | M1 |
| W3 `erstes_kapitel` | K4 ↔ K3 | K3 beschreibt Kapitel 1 als den ersten Monat überstehen, K4 schließt Akt 1 nach der ersten Spielwoche ab. | K4 gilt (erste Woche); K3-Text von kapitel_eins anpassen; Zeitpunktklasse Stunde 1 bis 3 bleibt passend. | M3 |
| W4 `kasse_weltbibel` | 01 ↔ K1 | Die Weltbibel nennt 9.500 Euro Kasse und 38.000 Euro Kredit; K1 rechnet auf dem Hinterhof mit 18.000 Euro Eigenkapital; 03 zeigt im Entwurf 8.400 Euro. | K1 ist verbindlich; Startwerte nur in preismodell.json; die Erzählung nennt keine Kassenzahl (K4 so aufgelöst), Weltbibel-Zahl als veraltet kennzeichnen. | M1 |
| W5 `steam_grenze` | K3 ↔ K5 | K3 hat 96 Erfolge im Steam-Hauptset, K5 bringt 24 weitere; zusammen 120 über der Grenze von 100 vor der Valve-Prüfung. Zwölf Meta-Erfolge statt einem ergäben 108 allein in K3. | Alle 120 im Erfolgsbuch; vier K5-Erfolge ins Steam-Hauptset (genau 100), die übrigen 20 nur im Spiel oder nach Valve-Prüfung; ein Meta-Erfolg. Prüfskript zählt das Hauptset über alle Dateien. | M4 |
| W6 `erster_aufstieg` | K1 ↔ K6 | K1 17.1 braucht 174 Spieltage bis Kleinhändler (Eigenkapitalziel, zu hohe Margen), K3 und K6 planen 30 Spieltage über drei Nachweise. | Aufstieg über Nachweise wie K3 9.1; K1 fortschritt_referenz nach der V8-Kalibrierung neu rechnen; Abnahme im Bot-Lauf Spieltag 25 bis 40. | M3 |
| W7 `zeitpunktklassen` | K3 ↔ K6 | Die Zeitpunktklassen in erfolge.json setzen den ersten Spielmonat auf Stunde 1 bis 3 und das erste Jahr auf Stunde 10 bis 30; nach K6 endet der Monat bei 4,3 und das Jahr bei 51 Stunden. | Zeitpunktklassen aus pacing.json ableiten statt sie fest zu schreiben; validate_erfolge rechnet gegen die K6-Uhr. | M3 |
| W8 `nicht_mehr_allein` | K3 ↔ K10 | Erfolg nicht_mehr_allein liegt in Stunde 1 bis 3, Festanstellung gibt es erst ab Kleinhändler (Stunde 4,7). | Zeitklasse auf Stunde 3 bis 10 setzen; Aushilfe zählt nicht. | M3 |
| W9 `zweites_geschaeftsjahr` | K3 ↔ K6 | zweites_geschaeftsjahr steht bei Stunde 30 bis 60, ist nach der K6-Uhr frühestens bei Stunde 102 erreichbar. | Zeitklasse Spätspiel (ab 100 Stunden) oder Bedingung auf erstes Geschäftsjahr ändern; Entscheidung in K3. | M5 |
| W10 `zweigbetrieb_rang` | K10 ↔ K3 | Zweigbetrieb ab Spezialist (K10, K1) gegen ab Haus mit Namen (K3 9.1). | Ab Spezialist wie K6 plant; K3 9.1 nachziehen. | M6 |
| W11 `erste_auktion` | 03 ↔ K9 | Der Minutenplan kündigt für Tag 2 die Händlerauktion an; K9 öffnet die Händlerauktion erst ab Kleinhändler. | An Tag 2 die Behördenversteigerung (K6); Schlüssel und Text in 03 anpassen. | M2 |
| W12 `akt4_rang` | K4 ↔ K9 | Akt 4 hat rang_min hinterhof, braucht aber die Händlerauktion (K9: ab Kleinhändler). | Im Plan kommt der Rang vor Akt 4; fehlt er, öffnet Matthias Küll eine Gastkarte nur für diesen Termin. | M5 |
| W13 `tageslaenge` | 03 ↔ ENTSCHEIDUNGEN | F4 nennt einen Regler von 5 bis 20 Minuten je Spieltag, Kanon und 03 nennen 3 bis 30. | Regler 3 bis 30, Standard 10 wie 03; endgültig mit F4 beim Inhaber. | M1 |
| W14 `ausbau_m2` | 03 ↔ 06 | 03 und K6 verlangen einen bezahlbaren ersten Ausbauschritt an Tag 2; 06 schiebt Ausbau ganz nach M3. | M2 enthält genau einen festen Ausbauschritt (fn_ausbau_erster_schritt, Soll); der volle Ausbau bleibt in M3. | M2 |
| W15 `privat_m2` | 03 ↔ 06 | Der Minutenplan enthält in Minute 13 eine Privatentscheidung am Abend; 06 nimmt Privatleben aus dem spielbaren Kern. | M2 baut nur die einfache Abendentscheidung ohne Personen und Wohnung; das Minimalmodell folgt in M3. | M2 |
| W16 `deckungsbeitrag` | K10 ↔ K1 | Mit dem oberen Rand von 4,0 Prozent Deckungsbeitrag tragen sich Hinterhof und Fachhändler nicht, obwohl fortschritt_referenz Gewinn zeigt; das Grundgerüst rechnet 671 Euro (6,6 Prozent), V8 rund 320 Euro (1,8 Prozent). | Nach der V8-Kalibrierung genau eine Quelle (preismodell.json kennzahlen); fortschritt_referenz und die Graubox lesen sie. | M1 |
| W17 `begriffe_ebenen` | 03 ↔ VORGABEN | V8 schreibt Rohertrag (Handelsspanne); Kanon und K1 trennen beide Begriffe; das Grundgerüst nennt 17,8 Prozent Rohertrag und 6,6 Prozent Deckungsbeitrag. | In der Oberfläche genau zwei Wörter: Handelsspanne (Ebene 1) und Bleibt übrig (Ebene 2); Rohertrag nur im Hilfetext; Graubox umbenennen. | M2 |
| W18 `mechanikerlohn` | K10 ↔ K1 | K1 setzt 3.100 Euro je Marktmonat, der Tarif aus R2 ergäbe 3.340 bis 4.008 Euro; die Stufe nachbau fehlt in K1, vier Kostenposten (UVV, Entsorgung, Wasser, Teilelager) ebenso. | In der V8-Kalibrierung nachtragen; bis dahin unterer Tarifrand 3.340 Euro als Platzhalter. | M1 |
| W19 `zweite_buehne` | K10 ↔ K1 | In fortschritt_referenz hat Rang 3 zwei Bühnen und einen Mechaniker; nach K10 bringt die unbesetzte zweite Bühne fast nichts. | Zweite Bühne erst mit zweitem Mechaniker in fortschritt_referenz; Wert 20 Prozent bleibt. | M3 |
| W20 `sammlung_kosten` | K8 ↔ K3 | Mit V8-Zahlen kostet ein Schaustück 5,5 statt 2,6 Verkäufe Deckungsbeitrag je Spielmonat. | Sockelsatz bleibt, die Anzeige zeigt den echten Preis; Sammeln ist Spätspielthema (K8-Standard). | M3 |
| W21 `figurenachse` | K4 ↔ K5 | K4 führt Figurenachsen als Zahlen (von, nach), K5 Beziehungsstufen als Szenen; bei denselben Personen zwei Quellen. | Getrennt halten: K4-Achse ist Vertrauen in der Kampagne, K5-Stufe das Private; gemeinsame Personen bekommen eine gemeinsame Quelle im Kanon, wenn beides dieselbe Beziehung sein soll. | M3 |
| W22 `tarek_fernkauf` | 01 ↔ K4 | Die Weltbibel lässt Tarek den günstigsten Fernkauf bringen; das verletzt die Leitplanke, dass Privatleben keinen Preisvorteil gibt. | Wie K4: Tarek bringt Erreichbarkeit zum normalen Tarif; Weltbibel-Text anpassen. | M3 |
| W23 `hof_flaeche` | K10 ↔ 04 | In godot/daten/hof.json ragen drei Gebäude 1,5 Meter über die Grundstückstiefe, Werkstattplätze beginnen vor der Halle; 31 statt 44 Verkaufsplätze. | Beim Angleichen der Graubox (ap_graubox_kanon) Maße korrigieren und das Nachbargrundstück als Ausbaustufe anlegen. | M1 |
| W24 `landkarte_04a` | K8 ↔ 04a | sog.json steht in der LANDKARTE von validate_daten.py, aber nicht in 04a (K8 17.1); der Test test_jede_landkartendatei_steht_in_04a schlägt deshalb fehl. funktionen.json ist in beiden schon als geplant geführt. | 04a um eine Zeile für daten/sog.json ergänzen und funktionen.json von geplant auf vorhanden setzen (Aufgabe für 04a, nicht K7). | M1 |
| W25 `godot_version` | 05 ↔ 04 | README des Grundgerüsts nennt Godot 4.5, geprüft wurde mit 4.7.2. | README im Paket ap_godot_47 angleichen. | M1 |
| W26 `sonntag` | K6 ↔ 00 | K6 macht den Kanon-Ruhetag zum Vier-Minuten-Tag mit Wochenabschluss; im Kanon ist der Sonntag nur Ruhetag. | K6-Festlegung als Standard, abschaltbar; Kanon-Beschreibung ergänzen. | M3 |
| W27 `wochenlage` | K8 ↔ K3 | K3 11.2 hebt die Wochenlage nach Kalenderwoche hervor, K8 bewertet das als Grenzfall (Echtzeitbezug). | Alle Lagen von Anfang an wählbar, Kalenderwoche nur Vorschlag, nichts verfällt; ohne Zustimmung des Inhabers entfällt die Hervorhebung. | M6 |
| W28 `probefahrt` | ENTSCHEIDUNGEN ↔ K9 | F3-Standard nennt eine Probefahrt-Strecke, K9 baut die Probefahrt als Hinweisquelle ohne eigenes Fahren. | Beides: Hinweise immer als Text (K9), Strecke als Kann-Funktion in M4 nach F2 und F3. | M4 |

**Reihenfolge der Auflösung.** Vor M1 müssen W1, W2, W4, W13, W16, W18, W23, W24 und W25 erledigt sein; sie liegen fast alle in K1 und werden im Paket `ap_v8_kalibrierung` und `ap_graubox_kanon` gelöst. W11, W14, W15 und W17 betreffen den spielbaren Kern und sind Text- und Planänderungen, keine Rechenarbeit. Die übrigen gehören in M3 bis M6.

**Ein Muster.** Zehn der 28 Widersprüche (W1, W2, W6 bis W9, W13, W16, W19, W20) haben dieselbe Ursache: Kapitel haben mit den Simulationszahlen aus K1 gerechnet (Margen, Aufstiegstempo, Deckungsbeitrag) oder mit einer anderen Uhr als K6. Beides ist nach der V8-Kalibrierung und mit einer Uhr aus `pacing.json` aus der Welt. **Vorschlag:** Nach der Kalibrierung ein einziger Durchgang, in dem K3, K10 und K8 ihre abgeleiteten Zahlen aus `preismodell.json` und `pacing.json` lesen statt sie abzuschreiben.

---

## 6. Die Funktionen der Vorbilder (R6)

Bewertet wird gegen die direkte Konkurrenz und die bestbewerteten Nachbarn aus R6 §2, §6 bis §8. „Besser“ heißt: Wir bauen die Funktion, aber anders, mit Beleg. „Haben wir“ heißt: gleichwertig, weil es Grundausstattung ist. „Bewusst nicht“ heißt: Wir bauen es nicht oder erst nach 1.0, mit Grund.

| Funktion beim Vorbild | Vorbild | Urteil | Unser Weg | Unsere Funktionen | Beleg |
|---|---|---|---|---|---|
| Ohne Zeitdruck spielbar | TCG Card Shop Simulator | **besser** | Pause überall, Zeitraffer hält bei Entscheidungen, Härtegrad ruhig. | `zeitraffer`, `haertegrade` | R6 6.1, 7 Befund 7 |
| Schwierigkeit einstellbar | Metawork | **besser** | Regelsätze statt Zahlendreher, Hilfen einzeln. | `haertegrade`, `hilfen_abschaltbar` | R6 8 |
| Feilschen über Preisangebot | Car For Sale Simulator | **besser** | Gespräch mit Einwand, Beleg, Zugabe, Inzahlungnahme. | `verhandlung_kern`, `verhandlung_ui` | V9, R12 |
| Betrug als bequemster Weg (88,4 Prozent) | Car For Sale Simulator | **besser** | Entdeckung als Rechnung, Ehrlichkeit nie schwerer. | `grauzone_kern`, `betrugsmuster` | R6 7 Befund 6 |
| Auktion | Car For Sale Simulator, Car Dealership Simulator 2 | **besser** | Limit aus Einkaufsgrenze, KI-Händler nach Regeln. | `auktion` | R6 8 |
| Haus kaufen (buyahouse) | Car For Sale Simulator | **besser** | Wohnen mit Szenen, ohne Spielstärke. | `wohnen`, `beziehungen_privat` | R6 8, F12 |
| 57 Erfolge, 89 Prozent Zählserien | Car For Sale Simulator | **besser** | Qualitätsbedingung, keine Zählleiter. | `erfolge_kern`, `meisterschaft` | K3 1 |
| Spieltag mit 1 Spielminute je Sekunde | Car For Sale Simulator | **besser** | 10-Minuten-Tag, Marktzeit getrennt. | `kalender`, `zeitraffer` | R6 6.1 Befund 3 |
| Kaufen, aufwerten, verkaufen | House Flipper | **besser** | Steuer und Standkosten sichtbar, zwei Ebenen. | `handel_kern`, `auszeichnen_ui` | V8 |
| Personal einstellen | Car Dealership Simulator 2, Supermarket Simulator | **besser** | Fertigkeit aus Arbeitshistorie, Delegation als Fortschritt. | `fertigkeiten`, `delegation` | K10 Befund 2 |
| Lokalisierung gemischt oder fehlend | Car For Sale Simulator, Car Dealership Simulator | **besser** | Deutsch und Englisch vollständig, streng geprüft. | `texte_tr`, `lokalisierung_en` | R6 7 Befund 10 |
| Hinweis-Pop-ups statt Tutorial | Car For Sale Simulator | **besser** | Minutenplan, jede Stufe eine Entscheidung. | `onboarding` | R6 7 Befund 14 |
| Abstürze und Leistung | Genre allgemein | **besser** | Messbare Tore je Meilenstein. | `release_tor`, `leistung`, `absturzmeldung` | R6 7 Befund 1 |
| Willkürlich wirkende Preise | Car For Sale Simulator, Car Dealership Simulator 2 | **besser** | Benannte Posten, Hilfe an jeder Zahl. | `wertformel`, `zahlungsbereitschaft`, `hilfe` | R6 7 Befund 12 |
| Steam Cloud | alle Titel über 85 Prozent | **haben wir** | Notwendig, nicht hinreichend. | `steam_cloud` | R6 6.1 Befund 1 |
| Jederzeit speichern | TCG Card Shop Simulator, House Flipper 2 | **haben wir** | Generationen und Autospeichern am Abend. | `spielstand` | R6 6.1, 8 |
| Kamerakomfort, Unschärfe aus | TCG Card Shop Simulator | **haben wir** | Bewegungsunschärfe standardmäßig aus. | `einstellungen` | R6 8 |
| Volle Controllerunterstützung | PowerWash, Supermarket Simulator | **haben wir** | Soll in M4, Steam Deck mit 30 Bildern je Sekunde. | `controller_deck` | R6 6.1 |
| Aufbaukette | Gas Station Simulator | **haben wir** | Ohne Bauzeit und ohne Wartezeit. | `ausbau`, `hof_baukasten` | R9 1.3 |
| Workshop und Mods | Car Mechanic Simulator 2018/2021, House Flipper | **bewusst nicht** | Erst nach 1.0; Datenformat offen gehalten. | `workshop` | R6 6.1 Befund 5 |
| Fahrzeug-DLC-Pakete | Car For Sale Simulator | **bewusst nicht** | Große Updates kostenlos. | `release_review` | R6 4.6, F15 |
| Teile einzeln ausbauen | Car Mechanic Simulator 2021 | **bewusst nicht** | Handarbeit hält 1,8 Prozent; Auftrag als Entscheidung. | `werkstattauftrag`, `reparaturkatalog` | K10 Befund 1 |
| Waschen als Handarbeit | PowerWash Simulator, Car Detailing Simulator | **bewusst nicht** | Pakete statt Klickarbeit. | `aufbereitung` | K10 4.1 |
| Koop | Supermarket Together, Car For Sale Together | **bewusst nicht** | Vor 1.0 nicht; Entscheidung nach M4. | `mehrspieler` | R6 8, F8 |
| Bestenlisten | Motorcycle For Sale Simulator | **bewusst nicht** | Nur freiwillige Wochenlage als Perzentil. | `wochenlage` | K8 13 |
| Freies Fahren | My Summer Car, Motor Town | **bewusst nicht** | Höchstens kurze Strecke als Kann. | `probefahrt_strecke` | F3 |
| Early Access mit 1.0-Bruch | Car For Sale Simulator | **bewusst nicht** | Demo statt Early Access. | `demo` | R6 4.2, F16 |
| Querbewerbung im Spielkanal | Car Trader Simulator, Car For Sale Simulator | **bewusst nicht** | Kanäle nur für dieses Spiel. | `marketing` | R6 7 Befund 11 |

**Zwei ehrliche Einschränkungen.** (1) R6 §8 konnte keine Rezensionstexte auswerten; „vermisst“ ist dort abgeleitet, Belegstärke mittel bis schwach. Ein „besser“ ist deshalb eine Absicht, bis es mit derselben Methode wie R7 nach Release gemessen ist. (2) Einige der bestbewerteten Nachbarn (*PowerWash Simulator*, *Car Mechanic Simulator 2021*) leben gerade von der Handarbeit, die wir „bewusst nicht“ bauen. Das ist eine Wette auf einen anderen Reiz – Entscheidung statt Tätigkeit –, gestützt durch K10 Befund 1 (Handarbeit hält 1,8 %), aber nicht bewiesen.

---

## 7. Entscheidungen des Inhabers, nach blockiertem Meilenstein

Jede Zeile hat einen Standard, der ohne Antwort gebaut wird (konfigurierbar, jederzeit änderbar). Die Spalte „Funktionen“ zeigt, was sich bei einer anderen Antwort ändert. Quelle sind `docs/ENTSCHEIDUNGEN-OFFEN.md` (F1 bis F17) und die offenen Punkte der Kapitel; nichts davon ist hier umentschieden.

### 7.1 Blockiert M1 (vor oder während des Regelkerns)

| Quelle | Frage | Standard ohne Antwort | Funktionen |
|---|---|---|---|
| F1 | Die zehn nervt-Marker erklären | Wiederholung und Verzögerung als Hauptursache, Maßnahmen gelten unabhängig | `onboarding`, `spieltest_t2` |
| F2 | Perspektive: Verwaltungsansicht, Hof zu Fuß, offene Welt | A mit Kamera, die B später erlaubt | `hof_ansicht`, `fahrzeug_backen`, `hof_zu_fuss` |
| F3 | Wie wichtig ist freies Fahren | Strecke überspringbar, Befund auch ohne Fahren | `pruefstufen`, `probefahrt_strecke` |
| F4 | Zeitskala eines Spieltags | 10 Minuten je Tag; Reglerbereich siehe wsp_tageslaenge | `kalender`, `standkosten` |
| F5 | Realismusgrad der Wirtschaft | Mittel, alle Parameter in JSON | `wertformel`, `v8_kalibrierung` |
| F6 | Betrug und Grauzone als Spielstil | Möglich, lohnt sich nie, Schalter Grauzone aus | `grauzone_kern`, `reputation` |
| F7 | Echte Rechtsthemen als Vereinfachung | Wirkung nachbauen, jede Vereinfachung im Hilfetext | `steuer`, `reklamation`, `hilfe` |
| F8 | Mehrspieler zum Start oder später | Einzelspieler zuerst, Koop-Entscheidung nach M4 | `mehrspieler` |
| F9 | Weitere Fahrzeugarten | Gattung als Datenfeld ab M1, nur Pkw im MVP | `fahrzeugkatalog`, `weitere_gattungen` |
| K1 12.4 | Winterlager-Regel bestätigen | winterlager() in Spielzeit, lernbar, nie dominant | `winterlager_regel` |

### 7.2 Blockiert M2 (spielbarer Kern)

| Quelle | Frage | Standard ohne Antwort | Funktionen |
|---|---|---|---|
| F10 | Schwierigkeitsgrade und Hilfen | Hilfen an, einzeln abschaltbar; Härtegrade in M3 | `einstellungen`, `hilfen_abschaltbar`, `haertegrade` |
| F13, 05 O1 | Optikstil (Platzhalter) | Stilisiert, Richtung A Modellhof | `stil_platzhalter`, `optik_slice` |
| K2-3 | Einwände im Prototyp | Drei, Katalog öffnet in Stufen | `verhandlung_kern`, `einwaende_voll` |
| 05 O4 | Hausfarbe des Hofs fest oder wählbar | Rot (akzent_hof) wie in 05; fest oder wählbar bleibt offen | `stil_platzhalter` |

### 7.3 Blockiert M3 (Tiefe)

| Quelle | Frage | Standard ohne Antwort | Funktionen |
|---|---|---|---|
| F11 | Länge der Hauptquest | Sechs Akte, Wegwahl in Akt 5, Zinsdruck statt Frist | `quests_akt_1_3`, `akte_4_6` |
| F12 | Umfang des Privatlebens | Minimalmodell, Schalter voll leicht aus, keine Romantik im MVP | `wohnen`, `beziehungen_privat`, `privat_schalter` |
| K3 16.2 | Grauzonen-Erfolge und Steam-100-Prozent | So lassen und offen sagen | `erfolge_kern` |
| K5 14.6, K4 13.7 | Testleser für belastende Szenen | offen, kann Claude nicht entscheiden | `privat_schalter` |
| K5 14.2 | Wählbare Anrede statt fester Bruder | Wählbar, drei Textvarianten | `spielfigur` |
| K9 18.4, K5 14.3 | Zeitungsanzeige und Bekanntenkreis als Quellen | Behalten | `quellen_alle` |
| K2-1 | Zug Abschlussblatt falten | Ja, mit Ruf minus 3 und höherem Rückgaberisiko | `zusatzgeschaefte` |

### 7.4 Blockiert M4 (Vertical Slice und Steam-Seite)

| Quelle | Frage | Standard ohne Antwort | Funktionen |
|---|---|---|---|
| F14 | Spielname | Drei Vorschläge zur Store-Seite | `spielname`, `store_seite` |
| F15 | Preis und DLC-Politik | Einmalkauf, Platzhalter 19,99 Euro, keine Mikrotransaktionen | `store_seite`, `release_review` |
| F16 | Early Access oder fertiges Spiel | Demo in M5, Verkauf zu 1.0 | `demo` |
| K3 16.1, K5 14.1 | 96 oder 54 Erfolge, Steam-Hauptset | 96 plus vier aus K5 im Hauptset | `steam_erfolge`, `erfolge_voll` |
| 05 O3 | Musikweg | Stock oder Auftrag, falls keine eigene Musik | `musik` |
| 06 O7 | Öffentliche Anschrift auf Steam | Ja, sonst Geschäftsadresse [KOSTENPFLICHTIG] | `recht` |
| 06 O8 | Gewerbe, Kleinunternehmerregelung | Steuerberatung vor erster Auszahlung [KOSTENPFLICHTIG] | `steamworks` |
| 02a 6 | Valtor und Nuvolt umbenennen | Umbenennen | `markennamen` |

### 7.5 Blockiert M5 und M6

| Quelle | Frage | Standard ohne Antwort | Funktionen |
|---|---|---|---|
| F17 | Telemetrie | Lokal, Opt-in getrennt | `telemetrie_lokal` |
| K4 13.3 | Hofverkauf an Nordkranz als Ende | Nicht im MVP | `enden_epilog` |
| K5 14.5 | Lebensweg bauen | Klein und spät, nicht im MVP | `lebensweg` |
| K8 17.6 | Hervorhebung der Wochenlage nach Kalenderwoche | Hervorheben, aber nichts verfällt | `wochenlage` |

**Die drei, die zuerst kommen sollten.** (1) **F2 Perspektive** – bestimmt `hof_ansicht`, `fahrzeug_backen` und das ganze Kunstbudget in M4. (2) **F1 nervt-Marker** – die einzige Information, die nur der Inhaber hat; ohne sie ist das Abnahmekriterium von `spieltest_t2` (höchstens 2 Marker) schwer zu deuten. (3) **Die Winterlager-Regel** – keine F-Frage, aber die einzige Inhaberfrage, die den kritischen Pfad direkt hält, weil sie vor dem Einfrieren der Golden-Vektoren stehen muss.

---

## 8. Was der Katalog absichtlich nicht enthält

- **Keine Funktion aus K8 Abschnitt 13** (Tageslogin mit Verfall, Serien mit Strafe, FOMO-Ereignisse, Zufallsbelohnungen, Energie, Offline-Fortschritt, Echtgeld, Rückkehrbonus, Benachrichtigungen, Spielzeit-Erfolge, Rangliste im Spielfluss, Vollständigkeitsprozent, Prestige, Zielgenerator, passive Geldquelle, Anwerben). Der Test `test_kein_pay_to_win_im_katalog` sucht nach den Kernwörtern.
- **Keine Vertonung** (05 §12): nur wortlose Laute in `ton`.
- **Keine Stadtpolitik** (zurückgestellt nach `CLAUDE.md`).
- **Kein Mehrspieler vor 1.0** (F8): `mehrspieler` ist Kann nach 1.0; der deterministische Kern (`replays`) hält den Weg offen.
- **Keine Romantik im MVP** (F12): `beziehungen_privat` hat drei Personen; eine mögliche Partnerschaft (K5 §5.5) steht nicht im Katalog, bis der Inhaber F12 anders beantwortet.
- **Keine neuen Regeln.** Wo der Katalog eine Funktion feiner schneidet als die Kapitel (etwa `ausbau_erster_schritt`, `abendentscheidung`, `kern_spielbar`), ist das eine Zerlegung bestehender Anforderungen aus 03 und 06, keine neue Regelwirkung.

---

## 9. Daten und Prüfung: was wirklich gelaufen ist

### 9.1 `daten/funktionen.json`

Blöcke: Kopf (`kapitel` K7, `version` 1, `regelversion` `autohaus_regeln_v1`, `stand`, `_hinweis`, `_status`), `meilenstein_reihenfolge`, `prioritaeten`, `katalogbereiche`, `staende`, `funktionen` (188), `kritischer_pfad`, `widersprueche` (28), `entscheidungen` (33), `vorbilder` (28). Texte in echtem UTF-8 mit Umlauten, IDs ASCII. Das Feld heißt `katalogbereich` und nicht `bereich`, weil `validate_daten.py` `bereich` als weichen Verweis auf Kanon-Ereignisbereiche liest und sonst 127 zusätzliche Warnungen meldet.

### 9.2 Was `tools/validate_funktionen.py` prüft

| Prüfung | Stufe |
|---|---|
| UTF-8 ohne BOM, LF, gültiges JSON, Kopffelder, Pflichtblöcke | FEHLER |
| Pflichtfelder jeder Funktion, gültige Werte für Meilenstein, Priorität, Bereich, Stand | FEHLER |
| ID nach Kanon-Muster, eindeutig, keine Doppelung mit Kanon samt Vorschlägen und allen anderen Datendateien | FEHLER |
| jedes genannte Kapitel existiert als Datei (`K1` und `K10` getrennt über den Bindestrich) | FEHLER |
| Abhängigkeit existiert, keine Selbst- oder Doppelnennung, keine Zyklen | FEHLER |
| keine Abhängigkeit auf einen späteren Meilenstein | FEHLER |
| Muss hängt an Kann | FEHLER |
| Muss hängt an Soll | WARNUNG |
| Muss-Funktion ohne Abnahmekriterium, mit weniger als sechs Wörtern oder ohne Zahl und Prüfwerkzeug | FEHLER |
| Soll oder Kann ohne Abnahmekriterium | HINWEIS |
| Arbeitspaket existiert in `meilensteine.json` (FEHLER) und gehört zum selben Meilenstein (WARNUNG) | FEHLER / WARNUNG |
| kritischer Pfad: endet beim Ziel, jede Kante echt, Länge gleich der längsten Kette | FEHLER |
| Widersprüche: zwei verschiedene existierende Kapitel, Beschreibung und Vorschlag nicht leer | FEHLER |
| Entscheidungen und Vorbilder: Meilenstein gültig, Verweise auf Funktionen existieren, Urteil aus `haben`, `besser`, `bewusst_nicht` | FEHLER |
| jeder Meilenstein M1 bis M6 hat eine Muss-Funktion | WARNUNG |
| jedes Kapitel in `docs/kapitel/` wird von mindestens einer Funktion genannt | HINWEIS |

### 9.3 Ergebnisse

Alle Läufe am 2026-11-28 wirklich ausgeführt, Ausgaben gekürzt, nicht geschönt.

| Befehl | Ergebnis |
|---|---|
| `python3 tools/validate_funktionen.py` | `IN ORDNUNG: 0 Fehler, 0 Warnungen, 0 Hinweise (188 Funktionen).` Kritischer Pfad mit 16 Gliedern wie in Abschnitt 4 |
| `cd tools && python3 -m unittest test_validate_funktionen` | `Ran 52 tests`, `OK` |
| `python3 tools/kanon_check.py` | `IN ORDNUNG: keine Fehler gefunden.` (dieses Kapitel legt keine Kanon-Ergänzung an) |
| `python3 tools/validate_daten.py --kurz` | `IN ORDNUNG: 0 Fehler, 52 Warnungen, 4 Hinweise (30 Dateien geprueft, 1 geplante Dateien fehlen noch).` Vorher 52 Warnungen und 5 Hinweise: `funktionen.json` ist keine fehlende geplante Datei mehr und bringt keine eigene Warnung |
| `python3 tools/validate_meilensteine.py --kurz` | `IN ORDNUNG: 0 Fehler, 0 Warnungen, 0 Hinweise.` – die neuen IDs kollidieren nicht mit den Arbeitspaketen |
| `cd tools && python3 -m unittest discover -s . -t .` | `Ran 1325 tests in 164.935s`, `FAILED (failures=1)`. Der eine Fehlschlag ist `test_validate_daten.TestLandkarteNeu.test_jede_landkartendatei_steht_in_04a`: `sog.json` fehlt in 04a. Er bestand schon vor dieser Arbeit (K8 §17 Punkt 1, hier W24) und stammt nicht aus K7; 04a zu ändern war nicht Teil dieses Auftrags |

**Zwei Korrekturen während der Arbeit.** (1) Sieben Muss-Kriterien nannten weder Zahl noch Prüfwerkzeug; das Prüfskript hat sie als nicht prüfbar abgewiesen, sie sind umformuliert. (2) Drei Muss-Funktionen hingen an Soll-Funktionen (`ausbau`, `optik_slice`, `release_tor`); die Kanten sind entfernt oder auf die Muss-Fassung umgelegt, weil eine Muss-Abnahme nicht an etwas hängen darf, das wegfallen darf.

---

## 10. Offene Punkte dieses Kapitels

1. **Der kritische Pfad zählt Glieder, nicht Wochen.** Eine Gewichtung mit den Personenwochen aus `meilensteine.json` wäre genauer, setzt aber voraus, dass jede Funktion genau einem Arbeitspaket zugeordnet ist und die Pakete feiner geschätzt werden. Vorschlag für die nächste Fassung von 06.
2. **Die Abnahmekriterien erben die Platzhalter ihrer Kapitel.** Besonders die Bot-Bänder (10 bis 18 % Rohertrag, 0,5 bis 2,0 % Rendite, Aufstieg an Tag 25 bis 40) hängen an der V8-Kalibrierung und werden danach neu gesetzt.
3. **Spieltest-Kriterien** (4 von 5, 7 von 10, 6 von 10) stammen aus 06 und R5 und sind Setzungen, keine Messungen.
4. **`stand` ist eine Momentaufnahme vom 2026-11-28.** Sie wird nicht automatisch nachgeführt; wer eine Funktion baut, setzt ihren Stand in der Datei.
5. **Widerspruch W24** (04a ohne `sog.json`) lässt den bestehenden Test zu 04a fehlschlagen; dieses Kapitel darf 04a nicht ändern.
6. **Nicht abgeglichen** sind die Asset-Liste aus 05 §16 und die Funktionen dieses Katalogs Zeile für Zeile; `optik_slice` verweist nur pauschal darauf.

---

## 11. Bezüge

`docs/INHABER-VORGABEN.md` (V1 bis V9) · `docs/KONZEPT.md` §15 · `docs/ENTSCHEIDUNGEN-OFFEN.md` (F1 bis F17) · `docs/RECHERCHE-SYNTHESE.md` · R6 §2, §6, §7, §8, §13 · Kapitel 00, 01, 01a, 02, 02a, 03 (§3.2, §12, §15), 04 (§2.4, §9, §12), 04a, 05 (§16, §18), 06 (§3, §4, §13), K1 (§12.4, §17, §20), K2 (§14), K3 (§16), K4 (§10, §13), K5 (§14), K6 (§14, §16), K8 (§7, §8, §13, §17), K9 (§18), K10 (§14) · `daten/meilensteine.json` · `daten/funktionen.json` · `tools/validate_funktionen.py` · `tools/test_validate_funktionen.py`
