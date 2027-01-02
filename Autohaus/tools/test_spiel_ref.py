#!/usr/bin/env python3
"""Tests fuer die Handelskette der Python-Referenz (tools/spiel_ref.py)."""
from __future__ import annotations

import json
import math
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


class Probefahrt(unittest.TestCase):
    """Probefahrt als Pruefstufe (Inhaberwunsch 2026-11-30, Vorschlag Claude)."""

    def spiel(self, **konfig):
        return S.Spiel("probefahrt", MODELL, KANON_KERN, dict(SPIELMODUS, **konfig), QUESTS, VERHANDLUNG)

    def angebot(self, s, quelle_ok=True):
        for _ in range(60):
            for a in s.angebote:
                if (a["fahrzeug"]["einkaufsquelle"] not in S.OHNE_PROBEFAHRT) == quelle_ok:
                    return a
            s.schritt()
        self.fail("kein passendes Angebot")

    def test_deckung_wie_inspektion_json(self):
        with open(os.path.join(os.path.dirname(HIER), "daten", "inspektion.json"), encoding="utf-8") as d:
            insp = json.load(d)
        schritte = {p["id"]: p for p in insp["pruefschritte"]}
        neun = set(P.STANDARDZUSTAND)
        self.assertEqual(set(S.SICHT_DECKT), set(schritte["sichtpruefung"]["deckt_auf"]) & neun)
        stufe = [p for p in insp["pruefschritte"] if p["kanon_pruefstufe"] == "probefahrt"]
        erwartet = {}
        for p in stufe:
            for bt in set(p["deckt_auf"]) & neun:
                erwartet[bt] = max(erwartet.get(bt, 0), p["trefferwahrscheinlichkeit"])
        self.assertEqual(S.PROBEFAHRT_TREFFER, erwartet)
        self.assertEqual(set(S.SICHT_DECKT) | set(S.PROBEFAHRT_TREFFER), neun, "zusammen alle neun")
        for q in insp["einkaufsquellen"]:
            ohne = "keine Probefahrt" in q["besichtigung"] or "ohne Probefahrt" in q["besichtigung"] \
                or q["besichtigung"].startswith(("nein", "selten"))
            self.assertEqual(q["id"] in S.OHNE_PROBEFAHRT, ohne, q["id"])

    def test_sichtpruefung_laesst_technik_offen(self):
        s = self.spiel()
        a = self.angebot(s)
        r = s.befehl({"art": "pruefen", "angebot": a["id"]})
        self.assertEqual(s.geprueft_bauteile(a), [b for b in P.STANDARDZUSTAND if b in S.SICHT_DECKT])
        self.assertTrue(set(r["befunde"]) <= set(S.SICHT_DECKT))
        alt = S.Spiel("probefahrt", MODELL, KANON_KERN, dict(S.SPIELMODUS_V1), QUESTS, VERHANDLUNG)
        alt.befehl({"art": "pruefen", "angebot": alt.angebote[0]["id"]})
        self.assertEqual(alt.geprueft_bauteile(alt.angebote[0]), list(P.STANDARDZUSTAND), "alter Modus: alle neun")
        self.assertEqual(alt.befehl({"art": "probefahrt", "angebot": alt.angebote[0]["id"]})["grund"],
                         "probefahrt_nicht_vorgesehen")

    def test_selbst_gefahren_prueft_genau_das_getestete(self):
        s = self.spiel()
        a = self.angebot(s)
        a["fahrzeug"]["zustand"]["getriebe"] = 4
        a["fahrzeug"]["zustand"]["motor"] = 3
        r = s.befehl({"art": "probefahrt", "angebot": a["id"], "selbst": ["getriebe", "bremsen"]})
        self.assertTrue(r["ok"])
        self.assertEqual(r["geprueft"], ["getriebe", "bremsen", "elektrik"])
        self.assertIn("getriebe", r["befunde"])
        self.assertNotIn("motor", r["befunde"], "Motor nicht getestet, also nicht gefunden - und als offen sichtbar")
        self.assertNotIn("motor", s.geprueft_bauteile(a))
        e = next(e for e in reversed(s.protokoll.ereignisse) if e["id"] == "probefahrt_durchgefuehrt")
        self.assertEqual(e["parameter"]["mit"], "spieler")
        self.assertEqual(s.befehl({"art": "probefahrt", "angebot": a["id"]})["grund"], "schon_probegefahren")
        s.befehl({"art": "schaetzen", "angebot": a["id"], "wert_cent": 100000})
        self.assertEqual(s.protokoll.ereignisse[-1]["parameter"]["pruefstufe"], "probefahrt")

    def test_hausrunde_ist_fest_und_unvollstaendig(self):
        gesamt, getroffen = 0, 0
        for i in range(12):
            s = S.Spiel(f"hausrunde-{i}", MODELL, KANON_KERN, dict(SPIELMODUS, betrugsmuster=False), QUESTS, VERHANDLUNG)
            a = self.angebot(s)
            r = s.befehl({"art": "probefahrt", "angebot": a["id"]})
            zweit = S.Spiel(f"hausrunde-{i}", MODELL, KANON_KERN, dict(SPIELMODUS, betrugsmuster=False), QUESTS, VERHANDLUNG)
            b = self.angebot(zweit)
            self.assertEqual(zweit.befehl({"art": "probefahrt", "angebot": b["id"]})["geprueft"], r["geprueft"])
            gesamt += len(S.PROBEFAHRT_TREFFER)
            getroffen += len(r["geprueft"])
        self.assertTrue(0.55 < getroffen / gesamt < 0.9, getroffen / gesamt)

    def test_ohne_hu_kostet_kurzzeitkennzeichen_und_quellen_ohne_probefahrt(self):
        s = self.spiel()
        a = self.angebot(s)
        a["fahrzeug"]["hu_gueltig"] = False
        vorher = s.kasse_cent
        r = s.befehl({"art": "probefahrt", "angebot": a["id"], "selbst": ["motor"]})
        self.assertEqual(r["kosten_cent"], 9000)
        self.assertEqual(vorher - s.kasse_cent, 9000)
        s2 = self.spiel()
        a2 = self.angebot(s2, quelle_ok=False)
        self.assertEqual(s2.befehl({"art": "probefahrt", "angebot": a2["id"]})["grund"], "keine_probefahrt")
        s3 = self.spiel()
        a3 = self.angebot(s3)
        self.assertEqual(s3.befehl({"art": "probefahrt", "angebot": a3["id"], "selbst": ["kofferraum"]})["grund"],
                         "bauteil_unbekannt")


class Pruefauftraege(unittest.TestCase):
    """Technikpruefung, Vollcheck und Gutachten am Angebot (2026-11-30, Vorschlag Claude)."""

    def spiel(self, seed="auftrag"):  # AP143: misst nicht die Einkaufsauswahl
        return S.Spiel(seed, MODELL, KANON_KERN, dict(SPIELMODUS, betrugsmuster=False, einkaufsauswahl=False), QUESTS,
                       VERHANDLUNG)

    def angebot(self, s):
        for _ in range(60):
            for a in s.angebote:
                if a["fahrzeug"]["einkaufsquelle"] not in S.OHNE_WERKSTATT and not a.get("pruefstufen"):
                    return a
            s.schritt()
        self.fail("kein Angebot mit Zugriff")

    def test_deckung_und_kosten_wie_k9_und_k1(self):
        with open(os.path.join(os.path.dirname(HIER), "daten", "inspektion.json"), encoding="utf-8") as d:
            insp = json.load(d)
        neun = set(P.STANDARDZUSTAND)
        for stufe, cfg in S.PRUEFAUFTRAG.items():
            erwartet = {}
            for p in insp["pruefschritte"]:
                if p["kanon_pruefstufe"] == stufe:
                    for bt in set(p["deckt_auf"]) & neun:
                        erwartet[bt] = max(erwartet.get(bt, 0), p["trefferwahrscheinlichkeit"])
            self.assertEqual(cfg["treffer"], erwartet, stufe)
            schritt = next(p for p in insp["pruefschritte"] if p["id"] == stufe)
            self.assertEqual(cfg["minuten"], schritt["dauer_minuten"], stufe)
        self.assertEqual(S.PRUEFSTUFEN_FOLGE, insp["pruefgrenze"]["stufenfolge"])

    def test_auftrag_kostet_wartet_und_haelt_das_angebot(self):
        s = self.spiel()
        a = self.angebot(s)
        while s.markttag % s.faktor != s.faktor - 1:  # letzter Markttag vor dem Tageswechsel
            s.schritt()
            a = self.angebot(s)
        vorher = s.kasse_cent
        r = s.befehl({"art": "pruefauftrag", "angebot": a["id"], "stufe": "gutachten"})
        self.assertTrue(r["ok"])
        self.assertEqual(vorher - s.kasse_cent, 29900)
        self.assertEqual(s.befehl({"art": "pruefauftrag", "angebot": a["id"], "stufe": "vollcheck"})["grund"],
                         "pruefung_laeuft")
        s.schritt()  # neuer Spieltag: neue Angebote, das begutachtete bleibt
        self.assertIn(a, s.angebote)
        self.assertEqual(len(s.angebote), 4)
        s.schritt()
        s.schritt()
        self.assertNotIn("pruefauftrag", a)
        self.assertEqual(s.pruefstufe(a), "gutachten")
        self.assertTrue(len(s.geprueft_bauteile(a)) >= 7, "97 Prozent je Baugruppe")
        self.assertIn("gutachten_erhalten", [e["id"] for e in s.protokoll.ereignisse])
        for _ in range(s.faktor):
            s.schritt()
        self.assertIn(a, s.angebote, "noch einen Tag nach dem Ergebnis")
        for _ in range(s.faktor):
            s.schritt()
        self.assertNotIn(a, s.angebote, "danach geht es weg")

    def test_gutachten_findet_unfall_und_tacho(self):
        s = self.spiel()
        a = self.angebot(s)
        a["fahrzeug"].update(unfall="mittel", unfall_offengelegt=False, tacho_manipuliert=True)
        s.befehl({"art": "pruefauftrag", "angebot": a["id"], "stufe": "gutachten"})
        for _ in range(3):
            s.schritt()
        self.assertIn("unfall_mittel", a["gutachten"]["maengel"])
        self.assertIn("tachomanipulation", a["gutachten"]["maengel"])

    def test_technikpruefung_nur_ihre_baugruppen_und_verweigerungen(self):
        s = self.spiel()
        a = self.angebot(s)
        s.befehl({"art": "pruefauftrag", "angebot": a["id"], "stufe": "technikpruefung"})
        s.schritt()
        self.assertTrue(set(s.geprueft_bauteile(a)) <= set(S.PRUEFAUFTRAG["technikpruefung"]["treffer"]))
        self.assertEqual(s.befehl({"art": "pruefauftrag", "angebot": a["id"], "stufe": "technikpruefung"})["grund"],
                         "schon_geprueft")
        self.assertEqual(s.befehl({"art": "pruefauftrag", "angebot": a["id"], "stufe": "roentgen"})["grund"],
                         "stufe_unbekannt")
        s.befehl({"art": "schaetzen", "angebot": a["id"], "wert_cent": 100000})
        self.assertEqual(s.protokoll.ereignisse[-1]["parameter"]["pruefstufe"], "technikpruefung")
        arm = self.spiel()
        b = self.angebot(arm)
        arm.kasse_cent = 1000
        self.assertEqual(arm.befehl({"art": "pruefauftrag", "angebot": b["id"], "stufe": "vollcheck"})["grund"],
                         "liquiditaet")
        alt = S.Spiel("auftrag", MODELL, KANON_KERN, dict(S.SPIELMODUS_V1), QUESTS, VERHANDLUNG)
        self.assertEqual(alt.befehl({"art": "pruefauftrag", "angebot": alt.angebote[0]["id"],
                                     "stufe": "vollcheck"})["grund"], "pruefauftrag_nicht_vorgesehen")

    def test_bezahlte_pruefung_schuetzt_vor_dem_schnelleren_haendler(self):
        weg = 0
        for i in range(40):
            s = self.spiel(f"schutz-{i}")
            a = self.angebot(s)
            if not s._schon_weg(a):
                continue
            weg += 1
            s.befehl({"art": "pruefauftrag", "angebot": a["id"], "stufe": "technikpruefung"})
            s.schritt()
            s.kasse_cent = 10_000_000
            r = s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
            self.assertTrue(r["ok"] and r.get("gekauft", True), r)
        self.assertGreater(weg, 0, "mindestens ein Fall, in dem ein anderer schneller gewesen waere")


class Ortsbesuche(unittest.TestCase):
    """Orte mit Spielwirkung (2026-11-30, Vorschlag Claude): HU, Aufbereitung, selbst zur Auktion."""

    def spiel(self):
        return S.Spiel("orte", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)

    def test_hu_hebt_den_marktwert_und_kostet_163(self):
        s = self.spiel()
        p = s.bestand[0]
        f = p["fahrzeug"]
        f.update(hu_gueltig=False)
        for bt in MODELL["zustand"]["technikbauteile"]:
            f["zustand"][bt] = 1  # Stufe 1: ein Prozent Durchfallquote
        wert = lambda: P.marktwert(s._fahrzeug(f), s._tag(), s.markt, modell=s.modell, kanon=s.kanon)["marktwert_eur"]
        vorher, kasse = wert(), s.kasse_cent
        r = s.befehl({"art": "hu_vorfuehren", "fahrzeug": p["id"]})
        self.assertTrue(r["ok"] and r["bestanden"], r)
        self.assertEqual(kasse - s.kasse_cent, 16300)
        self.assertGreater(wert(), vorher * 1.05, "ohne HU kostet ein Auto spuerbar Wert")
        self.assertEqual(s.befehl({"art": "hu_vorfuehren", "fahrzeug": p["id"]})["grund"], "hu_nicht_faellig")
        e = next(x for x in reversed(s.protokoll.ereignisse) if x["id"] == "hu_vorgefuehrt")
        self.assertEqual(e["parameter"]["ort"], "pruefstelle_grauthal")
        if s.konfig.get("nebenquest_ereignisse", False):  # AP53: Ergebnis als eigenes Ereignis danach
            self.assertEqual(s.protokoll.ereignisse[-1]["id"], "hu_ergebnis")
            self.assertTrue(s.protokoll.ereignisse[-1]["parameter"]["bestanden"])

    def test_hu_durchgefallen_nennt_maengel_und_nachpruefung_kostet_20(self):
        s = self.spiel()
        p = s.bestand[0]
        p["fahrzeug"].update(hu_gueltig=False)
        p["fahrzeug"]["zustand"]["bremsen"] = 5  # 95 Prozent Durchfallquote
        r = s.befehl({"art": "hu_vorfuehren", "fahrzeug": p["id"]})
        versuche = 1
        while r["bestanden"] and versuche < 5:  # bei 5 Prozent Glueck den naechsten Versuch nehmen
            p["fahrzeug"]["hu_gueltig"] = False
            r = s.befehl({"art": "hu_vorfuehren", "fahrzeug": p["id"]})
            versuche += 1
        self.assertFalse(r["bestanden"])
        self.assertIn("bremsen", r["maengel"])
        kasse = s.kasse_cent
        r2 = s.befehl({"art": "hu_vorfuehren", "fahrzeug": p["id"]})
        self.assertTrue(r2["nachpruefung"])
        self.assertEqual(kasse - s.kasse_cent, 2000)

    def test_aufbereitung_hebt_optik_nicht_technik_und_sperrt_den_verkauf(self):
        s = self.spiel()
        p = s.bestand[0]
        f = p["fahrzeug"]
        f["zustand"].update(lack=4, innenraum=4, motor=4)
        kasse = s.kasse_cent
        r = s.befehl({"art": "aufbereiten", "fahrzeug": p["id"], "umfang": "basis"})
        self.assertTrue(r["ok"])
        faktor = MODELL["aufbereitung"]["segment_kostenfaktor"][f["segment"]]
        self.assertEqual(kasse - s.kasse_cent, S.cent(180 * faktor))
        self.assertEqual(s.befehl({"art": "aufbereiten", "fahrzeug": p["id"], "umfang": "basis"})["grund"], "in_arbeit")
        self.assertEqual(s.befehl({"art": "reparieren", "fahrzeug": p["id"], "bauteil": "motor"})["grund"], "in_arbeit")
        for _ in range(r["markttage"]):
            s.schritt()
        self.assertEqual((f["zustand"]["lack"], f["zustand"]["innenraum"], f["zustand"]["motor"]), (3, 3, 4))
        self.assertEqual(f["aufbereitung"], "basis")
        self.assertIn("aufbereitung_abgeschlossen", [e["id"] for e in s.protokoll.ereignisse])

    def test_selbst_angereist_kostet_kennzeichen_statt_transport(self):
        for selbst, soll in ((False, 150), (True, 90)):
            s = self.spiel()
            s.befehl({"art": "auktion_betreten", "selbst_angereist": selbst})
            los = s.auktion["lose"][0]
            r = s.befehl({"art": "auktion_bieten", "los": los["id"], "limit_cent": los["konkurrenz_cent"] + 100_000})
            self.assertTrue(r["ok"] and r["gewonnen"], r)
            e = next(e for e in s.protokoll.ereignisse if e["id"] == "auktion_gewonnen")
            self.assertEqual(e["parameter"]["transport_eur"], soll)


