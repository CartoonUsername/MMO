#!/usr/bin/env python3
"""Tests fuer den Textmodus (tools/spiele_text.py, ap_textmodus)."""
from __future__ import annotations

import io
import json
import os
import sys
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import spiel_ref as S  # noqa: E402
import spiele_text as T  # noqa: E402
from drehbuch_leser import DrehbuchLeser  # noqa: E402

SKRIPT = """1
1
1
1
1
1
szene
1
1
1
1
hilfe
angebote
bestand
pruefen f1
inserieren f1
inserieren f2
inserieren f3
zaubern
tag 3
kunde v2
bedarf
zeigen
forderung
annehmen
abschluss
lage
ende
"""


def _lauf(seed="probe-2", skript=SKRIPT):
    aus, auf = io.StringIO(), io.StringIO()
    spiel = T.Textspiel(seed, aus=aus, aufzeichnung=auf)
    spiel.spiele(io.StringIO(skript))
    return spiel, aus.getvalue(), auf.getvalue()


class Textmodus(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.spiel, cls.text, cls.aufzeichnung = _lauf()

    def test_prolog_und_befehle_erscheinen(self):
        self.assertIn("Elfi:", self.text, "der Prolog wird gelesen")
        self.assertIn("Befehle (Kennungen", self.text)
        self.assertIn("Inseriert fuer", self.text)
        self.assertIn("? (hilfe)", self.text, "unbekannter Befehl wird gemeldet, nicht ausgefuehrt")
        self.assertIn("Ende an Tag", self.text)

    def test_gespraech_fuehrt_zum_handschlag(self):
        self.assertIn("Handschlag: verkauft fuer", self.text)
        self.assertEqual(len(self.spiel.spiel.verkauft), 1)

    def test_aufzeichnung_spielt_identisch_nach(self):
        """Der Textmodus rechnet nichts selbst: die mitgeschriebenen Befehle ergeben denselben Spielstand."""
        nach = S.Spiel("probe-2", self.spiel.spiel.modell, self.spiel.kanon_roh, dict(T.SPIELMODUS),
                       self.spiel.quests, self.spiel.spiel.verhandlung)
        for zeile in self.aufzeichnung.splitlines():
            e = json.loads(zeile)
            while nach.markttag < e["markttag"]:
                nach.schritt()
            self.assertEqual(nach.befehl(e["befehl"])["ok"], e["ok"], e)
        while nach.markttag < self.spiel.spiel.markttag:
            nach.schritt()
        self.assertEqual(nach.protokoll.pruefsumme(), self.spiel.spiel.protokoll.pruefsumme())

    def test_eingabeende_beendet_sauber(self):
        _, text, _ = _lauf("probe-2", "lage\n")
        self.assertIn("Ende an Tag 1", text)


class Leser(unittest.TestCase):
    """Der Python-Leser liest wie godot/skripte/drehbuch_leser.gd (gleiche Faelle wie test_drehbuch.gd)."""

    def setUp(self):
        self.drehbuch = json.load(open(os.path.join(T.KERN, "drehbuch.json"), encoding="utf-8"))

    def test_variante_folgt_der_entscheidung(self):
        for wahl, satz in (("hoeflich_ablehnen", "Sie haben höflich abgelehnt. Das merke ich mir."),
                           ("nicht_antworten", "Sie haben nicht geantwortet. Das ist auch eine Antwort.")):
            leser = DrehbuchLeser(self.drehbuch, "de", {"akt_1.nordkranz_brief": wahl})
            leser.starte("s3_preiskampf")
            texte = []
            while (s := leser.naechstes()):
                if s["art"] == "wahl":
                    leser.waehle(0)
                elif s["art"] == "rede":
                    texte.append(s["text"])
            self.assertIn(satz, texte)

    def test_entscheidung_meldet_ihre_option(self):
        leser = DrehbuchLeser(self.drehbuch)
        leser.starte("s2_wagen_vier")
        while (s := leser.naechstes()):
            if s["art"] == "wahl":
                self.assertEqual(leser.waehle(0), {"auftrag": "akt_2", "entscheidung": "wagen_vier", "wahl": "offenlegen"})
                return
        self.fail("keine Wahl")

    def test_platzhalter(self):
        leser = DrehbuchLeser(self.drehbuch)
        leser.werte = {"rohertrag_woche": "2.700 €"}
        self.assertEqual(leser.ersetze("Du hast {rohertrag_woche} Rohertrag, {unbekannt}."), "Du hast 2.700 € Rohertrag, –.")


if __name__ == "__main__":
    unittest.main()


class Kurzfassung(unittest.TestCase):
    """AP19: im Spiel Szenen ohne Regie, Ort nur als Name, Reden in Haeppchen (wie drehbuch_leser.gd)."""

    def test_wie_godot(self):
        import drehbuch_leser as L
        d = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "drehbuch.json"), encoding="utf-8"))
        self.assertEqual(L.haeppchen("Eins. Zwei ist länger als eins! Drei? " + "x" * 140 + ".", 40),
                         ["Eins. Zwei ist länger als eins! Drei?", "x" * 140 + "."])
        lang, kurz = DrehbuchLeser(d), DrehbuchLeser(d)
        kurz.kurz = True
        n_lang = n_kurz = 0
        for s in d["hauptgeschichte"]:
            for leser, kurzfassung in ((lang, False), (kurz, True)):
                leser.starte(s["id"])
                for _ in range(500):
                    x = leser.naechstes()
                    if not x:
                        break
                    if x["art"] == "wahl":
                        leser.waehle(0)
                        continue
                    if kurzfassung:
                        self.assertNotEqual(x["art"], "regie")
                        if x["art"] == "rede":
                            self.assertTrue(len(x["text"]) <= L.HAEPPCHEN or len(L.haeppchen(x["text"])) == 1)
                        n_kurz += len(x.get("text", ""))
                    else:
                        n_lang += len(x.get("text", ""))
        self.assertLess(n_kurz * 100, n_lang * 75)


