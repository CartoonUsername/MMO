---
name: autohaus-regelkern
description: Spielregeln im Autohaus-Regelkern ändern oder neu bauen (Kauf, Prüfung, Werkstatt, Verkauf, Verhandlung, Zeit, Geld, Zufall, Spielstand, Replays). Benutzen, sobald sich ändert, was das Spiel rechnet oder erlaubt – auch wenn der Nutzer nur "neue Funktion" oder "neuer Ort mit Wirkung" sagt.
---

# Regelkern

Jede Regel existiert doppelt: Python ist die Referenz, GDScript der Spiegel. Beide müssen dasselbe liefern.

```
Kapitel -> daten/*.json -> tools/*.py + test_*.py -> Golden/Replay -> godot/kern/*.gd + Test -> Oberfläche
```

| Teil | Python | Godot |
|---|---|---|
| Spiel, Befehle, Tag | `tools/spiel_ref.py` | `godot/kern/spiel.gd` |
| Preise, Markt, Steuer | `tools/preissim.py` | `godot/kern/wirtschaft/` |
| Verhandlung | `tools/verhandlungssim.py` | `godot/kern/verhandlung/` |
| Kalender, Zufall, Trigger | `tools/kern_ref.py` | `godot/kern/` |
| Textmodus | `tools/spiele_text.py` | – |

## Ablauf
1. Kapitel lesen, Zahlen als Daten anlegen (mit `_quelle`), nicht in den Code.
2. Neue Ereignisse zuerst im Kanon (Skill `autohaus-inhalte`).
3. Python: Regel plus Test, auch für die abgelehnten Fälle. Dann Textmodus-Befehl, damit man sie ohne Grafik spielen kann.
4. Godot spiegeln: gleiche Reihenfolge, gleiche Rundung, gleiche Ablehnungsgründe.
5. Neues Replay in `tools/erzeuge_replays.py`, eingetragen in `tools/test_replays.py` und `godot/tests/test_replays.gd`.
6. `python3 tools/baue_godot_daten.py`, danach Skill `autohaus-pruefen`.

## Feste Regeln
- `godot/kern/` ist reines RefCounted: kein Node, Input, OS, FileAccess, Time, `randi`/`randf`, kein Autoload. `pruefe_kernreinheit.py` prüft das.
- Befehle hinein, Ereignisse heraus: `befehl({...})` gibt `{"ok": true, ...}` oder `{"ok": false, "grund": ...}`. Die Oberfläche liest, sie rechnet nicht.
- Geld in Cent. Zufall nur zählerbasiert aus Seed, Strom und Anlass; nie ein fortlaufender Generator. Neues System = eigener Strom, sonst verschieben sich alte Ergebnisse.
- Über Dictionaries nur in fester, sortierter Reihenfolge laufen.
- **Alte Ergebnisse bleiben gültig.** Verhaltensänderung kommt hinter einen Schalter im Spielmodus; der Stand davor wird als `SPIELMODUS_Vn` in Python **und** Godot eingefroren. Neue Zustandsfelder nur schreiben, wenn der Schalter an ist, sonst ändern sich Prüfsummen alter Spielstände. Ändert sich ein altes Replay, ist das zuerst ein Fehler, keine Neuaufnahme.
- JSON-Zahlen sind in Godot `float`: ausdrücklich nach `int` wandeln.
- `sin`, `cos`, `exp`, `log`, `pow` unterscheiden sich je Plattform in der letzten Stelle. Vor jedem Vergleich und vor dem Speichern runden, nie roh in Prüfsummen geben.
- Neuer Betrug: mindestens zwei erkennbare Hinweise und eine Prüfstufe, die ihn sicher aufdeckt. Keine passive Geldquelle.

## Spielstände
`godot/dienste/spielstand.gd`: Generationen, atomar, Prüfsumme, kein stilles Ausweichen auf ältere Stände. Wer das Format ändert, baut Migration und einen Test mit eingefrorenem altem Stand. Auch `laden()` schreibt (Laufprotokoll im Manifest).