class WeitereOrte(unittest.TestCase):
    """Fremdwerkstaetten und Regionalbank (2026-11-30, Vorschlag Claude)."""

    def spiel(self):
        return S.Spiel("weitere", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)

    def test_kessel_ist_schneller_und_teurer_als_die_eigene_werkstatt(self):
        s = self.spiel()
        p = s.bestand[0]
        p["fahrzeug"]["zustand"]["motor"] = 4
        f = s._fahrzeug(p["fahrzeug"])
        eigen = P.reparaturkosten(f, "motor", "standard", "eigene_werkstatt", None, MODELL, s.kanon)
        a = s.fremdreparatur_angebot(p["id"], "werkstatt_kessel", "motor")
        self.assertGreater(a["kosten_cent"], S.cent(eigen["gesamt_eur"]))
        self.assertLess(a["markttage"], math.ceil(eigen["dauer_markttage"]))
        r = s.befehl({"art": "fremdreparatur", "fahrzeug": p["id"], "werkstatt": "werkstatt_kessel", "bauteil": "motor"})
        self.assertTrue(r["ok"])
        self.assertIn(s.befehl({"art": "hu_vorfuehren", "fahrzeug": p["id"]}).get("grund"),
                      ("in_arbeit", "hu_nicht_faellig"))
        for _ in range(a["markttage"]):
            s.schritt()
        self.assertEqual(p["fahrzeug"]["zustand"]["motor"], 2)

    def test_jandt_sofort_brauch_bester_lack_nach_drei_wochen(self):
        s = self.spiel()
        p = s.bestand[0]
        p["fahrzeug"]["zustand"].update(reifen=4, lack=3)
        r = s.befehl({"art": "fremdreparatur", "fahrzeug": p["id"], "werkstatt": "reifenhaus_jandt", "bauteil": "reifen"})
        self.assertEqual(r["markttage"], 0)
        self.assertEqual(p["fahrzeug"]["zustand"]["reifen"], 2, "gleich fertig")
        self.assertEqual(s.befehl({"art": "fremdreparatur", "fahrzeug": p["id"], "werkstatt": "reifenhaus_jandt",
                                   "bauteil": "motor"})["grund"], "bauteil_nicht_hier")
        r = s.befehl({"art": "fremdreparatur", "fahrzeug": p["id"], "werkstatt": "lackiererei_brauch", "bauteil": "lack"})
        self.assertGreaterEqual(r["markttage"], 21)
        for _ in range(r["markttage"]):
            s.schritt()
        self.assertEqual(p["fahrzeug"]["zustand"]["lack"], 1, "besser als die eigene Werkstatt (Stufe 2)")

    def test_kredit_linie_zinsen_und_abloesung(self):
        s = self.spiel()
        linie = s.kreditlinie_cent()
        self.assertGreater(linie, 0)
        r = s.befehl({"art": "kredit_aufnehmen", "betrag_cent": linie + 100})
        self.assertFalse(r["gewaehrt"])
        kasse = s.kasse_cent
        s.befehl({"art": "kredit_aufnehmen", "betrag_cent": 1_000_000})
        self.assertEqual(s.kasse_cent - kasse, 1_000_000)
        while s.markttag < 28:
            s.schritt()
        rate = next(e for e in s.protokoll.ereignisse if e["id"] == "kreditrate_gezahlt")
        self.assertAlmostEqual(rate["parameter"]["zinsanteil_eur"], 10_000 * 0.089 / 12, delta=1.0)
        stand = s.schnappschuss()
        self.assertIn("kredit", stand)
        zweit = S.Spiel.aus_schnappschuss(stand, MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(zweit.kreditschuld_cent(), 1_000_000)
        r = s.befehl({"art": "kredit_tilgen", "betrag_cent": 10**9})
        self.assertTrue(r["ok"])
        self.assertIsNone(s.kredit)
        self.assertNotIn("kredit", s.schnappschuss(), "ohne Kredit kein Feld im Stand")
        self.assertIn("kredit_abgeloest", [e["id"] for e in s.protokoll.ereignisse])


class TeilehofUndSpedition(unittest.TestCase):
    """Gebrauchtteile und Export (2026-11-30, Vorschlag Claude)."""

    def test_gebrauchtteil_kostet_ein_zehntel_und_haelt_meistens(self):
        gehalten, gesamt = 0, 0
        for i in range(40):
            s = S.Spiel(f"teil-{i}", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
            p = s.bestand[0]
            p["fahrzeug"]["zustand"]["bremsen"] = 4
            r = P.reparaturkosten(s._fahrzeug(p["fahrzeug"]), "bremsen", "standard", "eigene_werkstatt", None, MODELL,
                                  s.kanon)
            a = s.gebrauchtteil_angebot(p["id"], "bremsen")
            self.assertEqual(a["kosten_cent"], S.cent(r["teile_eur"] * 0.1 + r["arbeit_eur"]))
            erg = s.befehl({"art": "gebrauchtteil", "fahrzeug": p["id"], "bauteil": "bremsen"})
            self.assertTrue(erg["ok"])
            for _ in range(erg["markttage"]):
                s.schritt()
            gesamt += 1
            if p["fahrzeug"]["zustand"]["bremsen"] == 2:
                gehalten += 1
            else:
                self.assertEqual(p["fahrzeug"]["zustand"]["bremsen"], 3)
                self.assertGreaterEqual(p["fahrzeug"].get("notloesungen", 0), 1)
        self.assertTrue(0.4 < gehalten / gesamt < 0.8, gehalten / gesamt)

    def test_export_zahlt_82_prozent_minus_150(self):
        s = S.Spiel("export", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        p = s.bestand[0]
        mw = P.marktwert(s._fahrzeug(p["fahrzeug"]), s._tag(), s.markt, modell=s.modell, kanon=s.kanon)["marktwert_eur"]
        kasse = s.kasse_cent
        r = s.befehl({"art": "an_grosshandel", "fahrzeug": p["id"]})
        self.assertEqual(r["erloes_cent"], S.cent(max(0.0, mw * 0.82 - 150)))
        self.assertEqual(s.kasse_cent - kasse, r["erloes_cent"])
        self.assertNotIn(p, s.bestand)


class Marktbeobachtung(unittest.TestCase):
    """Marktberichte bei Nordkranz und Lenkeit (2026-11-30, Vorschlag Claude)."""

    def test_bericht_und_preiskampf(self):
        s = S.Spiel("markt", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        r = s.befehl({"art": "markt_beobachten", "ort": "autohaus_lenkeit"})
        self.assertEqual([x["segment"] for x in r["bericht"]], S.MARKTORTE["autohaus_lenkeit"]["segmente"])
        ref = P.marktwert(P.Fahrzeug(segment="kompaktklasse"), s._tag(), s.markt, modell=s.modell, kanon=s.kanon)
        self.assertEqual(r["bericht"][0]["preis_cent"], S.cent(ref["inseratsniveau_eur"]), "Lenkeit: ehrlicher Preis")
        nk = s.marktbericht("nordkranz_filiale_walbek")
        vorher = {x["segment"]: x["preis_cent"] for x in nk}
        s.rivale_preiskampf = True
        nachher = {x["segment"]: x["preis_cent"] for x in s.marktbericht("nordkranz_filiale_walbek")}
        self.assertAlmostEqual(nachher["kleinwagen"] / vorher["kleinwagen"], 0.94, places=3)
        self.assertEqual(nachher["mittelklasse"], vorher["mittelklasse"], "Preiskampf nur bei Kleinwagen und Kompakten")
        self.assertEqual(s.protokoll.ereignisse[-1]["id"], "marktbericht_gelesen")
        self.assertEqual(s.befehl({"art": "markt_beobachten", "ort": "mondbasis"})["grund"], "ort_unbekannt")


class Tagesuhr(unittest.TestCase):
    """Wegzeit als Kostenfaktor (2026-11-30, Vorschlag Claude)."""

    def spiel(self):
        s = S.Spiel("uhr", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        with open(os.path.join(os.path.dirname(HIER), "daten", "inspektion.json"), encoding="utf-8") as d:
            s.inspektion = json.load(d)
        return s

    def test_erster_besuch_kostet_weg_der_zweite_nicht(self):
        s = self.spiel()
        a = s.angebote[0]
        weg = s.angebot_info(a["id"])["wegzeit_minuten"]
        s.befehl({"art": "pruefen", "angebot": a["id"]})
        self.assertEqual(s.uhr_minuten, 7 * 60 + weg + 20)
        e = next(e for e in s.protokoll.ereignisse if e["id"] == "besichtigung_vereinbart")
        self.assertEqual(e["parameter"]["wegzeit_minuten"], weg)
        vorher = s.uhr_minuten
        s.befehl({"art": "probefahrt", "angebot": a["id"]})
        self.assertEqual(s.uhr_minuten - vorher, 30, "schon dort: kein zweiter Weg")

    def test_feierabend_und_neuer_morgen(self):
        s = self.spiel()
        s.befehl({"art": "zeit_vergeht", "minuten": 11 * 60 + 50})  # 18:50
        self.assertEqual(s.befehl({"art": "markt_beobachten", "ort": "autohaus_lenkeit"})["grund"], "feierabend")
        self.assertTrue(s.befehl({"art": "inserieren", "fahrzeug": s.bestand[0]["id"], "preis_cent": 100000})["ok"],
                        "Arbeit auf dem eigenen Hof kostet keine Uhrzeit")
        while s.markttag % s.faktor != 0 or s.markttag == 0:
            s.schritt()
        self.assertEqual(s.uhr_minuten, 7 * 60)
        self.assertTrue(s.befehl({"art": "markt_beobachten", "ort": "autohaus_lenkeit"})["ok"])
        stand = s.schnappschuss()
        self.assertEqual(S.Spiel.aus_schnappschuss(stand, MODELL, KANON_KERN, QUESTS, VERHANDLUNG).uhr_minuten,
                         s.uhr_minuten)

    def test_ohne_schalter_keine_uhr(self):
        s = S.Spiel("uhr", MODELL, KANON_KERN, dict(S.SPIELMODUS_V2), QUESTS, VERHANDLUNG)
        s.befehl({"art": "pruefen", "angebot": s.angebote[0]["id"]})
        self.assertEqual(s.uhr_minuten, 7 * 60)
        self.assertNotIn("uhr_minuten", s.schnappschuss())


class AbendUndRuhetag(unittest.TestCase):
    """Abendabschluss und Sonntag als Ruhetag (AP11, 2026-11-30, Vorschlag Claude)."""

    def test_sonntag_ohne_angebote_kunden_und_orte(self):
        s = S.Spiel("ruhe", MODELL, KANON_KERN, dict(SPIELMODUS, rivalen=False, einkaufsauswahl=False), QUESTS,
                    VERHANDLUNG)  # AP143: misst nicht die Einkaufsauswahl
        while s.spieltag < 7:
            s.schritt()
        self.assertTrue(s.ist_ruhetag())
        self.assertEqual(s.angebote, [], "sonntags keine neuen Angebote")
        self.assertEqual(s.befehl({"art": "markt_beobachten", "ort": "autohaus_lenkeit"})["grund"], "ruhetag")
        self.assertTrue(s.befehl({"art": "inserieren", "fahrzeug": s.bestand[0]["id"], "preis_cent": 100000})["ok"])
        vorher = len(s.verkauft) + len(s.gespraeche)
        while s.markttag + 1 < 7 * s.faktor:  # bis zum letzten Markttag des Sonntags
            s.schritt()
        self.assertEqual(len(s.verkauft) + len(s.gespraeche), vorher, "kein Kunde am Sonntag")
        s.schritt()
        self.assertEqual(len(s.angebote), 6, "Montag: drei Angebote und die drei vom Wochenende (AP15)")

    def test_abendbericht_fuenf_zahlen(self):
        s, _ = S.spiele_bot("abend", 7 * 20, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG)
        tage = [x for x in range(2, 20) if s._verkauf_am(x)[0] != 0]
        self.assertTrue(tage, "an mindestens einem Tag wurde verkauft")
        b = s.abendbericht(tage[-1])
        for feld in ("rohertrag_cent", "bleibt_cent", "kasse_in_sieben_cent", "standzeit_mittel", "schaetzung_prozent"):
            self.assertIn(feld, b)
        self.assertNotEqual(b["rohertrag_cent"], 0)
        self.assertIn(b["vorschau"]["art"], ("ruhetag", "pruefergebnis", "werkstatt", "auktion", "angebote"))
        self.assertEqual(s.abendbericht(13)["vorschau"]["art"], "ruhetag", "Tag 14 ist Sonntag")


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


VERHANDLUNG = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "verhandlung.json"), encoding="utf-8"))


def _spiel_mit_kunde(seed="gespraech"):
    """Ein Spiel im Spielermodus, bis der erste Kunde auf ein Gespraech wartet."""
    s = S.Spiel(seed, MODELL, KANON_KERN, {"verkaufsgespraech": "spieler"}, QUESTS, VERHANDLUNG)
    for p in s.bestand:
        s.befehl({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": S.cent(
            S.P.marktwert(s._fahrzeug(p["fahrzeug"]), s._tag(), s.markt, modell=s.modell, kanon=s.kanon)["inseratsniveau_eur"])})
    for _ in range(60):
        offen = [g for g in s.gespraeche if g["status"] == "offen"]
        if offen:
            return s, offen[0]
        s.schritt()
    raise AssertionError("kein Kunde erschienen")


class Verkaufsgespraech(unittest.TestCase):
    """K2 im Spiel: der Kunde wartet, der Spieler fuehrt das Gespraech Zug fuer Zug."""

    def test_kunde_wartet_statt_sofort_zu_kaufen(self):
        s, g = _spiel_mit_kunde()
        self.assertEqual(s.verkauft, [])
        ids = [e["id"] for e in s.protokoll.ereignisse]
        self.assertIn("kunde_erschienen", ids)
        self.assertIn("verhandlung_begonnen", ids)
        self.assertEqual(s._suche(s.bestand, g["fahrzeug"])["gespraech"], g["id"])

    def test_ungueltige_zuege_aendern_nichts(self):
        s, g = _spiel_mit_kunde()
        vorher = s.protokoll.pruefsumme()
        for zug, grund in (("zaubern", "zug_unbekannt"), ("annehmen", "kein_angebot"), ("halten", "kein_angebot")):
            self.assertEqual(s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": zug})["grund"], grund)
        self.assertEqual(s.befehl({"art": "gespraech", "verhandlung": "v999", "zug": "bedarf"})["grund"],
                         "gespraech_unbekannt")
        self.assertEqual(s.protokoll.pruefsumme(), vorher)
        self.assertTrue(s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "bedarf"})["ok"])
        self.assertEqual(s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "bedarf"})["grund"], "schon_gefragt")

    def test_abschluss_verkauft_zum_gespraechspreis(self):
        """Der Bot fuehrt jedes Gespraech; mindestens eines endet mit Handschlag, und dann gilt der Gespraechspreis."""
        s = S.Spiel("gespraech", MODELL, KANON_KERN, {"verkaufsgespraech": "spieler"}, QUESTS, VERHANDLUNG)
        for p in s.bestand:
            s.befehl({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": S.cent(S.P.marktwert(
                s._fahrzeug(p["fahrzeug"]), s._tag(), s.markt, modell=s.modell, kanon=s.kanon)["inseratsniveau_eur"])})
        abschluss = None
        for _ in range(7 * 40):
            S.bot_gespraech(s, lambda b: s.befehl(b))
            fertig = [g for g in s.gespraeche if g["status"] == "abgeschlossen"]
            if fertig:
                abschluss = fertig[0]
                break
            s.schritt()
        self.assertIsNotNone(abschluss, "kein Gespraech endete mit Handschlag")
        v = next(x for x in s.verkauft if x["id"] == abschluss["fahrzeug"])
        self.assertEqual(v["vk_cent"], S.cent(abschluss["spiel"].preis))
        self.assertGreaterEqual(abschluss["spiel"].preis, abschluss["lage"].untergrenze_eur - 0.01,
                                "der Bot verkauft nie unter der Untergrenze")
        geschlossen = [e for e in s.protokoll.ereignisse if e["id"] == "verhandlung_geschlossen"]
        self.assertEqual(geschlossen[0]["parameter"]["verhandlung"], abschluss["id"])
        self.assertEqual(geschlossen[0]["parameter"]["ergebnis_preis_eur"], S.eur(v["vk_cent"]))

    def test_kunde_geht_nach_wartezeit(self):
        s, g = _spiel_mit_kunde()
        for _ in range(S.KONFIG["kunde_wartet_markttage"] + 1):
            s.schritt()
        self.assertEqual(g["status"], "kunde_abgesprungen")
        self.assertNotIn("gespraech", s._suche(s.bestand, g["fahrzeug"]))

    def test_aufgeben_gibt_das_fahrzeug_frei(self):
        s, g = _spiel_mit_kunde()
        self.assertTrue(s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "aufgeben"})["ok"])
        self.assertEqual(g["status"], "gehen_gelassen")
        self.assertEqual(s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "bedarf"})["grund"],
                         "gespraech_unbekannt")


