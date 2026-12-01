---
name: autohaus-oberflaeche
description: Bildschirme, Fenster, Menüs, Texte, Übersetzung, Steuerung, Einstieg und Barrierefreiheit im Autohaus-Spiel bauen oder ändern. Benutzen bei neuem Fenster, unklarer Bedienung, Textänderungen, Controller, Steam Deck, Tutorial oder wenn ein Text fehlt.
---

# Oberfläche

Grundlage: `docs/kapitel/03-Bedienkonzept.md` (Bildschirme §4, Tagesablauf §5, Steuerung §9, Barrierefreiheit §10, Texte §11, Einstieg §12).

## Bauen
- Neues Fenster: von `godot/skripte/fenster_basis.gd` ableiten, `zeichne()` überschreiben, Aktionen über `befehl_knopf(...)` als Befehl in den Kern. Vorbild: `werkstatt_fenster.gd` (klein), `boerse_fenster.gd` (groß). Einbau in `szenen/spiel.gd`.
- Nicht rechnen. Braucht das Fenster eine Zahl, liefert sie der Kern (`autohaus-regelkern`).
- Kosten und Folgen vor dem Klick zeigen; gesperrte Knöpfe nennen den Grund; Esc schließt.
- V8: Handelsspanne und „Bleibt übrig“ nebeneinander, nie vermischt. Kunde: Stimmung als Wort, Zahlungsbereitschaft verborgen (V9).
- Muss bei 1280×800 (Steam Deck) lesbar und ohne Maus bedienbar sein; Information nie nur über Farbe. Kontrast mindestens 4,5:1.

## Texte
Jeder sichtbare Text: `daten/ui_texte.json` → `schluessel`, Deutsch **und** Englisch, dann `T.t("bereich.name.feld", {...})`, Mehrzahl `T.tn`, Geld `T.eur(cent)`.
- Muster `<bereich>.<id>.<feld>`; Feld sagt die Art (`knopf`, `zeile`, `hinweis` …), dazu `bildschirm`.
- Ganze Sätze, keine zusammengesetzten. Platzhalter benannt. Kein €, % oder Tausenderzeichen im Text. Echte Umlaute.
- Feste Wörter: Handelsspanne, Bleibt übrig, Standkosten, Markttage, Differenzbesteuerung. Eigennamen nicht übersetzen.
- Ton: kurz, sachlich, freundlich; jede Meldung nennt Ursache und nächsten Schritt.

## Prüfen
```bash
cd ~/Autohaus-MMO/Autohaus && python3 tools/validate_ui_texte.py --streng && python3 tools/baue_godot_daten.py
```
Danach `pruefe.sh bilder` und die Screenshots in **beiden** Sprachen ansehen, soweit der Bildmodus das hergibt. Neues Fenster bekommt einen Schritt im Bildmodus (`spiel.gd`, `--spiel-bilder`), sonst prüft es niemand wieder.
