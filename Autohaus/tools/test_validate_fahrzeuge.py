# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_fahrzeuge.py.

Grundsatz: Jeder Test, der eine Pruefung behauptet, baut den Fehler absichtlich ein und prueft,
ob er gefunden wird. Ein Pruefer, der nie etwas findet, waere wertlos. Dazu kommt ein Test gegen
die echte Datei daten/fahrzeuge.json - damit faellt auf, wenn jemand den Katalog von Hand kaputt
macht.

Aufruf:
    cd /home/user/MMO/Autohaus
    python3 -m unittest discover -s tools -t tools
    python3 -m unittest tools.test_validate_fahrzeuge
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

import validate_fahrzeuge as vf  # noqa: E402
from kanon_lib import KanonFehler  # noqa: E402

PROJEKT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# --------------------------------------------------------------------------- Hilfsmittel

def mini_kanon() -> dict:
    """Ein winziger Kanon, der fuer die Pruefungen ausreicht."""
    return {
        "version": 1,
        "regelversion": "autohaus_regeln_v1",
        "stand": "2026-11-27",
        "marken": [
            {"id": f"m{i}", "name": f"Marke {i}", "segmente": ["s1", "s2"]}
            for i in range(1, 9)
        ],
        "segmente": [
            {"id": "s1", "name_de": "Klein", "name_en": "Small", "neupreis_anker_eur": 20000},
            {"id": "s2", "name_de": "Gross", "name_en": "Large", "neupreis_anker_eur": 50000},
        ],
        "antriebe": [{"id": "benzin"}, {"id": "elektro"}],
        "bauteile": [
            {"id": "motor", "typische_maengel": ["oelverlust", "steuerkette_laengung"]},
            {"id": "elektrik", "typische_maengel": ["batterie_schwach", "sensorfehler"]},
        ],
        "karosserieformen": [{"id": "limousine"}],
        "pruefstufen": [{"id": "sichtpruefung"}, {"id": "vollcheck"}],
        "kundentypen": [{"id": "k1"}],
        "welt": {"regionen": [{"id": "r1", "name": "Region 1", "name_en": "Region 1"}]},
    }


def mini_modell(marke: str, nr: int, segment: str, von: int, bis: int,
                sammlerstatus: str = "nein", rollen: list[str] | None = None) -> dict:
    heute = 20000 if segment == "s1" else 50000
    return {
        "id": f"{marke}_modell{nr}",
        "marke": marke,
        "name": f"Name{marke}{nr}",
        "segment": segment,
        "karosserieformen": ["limousine"],
        "bauzeitraum": {"von": von, "bis": bis},
        "neupreis_eur_damals": int(round(heute / 1.5, -2)),
        "neupreis_heute_vergleich": heute,
        "antriebe": [{"antrieb": "benzin", "leistung_kw": 50, "leistung_ps": 68,
                      "verbrauch": {"wert": 6.0, "einheit": "l_100km"}}],
        "typische_jahresfahrleistung_km": 15000,
        "wertverlust_klasse": "mittel",
        "zuverlaessigkeit": 3,
        "typische_maengel": [
            {"bauteil": "motor", "mangel": "oelverlust",
             "wahrscheinlichkeit": {"ab_alter_jahre": 8, "ab_km": 100000, "p_basis": 0.2,
                                    "p_je_jahr": 0.03, "p_je_10000_km": 0.02, "p_max": 0.6},
             "reparaturkosten_eur": {"von": 300, "bis": 900},
             "pruefbar_ab_stufe": "sichtpruefung", "hinweis": ""},
            {"bauteil": "motor", "mangel": "steuerkette_laengung",
             "wahrscheinlichkeit": {"ab_alter_jahre": 6, "ab_km": 90000, "p_basis": 0.1,
                                    "p_je_jahr": 0.03, "p_je_10000_km": 0.02, "p_max": 0.5},
             "reparaturkosten_eur": {"von": 800, "bis": 1600},
             "pruefbar_ab_stufe": "vollcheck", "hinweis": ""},
            {"bauteil": "elektrik", "mangel": "batterie_schwach",
             "wahrscheinlichkeit": {"ab_alter_jahre": 4, "ab_km": 40000, "p_basis": 0.2,
                                    "p_je_jahr": 0.05, "p_je_10000_km": 0.02, "p_max": 0.7},
             "reparaturkosten_eur": {"von": 120, "bis": 260},
             "pruefbar_ab_stufe": "sichtpruefung", "hinweis": ""},
        ],
        "unterhaltskosten": {"steuer_eur_jahr": 120, "versicherung_eur_jahr": 400,
                             "wartung_eur_jahr": 350, "teilepreis_klasse": "niedrig",
                             "hinweis": "Platzhalter."},
        "beliebtheit": {"kundentypen": {"k1": 3}, "regionen": {"r1": 3}},
        "besonderheiten": ["Platzhalter."],
        "seltenheit": "verbreitet",
        "sammlerstatus": sammlerstatus,
        "rollen": rollen or ["brot_und_butter"],
        "charakter": "Ein Satz, der lang genug ist, um als Charakter zu gelten.",
    }