def _spiel_mit_altwagenkunde():
    s = S.Spiel("inzahlung", MODELL, KANON_KERN, {"verkaufsgespraech": "spieler"}, QUESTS, VERHANDLUNG)
    for p in s.bestand:
        s.befehl({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": S.cent(S.P.marktwert(
            s._fahrzeug(p["fahrzeug"]), s._tag(), s.markt, modell=s.modell, kanon=s.kanon)["inseratsniveau_eur"])})
    for _ in range(7 * 60):
        for g in s.gespraeche:
            if g["status"] == "offen" and g["lage"].kunde.hat_altfahrzeug:
                return s, g
        s.schritt()
    raise AssertionError("kein Kunde mit Altwagen")


class Inzahlungnahme(unittest.TestCase):
    """K2: Altwagen offen bewerten, anbieten, beim Abschluss anrechnen (Vorschlag Claude)."""

    def test_ablauf_und_buchung(self):
        s, g = _spiel_mit_altwagenkunde()
        zug = lambda z, **x: s.befehl(dict({"art": "gespraech", "verhandlung": g["id"], "zug": z}, **x))  # noqa: E731
        self.assertEqual(zug("inzahlung_anbieten", betrag_cent=100)["grund"], "nicht_bewertet")
        self.assertTrue(zug("inzahlung_bewerten")["ok"])
        self.assertEqual(zug("inzahlung_bewerten")["grund"], "schon_bewertet")
        a = g["altwagen"]
        self.assertLess(a["vorschlag_cent"], a["marktwert_cent"], "der Haendler bietet unter Marktwert")
        self.assertEqual(zug("inzahlung_anbieten", betrag_cent=S.cent(g["spiel"].preis) + 1)["grund"],
                         "anrechnung_ueber_preis")
        geduld = g["spiel"].geduld
        self.assertTrue(zug("inzahlung_anbieten", betrag_cent=a["erwartung_cent"] - 1)["ok"])
        self.assertEqual((a["status"], g["spiel"].geduld), ("bewertet", geduld), "erstes Angebot kostet nichts")
        self.assertTrue(zug("inzahlung_anbieten", betrag_cent=a["erwartung_cent"])["ok"])
        self.assertEqual(a["status"], "vereinbart")
        # Abschluss erzwingen: Preis auf die Zahlungsbereitschaft, Einwaende weg, Vertrauen hoch
        sp = g["spiel"]
        sp.offen.clear()
        sp.vertrauen = 10
        sp.preis = min(sp.preis, sp.zb)
        if a["anrechnung_cent"] > S.cent(sp.preis):
            self.skipTest("Altwagen teurer als der Preis nach Zahlungsbereitschaft")
        kasse, n = s.kasse_cent, len(s.bestand)
        r = zug("abschliessen")
        self.assertTrue(r["ok"], r)
        v = s.verkauft[-1]
        self.assertEqual(s.kasse_cent - kasse, v["vk_cent"] - v["steuer_cent"] - v["ruecklage_cent"] - a["anrechnung_cent"])
        self.assertEqual(len(s.bestand), n, "einer raus, der Altwagen rein")
        neu = s.bestand[-1]
        self.assertEqual((neu["ek_cent"], neu["fahrzeug"]["einkaufsquelle"]), (a["anrechnung_cent"], "inzahlungnahme"))
        self.assertEqual(s.protokoll.ereignisse[-1]["id"], "inzahlungnahme_abgeschlossen")

    def test_ohne_altwagen_nicht_moeglich(self):
        s, g = _spiel_mit_kunde()
        while g["lage"].kunde.hat_altfahrzeug:
            s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "aufgeben"})
            for _ in range(60):
                s.schritt()
                offen = [x for x in s.gespraeche if x["status"] == "offen"]
                if offen:
                    g = offen[0]
                    break
        self.assertEqual(s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "inzahlung_bewerten"})["grund"],
                         "kein_altfahrzeug")


class Auktion(unittest.TestCase):
    """K9 Lindhafen: einmal je Woche, Limit gegen das Feld, Zuschlag plus Kommission und Transport."""

    def test_einmal_je_woche(self):
        s = S.Spiel("auktion", MODELL, KANON_KERN, quests=QUESTS)
        self.assertTrue(s.befehl({"art": "auktion_betreten"})["ok"])
        self.assertEqual(len(s.auktion["lose"]), S.KONFIG["auktion_lose"])
        self.assertEqual(s.befehl({"art": "auktion_betreten"})["grund"], "diese_woche_schon")

    def test_gewinnen_und_verlieren(self):
        s = S.Spiel("auktion", MODELL, KANON_KERN, quests=QUESTS)
        s.befehl({"art": "auktion_betreten"})
        a, b = s.auktion["lose"][0], s.auktion["lose"][1]
        r = s.befehl({"art": "auktion_bieten", "los": a["id"], "limit_cent": a["konkurrenz_cent"]})
        self.assertEqual((r["ok"], r["gewonnen"]), (True, False), "Gleichstand reicht nicht")
        kasse = s.kasse_cent
        limit = b["konkurrenz_cent"] + 50_000
        r = s.befehl({"art": "auktion_bieten", "los": b["id"], "limit_cent": limit})
        self.assertTrue(r["gewonnen"])
        zuschlag = b["konkurrenz_cent"] + S.KONFIG["auktion_schritt_cent"]
        p = s._suche(s.bestand, r["fahrzeug"])
        self.assertEqual(kasse - s.kasse_cent, p["ek_cent"])
        self.assertGreater(p["ek_cent"], zuschlag + S.KONFIG["auktion_transport_cent"], "Kommission kommt dazu")
        self.assertEqual(s.befehl({"art": "auktion_bieten", "los": b["id"], "limit_cent": limit})["grund"],
                         "los_unbekannt")


class GanzeGeschichte(unittest.TestCase):

    def test_bot_mit_gespraechen_erreicht_den_epilog(self):
        s, _ = S.spiele_bot("story-2", 7 * 100, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG,
                            konfig=dict(S.SPIELMODUS_V26))  # AP143: misst nicht die Einkaufsauswahl
        self.assertIsNotNone(s.kapitel[6]["abgeschlossen"])
        self.assertIn("ende_" + s.entscheidungen["wegwahl"], s.gesehen)
        ids = [e["id"] for e in s.protokoll.ereignisse]
        self.assertIn("auktion_gewonnen", ids)
        self.assertGreater(ids.count("verhandlung_geschlossen"), 50)


class Zertifizierung(unittest.TestCase):
    """K4 Akt 5: Pruefung zum Geprueften Haus - Antrag, 14 Tage, Qualitaet statt Zaehler (Vorschlag Claude)."""

    def _spiel_in_kapitel_5(self):
        s = S.Spiel("zert", MODELL, KANON_KERN, quests=QUESTS)
        s.kapitel[5] = {"begonnen": s.spieltag, "abgeschlossen": None}
        return s

    def test_erst_ab_kapitel_5_und_nur_einmal(self):
        s = S.Spiel("zert", MODELL, KANON_KERN, quests=QUESTS)
        b = {"art": "zertifizierung", "zertifikat": "geprueftes_haus"}
        self.assertEqual(s.befehl(b)["grund"], "noch_nicht_moeglich")
        s = self._spiel_in_kapitel_5()
        self.assertEqual(s.befehl({"art": "zertifizierung", "zertifikat": "zaubern"})["grund"], "zertifikat_unbekannt")
        kasse = s.kasse_cent
        self.assertTrue(s.befehl(b)["ok"])
        self.assertEqual(kasse - s.kasse_cent, S.KONFIG["zertifizierung_kosten_cent"])
        self.assertEqual(s.befehl(b)["grund"], "pruefung_laeuft")

    def test_maengel_werden_benannt(self):
        s = self._spiel_in_kapitel_5()
        s.taeuschungen = 1
        s.befehl({"art": "zertifizierung", "zertifikat": "geprueftes_haus"})
        for _ in range(S.KONFIG["zertifizierung_dauer_spieltage"] * s.faktor):
            s.schritt()
        e = [x for x in s.protokoll.ereignisse if x["id"] == "zertifizierung_geprueft"][-1]["parameter"]
        self.assertFalse(e["bestanden"])
        self.assertIn("taeuschung_im_verkauf", e["maengel"])
        self.assertIn("papiere_ungeprueft", e["maengel"], "die geerbten Wagen stehen laenger als eine Woche")
        self.assertIn("keine_verkaeufe", e["maengel"])
        self.assertEqual(s.zertifikate, [])

    def test_bot_besteht_im_story_lauf(self):
        s, _ = S.spiele_bot("story-2", 7 * 100, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG)
        self.assertEqual(s.zertifikate, ["geprueftes_haus"])
        self.assertIn("zertifikat_erworben", [e["id"] for e in s.protokoll.ereignisse])


SPIELMODUS = S.SPIELMODUS


class Startkapital(unittest.TestCase):
    """AP47: Startkasse aus daten/betriebsfuehrung.json; der Spielmodus davor (V19) beginnt mit 48.500 EUR."""

    def test_startkasse(self):
        s = S.Spiel("start", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        self.assertEqual(s.kasse_cent, 9_000_000)
        alt = S.Spiel("start", MODELL, KANON_KERN, dict(S.SPIELMODUS_V19), QUESTS, VERHANDLUNG)
        self.assertEqual(alt.kasse_cent, 4_850_000)


class V8Betrieb(unittest.TestCase):
    """V8 im Spielkern: Fixkosten, Stellplaetze, Wettbewerb; Kennzahlen im Zielband (Vorschlag Claude)."""

    def test_fixkosten_je_markttag(self):
        s = S.Spiel("v8", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        self.assertEqual(s.fixkosten_je_markttag_cent(), 7714, "(350+150+110+90+160+1300) / 28 Markttage")
        ohne = S.Spiel("v8", MODELL, KANON_KERN, {"verkaufsgespraech": "spieler",
                                                   "startkasse_cent": SPIELMODUS["startkasse_cent"]}, QUESTS, VERHANDLUNG)
        s.schritt()
        ohne.schritt()
        self.assertEqual(ohne.kasse_cent - s.kasse_cent, 7714)

    def test_hof_voll_sperrt_den_kauf(self):
        s = S.Spiel("v8", MODELL, KANON_KERN, dict(S.SPIELMODUS_V5, stellplaetze=4), QUESTS, VERHANDLUNG)
        self.assertTrue(s.hof_voll(), "vier geerbte Wagen")
        # mit Bau-Engine kommen die Stellplaetze aus den fertigen Ausbaustufen (AP26), nicht aus der Konfiguration
        mit_bau = S.Spiel("v8", MODELL, KANON_KERN, dict(SPIELMODUS, stellplaetze=4), QUESTS, VERHANDLUNG)
        self.assertFalse(mit_bau.hof_voll())
        mit_bau.ausbau["fertig"] = []
        self.assertTrue(mit_bau.hof_voll())
        a = s.angebote[0]
        self.assertEqual(s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})["grund"],
                         "hof_voll")

    def test_schnaeppchen_sind_oft_schon_weg(self):
        weg = gekauft = 0
        for i in range(12):
            s = S.Spiel(f"v8-{i}", MODELL, KANON_KERN, dict(SPIELMODUS, stellplaetze=None), QUESTS, VERHANDLUNG)
            for _ in range(5):
                for a in list(s.angebote):
                    r = s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
                    if r.get("grund") == "schon_verkauft":
                        weg += 1
                    elif r["ok"]:
                        gekauft += 1
                for _ in range(s.faktor):
                    s.schritt()
        self.assertGreater(weg, 0)
        self.assertGreater(gekauft, weg, "die meisten Angebote sind normal, nicht jedes ist ein Schnaeppchen")

    def test_kennzahlen_im_zielband(self):
        """Rohertrag nach preissim-Definition 10-18 %, Standzeit 30-70 Markttage, Umsatzrendite unter der
        Warnschwelle 6 % (preismodell.kennzahlen) - ueber drei Seeds, 100 Spieltage mit Geschichte."""
        roh = umsatz = db = fix = tage = n = 0
        for sd in ("v8-1", "v8-2", "v8-3"):
            s, _ = S.spiele_bot(sd, 7 * 100, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG)
            for x in s.verkauft:
                r = x["vk_cent"] - x["ek_cent"] - x["reparatur_cent"] - x["steuer_cent"] - x["ruecklage_cent"]
                roh += r
                db += r - x["standkosten_cent"]
                umsatz += x["vk_cent"]
                tage += x["markttage"]
                n += 1
            fix += s.fixkosten_je_markttag_cent() * s.markttag
        ziel = MODELL["kennzahlen"]
        self.assertTrue(0.10 <= roh / umsatz <= 0.18, roh / umsatz)
        self.assertTrue(ziel["standzeit_markttage_ziel"][0] <= tage / n <= ziel["standzeit_markttage_ziel"][1], tage / n)
        rendite = (db - fix) / umsatz
        self.assertTrue(-0.02 <= rendite < ziel["umsatzrendite_betrieb_warnung_ab"], rendite)


class Handelsbildschirme(unittest.TestCase):
    """Kern-Seite von ap_bildschirme_handel: ablehnen, schaetzen, Teilequalitaet, Anzeige-Hilfen."""

    def setUp(self):
        self.s = S.Spiel("bildschirm", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        self.s.inspektion = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "inspektion.json"), encoding="utf-8"))

    def test_ablehnen_entfernt_das_angebot(self):
        a = self.s.angebote[0]
        self.assertTrue(self.s.befehl({"art": "ablehnen", "angebot": a["id"]})["ok"])
        self.assertNotIn(a, self.s.angebote)
        self.assertEqual(self.s.protokoll.ereignisse[-1]["parameter"]["grund"], "nicht_interessant")

    def test_schaetzung_wird_nach_dem_kauf_aufgeloest(self):
        self.assertEqual(self.s.befehl({"art": "schaetzen", "angebot": self.s.angebote[0]["id"], "wert_cent": 0})["grund"],
                         "wert_ungueltig")
        self.s.konfig["stellplaetze"] = None
        self.s.kasse_cent = 10 ** 9
        gekauft = False
        for _ in range(20):
            for a in list(self.s.angebote):
                self.s.befehl({"art": "schaetzen", "angebot": a["id"], "wert_cent": a["marktwert_cent"] + 50_000})
                if self.s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]}).get("fahrzeug"):
                    gekauft = True
                    break
            if gekauft:
                break
            for _ in range(self.s.faktor):
                self.s.schritt()
        self.assertTrue(gekauft)
        e = next(e for e in reversed(self.s.protokoll.ereignisse) if e["id"] == "wertschaetzung_aufgeloest")
        self.assertGreater(e["parameter"]["abweichung_prozent"], 0)

    def test_notloesung_ist_billig_und_haelt_nicht(self):
        p = next(x for x in self.s.bestand if any(v >= 3 for v in x["fahrzeug"]["zustand"].values()))
        bt = next(b for b, v in sorted(p["fahrzeug"]["zustand"].items()) if v >= 3)
        not_, std = self.s.werkstatt_angebot(p["id"], bt, "notloesung"), self.s.werkstatt_angebot(p["id"], bt, "standard")
        self.assertLess(not_["kosten_cent"], std["kosten_cent"])
        self.assertEqual(self.s.befehl({"art": "reparieren", "fahrzeug": p["id"], "bauteil": bt, "qualitaet": "gold"})["grund"],
                         "qualitaet_unbekannt")
        self.assertTrue(self.s.befehl({"art": "reparieren", "fahrzeug": p["id"], "bauteil": bt, "qualitaet": "notloesung"})["ok"])
        for _ in range(7 * 3):
            self.s.schritt()
        self.assertEqual(p["fahrzeug"]["zustand"][bt], 3)
        self.assertGreaterEqual(p["fahrzeug"]["notloesungen"], 1)

    def test_anzeige_hilfen_aendern_nichts(self):
        vorher = self.s.protokoll.pruefsumme()
        for a in self.s.angebote:
            info = self.s.angebot_info(a["id"])
            self.assertLessEqual(len(info["floskeln"]), 3)
            self.assertTrue(all(f in {x["id"] for x in self.s.inspektion["anzeigenfloskeln"]} for f in info["floskeln"]))
        p = self.s.bestand[0]
        z = self.s.auszeichnung(p["id"], 1_000_000)
        self.assertEqual(z["bleibt_cent"], z["spanne_cent"] - z["reparatur_cent"] - z["steuer_cent"]
                         - z["standkosten_cent"] - z["gewaehrleistung_cent"])
        self.assertLess(z["markt_von_cent"], z["markt_bis_cent"])
        self.assertEqual(self.s.protokoll.pruefsumme(), vorher)


