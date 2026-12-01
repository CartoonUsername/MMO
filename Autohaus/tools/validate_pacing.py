#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer die Taktdaten des Spiels "Autohaus" (Arbeitstitel).

Geprueft wird daten/pacing.json gegen daten/kanon.json (mit den Ergaenzungen in
daten/kanon_vorschlaege/), gegen daten/quests.json (K4), daten/erfolge.json (K3),
daten/inspektion.json (K9), daten/betrieb.json (K10) und daten/preismodell.json (K1).
Das Kapitel dazu ist docs/kapitel/K6-Spielschleifen.md.

Was dieses Skript prueft:
  1. Echtes UTF-8, gueltiges JSON, Kopf vollstaendig, Regelversion wie im Kanon.
  2. Zeitmodell: die abgeleiteten Minuten (Woche, Monat, Quartal, Jahr) stimmen mit dem
     Kanon-Kalender und den Tageslaengen ueberein; jeder Spieltag folgt aus seiner Minute.
  3. Verweise in den Kanon: Ereignisse, Statistiken, Haendlerraenge, Haertegrade,
     Reputationsachsen, Schnittstellen.
  4. Bedingungen nach trigger_schema (kanon_lib.pruefe_trigger).
  5. KEINE FREISCHALTUNG VOR IHRER VORAUSSETZUNG:
       - genannte Voraussetzungen liegen zeitlich davor,
       - jedes Ereignis einer Bedingung (auch ueber die Ereignisse einer Statistik) ist
         Basisereignis oder wird von einer frueheren Freischaltung geliefert,
       - die Freischaltbedingungen der verwiesenen Quests (quests.json) und die Bedingungen
         der verwiesenen Erfolge (erfolge.json) sind zum geplanten Zeitpunkt erfuellbar,
       - Haendlerraenge steigen nur stufenweise, und keine Quest kommt vor ihrem rang_min,
       - die sechs Akte der Hauptquest kommen genau einmal und in ihrer Reihenfolge.
  6. In JEDEM 15-Minuten-Abschnitt der ersten zwei Stunden wird mindestens eine neue
     Entscheidung freigeschaltet - in jedem Haertegrad; im Kipppunkt-Abschnitt (F1) mindestens
     die dort verlangte Zahl.
  7. KEINE PHASE OHNE ENTSCHEIDUNG: jede Tagesphase hat am ersten Tag eine Entscheidung,
     jeder Rhythmus (Woche, Monat, Quartal, Jahr) eine, jede Leerlaufregel bietet eine an.
  8. Zielstapel: genau drei Plaetze (kurz, mittel, lang), Quellen aufloesbar, Beispiele
     verweisen auf vorhandene und zu dem Zeitpunkt freigeschaltete Ziele.
  9. Haltekurven: Zielwerte fallen nie, Messerfolg vorhanden, Abstand zur erwarteten
     Quote aus K3 hoechstens 5 Punkte (sonst WARNUNG).
 10. Taktgeber, Reputation, Zeitraffer, Spielabschnitte und Schwierigkeitsgrade gegen Kanon
     und K1 (Kundenstrom-Deckel, Zahltag je Marktmonat).

Drei Stufen von Befunden:
  FEHLER   - die Datei ist unbrauchbar oder widerspricht einer Regel. Exit-Code 1.
  WARNUNG  - verdaechtig, aber nicht sicher falsch (oft ein Widerspruch zu einem anderen
             Kapitel, der dort entschieden werden muss). Exit-Code 0, mit --streng 1.
  HINWEIS  - Buchhaltung: Mengen und Zusammenfassungen.

Aufruf:
    python3 tools/validate_pacing.py                 # alles pruefen
    python3 tools/validate_pacing.py --kurz          # nur die Ergebniszeilen
    python3 tools/validate_pacing.py --streng        # Warnungen zaehlen wie Fehler
    python3 tools/validate_pacing.py --plan          # Freischaltplan der ersten zwei Stunden ausgeben
    python3 tools/validate_pacing.py --basis /pfad   # anderer Projektordner

Exit-Code: 0 = in Ordnung, 1 = Fehler gefunden.
Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import ID_MUSTER, KanonFehler, lade_kanon, pruefe_trigger  # noqa: E402

__all__ = [
    "Befund", "FEHLER", "WARNUNG", "HINWEIS", "PACING_DATEI",
    "lies_json", "lade_alles", "tag_start", "tag_aus_minute", "phase_aus_minute", "ereignisse_in", "pruefe_pacing",
    "pruefe_kopf", "pruefe_zeitmodell", "pruefe_freischaltungen", "pruefe_abschnitte",
    "pruefe_tagesphasen", "pruefe_rhythmen", "pruefe_zielstapel", "pruefe_haltekurven",
    "pruefe_taktgeber", "pruefe_reputation", "pruefe_zeitraffer", "pruefe_leerlauf",
    "pruefe_spielabschnitte", "pruefe_schwierigkeit", "planzeilen", "main",
]

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

PACING_DATEI = os.path.join("daten", "pacing.json")
ANDERE_DATEIEN = {
    "quests": os.path.join("daten", "quests.json"),
    "erfolge": os.path.join("daten", "erfolge.json"),
    "inspektion": os.path.join("daten", "inspektion.json"),
    "betrieb": os.path.join("daten", "betrieb.json"),
    "preismodell": os.path.join("daten", "preismodell.json"),
}
KOPFFELDER = ("version", "regelversion", "stand", "kapitel", "titel", "status")
ARTEN = ("entscheidung", "anzeige", "abkuerzung", "zugang")
PHASEN = ("morgen", "tag", "abend")
PLAETZE = ("kurz", "mittel", "lang")

# Obergrenze der Minute, bis zu der eine Erfolgs-Zeitpunktklasse aus K3 reicht.
ZEITPUNKT_ENDE_MINUTE = {
    "minute_0_3": 3, "minute_3_25": 25, "stunde_1_3": 180, "stunde_3_10": 600,
    "stunde_10_30": 1800, "stunde_30_60": 3600, "stunde_60_plus": None,
}


class Befund:
    """Ein einzelner Befund mit Stufe, Ort in der Datei und Text."""

    def __init__(self, stufe: str, pfad: str, text: str) -> None:
        self.stufe = stufe
        self.pfad = pfad
        self.text = text

    def zeile(self) -> str:
        return f"  {self.stufe:<8} {self.pfad:<44} {self.text}"

    def __repr__(self) -> str:  # nur fuer Testausgaben
        return f"Befund({self.stufe}, {self.pfad!r}, {self.text!r})"


# --------------------------------------------------------------------------- lesen

def lies_json(pfad: str) -> tuple[dict | None, list[Befund]]:
    """Eine Datei als UTF-8 lesen und als JSON-Objekt auswerten."""
    name = os.path.basename(pfad)
    try:
        with open(pfad, "rb") as f:
            rohdaten = f.read()
    except FileNotFoundError:
        return None, [Befund(FEHLER, name, f"Datei fehlt: {pfad}")]
    except OSError as e:
        return None, [Befund(FEHLER, name, f"Datei nicht lesbar: {e}")]
    try:
        text = rohdaten.decode("utf-8")
    except UnicodeDecodeError as e:
        return None, [Befund(FEHLER, name, f"Kein gueltiges UTF-8: {e}")]
    if "\r" in text:
        return None, [Befund(FEHLER, name, "Zeilenende CR gefunden; verlangt ist LF.")]
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        return None, [Befund(FEHLER, name, f"Kein gueltiges JSON: {e}")]
    if not isinstance(daten, dict):
        return None, [Befund(FEHLER, name, "Oberste Ebene muss ein Objekt sein.")]
    return daten, []


def lade_alles(basis: str) -> tuple[dict | None, dict, dict, list[Befund]]:
    """pacing.json, Kanon (mit Vorschlaegen) und die Nachbardateien laden."""
    befunde: list[Befund] = []
    p, b = lies_json(os.path.join(basis, PACING_DATEI))
    befunde.extend(b)
    try:
        kanon = lade_kanon(basis)
    except KanonFehler as e:
        befunde.append(Befund(FEHLER, "kanon", f"Kanon nicht ladbar: {e}"))
        kanon = {}
    andere: dict[str, dict] = {}
    for kurz, rel in ANDERE_DATEIEN.items():
        d, b = lies_json(os.path.join(basis, rel))
        if d is None:
            befunde.extend(Befund(FEHLER, kurz, x.text) for x in b)
            d = {}
        andere[kurz] = d
    return p, kanon, andere, befunde


