#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_betrieb.py.

Zwei Arten von Tests:
  1. Die echten Daten muessen durchlaufen (keine FEHLER) - das ist die Abnahme des Kapitels.
  2. Jede Pruefung bekommt einen absichtlich kaputten Datensatz und MUSS anschlagen.
     Ein Pruefer, der nie Alarm gibt, prueft nichts.

Dazu die Rechenkerne einzeln: die Deckungsrechnung muss den Vergleichswert des
Grafik-Grundgeruests (12.600 EUR / 671 EUR = 18,8 Verkaeufe) reproduzieren.

Aufruf (alle drei Wege laufen; der Ordner tools/ ist kein Paket, deshalb kein 'tools.' davor):
    cd Autohaus && python3 tools/test_validate_betrieb.py
    cd Autohaus/tools && python3 -m unittest test_validate_betrieb -v
    cd Autohaus/tools && python3 -m unittest discover -s . -t . -p "test_validate_betrieb.py"

Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import copy
import json
import os
import sys
import tempfile
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
BASIS = os.path.dirname(HIER)
sys.path.insert(0, HIER)

import validate_betrieb as V  # noqa: E402
from kanon_lib import pruefe_trigger  # noqa: E402


def lade() -> tuple[dict, dict, dict, dict]:
    """betrieb.json, preismodell.json, Kanon und die Kanon-ID-Mengen laden."""
    b, bf = V.lies_json(os.path.join(BASIS, V.BETRIEB_DATEI))
    k1, kf = V.lies_json(os.path.join(BASIS, V.PREISMODELL_DATEI))
    assert b is not None and not bf, bf
    assert k1 is not None and not kf, kf
    kanon, _ = V.lade_kanon_tolerant(BASIS)
    return b, k1, kanon, V.kanon_mengen(kanon)


B, K1, KANON, M = lade()
HOF, _ = V.lies_json(os.path.join(BASIS, V.HOF_DATEI))


def fehler(befunde: list[V.Befund]) -> list[V.Befund]:
    return [x for x in befunde if x.stufe == V.FEHLER]


def texte(befunde: list[V.Befund]) -> str:
    return " | ".join(f"{x.pfad}: {x.text}" for x in befunde)


class TestEchteDaten(unittest.TestCase):
    """Die echten Daten muessen fehlerfrei durchlaufen."""

    def test_gesamtlauf_ohne_fehler(self):
        befunde, b, k1, kanon = V.pruefe_betrieb(BASIS)
        self.assertEqual([], fehler(befunde), texte(fehler(befunde)))
        self.assertTrue(b and k1 and kanon)

    def test_main_gibt_null_zurueck(self):
        self.assertEqual(0, V.main(["--basis", BASIS, "--kurz"]))

    def test_deckungstabelle_enthaelt_vergleichswert(self):
        tabelle = V.deckungstabelle(B)
        self.assertIn("12.600", tabelle)
        self.assertIn("671", tabelle)
        self.assertIn("18.8", tabelle)
        for rang in sorted(M["raenge"]):
            self.assertIn(rang, tabelle)

    def test_main_deckung(self):
        self.assertEqual(0, V.main(["--basis", BASIS, "--deckung"]))

    def test_kopf_vollstaendig(self):
        self.assertEqual("K10", B["kapitel"])
        for feld in V.KOPFFELDER:
            self.assertTrue(B.get(feld), feld)
        self.assertEqual(B["regelversion"], KANON["regelversion"])

    def test_json_ist_utf8_und_lf(self):
        rohdaten = open(os.path.join(BASIS, V.BETRIEB_DATEI), "rb").read()
        rohdaten.decode("utf-8")
        self.assertNotIn(b"\r", rohdaten, "Die Datei muss LF-Zeilenenden haben.")

    def test_keine_umlaute_in_ids(self):
        for liste in V.LISTEN_MIT_ID:
            for e in B[liste]:
                self.assertTrue(V.ID_MUSTER.match(e["id"]), f"{liste}: {e['id']}")
                self.assertTrue(e["id"].isascii(), f"{liste}: {e['id']}")


