#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_ui_texte.py.

Zwei Arten von Tests:
  1. Die echte Beispieldatei daten/ui_texte_beispiel.json muss fehlerfrei und
     warnungsfrei durchlaufen und die Mindestanforderungen erfuellen
     (mindestens 60 Schluessel, Pluralformen, Platzhalter, alle zehn Bildschirme).
  2. Absichtlich beschaedigte Kopien muessen jeweils genau den erwarteten Fehler
     erzeugen. Ein Pruefprogramm, das nichts findet, ist kein Pruefprogramm.

Aufruf:
    cd /home/user/MMO/Autohaus
    python3 -m unittest discover -s tools -t tools -p "test_validate_ui_texte.py"
"""

from __future__ import annotations

import contextlib
import copy
import io
import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from validate_ui_texte import (  # noqa: E402
    FORMAT_NAME, STANDARD_DATEI, UiTexteFehler, lade_ui_texte, main, platzhalter, pruefe_ui_texte,
)

BASIS = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BEISPIEL = os.path.join(BASIS, STANDARD_DATEI)

# Die zehn Bildschirme aus der Aufgabe. "alle", "hilfe" und "einstellung" sind Zugabe.
PFLICHT_BILDSCHIRME = (
    "hof", "fahrzeug", "boerse", "auktion", "verhandlung", "werkstatt",
    "abschluss", "erfolg", "statistik", "ausbau", "privat",
)


def _fehler(daten) -> list[str]:
    return pruefe_ui_texte(daten, quelle="test")[0]


def _warnungen(daten) -> list[str]:
    return pruefe_ui_texte(daten, quelle="test")[1]


def _hat(meldungen, *teile) -> bool:
    """Wahr, wenn mindestens eine Meldung alle Teile enthaelt."""
    return any(all(t in m for t in teile) for m in meldungen)


class TestBeispieldatei(unittest.TestCase):
    """Die ausgelieferte Beispieldatei selbst."""

    @classmethod
    def setUpClass(cls):
        cls.daten = lade_ui_texte(BEISPIEL)

    def test_datei_vorhanden(self):
        self.assertTrue(os.path.exists(BEISPIEL), BEISPIEL)

    def test_laeuft_ohne_fehler(self):
        fehler, warnungen = pruefe_ui_texte(self.daten, quelle="ui_texte_beispiel.json")
        self.assertEqual(fehler, [], "Die Beispieldatei muss fehlerfrei sein.")
        self.assertEqual(warnungen, [], "Die Beispieldatei soll auch warnungsfrei sein.")

    def test_hauptprogramm_exit_null(self):
        with contextlib.redirect_stdout(io.StringIO()):
            ergebnis = main(["--basis", BASIS, "--kurz"])
        self.assertEqual(ergebnis, 0)

    def test_format_und_sprachen(self):
        self.assertEqual(self.daten["format"], FORMAT_NAME)
        self.assertEqual(self.daten["sprachen"], ["de", "en"])

    def test_mindestens_sechzig_schluessel(self):
        self.assertGreaterEqual(len(self.daten["schluessel"]), 60)

    def test_jeder_schluessel_hat_beide_sprachen(self):
        for schluessel, eintrag in self.daten["schluessel"].items():
            with self.subTest(schluessel=schluessel):
                self.assertIn("de", eintrag)
                self.assertIn("en", eintrag)

    def test_pluralformen_vorhanden(self):
        plural = [s for s, e in self.daten["schluessel"].items() if "zaehlt" in e]
        self.assertGreaterEqual(len(plural), 10, "Zu wenige Schluessel mit Pluralformen.")
        for schluessel in plural:
            eintrag = self.daten["schluessel"][schluessel]
            for sprache in ("de", "en"):
                with self.subTest(schluessel=schluessel, sprache=sprache):
                    self.assertIsInstance(eintrag[sprache], dict)
                    self.assertIn("one", eintrag[sprache])
                    self.assertIn("other", eintrag[sprache])

    def test_platzhalter_vorhanden(self):
        mit = [s for s, e in self.daten["schluessel"].items()
               if any("{" in t for t in _alle_texte(e, self.daten["sprachen"]))]
        self.assertGreaterEqual(len(mit), 20, "Zu wenige Schluessel mit Platzhaltern.")

    def test_alle_pflichtbildschirme_belegt(self):
        belegt = {e.get("bildschirm") for e in self.daten["schluessel"].values()}
        for bildschirm in PFLICHT_BILDSCHIRME:
            with self.subTest(bildschirm=bildschirm):
                self.assertIn(bildschirm, belegt)

    def test_keine_waehrungszeichen_in_texten(self):
        for schluessel, eintrag in self.daten["schluessel"].items():
            for text in _alle_texte(eintrag, self.daten["sprachen"]):
                with self.subTest(schluessel=schluessel):
                    self.assertNotIn("€", text)
                    self.assertNotIn("$", text)

    def test_waehrungszeichen_steht_im_formatblock(self):
        """Das Symbol muss irgendwo stehen - naemlich genau dort."""
        self.assertIn("€", self.daten["formate"]["de"]["waehrungsformat"])
        self.assertIn("€", self.daten["formate"]["en"]["waehrungsformat"])

    def test_schluessel_ohne_umlaute(self):
        for schluessel in self.daten["schluessel"]:
            with self.subTest(schluessel=schluessel):
                self.assertTrue(all(c in "abcdefghijklmnopqrstuvwxyz0123456789_." for c in schluessel),
                                f"{schluessel} enthaelt unerlaubte Zeichen.")

    def test_deutsche_texte_tragen_umlaute(self):
        """Gegenprobe: die Schluessel sind ASCII, die Texte duerfen es nicht sein."""
        alle = "".join(t for e in self.daten["schluessel"].values()
                       for t in _alle_texte(e, ["de"]))
        self.assertTrue(any(c in alle for c in "äöüÄÖÜß"),
                        "Die deutschen Texte sollen echte Umlaute tragen, nicht ae/oe/ue.")


def _alle_texte(eintrag, sprachen):
    texte = []
    for sprache in sprachen:
        wert = eintrag.get(sprache)
        if isinstance(wert, str):
            texte.append(wert)
        elif isinstance(wert, dict):
            texte.extend(t for t in wert.values() if isinstance(t, str))
    return texte


class TestAbsichtlicheFehler(unittest.TestCase):
    """Beschaedigte Kopien der Beispieldatei. Jede muss gefunden werden."""

    @classmethod
    def setUpClass(cls):
        cls.vorlage = lade_ui_texte(BEISPIEL)

    def kopie(self) -> dict:
        return copy.deepcopy(self.vorlage)

    # --- P1 Aufbau ----------------------------------------------------------

    def test_fehlendes_pflichtfeld(self):
        d = self.kopie()
        del d["formate"]
        self.assertTrue(_hat(_fehler(d), "'formate'", "fehlt"))

    def test_fehlende_sprache_englisch(self):
        d = self.kopie()
        d["sprachen"] = ["de"]
        self.assertTrue(_hat(_fehler(d), "'en'", "fehlt in 'sprachen'"))

    def test_falscher_formatname(self):
        d = self.kopie()
        d["format"] = "irgendwas_v9"
        self.assertTrue(_hat(_fehler(d), "Format ist"))

    def test_waehrungsformat_ohne_platzhalter(self):
        d = self.kopie()
        d["formate"]["de"]["waehrungsformat"] = "EUR"
        self.assertTrue(_hat(_fehler(d), "waehrungsformat", "{betrag}"))

    def test_pluralform_fehlt_im_formatblock(self):
        d = self.kopie()
        d["formate"]["en"]["pluralformen"] = ["other"]
        self.assertTrue(_hat(_fehler(d), "pluralformen", "'one'"))

    def test_leerer_schluesselblock(self):
        d = self.kopie()
        d["schluessel"] = {}
        self.assertTrue(_hat(_fehler(d), "'schluessel' ist leer"))

    # --- P2 Doppelte Schluessel --------------------------------------------

    def test_doppelter_schluessel_in_der_rohdatei(self):
        rohtext = ('{"format": "autohaus_ui_texte_v1", "schluessel": {'
                   '"hof.kasse.beschriftung": {"de": "Kasse", "en": "Cash"},'
                   '"hof.kasse.beschriftung": {"de": "Kassenstand", "en": "Balance"}}}')
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "doppelt.json")
            with open(pfad, "w", encoding="utf-8") as f:
                f.write(rohtext)
            with self.assertRaises(UiTexteFehler) as fall:
                lade_ui_texte(pfad)
            self.assertIn("Doppelter Schluessel", str(fall.exception))

    def test_kaputtes_json(self):
        with tempfile.TemporaryDirectory() as ordner:
            pfad = os.path.join(ordner, "kaputt.json")
            with open(pfad, "w", encoding="utf-8") as f:
                f.write("{ nicht wirklich json ")
            with self.assertRaises(UiTexteFehler):
                lade_ui_texte(pfad)

    def test_fehlende_datei(self):
        with self.assertRaises(UiTexteFehler):
            lade_ui_texte(os.path.join(BASIS, "daten", "gibt_es_nicht.json"))

    def test_hauptprogramm_meldet_zwei_bei_fehlender_datei(self):
        with contextlib.redirect_stderr(io.StringIO()):
            ergebnis = main(["--datei", "/nicht/vorhanden.json", "--kurz"])
        self.assertEqual(ergebnis, 2)

    # --- P3 Vollstaendigkeit ------------------------------------------------

    def test_englisch_fehlt_bei_einem_schluessel(self):
        d = self.kopie()
        del d["schluessel"]["hof.kasse.beschriftung"]["en"]
        self.assertTrue(_hat(_fehler(d), "hof.kasse.beschriftung", "Sprache(n) fehlen: en"))

    # --- P4 Schluesselkonvention -------------------------------------------

    def test_schluessel_mit_zwei_teilen(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse"] = {"de": "Kasse", "en": "Cash", "bildschirm": "hof"}
        self.assertTrue(_hat(_fehler(d), "'hof.kasse'", "genau drei Teilen"))

    def test_schluessel_mit_grossbuchstaben(self):
        d = self.kopie()
        d["schluessel"]["Hof.kasse.beschriftung"] = {"de": "Kasse", "en": "Cash", "bildschirm": "hof"}
        self.assertTrue(_hat(_fehler(d), "Hof.kasse.beschriftung", "Konvention"))

    def test_schluessel_mit_umlaut(self):
        d = self.kopie()
        d["schluessel"]["hof.stellplätze.beschriftung"] = {"de": "Plätze", "en": "Spaces",
                                                           "bildschirm": "hof"}
        self.assertTrue(_hat(_fehler(d), "Konvention"))

    def test_unbekannter_bereich(self):
        d = self.kopie()
        d["schluessel"]["garage.kasse.beschriftung"] = {"de": "Kasse", "en": "Cash",
                                                        "bildschirm": "hof"}
        self.assertTrue(_hat(_fehler(d), "'garage'", "'bereiche'"))

    def test_unbekanntes_feld(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.ueberschrift"] = {"de": "Kasse", "en": "Cash",
                                                     "bildschirm": "hof"}
        self.assertTrue(_hat(_fehler(d), "'ueberschrift'", "'felder'"))

    def test_unbekannter_bildschirm(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["bildschirm"] = "keller"
        self.assertTrue(_hat(_fehler(d), "'keller'", "'bildschirme'"))

    def test_fragment_namensteil(self):
        d = self.kopie()
        d["schluessel"]["abschluss.satzanfang.zeile"] = {"de": "Heute wurden", "en": "Today were",
                                                         "bildschirm": "abschluss"}
        self.assertTrue(_hat(_fehler(d), "satzanfang"))

    # --- P5 Platzhalter -----------------------------------------------------

    def test_platzhalter_fehlt_in_englisch(self):
        d = self.kopie()
        d["schluessel"]["wiedereinstieg.wartet.zeile"]["en"] = "Someone is waiting for an answer."
        self.assertTrue(_hat(_fehler(d), "Platzhalter stimmen zwischen de und en nicht ueberein"))

    def test_zusaetzlicher_platzhalter_in_englisch(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["en"] = "Cash {betrag}"
        self.assertTrue(_hat(_fehler(d), "nicht ueberein"))

    def test_nummerierter_platzhalter(self):
        d = self.kopie()
        d["schluessel"]["tagebuch.verkauf.zeile"]["de"] = "Tag {0}: Fahrzeug verkauft."
        d["schluessel"]["tagebuch.verkauf.zeile"]["en"] = "Day {0}: vehicle sold."
        self.assertTrue(_hat(_fehler(d), "nummeriert"))

    def test_offene_klammer(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["de"] = "Kasse {betrag"
        self.assertTrue(_hat(_fehler(d), "Klammern"))

    def test_platzhalter_mit_grossbuchstaben(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["de"] = "Kasse {Betrag}"
        d["schluessel"]["hof.kasse.beschriftung"]["en"] = "Cash {Betrag}"
        self.assertTrue(_hat(_fehler(d), "kein gueltiger"))

    def test_platzhalter_weicht_zwischen_pluralformen_ab(self):
        d = self.kopie()
        d["schluessel"]["hof.standzeit.warnung"]["de"]["other"] = (
            "{anzahl} Fahrzeuge stehen zu lange")
        self.assertTrue(_hat(_fehler(d), "weichen von"))

    # --- P6 Pluralformen ----------------------------------------------------

    def test_pluralform_other_fehlt(self):
        d = self.kopie()
        del d["schluessel"]["hof.bestand.zeile"]["de"]["other"]
        self.assertTrue(_hat(_fehler(d), "hof.bestand.zeile", "fehlt die Pluralform 'other'"))

    def test_plural_ohne_zaehlt(self):
        d = self.kopie()
        del d["schluessel"]["hof.bestand.zeile"]["zaehlt"]
        self.assertTrue(_hat(_fehler(d), "'zaehlt' nennt keinen Zaehlplatzhalter"))

    def test_zaehlt_ohne_pluralformen(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["zaehlt"] = "anzahl"
        self.assertTrue(_hat(_fehler(d), "nur einen Text statt Pluralformen"))

    def test_zaehlplatzhalter_fehlt_in_einer_form(self):
        d = self.kopie()
        d["schluessel"]["hof.bestand.zeile"]["de"]["one"] = "Ein Fahrzeug im Bestand"
        fehler = _fehler(d)
        self.assertTrue(_hat(fehler, "Zaehlplatzhalter") or _hat(fehler, "weichen von"))

    def test_unbekannte_pluralform(self):
        d = self.kopie()
        d["schluessel"]["hof.bestand.zeile"]["de"]["viele"] = "{anzahl} Fahrzeuge"
        self.assertTrue(_hat(_fehler(d), "unbekannte", "'viele'"))

    def test_zaehlt_nennt_unbenutzten_platzhalter(self):
        d = self.kopie()
        d["schluessel"]["hof.bestand.zeile"]["zaehlt"] = "menge"
        self.assertTrue(_hat(_fehler(d), "'zaehlt' nennt 'menge'"))

    # --- P7 Satzfragmente ---------------------------------------------------

    def test_leerzeichen_am_rand(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["de"] = "Kasse "
        self.assertTrue(_hat(_fehler(d), "Leerzeichen am Rand"))

    def test_beginn_mit_bindewort(self):
        d = self.kopie()
        d["schluessel"]["abschluss.ursache.zeile"]["de"] = "und weil {ursache}"
        d["schluessel"]["abschluss.ursache.zeile"]["en"] = "and because {ursache}"
        fehler = _fehler(d)
        self.assertTrue(_hat(fehler, "beginnt mit dem Bindewort 'und'"))
        self.assertTrue(_hat(fehler, "beginnt mit dem Bindewort 'and'"))

    def test_ende_mit_bindewort(self):
        d = self.kopie()
        d["schluessel"]["abschluss.rohertrag.beschriftung"]["de"] = "Rohertrag und"
        self.assertTrue(_hat(_fehler(d), "endet mit dem Bindewort 'und'"))

    def test_ende_mit_verbindungszeichen(self):
        d = self.kopie()
        d["schluessel"]["abschluss.rohertrag.beschriftung"]["de"] = "Rohertrag,"
        self.assertTrue(_hat(_fehler(d), "Verbindungszeichen"))

    def test_nur_platzhalter_als_wert(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["de"] = "{betrag}"
        d["schluessel"]["hof.kasse.beschriftung"]["en"] = "{betrag}"
        self.assertTrue(_hat(_fehler(d), "nur aus Platzhaltern"))

    def test_leerer_text(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["de"] = ""
        self.assertTrue(_hat(_fehler(d), "Text ist leer"))

    def test_text_ist_keine_zeichenkette(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["de"] = 42
        self.assertTrue(_hat(_fehler(d), "Text oder ein Objekt"))

    # --- P8 Zahl- und Waehrungszeichen -------------------------------------

    def test_waehrungszeichen_im_text(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["de"] = "Kasse in €"
        self.assertTrue(_hat(_fehler(d), "Waehrungszeichen"))

    def test_dollarzeichen_im_text(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["en"] = "Cash in $"
        self.assertTrue(_hat(_fehler(d), "Waehrungszeichen"))

    # --- Warnungen ----------------------------------------------------------

    def test_warnung_bei_gleichem_text(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["en"] = "Kasse"
        warnungen = _warnungen(d)
        self.assertTrue(_hat(warnungen, "Deutsch und Englisch sind gleich"))
        self.assertEqual(_fehler(d), [], "Gleicher Text ist eine Warnung, kein Fehler.")

    def test_gleich_ok_unterdrueckt_die_warnung(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["en"] = "Kasse"
        d["schluessel"]["hof.kasse.beschriftung"]["gleich_ok"] = True
        self.assertFalse(_hat(_warnungen(d), "hof.kasse.beschriftung",
                              "Deutsch und Englisch sind gleich"))

    def test_warnung_ohne_zusammenhang(self):
        d = self.kopie()
        d["schluessel"]["hof.notiz.hinweis"] = {"de": "Eine Notiz.", "en": "A note."}
        self.assertTrue(_hat(_warnungen(d), "hof.notiz.hinweis", "bildschirm"))

    def test_warnung_bei_langem_text(self):
        d = self.kopie()
        d["schluessel"]["hilfe.rohertrag.erklaerung"]["de"] = "Sehr langer Hilfetext. " * 20
        self.assertTrue(_hat(_warnungen(d), "Zeichen lang"))

    def test_warnung_bei_verhaeltniswort_am_ende(self):
        d = self.kopie()
        d["schluessel"]["hof.kasse.beschriftung"]["en"] = "Cash we are waiting for"
        self.assertTrue(_hat(_warnungen(d), "endet mit 'for'"))
        self.assertEqual(_fehler(d), [])


class TestHilfsfunktionen(unittest.TestCase):
    def test_platzhalter_findet_namen(self):
        self.assertEqual(platzhalter("Noch {anzahl} Verkäufe bis {ziel}"), {"anzahl", "ziel"})

    def test_platzhalter_ohne_treffer(self):
        self.assertEqual(platzhalter("Kasse"), set())

    def test_beispiel_ist_utf8_mit_lf(self):
        with open(BEISPIEL, "rb") as f:
            rohdaten = f.read()
        rohdaten.decode("utf-8")  # wirft bei falscher Kodierung
        self.assertNotIn(b"\r", rohdaten, "Die Datei muss LF-Zeilenenden haben.")

    def test_beispiel_ist_stabil_formatiert(self):
        """Neu geschriebenes JSON muss sich wieder einlesen lassen."""
        daten = lade_ui_texte(BEISPIEL)
        wieder = json.loads(json.dumps(daten, ensure_ascii=False))
        self.assertEqual(wieder["schluessel"].keys(), daten["schluessel"].keys())


if __name__ == "__main__":
    unittest.main(verbosity=2)
