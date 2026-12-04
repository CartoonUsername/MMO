# 05g Premium-Fahrzeug L1 (AP121)

Stand 2026-12-04. Alles hier ist **Vorschlag (Claude)**. Das Spiel wurde nicht geändert: Die 80 Modelle, `FahrzeugModell`, `FahrbaresAuto` und alle Replays bleiben, wie sie sind. Das neue Fahrzeug liegt nur im Grafik-Prototyp.

## 0. Kurzfassung
- **Gebaut:** eine Premium-Limousine „L1“ als eigenes GLB, erzeugt von einem Python-Generator. Sie hat eine erfundene Form, keine Marke und kein Vorbild-Modell.
- **Sichtbarer Fortschritt:** Proportionen, Radhäuser, Fugen, Spiegel, Griffe, Leuchten-Innenleben, Bremsen, Innenraum und metallischer Klarlack mit fünf Farben gehen deutlich über das bisherige Loft-Auto hinaus (Bilder in §4).
- **Ehrliches Urteil:** Ein guter Entwurf, aber noch kein Premium-Asset auf Hersteller- oder AAA-Niveau. Die Scheibenkanten sind nicht sauber, die Felgen wirken in der Nähe geschmolzen, und das Netz ist viel zu schwer fürs Spiel (938.752 Dreiecke statt höchstens 12.000 für ein Leitmodell, Kap. 05 §3). Für echte Premium-Qualität braucht es Handmodellierung in Blender (§6).

## 1. Bestand (geprüft)
- `daten/fahrzeuge.json` → `modelle`: 80 Einträge; 15 Grundtypen in `fahrzeuge_graubox.json`; Formwerte in `daten/kern/fahrzeug_formen.json`.
- Aufbau: `godot/skripte/fahrzeug_modell.gd` baut jedes Auto zur Laufzeit als Loft mit 40 Stützstellen und handgebauten Teilen. `baue(typ, lack, zustand, bauform, mit_raedern)` liefert die Karosserie, `rad(typ)` ein Rad mit der Achse entlang X, `rad_versatz(typ)` den Seitenversatz. Vorderseite −Z, Ursprung am Boden.
- `fahrbares_auto.gd` baut die Karosserie ohne Räder, dreht sie um 180° und hängt `rad()` an jedes `VehicleWheel3D`.
- Gemessen am Export (AP124): `obere_mittelklasse` hat 19.142 Dreiecke in 105 Teilen, `sportwagen_coupe` 18.838 in 99 Teilen.
- **Freie Modelle geprüft:**
  - Poly Haven (CC0) hat keine Autos.
  - Khronos „CarConcept“ (CC-BY 4.0) ist ein Konzept-Sportwagen, also keine Limousine.
  - Sketchfab und BlenderKit brauchen ein Konto, das nur der Inhaber anlegt.
  - Kaufpakete mit echten Marken sind verboten (V4, Kap. 05 §5).
  - Ergebnis: neu gebaut.

## 2. Was gebaut wurde
| Teil | Umsetzung |
|---|---|
| Karosserie | Implizite Flächen (Superellipsen-Unterbau mit Schulterkante und eingezogener Türfläche, weich verbundene Kabine, ausgeschnittene Radhäuser), Marching Cubes mit 9-mm-Raster, Vereinfachung, Taubin-Glättung |
| Fugen | 12-mm-Nuten an Haube, Türen, Schweller, Kofferraum und Stoßfängern |
| Scheiben, Rahmen | Klassifizierung je Dreieck, Grenzen zweimal fein unterteilt; Chrom-Zierleiste, schwarze B-Säule |
| Anbauteile | Spiegel mit Glas, Blinker und Fuß; bündige Griffe; Kennzeichen; Endrohre; Kühlergrill mit Rautenmuster |
| Leuchten | Streuscheiben, Reflektor, Tagfahrlicht-Band, zwei Projektoren; hinten Brems-, Blink-, Rückfahr- und Rücklicht-Segmente mit LED-Band; jede Funktion als eigenes Material |
| Räder | gedrehter Reifen mit Flanke, Rillen und Lamellen; Fünf-Doppelspeichen-Felge; gelochte Bremsscheibe; Sattel als eigener Knoten (dreht nicht mit) |
| Innenraum | Sitze, Rückbank, Armaturenbrett, Mittelkonsole, zwei Displays, Alu-Leiste, Lenkrad links |
| Materialien | 33 benannte Materialien, in Godot nach Namen durch PBR ersetzt (`fahrzeug_referenz.gd`): Lack mit Metallic, Klarlack und Flake-Normalkarte; Glas transparent; Gummi, Chrom, Leder und Leuchten mit Emission je Tageszeit |
| Lacke | tiefblau, silber, schwarz, perlweiß, rubinrot (`assets/premium/fahrzeug_szene.json`) |
| LOD | Lack in drei Stufen: LOD0 bis 25 m, LOD1 (40.000 Dreiecke) bis 70 m, LOD2 (9.000) darüber, über Sichtweiten; alle anderen Teile haben nur eine Stufe |
| Kollision | zwei Quader (Unterbau, Kabine) als StaticBody3D, wie im Spiel üblich |
| Maße | Länge 5,00 m, Breite 1,90 m, Höhe 1,47 m, Radstand 3,00 m, Spur 1,62 m, Rad-Ø 0,68 m (Werte und `_quelle` in `limousine_l1.json`) |
| Schnittstelle | `premium_fahrzeug.gd`: `baue(lack, mit_raedern)`, `rad()`, `rad_versatz()` mit denselben Konventionen wie `FahrzeugModell` |

