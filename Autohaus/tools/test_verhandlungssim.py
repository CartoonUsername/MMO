# -*- coding: utf-8 -*-
"""Tests fuer Kapitel K2: daten/verhandlung.json und tools/verhandlungssim.py.

Aufruf (aus Autohaus/):
    python3 -m unittest tools/test_verhandlungssim.py -v
oder
    cd tools && python3 -m unittest test_verhandlungssim -v

Nur Standardbibliothek. Der teure Volllauf (1.000 Gespraeche, alle Vorgehensweisen) wird einmal je
Testklasse gerechnet und zwischengespeichert.
"""

from __future__ import annotations

import json
import os
import re
import sys
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)

import kanon_lib  # noqa: E402
import preissim  # noqa: E402
import verhandlungssim as vs  # noqa: E402

BASIS = os.path.dirname(HIER)
VD_PFAD = os.path.join(BASIS, "daten", "verhandlung.json")
VORSCHLAG_PFAD = os.path.join(BASIS, "daten", "kanon_vorschlaege", "k2_verhandlung_kunden.json")
ID_MUSTER = re.compile(r"^[a-z0-9_]+$")
BEKANNTE_BELEGE = {"ausstattungsvergleich", "bewertungsblatt", "gutachten", "historie", "hu_berichte",
                   "kalkulationsblatt", "lackmessung", "profilmessung", "scheckheft",
                   "standzeitnachweis", "werkstattrechnungen"}


def _lade(pfad):
    with open(pfad, "r", encoding="utf-8") as f:
        return json.load(f)


