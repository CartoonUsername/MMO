#!/usr/bin/env python3
"""Pflicht-Replays (M1, ap_replays_bots; Kapitel 04 Abschnitt 12.4).

Schreibt nach godot/tests/replays/ je eine Befehlsliste mit Seed, Konfiguration und Pruefwerten:
Kasse, Bestandsliste, Zahl der Ereignisse je ID und SHA-256 ueber das Protokoll. Dieselbe Liste
laeuft in Python (tools/test_replays.py) und Godot (godot/tests/test_replays.gd).

  erste_woche          ein Neuling in der ersten Woche: Prolog, Sichtpruefung, Inserate, ein Kauf, Gespraeche
  pleite_mit_vorwarnung  zu viel eingekauft: erst die Liquiditaetswarnung, dann die Zahlungsunfaehigkeit
  probefahrt_woche     getrennte Pruefstufen: Sichtpruefung, Probefahrt als Hausrunde und selbst gefahren,
                       Schaetzung nach der Probefahrt, Kurzzeitkennzeichen ohne HU, abgelehnte Probefahrten
  pruefauftraege       Technikpruefung, Vollcheck und Gutachten am Angebot: Kosten, Wartezeit ueber den Tageswechsel,
                       gehaltene Angebote, Kauf nach dem Gutachten, abgelehnte Auftraege
  ortsbesuche          Orte mit Spielwirkung: HU an der Pruefstelle (mit Nachpruefung), Aufbereitung in Walbek,
                       selbst nach Lindhafen zur Auktion gefahren
  weitere_orte         Werkstatt Kessel, Reifenhaus Jandt, Lackiererei Brauch, Kredit der Regionalbank ueber zwei
                       Marktmonate (Zinsen, Ablehnung, Tilgung, Abloesung)
  teilehof_spedition   Gebrauchtteile vom Teilehof Grasnick (haelt oder nicht), Abgabe an den Export am Speditionshof
  marktbeobachtung     Nordkranz und Lenkeit ueber zehn Spieltage: Marktbericht mit Index, Ursachen, Vergleichspreisen
  tagesuhr             Wegzeit als Kostenfaktor: Besichtigungen und Ortsbesuche verbrauchen den Arbeitstag, nach
                       Feierabend wird abgelehnt, am naechsten Morgen geht es weiter
  betrugs_bot          der Betrugs-Bot ueber 60 Spieltage: verschweigt und beschoenigt, verliert Ruf, zahlt
                       Rueckabwicklungen (Abnahme ak_m1_betrug)
  abende               drei Wochen mit Sonntag als Ruhetag; nach jedem Tag wird der Abendbericht mitgeprueft
  hundert_tage_bot     der Story-Bot ueber 100 Spieltage, mit Schnappschuss ab Spieltag 50 mitten in einem
                       Verkaufsgespraech (Speichern-Laden)

    python3 tools/erzeuge_replays.py            # schreiben
    python3 tools/erzeuge_replays.py --pruefe   # Exit 1, wenn die Dateien veraltet sind
"""
from __future__ import annotations

import argparse
import collections
import json
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import preissim as P  # noqa: E402
import spiel_ref as S  # noqa: E402

PROJEKT = os.path.dirname(HIER)
ZIEL = os.path.join(PROJEKT, "godot", "tests", "replays")
KERN_DATEN = os.path.join(PROJEKT, "godot", "daten", "kern")
SCHNAPPSCHUSS_MARKTTAG = 7 * 49  # Beginn von Spieltag 50


def _lade(name: str) -> dict:
    return json.load(open(os.path.join(KERN_DATEN, name + ".json"), encoding="utf-8"))


def pruefwerte(spiel: S.Spiel) -> dict:
    return {"markttag": spiel.markttag, "kasse_cent": spiel.kasse_cent,
            "bestand": sorted(p["id"] for p in spiel.bestand),
            "ereignisse_je_id": dict(sorted(collections.Counter(e["id"] for e in spiel.protokoll.ereignisse).items())),
            "pruefsumme": spiel.protokoll.pruefsumme()}


class Aufnahme:
    """Fuehrt Befehle aus und schreibt sie mit (wie spiele_bot.fuehre)."""

    def __init__(self, spiel: S.Spiel):
        self.spiel = spiel
        self.befehle: list[dict] = []

    def __call__(self, b: dict) -> dict:
        r = self.spiel.befehl(b)
        self.befehle.append({"markttag": self.spiel.markttag, "befehl": b, "ok": r["ok"]})
        return r

    def bis(self, markttag: int) -> None:
        while self.spiel.markttag < markttag:
            self.spiel.schritt()


