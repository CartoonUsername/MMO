# -*- coding: utf-8 -*-
"""Tests fuer tools/validate_daten.py.

Jeder Test, der eine Pruefung behauptet, baut absichtlich den Fehler ein und prueft, ob er
gefunden wird. Ein Pruefer, der nie etwas findet, waere wertlos.

Aufruf:
    cd /home/user/MMO/Autohaus
    python3 -m unittest discover -s tools -t tools
    python3 -m unittest tools.test_validate_daten   # geht auch vom Projektordner aus
"""

from __future__ import annotations

import io
import json
import os
import sys
import tempfile
import unittest
from contextlib import redirect_stdout

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import validate_daten as vd  # noqa: E402

PROJEKT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# --------------------------------------------------------------------------- Hilfsmittel

def mini_kanon() -> dict:
    """Ein winziger Kanon, der fuer Verweisproben ausreicht."""
    return {
        "version": 1,
        "regelversion": "autohaus_regeln_v1",
        "stand": "2026-11-27",
        "segmente": [{"id": "kleinwagen"}, {"id": "kompaktklasse"}],
        "bauteile": [{"id": "motor"}, {"id": "getriebe"}],
        "ereignisse": [
            {"id": "fahrzeug_verkauft", "bereich": "verkauf", "beschreibung": "x",
             "parameter": {"segment": "id", "preis_eur": "betrag_eur"}},
        ],
        "statistiken": [{"id": "fahrzeuge_verkauft", "beschreibung": "x", "art": "zaehler",
                         "einheit": "stueck", "aus_ereignissen": ["fahrzeug_verkauft"]}],
        "ereignisbereiche": [{"id": "verkauf"}, {"id": "einkauf"}],
        "personen": [{"id": "greta_dornegg"}],
        "orte": [{"id": "werkstatt_dornegg"}],
        "welt": {
            "regionen": [{"id": "walbek"}, {"id": "seegrund"}],
            "stadt": {"id": "grauthal", "nachbarstadt": {"id": "lindhafen"}},
        },
    }


def stufen(befunde) -> list[str]:
    return [b.stufe for b in befunde]


def texte(befunde) -> str:
    return " | ".join(f"{b.stufe}:{b.pfad}:{b.text}" for b in befunde)


class TempProjekt:
    """Ein Wegwerfprojekt mit daten/-Ordner, um pruefe_ordner und main zu testen."""

    def __init__(self, dateien: dict[str, object] | None = None, mit_daten: bool = True,
                 vorschlaege: dict[str, object] | None = None):
        self.dateien = dateien or {}
        self.mit_daten = mit_daten
        self.vorschlaege = vorschlaege
        self._tmp = None

    def __enter__(self) -> str:
        self._tmp = tempfile.TemporaryDirectory()
        wurzel = self._tmp.name
        if self.mit_daten:
            ordner = os.path.join(wurzel, "daten")
            os.makedirs(ordner)
            for name, inhalt in self.dateien.items():
                pfad = os.path.join(ordner, name)
                if isinstance(inhalt, bytes):
                    with open(pfad, "wb") as f:
                        f.write(inhalt)
                else:
                    with open(pfad, "w", encoding="utf-8", newline="\n") as f:
                        json.dump(inhalt, f, ensure_ascii=False)
            if self.vorschlaege is not None:
                unterordner = os.path.join(ordner, "kanon_vorschlaege")
                os.makedirs(unterordner)
                for name, inhalt in self.vorschlaege.items():
                    with open(os.path.join(unterordner, name), "w", encoding="utf-8",
                              newline="\n") as f:
                        json.dump(inhalt, f, ensure_ascii=False)
        return wurzel

    def __exit__(self, *_):
        self._tmp.cleanup()
        return False


# --------------------------------------------------------------------------- lies_json_datei

class TestLesen(unittest.TestCase):

    def _datei(self, inhalt, endung=".json"):
        tmp = tempfile.NamedTemporaryFile("wb", suffix=endung, delete=False)
        tmp.write(inhalt if isinstance(inhalt, bytes) else inhalt.encode("utf-8"))
        tmp.close()
        self.addCleanup(os.unlink, tmp.name)
        return tmp.name

    def test_gute_datei_wird_gelesen(self):
        daten, befunde = vd.lies_json_datei(self._datei('{"a": 1}'))
        self.assertEqual(daten, {"a": 1})
        self.assertEqual(befunde, [])

    def test_kaputtes_json_ist_fehler(self):
        daten, befunde = vd.lies_json_datei(self._datei('{"a": 1,}'))
        self.assertIsNone(daten)
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("kein gueltiges JSON", befunde[0].text)

    def test_kein_utf8_ist_fehler(self):
        # 0xE4 allein ist ein Umlaut in Latin-1, aber kein gueltiges UTF-8.
        daten, befunde = vd.lies_json_datei(self._datei(b'{"a": "M\xe4ngel"}'))
        self.assertIsNone(daten)
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("UTF-8", befunde[0].text)

    def test_bom_ist_warnung_aber_lesbar(self):
        daten, befunde = vd.lies_json_datei(self._datei(b'\xef\xbb\xbf{"a": 1}'))
        self.assertEqual(daten, {"a": 1})
        self.assertEqual(stufen(befunde), [vd.WARNUNG])
        self.assertIn("BOM", befunde[0].text)

    def test_crlf_ist_warnung(self):
        daten, befunde = vd.lies_json_datei(self._datei(b'{\r\n"a": 1\r\n}'))
        self.assertEqual(daten, {"a": 1})
        self.assertEqual(stufen(befunde), [vd.WARNUNG])
        self.assertIn("CRLF", befunde[0].text)

    def test_liste_auf_oberster_ebene_ist_fehler(self):
        daten, befunde = vd.lies_json_datei(self._datei('[1, 2, 3]'))
        self.assertIsNone(daten)
        self.assertIn("oberste Ebene", befunde[0].text)

    def test_leere_datei_ist_fehler(self):
        daten, befunde = vd.lies_json_datei(self._datei('   \n'))
        self.assertIsNone(daten)
        self.assertIn("leer", befunde[0].text)

    def test_fehlende_datei_ist_fehler(self):
        daten, befunde = vd.lies_json_datei("/gibt/es/nicht/x.json")
        self.assertIsNone(daten)
        self.assertEqual(stufen(befunde), [vd.FEHLER])


