#!/usr/bin/env python3
"""Tests fuer das Drehbuch: Markdown (DE/EN) -> daten/drehbuch.json (tools/baue_drehbuch.py)."""
from __future__ import annotations

import json
import os
import re
import sys
import tempfile
import unittest

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import baue_drehbuch as B  # noqa: E402

PROJEKT = os.path.dirname(HIER)
QUESTS = json.load(open(os.path.join(PROJEKT, "daten", "quests.json"), encoding="utf-8"))
WELT = json.load(open(os.path.join(PROJEKT, "daten", "welt.json"), encoding="utf-8"))
FIGUREN = {f["id"] for f in WELT["figuren"]}


def alle_eintraege(eintraege: list[dict]):
    for e in eintraege:
        yield e
        if e["art"] == "variante":
            for f in e["faelle"]:
                yield from alle_eintraege(f["eintraege"])
        yield from alle_eintraege(e.get("zweig", []))


class Drehbuch(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        cls.daten = B.baue()

    def test_datei_ist_aktuell(self):
        self.assertEqual(B.main(["--pruefe"]), 0, "python3 tools/baue_drehbuch.py")

    def test_jede_szene_der_hauptquest_ist_geschrieben(self):
        ids = {s["id"] for s in self.daten["hauptgeschichte"]}
        fehlt = [s["id"] for a in QUESTS["hauptquest"]["akte"] for s in a["szenen"] if s["id"] not in ids]
        fehlt += [e["id"] for e in QUESTS["hauptquest"]["enden"] if e["id"] not in ids]
        self.assertEqual(fehlt, [])
        self.assertIn("epilog_bausteine", ids)

    def test_jede_nebenquest_ist_geschrieben_mit_allen_optionen(self):
        szenen = {s["id"]: s for s in self.daten["nebenquests"]}
        for q in QUESTS["nebenquests"]:
            self.assertIn(q["id"], szenen)
            optionen = sum(len(e["optionen"]) for e in q.get("entscheidungen", []))
            antworten = [e for e in alle_eintraege(szenen[q["id"]]["eintraege"]) if e["art"] == "antwort"]
            self.assertGreaterEqual(len(antworten), optionen, f"{q['id']}: zu wenige Antworten")

    def test_jede_entscheidung_der_hauptquest_hat_eine_szene(self):
        szenen = {s.get("entscheidung") for s in self.daten["hauptgeschichte"]}
        texte = json.dumps(self.daten["hauptgeschichte"], ensure_ascii=False)
        for a in QUESTS["hauptquest"]["akte"]:
            for e in a["entscheidungen"]:
                self.assertTrue(e["id"] in szenen or f"`{e['id']}`" in texte, f"Entscheidung {e['id']} fehlt")

    def test_jede_option_steht_genau_einmal_im_drehbuch(self):
        soll = set()
        for a in QUESTS["hauptquest"]["akte"]:
            soll |= {(a["id"], e["id"], o["id"]) for e in a["entscheidungen"] for o in e["optionen"]}
        for q in QUESTS["nebenquests"]:
            soll |= {(q["id"], e["id"], o["id"]) for e in q.get("entscheidungen", []) for o in e["optionen"]}
        ist = []
        for teil in ("hauptgeschichte", "nebenquests"):
            for s in self.daten[teil]:
                auftrag = s["abschnitt"] if teil == "hauptgeschichte" else s["id"]
                ist += [(auftrag, e["entscheidung"], e["wahl"]) for e in alle_eintraege(s["eintraege"])
                        if e["art"] == "antwort" and "wahl" in e]
        self.assertEqual(sorted(set(ist)), sorted(soll))
        self.assertEqual(len(ist), len(set(ist)), "eine Option doppelt im Drehbuch")

    def test_jede_szene_hat_einen_ausloeser(self):
        ausloeser = QUESTS["hauptquest"]["drehbuch_ausloeser"]
        ids = [s["id"] for s in self.daten["hauptgeschichte"]]
        self.assertEqual(sorted(ausloeser), sorted(ids))

    def test_sprecher_sind_figuren_der_welt(self):
        for teil in ("hauptgeschichte", "nebenquests"):
            for s in self.daten[teil]:
                for e in alle_eintraege(s["eintraege"]):
                    if e["art"] == "rede" and not e.get("ohne_kanonperson"):
                        self.assertIn(e["figur"], FIGUREN, f"{s['id']}: {e['figur']}")
        self.assertFalse(set(B.OHNE_PERSON.values()) & FIGUREN, "unbenannte Sprecher duerfen keine Figur sein")

    def test_platzhalter_gleich_in_beiden_sprachen(self):
        for teil in ("hauptgeschichte", "nebenquests"):
            for s in self.daten[teil]:
                for e in alle_eintraege(s["eintraege"]):
                    for feld in ("text", "regie", "ort"):
                        if feld + "_de" in e:
                            de = set(re.findall(r"\{[a-z_]+\}", e[feld + "_de"]))
                            en = set(re.findall(r"\{[a-z_]+\}", e[feld + "_en"]))
                            self.assertEqual(de, en, f"{s['id']}: {e[feld + '_de'][:60]}")

    def test_keine_leeren_texte(self):
        for teil in ("hauptgeschichte", "nebenquests"):
            for s in self.daten[teil]:
                self.assertTrue(s["eintraege"], s["id"])
                for e in alle_eintraege(s["eintraege"]):
                    if "text_de" in e:
                        self.assertTrue(e["text_de"].strip() and e["text_en"].strip(), s["id"])


class Format(unittest.TestCase):

    def _lies(self, text: str) -> list[dict]:
        with tempfile.NamedTemporaryFile("w", suffix=".md", delete=False, encoding="utf-8") as f:
            f.write(text)
        try:
            return B.lies(f.name)
        finally:
            os.unlink(f.name)

    def test_antwort_nimmt_den_rest_des_absatzes(self):
        s = self._lies("## Akt (`akt_1`)\n\n### T (`s_x`)\n\n▸ „A\"\n**Greta:** eins\n▸ „B\"\n**Greta:** zwei\n\n*danach*\n")
        e = s[0]["eintraege"]
        self.assertEqual([x["art"] for x in e], ["antwort", "antwort", "regie"])
        self.assertEqual(e[0]["zweig"][0]["text"], "eins")

    def test_varianten_bis_ende(self):
        s = self._lies("## A (`akt_1`)\n\n### T (`s_x`)\n\n`[wenn a = b]`\n\n**Greta:** ja\n\n`[sonst]`\n\n"
                       "**Greta:** nein\n\n`[ende]`\n\n**Greta:** immer\n")
        e = s[0]["eintraege"]
        self.assertEqual(e[0]["art"], "variante")
        self.assertEqual([f["bedingung"] for f in e[0]["faelle"]], ["a = b", "sonst"])
        self.assertEqual(e[1]["text"], "immer")

    def test_szene_ohne_id_ist_ein_fehler(self):
        with self.assertRaises(B.Fehler):
            self._lies("## A (`akt_1`)\n\n### Ohne Kennung\n\n**Greta:** x\n")

    def test_unterschiedlicher_aufbau_wird_erkannt(self):
        de = self._lies("## A (`akt_1`)\n\n### T (`s_x`)\n\n**Greta:** eins\n**Greta:** zwei\n")
        en = self._lies("## A (`akt_1`)\n\n### T (`s_x`)\n\n**Greta:** one\n")
        with self.assertRaises(B.Fehler):
            B._verbinde(de[0], en[0], "test")
        en2 = self._lies("## A (`akt_1`)\n\n### T (`s_x`)\n\n**Greta:** one\n**Bruno:** two\n")
        with self.assertRaises(B.Fehler):
            B._verbinde(de[0], en2[0], "test")


if __name__ == "__main__":
    unittest.main()
