"""AP143 (V52): Einkaufsauswahl - nur Schnaeppchen aus den Top-5-Segmenten auf dem Markt.

Mit dem Schalter einkaufsauswahl erscheint ein Marktangebot nur, wenn sein Segment zu den fuenf mit der groessten
Markttiefe gehoert und die Forderung hoechstens preismodell.einkaufsauswahl.hoechstanteil_promille des Marktwerts betraegt (700 =
mindestens 30 Prozent unter Marktwert).
Ohne Schalter (SPIELMODUS_V26) bleibt alles wie vorher.
"""
from __future__ import annotations

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import erzeuge_replays as R  # noqa: E402
import preissim as P  # noqa: E402
import spiel_ref as S  # noqa: E402

MODELL = P.lade_modell()
KANON, QUESTS, VD = R._lade("kanon"), R._lade("quests"), R._lade("verhandlung")
GRENZE = int(MODELL["einkaufsauswahl"]["hoechstanteil_promille"])  # 700 = mind. 30 % unter Marktwert
TOP5 = ["kompaktklasse", "kleinwagen", "mittelklasse", "suv_gelaendewagen", "kleinstwagen"]


def angebote(konfig: dict, tage: int = 30, seed: str = "auswahl-probe") -> tuple[S.Spiel, list[dict]]:
    s = S.Spiel(seed, MODELL, KANON, dict(konfig), QUESTS, VD)
    gesehen: dict[str, dict] = {}
    for tag in range(tage):
        for a in s.angebote:
            gesehen.setdefault(a["id"], a)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    return s, list(gesehen.values())


class Einkaufsauswahl(unittest.TestCase):
    def test_top_segmente_aus_markttiefe(self):
        s = S.Spiel("x", MODELL, KANON, dict(S.SPIELMODUS), QUESTS, VD)
        self.assertEqual(s.einkauf_top_segmente(), TOP5)

    def test_mit_schalter_nur_top5_und_unter_der_grenze(self):
        _, liste = angebote(S.SPIELMODUS)
        self.assertGreater(len(liste), 20)
        for a in liste:
            self.assertIn(a["fahrzeug"]["segment"], TOP5)
            self.assertLessEqual(a["forderung_cent"] * 1000, a["marktwert_cent"] * GRENZE)

    def test_ohne_schalter_wie_vorher(self):
        _, alt = angebote(S.SPIELMODUS_V26)
        self.assertTrue(any(a["fahrzeug"]["segment"] not in TOP5 for a in alt))
        self.assertTrue(any(a["forderung_cent"] * 1000 > a["marktwert_cent"] * GRENZE for a in alt))
        self.assertNotIn("einkaufsauswahl", S.SPIELMODUS_V26)

    def test_auswahl_ist_teilmenge_der_alten_angebote(self):
        # Gleiche Seeds: der Schalter wirft nur Angebote weg, er wuerfelt keine neuen und aendert keine Preise.
        _, alt = angebote(S.SPIELMODUS_V26, tage=6)
        _, neu = angebote(S.SPIELMODUS, tage=6)
        alt_ids = {a["id"]: (a["forderung_cent"], a["fahrzeug"]["segment"]) for a in alt}
        for a in neu:
            self.assertEqual(alt_ids.get(a["id"]), (a["forderung_cent"], a["fahrzeug"]["segment"]))

    def test_abgelehnte_faelle(self):
        s = S.Spiel("x", MODELL, KANON, dict(S.SPIELMODUS), QUESTS, VD)
        def a(seg, ford, mw):
            return {"fahrzeug": {"segment": seg}, "forderung_cent": ford, "marktwert_cent": mw}
        self.assertTrue(s._in_einkaufsauswahl(a("kompaktklasse", GRENZE * 10, 10000)))   # genau auf der Grenze geht
        self.assertFalse(s._in_einkaufsauswahl(a("kompaktklasse", GRENZE * 10 + 1, 10000)))  # knapp darueber nicht
        self.assertFalse(s._in_einkaufsauswahl(a("transporter", 5000, 10000)))    # kein Top-Segment
        self.assertFalse(s._in_einkaufsauswahl(a("hypercar", 5000, 10000)))


if __name__ == "__main__":
    unittest.main()
