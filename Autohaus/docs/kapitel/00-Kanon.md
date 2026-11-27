# Kapitel 0 – Kanon: die gemeinsame Grundlage

**Stand:** 2026-11-27 · **Regelversion:** `autohaus_regeln_v1` · **Datei:** `daten/kanon.json`
**Status:** *Vorschlag (Claude)*. Bestätigt durch den Projektinhaber sind nur: Steam/PC, Autohändler-Simulation, Einzelspieler zuerst, spielbarer Kern mit Platzhalter-Optik, Godot 4, erfundene Marken statt Lizenzen, das Ziel „viel besser“ als die Vorbilder, sowie die ausdrücklichen Wünsche (neue passende Funktionen, Erfolge auch zum Privatleben, Nebenquests, Hauptquest, Sog über Erfolge/Fortschritt/Meisterschaft statt Glücksspiel, realistische Preise und Verkäufe). **Alle Zahlen in diesem Kapitel und im Kanon sind Platzhalter** – begründet aus den Recherchen R1 bis R9, aber jederzeit änderbar.

---

## 1. Was der Kanon ist – und was er ausdrücklich nicht ist

Der Kanon ist das **Wörterbuch und das Adressbuch des Spiels**. Er legt fest, welche Dinge es gibt, wie sie heißen und wie die Teile des Spiels miteinander reden. Er legt **nicht** fest, wie teuer etwas ist oder wie stark etwas wirkt.

| Der Kanon enthält | Der Kanon enthält nicht |
|---|---|
| Die Welt: Stadt, Regionen, der eigene Hof, der Rivale | Preise, Kurven, Faktoren, Schwellen (→ K1 Preise) |
| 8 erfundene Marken, 10 Segmente, 7 Antriebe, 9 Baugruppen, 5 Zustandsstufen | Wertverlust je Jahr, Reparaturkosten, Gehälter (→ K1, K6) |
| 16 Figuren, 19 Orte, 16 Kundentypen, 12 Verkäufertypen, 8 Mitarbeiterrollen | Dialogtexte, Szenen, Quest-Inhalte (→ K4, K5) |
| **238 Spielereignisse** – alles, was im Spiel passieren kann, mit Namen und Daten | Die Erfolgsliste selbst (→ K3) |
| **196 Statistiken** – alles, was mitgezählt wird | Die Zielwerte und Stufen der Leitern (→ K8) |
| Die Bedingungssprache für Erfolge, Quests und Ziele (`trigger_schema`) | Welcher Erfolg welche Bedingung hat (→ K3) |
| 32 Schnittstellen: welche Frage ein Kapitel einem anderen stellen darf | Die Antworten, also die Formeln (→ K1, K2, K6) |
| ID-Regeln, Lokalisierungsregeln, Erweiterungsregeln | Fertige Übersetzungstexte |

**Einzige Ausnahme bei Zahlen:** Die **Neupreis-Anker der Segmente** stehen im Kanon, weil jeder Anker eine Quellenangabe braucht und weil alle Kapitel dieselbe Bezugsgröße brauchen. Jeder Anker nennt in `anker_quelle`, woher er kommt.

**Warum diese Trennung?** Weil sonst jedes Kapitel seine eigenen Namen erfindet und am Ende nichts zusammenpasst. Der Kanon kostet jetzt einen Tag Arbeit und spart später jede Woche eine Umbenennung.

---

## 2. Wie du damit arbeitest

```
cd /home/user/MMO/Autohaus
python3 tools/kanon_check.py        # prüft alles, Ausgabe mit Mengen; Exit 0 = in Ordnung
python3 -m unittest discover -s tools -t tools   # 62 Tests
```

**Am 2026-11-27 wirklich ausgeführt:** `kanon_check.py` meldet „IN ORDNUNG: keine Fehler gefunden“ (Exit 0), die Testsuite meldet `Ran 63 tests – OK`. Beides wurde nicht behauptet, sondern gelaufen.

Dateien:

| Datei | Zweck |
|---|---|
| `daten/kanon.json` | Der Kanon. Ab jetzt die gepflegte Quelle – von Hand änderbar. |
| `daten/kanon_vorschlaege/` | Hier legen spätere Kapitel ihre Ergänzungen ab (eigene Dateien, siehe Abschnitt 11). |
| `tools/kanon_lib.py` | Lädt Kanon und Ergänzungen, prüft Trigger, prüft den Kanon. |
| `tools/kanon_check.py` | Prüfskript für die Kommandozeile, Exit-Code 0 oder 1. |
| `tools/test_kanon.py` | 63 Tests – auch Tests, die absichtlich Fehler einbauen und prüfen, ob die Prüfung sie findet. |
| `docs/kapitel/00-Kanon.md` | Dieses Dokument. |

---

## 3. Glossar – die Wörter, die ab jetzt immer dasselbe bedeuten