Dateien:
- `prototypen/fahrzeug_premium/werkzeug/baue_limousine.py` (Generator; dauert fein rund 16 s, mit `--grob` schneller)
- `prototypen/grafik_referenz/godot/assets/premium/limousine_l1.glb` (16,7 MB) und `limousine_l1_rad.glb`
- `prototypen/grafik_referenz/godot/fahrzeug_referenz.gd` und `.tscn` (Szene mit acht Ansichten)
- `prototypen/grafik_referenz/godot/premium_fahrzeug.gd` (Schnittstelle)

Lizenz: eigene Arbeit, eingetragen in `daten/assets.json` als `fahrzeug_premium_limousine_l1` (`status: option`, `im_spiel: false`). Die Python-Werkzeuge numpy, scipy, scikit-image, trimesh, fast-simplification und pygltflib sind nur Entwicklungswerkzeuge, kommen nicht ins Spiel und stehen unter BSD- oder MIT-Lizenz.

## 3. Referenzszene
Gleiche Umgebung wie die AP124-Referenz (HDRI, Schauraum, Vegetation), Forward+ mit SDFGI, SSIL, SSAO, SSR, Nebel und AgX.

Ansichten:
- f1 Front
- f2 Heck
- f3 Seite
- f4 Dreiviertel
- f5 Lack nah
- f6 Felge nah
- f7 Innenraum

Jede Ansicht gibt es bei Tag und am Abend. Mit `--alt` steht an derselben Stelle die bisherige Spiel-Limousine (vorher), mit `--lack <name>` gilt eine andere Farbe.

```bash
godot --path prototypen/grafik_referenz/godot res://fahrzeug_referenz.tscn -- --bilder <ordner> [--alt] [--lack silber] [--frames 8]
```

## 4. Bilder und Messwerte
Bilder in `docs/bilder/grafik/ap121/`: `vorher-nachher-tag.jpg` und `vorher-nachher-abend.jpg` (links bisherige Spiel-Limousine, rechts L1, je sieben Ansichten), dazu `l1-tag-f4_dreiviertel.jpg` und `l1-abend-f4_dreiviertel.jpg` in voller Größe.

Bildlauf am 2026-12-04: Forward+ mit SDFGI, 8 Bilder Einschwingzeit, 1600 × 900, Software-Vulkan (llvmpipe), Lack tiefblau.

| Ansicht (Tag) | Draw Calls vorher → L1 | Dreiecke im Bild vorher → L1 |
|---|---|---|
| f1 Front | 103 → 158 | 4.293.336 → 3.904.620 |
| f3 Seite | 108 → 163 | 8.221.832 → 7.841.802 |
| f4 Dreiviertel | 113 → 168 | 4.349.443 → 3.961.785 |
| f7 Innenraum | 60 → 88 | 4.245.638 → 3.746.754 |

- Die Szene zählt Gebäude, Pflanzen und Schattenpässe mit. Dass L1 trotz des schwereren Netzes weniger Dreiecke im Bild hat, kann ich nicht sicher erklären. Vermutung: Die LOD-Sichtweiten des Lacks blenden in den Schattenpässen Stufen aus, und das alte Auto besteht aus 105 Teilen, die einzeln in die Schattenkaskaden fallen. Die Werte zeigen deshalb nur, dass L1 die Szene nicht sprengt; sie sind kein Beleg für Sparsamkeit.
- L1 kostet rund 55 Draw Calls mehr (33 Materialien, vier Räder mit drei Teilen, Sättel).
- Texturspeicher 923,6 MB (L1) gegenüber 926,3 MB; das Auto hat keine eigenen Texturen außer der Flake-Rauschkarte.
- Bildzeiten gibt es nur aus dem Software-Renderer (3,8–12,9 s je Bild) und als Leistungswert für echte Grafikkarten nicht (Kap. 05f).

