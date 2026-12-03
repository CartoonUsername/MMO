#!/usr/bin/env python3
"""Prueft daten/fahrzeug_formen.json (AP113, Bauplan je Modell; Inhaber 2026-12-03, V30; Vorschlag Claude).

Ein Bauplan entsteht nach Designerregeln, nicht frei: Grundtyp (Masse) aus godot/daten/fahrzeuge_graubox.json,
Epoche nach Baujahr, Gesicht der Marke, dazu wenige eigene Werte je Modell. Diese Datei rechnet die Zusammenfuehrung
genauso wie godot/skripte/fahrzeug_formen.gd.

  B1  Jedes Katalogmodell (daten/fahrzeuge.json) hat einen Bauplan, kein Bauplan ohne Modell; jede Marke des
      Katalogs hat ein Gesicht.
  B2  Teile nur aus den erlaubten Listen, Faktoren in den Grenzen, Grundtyp bekannt, Karosserieform abbildbar.
  B3  Epochen aufsteigend, eindeutig, decken jedes Baujahr; Markenwerte je Epoche nennen nur bekannte Epochen.
  B4  Das Ergebnis ist baubar: Ueberhang vorn und hinten, Hoehe der Kabine, Radlauf unter der Schulterlinie.
  B5  Unterscheidbar: Modelle mit gleichem Grundtyp und gleicher Bauform unterscheiden sich in mindestens zwei
      Merkmalen (Teil, Anbau, Formfaktor ab 0,05 oder Massfaktor ab 0,03).
  B6  Alle Texte ASCII (Datenregel).

    python3 tools/validate_fahrzeug_formen.py    # Exit 0 = in Ordnung
"""
from __future__ import annotations

import json
import os
import sys

BASIS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TEILE = ("licht", "grill", "rueck", "spoiler", "stoss", "felge")
FAKTOREN = ("scheibe", "heck", "dachbreite", "nase", "licht_groesse", "grill_breite")
MASSE = ("laenge", "breite", "hoehe", "radstand", "rad", "unterbau")
UNTERSCHIED_MERKMALE = 2
UNTERSCHIED_FAKTOR = 0.05
UNTERSCHIED_MASS = 0.03


def lade(pfad: str) -> dict:
    return json.load(open(os.path.join(BASIS, pfad), encoding="utf-8"))


def epoche(formen: dict, baujahr: int) -> dict:
    for e in formen["epochen"]:
        if baujahr <= int(e["bis"]):
            return e
    return formen["epochen"][-1]


def zusammen(formen: dict, marke: str, baujahr: int, eigen: dict) -> dict:
    """Formwerte in der Reihenfolge Epoche < Marke < Marke je Epoche < Modell; Anbauten werden vereinigt."""
    e = epoche(formen, baujahr)
    m = formen["marken"].get(marke, {})
    quellen = [e, m, m.get("epochen", {}).get(e["id"], {}), eigen]
    form: dict = {}
    extras: list = []
    for q in quellen:
        for k in TEILE + FAKTOREN:
            if k in q:
                form[k] = q[k]
        for x in q.get("extras", []):
            if x not in extras:
                extras.append(x)
        for x in q.get("ohne", []):
            if x in extras:
                extras.remove(x)
    form["extras"] = extras
    form["epoche"] = e["id"]
    return form


def masse(typ: dict, eigen: dict) -> dict:
    """Grundtyp mal Massfaktoren (radstand folgt laenge, unterbau folgt hoehe zu 40 Prozent)."""
    f = eigen.get("masse", {})
    fl = float(f.get("laenge", 1.0))
    fh = float(f.get("hoehe", 1.0))
    fb = float(f.get("breite", 1.0))
    fr = float(f.get("rad", 1.0))
    t = dict(typ)
    t["laenge"] = typ["laenge"] * fl
    t["breite"] = typ["breite"] * fb
    t["spurweite"] = typ["spurweite"] * fb
    t["hoehe"] = typ["hoehe"] * fh
    t["radstand"] = typ["radstand"] * float(f.get("radstand", fl))
    t["raddurchmesser"] = typ["raddurchmesser"] * fr
    t["radbreite"] = typ["radbreite"] * fr
    t["hoehe_unterbau"] = typ["hoehe_unterbau"] * float(f.get("unterbau", 1.0 + (fh - 1.0) * 0.4))
    return t


