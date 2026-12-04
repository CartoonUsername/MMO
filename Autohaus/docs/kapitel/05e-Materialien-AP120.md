# 05e · AP120 Sichtbarer Grafikdurchbruch: PBR-Materialien am Hof

Stand 2026-12-04. Auftrag des Inhabers „AP120 – Sichtbarer Grafikdurchbruch“ (AP119 war technisch erfolgreich, aber optisch kaum sichtbar). Alles hier ist **Vorschlag (Claude, autorisiert)**, außer wo „belegt“ oder „gemessen“ steht. Grundlage: `05c` (Phase A), `05d` (Bestand, Pipeline), Kap. 05 (Stil „Modellhof“).

## 1. Analyse (belegt)

**Neue Abnahmeansicht.** Die Welt-Kamera aus AP119 zeigte den Hof aus 40 m hinter einem Baum; Materialunterschiede waren darin nicht zu erkennen. Deshalb gibt es jetzt `hof.tscn -- --grafik-bilder <ordner> [--ohne-texturen]`: Hof im Endausbau, vier feste Kameras auf Augenhöhe (Hofboden, Werkstatt, Auto nah, Schauraum), Tag 15:00 und Abend 19:20, gleiche Auflösung 1600 × 900, Messzeile `GRAFIK-MESSUNG`. `--ohne-texturen` baut denselben Stand mit den alten Rechenmustern, so stammen Vorher und Nachher aus demselben Code.

**Größte Schwächen, nach Sichtbarkeit in diesen Kameras:**

| Schwäche | Befund | Ursache im Code |
|---|---|---|
| Boden ohne Oberfläche | Asphalt ist eine glatte dunkelgraue Fläche, das Pflaster ein Rechenraster ohne Tiefe | `hof_belag.gdshader`: nur Rauschen und Fugenlinien, keine Normalen |
| Gebäude ohne Material | Wände, Sockel und Tore sind Einfarbflächen | `hof_bauer.gd` `_box()` mit `StandardMaterial3D` ohne Textur |
| Zeichenaufrufe im Hof | Compatibility 7.363 an der Bodenkamera, 8.980 mit vielen Autos im Bild; Forward+ 2.185 (Budget 600) | Autos im Hof sind nicht gebacken (die Zustandsfarben-Ansicht Z braucht die Einzelteile), jedes Bauteil ein eigenes Mesh |
| Dreiecke | Hof 105.886 bis 489.450 je Kamera; Welt 11,27 Mio. (AP119) | Autos 17.786–20.660 Dreiecke nah (AP113), Welt ohne Sichtweiten |
| Vegetation | Kugelbüsche, Bäume aus Kugelkronen | Code-Formen, keine Blattkarten |
| Lack | Lack hat schon Klarlack, Flakes und Hof-ReflectionProbe (`autolack.gdshader`, AP69) | spiegelt mangels Umgebungsdetail wenig |

**Entscheidung:** Die Leistungswerte sind hoch, verhindern aber keine Materialarbeit: Texturen kosten keine Dreiecke und, als geteilte Materialien, keine zusätzlichen Zeichenaufrufe. Die sichtbarste Lücke ist das Fehlen jeder Oberfläche. Deshalb ist AP120 das Materialpaket; Leistung (Autos backen, LOD, Sichtweiten) folgt als AP123.

## 2. Umgesetzt: drei Änderungen

1. **Fototexturen für Asphalt und Pflaster** (`shader/hof_belag.gdshader`): Farb-, Normal- und Rauheitskarte aus der Weltposition, eine zweite gedrehte Lage gegen sichtbare Wiederholung, Ölflecken bleiben, Regen glättet die Normalen. Kopfsteinpflaster der Orte bleibt unverändert (es nutzt den Shader ohne Textur).
2. **Wände, Sockel und Tore mit PBR-Material** (`skripte/texturen.gd`, `hof_bauer.gd` `_wand()`): Putz für Büro, Verkaufsraum und Sockel, Trapezblech für die Werkstatthalle, profiliertes Blech für die Sektionaltore; triplanar in Weltlage, in der Hausfarbe aus `hof.json` getönt, je Farbe ein geteiltes Material.
3. **Werte als Daten** (`godot/daten/materialien.json`): Kachelmaß, gemessene Texturhelligkeit, Zielfarbe, Rauheitsbereich, Metallanteil, alles mit `_quelle`. Fehlt eine Textur, baut der Hof wie vorher.

## 3. Assets und Lizenz (belegt)

| Material | Quelle | Lizenz | Größe |
|---|---|---|---|
| Asphalt | ambientCG Asphalt031 | CC0 1.0 | 1024 × 1024, 3 Karten |
| Pflaster (Fischgrät) | ambientCG PavingStones081 | CC0 1.0 | 1024 × 1024, 3 Karten |
| Putz/Beton | ambientCG Concrete034 | CC0 1.0 | 1024 × 512, 3 Karten |
| Trapezblech | ambientCG CorrugatedSteel005 | CC0 1.0 | 1024 × 1024, 3 Karten |
| Torblech | ambientCG CorrugatedSteel009 | CC0 1.0 | 1024 × 512, 3 Karten |

