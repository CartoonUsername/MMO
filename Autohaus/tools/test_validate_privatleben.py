# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_privatleben.py.

Grundsatz wie bei den anderen Pruefern: jeder Test, der eine Pruefung behauptet, baut den Fehler
absichtlich ein und prueft, ob er gefunden wird. Dazu kommen Tests gegen die echten Dateien, damit
auffaellt, wenn jemand daten/privatleben.json von Hand kaputt macht.

Aufruf:
    cd /home/user/MMO/Autohaus
    python3 -m unittest discover -s tools -t tools
    python3 -m unittest tools.test_validate_privatleben
"""

from __future__ import annotations

import copy
import io
import json
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import validate_privatleben as vp  # noqa: E402
from kanon_lib import lade_kanon  # noqa: E402

PROJEKT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lade(relativ: str) -> dict:
    with open(os.path.join(PROJEKT, relativ), "r", encoding="utf-8") as f:
        return json.load(f)


DATEN = lade(vp.DATEI)
KANON = lade_kanon(PROJEKT)
WELT = lade(vp.WELT_DATEI)
ERFOLGE = vp.lies_optional(PROJEKT, vp.ERFOLGE_DATEI)
VERHANDLUNG = vp.lies_optional(PROJEKT, vp.VERHANDLUNG_DATEI)
BETRIEB = vp.lies_optional(PROJEKT, vp.BETRIEB_DATEI)
PREISMODELL = vp.lies_optional(PROJEKT, vp.PREISMODELL_DATEI)


def fehler(befunde, teil: str = "") -> list:
    return [b for b in befunde if b.stufe == vp.FEHLER and teil in str(b)]


def erfolg(daten: dict, eid: str) -> dict:
    return next(e for e in daten["erfolge_privat"] if e["id"] == eid)


def wohnstufe(daten: dict, wid: str) -> dict:
    return next(w for w in daten["wohnstufen"] if w["id"] == wid)


class EchteDateien(unittest.TestCase):
    """Die echten Dateien muessen gruen sein."""

    def test_gesamtpruefung_ohne_fehler(self):
        befunde, rechnung, _ = vp.pruefe_privatleben(PROJEKT)
        self.assertEqual(fehler(befunde), [], "\n".join(map(str, fehler(befunde))))
        self.assertTrue(rechnung.get("tabellen"))

    def test_main_exit_null(self):
        with redirect_stdout(io.StringIO()) as aus:
            code = vp.main(["--basis", PROJEKT])
        self.assertEqual(code, 0, aus.getvalue())
        self.assertIn("IN ORDNUNG", aus.getvalue())

    def test_erfolgszahl_im_rahmen(self):
        self.assertTrue(vp.ERFOLGE_MIN <= len(DATEN["erfolge_privat"]) <= vp.ERFOLGE_MAX)

    def test_keine_kollision_mit_k3(self):
        if ERFOLGE is None:
            self.skipTest("erfolge.json fehlt")
        k3 = {e["id"] for e in ERFOLGE["erfolge"]}
        self.assertFalse(k3 & {e["id"] for e in DATEN["erfolge_privat"]})

    def test_alle_bedingungen_gueltig(self):
        self.assertEqual(fehler(vp.pruefe_bedingungen(DATEN, KANON, WELT)), [])


class Erholungsrechnung(unittest.TestCase):
    """Der Zustandsautomat und die Obergrenzen."""

    WIRKUNG = {1: 10.0, 0: 0.0, -1: -20.0, -2: -45.0}
    HOF = {"arbeitsabende_bis_angespannt": 3, "arbeitsabende_bis_erschoepft": 5, "ruheabende_fuer_ausgeruht": 2}

    def test_durcharbeiten_landet_bei_erschoepft(self):
        self.assertAlmostEqual(vp.simuliere("AAAAAAA", self.HOF, self.WIRKUNG), -45.0)

    def test_jeden_abend_frei_ist_ausgeruht(self):
        self.assertAlmostEqual(vp.simuliere("RRRRRRR", self.HOF, self.WIRKUNG), 10.0)

    def test_mindestweg_in_der_hofwohnung_ohne_abzug(self):
        self.assertAlmostEqual(vp.simuliere("AARAAAR", self.HOF, self.WIRKUNG), 0.0)

    def test_modus_aus_ist_immer_normal(self):
        self.assertEqual(vp.simuliere("AAAAAAA", self.HOF, self.WIRKUNG, untergrenze=0), 0.0)

    def test_modus_leicht_hat_boden_angespannt(self):
        self.assertAlmostEqual(vp.simuliere("AAAAAAA", self.HOF, self.WIRKUNG, untergrenze=-1), -20.0)

    def test_pflicht_ruheabende_hofwohnung_eins(self):
        self.assertEqual(vp.pflicht_ruheabende(self.HOF, self.WIRKUNG, -2), 1)

    def test_rechnung_echte_daten_unter_den_grenzen(self):
        befunde, r = vp.pruefe_erholung(DATEN, KANON, VERHANDLUNG)
        self.assertEqual(fehler(befunde), [])
        g = DATEN["erholung"]["obergrenzen"]
        self.assertLessEqual(r["spitzenwirkung_pp"], g["spitzenwirkung_pp"])
        self.assertLessEqual(r["max_freizeitvorsprung_pp"], g["freizeitvorsprung_pp"])
        self.assertLessEqual(r["max_pflicht_ruheabende"], g["pflicht_ruheabende_je_woche"])
        self.assertLessEqual(r["max_dauerarbeit_nachteil_pp"], g["dauerarbeit_nachteil_pp"])

    def test_zu_starker_bestzustand_wird_gefunden(self):
        d = copy.deepcopy(DATEN)
        next(z for z in d["erholung"]["zustaende"] if z["id"] == "ausgeruht")["wirkung"]["inspektion_erkennbarkeit_pp"] = 0
        next(z for z in d["erholung"]["zustaende"] if z["id"] == "ausgeruht")["wirkung"]["verhandlung_zugestaendnisbudget_pp"] = 20
        next(z for z in d["erholung"]["zustaende"] if z["id"] == "ausgeruht")["obergrenze_betrag_pp"] = 20
        befunde, _ = vp.pruefe_erholung(d, KANON, None)
        self.assertTrue(fehler(befunde, "Spitzenwirkung"))

    def test_abweichung_von_k2_wird_gefunden(self):
        if VERHANDLUNG is None:
            self.skipTest("verhandlung.json fehlt")
        d = copy.deepcopy(DATEN)
        next(z for z in d["erholung"]["zustaende"] if z["id"] == "erschoepft")["wirkung"]["verhandlung_zugestaendnisbudget_pp"] = -15
        befunde, _ = vp.pruefe_erholung(d, KANON, VERHANDLUNG)
        self.assertTrue(fehler(befunde, "verhandlung.json"))

    def test_harte_wohnstufe_macht_freizeit_zur_pflicht(self):
        d = copy.deepcopy(DATEN)
        w = wohnstufe(d, "hofwohnung")["wirkung"]
        w["arbeitsabende_bis_angespannt"] = 1
        w["arbeitsabende_bis_erschoepft"] = 2
        befunde, _ = vp.pruefe_erholung(d, KANON, None)
        self.assertTrue(fehler(befunde, "Pflicht") or fehler(befunde, "freie Abende"))

    def test_zuschlag_aus_wohnung_verboten(self):
        d = copy.deepcopy(DATEN)
        wohnstufe(d, "haus_birkenhang")["wirkung"]["zuschlag_pp"] = 5
        befunde, _ = vp.pruefe_erholung(d, KANON, None)
        self.assertTrue(fehler(befunde, "zuschlag_pp"))

    def test_inspektionsbonus_ausserhalb_k9(self):
        d = copy.deepcopy(DATEN)
        next(z for z in d["erholung"]["zustaende"] if z["id"] == "ausgeruht")["wirkung"]["inspektion_erkennbarkeit_pp"] = 5
        befunde, _ = vp.pruefe_erholung(d, KANON, None)
        self.assertTrue(fehler(befunde, "K9-Spanne"))

    def test_zustaende_muessen_kanon_entsprechen(self):
        d = copy.deepcopy(DATEN)
        d["erholung"]["zustaende"][0]["id"] = "munter"
        befunde, _ = vp.pruefe_erholung(d, KANON, None)
        self.assertTrue(fehler(befunde, "Kanon"))


class Geld(unittest.TestCase):

    def pruefe(self, d):
        return vp.pruefe_geld(d, BETRIEB, PREISMODELL)[0]

    def test_echte_daten_ohne_fehler(self):
        self.assertEqual(fehler(self.pruefe(DATEN)), [])

    def test_rueckfluss_einer_privatausgabe(self):
        d = copy.deepcopy(DATEN)
        d["privatausgaben"][0]["geld_rueckfluss_eur"] = 50
        self.assertTrue(fehler(self.pruefe(d), "geld_rueckfluss_eur"))

    def test_einnahmefeld_verboten(self):
        d = copy.deepcopy(DATEN)
        d["hobbys"][0]["ertrag_eur"] = 100
        self.assertTrue(fehler(self.pruefe(d), "bringt Geld ein"))

    def test_wohnung_mit_wertsteigerung(self):
        d = copy.deepcopy(DATEN)
        w = wohnstufe(d, "haus_birkenhang")
        w["rueckfluss_bei_auszug"] = w["kosten"] + 1
        self.assertTrue(fehler(self.pruefe(d), "rueckfluss_bei_auszug"))

    def test_verbotene_wirkung_im_text(self):
        d = copy.deepcopy(DATEN)
        d["privatausgaben"][0]["wirkung"] = "Das Tor bringt mehr Kunden auf den Hof."
        self.assertTrue(fehler(self.pruefe(d), "Leitplanke 6"))

    def test_falsches_dienstwagenbeispiel(self):
        d = copy.deepcopy(DATEN)
        d["eigenes_fahrzeug"]["kapitalbindung"]["beispiel"]["summe_eur_je_marktmonat"] = 100
        self.assertTrue(fehler(self.pruefe(d), "summe_eur_je_marktmonat"))

    def test_privatwagen_mit_gewinn(self):
        d = copy.deepcopy(DATEN)
        next(v for v in d["eigenes_fahrzeug"]["varianten"] if v["id"] == "privatwagen")["rueckgabe"] = "marktwert"
        self.assertTrue(fehler(self.pruefe(d), "Gewinn"))

    def test_wohnstufe_zu_teuer_fuer_mindestrang(self):
        if not vp.entnahmen(BETRIEB, PREISMODELL):
            self.skipTest("keine Entnahmedaten")
        d = copy.deepcopy(DATEN)
        wohnstufe(d, "wohnung_seeweg")["mindestrang"] = "hinterhof"
        self.assertTrue(fehler(self.pruefe(d), "Privatkasse"))


class Erfolge(unittest.TestCase):

    def pruefe(self, d):
        return vp.pruefe_erfolge(d, KANON, ERFOLGE)

    def test_id_kollision_mit_k3(self):
        if ERFOLGE is None:
            self.skipTest("erfolge.json fehlt")
        d = copy.deepcopy(DATEN)
        d["erfolge_privat"][0]["id"] = ERFOLGE["erfolge"][0]["id"]
        self.assertTrue(fehler(self.pruefe(d), "kollidiert"))

    def test_wortgleiche_bedingung_wie_k3(self):
        if ERFOLGE is None:
            self.skipTest("erfolge.json fehlt")
        d = copy.deepcopy(DATEN)
        d["erfolge_privat"][0]["bedingung"] = copy.deepcopy(
            next(e for e in ERFOLGE["erfolge"] if e["id"] == "der_bleibt")["bedingung"])
        self.assertTrue(fehler(self.pruefe(d), "Doppelung"))

    def test_zaehlleiter_wird_gefunden(self):
        d = copy.deepcopy(DATEN)
        neu = copy.deepcopy(erfolg(d, "drei_menschen"))
        neu["id"] = "drei_menschen_zwei"
        for b in neu["bedingung"]["bedingungen"]:
            b["filter"]["stufe"] = 2
        d["erfolge_privat"].append(neu)
        self.assertTrue(fehler(self.pruefe(d), "Zaehlleiter"))

    def test_mengenleiter_ueber_drei(self):
        d = copy.deepcopy(DATEN)
        erfolg(d, "grenzbereich")["bedingung"]["anzahl"] = 10
        befunde = vp.pruefe_bedingungen(d, KANON, WELT)
        self.assertTrue(fehler(befunde, "Mengenleiter"))

    def test_zu_wenige_erfolge(self):
        d = copy.deepcopy(DATEN)
        d["erfolge_privat"] = d["erfolge_privat"][:5]
        self.assertTrue(fehler(self.pruefe(d), "verlangt 20 bis 30"))

    def test_pflichtfeld_fehlt(self):
        d = copy.deepcopy(DATEN)
        del d["erfolge_privat"][0]["steam_icon_hinweis"]
        self.assertTrue(fehler(self.pruefe(d), "steam_icon_hinweis"))

    def test_verborgen_nicht_erlaubt(self):
        d = copy.deepcopy(DATEN)
        d["erfolge_privat"][0]["verborgen"] = True
        self.assertTrue(fehler(self.pruefe(d), "verborgen"))

    def test_zu_viele_wohnerfolge(self):
        d = copy.deepcopy(DATEN)
        neu = copy.deepcopy(erfolg(d, "geblieben"))
        neu["id"] = "noch_ein_umzug"
        neu["bedingung"] = {"form": "ereignis", "ereignis": "wohnung_gewechselt", "filter": {"nach_ort": "haus_birkenhang"}}
        d["erfolge_privat"].append(neu)
        self.assertTrue(fehler(self.pruefe(d), "Umzug oder Ausbau"))


class Bedingungen(unittest.TestCase):

    def test_unbekanntes_ereignis(self):
        d = copy.deepcopy(DATEN)
        erfolg(d, "geblieben")["bedingung"] = {"form": "ereignis", "ereignis": "gibt_es_nicht"}
        self.assertTrue(fehler(vp.pruefe_bedingungen(d, KANON, WELT), "nicht im Kanon"))

    def test_unbekannte_person_im_filter(self):
        d = copy.deepcopy(DATEN)
        erfolg(d, "die_richtige_frage")["bedingung"]["filter"]["person"] = "oma_unbekannt"
        self.assertTrue(fehler(vp.pruefe_bedingungen(d, KANON, WELT), "keine Person"))

    def test_beziehungsstufe_vier(self):
        d = copy.deepcopy(DATEN)
        erfolg(d, "die_richtige_frage")["bedingung"]["filter"]["stufe"] = 4
        self.assertTrue(fehler(vp.pruefe_bedingungen(d, KANON, WELT), "1 bis 3"))

    def test_aufzaehlungswert_falsch(self):
        d = copy.deepcopy(DATEN)
        erfolg(d, "grenzbereich")["bedingung"]["filter"]["hobby"] = "angeln"
        self.assertTrue(fehler(vp.pruefe_bedingungen(d, KANON, WELT), "aufzaehlungen"))

    def test_unbekanntes_fest(self):
        d = copy.deepcopy(DATEN)
        erfolg(d, "hafenfest")["bedingung"]["filter"]["kennung"] = "oktoberfest"
        self.assertTrue(fehler(vp.pruefe_bedingungen(d, KANON, WELT), "Jahreskalender"))

    def test_unbekannte_wohnstufe(self):
        d = copy.deepcopy(DATEN)
        erfolg(d, "geblieben")["bedingung"]["filter"]["stufe"] = "schloss"
        self.assertTrue(fehler(vp.pruefe_bedingungen(d, KANON, WELT), "keine Wohnstufe"))


class Beziehungen(unittest.TestCase):

    def test_echte_daten(self):
        self.assertEqual(fehler(vp.pruefe_beziehungen(DATEN, KANON, WELT)), [])

    def test_kernfigur_mit_geldbedingung(self):
        d = copy.deepcopy(DATEN)
        b = next(x for x in d["beziehungen"] if x["figur"] == "greta_dornegg")
        b["entwicklung"][1]["ausloeser"] = {"form": "ereignis", "ereignis": "privatausgabe_getaetigt",
                                            "filter": {"ausgabe": "treppenlift_greta"}}
        self.assertTrue(fehler(vp.pruefe_beziehungen(d, KANON, WELT), "ohne Geld"))

    def test_vier_kernfiguren(self):
        d = copy.deepcopy(DATEN)
        next(x for x in d["beziehungen"] if x["figur"] == "lena_dornegg")["kreis"] = "kern"
        self.assertTrue(fehler(vp.pruefe_beziehungen(d, KANON, WELT), "Kernfiguren"))

    def test_fehlende_stufe(self):
        d = copy.deepcopy(DATEN)
        d["beziehungen"][0]["entwicklung"] = d["beziehungen"][0]["entwicklung"][:2]
        self.assertTrue(fehler(vp.pruefe_beziehungen(d, KANON, WELT), "Stufen"))

    def test_unbekannte_beziehungsart(self):
        d = copy.deepcopy(DATEN)
        d["beziehungen"][0]["art"] = "romanze"
        self.assertTrue(fehler(vp.pruefe_beziehungen(d, KANON, WELT), "beziehungsarten"))

    def test_verfall_durch_zeit_verboten(self):
        d = copy.deepcopy(DATEN)
        d["abkuehlung"]["verfall_durch_zeit"] = True
        self.assertTrue(fehler(vp.pruefe_ereignisverweise(d, KANON), "verfall_durch_zeit"))


class Datei(unittest.TestCase):

    def test_cr_wird_gefunden(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "x.json")
            with open(pfad, "wb") as f:
                f.write(b'{"a": 1}\r\n')
            _, befunde = vp.lies_json_roh(pfad)
            self.assertTrue(fehler(befunde, "LF"))

    def test_kaputtes_json(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "x.json")
            with open(pfad, "w", encoding="utf-8") as f:
                f.write("{kein json")
            daten, befunde = vp.lies_json_roh(pfad)
            self.assertIsNone(daten)
            self.assertTrue(fehler(befunde, "JSON"))

    def test_doppelte_id(self):
        d = copy.deepcopy(DATEN)
        d["hobbys"].append(copy.deepcopy(d["hobbys"][0]))
        self.assertTrue(fehler(vp.pruefe_ids(d), "doppelte"))

    def test_unbekanntes_ereignis_im_datenfeld(self):
        d = copy.deepcopy(DATEN)
        d["spielfigur"]["ereignis"] = "figur_erfunden"
        self.assertTrue(fehler(vp.pruefe_ereignisverweise(d, KANON), "figur_erfunden"))

    def test_signatur_ignoriert_nur_zahlen(self):
        a = {"form": "statistik", "statistik": "x", "min": 3}
        b = {"form": "statistik", "statistik": "x", "min": 9}
        c = {"form": "statistik", "statistik": "y", "min": 3}
        self.assertEqual(vp.signatur(a), vp.signatur(b))
        self.assertNotEqual(vp.signatur(a), vp.signatur(c))


if __name__ == "__main__":
    unittest.main()