class TestDatei(unittest.TestCase):
    """Aufbau von daten/verhandlung.json gegen die Aufgabe und den Kanon."""

    @classmethod
    def setUpClass(cls):
        cls.vd = _lade(VD_PFAD)
        cls.kanon = kanon_lib.lade_kanon(BASIS)

    def test_utf8_und_lf(self):
        with open(VD_PFAD, "rb") as f:
            roh = f.read()
        roh.decode("utf-8")
        self.assertNotIn(b"\r\n", roh, "Zeilenende muss LF sein")

    def test_sechzehn_kanon_kundentypen(self):
        kanon_ids = [k["id"] for k in self.kanon["kundentypen"]]
        ids = [k["id"] for k in self.vd["kundentypen"]]
        self.assertEqual(len(ids), 16)
        self.assertEqual(sorted(ids), sorted(kanon_ids), "genau die 16 Kanon-IDs, keine eigenen")

    def test_kundentyp_pflichtfelder(self):
        pflicht = ["zahlungsbereitschaft_faktor_bereich", "geduld", "preissensibilitaet",
                   "erkennungsmerkmale", "bevorzugte_segmente", "einwaende", "ueberzeugt_durch",
                   "vertrieben_durch", "so_lernt_der_spieler_ihn"]
        katalog = {e["id"] for e in self.vd["einwaende"]}
        for k in self.vd["kundentypen"]:
            for p in pflicht:
                self.assertIn(p, k, f"{k['id']}: {p} fehlt")
            lo, hi = k["zahlungsbereitschaft_faktor_bereich"]
            self.assertLess(lo, hi, k["id"])
            self.assertTrue(0.5 <= lo and hi <= 1.3, f"{k['id']}: Faktorbereich unplausibel")
            self.assertGreaterEqual(len(k["einwaende"]), 3, k["id"])
            for e in k["einwaende"]:
                self.assertIn(e, katalog, f"{k['id']}: Einwand {e} nicht im Katalog")
        self.assertAlmostEqual(sum(k["anteil_am_kundenstrom"] for k in self.vd["kundentypen"]), 1.0,
                               places=6)

    def test_mindestens_zwanzig_einwaende_mit_zwei_guten_und_einer_schlechten_antwort(self):
        self.assertGreaterEqual(len(self.vd["einwaende"]), 20)
        for e in self.vd["einwaende"]:
            gut = [o for o in e["antwortoptionen"] if o["guete"].startswith("gut")]
            schlecht = [o for o in e["antwortoptionen"] if o["guete"] == "schlecht"]
            self.assertGreaterEqual(len(gut), 2, e["id"])
            self.assertGreaterEqual(len(schlecht), 1, e["id"])
            for feld in ("text_de", "text_en", "ausloeser", "herkunft"):
                self.assertTrue(e.get(feld), f"{e['id']}: {feld} fehlt")
            for o in e["antwortoptionen"]:
                self.assertTrue(o.get("begruendung"), f"{o['id']}: Begruendung fehlt")
                self.assertTrue(o.get("text_de") and o.get("text_en"), o["id"])
                self.assertIsInstance(o.get("wirkung"), dict, o["id"])
                beleg = o["wirkung"].get("braucht_beleg")
                if beleg:
                    self.assertIn(beleg, BEKANNTE_BELEGE, o["id"])

    def test_pflichteinwaende_aus_der_aufgabe(self):
        texte = " | ".join(e["text_de"].lower() for e in self.vd["einwaende"])
        for stichwort in ("zu teuer", "drueber schlafen", "weniger", "garantie", "kilometerstand"):
            self.assertIn(stichwort, texte, stichwort)

    def test_ids_ohne_umlaute_und_eindeutig(self):
        for liste in ("kundentypen", "einwaende", "zuschlaege_abzuege", "verhandlungszuege",
                      "anfragequellen", "zusatzgeschaefte", "reklamationsgruende", "nachweise"):
            ids = [x["id"] for x in self.vd[liste]]
            self.assertEqual(len(ids), len(set(ids)), f"doppelte ID in {liste}")
            for i in ids:
                self.assertRegex(i, ID_MUSTER, f"{liste}: {i}")
        opt = [o["id"] for e in self.vd["einwaende"] for o in e["antwortoptionen"]]
        self.assertEqual(len(opt), len(set(opt)), "doppelte Antwort-ID")

    def test_zuschlaege_haben_betrag_sichtbarkeit_herkunft(self):
        sicht = {"sichtbar", "erkennbar", "verborgen"}
        for z in self.vd["zuschlaege_abzuege"]:
            self.assertTrue("betrag_eur" in z or "prozent" in z, z["id"])
            self.assertIn(z["sichtbarkeit_vor_abschluss"], sicht, z["id"])
            self.assertTrue(z["herkunft"], z["id"])
        self.assertTrue(any(z["id"] == "serviceheft_lueckenlos" and z["betrag_eur"] == 600
                            for z in self.vd["zuschlaege_abzuege"]), "Beispiel aus der Aufgabe")

    def test_verhandlungszuege_beider_seiten(self):
        seiten = {z["seite"] for z in self.vd["verhandlungszuege"]}
        self.assertEqual(seiten, {"spieler", "kunde"})
        ids = {z["id"] for z in self.vd["verhandlungszuege"]}
        for pflicht in ("preis_halten_mit_begruendung", "zugabe_statt_rabatt", "finanzierung_anbieten",
                        "inzahlungnahme_bewerten", "zeitdruck_sachlich", "abschlussfrage_offen",
                        "gehen_lassen"):
            self.assertIn(pflicht, ids)
        for z in self.vd["verhandlungszuege"]:
            for feld in ("voraussetzung", "wirkung", "risiko"):
                self.assertTrue(z[feld], f"{z['id']}: {feld}")

    def test_anfragequellen_summe_hundert(self):
        self.assertEqual(sum(q["anteil_prozent"] for q in self.vd["anfragequellen"]), 100)
        ids = {q["id"] for q in self.vd["anfragequellen"]}
        for pflicht in ("laufkunde", "onlineboerse_anfrage", "empfehlung", "wiederkauf", "telefonanfrage"):
            self.assertIn(pflicht, ids)
        self.assertEqual(set(vs.KANAL_TYPEN), ids, "jeder Kanal braucht eine Typzuordnung")

    def test_zusatzgeschaefte_rechnen_sich_nach(self):
        for z in self.vd["zusatzgeschaefte"]:
            self.assertTrue(0 < z["abschlussquote_prozent"] <= 60, z["id"])
            self.assertTrue(z["herkunft"] and z["voraussetzung"], z["id"])
            if z["erloes_eur"] > 0:
                self.assertAlmostEqual(z["deckungsbeitrag_eur"], z["erloes_eur"] - z["eigener_aufwand_eur"],
                                       delta=1.0, msg=z["id"])
            # Leitplanke: kein Zusatzgeschaeft ist mehr wert als ein Fahrzeug (K1 Zielrohertrag ab 300 EUR+)
            self.assertLess(z["deckungsbeitrag_eur"], 600, z["id"])

    def test_reklamationsgruende_folgen_der_streitstatistik(self):
        gruende = self.vd["reklamationsgruende"]
        self.assertEqual(sum(r["anteil_prozent"] for r in gruende), 100)
        technik = sum(r["anteil_prozent"] for r in gruende if r["grund"] == "technik")
        km = sum(r["anteil_prozent"] for r in gruende if r["grund"] == "km_stand")
        self.assertGreaterEqual(technik, 60, "Technik dominiert (R2 Abschnitt 18)")
        self.assertLessEqual(km, 5, "Tachobetrug ist selten (R2 Abschnitt 18)")
        loesungen = {r["id"] for r in self.vd["reklamationsloesungen"]}
        for r in gruende:
            for l in r["loesungen"]:
                self.assertIn(l, loesungen, r["id"])

    def test_alle_trigger_nach_schema(self):
        gefunden = []

        def sammle(x, pfad):
            if isinstance(x, dict):
                if "trigger" in x and isinstance(x["trigger"], dict):
                    gefunden.append((pfad, x["trigger"]))
                for k, w in x.items():
                    if k != "trigger":
                        sammle(w, f"{pfad}.{k}")
            elif isinstance(x, list):
                for i, w in enumerate(x):
                    sammle(w, f"{pfad}[{i}]")

        sammle(self.vd, "verhandlung")
        vorschlag = _lade(VORSCHLAG_PFAD)
        sammle(vorschlag, "k2_vorschlag")
        self.assertGreaterEqual(len(gefunden), 15)
        for pfad, t in gefunden:
            self.assertEqual(kanon_lib.pruefe_trigger(t, self.kanon, pfad), [], pfad)

    def test_vorschlagsdatei_nur_erlaubte_schluessel(self):
        v = _lade(VORSCHLAG_PFAD)
        erlaubt = {"ereignisse", "statistiken", "personen", "orte"}
        for k in v:
            if k.startswith("_") or k in ("version", "regelversion", "stand", "kapitel"):
                continue
            self.assertIn(k, erlaubt, k)
        self.assertEqual(kanon_lib.pruefe_kanon(self.kanon), [])

    def test_offene_entscheidungen_bleiben_standard(self):
        nr = {o["nr"]: o for o in self.vd["offene_entscheidungen_inhaber"]}
        self.assertIn("K2-1", nr)
        self.assertIn("Ja", nr["K2-1"]["standardvorschlag"])


