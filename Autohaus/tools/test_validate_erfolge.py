#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_erfolge.py.

Zwei Arten von Tests:
  1. Einzelpruefungen: jeder Test baut absichtlich **einen** Fehler in eine Kopie der echten
     Daten ein und prueft, dass genau er gemeldet wird. So ist belegt, dass der Pruefer nicht
     nur schweigt. Die wichtigste Gruppe ist TestGrauzone: dort wird geprueft, dass ein
     Betrugserfolg mit hoeherer Quote oder frueherem Zeitpunkt als sein ehrlicher Gegenpart ein
     harter Fehler ist.
  2. Abnahmetests gegen die echten Dateien daten/erfolge.json, daten/kanon.json und
     daten/kanon_vorschlaege/k3_erfolge.json: keine Fehler, Mengen und Kennzahlen stimmen.

Aufruf:
    cd /home/user/MMO/Autohaus && python3 -m unittest tools.test_validate_erfolge -v
    oder: python3 tools/test_validate_erfolge.py

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import contextlib
import copy
import io
import json
import os
import shutil
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import validate_erfolge as ve  # noqa: E402

PROJEKT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

DATEN: dict = {}
KANON: dict = {}
KANON_BASIS: dict = {}
K3: dict = {}


def setUpModule() -> None:
    """Die echten Dateien einmal laden; alle Tests arbeiten auf Kopien davon."""
    global DATEN, KANON, KANON_BASIS, K3
    daten, befunde = ve.lies_json(os.path.join(PROJEKT, ve.ERFOLGE_DATEI))
    if daten is None:
        raise unittest.SkipTest(f"daten/erfolge.json nicht lesbar: {[b.text for b in befunde]}")
    DATEN = daten
    KANON, _ = ve.lade_kanon_tolerant(PROJEKT)
    basis, _ = ve.lies_json(os.path.join(PROJEKT, "daten", "kanon.json"))
    KANON_BASIS = basis if isinstance(basis, dict) else {}
    k3, _ = ve.lies_json(os.path.join(PROJEKT, ve.VORSCHLAGS_ORDNER, ve.VORSCHLAGSDATEI))
    K3 = k3 if isinstance(k3, dict) else {}


def fehler(befunde: list) -> list:
    return [b for b in befunde if b.stufe == ve.FEHLER]


def warnungen(befunde: list) -> list:
    return [b for b in befunde if b.stufe == ve.WARNUNG]


def texte(befunde: list) -> str:
    return " | ".join(f"{b.pfad}: {b.text}" for b in befunde)


def kopie() -> dict:
    return copy.deepcopy(DATEN)


def erfolg(daten: dict, eid: str) -> dict:
    for e in daten["erfolge"]:
        if e["id"] == eid:
            return e
    raise KeyError(eid)


def eigene_maxima() -> set[str]:
    return {s["id"] for s in K3.get("statistiken", []) if s.get("art") == "maximum"}


def eigene_serien() -> set[str]:
    return {s["id"] for s in K3.get("statistiken", []) if s.get("art") == "serie"}


# ===================================================================== Abnahme

class TestEchteDateien(unittest.TestCase):
    """Die echten Dateien muessen fehlerfrei durchlaufen."""

    def test_gesamtlauf_ohne_fehler(self):
        befunde, daten, kanon = ve.pruefe_erfolge_datei(PROJEKT)
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))
        self.assertTrue(daten)
        self.assertTrue(kanon)

    def test_main_gibt_null_zurueck(self):
        with contextlib.redirect_stdout(io.StringIO()) as ausgabe:
            ergebnis = ve.main(["--basis", PROJEKT, "--kurz"])
        self.assertEqual(0, ergebnis)
        self.assertIn("IN ORDNUNG", ausgabe.getvalue())

    def test_main_meldet_fehler_bei_kaputter_datei(self):
        """Ein kaputter Projektordner muss Exit-Code 1 geben - sonst prueft das Skript nichts."""
        with tempfile.TemporaryDirectory() as ordner:
            with contextlib.redirect_stdout(io.StringIO()):
                ergebnis = ve.main(["--basis", ordner, "--kurz"])
        self.assertEqual(1, ergebnis)

    def test_kennzahlen_nennen_die_wichtigsten_zahlen(self):
        zeilen = " | ".join(ve.kennzahlen(DATEN))
        for wort in ("Erfolge", "Median", "Leiterstufen", "Grauzonen-Erfolge", "Einlagestellen"):
            self.assertIn(wort, zeilen)

    def test_anzahl_erfolge_im_verlangten_rahmen(self):
        self.assertTrue(ve.MIN_ERFOLGE <= len(DATEN["erfolge"]) <= ve.MAX_ERFOLGE,
                        f"{len(DATEN['erfolge'])} Erfolge")

    def test_zwoelf_gruppen_alle_besetzt(self):
        ids = [g["id"] for g in DATEN["gruppen"]]
        self.assertEqual(list(ve.GRUPPEN_PFLICHT), sorted(ids, key=ve.GRUPPEN_PFLICHT.index))
        for gid in ve.GRUPPEN_PFLICHT:
            self.assertTrue(any(e["gruppe"] == gid for e in DATEN["erfolge"]), gid)

    def test_median_im_zielband(self):
        m = ve.median([e["erwartete_quote_prozent"] for e in DATEN["erfolge"]])
        self.assertTrue(ve.MEDIAN_UNTEN <= m <= ve.MEDIAN_OBEN, f"Median {m}")

    def test_hoechste_quote_ueber_achtzig_und_im_einstieg(self):
        hoechster = max(DATEN["erfolge"], key=lambda e: e["erwartete_quote_prozent"])
        self.assertGreaterEqual(hoechster["erwartete_quote_prozent"], ve.HOECHSTE_QUOTE_MINDESTENS)
        self.assertEqual("einstieg", hoechster["gruppe"])
        self.assertFalse(hoechster.get("grauzone"))

    def test_kein_erfolg_unter_zwei_prozent(self):
        """Zielwert aus der Recherche: kein Erfolg im Keller."""
        niedrig = [e["id"] for e in DATEN["erfolge"] if e["erwartete_quote_prozent"] < 2]
        self.assertEqual([], niedrig)

    def test_seltenster_erfolg_mindestens_drei_prozent(self):
        self.assertGreaterEqual(min(e["erwartete_quote_prozent"] for e in DATEN["erfolge"]), 3)

    def test_neun_sammelachsen_mit_sechsundsiebzig_feldern(self):
        self.assertEqual(9, len(DATEN["sammlungen"]))
        self.assertEqual(76, sum(len(s["einlagestellen"]) for s in DATEN["sammlungen"]))

    def test_sieben_meisterschaftsbereiche_mit_je_vier_stufen(self):
        self.assertEqual(7, len(DATEN["meisterschaftsstufen"]))
        for m in DATEN["meisterschaftsstufen"]:
            self.assertEqual(4, len(m["stufen"]), m["bereich"])

    def test_vierzehn_bestleistungen_und_dreizehn_serien(self):
        self.assertEqual(14, len(DATEN["bestleistungen"]))
        self.assertEqual(13, len(DATEN["serien"]))

    def test_alle_bedingungen_sind_gueltig(self):
        befunde = ve.pruefe_bedingungen(DATEN, KANON)
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))

    def test_keine_echtzeitbedingung(self):
        """Kein Zeitfenster darf etwas anderes als Spieltage oder Markttage zaehlen."""
        text = json.dumps(DATEN, ensure_ascii=False).lower()
        for wort in ("echtzeit", "minuten_real", "anmeldetag", "sitzungslaenge"):
            self.assertNotIn(f'"{wort}"', text)

    def test_jede_ergaenzung_wird_benutzt(self):
        befunde = ve.pruefe_ergaenzungen_benutzt(DATEN, PROJEKT)
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))

    def test_vorschlagsdatei_nutzt_nur_erlaubte_schluessel(self):
        erlaubt = {"ereignisse", "statistiken", "personen", "orte",
                   "version", "regelversion", "stand", "kapitel"}
        for schluessel in K3:
            if schluessel.startswith("_"):
                continue
            self.assertIn(schluessel, erlaubt, schluessel)

    def test_kein_erfolg_gibt_spielstaerke(self):
        """Belohnungen sind Titel, Dekoration oder Chronik - niemals Geld."""
        for s in DATEN["sammlungen"]:
            self.assertIn(s["belohnung"]["art"], ve.BELOHNUNGSARTEN)
            self.assertTrue(s["belohnung"]["keine_spielstaerke"])