Lizenz am 2026-12-04 auf ambientcg.com geprüft („CC0 Public Domain license“), Einträge `textur_*` in `daten/assets.json`, `validate_assets.py` 0 Fehler. Kosten 0 €. Dateien als JPG Qualität 90 neu gespeichert (Repo 3,5 MB statt 13 MB); Import in Godot VRAM-komprimiert (S3TC/BC, Normalen als Normal Map) mit Mipmaps. Ohne Import (frischer Klon) liest `Texturen.textur()` das JPG selbst.

Netz: Die Umgebung erlaubte ambientCG und Poly Haven nicht; die Hosts wurden mit Freigabe in der Umgebung ergänzt (`ambientcg.com`, `acg-download.struffelproductions.com`, `polyhaven.com`, `api.polyhaven.com`, `dl.polyhaven.org`).

## 4. Messung (gemessen, Container, Software-Rendering)

Gleiche Kamera, Uhrzeit, Grafikstufe und Auflösung (1600 × 900); Vorher = `--ohne-texturen` aus demselben Code.

| Kamera | Compatibility Zeichenaufrufe | Forward+ Zeichenaufrufe | Dreiecke | vorher → nachher |
|---|---|---|---|---|
| g1 Hofboden | 7.363 (abends 7.783) | 2.185 | 415.275 | gleich |
| g2 Werkstatt | 1.806 | 561 | 105.886 | gleich |
| g3 Auto nah | 3.357 (abends 4.910) | 982 | 218.940 | gleich |
| g4 Schauraum | 2.266 | 715 | 183.532 | gleich |

Bildzeiten: keine echte Hardware im Container (Software-Renderer), daher keine Aussage; Messung auf dem Mac steht aus. Texturspeicher: 15 Karten, zusammen rund 11 MB VRAM (S3TC/BC-Dateien in `.godot/imported`: Farbe 2,8 MB, Normalen 5,6 MB, Rauheit 2,8 MB), Repo 3,3 MB.

Bilder (links vorher, rechts nachher, Zeilen g1–g4): `docs/bilder/grafik/ap120-vorher-nachher-gl-tag.jpg`, `-gl-abend.jpg`, `-vk-tag.jpg`, `-vk-abend.jpg`.

Korrektur während der Arbeit: Der erste Nachher-Lauf war fast weiß, weil die Zielfarbe im Shader doppelt linearisiert wurde; der Farbfaktor wird seither in GDScript linear gerechnet (`Texturen.toenung`) und im Testbild geprüft (Asphalt 87 statt vorher 80 Grauwert, Pflaster 179 statt 152).

## 5. Ehrliche Bewertung

**Sichtbar besser:**
- Werkstatthalle: aus der glatten grauen Box wird eine Trapezblechhalle; die Tore haben ein Blechprofil statt nur gemalter Fugen. Das ist der deutlichste Unterschied in beiden Renderern.
- Pflaster: echter Fischgrätverband mit Fugen und Steinfarben statt eines gleichmäßigen Rechenrasters; nah (g3) klar erkennbar.
- Asphalt: heller und körnig statt glattem Dunkelgrau; nah sichtbar, aus 20 m kaum noch.

**Unverändert:** Autos (Form, Lack), Vegetation (Kugelbüsche und -kronen), Figuren, Zaun, Lichtmasten, Dach und Attika, Glasfront, Himmel und Licht. Die Zeichenaufrufe bleiben gleich hoch.

**Schwächen des Ergebnisses:**
- Putz an Büro und Schauraum ist in diesen Kameras kaum sichtbar (große, ruhige Textur, meist im Schatten).
- Die Normalkarten wirken im Compatibility-Renderer schwach; Fugen kommen vor allem aus der Farbkarte.
- Das Blech wirkt durch die Hausfarbe `#7a8292` bläulich und etwas fleckig (Flecken aus der Fototextur).
- Abends sinkt der Unterschied, weil der Boden dann fast nur Umgebungslicht bekommt.

**Was für einen echten Durchbruch noch fehlt:** Vegetation mit Blattkarten (AP122), Autos mit weniger Dreiecken und gebacken im Hof (AP123, gleichzeitig die Voraussetzung für mehr Details), Architekturdetails am Schauraum (Vordach, Fensterprofile, Attikablech), Lack- und Glasmaterial mit Umgebung, und eine Messung auf echter Hardware.

## 6. Tests (belegt)

`pruefe.sh voll`: 0 rot. Darin alle Datenprüfer, Golden und Replays byte-gleich, Godot-Kern 135/135, Python 1597 Tests OK.