# --------------------------------------------------------------------- hilfen

def _ids(kanon: dict, schluessel: str, feld: str = "id") -> set[str]:
    wert = kanon.get(schluessel)
    if not isinstance(wert, list):
        return set()
    return {e[feld] for e in wert if isinstance(e, dict) and isinstance(e.get(feld), str)}


def _rangstufen(kanon: dict) -> dict[str, int]:
    return {r["id"]: r["stufe"] for r in kanon.get("haendlerraenge", []) if isinstance(r, dict)}


def _statistik_ereignisse(kanon: dict) -> dict[str, list[str]]:
    return {s["id"]: list(s.get("aus_ereignissen") or []) for s in kanon.get("statistiken", [])
            if isinstance(s, dict) and "id" in s}


def tag_start(tag: int, zm: dict) -> float:
    """Spielminute, zu der ein Spieltag beginnt (Standardtempo)."""
    erster = zm.get("minuten_erster_tag", 15)
    normal = zm.get("minuten_normaltag", 10)
    ruhe = zm.get("minuten_ruhetag", normal)
    alle = zm.get("ruhetag_jeder_wievielte_tag", 7)
    m = 0.0
    for t in range(1, tag):
        m += erster if t == 1 else (ruhe if alle and t % alle == 0 else normal)
    return m


def tag_aus_minute(minute: float, zm: dict) -> int:
    """Spieltag, in dem eine Spielminute liegt."""
    t = 1
    while tag_start(t + 1, zm) <= minute + 1e-9:
        t += 1
        if t > 100000:
            break
    return t


def phase_aus_minute(minute: float, zm: dict, tagesphasen: list) -> str | None:
    """Tagesphase zu einer Spielminute.

    Am ersten Tag gelten die Fenster aus tagesphasen (tag1_von_minute, tag1_bis_minute), an allen
    anderen Tagen die Phasenanteile des Zeitmodells (Morgen zuerst, dann Tag, dann Abend).
    """
    tag = tag_aus_minute(minute, zm)
    if tag == 1:
        for ph in tagesphasen:
            if isinstance(ph, dict) and ph.get("tag1_von_minute", 0) <= minute < ph.get("tag1_bis_minute", 0):
                return ph.get("id")
        return None
    anteile = zm.get("phasenanteile_prozent") or {}
    if not all(ph in anteile for ph in PHASEN):
        return None
    start = tag_start(tag, zm)
    laenge = tag_start(tag + 1, zm) - start
    grenze = start
    for ph in PHASEN:
        grenze += laenge * anteile[ph] / 100
        if minute < grenze - 1e-9:
            return ph
    return PHASEN[-1]


def ereignisse_in(bedingung, stat_ereignisse: dict[str, list[str]]) -> list[list[str]]:
    """Alle Ereignis-Anforderungen einer Bedingung.

    Rueckgabe: Liste von Alternativen-Gruppen. Ein Ereignis zaehlt als Gruppe mit einem
    Eintrag; eine Statistik als Gruppe ihrer Quellereignisse (eines davon genuegt).
    'oder' wird bewusst NICHT als Alternative gewertet: jede Unterbedingung muss fuer sich
    erfuellbar sein, sonst waere ein Zweig toter Code.
    """
    gruppen: list[list[str]] = []
    if not isinstance(bedingung, dict):
        return gruppen
    form = bedingung.get("form")
    if form == "ereignis" and isinstance(bedingung.get("ereignis"), str):
        gruppen.append([bedingung["ereignis"]])
    elif form == "statistik" and isinstance(bedingung.get("statistik"), str):
        quellen = stat_ereignisse.get(bedingung["statistik"], [])
        if quellen:
            gruppen.append(list(quellen))
    elif form in ("und", "oder", "folge"):
        for u in bedingung.get("bedingungen") or []:
            gruppen.extend(ereignisse_in(u, stat_ereignisse))
    elif form in ("zeitfenster", "nicht"):
        if form == "zeitfenster":
            gruppen.extend(ereignisse_in(bedingung.get("bedingung"), stat_ereignisse))
    return gruppen


def _finde_id(daten, gesucht: str) -> dict | None:
    """Rekursiv ein Objekt mit 'id' == gesucht finden."""
    if isinstance(daten, dict):
        if daten.get("id") == gesucht:
            return daten
        for w in daten.values():
            r = _finde_id(w, gesucht)
            if r is not None:
                return r
    elif isinstance(daten, list):
        for w in daten:
            r = _finde_id(w, gesucht)
            if r is not None:
                return r
    return None


def _kanon_hat_id(kanon: dict, gesucht: str) -> bool:
    for wert in kanon.values():
        if isinstance(wert, list) and any(isinstance(e, dict) and e.get("id") == gesucht for e in wert):
            return True
    return False


def _pfad_aufloesbar(daten, teile: list[str]) -> bool:
    if not teile:
        return True
    kopf, rest = teile[0], teile[1:]
    if isinstance(daten, dict):
        return kopf in daten and _pfad_aufloesbar(daten[kopf], rest)
    if isinstance(daten, list):
        kinder = [e for e in daten if isinstance(e, dict) and kopf in e]
        return bool(kinder) and all(_pfad_aufloesbar(e[kopf], rest) for e in kinder)
    return False


def _quests_index(quests: dict) -> tuple[dict[str, dict], dict[str, str]]:
    """Top-Level-Quests (Akte und Nebenquests) und Zuordnung Aufgabe -> Akt."""
    top: dict[str, dict] = {}
    aufgabe_zu_akt: dict[str, str] = {}
    for akt in (quests.get("hauptquest") or {}).get("akte", []) or []:
        if isinstance(akt, dict) and "id" in akt:
            top[akt["id"]] = akt
            for a in akt.get("aufgaben", []) or []:
                if isinstance(a, dict) and "id" in a:
                    aufgabe_zu_akt[a["id"]] = akt["id"]
    for nq in quests.get("nebenquests", []) or []:
        if isinstance(nq, dict) and "id" in nq:
            top[nq["id"]] = nq
            for a in nq.get("schritte", []) or []:
                if isinstance(a, dict) and "id" in a:
                    aufgabe_zu_akt[a["id"]] = nq["id"]
    return top, aufgabe_zu_akt


def _erfolge_index(erfolge: dict) -> dict[str, dict]:
    return {e["id"]: e for e in erfolge.get("erfolge", []) or [] if isinstance(e, dict) and "id" in e}


def _sortiert(fs: list) -> list[dict]:
    return sorted([f for f in fs if isinstance(f, dict) and isinstance(f.get("minute"), (int, float))],
                  key=lambda f: f["minute"])


# ----------------------------------------------------------------------- kopf

def pruefe_kopf(p: dict, kanon: dict) -> list[Befund]:
    befunde = []
    for feld in KOPFFELDER:
        if feld not in p:
            befunde.append(Befund(FEHLER, "(Kopf)", f"Feld '{feld}' fehlt."))
    if p.get("kapitel") not in (None, "K6"):
        befunde.append(Befund(FEHLER, "kapitel", f"Kapitel muss 'K6' sein, ist {p.get('kapitel')!r}."))
    if kanon and p.get("regelversion") != kanon.get("regelversion"):
        befunde.append(Befund(FEHLER, "regelversion",
                              f"'{p.get('regelversion')}' weicht vom Kanon ab ('{kanon.get('regelversion')}')."))
    return befunde


# ------------------------------------------------------------------ zeitmodell

