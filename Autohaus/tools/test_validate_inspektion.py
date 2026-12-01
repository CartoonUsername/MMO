# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_inspektion.py.

Grundsatz: Jeder Test, der eine Pruefung behauptet, baut den Fehler absichtlich ein und prueft,
ob er gefunden wird. Ein Pruefer, der nie etwas findet, waere wertlos. Dazu kommen Tests gegen
die echten Dateien daten/inspektion.json, daten/fahrzeuge.json und daten/kanon.json - damit
faellt auf, wenn jemand die Daten von Hand kaputt macht.

Aufruf:
    cd /home/user/MMO/Autohaus
    python3 -m unittest discover -s tools -t tools
    python3 -m unittest tools.test_validate_inspektion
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

import validate_inspektion as vi  # noqa: E402
from kanon_lib import KanonFehler  # noqa: E402

PROJEKT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# --------------------------------------------------------------------------- Hilfsmittel

def mini_kanon() -> dict:
    """Ein winziger Kanon, der fuer die Pruefungen ausreicht."""
    return {
        "version": 1,
        "regelversion": "autohaus_regeln_v1",
        "stand": "2026-11-27",
        "bauteile": [
            {"id": "motor", "typische_maengel": ["oelverlust"]},
            {"id": "lack", "typische_maengel": ["kratzer"]},
        ],
        "pruefstufen": [
            {"id": "sichtpruefung"}, {"id": "probefahrt"}, {"id": "technikpruefung"},
            {"id": "vollcheck"}, {"id": "gutachten"},
        ],
        "einkaufsquellen": [{"id": "privatinserat"}],
        "ereignisse": [
            {"id": "tachomanipulation_vermutet", "bereich": "betrug_recht", "parameter": {}},
        ],
    }


def mini_katalog() -> dict:
    """Ein Fahrzeugkatalog mit genau einem Modell und zwei Maengeln."""
    return {
        "zusatz_maengel": [],
        "modelle": [{
            "id": "m_eins",
            "typische_maengel": [
                {"bauteil": "motor", "mangel": "oelverlust",
                 "reparaturkosten_eur": {"von": 260, "bis": 780},
                 "pruefbar_ab_stufe": "technikpruefung"},
                {"bauteil": "lack", "mangel": "kratzer",
                 "reparaturkosten_eur": {"von": 150, "bis": 400},
                 "pruefbar_ab_stufe": "sichtpruefung"},
            ],
        }],
    }


def hinweis(art: str = "sichtbar", schritt: str = "sichtpruefung", erkennbar: int = 60) -> dict:
    return {"art": art, "pruefschritt": schritt, "erkennbarkeit_prozent": erkennbar,
            "text_de": "Deutscher Text.", "text_en": "English text."}