| Wort | Bedeutung im Spiel |
|---|---|
| **Ereignis** | Etwas, das passiert ist, mit Zeitpunkt und Daten: „Fahrzeug verkauft“, „Mangel entdeckt“. Ereignisse sind das Gedächtnis des Spiels. Jede Statistik, jeder Erfolg und jede Quest liest aus ihnen. |
| **Statistik** | Eine mitgeführte Zahl, die aus Ereignissen entsteht: Anzahl, Summe, Bestwert, Serie oder Verhältnis. |
| **Trigger** | Eine Bedingung, geschrieben als Daten statt als Programmcode: „10 Fahrzeuge auf Auktionen gekauft“. |
| **Schnittstelle** | Eine Frage, die ein Teil des Spiels einem anderen stellen darf: `marktwert(fahrzeug, tag)`. Der Kanon nennt die Frage, das Kapitel liefert die Antwort. |
| **Marktwert** | Was ein Fahrzeug am Stichtag wirklich erzielt (Transaktionspreis). |
| **Inseratspreis** | Was am Fahrzeug steht. Liegt systematisch darüber. Beide Zahlen sind im Spiel sichtbar – belegter Unterschied: 18.310 € gezahlt gegen 27.787 € ausgeschrieben (R1 §1.1). |
| **Standzeit** | Wie lange ein Fahrzeug im Bestand steht, gezählt in **Markttagen**. Belegter Marktwert: 55 bis 56 Tage (R1 §3.2). |
| **Standkosten** | Was ein Fahrzeug jeden Markttag kostet, auch wenn niemand hinsieht: Wertverlust, Zinsen, Fläche, Standschäden. Belegt: rund 25 € pro Tag (R1 §3.3). |
| **Handelsspanne** | Verkaufspreis minus Einkaufspreis. |
| **Rohertrag** | Handelsspanne minus Aufbereitung, Transport, Garantie, Nebenkosten. Belegt unter 7 % vom Verkaufspreis (R2 §16). |
| **Top-down-Rechnung** | Die Rechenrichtung der Branche: vom erzielbaren Marktpreis abwärts über alle Kosten zum höchsten Einkaufspreis. Das ist die Kernkompetenz, die das Spiel beibringt. |
| **Differenzbesteuerung** | Steuer nur auf die Marge, nicht auf den ganzen Preis. Im Spiel **eine Zeile** in der Abrechnung, keine Buchhaltungsarbeit. |
| **Zustandsstufe** | Eigene Skala 1 bis 5, von neuwertig bis nicht fahrbereit. Bewusst eigene Skala, weil es für Gebrauchtwagen keine offizielle Notenskala mit Prozentwerten gibt (R1 §2.2). |
| **Preislabel** | Eigene Einstufung des Inseratspreises (Toppreis bis hoher Preis) mit **offen dokumentierten** Schwellen – anders als die Börsen, die ihre Schwellen geheim halten (R1 §3.8). |
| **Historienfall** | Ein Auftrag, dessen Anlass in den Fahrzeugdaten selbst steht (Lücke zwischen zwei Kilometerständen). Das Alleinstellungsmerkmal gegenüber allen Vorbildern. |
| **Zielstapel** | Genau drei sichtbare Ziele: eines fast fertig, eines mittel, eines langfristig. Ausgewählt aus einem endlichen, handgeschriebenen Katalog – nie erzeugt. |
| **Meisterschaft** | Können, das aus der eigenen Arbeitshistorie wächst, nicht aus Stufenpunkten. Angezeigt wird die Kurve, nicht die Zahl. |
| **Marktzeit** | Die beschleunigte Uhr für Standzeit, Standkosten und Marktbewegung. Standard: 1 Spieltag = 7 Markttage. |
| **Seed** | Die Startzahl des Zufalls. Gleicher Seed und gleiche Eingaben ergeben immer denselben Verlauf (Replay-Test). |
| **Regelversion** | `autohaus_regeln_v1`. Ändert eine Änderung die **Wirkung** einer Regel, gibt es eine neue Version; alte Prüfvektoren und alte Erfolge bleiben gültig. |
| **Vorschlagsdatei** | Eine Datei in `daten/kanon_vorschlaege/`, mit der ein Kapitel den Kanon ergänzt, ohne ihn zu ändern. |

---

## 4. Die Welt in Worten

**Grauthal**, 182.000 Einwohner, an der **Dorne**. Eine Stadt, die man an einem Nachmittag durchfährt: Verwaltung und Geschäfte in der Mitte, Industrie und Hafenbecken im Westen, ein See mit Villen im Süden, Bauernland im Norden. Zwei Fahrstunden nordwestlich liegt die Großstadt **Lindhafen** – dort sind die Auktionshalle und die Zentrale der Konkurrenz.

**Vier Regionen, vier verschiedene Geschäfte:**

| Region | Was dort lebt | Was sich dort verkauft | Haken |
|---|---|---|---|
| **Grauthal-Mitte** | Innenstadt, hohe Kaufkraft | Kompakt, obere Mittelklasse, Oberklasse, Elektro | Umweltzone: Diesel steht; Stellplatz teuer |
| **Walbek** | Arbeiter und Gewerbe am Hafenbecken | Kleinwagen, Kompakt, Transporter | Knappe Budgets, harte Verhandlungen |
| **Seegrund** | Villenvorort am See | Cabrio, Sportwagen, Oberklasse, SUV | Starke Saison, Kunden erwarten Lieferung |
| **Oberdorne** | Dörfer, Höfe, Vereine | SUV und Allrad, Transporter, Oldtimer | Lange Anfahrten, Winternachfrage |

**Der eigene Hof: Autohaus Dornegg**, Walbeker Straße 12. Vor zwei Generationen von **Walter Dornegg** gegründet, zuletzt heruntergewirtschaftet. Was man erbt: sieben Stellplätze, eine Hebebühne, ein Büro voller Akten, ein halbleerer Schauraum, **vier Fahrzeuge mit unklarer Historie**, ein offener Kredit und ein verärgerter Altkunde. Der Leitsatz des Großvaters hängt im Büro: *„Ein Auto verkauft man zweimal: einmal an den Kunden und einmal an seinen Nachbarn.“*

**Der Rivale: Nordkranz Automobile**, eine Kette mit elf Standorten, Sitz in Lindhafen, Filiale 300 Meter weiter in Walbek. Geführt vor Ort von **Vera Halm**. Nordkranz ist **kein Bösewicht**: Die Kette hat echte Vorteile (Kapital, Finanzierung, Garantie, Werbung) und echte Schwächen (Vorgaben, Personalwechsel, keine Ortskenntnis). Sie spielt nach denselben Regeln wie der Spieler – keine Sonderrechte für die KI.

**Namen:** Stadt, Regionen, Autohaus, Rivale, Marken und Figuren sind frei erfunden. Geprüft wurde am 2026-11-27 per Websuche auf unbeabsichtigte Ähnlichkeit (Grauthal, Nordkranz, Dornegg und alle acht Markennamen): **kein Treffer** als Ort, Firma oder Fahrzeugmarke. Nächste Fundstücke: „Gräfenthal“ (Stadt in Thüringen), „Nord Automobile“ (Händler), „Dorneger“ (Einzelunternehmen in Österreich) – alle im Wortstamm verschieden. **Verworfen:** „Tamuro“ als Importmarke, weil die Suche die reale „Tamura Corporation“ (Elektronik) nur einen Buchstaben entfernt zeigte; jetzt heißt die Marke **Nirako**. *Grenze dieser Prüfung: nur Suchzusammenfassungen, keine Marken- oder Handelsregisterabfrage. Vor Veröffentlichung nachzuholen (KONZEPT.md §13).*

