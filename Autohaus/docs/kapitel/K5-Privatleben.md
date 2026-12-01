# K5 – Privatleben, Erholung und Charakter

**Status:** Vorschlag (Claude, autorisiert nach CLAUDE.md). Alle Beträge sind **Platzhalter** mit Herkunft oder als **SCHÄTZUNG** gekennzeichnet. Nichts davon ist gebaut – das Kapitel ist Spezifikation.
**Stand:** 2026-11-28 · Regelversion `autohaus_regeln_v1`
**Daten:** `daten/privatleben.json` · Kanon-Ergänzungen: `daten/kanon_vorschlaege/k5_privatleben.json` (12 Ereignisse, 9 Statistiken, 2 Orte, keine Person)
**Prüfung:** `tools/validate_privatleben.py`, Tests `tools/test_validate_privatleben.py` (51 Tests, grün – Abschnitt 13)

**Was dieses Kapitel festlegt:** die Spielfigur, die Privatkasse, vier Wohnstufen, den Erholungsautomaten mit Obergrenzen, sechs Beziehungen (drei davon im Kern), sechs Hobbys, zehn Privatausgaben, die Regeln für das eigene Auto, den Lebensweg im Spätspiel und 24 Privatleben-Erfolge.

**Was es ausdrücklich nicht festlegt:** keine Preise und Kurven (→ K1 `preismodell.json`), keine Verhandlungsmechanik (→ K2 `verhandlung.json`, dort steht die Erholungswirkung auf das Zugeständnisbudget), keine Prüfstufen (→ K9 `inspektion.json`), keine Betriebskosten und keine Entnahmehöhe (→ K10 `betrieb.json`, K1), keine Erfolge außerhalb des Privatlebens (→ K3 `erfolge.json`), keine Szenentexte und keine Hauptquest (→ K4), keine Bildschirmaufteilung (→ 03 Bedienkonzept §4.10). Wo eine Zahl von dort gebraucht wird, steht sie mit Herkunft.

