# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_sog.py (Kapitel K8).

Grundsatz wie bei den anderen Pruefern: jeder Test, der eine Pruefung behauptet, baut den Fehler
absichtlich ein und prueft, ob er gefunden wird. Dazu kommen Tests gegen die echten Dateien, damit
auffaellt, wenn jemand daten/sog.json von Hand kaputt macht.

Aufruf:
    cd /home/user/MMO/Autohaus
    python3 -m unittest discover -s tools -t tools -p "test_validate_sog.py"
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

import validate_sog as vs  # noqa: E402
from kanon_lib import lade_kanon  # noqa: E402

PROJEKT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lade(relativ: str) -> dict:
    with open(os.path.join(PROJEKT, relativ), "r", encoding="utf-8") as f:
        return json.load(f)


DATEN = lade(vs.DATEI)
KANON = lade_kanon(PROJEKT)
ERFOLGE = lade(vs.ERFOLGE_DATEI)
WELT = lade(vs.WELT_DATEI)
PRIVAT = lade(vs.PRIVATLEBEN_DATEI)


def fehler(befunde, teil: str = "") -> list:
    return [b for b in befunde if b.stufe == vs.FEHLER and teil in str(b)]


def kopie() -> dict:
    return copy.deepcopy(DATEN)


def finde(daten: dict, liste: str, eid: str) -> dict:
    return next(x for x in daten[liste] if x["id"] == eid)


class EchteDateien(unittest.TestCase):
    def test_gesamtpruefung_ohne_fehler(self):
        befunde, kz = vs.pruefe_sog(PROJEKT)
        self.assertEqual(fehler(befunde), [], "\n".join(map(str, fehler(befunde))))
        self.assertGreaterEqual(kz["mechanismen"], 20)
        self.assertGreaterEqual(kz["herausforderungen"], 8)
        self.assertGreaterEqual(kz["szenarien"], 6)

    def test_main_exit_null(self):
        with redirect_stdout(io.StringIO()) as aus:
            code = vs.main(["--basis", PROJEKT])
        self.assertEqual(code, 0, aus.getvalue())
        self.assertIn("Ergebnis: 0 Fehler", aus.getvalue())

    def test_pflichteintraege_nicht_gebaut_vorhanden(self):
        ids = {n["id"] for n in DATEN["nicht_gebaut"]}
        for pid in vs.PFLICHT_NICHT_GEBAUT:
            self.assertIn(pid, ids)

    def test_jeder_mechanismus_hat_ethik_und_kippgrenze(self):
        for m in DATEN["mechanismen"]:
            self.assertIn(m["ethik"]["bewertung"], vs.ETHIK_BEWERTUNGEN, m["id"])
            self.assertGreaterEqual(len(m["ethik"]["kippgrenze"]), vs.KIPPGRENZE_MIN_ZEICHEN, m["id"])

    def test_kanonvorschlag_laedt(self):
        self.assertIn("k8_sog.json", KANON["_vorschlagsdateien"])


class IDs(unittest.TestCase):
    def test_doppelte_id_in_datei(self):
        d = kopie()
        d["szenarien"][1]["id"] = d["szenarien"][0]["id"]
        self.assertTrue(fehler(vs.pruefe_ids(d, KANON, ERFOLGE), "doppelt"))

    def test_id_aus_erfolge_json(self):
        d = kopie()
        d["herausforderungen"][0]["id"] = ERFOLGE["erfolge"][0]["id"]
        self.assertTrue(fehler(vs.pruefe_ids(d, KANON, ERFOLGE), "erfolge.json"))

    def test_id_aus_kanon(self):
        d = kopie()
        d["mechanismen"][0]["id"] = "fahrzeug_verkauft"
        self.assertTrue(fehler(vs.pruefe_ids(d, KANON, ERFOLGE), "Kanon"))

    def test_id_mit_umlaut(self):
        d = kopie()
        d["motive"][0]["id"] = "motiv_kompetenzgefühl"
        self.assertTrue(fehler(vs.pruefe_ids(d, KANON, ERFOLGE), "Konvention"))


