# 05d · Grafik-Grundlage: Bestand, Referenzszene, Asset-Pipeline

Stand 2026-12-03. Auftrag des Inhabers „Arbeitspaket 1 – Autohaus Graphics Foundation“ im Rahmen von V31. Alles hier ist **Vorschlag (Claude, autorisiert)**, außer wo „belegt“ steht. Grundlage: Phase-A-Analyse in `05c-Vertikalscheibe-Phase-A.md` (Bilder, Noten, Code-Fakten mit Datei:Zeile), Kap. 05 (Stil „Modellhof“, Budgets), `daten/assets.json`.

## 1. Was vorhanden ist (belegt)

| Bereich | Bestand | Wiederverwendbar? |
|---|---|---|
| Renderer | `project.godot:56`: Forward+ (Desktop), Compatibility (Mobile/Fallback); MSAA 2×, SMAA, Schattenatlas 8192, weiche Schatten Stufe 3, anisotrop 4× | ja, Grundlage |
| Licht | `skripte/licht.gd`: Himmel-Shader mit Wolken, AgX, Nebel, SSAO, Glow, Tageszeit 7–19 Uhr, Wetter; Grafikstufen in `einstellungen.gd` | ja; Umgebungslicht und Abendwerte waren die Schwachstelle (AP119 behebt sie) |
| Autos | 80 Baupläne, prozeduraler Loft (`karosserie.gd`, `fahrzeug_modell.gd`), Zustand per Shader (`autolack.gdshader`), Backen zu einem Mesh (`FahrzeugModell.backe`), Fernmodell | ja, bleiben eigene Modelle (Regel des Inhabers) |
| Hof | `hof_bauer.gd` + `godot/daten/hof.json`: Grundstück 46 × 34 m, Reihen, Stellplätze, drei Gebäude, Bau-Engine mit Ausbaustufen, ReflectionProbe | ja; Gebäude sind Einfarb-Quader |
| Welt | Region Grauthal mit 5 Orten, Straßen, Verkehr, 1.400 Bäume als MultiMesh, Nahgras, Fassaden-Shader mit Interior Mapping, Requisiten als MultiMesh | ja |
| Shader | 16 eigene (`godot/shader/`): Lack, Belag, Fassade, Dach, Boden, Gras, Wasser, Himmel, Figur, Requisit, Lichtkegel u. a. | ja; alle ohne Texturen |
| Texturen, Modelle von außen | **keine**: einzige Bilddatei `godot/icon.svg`, kein GLB/glTF, kein Blend | – |
| Figuren | Kastenfiguren aus Boxen und Kugeln, ohne Skelett | nur als LOD ab 40 m |
| Schrift | keine eingebunden, Godot-Standardschrift | – |
| Asset-Liste | `daten/assets.json`: 53 Einträge, 46 „geplant“, 1 „vorhanden“, 6 „option“ | Plan existiert, ist nicht umgesetzt |
| Werkzeuge | Godot 4.7.2 im Container; **Blender nur auf dem Mac** (`/opt/homebrew/bin/blender` laut Skill), im Container nicht installiert; lavapipe (Software-Vulkan) für Forward+-Bilder im Container | – |

## 2. Was verbessert werden muss, nach technischer Wichtigkeit

