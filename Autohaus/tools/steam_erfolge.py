#!/usr/bin/env python3
"""Steam-Erfolge aus daten/erfolge.json als Upload-Liste fuer das Steamworks-Backend (ap_inhaltsabschluss).

Schreibt docs/steam/erfolge.csv: API-Name (ACH_ plus die Erfolgs-ID in Grossbuchstaben), Anzeigename und
Beschreibung auf Deutsch und Englisch, verborgen ja/nein, Gruppe, Symbolhinweis. Eingespielt wird die Liste von Hand
im Steamworks-Backend des Inhabers; das Spiel meldet Erfolge spaeter ueber GodotSteam mit genau diesen API-Namen.

    python3 tools/steam_erfolge.py            # schreiben
    python3 tools/steam_erfolge.py --pruefe   # Exit 1, wenn die Liste veraltet ist
"""
from __future__ import annotations

import argparse
import csv
import io
import json
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
PROJEKT = os.path.dirname(HIER)
QUELLE = os.path.join(PROJEKT, "daten", "erfolge.json")
ZIEL = os.path.join(PROJEKT, "docs", "steam", "erfolge.csv")
FELDER = ["api_name", "name_de", "beschreibung_de", "name_en", "beschreibung_en", "verborgen", "gruppe", "symbol_hinweis"]


def api_name(erfolg_id: str) -> str:
    """Steam erlaubt Buchstaben, Ziffern und Unterstrich; die Erfolgs-IDs sind schon so gebaut."""
    return "ACH_" + erfolg_id.upper()


def erzeuge() -> str:
    d = json.load(open(QUELLE, encoding="utf-8"))
    aus = io.StringIO()
    w = csv.DictWriter(aus, fieldnames=FELDER, lineterminator="\n")
    w.writeheader()
    for e in d["erfolge"]:
        w.writerow({"api_name": api_name(e["id"]), "name_de": e["name_de"], "beschreibung_de": e["beschreibung_de"],
                    "name_en": e["name_en"], "beschreibung_en": e["beschreibung_en"],
                    "verborgen": "ja" if e.get("verborgen") else "nein", "gruppe": e["gruppe"],
                    "symbol_hinweis": e.get("steam_icon_hinweis", "")})
    return aus.getvalue()


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--pruefe", action="store_true")
    a = ap.parse_args(argv)
    inhalt = erzeuge()
    if a.pruefe:
        alt = open(ZIEL, encoding="utf-8").read() if os.path.exists(ZIEL) else ""
        print("AKTUELL" if alt == inhalt else "VERALTET: " + ZIEL)
        return 0 if alt == inhalt else 1
    os.makedirs(os.path.dirname(ZIEL), exist_ok=True)
    open(ZIEL, "w", encoding="utf-8").write(inhalt)
    print(f"GESCHRIEBEN: {ZIEL} ({inhalt.count(chr(10)) - 1} Erfolge)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