**Was man sieht:**
- Auf Distanz (f3, f4) wirkt L1 deutlich moderner: flachere Kabine, Spiegel, Felgen mit roten Sätteln, Endrohre, Lichtband hinten, Innenraum durch die Scheiben.
- Am Abend leuchten Tagfahrlicht und Rückleuchten als Grafik statt als weiße Kästen.
- In der Nähe (f5, f6) zeigt L1 Beulen an Kotflügel und A-Säule, eine unsaubere Scheibenkante und geschmolzene Speichen.
- Das alte Auto ist dort glatter, aber flach und ohne Details.
- Innenraum: Das alte Auto hat keinen; die Kamera schaut dort auf das Dach.

**Schnittstellentest:** `prototypen/grafik_referenz/godot/tests/test_premium_fahrzeug.gd` (headless).
- Länge 5,019 m, Breite mit Spiegeln 2,30 m, Höhe 1,47 m, Unterkante 0,000 m, Mitte x 0,000.
- Vorderseite bei z = −2,29 (zeigt nach −Z), Räder vorhanden; ohne Räder bleibt kein Rad und kein Sattel übrig.
- Einzelrad: 0,26 m breit entlang X, 0,68 m Durchmesser.
- Ergebnis: 0 Fehler. Die eine Engine-Meldung „Parameter material is null“ kommt beim Freigeben vom Dummy-Renderer im Headless-Modus.

**Spiel unverändert geprüft:** `pruefe.sh voll` meldet 0 rot. Godot-Kern: 135 von 135 Tests bestanden; Python: 1.597 Tests OK; Golden-Dateien und Replays unverändert.

## 5. Ehrliche Bewertung
**Besser als vorher:**
- Silhouette: lange Haube, flache Kabine, Radhäuser, Schulterkante
- Licht und Spiegelung durch Klarlack
- echte Leuchten-Grafik am Tag und am Abend
- Räder mit Bremsen
- ein Innenraum, wo vorher keiner war

**Noch nicht gut:**
1. Scheibenkanten: Die Grenze entsteht durch Dreiecks-Klassifizierung, nicht durch eigene Geometrie; in der Nahansicht bleibt sie unruhig.
2. Felgen: Das Abstandsfeld der Speichen ist zu weich, in der Nähe wirken sie geschmolzen.
3. Lack: Nach der Glättung bleiben leichte Wellen; die Fugen sind teils als graue Striche sichtbar. Die Front wirkt rundlich, und die Windschutzscheibe ist am unteren Rand teils als Lack klassifiziert (Bild f1).
4. Gewicht: 938.752 Dreiecke (LOD0) und 16,7 MB. Das ist das 49-Fache des bisherigen Autos und das 78-Fache des Leitmodell-Budgets (12.000). Fürs Spiel nicht brauchbar ohne Retopologie oder Backen auf ein leichtes Netz mit Normalkarte.
5. Innenraum: Ohne GI-Vorschau ist er sehr dunkel; selbst mit SDFGI fehlt Detail (Nähte, Schalter).
6. Keine UV-Koordinaten: Der Lack nutzt triplanare Flakes; Decals, Zustandsshader (AP114) und Schmutzmasken des Spiels lassen sich so nicht direkt übernehmen.

**Leistung:** Nur Software-Rendering (llvmpipe) im Container gemessen; das ist kein Leistungswert für echte Grafikkarten. Bildzeiten werden deshalb nicht angegeben.

## 6. Was für echte Premium-Qualität fehlt (Aufwand, Schätzung)
| Schritt | Aufwand (Vermutung) | Wer |
|---|---|---|
| Karosserie in Blender per Subdivision-Modellierung nachbauen (L1 dient als Maß- und Formvorlage) | 30–60 h | Inhaber oder 3D-Künstler |
| UV, Backen auf 10.000–12.000 Dreiecke plus Normalkarte; LOD 1.500 und 6.000 | 8–15 h | dto. |
| Felge und Reifen sauber modellieren, Reifenflanke mit erfundener Beschriftung | 6–10 h | dto. |
| Innenraum-Texturen (Leder, Nähte, Schalter) | 10–20 h | dto. |
| Einbau als Leitmodell im Spiel (Schalter, neue Optikstufe, Tests) | 4–8 h | Claude |

Blender ist im Container nicht verfügbar, auf dem Mac des Inhabers laut Skill vorhanden (`/opt/homebrew/bin/blender`). Bezahlte Wege (gekaufte Modelle ohne Marke, Auftrag an einen 3D-Künstler) nur nach Freigabe.

Aufwand dieses Pakets bisher: rund 6 Stunden Generator, Szene und Iteration (12 Vorschau-Durchgänge).

## 7. Nächster Schritt (Vorschlag Claude)
L1 nicht ins Spiel übernehmen. Als Vorlage für ein in Blender gebautes Leitmodell nutzen (§6), oder den Generator um echte Scheibengeometrie und ein leichtes Spielnetz erweitern (Schätzung 6–10 h, Ergebnis unsicher). Entscheidung beim Inhaber.
