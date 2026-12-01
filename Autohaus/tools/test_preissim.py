# -*- coding: utf-8 -*-
"""Tests fuer tools/preissim.py und daten/preismodell.json (Kapitel K1).

Geprueft wird in fuenf Gruppen:
  1. Monotonie      - jede Formel zeigt in die Richtung, die die Recherche belegt
  2. Randfaelle     - Alter 0, Kilometerstand 0, Zustand 5, negative Marge, leere Liste
  3. Determinismus  - gleicher Seed ergibt denselben Verlauf, auch ueber zwei Laeufe
  4. Zielbereiche   - die belegten Anker (25 EUR Standkosten, 56 Markttage, Rendite) werden getroffen
  5. Exploitschutz  - keine Strategie waechst unbegrenzt, jeder Deckel greift

Ausfuehren:
    cd Autohaus && python3 -m unittest discover -s tools -t tools -v
oder
    cd Autohaus && python3 tools/test_preissim.py
"""

from __future__ import annotations

import copy
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import preissim as P  # noqa: E402


MODELL = P.lade_modell()
KANON = P.lade_kanon_daten()
TAG = P.tag_aus_spieltag(1)
# Die Eichung aus R1 (Standzeit, Elastizitaet) beschreibt den Markt ohne die Vertrauenswirkung
# der Stufen-Neuauslegung; Tests dieser Eichung rechnen deshalb mit ausgeschalteter Wirkung.
MARKT_OHNE_VERTRAUEN = copy.deepcopy(MODELL)
MARKT_OHNE_VERTRAUEN["verkaufswahrscheinlichkeit"]["vertrauen_hebt_inseratsniveau"] = False


def fahrzeug(**kw) -> P.Fahrzeug:
    """Ein unauffaelliges Referenzfahrzeug, einzelne Werte ueberschreibbar."""
    grund = dict(segment="kompaktklasse", marke="vorlander", antrieb="benzin",
                 alter_jahre=8.0, km=112000, region="walbek", ausstattung=["basis"])
    grund.update(kw)
    return P.Fahrzeug(**grund)


def wert(f: P.Fahrzeug, tag: P.Tag = TAG, seed: str = "test") -> float:
    return P.marktwert(f, tag, None, seed, MODELL, KANON)["marktwert_eur"]


# --------------------------------------------------------------------------- 1. Monotonie