class Verhandlungsbildschirm(unittest.TestCase):
    """gespraech_ansicht (03 Abschnitt 4.4): nur lesen, Budget schaerft sich, Zugabe zeigt ihre Kosten vorab."""

    def test_ansicht(self):
        s, g = _spiel_mit_kunde()
        vorher = s.protokoll.pruefsumme()
        a = s.gespraech_ansicht(g["id"])
        self.assertEqual(s.protokoll.pruefsumme(), vorher, "Ansehen aendert nichts")
        self.assertEqual(a["typ"], "", "der Typ zeigt sich erst nach der Bedarfsfrage")
        self.assertEqual(len(a["belege"]), len(S.V.ALLE_BELEGE))
        weit = a["budget_bis_cent"] - a["budget_von_cent"]
        s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "bedarf"})
        b = s.gespraech_ansicht(g["id"])
        self.assertNotEqual(b["typ"], "")
        self.assertLess(b["budget_bis_cent"] - b["budget_von_cent"], weit, "die Bedarfsfrage schaerft die Spanne")
        self.assertLessEqual(b["budget_von_cent"], S.cent(g["lage"].kunde.budget_eur))
        self.assertGreaterEqual(b["budget_bis_cent"], S.cent(g["lage"].kunde.budget_eur))
        zugabe = b["naechste_zugabe"]
        if zugabe:
            aufwand = g["spiel"].zugestaendnis_aufwand
            s.befehl({"art": "gespraech", "verhandlung": g["id"], "zug": "zugabe"})
            self.assertEqual(S.cent(g["spiel"].zugestaendnis_aufwand - aufwand), zugabe["aufwand_cent"],
                             "die angezeigten Kosten sind die tatsaechlichen")


INSPEKTION = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "inspektion.json"), encoding="utf-8"))


class Diagnose(unittest.TestCase):
    """Diagnose-Meisterschaft, Pruefschritte und Pruefroutinen (K9, AP17, Vorschlag Claude)."""

    def spiel(self, konfig=None, seed="diag"):
        return S.Spiel(seed, MODELL, KANON_KERN, dict(konfig or SPIELMODUS), QUESTS, VERHANDLUNG)

    def angebot_mit(self, s, muster):
        for _ in range(7 * 60):
            for a in s.angebote:
                if muster in s.betrug_offen(a["fahrzeug"]) and a["fahrzeug"]["einkaufsquelle"] not in S.OHNE_WERKSTATT:
                    return a
            s.schritt()
        self.fail("kein Angebot mit " + muster)

    def test_konstanten_wie_inspektion(self):
        muster = {b["id"]: b for b in INSPEKTION["betrugsmuster"]}
        for m, liste in S.BETRUGSHINWEISE.items():
            daten = muster[m]["hinweise"]
            for i, h in enumerate(daten):
                self.assertEqual(liste[i], (h["pruefschritt"], h["erkennbarkeit_prozent"], h["art"]), f"{m} {i}")
            self.assertEqual(liste[len(daten):], [("historienabgleich", 70, "messbar")], "Historienabgleich als Gegenprobe")
        self.assertEqual(S.UNFALL_VERSCHWIEGEN_PROZENT, muster["unfall_verschwiegen"]["haeufigkeit_prozent"])
        schritte = {p["id"]: p for p in INSPEKTION["pruefschritte"]}
        for sid, p in S.PRUEFSCHRITTE.items():
            self.assertEqual(p["kosten_eur"], schritte[sid]["kosten_eur"], sid)
            self.assertEqual(p["minuten"], schritte[sid]["dauer_minuten"], sid)
            for bt, t in p["treffer"].items():
                self.assertIn(bt, schritte[sid]["deckt_auf"])
                self.assertEqual(t, schritte[sid]["trefferwahrscheinlichkeit"])
        self.assertEqual(S.KALTSTART_TREFFER, {bt: schritte["kaltstart"]["trefferwahrscheinlichkeit"]
                                               for bt in ("motor", "elektrik")})
        routinen = {r["id"]: r for r in INSPEKTION["pruefroutinen"]}
        for r in S.PRUEFROUTINEN.values():
            self.assertEqual(r["zeitgewinn_prozent"], routinen[r["id"]]["zeitgewinn_prozent"])
        for r in S.PRUEFROUTINEN.values():
            self.assertEqual(r["minuten"], sum(schritte[x]["dauer_minuten"] for x in routinen[r["id"]]["schritte"]))
        self.assertEqual(list(S.DIAGNOSEBONUS), [st["diagnosebonus"] for st in INSPEKTION["meisterschaft"]["stufen"]])

    def test_ohne_schalter_wie_vorher(self):
        s = self.spiel(S.SPIELMODUS_V4)
        a = s.angebote[0]
        self.assertEqual(s.befehl({"art": "pruefschritt", "angebot": a["id"], "schritt": "papierpruefung"})["grund"],
                         "nicht_vorgesehen")
        self.assertNotIn("diagnose", s.schnappschuss(), "aeltere Staende bleiben byte-gleich")
        for _ in range(7 * 40):
            for x in s.angebote:
                self.assertNotIn("unfall_verschwiegen", s.betrug_offen(x["fahrzeug"]))
            s.schritt()

    def test_lackschicht_weist_unfall_nach_und_senkt_forderung(self):
        s = self.spiel()
        a = self.angebot_mit(s, "unfall_verschwiegen")
        f = a["fahrzeug"]
        forderung = a["forderung_cent"]
        r = s.befehl({"art": "pruefschritt", "angebot": a["id"], "schritt": "lackschichtmessung"})
        self.assertTrue(r["ok"])
        self.assertEqual(r["kosten_cent"], 2900)
        if "unfall_verschwiegen_2" in a.get("hinweise", []):
            self.assertTrue(f["unfall_offengelegt"])
            self.assertEqual(a["betrug_erkannt"], ["unfall_verschwiegen"])
            faktor = MODELL["historie"]["unfall_deklariert"][f["unfall"]]
            self.assertEqual(a["forderung_cent"], round(forderung * faktor))
            ids = [e["id"] for e in r["ereignisse"]]
            self.assertIn("hinweis_erkannt", ids)
            self.assertIn("unfallschaden_verschwiegen_entdeckt", ids)
            self.assertIn("gegenprobe_durchgefuehrt", ids)
        self.assertEqual(s.befehl({"art": "pruefschritt", "angebot": a["id"], "schritt": "lackschichtmessung"})["grund"],
                         "schon_geprueft")

    def test_hinweise_finden_betrug_oft_genug(self):
        """Ueber viele Angebote: Sichtpruefung, Papiere, Historie und Messung decken die meisten Faelle auf."""
        s = self.spiel(konfig=dict(SPIELMODUS, einkaufsauswahl=False), seed="diag-quote")  # AP143: misst nicht die Einkaufsauswahl
        gefunden = gesamt = 0
        for _ in range(7 * 50):
            for a in list(s.angebote):
                if s.betrug_offen(a["fahrzeug"]) and not a.get("geprueft") and \
                        a["fahrzeug"]["einkaufsquelle"] not in S.OHNE_WERKSTATT:
                    gesamt += 1
                    s.uhr_minuten = S.TAGESUHR["beginn"]
                    s.kasse_cent = max(s.kasse_cent, 100000)
                    s.befehl({"art": "pruefen", "angebot": a["id"]})
                    for schritt in ("papierpruefung", "historienabgleich", "lackschichtmessung", "fehlerspeicher"):
                        s.befehl({"art": "pruefschritt", "angebot": a["id"], "schritt": schritt})
                    gefunden += 1 if a.get("betrug_erkannt") else 0
            s.schritt()
        self.assertGreater(gesamt, 10)
        self.assertGreater(gefunden * 100, 85 * gesamt, f"{gefunden} von {gesamt}")

    def test_stufen_steigen_nur_mit_quote_und_fallen_nie(self):
        s = self.spiel()
        def kauf(erkannt, betrug_offen=False):
            a = {"id": "a999", "fahrzeug": {"zustand": {"motor": 3, "lack": 3}, "tacho_manipuliert": betrug_offen},
                 "geprueft_bauteile": ["motor", "lack"] if erkannt else []}
            s._diagnose_kauf(a)
        for _ in range(4):
            kauf(True)
        self.assertEqual(s.diagnose["stufe"], 1, "vier Kaeufe reichen nicht")
        kauf(True)
        self.assertEqual(s.diagnose["stufe"], 2)
        self.assertEqual(s.protokoll.ereignisse[-1]["id"], "meisterschaftsstufe_erreicht")
        self.assertEqual(s._mit_bonus(75), 81)
        self.assertEqual(s._mit_bonus(95), 97, "nie ueber 97")
        for _ in range(20):
            kauf(False)
        self.assertEqual(s.diagnose["stufe"], 2, "faellt nicht")
        s2 = self.spiel()
        for _ in range(40):
            s2.diagnose["kaeufe"] += 0
            a = {"id": "a998", "fahrzeug": {"zustand": {"motor": 3}}, "geprueft_bauteile": ["motor"]}
            s2._diagnose_kauf(a)
        self.assertEqual(s2.diagnose["stufe"], 5, "Quote 100 und Serie 40")
        s3 = self.spiel()
        for _ in range(30):
            s3._diagnose_kauf({"id": "a997", "fahrzeug": {"zustand": {"motor": 2}}})
        self.assertEqual(s3.diagnose["stufe"], 1, "ohne Maengel keine Quote: Menge allein bringt nichts")

    def test_routinen_freischalten_und_ausfuehren(self):
        s = self.spiel()
        a = s.angebote[0]
        self.assertEqual(s.befehl({"art": "pruefroutine", "angebot": a["id"], "routine": "kurz"})["grund"],
                         "routine_gesperrt")
        s.diagnose["besichtigungen"] = 10
        self.assertEqual(s.diagnose_ansicht()["routinen"], ["kurz"])
        uhr = s.uhr_minuten
        r = s.befehl({"art": "pruefroutine", "angebot": a["id"], "routine": "kurz"})
        self.assertTrue(r["ok"], r)
        self.assertEqual(s.uhr_minuten - uhr - s._wegzeit(a), 21, "28 Minuten minus 25 Prozent")
        self.assertTrue(a["geprueft"])
        self.assertIn("kaltstart", a["schritte"])
        self.assertEqual(s.diagnose["besichtigungen"], 11)
        self.assertIn("pruefroutine_angewendet", [e["id"] for e in r["ereignisse"]])
        self.assertEqual(s.befehl({"art": "pruefroutine", "angebot": a["id"], "routine": "kurz"})["grund"], "schon_geprueft")
        s.diagnose["besichtigungen"] = 30
        self.assertEqual(s.diagnose_ansicht()["routinen"], ["kurz"], "Hausrunde braucht Stufe 3")
        s.diagnose["stufe"] = 3
        b = next(x for x in s.angebote if not x.get("geprueft") and x["fahrzeug"]["einkaufsquelle"] not in S.OHNE_PROBEFAHRT)
        r = s.befehl({"art": "pruefroutine", "angebot": b["id"], "routine": "haus"})
        self.assertTrue(r["ok"], r)
        self.assertTrue(b.get("probefahrt"))
        self.assertIn("papierpruefung", b["schritte"])

    def test_schnappschuss_mit_diagnose(self):
        s = self.spiel()
        s.diagnose["besichtigungen"] = 7
        s.diagnose["fenster"] = [[1, 2]]
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.diagnose, s.diagnose)
        self.assertEqual(geladen.schnappschuss(), s.schnappschuss())


class ZulassungUndSchrott(unittest.TestCase):
    """Zulassungsstelle (rotes Kennzeichen) und Schrottplatz (AP18, Vorschlag Claude)."""

    def spiel(self):
        return S.Spiel("zulassung", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)

    def test_rotes_kennzeichen_spart_kurzzeitkennzeichen_ein_jahr(self):
        s = self.spiel()
        self.assertNotIn("haendlerkennzeichen_bis", s.schnappschuss(), "ohne Kennzeichen byte-gleich")
        kasse = s.kasse_cent
        r = s.befehl({"art": "haendlerkennzeichen"})
        self.assertTrue(r["ok"])
        self.assertEqual(kasse - s.kasse_cent, 60000)
        self.assertEqual(s.uhr_minuten, S.TAGESUHR["beginn"] + 45)
        self.assertEqual(s.befehl({"art": "haendlerkennzeichen"})["grund"], "schon_vorhanden")
        jahr = 12 * MODELL["zeit"]["markttage_je_marktmonat"]
        self.assertEqual(s.haendlerkennzeichen_bis, jahr - 1)
        a = None
        for _ in range(7 * 80):
            a = next((x for x in s.angebote if not x["fahrzeug"].get("hu_gueltig", True)
                      and x["fahrzeug"]["einkaufsquelle"] not in S.OHNE_PROBEFAHRT), None)
            if a:
                break
            s.schritt()
        self.assertIsNotNone(a, "Angebot ohne HU")
        if s.haendlerkennzeichen_gilt():
            s.uhr_minuten = S.TAGESUHR["beginn"]
            self.assertEqual(s.befehl({"art": "probefahrt", "angebot": a["id"]})["kosten_cent"], 0)
        s.markttag = s.haendlerkennzeichen_bis + 1
        self.assertFalse(s.haendlerkennzeichen_gilt(), "nach einem Jahr abgelaufen")
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.haendlerkennzeichen_bis, s.haendlerkennzeichen_bis)

    def test_verschrotten_zahlt_schrottwert(self):
        s = self.spiel()
        p = min(s.bestand, key=lambda x: s.grosshandel_gebot_cent(x["id"]))
        gebot = s.schrott_gebot_cent(p["id"])
        wert = P.marktwert(s._fahrzeug(p["fahrzeug"]), s._tag(), s.markt, modell=MODELL, kanon=s.kanon)
        self.assertEqual(gebot, S.cent(wert["schrottwert_eur"]))
        self.assertGreaterEqual(gebot, 25000, "K1 schrottwert_min_eur")
        kasse = s.kasse_cent
        r = s.befehl({"art": "verschrotten", "fahrzeug": p["id"]})
        self.assertTrue(r["ok"])
        self.assertEqual(s.kasse_cent - kasse, gebot)
        self.assertNotIn(p, s.bestand)
        self.assertEqual(r["ereignisse"][-1]["id"], "fahrzeug_verschrottet")
        self.assertEqual(s.befehl({"art": "verschrotten", "fahrzeug": p["id"]})["grund"], "fahrzeug_unbekannt")


class Spielfigur(unittest.TestCase):
    """Charakter-Editor (AP20): einmal vor dem ersten Markttag, Herkunft wirkt sofort."""

    FIGUR = {"art": "spielfigur", "vorname": "Ada", "nachname": "Probe", "anrede": "keine",
             "aussehen": {"haut": 1, "haar": 2, "kleidung": 3}, "startauto": "kleinwagen"}

    def spiel(self):
        return S.Spiel("figur", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)

    def test_aussehen_mehr_felder_und_spaeter_aendern(self):
        s = self.spiel()
        neu = {"haut": 9, "haar": 9, "kleidung": 2, "figur": 12, "hose": 9, "schuhe": 0, "groesse": 184, "statur": 2}
        self.assertEqual(s.befehl({"art": "aussehen", "aussehen": neu})["grund"], "keine_figur")
        s.befehl(dict(self.FIGUR, herkunft="verkauf"))
        self.assertEqual(s.charakter["aussehen"], {"haut": 1, "haar": 2, "kleidung": 3})
        kasse, ruf = s.kasse_cent, s.ruf_kaeufer
        self.assertTrue(s.befehl({"art": "aussehen", "aussehen": neu})["ok"])
        self.assertEqual((s.charakter["aussehen"], s.charakter["vorname"]), (neu, "Ada"))
        self.assertEqual((s.kasse_cent, s.ruf_kaeufer), (kasse, ruf))
        for falsch in ({"haut": 1}, dict(neu, groesse=120), dict(neu, statur=3), dict(neu, figur=-1), None):
            self.assertEqual(s.befehl({"art": "aussehen", "aussehen": falsch})["grund"], "aussehen_ungueltig")
        self.assertEqual(s.charakter["aussehen"], neu)

    def test_herkuenfte(self):
        s = self.spiel()
        kasse = s.kasse_cent
        self.assertTrue(s.befehl(dict(self.FIGUR, herkunft="kaufmann"))["ok"])
        self.assertEqual(s.kasse_cent - kasse, 300_000)
        self.assertEqual(s.befehl(dict(self.FIGUR, herkunft="kaufmann"))["grund"], "schon_festgelegt")
        s = self.spiel()
        s.befehl(dict(self.FIGUR, herkunft="werkstatt"))
        self.assertEqual(s.diagnose["stufe"], 2)
        s = self.spiel()
        s.befehl(dict(self.FIGUR, herkunft="verkauf"))
        self.assertEqual(s.ruf_kaeufer, 5)
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.charakter["vorname"], "Ada")

    def test_ungueltig_und_nur_am_anfang(self):
        s = self.spiel()
        self.assertEqual(s.befehl(dict(self.FIGUR, herkunft="adel"))["grund"], "auswahl_ungueltig")
        self.assertEqual(s.befehl(dict(self.FIGUR, herkunft="verkauf", vorname=""))["grund"], "name_ungueltig")
        self.assertEqual(s.befehl(dict(self.FIGUR, herkunft="verkauf", aussehen={"haut": 12, "haar": 0, "kleidung": 0}))
                         ["grund"], "aussehen_ungueltig")
        self.assertNotIn("charakter", s.schnappschuss())
        s.schritt()
        self.assertEqual(s.befehl(dict(self.FIGUR, herkunft="verkauf"))["grund"], "schon_festgelegt")


