# Kapitel K4 – Kampagne, Nebenquests und Geschichte

**Stand:** 2026-11-28 · **Kapitel:** K4 · **Regelversion:** `autohaus_regeln_v1`
**Dateien:** `daten/quests.json`, `daten/kanon_vorschlaege/k4_kampagne_quests.json`, Prüfskript `tools/validate_quests.py` mit `tools/test_validate_quests.py`
**Status:** *Vorschlag (Claude), autorisiert.* Bestätigt sind nur V1 bis V9 in `docs/INHABER-VORGABEN.md`. Alle Zahlen sind **Platzhalter**; Geldwerte kommen aus `daten/preismodell.json` (K1, nur gelesen). Die Standardvorschläge aus `ENTSCHEIDUNGEN-OFFEN.md` gelten unverändert: **F11** sechs Kapitel, 8 bis 12 Stunden, Wegwahl in Kapitel 5, zwei Enden, Kredit mit Zinsdruck statt harter Frist; **F12** Minimalmodell Privatleben, keine Romantik; **F6** Betrug möglich, nie leichter als Ehrlichkeit; **F4** 10 Minuten je Spieltag.

**Was dieses Kapitel benutzt:** Weltbibel W1 (`daten/welt.json`: 18 Figuren, 32 Orte, Rivale, Jahreskalender), Fahrzeugkatalog W2 (Modelle für die Questfahrzeuge), K1 (Wochengewinn und Belohnungsdeckel je Rang), K2 (das Verkaufsgespräch, in dem jede Quest-Verhandlung stattfindet), K3 (Geschichtserfolge, damit nichts doppelt belohnt wird), K5 (`daten/privatleben.json`: private Stufen und Szenen), K9 und K10 (Prüfschritte, Werkstatt), 03 Bedienkonzept (Auftragsbuch, „Dieser Auftrag läuft nicht ab"), 04 Architektur (Regel 5: jede Bedingung als Trigger).
**Was dieses Kapitel nicht festlegt:** Preise, Kurven und Wahrscheinlichkeiten (K1), Gesprächszüge (K2), Erfolge (K3), private Szenen und Abkühlregeln im Detail (K5), Werkstattzeiten (K10), Oberflächentexte (U1). Wo eine Zahl gebraucht wird, steht sie mit Herkunft da.

---

## 1. Der Auftrag in einem Satz – und der Befund dahinter

Der Inhaber will ausdrücklich eine Hauptquest und Nebenquests (V5) – etwas, das die direkten Vorbilder gar nicht haben: *Car For Sale Simulator*, *Supermarket Simulator* und *House Flipper* laufen ohne Rahmenhandlung (R4 §1.1). Die Spiele mit Handlung kommen aus Nachbargenres, und ihre belegten Fehler sind die Messlatte dieses Kapitels (R4 §1.5):

| Belegter Fehler | Wo | Was K4 dagegen tut |
|---|---|---|
| Hol-und-Bring als Haupthandlung | *Dave the Diver* („künstlich verlängert") | Jeder Schritt hat eine Tätigkeit; mindestens die Hälfte ist Händlerarbeit, sonst schlägt das Prüfskript an (Abschnitt 12) |
| Gleiche Ziele in jedem Szenario | *Two Point Hospital* | Jeder Akt bringt **eine neue Regel** (Feld `neue_regel_de`) |
| Zeitdruck ohne Ausweg | *Potionomics* („unnötig strafend") | Kein Auftrag läuft ab; der Kredit drückt über Zinsen, nicht über eine Frist (F11 Standard) |
| Story versiegt, Spiel läuft rahmenlos weiter | *Car Mechanic Simulator 2021* | Nach Akt 6 übernehmen Quartalsziele und offene Fäden (Abschnitt 3.7) |
| Starke Schleife, nichts Erinnerbares | *Big Ambitions* | Figuren mit Gründen, ein Geheimnis im eigenen Büro, Entscheidungen mit bleibender Spur |
| Moralische Schwarz-Weiß-Wahl | *Stardew Valley* (Barone selbst: „zu plakativ") | Franchise und Unabhängigkeit haben beide echte Vor- und Nachteile |

Der zweite Befund ist wirtschaftlich: K1 rechnet **174 Spieltage auf dem Hinterhof** (`preismodell.json → fortschritt_referenz`, Eigenkapital 18.000 → 55.000 € bei 1.493 € Wochengewinn). Die ganze Kampagne von rund 570 Minuten (57 Spieltage) liegt also auf Rang 1. Dort zahlt eine ehrliche Woche 1.493 € – und daran muss sich jede Questbelohnung messen lassen (Abschnitt 7). K1 sagt dazu selbst: Im langen ersten Abschnitt müssen „Quests, Hauptquest und Erfolge den Sog tragen – nicht das Geld" (K1 §17).

## 2. Leitregeln

1. **Händlerarbeit, keine Botengänge.** Jede Aufgabe ist Einkauf, Prüfung, Verkauf, Verhandlung, Werkstatt, Auktion oder Buchhaltung; „Beratung" (Gespräch) zählt nicht als Arbeit und darf höchstens die Hälfte der Schritte sein.
2. **Kein Zwang.** Kein Akt hat eine Frist, nichts verfällt. Jede Funktion, die ein Akt vorstellt, kommt auch über den Handel (`ohne_geschichte_ueber`). 35 von 36 Nebenquests sind ohne einen einzigen Akt erreichbar.
3. **Kein Auftrag läuft ab** (03 §4.11). Wunschtermine im Text („bis zum 14.") kosten bei Versäumnis höchstens eine Terminprämie, nie die Quest.
4. **Jede Entscheidung hat eine Folge,** und mindestens acht Entscheidungen sind nicht rückholbar (es sind 37, Abschnitt 6).
5. **Keine gute und keine böse Seite.** Die Wahl ist eine Abwägung mit Rechnung; das Spiel predigt nicht (Weltbibel §1.3).
6. **Geld ist gedeckelt** nach K1 (Anteil am Wochengewinn des Rangs); Sachbelohnungen vor Geld. Keine Quest, die Geld bringt, ist wiederholbar.
7. **Private Figuren bringen kein Geld und keinen Preisvorteil** (Kanon-Leitplanke „Erfolge und Privatleben verändern nie Geld, Preise …"). Sie öffnen Zugang, Information, Szenen.
8. **Beziehungen kühlen nur durch Handlungen ab,** nie durch Pause oder Zeit (R4 §3.5 Regel 6; K5 `beziehungsregeln`).
9. **Der Handel innerhalb einer Quest läuft unverändert durch K1 und K2.** Eine Quest setzt keinen Preis, erfindet keine Zahlungsbereitschaft und hebelt keine Standkosten aus. Sie liefert Anlass, Figur und Entscheidung.
10. **Alles ist Daten.** Freischaltung und Abschluss sind Trigger nach `kanon.trigger_schema`; das Prüfskript liest sie, das Spiel wertet sie aus (04 Regel 5).

---

## 3. (a) Die Hauptgeschichte: „Das Erbe an der Walbeker Straße"

### 3.1 Ausgangslage

Montag, 1. Oktober, Jahr 1. Der Spieler übernimmt das **Autohaus Dornegg**, Walbeker Straße 12: sieben Stellplätze, eine Hebebühne, ein Büro mit drei Aktenschränken – einer verschlossen. Dazu ein **Kredit bei der Regionalbank** (Platzhalter 38.000 €, `welt.json → spielerstart`), dessen Rate weiterläuft, **vier geerbte Fahrzeuge** mit unklarer Historie und ein Name, der in Walbek noch etwas wert ist und genau einen Skandal weit von der Wertlosigkeit entfernt steht.

Die vier geerbten Fahrzeuge (`quests.json → geerbte_fahrzeuge`) sind das Rätsel der Geschichte, und jedes trägt eine Lektion:

| Wagen | Modell (W2) | Lektion |
|---|---|---|
| Wagen 1 | Nirako Yurano, 2011 | Walters eigener Wagen – Familie gegen Kasse (`nq_walters_privatwagen`) |
| Wagen 2 | Vorlander Kurant, 1999, erste Serie | Der ehrliche erste Verkauf: Rost offenlegen und trotzdem verkaufen |
| Wagen 3 | Valtor Orventa, 1991 | Zwanzig Jahre nicht verkauft – die Fahrzeugreihe `nq_coupe_*` |
| Wagen 4 | Vorlander Veldo, 2010 | Steuerkettenjahrgang und ein Unfallschaden, der in keinem Papier steht – der Faden zum Geheimnis |

### 3.2 Das offene Geheimnis

**Der Vorgang Teichmann, 2008.** Walter Dornegg hat beim Verkauf eines Kombis an den Dachdeckermeister Rolf Teichmann einen Unfallschaden verschwiegen. Drei Menschen wussten es: Greta (hat geschwiegen, weil Walter sie bat), Bruno Kessel (hat den Schaden gesehen und nicht widersprochen) und Teichmann selbst, der den Wagen danach **ebenfalls ohne Hinweis** an einen Kollegen weiterverkauft hat. Die Altlast ist keine Akte, sondern ein Freundeskreis (Weltbibel §6.19). Zwei kleinere Geheimnisse laufen mit: Lena hat vor der Übernahme heimlich ein Angebot von Nordkranz eingeholt; Sibel Arlan hat Nordkranz die Filiale in Walbek finanziert und weiß, dass eine zweite geplant ist.

Die Geschichte deckt das Geheimnis nicht in einem Dialog auf, sondern über **Händlerarbeit**: Wer die Papiere von Wagen 4 prüft, findet die Lücke; wer ein Gutachten beauftragt, findet den alten Schaden; wer dann die richtige Frage stellt, bekommt von Greta den Schlüssel.

### 3.3 Die Gegenspielerin: Vera Halm und Nordkranz

Vera Halm, 46, Regionalleiterin von Nordkranz Automobile, elf Standorte. Keine Karikatur – sie hat **nachvollziehbare Gründe**:

- **Sie hat selbst erlebt, was mit kleinen Höfen passiert.** Das Autohaus ihres Onkels wurde 2011 von einer Kette gekauft; sie hat gelernt, „auf welcher Seite man überlebt". Ihr Angebot ist aus ihrer Sicht ein Rettungsring.
- **Sie bezahlt ihre Leute nach Standzeit, nicht nach Marge** – nach V8 die betriebswirtschaftlich richtige Entscheidung. Sie ist in jeder Kennzahl besser als der Hof.
- **Sie steht unter Druck von oben.** Die Zentrale setzt ihr Fristen, die mit dem Markt nichts zu tun haben; deshalb muss sie in Akt 5 plötzlich schnell sein. Im Dezember verhandelt sie schlechter als der kleine Hof (Weltbibel §5.4).
- **Sie spielt nach denselben Regeln** (`kanon.welt.rivale.spielt_nach_denselben_regeln`): Sie bietet auf der Auktion mit Limit, sie unterbietet offen und sagt warum, sie wirbt ab, sie kauft Informationen bei Küll – alles legal.
- **Sie mag den Hof** und sagt es nie. Wer sie respektvoll behandelt, bekommt im Spätspiel eine Verbündete gegen ihre eigene Zentrale – auf beiden Wegen.

Ihre Auftritte steigen in fünf Stufen (Weltbibel §5.5): Brief (Akt 1), Zeile über dem Hof im Portal (ab Akt 3 dauerhaft), Preiskampf (Akt 3), dasselbe Los (Akt 4), das Angebot (Akt 5), der Anruf, wenn die Zentrale drängt (Akt 6).

### 3.4 Der Bogen in sechs Akten

| Akt | Titel | Neue Regel | Wendepunkt | Dauer |
|---|---|---|---|---|
| 1 | Der Stapel auf dem Schreibtisch | Kaufen, Sichtprüfung, Verkaufen, die zwei Zahlen | Lenas Satz: „Das ist kein Gewinn, das ist ein Trinkgeld." | 70 min |
| 2 | Die Lücke in den Papieren | Historie lesen, Gutachten | Wagen 4 hat einen Schaden, den keiner aufschrieb – und die Akte „T. 2008" | 90 min |
| 3 | Der Kunde, der wiederkommt | Nachverkauf, Reklamation, Ruf; die Kette unterbietet | Gretas Schlüssel, Brunos Geständnis, die Lösung mit Teichmann | 100 min |
| 4 | Der Rivale | Auktion mit Gegenspieler und Limit; Information als Ware | Küll arbeitet auch für Nordkranz; Lena legt das alte Angebot auf den Tisch | 120 min |
| 5 | Das Angebot | **Wegwahl** Franchise oder unabhängig | Walters zweiter Brief; die Wahl | 90 min |
| 6 | Abrechnung | Folgen der Wahl, Quartalsziele | Deryas Artikel, Ilkas Rahmenvertrag oder Entzug, Gretas letzte Albumseite | 100 min |

Summe 570 Minuten, rund 9,5 Stunden Spielzeit nur in den Akten – innerhalb der 8 bis 12 Stunden aus F11. Wichtig: Nichts Wesentliches liegt hinter Akt 5 (R10 §S.1 Punkt 4); Akt 6 erntet nur.

**Höhepunkt** ist Akt 5, nicht als Kampf, sondern als Rechnung: Lena rechnet beide Wege durch, und der Unterschied ist kleiner, als beide dachten. Gleichzeitig liegt der zweite Brief des Großvaters im Schrank – weder Entschuldigung noch Ausrede. Der Spieler entscheidet mit allem, was er in vier Akten über den Hof, die Kette und sich selbst gelernt hat.

### 3.5 Die Akte im Einzelnen

Die folgenden Blöcke sind aus `daten/quests.json` erzeugt (Freischaltung und Abschluss als Trigger-Kurzschrift: `ereignis(filter) xAnzahl`, UND, ODER, DANN = Reihenfolge).

### Akt 1 – Der Stapel auf dem Schreibtisch (`akt_1`)

**Neue Regel:** Kaufen, pruefen (Sichtpruefung), verkaufen und abrechnen; die zwei Zahlen Rohertrag und Betriebsergebnis. · **Dauer:** 70 min, etwa 7 Spieltage · **Freischaltung:** `hof_uebernommen`  
**Abschluss:** (`sichtpruefung_durchgefuehrt` x4 UND `fahrzeug_verkauft` x2 UND `fahrzeug_gekauft` UND `woche_abgeschlossen`)

| Szene | Figur | Ort | Was geschieht |
|---|---|---|---|
| `s1_uebergabe` | Greta Dornegg | `hof_dornegg` | Greta gibt den Schluesselbund. Ein Schluessel fehlt: der zum dritten Aktenschrank. Sie sagt nicht, dass sie weiss, wo er ist. |
| `s1_kassenpruefung` | Lena Dornegg | `buero_dornegg` | Lena legt zwei Zahlen nebeneinander: 2.700 Rohertrag, 320 Deckungsbeitrag. 'Das ist kein Gewinn, das ist ein Trinkgeld.' |
| `s1_teichmann` | Rolf Teichmann | `hof_dornegg` | Am zweiten Tag steht ein Mann mit Klarsichthuelle auf dem Hof und schaut kein Auto an. Er sagt einen Satz und geht. |
| `s1_visitenkarte` | Vera Halm | `buero_dornegg` | Ein Brief von Nordkranz, hoeflich, mit einer Zahl: 240.000. Ablehnen kostet nichts. |

**Was der Spieler tut (Händlerarbeit):**

- Die vier geerbten Fahrzeuge per Sichtpruefung aufnehmen. *[pruefung]* – `sichtpruefung_durchgefuehrt` x4
- Zwei der geerbten Fahrzeuge verkaufen. *[verkauf]* – `fahrzeug_verkauft` x2
- Ein Fahrzeug selbst einkaufen. *[einkauf]* – `fahrzeug_gekauft`
- Die erste Woche abschliessen und die zwei Zahlen lesen. *[buchhaltung]* – `woche_abgeschlossen`

**Entscheidung `nordkranz_brief`:** Was antwortest du auf den Brief von Nordkranz?

- **hoeflich_ablehnen**: Vera Halm merkt sich den Ton; spaeter beginnt das Gespraech eine Stufe hoeher.
- **nicht_antworten**: Keine Folge fuer das Geschaeft. Der Brief bleibt in der Schublade liegen.

**Belohnung:** 0 € Geld; Die Abendansicht zeigt ab jetzt beide Zahlen: Rohertrag je Verkauf und Betriebsergebnis; Lena richtet die Buchhaltung ein (Stufe 1). **Deckel: 1.093 €.**  
**Dauerhafte Weltveränderung:** Ueber dem Hoftor haengt ein Pappschild 'Unter neuer Leitung'. Elfi kommentiert es jeden Morgen.  
**Funktion und ihr Weg ohne Geschichte:** Betriebsbilanz am Abend – auch über `woche_abgeschlossen`

### Akt 2 – Die Luecke in den Papieren (`akt_2`)

**Neue Regel:** Fahrzeughistorie lesen, Widersprueche finden, Gutachten beauftragen. · **Dauer:** 90 min, etwa 9 Spieltage · **Freischaltung:** `kapitel_abgeschlossen`(kapitel=1)  
**Abschluss:** (`historienluecke_gefunden` UND `gutachten_erhalten` UND `quest_entscheidung_getroffen`(auftrag=akt_2, entscheidung=wagen_vier) UND `altlast_entdeckt`(altlast=vorgang_teichmann))

| Szene | Figur | Ort | Was geschieht |
|---|---|---|---|
| `s2_notiz` | Walter Dornegg | `buero_dornegg` | In der Mappe von Wagen 4 steht in Grossbuchstaben: 'Papiere nicht vollstaendig. Spaeter klaeren.' Datum: 11. Maerz. |
| `s2_kuechentisch` | Greta Dornegg | `wohnung_ueber_dem_hof` | Greta erzaehlt vom Hof und nennt zwei Altkunden mit Namen. Bei Wagen 4 wechselt sie das Thema. |
| `s2_erstes_gutachten` | Ilka Marosch | `pruefstelle_grauthal` | Ilka misst, fotografiert, sagt nichts. Dann: 'Lackdicke hinten rechts 310. Da war was.' |
| `s2_schalter` | Mila Brehm | `zulassungsstelle` | Das Formular ist richtig, die Unterschrift nicht. Mila nennt den Donnerstag um sieben. |

**Was der Spieler tut (Händlerarbeit):**

- Die Papiere von drei Fahrzeugen pruefen. *[pruefung]* – `papiere_geprueft` x3
- Die Luecke in der Historie von Wagen 4 finden. *[pruefung]* – `historienluecke_gefunden`
- Ein Gutachten beauftragen und lesen. *[pruefung]* – `gutachten_erhalten`
- Entscheiden, was mit Wagen 4 geschieht. *[verkauf]* – `quest_entscheidung_getroffen`(auftrag=akt_2, entscheidung=wagen_vier)

**Entscheidung `wagen_vier`:** Wagen 4 hat einen alten Unfallschaden, der in keinem Papier steht. Was tust du?

- **offenlegen**: Ilka Marosch notiert den Hof als verlaesslich; Gutachtentermine binnen zwei Tagen. Der Verkauf bringt rund 600 Euro weniger als ohne Offenlegung (K1-Preis mit Unfallabschlag).
- **grosshandel**: Kein Risiko, Verlust nach K1-Grosshandelsabschlag. Niemand im Viertel erfaehrt davon.
- **verschweigen**: Eigene Taeuschung im Spielstand. Faellt sie auf, verliert der Hof Ilka Marosch dauerhaft (Gutachten doppelt so teuer bei schlechteren Leuten). Greta zieht sich zurueck: ihre dritte Stufe (der Schluessel) kommt erst nach einer spaeteren Offenlegung.

**Belohnung:** 0 € Geld; Ilka berechnet das erste Gutachten zum halben Preis (Sachwert 150 €, einmalig); Mila Brehm: Termin donnerstags um sieben ohne Wartebereich. **Deckel: 1.093 €.**  
**Dauerhafte Weltveränderung:** Im Buero liegt eine Akte mit der Aufschrift 'T. 2008'. Sie verschwindet nicht mehr.  
**Funktion und ihr Weg ohne Geschichte:** Historienakte je Fahrzeug – auch über `papiere_geprueft` x3

### Akt 3 – Der Kunde, der wiederkommt (`akt_3`)

**Neue Regel:** Nachverkauf: Reklamation, Gewaehrleistung, Ruf im Viertel; die Kette unterbietet gezielt. · **Dauer:** 100 min, etwa 10 Spieltage · **Freischaltung:** `kapitel_abgeschlossen`(kapitel=2)  
**Abschluss:** (`altlast_bereinigt`(altlast=vorgang_teichmann) UND `reklamation_bearbeitet` UND `rivale_aufgetreten`(anlass=preiskampf))

| Szene | Figur | Ort | Was geschieht |
|---|---|---|---|
| `s3_schluessel` | Greta Dornegg | `wohnung_ueber_dem_hof` | Wer die richtige Frage stellt, bekommt den Schluessel und die Geschichte: Greta hat 2008 geschwiegen, weil Walter sie gebeten hat. |
| `s3_erster_brief` | Walter Dornegg | `buero_dornegg` | Im Schrank liegt Walters erster Brief: keine Entschuldigung, nur ein Datum und eine Summe, die er nie gezahlt hat. |
| `s3_gestaendnis` | Bruno Kessel | `werkstatt_kessel` | Bruno hustet, dann sagt er es: Er hat den Schaden damals gesehen und nichts gesagt. |
| `s3_preiskampf` | Vera Halm | `nordkranz_filiale_walbek` | Vera Halm senkt die Preise fuer Kleinwagen und Kompakte und sagt offen, warum: 'Vier Monate halte ich das aus. Sie?' |

**Was der Spieler tut (Händlerarbeit):**

- Die erste Reklamation eines Kunden bearbeiten. *[beratung]* – `reklamation_bearbeitet`
- Zwei Fahrzeuge in Segmenten kaufen, die Nordkranz nicht unterbietet. *[einkauf]* – `fahrzeug_gekauft` x2
- Mit Rolf Teichmann eine Loesung finden. *[verhandlung]* – `altlast_bereinigt`(altlast=vorgang_teichmann)

**Entscheidung `teichmann`:** Wie bereinigst du den Vorgang Teichmann?

- **bezahlen** (Kosten 2500 €): Teichmann nimmt das Geld und schweigt. Die Nachbarschaft erfaehrt nichts, weder gut noch schlecht. Die Kette der Vorbesitzer bleibt im Dunkeln; die Folgequest 'Die Kette' wird nie angeboten.
- **anerkennen** (Kosten 299 €): Teichmann erzaehlt es im Viertel; Kundenstrom in Walbek steigt fuer 28 Spieltage (innerhalb des K1-Deckels). Die Folgequest 'Die Kette der Vorbesitzer' wird angeboten.
- **wegschicken**: Elfi erzaehlt es woertlich weiter; Teichmanns Kollegen kaufen nie mehr am Hof. Greta erreicht ihre dritte Stufe in diesem Spielstand nicht mehr.

**Belohnung:** 0 € Geld; Eintrag in der Hofchronik mit dem gewaehlten Weg. **Deckel: 1.093 €.**  
**Dauerhafte Weltveränderung:** Der dritte Aktenschrank steht offen. Je nach Weg haengt Walters Leitsatz weiter im Buero oder liegt in der Schublade. Nordkranz steht im Inserateportal dauerhaft eine Zeile ueber dem Hof.  
**Funktion und ihr Weg ohne Geschichte:** Nachverkaufskartei – auch über `reklamation_eingegangen`

### Akt 4 – Der Rivale (`akt_4`)

**Neue Regel:** Auktion mit Gegenspieler und Limit; Marktinformation ist eine Ware. · **Dauer:** 120 min, etwa 12 Spieltage · **Freischaltung:** (`kapitel_abgeschlossen`(kapitel=3) UND `fahrzeuge_verkauft` >= 10)  
**Abschluss:** (`auktion_betreten` UND `auktionslimit_gesetzt` UND (`auktion_gewonnen` ODER `auktion_verloren`) UND `quest_entscheidung_getroffen`(auftrag=akt_4, entscheidung=kuell_doppelrolle) UND `rivalenangebot_erhalten`(person=vera_halm))

| Szene | Figur | Ort | Was geschieht |
|---|---|---|---|
| `s4_halle` | Matthias Kuell | `auktionshalle_lindhafen` | Kuell erklaert drei Formate in drei Saetzen und nennt einen Preis, bevor du nach dem Zustand gefragt hast. |
| `s4_mitfahrt` | Tarek Sonnberg | `speditionshof_walbek` | Tarek faehrt sowieso leer zurueck. Auf der Rueckfahrt redet ihr eine Stunde nicht ueber Autos. |
| `s4_gleiches_los` | Vera Halm | `auktionshalle_lindhafen` | Vera Halm bietet auf dasselbe Los, nicht unendlich, und hoert bei ihrem Limit auf. Sie nickt dir zu. |
| `s4_kurve` | Sibel Arlan | `regionalbank_grauthal` | Sibel dreht den Bildschirm: die Kasse der naechsten sechs Wochen. Sie warnt einmal. |
| `s4_altes_angebot` | Lena Dornegg | `cafe_dorneblick` | Lena legt ein Schreiben von Nordkranz auf den Tisch, datiert vor der Uebernahme. Sie hat es nie erwaehnt. |

**Was der Spieler tut (Händlerarbeit):**

- Fuer ein Los ein Limit aus der Einkaufsgrenze setzen. *[auktion]* – `auktionslimit_gesetzt`
- Gegen Nordkranz bieten und beim Limit bleiben. *[auktion]* – (`auktion_gewonnen` ODER `auktion_verloren`)
- Entscheiden, wie du mit Kuells Doppelrolle umgehst. *[verhandlung]* – `quest_entscheidung_getroffen`(auftrag=akt_4, entscheidung=kuell_doppelrolle)

**Entscheidung `kuell_doppelrolle`:** Du erfaehrst, dass Kuell auch fuer Nordkranz arbeitet. Was tust du?

- **pruefend_nutzen**: Kuell bleibt Zugang zu Losen; seine Tipps werden besser, weil du ihn nicht anluegst.
- **offen_ansprechen**: Kuell gibt es zu und verlangt danach weniger Kommission von dir; Vera Halm erfaehrt davon.
- **fallen_lassen**: Kein Zugang mehr ueber Kuell; Auktionen nur noch selbst und mit halbem Tag Fahrzeit.

**Belohnung:** 0 € Geld; Kuell erlaesst die Kommission fuer das erste Los (Sachwert 250 €, einmalig). **Deckel: 1.093 €.**  
**Dauerhafte Weltveränderung:** Vera Halm gruesst in der Halle. Im Imbiss Zum Hebebock reden Nordkranz-Leute ueber den Hof.  
**Funktion und ihr Weg ohne Geschichte:** Auktionshalle Lindhafen – auch über `fahrzeuge_verkauft` >= 12

### Akt 5 – Das Angebot (`akt_5`)

**Neue Regel:** Die grosse Wegwahl: Franchise-Standort von Nordkranz oder unabhaengig mit Zertifikat. Keine gute und keine boese Seite. · **Dauer:** 90 min, etwa 9 Spieltage · **Freischaltung:** `kapitel_abgeschlossen`(kapitel=4)  
**Abschluss:** `wegwahl_getroffen`

| Szene | Figur | Ort | Was geschieht |
|---|---|---|---|
| `s5_angebot` | Vera Halm | `cafe_dorneblick` | Vera Halm bietet Franchise statt Kauf. Sie muss bis Monatsende unterschreiben lassen; das sagt sie nicht, aber man sieht es. |
| `s5_zahlen` | Lena Dornegg | `buero_dornegg` | Lena rechnet beide Wege durch, mit Gebuehr und ohne Finanzierung. Der Unterschied ist kleiner, als beide gedacht haben. |
| `s5_bank` | Sibel Arlan | `regionalbank_grauthal` | Sibel darf nicht sagen, was Nordkranz plant. Sie sagt nur: 'Rechnen Sie mit zwei Filialen, nicht mit einer.' |
| `s5_zweiter_brief` | Walter Dornegg | `buero_dornegg` | Ganz unten im Schrank: Walters zweiter Brief. Weder Entschuldigung noch Ausrede. |

**Was der Spieler tut (Händlerarbeit):**

- Fuer das Nordkranz-Audit die mittlere Standzeit unter 70 Markttage bringen - oder es lassen. *[verkauf]* – `mittlere_standtage` <= 70
- Fuer die Unabhaengigkeit die Pruefung zum Geprueften Haus ablegen - oder es lassen. *[pruefung]* – `zertifizierung_geprueft`(zertifikat=geprueftes_haus)
- Den Weg waehlen. *[verhandlung]* – `wegwahl_getroffen`

**Entscheidung `wegwahl`:** Franchise oder unabhaengig?

- **franchise**: Schild und Hausfarbe Nordkranz; Finanzierung im Haus, Einkauf in Posten, Werbung zentral. Franchisegebuehr auf den Rohertrag, Standzeitvorgabe 45 Markttage, nichts unter 3.000 Euro im Bestand. Norbert Sahm gibt keine Fundhinweise mehr, bis der Hof das Klassikerzertifikat traegt. Vera Halm wird Vorgesetzte und Verbuendete gegen ihre eigene Zentrale.
- **unabhaengig**: Eigenes Schild 'Autohaus Dornegg - geprueftes Haus'; Ruf bei Kaeufern und Branche steigt. Der Preiskampf geht weiter; keine eigene Finanzierung, nur vermittelt ueber die Regionalbank. Vera Halm bleibt Gegenspielerin mit Respekt; sie ruft an, wenn ihre Zentrale ihr in den Ruecken faellt.

**Belohnung:** 0 € Geld; Franchise: Nordkranz zahlt Schild und Kassensystem. Unabhaengig: die Innung erlaesst die Pruefgebuehr. Es gilt der hoehere Wert (Sachwert 850 €, einmalig). **Deckel: 1.093 €.**  
**Dauerhafte Weltveränderung:** Das Hofschild wechselt dauerhaft: Nordkranz-Blau oder 'geprueftes Haus'. Die Kundenmischung folgt dem Schild.  
**Funktion und ihr Weg ohne Geschichte:** Wegwahl auch ohne Geschichte – auch über (`hoechster_haendlerrang` >= 2 UND `rivalenangebot_erhalten`)

### Akt 6 – Abrechnung (`akt_6`)

**Neue Regel:** Folgen der Wahl im ersten Quartal danach; Quartalsziele als laufende Struktur nach der Geschichte. · **Dauer:** 100 min, etwa 10 Spieltage · **Freischaltung:** (`wegwahl_getroffen` DANN `quartal_abgeschlossen`)  
**Abschluss:** `epilog_erreicht`

| Szene | Figur | Ort | Was geschieht |
|---|---|---|---|
| `s6_zentrale` | Vera Halm | `nordkranz_filiale_walbek` | Franchise: die Zentrale kuerzt Veras Region. Unabhaengig: Nordkranz fragt bei Lenkeit an. In beiden Faellen ruft Vera an. |
| `s6_portrait` | Derya Kolbe | `redaktion_anzeiger` | Derya bringt Zahlen mit, die du erklaeren musst. Daraus wird ein Portraet oder eine Gegenrecherche. |
| `s6_rahmen` | Ilka Marosch | `pruefstelle_grauthal` | Ilka bietet einen Rahmenvertrag an - oder sagt, dass sie fuer den Hof keine Zeit mehr hat. Das hast du dir in Akt 2 ausgesucht. |
| `s6_chronik` | Greta Dornegg | `wohnung_ueber_dem_hof` | Greta schlaegt das Fotoalbum an der letzten Seite auf und klebt ein neues Bild ein. |

**Was der Spieler tut (Händlerarbeit):**

- Das erste Quartal nach der Wahl abschliessen. *[buchhaltung]* – `quartal_abgeschlossen`
- Derya Kolbe die Zahlen erklaeren. *[beratung]* – `quest_entscheidung_getroffen`(auftrag=akt_6, entscheidung=derya_portrait)
- Das erste Quartalsziel setzen. *[buchhaltung]* – `quartalsziel_gesetzt`

**Entscheidung `derya_portrait`:** Was zeigst du Derya Kolbe?

- **buecher_offen**: Ein faires Portraet; der Hof steht in der Serie als Beispiel. Wirkung wie ein Pressebericht nach K6.
- **nur_erfolge**: Derya prueft gegen; der Artikel nennt die Luecke. Kundenstrom unveraendert, Rufachse Branche sinkt.
- **ablehnen**: 'Wollte sich nicht aeussern' steht im Artikel. Keine weitere Folge.

**Belohnung:** 0 € Geld; Epilog mit Bausteinen je Weg, Teichmann-Loesung, Ehrlichkeitsquote, Tarek und Jonas; Hofbild auf der letzten Seite von Gretas Album. **Deckel: 1.093 €.**  
**Dauerhafte Weltveränderung:** Die Hauptgeschichte ist abgeschlossen; Quartalsziele mit je einer neuen Regel uebernehmen den Rahmen. Nordkranz bleibt Marktkraft.  
**Funktion und ihr Weg ohne Geschichte:** Quartalsziele – auch über `quartal_abgeschlossen`


### 3.6 Die zwei Enden

| Ende | Weg | Was bleibt |
|---|---|---|
| **Blau an der Walbeker Straße** | Franchise | Sicherer, kleiner im Kopf: Finanzierung im Haus, Postenkauf, Werbung zentral – dafür Franchisegebühr auf den Rohertrag, Standzeitvorgabe 45 Markttage, nichts unter 3.000 € im Bestand, Norbert gibt keine Fundhinweise mehr. Vera wird Vorgesetzte und Verbündete gegen ihre Zentrale. |
| **Geprüftes Haus** | unabhängig | Riskanter, bekannter: Zertifikat `geprueftes_haus`, Ruf bei Käufern und Branche, Klassikerweg offen – dafür geht der Preiskampf weiter, keine eigene Finanzierung. Vera bleibt Gegenspielerin mit Respekt. |

Dazu sechs **Epilogbausteine** (`epilog_bausteine`), die aus Daten statt aus Szenenverzweigung entstehen (R4 §4.4: Variablen- statt Szenenverzweigung): Teichmann-Lösung, Ehrlichkeitsquote in drei Bändern, Jonas mit oder ohne Gesellenbrief, Tarek auf dem Hof / auf der Straße / verloren, Ilkas Rahmenvertrag oder Entzug, Gretas letzte Albumseite. Zwei Enden × sechs Bausteine ergeben viele verschiedene Epiloge bei geringem Schreibaufwand.

**Regelseite der Wegwahl (offen, Abschnitt 13):** Die laufenden Wirkungen beider Wege sind **Regeländerungen**, keine Belohnungen. Sie müssen in `tools/preissim.py` gegeneinander gerechnet werden; Ziel ist, dass beide Wege im Wochengewinn innerhalb von ±5 Prozent liegen. Bis dahin stehen sie nur als Text in `quests.json`.

### 3.7 Ein Ende, das nicht das Spielende ist

`epilog_erreicht` beendet die Kapitel, nicht das Spiel. Danach tragen drei Dinge:

1. **Quartalsziele mit je einer neuen Regel** (R4 §6.3, Bauart Szenarienkette ohne Neuanfang von null; Funktion `quartalsziele` aus Akt 6, Kalender K3/K8).
2. **Offene Fäden, die die Geschichte absichtlich nicht schließt:** Lenkeits zwölf Plätze (`nq_lenkeit_zwoelf_plaetze`, ab Vertragspartner), Sibels Andeutung zu Seegrund (`nq_sibel_andeutung`, ab Fachhändler), die Coupé-Reihe, Paulas Rahmenvertrag.
3. **Nordkranz bleibt Marktkraft** mit denselben Regeln; Vera ruft an.

### 3.8 Kein Zwang – wer nur handeln will

- Akt 1 beginnt mit `hof_uebernommen` von allein; wer die Aufgaben ignoriert, erfüllt sie trotzdem nebenbei, weil sie normale Arbeit sind (vier Sichtprüfungen, zwei Verkäufe, ein Einkauf, eine Woche).
- Jede Funktion eines Akts hat einen zweiten Weg (`ohne_geschichte_ueber`): die Betriebsbilanz nach der ersten Woche, die Historienakte nach drei Papierprüfungen, die Nachverkaufskartei mit der ersten Reklamation, die Auktionshalle ab 12 Verkäufen, die Wegwahl ab Rang 2 über ein Nordkranz-Angebot, die Quartalsziele mit dem ersten Quartal.
- Die Szenen sind überspringbar und wiederlesbar; keine Information steht nur im Dialog (R4 §4.6 Regel 5).

---

## 4. (b) Die Nebenquests

### 4.1 Die Prüfliste je Auftrag (R4 §2.2)

Jede Nebenquest muss sechs Fragen bestehen: **Anlass** (warum jetzt?), **Wahl** (ablehnbar ohne Strafe), **Entscheidung** (mindestens eine Abwägung), **Bezahlung** (spürbar, aber gedeckelt), **Spur** (Stammkunde, Historie, Ruf, Zugang), **kein Zwang zur Wiederholung**. Die Prüfung von Anlass und Spur ist Redaktionsarbeit; Entscheidung, Bezahlung, Wiederholung und Händlerarbeit prüft das Skript.

### 4.2 Übersicht

| Art | Anzahl | Auftraggeber |
|---|---|---|
| Beschaffungsauftrag | 5 | Elfi Trommer, Hanne Pries (Personenkette in drei Schritten), Paula Renk |
| Rettung | 3 | Jonas Wiegand, Norbert Sahm, Bruno Kessel |
| Erbschaft und Nachlass | 3 | Greta Dornegg, Lena Dornegg, Udo Lenkeit |
| Betrugsfall aufdecken | 4 | Ilka Marosch, Mila Brehm, Rolf Teichmann, Matthias Küll |
| Gefallen für Nachbarn | 3 | Elfi Trommer (2), Tarek Sonnberg |
| Wettbewerb gegen Nordkranz | 5 | Vera Halm (2), Jonas Wiegand, Matthias Küll, Sibel Arlan |
| Behördenärger | 3 | Mila Brehm (2), Udo Lenkeit |
| Pressetermin | 3 | Derya Kolbe (2), Udo Lenkeit |
| Hilfe für einen Anfänger | 3 | Jonas Wiegand (2), Tarek Sonnberg |
| Reihe um ein Fahrzeug | 4 | Greta, Norbert, Bruno, Derya – Wagen 3 in vier Teilen |
| **Summe** | **36** | 17 der 18 Figuren als Auftraggeber (Walter ist verstorben und erscheint nur schriftlich) |

Zwei Quests sind wiederholbar, beide ohne Geld und ohne Sachwert: das Hafenfest (`nq_hafenfest_hof`) und der Tag der offenen Hebebühne (`nq_offene_hebebuehne`) – sie hängen am Jahreskalender, kommen einmal im Jahr und belohnen nur mit Nachbarschaft und Chronik.

### 4.3 Alle Nebenquests

Erzeugt aus `daten/quests.json`. „Deckel" ist der Höchstwert aus Geld und Sachwert, den die Quest nach K1 bringen darf (Abschnitt 7).

### Beschaffungsauftrag (5)

**`nq_hochzeitsauto` – Das Hochzeitsauto** · Auftraggeber: Elfi Trommer · Rang ab hinterhof · 60 min Spielzeit, etwa 35 Spieltage

- *Anlass:* Elfis Tochter heiratet im Juni in Lindhafen. Das Paar will ein helles Cabrio, das danach ihr Sommerauto bleibt. Budget 8.500 Euro.
- *Ablauf:* Den Wunsch aufnehmen: Cabrio, hell, unter 8.500 Euro, zuverlaessig. [beratung] → Ein passendes Cabrio finden und pruefen. [einkauf] → Das Cabrio an das Paar verkaufen, mit Offenlegung. [verkauf]
- *Entscheidung:* Wann kaufst du ein? – **winter**: Niedriger Einkauf, aber Standkosten ueber rund 20 Spieltage nach K1.; **fruehjahr**: Hoeherer Einkauf in der Cabriosaison, kaum Standkosten.
- *Entscheidung:* Ein glaenzender Serafel ist billiger als der Grevin. Der Serafel ist eine bekannte Falle (Verdeckmechanik). – **grevin**: Elfi erzaehlt im Viertel, dass der Hof abraet, wenn es sein muss.; **serafel**: Geht das Verdeck im ersten Sommer kaputt, ist der Hof entlastet, weil es im Vertrag steht.; **serafel_still**: Faellt das Verdeck aus, erfaehrt es das ganze Viertel woertlich ueber Elfi; sie empfiehlt den Hof nie mehr.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Hochzeitsfoto mit dem Wagen in der Hofchronik. **Deckel: 638 €** (gross).
- *Freischaltung:* (`jahresereignis_begonnen`(kennung=einkaufsfenster_winter) UND `fahrzeuge_verkauft` >= 3)

**`nq_hanne_billig` – Das billige Auto** · Auftraggeber: Hanne Pries · Rang ab hinterhof · 35 min Spielzeit, etwa 6 Spieltage

- *Anlass:* Eine neue Pflegekraft faengt am Montag an und hat kein Auto. Hanne hat 3.500 Euro und eine Bedingung: im Januar um sechs muss er anspringen.
- *Ablauf:* Bedarf ermitteln: Wege, Kilometer, Parkplatz. [beratung] → Batterie, Anlasser und Kaltstart pruefen. [pruefung] → Mit Hanne verhandeln; sie will 200 runter und erzaehlt es weiter. [verhandlung]
- *Entscheidung:* Hanne bietet 'zweihundert runter und ich erzaehl es weiter'. – **annehmen**: Hanne bringt beim naechsten Mal eine Kollegin mit.; **winterraeder**: Zugestaendnis statt Preisnachlass (V9); Hanne nickt und rechnet nach.; **hart_bleiben**: Sie kauft, aber die zweite Stufe der Kette verschiebt sich um einen Monat.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`kapitel_abgeschlossen`(kapitel=2) ODER `fahrzeuge_verkauft` >= 6)

**`nq_hanne_zuverlaessig` – Das zuverlaessige Auto** · Auftraggeber: Hanne Pries · Rang ab hinterhof · 40 min Spielzeit, etwa 10 Spieltage

- *Anlass:* Zwei Dienstwagen des Pflegedienstes sind nicht mehr zu retten. Hanne kommt wieder und bringt eine Kollegin mit.
- *Ablauf:* Einen der alten Dienstwagen in Zahlung nehmen. [einkauf] → Zwei zuverlaessige Kleinwagen liefern. [verkauf]
- *Entscheidung:* Der zweite Altwagen ist Schrott. Was sagst du Hanne? – **ehrlich**: Hanne erzaehlt dir, wie es um den Dienst wirklich steht.; **schoenrechnen**: Sie merkt es beim Nachrechnen; der Rahmenvertrag wird nie angeboten.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`auftrag_erfuellt`(auftrag=nq_hanne_billig) UND `fahrzeuge_verkauft` >= 15)

**`nq_hanne_rahmenvertrag` – Der Rahmenvertrag** · Auftraggeber: Hanne Pries (mit Sibel Arlan) · Rang ab kleinhaendler · 50 min Spielzeit, etwa 28 Spieltage

- *Anlass:* Hanne will drei Fahrzeuge mit fester Wartung bei einem Haendler, dem sie traut. Kleine Marge, sichere Auslastung.
- *Ablauf:* Ein Angebot fuer drei Fahrzeuge plus Wartung rechnen. [verhandlung] → Drei Fahrzeuge liefern. [verkauf] → Die erste Wartungsrunde fuer alle drei. [werkstatt]
- *Entscheidung:* Hanne bittet um 30 Tage Zahlungsziel. – **gewaehren**: Kapital gebunden; Sibel Arlan sieht es in der Liquiditaetskurve.; **ueber_bank**: Provision nach K1, Hanne zahlt Zinsen und ist etwas kuehler.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Pflegekraefte des Dienstes kommen als Privatkunden (innerhalb des K1-Kundenstromdeckels). **Deckel: 1.600 €** (gross).
- *Freischaltung:* (`auftrag_erfuellt`(auftrag=nq_hanne_zuverlaessig) UND `hoechster_haendlerrang` >= 2)

**`nq_paula_flotte` – Flotte Paula Renk** · Auftraggeber: Paula Renk (mit Sibel Arlan) · Rang ab kleinhaendler · 70 min Spielzeit, etwa 14 Spieltage

- *Anlass:* 'Vier gleiche Transporter, bis zum 14., eine Rechnung. Zahlungsziel sechzig Tage.' Fuer puenktliche Lieferung steht eine Terminpraemie im Vertrag.
- *Ablauf:* Kapitalbindung fuer 60 Tage gegen die Marge rechnen. [buchhaltung] → Vier gleiche Transporter einkaufen, am besten als Posten. [einkauf] → Alle vier zur HU vorbereiten. [werkstatt] → Liefern und abrechnen. [verkauf]
- *Entscheidung:* Die 60 Tage reissen ein Loch in die Kasse. – **rahmen**: Zinsen nach K1; Sibel warnt einmal, nicht zweimal.; **absagen**: Paula nimmt zwei, die Terminpraemie entfaellt, der Rahmenvertrag bleibt moeglich.
- *Entscheidung:* Paula bietet danach einen Rahmenvertrag fuer ihre ganze Flotte. – **annehmen**: Dauerkundin mit sechzig Tagen Zahlungsziel; bricht ihr Bau ein, kommt die Absage ohne Vorwarnung von ihr, aber mit Vorwarnung von Sibel.; **ablehnen**: Paula fragt nie wieder nach einem Rahmenvertrag, kauft aber einzeln.
- *Belohnung:* 600 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 1.600 €** (gross).
- *Freischaltung:* (`hoechster_haendlerrang` >= 2 UND `fahrzeuge_verkauft` >= 25)

### Rettung (3)

**`nq_jonas_mutterauto` – Das Auto seiner Mutter** · Auftraggeber: Jonas Wiegand · Rang ab hinterhof · 45 min Spielzeit, etwa 7 Spieltage

- *Anlass:* Der Kleinwagen von Jonas' Mutter ist durch die HU gefallen und steht schon bei Immen. Sie braucht ihn fuer die Nachtschicht.
- *Ablauf:* Den Wagen bei Immen pruefen: Rost oder Totalschaden? [pruefung] → Reparatur planen, Jonas arbeitet mit. [werkstatt] → Durch die Nachpruefung bringen. [werkstatt]
- *Entscheidung:* Der Schweller ist durch. Richtig machen kostet 900 Euro, flicken 350. – **richtig**: Jonas arbeitet ab jetzt sorgfaeltiger; seine Fehlerquote sinkt messbar (K10 Arbeitshistorie).; **flicken**: Notloesung mit Offenlegung; in zwei Spieljahren kommt der Wagen zurueck.; **ablehnen**: Der Wagen wird verwertet. Jonas sagt nichts und kommt am naechsten Tag zu spaet.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Jonas' Mutter bringt Kuchen; Jonas fragt zum ersten Mal von sich aus nach der Theorie. **Deckel: 273 €** (klein).
- *Freischaltung:* (`auftrag_erfuellt`(auftrag=nq_jonas_kratzer) ODER `werkstattauftraege` >= 8)

**`nq_scheune_schartenhof` – Die Scheune am Schartenhof** · Auftraggeber: Norbert Sahm · Rang ab hinterhof · 80 min Spielzeit, etwa 21 Spieltage

- *Anlass:* '1994 abgemeldet, seitdem nichts. Der Sohn will ihn weghaben.' Ein Trutz der letzten Serie, und am Freitag kommt der Verwerter.
- *Ablauf:* Hinfahren, Kaffee trinken, nicht nach dem Preis fragen. [einkauf] → Rahmen, Hohlraum und Papiere pruefen. [pruefung] → Mit dem Sohn einig werden. [verhandlung]
- *Entscheidung:* Was wird aus dem Trutz? – **erhalten_verkaufen**: Norbert gibt den Ordner frei: voller Zugang zur Fundliste.; **museum**: Kapital gebunden (K3 Sammlerfahrzeug), Albumfeld, Besucher am Samstag.; **teile**: Norbert gibt dir nie wieder einen Hinweis. Er sagt nicht, warum.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Albumfeld Fundliste. **Deckel: 638 €** (gross).
- *Freischaltung:* ((`jahresereignis_begonnen`(kennung=scheunenfundtag) UND `beziehungsstufe_erreicht`(person=norbert_sahm, stufe=1)) ODER `fundliste_hinweis_erhalten`(quelle=norbert_sahm))

**`nq_bruno_werkstattwagen` – Brunos erster Werkstattwagen** · Auftraggeber: Bruno Kessel · Rang ab hinterhof · 50 min Spielzeit, etwa 10 Spieltage

- *Anlass:* Brunos Lastwang von 1989 kommt nicht mehr durch die HU, und Bruno will nicht dafuer zahlen. Er sagt, er braucht ihn nicht. Er wischt trotzdem jeden Morgen die Scheibe.
- *Ablauf:* Den Wagen mit Bruno durchgehen: er erklaert jedes Geraeusch. [pruefung] → Ein nicht lieferbares Teil ersetzen (Teilehof oder Nachfertigung). [werkstatt] → Durch die HU bringen. [werkstatt]
- *Entscheidung:* Wem gehoert der Wagen danach? – **bruno_behaelt**: Bruno bietet von sich aus den Lehrgang an (dritte Stufe frueher).; **hofwagen**: Ein Transporter fuer Ueberfuehrungen; Bruno kommt ihn jede Woche besuchen.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `beziehungsstufe_erreicht`(person=bruno_kessel, stufe=2)

### Erbschaft und Nachlass (3)

**`nq_nachlass_nachbarin` – Der Wagen in der Garage** · Auftraggeber: Greta Dornegg · Rang ab hinterhof · 45 min Spielzeit, etwa 7 Spieltage

- *Anlass:* Eine Nachbarin aus Gretas Chor hat ihren Mann verloren. In der Garage stehen sein Kombi und dreissig Jahre Werkzeug. Greta bittet dich, ihr einen fairen Preis zu nennen.
- *Ablauf:* Den Kombi pruefen und schaetzen. [pruefung] → Ein Angebot machen. [verhandlung]
- *Entscheidung:* Die Witwe kennt den Wert nicht. Greta sitzt daneben. – **fair**: Greta erzaehlt es im Chor; zwei weitere Nachlaesse kommen im Jahr zu dir.; **niedrig**: Mehr Rohertrag. Greta steht auf und geht. Ihre Kuechentischszenen fallen fuer ein Quartal aus.; **vermitteln**: Kein Kapital gebunden; die Witwe bekommt mehr, du weniger.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`beziehungsstufe_erreicht`(person=greta_dornegg, stufe=1) UND `fahrzeuge_verkauft` >= 5)

**`nq_walters_privatwagen` – Walters Wagen** · Auftraggeber: Lena Dornegg (mit Greta Dornegg) · Rang ab hinterhof · 30 min Spielzeit, etwa 5 Spieltage

- *Anlass:* Wagen 1 war Walters eigener. Lena will ihn verkaufen, weil die Kasse knapp ist. Greta will, dass er bleibt.
- *Ablauf:* Den Wagen pruefen und den Marktwert ermitteln. [pruefung] → Mit Lena die Kasse der naechsten vier Wochen ansehen. [buchhaltung]
- *Entscheidung:* Was geschieht mit Walters Wagen? – **verkaufen**: Kasse plus Rohertrag nach K1. Greta schaut eine Woche nicht aus dem Fenster.; **privatwagen**: Kein Erloes; der Wagen steht in der Hofansicht und Greta faehrt sonntags mit.; **greta**: Kein Erloes; Lena haelt es fuer Unsinn und sagt es einmal.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`kapitel_abgeschlossen`(kapitel=1) ODER `spieltage` >= 10)

**`nq_lenkeit_zwoelf_plaetze` – Die zwoelf Plaetze** · Auftraggeber: Udo Lenkeit (mit Vera Halm, Sibel Arlan) · Rang ab vertragspartner · 90 min Spielzeit, etwa 28 Spieltage

- *Anlass:* Udo will aufhoeren. Nordkranz hat ein Angebot gemacht, seine Rente haengt daran. Er fragt dich zuerst.
- *Ablauf:* Udos Bestand von zwoelf Fahrzeugen bewerten. [pruefung] → Mit Sibel einen Standort in Grauthal-Mitte durchrechnen. [buchhaltung] → Mit Udo verhandeln: Preis, Kundenkartei, Uebergang. [verhandlung]
- *Entscheidung:* Uebernimmst du Lenkeits zwoelf Plaetze? – **uebernehmen**: Zweiter Standort, nur kostendeckend unter Verwaltung (Leitplanke); Udos Stammkunden bleiben, wenn du sie gut behandelst.; **absagen**: Nordkranz hat ab dann zwei Standorte in der Stadt. Udo bleibt dein Freund.; **druecken**: Udo verkauft an Nordkranz und spricht nie wieder mit dir.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Udos Kundenkartei von dreissig Jahren. **Deckel: 3.097 €** (gross).
- *Freischaltung:* (`hoechster_haendlerrang` >= 4 UND `person_getroffen`(person=udo_lenkeit) x3)

### Betrugsfall aufdecken (4)

**`nq_tacho_serie` – Die Tachoserie** · Auftraggeber: Ilka Marosch · Rang ab hinterhof · 60 min Spielzeit, etwa 10 Spieltage

- *Anlass:* Ilka hat drei Gutachten mit demselben Muster: Privatverkaeufer aus Walbek, Kilometerstand zu glatt. Eines der Autos steht vielleicht auf deinem Hof.
- *Ablauf:* Die Historie des verdaechtigen Wagens mit Werkstattbelegen vergleichen. [pruefung] → Gegenprobe ueber Steuergeraetespeicher. [pruefung] → Die Manipulation nachweisen. [pruefung]
- *Entscheidung:* Der Nachweis steht. Was tust du? – **anzeige**: Ilka bietet den Rabatt auf die naechsten Gutachten an; Mila Brehm merkt sich den Hof positiv.; **zurueck_still**: Geld zurueck, aber der Verkaeufer macht weiter; Ilka sagt dazu nichts.; **weiterverkaufen**: Eigene Taeuschung. Ilka hat das Gutachten und bricht den Kontakt dauerhaft ab.
- *Belohnung:* 0 € Geld, 300 € Sachwert; Zwei Gutachten zum halben Preis (nur bei Anzeige). **Deckel: 638 €** (gross).
- *Freischaltung:* `gutachten_erhalten` x3

**`nq_fake_inserate` – Die Vorkasse-Inserate** · Auftraggeber: Mila Brehm · Rang ab hinterhof · 30 min Spielzeit, etwa 7 Spieltage

- *Anlass:* Am Schalter haengt ein Zettel: Inserate mit Vorkasse, Fahrzeuge, die es nicht gibt. Mila fragt, ob Haendler ihr verdaechtige Anzeigen nennen.
- *Ablauf:* Zwei Fake-Inserate erkennen. [einkauf] → Sie mit Indizien melden. [pruefung]
- *Entscheidung:* Melden kostet eine Stunde Papier. – **melden**: Mila: Haendlerschalter frueher (dritte Stufe).; **ignorieren**: Keine Folge.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`fake_inserat_erkannt` ODER `vorkasse_verloren`)

**`nq_teichmann_kette` – Die Kette der Vorbesitzer** · Auftraggeber: Rolf Teichmann (mit Ilka Marosch, Mila Brehm) · Rang ab hinterhof · 75 min Spielzeit, etwa 14 Spieltage

- *Anlass:* Teichmann gesteht: Er hat den Kombi damals weiterverkauft, ohne den Schaden zu nennen, an einen Kollegen. Faehrt der Wagen noch?
- *Ablauf:* Die Halterkette ueber die Zulassungsstelle nachvollziehen. [pruefung] → Den heutigen Halter finden und den Wagen ansehen. [einkauf] → Ein Gutachten ueber die alte Reparatur. [pruefung] → Den Fall schliessen. [beratung]
- *Entscheidung:* Der heutige Halter ist ein Rentner, der Wagen ist verkehrsunsicher. – **tausch**: Die Kette ist geschlossen. Teichmann gibt dir die Hand; Derya will darueber schreiben.; **informieren**: Er laesst reparieren; ob er es tut, siehst du nie.; **ruhen**: Teichmann kommt nicht mehr. Der Fall bleibt in der Akte offen.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 638 €** (gross).
- *Freischaltung:* `quest_entscheidung_getroffen`(auftrag=akt_3, entscheidung=teichmann, wahl=anerkennen)

**`nq_kuell_papiere` – Das falsche Serviceheft** · Auftraggeber: Matthias Kuell · Rang ab hinterhof · 35 min Spielzeit, etwa 5 Spieltage

- *Anlass:* In einem Los, das Kuell vermittelt hat, ist das Serviceheft gefaelscht. Er will es leise regeln und bietet 200 Euro Ausgleich.
- *Ablauf:* Die Stempel gegen die Werkstattdaten pruefen. [pruefung] → Mit Kuell sprechen. [verhandlung]
- *Entscheidung:* Leise regeln oder melden? – **leise**: Kuell schuldet dir einen Gefallen; der Einlieferer macht weiter.; **melden**: Kuell verliert seine Kommission und respektiert dich danach mehr, nicht weniger.
- *Belohnung:* 200 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `auktion_gewonnen` x2

### Gefallen fuer Nachbarn (3)

**`nq_elfi_lieferwagen` – Der Lieferwagen der Baeckerei** · Auftraggeber: Elfi Trommer · Rang ab hinterhof · 30 min Spielzeit, etwa 14 Spieltage

- *Anlass:* Erster Frost, Elfis Lieferwagen springt nicht an, und um fuenf muessen die Broetchen ins Pflegeheim.
- *Ablauf:* Den Lieferwagen pruefen. [pruefung] → Reparieren oder Ersatz finden. [werkstatt]
- *Entscheidung:* Bis zur Loesung braucht Elfi einen Wagen. – **bestand**: Kilometer und Standtage auf dem Bestandswagen (K1); Elfi erzaehlt es jedem, der Broetchen kauft.; **tarek**: Zaehlt bei Tarek als Gefallen, nicht als Auftrag.; **nein**: Elfi faehrt mit dem Fahrrad. Ihr Morgensatz wird eine Woche kuerzer.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `jahresereignis_begonnen`(kennung=allradwochen_oberdorne)

**`nq_tarek_eigener_wagen` – Tareks Auto** · Auftraggeber: Tarek Sonnberg · Rang ab hinterhof · 35 min Spielzeit, etwa 5 Spieltage

- *Anlass:* Tarek will sein Auto verkaufen, schnell, und sagt nicht warum. Wer zweimal nachfragt, ohne etwas zu wollen, erfaehrt es: Schulden.
- *Ablauf:* Den Wagen ehrlich bewerten. [pruefung] → Einen Weg waehlen. [verhandlung]
- *Entscheidung:* Wie hilfst du Tarek? – **ankauf_fair**: Tarek hat Geld, du ein Auto mit normaler Marge.; **kommission**: Stellplatz belegt, kein Kapital gebunden; Tarek bleibt zwei Wochen in der Stadt.; **ausnutzen**: Tarek nimmt das Geld und meldet sich nicht mehr. Die Figur ist fuer diesen Spielstand verloren.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `person_getroffen`(person=tarek_sonnberg) x2

**`nq_hafenfest_hof` – Parkplatz zum Hafenfest** · Auftraggeber: Elfi Trommer · Rang ab hinterhof · 15 min Spielzeit, etwa 2 Spieltage · **wiederholbar (ohne Geld)**

- *Anlass:* Zum Hafenfest fehlen Parkplaetze. Elfi fragt, ob der Hof am Samstag fuer die Nachbarn offen sein kann - dann ruht der Verkauf.
- *Ablauf:* Den Bestand umstellen, damit Platz wird. [verkauf]
- *Entscheidung:* Verkaufstag oder Nachbarschaft? – **oeffnen**: Kein Verkauf an diesem Samstag; Elfis Fuersprache und ein Abend mit Menschen.; **verkaufen**: Normaler Umsatz; im naechsten Jahr fragt Elfi trotzdem wieder.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `jahresereignis_begonnen`(kennung=hafenfest_walbek)

### Wettbewerb gegen Nordkranz (5)

**`nq_preiskampf` – Der Preiskampf** · Auftraggeber: Vera Halm · Rang ab hinterhof · 60 min Spielzeit, etwa 28 Spieltage

- *Anlass:* Nordkranz verkauft Kleinwagen und Kompakte unter Marge. Vera sagt offen: vier Monate. Der Hof haelt das nicht so lange.
- *Ablauf:* Den Marktbericht lesen: welche Segmente sind betroffen? [einkauf] → Den Einkauf anpassen. [einkauf] → Vier Wochen ohne Liquiditaetswarnung ueberstehen. [verkauf]
- *Entscheidung:* Wie antwortest du? – **nische**: Der Hof wird fuer Nischen bekannt; Vera zieht den Preiskampf nach vier Monaten zurueck.; **zugestaendnisse**: Kleinere Marge, gleiche Kunden; die Verhandlungsmeisterschaft waechst schneller.; **mitgehen**: Der Hof verliert jeden Monat Geld; Sibel kuendigt die Warnung an. Das ist erlaubt, nur teuer.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 638 €** (gross).
- *Freischaltung:* `rivale_aufgetreten`(anlass=preiskampf)

**`nq_geteilte_auktion` – Die geteilte Auktion** · Auftraggeber: Vera Halm (mit Matthias Kuell) · Rang ab hinterhof · 50 min Spielzeit, etwa 7 Spieltage

- *Anlass:* Ein Leasingruecklauf von acht Fahrzeugen, nur als Paket. Vera schlaegt vor, es zu teilen: sie nimmt fuenf, du drei.
- *Ablauf:* Den eigenen Anteil bewerten und ein Limit setzen. [auktion] → Veras Angebot beantworten. [verhandlung]
- *Entscheidung:* Teilen mit der Kette? – **annehmen**: Weniger Risiko; Vera traegt den Transport fuer alle acht und weiss danach genau, was du kaufst.; **nachverhandeln**: Vera lacht und gibt dir zwei der besten. Respekt auf beiden Seiten.; **ablehnen**: Du bietest gegen Nordkranz; wer Kuell vorher etwas gesagt hat, bietet gegen jemanden, der es weiss.
- *Belohnung:* 0 € Geld, 320 € Sachwert; Bei Annahme: Nordkranz traegt den Transport deiner drei Fahrzeuge. **Deckel: 638 €** (gross).
- *Freischaltung:* (`auktion_betreten` x2 UND `rivale_aufgetreten`(anlass=auktion))

**`nq_jonas_abwerbung` – Das Angebot an Jonas** · Auftraggeber: Jonas Wiegand (mit Vera Halm) · Rang ab kleinhaendler · 30 min Spielzeit, etwa 7 Spieltage

- *Anlass:* Nordkranz bietet Jonas mehr Geld und geregelte Zeiten. Er zeigt dir den Brief und fragt, was du an seiner Stelle tun wuerdest.
- *Ablauf:* Mit Jonas ueber Lohn und Aufgaben verhandeln. [verhandlung]
- *Entscheidung:* Was bietest du? – **verantwortung**: Jonas bleibt und widerspricht dir zum ersten Mal fachlich. Standzeit sinkt (K10).; **geld**: Jonas bleibt; Personalkosten steigen nach K1.; **ziehen_lassen**: Jonas geht zu Nordkranz und gruesst weiter. Der Hof sucht einen Aufbereiter (K10).
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 1.600 €** (gross).
- *Freischaltung:* (`auftrag_erfuellt`(auftrag=nq_jonas_pruefung) UND `hoechster_haendlerrang` >= 2)

**`nq_kuell_blindgebot` – Der Blindgebot-Posten** · Auftraggeber: Matthias Kuell · Rang ab hinterhof · 40 min Spielzeit, etwa 5 Spieltage

- *Anlass:* Kuell hat einen Posten im Blindgebot, 'lief vorne gut'. Nordkranz bietet auch. Kuell fragt, wie hoch du gehst.
- *Ablauf:* Ein Limit aus der Einkaufsgrenze setzen. [auktion] → Bieten. [auktion]
- *Entscheidung:* Was sagst du Kuell? – **wahr_knapp**: Kuell gibt beim naechsten Mal einen besseren Tipp.; **falsch**: Klappt einmal. Kuell merkt es und gibt dir nur noch Lose, die er sonst nicht loswird.; **nichts**: Keine Information fliesst; du traegst den halben Tag Fahrt.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`kapitel_abgeschlossen`(kapitel=4) ODER `auktion_betreten` x3)

