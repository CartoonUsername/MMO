#!/usr/bin/env python3
"""Tests fuer tools/baue_godot_daten.py (M1, ap_datenkopie)."""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import sys
import tempfile
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import baue_godot_daten as B  # noqa: E402


class Datenkopie(unittest.TestCase):

    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.ziel = os.path.join(self.tmp, "kern")

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def test_manifest_nennt_jede_datei_mit_richtiger_pruefsumme(self):
        B.schreibe(self.ziel)
        manifest = json.load(open(os.path.join(self.ziel, B.MANIFEST), encoding="utf-8"))
        self.assertTrue(manifest["dateien"])
        for name, eintrag in manifest["dateien"].items():
            inhalt = open(os.path.join(self.ziel, name), "rb").read()
            self.assertEqual(hashlib.sha256(inhalt).hexdigest(), eintrag["sha256"], name)
            self.assertEqual(len(inhalt), eintrag["bytes"], name)

    def test_zwei_laeufe_sind_byte_gleich(self):
        a = B.erzeuge()
        b = B.erzeuge()
        self.assertEqual(a, b, "Die Kopie muss reproduzierbar sein (kein Zeitstempel, kein Pfad).")

    def test_kanon_ist_zusammengefuehrt_und_ohne_rechnerpfad(self):
        B.schreibe(self.ziel)
        kanon = json.load(open(os.path.join(self.ziel, "kanon.json"), encoding="utf-8"))
        self.assertNotIn("_basis", kanon)
        herkunft = {e.get("_herkunft") for e in kanon["ereignisse"] if e.get("_herkunft")}
        self.assertTrue(herkunft, "Ereignisse aus den Vorschlagsdateien muessen enthalten sein.")

    def test_pruefe_erkennt_veraenderte_und_fehlende_datei(self):
        B.schreibe(self.ziel)
        self.assertEqual(B.veraltet(self.ziel), [])
        with open(os.path.join(self.ziel, "preismodell.json"), "ab") as f:
            f.write(b" ")
        os.remove(os.path.join(self.ziel, "welt.json"))
        befunde = B.veraltet(self.ziel)
        self.assertIn("veraltet: preismodell.json", befunde)
        self.assertIn("fehlt: welt.json", befunde)

    def test_ueberzaehlige_datei_wird_gemeldet_und_beim_schreiben_entfernt(self):
        B.schreibe(self.ziel)
        open(os.path.join(self.ziel, "alt.json"), "w").write("{}")
        self.assertIn("ueberzaehlig: alt.json", B.veraltet(self.ziel))
        B.schreibe(self.ziel)
        self.assertFalse(os.path.exists(os.path.join(self.ziel, "alt.json")))

    def test_echte_kopie_im_projekt_ist_aktuell(self):
        """Wer daten/ aendert, muss die Kopie neu erzeugen - sonst rechnet Godot mit Altstand."""
        self.assertEqual(B.veraltet(), [], "python3 tools/baue_godot_daten.py ausfuehren")


if __name__ == "__main__":
    unittest.main()