# Bauplan je Marke: (Nummer, Segment, von, bis, Sammlerstatus, Rollen)
BAUPLAN = (
    (1, "s1", 2000, 2010, "nein", ["brot_und_butter"]),
    (2, "s2", 2010, 2020, "nein", ["brot_und_butter"]),
    (3, "s1", 1990, 2000, "nein", ["brot_und_butter"]),
    (4, "s2", 1980, 1990, "nein", ["geheimtipp"]),
    (5, "s1", 1960, 1980, "nein", ["falle"]),
    (6, "s2", 1950, 1960, "oldtimer", ["sammlerstueck"]),
    (7, "s1", 2016, 2026, "nein", ["brot_und_butter"]),
)


def mini_katalog() -> dict:
    """Ein Katalog, der alle Pruefungen fehlerfrei durchlaeuft. Grundlage aller Fehlertests."""
    modelle = [
        mini_modell(f"m{i}", nr, segment, von, bis, status, list(rollen))
        for i in range(1, 9)
        for nr, segment, von, bis, status, rollen in BAUPLAN
    ]
    katalog = {
        "kapitel": "W2",
        "version": 1,
        "regelversion": "autohaus_regeln_v1",
        "stand": "2026-11-27",
        "deflator": {"2005": 1.5},
        "zusatz_maengel": [
            {"bauteil": "elektrik", "mangel": "batterie_kapazitaet_gefallen",
             "begruendung": "Testfall.", "nur_fuer_antriebe": ["elektro"],
             "pruefbar_ab_stufe": "vollcheck"},
        ],
        "modelle": modelle,
    }
    katalog["zaehlung"] = vf.zaehlung(modelle)
    return katalog


def texte(katalog: dict, kanon: dict | None = None, stufe: str | None = None,
          basis: str | None = None) -> list[str]:
    """Befundtexte, optional auf eine Stufe gefiltert."""
    befunde = vf.pruefe_katalog(katalog, kanon or mini_kanon(), basis)
    return [b.text for b in befunde if stufe is None or b.stufe == stufe]


def enthaelt(liste: list[str], teil: str) -> bool:
    return any(teil in t for t in liste)


# --------------------------------------------------------------------------- Grundlage

class TestGrundlage(unittest.TestCase):

    def test_mini_katalog_ist_fehlerfrei(self):
        """Ohne diese Zusicherung sagen alle anderen Tests nichts aus."""
        fehler = texte(mini_katalog(), stufe=vf.FEHLER)
        self.assertEqual(fehler, [], f"Grundlage hat Fehler: {fehler}")

    def test_mini_katalog_ohne_warnungen(self):
        warnungen = texte(mini_katalog(), stufe=vf.WARNUNG)
        self.assertEqual(warnungen, [], f"Grundlage hat Warnungen: {warnungen}")

    def test_zaehlung_rechnet_richtig(self):
        z = vf.zaehlung(mini_katalog()["modelle"])
        self.assertEqual(z["modelle_gesamt"], 56)
        self.assertEqual(z["je_marke"]["m1"], 7)
        self.assertEqual(z["je_segment"]["s1"], 32)
        self.assertEqual(z["je_rolle"]["sammlerstueck"], 8)
        self.assertEqual(z["je_sammlerstatus"]["oldtimer"], 8)
        for jahrzehnt, anzahl in z["modelle_je_jahrzehnt"].items():
            self.assertGreater(anzahl, 0, f"{jahrzehnt} ist leer")


# --------------------------------------------------------------------------- IDs

class TestIds(unittest.TestCase):

    def test_doppelte_id_wird_gefunden(self):
        k = mini_katalog()
        k["modelle"][1]["id"] = k["modelle"][0]["id"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "kommt doppelt vor"))

    def test_id_mit_grossbuchstaben_wird_gefunden(self):
        k = mini_katalog()
        k["modelle"][0]["id"] = "M1_Modell1"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ID-Regeln des Kanons"))

    def test_id_mit_bindestrich_wird_gefunden(self):
        k = mini_katalog()
        k["modelle"][0]["id"] = "m1-modell1"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ID-Regeln des Kanons"))

    def test_id_ohne_markenpraefix_wird_gefunden(self):
        k = mini_katalog()
        k["modelle"][0]["id"] = "fremdes_modell"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "beginnt nicht mit der Marken-ID"))

    def test_zu_lange_id_wird_gefunden(self):
        k = mini_katalog()
        k["modelle"][0]["id"] = "m1_" + "x" * 60
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ID-Regeln des Kanons"))


# ------------------------------------------------------------------- Kanon-Verweise