**`nq_sibel_andeutung` – Zwei Filialen, nicht eine** · Auftraggeber: Sibel Arlan (mit Vera Halm) · Rang ab fachhaendler · 45 min Spielzeit, etwa 28 Spieltage

- *Anlass:* Vor der naechsten Rahmenerhoehung will Sibel einen Liquiditaetsplan. Beim Durchsehen faellt ein Satz: 'Seegrund wird interessant, fuer mehrere.'
- *Ablauf:* Einen Liquiditaetsplan ueber zwoelf Wochen vorlegen. [buchhaltung] → Einen Standort Seegrund durchrechnen. [buchhaltung]
- *Entscheidung:* Kommst du Nordkranz in Seegrund zuvor? – **zuvorkommen**: Zweiter Standort, nur kostendeckend unter Verwaltung; Nordkranz baut dort nicht.; **abwarten**: Nordkranz eroeffnet in Seegrund; die Cabriosaison am See wird enger.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Sibel erhoeht den Rahmen einmal ohne Buergschaft (Kredit, kein Ertrag). **Deckel: 2.400 €** (gross).
- *Freischaltung:* `hoechster_haendlerrang` >= 3

### Behoerdenaerger (3)

**`nq_kurzzeitkennzeichen` – Das Kurzzeitkennzeichen** · Auftraggeber: Mila Brehm (mit Jonas Wiegand) · Rang ab hinterhof · 25 min Spielzeit, etwa 5 Spieltage