def mini_daten() -> dict:
    """Eine kleine, fehlerfreie Inspektionsdatei."""
    return {
        "kapitel": "K9",
        "version": 1,
        "regelversion": "autohaus_regeln_v1",
        "stand": "2026-11-27",
        "_hinweis": "Testdaten.",
        "_status": "Vorschlag (Claude).",
        "_verbindlich": "Fairnessregel.",
        "hinweisarten": [
            {"id": "sichtbar", "name_de": "Sichtbar", "name_en": "Visible", "bedeutung": "x"},
            {"id": "papier", "name_de": "Im Papier", "name_en": "In the paperwork", "bedeutung": "x"},
            {"id": "messbar", "name_de": "Messbar", "name_en": "Measurable", "bedeutung": "x"},
        ],
        "schweregrade": [
            {"id": "kosmetisch", "stufe": 1, "name_de": "Kosmetisch", "name_en": "Cosmetic", "bedeutung": "x"},
            {"id": "mittel", "stufe": 3, "name_de": "Mittel", "name_en": "Moderate", "bedeutung": "x"},
        ],
        "pruefschritte": [
            {"id": "sichtpruefung", "name_de": "Sichtpruefung", "name_en": "Visual inspection",
             "kosten_eur": 0, "dauer_minuten": 20, "kanon_pruefstufe": "sichtpruefung",
             "deckt_auf": ["lack", "motor"], "trefferwahrscheinlichkeit": 70,
             "voraussetzung": None, "beschreibung": "x", "zeigt": "x", "quelle": "Kanon"},
            {"id": "probefahrt", "name_de": "Probefahrt", "name_en": "Test drive",
             "kosten_eur": 0, "dauer_minuten": 30, "kanon_pruefstufe": "probefahrt",
             "deckt_auf": ["motor"], "trefferwahrscheinlichkeit": 75,
             "voraussetzung": None, "beschreibung": "x", "zeigt": "x", "quelle": "Kanon"},
            {"id": "technikpruefung", "name_de": "Technikpruefung", "name_en": "Technical check",
             "kosten_eur": 49, "dauer_minuten": 60, "kanon_pruefstufe": "technikpruefung",
             "deckt_auf": ["motor"], "trefferwahrscheinlichkeit": 85,
             "voraussetzung": None, "beschreibung": "x", "zeigt": "x", "quelle": "K1"},
            {"id": "vollcheck", "name_de": "Vollcheck", "name_en": "Full check",
             "kosten_eur": 89, "dauer_minuten": 150, "kanon_pruefstufe": "vollcheck",
             "deckt_auf": ["motor", "lack"], "trefferwahrscheinlichkeit": 92,
             "voraussetzung": None, "beschreibung": "x", "zeigt": "x", "quelle": "K1"},
            {"id": "gutachten", "name_de": "Gutachten", "name_en": "Appraisal",
             "kosten_eur": 299, "dauer_minuten": 180, "kanon_pruefstufe": "gutachten",
             "deckt_auf": ["motor", "lack", "betrug"], "trefferwahrscheinlichkeit": 97,
             "voraussetzung": None, "beschreibung": "x", "zeigt": "x", "quelle": "K1"},
        ],
        "pruefroutinen": [
            {"id": "routine_kurz", "name_de": "Kurzrunde", "name_en": "Quick round",
             "schritte": ["sichtpruefung", "probefahrt"], "freischaltung": "x",
             "zeitgewinn_prozent": 25, "hinweis": "x"},
        ],
        "mangelarten": [
            {"id": "motor_oelverlust", "bauteil": "motor", "mangel": "oelverlust",
             "name_de": "Motor: Oelverlust", "name_en": "Engine: oil leak", "schwere": "mittel",
             "reparaturkosten_spanne": {"von": 260, "bis": 780, "herkunft": "Katalog"},
             "wertminderung_prozent": {"von": 3, "bis": 9, "herkunft": "Schaetzung"},
             "pruefbar_ab_stufe": "technikpruefung",
             "bestaetigt_durch": ["technikpruefung", "vollcheck", "gutachten"],
             "hu_relevant": True, "modelle_im_katalog": 1,
             "lehrsatz_de": "x", "lehrsatz_en": "x",
             "hinweise": [hinweis(), hinweis("messbar", "technikpruefung", 85)]},
            {"id": "lack_kratzer", "bauteil": "lack", "mangel": "kratzer",
             "name_de": "Lack: Kratzer", "name_en": "Paint: scratches", "schwere": "kosmetisch",
             "reparaturkosten_spanne": {"von": 150, "bis": 400, "herkunft": "Katalog"},
             "wertminderung_prozent": {"von": 1, "bis": 4, "herkunft": "Schaetzung"},
             "pruefbar_ab_stufe": "sichtpruefung",
             "bestaetigt_durch": ["sichtpruefung", "vollcheck", "gutachten"],
             "hu_relevant": False, "modelle_im_katalog": 1,
             "lehrsatz_de": "x", "lehrsatz_en": "x",
             "hinweise": [hinweis()]},
        ],
        "betrugsmuster": [
            {"id": "tachomanipulation", "name_de": "Tachomanipulation", "name_en": "Odometer tampering",
             "kanon_ereignisse": ["tachomanipulation_vermutet"],
             "haeufigkeit_prozent": {"privatinserat": 12},
             "quelle_haeufigkeit": "K1",
             "hinweise": [hinweis("papier", "sichtpruefung", 75), hinweis(), hinweis("messbar", "vollcheck", 80)],
             "gegenprobe": {"name_de": "Gegenprobe", "name_en": "Cross-check",
                            "pruefschritte": ["sichtpruefung"], "kosten_eur": 0,
                            "sicherheit_prozent": 90, "was_sie_zeigt": "x", "quelle": "R2"},
             "folgen": {"vor_kauf_erkannt": "x", "nach_kauf_entdeckt": "x", "selbst_verschwiegen": "x"}},
        ],
        "einkaufsquellen": [
            {"id": "privatinserat", "name_de": "Privatinserat", "name_en": "Private listing",
             "preisfaktor_bereich": [0.65, 0.85], "maengelrisiko": 1.0,
             "verdeckter_anteil_prozent": 35, "auswahlgroesse_je_marktwoche": [6, 30],
             "freischaltung": "von Anfang an", "zeitaufwand_minuten": [60, 150],
             "typische_falle": "x", "quelle": "K1"},
        ],
        "anzeigenfloskeln": [
            {"id": f"floskel{i}", "text_de": "Text", "text_en": "Text",
             "bedeutung_de": "Bedeutung", "bedeutung_en": "Meaning",
             "belegstaerke": "B", "quelle": "R2", "warnstaerke_prozent": 50}
            for i in range(1, 16)
        ],
        "pruefgrenze": {
            "schaetzfehler_je_stufe": {"sichtpruefung": 0.25, "probefahrt": 0.16,
                                       "technikpruefung": 0.09, "vollcheck": 0.04, "gutachten": 0.015},
            "stufenfolge": ["sichtpruefung", "probefahrt", "technikpruefung", "vollcheck", "gutachten"],
            "kosten_je_stufe_eur": {"sichtpruefung": 0, "probefahrt": 0, "technikpruefung": 49,
                                    "vollcheck": 89, "gutachten": 299},
            "grenzen_eur": {"probefahrt": 0, "technikpruefung": 700, "vollcheck": 1780, "gutachten": 11960},
        },
        "auktion": {
            "formate": [{"id": "offene_auktion", "name_de": "Offen", "name_en": "Open"}],
            "kommission_fix_eur": 250, "kommission_anteil": 0.01,
            "ki_haendler": [{"id": "rechner", "name_de": "Rechner", "name_en": "Calculator",
                             "verhalten": "x", "anteil_prozent": 60},
                            {"id": "aufkaeufer", "name_de": "Aufkaeufer", "name_en": "Buyer",
                             "verhalten": "x", "anteil_prozent": 40}],
        },
        "meisterschaft": {
            "stufen": [{"stufe": 1, "name_de": "Anfaenger", "name_en": "Beginner",
                        "erkennbar_an": "x", "diagnosebonus": 0, "routine": None},
                       {"stufe": 2, "name_de": "Eingearbeitet", "name_en": "Settled",
                        "erkennbar_an": "x", "diagnosebonus": 6, "routine": "routine_kurz"}],
        },
        "kennzahlen": {
            "pruefschritte": 5, "mangelarten": 2, "hinweise_gesamt": 3, "betrugsmuster": 1,
            "einkaufsquellen": 1, "anzeigenfloskeln": 15,
            "vollpruefung_kosten_eur": 437, "vollpruefung_dauer_minuten": 440,
        },
    }