def bauplan(formen: dict, typen: dict, modell: dict) -> dict:
    eigen = formen["modelle"].get(modell["id"], {})
    basis = eigen.get("basis", modell["segment"])
    karosserie = modell["karosserieformen"][0]
    t = masse(typen[basis], eigen)
    # AP115: Grundtyp mit eigener Darstellung seiner Kanon-Karosserie (wie skripte/fahrzeug_formen.gd)
    if t.get("karosserie", "") != karosserie:
        t["bauform"] = formen["bauform_je_karosserie"].get(karosserie, "")
    t["basis"] = basis
    t["form"] = zusammen(formen, modell["marke"], int(modell["bauzeitraum"]["von"]), eigen)
    return t


def _in(wert, grenze) -> bool:
    return float(grenze[0]) <= float(wert) <= float(grenze[1])


def _texte(obj, pfad: str, fehler: list) -> None:
    if isinstance(obj, str):
        if not obj.isascii():
            fehler.append(f"B6 {pfad}: Text nicht ASCII")
    elif isinstance(obj, dict):
        for k, v in obj.items():
            _texte(v, f"{pfad}.{k}", fehler)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            _texte(v, f"{pfad}[{i}]", fehler)


def _werte(q: dict, wo: str, formen: dict, fehler: list) -> None:
    teile = formen["teile"]
    g = formen["grenzen"]
    for k in TEILE:
        if k in q and q[k] not in teile[k]:
            fehler.append(f"B2 {wo}: {k} '{q[k]}' unbekannt")
    for x in q.get("extras", []) + q.get("ohne", []):
        if x not in teile["extras"]:
            fehler.append(f"B2 {wo}: Anbau '{x}' unbekannt")
    for k in FAKTOREN:
        if k in q and not _in(q[k], g[k]):
            fehler.append(f"B2 {wo}: {k} {q[k]} ausserhalb {g[k]}")
    for k, v in q.get("masse", {}).items():
        if k not in MASSE:
            fehler.append(f"B2 {wo}: Massfaktor '{k}' unbekannt")
        elif not _in(v, g["masse"][k]):
            fehler.append(f"B2 {wo}: masse.{k} {v} ausserhalb {g['masse'][k]}")


def merkmale(plan: dict) -> dict:
    f = plan["form"]
    m = {k: f.get(k, "") for k in TEILE}
    for k in FAKTOREN:
        m[k] = float(f.get(k, 1.0))
    for x in f["extras"]:
        m["extra_" + x] = True
    return m


def unterschiede(a: dict, b: dict, ta: dict, tb: dict) -> int:
    ma, mb = merkmale(a), merkmale(b)
    n = 0
    for k in set(ma) | set(mb):
        va, vb = ma.get(k, False), mb.get(k, False)
        if isinstance(va, float) and isinstance(vb, float):
            n += abs(va - vb) >= UNTERSCHIED_FAKTOR
        else:
            n += va != vb
    for k in ("laenge", "breite", "hoehe", "radstand", "raddurchmesser", "hoehe_unterbau"):
        if abs(a[k] / ta[k] - b[k] / tb[k]) >= UNTERSCHIED_MASS:
            n += 1
    return n


