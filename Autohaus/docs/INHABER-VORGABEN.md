# Vorgaben des Projektinhabers (verbindlich)

Diese Datei sammelt, was der Projektinhaber selbst entschieden oder festgestellt hat. Sie hat Vorrang vor allen Vorschlägen in den Kapiteln. Jeder Agent, der am Konzept arbeitet, liest sie zuerst. Nichts hier darf ohne ausdrückliche Zustimmung des Inhabers geändert werden.

| Nr | Datum | Vorgabe | Status |
|---|---|---|---|
| V1 | 2026-11-27 | Nächstes Projekt: Autohändler-Simulation für Steam/PC, Einzelspieler zuerst. | bestätigt |
| V2 | 2026-11-27 | Prototyp mit Platzhalter-Optik, spielbarer Kern zuerst. | bestätigt |
| V3 | 2026-11-27 | Engine: Godot 4. | bestätigt |
| V4 | 2026-11-27 | Erfundene Marken statt Lizenzen, angelehnt an reale Vorbilder, aber eigenständig. | bestätigt |
| V5 | 2026-11-27 | Erfolge, auch zum Privatleben der Spielfigur; Nebenquests; Hauptquest; neue passende Funktionen. | bestätigt |
| V6 | 2026-11-27 | Starker Sog ("Suchtfaktor") über Erfolge, Fortschritt und Meisterschaft — ausdrücklich **nicht** über Glücksspiel. | bestätigt |
| V7 | 2026-11-27 | Realistische Preise und Verkäufe. | bestätigt |
| V8 | 2026-11-27 | **Handelsspanne: rund 10 Prozent je Fahrzeug ist der realistische Normalfall. Steuern und Abgaben fallen an und gehören ins Modell.** Die niedrige Branchenrendite von 1,0 bis 1,4 Prozent vom Umsatz ist das Ergebnis **nach** allen Kosten, nicht die Spanne je Auto. Beide Ebenen müssen im Spiel getrennt sichtbar sein. | bestätigt |
| V9 | 2026-11-27 | **Verkaufen und Verhandeln müssen deutlich realistischer sein als in den Vorbildern.** Kein Schieberegler-Feilschen und kein Ja/Nein-Rätsel, sondern ein nachvollziehbares Gespräch: echte Einwände, Argumente mit Belegen (Historie, Gutachten, Vergleichspreise), Zugeständnisse statt nur Preisnachlass, Inzahlungnahme, Finanzierung, Abschluss und Nachbetreuung. Grundlage ist der echte Ablauf im Autohaus (R2), nicht das, was die Konkurrenzspiele daraus gemacht haben. | bestätigt |
| V10 | 2026-11-29 | **Offene Welt: die ganze Region Grauthal befahrbar, mit selbst fahrbaren Autos und schöneren Fahrzeugmodellen** („wir machen erstmal weiter mit der open world und den autos“; Auswahl: „Ganze Region Grauthal“, „Beides“). Entscheidet F2 (Perspektive) und F3 (freies Fahren) aus `ENTSCHEIDUNGEN-OFFEN.md` zugunsten von Variante C. | bestätigt |
| V11 | 2026-11-30 | **Verkehr in der Region Grauthal** („mach weiter mit Verkehr“). Umsetzung, Dichte, Tempi und Vorfahrtregel sind Vorschlag (Claude), in `daten/weltkarte.json` → `verkehr` einstellbar. | bestätigt |
| V12 | 2026-11-30 | **Probefahrt als Prüfstufe** („mach weiter mit der Probefahrt als Prüfstufe“). Umsetzung (getrennte Prüfstufen, Hausrunde mit Trefferwahrscheinlichkeit, selbst gefahrene Prüfliste, Kurzzeitkennzeichen ohne HU) ist Vorschlag (Claude). | bestätigt |
| V13 | 2026-11-30 | **Weitere Prüfstufen: Technikprüfung, Vollcheck und Gutachten am Angebot** („mach weiter mit den weiteren Prüfstufen“). Umsetzung (Wartezeit, gehaltene Angebote, Schutz vor dem schnelleren Händler, Gutachten deckt Unfall und Tacho auf) ist Vorschlag (Claude). | bestätigt |
| V14 | 2026-11-30 | **Fahren zu Orten mit Spielwirkung** („mach weiter mit dem Fahren zu Orten mit Spielwirkung“). Auswahl der vier Orte (Prüfstelle: HU; Aufbereitung Walbek; Auktionshalle Lindhafen: selbst angereist; Kfz-Innung: Antrag) und ihre Regeln sind Vorschlag (Claude). | bestätigt |
| V15 | 2026-11-30 | **Weitere Orte: Werkstatt Kessel, Reifenhaus Jandt, Lackiererei Brauch, Regionalbank Grauthal** („mach weiter mit weiteren Orten“). Auswahl und Regeln sind Vorschlag (Claude). | bestätigt |
| V16 | 2026-11-30 | **Noch mehr Orte: Teilehof Grasnick und Speditionshof am Hafenbecken** („mach weiter“ nach der Frage, ob noch mehr Orte kommen sollen). Regeln sind Vorschlag (Claude). | bestätigt |
| V17 | 2026-11-30 | **Marktbeobachtung bei Nordkranz und Autohaus Lenkeit** („mach weiter“ nach der Frage, ob die Marktbeobachtung als Nächstes kommen soll). Segmente, Preisfaktoren und Referenzauto sind Vorschlag (Claude). | bestätigt |
| V18 | 2026-11-30 | **Wegzeit als Kostenfaktor: Tagesuhr von 7 bis 19 Uhr** („mach weiter“ nach der Frage, ob die Wegzeit als Nächstes kommen soll). Minuten je Handlung, Öffnungszeit und 1 Sekunde Fahrt = 1 Spielminute sind Vorschlag (Claude), einstellbar. | bestätigt |
| V19 | 2026-11-30 | **Dialoge kürzer** („Die Dialoge sind außerdem zu lange. such im internet wie man die story/dialoge perfekt einbaut“). Umsetzung nach Recherche in `docs/DIALOGREGELN.md`: Kurzfassung im Spiel (eine Zeile, höchstens rund zwei Zeilen Text, Regie und Ortsbeschreibung weg), Langfassung bleibt nachlesbar und in den Einstellungen wählbar. | bestätigt |
| V20 | 2026-11-30 | **Als konfigurierbarer Charakter starten und selbst fahren** („der muss zum händler fahren, außerdem soll er als charakter starten den man vorher auch konfigurieren kann“; Rückfrage beantwortet: zum Hof **und** zum Verkäufer fahren; einstellbar sind Name, Aussehen, Herkunft und Startauto). | bestätigt |
| V21 | 2026-11-30 | **Gesichter und Name in Dialogen** („mach weiter mit den Gesichtern und dem Namen in Dialogen“). Stellen im Drehbuch, Du/Sie je Figur und Briefanrede sind Vorschlag (Claude). | bestätigt |
| V22 | 2026-11-30 | **Fahrphysik-Engine und Lauf-Engine** („ne mit fahrphysik engine, laufengine etc.“). Motordaten je Segment, Gänge, Bremswerte und Lauftempo sind Vorschlag (Claude), gegen echte Größen gemessen. | bestätigt |
| V23 | 2026-11-30 | **Bau-Engine für Gebäude und Immobilien-/Grundstücks-Engine „sehr gut“** (Nachricht während der Arbeit an V22). | bestätigt; umgesetzt als AP26–AP28 (Vorschlag Claude) |
| V24 | 2026-11-30 | **„mach weiter mit den Zweigbetrieben“** | bestätigt; umgesetzt als AP29 (Vorschlag Claude: K10-Standorte, kostendeckend unter Hofleitung) |
| V25 | 2026-11-30 | **„mach weiter mit den Mitarbeitern“** | bestätigt; umgesetzt als AP30 (Vorschlag Claude: vier Rollen nach K10, Lohn nach K1, Kundenaufträge höchstens kostendeckend) |
| V26 | 2026-11-30 | **Richtung Autohaus-Simulator, kein Lebenssimulator; „bis alle Punkte durchziehen“**: Verkauf (Finanzierung, Zusatzprodukte, Inserate), Einkauf (Einkäufer, Paketkauf), Kundenwerkstatt, Händlerrang, Markenvertrag, Saison, Rivalen; Privatleben und Mitarbeiter-Alltag klein halten. | bestätigt; umgesetzt ab AP31 (Vorschlag Claude) |
| V27 | 2026-12-01 | **„mach alle punkte die du ohne mich machen kannst“** | bestätigt; umgesetzt als AP39 bis AP46 (Vorschlag Claude) |
| V28 | 2026-12-01 | **„setz deinen Vorschlag für die Wirtschaft um“** | bestätigt; umgesetzt als AP47: Startkapital 90.000 € nach Lasttest (Vorschlag Claude, Zahl in `daten/betriebsfuehrung.json`) |
| V29 | 2026-12-01 | **„bau und real estate der autohäuser bauen“**: auf Nachfrage alle vier Teile gewählt (eigenes Autohaus auf Bauland, Zweigbetriebe in 3D, Ausbau der Zweigbetriebe, Immobilienmarkt erweitern) | bestätigt; umgesetzt ab AP48 (Vorschlag Claude) |
| V30 | 2026-12-03 | **„machen wir mit den autos weiter, denk nach“**, auf Nachfrage „Zustand sichtbar“ gewählt, dazu **„aber auch die auto vielfalt vein kleinwagen bis hypercar, es sollen bis zu 300 verschiedene autos im spiel sein vorerst“** | bestätigt; umgesetzt ab AP113 (Bauplan je Modell), geplant AP114 Zustand am Modell, AP115 neue Segmente bis Hypercar, AP116–AP118 Auffüllen auf bis zu 300 Modelle nach Designerregeln (Vorschlag Claude) |
| V31 | 2026-12-03 | **„aktuell sieht es aus wie ein 25 jahre altes spiel ohne grafik“** – Bildqualität geht ab jetzt vor neuen Inhalten: keine neuen Märkte, Feste, Gärten oder Modelle, bis eine Vertikalscheibe des Hofs (fünf feste Kameras, Vorher/Nachher, Budgets gemessen, Abnahme durch den Inhaber) fertig ist; AP116–AP118 ruhen so lange | bestätigt; Phase A (Analyse mit Bildern, Noten, Vergleichsspielen, Plan) vor jedem Bau, danach Pakete nur nach Ja des Inhabers (Vorschlag Claude) |
| V32 | 2026-12-04 | **„Wir wollen keine kosmetischen Änderungen, sondern eine deutlich erkennbare Verbesserung der Spielgrafik.“** – Prioritäten PBR-Materialien, Asphalt/Pflaster/Beton/Metall, Vegetation, Lack und Spiegelungen, Architekturdetails, räumliche Tiefe; nur kostenlose Assets mit geprüfter CC0-Lizenz, keine bezahlten Konnektoren oder Abos; Vorher/Nachher aus exakt derselben Kamera, Tageszeit, Einstellung und Auflösung, Forward+ und Compatibility getrennt; „Eine Verbesserung darf nicht nur behauptet werden. Sie muss im Bild erkennbar sein.“ | bestätigt; umgesetzt als AP120 (PBR-Materialien am Hof, `docs/kapitel/05e-Materialien-AP120.md`), Vorschlag (Claude) |
| V33 | 2026-12-15 | **„wir bauen kein spiel das es um müll geht. wir bleiben weiter beim autohaus, nur das system auch so süchtig gemacht“** – Vorbild ist die Spielschleife aktueller Steam-Erfolge (Beispiel *Lost Bitcoin*): selbst Hand anlegen, Werkzeug kaufen, Arbeit abgeben, sofortige Rückmeldung, großes Fernziel | bestätigt; geplant in `docs/kapitel/K11-Hand-Werkzeug-Team.md` (Vorschlag Claude), Bau erst nach Abnahme der Vertikalscheibe (V31) |
| V34 | 2026-12-15 | **„Vorschläge übernehmen“** zu F24 bis F26: Betriebsbaum stellt die Freischaltungen nur dar, Schulterperspektive bleibt (Ich-Perspektive nur bei Prüfung und Werkstatt), Traumhof als Standard-Fernziel mit Markenvertrag und Wagen des Vaters zur Wahl | bestätigt; festgehalten in K11 §10 (Vorschlag Claude) |
| V35 | 2026-12-15 | **„meshy ist verbunden mit einem guten abo, da sind credits drauf. überleg was und wie du die grafik einbaust. fang an ausführlich zu planen“** – Meshy darf als bezahltes Werkzeug in die Grafik; V32 („keine bezahlten Konnektoren oder Abos“) gilt damit nur noch für alles andere; zuerst nur ein Plan, keine Credits ausgegeben | bestätigt als Planungsauftrag; Plan in `docs/kapitel/05h-Meshy-Plan-AP129.md`, Vorschlag (Claude); Umfang offen (F27 bis F29) |
| V36 | 2026-12-15 | **„F27 ja, F28 nein, F29 ja“** – Meshy für Requisiten, Vegetation, Gebäudedetails und Prüfgeräte; keine Meshy-Figuren; Netzfreigabe für Meshy-Hosts | bestätigt; Umsetzung AP129a, Vorschlag (Claude) |
| V37 | 2026-12-15 | **„mach die ganzen map fertig“** und **„in einem rutsch, autos und höuser und straßen suchen wir mit einer anderen software“** – gesamte Karte mit Meshy-Vegetation und Kleinteilen in einem Stapel | bestätigt; 23 Teile, AP129d, Vorschlag (Claude) |
| V38 | 2026-12-15 | **„weiter, GLBs einbauen und plane doch häuser, autos etc. imit ein. mach die ganze welt in einer guten grafik mit meshy“** – ersetzt den Ausschluss von Häusern und Autos aus V37; Kap. 05 §5 und §15 („keine KI-Autos“) gelten damit nicht mehr für Verkehrs- und Parkautos der Welt | bestätigt als Auftrag; Umsetzung AP129e, Vorschlag (Claude): Hof-Bestand bleibt gebaut (Zustand sichtbar), Straßen bleiben Daten; Steam-KI-Offenlegung Pflicht |
| V39 | 2026-12-15 | **„mach weiter, Dreiecksbudget senken“** – Vorschlag (Claude): Wartende in 100-m-Kacheln mit Sichtweite, Meshy-Häuser nur bis 320 m, Linde nah 90 m (AP130, Plan §15). |
| V40 | 2026-12-15 | **„mach weiter, Nahgras und Radfahrer senken“** – Vorschlag (Claude): Nahgras dünner (Zelle 0,7, Radius 34 m), Kugelnetze mit Standardauflösung 64 x 32 durch kleine ersetzt (AP131, Plan §16). |
| V41 | 2026-12-15 | **„geh auf google maps und schau dir die häuser und straßen strukturen an und bau dir nach und das was du vorschlägst“**, danach **„aus deinem Wissen als Vorschlag anlegen“** – Google Maps ist von hier nicht erreichbar und seine Daten dürfen nicht nachgebaut werden; Vorschlag (Claude): Hausreihen nach deutschen Städten aus eigenem Wissen (AP132, Plan §17). |
| V42 | 2026-12-15 | **„mach weiter, Dreiecksbudget wieder senken“** – Vorschlag (Claude): Nahschicht der Meshy-Häuser nur bis 130 m und mit engerem Kachelrand, Linde nah 50 m, Hügel und Gras gröber (AP133, Plan §18). |
| V43 | 2026-12-16 | **„mach weiter, Grundstock aufschlüsseln“** – Vorschlag (Claude): Ablation mit Einzelmessung je Gruppe (`--scheibe-nur`), flache Weltflächen ohne Schattenwurf, Zielringe mit wenigen Segmenten (AP134, Plan §19). |
| V44 | 2026-12-16 | **„mach weiter, Verkehrsautos nur nah aus Meshy“** – Vorschlag (Claude): Meshy-Netz der Verkehrs- und Parkautos nur bis 70 m, weiter weg ein Fernmodell aus zwei Kisten (AP135, Plan §20). |
| V45 | 2026-12-16 | **„mach weiter, Schatten der Meshy-Häuser ab 60 m aus“** – Vorschlag (Claude): Schattenwurf des Meshy-Netzes endet bei 30 m statt 60 m (bei 60 m war kein Gewinn messbar), dahinter wirft eine unsichtbare einfache Form den Schatten (AP136, Plan §21). |
| V46 | 2026-12-16 | **„mach weiter, Balkone nur nah zeichnen“** – Vorschlag (Claude): Balkone nur bis 150 m, Blumenkästen nur bis 90 m, auf 100-m-Kacheln statt 400-m-Kacheln (AP137, Plan §22). |
| V47 | 2026-12-16 | **„mach weiter, Linden nah senken“** – Vorschlag (Claude): Nahgrenze der Linden gemessen (50, 30, 15 m); 30 m spart nur 2 % und zeigt die nächsten Bäume wieder als Kugelkrone, darum bleibt es bei 50 m; neue Messung an freien Kameras (AP138, Plan §23). |
| V48 | 2026-12-16 | **„mach weiter, Nahgras senken“** – Vorschlag (Claude): Radius des Nahgrases 20 m statt 28 m, als Konstante `GRAS_RADIUS` (AP139, Plan §24). |
| V49 | 2026-12-16 | **„mach weiter, Wartende senken“** – Vorschlag (Claude): Leute werfen keinen Schatten mehr, Sichtweite 140 m statt 260 m; neues Luftbild je Ort im Bildlauf (AP140, Plan §25). |
| V50 | 2026-12-16 | **„mach weiter, Hafen_Container senken (pass auf jetzt wie du Credits sparst, mach viel mit meshy, die credits gehen kaum weg. ich hab nur ein 22€ plan)“** – Vorschlag (Claude): Container mit Rippen nur bis 120 m, dahinter eine Kiste; dafür war kein Meshy-Aufruf nötig, es wurden 0 Credits ausgegeben (AP141, Plan §26). |
| V51 | 2026-12-16 | **„mach weiter, Draw Calls senken“** – Vorschlag (Claude): Sonne mit zwei statt vier Schattenstufen (erste bis 19 m), ferne Haus-Schichten ohne Schatten; neue Messflags für Draw Calls (AP142, Plan §27). |
| V52 | 2026-12-16 | **„ab jetzt nur noch autos rein machen die ab 95% billiger sind, und top 5 der autohandel autos sind die gut weg gehen“**, auf Nachfrage gewählt: **„Top 5, mind. 30 % günstiger“** | bestätigt; umgesetzt als AP143: Marktangebote nur aus den fünf Klassen mit der größten Nachfrage (Kompakt, Kleinwagen, Mittelklasse, SUV, Kleinstwagen) und höchstens 70 % des Marktwerts, Schalter `einkaufsauswahl`, Zahlen in `preismodell.einkaufsauswahl`; Bot 20 Seeds: Rendite 1,5 % → −3,0 % (Vorschlag Claude) |
| V53 | 2026-12-16 | Nachfrage zu V52 (**„das 2“**), gewählt: **„Mind. 5 % günstiger“** – ersetzt die 30-%-Grenze aus V52, Top 5 bleibt | bestätigt; `preismodell.einkaufsauswahl.hoechstanteil_promille` 700 → 950; Bot 60 Seeds: Rendite 1,9 % → 1,2 %, Wirtschaft im V8-Ziel (Vorschlag Claude) |
| V54 | 2026-12-29 | Liste aus einem Instagram-Reel (Licht Wicked Engine, Physik Jolt, Effekte Effeksee, Terrain3D, Voxel Tools, Material Maker, Recast Navigation, Hatchback von Daniel Zhabotinsky, Microsoft Rocketbox, Poly Haven, Hoehendaten data.fv.at und EU-DEM), dann **„Auto und Figuren“** und **„Rocketbox eintragen und pruefen“** – Vorschlag (Claude): nur Rocketbox (MIT) als Kandidat in `daten/assets.json` eingetragen (`figur_rocketbox_bibliothek`, Status option, nichts eingebaut); Hatchback ohne Quelle nicht eintragbar; alle anderen Punkte ungeprueft | bestätigt |