def pruefe_zeitmodell(p: dict, kanon: dict) -> list[Befund]:
    befunde = []
    zm = p.get("zeitmodell")
    if not isinstance(zm, dict):
        return [Befund(FEHLER, "zeitmodell", "fehlt oder ist kein Objekt.")]
    kal = (kanon.get("welt") or {}).get("kalender") or {}
    woche = kal.get("tage_pro_woche", 7)
    if zm.get("ruhetag_jeder_wievielte_tag") not in (None, woche):
        befunde.append(Befund(FEHLER, "zeitmodell.ruhetag_jeder_wievielte_tag",
                              f"muss der Wochenlaenge des Kanons entsprechen ({woche})."))
    unten, oben = zm.get("minuten_je_spieltag_bereich", [3, 30])
    if not (unten <= zm.get("minuten_normaltag", 10) <= oben):
        befunde.append(Befund(FEHLER, "zeitmodell.minuten_normaltag", "liegt ausserhalb des Bereichs."))
    if zm.get("minuten_erster_tag", 0) < zm.get("minuten_normaltag", 0):
        befunde.append(Befund(WARNUNG, "zeitmodell.minuten_erster_tag",
                              "Der erste Tag ist kuerzer als ein Normaltag; 03 sieht ihn laenger vor."))
    anteile = zm.get("phasenanteile_prozent") or {}
    if set(anteile) != set(PHASEN) or abs(sum(anteile.values()) - 100) > 0.01:
        befunde.append(Befund(FEHLER, "zeitmodell.phasenanteile_prozent",
                              "braucht genau morgen, tag, abend mit der Summe 100."))
    normal = zm.get("minuten_normaltag", 10)
    ruhe = zm.get("minuten_ruhetag", normal)
    wochenminuten = (woche - 1) * normal + ruhe
    monat_wochen = kal.get("wochen_pro_monat", 4)
    soll = {"spielwoche": wochenminuten, "spielmonat": wochenminuten * monat_wochen,
            "quartal": wochenminuten * monat_wochen * 3,
            "spieljahr": wochenminuten * monat_wochen * kal.get("monate_pro_jahr", 12)}
    ist = zm.get("abgeleitet_minuten") or {}
    for k, v in soll.items():
        if ist.get(k) != v:
            befunde.append(Befund(FEHLER, f"zeitmodell.abgeleitet_minuten.{k}",
                                  f"ist {ist.get(k)!r}, nachgerechnet {v}."))
    faktor = (kanon.get("welt") or {}).get("marktzeit", {}).get("faktor_standard")
    if faktor is not None and zm.get("marktzeit_faktor") != faktor:
        befunde.append(Befund(FEHLER, "zeitmodell.marktzeit_faktor", f"weicht vom Kanon ab ({faktor})."))
    return befunde


# ------------------------------------------------------------- freischaltungen

def _liefer_index(fs: list[dict]) -> dict[str, float]:
    """Fruehester Zeitpunkt, zu dem ein Ereignis geliefert wird."""
    frueh: dict[str, float] = {}
    for f in fs:
        for e in f.get("liefert_ereignisse") or []:
            if isinstance(e, str) and (e not in frueh or f["minute"] < frueh[e]):
                frueh[e] = f["minute"]
    return frueh


def _verfuegbar(ereignis: str, minute: float, basis: set[str], frueh: dict[str, float],
                eigene: set[str] | None = None) -> bool:
    if ereignis in basis:
        return True
    if eigene and ereignis in eigene:
        return True
    return ereignis in frueh and frueh[ereignis] <= minute


def _fehlende(bedingung, minute: float, basis: set[str], frueh: dict[str, float],
              stat_ev: dict[str, list[str]], eigene: set[str] | None = None,
              ausschluss: str | None = None, fs: list[dict] | None = None) -> list[str]:
    """Ereignisgruppen einer Bedingung, die zum Zeitpunkt nicht erfuellbar sind."""
    fehlt = []
    for gruppe in ereignisse_in(bedingung, stat_ev):
        ok = False
        for e in gruppe:
            if e in basis or (eigene and e in eigene):
                ok = True
                break
            if fs is not None and ausschluss is not None:
                # strikt: nur andere Freischaltungen zaehlen, nicht die eigene
                if any(e in (f.get("liefert_ereignisse") or []) and f["minute"] <= minute and f.get("id") != ausschluss
                       for f in fs):
                    ok = True
                    break
            elif _verfuegbar(e, minute, basis, frueh):
                ok = True
                break
        if not ok:
            fehlt.append(" oder ".join(gruppe))
    return fehlt