class TestKanonVerweise(unittest.TestCase):

    def test_unbekannte_marke(self):
        k = mini_katalog()
        k["modelle"][0]["marke"] = "nichtimkanon"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekannte Marke"))

    def test_unbekanntes_segment(self):
        k = mini_katalog()
        k["modelle"][0]["segment"] = "raumschiff"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekanntes Segment"))

    def test_segment_passt_nicht_zur_marke(self):
        kanon = mini_kanon()
        kanon["marken"][0]["segmente"] = ["s1"]      # m1 baut nur s1
        k = mini_katalog()
        self.assertTrue(enthaelt(texte(k, kanon, vf.FEHLER),
                                 "steht nicht in der Segmentliste der Marke"))

    def test_marken_zusatz_erlaubt_segment(self):
        """AP115: Ein Segment hinter einem Schalter nennt in 'marken_zusatz' Marken, die es mitbauen."""
        kanon = mini_kanon()
        kanon["marken"][0]["segmente"] = ["s1"]
        for seg in kanon["segmente"]:
            if seg["id"] == "s2":
                seg["marken_zusatz"] = ["m1"]
        k = mini_katalog()
        self.assertFalse(enthaelt(texte(k, kanon, vf.FEHLER),
                                  "steht nicht in der Segmentliste der Marke"))

    def test_unbekannte_karosserieform(self):
        k = mini_katalog()
        k["modelle"][0]["karosserieformen"] = ["zeppelin"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekannte Karosserieform"))

    def test_doppelte_karosserieform(self):
        k = mini_katalog()
        k["modelle"][0]["karosserieformen"] = ["limousine", "limousine"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Dubletten"))

    def test_unbekannter_antrieb(self):
        k = mini_katalog()
        k["modelle"][0]["antriebe"][0]["antrieb"] = "dampf"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekannter Antrieb"))

    def test_unbekannte_pruefstufe(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["pruefbar_ab_stufe"] = "handauflegen"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekannte Pruefstufe"))

    def test_unbekannter_kundentyp(self):
        k = mini_katalog()
        k["modelle"][0]["beliebtheit"]["kundentypen"] = {"fremdertyp": 3}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ist keine Kanon-ID"))

    def test_leere_regionsliste_ist_fehler(self):
        k = mini_katalog()
        k["modelle"][0]["beliebtheit"]["regionen"] = {}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "fehlt oder ist leer"))

    def test_region_ohne_wert_ist_warnung(self):
        kanon = mini_kanon()
        kanon["welt"]["regionen"].append({"id": "r2", "name": "Zwei", "name_en": "Two"})
        k = mini_katalog()
        self.assertTrue(enthaelt(texte(k, kanon, vf.WARNUNG), "Regionen ohne Wert"))

    def test_regelversion_muss_zum_kanon_passen(self):
        k = mini_katalog()
        k["regelversion"] = "autohaus_regeln_v9"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "passt nicht zum Kanon"))


# ----------------------------------------------------------------------- Pflichtfelder

class TestPflichtfelder(unittest.TestCase):

    def test_jedes_pflichtfeld_wird_vermisst(self):
        for feld in vf.PFLICHTFELDER:
            with self.subTest(feld=feld):
                k = mini_katalog()
                del k["modelle"][0][feld]
                self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), f"Pflichtfeld '{feld}' fehlt"))

    def test_leeres_pflichtfeld_zaehlt_als_fehlend(self):
        k = mini_katalog()
        k["modelle"][0]["besonderheiten"] = []
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Pflichtfeld 'besonderheiten'"))

    def test_fehlendes_kopffeld(self):
        k = mini_katalog()
        del k["stand"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Kopffeld 'stand' fehlt"))

    def test_modelle_muss_liste_sein(self):
        k = mini_katalog()
        k["modelle"] = {"a": 1}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "keine Liste"))

    def test_zu_kurzer_charakter(self):
        k = mini_katalog()
        k["modelle"][0]["charakter"] = "Kurz."
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "zu kurz fuer einen Satz"))

    def test_unbekannte_rolle(self):
        k = mini_katalog()
        k["modelle"][0]["rollen"] = ["chefauto"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekannte Rolle"))

    def test_unbekannte_seltenheit(self):
        k = mini_katalog()
        k["modelle"][0]["seltenheit"] = "einzigartig"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "seltenheit 'einzigartig'"))

    def test_unbekannter_sammlerstatus(self):
        k = mini_katalog()
        k["modelle"][0]["sammlerstatus"] = "legende"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "sammlerstatus 'legende'"))

    def test_unbekannte_wertverlust_klasse(self):
        k = mini_katalog()
        k["modelle"][0]["wertverlust_klasse"] = "egal"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "wertverlust_klasse 'egal'"))

    def test_zuverlaessigkeit_ausserhalb_1_bis_5(self):
        for wert in (0, 6, "drei", 3.5):
            with self.subTest(wert=wert):
                k = mini_katalog()
                k["modelle"][0]["zuverlaessigkeit"] = wert
                self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "zuverlaessigkeit muss 1 bis 5"))

    def test_beliebtheit_ausserhalb_0_bis_5(self):
        k = mini_katalog()
        k["modelle"][0]["beliebtheit"]["kundentypen"]["k1"] = 9
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "muss 0 bis 5 sein"))

    def test_unbekannter_nachfolger(self):
        k = mini_katalog()
        k["modelle"][0]["nachfolger"] = "m1_gibtsnicht"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ist kein Modell dieser Datei"))

    def test_gueltiger_nachfolger_ist_in_ordnung(self):
        k = mini_katalog()
        k["modelle"][0]["nachfolger"] = k["modelle"][1]["id"]
        self.assertFalse(enthaelt(texte(k, stufe=vf.FEHLER), "nachfolger"))


