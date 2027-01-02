# Autohaus - Grafik-Grundgeruest (Graubox)

Godot 4.7, alle Masse in Metern (1 Einheit = 1 Meter). Platzhalter-Optik, keine Kunst-Assets:
Hof und Fahrzeuge entstehen **zur Laufzeit aus JSON**, damit man an den Zahlen dreht und das
Ergebnis sofort sieht. Das ist der Zweck dieser Stufe - nicht Schoenheit, sondern Pruefbarkeit.

## Oeffnen
Projektordner `Autohaus/godot` in Godot 4.7 oeffnen (Projekt importieren). Beim ersten Start
importiert Godot das Symbol, danach startet **`szenen/spiel.tscn`: das spielbare Spiel mit Geschichte**.
Der 3D-Hof (`szenen/hof.tscn`, Graubox mit festen Beispieldaten) ist ueber den Knopf
„Hof in 3D (Graubox)" erreichbar.

## Spielen (szenen/spiel.tscn)
Handel aus dem Regelkern (`kern/spiel.gd`) und Geschichte aus dem Drehbuch (`daten/kern/drehbuch.json`):

* Der Hof beginnt mit vier geerbten Fahrzeugen; der Prolog erscheint sofort.
* Szenen erscheinen, sobald ihr Ausloeser im Spiel eintritt (Daten: `quests.json → hauptquest.drehbuch_ausloeser`).
* Eine Antwort, die eine Entscheidung ist, geht in den Kern und wirkt: Kosten, Preis (Wagen 4), Altlast, Wegwahl.
* Eine Szene gilt erst als gesehen, wenn sie zu Ende gelesen ist; Esc schliesst, die Szene kommt nach der naechsten Handlung wieder.
* Kapitel beginnen und enden nach den Triggern in `quests.json`; links stehen die Aufgaben des Kapitels mit Haken.
* Kunden kaufen nicht mehr von selbst: Sie warten bis zu 14 Markttage auf ein **Verkaufsgespraech** (K2). Links erscheint „Kunde wartet“, der Knopf „Gespraech fuehren“ oeffnet das Fenster mit Stimmung, Geduld, Einwand und Antworten; die Zahlungsbereitschaft bleibt verborgen.
* Hat der Kunde einen Altwagen, erscheint nach der Bedarfsfrage „Altwagen ansehen und bewerten“: Marktwert und die eigene Hoechstrechnung werden gezeigt, die Anrechnung ist frei waehlbar; der Kunde nimmt an oder will mehr (das erste Angebot kostet keine Geduld). Beim Abschluss wird angerechnet, der Altwagen steht danach im Bestand.
* Ab Kapitel 4 oeffnet unten „Auktion Lindhafen“ einmal je Woche vier Lose; das Limit ist mit der K1-Einkaufsgrenze minus Kommission und Transport vorbelegt, die Gebote der anderen (Haendler, bei Klein- und Kompaktwagen Nordkranz) bleiben verdeckt.
* Ab Kapitel 5 kann die Innungspruefung „Geprueftes Haus“ beantragt werden (2.400 €, 14 Tage). Links steht, was die Pruefer heute bemaengeln wuerden; geprueft wird Qualitaet: keine Taeuschung, keine offene Reklamation, Papiere aller Wagen gelesen, die laenger als eine Woche stehen, mittlere Standzeit hoechstens 84 Markttage. Das Nordkranz-Audit ist die Kennzahl „mittlere Standzeit unter 70“ und wird laufend gezaehlt.
* Betrieb nach V8: Der Hinterhof hat 7 Stellplaetze (Kauf, Auktion und Inzahlungnahme brauchen einen freien Platz), jeden Markttag gehen 77,14 € Betriebskosten und Inhaberentnahme ab (540 € je Spieltag, Anzeige ueber dem Bestand), und echte Schnaeppchen sind manchmal schon weg, wenn man kaufen will („Schon weg – ein anderer Haendler war schneller“).
* Handelsbildschirme: „Einkaufsbörse öffnen“ (Anzeige mit erklärten Floskeln, Grenzpreis, Risiko, Besichtigung mit neun Baugruppen und eigener Schätzung), „Werkstatt“ am Fahrzeug (Auftragszettel mit Kosten vor der Entscheidung, Teilequalität) und „Auszeichnen“ (Preis mit beiden Ebenen: Handelsspanne und Bleibt übrig).
* „Grauthal erkunden“ (oder `szenen/welt.tscn`): die ganze Region befahrbar. W/S Gas und Bremse, A/D lenken, Leertaste Handbremse, Tab anderes Auto, R aufrichten, C Kamera, M Karte, H Steuerungszeile ein oder aus, Esc zurück. Oben steht eine Leiste mit Ort, Ziel, Fahrzeug und Befund, Stellplätzen, Uhr, Datum und Kasse. Die Autos sind die aus dem Bestand; ihre Mängel sind beim Fahren spürbar. Auf den Straßen fährt Verkehr (rechts, wartet an Kreuzungen, bremst vor dir). In der Besichtigung startet „Probefahrt“ eine echte Fahrt mit dem Angebot und einer Prüfliste; Bildmodus `-- --probefahrt-bilder <ordner>`. Vier Orte haben einen leuchtenden Haltekreis (Prüfstelle: HU, Aufbereitung Walbek, Auktionshalle Lindhafen, Kfz-Innung); dort anhalten und mit E oder der Maus handeln. Bildmodus `-- --orte-bilder <ordner>`. Bildmodus: `-- --welt-bilder <ordner>`.
* Die Welt ist 11,3 × 8,8 km groß (AP174): Straßen und Häuser im Maßstab 1:1 nach den Kartendaten (`daten/werlte_haeuser.json`, `tools/baue_werlte.py`); See, Fluss, Lindhafen, Autobahn und die Spielorte sind gesetzt und verdrängen dort die echten Gebäude.
* Die eigene Figur (AP175) wählt man beim neuen Spiel (Reiter „Figur“) oder später über Esc → „Figur ändern“: 16 Personen, Farben für Haut, Haar, Oberteil, Hose und Schuhe, Größe und Statur. Umwandeln der Vorlagen: `tools/baue_rocketbox.gd -- <Rocketbox-Klon> spieler`.
* Leistung (AP176): Laternen, Schilf, Cafétische und Grabsteine haben ab wenigen Dutzend Metern eine einfache Fernform (`laterne_fern`, `schilf_fern` in `welt_requisiten.gd`; Abstände `LATERNE_NAH`, `SCHILF_NAH` in `welt_bauer.gd`).
* Stadt (AP177): Hochhäuser (`weltkarte.hochhaeuser`, Glas mit `shader/hochhaus.gdshader`) und Hinterhäuser (`weltkarte.hinterhaeuser`); Lindhafen und der Osten von Grauthal-Mitte haben ein Straßenraster (`verbindung_lindhafen_*`, `verbindung_mitte_*`); Hallen tragen flache Blechdächer, Flachdächer Technik, Solarfelder und Lichtkuppeln. Straßen mit `neubau` bekommen moderne Flachdachblöcke ohne Meshy-Netz; Linden haben ab 50 m eine grobe Fernform (`linde_fern`).
- Stadtoptik (AP178): `shader/fassade.gdshader` (Fototexturen aus `texturen/welt_a` und `welt_b`, Fenstertiefe per Blickstrahl, `stadt` = Ladenzeile), `shader/hochhaus.gdshader` (vier Fassadenarten, `texturen/turm_a` und `turm_b`), Turmformen in `welt_bauer._hochhaeuser`, Markisen in `_hausdetails`; ohne Texturen bleibt das Rechenmuster.
- Licht (AP179): Sonnenstärke, tiefster Sonnenstand, Schattenweite, Dunst und Sättigung stehen in `daten/licht.json` (`sonne`, `umgebung`, `nebel`, `bild`), gelesen von `skripte/licht.gd`.
- Boden und Parks (AP180): Parks, Hofgrün und Pflanzsaum stehen in `daten/weltkarte.json` unter `parks`, gebaut von `skripte/welt_park.gd`; Fahrspuren, Fugen, Hofflächen und Mähstreifen sind Schalter in `shader/boden.gdshader`.
* Jeder Abend (Tag beenden) speichert automatisch (`user://spielstaende/platz_1`, Generationen mit Pruefsumme); beim naechsten Start geht es dort weiter. „Neues Spiel“ oder `-- --neu` beginnt neu.
* Spielbar ist die Geschichte bis zum Epilog.