---

## 5. Die Figuren

16 Figuren, davon 2 rein privat, 10 rein geschäftlich, 4 in beiden Welten. Keine ist bloß ein Menüknopf: jede kann etwas, das man sonst nicht bekommt, und jede kann sich zurückziehen.

| Figur | Rolle | Bereich | Wofür sie im Spiel steht |
|---|---|---|---|
| **Greta Dornegg** (74) | Großmutter, wohnt über dem Hof | privat | Rückhalt und Erinnerung; kennt die Altkunden und die alten Fahrzeuge |
| **Walter Dornegg** († ) | Gründer | beides | Quelle der Altlast; erscheint nur in Papieren, Briefen, Historien |
| **Lena Dornegg** (38) | Schwester, Steuerberaterin | beides | Bücher, Mahnungen, Streit ums Erbe; unbestechlich bei Unehrlichkeit |
| **Vera Halm** (46) | Regionalleiterin Nordkranz | geschäft | Die Rivalin: hart, korrekt, kapitalstark |
| **Bruno Kessel** (58) | Kfz-Meister gegenüber | beides | Fremdwerkstatt und Lehrer: erklärt Mängel so, dass man sie danach selbst sieht |
| **Ilka Marosch** (35) | Freie Sachverständige | geschäft | Gutachten, die halten – und Entzug der Zusammenarbeit bei wiederholtem Verschweigen |
| **Tarek Sonnberg** (29) | Jugendfreund, Fernfahrer | privat | Kontakte und Transport; will Abende, keine Aufträge |
| **Hanne Pries** (61) | Pflegedienstleiterin, Stammkundin | geschäft | Die Personenkette: billig, dann zuverlässig, dann größer; zahlt wenig, empfiehlt viel |
| **Jonas Wiegand** (23) | Auszubildender | geschäft | Mitarbeiterentwicklung aus der Arbeitshistorie; will zur Prüfung |
| **Sibel Arlan** (41) | Firmenkundenberaterin der Bank | geschäft | Kredit, Rahmen, Fahrzeugbriefe, Liquiditätswarnung |
| **Rolf Teichmann** (52) | Altkunde mit offener Beschwerde | geschäft | Die Vergangenheit des Hofs; entscheidet den Ruf in der Nachbarschaft |
| **Mila Brehm** (44) | Zulassungs- und Ordnungsamt | geschäft | Zulassung, Auflagen, Bußgeld: freundlich, unbestechlich, langsam |
| **Derya Kolbe** (33) | Redakteurin Grauthaler Anzeiger | geschäft | Presse und Kundenstrom in beide Richtungen; prüft nach |
| **Norbert Sahm** (67) | Vorsitz Klassikerkreis Oberdorne | beides | Zugang zu Klassikern, Hinweise für die Fundliste – gegen Zuverlässigkeit, nicht Geld |
| **Paula Renk** (44) | Fuhrparkleiterin Bauunternehmen | geschäft | Flottengeschäft: zahlt ordentlich, aber spät – Lehrstück Kapitalbindung |
| **Matthias Küll** (49) | Freier Einkäufer, Auktionsvermittler | geschäft | Zugang und Information – arbeitet auch für Nordkranz |

**19 Orte**: eigener Hof, Schauraum, Werkstatt, Teilelager, Büro, zwei Wohnungen, Werkstatt Kessel, Prüfstelle, Zulassungsstelle, Auktionshalle Lindhafen, Regionalbank, Nordkranz-Filiale, Klassikerhalle, Speditionshof, Café Dorneblick, Bauhof Renk, Redaktion, späterer Zweigbetrieb Seegrund. Jeder Ort hat eine Funktion, nicht nur eine Kulisse.

---

## 6. Zeit: langsam genug, um zu denken

Das war einer der kritischen Punkte an den Vorbildern: Dort läuft die Uhr so schnell, dass Hektik entsteht; in deiner eigenen Aufnahme kippt die Stimmung nach Minute 12. Der Kanon setzt daher:

- **Ein Spieltag dauert standardmäßig 10 Echtzeitminuten** (einstellbar 3 bis 30).
- **Jederzeit pausierbar.** Die Prüfung schlägt fehl, wenn dieser Schalter je auf „nein“ steht.
- **Der Phasenwechsel geschieht nur auf Bestätigung.** Keine Phase läuft dir weg.
- Drei Phasen: **Morgen** (Markt, Einkauf), **Tag** (Hof und Werkstatt, Kunden), **Abend** (Abrechnung und *eine* Privatentscheidung).
- Kalender: 7-Tage-Wochen, **28-Tage-Monate**, 12 Monate, 336 Tage im Jahr. Stilisiert, damit Wochen, Monate und Quartale sauber teilbar und deterministisch sind. Monatsnamen sind echt, weil die Saison sonst nicht lesbar wäre („Cabrio im Mai“).
- **Start: Montag, 1. Oktober, Jahr 1.** Begründung: Oktober bis Februar ist die belegt günstige Einkaufszeit (R1 §2.9). Wer im Winter billig kauft und im Frühjahr verkauft, lernt die erste echte Marktstrategie – im ersten Spielmonat, ohne Erklärtext.
- **Marktzeit, Faktor 7** (einstellbar 3 bis 10): Standzeituhr, Standkosten und Marktbewegung laufen siebenmal schneller als die Spieltage. 56 Markttage Standzeit sind also 8 Spieltage. Alle Geldbeträge werden in **Marktzeit** gerechnet, damit die Wirtschaft stimmt.
- **Nichts wird versteckt umgerechnet.** Am Fahrzeug steht immer beides: „Tag 6 · 42 Markttage inseriert · 1.050 € Standkosten“.