- *Anlass:* Jonas ist mit einem Kurzzeitkennzeichen zum Einkaufen gefahren. Das war nicht erlaubt. Ein Bussgeldbescheid liegt in der Post.
- *Ablauf:* Den Bescheid lesen und das Fahrtenbuch pruefen. [buchhaltung] → Eine Regel fuer Ueberfuehrungen festlegen. [beratung]
- *Entscheidung:* Wer zahlt, und was aendert sich? – **hof_zahlt**: Jonas wird zuverlaessiger; Mila sieht ein sauberes Fahrtenbuch.; **jonas_zahlt**: Jonas zahlt in Raten und erzaehlt es seiner Mutter. Keine weitere Folge.; **einspruch**: Mila setzt den Hof auf ihre kleine Liste; der naechste Vorgang wird geprueft.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `uebergabe_durchgefuehrt` x8

**`nq_umweltzone_tausch` – Diesel vor dem Stichtag** · Auftraggeber: Udo Lenkeit · Rang ab hinterhof · 40 min Spielzeit, etwa 14 Spieltage

- *Anlass:* Die Umweltzonenpruefung kommt in 28 Tagen. Udo hat fuenf Diesel in Mitte stehen, die dort keiner mehr will, und schlaegt einen Tausch vor.
- *Ablauf:* Udos Diesel bewerten. [pruefung] → Tauschen: Diesel nach Walbek, Benziner nach Mitte. [verhandlung]
- *Entscheidung:* Wie fair tauschst du? – **fair**: Udo zahlt einen kleinen Ausgleich und gibt dir seine Vergleichspreise fuer ein Jahr.; **ausnutzen**: Mehr Rohertrag; Udo kommt nicht mehr zum Stammtisch, wenn du dort bist.
- *Belohnung:* 180 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `jahresereignis_begonnen`(kennung=umweltzonenpruefung)