def pruefe_freischaltungen(p: dict, kanon: dict, andere: dict) -> list[Befund]:
    befunde: list[Befund] = []
    fs_roh = p.get("freischaltungen")
    if not isinstance(fs_roh, list) or not fs_roh:
        return [Befund(FEHLER, "freischaltungen", "fehlt oder ist leer.")]
    zm = p.get("zeitmodell") or {}
    ev_ids = _ids(kanon, "ereignisse")
    stat_ev = _statistik_ereignisse(kanon)
    raenge = _rangstufen(kanon)
    haerte = _ids(kanon, "haertegrade")
    basis = set((p.get("basis_ereignisse") or {}).get("ereignisse") or [])
    for e in sorted(basis - ev_ids):
        befunde.append(Befund(FEHLER, "basis_ereignisse", f"Ereignis '{e}' steht nicht im Kanon."))

    gesehen: set[str] = set()
    letzte = -1.0
    for i, f in enumerate(fs_roh):
        pfad = f"freischaltungen[{i}]"
        if not isinstance(f, dict):
            befunde.append(Befund(FEHLER, pfad, "Eintrag ist kein Objekt."))
            continue
        fid = f.get("id")
        pfad = f"freischaltungen.{fid}"
        if not isinstance(fid, str) or not ID_MUSTER.match(fid):
            befunde.append(Befund(FEHLER, pfad, f"ID {fid!r} verstoesst gegen die Kanon-Konvention."))
        if fid in gesehen:
            befunde.append(Befund(FEHLER, pfad, "doppelte ID."))
        gesehen.add(fid)
        m = f.get("minute")
        if isinstance(m, bool) or not isinstance(m, (int, float)) or m < 0:
            befunde.append(Befund(FEHLER, pfad, f"'minute' muss eine Zahl ab 0 sein, ist {m!r}."))
            continue
        if m < letzte:
            befunde.append(Befund(WARNUNG, pfad, "Liste ist nicht nach Minute sortiert."))
        letzte = m
        soll_tag = tag_aus_minute(m, zm)
        if f.get("spieltag") != soll_tag:
            befunde.append(Befund(FEHLER, pfad, f"spieltag {f.get('spieltag')!r} passt nicht zu Minute {m} "
                                               f"(nachgerechnet Tag {soll_tag})."))
        soll_phase = phase_aus_minute(m, zm, p.get("tagesphasen") or [])
        if f.get("phase") in PHASEN and soll_phase and f.get("phase") != soll_phase:
            befunde.append(Befund(FEHLER, pfad, f"phase '{f.get('phase')}' passt nicht zu Minute {m} "
                                               f"(Tag {soll_tag} ist dann in der Phase '{soll_phase}')."))
        if f.get("art") not in ARTEN:
            befunde.append(Befund(FEHLER, pfad, f"art {f.get('art')!r} unbekannt ({', '.join(ARTEN)})."))
        if f.get("phase") not in PHASEN:
            befunde.append(Befund(FEHLER, pfad, f"phase {f.get('phase')!r} unbekannt."))
        if f.get("art") == "entscheidung" and not (f.get("entscheidung_de") and f.get("entscheidung_en")):
            befunde.append(Befund(FEHLER, pfad, "Art 'entscheidung' braucht entscheidung_de und entscheidung_en."))
        if not (f.get("neu_de") and f.get("neu_en")):
            befunde.append(Befund(FEHLER, pfad, "neu_de und neu_en sind Pflicht."))
        if "bedingung" not in f:
            befunde.append(Befund(FEHLER, pfad, "bedingung fehlt."))
        else:
            for t in pruefe_trigger(f["bedingung"], kanon, f"{pfad}.bedingung"):
                befunde.append(Befund(FEHLER, pfad, t))
        for e in f.get("liefert_ereignisse") or []:
            if e not in ev_ids:
                befunde.append(Befund(FEHLER, pfad, f"liefert '{e}', das nicht im Kanon steht."))
        if f.get("haendlerrang") not in raenge:
            befunde.append(Befund(FEHLER, pfad, f"haendlerrang {f.get('haendlerrang')!r} nicht im Kanon."))
        if "erreicht_rang" in f and f["erreicht_rang"] not in raenge:
            befunde.append(Befund(FEHLER, pfad, f"erreicht_rang {f['erreicht_rang']!r} nicht im Kanon."))
        for h in f.get("nicht_in_haertegraden") or []:
            if h not in haerte:
                befunde.append(Befund(FEHLER, pfad, f"Haertegrad '{h}' nicht im Kanon."))

    fs = _sortiert(fs_roh)
    nach_id = {f.get("id"): f for f in fs}
    frueh = _liefer_index(fs)

    quests_top, aufgabe_zu_akt = _quests_index(andere.get("quests") or {})
    erfolge = _erfolge_index(andere.get("erfolge") or {})

    # Rangverlauf: stufenweise, und jede Freischaltung nennt den Rang, der zu ihr gilt.
    aktuell = "hinterhof" if "hinterhof" in raenge else (min(raenge, key=raenge.get) if raenge else None)
    rang_zu_id: dict[str, str] = {}
    for f in fs:
        pfad = f"freischaltungen.{f.get('id')}"
        if aktuell and f.get("haendlerrang") in raenge and f["haendlerrang"] != aktuell:
            befunde.append(Befund(FEHLER, pfad, f"nennt Rang '{f['haendlerrang']}', zu Minute {f['minute']} gilt "
                                               f"aber '{aktuell}'."))
        rang_zu_id[f.get("id")] = aktuell
        ziel = f.get("erreicht_rang")
        if ziel in raenge and aktuell in raenge:
            if raenge[ziel] != raenge[aktuell] + 1:
                befunde.append(Befund(FEHLER, pfad, f"Rangsprung von '{aktuell}' auf '{ziel}' - "
                                                   f"Raenge steigen nur um eine Stufe."))
            aktuell = ziel
    if aktuell in raenge and raenge and raenge[aktuell] != max(raenge.values()):
        befunde.append(Befund(WARNUNG, "freischaltungen", f"Der Plan endet bei Rang '{aktuell}', nicht beim "
                                                          f"hoechsten Rang."))

    for f in fs:
        fid = f.get("id")
        pfad = f"freischaltungen.{fid}"
        m = f["minute"]
        # Voraussetzungen
        for v in f.get("voraussetzungen") or []:
            if v not in nach_id:
                befunde.append(Befund(FEHLER, pfad, f"Voraussetzung '{v}' gibt es nicht."))
            elif nach_id[v]["minute"] > m:
                befunde.append(Befund(FEHLER, pfad, f"Freischaltung vor ihrer Voraussetzung '{v}' "
                                                   f"(Minute {m} < {nach_id[v]['minute']})."))
            elif v == fid:
                befunde.append(Befund(FEHLER, pfad, "nennt sich selbst als Voraussetzung."))
        # Herkunft der Ereignisse in der eigenen Bedingung (strikt: andere, fruehere Freischaltungen)
        for fehlt in _fehlende(f.get("bedingung"), m, basis, frueh, stat_ev, ausschluss=fid, fs=fs):
            befunde.append(Befund(FEHLER, pfad, f"Bedingung braucht '{fehlt}', das zu Minute {m} noch von "
                                               f"keiner Freischaltung geliefert wird."))
        eigene = set(f.get("liefert_ereignisse") or [])
        for v in f.get("verweise") or []:
            if not isinstance(v, dict) or "datei" not in v or "id" not in v:
                befunde.append(Befund(FEHLER, pfad, f"Verweis {v!r} braucht 'datei' und 'id'."))
                continue
            datei, vid = v["datei"], v["id"]
            if datei == "kanon":
                if not _kanon_hat_id(kanon, vid):
                    befunde.append(Befund(FEHLER, pfad, f"Verweis kanon:{vid} nicht gefunden."))
                continue
            if datei not in andere:
                befunde.append(Befund(FEHLER, pfad, f"Verweis auf unbekannte Datei '{datei}'."))
                continue
            ziel = _finde_id(andere[datei], vid)
            if ziel is None:
                befunde.append(Befund(FEHLER, pfad, f"Verweis {datei}:{vid} nicht gefunden."))
                continue
            if datei == "quests" and vid in quests_top:
                q = quests_top[vid]
                bed = q.get("freischaltung")
                if isinstance(bed, dict):
                    for t in pruefe_trigger(bed, kanon, f"quests.{vid}.freischaltung"):
                        befunde.append(Befund(FEHLER, pfad, t))
                    for fehlt in _fehlende(bed, m, basis, frueh, stat_ev):
                        befunde.append(Befund(FEHLER, pfad, f"Quest '{vid}' wird hier freigeschaltet, ihre "
                                                           f"Bedingung braucht aber '{fehlt}', das erst spaeter "
                                                           f"geliefert wird."))
                rmin = q.get("rang_min")
                rang_hier = rang_zu_id.get(fid)
                if rmin in raenge and rang_hier in raenge and raenge[rmin] > raenge[rang_hier]:
                    befunde.append(Befund(FEHLER, pfad, f"Quest '{vid}' verlangt Rang '{rmin}', hier gilt "
                                                       f"'{rang_hier}'."))
            if datei == "erfolge" and vid in erfolge:
                e = erfolge[vid]
                for fehlt in _fehlende(e.get("bedingung"), m, basis, frueh, stat_ev, eigene=eigene):
                    befunde.append(Befund(FEHLER, pfad, f"Erfolg '{vid}' ist hier eingeplant, braucht aber "
                                                       f"'{fehlt}', das erst spaeter geliefert wird."))
                ende = ZEITPUNKT_ENDE_MINUTE.get(e.get("zeitpunkt"))
                if ende is not None and m > ende:
                    befunde.append(Befund(WARNUNG, pfad, f"Erfolg '{vid}' liegt in K3 bei '{e.get('zeitpunkt')}' "
                                                        f"(bis Minute {ende}), im K6-Plan erst bei Minute {m:g}."))

    # Hauptquest: jeder Akt genau einmal und in Reihenfolge.
    akte = [a for a in ((andere.get("quests") or {}).get("hauptquest") or {}).get("akte", []) or []
            if isinstance(a, dict)]
    zeit_je_akt: dict[str, float] = {}
    for f in fs:
        for v in f.get("verweise") or []:
            if isinstance(v, dict) and v.get("datei") == "quests" and v.get("id") in {a.get("id") for a in akte}:
                if v["id"] in zeit_je_akt:
                    befunde.append(Befund(FEHLER, f"freischaltungen.{f.get('id')}",
                                          f"Akt '{v['id']}' wird zweimal freigeschaltet."))
                zeit_je_akt.setdefault(v["id"], f["minute"])
    vorher = -1.0
    for a in sorted(akte, key=lambda a: a.get("kapitel", 0)):
        aid = a.get("id")
        if aid not in zeit_je_akt:
            befunde.append(Befund(FEHLER, "freischaltungen", f"Akt '{aid}' fehlt im Freischaltplan."))
            continue
        if zeit_je_akt[aid] < vorher:
            befunde.append(Befund(FEHLER, "freischaltungen", f"Akt '{aid}' kommt vor dem vorigen Akt."))
        vorher = zeit_je_akt[aid]

    # Funktionen der Akte, die ohne Geschichte kommen: ihr Ausloeser muss irgendwann geliefert werden.
    letzte_minute = fs[-1]["minute"] if fs else 0
    for a in akte:
        for fn in a.get("funktionen") or []:
            bed = fn.get("ohne_geschichte_ueber") if isinstance(fn, dict) else None
            for fehlt in _fehlende(bed, letzte_minute, basis, frueh, stat_ev):
                befunde.append(Befund(FEHLER, f"quests.{a.get('id')}.{fn.get('id')}",
                                      f"Weg 'ohne Geschichte' braucht '{fehlt}', das kein Teil des Plans liefert."))
    befunde.append(Befund(HINWEIS, "freischaltungen",
                          f"{len(fs)} Freischaltungen, davon "
                          f"{sum(1 for f in fs if f.get('art') == 'entscheidung')} Entscheidungen; "
                          f"{len(frueh)} Ereignisse geliefert, {len(basis)} Basisereignisse."))
    return befunde


# ------------------------------------------------------------- erste zwei stunden

def _entscheidungen_im_fenster(fs: list[dict], von: float, bis: float, haertegrad: str | None) -> list[str]:
    return [f["id"] for f in fs if f.get("art") == "entscheidung" and von <= f["minute"] < bis
            and (haertegrad is None or haertegrad not in (f.get("nicht_in_haertegraden") or []))]


