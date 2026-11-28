#!/usr/bin/env python3
"""Datenkopie fuer den Godot-Regelkern (M1, Arbeitspaket ap_datenkopie).

Die Wahrheit liegt in Autohaus/daten/ (Kapitel pflegen, Python prueft). Godot liest NUR die
Kopie in Autohaus/godot/daten/kern/, damit ein halb bearbeiteter Datenstand nie unbemerkt ins
Spiel rutscht (Kapitel 04, Abschnitte 6.2 und 17; Regeln G8 und G12).

Was das Skript tut:
  * kanon.json wird mit allen Vorschlagsdateien aus daten/kanon_vorschlaege/ zusammengefuehrt
    (tools/kanon_lib.lade_kanon) und als EINE Datei kern/kanon.json geschrieben.
  * Alle uebrigen daten/*.json werden unveraendert kopiert, ausser reinen Planungsdateien
    (NUR_PLANUNG), die das Spiel nie liest.
  * kern/manifest.json nennt je Datei SHA-256 und Groesse, dazu die Regelversion und eine
    Pruefsumme ueber alle Quelldateien. Ein Zeitstempel fehlt absichtlich: zwei Laeufe auf
    demselben Stand ergeben byte-gleiche Dateien (Kapitel 04 nennt eine Erzeugungszeit;
    VORSCHLAG Claude: reproduzierbar statt zeitgestempelt).

Aufrufe:
    python3 tools/baue_godot_daten.py            # Kopie schreiben
    python3 tools/baue_godot_daten.py --pruefe   # nur pruefen, ob die Kopie aktuell ist (Exit 0/1)
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kanon_lib  # noqa: E402

PROJEKT = os.path.dirname(HIER)
QUELLE = os.path.join(PROJEKT, "daten")
ZIEL = os.path.join(PROJEKT, "godot", "daten", "kern")
MANIFEST = "manifest.json"
FORMAT = 1
# Planungsdateien, die das Spiel zur Laufzeit nie liest (Kapitel 05, 06, K7).
NUR_PLANUNG = {"assets.json", "meilensteine.json", "funktionen.json"}


def _sha256(daten: bytes) -> str:
    return hashlib.sha256(daten).hexdigest()


def _json_bytes(obj) -> bytes:
    return (json.dumps(obj, ensure_ascii=False, indent=1) + "\n").encode("utf-8")


def erzeuge(quelle: str = QUELLE) -> dict[str, bytes]:
    """Alle Zieldateien als Bytes (Dateiname -> Inhalt), noch ohne zu schreiben."""
    dateien: dict[str, bytes] = {}
    projekt = os.path.dirname(quelle)
    kanon = kanon_lib.lade_kanon(projekt)
    # Rechnerabhaengige Felder entfernen, sonst haengt die Pruefsumme am Ordnerpfad.
    kanon.pop("_basis", None)
    dateien["kanon.json"] = _json_bytes(kanon)
    quellen_hash = hashlib.sha256()
    for name in sorted(os.listdir(quelle)):
        pfad = os.path.join(quelle, name)
        if not name.endswith(".json") or not os.path.isfile(pfad):
            continue
        inhalt = open(pfad, "rb").read()
        quellen_hash.update(name.encode("utf-8") + b"\0" + inhalt)
        if name == "kanon.json" or name in NUR_PLANUNG:
            continue
        json.loads(inhalt.decode("utf-8"))  # kaputtes JSON nie weitergeben
        dateien[name] = inhalt
    vorschlaege = os.path.join(quelle, "kanon_vorschlaege")
    if os.path.isdir(vorschlaege):
        for name in sorted(os.listdir(vorschlaege)):
            if name.endswith(".json"):
                quellen_hash.update(("kanon_vorschlaege/" + name).encode("utf-8") + b"\0"
                                    + open(os.path.join(vorschlaege, name), "rb").read())
    manifest = {
        "format": FORMAT,
        "_hinweis": "ERZEUGT von tools/baue_godot_daten.py aus Autohaus/daten/. Nicht von Hand aendern.",
        "regelversion": kanon.get("regelversion"),
        "quellen_sha256": quellen_hash.hexdigest(),
        "dateien": {name: {"sha256": _sha256(inhalt), "bytes": len(inhalt)}
                    for name, inhalt in sorted(dateien.items())},
    }
    dateien[MANIFEST] = _json_bytes(manifest)
    return dateien


def veraltet(ziel: str = ZIEL, quelle: str = QUELLE) -> list[str]:
    """Liste der Abweichungen zwischen Soll (aus daten/) und Ist (in ziel/). Leer = aktuell."""
    soll = erzeuge(quelle)
    befunde = []
    for name, inhalt in soll.items():
        pfad = os.path.join(ziel, name)
        if not os.path.isfile(pfad):
            befunde.append(f"fehlt: {name}")
        elif open(pfad, "rb").read() != inhalt:
            befunde.append(f"veraltet: {name}")
    if os.path.isdir(ziel):
        for name in sorted(os.listdir(ziel)):
            if name.endswith(".json") and name not in soll:
                befunde.append(f"ueberzaehlig: {name}")
    return befunde


def schreibe(ziel: str = ZIEL, quelle: str = QUELLE) -> dict[str, bytes]:
    dateien = erzeuge(quelle)
    os.makedirs(ziel, exist_ok=True)
    for name in os.listdir(ziel):
        if name.endswith(".json") and name not in dateien:
            os.remove(os.path.join(ziel, name))
    for name, inhalt in dateien.items():
        tmp = os.path.join(ziel, name + ".tmp")
        with open(tmp, "wb") as f:
            f.write(inhalt)
        os.replace(tmp, os.path.join(ziel, name))
    return dateien


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--pruefe", action="store_true", help="nur pruefen, ob godot/daten/kern/ aktuell ist")
    a = p.parse_args(argv)
    if a.pruefe:
        befunde = veraltet()
        for b in befunde:
            print("  " + b)
        if befunde:
            print(f"VERALTET: {len(befunde)} Abweichung(en). Neu erzeugen: python3 tools/baue_godot_daten.py")
            return 1
        print("AKTUELL: godot/daten/kern/ entspricht daten/.")
        return 0
    dateien = schreibe()
    groesse = sum(len(v) for v in dateien.values())
    print(f"GESCHRIEBEN: {len(dateien)} Dateien, {groesse / 1024:.0f} KB nach {os.path.relpath(ZIEL, PROJEKT)}/")
    return 0


if __name__ == "__main__":
    sys.exit(main())
