#!/usr/bin/env python3
"""Tests fuer tools/validate_fahrzeug_formen.py (AP113, Bauplan je Modell; Vorschlag Claude)."""
from __future__ import annotations

import copy
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import validate_fahrzeug_formen as V  # noqa: E402

FORMEN = V.lade("daten/fahrzeug_formen.json")
KATALOG = V.lade("daten/fahrzeuge.json")
TYPEN = V.lade("godot/daten/fahrzeuge_graubox.json")["typen"]


def modell(i: str) -> dict:
    return next(m for m in KATALOG["modelle"] if m["id"] == i)


def hat(fehler: list, regel: str, wort: str) -> bool:
    return any(f.startswith(regel) and wort in f for f in fehler)


class FahrzeugFormen(unittest.TestCase):

    def test_echte_daten_sind_in_ordnung(self):
        self.assertEqual(V.pruefe(FORMEN, KATALOG, TYPEN), [])

    def test_reihenfolge_epoche_marke_modell(self):
        # Epoche klassisch: runde Scheinwerfer, Chrom; Marke Valtor: Rahmengrill, in der klassischen Epoche
        # Speichenfelgen statt Sport; Modell Legat: Doppelscheinwerfer.
        p = V.bauplan(FORMEN, TYPEN, modell("valtor_legat"))
        self.assertEqual(p["form"]["epoche"], "klassisch")
        self.assertEqual(p["form"]["licht"], "doppelrund", "Modell vor Epoche")
        self.assertEqual(p["form"]["grill"], "hochrahmen", "Marke")
        self.assertEqual(p["form"]["felge"], "speiche", "Marke je Epoche vor Marke")
        self.assertEqual(p["form"]["rueck"], "eckig", "Marke je Epoche vor Marke")
        self.assertEqual(p["form"]["stoss"], "chrom", "Epoche")
        self.assertEqual(p["form"]["extras"], ["zierleiste"], "Anbauten vereinigt, ohne Doppel")
        p = V.bauplan(FORMEN, TYPEN, modell("nuvolt_amperis"))
        self.assertEqual((p["form"]["grill"], p["form"]["licht"], p["form"]["epoche"]), ("geschlossen", "band", "heute"))

    def test_masse_folgen_dem_grundtyp(self):
        p = V.bauplan(FORMEN, TYPEN, modell("vorlander_kurant"))  # laenge 0.94, rad 0.92
        t = TYPEN["kleinwagen"]
        self.assertAlmostEqual(p["laenge"], t["laenge"] * 0.94)
        self.assertAlmostEqual(p["radstand"], t["radstand"] * 0.94, msg="radstand folgt laenge")
        self.assertAlmostEqual(p["raddurchmesser"], t["raddurchmesser"] * 0.92)
        p = V.bauplan(FORMEN, TYPEN, modell("nirako_akizuna"))  # hoehe 1.05, unterbau folgt zu 40 Prozent
        t = TYPEN["kleinwagen"]
        self.assertAlmostEqual(p["hoehe_unterbau"], t["hoehe_unterbau"] * 1.02)
        p = V.bauplan(FORMEN, TYPEN, modell("vorlander_brondt"))
        self.assertEqual((p["basis"], p["bauform"]), ("kompaktklasse", "hochdach"), "eigener Grundtyp")

    def test_epoche_nach_baujahr(self):
        self.assertEqual(V.epoche(FORMEN, 1979)["id"], "klassisch")
        self.assertEqual(V.epoche(FORMEN, 1980)["id"], "achtziger")
        self.assertEqual(V.epoche(FORMEN, 2026)["id"], "heute")

    def test_gegenproben(self):
        f = copy.deepcopy(FORMEN)
        del f["modelle"]["kaldra_tavo"]
        f["modelle"]["kaldra_phantom"] = {}
        fehler = V.pruefe(f, KATALOG, TYPEN)
        self.assertTrue(hat(fehler, "B1", "kaldra_tavo"), "Modell ohne Bauplan")
        self.assertTrue(hat(fehler, "B1", "kaldra_phantom"), "Bauplan ohne Modell")
        f = copy.deepcopy(FORMEN)
        del f["marken"]["torrek"]
        self.assertTrue(hat(V.pruefe(f, KATALOG, TYPEN), "B1", "torrek"), "Marke ohne Gesicht")
        f = copy.deepcopy(FORMEN)
        f["modelle"]["kaldra_rilko"]["grill"] = "niere"
        f["modelle"]["kaldra_rilko"]["extras"] = ["raketen"]
        f["modelle"]["kaldra_rilko"]["masse"] = {"laenge": 1.6, "flossen": 1.0}
        f["modelle"]["kaldra_rilko"]["nase"] = 3.0
        f["modelle"]["kaldra_vispen"]["basis"] = "panzer"
        fehler = V.pruefe(f, KATALOG, TYPEN)
        for wort in ("niere", "raketen", "masse.laenge", "flossen", "nase"):
            self.assertTrue(hat(fehler, "B2", wort), wort)
        self.assertTrue(hat(fehler, "B2", "panzer"), "unbekannter Grundtyp")
        f = copy.deepcopy(FORMEN)
        f["epochen"][1]["bis"] = 1970
        f["marken"]["mirell"]["epochen"]["steinzeit"] = {"licht": "rund"}
        fehler = V.pruefe(f, KATALOG, TYPEN)
        self.assertTrue(hat(fehler, "B3", "aufsteigend"))
        self.assertTrue(hat(fehler, "B3", "steinzeit"))

    def test_baubarkeit(self):
        f = copy.deepcopy(FORMEN)
        f["grenzen"]["masse"]["radstand"] = [0.5, 1.5]
        f["modelle"]["kaldra_tavo"]["masse"] = {"laenge": 0.9, "radstand": 1.1}  # Raeder an den Stossstangen
        f["modelle"]["torrek_grevin"]["masse"]["hoehe"] = 0.85  # Kabine zu flach
        f["modelle"]["torrek_grevin"]["masse"]["unterbau"] = 1.1
        fehler = V.pruefe(f, KATALOG, TYPEN)
        self.assertTrue(hat(fehler, "B4", "kaldra_tavo"), "Ueberhang")
        self.assertTrue(hat(fehler, "B4", "torrek_grevin"), "Kabine")
        f = copy.deepcopy(FORMEN)
        f["modelle"]["valtor_tribun"]["masse"] = {"rad": 1.1, "unterbau": 0.9}  # Rad ragt ueber die Schulter
        self.assertTrue(hat(V.pruefe(f, KATALOG, TYPEN), "B4", "Radlauf"))

    def test_gleiche_modelle_fallen_auf(self):
        f = copy.deepcopy(FORMEN)
        f["modelle"]["kaldra_rilko"] = copy.deepcopy(f["modelle"]["kaldra_tavo"])  # beide Kleinwagen der Marke
        f["modelle"]["kaldra_rilko"]["licht"] = "tropfen"  # Epoche angleichen: rilko ist Nuller, tavo Neunziger
        f["modelle"]["kaldra_rilko"]["licht_groesse"] = 1.0
        f["modelle"]["kaldra_rilko"]["scheibe"] = 1.0
        f["modelle"]["kaldra_rilko"]["nase"] = 1.0
        self.assertTrue(hat(V.pruefe(f, KATALOG, TYPEN), "B5", "kaldra_rilko"))

    def test_texte_ascii(self):
        f = copy.deepcopy(FORMEN)
        f["modelle"]["kaldra_tavo"]["_gestalt"] = "Anfängerauto"
        self.assertTrue(hat(V.pruefe(f, KATALOG, TYPEN), "B6", "kaldra_tavo"))


if __name__ == "__main__":
    unittest.main()