def mini_preismodell() -> dict:
    return {
        "einkauf": {
            "pruefstufen": {
                "sichtpruefung": {"kosten_eur": 0}, "probefahrt": {"kosten_eur": 0},
                "technikpruefung": {"kosten_eur": 49}, "vollcheck": {"kosten_eur": 89},
                "gutachten": {"kosten_eur": 299},
            },
            "schaetzfehler_ohne_pruefung": {"sichtpruefung": 0.25, "probefahrt": 0.16,
                                            "technikpruefung": 0.09, "vollcheck": 0.04,
                                            "gutachten": 0.015},
            "abschlag_erwartet": {"privatinserat": 0.25, "streuung": 0.1},
        },
        "nebenkosten": {"auktion_kommission_fix_eur": 250, "auktion_kommission_anteil": 0.01},
    }


def pruefe(daten: dict, kanon: dict | None = None, katalog: dict | None = None,
           preismodell: dict | None = None) -> list[vi.Befund]:
    return vi.pruefe_inspektion(daten, kanon or mini_kanon(), katalog or mini_katalog(),
                                preismodell if preismodell is not None else mini_preismodell())


def texte(befunde: list[vi.Befund], stufe: str = vi.FEHLER) -> str:
    return " | ".join(f"{b.text} {b.pfad}" for b in befunde if b.stufe == stufe)


def fehler(befunde: list[vi.Befund]) -> list[vi.Befund]:
    return [b for b in befunde if b.stufe == vi.FEHLER]


# ------------------------------------------------------------------ 1. Grundlage: sauber

class TestSauber(unittest.TestCase):
    def test_minidatei_ohne_fehler(self):
        befunde = pruefe(mini_daten())
        self.assertEqual([], fehler(befunde), texte(befunde))

    def test_ohne_preismodell_nur_warnung(self):
        befunde = vi.pruefe_inspektion(mini_daten(), mini_kanon(), mini_katalog(), None)
        self.assertEqual([], fehler(befunde), texte(befunde))
        self.assertIn("preismodell.json", texte(befunde, vi.WARNUNG))


# ------------------------------------------------------------------------- 2. Kopffelder

class TestKopf(unittest.TestCase):
    def test_fehlendes_kopffeld(self):
        d = mini_daten()
        del d["_status"]
        self.assertIn("_status", texte(pruefe(d)))

    def test_falsches_kapitel(self):
        d = mini_daten()
        d["kapitel"] = "K8"
        self.assertIn("kapitel", texte(pruefe(d)))

    def test_falsche_regelversion(self):
        d = mini_daten()
        d["regelversion"] = "autohaus_regeln_v2"
        self.assertIn("regelversion", texte(pruefe(d)))

    def test_leere_liste(self):
        d = mini_daten()
        d["mangelarten"] = []
        self.assertIn("mangelarten", texte(pruefe(d)))


# ------------------------------------------------------------------------------- 3. IDs

class TestIDs(unittest.TestCase):
    def test_id_mit_umlaut(self):
        d = mini_daten()
        d["pruefschritte"][0]["id"] = "sichtprüfung"
        self.assertIn("ID-Konvention", texte(pruefe(d)))

    def test_id_mit_grossbuchstabe(self):
        d = mini_daten()
        d["hinweisarten"][0]["id"] = "Sichtbar"
        self.assertIn("ID-Konvention", texte(pruefe(d)))

    def test_id_zu_lang(self):
        d = mini_daten()
        d["anzeigenfloskeln"][0]["id"] = "f" * 49
        self.assertIn("ID-Konvention", texte(pruefe(d)))

    def test_doppelte_id(self):
        d = mini_daten()
        d["einkaufsquellen"].append(copy.deepcopy(d["einkaufsquellen"][0]))
        self.assertIn("doppelt", texte(pruefe(d)))

    def test_mangelart_id_passt_nicht_zum_paar(self):
        d = mini_daten()
        d["mangelarten"][0]["id"] = "motor_irgendwas"
        self.assertIn("bauteil_mangel", texte(pruefe(d)))


# -------------------------------------------------------------------- 4. Kanon-Verweise

