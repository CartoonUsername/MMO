#!/usr/bin/env python3
"""Tests fuer den Textmodus (tools/spiele_text.py, ap_textmodus)."""
from __future__ import annotations

import io
import json
import os
import sys
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import spiel_ref as S  # noqa: E402
import spiele_text as T  # noqa: E402
from drehbuch_leser import DrehbuchLeser  # noqa: E402

SKRIPT = """1
1
1
1
1
1
szene
1
1
1
1
hilfe
angebote
bestand
pruefen f1
inserieren f1
inserieren f2
inserieren f3
zaubern
tag 3
kunde v1
bedarf
zeigen
forderung
annehmen
abschluss
lage
ende
"""


def _lauf(seed="probe-1", skript=SKRIPT):
    aus, auf = io.StringIO(), io.StringIO()
    spiel = T.Textspiel(seed, aus=aus, aufzeichnung=auf)
    spiel.spiele(io.StringIO(skript))
    return spiel, aus.getvalue(), auf.getvalue()


class Textmodus(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.spiel, cls.text, cls.aufzeichnung = _lauf()

    def test_prolog_und_befehle_erscheinen(self):
        self.assertIn("Elfi:", self.text, "der Prolog wird gelesen")
        self.assertIn("Befehle (Kennungen", self.text)
        self.assertIn("Inseriert fuer", self.text)
        self.assertIn("? (hilfe)", self.text, "unbekannter Befehl wird gemeldet, nicht ausgefuehrt")
        self.assertIn("Ende an Tag", self.text)

    def test_gespraech_fuehrt_zum_handschlag(self):
        self.assertIn("Handschlag: verkauft fuer", self.text)
        self.assertEqual(len(self.spiel.spiel.verkauft), 1)

    def test_aufzeichnung_spielt_identisch_nach(self):
        """Der Textmodus rechnet nichts selbst: die mitgeschriebenen Befehle ergeben denselben Spielstand."""
        nach = S.Spiel("probe-1", self.spiel.spiel.modell, self.spiel.kanon_roh, dict(T.SPIELMODUS),
                       self.spiel.quests, self.spiel.spiel.verhandlung)
        for zeile in self.aufzeichnung.splitlines():
            e = json.loads(zeile)
            while nach.markttag < e["markttag"]:
                nach.schritt()
            self.assertEqual(nach.befehl(e["befehl"])["ok"], e["ok"], e)
        while nach.markttag < self.spiel.spiel.markttag:
            nach.schritt()
        self.assertEqual(nach.protokoll.pruefsumme(), self.spiel.spiel.protokoll.pruefsumme())

    def test_eingabeende_beendet_sauber(self):
        _, text, _ = _lauf("probe-2", "lage\n")
        self.assertIn("Ende an Tag 1", text)


class Leser(unittest.TestCase):
    """Der Python-Leser liest wie godot/skripte/drehbuch_leser.gd (gleiche Faelle wie test_drehbuch.gd)."""

    def setUp(self):
        self.drehbuch = json.load(open(os.path.join(T.KERN, "drehbuch.json"), encoding="utf-8"))

    def test_variante_folgt_der_entscheidung(self):
        for wahl, satz in (("hoeflich_ablehnen", "Sie haben höflich abgelehnt. Das merke ich mir."),
                           ("nicht_antworten", "Sie haben nicht geantwortet. Das ist auch eine Antwort.")):
            leser = DrehbuchLeser(self.drehbuch, "de", {"akt_1.nordkranz_brief": wahl})
            leser.starte("s3_preiskampf")
            texte = []
            while (s := leser.naechstes()):
                if s["art"] == "wahl":
                    leser.waehle(0)
                elif s["art"] == "rede":
                    texte.append(s["text"])
            self.assertIn(satz, texte)

    def test_entscheidung_meldet_ihre_option(self):
        leser = DrehbuchLeser(self.drehbuch)
        leser.starte("s2_wagen_vier")
        while (s := leser.naechstes()):
            if s["art"] == "wahl":
                self.assertEqual(leser.waehle(0), {"auftrag": "akt_2", "entscheidung": "wagen_vier", "wahl": "offenlegen"})
                return
        self.fail("keine Wahl")

    def test_platzhalter(self):
        leser = DrehbuchLeser(self.drehbuch)
        leser.werte = {"rohertrag_woche": "2.700 €"}
        self.assertEqual(leser.ersetze("Du hast {rohertrag_woche} Rohertrag, {unbekannt}."), "Du hast 2.700 € Rohertrag, –.")


if __name__ == "__main__":
    unittest.main()
