#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_welt.py.

Zwei Arten von Tests:
  1. Einzelpruefungen gegen einen kleinen, erfundenen Minimalkanon. Jeder Test baut absichtlich
     einen Fehler ein und prueft, dass genau er gemeldet wird – und dass die fehlerfreie
     Fassung sauber durchlaeuft. So ist belegt, dass der Pruefer nicht nur schweigt.
  2. Abnahmetests gegen die echten Dateien daten/welt.json, daten/kanon.json und
     daten/kanon_vorschlaege/w1_weltbibel.json: keine Fehler, alle Kanon-Figuren vorhanden,
     alle Regionen mit vollstaendigem Nachfrageprofil.

Aufruf:
    cd /home/user/MMO/Autohaus && python3 -m unittest tools.test_validate_welt -v
    oder: python3 tools/test_validate_welt.py

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import copy
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import validate_welt as vw  # noqa: E402

PROJEKT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# --------------------------------------------------------------------- Minimaldaten

def minimalkanon() -> dict:
    """Ein kleiner Kanon mit genau dem, was validate_welt braucht."""
    return {
        "version": 1,
        "regelversion": "pruef_v1",
        "welt": {
            "stadt": {"id": "teststadt", "nachbarstadt": {"id": "nachbarort"}},
            "regionen": [{"id": "nord"}, {"id": "sued"}],
            "kalender": {"tage_pro_monat": 28, "monate": ["januar", "februar"]},
        },
        "segmente": [{"id": "klein"}, {"id": "gross"}],
        "personen": [
            {"id": "anna_test", "bereich": "privat"},
            {"id": "bodo_test", "bereich": "geschaeft"},
        ],
        "orte": [
            {"id": "hof_test", "region": "nord"},
            {"id": "amt_test", "region": "sued"},
        ],
        "ereignisse": [{"id": "jahresereignis_begonnen"}],
        "kundentypen": [{"id": "familie"}],
    }