| Eingabe | Wirkung |
|---|---|
| Knoepfe an Angeboten und Bestand | Sichtpruefung, Kaufen, Papiere, Gutachten, Reparieren, Inserieren |
| Tag beenden / Enter | sieben Markttage weiter |
| G | gesehene Szenen nachlesen |
| im Textfenster: Leertaste, 1-4, L, Esc | weiter, Antwort, Sprache, schliessen |

Pruefbild: `-- --seed bild-1 --spiel-bilder <ordner>` spielt die erste Woche selbst, speichert vier
Bilder und druckt `SPIEL-FERTIG …`. Der Bildmodus `--screenshots` des Hofs funktioniert unveraendert.

## Bedienoberflaeche
Die Oberflaeche zeigt genau den Unterschied, den die Vorbilder verschweigen (Vorgabe V8):

* **Kopfleiste**: Datum, Phase, Kasse, Bestandswert, gebundenes Kapital, Kosten des Tages, Zahl der Langsteher.
* **Bestandsliste links**: jedes Fahrzeug mit Standzeit-Ampel (gruen bis 31 Tage, gelb, orange ab 56, rot ab 90 Tagen - die Schwellen stammen aus R1). Sortierbar nach Standzeit, Preis oder Ertrag.
* **Fahrzeugkarte rechts** (Klick auf die Liste oder auf das Auto im Hof): Masse, dann die ganze Rechnung - Einkauf, Reparatur, Aufbereitung, Verkaufspreis, **Rohertrag in Euro und Prozent**, danach Differenzbesteuerung, Standkosten und Gewaehrleistungsruecklage und **was wirklich uebrig bleibt**. Bei Langstehern steht der Hinweis dabei, dass die Standkosten die Marge aufgefressen haben.
* **Tagesabschluss (T)**: Bestand, Kosten je Tag, erwarteter Rohertrag gegen tatsaechlichen Deckungsbeitrag und die Zahl der Verkaeufe im Monat, die allein die Fixkosten deckt.