def pruefe_abschnitte(p: dict, kanon: dict) -> list[Befund]:
    befunde: list[Befund] = []
    a = p.get("abschnitte_erste_zwei_stunden")
    if not isinstance(a, dict):
        return [Befund(FEHLER, "abschnitte_erste_zwei_stunden", "fehlt.")]
    fs = _sortiert(p.get("freischaltungen") or [])
    liste = a.get("abschnitte") or []
    mindest = a.get("mindestens_neue_entscheidungen", 1)
    grade = sorted(_ids(kanon, "haertegrade")) or [None]
    erwartet = 0
    for i, ab in enumerate(liste):
        pfad = f"abschnitte_erste_zwei_stunden.abschnitte[{i}]"
        von, bis = ab.get("von_minute"), ab.get("bis_minute")
        if von != erwartet or not isinstance(bis, (int, float)) or bis - von != 15:
            befunde.append(Befund(FEHLER, pfad, f"Abschnitte muessen lueckenlos in 15-Minuten-Schritten ab 0 "
                                               f"laufen (erwartet {erwartet} bis {erwartet + 15})."))
        erwartet = (bis if isinstance(bis, (int, float)) else erwartet + 15)
        if not (ab.get("thema_de") and ab.get("thema_en")):
            befunde.append(Befund(FEHLER, pfad, "thema_de und thema_en sind Pflicht."))
        for g in grade:
            neu = _entscheidungen_im_fenster(fs, von or 0, bis or 0, g)
            if len(neu) < mindest:
                befunde.append(Befund(FEHLER, pfad, f"Minute {von} bis {bis}: nur {len(neu)} neue Entscheidung(en) "
                                                   f"im Haertegrad '{g}', verlangt {mindest}."))
    if erwartet < 120:
        befunde.append(Befund(FEHLER, "abschnitte_erste_zwei_stunden", f"deckt nur {erwartet} von 120 Minuten ab."))
    kp = a.get("kipppunkt") or {}
    if kp:
        for g in grade:
            neu = _entscheidungen_im_fenster(fs, kp.get("von_minute", 12), kp.get("bis_minute", 18) + 1e-9, g)
            if len(neu) < kp.get("mindestens_neue_entscheidungen", 1):
                befunde.append(Befund(FEHLER, "abschnitte_erste_zwei_stunden.kipppunkt",
                                      f"Kipppunkt Minute {kp.get('von_minute')} bis {kp.get('bis_minute')}: nur "
                                      f"{len(neu)} neue Entscheidung(en) im Haertegrad '{g}'."))
        befunde.append(Befund(HINWEIS, "kipppunkt", "neu im Kipppunkt: " + ", ".join(
            _entscheidungen_im_fenster(fs, kp.get("von_minute", 12), kp.get("bis_minute", 18) + 1e-9, None))))
    return befunde


# ---------------------------------------------------------------- tagesphasen

def _entscheidungsliste(liste, pfad: str, kanon: dict, p: dict, basis: set[str]) -> tuple[list[Befund], list[float]]:
    befunde: list[Befund] = []
    zeiten: list[float] = []
    ev_ids = _ids(kanon, "ereignisse")
    nach_id = {f.get("id"): f for f in p.get("freischaltungen") or [] if isinstance(f, dict)}
    if not isinstance(liste, list) or not liste:
        return [Befund(FEHLER, pfad, "hat keine Entscheidung - keine Phase ohne Entscheidung.")], zeiten
    ids = set()
    for e in liste:
        eid = e.get("id") if isinstance(e, dict) else None
        if eid in ids:
            befunde.append(Befund(FEHLER, pfad, f"doppelte Entscheidung '{eid}'."))
        ids.add(eid)
        if not (isinstance(e, dict) and e.get("text_de") and e.get("text_en")):
            befunde.append(Befund(FEHLER, f"{pfad}.{eid}", "text_de und text_en sind Pflicht."))
            continue
        if e.get("ereignis") not in ev_ids:
            befunde.append(Befund(FEHLER, f"{pfad}.{eid}", f"Ereignis '{e.get('ereignis')}' nicht im Kanon."))
        ab = nach_id.get(e.get("ab_freischaltung"))
        if ab is None:
            befunde.append(Befund(FEHLER, f"{pfad}.{eid}", f"ab_freischaltung '{e.get('ab_freischaltung')}' gibt es nicht."))
            continue
        if ab.get("art") not in ("entscheidung", "abkuerzung"):
            befunde.append(Befund(FEHLER, f"{pfad}.{eid}", f"ab_freischaltung '{ab.get('id')}' ist keine Entscheidung."))
        if e.get("ereignis") not in basis and e.get("ereignis") not in (ab.get("liefert_ereignisse") or []):
            # erlaubt, wenn eine fruehere Freischaltung das Ereignis liefert
            frueher = [f for f in nach_id.values() if isinstance(f.get("minute"), (int, float))
                       and f["minute"] <= ab.get("minute", 0) and e.get("ereignis") in (f.get("liefert_ereignisse") or [])]
            if not frueher:
                befunde.append(Befund(FEHLER, f"{pfad}.{eid}", f"meldet '{e.get('ereignis')}', das bis zur Freischaltung "
                                                             f"'{ab.get('id')}' niemand liefert."))
        if isinstance(ab.get("minute"), (int, float)):
            zeiten.append(ab["minute"])
    return befunde, zeiten


def pruefe_tagesphasen(p: dict, kanon: dict) -> list[Befund]:
    befunde: list[Befund] = []
    phasen = p.get("tagesphasen")
    if not isinstance(phasen, list):
        return [Befund(FEHLER, "tagesphasen", "fehlt.")]
    ids = [ph.get("id") for ph in phasen if isinstance(ph, dict)]
    if ids != list(PHASEN):
        befunde.append(Befund(FEHLER, "tagesphasen", f"verlangt genau {', '.join(PHASEN)} in dieser Reihenfolge, "
                                                    f"gefunden {ids}."))
    basis = set((p.get("basis_ereignisse") or {}).get("ereignisse") or [])
    erwartet = 0.0
    tag1 = (p.get("zeitmodell") or {}).get("minuten_erster_tag", 15)
    for ph in phasen:
        if not isinstance(ph, dict):
            continue
        pfad = f"tagesphasen.{ph.get('id')}"
        if ph.get("ende") != "auf_bestaetigung":
            befunde.append(Befund(FEHLER, pfad, "Phasenwechsel nur auf Bestaetigung (Kanon, 03 Abschnitt 5)."))
        von, bis = ph.get("tag1_von_minute"), ph.get("tag1_bis_minute")
        if von != erwartet:
            befunde.append(Befund(FEHLER, pfad, f"Tag-1-Fenster muss bei {erwartet} beginnen."))
        erwartet = bis if isinstance(bis, (int, float)) else erwartet
        b, zeiten = _entscheidungsliste(ph.get("entscheidungen"), pfad, kanon, p, basis)
        befunde.extend(b)
        if isinstance(bis, (int, float)) and not any(z < bis for z in zeiten):
            befunde.append(Befund(FEHLER, pfad, f"Phase ohne Entscheidung: am ersten Tag (bis Minute {bis}) ist "
                                               f"keine ihrer Entscheidungen freigeschaltet."))
    if erwartet != tag1:
        befunde.append(Befund(FEHLER, "tagesphasen", f"Die Phasenfenster des ersten Tags enden bei {erwartet}, "
                                                    f"der Tag hat {tag1} Minuten."))
    # Jede freigeschaltete Entscheidung gehoert zu einer Phase, die es gibt (schon oben geprueft) - und
    # jede Phase taucht in den Freischaltungen ueberhaupt auf.
    for ph_id in PHASEN:
        if not any(f.get("phase") == ph_id and f.get("art") == "entscheidung"
                   for f in p.get("freischaltungen") or [] if isinstance(f, dict)):
            befunde.append(Befund(FEHLER, f"tagesphasen.{ph_id}", "keine Freischaltung der Art 'entscheidung' "
                                                                  "in dieser Phase."))
    return befunde


