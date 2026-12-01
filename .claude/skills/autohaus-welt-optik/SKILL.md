---
name: autohaus-welt-optik
description: 3D-Welt, Fahrzeugmodelle, Fahrverhalten, Verkehr, Gebäude, Licht, Shader, Ton und Leistung im Autohaus-Spiel (Godot, Blender). Benutzen bei "soll schöner aussehen", neuen Modellen, Region Grauthal, Fahrgefühl, Rucklern, Draw Calls oder Assets mit Lizenzfragen.
---

# Welt und Optik

Grundlage: `docs/kapitel/05-Kunst-und-Ton.md` (Stil „Modellhof“: stilisiert, weiche Kanten, warmes Abendlicht, kein Fotorealismus) und `04-Architektur.md` §10–11. Das Kapitel ist ein Vorschlag, V10 (offene Welt) geht vor.

| Thema | Dateien in `Autohaus/godot/` |
|---|---|
| Region, Karte, Orte | `szenen/welt.gd`, `skripte/welt_bauer.gd`, `../daten/weltkarte.json` |
| Straßen, Verkehr, Ampeln | `skripte/strassennetz.gd`, `verkehr_sim.gd`, `verkehr.gd` |
| Fahren, spürbare Mängel | `skripte/fahrbares_auto.gd`, `skripte/antrieb.gd`, `szenen/fahrtest.gd` |
| Spielfigur, Laufen | `skripte/spielfigur.gd`, `zu_fuss.gd`, `szenen/charakter.gd` |
| Fahrzeuge | `skripte/fahrzeug_modell.gd`, `karosserie.gd`, `fahrzeug_bauer.gd` |
| Hof | `szenen/hof.gd`, `skripte/hof_bauer.gd`, `daten/hof.json` |

## Arbeitsweise
1. **Vorher-Bild** machen (`pruefe.sh bilder`), ansehen, benennen, was genau stört. Höchstens drei Dinge je Durchgang.
2. Ändern. Inhalt der Welt gehört in `weltkarte.json`, nicht in den Code. 1 Einheit = 1 Meter.
3. **Nachher-Bild** aus demselben Blick, beide dem Nutzer zeigen. Reicht der Unterschied nicht auf den ersten Blick, ist er nicht fertig.
4. Messwerte vergleichen (`WELT-MESSUNG`).

Wirkung zuerst, in dieser Reihenfolge: Licht und Himmel, Silhouette der Autos, Materialien (Lack, Glas, Asphalt), Bodendetail, Vegetation, Kleinteile.

## Budget (Platzhalter, Kap. 05 §3)
Draw Calls höchstens 600, Szene höchstens 350.000 Dreiecke, Auto 1.500 / nah 6.000 / Leitmodell 12.000. Ziel 60 fps auf GTX 1060, 30 fps auf Steam Deck. Gemessen am 2026-11-30 auf dem Mac des Inhabers (1600×900): rund 660 Draw Calls an der Kreuzung, über dem Budget; 16,4 ms Bildzeit, vermutlich durch die 60-Hz-Anzeige begrenzt, also kein Leistungswert.
Mittel: Autos backen (`FahrzeugModell.backe`), Materialien teilen, MultiMesh für Bäume und Laternen, Sichtweiten, LOD. Lesbar auch im Compatibility-Renderer; Zustand über Shader statt Decals.

## Modelle
- Grundweg: Loft in `karosserie.gd` plus handgebaute Teile. Blender ist installiert (`/opt/homebrew/bin/blender`); Skripte mit `blender -b --python`, Export glTF, reale Maße, Ursprung am Boden in Fahrzeugmitte, Vorderseite prüfen.
- Keine gekauften Autopakete mit echten Marken, keine KI-Fahrzeuge, keine KI-Musik, -Stimmen oder -Porträts. KI-Kleinteile nur als Option mit Lizenz und `steam_ki_offenlegung`.
- Jedes fremde Asset **vor** dem Einbau in `daten/assets.json` (Quelle, Lizenz, Urheber), dann `python3 tools/validate_assets.py`. Kosten über 0 € nur mit Freigabe-Datum des Inhabers. Nichts aus anderen Spielen extrahieren.
- Wie Spieler und Verkehr dieselbe Regel sehen: Vorfahrt, Tempo und Orte sind Daten und Tests (`godot/tests/test_welt.gd`).

## Ton
Regeln und Quellen in Kap. 05 §10–11. Handlungsgeräusche zuerst: Schlüssel, Tür, Motor je Zustand, Unterschrift. Kein wichtiges Signal nur über Ton.
