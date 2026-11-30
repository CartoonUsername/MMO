#!/usr/bin/env python3
"""Ausbaudaten fuer die Bau-Engine (AP26) aus daten/betrieb.json (K10).

Der Python-Kern (spiel_ref) liest sie hier; fuer den Godot-Kern, der keine Dateien lesen darf, schreibt
dieses Skript dieselben Daten als Konstanten nach godot/kern/wirtschaft/ausbau_daten.gd.

    python3 tools/ausbau_daten.py            # Godot-Datei schreiben
    python3 tools/ausbau_daten.py --pruefe   # Exit 1, wenn die Godot-Datei veraltet ist
"""
from __future__ import annotations

import argparse
import json
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
PROJEKT = os.path.dirname(HIER)
QUELLE = os.path.join(PROJEKT, "daten", "betrieb.json")
ZIEL = os.path.join(PROJEKT, "godot", "kern", "wirtschaft", "ausbau_daten.gd")
# Wirkungen, die der Kern rechnet; die uebrigen stehen in betrieb.json und kommen mit spaeteren Systemen.
WIRKUNGEN = ("stellplaetze", "hebebuehnen", "kundenstrom_prozent", "grundstueck_qm")


def lade(pfad: str = QUELLE) -> dict:
    b = json.load(open(pfad, encoding="utf-8"))
    stufen = {}
    for s in b["ausbaustufen"]:
        stufen[s["id"]] = {
            "gruppe": s["gruppe"], "voraussetzung": list(s["voraussetzung"]), "kosten_eur": int(s["kosten_eur"]),
            "dauer_tage": int(s["dauer_tage"]),
            "wirkung": {k: int(s["wirkung"].get(k, 0)) for k in WIRKUNGEN},
            # Zehntel-Quadratmeter, ganzzahlig; der Zukauf steht in K10 als negative Flaeche UND als Wirkung
            # grundstueck_qm - gezaehlt wird nur die Wirkung (wie in K10 ausbaustaende)
            "aussen_qm": max(0, round(float(s["platzbedarf"]["aussen_qm"]) * 10)),
            "innen_qm": round(float(s["platzbedarf"]["innen_qm"]) * 10),
            "gebaeude": s["platzbedarf"].get("gebaeude") or ""}
    gebaeude = {g: {"flaeche_qm": round(float(v["flaeche_qm"]) * 10), "ab_stufe": v["ab_stufe"]}
                for g, v in b["gebaeude"].items()}
    hof = next(s for s in b["standorte"] if s["id"] == "hof_dornegg")
    # Zweigbetriebe (AP29): Kosten, Einrichtungszeit, Voraussetzung, Plaetze, Nachfrage in Promille, Stellplatzkosten
    # in Zehntel-Euro je Markttag (gegen 70 in Walbek), Schwerpunkt-Segmente
    standorte = {s["id"]: {"kosten_eur": int(s["kosten_eur"]), "dauer_tage": int(s["dauer_tage"]),
                           "voraussetzung": list(s["voraussetzung"]), "stellplaetze": int(s["stellplaetze_max"]),
                           "nachfrage_promille": round(float(s["nachfrage_grundfaktor"]) * 1000),
                           "stellplatzkosten_zehntel": round(float(s["stellplatzkosten_eur_je_markttag"]) * 10),
                           "schwerpunkt": list(s["schwerpunkt"]), "region": s["region"]}
                 for s in b["standorte"] if s["id"] != "hof_dornegg"}
    return {"stufen": stufen, "gebaeude": gebaeude, "grundstueck_qm": int(hof["grundstueck_qm"]) * 10,
            "standorte": standorte, "hof_stellplatzkosten_zehntel": round(float(hof["stellplatzkosten_eur_je_markttag"]) * 10)}


def als_gdscript(d: dict) -> str:
    def wert(v) -> str:
        return json.dumps(v, ensure_ascii=False)
    zeilen = ["class_name KernAusbauDaten", "extends RefCounted",
              "## ERZEUGT von tools/ausbau_daten.py aus daten/betrieb.json (K10). Nicht von Hand aendern.",
              "## Flaechen in Zehntel-Quadratmetern (ganzzahlig, gleich in Python).", "",
              "const GRUNDSTUECK_QM10 := %d" % d["grundstueck_qm"],
              "const GEBAEUDE := " + wert(d["gebaeude"]), "const STUFEN := {"]
    for k, v in d["stufen"].items():
        zeilen.append("\t%s: %s," % (wert(k), wert(v)))
    zeilen.append("}")
    zeilen.append("const REIHENFOLGE := " + wert(list(d["stufen"].keys())))
    zeilen.append("const STANDORTE := " + wert(d["standorte"]))
    zeilen.append("const HOF_STELLPLATZKOSTEN_ZEHNTEL := %d" % d["hof_stellplatzkosten_zehntel"])
    return "\n".join(zeilen) + "\n"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--pruefe", action="store_true")
    a = ap.parse_args(argv)
    inhalt = als_gdscript(lade())
    if a.pruefe:
        alt = open(ZIEL, encoding="utf-8").read() if os.path.exists(ZIEL) else ""
        if alt != inhalt:
            print("VERALTET: " + ZIEL)
            return 1
        print("AKTUELL: " + ZIEL)
        return 0
    open(ZIEL, "w", encoding="utf-8").write(inhalt)
    print("GESCHRIEBEN: " + ZIEL)
    return 0


if __name__ == "__main__":
    sys.exit(main())