## Steuerung
| Eingabe | Wirkung |
|---|---|
| Klick auf ein Fahrzeug | auswaehlen, Kalkulation anzeigen |
| T | Tagesabschluss |
| B | Bestandsliste ein und aus |
| F1 F2 F3 | sortieren nach Standzeit, Preis, Ertrag |
| Maus ziehen | drehen |
| Mausrad | Abstand |
| W A S D | verschieben |
| 1 bis 5 | feste Blicke (Uebersicht, Ausstellung, Einzelfahrzeug, Werkstatt, Vogelperspektive) |
| M | Messleiste (10-Meter-Massstab) ein und aus |
| R | 5-Meter-Raster ein und aus |
| Z | Fahrzeuge nach Zustandsnote einfaerben (Pruefhilfe) |
| Leertaste | langsame Drehung |

## Daten
| Datei | Inhalt |
|---|---|
| `daten/hof.json` | Grundstueck, Stellplatztypen mit Massen, Reihen, Gebaeude, Werkstattplaetze, Einrichtung, Kamera |
| `daten/fahrzeuge_graubox.json` | Fahrzeugtypen mit echten Massen (Laenge, Breite, Hoehe, Radstand, Spurweite, Rad), Lackfarben, Zustandsoptik und der Bestand auf dem Hof |

`skripte/daten.gd` laedt beide Dateien beim Start und **prueft sie**: unbekannte Typen oder Farben,
doppelt belegte Plaetze, Fahrzeuge, die nicht auf ihren Stellplatz passen (Laenge und Tueroeffnung).
Fehler erscheinen in der Anzeige oben links und im Protokoll.

