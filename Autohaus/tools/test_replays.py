#!/usr/bin/env python3
"""Pflicht-Replays in Python (04 Abschnitt 12.4): Befehlsliste abspielen, Pruefwerte vergleichen,
Speichern an Spieltag 50 und Laden ergibt dieselbe Pruefsumme wie ohne Unterbrechung."""
from __future__ import annotations

import glob
import json
import os
import sys
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import erzeuge_replays as R  # noqa: E402
import preissim as P  # noqa: E402
import spiel_ref as S  # noqa: E402

MODELL = P.lade_modell()
KANON, QUESTS, VD = R._lade("kanon"), R._lade("quests"), R._lade("verhandlung")
REPLAYS = {os.path.basename(p)[:-5]: json.load(open(p, encoding="utf-8"))
           for p in sorted(glob.glob(os.path.join(R.ZIEL, "*.json")))}


def spiele(r: dict, spiel: S.Spiel | None = None, ab: int = -1) -> S.Spiel:
    """Spielt die Befehle nach Nummer ab+1 (ab = -1: alle)."""
    s = spiel or S.Spiel(r["seed"], MODELL, KANON, r["konfig"], QUESTS, VD)
    for e in r["befehle"][ab + 1:]:
        while s.markttag < e["markttag"]:
            s.schritt()
        if s.befehl(e["befehl"])["ok"] != e["ok"]:
            raise AssertionError(f"Befehl weicht ab: {e}")
    while s.markttag < r["markttage"]:
        s.schritt()
    return s


class Replays(unittest.TestCase):

    def test_pflicht_replays_vorhanden(self):
        # die drei Pflicht-Replays aus M1, die Probefahrt-Woche und die Pruefauftraege (2026-11-30)
        self.assertEqual(sorted(REPLAYS), sorted(["erste_woche", "hundert_tage_bot", "pleite_mit_vorwarnung",
                                                  "probefahrt_woche", "pruefauftraege", "ortsbesuche", "weitere_orte",
                                                  "teilehof_spedition", "marktbeobachtung",
                                                  "tagesuhr", "betrugs_bot", "abende", "diagnose", "zulassung_schrott", "spielfigur", "ausbau", "immobilien", "zweigbetriebe", "mitarbeiter", "verkaufsplus", "inserate", "einkauf", "kundenwerkstatt", "rang", "marke", "saison", "rivalen", "betrug", "nebenquests", "standortbau", "immobilienmarkt", "rekorde", "nebenquest_ereignisse", "mangelhinweise", "sammlungen", "fahrzeugvielfalt", "einkaufsauswahl"]))

    def test_alle_replays_ergeben_ihre_pruefwerte(self):
        for name, r in REPLAYS.items():
            with self.subTest(name):
                soll = {k: v for k, v in r["pruefwerte"].items() if k not in ("berichte", "uhr_minuten", "ruf_kaeufer", "abendberichte", "diagnose", "ausbau", "immobilien", "zweig", "personal", "verkaufsplus", "inserate", "einkauf", "kundenwerkstatt", "rang", "marke", "kalender", "rivalen", "betrug_folgen", "erfolge", "nebenquests", "standortbau", "rekorde", "mangelhinweise", "sammlungen", "fahrzeugvielfalt", "einkaufsauswahl")}
                self.assertEqual(R.pruefwerte(spiele(r)), soll)

    def test_pleite_kommt_mit_vorwarnung(self):
        r = REPLAYS["pleite_mit_vorwarnung"]
        s = spiele(r)
        ids = [e["id"] for e in s.protokoll.ereignisse]
        self.assertLess(ids.index("liquiditaetswarnung"), ids.index("zahlungsunfaehigkeit_eingetreten"))
        self.assertEqual(r["befehle"][-1]["ok"], False, "nach der Pleite nimmt der Kern nichts mehr an")

    def test_speichern_laden_aendert_nichts(self):
        """Neuladen spielt nichts aus (04 Abschnitt 7): Schnappschuss -> JSON -> Laden -> weiter = ohne Pause."""
        r = REPLAYS["hundert_tage_bot"]
        stand = json.loads(json.dumps(r["schnappschuss"]))
        geladen = S.Spiel.aus_schnappschuss(stand, MODELL, KANON, QUESTS, VD)
        self.assertEqual(R.pruefwerte(geladen), r["pruefwerte_schnappschuss"])
        self.assertEqual(geladen.schnappschuss(), r["schnappschuss"], "Laden und wieder Speichern ist verlustfrei")
        self.assertTrue(any(g["status"] == "offen" for g in geladen.gespraeche), "ein Gespraech laeuft gerade")
        weiter = spiele(r, geladen, r["schnappschuss_nach_befehl"])
        self.assertEqual(R.pruefwerte(weiter), r["pruefwerte"])

    def test_dateien_sind_aktuell(self):
        soll = R.erzeuge()
        for name, inhalt in soll.items():
            self.assertEqual(open(os.path.join(R.ZIEL, name), "rb").read(), inhalt, name + " neu erzeugen")


if __name__ == "__main__":
    unittest.main()