def pruefe_rhythmen(p: dict, kanon: dict) -> list[Befund]:
    befunde: list[Befund] = []
    kal = (kanon.get("welt") or {}).get("kalender") or {}
    soll = {"woche": kal.get("tage_pro_woche", 7), "monat": kal.get("tage_pro_monat", 28),
            "quartal": kal.get("tage_pro_monat", 28) * 3, "jahr": kal.get("tage_pro_jahr", 336)}
    rh = p.get("rhythmen")
    if not isinstance(rh, list):
        return [Befund(FEHLER, "rhythmen", "fehlt.")]
    ids = [r.get("id") for r in rh if isinstance(r, dict)]
    if ids != list(soll):
        befunde.append(Befund(FEHLER, "rhythmen", f"verlangt {', '.join(soll)} in dieser Reihenfolge."))
    ev_ids = _ids(kanon, "ereignisse")
    basis = set((p.get("basis_ereignisse") or {}).get("ereignisse") or [])
    nach_id = {f.get("id"): f for f in p.get("freischaltungen") or [] if isinstance(f, dict)}
    for r in rh:
        if not isinstance(r, dict):
            continue
        pfad = f"rhythmen.{r.get('id')}"
        if r.get("id") in soll and r.get("spieltage") != soll[r["id"]]:
            befunde.append(Befund(FEHLER, pfad, f"spieltage {r.get('spieltage')} widerspricht dem Kanon-Kalender "
                                               f"({soll[r['id']]})."))
        if r.get("ausloeser") not in ev_ids:
            befunde.append(Befund(FEHLER, pfad, f"Ausloeser '{r.get('ausloeser')}' nicht im Kanon."))
        f = nach_id.get(r.get("erste_freischaltung"))
        if f is None:
            befunde.append(Befund(FEHLER, pfad, "erste_freischaltung gibt es nicht."))
        else:
            if r.get("ausloeser") not in (f.get("liefert_ereignisse") or []):
                befunde.append(Befund(FEHLER, pfad, f"erste_freischaltung '{f.get('id')}' liefert den Ausloeser nicht."))
            if isinstance(f.get("spieltag"), int) and isinstance(r.get("spieltage"), int) \
                    and f["spieltag"] < r["spieltage"]:
                befunde.append(Befund(FEHLER, pfad, f"Freischaltung an Tag {f['spieltag']}, der Rhythmus endet "
                                                   f"aber erst an Tag {r['spieltage']}."))
        b, _ = _entscheidungsliste(r.get("entscheidungen"), pfad, kanon, p, basis)
        befunde.extend(b)
    return befunde


# ----------------------------------------------------------------- zielstapel

def pruefe_zielstapel(p: dict, kanon: dict, andere: dict) -> list[Befund]:
    befunde: list[Befund] = []
    z = p.get("zielstapel")
    if not isinstance(z, dict):
        return [Befund(FEHLER, "zielstapel", "fehlt.")]
    plaetze = z.get("plaetze") or []
    if [pl.get("id") for pl in plaetze if isinstance(pl, dict)] != list(PLAETZE):
        befunde.append(Befund(FEHLER, "zielstapel.plaetze", "verlangt genau kurz, mittel, lang (R9 M28)."))
    vorher_bis = 0
    dateien = dict(andere)
    dateien["kanon"] = kanon
    for pl in plaetze:
        if not isinstance(pl, dict):
            continue
        pfad = f"zielstapel.plaetze.{pl.get('id')}"
        h = pl.get("horizont_spieltage")
        if not (isinstance(h, list) and len(h) == 2 and h[0] <= h[1] and h[0] > vorher_bis):
            befunde.append(Befund(FEHLER, pfad, "horizont_spieltage muss aufsteigen und darf sich nicht ueberlappen."))
        else:
            vorher_bis = h[1]
        for q in pl.get("quellen") or []:
            teile = q.split(".")
            if teile[0] not in dateien or not _pfad_aufloesbar(dateien[teile[0]], teile[1:]):
                befunde.append(Befund(FEHLER, pfad, f"Quelle '{q}' laesst sich nicht aufloesen."))
        if not pl.get("quellen"):
            befunde.append(Befund(FEHLER, pfad, "braucht mindestens eine Quelle (endlicher Katalog)."))
    if z.get("mindestens_ueber_halb", 0) < 1:
        befunde.append(Befund(FEHLER, "zielstapel.mindestens_ueber_halb", "mindestens ein Ziel ueber 50 Prozent (R9 6.5)."))

    fs = _sortiert(p.get("freischaltungen") or [])
    quests_top, aufgabe_zu = _quests_index(andere.get("quests") or {})
    raenge = _rangstufen(kanon)

    def frei_bis(datei: str, vid: str) -> float | None:
        for f in fs:
            for v in f.get("verweise") or []:
                if isinstance(v, dict) and v.get("datei") == datei and v.get("id") == vid:
                    return f["minute"]
        return None

    def rang_bei(minute: float) -> str:
        r = "hinterhof"
        for f in fs:
            if f["minute"] <= minute and f.get("erreicht_rang"):
                r = f["erreicht_rang"]
        return r

    for i, b in enumerate(z.get("beispiele") or []):
        pfad = f"zielstapel.beispiele[{i}]"
        m = b.get("minute", 0)
        for platz in PLAETZE:
            ref = b.get(platz)
            if not isinstance(ref, dict):
                befunde.append(Befund(FEHLER, pfad, f"Platz '{platz}' ist leer - nie weniger als drei Ziele."))
                continue
            datei, vid = ref.get("datei"), ref.get("id")
            if datei == "kanon":
                if not _kanon_hat_id(kanon, vid):
                    befunde.append(Befund(FEHLER, pfad, f"kanon:{vid} nicht gefunden."))
                elif vid in raenge and raenge[vid] <= raenge.get(rang_bei(m), 0):
                    befunde.append(Befund(WARNUNG, pfad, f"Langziel Rang '{vid}' ist zu Minute {m} schon erreicht."))
                continue
            if datei not in andere or _finde_id(andere[datei], vid) is None:
                befunde.append(Befund(FEHLER, pfad, f"{datei}:{vid} nicht gefunden."))
                continue
            schluessel = aufgabe_zu.get(vid, vid) if datei == "quests" else vid
            frei = frei_bis(datei, schluessel)
            if frei is None or frei > m:
                befunde.append(Befund(FEHLER, pfad, f"Ziel {datei}:{vid} steht zu Minute {m} im Stapel, ist aber "
                                                   f"erst {'nie' if frei is None else f'ab Minute {frei:g}'} freigeschaltet."))
    return befunde


# ---------------------------------------------------------------- haltekurven

def pruefe_haltekurven(p: dict, andere: dict) -> list[Befund]:
    befunde: list[Befund] = []
    hk = p.get("haltekurven")
    if not isinstance(hk, list) or len(hk) < 5:
        return [Befund(FEHLER, "haltekurven", "fehlt oder hat weniger als fuenf Stellen.")]
    erfolge = _erfolge_index(andere.get("erfolge") or {})
    vorher_von, vorher_wert = -1, 101
    ids = set()
    for h in hk:
        pfad = f"haltekurven.{h.get('id')}"
        if h.get("id") in ids:
            befunde.append(Befund(FEHLER, pfad, "doppelte ID."))
        ids.add(h.get("id"))
        von, bis, wert = h.get("von_minute"), h.get("bis_minute"), h.get("zielwert_prozent")
        if not all(isinstance(x, (int, float)) for x in (von, bis, wert)) or von >= bis:
            befunde.append(Befund(FEHLER, pfad, "von_minute < bis_minute und zielwert_prozent sind Pflicht."))
            continue
        if von < vorher_von:
            befunde.append(Befund(FEHLER, pfad, "Haltekurven muessen nach von_minute sortiert sein."))
        if wert > vorher_wert:
            befunde.append(Befund(FEHLER, pfad, f"Zielwert steigt ({vorher_wert} -> {wert}); eine Haltekurve faellt nur."))
        vorher_von, vorher_wert = von, wert
        for feld in ("befund_de", "befund_en", "gegenmassnahme_de", "gegenmassnahme_en"):
            if not h.get(feld):
                befunde.append(Befund(FEHLER, pfad, f"'{feld}' fehlt - jede Verluststelle braucht Beleg und Gegenmassnahme."))
        e = erfolge.get(h.get("messung_erfolg"))
        if e is None:
            befunde.append(Befund(FEHLER, pfad, f"Messerfolg '{h.get('messung_erfolg')}' nicht in erfolge.json."))
        elif abs(e.get("erwartete_quote_prozent", wert) - wert) > 5:
            befunde.append(Befund(WARNUNG, pfad, f"Zielwert {wert} weicht von der erwarteten Quote des Erfolgs "
                                                f"({e.get('erwartete_quote_prozent')}) um mehr als 5 Punkte ab."))
    return befunde


# ---------------------------------------------------- taktgeber, ruf, zeitraffer

