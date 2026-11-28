#!/usr/bin/env python3
"""Golden-Vektoren fuer den Godot-Regelkern (M1, ap_kern_basis und ap_golden_wirtschaft).

Schreibt nach godot/tests/golden/ JSON-Dateien mit Eingaben und den von der Python-Referenz
berechneten Ergebnissen. Die Godot-Tests rechnen dieselben Eingaben nach und muessen exakt
dasselbe liefern. Python ist die Wahrheit (Kapitel 04, Abschnitt 13.2).

Aufrufe:
    python3 tools/erzeuge_golden.py            # schreiben
    python3 tools/erzeuge_golden.py --pruefe   # Exit 1, wenn die Dateien veraltet sind
"""
from __future__ import annotations

import argparse
import json
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kern_ref as K  # noqa: E402

PROJEKT = os.path.dirname(HIER)
ZIEL = os.path.join(PROJEKT, "godot", "tests", "golden")
KERN_DATEN = os.path.join(PROJEKT, "godot", "daten", "kern")


def _lade(name: str) -> dict:
    return json.load(open(os.path.join(KERN_DATEN, name), encoding="utf-8"))


def _wert_fuer(typ: str, name: str, u: float, ids: dict):
    """Ein typgerechter Parameterwert fuer das Beispielprotokoll."""
    if typ in ("ganzzahl", "tag"):
        return int(u * 40)
    if typ == "betrag_eur":
        return int(500 + u * 24500)
    if typ == "prozent":
        return int(u * 3000)
    if typ == "wahrheitswert":
        return u < 0.5
    if typ == "aufzaehlung":
        auswahl = ids.get(name) or ["a", "b", "c"]
        return auswahl[int(u * len(auswahl)) % len(auswahl)]
    return f"{name}_{int(u * 5)}"


def beispielprotokoll(kanon: dict, seed: str = "golden", tage: int = 60) -> list[dict]:
    """Ein deterministisches Protokoll mit den haeufigsten Handelsereignissen."""
    ereignisse = {e["id"]: e for e in kanon["ereignisse"]}
    aufzaehlungen = {"quelle": [q for q in kanon.get("einkaufsquellen", {})] or ["privatinserat"],
                     "kanal": [k for k in kanon.get("verkaufskanaele", {})] or ["hof"]}
    haeufig = [i for i in ("fahrzeug_gekauft", "fahrzeug_verkauft", "reklamation_eingegangen",
                           "auktionsgebot_abgegeben", "auktion_gewonnen", "wertschaetzung_aufgeloest",
                           "inserat_gesichtet", "probefahrt_durchgefuehrt", "reparatur_abgeschlossen",
                           "verhandlung_abgeschlossen", "beschwerde_oeffentlich") if i in ereignisse]
    p = K.Protokoll(kanon)
    for tag in range(1, tage + 1):
        n = 1 + int(K.zufall(seed, "anzahl", "tag", tag) * 4)
        for z in range(n):
            eid = haeufig[int(K.zufall(seed, "art", "tag", tag, z) * len(haeufig))]
            params = {}
            for name, typ in sorted(ereignisse[eid].get("parameter", {}).items()):
                params[name] = _wert_fuer(typ, name, K.zufall(seed, "param", eid + name, tag, z),
                                          aufzaehlungen)
            p.schreibe(tag, (tag - 1) * 7, eid, params)
        p.schreibe(tag, (tag - 1) * 7, "tag_abgeschlossen",
                   {n: _wert_fuer(t, n, K.zufall(seed, "abschluss", n, tag), aufzaehlungen)
                    for n, t in sorted(ereignisse["tag_abgeschlossen"].get("parameter", {}).items())})
    return p.ereignisse