---

## 7. Fahrzeuge: Marken, Segmente, Technik

### 7.1 Acht erfundene Marken

Jede Marke ist eine **Entscheidungshilfe**, nicht nur ein Logo: sie sagt dir im Voraus, was du einkaufst.

| Marke | Charakter | Preisklasse | Wertverlust | Zuverlässigkeit | Teile |
|---|---|---|---|---|---|
| **Vorlander** | Heimische Volumenmarke, unauffällig, überall Teile – das Brot-und-Butter-Geschäft | mittel | mittel | hoch | niedrig |
| **Mirell** | Komfort, weiches Fahrwerk, viel Elektronik; schöne Probefahrt, teure Elektrik ab Jahr acht | mittel-hoch | schnell | mittel | hoch |
| **Berghauer** | Allrad und Nutzfahrzeug, laut und unzerstörbar; im Umland begehrt, in der Umweltzone unverkäuflich | mittel | langsam | hoch | mittel |
| **Kaldra** | Billigmarke, dünner Lack, früher Rost, Restwert im Keller – die einzige Tür für Erstkäufer | niedrig | sehr schnell | niedrig | niedrig |
| **Nirako** | Import aus Fernost, langweilig, beste Haltbarkeit, Hybrid-Pionier – kaum Schnäppchen im Einkauf | mittel | sehr langsam | hoch | mittel |
| **Valtor** | Premium: hoher Neupreis, steiler Verlust, teure Teile; viel Rohertrag, viel gebundenes Kapital | hoch | sehr schnell | mittel | sehr hoch |
| **Torrek** | Kleine Sportwagenschmiede, Handarbeit; stabile Werte, wenige Käufer, lange Standzeiten | hoch | sehr langsam | mittel | sehr hoch |
| **Nuvolt** | Junge Elektromarke: erst brutaler Verlust, dann stabil; alles hängt am belegten Batteriezustand | mittel-hoch | schnell | mittel | hoch |

### 7.2 Zehn Segmente mit Preisankern (Platzhalter, je mit Quelle)

Die Anker sind **Neupreise**, aus den belegten Angebotspreisen zurückgerechnet (Angebotspreis geteilt durch den Restwertanteil beim Medianalter von 3,8 Jahren). Jede Zeile nennt im Kanon ihre Quelle.

| Segment | Neupreis-Anker | Lebensdauer | Wertverlust-Klasse | Anker kommt aus |
|---|---|---|---|---|
| Kleinstwagen | 18.000 € | 16 J. | mittel | abgeleitet aus Kleinwagen −25 % *(Schätzung)* |
| Kleinwagen | 24.000 € | 17 J. | langsam | R1 Q9: 12.758 € Angebotspreis Okt 2026 |
| Kompaktklasse | 36.000 € | 16 J. | mittel | R1 Q9: 19.312 €; Gegenprobe Golf-Index 19.912 € |
| Mittelklasse | 48.000 € | 15 J. | mittel | R1 Q9: 24.777 € |
| Obere Mittelklasse | 62.000 € | 14 J. | schnell | R1 Q9: 29.578 € |
| Oberklasse | 115.000 € | 13 J. | sehr schnell | R1 Q10: 57.656 €, Nachfrage −11,9 % |
| SUV und Geländewagen | 55.000 € | 16 J. | langsam | R1 Q10: 32.198 €; bestes Werterhalt-Segment (US) |
| Transporter | 45.000 € | 18 J. | langsam | R1 Q40: Transit MJ 2023 ca. 26.700 € *(Portaldaten, Stufe C)* |
| Cabrio und Roadster | 55.000 € | 20 J. | mittel | kein Segmentwert belegt: Mittelklasse +15 % *(Schätzung)* |
| Sportwagen und Coupé | 75.000 € | 22 J. | langsam | kein deutscher Wert; Orientierung R1 Q8 *(US-Extremfälle)* |

**Ehrlich dazu:** Vier dieser zehn Anker sind Schätzungen oder stützen sich auf schwache Quellen. Das steht in `anker_quelle` und ist der erste Posten für eine Nachkalibrierung (R1 §5.8).

### 7.3 Antriebe, Baugruppen, Zustand

- **7 Antriebe:** Benzin, Diesel, Mild-Hybrid, Vollhybrid, Plug-in-Hybrid, Elektro, Autogas. Jeder mit Charakter, Standzeit-Tendenz und Wertverlust-Tendenz. Das interessante Abwägungsproblem ist **Elektro**: hoher Wertverlust in den ersten Jahren, aber schnellerer Umschlag und steigende Nachfrage (R1 §2.5).
- **9 Baugruppen:** Motor, Getriebe, Karosserie, Fahrwerk, Bremsen, Reifen, Elektrik, Innenraum, Lack. Jede mit typischen Mängeln, Reparaturklasse, Wirkung (Technik, Optik oder beides) und der **Prüfstufe, ab der man sie sehen kann**.
- **5 Prüfstufen:** Sichtprüfung (kostenlos), Probefahrt, Technikprüfung, Werkstatt-Vollcheck, Gutachten. Welche Stufe welche Baugruppe aufdeckt, ist festgelegt – das macht Prüfen zu einer Entscheidung und nicht zu einem Würfel.
- **5 Zustandsstufen:** neuwertig, gut, gebraucht, mangelhaft, nicht fahrbereit. Eigene Skala mit eigenen Namen; die Prozentwirkung legt K1 fest.
- Dazu, weil alle Kapitel sie brauchen: 10 Karosserieformen, 8 Ausstattungsgruppen, 6 Altersklassen (bis Oldtimer ab 30 Jahren), 9 Einkaufsquellen, 6 Verkaufskanäle, 5 Preislabels, 3 Reparatur-Qualitätsstufen (Notlösung, Standard, Neuteil).

---

## 8. Die Menschen im Geschäft

