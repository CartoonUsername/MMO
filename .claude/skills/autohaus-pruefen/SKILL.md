---
name: autohaus-pruefen
description: Das Autohaus-Spiel prüfen - Datenprüfer, Python-Tests, Godot-Kerntests, Replays, Bildlauf mit Screenshots. Benutzen vor jedem "fertig", vor jedem Commit, nach einem Pull und wenn ein Test oder der Start des Spiels fehlschlägt. Kennt die Abweichungen, die nur auf dem Mac auftreten.
---

# Prüfen

```bash
bash ~/Autohaus-MMO/.claude/skills/autohaus-pruefen/scripts/pruefe.sh schnell
```
| Stufe | Inhalt | Dauer |
|---|---|---|
| `schnell` | Datenprüfer, Datenkopie, Kernreinheit, Godot-Kerntests | unter 1 Minute |
| `voll` | dazu alle Python-Tests (1.458 am 2026-11-30) | rund 4 Minuten, im Hintergrund starten |
| `bilder [ordner]` | Bildlauf Spiel und Welt mit Grafik, Screenshots | rund 1 Minute, öffnet ein Fenster |
| `klick [tage]` | Klicklauf: spielt Tage, öffnet jedes Fenster, drückt zufällig (fester Seed) alle aktiven Knöpfe; rot bei Skriptfehler, Fenster größer als 1280×720, fehlendem Text, verletzter Invariante, abweichendem Laden. `KLICK-OHNE` ist nur ein Hinweis (Knopf ohne sichtbare Wirkung, oft ein Dialog) | 20 Tage rund 2 Minuten, 60 Tage rund 10, öffnet ein Fenster; unter Linux mit `xvfb-run` |

Danach die Bilder **ansehen** (Read), nicht nur die FERTIG-Zeile lesen: abgeschnittener Text, `[schluessel]` als fehlender Text, leere Flächen, Autos im Boden.

`bilder` sichert vorher den echten Spielstand des Inhabers und stellt ihn danach wieder her, weil schon das Laden das Manifest fortschreibt. Grafikläufe nie ohne diese Sicherung von Hand starten.

## Bekannte Abweichungen auf dem Mac (gemessen 2026-11-30, Stand 59366b5)
| Befund | Ursache | Umgang |
|---|---|---|
| `erzeuge_golden.py --pruefe`: `wirtschaft.json` veraltet | letzte Nachkommastelle (0,95 gegen 0,9500000000000001), 3 Werte | **Auf dem Mac nicht neu erzeugen.** Nur unter Linux |
| `erzeuge_replays.py --pruefe`: `hundert_tage_bot.json` veraltet | gleiche Ursache, 21 Werte | ebenso |
| dazu die zwei Python-Tests `test_golden_dateien_sind_aktuell`, `test_dateien_sind_aktuell` | gleiche Ursache | erwartet, aber im Bericht nennen |
| Godot `test_beschaedigter_stand_bietet_den_vorigen_an` | Test liest und schreibt ohne `seek` dazwischen; mit `seek(40)` vor `store_8` besteht er | Testfehler, Spielstand selbst in Ordnung |

Alles andere rot ist ein echter Fehler. Neue Replays, die nur auf dem Mac erzeugbar sind, einzeln übernehmen: nach `erzeuge_replays.py` mit `git diff --stat` prüfen und Änderungen an **anderen** Golden-/Replay-Dateien zurücknehmen. Sind diese Abweichungen behoben, Tabelle und `pruefe.sh` anpassen.

## Werkzeuge
- Godot liegt beim Inhaber in `~/Downloads/Godot.app` (4.7.2). Das Skript sucht wie `werkzeuge/mac_gemeinsam.sh`; eigener Pfad über `GODOT=...`.
- Einzelne Godot-Tests: `"$GODOT" --headless --path godot --script res://tests/laeufer.gd -- --nur verhandlung` (Teil des Datei- oder Klassennamens; „0 gelaufen“ heißt: nichts getroffen, nicht bestanden).
- „Identifier not declared“ nach einem Pull: `"$GODOT" --headless --path godot --import`.
- Der Mac hat kein `timeout` und kein `xvfb-run`. Systemweites Python ist 3.9.
- Einzelprüfer: `tools/validate_<bereich>.py`; vor Release mit `--streng`.

## Bericht
Zahlen nennen (gelaufen, bestanden, übersprungen), Abweichungen auflisten, Nichtgeprüftes benennen. Ein übersprungener Godot-Test (`GODOT` nicht gesetzt) ist nicht bestanden.