def kern_basis() -> dict:
    kanon = _lade("kanon.json")
    statistiken = {s["id"]: s for s in kanon["statistiken"]}
    protokoll = beispielprotokoll(kanon)
    heute = protokoll[-1]["tag"]
    bedingungen = []
    for f in kanon["trigger_schema"]["formen"]:
        bedingungen.append(("kanon:" + f["form"], f["beispiel"]))
    for b in kanon["trigger_schema"].get("weitere_beispiele", []):
        bedingungen.append(("kanon:" + b["zweck"][:40], b["trigger"]))
    for e in _lade("erfolge.json").get("erfolge", []):
        bedingungen.append(("erfolg:" + e["id"], e["bedingung"]))
    quests = _lade("quests.json")
    for a in quests["hauptquest"]["akte"]:
        if isinstance(a.get("freischaltung"), dict):
            bedingungen.append(("akt:" + a["id"], a["freischaltung"]))
    for q in quests["nebenquests"]:
        if isinstance(q.get("freischaltung"), dict):
            bedingungen.append(("quest:" + q["id"], q["freischaltung"]))
    # Nur Bedingungen, deren Statistiken das Grundgeruest rechnen kann; der Rest steht als Liste.
    offen = set(K.nicht_berechenbar(kanon))

    def nutzt_offene(b) -> bool:
        if isinstance(b, dict):
            if b.get("form") == "statistik" and b.get("statistik") in offen:
                return True
            return any(nutzt_offene(v) for v in b.values())
        if isinstance(b, list):
            return any(nutzt_offene(v) for v in b)
        return False

    faelle, ausgelassen = [], []
    for name, b in bedingungen:
        if nutzt_offene(b) or (b.get("form") == "statistik" and b.get("statistik") not in statistiken):
            ausgelassen.append(name)
            continue
        faelle.append({"name": name, "bedingung": b, "erfuellt": K.erfuellt(b, protokoll, statistiken, heute)})
    return {
        "_hinweis": "ERZEUGT von tools/erzeuge_golden.py aus tools/kern_ref.py. Nicht von Hand aendern.",
        "zufall": [{"seed": s, "strom": st, "anlass": a, "tag": t, "zaehler": z, "u": K.zufall(s, st, a, t, z)}
                   for s in ("autohaus", "golden") for st in ("markt", "angebote", "kunden")
                   for a in ("kompaktklasse", "f-17") for t in (0, 1, 7, 2351) for z in (0, 3)],
        "kalender": [K.datum(t, kanon) for t in (1, 2, 7, 8, 28, 29, 57, 85, 113, 168, 336, 337, 673, 1000)],
        "rundung": [{"a": a, "b": b, "ergebnis": K.teile_gerundet(a, b)}
                    for a, b in ((5, 2), (-5, 2), (7, 3), (-7, 3), (4, 2), (0, 9), (123456789, 1000),
                                 (-1, 2), (1, 2), (15, 10), (25, 10), (-25, 10))],
        "kanonisch": [{"wert": w, "text": K.kanonisch(w)} for w in
                      ({"b": 1, "a": [True, None, "x\"y\\z"]}, [], {}, "äöü ß", -17, {"n": {"z": 0, "a": False}})],
        "protokoll": {"ereignisse": protokoll, "pruefsumme": _summe(kanon, protokoll)},
        "statistik": {sid: K.statistik(s, protokoll) for sid, s in sorted(statistiken.items())
                      if sid not in offen},
        "statistik_nicht_berechenbar": sorted(offen),
        "heute": heute,
        "bedingungen": faelle,
        "bedingungen_ausgelassen": ausgelassen,
    }


def _summe(kanon: dict, ereignisse: list[dict]) -> str:
    p = K.Protokoll(kanon)
    for e in ereignisse:
        p.schreibe(e["tag"], e["markttag"], e["id"], e["parameter"])
    return p.pruefsumme()


ERZEUGER = {"kern_basis.json": kern_basis}


def erzeuge() -> dict[str, bytes]:
    return {name: (json.dumps(f(), ensure_ascii=False, indent=1) + "\n").encode("utf-8")
            for name, f in ERZEUGER.items()}


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--pruefe", action="store_true")
    a = p.parse_args(argv)
    soll = erzeuge()
    if a.pruefe:
        veraltet = [n for n, inhalt in soll.items()
                    if not os.path.isfile(os.path.join(ZIEL, n)) or open(os.path.join(ZIEL, n), "rb").read() != inhalt]
        print("VERALTET: " + ", ".join(veraltet) if veraltet else "AKTUELL: Golden-Vektoren entsprechen der Referenz.")
        return 1 if veraltet else 0
    os.makedirs(ZIEL, exist_ok=True)
    for name, inhalt in soll.items():
        open(os.path.join(ZIEL, name), "wb").write(inhalt)
        daten = json.loads(inhalt)
        print(f"GESCHRIEBEN: {name} - {len(daten.get('bedingungen', []))} Bedingungen, "
              f"{len(daten.get('statistik', {}))} Statistiken, "
              f"{len(daten.get('protokoll', {}).get('ereignisse', []))} Ereignisse")
    return 0


if __name__ == "__main__":
    sys.exit(main())
