#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_assets.py.

Zwei Arten von Tests:
  1. Die echte Datei daten/assets.json muss ohne FEHLER und ohne WARNUNG durchlaufen.
  2. Jede Pruefung bekommt einen absichtlich kaputten Datensatz und MUSS anschlagen.

Aufruf:
    cd Autohaus && python3 tools/test_validate_assets.py
    cd Autohaus/tools && python3 -m unittest test_validate_assets -v

Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import copy
import io
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

HIER = os.path.dirname(os.path.abspath(__file__))
BASIS = os.path.dirname(HIER)
sys.path.insert(0, HIER)

import validate_assets as V  # noqa: E402

_CACHE: dict = {}


def lade():
    if not _CACHE:
        d, kanon, befunde = V.lade_alles(BASIS)
        _CACHE["d"], _CACHE["kanon"], _CACHE["lade"] = d, kanon, befunde
    return copy.deepcopy(_CACHE["d"]), _CACHE["kanon"]


def asset(d: dict, aid: str) -> dict:
    for a in d["assets"]:
        if a["id"] == aid:
            return a
    raise KeyError(aid)


def stufen(befunde, stufe):
    return [b for b in befunde if b.stufe == stufe]


def texte(befunde, stufe=V.FEHLER) -> str:
    return "\n".join(b.text for b in befunde if b.stufe == stufe)


class EchteDaten(unittest.TestCase):
    def test_laedt_ohne_befund(self):
        lade()
        self.assertEqual(_CACHE["lade"], [])

    def test_keine_fehler_keine_warnungen(self):
        d, kanon = lade()
        b = V.pruefe_assets(d, kanon)
        self.assertEqual(stufen(b, V.FEHLER), [], texte(b))
        self.assertEqual(stufen(b, V.WARNUNG), [], texte(b, V.WARNUNG))

    def test_main_exit_null_auch_streng(self):
        with redirect_stdout(io.StringIO()):
            self.assertEqual(V.main(["--basis", BASIS, "--kurz"]), 0)
            self.assertEqual(V.main(["--basis", BASIS, "--streng", "--credits"]), 0)

    def test_meilensteine_m1_bis_m3_vorhanden(self):
        d, _ = lade()
        s = V.summen(d)
        for m in ("M1", "M2", "M3"):
            self.assertIn(m, s)
            self.assertGreater(s[m]["anzahl"], 0)

    def test_summen_rechnen_richtig(self):
        d, _ = lade()
        s = V.summen(d)
        for m, werte in s.items():
            gesetzt = [a for a in d["assets"] if a["meilenstein"] == m and a["status"] not in ("option", "verworfen")]
            self.assertAlmostEqual(werte["stunden"], sum(a["geschaetzter_aufwand_stunden"] for a in gesetzt))
            self.assertAlmostEqual(werte["eur"], sum(a["kosten_eur"] for a in gesetzt))

    def test_bis_m3_keine_gesetzten_kosten(self):
        """Vorschlag 05: kein kostenpflichtiges Asset ist bis M3 gesetzt."""
        d, _ = lade()
        s = V.summen(d)
        for m in ("M1", "M2", "M3"):
            self.assertEqual(s[m]["eur"], 0)

    def test_jede_kostenpflichtige_zeile_ist_option(self):
        d, _ = lade()
        for a in d["assets"]:
            liz = d["lizenzen"][a["lizenz"]]
            if (a["kosten_eur"] > 0 or liz["kostenpflichtig"]) and not a.get("freigabe_inhaber"):
                self.assertIn(a["status"], V.OHNE_SUMME, a["id"])

    def test_credits_nennen_alle_fremden(self):
        d, _ = lade()
        zeilen = V.credits(d)
        fremd = [a for a in d["assets"] if a["herkunft"] in ("cc0", "frei", "gekauft")
                 and a["im_spiel"] and a["status"] not in ("option", "verworfen")]
        self.assertEqual(len(zeilen), len(fremd))