# ---------------------------------------------------------------------------- Antriebe

class TestAntriebe(unittest.TestCase):

    def test_leere_antriebsliste(self):
        k = mini_katalog()
        k["modelle"][0]["antriebe"] = []
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "antriebe fehlt oder ist leer"))

    def test_negative_leistung(self):
        k = mini_katalog()
        k["modelle"][0]["antriebe"][0]["leistung_kw"] = -50
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "leistung_kw muss eine positive"))

    def test_ps_passt_nicht_zu_kw(self):
        k = mini_katalog()
        k["modelle"][0]["antriebe"][0]["leistung_ps"] = 100
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "passt nicht zu 50 kW"))

    def test_verbrauch_null(self):
        k = mini_katalog()
        k["modelle"][0]["antriebe"][0]["verbrauch"]["wert"] = 0
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "verbrauch.wert muss groesser"))

    def test_elektro_braucht_kwh(self):
        k = mini_katalog()
        k["modelle"][0]["antriebe"][0] = {"antrieb": "elektro", "leistung_kw": 100,
                                          "leistung_ps": 136,
                                          "verbrauch": {"wert": 6.0, "einheit": "l_100km"}}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "braucht die Einheit 'kwh_100km'"))

    def test_unbekannte_verbrauchseinheit(self):
        k = mini_katalog()
        k["modelle"][0]["antriebe"][0]["verbrauch"]["einheit"] = "liter"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekannte Verbrauchseinheit"))


# -------------------------------------------------------------------------- Bauzeitraum

class TestBauzeitraum(unittest.TestCase):

    def test_von_nach_bis(self):
        k = mini_katalog()
        k["modelle"][0]["bauzeitraum"] = {"von": 2010, "bis": 2000}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "muss vor .bis"))

    def test_zu_frueh(self):
        k = mini_katalog()
        k["modelle"][0]["bauzeitraum"] = {"von": 1890, "bis": 1900}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "liegt vor 1950"))

    def test_in_der_zukunft(self):
        k = mini_katalog()
        k["modelle"][0]["bauzeitraum"] = {"von": 2020, "bis": 2040}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "liegt in der Zukunft"))

    def test_generation_ausserhalb_des_bauzeitraums(self):
        k = mini_katalog()
        k["modelle"][0]["bauzeitraum"]["generationen"] = [
            {"nr": 1, "von": 1995, "bis": 2010, "hinweis": "x"},
        ]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "liegt ausserhalb des Bauzeitraums"))

    def test_luecke_zwischen_generationen_ist_warnung(self):
        k = mini_katalog()
        k["modelle"][0]["bauzeitraum"]["generationen"] = [
            {"nr": 1, "von": 2000, "bis": 2004, "hinweis": "x"},
            {"nr": 2, "von": 2007, "bis": 2010, "hinweis": "y"},
        ]
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "Luecke oder Ueberlappung"))

    def test_lueckenlose_generationen_sind_in_ordnung(self):
        k = mini_katalog()
        k["modelle"][0]["bauzeitraum"]["generationen"] = [
            {"nr": 1, "von": 2000, "bis": 2004, "hinweis": "x"},
            {"nr": 2, "von": 2005, "bis": 2010, "hinweis": "y"},
        ]
        self.assertEqual(texte(k, stufe=vf.FEHLER), [])
        self.assertEqual(texte(k, stufe=vf.WARNUNG), [])


# ------------------------------------------------------------------- Preise und Kosten