def pruefe(formen: dict, katalog: dict, typen: dict) -> list[str]:
    fehler: list[str] = []
    modelle = katalog["modelle"]
    ids = {m["id"] for m in modelle}
    for i in sorted(ids - set(formen["modelle"])):
        fehler.append(f"B1 {i}: Katalogmodell ohne Bauplan")
    for i in sorted(set(formen["modelle"]) - ids):
        fehler.append(f"B1 {i}: Bauplan ohne Katalogmodell")
    for mk in sorted({m["marke"] for m in modelle} - set(formen["marken"])):
        fehler.append(f"B1 {mk}: Marke ohne Gesicht")
    # B3 Epochen
    bis = [int(e["bis"]) for e in formen["epochen"]]
    if bis != sorted(bis) or len(set(bis)) != len(bis):
        fehler.append("B3 Epochen nicht streng aufsteigend")
    eids = [e["id"] for e in formen["epochen"]]
    if len(set(eids)) != len(eids):
        fehler.append("B3 Epochen-ids doppelt")
    if modelle and max(int(m["bauzeitraum"]["von"]) for m in modelle) > bis[-1]:
        fehler.append("B3 juengstes Baujahr nach der letzten Epoche")
    for e in formen["epochen"]:
        _werte(e, f"Epoche {e['id']}", formen, fehler)
    for mk, d in formen["marken"].items():
        _werte(d, f"Marke {mk}", formen, fehler)
        for eid, q in d.get("epochen", {}).items():
            if eid not in eids:
                fehler.append(f"B3 Marke {mk}: Epoche '{eid}' unbekannt")
            _werte(q, f"Marke {mk}/{eid}", formen, fehler)
    # B2 und B4 je Modell
    plaene: dict = {}
    g = formen["grenzen"]
    for m in modelle:
        eigen = formen["modelle"].get(m["id"])
        if eigen is None:
            continue
        wo = m["id"]
        _werte(eigen, wo, formen, fehler)
        basis = eigen.get("basis", m["segment"])
        if basis not in typen:
            fehler.append(f"B2 {wo}: Grundtyp '{basis}' unbekannt")
            continue
        if m["karosserieformen"][0] not in formen["bauform_je_karosserie"]:
            fehler.append(f"B2 {wo}: Karosserieform '{m['karosserieformen'][0]}' ohne Bauform")
            continue
        p = bauplan(formen, typen, m)
        plaene[wo] = p
        ueberhang = (p["laenge"] - p["radstand"]) * 0.5 - p["raddurchmesser"] * 0.5
        if ueberhang < float(g["ueberhang_min_m"]):
            fehler.append(f"B4 {wo}: Ueberhang {ueberhang:.2f} m unter {g['ueberhang_min_m']} m")
        kabine = p["hoehe"] - p["hoehe_unterbau"]
        if not _in(kabine, g["kabine_m"]):
            fehler.append(f"B4 {wo}: Kabine {kabine:.2f} m ausserhalb {g['kabine_m']}")
        radlauf = p["raddurchmesser"] + 0.055  # Radmitte plus Laufradius (wie fahrzeug_modell.gd)
        if radlauf > p["hoehe_unterbau"] - float(g["radlauf_luft_m"]):
            fehler.append(f"B4 {wo}: Radlauf {radlauf:.2f} m reicht ueber die Schulter {p['hoehe_unterbau']:.2f} m")
    # B5 Unterscheidbarkeit
    gruppen: dict = {}
    for i, p in plaene.items():
        gruppen.setdefault((p["basis"], p["bauform"]), []).append(i)
    for (basis, bf), liste in sorted(gruppen.items()):
        liste.sort()
        for x in range(len(liste)):
            for y in range(x + 1, len(liste)):
                a, b = plaene[liste[x]], plaene[liste[y]]
                n = unterschiede(a, b, typen[basis], typen[basis])
                if n < UNTERSCHIED_MERKMALE:
                    fehler.append(f"B5 {liste[x]} und {liste[y]} ({basis}/{bf}): nur {n} Unterschied(e)")
    _texte(formen, "fahrzeug_formen", fehler)
    return fehler


def main() -> int:
    formen = lade("daten/fahrzeug_formen.json")
    katalog = lade("daten/fahrzeuge.json")
    typen = lade("godot/daten/fahrzeuge_graubox.json")["typen"]
    fehler = pruefe(formen, katalog, typen)
    for f in fehler:
        print(f)
    gruppen = {(p["basis"], p["bauform"]) for p in (bauplan(formen, typen, m) for m in katalog["modelle"]
                                                     if m["id"] in formen["modelle"])}
    print(f"fahrzeug_formen: {len(formen['modelle'])} Bauplaene, {len(formen['marken'])} Marken, "
          f"{len(formen['epochen'])} Epochen, {len(gruppen)} Formgruppen, {len(fehler)} Fehler")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())