class Pflichtfelder(unittest.TestCase):
    def test_fehlendes_pflichtfeld(self):
        for feld in V.PFLICHTFELDER:
            d, kanon = lade()
            del d["assets"][0][feld]
            self.assertIn(f"'{feld}'", texte(V.pruefe_assets(d, kanon)), feld)

    def test_unerlaubte_werte(self):
        for feld, wert in (("art", "skulptur"), ("meilenstein", "M9"), ("herkunft", "geklaut"), ("status", "irgendwann")):
            d, kanon = lade()
            d["assets"][0][feld] = wert
            self.assertIn(f"{feld}={wert!r} nicht erlaubt", texte(V.pruefe_assets(d, kanon)))

    def test_doppelte_id(self):
        d, kanon = lade()
        d["assets"][1]["id"] = d["assets"][0]["id"]
        self.assertIn("ID doppelt", texte(V.pruefe_assets(d, kanon)))

    def test_id_muster(self):
        d, kanon = lade()
        d["assets"][0]["id"] = "Schrift-Ä"
        self.assertIn("ID verletzt", texte(V.pruefe_assets(d, kanon)))

    def test_negative_zahl(self):
        d, kanon = lade()
        d["assets"][0]["geschaetzter_aufwand_stunden"] = -3
        self.assertIn("Zahl >= 0", texte(V.pruefe_assets(d, kanon)))

    def test_kopf_fehlt(self):
        d, kanon = lade()
        del d["regelversion"]
        self.assertIn("Kopffeld fehlt", texte(V.pruefe_assets(d, kanon)))

    def test_regelversion_abweichend(self):
        d, kanon = lade()
        d["regelversion"] = "autohaus_regeln_v9"
        self.assertIn("weicht vom Kanon ab", texte(V.pruefe_assets(d, kanon), V.WARNUNG))


class Lizenzen(unittest.TestCase):
    def test_unbekannte_lizenz(self):
        d, kanon = lade()
        asset(d, "hof_baeume_hecken")["lizenz"] = "irgendwas"
        self.assertIn("steht nicht unter 'lizenzen'", texte(V.pruefe_assets(d, kanon)))

    def test_fremde_quelle_ohne_quelle(self):
        d, kanon = lade()
        del asset(d, "hof_baeume_hecken")["quelle"]
        self.assertIn("ohne Feld 'quelle'", texte(V.pruefe_assets(d, kanon)))

    def test_gekauft_ohne_lizenzangabe(self):
        d, kanon = lade()
        asset(d, "requisiten_synty_option")["lizenz"] = ""
        self.assertIn("Pflichtfeld 'lizenz'", texte(V.pruefe_assets(d, kanon)))

    def test_fremd_unter_eigen(self):
        d, kanon = lade()
        asset(d, "ton_umgebung_tag")["lizenz"] = "eigen"
        self.assertIn("nicht unter Lizenz 'eigen'", texte(V.pruefe_assets(d, kanon)))

    def test_cc0_mit_falscher_lizenz(self):
        d, kanon = lade()
        asset(d, "hof_baeume_hecken")["lizenz"] = "cc_by_4_0"
        self.assertIn("verlangt Lizenz 'cc0_1_0'", texte(V.pruefe_assets(d, kanon)))

    def test_gekauft_mit_kostenloser_lizenz(self):
        d, kanon = lade()
        asset(d, "requisiten_synty_option")["lizenz"] = "cc_by_4_0"
        self.assertIn("kostenpflichtige Lizenz", texte(V.pruefe_assets(d, kanon)))

    def test_frei_mit_kostenpflichtiger_lizenz(self):
        d, kanon = lade()
        asset(d, "ton_umgebung_tag")["lizenz"] = "synty_einmalkauf"
        self.assertIn("kostenlose Lizenz", texte(V.pruefe_assets(d, kanon)))

    def test_namensnennung_fehlt(self):
        d, kanon = lade()
        a = asset(d, "musik_platzhalter_cc0")
        a["herkunft"] = "frei"
        a["lizenz"] = "cc_by_4_0"
        self.assertIn("verlangt Namensnennung", texte(V.pruefe_assets(d, kanon)))
        a["namensnennung"] = "Titel von Person, CC BY 4.0"
        self.assertNotIn("verlangt Namensnennung", texte(V.pruefe_assets(d, kanon)))

    def test_nicht_kommerziell_im_spiel(self):
        d, kanon = lade()
        a = asset(d, "konzept_ki_skizzen")
        a["im_spiel"] = True
        a["steam_ki_offenlegung"] = True
        self.assertIn("keine kommerzielle Auslieferung", texte(V.pruefe_assets(d, kanon)))

    def test_lizenz_ohne_pflichtfeld(self):
        d, kanon = lade()
        del d["lizenzen"]["cc_by_4_0"]["namensnennung_pflicht"]
        self.assertIn("'namensnennung_pflicht' fehlt", texte(V.pruefe_assets(d, kanon)))