class TestKanonVerweise(unittest.TestCase):
    def test_unbekanntes_bauteil(self):
        d = mini_daten()
        d["mangelarten"][0]["bauteil"] = "fahrwerk"
        d["mangelarten"][0]["id"] = "fahrwerk_oelverlust"
        self.assertIn("steht nicht im Kanon", texte(pruefe(d)))

    def test_mangel_nicht_im_kanon(self):
        d = mini_daten()
        d["mangelarten"][0]["mangel"] = "erfundener_mangel"
        d["mangelarten"][0]["id"] = "motor_erfundener_mangel"
        self.assertIn("weder im Kanon", texte(pruefe(d)))

    def test_mangel_aus_zusatz_maengeln_ist_erlaubt(self):
        d = mini_daten()
        k = mini_katalog()
        k["zusatz_maengel"] = [{"bauteil": "lack", "mangel": "sonderfall"}]
        d["mangelarten"][1].update({"id": "lack_sonderfall", "mangel": "sonderfall",
                                    "modelle_im_katalog": 0})
        k["modelle"][0]["typische_maengel"] = [k["modelle"][0]["typische_maengel"][0]]
        d["kennzahlen"]["hinweise_gesamt"] = 3
        befunde = pruefe(d, katalog=k)
        self.assertEqual([], fehler(befunde), texte(befunde))

    def test_unbekannte_pruefstufe(self):
        d = mini_daten()
        d["pruefschritte"][0]["kanon_pruefstufe"] = "schnellcheck"
        self.assertIn("kanon_pruefstufe", texte(pruefe(d)))

    def test_pruefstufe_ohne_pruefschritt(self):
        d = mini_daten()
        d["pruefschritte"] = [p for p in d["pruefschritte"] if p["id"] != "gutachten"]
        d["mangelarten"][0]["bestaetigt_durch"] = ["technikpruefung", "vollcheck"]
        d["mangelarten"][1]["bestaetigt_durch"] = ["sichtpruefung", "vollcheck"]
        self.assertIn("getragen", texte(pruefe(d)))

    def test_deckt_auf_unbekannter_bereich(self):
        d = mini_daten()
        d["pruefschritte"][0]["deckt_auf"] = ["lack", "sternzeichen"]
        self.assertIn("sternzeichen", texte(pruefe(d)))

    def test_einkaufsquelle_nicht_im_kanon(self):
        d = mini_daten()
        d["einkaufsquellen"][0]["id"] = "flohmarkt"
        d["betrugsmuster"][0]["haeufigkeit_prozent"] = {"flohmarkt": 5}
        self.assertIn("steht nicht im Kanon", texte(pruefe(d)))

    def test_betrugsmuster_mit_unbekanntem_ereignis(self):
        d = mini_daten()
        d["betrugsmuster"][0]["kanon_ereignisse"] = ["gibt_es_nicht"]
        self.assertIn("gibt_es_nicht", texte(pruefe(d)))


# --------------------------------------------------------------- 5. Abgleich Fahrzeuge

class TestFahrzeugkatalog(unittest.TestCase):
    def test_katalogmangel_ohne_mangelart(self):
        d = mini_daten()
        d["mangelarten"] = [d["mangelarten"][0]]
        d["kennzahlen"].update({"mangelarten": 1, "hinweise_gesamt": 2})
        self.assertIn("kratzer", texte(pruefe(d)))

    def test_spanne_zu_eng_unten(self):
        d = mini_daten()
        d["mangelarten"][0]["reparaturkosten_spanne"]["von"] = 300
        self.assertIn("kleinsten Katalogwert", texte(pruefe(d)))

    def test_spanne_zu_eng_oben(self):
        d = mini_daten()
        d["mangelarten"][0]["reparaturkosten_spanne"]["bis"] = 700
        self.assertIn("groessten Katalogwert", texte(pruefe(d)))

    def test_stufe_weicht_vom_katalog_ab(self):
        d = mini_daten()
        d["mangelarten"][0]["pruefbar_ab_stufe"] = "sichtpruefung"
        d["mangelarten"][0]["bestaetigt_durch"] = ["sichtpruefung", "vollcheck", "gutachten"]
        self.assertIn("passt nicht zum Fahrzeugkatalog", texte(pruefe(d)))

    def test_modellzahl_falsch(self):
        d = mini_daten()
        d["mangelarten"][0]["modelle_im_katalog"] = 7
        self.assertIn("modelle_im_katalog", texte(pruefe(d)))

    def test_modellzahl_ohne_katalogeintrag(self):
        d = mini_daten()
        k = mini_katalog()
        k["zusatz_maengel"] = [{"bauteil": "lack", "mangel": "sonderfall"}]
        k["modelle"][0]["typische_maengel"] = [k["modelle"][0]["typische_maengel"][0]]
        d["mangelarten"][1].update({"id": "lack_sonderfall", "mangel": "sonderfall",
                                    "modelle_im_katalog": 3})
        d["kennzahlen"]["hinweise_gesamt"] = 3
        self.assertIn("nicht 0", texte(pruefe(d, katalog=k)))

    def test_kanonmangel_ohne_mangelart_ist_warnung(self):
        d = mini_daten()
        k = mini_kanon()
        k["bauteile"][0]["typische_maengel"] = ["oelverlust", "unrunder_lauf"]
        befunde = pruefe(d, kanon=k)
        self.assertEqual([], fehler(befunde), texte(befunde))
        self.assertIn("unrunder_lauf", texte(befunde, vi.WARNUNG))


# --------------------------------------------------------------------- 6. Fairnessregel