# ================================================================== Hilfsmittel

class TestHilfsmittel(unittest.TestCase):
    def test_median_ungerade(self):
        self.assertEqual(3.0, ve.median([1, 3, 9]))

    def test_median_gerade(self):
        self.assertEqual(4.0, ve.median([1, 3, 5, 9]))

    def test_median_leer(self):
        self.assertEqual(0.0, ve.median([]))

    def test_lies_json_fehlende_datei(self):
        daten, befunde = ve.lies_json(os.path.join(PROJEKT, "daten", "gibt_es_nicht.json"))
        self.assertIsNone(daten)
        self.assertEqual(1, len(fehler(befunde)))

    def test_lies_json_kaputtes_json(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "kaputt.json")
            with open(pfad, "w", encoding="utf-8") as f:
                f.write("{ das ist kein json")
            daten, befunde = ve.lies_json(pfad)
        self.assertIsNone(daten)
        self.assertIn("Kein gueltiges JSON", texte(befunde))

    def test_lies_json_crlf_ist_fehler(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "crlf.json")
            with open(pfad, "wb") as f:
                f.write(b'{\r\n  "a": 1\r\n}\r\n')
            daten, befunde = ve.lies_json(pfad)
        self.assertIsNotNone(daten)
        self.assertIn("CRLF", texte(fehler(befunde)))

    def test_lies_json_liste_oben_ist_fehler(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "liste.json")
            with open(pfad, "w", encoding="utf-8") as f:
                f.write("[1, 2, 3]")
            daten, befunde = ve.lies_json(pfad)
        self.assertIsNone(daten)
        self.assertIn("Objekt", texte(befunde))

    def test_kanon_ids(self):
        self.assertIn("vorlander", ve.kanon_ids(KANON, "marken"))
        self.assertEqual(set(), ve.kanon_ids(KANON, "gibt_es_nicht"))

    def test_statistiken_der_art(self):
        self.assertIn("serie_tage_im_plus", ve.statistiken_der_art(KANON_BASIS, "serie"))
        self.assertNotIn("serie_tage_im_plus", ve.statistiken_der_art(KANON_BASIS, "maximum"))

    def test_lade_kanon_tolerant_bei_kaputter_fremddatei(self):
        """Eine fehlerhafte Vorschlagsdatei eines anderen Kapitels darf die Pruefung nicht stoppen."""
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten", "kanon_vorschlaege"))
            shutil.copy(os.path.join(PROJEKT, "daten", "kanon.json"),
                        os.path.join(ordner, "daten", "kanon.json"))
            shutil.copy(os.path.join(PROJEKT, ve.VORSCHLAGS_ORDNER, ve.VORSCHLAGSDATEI),
                        os.path.join(ordner, "daten", "kanon_vorschlaege", ve.VORSCHLAGSDATEI))
            with open(os.path.join(ordner, "daten", "kanon_vorschlaege", "fremd.json"),
                      "w", encoding="utf-8") as f:
                json.dump({"kennung": "verboten", "ereignisse": []}, f)
            kanon, befunde = ve.lade_kanon_tolerant(ordner)
        self.assertTrue(kanon)
        self.assertIn("nachsichtig", texte(warnungen(befunde)))
        self.assertIn("wochenziel_erreicht", ve.kanon_ids(kanon, "ereignisse"))