def pruefe_taktgeber(p: dict, kanon: dict, andere: dict) -> list[Befund]:
    befunde: list[Befund] = []
    t = p.get("taktgeber") or {}
    schnitt = _ids(kanon, "schnittstellen", "name")
    ev_ids = _ids(kanon, "ereignisse")
    for name in ("liquiditaet", "kundenstrom"):
        teil = t.get(name)
        if not isinstance(teil, dict):
            befunde.append(Befund(FEHLER, f"taktgeber.{name}", "fehlt."))
            continue
        if teil.get("schnittstelle") not in schnitt:
            befunde.append(Befund(FEHLER, f"taktgeber.{name}", f"Schnittstelle '{teil.get('schnittstelle')}' nicht im Kanon."))
        for e in teil.get("ereignisse") or []:
            if e not in ev_ids:
                befunde.append(Befund(FEHLER, f"taktgeber.{name}", f"Ereignis '{e}' nicht im Kanon."))
    li = t.get("liquiditaet") or {}
    faktor = (p.get("zeitmodell") or {}).get("marktzeit_faktor", 7)
    monat = ((kanon.get("welt") or {}).get("kalender") or {}).get("tage_pro_monat", 28)
    if li and li.get("zahltag_alle_spieltage") != monat / faktor:
        befunde.append(Befund(FEHLER, "taktgeber.liquiditaet.zahltag_alle_spieltage",
                              f"Ein Marktmonat ({monat} Markttage) dauert {monat / faktor:g} Spieltage."))
    ks = (t.get("kundenstrom") or {}).get("besucher_je_spieltag") or {}
    raenge = sorted(_rangstufen(kanon).items(), key=lambda x: x[1])
    deckel = ((andere.get("preismodell") or {}).get("exploitschutz") or {}).get("kundenstrom_deckel_je_spieltag") or {}
    vorher = (0, 0)
    for rid, _ in raenge:
        w = ks.get(rid)
        if not (isinstance(w, list) and len(w) == 2 and 0 < w[0] <= w[1]):
            befunde.append(Befund(FEHLER, "taktgeber.kundenstrom", f"Rang '{rid}' braucht [min, max] mit 0 < min <= max."))
            continue
        if rid in deckel and w[1] > deckel[rid]:
            befunde.append(Befund(FEHLER, "taktgeber.kundenstrom", f"Rang '{rid}': {w[1]} Besucher ueber dem K1-Deckel {deckel[rid]}."))
        if w[0] < vorher[0] or w[1] < vorher[1]:
            befunde.append(Befund(WARNUNG, "taktgeber.kundenstrom", f"Rang '{rid}' hat weniger Besucher als der Rang davor."))
        vorher = (w[0], w[1])
    return befunde


def pruefe_reputation(p: dict, kanon: dict) -> list[Befund]:
    befunde: list[Befund] = []
    achsen = _ids(kanon, "reputationsachsen")
    schnitt = _ids(kanon, "schnittstellen", "name")
    liste = p.get("reputation") or []
    gefunden = [r.get("reputationsachse") for r in liste if isinstance(r, dict)]
    if sorted(gefunden) != sorted(achsen):
        befunde.append(Befund(FEHLER, "reputation", f"muss jede Kanon-Achse genau einmal behandeln "
                                                    f"({', '.join(sorted(achsen))}), gefunden {gefunden}."))
    for r in liste:
        if r.get("schnittstelle") not in schnitt:
            befunde.append(Befund(FEHLER, f"reputation.{r.get('reputationsachse')}", "Schnittstelle nicht im Kanon."))
        if not (r.get("wirkung_de") and r.get("wirkung_en")):
            befunde.append(Befund(FEHLER, f"reputation.{r.get('reputationsachse')}", "wirkung_de und wirkung_en sind Pflicht."))
    return befunde


def pruefe_zeitraffer(p: dict, kanon: dict) -> list[Befund]:
    befunde: list[Befund] = []
    z = p.get("zeitraffer") or {}
    ev_ids = _ids(kanon, "ereignisse")
    if not z.get("haelt_bei_ereignissen"):
        befunde.append(Befund(FEHLER, "zeitraffer", "haelt_bei_ereignissen fehlt - Zeitraffer muss anhalten."))
    for e in z.get("haelt_bei_ereignissen") or []:
        if e not in ev_ids:
            befunde.append(Befund(FEHLER, "zeitraffer", f"Halteereignis '{e}' nicht im Kanon."))
    if not isinstance(z.get("max_sekunden_ohne_entscheidung"), (int, float)) or z["max_sekunden_ohne_entscheidung"] > 30:
        befunde.append(Befund(FEHLER, "zeitraffer.max_sekunden_ohne_entscheidung", "hoechstens 30 (R10 Regel 19)."))
    return befunde


def pruefe_leerlauf(p: dict) -> list[Befund]:
    befunde: list[Befund] = []
    regeln = p.get("leerlaufregeln")
    if not isinstance(regeln, list) or not regeln:
        return [Befund(FEHLER, "leerlaufregeln", "fehlt.")]
    grenze = (p.get("zeitraffer") or {}).get("max_sekunden_ohne_entscheidung", 30)
    nach_id = {f.get("id"): f for f in p.get("freischaltungen") or [] if isinstance(f, dict)}
    ids, phasen = set(), set()
    for r in regeln:
        pfad = f"leerlaufregeln.{r.get('id')}"
        if r.get("id") in ids:
            befunde.append(Befund(FEHLER, pfad, "doppelte ID."))
        ids.add(r.get("id"))
        if r.get("phase") not in PHASEN:
            befunde.append(Befund(FEHLER, pfad, "phase unbekannt."))
        phasen.add(r.get("phase"))
        if not isinstance(r.get("schwelle_sekunden"), (int, float)) or r["schwelle_sekunden"] > grenze:
            befunde.append(Befund(FEHLER, pfad, f"schwelle_sekunden muss hoechstens {grenze} sein."))
        for feld in ("lage_de", "lage_en", "massnahme_de", "massnahme_en"):
            if not r.get(feld):
                befunde.append(Befund(FEHLER, pfad, f"'{feld}' fehlt."))
        angebote = r.get("angebotene_entscheidungen") or []
        if not angebote:
            befunde.append(Befund(FEHLER, pfad, "bietet keine Entscheidung an - Leerlauf bliebe Leerlauf."))
        for a in angebote:
            f = nach_id.get(a)
            if f is None or f.get("art") != "entscheidung":
                befunde.append(Befund(FEHLER, pfad, f"angebotene Entscheidung '{a}' ist keine Freischaltung der Art 'entscheidung'."))
    for ph in PHASEN:
        if ph not in phasen:
            befunde.append(Befund(WARNUNG, "leerlaufregeln", f"keine Leerlaufregel fuer die Phase '{ph}'."))
    return befunde