def minimalwelt() -> dict:
    """Eine fehlerfreie Weltbibel zum Minimalkanon."""
    return {
        "version": 1,
        "regelversion": "pruef_v1",
        "stand": "2026-11-27",
        "kapitel": "Test",
        "status": "Test",
        "stadt": {"name_de": "Teststadt", "name_en": "Teststadt",
                  "fluss_de": "Testfluss", "fluss_en": "Test river"},
        "gebiete": [{"id": "umland", "name_de": "Umland", "name_en": "Hinterland",
                     "art_de": "Umland", "art_en": "Hinterland"}],
        "regionen": [
            {"id": "nord", "name_de": "Nord", "name_en": "North", "kurz_de": "N", "kurz_en": "N",
             "preisniveau_faktor": 1.0, "nachfrage": {"klein": 1.0, "gross": 0.5},
             "kundentypen_schwerpunkt": ["familie"], "strassen": ["teststrasse"]},
            {"id": "sued", "name_de": "Sued", "name_en": "South", "kurz_de": "S", "kurz_en": "S",
             "preisniveau_faktor": 1.0, "nachfrage": {"klein": 0.8, "gross": 1.2},
             "strassen": []},
        ],
        "strassen": [{"id": "teststrasse", "name_de": "Teststrasse", "name_en": "Teststrasse",
                      "region": "nord", "art_de": "Strasse", "art_en": "Road",
                      "beschreibung": "Eine Strasse."}],
        "orte": [
            {"id": "hof_test", "name_de": "Hof", "name_en": "Yard", "region": "nord",
             "strasse": "teststrasse", "art_de": "Eigenes", "art_en": "Own",
             "atmosphaere": "Still.", "erste_zeile": "Es ist still.", "personen": ["anna_test"]},
            {"id": "amt_test", "name_de": "Amt", "name_en": "Office", "region": "sued",
             "art_de": "Behoerde", "art_en": "Authority",
             "atmosphaere": "Warten.", "erste_zeile": "Nummer 12."},
        ],
        "figuren": [
            {"id": "anna_test", "name_de": "Anna", "name_en": "Anna", "rolle_de": "Oma",
             "rolle_en": "Grandmother", "bereich": "privat", "region": "nord", "ort": "hof_test",
             "aussehen": "Klein.", "herkunft": "Von hier.", "beruf": "Rente.",
             "sprechweise": "Knapp.", "will_de": "Ruhe", "will_en": "Quiet",
             "verbirgt": "Nichts.", "zum_spieler": "Rueckhalt.",
             "beispielsaetze": [{"de": "So.", "en": "So."}, {"de": "Na gut.", "en": "All right."}],
             "entwicklung": ["eins", "zwei", "drei"]},
            {"id": "bodo_test", "name_de": "Bodo", "name_en": "Bodo", "rolle_de": "Haendler",
             "rolle_en": "Dealer", "bereich": "geschaeft", "region": "sued", "ort": "amt_test",
             "aussehen": "Gross.", "herkunft": "Nachbarort.", "beruf": "Handel.",
             "sprechweise": "Schnell.", "will_de": "Umsatz", "will_en": "Turnover",
             "verbirgt": "Etwas.", "zum_spieler": "Wettbewerb.",
             "beispielsaetze": [{"de": "Guenstig.", "en": "Cheap."}, {"de": "Heute.", "en": "Today."}],
             "entwicklung": ["eins", "zwei", "drei"]},
        ],
        "beziehungsarten": [
            {"id": "freundschaft", "name_de": "Freundschaft", "name_en": "Friendship",
             "gegenstuecke": ["freundschaft"]},
            {"id": "mentor", "name_de": "Mentor", "name_en": "Mentor", "gegenstuecke": ["schueler"]},
            {"id": "schueler", "name_de": "Schueler", "name_en": "Student", "gegenstuecke": ["mentor"]},
        ],
        "beziehungen": [
            {"von": "anna_test", "nach": "bodo_test", "art_von_nach": "mentor",
             "art_nach_von": "schueler", "beschreibung": "Sie hat ihn angelernt."},
        ],
        "jahreskalender": [
            {"id": "testfest", "name_de": "Testfest", "name_en": "Test festival", "art": "fest",
             "monat": "januar", "tag_im_monat": 5, "dauer_tage": 2, "gebiet": "nord",
             "vorankuendigung_tage": 7, "wirkung": "Viel Volk.", "erzaehlhaken": "Ein Haken.",
             "ereignisse": ["jahresereignis_begonnen"]},
        ],
        "medien": [
            {"id": "testblatt", "name_de": "Testblatt", "name_en": "Testblatt",
             "art_de": "Zeitung", "art_en": "Newspaper", "erscheint_de": "taeglich",
             "erscheint_en": "daily", "gebiet": "teststadt", "haltung": "Prueft nach.",
             "wirkung": "Kundenstrom."},
        ],
        "betriebe": [
            {"id": "betrieb_test", "name_de": "Testbetrieb", "name_en": "Test business",
             "art_de": "Handel", "art_en": "Trade", "region": "nord", "ort": "hof_test",
             "person": "anna_test", "rolle_im_spiel": "Der eigene Hof."},
            {"id": "betrieb_ohne_figur", "name_de": "Lieferant", "name_en": "Supplier",
             "art_de": "Handel", "art_en": "Trade", "region": "sued", "ort": "amt_test",
             "inhaber_rolle": "Ein Lieferant ohne Namen", "rolle_im_spiel": "Liefert Teile."},
        ],
        "rivale": {
            "id": "testrivale", "name_de": "Testrivale", "name_en": "Test rival",
            "art_de": "Kette", "art_en": "Chain", "person": "bodo_test", "ort": "amt_test",
            "spielt_nach_denselben_regeln": True,
            "methoden": [{"id": "m1", "name_de": "Preis", "name_en": "Price",
                          "beschreibung": "Unterbietet.", "gegenmittel": "Ausweichen."}],
            "schwaechen": ["Keine Ortskenntnis."],
            "was_der_rivale_nicht_ist": "Kein Saboteur.",
        },
        "motive_und_themen": [{"id": "thema", "name_de": "Thema", "name_en": "Theme",
                               "kern_de": "Kern", "kern_en": "Core"}],
        "nicht_enthalten": [{"id": "nichts", "regel_de": "Nichts davon.",
                             "regel_en": "None of that.", "begruendung": "Weil."}],
        "offene_fragen": [{"id": "frage", "frage": "Offen?", "vorschlag": "Ja.", "status": "offen"}],
    }


