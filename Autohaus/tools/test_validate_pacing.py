#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_pacing.py.

Zwei Arten von Tests:
  1. Die echten Daten muessen durchlaufen (keine FEHLER) - das ist die Abnahme des Kapitels K6.
  2. Jede Pruefung bekommt einen absichtlich kaputten Datensatz und MUSS anschlagen.
     Ein Pruefer, der nie Alarm gibt, prueft nichts.

Aufruf (alle drei Wege laufen; der Ordner tools/ ist kein Paket, deshalb kein 'tools.' davor):
    cd Autohaus && python3 tools/test_validate_pacing.py
    cd Autohaus/tools && python3 -m unittest test_validate_pacing -v
    cd Autohaus/tools && python3 -m unittest discover -s . -t . -p "test_validate_pacing.py"

Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import copy
import io
import os
import sys
import unittest
from contextlib import redirect_stdout

HIER = os.path.dirname(os.path.abspath(__file__))
BASIS = os.path.dirname(HIER)
sys.path.insert(0, HIER)

import validate_pacing as V  # noqa: E402
from kanon_lib import lade_kanon  # noqa: E402

_CACHE: dict = {}


def lade():
    """pacing.json, Kanon und Nachbardateien einmal laden; jeder Test bekommt eine Kopie."""
    if not _CACHE:
        p, kanon, andere, befunde = V.lade_alles(BASIS)
        _CACHE.update(p=p, kanon=kanon, andere=andere, befunde=befunde)
    return copy.deepcopy(_CACHE["p"]), _CACHE["kanon"], copy.deepcopy(_CACHE["andere"])


def fehler(befunde, teil: str = "") -> list:
    return [b for b in befunde if b.stufe == V.FEHLER and teil in b.text + b.pfad]


def warnungen(befunde, teil: str = "") -> list:
    return [b for b in befunde if b.stufe == V.WARNUNG and teil in b.text + b.pfad]


def fs_nach_id(p: dict) -> dict:
    return {f["id"]: f for f in p["freischaltungen"]}


class EchteDaten(unittest.TestCase):
    def test_echte_daten_ohne_fehler(self):
        befunde, p = V.pruefe_pacing(BASIS)
        self.assertIsNotNone(p)
        self.assertEqual([], fehler(befunde), "\n".join(b.zeile() for b in fehler(befunde)))

    def test_hauptprogramm_gibt_null_zurueck(self):
        with redirect_stdout(io.StringIO()):
            self.assertEqual(0, V.main(["--basis", BASIS, "--kurz"]))

    def test_kanon_mit_k6_vorschlaegen_ladbar(self):
        k = lade_kanon(BASIS)
        self.assertIn("k6_spielschleifen.json", k["_vorschlagsdateien"])
        ids = {e["id"] for e in k["ereignisse"]}
        for neu in ("zeitraffer_gestartet", "zeitraffer_angehalten", "leerlauf_erkannt",
                    "spielabschnitt_erreicht", "liquiditaetsvorschau_geoeffnet"):
            self.assertIn(neu, ids)

    def test_jeder_viertelstundenabschnitt_hat_neue_entscheidung(self):
        p, _, _ = lade()
        fs = p["freischaltungen"]
        for von in range(0, 120, 15):
            neu = [f for f in fs if f["art"] == "entscheidung" and von <= f["minute"] < von + 15]
            self.assertGreaterEqual(len(neu), 1, f"Minute {von} bis {von + 15}")

    def test_kipppunkt_hat_neues(self):
        p, _, _ = lade()
        neu = [f["id"] for f in p["freischaltungen"] if f["art"] == "entscheidung" and 12 <= f["minute"] <= 18]
        self.assertGreaterEqual(len(neu), 2, neu)

    def test_inzahlungnahme_vor_minute_zwoelf(self):
        p, _, _ = lade()
        self.assertLess(fs_nach_id(p)["inzahlungnahme"]["minute"], 12)

    def test_erster_ausbau_vor_minute_dreissig(self):
        p, _, _ = lade()
        self.assertLess(fs_nach_id(p)["erster_ausbau"]["minute"], 30)

    def test_aushilfe_vor_minute_fuenfzig(self):
        p, _, _ = lade()
        self.assertLess(fs_nach_id(p)["aushilfe_jonas"]["minute"], 50)


