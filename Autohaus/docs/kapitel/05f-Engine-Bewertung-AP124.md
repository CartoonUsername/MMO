# 05f · AP124 Engine-Bewertung: Godot 4.7 oder Unreal Engine 5

Stand 2026-12-04. Auftrag des Inhabers: „Next-Gen Graphics Engine Evaluation“, Ziel eine Grafik auf oder über dem Niveau von Forza Horizon 5, soweit realistisch. Alles hier ist **Vorschlag (Claude, autorisiert)**; „gemessen“ heißt im Container gemessen, „belegt“ heißt im Code oder in einer Quelle nachgeprüft. **Es wurde nichts migriert und kein Spielsystem verändert.**

## 0. Kurzfassung

- **Empfehlung: bei Godot bleiben**, und Grafikarbeit ab jetzt in Assets statt in Code-Geometrie stecken. Unreal erst wieder prüfen, wenn ein Messlauf auf echter Hardware (Abschnitt 6) zeigt, dass Godot das Bild der Referenzszene nicht in 60 fps auf der Zielhardware schafft.
- **Größter Befund:** Der Abstand zu „hochwertig“ liegt heute fast vollständig an den **Assets**, nicht an der Engine. Alle Autos, Gebäude, Bäume und Figuren des Spiels sind aus Code erzeugte Grundformen. Dieselbe Godot-Version zeigt mit CC0-Modellen, HDRI-Himmel und Godots eigenem SDFGI sofort ein deutlich besseres Bild (Abschnitt 4).
- **Was Unreal wirklich besser kann** (Lumen, Nanite, virtuelle Schattenkarten, Nanite-Vegetation, Substrate-Lack): das gilt für die Spitze, also Bilder auf Forza-Niveau. Diese Spitze braucht aber auch Forza-Assets: Fahrzeugmodelle mit 100.000+ Dreiecken je Auto, die wir weder haben noch kaufen dürfen (V4, keine KI-Fahrzeuge).
- **Ein Wechsel kostet** rund 30.000 Zeilen GDScript (Kern-Spiegel, Oberfläche, Welt) neu in C++/Blueprints, und er gefährdet die Prüfkette Python-Referenz → Godot-Spiegel → Replays.
- **Unreal-Prototyp B ist nicht gerendert.** Im Container gibt es weder Unreal noch eine GPU, und der Download braucht ein Epic-Konto. Das Skript liegt bereit und ist ungeprüft.

## 1. Bestandsaufnahme (belegt)

### 1.1 Architektur
| Teil | Umfang | Engine-gebunden? |
|---|---|---|
| Python-Referenz der Regeln (`tools/`) | 65 Dateien, 42.124 Zeilen | nein |
| Spieldaten (`daten/*.json`, Kanon, Drehbuch) | 25 Dateien | nein |
| Godot-Kern (Regel-Spiegel, `godot/kern/`) | 14 Dateien, 7.857 Zeilen | ja, GDScript, aber reine Logik ohne Node |
| Darstellung, Welt, Oberfläche (`skripte/`, `szenen/`, `dienste/`) | 75 Dateien, 21.911 Zeilen | ja, vollständig |
| Godot-Tests | 12 Dateien, 2.678 Zeilen | ja |
| Shader | 16 `.gdshader` | ja |
| Blender-Dateien, glTF-Modelle | **keine** | – |
| Fremde Texturen | 5 ambientCG-Sätze (AP120) | nein |

### 1.2 Fahrzeuge
- 15 Fahrzeugtypen in `fahrzeuge_graubox.json`, alle aus `fahrzeug_modell.gd` (1.163 Zeilen): Karosserie als Loft aus Querschnitten, Anbauteile als Boxen, Zylinder und Kapseln.
- Gemessen beim Export für AP124: Coupé 18.838 Dreiecke in 99 Einzel-Meshes und 11 Materialien, Limousine 19.142 Dreiecke in 105 Meshes. Viele Dreiecke stecken in runden Kleinteilen, nicht in der Silhouette; die Silhouette bleibt grob (Bild k2).
- Lack: eigener Shader mit Klarlack und Flakes (`autolack.gdshader`), technisch ordentlich.

