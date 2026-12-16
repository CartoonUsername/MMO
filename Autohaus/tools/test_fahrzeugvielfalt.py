#!/usr/bin/env python3
"""AP115 Fahrzeugvielfalt: fuenf Segmente bis zum Hypercar und zwei Marken hinter dem Schalter fahrzeugvielfalt.
Ohne Schalter sieht der Regelkern den Kanon und das Preismodell wie vor AP115, mit Schalter die 15 Segmente und
10 Marken, den neuen Segmentmix und die Preisklassen ueber 120.000 EUR."""
from __future__ import annotations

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
NEU = {"supersportler", "hypercar", "luxuslimousine", "pickup", "grossraumvan"}
ALT = {"kleinstwagen", "kleinwagen", "kompaktklasse", "mittelklasse", "obere_mittelklasse", "oberklasse",
       "suv_gelaendewagen", "transporter", "cabrio_roadster", "sportwagen_coupe"}
AN = dict(S.SPIELMODUS_V26, startkasse_cent=10_000_000)
AUS = dict(S.SPIELMODUS_V25, startkasse_cent=10_000_000)


def angebote(spiel: S.Spiel, tage: int) -> list[dict]:
    gesehen: dict[str, dict] = {}
    for tag in range(tage):
        for a in spiel.angebote:
            gesehen.setdefault(a["id"], a["fahrzeug"])
        while spiel.markttag < (tag + 1) * spiel.faktor:
            spiel.schritt()
    return list(gesehen.values())


class Kanonsicht(unittest.TestCase):

    def test_ohne_schalter_wie_vor_ap115(self):
        sicht = S.kanon_sicht(KANON, AUS)
        self.assertEqual(set(sicht["segmente"]), ALT)
        self.assertEqual(len(sicht["marken"]), 8)
        self.assertNotIn("morvanti", sicht["marken"])
        # Die Reihenfolge der Marken bestimmt die Marke beim Rueckruf (Index modulo Anzahl): sie bleibt gleich.
        with open(os.path.join(HIER, "..", "daten", "kanon.json"), encoding="utf-8") as f:
            roh = [m["id"] for m in json.load(f)["marken"]]
        self.assertEqual(list(sicht["marken"]), roh)
        for m in sicht["marken"].values():
            self.assertTrue(set(m["segmente"]) <= ALT, m["id"])

    def test_mit_schalter_15_segmente_10_marken(self):
        sicht = S.kanon_sicht(KANON, AN)
        self.assertEqual(set(sicht["segmente"]), ALT | NEU)
        self.assertEqual(len(sicht["marken"]), 10)
        self.assertEqual(sicht["marken"]["morvanti"]["segmente"], ["supersportler", "hypercar"])
        self.assertEqual(sicht["marken"]["halvaren"]["segmente"], ["luxuslimousine"])
        # marken_zusatz: bestehende Marken bauen das neue Segment mit, ihr Kanon-Eintrag bleibt unveraendert.
        self.assertIn("pickup", sicht["marken"]["berghauer"]["segmente"])
        self.assertIn("grossraumvan", sicht["marken"]["vorlander"]["segmente"])
        self.assertNotIn("pickup", next(m for m in KANON["marken"] if m["id"] == "berghauer")["segmente"])
        # Hypercar baut nur Morvanti.
        bauen = [mid for mid, m in sicht["marken"].items() if "hypercar" in m["segmente"]]
        self.assertEqual(bauen, ["morvanti"])

    def test_alte_segmente_behalten_ihre_marken(self):
        """Die neuen Marken bauen nur in neuen Segmenten: die Markenwahl in alten Segmenten bleibt gleich."""
        aus, an = S.kanon_sicht(KANON, AUS), S.kanon_sicht(KANON, AN)
        for seg in ALT:
            self.assertEqual([m for m, d in aus["marken"].items() if seg in d["segmente"]],
                             [m for m, d in an["marken"].items() if seg in d["segmente"]], seg)

    def test_unbekannter_schalter_bleibt_verborgen(self):
        roh = json.loads(json.dumps(KANON))
        roh["segmente"].append(dict(roh["segmente"][0], id="raumschiff", schalter="gibt_es_nicht"))
        roh["marken"].append(dict(roh["marken"][0], id="zukunft", segmente=["raumschiff", "kleinwagen"],
                                  schalter="gibt_es_nicht"))
        roh["marken"][0] = dict(roh["marken"][0], segmente=roh["marken"][0]["segmente"] + ["raumschiff"])
        sicht = S.kanon_sicht(roh, AN)
        self.assertNotIn("raumschiff", sicht["segmente"])
        self.assertNotIn("zukunft", sicht["marken"])
        # Eine sichtbare Marke verliert ein verborgenes Segment aus ihrer Liste, statt auf ein fehlendes zu zeigen.
        self.assertNotIn("raumschiff", sicht["marken"][roh["marken"][0]["id"]]["segmente"])


