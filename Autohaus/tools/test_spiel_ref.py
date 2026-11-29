#!/usr/bin/env python3
"""Tests fuer die Handelskette der Python-Referenz (tools/spiel_ref.py)."""
from __future__ import annotations

import json
import os
import sys
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import preissim as P  # noqa: E402
import spiel_ref as S  # noqa: E402

MODELL = P.lade_modell()
KANON = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "kanon.json"), encoding="utf-8"))


class Befehle(unittest.TestCase):

    def setUp(self):
        self.spiel = S.Spiel("test", MODELL, KANON)

    def test_drei_angebote_am_start(self):
        self.assertEqual(len(self.spiel.angebote), 3)
        self.assertEqual([e["id"] for e in self.spiel.protokoll.ereignisse], ["inserat_gesichtet"] * 3)

    def test_ablehnungen_aendern_nichts(self):
        a = self.spiel.angebote[0]
        vorher = (self.spiel.kasse_cent, len(self.spiel.protokoll.ereignisse))
        for b, grund in (({"art": "zaubern"}, "unbekannter_befehl"),
                         ({"art": "kaufen", "angebot": "a999", "preis_cent": 1}, "angebot_unbekannt"),
                         ({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"] - 1},
                          "preis_zu_niedrig"),
                         ({"art": "kaufen", "angebot": a["id"], "preis_cent": 10 ** 12}, "liquiditaet"),
                         ({"art": "reparieren", "fahrzeug": "f1", "bauteil": "motor"}, "fahrzeug_unbekannt")):
            r = self.spiel.befehl(b)
            self.assertEqual((r["ok"], r["grund"]), (False, grund), b)
        self.assertEqual((self.spiel.kasse_cent, len(self.spiel.protokoll.ereignisse)), vorher)

    def test_kauf_reparatur_inserat(self):
        a = self.spiel.angebote[0]
        r = self.spiel.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        self.assertTrue(r["ok"])
        self.assertEqual(self.spiel.kasse_cent, S.KONFIG["startkasse_cent"] - a["forderung_cent"])
        self.assertEqual(r["ereignisse"][-1]["id"], "fahrzeug_gekauft")
        p = self.spiel.bestand[0]
        p["fahrzeug"]["zustand"]["bremsen"] = 4
        r = self.spiel.befehl({"art": "reparieren", "fahrzeug": p["id"], "bauteil": "bremsen"})
        self.assertTrue(r["ok"])
        doppelt = self.spiel.befehl({"art": "reparieren", "fahrzeug": p["id"], "bauteil": "bremsen"})
        self.assertEqual(doppelt["grund"], "schon_beauftragt")
        for _ in range(30):
            self.spiel.schritt()
        self.assertEqual(p["fahrzeug"]["zustand"]["bremsen"], MODELL["reparatur"]["zielstufe_nach_reparatur"])
        self.assertTrue(self.spiel.befehl({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": 100000})["ok"])


class Kette(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.spiel, cls.aufzeichnung = S.spiele_bot("kette", 7 * 30, MODELL, KANON)

    def test_geld_bleibt_erhalten(self):
        """Kasse = Start - Einkaeufe - Reparaturen - Standkosten + Erloese - Steuer - Ruecklage."""
        s = self.spiel
        alle = s.verkauft + [dict(p, vk_cent=0, steuer_cent=0, ruecklage_cent=0) for p in s.bestand]
        erwartet = (S.KONFIG["startkasse_cent"]
                    - sum(x["ek_cent"] + x["reparatur_cent"] + x["standkosten_cent"] for x in alle)
                    + sum(x["vk_cent"] - x["steuer_cent"] - x["ruecklage_cent"] for x in alle))
        self.assertEqual(s.kasse_cent, erwartet)

    def test_kasse_nie_negativ_und_verkaeufe_vorhanden(self):
        tage = [e for e in self.spiel.protokoll.ereignisse if e["id"] == "tag_abgeschlossen"]
        self.assertEqual(len(tage), 30)
        self.assertTrue(all(e["parameter"]["liquiditaet_eur"] >= 0 for e in tage),
                        "der Bot haelt eine Reserve und darf nicht ins Minus")
        self.assertGreater(len(self.spiel.verkauft), 5)

    def test_liquiditaetswarnung_bei_knapper_kasse(self):
        s = S.Spiel("knapp", MODELL, KANON, {"startkasse_cent": 0})
        a = s.angebote[0]
        s.kasse_cent = a["forderung_cent"]
        self.assertTrue(s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})["ok"])
        for _ in range(7):
            s.schritt()
        w = [e for e in s.protokoll.ereignisse if e["id"] == "liquiditaetswarnung"]
        self.assertEqual(len(w), 1)
        self.assertLess(w[0]["parameter"]["liquiditaet_eur"], 0, "Kontokorrent: Standkosten laufen weiter")
        self.assertEqual(w[0]["parameter"]["tage_bis_zahlungsunfaehigkeit"], 0)

    def test_steuer_ist_19_119_der_marge(self):
        for v in self.spiel.verkauft:
            marge = v["vk_cent"] - v["ek_cent"]
            self.assertLessEqual(abs(v["steuer_cent"] - max(0, marge) * 19 / 119), 1, v)

    def test_gleicher_seed_gleiches_protokoll(self):
        zweit, _ = S.spiele_bot("kette", 7 * 30, MODELL, KANON)
        self.assertEqual(zweit.protokoll.pruefsumme(), self.spiel.protokoll.pruefsumme())
        anderer, _ = S.spiele_bot("andere", 7 * 30, MODELL, KANON)
        self.assertNotEqual(anderer.protokoll.pruefsumme(), self.spiel.protokoll.pruefsumme())

    def test_aufzeichnung_spielt_identisch_nach(self):
        """Replay: nur die Befehle, kein Bot - gleiches Ende."""
        nach = S.Spiel("kette", MODELL, KANON)
        for e in self.aufzeichnung:
            while nach.markttag < e["markttag"]:
                nach.schritt()
            self.assertEqual(nach.befehl(e["befehl"])["ok"], e["ok"])
        while nach.markttag < 7 * 30:
            nach.schritt()
        self.assertEqual(nach.protokoll.pruefsumme(), self.spiel.protokoll.pruefsumme())

    def test_reihenfolge_im_schritt(self):
        ids = [e["id"] for e in self.spiel.protokoll.ereignisse if e["markttag"] == 14]
        erst = ids.index("marktzeit_fortgeschritten")
        self.assertEqual(ids[erst - 1], "tag_abgeschlossen")
        self.assertLess(erst, ids.index("inserat_gesichtet"))


if __name__ == "__main__":
    unittest.main()


KANON_KERN = json.load(open(os.path.join(os.path.dirname(HIER), "godot", "daten", "kern", "kanon.json"), encoding="utf-8"))
QUESTS = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "quests.json"), encoding="utf-8"))
DREHBUCH = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "drehbuch.json"), encoding="utf-8"))