def fehlertexte(befunde, stufe=vw.FEHLER) -> list[str]:
    return [b.text for b in befunde if b.stufe == stufe]


# ------------------------------------------------------------------- Einzelpruefungen

class TestSprachen(unittest.TestCase):
    def test_vollstaendige_welt_ohne_sprachfehler(self):
        self.assertEqual(fehlertexte(vw.pruefe_sprachen(minimalwelt())), [])

    def test_fehlendes_en_wird_gemeldet(self):
        welt = minimalwelt()
        del welt["regionen"][0]["name_en"]
        texte = fehlertexte(vw.pruefe_sprachen(welt))
        self.assertTrue(any("name_en" in t for t in texte), texte)

    def test_leeres_en_wird_gemeldet(self):
        welt = minimalwelt()
        welt["figuren"][0]["rolle_en"] = "   "
        texte = fehlertexte(vw.pruefe_sprachen(welt))
        self.assertTrue(any("rolle_en" in t for t in texte), texte)

    def test_fehlendes_de_wird_gemeldet(self):
        welt = minimalwelt()
        del welt["stadt"]["name_de"]
        texte = fehlertexte(vw.pruefe_sprachen(welt))
        self.assertTrue(any("name_de" in t for t in texte), texte)

    def test_sprachobjekt_braucht_beide_seiten(self):
        welt = minimalwelt()
        welt["figuren"][0]["beispielsaetze"][0] = {"de": "Nur deutsch."}
        texte = fehlertexte(vw.pruefe_sprachen(welt))
        self.assertTrue(any("Sprachobjekt" in t for t in texte), texte)


class TestFiguren(unittest.TestCase):
    def setUp(self):
        self.mengen = vw.kanon_mengen(minimalkanon())

    def test_saubere_figuren(self):
        self.assertEqual(fehlertexte(vw.pruefe_figuren(minimalwelt(), self.mengen)), [])

    def test_figur_ohne_kanon_ist_fehler(self):
        welt = minimalwelt()
        welt["figuren"][0]["id"] = "erfundene_person"
        texte = fehlertexte(vw.pruefe_figuren(welt, self.mengen))
        self.assertTrue(any("steht nicht im Kanon" in t for t in texte), texte)

    def test_fehlende_kanon_person_ist_fehler(self):
        welt = minimalwelt()
        welt["figuren"] = welt["figuren"][:1]
        texte = fehlertexte(vw.pruefe_figuren(welt, self.mengen))
        self.assertTrue(any("bodo_test" in t and "fehlt" in t for t in texte), texte)

    def test_falscher_bereich(self):
        welt = minimalwelt()
        welt["figuren"][0]["bereich"] = "irgendwas"
        texte = fehlertexte(vw.pruefe_figuren(welt, self.mengen))
        self.assertTrue(any("bereich" in t for t in texte), texte)

    def test_unbekannter_ort_bei_figur(self):
        welt = minimalwelt()
        welt["figuren"][0]["ort"] = "gibt_es_nicht"
        texte = fehlertexte(vw.pruefe_figuren(welt, self.mengen))
        self.assertTrue(any("gibt_es_nicht" in t for t in texte), texte)

    def test_fehlendes_pflichtfeld(self):
        welt = minimalwelt()
        del welt["figuren"][1]["verbirgt"]
        texte = fehlertexte(vw.pruefe_figuren(welt, self.mengen))
        self.assertTrue(any("verbirgt" in t for t in texte), texte)

    def test_zu_wenige_beispielsaetze_ist_warnung(self):
        welt = minimalwelt()
        welt["figuren"][0]["beispielsaetze"] = [{"de": "Eins.", "en": "One."}]
        befunde = vw.pruefe_figuren(welt, self.mengen)
        self.assertEqual(fehlertexte(befunde), [])
        self.assertTrue(any("Beispielsaetze" in t for t in fehlertexte(befunde, vw.WARNUNG)))


