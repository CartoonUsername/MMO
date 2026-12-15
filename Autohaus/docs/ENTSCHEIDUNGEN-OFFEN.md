# Offene Entscheidungen – Vorlage für den Projektinhaber

**Stand:** 2026-11-27. **Zweck:** Alles, was nur du entscheiden kannst, auf einem Stapel – mit Folgen, Vorschlag und Frist. Sortiert danach, was den Bau blockiert.

**So liest du das.** Jede Frage hat fünf Teile: worum es geht, die Wahl mit Folgen, mein Vorschlag mit Beleg, was ohne deine Antwort gebaut wird, und die späteste Frist. **Du musst nichts beantworten** – wo du schweigst, gilt der Standard, und der ist überall per Einstellung umschaltbar gebaut, außer wo „einmalig" steht. Antworten genügen als Stichpunkt mit Fragenummer.

**Herkunft.** Jede Begründung nennt ihre Quelle: R1 bis R10 in `docs/recherche/` mit Abschnittsnummer, oder die eigenen Steam-Daten (`benchmark/ergebnisse.json`, 42 Spiele, 2.563 Erfolge, Abruf 2026-11-27). Wo Quellen sich widersprechen, stehen beide Seiten. Nichts hier ist erfunden, nichts ist Rechtsrat.

**Schon entschieden:** `INHABER-VORGABEN.md` (V1 bis V8) – das wird hier nicht erneut gefragt.

**Meilensteine** (`KONZEPT.md` §15): **M1** Regelkern ohne Grafik · **M2** spielbarer Kern in Godot · **M3** Tiefe (Historie, Betrug, Mitarbeiter, Ausbau) · **M4** Vertical Slice, Steam-Seite, Wunschlisten-Test · **M5** Demo oder Early Access · **M6** Release.

## Teil A – blockiert M1, jetzt entscheiden

### F1 · Deine zehn „nervt"-Marker erklären
**Worum es geht.** Du hast in 17:46 Minuten Aufnahme 28 Marker gesetzt, davon 10× „nervt", 7 davon nach Minute 12 (`KONZEPT.md` §2). Niemand außer dir weiß, was dich an diesen Stellen gestört hat.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Du erklärst die 10 Marker einzeln | wir bauen gegen echte Ursachen | 30–60 Minuten deiner Zeit | keins |
| Du erklärst nichts | wir bauen gegen fünf Hypothesen | höher, weil wir alle fünf absichern | wir beheben das falsche Problem |

**Vorschlag: erklären, Stichpunkte genügen.** R5 §7.3 stellt fünf Ursachen zur Wahl (Wiederholung ohne neue Entscheidung, Informationsflut, Verzögerungen durch Fahren und Laden, Technik, fehlendes Ziel) und nennt deine Erklärung ausdrücklich **blockierend** (R5 §9.6 Punkt 1, E1). Die Messdaten belegen dasselbe Zeitfenster – Haltequote vom ersten zum zehnten Auto 73–75 % gegen 96 % bei *Supermarket Simulator* (R6 §7 Befund 5) – aber keine Ursache.
**Ohne Antwort:** Wir behandeln Wiederholung und Verzögerung als wahrscheinlichste Ursachen (so die Einschätzung in R5 §7.3) und sichern die übrigen über die Qualitätsziele ab. **Spätestens:** vor M1. **Blockiert:** Prüfliste der ersten Spielstunde (R10 §R), Onboarding.

### F2 · Perspektive: Verwaltungsansicht, Hof zu Fuß oder offene Welt mit Fahren
> **Entschieden am 2026-11-29 (V10):** C – die ganze Region Grauthal als befahrbare Welt, zusätzlich zur Verwaltungsansicht des Handels. Umsetzung siehe 06 (Nachtrag „Region Grauthal“).

**Worum es geht.** Siehst du den Hof von oben wie ein Modell, läufst du selbst darauf herum, oder fährst du wie in den Vorbildern durch eine Stadt? Diese Wahl bestimmt über die Hälfte des Arbeitsaufwands und die Mindestanforderungen.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| **A Verwaltungsansicht** – Hof von oben, Kundengespräche als Szenen | ruhig, dicht an Entscheidungen, wenig Leerlauf | niedrig | wirkt auf Steam-Bildern weniger „nach Auto" |
| **B Hof zu Fuß** – A plus Ich-Perspektive auf dem eigenen Gelände | greifbarer, man besitzt den Hof | mittel | Wegzeiten ohne Entscheidung |
| **C Offene Welt mit Fahren** – wie die Vorbilder | vertraut für Genre-Fans | hoch: Welt, Fahrphysik, Streaming | genau der Bauteil, an dem die Vorbilder scheitern |

**Vorschlag: A, B als späterer Ausbau, C nur als Probefahrt-Strecke.** Drei Belege: (1) Stabilität und Leistung sind das Dauerproblem des Genres – 36 % aller Mitteilungen zu *Car For Sale Simulator* betreffen Abstürze, 20 % die Leistung (R6 §7 Befund 1), und der Mehrspieler-Nachfolger verlangt RTX 20xx statt i5-2500 (R6 §5). (2) R5 §7.3 nennt „Verzögerungen: Fahren, Laden, Warten, Menüwechsel" als eine der zwei wahrscheinlichsten Ursachen für das Kippen nach Minute 12 und empfiehlt die Verwaltungsansicht als Gegenmittel. (3) Die Tiefe liegt im Handel: Verhandeln hält 94 % der Spieler von Schritt 1 auf 10, Waschen 26 %, Tanken 21 % (R10 §D). **Gegenseite, ehrlich:** R10 §D.1 widerspricht teilweise – in *Gas Station Simulator* hat Fegen die beste Haltequote. Auflösung dort: nicht Handarbeit entscheidet, sondern ob eine Rückkopplung daran hängt. Freies Fahren könnte also tragen, *wenn* es auf Preise, Kunden und Ruf wirkt – das wäre aber ein zweites Spiel im Spiel.
**Ohne Antwort:** Wir bauen A und halten die Kamera so, dass B später ohne Umbau dazukommt. **Spätestens:** Ende M1. **Blockiert:** M2 vollständig – Szenenaufbau, Fahrzeugmodelle, Leistungsbudget.