class TestDeckungsrechnung(unittest.TestCase):
    """Die eine Rechnung, um die es im Kapitel geht."""

    def test_vergleichswert_grundgeruest(self):
        # godot/README.md: 12.600 EUR Fixkosten im Monat, 671 EUR Deckungsbeitrag je Fahrzeug
        self.assertAlmostEqual(18.78, V.noetige_verkaeufe(12600, 671), places=2)

    def test_ohne_deckungsbeitrag_keine_antwort(self):
        self.assertIsNone(V.noetige_verkaeufe(12600, 0))
        self.assertIsNone(V.noetige_verkaeufe(12600, -50))
        self.assertIsNone(V.noetige_verkaeufe(12600, None))

    def test_ohne_fixkosten_null_verkaeufe(self):
        self.assertEqual(0.0, V.noetige_verkaeufe(0, 671))
        self.assertEqual(0.0, V.noetige_verkaeufe(-500, 671))

    def test_mehr_fixkosten_mehr_verkaeufe(self):
        self.assertLess(V.noetige_verkaeufe(10000, 671), V.noetige_verkaeufe(20000, 671))

    def test_besserer_deckungsbeitrag_weniger_verkaeufe(self):
        self.assertGreater(V.noetige_verkaeufe(12600, 400), V.noetige_verkaeufe(12600, 800))

    def test_fixkosten_hinterhof_ohne_mitarbeiter(self):
        # Betriebskosten des Rangs plus Entnahme, keine Loehne
        f = V.fixkosten_je_ausbaustand("hinterhof", [], K1)
        be = K1["fixkosten"]["betrieb_eur_je_marktmonat"]
        soll = sum(be[p]["hinterhof"] for p in be if not p.startswith("_"))
        self.assertAlmostEqual(soll, f["betrieb"], places=1)
        self.assertEqual(0.0, f["loehne_mit_aufschlag"])
        self.assertAlmostEqual(K1["fixkosten"]["inhaberentnahme_eur_je_marktmonat"]["hinterhof"],
                               f["inhaberentnahme"], places=1)
        self.assertAlmostEqual(f["betrieb"] + f["inhaberentnahme"], f["summe"], places=1)

    def test_loehne_mit_arbeitgeberaufschlag(self):
        lo = K1["fixkosten"]["loehne_eur_je_marktmonat"]
        f = V.fixkosten_je_ausbaustand("kleinhaendler", ["mechaniker"], K1)
        self.assertAlmostEqual(lo["mechaniker"] * (1 + lo["arbeitgeberaufschlag"]),
                               f["loehne_mit_aufschlag"], places=1)

    def test_verkaeufer_nutzt_fixum(self):
        lo = K1["fixkosten"]["loehne_eur_je_marktmonat"]
        f = V.fixkosten_je_ausbaustand("fachhaendler", ["verkaeufer"], K1)
        self.assertAlmostEqual(lo["verkaeufer_fixum"] * (1 + lo["arbeitgeberaufschlag"]),
                               f["loehne_mit_aufschlag"], places=1)

    def test_jede_zeile_stimmt_mit_k1(self):
        for z in B["deckungsrechnung"]["je_ausbaustand"]:
            soll = V.fixkosten_je_ausbaustand(z["ausbaustand"], z["mitarbeiter"], K1)
            for teil, wert in soll.items():
                self.assertAlmostEqual(wert, z["fixkosten_eur_je_marktmonat"][teil], places=1,
                                       msg=f"{z['ausbaustand']}/{teil}")

    def test_werkstattbeitrag_mit_mechaniker(self):
        svc = K1["servicegeschaeft"]["deckungsbeitrag_je_hebebuehne_je_markttag_eur"]
        mt = K1["zeit"]["markttage_je_marktmonat"]
        self.assertAlmostEqual(svc * 1 * mt, V.werkstattbeitrag(2, ["mechaniker"], K1), places=1)
        self.assertAlmostEqual(svc * 2 * mt, V.werkstattbeitrag(2, ["mechaniker", "mechaniker"], K1),
                               places=1)

    def test_mehr_mechaniker_als_buehnen_bringt_nichts(self):
        # Der Engpass ist der Arbeitsplatz, nicht die Person.
        drei = V.werkstattbeitrag(1, ["mechaniker", "mechaniker", "mechaniker"], K1)
        einer = V.werkstattbeitrag(1, ["mechaniker"], K1)
        self.assertAlmostEqual(einer, drei, places=1)

    def test_buehne_ohne_mechaniker_bringt_nur_bruchteil(self):
        svc = K1["servicegeschaeft"]
        mt = K1["zeit"]["markttage_je_marktmonat"]
        soll = (svc["deckungsbeitrag_je_hebebuehne_je_markttag_eur"]
                * svc["deckungsbeitrag_ohne_werkstattpersonal_anteil"] * 2 * mt)
        self.assertAlmostEqual(soll, V.werkstattbeitrag(2, [], K1), places=1)
        self.assertLess(V.werkstattbeitrag(2, [], K1), V.werkstattbeitrag(2, ["mechaniker"], K1))

    def test_zweite_buehne_ohne_zweiten_mechaniker_aendert_nichts(self):
        # Der Befund, der im Kapitel als offener Punkt steht.
        self.assertAlmostEqual(V.werkstattbeitrag(1, ["mechaniker"], K1),
                               V.werkstattbeitrag(2, ["mechaniker"], K1), places=1)

    def test_werkstatt_traegt_einen_grossen_teil(self):
        # R1 Q42: das Servicegeschaeft traegt ueber 60 Prozent des Deckungsbeitrags III.
        # K1 setzt als Zielband 25 bis 62 Prozent.
        unten, oben = K1["servicegeschaeft"]["anteil_am_gesamtdeckungsbeitrag_grenze"]
        for z in B["deckungsrechnung"]["je_ausbaustand"]:
            anteil = z["werkstattanteil_simulation"]
            self.assertTrue(unten <= anteil <= oben,
                            f"{z['ausbaustand']}: Werkstattanteil {anteil} ausserhalb "
                            f"[{unten}, {oben}]")