class TestPreise(unittest.TestCase):

    def test_negativer_neupreis(self):
        k = mini_katalog()
        k["modelle"][0]["neupreis_heute_vergleich"] = -1
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER),
                                 "neupreis_heute_vergleich muss eine positive"))

    def test_damals_teurer_als_heute(self):
        k = mini_katalog()
        k["modelle"][0]["neupreis_eur_damals"] = 99000
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ist groesser als"))

    def test_neupreis_weit_ueber_dem_anker_ist_fehler(self):
        k = mini_katalog()
        k["modelle"][0]["neupreis_heute_vergleich"] = 90000      # Anker s1 = 20000
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "des Segment-Ankers"))

    def test_neupreis_weit_unter_dem_anker_ist_fehler(self):
        k = mini_katalog()
        k["modelle"][0]["neupreis_heute_vergleich"] = 4000
        k["modelle"][0]["neupreis_eur_damals"] = 2600
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "des Segment-Ankers"))

    def test_neupreis_am_rand_ist_warnung(self):
        k = mini_katalog()
        k["modelle"][0]["neupreis_heute_vergleich"] = 38000      # 1,9-faches des Ankers
        k["modelle"][0]["neupreis_eur_damals"] = 25300
        texte_warnung = texte(k, stufe=vf.WARNUNG)
        self.assertTrue(enthaelt(texte_warnung, "weit draussen, aber moeglich"))
        self.assertEqual(texte(k, stufe=vf.FEHLER), [])

    def test_damals_passt_nicht_zum_deflator(self):
        k = mini_katalog()
        k["modelle"][0]["neupreis_eur_damals"] = 2000
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "passt nicht zum Deflator"))

    def test_fehlender_deflator_ist_warnung(self):
        k = mini_katalog()
        del k["deflator"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "Kein Deflator-Block"))

    def test_reparatur_teurer_als_das_auto(self):
        k = mini_katalog()
        # s1: heute 20000, Gebrauchtwert-Bezug 6000
        k["modelle"][0]["typische_maengel"][0]["reparaturkosten_eur"] = {"von": 6500, "bis": 9000}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ueber dem Gebrauchtwert-Bezug"))

    def test_reparatur_frisst_die_marge_ist_hinweis(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["reparaturkosten_eur"] = {"von": 3000, "bis": 4500}
        self.assertTrue(enthaelt(texte(k, stufe=vf.HINWEIS), "frisst bei einem Gebrauchtwert"))
        self.assertEqual(texte(k, stufe=vf.FEHLER), [])

    def test_von_groesser_als_bis(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["reparaturkosten_eur"] = {"von": 900, "bis": 300}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "reparaturkosten_eur.von (900)"))

    def test_negative_reparaturkosten(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["reparaturkosten_eur"] = {"von": -10, "bis": 300}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "muessen Zahlen ab 0 sein"))

    def test_negative_unterhaltskosten(self):
        k = mini_katalog()
        k["modelle"][0]["unterhaltskosten"]["wartung_eur_jahr"] = -5
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "wartung_eur_jahr muss eine Zahl ab 0"))

    def test_steuer_null_ohne_elektro_ist_warnung(self):
        k = mini_katalog()
        k["modelle"][0]["unterhaltskosten"]["steuer_eur_jahr"] = 0
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "Kfz-Steuer 0 ohne Elektroantrieb"))

    def test_fehlende_teilepreis_klasse(self):
        k = mini_katalog()
        del k["modelle"][0]["unterhaltskosten"]["teilepreis_klasse"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "teilepreis_klasse fehlt"))

    def test_unplausible_jahresfahrleistung_ist_warnung(self):
        k = mini_katalog()
        k["modelle"][0]["typische_jahresfahrleistung_km"] = 90000
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "liegt ausserhalb"))


# ----------------------------------------------------------------------------- Maengel

class TestMaengel(unittest.TestCase):

    def test_unbekanntes_bauteil(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["bauteil"] = "fluegel"
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Unbekanntes Bauteil"))

    def test_mangel_gehoert_nicht_zum_bauteil(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["mangel"] = "batterie_schwach"   # gehoert zu elektrik
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "im Kanon nicht vorgesehen"))

    def test_zusatzmangel_ist_erlaubt(self):
        k = mini_katalog()
        modell = k["modelle"][0]
        modell["antriebe"] = [{"antrieb": "elektro", "leistung_kw": 100, "leistung_ps": 136,
                               "verbrauch": {"wert": 17.0, "einheit": "kwh_100km"}}]
        modell["unterhaltskosten"]["steuer_eur_jahr"] = 0
        modell["typische_maengel"][2] = {
            "bauteil": "elektrik", "mangel": "batterie_kapazitaet_gefallen",
            "wahrscheinlichkeit": {"ab_alter_jahre": 6, "ab_km": 90000, "p_basis": 0.2,
                                   "p_je_jahr": 0.04, "p_je_10000_km": 0.03, "p_max": 0.7},
            "reparaturkosten_eur": {"von": 1800, "bis": 3000},
            "pruefbar_ab_stufe": "vollcheck", "hinweis": "Testfall."}
        self.assertEqual(texte(k, stufe=vf.FEHLER), [])

    def test_zusatzmangel_am_falschen_antrieb(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][2] = {
            "bauteil": "elektrik", "mangel": "batterie_kapazitaet_gefallen",
            "wahrscheinlichkeit": {"ab_alter_jahre": 6, "ab_km": 90000, "p_basis": 0.2,
                                   "p_je_jahr": 0.04, "p_je_10000_km": 0.03, "p_max": 0.7},
            "reparaturkosten_eur": {"von": 1800, "bis": 3000},
            "pruefbar_ab_stufe": "vollcheck", "hinweis": "Testfall."}
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "gilt nur fuer Antriebe"))

    def test_zusatzmangel_ohne_begruendung(self):
        k = mini_katalog()
        del k["zusatz_maengel"][0]["begruendung"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Feld 'begruendung' fehlt"))

    def test_derselbe_mangel_zweimal(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][1] = copy.deepcopy(
            k["modelle"][0]["typische_maengel"][0])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "steht zweimal im selben Modell"))

    def test_zu_wenige_maengel(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"] = k["modelle"][0]["typische_maengel"][:2]
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "typische Maengel - erlaubt sind"))

    def test_zu_viele_maengel(self):
        k = mini_katalog()
        modell = k["modelle"][0]
        vorlage = modell["typische_maengel"][0]
        for mangel in ("sensorfehler",):
            neu = copy.deepcopy(vorlage)
            neu["bauteil"], neu["mangel"] = "elektrik", mangel
            modell["typische_maengel"].append(neu)
        neu = copy.deepcopy(vorlage)
        neu["bauteil"], neu["mangel"] = "motor", "oelverlust"
        modell["typische_maengel"].extend([neu, copy.deepcopy(neu), copy.deepcopy(neu)])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "typische Maengel - erlaubt sind"))

    def test_wahrscheinlichkeit_ausserhalb_0_bis_1(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["wahrscheinlichkeit"]["p_basis"] = 1.4
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "p_basis muss zwischen 0 und 1"))

    def test_p_basis_groesser_als_p_max(self):
        k = mini_katalog()
        w = k["modelle"][0]["typische_maengel"][0]["wahrscheinlichkeit"]
        w["p_basis"], w["p_max"] = 0.8, 0.5
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "p_basis ist groesser als p_max"))

    def test_p_max_eins_ist_warnung(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["wahrscheinlichkeit"]["p_max"] = 1.0
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "jedes Exemplar hat diesen Mangel"))

    def test_negative_kilometerschwelle(self):
        k = mini_katalog()
        k["modelle"][0]["typische_maengel"][0]["wahrscheinlichkeit"]["ab_km"] = -1000
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "ab_km muss eine Zahl ab 0 sein"))

    def test_kosten_null_ohne_hinweis_ist_warnung(self):
        k = mini_katalog()
        mangel = k["modelle"][0]["typische_maengel"][0]
        mangel["reparaturkosten_eur"] = {"von": 0, "bis": 0}
        mangel["hinweis"] = ""
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "Historienhinweis braucht eine"))

    def test_kosten_null_mit_hinweis_ist_in_ordnung(self):
        k = mini_katalog()
        mangel = k["modelle"][0]["typische_maengel"][0]
        mangel["reparaturkosten_eur"] = {"von": 0, "bis": 0}
        mangel["hinweis"] = "Historienhinweis, keine Reparatur."
        self.assertEqual(texte(k, stufe=vf.WARNUNG), [])