### F3 · Wie wichtig ist freies Fahren?
> **Entschieden am 2026-11-29 (V10):** freies Fahren in der ganzen Region, mit Fahrphysik; Mängel sind beim Fahren spürbar. Das Risiko aus R6 (Leistung, Leerlauf) bleibt bestehen und wird über Leistungsmessung und kurze Wege beobachtet.

**Worum es geht.** Unabhängig von F2: Willst du selbst fahren können, und wie viel davon? Das reicht von „gar nicht" über eine Probefahrt-Strecke bis zur Stadt mit Verkehr.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Kein Fahren, Probefahrt als kurze Szene mit Befund | schnell, informativ | sehr niedrig | Genre-Erwartung nicht erfüllt |
| **Probefahrt-Strecke** – geschlossene Runde, Mängel hörbar und spürbar | das Auto wird fühlbar, Prüfung wird Spiel | mittel | Fahrphysik muss gut genug sein |
| Offene Stadt mit freiem Fahren | maximale Freiheit | hoch | Leistung, Leere, Wegzeit |

**Vorschlag: Probefahrt-Strecke als Prüfwerkzeug, nicht als Selbstzweck.** Die Fahr-Nebensysteme des Vorbilds werden kaum genutzt: erstes Dragrace 39,5 %, zehn Dragraces 13,5 %, zweite Driftstufe 46,3 % (R7 §7.1); 13 der 16 seltensten Erfolge sind Grind-Stufen an Nebensystemen (R7 §7.4). Eine Probefahrt, auf der man ein Ruckeln im Getriebe hört, zahlt dagegen direkt auf „Mängel sind lernbar erkennbar" ein – R2 §20.4 verlangt je Betrugsart mindestens zwei vorab erkennbare Hinweise und eine Prüfstufe, die sie zuverlässig aufdeckt.
**Ohne Antwort:** Probefahrt-Strecke, Fahren überspringbar, Befund auch ohne eigenes Fahren abrufbar. **Spätestens:** Ende M1, gemeinsam mit F2. **Blockiert:** Inspektionsstufen im Regelkern (Sicht, Technik, Vollcheck, Gutachten – R2 §20.2).

### F4 · Zeitskala eines Spieltags
**Worum es geht.** Wie lange dauert ein Spieltag in echten Minuten, und läuft die Uhr von allein? Im Vorbild vergeht etwa eine Spielminute je Echtsekunde, ein 24-Stunden-Tag ist in 24 echten Minuten vorbei (R6 §9).

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Echtzeituhr wie im Vorbild | Hektik, Druck | niedrig | genau die Kritik, die du notiert hast |
| **Phasen Morgen/Tag/Abend, Wechsel nur auf Bestätigung, 8–12 min je Tag** | planbar, Pausen erlaubt | niedrig | wirkt für manche zu gemütlich |
| Nur rundenweise, keine Uhr | maximal ruhig | niedrig | verliert das „noch ein Tag"-Gefühl |

**Vorschlag: Phasen mit 8–12 Minuten je Tag, einstellbar, jederzeit pausierbar.** Bei 8–12 Minuten passen vier bis sieben Tage in eine Sitzung von 60–90 Minuten, und jeder Tag erreicht eine mittlere Fertigstellung (R10 §K.1); R5 §9.5 nennt denselben Zielwert mit weiterer Spanne (8–15 min) – ich nehme die engere und messe sie am Prototyp. Davon getrennt läuft die **Marktzeit** schneller: Zeitraffer-Faktor 7, damit 56 Markttage Standzeit acht Spieltage sind, bei voller Kostenrechnung in Marktzeit (R1 §5.6). Beides steht sichtbar nebeneinander, keine versteckte Umrechnung.
**Ohne Antwort:** 10 Minuten je Tag, Schieberegler 5–20, Zeitraffer 7 (einstellbar 3–10). **Spätestens:** M1. **Blockiert:** Standkosten, Standzeit, Werkstattdauern – also die halbe Wirtschaft.

### F5 · Realismusgrad der Wirtschaft
**Worum es geht.** V8 hat Spanne je Fahrzeug (rund 10 %) und Steuerpflicht schon festgelegt. Offen ist, wie tief der Rest geht: Wie viele echte Kennzahlen willst du sehen, und wie viel wird zu einer Zeile verdichtet?

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Schlank – 5 Zeilen Monatsabschluss, Rest unsichtbar | zugänglich | niedrig | „willkürliche Preise", die Kritik am Vorbild |
| **Mittel – echte Kostenstruktur, eigene 5er-Zustandsskala, erklärte Preisbewegung** | man lernt ein Gewerbe | mittel | Einstieg braucht Tooltips |
| Voll – Buchführung, Lagerumschlag, Deckungsbeitragsrechnung | Simulationstiefe für Kenner | hoch | vertreibt die Mehrheit |

**Vorschlag: Mittel – reale Kostenstrukturen, vereinfachte Oberfläche.** 21 % der Patchnotizen des Vorbilds und 35 % bei *Car Dealership Simulator 2* betreffen Preise und Balance, und eine Zusammenfassung nennt die Preise „random or unreasonable" (R6 §7 Befund 12) – nachvollziehbare Preisbildung ist also ein echter Wettbewerbsvorteil. Darum Marktindex aus Seed plus **sichtbaren Ursachen** (Spritpreis, Zinsen, Messe, Rückruf), keine Echtzeitdaten (R1 §5.7). Vereinfacht werden Farbe und Vorbesitzerzahl (kein Wertbeleg, R1 §5.7), Ausstattung auf 5–8 Gruppen, eigene 5er-Skala statt DAT/Schwacke-Nachbau (R1 §5.2). **Widersprüche, die du kennen sollst:** Durchschnittspreis 18.310 € (Transaktion) gegen ca. 27.000 € (Angebot) – beide korrekt, verschiedene Messpunkte, das Spiel zeigt beide (R2 W2, R1 §5.4); Standzeit 55/56 Tage (Inserat) gegen 72–100 Tage (Bestand) (R2 W4); Rohertrag 10–20 % (R1 §3.1) gegen 5–15 % und „unter 7 %" (R2 §20.2) – V8 setzt rund 10 % und löst das auf, die reale Umsatzrendite von 1,0–1,4 % bleibt als zweite, getrennte Zahl sichtbar (R1 §3.1).
**Ohne Antwort:** Mittel, alle Parameter in JSON, Zahlen als Platzhalter mit Quellenangabe je Zeile. **Spätestens:** M1. **Blockiert:** Preisformel und damit jeden Balancetest.