### 1.3 Gebäude und Umgebung
- Gebäude sind Boxen mit Fassaden-Shader (`fassade.gdshader`), seit AP120 am Hof mit Fototexturen.
- Bäume sind Kugelkronen, Büsche Kugeln, Figuren Boxen (Kap. 05c).
- Himmel ist ein eigener Shader (`himmel.gdshader`), kein HDRI.

### 1.4 Licht und Rendering
- Forward+ und Compatibility werden beide unterstützt (Compatibility für schwache Rechner).
- AP119: Licht aus `licht.json`, SDFGI/SSIL ab Stufe „hoch“, Belichtung je Tageszeit.

### 1.5 Leistung (gemessen, AP119/AP120, Software-Renderer)
| Szene | Zeichenaufrufe | Dreiecke |
|---|---|---|
| Welt, Übersicht (AP119) | 921 | 11.272.403 |
| Hof, Bodenkamera, Compatibility | 7.363 | 415.275 |
| Hof, Bodenkamera, Forward+ | 2.185 | 415.275 |
Budget laut Kap. 05: 600 Zeichenaufrufe, 350.000 Dreiecke. Ursachen: ungebackene Autos im Hof (die Zustandsansicht braucht die Einzelteile), Welt ohne Sichtweiten und LOD. Bildzeiten auf echter Hardware gibt es nur eine alte Messung vom Mac (16,4 ms, durch die 60-Hz-Anzeige begrenzt).

### 1.6 Spielsysteme
Regelkern mit Python-Referenz und Godot-Spiegel, Golden-Dateien und Replays, die byte-gleich bleiben müssen; Verhandlung, Inspektion, Werkstatt, Börse, Quests, Drehbuch, Erfolge, befahrbare Region mit Verkehr. Diese Prüfkette ist der wertvollste Teil des Projekts.

### 1.7 Ehrliches Zwischenfazit
Die Engine war bisher nicht der Engpass. Engpässe sind: keine echten 3D-Modelle, kein HDRI-Licht, zu viele Einzelteile je Auto, keine Sichtweiten. Jedes dieser Probleme hätte man in Unreal genauso.

## 2. Godot 4.7 und Unreal Engine 5 im Vergleich, für dieses Spiel

Quellen: Unreal-5.7-Versionshinweise und Ankündigung (Nanite Foliage experimentell, MegaLights Beta), Epic-Lizenz (5 % ab 1 Mio. US-Dollar Umsatz je Titel), Epic-Hardwareseiten (empfohlen 32 GB RAM, 8 GB Grafikspeicher); Godot-Doku zu SDFGI („einer der anspruchsvollsten GI-Wege in Godot“, nur Forward+), Godot-4.6-Hinweise (neues SSR). Links in Abschnitt 9.

