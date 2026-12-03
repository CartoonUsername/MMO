#!/usr/bin/env python3
"""Prueft daten/zustand_optik.json (AP114, Zustand am Modell sichtbar; Kap. 05 Abschnitt 6; Vorschlag Claude).

Die Datei uebersetzt den Zustand des Regelkerns (Bauteilstufen 1 bis 5 aus K9, Alter, Standzeit, Aufbereitung)
in Optikwerte fuer den Lackshader. Sie ist nur Optik, folgt aber festen Regeln:

  Z1  Pflichtteile vorhanden, Stufen 1 bis 5 fuer lack, karosserie, reifen und bleiche_je_lackstufe; Quelle genannt.
  Z2  Werte in ihren Grenzen: Anteile 0 bis 1, Dellen ganzzahlig 0 bis 4, platt nur in Stufe 5.
  Z3  Hoehere Stufe heisst nie weniger Abnutzung: Glanz faellt oder bleibt, alles andere steigt oder bleibt;
      Stufe 1 ohne Kratzer, Rost und Dellen (K9 "neuwertig": makellos).
  Z4  Alterskurven: Stuetzpunkte nach Jahren aufsteigend, Werte 0 bis 1, das Ausbleichen nimmt mit dem Alter zu.
  Z5  Aufbereitung nur mit Umfaengen aus betrieb.json (ausser "keine"); Faktor 0 bis 1, Glanzplus ab 0.
  Z6  Parkende und fahrende Autos: Gewichte nur fuer Stufen 1 bis 5, Summe ueber 0, im Verkehr keine Stufe 5
      (nicht fahrbereit); Altersspanne [von, bis] mit 0 <= von <= bis.
  Z7  Alle Texte ASCII (Datenregel), Bezugsjahr ganzzahlig.

    python3 tools/validate_zustand_optik.py    # Exit 0 = in Ordnung
"""
from __future__ import annotations

import json
import os
import sys

BASIS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STUFEN = ("1", "2", "3", "4", "5")
PFLICHT = ("lack", "karosserie", "reifen", "rost_nach_alter", "bleiche_nach_alter", "bleiche_je_lackstufe",
           "standzeit_schmutz", "aufbereitung", "parkend", "verkehr", "bezugsjahr", "_quelle")
# Feld -> Richtung mit steigender Stufe (+1 steigt oder bleibt, -1 faellt oder bleibt)
RICHTUNG = {
    "lack": {"glanz": -1, "schmutz": 1, "kratzer": 1},
    "karosserie": {"rost": 1, "dellen": 1},
    "reifen": {"abgefahren": 1},
}


def lade(pfad: str) -> dict:
    return json.load(open(os.path.join(BASIS, pfad), encoding="utf-8"))


def _anteil(wert) -> bool:
    return isinstance(wert, (int, float)) and not isinstance(wert, bool) and 0.0 <= float(wert) <= 1.0


def _kurve(d: dict, name: str, fehler: list, steigend: bool) -> None:
    punkte = d.get(name, {}).get("punkte", [])
    if len(punkte) < 2:
        fehler.append(f"Z4 {name}: mindestens zwei Stuetzpunkte")
        return
    for i, p in enumerate(punkte):
        if len(p) != 2 or not _anteil(p[1]) or float(p[0]) < 0:
            fehler.append(f"Z4 {name}: Stuetzpunkt {p} ausserhalb (Jahre ab 0, Wert 0 bis 1)")
        if i > 0 and float(p[0]) <= float(punkte[i - 1][0]):
            fehler.append(f"Z4 {name}: Jahre nicht aufsteigend bei {p}")
        if steigend and i > 0 and float(p[1]) < float(punkte[i - 1][1]):
            fehler.append(f"Z4 {name}: Wert faellt mit dem Alter bei {p}")


