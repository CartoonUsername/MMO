#!/usr/bin/env python3
"""Tests fuer tools/validate_weltkarte.py (Region Grauthal, Inhaberentscheidung F2/F3)."""
from __future__ import annotations

import copy
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import validate_weltkarte as V  # noqa: E402

KARTE, WELT = V.lade("weltkarte.json"), V.lade("welt.json")


class Weltkarte(unittest.TestCase):

    def test_echte_karte_ist_in_ordnung(self):
        self.assertEqual(V.pruefe(KARTE, WELT), [])

    def test_alle_kanon_orte_und_strassen_haben_einen_platz(self):
        self.assertEqual({o["id"] for o in KARTE["orte"]}, {o["id"] for o in WELT["orte"]})
        self.assertTrue({s["id"] for s in WELT["strassen"]} <= {s["id"] for s in KARTE["strassen"]})

    def test_gegenproben(self):
        k = copy.deepcopy(KARTE)
        k["orte"] = [o for o in k["orte"] if o["id"] != "cafe_dorneblick"]
        self.assertTrue(any("W1" in f for f in V.pruefe(k, WELT)), "fehlender Ort")
        k = copy.deepcopy(KARTE)
        k["strassen"].append({"id": "erfundene_allee", "breite": 8, "linie": [[0, 0], [10, 0]]})
        self.assertTrue(any("erfundene_allee" in f for f in V.pruefe(k, WELT)), "neuer Kanon-Name")
        k = copy.deepcopy(KARTE)
        # ganz in die leere Ecke: seit AP174 kreuzen echte Nebenstrassen die Bockwiesen, ein loses Ende genuegt nicht mehr
        next(s for s in k["strassen"] if s["id"] == "bockwiesen")["linie"] = [[-7390, -3390], [-7380, -3390]]
        self.assertTrue(any("W5" in f and "bockwiesen" in f for f in V.pruefe(k, WELT)), "abgehaengte Strasse")
        k = copy.deepcopy(KARTE)
        next(o for o in k["orte"] if o["id"] == "cafe_dorneblick")["gebaeude"] = "halle"  # ragt in die Dorne
        self.assertTrue(any("W4" in f for f in V.pruefe(k, WELT)), "Ort im Fluss")
        k = copy.deepcopy(KARTE)
        k["verkehr"]["landstrassen"].append("hohlweg_schartenhof")  # Feldweg, 4 Meter
        k["verkehr"]["tempo_kmh"]["platz"] = 300
        fehler = V.pruefe(k, WELT)
        self.assertTrue(any("W6" in f and "hohlweg" in f for f in fehler), "Feldweg als Landstrasse")
        self.assertTrue(any("W6" in f and "platz" in f for f in fehler), "unsinniges Tempo")
        k = copy.deepcopy(KARTE)
        k["ortsaktionen"]["orte"].append({"ort": "mondbasis", "aktion": "hu"})
        k["ortsaktionen"]["orte"].append({"ort": "zulassungsstelle", "aktion": "zaubern"})
        fehler = V.pruefe(k, WELT)
        self.assertTrue(any("W7" in f and "mondbasis" in f for f in fehler), "unbekannter Ort")
        self.assertTrue(any("W7" in f and "zaubern" in f for f in fehler), "unbekannte Handlung")
        k = copy.deepcopy(KARTE)
        k["verkehr"]["kreisel"].append([500, 500])  # AP86: Kreisel mitten auf der Wiese
        self.assertTrue(any("W6" in f and "Kreisel" in f for f in V.pruefe(k, WELT)), "Kreisel ohne Kreuzung")
        k = copy.deepcopy(KARTE)
        k["siedlungen"]["regionen"]["atlantis"] = {"wege": 1, "abstand": 12, "breite": [8, 9], "tiefe": [8, 9], "hoehe": [5, 6]}
        k["siedlungen"]["regionen"]["walbek"]["abstand"] = 9  # AP104: Haeuser ueberlappen entlang des Weges
        fehler = V.pruefe(k, WELT)
        self.assertTrue(any("W8" in f and "atlantis" in f for f in fehler), "Siedlung in unbekannter Region")
        self.assertTrue(any("W8" in f and "walbek" in f and "abstand" in f for f in fehler), "Hausabstand zu klein")
        k = copy.deepcopy(KARTE)
        k["gaerten"]["einfriedung"]["hecke"] = 0.9  # AP107: Summe 1,45
        k["gaerten"]["balkone"]["regionen"].append("atlantis")
        k["tagesablauf"]["fussgaenger"] = k["tagesablauf"]["fussgaenger"][:23]
        k["tagesablauf"]["kinder"] = [1200, 450]
        k["tagesablauf"]["hunde_anteil"] = 0.9
        fehler = V.pruefe(k, WELT)
        self.assertTrue(any("W9" in f and "einfriedung" in f for f in fehler), "Einfriedung ohne Summe 1")
        self.assertTrue(any("W9" in f and "atlantis" in f for f in fehler), "Balkone in unbekannter Region")
        self.assertTrue(any("W9" in f and "fussgaenger" in f for f in fehler), "nur 23 Stundenwerte")
        self.assertTrue(any("W9" in f and "kinder" in f for f in fehler), "Zeitfenster verkehrt herum")
        self.assertTrue(any("W9" in f and "hunde" in f for f in fehler), "zu viele Hunde")
        k = copy.deepcopy(KARTE)
        k["platzleben"]["platz"] = "atlantisplatz"  # AP110: gibt es nicht auf der Karte
        k["platzleben"]["markt"]["tage"] = [2, 7]
        k["platzleben"]["innung"]["monat"] = 13
        k["baustellen"]["arbeiter_je_baustelle"] = [4, 2]
        k["baustellen"]["zeit"] = [960, 420]
        fehler = V.pruefe(k, WELT)
        self.assertTrue(any("W10" in f and "atlantisplatz" in f for f in fehler), "Platz nicht auf der Karte")
        self.assertTrue(any("W10" in f and "markt.tage" in f for f in fehler), "Wochentag 7")
        self.assertTrue(any("W10" in f and "innung.monat" in f for f in fehler), "Monat 13")
        self.assertTrue(any("W10" in f and "arbeiter" in f for f in fehler), "min groesser max")
        self.assertTrue(any("W10 Baustellen: zeit" in f for f in fehler), "Arbeitszeit verkehrt herum")


if __name__ == "__main__":
    unittest.main()
