# 05e · AP120 Sichtbarer Grafikdurchbruch: PBR-Materialien am Hof

Stand 2026-12-04. Auftrag des Inhabers „AP120 – Sichtbarer Grafikdurchbruch“ (AP119 war technisch erfolgreich, aber optisch kaum sichtbar). Alles hier ist **Vorschlag (Claude, autorisiert)**, außer wo „belegt“ oder „gemessen“ steht. Grundlage: `05c` (Phase A), `05d` (Bestand, Pipeline), Kap. 05 (Stil „Modellhof“).

## 1. Analyse (belegt)

**Neue Abnahmeansicht.** Die Welt-Kamera aus AP119 zeigte den Hof aus 40 m hinter einem Baum; Materialunterschiede waren darin nicht zu erkennen. Deshalb gibt es jetzt `hof.tscn -- --grafik-bilder <ordner> [--ohne-texturen]`: Hof im Endausbau, vier feste Kameras auf Augenhöhe (Hofboden, Werkstatt, Auto nah, Schauraum), Tag 15:00 und Abend 19:20, gleiche Auflösung 1600 × 900, Messzeile `GRAFIK-MESSUNG`. `--ohne-texturen` baut denselben Stand mit den alten Rechenmustern, so stammen Vorher und Nachher aus demselben Code.

**Größte Schwächen, nach Sichtbarkeit in diesen Kameras:**

| Schwäche | Befund | Ursache im Code |
|---|---|---|
| Boden ohne Oberfläche | Asphalt ist eine glatte dunkelgraue Fläche, das Pflaster ein Rechenraster ohne Tiefe | `hof_belag.gdshader`: nur Rauschen und Fugenlinien, keine Normalen |
| Gebäude ohne Material | Wände, Sockel und Tore sind Einfarbflächen | `hof_bauer.gd` `_box()` mit `StandardMaterial3D` ohne Textur |
| Zeichenaufrufe im Hof | 7.363 an der Bodenkamera, 8.980 mit vielen Autos im Bild (Budget 600) | Autos im Hof sind nicht gebacken (die Zustandsfarben-Ansicht Z braucht die Einzelteile), jedes Bauteil ein eigenes Mesh |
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
| Trapezblech | ambientCG CorrugatedSteel005 | CC0 1.0 | 1024 × 1024, 3 Karten (+ Metallkarte, ungenutzt) |
| Torblech | ambientCG CorrugatedSteel009 | CC0 1.0 | 1024 × 512, 3 Karten (+ Metallkarte, ungenutzt) |

Lizenz am 2026-12-04 auf ambientcg.com geprüft („CC0 Public Domain license“), Einträge `textur_*` in `daten/assets.json`, `validate_assets.py` 0 Fehler. Kosten 0 €. Dateien als JPG Qualität 90 neu gespeichert (Repo 3,5 MB statt 13 MB); Import in Godot VRAM-komprimiert (S3TC/BC, Normalen als Normal Map) mit Mipmaps. Ohne Import (frischer Klon) liest `Texturen.textur()` das JPG selbst.

Netz: Die Umgebung erlaubte ambientCG und Poly Haven nicht; die Hosts wurden mit Freigabe in der Umgebung ergänzt (`ambientcg.com`, `acg-download.struffelproductions.com`, `polyhaven.com`, `api.polyhaven.com`, `dl.polyhaven.org`).