# --------------------------------------------------------------------------- Bausteine

class TestSammeln(unittest.TestCase):

    def test_sammle_ids_findet_verschachtelte_ids(self):
        daten = {"a": [{"id": "eins"}, {"b": {"id": "zwei"}}], "id": "drei"}
        self.assertEqual(vd.sammle_ids(daten), {"eins", "zwei", "drei"})

    def test_sammle_ids_ignoriert_zahlen_als_id(self):
        self.assertEqual(vd.sammle_ids({"id": 7}), set())

    def test_sammle_trigger_findet_verschachtelte_bedingungen(self):
        daten = {"erfolge": [{"id": "a", "trigger": {"form": "ereignis", "ereignis": "x"}}]}
        gefunden = vd.sammle_trigger(daten)
        self.assertEqual(len(gefunden), 1)
        self.assertEqual(gefunden[0][0], "erfolge[0].trigger")

    def test_sammle_trigger_ueberspringt_trigger_schema(self):
        daten = {"trigger_schema": {"formen": [{"form": "ereignis", "pflicht": ["ereignis"]}]}}
        self.assertEqual(vd.sammle_trigger(daten), [])

    def test_sammle_trigger_findet_formobjekt_ohne_schluessel_trigger(self):
        daten = {"ziele": [{"form": "statistik", "statistik": "x", "min": 1}]}
        self.assertEqual(len(vd.sammle_trigger(daten)), 1)

    def test_fremde_form_ist_keine_bedingung(self):
        # Echter Fall aus daten/preismodell.json: 'saison.form' ist eine Kurvenform ueber das
        # Jahr, keine Bedingung. Wer jedes 'form' als Trigger prueft, meldet hier einen
        # Fehler, der keiner ist - und macht damit die ganze Datei rot.
        daten = {"saison": {"form": "kosinus", "amplitude": {"standard": 0.025}}}
        self.assertEqual(vd.sammle_trigger(daten), [])
        self.assertEqual(vd.sammle_fremde_formen(daten), [("saison", "kosinus")])

    def test_fremde_form_unter_bedingung_bleibt_bedingung(self):
        # Umgekehrt: steht dieselbe unbekannte Form unter einem Bedingungsschluessel, ist es
        # ein Schreibfehler in einer echten Bedingung und muss weiter auffallen.
        daten = {"erfolge": [{"id": "a", "bedingung": {"form": "kosinus"}}]}
        self.assertEqual(len(vd.sammle_trigger(daten)), 1)
        self.assertEqual(vd.sammle_fremde_formen(daten), [])

    def test_karosserieform_ist_keine_bedingung(self):
        # Zweiter Fall derselben Art: 'form' als Sachangabe am Fahrzeug.
        daten = {"modelle": [{"id": "veldo", "form": "limousine"}]}
        self.assertEqual(vd.sammle_trigger(daten), [])
        self.assertEqual(vd.sammle_fremde_formen(daten), [("modelle[0]", "limousine")])