class ZumVerkaeuferFahren(unittest.TestCase):
    """AP22: wer selbst hingefahren ist, zahlt beim Ansehen keine Wegzeit mehr."""

    def test_besucht_ohne_wegzeit(self):
        s = S.Spiel("besuch", MODELL, KANON_KERN, dict(SPIELMODUS, einkaufsauswahl=False), QUESTS, VERHANDLUNG)  # AP143: misst nicht die Einkaufsauswahl
        a = s.angebote[0]
        self.assertTrue(s.befehl({"art": "angebot_besuchen", "angebot": a["id"], "wegzeit_minuten": 18})["ok"])
        self.assertEqual(s.uhr_minuten, S.TAGESUHR["beginn"], "die Fahrzeit bucht die Welt selbst")
        self.assertEqual(s.befehl({"art": "angebot_besuchen", "angebot": a["id"]})["grund"], "schon_besucht")
        s.befehl({"art": "pruefen", "angebot": a["id"]})
        self.assertEqual(s.uhr_minuten, S.TAGESUHR["beginn"] + S.TAGESUHR["minuten"]["pruefen"], "ohne Wegzeit")
        self.assertEqual(s.befehl({"art": "angebot_besuchen", "angebot": "a999"})["grund"], "angebot_unbekannt")


class BauEngine(unittest.TestCase):
    """AP26: Ausbaustufen aus K10 mit Voraussetzungen, Bauzeit, Flaeche und Wirkung."""

    BETRIEB = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "betrieb.json"), encoding="utf-8"))

    def spiel(self):
        s = S.Spiel("bau", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_flaeche_wie_k10_ausbaustaende(self):
        for stand in self.BETRIEB["ausbaustaende"]:
            s = self.spiel()
            s.ausbau["fertig"] = list(stand["alle_stufen"])
            s.ausbau["grundstueck_qm10"] = round(stand["grundstueck_qm"] * 10)
            self.assertEqual(s.freie_flaeche_qm10(), round(stand["freie_flaeche_qm"] * 10), stand["id"])
            self.assertEqual(s.ausbau_summe("stellplaetze"), stand["stellplaetze"], stand["id"])
            self.assertEqual(s.ausbau_summe("hebebuehnen"), stand["hebebuehnen"], stand["id"])

    def test_bauen_dauert_und_wirkt(self):
        s = self.spiel()
        self.assertEqual(s.stellplatz_grenze(), 7)
        r = s.befehl({"art": "ausbauen", "stufe": "achter_ausstellungsplatz"})
        self.assertEqual(r["kosten_cent"], 18000)
        self.assertEqual(s.ausbau_status("achter_ausstellungsplatz"), "im_bau")
        self.assertEqual(s.befehl({"art": "ausbauen", "stufe": "reihe_bestand_mitte_west"})["grund"], "voraussetzung")
        s.befehl({"art": "ausbauen", "stufe": "hofschild_strasse"})
        self.assertEqual(s.befehl({"art": "ausbauen", "stufe": "buero_aktenablage"})["grund"], "baustellen_voll")
        while s.ausbau["baustellen"]:
            s.schritt()
        self.assertEqual(s.stellplatz_grenze(), 8)
        self.assertEqual(s.ausbau_summe("kundenstrom_prozent"), 8)
        ids = [e["id"] for e in s.protokoll.ereignisse]
        self.assertIn("ausbau_abgeschlossen", ids)
        self.assertIn("stellplatz_gebaut", ids)

    def test_flaeche_ist_die_harte_grenze(self):
        s = self.spiel()
        s.ausbau["fertig"] = [x["id"] for x in self.BETRIEB["ausbaustufen"] if x["id"] not in (
            "nachbargrundstueck_gekauft", "reihe_nachbar_sued", "reihe_nachbar_nord", "reihe_nachbar_ost",
            "werkstatt_anbau", "hebebuehne_vier", "aufbereitungsplatz_halle", "ozonplatz", "fotoplatz",
            "nebengebaeude", "sozialraum", "teilelager_raum", "altgarage_umgebaut", "schauraum_rohbau",
            "schauraum_glasfront", "schauraum_wartebereich", "buero_anbau")]
        s.ausbau["grundstueck_qm10"] = 2000  # kuenstlich klein
        self.assertEqual(s.befehl({"art": "ausbauen", "stufe": "schauraum_rohbau"})["grund"], "kein_platz")
        self.assertEqual(s.protokoll.ereignisse[-1]["id"], "flaeche_erschoepft")

    def test_hebebuehnen_begrenzen_die_werkstatt(self):
        s = self.spiel()
        for p in s.bestand[:3]:
            p["fahrzeug"]["zustand"]["motor"] = 4
            s.befehl({"art": "reparieren", "fahrzeug": p["id"], "bauteil": "motor", "qualitaet": "standard"})
        self.assertGreaterEqual(len(s.werkstatt), 2)
        rest = [w["rest_markttage"] for w in s.werkstatt]
        s.schritt()
        self.assertEqual(sum(1 for w, r in zip(s.werkstatt, rest) if w["rest_markttage"] < r), 1, "eine Hebebuehne")

    def test_godot_daten_aktuell(self):
        import ausbau_daten as AD
        self.assertEqual(AD.main(["--pruefe"]), 0)

    def test_betriebsfuehrung_aus_daten_mit_quelle(self):
        """Datenschuld AP29 bis AP34: die Zahlen kommen aus daten/betriebsfuehrung.json, jeder Bereich mit _quelle."""
        import json
        import ausbau_daten as AD
        bf = json.load(open(AD.BETRIEBSFUEHRUNG, encoding="utf-8"))
        for bereich in ("zweigbetrieb", "personal", "verkaufsprodukte", "inserate", "einkauf", "kundenwerkstatt"):
            self.assertTrue(bf[bereich].get("_quelle"), bereich)
        self.assertEqual(S.HOFLEITUNG_EUR_MONAT, bf["zweigbetrieb"]["hofleitung_eur_monat"])
        self.assertEqual(S.PERSONAL["aufschlag_prozent"], bf["personal"]["aufschlag_prozent"])
        self.assertEqual(list(S.WERBUNG), bf["inserate"]["werbung"])
        self.assertEqual(S.EINKAUF["paket_rabatt_promille"], bf["einkauf"]["paket_rabatt_promille"])
        self.assertEqual(S.KUNDENARBEIT_TAGE, bf["kundenwerkstatt"]["arbeit_tage"])
        self.assertEqual(S.BANK["mindest_verkaeufe"], bf["verkaufsprodukte"]["bank"]["mindest_verkaeufe"])


class ImmobilienEngine(unittest.TestCase):
    """AP28: Grundstuecke kaufen, pachten, verpachten, verkaufen; Abstellplaetze, Beleihung, Grundsteuer."""

    def spiel(self):
        s = S.Spiel("immo", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_daten_wie_weltkarte(self):
        karte = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "weltkarte.json"), encoding="utf-8"))
        orte = {o["id"]: o for o in karte["grundstuecke"]["orte"]}
        self.assertEqual(sorted(orte), sorted(list(S.GRUNDSTUECKE) + list(S.GRUNDSTUECKE_MARKT)))
        self.assertTrue(all(orte[g].get("markt") for g in S.GRUNDSTUECKE_MARKT))
        for gid, g in dict(S.GRUNDSTUECKE, **S.GRUNDSTUECKE_MARKT).items():
            o = orte[gid]
            self.assertEqual(g["qm"], o["breite"] * o["tiefe"], gid)
            for k in ("eur_qm", "nutzung", "plaetze", "gebaeude_eur"):
                self.assertEqual(g[k], o[k], gid + " " + k)

    def test_kauf_mit_nebenkosten_und_abstellflaeche(self):
        s = self.spiel()
        vorher, linie = s.stellplatz_grenze(), s.kreditlinie_cent()
        r = s.befehl({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "kaufen"})
        self.assertEqual(r["kosten_cent"], 650 * 95 * 100 * 1065 // 1000)
        self.assertEqual(s.stellplatz_grenze(), vorher + 20)
        self.assertEqual(s.kreditlinie_cent() - linie, 650 * 95 * 100 * 480 // 1000)
        s.befehl({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "verpachten"})
        self.assertEqual(s.stellplatz_grenze(), vorher, "verpachtet: keine eigenen Plaetze mehr")

    def test_volle_abstellflaeche_bleibt(self):
        s = self.spiel()
        s.befehl({"art": "grundstueck", "grundstueck": "halle_lindhafen", "aktion": "pachten"})
        while len(s.bestand) < s.stellplatz_grenze():
            s.bestand.append(dict(s.bestand[0], id="f%d" % (100 + len(s.bestand))))
        self.assertEqual(s.befehl({"art": "grundstueck", "grundstueck": "halle_lindhafen", "aktion": "pacht_beenden"})["grund"],
                         "abstellflaeche_belegt")

    def test_pacht_monatlich_grundsteuer_jaehrlich(self):
        s = self.spiel()
        s.befehl({"art": "grundstueck", "grundstueck": "halle_lindhafen", "aktion": "pachten"})
        kasse = s.kasse_cent
        for _ in range(28):
            s.schritt()
        pacht = [e for e in s.protokoll.ereignisse if e["id"] == "pacht_abgerechnet"]
        self.assertEqual(len(pacht), 1)
        self.assertEqual(pacht[0]["parameter"]["zahlung_eur"], round((1200 * 140 + 60000) * 50 / 1000 / 12))
        while s.markttag < 336:
            s.schritt()
        self.assertIn("grundsteuer_gezahlt", [e["id"] for e in s.protokoll.ereignisse])
        self.assertLess(s.kasse_cent, kasse)
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.immobilien, s.immobilien)


class Zweigbetriebe(unittest.TestCase):
    """AP29: Zweigbetrieb bauen, Autos ueberstellen, eigene Plaetze, Nachfrage, Standkosten, Hofleitung."""

    def spiel(self, offen=True):
        s = S.Spiel("zweig", MODELL, KANON_KERN, dict(SPIELMODUS, rangaufstieg=False), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        if offen:
            s.zweig["offen"].append("zweigbetrieb_grauthal")
        return s

    def auto(self, s):
        for _ in range(60):
            for a in list(s.angebote):
                r = s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
                if r["ok"] and r.get("gekauft", True):
                    return s.bestand[-1]
            s.schritt()
        self.fail("kein Auto gekauft")

    def test_daten_wie_betrieb_und_welt(self):
        text = open(os.path.join(os.path.dirname(HIER), "daten", "betrieb.json"), encoding="utf-8").read()
        self.assertIn('"vollkosten_eur_je_marktmonat": %d' % S.HOFLEITUNG_EUR_MONAT, text)
        karte = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "weltkarte.json"), encoding="utf-8"))
        self.assertTrue(set(S.STANDORTE) <= {o["id"] for o in karte["orte"]})

    def test_bauen_mit_voraussetzung(self):
        s = self.spiel(offen=False)
        self.assertEqual(s.befehl({"art": "zweigbetrieb", "standort": "zweigbetrieb_grauthal"})["grund"], "voraussetzung")
        s.ausbau["fertig"].append("schauraum_glasfront")
        kasse = s.kasse_cent
        r = s.befehl({"art": "zweigbetrieb", "standort": "zweigbetrieb_grauthal"})
        self.assertTrue(r["ok"], r)
        self.assertEqual(kasse - s.kasse_cent, 340_000 * 100)
        self.assertEqual(s.zweig_status("zweigbetrieb_oberdorne"), "voraussetzung")
        for _ in range(120 * 7):
            s.schritt()
        self.assertEqual(s.zweig["offen"], ["zweigbetrieb_grauthal"])
        self.assertIn("zweigbetrieb_eroeffnet", [e["id"] for e in s.protokoll.ereignisse])
        self.assertEqual(s.zweig_status("zweigbetrieb_oberdorne"), "moeglich")

    def test_ueberstellen_plaetze_und_kosten(self):
        s = self.spiel()
        p = self.auto(s)
        am_hof = s.am_hof()
        kasse = s.kasse_cent
        r = s.befehl({"art": "ueberstellen", "fahrzeug": p["id"], "standort": "zweigbetrieb_grauthal"})
        self.assertTrue(r["ok"], r)
        self.assertEqual(kasse - s.kasse_cent, 9000, "Ueberfuehrung 90 EUR")
        self.assertEqual(s.am_hof(), am_hof - 1)
        self.assertEqual(s.belegt("zweigbetrieb_grauthal"), 1)
        self.assertEqual(s.befehl({"art": "reparieren", "fahrzeug": p["id"], "bauteil": "bremsen"})["grund"], "nicht_am_hof")
        self.assertEqual(s.befehl({"art": "ueberstellen", "fahrzeug": p["id"], "standort": "zweigbetrieb_grauthal"})["grund"],
                         "schon_dort")
        self.assertEqual(s.befehl({"art": "ueberstellen", "fahrzeug": p["id"], "standort": "zweigbetrieb_oberdorne"})["grund"],
                         "standort_unbekannt")
        kasse = s.kasse_cent
        self.assertTrue(s.befehl({"art": "ueberstellen", "fahrzeug": p["id"], "standort": "hof", "selbst": True})["ok"])
        self.assertEqual(kasse, s.kasse_cent, "selbst gefahren kostet nichts")
        self.assertNotIn("standort", p)

    def test_standort_voll(self):
        s = self.spiel()
        p = self.auto(s)
        for i in range(22):
            s.bestand.append(dict(p, id="f%d" % (200 + i), standort="zweigbetrieb_grauthal"))
        self.assertEqual(s.befehl({"art": "ueberstellen", "fahrzeug": p["id"], "standort": "zweigbetrieb_grauthal"})["grund"],
                         "standort_voll")

    def test_standkosten_nach_standort(self):
        s = self.spiel()
        p = {"id": "f1"}
        self.assertEqual(s._standort_satz(p, 700), 700)
        p["standort"] = "zweigbetrieb_grauthal"
        self.assertEqual(s._standort_satz(p, 700), 1100)
        p["standort"] = "zweigbetrieb_oberdorne"
        self.assertEqual(s._standort_satz(p, 700), 600)

    def test_hofleitung_je_marktmonat(self):
        s = self.spiel()
        s.konfig["mitarbeiter"] = False  # ohne Mitarbeiter-Engine: Pauschale der Hofleitung
        while s.markttag < 28:
            s.schritt()
        e = [x for x in s.protokoll.ereignisse if x["id"] == "zweigbetrieb_abgerechnet"]
        self.assertEqual(len(e), 1)
        self.assertEqual(e[0]["parameter"]["kosten_eur"], 4148)

    def test_schnappschuss(self):
        s = self.spiel()
        p = self.auto(s)
        s.befehl({"art": "ueberstellen", "fahrzeug": p["id"], "standort": "zweigbetrieb_grauthal", "selbst": True})
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.zweig, s.zweig)
        self.assertEqual(geladen.belegt("zweigbetrieb_grauthal"), 1)
        alt = S.Spiel("zweig", MODELL, KANON_KERN, dict(S.SPIELMODUS_V7), QUESTS, VERHANDLUNG)
        self.assertNotIn("zweig", alt.schnappschuss(), "aeltere Staende bleiben byte-gleich")
        self.assertEqual(alt.befehl({"art": "zweigbetrieb", "standort": "zweigbetrieb_grauthal"})["grund"],
                         "nicht_vorgesehen")