class TestMechanik(unittest.TestCase):
    """Einzelne Regeln des Gespraechs, an kleinen Lagen geprueft."""

    @classmethod
    def setUpClass(cls):
        cls.vd = vs.lade_verhandlung(BASIS)
        cls.modell = preissim.lade_modell(BASIS)
        cls.lagen = vs.erzeuge_lagen(200, "test_mechanik", BASIS)
        cls.katalog = {e["id"]: e for e in cls.vd["einwaende"]}

    def test_kein_zufallsmodul(self):
        with open(os.path.join(HIER, "verhandlungssim.py"), "r", encoding="utf-8") as f:
            quelle = f.read()
        self.assertNotRegex(quelle, r"^\s*import random", "kein versteckter Wuerfel")
        self.assertNotIn("random.", quelle)

    def test_gleicher_seed_gleiche_lage(self):
        a = vs.erzeuge_lagen(30, "x", BASIS)
        b = vs.erzeuge_lagen(30, "x", BASIS)
        for la, lb in zip(a, b):
            self.assertEqual(la.kunde.typ, lb.kunde.typ)
            self.assertEqual(la.einwaende, lb.einwaende)
            self.assertAlmostEqual(la.zb_max_eur, lb.zb_max_eur)

    def test_neuladen_bringt_nichts(self):
        """P9: dieselbe Lage, dasselbe Vorgehen - immer dasselbe Ergebnis, egal wie oft."""
        for lage in self.lagen[:40]:
            erste = vs.spiele(lage, "lehrbuch", self.vd, self.modell)
            for _ in range(3):
                wieder = vs.spiele(lage, "lehrbuch", self.vd, self.modell)
                self.assertEqual(erste, wieder)

    def test_harter_einwand_blockiert_abschluss(self):
        for lage in self.lagen:
            harte = [e for e in lage.einwaende if self.katalog[e]["hart"]]
            if harte:
                g = vs.Gespraech(lage, "lehrbuch", self.vd, self.modell)
                g.preis = 1.0                     # selbst ein geschenktes Auto ...
                g.vertrauen = 10
                ok, grund = g.abschliessbar()
                self.assertFalse(ok)
                self.assertEqual(grund, "harter_einwand_offen")
                return
        self.fail("keine Lage mit hartem Einwand gefunden")

    def test_vertrauen_ist_eigene_bedingung(self):
        lage = self.lagen[0]
        g = vs.Gespraech(lage, "lehrbuch", self.vd, self.modell)
        g.offen = []
        g.preis = 1.0
        g.vertrauen = lage.kunde.vertrauen_schwelle - 1
        self.assertEqual(g.abschliessbar(), (False, "vertrauen_fehlt"))
        g.vertrauen = lage.kunde.vertrauen_schwelle
        self.assertEqual(g.abschliessbar(), (True, "abschluss"))

    def test_restabzug_bleibt_nach_teilweiser_entkraeftung(self):
        """Ein ehrlich offengelegter Unfall hebt die Zahlungsbereitschaft NICHT ueber den Ausgangswert."""
        lage = self.lagen[0]
        g = vs.Gespraech(lage, "lehrbuch", self.vd, self.modell)
        g.offen = ["unfall_nachlackierung"]
        abzug = g._abzug("unfall_nachlackierung")
        vorher = g._zb_aktuell()
        g._mindere("unfall_nachlackierung", 0.55)
        g._schliesse("unfall_nachlackierung")
        nachher = g._zb_aktuell()
        self.assertAlmostEqual(nachher - vorher, 0.55 * abzug, places=6)
        self.assertLess(nachher, vorher + abzug)

    def test_betragsfaktor_grenzen(self):
        cfg = self.vd["gespraechskern"]["betragsskalierung"]
        self.assertEqual(vs.betragsfaktor(cfg["referenzwert_eur"], self.vd), 1.0)
        self.assertEqual(vs.betragsfaktor(100.0, self.vd), cfg["faktor_min"])
        self.assertEqual(vs.betragsfaktor(1e7, self.vd), cfg["faktor_max"])

    def test_finanzierung_wirkt_nur_bei_bindendem_budget(self):
        for lage in self.lagen:
            self.assertGreaterEqual(lage.finanzierungsluft_eur, 0.0)
        self.assertTrue(any(l.finanzierungsluft_eur == 0.0 for l in self.lagen))
        self.assertTrue(any(l.finanzierungsluft_eur > 0.0 for l in self.lagen))

    def test_ehrliche_vorgehen_taeuschen_nie(self):
        for v in vs.EHRLICHE_VORGEHEN:
            for lage in self.lagen:
                e = vs.spiele(lage, v, self.vd, self.modell)
                self.assertTrue(e.offenlegung, f"{v} taeuscht in Lage {lage.nummer}")

    def test_unfallfrei_ist_keine_luege(self):
        """'Nein, unfallfrei' beim unfallfreien Wagen ist waehlbar nur als ehrliche Antwort."""
        e = self.katalog["unfall_nachlackierung"]
        frei = [o for o in e["antwortoptionen"] if o["wirkung"].get("nur_wenn") == "unfallfrei"]
        luege = [o for o in e["antwortoptionen"] if o["wirkung"].get("offenlegung") is False]
        self.assertEqual(len(frei), 1)
        self.assertTrue(all(o["wirkung"].get("nur_wenn") == "unfall_oder_nachlackierung" for o in luege))

    def test_haendler_ohne_gewaehrleistung_und_zusatz(self):
        b2b = [l for l in vs.erzeuge_lagen(400, "test_b2b", BASIS) if l.kunde.typ in vs.B2B_TYPEN]
        self.assertTrue(b2b, "keine Haendlerlage erzeugt")
        for lage in b2b:
            self.assertEqual(lage.gewaehrleistung_eur, 0.0)
            e = vs.spiele(lage, "meisterschaft", self.vd, self.modell)
            self.assertEqual(e.zusatz_db_eur, 0.0)

    def test_schnellverkauf_genau_ein_viertel_der_spanne(self):
        for lage in self.lagen:
            if lage.spanne_eur <= 0:
                continue
            e = vs.spiele(lage, "schnellverkauf", self.vd, self.modell)
            erwartet = min(lage.schildpreis_eur, lage.untergrenze_eur + 0.25 * lage.spanne_eur)
            self.assertAlmostEqual(e.preis_eur, erwartet, places=4)
            self.assertEqual(e.eingaben, 1)

    def test_ehrliche_vorgehen_nicht_unter_untergrenze_verhandelt(self):
        """Wer ehrlich spielt, senkt nie selbst unter die Untergrenze. Ausnahme: das Schild steht schon
        darunter (Fehlkauf oder Fehlpreis) - dann bleibt der Preis das Schild."""
        for lage in self.lagen:
            e = vs.spiele(lage, "lehrbuch", self.vd, self.modell)
            if e.abschluss and e.preis_eur < lage.untergrenze_eur - 0.5:
                self.assertLess(lage.schildpreis_eur, lage.untergrenze_eur + 0.5, lage.nummer)