class TestRegionen(unittest.TestCase):
    def setUp(self):
        self.mengen = vw.kanon_mengen(minimalkanon())

    def test_saubere_regionen(self):
        self.assertEqual(fehlertexte(vw.pruefe_regionen(minimalwelt(), self.mengen)), [])

    def test_unvollstaendiges_nachfrageprofil(self):
        welt = minimalwelt()
        del welt["regionen"][0]["nachfrage"]["gross"]
        texte = fehlertexte(vw.pruefe_regionen(welt, self.mengen))
        self.assertTrue(any("gross" in t and "fehlt" in t for t in texte), texte)

    def test_fehlendes_nachfrageprofil(self):
        welt = minimalwelt()
        del welt["regionen"][1]["nachfrage"]
        texte = fehlertexte(vw.pruefe_regionen(welt, self.mengen))
        self.assertTrue(any("nachfrage" in t for t in texte), texte)

    def test_unbekanntes_segment(self):
        welt = minimalwelt()
        welt["regionen"][0]["nachfrage"]["flugzeug"] = 1.0
        texte = fehlertexte(vw.pruefe_regionen(welt, self.mengen))
        self.assertTrue(any("flugzeug" in t for t in texte), texte)

    def test_nachfrage_muss_positiv_sein(self):
        welt = minimalwelt()
        welt["regionen"][0]["nachfrage"]["klein"] = 0
        texte = fehlertexte(vw.pruefe_regionen(welt, self.mengen))
        self.assertTrue(any("positive Zahl" in t for t in texte), texte)

    def test_nachfrage_darf_kein_wahrheitswert_sein(self):
        welt = minimalwelt()
        welt["regionen"][0]["nachfrage"]["klein"] = True
        texte = fehlertexte(vw.pruefe_regionen(welt, self.mengen))
        self.assertTrue(any("positive Zahl" in t for t in texte), texte)

    def test_region_ausserhalb_des_kanons(self):
        welt = minimalwelt()
        welt["regionen"][0]["id"] = "west"
        texte = fehlertexte(vw.pruefe_regionen(welt, self.mengen))
        self.assertTrue(any("kanon.welt.regionen" in t for t in texte), texte)

    def test_preisniveau_ausserhalb_der_streuung_ist_warnung(self):
        welt = minimalwelt()
        welt["regionen"][0]["preisniveau_faktor"] = 1.4
        befunde = vw.pruefe_regionen(welt, self.mengen)
        self.assertEqual(fehlertexte(befunde), [])
        self.assertTrue(any("R1 §2.10" in t for t in fehlertexte(befunde, vw.WARNUNG)))