class TestFairness(unittest.TestCase):
    def test_mangelart_ohne_hinweis(self):
        d = mini_daten()
        d["mangelarten"][1]["hinweise"] = []
        d["kennzahlen"]["hinweise_gesamt"] = 2
        self.assertIn("ohne Hinweis", texte(pruefe(d)))

    def test_mangelart_ohne_bestaetigenden_schritt(self):
        d = mini_daten()
        d["mangelarten"][0]["bestaetigt_durch"] = []
        self.assertIn("bestaetigt_durch ist leer", texte(pruefe(d)))

    def test_bestaetigender_schritt_deckt_bauteil_nicht_ab(self):
        d = mini_daten()
        d["mangelarten"][0]["bestaetigt_durch"] = ["sichtpruefung"]
        d["pruefschritte"][0]["deckt_auf"] = ["lack"]
        self.assertIn("deckt das Bauteil", texte(pruefe(d)))

    def test_bestaetigender_schritt_zu_oberflaechlich(self):
        d = mini_daten()
        d["mangelarten"][0]["bestaetigt_durch"] = ["sichtpruefung"]
        self.assertIn("weniger gruendlich", texte(pruefe(d)))

    def test_hinweis_mit_erkennbarkeit_null(self):
        d = mini_daten()
        d["mangelarten"][1]["hinweise"][0]["erkennbarkeit_prozent"] = 0
        self.assertIn("nie erscheint", texte(pruefe(d)))

    def test_nur_kostenpflichtige_hinweise_ist_warnung(self):
        d = mini_daten()
        d["mangelarten"][0]["hinweise"] = [hinweis("messbar", "technikpruefung", 85)]
        d["kennzahlen"]["hinweise_gesamt"] = 2
        befunde = pruefe(d)
        self.assertEqual([], fehler(befunde), texte(befunde))
        self.assertIn("kostenlosen Pruefschritt", texte(befunde, vi.WARNUNG))

    def test_hinweis_ohne_englischen_text(self):
        d = mini_daten()
        d["mangelarten"][0]["hinweise"][0]["text_en"] = ""
        self.assertIn("text_en", texte(pruefe(d)))

    def test_hinweis_mit_unbekannter_art(self):
        d = mini_daten()
        d["mangelarten"][0]["hinweise"][0]["art"] = "telepathisch"
        self.assertIn("telepathisch", texte(pruefe(d)))

    def test_hinweis_mit_unbekanntem_pruefschritt(self):
        d = mini_daten()
        d["mangelarten"][0]["hinweise"][0]["pruefschritt"] = "kristallkugel"
        self.assertIn("kristallkugel", texte(pruefe(d)))

    def test_herkunft_der_kosten_fehlt(self):
        d = mini_daten()
        d["mangelarten"][0]["reparaturkosten_spanne"]["herkunft"] = ""
        self.assertIn("herkunft", texte(pruefe(d)))


# ------------------------------------------------------------------ 7. Wahrscheinlichkeiten

class TestProzentwerte(unittest.TestCase):
    def test_erkennbarkeit_ueber_hundert(self):
        d = mini_daten()
        d["mangelarten"][0]["hinweise"][0]["erkennbarkeit_prozent"] = 120
        self.assertIn("zwischen 0 und 100", texte(pruefe(d)))

    def test_erkennbarkeit_negativ(self):
        d = mini_daten()
        d["mangelarten"][0]["hinweise"][0]["erkennbarkeit_prozent"] = -5
        self.assertIn("zwischen 0 und 100", texte(pruefe(d)))

    def test_trefferwahrscheinlichkeit_kein_zahlenwert(self):
        d = mini_daten()
        d["pruefschritte"][0]["trefferwahrscheinlichkeit"] = "hoch"
        self.assertIn("trefferwahrscheinlichkeit", texte(pruefe(d)))

    def test_haeufigkeit_ueber_hundert(self):
        d = mini_daten()
        d["betrugsmuster"][0]["haeufigkeit_prozent"]["privatinserat"] = 101
        self.assertIn("zwischen 0 und 100", texte(pruefe(d)))

    def test_wertminderung_verdreht(self):
        d = mini_daten()
        d["mangelarten"][0]["wertminderung_prozent"] = {"von": 9, "bis": 3, "herkunft": "x"}
        self.assertIn("von ist groesser als bis", texte(pruefe(d)))

    def test_negative_pruefkosten(self):
        d = mini_daten()
        d["pruefschritte"][1]["kosten_eur"] = -10
        self.assertIn("kosten_eur", texte(pruefe(d)))

    def test_dauer_null(self):
        d = mini_daten()
        d["pruefschritte"][1]["dauer_minuten"] = 0
        self.assertIn("dauer_minuten", texte(pruefe(d)))

    def test_diagnosebonus_zu_hoch(self):
        d = mini_daten()
        d["meisterschaft"]["stufen"][1]["diagnosebonus"] = 80
        self.assertIn("diagnosebonus", texte(pruefe(d)))


# ------------------------------------------------------------------------- 8. Betrug