- **16 Kundentypen**: Schnäppchenjäger, Familie, Berufspendler, Erstkäufer, Rentnerpaar, Enthusiast, Firmenflotte, Handwerksbetrieb, Fahrschule, Pflege- und Lieferdienst, Händlerkollege, Exporthändler, Unentschlossener, misstrauischer Prüfer, Rückgabe-Trickser, Oldtimer-Sammler. Jeder hat ein Merkmal, das man **lesen** kann – darin liegt das Spiel.
- **12 Verkäufertypen** auf der Einkaufsseite: von „eiliger Privatverkäufer“ und „unwissender Erbe“ über Auktionshaus, Insolvenzverwalter und Behördenverkauf bis zu „Tachobetrüger“ und „Fake-Inserent“. Jeder Betrugstyp hat laut Leitplanke **mindestens zwei vorab erkennbare Hinweise**.
- **8 Mitarbeiterrollen**: Verkäufer, Einkäufer, Werkstattmeister, Mechaniker, Aufbereiter, Buchhaltung, Auszubildender, Hofleitung. Jede Rolle nennt ihre Aufgaben, worauf sie wirkt und **aus welchen Ereignissen ihre Arbeitshistorie entsteht** – denn Fertigkeiten wachsen nur daraus, nicht aus Stufenpunkten.
- Die **Hofleitung** führt den Zweigbetrieb ausdrücklich **nur kostendeckend**. Das ist die Leitplanke „keine unendliche passive Geldquelle“, direkt in die Daten geschrieben; ein Test prüft es.

---

## 9. Der Ereigniskatalog: 238 Ereignisse in 17 Gruppen

**Warum Ereignisse die Grundlage sind:** Das Spiel merkt sich nicht Zustände, sondern **was passiert ist**. Dieselbe Idee wie bei der Fahrzeughistorie aus dem Konzept – nur für den ganzen Betrieb. Daraus folgt dreierlei: Erfolge können beim Laden **nachgetragen** werden, Statistiken sind **nachprüfbar**, und jede Zahl im Spiel kann erklären, woher sie kommt.

Jedes Ereignis hat eine ID in deutschem snake_case, eine Beschreibung und seine Parameter mit Typ (`betrag_eur`, `ganzzahl`, `prozent`, `tag`, `id`, …).

| Gruppe | Anz. | Was darin steckt | Beispiele |
|---|---|---|---|
| **Zeit** | 10 | Tag, Woche, Monat, Quartal, Jahr, Pause, Tempo, Marktzeit | `tag_abgeschlossen`, `marktzeit_fortgeschritten` |
| **Geschäft** | 12 | Bestand, Inserat, Preisänderung, Standtage-Schwellen, Marktbericht | `standtage_schwelle_erreicht`, `fahrzeug_an_grosshandel_abgegeben` |
| **Einkauf** | 22 | Angebote, Prüfstufen, **eigene Wertschätzung**, Top-down-Rechnung, Auktion, Inzahlungnahme, Import | `wertschaetzung_abgegeben`, `wertschaetzung_aufgeloest`, `einkaufsgrenze_berechnet` |
| **Werkstatt** | 16 | Aufträge, Mängel, Teile, Aufbereitung, HU, Notlösung, Kapazität | `hu_ergebnis`, `notloesung_eingebaut`, `teil_nicht_lieferbar` |
| **Verhandlung** | 11 | Angebote, Argumente, **Zugeständnisse**, Stimmung, Abschluss, Abbruch | `zugestaendnis_gemacht`, `verhandlung_ohne_nachlass_gewonnen` |
| **Verkauf** | 17 | Kunde, Beratung, Offenlegung, Verkauf, Vertrag, Reklamation, Bewertung | `fahrzeug_verkauft`, `reklamation_eingegangen` |
| **Finanzen** | 17 | Liquidität, Kredit, Standkosten, Löhne, Steuer, **Warnung und Zahlungsunfähigkeit** | `standkosten_verbucht`, `liquiditaetswarnung` |
| **Mitarbeiter** | 14 | Einstellung, Aufgaben, **Arbeitshistorie**, Fertigkeit, Fehler, Fortbildung | `arbeitsvorgang_verbucht`, `fertigkeit_gewachsen` |
| **Ausbau** | 14 | Stellplätze, Hebebühnen, Schauraum, Spezialisierung, Zertifikat, Rang, Zweigbetrieb | `haendlerrang_erreicht`, `zertifikat_erworben` |
| **Reputation** | 10 | Vier Rufachsen, Bewertungen, Presse, Stammkunden, Kundenstrom | `reputation_geaendert`, `pressebericht_erschienen` |
| **Betrug und Recht** | 16 | Tacho, Unfall, Wasserschaden, Papiere, Fake-Inserat, Historienlücke, eigene Täuschung, Folgen | `tachomanipulation_nachgewiesen`, `offenlegung_vollstaendig` |
| **Kampagne** | 11 | Kapitel, Altlasten, Briefe, Rivalin, **die große Wegwahl**, Epilog | `wegwahl_getroffen`, `altlast_entdeckt` |
| **Quests** | 16 | Aufträge aller Arten, Schritte, Scheitern mit Folge, Wochenlage, Tages- und Quartalsziele | `historienfall_geloest`, `wochenlage_abgeschlossen` |
| **Privatleben** | 15 | Abendentscheidung, Erholung, Treffen, Szenen, Beziehungen, Wohnung, Privatwagen, Lebensereignis | `abend_entschieden`, `person_hat_angerufen` |
| **Meisterschaft und Sammlungen** | 16 | Fertigkeit, Trefferquote, Diagnose, Enzyklopädie, Album, Fundliste, Museum, Zielstapel, Erfolge | `trefferquote_aktualisiert`, `albumset_abgeschlossen` |
| **Rekorde** | 9 | Bestleistungen **mit Verlauf**, Serien, Rekordtafel, Hall of Fame, Chronik | `bestleistung_verlauf_ergaenzt`, `hall_of_fame_eintrag` |
| **Meta** | 12 | Seed, Regelversion, Speichern, Migration, Härtegrad, Szenario, **Replay-Prüfung** | `spiel_begonnen`, `replay_geprueft` |

**Drei Ereignisse, die zeigen, wofür der ganze Aufwand gut ist:**

