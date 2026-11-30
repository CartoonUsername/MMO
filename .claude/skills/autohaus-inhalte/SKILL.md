---
name: autohaus-inhalte
description: Inhalte für das Autohaus-Spiel schreiben und einbauen - Kanon (Ereignisse, Orte, Figuren), Fahrzeuge und erfundene Marken, Quests, Drehbuch und Dialoge, Erfolge, Privatleben. Benutzen bei neuer Figur, neuem Ort, neuem Auto, neuer Quest, Szene oder Steam-Erfolg.
---

# Inhalte

| Inhalt | Quelle | Prüfer (`tools/`) |
|---|---|---|
| Ereignisse, Statistiken, Figuren, Orte | eigene Datei in `daten/kanon_vorschlaege/` | `kanon_check.py` |
| Fahrzeuge, Marken | `daten/fahrzeuge.json`, Kap. 02 | `validate_fahrzeuge.py` |
| Welt, Karte | `daten/welt.json`, `daten/weltkarte.json` | `validate_welt.py`, `validate_weltkarte.py` |
| Quests | `daten/quests.json`, K4 | `validate_quests.py` |
| Dialoge | `docs/kapitel/K4a…`, `K4b…` und `docs/kapitel/en/` | `baue_drehbuch.py` erzeugt `daten/drehbuch.json` |
| Erfolge | `daten/erfolge.json`, K3 | `validate_erfolge.py` |
| Privatleben | `daten/privatleben.json`, K5 | `validate_privatleben.py` |
| Werkstatt, Prüfung, Sog | `betrieb.json`, `inspektion.json`, `sog.json` | `validate_betrieb.py`, `validate_inspektion.py`, `validate_sog.py` |

## Ablauf
1. `00-Kanon.md` §11 (Trigger), §13 (IDs), §14 (Regeln) und das Fachkapitel lesen; bestehende IDs suchen, bevor neue entstehen.
2. Ergänzen in einer **eigenen** Datei unter `kanon_vorschlaege/`; `kanon.json` nicht umschreiben.
3. Deutsch und Englisch zusammen schreiben. Dialoge im Markdown ändern, **nie** in `drehbuch.json`; beide Sprachfassungen mit gleichem Aufbau, danach `python3 tools/baue_drehbuch.py`.
4. `python3 tools/baue_godot_daten.py`; `godot/daten/kern/` ist erzeugt, nie von Hand ändern.
5. Auslöser im Spiel prüfen: Wird das Ereignis wirklich geschrieben (`spiel_ref.py` und `spiel.gd`)? Ein Erfolg ohne ausgelöstes Ereignis ist tot.
6. Skill `autohaus-pruefen`.

## Regeln
- IDs: `^[a-z][a-z0-9_]{0,47}$`, deutsch, ohne Umlaute. Veröffentlichte IDs nie umbenennen oder wiederverwenden. Ereignis = Gegenstand plus Partizip (`kredit_gewaehrt`).
- Bedingungen nur im Triggerschema; jede Statistik nennt ihre Ereignisse; keine Balancezahlen im Kanon; kein Zufall ohne benannte Ursache.
- **Marken:** erfunden. Neue Namen und Formen gegen `01a-Namenspruefung.md` und `02a-Markenpruefung.md` prüfen und dort eintragen. Keine Nachbildung echter Logos, Grills oder Modellnamen; keine Figuren, Dialoge oder Orte aus anderen Spielen, Filmen oder Serien.
- **Dialoge** nach `docs/DIALOGREGELN.md` (V19): Kurzfassung im Spiel, Langfassung nachlesbar.
- **Figuren:** jede Antwort im Dialog muss etwas bewirken oder Charakter zeigen. Zu jedem Vorwurf ein Beleg, zu jedem Betrug zwei Hinweise. Keine Belehrung des Spielers.
- **Erfolge:** belohnen Können und Geschichten, nicht Wartezeit, tägliches Einloggen oder Glück. Gegenprobe: Kann man ihn durch Nichtstun oder Wiederholen desselben Klicks bekommen? Dann weg.
- Privatleben klein halten (V26). Es wirkt nur auf Verhandlungsspielraum und Fehlerrisiko, nie auf Geld.
- KI-Texte im Spiel sind offenlegungspflichtig und müssen vom Inhaber gegengelesen werden: als ungelesen kennzeichnen.