1. **Licht ohne Streulicht.** Schattenseiten, Figuren und Abendflächen werden schwarz, weil das Umgebungslicht eine feste Farbe war und die Belichtung fest. → **AP119 (dieses Paket)**.
2. **Dreiecke am Hof.** Messung im Container an der Hofkamera: **11,2 Mio. Dreiecke und 873 Zeichenaufrufe** (Budget Kap. 05: 350.000 Dreiecke, 600 Zeichenaufrufe). Hauptursache laut Phase A: Autos mit 17.786–20.660 Dreiecken, davon rund zwei Drittel unsichtbare Unterteilung in Stoßfänger-Kapseln und Radzylindern, dazu 1.400 Bäume ohne Sichtweite. → Paket 5 (Leistung), vor jedem neuen Modell. **Stand 2026-12-15 (AP126):** Median je Auto von 19.342 auf 9.550 Dreiecke gesenkt (min 8.762, max 10.868; Messung `autostudio.tscn -- --modelle`, 80 Modelle), indem Zylinder ohne Ringe und Kapseln mit 24 statt 64 Segmenten gebaut werden; Vorher-nachher-Bild `docs/bilder/grafik/ap126/vorher-nachher-studio.jpg` zeigt keinen sichtbaren Unterschied. Das Leitmodell-Budget (6.000 nah) ist damit **noch nicht** erreicht. **AP127:** Die 1.400 Bäume (1,58 Mio. Dreiecke, in jedem Bild samt Schattenläufen) liegen jetzt in 400-m-Kacheln mit Sichtweite 460 m plus Kachelrand. Messung Hofkamera (Forward+, lavapipe, `--bilder-nur scheibe`): **10.907.809 → 3.028.289 Dreiecke im Bild**, Zeichenaufrufe 916 → 908, Bildzeit in Software 2,16 → 1,34 s. Die Diagnose je Knoten gibt `--scheibe-liste 1` aus. Das Dreiecksbudget (350.000) ist weiter um das Neunfache überschritten; nächste Posten: Wartende (206.000), Nahgras (171.000), Radfahrer (106.000), Hügel (97.000). Die Zeichenaufrufe (Budget 600) bleiben über dem Budget. Bild: `docs/bilder/grafik/ap127/vorher-nachher-hof-tag.jpg`.
3. **Keine Materialtiefe.** Keine Texturen, keine Normal Maps; alles Einfarbe mit Ein-Oktaven-Rauschen. → Paket 2 (PBR triplanar, Normal Maps für Spaltmaße). Stand 2026-12-04: am Hof für Asphalt, Pflaster, Wände, Sockel und Tore umgesetzt (AP120, `05e-Materialien-AP120.md`).
4. **Hof-Gebäude sind Quader**, im Spiel steht zu Beginn nur das Büro; Schauraum und Werkstatt erscheinen erst über den Ausbau. → Referenzszene (§4) zeigt den Endausbau.
5. **Figuren ohne Skelett**, nah nicht vorzeigbar. → geriggte CC0-Figuren.
6. **Schrift im 3D-Raum und HUD ohne Gestaltung.** → Oberfläche.

## 3. Modelle: fehlt, selbst bauen, frei beziehen, Higgsfield

| Modell | Status | Weg | Begründung |
|---|---|---|---|
| Fünf Fahrzeugkategorien (Kleinwagen, Kombi, SUV, Transporter, Sportwagen) | vorhanden als Loft | **selbst** (Loft 2.0, Normal Map für Fugen, in Godot) | Autos bleiben eigene Modelle; keine Autopakete, keine KI-Fahrzeuge |
| Schauraum mit Glasfront, Werkstatthalle, Büro | Quader vorhanden | **selbst in Blender** (Wand- und Dachbaukasten, GLB) | Herzstück des Hofs; muss zur Bau-Engine passen (Teile je Ausbaustufe) |
| Hebebühne, Werkbank, Reifenmontiergerät, Diagnosewagen | fehlt | **selbst in Blender** | wenige, wiedererkennbare Formen; spielrelevant |
| Straßenabschnitt, Bordstein mit Fase, Gully, Markierungen | vorhanden als Band | **selbst** (Godot-Code, Trimsheet-Textur) | hängt am Straßennetz der Welt |
| Bäume, Hecken, Büsche | Kugelkronen | **frei**: Kenney Nature Kit (Eintrag `hof_baeume_hecken`, CC0 laut Eintrag) | Lizenz vor Einbau auf der Herstellerseite prüfen |
| Figuren mit Animationen | Kastenfiguren | **frei**: Kenney oder Quaternius (Eintrag `figur_kunde_grundkoerper`, CC0 laut Eintrag) | Lizenz vor Einbau prüfen |
| Stadtmöbel: Bank, Poller, Mülleimer, Laterne, Fahrradständer | teils als Code-Requisiten | **frei** (Kenney City Kit, Lizenz prüfen) oder selbst | einfache Formen |
| Materialien: Asphalt, Pflaster, Putz, Ziegel, Blech, Gras | fehlt | **frei**: ambientCG, Poly Haven (CC0 laut beiden Seiten, vor Einbau prüfen) | PBR-Sätze 1K, triplanar |
| Himmel-HDRI | eigener Himmel-Shader | Poly Haven (CC0, prüfen) als Option für Spiegelungen | Shader-Himmel bleibt für Tageszeit |
| Kleinteile: Kanister, Ölfass, Werkzeugkoffer, Kaffeemaschine, Reifenstapel | teils | **Higgsfield möglich** (Eintrag `requisiten_ki3d_option`) | nur nach Preisangabe und Ja des Inhabers; Eintrag in `steam_ki_offenlegung`; nie Autos, Figuren, Porträts |

**Higgsfield wurde nicht aufgerufen.** Kostenregel des Auftrags: keine kostenpflichtigen Konnektoren. Vor einem Einsatz zeige ich den Preis, warte auf das Ja und trage die Lizenz ein.

## 4. Referenzszene „Autohaus Dornegg, Endausbau“ (Plan)