| # | Bereich | Godot 4.7 | Unreal 5 | Für Autohaus |
|---|---|---|---|---|
| 1 | Fahrzeuge, PBR | Standard-PBR mit Klarlack, Anisotropie, eigene Shader möglich (haben wir) | Substrate-Materialien, mehrschichtiger Lack, Nanite für sehr dichte Modelle | Unreal besser an der Spitze; Engpass sind bei uns die Modelle, nicht das Material |
| 2 | Lack und Glas | Spiegelung über SSR (seit 4.6 stabiler), ReflectionProbe, Himmel; durchsichtige Flächen bekommen kein SSR | Lumen-Reflexionen inkl. Glas, optional Hardware-Raytracing | Unreal klar besser bei Lack, der die Umgebung spiegelt; für ein Autohaus wichtig |
| 3 | Licht, GI | SDFGI (dynamisch, teuer, Lichtlecks), VoxelGI, LightmapGI (gebacken) | Lumen (dynamisch, ausgereift), MegaLights für viele Schattenlichter | Unreal klar besser, vor allem innen im Schauraum und abends mit vielen Lampen |
| 4 | Schatten, AO | Kaskaden-Schatten, SSAO, SSIL | virtuelle Schattenkarten, Lumen-AO | Unreal besser bei Detailschatten; Godot reicht für Mittelklasse |
| 5 | Vegetation | MultiMesh, eigene Wind-Shader, keine Nanite-Vegetation | Nanite Foliage (5.7 experimentell), PCG, Procedural Vegetation Editor | Unreal deutlich besser für dichte Vegetation; für einen Hof mit Bäumen reicht Godot |
| 6 | Gebäude | Code oder glTF; kein Nanite, LOD per Hand oder Import | Nanite, Modeling-Tools im Editor | Unreal bequemer; unsere Gebäude sind einfach genug für beide |
| 7 | Straßen, Oberflächen | Decals, Triplanar, eigene Shader (haben wir) | Decals, Runtime Virtual Texturing, Landscape-Layer | Unreal besser für große Straßennetze mit Übergängen |
| 8 | Figuren, Animation | AnimationTree, Retargeting, kein MetaHuman | Control Rig, Motion Matching, MetaHuman | Unreal deutlich besser; Figuren sind bei uns Nebensache (V26) |
| 9 | Leistung | Leicht, läuft auf schwachen Rechnern und Steam Deck; Compatibility-Renderer | Lumen/Nanite brauchen neuere GPUs; skalierbar, aber hohe Grundlast | Godot besser für breite Zielgruppe (GTX 1060, Steam Deck laut Kap. 05) |
| 10 | Produktionsaufwand | Kleines Werkzeug, schneller Start, Code-zentriert | Mächtiger Editor, aber Inhalte ohne Artists schwer zu füllen | Qualität kommt in beiden aus Assets; Unreal belohnt große Asset-Bibliotheken |
| 11 | Asset-Import | glTF erstklassig, FBX über ufbx | FBX, glTF, USD; Fab-Marktplatz (viele kostenlose, nicht alle CC0) | ähnlich; Fab erleichtert Beschaffung, Lizenz je Asset prüfen |
| 12 | Kleines Team | GDScript, Daten und Regeln bleiben wie sie sind, MIT-Lizenz | C++ und Blueprints, Projekte 50–100 GB, Kompilierzeiten, 5 % ab 1 Mio. US-Dollar | Godot klar besser für ein Ein-Personen-Projekt mit KI-Hilfe |

**Ehrliche Einordnung:** In den Punkten 2, 3, 5 und 8 ist Unreal technisch klar überlegen, und Forza-Niveau ist mit Godot nicht erreichbar. Das liegt aber nicht nur an der Engine: Forza Horizon 5 hat ein großes Studio, gescannte Fahrzeugmodelle und Fotogrammetrie hinter sich. Das realistische Ziel für uns ist „hochwertig stilisiert bis halbrealistisch“; dafür reicht Godot, wenn die Assets stimmen.

## 3. Referenzprototypen

Ordner `prototypen/grafik_referenz/` (README dort). Beide Fassungen nutzen dieselbe Szenenbeschreibung `szene.json` (vier Kameras, Tag 15 Uhr mit HDRI `kloofendal_48d_partly_cloudy_puresky`, Abend mit `industrial_sunset_02_puresky`, 1600 × 900) und dieselben Assets (Lizenzen in `LIZENZEN.md`, Einträge `referenz_*` in `daten/assets.json`, alle CC0, 0 €).

**Szene:** Schauraum 24 × 10 m mit Glasfassade (Pfosten alle 2 m), Vordach 3,5 m mit Aluminium-Attika und Stützen, Sichtbeton, polierter Boden innen, Akzentwand, Empfang, Lichtbänder; Werkstatthalle mit Trapezblech und Sektionaltoren; Parkplatz aus Asphalt mit Markierung, Vorplatz aus Fischgrätpflaster, Bordstein; zwei Jacaranda-Bäume und 24 Sträucher (Poly Haven), Kübelpflanzen; Pylon ohne Markennamen; drei Laternen; sieben Fahrzeuge aus dem Spiel (Coupé und Limousine, exportiert mit `FahrzeugModell.baue`, Lack als Klarlack-PBR neu zugewiesen).

