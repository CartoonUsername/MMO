#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_meilensteine.py (Kapitel 06).

Aufruf: cd Autohaus && python3 -m unittest tools.test_validate_meilensteine
     oder python3 tools/test_validate_meilensteine.py
"""

from __future__ import annotations

import copy
import json
import os
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import validate_meilensteine as vm  # noqa: E402

BASIS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def _lade_echte_daten() -> dict:
    with open(os.path.join(BASIS, vm.DATEI), encoding="utf-8") as f:
        return json.load(f)


ECHT = _lade_echte_daten()


def pruefe(daten: dict, fremde: set | None = None, erfolge: set | None = None) -> list:
    ereignisse = {"neue_entscheidungsart_eingefuehrt", "tag_abgeschlossen", "mangel_verschwiegen", "mangel_offengelegt",
                  "mangel_entdeckt", "verhandlung_geschlossen", "spiel_geladen", "wiedereinstiegskarte_gezeigt"}
    statistiken = {"rohertrag_mittel", "handelsspanne_mittel", "umsatzrendite"}
    if erfolge is None:
        erfolge = {"erster_tagesabschluss", "kapitel_eins", "erster_verkauf"}
    return vm.pruefe_daten(daten, fremde or set(), ereignisse, statistiken, erfolge)


def fehler(befunde: list) -> list:
    return [b for b in befunde if b.stufe == vm.FEHLER]


def texte(befunde: list) -> str:
    return "\n".join(repr(b) for b in befunde)


def meilenstein(daten: dict, mid: str) -> dict:
    return next(m for m in daten["meilensteine"] if m["id"] == mid)


def paket(daten: dict, aid: str) -> dict:
    for m in daten["meilensteine"]:
        for a in m["arbeitspakete"]:
            if a["id"] == aid:
                return a
    raise KeyError(aid)


class EchteDatei(unittest.TestCase):
    def test_echte_datei_fehlerfrei(self):
        befunde, daten = vm.pruefe_meilensteine(BASIS)
        self.assertIsNotNone(daten)
        self.assertEqual(fehler(befunde), [], texte(befunde))

    def test_main_exit_null(self):
        self.assertEqual(vm.main(["--basis", BASIS, "--kurz"]), 0)

    def test_sieben_meilensteine_m0_bis_m6(self):
        self.assertEqual([m["kuerzel"] for m in ECHT["meilensteine"]], [f"M{i}" for i in range(7)])

    def test_m1_und_m4_sind_entscheidungsstellen(self):
        stellen = {m["kuerzel"] for m in ECHT["meilensteine"] if m.get("entscheidungsstelle")}
        self.assertEqual(stellen, {"M1", "M4"})

    def test_v8_musterrechnung_im_m1(self):
        texte_m1 = " ".join(k["text"] for k in meilenstein(ECHT, "m1_regelkern")["abnahmekriterien"])
        self.assertIn("V8-Musterrechnung", texte_m1)

    def test_kein_early_access_termin(self):
        ids = {t["id"] for t in ECHT["steam"]["termine"]}
        self.assertFalse(any("early" in i for i in ids), "F16-Standard ist Demo statt Early Access")

    def test_jeder_kostenpflichtige_posten_gekennzeichnet(self):
        for k in ECHT["kostenposten"]:
            if k["eur"] > 0:
                self.assertTrue(k["kostenpflichtig"], k["id"])

    def test_szenarien_steigen(self):
        werte = [vm.rechne_szenario(ECHT, s)["nach_steuern_eur"] for s in ECHT["einnahmen_szenarien"]]
        self.assertEqual(werte, sorted(werte))

    def test_netto_je_einheit_nachgerechnet(self):
        # 19,99 / 1,19 * 0,70 * 0,92 * 0,70 = 7,5727 EUR
        r = vm.rechne_szenario(ECHT, ECHT["einnahmen_szenarien"][0])
        self.assertAlmostEqual(r["netto_je_einheit_eur"], 7.5727, places=3)


class Datei(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        os.makedirs(os.path.join(self.tmp, "daten"))

    def tearDown(self):
        shutil.rmtree(self.tmp)

    def schreibe(self, inhalt: bytes) -> str:
        pfad = os.path.join(self.tmp, "daten", "meilensteine.json")
        with open(pfad, "wb") as f:
            f.write(inhalt)
        return pfad

    def test_crlf_ist_fehler(self):
        pfad = self.schreibe(b'{"a": 1}\r\n')
        _, befunde = vm.lies_json_roh(pfad)
        self.assertTrue(any("CR" in b.text for b in befunde))

    def test_bom_ist_fehler(self):
        pfad = self.schreibe(b'\xef\xbb\xbf{"a": 1}\n')
        _, befunde = vm.lies_json_roh(pfad)
        self.assertTrue(any("BOM" in b.text for b in befunde))

    def test_kaputtes_json(self):
        pfad = self.schreibe(b'{"a": }\n')
        daten, befunde = vm.lies_json_roh(pfad)
        self.assertIsNone(daten)
        self.assertTrue(fehler(befunde))


class Kopf(unittest.TestCase):
    def test_fehlender_block(self):
        d = copy.deepcopy(ECHT)
        del d["steam"]
        self.assertIn("Pflichtblock 'steam'", texte(pruefe(d)))

    def test_falsches_kapitel(self):
        d = copy.deepcopy(ECHT)
        d["kapitel"] = "K6"
        self.assertTrue(fehler(pruefe(d)))


class Ids(unittest.TestCase):
    def test_doppelte_id(self):
        d = copy.deepcopy(ECHT)
        paket(d, "ap_textmodus")["id"] = "ap_godot_47"
        self.assertIn("doppelte ID 'ap_godot_47'", texte(pruefe(d)))

    def test_kollision_mit_kanon(self):
        self.assertIn("gibt es schon", texte(pruefe(copy.deepcopy(ECHT), fremde={"m1_regelkern"})))

    def test_id_konvention(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m6_release")["risiken"][0]["id"] = "Ri-Gross"
        self.assertIn("Konvention", texte(pruefe(d)))


class Abhaengigkeiten(unittest.TestCase):
    def test_unbekannter_meilenstein(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m2_spielbarer_kern")["abhaengigkeiten"].append("m9_gibt_es_nicht")
        self.assertIn("kein Meilenstein", texte(pruefe(d)))

    def test_unbekanntes_paket(self):
        d = copy.deepcopy(ECHT)
        paket(d, "ap_spielstand")["abhaengigkeiten"].append("ap_fehlt")
        self.assertIn("'ap_fehlt' ist kein Arbeitspaket", texte(pruefe(d)))

    def test_zyklus_meilensteine(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m1_regelkern")["abhaengigkeiten"].append("m3_tiefe")
        self.assertIn("Zyklus", texte(pruefe(d)))

    def test_zyklus_arbeitspakete(self):
        d = copy.deepcopy(ECHT)
        paket(d, "ap_godot_47")["abhaengigkeiten"].append("ap_replays_bots")
        self.assertIn("Zyklus", texte(pruefe(d)))

    def test_selbstbezug(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m4_vertical_slice")["abhaengigkeiten"].append("m4_vertical_slice")
        self.assertIn("von sich selbst", texte(pruefe(d)))

    def test_paket_haengt_an_spaeterem_meilenstein(self):
        d = copy.deepcopy(ECHT)
        paket(d, "ap_kern_basis")["abhaengigkeiten"].append("ap_onboarding")
        self.assertIn("nicht vor m1_regelkern", texte(pruefe(d)))

    def test_zyklusfinder_direkt(self):
        self.assertIsNone(vm.finde_zyklus({"a": ["b"], "b": []}))
        self.assertEqual(vm.finde_zyklus({"a": ["b"], "b": ["a"]}), ["a", "b", "a"])


class Kriterien(unittest.TestCase):
    def grund(self) -> dict:
        return {"id": "ak_x", "text": "Mindestens 4 von 5 Testern schliessen den ersten Tag ab",
                "messgroesse": "tester", "vergleich": ">=", "zielwert": 4, "einheit": "personen",
                "messmethode": "Spieltest T2 beobachten"}

    def test_gutes_kriterium(self):
        self.assertEqual(vm.kriterium_problem(self.grund()), [])

    def test_leerer_text(self):
        k = self.grund()
        k["text"] = "  "
        self.assertIn("leer", vm.kriterium_problem(k)[0])

    def test_reines_adjektiv(self):
        for text in ("stabil", "Das Spiel ist stabil und flüssig", "gut", "sehr intuitiv"):
            k = self.grund()
            k["text"] = text
            self.assertTrue(any("Adjektiv" in p for p in vm.kriterium_problem(k)), text)

    def test_weiches_wort_ohne_zahl(self):
        k = self.grund()
        k["text"] = "Die Oberflaeche fuehlt sich fuer alle Tester angenehm und intuitiv an"
        self.assertTrue(any("weiches Wort" in p for p in vm.kriterium_problem(k)))

    def test_weiches_wort_mit_zahl_erlaubt(self):
        k = self.grund()
        k["text"] = "Das Spiel laeuft stabil mit unter 1 Absturz je 20 Spielstunden"
        self.assertEqual(vm.kriterium_problem(k), [])

    def test_zu_kurz(self):
        k = self.grund()
        k["text"] = "Tests gruen"
        self.assertTrue(any("zu kurz" in p for p in vm.kriterium_problem(k)))

    def test_fehlende_messgroesse_vergleich_zahl_methode(self):
        k = self.grund()
        k.update(messgroesse="", vergleich="ungefaehr", zielwert="viele", einheit="", messmethode="")
        probleme = " ".join(vm.kriterium_problem(k))
        for teil in ("messgroesse", "vergleich", "zielwert", "einheit", "messmethode"):
            self.assertIn(teil, probleme)

    def test_meilenstein_ohne_kriterien(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m5_demo")["abnahmekriterien"] = []
        self.assertIn("keine Abnahmekriterien", texte(pruefe(d)))

    def test_unbekanntes_kanon_ereignis(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m2_spielbarer_kern")["abnahmekriterien"][1]["kanon_ereignisse"] = ["gibt_es_nicht"]
        self.assertIn("Kanon-Ereignis 'gibt_es_nicht'", texte(pruefe(d)))

    def test_unbekannte_statistik(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m1_regelkern")["abnahmekriterien"][3]["kanon_statistiken"] = ["erfunden"]
        self.assertIn("Kanon-Statistik 'erfunden'", texte(pruefe(d)))

    def test_unbekannter_erfolg(self):
        self.assertIn("nicht in daten/erfolge.json", texte(pruefe(copy.deepcopy(ECHT), erfolge={"anderer"})))

    def test_entscheidungsstelle_ohne_text(self):
        d = copy.deepcopy(ECHT)
        del meilenstein(d, "m4_vertical_slice")["entscheidung"]
        self.assertIn("Entscheidungsstelle ohne Text", texte(pruefe(d)))


class Summen(unittest.TestCase):
    def test_falsche_meilensteinsumme(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m3_tiefe")["aufwand_wochen"]["mittel"] += 1
        self.assertIn("aufwand_wochen.mittel", texte(pruefe(d)))

    def test_falsche_gesamtsumme(self):
        d = copy.deepcopy(ECHT)
        d["summe_aufwand_wochen"]["max"] = 1
        self.assertIn("summe_aufwand_wochen", texte(pruefe(d)))

    def test_min_groesser_mittel(self):
        d = copy.deepcopy(ECHT)
        paket(d, "ap_ton")["wochen"]["min"] = 5
        self.assertIn("min <= mittel <= max", texte(pruefe(d)))

    def test_summen_rechnung(self):
        s = vm.summen(ECHT)
        self.assertEqual(s["m0_konzept"], {"min": 0, "mittel": 0, "max": 0})
        self.assertAlmostEqual(sum(v["mittel"] for v in s.values()), ECHT["summe_aufwand_wochen"]["mittel"])


class Steam(unittest.TestCase):
    def test_pflichtregel_verletzt_ist_fehler(self):
        d = copy.deepcopy(ECHT)
        termin = next(t for t in d["steam"]["termine"] if t["id"] == "st_direct_gebuehr")
        termin.update(bezug="m6_release", punkt="ende", versatz_wochen=-5)
        self.assertIn("sr_dreissig_tage", texte(fehler(pruefe(d))))

    def test_empfehlung_verletzt_ist_warnung(self):
        d = copy.deepcopy(ECHT)
        termin = next(t for t in d["steam"]["termine"] if t["id"] == "st_store_seite_live")
        termin.update(bezug="m6_release", punkt="beginn", versatz_wochen=0)
        befunde = pruefe(d)
        self.assertTrue(any(b.stufe == vm.WARNUNG and "sr_seite_frueh" in b.ort for b in befunde), texte(befunde))

    def test_unbekannter_bezug(self):
        d = copy.deepcopy(ECHT)
        d["steam"]["termine"][0]["bezug"] = "m7_nirgends"
        self.assertIn("kein Meilenstein", texte(pruefe(d)))

    def test_regel_auf_unbekannten_termin(self):
        d = copy.deepcopy(ECHT)
        d["steam"]["regeln"][0]["von"] = "st_gibt_es_nicht"
        self.assertIn("kein Steam-Termin", texte(pruefe(d)))

    def test_termin_vor_heute(self):
        d = copy.deepcopy(ECHT)
        d["steam"]["termine"][0].update(bezug="m1_regelkern", punkt="beginn", versatz_wochen=-3)
        self.assertIn("vor heute", texte(pruefe(d)))

    def test_kalender_folgt_abhaengigkeiten(self):
        kal = vm.kalender(ECHT)
        self.assertEqual(kal["m1_regelkern"][0], 0)
        self.assertAlmostEqual(kal["m2_spielbarer_kern"][0], kal["m1_regelkern"][1])
        self.assertAlmostEqual(kal["m1_regelkern"][1], 11.5 * vm.kalenderfaktor(ECHT))

    def test_mehr_wochenstunden_verkuerzen_den_kalender(self):
        d = copy.deepcopy(ECHT)
        d["planung"]["wochenstunden"] = 40
        self.assertLess(vm.kalender(d)["m6_release"][1], vm.kalender(ECHT)["m6_release"][1])


class Geld(unittest.TestCase):
    def test_falsches_szenario(self):
        d = copy.deepcopy(ECHT)
        d["einnahmen_szenarien"][1]["ergebnis"]["nach_steuern_eur"] += 100
        self.assertIn("nachgerechnet", texte(pruefe(d)))

    def test_kosten_ohne_herkunft(self):
        d = copy.deepcopy(ECHT)
        d["kostenposten"][0]["herkunft"] = ""
        self.assertIn("herkunft fehlt", texte(pruefe(d)))

    def test_betrag_nicht_als_kostenpflichtig(self):
        d = copy.deepcopy(ECHT)
        d["kostenposten"][0]["kostenpflichtig"] = False
        self.assertIn("nicht als kostenpflichtig", texte(pruefe(d)))

    def test_unbekannter_kostenposten_im_szenario(self):
        d = copy.deepcopy(ECHT)
        d["einnahmen_szenarien"][0]["kostenposten"].append("kp_yacht")
        self.assertIn("'kp_yacht' unbekannt", texte(pruefe(d)))

    def test_zu_wenige_szenarien(self):
        d = copy.deepcopy(ECHT)
        d["einnahmen_szenarien"] = d["einnahmen_szenarien"][:2]
        self.assertIn("drei Szenarien", texte(pruefe(d)))

    def test_gewerbesteuer_unter_freibetrag_null(self):
        r = vm.rechne_szenario(ECHT, ECHT["einnahmen_szenarien"][0])
        self.assertEqual(r["gewerbesteuer_eur"], 0)

    def test_gewerbesteuer_bei_hebesatz_400_voll_angerechnet(self):
        sz = ECHT["einnahmen_szenarien"][1]
        r = vm.rechne_szenario(ECHT, sz)
        self.assertGreater(r["gewerbesteuer_eur"], 0)
        self.assertAlmostEqual(r["steuern_gesamt_eur"], r["gewinn_vor_steuern_eur"] * sz["est_satz"], places=6)

    def test_steam_anteil_wirkt(self):
        d = copy.deepcopy(ECHT)
        d["einnahmen_annahmen"]["steam_anteil"] = 0.0
        hoeher = vm.rechne_szenario(d, d["einnahmen_szenarien"][0])["netto_je_einheit_eur"]
        self.assertAlmostEqual(hoeher * 0.7, vm.rechne_szenario(ECHT, ECHT["einnahmen_szenarien"][0])["netto_je_einheit_eur"])


class Risiken(unittest.TestCase):
    def test_risiko_ohne_gegenmassnahme(self):
        d = copy.deepcopy(ECHT)
        d["risiken"][0]["gegenmassnahme"] = ""
        self.assertIn("'gegenmassnahme' fehlt", texte(pruefe(d)))

    def test_meilenstein_ohne_risiko(self):
        d = copy.deepcopy(ECHT)
        meilenstein(d, "m2_spielbarer_kern")["risiken"] = []
        self.assertIn("keine Risiken", texte(pruefe(d)))

    def test_falsche_wahrscheinlichkeit(self):
        d = copy.deepcopy(ECHT)
        d["risiken"][0]["wahrscheinlichkeit"] = "vielleicht"
        self.assertIn("wahrscheinlichkeit", texte(pruefe(d)))


if __name__ == "__main__":
    unittest.main()