class TestKaputteDaten(unittest.TestCase):
    """Jede Pruefung bekommt einen kaputten Datensatz und muss anschlagen."""

    def kopie(self) -> dict:
        return copy.deepcopy(B)

    # ---------------------------------------------------------------- Kopf und IDs
    def test_kopf_fehlt(self):
        b = self.kopie()
        del b["titel"]
        b["kapitel"] = "K7"
        f = fehler(V.pruefe_kopf(b))
        self.assertTrue(any("titel" in x.text for x in f), texte(f))
        self.assertTrue(any("K10" in x.text for x in f), texte(f))

    def test_doppelte_id(self):
        b = self.kopie()
        b["arbeitsplaetze"].append(copy.deepcopy(b["arbeitsplaetze"][0]))
        f = fehler(V.pruefe_ids(b))
        self.assertTrue(any("doppelte ID" in x.text for x in f), texte(f))

    def test_id_mit_umlaut(self):
        b = self.kopie()
        b["ausbaustufen"][1]["id"] = "hofschild_strasse_fuer_kunden_mit_ü"
        f = fehler(V.pruefe_ids(b))
        self.assertTrue(any("Konvention" in x.text for x in f), texte(f))

    def test_rolle_mit_doppelter_id(self):
        b = self.kopie()
        b["mitarbeiter"]["rollen"].append(copy.deepcopy(b["mitarbeiter"]["rollen"][0]))
        f = fehler(V.pruefe_ids(b))
        self.assertTrue(any("doppelte ID" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Arbeitsplaetze
    def test_arbeitsplatz_flaeche_passt_nicht(self):
        b = self.kopie()
        b["arbeitsplaetze"][0]["flaeche_qm"] = 99.0
        f = fehler(V.pruefe_arbeitsplaetze(b, M))
        self.assertTrue(any("flaeche_qm" in x.text for x in f), texte(f))

    def test_arbeitsplatz_mit_unbekanntem_bauteil(self):
        b = self.kopie()
        b["arbeitsplaetze"][0]["geeignet_fuer"] = ["schiebedach"]
        f = fehler(V.pruefe_arbeitsplaetze(b, M))
        self.assertTrue(any("kein Bauteil" in x.text for x in f), texte(f))

    def test_arbeitsplatz_mit_unbekannter_rolle(self):
        b = self.kopie()
        b["arbeitsplaetze"][0]["benoetigt_rolle"] = ["hausmeister"]
        f = fehler(V.pruefe_arbeitsplaetze(b, M))
        self.assertTrue(any("keine Rolle" in x.text for x in f), texte(f))

    def test_arbeitsplatz_innen_ohne_gebaeude(self):
        b = self.kopie()
        b["arbeitsplaetze"][0]["gebaeude"] = None
        f = fehler(V.pruefe_arbeitsplaetze(b, M))
        self.assertTrue(any("ohne Gebaeude" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Teilequalitaeten
    def test_qualitaetsstufe_fehlt(self):
        b = self.kopie()
        b["teilequalitaeten"] = [t for t in b["teilequalitaeten"] if t["id"] != "nachbau"]
        f = fehler(V.pruefe_teilequalitaeten(b, M, K1))
        self.assertTrue(any("erwartet werden genau" in x.text for x in f), texte(f))

    def test_kostenfaktor_weicht_von_k1_ab(self):
        b = self.kopie()
        for t in b["teilequalitaeten"]:
            if t["id"] == "neuteil":
                t["kosten_faktor"] = 9.9
        f = fehler(V.pruefe_teilequalitaeten(b, M, K1))
        self.assertTrue(any("qualitaetsfaktor" in x.text for x in f), texte(f))

    def test_kosten_steigen_nicht_mit_der_stufe(self):
        b = self.kopie()
        q = {t["id"]: t for t in b["teilequalitaeten"]}
        q["nachbau"]["kosten_faktor"] = 0.9      # billiger als 'standard' mit 1,0
        q["neuteil"]["kosten_faktor"] = 1.55
        f = fehler(V.pruefe_teilequalitaeten(b, M, K1))
        self.assertTrue(any("nicht groesser" in x.text for x in f), texte(f))

    def test_notloesung_haelt_zu_lange(self):
        # Die Kernregel: haelt sie ueber die Beweislast hinaus, verschwindet der Zielkonflikt.
        b = self.kopie()
        for t in b["teilequalitaeten"]:
            if t["id"] == "notloesung":
                t["haltbarkeit_bereich_markttage"] = [60, 400]
                t["haltbarkeit_markttage"] = 400
        f = fehler(V.pruefe_teilequalitaeten(b, M, K1))
        self.assertTrue(any("Beweislastfenster" in x.text for x in f), texte(f))

    def test_haltbarkeit_ausserhalb_des_bereichs(self):
        b = self.kopie()
        for t in b["teilequalitaeten"]:
            if t["id"] == "standard":
                t["haltbarkeit_markttage"] = 50
        f = fehler(V.pruefe_teilequalitaeten(b, M, K1))
        self.assertTrue(any("haltbarkeit_bereich_markttage" in x.text for x in f), texte(f))

    def test_gewaehrleistungsfaktor_steigt_mit_der_qualitaet(self):
        b = self.kopie()
        for t in b["teilequalitaeten"]:
            if t["id"] == "neuteil":
                t["gewaehrleistungsfaktor"] = 2.0
        f = fehler(V.pruefe_teilequalitaeten(b, M, K1))
        self.assertTrue(any("gewaehrleistungsfaktor" in x.text for x in f), texte(f))

    def test_unbekannte_zustandsstufe(self):
        b = self.kopie()
        for t in b["teilequalitaeten"]:
            if t["id"] == "neuteil":
                t["beste_erreichbare_zustandsstufe"] = 9
        f = fehler(V.pruefe_teilequalitaeten(b, M, K1))
        self.assertTrue(any("Zustandsstufe" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Reparaturarten
    def test_reparaturart_mit_unbekanntem_mangel(self):
        b = self.kopie()
        b["reparaturarten"][0]["mangel"] = "kaputt"
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("typische_maengel" in x.text for x in f), texte(f))

    def test_reparaturart_mit_unbekanntem_bauteil(self):
        b = self.kopie()
        b["reparaturarten"][0]["bauteil"] = "schiebedach"
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("steht nicht im Kanon" in x.text for x in f), texte(f))

    def test_mangel_ohne_reparaturart(self):
        b = self.kopie()
        b["reparaturarten"] = [r for r in b["reparaturarten"] if r["bauteil"] != "bremsen"]
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("ohne Reparaturart" in x.text for x in f), texte(f))

    def test_reparaturart_ohne_alle_qualitaetsstufen(self):
        b = self.kopie()
        del b["reparaturarten"][0]["qualitaetsstufen"]["nachbau"]
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("qualitaetsstufen muessen genau" in x.text for x in f), texte(f))

    def test_teilepreis_passt_nicht_zu_k1(self):
        b = self.kopie()
        b["reparaturarten"][0]["qualitaetsstufen"]["standard"]["teile_eur"] = 1.0
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("passt nicht zu K1" in x.text for x in f), texte(f))

    def test_arbeitsstunden_passen_nicht_zu_k1(self):
        b = self.kopie()
        b["reparaturarten"][0]["qualitaetsstufen"]["standard"]["arbeitsstunden"] = 42.0
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("arbeitsstunden" in x.text for x in f), texte(f))

    def test_anteil_ueber_eins(self):
        b = self.kopie()
        b["reparaturarten"][0]["anteil_am_bauteilwert"] = 1.5
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("anteil_am_bauteilwert" in x.text for x in f), texte(f))

    def test_delegierbar_an_unbekannte_rolle(self):
        b = self.kopie()
        b["reparaturarten"][0]["delegierbar_ab"] = "praktikant"
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("delegierbar_ab" in x.text for x in f), texte(f))

    def test_offenlegungspflicht_weicht_von_der_qualitaet_ab(self):
        b = self.kopie()
        b["reparaturarten"][0]["qualitaetsstufen"]["notloesung"]["offenlegungspflichtig"] = False
        f = fehler(V.pruefe_reparaturarten(b, M, K1))
        self.assertTrue(any("offenlegungspflichtig" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Aufbereitung
    def test_paket_kosten_weichen_zu_weit_von_k1_ab(self):
        b = self.kopie()
        for s in b["aufbereitungsschritte"]:
            if s["id"] == "politur":
                s["kosten_eur"] = 900
        for p in b["aufbereitungspakete"]:
            if p["id"] == "standard":
                p["kosten_eur"] = sum(x["kosten_eur"] for x in b["aufbereitungsschritte"]
                                      if x["id"] in p["schritte"])
        f = fehler(V.pruefe_aufbereitung(b, M, K1))
        self.assertTrue(any("erlaubt sind 15 Prozent" in x.text for x in f), texte(f))

    def test_paket_dauer_trifft_k1_nicht(self):
        b = self.kopie()
        for p in b["aufbereitungspakete"]:
            if p["id"] == "premium":
                p["wartezeit_markttage_bei_einer_buehne"] += 3
        f = fehler(V.pruefe_aufbereitung(b, M, K1))
        self.assertTrue(any("trifft K1 nicht" in x.text for x in f), texte(f))

    def test_paket_summe_falsch_addiert(self):
        b = self.kopie()
        for p in b["aufbereitungspakete"]:
            if p["id"] == "basis":
                p["kosten_eur"] = 123
        f = fehler(V.pruefe_aufbereitung(b, M, K1))
        self.assertTrue(any("nicht die Summe" in x.text for x in f), texte(f))

    def test_aufbereitung_hebt_die_standzeit(self):
        b = self.kopie()
        b["aufbereitungsschritte"][0]["wirkung_auf_standzeit_markttage"] = 5
        f = fehler(V.pruefe_aufbereitung(b, M, K1))
        self.assertTrue(any("ist positiv" in x.text for x in f), texte(f))

    def test_aufbereitung_wirkt_auf_technikbauteil(self):
        # Aufbereitung darf nie die Technik heben - nur Optikbauteile sind erlaubt.
        b = self.kopie()
        b["aufbereitungsschritte"][0]["wirkung_auf_eindruck"] = {"motor": 1}
        f = fehler(V.pruefe_aufbereitung(b, M, K1))
        self.assertTrue(any("kein Optikbauteil" in x.text for x in f), texte(f))

    def test_schritt_braucht_unbekannten_arbeitsplatz(self):
        b = self.kopie()
        b["aufbereitungsschritte"][0]["benoetigt_arbeitsplatz"] = "hebebuehne_sieben"
        f = fehler(V.pruefe_aufbereitung(b, M, K1))
        self.assertTrue(any("kein Arbeitsplatz" in x.text for x in f), texte(f))

    def test_unbekanntes_paket(self):
        b = self.kopie()
        b["aufbereitungspakete"].append({"id": "luxus", "schritte": [], "kosten_eur": 0})
        f = fehler(V.pruefe_aufbereitung(b, M, K1))
        self.assertTrue(any("K1 aufbereitung.umfang nicht" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Mitarbeiter
    def test_rolle_fehlt(self):
        b = self.kopie()
        b["mitarbeiter"]["rollen"] = [r for r in b["mitarbeiter"]["rollen"]
                                      if r["id"] != "auszubildender"]
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("fehlen" in x.text for x in f), texte(f))

    def test_gehaltsspanne_ausserhalb_r2(self):
        b = self.kopie()
        for r in b["mitarbeiter"]["rollen"]:
            if r["id"] == "aufbereiter":
                r["gehalt_spanne_eur_monat"] = [500, 19000]
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("Groessenordnung aus R2" in x.text for x in f), texte(f))

    def test_k1_lohn_nicht_in_der_spanne(self):
        b = self.kopie()
        for r in b["mitarbeiter"]["rollen"]:
            if r["id"] == "mechaniker":
                r["gehalt_spanne_eur_monat"] = [3200, 4000]   # K1 setzt 3.100
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("nicht in der eigenen Spanne" in x.text for x in f), texte(f))

    def test_vollkosten_falsch_gerechnet(self):
        b = self.kopie()
        b["mitarbeiter"]["rollen"][0]["vollkosten_eur_je_marktmonat"] = 1
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("vollkosten_eur_je_marktmonat" in x.text for x in f), texte(f))

    def test_faehigkeit_waechst_aus_unbekanntem_ereignis(self):
        b = self.kopie()
        b["mitarbeiter"]["rollen"][0]["faehigkeitsachsen"][0]["waechst_aus"] = ["mehr_arbeiten"]
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("kein Ereignis im Kanon" in x.text for x in f), texte(f))

    def test_fehlerwahrscheinlichkeit_sinkt_nicht(self):
        b = self.kopie()
        b["mitarbeiter"]["fehlerarten"][0]["wahrscheinlichkeit_je_stufe"]["5"] = 0.9
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("sinkt nicht" in x.text for x in f), texte(f))

    def test_fehlerart_ohne_erkennbare_ursache(self):
        b = self.kopie()
        b["mitarbeiter"]["fehlerarten"][0]["erkennbar_an"] = ""
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("erkennbar_an" in x.text for x in f), texte(f))

    def test_fehlerart_mit_unbekanntem_ereignis(self):
        b = self.kopie()
        b["mitarbeiter"]["fehlerarten"][0]["ereignis"] = "mitarbeiter_patzt"
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("steht nicht im Kanon" in x.text for x in f), texte(f))

    def test_lernkurve_nicht_steigend(self):
        b = self.kopie()
        b["mitarbeiter"]["lernkurve"]["schwelle_vorgaenge"]["4"] = 10
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("schwelle_vorgaenge" in x.text for x in f), texte(f))

    def test_mitarbeiter_besser_als_spieler(self):
        b = self.kopie()
        b["mitarbeiter"]["lernkurve"]["deckel_relativ_zum_spieler"] = 1.4
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("deckel_relativ_zum_spieler" in x.text for x in f), texte(f))

    def test_fertigkeiten_verfallen(self):
        b = self.kopie()
        b["mitarbeiter"]["lernkurve"]["kein_verfall"] = False
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("kein_verfall" in x.text for x in f), texte(f))

    def test_guetetor_nicht_strenger(self):
        b = self.kopie()
        b["mitarbeiter"]["lernkurve"]["guetetor"]["nacharbeitsquote_max_fuer_aufstieg"]["5"] = 0.9
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("nicht strenger" in x.text for x in f), texte(f))

    def test_rolle_ohne_delegationsrahmen(self):
        b = self.kopie()
        b["mitarbeiter"]["rollen"][0]["darf_selbstaendig"] = []
        b["mitarbeiter"]["rollen"][0]["darf_nicht"] = []
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("darf_selbstaendig" in x.text for x in f), texte(f))
        self.assertTrue(any("darf_nicht" in x.text for x in f), texte(f))

    def test_delegation_zielquote_nicht_besser_als_vorbild(self):
        b = self.kopie()
        b["mitarbeiter"]["delegation"]["zielquote_erster_delegationsmoment"] = 0.031
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("3,1" in x.text for x in f), texte(f))

    def test_delegationsstufe_mit_unbekanntem_ereignis(self):
        b = self.kopie()
        b["mitarbeiter"]["delegation"]["stufen"][0]["ereignis"] = "jemand_macht_das_schon"
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("steht nicht im Kanon" in x.text for x in f), texte(f))

    def test_stimmungsstufen_nicht_fallend(self):
        b = self.kopie()
        b["mitarbeiter"]["stimmungsstufen"][0]["wert"] = 1
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("streng fallend" in x.text for x in f), texte(f))

    def test_konflikt_ohne_loesung(self):
        b = self.kopie()
        b["mitarbeiter"]["konflikte"][0]["loesung"] = []
        f = fehler(V.pruefe_mitarbeiter(b, M, K1))
        self.assertTrue(any("keine Entscheidung" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Ausbau
    def test_ausbau_mit_zyklus(self):
        b = self.kopie()
        stufen = {s["id"]: s for s in b["ausbaustufen"]}
        stufen["achter_ausstellungsplatz"]["voraussetzung"] = ["reihe_bestand_mitte_west"]
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("Zyklus" in x.text for x in f), texte(f))

    def test_ausbau_nicht_erreichbar(self):
        b = self.kopie()
        b["ausbaustufen"].append({
            "id": "mondbasis", "name_de": "Mondbasis", "gruppe": "flaeche",
            "voraussetzung": ["mondbasis"], "kosten_eur": 1, "dauer_tage": 1,
            "wirkung": {}, "platzbedarf": {"aussen_qm": 0.0, "innen_qm": 0.0, "gebaeude": None},
            "sichtbare_veraenderung": "nichts", "_quelle": "Test"})
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("Zyklus" in x.text or "nicht erreichbar" in x.text for x in f), texte(f))

    def test_ausbaustufe_ohne_ausbaustand(self):
        b = self.kopie()
        b["ausbaustaende"][1]["neue_stufen"] = [s for s in b["ausbaustaende"][1]["neue_stufen"]
                                                if s != "hofschild_strasse"]
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("keinem Ausbaustand zugeordnet" in x.text for x in f), texte(f))

    def test_ausbaustufe_zweimal_zugeordnet(self):
        b = self.kopie()
        b["ausbaustaende"][2]["neue_stufen"].append("hofschild_strasse")
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("schon dem Stand" in x.text for x in f), texte(f))

    def test_voraussetzung_erst_spaeter_gebaut(self):
        b = self.kopie()
        s1 = b["ausbaustaende"][1]["neue_stufen"]
        s2 = b["ausbaustaende"][2]["neue_stufen"]
        s1.remove("reihe_bestand_mitte_west")
        s2.append("reihe_bestand_mitte_west")
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("spaeteren Stand" in x.text for x in f), texte(f))

    def test_stellplaetze_weichen_von_k1_ab(self):
        b = self.kopie()
        for s in b["ausbaustufen"]:
            if s["id"] == "achter_ausstellungsplatz":
                s["wirkung"]["stellplaetze"] = 9
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("Stellplaetze" in x.text for x in f), texte(f))

    def test_hebebuehnen_weichen_von_k1_ab(self):
        b = self.kopie()
        for s in b["ausbaustufen"]:
            if s["id"] == "hebebuehne_zwei":
                s["wirkung"]["hebebuehnen"] = 4
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("Hebebuehnen" in x.text for x in f), texte(f))

    def test_gebaeude_ueberbelegt(self):
        b = self.kopie()
        b["ausbaustaende"][-1]["innennutzung_qm"]["werkstatt"] = 999.0
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("belegt, aber nur" in x.text for x in f), texte(f))

    def test_hof_ueberbaut(self):
        b = self.kopie()
        b["ausbaustaende"][-1]["freie_flaeche_qm"] = -50.0
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("negativ" in x.text for x in f), texte(f))

    def test_flaechenbilanz_rechnet_nicht_auf(self):
        b = self.kopie()
        b["ausbaustaende"][-1]["aussenflaeche_belegt_qm"] += 100.0
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("passt nicht zu" in x.text for x in f), texte(f))

    def test_ausbaustufe_ohne_sichtbare_veraenderung(self):
        b = self.kopie()
        b["ausbaustufen"][3]["sichtbare_veraenderung"] = ""
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("sichtbare_veraenderung" in x.text for x in f), texte(f))

    def test_gebaeudemasse_weichen_von_hof_json_ab(self):
        b = self.kopie()
        b["gebaeude"]["werkstatt"]["breite_m"] = 20.0
        b["gebaeude"]["werkstatt"]["flaeche_qm"] = 180.0
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("hof.json" in x.text for x in f), texte(f))

    def test_ausbaustaende_sind_nicht_die_haendlerraenge(self):
        b = self.kopie()
        b["ausbaustaende"][0]["id"] = "schuppen"
        f = fehler(V.pruefe_ausbau(b, M, K1, HOF))
        self.assertTrue(any("Haendlerraengen" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Standorte
    def test_standort_mit_unbekannter_region(self):
        b = self.kopie()
        b["standorte"][1]["region"] = "nirgendwo"
        f = fehler(V.pruefe_standorte(b, M, K1))
        self.assertTrue(any("keine Region" in x.text for x in f), texte(f))

    def test_standort_mit_unbekanntem_ort(self):
        b = self.kopie()
        b["standorte"][1]["kanon_ort"] = "hinterhof_irgendwo"
        f = fehler(V.pruefe_standorte(b, M, K1))
        self.assertTrue(any("kanon orte" in x.text for x in f), texte(f))

    def test_standortfaktor_weicht_von_k1_ab(self):
        b = self.kopie()
        b["standorte"][0]["nachfrage_grundfaktor"] = 5.0
        f = fehler(V.pruefe_standorte(b, M, K1))
        self.assertTrue(any("nachfrage_grundfaktor" in x.text for x in f), texte(f))

    def test_standort_ohne_nachteil(self):
        b = self.kopie()
        b["standorte"][1]["nachteil"] = ""
        f = fehler(V.pruefe_standorte(b, M, K1))
        self.assertTrue(any("Vorteil UND Nachteil" in x.text for x in f), texte(f))

    def test_region_aus_k1_ohne_standort(self):
        b = self.kopie()
        b["standorte"] = [s for s in b["standorte"] if s["region"] != "oberdorne"]
        f = fehler(V.pruefe_standorte(b, M, K1))
        self.assertTrue(any("ohne Standort in K10" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- laufende Kosten
    def test_laufende_kosten_ausserhalb_der_groessenordnung(self):
        b = self.kopie()
        b["laufende_kosten"][0]["spanne_eur_je_marktmonat"] = [0, 500000]
        f = fehler(V.pruefe_laufende_kosten(b, M, K1))
        self.assertTrue(any("Groessenordnung" in x.text for x in f), texte(f))

    def test_laufende_kosten_weichen_von_k1_ab(self):
        b = self.kopie()
        b["laufende_kosten"][0]["je_rang_eur_je_marktmonat"]["hinterhof"] = 351
        f = fehler(V.pruefe_laufende_kosten(b, M, K1))
        self.assertTrue(any("weicht von K1" in x.text for x in f), texte(f))

    def test_laufende_kosten_rang_fehlt(self):
        b = self.kopie()
        del b["laufende_kosten"][0]["je_rang_eur_je_marktmonat"]["institution"]
        f = fehler(V.pruefe_laufende_kosten(b, M, K1))
        self.assertTrue(any("Haendlerraenge" in x.text for x in f), texte(f))

    def test_laufende_kosten_wert_ausserhalb_der_eigenen_spanne(self):
        b = self.kopie()
        b["laufende_kosten"][1]["spanne_eur_je_marktmonat"] = [0, 100]
        f = fehler(V.pruefe_laufende_kosten(b, M, K1))
        self.assertTrue(any("ausserhalb der eigenen" in x.text for x in f), texte(f))

    def test_laufende_kosten_ohne_herkunft(self):
        b = self.kopie()
        b["laufende_kosten"][0]["herkunft"] = ""
        f = fehler(V.pruefe_laufende_kosten(b, M, K1))
        self.assertTrue(any("herkunft fehlt" in x.text for x in f), texte(f))

    def test_laufende_kosten_mit_erfundener_herkunftsart(self):
        b = self.kopie()
        b["laufende_kosten"][0]["herkunft"] = "ausgedacht"
        f = fehler(V.pruefe_laufende_kosten(b, M, K1))
        self.assertTrue(any("keine der erlaubten Arten" in x.text for x in f), texte(f))

    # ---------------------------------------------------------------- Deckungsrechnung
    def test_vergleichswert_falsch(self):
        b = self.kopie()
        b["deckungsrechnung"]["vergleichswert_grundgeruest"]["noetige_verkaeufe"] = 30.0
        f = fehler(V.pruefe_deckungsrechnung(b, M, K1))
        self.assertTrue(any("reproduziert" in x.text for x in f), texte(f))

    def test_fixkosten_einer_zeile_falsch(self):
        b = self.kopie()
        b["deckungsrechnung"]["je_ausbaustand"][0]["fixkosten_eur_je_marktmonat"]["summe"] = 1.0
        f = fehler(V.pruefe_deckungsrechnung(b, M, K1))
        self.assertTrue(any("fixkosten.summe" in x.text for x in f), texte(f))

    def test_noetige_verkaeufe_falsch_gerechnet(self):
        b = self.kopie()
        z = b["deckungsrechnung"]["je_ausbaustand"][0]
        z["noetige_verkaeufe_je_marktmonat_mit_werkstatt"]["grundgeruest_671"] = 99.9
        f = fehler(V.pruefe_deckungsrechnung(b, M, K1))
        self.assertTrue(any("noetige_verkaeufe mit Werkstatt" in x.text for x in f), texte(f))

    def test_werkstattbeitrag_falsch(self):
        b = self.kopie()
        b["deckungsrechnung"]["je_ausbaustand"][0]["werkstattbeitrag_eur_je_marktmonat"] = 1.0
        f = fehler(V.pruefe_deckungsrechnung(b, M, K1))
        self.assertTrue(any("werkstattbeitrag" in x.text for x in f), texte(f))

    def test_preisband_weicht_von_k1_ab(self):
        b = self.kopie()
        b["deckungsrechnung"]["je_ausbaustand"][0]["mittleres_preisband_eur"] = 1234
        f = fehler(V.pruefe_deckungsrechnung(b, M, K1))
        self.assertTrue(any("preisband" in x.text for x in f), texte(f))

    def test_zeile_fehlt(self):
        b = self.kopie()
        b["deckungsrechnung"]["je_ausbaustand"].pop()
        f = fehler(V.pruefe_deckungsrechnung(b, M, K1))
        self.assertTrue(any("eine Zeile je Haendlerrang" in x.text for x in f), texte(f))

    def test_traegt_sich_falsch_behauptet(self):
        b = self.kopie()
        # Gegenteil des echten Werts eintragen: seit der V8-Kalibrierung (2026-11-28) tragen sich
        # alle Staende, ein fest eingetragenes True waere also gar keine falsche Behauptung mehr.
        zeile = b["deckungsrechnung"]["je_ausbaustand"][0]
        zeile["traegt_sich_bei_k1_oberem_rand"] = not zeile["traegt_sich_bei_k1_oberem_rand"]
        f = fehler(V.pruefe_deckungsrechnung(b, M, K1))
        self.assertTrue(any("traegt_sich_bei_k1_oberem_rand" in x.text for x in f), texte(f))

    def test_nicht_tragender_stand_gibt_warnung(self):
        # Den nicht tragenden Stand selbst herstellen, statt auf die echten Daten zu bauen: bis
        # zur V8-Kalibrierung trugen sich Hinterhof und Fachhaendler nicht, seitdem alle.
        b = self.kopie()
        zeile = b["deckungsrechnung"]["je_ausbaustand"][0]
        zeile["noetige_verkaeufe_je_marktmonat_mit_werkstatt"]["k1_oberer_rand"] = 999.0
        zeile["traegt_sich_bei_k1_oberem_rand"] = False
        befunde = V.pruefe_deckungsrechnung(b, M, K1)
        warnungen = [x for x in befunde if x.stufe == V.WARNUNG]
        self.assertTrue(any("traegt sich nicht" in x.text for x in warnungen),
                        "Die Deckungsrechnung muss melden, welcher Ausbaustand sich nicht traegt.")

    # ---------------------------------------------------------------- Erfolge, HU, Rest
    def test_trigger_mit_unbekannter_statistik(self):
        b = self.kopie()
        b["erfolge_entwurf"][0]["trigger"] = {"form": "statistik", "statistik": "gute_laune", "min": 1}
        f = fehler(V.pruefe_erfolge(b, KANON))
        self.assertTrue(f, "Ein Trigger auf eine unbekannte Statistik muss ein Fehler sein.")

    def test_trigger_mit_erfundener_form(self):
        b = self.kopie()
        b["erfolge_entwurf"][0]["trigger"] = {"form": "irgendwann", "ereignis": "aufgabe_delegiert"}
        f = fehler(V.pruefe_erfolge(b, KANON))
        self.assertTrue(f, texte(f))

    def test_alle_echten_trigger_sind_gueltig(self):
        for e in B["erfolge_entwurf"]:
            self.assertEqual([], pruefe_trigger(e["trigger"], KANON, e["arbeitstitel"]),
                             e["arbeitstitel"])

    def test_erfolg_ohne_zielquote(self):
        b = self.kopie()
        del b["erfolge_entwurf"][0]["zielquote"]
        f = fehler(V.pruefe_erfolge(b, KANON))
        self.assertTrue(any("zielquote" in x.text for x in f), texte(f))

    def test_hu_weicht_von_k1_ab(self):
        b = self.kopie()
        b["hu_vorbereitung"]["kosten_eur"] = 1
        f = fehler(V.pruefe_hu(b, M, K1))
        self.assertTrue(any("hu.kosten_eur" in x.text for x in f), texte(f))

    def test_hu_ohne_unvermeidbaren_mangel(self):
        b = self.kopie()
        b["hu_vorbereitung"]["vorbereitung"]["nicht_vermeidbar"] = []
        f = fehler(V.pruefe_hu(b, M, K1))
        self.assertTrue(any("keine Entscheidung" in x.text for x in f), texte(f))

    def test_hu_prueft_unbekannte_reparaturart(self):
        b = self.kopie()
        b["hu_vorbereitung"]["vorbereitung"]["geprueft_werden"] = ["motor_explodiert"]
        f = fehler(V.pruefe_hu(b, M, K1))
        self.assertTrue(any("keine Reparaturart" in x.text for x in f), texte(f))

    def test_meisterschaft_leiter_nicht_strenger(self):
        b = self.kopie()
        b["meisterschaft"][0]["leiter"][4]["durchlaufzeit_markttage_max"] = 20
        f = fehler(V.pruefe_meisterschaft(b, M))
        self.assertTrue(any("strenger" in x.text for x in f), texte(f))

    def test_meisterschaft_mit_unbekanntem_bereich(self):
        b = self.kopie()
        b["meisterschaft"][0]["bereich"] = "kaffeekochen"
        f = fehler(V.pruefe_meisterschaft(b, M))
        self.assertTrue(any("meisterschaftsbereiche" in x.text for x in f), texte(f))

    def test_pfusch_ereignisfolge_mit_unbekanntem_ereignis(self):
        b = self.kopie()
        b["pfusch_und_spaetfolgen"]["ereignisfolge"] = ["auto_kaputt"]
        f = fehler(V.pruefe_pfusch(b, M))
        self.assertTrue(any("steht nicht im Kanon" in x.text for x in f), texte(f))

    def test_smart_repair_ohne_grenzen(self):
        b = self.kopie()
        b["smart_repair"]["grenzen"] = []
        f = fehler(V.pruefe_pfusch(b, M))
        self.assertTrue(any("Offenlegungspflicht" in x.text for x in f), texte(f))

    def test_ueberwachsen_mit_zu_wenig_auswegen(self):
        b = self.kopie()
        b["ueberwachsen"]["auswege"] = ["aufgeben"]
        f = fehler(V.pruefe_pfusch(b, M))
        self.assertTrue(any("drei Auswege" in x.text for x in f), texte(f))

    def test_ueberwachsen_mit_unbekanntem_haertegrad(self):
        b = self.kopie()
        b["ueberwachsen"]["haertegrade"] = {"unmoeglich": "sehr hart"}
        f = fehler(V.pruefe_pfusch(b, M))
        self.assertTrue(any("kein Haertegrad" in x.text for x in f), texte(f))

    def test_teilebeschaffung_mit_unbekanntem_ort(self):
        b = self.kopie()
        b["teilebeschaffung"]["herkunft"][1]["ort"] = "teilehof_woanders"
        f = fehler(V.pruefe_pfusch(b, M))
        self.assertTrue(any("kanon orte" in x.text for x in f), texte(f))

    def test_teilebeschaffung_quoten_unvollstaendig(self):
        b = self.kopie()
        del b["teilebeschaffung"]["nicht_lieferbar_wahrscheinlichkeit"]["sonderteil"]
        f = fehler(V.pruefe_pfusch(b, M))
        self.assertTrue(any("genau die Herkuenfte" in x.text for x in f), texte(f))

    def test_tagesablauf_in_falscher_ordnung(self):
        b = self.kopie()
        b["tagesablauf_betrieb"][0]["phase"] = "nacht"
        f = fehler(V.pruefe_tagesablauf(b))
        self.assertTrue(any("morgen, tag, abend" in x.text for x in f), texte(f))

    def test_abendbericht_mit_zu_vielen_zahlen(self):
        b = self.kopie()
        for p in b["tagesablauf_betrieb"]:
            if p["phase"] == "abend":
                p["fuenf_zahlen"] = ["a", "b", "c", "d", "e", "f"]
        f = fehler(V.pruefe_tagesablauf(b))
        self.assertTrue(any("hoechstens fuenf" in x.text for x in f), texte(f))

    def test_endgame_zu_duenn(self):
        b = self.kopie()
        b["endgame"]["inhalte"] = ["mehr vom selben"]
        f = fehler(V.pruefe_tagesablauf(b))
        self.assertTrue(any("vier Inhalte" in x.text for x in f), texte(f))


class TestLeitplanken(unittest.TestCase):
    """Die Leitplanken des Projekts muessen in den Daten tatsaechlich stehen."""

    def test_aufbereitung_hebt_nie_die_technik(self):
        technik = set(K1["zustand"]["technikbauteile"]) - {"karosserie"}
        for s in B["aufbereitungsschritte"]:
            for bt in (s.get("wirkung_auf_eindruck") or {}):
                self.assertNotIn(bt, technik, f"{s['id']} hebt ein Technikbauteil.")

    def test_kein_wasch_minispiel(self):
        # R10 Abschnitt S.1: Aufbereitung bleibt Auftrag mit Abwaegung, nie Spielertaetigkeit.
        for s in B["aufbereitungsschritte"]:
            self.assertIn(s["delegierbar_ab"], M["rollen"], s["id"])
        text = " ".join(B["aufbereitung_grundsaetze"])
        self.assertIn("1,8", text, "Der Zahlenbeleg zum Waschen (1,8 Prozent) muss im Text stehen.")

    def test_erste_delegation_ist_billig_und_frueh(self):
        erste = B["mitarbeiter"]["delegation"]["stufen"][0]
        self.assertLessEqual(erste["kosten_eur"][0], 200)
        self.assertIn("Markttag 1", erste["wann"])

    def test_zielquote_besser_als_vorbild(self):
        self.assertGreater(B["mitarbeiter"]["delegation"]["zielquote_erster_delegationsmoment"], 0.031)

    def test_hofleitung_nur_kostendeckend(self):
        rolle = next(r for r in B["mitarbeiter"]["rollen"] if r["id"] == "hofleitung")
        text = " ".join(rolle["darf_nicht"] + [rolle["verguetung_kanon"]]).lower()
        self.assertIn("kostendeck", text, "Leitplanke: keine unendliche passive Geldquelle.")
        stufe = next(s for s in B["mitarbeiter"]["delegation"]["stufen"] if s["id"] == "hofleitung")
        self.assertIn("kostendeckend", stufe["sichtbar"])

    def test_kein_erfolg_ohne_begruendung(self):
        for e in B["erfolge_entwurf"]:
            self.assertTrue(e.get("_begruendung"), e["arbeitstitel"])

    def test_einstiegserfolg_vorhanden(self):
        quoten = [e["zielquote"] for e in B["erfolge_entwurf"]]
        self.assertGreaterEqual(max(quoten), 0.5,
                                "Es braucht einen Erfolg, den mehr als die Haelfte erreicht.")

    def test_jede_ausbaustufe_ist_sichtbar(self):
        for s in B["ausbaustufen"]:
            self.assertTrue(s["sichtbare_veraenderung"], s["id"])

    def test_erste_ausbaustufe_ist_billig(self):
        # R10 Regel 14: erste sichtbare Vergroesserung in der ersten Spielstunde.
        stufen = {s["id"]: s for s in B["ausbaustufen"]}
        erste = stufen["achter_ausstellungsplatz"]
        self.assertLessEqual(erste["kosten_eur"], 500)
        self.assertLessEqual(erste["dauer_tage"], 1)

    def test_jede_zahl_hat_eine_herkunft(self):
        for liste in ("arbeitsplaetze", "teilequalitaeten", "aufbereitungsschritte",
                      "ausbaustufen", "standorte", "laufende_kosten"):
            for e in B[liste]:
                self.assertTrue(e.get("_quelle"), f"{liste}/{e['id']} ohne _quelle")

    def test_offene_punkte_benannt(self):
        self.assertGreaterEqual(len(B["offene_punkte"]), 5)
        text = " ".join(B["offene_punkte"])
        self.assertIn("K1", text)
        self.assertIn("SCHAETZUNG", text)

    def test_k1_abgleich_benannt(self):
        self.assertGreaterEqual(len(B["_k1_abgleich"]), 3)


class TestToleranterLader(unittest.TestCase):
    """Eine kaputte Vorschlagsdatei eines anderen Kapitels darf diese Pruefung nicht stoppen."""

    def test_kaputte_fremde_datei_gibt_warnung(self):
        with tempfile.TemporaryDirectory() as tmp:
            os.makedirs(os.path.join(tmp, "daten", "kanon_vorschlaege"))
            with open(os.path.join(BASIS, "daten", "kanon.json"), encoding="utf-8") as q, \
                 open(os.path.join(tmp, "daten", "kanon.json"), "w", encoding="utf-8") as z:
                z.write(q.read())
            with open(os.path.join(tmp, "daten", "kanon_vorschlaege", "kaputt.json"),
                      "w", encoding="utf-8") as z:
                json.dump({"kennung": "x", "ereignisse": []}, z)
            kanon, befunde = V.lade_kanon_tolerant(tmp)
            self.assertTrue(kanon, "Der Kanon muss trotzdem geladen werden.")
            self.assertTrue(any(x.stufe == V.WARNUNG for x in befunde), texte(befunde))

    def test_fehlende_datei_ist_ein_fehler(self):
        with tempfile.TemporaryDirectory() as tmp:
            daten, befunde = V.lies_json(os.path.join(tmp, "gibtsnicht.json"))
            self.assertIsNone(daten)
            self.assertTrue(any(x.stufe == V.FEHLER for x in befunde))

    def test_kaputtes_json_ist_ein_fehler(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = os.path.join(tmp, "kaputt.json")
            with open(p, "w", encoding="utf-8") as z:
                z.write("{ das ist kein JSON")
            daten, befunde = V.lies_json(p)
            self.assertIsNone(daten)
            self.assertTrue(any("JSON" in x.text for x in befunde))

    def test_liste_statt_objekt_ist_ein_fehler(self):
        with tempfile.TemporaryDirectory() as tmp:
            p = os.path.join(tmp, "liste.json")
            with open(p, "w", encoding="utf-8") as z:
                json.dump([1, 2, 3], z)
            daten, befunde = V.lies_json(p)
            self.assertIsNone(daten)
            self.assertTrue(any("Objekt" in x.text for x in befunde))

    def test_nur_kanon_laesst_vorschlaege_weg(self):
        kanon, befunde = V.lade_kanon_tolerant(BASIS, nur_kanon=True)
        self.assertEqual([], kanon.get("_vorschlagsdateien"))
        self.assertTrue(any("nur-kanon" in x.text for x in befunde))


class TestKanonVorschlag(unittest.TestCase):
    """Die eigene Vorschlagsdatei muss sauber in den Kanon passen."""

    def setUp(self):
        p = os.path.join(BASIS, "daten", "kanon_vorschlaege", "k10_werkstatt_betrieb.json")
        self.v, befunde = V.lies_json(p)
        self.assertEqual([], befunde, texte(befunde))

    def test_nur_erlaubte_schluessel(self):
        from kanon_lib import ZUSAMMENFUEHRBARE_SCHLUESSEL
        for s in self.v:
            if s.startswith("_") or s in ("version", "regelversion", "stand", "kapitel"):
                continue
            self.assertIn(s, ZUSAMMENFUEHRBARE_SCHLUESSEL, s)

    def test_jeder_eintrag_hat_eine_id(self):
        # kanon_lib.lade_kanon verlangt 'id' auf JEDEM ergaenzten Eintrag.
        for s, liste in self.v.items():
            if not isinstance(liste, list):
                continue
            for e in liste:
                self.assertIn("id", e, f"{s}: {e}")
                self.assertTrue(V.ID_MUSTER.match(e["id"]), f"{s}: {e['id']}")

    def test_keine_doppelten_ids_gegen_den_kanon(self):
        basis_kanon, _ = V.lies_json(os.path.join(BASIS, "daten", "kanon.json"))
        for s, liste in self.v.items():
            if not isinstance(liste, list) or s not in basis_kanon:
                continue
            feld = "name" if s == "schnittstellen" else "id"
            vorhanden = {e.get(feld) for e in basis_kanon[s]}
            for e in liste:
                self.assertNotIn(e.get(feld), vorhanden, f"{s}: {e.get(feld)}")

    def test_keine_neuen_personen(self):
        # Der Kanon erlaubt hoechstens 18 Personen, und 18 sind vergeben.
        self.assertNotIn("personen", self.v)

    def test_jede_statistik_nennt_ihre_ereignisse(self):
        eigene = {e["id"] for e in self.v.get("ereignisse", [])}
        bekannte = M["ereignisse"] | eigene
        for s in self.v.get("statistiken", []):
            self.assertTrue(s.get("aus_ereignissen"), s["id"])
            for eid in s["aus_ereignissen"]:
                self.assertIn(eid, bekannte, f"{s['id']} -> {eid}")

    def test_jedes_ereignis_hat_bereich_und_parameter(self):
        bereiche = {x["id"] for x in KANON["ereignisbereiche"]}
        typen = {x["id"] for x in KANON["datentypen"]}
        for e in self.v.get("ereignisse", []):
            self.assertIn(e["bereich"], bereiche, e["id"])
            self.assertTrue(e.get("beschreibung"), e["id"])
            self.assertTrue(isinstance(e.get("parameter"), dict) and e["parameter"], e["id"])
            for name, typ in e["parameter"].items():
                self.assertIn(typ, typen, f"{e['id']}.{name}")

    def test_kanon_mit_k10_laeuft_durch(self):
        from kanon_lib import pruefe_kanon
        basis_kanon, _ = V.lies_json(os.path.join(BASIS, "daten", "kanon.json"))
        for s, liste in self.v.items():
            if not isinstance(liste, list) or s not in basis_kanon:
                continue
            basis_kanon[s].extend(liste)
        self.assertEqual([], pruefe_kanon(basis_kanon))


if __name__ == "__main__":
    unittest.main(verbosity=2)