def erste_woche(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-erste-woche"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V1), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):  # Prolog lesen
        tu(b)
    for p in list(s.bestand):
        tu({"art": "pruefen", "fahrzeug": p["id"]})
    for b in S.bot_nach_kauf(s):
        tu(b)
    for tag in range(7):
        if tag == 1:  # am zweiten Tag das guenstigste Angebot kaufen, das unter der Einkaufsgrenze liegt
            for b in S.bot_befehle(s)[:3]:
                tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        tu.bis((tag + 1) * s.faktor)
    return {"name": "erste_woche", "beschreibung": "Erste Woche nach dem Prolog: pruefen, inserieren, ein Kauf, "
            "Gespraeche mit den ersten Kunden.", "seed": seed, "konfig": S.SPIELMODUS_V1, "mit_geschichte": True,
            "markttage": s.markttag, "befehle": tu.befehle, "pruefwerte": pruefwerte(s)}


def pleite_mit_vorwarnung(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-pleite"
    konfig = dict(S.SPIELMODUS_V1, startkasse_cent=1_500_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    # Alles kaufen, was die Kasse hergibt, und nichts inserieren: die Fixkosten laufen weiter.
    for tag in range(40):
        for a in sorted(s.angebote, key=lambda x: x["forderung_cent"]):
            if a["forderung_cent"] <= s.kasse_cent:
                tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        tu.bis((tag + 1) * s.faktor)
        if s.pleite:
            break
    tu({"art": "pruefen", "fahrzeug": s.bestand[0]["id"]})  # nach der Pleite nimmt der Kern nichts mehr an
    tu.bis(s.markttag + s.faktor)
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert "zahlungsunfaehigkeit_eingetreten" in ids
    assert ids.index("liquiditaetswarnung") < ids.index("zahlungsunfaehigkeit_eingetreten"), "erst die Warnung"
    return {"name": "pleite_mit_vorwarnung", "beschreibung": "Zu viel Bestand ohne Verkauf: Liquiditaetswarnung, "
            "dann Zahlungsunfaehigkeit; danach werden Befehle abgelehnt.", "seed": seed, "konfig": konfig,
            "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle, "pruefwerte": pruefwerte(s)}


def probefahrt_woche(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-probefahrt"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V2), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    selbst = [["bremsen", "motor"], ["getriebe", "fahrwerk", "bremsen", "motor"], []]
    for tag in range(7):
        for i, a in enumerate(list(s.angebote)):
            tu({"art": "pruefen", "angebot": a["id"]})
            if i == 0:
                tu({"art": "probefahrt", "angebot": a["id"]})  # Hausrunde mit dem Verkaeufer
            else:
                tu({"art": "probefahrt", "angebot": a["id"], "selbst": selbst[(tag + i) % 3]})
            tu({"art": "probefahrt", "angebot": a["id"]})  # zweimal geht nicht
            tu({"art": "schaetzen", "angebot": a["id"], "wert_cent": a["marktwert_cent"]})
        if tag == 2:
            tu({"art": "probefahrt", "angebot": s.angebote[0]["id"], "selbst": ["kofferraum"]})  # unbekannt
        for b in S.bot_befehle(s)[:2]:
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        for b in S.bot_nach_kauf(s):
            tu(b)
        tu.bis((tag + 1) * s.faktor)
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert ids.count("probefahrt_durchgefuehrt") >= 12, ids.count("probefahrt_durchgefuehrt")
    return {"name": "probefahrt_woche", "beschreibung": "Probefahrt als Pruefstufe (Inhaberwunsch 2026-11-30): "
            "Sichtpruefung, Hausrunde, selbst gefahren, Schaetzung, abgelehnte Probefahrten.", "seed": seed,
            "konfig": S.SPIELMODUS_V2, "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": pruefwerte(s)}


def pruefauftraege(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-pruefauftraege"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V2), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    stufen = ["technikpruefung", "vollcheck", "gutachten"]
    for tag in range(8):
        for i, a in enumerate(list(s.angebote)):
            if a.get("pruefauftrag") or a.get("pruefstufen"):
                continue
            tu({"art": "pruefen", "angebot": a["id"]})
            stufe = stufen[(tag + i) % 3]
            tu({"art": "pruefauftrag", "angebot": a["id"], "stufe": stufe})
            tu({"art": "pruefauftrag", "angebot": a["id"], "stufe": "vollcheck"})  # laeuft schon
        if tag == 1:
            tu({"art": "pruefauftrag", "angebot": s.angebote[0]["id"], "stufe": "roentgen"})  # unbekannt
        tu.bis(tag * s.faktor + 4)  # mitten im Tag: Technik und Vollcheck sind fertig, das Gutachten nicht
        for a in list(s.angebote):
            if a.get("pruefstufen") and not a.get("pruefauftrag"):
                tu({"art": "schaetzen", "angebot": a["id"], "wert_cent": a["marktwert_cent"]})
                if "technikpruefung" in a["pruefstufen"] and "vollcheck" not in a["pruefstufen"]:
                    tu({"art": "pruefauftrag", "angebot": a["id"], "stufe": "vollcheck"})
                elif tag in (3, 6) and a["forderung_cent"] < s.kasse_cent - 1_000_000 and not s.hof_voll():
                    tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        for b in S.bot_nach_kauf(s):
            tu(b)
        tu.bis((tag + 1) * s.faktor)
    ids = [e["id"] for e in s.protokoll.ereignisse]
    for eid in ("technikpruefung_durchgefuehrt", "vollcheck_durchgefuehrt", "gutachten_erhalten"):
        assert eid in ids, eid
    return {"name": "pruefauftraege", "beschreibung": "Technikpruefung, Vollcheck und Gutachten am Angebot "
            "(Inhaberwunsch 2026-11-30): Kosten, Wartezeit, gehaltene Angebote, Kauf danach.", "seed": seed,
            "konfig": S.SPIELMODUS_V2, "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": pruefwerte(s)}


def ortsbesuche(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-ortsbesuche"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V2), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    umfaenge = ["basis", "standard", "premium"]
    for tag in range(21):
        for i, p in enumerate(sorted(s.bestand, key=lambda x: x["id"])):
            tu({"art": "hu_vorfuehren", "fahrzeug": p["id"]})  # nicht faellige werden abgelehnt
            if tag % 3 == 0 and not p.get("aufbereitung_auftrag"):
                tu({"art": "aufbereiten", "fahrzeug": p["id"], "umfang": umfaenge[(tag + i) % 3]})
                tu({"art": "reparieren", "fahrzeug": p["id"], "bauteil": "lack"})  # waehrend der Aufbereitung nicht
        if tag == 1:
            tu({"art": "aufbereiten", "fahrzeug": s.bestand[0]["id"], "umfang": "keine"})
            tu({"art": "hu_vorfuehren", "fahrzeug": "f999"})
        for a in list(s.angebote):  # Autos ohne HU kaufen, damit es etwas vorzufuehren gibt
            if not a["fahrzeug"]["hu_gueltig"] and a["forderung_cent"] < s.kasse_cent - 1_500_000 and not s.hof_voll():
                tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        tu.bis((tag + 1) * s.faktor)
    # selbst nach Lindhafen: die Auktion steht ab Kapitel 4 im Spiel; der Kern nimmt sie jederzeit an
    tu({"art": "auktion_betreten", "selbst_angereist": True})
    for los in s.auktion["lose"]:
        tu({"art": "auktion_bieten", "los": los["id"], "limit_cent": los["konkurrenz_cent"] + 50_000})
    tu.bis(s.markttag + s.faktor)
    ids = [e["id"] for e in s.protokoll.ereignisse]
    for eid in ("hu_vorgefuehrt", "aufbereitung_begonnen", "aufbereitung_abgeschlossen", "auktion_gewonnen"):
        assert eid in ids, eid
    return {"name": "ortsbesuche", "beschreibung": "Orte mit Spielwirkung (Inhaberwunsch 2026-11-30): HU, "
            "Aufbereitung, selbst zur Auktion gefahren.", "seed": seed, "konfig": S.SPIELMODUS_V2, "mit_geschichte": True,
            "markttage": s.markttag, "befehle": tu.befehle, "pruefwerte": pruefwerte(s)}


def weitere_orte(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-weitere-orte"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V2), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "kredit_aufnehmen", "betrag_cent": 99_000_000})  # weit ueber der Linie: abgelehnt
    tu({"art": "kredit_aufnehmen", "betrag_cent": 1_000_000})
    tu({"art": "kredit_tilgen", "betrag_cent": 100_000})
    for tag in range(9):
        for p in sorted(s.bestand, key=lambda x: x["id"]):
            for ort, cfg in S.FREMDWERKSTAETTEN.items():
                for bt in cfg["bauteile"]:
                    if p["fahrzeug"]["zustand"].get(bt, 2) > cfg["ziel"]:
                        tu({"art": "fremdreparatur", "fahrzeug": p["id"], "werkstatt": ort, "bauteil": bt})
        if tag == 1:
            tu({"art": "fremdreparatur", "fahrzeug": s.bestand[0]["id"], "werkstatt": "reifenhaus_jandt",
                "bauteil": "motor"})  # gibt es dort nicht
            tu({"art": "kredit_aufnehmen", "betrag_cent": 500_000})
        for a in list(s.angebote)[:1]:
            if a["forderung_cent"] < s.kasse_cent - 1_500_000 and not s.hof_voll():
                tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        tu.bis((tag + 1) * s.faktor)
    tu({"art": "kredit_tilgen", "betrag_cent": 400_000})
    tu.bis(s.markttag + 2 * s.faktor)
    tu({"art": "kredit_tilgen", "betrag_cent": 99_000_000})  # Rest samt aufgelaufener Zinsen: abgeloest
    tu({"art": "kredit_tilgen", "betrag_cent": 1})  # kein Kredit mehr
    ids = [e["id"] for e in s.protokoll.ereignisse]
    for eid in ("fremdwerkstatt_beauftragt", "kredit_abgelehnt", "kredit_gewaehrt", "kreditrate_gezahlt",
                "kredit_abgeloest"):
        assert eid in ids, eid
    return {"name": "weitere_orte", "beschreibung": "Fremdwerkstaetten und Kredit der Regionalbank "
            "(Inhaberwunsch 2026-11-30).", "seed": seed, "konfig": S.SPIELMODUS_V2, "mit_geschichte": True,
            "markttage": s.markttag, "befehle": tu.befehle, "pruefwerte": pruefwerte(s)}


def teilehof_spedition(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-teilehof"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V2), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for tag in range(10):
        for p in sorted(s.bestand, key=lambda x: x["id"]):
            for bt in S.GEBRAUCHTTEIL["bauteile"]:
                if p["fahrzeug"]["zustand"].get(bt, 2) >= 3:
                    tu({"art": "gebrauchtteil", "fahrzeug": p["id"], "bauteil": bt})
        if tag == 1:
            tu({"art": "gebrauchtteil", "fahrzeug": s.bestand[0]["id"], "bauteil": "lack"})  # gibt es dort nicht
        if tag == 6 and s.bestand:
            frei = [p for p in s.bestand if not s._blockiert(p)]
            if frei:
                tu({"art": "an_grosshandel", "fahrzeug": frei[-1]["id"]})
        for a in list(s.angebote)[:1]:
            if a["forderung_cent"] < s.kasse_cent - 1_500_000 and not s.hof_voll():
                tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        tu.bis((tag + 1) * s.faktor)
    tu({"art": "an_grosshandel", "fahrzeug": "f999"})
    ids = [e["id"] for e in s.protokoll.ereignisse]
    for eid in ("teil_bestellt", "fahrzeug_an_grosshandel_abgegeben"):
        assert eid in ids, eid
    return {"name": "teilehof_spedition", "beschreibung": "Gebrauchtteile und Export (Inhaberwunsch 2026-11-30).",
            "seed": seed, "konfig": S.SPIELMODUS_V2, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": pruefwerte(s)}


def marktbeobachtung(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-markt"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V2), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    preise = []
    for tag in range(10):
        for ort in S.MARKTORTE:
            r = tu({"art": "markt_beobachten", "ort": ort})
            preise.append([x["preis_cent"] for x in r["bericht"]] + [x["index_hundertstel"] for x in r["bericht"]])
        if tag == 2:
            tu({"art": "markt_beobachten", "ort": "mondbasis"})
        tu.bis((tag + 1) * s.faktor)
    # die Berichte selbst stehen nicht im Protokoll; ihre Zahlen werden mitgeprueft
    return {"name": "marktbeobachtung", "beschreibung": "Marktberichte bei Nordkranz und Lenkeit "
            "(Inhaberwunsch 2026-11-30).", "seed": seed, "konfig": S.SPIELMODUS_V2, "mit_geschichte": True,
            "markttage": s.markttag, "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), berichte=preise)}


def tagesuhr(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-tagesuhr"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V3), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for tag in range(6):
        for a in list(s.angebote):
            for art in ("pruefen", "probefahrt"):
                tu({"art": art, "angebot": a["id"]})
            tu({"art": "pruefauftrag", "angebot": a["id"], "stufe": "technikpruefung"})
        tu({"art": "markt_beobachten", "ort": "autohaus_lenkeit"})
        tu({"art": "zeit_vergeht", "minuten": 95 if tag % 2 else 330})  # durch die Region gefahren
        tu({"art": "hu_vorfuehren", "fahrzeug": s.bestand[0]["id"]})
        tu({"art": "pruefen", "fahrzeug": s.bestand[-1]["id"]})
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        tu.bis((tag + 1) * s.faktor)
    tu({"art": "zeit_vergeht", "minuten": 0})
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert "besichtigung_vereinbart" in ids
    assert any(not e["ok"] and e["befehl"]["art"] == "hu_vorfuehren" for e in tu.befehle), "Feierabend vor der HU"
    return {"name": "tagesuhr", "beschreibung": "Tagesuhr mit Wegzeit (Inhaberwunsch 2026-11-30).", "seed": seed,
            "konfig": S.SPIELMODUS_V3, "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": dict(pruefwerte(s), uhr_minuten=s.uhr_minuten)}


def betrugs_bot(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "bot-haendler-6"  # derselbe Seed wie in tools/bot_haendler.py: vier Taeuschungen, Rueckabwicklungen
    spiel, befehle = S.spiele_bot(seed, 7 * 60, modell, kanon, quests, drehbuch, vd, dict(S.SPIELMODUS_V3), taeuscht=True)
    ids = [e["id"] for e in spiel.protokoll.ereignisse]
    for eid in ("mangel_verschwiegen", "reputation_geaendert"):
        assert eid in ids, eid
    return {"name": "betrugs_bot", "beschreibung": "Der Betrugs-Bot ueber 60 Spieltage (Abnahme ak_m1_betrug).",
            "seed": seed, "konfig": S.SPIELMODUS_V3, "mit_geschichte": True, "markttage": 7 * 60,
            "befehle": [{k: e[k] for k in ("markttag", "befehl", "ok")} for e in befehle],
            "pruefwerte": dict(pruefwerte(spiel), ruf_kaeufer=spiel.ruf_kaeufer)}


def abende(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-abende"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V4), quests, vd)
    tu = Aufnahme(s)
    berichte = []

    def bis(markttag: int) -> None:
        while s.markttag < markttag:
            s.schritt()
            if s.markttag % s.faktor == 0:
                berichte.append(s.abendbericht(s.spieltag - 1))
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for tag in range(21):
        for b in S.bot_befehle(s)[:4]:
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        if (tag + 1) % 7 == 0:
            tu({"art": "markt_beobachten", "ort": "autohaus_lenkeit"})  # sonntags: Orte geschlossen
        bis((tag + 1) * s.faktor)
    assert any(not e["ok"] and e["befehl"]["art"] == "markt_beobachten" for e in tu.befehle), "Ruhetag"
    return {"name": "abende", "beschreibung": "Abendabschluss und Ruhetag (AP11, 2026-11-30).", "seed": seed,
            "konfig": S.SPIELMODUS_V4, "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": dict(pruefwerte(s), abendberichte=berichte)}


def diagnose(modell, kanon, quests, drehbuch, vd) -> dict:
    """Diagnose-Meisterschaft (AP17): jedes Angebot mit Sichtpruefung, Betrugsverdacht mit Papieren, Historie,
    Lackschicht und Fehlerspeicher nachgehen, ab zehn Besichtigungen die Kurzrunde; Kaeufe wie der Story-Bot."""
    seed = "replay-diagnose"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V5), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for tag in range(28):
        for a in list(s.angebote):
            if a.get("geprueft") or a not in s.angebote:
                continue
            if s.routine_frei("kurz"):
                tu({"art": "pruefroutine", "angebot": a["id"], "routine": "kurz"})
            else:
                tu({"art": "pruefen", "angebot": a["id"]})
            if a.get("hinweise") and not a.get("betrug_erkannt"):
                for schritt in ("papierpruefung", "historienabgleich", "lackschichtmessung", "fehlerspeicher"):
                    tu({"art": "pruefschritt", "angebot": a["id"], "schritt": schritt})
        for b in S.bot_befehle(s)[:4]:
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    arten = {e["befehl"]["art"] for e in tu.befehle if e["ok"]}
    assert {"pruefroutine", "pruefschritt"} <= arten, arten
    return {"name": "diagnose", "beschreibung": "Diagnose-Meisterschaft, Pruefschritte und Kurzrunde (AP17, "
            "2026-11-30).", "seed": seed, "konfig": S.SPIELMODUS_V5, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), diagnose=s.diagnose_ansicht())}


def zulassung_schrott(modell, kanon, quests, drehbuch, vd) -> dict:
    """Zulassungsstelle und Schrottplatz (AP18): rotes Kennzeichen, danach Probefahrten ohne HU kostenlos; das
    billigste Fahrzeug geht zum Schrottwert an den Schrottplatz; dazu eine Woche Story-Bot."""
    seed = "replay-zulassung"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V5), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "haendlerkennzeichen"})
    tu({"art": "haendlerkennzeichen"})  # zweites Mal: schon vorhanden
    billig = min(s.bestand, key=lambda p: s.grosshandel_gebot_cent(p["id"]))  # der Rostfall
    tu({"art": "verschrotten", "fahrzeug": billig["id"]})
    for tag in range(14):
        for a in list(s.angebote):
            if not a["fahrzeug"].get("hu_gueltig", True) and not a.get("probefahrt") \
                    and a["fahrzeug"]["einkaufsquelle"] not in S.OHNE_PROBEFAHRT:
                tu({"art": "probefahrt", "angebot": a["id"]})
        for b in S.bot_befehle(s)[:4]:
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    arten = [e["befehl"]["art"] for e in tu.befehle if e["ok"]]
    assert "verschrotten" in arten and arten.count("haendlerkennzeichen") == 1, arten
    return {"name": "zulassung_schrott", "beschreibung": "Rotes Kennzeichen und Schrottplatz (AP18, 2026-11-30).",
            "seed": seed, "konfig": S.SPIELMODUS_V5, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": pruefwerte(s)}


def spielfigur(modell, kanon, quests, drehbuch, vd) -> dict:
    """Spielfigur aus dem Charakter-Editor (AP20): Herkunft Verkauf (Ruf +5 wirkt auf die Verkaufschance), danach
    zwei Wochen Story-Bot."""
    seed = "replay-spielfigur"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V5), quests, vd)
    tu = Aufnahme(s)
    tu({"art": "spielfigur", "vorname": "Ada", "nachname": "Probe", "anrede": "keine",
        "aussehen": {"haut": 2, "haar": 4, "kleidung": 1}, "herkunft": "verkauf", "startauto": "kleinwagen",
        "lack": "dunkelblau"})
    tu({"art": "spielfigur", "vorname": "Zweiter", "nachname": "Versuch", "anrede": "frau",
        "aussehen": {"haut": 0, "haar": 0, "kleidung": 0}, "herkunft": "kaufmann", "startauto": "transporter"})
    # AP22: selbst zum Verkaeufer gefahren (die Welt hat 25 Minuten Fahrt gebucht), danach ohne Wegzeit ansehen
    tu({"art": "zeit_vergeht", "minuten": 25})
    tu({"art": "angebot_besuchen", "angebot": s.angebote[0]["id"], "wegzeit_minuten": 25})
    tu({"art": "angebot_besuchen", "angebot": s.angebote[0]["id"], "wegzeit_minuten": 25})  # schon besucht
    tu({"art": "pruefen", "angebot": s.angebote[0]["id"]})
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for tag in range(14):
        for b in S.bot_befehle(s)[:4]:
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    return {"name": "spielfigur", "beschreibung": "Charakter-Editor mit Herkunft Verkauf (AP20) und selbst zum Verkaeufer gefahren (AP22), 2026-11-30.",
            "seed": seed, "konfig": S.SPIELMODUS_V5, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), ruf_kaeufer=s.ruf_kaeufer)}


def ausbau(modell, kanon, quests, drehbuch, vd) -> dict:
    """Bau-Engine (AP26): erst der achte Platz und das Schild, dann die mittlere Reihe und die zweite Hebebuehne;
    Abgelehnte: Voraussetzung fehlt, dritte Baustelle. Dazu drei Wochen Story-Bot mit nur einer Hebebuehne."""
    seed = "replay-ausbau"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V6), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "ausbauen", "stufe": "achter_ausstellungsplatz"})
    tu({"art": "ausbauen", "stufe": "hofschild_strasse"})
    tu({"art": "ausbauen", "stufe": "buero_aktenablage"})        # dritte Baustelle: abgelehnt
    tu({"art": "ausbauen", "stufe": "werkstatt_halle"})          # Voraussetzung fehlt
    plan = ["reihe_bestand_mitte_west", "hebebuehne_zwei", "lichtmast_hofmitte"]
    for tag in range(21):
        for st in list(plan):
            if s.ausbau_status(st) == "moeglich":
                tu({"art": "ausbauen", "stufe": st})
                plan.remove(st)
        for b in S.bot_befehle(s)[:4]:
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    assert len(s.ausbau["fertig"]) >= 5, s.ausbau
    return {"name": "ausbau", "beschreibung": "Bau-Engine mit Ausbaustufen aus K10 (AP26, 2026-11-30).",
            "seed": seed, "konfig": S.SPIELMODUS_V6, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), ausbau=s.ausbau_ansicht())}


def immobilien(modell, kanon, quests, drehbuch, vd) -> dict:
    """Immobilien-Engine (AP28): Lagerplatz in Walbek kaufen, Halle in Lindhafen pachten, ueber ein Marktjahr
    Pacht, Grundsteuer und Bewertung; dann den Lagerplatz verpachten, die Pacht beenden und verkaufen."""
    seed = "replay-immobilien"
    konfig = dict(S.SPIELMODUS_V7, startkasse_cent=15_000_000)  # genug fuer einen Grundstueckskauf
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "kaufen"})
    tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "pachten"})   # gehoert schon uns
    tu({"art": "grundstueck", "grundstueck": "halle_lindhafen", "aktion": "pachten"})
    tu({"art": "grundstueck", "grundstueck": "bauluecke_grauthal", "aktion": "kaufen"})   # zu teuer
    for tag in range(50):
        if tag == 30:
            tu({"art": "grundstueck", "grundstueck": "halle_lindhafen", "aktion": "pacht_beenden"})
            tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "verpachten"})
        if tag == 49:
            tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "verkaufen"})
        for b in S.bot_befehle(s)[:4]:
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert "grundsteuer_gezahlt" in ids and "pacht_abgerechnet" in ids, "ein Marktjahr"
    return {"name": "immobilien", "beschreibung": "Grundstuecke kaufen, pachten, verpachten, verkaufen (AP28, "
            "2026-11-30).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), immobilien=s.immobilien_ansicht())}


def zweigbetriebe(modell, kanon, quests, drehbuch, vd) -> dict:
    """Zweigbetriebe (AP29): den Hof bis zur Glasfront des Schauraums ausbauen (K10-Voraussetzung), dann den
    Zweigbetrieb Grauthal bauen; nach der Eroeffnung zwei Autos hinstellen (eins selbst gefahren, eins per
    Ueberfuehrung), eins zurueckholen. Abgelehnte: Oberdorne vor Grauthal, Reparatur im Zweigbetrieb."""
    seed = "replay-zweig"
    konfig = dict(S.SPIELMODUS_V8, startkasse_cent=120_000_000)  # Schauraum und Zweigbetrieb muessen bezahlbar sein
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "zweigbetrieb", "standort": "zweigbetrieb_grauthal"})     # Voraussetzung fehlt
    plan = ["achter_ausstellungsplatz", "hofschild_strasse", "reihe_bestand_mitte_west", "reihe_bestand_mitte_ost",
            "schauraum_rohbau", "schauraum_glasfront"]
    tag, bewegt, seit = 0, [], None
    while True:
        for st in list(plan):
            if s.ausbau_status(st) == "moeglich":
                tu({"art": "ausbauen", "stufe": st})
                plan.remove(st)
        if not plan and s.zweig_status("zweigbetrieb_grauthal") == "moeglich":
            tu({"art": "zweigbetrieb", "standort": "zweigbetrieb_oberdorne"})  # Voraussetzung Grauthal fehlt
            tu({"art": "zweigbetrieb", "standort": "zweigbetrieb_grauthal"})
        offen = "zweigbetrieb_grauthal" in s.zweig["offen"]
        if offen and seit is None:
            seit = s.markttag
        if offen or s.zweig["im_bau"] and s.zweig["im_bau"][0]["rest_tage"] <= 20:
            for _ in range(2):  # erst ansehen, dann kaufen
                for b in S.bot_befehle(s):
                    tu(b)
            S.bot_gespraech(s, tu)
            for b in S.bot_nach_kauf(s):
                tu(b)
        if offen:
            frei = [p["id"] for p in sorted(s.bestand, key=lambda x: S._nummer(x["id"]))
                    if not p.get("standort") and not s._blockiert(p) and p["id"] not in bewegt]
            if frei and len(bewegt) < 3:
                selbst = len(bewegt) == 0
                if tu({"art": "ueberstellen", "fahrzeug": frei[0], "standort": "zweigbetrieb_grauthal",
                       "selbst": selbst})["ok"]:
                    bewegt.append(frei[0])
                    if len(bewegt) == 1:
                        tu({"art": "reparieren", "fahrzeug": frei[0], "bauteil": "bremsen"})  # nicht am Hof
                        tu({"art": "ueberstellen", "fahrzeug": frei[0], "standort": "zweigbetrieb_grauthal"})
            if len(bewegt) == 3 and not any(e["befehl"].get("standort") == "hof" for e in tu.befehle):
                p = s._suche(s.bestand, bewegt[1])
                if p is not None and p.get("standort") and not s._blockiert(p):
                    tu({"art": "ueberstellen", "fahrzeug": bewegt[1], "standort": "hof"})
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        tag += 1
        while s.markttag < tag * s.faktor:
            s.schritt()
        if offen and s.markttag >= seit + 28 * 6:
            break
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert "zweigbetrieb_eroeffnet" in ids and "zweigbetrieb_abgerechnet" in ids and "fahrzeug_ueberstellt" in ids
    return {"name": "zweigbetriebe", "beschreibung": "Zweigbetrieb Grauthal bauen, Autos ueberstellen (AP29, "
            "2026-11-30).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), zweig=s.zweig_ansicht())}


def mitarbeiter(modell, kanon, quests, drehbuch, vd) -> dict:
    """Mitarbeiter (AP30): zweite Hebebuehne und Waschplatz bauen, Mechaniker (erst ohne Arbeitsplatz abgelehnt),
    Verkaeufer, Aufbereiter (Jonas Wiegand) und Werkstattmeister einstellen; Aufbereitung im Haus, eine angeordnete
    Notloesung, das Gehalt des Aufbereiters unter das Band senken (er kuendigt), den Verkaeufer entlassen."""
    seed = "replay-mitarbeiter"
    konfig = dict(S.SPIELMODUS_V9, startkasse_cent=20_000_000)  # Loehne fuer vier Leute ueber drei Marktmonate
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "ausbauen", "stufe": "hebebuehne_zwei"})
    tu({"art": "ausbauen", "stufe": "waschplatz_befestigt"})
    tu({"art": "einstellen", "bewerber": "b1"})                      # noch nicht ausgeschrieben
    tu({"art": "ausschreiben", "rolle": "mechaniker"})
    tu({"art": "einstellen", "bewerber": "b1", "gehalt_eur": 1000})  # unter dem Wunsch
    tu({"art": "einstellen", "bewerber": "b1"})                      # Hebebuehne noch im Bau
    tu({"art": "ausschreiben", "rolle": "verkaeufer"})
    vk = s.personal["bewerber"][-1]["id"]
    tu({"art": "einstellen", "bewerber": vk})
    for tag in range(60):
        if tag == 2:
            tu({"art": "ausschreiben", "rolle": "mechaniker"})       # die erste Anzeige laeuft noch
        if tag == 5:  # die zweite Hebebuehne steht: neue Anzeige, den mit dem kleinsten Gehaltswunsch nehmen
            r = tu({"art": "ausschreiben", "rolle": "mechaniker"})
            if r["ok"]:
                x = min(s.personal["bewerber"], key=lambda x: (x["rolle"] != "mechaniker", x["wunsch_eur"]))
                tu({"art": "einstellen", "bewerber": x["id"]})
        if tag == 7:
            r = tu({"art": "ausschreiben", "rolle": "aufbereiter"})
            tu({"art": "einstellen", "bewerber": r["bewerber"][0]})      # Jonas Wiegand
        if tag == 12:
            tu({"art": "ausschreiben", "rolle": "werkstattmeister", "gehalt_eur": 4400})
            tu({"art": "einstellen", "bewerber": s.personal["bewerber"][0]["id"]})
        if tag == 19 and s.stellen("aufbereiter"):
            tu({"art": "gehalt_aendern", "mitarbeiter": s.stellen("aufbereiter")[0]["id"], "gehalt_eur": 2000})
        if tag == 24:
            for p in s.bestand:
                bt = next((b for b in s.modell["zustand"]["technikbauteile"] if p["fahrzeug"]["zustand"].get(b, 2) >= 3), None)
                if bt and not s._blockiert(p):
                    tu({"art": "reparieren", "fahrzeug": p["id"], "bauteil": bt, "qualitaet": "notloesung"})
                    break
        if tag == 45 and s.stellen("verkaeufer"):
            tu({"art": "kuendigen", "mitarbeiter": s.stellen("verkaeufer")[0]["id"]})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        if s.stellen("aufbereiter"):
            for p in sorted(s.bestand, key=lambda x: S._nummer(x["id"])):
                if p["fahrzeug"].get("aufbereitung", "keine") == "keine" and not s._blockiert(p):
                    if tu({"art": "aufbereiten", "fahrzeug": p["id"], "umfang": "standard", "im_haus": True})["ok"]:
                        break
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    fehlt = [eid for eid in ("lohn_gezahlt", "arbeitsvorgang_verbucht", "mitarbeiter_eingearbeitet", "mitarbeiter_fehler",
                             "mitarbeiterstimmung_geaendert", "aufgabe_zugewiesen", "aufbereitung_abgeschlossen",
                             "kundenwerkstatt_abgerechnet") if eid not in ids]
    assert not fehlt, fehlt
    von = {e["parameter"]["von"] for e in s.protokoll.ereignisse if e["id"] == "mitarbeiter_gekuendigt"}
    assert von == {"inhaber", "mitarbeiter"}, von
    return {"name": "mitarbeiter", "beschreibung": "Mitarbeiter einstellen, Lohn, Lernen, Stimmung, Kuendigung (AP30, "
            "2026-11-30).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), personal=s.personal_ansicht())}


def verkaufsplus(modell, kanon, quests, drehbuch, vd) -> dict:
    """Bank und Zusatzprodukte (AP31): Garantie, Zulassung und Winterraeder anbieten, Bankpartner erst nach fuenf
    Verkaeufen (vorher abgelehnt), dann Finanzierung und Leasing; nach 30 Tagen die Zulassung wieder herausnehmen."""
    seed = "replay-verkaufsplus"
    s = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V10), quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for produkt in S.PRODUKTE:
        tu({"art": "zusatzprodukt", "produkt": produkt, "an": True})
    tu({"art": "zusatzprodukt", "produkt": "garantie", "an": True})   # schon an
    tu({"art": "bankpartner"})                                        # noch zu wenig Umsatz
    for tag in range(40):
        if not s.verkaufsplus["bank"] and len(s.verkauft) >= S.BANK["mindest_verkaeufe"] and not s.ist_ruhetag():
            tu({"art": "bankpartner"})
        if tag == 30:
            tu({"art": "zusatzprodukt", "produkt": "zulassung", "an": False})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    fehlt = [e for e in ("bankpartner_vereinbart", "finanzierung_vermittelt", "leasing_vermittelt", "zusatzprodukt_verkauft")
             if e not in ids]
    assert not fehlt, fehlt
    produkte = {e["parameter"]["produkt"] for e in s.protokoll.ereignisse if e["id"] == "zusatzprodukt_verkauft"}
    assert produkte == set(S.PRODUKTE), produkte
    return {"name": "verkaufsplus", "beschreibung": "Bankpartner, Finanzierung, Leasing und Zusatzprodukte (AP31, "
            "2026-11-30).", "seed": seed, "konfig": S.SPIELMODUS_V10, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), verkaufsplus=s.verkaufsplus_ansicht())}


