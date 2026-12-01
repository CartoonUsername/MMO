#!/usr/bin/env python3
"""Ausbaudaten fuer die Bau-Engine (AP26) aus daten/betrieb.json (K10), dazu daten/fortschritt.json (AP35),
rivalen.json (AP38) und betriebsfuehrung.json (AP29 bis AP34).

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
FORTSCHRITT = os.path.join(PROJEKT, "daten", "fortschritt.json")
RIVALEN = os.path.join(PROJEKT, "daten", "rivalen.json")
BETRIEBSFUEHRUNG = os.path.join(PROJEKT, "daten", "betriebsfuehrung.json")
ZIEL = os.path.join(PROJEKT, "godot", "kern", "wirtschaft", "ausbau_daten.gd")
# Wirkungen, die der Kern rechnet; die uebrigen stehen in betrieb.json und kommen mit spaeteren Systemen.
WIRKUNGEN = ("stellplaetze", "hebebuehnen", "kundenstrom_prozent", "grundstueck_qm")


def _ohne_kommentar(v):
    """Entfernt Schluessel mit Unterstrich (_quelle, _hinweis) rekursiv."""
    if isinstance(v, dict):
        return {k: _ohne_kommentar(w) for k, w in v.items() if not k.startswith("_")}
    if isinstance(v, list):
        return [_ohne_kommentar(w) for w in v]
    return v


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
                           "schwerpunkt": list(s["schwerpunkt"]), "region": s["region"],
                           "ab_stufe": int(s["ab_stufe"])}
                 for s in b["standorte"] if s["id"] != "hof_dornegg"}
    # Mitarbeiter (AP30): Gehaltsband und K1-Gehalt je Rolle, Einarbeitung, Lernschwellen und Guetetor (K10 lernkurve),
    # Fehlerwahrscheinlichkeiten je Stufe in Promille mit Kosten und Zusatztagen (K10 fehlerarten)
    m = b["mitarbeiter"]
    rollen = {r["id"]: {"spanne_eur": list(r["gehalt_spanne_eur_monat"]), "gehalt_eur": int(r["gehalt_k1_eur_monat"]),
                        "einarbeitung_markttage": int(r["einarbeitung_markttage"])} for r in m["rollen"]}
    lk = m["lernkurve"]
    lernen = {"schwelle": [int(lk["schwelle_vorgaenge"][str(i)]) for i in range(1, 6)],
              "nacharbeit_max_promille": [0] + [round(float(lk["guetetor"]["nacharbeitsquote_max_fuer_aufstieg"][str(i)]) * 1000)
                                                for i in range(2, 6)],
              "vielfalt_min": [0] + [int(lk["guetetor"]["mindestens_verschiedene_bauteile"][str(i)]) for i in range(2, 6)]}
    fehler = {f["id"]: {"promille": [round(float(f["wahrscheinlichkeit_je_stufe"][str(i)]) * 1000) for i in range(1, 6)],
                        "kosten_eur": list(f["kosten_eur"]), "zusatztage": list(f["zusatztage_markttage"])}
              for f in m["fehlerarten"] if f["id"] in ("nacharbeit_noetig", "politur_durchgeschliffen", "zu_teuer_eingekauft")}
    # Haendlerrang (AP35): Nachweise und Freischaltungen aus daten/fortschritt.json, ohne Kommentarschluessel
    fs = json.load(open(FORTSCHRITT, encoding="utf-8"))
    fortschritt = {"verkaeufe": dict(fs["aufstieg"]["verkaeufe"]), "ruf_min": int(fs["aufstieg"]["ruf_min"]),
                   "freischaltungen": {k: v for k, v in fs["freischaltungen"].items() if not k.startswith("_")},
                   "markenvertrag": {k: v for k, v in fs["markenvertrag"].items() if not k.startswith("_")}}
    rv = json.load(open(RIVALEN, encoding="utf-8"))
    rivalen = {"rivalen": [{k: v for k, v in r.items() if not k.startswith("_")} for r in rv["rivalen"]],
               "ankauf": {k: v for k, v in rv["ankauf"].items() if not k.startswith("_")}}
    # Betriebsfuehrung (AP29 bis AP34, bis 2026-12-01 Konstanten im Kern): nur die Fachbereiche, ohne Kopf
    bf = json.load(open(BETRIEBSFUEHRUNG, encoding="utf-8"))
    betriebsfuehrung = {k: _ohne_kommentar(bf[k]) for k in
                        ("zweigbetrieb", "personal", "verkaufsprodukte", "inserate", "einkauf", "kundenwerkstatt")}
    return {"stufen": stufen, "betriebsfuehrung": betriebsfuehrung, "gebaeude": gebaeude, "grundstueck_qm": int(hof["grundstueck_qm"]) * 10,
            "fortschritt": fortschritt, "rivalen": rivalen,
            "standorte": standorte, "hof_stellplatzkosten_zehntel": round(float(hof["stellplatzkosten_eur_je_markttag"]) * 10),
            "rollen": rollen, "lernen": lernen, "fehler": fehler}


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
    zeilen.append("const ROLLEN := " + wert(d["rollen"]))
    zeilen.append("const LERNEN := " + wert(d["lernen"]))
    zeilen.append("const FEHLER := " + wert(d["fehler"]))
    zeilen.append("const FORTSCHRITT := " + wert(d["fortschritt"]))
    zeilen.append("const RIVALEN := " + wert(d["rivalen"]))
    zeilen.append("const BETRIEBSFUEHRUNG := " + wert(d["betriebsfuehrung"]))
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