1. `wertschaetzung_abgegeben` + `wertschaetzung_aufgeloest`: Der Spieler schätzt **zuerst selbst**, dann zeigt das Spiel den Marktwert und die Abweichung. Daraus entsteht die Trefferquote – das einzige Unterscheidungsmerkmal, das **kein** gemessenes Vorbild hat (R9 Rang 1).
2. `offenlegung_vollstaendig`: Der ehrliche Weg wird **gezählt**, nicht nur der unehrliche. Im Hauptvorbild ist der häufigste Erfolg „fraud“ mit 88,4 %; hier ist Ehrlichkeit eine nachweisbare Leistung mit eigener Statistik.
3. `liquiditaetswarnung` + `zahlungsunfaehigkeit_eingetreten`: Die Verlustbedingung ist **fehlende Liquidität**, nicht fehlender Umsatz – die belegte Kernlehre aus echten Händlerinsolvenzen (R2 §19), mit fairer Vorwarnung.

---

## 10. Statistiken: 196 Zahlen, die das Spiel mitführt

Jede Statistik nennt **aus welchen Ereignissen** sie entsteht. Ohne diese Angabe wird sie von der Prüfung abgelehnt – denn eine Zahl, deren Herkunft niemand kennt, kann man nicht testen und nicht erklären.

| Art | Anzahl | Bedeutung | Beispiel |
|---|---|---|---|
| **zaehler** | 126 | zählt Ereignisse | `fahrzeuge_verkauft`, `historienfaelle_geloest` |
| **summe** | 27 | summiert einen Parameter | `standkosten_gesamt`, `rohertrag` |
| **verhaeltnis** | 17 | Quote oder Mittelwert | `ehrlichkeitsquote`, `mittlere_standtage` |
| **maximum** | 14 | persönliche Bestleistung | `bester_monatsgewinn`, `beste_treffergenauigkeit` |
| **serie** | 12 | Kette ohne Abbruch | `serie_verkaeufe_ohne_reklamation`, `serie_abende_ohne_arbeit` |

**Bewusst gibt es keine Art „minimum“.** Wo klein besser ist (Standzeit, Schätzabweichung), zählt das Spiel den positiv gerichteten Wert: „eingesparte Markttage“, „Treffergenauigkeit = 100 minus Abweichung“. So ist jede Bestleistung ein Maximum und die Anzeige überall gleich lesbar.

Jede Statistik trägt außerdem einen **Bereich** – den Bereich ihres ersten Quellereignisses, damit die Zuordnung nicht von Hand gepflegt werden muss und nie den Ereignissen widerspricht. So verteilen sich die 196 Statistiken (gezählt aus der Datei, nicht geschätzt):

| Bereich | Statistiken | Bereich | Statistiken |
|---|---|---|---|
| Verkauf | 32 | Betrug und Recht | 14 |
| Einkauf | 28 | Finanzen | 13 |
| Privatleben | 17 | Meisterschaft und Sammlungen | 13 |
| Quests | 15 | Zeit | 9 |
| Werkstatt | 14 | Mitarbeiter / Ausbau / Reputation | je 6 |
| Verhandlung | 12 | Geschäft 4 · Kampagne 3 · Rekorde 3 · Meta 1 | 11 |

**Warum so viele Serien und Bestwerte?** Weil der Sog aus **Selbstvergleich** kommen soll, nicht aus Ranglisten: „bester Monatsgewinn 18.400 €“, „längste Kette ohne Reklamation: 14 Verkäufe“. Alte Rekorde werden nie überschrieben, sondern als Verlauf geführt – sie sind der Beweis, dass man besser geworden ist (R8 Abschnitt I).

---

## 11. Die Bedingungssprache (Trigger)

Erfolge, Quests, Ziele und Privatleben-Meilensteine benutzen **dieselben sieben Bausteine**. Bedingungen sind Daten, nicht Programmcode – damit sind sie ohne Grafik testbar, nachträglich prüfbar und später moddbar.

| Baustein | Bedeutung |
|---|---|
| `ereignis` | Etwas ist passiert; optional mehrfach (`anzahl`) und gefiltert (`filter`) |
| `statistik` | Eine Zahl erreicht (`min`) oder unterschreitet (`max`) einen Wert |
| `und`, `oder` | Verknüpfung mehrerer Bedingungen |
| `folge` | Mehrere Bedingungen **in dieser Reihenfolge** |
| `zeitfenster` | Innerhalb von x Spieltagen oder Markttagen – **niemals Echtzeit** |
| `nicht` | Darf nicht passiert sein |

Drei Beispiele, erst in Worten, dann wie sie im Spiel stehen:

**„Verkaufe 50 Fahrzeuge, ohne eine einzige Reklamation.“** – Menge *mit* Qualitätsbedingung, nie Menge allein:

```json
{"form": "und", "bedingungen": [
  {"form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 50},
  {"form": "statistik", "statistik": "reklamationen", "max": 0}]}
```

**„Erkenne einen zurückgedrehten Kilometerstand allein aus der Historie – vor dem Kauf.“** – Können, nicht Wiederholung:

```json
{"form": "folge", "bedingungen": [
  {"form": "ereignis", "ereignis": "historienluecke_gefunden"},
  {"form": "ereignis", "ereignis": "tachomanipulation_nachgewiesen", "filter": {"vor_kauf": true}}]}
```

**„Ein ganzes Quartal, ohne erschöpft zu verhandeln.“** – Selbstbegrenzung statt Mehrarbeit, der von dir gewünschte Privatleben-Erfolg:

```json
{"form": "zeitfenster", "tage": 84,
 "bedingung": {"form": "statistik", "statistik": "verhandlungen_erschoepft", "max": 0}}
```

**Verboten sind** (und die Prüfung lässt sie nicht durch): Bedingungen auf Echtzeit, Anmeldetage oder Sitzungslänge; Bedingungen mit Zufall; Bedingungen, die man nicht nachträglich aus der Historie prüfen kann.

---

## 12. Schnittstellen: wie die Kapitel miteinander reden