# -------------------------------------------------------------------------- Verteilung

class TestVerteilung(unittest.TestCase):

    def test_zu_wenige_modelle_insgesamt(self):
        k = mini_katalog()
        k["modelle"] = k["modelle"][:20]
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "die Aufgabe verlangt 55 bis 300"))

    def test_marke_mit_zu_wenigen_modellen(self):
        k = mini_katalog()
        k["modelle"] = [m for m in k["modelle"]
                        if m["marke"] != "m1" or m["id"].endswith(("1", "2", "3"))]
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Marke 'm1' hat 3 Modelle"))

    def test_marke_ohne_modell(self):
        k = mini_katalog()
        k["modelle"] = [m for m in k["modelle"] if m["marke"] != "m8"]
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "hat kein einziges Modell"))

    def test_segment_ohne_modell(self):
        kanon = mini_kanon()
        kanon["segmente"].append({"id": "s3", "name_de": "Leer", "name_en": "Empty",
                                  "neupreis_anker_eur": 30000})
        for marke in kanon["marken"]:
            marke["segmente"].append("s3")
        k = mini_katalog()
        self.assertTrue(enthaelt(texte(k, kanon, vf.FEHLER), "Segment 's3' hat kein Modell"))

    def test_leeres_jahrzehnt(self):
        k = mini_katalog()
        # alle Modelle, die die 1950er abdecken, auf die 1990er schieben
        for m in k["modelle"]:
            if m["bauzeitraum"]["von"] == 1950:
                m["bauzeitraum"] = {"von": 1990, "bis": 1999}
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "in den 1950er Jahren gebaut"))

    def test_zu_wenige_sammlerfahrzeuge_ist_warnung(self):
        k = mini_katalog()
        for m in k["modelle"]:
            m["sammlerstatus"] = "nein"
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "Anteil Sammlerfahrzeuge"))

    def test_zu_viele_sammlerfahrzeuge_ist_warnung(self):
        k = mini_katalog()
        for m in k["modelle"]:
            m["sammlerstatus"] = "youngtimer"
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "Anteil Sammlerfahrzeuge"))

    def test_zu_wenige_fallen(self):
        k = mini_katalog()
        for m in k["modelle"]:
            if "falle" in m["rollen"]:
                m["rollen"] = ["brot_und_butter"]
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Rolle 'falle'"))

    def test_zu_wenige_geheimtipps(self):
        k = mini_katalog()
        for m in k["modelle"]:
            if "geheimtipp" in m["rollen"]:
                m["rollen"] = ["brot_und_butter"]
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Rolle 'geheimtipp'"))

    def test_zu_wenige_sammlerstuecke(self):
        k = mini_katalog()
        for m in k["modelle"]:
            if "sammlerstueck" in m["rollen"]:
                m["rollen"] = ["brot_und_butter"]
        k["zaehlung"] = vf.zaehlung(k["modelle"])
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "Rolle 'sammlerstueck'"))

    def test_zaehlblock_wird_nachgerechnet(self):
        k = mini_katalog()
        k["zaehlung"]["modelle_gesamt"] = 999
        self.assertTrue(enthaelt(texte(k, stufe=vf.FEHLER), "stimmt nicht mit der Nachrechnung"))

    def test_fehlender_zaehlblock_ist_warnung(self):
        k = mini_katalog()
        del k["zaehlung"]
        self.assertTrue(enthaelt(texte(k, stufe=vf.WARNUNG), "Kein Block 'zaehlung'"))