### F6 · Betrug und Grauzone als Spielstil
**Worum es geht.** Darf der Spieler selbst tricksen – Mängel verschweigen, Kilometerstände schönen – und wie teuer wird das? Im Vorbild ist das die Normalstrategie, nicht der Nebenweg.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Kein Betrug möglich | sauber, eindeutig | niedrig | nimmt eine ganze Spielart weg |
| **Betrug möglich, spürbares Risiko, Entdeckung lernbar** | echte Versuchung mit Preis | mittel | Balance muss stimmen |
| Betrug möglich, geringes Risiko wie im Vorbild | kurzfristig lukrativ | niedrig | wird zur Standardstrategie |

**Vorschlag: möglich, aber mit spürbarem Risiko – und nie leichter als der ehrliche Weg.** Der harte Befund: `fraud` ist mit **88,4 %** der häufigste Erfolg des Vorbilds, häufiger als „erstes Auto gekauft" (87,9 %) und „erstes Auto verkauft" (82,4 %); erwischt werden (`busted`) nur **10,5 %**, etwa jeder achte der Betrüger (R3 §4.3, R6 §4.4, R7 §7.1, R8 §J). Wenn Betrug der leichteste Weg ist, wird er der Standardweg (R8 §J.3 Punkt 4). Daraus zwei Regeln: kein Betrugs-Erfolg früher oder leichter als seine ehrliche Entsprechung (R3 §7 Nr. 11), und jede Betrugsart braucht zwei vorab erkennbare Hinweise plus eine zuverlässige Prüfstufe, nie nur Zufall (R2 §20.4). **Unsichere Zahl, ehrlich benannt:** die Tachomanipulationsquote – R1 §5.8 schlägt 4 % bei Privatangeboten und 1 % bei Auktionen vor, R2 §20.4 setzt 12 %, die Quellenlage reicht von 2 bis 30 %. Bleibt offener Parameter.
**Ohne Antwort:** Betrug möglich, Entdeckung so kalibriert, dass dauerhafter Betrug unterm Strich schlechter abschneidet als Ehrlichkeit; Schalter „Grauzone aus". **Spätestens:** M1 für die Parameter, M3 für den Ausbau. **Blockiert:** Reputations- und Reklamationssystem.

### F7 · Echte Rechtsthemen als Spielvereinfachung
**Worum es geht.** Gewährleistung, Beweislast und Differenzbesteuerung sind echte Pflichten eines Händlers. Im Spiel können sie Entscheidungen erzeugen – oder nur Bürokratie sein.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Weglassen | nichts im Weg | niedrig | verschenkt Authentizität und eine echte Abwägung |
| **Wirkung nachbauen, Juristik verdichten** | man spürt die Haftung, ohne Paragrafen zu lesen | mittel | Vereinfachung muss erklärt sein |
| Paragrafen nachbauen | für Fachleute reizvoll | hoch | Bürokratie, und wir sind keine Juristen |

**Vorschlag: Wirkung nachbauen, je Thema eine sichtbare Zeile oder Uhr.** Differenzbesteuerung als **eine** Zeile in der Verkaufsabrechnung: Steuer auf die Marge, 19/119 – und der eigentliche Spielwert ist, dass **Reparaturkosten die Bemessungsgrundlage nicht mindern**, eine 1.500-€-Reparatur kostet also voll (R2 §4). Haftung als Uhr am verkauften Fahrzeug: ein Fenster „Haftung", ein kürzeres „Beweislast" (R2 §20.1, §20.3). HU-Plakette mit Preisabschlag ohne frische Prüfung, Durchfallquote rund 20 % (R2 §20.1). Verzichtet wird auf Buchführung, Zoll und Verjährungsdogmatik. **Widerspruch, der die Vereinfachung rechtfertigt:** Ob die Verkürzung der Gewährleistung auf ein Jahr zulässig ist, beantworten die Quellen unterschiedlich – ein Fachbeitrag hält sie für unzulässig, das LG München I bei Formwahrung für wirksam (R2 W1). Genau darum bauen wir die Wirkung, nicht den Paragrafen. **Kein Rechtsrat;** vor Veröffentlichung ist fachliche Prüfung nötig (R2 §0, R5 §11).
**Ohne Antwort:** Wirkung nachbauen wie oben, jede Vereinfachung als Satz im Hilfetext. **Spätestens:** M1 für die Abrechnung, M3 für Reklamationen. **Blockiert:** Verkaufsabrechnung und Nachverkauf.

### F8 · Mehrspieler zum Start oder später?
**Worum es geht.** Koop im gemeinsamen Autohaus ist ein großer Wunsch im Genre. Die Frage ist nicht ob, sondern wann – und ob der Regelkern von Anfang an serverfähig gebaut wird.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Einzelspieler, Mehrspieler nie | klar, fokussiert | niedrig | verschenkt den stärksten belegten Wachstumshebel |
| **Einzelspieler zuerst, Kern serverfähig, Koop nach M4** | voller Fokus jetzt, Tür offen | +10–15 % im Kern | Nachrüsten bleibt Arbeit |
| Mehrspieler zum Start | Verkaufsargument sofort | hoch | halbfertig in beidem |