class KiUndGeld(unittest.TestCase):
    def test_ki_im_spiel_ohne_offenlegung(self):
        d, kanon = lade()
        asset(d, "requisiten_ki3d_option")["steam_ki_offenlegung"] = False
        self.assertIn("steam_ki_offenlegung=true", texte(V.pruefe_assets(d, kanon)))

    def test_ki_ohne_werkzeug(self):
        d, kanon = lade()
        del asset(d, "requisiten_ki3d_option")["werkzeug"]
        self.assertIn("ohne Feld 'werkzeug'", texte(V.pruefe_assets(d, kanon)))

    def test_ki_fahrzeug_warnt(self):
        d, kanon = lade()
        asset(d, "requisiten_ki3d_option")["art"] = "modell_fahrzeug"
        self.assertIn("V4", texte(V.pruefe_assets(d, kanon), V.WARNUNG))

    def test_ki_fahrzeug_nach_markenpruefung_warnt_nicht(self):
        d, kanon = lade()
        a = asset(d, "requisiten_ki3d_option")
        a["art"] = "modell_fahrzeug"
        a["marken_geprueft"] = "2027-01-01"
        self.assertNotIn("V4", texte(V.pruefe_assets(d, kanon), V.WARNUNG))

    def test_marken_geprueft_ohne_datum_ist_fehler(self):
        d, kanon = lade()
        asset(d, "requisiten_ki3d_option")["marken_geprueft"] = "ja"
        self.assertIn("marken_geprueft", texte(V.pruefe_assets(d, kanon)))

    def test_kosten_ohne_freigabe_muss_option_sein(self):
        d, kanon = lade()
        asset(d, "musik_stock_option")["status"] = "geplant"
        self.assertIn("ohne Freigabe des Inhabers", texte(V.pruefe_assets(d, kanon)))

    def test_eigenes_asset_mit_kosten_ohne_freigabe(self):
        d, kanon = lade()
        asset(d, "hof_bodenkit")["kosten_eur"] = 15
        self.assertIn("ohne Freigabe des Inhabers", texte(V.pruefe_assets(d, kanon)))

    def test_freigabe_mit_datum_erlaubt_setzen(self):
        d, kanon = lade()
        a = asset(d, "musik_stock_option")
        a["status"] = "geplant"
        a["freigabe_inhaber"] = "2026-12-01"
        self.assertNotIn("ohne Freigabe", texte(V.pruefe_assets(d, kanon)))

    def test_freigabe_ohne_datum_ist_fehler(self):
        d, kanon = lade()
        asset(d, "musik_stock_option")["freigabe_inhaber"] = "ja"
        self.assertIn("Datum JJJJ-MM-TT", texte(V.pruefe_assets(d, kanon)))

    def test_budget_ueberschritten_warnt(self):
        d, kanon = lade()
        d["budget_je_meilenstein"]["M2"]["stunden_max"] = 10
        self.assertIn("ueber Budget", texte(V.pruefe_assets(d, kanon), V.WARNUNG))

    def test_kosten_ueber_budget_warnt(self):
        d, kanon = lade()
        a = asset(d, "musik_stock_option")
        a["status"] = "geplant"
        a["freigabe_inhaber"] = "2026-12-01"
        self.assertIn("Kosten 240 EUR ueber Budget", texte(V.pruefe_assets(d, kanon), V.WARNUNG))

    def test_verworfenes_zaehlt_nicht(self):
        d, _ = lade()
        vorher = V.summen(d)["M2"]["stunden_mit_optionen"]
        asset(d, "hof_bodenkit")["status"] = "verworfen"
        self.assertAlmostEqual(V.summen(d)["M2"]["stunden_mit_optionen"], vorher - 12)