class Verweise(unittest.TestCase):
    def pruefe(self, d):
        return vs.pruefe_verweise(d, KANON, WELT, PRIVAT)

    def test_unbekanntes_motiv(self):
        d = kopie()
        d["mechanismen"][0]["motive"] = ["motiv_gibtsnicht"]
        self.assertTrue(fehler(self.pruefe(d), "Motiv"))

    def test_unbekannter_ort_im_szenario(self):
        d = kopie()
        d["szenarien"][0]["ort"] = "mondbasis"
        self.assertTrue(fehler(self.pruefe(d), "Ort"))

    def test_unbekannter_haertegrad(self):
        d = kopie()
        d["szenarien"][0]["haertegrad"] = "albtraum"
        self.assertTrue(fehler(self.pruefe(d), "Haertegrad"))

    def test_unbekannte_region(self):
        d = kopie()
        d["wiederspielwert"]["startregionen"][1]["startregion"] = "atlantis"
        self.assertTrue(fehler(self.pruefe(d), "welt.json"))

    def test_unbekannte_herkunft(self):
        d = kopie()
        d["wiederspielwert"]["startherkuenfte"].append("aus_dem_weltall")
        self.assertTrue(fehler(self.pruefe(d), "privatleben"))

    def test_spaetspiel_verweist_ins_leere(self):
        d = kopie()
        d["spaetspiel"][0]["inhalte"].append("sz_gibtsnicht")
        self.assertTrue(fehler(self.pruefe(d), "sz_gibtsnicht"))

    def test_unbekannte_statistik(self):
        d = kopie()
        d["mechanismen"][0]["nutzt_statistiken"] = ["gluecksquote"]
        self.assertTrue(fehler(self.pruefe(d), "gluecksquote"))

    def test_nicht_gebaut_ohne_bekannte_frage(self):
        d = kopie()
        d["nicht_gebaut"][0]["erkannt_durch"] = ["pr_gibtsnicht"]
        self.assertTrue(fehler(self.pruefe(d), "pr_gibtsnicht"))


class Bedingungen(unittest.TestCase):
    def test_ungueltige_form(self):
        d = kopie()
        d["herausforderungen"][0]["bedingung"] = {"form": "wunsch", "ereignis": "fahrzeug_verkauft"}
        self.assertTrue(fehler(vs.pruefe_bedingungen(d, KANON), "unbekannte Form"))

    def test_unbekanntes_ereignis(self):
        d = kopie()
        d["chronik_eintragstypen"][0]["bedingung"] = {"form": "ereignis", "ereignis": "lotto_gewonnen"}
        self.assertTrue(fehler(vs.pruefe_bedingungen(d, KANON), "lotto_gewonnen"))

    def test_tageslogin_als_bedingung_verboten(self):
        d = kopie()
        d["herausforderungen"][0]["bedingung"] = {"form": "ereignis", "ereignis": "spiel_geladen", "anzahl": 7}
        self.assertTrue(fehler(vs.pruefe_bedingungen(d, KANON), "verbotene_bedingungen"))

    def test_spielzeit_statistik_verboten(self):
        d = kopie()
        d["szenarien"][0]["bedingung"] = {"form": "und", "bedingungen": [
            {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}, {"form": "statistik", "statistik": "spieltage", "min": 30}]}
        self.assertTrue(fehler(vs.pruefe_bedingungen(d, KANON), "spieltage"))

    def test_nur_zeit_ist_kein_ziel(self):
        d = kopie()
        d["herausforderungen"][0]["bedingung"] = {"form": "ereignis", "ereignis": "monat_abgeschlossen", "anzahl": 3}
        self.assertTrue(fehler(vs.pruefe_bedingungen(d, KANON), "Leistung"))

    def test_nur_unterlassen_ist_kein_ziel(self):
        d = kopie()
        d["herausforderungen"][0]["bedingung"] = {"form": "nicht", "bedingung": {"form": "ereignis", "ereignis": "mangel_verschwiegen"}}
        self.assertTrue(fehler(vs.pruefe_bedingungen(d, KANON), "Leistung"))

    def test_echtzeitfenster_unmoeglich(self):
        d = kopie()
        d["herausforderungen"][0]["bedingung"] = {"form": "zeitfenster", "stunden": 24,
                                                   "bedingung": {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}}
        self.assertTrue(fehler(vs.pruefe_bedingungen(d, KANON)))