**Vorschlag: Einzelspieler zuerst (V1), Regeln aber von Anfang an serverautoritativ und deterministisch.** Der Hebel ist belegt: *Supermarket Together* hat **108.069 Rezensionen bei 94,0 %** – und ist kostenlos (R6 §2.3); „Mehrspieler/Koop" steht auf der Liste der vermissten Funktionen im Autohandel (R6 §8). Gegenseite: Der Mehrspieler-Nachfolger des Vorbilds kommt erst 2027 und verlangt deutlich stärkere Hardware (R6 §5) – Koop ist nicht billig. Der deterministische Regelkern ist in `KONZEPT.md` §11 ohnehin geplant; serverfähig zu bauen kostet jetzt wenig und später viel. Soziale Zwangsmuster (Fortschritt durch Anwerben) bleiben auch im Mehrspieler ausgeschlossen (R5 §9.4 Punkt 11).
**Ohne Antwort:** Einzelspieler zuerst, Entscheidung über Koop nach dem Wunschlisten-Test in M4. **Spätestens:** M1 für die Architektur, endgültig nach M4. **Blockiert:** Aufbau des Regelkerns, Speicherformat.

### F9 · Weitere Fahrzeugarten: Motorräder, Oldtimer, Boote?
**Worum es geht.** Soll das Datenmodell von Anfang an mehr als Autos können? Inhalte lassen sich später nachliefern, das Datenmodell nicht ohne Umbau.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Nur Autos, Schema festgelegt | einfach | niedrig | Erweiterung wird teuer |
| **Schema offen (Gattung als Datenfeld), Inhalt zuerst nur Pkw** | später erweiterbar | klein, wenn jetzt | ungenutzte Felder |
| Mehrere Gattungen schon im MVP | Vielfalt sofort | hoch | nichts wird tief |

**Vorschlag: Schema offen; Oldtimer und Youngtimer als erste Erweiterung, Motorräder danach, Boote offen lassen.** Oldtimer passen inhaltlich am besten, weil sie eine eigene Preislogik mitbringen: Der Deutsche Oldtimer-Index stieg zum 1.1.2025 um 1,85 %, aber ein Suzuki Vitara in Zustand 2 fiel binnen eines Jahres von 7.500 auf 5.900 € (−21,3 %), einzelne Youngtimer in fünf Jahren bis −52 % (R1 §1.4). Die Lehre dort ausdrücklich: Klassiker dürfen keine sichere Geldanlage sein – eine echte Abwägung, kein Glücksspiel. Motorräder: *Motorcycle For Sale Simulator* steht mit 82,5 % am besten in der Autohandels-Gruppe, aber bei 80 Rezensionen und zwei Wochen Laufzeit **nicht belastbar** (R6 §2.1, §5); bemerkenswert ist, dass der Hersteller des Vorbilds dafür ein **eigenes Spiel** gemacht hat, kein DLC (R6 §4.6). Boote: in R1 bis R10 **keine Quelle**, also keine begründete Empfehlung.
**Ohne Antwort:** Gattung als Datenfeld ab M1, Inhalt im MVP nur Pkw, Oldtimer in M3 als Spezialisierung. **Spätestens:** M1. **Blockiert:** Fahrzeugdatenmodell, Speicherformat, modulare 3D-Karosserien.

## Teil B – blockiert M2 und M3

### F10 · Schwierigkeitsgrade und Hilfen
**Worum es geht.** Soll es Schwierigkeitsstufen geben, und wie viel nimmt das Spiel dem Spieler ab – Preisvorschlag, Mängelmarkierung, Warnungen?

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Eine Schwierigkeit, viele Hilfen | zugänglich | niedrig | Kenner sind nach 5 Stunden fertig |
| **Ein Inhalt, mehrere Tiefen; Hilfen einzeln abschaltbar** | jeder findet seine Höhe | mittel | Tooltips und Tests verdoppeln sich |
| Klassisch leicht/mittel/schwer über Zahlenschrauben | vertraut | niedrig | Zahlenaufblähung statt Gestaltung |

**Vorschlag: ein Inhalt mit mehreren Tiefen, Hilfen einzeln abschaltbar, Härtegrade als Regeln.** Dasselbe Fahrzeug darf oberflächlich (Sichtprüfung, Bauchgefühl) oder tief (Historienvergleich, Gutachten, Preisrechnung) behandelt werden – der Anfänger kommt durch, der Kenner findet mehr, und für ein Ein-Personen-Projekt ist das die billigste Form von Breite (R5 §2.1). Härtegrade als *Regeln* statt Zahlenschrauben stehen in der Prioritätsliste auf Rang 23 für M3 (R9 §5, M46). Dazu R8 §H: jeder Rückschlag braucht eine Ursache, die der Spieler vorher hätte sehen können, und Rückschläge dürfen Fortschritt verlangsamen, nie löschen. **Gegenseite, ehrlich:** „Schwierigkeit einstellbar" führt in der ganzen Erhebung nur *Metawork – Antique Shop Simulator* – und das steht bei 25,0 % (n=12); Komfortmerkmale allein retten nichts (R6 §6.1 Befund 4, §8). Der belegte Zusammenhang ist **schwach**; ich empfehle es trotzdem, weil es kaum kostet.
**Ohne Antwort:** Standard mit Hilfen an, jede Hilfe einzeln abschaltbar, Härtegrade als Regelsätze in M3. **Spätestens:** M2 für die Hilfen, M3 für die Härtegrade. **Blockiert:** Oberflächenentwürfe, Onboarding.

### F11 · Länge der Hauptquest
**Worum es geht.** Wie lang soll die erzählte Hauptgeschichte sein? Jedes Kapitel kostet Schreib-, Test- und Übersetzungsarbeit, und je länger sie wird, desto weniger Spieler sehen das Ende.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Kein Rahmen, reine Sandbox | völlige Freiheit | sehr niedrig | „durchschnittlich außer der Spielschleife" (R4 §6.2) |
| **6 Kapitel, 8–12 h, eine große Wegwahl, 2 Enden** | Rahmen trägt, Ende erreichbar | 12.000–21.000 Wörter | manche wollen mehr Geschichte |
| 10 Kapitel, 20–25 h, 4 Enden | viel Inhalt | 29.000–49.000 Wörter | Arbeit für wenige, Qualität je Kapitel sinkt |