# --------------------------------------------------------------------- Namenspruefung

class TestNamenspruefung(unittest.TestCase):

    def test_fehlender_name_in_der_pruefungsdatei_ist_warnung(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "docs", "kapitel")
            os.makedirs(pfad)
            with open(os.path.join(pfad, "02a-Markenpruefung.md"), "w", encoding="utf-8") as f:
                f.write("Nur Namem1 steht hier.\n")
            warnungen = texte(mini_katalog(), stufe=vf.WARNUNG, basis=ordner)
        self.assertTrue(enthaelt(warnungen, "stehen nicht in"))

    def test_fehlende_pruefungsdatei_ist_hinweis(self):
        with tempfile.TemporaryDirectory() as ordner:
            hinweise = texte(mini_katalog(), stufe=vf.HINWEIS, basis=ordner)
        self.assertTrue(enthaelt(hinweise, "Namenspruefung kann nicht"))

    def test_alle_namen_vorhanden_gibt_keine_warnung(self):
        katalog = mini_katalog()
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "docs", "kapitel")
            os.makedirs(pfad)
            with open(os.path.join(pfad, "02a-Markenpruefung.md"), "w", encoding="utf-8") as f:
                for m in katalog["modelle"]:
                    f.write(f"| {m['name']} | geprueft |\n")
            warnungen = texte(katalog, stufe=vf.WARNUNG, basis=ordner)
        self.assertEqual(warnungen, [])


# ------------------------------------------------------------------------ Datei lesen