class Erreichbarkeit(unittest.TestCase):
    def test_zu_viele_in_zu_kurzer_zeit(self):
        d = kopie()
        h = finde(d, "herausforderungen", "hf_offene_karten")
        h["bedingung"] = {"form": "zeitfenster", "tage": 3, "bedingung": {"form": "ereignis", "ereignis": "fahrzeug_verkauft", "anzahl": 50}}
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "unerreichbar"))

    def test_szenario_dauer_begrenzt(self):
        d = kopie()
        s = finde(d, "szenarien", "sz_flotte")
        s["dauer_spieltage"] = 2
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "unerreichbar"))

    def test_ziel_verlangt_gesperrtes_ereignis(self):
        d = kopie()
        s = finde(d, "szenarien", "sz_bargeld")
        s["bedingung"] = {"form": "und", "bedingungen": [
            {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}, {"form": "ereignis", "ereignis": "finanzierung_vermittelt"}]}
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "gesperrt"))

    def test_haertegrad_sperrt_kredit(self):
        d = kopie()
        s = finde(d, "szenarien", "sz_neun_sorgenkinder")
        s["bedingung"] = {"form": "und", "bedingungen": [
            {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}, {"form": "ereignis", "ereignis": "kredit_gewaehrt"}]}
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "kredit_gewaehrt"))

    def test_ziel_widerspricht_regelbruch(self):
        d = kopie()
        h = finde(d, "herausforderungen", "hf_offene_karten")
        h["bedingung"] = {"form": "ereignis", "ereignis": "mangel_verschwiegen"}
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "verboten"))

    def test_prozent_ueber_hundert(self):
        d = kopie()
        h = finde(d, "herausforderungen", "hf_ohne_spickzettel")
        h["bedingung"] = {"form": "statistik", "statistik": "diagnosetreffer_quote", "min": 120}
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "100"))

    def test_menge_ohne_belegte_rate(self):
        d = kopie()
        h = finde(d, "herausforderungen", "hf_spurenleser")
        h["bedingung"] = {"form": "ereignis", "ereignis": "presseberichte_dummy_fehlt", "anzahl": 3}
        h["bedingung"]["ereignis"] = "pressebericht_erschienen"
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "nicht belegbar"))

    def test_serie_zu_lang_fuer_szenario(self):
        d = kopie()
        s = finde(d, "szenarien", "sz_bargeld")
        s["bedingung"]["bedingungen"][1]["min"] = 200
        self.assertTrue(fehler(vs.pruefe_erreichbarkeit(d, KANON), "unerreichbar"))


class Ethik(unittest.TestCase):
    def test_ohne_kippgrenze(self):
        d = kopie()
        d["mechanismen"][0]["ethik"]["kippgrenze"] = "kippt nie"
        self.assertTrue(fehler(vs.pruefe_ethik(d), "Kippgrenze"))

    def test_ohne_ethikbewertung(self):
        d = kopie()
        del d["mechanismen"][1]["ethik"]
        self.assertTrue(fehler(vs.pruefe_ethik(d), "Ethikbewertung"))

    def test_falsche_bewertung(self):
        d = kopie()
        d["mechanismen"][1]["ethik"]["bewertung"] = "egal"
        self.assertTrue(fehler(vs.pruefe_ethik(d), "nicht erlaubt"))

    def test_grenzfall_braucht_gegenmittel(self):
        d = kopie()
        m = finde(d, "mechanismen", "mech_fundliste")
        m["ethik"]["gegenmittel"] = ""
        self.assertTrue(fehler(vs.pruefe_ethik(d), "gegenmittel"))

    def test_pruefliste_unvollstaendig(self):
        d = kopie()
        del d["mechanismen"][2]["pruefung"]["pr_echtzeit"]
        self.assertTrue(fehler(vs.pruefe_ethik(d), "nicht beantwortet"))

    def test_verbotene_antwort_echtzeit(self):
        d = kopie()
        d["mechanismen"][2]["pruefung"]["pr_echtzeit"] = True
        self.assertTrue(fehler(vs.pruefe_ethik(d), "verbotene Mechanik"))

    def test_verbotene_antwort_nicht_abschaltbar(self):
        d = kopie()
        d["mechanismen"][3]["pruefung"]["pr_abschaltbar"] = False
        self.assertTrue(fehler(vs.pruefe_ethik(d), "verbotene Mechanik"))

    def test_ohne_motiv(self):
        d = kopie()
        d["mechanismen"][4]["motive"] = []
        self.assertTrue(fehler(vs.pruefe_ethik(d), "Motiv"))