class Farben(unittest.TestCase):
    def test_kontrast_bekannte_werte(self):
        self.assertAlmostEqual(V.kontrast("#FFFFFF", "#000000"), 21.0, places=2)
        self.assertAlmostEqual(V.kontrast("#777777", "#FFFFFF"), 4.48, places=2)

    def test_simulation_grau_bleibt_grau(self):
        for art in ("protan", "deutan", "tritan"):
            r, g, b = V.simuliere((0.5, 0.5, 0.5), art)
            self.assertAlmostEqual(r, g, places=2)
            self.assertAlmostEqual(g, b, places=2)

    def test_zu_wenig_kontrast(self):
        d, kanon = lade()
        d["ui_farben"]["modi"]["standard"]["text_leise"] = "#3A4250"
        self.assertIn("Kontrast text_leise", texte(V.pruefe_assets(d, kanon)))

    def test_rot_gruen_paar_unter_simulation(self):
        d, kanon = lade()
        modus = d["ui_farben"]["modi"]["rot_gruen"]
        modus["positiv"] = d["ui_farben"]["modi"]["standard"]["positiv"]
        modus["negativ"] = d["ui_farben"]["modi"]["standard"]["negativ"]
        self.assertIn("unter deutan", texte(V.pruefe_assets(d, kanon), V.WARNUNG))

    def test_standard_ist_fuer_deutan_zu_schwach(self):
        """Begruendung der Farbmodi: der Standard trennt positiv/negativ fuer Deutan zu schwach."""
        d, _ = lade()
        std = d["ui_farben"]["modi"]["standard"]
        de = V.delta_e(V.simuliere(V.hex_zu_rgb(std["positiv"]), "deutan"),
                       V.simuliere(V.hex_zu_rgb(std["negativ"]), "deutan"))
        self.assertLess(de, V.DELTA_E_MIN)

    def test_keine_hexfarbe(self):
        d, kanon = lade()
        d["ui_farben"]["modi"]["standard"]["akzent"] = "blau"
        self.assertIn("keine Hex-Farbe", texte(V.pruefe_assets(d, kanon)))

    def test_unbekannte_sehschwaeche(self):
        d, kanon = lade()
        d["ui_farben"]["modi"]["blau_gelb"]["ziel_sehschwaeche"] = "farbig"
        self.assertIn("unbekannt", texte(V.pruefe_assets(d, kanon)))


class Datei(unittest.TestCase):
    def _schreibe(self, inhalt: bytes) -> str:
        ordner = tempfile.mkdtemp()
        os.makedirs(os.path.join(ordner, "daten"))
        with open(os.path.join(ordner, "daten", "assets.json"), "wb") as f:
            f.write(inhalt)
        return ordner

    def test_crlf_ist_fehler(self):
        ordner = self._schreibe(b'{\r\n "a": 1\r\n}\r\n')
        d, _, b = V.lade_alles(ordner)
        self.assertIsNone(d)
        self.assertIn("LF", texte(b))

    def test_kein_json(self):
        ordner = self._schreibe(b"{kaputt")
        d, _, b = V.lade_alles(ordner)
        self.assertIsNone(d)
        self.assertIn("Kein gueltiges JSON", texte(b))

    def test_main_meldet_fehler(self):
        ordner = self._schreibe(b"[]")
        with redirect_stdout(io.StringIO()):
            self.assertEqual(V.main(["--basis", ordner]), 1)


if __name__ == "__main__":
    unittest.main(verbosity=1)