**Vorschlag: 6 Kapitel im MVP, 8–12 Stunden, danach Quartalsziele statt Leerlauf.** Rechnung: bei 75–85 % Haltequote je Abschnitt sind nach acht Abschnitten noch 10–27 % der Käufer dabei, zehn Abschnitte verschenken Arbeit, und nichts Wichtiges darf hinter Abschnitt 5 liegen (R10 §F, §S.1 Punkt 4). Die gemessene Spanne für Kampagnenabschlüsse im Genre reicht von 4,1 % (*Car Mechanic Simulator 2021*, alle Handaufträge) bis 29,9 % (*Gas Station Simulator*, Aufbaukette) – zwei verschiedene Maßstäbe, Planungsannahme 15–25 % (R9 §1.3, §4.2 W4). Nach Kapitel 6 darf das Spiel nicht rahmenlos weiterlaufen: Quartalsziele mit je einer neuen Regel, ohne Neuanfang von null (R4 §6.2, §6.3). Textmengen aus R4 §4.1, Lokalisierung grob 1.400–2.800 $ je Zielsprache bei 20.000 Wörtern (R4 §4.2). **Widerspruch:** Die Spiellängen vergleichbarer Titel streuen stark – *Potionomics* 7 bis 30 Stunden je nach Spielweise (R4 §7); die Stundenzahl ist Platzhalter, keine Zusage.
**Ohne Antwort:** 6 Kapitel, Wegwahl in Kapitel 5 (Franchise gegen Unabhängigkeit, keine gute und keine böse Seite), Kredit mit Zinsdruck statt harter Frist. **Spätestens:** Ende M2. **Blockiert:** Schreibarbeit, Lokalisierungsumfang, Erfolgsliste.

### F12 · Umfang des Privatlebens
**Worum es geht.** Du willst Erfolge auch zum Privatleben (V5). Offen ist, wie weit das geht: ein paar Abendentscheidungen – oder Wohnung, Beziehungen, Familie, Hobbys.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Kein Privatleben | ganz Betrieb | niedrig | widerspricht V5 |
| **Minimalmodell: Zeit, Wohnen, drei Personen** | Mensch hinter dem Händler, keine Pflichten | mittel | manche wollen mehr |
| Volles Lebensspiel mit Familie und Romantik | größte Bindung, wenn es gelingt | hoch | teuerster und heikelster Teil |

**Vorschlag: Minimalmodell – drei Spuren, keine Bedürfnisbalken.** (1) Zeit: Der Abend ist **eine** Entscheidung – arbeiten, ausruhen oder jemanden treffen. (2) Wohnen: eine Wohnung mit drei Zuständen, besseres Wohnen bringt mehr Erholung je Abend. (3) Drei Personen mit je drei Stufen, jede Stufe eine geschriebene Szene statt eines Zählers (R4 §6.4). Zustände statt Balken („ausgeruht" bis „erschöpft"), Wirkung nur auf Verhandlungsspielraum und Fehlerrisiko, nie als Verbot. Ausdrücklich **nicht**: Hunger, Hygiene, Putzen, Kochen als Pflicht – Begründung ist die belegte Kritik, solche Systeme fühlten sich „wie Arbeit" an (R4 §6.4). Romantik nicht im MVP. **Beleg, dass es sich lohnt:** Beim Vorbild erreicht `buyahouse` **46,1 %** – gut die Hälfte derer, die überhaupt ein Auto verkaufen – und ist von 57 Erfolgen der **einzige**, der das Privatleben betrifft (R6 §8, R8 §J). Da liegt eine offene Flanke.
**Ohne Antwort:** Minimalmodell, Schalter „Privatleben: voll / leicht / aus", keine Romantik im MVP, sensible Themen (Geldnot, Krankheit eines Angehörigen, Betrugsfolgen, Scheitern) enthalten und abwählbar (R4 §6.7). **Spätestens:** M3. **Blockiert:** 7 der 68 geplanten Erfolge (R3 §8.2), Figurentexte.

### F13 · Optikstil
**Worum es geht.** Stilisierte, klar lesbare Autos in warmen Farben – oder Richtung Fotorealismus? Der Stil bestimmt Mindestanforderungen, Produktionszeit je Fahrzeug und die Wirkung auf Steam-Bildern.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| **Stilisiert, wenige modulare Karosserien mit Varianten** | klar lesbar, altert gut, läuft überall | mittel | wirkt für manche „nicht echt genug" |
| Fotorealistisch | beste Schaufensterbilder | hoch | Leistungsproblem, Vergleich mit großen Studios |

**Vorschlag: stilisiert, modulare Karosserien mit Farb- und Teilvarianten.** Aus der Konkurrenz: „Schwache Figuren, Fahrzeugmodelle und Animationen" steht in der Mängelliste der Vorbilder, allerdings mit **schwacher** Belegstärke (R6 §7 Befund 14) – ich gewichte das niedrig. Schwerer wiegt, dass Stabilität und Leistung das Dauerproblem des Genres sind (R6 §7 Befund 1) und `KONZEPT.md` §10 stabile 60 fps auf einer GTX 1060 verlangt; modulare Karosserien statt hunderter Einzelmodelle sind in §11 bereits vorgesehen.
**Ohne Antwort:** Stilisiert, Bewegungsunschärfe standardmäßig aus, Grafikvoreinstellung automatisch erkannt. **Spätestens:** M2 für den Platzhalter-Stil, endgültig M4. **Blockiert:** Fahrzeugproduktion, Steam-Material.

## Teil C – blockiert M4 bis M6, Steam-Seite und Veröffentlichung

### F14 · Spielname
**Worum es geht.** „Autohaus" ist ein Arbeitstitel. Der endgültige Name muss auf Steam auffindbar und von den Nachahmern unterscheidbar sein.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Generischer Genre-Name („… Simulator", „… for Sale") | sofort auffindbar | niedrig | verschwindet in der Nachahmerflut |
| **Eigener kurzer Name plus erklärender Untertitel** | unterscheidbar, merkbar | niedrig | braucht etwas Marketing |