class Verbote(unittest.TestCase):
    def test_pflichteintrag_fehlt(self):
        d = kopie()
        d["nicht_gebaut"] = [n for n in d["nicht_gebaut"] if n["id"] != "nie_streak_strafe"]
        self.assertTrue(fehler(vs.pruefe_verbote(d), "nie_streak_strafe"))

    def test_verbotenes_wort_im_spielertext(self):
        d = kopie()
        d["herausforderungen"][0]["beschreibung_de"] = "Täglicher Anmeldebonus für treue Händler."
        self.assertTrue(fehler(vs.pruefe_verbote(d), "anmeldebonus"))

    def test_beutekiste_als_belohnung(self):
        d = kopie()
        d["herausforderungen"][0]["belohnung"] = {"art": "beutekiste", "keine_spielstaerke": True}
        self.assertTrue(fehler(vs.pruefe_verbote(d), "Belohnung"))

    def test_belohnung_mit_spielstaerke(self):
        d = kopie()
        d["szenarien"][0]["belohnung"] = {"art": "chronikeintrag", "keine_spielstaerke": False}
        self.assertTrue(fehler(vs.pruefe_verbote(d), "keine_spielstaerke"))

    def test_haken_verfaellt(self):
        d = kopie()
        d["abendvorschau"]["haken"][0]["verfaellt_bei_pause"] = True
        self.assertTrue(fehler(vs.pruefe_verbote(d), "verfallen"))

    def test_haken_droht(self):
        d = kopie()
        d["abendvorschau"]["haken"][1]["beispiel_de"] = "Der Kunde wartet nur noch bis morgen, sonst ist er weg."
        self.assertTrue(fehler(vs.pruefe_verbote(d), "Drohwort"))

    def test_sammlung_mit_ertrag(self):
        d = kopie()
        d["sammlung_kapital"]["ertrag_eur_markttag"] = 15
        self.assertTrue(fehler(vs.pruefe_verbote(d), "passive Geldquelle"))

    def test_szenario_hinter_fortschritt(self):
        d = kopie()
        d["szenarien"][0]["freischaltung"] = "nach_kapitel_6"
        self.assertTrue(fehler(vs.pruefe_verbote(d), "sofort frei"))

    def test_bezahldienst_ohne_kennzeichnung(self):
        d = kopie()
        d["mod_ausblick"][0]["dienst"] = "cloud_server_abo"
        self.assertTrue(fehler(vs.pruefe_verbote(d), "kostenpflichtig"))

    def test_bezahldienst_mit_kennzeichnung_erlaubt(self):
        d = kopie()
        d["mod_ausblick"][0]["dienst"] = "cloud_server_abo"
        d["mod_ausblick"][0]["kostenpflichtig_gekennzeichnet"] = True
        self.assertFalse(fehler(vs.pruefe_verbote(d), "kostenpflichtig"))

    def test_mod_als_geplant(self):
        d = kopie()
        d["mod_ausblick"][1]["status"] = "geplant"
        self.assertTrue(fehler(vs.pruefe_verbote(d), "Ausblick"))

    def test_hall_of_fame_automatisch(self):
        d = kopie()
        d["hall_of_fame"]["automatisch_aufgenommen"] = True
        self.assertTrue(fehler(vs.pruefe_verbote(d), "hall_of_fame"))

    def test_herausforderung_mit_strafe(self):
        d = kopie()
        d["herausforderungen"][2]["abbruch_folgenlos"] = False
        self.assertTrue(fehler(vs.pruefe_verbote(d), "folgenlos"))


