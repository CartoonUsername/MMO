"""Tests fuer tools/validate_zustand_optik.py (AP114): echte Daten gruen, je Regel ein Gegentest."""
from __future__ import annotations

import copy
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import validate_zustand_optik as vz  # noqa: E402


class TestZustandOptik(unittest.TestCase):
    def setUp(self) -> None:
        self.d = vz.lade("daten/zustand_optik.json")
        self.betrieb = vz.lade("daten/betrieb.json")

    def regeln(self, d: dict) -> set[str]:
        return {f.split(" ")[0] for f in vz.pruefe(d, self.betrieb)}

    def test_echte_daten_ohne_fehler(self) -> None:
        self.assertEqual(vz.pruefe(self.d, self.betrieb), [])

    def test_z1_fehlende_stufe(self) -> None:
        d = copy.deepcopy(self.d)
        del d["karosserie"]["3"]
        self.assertIn("Z1", self.regeln(d))

    def test_z2_grenzen_und_platt(self) -> None:
        d = copy.deepcopy(self.d)
        d["lack"]["2"]["glanz"] = 1.4
        d["reifen"]["4"]["platt"] = True
        d["karosserie"]["5"]["dellen"] = 7
        fehler = vz.pruefe(d, self.betrieb)
        self.assertTrue(any("glanz" in f and f.startswith("Z2") for f in fehler))
        self.assertTrue(any("platt" in f for f in fehler))
        self.assertTrue(any("dellen" in f and f.startswith("Z2") for f in fehler))

    def test_z3_hoehere_stufe_nie_besser(self) -> None:
        d = copy.deepcopy(self.d)
        d["karosserie"]["4"]["rost"] = 0.1  # weniger Rost als Stufe 3
        d["lack"]["5"]["glanz"] = 0.8  # glaenzender als Stufe 4
        fehler = vz.pruefe(d, self.betrieb)
        self.assertTrue(any("karosserie.rost" in f for f in fehler))
        self.assertTrue(any("lack.glanz" in f for f in fehler))

    def test_z3_neuwertig_makellos(self) -> None:
        d = copy.deepcopy(self.d)
        d["lack"]["1"]["kratzer"] = 0.0
        d["karosserie"]["1"]["dellen"] = 1
        d["karosserie"]["2"]["dellen"] = 1
        self.assertIn("Z3", self.regeln(d))

    def test_z4_kurve_faellt(self) -> None:
        d = copy.deepcopy(self.d)
        d["bleiche_nach_alter"]["punkte"] = [[0, 0.3], [10, 0.1]]
        self.assertIn("Z4", self.regeln(d))

    def test_z5_unbekannter_umfang(self) -> None:
        d = copy.deepcopy(self.d)
        d["aufbereitung"]["gold"] = {"schmutz_faktor": 0.1, "glanz_plus": 0.3}
        self.assertIn("Z5", self.regeln(d))

    def test_z6_verkehr_nicht_fahrbereit(self) -> None:
        d = copy.deepcopy(self.d)
        d["verkehr"]["stufen_gewichte"]["5"] = 0.1
        self.assertIn("Z6", self.regeln(d))

    def test_z7_ascii(self) -> None:
        d = copy.deepcopy(self.d)
        d["lack"]["_hinweis"] = "Kratzer an Türen"
        self.assertIn("Z7", self.regeln(d))


if __name__ == "__main__":
    unittest.main()