class Monotonie(unittest.TestCase):

    def test_alterskurve_fallt_streng(self):
        werte = [P.alterskurve(a, "kompaktklasse", "benzin", None, MODELL, KANON)
                 for a in (0, 1, 2, 3, 5, 8, 12, 15, 20)]
        for vorher, nachher in zip(werte, werte[1:]):
            self.assertLess(nachher, vorher, f"Alterskurve steigt: {werte}")
        self.assertAlmostEqual(werte[0], 1.0, places=6)

    def test_alterskurve_nie_negativ_und_nie_ueber_eins(self):
        for alter in range(0, 60):
            for segment in KANON["segmente"]:
                f = P.alterskurve(alter, segment, "benzin", None, MODELL, KANON)
                self.assertGreaterEqual(f, 0.0)
                self.assertLessEqual(f, 1.0001, f"{segment} bei {alter} Jahren: {f}")

    def test_oldtimer_steigt_nur_in_den_erlaubten_segmenten(self):
        """R1 Abschnitt 1.4: Wiederanstieg betrifft wenige Modelle, nicht 'alte Autos'."""
        old = MODELL["alterskurve"]["oldtimer"]
        erlaubt = old["nur_bei_segmenten"][0]
        self.assertGreater(P.alterskurve(40, erlaubt, "benzin", None, MODELL, KANON),
                           P.alterskurve(40, "kompaktklasse", "benzin", None, MODELL, KANON)
                           / P.alterskurve(30, "kompaktklasse", "benzin", None, MODELL, KANON)
                           * P.alterskurve(30, erlaubt, "benzin", None, MODELL, KANON) * 0.999)
        # Die Kompaktklasse bekommt keinen Wiederanstieg
        self.assertNotIn("kompaktklasse", old["nur_bei_segmenten"])

    def test_kilometerfaktor_fallt_mit_laufleistung(self):
        werte = [P.kilometerfaktor(km, 8.0, MODELL) for km in range(0, 320000, 10000)]
        for vorher, nachher in zip(werte, werte[1:]):
            self.assertLessEqual(nachher, vorher + 1e-12, f"Kilometerfaktor steigt: {werte}")

    def test_kilometerschwellen_erzeugen_echte_spruenge(self):
        """R1 Q7: Wertknick bei 100.000 und 150.000 km - im Spiel sichtbar und lernbar."""
        for schwelle in MODELL["kilometer"]["schwellen_km"]:
            davor = P.kilometerfaktor(schwelle - 1, 20.0, MODELL)
            danach = P.kilometerfaktor(schwelle, 20.0, MODELL)
            self.assertLess(danach, davor * 0.995,
                            f"Kein Sprung bei {schwelle} km: {davor} -> {danach}")

    def test_marktwert_fallt_mit_schlechterem_zustand(self):
        letzte = None
        for stufe in (1, 2, 3, 4):
            f = fahrzeug(zustand=dict(P.STANDARDZUSTAND) | {"motor": stufe, "lack": stufe})
            jetzt = wert(f)
            if letzte is not None:
                self.assertLess(jetzt, letzte, f"Zustand {stufe} ist nicht billiger")
            letzte = jetzt

    def test_marktwert_steigt_mit_ausstattung(self):
        ohne = wert(fahrzeug(ausstattung=["basis"]))
        mit = wert(fahrzeug(ausstattung=["basis", "komfort", "sicherheit", "infotainment"]))
        self.assertGreater(mit, ohne)

    def test_unfall_und_wasserschaden_senken_den_wert(self):
        sauber = wert(fahrzeug())
        self.assertLess(wert(fahrzeug(unfall="leicht", unfall_reparaturkosten_eur=1800)), sauber)
        self.assertLess(wert(fahrzeug(unfall="schwer", unfall_reparaturkosten_eur=9000)),
                        wert(fahrzeug(unfall="mittel", unfall_reparaturkosten_eur=4600)))
        self.assertLess(wert(fahrzeug(wasserschaden=True)), sauber * 0.8)

    def test_historienluecken_senken_den_wert_mit_untergrenze(self):
        sauber = wert(fahrzeug())
        eine = wert(fahrzeug(historienluecken=1))
        viele = wert(fahrzeug(historienluecken=12))
        self.assertLess(eine, sauber)
        self.assertLess(viele, eine)
        untergrenze = MODELL["historie"]["historienluecke"]["faktor_untergrenze"]
        self.assertGreaterEqual(viele, sauber * untergrenze * 0.999)

    def test_verkaufswahrscheinlichkeit_fallt_mit_dem_preis(self):
        f = fahrzeug(fotos=12, kanaele=["hof", "onlineboerse"], historie_offengelegt=True,
                     beschreibung_vollstaendig=True)
        niveau = P.marktwert(f, TAG, None, "test", MODELL, KANON)["inseratsniveau_eur"]
        werte = [P.verkaufswahrscheinlichkeit(f, niveau * (1 + o), TAG, None, "test",
                                              MODELL, KANON)["p"]
                 for o in (-0.15, -0.10, -0.05, 0.0, 0.05, 0.10, 0.15)]
        for vorher, nachher in zip(werte, werte[1:]):
            self.assertLessEqual(nachher, vorher + 1e-12, f"p steigt mit dem Preis: {werte}")

    def test_elastizitaet_entspricht_dem_parameter_k(self):
        """p(Abweichung) = p0 * exp(-k * Abweichung) - genau so, wie R1 Abschnitt 5.5 es vorgibt.

        Herausgerechnet wird der Preisklassenfaktor: er haengt ebenfalls am Preis (R1 Q36,
        Nachfrageknick ueber 30.000 EUR) und verstaerkt die Elastizitaet um einen knappen
        Prozentpunkt. Nach seiner Bereinigung muss genau die Exponentialkurve uebrig bleiben.
        """
        f = fahrzeug(fotos=12, kanaele=["hof", "onlineboerse"], historie_offengelegt=True,
                     beschreibung_vollstaendig=True)
        niveau = P.marktwert(f, TAG, None, "test", MARKT_OHNE_VERTRAUEN, KANON)["inseratsniveau_eur"]
        k = MODELL["verkaufswahrscheinlichkeit"]["k"]
        p0 = (P.verkaufswahrscheinlichkeit(f, niveau, TAG, None, "test", MARKT_OHNE_VERTRAUEN, KANON)["p"]
              / P._preisklassenfaktor(niveau, MARKT_OHNE_VERTRAUEN))
        for offset in (-0.05, -0.02, 0.02, 0.05):
            preis = niveau * (1 + offset)
            p = (P.verkaufswahrscheinlichkeit(f, preis, TAG, None, "test", MARKT_OHNE_VERTRAUEN, KANON)["p"]
                 / P._preisklassenfaktor(preis, MARKT_OHNE_VERTRAUEN))
            self.assertAlmostEqual(p / p0, pow(2.718281828459045, -k * offset), places=5)

    def test_preisklasse_verstaerkt_die_elastizitaet_leicht(self):
        """Der Nachfrageknick ueber 30.000 EUR wirkt zusaetzlich zur Preiselastizitaet."""
        unter = P._preisklassenfaktor(15000, MODELL)
        ueber = P._preisklassenfaktor(35000, MODELL)
        self.assertGreater(unter, ueber, "Billige Fahrzeuge muessen gefragter sein (R1 Q36)")
        self.assertGreater(P._preisklassenfaktor(20000, MODELL),
                           P._preisklassenfaktor(30000, MODELL) * 1.3,
                           "Der Knick ueber 30.000 EUR ist nicht deutlich genug")

    def test_standkosten_steigen_mit_tagen_und_mit_wert(self):
        f = fahrzeug()
        eins = P.standkosten(1, f, TAG, None, "test", MODELL, KANON)["gesamt_eur"]
        zehn = P.standkosten(10, f, TAG, None, "test", MODELL, KANON)["gesamt_eur"]
        self.assertAlmostEqual(zehn, eins * 10, places=6)
        billig = P.standkosten(1, f, TAG, None, "test", MODELL, KANON,
                               wert_eur=5000)["satz_eur_je_markttag"]
        teuer = P.standkosten(1, f, TAG, None, "test", MODELL, KANON,
                              wert_eur=50000)["satz_eur_je_markttag"]
        self.assertLess(billig, teuer)

    def test_max_einkaufspreis_steigt_mit_dem_marktwert(self):
        letzte = None
        for segment in ("kleinwagen", "kompaktklasse", "mittelklasse", "obere_mittelklasse"):
            g = P.max_einkaufspreis(fahrzeug(segment=segment), TAG, None, "standard", None,
                                    "eigene_werkstatt", True, None, "test", MODELL, KANON)
            if letzte is not None:
                self.assertGreater(g["max_einkaufspreis_eur"], letzte)
            letzte = g["max_einkaufspreis_eur"]

    def test_max_einkaufspreis_fallt_mit_hoeherem_zielrohertrag(self):
        f = fahrzeug()
        niedrig = P.max_einkaufspreis(f, TAG, 0.04, "standard", None, "eigene_werkstatt", True,
                                      None, "test", MODELL, KANON)["max_einkaufspreis_eur"]
        hoch = P.max_einkaufspreis(f, TAG, 0.15, "standard", None, "eigene_werkstatt", True,
                                   None, "test", MODELL, KANON)["max_einkaufspreis_eur"]
        self.assertLess(hoch, niedrig)

    def test_billige_fahrzeuge_brauchen_den_groesseren_abschlag(self):
        """R2 Abschnitt 9: bei einem 3.000-EUR-Auto kosten Pruefung, Transport und Ruecklage
        prozentual dramatisch mehr als bei einem 30.000-EUR-Auto."""
        anteile = []
        for segment in ("kleinwagen", "kompaktklasse", "mittelklasse", "suv_gelaendewagen"):
            g = P.max_einkaufspreis(fahrzeug(segment=segment), TAG, None, "standard", None,
                                    "eigene_werkstatt", True, None, "test", MODELL, KANON)
            anteile.append(g["handelsspanne_prozent"])
        for vorher, nachher in zip(anteile, anteile[1:]):
            self.assertLess(nachher, vorher, f"Abschlagsbedarf steigt mit dem Wert: {anteile}")

    def test_zahlungsbereitschaft_folgt_dem_kundentyp(self):
        f = fahrzeug()
        schnaeppchen = P.zahlungsbereitschaft("schnaeppchenjaeger", f, TAG, None, 0.5, False,
                                              None, "test", MODELL, KANON)
        enthusiast = P.zahlungsbereitschaft("enthusiast", f, TAG, None, 0.5, False,
                                            None, "test", MODELL, KANON)
        self.assertLess(schnaeppchen["zahlungsbereitschaft_eur"],
                        enthusiast["zahlungsbereitschaft_eur"])

    def test_vertrauen_hebt_die_zahlungsbereitschaft_betrug_senkt_sie(self):
        offen = P.zahlungsbereitschaft("familie", fahrzeug(historie_offengelegt=True,
                                                           gutachten_vorhanden=True), TAG,
                                       None, 0.5, False, None, "test", MODELL, KANON)
        ertappt = P.zahlungsbereitschaft("familie", fahrzeug(tacho_nachgewiesen=True), TAG,
                                         None, 0.5, False, None, "test", MODELL, KANON)
        self.assertGreater(offen["zahlungsbereitschaft_eur"], ertappt["zahlungsbereitschaft_eur"])

    def test_reparatur_wird_mit_stufe_und_qualitaet_teurer(self):
        f = fahrzeug()
        not_ = P.reparaturkosten(f, "motor", "notloesung", "eigene_werkstatt", 4, MODELL, KANON)
        std = P.reparaturkosten(f, "motor", "standard", "eigene_werkstatt", 4, MODELL, KANON)
        neu = P.reparaturkosten(f, "motor", "neuteil", "eigene_werkstatt", 4, MODELL, KANON)
        self.assertLess(not_["gesamt_eur"], std["gesamt_eur"])
        self.assertLess(std["gesamt_eur"], neu["gesamt_eur"])
        stufe3 = P.reparaturkosten(f, "motor", "standard", "eigene_werkstatt", 3, MODELL, KANON)
        self.assertLess(stufe3["gesamt_eur"], std["gesamt_eur"])

    def test_aufbereitung_hebt_nie_die_technik(self):
        """Kanon-Schnittstelle aufbereitungswirkung: Politur ersetzt keinen Motor."""
        f = fahrzeug(zustand=dict(P.STANDARDZUSTAND) | {"motor": 4, "lack": 4})
        w = P.aufbereitungswirkung(f, "premium", MODELL, KANON)
        self.assertEqual(w["zustand_nachher"]["motor"], 4)
        self.assertLess(w["zustand_nachher"]["lack"], 4)

    def test_saison_cabrio_im_mai_teurer_als_im_november(self):
        mai = P.saisonfaktor("cabrio_roadster", 5, MODELL)
        november = P.saisonfaktor("cabrio_roadster", 11, MODELL)
        self.assertGreater(mai, november)
        # und die Amplitude bleibt in der vorgeschlagenen Spanne aus R1 Abschnitt 2.9
        self.assertLess(mai - november, 0.25)

    def test_gewaehrleistungsruecklage_steigt_mit_alter_und_maengeln(self):
        jung = P.gewaehrleistungsrisiko(fahrzeug(alter_jahre=3.0), 15000, True, MODELL)
        alt = P.gewaehrleistungsrisiko(fahrzeug(alter_jahre=16.0), 15000, True, MODELL)
        self.assertLess(jung["ruecklage_eur"], alt["ruecklage_eur"])
        mangel = P.gewaehrleistungsrisiko(
            fahrzeug(alter_jahre=3.0, zustand=dict(P.STANDARDZUSTAND) | {"motor": 4}),
            15000, True, MODELL)
        self.assertGreater(mangel["ruecklage_eur"], jung["ruecklage_eur"])

    def test_offenlegung_senkt_das_gewaehrleistungsrisiko(self):
        f = fahrzeug(zustand=dict(P.STANDARDZUSTAND) | {"motor": 3})
        offen = P.gewaehrleistungsrisiko(f, 12000, True, MODELL)["ruecklage_eur"]
        verschwiegen = P.gewaehrleistungsrisiko(f, 12000, False, MODELL)["ruecklage_eur"]
        self.assertLess(offen, verschwiegen)