## Erläuterung zu V8 (Rechenweg, der im Spiel gelten soll)

Zwei Kennzahlen, die nicht verwechselt werden dürfen:

1. **Rohertrag (Handelsspanne) je Fahrzeug:** 10 bis 18 Prozent vom Verkaufspreis (R1, Abschnitt 3.1 und 5.6). Das ist die Zahl, die der Spieler bei jedem Verkauf sieht.
2. **Umsatzrendite des Betriebs:** 1,0 bis 1,4 Prozent (R1, Abschnitt 3.3). Das ist, was nach Steuern, Standkosten, Löhnen, Miete und Gewährleistung übrig bleibt.

Beispiel, das im Kapitel K1 als Musterrechnung stehen soll (Platzhalterzahlen, Herkunft R1/R2):

| Posten | Betrag | Herkunft |
|---|---|---|
| Verkaufspreis | 18.000 € | |
| Einkaufspreis | 15.300 € | |
| **Rohertrag (15 %)** | **2.700 €** | R1: 10–18 % Zielrohertrag |
| Differenzbesteuerung (19/119 der Marge) | − 431 € | R2, § 25a UStG |
| Standkosten (56 Tage × 25 €) | − 1.400 € | R1: Standzeit und Standkosten |
| Aufbereitung und kleine Reparatur | − 400 € | R1/R2, Platzhalter |
| Gewährleistungsrücklage | − 150 € | R2, Platzhalter |
| **Deckungsbeitrag je Fahrzeug** | **≈ 320 €** | |
| davon Anteil an Löhnen, Miete, Werbung, Versicherung | − 140 € | Platzhalter |
| **Gewinn je Fahrzeug** | **≈ 180 € (1,0 % vom Umsatz)** | passt zu R1, Abschnitt 3.3 |

Daraus folgen drei Regeln für das Spiel:

1. **Die Standzeit ist der wichtigste Hebel**, nicht der Aufschlag: Jeder Tag kostet rund 25 Euro, 56 Tage fressen die halbe Marge. Schneller verkaufen schlägt teurer verkaufen.
2. **Steuern und Abgaben sind sichtbare Spielelemente**, keine unsichtbare Pauschale: Differenzbesteuerung (19/119 der Marge, nicht des Verkaufspreises), Gewerbesteuer, Versicherung, Werkstattkosten mit realem Stundensatz (R2: 202 Euro Mechanik, 220 Euro Lack, Stand 2024).
3. **Zwei Zahlen in der Oberfläche:** je Verkauf der Rohertrag (das Erfolgserlebnis) und am Abend die Betriebsbilanz nach allen Kosten (die ehrliche Wahrheit). Der Spieler soll genau diesen Unterschied lernen — das ist der Kern des Spiels und zugleich das, was die Vorbilder nicht zeigen.