**A · Godot 4.7.2, Forward+:** gebaut und gerendert. HDRI als Himmel und Umgebungslicht, SDFGI mit Verdeckung, SSIL, SSAO, SSR, volumetrischer Nebel, AgX-Tonemapping, 4-Kaskaden-Sonnenschatten 8192 px, MSAA 2×, Downlights und Innenlicht am Abend. Code: `godot/referenz.gd` (rund 450 Zeilen).

**B · Unreal Engine 5:** vorbereitet, **nicht ausgeführt**. `unreal/baue_szene.py` importiert die aus Godot exportierte Szene als glTF (gleiche Geometrie, Texturen, Pflanzen, Fahrzeuge, Kameras), setzt HDRI Backdrop, Lumen-GI und -Reflexionen, feste Belichtung und macht dieselben acht Bilder. Gründe, warum es hier nicht lief: kein Unreal im Container, keine GPU (Lumen und Nanite brauchen eine), Download nur mit Epic-Konto (Konten legt nur der Inhaber an). Das Skript ist ungeprüft; Sonnenrichtung und Lichtstärken müssen beim ersten Lauf abgeglichen werden.

## 5. Entscheidungsvorlage

**1. Welche Engine ermöglicht unser Qualitätsziel besser?**
Unreal, wenn das Ziel wirklich Forza-Niveau ist: Lumen, virtuelle Schattenkarten, Lumen-Reflexionen im Lack und Nanite-Vegetation sind Godot heute voraus (Abschnitt 2). Für „hochwertig, glaubwürdig, stimmungsvoll“ reicht Godot: die Referenzszene A zeigt mit CC0-Assets und Godot-Bordmitteln einen großen Sprung gegenüber dem Spiel (Abschnitt 4). Was Godot sichtbar fehlt: Spiegelungen auf und durch Glas, lecksicheres Innenlicht, sehr dichte Vegetation.

**2. Welche Engine ist mit unserem Budget realistischer?**
Godot. Beide Engines sind für uns kostenlos (Unreal erst 5 % ab 1 Mio. US-Dollar Umsatz je Titel). Die echten Kosten sind Assets und Zeit: Unreals Spitzenbild verlangt Spitzen-Assets (Fahrzeuge mit sehr vielen Details, gescannte Oberflächen), die wir weder kaufen noch mit KI erzeugen dürfen (V4, Leitplanken). Ohne solche Assets sieht ein Unreal-Spiel nicht automatisch besser aus.

**3. Welche Engine erlaubt effizientere Entwicklung?**
Godot. Das Projekt ist code- und datengetrieben (rund 30.000 Zeilen GDScript plus 42.000 Zeilen Python-Referenz), Tests laufen ohne GPU im Container und auf dem Mac, Projektgröße wenige hundert MB. Unreal bedeutet C++/Blueprints, Projekte mit 50–100 GB, lange Kompilierzeiten und eine Engine, die sich im Container nicht testen lässt.

**4. Wie viel bestehender Code wäre betroffen?**
| Teil | Zeilen | Bei Wechsel |
|---|---|---|
| Python-Referenz, Daten, Kanon, Drehbuch, Replays (Python-Seite) | 42.124 + 25 JSON-Dateien | bleibt |
| Godot-Kern (Regel-Spiegel) | 7.857 | neu in C++, Replays neu verdrahten |
| Darstellung, Welt, Oberfläche | 21.911 | komplett neu (UMG, Actor, Blueprints) |
| Godot-Tests | 2.678 | neu |
| Shader | 16 | neu als Materialgraphen |
Rund **32.400 Zeilen (gut 40 % des Codes)** müssten neu geschrieben werden, darunter alle Fenster, die befahrbare Region und der Verkehr. Grobe Schätzung (Vermutung): mehrere Monate Arbeit, bevor das Spiel wieder den heutigen Stand erreicht.

