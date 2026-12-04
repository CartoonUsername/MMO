# Unreal Engine 5 auf dem Mac: Prüfung und Installationsanleitung (AP124)

Stand 2026-12-04. Vorschlag (Claude). **Nichts davon wurde ausgeführt.** Die Cloud-Sitzung hat keinen Zugriff auf den Mac (kein Rechner per Remote Control verbunden), deshalb sind Betriebssystem, Hardware, Speicher und GPU des Macs **nicht geprüft**. Installationen, Systemänderungen und große Downloads nur mit Zustimmung des Inhabers.

## 1. Mac selbst prüfen (Terminal, nur lesen, ändert nichts)
```bash
sw_vers
```
```bash
system_profiler SPHardwareDataType SPDisplaysDataType | grep -E "Model Name|Chip|Memory|Chipset Model|Metal|VRAM|Total Number of Cores"
```
```bash
df -h /
```
```bash
xcodebuild -version
```
Ergebnisse an Claude geben oder die Sitzung auf dem Mac starten (Claude-Desktop-App oder `claude remote-control` im Ordner `Autohaus-MMO`), dann prüft Claude selbst.

## 2. Offizielle Anforderungen (belegt nur aus Suchergebnis-Auszügen)
Die Epic-Dokumentationsseiten (dev.epicgames.com) sind im Container gesperrt; folgende Angaben stammen aus den Suchergebnis-Auszügen derselben Seiten und sind vor der Installation auf der Seite selbst nachzulesen:
- Aktuelle Version: **Unreal Engine 5.8** wird auf der macOS-Seite genannt; 5.7 erschien im November 2025.
- macOS für UE 5.8: **mindestens Sonoma 14.5, empfohlen Sequoia 15** (macOS-Anforderungsseite).
- Xcode: Die Seite warnt, **Xcode 26.4 ist nicht kompatibel**; passende Xcode-Version laut Tabelle der Seite wählen (Xcode ist nur für C++-Projekte nötig, ein reines Blueprint/Python-Projekt kommt ohne aus).
- Allgemein empfohlen: **32 GB RAM, 8 GB Grafikspeicher oder mehr** (Hardwareseite, Windows-orientiert). Apple Silicon teilt den Speicher zwischen CPU und GPU; mit 16 GB ist der Editor erfahrungsgemäß knapp (Vermutung, nicht belegt).
- Speicherplatz: **nicht belegt.** Der Epic Games Launcher zeigt die genaue Größe vor dem Download an; zusätzlich Platz für Projekt und abgeleitete Daten (Shader-Cache) einplanen. Vermutung: 60–100 GB frei halten.
- Lumen, Nanite, virtuelle Schattenkarten auf dem Mac: **nicht belegt**, auf der Seite nachlesen; davon hängt ab, ob der Vergleich auf dem Mac aussagekräftig ist.

Quellen: https://dev.epicgames.com/documentation/unreal-engine/macos-development-requirements-for-unreal-engine , https://dev.epicgames.com/documentation/unreal-engine/hardware-and-software-specifications-for-unreal-engine , https://www.unrealengine.com/news/unreal-engine-5-7-is-now-available

## 3. Ist die Installation sinnvoll? Entscheidungsregel
- **Ja**, wenn: macOS ≥ 14.5, Apple Silicon mit ≥ 32 GB gemeinsamem Speicher, ≥ 100 GB frei.
- **Eingeschränkt**, wenn 16 GB Speicher: Editor startet, Lumen-Szene vermutlich nur mit reduzierten Einstellungen; Messwerte dann nicht repräsentativ für Windows-PCs der Zielgruppe.
- **Nein**, wenn macOS < 14.5 oder < 60 GB frei. Alternative: Windows-PC mit NVIDIA-/AMD-GPU (Zielplattform Steam), dort ist Unreal ohnehin am besten unterstützt.

## 3a. Dein Gerät: MacBook Air M4, 24 GB (Angabe des Inhabers, 2026-12-04)

Noch zu prüfen auf dem Mac (Abschnitt 1): genaue macOS-Version (für UE 5.8 mindestens 14.5) und freier SSD-Speicher (mindestens 100 GB empfohlen). Bis dahin ist die Kompatibilität **offen**.