**`nq_betriebspruefung` – Die Betriebspruefung** · Auftraggeber: Mila Brehm (mit Lena Dornegg) · Rang ab hinterhof · 45 min Spielzeit, etwa 10 Spieltage

- *Anlass:* Wer dreimal auffaellt, wird geprueft. Mila hat es nicht angekuendigt. Lena kommt am Abend mit einem Ordner.
- *Ablauf:* Belege der letzten drei Monate zusammenstellen. [buchhaltung] → Die Pruefung durchstehen. [buchhaltung]
- *Entscheidung:* Wie gehst du in die Pruefung? – **offen**: Kleines Bussgeld; Mila streicht den Hof von ihrer Liste.; **lena**: Lena regelt es sachlich und erinnert dich ein Quartal lang daran.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 638 €** (gross).
- *Freischaltung:* (`buchungsfehler` >= 3 ODER `eigene_taeuschungen` >= 2 ODER `bussgelder` >= 1)

### Pressetermin (3)

**`nq_serie_ein_satz` – Ein Satz fuer die Serie** · Auftraggeber: Derya Kolbe · Rang ab hinterhof · 20 min Spielzeit, etwa 3 Spieltage

- *Anlass:* 'Ich habe mit vier Haendlern gesprochen. Drei sagen, Historie sei Nebensache. Was sagen Sie?'
- *Ablauf:* Einen Fall mit geschlossener Historie als Beleg zeigen. [pruefung] → Den Satz sagen. [beratung]
- *Entscheidung:* Was sagst du? – **mit_beleg**: Derya zitiert woertlich; sie kommt fuer die Gegenprobe wieder.; **werbung**: Derya schreibt ihn, mit dem Zusatz 'ohne Beleg'.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`kapitel_abgeschlossen`(kapitel=2) ODER `fahrzeuge_verkauft` >= 8)