**Vorschlag: eigener Name plus Untertitel, Entscheidung zur Steam-Seite.** Die Namensverwirrung im Genre ist belegt: Das Vorbild wechselte zwischen „Car For Sale Simulator" und „Car For Sale Simulator 2023", und es existieren ähnlich benannte **andere** Spiele, etwa „Car Sales Simulator" (AppID 4414590, BoomBit) sowie mehrere Mobilspiele (R6 §10 Punkt 6); dazu die Nachahmerwelle „… for Sale" (`KONZEPT.md` §2). Ein Name in dieser Reihe verliert Wunschlisten an Verwechslungen. **Diese Entscheidung ist praktisch einmalig** – ein Namenswechsel nach dem Wunschlisten-Start kostet Reichweite.
**Ohne Antwort:** Arbeitstitel „Autohaus" bleibt intern; zur Steam-Seite legen wir drei Vorschläge mit Prüfung auf Verwechslungsgefahr vor. **Spätestens:** Beginn M4. **Blockiert:** Steam-Seite, Trailer, Wunschlisten-Test.

### F15 · Preis und DLC-Politik
**Worum es geht.** Was kostet das Spiel, und gibt es kostenpflichtige Erweiterungen? Das Vorbild verkauft für 16,49 € und darüber hinaus vier Fahrzeugpakete.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| **Einmalkauf 14,99–19,99 €, große Updates kostenlos** | fair, klares Versprechen | niedrig | weniger Einnahmen je Käufer |
| Einmalkauf plus Fahrzeug-DLC wie im Vorbild | mehr Einnahmen je Käufer | mittel | belegt schlechtere Bewertungen |
| Niedrigpreis unter 10 € | niedrige Hemmschwelle | niedrig | Preisanker der aufgegebenen Titel |

**Vorschlag: Einmalkauf, kostenlose große Updates – als ausdrückliches Unterscheidungsmerkmal.** Beim Vorbild kostet der volle Umfang 16,49 € Basis + 12,28 € DLC = **28,77 €**, ein fünftes Paket ist noch unbepreist; alle vier DLC erschienen in elf Monaten, ein Jahr nach dem 1.0-Release, mitten in der Phase schlechter Bewertungen (R6 §4.6). Die DLC werden **schlechter bewertet als das Hauptspiel** (78,6 %): 76,7 %, 57,1 %, 90,0 % und 16,7 % – **Belegstärke schwach bis mittel**, weil n = 11 bis 60 klein ist, aber die Richtung stimmt bei drei von vier (R6 §4.6). Dazu: eine fehlerhafte DLC-Veröffentlichung kostete *Supermarket Simulator* 25 Prozentpunkte in einem Monat (R6 §7 Befund 9). **Preisanker aus der Erhebung:** Autohandel 7,79–16,49 €, die bestbewerteten Nachbarn liegen höher – *TCG Card Shop Simulator* 20,49 € bei 95,9 %, *Car Mechanic Simulator 2021* 24,50 € bei 95,2 % (R6 §2.1–2.4). Qualität trägt also mehr als den Genre-Durchschnitt.
**Ohne Antwort:** Einmalkauf, Platzhalter 19,99 €, keine Mikrotransaktionen, Fahrzeugpakete nur gegen echte neue Inhalte und erst lange nach Release. **Spätestens:** M4, endgültig vor M5. **Blockiert:** Steam-Seite, Erfolgs-Sets (R3 §8.3).

### F16 · Early Access oder fertiges Spiel?
**Worum es geht.** Verkaufst du eine unfertige Fassung früh – oder erst das fertige Spiel, mit einer kostenlosen Demo als Zwischenschritt?

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Early Access ab M5 | frühes Geld, frühes Feedback | mittel | der 1.0-Übergang ist die gefährlichste Stelle des Genres |
| **Kostenlose Demo ab M5, Verkauf erst zu 1.0** | voller Eindruck beim Start | mittel | kein frühes Geld |
| Direkt 1.0 ohne Demo | einfachster Plan | niedrig | keine Daten vor dem Start |

**Vorschlag: Demo statt Early Access.** Zwei Gründe. (1) Der 1.0-Übergang wird im Genre regelmäßig verpatzt und ist dann nicht mehr zu heilen: Beim Vorbild brach die Zustimmung im Release-Monat um **26 Prozentpunkte** ein (81,6 → 55,6 %) bei sechsfachem Rezensionsaufkommen, und zwei Jahre später liegt der Median bei 67,3 % gegen vorher 82,3 % (R6 §4.2). Dass es anders geht, zeigt *TCG Card Shop Simulator*: −7 Punkte, vollständige Erholung, heute 95,9 % (R6 §4.3). (2) Die Steam-Rückerstattungsregel arbeitet gegen Early Access – Tester verbrauchen das Zwei-Stunden-Fenster, bevor die 14-Tage-Frist überhaupt läuft; eine Demo ist deshalb der sicherere Weg zum Wunschlisten-Test (R5 §3.2). **Gegenseite:** *Car Dealership Simulator 2* zeigt, dass fleißige Updates in Early Access die Bewertung **nicht** heben – 26 Ankündigungen in 14 Monaten, kein Monat über 80 % (R6 §7 Befund 8). Early Access ersetzt Qualität nicht, was ebenfalls für die Demo spricht.
**Ohne Antwort:** Demo in M5, Verkauf erst zu 1.0; falls doch Early Access, dann nur mit Spielstand-Migrationstest und vorab veröffentlichter Änderungsliste (R6 §13.5). **Spätestens:** Ende M4. **Blockiert:** Veröffentlichungsplan, Steam-Seite, Preisgestaltung.

### F17 · Telemetrie: ja oder nein?
**Worum es geht.** Soll das Spiel messen, wo Spieler aufhören, und diese Daten an uns senden? Das ist der einzige Weg, Abbruchstellen nach Release zu sehen – und zugleich ein Datenschutzthema.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| Keine Telemetrie | nichts zu erklären | keiner | wir sehen Abbrüche nie |
| **Lokale Messung, Übermittlung nur nach ausdrücklichem Opt-in** | Spieler behält Kontrolle | mittel | nur wenige stimmen zu |
| Telemetrie standardmäßig an | beste Datenlage | mittel | rechtlich heikel, Rufschaden |