# --------------------------------------------------------------------------- 2. Randfaelle

class Randfaelle(unittest.TestCase):

    def test_alter_null_und_negativ(self):
        self.assertAlmostEqual(P.alterskurve(0, "kompaktklasse", "benzin", None, MODELL, KANON),
                               1.0, places=6)
        self.assertAlmostEqual(P.alterskurve(-5, "kompaktklasse", "benzin", None, MODELL, KANON),
                               1.0, places=6)

    def test_kilometerstand_null_bekommt_den_gedeckelten_zuschlag(self):
        f = P.kilometerfaktor(0, 10.0, MODELL)
        deckel = 1.0 + MODELL["kilometer"]["zuschlag_deckel"]
        self.assertAlmostEqual(f, deckel, places=6)

    def test_kilometerfaktor_hat_eine_untergrenze(self):
        untergrenze = MODELL["kilometer"]["faktor_untergrenze"]
        self.assertAlmostEqual(P.kilometerfaktor(2_000_000, 1.0, MODELL), untergrenze, places=6)

    def test_nicht_fahrbereites_fahrzeug_bekommt_keinen_bodenwert(self):
        """Der Bodenwert ist der Nutzwert eines fahrenden Autos. Stufe 5 faellt darunter."""
        kaputt = fahrzeug(alter_jahre=22.0, km=260000,
                          zustand=dict(P.STANDARDZUSTAND) | {"motor": 5})
        fahrbar = fahrzeug(alter_jahre=22.0, km=260000)
        self.assertFalse(kaputt.fahrbereit())
        self.assertTrue(fahrbar.fahrbereit())
        b = P.bodenwert(fahrbar, MODELL, KANON)
        self.assertGreaterEqual(wert(fahrbar), b["bodenwert"] * 0.999)
        self.assertLess(wert(kaputt), wert(fahrbar))

    def test_marktwert_faellt_nie_unter_den_schrottwert(self):
        for alter in (20, 30, 45):
            f = fahrzeug(alter_jahre=alter, km=400000,
                         zustand={k: 4 for k in P.STANDARDZUSTAND})
            b = P.bodenwert(f, MODELL, KANON)
            self.assertGreaterEqual(wert(f), b["schrottwert"] * 0.999)

    def test_marktwert_ist_fuer_jedes_segment_und_jeden_antrieb_positiv(self):
        for segment in KANON["segmente"]:
            for antrieb in KANON["antriebe"]:
                f = fahrzeug(segment=segment, antrieb=antrieb)
                self.assertGreater(wert(f), 0.0, f"{segment}/{antrieb}")

    def test_differenzbesteuerung_bei_negativer_marge_ist_null(self):
        d = P.differenzbesteuerung(10000, 8000, MODELL)
        self.assertEqual(d["umsatzsteuer_eur"], 0.0)
        self.assertLess(d["marge_eur"], 0)

    def test_differenzbesteuerung_trifft_das_rechenbeispiel_aus_r2(self):
        """R2 Abschnitt 4: Einkauf 8.000, Verkauf 10.000 -> enthaltene USt 319,33 EUR."""
        d = P.differenzbesteuerung(8000, 10000, MODELL)
        self.assertAlmostEqual(d["umsatzsteuer_eur"], 319.33, places=2)
        self.assertAlmostEqual(d["marge_nach_steuer_eur"], 1680.67, places=2)

    def test_umsatzsteuerfaktor_ist_genau_19_durch_119(self):
        self.assertAlmostEqual(MODELL["steuern"]["faktor_in_der_marge"], 19.0 / 119.0, places=12)

    def test_reparatur_mindert_die_umsatzsteuer_nicht(self):
        """Paragraf 25a UStG: Reparaturkosten mindern die Bemessungsgrundlage nicht."""
        self.assertFalse(MODELL["steuern"]["reparatur_mindert_marge"])
        ohne = P.differenzbesteuerung(8000, 12000, MODELL)["umsatzsteuer_eur"]
        self.assertAlmostEqual(ohne, 4000 * 19 / 119, places=6)

    def test_preislabel_an_jeder_schwelle(self):
        self.assertEqual(P.preislabel(9000, 10000, MODELL)["label"], "toppreis")
        self.assertEqual(P.preislabel(9600, 10000, MODELL)["label"], "guter_preis")
        self.assertEqual(P.preislabel(10000, 10000, MODELL)["label"], "fairer_preis")
        self.assertEqual(P.preislabel(10500, 10000, MODELL)["label"], "erhoeht")
        self.assertEqual(P.preislabel(13000, 10000, MODELL)["label"], "hoch")

    def test_preislabel_bei_niveau_null(self):
        self.assertEqual(P.preislabel(5000, 0, MODELL)["label"], "fairer_preis")

    def test_preislabel_kennt_nur_kanon_bezeichner(self):
        for stufe in MODELL["preislabel"]["schwellen"]:
            self.assertIn(stufe["id"], KANON["preislabels"])

    def test_nachlass_bleibt_in_seinen_grenzen(self):
        cfg = MODELL["nachlass"]
        for i in range(400):
            u = i / 400.0
            n = P.verhandlungsnachlass(u, 0, "familie", MODELL)
            self.assertGreaterEqual(n, 0.0)
            self.assertLessEqual(n, cfg["harte_obergrenze_prozent"] + 1e-12)
        # auch mit allen Zuschlaegen zugleich
        n = P.verhandlungsnachlass(0.999, 400, "exporthaendler", MODELL)
        self.assertLessEqual(n, cfg["harte_obergrenze_prozent"] + 1e-12)

    def test_nachlass_waechst_mit_der_standzeit(self):
        kurz = P.verhandlungsnachlass(0.5, 0, "familie", MODELL)
        lang = P.verhandlungsnachlass(0.5, 95, "familie", MODELL)
        self.assertGreater(lang, kurz)

    def test_standzeit_prognose_bei_winzigem_p_bleibt_endlich(self):
        f = fahrzeug(fotos=0, kanaele=["hof"])
        niveau = P.marktwert(f, TAG, None, "test", MODELL, KANON)["inseratsniveau_eur"]
        prognose = P.standzeit_prognose(f, niveau * 3, TAG, seed="test",
                                        modell=MODELL, kanon=KANON)
        self.assertGreater(prognose["standzeit_markttage"], 0)
        self.assertLess(prognose["standzeit_markttage"], 10000)

    def test_unbekannte_region_und_kundentyp_fallen_auf_standardwerte_zurueck(self):
        self.assertGreater(P.regionsfaktor("kompaktklasse", "gibt_es_nicht", MODELL, KANON), 0.5)
        zb = P.zahlungsbereitschaft("gibt_es_nicht", fahrzeug(), TAG, None, 0.5, False,
                                    None, "test", MODELL, KANON)
        self.assertGreater(zb["zahlungsbereitschaft_eur"], 0)

    def test_budget_deckelt_die_zahlungsbereitschaft(self):
        zb = P.zahlungsbereitschaft("enthusiast", fahrzeug(), TAG, 4000.0, 1.0, False,
                                    None, "test", MODELL, KANON)
        self.assertLessEqual(zb["zahlungsbereitschaft_eur"], 4000.0)
        mit = P.zahlungsbereitschaft("enthusiast", fahrzeug(), TAG, 4000.0, 1.0, True,
                                     None, "test", MODELL, KANON)
        self.assertGreater(mit["zahlungsbereitschaft_eur"], 4000.0)

    def test_aufbereitung_keine_kostet_nichts(self):
        w = P.aufbereitungswirkung(fahrzeug(), "keine", MODELL, KANON)
        self.assertEqual(w["kosten_eur"], 0)
        self.assertEqual(w["dauer_markttage"], 0)

    def test_hu_erwartungskosten_nur_technik_keine_optik(self):
        """Die HU prueft Technik. Ein stumpfer Lack faellt nicht durch."""
        optik = fahrzeug(hu_gueltig=False, zustand=dict(P.STANDARDZUSTAND) | {"lack": 4})
        technik = fahrzeug(hu_gueltig=False, zustand=dict(P.STANDARDZUSTAND) | {"bremsen": 4})
        self.assertLess(P.hu_erwartungskosten(optik, MODELL, KANON)["gesamt_eur"],
                        P.hu_erwartungskosten(technik, MODELL, KANON)["gesamt_eur"])
        self.assertEqual(P.hu_erwartungskosten(optik, MODELL, KANON)["gebuehr_eur"],
                         MODELL["hu"]["kosten_eur"])

    def test_erzeuge_angebot_liefert_immer_gueltige_kanon_bezeichner(self):
        for nummer in range(300):
            f = P.erzeuge_angebot("test", nummer, TAG, "walbek", MODELL, KANON)
            self.assertIn(f.segment, KANON["segmente"])
            self.assertIn(f.marke, KANON["marken"])
            self.assertIn(f.antrieb, KANON["antriebe"])
            self.assertIn(f.einkaufsquelle, KANON["einkaufsquellen"])
            self.assertGreaterEqual(f.km, 0)
            self.assertGreater(f.alter_jahre, 0)
            for bauteil, stufe in f.zustand.items():
                self.assertIn(bauteil, KANON["bauteile"])
                self.assertIn(stufe, (1, 2, 3, 4, 5))


