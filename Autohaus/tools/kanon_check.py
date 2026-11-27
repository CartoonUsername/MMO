#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefskript fuer den Kanon des Spiels "Autohaus" (Arbeitstitel).

Laedt daten/kanon.json samt daten/kanon_vorschlaege/*.json, prueft Aufbau, IDs, Mengen, Verweise,
Statistikherkunft, Lokalisierungspflicht, Triggerschema und die Beispiele im Schema.

Aufruf:
    python3 tools/kanon_check.py                  # prueft den Kanon
    python3 tools/kanon_check.py --basis /pfad    # anderer Projektordner
    python3 tools/kanon_check.py --trigger datei.json   # prueft zusaetzlich Trigger aus einer Datei
    python3 tools/kanon_check.py --kurz            # nur Ergebniszeile

Exit-Code: 0 = in Ordnung, 1 = Fehler gefunden.
Nur Standardbibliothek.
"""

from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import (  # noqa: E402
    KanonFehler, ereignis_ids, lade_kanon, ort_ids, person_ids, pruefe_kanon, pruefe_trigger, statistik_ids,
)


def _sammle_trigger(daten, pfad="trigger"):
    """Trigger-Bedingungen aus einer beliebig verschachtelten Datei einsammeln."""
    gefunden = []
    if isinstance(daten, dict):
        if "form" in daten:
            gefunden.append((pfad, daten))
        else:
            for schluessel, wert in daten.items():
                if schluessel == "trigger" and isinstance(wert, dict):
                    gefunden.append((f"{pfad}.{schluessel}", wert))
                else:
                    gefunden.extend(_sammle_trigger(wert, f"{pfad}.{schluessel}"))
    elif isinstance(daten, list):
        for i, wert in enumerate(daten):
            gefunden.extend(_sammle_trigger(wert, f"{pfad}[{i}]"))
    return gefunden


def main(argv=None) -> int:
    p = argparse.ArgumentParser(description="Kanon pruefen")
    p.add_argument("--basis", default=None, help="Projektordner Autohaus/ (Standard: Ordner ueber tools/)")
    p.add_argument("--trigger", action="append", default=[],
                   help="JSON-Datei mit Triggern, die zusaetzlich geprueft wird (mehrfach moeglich)")
    p.add_argument("--kurz", action="store_true", help="nur die Ergebniszeile ausgeben")
    args = p.parse_args(argv)

    try:
        kanon = lade_kanon(args.basis)
    except KanonFehler as e:
        print(f"FEHLER beim Laden: {e}")
        return 1

    fehler = pruefe_kanon(kanon)

    for datei in args.trigger:
        try:
            with open(datei, "r", encoding="utf-8") as f:
                daten = json.load(f)
        except (OSError, json.JSONDecodeError) as e:
            fehler.append(f"{datei}: nicht lesbar ({e})")
            continue
        trigger = _sammle_trigger(daten, os.path.basename(datei))
        if not trigger:
            fehler.append(f"{datei}: keine Trigger gefunden (erwartet Objekte mit Feld 'form').")
        for pfad, t in trigger:
            fehler.extend(pruefe_trigger(t, kanon, pfad))

    if not args.kurz:
        print("Kanon:", os.path.join(kanon.get("_basis", ""), "daten", "kanon.json"))
        print("Regelversion:", kanon.get("regelversion"), "| Version:", kanon.get("version"),
              "| Stand:", kanon.get("stand"))
        vorschlaege = kanon.get("_vorschlagsdateien") or []
        print("Vorschlagsdateien:", ", ".join(vorschlaege) if vorschlaege else "keine")
        print("-" * 72)
        print(f"Ereignisse:        {len(ereignis_ids(kanon)):4d}  (Mindestmenge 140)")
        print(f"Statistiken:       {len(statistik_ids(kanon)):4d}  (Mindestmenge 90)")
        print(f"Personen:          {len(person_ids(kanon)):4d}  (14 bis 18)")
        print(f"Orte:              {len(ort_ids(kanon)):4d}")
        for schluessel, hinweis in (("marken", "8"), ("segmente", "9 bis 10"), ("antriebe", ""),
                                    ("bauteile", "9"), ("zustandsstufen", "5"), ("kundentypen", "min. 12"),
                                    ("verkaeufertypen", "min. 8"), ("mitarbeiterrollen", "min. 6"),
                                    ("schnittstellen", "")):
            anzahl = len(kanon.get(schluessel, []))
            print(f"{schluessel.capitalize() + ':':18s} {anzahl:4d}  {('(' + hinweis + ')') if hinweis else ''}")
        bereiche = {}
        for e in kanon.get("ereignisse", []):
            bereiche[e.get("bereich")] = bereiche.get(e.get("bereich"), 0) + 1
        print("-" * 72)
        print("Ereignisse je Bereich:")
        for b in kanon.get("ereignisbereiche", []):
            print(f"  {b.get('id'):26s} {bereiche.get(b.get('id'), 0):4d}")
        print("-" * 72)

    if fehler:
        print(f"NICHT IN ORDNUNG: {len(fehler)} Fehler")
        for f in fehler:
            print("  -", f)
        return 1

    print("IN ORDNUNG: keine Fehler gefunden.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
