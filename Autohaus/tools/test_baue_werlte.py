#!/usr/bin/env python3
"""Tests fuer die reinen Rechnungen in baue_werlte.py (ohne pyarrow, ohne Netz)."""
import json
import math
import unittest

import baue_werlte as b

SPEC = {"bezug_geo": [7.0, 52.0], "bezug_spiel": [100, 200], "kern_radius_m": 1000, "aussen_massstab": 0.25,
        "orte_geo": [[7.0, 52.0, 500], [7.1, 52.0, 300]]}


class Umrechnung(unittest.TestCase):
    def test_ortskern_bleibt_eins_zu_eins(self):
        um = b.Umrechnung(SPEC)
        a, c = um.spiel((0.0, 0.0)), um.spiel((200.0, 0.0))
        self.assertAlmostEqual(c[0] - a[0], 200.0, delta=0.5)
        self.assertAlmostEqual(a[0], 100.0, delta=0.5)

    def test_fernes_dorf_rueckt_naeher_und_behaelt_seine_masse(self):
        um = b.Umrechnung(SPEC)
        d = um.lokal((7.1, 52.0))[0]  # rund 6,9 km oestlich
        mitte, daneben = um.spiel((d, 0.0)), um.spiel((d + 100.0, 0.0))
        self.assertAlmostEqual(mitte[0] - 100, 1000 + (d - 1000) * 0.25, delta=1.0)
        self.assertAlmostEqual(daneben[0] - mitte[0], 100.0, delta=0.5)


class Formen(unittest.TestCase):
    def test_rechteck_eines_schraegen_hauses(self):
        w = math.radians(30)
        ring = [(x * math.cos(w) - z * math.sin(w) + 50, x * math.sin(w) + z * math.cos(w) - 20)
                for x, z in ((-6, -4), (6, -4), (6, 4), (-6, 4), (-6, -4))]
        mitte, _, lu, lv = b.rechteck(ring)
        self.assertAlmostEqual(mitte[0], 50, places=3)
        self.assertAlmostEqual(mitte[1], -20, places=3)
        self.assertAlmostEqual(min(lu, lv), 8, places=3)
        self.assertAlmostEqual(max(lu, lv), 12, places=3)

    def test_haus_auf_der_fahrbahn_rueckt_zurueck_statt_zu_fehlen(self):
        strassen = b.Raster()
        strassen.strecke((-50.0, 0.0), (50.0, 0.0), 3.0)
        # 10 x 8 m, Front zur Strasse (n = -z), ragt 2 m auf die Fahrbahn
        m = b.ruecken((0.0, 5.0), (0.0, -1.0), 10.0, 8.0, strassen, 8.0)
        self.assertIsNotNone(m)
        self.assertGreaterEqual(m[1] - 8.0 * 0.95 / 2, 3.0)
        self.assertAlmostEqual(m[0], 0.0, delta=0.1)
        self.assertEqual(b.ruecken((0.0, 30.0), (0.0, -1.0), 10.0, 8.0, strassen, 8.0), (0.0, 30.0))
        self.assertIsNone(b.ruecken((0.0, 1.0), (0.0, -1.0), 10.0, 8.0, strassen, 2.0))

    def test_ketten_verbindet_nur_gleichartige_ohne_abzweig(self):
        art = ("residential", False, True)
        stuecke = [([(0, 0), (10, 0)], art), ([(20, 0), (10, 0)], art), ([(20, 0), (30, 0)], ("primary", False, True))]
        zuege = b.ketten(stuecke)
        self.assertEqual(len(zuege), 2)
        self.assertEqual(sorted(len(z) for z, _ in zuege), [2, 3])

    def test_schreibe_ersetzt_nur_erzeugte_strassen(self):
        text = '{\n  "strassen": [\n    {"id": "a"},\n    {"id": "verbindung_netz_0001", "netz": true}\n  ],\n  "orte": []\n}'
        neu = b.schreibe(text, [{"id": "n1", "netz": True}, {"id": "n2", "netz": True}])
        self.assertEqual([s["id"] for s in json.loads(neu)["strassen"]], ["a", "n1", "n2"])
        self.assertEqual(b.schreibe(neu, [{"id": "n1", "netz": True}, {"id": "n2", "netz": True}]), neu)


if __name__ == "__main__":
    unittest.main()
