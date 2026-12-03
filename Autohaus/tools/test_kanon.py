#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer den Kanon und kanon_lib.

Aufruf:
    cd /home/user/MMO/Autohaus && python3 -m unittest discover -s tools -t tools
    oder: python3 tools/test_kanon.py

Nur Standardbibliothek.
"""

from __future__ import annotations

import copy
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
BASIS = os.path.dirname(HIER)
sys.path.insert(0, HIER)

from kanon_lib import (  # noqa: E402
    KanonFehler, ereignis_ids, lade_kanon, lokalisiert_ok, ort_ids, person_ids, pruefe_kanon, pruefe_trigger,
    statistik_ids,
)

KANON = lade_kanon(BASIS)


def _kopie_mit_vorschlag(zielordner: str, dateiname: str, inhalt: dict) -> str:
    """Kanon in einen Testordner kopieren und eine Vorschlagsdatei dazulegen."""
    os.makedirs(os.path.join(zielordner, "daten", "kanon_vorschlaege"), exist_ok=True)
    shutil.copy(os.path.join(BASIS, "daten", "kanon.json"), os.path.join(zielordner, "daten", "kanon.json"))
    pfad = os.path.join(zielordner, "daten", "kanon_vorschlaege", dateiname)
    with open(pfad, "w", encoding="utf-8", newline="\n") as f:
        json.dump(inhalt, f, ensure_ascii=False, indent=2)
    return pfad


class TestLaden(unittest.TestCase):
    def test_kopf(self):
        self.assertEqual(KANON["version"], 1)
        self.assertEqual(KANON["regelversion"], "autohaus_regeln_v1")
        self.assertIn("Platzhalter", KANON["_hinweis"])
        self.assertIn("Vorschlag", KANON["_hinweis"])

    def test_welt(self):
        welt = KANON["welt"]
        self.assertEqual(welt["waehrung"], "EUR")
        self.assertEqual(welt["spieltag"]["echtzeit_minuten_standard"], 10)
        self.assertTrue(welt["spieltag"]["jederzeit_pausierbar"])
        self.assertIn(len(welt["regionen"]), (3, 4))
        self.assertTrue(welt["eigenes_autohaus"]["name"])
        self.assertEqual(welt["rivale"]["art"], "Haendlerkette")
        self.assertIn("kalender", welt)
        self.assertEqual(len(welt["kalender"]["monate"]), 12)
        self.assertEqual(welt["kalender"]["tage_pro_jahr"],
                         welt["kalender"]["tage_pro_monat"] * welt["kalender"]["monate_pro_jahr"])

    def test_mindestmengen(self):
        self.assertGreaterEqual(len(ereignis_ids(KANON)), 140)
        self.assertGreaterEqual(len(statistik_ids(KANON)), 90)
        self.assertTrue(14 <= len(person_ids(KANON)) <= 18)
        self.assertGreaterEqual(len(ort_ids(KANON)), 5)
        self.assertEqual(len(KANON["marken"]), 10)   # AP115: 8 + Morvanti, Halvaren (Schalter fahrzeugvielfalt)
        self.assertEqual(len(KANON["segmente"]), 15)  # AP115: 10 + fuenf bis zum Hypercar
        roh = [m for m in KANON["marken"] if not m.get("schalter")]
        self.assertEqual(len(roh), 8)  # ohne Schalter bleibt alles wie vor AP115
        self.assertEqual(len(KANON["bauteile"]), 9)
        self.assertEqual(len(KANON["zustandsstufen"]), 5)
        self.assertGreaterEqual(len(KANON["kundentypen"]), 12)
        self.assertGreaterEqual(len(KANON["verkaeufertypen"]), 8)
        self.assertGreaterEqual(len(KANON["mitarbeiterrollen"]), 6)

    def test_ids_eindeutig_und_ascii(self):
        for schluessel in ("ereignisse", "statistiken", "personen", "orte", "kundentypen", "verkaeufertypen",
                           "mitarbeiterrollen", "marken", "segmente", "bauteile", "antriebe"):
            ids = [e["id"] for e in KANON[schluessel]]
            self.assertEqual(len(ids), len(set(ids)), f"doppelte IDs in {schluessel}")
            for eid in ids:
                self.assertEqual(eid, eid.lower(), f"{eid} ist nicht klein geschrieben")
                self.assertTrue(eid.isascii(), f"{eid} enthaelt Umlaute oder Sonderzeichen")

    def test_alle_bereiche_haben_ereignisse(self):
        vorhanden = {e["bereich"] for e in KANON["ereignisse"]}
        for bereich in KANON["ereignisbereiche"]:
            self.assertIn(bereich["id"], vorhanden, f"Bereich {bereich['id']} ohne Ereignis")

    def test_statistiken_decken_wichtige_bereiche(self):
        arten = {s["art"] for s in KANON["statistiken"]}
        self.assertEqual(arten, {"zaehler", "summe", "maximum", "serie", "verhaeltnis"})
        self.assertTrue([s for s in KANON["statistiken"] if s["art"] == "serie"],
                        "ohne Serien gibt es keine persoenlichen Ketten")
        self.assertTrue([s for s in KANON["statistiken"] if s["art"] == "maximum"],
                        "ohne Maxima gibt es keine persoenlichen Bestleistungen")

    def test_statistiken_haben_passenden_bereich(self):
        """Der Bereich einer Statistik ist der Bereich ihres ersten Quellereignisses."""
        bereich_je_ereignis = {e["id"]: e["bereich"] for e in KANON["ereignisse"]}
        for s in KANON["statistiken"]:
            self.assertIn("bereich", s, f"Statistik {s['id']} ohne Bereich")
            self.assertEqual(s["bereich"], bereich_je_ereignis[s["aus_ereignissen"][0]],
                             f"Statistik {s['id']}: Bereich passt nicht zum Quellereignis")

    def test_segmentanker_haben_quelle(self):
        for s in KANON["segmente"]:
            self.assertGreater(s["neupreis_anker_eur"], 0)
            self.assertTrue(s["anker_quelle"].strip(), f"Segment {s['id']} ohne Quellenangabe")

    def test_schnittstellen_ohne_zahlen(self):
        """Schnittstellen beschreiben Bedeutung, keine Balancezahlen.

        Verweise auf Quellen und Kapitel wie '(R1 §3.8)', '§ 25a UStG' oder 'K5' sind erlaubt und werden
        vorher entfernt; danach darf keine Ziffer uebrig bleiben.
        """
        # Kapitelverweise sind auch zweistellig ('K10' Werkstatt und Betrieb); '\bK\d\b' allein
        # hielt 'K10' faelschlich fuer einen Zahlenwert.
        verweis = re.compile(r"R\d+ ?§[\d.]+|§ ?\d+[a-z]*|\bR\d+\b|\bK\d+\b")
        for sch in KANON["schnittstellen"]:
            text = sch["rueckgabe"] + " " + sch.get("hinweis", "")
            rest = verweis.sub("", text)
            ziffern = [z for z in rest if z.isdigit()]
            self.assertEqual(ziffern, [], f"Schnittstelle {sch['name']} enthaelt Zahlenwerte: {rest}")


class TestVorschlaege(unittest.TestCase):
    def test_ergaenzung_wird_zusammengefuehrt(self):
        with tempfile.TemporaryDirectory() as ordner:
            _kopie_mit_vorschlag(ordner, "k3_erfolge.json", {
                "kapitel": "K3",
                "ereignisse": [{"id": "testereignis_k3", "bereich": "meta",
                                "beschreibung": "Testereignis aus einem Kapitel.",
                                "parameter": {"wert": "ganzzahl"}}],
                "statistiken": [{"id": "testzaehler_k3", "beschreibung": "Testzaehler.",
                                 "einheit": "stueck", "art": "zaehler",
                                 "aus_ereignissen": ["testereignis_k3"]}]
            })
            k = lade_kanon(ordner)
            self.assertIn("testereignis_k3", ereignis_ids(k))
            self.assertIn("testzaehler_k3", statistik_ids(k))
            self.assertEqual(k["_vorschlagsdateien"], ["k3_erfolge.json"])
            neu = [e for e in k["ereignisse"] if e["id"] == "testereignis_k3"][0]
            self.assertEqual(neu["_herkunft"], "k3_erfolge.json")
            self.assertEqual(pruefe_kanon(k), [])

    def test_doppelte_id_ist_fehler(self):
        with tempfile.TemporaryDirectory() as ordner:
            _kopie_mit_vorschlag(ordner, "k4_quests.json", {
                "ereignisse": [{"id": "fahrzeug_verkauft", "bereich": "meta", "beschreibung": "Dublette.",
                                "parameter": {}}]
            })
            with self.assertRaises(KanonFehler) as fehler:
                lade_kanon(ordner)
            self.assertIn("fahrzeug_verkauft", str(fehler.exception))

    def test_doppelte_id_zwischen_zwei_dateien(self):
        with tempfile.TemporaryDirectory() as ordner:
            _kopie_mit_vorschlag(ordner, "a.json", {
                "personen": [{"id": "testfigur", "name": "Testfigur", "rolle": "Test", "bereich": "privat",
                              "kurzbeschreibung": "Test."}]})
            _kopie_mit_vorschlag(ordner, "b.json", {
                "personen": [{"id": "testfigur", "name": "Testfigur", "rolle": "Test", "bereich": "privat",
                              "kurzbeschreibung": "Test."}]})
            with self.assertRaises(KanonFehler):
                lade_kanon(ordner)

    def test_unerlaubter_schluessel(self):
        with tempfile.TemporaryDirectory() as ordner:
            _kopie_mit_vorschlag(ordner, "k1_preise.json", {"welt": {"waehrung": "USD"}})
            with self.assertRaises(KanonFehler) as fehler:
                lade_kanon(ordner)
            self.assertIn("welt", str(fehler.exception))

    def test_eintrag_ohne_id(self):
        with tempfile.TemporaryDirectory() as ordner:
            _kopie_mit_vorschlag(ordner, "k5.json", {"orte": [{"name": "Ohne ID"}]})
            with self.assertRaises(KanonFehler):
                lade_kanon(ordner)

    def test_fehlende_datei(self):
        with tempfile.TemporaryDirectory() as ordner:
            with self.assertRaises(KanonFehler):
                lade_kanon(ordner)

    def test_kaputtes_json(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            with open(os.path.join(ordner, "daten", "kanon.json"), "w", encoding="utf-8") as f:
                f.write("{ kein json")
            with self.assertRaises(KanonFehler):
                lade_kanon(ordner)


class TestTrigger(unittest.TestCase):
    def test_gueltige_formen(self):
        gut = [
            {"form": "ereignis", "ereignis": "fahrzeug_verkauft"},
            {"form": "ereignis", "ereignis": "fahrzeug_gekauft", "anzahl": 10,
             "filter": {"quelle": "haendlerauktion"}},
            {"form": "statistik", "statistik": "mittlere_schaetzabweichung", "max": 5},
            {"form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 10, "max": 20},
            {"form": "und", "bedingungen": [
                {"form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 50},
                {"form": "statistik", "statistik": "reklamationen", "max": 0}]},
            {"form": "oder", "bedingungen": [
                {"form": "ereignis", "ereignis": "auktion_gewonnen"},
                {"form": "ereignis", "ereignis": "import_eingetroffen"}]},
            {"form": "folge", "bedingungen": [
                {"form": "ereignis", "ereignis": "historienluecke_gefunden"},
                {"form": "ereignis", "ereignis": "tachomanipulation_nachgewiesen",
                 "filter": {"vor_kauf": True}}]},
            {"form": "zeitfenster", "tage": 1,
             "bedingung": {"form": "ereignis", "ereignis": "fahrzeug_verkauft", "anzahl": 3}},
            {"form": "zeitfenster", "markttage": 90,
             "bedingung": {"form": "statistik", "statistik": "reklamationen", "max": 0}},
            {"form": "nicht", "bedingung": {"form": "ereignis", "ereignis": "mangel_verschwiegen"}},
        ]
        for t in gut:
            self.assertEqual(pruefe_trigger(t, KANON), [], f"sollte gueltig sein: {t}")

    def test_unbekannte_form(self):
        self.assertTrue(pruefe_trigger({"form": "vielleicht"}, KANON))

    def test_form_fehlt(self):
        fehler = pruefe_trigger({"ereignis": "fahrzeug_verkauft"}, KANON)
        self.assertTrue(any("form" in f for f in fehler))

    def test_kein_objekt(self):
        self.assertTrue(pruefe_trigger("fahrzeug_verkauft", KANON))
        self.assertTrue(pruefe_trigger(None, KANON))
        self.assertTrue(pruefe_trigger([], KANON))

    def test_unbekanntes_ereignis(self):
        fehler = pruefe_trigger({"form": "ereignis", "ereignis": "auto_geflogen"}, KANON)
        self.assertTrue(any("auto_geflogen" in f for f in fehler))

    def test_unbekannte_statistik(self):
        fehler = pruefe_trigger({"form": "statistik", "statistik": "gluecksrad", "min": 1}, KANON)
        self.assertTrue(any("gluecksrad" in f for f in fehler))

    def test_statistik_ohne_grenze(self):
        fehler = pruefe_trigger({"form": "statistik", "statistik": "fahrzeuge_verkauft"}, KANON)
        self.assertTrue(any("min" in f for f in fehler))

    def test_statistik_leerer_korridor(self):
        fehler = pruefe_trigger({"form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 10, "max": 5},
                                KANON)
        self.assertTrue(any("Korridor" in f for f in fehler))

    def test_filter_mit_falschem_parameter(self):
        fehler = pruefe_trigger({"form": "ereignis", "ereignis": "fahrzeug_verkauft",
                                 "filter": {"farbe": "rot"}}, KANON)
        self.assertTrue(any("farbe" in f for f in fehler))

    def test_anzahl_muss_ganzzahl_sein(self):
        for wert in (0, -3, 1.5, "zehn", True):
            fehler = pruefe_trigger({"form": "ereignis", "ereignis": "fahrzeug_verkauft", "anzahl": wert}, KANON)
            self.assertTrue(fehler, f"anzahl={wert!r} haette auffallen muessen")

    def test_zusatzfeld_nicht_erlaubt(self):
        fehler = pruefe_trigger({"form": "ereignis", "ereignis": "fahrzeug_verkauft", "wahrscheinlichkeit": 0.5},
                                KANON)
        self.assertTrue(any("wahrscheinlichkeit" in f for f in fehler))

    def test_und_braucht_zwei_bedingungen(self):
        fehler = pruefe_trigger({"form": "und", "bedingungen": [
            {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}]}, KANON)
        self.assertTrue(any("zwei" in f for f in fehler))

    def test_zeitfenster_braucht_genau_eine_einheit(self):
        self.assertTrue(pruefe_trigger(
            {"form": "zeitfenster", "bedingung": {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}}, KANON))
        self.assertTrue(pruefe_trigger(
            {"form": "zeitfenster", "tage": 7, "markttage": 49,
             "bedingung": {"form": "ereignis", "ereignis": "fahrzeug_verkauft"}}, KANON))

    def test_fehler_in_tiefer_verschachtelung_wird_gemeldet(self):
        tief = {"form": "und", "bedingungen": [
            {"form": "ereignis", "ereignis": "fahrzeug_verkauft"},
            {"form": "zeitfenster", "tage": 7, "bedingung":
                {"form": "oder", "bedingungen": [
                    {"form": "ereignis", "ereignis": "fahrzeug_gekauft"},
                    {"form": "nicht", "bedingung": {"form": "ereignis", "ereignis": "gibt_es_nicht"}}]}}]}
        fehler = pruefe_trigger(tief, KANON)
        self.assertEqual(len(fehler), 1)
        self.assertIn("gibt_es_nicht", fehler[0])
        self.assertIn("bedingungen[1].bedingung.bedingungen[1].bedingung", fehler[0])

    def test_schema_beispiele_sind_gueltig(self):
        for form in KANON["trigger_schema"]["formen"]:
            self.assertEqual(pruefe_trigger(form["beispiel"], KANON), [], f"Beispiel {form['form']} ungueltig")
        for beispiel in KANON["trigger_schema"]["weitere_beispiele"]:
            self.assertEqual(pruefe_trigger(beispiel["trigger"], KANON), [], beispiel["zweck"])

    def test_schema_nennt_alle_formen(self):
        formen = {f["form"] for f in KANON["trigger_schema"]["formen"]}
        self.assertEqual(formen, {"ereignis", "statistik", "und", "oder", "folge", "zeitfenster", "nicht"})


class TestLokalisierung(unittest.TestCase):
    def test_de_en_paar(self):
        self.assertTrue(lokalisiert_ok({"de": "Kleinwagen", "en": "Small car"}))
        self.assertFalse(lokalisiert_ok({"de": "Kleinwagen"}))
        self.assertFalse(lokalisiert_ok({"de": "Kleinwagen", "en": ""}))
        self.assertFalse(lokalisiert_ok({"de": "Kleinwagen", "en": "   "}))

    def test_feldpaare(self):
        self.assertTrue(lokalisiert_ok({"id": "a", "name_de": "Name", "name_en": "Name"}))
        self.assertFalse(lokalisiert_ok({"id": "a", "name_de": "Name"}))
        self.assertFalse(lokalisiert_ok({"id": "a", "name_en": "Name"}))
        self.assertTrue(lokalisiert_ok({"name_de": "N", "name_en": "N", "kurz_de": "K", "kurz_en": "K"}))
        self.assertFalse(lokalisiert_ok({"name_de": "N", "name_en": "N", "kurz_de": "K"}))

    def test_ohne_sprachangabe(self):
        self.assertFalse(lokalisiert_ok({"id": "a", "name": "Name"}))
        self.assertFalse(lokalisiert_ok("Text"))
        self.assertFalse(lokalisiert_ok(None))

    def test_kanon_listen_sind_lokalisiert(self):
        for schluessel in ("kundentypen", "verkaeufertypen", "mitarbeiterrollen", "bauteile", "antriebe",
                           "zustandsstufen", "segmente", "preislabels", "haendlerraenge"):
            for eintrag in KANON[schluessel]:
                self.assertTrue(lokalisiert_ok(eintrag),
                                f"{schluessel} {eintrag.get('id')} ist nicht zweisprachig")

    def test_abschnitt_lokalisierung(self):
        lok = KANON["lokalisierung"]
        self.assertEqual(sorted(lok["sprachen"]), ["de", "en"])
        self.assertTrue(lok["schluesselmuster"])
        self.assertIn("ereignis", lok["pflichtfelder"])
        self.assertIn("erfolg", lok["pflichtfelder"])


class TestKanonpruefung(unittest.TestCase):
    def test_kanon_ist_fehlerfrei(self):
        self.assertEqual(pruefe_kanon(KANON), [])

    def _mit_fehler(self, aenderung):
        k = copy.deepcopy(KANON)
        aenderung(k)
        return pruefe_kanon(k)

    def test_erkennt_statistik_ohne_ereignis(self):
        fehler = self._mit_fehler(lambda k: k["statistiken"].append(
            {"id": "kaputte_statistik", "beschreibung": "x", "einheit": "stueck", "art": "zaehler",
             "aus_ereignissen": ["gibt_es_nicht"]}))
        self.assertTrue(any("gibt_es_nicht" in f for f in fehler))

    def test_erkennt_statistik_ohne_herkunft(self):
        fehler = self._mit_fehler(lambda k: k["statistiken"].append(
            {"id": "ohne_herkunft", "beschreibung": "x", "einheit": "stueck", "art": "zaehler",
             "aus_ereignissen": []}))
        self.assertTrue(any("aus_ereignissen" in f for f in fehler))

    def test_erkennt_unbekannte_art(self):
        fehler = self._mit_fehler(lambda k: k["statistiken"].append(
            {"id": "falsche_art", "beschreibung": "x", "einheit": "stueck", "art": "minimum",
             "aus_ereignissen": ["tag_abgeschlossen"]}))
        self.assertTrue(any("minimum" in f for f in fehler))

    def test_erkennt_id_mit_umlaut(self):
        fehler = self._mit_fehler(lambda k: k["orte"].append(
            {"id": "büro_zwei", "name": "Buero zwei", "region": "walbek", "art": "eigenes", "funktion": "x"}))
        self.assertTrue(any("ro_zwei" in f or "Konvention" in f for f in fehler))

    def test_erkennt_doppelte_id_im_kanon(self):
        fehler = self._mit_fehler(lambda k: k["personen"].append(copy.deepcopy(k["personen"][0])))
        self.assertTrue(any("doppelte ID" in f for f in fehler))

    def test_erkennt_segment_ohne_quelle(self):
        def kaputt(k):
            k["segmente"][0]["anker_quelle"] = "  "
        self.assertTrue(any("anker_quelle" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_falsche_personenzahl(self):
        def kaputt(k):
            k["personen"] = k["personen"][:5]
        self.assertTrue(any("personen" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_zu_wenige_ereignisse(self):
        def kaputt(k):
            k["ereignisse"] = k["ereignisse"][:10]
        self.assertTrue(any("ereignisse" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_falsche_waehrung(self):
        def kaputt(k):
            k["welt"]["waehrung"] = "USD"
        self.assertTrue(any("waehrung" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_abgeschaltete_pause(self):
        def kaputt(k):
            k["welt"]["spieltag"]["jederzeit_pausierbar"] = False
        self.assertTrue(any("pausierbar" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_unbekannten_parametertyp(self):
        fehler = self._mit_fehler(lambda k: k["ereignisse"].append(
            {"id": "neues_testereignis", "bereich": "meta", "beschreibung": "x",
             "parameter": {"wert": "zauberzahl"}}))
        self.assertTrue(any("zauberzahl" in f for f in fehler))

    def test_erkennt_unbekannten_bereich(self):
        fehler = self._mit_fehler(lambda k: k["ereignisse"].append(
            {"id": "ereignis_ohne_bereich", "bereich": "irgendwas", "beschreibung": "x", "parameter": {}}))
        self.assertTrue(any("irgendwas" in f for f in fehler))

    def test_erkennt_unbekannte_person_an_ort(self):
        fehler = self._mit_fehler(lambda k: k["orte"].append(
            {"id": "testort", "name": "Testort", "region": "walbek", "art": "markt", "funktion": "x",
             "personen": ["niemand_bekannt"]}))
        self.assertTrue(any("niemand_bekannt" in f for f in fehler))

    def test_erkennt_unbekanntes_segment_bei_marke(self):
        def kaputt(k):
            k["marken"][0]["segmente"] = ["raumschiff"]
        self.assertTrue(any("raumschiff" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_fehlende_englische_bezeichnung(self):
        def kaputt(k):
            k["kundentypen"][0].pop("name_en")
        self.assertTrue(any("name_en" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_falsches_triggerbeispiel(self):
        def kaputt(k):
            k["trigger_schema"]["formen"][0]["beispiel"] = {"form": "ereignis", "ereignis": "quatsch"}
        self.assertTrue(any("quatsch" in f for f in self._mit_fehler(kaputt)))

    def test_erkennt_zu_viele_regionen(self):
        def kaputt(k):
            k["welt"]["regionen"] = k["welt"]["regionen"] * 2
        self.assertTrue(any("regionen" in f for f in self._mit_fehler(kaputt)))


class TestPruefskript(unittest.TestCase):
    def test_exit_null_bei_gutem_kanon(self):
        lauf = subprocess.run([sys.executable, os.path.join(HIER, "kanon_check.py"), "--basis", BASIS],
                              capture_output=True, text=True)
        self.assertEqual(lauf.returncode, 0, lauf.stdout + lauf.stderr)
        self.assertIn("IN ORDNUNG", lauf.stdout)

    def test_exit_eins_bei_kaputtem_kanon(self):
        with tempfile.TemporaryDirectory() as ordner:
            os.makedirs(os.path.join(ordner, "daten"))
            kanon = copy.deepcopy(KANON)
            for feld in ("_basis", "_vorschlagsdateien"):
                kanon.pop(feld, None)
            kanon["statistiken"].append({"id": "kaputt", "beschreibung": "x", "einheit": "stueck",
                                         "art": "zaehler", "aus_ereignissen": ["gibt_es_nicht"]})
            with open(os.path.join(ordner, "daten", "kanon.json"), "w", encoding="utf-8") as f:
                json.dump(kanon, f, ensure_ascii=False)
            lauf = subprocess.run([sys.executable, os.path.join(HIER, "kanon_check.py"), "--basis", ordner],
                                  capture_output=True, text=True)
            self.assertEqual(lauf.returncode, 1)
            self.assertIn("gibt_es_nicht", lauf.stdout)

    def test_exit_eins_bei_fehlendem_kanon(self):
        with tempfile.TemporaryDirectory() as ordner:
            lauf = subprocess.run([sys.executable, os.path.join(HIER, "kanon_check.py"), "--basis", ordner],
                                  capture_output=True, text=True)
            self.assertEqual(lauf.returncode, 1)
            self.assertIn("FEHLER", lauf.stdout)

    def test_triggerdatei_wird_geprueft(self):
        with tempfile.TemporaryDirectory() as ordner:
            gut = os.path.join(ordner, "gut.json")
            with open(gut, "w", encoding="utf-8") as f:
                json.dump({"erfolge": [{"id": "test", "trigger": {
                    "form": "statistik", "statistik": "fahrzeuge_verkauft", "min": 5}}]}, f)
            lauf = subprocess.run([sys.executable, os.path.join(HIER, "kanon_check.py"), "--basis", BASIS,
                                   "--trigger", gut, "--kurz"], capture_output=True, text=True)
            self.assertEqual(lauf.returncode, 0, lauf.stdout)

            schlecht = os.path.join(ordner, "schlecht.json")
            with open(schlecht, "w", encoding="utf-8") as f:
                json.dump({"erfolge": [{"id": "test", "trigger": {
                    "form": "ereignis", "ereignis": "lotterie_gewonnen"}}]}, f)
            lauf = subprocess.run([sys.executable, os.path.join(HIER, "kanon_check.py"), "--basis", BASIS,
                                   "--trigger", schlecht, "--kurz"], capture_output=True, text=True)
            self.assertEqual(lauf.returncode, 1)
            self.assertIn("lotterie_gewonnen", lauf.stdout)


class TestLeitplanken(unittest.TestCase):
    """Die Leitplanken des Projekts muessen im Kanon sichtbar und pruefbar bleiben."""

    def test_leitplanken_vorhanden(self):
        text = " ".join(KANON["leitplanken"]).lower()
        for begriff in ("pay-to-win", "zufallskisten", "passive geldquelle", "seed", "echtzeitfenster"):
            self.assertIn(begriff, text, f"Leitplanke fehlt: {begriff}")

    def test_kein_echtzeitfenster_im_schema(self):
        verbote = " ".join(KANON["trigger_schema"]["verbote"]).lower()
        self.assertIn("echtzeit", verbote)
        formen = {f["form"]: f for f in KANON["trigger_schema"]["formen"]}
        self.assertNotIn("echtzeit", formen)
        self.assertIn("markttage", formen["zeitfenster"]["optional"])

    def test_zweigbetrieb_nur_kostendeckend(self):
        rolle = [r for r in KANON["mitarbeiterrollen"] if r["id"] == "hofleitung"][0]
        self.assertIn("kostendeckend", rolle["verguetung"])

    def test_erweiterungsregeln_verbieten_umbenennen(self):
        verboten = " ".join(KANON["erweiterung"]["verboten"]).lower()
        self.assertIn("umbenennen", verboten)
        self.assertIn("dieselbe id", verboten)
        self.assertIn("kanon_check.py", KANON["erweiterung"]["pruefung"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
