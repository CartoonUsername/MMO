#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Tests fuer auswertung.py mit erfundenen Beispieldaten.

Aufruf (aus diesem Ordner):
    python3 -m unittest -v test_auswertung.py

Die Beispieldaten hier sind **erfunden** und haben nichts mit den echten
Steam-Zahlen zu tun. Sie pruefen nur, dass gerechnet wird, was behauptet wird.
"""

import json
import os
import shutil
import tempfile
import unittest

import auswertung as a


def roh(appid, name, erfolge, gesamt=None, abrufdatum="2026-11-27"):
    """Baut einen Rohdatensatz im Format der Dateien unter rohdaten/."""
    return {
        "appid": appid,
        "anzeigename": name,
        "abrufdatum": abrufdatum,
        "fehler": {"quoten": None, "store": None},
        "rohdaten_quoten": {
            "achievementpercentages": {
                "achievements": [
                    {"name": n, "percent": str(p)} for n, p in erfolge
                ]
            }
        },
        "rohdaten_store_auszug": {
            "name": name,
            "achievements": (
                {"total": gesamt if gesamt is not None else len(erfolge)}
                if erfolge or gesamt
                else None
            ),
            "release_date": {"date": "1. Jan. 2025"},
            "developers": ["Beispiel GmbH"],
            "genres": [{"description": "Simulationen"}],
            "dlc_anzahl": 0,
        },
    }


def roh_ohne_erfolge(appid, name):
    """Spiel ohne Erfolge: Quoten-Endpunkt antwortet mit 403."""
    d = roh(appid, name, [])
    d["rohdaten_quoten"] = None
    d["fehler"] = {"quoten": "HTTPError: HTTP Error 403: Forbidden", "store": None}
    d["rohdaten_store_auszug"]["achievements"] = None
    return d


# --------------------------------------------------------------------------
class TestNamenserkennung(unittest.TestCase):
    def test_nichtssagende_namen(self):
        for name in [
            "Ach_29", "TROPHY_32", "achievement55", "NEW_ACHIEVEMENT_1_12",
            "CSD3_ACHIEVE_40", "Achievement_14130004", "DLC5_ACHIEVEMENT_4",
            "VSV_ACHIEVEMENT_17", "A_1", "erfolg_7", "12345",
        ]:
            with self.subTest(name=name):
                self.assertTrue(a.ist_nichtssagend(name), name)

    def test_sprechende_namen(self):
        for name in [
            "washcar_100", "buycar_1", "50_CHECKOUTS", "officeUG_2",
            "ACH_TOKEN_OBRISTAN", "fraud", "PlayerDeadCnt_0", "KillFishes_GTID_2",
        ]:
            with self.subTest(name=name):
                self.assertFalse(a.ist_nichtssagend(name), name)

    def test_zahlen_ohne_jahreszahlen(self):
        self.assertEqual(a.zahlen_im_namen("washcar_100"), [100])
        self.assertEqual(a.zahlen_im_namen("sellcar_1"), [1])
        # Jahreszahlen sind kein Serienhinweis
        self.assertEqual(a.zahlen_im_namen("win_2024_cup"), [])
        self.assertEqual(a.zahlen_im_namen("cms_2018_start"), [])
        self.assertEqual(a.zahlen_im_namen("ohne"), [])


class TestTypHeuristik(unittest.TestCase):
    def test_grosse_serie(self):
        for name in ["washcar_100", "bargain_50", "buycar_10", "sellmetal_100"]:
            typ, sicherheit, _ = a.bestimme_typ(name)
            self.assertEqual(typ, a.TYP_SERIE_GROSS, name)
            self.assertEqual(sicherheit, "hoch", name)

    def test_erstmal_aktion(self):
        for name in ["buycar_1", "sellcar_1", "repaircar_1"]:
            typ, sicherheit, _ = a.bestimme_typ(name)
            self.assertEqual(typ, a.TYP_ERSTMAL, name)
            self.assertEqual(sicherheit, "hoch", name)
        # auch ueber Schluesselwoerter, dann mit geringerer Sicherheit
        typ, sicherheit, _ = a.bestimme_typ("first_blood")
        self.assertEqual(typ, a.TYP_ERSTMAL)
        self.assertEqual(sicherheit, "mittel")

    def test_kleine_serie(self):
        typ, sicherheit, _ = a.bestimme_typ("officeUG_3")
        self.assertEqual(typ, a.TYP_SERIE_KLEIN)
        self.assertEqual(sicherheit, "mittel")

    def test_weitere_typen(self):
        faelle = {
            "collect_all_cars": a.TYP_SAMMLUNG,
            "perfect_run": a.TYP_HERAUSFORDERUNG,
            "secret_room": a.TYP_ENTDECKUNG,
            "chapter_end": a.TYP_STORY,
        }
        for name, erwartet in faelle.items():
            typ, sicherheit, _ = a.bestimme_typ(name)
            self.assertEqual(typ, erwartet, name)
            self.assertEqual(sicherheit, "mittel", name)

    def test_unklar_ohne_muster(self):
        typ, sicherheit, _ = a.bestimme_typ("hireEmployee")
        self.assertEqual(typ, a.TYP_UNKLAR)
        self.assertEqual(sicherheit, "keine")

    def test_zahl_schlaegt_schluesselwort(self):
        # "first" im Namen, aber die 100 ist das staerkere Signal
        typ, _, _ = a.bestimme_typ("first_100_sales")
        self.assertEqual(typ, a.TYP_SERIE_GROSS)


class TestKennzahlen(unittest.TestCase):
    def test_anteil_unter(self):
        q = [90.0, 40.0, 10.0, 4.0, 0.5]
        self.assertEqual(a.anteil_unter(q, 50), 80.0)
        self.assertEqual(a.anteil_unter(q, 20), 60.0)
        self.assertEqual(a.anteil_unter(q, 5), 40.0)
        self.assertEqual(a.anteil_unter(q, 1), 20.0)
        self.assertEqual(a.anteil_unter([], 50), 0.0)

    def test_anteil_unter_ist_strikt(self):
        # genau auf der Grenze zaehlt NICHT als darunter
        self.assertEqual(a.anteil_unter([50.0], 50), 0.0)

    def test_stufen_anteile_summieren_auf_100(self):
        q = [80.0, 60.0, 49.9, 20.0, 19.9, 5.0, 4.9, 0.0]
        s = a.stufen_anteile(q)
        self.assertAlmostEqual(sum(s.values()), 100.0, places=1)
        self.assertEqual(s["haeufig_ueber_50"], 25.0)      # 80, 60
        self.assertEqual(s["mittel_20_bis_50"], 25.0)      # 49.9, 20
        self.assertEqual(s["selten_5_bis_20"], 25.0)       # 19.9, 5
        self.assertEqual(s["sehr_selten_unter_5"], 25.0)   # 4.9, 0

    def test_stufen_anteile_100_prozent_wird_erfasst(self):
        s = a.stufen_anteile([100.0])
        self.assertEqual(s["haeufig_ueber_50"], 100.0)

    def test_schiefe(self):
        self.assertEqual(a.schiefe([1.0, 2.0, 3.0]), 0.0)   # symmetrisch
        self.assertIsNone(a.schiefe([1.0, 2.0]))            # zu wenige Werte
        self.assertIsNone(a.schiefe([5.0, 5.0, 5.0]))       # keine Streuung
        self.assertGreater(a.schiefe([1.0, 1.0, 1.0, 10.0]), 0)  # rechtsschief

    def test_pearson(self):
        self.assertEqual(a.pearson([1.0, 2.0, 3.0], [2.0, 4.0, 6.0]), 1.0)
        self.assertEqual(a.pearson([1.0, 2.0, 3.0], [6.0, 4.0, 2.0]), -1.0)
        self.assertIsNone(a.pearson([1.0, 2.0], [1.0, 2.0]))
        self.assertIsNone(a.pearson([1.0, 1.0, 1.0], [1.0, 2.0, 3.0]))

    def test_raenge_mit_bindungen(self):
        self.assertEqual(a.raenge([10.0, 20.0, 30.0]), [1.0, 2.0, 3.0])
        self.assertEqual(a.raenge([10.0, 10.0, 30.0]), [1.5, 1.5, 3.0])

    def test_spearman_erkennt_monotonie(self):
        # nicht linear, aber streng monoton -> Spearman 1.0
        self.assertEqual(a.spearman([1.0, 2.0, 3.0, 4.0], [1.0, 4.0, 9.0, 16.0]), 1.0)

    def test_histogramm(self):
        h = a.histogramm([0.5, 1.5, 100.0], [0, 1, 2, 100])
        self.assertEqual([k["anzahl"] for k in h], [1, 1, 1])
        self.assertEqual(sum(k["anzahl"] for k in h), 3)

    def test_histogramm_schliesst_obergrenze_ein(self):
        # die letzte Klasse ist beidseitig geschlossen, 100 darf nicht verloren gehen
        h = a.histogramm([100.0], a.KANTEN)
        self.assertEqual(sum(k["anzahl"] for k in h), 1)


class TestRohdatenLesen(unittest.TestCase):
    def test_erfolge_aus_roh(self):
        d = roh(1, "Beispiel", [("x_1", 50.0), ("x_10", 5.0)])
        e = a.erfolge_aus_roh(d)
        self.assertEqual(e, [{"name": "x_1", "quote": 50.0},
                             {"name": "x_10", "quote": 5.0}])

    def test_fehlerhafte_eintraege_werden_uebersprungen(self):
        d = roh(1, "Beispiel", [("gut", 10.0)])
        d["rohdaten_quoten"]["achievementpercentages"]["achievements"].extend(
            [{"name": "ohne_quote"}, {"percent": "5.0"}, {"name": "x", "percent": "abc"}]
        )
        self.assertEqual(len(a.erfolge_aus_roh(d)), 1)

    def test_ohne_erfolge(self):
        self.assertEqual(a.erfolge_aus_roh(roh_ohne_erfolge(1, "Leer")), [])


class TestWerteSpiel(unittest.TestCase):
    def test_kennzahlen_eines_spiels(self):
        s = a.werte_spiel(roh(1, "Beispiel", [
            ("buycar_1", 80.0), ("buycar_10", 40.0),
            ("buycar_50", 20.0), ("buycar_100", 4.0),
        ]))
        self.assertTrue(s["hat_erfolge"])
        self.assertEqual(s["anzahl_erfolge_api"], 4)
        self.assertEqual(s["mittelwert"], 36.0)
        self.assertEqual(s["median"], 30.0)
        self.assertEqual(s["minimum"], 4.0)
        self.assertEqual(s["maximum"], 80.0)
        self.assertEqual(s["spanne"], 76.0)
        self.assertEqual(s["seltenster"]["name"], "buycar_100")
        self.assertEqual(s["haeufigster"]["name"], "buycar_1")
        self.assertEqual(s["anteil_unter_50"], 75.0)
        self.assertEqual(s["anteil_unter_5"], 25.0)
        self.assertEqual(s["anteil_ueber_50"], 25.0)
        self.assertTrue(s["anzahl_stimmt_ueberein"])

    def test_abweichende_gesamtzahl_wird_gemeldet(self):
        s = a.werte_spiel(roh(1, "Beispiel", [("x_1", 10.0)], gesamt=5))
        self.assertFalse(s["anzahl_stimmt_ueberein"])

    def test_spiel_ohne_erfolge(self):
        s = a.werte_spiel(roh_ohne_erfolge(1, "Leer"))
        self.assertFalse(s["hat_erfolge"])
        self.assertIn("403", s["hinweis"])
        self.assertNotIn("mittelwert", s)

    def test_typen_je_spiel(self):
        s = a.werte_spiel(roh(1, "Beispiel", [
            ("buycar_1", 80.0), ("buycar_100", 4.0), ("Ach_7", 50.0),
        ]))
        self.assertEqual(s["typen"][a.TYP_ERSTMAL]["anzahl"], 1)
        self.assertEqual(s["typen"][a.TYP_SERIE_GROSS]["anzahl"], 1)
        self.assertEqual(s["typen"][a.TYP_UNKLAR]["anzahl"], 1)


class TestSerien(unittest.TestCase):
    def test_serie_wird_erkannt(self):
        e = [
            {"name": "washcar_1", "quote": 50.0},
            {"name": "washcar_10", "quote": 15.0},
            {"name": "washcar_100", "quote": 1.0},
        ]
        s = a.finde_serien(e)
        self.assertEqual(len(s), 1)
        self.assertEqual(s[0]["stamm"], "washcar")
        self.assertEqual(s[0]["stufen"], 3)
        self.assertEqual(s[0]["quote_hoechste_stufe"], 50.0)
        self.assertEqual(s[0]["quote_niedrigste_stufe"], 1.0)
        self.assertEqual(s[0]["abfall_prozentpunkte"], 49.0)
        self.assertEqual(s[0]["verbleib_prozent"], 2.0)  # 1.0 / 50.0

    def test_einzelstufe_ist_keine_serie(self):
        self.assertEqual(a.finde_serien([{"name": "washcar_1", "quote": 50.0}]), [])

    def test_durchnummerierte_namen_sind_keine_serie(self):
        # Das ist der wichtigste Fall: Ach_1..Ach_50 ist eine Liste, keine Serie.
        e = [{"name": f"Ach_{i}", "quote": float(i)} for i in range(1, 11)]
        self.assertEqual(a.finde_serien(e), [])

    def test_namen_ohne_zahl_sind_keine_serie(self):
        e = [{"name": "fraud", "quote": 88.0}, {"name": "busted", "quote": 10.0}]
        self.assertEqual(a.finde_serien(e), [])

    def test_verbleib_bei_quote_null(self):
        e = [{"name": "x_1", "quote": 0.0}, {"name": "x_10", "quote": 0.0}]
        self.assertIsNone(a.finde_serien(e)[0]["verbleib_prozent"])


class TestAbbruchstellen(unittest.TestCase):
    def test_grosser_sprung_wird_gefunden(self):
        e = [
            {"name": "a", "quote": 80.0},
            {"name": "b", "quote": 78.0},   # kleiner Sprung, faellt raus
            {"name": "c", "quote": 20.0},   # grosser Sprung
        ]
        s = a.abbruchstellen(e, mindest_sprung=5.0)
        self.assertEqual(len(s), 1)
        self.assertEqual(s[0]["von_erfolg"], "b")
        self.assertEqual(s[0]["nach_erfolg"], "c")
        self.assertEqual(s[0]["sprung_prozentpunkte"], 58.0)

    def test_gleichmaessige_verteilung_ohne_abbruch(self):
        e = [{"name": str(i), "quote": float(100 - i)} for i in range(20)]
        self.assertEqual(a.abbruchstellen(e, mindest_sprung=5.0), [])


class TestGanzeAuswertung(unittest.TestCase):
    """End-to-End: Rohdateien schreiben, auswerten, Ergebnis pruefen."""

    def setUp(self):
        self.ordner = tempfile.mkdtemp(prefix="benchmark-test-")
        self.datensaetze = [
            roh(2248760, "Car For Sale Simulator", [
                ("buycar_1", 88.0), ("buycar_10", 60.0), ("buycar_100", 30.0),
                ("washcar_1", 56.0), ("washcar_100", 1.0), ("fraud", 88.4),
            ]),
            roh(2670630, "Supermarket Simulator", [
                ("50_CHECKOUTS", 91.0), ("100_CHECKOUTS", 87.0), ("Ach_3", 10.0),
            ]),
            roh_ohne_erfolge(70400, "Spiel ohne Erfolge"),
        ]
        for d in self.datensaetze:
            with open(
                os.path.join(self.ordner, f"{d['appid']}.json"), "w", encoding="utf-8"
            ) as f:
                json.dump(d, f, ensure_ascii=False)
        # Datei mit Unterstrich wird absichtlich ignoriert
        with open(os.path.join(self.ordner, "_notiz.json"), "w", encoding="utf-8") as f:
            json.dump({"appid": 0}, f)

    def tearDown(self):
        shutil.rmtree(self.ordner, ignore_errors=True)

    def test_auswerten(self):
        e = a.auswerten(self.ordner)
        u = e["uebergreifend"]
        self.assertEqual(u["spiele_gesamt"], 3)
        self.assertEqual(u["spiele_mit_erfolgen"], 2)
        self.assertEqual(u["erfolge_gesamt"], 9)
        self.assertEqual(len(u["spiele_ohne_erfolge"]), 1)
        self.assertEqual(u["spiele_ohne_erfolge"][0]["appid"], 70400)
        self.assertEqual(e["meta"]["abrufdaten"], ["2026-11-27"])
        self.assertIn("einschraenkungen", e["meta"])

    def test_dateien_mit_unterstrich_werden_ignoriert(self):
        self.assertEqual(len(a.lade_rohdaten(self.ordner)), 3)

    def test_cfss_detail(self):
        e = a.auswerten(self.ordner)
        c = e["car_for_sale_simulator"]
        self.assertEqual(c["appid"], 2248760)
        self.assertEqual(c["anzahl"], 6)
        # absteigend nach Quote sortiert
        quoten = [x["quote"] for x in c["erfolge"]]
        self.assertEqual(quoten, sorted(quoten, reverse=True))
        # washcar verliert fast alle Spieler
        washcar = next(s for s in c["serien"] if s["stamm"] == "washcar")
        self.assertAlmostEqual(washcar["verbleib_prozent"], 1.8, places=1)

    def test_vergleichsgruppen(self):
        e = a.auswerten(self.ordner)
        g = e["vergleichsgruppen"]
        self.assertIn("handel_laden", g)
        self.assertEqual(g["handel_laden"]["spiele_anzahl"], 2)
        self.assertIn("_hinweis", g)

    def test_serien_analyse(self):
        e = a.auswerten(self.ordner)
        s = e["serien_analyse"]
        # nur CFSS hat echte Serien (buycar, washcar); 50_CHECKOUTS/100_CHECKOUTS
        # haben ebenfalls einen gemeinsamen Stamm -> Supermarket zaehlt mit
        self.assertGreaterEqual(s["spiele_mit_serien"], 1)
        self.assertIn("verbleib_letzte_stufe_prozent", s)

    def test_kurzbericht_laeuft(self):
        text = a.kurzbericht(a.auswerten(self.ordner))
        self.assertIn("Car For Sale Simulator", text)

    def test_main_schreibt_datei(self):
        ziel = os.path.join(self.ordner, "ergebnisse-test.json")
        self.assertEqual(a.main(["--rohdaten", self.ordner, "--ausgabe", ziel]), 0)
        with open(ziel, encoding="utf-8") as f:
            self.assertEqual(json.load(f)["uebergreifend"]["spiele_gesamt"], 3)


class TestEchteRohdaten(unittest.TestCase):
    """Prueft die echten Rohdaten, wenn sie vorhanden sind."""

    def setUp(self):
        self.ordner = os.path.join(os.path.dirname(os.path.abspath(__file__)), "rohdaten")
        if not os.path.isdir(self.ordner) or not os.listdir(self.ordner):
            self.skipTest("keine Rohdaten vorhanden")

    def test_api_und_store_zahl_stimmen_ueberein(self):
        """Gegenprobe zweier unabhaengiger Steam-Endpunkte."""
        for r in a.lade_rohdaten(self.ordner):
            s = a.werte_spiel(r)
            if s.get("hat_erfolge") and s["anzahl_erfolge_store"] is not None:
                with self.subTest(spiel=s["name"]):
                    self.assertTrue(
                        s["anzahl_stimmt_ueberein"],
                        f"{s['name']}: API {s['anzahl_erfolge_api']} != "
                        f"Store {s['anzahl_erfolge_store']}",
                    )

    def test_quoten_im_gueltigen_bereich(self):
        for r in a.lade_rohdaten(self.ordner):
            for e in a.erfolge_aus_roh(r):
                with self.subTest(spiel=r["anzeigename"], erfolg=e["name"]):
                    self.assertGreaterEqual(e["quote"], 0.0)
                    self.assertLessEqual(e["quote"], 100.0)

    def test_car_for_sale_simulator_hat_57_erfolge(self):
        """Angabe des Inhabers: 57 Erfolge, mittlere Quote 38,5 Prozent."""
        roh_cfss = next(
            (r for r in a.lade_rohdaten(self.ordner) if r["appid"] == a.CFSS_APPID),
            None,
        )
        if roh_cfss is None:
            self.skipTest("Car For Sale Simulator nicht in den Rohdaten")
        s = a.werte_spiel(roh_cfss)
        self.assertEqual(s["anzahl_erfolge_api"], 57)
        self.assertAlmostEqual(s["mittelwert"], 38.5, places=1)


if __name__ == "__main__":
    unittest.main()
