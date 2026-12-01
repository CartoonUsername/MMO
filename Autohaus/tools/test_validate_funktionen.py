#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_funktionen.py (Kapitel K7: Funktionskatalog).

Aufruf: cd Autohaus/tools && python3 -m unittest test_validate_funktionen
     oder python3 tools/test_validate_funktionen.py
"""

from __future__ import annotations

import copy
import io
import json
import os
import shutil
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import validate_funktionen as vf  # noqa: E402

BASIS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

with open(os.path.join(BASIS, vf.DATEI), encoding="utf-8") as _fh:
    ECHT = json.load(_fh)
ARBEITSPAKETE = vf.arbeitspakete_laden(BASIS)


def pruefe(daten: dict, fremde: set | None = None, aps: dict | None = None) -> list:
    return vf.pruefe_daten(daten, BASIS, fremde or set(), ARBEITSPAKETE if aps is None else aps)


def fehler(befunde: list) -> list:
    return [b for b in befunde if b.stufe == vf.FEHLER]


def warnungen(befunde: list) -> list:
    return [b for b in befunde if b.stufe == vf.WARNUNG]


def texte(befunde: list) -> str:
    return "\n".join(repr(b) for b in befunde)


def funktion(daten: dict, fid: str) -> dict:
    return next(f for f in daten["funktionen"] if f["id"] == fid)


class EchteDatei(unittest.TestCase):
    def test_echte_datei_fehlerfrei(self):
        befunde, daten = vf.pruefe_katalog(BASIS)
        self.assertIsNotNone(daten)
        self.assertEqual(fehler(befunde), [], texte(befunde))

    def test_echte_datei_ohne_warnungen(self):
        befunde, _ = vf.pruefe_katalog(BASIS)
        self.assertEqual(warnungen(befunde), [], texte(befunde))

    def test_main_exit_null(self):
        with redirect_stdout(io.StringIO()):
            self.assertEqual(vf.main(["--kurz", "--basis", BASIS]), 0)

    def test_markdown_enthaelt_jede_funktion(self):
        md = vf.markdown_tabellen(ECHT)
        for f in ECHT["funktionen"]:
            self.assertIn(f"`{f['id'].removeprefix('fn_')}`", md)

    def test_jeder_meilenstein_hat_muss_funktion(self):
        for m in ("M1", "M2", "M3", "M4", "M5", "M6"):
            self.assertTrue(any(f["meilenstein"] == m and f["prioritaet"] == "muss" for f in ECHT["funktionen"]), m)

    def test_v8_kalibrierung_ist_m1_muss_ohne_vorgaenger(self):
        f = funktion(ECHT, "fn_v8_kalibrierung")
        self.assertEqual((f["meilenstein"], f["prioritaet"], f["abhaengigkeiten"]), ("M1", "muss", []))

    def test_golden_haengt_an_kalibrierung(self):
        kanten = {f["id"]: f["abhaengigkeiten"] for f in ECHT["funktionen"]}
        erreichbar, offen = set(), ["fn_golden_wirtschaft"]
        while offen:
            n = offen.pop()
            for d in kanten[n]:
                if d not in erreichbar:
                    erreichbar.add(d)
                    offen.append(d)
        self.assertIn("fn_v8_kalibrierung", erreichbar)
        self.assertIn("fn_winterlager_regel", erreichbar)

    def test_pfad_endet_beim_spielbaren_kern(self):
        self.assertEqual(ECHT["kritischer_pfad"]["ziel"], "fn_kern_spielbar")
        self.assertEqual(ECHT["kritischer_pfad"]["kette"][-1], "fn_kern_spielbar")

    def test_geforderte_widersprueche_vorhanden(self):
        ids = {w["id"] for w in ECHT["widersprueche"]}
        for w in ("wsp_erstes_kapitel", "wsp_kasse_weltbibel", "wsp_margen_v8", "wsp_steam_grenze"):
            self.assertIn(w, ids)

    def test_vorbilder_alle_drei_urteile(self):
        self.assertEqual({v["urteil"] for v in ECHT["vorbilder"]}, set(vf.URTEILE))

    def test_kein_pay_to_win_im_katalog(self):
        verboten = ("lootbox", "mikrotransaktion kaufen", "energie", "zufallskiste", "pay-to-win")
        for f in ECHT["funktionen"]:
            text = (f["name_de"] + " " + f["beschreibung"]).lower()
            for w in verboten:
                self.assertNotIn(w, text, f["id"])


class Kapitel(unittest.TestCase):
    def test_k1_und_k10_getrennt(self):
        self.assertTrue(vf.kapitel_datei(BASIS, "K1").endswith("K1-Preise-und-Verkaeufe.md"))
        self.assertTrue(vf.kapitel_datei(BASIS, "K10").endswith("K10-Werkstatt-und-Betrieb.md"))

    def test_grunddokument(self):
        self.assertIsNotNone(vf.kapitel_datei(BASIS, "VORGABEN"))

    def test_unbekanntes_kapitel(self):
        self.assertIsNone(vf.kapitel_datei(BASIS, "K99"))
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["kapitel"] = ["K99"]
        self.assertTrue(any("K99" in b.text for b in fehler(pruefe(d))))

    def test_leere_kapitelliste(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["kapitel"] = []
        self.assertTrue(any("nicht leere Liste" in b.text for b in fehler(pruefe(d))))


class Pflichtfelder(unittest.TestCase):
    def test_fehlendes_feld(self):
        for feld in ("name_de", "meilenstein", "prioritaet", "abhaengigkeiten", "abnahmekriterium", "kapitel"):
            d = copy.deepcopy(ECHT)
            del funktion(d, "fn_kalender")[feld]
            self.assertTrue(any(f"'{feld}' fehlt" in b.text for b in fehler(pruefe(d))), feld)

    def test_unbekannter_meilenstein_und_prioritaet(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["meilenstein"] = "M9"
        funktion(d, "fn_zufallsstrom")["prioritaet"] = "wichtig"
        t = texte(fehler(pruefe(d)))
        self.assertIn("unbekannter Meilenstein", t)
        self.assertIn("unbekannte Prioritaet", t)

    def test_doppelte_id(self):
        d = copy.deepcopy(ECHT)
        d["funktionen"].append(copy.deepcopy(funktion(d, "fn_kalender")))
        self.assertTrue(any("doppelt" in b.text for b in fehler(pruefe(d))))

    def test_id_kollidiert_mit_fremder_id(self):
        befunde = pruefe(ECHT, fremde={"fn_kalender"})
        self.assertTrue(any("bereits im Kanon" in b.text for b in fehler(befunde)))

    def test_ungueltige_id(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["id"] = "Fn-Kalender"
        self.assertTrue(any("Kanon-Muster" in b.text for b in fehler(pruefe(d))))

    def test_kopffeld_fehlt(self):
        d = copy.deepcopy(ECHT)
        del d["regelversion"]
        self.assertTrue(any("regelversion" in b.text for b in fehler(pruefe(d))))


class Abhaengigkeiten(unittest.TestCase):
    def test_zyklus(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_godot_47")["abhaengigkeiten"] = ["fn_kalender"]
        self.assertTrue(any("Zyklus" in b.text for b in fehler(pruefe(d))))

    def test_selbstabhaengigkeit(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["abhaengigkeiten"].append("fn_kalender")
        self.assertTrue(any("von sich selbst" in b.text for b in fehler(pruefe(d))))

    def test_unbekannte_abhaengigkeit(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["abhaengigkeiten"].append("fn_gibt_es_nicht")
        self.assertTrue(any("unbekannte Abhaengigkeit" in b.text for b in fehler(pruefe(d))))

    def test_spaeterer_meilenstein_verboten(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["abhaengigkeiten"].append("fn_demo")
        self.assertTrue(any("spaeteren Meilenstein" in b.text for b in fehler(pruefe(d))))

    def test_gleicher_meilenstein_erlaubt(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_zufallsstrom")["abhaengigkeiten"].append("fn_datenlader")
        self.assertFalse(any("spaeteren Meilenstein" in b.text for b in fehler(pruefe(d))))

    def test_muss_an_kann_verboten(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_demo")["abhaengigkeiten"].append("fn_probefahrt_strecke")
        self.assertTrue(any("Kann-Funktion" in b.text for b in fehler(pruefe(d))))

    def test_muss_an_soll_ist_warnung(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_spieltest_t2")["abhaengigkeiten"].append("fn_hilfe")
        self.assertTrue(any("Soll-Funktion" in b.text for b in warnungen(pruefe(d))))


class Abnahme(unittest.TestCase):
    def test_muss_ohne_abnahme(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["abnahmekriterium"] = ""
        self.assertTrue(any("ohne Abnahmekriterium" in b.text for b in fehler(pruefe(d))))

    def test_muss_mit_zu_kurzer_abnahme(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["abnahmekriterium"] = "laeuft gut"
        self.assertTrue(any("zu kurz" in b.text for b in fehler(pruefe(d))))

    def test_muss_mit_weicher_abnahme(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["abnahmekriterium"] = "der Kalender fuehlt sich fuer alle Spieler sehr angenehm an"
        self.assertTrue(any("nicht pruefbar" in b.text for b in fehler(pruefe(d))))

    def test_kann_ohne_abnahme_nur_hinweis(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_workshop")["abnahmekriterium"] = ""
        befunde = pruefe(d)
        self.assertFalse(any("fn_workshop" in b.ort for b in fehler(befunde)))
        self.assertTrue(any("fn_workshop" in b.ort and b.stufe == vf.HINWEIS for b in befunde))


class Arbeitspakete(unittest.TestCase):
    def test_unbekanntes_arbeitspaket(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["arbeitspaket"] = "ap_gibt_es_nicht"
        self.assertTrue(any("ap_gibt_es_nicht" in b.text for b in fehler(pruefe(d))))

    def test_arbeitspaket_anderer_meilenstein(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["arbeitspaket"] = "ap_demo_build"
        self.assertTrue(any("gehoert zu M5" in b.text for b in warnungen(pruefe(d))))

    def test_ohne_meilensteindatei_keine_pruefung(self):
        d = copy.deepcopy(ECHT)
        funktion(d, "fn_kalender")["arbeitspaket"] = "ap_gibt_es_nicht"
        befunde = vf.pruefe_daten(d, BASIS, set(), None)
        self.assertFalse(any("ap_gibt_es_nicht" in b.text for b in befunde))


class KritischerPfad(unittest.TestCase):
    def test_falsche_kante(self):
        d = copy.deepcopy(ECHT)
        kette = d["kritischer_pfad"]["kette"]
        kette[1], kette[2] = kette[2], kette[1]
        self.assertTrue(any("haengt nicht von" in b.text for b in fehler(pruefe(d))))

    def test_zu_kurze_kette(self):
        d = copy.deepcopy(ECHT)
        d["kritischer_pfad"]["kette"] = ["fn_spieltest_t2", "fn_kern_spielbar"]
        t = texte(fehler(pruefe(d)))
        self.assertIn("laengste Kette", t)

    def test_falsches_ende(self):
        d = copy.deepcopy(ECHT)
        d["kritischer_pfad"]["kette"] = d["kritischer_pfad"]["kette"][:-1]
        self.assertTrue(any("nicht beim Ziel" in b.text for b in fehler(pruefe(d))))

    def test_laengste_kette_einfach(self):
        kanten = {"a": [], "b": ["a"], "c": ["a"], "d": ["b", "c"], "e": ["d", "a"]}
        self.assertEqual(vf.laengste_kette(kanten, "e"), ["a", "b", "d", "e"])

    def test_zyklus_finden(self):
        self.assertIsNotNone(vf.finde_zyklus({"a": ["b"], "b": ["a"]}))
        self.assertIsNone(vf.finde_zyklus({"a": [], "b": ["a"]}))


class Listen(unittest.TestCase):
    def test_widerspruch_gleiche_kapitel(self):
        d = copy.deepcopy(ECHT)
        d["widersprueche"][0]["kapitel_b"] = d["widersprueche"][0]["kapitel_a"]
        self.assertTrue(any("zwei Seiten" in b.text for b in fehler(pruefe(d))))

    def test_widerspruch_unbekanntes_kapitel(self):
        d = copy.deepcopy(ECHT)
        d["widersprueche"][0]["kapitel_a"] = "K42"
        self.assertTrue(any("K42" in b.text for b in fehler(pruefe(d))))

    def test_widerspruch_ohne_vorschlag(self):
        d = copy.deepcopy(ECHT)
        d["widersprueche"][0]["vorschlag"] = " "
        self.assertTrue(any("'vorschlag' ist leer" in b.text for b in fehler(pruefe(d))))

    def test_entscheidung_unbekannte_funktion(self):
        d = copy.deepcopy(ECHT)
        d["entscheidungen"][0]["funktionen"] = ["fn_nicht_da"]
        self.assertTrue(any("fn_nicht_da" in b.text for b in fehler(pruefe(d))))

    def test_entscheidung_unbekannter_meilenstein(self):
        d = copy.deepcopy(ECHT)
        d["entscheidungen"][0]["blockiert_meilenstein"] = "M0"
        self.assertTrue(any("unbekannter Meilenstein" in b.text for b in fehler(pruefe(d))))

    def test_vorbild_falsches_urteil(self):
        d = copy.deepcopy(ECHT)
        d["vorbilder"][0]["urteil"] = "egal"
        self.assertTrue(any("Urteil" in b.text for b in fehler(pruefe(d))))

    def test_vorbild_haben_ohne_funktion(self):
        d = copy.deepcopy(ECHT)
        v = next(x for x in d["vorbilder"] if x["urteil"] == "haben")
        v["funktionen"] = []
        self.assertTrue(any("nennt keine Funktion" in b.text for b in fehler(pruefe(d))))

    def test_listen_id_doppelt_mit_funktion(self):
        d = copy.deepcopy(ECHT)
        d["widersprueche"][0]["id"] = "fn_kalender"
        self.assertTrue(any("doppelt" in b.text for b in fehler(pruefe(d))))


class Datei(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def schreibe(self, inhalt: bytes) -> str:
        pfad = os.path.join(self.tmp, "funktionen.json")
        with open(pfad, "wb") as fh:
            fh.write(inhalt)
        return pfad

    def test_crlf_ist_fehler(self):
        _, befunde = vf.lies_json_roh(self.schreibe(b'{"a": 1}\r\n'))
        self.assertTrue(any("CR" in b.text for b in befunde))

    def test_bom_ist_fehler(self):
        _, befunde = vf.lies_json_roh(self.schreibe(b'\xef\xbb\xbf{"a": 1}\n'))
        self.assertTrue(any("BOM" in b.text for b in befunde))

    def test_kaputtes_json(self):
        daten, befunde = vf.lies_json_roh(self.schreibe(b'{"a": }\n'))
        self.assertIsNone(daten)
        self.assertTrue(fehler(befunde))

    def test_echte_datei_ist_lf_utf8(self):
        with open(os.path.join(BASIS, vf.DATEI), "rb") as fh:
            roh = fh.read()
        self.assertNotIn(b"\r", roh)
        self.assertFalse(roh.startswith(b"\xef\xbb\xbf"))
        roh.decode("utf-8")


if __name__ == "__main__":
    unittest.main()
