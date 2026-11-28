#!/usr/bin/env python3
"""Tests fuer die Python-Referenz des Kerns (tools/kern_ref.py) und die Golden-Vektoren."""
from __future__ import annotations

import json
import os
import sys
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import erzeuge_golden  # noqa: E402
import kern_ref as K  # noqa: E402

KANON = json.load(open(os.path.join(os.path.dirname(HIER), "godot", "daten", "kern", "kanon.json"),
                       encoding="utf-8"))
STAT = {s["id"]: s for s in KANON["statistiken"]}


def e(tag: int, eid: str, **p) -> dict:
    return {"nr": 0, "tag": tag, "markttag": (tag - 1) * 7, "id": eid, "parameter": p}


class Grundlagen(unittest.TestCase):

    def test_rundung_halb_weg_von_null(self):
        self.assertEqual([K.teile_gerundet(a, 2) for a in (-5, -3, -1, 1, 3, 5)], [-3, -2, -1, 1, 2, 3])
        with self.assertRaises(ValueError):
            K.teile_gerundet(1, 0)

    def test_zufall_ist_stabil_und_im_bereich(self):
        werte = [K.zufall("s", "markt", "a", t, z) for t in range(50) for z in range(5)]
        self.assertTrue(all(0.0 <= u < 1.0 for u in werte))
        self.assertEqual(K.zufall("s", "markt", "a", 3, 1), K.zufall("s", "markt", "a", 3, 1))
        self.assertGreater(len(set(werte)), 240, "Werte muessen streuen")

    def test_kanonisch_verbietet_kommazahlen(self):
        with self.assertRaises(TypeError):
            K.kanonisch({"preis": 12.5})
        self.assertEqual(K.kanonisch({"b": 2, "a": [True, None]}), '{"a":[true,null],"b":2}')

    def test_kalender_start_und_jahreswechsel(self):
        self.assertEqual(K.datum(1, KANON)["wochentag"], "montag")
        self.assertEqual(K.datum(1, KANON)["monatsname"], "oktober")
        self.assertEqual(K.datum(337, KANON)["jahr"], 2)
        self.assertEqual(K.datum(85, KANON)["monatsname"], "januar")

    def test_protokoll_lehnt_unbekanntes_ab(self):
        p = K.Protokoll(KANON)
        with self.assertRaises(KeyError):
            p.schreibe(1, 0, "gibt_es_nicht", {})
        with self.assertRaises(KeyError):
            p.schreibe(1, 0, "fahrzeug_gekauft", {"erfunden": 1})


class Bedingungen(unittest.TestCase):

    def test_folge_verlangt_die_reihenfolge(self):
        bed = {"form": "folge", "bedingungen": [{"form": "ereignis", "ereignis": "fahrzeug_gekauft"},
                                                {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}]}
        richtig = [e(1, "fahrzeug_gekauft"), e(2, "fahrzeug_verkauft")]
        falsch = [e(1, "fahrzeug_verkauft"), e(2, "fahrzeug_gekauft")]
        self.assertTrue(K.erfuellt(bed, richtig, STAT, 2))
        self.assertFalse(K.erfuellt(bed, falsch, STAT, 2))

    def test_zeitfenster_zaehlt_nur_volle_fenster_im_fenster(self):
        drei = {"form": "zeitfenster", "tage": 1,
                "bedingung": {"form": "ereignis", "ereignis": "fahrzeug_verkauft", "anzahl": 3}}
        an_einem_tag = [e(4, "fahrzeug_verkauft")] * 3
        verteilt = [e(1, "fahrzeug_verkauft"), e(2, "fahrzeug_verkauft"), e(3, "fahrzeug_verkauft")]
        self.assertTrue(K.erfuellt(drei, an_einem_tag, STAT, 5))
        self.assertFalse(K.erfuellt(drei, verteilt, STAT, 5))

    def test_statistik_prozent_grenzen_in_hundertsteln(self):
        quote = {"form": "statistik", "statistik": "auktionsquote", "min": 50}
        zwei_von_drei = [e(1, "auktionsgebot_abgegeben")] * 3 + [e(1, "auktion_gewonnen")] * 2
        self.assertEqual(K.statistik(STAT["auktionsquote"], zwei_von_drei), 6667)
        self.assertTrue(K.erfuellt(quote, zwei_von_drei, STAT, 1))

    def test_nicht_berechenbare_statistiken_sind_benannt(self):
        offen = K.nicht_berechenbar(KANON)
        self.assertIn("serie_schaetzungen_unter_fuenf_prozent", offen)
        for sid in offen:
            self.assertIsNone(K.statistik(STAT[sid], [e(1, eid) for eid in STAT[sid]["aus_ereignissen"]])
                              if STAT[sid]["art"] != "zaehler" else None)


class Golden(unittest.TestCase):

    def test_golden_dateien_sind_aktuell(self):
        soll = erzeuge_golden.erzeuge()
        for name, inhalt in soll.items():
            pfad = os.path.join(erzeuge_golden.ZIEL, name)
            self.assertTrue(os.path.isfile(pfad), f"{name} fehlt - python3 tools/erzeuge_golden.py")
            self.assertEqual(open(pfad, "rb").read(), inhalt,
                             f"{name} ist veraltet - python3 tools/erzeuge_golden.py")


if __name__ == "__main__":
    unittest.main()