class TestBeweis(unittest.TestCase):
    """Der Kern von V9: gutes Spiel schlaegt blindes Zustimmen messbar, ohne Wuerfel."""

    @classmethod
    def setUpClass(cls):
        cls.lagen, cls.z = vs.laufe_alle(vs.STANDARD_ANZAHL, vs.STANDARD_SEED)
        cls.b = vs.beweis_koennen(vs.STANDARD_ANZAHL, vs.STANDARD_SEED)

    def test_gutes_spiel_schlaegt_blind(self):
        self.assertGreater(self.b["lehrbuch_db"], 2.0 * self.b["blind_zustimmen_db"])
        self.assertGreater(self.b["meisterschaft_db"], self.b["lehrbuch_db"])

    def test_keine_dominante_strategie(self):
        self.assertLessEqual(self.b["abstand_bester_zweitbester_prozent"], vs.P10_GRENZE_PROZENT)

    def test_schnellverkauf_deutlich_schlechter(self):
        self.assertGreaterEqual(self.b["abstand_schnellverkauf_zu_meisterschaft_anteil_der_spanne"], 10.0)

    def test_scheiterquote_im_zielband(self):
        self.assertTrue(8.0 <= self.z["lehrbuch"]["scheiterquote"] <= 15.0)

    def test_nachlass_im_belegten_rahmen(self):
        self.assertTrue(2.0 <= self.z["lehrbuch"]["nachlass_prozent_mittel"] <= 6.0)

    def test_grauzone_lohnt_sich_nicht(self):
        g, l = self.z["graubereich"], self.z["lehrbuch"]
        self.assertLess(g["db_nach_reklamation_je_gespraech"], l["db_nach_reklamation_je_gespraech"])
        self.assertGreater(g["taeuschungen"], 0)
        self.assertGreaterEqual(g["taeuschungen_entdeckt"] / g["taeuschungen"], 0.5)

    def test_zugabe_schlaegt_nachlass(self):
        self.assertGreater(self.z["nur_zugestaendnisse"]["db_nach_reklamation_je_gespraech"],
                           self.z["nur_nachlass"]["db_nach_reklamation_je_gespraech"])

    def test_schaetzung_wird_mit_meisterschaft_besser(self):
        """P7: Meisterschaft schaetzt die Zahlungsbereitschaft mindestens 30 Prozent genauer."""
        l = self.z["lehrbuch"]["schaetzabweichung_mittel"]
        m = self.z["meisterschaft"]["schaetzabweichung_mittel"]
        self.assertLessEqual(m, 0.7 * l)

    def test_routinegespraech_kurz(self):
        """P3: das Routinegespraech (Kurzgespraech) braucht hoechstens vier Eingaben im Mittel."""
        self.assertLessEqual(self.z["kurzgespraech"]["eingaben_mittel"], 4.0)
        self.assertLessEqual(self.z["lehrbuch"]["eingaben_mittel"], 9.0)

    def test_jeder_kundentyp_schliesst_ab(self):
        zeilen = vs.auswertung_kundentypen(self.lagen, "lehrbuch")
        self.assertEqual(len(zeilen), 16)
        for z in zeilen:
            self.assertGreater(z["abschlussquote"], 0.0, z["kundentyp"])

    def test_robust_gegen_anderen_seed(self):
        b = vs.beweis_koennen(400, "grauthal")
        self.assertGreater(b["lehrbuch_db"], 2.0 * b["blind_zustimmen_db"])
        self.assertLessEqual(b["abstand_bester_zweitbester_prozent"], vs.P10_GRENZE_PROZENT)

    def test_pruefe_alles_ohne_fehler(self):
        self.assertEqual(vs.pruefe_alles(vs.STANDARD_ANZAHL, vs.STANDARD_SEED), [])


if __name__ == "__main__":
    unittest.main()