**Vorschlag: lokal messen, Übermittlung standardmäßig aus, Opt-in getrennt abgefragt.** Für das Speichern oder Auslesen von Informationen auf dem Endgerät ist nach § 25 TTDSG (heute TDDDG) grundsätzlich eine Einwilligung nötig; für Analyse- und Trackingzwecke genügt **Opt-out nicht** (R5 §4.5). Die Ausschlussliste in R5 §9.4 nennt „Telemetrie ohne ausdrückliches, getrenntes Opt-in, Fremd-SDK, personenbezogene Kennungen" als nicht zulässig. Ersatz, der ohne Einwilligung funktioniert: eigene Erfolgsquoten über die Steam-Schnittstelle mit genau der Methode abrufen, mit der die 42 Vergleichsspiele gemessen wurden – das Skript liegt vor (R10 §S.3 Punkt 5). **Ehrliche Grenze:** Eine behördliche Orientierungshilfe speziell zu Spiel-Telemetrie wurde nicht gefunden; vor Veröffentlichung fachlich prüfen lassen. **Kein Rechtsrat** (R5 §4.5, §11).
**Ohne Antwort:** Lokale Messdatei, nichts verlässt den Rechner, Opt-in-Dialog erst wenn gebraucht. **Spätestens:** M5. **Blockiert:** nichts im Bau, nur die Auswertung nach Release.

## Fragen zur Vertikalscheibe (V31, 2026-12-03) – F18 bis F23

Grundlage: `docs/kapitel/05c-Vertikalscheibe-Phase-A.md` (Bilder, Noten, Vermutungen, Vergleichsspiele, Plan). Der Inhaber hat am 2026-12-03 erlaubt, alles ohne Rückfrage durchzuziehen; die Entscheidungen unten gelten deshalb als **Vorschlag (Claude, autorisiert)**: konfigurierbar gebaut, jederzeit änderbar. Eine Antwort des Inhabers in Stichpunkten („F18: Compatibility reicht“) ersetzt den jeweiligen Vorschlag.

### F18 · Renderer: Forward+ als Zielbild oder Compatibility als Grenze?
**Worum es geht.** SSIL, SDFGI (globale Beleuchtung ohne Backen), VoxelGI und Decals gibt es in Godot 4.7 nur im Forward+-Renderer; der Compatibility-Renderer kann SSAO, Glow, Nebel und Spiegel-Sonden (Godot-Doku „Renderers“, Context7). Heute ist Forward+ in `project.godot` eingestellt, aber jedes Prüfbild im Container entsteht in Compatibility, und kein Hebel von Forward+ wird genutzt (keine GI, Ambient als feste Farbe, `licht.gd:25–27`).

| Wahl | Bildwirkung | Aufwand | Risiko |
|---|---|---|---|
| **Forward+ als Zielbild, Compatibility als lesbarer Fallback** | weiches indirektes Licht, Kontaktschatten, Lack spiegelt Umgebung | mittel | zwei Lichtwelten pflegen; SDFGI kostet auf Steam Deck |
| Nur Compatibility ausreizen | Himmel-Ambient, SSAO, Glow, Nebel; keine GI | niedrig | Schattenseiten bleiben grau, Deckel bei „gut“ |
| Nur Forward+, kein Fallback | ein Bild für alle | niedrig | alte Rechner und Web-Export fallen weg |

**Entscheidung (Vorschlag Claude, autorisiert): Forward+ als Zielbild, Compatibility bleibt lesbarer Fallback.** SDFGI und SSIL ab Stufe „hoch“, Ambient aus dem Himmel in allen Stufen, Steam-Deck-Stufe ohne SDFGI. Endgültig bestätigt wird das durch die Mac-Bilder M1–M4 (05c §6). **Spätestens:** vor Paket 2. **Blockiert:** Paket 1 nicht (es baut beides).

### F19 · Ist der Hof der Hauptspielort?
**Worum es geht.** Heute verwaltet der Spieler eine Tabelle (`spiel.tscn`), der 3D-Hof ist eine Nebenfunktion hinter zwei Knöpfen (V1 bestätigt). Alle Vergleichsspiele zeigen den Ort, nicht die Liste.

| Wahl | Spielgefühl | Aufwand | Risiko |
|---|---|---|---|
| **Hof in 3D ist der Hauptbildschirm, Fenster als Overlays** | man sieht seine Autos stehen | hoch (4–5 Tage) | Draw Calls (+22 Autos gebacken), Bedienung mit Controller |
| 3D-Vorschaufenster im 2D-Hauptbildschirm | Tabelle bleibt, Auto als Bild | mittel | halbe Lösung, zwei Lichtwelten |
| Bleibt wie heute | nichts zu ändern | keiner | der Eindruck „ohne Grafik“ bleibt im Alltag |

**Entscheidung (Vorschlag Claude, autorisiert): Hof als Hauptspielort** (Paket 3 in 05c §7). Bestand als 3D-Autos in `welt.tscn`, Klick öffnet das bestehende Fenster; Regelkern unverändert. **Spätestens:** Paket 3. **Blockiert:** nichts im Regelkern.

### F20 · Stil schärfen oder behalten?
**Worum es geht.** Kap. 05 §2.5 hat „Modellhof“ gewählt: stilisiert, weiche Kanten, warmes Abendlicht. Die Bilder zeigen Quader, Kugeln und Einfarbflächen; das ist nicht der Stil, sondern sein Fehlen.

| Wahl | Bildwirkung | Aufwand | Risiko |
|---|---|---|---|
| **„Modellhof“ behalten und schärfen** (Mikrostruktur, AO, Kantenverschleiß, runde Silhouetten) | wie Tiny Glade/Parkitect: weich, reich, einheitlich | mittel | Disziplin: kein Fotorealismus hineinrutschen lassen |
| Richtung Fotorealismus (PBR wie Car Dealer Simulator) | vertraut im Genre | hoch | eigene Loft-Autos fallen neben Foto-Umgebung ab; Figuren ohne Rig unhaltbar |
| Richtung Flachfarben pur (Dorfromantik) | sehr ruhig | niedrig | Autos als Verkaufsobjekt brauchen Lack und Glanz |

**Entscheidung (Vorschlag Claude, autorisiert): behalten und schärfen.** **Spätestens:** jetzt, gilt für alle Pakete. **Blockiert:** nichts.