class Geschichte(unittest.TestCase):
    """Die Geschichte im Kern: Szenen faellig, Entscheidungen, Kapitel nach quests.json (K4)."""

    def test_hof_mit_vier_geerbten_fahrzeugen(self):
        s = S.Spiel("g", MODELL, KANON_KERN, quests=QUESTS)
        self.assertEqual(s.protokoll.ereignisse[0]["id"], "hof_uebernommen")
        self.assertEqual(sorted(p["geerbt"] for p in s.bestand), ["wagen_1", "wagen_2", "wagen_3", "wagen_4"])
        self.assertEqual(s.kapitel, {1: {"begonnen": 1, "abgeschlossen": None}})
        self.assertEqual(s.faellige_szenen(), ["p_tor", "s1_uebergabe", "p_jonas", "p_buero"])

    def test_faellige_szenen_aendern_nichts(self):
        s = S.Spiel("g", MODELL, KANON_KERN, quests=QUESTS)
        vorher = s.protokoll.pruefsumme()
        s.faellige_szenen()
        s.faellige_szenen()
        self.assertEqual(s.protokoll.pruefsumme(), vorher)

    def test_entscheidungen_werden_geprueft(self):
        s = S.Spiel("g", MODELL, KANON_KERN, quests=QUESTS)
        self.assertEqual(s.befehl({"art": "entscheiden", "auftrag": "akt_1", "entscheidung": "nordkranz_brief",
                                   "wahl": "zaubern"})["grund"], "option_unbekannt")
        b = {"art": "entscheiden", "auftrag": "akt_1", "entscheidung": "nordkranz_brief", "wahl": "nicht_antworten"}
        self.assertTrue(s.befehl(b)["ok"])
        self.assertEqual(s.befehl(b)["grund"], "schon_entschieden")
        self.assertEqual(s.entscheidungen["akt_1.nordkranz_brief"], "nicht_antworten")

    def test_offenlegen_senkt_den_wert_von_wagen_4(self):
        offen = S.Spiel("g", MODELL, KANON_KERN, quests=QUESTS)
        still = S.Spiel("g", MODELL, KANON_KERN, quests=QUESTS)
        offen.befehl({"art": "entscheiden", "auftrag": "akt_2", "entscheidung": "wagen_vier", "wahl": "offenlegen"})
        still.befehl({"art": "entscheiden", "auftrag": "akt_2", "entscheidung": "wagen_vier", "wahl": "verschweigen"})
        wert = lambda sp: S.P.marktwert(sp._fahrzeug(sp._geerbt("wagen_4")["fahrzeug"]), sp._tag(), sp.markt,  # noqa: E731
                                        modell=sp.modell, kanon=sp.kanon)["marktwert_eur"]
        self.assertLess(wert(offen), wert(still), "ein offengelegter Unfall kostet Preis (K1)")
        self.assertEqual(still.taeuschungen, 1)

    def test_altlast_braucht_papiere_und_gutachten(self):
        s = S.Spiel("g", MODELL, KANON_KERN, quests=QUESTS)
        f4 = s._geerbt("wagen_4")["id"]
        s.befehl({"art": "papiere_pruefen", "fahrzeug": f4})
        self.assertNotIn("altlast_entdeckt", [e["id"] for e in s.protokoll.ereignisse])
        s.befehl({"art": "gutachten", "fahrzeug": f4})
        for _ in range(7):
            s.schritt()
        ids = [e["id"] for e in s.protokoll.ereignisse]
        self.assertIn("historienluecke_gefunden", ids)
        self.assertIn("altlast_entdeckt", ids)

    def test_bot_spielt_drei_kapitel(self):
        s, _ = S.spiele_bot("story-test", 7 * 30, MODELL, KANON_KERN, QUESTS, DREHBUCH)
        self.assertIsNotNone(s.kapitel[3]["abgeschlossen"], "Kapitel 3 abgeschlossen")
        self.assertIn(4, s.kapitel)
        self.assertEqual(s.entscheidungen["teichmann"], "anerkennen")
        self.assertEqual(s.befehl({"art": "szene_gesehen", "szene": "p_tor"})["grund"], "schon_gesehen")