class Mitarbeiter(unittest.TestCase):
    """AP30: Ausschreiben, Einstellen, Lohn, Lernen, Stimmung, Kuendigung, Wirkung je Rolle, Hofleitung."""

    def spiel(self):
        s = S.Spiel("personal", MODELL, KANON_KERN, dict(SPIELMODUS, rangaufstieg=False), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def einstellen(self, s, rolle, **extra):
        r = s.befehl(dict({"art": "ausschreiben", "rolle": rolle}, **extra))
        self.assertTrue(r["ok"], r)
        r = s.befehl({"art": "einstellen", "bewerber": r["bewerber"][0]})
        self.assertTrue(r["ok"], r)
        return s._mitarbeiter(r["mitarbeiter"])

    def test_ausschreiben_und_lebenslauf(self):
        s = self.spiel()
        r = s.befehl({"art": "ausschreiben", "rolle": "verkaeufer"})
        self.assertTrue(1 <= len(r["bewerber"]) <= 3)
        self.assertEqual(s.befehl({"art": "ausschreiben", "rolle": "verkaeufer"})["grund"], "schon_ausgeschrieben")
        self.assertEqual(s.befehl({"art": "ausschreiben", "rolle": "buchhaltung"})["grund"], "rolle_unbekannt")
        x = s.personal["bewerber"][0]
        lo, hi = S.ROLLEN["verkaeufer"]["spanne_eur"]
        self.assertTrue(lo <= x["wunsch_eur"] <= hi + 200)
        self.assertEqual(s.befehl({"art": "einstellen", "bewerber": x["id"], "gehalt_eur": x["wunsch_eur"] - 50})["grund"],
                         "angebot_zu_niedrig")
        unter = self.spiel()
        r = unter.befehl({"art": "ausschreiben", "rolle": "verkaeufer", "gehalt_eur": lo - 100})
        self.assertEqual(len(r["bewerber"]), 1, "unter dem Band hoechstens ein Bewerber")

    def test_arbeitsplatz_noetig(self):
        s = self.spiel()
        r = s.befehl({"art": "ausschreiben", "rolle": "mechaniker"})
        self.assertEqual(s.befehl({"art": "einstellen", "bewerber": r["bewerber"][0]})["grund"], "kein_arbeitsplatz")
        r = s.befehl({"art": "ausschreiben", "rolle": "aufbereiter"})
        self.assertEqual(s.befehl({"art": "einstellen", "bewerber": r["bewerber"][0]})["grund"], "kein_arbeitsplatz")
        s.ausbau["fertig"] += ["hebebuehne_zwei", "waschplatz_befestigt"]
        self.assertTrue(s.befehl({"art": "einstellen", "bewerber": s.personal["bewerber"][0]["id"]})["ok"])

    def test_lohn_je_marktmonat(self):
        s = self.spiel()
        m = self.einstellen(s, "verkaeufer")
        while s.markttag < 28:
            s.schritt()
        lohn = [e["parameter"] for e in s.protokoll.ereignisse if e["id"] == "lohn_gezahlt"]
        self.assertEqual(len(lohn), 1)
        self.assertEqual(lohn[0]["fixum_eur"], m["gehalt_eur"])
        self.assertEqual(lohn[0]["arbeitgeberaufschlag_eur"], round(m["gehalt_eur"] * 0.22))

    def test_kundenwerkstatt_nie_gewinn(self):
        s = self.spiel()
        s.konfig["kundenwerkstatt"] = False  # die Pauschale gilt nur ohne echte Kundenwerkstatt (AP34)
        s.ausbau["fertig"].append("hebebuehne_zwei")
        m = self.einstellen(s, "mechaniker")
        s.werkstatt.clear()
        while s.markttag < 28:
            s.schritt()
        kunden = sum(e["parameter"]["erloes_eur"] for e in s.protokoll.ereignisse if e["id"] == "kundenwerkstatt_abgerechnet")
        lohn = sum(e["parameter"]["fixum_eur"] + e["parameter"]["arbeitgeberaufschlag_eur"]
                   for e in s.protokoll.ereignisse if e["id"] == "lohn_gezahlt")
        self.assertGreater(kunden, 0)
        self.assertLessEqual(kunden, lohn, "hoechstens kostendeckend")
        del m

    def test_verkaeufer_hebel(self):
        s = self.spiel()
        self.einstellen(s, "verkaeufer")
        self.assertEqual(s.verkaeufer_promille(), 125, "Einarbeitung: halbe Wirkung")
        for _ in range(14):
            s.schritt()
        self.assertEqual(s.verkaeufer_promille(), 250)
        s.personal["stellen"].append(dict(s.personal["stellen"][0], id="m99"))
        s.personal["stellen"].append(dict(s.personal["stellen"][0], id="m98"))
        self.assertEqual(s.verkaeufer_promille(), 500, "zusammen hoechstens 50 Prozent")

    def test_stufe_aus_historie_mit_guetetor(self):
        m = {"vorgaenge": 80, "nacharbeit": 0, "vielfalt": ["a", "b", "c", "d"], "vielfalt_alt": 0}
        self.assertEqual(S.Spiel.stufe(m), 3)
        self.assertEqual(S.Spiel.stufe(dict(m, nacharbeit=13)), 2, "Nacharbeitsquote ueber 15 Prozent")
        self.assertEqual(S.Spiel.stufe(dict(m, vielfalt=["a"])), 1, "zu wenig Vielfalt")

    def test_unter_band_kuendigt(self):
        s = self.spiel()
        m = self.einstellen(s, "verkaeufer")
        s.befehl({"art": "gehalt_aendern", "mitarbeiter": m["id"], "gehalt_eur": 1000})
        while s.markttag < 28 * 4:
            s.schritt()
        e = [x["parameter"] for x in s.protokoll.ereignisse if x["id"] == "mitarbeiter_gekuendigt"]
        self.assertEqual(e[0]["von"], "mitarbeiter")
        self.assertEqual(s.stellen("verkaeufer"), [], "nach der Frist gegangen")

    def test_hofleitung_am_zweigbetrieb(self):
        s = self.spiel()
        s.zweig["im_bau"].append({"standort": "zweigbetrieb_grauthal", "rest_tage": 1, "kosten_cent": 0})
        while s.markttag < 28:
            s.schritt()
        hl = s.stellen("hofleitung")
        self.assertEqual(len(hl), 1)
        self.assertEqual(hl[0]["standort"], "zweigbetrieb_grauthal")
        self.assertNotIn("zweigbetrieb_abgerechnet", [e["id"] for e in s.protokoll.ereignisse], "Lohn statt Pauschale")
        self.assertEqual(s.befehl({"art": "kuendigen", "mitarbeiter": hl[0]["id"]})["grund"], "unverzichtbar")

    def test_schnappschuss(self):
        s = self.spiel()
        self.einstellen(s, "verkaeufer")
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.personal, s.personal)
        alt = S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V8), QUESTS, VERHANDLUNG)
        self.assertNotIn("personal", alt.schnappschuss(), "aeltere Staende bleiben byte-gleich")
        self.assertEqual(alt.befehl({"art": "ausschreiben", "rolle": "verkaeufer"})["grund"], "nicht_vorgesehen")


class Verkaufsplus(unittest.TestCase):
    """AP31: Bankpartner, Finanzierung, Leasing, Zusatzprodukte."""

    def spiel(self):
        s = S.Spiel("plus", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_bank_erst_nach_fuenf_verkaeufen(self):
        s = self.spiel()
        self.assertEqual(s.befehl({"art": "bankpartner"})["grund"], "zu_wenig_umsatz")
        s.verkauft += [{"id": "x"}] * 5
        self.assertTrue(s.befehl({"art": "bankpartner"})["ok"])
        self.assertEqual(s.befehl({"art": "bankpartner"})["grund"], "schon_partner")

    def test_garantie_aus_k1(self):
        s = self.spiel()
        d = s.produkt_daten("garantie")
        self.assertEqual(d["erloes_eur"], (150, 600))
        self.assertEqual((d["aufwand_promille"], d["quote_promille"]), (600, 350))

    def test_zusatz_nur_mit_ertrag_beim_verkauf(self):
        s = self.spiel()
        self.assertTrue(s.befehl({"art": "zusatzprodukt", "produkt": "zulassung", "an": True})["ok"])
        self.assertEqual(s.befehl({"art": "zusatzprodukt", "produkt": "zulassung", "an": True})["grund"], "unveraendert")
        kasse = s.kasse_cent
        for _ in range(7):
            s.schritt()
        zusatz = [e for e in s.protokoll.ereignisse if e["id"] == "zusatzprodukt_verkauft"]
        verkauf = [e for e in s.protokoll.ereignisse if e["id"] == "fahrzeug_verkauft"]
        self.assertLessEqual(len(zusatz), len(verkauf), "Zusatzertrag nur mit einem Verkauf")
        del kasse

    def test_winterraeder_nur_im_winter(self):
        s = self.spiel()
        s.verkaufsplus["produkte"] = ["winterraeder"]
        tag = s._tag()
        for monat, erwartet in ((7, 0), (12, None)):
            vorher = len(s.protokoll.ereignisse)
            for i in range(40):  # 40 Kaeufer: im Juli keiner, im Dezember etwa jeder fuenfte
                s._verkaufsplus_abschluss({"id": "f1"}, None, f"k{monat}-{i}", type(tag)(1, 0, monat, 1))
            neu = len(s.protokoll.ereignisse) - vorher
            if erwartet == 0:
                self.assertEqual(neu, 0)
            else:
                self.assertGreater(neu, 0)

    def test_schnappschuss(self):
        s = self.spiel()
        s.befehl({"art": "zusatzprodukt", "produkt": "garantie", "an": True})
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.verkaufsplus, s.verkaufsplus)
        alt = S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V9), QUESTS, VERHANDLUNG)
        self.assertNotIn("verkaufsplus", alt.schnappschuss())


class Inserate(unittest.TestCase):
    """AP32: Inserat gestalten, Sichtbarkeit, Gebuehren, Werbung."""

    def spiel(self):
        s = S.Spiel("inserat", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def auto(self, s):
        for _ in range(60):
            for a in list(s.angebote):
                r = s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
                if r["ok"] and r.get("gekauft", True):
                    return s.bestand[-1]
            s.schritt()
        self.fail("kein Auto")

    def test_neu_gekauft_ohne_inserat(self):
        s = self.spiel()
        p = self.auto(s)
        self.assertEqual((p["fahrzeug"]["fotos"], p["fahrzeug"]["kanaele"]), (0, ["hof"]))
        self.assertEqual(s.sichtbarkeit_promille(p), 163)
        s.uhr_minuten = S.TAGESUHR["beginn"]
        r = s.befehl({"art": "inserat_gestalten", "fahrzeug": p["id"], "kanaele": ["hof", "onlineboerse"],
                      "fotos": "sorgfaeltig", "beschreibung": True})
        self.assertEqual(r["sichtbarkeit_promille"], 1000, "Referenzinserat K1")
        self.assertEqual(s.uhr_minuten, S.TAGESUHR["beginn"] + 30)

    def test_regeln(self):
        s = self.spiel()
        p = self.auto(s)
        self.assertEqual(s.befehl({"art": "inserat_gestalten", "fahrzeug": p["id"], "kanaele": ["onlineboerse"]})["grund"],
                         "kanaele_ungueltig")
        self.assertEqual(s.befehl({"art": "inserat_gestalten", "fahrzeug": p["id"], "fotos": "profi"})["grund"],
                         "kein_fotoplatz")
        s.ausbau["fertig"].append("fotoplatz")
        s.uhr_minuten = S.TAGESUHR["beginn"]
        r = s.befehl({"art": "inserat_gestalten", "fahrzeug": p["id"], "kanaele": ["hof", "onlineboerse"], "fotos": "profi",
                      "beschreibung": True})
        self.assertEqual(r["sichtbarkeit_promille"], 1150)

    def test_gebuehren_und_werbung_je_monat(self):
        s = self.spiel()
        s.bestand[0]["inserat_cent"] = 1_000_000  # geerbt, mit Onlineboerse
        self.assertTrue(s.befehl({"art": "werbung", "stufe": 1})["ok"])
        while s.markttag < 28:
            s.schritt()
        w = [e["parameter"] for e in s.protokoll.ereignisse if e["id"] == "werbung_abgerechnet"]
        self.assertEqual(w[0]["betrag_eur"], 250)
        self.assertIn("inseratsgebuehren_gezahlt", [e["id"] for e in s.protokoll.ereignisse])

    def test_schnappschuss(self):
        s = self.spiel()
        s.befehl({"art": "werbung", "stufe": 3})
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.werbung, s.werbung)
        self.assertNotIn("werbung", S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V10), QUESTS,
                                            VERHANDLUNG).schnappschuss())


class Einkauf(unittest.TestCase):
    """AP33: Einkaufsauftrag, Einkaeufer, Pakete der Leasinggesellschaft."""

    def spiel(self):
        s = S.Spiel("einkauf", MODELL, KANON_KERN, dict(SPIELMODUS, rangaufstieg=False), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_auftrag_pruefen(self):
        s = self.spiel()
        self.assertEqual(s.befehl({"art": "einkaufsauftrag", "segmente": ["xyz"], "max_preis_eur": 9000,
                                   "max_km": 1})["grund"], "segment_unbekannt")
        self.assertTrue(s.befehl({"art": "einkaufsauftrag", "max_preis_eur": 9000, "max_km": 150000})["ok"])
        self.assertEqual(s.einkauf["auftrag"]["reserve_eur"], 5000)

    def test_paket_montags_mit_rabatt(self):
        s = self.spiel()
        while s.markttag < 7:
            s.schritt()
        self.assertEqual(len(s.einkauf["pakete"]), 0, "erst am naechsten Montag")
        while s.markttag < 7 * 8:
            s.schritt()
        x = s.einkauf["pakete"][-1]
        self.assertTrue(3 <= len(x["autos"]) <= 5)
        self.assertEqual(x["preis_cent"], S.K.teile_gerundet(x["summe_cent"] * 920, 1000))
        for a in x["autos"]:
            self.assertEqual(a["fahrzeug"]["einkaufsquelle"], "leasingrueckgabe")
            self.assertTrue(2.0 <= a["fahrzeug"]["alter_jahre"] < 4.0)

    def test_paket_nur_mit_platz_und_ganz(self):
        s = self.spiel()
        while not s.einkauf["pakete"]:
            s.schritt()
        x = s.einkauf["pakete"][-1]
        while not s.hof_voll():
            s.bestand.append(dict(s.bestand[0], id="f%d" % (300 + len(s.bestand))))
        self.assertEqual(s.befehl({"art": "paket_kaufen", "paket": x["id"]})["grund"], "hof_voll")
        s.bestand = s.bestand[:2]
        vorher, kasse = len(s.bestand), s.kasse_cent
        r = s.befehl({"art": "paket_kaufen", "paket": x["id"]})
        self.assertTrue(r["ok"], r)
        self.assertEqual(len(s.bestand) - vorher, len(x["autos"]))
        self.assertEqual(kasse - s.kasse_cent, x["preis_cent"])
        self.assertEqual(sum(p["ek_cent"] for p in s.bestand[vorher:]), x["preis_cent"], "Preis ganz verteilt")

    def test_schnappschuss(self):
        s = self.spiel()
        s.befehl({"art": "einkaufsauftrag", "max_preis_eur": 9000, "max_km": 150000})
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.einkauf, s.einkauf)
        alt = S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V11), QUESTS, VERHANDLUNG)
        self.assertNotIn("einkauf", alt.schnappschuss())
        self.assertEqual(alt.befehl({"art": "ausschreiben", "rolle": "einkaeufer"})["grund"], "rolle_unbekannt")


class Kundenwerkstatt(unittest.TestCase):
    """AP34: Anfragen, Annahme, Vorrang auf der Hebebuehne, Erloes nach K1, Verspaetung."""

    def spiel(self):
        s = S.Spiel("kunde", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def anfrage(self, s):
        for _ in range(7 * 10):
            s.schritt()
            if s.kundenwerkstatt["anfragen"]:
                return s.kundenwerkstatt["anfragen"][0]
        self.fail("keine Anfrage")

    def test_erloes_nach_k1(self):
        s = self.spiel()
        x = self.anfrage(s)
        db = MODELL["servicegeschaeft"]["deckungsbeitrag_je_hebebuehne_je_markttag_eur"] * 100 * x["markttage"]
        self.assertTrue(db * 0.8 <= x["erloes_cent"] <= db * 1.2)

    def test_annehmen_vorrang_und_abschluss(self):
        s = self.spiel()
        x = self.anfrage(s)
        s.uhr_minuten = S.TAGESUHR["beginn"]
        self.assertTrue(s.befehl({"art": "kundenauftrag", "auftrag": x["id"]})["ok"])
        s.werkstatt.append({"id": "w99", "fahrzeug": s.bestand[0]["id"], "bauteil": "bremsen", "kosten_cent": 0,
                            "rest_markttage": 5, "stunden": 1})
        s.schritt()
        self.assertEqual(s.werkstatt[0]["rest_markttage"], 5, "der Kundenauftrag geht vor")
        for _ in range(x["markttage"]):
            s.schritt()
        e = [e["parameter"] for e in s.protokoll.ereignisse if e["id"] == "kundenauftrag_abgeschlossen"]
        self.assertEqual(len(e), 1)
        self.assertTrue(e[0]["puenktlich"])

    def test_verspaetung_kostet(self):
        s = self.spiel()
        x = self.anfrage(s)
        s.uhr_minuten = S.TAGESUHR["beginn"]
        s.befehl({"art": "kundenauftrag", "auftrag": x["id"]})
        w = s.kundenwerkstatt["laufend"][0]
        w["frist_markttag"] = s.markttag  # schon jetzt faellig
        ruf = s.ruf_kaeufer
        while s.kundenwerkstatt["laufend"]:
            s.schritt()
        e = [e["parameter"] for e in s.protokoll.ereignisse if e["id"] == "kundenauftrag_abgeschlossen"][0]
        self.assertFalse(e["puenktlich"])
        self.assertEqual(e["erloes_eur"], round(x["erloes_cent"] * 0.7 / 100))
        self.assertEqual(s.ruf_kaeufer, ruf - 1)

    def test_ablehnen_und_schnappschuss(self):
        s = self.spiel()
        x = self.anfrage(s)
        s.uhr_minuten = S.TAGESUHR["beginn"]
        self.assertTrue(s.befehl({"art": "kundenauftrag", "auftrag": x["id"], "annehmen": False})["ok"])
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.kundenwerkstatt, s.kundenwerkstatt)
        self.assertNotIn("kundenwerkstatt", S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V12), QUESTS,
                                                    VERHANDLUNG).schnappschuss())