def pruefe(d: dict, betrieb: dict) -> list[str]:
    fehler: list[str] = []
    for k in PFLICHT:
        if k not in d:
            fehler.append(f"Z1 Pflichtteil fehlt: {k}")
    if fehler:
        return fehler
    for teil in ("lack", "karosserie", "reifen", "bleiche_je_lackstufe"):
        fehlt = [s for s in STUFEN if s not in d[teil]]
        if fehlt:
            fehler.append(f"Z1 {teil}: Stufen fehlen {fehlt}")
    if any(f.startswith("Z1") for f in fehler):
        return fehler
    # Z2 Grenzen
    for teil, felder in RICHTUNG.items():
        for s in STUFEN:
            w = d[teil][s]
            for feld in felder:
                if feld not in w:
                    fehler.append(f"Z2 {teil} Stufe {s}: {feld} fehlt")
                elif feld == "dellen":
                    if not isinstance(w[feld], int) or isinstance(w[feld], bool) or not 0 <= w[feld] <= 4:
                        fehler.append(f"Z2 {teil} Stufe {s}: dellen {w[feld]} nicht ganzzahlig 0 bis 4")
                elif not _anteil(w[feld]):
                    fehler.append(f"Z2 {teil} Stufe {s}: {feld} {w[feld]} nicht 0 bis 1")
            if w.get("platt") and s != "5":
                fehler.append(f"Z2 {teil} Stufe {s}: platt nur in Stufe 5")
    for s in STUFEN:
        if not _anteil(d["bleiche_je_lackstufe"][s]):
            fehler.append(f"Z2 bleiche_je_lackstufe {s}: nicht 0 bis 1")
    st = d["standzeit_schmutz"]
    if not _anteil(st.get("je_30_markttage")) or not _anteil(st.get("hoechstens")):
        fehler.append("Z2 standzeit_schmutz: je_30_markttage und hoechstens 0 bis 1")
    # Z3 Richtung je Stufe
    for teil, felder in RICHTUNG.items():
        for feld, richtung in felder.items():
            werte = [d[teil][s].get(feld) for s in STUFEN]
            if any(not isinstance(x, (int, float)) for x in werte):
                continue
            for a, b, s in zip(werte, werte[1:], STUFEN[1:]):
                if (b - a) * richtung < 0:
                    fehler.append(f"Z3 {teil}.{feld}: Stufe {s} zeigt weniger Abnutzung als Stufe {int(s) - 1}")
    lp = [d["bleiche_je_lackstufe"][s] for s in STUFEN]
    if any(b < a for a, b in zip(lp, lp[1:])):
        fehler.append("Z3 bleiche_je_lackstufe: faellt mit der Stufe")
    for teil, feld in (("lack", "kratzer"), ("karosserie", "rost"), ("karosserie", "dellen")):
        if d[teil]["1"].get(feld, 0) != 0:
            fehler.append(f"Z3 {teil}.{feld}: Stufe 1 (neuwertig) muss 0 sein")
    # Z4 Kurven
    _kurve(d, "rost_nach_alter", fehler, steigend=True)
    _kurve(d, "bleiche_nach_alter", fehler, steigend=True)
    # Z5 Aufbereitung
    umfaenge = {p["id"] for p in betrieb.get("aufbereitungspakete", [])} - {"keine"}
    for k, w in d["aufbereitung"].items():
        if k.startswith("_"):
            continue
        if k not in umfaenge:
            fehler.append(f"Z5 aufbereitung: Umfang {k} nicht in betrieb.json ({sorted(umfaenge)})")
        if not _anteil(w.get("schmutz_faktor")) or not isinstance(w.get("glanz_plus"), (int, float)) \
                or w.get("glanz_plus", -1) < 0:
            fehler.append(f"Z5 aufbereitung {k}: schmutz_faktor 0 bis 1, glanz_plus ab 0")
    # Z6 Parkende und fahrende Autos
    for art in ("parkend", "verkehr"):
        cfg = d[art]
        gew = cfg.get("stufen_gewichte", {})
        if not gew or any(s not in STUFEN for s in gew) or sum(float(x) for x in gew.values()) <= 0 \
                or any(float(x) < 0 for x in gew.values()):
            fehler.append(f"Z6 {art}: Gewichte nur fuer Stufen 1 bis 5, nicht negativ, Summe ueber 0")
        if art == "verkehr" and float(gew.get("5", 0)) > 0:
            fehler.append("Z6 verkehr: keine Stufe 5 (nicht fahrbereit) im fahrenden Verkehr")
        spanne = cfg.get("alter_jahre", [])
        if len(spanne) != 2 or not 0 <= float(spanne[0]) <= float(spanne[1]):
            fehler.append(f"Z6 {art}: alter_jahre {spanne} nicht [von, bis] mit 0 <= von <= bis")
    # Z7 ASCII und Bezugsjahr
    text = json.dumps(d, ensure_ascii=False)
    if any(ord(c) > 127 for c in text):
        fehler.append("Z7 Nicht-ASCII-Zeichen in zustand_optik.json")
    if not isinstance(d["bezugsjahr"], int) or isinstance(d["bezugsjahr"], bool):
        fehler.append("Z7 bezugsjahr nicht ganzzahlig")
    return fehler


def main() -> int:
    d = lade("daten/zustand_optik.json")
    fehler = pruefe(d, lade("daten/betrieb.json"))
    for f in fehler:
        print(f)
    print(f"zustand_optik: 3 Bauteile je 5 Stufen, {len(d['aufbereitung']) - 1} Aufbereitungen, {len(fehler)} Fehler")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