class Zeitrechnung(unittest.TestCase):
    ZM = {"minuten_erster_tag": 15, "minuten_normaltag": 10, "minuten_ruhetag": 4, "ruhetag_jeder_wievielte_tag": 7}

    def test_tagesbeginn(self):
        self.assertEqual(0, V.tag_start(1, self.ZM))
        self.assertEqual(15, V.tag_start(2, self.ZM))
        self.assertEqual(65, V.tag_start(7, self.ZM))
        self.assertEqual(69, V.tag_start(8, self.ZM))

    def test_tag_aus_minute(self):
        self.assertEqual(1, V.tag_aus_minute(14.9, self.ZM))
        self.assertEqual(2, V.tag_aus_minute(15, self.ZM))
        self.assertEqual(7, V.tag_aus_minute(68.9, self.ZM))
        self.assertEqual(8, V.tag_aus_minute(69, self.ZM))

    def test_woche_dauert_64_minuten(self):
        self.assertEqual(64, V.tag_start(15, self.ZM) - V.tag_start(8, self.ZM))

    def test_phase_aus_minute(self):
        zm = dict(self.ZM, phasenanteile_prozent={"morgen": 20, "tag": 65, "abend": 15})
        phasen = [{"id": "morgen", "tag1_von_minute": 0, "tag1_bis_minute": 1.5},
                  {"id": "tag", "tag1_von_minute": 1.5, "tag1_bis_minute": 13},
                  {"id": "abend", "tag1_von_minute": 13, "tag1_bis_minute": 15}]
        self.assertEqual("morgen", V.phase_aus_minute(0.5, zm, phasen))
        self.assertEqual("abend", V.phase_aus_minute(14, zm, phasen))
        self.assertEqual("morgen", V.phase_aus_minute(16, zm, phasen))
        self.assertEqual("tag", V.phase_aus_minute(20, zm, phasen))
        self.assertEqual("abend", V.phase_aus_minute(24, zm, phasen))

    def test_ereignisse_in_folgt_statistiken(self):
        stat = {"fahrzeuge_verkauft": ["fahrzeug_verkauft"]}
        b = {"form": "und", "bedingungen": [{"form": "ereignis", "ereignis": "a"},
                                             {"form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 3}]}
        self.assertEqual([["a"], ["fahrzeug_verkauft"]], V.ereignisse_in(b, stat))


class Freischaltungen(unittest.TestCase):
    def pruefe(self, p, kanon, andere):
        return V.pruefe_freischaltungen(p, kanon, andere)

    def test_voraussetzung_spaeter_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["einkaufsgespraech"]["minute"] = 5.2
        self.assertTrue(fehler(self.pruefe(p, k, a), "vor ihrer Voraussetzung"))

    def test_ereignis_noch_nicht_geliefert_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["inzahlungnahme"]["minute"] = 8.5   # vor dem ersten Kunden (Minute 9)
        self.assertTrue(fehler(self.pruefe(p, k, a), "noch von keiner Freischaltung"))

    def test_eigene_lieferung_zaehlt_nicht_fuer_eigene_bedingung(self):
        p, k, a = lade()
        f = fs_nach_id(p)["kundengespraech"]
        f["bedingung"] = {"form": "ereignis", "ereignis": "kunde_erschienen"}
        self.assertTrue(fehler(self.pruefe(p, k, a), "kunde_erschienen"))

    def test_ungueltige_bedingung_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["kauf"]["bedingung"] = {"form": "ereignis", "ereignis": "gibt_es_nicht_im_kanon"}
        self.assertTrue(fehler(self.pruefe(p, k, a), "steht nicht im Kanon"))

    def test_echtzeitfenster_ist_verboten(self):
        p, k, a = lade()
        fs_nach_id(p)["kauf"]["bedingung"] = {"form": "zeitfenster", "sekunden": 30,
                                              "bedingung": {"form": "ereignis", "ereignis": "verhandlung_begonnen"}}
        self.assertTrue(fehler(self.pruefe(p, k, a)))

    def test_unbekanntes_geliefertes_ereignis_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["kauf"]["liefert_ereignisse"].append("erfundenes_ereignis")
        self.assertTrue(fehler(self.pruefe(p, k, a), "erfundenes_ereignis"))

    def test_quest_zu_frueh_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["erste_nebenquest"]["verweise"].append({"datei": "quests", "id": "nq_paula_flotte"})
        b = self.pruefe(p, k, a)
        self.assertTrue(fehler(b, "verlangt Rang"))
        self.assertTrue(fehler(b, "nq_paula_flotte"))

    def test_erfolg_vor_seiner_bedingung_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["einkaufsboerse"]["verweise"].append({"datei": "erfolge", "id": "erster_verkauf"})
        self.assertTrue(fehler(self.pruefe(p, k, a), "erster_verkauf"))

    def test_erfolg_spaeter_als_k3_warnt(self):
        p, k, a = lade()
        fs_nach_id(p)["bestandsaufnahme"]["verweise"].append({"datei": "erfolge", "id": "hof_angetreten"})
        self.assertTrue(warnungen(self.pruefe(p, k, a), "hof_angetreten"))

    def test_unbekannter_verweis_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["kauf"]["verweise"].append({"datei": "quests", "id": "nq_gibt_es_nicht"})
        self.assertTrue(fehler(self.pruefe(p, k, a), "nicht gefunden"))

    def test_rangsprung_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["rang_kleinhaendler"]["erreicht_rang"] = "fachhaendler"
        self.assertTrue(fehler(self.pruefe(p, k, a), "Rangsprung"))

    def test_falscher_rang_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["akt_zwei"]["haendlerrang"] = "kleinhaendler"
        self.assertTrue(fehler(self.pruefe(p, k, a), "gilt"))

    def test_fehlender_akt_schlaegt_an(self):
        p, k, a = lade()
        f = fs_nach_id(p)["akt_drei"]
        f["verweise"] = [v for v in f["verweise"] if v["id"] != "akt_3"]
        self.assertTrue(fehler(self.pruefe(p, k, a), "Akt 'akt_3' fehlt"))

    def test_akte_in_falscher_reihenfolge_schlaegt_an(self):
        p, k, a = lade()
        f2, f3 = fs_nach_id(p)["akt_zwei"], fs_nach_id(p)["akt_drei"]
        for f in (f2, f3):
            f["verweise"] = [v for v in f["verweise"] if v["datei"] != "quests"]
        f2["verweise"].append({"datei": "quests", "id": "akt_3"})
        f3["verweise"].append({"datei": "quests", "id": "akt_2"})
        self.assertTrue(fehler(self.pruefe(p, k, a), "vor dem vorigen Akt"))

    def test_spieltag_passt_nicht_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["kauf"]["spieltag"] = 3
        self.assertTrue(fehler(self.pruefe(p, k, a), "spieltag"))

    def test_phase_passt_nicht_schlaegt_an(self):
        p, k, a = lade()
        fs_nach_id(p)["kauf"]["phase"] = "abend"
        self.assertTrue(fehler(self.pruefe(p, k, a), "passt nicht zu Minute"))

    def test_doppelte_id_schlaegt_an(self):
        p, k, a = lade()
        p["freischaltungen"][3]["id"] = p["freischaltungen"][2]["id"]
        self.assertTrue(fehler(self.pruefe(p, k, a), "doppelte ID"))

    def test_entscheidung_ohne_text_schlaegt_an(self):
        p, k, a = lade()
        del fs_nach_id(p)["kauf"]["entscheidung_en"]
        self.assertTrue(fehler(self.pruefe(p, k, a), "entscheidung_en"))


class ErsteZweiStunden(unittest.TestCase):
    def test_abschnitt_ohne_neue_entscheidung_schlaegt_an(self):
        p, k, _ = lade()
        for f in p["freischaltungen"]:
            if 45 <= f["minute"] < 60:
                f["art"] = "anzeige"
        self.assertTrue(fehler(V.pruefe_abschnitte(p, k), "Minute 45 bis 60"))

    def test_abschnitt_leer_in_einem_haertegrad_schlaegt_an(self):
        p, k, _ = lade()
        for f in p["freischaltungen"]:
            if 90 <= f["minute"] < 105:
                f["nicht_in_haertegraden"] = ["jahr_eins"]
        b = V.pruefe_abschnitte(p, k)
        self.assertTrue(fehler(b, "jahr_eins"))
        self.assertFalse(fehler(b, "'standard'"))

    def test_kipppunkt_ohne_neues_schlaegt_an(self):
        p, k, _ = lade()
        for f in p["freischaltungen"]:
            if 12 <= f["minute"] <= 18:
                f["art"] = "anzeige"
        self.assertTrue(fehler(V.pruefe_abschnitte(p, k), "Kipppunkt"))

    def test_luecke_in_abschnitten_schlaegt_an(self):
        p, k, _ = lade()
        del p["abschnitte_erste_zwei_stunden"]["abschnitte"][3]
        self.assertTrue(fehler(V.pruefe_abschnitte(p, k), "lueckenlos"))


class PhasenUndRhythmen(unittest.TestCase):
    def test_phase_ohne_entscheidung_schlaegt_an(self):
        p, k, _ = lade()
        p["tagesphasen"][2]["entscheidungen"] = []
        self.assertTrue(fehler(V.pruefe_tagesphasen(p, k), "keine Phase ohne Entscheidung"))

    def test_phase_erst_spaeter_entscheidbar_schlaegt_an(self):
        p, k, _ = lade()
        abend = p["tagesphasen"][2]
        abend["entscheidungen"] = [e for e in abend["entscheidungen"]
                                   if e["ab_freischaltung"] not in ("abendentscheidung", "guter_ausstieg")]
        self.assertTrue(fehler(V.pruefe_tagesphasen(p, k), "Phase ohne Entscheidung"))

    def test_entscheidung_mit_falschem_ereignis_schlaegt_an(self):
        p, k, _ = lade()
        p["tagesphasen"][0]["entscheidungen"][0]["ereignis"] = "kredit_gewaehrt"
        self.assertTrue(fehler(V.pruefe_tagesphasen(p, k), "niemand liefert"))

    def test_rhythmus_ohne_entscheidung_schlaegt_an(self):
        p, k, _ = lade()
        p["rhythmen"][1]["entscheidungen"] = []
        self.assertTrue(fehler(V.pruefe_rhythmen(p, k), "keine Phase ohne Entscheidung"))

    def test_rhythmus_gegen_kalender_schlaegt_an(self):
        p, k, _ = lade()
        p["rhythmen"][1]["spieltage"] = 30
        self.assertTrue(fehler(V.pruefe_rhythmen(p, k), "Kanon-Kalender"))

    def test_zeitmodell_nachgerechnet(self):
        p, k, _ = lade()
        p["zeitmodell"]["abgeleitet_minuten"]["spielwoche"] = 70
        self.assertTrue(fehler(V.pruefe_zeitmodell(p, k), "spielwoche"))


class ZieleUndKurven(unittest.TestCase):
    def test_vier_plaetze_schlagen_an(self):
        p, k, a = lade()
        p["zielstapel"]["plaetze"].append(copy.deepcopy(p["zielstapel"]["plaetze"][0]))
        self.assertTrue(fehler(V.pruefe_zielstapel(p, k, a), "kurz, mittel, lang"))

    def test_unaufloesbare_quelle_schlaegt_an(self):
        p, k, a = lade()
        p["zielstapel"]["plaetze"][0]["quellen"].append("erfolge.gibt_es_nicht")
        self.assertTrue(fehler(V.pruefe_zielstapel(p, k, a), "aufloesen"))

    def test_ziel_vor_freischaltung_schlaegt_an(self):
        p, k, a = lade()
        p["zielstapel"]["beispiele"][0]["mittel"] = {"datei": "quests", "id": "akt_2"}
        self.assertTrue(fehler(V.pruefe_zielstapel(p, k, a), "akt_2"))

    def test_leerer_platz_schlaegt_an(self):
        p, k, a = lade()
        del p["zielstapel"]["beispiele"][1]["lang"]
        self.assertTrue(fehler(V.pruefe_zielstapel(p, k, a), "leer"))

    def test_steigende_haltekurve_schlaegt_an(self):
        p, _, a = lade()
        p["haltekurven"][3]["zielwert_prozent"] = 95
        self.assertTrue(fehler(V.pruefe_haltekurven(p, a), "steigt"))

    def test_haltekurve_ohne_gegenmassnahme_schlaegt_an(self):
        p, _, a = lade()
        p["haltekurven"][2]["gegenmassnahme_de"] = ""
        self.assertTrue(fehler(V.pruefe_haltekurven(p, a), "Gegenmassnahme"))

    def test_haltekurve_weit_neben_k3_warnt(self):
        p, _, a = lade()
        p["haltekurven"][-1]["zielwert_prozent"] = 1   # institution erwartet 3, Abstand 2: keine Warnung
        self.assertFalse(warnungen(V.pruefe_haltekurven(p, a)))
        p["haltekurven"][0]["zielwert_prozent"] = 99
        self.assertTrue(warnungen(V.pruefe_haltekurven(p, a), "weicht"))


class TaktUndRegeln(unittest.TestCase):
    def test_kundenstrom_ueber_k1_deckel_schlaegt_an(self):
        p, k, a = lade()
        p["taktgeber"]["kundenstrom"]["besucher_je_spieltag"]["hinterhof"] = [2, 9]
        self.assertTrue(fehler(V.pruefe_taktgeber(p, k, a), "Deckel"))

    def test_zahltag_falsch_schlaegt_an(self):
        p, k, a = lade()
        p["taktgeber"]["liquiditaet"]["zahltag_alle_spieltage"] = 7
        self.assertTrue(fehler(V.pruefe_taktgeber(p, k, a), "Marktmonat"))

    def test_unbekannte_schnittstelle_schlaegt_an(self):
        p, k, a = lade()
        p["taktgeber"]["kundenstrom"]["schnittstelle"] = "laufkundschaft"
        self.assertTrue(fehler(V.pruefe_taktgeber(p, k, a), "Schnittstelle"))

    def test_fehlende_rufachse_schlaegt_an(self):
        p, k, _ = lade()
        p["reputation"].pop()
        self.assertTrue(fehler(V.pruefe_reputation(p, k), "Kanon-Achse"))

    def test_zeitraffer_ueber_30_sekunden_schlaegt_an(self):
        p, k, _ = lade()
        p["zeitraffer"]["max_sekunden_ohne_entscheidung"] = 60
        self.assertTrue(fehler(V.pruefe_zeitraffer(p, k)))

    def test_leerlauf_ohne_angebot_schlaegt_an(self):
        p, _, _ = lade()
        p["leerlaufregeln"][0]["angebotene_entscheidungen"] = []
        self.assertTrue(fehler(V.pruefe_leerlauf(p), "Leerlauf bliebe Leerlauf"))

    def test_leerlauf_mit_anzeige_statt_entscheidung_schlaegt_an(self):
        p, _, _ = lade()
        p["leerlaufregeln"][0]["angebotene_entscheidungen"] = ["morgenbrief"]
        self.assertTrue(fehler(V.pruefe_leerlauf(p), "morgenbrief"))

    def test_spielabschnitte_muessen_alle_raenge_abdecken(self):
        p, k, a = lade()
        p["spielabschnitte"][2]["raenge"].pop()
        self.assertTrue(fehler(V.pruefe_spielabschnitte(p, k, a), "Kanon-Raenge"))

    def test_kredit_im_jahr_eins_schlaegt_an(self):
        p, k, _ = lade()
        fs_nach_id(p)["kreditlinie"]["nicht_in_haertegraden"] = []
        self.assertTrue(fehler(V.pruefe_schwierigkeit(p, k), "jahr_eins"))

    def test_zwei_standards_schlagen_an(self):
        p, k, _ = lade()
        p["schwierigkeitsgrade"][0]["standard"] = True
        self.assertTrue(fehler(V.pruefe_schwierigkeit(p, k), "Standard"))

    def test_ruhig_warnt_spaeter_als_standard_schlaegt_an(self):
        p, k, _ = lade()
        p["schwierigkeitsgrade"][0]["regeln"]["liquiditaetswarnung_vorlauf_spieltage"] = 2
        self.assertTrue(fehler(V.pruefe_schwierigkeit(p, k), "warnt spaeter"))

    def test_haertegrad_sperrt_erfolge_schlaegt_an(self):
        p, k, _ = lade()
        p["schwierigkeitsgrade"][3]["regeln"]["erfolge_moeglich"] = False
        self.assertTrue(fehler(V.pruefe_schwierigkeit(p, k), "sperrt Erfolge"))


if __name__ == "__main__":
    unittest.main(verbosity=1)