class Rangaufstieg(unittest.TestCase):
    """AP35: Nachweise, Aufstieg, Freischaltungen; Zahlen aus daten/fortschritt.json und K1."""

    def spiel(self):
        s = S.Spiel("rang", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 8
        return s

    def test_daten_aus_datei(self):
        roh = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "fortschritt.json"), encoding="utf-8"))
        self.assertEqual(S.FORTSCHRITT["verkaeufe"], roh["aufstieg"]["verkaeufe"])
        self.assertEqual(S.FORTSCHRITT["freischaltungen"]["festanstellung"], "kleinhaendler")

    def test_als_hinterhof_gesperrt(self):
        s = self.spiel()
        self.assertEqual(s.befehl({"art": "ausschreiben", "rolle": "verkaeufer"})["grund"], "rang_zu_niedrig")
        self.assertEqual(s.zweig_status("zweigbetrieb_grauthal"), "rang_zu_niedrig")

    def test_aufstieg_wenn_alles_erfuellt(self):
        s = self.spiel()
        s.verkauft += [{"id": "x"}] * 15
        s.immobilien["pacht"].append("lagerplatz_walbek")  # 20 Abstellplaetze dazu
        for _ in range(7):
            s.schritt()
        self.assertEqual(s.konfig["haendlerrang"], "kleinhaendler")
        e = [x["parameter"] for x in s.protokoll.ereignisse if x["id"] == "haendlerrang_erreicht"][0]
        self.assertEqual(e["oeffnet"], ["festanstellung", "leasingpakete"])
        self.assertTrue(s.befehl({"art": "ausschreiben", "rolle": "verkaeufer"})["ok"])
        self.assertGreater(s.fixkosten_je_markttag_cent(), S.Spiel("x", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS,
                                                                   VERHANDLUNG).fixkosten_je_markttag_cent())

    def test_ohne_stellplaetze_kein_aufstieg(self):
        s = self.spiel()
        s.verkauft += [{"id": "x"}] * 15
        for _ in range(7):
            s.schritt()
        self.assertEqual(s.konfig["haendlerrang"], "hinterhof")
        offen = [n["id"] for n in s.rang_ansicht()["nachweise"] if not n["erfuellt"]]
        self.assertEqual(offen, ["stellplaetze"])

    def test_alter_modus_ohne_sperre(self):
        alt = S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V13), QUESTS, VERHANDLUNG)
        self.assertTrue(alt.rang_frei("festanstellung"))


class Markenvertrag(unittest.TestCase):
    """AP36: Vertrag, Kontingent, Neuwagen, Quartalsziel, Rangnachweis."""

    def spiel(self, rang=False):
        s = S.Spiel("marke", MODELL, KANON_KERN, dict(SPIELMODUS, rangaufstieg=rang), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_bedingungen(self):
        s = self.spiel()
        self.assertEqual(s.befehl({"art": "markenvertrag", "marke": "kaldra"})["grund"], "zu_wenig_markenverkaeufe")
        s.marke["verkauft_je_marke"]["kaldra"] = 10
        r = s.befehl({"art": "markenvertrag", "marke": "kaldra"})
        self.assertTrue(r["ok"], r)
        self.assertEqual(r["kosten_cent"], S.MARKENVERTRAG["einstieg_eur"] * 100)
        self.assertEqual(len(s.marke["kontingent"]), S.MARKENVERTRAG["kontingent_je_marktmonat"])
        self.assertEqual(s.markenvertrag_status("nirako"), "schon_vertrag")
        mit_rang = self.spiel(rang=True)
        mit_rang.marke["verkauft_je_marke"]["kaldra"] = 10
        self.assertEqual(mit_rang.markenvertrag_status("kaldra"), "rang_zu_niedrig")

    def test_neuwagen_zum_haendlerpreis(self):
        s = self.spiel()
        s.marke["verkauft_je_marke"]["kaldra"] = 10
        s.befehl({"art": "markenvertrag", "marke": "kaldra"})
        x = s.marke["kontingent"][0]
        self.assertEqual(x["preis_cent"], S.K.teile_gerundet(x["marktwert_cent"] * 920, 1000))
        self.assertEqual(x["fahrzeug"]["marke"], "kaldra")
        self.assertTrue(all(v == 1 for v in x["fahrzeug"]["zustand"].values()))
        s.bestand = s.bestand[:1]
        r = s.befehl({"art": "neuwagen_kaufen", "auto": x["id"]})
        self.assertTrue(r["ok"], r)
        self.assertTrue(s.bestand[-1]["neuwagen"])

    def test_quartalsziel_verfehlt_beendet(self):
        s = self.spiel()
        s.marke["verkauft_je_marke"]["kaldra"] = 10
        s.befehl({"art": "markenvertrag", "marke": "kaldra"})
        while s.markttag < 28 * 6 + 1:
            s.schritt()
        ids = [e["id"] for e in s.protokoll.ereignisse]
        self.assertEqual(ids.count("markenziel_verfehlt"), 2)
        self.assertIn("markenvertrag_beendet", ids)
        self.assertEqual(s.marke["vertrag"], "")

    def test_rangnachweis_vertragspartner(self):
        s = self.spiel(rang=True)
        s.konfig["haendlerrang"] = "fachhaendler"
        ids = [n["id"] for n in s.rang_ansicht()["nachweise"]]
        self.assertIn("markenvertrag", ids)

    def test_schnappschuss(self):
        s = self.spiel()
        s.marke["verkauft_je_marke"]["kaldra"] = 10
        s.befehl({"art": "markenvertrag", "marke": "kaldra"})
        geladen = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(geladen.marke, s.marke)
        self.assertNotIn("marke", S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V14), QUESTS,
                                          VERHANDLUNG).schnappschuss())


class Saisonplanung(unittest.TestCase):
    """AP37: Winterlager nach K1, Meldungen zu Marktursachen, Marktkalender."""

    def spiel(self):
        s = S.Spiel("saison", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_winterlager_kosten_in_spielzeit(self):
        s = self.spiel()
        p = s.bestand[0]
        p["inserat_cent"] = None
        r = s.befehl({"art": "einlagern", "fahrzeug": p["id"]})
        self.assertTrue(r["ok"], r)
        self.assertEqual(r["kosten_cent"], MODELL["winterlager"]["ein_und_auslagern_eur"] * 100)
        self.assertEqual(s.am_hof(), len(s.bestand) - 1, "eingelagert steht nicht auf dem Hof")
        stand = p["standkosten_cent"]
        for _ in range(7):
            s.schritt()
        satz = 300 + S.K.teile_gerundet(p["ek_cent"] * 75, 1000 * 336)
        self.assertEqual(p["standkosten_cent"] - stand, satz, "ein Spieltag Lager, keine Standkosten")
        self.assertEqual(s.befehl({"art": "auslagern", "fahrzeug": p["id"]})["grund"], "mindestdauer")
        self.assertEqual(s.befehl({"art": "inserieren", "fahrzeug": p["id"], "preis_cent": 100})["grund"], "eingelagert")

    def test_lagerplaetze_nach_rang(self):
        s = self.spiel()
        for p in s.bestand[:2]:
            p["inserat_cent"] = None
            self.assertTrue(s.befehl({"art": "einlagern", "fahrzeug": p["id"]})["ok"])
        s.bestand[2]["inserat_cent"] = None
        self.assertEqual(s.befehl({"art": "einlagern", "fahrzeug": s.bestand[2]["id"]})["grund"], "lager_voll")

    def test_marktkalender(self):
        s = self.spiel()
        k = s.marktkalender()
        self.assertEqual(k["monate"][0], 10, "Spielbeginn im Oktober")
        cabrio = k["segmente"]["cabrio_roadster"]["saison_promille"]
        self.assertEqual(max(cabrio), cabrio[k["monate"].index(5)], "Cabrio-Hoch im Mai (K1 saison)")

    def test_meldung_bei_neuer_ursache(self):
        s = self.spiel()
        for _ in range(7 * 30):
            s.schritt()
        self.assertIn("marktlage_geaendert", [e["id"] for e in s.protokoll.ereignisse])

    def test_alter_modus(self):
        alt = S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V15), QUESTS, VERHANDLUNG)
        self.assertEqual(alt.befehl({"art": "einlagern", "fahrzeug": alt.bestand[0]["id"]})["grund"], "nicht_vorgesehen")


class Rivalen(unittest.TestCase):
    """AP38: Wegkauf montags, Preisaktion als Antwort, Ankaufangebote; Zahlen aus daten/rivalen.json."""

    def spiel(self):
        s = S.Spiel("rivalen", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_daten_aus_datei(self):
        roh = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "rivalen.json"), encoding="utf-8"))
        self.assertEqual([r["id"] for r in S.RIVALEN["rivalen"]], [r["id"] for r in roh["rivalen"]])

    def test_wegkauf_nur_echte_schnaeppchen(self):
        s = self.spiel()
        while s.markttag < 7 * 7:   # bis zum ersten Montag nach dem Start
            s.schritt()
        weg = [e["parameter"] for e in s.protokoll.ereignisse if e["id"] == "rivale_aufgetreten"
               and e["parameter"]["anlass"] == "weggekauft"]
        for w in weg:
            self.assertNotIn(w["fahrzeug"], [a["id"] for a in s.angebote])

    def test_preisaktion_senkt_nachfrage(self):
        s = self.spiel()
        r = S.RIVALEN["rivalen"][0]
        s.rivalen["aktion_bis"][r["id"]] = s.markttag + 70
        self.assertEqual(s.rivalen_promille(r["segmente"][0]), r["preisaktion_promille"])
        self.assertEqual(s.rivalen_promille("oberklasse"), 1000)

    def test_ankaufangebot_fuer_langsteher(self):
        s = self.spiel()
        p = s.bestand[0]
        p["eingang_markttag"] = -200
        p["fahrzeug"]["segment"] = "kompaktklasse"
        s.markttag = 6
        s.schritt()
        x = next(x for x in s.rivalen["angebote"] if x["fahrzeug"] == p["id"])
        self.assertEqual(x["preis_cent"], S.K.teile_gerundet(s.grosshandel_gebot_cent(p["id"]) * 1050, 1000))
        kasse = s.kasse_cent
        self.assertTrue(s.befehl({"art": "rivalenangebot", "angebot": x["id"]})["ok"])
        self.assertEqual(s.kasse_cent - kasse, x["preis_cent"])
        self.assertIsNone(s._suche(s.bestand, p["id"]))

    def test_alter_modus(self):
        alt = S.Spiel("x", MODELL, KANON_KERN, dict(S.SPIELMODUS_V16), QUESTS, VERHANDLUNG)
        self.assertNotIn("rivalen", alt.schnappschuss())


class Sammlungen(unittest.TestCase):
    """AP55: Alben aus K3, beim Verkauf gefuellt, nur mit dem Schalter sammlungen, ohne Geld."""

    def test_verkauf_fuellt_alben_einmal_je_feld(self):
        s, _ = S.spiele_bot("alben", 7 * 60, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG)
        felder = [(e["parameter"]["achse"], e["parameter"]["feld"]) for e in s.protokoll.ereignisse
                  if e["id"] == "albumfeld_gefuellt"]
        self.assertTrue(felder)
        self.assertEqual(len(felder), len(set(felder)), "jedes Feld nur einmal")
        verkauft = {e["parameter"]["fahrzeug"] for e in s.protokoll.ereignisse if e["id"] == "fahrzeug_verkauft"}
        self.assertTrue(all(e["parameter"]["fahrzeug"] in verkauft for e in s.protokoll.ereignisse
                            if e["id"] == "albumfeld_gefuellt"))
        t = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(t.sammlungen_ansicht(), s.sammlungen_ansicht())

    def test_ohne_schalter_keine_alben_und_kein_geld(self):
        alt, _ = S.spiele_bot("alben", 7 * 60, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG,
                              konfig=dict(S.SPIELMODUS_V24))
        # Nur der Sammlungen-Schalter dazu (V25); spaetere Schalter wie fahrzeugvielfalt aendern das Angebot.
        neu, _ = S.spiele_bot("alben", 7 * 60, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG,
                              konfig=dict(S.SPIELMODUS_V25))
        self.assertFalse(any(e["id"] == "albumfeld_gefuellt" for e in alt.protokoll.ereignisse))
        self.assertEqual(alt.kasse_cent, neu.kasse_cent, "Sammlungen wirken nicht auf Geld (K3)")