# --------------------------------------------------------------------------- 3. Determinismus

class Determinismus(unittest.TestCase):

    def test_gleicher_seed_gleiches_fahrzeug(self):
        a = P.erzeuge_angebot("saat-x", 17, TAG, "walbek", MODELL, KANON)
        b = P.erzeuge_angebot("saat-x", 17, TAG, "walbek", MODELL, KANON)
        self.assertEqual(a, b)

    def test_anderer_seed_anderes_fahrzeug(self):
        a = [P.erzeuge_angebot("saat-a", i, TAG, "walbek", MODELL, KANON) for i in range(40)]
        b = [P.erzeuge_angebot("saat-b", i, TAG, "walbek", MODELL, KANON) for i in range(40)]
        self.assertNotEqual(a, b)

    def test_marktwert_ist_reproduzierbar(self):
        f = fahrzeug()
        self.assertEqual(wert(f, seed="saat-1"), wert(f, seed="saat-1"))

    def test_marktursachen_sind_reproduzierbar_und_benannt(self):
        m1 = P.Markt("saat-1", MODELL, KANON, 2352)
        m2 = P.Markt("saat-1", MODELL, KANON, 2352)
        bekannte = {u["id"] for u in MODELL["marktindex"]["ursachen"]}
        for markttag in range(0, 2352, 97):
            a = m1.index("kompaktklasse", markttag)
            b = m2.index("kompaktklasse", markttag)
            self.assertEqual(a, b)
            for ursache in a["ursachen"]:
                self.assertIn(ursache, bekannte, "Preisbewegung ohne benannte Ursache")

    def test_marktindex_bleibt_in_seinen_grenzen(self):
        unten, oben = MODELL["marktindex"]["grenzen"]
        m = P.Markt("saat-2", MODELL, KANON, 2352 * 2)
        for segment in KANON["segmente"]:
            for markttag in range(0, 2352 * 2, 53):
                w = m.index(segment, markttag)["wert"]
                self.assertGreaterEqual(w, unten - 1e-9)
                self.assertLessEqual(w, oben + 1e-9)

    def test_zwei_laeufe_eines_betriebs_sind_identisch(self):
        a = P.Betrieb("saat-d", "lehrbuch", "fachhaendler", 1, "walbek", MODELL, KANON).laufe()
        b = P.Betrieb("saat-d", "lehrbuch", "fachhaendler", 1, "walbek", MODELL, KANON).laufe()
        for schluessel in ("geschaefte", "umsatz_eur", "ergebnis_eur", "eigenkapital_ende_eur",
                           "mittlere_standtage", "abgaben_grosshandel"):
            self.assertEqual(a[schluessel], b[schluessel], schluessel)

    def test_unterschiedliche_seeds_ergeben_unterschiedliche_laeufe(self):
        a = P.Betrieb("saat-1", "lehrbuch", "fachhaendler", 1, "walbek", MODELL, KANON).laufe()
        b = P.Betrieb("saat-2", "lehrbuch", "fachhaendler", 1, "walbek", MODELL, KANON).laufe()
        self.assertNotEqual(a["umsatz_eur"], b["umsatz_eur"])

    def test_kein_modul_zufall_im_spiel(self):
        """Zufall ausschliesslich ueber den Seed: random.seed darf nichts aendern."""
        import random
        random.seed(1)
        a = P.Betrieb("saat-r", "lehrbuch", "kleinhaendler", 1, "walbek", MODELL, KANON).laufe()
        random.seed(999)
        b = P.Betrieb("saat-r", "lehrbuch", "kleinhaendler", 1, "walbek", MODELL, KANON).laufe()
        self.assertEqual(a["ergebnis_eur"], b["ergebnis_eur"])