## Masse (Platzhalter, an deutsche Praxis angelehnt)
Stellplatz Standard 2,50 x 5,00 m, Ausstellung 2,75 x 5,50 m, Transporter 3,00 x 6,50 m,
Fahrgasse bei 90 Grad 6,00 m, Werkstattplatz 4,00 x 7,00 m, Werkstatthoehe 4,60 m wegen Hebebuehne.
Grundstueck 46 x 34 m = 1.564 m2. Diese Werte stehen in `daten/hof.json` und sind vor dem Bau
gegen die jeweilige Landesbauordnung zu pruefen.

## Fahrzeuge aus Daten
`skripte/karosserie.gd` baut aus einem Laengsprofil ein Mesh (Loft ueber Querschnitte), `skripte/fahrzeug_bauer.gd`
setzt daraus Karosserie, Fensterband, Schweller, Stossfaenger, Raeder (Position aus Radstand und Spurweite),
Leuchten und Kennzeichen zusammen. Die Bauform (`limousine`, `fliessheck`, `kombi`, `suv`, `kasten`, `coupe`,
`cabrio`) steuert das Profil. Zustand 1 bis 5 steuert Schmutz und Glanz sichtbar.

## Eigene Pruefung (ohne Godot-Editor)
Bilder aus der Szene erzeugen (virtueller Bildschirm, kein Fenster noetig):
```bash
xvfb-run -a -s "-screen 0 1600x900x24" godot --path Autohaus/godot --resolution 1600x900 \
  --rendering-driver opengl3 -- --screenshots /pfad/zum/ordner
```
Das macht fuenf Bilder und gibt am Ende `FERTIG Datenfehler=0 Fahrzeuge=25 Stellplaetze=37` aus.

## Web-Export
```bash
godot --headless --path Autohaus/godot --export-release "Web" ../web/index.html
cd Autohaus/web && python3 -m http.server 8088
```
Der Export landet in `Autohaus/web/` und ist **nicht eingecheckt** (38 MB WebAssembly).
Geprueft am 2026-11-27 mit Chromium und Playwright: laedt, rendert mit WebGL 2, Tastensteuerung
funktioniert, null Konsolenfehler.

## Rechenmodell (vorlaeufig)
`skripte/kalkulation.gd` bildet die Vorgabe V8 ab. Zwei Punkte sind dabei wichtig und wurden beim Bauen erst sichtbar:

1. **Die prozentuale Spanne faellt mit dem Preis.** Bei einem Auto fuer 2.000 Euro deckt eine Spanne von 10 Prozent nicht einmal die Standkosten; Haendler kalkulieren dort 40 bis 60 Prozent Aufschlag, bei teuren Fahrzeugen dagegen 8 bis 12. Massgeblich ist die absolute Marge.
2. **Standkosten haengen am Fahrzeugwert.** Die 25 Euro je Standtag aus R1 gelten fuer den Durchschnittswagen von rund 18.000 Euro. Hier aufgeteilt in 8 Euro fest plus 0,09 Prozent des Einkaufswerts je Tag - das trifft die Quelle bei 18.000 Euro und bleibt bei guenstigen Fahrzeugen plausibel.

Beides steht als Vorschlag in `daten/fahrzeuge_graubox.json` und gehoert als naechstes in Kapitel K1 geprueft.
Mit dem aktuellen Beispielbestand ergibt sich: 22 Fahrzeuge, 223.350 Euro Verkaufswert, 39.834 Euro Rohertrag,
davon 14.760 Euro Deckungsbeitrag, also 671 Euro je Fahrzeug - und damit 18,8 Verkaeufe im Monat, nur um die
Fixkosten von 12.600 Euro zu decken. Fuenf Fahrzeuge sind bereits im Minus, weil sie zu lange stehen.

## Stand und Grenzen
Es gibt noch keine Spiellogik: kein Handel, keine Kunden, keine Verhandlung, kein Zeitablauf.
Die Oberflaeche zeigt einen festen Spielstand aus der JSON. Die Fahrzeugdaten in `daten/fahrzeuge_graubox.json` sind Platzhalter und noch
**nicht** mit `Autohaus/daten/kanon.json` und dem Fahrzeugkatalog abgeglichen - das ist der naechste Schritt.