**`nq_leserbrief` – Der Leserbrief** · Auftraggeber: Derya Kolbe · Rang ab hinterhof · 30 min Spielzeit, etwa 5 Spieltage

- *Anlass:* Ein Kunde hat nach einer Reklamation einen wuetenden Leserbrief geschrieben. Derya will eine Stellungnahme vor Druck.
- *Ablauf:* Den Fall nachlesen: Vertrag, Offenlegung, Gewaehrleistung. [pruefung] → Antworten. [beratung]
- *Entscheidung:* Wie antwortest du? – **fakten**: Der Brief erscheint mit deiner Antwort; die Beschwerde wirkt halb so stark (K6).; **schweigen**: 'Wollte sich nicht aeussern.' Die Beschwerde wirkt voll.; **angreifen**: Derya druckt es woertlich. Im Viertel spricht man darueber, nicht ueber den Mangel.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`auftrag_erfuellt`(auftrag=nq_serie_ein_satz) UND `beschwerde_oeffentlich`)

**`nq_offene_hebebuehne` – Tag der offenen Hebebuehne** · Auftraggeber: Udo Lenkeit (mit Derya Kolbe, Bruno Kessel) · Rang ab hinterhof · 25 min Spielzeit, etwa 1 Spieltage · **wiederholbar (ohne Geld)**

- *Anlass:* Die Innung laedt Buerger in die Werkstaetten, Derya berichtet. Udo fragt, ob dein Hof mitmacht und was du zeigst.
- *Ablauf:* Ein Fahrzeug auf der Buehne vorbereiten. [werkstatt] → Den Besuchern etwas zeigen. [beratung]
- *Entscheidung:* Was zeigst du? – **mangel**: Besucher lernen etwas; zwei Bewerbungen und ein Absatz im Anzeiger.; **glanz**: Viel Kaffee, wenige Fragen.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `jahresereignis_begonnen`(kennung=hebebuehnentag)

### Hilfe fuer einen Anfaenger (3)

**`nq_jonas_kratzer` – Der Kratzer** · Auftraggeber: Jonas Wiegand · Rang ab hinterhof · 20 min Spielzeit, etwa 2 Spieltage

- *Anlass:* Beim Nachpruefen findest du eine wegpolierte Stelle, die Jonas nicht gemeldet hat. Der kleinste Betrug im Spiel.
- *Ablauf:* Die Aufbereitung nachpruefen. [pruefung] → Mit Jonas reden. [beratung]
- *Entscheidung:* Wie reagierst du? – **erklaeren**: Jonas meldet ab jetzt alles, auch das Peinliche.; **abmahnen**: Jonas meldet ab jetzt nichts mehr, was er selbst verursacht hat.; **uebergehen**: Jonas lernt, dass es egal ist.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `aufbereitung_abgeschlossen` x3

**`nq_jonas_pruefung` – Die Pruefung** · Auftraggeber: Jonas Wiegand (mit Bruno Kessel, Ilka Marosch) · Rang ab hinterhof · 40 min Spielzeit, etwa 21 Spieltage

- *Anlass:* 'Wenn ich am Donnerstag frei bekomme, schaff ich die Pruefung. Wenn nicht, dann halt nicht.' Er versteht die Theorie nicht und traut sich nicht zu fragen.
- *Ablauf:* Drei Donnerstage freistellen. [buchhaltung] → Mit Jonas drei Auftraege gemeinsam machen. [werkstatt] → Die Pruefung. [werkstatt]
- *Entscheidung:* Wer erklaert Jonas die Theorie? – **bruno**: Jonas diagnostiziert spaeter nach Gehoer.; **ilka**: Jonas fotografiert ab jetzt alles.; **selbst**: Drei Abende gehen an die Arbeit; Jonas bleibt laenger auf dem Hof.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `auftrag_erfuellt`(auftrag=nq_jonas_kratzer)

**`nq_tarek_lehrzeit` – Tarek bleibt** · Auftraggeber: Tarek Sonnberg · Rang ab hinterhof · 45 min Spielzeit, etwa 14 Spieltage

- *Anlass:* Tarek fragt, ob er bleiben und auf dem Hof arbeiten kann. Er kennt Fahrer und Hoefe, aber keinen Pruefschritt.
- *Ablauf:* Tarek bei drei Besichtigungen mitnehmen. [pruefung] → Ihn einen Einkauf selbst machen lassen. [einkauf]
- *Entscheidung:* Soll Tarek bleiben? – **einstellen**: Ein Mitarbeiter mit Kontakten und ohne Erfahrung; seine Fehler sind deine Lehrstunden. Lohn nach K1.; **abraten**: Tarek faehrt weiter und ruft oefter an.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* (`auftrag_erfuellt`(auftrag=nq_tarek_eigener_wagen) UND `beziehungsstufe_erreicht`(person=tarek_sonnberg, stufe=2))

### Reihe um ein Fahrzeug (Wagen 3) (4)

**`nq_coupe_herkunft` – Wagen 3 (1): Woher** · Auftraggeber: Greta Dornegg · Rang ab hinterhof · 30 min Spielzeit, etwa 5 Spieltage

- *Anlass:* Walter hat das Orventa-Coupe von 1991 zwanzig Jahre nie verkauft. In seiner Mappe steht nur ein Name aus Oberdorne.
- *Ablauf:* Die Papiere gegen Walters Notiz pruefen. [pruefung] → In Gretas Kundenkartei nachsehen. [pruefung]
- *Belohnung:* 0 € Geld, 0 € Sachwert; Albumfeld Baujahrzehnte (1990er). **Deckel: 273 €** (klein).
- *Freischaltung:* (`kapitel_abgeschlossen`(kapitel=2) ODER `papierpruefungen` >= 4)

**`nq_coupe_erstbesitzer` – Wagen 3 (2): Der erste Besitzer** · Auftraggeber: Norbert Sahm · Rang ab hinterhof · 40 min Spielzeit, etwa 7 Spieltage

- *Anlass:* Norbert kennt den Namen: ein Landarzt, der den Wagen neu kaufte und 2004 an Walter gab - gegen einen Gefallen, den keiner aufschrieb.
- *Ablauf:* Die Historie schliessen. [pruefung] → Den Zustand im Vollcheck festhalten. [pruefung]
- *Entscheidung:* Der Wagen ist ehrlich, aber muede. Was tust du? – **restaurieren**: Die Reihe geht weiter; Kapital und Hebebuehne gebunden.; **so_verkaufen**: Die Reihe endet hier mit einer kurzen Szene; ein Sammler zahlt fuer die Geschichte (K1-Historienzuschlag).
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 273 €** (klein).
- *Freischaltung:* `auftrag_erfuellt`(auftrag=nq_coupe_herkunft)

**`nq_coupe_restaurierung` – Wagen 3 (3): Das Teil, das es nicht mehr gibt** · Auftraggeber: Bruno Kessel · Rang ab hinterhof · 70 min Spielzeit, etwa 21 Spieltage

- *Anlass:* Die Zylinderkopfdichtung ist neu lieferbar, die Innenverkleidung nicht. Bruno kennt die Sattlerei Pahl. Und den Teilehof.
- *Ablauf:* Die Mechanik mit Bruno machen. [werkstatt] → Fuer die Innenverkleidung eine Loesung finden. [werkstatt] → Abnahme im Vollcheck. [pruefung]
- *Entscheidung:* Woher kommt die Verkleidung? – **pahl**: Albumfeld in Bestzustand; 21 Markttage Standkosten mehr (K1).; **teilehof**: Offenlegungspflichtig; Sammler zahlen weniger.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Spur in Chronik und Beziehung. **Deckel: 638 €** (gross).
- *Freischaltung:* `quest_entscheidung_getroffen`(auftrag=nq_coupe_erstbesitzer, entscheidung=zustand, wahl=restaurieren)

**`nq_coupe_heimkehr` – Wagen 3 (4): Heimkehr** · Auftraggeber: Derya Kolbe (mit Norbert Sahm, Greta Dornegg) · Rang ab hinterhof · 40 min Spielzeit, etwa 7 Spieltage

- *Anlass:* Derya schreibt ueber den Wagen. Danach melden sich zwei: die Enkelin des Landarztes und ein Sammler von den Fahrzeugtagen Lindhafen.
- *Ablauf:* Beide Interessenten empfangen. [beratung] → Entscheiden und abschliessen. [verkauf]
- *Entscheidung:* Wer bekommt den Wagen? – **enkelin**: Hall-of-Fame-Eintrag; Norbert erzaehlt es im ganzen Becken.; **sammler**: Mehr Rohertrag; der Wagen verlaesst das Becken.; **behalten**: Museumsstueck; entgangener Erloes steht in der Chronik.
- *Belohnung:* 0 € Geld, 0 € Sachwert; Hall-of-Fame-Eintrag 'Wagen 3'. **Deckel: 638 €** (gross).
- *Freischaltung:* `auftrag_erfuellt`(auftrag=nq_coupe_restaurierung)


### 4.4 Wie Nebenquests zur Hauptgeschichte stehen