**Verbindlicher Rahmen:** Inhabervorgabe **V5** (Erfolge auch zum Privatleben), **V6** (Sog über Meisterschaft, nicht über Glücksspiel), der Standardvorschlag **F12** aus `ENTSCHEIDUNGEN-OFFEN.md` (Minimalmodell, keine Bedürfnisbalken, Schalter „voll / leicht / aus", keine Romantik im MVP) und die Kanon-Leitplanke 6: *Erfolge und Privatleben verändern nie Geld, Preise, Marktwerte, Kundenverhalten oder Fertigkeiten.* Dieses Kapitel entscheidet F12 nicht um; es füllt den Standardvorschlag aus.

---

## 0. Kurzfassung

1. **Privatleben gibt dem Handeln einen Sinn, keinen Zusatzjob.** Es beantwortet die Frage, wofür die zweite Zahl aus V8 – der Gewinn nach allen Kosten – eigentlich da ist: davon lebt ein Mensch.
2. **Drei Gefahren** – Pflichtgefühl, Leerlauf, Kitsch – und gegen jede eine überprüfbare Regel (Abschnitt 1.3).
3. **Die Spielfigur hat keine Werte.** Name, Anrede, Vorgeschichte, Ankunftswagen. Sie verändert sich durch Chronik und Wortwahl, nicht durch Punkte.
4. **Privatkasse getrennt von der Betriebskasse.** Sie wird nur aus der Entnahme des Inhabers gefüllt (K1/K10: 1.300 bis 5.200 € je Marktmonat). Privatleben kann damit nie Geld erzeugen.
5. **Vier Wohnstufen, keine ist ein Upgrade im engen Sinn.** Wohnen ändert, *wie viele freie Abende* man braucht, nie *wie stark* die Erholung wirkt.
6. **Erholung: vier Zustände, eine Obergrenze.** Bester Zustand +10 Prozentpunkte, schlechtester −45. **Ein freier Abend je Woche plus Sonntag reicht in jeder Wohnstufe**, um ohne Abzug zu arbeiten. Wer jeden Abend frei nimmt, liegt höchstens 10 Punkte vorn. Das Prüfskript rechnet das für 4 Wohnstufen × 3 Modi × 6 Wochenstrategien nach.
7. **Beziehungen sind Figuren mit Anliegen.** Drei im Kern (Greta, Tarek, Bruno), drei erweitert (Lena, Norbert, Elfi). Je drei Stufen, jede eine Szene. Abkühlen nur durch Entscheidungen, nie durch Zeit, nie in der Pause.
8. **Das eigene Auto kostet sichtbar.** Ein Dienstwagen für 12.000 € bindet rund 249 € je Marktmonat – gut ein Drittel eines Deckungsbeitrags.
9. **Geld ausgeben ist eine Antwort auf ein Anliegen**, kein Statuskauf: ein Treppenlift für Greta, das Hoftor für Elfi.
10. **24 Privatleben-Erfolge**, die Geschichten erzählen, zusätzlich zu den acht aus K3 – keine Zählleiter, keine Doppelung, Median 13,5 %.
11. **Lebensweg:** bauen, aber klein und spät. Kein Generationenspiel – das Zeitmaß gibt es nicht her.

---

## 1. (a) Die Grundfrage: Warum gehört Privatleben in ein Händlerspiel?

### 1.1 Die ehrliche Antwort

Es gibt drei gute Gründe und einen schlechten.

**Erstens: Verbundenheit ist ein eigener Motor.** Die Selbstbestimmungstheorie nennt drei Grundbedürfnisse, die je **unabhängig voneinander** Spielfreude und Weiterspielen vorhersagen: Autonomie, Kompetenz, Verbundenheit (Ryan, Rigby und Przybylski 2006, R8 §C). Das Händlerspiel bedient Kompetenz (besser schätzen, besser prüfen) und Autonomie (mehrere gültige Geschäftsmodelle) von selbst. Verbundenheit nicht – die Kunden kommen und gehen. Die Figuren des Privatlebens sind die Stelle, an der das Spiel diesen dritten Motor überhaupt bedienen kann.

**Zweitens: Es gibt der zweiten Zahl einen Sinn.** V8 verlangt, dass der Spieler den Unterschied zwischen Rohertrag (10 bis 18 Prozent je Fahrzeug) und Betriebsrendite (1,0 bis 1,4 Prozent vom Umsatz) lernt. Ohne Privatleben ist die Betriebsrendite eine abstrakte Kennzahl. Mit Privatleben ist sie das, wovon die Figur lebt: K1 rechnet die Entnahme des Inhabers ausdrücklich als Fixkosten, weil sonst „die Arbeit des Inhabers gratis wäre" (`preismodell.json`, `inhaberentnahme_eur_je_marktmonat`). Dieses Kapitel macht aus dieser Zeile ein Leben: Miete, Treppenlift, Urlaub. Der Satz „Den Gürtel enger" bekommt eine Bedeutung.

**Drittens: Die Flanke ist offen und belegt.** Im Hauptvorbild betrifft von 57 Erfolgen genau einer das Privatleben (`buyahouse`), und den holen **46,1 Prozent** – gut die Hälfte derer, die überhaupt ein Auto verkaufen (R6 §8, R8 §J, F12). Das ist kein Beweis, dass mehr Privatleben besser wäre; es ist ein Beleg, dass Spieler dieses Angebot annehmen, obwohl es dort fast nichts bedeutet.

**Der schlechte Grund, den wir nicht gelten lassen:** „Spieler bleiben länger, wenn sie sich um jemanden kümmern müssen." Das ist der Mechanismus der Tagesaufgaben und der Verfallsfristen. R8 §G.5 nennt ihn beim Namen: schädliche Bindung entsteht aus Druck, Pflicht und Verlustvermeidung, nicht aus Tiefe. Ein Privatleben, das ohne Spieler verfällt, ist genau das.

### 1.2 Die drei Gefahren

| Gefahr | Wie sie aussieht | Beleg | Woran man sie erkennt |
|---|---|---|---|
| **Pflichtgefühl** | Balken, die von allein sinken; Figuren, die beleidigt sind, wenn man eine Woche nicht spielt; Freizeit, ohne die man nicht konkurrenzfähig ist | *Die Sims*: „unglaublich stressige Art, eines der lockersten Spiele zu spielen"; Cosy-Kritik: „fühlt sich an wie Arbeit" (R4 §3.2) | Der Spieler nimmt einen freien Abend, weil er muss, nicht weil er will |
| **Leerlauf** | Privatleben ohne Wirkung; Hobbys als reine Kosmetik; Wohnung als Deko | R4 §3.4: „Hobby ohne Wirkung aufs Spiel – reine Kosmetik, wird nach einmal ignoriert"; *Stardew*-Energie: „im Spätspiel ein Nicht-Thema" | Die Abendentscheidung wird nach einer Stunde immer gleich getroffen |
| **Kitsch** | Figuren, die nur dankbar sind; Geschenke, die Herzen füllen; Familie als Belohnungsautomat | R4 §3.3: Zuneigungsmeter „quantisieren Nähe", der „Warenautomat"-Effekt | Man weiß genau, welche Handlung welche Stufe auslöst |

### 1.3 Die Leitregeln

Jede Regel steht gegen eine Gefahr und ist im Prüfskript oder in der Datenstruktur verankert.

| Nr | Regel | Gegen | Wo geprüft |
|---|---|---|---|
| L1 | **Nichts sinkt von allein, nichts verfällt in der Pause.** Zustände ändern sich nur durch die Abendentscheidung. | Pflicht | `erholung.uebergaenge.pause`, `abkuehlung.verfall_durch_zeit = false` (Prüfskript) |
| L2 | **Ein freier Abend je Woche reicht** – in jeder Wohnstufe, ohne Ausgabe, ohne Hobby. | Pflicht | Prüfskript: `pflicht_ruheabende_je_woche ≤ 1` |
| L3 | **Freizeit hat eine Obergrenze nach oben.** Wer jeden Abend frei nimmt, liegt höchstens 10 Punkte vorn. | Pflicht | Prüfskript: `freizeitvorsprung_pp ≤ 10` |
| L4 | **Wirkung nur auf zwei Stellen:** Verhandlungsspielraum (K2) und Erkennbarkeit bei der Inspektion (K9). Nie auf Geld, Preise, Kunden, Fertigkeiten. | Leerlauf *und* Pflicht | Leitplanke 6; Prüfskript sucht verbotene Wirkungen |
| L5 | **Jede Abendentscheidung hat einen echten Gegenwert.** Der Arbeitsabend bringt eine Büroaufgabe, der Ruheabend bringt Erholung oder eine Szene. | Leerlauf | `was_ein_arbeitsabend_bringt` |
| L6 | **Figuren wollen etwas.** Jede hat ein Anliegen, meldet sich selbst und kann ablehnen. | Kitsch | `beziehungen[].anliegen`, `person_hat_angerufen` |
| L7 | **Stufen aus Zeit und Entscheidungen, nie aus Geschenken.** Keine Privatausgabe hebt eine Stufe. | Kitsch | Prüfskript: Kernfiguren ohne `privatausgabe_getaetigt` erreichbar |
| L8 | **Abkühlen ist eine Folge, keine Strafe.** Stufe sinkt um eins, nie unter 1, kein Geld geht verloren. | Pflicht | `abkuehlung.stufe_nie_unter = 1` |
| L9 | **Alles abwählbar.** „Privatleben: voll / leicht / aus" (F12); sensible Stränge mit Inhaltshinweis. | Pflicht | `erholung.modi` |
| L10 | **Geld fließt nur in eine Richtung.** Aus dem Betrieb in die Privatkasse über die Entnahme; zurück nur als Einlage (Nullsumme). | Exploit | Prüfskript: `geld_rueckfluss_eur = 0`, Rückflüsse ≤ Einsatz |

---

## 2. (b) Die Spielfigur

### 2.1 Was feststeht

Die Spielfigur ist das Enkelkind von Walter und Greta Dornegg, jüngeres Geschwister von Lena (38), etwa Anfang dreißig, Jugendfreund von Tarek Sonnberg (29). Sie hat den Hof im Frühjahr nach Walters Tod übernommen und wohnt am Anfang in den zwei Zimmern über dem Hof, eine Tür neben Greta (`welt.json` `spielerstart`, Kanon `wohnung_ueber_dem_hof`). Sie ist **kein** gelernter Händler – alles, was sie kann, lernt der Spieler.

### 2.2 Was man wählt

| Wahl | Werte | Wirkung |
|---|---|---|
| **Name** | frei | Hofschild, Vertrag, Chronik. Familienname bleibt Dornegg. |
| **Anrede** | er · sie · neutral | Grammatik in allen Texten. Lenas „mein Bruder" wird „meine Schwester" oder „du". Keine Figur reagiert mechanisch anders. |
| **Vorgeschichte** | aus der Werkstatt · aus dem Verkauf · von woanders | Ändert Worte, nicht Zahlen: Bruno redet sofort Fachsprache, Vera Halm erkennt eine Kettenkollegin, bei „von woanders" erklären alle mehr. Die Einführung überspringt je zwei Hinweise, die man schon kennt. **Kein Fertigkeitsbonus.** |
| **Ankunftswagen** | alter Kleinwagen · alter Kombi · kein Wagen | Privatvermögen, nicht Bestand (Abschnitt 6). |
| **Gesicht** | sechs Platzhalter | Nur Darstellung (V2). |

**Offen:** Die Weltbibel schreibt „Bruder". Die wählbare Anrede kostet drei Textvarianten für alle Sätze mit Anrede – Aufwand in K4 und U1. Vorschlag: wählbar, weil Anrede die billigste Form von Identifikation ist; Entscheidung beim Inhaber (Abschnitt 14).

### 2.3 Was die Welt über sie weiß

Niemand begegnet der Figur neutral. Das ist der Trick, mit dem eine Figur ohne Werte trotzdem Gewicht hat:

| Figur | Weiß |
|---|---|
| Greta | Alles aus der Kindheit, nichts über das Leben in Lindhafen. Fragt nie direkt. |
| Lena | Die alten Streitpunkte, die eigenen Zahlen, warum sie verkaufen wollte. |
| Tarek | Wer man mit siebzehn war – und erwartet, dass man es noch ist. |
| Elfi Trommer | Das Kind, das frühmorgens Brötchen holte. Ihr Morgensatz misst den Abstand zwischen damals und heute. |
| Rolf Teichmann | Den Familiennamen – und was er ihm angetan hat. |
| Vera Halm | Die öffentlichen Zahlen des Hofs. Nichts über die Person. |

### 2.4 Wie sie sich verändert – ohne Werteblock

Es gibt bewusst **keine** Attribute wie Charisma, Ausdauer oder Gesundheit. Was die Figur kann, steht in den sieben Meisterschaftsbereichen des Kanons und ist Können des Spielers (K3). Verändern tut sich die Figur auf vier Arten:

1. **Chronik.** Jede private Entscheidung mit Gewicht schreibt einen Satz in die Lebenshistorie (`chronikeintrag_privat`), getrennt von der Geschäftsrekordtafel (K3).
2. **Ruf im Viertel.** Was Walbek über sie sagt, steht als Satz in Elfis Morgensatz und in Gretas Tischgesprächen – gespeist aus den Reputationsachsen des Kanons, nie als eigene Zahl.
3. **Wortwahl.** Nach fünfzig offengelegten Verkäufen sagt die Figur „ich zeige Ihnen das" statt „das ist normal". Nur Text, an Statistiken gekoppelt.
4. **Erscheinung.** Kleidung und Hofwagen ändern sich mit Rang und Wohnstufe (Platzhalter-Optik). Kein Rang hängt an Kleidung.

Der einzige veränderliche Zustand ist die **Erholung** – ein Wort, kein Balken (Abschnitt 4).

---

## 3. (c) Wohnen als sichtbarer Fortschritt

### 3.1 Die Privatkasse – woher das Geld kommt

Betriebskasse und Privatkasse sind getrennt wie im echten Einzelunternehmen. Die Privatkasse wird **ausschließlich** aus der Entnahme des Inhabers gefüllt, die K1 und K10 schon als Fixkosten des Betriebs führen (`betrieb.json`, Posten `inhaberentnahme`, 1.600 € beim Hinterhof bis 4.400 € bei der Institution, je Marktmonat). Damit ist Leitplanke 6 strukturell erfüllt: Privatleben gibt nur aus, was der Betrieb vorher als Kosten getragen hat.

* **Lebenshaltung:** pauschal **1.050 € je Marktmonat** (SCHÄTZUNG nach der Größenordnung der Konsumausgaben Alleinlebender ohne Wohnen, Destatis; in dieser Sitzung nicht neu abgerufen). Abgebucht ohne Handlung – kein Einkaufen, kein Kochen.
* **Entnahmestufe:** knapp (×0,75), üblich (×1,0), großzügig (×1,25), höchstens einmal je Marktmonat änderbar. „Knapp" ist die Maßnahme, die K10 bei Liquiditätsnot „die ehrlichste und unangenehmste" nennt.
* **Privateinlage:** Erspartes kann jederzeit zurück in den Betrieb – Nullsumme, kein Zins (`privateinlage_geleistet`).
* **Zeitregel:** Privates Geld läuft in Marktzeit wie jede Miete (K1 `zeit.in_marktzeit`), private Zeit in Spieltagen.

### 3.2 Die vier Wohnstufen

| Nr | Stufe | Ort | einmalig | laufend/MM | Rückfluss | ab Rang | Erholung (A·E·R)¹ | Was man sieht |
|---|---|---|---|---|---|---|---|---|
| 1 | **Zwei Zimmer über dem Hof** | `wohnung_ueber_dem_hof` | 0 € | 250 € | 0 € | Start | 3 · 5 · **2** | Matratze, Kartons, nachts die Nordkranz-Werbung an der Decke |
| 2 | **Die Wohnung, ausgebaut** | `wohnung_ueber_dem_hof` | 14.500 € | 250 € | 0 € | Hinterhof + Greta Stufe 1 | 3 · 5 · 1 | Schallschutzfenster, Walters Schreibtisch am Fenster |
| 3 | **Wohnung am Seeweg** | `wohnung_seeweg` | 3.360 € | 960 € | 2.160 € (Kaution) | Kleinhändler | 3 · **4** · 1 | Balkon zum Wasser, Arbeitsschuhe im Flur |
| 4 | **Haus am Birkenhang** | `haus_birkenhang` (neu) | 102.000 € | 1.649 € | 68.000 € (Eigenkapital) | Fachhändler + 84 Tage ohne Liquiditätswarnung | 3 · 5 · 1 | Garage mit Werkbank, ein Zimmer für Greta |

¹ A = Arbeitsabende in Folge bis „angespannt", E = bis „erschöpft", R = Ruheabende in Folge bis „ausgeruht". Herkunft aller Beträge: SCHÄTZUNG, einzeln begründet in `privatleben.json`. Die laufenden Kosten der Hofwohnung sind am 2026-11-28 von 380 auf 250 € gesunken: Sie gehört zum Betrieb, es fallen nur Nebenkosten an; abgestimmt mit der Entnahme auf dem Hinterhof (1.300 €, K1 Abschnitt 23). Das Haus: Kaufpreis 340.000 €, 20 % Eigenkapital, rund 10 % Kaufnebenkosten (Grunderwerbsteuer je Land 3,5 bis 6,5 %, Notar und Grundbuch rund 2 %, Makler bis 3,57 % – Größenordnungen, kein Rechtsrat), Darlehen 272.000 € zu 3,6 % Zins und 2 % Tilgung = 1.269 € Rate plus 380 € Nebenkosten und Rücklage.

### 3.3 Warum das kein Upgrade-Pfad ist

Die Weltbibel hat den Kern schon gesetzt: *„Der Weg zur Arbeit ist vierzehn Stufen lang. Genau das ist das Problem."* und für den Seeweg *„Die Miete ist das Doppelte und die Fahrt vierzig Minuten."* Daraus wird eine echte Abwägung:

* **Hofwohnung:** Arbeitsabende sind billig (kurzer Weg), Erholung ist schwer (Hofgeräusch): ein einzelner freier Abend bringt höchstens „normal", erst zwei in Folge – oder Samstag und Sonntag – bringen „ausgeruht".
* **Ausgebaut:** Die Fenster halten den Hof draußen; ein freier Abend reicht. Man bleibt bei Greta. Das ist der Weg des Erfolgs „Geblieben".
* **Seeweg:** Erholung leicht, aber lange Wochen werden teurer – schon der vierte Arbeitsabend in Folge führt zu „erschöpft". Wer am See wohnt und durcharbeitet, hat nichts gewonnen.
* **Haus:** Erholt wie am Seeweg, ohne dessen Preis für lange Wochen. Mehr bringt es nicht. **Das Haus ist so gut wie die ausgebaute Hofwohnung – man kauft es, weil man es will.**

**Die Regel, dass Wohnen nie Pflicht ist, hat drei Beweise:**

1. Keine Wohnstufe hat einen Erholungszuschlag (`zuschlag_pp = 0`, vom Prüfskript erzwungen). Sie ändert nur die Zahl der freien Abende, die man braucht.
2. Mit der Startwohnung reicht ein freier Abend unter der Woche plus Sonntag für ein Mittel ohne Abzug (Abschnitt 4.4, gerechnet: 0,0 Punkte).
3. Nur vier der 24 Erfolge dieses Kapitels (und `zuhause` aus K3) verlangen einen Umzug oder Ausbau; das Prüfskript erlaubt höchstens vier.

### 3.4 Was die Privatkasse trägt

Rest je Marktmonat bei Entnahme „üblich" (Prüfskript, aus `betrieb.json` gerechnet):

| Wohnstufe | Hinterhof | Kleinhändler | Fachhändler | Vertragspartner | Spezialist | Haus mit Namen | Institution |
|---|---|---|---|---|---|---|---|
| Hofwohnung | **170** | 1.570 | 1.370 | 1.770 | 2.170 | 2.570 | 2.970 |
| ausgebaut | 170 | 1.570 | 1.370 | 1.770 | 2.170 | 2.570 | 2.970 |
| Seeweg | −410 | **990** | 790 | 1.190 | 1.590 | 1.990 | 2.390 |
| Haus | −1.099 | 301 | **101** | 501 | 901 | 1.301 | 1.701 |

Fett ist der Mindestrang jeder Stufe. Das Prüfskript verlangt, dass ab dem Mindestrang nie ein negativer Rest entsteht – und dass schon die Startwohnung beim Startrang nicht in die Schulden führt (170 € Rest: knapp, aber positiv; das passt zu „Kasse reicht für wenige Wochen" der Weltbibel). Die eigenwillige Stufe Fachhändler (2.800 € unter Kleinhändler 3.000 €) ist eine Festlegung aus K1; sie macht das Haus beim Fachhändler eng (101 €), aber nicht negativ.

**Wie lange das Haus dauert:** Bei 102.000 € Einmalkosten und Rang Spezialist spart man in der Hofwohnung 2.170 € je Marktmonat → 47 Marktmonate = 188 Spieltage ≈ **31 Stunden** (bei 10 Minuten je Spieltag); am Seeweg 1.590 € → 257 Spieltage ≈ **43 Stunden**. Wer in der Hofwohnung bleibt, kauft zwölf Stunden früher. Das ist die Art Rechnung, die das Spiel offen zeigen soll: Wohnen ist eine Entscheidung mit Preis in Zeit.

### 3.5 Regeln

* Keine Einrichtungsarbeit, kein Möbelschieben, keine Deko-Punkte. Ein Ausbau ist ein Betrag und zwei Spieltage Bauzeit.
* Zurück geht immer: Greta hat das Zimmer nie vermietet. Die Chronik schreibt „zurück nach Walbek", nicht „gescheitert".
* Keine private Verlustbedingung. Reicht die Privatkasse nicht, kommt eine Vorwarnung mit einem Marktmonat Vorlauf und zwei Wegen (Entnahme hoch oder kleiner wohnen).
* Kein Immobilienhandel: keine Wertsteigerung, keine Mieteinnahmen (Leitplanke 2).

---

## 4. (d) Erholung statt Bedürfnissen

### 4.1 Die vier Zustände

Die Zustände stehen im Kanon (`erholungszustaende`); dieses Kapitel gibt ihnen Zahlen. Die Verhandlungswerte übernimmt es aus K2 (`verhandlung.json` `erholungswirkung`, Zugeständnisbudget-Faktor 1,10 / 1,00 / 0,90 / 0,75), die Inspektionswerte legt es innerhalb der K9-Spanne fest (Erschöpfung kostet 10 bis 20 Punkte Erkennbarkeit, `inspektion.json`). Das Prüfskript gleicht beides ab.

| Zustand | Verhandlung (Zugeständnisbudget) | Inspektion (Erkennbarkeit von Hinweisen) | Gesprächshilfe | Summe | Obergrenze |
|---|---|---|---|---|---|
| **Ausgeruht** | +10 % | ±0 Punkte | markiert schwache Antwort | **+10** | 10 |
| **Normal** | ±0 | ±0 | markiert | 0 | 0 |
| **Angespannt** | −10 % | −10 Punkte | schweigt | −20 | 20 |
| **Erschöpft** | −25 % | −20 Punkte | schweigt | **−45** | 45 |

Kein Zustand verbietet eine Handlung. Man kann erschöpft verhandeln, prüfen, einkaufen. Man tut es schlechter – und der Spieler sieht, warum, weil der Zustand als Wort neben der Verhandlung steht (03 §4.10).

**Warum „ausgeruht" in der Inspektion nichts bringt:** K9 hat nur einen Abzug für Erschöpfung festgelegt, keinen Bonus. Das passt zur Absicht: Ausruhen macht nicht übermenschlich, es hält nur den Kopf klar. Der einzige positive Effekt der Freizeit ist der Verhandlungsspielraum – und der ist gedeckelt.

### 4.2 Was den Zustand ändert

Einmal je Spieltag, nach der einen Abendentscheidung (Kanon `welt.spieltag.phasen`: Abend = Abrechnung und Privatleben). Der neue Zustand gilt für den nächsten Spieltag.

* **Arbeitsabend:** Die Kette der Arbeitsabende in Folge wächst. Beim zweiten fällt „ausgeruht" auf „normal" (Erholung verbraucht sich). Bei A und bei E der Wohnstufe fällt der Zustand je eine Stufe, nie unter „erschöpft".
* **Ruheabend** – Ausruhen, jemanden treffen, ein Hobby, ein Fest oder der Sonntag: die Kette beginnt neu, der Zustand steigt eine Stufe, bis „normal"; bis „ausgeruht" erst nach R Ruheabenden in Folge.
* **Belastende Szene** (Lenas Streit am Küchentisch): ein Ruheabend ohne Stufengewinn – die Kette beginnt neu, der Zustand bleibt.
* **Sonntag** ist Ruhetag (Kanon `welt.kalender.ruhetag`) und zählt automatisch als Ruheabend. Wer will, arbeitet trotzdem („Sonntag im Büro").
* **Pause:** Während das Spiel aus ist, passiert nichts.

**Was ein Arbeitsabend bringt:** eine zusätzliche Büroaufgabe (Inserate, Rückrufe, Kalkulation). Die Abwägung ist nur echt, wenn der Abend einen Gegenwert hat; welchen genau, legen 03 und K10 fest.

### 4.3 Wie man auffüllt

| Weg | Dauer | Kosten | Wirkung |
|---|---|---|---|
| Ausruhen | 1 Abend | 0 € | Ruheabend |
| Jemanden treffen | 1 Abend | 0 € (Essen mit Lena 85 €) | Ruheabend und, wenn die Figur Zeit hat, eine Szene |
| Hobby | 1 Abend | 0 bis 190 € | Ruheabend (Abschnitt 7) |
| Sonntag | automatisch | 0 € | Ruheabend ohne Entscheidung |
| Freies Wochenende | Sa + So | 0 € (die Samstagskunden) | zwei Ruheabende – in der Hofwohnung der kürzeste Weg zu „ausgeruht" |
| Kurzurlaub | 1 Spieltag weg | 450 € | danach „ausgeruht" in jeder Wohnung; 7 Markttage Standkosten laufen weiter |
| Urlaub | 3 Spieltage weg | 1.900 € | danach „ausgeruht" und eine Chronikseite; 21 Markttage Standkosten |

Urlaub ist damit ein Luxus, nie eine Notwendigkeit – er bringt nichts, was ein Wochenende nicht auch bringt, nur schneller und mit einer Geschichte.

### 4.4 Die Obergrenze – nachgerechnet

Die Aufgabe dieses Kapitels verlangt eine ausdrückliche Obergrenze, damit niemand gezwungen ist, Freizeit zu spielen. Es sind vier Grenzen, alle in `privatleben.json` `erholung.obergrenzen` benannt und vom Prüfskript für jede Wohnstufe und jeden Modus nachgerechnet:

| Grenze | Wert | Gerechnet | Bedeutung |
|---|---|---|---|
| **Spitzenwirkung** | ≤ 10 Prozentpunkte | **10,0** | Bester Zustand gegen „normal", beide Kanäle zusammen, plus alle Zuschläge aus Wohnen, Hobbys, Ausgaben (gerechnet: 0) |
| **Freizeitvorsprung** | ≤ 10 Prozentpunkte | **10,0** (größter Wert, Hofwohnung) | Jeden Abend frei gegen Mindestweg (Mittwoch und Sonntag frei), Mittel der Werktage |
| **Pflicht-Ruheabende** | ≤ 1 je Woche | **1** (in jeder Wohnstufe) | Kleinste Zahl freier Abende Montag bis Samstag, mit der das Mittel ohne Abzug ist – über alle 64 Wochenmuster gesucht |
| **Dauerarbeitsnachteil** | ≤ 45 Prozentpunkte | **45,0** | Nie aufhören, auch sonntags nicht – eine spürbare Folge, kein Verbot |

Die vollständige Rechnung (Mittel der Werktage über acht Wochen nach vier Wochen Einschwingen, Start „normal", Prozentpunkte Verhandlung plus Inspektion), Ausgabe des Prüfskripts:

| Wohnstufe / Modus | durcharbeiten | nur Sonntag frei | **Mindestweg** | Wochenende frei | ausgewogen | jeden Abend frei |
|---|---|---|---|---|---|---|
| Hofwohnung / voll | −45,0 | −32,5 | **0,0** | −14,2 | +3,3 | +10,0 |
| Hofwohnung / leicht | −20,0 | −10,0 | **0,0** | −6,7 | +3,3 | +10,0 |
| ausgebaut / voll | −45,0 | −32,5 | **+3,3** | −14,2 | +6,7 | +10,0 |
| Seeweg / voll | −45,0 | −32,5 | **+3,3** | −18,3 | +6,7 | +10,0 |
| Haus / voll | −45,0 | −32,5 | **+3,3** | −14,2 | +6,7 | +10,0 |
| jede Stufe / aus | 0,0 | 0,0 | 0,0 | 0,0 | 0,0 | 0,0 |

(Die Zeilen „leicht" für ausgebaut, Seeweg und Haus unterscheiden sich von der Hofwohnung nur im Mindestweg (+3,3) und im ausgewogenen Muster (+6,7); vollständig in der Ausgabe von `validate_privatleben.py`.)

**Was die Tabelle lehrt – und warum das gutes Design ist:**

1. **Ein freier Mittwoch schlägt ein freies Wochenende.** Mindestweg 0,0 gegen Wochenende −14,2: fünf Arbeitsabende am Stück kosten mehr als zwei freie Tage zurückbringen. Das ist eine lernbare Einsicht, keine Willkür – und sie stimmt mit dem Alltag vieler Selbstständiger überein.
2. **Der Workaholic ist nicht verboten, er ist sichtbar schwächer.** „Nur Sonntag frei" kostet im Mittel 32,5 Punkte: an den meisten Werktagen ist die Figur angespannt oder erschöpft. Wer so spielen will, kann es – er braucht mehr Gutachten und gibt mehr Nachlass. R4 §3.2: Energie soll Entscheidungen erzwingen, nicht Handlungen verbieten.
3. **Mehr Freizeit lohnt sich, aber begrenzt.** Von „ausgewogen" zu „jeden Abend frei" sind es 3,3 bis 6,7 Punkte – und dafür verzichtet man auf jede Büroaufgabe am Abend. Niemand muss Freizeit spielen, um konkurrenzfähig zu sein.

### 4.5 Warum das nie in eine Pflichtroutine kippt

* **Kein Balken, der ohne Handlung sinkt** (R4 §3.5 Regel 1). Der Zustand ändert sich nur durch die eigene Entscheidung.
* **Die Mindestlast ist klein und konstant:** ein Abend je Woche, vom ersten Tag bis zur hundertsten Spielstunde gleich. Anders als die *Stardew*-Energie wird die Erholung nicht im Spätspiel trivial und ist am Anfang keine Schikane (R4 §3.2: „genau falsch herum").
* **Die Abendentscheidung ist ein Klick.** Keine Tagesliste, kein Minispiel. 03 §4.10: genau eine Entscheidung je Abend.
* **Es gibt keine Erholungserfolge, die Mehrarbeit verlangen.** Die beiden K3-Serien `serie_abende_ohne_arbeit` und `serie_tage_ausgeruht` zählen Selbstbegrenzung; dieses Kapitel fügt keine Serie hinzu.
* **Modus „leicht"** hebt den Boden auf „angespannt" (−20 statt −45); **„aus"** hält die Figur immer „normal" und nimmt die Abendentscheidung ganz weg.

---

## 5. (e) Beziehungen

### 5.1 Wer und warum

F12 verlangt drei Personen im Minimalmodell; die Weltbibel hat ihnen Gesichter gegeben (`01-Weltbibel.md` §12: Familie Greta und Lena, Freund Tarek, Branche Bruno, Ilka und Norbert). Dieses Kapitel wählt:

| Figur | Art (`welt.json`) | Kreis | Anliegen |
|---|---|---|---|
| **Greta Dornegg** | familie | **Kern** | Dass der Hof weitergeht, niemand belogen wird – und jemand am Tisch sitzt, wenn sie kocht |
| **Tarek Sonnberg** | freundschaft | **Kern** | Ein Abend, an dem es nicht um Autos geht |
| **Bruno Kessel** | mentor | **Kern** | Dass das Handwerk bleibt und der Enkel seines Freundes nicht untergeht |
| Lena Dornegg | familie | erweitert | Dass ihr Geschwister nicht denselben Fehler macht wie der Vater – und ein Abend ohne Zahlen |
| Norbert Sahm | mentor | erweitert | Dass die Fahrzeuge im Becken bleiben – und dass jemand zuhört |
| Elfi Trommer | nachbarschaft | erweitert | Dass das Viertel bleibt, wie es war, und endlich jemand das Hoftor streicht |

**Warum diese drei im Kern:** R4 §6.4 beschreibt das Minimalmodell als „ein alter Freund, ein Familienmitglied, eine Figur aus der Branche". Greta wohnt eine Tür weiter, Tarek ist die Figur, „die man verlieren kann", Bruno ist Lehrer *und* Freund. **Lena** gehört nicht in den Kern, weil sie die Kampagne trägt (Buchhaltung, Quartalsgespräch, Nordkranz-Schreiben → K4) – ihre Kampagnenrolle läuft auch, wenn die private Stufe 0 bleibt. Ilka Marosch bleibt reine Geschäftsfigur; ihr Verhältnis zum Spieler ist schon „die teuerste stille Strafe des Spiels" und braucht keinen privaten Strang.

Modus **leicht** zeigt die drei Kernfiguren, **voll** alle sechs, **aus** keine Szenen (die Figuren bleiben Kontakte; Elfis Morgensatz bleibt, Weltbibel §13.4).

### 5.2 Stufen als Szenen

Jede Figur hat drei Stufen (K3 prüft `beziehungsstufe_erreicht.stufe` gegen 1 bis 3), jede Stufe ist **eine geschriebene Szene**, ausgelöst durch eine Bedingung nach `trigger_schema`. Die Auslöser verbinden Privatleben und Geschäft, ohne dass das eine das andere bezahlt:

| Figur | Stufe 1 | Stufe 2 | Stufe 3 |
|---|---|---|---|
| Greta | Küchentisch (ein Treffen) | Fotoalbum – *nach einer vollständigen Offenlegung* und einem weiteren Treffen; sie erwähnt nebenbei ihre Knie | Der Brief – *nach einer gefundenen Historienlücke*; nur wenn man von selbst die richtige Frage stellt (Inhalt K4) |
| Tarek | Wiedersehen (er ruft an) | Nachtfahrt nach Lindhafen – nach zwei Treffen „privat", ohne Auftrag | Bleiben? – nachdem man einen Termin für ihn abgesagt hat; keine richtige Antwort |
| Bruno | Ein Geräusch (ein Treffen) | Kartenabend bei Greta | Das Geständnis – nachdem man eine Notlösung eingebaut **und** offengelegt hat (Inhalt K4) |
| Lena | Café Dorneblick | Streit am Küchentisch – nach einer Liquiditätswarnung (belastende Szene) | Morgens am Hafenbecken |
| Norbert | Kaffee aus der Thermoskanne (Oldtimertreffen) | Erste Fundliste – nach zwei Treffen in der Halle | Der Ordner – nachdem man ein Museumsstück aufgenommen hat |
| Elfi | Morgensatz (Spielbeginn) | Die Warnung – nachdem das Hoftor gestrichen ist | Die Fürsprache – nach dem Hafenfest |

**Prüfbare Regel:** Keine Kernfigur verlangt für eine Stufe eine Privatausgabe, einen Umzug oder einen Ausbau. Jede Kernfigur ist mit der Startwohnung, ohne Geld und mit einem freien Abend je Woche auf Stufe 3 erreichbar. Elfi ist die einzige Figur, deren Stufe 2 an einer Ausgabe hängt (180 € für Farbe) – sie ist erweitert, und ihr Anliegen *ist* das Hoftor.

**Was die Stufen öffnen** steht in den anderen Kapiteln und wird hier nur benannt: Greta Stufe 2 und Tarek Stufe 2 öffnen die Einkaufsquelle „Tipp aus dem Bekanntenkreis" (K9 §2.12), Norbert öffnet die Klassikerschiene und die Albumachse „fundliste" (K3, Weltbibel). Das ist **Zugang**, keine Preiswirkung der Beziehung selbst. Es ist die engste Stelle von Leitplanke 6 und steht deshalb in den offenen Punkten.

### 5.3 Figuren fangen selbst an

Jede Kernfigur meldet sich höchstens alle 7 Spieltage von sich aus (`person_hat_angerufen`) – mit Einladung, Bitte, Rat oder einer Panne. Nie mehr als eine Einladung je Abend. Das ist der billigste Weg zu Unvorhersehbarkeit (R4 §3.3, *Paralives*) und der Grund, warum die Erfolge „Liegengeblieben" und „Dritter am Kartentisch" funktionieren: die Figur will etwas, zu einem Zeitpunkt, der nicht passt.

### 5.4 Vernachlässigung: Folge, nicht Strafe

Abkühlen (`beziehung_abgekuehlt`) entsteht nur aus **Entscheidungen**: abgesagte oder unbeantwortete Einladungen (`einladung_abgelehnt`) oder verletzte Werte. **Zeit allein kühlt nie ab**, die Pause schon gar nicht (`abkuehlung.verfall_durch_zeit = false`).

| Figur | Kühlt ab durch | Schwelle | Folge | Wiederannäherung |
|---|---|---|---|---|
| Greta | Werte: verschwiegene Mängel | 3 | Die Tür steht angelehnt statt offen; keine Bekanntenkreis-Tipps. Sie bleibt Familie, sie hört nur auf zu erzählen. | Den Mangel selbst ansprechen |
| Tarek | Absagen in Folge, nur Aufträge | 3 | Beim dritten Mal eine Absage, danach kein Anruf mehr; Fernkäufe über fremde Fahrer zum normalen Preis | Selbst anrufen, ohne Auftrag |
| Bruno | Werte: verschwiegene Notlösung | 2 | Arbeitet weiter für den Hof, erklärt aber nichts mehr, kein Kartenabend | Die Notlösung selbst zeigen |
| Lena | Absagen | 2 | Die Auswertung kommt per Post statt am Tisch – dieselben Zahlen, ohne Gespräch | Nach Lindhafen fahren, ohne Mappe |
| Norbert | Werte: Klassiker zerlegt | 1 | Keine Fundlisten mehr; die Halle bleibt offen, niemand redet | **Keine** – die eine endgültige Entscheidung, und das Spiel sagt es vorher |
| Elfi | – | – | Ihr Satz wird kürzer, wenn man ein Jahr nicht zum Hafenfest kommt | nicht nötig |

In jedem Fall: die Stufe sinkt um eins und **nie unter 1**, gespielte Szenen bleiben in der Chronik, kein Geld geht verloren. Was fehlt, ist ein Gespräch oder ein Zugang. Der Erfolg „Versöhnt" macht diese Regel sichtbar: er ist nur erreichbar, wenn man einmal etwas falsch gemacht hat.

### 5.5 Eine mögliche Partnerschaft

**Nicht im MVP** – F12-Standard und `welt.json` `nicht_enthalten.romantik`. Dazu kommt ein harter Grund: das Figurenbudget von 18 Personen ist mit der Weltbibel ausgeschöpft; eine Partnerfigur bräuchte eine neue Person. Falls der Inhaber sie später will, gelten diese Regeln (`partnerschaft.regeln_falls_spaeter`):

* eigene Figur mit Beruf außerhalb des Autohandels und eigenem Kalender; sie sagt auch ab;
* undurchsichtig statt Zähler – der Spieler soll nicht wissen, welche Handlung welche Wirkung hatte (R4: *Nivalis Nights*);
* keine Arbeitsübernahme im Betrieb (R4: Kritik an der „Fantasie unsichtbarer Arbeit" bei *Stardew Valley*);
* keine Bindung an Geschlecht oder Anrede der Spielfigur; Trennung ist kein Spielende; keine Kinder;
* eigene Prüfung mit Testlesern vor Veröffentlichung (XAG 123, R4 §5).

---

## 6. (f) Das eigene Auto

### 6.1 Der Zielkonflikt

Jedes Auto, das man selbst fährt, ist ein Auto, das nicht verkauft wird. Das Spiel zeigt deshalb immer **zwei Zahlen**: gebundenes Kapital und entgangenen Erlös. Drei Varianten:

| Variante | Eigentum | Wie | Was es kostet |
|---|---|---|---|
| **Ankunftswagen** | privat | Das Auto, mit dem man ankommt (Kleinwagen rund 2.400 €, Kombi rund 3.100 €, oder keiner) | 95 € je Marktmonat (SCHÄTZUNG: Versicherung, Steuer, Wartung); bindet kein Betriebskapital |
| **Privatwagen** | privat | Ein Bestandsfahrzeug wird übernommen (Kanon `privatwagen_behalten`). Die Privatkasse zahlt dem Betrieb den **Buchwert** (Einkauf plus Aufbereitung und Reparatur); der Betrieb macht keinen Rohertrag | 140 € je Marktmonat; der entgangene Erlös steht in der Chronik |
| **Dienstwagen** | Betrieb | Bleibt Betriebsvermögen, wird privat mitgefahren (`dienstwagen_festgelegt`). Kein Verkaufsplatz belegt, aber Kapital gebunden | Kapitalkosten + Wertverlust je km + Steuer auf die Privatnutzung nach der Ein-Prozent-Regel |

**Rechnung Dienstwagen** (Prüfskript rechnet nach): Buchwert 12.000 €, Listenneupreis 28.000 €, 900 km je Marktmonat.

| Posten | Formel | €/Marktmonat |
|---|---|---|
| Kapitalbindung | 12.000 × 7,5 % ÷ 12 (Zins aus K1 `standkosten.finanzierungszins_jahr`) | 75 |
| Wertverlust | 900 km × 0,10 € (SCHÄTZUNG) | 90 |
| Steuer Privatnutzung | 28.000 × 1 % × 30 % Grenzsteuersatz (PLATZHALTER) | 84 |
| **Summe** | | **249** |

249 € sind gut ein Drittel des Deckungsbeitrags eines Fahrzeugs im Grundgerüst (671 €, `godot/skripte/kalkulation.gd`). Das ist der Preis dafür, nicht im Kleinwagen vorzufahren.

**Steuerhinweis, ehrlich:** Die Ein-Prozent-Regel (monatlich 1 % des inländischen Bruttolistenneupreises als geldwerter Vorteil, auch beim Gebrauchten; § 6 Abs. 1 Nr. 4 EStG, für Elektrofahrzeuge geringere Sätze) ist bekannt und vor der Umsetzung zu prüfen. Die Entnahme eines Wirtschaftsguts ist umsatzsteuerlich eine unentgeltliche Wertabgabe (§ 3 Abs. 1b, § 10 Abs. 4 UStG); wie das mit der Differenzbesteuerung nach § 25a zusammenspielt, ist hier **ungeprüft**. Kein Rechtsrat.

### 6.2 Was das Auto über mich sagt – und was nicht

Das eigene Auto verändert **Worte, nie Zahlen**: kein Kunde kauft lieber, weil man einen Oberklassewagen fährt. Aber die Welt bemerkt es:

* Kleinwagen: Elfi – „Den fahren Sie immer noch? Das gefällt den Leuten hier."
* Behaltener Klassiker: Norbert – „Den haben Sie nicht verkauft. Gut."
* Oberklasse-Dienstwagen: Vera Halm – „Schöner Wagen. Steht der bei Ihnen auch so lange?"
* Kein Wagen: Tarek – „Ein Autohändler mit Busfahrkarte. Das erzähle ich keinem."

### 6.3 Regeln

* Höchstens ein Privat- oder Dienstwagen und ein Projektwagen gleichzeitig. Mehr gehört als Museumsstück in den Schauraum (K3 Sammlung), wo es sichtbar Kapital bindet.
* **Kein Privatverkauf mit Gewinn:** ein behaltener Wagen geht nur über den Betrieb zurück, zum Buchwert abzüglich Wertverlust. Sonst wäre der Privatwagen eine Geldquelle am Betrieb vorbei.
* Kein Pflichtauto: ohne Wagen fährt man Bus und Bahn; Seeweg und Haus sind dann eine Zeile länger im Morgenbrief.
* Rote Kennzeichen und Kurzzeitkennzeichen gelten für Überführungs- und Probefahrten, nicht für Privatfahrten – das Spiel bietet sie dafür nicht an.

---

## 7. (g) Hobbys und Nebeninteressen

Jedes Hobby ist ein Ruheabend mit Ort und meist mit Person – und hat eine Verbindung zum Handel, die **erzählt, nicht bezahlt**. Kein Hobby gibt Fertigkeiten, Preise oder Kunden.

| Hobby | Ort | Person | Kosten | Zeit | Wirkung | Verbindung zum Handel |
|---|---|---|---|---|---|---|
| **Oldtimertreffen** | Klassikerhalle Oberdorne | Norbert | 15 € | 1 Abend | Ruheabend, Norberts Stufen; gesehene Modelle bekommen im Nachschlagewerk den Haken „gesehen" – **ohne** Diagnosewissen | Klassikerschiene, Albumachse „fundliste", Scheunenfundtag im September |
| **Freier Fahrtag am Flugfeld** | Übungsplatz am alten Flugfeld (neu) | – | 190 € (SCHÄTZUNG) | 1 Abend | Ruheabend; der eigene Wagen fährt 120 km und verliert Wert | Die Autos fahren, die man bewertet; eine Zeile Wortwahl in der nächsten Probefahrt |
| **Schrauben am Projektwagen** | eigene Werkstatt nach Feierabend | Bruno | 60 € je Abend | 12 Abende je Projekt | Ruheabend; nach 12 Abenden fertig | Projektwagen bleibt privat; Verkauf nur über den Betrieb zum Buchwert – **Freizeitarbeit erzeugt keinen Gewinn** |
| **Fotos fürs Hofalbum** | Hof | Greta | 0 € | **0 Abende** – ein Klick bei der Übergabe | Foto von Käufer und Wagen ins Album, das Greta seit 1998 führt | Macht aus Verkäufen Erinnerungen; **kein** Inseratefoto (das ist Arbeit, K1/03) |
| **Kartenabend** | Gretas Wohnung | Bruno und Greta | 0 € | 1 Abend, donnerstags | Ruheabend und Treffen mit zwei Figuren | Branchengerüchte als Text, nie als Marktinformation mit Zahl |
| **Feste der Stadt** | Kippenfeld und andere | – | 25 € | 1 Abend je Fest | Ruheabend, Chronik (`stadtfest_besucht`) | Die klarste Abendentscheidung des Jahres: zwei Samstagskunden oder das halbe Viertel |

**Warum die Grenze beim Diagnosewissen:** K9 gibt je Bauteil bis zu 10 Punkte Diagnosebonus aus dem Nachschlagewerk. Würde das Oldtimertreffen Nachschlagewerk-Einträge mit Bauteilwissen füllen, wäre es ein Fertigkeitsvorteil durch Freizeit und damit ein Verstoß gegen Leitplanke 6 – und eine verdeckte Pflicht für jeden, der gut prüfen will. Deshalb nur der Haken „gesehen".

**Warum Schrauben trotzdem erholt:** Weil es ein Hobby ist, solange es ein privates Projekt ist. Wer am Bestandswagen schraubt, arbeitet – das ist ein Arbeitsabend.

---

## 8. (h) Geld ausgeben als Belohnung

### 8.1 Wofür

| Ausgabe | Kosten | Art | Person | Wirkung |
|---|---|---|---|---|
| Das Hoftor streichen | 180 € | einmalig | Elfi | Ihr Morgensatz ändert sich; das Tor sieht frisch aus. **Kein** Kundenstrom – das wäre Werbung (K10) |
| Treppenlift für Greta | 5.620 € | einmalig | Greta | Szene und eine Zeile in jedem späteren Gespräch. Hebt ihre Stufe **nicht** |
| Walters Uhr reparieren | 260 € | einmalig | Greta | Die Uhr liegt im Büro und zeigt die Spielzeit, wenn man sie anklickt |
| Essen mit Lena in Lindhafen | 85 € | je Anlass | Lena | Färbt die Szene ein, löst keine Stufe aus |
| Eine richtige Kamera | 850 € | einmalig | – | Hofalbum-Fotos schöner; **nicht** für Inserate |
| Mitgliedschaft Klassikerkreis | 5 €/MM | laufend | Norbert | Name auf der Liste, Einladung zum Jahrestreffen; Norberts Stufen hängen am Zuhören |
| Trikotsatz Jugendmannschaft | 420 € | einmalig | Jonas | **Ohne Logo** – Spende, keine Werbung. Mit Logo wäre es Betriebsausgabe (K10) |
| Geburtstagsgeschenk | 80 € | je Anlass | Kernfiguren | Eine Zeile Dank; einmal im Spieljahr je Figur; füllt keinen Zähler |
| Kurzurlaub · Urlaub | 450 € · 1.900 € | je Anlass | – | Abschnitt 4.3 |

**Treppenlift, Herkunft:** gerader Sitzlift für vierzehn Stufen um 9.800 € (SCHÄTZUNG) abzüglich des Zuschusses der Pflegekasse für wohnumfeldverbessernde Maßnahmen bis 4.180 € (§ 40 Abs. 4 SGB XI, Stand 2025 – vor Umsetzung prüfen). Der Zuschuss senkt den Preis; er ist kein Ertrag.

### 8.2 Wie es eine Entscheidung bleibt

1. **Jede Ausgabe ist eine Antwort auf ein Anliegen.** Der Treppenlift wird erst angeboten, nachdem Greta in der Szene „Fotoalbum" nebenbei ihre Knie erwähnt hat – vorher gibt es ihn nicht. Das Hoftor ist Elfis Anliegen seit dem ersten Morgensatz.
2. **Keine Ausgabe ist nötig**, um einen Erfolg außerhalb der Gruppe Privatleben, eine Stufe einer Kernfigur oder ein Kapitel zu erreichen. Von den 24 Erfolgen dieses Kapitels verlangen zwei eine Ausgabe (Hoftor, Treppenlift).
3. **Kein Statusladen.** Keine Uhren, Anzüge, Luxusgüter, die nur Status zeigen. Status ohne Geschichte wäre ein Geldgrab ohne Entscheidung.
4. **Kein Zeitdruck.** Keine Ausgabe ist „nur heute", nichts wird teurer, wenn man wartet.
5. **Keine Ausgabe bringt etwas zurück** – `geld_rueckfluss_eur = 0` bei allen zehn, vom Prüfskript erzwungen. Kein Rabatt, keine Kunden, kein Erholungszuschlag.
6. **Geld ausgeben fühlt sich wie Belohnung an, weil es teuer ist.** 5.620 € für Greta sind bei Rang Hinterhof 33 Marktmonate Rücklage (170 € Rest), beim Kleinhändler knapp vier. Genau dieser Unterschied ist der sichtbare Fortschritt: man kann sich leisten, jemandem zu helfen.

---

## 9. (i) Der Lebensweg als Spätspiel

### 9.1 Was bedeutet Erfolg nach 100 Stunden?

Nach K3 §11 steht nach 100 Stunden die Spitze der Erfolgsliste, der Rang „Institution", ein zweiter Hof. Privat bedeutet Erfolg etwas anderes: **wer am Tisch sitzt.** Drei Kernfiguren auf Stufe 3, ein Album voller Übergabefotos, ein Haus oder eine ausgebaute Wohnung, eine Chronik, die man lesen will. Das Spiel soll das am Ende zeigen können – als Seite, nicht als Punktzahl.

### 9.2 Vier Wege

| Weg | Was passiert | Nachfolger |
|---|---|---|
| **Weitermachen** | Der Standard: Quartalsziele mit je einer neuen Regel (F11), kein Ende | – |
| **Übergabe** | Die Figur gibt die Hofleitung ab und bleibt Inhaberin im Hintergrund; der Spieler führt danach den Zweigbetrieb oder die Klassikerschiene | Jonas (wenn er seinen eigenen Bereich hat) oder Tarek (wenn er geblieben ist) |
| **Verkauf** | Der Hof wird verkauft – an Nordkranz oder an niemanden. Ende mit Epilog, Spielstand bleibt | Vera Halm |
| **Rückzug ins Klassikergeschäft** | Der Hof bleibt, die Figur zieht sich in die Klassikerhalle zurück – der Weg, den Udo Lenkeit sich wünscht | Jonas |

Voraussetzung: Kampagnen-Epilog erreicht **und** Rang „Haus mit Namen". Jeder Weg endet mit einem geschriebenen **Zeitsprung** („Zehn Jahre später"), zusammengesetzt aus Chronik und Statistiken – eine Seite Text, kein simuliertes Jahrzehnt. Danach kann man weiterspielen.

### 9.3 Ehrliche Einschätzung: sollten wir das bauen?

**Teilweise ja, das Große nein.**

* **Das Zeitmaß gibt kein Generationenspiel her.** 100 Spielstunden sind bei 10 Minuten je Spieltag rund 600 Spieltage – knapp zwei Spieljahre im Kalender (K1: 336 Spieltage je Spieljahr). In zwei Jahren übergibt niemand an die nächste Generation. Altern, Kinder, Erben spielen würde die Zeitrechnung brechen oder Jahre in Minuten pressen.
* **Es würde Romantik voraussetzen** (Kinder), die F12 ausschließt, und neue Figuren, die das Budget nicht hat.
* **Was trägt, ist die Entscheidung**, nicht die Simulation. Der Spieler soll am Ende wählen können, was aus dem Hof wird, und lesen, was daraus geworden ist. Das kostet vier Epilogtexte (Größenordnung 2.000 bis 4.000 Wörter, gemessen an R4 §4.1) und ein Ereignis (`lebensweg_entschieden`).
* **Die Übergabe an Jonas ist das stärkste Bild des Spiels:** der Azubi, der am Anfang einen Kratzer verschwiegen hat, übernimmt den Schlüssel. Das Symbol des ersten K3-Erfolgs („Das Erbe": Schlüsselbrett mit einem leeren Haken) findet hier sein Gegenstück.

**Empfehlung:** bauen, aber klein und spät – eine Entscheidung, vier Wege, je ein Epilogtext. Nach Version 1.0 oder als Teil des Spätspiels in M5, **nicht im MVP** (`lebensweg.baustatus = "spaeter"`). Der eine Erfolg, der daran hängt (`den_schluessel_weitergeben`), ist mit `abhaengig_von: lebensweg` gekennzeichnet.

---

## 10. (j) 24 Erfolge zum Privatleben

### 10.1 Abstimmung mit K3

K3 hat acht Privatleben-Erfolge im Hauptset (`erster_feierabend`, `am_kuechentisch`, `werkstatt_bleibt_zu`, `alte_freunde`, `der_bleibt`, `quartal_bei_kraeften`, `zuhause`, `menschen_vor_geschaeft`). Sie decken die **Grundhandlungen** ab: einmal ausruhen, einmal jemanden treffen, einmal umziehen. Dieses Kapitel ergänzt 24, die **Geschichten** erzählen – jeder verknüpft zwei Dinge, die nur in diesem Spiel zusammenkommen. Zusammen sind es 32 Privatleben-Erfolge.

Gleiche Felder wie `erfolge.json` (`id`, `gruppe`, `name_de/en`, `beschreibung_de/en`, `bedingung`, `erwartete_quote_prozent`, `zeitpunkt`, `verborgen`, `steam_icon_hinweis`, `begruendung`, `kernauswahl`), Gruppe `privatleben`, Zeitpunkte aus K3, plus `steam_hauptset_vorschlag`. Das Prüfskript sichert: keine ID-Kollision mit K3, keine wortgleiche Bedingung, keine Zählleiter (zwei Erfolge, die sich nur in einer Zahl unterscheiden), kein Ereignis mit `anzahl` über 3, keiner verborgen.

**Abgrenzung zu den nächsten Verwandten in K3:** `alte_freunde` (irgendeine Figur Stufe 3) gegen `die_richtige_frage` (Greta Stufe 3 über die Historienlücke) und `drei_menschen` (alle drei Kernfiguren); `menschen_vor_geschaeft` (irgendeine Absage) gegen `liegengeblieben` (Tareks Panne, die er selbst meldet); `zwei_zucker` (fünfmal Bruno) gegen `dritter_am_kartentisch` (der eine Abend auf Walters Stuhl); `der_bleibt` (Wagen behalten) gegen `wieder_auf_den_hof` (ihn wieder hergeben, weil der Hof das Kapital braucht); `zuhause` (wegziehen) gegen `geblieben` (ausbauen) und `noch_immer_zum_kaffee` (wegziehen und trotzdem kommen).

### 10.2 Die Liste

| ID | Name de / en | Bedingung (trigger_schema, gekürzt) | Quote | Zeitpunkt | Die Geschichte |
|---|---|---|---|---|---|
| `geblieben` | **Geblieben** / Stayed | `wohnstufe_erreicht` (stufe = hofwohnung_ausgebaut) | 14 % | Std. 10–30 | Bleiben ist auch eine Entscheidung – für Gretas Kaffee und gegen den See |
| `eigene_vier_waende` | **Eigene vier Wände** / Four Walls of Your Own | `wohnstufe_erreicht` (stufe = haus_birkenhang) | 6 % | Std. 30–60 | Hunderttausend Euro aus der eigenen Entnahme – für ein Haus, das nichts besser macht |
| `abstand` | **Abstand** / Distance | FOLGE: Umzug an den Seeweg → in 7 Tagen NICHT `abend_entschieden` (arbeiten) | 11 % | Std. 10–30 | Nutzt man den Abstand, für den man umgezogen ist? |
| `noch_immer_zum_kaffee` | **Noch immer zum Kaffee** / Still Coming for Coffee | FOLGE: `wohnung_gewechselt` → `person_getroffen` (Greta) | 16 % | Std. 10–30 | Wegziehen heißt nicht weggehen |
| `erst_schlafen` | **Erst schlafen, dann verhandeln** / Sleep on It | FOLGE: angespannt → ausruhen → `verhandlung_ohne_nachlass_gewonnen` | 22 % | Std. 3–10 | Aufhören als Verhandlungstechnik |
| `jonas_hat_den_laden` | **Jonas hat den Laden** / Jonas Is Minding the Shop | `eigener_urlaub_genommen` (vertretung = Jonas) | 9 % | Std. 10–30 | Urlaub ist teuer, Vertrauen ist teurer |
| `wieder_bei_kraeften` | **Wieder bei Kräften** / Back on Your Feet | FOLGE: → erschöpft → ausgeruht | 24 % | Std. 3–10 | Anerkennung für den Weg zurück statt Vorwurf für den Absturz |
| `die_richtige_frage` | **Die richtige Frage** / The Right Question | `beziehungsstufe_erreicht` (Greta, 3) | 15 % | Std. 10–30 | Greta erzählt nur, wenn man von selbst fragt |
| `versoehnt` | **Versöhnt** / Reconciled | FOLGE: `beziehung_abgekuehlt` (Lena) → `beziehungsstufe_erreicht` (Lena) | 7 % | Std. 10–30 | Nur erreichbar, wenn man einmal etwas falsch gemacht hat |
| `dritter_am_kartentisch` | **Dritter am Kartentisch** / Third at the Card Table | `person_getroffen` (Bruno, thema = kartenabend) | 26 % | Std. 3–10 | Vierzig Jahre Kartenabende, Walters Stuhl ist frei |
| `drei_menschen` | **Drei Menschen** / Three People | UND: Stufe 3 mit Greta, Tarek, Bruno | 5 % | Std. 30–60 | Das ganze Minimalmodell, rund dreißig freie Abende – eine Haltung, keine Fleißarbeit |
| `liegengeblieben` | **Liegengeblieben** / Broken Down | FOLGE: Tarek ruft an (panne) → `termin_abgesagt` (zugunsten Tarek) | 18 % | Std. 3–10 | Die Figur will etwas, zum falschen Zeitpunkt |
| `hafenfest` | **Lampions am Hafenbecken** / Lanterns at the Docks | `stadtfest_besucht` (hafenfest_walbek, begleitung Tarek) | 12 % | Std. 30–60 | Zwei Samstagskunden oder das halbe Viertel – jeden Juni wieder |
| `endlich_gestrichen` | **Endlich gestrichen** / Finally Painted | `privatausgabe_getaetigt` (hoftor_streichen) | 38 % | Std. 1–3 | 180 € und ein Sonntag; Elfi antwortet am nächsten Morgen |
| `vierzehn_stufen` | **Vierzehn Stufen** / Fourteen Steps | `privatausgabe_getaetigt` (treppenlift_greta) | 13 % | Std. 10–30 | Für die Figur der Weg zur Arbeit, für Greta der Weg nach Hause |
| `wieder_auf_den_hof` | **Wieder auf den Hof** / Back on the Lot | FOLGE: `privatwagen_behalten` → `privatwagen_abgegeben` (grund = kapital) | 12 % | Std. 10–30 | Der Zielkonflikt des eigenen Autos mit Anfang und Ende |
| `ausfahrt` | **Ausfahrt** / Club Run | `privatwagen_genutzt` (anlass = klassikerausfahrt) | 10 % | Std. 10–30 | Ein Auto fahren statt verkaufen |
| `feierabendprojekt` | **Feierabendprojekt** / Evening Project | `projektwagen_fertiggestellt` | 8 % | Std. 30–60 | Zwölf Abende an einem Wagen, der nicht verkauft werden muss |
| `grenzbereich` | **Grenzbereich** / At the Limit | `hobby_ausgeuebt` (rennstreckentag) | 17 % | Std. 3–10 | Einmal spüren, was die Autos können, die man täglich bewertet |
| `das_album_geht_weiter` | **Das Album geht weiter** / The Album Continues | FOLGE: Greta Stufe 2 → `hofalbumfoto_eingeklebt` (uebergabe) | 20 % | Std. 3–10 | Verkäufe werden Erinnerungen, das Album wechselt die Hand |
| `kaffee_aus_der_thermoskanne` | **Kaffee aus der Thermoskanne** / Coffee from the Flask | `hobby_ausgeuebt` (oldtimertreffen, Norbert) | 23 % | Std. 3–10 | Freizeit öffnet Türen, die kein Kontostand öffnet |
| `das_eigene_geld` | **Das eigene Geld** / Your Own Money | FOLGE: `liquiditaetswarnung` → `privateinlage_geleistet` | 9 % | Std. 3–10 | In der Not geht das Ersparte in den Betrieb |
| `den_guertel_enger` | **Den Gürtel enger** / Tightening the Belt | FOLGE: `liquiditaetswarnung` → `inhaberentnahme_geaendert` (gesenkt) | 25 % | Std. 1–3 | Die zweite Zahl aus V8, persönlich gemacht |
| `den_schluessel_weitergeben` | **Den Schlüssel weitergeben** / Handing Over the Keys | `lebensweg_entschieden` (weg = uebergabe) | 3 % | ab Std. 60 | Das Gegenstück zum ersten Erfolg „Das Erbe" – nur, wenn der Lebensweg gebaut wird |

Vollständige Bedingungen, Begründungen („bindet, weil …") und Symbolmotive in `privatleben.json` `erfolge_privat`.

### 10.3 Verteilung und die Steam-Frage

* **24 Erfolge, Median 13,5 %, Spanne 3 bis 38 %** (Prüfskript). Das liegt unter dem K3-Median von 26 %, weil Privatleben-Geschichten bewusst Zeit kosten. Zusammen mit K3 wären es 120 Erfolge im Erfolgsbuch, Median 22,0 % – innerhalb der K3-Vorgabe von 20 bis 45 %.
* **Keine Zählleiter.** Kein Erfolg verlangt eine Menge über drei; zehn sind Folgen (`folge`) mit zwei oder drei Schritten, einer davon (`abstand`) enthält ein Selbstbegrenzungsziel mit `zeitfenster` und `nicht`.
* **Acht mit `kernauswahl`** (analog K3: die Auswahl für eine kleinere Liste).
* **Die Steam-Grenze ist das eigentliche Problem.** K3 hat 96 Erfolge im Hauptset, die Grenze vor der Prüfung durch Valve liegt bei 100 (K3 §2). **Vorschlag:** alle 24 im Erfolgsbuch des Spiels; vier mit `steam_hauptset_vorschlag` ins Steam-Hauptset (`versoehnt`, `drei_menschen`, `endlich_gestrichen`, `vierzehn_stufen` – damit genau 100); die übrigen 20 nur im Spiel oder nach Valve-Prüfung. Entscheidung beim Inhaber, zusammen mit K3 offene Entscheidung Nr. 1.

---

## 11. (k) Was wir ausdrücklich nicht bauen

| Nicht gebaut | Grund |
|---|---|
| Hunger, Durst, Schlaf als Balken; Hygiene, Putzen, Kochen, Einkaufen | R4 §3.2 und §6.4: Sims- und Cosy-Kritik |
| Herzen, Zuneigungspunkte, Geschenke als Stufenfüller | R4 §3.3: Warenautomat-Effekt |
| Romantik, Heirat, Kinder im MVP | F12, `welt.json` `nicht_enthalten` |
| Verfall in der Pause – von Zuständen, Beziehungen, Wohnung | Kanon-Leitplanke 7, R8 §G.6 |
| Private Tagesaufgaben, Anwesenheitsserien, Belohnung für Spielzeit | R4 §6.6, R5 §9.4 |
| Statusladen, Kleidung mit Werten | Status ohne Geschichte |
| Immobilienhandel, Mieteinnahmen, Wertsteigerung | Leitplanke 2: keine unendliche passive Geldquelle |
| Lotto, Tombola, Wetten am Fahrtag – auch nicht als Deko | `welt.json` `nicht_enthalten.gluecksspiel` |
| Krankheiten der Spielfigur, Arztbesuche, Diagnosen | `welt.json` `nicht_enthalten.klinische_etiketten`; Erschöpfung ist ein Zustand, keine Krankheit |
| Pendeln und Tanken als Spielhandlung | R4 §6.4 |
| Altern, Erben, Weiterspielen als eigenes Kind | Zeitmaß und Figurenbudget (Abschnitt 9.3) |
| Teamessen aus Privatgeld | Wirkt auf Mitarbeiterstimmung und wäre damit ein Geschäftsvorteil aus Privatgeld; gehört als Betriebsausgabe zu K10 |
| Erholungszuschläge aus Wohnung, Bett, Kaffeemaschine | Würde Freizeit zur Pflicht machen; `zuschlag_pp = 0` erzwungen |

---

## 12. Schnittstellen zu den anderen Kapiteln

| Kapitel | Was K5 bekommt | Was K5 liefert |
|---|---|---|
| **00 Kanon** | `erholungszustaende`, 15 Privatleben-Ereignisse, 17 Statistiken, Schnittstellen `erholung` und `privatleben_wirkung` | 12 Ereignisse, 9 Statistiken, 2 Orte in `k5_privatleben.json`; Aufzählungswerte für die Parameter vom Typ `aufzaehlung` |
| **01 Weltbibel** | Figuren mit Stufen, Orte, Jahreskalender, Beziehungsarten | Auswahl der Kern- und erweiterten Figuren; Szenen-IDs je Stufe |
| **K1 Preise** | Entnahme je Rang, Finanzierungszins 7,5 %, Zeitregel Marktzeit | – (K1 bleibt unverändert) |
| **K2 Verhandlung** | Zugeständnisbudget je Zustand | Der Zustand, der dort wirkt; Prüfskript gleicht ab |
| **K3 Erfolge** | Gruppe `privatleben`, Zeitpunkte, Feldformat, 8 bestehende Erfolge | 24 Erfolge zum Zusammenführen; Steam-Vorschlag |
| **K4 Quests** | Szeneninhalte von Greta Stufe 3 und Bruno Stufe 3, Lenas Kampagnenrolle | Die Auslöser dieser Stufen aus Privatleben-Sicht. **Abzustimmen:** K4 führt `figurenachse_geaendert` mit Zahlen |
| **K9 Inspektion** | Spanne der Erschöpfung (10 bis 20 Punkte), Quelle „Tipp aus dem Bekanntenkreis" ab Stufe 2 | Inspektionswerte je Zustand (−10, −20) |
| **K10 Betrieb** | Posten `inhaberentnahme`, Maßnahme „Entnahme kürzen" | Ereignis `inhaberentnahme_geaendert`; was ein Arbeitsabend bringt, bleibt bei K10/03 |
| **03 Bedienkonzept** | Bildschirm `privat` (§4.10), Texte `privat.*` in `ui_texte.json` | Die drei Kernfiguren für Zeile D: Greta, Tarek, Bruno |
| **04 Architektur** | Modul `privat/`, Trigger-Auswerter | Alles als Daten; keine Sonderabfrage |

---

## 13. Prüfung

`python3 tools/validate_privatleben.py` – echtes Ergebnis vom 2026-11-28:

```
IN ORDNUNG: 0 Fehler, 0 Warnungen, 2 Hinweise.
  [HINWEIS] erfolge_privat: 4 Erfolge brauchen Umzug/Ausbau, 2 eine Privatausgabe
  [HINWEIS] erholung: Spitzenwirkung 10.0 pp (Grenze 10), groesster Freizeitvorsprung
            10.0 pp (Grenze 10), hoechstens 1 freier Abend je Woche noetig (Grenze 1),
            Dauerarbeit kostet hoechstens 45.0 pp (Grenze 45).
Erfolge K5: 24, Median 13.5 %, Spanne 3 bis 38 %, Kernauswahl 8, Steam-Hauptset-Vorschlag 4.
Zusammen mit K3: 120 Erfolge im Erfolgsbuch, Median 22.0 %, Privatleben 8 + 24 = 32.
Dienstwagen-Beispiel: Kapital 75 + Wertverlust 90 + Steuer 84 = 249 EUR je Marktmonat.
```

`python3 -m unittest tools.test_validate_privatleben` – **51 Tests, OK**. Jeder Test, der eine Prüfung behauptet, baut den Fehler absichtlich ein: zu starker Bestzustand, Abweichung von K2, eine Wohnstufe, die Freizeit zur Pflicht macht, Erholungszuschlag aus einer Wohnung, Inspektionsbonus außerhalb K9, Privatausgabe mit Rückfluss, Einnahmefeld, Wohnung mit Wertsteigerung, verbotene Wirkung im Text, falsches Dienstwagenbeispiel, Privatwagen mit Gewinn, Wohnstufe zu teuer für ihren Rang, ID-Kollision mit K3, wortgleiche Bedingung, Zählleiter, Mengenleiter, unbekannte Ereignisse, Personen, Feste, Wohnstufen und Aufzählungswerte, Kernfigur mit Geldbedingung, vier Kernfiguren, fehlende Stufe, Verfall durch Zeit, CR statt LF.

`python3 tools/kanon_check.py` mit der neuen Vorschlagsdatei: keine Fehler.

**Was das Prüfskript nicht beweist:** dass sich die Abende im Spiel gut anfühlen. Die Zahlen beweisen nur, dass Freizeit nicht Pflicht *sein kann*. Ob der Spieler sie trotzdem als Pflicht *empfindet* – etwa, weil die Abendfrage jeden Tag erscheint –, zeigt erst ein Spieltest (R5 §4.4).

---

## 14. Offene Punkte und Entscheidungen des Inhabers

| Nr | Frage | Vorschlag (gilt ohne Antwort) |
|---|---|---|
| 1 | **24 Erfolge und die Steam-Grenze von 100.** | Alle im Spiel, vier ins Steam-Hauptset, Rest nach Valve-Prüfung oder nur im Spiel. Mit K3 Nr. 1 zusammen entscheiden. |
| 2 | **Wählbare Anrede** statt fester „Bruder" aus der Weltbibel. | Wählbar; drei Textvarianten in K4/U1 einplanen. |
| 3 | **Bekanntenkreis-Tipp (K9) ab Stufe 2** ist ein Zugang mit niedrigerem Preisniveau – die engste Stelle von Leitplanke 6. | So lassen: der Zugang entsteht aus Szenen, nicht aus Geld, und die Preise der Quelle gelten für jeden, der sie hat. |
| 4 | **K4 `figurenachse_geaendert`** (Zahlen von/nach) gegen K5-Stufen (Szenen). | Getrennt halten: K4-Achsen sind Vertrauen in der Kampagne, K5-Stufen sind das Private. Wenn es dieselbe Beziehung sein soll, braucht es eine gemeinsame Quelle. |
| 5 | **Lebensweg** bauen? | Klein und spät (M5 oder nach 1.0), nicht im MVP. |
| 6 | **Testleser** für Treppenlift (Alter), Lenas Streit (Familienkonflikt), Brunos Geständnis (Schuld). | Offen – R4 §6.7 Frage 6, das kann Claude nicht entscheiden. |
| 7 | **Lebenshaltung 1.050 €** und alle Wohnkosten sind Schätzungen. | Vor der Umsetzung mit Destatis und regionalen Mietspiegeln prüfen; das Prüfskript zeigt sofort, ob eine Änderung die Privatkasse ins Minus treibt. |

---

## 15. Quellen

| Quelle | Wofür |
|---|---|
| `docs/INHABER-VORGABEN.md` V5, V6, V8 | Privatleben-Erfolge, Sog ohne Glücksspiel, zwei Zahlen |
| `docs/ENTSCHEIDUNGEN-OFFEN.md` F12 | Minimalmodell, Schalter, keine Romantik |
| R4 §3 (Privatleben in Geschäftsspielen), §5 (sensible Themen), §6.4–6.7 (Minimalmodell, Erfolge, Ausschlüsse) | Gefahren, Regeln, Belege zu Sims, Stardew, Spiritfarer, Wanderstop, Paralives, Nivalis Nights |
| R5 §6 (gesunder Sog), §9.4 (ausgeschlossene Techniken) | Pause ohne Verlust, keine Tagesaufgaben |
| R8 §C (Selbstbestimmungstheorie), §F (Überrechtfertigung), §G (harmonische und obsessive Leidenschaft), §J (Vorbild: `buyahouse` 46,1 %) | Grundfrage, Erfolge als Rückmeldung, Merkmalstabelle |
| `docs/kapitel/01-Weltbibel.md`, `daten/welt.json` | Figuren, Stufen, Orte, Jahreskalender |
| K1 `daten/preismodell.json` | Entnahme, Finanzierungszins, Zeitregel |
| K2 `daten/verhandlung.json` | Erholungswirkung auf das Zugeständnisbudget |
| K3 `docs/kapitel/K3-Erfolge-und-Sammlungen.md`, `daten/erfolge.json` | Gruppe, Format, bestehende Privatleben-Erfolge, Steam-Grenze |
| K9 `docs/kapitel/K9-Einkauf-und-Inspektion.md`, `daten/inspektion.json` | Erschöpfung in der Diagnose, Bekanntenkreis-Tipp |
| K10 `docs/kapitel/K10-Werkstatt-und-Betrieb.md`, `daten/betrieb.json` | Entnahme je Rang, „Entnahme kürzen" |
| `godot/skripte/kalkulation.gd` | Deckungsbeitrag 671 € je Fahrzeug |
| Rechtsgrundlagen (nicht in dieser Sitzung abgerufen, vor Umsetzung prüfen): § 6 Abs. 1 Nr. 4 EStG, § 3 Abs. 1b und § 10 Abs. 4 UStG, § 25a UStG, § 40 Abs. 4 SGB XI | Ein-Prozent-Regel, Entnahme, Pflegekassenzuschuss – kein Rechtsrat |
