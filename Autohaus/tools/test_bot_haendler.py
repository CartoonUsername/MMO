#!/usr/bin/env python3
"""Tests fuer tools/bot_haendler.py (M1-Abnahme ak_m1_rohertrag, ak_m1_rendite, ak_m1_betrug)."""
from __future__ import annotations

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bot_haendler as B  # noqa: E402


class BotHaendler(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        # 10 statt 4 Seeds (AP143): mit der Einkaufsauswahl lag der Median ueber 4 Seeds zufaellig bei 2,8 %,
        # ueber 10 bei 1,35 % und ueber 60 bei 1,23 %; 4 Seeds streuen zu stark fuer die 2-%-Grenze
        cls.m = B.messen(10)

    def test_betrug_lohnt_sich_nicht(self):
        self.assertGreaterEqual(self.m["vorsprung_ehrlich_prozent"], 5)
        self.assertTrue(any(z["betrug"]["ruf_tiefst"] < 0 for z in self.m["zeilen"]), "der Betrug kostet Ruf")
        self.assertTrue(all(z["ehrlich"]["taeuschungen"] == 0 for z in self.m["zeilen"]), "der ehrliche Bot luegt nie")

    def test_v8_kennzahlen(self):
        self.assertLessEqual(self.m["rohertrag_prozent"], 18)
        self.assertGreaterEqual(self.m["rohertrag_prozent"], 10)
        self.assertLessEqual(self.m["rendite_median_prozent"], 2)


if __name__ == "__main__":
    unittest.main()