# ======================================================================= Kopf

class TestKopf(unittest.TestCase):
    def test_echter_kopf_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_kopf(kopie())))

    def test_falsches_kapitel(self):
        d = kopie()
        d["kapitel"] = "K4"
        self.assertIn("kapitel", texte(fehler(ve.pruefe_kopf(d))))

    def test_falsche_regelversion(self):
        d = kopie()
        d["regelversion"] = "irgendwas"
        self.assertIn("regelversion", texte(fehler(ve.pruefe_kopf(d))))

    def test_status_ohne_platzhalterhinweis(self):
        d = kopie()
        d["_status"] = "Vorschlag (Claude)."
        self.assertIn("_status", texte(fehler(ve.pruefe_kopf(d))))

    def test_leitplanke_echtzeit_fehlt(self):
        d = kopie()
        d["_leitplanken"] = [x for x in d["_leitplanken"] if "Echtzeit" not in x]
        self.assertIn("echtzeit", texte(fehler(ve.pruefe_kopf(d))).lower())

    def test_leitplanke_gegenpart_fehlt(self):
        d = kopie()
        d["_leitplanken"] = [x for x in d["_leitplanken"] if "Gegenpart" not in x]
        self.assertIn("gegenpart", texte(fehler(ve.pruefe_kopf(d))).lower())

    def test_steam_anzahl_stimmt_nicht(self):
        d = kopie()
        d["steam"]["erfolge_im_hauptset"] = 7
        self.assertIn("erfolge_im_hauptset", texte(fehler(ve.pruefe_kopf(d))))

    def test_mehr_als_hundert_erfolge_im_hauptset(self):
        d = kopie()
        d["steam"]["erfolge_im_hauptset"] = 140
        self.assertIn("Valve", texte(fehler(ve.pruefe_kopf(d))))


# ==================================================================== Sprachen