class Mangelhinweise(unittest.TestCase):
    """AP54: Mangelarten aus K9 mit eigenen Hinweisen, nur mit dem Schalter mangelhinweise."""

    def test_mangelart_passt_zur_baugruppe_und_ist_fest(self):
        s = S.Spiel("mangel", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        for _ in range(7 * 5):
            s.schritt()
        gesehen = 0
        for a in s.angebote:
            arten = s.mangelarten(a)
            schlecht = [bt for bt, z in a["fahrzeug"]["zustand"].items() if int(z) >= 3 and S.MANGELARTEN.get(bt)]
            self.assertEqual([m["bauteil"] for m in arten], [bt for bt in S.P.STANDARDZUSTAND if bt in schlecht])
            self.assertEqual(arten, s.mangelarten(a), "fest je Angebot")
            gesehen += len(arten)
        self.assertGreater(gesehen, 0)

    def test_hinweise_beim_pruefen_und_nicht_ohne_schalter(self):
        for konfig, erwartet in ((dict(SPIELMODUS), True), (dict(S.SPIELMODUS_V23), False)):
            s = S.Spiel("mangel", MODELL, KANON_KERN, dict(konfig, startkasse_cent=10_000_000), QUESTS, VERHANDLUNG)
            for _ in range(7 * 5):
                s.schritt()
            for a in list(s.angebote):
                s.befehl({"art": "pruefen", "angebot": a["id"]})
                s.befehl({"art": "probefahrt", "angebot": a["id"]})
            ids = [e for e in s.protokoll.ereignisse if e["id"] == "mangel_entdeckt"]
            self.assertEqual(bool(ids), erwartet)
            for e in ids:
                a = next(x for x in s.angebote if x["id"] == e["parameter"]["fahrzeug"])
                self.assertIn(e["parameter"]["mangel"], [m["mangel"] for m in s.mangelarten(a)])


class Betrugsmuster(unittest.TestCase):
    """AP39: Wasserschaden, gefaelschte Papiere, Strohmann-Haendler, Scheinangebot mit Vorkasse (K9)."""

    def spiel(self, seed="betrug"):
        s = S.Spiel(seed, MODELL, KANON_KERN, dict(SPIELMODUS, rivalen=False, wettbewerb=False, rangaufstieg=False),
                    QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def finde(self, muster, seed="betrug", tage=120):
        s = self.spiel(seed)
        while s.spieltag < tage:
            a = next((a for a in s.angebote if a.get("betrug") == muster), None)
            if a is not None:
                return s, a
            s.schritt()
        self.fail(f"kein Angebot mit {muster}")

    def test_daten_aus_k9(self):
        roh = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "inspektion.json"), encoding="utf-8"))
        bm = {b["id"]: b for b in roh["betrugsmuster"]}
        for m in S.BETRUG["regeln"]["muster"]:
            self.assertEqual([h[0] for h in S.BETRUG["muster"][m]["hinweise"]], [h["pruefschritt"] for h in bm[m]["hinweise"]])
            self.assertGreaterEqual(len(bm[m]["hinweise"]), 2, "mindestens zwei erkennbare Hinweise")
        self.assertIn("unterbodenpruefung", S.BETRUG["schritte"])

    def test_ohne_schalter_kein_muster(self):
        s = S.Spiel("betrug", MODELL, KANON_KERN, dict(S.SPIELMODUS_V17), QUESTS, VERHANDLUNG)
        for _ in range(7 * 30):
            s.schritt()
        self.assertFalse(any(a.get("betrug") for a in s.angebote))
        a = s.angebote[0]
        self.assertEqual(s.befehl({"art": "pruefschritt", "angebot": a["id"], "schritt": "inserat_lesen"})["grund"],
                         "schritt_unbekannt")

    def test_scheinangebot_fliegt_vor_ort_auf(self):
        s, a = self.finde("fake_inserat_vorkasse")
        self.assertLess(a["forderung_cent"] * 1000, a["marktwert_cent"] * 600, "lockt mit Preis weit unter Markt")
        r = s.befehl({"art": "pruefen", "angebot": a["id"]})
        self.assertTrue(r["ok"] and r["zurueckgezogen"])
        self.assertNotIn(a, s.angebote)
        self.assertIn("fake_inserat_erkannt", [e["id"] for e in s.protokoll.ereignisse[-3:]])

    def test_vorkasse_ohne_besichtigung_ist_weg(self):
        s, a = self.finde("fake_inserat_vorkasse")
        kasse, bestand = s.kasse_cent, len(s.bestand)
        r = s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        self.assertEqual(r["grund"], "vorkasse_verloren")
        self.assertEqual(s.kasse_cent, kasse - a["forderung_cent"])
        self.assertEqual(len(s.bestand), bestand)

    def test_wasserschaden_nachweis_senkt_preis(self):
        s, a = self.finde("wasserschaden")
        self.assertFalse(a["fahrzeug"]["wasserschaden"], "verschwiegen: der Marktwert sieht ihn noch nicht")
        vorher = a["forderung_cent"]
        s._betrug_nachgewiesen(a, "wasserschaden", "innenraum_oeffnen")
        self.assertTrue(a["fahrzeug"]["wasserschaden"])
        self.assertEqual(a["forderung_cent"], S.K.teile_gerundet(vorher * 7000, 10000))

    def test_wasserschaden_uebersehen_zeigt_sich_spaeter(self):
        s, a = self.finde("wasserschaden")
        s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        fid = s.bestand[-1]["id"]
        x = s.betrug_folgen[-1]
        self.assertEqual(x["fahrzeug"], fid)
        self.assertTrue(14 <= x["spieltag"] - x["kauftag"] <= 60)
        while s.spieltag <= x["spieltag"]:
            s.schritt()
        p = s._suche(s.bestand, fid)
        if p is not None:
            self.assertTrue(p["fahrzeug"]["wasserschaden"])
        self.assertTrue(any(e["id"] == "wasserschaden_entdeckt" and e["parameter"]["fahrzeug"] == fid
                            for e in s.protokoll.ereignisse))

    def test_gefaelschte_papiere_uebersehen_auto_weg(self):
        s, a = self.finde("papiere_gefaelscht")
        s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        fid = s.bestand[-1]["id"]
        x = s.betrug_folgen[-1]
        self.assertTrue(3 <= x["spieltag"] - x["kauftag"] <= 10)
        while s.spieltag <= x["spieltag"] + 2:
            s.schritt()
        self.assertIsNone(s._suche(s.bestand, fid), "sichergestellt")
        self.assertTrue(any(e["id"] == "anzeige_erstattet" and e["parameter"]["fahrzeug"] == fid
                            for e in s.protokoll.ereignisse))

    def test_gefaelschte_papiere_vor_kauf_gemeldet(self):
        s, a = self.finde("papiere_gefaelscht")
        s._betrug_nachgewiesen(a, "papiere_gefaelscht", "papierpruefung")
        self.assertNotIn(a, s.angebote)
        self.assertEqual([e["id"] for e in s.protokoll.ereignisse[-2:]], ["papiere_gefaelscht_entdeckt", "anzeige_erstattet"])

    def test_strohmann_gibt_ruecklage_nach(self):
        s, a = self.finde("strohmann_haendler")
        vorher = a["forderung_cent"]
        s._betrug_nachgewiesen(a, "strohmann_haendler", "papierpruefung")
        self.assertTrue(22_000 <= vorher - a["forderung_cent"] <= 60_000)

    def test_zwei_hinweise_sind_ein_nachweis(self):
        s, a = self.finde("strohmann_haendler")
        a["hinweise"] = ["strohmann_haendler_1", "strohmann_haendler_2"]
        s._hinweise_suchen(a, "inserat_lesen")
        self.assertIn("strohmann_haendler", a["betrug_erkannt"])

    def test_neue_pruefschritte(self):
        s, a = self.finde("strohmann_haendler")
        r = s.befehl({"art": "pruefschritt", "angebot": a["id"], "schritt": "nachfrage_telefon"})
        self.assertTrue(r["ok"])
        self.assertEqual(r["kosten_cent"], 0)
        self.assertEqual(s.befehl({"art": "pruefschritt", "angebot": a["id"], "schritt": "nachfrage_telefon"})["grund"],
                         "schon_geprueft")

    def test_schnappschuss_mit_folgen(self):
        s, a = self.finde("papiere_gefaelscht")
        s.befehl({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        t = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(t.betrug_folgen, s.betrug_folgen)


class Erfolgsbuch(unittest.TestCase):
    """AP40: Erfolge aus K3 werden aus dem Protokoll abgeleitet (nur lesen, nach dem Laden nachgetragen)."""

    ERFOLGE = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "erfolge.json"), encoding="utf-8"))

    def test_erster_erfolg_und_gruppen(self):
        s = S.Spiel("erfolge", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.schritt()
        a = s.erfolge_ansicht(self.ERFOLGE)
        self.assertIn("hof_angetreten", a["erreicht"])
        self.assertEqual(a["gesamt"], len(self.ERFOLGE["erfolge"]))
        self.assertEqual(sum(g["gesamt"] for g in a["gruppen"]), a["gesamt"])
        self.assertEqual(sum(g["erreicht"] for g in a["gruppen"]), len(a["erreicht"]))

    def test_aendert_nichts_und_nach_laden_gleich(self):
        s, _ = S.spiele_bot("erfolge", 7 * 30, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG)
        vorher = s.protokoll.pruefsumme()
        a = s.erfolge_ansicht(self.ERFOLGE)
        self.assertEqual(s.protokoll.pruefsumme(), vorher, "Erfolge schreiben nichts ins Protokoll")
        t = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(t.erfolge_ansicht(self.ERFOLGE), a, "nach dem Laden sofort nachgetragen")
        self.assertGreater(len(a["erreicht"]), 3)

    def test_rekorde_nur_lesen_und_nach_laden_gleich(self):
        """AUT-7: Bestleistungen und Serien aus dem Protokoll, ohne Schreiben, nach dem Laden gleich."""
        s, _ = S.spiele_bot("rekorde", 7 * 30, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG)
        vorher = s.protokoll.pruefsumme()
        r = s.rekorde_ansicht(self.ERFOLGE)
        self.assertEqual(s.protokoll.pruefsumme(), vorher)
        ids = [b["statistik"] for b in r["bestleistungen"]]
        self.assertNotIn("beste_treffergenauigkeit", ids, "im_buch false")
        self.assertTrue(any(b["wert"] is not None for b in r["bestleistungen"]))
        self.assertTrue(all(x["beste"] >= 0 for x in r["serien"]))
        t = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(t.rekorde_ansicht(self.ERFOLGE), r)

    def test_nicht_auswertbare_sind_benannt(self):
        s = S.Spiel("erfolge", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        a = s.erfolge_ansicht(self.ERFOLGE)
        self.assertLessEqual(len(a["nicht_auswertbar"]), 6)
        self.assertFalse(set(a["nicht_auswertbar"]) & set(a["erreicht"]))


class Nebenquests(unittest.TestCase):
    """AP41: Nebenquests aus K4 anbieten, annehmen, Schritte, Abschluss, Frist."""

    def spiel(self):
        s = S.Spiel("nebenquests", MODELL, KANON_KERN, dict(SPIELMODUS, rivalen=False), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_spielbare_haben_nur_geschriebene_ereignisse(self):
        import re
        quelle = open(os.path.join(HIER, "spiel_ref.py"), encoding="utf-8").read()
        geschrieben = set(re.findall(r'_schreibe\(\s*"([a-z_0-9]+)"', quelle))

        def ereignisse(b, aus):
            if b.get("form") == "ereignis":
                aus.add(b["ereignis"])
            for x in b.get("bedingungen", []):
                ereignisse(x, aus)
            if "bedingung" in b:
                ereignisse(b["bedingung"], aus)
            return aus
        for q in QUESTS["nebenquests"]:
            if q["id"] not in QUESTS["nebenquests_spielbar"] + QUESTS["nebenquests_spielbar_ereignisse"]:
                continue
            noetig = ereignisse(q["abschluss"], set())
            for st in q["schritte"]:
                ereignisse(st["trigger"], noetig)
            self.assertFalse(noetig - geschrieben, q["id"])

    def test_ap53_ereignisse_nur_mit_schalter(self):
        """AP53: neue Ereignisse und Auftraege nur mit nebenquest_ereignisse; der Monatsabschluss rechnet aus dem
        Protokoll (Ergebnis = Rohertrag minus Kosten) und schreibt kein Geld."""
        neu = {"liquiditaet_aktualisiert", "bestand_bewertet", "monatsabschluss_erstellt", "werkstattauftrag_begonnen",
               "auktionsgebot_abgegeben", "hu_ergebnis", "fahrzeug_umgestellt"}
        alt, _ = S.spiele_bot("ap53", 7 * 60, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG, konfig=dict(S.SPIELMODUS_V22))
        self.assertFalse(neu & {e["id"] for e in alt.protokoll.ereignisse})
        self.assertFalse(set(QUESTS["nebenquests_spielbar_ereignisse"]) & set(alt.nebenquests))
        s, _ = S.spiele_bot("ap53", 7 * 60, MODELL, KANON_KERN, QUESTS, DREHBUCH, VERHANDLUNG)
        monate = [e["parameter"] for e in s.protokoll.ereignisse if e["id"] == "monatsabschluss_erstellt"]
        self.assertEqual(len(monate), 2)
        for m in monate:
            self.assertEqual(m["ergebnis_eur"], m["rohertrag_eur"] - m["kosten_eur"])
        tage = [e for e in s.protokoll.ereignisse if e["id"] == "liquiditaet_aktualisiert"]
        self.assertEqual(len(tage), s.spieltag - 1)
        t = S.Spiel.aus_schnappschuss(s.schnappschuss(), MODELL, KANON_KERN, QUESTS, VERHANDLUNG)
        self.assertEqual(t.protokoll.pruefsumme(), s.protokoll.pruefsumme())

    def test_angebot_annahme_und_abschluss(self):
        s = self.spiel()
        q = next(x for x in QUESTS["nebenquests"] if x["id"] == "nq_fake_inserate")
        s._schreibe("fake_inserat_erkannt", {"angebot": "a1", "indizien": [], "gemeldet": True})
        s._nebenquests_tag()
        self.assertEqual(s.nebenquests["nq_fake_inserate"]["status"], "angeboten")
        self.assertEqual(s.befehl({"art": "entscheiden", "auftrag": "nq_fake_inserate", "entscheidung": "melden",
                                   "wahl": "melden"})["grund"], "auftrag_nicht_angenommen")
        self.assertTrue(s.befehl({"art": "nebenquest", "auftrag": "nq_fake_inserate", "annehmen": True})["ok"])
        s._nebenquests_tag()
        self.assertEqual(s.nebenquests["nq_fake_inserate"]["status"], "angenommen", "alte Ereignisse zaehlen nicht")
        s._schreibe("fake_inserat_erkannt", {"angebot": "a2", "indizien": [], "gemeldet": True})
        s._nebenquests_tag()
        self.assertEqual(s.nebenquests["nq_fake_inserate"]["status"], "erfuellt")
        self.assertLessEqual(S.Spiel._nebenquest_praemie(q), q["belohnungsdeckel_eur"])

    def test_verfallen_und_gescheitert(self):
        s = self.spiel()
        s._schreibe("fake_inserat_erkannt", {"angebot": "a1", "indizien": [], "gemeldet": True})
        s._nebenquests_tag()
        s.markttag += S.NEBENQUEST_ANGEBOT_SPIELTAGE * s.faktor
        s._nebenquests_tag()
        self.assertEqual(s.nebenquests["nq_fake_inserate"]["status"], "verfallen")
        self.assertEqual(s.befehl({"art": "nebenquest", "auftrag": "nq_fake_inserate", "annehmen": True})["grund"],
                         "nicht_angeboten")

    def test_nicht_spielbare_werden_nicht_angeboten(self):
        s = self.spiel()
        for _ in range(7 * 60):
            s.schritt()
        self.assertTrue(set(s.nebenquests) <= set(QUESTS["nebenquests_spielbar"] + QUESTS["nebenquests_spielbar_ereignisse"]))

    def test_ohne_schalter_nichts(self):
        s = S.Spiel("nebenquests", MODELL, KANON_KERN, dict(S.SPIELMODUS_V18), QUESTS, VERHANDLUNG)
        for _ in range(7 * 30):
            s.schritt()
        self.assertEqual(s.nebenquests, {})
        self.assertNotIn("nebenquests", s.schnappschuss())


class Standortbau(unittest.TestCase):
    """AP48: eigene Autohaeuser auf eigenem Grund und Ausbaustufen aller Standorte (daten/standortbau.json)."""

    def spiel(self):
        s = S.Spiel("standortbau", MODELL, KANON_KERN, dict(SPIELMODUS, rangaufstieg=False), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        return s

    def test_region_wie_weltkarte(self):
        w = json.load(open(os.path.join(os.path.dirname(HIER), "daten", "weltkarte.json"), encoding="utf-8"))
        self.assertEqual({o["id"]: o["region"] for o in w["grundstuecke"]["orte"]}, S.GRUNDSTUECK_REGION)

    def test_nur_auf_eigenem_grund(self):
        s = self.spiel()
        self.assertEqual(s.befehl({"art": "standort_bauen", "grundstueck": "bauluecke_grauthal", "typ": "autohaus"})["grund"],
                         "nicht_eigen")
        s.befehl({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "kaufen"})
        s.befehl({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "verpachten"})
        self.assertEqual(s.befehl({"art": "standort_bauen", "grundstueck": "lagerplatz_walbek", "typ": "verkaufsplatz"})["grund"],
                         "nicht_eigen", "verpachtet ist nicht frei bebaubar")

    def test_bauen_eroeffnen_ueberstellen_ausbauen(self):
        s = self.spiel()
        s.befehl({"art": "grundstueck", "grundstueck": "bauluecke_grauthal", "aktion": "kaufen"})
        a = s.bauangebot("bauluecke_grauthal", "autohaus")
        kasse = s.kasse_cent
        r = s.befehl({"art": "standort_bauen", "grundstueck": "bauluecke_grauthal", "typ": "autohaus"})
        self.assertTrue(r["ok"])
        self.assertEqual(kasse - s.kasse_cent, a["kosten_cent"])
        self.assertEqual(s.befehl({"art": "grundstueck", "grundstueck": "bauluecke_grauthal", "aktion": "verkaufen"})["grund"],
                         "bebaut")
        for _ in range(7 * a["dauer_tage"] + 7):
            s.schritt()
        sid = "eigen_bauluecke_grauthal"
        self.assertIn(sid, s.zweig["offen"])
        self.assertEqual(s._standort(sid)["stellplaetze"], a["plaetze"])
        self.assertTrue(s.befehl({"art": "ueberstellen", "fahrzeug": s.bestand[0]["id"], "standort": sid})["ok"])
        self.assertEqual(s.befehl({"art": "standort_ausbauen", "standort": sid, "stufe": "schauraum"})["grund"], "voraussetzung")
        self.assertTrue(s.befehl({"art": "standort_ausbauen", "standort": sid, "stufe": "werbepylon"})["ok"])
        for _ in range(7 * 6):
            s.schritt()
        self.assertEqual(s._standort(sid)["nachfrage_promille"], a["nachfrage_promille"] + 50)

    def test_zweigbetrieb_ausbauen(self):
        s = self.spiel()
        s.zweig["offen"].append("zweigbetrieb_oberdorne")
        self.assertTrue(s.befehl({"art": "standort_ausbauen", "standort": "zweigbetrieb_oberdorne", "stufe": "plaetze_1"})["ok"])
        for _ in range(7 * 16):
            s.schritt()
        self.assertEqual(s._standort("zweigbetrieb_oberdorne")["stellplaetze"], S.STANDORTE["zweigbetrieb_oberdorne"]["stellplaetze"] + 8)

    def test_halle_wird_billiger_umgebaut(self):
        s = self.spiel()
        halle = s.bauangebot("halle_lindhafen", "autohaus")
        t = S.STANDORTBAU["bautypen"]["autohaus"]
        self.assertEqual(halle["kosten_cent"], S.cent(t["kosten_fix_eur"]) * 600 // 1000 + S.cent(1200 * t["kosten_je_qm_eur"]))
        self.assertFalse(s.bauangebot("halle_lindhafen", "verkaufsplatz")["erlaubt"])

    def test_ohne_schalter(self):
        s = S.Spiel("standortbau", MODELL, KANON_KERN, dict(S.SPIELMODUS_V20), QUESTS, VERHANDLUNG)
        self.assertEqual(s.befehl({"art": "standort_bauen", "grundstueck": "bauluecke_grauthal", "typ": "autohaus"})["grund"],
                         "nicht_vorgesehen")
        self.assertNotIn("standortbau", s.schnappschuss())


class Immobilienmarkt(unittest.TestCase):
    """AP50: sechs weitere Grundstuecke, jedes ab seinem Spieltag, nur mit dem Schalter immobilienmarkt."""

    def test_ab_spieltag_und_schalter(self):
        s = S.Spiel("markt", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        liste = s.immobilien_ansicht()["grundstuecke"]
        self.assertIn("tankstelle_seegrund", liste)
        self.assertNotIn("autohaus_weidner_oberdorne", liste, "erst ab Spieltag 60")
        self.assertEqual(s.befehl({"art": "grundstueck", "grundstueck": "autohaus_weidner_oberdorne", "aktion": "kaufen"})["grund"],
                         "grundstueck_unbekannt")
        while s.spieltag < 60:
            s.schritt()
        self.assertTrue(s.befehl({"art": "grundstueck", "grundstueck": "autohaus_weidner_oberdorne", "aktion": "kaufen"})["ok"])
        a = s.bauangebot("autohaus_weidner_oberdorne", "autohaus")
        self.assertTrue(a["erlaubt"])
        self.assertEqual(a["region"], "oberdorne")
        alt = S.Spiel("markt", MODELL, KANON_KERN, dict(S.SPIELMODUS_V21), QUESTS, VERHANDLUNG)
        self.assertNotIn("tankstelle_seegrund", alt.immobilien_ansicht()["grundstuecke"])

    def test_gekauft_bleibt_in_der_liste(self):
        s = S.Spiel("markt", MODELL, KANON_KERN, dict(SPIELMODUS), QUESTS, VERHANDLUNG)
        s.kasse_cent = 10 ** 9
        s.befehl({"art": "grundstueck", "grundstueck": "schotterplatz_lindhafen", "aktion": "kaufen"})
        self.assertEqual(s.abstellplaetze(), 30)
        self.assertEqual(s.grundstueck_status("schotterplatz_lindhafen"), "eigen")