class Modellsicht(unittest.TestCase):

    def test_ohne_schalter_dasselbe_objekt(self):
        self.assertIs(S.modell_sicht(MODELL, AUS), MODELL)

    def test_mit_schalter_preisklassen_ueber_120000(self):
        sicht = S.modell_sicht(MODELL, AN)
        alt = MODELL["nachfrage"]["preisklassenfaktor_stuetzpunkte"]
        neu = sicht["nachfrage"]["preisklassenfaktor_stuetzpunkte"]
        self.assertEqual(neu[:len(alt)], alt, "bis 120.000 EUR gleich")
        for preis in (5_000, 25_000, 60_000, 120_000):
            self.assertEqual(P._preisklassenfaktor(preis, sicht), P._preisklassenfaktor(preis, MODELL))
        self.assertLess(P._preisklassenfaktor(2_800_000, sicht), P._preisklassenfaktor(300_000, sicht))
        self.assertLess(P._preisklassenfaktor(300_000, sicht), P._preisklassenfaktor(120_000, MODELL))
        self.assertIsNot(sicht["nachfrage"], MODELL["nachfrage"], "das geladene Modell bleibt unveraendert")
        self.assertEqual(MODELL["nachfrage"]["preisklassenfaktor_stuetzpunkte"], alt)

    def test_jedes_neue_segment_hat_seine_tabellen(self):
        """Direkt nachgeschlagene Tabellen (sonst KeyError mitten im Spiel) und Tabellen mit Rueckfallwert."""
        for seg in NEU:
            self.assertIn(seg, MODELL["reparatur"]["segment_teilefaktor"], seg)
            self.assertIn(seg, MODELL["aufbereitung"]["segment_kostenfaktor"], seg)
            self.assertIn(seg, MODELL["nachfrage"]["markttiefe_je_marktmonat"], seg)
            self.assertIn(seg, MODELL["bodenwert"]["nutzwertfaktor"], seg)
            self.assertIn(seg, MODELL["fahrzeugvielfalt"]["segmentgewicht"], seg)
        for marke in ("morvanti", "halvaren"):
            self.assertIn(marke, MODELL["marke"]["preisfaktor"])
        gewichte = {k: v for k, v in MODELL["fahrzeugvielfalt"]["segmentgewicht"].items() if not k.startswith("_")}
        self.assertEqual(set(gewichte), ALT | NEU)
        self.assertEqual({k: gewichte[k] for k in ALT}, P._SEGMENT_GEWICHT, "alte Gewichte unveraendert")
        self.assertLess(gewichte["hypercar"], gewichte["supersportler"])
        self.assertLess(gewichte["supersportler"], gewichte["pickup"])


class Spielmitschalter(unittest.TestCase):

    def test_ohne_schalter_nur_alte_segmente(self):
        f = angebote(S.Spiel("vielfalt-probe", MODELL, KANON, AUS, QUESTS, VD), 40)
        self.assertTrue(f)
        self.assertTrue({x["segment"] for x in f} <= ALT)
        self.assertTrue({x["marke"] for x in f} <= set(S.kanon_sicht(KANON, AUS)["marken"]))

    def test_mit_schalter_kommen_neue_segmente(self):
        f = angebote(S.Spiel("vielfalt-probe", MODELL, KANON, AN, QUESTS, VD), 40)
        self.assertTrue({x["segment"] for x in f} & NEU)
        sicht = S.kanon_sicht(KANON, AN)
        for x in f:
            self.assertIn(x["marke"], sicht["marken"])
            self.assertIn(x["segment"], sicht["marken"][x["marke"]]["segmente"], x)

    def test_hypercar_bewerten_und_schwer_verkaeuflich(self):
        s = S.Spiel("vielfalt-probe", MODELL, KANON, AN, QUESTS, VD)
        hyper = P.erzeuge_angebot("vielfalt-probe", 1, s._tag(), "grauthal_mitte", s.modell, s.kanon,
                                  segment="hypercar")
        self.assertEqual(hyper.marke, "morvanti")
        wert = P.marktwert(hyper, s._tag(), s.markt, modell=s.modell, kanon=s.kanon)["marktwert_eur"]
        self.assertGreater(wert, 300_000)
        p_hyper = P._preisklassenfaktor(wert, s.modell)
        p_ober = P._preisklassenfaktor(100_000, s.modell)
        self.assertLess(p_hyper, p_ober / 2)
        self.assertLess(P._preisklassenfaktor(2_800_000, s.modell), p_ober / 10)

    def test_laden_behaelt_die_sicht(self):
        s = S.Spiel("vielfalt-probe", MODELL, KANON, AN, QUESTS, VD)
        angebote(s, 5)
        stand = json.loads(json.dumps(s.schnappschuss()))
        g = S.Spiel.aus_schnappschuss(stand, MODELL, KANON, QUESTS, VD)
        self.assertEqual(g.modell["nachfrage"]["preisklassenfaktor_stuetzpunkte"],
                         MODELL["fahrzeugvielfalt"]["preisklassenfaktor_stuetzpunkte"])
        self.assertEqual(set(g.kanon["segmente"]), ALT | NEU)
        self.assertEqual(g.schnappschuss(), s.schnappschuss())
        alt = S.Spiel.aus_schnappschuss(json.loads(json.dumps(S.Spiel("x", MODELL, KANON, AUS, QUESTS, VD)
                                                              .schnappschuss())), MODELL, KANON, QUESTS, VD)
        self.assertIs(alt.modell, MODELL)
        self.assertEqual(set(alt.kanon["segmente"]), ALT)

    def test_replay_fahrzeugvielfalt(self):
        with open(os.path.join(R.ZIEL, "fahrzeugvielfalt.json"), encoding="utf-8") as f:
            r = json.load(f)
        vielfalt = r["pruefwerte"]["fahrzeugvielfalt"]
        self.assertTrue(set(vielfalt["segmente"]) & NEU)
        self.assertEqual(len(vielfalt["gekauft"]), 1)
        self.assertIn(vielfalt["gekauft"][0], NEU)


if __name__ == "__main__":
    unittest.main()