**Einschätzung (Vorschlag Claude, teils Vermutung):**
- **Speicher:** 24 GB werden zwischen CPU, GPU, macOS und Editor geteilt; Epic empfiehlt 32 GB RAM plus 8 GB Grafikspeicher. Der Editor läuft, aber Shader-Kompilierung, Lumen und große Texturen konkurrieren um denselben Speicher. Folge: Auslagern auf die SSD, Ruckler, lange Ladezeiten. Gegenmittel: Szene klein halten, 2k-Texturen, keine weiteren Programme offen, Speicherdruck in der Aktivitätsanzeige beobachten (gelb/rot = Messung ungültig).
- **Wärme:** Das MacBook Air hat keinen Lüfter. Unter Dauerlast (Shader-Kompilierung beim ersten Start, Lumen im Editor) taktet der Chip nach einigen Minuten herunter. Folge: Bildzeiten werden über die Zeit schlechter. Messregel: Gerät am Netzteil, auf harter Unterlage, 5 Minuten einschwingen, dann 60 s messen und den Wert nach 10 Minuten wiederholen; beide notieren. Godot unter denselben Bedingungen messen, sonst ist der Vergleich unfair.
- **Erster Start:** Unreal kompiliert beim ersten Öffnen Tausende Shader; das kann auf dem Air sehr lange dauern (Vermutung: deutlich über 30 Minuten). Nicht als Leistungswert werten.
- **Aussagekraft:** Ein Air M4 ist kein Zielsystem für Steam-Spieler (Ziel laut Kap. 05: GTX 1060 bis aktuelle Windows-GPUs, Steam Deck). Gute Werte auf dem Air sind ein gutes Zeichen, schlechte Werte heißen nicht, dass Unreal auf Windows-PCs schlecht läuft.

**Einstellungen für den kleinen Referenzprototyp (deine Vorgabe 6):**
| Bereich | Einstellung | Grund |
|---|---|---|
| Globale Beleuchtung | Lumen, **Software Ray Tracing** (Projekteinstellung „Support Hardware Ray Tracing“ aus) | Vorgabe; läuft ohne RT-Hardware |
| Reflexionen | Lumen, Qualität Standard | Lack- und Glasspiegelung sind der Kern des Vergleichs |
| Schatten | Virtual Shadow Maps nur, wenn auf dem Mac unterstützt; sonst klassische Shadow Maps | VSM ist kein Experiment, aber speicherhungrig |
| Nanite | aus für Vegetation (Nanite Foliage ist in 5.7 experimentell); für Gebäude und Auto aus, solange Mac-Unterstützung nicht belegt ist | keine experimentellen Funktionen |
| MegaLights | aus (Beta) | keine experimentellen Funktionen |
| Szene | dieselbe wie Godot: 1 Gebäude, 7 Autos, 2 Bäume, 24 Sträucher, 2k-HDRI | Vergleichbarkeit, Speicher schonen |
| Auflösung | 1600 × 900, Screen Percentage 100, TSR | wie Godot-Bilder |
| Skalierbarkeit | „Hoch“ statt „Episch“ für die Messung, „Episch“ nur für Standbilder | Wärme und Speicher |

Der Ablauf bleibt wie in Abschnitt 4–6. **Nichts wird ohne deine Zustimmung installiert oder geladen.**

## 4. Installationsweg (offiziell, nur nach Zustimmung)
1. Epic Games Launcher von https://www.unrealengine.com/download laden und installieren (kostenlos).
2. Mit Epic-Konto anmelden (Konto anlegen nur durch den Inhaber; Lizenz: kostenlos, 5 % Umsatzbeteiligung erst ab 1 Mio. US-Dollar Umsatz je Spiel).
3. Launcher › Unreal Engine › Bibliothek › „+“ › neueste 5.x wählen. Unter „Optionen“ abwählen, was nicht nötig ist (Zielplattformen iOS/Android, Debug-Symbole), das spart viele GB. Angezeigte Größe notieren.
4. Projekt anlegen: Games › Blank, Blueprint, „Starter Content“ aus, Ziel Desktop, Qualität Maximum. Speicherort außerhalb des Godot-Projekts, z. B. `~/Autohaus-Unreal/`. Das Godot-Projekt wird nicht angefasst.
5. Plugins aktivieren: „Python Editor Script Plugin“, „HDRI Backdrop“, „Interchange“ (Standard). Editor neu starten.

## 5. Referenzszene bauen
1. In Godot die Szene exportieren (ändert nichts am Spiel): `godot --path prototypen/grafik_referenz/godot -- --export-glb ../export/referenz_szene.glb` (vorher `bash prototypen/grafik_referenz/hole_assets.sh`).
2. In Unreal: Tools › Execute Python Script › `prototypen/grafik_referenz/unreal/baue_szene.py` (ungeprüft, siehe Kommentare).
3. Bilder kommen nach `prototypen/grafik_referenz/bilder_roh/unreal/`, gleiche Kameras und Auflösung wie Godot (`szene.json`).

## 6. Leistung messen (echte Hardware)
- Im Spielmodus (Play › Standalone), Fenster 1600 × 900, Konsole: `stat unit`, `stat gpu`, `stat rhi`. Werte nach 30 s Einschwingen notieren (Frame, Game, Draw, GPU in ms; Draw Calls, Dreiecke).
- Godot auf demselben Mac zum Vergleich: `godot --path prototypen/grafik_referenz/godot`, Debugger › Monitore (FPS, Zeichenaufrufe, Grafikspeicher); Vsync aus (`--disable-vsync`), sonst begrenzt die 60-Hz-Anzeige.
- Beide Werte mit Gerätename, macOS-Version und Einstellungen in `docs/kapitel/05f-Engine-Bewertung-AP124.md` §4 eintragen.