class TestBetrug(unittest.TestCase):
    def test_zu_wenige_hinweise(self):
        d = mini_daten()
        d["betrugsmuster"][0]["hinweise"] = d["betrugsmuster"][0]["hinweise"][:2]
        self.assertIn("mindestens 3 Hinweise", texte(pruefe(d)))

    def test_praktisch_unerkennbar(self):
        d = mini_daten()
        for h in d["betrugsmuster"][0]["hinweise"]:
            h["erkennbarkeit_prozent"] = 20
        self.assertIn("Erkennbarkeit", texte(pruefe(d)))

    def test_erkennung_nur_gegen_geld(self):
        d = mini_daten()
        for h in d["betrugsmuster"][0]["hinweise"]:
            h["pruefschritt"] = "vollcheck"
            h["art"] = "messbar"
        self.assertIn("kostenlosen Pruefschritten", texte(pruefe(d)))

    def test_ohne_gegenprobe(self):
        d = mini_daten()
        d["betrugsmuster"][0]["gegenprobe"] = {}
        self.assertIn("ohne Gegenprobe", texte(pruefe(d)))

    def test_gegenprobe_zu_unsicher(self):
        d = mini_daten()
        d["betrugsmuster"][0]["gegenprobe"]["sicherheit_prozent"] = 30
        self.assertIn("Sicherheit", texte(pruefe(d)))

    def test_gegenprobe_mit_unbekanntem_schritt(self):
        d = mini_daten()
        d["betrugsmuster"][0]["gegenprobe"]["pruefschritte"] = ["wahrsagerei"]
        self.assertIn("wahrsagerei", texte(pruefe(d)))

    def test_folgen_unvollstaendig(self):
        d = mini_daten()
        del d["betrugsmuster"][0]["folgen"]["selbst_verschwiegen"]
        self.assertIn("selbst_verschwiegen", texte(pruefe(d)))

    def test_unbekannte_quelle_in_haeufigkeit(self):
        d = mini_daten()
        d["betrugsmuster"][0]["haeufigkeit_prozent"]["schwarzmarkt"] = 5
        self.assertIn("schwarzmarkt", texte(pruefe(d)))

    def test_fehlende_quelle_ist_warnung(self):
        d = mini_daten()
        k = mini_kanon()
        k["einkaufsquellen"].append({"id": "import"})
        d["einkaufsquellen"].append({
            "id": "import", "name_de": "Import", "name_en": "Import",
            "preisfaktor_bereich": [0.68, 0.88], "maengelrisiko": 1.35,
            "verdeckter_anteil_prozent": 65, "auswahlgroesse_je_marktwoche": [2, 20],
            "freischaltung": "x", "zeitaufwand_minuten": [120, 300],
            "typische_falle": "x", "quelle": "K1"})
        d["kennzahlen"]["einkaufsquellen"] = 2
        befunde = pruefe(d, kanon=k)
        self.assertEqual([], fehler(befunde), texte(befunde))
        self.assertIn("keine Haeufigkeit", texte(befunde, vi.WARNUNG))


# ------------------------------------------------------------------ 9. Einkaufsquellen

class TestEinkaufsquellen(unittest.TestCase):
    def test_preisfaktor_verdreht(self):
        d = mini_daten()
        d["einkaufsquellen"][0]["preisfaktor_bereich"] = [0.9, 0.6]
        self.assertIn("unplausibel", texte(pruefe(d)))

    def test_preisfaktor_ueber_eins_fuenf(self):
        d = mini_daten()
        d["einkaufsquellen"][0]["preisfaktor_bereich"] = [1.4, 1.9]
        self.assertIn("unplausibel", texte(pruefe(d)))

    def test_maengelrisiko_null(self):
        d = mini_daten()
        d["einkaufsquellen"][0]["maengelrisiko"] = 0
        self.assertIn("maengelrisiko", texte(pruefe(d)))

    def test_auswahlgroesse_verdreht(self):
        d = mini_daten()
        d["einkaufsquellen"][0]["auswahlgroesse_je_marktwoche"] = [30, 6]
        self.assertIn("auswahlgroesse_je_marktwoche", texte(pruefe(d)))

    def test_pflichtfeld_fehlt(self):
        d = mini_daten()
        del d["einkaufsquellen"][0]["typische_falle"]
        self.assertIn("typische_falle", texte(pruefe(d)))


# ------------------------------------------------------------------ 10. Anzeigenfloskeln

class TestFloskeln(unittest.TestCase):
    def test_zu_wenige_floskeln(self):
        d = mini_daten()
        d["anzeigenfloskeln"] = d["anzeigenfloskeln"][:14]
        d["kennzahlen"]["anzeigenfloskeln"] = 14
        self.assertIn("mindestens 15", texte(pruefe(d)))

    def test_unbekannte_belegstaerke(self):
        d = mini_daten()
        d["anzeigenfloskeln"][0]["belegstaerke"] = "Z"
        self.assertIn("belegstaerke", texte(pruefe(d)))

    def test_fehlende_bedeutung(self):
        d = mini_daten()
        d["anzeigenfloskeln"][0]["bedeutung_en"] = ""
        self.assertIn("bedeutung_en", texte(pruefe(d)))

    def test_viele_schaetzungen_ist_warnung(self):
        d = mini_daten()
        for f in d["anzeigenfloskeln"][:5]:
            f["belegstaerke"] = "S"
        befunde = pruefe(d)
        self.assertEqual([], fehler(befunde), texte(befunde))
        self.assertIn("Schaetzung", texte(befunde, vi.WARNUNG))


# ----------------------------------------------------------------- 11. Pruefgrenzen

class TestPruefgrenzen(unittest.TestCase):
    def test_nachrechnung(self):
        grenzen = vi.pruefgrenzen(mini_daten())
        self.assertAlmostEqual(0.0, grenzen["probefahrt"])
        self.assertAlmostEqual(700.0, grenzen["technikpruefung"], places=6)
        self.assertAlmostEqual(1780.0, grenzen["vollcheck"], places=6)
        self.assertAlmostEqual(11960.0, grenzen["gutachten"], places=6)

    def test_dokumentierte_grenze_falsch(self):
        d = mini_daten()
        d["pruefgrenze"]["grenzen_eur"]["vollcheck"] = 900
        self.assertIn("grenzen_eur", texte(pruefe(d)))

    def test_stufe_ohne_nutzen(self):
        d = mini_daten()
        d["pruefgrenze"]["schaetzfehler_je_stufe"]["vollcheck"] = 0.09
        self.assertIn("senkt den Schaetzfehler nicht", texte(pruefe(d)))

    def test_kostenlose_stufe_mit_grenze(self):
        d = mini_daten()
        d["pruefgrenze"]["kosten_je_stufe_eur"]["probefahrt"] = 0
        d["pruefgrenze"]["grenzen_eur"]["probefahrt"] = 500
        self.assertIn("grenzen_eur", texte(pruefe(d)))

    def test_pruefkosten_quote(self):
        zeilen = vi.pruefkosten_quote(mini_daten(), (10000,))
        self.assertEqual(1, len(zeilen))
        self.assertEqual(437, zeilen[0]["vollpruefung_eur"])
        self.assertAlmostEqual(0.0437, zeilen[0]["vollpruefung_anteil"], places=6)