**5. Welche Risiken entstehen?**
- Wechsel: Monate ohne spielbaren Fortschritt; Bruch der Prüfkette (Python ↔ Spiegel ↔ Replays byte-gleich); Hardwarehürde für Spieler (Lumen/Nanite auf GTX 1060 und Steam Deck nur stark reduziert); Mac-Entwicklung mit Einschränkungen; Arbeit, die Claude im Container nicht prüfen kann.
- Bleiben: Godot erreicht die Spitze nicht; SDFGI ist teuer und leckt; Glas ohne Bildschirmraum-Spiegelung; Risiko, dass wir an Godot-Grenzen stoßen, wenn das Ziel doch Fotorealismus bleibt.

**6. Wie bleiben die Spielsysteme erhalten?**
Bei Godot: unverändert. Bei einem späteren Wechsel: Python-Referenz und JSON-Daten bleiben die Wahrheit; der Godot-Kern ist reine Logik ohne Node und lässt sich Zeile für Zeile nach C++ spiegeln; die Replays prüfen dann den C++-Spiegel genauso wie heute den GDScript-Spiegel. Zwischenweg ohne Wechsel des ganzen Spiels gibt es nicht sinnvoll: zwei Engines parallel verdoppeln die Darstellung.

**7. Konkrete nächste Schritte (Vorschlag Claude)**
1. **Inhaber:** Referenzszene A auf dem Mac starten (`README.md`), Bildzeiten mit 1600 × 900 messen: `godot --path prototypen/grafik_referenz/godot` und F3/Monitor, oder `--bilder` mit Zeitmessung. Erst damit gibt es echte Leistungszahlen.
2. **Optional, nur Inhaber:** Unreal 5.7 über den Epic Games Launcher installieren (kostenlos, Epic-Konto) und `unreal/baue_szene.py` laufen lassen. Dann gibt es einen echten Bildvergleich; ich werte die Bilder aus.
3. **Unabhängig von der Engine, sofort sinnvoll:** Fahrzeugmodelle als echte 3D-Assets (Blender auf dem Mac, eigene Formen, glTF) statt Code-Loft; das ist der größte sichtbare Hebel und in beiden Engines nötig.
4. Die Bausteine aus Szene A ins Spiel übernehmen, je Paket höchstens drei Änderungen: HDRI-Himmel und -Umgebungslicht, Poly-Haven-Bäume und -Sträucher mit Sichtweiten, Glasfassade mit Pfosten am Schauraum.
5. AP123 Leistung (Autos backen, LOD, Sichtweiten) bleibt Voraussetzung für mehr Details.

## 6. Empfehlung

**Bei Godot bleiben; keine Migration.** Begründung in einem Satz: Unser sichtbarer Rückstand kommt von Code-Geometrie statt echten Assets, ein Wechsel würde gut 40 % des Codes kosten und das Asset-Problem nicht lösen. Neu bewerten, wenn (a) echte Fahrzeugmodelle vorliegen und (b) der Mac-Lauf zeigt, dass Godot die Referenzszene nicht flüssig darstellt, oder (c) der Unreal-Lauf der Szene B einen Unterschied zeigt, den der Inhaber für das Spiel unverzichtbar findet.

## 9. Quellen
- Unreal Engine 5.7 Versionshinweise: https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-7-release-notes
- Unreal Engine 5.7 Ankündigung: https://www.unrealengine.com/news/unreal-engine-5-7-is-now-available
- Unreal-Lizenz und Royalty: https://www.unrealengine.com/en-US/license , https://www.unrealengine.com/en-US/eula
- Unreal Hardware: https://dev.epicgames.com/documentation/unreal-engine/hardware-and-software-specifications-for-unreal-engine , macOS: https://dev.epicgames.com/documentation/unreal-engine/macos-development-requirements-for-unreal-engine
- Godot SDFGI: https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_sdfgi.html
- Godot 4.6: https://godotengine.org/releases/4.6/
- Poly Haven Lizenz: https://polyhaven.com/license ; ambientCG: https://ambientcg.com