class SzenarienUndChronik(unittest.TestCase):
    def test_doppelter_seed(self):
        d = kopie()
        d["szenarien"][1]["seed"] = d["szenarien"][0]["seed"]
        self.assertTrue(fehler(vs.pruefe_szenarien(d, KANON), "seed"))

    def test_seed_kein_int(self):
        d = kopie()
        d["szenarien"][0]["seed"] = "4711"
        self.assertTrue(fehler(vs.pruefe_szenarien(d, KANON), "seed"))

    def test_ohne_neue_regel(self):
        d = kopie()
        d["szenarien"][0]["neue_regel_de"] = ""
        self.assertTrue(fehler(vs.pruefe_szenarien(d, KANON), "neue Regel"))

    def test_platzhalter_kein_parameter(self):
        d = kopie()
        d["chronik_eintragstypen"][1]["vorlage_de"] = "Verkauft an {lieblingsfarbe}."
        self.assertTrue(fehler(vs.pruefe_chronik(d, KANON), "lieblingsfarbe"))

    def test_lebenshistorie_als_steam_erfolg(self):
        d = kopie()
        c = finde(d, "chronik_eintragstypen", "chr_erste_reklamation")
        c["steam_erfolg"] = True
        self.assertTrue(fehler(vs.pruefe_chronik(d, KANON), "Steam"))

    def test_negativ_in_hofchronik(self):
        d = kopie()
        c = finde(d, "chronik_eintragstypen", "chr_erste_reklamation")
        c["buch"] = "chronik_hof"
        self.assertTrue(fehler(vs.pruefe_chronik(d, KANON), "Lebenshistorie"))


class DoppelungUndRechnung(unittest.TestCase):
    def test_bedingung_wie_k3_erfolg(self):
        d = kopie()
        d["herausforderungen"][0]["bedingung"] = copy.deepcopy(ERFOLGE["erfolge"][5]["bedingung"])
        self.assertTrue(fehler(vs.pruefe_doppelung(d, ERFOLGE), "wortgleich"))

    def test_rechnung_stimmt(self):
        befunde, r = vs.pruefe_sammlung(DATEN)
        self.assertEqual(fehler(befunde), [])
        self.assertEqual(r["sockel_kosten_je_spielmonat_eur"], 9 * 196)

    def test_rechnung_falsch(self):
        d = kopie()
        d["sammlung_kapital"]["rechnung"]["verkaeufe_deckungsbeitrag_v8"] = 2.6
        self.assertTrue(fehler(vs.pruefe_sammlung(d)[0], "nachgerechnet"))


class Datei(unittest.TestCase):
    def test_crlf_wird_erkannt(self):
        with tempfile.TemporaryDirectory() as tmp:
            pfad = os.path.join(tmp, "sog.json")
            with open(pfad, "wb") as f:
                f.write(b'{"kapitel": "K8"}\r\n')
            _, befunde = vs.lies_json_roh(pfad)
            self.assertTrue(fehler(befunde, "LF"))

    def test_kein_utf8(self):
        with tempfile.TemporaryDirectory() as tmp:
            pfad = os.path.join(tmp, "sog.json")
            with open(pfad, "wb") as f:
                f.write('{"kapitel": "K8 Grüße"}'.encode("latin-1"))
            daten, befunde = vs.lies_json_roh(pfad)
            self.assertIsNone(daten)
            self.assertTrue(fehler(befunde, "UTF-8"))

    def test_kopf_falsches_kapitel(self):
        d = kopie()
        d["kapitel"] = "K3"
        self.assertTrue(fehler(vs.pruefe_kopf(d), "K8"))

    def test_gesamt_mit_kaputter_kopie(self):
        """Ende-zu-Ende: eine Kopie des Projekts mit einem Fehler in sog.json fuehrt zu Exit 1."""
        with tempfile.TemporaryDirectory() as tmp:
            shutil.copytree(os.path.join(PROJEKT, "daten"), os.path.join(tmp, "daten"))
            d = kopie()
            d["mechanismen"][0]["pruefung"]["pr_echtgeld"] = True
            with open(os.path.join(tmp, vs.DATEI), "w", encoding="utf-8") as f:
                json.dump(d, f, ensure_ascii=False)
            with redirect_stdout(io.StringIO()):
                self.assertEqual(vs.main(["--basis", tmp, "--kurz"]), 1)


if __name__ == "__main__":
    unittest.main()
