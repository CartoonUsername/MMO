# Grafik-Referenz Godot ↔ Unreal (AP124)

Vorschlag (Claude). Zwei **getrennte** Referenzprototypen derselben Szene: modernes Autohaus mit Glasfassade, Vordach, Werkstatt, Parkplatz (Asphalt), Vorplatz (Pflaster), Bäumen und Sträuchern, drei Fahrzeugen, Tag und Abend. Das Spiel in `Autohaus/godot` wird nicht verändert und nicht benutzt.

| Teil | Ordner | Stand |
|---|---|---|
| A Godot 4.7.2 (Forward+) | `godot/` | gebaut, im Container gerendert (Software-Renderer) |
| B Unreal Engine 5.7+ | `unreal/` | Skript vorbereitet, **nie ausgeführt** (kein Unreal, keine GPU, Epic-Konto nötig) |

Gemeinsam: `szene.json` (vier Kameras, Tag/Abend, 1600 × 900), `hole_assets.sh` (CC0-Assets), `LIZENZEN.md`.

## Godot
```bash
bash hole_assets.sh
```
```bash
godot --headless --path godot --import
```
```bash
godot --path godot -- --bilder ../bilder_roh/godot --frames 12
```
Frei ansehen: `godot --path godot` (Tasten 1–4 Kamera, T Tag/Abend). `--stufe ohne_gi` schaltet SDFGI und SSIL ab.

## Unreal (auf dem Mac oder einem Windows-PC mit GPU)
1. Godot-Szene exportieren: `godot --path godot -- --export-glb ../export/referenz_szene.glb`
2. Unreal 5.7 oder neuer über den Epic Games Launcher installieren (kostenlos, Epic-Konto nötig), Projekt „Games › Blank“, Plugins „HDRI Backdrop“ und „Python Editor Script Plugin“ aktivieren.
3. `unreal/baue_szene.py` über *Tools › Execute Python Script* ausführen. Bilder landen in `bilder_roh/unreal/`.
4. Leistung im Spielmodus mit `stat unit` und `stat gpu` messen (nicht aus dem Editor-Screenshot).

Das Skript ist ungeprüft; die Sonnen-Gierachse und die Lichtstärken müssen beim ersten Lauf gegen das Godot-Bild abgeglichen werden (siehe Kommentare).