# --------------------------------------------------------------------------- 4. Zielbereiche

class Zielbereiche(unittest.TestCase):

    def test_standkosten_des_durchschnittsfahrzeugs_treffen_die_belegten_25_euro(self):
        """R1 Q13 und Q14: rund 25 EUR je Pkw und Standtag, Bereich 20 bis 30 EUR."""
        wert_durchschnitt = (MODELL["niveau"]["pruefwert_angebotspreis_haendlerbestand_eur"]
                             / (1.0 + MODELL["niveau"]["inseratspuffer_markt"]))
        unten, oben = MODELL["standkosten"]["pruefwert_bereich_eur"]
        for region in MODELL["region"]["stellplatzkosten_eur_je_markttag"]:
            if region.startswith("_"):
                continue
            satz = P.standkosten(1, fahrzeug(segment="mittelklasse", alter_jahre=3.8, km=53000,
                                             region=region), TAG, None, "test", MODELL, KANON,
                                 wert_eur=wert_durchschnitt)["satz_eur_je_markttag"]
            self.assertGreaterEqual(satz, unten, f"{region}: {satz:.2f} EUR je Markttag")
            self.assertLessEqual(satz, oben, f"{region}: {satz:.2f} EUR je Markttag")

    def test_standkosten_je_fahrzeug_bei_56_tagen_rund_1400_euro(self):
        wert_durchschnitt = (MODELL["niveau"]["pruefwert_angebotspreis_haendlerbestand_eur"]
                             / (1.0 + MODELL["niveau"]["inseratspuffer_markt"]))
        gesamt = P.standkosten(56, fahrzeug(segment="mittelklasse", alter_jahre=3.8, km=53000),
                               TAG, None, "test", MODELL, KANON,
                               wert_eur=wert_durchschnitt)["gesamt_eur"]
        soll = MODELL["standkosten"]["pruefwert_je_fahrzeug_eur"]
        self.assertAlmostEqual(gesamt / soll, 1.0, delta=0.12)

    def test_jahresraten_werden_durch_das_marktjahr_geteilt(self):
        """Ein Markttag ist ein echter Tag. Jahresraten gehoeren durch 336, nicht durch 2352."""
        self.assertEqual(MODELL["zeit"]["markttage_je_marktjahr"], 336)
        self.assertEqual(MODELL["zeit"]["markttage_je_jahr"],
                         MODELL["zeit"]["markttage_je_marktjahr"]
                         * MODELL["zeit"]["marktjahre_je_spieljahr"])
        teile = P.standkosten(1, fahrzeug(), TAG, None, "test", MODELL, KANON, wert_eur=20000)
        erwartet = ((teile["wertverlustrate_jahr"] + teile["zinsrate_jahr"]) * 20000
                    / MODELL["zeit"]["markttage_je_marktjahr"])
        self.assertAlmostEqual(teile["wertanteil_eur"], erwartet, places=6)

    def test_standzeit_zum_inseratsniveau_liegt_bei_56_markttagen(self):
        """R1 Q11: 55 bis 56 Tage im Marktdurchschnitt, also ohne Vertrauenswirkung. Bereinigt um Nachfrage und Preisklasse muss p0 herauskommen."""
        f = fahrzeug(alter_jahre=5.0, km=70000, fotos=12, kanaele=["hof", "onlineboerse"],
                     historie_offengelegt=True, beschreibung_vollstaendig=True)
        niveau = P.marktwert(f, TAG, None, "anker", MARKT_OHNE_VERTRAUEN, KANON)["inseratsniveau_eur"]
        p = P.verkaufswahrscheinlichkeit(f, niveau, TAG, None, "anker", MARKT_OHNE_VERTRAUEN, KANON)["p"]
        nf = P.nachfrage_index("kompaktklasse", "walbek", TAG, None, "anker",
                               MARKT_OHNE_VERTRAUEN, KANON)["wert"]
        pk = P._preisklassenfaktor(niveau, MARKT_OHNE_VERTRAUEN)
        bereinigt = 1.0 / (p / nf / pk)
        self.assertAlmostEqual(bereinigt, MODELL["verkaufswahrscheinlichkeit"]
                               ["zielstandzeit_markttage"], delta=3.0)

    def test_referenzinserat_hat_genau_den_sichtbarkeitsfaktor_eins(self):
        cfg = MODELL["verkaufswahrscheinlichkeit"]["sichtbarkeit"]
        self.assertAlmostEqual(cfg["kanal"]["hof"] + cfg["kanal"]["onlineboerse"], 1.0, places=6)
        self.assertAlmostEqual(cfg["faktor_fotos_gut"], 1.0, places=6)

    def test_alle_ankerproben_liegen_im_toleranzband(self):
        befunde = P.anker_probe(MODELL, KANON)
        self.assertGreaterEqual(len(befunde), 12)
        schlimm = [a for a in befunde if abs(a["abweichung_prozent"]) > 0.35]
        self.assertEqual(schlimm, [], f"Anker weicht um mehr als 35 Prozent ab: {schlimm}")
        mittel = sum(abs(a["abweichung_prozent"]) for a in befunde) / len(befunde)
        self.assertLess(mittel, 0.12, f"Mittlere Ankerabweichung {mittel:.1%}")

    def test_restwert_nach_einem_jahr_und_bev_nach_drei_jahren(self):
        """R1 Q3: 24 bis 25 Prozent Verlust im ersten Jahr. R1 Q25: BEV 49 Prozent nach 3 Jahren."""
        self.assertAlmostEqual(P.alterskurve(1.0, "kompaktklasse", "benzin", None, MODELL, KANON),
                               0.76, delta=0.015)
        self.assertAlmostEqual(P.alterskurve(3.0, "kompaktklasse", "elektro", None, MODELL, KANON),
                               0.49, delta=0.03)

    def test_lehrbuchstrategie_erreicht_die_zielbereiche(self):
        kz = MODELL["kennzahlen"]
        e = P.simuliere_strategie("lehrbuch", ["saat-1", "saat-2"], 2, "fachhaendler",
                                  MODELL, KANON)
        self.assertEqual(e["pleiten"], 0, "Die Lehrbuchstrategie darf nicht insolvent gehen")
        unten, oben = kz["standzeit_markttage_ziel"]
        self.assertGreaterEqual(e["mittlere_standtage"], unten - 10)
        self.assertLessEqual(e["mittlere_standtage"], oben + 10)
        unten, oben = kz["lagerumschlag_je_marktjahr_ziel"]
        self.assertGreaterEqual(e["lagerumschlag_je_marktjahr"], unten - 1.0)
        self.assertLessEqual(e["lagerumschlag_je_marktjahr"], oben + 1.0)
        self.assertLessEqual(e["anteil_ueber_90_markttage"],
                             kz["anteil_ueber_90_markttage_ziel_max"])
        self.assertGreater(e["umsatzrendite"], 0.0)
        self.assertLess(e["umsatzrendite"], kz["umsatzrendite_betrieb_fehler_ab"])

    def test_serviceanteil_liegt_im_belegten_korridor(self):
        """R1 Q42: das Servicegeschaeft traegt ueber 60 Prozent des Deckungsbeitrags III."""
        unten, oben = MODELL["servicegeschaeft"]["anteil_am_gesamtdeckungsbeitrag_grenze"]
        e = P.simuliere_strategie("lehrbuch", ["saat-1", "saat-2"], 2, "fachhaendler",
                                  MODELL, KANON)
        self.assertGreaterEqual(e["serviceanteil_am_db"], unten)
        self.assertLessEqual(e["serviceanteil_am_db"], oben)

    def test_jede_fortschrittsstufe_ist_tragfaehig(self):
        """Keine Stufe darf eine Falle sein: Personal und Plaetze muessen zum Durchsatz passen."""
        for stufe in MODELL["fortschritt_referenz"]["stufen"]:
            e = P.simuliere_strategie("lehrbuch", ["saat-1"], 1, stufe["id"], MODELL, KANON)
            self.assertEqual(e["pleiten"], 0, f"{stufe['id']} geht insolvent")
            self.assertGreater(e["geschaefte"], 20, f"{stufe['id']} handelt fast nicht")
            self.assertLess(e["umsatzrendite"], MODELL["kennzahlen"]
                            ["umsatzrendite_betrieb_fehler_ab"], stufe["id"])

    def test_fortschritt_referenz_ist_gefuellt_und_waechst(self):
        stufen = MODELL["fortschritt_referenz"]["stufen"]
        self.assertEqual(len(stufen), len(KANON["haendlerraenge"]))
        for stufe in stufen:
            self.assertIn(stufe["id"], KANON["haendlerraenge"])
            self.assertGreater(stufe["wochengewinn_eur"], 0,
                               f"{stufe['id']}: kein Wochengewinn eingetragen")
            self.assertGreater(stufe["stellplaetze"], 0)
        plaetze = [s["stellplaetze"] for s in stufen]
        self.assertEqual(plaetze, sorted(plaetze), "Stellplaetze wachsen nicht mit der Stufe")
        kapital = [s["eigenkapital_start_eur"] for s in stufen]
        self.assertEqual(kapital, sorted(kapital), "Eigenkapital waechst nicht mit der Stufe")