# ------------------------------------------------------------------- 12. Abgleich K1

class TestK1(unittest.TestCase):
    def test_pruefkosten_weichen_von_k1_ab(self):
        d = mini_daten()
        d["pruefschritte"][2]["kosten_eur"] = 59
        d["pruefgrenze"]["kosten_je_stufe_eur"]["technikpruefung"] = 59
        d["pruefgrenze"]["grenzen_eur"]["technikpruefung"] = 59 / 0.07
        d["kennzahlen"]["vollpruefung_kosten_eur"] = 447
        self.assertIn("K1 nennt 49", texte(pruefe(d)))

    def test_schaetzfehler_weicht_von_k1_ab(self):
        d = mini_daten()
        d["pruefgrenze"]["schaetzfehler_je_stufe"]["vollcheck"] = 0.03
        d["pruefgrenze"]["grenzen_eur"]["vollcheck"] = 89 / 0.06
        d["pruefgrenze"]["grenzen_eur"]["gutachten"] = 299 / 0.015
        self.assertIn("K1 nennt", texte(pruefe(d)))

    def test_preisfaktor_weicht_von_k1_ab(self):
        d = mini_daten()
        d["einkaufsquellen"][0]["preisfaktor_bereich"] = [0.5, 0.7]
        self.assertIn("aus K1 folgt", texte(pruefe(d)))

    def test_kommission_weicht_von_k1_ab(self):
        d = mini_daten()
        d["auktion"]["kommission_fix_eur"] = 300
        self.assertIn("K1 nennt 250", texte(pruefe(d)))


# -------------------------------------------------------------- 13. Auktion und Mengen

class TestAuktionUndKennzahlen(unittest.TestCase):
    def test_anteile_summieren_nicht(self):
        d = mini_daten()
        d["auktion"]["ki_haendler"][0]["anteil_prozent"] = 50
        self.assertIn("summieren", texte(pruefe(d)))

    def test_formate_fehlen(self):
        d = mini_daten()
        d["auktion"]["formate"] = []
        self.assertIn("auktion.formate", texte(pruefe(d)))

    def test_kennzahl_falsch(self):
        d = mini_daten()
        d["kennzahlen"]["mangelarten"] = 99
        self.assertIn("kennzahlen.mangelarten", texte(pruefe(d)))

    def test_routine_mit_unbekanntem_schritt(self):
        d = mini_daten()
        d["pruefroutinen"][0]["schritte"] = ["sichtpruefung", "handauflegen"]
        self.assertIn("handauflegen", texte(pruefe(d)))

    def test_meisterschaft_mit_unbekannter_routine(self):
        d = mini_daten()
        d["meisterschaft"]["stufen"][1]["routine"] = "routine_gross"
        self.assertIn("routine_gross", texte(pruefe(d)))


# ------------------------------------------------------------------- 14. Dateiformalien