- **Ohne Geschichte erreichbar:** 35 von 36. Viele haben eine ODER-Freischaltung „nach Akt 2 **oder** nach acht Verkäufen".
- **Nur mit Geschichte:** `nq_teichmann_kette` – sie entsteht nur, wenn der Spieler in Akt 3 den Fehler anerkennt. Das ist Absicht: eine Folge, kein Zwang.
- **Nur nach einer Entscheidung:** `nq_coupe_restaurierung` (nur bei „restaurieren"), `nq_hanne_rahmenvertrag` (unerreichbar, wenn man Hanne beim Altwagen schönrechnet – über die Figurenbeziehung), `nq_jonas_abwerbung` (nur, wenn Jonas die Prüfung gemacht hat).

---

## 5. (c) Figurenbeziehungen als Spielsystem

### 5.1 Achsen statt Herzchen

Jede Figur hat **zwei Achsen** aus fünf: **Vertrauen** (Ehrlichkeit, Offenlegung, gehaltene Zusagen), **Nähe** (Zeit ohne Geschäft), **Respekt** (Facharbeit, die die Figur selbst gut findet), **Verbindlichkeit** (Termine, Zahlungen, Absprachen) und – nur bei Walter – **Deutung** (gelesene Notizen). Jede Achse hat fünf Stände von −2 bis +2, angezeigt als Wort: abweisend, kühl, neutral, freundlich, verbunden. Keine Zahl, kein Balken (R4 §3.3: „nicht wie ein Warenautomat").

Eine Achse ändert sich **nur durch ein Ereignis** – eine Wahl in einer Quest (`folgen[].figur/achse/richtung`), eine Handlung im Handel (Offenlegung, verschwiegener Mangel, gehaltene Zusage). Jede Änderung erzeugt `figurenachse_geaendert` mit Ursache; so ist jede Beziehung aus der Historie nachvollziehbar.

### 5.2 Was eine Beziehung bewirkt

| Wirkungsart | Beispiel | Grenze |
|---|---|---|
| **Tipp** | Bruno benennt ein Geräusch, Küll nennt ein lohnendes Los, Norbert die Fundliste | nur Information, kein Preis |
| **Zugang** | Milas Donnerstagstermin und Händlerschalter, Ilkas Termin binnen zwei Tagen, Norberts Ordner, Paulas Erstanfrage | spart Zeit und Standtage, erzeugt kein Geld |
| **Preis** | Ilka: sechs Gutachten 20 % günstiger; Küll: drei Lose halbe Kommission | **immer begrenzt** (`begrenzt_auf`), nur Geschäftsfiguren, Sachwert im Deckel |
| **Hilfe in der Krise** | Sibel: Rahmen ohne Bürgschaft; Bruno: Notreparatur, Rechnung später; Udo: Ladenhüter im Tausch zum Marktwert; Lena: Ausweg vorrechnen | **einmal je Spieljahr**, Ereignis `krisenhilfe_erhalten`; Kredit ist kein Ertrag |
| **Information** | Lenas Quartalsauswertung, Elfis Morgensatz, Veras Vorankündigung | – |
| **Szene** | Tareks Nachtfahrt, Gretas Schlüssel, Deryas Porträt | – |

Private Figuren (Greta, Tarek, Elfi) haben **keine** Preiswirkung; Tarek fährt zum normalen Speditionstarif, die Beziehung entscheidet nur, ob er erreichbar ist. Damit ist ein Widerspruch zur Weltbibel aufgelöst, die bei Tarek „den günstigsten Fernkauf" verspricht (Abschnitt 13).

### 5.3 Abgrenzung zu K5

Für die sechs Figuren mit privatem Strang (Greta, Tarek, Bruno, Lena, Norbert, Elfi) führt K5 (`daten/privatleben.json → beziehungen`) die Stufen 1 bis 3, die Abendszenen und das Abkühlen durch abgelehnte Einladungen. K4 ergänzt nur die **geschäftlichen** Wirkungen und die Quest-Haken; jede dieser Figuren trägt in `quests.json` den Verweis `privatleben_siehe`. Beide Kapitel teilen die Regel: Zeit allein kühlt nie ab.

### 5.4 Wie man eine Beziehung verliert

Verlieren geschieht durch **Handlungen gegen die Werte der Figur**, nie durch Abwesenheit. Das Prüfskript lehnt jede Verlustbedingung ab, die `nicht` innerhalb eines `zeitfenster` enthält („hat 28 Tage nichts getan"). Drei Figuren sind **unwiderruflich verlierbar**: Ilka Marosch (Gutachten verschwinden lassen), Rolf Teichmann (wegschicken), Norbert Sahm (Klassiker in Teilen verkaufen). Tarek ist nach „ausnutzen" für den Spielstand verloren. Alle anderen haben einen Weg zurück (`wiedergewinnen_de`).

### 5.5 Die 18 Figuren

| Figur | Achsen | Wirkungen (ab Achse:Stufe) | Gewinnen durch | Verlieren durch | Wiedergewinnen |
|---|---|---|---|---|---|
| Greta Dornegg | vertrauen, naehe | tipp (naehe:1): Nennt Altkunden und Vorbesitzer mit Namen.<br>information (naehe:2): Oeffnet die Kundenkartei 1998 bis 2012.<br>szene (vertrauen:2): Gibt den Schluessel zum dritten Aktenschrank. | Abende am Kuechentisch.<br>Offenlegung bei Verkaeufen. | Wiederholt Maengel verschweigen. → Sie zieht sich zurueck; ihre dritte Szene kommt erst nach drei vollstaendigen Offenlegungen. | Drei vollstaendige Offenlegungen in Folge. |
| Walter Dornegg | deutung | information (deutung:1): Jede gelesene Randnotiz ist ein Hinweis in einer Fahrzeughistorie. | Notizen und Briefe lesen. | – | Walter ist verstorben; die Deutung seiner Briefe kann sich nur vertiefen, nie verlieren. |
| Lena Dornegg | respekt, naehe | information (respekt:1): Bringt eine Quartalsauswertung, die niemand bestellt hat.<br>krisenhilfe (naehe:2): Einmal je Spieljahr: rechnet in einer Liquiditaetskrise einen Ausweg vor (Information, kein Geld). *[1× je Spieljahr]* | Liquiditaetswarnungen ernst nehmen.<br>Monatsabschluss ohne Fehler. | Drei Liquiditaetswarnungen hintereinander ignorieren. → Streit am Kuechentisch; die Quartalsauswertung bleibt ein Quartal aus. | Ein Quartal ohne Liquiditaetswarnung. |
| Vera Halm | respekt, verbindlichkeit | information (respekt:2): Sagt offen, welche Segmente sie als naechstes angreift (eine Woche Vorlauf).<br>zugang (verbindlichkeit:2): Ruft an, wenn ihre Zentrale ihr in den Ruecken faellt: gemeinsame Absprache an der Grenze des Erlaubten. | Hoeflich ablehnen, Zusagen halten.<br>Im Preiskampf ausweichen statt mitgehen. | Zusagen an Nordkranz brechen. → Vera bleibt hoeflich und rechnet dich aus ihren Planungen heraus. | Eine gehaltene schriftliche Zusage. |
| Bruno Kessel | naehe, respekt | tipp (naehe:1): Benennt ein Geraeusch, bevor du es beschreibst.<br>zugang (respekt:2): Drei Abende Lehrgang: danach sparst du bei einem Mangeltyp eine Pruefstufe.<br>krisenhilfe (naehe:2): Einmal je Spieljahr: Notreparatur sofort, Rechnung spaeter. *[1× je Spieljahr]* | Fremdwerkstatt Kessel beauftragen und Notloesungen offenlegen. | Notloesungen als Reparatur verkaufen. → Bruno repariert weiter, erklaert aber nichts mehr. | Eine Notloesung offenlegen und richtig nachbessern. |
| Ilka Marosch | vertrauen, respekt | zugang (vertrauen:1): Gutachtentermin binnen zwei Tagen.<br>preis (vertrauen:2): Rahmenvertrag: die naechsten sechs Gutachten 20 Prozent guenstiger. *[max 6×, 360 €]* | Gutachten beauftragen und Befunde offenlegen. | Ein Gutachten verschwinden lassen oder ihre Befunde verschweigen. → Zugang dauerhaft verloren; Gutachten kosten danach das Doppelte bei schlechteren Leuten. | Nicht wiederzugewinnen in diesem Spielstand (dauerhafte Entscheidung, Tabelle in K4 Abschnitt 6). |
| Tarek Sonnberg | naehe, vertrauen | zugang (naehe:1): Uebernimmt Transporte und Fernkauf zum normalen Speditionstarif, wenn er erreichbar ist.<br>szene (naehe:2): Die Nachtfahrt nach Lindhafen, eine Szene ohne Geschaeft. | Abende ohne Auftrag. | Dreimal nur fuer Transporte anrufen, ohne einen Abend dazwischen. → Beim dritten Mal eine Absage, beim vierten keine Antwort. | Zwei Abende ohne Auftrag; nach 'ausnutzen' in Tareks Auto nicht mehr moeglich. |
| Hanne Pries | vertrauen, naehe | information (naehe:1): Empfiehlt den Hof im Stadtteil (sichtbar als Empfehlungsereignis).<br>zugang (vertrauen:2): Bietet den Rahmenvertrag an. | Zuverlaessige Fahrzeuge zum knappen Preis. | Eine Reklamation zu ihren Lasten loesen. → Sie kauft weiter, empfiehlt aber nicht mehr. | Die naechste Reklamation kulant loesen. |
| Jonas Wiegand | vertrauen, respekt | information (vertrauen:1): Meldet eigene Fehler.<br>tipp (respekt:2): Widerspricht fachlich, wenn eine Aufbereitung falsch geplant ist. | Verantwortung uebertragen. | Abmahnen ohne Erklaerung. → Jonas meldet nichts mehr, was er selbst verursacht hat. | Drei Auftraege gemeinsam ohne Nacharbeit. |
| Sibel Arlan | vertrauen, verbindlichkeit | information (vertrauen:1): Zeigt die Kassenkurve der naechsten sechs Wochen.<br>krisenhilfe (verbindlichkeit:2): Einmal je Spieljahr: Rahmenerhoehung ohne Buergschaft (Kredit, kein Ertrag). *[1× je Spieljahr]* | Raten puenktlich zahlen. | Drei Warnungen ignorieren. → Fahrzeugbriefe gehen in Verwahrung; Freigabe dauert Tage. | Ein Quartal mit puenktlichen Raten. |
| Rolf Teichmann | vertrauen, naehe | information (vertrauen:2): Seine Kollegen aus dem Handwerk kommen als Kunden (innerhalb des K1-Kundenstromdeckels). | Den Fehler anerkennen. | Ihn wegschicken. → Er kommt nie wieder; seine Kollegen auch nicht. | Nach 'wegschicken' nicht mehr moeglich. |
| Mila Brehm | vertrauen, respekt | zugang (vertrauen:1): Donnerstag sieben Uhr, kein Wartebereich.<br>zugang (vertrauen:2): Haendlerschalter: Sammelvorgaenge, Kurzzeitkennzeichen auf Vorrat. | Vollstaendige Vorgaenge. | Dreimal unvollstaendig erscheinen. → Betriebspruefung ohne Ankuendigung (Quest Die Betriebspruefung). | Die Betriebspruefung offen bestehen. |
| Derya Kolbe | vertrauen, respekt | information (vertrauen:1): Kuendigt Berichte am Vorabend an (R10 M.5).<br>szene (vertrauen:2): Ein ganzes Portraet ueber den Hof. | Saetze mit Beleg. | Sie anluegen. → Gegenrecherche; die naechste Stellungnahme wird doppelt geprueft. | Eine Stellungnahme mit Beleg nach der Gegenrecherche. |
| Norbert Sahm | vertrauen, naehe | tipp (naehe:1): Erste Fundliste: drei Hinweise, zwei nutzlos, einer sehr gut.<br>zugang (vertrauen:2): Der Ordner: vollstaendiges Verzeichnis und Fuersprache im Becken. | Klassiker erhalten statt zerlegen. | Einen Klassiker in Teilen verkaufen. → Keine Hinweise mehr. Er sagt nicht, warum. | Nach 'teile' nicht mehr moeglich; das Klassikerzertifikat oeffnet nur die Halle, nicht Norbert. |
| Paula Renk | verbindlichkeit, respekt | zugang (verbindlichkeit:1): Fragt bei Flottenbedarf zuerst beim Hof. | Termine halten. | Einen Liefertermin reissen ohne Vorwarnung. → Paula kauft beim naechsten Mal bei Nordkranz. | Zwei puenktliche Einzellieferungen. |
| Matthias Kuell | respekt, verbindlichkeit | tipp (respekt:1): Ein Los, das sich lohnt, und eines, das sich nicht lohnt.<br>preis (verbindlichkeit:2): Halbe Kommission auf die naechsten drei Lose. *[max 3×, 375 €]* | Ihm Wahres sagen, das nichts verraet. | Ihn anluegen. → Nur noch Lose, die er sonst nicht loswird. | Zwei Auktionen mit ehrlicher Auskunft. |
| Udo Lenkeit | vertrauen, naehe | information (vertrauen:1): Ehrliche Vergleichspreise aus Grauthal-Mitte.<br>krisenhilfe (naehe:2): Einmal je Spieljahr: nimmt einen Ladenhueter im Tausch zum Marktwert. *[1× je Spieljahr]* | Stammtisch besuchen. | Seinen Druck ausnutzen. → Er spricht nicht mehr mit dir; seine zwoelf Plaetze gehen an Nordkranz. | Nach 'druecken' nicht mehr moeglich. |
| Elfi Trommer | vertrauen, naehe | information (naehe:0): Der Morgensatz fasst zusammen, was waehrend einer Pause passiert ist.<br>information (naehe:2): Erzaehlt, was Nordkranz im Viertel fragt. | Gefallen fuer die Nachbarschaft. | Etwas Unehrliches, das sie erfaehrt. → Ihr Morgensatz warnt vor dem Hof statt ihn zu empfehlen. | Zwei Gefallen ohne Gegenleistung. |

---

## 6. (d) Entscheidungen mit Folgen, die nicht rückholbar sind

Das Prüfskript zählt **85 dauerhafte, nicht rückholbare Folgen in 37 Entscheidungen**. Die wichtigsten (erzeugt aus `quests.json`):

| Wo | Entscheidung | Wahl | Was sich dauerhaft ändert | Rückholbar? |
|---|---|---|---|---|
| `akt_2` | Wagen 4 hat einen alten Unfallschaden, der in keinem Papier steht. Was tust du? | **offenlegen** | Ilka Marosch notiert den Hof als verlaesslich; Gutachtentermine binnen zwei Tagen. | nein |
| `akt_2` | Wagen 4 hat einen alten Unfallschaden, der in keinem Papier steht. Was tust du? | **verschweigen** | Eigene Taeuschung im Spielstand. Faellt sie auf, verliert der Hof Ilka Marosch dauerhaft (Gutachten doppelt so teuer bei schlechteren Leuten). Greta zieht sich zurueck: ihre dritte Stufe (der Schluessel) kommt erst nach einer spaeteren Offenlegung. | nein |
| `akt_3` | Wie bereinigst du den Vorgang Teichmann? | **bezahlen** | Teichmann nimmt das Geld und schweigt. Die Nachbarschaft erfaehrt nichts, weder gut noch schlecht. Die Kette der Vorbesitzer bleibt im Dunkeln; die Folgequest 'Die Kette' wird nie angeboten. | nein |
| `akt_3` | Wie bereinigst du den Vorgang Teichmann? | **anerkennen** | Teichmann erzaehlt es im Viertel; Kundenstrom in Walbek steigt fuer 28 Spieltage (innerhalb des K1-Deckels). Die Folgequest 'Die Kette der Vorbesitzer' wird angeboten. | nein |
| `akt_3` | Wie bereinigst du den Vorgang Teichmann? | **wegschicken** | Elfi erzaehlt es woertlich weiter; Teichmanns Kollegen kaufen nie mehr am Hof. Greta erreicht ihre dritte Stufe in diesem Spielstand nicht mehr. | nein |
| `akt_4` | Du erfaehrst, dass Kuell auch fuer Nordkranz arbeitet. Was tust du? | **pruefend_nutzen** | Kuell bleibt Zugang zu Losen; seine Tipps werden besser, weil du ihn nicht anluegst. | nein |
| `akt_4` | Du erfaehrst, dass Kuell auch fuer Nordkranz arbeitet. Was tust du? | **offen_ansprechen** | Kuell gibt es zu und verlangt danach weniger Kommission von dir; Vera Halm erfaehrt davon. | nein |
| `akt_4` | Du erfaehrst, dass Kuell auch fuer Nordkranz arbeitet. Was tust du? | **fallen_lassen** | Kein Zugang mehr ueber Kuell; Auktionen nur noch selbst und mit halbem Tag Fahrzeit. | nein |
| `akt_5` | Franchise oder unabhaengig? | **franchise** | Schild und Hausfarbe Nordkranz; Finanzierung im Haus, Einkauf in Posten, Werbung zentral. Franchisegebuehr auf den Rohertrag, Standzeitvorgabe 45 Markttage, nichts unter 3.000 Euro im Bestand. Norbert Sahm gibt keine Fundhinweise mehr, bis der Hof das Klassikerzertifikat traegt. Vera Halm wird Vorgesetzte und Verbuendete gegen ihre eigene Zentrale. | nein |
| `akt_5` | Franchise oder unabhaengig? | **unabhaengig** | Eigenes Schild 'Autohaus Dornegg - geprueftes Haus'; Ruf bei Kaeufern und Branche steigt. Der Preiskampf geht weiter; keine eigene Finanzierung, nur vermittelt ueber die Regionalbank. Vera Halm bleibt Gegenspielerin mit Respekt; sie ruft an, wenn ihre Zentrale ihr in den Ruecken faellt. | nein |
| `akt_6` | Was zeigst du Derya Kolbe? | **buecher_offen** | Ein faires Portraet; der Hof steht in der Serie als Beispiel. Wirkung wie ein Pressebericht nach K6. | nein |
| `akt_6` | Was zeigst du Derya Kolbe? | **nur_erfolge** | Derya prueft gegen; der Artikel nennt die Luecke. Kundenstrom unveraendert, Rufachse Branche sinkt. | nein |
| `nq_scheune_schartenhof` | Was wird aus dem Trutz? | **erhalten_verkaufen** | Norbert gibt den Ordner frei: voller Zugang zur Fundliste. | nein |
| `nq_scheune_schartenhof` | Was wird aus dem Trutz? | **museum** | Kapital gebunden (K3 Sammlerfahrzeug), Albumfeld, Besucher am Samstag. | nein |
| `nq_scheune_schartenhof` | Was wird aus dem Trutz? | **teile** | Norbert gibt dir nie wieder einen Hinweis. Er sagt nicht, warum. | nein |
| `nq_tarek_eigener_wagen` | Wie hilfst du Tarek? | **ankauf_fair** | Tarek hat Geld, du ein Auto mit normaler Marge. | nein |
| `nq_tarek_eigener_wagen` | Wie hilfst du Tarek? | **kommission** | Stellplatz belegt, kein Kapital gebunden; Tarek bleibt zwei Wochen in der Stadt. | nein |
| `nq_tarek_eigener_wagen` | Wie hilfst du Tarek? | **ausnutzen** | Tarek nimmt das Geld und meldet sich nicht mehr. Die Figur ist fuer diesen Spielstand verloren. | nein |
| `nq_tacho_serie` | Der Nachweis steht. Was tust du? | **anzeige** | Ilka bietet den Rabatt auf die naechsten Gutachten an; Mila Brehm merkt sich den Hof positiv. | nein |
| `nq_tacho_serie` | Der Nachweis steht. Was tust du? | **weiterverkaufen** | Eigene Taeuschung. Ilka hat das Gutachten und bricht den Kontakt dauerhaft ab. | nein |
| `nq_lenkeit_zwoelf_plaetze` | Uebernimmst du Lenkeits zwoelf Plaetze? | **uebernehmen** | Zweiter Standort, nur kostendeckend unter Verwaltung (Leitplanke); Udos Stammkunden bleiben, wenn du sie gut behandelst. | nein |
| `nq_lenkeit_zwoelf_plaetze` | Uebernimmst du Lenkeits zwoelf Plaetze? | **absagen** | Nordkranz hat ab dann zwei Standorte in der Stadt. Udo bleibt dein Freund. | nein |
| `nq_lenkeit_zwoelf_plaetze` | Uebernimmst du Lenkeits zwoelf Plaetze? | **druecken** | Udo verkauft an Nordkranz und spricht nie wieder mit dir. | nein |
| `nq_hanne_zuverlaessig` | Der zweite Altwagen ist Schrott. Was sagst du Hanne? | **ehrlich** | Hanne erzaehlt dir, wie es um den Dienst wirklich steht. | nein |
| `nq_hanne_zuverlaessig` | Der zweite Altwagen ist Schrott. Was sagst du Hanne? | **schoenrechnen** | Sie merkt es beim Nachrechnen; der Rahmenvertrag wird nie angeboten. | nein |
| `nq_jonas_abwerbung` | Was bietest du? | **verantwortung** | Jonas bleibt und widerspricht dir zum ersten Mal fachlich. Standzeit sinkt (K10). | nein |
| `nq_jonas_abwerbung` | Was bietest du? | **ziehen_lassen** | Jonas geht zu Nordkranz und gruesst weiter. Der Hof sucht einen Aufbereiter (K10). | nein |
| `nq_sibel_andeutung` | Kommst du Nordkranz in Seegrund zuvor? | **zuvorkommen** | Zweiter Standort, nur kostendeckend unter Verwaltung; Nordkranz baut dort nicht. | nein |
| `nq_sibel_andeutung` | Kommst du Nordkranz in Seegrund zuvor? | **abwarten** | Nordkranz eroeffnet in Seegrund; die Cabriosaison am See wird enger. | nein |
| `nq_paula_flotte` | Paula bietet danach einen Rahmenvertrag fuer ihre ganze Flotte. | **annehmen** | Dauerkundin mit sechzig Tagen Zahlungsziel; bricht ihr Bau ein, kommt die Absage ohne Vorwarnung von ihr, aber mit Vorwarnung von Sibel. | nein |
| `nq_paula_flotte` | Paula bietet danach einen Rahmenvertrag fuer ihre ganze Flotte. | **ablehnen** | Paula fragt nie wieder nach einem Rahmenvertrag, kauft aber einzeln. | nein |
| `nq_coupe_heimkehr` | Wer bekommt den Wagen? | **enkelin** | Hall-of-Fame-Eintrag; Norbert erzaehlt es im ganzen Becken. | nein |
| `nq_coupe_heimkehr` | Wer bekommt den Wagen? | **sammler** | Mehr Rohertrag; der Wagen verlaesst das Becken. | nein |
| `nq_coupe_heimkehr` | Wer bekommt den Wagen? | **behalten** | Museumsstueck; entgangener Erloes steht in der Chronik. | nein |
| `nq_jonas_kratzer` | Wie reagierst du? | **erklaeren** | Jonas meldet ab jetzt alles, auch das Peinliche. | nein |
| `nq_jonas_kratzer` | Wie reagierst du? | **abmahnen** | Jonas meldet ab jetzt nichts mehr, was er selbst verursacht hat. | nein |
| `nq_walters_privatwagen` | Was geschieht mit Walters Wagen? | **verkaufen** | Kasse plus Rohertrag nach K1. Greta schaut eine Woche nicht aus dem Fenster. | nein |
| `nq_walters_privatwagen` | Was geschieht mit Walters Wagen? | **privatwagen** | Kein Erloes; der Wagen steht in der Hofansicht und Greta faehrt sonntags mit. | nein |
| `nq_walters_privatwagen` | Was geschieht mit Walters Wagen? | **greta** | Kein Erloes; Lena haelt es fuer Unsinn und sagt es einmal. | nein |

**Warum so viele unumkehrbare Folgen kein Frust sind:** Keine dieser Folgen löscht Fortschritt, Geld oder Spielstand (R8 §H). Sie schließen eine Tür und öffnen meist eine andere: Wer Teichmann bezahlt, verliert die Folgequest, behält aber den Frieden; wer Ilka verliert, kauft Gutachten teurer bei anderen. Jede Folge war vorher sichtbar – im Text der Option steht, was geschieht.

---

## 7. (e) Quests und Geld

### 7.1 Die Regel

Eine Quest darf **nie eine unendliche Geldquelle** sein und **nie das Wirtschaftsmodell aus K1 aushebeln**. Umgesetzt in vier Stufen:

1. **Deckel je Quest** aus `preismodell.json → belohnungsdeckel` × `fortschritt_referenz.wochengewinn_eur` des Rangs, ab dem die Quest frühestens erscheint: kleine Nebenquest 15 %, große 35 % (höchstens die harte Obergrenze je Rang), Akt 60 %. Gezählt wird **Geld plus Sachwert**, und bei Entscheidungen der **höchste** Wert über alle Optionen.
2. **Nie mehr als eine Woche ehrlicher Arbeit** – die Vorgabe der Aufgabe, als zweite, schwächere Grenze geprüft.
3. **Der Rang muss erzwungen sein.** Eine Quest, die „ab Kleinhändler" erklärt, aber schon auf dem Hinterhof freigeschaltet werden kann, ist ein Fehler – sonst wäre ihr Deckel zu großzügig. Das Skript leitet den frühesten Rang aus der Freischaltung und allen Vorgängern ab.
4. **Summe je Rangphase** höchstens 15 % des ehrlichen Phasengewinns (Warnung ab 10 %). Phasengewinn = Eigenkapitalzuwachs der Phase laut K1.

Dazu: wiederholbare Quests haben 0 € Geld und 0 € Sachwert; Preisvorteile haben immer `begrenzt_auf`; Kundenstrom-Belohnungen laufen durch den K1-Kundenstromdeckel und gelten als Sachwert 0, weil der Spieler die Verkäufe selbst erarbeiten muss; Kredit (Sibels Rahmen) ist kein Ertrag.

### 7.2 Die Deckel (aus K1, nachgerechnet)

> **Stand nach V8-Kalibrierung und Stufen-Neuauslegung von K1 (2026-11-28):** Die Deckel und Wochengewinne unten sind neu nachgerechnet, ebenso die Deckel an jeder Quest in Abschnitt 3 und 4. Der Gewinn steigt jetzt mit jeder Stufe, damit wachsen auch die Deckel von Rang zu Rang. Alle Belohnungen von K4 passen unverändert unter ihre Deckel.

| Rang | Wochengewinn | kleine Quest | große Quest | Akt |
|---|---|---|---|---|
| Hinterhof | 1.822 € | 273 € | 638 € | 1.093 € |
| Kleinhändler | 4.593 € | 689 € | 1.600 € | 2.756 € |
| Fachhändler | 6.905 € | 1.036 € | 2.400 € | 4.143 € |
| Vertragspartner | 8.849 € | 1.327 € | 3.097 € | 5.309 € |

Die Werte stimmen mit der Tabelle in K1 §17 überein (Test `test_deckel_wie_k1`).

### 7.3 Das Ergebnis (echter Lauf, 2026-11-28, nach der V8-Kalibrierung von K1)

```
Questbelohnungen (Geld + Sachwert, Maximum je Option) gegen ehrliche Arbeit je Rangphase:
  Rang             Quests EUR  ehrlich EUR  Wochen  Anteil
  hinterhof             2.250       37.000    20.3    6.1%
  kleinhaendler           600       75.000    16.3    0.8%
  fachhaendler              0      150.000    21.7    0.0%
  vertragspartner           0      360.000    40.7    0.0%
  Summe                 2.850      622.000            0.5%
Groesste Einzelbelohnungen im Verhaeltnis zu einer Woche ehrlicher Arbeit:
  akt_5                          850 EUR = 47% einer Woche (1822 EUR, hinterhof), Deckel 1093 EUR
  nq_geteilte_auktion            320 EUR = 18% einer Woche (1822 EUR, hinterhof), Deckel 638 EUR
  nq_tacho_serie                 300 EUR = 16% einer Woche (1822 EUR, hinterhof), Deckel 638 EUR
  akt_4                          250 EUR = 14% einer Woche (1822 EUR, hinterhof), Deckel 1093 EUR
  nq_paula_flotte                600 EUR = 13% einer Woche (4593 EUR, kleinhaendler), Deckel 1600 EUR
------------------------------------------------------------------------
```

**Lesart:** Alle 42 Knoten zusammen bringen höchstens 2.850 € – weniger als zwei Wochen ehrlicher Arbeit auf dem Hinterhof und 0,5 % des ehrlichen Gewinns bis zum Ende des Vertragspartner-Rangs. Die größte Einzelbelohnung (Schild und Kassensystem in Akt 5) ist 47 % einer Woche. **Nur eine Nebenquest zahlt Geld auf Rang 2** (Paulas Terminprämie 600 €), auf den Rängen 3 und 4 zahlt keine – dort bringen Quests Standorte, Kundenkarteien und Entscheidungen. Das ist gewollt: Quests erzeugen Anlässe für Handel, nicht Ersatz für Handel.

**Gegenprobe mit dem Grafik-Grundgerüst** (`godot/skripte/kalkulation.gd`: 12.600 € Fixkosten im Monat, 671 € Deckungsbeitrag je Fahrzeug, 18,8 nötige Verkäufe): Bei 25 Verkäufen im Monat bleiben (25 − 18,8) × 671 € ≈ 4.160 € im Monat, rund 1.040 € je Woche. Auch an diesem Maßstab liegt jede Quest unter einer Woche (größte 850 € = 82 %). Das Grundgerüst rechnet allerdings einen anderen Betrieb als K1-Hinterhof (höhere Fixkosten); verbindlich ist K1.

**Was die Quest-Minute wert ist:** Ehrlicher Handel bringt auf dem Hinterhof 1.822 € / 70 Minuten ≈ 26 € je Spielminute. Das Skript warnt, wenn eine Quest mehr als das 1,5-Fache je Questminute bringt; keine tut es.

---

## 8. (f) Wiederspielbarkeit

Was beim zweiten Durchgang anders ist:

1. **Die Wegwahl.** Zwei Enden mit unterschiedlicher Kundenmischung, anderem Schild, anderer Rolle von Vera und Norbert; im zweiten Durchgang wählt man den anderen Weg mit dem Wissen um seine Rechnung.
2. **Die Teichmann-Lösung** öffnet oder schließt eine ganze Folgequest und verändert Gretas und Elfis Verhalten bis zum Ende.
3. **Verzweigte Reihen.** Die Coupé-Reihe endet nach Teil 2 („so verkaufen") oder läuft vier Teile; Hannes Kette endet nach Teil 2, wenn man schönrechnet.
4. **Verlierbare Figuren.** Ilka, Teichmann, Norbert und Tarek können wegfallen – der Spielstand ohne Ilka ist ein anderes, teureres Spiel.
5. **Kalender und Handelsstand.** Viele Quests hängen am Jahreskalender (Herbstmarkt bis Scheunenfundtag) und an Handelsständen; wer anders spielt, bekommt sie in anderer Reihenfolge.
6. **Seed (Vorschlag, konfigurierbar):** Welcher der vier geerbten Wagen den verschwiegenen Schaden trägt, welches Cabrio im Hochzeitsauftrag die Falle ist und welcher Rentner heute den Teichmann-Kombi fährt, kann aus dem Seed gezogen werden – Datenfeld, kein Code. Zufall nur in der **Lage**, nie in der Belohnung (Weltbibel §11 Punkt 7).
7. **Härtegrad (F10, M3):** „Kredit mit Frist" als abschaltbare Option – die R4-§6.7-Frage 1 bleibt beim Standard Zinsdruck.

**Was gleich bleibt:** die Figuren, ihre Gründe, das Geheimnis. Kein New Game+ mit übertragenem Geld (würde K1 aushebeln); übertragen werden nur Chronik und Album als Erinnerung.

---

## 9. (g) Textmenge und Aufwand – ehrlich geschätzt

### 9.1 Was schon steht

`quests.json` enthält heute rund **5.300 deutsche Wörter** (Hauptquest 1.480, Nebenquests 3.050, Figuren 760, gezählt am 2026-11-28) und dieselbe Menge Englisch. Das sind **Bauplantexte**: Anlass, Schritte, Optionen und Folgen. Die Szenen der Akte sind als ein Satz zusammengefasst, nicht als Dialog ausgeschrieben.

**Nachtrag 2026-11-28 – Drehbuch:** Die Hauptgeschichte ist in `docs/kapitel/K4a-Drehbuch-Hauptgeschichte.md` jetzt vollständig als Dialog ausgeschrieben, mit rund 8.700 Wörtern Deutsch, Stand *Vorschlag (Claude)*. Enthalten sind:
- der Prolog als Einleitung;
- alle 25 Szenen mit denselben IDs, dazu Zusatzszenen;
- alle 6 Entscheidungen mit Reaktionen;
- Walters zwei Briefe;
- beide Enden;
- alle Epilogbausteine im Wortlaut.

Damit sind die ersten zwei Zeilen der Tabelle in 9.2 erledigt.

**Nachtrag 2 (2026-11-28):**
- **Nebenquests:** Sie stehen in `docs/kapitel/K4b-Drehbuch-Nebenquests.md`, alle 36 mit allen Entscheidungen, rund 6.400 Wörter.
- **Englisch:** Beide Drehbücher gibt es auf Englisch (`docs/kapitel/en/`), Zeile für Zeile gleich aufgebaut.
- **Daten:** `tools/baue_drehbuch.py` erzeugt daraus `daten/drehbuch.json` (40 + 36 Szenen, DE und EN) und lehnt ab, wenn eine Sprache eine Zeile mehr oder weniger hat. Entwicklernotizen trennt es vom Spielertext; Tests stehen in `tools/test_baue_drehbuch.py`.
- **Im Spiel:** `DrehbuchLeser` (Logik, Godot-Tests `test_drehbuch.gd`) und `DrehbuchFenster` zeigen den Prolog beim ersten Start; die Taste G öffnet die ganze Geschichte, L wechselt die Sprache.
- **Offen:** Varianten mit freiem Text als Bedingung („wenn der Spieler gewinnt …") brauchen noch eine Kanon-Bedingung.

**Nachtrag 3 (2026-11-29) – Geschichte im Spiel:**
- **Auslöser:** Jede Drehbuchszene hat einen Auslöser in `hauptquest.drehbuch_ausloeser`; die geerbten Fahrzeuge tragen Kernwerte (`geerbte_fahrzeuge[].fahrzeug`, Referenzjahr 2026, Buchwert = Marktwert × 0,75).
- **Entscheidungen:** Im Drehbuch tragen die Antworten ihre Option als `` `entscheidung=wahl` ``; ein Test prüft, dass jede der 110 Optionen aus `quests.json` genau einmal vorkommt.
- **Im Kern:** Der Spielkern zeigt Szenen, nimmt Entscheidungen entgegen und schaltet die Kapitel weiter. Kapitel 1 bis 3 sind damit spielbar.
- **Grenze:** Kapitel 4 braucht die Auktion, Kapitel 5 Audit und Zertifikat (M2).

**Nachtrag 4 (2026-11-29) – Verkaufsgespräch und Auktion im Spiel (Vorschlag Claude):**
- Das Verkaufsgespräch (K2) und die Händlerauktion Lindhafen (K9) sind Spielhandlungen im Kern; Kapitel 4 schließt damit regulär ab.
- Wenn der Spieler die Szene `s4_altes_angebot` gelesen hat, schreibt der Kern `rivalenangebot_erhalten` (Vera Halm, Gespräch ohne Betrag).
- Der Auslöser von `s6_chronik` ist jetzt „`s6_rahmen` gespielt“ statt eines zweiten Quartals, damit der Epilog nicht an einer Wartezeit hängt (keine harten Fristen).
- Ein Bot spielt die Geschichte mit Gesprächen und Auktionen in etwa 100 Spieltagen bis zum Epilog (Python und Godot gleich).
- **Grenze:** Franchise-Audit und Zertifikat sind noch keine eigenen Handlungen; Kapitel 5 endet über die Wegwahl.

**Nachtrag 5 (2026-11-29) – Prüfung „Geprüftes Haus“ (Vorschlag Claude):**
- Die Aufgabe `a5_pruefung` hat jetzt ihre Handlung: Antrag ab Kapitel 5 (2.400 €, 14 Tage), danach `zertifizierung_geprueft` mit Mängelliste und bei Erfolg `zertifikat_erworben`.
- Geprüft wird Qualität, kein Zähler: keine Täuschung im Verkauf, keine offene Reklamation, Papiere jedes Wagens gelesen, der länger als eine Woche steht, mittlere Standzeit ≤ 84 Markttage. Nach einem Fehlschlag kann man erneut antragen (neue Gebühr).
- Die Prüfung ist nicht Bedingung der Wegwahl („oder es lassen“); das Franchise-Audit `a5_kennzahl` bleibt die Kennzahl Standzeit ≤ 70.
- **Noch offen:** Ausbau-Voraussetzung (Schauraum, Historienarchiv) mit `ap_ausbau_hof`; die Sachleistung „Innung erlässt die Prüfgebühr“ ist noch nicht gebucht.

### 9.2 Was noch geschrieben werden muss (Schätzung Claude)

| Teil | Umfang | Wörter DE |
|---|---|---|
| 6 Akte: Szenen als Dialog (je 4–5 Szenen, je 150–250 Wörter) | 27 Szenen | 4.500–6.500 |
| 2 Enden + 6 Epilogbausteine × 2–3 Varianten | 16 Textstücke | 1.200–1.800 |
| 36 Nebenquests: Gesprächstexte über den Bauplan hinaus (je 100–200) | 36 | 3.600–7.200 |
| Figurenzurufe: 18 Figuren × 5 Achsstände × 1–2 Zeilen | ~150 Zeilen | 1.200–1.800 |
| **Summe neu** | | **10.500–17.300** |
| **mit Bauplan** | | **≈ 16.000–22.500** |

Das liegt am oberen Rand der R4-Schätzung für das MVP (Hauptquest 4.000–7.000 + Nebenquests 2.000–4.000) und **darüber** bei den Nebenquests: 36 Quests sind mehr als die R4-MVP-Stufe (4 Arten, eine Personenkette). Ehrlicher Vorschlag zur Staffelung:

- **M2 (spielbarer Kern):** Akte 1–3 und 12 Nebenquests (Hanne-Kette, Hochzeitsauto, Jonas' Kratzer und Prüfung, Walters Wagen, Fake-Inserate, Preiskampf, Serie, Kurzzeitkennzeichen, Coupé Teil 1 und 2) – rund 7.000 Wörter.
- **M3 (Tiefe):** Akte 4–6, die übrigen 24 Nebenquests, Epilogbausteine.

### 9.3 Sprecher, Übersetzung, Werkzeug

- **Sprecher: nein** (R4 §4.3). Text bleibt Quelle der Wahrheit; höchstens Stimmlaute. Vollvertonung von 20.000 Wörtern kostete grob 5.000–10.000 $ je Sprache und würde jede Balanceänderung am Text einfrieren.
- **Übersetzung:** Englisch vollständig (Kanon `lokalisierung`). Bei 0,07–0,14 $/Wort (R4 §4.2, vor Auftrag selbst prüfen) kosten 16.000–22.500 Wörter **1.100–3.200 $** nur für die Übersetzung. Die Bauplantexte liegen schon zweisprachig vor.
- **Aufwand für eine Person:** Bei rund 800–1.000 fertigen, überarbeiteten Wörtern je Arbeitstag sind das **12–20 Schreibtage** plus etwa gleich viel für Einbau, Testspiel und Korrektur. Leistbar – wenn die Staffelung oben eingehalten wird.

---

## 10. Anbindung an die anderen Kapitel

| Kapitel | Was K4 von dort nimmt | Was K4 dorthin gibt |
|---|---|---|
| K1 Preise | Wochengewinn, Deckel, Phasengewinn je Rang | Questanteile 6,1 % / 0,8 % – innerhalb von `belohnungsdeckel` |
| K2 Verhandlung | Das Gespräch: Einwände, Belege, Zugeständnisse (V9) – Hannes „zweihundert runter" ist ein K2-Einwand | Anlässe mit Figur und Vorgeschichte |
| K3 Erfolge | Geschichtserfolge `kapitel_eins`, `kapitel_drei`, `erste_akte`, `vera_halm`, `nein_gesagt`, `weggabelung`, `epilog` | Kapitelnummern 1–6 und Weg-IDs `franchise`/`unabhaengig`; K4 belohnt dieselben Momente nicht ein zweites Mal mit Geld |
| K5 Privatleben | Stufen, Szenen, Abkühlen für sechs Figuren | Geschäftliche Wirkungen und Questhaken (`privatleben_siehe`) |
| K9 Einkauf | Prüfschritte, Gutachten 299 € (Sachwert der Ilka-Rabatte) | Historienfälle und Betrugsmuster als Questanlass |
| K10 Werkstatt | Notlösung, Teilequalität, Arbeitshistorie von Jonas | Rettungs- und Restaurierungsaufträge |
| 03 Bedienkonzept | Auftragsbuch, „läuft nicht ab" | Questtexte für `quest.*`-Schlüssel |
| W1 Weltbibel | Figuren, Orte, Kalender, Rivale | Die sechs Akte füllen die dort verteilten Auftritte |

**Widersprüche, die ich gefunden und so aufgelöst habe:** (1) K3 beschreibt Kapitel 1 mit „den ersten Monat überstehen" – bei 10 Minuten je Spieltag wären das 280 Minuten, K3 nennt aber „Stunde 1 bis 3". K4 schließt Akt 1 nach der **ersten Woche**; K3 sollte den Beschreibungstext anpassen. (2) Die Weltbibel nennt Kasse 9.500 € und Kredit 38.000 €, K1 rechnet mit 18.000 € Eigenkapital auf dem Hinterhof – verbindlich ist K1, die Erzählung nennt keine Kassenzahl. (3) Weltbibel: Tarek bringt „den günstigsten Fernkauf" – kollidiert mit der Leitplanke für Privatleben; K4 macht daraus Erreichbarkeit zum normalen Tarif.

---

## 11. Kanon-Ergänzungen dieses Kapitels

`daten/kanon_vorschlaege/k4_kampagne_quests.json` (nur die Schlüssel `ereignisse` und `statistiken`):

| ID | Art | Warum |
|---|---|---|
| `quest_entscheidung_getroffen` | Ereignis | Freischaltungen, die von einer früheren Wahl abhängen; Nachweis, dass jede Wahl eine Folge hat |
| `figurenachse_geaendert` | Ereignis | Beziehung aus der Historie prüfbar (04 Regel 5) |
| `fahrzeug_vor_verwertung_bewahrt` | Ereignis | trägt die Questart Rettung |
| `krisenhilfe_erhalten` | Ereignis | macht die einmalige Hilfe zählbar und damit begrenzbar |
| `quest_entscheidungen`, `fahrzeuge_vor_verwertung_bewahrt`, `krisenhilfen_erhalten` | Statistik | Chronik, Epilog, Deckelprüfung |

Alles andere stand schon im Kanon und wird nur benutzt (`auftrag_*`, `kapitel_*`, `wegwahl_getroffen`, `altlast_*`, `beziehungsstufe_erreicht` …). `tools/kanon_check.py` meldet mit dieser Datei **keine Fehler**.

---

## 12. Prüfung: was wirklich gelaufen ist

```
cd /home/user/MMO/Autohaus
python3 tools/validate_quests.py           # prüft daten/quests.json, Bericht mit Geldrechnung
python3 tools/test_validate_quests.py      # 44 Tests für den Prüfer
python3 tools/validate_daten.py            # Gesamtprüfung aller Datendateien
python3 tools/kanon_check.py               # Kanon mit allen Vorschlagsdateien
```

**Letzter Lauf am 2026-11-28:** `validate_quests.py --streng` → **0 Fehler, 0 Warnungen**; `test_validate_quests.py` → **44 Tests grün**; `validate_daten.py` → 0 Fehler, keine Befunde zu `quests.json` oder `k4_kampagne_quests.json` (die 52 Warnungen betreffen andere Dateien); `kanon_check.py` → keine Fehler. **Nicht grün, nicht von K4:** `tools/test_kanon.py` meldet einen Fehler in `test_schnittstellen_ohne_zahlen` – die Schnittstelle `reparaturplan` aus der K10-Vorschlagsdatei enthält die Ziffern „10" (K10). Nicht von mir geändert.

**Was `validate_quests.py` prüft:** UTF-8 und LF; ID-Muster ohne Umlaute, keine Doppelungen; jede Bedingung über `kanon_lib.pruefe_trigger`; Auftraggeber, Szenenfiguren und Orte in `welt.json` **und** im Kanon; Modelle in `fahrzeuge.json`; Akte als Kette; **keine Zyklen** (Tiefensuche über alle Freischaltungsverweise); **jede Quest erreichbar** (Fixpunkt über die disjunktive Normalform der Bedingungen, widersprüchliche Wahlen ausgeschlossen); verlangte Wahlen existieren; Anteil ohne Geschichte ≥ 60 %; jede Akt-Funktion mit Weg ohne Geschichte; de und en vollständig in jeder Tiefe; Händlerarbeit je Quest; alle zehn Arten, mindestens 30 Nebenquests, mindestens 8 dauerhafte Entscheidungen; **Geld** wie in Abschnitt 7; Figurenbeziehungen vollständig, ohne Preiswirkung privater Figuren, Preiswirkungen begrenzt, Krisenhilfe einmalig, kein Verlust durch Untätigkeit.

**Was das Skript nicht prüft:** ob ein Anlass glaubwürdig ist, ob eine Folge im Spiel wirklich implementiert ist (das ist Arbeit für M2/M3), und ob die Wegwahl wirtschaftlich ausgeglichen ist (offen, unten).

---

## 13. Offene Punkte

1. **Wegwahl ausrechnen.** Franchisegebühr, Postenrabatt, Finanzierung im Haus und Standzeitvorgabe müssen als Regelsatz in `preissim.py` (K1) gerechnet werden; Ziel ±5 % Wochengewinn zwischen beiden Wegen. Bis dahin sind die Wirkungen nur Text.
2. **F11 bleibt beim Inhaber.** Sechs Akte sind der Standard; bei acht Kapiteln verschieben sich nur Nummern in den Filtern (K3 §16 Punkt 11 sagt dasselbe).
3. **Hofverkauf an Nordkranz:** Der Brief in Akt 1 ist nur ablehnbar. Ob „verkaufen" ein würdiges Abschiedsende sein soll (Spielstand bleibt, Epilog „Verkauft"), ist eine Inhaberfrage; Vorschlag: nicht im MVP.
4. **K3-Beschreibung von Kapitel 1** („ersten Monat") an die erste Woche anpassen – Sache von K3.
5. **Weltbibel Tarek** („günstigster Fernkauf") an die Leitplanke anpassen – Sache von W1.
6. **Seed-Varianten** (Abschnitt 8 Punkt 6) sind vorgeschlagen, aber noch nicht als Datenfelder angelegt.
7. **Belastende Inhalte** (Geldnot, Brunos Husten, Tareks Schulden, Betrugsfolgen) brauchen Inhaltshinweis und Abwahl über den Privatleben-Schalter; wer die Kapitel vor Veröffentlichung liest, ist offen (R4 §6.7 Frage 6).
8. **Fremder Testfehler** `test_kanon.py::test_schnittstellen_ohne_zahlen` (K10-Schnittstelle `reparaturplan`).