32 Funktionen, jede mit Parametern und der **Bedeutung des Rückgabewerts, aber ohne Zahlen**. Wer die Zahl liefert, steht in der Spalte „Kapitel“.

| Kapitel | Funktionen (Auswahl) |
|---|---|
| **K1 Preise** (15) | `marktwert`, `inseratspreis_vorschlag`, `preislabel`, `verkaufswahrscheinlichkeit_markttag`, `standzeit_prognose`, `standkosten`, `max_einkaufspreis`, `nachfrage`, `saisonfaktor`, `regionsfaktor`, `marktindex`, `reparaturkosten`, `aufbereitungswirkung`, `gewaehrleistungsrisiko`, `differenzbesteuerung` |
| **K2 Verhandlung** (5) | `zahlungsbereitschaft`, `verhandlungsspielraum`, `stimmung`, `aufdeckbarkeit`, `hinweisliste` |
| **K3 Erfolge** (1) | `erfolgspruefung` |
| **K4 Quests** (1) | `quest_anlass` |
| **K5 Privatleben** (3) | `erholung`, `beziehungsstufe`, `privatleben_wirkung` |
| **K6 Spielschleifen** (4) | `liquiditaetsvorschau`, `reputation`, `reputationswirkung`, `kundenstrom` |
| **K8 Meisterschaft** (3) | `meisterschaft`, `fertigkeit_mitarbeiter`, `zielstapel` |

Drei dieser Schnittstellen tragen die Leitplanken:

- `aufdeckbarkeit`: **Jede** Betrugsart hat mindestens zwei vorab erkennbare Hinweise und eine Prüfstufe, die sie zuverlässig aufdeckt. Kein Würfel, sondern Meisterschaft.
- `marktindex`: Zufall nur über den Seed – und nie ohne benannte Ursache (Spritpreis, Zins, Messe, Rückruf). Jede Preisbewegung bleibt erklärbar.
- `privatleben_wirkung`: Das Privatleben wirkt auf **genau zwei** Stellen – Verhandlungsspielraum und Fehlerrisiko. Niemals auf Geld oder Marktwerte, sonst wird das Privatleben zur Pflichtmechanik.

---

## 13. IDs und Sprache (kurz)

- IDs sind deutsch, klein, nur `a-z 0-9 _`, Umlaute ausgeschrieben (`haendlerrang_erreicht`), höchstens 48 Zeichen.
- Ereignisse: Gegenstand zuerst, dann Partizip (`kredit_gewaehrt`). Statistiken: substantivisch (`mittlere_standtage`), Serien mit `serie_`, Bestwerte mit `bester_`/`beste_`/`hoechster_`.
- **Eine veröffentlichte ID wird nie umbenannt und nie wiederverwendet.** Wird sie ersetzt, bleibt sie mit `ersetzt_durch` stehen, damit alte Spielstände und alte Erfolge gültig bleiben.
- **Deutsch und Englisch sind beide Pflicht**, vollständig. Schlüsselmuster `<bereich>.<id>.<feld>`, also `ereignis.fahrzeug_verkauft.text` oder `erfolg.ehrlich_gewonnen.beschreibung`. Platzhalter sind benannt (`{fahrzeug}`), nie durchnummeriert, weil die Wortstellung im Englischen abweicht. Zahl- und Währungsformate kommen aus der Sprachdatei. Ein fehlender Schlüssel ist ein **Testfehler**, nicht ein Schönheitsfehler – das ist das Qualitätsziel „null gemischtsprachige Texte“ aus KONZEPT.md §10, gegen den Mischmasch der Vorbilder.
- Die Prüfung erzwingt heute schon, dass jede Liste im Kanon `name_de` **und** `name_en` hat.

---

## 14. Regeln für die späteren Kapitel

**Grundsatz: ergänzen, nicht ändern.** Ein Kapitel legt seine neuen Ereignisse, Statistiken, Figuren oder Orte als **eigene Datei** in `daten/kanon_vorschlaege/` ab, zum Beispiel `k3_erfolge.json`:

```json
{
  "kapitel": "K3",
  "ereignisse": [
    {"id": "erfolgsserie_fortgeschritten", "bereich": "meisterschaft_sammlung",
     "beschreibung": "Eine Erfolgsserie erreicht die naechste Stufe.",
     "parameter": {"erfolg": "id", "stufe": "ganzzahl"}}
  ],
  "statistiken": [
    {"id": "erfolgsstufen_erreicht", "beschreibung": "Erreichte Erfolgsstufen.",
     "einheit": "stueck", "art": "zaehler", "aus_ereignissen": ["erfolgsserie_fortgeschritten"]}
  ]
}
```

`lade_kanon()` führt diese Datei automatisch mit dem Kanon zusammen. **Eine doppelte ID ist ein harter Fehler** und bricht das Laden ab – dann gibt es keine zwei Bedeutungen desselben Wortes.

**Erlaubt:**
1. Neue Einträge in den Listen (Ereignisse, Statistiken, Personen, Orte, Kundentypen …) über eine eigene Vorschlagsdatei.
2. Alle **Zahlen, Formeln, Kurven und Schwellen** – im eigenen Kapitel, nicht im Kanon.
3. Eigene Erfolgs-, Quest-, Ziel- und Szenendateien, die über Ereignis- und Statistik-IDs auf den Kanon zeigen.
4. Vorschläge zur Umbenennung – als **Text** im eigenen Kapitel, nie als stille Änderung.

**Verboten:**
1. Eine Kanon-ID umbenennen, streichen oder ihre Bedeutung ändern.
2. Dieselbe ID in zwei Dateien definieren.
3. Balancezahlen in den Kanon schreiben (Ausnahme: die Segment-Anker mit Quelle).
4. Bedingungen außerhalb des Triggerschemas erfinden.
5. Ereignisse einführen, die Zufall **ohne benannte Ursache** enthalten.