class TestDateiFormalien(unittest.TestCase):
    def test_crlf_wird_abgelehnt(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            pfad = os.path.join(ordner, "daten", "inspektion.json")
            with open(pfad, "wb") as f:
                f.write(b'{\r\n"kapitel": "K9"\r\n}')
            with self.assertRaises(KanonFehler) as ctx:
                vi.lies_json(ordner, vi.INSPEKTION_DATEI)
            self.assertIn("LF", str(ctx.exception))

    def test_kaputtes_json(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            with open(os.path.join(ordner, "daten", "inspektion.json"), "w", encoding="utf-8") as f:
                f.write('{"kapitel": ')
            with self.assertRaises(KanonFehler):
                vi.lies_json(ordner, vi.INSPEKTION_DATEI)

    def test_liste_statt_objekt(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            with open(os.path.join(ordner, "daten", "inspektion.json"), "w", encoding="utf-8") as f:
                f.write("[]")
            with self.assertRaises(KanonFehler) as ctx:
                vi.lies_json(ordner, vi.INSPEKTION_DATEI)
            self.assertIn("Objekt", str(ctx.exception))

    def test_fehlende_datei(self):
        with tempfile.TemporaryDirectory() as ordner:
            with self.assertRaises(KanonFehler):
                vi.lies_json(ordner, vi.INSPEKTION_DATEI)

    def test_kein_utf8(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            with open(os.path.join(ordner, "daten", "inspektion.json"), "wb") as f:
                f.write(b'{"a": "\xff\xfe"}')
            with self.assertRaises(KanonFehler) as ctx:
                vi.lies_json(ordner, vi.INSPEKTION_DATEI)
            self.assertIn("UTF-8", str(ctx.exception))


# ------------------------------------------------------- 15. Die echten Projektdateien

class TestEchteDateien(unittest.TestCase):
    """Gegen die echten Dateien im Projekt - kein Mock, keine Behauptung."""

    @classmethod
    def setUpClass(cls):
        cls.kanon, cls.kanon_hinweis = vi.lade_kanon_robust(PROJEKT)
        cls.daten = vi.lies_json(PROJEKT, vi.INSPEKTION_DATEI)
        cls.katalog = vi.lies_json(PROJEKT, vi.KATALOG_DATEI)
        try:
            cls.preismodell = vi.lies_json(PROJEKT, vi.PREISMODELL_DATEI)
        except KanonFehler:
            cls.preismodell = None

    def test_keine_fehler(self):
        befunde = vi.pruefe_inspektion(self.daten, self.kanon, self.katalog, self.preismodell,
                                       self.kanon_hinweis)
        self.assertEqual([], fehler(befunde), texte(befunde))

    def test_alle_katalogmaengel_abgedeckt(self):
        paare = vi.katalog_maengel(self.katalog)
        vorhanden = {(m["bauteil"], m["mangel"]) for m in self.daten["mangelarten"]}
        self.assertEqual(set(), set(paare) - vorhanden)

    def test_jede_mangelart_hat_hinweis_und_pruefschritt(self):
        for m in self.daten["mangelarten"]:
            self.assertTrue(m["hinweise"], m["id"])
            self.assertTrue(m["bestaetigt_durch"], m["id"])

    def test_jedes_betrugsmuster_erkennbar(self):
        for b in self.daten["betrugsmuster"]:
            self.assertGreaterEqual(len(b["hinweise"]), vi.BETRUG_MIN_HINWEISE, b["id"])
            beste = max(h["erkennbarkeit_prozent"] for h in b["hinweise"])
            self.assertGreaterEqual(beste, vi.BETRUG_MIN_ERKENNBARKEIT, b["id"])
            self.assertGreaterEqual(b["gegenprobe"]["sicherheit_prozent"],
                                    vi.GEGENPROBE_MIN_SICHERHEIT, b["id"])

    def test_mindestens_fuenfzehn_floskeln_mit_bedeutung(self):
        self.assertGreaterEqual(len(self.daten["anzeigenfloskeln"]), 15)
        for f in self.daten["anzeigenfloskeln"]:
            self.assertTrue(f["bedeutung_de"].strip(), f["id"])
            self.assertTrue(f["bedeutung_en"].strip(), f["id"])

    def test_einkaufsquellen_des_auftrags_vorhanden(self):
        verlangt = {"privatinserat", "zeitungsanzeige", "haendlerauktion", "onlineauktion",
                    "insolvenzposten", "inzahlungnahme", "import", "bekanntenkreis"}
        vorhanden = {q["id"] for q in self.daten["einkaufsquellen"]}
        self.assertEqual(set(), verlangt - vorhanden)

    def test_kapitel_nennt_die_dateien(self):
        pfad = os.path.join(PROJEKT, "docs", "kapitel", "K9-Einkauf-und-Inspektion.md")
        if not os.path.exists(pfad):
            self.skipTest("Kapiteldatei noch nicht geschrieben")
        with open(pfad, encoding="utf-8") as f:
            text = f.read()
        for name in ("daten/inspektion.json", "tools/validate_inspektion.py"):
            self.assertIn(name, text)

    def test_main_laeuft_durch(self):
        puffer = io.StringIO()
        with redirect_stdout(puffer):
            code = vi.main(["--basis", PROJEKT, "--kurz"])
        self.assertEqual(0, code, puffer.getvalue())
        self.assertIn("IN ORDNUNG", puffer.getvalue())

    def test_main_tabelle(self):
        puffer = io.StringIO()
        with redirect_stdout(puffer):
            code = vi.main(["--basis", PROJEKT, "--tabelle"])
        self.assertEqual(0, code)
        self.assertIn("Pruefgrenzen", puffer.getvalue())

    def test_main_streng(self):
        """Mit --streng gruen - solange keine fremde Kanon-Ergaenzung kaputt ist.

        Ist eine fremde Datei unter daten/kanon_vorschlaege/ fehlerhaft, meldet der Pruefer dazu
        bewusst eine Warnung, und --streng darf anschlagen. Gefordert ist dann nur: kein FEHLER.
        """
        puffer = io.StringIO()
        with redirect_stdout(puffer):
            code = vi.main(["--basis", PROJEKT, "--streng", "--kurz"])
        ausgabe = puffer.getvalue()
        if self.kanon_hinweis:
            self.assertNotIn("--- FEHLER", ausgabe)
        else:
            self.assertEqual(0, code, ausgabe)

    def test_eigene_kanonergaenzung_ist_gueltiges_json(self):
        eigen = vi.lies_json(PROJEKT, vi.K9_VORSCHLAG)
        self.assertEqual("K9", eigen.get("kapitel"))
        erlaubt = {"ereignisse", "statistiken", "einkaufsquellen", "statistik_einheiten"}
        for schluessel in eigen:
            if schluessel.startswith("_") or schluessel in ("kapitel", "version", "regelversion", "stand"):
                continue
            self.assertIn(schluessel, erlaubt, f"{schluessel} darf der Kanon nicht ergaenzt bekommen")

    def test_json_ist_stabil_formatiert(self):
        """Die Datei muss mit zwei Leerzeichen eingerueckt und ohne Escapes geschrieben sein."""
        pfad = os.path.join(PROJEKT, vi.INSPEKTION_DATEI)
        with open(pfad, encoding="utf-8") as f:
            text = f.read()
        neu = json.dumps(self.daten, ensure_ascii=False, indent=2) + "\n"
        self.assertEqual(neu, text)


if __name__ == "__main__":
    unittest.main()