class NamenImDrehbuch(unittest.TestCase):
    """AP23: die Spielfigur wird mit Namen angesprochen; ohne Figur faellt die Anrede sauber weg."""

    def test_ersetzen_und_wegfallen(self):
        d = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "drehbuch.json"), encoding="utf-8"))
        leser = DrehbuchLeser(d)
        self.assertEqual(leser.ersetze("Na endlich, {vorname}. Das Tor."), "Na endlich. Das Tor.")
        self.assertEqual(leser.ersetze("Oh. Morgen, {name_sie}. Ich bin Jonas."), "Oh. Morgen. Ich bin Jonas.")
        leser.werte = {"vorname": "Ada", "name_sie": "Frau Dornegg"}
        self.assertEqual(leser.ersetze("Na endlich, {vorname}."), "Na endlich, Ada.")
        leser.starte("p_tor")
        texte = []
        for _ in range(30):
            x = leser.naechstes()
            if not x:
                break
            if x["art"] == "wahl":
                leser.waehle(0)
            else:
                texte.append(x.get("text", ""))
        self.assertTrue(any("Na endlich, Ada." in t for t in texte))

    def test_textmodus_figur(self):
        spiel, text, _ = _lauf("probe-2", "1\n1\nszene\n1\n1\n1\n1\nfigur Ada Probe frau verkauf\nende\n")
        self.assertIn("Du bist Ada Probe", text)
        self.assertEqual(spiel.namen()["name_sie"], "Frau Probe")
        self.assertEqual(spiel.namen()["anrede_brief"], "Sehr geehrte Frau Probe")

    def test_textmodus_zweige(self):
        spiel, text, _ = _lauf("probe-2", "1\n1\nszene\n1\n1\n1\n1\nzweige\nzweig grauthal\numstellen f1 seegrund\nende\n")
        self.assertIn("zweigbetrieb_grauthal: rang_zu_niedrig", text)  # Zweigbetriebe erst ab Spezialist (AP35)
        self.assertEqual(spiel.spiel.zweig["im_bau"], [])

    def test_textmodus_personal(self):
        spiel, text, _ = _lauf("probe-2", "1\n1\nszene\n1\n1\n1\n1\nausschreiben verkaeufer\npersonal\neinstellen b1\npersonal\nende\n")
        self.assertIn("Geht nicht: rang zu niedrig", text)  # Festanstellung erst ab Kleinhaendler (AP35)
        self.assertEqual(len(spiel.spiel.stellen("verkaeufer")), 0)

    def test_textmodus_verkauf(self):
        spiel, text, _ = _lauf("probe-2", "1\n1\nszene\n1\n1\n1\n1\nzusatz garantie an\nverkauf\nende\n")
        self.assertIn("Verkaufsangebot geaendert", text)
        self.assertEqual(spiel.spiel.verkaufsplus["produkte"], ["garantie"])