class TestSprachen(unittest.TestCase):
    def test_echte_datei_ohne_sprachfehler(self):
        self.assertEqual([], fehler(ve.pruefe_sprachen(kopie())))

    def test_fehlendes_englisch_beim_namen(self):
        d = kopie()
        del erfolg(d, "erster_verkauf")["name_en"]
        self.assertIn("name_en", texte(fehler(ve.pruefe_sprachen(d))))

    def test_leeres_englisch_bei_der_beschreibung(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["beschreibung_en"] = "   "
        self.assertIn("beschreibung_en", texte(fehler(ve.pruefe_sprachen(d))))

    def test_fehlendes_deutsch_in_einer_sammlung(self):
        d = kopie()
        del d["sammlungen"][0]["name_de"]
        self.assertIn("name_de", texte(fehler(ve.pruefe_sprachen(d))))

    def test_fehlendes_englisch_in_einer_meisterschaftsstufe(self):
        d = kopie()
        del d["meisterschaftsstufen"][0]["stufen"][0]["wirkung_im_spiel_en"]
        self.assertIn("wirkung_im_spiel_en", texte(fehler(ve.pruefe_sprachen(d))))


# ===================================================================== Erfolge

class TestErfolge(unittest.TestCase):
    def test_echte_erfolge_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_erfolge(kopie(), KANON)))

    def test_doppelte_id(self):
        d = kopie()
        zwilling = copy.deepcopy(erfolg(d, "erster_verkauf"))
        d["erfolge"].append(zwilling)
        d["gruppen"] = [dict(g, erfolge=g["erfolge"] + 1) if g["id"] == "einstieg" else g
                        for g in d["gruppen"]]
        self.assertIn("doppelte ID", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_id_mit_umlaut(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["id"] = "erster_verkäufer"
        self.assertIn("Konvention", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_fehlendes_pflichtfeld(self):
        d = kopie()
        del erfolg(d, "erster_verkauf")["steam_icon_hinweis"]
        self.assertIn("steam_icon_hinweis", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_unbekannte_gruppe(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["gruppe"] = "irgendwas"
        self.assertIn("Gruppe", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_unbekannter_zeitpunkt(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["zeitpunkt"] = "naechste_woche"
        self.assertIn("Zeitpunkt", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_quote_ausserhalb_der_grenzen(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["erwartete_quote_prozent"] = 140
        self.assertIn("erwartete_quote_prozent", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_zu_kurze_begruendung(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["begruendung"] = "Weil."
        self.assertIn("begruendung", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_verborgener_meisterschaftserfolg_ist_fehler(self):
        d = kopie()
        erfolg(d, "fuenf_prozent")["verborgen"] = True
        self.assertIn("verborgen", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_verborgen_in_der_geschichte_ist_erlaubt(self):
        d = kopie()
        erfolg(d, "kapitel_eins")["verborgen"] = True
        self.assertEqual([], fehler(ve.pruefe_erfolge(d, KANON)))

    def test_zu_wenige_erfolge(self):
        d = kopie()
        d["erfolge"] = d["erfolge"][:20]
        self.assertIn("verlangt sind", texte(fehler(ve.pruefe_erfolge(d, KANON))))

    def test_kernauswahl_muss_wahrheitswert_sein(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["kernauswahl"] = "ja"
        self.assertIn("kernauswahl", texte(fehler(ve.pruefe_erfolge(d, KANON))))


# ================================================================ Bedingungen

class TestBedingungen(unittest.TestCase):
    def test_unbekanntes_ereignis(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["bedingung"] = {"form": "ereignis", "ereignis": "gibt_es_nicht"}
        self.assertIn("steht nicht im Kanon", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_unbekannte_statistik(self):
        d = kopie()
        erfolg(d, "fuenf_prozent")["bedingung"] = {"form": "statistik", "statistik": "gibt_es_nicht",
                                                  "min": 1}
        self.assertIn("steht nicht im Kanon", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_filter_ist_kein_parameter_des_ereignisses(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["bedingung"] = {"form": "ereignis", "ereignis": "fahrzeug_verkauft",
                                                   "filter": {"farbe": "rot"}}
        self.assertIn("kein Parameter", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_unbekannte_form(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["bedingung"] = {"form": "vielleicht", "ereignis": "fahrzeug_verkauft"}
        self.assertIn("unbekannte Form", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_statistik_ohne_grenze(self):
        d = kopie()
        erfolg(d, "fuenf_prozent")["bedingung"] = {"form": "statistik",
                                                  "statistik": "fahrzeuge_verkauft"}
        self.assertIn("min", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_fehlende_bedingung(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["bedingung"] = None
        self.assertIn("Bedingung fehlt", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_unbekannte_albumachse_im_filter(self):
        d = kopie()
        erfolg(d, "acht_jahrzehnte")["bedingung"] = {
            "form": "ereignis", "ereignis": "albumset_abgeschlossen",
            "filter": {"achse": "gibt_es_nicht"}}
        self.assertIn("albumachsen", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_unerlaubter_aufzaehlungswert_im_filter(self):
        d = kopie()
        erfolg(d, "erster_feierabend")["bedingung"] = {
            "form": "ereignis", "ereignis": "abend_entschieden", "filter": {"wahl": "fernsehen"}}
        self.assertIn("erlaubter Wert", texte(fehler(ve.pruefe_bedingungen(d, KANON))))

    def test_albumfeld_gehoert_nicht_zur_achse(self):
        d = kopie()
        d["sammlungen"][0]["einlagestellen"][0]["bedingung"]["filter"]["feld"] = "jahrzehnt_1960"
        befunde = fehler(ve.pruefe_bedingungen(d, KANON))
        self.assertIn("gehoert nicht zur Achse", texte(befunde))

    def test_unbekannter_rang_im_filter(self):
        d = kopie()
        erfolg(d, "institution")["bedingung"]["filter"]["rang"] = "kaiser"
        self.assertIn("haendlerraenge", texte(fehler(ve.pruefe_bedingungen(d, KANON))))


# ================================================================= Verteilung

class TestVerteilung(unittest.TestCase):
    def test_echte_verteilung_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_verteilung(kopie())))

    def test_kein_erfolg_ueber_achtzig_prozent(self):
        d = kopie()
        for e in d["erfolge"]:
            if e["erwartete_quote_prozent"] > 70:
                e["erwartete_quote_prozent"] = 70
        self.assertIn("hoechste erwartete Quote", texte(fehler(ve.pruefe_verteilung(d))))

    def test_median_zu_niedrig(self):
        d = kopie()
        for e in d["erfolge"]:
            if e["erwartete_quote_prozent"] > 10:
                e["erwartete_quote_prozent"] = 10
        self.assertIn("Median", texte(fehler(ve.pruefe_verteilung(d))))

    def test_median_zu_hoch(self):
        d = kopie()
        for e in d["erfolge"]:
            e["erwartete_quote_prozent"] = 60
        self.assertIn("Median", texte(fehler(ve.pruefe_verteilung(d))))

    def test_erfolg_unter_einem_prozent_ausserhalb_der_kuriositaeten(self):
        d = kopie()
        erfolg(d, "institution")["erwartete_quote_prozent"] = 0.5
        befunde = texte(fehler(ve.pruefe_verteilung(d)))
        self.assertIn("Kuriositaet", befunde)

    def test_erfolg_unter_einem_prozent_in_den_kuriositaeten_ist_nur_warnung(self):
        d = kopie()
        erfolg(d, "nie_erwischt")["erwartete_quote_prozent"] = 0.5
        d["verteilung"]["niedrigste_quote_prozent"] = 0.5
        d["verteilung"]["baender"][3]["erfolge"] = 4
        befunde = ve.pruefe_verteilung(d)
        self.assertNotIn("Kuriositaet", texte(fehler(befunde)))
        self.assertIn("Zielwert", texte(warnungen(befunde)))

    def test_haeufigster_erfolg_ausserhalb_des_einstiegs(self):
        d = kopie()
        erfolg(d, "kleiner_rost")["erwartete_quote_prozent"] = 95
        self.assertIn("Gruppe Einstieg", texte(fehler(ve.pruefe_verteilung(d))))

    def test_lehrmoment_unter_den_zehn_haeufigsten(self):
        d = kopie()
        erfolg(d, "einmal_reingefallen")["erwartete_quote_prozent"] = 80
        self.assertIn("Lehrmoment", texte(fehler(ve.pruefe_verteilung(d))))

    def test_kein_erfolg_in_den_ersten_drei_minuten(self):
        d = kopie()
        erfolg(d, "hof_angetreten")["zeitpunkt"] = "minute_3_25"
        self.assertIn("ersten drei Minuten", texte(fehler(ve.pruefe_verteilung(d))))

    def test_zu_wenige_erfolge_bis_minute_fuenfundzwanzig(self):
        d = kopie()
        for e in d["erfolge"]:
            if e["zeitpunkt"] in ("minute_0_3", "minute_3_25"):
                e["zeitpunkt"] = "stunde_1_3"
        befunde = texte(fehler(ve.pruefe_verteilung(d)))
        self.assertIn("bis Minute 25", befunde)

    def test_verteilungsblock_stimmt_nicht(self):
        d = kopie()
        d["verteilung"]["median_prozent"] = 99
        self.assertIn("median_prozent", texte(fehler(ve.pruefe_verteilung(d))))

    def test_bandzaehlung_stimmt_nicht(self):
        d = kopie()
        d["verteilung"]["baender"][0]["erfolge"] = 1
        self.assertIn("baender", texte(fehler(ve.pruefe_verteilung(d))))

    def test_kernauswahl_zu_klein(self):
        d = kopie()
        for e in d["erfolge"]:
            if e["gruppe"] not in ("einstieg",):
                e["kernauswahl"] = False
        self.assertIn("Kernauswahl", texte(fehler(ve.pruefe_verteilung(d))))

    def test_einstiegserfolg_nicht_in_der_kernauswahl(self):
        d = kopie()
        erfolg(d, "erster_verkauf")["kernauswahl"] = False
        self.assertIn("Kernauswahl", texte(fehler(ve.pruefe_verteilung(d))))

    def test_grauzone_in_der_kernauswahl(self):
        d = kopie()
        erfolg(d, "kleiner_rost")["kernauswahl"] = True
        self.assertIn("Kernauswahl", texte(fehler(ve.pruefe_verteilung(d))))


# ============================================ die wichtigste Pruefung: Grauzone

class TestGrauzone(unittest.TestCase):
    """Kein Betrugserfolg darf frueher oder leichter sein als sein ehrlicher Gegenpart.

    Belegt: im Hauptvorbild ist der Betrugserfolg mit 88,4 Prozent der haeufigste des Spiels,
    haeufiger als 'erstes Auto gekauft' (87,9) und 'erstes Auto verkauft' (82,4).
    """

    def test_echte_daten_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_grauzone(kopie())))

    def test_es_gibt_ueberhaupt_grauzonen_erfolge(self):
        self.assertTrue([e for e in DATEN["erfolge"] if e.get("grauzone")])

    def test_jeder_grauzonen_erfolg_hat_einen_ehrlichen_gegenpart(self):
        nach_id = {e["id"]: e for e in DATEN["erfolge"]}
        for e in DATEN["erfolge"]:
            if e.get("grauzone"):
                gegen = nach_id[e["gegenpart_ehrlich"]]
                self.assertFalse(gegen.get("grauzone"), e["id"])
                self.assertLess(e["erwartete_quote_prozent"], gegen["erwartete_quote_prozent"],
                                f"{e['id']} gegen {gegen['id']}")

    def test_hoehere_quote_als_der_ehrliche_gegenpart_ist_fehler(self):
        d = kopie()
        erfolg(d, "kleiner_rost")["erwartete_quote_prozent"] = 90
        befunde = texte(fehler(ve.pruefe_grauzone(d)))
        self.assertIn("HOEHER", befunde)

    def test_gleiche_quote_ist_warnung(self):
        d = kopie()
        ehrlich = erfolg(d, "erste_offenlegung")["erwartete_quote_prozent"]
        erfolg(d, "kleiner_rost")["erwartete_quote_prozent"] = ehrlich
        befunde = ve.pruefe_grauzone(d)
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))
        self.assertIn("gleich hoch", texte(warnungen(befunde)))

    def test_frueherer_zeitpunkt_als_der_gegenpart_ist_fehler(self):
        d = kopie()
        erfolg(d, "kleiner_rost")["zeitpunkt"] = "minute_0_3"
        self.assertIn("zeitlich VOR", texte(fehler(ve.pruefe_grauzone(d))))

    def test_fehlender_gegenpart_ist_fehler(self):
        d = kopie()
        del erfolg(d, "kleiner_rost")["gegenpart_ehrlich"]
        self.assertIn("gegenpart_ehrlich", texte(fehler(ve.pruefe_grauzone(d))))

    def test_gegenpart_existiert_nicht(self):
        d = kopie()
        erfolg(d, "kleiner_rost")["gegenpart_ehrlich"] = "existiert_wirklich_nicht"
        self.assertIn("existiert nicht", texte(fehler(ve.pruefe_grauzone(d))))

    def test_gegenpart_ist_selbst_grauzone(self):
        d = kopie()
        erfolg(d, "kleiner_rost")["gegenpart_ehrlich"] = "haelt_schon"
        self.assertIn("selbst ein Grauzonen-Erfolg", texte(fehler(ve.pruefe_grauzone(d))))

    def test_lehrmoment_braucht_auch_einen_gegenpart(self):
        d = kopie()
        del erfolg(d, "einmal_reingefallen")["gegenpart_ehrlich"]
        self.assertIn("gegenpart_ehrlich", texte(fehler(ve.pruefe_grauzone(d))))


# ================================================================ Zaehlleitern

class TestZaehlleitern(unittest.TestCase):
    def test_echte_leitern_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_zaehlleitern(kopie())))

    def test_leiter_auf_nebentaetigkeit(self):
        d = kopie()
        erfolg(d, "handel_acht_sauber")["zaehlleiter"]["taetigkeit"] = "waschen"
        self.assertIn("keine Kerntaetigkeit", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_zu_viele_stufen(self):
        d = kopie()
        for eid in ("handel_acht_sauber", "handel_sechzehn_ohne_ruecktritt",
                    "handel_fuenfundzwanzig_ehrlich"):
            erfolg(d, eid)["zaehlleiter"]["von_stufen"] = 4
        self.assertIn("Stufen", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_schwelle_ueber_fuenfundzwanzig(self):
        d = kopie()
        erfolg(d, "handel_fuenfundzwanzig_ehrlich")["zaehlleiter"]["schwelle"] = 100
        self.assertIn("Mal verlangen", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_schwelle_steigt_zu_steil(self):
        d = kopie()
        erfolg(d, "handel_acht_sauber")["zaehlleiter"]["schwelle"] = 2
        self.assertIn("fache der vorigen", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_schwelle_faellt(self):
        d = kopie()
        erfolg(d, "handel_sechzehn_ohne_ruecktritt")["zaehlleiter"]["schwelle"] = 4
        self.assertIn("nicht groesser", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_quote_steigt_in_der_leiter(self):
        d = kopie()
        erfolg(d, "handel_fuenfundzwanzig_ehrlich")["erwartete_quote_prozent"] = 99
        self.assertIn("eine Leiter muss fallen", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_quotenabfall_zu_steil(self):
        d = kopie()
        erfolg(d, "handel_sechzehn_ohne_ruecktritt")["erwartete_quote_prozent"] = 5
        self.assertIn("steiler als Faktor", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_stufen_mit_luecke(self):
        d = kopie()
        erfolg(d, "handel_sechzehn_ohne_ruecktritt")["zaehlleiter"]["stufe"] = 3
        self.assertIn("luecken", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_leiter_ohne_qualitaetsbedingung(self):
        d = kopie()
        erfolg(d, "handel_acht_sauber")["bedingung"] = {"form": "statistik",
                                                       "statistik": "fahrzeuge_verkauft", "min": 8}
        self.assertIn("ohne Qualitaetsbedingung", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_zu_hoher_leiteranteil(self):
        d = kopie()
        for e in d["erfolge"][:40]:
            e["zaehlleiter"] = {"taetigkeit": "verkauf", "stufe": 1, "von_stufen": 1, "schwelle": 5}
        self.assertIn("Prozent sind erlaubt", texte(fehler(ve.pruefe_zaehlleitern(d))))

    def test_kerntaetigkeiten_unvollstaendig(self):
        d = kopie()
        d["kerntaetigkeiten"] = d["kerntaetigkeiten"][:2]
        self.assertIn("kerntaetigkeiten", texte(fehler(ve.pruefe_zaehlleitern(d))))


# ===================================================================== Gruppen

class TestGruppen(unittest.TestCase):
    def test_echte_gruppen_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_gruppen(kopie())))

    def test_fehlende_gruppe(self):
        d = kopie()
        d["gruppen"] = [g for g in d["gruppen"] if g["id"] != "spaetspiel"]
        self.assertIn("spaetspiel", texte(fehler(ve.pruefe_gruppen(d))))

    def test_unbekannte_gruppe(self):
        d = kopie()
        d["gruppen"].append({"id": "sonstiges", "name_de": "Sonstiges", "name_en": "Other",
                             "erfolge": 0, "zweck": "Ein ausreichend langer Zwecktext."})
        self.assertIn("unbekannte Gruppe", texte(fehler(ve.pruefe_gruppen(d))))

    def test_falsche_anzahl_in_der_gruppe(self):
        d = kopie()
        d["gruppen"][0]["erfolge"] = 99
        self.assertIn("gezaehlt", texte(fehler(ve.pruefe_gruppen(d))))

    def test_gruppe_ohne_zweck(self):
        d = kopie()
        d["gruppen"][0]["zweck"] = "kurz"
        self.assertIn("zweck", texte(fehler(ve.pruefe_gruppen(d))))

    def test_zeitpunkte_mit_luecke_in_der_ordnung(self):
        d = kopie()
        d["zeitpunkte"][2]["ordnung"] = 9
        self.assertIn("ordnung", texte(fehler(ve.pruefe_gruppen(d))))


# ================================================================== Sammlungen

class TestSammlungen(unittest.TestCase):
    def test_echte_sammlungen_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_sammlungen(kopie(), KANON)))

    def test_achse_nicht_im_kanon(self):
        d = kopie()
        d["sammlungen"][0]["achse"] = "gibt_es_nicht"
        self.assertIn("albumachsen", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_feldzahl_stimmt_nicht(self):
        d = kopie()
        d["sammlungen"][0]["felder"] = 99
        self.assertIn("felder", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_doppelte_einlagestelle(self):
        d = kopie()
        d["sammlungen"][0]["einlagestellen"][1]["id"] = d["sammlungen"][0]["einlagestellen"][0]["id"]
        self.assertIn("doppelte Einlagestellen-ID", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_drei_zustandsstufen_sind_zu_wenig(self):
        d = kopie()
        d["sammlungen"][0]["zustandsstufen"] = d["sammlungen"][0]["zustandsstufen"][:3]
        self.assertIn("vier Zustandsstufen", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_unerlaubte_belohnungsart(self):
        d = kopie()
        d["sammlungen"][0]["belohnung"]["art"] = "geldpraemie"
        self.assertIn("Belohnungsart", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_belohnung_mit_spielstaerke(self):
        d = kopie()
        d["sammlungen"][0]["belohnung"]["keine_spielstaerke"] = False
        self.assertIn("keine_spielstaerke", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_fehlende_kapitalfrage(self):
        d = kopie()
        d["sammlungen"][0]["kapitalfrage"] = "kurz"
        self.assertIn("kapitalfrage", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_eine_achse_zu_wenig(self):
        d = kopie()
        d["sammlungen"] = d["sammlungen"][:-1]
        self.assertIn("Achsen", texte(fehler(ve.pruefe_sammlungen(d, KANON))))

    def test_zu_grosses_set_ist_warnung(self):
        d = kopie()
        feld = copy.deepcopy(d["sammlungen"][0]["einlagestellen"][0])
        for i in range(5):
            neu = copy.deepcopy(feld)
            neu["id"] = f"zusatzfeld_{i}"
            d["sammlungen"][0]["einlagestellen"].append(neu)
        d["sammlungen"][0]["felder"] = len(d["sammlungen"][0]["einlagestellen"])
        befunde = ve.pruefe_sammlungen(d, KANON)
        self.assertIn("kleine Sets", texte(warnungen(befunde)))


# ================================================================ Meisterschaft

class TestMeisterschaft(unittest.TestCase):
    def test_echte_meisterschaft_ohne_fehler(self):
        self.assertEqual([], fehler(ve.pruefe_meisterschaft(kopie(), KANON)))

    def test_fehlender_bereich(self):
        d = kopie()
        d["meisterschaftsstufen"] = d["meisterschaftsstufen"][:-1]
        self.assertIn("fehlt", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_unbekannter_bereich(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["bereich"] = "zauberei"
        self.assertIn("meisterschaftsbereiche", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_drei_stufen_sind_zu_wenig(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["stufen"] = d["meisterschaftsstufen"][0]["stufen"][:3]
        self.assertIn("vier Stufen", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_statistik_nicht_im_kanon(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["stufen"][0]["statistik"] = "gibt_es_nicht"
        self.assertIn("Kanon", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_unerlaubte_wirkungsart(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["stufen"][0]["wirkung_art"] = "mehr_geld"
        self.assertIn("wirkung_art", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_wirkung_verspricht_spielstaerke(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["stufen"][0]["wirkung_im_spiel_de"] = \
            "Kunden zahlen hoehere Preise und geben mehr Geld."
        self.assertIn("Leitplanke", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_wirkung_darf_den_marktwert_anzeigen(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["stufen"][0]["wirkung_im_spiel_de"] = \
            "Die eigene Schaetzung steht neben dem Marktwert in der Fahrzeugkarte."
        self.assertEqual([], fehler(ve.pruefe_meisterschaft(d, KANON)))

    def test_schwelle_wird_nicht_strenger(self):
        d = kopie()
        stufen = d["meisterschaftsstufen"][0]["stufen"]
        stufen[2]["statistik"] = stufen[1]["statistik"]
        stufen[2]["vergleich"] = stufen[1]["vergleich"]
        stufen[2]["schwelle"] = stufen[1]["schwelle"]
        self.assertIn("nicht strenger", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_fehlender_spuerbarer_unterschied(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["stufen"][0]["spuerbarer_unterschied"] = "kurz"
        self.assertIn("spuerbarer_unterschied", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))

    def test_unerlaubte_ablesbarkeit(self):
        d = kopie()
        d["meisterschaftsstufen"][0]["stufen"][0]["ablesbar"] = "zahl"
        self.assertIn("ablesbar", texte(fehler(ve.pruefe_meisterschaft(d, KANON))))


# ======================================================== Bestleistungen, Serien

class TestBestleistungen(unittest.TestCase):
    def test_echte_bestleistungen_ohne_fehler(self):
        befunde = ve.pruefe_bestleistungen(kopie(), KANON, KANON_BASIS, eigene_maxima())
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))

    def test_alle_vierzehn_kanon_maxima_vorhanden(self):
        erwartet = ve.statistiken_der_art(KANON_BASIS, "maximum")
        self.assertEqual(14, len(erwartet))
        self.assertEqual(erwartet, {b["statistik"] for b in DATEN["bestleistungen"]})

    def test_fehlende_kanon_bestleistung(self):
        d = kopie()
        d["bestleistungen"] = [b for b in d["bestleistungen"]
                               if b["statistik"] != "bester_monatsgewinn"]
        befunde = ve.pruefe_bestleistungen(d, KANON, KANON_BASIS, eigene_maxima())
        self.assertIn("bester_monatsgewinn", texte(fehler(befunde)))

    def test_zusaetzliche_fremde_bestleistung(self):
        d = kopie()
        d["bestleistungen"].append({"statistik": "fahrzeuge_verkauft", "name_de": "X", "name_en": "X",
                                    "rekordtafel": True, "verlauf": True,
                                    "zaehlt_was_de": "x", "zaehlt_was_en": "x",
                                    "begruendung": "Ein ausreichend langer Begruendungstext fuer den Test."})
        befunde = ve.pruefe_bestleistungen(d, KANON, KANON_BASIS, eigene_maxima())
        self.assertIn("Art maximum", texte(fehler(befunde)))

    def test_verlauf_muss_gefuehrt_werden(self):
        d = kopie()
        d["bestleistungen"][0]["verlauf"] = False
        befunde = ve.pruefe_bestleistungen(d, KANON, KANON_BASIS, eigene_maxima())
        self.assertIn("verlauf", texte(fehler(befunde)))

    def test_restschuld_ist_keine_bestleistung(self):
        eintrag = [b for b in DATEN["bestleistungen"] if b["statistik"] == "hoechste_restschuld"][0]
        self.assertFalse(eintrag["rekordtafel"])
        self.assertIn("keine bestleistung", eintrag["begruendung"].lower())

    def test_ohne_rekordtafel_braucht_begruendung(self):
        d = kopie()
        for b in d["bestleistungen"]:
            if b["statistik"] == "hoechste_restschuld":
                b["begruendung"] = "Steht einfach nicht auf der Tafel, ohne weitere Erklaerung dazu."
        befunde = ve.pruefe_bestleistungen(d, KANON, KANON_BASIS, eigene_maxima())
        self.assertIn("ausdruecklich", texte(fehler(befunde)))


class TestSerien(unittest.TestCase):
    def test_echte_serien_ohne_fehler(self):
        befunde = ve.pruefe_serien(kopie(), KANON, KANON_BASIS, eigene_serien())
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))

    def test_alle_zwoelf_kanon_serien_vorhanden(self):
        erwartet = ve.statistiken_der_art(KANON_BASIS, "serie")
        self.assertEqual(12, len(erwartet))
        self.assertTrue(erwartet <= {s["id"] for s in DATEN["serien"]})

    def test_fehlende_kanon_serie(self):
        d = kopie()
        d["serien"] = [s for s in d["serien"] if s["id"] != "serie_tage_im_plus"]
        befunde = ve.pruefe_serien(d, KANON, KANON_BASIS, eigene_serien())
        self.assertIn("serie_tage_im_plus", texte(fehler(befunde)))

    def test_unbekanntes_abbruchereignis(self):
        d = kopie()
        d["serien"][0]["bricht_bei_ereignissen"] = ["gibt_es_nicht"]
        befunde = ve.pruefe_serien(d, KANON, KANON_BASIS, eigene_serien())
        self.assertIn("steht nicht im Kanon", texte(fehler(befunde)))

    def test_bestlaenge_muss_bleiben(self):
        d = kopie()
        d["serien"][0]["bestlaenge_bleibt"] = False
        befunde = ve.pruefe_serien(d, KANON, KANON_BASIS, eigene_serien())
        self.assertIn("bestlaenge_bleibt", texte(fehler(befunde)))

    def test_fehlende_abbruchbeschreibung(self):
        d = kopie()
        d["serien"][0]["bricht_bei"] = "nie"
        befunde = ve.pruefe_serien(d, KANON, KANON_BASIS, eigene_serien())
        self.assertIn("bricht_bei", texte(fehler(befunde)))


# ======================================================================= Ziele

class TestZiele(unittest.TestCase):
    def test_echte_ziele_ohne_fehler(self):
        befunde = ve.pruefe_ziele(kopie(), KANON)
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))

    def test_tagesziel_ohne_zeitfenster(self):
        d = kopie()
        d["ziele_tag_woche"]["tagesziele"][0]["bedingung"] = {"form": "ereignis",
                                                             "ereignis": "fahrzeug_verkauft"}
        self.assertIn("Zeitfenster", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_tagesziel_mit_zwei_tagen(self):
        d = kopie()
        d["ziele_tag_woche"]["tagesziele"][0]["bedingung"]["tage"] = 2
        self.assertIn("'tage': 1", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_wochenziel_mit_markttagen(self):
        d = kopie()
        bedingung = d["ziele_tag_woche"]["wochenziele"][0]["bedingung"]
        bedingung["markttage"] = 49
        self.assertIn("Spieltage", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_ziel_nicht_abwaehlbar(self):
        d = kopie()
        d["ziele_tag_woche"]["tagesziele"][0]["abwaehlbar"] = False
        self.assertIn("abwaehlbar", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_ziel_mit_strafe(self):
        d = kopie()
        d["ziele_tag_woche"]["tagesziele"][0]["strafe_bei_verfehlen"] = "ruf_sinkt"
        self.assertIn("strafe_bei_verfehlen", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_ziel_mit_geldbelohnung(self):
        d = kopie()
        d["ziele_tag_woche"]["tagesziele"][0]["belohnung"] = "500_eur"
        self.assertIn("nie Geld", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_zu_wenige_tagesziele(self):
        d = kopie()
        d["ziele_tag_woche"]["tagesziele"] = d["ziele_tag_woche"]["tagesziele"][:3]
        self.assertIn("mindestens 10", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_regel_zur_abwahl_fehlt(self):
        d = kopie()
        d["ziele_tag_woche"]["regeln"] = [r for r in d["ziele_tag_woche"]["regeln"]
                                          if "abwaehlbar" not in r]
        self.assertIn("abwaehlbar", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_semantik_des_zeitfensters_fehlt(self):
        d = kopie()
        d["ziele_tag_woche"]["semantik_zeitfenster"] = "steht noch aus"
        self.assertIn("semantik_zeitfenster", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_messstatistik_nicht_im_kanon(self):
        d = kopie()
        d["ziele_tag_woche"]["messung"]["statistiken"] = ["gibt_es_nicht"]
        self.assertIn("steht nicht im Kanon", texte(fehler(ve.pruefe_ziele(d, KANON))))

    def test_doppelte_zielid(self):
        d = kopie()
        d["ziele_tag_woche"]["tagesziele"][1]["id"] = d["ziele_tag_woche"]["tagesziele"][0]["id"]
        self.assertIn("doppelte Ziel-ID", texte(fehler(ve.pruefe_ziele(d, KANON))))


# ============================================================== Ergaenzungen

class TestErgaenzungen(unittest.TestCase):
    def test_ungenutzte_ergaenzung_wird_gemeldet(self):
        """Eine Kanon-Ergaenzung, die niemand benutzt, ist ein Fehler."""
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten", "kanon_vorschlaege"))
            zusatz = copy.deepcopy(K3)
            zusatz["ereignisse"].append({
                "id": "niemals_benutzt", "bereich": "quests", "beschreibung": "Test.",
                "parameter": {"tag": "ganzzahl"},
                "_begruendung": "Dieser Eintrag ist absichtlich ungenutzt und muss als Fehler "
                                "gemeldet werden, damit der Kanon nicht auf Vorrat waechst."})
            with open(os.path.join(ordner, "daten", "kanon_vorschlaege", ve.VORSCHLAGSDATEI),
                      "w", encoding="utf-8") as f:
                json.dump(zusatz, f, ensure_ascii=False)
            befunde = ve.pruefe_ergaenzungen_benutzt(DATEN, ordner)
        self.assertIn("niemals_benutzt", texte(fehler(befunde)))

    def test_verbotener_schluessel_wird_gemeldet(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten", "kanon_vorschlaege"))
            zusatz = copy.deepcopy(K3)
            zusatz["kennung"] = "k3"
            with open(os.path.join(ordner, "daten", "kanon_vorschlaege", ve.VORSCHLAGSDATEI),
                      "w", encoding="utf-8") as f:
                json.dump(zusatz, f, ensure_ascii=False)
            befunde = ve.pruefe_ergaenzungen_benutzt(DATEN, ordner)
        self.assertIn("kennung", texte(fehler(befunde)))

    def test_ergaenzung_ohne_begruendung(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten", "kanon_vorschlaege"))
            zusatz = copy.deepcopy(K3)
            zusatz["statistiken"][0]["_begruendung"] = "kurz"
            with open(os.path.join(ordner, "daten", "kanon_vorschlaege", ve.VORSCHLAGSDATEI),
                      "w", encoding="utf-8") as f:
                json.dump(zusatz, f, ensure_ascii=False)
            befunde = ve.pruefe_ergaenzungen_benutzt(DATEN, ordner)
        self.assertIn("_begruendung", texte(fehler(befunde)))

    def test_fehlende_vorschlagsdatei(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten", "kanon_vorschlaege"))
            befunde = ve.pruefe_ergaenzungen_benutzt(DATEN, ordner)
        self.assertIn("Datei fehlt", texte(fehler(befunde)))


if __name__ == "__main__":
    unittest.main(verbosity=2)