Eigene Szene `szenen/referenz_hof.tscn`, die vorhandene Bauteile wiederverwendet, aber den **Endausbau** zeigt (HofBauer mit Ausbaustand null = Endzustand, `hof_bauer.gd:11`). Kein Spielsystem wird ersetzt.

| Bereich | Inhalt | Quelle |
|---|---|---|
| Verkaufsfläche | Schauraum mit Glasfront, zwei Ausstellungswagen, Innenlicht abends | HofBauer + neues Gebäude-GLB |
| Parkplatz | Ausstellung vorn (8), Bestand (20), Kunden (4) | `hof.json` |
| Fünf Fahrzeugkategorien | je ein Leitmodell Kleinwagen, Kombi, SUV, Transporter, Sportwagen, gebacken | Baupläne |
| Werkstatt | Halle mit zwei offenen Toren, Hebebühne, Werkbank, Reifenstapel | Blender-GLB |
| Straßenabschnitt | 60 m Straße mit Gehweg, Bordstein, Gully, Markierung | Code + Trimsheet |
| Vegetation, Möbel | Straßenbäume, Hecke, Bank, Poller, Laternen mit echtem Licht abends | CC0 + MultiMesh |
| Kameras | die fünf Abnahmekameras aus V31 | `--bilder-nur scheibe` |

Budget der Szene: ≤ 600 Zeichenaufrufe, ≤ 350.000 Dreiecke an der Hofkamera; Messung über `SCHEIBE-MESSUNG`.

## 5. Asset-Pipeline (Blender → GLB → Godot)

1. **Eintrag zuerst:** `daten/assets.json` (id, Herkunft, Lizenz mit Link zur Herstellerseite, Urheber, Kosten 0), dann `python3 tools/validate_assets.py`.
2. **Blender** (auf dem Mac): Skript unter `tools/blender/<asset>.py`, Aufruf `blender -b --python`. Maße in Metern, Ursprung am Boden mittig, Vorderseite +Z in Godot (Blender −Y), Fase 2–5 cm (Modellhof). Materialnamen nach Schema `m_<material>`; Texturen nicht eingebettet.
3. **Export** glTF 2.0 binär (`.glb`) nach `godot/modelle/<gruppe>/<asset>.glb`; Texturen 1K PNG nach `godot/texturen/<material>/` (albedo, normal, orm).
4. **Import in Godot 4.7:** Mesh-LOD automatisch (Importer „Generate LODs“), Schatten-Mesh, Lightmap-UV nur wenn LightmapGI genutzt wird; Materialien über `.tres` geteilt, damit gleiche Materialien einen Zeichenaufruf teilen.
5. **Instanzen:** gleiche Objekte ab 10 Stück als MultiMesh; `visibility_range_end` für jedes Kleinteil.
6. **Prüfen:** Vorher/Nachher aus derselben Kamera in beiden Renderern, `SCHEIBE-MESSUNG` gegen Budget.

## 6. Paket AP119 Licht (umgesetzt, siehe Kap. 06)

Drei Änderungen, Vorher/Nachher aus den Scheiben-Kameras in Compatibility und Forward+:
1. Umgebungslicht anteilig aus dem Himmel statt fester Farbe (`licht.gd`).
2. Tageszeitwerte nach Kap. 05 §4.2 aus `godot/daten/licht.json`: Sonne, Umgebung, Belichtung je Tageszeit, Nebel, Glow nur auf Leuchtendes.
3. SSIL (Streulicht im Bildraum) schon ab Grafikstufe „hoch“ in Forward+ (`einstellungen.gd`).

### 6.1 Ergebnis (belegt, 2026-12-03)

| Messung an der Hofkamera | Vorher | Nachher |
|---|---|---|
| Zeichenaufrufe | 921 | 921 |
| Dreiecke | 11.272.403 | 11.272.403 |
| Bildzeit Compatibility (Software, kein Leistungswert) | 1.433 ms | 1.446 ms |
| Bildzeit Forward+ über lavapipe (Software, kein Leistungswert) | 2.658 ms | 2.497 ms |

Sichtbar: Die Spielfigur im Schatten zeigt Gesicht und Jacke statt einer schwarzen Silhouette, und die Baumkronen haben am Abend Form (`docs/bilder/grafik/ap119-licht-vorher-nachher-gl.jpg`, `-vk.jpg`; links vorher, rechts nachher). Offen: Die Tagschatten und die Straße bleiben dunkel. Nicht geprüft: echte GPU und SDFGI.

Tests: `pruefe.sh voll` mit 0 rot, darunter 22 Datenprüfer, Golden und Replays byte-gleich, Godot-Kern 135/135 und Python 1597 OK. Es wurden keine Fremd-Assets eingebaut und kein bezahlter Dienst aufgerufen (0 €).