class TestBeziehungen(unittest.TestCase):
    def setUp(self):
        self.mengen = vw.kanon_mengen(minimalkanon())

    def test_saubere_beziehung(self):
        befunde = vw.pruefe_beziehungen(minimalwelt(), self.mengen)
        self.assertEqual(fehlertexte(befunde), [])

    def test_nicht_beidseitig_stimmig(self):
        welt = minimalwelt()
        welt["beziehungen"][0]["art_nach_von"] = "mentor"
        texte = fehlertexte(vw.pruefe_beziehungen(welt, self.mengen))
        self.assertTrue(any("Nicht beidseitig stimmig" in t for t in texte), texte)

    def test_unbekannte_art(self):
        welt = minimalwelt()
        welt["beziehungen"][0]["art_von_nach"] = "erfunden"
        texte = fehlertexte(vw.pruefe_beziehungen(welt, self.mengen))
        self.assertTrue(any("art_von_nach" in t for t in texte), texte)

    def test_selbstbezug(self):
        welt = minimalwelt()
        welt["beziehungen"][0]["nach"] = "anna_test"
        texte = fehlertexte(vw.pruefe_beziehungen(welt, self.mengen))
        self.assertTrue(any("Selbstbezug" in t for t in texte), texte)

    def test_doppeltes_paar_auch_umgedreht(self):
        welt = minimalwelt()
        welt["beziehungen"].append({"von": "bodo_test", "nach": "anna_test",
                                    "art_von_nach": "schueler", "art_nach_von": "mentor",
                                    "beschreibung": "Nochmal."})
        texte = fehlertexte(vw.pruefe_beziehungen(welt, self.mengen))
        self.assertTrue(any("schon in" in t for t in texte), texte)

    def test_unbekannte_person(self):
        welt = minimalwelt()
        welt["beziehungen"][0]["nach"] = "niemand_test"
        texte = fehlertexte(vw.pruefe_beziehungen(welt, self.mengen))
        self.assertTrue(any("niemand_test" in t for t in texte), texte)

    def test_gegenstueck_muss_zurueckzeigen(self):
        welt = minimalwelt()
        welt["beziehungsarten"][1]["gegenstuecke"] = ["freundschaft"]
        texte = fehlertexte(vw.pruefe_beziehungen(welt, self.mengen))
        self.assertTrue(any("nennt 'mentor' nicht zurueck" in t for t in texte), texte)

    def test_art_ohne_gegenstueck(self):
        welt = minimalwelt()
        welt["beziehungsarten"][0]["gegenstuecke"] = []
        texte = fehlertexte(vw.pruefe_beziehungen(welt, self.mengen))
        self.assertTrue(any("gegenstuecke" in t for t in texte), texte)

    def test_figur_ohne_beziehung_ist_warnung(self):
        welt = minimalwelt()
        welt["beziehungen"] = []
        befunde = vw.pruefe_beziehungen(welt, self.mengen)
        warnungen = fehlertexte(befunde, vw.WARNUNG)
        self.assertEqual(len([w for w in warnungen if "Beziehungsgeflecht" in w]), 2, warnungen)


class TestOrteUndStrassen(unittest.TestCase):
    def setUp(self):
        self.kanon = minimalkanon()
        self.mengen = vw.kanon_mengen(self.kanon)

    def test_saubere_orte(self):
        self.assertEqual(fehlertexte(vw.pruefe_orte(minimalwelt(), self.kanon, self.mengen)), [])

    def test_region_widerspricht_dem_kanon(self):
        welt = minimalwelt()
        welt["orte"][0]["region"] = "sued"
        texte = fehlertexte(vw.pruefe_orte(welt, self.kanon, self.mengen))
        self.assertTrue(any("widerspricht dem Kanon" in t for t in texte), texte)

    def test_unbekannte_strasse_am_ort(self):
        welt = minimalwelt()
        welt["orte"][0]["strasse"] = "nirgendweg"
        texte = fehlertexte(vw.pruefe_orte(welt, self.kanon, self.mengen))
        self.assertTrue(any("nirgendweg" in t for t in texte), texte)

    def test_ort_ausserhalb_des_kanons(self):
        welt = minimalwelt()
        welt["orte"][0]["id"] = "neuer_ort"
        texte = fehlertexte(vw.pruefe_orte(welt, self.kanon, self.mengen))
        self.assertTrue(any("steht nicht im Kanon" in t for t in texte), texte)

    def test_strasse_mit_unbekannter_region(self):
        welt = minimalwelt()
        welt["strassen"][0]["region"] = "osten"
        texte = fehlertexte(vw.pruefe_strassen(welt, self.mengen))
        self.assertTrue(any("osten" in t for t in texte), texte)

    def test_region_verweist_auf_unbekannte_strasse(self):
        welt = minimalwelt()
        welt["regionen"][0]["strassen"] = ["phantomweg"]
        texte = fehlertexte(vw.pruefe_strassen(welt, self.mengen))
        self.assertTrue(any("phantomweg" in t for t in texte), texte)


