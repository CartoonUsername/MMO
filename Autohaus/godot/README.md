# Autohaus - Grafik-Grundgeruest (Graubox)

Godot 4.5, alle Masse in Metern (1 Einheit = 1 Meter). Platzhalter-Optik, keine Kunst-Assets:
Hof und Fahrzeuge entstehen **zur Laufzeit aus JSON**, damit man an den Zahlen dreht und das
Ergebnis sofort sieht. Das ist der Zweck dieser Stufe - nicht Schoenheit, sondern Pruefbarkeit.

## Oeffnen
Projektordner `Autohaus/godot` in Godot 4.5 oeffnen (Projekt importieren). Beim ersten Start
importiert Godot das Symbol, danach startet `szenen/hof.tscn`.

## Steuerung
| Eingabe | Wirkung |
|---|---|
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

## Stand und Grenzen
Es gibt noch keine Spiellogik: keine Preise, kein Handel, keine Kunden, keine Oberflaeche ausser
der Messanzeige. Die Fahrzeugdaten in `daten/fahrzeuge_graubox.json` sind Platzhalter und noch
**nicht** mit `Autohaus/daten/kanon.json` und dem Fahrzeugkatalog abgeglichen - das ist der naechste Schritt.