### F21 · CC0-Pakete einsetzen?
**Worum es geht.** Texturen (ambientCG, Poly Haven), Himmel-HDRI (Poly Haven) und geriggte Figuren (Kenney, Quaternius) gibt es als CC0; alles andere (Autopakete echter Marken, KI-Fahrzeuge, Inhalte anderer Spiele) ist nach den Regeln des Inhabers ausgeschlossen.

**Entscheidung (Vorschlag Claude, autorisiert): ja, nur CC0**, jedes Asset vor dem Einbau in `daten/assets.json` mit Quelle, Urheber und Lizenztext der Herstellerseite, danach `python3 tools/validate_assets.py`. Autos bleiben eigene Modelle. **Spätestens:** vor Paket 2. **Blockiert:** Paket 2 und 4.

### F22 · Inhaltsrunden pausieren?
**Entscheidung (Vorschlag Claude, autorisiert): ja**, AP116–AP118 und alle Markt-, Fest-, Garten- und Modellrunden ruhen bis zur Abnahme der Vertikalscheibe (V31). **Blockiert:** AP116–AP118.

### F23 · Budget für Grafik?
**Worum es geht.** Die fünf Pakete kommen mit CC0-Material aus. Bezahlte Konnektoren (Meshy für Modelle, Higgsfield für Konzeptbilder, Spatial Compiler für Gelände) könnten einzelne Schritte beschleunigen.

**Entscheidung (Vorschlag Claude, autorisiert): 0 €.** Kein bezahlter Konnektor ohne vorher gezeigten Preis und ausdrückliches Ja des Inhabers; die Pakete sind so geplant, dass sie ohne auskommen. **Spätestens:** gilt sofort. **Blockiert:** nichts.

### F24 · Betriebsbaum oder bisherige Freischaltungen? (K11 §4)
**Entscheidung (Inhaber, 2026-12-15, V34): Vorschlag (Claude) übernommen.** Der sichtbare Baum stellt die Freischaltungen aus `daten/fortschritt.json` nur dar, damit alte Spielstände und Replays gleich bleiben. **Blockiert:** Bau des Betriebsbaums.

### F25 · Ich-Perspektive für die Handgriffe? (K11 §3)
**Entscheidung (Inhaber, 2026-12-15, V34): Vorschlag (Claude) übernommen.** Schulterperspektive der Spielfigur behalten, Ich-Perspektive nur bei Prüfung und Werkstatt. **Blockiert:** Prüfstand-Moment.

### F26 · Welches Fernziel? (K11 §7)
**Entscheidung (Inhaber, 2026-12-15, V34): Vorschlag (Claude) übernommen.** Traumhof als Standard, Markenvertrag und Wagen des Vaters zur Wahl beim Start. **Blockiert:** nichts vor V31.

### F27 · Wofür darf Meshy? (05h §2)
**Entscheidung (Inhaber, 2026-12-15, V36): ja. Vorschlag (Claude): nur Requisiten, Vegetation, Gebäudedetails und Prüfgeräte.** Keine Fahrzeuge (V4), keine Schilder mit Schrift. Kosten je Stapel vorher zeigen. **Blockiert:** AP129a bis AP129e. Ergänzt F23 (0 €) für Meshy.

### F28 · Meshy-Figuren? (05h §2)
**Entscheidung (Inhaber, 2026-12-15, V36): nein. Vorschlag (Claude): nein.** Figuren bleiben CC0-Statisten (AP128) und eigene Boxfiguren in der Ferne; Kap. 05 §15 verbietet KI-Figuren bisher. **Blockiert:** nichts.

### F29 · Netzfreigabe für Meshy (05h §3)
**Entscheidung (Inhaber, 2026-12-15, V36): ja. Vorschlag (Claude): `api.meshy.ai` und den Download-Host der Modelle freigeben, sonst nichts.** Anmeldung per Gerätecode, ein Klick im Browser durch den Inhaber. **Blockiert:** AP129a.

## Die fünf Entscheidungen, die am meisten verändern

| Rang | Frage | Warum gerade diese | Spätestens |
|---|---|---|---|
| **1** | **F2 Perspektive** | Bestimmt über die Hälfte des Arbeitsaufwands, die Mindestanforderungen und das Risiko, am selben Punkt zu scheitern wie die Vorbilder – Stabilität und Leistung (R6 §7 Befund 1). Alles in M2 hängt daran. | Ende M1 |
| **2** | **F1 Deine zehn „nervt"-Marker** | Die einzige Information, die niemand außer dir liefern kann; ohne sie bleiben fünf Ursachen offen und wir sichern teuer alle ab (R5 §7.3, §9.6). | vor M1 |
| **3** | **F6 Betrug und Grauzone** | Entscheidet, ob Ehrlichkeit eine Spielweise oder eine Selbstbestrafung ist. Im Vorbild betrügen 88,4 %, erwischt werden 10,5 % (R3 §4.3, R6 §4.4) – der klarste belegte Fehler, den wir besser machen können. | M1 |
| **4** | **F16 Early Access oder fertiges Spiel** | Der 1.0-Übergang ist im Genre die gefährlichste Stelle: −26 Prozentpunkte beim Vorbild, zwei Jahre ohne Erholung (R6 §4.2). Praktisch nicht umkehrbar. | Ende M4 |
| **5** | **F11 Länge der Hauptquest** | Legt Schreib-, Test- und Übersetzungsarbeit für Monate fest, und ab Abschnitt 8 sehen nur noch 10–27 % der Käufer das Ergebnis (R10 §F, §S.1). | Ende M2 |

**Knapp dahinter:** F4 Zeitskala (blockiert die halbe Wirtschaftsrechnung) und F9 Fahrzeugarten (das Datenmodell lässt sich später nur teuer öffnen).

**Nächster Schritt.** Antworte in Stichpunkten mit Fragenummer – zum Beispiel „F2: A", „F6: Standard", „F11: lieber 8 Kapitel". Alles Unbeantwortete läuft auf den Standard. Jede Antwort wird als Vorgabe in `INHABER-VORGABEN.md` und als Zeile im Entscheidungsprotokoll (`KONZEPT.md` §17) festgehalten.