# --------------------------------------------------------------------------- 5. Exploitschutz

class Exploitschutz(unittest.TestCase):

    def test_erfolge_geben_niemals_geld(self):
        """Kanon-Leitplanke: Erfolge veraendern nie Geld, Preise oder Marktwerte."""
        self.assertEqual(MODELL["belohnungsdeckel"]["erfolge_geldbelohnung_eur"], 0)

    def test_belohnungsdeckel_bleibt_unter_dem_wochengewinn(self):
        deckel = MODELL["belohnungsdeckel"]["quest_harte_obergrenze_eur_je_stufe"]
        anteil = MODELL["belohnungsdeckel"]["quest_anteil_am_wochengewinn"]
        self.assertLessEqual(max(v for k, v in anteil.items() if not k.startswith("_")), 1.0)
        for stufe in MODELL["fortschritt_referenz"]["stufen"]:
            grenze = deckel[stufe["id"]]
            self.assertGreater(grenze, 0, f"{stufe['id']}: kein Deckel eingetragen")
            self.assertLessEqual(grenze, stufe["wochengewinn_eur"],
                                 f"{stufe['id']}: Belohnung uebersteigt den Wochengewinn")

    def test_marktsaettigung_senkt_die_nachfrage_und_hat_eine_untergrenze(self):
        m = P.Markt("saat-s", MODELL, KANON, 2352)
        vorher = P.nachfrage_index("kompaktklasse", "walbek", TAG, m, "saat-s", MODELL,
                                   KANON)["wert"]
        for _ in range(80):
            m.melde_verkauf("kompaktklasse", "walbek", TAG.markttag)
        nachher = P.nachfrage_index("kompaktklasse", "walbek", TAG, m, "saat-s", MODELL, KANON)
        self.assertLess(nachher["wert"], vorher, "Leerverkaufen senkt die Nachfrage nicht")
        self.assertGreaterEqual(nachher["saettigung"],
                                MODELL["exploitschutz"]["marktsaettigung_untergrenze"] - 1e-9)

    def test_einkaufsaufschlag_bei_eigener_nachfrage_ist_gedeckelt(self):
        m = P.Markt("saat-e", MODELL, KANON, 2352)
        for _ in range(500):
            m.melde_kauf("kompaktklasse", 10)
        deckel = MODELL["einkauf"]["einkaufsaufschlag_bei_eigener_nachfrage"]["deckel"]
        self.assertAlmostEqual(m.einkaufsaufschlag("kompaktklasse", 10), deckel, places=9)

    def test_ueberteuertes_inserat_faellt_auf_die_untergrenze(self):
        cfg = MODELL["verkaufswahrscheinlichkeit"]
        f = fahrzeug()
        niveau = P.marktwert(f, TAG, None, "test", MODELL, KANON)["inseratsniveau_eur"]
        deckel = MODELL["exploitschutz"]["inseratspreis_deckel_faktor"]
        p = P.verkaufswahrscheinlichkeit(f, niveau * (deckel + 0.2), TAG, None, "test",
                                         MODELL, KANON)["p"]
        self.assertAlmostEqual(p, cfg["p0"] * cfg["p_untergrenze_anteil_von_p0"], places=9)

    def test_verkaufswahrscheinlichkeit_bleibt_zwischen_untergrenze_und_deckel(self):
        cfg = MODELL["verkaufswahrscheinlichkeit"]
        f = fahrzeug(fotos=20, kanaele=list(MODELL["verkaufswahrscheinlichkeit"]
                                            ["sichtbarkeit"]["kanal"]),
                     historie_offengelegt=True, beschreibung_vollstaendig=True)
        niveau = P.marktwert(f, TAG, None, "test", MODELL, KANON)["inseratsniveau_eur"]
        for faktor in (0.1, 0.5, 0.9, 1.0, 1.5, 3.0):
            p = P.verkaufswahrscheinlichkeit(f, niveau * faktor, TAG, None, "test",
                                             MODELL, KANON)["p"]
            self.assertGreaterEqual(p, cfg["p0"] * cfg["p_untergrenze_anteil_von_p0"] - 1e-12)
            self.assertLessEqual(p, cfg["p_deckel"] + 1e-12)

    def test_inseratsspam_bringt_hoechstens_den_sichtbarkeitsdeckel(self):
        cfg = MODELL["verkaufswahrscheinlichkeit"]["sichtbarkeit"]
        alle = sum(v for k, v in cfg["kanal"].items() if not k.startswith("_"))
        self.assertGreater(alle, cfg["summe_deckel"],
                           "Der Deckel muss unter der Summe aller Kanaele liegen")
        f_eins = fahrzeug(fotos=12, kanaele=["hof", "onlineboerse"], historie_offengelegt=True,
                          beschreibung_vollstaendig=True)
        f_alle = copy.deepcopy(f_eins)
        f_alle.kanaele = [k for k in cfg["kanal"] if not k.startswith("_")]
        niveau = P.marktwert(f_eins, TAG, None, "test", MODELL, KANON)["inseratsniveau_eur"]
        p1 = P.verkaufswahrscheinlichkeit(f_eins, niveau, TAG, None, "test", MODELL, KANON)["p"]
        p2 = P.verkaufswahrscheinlichkeit(f_alle, niveau, TAG, None, "test", MODELL, KANON)["p"]
        self.assertLessEqual(p2 / p1, cfg["summe_deckel"] + 1e-9)

    def test_keine_offline_einnahmen_und_keine_geldquelle_ohne_senke(self):
        self.assertTrue(MODELL["exploitschutz"]["keine_offline_einnahmen"])
        self.assertTrue(MODELL["finanzierung"]["provision_nur_einmalig"])
        for senke in ("standkosten", "fixkosten", "umsatzsteuer_auf_marge", "ertragsteuer",
                      "kreditzinsen", "inseratsgebuehren"):
            self.assertIn(senke, MODELL["exploitschutz"]["senken"])

    def test_zinssatz_und_auslastung_sind_gedeckelt(self):
        """Ohne Deckel wuchsen die Zinsen auf 98 Mio. EUR, sobald die Kreditlinie schrumpfte."""
        self.assertLessEqual(MODELL["finanzierung"]["zinssatz_deckel_jahr"], 0.3)
        self.assertLessEqual(MODELL["finanzierung"]["auslastung_deckel"], 3.0)

    def test_grosshandel_ist_immer_ein_verlustausgang(self):
        """Der Grosshandel darf den Fehlkauf retten, aber nie der beste Weg sein."""
        cfg = MODELL["grosshandel"]
        self.assertLess(cfg["gebot_anteil_am_marktwert"], 1.0)
        self.assertGreater(cfg["abzug_fix_eur"], 0)
        self.assertTrue(cfg["jederzeit_verfuegbar"])

    def test_keine_strategie_waechst_unbegrenzt(self):
        befund = P.pruefe_alles(["saat-1", "saat-2"], 2, "fachhaendler", MODELL, KANON,
                                mindest_geschaefte=0)
        self.assertEqual(befund["fehler"], [], f"Fehler in der Pruefung: {befund['fehler']}")

    def test_pruefung_erkennt_eine_zu_grosszuegige_wirtschaft(self):
        """Gegenprobe: mit halbierten Standkosten muss die Pruefung anschlagen."""
        kaputt = copy.deepcopy(MODELL)
        kaputt["standkosten"]["pflege_und_standschaeden_eur_je_markttag"] = 0.0
        kaputt["standkosten"]["finanzierungszins_jahr"] = 0.0
        kaputt["standkosten"]["satz_grenzen_eur"] = [0.0, 120.0]
        for region in kaputt["region"]["stellplatzkosten_eur_je_markttag"]:
            if not region.startswith("_"):
                kaputt["region"]["stellplatzkosten_eur_je_markttag"][region] = 0.0
        befund = P.pruefe_alles(["saat-1"], 1, "fachhaendler", kaputt, KANON,
                                mindest_geschaefte=0)
        self.assertTrue(befund["fehler"] or befund["warnungen"],
                        "Eine Wirtschaft ohne Standkosten muss auffallen")

    def test_winterlager_laeuft_in_spielzeit_mit_mindestdauer_und_knappen_plaetzen(self):
        """Das Lager ist kein Versteck vor den Standkosten: Mindestdauer, wenige Plaetze,
        kein Verkauf aus dem Lager, Kosten wachsen mit jedem Spieltag."""
        cfg = MODELL["winterlager"]
        self.assertEqual(cfg["laeuft_in"], "spielzeit")
        self.assertFalse(cfg["verkauf_aus_dem_lager"])
        self.assertLessEqual(max(cfg["plaetze_je_rang"].values()), 12)
        f = fahrzeug()
        kurz = P.winterlager(f, 9000, 1, modell=MODELL)
        self.assertEqual(kurz["spieltage"], cfg["mindestdauer_spieltage"])
        a = P.winterlager(f, 9000, 60, modell=MODELL)["kosten_eur"]
        b = P.winterlager(f, 9000, 120, modell=MODELL)["kosten_eur"]
        self.assertGreater(b, a)
        self.assertGreater(P.winterlager(f, 18000, 60, modell=MODELL)["kosten_eur"], a)

    def test_cabrio_im_winter_lagern_ist_lernbar_aber_nicht_dominant(self):
        """Kanon-Hinweis saisonfaktor: 'Cabrio im Winter kaufen und im Mai verkaufen muss eine
        lernbare Strategie sein'. Lohnend fuer das Cabrio, aber weniger als ein einziger
        normaler Verkauf - und fuer einen Kompaktwagen ein Verlust."""
        beispiele = P.beispiel_fahrzeuge(KANON)
        cabrio, november, mai = beispiele[3][1], beispiele[3][2], beispiele[4][2]
        markt = P._markt("beispiel", MODELL, KANON)
        r = P.saisonlager_rechnung(cabrio, 9990, november, mai, "standard", markt, "beispiel",
                                   MODELL, KANON)
        self.assertGreater(r["vorteil_lager_eur"], 0)
        self.assertLess(r["vorteil_lager_eur"], r["sofort"]["deckungsbeitrag_eur"])
        kompakt = beispiele[0][1]
        april = P.tag_aus_spieltag(1 + 6 * 28)
        r2 = P.saisonlager_rechnung(kompakt, 9078, november, april, "standard", markt,
                                    "beispiel", MODELL, KANON)
        self.assertLess(r2["vorteil_lager_eur"], 0)

    def test_unterbieten_ist_nicht_geschenkt_und_ueberbieten_tut_weh(self):
        """Kalibrierprobe fuer k: flaches Optimum nahe dem Inseratsniveau."""
        reihen = P.preisfenster((-0.12, 0.0, 0.08), ["saat-1"], 1, "fachhaendler", MODELL, KANON)
        tief, mitte, hoch = reihen
        self.assertLess(tief["standtage"], mitte["standtage"])
        self.assertLess(mitte["standtage"], hoch["standtage"])
        self.assertLess(tief["rohertrag_je_fahrzeug_eur"], mitte["rohertrag_je_fahrzeug_eur"])
        self.assertLess(hoch["umsatzrendite"], mitte["umsatzrendite"])
        self.assertLess(tief["umsatzrendite"], mitte["umsatzrendite"] + 0.02)

    def test_jeder_parameter_nennt_seine_herkunft(self):
        """Arbeitsregel: zu jedem Parameter gehoert Quelle oder Schaetzung.

        Die Herkunft darf an der Gruppe selbst oder an einer darueberliegenden Gruppe stehen -
        'ausstattung._quelle' deckt also 'ausstattung.zuschlag' mit ab. Geprueft wird nur,
        dass ueber jeder Zahl irgendwo eine Herkunftsangabe steht.
        """
        ohne = []

        def dokumentiert(knoten: dict) -> bool:
            return any(k.startswith("_") and isinstance(v, (str, dict))
                       for k, v in knoten.items())

        def pruefe(knoten, pfad: str, geerbt: bool, tiefe: int = 0) -> None:
            if not isinstance(knoten, dict) or tiefe > 4:
                return
            hier = geerbt or dokumentiert(knoten)
            if any(isinstance(v, (int, float)) for v in knoten.values()) and not hier:
                ohne.append(pfad)
            for schluessel, v in knoten.items():
                if not schluessel.startswith("_"):
                    pruefe(v, f"{pfad}.{schluessel}", hier, tiefe + 1)

        for schluessel, v in MODELL.items():
            if schluessel.startswith("_") or not isinstance(v, dict):
                continue
            pruefe(v, schluessel, False)
        self.assertEqual(ohne, [], f"Parametergruppen ohne Herkunftsangabe: {ohne}")

    def test_jede_oberste_parametergruppe_hat_eine_quelle(self):
        """Auf der obersten Ebene ist die Herkunftsangabe Pflicht, nicht nur erbbar."""
        ohne = [k for k, v in MODELL.items()
                if isinstance(v, dict) and not k.startswith("_") and "_quelle" not in v]
        self.assertEqual(ohne, [], f"Gruppen ohne eigenes Feld '_quelle': {ohne}")