class TestDateiLesen(unittest.TestCase):

    def test_fehlende_datei(self):
        with tempfile.TemporaryDirectory() as ordner:
            with self.assertRaises(KanonFehler) as fall:
                vf.lies_katalog(ordner)
        self.assertIn("Datei fehlt", str(fall.exception))

    def _schreibe(self, ordner: str, inhalt: bytes) -> None:
        os.makedirs(os.path.join(ordner, "daten"), exist_ok=True)
        with open(os.path.join(ordner, vf.KATALOG_DATEI), "wb") as f:
            f.write(inhalt)

    def test_kaputtes_json(self):
        with tempfile.TemporaryDirectory() as ordner:
            self._schreibe(ordner, b'{"modelle": [')
            with self.assertRaises(KanonFehler) as fall:
                vf.lies_katalog(ordner)
        self.assertIn("Kein gueltiges JSON", str(fall.exception))

    def test_kein_utf8(self):
        with tempfile.TemporaryDirectory() as ordner:
            self._schreibe(ordner, b'{"name": "Gr\xfcn"}')
            with self.assertRaises(KanonFehler) as fall:
                vf.lies_katalog(ordner)
        self.assertIn("Kein gueltiges UTF-8", str(fall.exception))

    def test_crlf_wird_abgelehnt(self):
        with tempfile.TemporaryDirectory() as ordner:
            self._schreibe(ordner, b'{\r\n"modelle": []\r\n}')
            with self.assertRaises(KanonFehler) as fall:
                vf.lies_katalog(ordner)
        self.assertIn("LF", str(fall.exception))

    def test_liste_statt_objekt(self):
        with tempfile.TemporaryDirectory() as ordner:
            self._schreibe(ordner, b'[1, 2, 3]')
            with self.assertRaises(KanonFehler) as fall:
                vf.lies_katalog(ordner)
        self.assertIn("Objekt", str(fall.exception))

    def test_gueltige_datei_wird_gelesen(self):
        with tempfile.TemporaryDirectory() as ordner:
            self._schreibe(ordner, json.dumps(mini_katalog()).encode("utf-8"))
            daten = vf.lies_katalog(ordner)
        self.assertEqual(len(daten["modelle"]), 56)

    def test_kanon_robust_faellt_auf_kanon_json_zurueck(self):
        """Eine fehlerhafte Vorschlagsdatei eines anderen Kapitels darf uns nicht blockieren."""
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten", "kanon_vorschlaege"))
            with open(os.path.join(ordner, "daten", "kanon.json"), "w", encoding="utf-8") as f:
                json.dump(mini_kanon(), f)
            with open(os.path.join(ordner, "daten", "kanon_vorschlaege", "fremd.json"), "w",
                      encoding="utf-8") as f:
                json.dump({"verbotener_schluessel": [{"id": "x"}]}, f)
            kanon, hinweis = vf.lade_kanon_robust(ordner)
        self.assertEqual(len(kanon["marken"]), 8)
        self.assertIn("verbotener_schluessel", hinweis)

    def test_kanon_robust_ohne_problem_gibt_keinen_hinweis(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            with open(os.path.join(ordner, "daten", "kanon.json"), "w", encoding="utf-8") as f:
                json.dump(mini_kanon(), f)
            kanon, hinweis = vf.lade_kanon_robust(ordner)
        self.assertEqual(hinweis, "")
        self.assertEqual(len(kanon["segmente"]), 2)


# ------------------------------------------------------------------------- Ausgabe

class TestAusgabe(unittest.TestCase):

    def test_tabelle_enthaelt_die_ueberschriften(self):
        text = vf.tabelle(mini_katalog())
        for teil in ("UEBERSICHT", "Marke", "Segment", "Baujahrzehnt", "Rolle", "Sammlerstatus"):
            self.assertIn(teil, text)

    def test_tabelle_zaehlt_die_modelle(self):
        self.assertIn("56 Modelle", vf.tabelle(mini_katalog()))

    def test_befund_als_text(self):
        b = vf.Befund(vf.FEHLER, "Etwas ist falsch.", "modelle[0]")
        self.assertEqual(str(b), "FEHLER: Etwas ist falsch. [modelle[0]]")
        self.assertIn("Befund(", repr(b))


# -------------------------------------------------------------- Die echte Katalogdatei

class TestEchteDatei(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.kanon, cls.kanon_hinweis = vf.lade_kanon_robust(PROJEKT)
        cls.daten = vf.lies_katalog(PROJEKT)
        cls.befunde = vf.pruefe_katalog(cls.daten, cls.kanon, PROJEKT, cls.kanon_hinweis)

    def test_keine_fehler(self):
        fehler = [str(b) for b in self.befunde if b.stufe == vf.FEHLER]
        self.assertEqual(fehler, [], "daten/fahrzeuge.json hat Fehler")

    def test_modellzahl_im_rahmen(self):
        unten, oben = vf.MODELLE_GESAMT_SPANNE
        self.assertTrue(unten <= len(self.daten["modelle"]) <= oben)

    def test_jede_marke_hat_modelle(self):
        z = vf.zaehlung(self.daten["modelle"])
        for marke in self.kanon["marken"]:
            with self.subTest(marke=marke["id"]):
                self.assertGreaterEqual(z["je_marke"].get(marke["id"], 0),
                                        vf.MODELLE_JE_MARKE_SPANNE[0])

    def test_jedes_segment_besetzt(self):
        z = vf.zaehlung(self.daten["modelle"])
        for segment in self.kanon["segmente"]:
            with self.subTest(segment=segment["id"]):
                self.assertGreater(z["je_segment"].get(segment["id"], 0), 0)

    def test_kein_leeres_jahrzehnt(self):
        z = vf.zaehlung(self.daten["modelle"])
        for jahrzehnt, anzahl in z["modelle_je_jahrzehnt"].items():
            with self.subTest(jahrzehnt=jahrzehnt):
                self.assertGreater(anzahl, 0)

    def test_mindestens_drei_je_sonderrolle(self):
        z = vf.zaehlung(self.daten["modelle"])
        for rolle, minimum in vf.ROLLEN_MINDESTZAHL.items():
            with self.subTest(rolle=rolle):
                self.assertGreaterEqual(z["je_rolle"].get(rolle, 0), minimum)

    def test_main_liefert_null(self):
        puffer = io.StringIO()
        with redirect_stdout(puffer):
            code = vf.main(["--basis", PROJEKT, "--kurz"])
        self.assertEqual(code, 0, puffer.getvalue())
        self.assertIn("IN ORDNUNG", puffer.getvalue())

    def test_main_tabelle_laeuft(self):
        puffer = io.StringIO()
        with redirect_stdout(puffer):
            code = vf.main(["--basis", PROJEKT, "--tabelle"])
        self.assertEqual(code, 0)
        self.assertIn("UEBERSICHT", puffer.getvalue())

    def test_main_meldet_fehler_mit_exitcode_eins(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            with open(os.path.join(ordner, "daten", "kanon.json"), "w", encoding="utf-8") as f:
                json.dump(mini_kanon(), f)
            kaputt = mini_katalog()
            kaputt["modelle"][0]["marke"] = "gibtsnicht"
            with open(os.path.join(ordner, vf.KATALOG_DATEI), "w", encoding="utf-8",
                      newline="\n") as f:
                json.dump(kaputt, f)
            puffer = io.StringIO()
            with redirect_stdout(puffer):
                code = vf.main(["--basis", ordner, "--kurz"])
        self.assertEqual(code, 1)
        self.assertIn("NICHT IN ORDNUNG", puffer.getvalue())

    def test_main_ohne_datei_liefert_eins(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            with open(os.path.join(ordner, "daten", "kanon.json"), "w", encoding="utf-8") as f:
                json.dump(mini_kanon(), f)
            puffer = io.StringIO()
            with redirect_stdout(puffer):
                code = vf.main(["--basis", ordner, "--kurz"])
        self.assertEqual(code, 1)
        self.assertIn("Datei fehlt", puffer.getvalue())


if __name__ == "__main__":
    unittest.main(verbosity=2)