def pruefe_spielabschnitte(p: dict, kanon: dict, andere: dict) -> list[Befund]:
    befunde: list[Befund] = []
    sa = p.get("spielabschnitte")
    if not isinstance(sa, list) or len(sa) != 3:
        return [Befund(FEHLER, "spielabschnitte", "verlangt genau drei: Fruehspiel, Mittelspiel, Spaetspiel.")]
    raenge = sorted(_rangstufen(kanon).items(), key=lambda x: x[1])
    alle = [r for ab in sa for r in ab.get("raenge") or []]
    if alle != [r for r, _ in raenge]:
        befunde.append(Befund(FEHLER, "spielabschnitte", "die Raenge muessen alle Kanon-Raenge genau einmal in Reihenfolge abdecken."))
    akte_ids = [a.get("id") for a in ((andere.get("quests") or {}).get("hauptquest") or {}).get("akte", []) or []]
    alle_akte = [a for ab in sa for a in ab.get("akte") or []]
    if alle_akte != akte_ids:
        befunde.append(Befund(FEHLER, "spielabschnitte", "die Akte muessen alle Akte der Hauptquest in Reihenfolge abdecken."))
    ref = {s.get("id"): s for s in ((andere.get("preismodell") or {}).get("fortschritt_referenz") or {}).get("stufen", [])}
    vorher_bis = 0
    for i, ab in enumerate(sa):
        pfad = f"spielabschnitte.{ab.get('id')}"
        if ab.get("stufe") != i + 1:
            befunde.append(Befund(FEHLER, pfad, f"stufe muss {i + 1} sein."))
        st = ab.get("stunden") or [0, 0]
        if st[0] != vorher_bis or st[1] <= st[0]:
            befunde.append(Befund(FEHLER, pfad, "stunden muessen lueckenlos aufsteigen."))
        vorher_bis = st[1]
        bestand = ab.get("bestand_fahrzeuge") or [0, 0]
        plaetze = max((ref.get(r, {}).get("stellplaetze", 0) * ref.get(r, {}).get("standorte", 1)
                       for r in ab.get("raenge") or []), default=0)
        toleranz = ab.get("zusatzplaetze_ohne_rang", 0)
        if plaetze and bestand[1] > plaetze + toleranz:
            befunde.append(Befund(WARNUNG, pfad, f"Bestand bis {bestand[1]} ueber den Stellplaetzen aus K1 ({plaetze}"
                                                f"{f' plus {toleranz} ohne Rang' if toleranz else ''})."))
    # Der Wechsel in Mittel- und Spaetspiel wird gemeldet
    for ab in sa[1:]:
        erster = (ab.get("raenge") or [None])[0]
        f = next((f for f in p.get("freischaltungen") or [] if isinstance(f, dict) and f.get("erreicht_rang") == erster), None)
        if f is None:
            befunde.append(Befund(FEHLER, f"spielabschnitte.{ab.get('id')}", f"keine Freischaltung erreicht Rang '{erster}'."))
        elif "spielabschnitt_erreicht" not in (f.get("liefert_ereignisse") or []):
            befunde.append(Befund(WARNUNG, f"spielabschnitte.{ab.get('id')}",
                                  f"'{f.get('id')}' meldet den Abschnittswechsel nicht (spielabschnitt_erreicht)."))
    return befunde


def pruefe_schwierigkeit(p: dict, kanon: dict) -> list[Befund]:
    befunde: list[Befund] = []
    sg = p.get("schwierigkeitsgrade")
    if not isinstance(sg, list):
        return [Befund(FEHLER, "schwierigkeitsgrade", "fehlt.")]
    kanon_grade = [h.get("id") for h in kanon.get("haertegrade", []) if isinstance(h, dict)]
    gefunden = [s.get("haertegrad") for s in sg if isinstance(s, dict)]
    if sorted(gefunden) != sorted(kanon_grade):
        befunde.append(Befund(FEHLER, "schwierigkeitsgrade", f"muss jeden Kanon-Haertegrad genau einmal enthalten "
                                                            f"({', '.join(kanon_grade)})."))
    standard = [s.get("haertegrad") for s in sg if s.get("standard")]
    if standard != ["standard"]:
        befunde.append(Befund(FEHLER, "schwierigkeitsgrade", f"genau 'standard' ist Standard, gefunden {standard}."))
    regeln = {s.get("haertegrad"): s.get("regeln") or {} for s in sg if isinstance(s, dict)}
    pflicht = ("liquiditaetswarnung_vorlauf_spieltage", "zahlungsunfaehigkeit_folge", "kredit_erlaubt",
               "kredit_frist_mit_scheitern", "festanstellung_erlaubt", "reklamation_gewicht",
               "kundengeduld_faktor", "feste_startlage", "erfolge_moeglich")
    for g, r in regeln.items():
        for feld in pflicht:
            if feld not in r:
                befunde.append(Befund(FEHLER, f"schwierigkeitsgrade.{g}", f"Regel '{feld}' fehlt."))
        if r.get("erfolge_moeglich") is not True:
            befunde.append(Befund(FEHLER, f"schwierigkeitsgrade.{g}", "kein Haertegrad sperrt Erfolge."))
        if r.get("liquiditaetswarnung_vorlauf_spieltage", 0) < 1:
            befunde.append(Befund(FEHLER, f"schwierigkeitsgrade.{g}", "Liquiditaetswarnung braucht mindestens einen Spieltag Vorlauf."))
    reihe = [g for g in ("ruhig", "standard", "haendler") if g in regeln]
    for a, b in zip(reihe, reihe[1:]):
        if regeln[a].get("liquiditaetswarnung_vorlauf_spieltage", 0) < regeln[b].get("liquiditaetswarnung_vorlauf_spieltage", 0):
            befunde.append(Befund(FEHLER, "schwierigkeitsgrade", f"'{a}' warnt spaeter als '{b}'."))
    # Funktionen, die ein Haertegrad verbietet, duerfen dort nicht freigeschaltet werden.
    for f in p.get("freischaltungen") or []:
        if not isinstance(f, dict):
            continue
        liefert = set(f.get("liefert_ereignisse") or [])
        aus = set(f.get("nicht_in_haertegraden") or [])
        for g, r in regeln.items():
            if r.get("kredit_erlaubt") is False and "kredit_angefragt" in liefert and g not in aus:
                befunde.append(Befund(FEHLER, f"freischaltungen.{f.get('id')}", f"Kredit im Haertegrad '{g}', der keinen erlaubt."))
            if r.get("festanstellung_erlaubt") is False and "mitarbeiter_eingestellt" in liefert and g not in aus:
                befunde.append(Befund(FEHLER, f"freischaltungen.{f.get('id')}", f"Festanstellung im Haertegrad '{g}', der keine erlaubt."))
    return befunde


# -------------------------------------------------------------------- gesamt

def pruefe_pacing(basis: str) -> tuple[list[Befund], dict | None]:
    p, kanon, andere, befunde = lade_alles(basis)
    if p is None:
        return befunde, None
    befunde.extend(pruefe_kopf(p, kanon))
    befunde.extend(pruefe_zeitmodell(p, kanon))
    befunde.extend(pruefe_freischaltungen(p, kanon, andere))
    befunde.extend(pruefe_abschnitte(p, kanon))
    befunde.extend(pruefe_tagesphasen(p, kanon))
    befunde.extend(pruefe_rhythmen(p, kanon))
    befunde.extend(pruefe_zielstapel(p, kanon, andere))
    befunde.extend(pruefe_haltekurven(p, andere))
    befunde.extend(pruefe_taktgeber(p, kanon, andere))
    befunde.extend(pruefe_reputation(p, kanon))
    befunde.extend(pruefe_zeitraffer(p, kanon))
    befunde.extend(pruefe_leerlauf(p))
    befunde.extend(pruefe_spielabschnitte(p, kanon, andere))
    befunde.extend(pruefe_schwierigkeit(p, kanon))
    return befunde, p


def planzeilen(p: dict, bis_minute: float = 120) -> list[str]:
    """Freischaltplan als Textzeilen (fuer --plan und das Kapitel)."""
    zeilen = [f"{'Minute':>7} {'Tag':>4}  {'Phase':<7} {'Art':<12} ID"]
    for f in _sortiert(p.get("freischaltungen") or []):
        if f["minute"] > bis_minute:
            break
        zeilen.append(f"{f['minute']:>7.1f} {f.get('spieltag', 0):>4}  {f.get('phase', ''):<7} {f.get('art', ''):<12} {f.get('id')}")
    return zeilen


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="Prueft daten/pacing.json (K6).")
    ap.add_argument("--basis", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    ap.add_argument("--kurz", action="store_true")
    ap.add_argument("--streng", action="store_true")
    ap.add_argument("--plan", action="store_true")
    args = ap.parse_args(argv)
    befunde, p = pruefe_pacing(args.basis)
    if args.plan and p is not None:
        print("\n".join(planzeilen(p)))
        print()
    fehler = [b for b in befunde if b.stufe == FEHLER]
    warn = [b for b in befunde if b.stufe == WARNUNG]
    hinw = [b for b in befunde if b.stufe == HINWEIS]
    if not args.kurz:
        for gruppe, name in ((fehler, "FEHLER"), (warn, "WARNUNG"), (hinw, "HINWEIS")):
            if gruppe:
                print(f"{name} ({len(gruppe)}):")
                for b in gruppe:
                    print(b.zeile())
    print("-" * 100)
    schlecht = bool(fehler) or (args.streng and bool(warn))
    print(f"{'FEHLER GEFUNDEN' if schlecht else 'IN ORDNUNG'}: {len(fehler)} Fehler, {len(warn)} Warnungen, "
          f"{len(hinw)} Hinweise (daten/pacing.json).")
    return 1 if schlecht else 0


if __name__ == "__main__":
    sys.exit(main())