def inserate(modell, kanon, quests, drehbuch, vd) -> dict:
    """Inserate und Werbung (AP32): der Bot gestaltet das Referenzinserat; ein Auto bleibt eine Woche nur auf dem Hof
    ohne Fotos, eins bekommt Handyfotos und das Anzeigenblatt; Profi ohne Fotoplatz abgelehnt, dann Fotoplatz gebaut;
    Werbung Stufe 2 fuer zwei Marktmonate, dann Stufe 1."""
    seed = "replay-inserate"
    konfig = dict(S.SPIELMODUS_V11, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "werbung", "stufe": 2})
    tu({"art": "werbung", "stufe": 2})                                 # unveraendert
    for st in ("aufbereitungsplatz_halle", "waschplatz_befestigt"):
        tu({"art": "ausbauen", "stufe": st})
    langsam, handy, profi = None, None, None
    for tag in range(40):
        if tag == 8:
            tu({"art": "werbung", "stufe": 1})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        neu = [p for p in s.bestand if p["fahrzeug"]["fotos"] == 0]
        if neu and langsam is None and tag >= 2:
            langsam = neu[0]["id"]
        if langsam and tag == 9:
            tu({"art": "inserat_gestalten", "fahrzeug": langsam, "kanaele": ["hof", "onlineboerse"], "fotos": "sorgfaeltig",
                "beschreibung": True})
        if handy is None and len(neu) > 1:
            handy = neu[1]["id"]
            tu({"art": "inserat_gestalten", "fahrzeug": handy, "kanaele": ["hof", "anzeigenblatt", "onlineboerse"],
                "fotos": "handy", "beschreibung": False})
            tu({"art": "inserat_gestalten", "fahrzeug": handy, "kanaele": ["onlineboerse"], "fotos": "handy"})  # ohne Hof
        for b in S.bot_nach_kauf(s):
            if b["art"] == "inserat_gestalten" and b["fahrzeug"] in (langsam, handy):
                continue
            tu(b)
        if "fotoplatz" in s.ausbau["fertig"] and profi is None:
            kandidat = next((p for p in s.bestand if s.fotostufe(p) == "sorgfaeltig"), None)
            if kandidat:
                profi = kandidat["id"]
                tu({"art": "inserat_gestalten", "fahrzeug": profi, "kanaele": ["hof", "onlineboerse"], "fotos": "profi",
                    "beschreibung": True})
        elif profi is None and tag == 3:
            kandidat = next((p for p in s.bestand if "geerbt" not in p), None)
            if kandidat:
                tu({"art": "inserat_gestalten", "fahrzeug": kandidat["id"], "fotos": "profi"})  # noch kein Fotoplatz
        if "aufbereitungsplatz_halle" in s.ausbau["fertig"] and s.ausbau_status("fotoplatz") == "moeglich":
            tu({"art": "ausbauen", "stufe": "fotoplatz"})
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    fehlt = [e for e in ("inserat_gestaltet", "fotos_erstellt", "werbung_abgerechnet", "inseratsgebuehren_gezahlt")
             if e not in ids]
    assert not fehlt, fehlt
    return {"name": "inserate", "beschreibung": "Inserate gestalten, Gebuehren, Werbung (AP32, 2026-11-30).",
            "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), inserate=s.inserate_ansicht())}


def einkauf(modell, kanon, quests, drehbuch, vd) -> dict:
    """Einkaeufer und Paketkauf (AP33): ungueltiger Auftrag abgelehnt, dann Kleinwagen und Kompakte bis 9.000 EUR und
    180.000 km; Einkaeufer einstellen; das erste Paket bei vollem Hof abgelehnt, nach dem Pachten des Lagerplatzes ein
    spaeteres gekauft; nach 30 Tagen den Auftrag aufheben."""
    seed = "replay-einkauf"
    konfig = dict(S.SPIELMODUS_V12, startkasse_cent=20_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "einkaufsauftrag", "segmente": ["kleinwagen"], "max_preis_eur": 0, "max_km": 100000})  # ungueltig
    tu({"art": "einkaufsauftrag", "segmente": ["kleinwagen", "kompaktklasse"], "max_preis_eur": 9000, "max_km": 180000})
    r = tu({"art": "ausschreiben", "rolle": "einkaeufer"})
    tu({"art": "einstellen", "bewerber": r["bewerber"][0]})
    gekauft, versucht = False, set()
    for tag in range(36):
        if tag == 9:  # Platz fuer ein Paket: der Lagerplatz am Hafenbecken bringt 20 Abstellplaetze
            tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "pachten"})
        if s.einkauf["pakete"] and not gekauft and s.einkauf["pakete"][-1]["id"] not in versucht and not s.ist_ruhetag():
            versucht.add(s.einkauf["pakete"][-1]["id"])
            gekauft = tu({"art": "paket_kaufen", "paket": s.einkauf["pakete"][-1]["id"]})["ok"]
        if tag == 30:
            tu({"art": "einkaufsauftrag", "aus": True})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    fehlt = [e for e in ("paket_angeboten", "paket_gekauft", "einkaufsauftrag_erteilt") if e not in ids]
    assert not fehlt, fehlt
    ankauf = [e for e in s.protokoll.ereignisse if e["id"] == "arbeitsvorgang_verbucht" and e["parameter"]["vorgang"] == "ankauf"]
    assert ankauf, "der Einkaeufer hat nichts gekauft"
    return {"name": "einkauf", "beschreibung": "Einkaeufer mit Auftrag und Paket der Leasinggesellschaft (AP33, "
            "2026-11-30).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), einkauf=s.einkauf_ansicht())}


def kundenwerkstatt(modell, kanon, quests, drehbuch, vd) -> dict:
    """Kundenwerkstatt (AP34): erst allein jeden Auftrag annehmen (einige werden zu spaet fertig), dann zweite
    Hebebuehne und Mechaniker, spaeter Werkstattmeister; ab dann nur annehmen, was in die Kapazitaet passt."""
    seed = "replay-kundenwerkstatt"
    konfig = dict(S.SPIELMODUS_V13, startkasse_cent=20_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "ausbauen", "stufe": "hebebuehne_zwei"})
    tu({"art": "kundenauftrag", "auftrag": "c999"})                    # gibt es nicht
    for tag in range(36):
        if tag == 5:
            r = tu({"art": "ausschreiben", "rolle": "mechaniker"})
            tu({"art": "einstellen", "bewerber": r["bewerber"][0]})
        if tag == 12:
            r = tu({"art": "ausschreiben", "rolle": "werkstattmeister"})
            tu({"art": "einstellen", "bewerber": r["bewerber"][0]})
        if not s.ist_ruhetag():
            kapazitaet = 1 + len(s.stellen("mechaniker"))
            for x in list(s.kundenwerkstatt["anfragen"]):
                annehmen = tag < 5 or len(s.kundenwerkstatt["laufend"]) < kapazitaet
                tu({"art": "kundenauftrag", "auftrag": x["id"], "annehmen": annehmen})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    fehlt = [e for e in ("kundenauftrag_angefragt", "kundenauftrag_angenommen", "kundenauftrag_abgelehnt",
                         "kundenauftrag_abgeschlossen") if e not in ids]
    assert not fehlt, fehlt
    return {"name": "kundenwerkstatt", "beschreibung": "Kundenauftraege annehmen, Kapazitaet, Verspaetung (AP34, "
            "2026-11-30).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), kundenwerkstatt=s.kundenwerkstatt_ansicht())}


def rang(modell, kanon, quests, drehbuch, vd) -> dict:
    """Haendlerrang (AP35): als Hinterhof keine Festanstellung, kein Leasingpaket, kein Zweigbetrieb; den Lagerplatz
    pachten (Stellplaetze), verkaufen bis zum Aufstieg zum Kleinhaendler, dann den Mechaniker einstellen."""
    seed = "replay-rang"
    konfig = dict(S.SPIELMODUS_V14, startkasse_cent=6_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "ausschreiben", "rolle": "mechaniker"})               # erst ab Kleinhaendler
    tu({"art": "zweigbetrieb", "standort": "zweigbetrieb_grauthal"})  # erst ab Spezialist
    tu({"art": "ausbauen", "stufe": "hebebuehne_zwei"})
    eingestellt = False
    for tag in range(45):
        if tag == 3:
            tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "pachten"})
        if tag == 8 and s.einkauf["pakete"]:
            tu({"art": "paket_kaufen", "paket": s.einkauf["pakete"][-1]["id"]})  # erst ab Kleinhaendler
        if s.konfig["haendlerrang"] != "hinterhof" and not eingestellt and not s.ist_ruhetag():
            r = tu({"art": "ausschreiben", "rolle": "mechaniker"})
            eingestellt = r["ok"] and tu({"art": "einstellen", "bewerber": r["bewerber"][0]})["ok"]
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    assert "haendlerrang_erreicht" in [e["id"] for e in s.protokoll.ereignisse], s.rang_ansicht()
    assert eingestellt
    return {"name": "rang", "beschreibung": "Aufstieg vom Hinterhof zum Kleinhaendler mit Freischaltungen (AP35, "
            "2026-11-30).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), rang=s.rang_ansicht())}


def marke(modell, kanon, quests, drehbuch, vd) -> dict:
    """Markenvertrag (AP36, ohne Rangsperre gespielt): zu frueh abgelehnt (zu wenig Verkaeufe der Marke), dann mit der
    meistverkauften Marke Vertragspartner; jeden Marktmonat zwei Neuwagen aus dem Kontingent, verkaufen wie Gebrauchte;
    Quartalsabrechnung mit Bonus oder Abmahnung."""
    seed = "replay-marke"
    konfig = dict(S.SPIELMODUS_V15, startkasse_cent=30_000_000, rangaufstieg=False)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "markenvertrag", "marke": "nirako"})                   # noch keine zehn Verkaeufe
    tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "pachten"})
    for tag in range(70):
        verkauft = s.marke["verkauft_je_marke"]
        if not s.marke["vertrag"] and verkauft and max(verkauft.values()) >= 10 and not s.ist_ruhetag():
            beste = sorted(verkauft, key=lambda m: (-verkauft[m], m))[0]
            tu({"art": "markenvertrag", "marke": beste})
        if s.marke["vertrag"] and not s.ist_ruhetag():
            for x in list(s.marke["kontingent"])[:2]:
                tu({"art": "neuwagen_kaufen", "auto": x["id"]})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    fehlt = [e for e in ("markenvertrag_geschlossen", "neuwagen_zugeteilt", "neuwagen_uebernommen", "markengebuehr_gezahlt")
             if e not in ids]
    assert not fehlt, fehlt
    assert "markenbonus_abgerechnet" in ids or "markenziel_verfehlt" in ids, "eine Quartalsabrechnung"
    return {"name": "marke", "beschreibung": "Markenvertrag mit Neuwagen-Kontingent und Quartalsziel (AP36, "
            "2026-11-30).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), marke=s.marke_ansicht())}


def saison(modell, kanon, quests, drehbuch, vd) -> dict:
    """Saison und Marktwellen (AP37): ein Auto im Oktober einlagern, zu frueh auslagern und aus dem Lager inserieren
    (beides abgelehnt), nach der Mindestdauer auslagern; Meldungen zu Marktursachen ueber 60 Spieltage."""
    seed = "replay-saison"
    konfig = dict(S.SPIELMODUS_V16, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    lager = None
    for tag in range(60):
        if lager is None and tag >= 3:
            p = next((p for p in s.bestand if "geerbt" not in p and not s._blockiert(p)), None)
            if p is not None and tu({"art": "einlagern", "fahrzeug": p["id"]})["ok"]:
                lager = p["id"]
                tu({"art": "auslagern", "fahrzeug": lager})                                       # zu frueh
                tu({"art": "inserieren", "fahrzeug": lager, "preis_cent": 1_000_000})            # nicht aus dem Lager
        if lager and tag == 40 and not s.ist_ruhetag():
            tu({"art": "auslagern", "fahrzeug": lager})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    fehlt = [e for e in ("fahrzeug_eingelagert", "fahrzeug_ausgelagert", "lagerkosten_verbucht", "marktlage_geaendert")
             if e not in ids]
    assert not fehlt, fehlt
    return {"name": "saison", "beschreibung": "Winterlager und Meldungen zu Marktwellen (AP37, 2026-11-30).",
            "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), kalender=s.marktkalender())}


def rivalen(modell, kanon, quests, drehbuch, vd) -> dict:
    """Rivalen-Autohaeuser (AP38): 70 Spieltage Story-Bot; Rivalen kaufen montags Schnaeppchen weg, reagieren mit
    Preisaktionen auf gute Verkaeufe; das erste Ankaufangebot fuer einen Langsteher annehmen, das zweite ablehnen."""
    seed = "replay-rivalen"
    konfig = dict(S.SPIELMODUS_V17, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    entschieden = 0
    for tag in range(70):
        for x in list(s.rivalen["angebote"]):
            if not s.ist_ruhetag() and entschieden < 2:
                tu({"art": "rivalenangebot", "angebot": x["id"], "annehmen": entschieden == 0})
                entschieden += 1
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    anlaesse = {e["parameter"]["anlass"] for e in s.protokoll.ereignisse if e["id"] == "rivale_aufgetreten"}
    assert {"weggekauft", "preisaktion"} <= anlaesse, anlaesse
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert "rivalenankauf_angenommen" in ids and "rivalenangebot_abgelehnt" in ids
    return {"name": "rivalen", "beschreibung": "Rivalen kaufen weg, Preisaktionen, Ankaufangebote (AP38, 2026-11-30).",
            "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), rivalen=s.rivalen_ansicht())}


def betrug(modell, kanon, quests, drehbuch, vd) -> dict:
    """Betrugsmuster (AP39): 60 Spieltage Story-Bot. Vor dem Bot: das erste Scheinangebot ohne Besichtigung kaufen
    (Vorkasse weg), das erste Angebot mit gefaelschten Papieren blind kaufen (die Polizei kommt spaeter), beim
    Wasserschaden Teppich und Reserveradmulde pruefen, beim Strohmann nachfragen, beim zweiten Scheinangebot die
    Anzeige lesen."""
    seed = "replay-betrug"
    konfig = dict(S.SPIELMODUS_V18, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    erledigt: dict[str, int] = {}
    for tag in range(60):
        if not s.ist_ruhetag():
            for a in sorted(list(s.angebote), key=lambda x: S._nummer(x["id"])):
                m = a.get("betrug")
                if m is None or a not in s.angebote or a.get("geprueft"):
                    continue
                n = erledigt.get(m, 0)
                if m == "fake_inserat_vorkasse" and n == 0:
                    tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
                elif m == "fake_inserat_vorkasse" and n == 1:
                    tu({"art": "pruefschritt", "angebot": a["id"], "schritt": "inserat_lesen"})
                elif m == "papiere_gefaelscht" and n == 0 and not s.hof_voll():
                    tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})
                elif m == "wasserschaden" and n < 2:
                    tu({"art": "pruefschritt", "angebot": a["id"], "schritt": "innenraum_oeffnen"})
                elif m == "strohmann_haendler" and n < 2:
                    tu({"art": "pruefschritt", "angebot": a["id"], "schritt": "nachfrage_telefon"})
                else:
                    continue
                erledigt[m] = n + 1
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert "vorkasse_verloren" in ids and "fake_inserat_erkannt" in ids, erledigt
    assert any(e["id"] == "papiere_gefaelscht_entdeckt" and not e["parameter"]["vor_kauf"]
               for e in s.protokoll.ereignisse), erledigt
    assert "wasserschaden_entdeckt" in ids and "angebot_angefragt" in ids, erledigt
    return {"name": "betrug", "beschreibung": "Vier Betrugsmuster aus K9: Vorkasse, Papiere, Wasserschaden, Strohmann "
            "(AP39, 2026-12-01).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), betrug_folgen=s.betrug_folgen,
                                                      erfolge=s.erfolge_ansicht(_lade("erfolge")))}


def rekorde(modell, kanon, quests, drehbuch, vd) -> dict:
    """Bestleistungen und Serien (AUT-7): dieselben Befehle wie das Betrugs-Replay, geprueft wird rekorde_ansicht."""
    r = betrug(modell, kanon, quests, drehbuch, vd)
    s = S.Spiel(r["seed"], modell, kanon, dict(r["konfig"]), quests, vd)
    i = 0
    while s.markttag < r["markttage"]:
        while i < len(r["befehle"]) and r["befehle"][i]["markttag"] == s.markttag:
            s.befehl(r["befehle"][i]["befehl"])
            i += 1
        s.schritt()
    assert s.protokoll.pruefsumme() == r["pruefwerte"]["pruefsumme"], "Nachspielen weicht ab"
    a = s.rekorde_ansicht(_lade("erfolge"))
    assert any(b["wert"] is not None for b in a["bestleistungen"]) and any(x["beste"] > 0 for x in a["serien"])
    return {"name": "rekorde", "beschreibung": "Bestleistungen und Serien aus K3 nach dem Betrugs-Replay (AUT-7, "
            "2026-12-01).", "seed": r["seed"], "konfig": r["konfig"], "mit_geschichte": True,
            "markttage": r["markttage"], "befehle": r["befehle"],
            "pruefwerte": dict(pruefwerte(s), rekorde=a)}


def nebenquests(modell, kanon, quests, drehbuch, vd) -> dict:
    """Nebenquests (AP41): 120 Spieltage Story-Bot mit Betrugsmustern. Jedes Angebot wird angenommen, ausser dem
    zweiten (abgelehnt); sobald alle Schritte ohne Entscheidung erfuellt sind, waehlt der Spieler die erste Option."""
    seed = "replay-nebenquests"
    konfig = dict(S.SPIELMODUS_V20, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    gesehen = 0
    for tag in range(120):
        if not s.ist_ruhetag():
            for qid, z in list(s.nebenquests.items()):
                if z["status"] == "angeboten":
                    gesehen += 1
                    tu({"art": "nebenquest", "auftrag": qid, "annehmen": gesehen != 2})
                elif z["status"] == "angenommen":
                    q = next(x for x in quests["nebenquests"] if x["id"] == qid)
                    offen = [st for st in q["schritte"] if st["id"] not in z["schritte"]
                             and st["trigger"].get("ereignis") != "quest_entscheidung_getroffen"]
                    if not offen:
                        for e in q["entscheidungen"]:
                            if f"{qid}.{e['id']}" not in s.entscheidungen:
                                tu({"art": "entscheiden", "auftrag": qid, "entscheidung": e["id"],
                                    "wahl": e["optionen"][0]["id"]})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    status = {z["status"] for z in s.nebenquests.values()}
    assert {"erfuellt", "abgelehnt"} <= status, s.nebenquests
    return {"name": "nebenquests", "beschreibung": "Nebenquests aus K4: anbieten, annehmen, ablehnen, Schritte, "
            "Entscheidung, Abschluss (AP41, 2026-12-01).", "seed": seed, "konfig": konfig, "mit_geschichte": True,
            "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": dict(pruefwerte(s), nebenquests=s.nebenquests_ansicht())}


def nebenquest_ereignisse(modell, kanon, quests, drehbuch, vd) -> dict:
    """Ereignisse fuer Nebenquests (AP53): 90 Spieltage Story-Bot mit Auktionen im aktuellen Spielmodus. Jedes
    Angebot wird angenommen und mit der ersten Option entschieden, sobald die uebrigen Schritte erfuellt sind."""
    seed = "replay-nq-ereignisse"
    konfig = dict(S.SPIELMODUS_V23, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for tag in range(90):
        if not s.ist_ruhetag():
            for qid, z in list(s.nebenquests.items()):
                if z["status"] == "angeboten":
                    tu({"art": "nebenquest", "auftrag": qid, "annehmen": True})
                elif z["status"] == "angenommen":
                    q = next(x for x in quests["nebenquests"] if x["id"] == qid)
                    offen = [st for st in q["schritte"] if st["id"] not in z["schritte"]
                             and st["trigger"].get("ereignis") != "quest_entscheidung_getroffen"]
                    if any(st["trigger"].get("ereignis") == "wertschaetzung_abgegeben" for st in offen) and s.angebote:
                        a = s.angebote[0]  # der Spieler schaetzt das erste Angebot auf die Forderung
                        tu({"art": "schaetzen", "angebot": a["id"], "wert_cent": a["forderung_cent"]})
                    if not offen:
                        for e in q["entscheidungen"]:
                            if f"{qid}.{e['id']}" not in s.entscheidungen:
                                tu({"art": "entscheiden", "auftrag": qid, "entscheidung": e["id"],
                                    "wahl": e["optionen"][0]["id"]})
        S.bot_auktion(s, tu)
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = {e["id"] for e in s.protokoll.ereignisse}
    assert {"monatsabschluss_erstellt", "auktionsgebot_abgegeben", "werkstattauftrag_begonnen",
            "liquiditaet_aktualisiert", "bestand_bewertet"} <= ids, ids
    neu = set(quests["nebenquests_spielbar_ereignisse"])
    assert any(s.nebenquests.get(q, {}).get("status") == "erfuellt" for q in neu), s.nebenquests
    return {"name": "nebenquest_ereignisse", "beschreibung": "Ereignisse fuer weitere Nebenquests: Liquiditaet, "
            "Bestand, Monatsabschluss, Auktionsgebot, Werkstattbeginn (AP53, 2026-12-01).", "seed": seed,
            "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": dict(pruefwerte(s), nebenquests=s.nebenquests_ansicht())}


def mangelhinweise(modell, kanon, quests, drehbuch, vd) -> dict:
    """Mangelarten mit eigenen Hinweisen (AP54): 30 Spieltage Story-Bot mit Diagnose im aktuellen Spielmodus; der
    Spieler prueft jedes Angebot zusaetzlich mit Probefahrt und Fehlerspeicher. Geprueft werden die gefundenen
    Mangelhinweise je Angebot und die Ereignisse mangel_entdeckt."""
    seed = "replay-mangelhinweise"
    konfig = dict(S.SPIELMODUS_V24, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    stand = {}
    for tag in range(30):
        for a in list(s.angebote):
            if a["geprueft"] and not a.get("probefahrt"):
                tu({"art": "probefahrt", "angebot": a["id"]})
            if a["geprueft"] and "fehlerspeicher" not in a.get("schritte", []):
                tu({"art": "pruefschritt", "angebot": a["id"], "schritt": "fehlerspeicher"})
        for _ in range(3):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        for a in s.angebote:
            if a.get("mangelhinweise"):
                stand[a["id"]] = {"arten": [m["id"] for m in s.mangelarten(a)], "gefunden": list(a["mangelhinweise"])}
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    durch = {e["parameter"]["entdeckt_durch"] for e in s.protokoll.ereignisse if e["id"] == "mangel_entdeckt"}
    assert len(durch) >= 3, durch
    return {"name": "mangelhinweise", "beschreibung": "Mangelarten aus K9 mit eigenen Hinweisen je Pruefschritt "
            "(AP54, 2026-12-01).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), mangelhinweise=dict(sorted(stand.items())))}


def sammlungen(modell, kanon, quests, drehbuch, vd) -> dict:
    """Sammlungen (AP55): 80 Spieltage Story-Bot im Spielmodus V25 (vor AP115); jeder Verkauf fuellt sein Feld in den
    Alben Antriebsarten, Marken, Segmente und Baujahrzehnte. Geprueft: Alben und Erfolgsbuch."""
    seed = "replay-sammlungen"
    konfig = dict(S.SPIELMODUS_V25, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    for tag in range(80):
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    ids = [e["id"] for e in s.protokoll.ereignisse]
    assert "albumfeld_gefuellt" in ids and "albumset_abgeschlossen" in ids, ids.count("albumfeld_gefuellt")
    return {"name": "sammlungen", "beschreibung": "Alben aus K3, beim Verkauf gefuellt (AP55, 2026-12-01).",
            "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": dict(pruefwerte(s), sammlungen=s.sammlungen_ansicht(),
                               erfolge=s.erfolge_ansicht(_lade("erfolge")))}


NEUE_SEGMENTE = ("supersportler", "hypercar", "luxuslimousine", "pickup", "grossraumvan")


def fahrzeugvielfalt(modell, kanon, quests, drehbuch, vd) -> dict:
    """Fahrzeugvielfalt (AP115): 70 Spieltage Story-Bot im Spielmodus V26 (vor AP143), 15 Segmente und 10 Marken. Der
    Spieler prueft und kauft zusaetzlich das erste bezahlbare Angebot aus einem neuen Segment. Geprueft: welche
    Segmente und Marken angeboten wurden und dass der Kauf gelingt."""
    seed = "replay-fahrzeugvielfalt"
    konfig = dict(S.SPIELMODUS_V26, startkasse_cent=10_000_000)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    segmente: dict[str, int] = {}
    marken: dict[str, int] = {}
    gesehen: set[str] = set()
    gekauft: list[str] = []
    for tag in range(70):
        for a in s.angebote:
            if a["id"] not in gesehen:
                gesehen.add(a["id"])
                segmente[a["fahrzeug"]["segment"]] = segmente.get(a["fahrzeug"]["segment"], 0) + 1
                marken[a["fahrzeug"]["marke"]] = marken.get(a["fahrzeug"]["marke"], 0) + 1
        for a in list(s.angebote):
            if (not gekauft and a["fahrzeug"]["segment"] in NEUE_SEGMENTE
                    and a["forderung_cent"] <= s.kasse_cent // 2):
                if not a["geprueft"]:
                    tu({"art": "pruefen", "angebot": a["id"]})
                if tu({"art": "kaufen", "angebot": a["id"], "preis_cent": a["forderung_cent"]})["ok"]:
                    gekauft.append(a["fahrzeug"]["segment"])
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    assert any(sg in segmente for sg in NEUE_SEGMENTE) and gekauft, (segmente, gekauft)
    return {"name": "fahrzeugvielfalt", "beschreibung": "15 Segmente bis zum Hypercar und zwei neue Marken hinter dem "
            "Schalter fahrzeugvielfalt (AP115, 2026-12-03).", "seed": seed, "konfig": konfig, "mit_geschichte": True,
            "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": dict(pruefwerte(s), fahrzeugvielfalt={"segmente": dict(sorted(segmente.items())),
                                                                "marken": dict(sorted(marken.items())),
                                                                "gekauft": gekauft})}


def einkaufsauswahl(modell, kanon, quests, drehbuch, vd) -> dict:
    """Einkaufsauswahl (AP143, V52): 40 Spieltage Story-Bot im aktuellen Spielmodus. Jedes Marktangebot kommt aus
    einem der Top-5-Segmente und fordert hoechstens preismodell.einkaufsauswahl.hoechstanteil_promille des Marktwerts. Geprueft: Segmente der Angebote,
    hoechster Anteil der Forderung am Marktwert in Promille und die Zahl der Angebote."""
    seed = "replay-einkaufsauswahl"
    konfig = dict(S.SPIELMODUS)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    segmente: dict[str, int] = {}
    gesehen: set[str] = set()
    hoechst = 0
    for tag in range(40):
        for a in s.angebote:
            if a["id"] not in gesehen:
                gesehen.add(a["id"])
                segmente[a["fahrzeug"]["segment"]] = segmente.get(a["fahrzeug"]["segment"], 0) + 1
                hoechst = max(hoechst, a["forderung_cent"] * 1000 // a["marktwert_cent"])
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    top = s.einkauf_top_segmente()
    assert gesehen and set(segmente) <= set(top) and hoechst <= int(modell["einkaufsauswahl"]["hoechstanteil_promille"]), (segmente, top, hoechst)
    return {"name": "einkaufsauswahl", "beschreibung": "Nur Schnaeppchen aus den Top-5-Segmenten auf dem Markt, "
            "hinter dem Schalter einkaufsauswahl (AP143, 2026-12-16).", "seed": seed, "konfig": konfig,
            "mit_geschichte": True, "markttage": s.markttag, "befehle": tu.befehle,
            "pruefwerte": dict(pruefwerte(s), einkaufsauswahl={"segmente": dict(sorted(segmente.items())),
                                                               "top_segmente": top, "hoechst_promille": hoechst,
                                                               "angebote": len(gesehen)})}


def standortbau(modell, kanon, quests, drehbuch, vd) -> dict:
    """Eigene Autohaeuser (AP48): 110 Spieltage Story-Bot. Tag 1: Baulücke Grauthal und Lagerplatz Walbek kaufen,
    erst ohne Eigentum (Halle Lindhafen) abgelehnt, dann ein Autohaus auf der Baulücke und ein Verkaufsplatz auf dem
    Lagerplatz. Nach der Eroeffnung je drei Autos ueberstellen, am Autohaus Schauraum vor dem Pylon (abgelehnt), dann
    Pylon, Schauraum und Stellplaetze."""
    seed = "replay-standortbau"
    konfig = dict(S.SPIELMODUS_V21, startkasse_cent=100_000_000, rangaufstieg=False)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "standort_bauen", "grundstueck": "halle_lindhafen", "typ": "autohaus"})
    for gid in ("bauluecke_grauthal", "lagerplatz_walbek"):
        tu({"art": "grundstueck", "grundstueck": gid, "aktion": "kaufen"})
    tu({"art": "standort_bauen", "grundstueck": "bauluecke_grauthal", "typ": "autohaus"})
    tu({"art": "standort_bauen", "grundstueck": "lagerplatz_walbek", "typ": "verkaufsplatz"})
    tu({"art": "grundstueck", "grundstueck": "lagerplatz_walbek", "aktion": "verkaufen"})
    plan = {"eigen_bauluecke_grauthal": ["schauraum", "werbepylon", "schauraum", "plaetze_1"],
            "eigen_lagerplatz_walbek": ["werbepylon"]}
    gestellt: dict[str, int] = {}
    for tag in range(110):
        if not s.ist_ruhetag():
            for sid in sorted(s.zweig["offen"]):
                while gestellt.get(sid, 0) < 3:
                    frei = [p for p in s.bestand if not p.get("standort") and not s._blockiert(p) and not p.get("lager")]
                    if not frei:
                        break
                    tu({"art": "ueberstellen", "fahrzeug": frei[0]["id"], "standort": sid})
                    gestellt[sid] = gestellt.get(sid, 0) + 1
                if plan.get(sid) and not any(b["standort"] == sid for b in s.standortbau["im_bau"]):
                    tu({"art": "standort_ausbauen", "standort": sid, "stufe": plan[sid].pop(0)})
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    assert len(s.standortbau["eigen"]) == 2, s.standortbau
    assert "schauraum" in s.standortbau["stufen"].get("eigen_bauluecke_grauthal", []), s.standortbau
    return {"name": "standortbau", "beschreibung": "Eigene Autohaeuser auf eigenem Grund, Ausbaustufen, Ueberstellen "
            "(AP48, 2026-12-01).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), standortbau=s.standortbau_ansicht())}


def immobilienmarkt(modell, kanon, quests, drehbuch, vd) -> dict:
    """Immobilienmarkt (AP50): 75 Spieltage Story-Bot. Tag 1: Tankstelle Seegrund kaufen und zum Autohaus umbauen,
    Schotterplatz Lindhafen pachten, das ehemalige Autohaus Weidner zu frueh kaufen wollen (abgelehnt); ab Spieltag 60
    kaufen und als Verkaufsplatz nutzen wollen (Halle: abgelehnt), dann als Autohaus bauen."""
    seed = "replay-immobilienmarkt"
    konfig = dict(S.SPIELMODUS_V22, startkasse_cent=100_000_000, rangaufstieg=False)
    s = S.Spiel(seed, modell, kanon, konfig, quests, vd)
    tu = Aufnahme(s)
    for b in S.bot_geschichte(s, drehbuch):
        tu(b)
    tu({"art": "grundstueck", "grundstueck": "tankstelle_seegrund", "aktion": "kaufen"})
    tu({"art": "standort_bauen", "grundstueck": "tankstelle_seegrund", "typ": "autohaus"})
    tu({"art": "grundstueck", "grundstueck": "schotterplatz_lindhafen", "aktion": "pachten"})
    tu({"art": "grundstueck", "grundstueck": "autohaus_weidner_oberdorne", "aktion": "kaufen"})
    gekauft = False
    for tag in range(75):
        if not gekauft and s.spieltag >= 60 and not s.ist_ruhetag():
            tu({"art": "grundstueck", "grundstueck": "autohaus_weidner_oberdorne", "aktion": "kaufen"})
            tu({"art": "standort_bauen", "grundstueck": "autohaus_weidner_oberdorne", "typ": "verkaufsplatz"})
            tu({"art": "standort_bauen", "grundstueck": "autohaus_weidner_oberdorne", "typ": "autohaus"})
            gekauft = True
        for _ in range(2):
            for b in S.bot_befehle(s):
                tu(b)
        S.bot_gespraech(s, tu)
        for b in S.bot_nach_kauf(s):
            tu(b)
        for b in S.bot_geschichte(s, drehbuch):
            tu(b)
        while s.markttag < (tag + 1) * s.faktor:
            s.schritt()
    assert "eigen_tankstelle_seegrund" in s.zweig["offen"], s.standortbau
    assert any(b["standort"] == "eigen_autohaus_weidner_oberdorne" for b in s.standortbau["im_bau"]), s.standortbau
    return {"name": "immobilienmarkt", "beschreibung": "Neue Grundstuecke ab Spieltag, Umbau einer Halle, Pacht "
            "(AP50, 2026-12-01).", "seed": seed, "konfig": konfig, "mit_geschichte": True, "markttage": s.markttag,
            "befehle": tu.befehle, "pruefwerte": dict(pruefwerte(s), immobilien=s.immobilien_ansicht(),
                                                      standortbau=s.standortbau_ansicht())}


def hundert_tage_bot(modell, kanon, quests, drehbuch, vd) -> dict:
    seed = "replay-bot-100"
    spiel, befehle = S.spiele_bot(seed, 7 * 100, modell, kanon, quests, drehbuch, vd, dict(S.SPIELMODUS_V1))
    # Schnappschuss ab Spieltag 50 mitten in einem Verkaufsgespraech: nach dem ersten Zug "forderung", dem noch
    # ein Zug desselben Gespraechs folgt - so muss auch ein halb gefuehrtes Gespraech verlustfrei geladen werden.
    nach = next(i for i, e in enumerate(befehle[:-1]) if e["markttag"] >= SCHNAPPSCHUSS_MARKTTAG
                and e["befehl"].get("zug") == "forderung" and e["ok"]
                and befehle[i + 1]["befehl"].get("verhandlung") == e["befehl"]["verhandlung"])
    halb = S.Spiel(seed, modell, kanon, dict(S.SPIELMODUS_V1), quests, vd)
    for e in befehle[:nach + 1]:
        while halb.markttag < e["markttag"]:
            halb.schritt()
        halb.befehl(e["befehl"])
    assert any(g["status"] == "offen" for g in halb.gespraeche)
    return {"name": "hundert_tage_bot", "beschreibung": "Der ehrliche Story-Bot ueber 100 Spieltage; Speichern an "
            "Spieltag 50, Laden und Weiterspielen muss dieselbe Pruefsumme ergeben.", "seed": seed,
            "konfig": S.SPIELMODUS_V1, "mit_geschichte": True, "markttage": 7 * 100,
            "befehle": [{k: e[k] for k in ("markttag", "befehl", "ok")} for e in befehle],
            "pruefwerte": pruefwerte(spiel), "schnappschuss_nach_befehl": nach,
            "schnappschuss": halb.schnappschuss(), "pruefwerte_schnappschuss": pruefwerte(halb)}


def erzeuge() -> dict[str, bytes]:
    modell, kanon = P.lade_modell(), _lade("kanon")
    quests, drehbuch, vd = _lade("quests"), _lade("drehbuch"), _lade("verhandlung")
    aus = {}
    for f in (erste_woche, pleite_mit_vorwarnung, probefahrt_woche, pruefauftraege, ortsbesuche, weitere_orte, teilehof_spedition, marktbeobachtung, tagesuhr, betrugs_bot, abende, diagnose, zulassung_schrott, spielfigur, ausbau, immobilien, zweigbetriebe, mitarbeiter, verkaufsplus, inserate, einkauf, kundenwerkstatt, rang, marke, saison, rivalen, betrug, nebenquests, standortbau, immobilienmarkt, rekorde, nebenquest_ereignisse, mangelhinweise, sammlungen, fahrzeugvielfalt, einkaufsauswahl, hundert_tage_bot):
        daten = f(modell, kanon, quests, drehbuch, vd)
        daten["_hinweis"] = "ERZEUGT von tools/erzeuge_replays.py aus tools/spiel_ref.py. Nicht von Hand aendern."
        aus[daten["name"] + ".json"] = (json.dumps(daten, ensure_ascii=False, sort_keys=True) + "\n").encode("utf-8")
    return aus


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("--pruefe", action="store_true")
    a = p.parse_args(argv)
    soll = erzeuge()
    if a.pruefe:
        veraltet = [n for n, inhalt in soll.items()
                    if not os.path.isfile(os.path.join(ZIEL, n)) or open(os.path.join(ZIEL, n), "rb").read() != inhalt]
        print("VERALTET: " + ", ".join(veraltet) if veraltet else "AKTUELL: Replays entsprechen der Referenz.")
        return 1 if veraltet else 0
    os.makedirs(ZIEL, exist_ok=True)
    for name, inhalt in soll.items():
        open(os.path.join(ZIEL, name), "wb").write(inhalt)
        d = json.loads(inhalt)
        print(f"GESCHRIEBEN: {name} - {len(d['befehle'])} Befehle, {d['markttage']} Markttage, "
              f"Kasse {d['pruefwerte']['kasse_cent'] / 100:.2f} EUR, {len(inhalt) // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