# --------------------------------------------------------------------------- 6. Stufen-Neuauslegung

class StufenNeuauslegung(unittest.TestCase):
    """Mechanismen der Stufen-Neuauslegung vom 2026-11-28 (K1 Abschnitt 23)."""

    def test_gutachten_hebt_die_verkaufswahrscheinlichkeit(self):
        preis = 0.97 * wert(fahrzeug())
        ohne = P.verkaufswahrscheinlichkeit(fahrzeug(), preis, TAG, None, "test", MODELL, KANON)["p"]
        mit = P.verkaufswahrscheinlichkeit(fahrzeug(gutachten_vorhanden=True), preis, TAG, None, "test",
                                           MODELL, KANON)["p"]
        self.assertGreater(mit, ohne, "Ein gepruefter Wagen muss sich zum selben Preis schneller verkaufen.")

    def test_offenlegung_verkauft_schneller_als_der_marktdurchschnitt(self):
        f = fahrzeug(fotos=12, kanaele=["hof", "onlineboerse"], historie_offengelegt=True,
                     beschreibung_vollstaendig=True)
        niveau = P.marktwert(f, TAG, None, "test", MODELL, KANON)["inseratsniveau_eur"]
        mit = P.verkaufswahrscheinlichkeit(f, niveau, TAG, None, "test", MODELL, KANON)["p"]
        ohne = P.verkaufswahrscheinlichkeit(f, niveau, TAG, None, "test", MARKT_OHNE_VERTRAUEN, KANON)["p"]
        self.assertGreater(mit, ohne)

    def test_vertrauensbonus_ist_gedeckelt(self):
        alles = fahrzeug(gutachten_vorhanden=True, garantie_enthalten=True, historie_offengelegt=True,
                         hu_gueltig=True, hu_markttage_seit=0)
        deckel = MODELL["zahlungsbereitschaft"]["vertrauensbonus"]["deckel"]
        self.assertLessEqual(P.vertrauensbonus(alles, MODELL), deckel)
        self.assertGreater(P.vertrauensbonus(alles, MODELL), 0.0)

    def test_verkaeufer_wirkt_und_kostet(self):
        m = copy.deepcopy(MODELL)
        stufe = next(s for s in m["fortschritt_referenz"]["stufen"] if s["id"] == "fachhaendler")
        ohne = P.Betrieb("t", "lehrbuch", "fachhaendler", 1, "walbek", m, KANON)
        self.assertEqual(ohne._verkaeuferfaktor(), 1.0)
        self.assertEqual(ohne._provision(3000.0, 400.0), 0.0)
        stufe["mitarbeiter"] = list(stufe["mitarbeiter"]) + ["verkaeufer"]
        mit = P.Betrieb("t", "lehrbuch", "fachhaendler", 1, "walbek", m, KANON)
        self.assertGreater(mit._verkaeuferfaktor(), 1.0, "Ein Verkaeufer darf nicht reine Kosten sein.")
        self.assertGreater(mit._provision(3000.0, 400.0), 0.0, "Die Provision muss gebucht werden.")

    def test_zweigbetrieb_in_kleiner_region_hat_kleinere_betriebskosten(self):
        gross = P.Betrieb("t", "lehrbuch", "haus_mit_namen", 1, "walbek", MODELL, KANON, standorte=3)
        klein = P.Betrieb("t", "lehrbuch", "haus_mit_namen", 1, "oberdorne", MODELL, KANON, standorte=3)
        self.assertLess(klein.fixkosten_je_markttag(), gross.fixkosten_je_markttag())

    def test_jede_hebebuehne_ist_besetzt(self):
        for s in MODELL["fortschritt_referenz"]["stufen"]:
            mech = sum(1 for r in s["mitarbeiter"] if r in ("mechaniker", "werkstattmeister"))
            if mech:
                self.assertEqual(mech, s["hebebuehnen"], f"{s['id']}: leere Hebebuehne in der Referenz")

    def test_jede_stufe_verdient_mehr_als_die_davor(self):
        gewinne = [s["tagesgewinn_eur"] for s in MODELL["fortschritt_referenz"]["stufen"]]
        for a, b in zip(gewinne, gewinne[1:]):
            self.assertGreater(b, a, f"Aufstieg lohnt sich nicht: {gewinne}")

if __name__ == "__main__":
    unittest.main(verbosity=2)
