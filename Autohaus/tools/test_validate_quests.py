#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_quests.py (K4). Nur Standardbibliothek.

Aufruf: python3 tools/test_validate_quests.py   (oder python3 -m unittest tools/test_validate_quests.py)

Die Tests laden die echten Projektdaten einmal und veraendern dann Kopien von daten/quests.json,
damit jede Regel des Pruefers einzeln nachweislich anschlaegt.
"""

from __future__ import annotations

import copy
import json
import os
import shutil
import sys
import tempfile
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import validate_quests as vq  # noqa: E402

BASIS = os.path.dirname(HIER)


def _fehler(befunde, teil=None):
    return [b for b in befunde if b.stufe == vq.FEHLER and (teil is None or teil in b.text)]


class Grundlage(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.kontext = vq.lade_kontext(BASIS)
        with open(os.path.join(BASIS, "daten", "quests.json"), encoding="utf-8") as f:
            cls.original = json.load(f)

    def daten(self):
        return copy.deepcopy(self.original)

    def quest(self, daten, qid):
        return next(q for q in daten["nebenquests"] if q["id"] == qid)

    def pruefe(self, daten):
        befunde, kz = vq.pruefe(daten, self.kontext)
        return befunde, kz


class EchteDaten(Grundlage):
    def test_echte_daten_ohne_fehler(self):
        befunde, kz = self.pruefe(self.daten())
        self.assertEqual(_fehler(befunde), [], [b.zeile() for b in _fehler(befunde)])

    def test_mindestumfang(self):
        d = self.daten()
        self.assertGreaterEqual(len(d["nebenquests"]), 30)
        self.assertEqual(len(d["hauptquest"]["akte"]), 6)
        self.assertEqual({q["art"] for q in d["nebenquests"]}, set(vq.ARTEN))

    def test_datei_ueber_main_gruen(self):
        self.assertEqual(vq.main(["--kurz", "--basis", BASIS]), 0)

    def test_jede_figur_hat_beziehung(self):
        d = self.daten()
        welt = {f["id"] for f in self.kontext["welt"]["figuren"]}
        self.assertEqual({f["figur"] for f in d["figurenbeziehungen"]["figuren"]}, welt)

    def test_keine_geldquest_wiederholbar(self):
        for q in self.daten()["nebenquests"]:
            if q["wiederholbar"]:
                self.assertEqual(q["belohnung_eur"], 0, q["id"])
                self.assertTrue(all(s.get("sachwert_eur", 0) == 0 for s in q["belohnung_sonstiges"]), q["id"])

    def test_bericht_nennt_phasen(self):
        _, kz = self.pruefe(self.daten())
        zeilen = vq.bericht(kz)
        self.assertTrue(any("hinterhof" in z for z in zeilen))
        self.assertTrue(any("Woche" in z for z in zeilen))


class Wirtschaft(Grundlage):
    def test_deckel_wie_k1(self):
        # Unabhaengig nachgerechnet aus K1 (preismodell.json: fortschritt_referenz.wochengewinn_eur
        # mal belohnungsdeckel.quest_anteil_am_wochengewinn, grosse Quest hoechstens die harte
        # Obergrenze). Frueher standen hier feste Zahlen (224, 500, 896, 3450), die bei jeder
        # Kalibrierung von K1 brachen.
        wi = vq.wirtschaft(self.kontext)
        pm = self.kontext["preismodell"]
        anteile = pm["belohnungsdeckel"]["quest_anteil_am_wochengewinn"]
        hart = pm["belohnungsdeckel"]["quest_harte_obergrenze_eur_je_stufe"]
        for stufe in pm["fortschritt_referenz"]["stufen"]:
            r = wi["rang"][stufe["id"]]
            woche = stufe["wochengewinn_eur"]
            self.assertEqual(r["deckel_klein"], round(woche * anteile["nebenquest_klein"]), stufe["id"])
            self.assertEqual(r["deckel_gross"], min(round(woche * anteile["nebenquest_gross"]),
                                                    hart.get(stufe["id"], 10 ** 9)), stufe["id"])
            self.assertEqual(r["deckel_akt"], round(woche * anteile["hauptquest_kapitel"]), stufe["id"])

    def test_phasengewinn_ist_eigenkapitalzuwachs(self):
        wi = vq.wirtschaft(self.kontext)
        self.assertEqual(wi["rang"]["hinterhof"]["phase_eur"], 37000)

    def test_rueckfall_ohne_preismodell(self):
        wi = vq.wirtschaft({"preismodell": None})
        self.assertIn("Rueckfall", wi["quelle"])
        self.assertEqual(wi["rang"]["hinterhof"]["wochengewinn"], 1493)

    def test_belohnung_ueber_deckel(self):
        d = self.daten()
        self.quest(d, "nq_kuell_papiere")["entscheidungen"][0]["optionen"][0]["belohnung_eur"] = 900
        self.assertTrue(_fehler(self.pruefe(d)[0], "ueber dem Deckel"))

    def test_belohnung_ueber_einer_woche(self):
        d = self.daten()
        q = self.quest(d, "nq_paula_flotte")
        # Eine Woche plus 1.000 EUR, gerechnet statt fest: ein fester Betrag (frueher 7.000 EUR)
        # rutscht bei jeder Kalibrierung von K1 mal ueber, mal unter eine Woche.
        woche = vq.wirtschaft(self.kontext)["rang"][q["rang_min"]]["wochengewinn"]
        q["belohnung_eur"] = woche + 1000
        self.assertTrue(_fehler(self.pruefe(d)[0], "eine Woche ehrlicher Arbeit"))

    def test_phasensumme_zu_hoch(self):
        d = self.daten()
        for q in d["nebenquests"]:
            if q["rang_min"] == "hinterhof" and q["groesse"] == "gross" \
                    and self.kontext["welt"] and not q["wiederholbar"]:
                q["belohnung_eur"] = 0
                q["belohnung_sonstiges"] = [{"art": "sachleistung", "text_de": "x", "text_en": "x",
                                             "sachwert_eur": 500, "begrenzt_auf": 1}]
        for a in d["hauptquest"]["akte"]:
            a["belohnung"]["sonstiges"] = [{"art": "sachleistung", "text_de": "x", "text_en": "x",
                                            "sachwert_eur": 890, "begrenzt_auf": 1}]
        befunde = self.pruefe(d)[0]
        self.assertTrue(_fehler(befunde, "Phase hinterhof"), [b.zeile() for b in befunde])

    def test_wiederholbar_mit_geld(self):
        d = self.daten()
        q = self.quest(d, "nq_offene_hebebuehne")
        q["groesse"] = "gross"
        q["belohnung_eur"] = 100
        q["auftraggeber"] = "udo_lenkeit"
        self.assertTrue(_fehler(self.pruefe(d)[0], "unendliche Geldquelle"))

    def test_private_figur_ohne_geld(self):
        d = self.daten()
        self.quest(d, "nq_hochzeitsauto")["belohnung_eur"] = 100
        self.assertTrue(_fehler(self.pruefe(d)[0], "privaten Figur"))

    def test_preisvorteil_muss_begrenzt_sein(self):
        d = self.daten()
        s = self.quest(d, "nq_tacho_serie")["belohnung_sonstiges"][0]
        del s["begrenzt_auf"]
        self.assertTrue(_fehler(self.pruefe(d)[0], "ohne Begrenzung"))

    def test_rang_muss_erzwungen_sein(self):
        d = self.daten()
        q = self.quest(d, "nq_paula_flotte")
        q["freischaltung"] = {"form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 25}
        self.assertTrue(_fehler(self.pruefe(d)[0], "nicht erzwungen"))

    def test_rang_vererbt_sich_ueber_vorgaenger(self):
        d = self.daten()
        befunde, _ = self.pruefe(d)
        # nq_jonas_abwerbung erbt nichts, verlangt aber Rang 2 selbst; nq_hanne_rahmenvertrag ebenso.
        self.assertEqual(_fehler(befunde, "nicht erzwungen"), [])


class Graph(Grundlage):
    def test_zyklus(self):
        d = self.daten()
        self.quest(d, "nq_coupe_herkunft")["freischaltung"] = {
            "form": "ereignis", "ereignis": "auftrag_erfuellt", "filter": {"auftrag": "nq_coupe_heimkehr"}}
        self.assertTrue(_fehler(self.pruefe(d)[0], "Zyklus"))

    def test_unbekannte_wahl(self):
        d = self.daten()
        self.quest(d, "nq_teichmann_kette")["freischaltung"]["filter"]["wahl"] = "gibt_es_nicht"
        befunde = self.pruefe(d)[0]
        self.assertTrue(_fehler(befunde, "existiert nicht"))

    def test_widerspruechliche_wahlen(self):
        d = self.daten()
        self.quest(d, "nq_leserbrief")["freischaltung"] = {"form": "und", "bedingungen": [
            {"form": "ereignis", "ereignis": "quest_entscheidung_getroffen",
             "filter": {"auftrag": "akt_3", "entscheidung": "teichmann", "wahl": "bezahlen"}},
            {"form": "ereignis", "ereignis": "quest_entscheidung_getroffen",
             "filter": {"auftrag": "akt_3", "entscheidung": "teichmann", "wahl": "anerkennen"}}]}
        befunde = self.pruefe(d)[0]
        self.assertTrue(_fehler(befunde, "zwei verschiedene Wahlen"))
        self.assertTrue(_fehler(befunde, "nicht erreichbar"))

    def test_unbekannter_verweis(self):
        d = self.daten()
        self.quest(d, "nq_jonas_pruefung")["freischaltung"]["filter"]["auftrag"] = "nq_gibt_es_nicht"
        befunde = self.pruefe(d)[0]
        self.assertTrue(_fehler(befunde, "unbekannte Quest"))

    def test_akt_kette(self):
        d = self.daten()
        d["hauptquest"]["akte"][3]["freischaltung"] = {"form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 10}
        self.assertTrue(_fehler(self.pruefe(d)[0], "nicht in jeder"))

    def test_akt_funktion_braucht_weg_ohne_geschichte(self):
        d = self.daten()
        d["hauptquest"]["akte"][0]["funktionen"][0]["ohne_geschichte_ueber"] = {
            "form": "ereignis", "ereignis": "kapitel_abgeschlossen", "filter": {"kapitel": 1}}
        self.assertTrue(_fehler(self.pruefe(d)[0], "ausserhalb der Geschichte"))

    def test_ohne_geschichte_anteil(self):
        d = self.daten()
        for q in d["nebenquests"]:
            q["freischaltung"] = {"form": "ereignis", "ereignis": "kapitel_abgeschlossen", "filter": {"kapitel": 6}}
        self.assertTrue(_fehler(self.pruefe(d)[0], "ohne Hauptgeschichte"))

    def test_alternativen_und_oder(self):
        k = {1: "akt_1"}
        t = {"form": "oder", "bedingungen": [
            {"form": "ereignis", "ereignis": "kapitel_abgeschlossen", "filter": {"kapitel": 1}},
            {"form": "statistik", "statistik": "hoechster_haendlerrang", "min": 2}]}
        alts = vq.alternativen(t, k, ["hinterhof", "kleinhaendler"])
        self.assertEqual(len(alts), 2)
        self.assertTrue(alts[0]["story"])
        self.assertEqual(alts[1]["rang"], 2)

    def test_untaetigkeit_erkannt(self):
        t = {"form": "zeitfenster", "tage": 14, "bedingung": {"form": "nicht", "bedingung": {
            "form": "ereignis", "ereignis": "person_getroffen"}}}
        self.assertTrue(vq._enthaelt_untaetigkeit(t))
        self.assertFalse(vq._enthaelt_untaetigkeit({"form": "nicht", "bedingung": {
            "form": "ereignis", "ereignis": "person_getroffen"}}))


class Inhalt(Grundlage):
    def test_unbekannter_auftraggeber(self):
        d = self.daten()
        self.quest(d, "nq_preiskampf")["auftraggeber"] = "max_mustermann"
        self.assertTrue(_fehler(self.pruefe(d)[0], "max_mustermann"))

    def test_unbekannter_ort(self):
        d = self.daten()
        self.quest(d, "nq_preiskampf")["ort"] = "mondbasis"
        self.assertTrue(_fehler(self.pruefe(d)[0], "mondbasis"))

    def test_ungueltiger_trigger(self):
        d = self.daten()
        self.quest(d, "nq_preiskampf")["freischaltung"] = {"form": "ereignis", "ereignis": "gibt_es_nicht"}
        self.assertTrue(_fehler(self.pruefe(d)[0], "steht nicht im Kanon"))

    def test_englisch_fehlt(self):
        d = self.daten()
        self.quest(d, "nq_preiskampf")["titel_en"] = ""
        self.assertTrue(_fehler(self.pruefe(d)[0], "titel_en"))

    def test_englisch_fehlt_tief(self):
        d = self.daten()
        self.quest(d, "nq_preiskampf")["entscheidungen"][0]["optionen"][0]["folgen"][0]["text_en"] = " "
        self.assertTrue(_fehler(self.pruefe(d)[0], "text_en"))

    def test_id_mit_umlaut(self):
        d = self.daten()
        self.quest(d, "nq_preiskampf")["id"] = "nq_preiskämpf"
        self.assertTrue(_fehler(self.pruefe(d)[0], "ID-Muster"))

    def test_doppelte_id(self):
        d = self.daten()
        d["nebenquests"].append(copy.deepcopy(self.quest(d, "nq_preiskampf")))
        self.assertTrue(_fehler(self.pruefe(d)[0], "doppelte ID"))

    def test_botengang(self):
        d = self.daten()
        for s in self.quest(d, "nq_hanne_billig")["schritte"]:
            s["taetigkeit"] = "beratung"
        self.assertTrue(_fehler(self.pruefe(d)[0], "Botengang"))

    def test_option_ohne_folge(self):
        d = self.daten()
        self.quest(d, "nq_preiskampf")["entscheidungen"][0]["optionen"][0]["folgen"] = []
        self.assertTrue(_fehler(self.pruefe(d)[0], "ohne Folgen"))

    def test_zu_wenige_quests(self):
        d = self.daten()
        d["nebenquests"] = d["nebenquests"][:5]
        befunde = self.pruefe(d)[0]
        self.assertTrue(_fehler(befunde, "verlangt sind 30"))

    def test_modell_unbekannt(self):
        d = self.daten()
        self.quest(d, "nq_hochzeitsauto")["modell"] = "fantasie_modell"
        self.assertTrue(_fehler(self.pruefe(d)[0], "fantasie_modell"))


class Figuren(Grundlage):
    def figur(self, d, fid):
        return next(f for f in d["figurenbeziehungen"]["figuren"] if f["figur"] == fid)

    def test_figur_fehlt(self):
        d = self.daten()
        d["figurenbeziehungen"]["figuren"] = [f for f in d["figurenbeziehungen"]["figuren"] if f["figur"] != "paula_renk"]
        self.assertTrue(_fehler(self.pruefe(d)[0], "paula_renk"))

    def test_private_figur_ohne_preiswirkung(self):
        d = self.daten()
        w = self.figur(d, "tarek_sonnberg")["wirkungen"][0]
        w["art"] = "preis"
        w["begrenzt_auf"] = 3
        self.assertTrue(_fehler(self.pruefe(d)[0], "Private Figur mit Preiswirkung"))

    def test_preiswirkung_begrenzt(self):
        d = self.daten()
        del self.figur(d, "ilka_marosch")["wirkungen"][1]["begrenzt_auf"]
        self.assertTrue(_fehler(self.pruefe(d)[0], "Preiswirkung ohne Begrenzung"))

    def test_kein_verlust_durch_pause(self):
        d = self.daten()
        self.figur(d, "hanne_pries")["verlieren_durch"][0]["trigger"] = {
            "form": "zeitfenster", "tage": 28, "bedingung": {"form": "nicht", "bedingung": {
                "form": "ereignis", "ereignis": "person_getroffen", "filter": {"person": "hanne_pries"}}}}
        self.assertTrue(_fehler(self.pruefe(d)[0], "Untaetigkeit"))

    def test_unbekannte_achse(self):
        d = self.daten()
        self.figur(d, "hanne_pries")["achsen"].append("zuneigung")
        self.assertTrue(_fehler(self.pruefe(d)[0], "zuneigung"))

    def test_krisenhilfe_einmalig(self):
        d = self.daten()
        self.figur(d, "sibel_arlan")["wirkungen"][1]["begrenzt_auf"] = 3
        self.assertTrue(_fehler(self.pruefe(d)[0], "einmalig"))


class Datei(unittest.TestCase):
    def test_crlf_und_kaputtes_json(self):
        tmp = tempfile.mkdtemp()
        try:
            os.makedirs(os.path.join(tmp, "daten"))
            for name in ("kanon.json", "welt.json", "fahrzeuge.json", "preismodell.json"):
                shutil.copy(os.path.join(BASIS, "daten", name), os.path.join(tmp, "daten", name))
            shutil.copytree(os.path.join(BASIS, "daten", "kanon_vorschlaege"),
                            os.path.join(tmp, "daten", "kanon_vorschlaege"))
            with open(os.path.join(BASIS, "daten", "quests.json"), encoding="utf-8") as f:
                text = f.read()
            ziel = os.path.join(tmp, "daten", "quests.json")
            with open(ziel, "w", encoding="utf-8", newline="") as f:
                f.write(text.replace("\n", "\r\n"))
            befunde, _ = vq.pruefe_datei(tmp)
            self.assertTrue(_fehler(befunde, "LF"))
            with open(ziel, "w", encoding="utf-8") as f:
                f.write("{kaputt")
            befunde, _ = vq.pruefe_datei(tmp)
            self.assertTrue(_fehler(befunde, "JSON"))
        finally:
            shutil.rmtree(tmp)


if __name__ == "__main__":
    unittest.main(verbosity=1)
