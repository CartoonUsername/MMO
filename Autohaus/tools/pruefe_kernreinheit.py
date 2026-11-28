#!/usr/bin/env python3
"""Kernreinheitspruefung (M1, ap_testlaeufer; Kapitel 04, Abschnitt 5.3).

Nichts in godot/kern/ darf Node, get_tree(), Input, OS, FileAccess, Time, randi()/randf() oder
einen Autoload-Namen benutzen. Der Kern ist reines RefCounted-GDScript: er bekommt Daten und
Befehle, rechnet deterministisch und gibt Ereignisse zurueck. Nur so ist er ohne Grafik
testbar und rechnet genauso wie die Python-Referenz.

Kommentare und Zeichenketten werden vor der Suche entfernt, damit ein Satz wie
"# kein Node hier" nicht als Fehler zaehlt.

Aufruf: python3 tools/pruefe_kernreinheit.py [Ordner]   Exit 0 = sauber, 1 = Verstoss
"""
from __future__ import annotations

import os
import re
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
KERN = os.path.join(os.path.dirname(HIER), "godot", "kern")

AUTOLOADS = ("Daten", "Spielstand", "SteamSpiegel", "Einstellungen")
VERBOTEN: list[tuple[str, str]] = [
    (r"\bextends\s+(Node|Node2D|Node3D|Control|CanvasLayer)\b", "erbt von einem Szenenknoten"),
    (r"\bNode(2D|3D)?\b", "Szenenknoten"),
    (r"\bget_tree\s*\(", "Szenenbaum"),
    (r"\bget_node\s*\(", "Szenenbaum"),
    (r"\bInput\b", "Eingabe"),
    (r"\bOS\s*\.", "Betriebssystem"),
    (r"\bFileAccess\b|\bDirAccess\b|\bResourceLoader\b", "Dateizugriff"),
    (r"\bTime\s*\.", "Uhrzeit"),
    (r"\brandi\s*\(|\brandf\s*\(|\brandomize\s*\(|\brandf_range\s*\(|\brandi_range\s*\(", "freier Zufall"),
    (r"\bRandomNumberGenerator\b", "freier Zufall"),
    (r"\bEngine\s*\.", "Engine-Zustand"),
    (r"\b(load)\s*\(", "Laden zur Laufzeit (nur preload eines Kern-Skripts ist erlaubt)"),
] + [(rf"\b{name}\s*\.", f"Autoload {name}") for name in AUTOLOADS]

PRELOAD = re.compile(r'\bpreload\s*\(\s*"([^"]*)"\s*\)')


def _ohne_kommentare_und_texte(zeile: str) -> str:
    """Zeichenketten durch Platzhalter ersetzen und Kommentare abschneiden."""
    aus, i, in_text, zeichen = [], 0, False, ""
    while i < len(zeile):
        c = zeile[i]
        if in_text:
            if c == "\\":
                i += 2
                continue
            if c == zeichen:
                in_text = False
                aus.append('""')
            i += 1
            continue
        if c in "\"'":
            in_text, zeichen = True, c
            i += 1
            continue
        if c == "#":
            break
        aus.append(c)
        i += 1
    return "".join(aus)


def pruefe_datei(pfad: str) -> list[str]:
    befunde = []
    for nr, roh in enumerate(open(pfad, encoding="utf-8"), 1):
        for m in PRELOAD.finditer(roh.split("#", 1)[0]):
            if not m.group(1).startswith("res://kern/"):
                befunde.append(f"{pfad}:{nr}: preload ausserhalb des Kerns: {m.group(1)}")
        zeile = _ohne_kommentare_und_texte(roh)
        for muster, grund in VERBOTEN:
            if re.search(muster, zeile):
                befunde.append(f"{pfad}:{nr}: {grund}: {roh.strip()}")
    return befunde


def pruefe_ordner(ordner: str = KERN) -> list[str]:
    befunde = []
    for wurzel, _, dateien in os.walk(ordner):
        for name in sorted(dateien):
            if name.endswith(".gd"):
                befunde.extend(pruefe_datei(os.path.join(wurzel, name)))
    return befunde


def main(argv: list[str] | None = None) -> int:
    argv = sys.argv[1:] if argv is None else argv
    ordner = argv[0] if argv else KERN
    if not os.path.isdir(ordner):
        print(f"Ordner fehlt: {ordner}")
        return 1
    befunde = pruefe_ordner(ordner)
    for b in befunde:
        print("  " + os.path.relpath(b, os.path.dirname(ordner)) if b.startswith("/") else "  " + b)
    dateien = sum(1 for _, _, d in os.walk(ordner) for n in d if n.endswith(".gd"))
    if befunde:
        print(f"VERSTOESSE: {len(befunde)} in {dateien} Kern-Dateien.")
        return 1
    print(f"SAUBER: {dateien} Kern-Dateien ohne verbotene Aufrufe.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