**Pflicht in jedem Kapitel:**
- Am Anfang nennen, welche Kanon-Teile benutzt und welche ergänzt werden.
- Bei jeder Aussage den Status nennen: bestätigt, Vorschlag oder offen – und die Quelle.
- Jede neue Statistik nennt ihre Ereignisse. Jeder neue Erfolg und jede Quest nennt einen Trigger nach dem Schema.
- `python3 tools/kanon_check.py` muss ohne Fehler durchlaufen. Trigger aus eigenen Dateien lassen sich mitprüfen: `python3 tools/kanon_check.py --trigger daten/erfolge.json`.

---

## 15. Was im Kanon absichtlich fehlt

Damit niemand danach sucht: **keine** Preisformel und keine Kurven (K1), **keine** Verhandlungsmathematik (K2), **keine** Erfolgsliste und keine Zielquoten (K3), **keine** Questtexte und kein Kapitelaufbau der Hauptquest (K4), **keine** Szenen und Beziehungsstufen im Detail (K5), **keine** Tages- und Wochenabläufe mit Zeitbudget (K6), **keine** Liste der neuen Funktionen (K7), **keine** Meisterschaftsleitern mit Stufenwerten (K8). Der Kanon stellt für all das die Vokabeln bereit – mehr nicht, und das ist Absicht.

---

## 16. Die Befunde, die diesen Kanon geformt haben

| Befund | Woher | Was im Kanon daraus wurde |
|---|---|---|
| Branchenrendite nur 1,0 bis 1,4 % vom Umsatz, weil rund 1.400 € Standkosten je Fahrzeug anfallen (56 Tage × 25 €) | R1 §3.3, R2 §16 | `standkosten_verbucht` als eigenes Ereignis, `standkosten_gesamt` und `standkosten_je_verkauf` als Statistik, Standtage-Schwellen 30/60/90 als Ereignis, Marktzeit als eigene Uhr |
| Die Verlustbedingung echter Händler ist Liquidität, nicht Umsatz | R2 §19 | `liquiditaetswarnung` mit Vorwarnzeit, `zahlungsunfaehigkeit_eingetreten`, `liquiditaetsvorschau` als Schnittstelle, Serie „Tage ohne Warnung“ |
| Im Hauptvorbild ist „fraud“ mit 88,4 % der häufigste Erfolg; 89 % der Erfolge sind reine Zählserien 1/10/50/100 | eigene Steam-Primärdaten | `offenlegung_vollstaendig` und `ehrlichkeitsquote` als zählbarer ehrlicher Weg; Triggerschema erlaubt Mengen nur mit Qualitätsbedingung; Verbot von Echtzeit- und Anmeldebedingungen |
| Genre-Median 60 Erfolge, Medianquote 15,5 %; Nachfolger mit weniger, erreichbareren Erfolgen schneiden besser ab | R3, R7 | Keine Erfolgsliste im Kanon, aber Statistiken für **Messerfolge** (Trefferquote, Serien, Bestwerte) statt Mengenzähler |
| Stimmung kippt in der eigenen Aufnahme nach Minute 12 | Aufnahme des Inhabers | Spieltag 10 Minuten, jederzeit pausierbar, Phasenwechsel nur auf Bestätigung – und ein Test, der den Pausenschalter bewacht |
| Technische Mängel dominieren die Streitfälle, Tachobetrug ist selten, aber schwer | R2 §18 | `reklamation_eingegangen` mit Grund-Filter; Statistiken getrennt nach Technik, Unfall, Kilometerstand |
| 18.310 € gezahlt gegen 27.787 € ausgeschrieben | R1 §1.1 | Inseratspreis und Marktwert sind **zwei** Größen im Kanon; `marktbericht_gelesen` zeigt beide |
| Jede Betrugsart braucht zwei Hinweise und eine Prüfstufe | R2 §20.4 | `aufdeckbarkeit` und `hinweisliste` als Schnittstellen, Prüfstufen mit festgelegter Abdeckung je Baugruppe |

---

## 17. Offene Punkte und was du entscheiden kannst

Alles hier ist Vorschlag; ohne Antwort gilt der Vorschlag weiter.

1. **Namen.** Grauthal, Dornegg, Nordkranz, acht Marken, 16 Figuren – gefallen sie dir? Jede Umbenennung ist jetzt billig und später teuer (IDs werden nicht mehr umbenannt).
2. **Spieltag 10 Minuten** und **Marktzeit-Faktor 7**: beides einstellbar. Erst der Prototyp zeigt, ob sich das richtig anfühlt.
3. **28-Tage-Monate.** Sauber teilbar, aber eben kein echter Kalender. Alternative wäre ein realer Kalender mit 30/31 Tagen – aufwendiger bei Quartals- und Serienrechnung.
4. **Start im Oktober** (günstige Einkaufszeit). Alternative: Frühjahrsstart, dann beginnt man in der teuren Zeit.
5. **Privatleben-Umfang.** Der Kanon bietet 15 Privatleben-Ereignisse und 17 Statistiken, deckt also auch Wohnung, Hobby und Lebensereignisse ab. Das Minimalmodell nutzt nur einen Teil davon. Was davon ins erste spielbare Spiel soll, entscheidet K5.
6. **Vier Regionen** – reicht das, oder willst du später Küste oder zweite Stadt?
7. **Zweigbetrieb statt Neustart** (kein Prestige-System, kein Generationswechsel). Begründung in R9: beide Mechaniken werden kaum genutzt und kosten viel.
8. **Fehlende Recherche:** `R10-Noch-ein-Tag-Muster-und-Feedback.md` lag am 2026-11-27 nicht vor. Der Kanon stützt sich stattdessen auf R5 (Sitzungsdesign) und R8 (Zielarchitektur). Wenn R10 kommt, kann es Ereignisse für Sitzungsende und Rückmeldung ergänzen – über eine Vorschlagsdatei, ohne Änderung am Kanon.
9. **Grenze der Namensprüfung:** nur Websuche, keine Markenrecherche. Vor Veröffentlichung nachzuholen.
10. **Was im Kanon noch dünn ist:** vier der zehn Segment-Anker sind Schätzungen; Transporterpreise stützen sich auf Portaldaten (Stufe C). Nachkalibrierung gehört in K1.