class TestKalenderMedienBetriebeRivale(unittest.TestCase):
    def setUp(self):
        self.mengen = vw.kanon_mengen(minimalkanon())

    def test_sauberer_kalender(self):
        self.assertEqual(fehlertexte(vw.pruefe_kalender(minimalwelt(), self.mengen)), [])

    def test_unbekannter_monat(self):
        welt = minimalwelt()
        welt["jahreskalender"][0]["monat"] = "nebelung"
        texte = fehlertexte(vw.pruefe_kalender(welt, self.mengen))
        self.assertTrue(any("nebelung" in t for t in texte), texte)

    def test_tag_ausserhalb_des_monats(self):
        welt = minimalwelt()
        welt["jahreskalender"][0]["tag_im_monat"] = 31
        texte = fehlertexte(vw.pruefe_kalender(welt, self.mengen))
        self.assertTrue(any("tag_im_monat" in t for t in texte), texte)

    def test_unbekanntes_ereignis(self):
        welt = minimalwelt()
        welt["jahreskalender"][0]["ereignisse"] = ["gibt_es_nicht"]
        texte = fehlertexte(vw.pruefe_kalender(welt, self.mengen))
        self.assertTrue(any("gibt_es_nicht" in t for t in texte), texte)

    def test_fehlende_vorankuendigung(self):
        welt = minimalwelt()
        del welt["jahreskalender"][0]["vorankuendigung_tage"]
        texte = fehlertexte(vw.pruefe_kalender(welt, self.mengen))
        self.assertTrue(any("vorankuendigung_tage" in t for t in texte), texte)

    def test_unbekannte_kalenderart(self):
        welt = minimalwelt()
        welt["jahreskalender"][0]["art"] = "feiertag"
        texte = fehlertexte(vw.pruefe_kalender(welt, self.mengen))
        self.assertTrue(any("'art'" in t for t in texte), texte)

    def test_saubere_medien(self):
        self.assertEqual(fehlertexte(vw.pruefe_medien(minimalwelt(), self.mengen)), [])

    def test_medium_mit_unbekanntem_gebiet(self):
        welt = minimalwelt()
        welt["medien"][0]["gebiet"] = "anderswo"
        texte = fehlertexte(vw.pruefe_medien(welt, self.mengen))
        self.assertTrue(any("anderswo" in t for t in texte), texte)

    def test_saubere_betriebe(self):
        self.assertEqual(fehlertexte(vw.pruefe_betriebe(minimalwelt(), self.mengen)), [])

    def test_betrieb_ohne_person_braucht_inhaber_rolle(self):
        welt = minimalwelt()
        del welt["betriebe"][1]["inhaber_rolle"]
        texte = fehlertexte(vw.pruefe_betriebe(welt, self.mengen))
        self.assertTrue(any("inhaber_rolle" in t for t in texte), texte)

    def test_betrieb_mit_unbekanntem_ort(self):
        welt = minimalwelt()
        welt["betriebe"][0]["ort"] = "nirgendwo"
        texte = fehlertexte(vw.pruefe_betriebe(welt, self.mengen))
        self.assertTrue(any("nirgendwo" in t for t in texte), texte)

    def test_sauberer_rivale(self):
        self.assertEqual(fehlertexte(vw.pruefe_rivale(minimalwelt(), self.mengen)), [])

    def test_rivale_mit_sonderrechten(self):
        welt = minimalwelt()
        welt["rivale"]["spielt_nach_denselben_regeln"] = False
        texte = fehlertexte(vw.pruefe_rivale(welt, self.mengen))
        self.assertTrue(any("Sonderrechte" in t for t in texte), texte)

    def test_rivale_ohne_schwaechen(self):
        welt = minimalwelt()
        welt["rivale"]["schwaechen"] = []
        texte = fehlertexte(vw.pruefe_rivale(welt, self.mengen))
        self.assertTrue(any("Karikatur" in t for t in texte), texte)


class TestKopfUndIds(unittest.TestCase):
    def test_sauberer_kopf(self):
        self.assertEqual(fehlertexte(vw.pruefe_kopf(minimalwelt())), [])

    def test_fehlendes_kopffeld(self):
        welt = minimalwelt()
        del welt["kapitel"]
        texte = fehlertexte(vw.pruefe_kopf(welt))
        self.assertTrue(any("kapitel" in t for t in texte), texte)

    def test_fehlende_pflichtliste(self):
        welt = minimalwelt()
        welt["medien"] = []
        texte = fehlertexte(vw.pruefe_kopf(welt))
        self.assertTrue(any("medien" in t for t in texte), texte)

    def test_saubere_ids(self):
        self.assertEqual(fehlertexte(vw.pruefe_ids(minimalwelt())), [])

    def test_id_mit_grossbuchstaben(self):
        welt = minimalwelt()
        welt["strassen"][0]["id"] = "TestStrasse"
        texte = fehlertexte(vw.pruefe_ids(welt))
        self.assertTrue(any("id_konventionen" in t for t in texte), texte)

    def test_doppelte_id(self):
        welt = minimalwelt()
        welt["gebiete"].append(copy.deepcopy(welt["gebiete"][0]))
        texte = fehlertexte(vw.pruefe_ids(welt))
        self.assertTrue(any("zweimal" in t for t in texte), texte)