class TestDoppelteIds(unittest.TestCase):

    def test_doppelte_id_ist_fehler(self):
        daten = {"liste": [{"id": "motor"}, {"id": "motor"}]}
        befunde = vd.pruefe_doppelte_ids(daten, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("doppelte ID 'motor'", befunde[0].text)

    def test_saubere_liste_ist_in_ordnung(self):
        daten = {"liste": [{"id": "motor"}, {"id": "getriebe"}]}
        self.assertEqual(vd.pruefe_doppelte_ids(daten, "x.json"), [])

    def test_gleiche_id_in_zwei_listen_ist_erlaubt(self):
        daten = {"a": [{"id": "motor"}], "b": [{"id": "motor"}]}
        self.assertEqual(vd.pruefe_doppelte_ids(daten, "x.json"), [])

    def test_id_mit_umlaut_verstoesst_gegen_die_konvention(self):
        befunde = vd.pruefe_doppelte_ids({"liste": [{"id": "mängel"}]}, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("Konvention", befunde[0].text)

    def test_id_mit_grossbuchstaben_verstoesst_gegen_die_konvention(self):
        befunde = vd.pruefe_doppelte_ids({"liste": [{"id": "Motor"}]}, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])


class TestSprachpaare(unittest.TestCase):

    def test_de_ohne_en_ist_fehler(self):
        befunde = vd.pruefe_sprachpaare({"name_de": "Motor"}, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("name_en", befunde[0].text)

    def test_en_ohne_de_ist_fehler(self):
        befunde = vd.pruefe_sprachpaare({"name_en": "Engine"}, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])

    def test_leeres_en_ist_fehler(self):
        befunde = vd.pruefe_sprachpaare({"name_de": "Motor", "name_en": "   "}, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])

    def test_vollstaendiges_paar_ist_in_ordnung(self):
        self.assertEqual(vd.pruefe_sprachpaare({"name_de": "Motor", "name_en": "Engine"},
                                               "x.json"), [])

    def test_name_ohne_endung_gilt_als_deutsche_seite(self):
        # welt.regionen im Kanon schreibt 'name' und 'name_en'.
        self.assertEqual(vd.pruefe_sprachpaare({"name": "Walbek", "name_en": "Walbek"},
                                               "x.json"), [])

    def test_objekt_ohne_sprachfelder_wird_nicht_beanstandet(self):
        self.assertEqual(vd.pruefe_sprachpaare({"id": "motor", "kosten": 300}, "x.json"), [])

    def test_sprachobjekt_mit_de_und_en_ist_in_ordnung(self):
        self.assertEqual(vd.pruefe_sprachpaare({"de": "Hof", "en": "Yard"}, "x.json"), [])

    def test_sprachobjekt_mit_objekten_ist_in_ordnung(self):
        # Mehrzahlformen: die Sprachseite tragt ein Objekt, keine Zeichenkette.
        daten = {"de": {"one": "1 Auto", "other": "{n} Autos"},
                 "en": {"one": "1 car", "other": "{n} cars"}}
        self.assertEqual(vd.pruefe_sprachpaare(daten, "x.json"), [])

    def test_sprachobjekt_nur_de_ist_fehler(self):
        befunde = vd.pruefe_sprachpaare({"de": "Hof"}, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])

    def test_fehler_wird_auch_tief_verschachtelt_gefunden(self):
        daten = {"a": {"b": [{"c": {"titel_de": "Hallo"}}]}}
        befunde = vd.pruefe_sprachpaare(daten, "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertEqual(befunde[0].pfad, "a.b[0].c")


# --------------------------------------------------------------------------- Querverweise

class TestKanonIndex(unittest.TestCase):

    def test_index_enthaelt_listen_mit_ids(self):
        index = vd.kanon_index(mini_kanon())
        self.assertEqual(index["segmente"], {"kleinwagen", "kompaktklasse"})
        self.assertEqual(index["bauteile"], {"motor", "getriebe"})

    def test_regionen_kommen_aus_welt_samt_stadt_und_nachbarstadt(self):
        index = vd.kanon_index(mini_kanon())
        self.assertEqual(index["regionen"], {"walbek", "seegrund", "grauthal", "lindhafen"})

    def test_index_ignoriert_nichtlisten(self):
        self.assertNotIn("regelversion", vd.kanon_index(mini_kanon()))


class TestQuerverweise(unittest.TestCase):

    def pruefe(self, daten, kanon=None):
        return vd.pruefe_querverweise(daten, kanon or mini_kanon(), "x.json")

    def test_bekannter_verweis_ist_in_ordnung(self):
        self.assertEqual(self.pruefe({"segment": "kleinwagen"}), [])

    def test_unbekannter_verweis_ist_fehler(self):
        befunde = self.pruefe({"segment": "luftschiff"})
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("luftschiff", befunde[0].text)
        self.assertEqual(befunde[0].pfad, "segment")

    def test_liste_von_verweisen_wird_einzeln_geprueft(self):
        befunde = self.pruefe({"bauteile": ["motor", "luftschiff"]})
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertEqual(befunde[0].pfad, "bauteile[1]")

    def test_nur_lokal_definierte_id_ist_warnung(self):
        daten = {"eigene": [{"id": "luftschiff"}], "verweis": {"segment": "luftschiff"}}
        befunde = self.pruefe(daten)
        self.assertEqual(stufen(befunde), [vd.WARNUNG])
        self.assertIn("nur in dieser Datei", befunde[0].text)

    def test_freitext_wird_nicht_als_verweis_gelesen(self):
        # welt.eigenes_autohaus.ort im Kanon ist eine Adresse, keine Orts-ID.
        self.assertEqual(self.pruefe({"ort": "Walbeker Strasse 12, Walbek"}), [])

    def test_falsch_geschriebenes_einzelwort_wird_gefunden(self):
        befunde = self.pruefe({"segment": "Kleinwagen"})
        self.assertEqual(stufen(befunde), [vd.FEHLER])

    def test_liste_von_objekten_ist_definition_kein_verweis(self):
        self.assertEqual(self.pruefe({"segmente": [{"id": "kleinwagen", "x": 1}]}), [])

    def test_parameter_teilbaum_wird_uebersprungen(self):
        # 'bauteil': 'id' meint den Datentyp 'id', nicht das Bauteil 'id'.
        self.assertEqual(self.pruefe({"parameter": {"bauteil": "id", "segment": "id"}}), [])

    def test_pflichtfelder_der_lokalisierung_werden_uebersprungen(self):
        daten = {"lokalisierung": {"pflichtfelder": {"segment": ["name"], "person": ["name"]}}}
        self.assertEqual(self.pruefe(daten), [])

    def test_bereich_ist_weich_und_ergibt_nur_eine_warnung(self):
        befunde = self.pruefe({"bereich": "kuechendienst"})
        self.assertEqual(stufen(befunde), [vd.WARNUNG])

    def test_bereich_privat_ist_erlaubt(self):
        self.assertEqual(self.pruefe({"bereich": "privat"}), [])

    def test_bereich_als_ereignisbereich_ist_erlaubt(self):
        self.assertEqual(self.pruefe({"bereich": "verkauf"}), [])

    def test_mehrzahl_bereiche_ist_kein_verweis(self):
        # In ui_texte_beispiel.json sind 'bereiche' Bereiche der Oberflaeche.
        self.assertEqual(self.pruefe({"bereiche": ["hof", "werkstatt"]}), [])

    def test_fehlende_kanonliste_ergibt_nur_hinweis(self):
        kanon = {"segmente": [{"id": "kleinwagen"}]}
        befunde = vd.pruefe_querverweise({"zertifikat": "klassikerbetrieb"}, kanon, "x.json")
        self.assertEqual(stufen(befunde), [vd.HINWEIS])

    def test_verweis_tief_im_baum_wird_gefunden(self):
        daten = {"a": [{"b": {"marke": "nirako"}}]}
        befunde = self.pruefe(daten)
        self.assertEqual(stufen(befunde), [vd.HINWEIS])  # mini_kanon fuehrt keine Marken

    def test_herkunftsfeld_wird_nicht_geprueft(self):
        self.assertEqual(self.pruefe({"_herkunft": "k3_erfolge.json"}), [])


# --------------------------------------------------------------------------- Trigger

class TestTrigger(unittest.TestCase):

    def test_gueltiger_trigger_ist_in_ordnung(self):
        daten = {"erfolge": [{"id": "a", "trigger": {"form": "ereignis",
                                                     "ereignis": "fahrzeug_verkauft"}}]}
        self.assertEqual(vd.pruefe_trigger_in_datei(daten, mini_kanon(), "x.json"), [])

    def test_unbekanntes_ereignis_im_trigger_ist_fehler(self):
        daten = {"erfolge": [{"id": "a", "trigger": {"form": "ereignis", "ereignis": "gibt_es_nicht"}}]}
        befunde = vd.pruefe_trigger_in_datei(daten, mini_kanon(), "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("gibt_es_nicht", befunde[0].text)

    def test_unbekannte_form_ist_fehler(self):
        daten = {"trigger": {"form": "wuerfelwurf"}}
        befunde = vd.pruefe_trigger_in_datei(daten, mini_kanon(), "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])

    def test_form_ausserhalb_einer_bedingung_ist_nur_ein_hinweis(self):
        daten = {"saison": {"form": "kosinus"}}
        befunde = vd.pruefe_trigger_in_datei(daten, mini_kanon(), "x.json")
        self.assertEqual(stufen(befunde), [vd.HINWEIS])
        self.assertIn("keine Bedingung", befunde[0].text)

    def test_filter_auf_fremdem_parameter_ist_fehler(self):
        daten = {"trigger": {"form": "ereignis", "ereignis": "fahrzeug_verkauft",
                             "filter": {"kuchen": "gross"}}}
        befunde = vd.pruefe_trigger_in_datei(daten, mini_kanon(), "x.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])

    def test_echtzeitfenster_ist_nicht_moeglich(self):
        # Leitplanke: es gibt nur 'tage' und 'markttage', kein Echtzeitfenster.
        daten = {"trigger": {"form": "zeitfenster", "bedingung": {"form": "ereignis",
                                                                  "ereignis": "fahrzeug_verkauft"}}}
        befunde = vd.pruefe_trigger_in_datei(daten, mini_kanon(), "x.json")
        self.assertTrue(any("tage" in b.text for b in befunde), texte(befunde))


# --------------------------------------------------------------------------- eine Datei

class TestPruefeDatei(unittest.TestCase):

    def _schreibe(self, daten):
        tmp = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf-8",
                                          newline="\n")
        json.dump(daten, tmp, ensure_ascii=False)
        tmp.close()
        self.addCleanup(os.unlink, tmp.name)
        return tmp.name

    def test_saubere_datei_hat_nur_kopfhinweise(self):
        pfad = self._schreibe({"version": 1, "regelversion": "autohaus_regeln_v1",
                               "stand": "2026-11-27", "liste": [{"id": "motor"}]})
        befunde = vd.pruefe_datei(pfad, mini_kanon())
        self.assertEqual(befunde, [], texte(befunde))

    def test_fehlender_kopf_ist_hinweis(self):
        pfad = self._schreibe({"liste": []})
        befunde = vd.pruefe_datei(pfad, mini_kanon())
        self.assertEqual(set(stufen(befunde)), {vd.HINWEIS})
        self.assertEqual(len(befunde), 3)

    def test_abweichende_regelversion_ist_warnung(self):
        pfad = self._schreibe({"version": 1, "regelversion": "autohaus_regeln_v9",
                               "stand": "2026-11-27"})
        befunde = vd.pruefe_datei(pfad, mini_kanon())
        self.assertEqual(stufen(befunde), [vd.WARNUNG])
        self.assertIn("autohaus_regeln_v9", befunde[0].text)

    def test_mehrere_fehlerarten_werden_gemeinsam_gemeldet(self):
        pfad = self._schreibe({
            "version": 1, "regelversion": "autohaus_regeln_v1", "stand": "2026-11-27",
            "eintraege": [{"id": "a", "name_de": "Eins"}, {"id": "a", "segment": "luftschiff"}],
        })
        befunde = vd.pruefe_datei(pfad, mini_kanon())
        self.assertEqual(len([b for b in befunde if b.stufe == vd.FEHLER]), 3, texte(befunde))

    def test_kopfpruefung_abschaltbar(self):
        pfad = self._schreibe({"liste": []})
        self.assertEqual(vd.pruefe_datei(pfad, mini_kanon(), kopf_pruefen=False), [])


# --------------------------------------------------------------------------- ganzer Ordner

class TestPruefeOrdner(unittest.TestCase):

    def test_fehlender_datenordner_ist_fehler(self):
        with TempProjekt(mit_daten=False) as wurzel:
            befunde, vorhanden, fehlend, kanon = vd.pruefe_ordner(wurzel)
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertEqual(vorhanden, [])
        self.assertEqual(kanon, {})

    def test_fehlende_pflichtdatei_kanon_ist_fehler(self):
        with TempProjekt({}) as wurzel:
            befunde, vorhanden, fehlend, _ = vd.pruefe_ordner(wurzel)
        self.assertIn("kanon.json", fehlend)
        self.assertTrue(any(b.stufe == vd.FEHLER and b.datei == "kanon.json"
                            and "Pflichtdatei" in b.text for b in befunde), texte(befunde))

    def test_fehlende_geplante_dateien_sind_nur_hinweise(self):
        with TempProjekt({"kanon.json": mini_kanon()}) as wurzel:
            befunde, _, fehlend, _ = vd.pruefe_ordner(wurzel)
        self.assertIn("preismodell.json", fehlend)
        geplant = [b for b in befunde if b.datei == "preismodell.json"]
        self.assertEqual(stufen(geplant), [vd.HINWEIS])

    def test_unbekannte_datei_wird_gemeldet_und_geprueft(self):
        with TempProjekt({"kanon.json": mini_kanon(),
                          "sonstiges.json": {"segment": "luftschiff"}}) as wurzel:
            befunde, vorhanden, _, _ = vd.pruefe_ordner(wurzel)
        self.assertIn("sonstiges.json", vorhanden)
        eigene = [b for b in befunde if b.datei == "sonstiges.json"]
        self.assertTrue(any("Landkarte" in b.text for b in eigene), texte(eigene))
        self.assertTrue(any(b.stufe == vd.FEHLER for b in eigene), texte(eigene))

    def test_nichtjson_datei_wird_nur_erwaehnt(self):
        with TempProjekt({"kanon.json": mini_kanon(), "notizen.txt": b"hallo"}) as wurzel:
            befunde, vorhanden, _, _ = vd.pruefe_ordner(wurzel)
        self.assertNotIn("notizen.txt", vorhanden)
        eigene = [b for b in befunde if b.datei == "notizen.txt"]
        self.assertEqual(stufen(eigene), [vd.HINWEIS])

    def test_kaputte_vorschlagsdatei_ist_fehler(self):
        with TempProjekt({"kanon.json": mini_kanon()},
                         vorschlaege={"k3.json": {"nicht_erlaubt": [1]}}) as wurzel:
            befunde, _, _, kanon = vd.pruefe_ordner(wurzel)
        self.assertTrue(any(b.stufe == vd.FEHLER and "nicht ladbar" in b.text for b in befunde),
                        texte(befunde))

    def test_gute_vorschlagsdatei_wird_mitgeprueft(self):
        with TempProjekt({"kanon.json": mini_kanon()},
                         vorschlaege={"k3.json": {"segmente": [{"id": "neuklasse"}]}}) as wurzel:
            befunde, vorhanden, _, kanon = vd.pruefe_ordner(wurzel)
        self.assertIn("kanon_vorschlaege/k3.json", vorhanden)
        self.assertIn("neuklasse", vd.kanon_index(kanon)["segmente"])

    def test_fehlender_vorschlagsordner_ist_hinweis(self):
        with TempProjekt({"kanon.json": mini_kanon()}) as wurzel:
            befunde, _, _, _ = vd.pruefe_ordner(wurzel)
        self.assertTrue(any(b.datei == "kanon_vorschlaege" and b.stufe == vd.HINWEIS
                            for b in befunde), texte(befunde))

    def test_kanon_wird_mit_kanon_lib_geprueft(self):
        # Der Minimalkanon verletzt viele Kanonregeln; das muss auffallen.
        with TempProjekt({"kanon.json": mini_kanon()}) as wurzel:
            befunde, _, _, _ = vd.pruefe_ordner(wurzel)
        kanonfehler = [b for b in befunde if b.datei == "kanon.json" and b.stufe == vd.FEHLER]
        self.assertGreater(len(kanonfehler), 5, texte(kanonfehler))


# --------------------------------------------------------------------------- Kommandozeile

class TestKommandozeile(unittest.TestCase):

    def _lauf(self, argv):
        puffer = io.StringIO()
        with redirect_stdout(puffer):
            code = vd.main(argv)
        return code, puffer.getvalue()

    def test_landkarte_laeuft_und_nennt_alle_dateien(self):
        code, ausgabe = self._lauf(["--landkarte"])
        self.assertEqual(code, 0)
        for eintrag in vd.LANDKARTE:
            self.assertIn(eintrag["datei"], ausgabe)

    def test_echtes_projekt_ist_in_ordnung(self):
        code, ausgabe = self._lauf(["--basis", PROJEKT])
        self.assertEqual(code, 0, ausgabe)
        self.assertIn("IN ORDNUNG", ausgabe)
        self.assertIn("kanon.json", ausgabe)

    def test_kurz_laesst_hinweise_weg(self):
        code, ausgabe = self._lauf(["--basis", PROJEKT, "--kurz"])
        self.assertEqual(code, 0, ausgabe)
        self.assertNotIn("HINWEIS (", ausgabe)

    def test_kaputtes_projekt_endet_mit_eins(self):
        with TempProjekt({}) as wurzel:
            code, ausgabe = self._lauf(["--basis", wurzel])
        self.assertEqual(code, 1)
        self.assertIn("NICHT IN ORDNUNG", ausgabe)

    def test_streng_macht_warnungen_zu_fehlern(self):
        dateien = {"kanon.json": mini_kanon(),
                   "preismodell.json": {"version": 1, "regelversion": "autohaus_regeln_v9",
                                        "stand": "2026-11-27"}}
        with TempProjekt(dateien) as wurzel:
            code_normal, _ = self._lauf(["--basis", wurzel])
            code_streng, ausgabe = self._lauf(["--basis", wurzel, "--streng"])
        # Der Minimalkanon erzeugt ohnehin Fehler; entscheidend ist die Warnung in der Liste.
        self.assertEqual(code_normal, 1)
        self.assertEqual(code_streng, 1)
        self.assertIn("autohaus_regeln_v9", ausgabe)

    def test_streng_kippt_ein_sonst_sauberes_projekt(self):
        """Echter Kanon plus eine Datei mit abweichender Regelversion: 0 Fehler, 1 Warnung.

        Normal ist das in Ordnung (Exit 0), mit --streng nicht (Exit 1). Damit ist belegt,
        dass --streng wirklich nur an den Warnungen haengt.
        """
        with open(os.path.join(PROJEKT, "daten", "kanon.json"), encoding="utf-8") as f:
            echter_kanon = json.load(f)
        dateien = {"kanon.json": echter_kanon,
                   "preismodell.json": {"version": 1, "regelversion": "autohaus_regeln_v9",
                                        "stand": "2026-11-27"}}
        with TempProjekt(dateien, vorschlaege={}) as wurzel:
            code_normal, ausgabe_normal = self._lauf(["--basis", wurzel])
            code_streng, ausgabe_streng = self._lauf(["--basis", wurzel, "--streng"])
        self.assertEqual(code_normal, 0, ausgabe_normal)
        self.assertIn("0 Fehler, 1 Warnungen", ausgabe_normal)
        self.assertEqual(code_streng, 1, ausgabe_streng)


# --------------------------------------------------------------------------- Landkarte

class TestLandkarte(unittest.TestCase):

    def test_jede_datei_steht_nur_einmal_in_der_landkarte(self):
        namen = [e["datei"] for e in vd.LANDKARTE]
        self.assertEqual(len(namen), len(set(namen)))

    def test_jeder_eintrag_hat_zweck_und_kapitel(self):
        for eintrag in vd.LANDKARTE:
            self.assertTrue(eintrag["zweck"].strip(), eintrag["datei"])
            self.assertTrue(eintrag["kapitel"].strip(), eintrag["datei"])
            self.assertIsInstance(eintrag["pflicht"], bool)

    def test_nur_der_kanon_ist_pflicht(self):
        pflicht = [e["datei"] for e in vd.LANDKARTE if e["pflicht"]]
        self.assertEqual(pflicht, ["kanon.json"])

    def test_alle_verweisfelder_zeigen_auf_eine_kanonliste(self):
        index = vd.kanon_index(vd.lade_kanon(PROJEKT))
        for feld, (liste, _streng, _erlaubt) in vd.REFERENZ_FELDER.items():
            self.assertIn(liste, index, f"Verweisfeld '{feld}' zeigt auf unbekannte Liste '{liste}'")


# --------------------------------------------------------------------------- Sprachstufe

class TestSprachstufe(unittest.TestCase):

    def test_stufe_ist_einstellbar(self):
        befunde = vd.pruefe_sprachpaare({"a": [{"name_de": "Motor"}]}, "x.json", stufe=vd.WARNUNG)
        self.assertEqual(stufen(befunde), [vd.WARNUNG])

    def test_inhaltsdatei_mit_luecke_ist_nur_warnung(self):
        dateien = {"kanon.json": mini_kanon(),
                   "betrieb.json": {"version": 1, "regelversion": "autohaus_regeln_v1",
                                    "stand": "2026-11-27", "liste": [{"id": "a", "name_de": "Eins"}]}}
        with TempProjekt(dateien) as wurzel:
            befunde, _, _, _ = vd.pruefe_ordner(wurzel)
        eigene = [b for b in befunde if b.datei == "betrieb.json" and "name_en" in b.text]
        self.assertEqual(stufen(eigene), [vd.WARNUNG], texte(eigene))

    def test_vorschlagsdatei_mit_luecke_ist_fehler(self):
        with TempProjekt({"kanon.json": mini_kanon()},
                         vorschlaege={"k3.json": {"orte": [{"id": "neuer_ort", "name_de": "Neu"}]}}) as wurzel:
            befunde, _, _, _ = vd.pruefe_ordner(wurzel)
        eigene = [b for b in befunde if b.datei == "kanon_vorschlaege/k3.json" and "name_en" in b.text]
        self.assertEqual(stufen(eigene), [vd.FEHLER], texte(eigene))

    def test_streng_macht_sprachluecke_zum_fehler(self):
        with open(os.path.join(PROJEKT, "daten", "kanon.json"), encoding="utf-8") as f:
            echter_kanon = json.load(f)
        dateien = {"kanon.json": echter_kanon,
                   "betrieb.json": {"version": 1, "regelversion": "autohaus_regeln_v1",
                                    "stand": "2026-11-27", "liste": [{"id": "a", "name_de": "Eins"}]}}
        with TempProjekt(dateien, vorschlaege={}) as wurzel:
            puffer = io.StringIO()
            with redirect_stdout(puffer):
                normal = vd.main(["--basis", wurzel])
                streng = vd.main(["--basis", wurzel, "--streng"])
        self.assertEqual((normal, streng), (0, 1), puffer.getvalue())


# --------------------------------------------------------------------------- Verdichtung

class TestVerdichtung(unittest.TestCase):

    def _viele(self, n):
        return [vd.Befund(vd.WARNUNG, "x.json", "fehlt", f"liste[{i}]") for i in range(n)]

    def test_viele_gleiche_werden_eine_zeile(self):
        ergebnis = vd.verdichte(self._viele(41))
        self.assertEqual(len(ergebnis), 1)
        self.assertIn("41 Stellen", ergebnis[0].text)
        self.assertEqual(ergebnis[0].pfad, "liste[*]")

    def test_zaehlung_bleibt_vollstaendig(self):
        ergebnis = vd.verdichte(self._viele(41) + [vd.Befund(vd.FEHLER, "y.json", "kaputt")])
        self.assertEqual(vd.zaehle(ergebnis, vd.WARNUNG), 41)
        self.assertEqual(vd.zaehle(ergebnis, vd.FEHLER), 1)

    def test_wenige_bleiben_einzeln(self):
        self.assertEqual(len(vd.verdichte(self._viele(3))), 3)

    def test_verschiedene_texte_werden_nicht_vermischt(self):
        befunde = self._viele(5) + [vd.Befund(vd.WARNUNG, "x.json", "anders", f"liste[{i}]")
                                    for i in range(5)]
        self.assertEqual(len(vd.verdichte(befunde)), 2)

    def test_alle_schaltet_verdichtung_ab(self):
        with TempProjekt({"kanon.json": mini_kanon(),
                          "betrieb.json": {"liste": [{"id": f"a{i}", "name_de": "x"} for i in range(6)]}}) as wurzel:
            puffer = io.StringIO()
            with redirect_stdout(puffer):
                vd.main(["--basis", wurzel, "--alle"])
            einzeln = puffer.getvalue()
            puffer = io.StringIO()
            with redirect_stdout(puffer):
                vd.main(["--basis", wurzel])
            verdichtet = puffer.getvalue()
        self.assertIn("liste[5]", einzeln)
        self.assertIn("6 Stellen", verdichtet)


# --------------------------------------------------------------------------- Vorschlagsschluessel

class TestVorschlagSchluessel(unittest.TestCase):

    def test_kennung_ist_fehler_mit_dateiname(self):
        befunde = vd.pruefe_vorschlag_schluessel({"kapitel": "U1", "kennung": "u1"}, "kanon_vorschlaege/u1.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])
        self.assertIn("kennung", befunde[0].text)
        self.assertIn("_kennung", befunde[0].text)

    def test_unterstrich_ist_kommentar(self):
        self.assertEqual(vd.pruefe_vorschlag_schluessel({"_kennung": "u1", "version": 1}, "v.json"), [])

    def test_erlaubte_liste_ist_in_ordnung(self):
        self.assertEqual(vd.pruefe_vorschlag_schluessel({"ereignisse": [], "orte": []}, "v.json"), [])

    def test_erlaubter_schluessel_ohne_liste_ist_fehler(self):
        befunde = vd.pruefe_vorschlag_schluessel({"ereignisse": {"id": "x"}}, "v.json")
        self.assertEqual(stufen(befunde), [vd.FEHLER])

    def test_im_ordner_wird_der_verursacher_genannt(self):
        with TempProjekt({"kanon.json": mini_kanon()},
                         vorschlaege={"u1.json": {"kennung": "u1", "ereignisse": []}}) as wurzel:
            befunde, _, _, _ = vd.pruefe_ordner(wurzel)
        self.assertTrue(any(b.datei == "kanon_vorschlaege/u1.json" and "'kennung'" in b.text
                            for b in befunde), texte(befunde))

    def test_echte_vorschlagsdateien_sind_sauber(self):
        ordner = os.path.join(PROJEKT, "daten", "kanon_vorschlaege")
        for name in sorted(os.listdir(ordner)):
            if name.endswith(".json"):
                with open(os.path.join(ordner, name), encoding="utf-8") as f:
                    daten = json.load(f)
                self.assertEqual(vd.pruefe_vorschlag_schluessel(daten, name), [], name)


# --------------------------------------------------------------------------- Godot-Graubox

def mini_hof() -> dict:
    return {"stellplatz_typen": {"standard": {"breite": 2.5, "laenge": 5.0}},
            "reihen": [{"id": "vorn", "typ": "standard", "anzahl": 2}],
            "werkstattplaetze": [{"id": "hebebuehne_1"}]}


def mini_graubox() -> dict:
    typ = {"laenge": 4.3, "breite": 1.8, "hoehe": 1.45, "radstand": 2.65, "spurweite": 1.55,
           "raddurchmesser": 0.64, "radbreite": 0.2, "hoehe_unterbau": 0.95, "bauform": "limousine"}
    return {"typen": {"kleinwagen": typ}, "lackfarben": {"rot": "#aa0000"},
            "zustand_optik": {"1": {"schmutz": 0.02}, "5": {"schmutz": 0.85}},
            "kaufmaennisch": {f: 1 for f in vd.GRAUBOX_KAUFMAENNISCH},
            "bestand": [{"id": "f01", "typ": "kleinwagen", "farbe": "rot", "platz": "vorn:0"}]}


def graubox_kanon() -> dict:
    k = mini_kanon()
    k["karosserieformen"] = [{"id": "limousine"}, {"id": "schraegheck"}]
    k["zustandsstufen"] = [{"id": "neuwertig", "stufe": 1}, {"id": "nicht_fahrbereit", "stufe": 5}]
    return k


class TestGraubox(unittest.TestCase):

    def test_saubere_graubox_ist_in_ordnung(self):
        befunde = vd.pruefe_graubox(mini_hof(), mini_graubox(), graubox_kanon())
        self.assertEqual(befunde, [], texte(befunde))

    def test_unbekannter_typ_und_farbe(self):
        g = mini_graubox()
        g["bestand"][0].update({"typ": "luftschiff", "farbe": "lila"})
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertEqual(stufen(befunde), [vd.FEHLER, vd.FEHLER], texte(befunde))

    def test_doppelt_belegter_platz(self):
        g = mini_graubox()
        g["bestand"].append(dict(g["bestand"][0], id="f02"))
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertTrue(any("doppelt" in b.text for b in befunde), texte(befunde))

    def test_platz_ausserhalb_der_reihe(self):
        g = mini_graubox()
        g["bestand"][0]["platz"] = "vorn:2"
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertTrue(any("0 bis 1" in b.text for b in befunde), texte(befunde))

    def test_falsche_platzform_und_werkstatt(self):
        g = mini_graubox()
        g["bestand"][0]["platz"] = "vorn"
        g["bestand"].append(dict(g["bestand"][0], id="f02", platz="werkstatt:grube_9"))
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        t = texte(befunde)
        self.assertIn("reihe:nummer", t)
        self.assertIn("grube_9", t)

    def test_zu_langes_und_zu_breites_fahrzeug(self):
        # Gleiche Toleranzen wie daten.gd: Laenge + 0,6 m, Breite - 0,10 m.
        g = mini_graubox()
        g["typen"]["kleinwagen"].update({"laenge": 5.61, "breite": 2.41, "radstand": 3.0})
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertEqual(len([b for b in befunde if b.stufe == vd.FEHLER]), 2, texte(befunde))

    def test_grenzwerte_passen_noch(self):
        g = mini_graubox()
        g["typen"]["kleinwagen"].update({"laenge": 5.6, "breite": 2.4})
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertEqual([b for b in befunde if b.stufe == vd.FEHLER], [], texte(befunde))

    def test_fehlendes_pflichtmass(self):
        g = mini_graubox()
        del g["typen"]["kleinwagen"]["radstand"]
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertTrue(any("radstand" in b.text and b.stufe == vd.FEHLER for b in befunde), texte(befunde))

    def test_fehlender_rechenwert_ist_warnung(self):
        g = mini_graubox()
        del g["kaufmaennisch"]["standzeit_risiko_tage"]
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertEqual(stufen(befunde), [vd.WARNUNG], texte(befunde))

    def test_mehrdeutige_standtage_und_zustand_ausser_skala(self):
        g = mini_graubox()
        g["bestand"][0].update({"standtage": 35, "zustand": 6})
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertEqual(stufen(befunde), [vd.FEHLER, vd.FEHLER], texte(befunde))
        self.assertIn("standzeit_markttage", texte(befunde))

    def test_echte_graubox_folgt_dem_kanon(self):
        wurzel = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        lies = lambda *p: json.load(open(os.path.join(wurzel, *p), encoding="utf-8"))  # noqa: E731
        # Wie pruefe_ordner: der Kanon samt kanon_vorschlaege (AP115: Segmente hinter dem Schalter fahrzeugvielfalt).
        befunde = vd.pruefe_graubox(lies("godot", "daten", "hof.json"),
                                    lies("godot", "daten", "fahrzeuge_graubox.json"), vd.lade_kanon(wurzel))
        self.assertEqual([b for b in befunde if b.stufe in (vd.FEHLER, vd.WARNUNG)], [], texte(befunde))

    def test_typ_ausserhalb_des_kanons_mit_vorschlag(self):
        g = mini_graubox()
        g["typen"]["suv"] = g["typen"].pop("kleinwagen")
        g["bestand"][0]["typ"] = "suv"
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertTrue(any("suv_gelaendewagen" in b.text for b in befunde), texte(befunde))

    def test_bauform_ausserhalb_des_kanons(self):
        g = mini_graubox()
        g["typen"]["kleinwagen"]["bauform"] = "fliessheck"
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertTrue(any("schraegheck" in b.text for b in befunde), texte(befunde))

    def test_umgekehrte_zustandsskala(self):
        g = mini_graubox()
        g["zustand_optik"] = {"1": {"schmutz": 0.85}, "5": {"schmutz": 0.02}}
        befunde = vd.pruefe_graubox(mini_hof(), g, graubox_kanon())
        self.assertTrue(any("umgekehrt" in b.text for b in befunde), texte(befunde))

    def test_echte_graubox_hat_keine_fehler(self):
        # Spiegeltest: daten.gd meldet fuer diese Dateien "Datenfehler=0" (README); Python auch.
        befunde, vorhanden = vd.pruefe_godot_daten(PROJEKT, vd.lade_kanon(PROJEKT))
        self.assertEqual(sorted(vorhanden), ["godot/fahrzeuge_graubox.json", "godot/hof.json"])
        self.assertEqual([b for b in befunde if b.stufe == vd.FEHLER], [], texte(befunde))

    def test_fehlender_godot_ordner_ist_nur_hinweis(self):
        with tempfile.TemporaryDirectory() as wurzel:
            befunde, vorhanden = vd.pruefe_godot_daten(wurzel, {})
        self.assertEqual(stufen(befunde), [vd.HINWEIS])
        self.assertEqual(vorhanden, [])

    def test_kaputtes_godot_json_ist_fehler(self):
        with tempfile.TemporaryDirectory() as wurzel:
            ordner = os.path.join(wurzel, "godot", "daten")
            os.makedirs(ordner)
            with open(os.path.join(ordner, "hof.json"), "w", encoding="utf-8") as f:
                f.write("{kaputt")
            befunde, vorhanden = vd.pruefe_godot_daten(wurzel, {})
        self.assertTrue(any(b.stufe == vd.FEHLER and b.datei == "godot/hof.json" for b in befunde),
                        texte(befunde))
        self.assertTrue(any(b.datei == "godot/fahrzeuge_graubox.json" and b.stufe == vd.HINWEIS
                            for b in befunde), texte(befunde))

    def test_landkarte_nennt_godot_dateien(self):
        puffer = io.StringIO()
        with redirect_stdout(puffer):
            vd.main(["--landkarte"])
        self.assertIn("fahrzeuge_graubox.json", puffer.getvalue())


class TestLandkarteNeu(unittest.TestCase):

    def test_unbekannte_datei_ist_nur_hinweis_kein_fehler(self):
        # Andere Kapitel legen parallel neue Dateien an (2026-11-28: ui_texte.json). Das darf die
        # Pruefung nicht rot machen; die Datei wird gemeldet und trotzdem vollstaendig geprueft.
        with TempProjekt({"kanon.json": mini_kanon(), "neu.json": {"liste": [{"id": "a"}]}}) as wurzel:
            befunde, vorhanden, _, _ = vd.pruefe_ordner(wurzel)
        eigene = [b for b in befunde if b.datei == "neu.json"]
        self.assertIn("neu.json", vorhanden)
        self.assertIn(vd.HINWEIS, stufen(eigene))
        self.assertNotIn(vd.FEHLER, stufen(eigene), texte(eigene))

    def test_jede_landkartendatei_steht_in_04a(self):
        pfad = os.path.join(PROJEKT, "docs", "kapitel", "04a-Datenformate.md")
        if not os.path.isfile(pfad):
            self.skipTest("04a-Datenformate.md fehlt")
        with open(pfad, encoding="utf-8") as f:
            text = f.read()
        for e in list(vd.LANDKARTE) + list(vd.GODOT_LANDKARTE):
            self.assertIn(e["datei"], text)


if __name__ == "__main__":
    unittest.main()