class TestDateiLesen(unittest.TestCase):
    def test_fehlende_datei(self):
        daten, befunde = vw.lies_json(os.path.join(tempfile.gettempdir(), "gibt_es_sicher_nicht.json"))
        self.assertIsNone(daten)
        self.assertTrue(any("fehlt" in b.text for b in befunde))

    def test_kaputtes_json(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "kaputt.json")
            with open(pfad, "w", encoding="utf-8") as f:
                f.write("{ das ist kein json")
            daten, befunde = vw.lies_json(pfad)
        self.assertIsNone(daten)
        self.assertTrue(any("JSON" in b.text for b in befunde))

    def test_kein_utf8(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "latin.json")
            with open(pfad, "wb") as f:
                f.write(b'{"name": "Gr\xfcn"}')
            daten, befunde = vw.lies_json(pfad)
        self.assertIsNone(daten)
        self.assertTrue(any("UTF-8" in b.text for b in befunde))

    def test_liste_als_oberste_ebene(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "liste.json")
            with open(pfad, "w", encoding="utf-8") as f:
                f.write("[1, 2, 3]")
            daten, befunde = vw.lies_json(pfad)
        self.assertIsNone(daten)
        self.assertTrue(any("Objekt" in b.text for b in befunde))

    def test_pruefe_welt_auf_leerem_ordner(self):
        with tempfile.TemporaryDirectory() as ordner:
            befunde, welt, _ = vw.pruefe_welt(ordner)
        self.assertEqual(welt, {})
        self.assertTrue(any(b.stufe == vw.FEHLER for b in befunde))


# ------------------------------------------------------------------- Abnahme (echte Daten)

class TestEchteDateien(unittest.TestCase):
    """Abnahmetests gegen die wirklichen Projektdateien."""

    @classmethod
    def setUpClass(cls):
        cls.befunde, cls.welt, cls.kanon = vw.pruefe_welt(PROJEKT)

    def test_keine_fehler(self):
        fehler = [b.zeile() for b in self.befunde if b.stufe == vw.FEHLER]
        self.assertEqual(fehler, [], "\n" + "\n".join(fehler))

    def test_welt_json_ist_lesbar(self):
        with open(os.path.join(PROJEKT, "daten", "welt.json"), encoding="utf-8") as f:
            self.assertIsInstance(json.load(f), dict)

    def test_alle_kanon_figuren_vorhanden(self):
        kanon_personen = {p["id"] for p in self.kanon.get("personen", [])}
        welt_figuren = {f["id"] for f in self.welt.get("figuren", [])}
        self.assertEqual(kanon_personen - welt_figuren, set())

    def test_jede_region_vollstaendig(self):
        segmente = {s["id"] for s in self.kanon.get("segmente", [])}
        self.assertTrue(segmente)
        for region in self.welt["regionen"]:
            self.assertEqual(set(region["nachfrage"]), segmente, region["id"])

    def test_vorschlagsdatei_ist_eingebunden(self):
        self.assertIn("w1_weltbibel.json", self.kanon.get("_vorschlagsdateien", []))

    def test_keine_umlaute_in_welt_json(self):
        """Der Kanon schreibt ASCII mit ae/oe/ue/ss; welt.json haelt sich daran."""
        with open(os.path.join(PROJEKT, "daten", "welt.json"), encoding="utf-8") as f:
            text = f.read()
        verboten = [z for z in "äöüßÄÖÜ" if z in text]
        self.assertEqual(verboten, [])

    def test_main_gibt_null_zurueck(self):
        self.assertEqual(vw.main(["--basis", PROJEKT, "--kurz"]), 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
