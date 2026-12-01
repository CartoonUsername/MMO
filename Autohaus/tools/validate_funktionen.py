#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer daten/funktionen.json (Kapitel K7: Funktionskatalog).

Was dieses Skript prueft:
  1. Datei: echtes UTF-8 ohne BOM, LF, gueltiges JSON, Kopffelder und Pflichtbloecke.
  2. Funktionen: Pflichtfelder, gueltige Werte fuer Meilenstein, Prioritaet, Bereich und Stand,
     IDs nach Kanon-Muster, eindeutig und ohne Doppelung mit IDs aus dem Kanon (samt
     Vorschlagsdateien) und aus den anderen Datendateien in daten/.
  3. Kapitel: jedes genannte Kapitel existiert als Datei (docs/kapitel/<Kennung>-*.md oder eines der
     Grunddokumente VORGABEN, KONZEPT, ENTSCHEIDUNGEN, SYNTHESE in docs/).
  4. Abhaengigkeiten: existieren, keine Selbst- oder Doppelnennung, keine Zyklen, keine Funktion
     haengt an einer Funktion eines spaeteren Meilensteins; eine Muss-Funktion haengt nie an einer
     Kann-Funktion (FEHLER) und moeglichst nicht an einer Soll-Funktion (WARNUNG).
  5. Abnahme: jede Muss-Funktion hat ein Abnahmekriterium mit mindestens sechs Woertern und einer
     Zahl oder einem Pruefwerkzeug; Soll und Kann ohne Kriterium sind ein HINWEIS.
  6. Arbeitspakete: jeder Verweis existiert in daten/meilensteine.json und gehoert zum selben
     Meilenstein.
  7. Kritischer Pfad: endet beim Ziel, jede Kante ist eine echte Abhaengigkeit, und die Kette ist so
     lang wie die laengste Kette zum Ziel.
  8. Widersprueche, Entscheidungen, Vorbilder: Pflichtfelder, Kapitel existieren, Verweise auf
     Funktionen existieren, Urteile aus der erlaubten Liste.

Befundstufen: FEHLER (Exit 1), WARNUNG (Exit 0, mit --streng 1), HINWEIS.

Aufruf:
    python3 tools/validate_funktionen.py              # pruefen, mit Uebersicht
    python3 tools/validate_funktionen.py --kurz       # nur Befunde und Ergebniszeile
    python3 tools/validate_funktionen.py --streng     # Warnungen zaehlen wie Fehler
    python3 tools/validate_funktionen.py --markdown   # Funktionstabellen fuer K7 ausgeben
    python3 tools/validate_funktionen.py --basis /pfad

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import glob
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import ID_MUSTER, KanonFehler, lade_kanon  # noqa: E402

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

DATEI = os.path.join("daten", "funktionen.json")
MEILENSTEINE_DATEI = os.path.join("daten", "meilensteine.json")
KAPITEL_ORDNER = os.path.join("docs", "kapitel")
EIGENES_KAPITEL = "K7"

KOPFFELDER = ("kapitel", "version", "regelversion", "stand", "_hinweis", "_status")
PFLICHTBLOECKE = ("meilenstein_reihenfolge", "prioritaeten", "katalogbereiche", "staende", "funktionen",
                  "kritischer_pfad", "widersprueche", "entscheidungen", "vorbilder")
FUNKTION_PFLICHT = ("id", "name_de", "name_en", "kapitel", "katalogbereich", "meilenstein", "prioritaet",
                    "abhaengigkeiten", "beschreibung", "abnahmekriterium", "stand", "arbeitspaket")
WIDERSPRUCH_PFLICHT = ("id", "kapitel_a", "kapitel_b", "beschreibung", "vorschlag",
                       "blockiert_meilenstein", "funktionen")
ENTSCHEIDUNG_PFLICHT = ("id", "frage", "quelle", "blockiert_meilenstein", "standard", "funktionen")
VORBILD_PFLICHT = ("id", "vorbild", "funktion", "urteil", "funktionen", "beleg", "begruendung")
URTEILE = ("haben", "besser", "bewusst_nicht")
PRIO_RANG = {"muss": 0, "soll": 1, "kann": 2}

# Grunddokumente ausserhalb von docs/kapitel/, die als "Kapitel" genannt werden duerfen.
GRUNDDOKUMENTE = {
    "VORGABEN": os.path.join("docs", "INHABER-VORGABEN.md"),
    "KONZEPT": os.path.join("docs", "KONZEPT.md"),
    "ENTSCHEIDUNGEN": os.path.join("docs", "ENTSCHEIDUNGEN-OFFEN.md"),
    "SYNTHESE": os.path.join("docs", "RECHERCHE-SYNTHESE.md"),
}

MIN_WOERTER_ABNAHME = 6
PRUEFWERKZEUG = re.compile(r"(validate_\w+|preissim|verhandlungssim|replay|golden|test|bot|spieltest|"
                           r"bildmodus|pruefsumme|prüfsumme|kontrast|steamworks|messung)", re.IGNORECASE)


class Befund:
    def __init__(self, stufe: str, ort: str, text: str):
        self.stufe, self.ort, self.text = stufe, ort, text

    def __repr__(self) -> str:
        return f"{self.stufe} {self.ort}: {self.text}"


# ------------------------------------------------------------------------------ Hilfen

def lies_json_roh(pfad: str) -> tuple[object | None, list[Befund]]:
    ort = os.path.basename(pfad)
    try:
        with open(pfad, "rb") as fh:
            roh = fh.read()
    except OSError as e:
        return None, [Befund(FEHLER, ort, f"nicht lesbar: {e}")]
    befunde: list[Befund] = []
    if roh.startswith(b"\xef\xbb\xbf"):
        befunde.append(Befund(FEHLER, ort, "beginnt mit BOM; verlangt ist UTF-8 ohne BOM."))
    if b"\r" in roh:
        befunde.append(Befund(FEHLER, ort, "enthaelt CR; verlangt sind LF-Zeilenenden."))
    try:
        text = roh.decode("utf-8")
    except UnicodeDecodeError as e:
        return None, befunde + [Befund(FEHLER, ort, f"kein gueltiges UTF-8: {e}")]
    try:
        return json.loads(text.lstrip("﻿")), befunde
    except json.JSONDecodeError as e:
        return None, befunde + [Befund(FEHLER, ort, f"kein gueltiges JSON: {e}")]


def alle_ids(obj, gesammelt: set | None = None) -> set:
    gesammelt = set() if gesammelt is None else gesammelt
    if isinstance(obj, dict):
        if isinstance(obj.get("id"), str):
            gesammelt.add(obj["id"])
        for wert in obj.values():
            alle_ids(wert, gesammelt)
    elif isinstance(obj, list):
        for wert in obj:
            alle_ids(wert, gesammelt)
    return gesammelt


def liste(daten: dict, schluessel: str) -> list:
    wert = daten.get(schluessel)
    return wert if isinstance(wert, list) else []


def _text(wert) -> bool:
    return isinstance(wert, str) and wert.strip() != ""


def kapitel_datei(basis: str, kennung: str) -> str | None:
    """Pfad der Kapiteldatei zu einer Kennung oder None. Genau ein Treffer ist verlangt."""
    if not isinstance(kennung, str) or not kennung:
        return None
    if kennung in GRUNDDOKUMENTE:
        pfad = os.path.join(basis, GRUNDDOKUMENTE[kennung])
        return pfad if os.path.isfile(pfad) else None
    # Bindestrich hinter der Kennung trennt K1 von K10.
    treffer = sorted(glob.glob(os.path.join(basis, KAPITEL_ORDNER, glob.escape(kennung) + "-*.md")))
    return treffer[0] if len(treffer) == 1 else None


def finde_zyklus(kanten: dict[str, list[str]]) -> list[str] | None:
    farbe: dict[str, int] = {}
    stapel: list[str] = []

    def besuche(knoten: str) -> list[str] | None:
        farbe[knoten] = 1
        stapel.append(knoten)
        for nach in kanten.get(knoten, []):
            if nach not in kanten:
                continue
            if farbe.get(nach) == 1:
                return stapel[stapel.index(nach):] + [nach]
            if farbe.get(nach, 0) == 0:
                gefunden = besuche(nach)
                if gefunden:
                    return gefunden
        stapel.pop()
        farbe[knoten] = 2
        return None

    for k in sorted(kanten):
        if farbe.get(k, 0) == 0:
            gefunden = besuche(k)
            if gefunden:
                return gefunden
    return None


def laengste_kette(kanten: dict[str, list[str]], ziel: str) -> list[str]:
    """Laengste Abhaengigkeitskette (nach Knotenzahl) bis zum Ziel. Setzt Zyklenfreiheit voraus."""
    memo: dict[str, list[str]] = {}

    def lauf(n: str) -> list[str]:
        if n in memo:
            return memo[n]
        beste: list[str] = []
        for d in kanten.get(n, []):
            if d in kanten:
                k = lauf(d)
                if len(k) > len(beste):
                    beste = k
        memo[n] = beste + [n]
        return memo[n]

    return lauf(ziel) if ziel in kanten else []


def arbeitspakete_laden(basis: str) -> dict[str, str] | None:
    """Arbeitspaket-ID -> Meilensteinkuerzel aus meilensteine.json, oder None, wenn die Datei fehlt."""
    pfad = os.path.join(basis, MEILENSTEINE_DATEI)
    if not os.path.isfile(pfad):
        return None
    obj, _ = lies_json_roh(pfad)
    if not isinstance(obj, dict):
        return None
    aus: dict[str, str] = {}
    for m in liste(obj, "meilensteine"):
        if isinstance(m, dict):
            for ap in liste(m, "arbeitspakete"):
                if isinstance(ap, dict) and isinstance(ap.get("id"), str):
                    aus[ap["id"]] = m.get("kuerzel", "")
    return aus


def fremde_ids_laden(basis: str) -> set:
    try:
        ids = alle_ids(lade_kanon(basis))
    except KanonFehler:
        ids = set()
    ordner = os.path.join(basis, "daten")
    for name in sorted(os.listdir(ordner)):
        if name.endswith(".json") and name not in ("kanon.json", "funktionen.json"):
            obj, _ = lies_json_roh(os.path.join(ordner, name))
            if obj is not None:
                alle_ids(obj, ids)
    return ids


# ------------------------------------------------------------------------------ Pruefungen

def pruefe_kopf(daten: dict) -> list[Befund]:
    befunde = []
    for feld in KOPFFELDER:
        if feld not in daten:
            befunde.append(Befund(FEHLER, "(Kopf)", f"Kopffeld '{feld}' fehlt."))
    for block in PFLICHTBLOECKE:
        if block not in daten:
            befunde.append(Befund(FEHLER, "(Kopf)", f"Pflichtblock '{block}' fehlt."))
    if daten.get("kapitel") not in (None, EIGENES_KAPITEL):
        befunde.append(Befund(WARNUNG, "(Kopf)", f"kapitel ist '{daten.get('kapitel')}', erwartet "
                                                 f"'{EIGENES_KAPITEL}'."))
    status = str(daten.get("_status", ""))
    if "VORSCHLAG" not in status.upper() or "PLATZHALTER" not in status.upper():
        befunde.append(Befund(WARNUNG, "(Kopf)", "_status nennt nicht VORSCHLAG und PLATZHALTER."))
    return befunde


def _kapitel_pruefen(basis: str, werte: list, ort: str, befunde: list[Befund]) -> None:
    for k in werte:
        if kapitel_datei(basis, k) is None:
            befunde.append(Befund(FEHLER, ort, f"Kapitel '{k}' existiert nicht als Datei "
                                               f"(docs/kapitel/{k}-*.md oder Grunddokument)."))


def pruefe_funktionen(daten: dict, basis: str, fremde_ids: set,
                      arbeitspakete: dict[str, str] | None) -> list[Befund]:
    befunde: list[Befund] = []
    reihenfolge = liste(daten, "meilenstein_reihenfolge")
    rang = {m: i for i, m in enumerate(reihenfolge)}
    prios = set(liste(daten, "prioritaeten")) or set(PRIO_RANG)
    bereiche = daten.get("katalogbereiche") if isinstance(daten.get("katalogbereiche"), dict) else {}
    staende = set(liste(daten, "staende"))

    funktionen = [f for f in liste(daten, "funktionen") if isinstance(f, dict)]
    if not funktionen:
        befunde.append(Befund(FEHLER, "funktionen", "keine Funktionen."))
    gesehen: set[str] = set()
    index: dict[str, dict] = {}
    for n, f in enumerate(funktionen):
        fid = f.get("id")
        ort = f"funktionen[{n}] {fid}" if isinstance(fid, str) else f"funktionen[{n}]"
        for feld in FUNKTION_PFLICHT:
            if feld not in f:
                befunde.append(Befund(FEHLER, ort, f"Pflichtfeld '{feld}' fehlt."))
        if not isinstance(fid, str) or not ID_MUSTER.match(fid):
            befunde.append(Befund(FEHLER, ort, f"ID {fid!r} entspricht nicht dem Kanon-Muster."))
            continue
        if fid in gesehen:
            befunde.append(Befund(FEHLER, ort, "ID doppelt in der Datei."))
            continue
        gesehen.add(fid)
        index[fid] = f
        if fid in fremde_ids:
            befunde.append(Befund(FEHLER, ort, "ID kommt bereits im Kanon oder in einer anderen "
                                               "Datendatei vor."))
        for feld in ("name_de", "name_en", "beschreibung"):
            if feld in f and not _text(f.get(feld)):
                befunde.append(Befund(FEHLER, ort, f"'{feld}' ist leer."))
        kap = f.get("kapitel")
        if not isinstance(kap, list) or not kap:
            befunde.append(Befund(FEHLER, ort, "'kapitel' muss eine nicht leere Liste sein."))
        else:
            _kapitel_pruefen(basis, kap, ort, befunde)
        if f.get("meilenstein") not in rang:
            befunde.append(Befund(FEHLER, ort, f"unbekannter Meilenstein {f.get('meilenstein')!r}."))
        if f.get("prioritaet") not in prios:
            befunde.append(Befund(FEHLER, ort, f"unbekannte Prioritaet {f.get('prioritaet')!r}."))
        if f.get("katalogbereich") not in bereiche:
            befunde.append(Befund(FEHLER, ort, f"unbekannter Katalogbereich {f.get('katalogbereich')!r}."))
        if staende and f.get("stand") not in staende:
            befunde.append(Befund(FEHLER, ort, f"unbekannter Stand {f.get('stand')!r}."))
        if not isinstance(f.get("abhaengigkeiten", []), list):
            befunde.append(Befund(FEHLER, ort, "'abhaengigkeiten' muss eine Liste sein."))
        # Abnahme
        abn = f.get("abnahmekriterium", "")
        if not isinstance(abn, str):
            befunde.append(Befund(FEHLER, ort, "'abnahmekriterium' muss Text sein."))
            abn = ""
        if f.get("prioritaet") == "muss":
            if not abn.strip():
                befunde.append(Befund(FEHLER, ort, "Muss-Funktion ohne Abnahmekriterium."))
            else:
                woerter = re.findall(r"\w+", abn)
                if len(woerter) < MIN_WOERTER_ABNAHME:
                    befunde.append(Befund(FEHLER, ort, f"Abnahmekriterium zu kurz ({len(woerter)} "
                                                       f"Woerter, mindestens {MIN_WOERTER_ABNAHME})."))
                elif not re.search(r"\d", abn) and not PRUEFWERKZEUG.search(abn):
                    befunde.append(Befund(FEHLER, ort, "Abnahmekriterium nennt weder eine Zahl noch "
                                                       "ein Pruefwerkzeug und ist so nicht pruefbar."))
        elif not abn.strip():
            befunde.append(Befund(HINWEIS, ort, f"{f.get('prioritaet')}-Funktion ohne "
                                                f"Abnahmekriterium."))
        # Arbeitspaket
        ap = f.get("arbeitspaket", "")
        if arbeitspakete is not None and isinstance(ap, str):
            if ap:
                if ap not in arbeitspakete:
                    befunde.append(Befund(FEHLER, ort, f"Arbeitspaket '{ap}' fehlt in "
                                                       f"meilensteine.json."))
                elif arbeitspakete[ap] != f.get("meilenstein"):
                    befunde.append(Befund(WARNUNG, ort, f"Arbeitspaket '{ap}' gehoert zu "
                                                        f"{arbeitspakete[ap]}, die Funktion zu "
                                                        f"{f.get('meilenstein')}."))
            elif f.get("meilenstein") in ("M1", "M2", "M3", "M4", "M5", "M6"):
                befunde.append(Befund(WARNUNG, ort, "kein Arbeitspaket aus meilensteine.json genannt."))

    # Abhaengigkeiten
    kanten: dict[str, list[str]] = {}
    for fid, f in index.items():
        deps = f.get("abhaengigkeiten") if isinstance(f.get("abhaengigkeiten"), list) else []
        kanten[fid] = [d for d in deps if isinstance(d, str)]
        ort = f"funktion {fid}"
        if len(set(kanten[fid])) != len(kanten[fid]):
            befunde.append(Befund(FEHLER, ort, "Abhaengigkeit doppelt genannt."))
        for d in kanten[fid]:
            if d == fid:
                befunde.append(Befund(FEHLER, ort, "haengt von sich selbst ab."))
                continue
            if d not in index:
                befunde.append(Befund(FEHLER, ort, f"unbekannte Abhaengigkeit '{d}'."))
                continue
            ziel = index[d]
            if f.get("meilenstein") in rang and ziel.get("meilenstein") in rang:
                if rang[ziel["meilenstein"]] > rang[f["meilenstein"]]:
                    befunde.append(Befund(FEHLER, ort, f"haengt an '{d}' aus dem spaeteren Meilenstein "
                                                       f"{ziel['meilenstein']} (eigener: "
                                                       f"{f['meilenstein']})."))
            if f.get("prioritaet") == "muss" and ziel.get("prioritaet") == "kann":
                befunde.append(Befund(FEHLER, ort, f"Muss-Funktion haengt an Kann-Funktion '{d}'."))
            elif f.get("prioritaet") == "muss" and ziel.get("prioritaet") == "soll":
                befunde.append(Befund(WARNUNG, ort, f"Muss-Funktion haengt an Soll-Funktion '{d}'."))
    zyklus = finde_zyklus(kanten)
    if zyklus:
        befunde.append(Befund(FEHLER, "abhaengigkeiten", "Zyklus: " + " -> ".join(zyklus)))

    # Jeder Meilenstein M1 bis M6 hat mindestens eine Muss-Funktion
    for m in reihenfolge:
        if m.startswith("M") and not any(f.get("meilenstein") == m and f.get("prioritaet") == "muss"
                                         for f in index.values()):
            befunde.append(Befund(WARNUNG, "funktionen", f"Meilenstein {m} hat keine Muss-Funktion."))

    # Kritischer Pfad
    kp = daten.get("kritischer_pfad")
    if isinstance(kp, dict) and not zyklus:
        ziel = kp.get("ziel")
        kette = kp.get("kette") if isinstance(kp.get("kette"), list) else []
        if ziel not in index:
            befunde.append(Befund(FEHLER, "kritischer_pfad", f"Ziel {ziel!r} ist keine Funktion."))
        elif not kette or kette[-1] != ziel:
            befunde.append(Befund(FEHLER, "kritischer_pfad", "Kette endet nicht beim Ziel."))
        else:
            for vor, nach in zip(kette, kette[1:]):
                if nach not in index or vor not in kanten.get(nach, []):
                    befunde.append(Befund(FEHLER, "kritischer_pfad",
                                          f"'{nach}' haengt nicht von '{vor}' ab."))
            if kette[0] in index and kanten.get(kette[0]):
                befunde.append(Befund(FEHLER, "kritischer_pfad",
                                      f"Kette beginnt bei '{kette[0]}', das selbst Abhaengigkeiten hat."))
            soll = laengste_kette(kanten, ziel)
            if len(kette) != len(soll):
                befunde.append(Befund(FEHLER, "kritischer_pfad",
                                      f"Kette hat {len(kette)} Glieder, die laengste Kette zum Ziel hat "
                                      f"{len(soll)}: " + " -> ".join(soll)))
    elif not isinstance(kp, dict):
        befunde.append(Befund(FEHLER, "kritischer_pfad", "fehlt oder ist kein Objekt."))

    # Abdeckung: jedes Kapitel kommt im Katalog vor
    genannt = {k for f in index.values() for k in (f.get("kapitel") or []) if isinstance(k, str)}
    for pfad in sorted(glob.glob(os.path.join(basis, KAPITEL_ORDNER, "*-*.md"))):
        kennung = os.path.basename(pfad).split("-", 1)[0]
        if kennung != EIGENES_KAPITEL and kennung not in genannt:
            befunde.append(Befund(HINWEIS, "funktionen", f"Kapitel {kennung} wird von keiner "
                                                         f"Funktion genannt."))
    return befunde


def _verweise(ort: str, werte, index: set, befunde: list[Befund], pflicht: bool) -> None:
    if not isinstance(werte, list):
        befunde.append(Befund(FEHLER, ort, "'funktionen' muss eine Liste sein."))
        return
    if pflicht and not werte:
        befunde.append(Befund(FEHLER, ort, "nennt keine Funktion."))
    for w in werte:
        if w not in index:
            befunde.append(Befund(FEHLER, ort, f"unbekannte Funktion '{w}'."))


def pruefe_listen(daten: dict, basis: str, fremde_ids: set) -> list[Befund]:
    befunde: list[Befund] = []
    funktions_ids = {f.get("id") for f in liste(daten, "funktionen") if isinstance(f, dict)}
    rang = set(liste(daten, "meilenstein_reihenfolge"))
    gesehen: set = set(funktions_ids)
    for block, pflicht in (("widersprueche", WIDERSPRUCH_PFLICHT), ("entscheidungen", ENTSCHEIDUNG_PFLICHT),
                           ("vorbilder", VORBILD_PFLICHT)):
        eintraege = liste(daten, block)
        if not eintraege:
            befunde.append(Befund(FEHLER, block, "Liste ist leer."))
        for n, e in enumerate(eintraege):
            if not isinstance(e, dict):
                befunde.append(Befund(FEHLER, f"{block}[{n}]", "kein Objekt."))
                continue
            eid = e.get("id")
            ort = f"{block}[{n}] {eid}"
            for feld in pflicht:
                if feld not in e:
                    befunde.append(Befund(FEHLER, ort, f"Pflichtfeld '{feld}' fehlt."))
                elif feld not in ("funktionen",) and isinstance(e[feld], str) and not e[feld].strip():
                    befunde.append(Befund(FEHLER, ort, f"'{feld}' ist leer."))
            if not isinstance(eid, str) or not ID_MUSTER.match(eid):
                befunde.append(Befund(FEHLER, ort, f"ID {eid!r} entspricht nicht dem Kanon-Muster."))
            elif eid in gesehen:
                befunde.append(Befund(FEHLER, ort, "ID doppelt in der Datei."))
            else:
                gesehen.add(eid)
                if eid in fremde_ids:
                    befunde.append(Befund(FEHLER, ort, "ID kommt bereits im Kanon oder in einer anderen "
                                                       "Datendatei vor."))
            if "blockiert_meilenstein" in pflicht and e.get("blockiert_meilenstein") not in rang:
                befunde.append(Befund(FEHLER, ort, f"unbekannter Meilenstein "
                                                   f"{e.get('blockiert_meilenstein')!r}."))
            if block == "widersprueche":
                a, b = e.get("kapitel_a"), e.get("kapitel_b")
                _kapitel_pruefen(basis, [a, b], ort, befunde)
                if a == b:
                    befunde.append(Befund(FEHLER, ort, "kapitel_a und kapitel_b sind gleich; ein "
                                                       "Widerspruch braucht zwei Seiten."))
            if block == "vorbilder":
                urteil = e.get("urteil")
                if urteil not in URTEILE:
                    befunde.append(Befund(FEHLER, ort, f"Urteil {urteil!r} nicht in {URTEILE}."))
                _verweise(ort, e.get("funktionen", []), funktions_ids, befunde,
                          pflicht=urteil in ("haben", "besser"))
            else:
                _verweise(ort, e.get("funktionen", []), funktions_ids, befunde, pflicht=True)
    return befunde


def pruefe_daten(daten: dict, basis: str, fremde_ids: set,
                 arbeitspakete: dict[str, str] | None) -> list[Befund]:
    befunde = pruefe_kopf(daten)
    befunde.extend(pruefe_funktionen(daten, basis, fremde_ids, arbeitspakete))
    befunde.extend(pruefe_listen(daten, basis, fremde_ids))
    return befunde


def pruefe_katalog(basis: str) -> tuple[list[Befund], dict | None]:
    daten, befunde = lies_json_roh(os.path.join(basis, DATEI))
    if not isinstance(daten, dict):
        if daten is not None:
            befunde.append(Befund(FEHLER, DATEI, "oberste Ebene ist kein Objekt."))
        return befunde, None
    befunde.extend(pruefe_daten(daten, basis, fremde_ids_laden(basis), arbeitspakete_laden(basis)))
    return befunde, daten


# ------------------------------------------------------------------------------ Ausgabe

def uebersicht(daten: dict) -> str:
    funktionen = [f for f in liste(daten, "funktionen") if isinstance(f, dict)]
    reihen = []
    reihen.append(f"{'Meilenstein':12s} {'muss':>5s} {'soll':>5s} {'kann':>5s} {'gesamt':>7s}")
    for m in liste(daten, "meilenstein_reihenfolge"):
        z = [sum(1 for f in funktionen if f.get("meilenstein") == m and f.get("prioritaet") == p)
             for p in ("muss", "soll", "kann")]
        reihen.append(f"{m:12s} {z[0]:5d} {z[1]:5d} {z[2]:5d} {sum(z):7d}")
    reihen.append("")
    bereiche = daten.get("katalogbereiche") if isinstance(daten.get("katalogbereiche"), dict) else {}
    for b in bereiche:
        n = sum(1 for f in funktionen if f.get("katalogbereich") == b)
        reihen.append(f"  {b:12s} {n:4d}")
    kp = daten.get("kritischer_pfad") or {}
    reihen.append("")
    reihen.append("Kritischer Pfad: " + " -> ".join(kp.get("kette", [])))
    reihen.append(f"Widersprueche: {len(liste(daten, 'widersprueche'))}, Entscheidungen: "
                  f"{len(liste(daten, 'entscheidungen'))}, Vorbilder: {len(liste(daten, 'vorbilder'))}")
    return "\n".join(reihen)


def markdown_tabellen(daten: dict) -> str:
    """Funktionstabellen je Bereich, wie sie in K7 Abschnitt 3 stehen."""
    funktionen = [f for f in liste(daten, "funktionen") if isinstance(f, dict)]
    rang = {m: i for i, m in enumerate(liste(daten, "meilenstein_reihenfolge"))}
    bereiche = daten.get("katalogbereiche") if isinstance(daten.get("katalogbereiche"), dict) else {}
    teile = []
    for nr, (b, titel) in enumerate(bereiche.items(), start=1):
        zeilen = sorted((f for f in funktionen if f.get("katalogbereich") == b),
                        key=lambda f: (rang.get(f.get("meilenstein"), 99), PRIO_RANG.get(f.get("prioritaet"), 9)))
        teile.append(f"### 3.{nr} {titel} ({len(zeilen)})\n")
        teile.append("| ID | Name | Kapitel | Kurzbeschreibung | M | Prio | Abhängig von | Abnahme |")
        teile.append("|---|---|---|---|---|---|---|---|")
        for f in zeilen:
            deps = ", ".join(d.removeprefix("fn_") for d in f.get("abhaengigkeiten", [])) or "–"
            abn = f.get("abnahmekriterium") or "– (nach 1.0 festzulegen)"
            m = "n. 1.0" if f.get("meilenstein") == "nach_1_0" else f.get("meilenstein")
            teile.append(f"| `{f['id'].removeprefix('fn_')}` | {f.get('name_de')} | "
                         f"{', '.join(f.get('kapitel', []))} | {f.get('beschreibung')} | {m} | "
                         f"{f.get('prioritaet')} | {deps} | {abn} |")
        teile.append("")
    return "\n".join(teile)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--basis", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    ap.add_argument("--kurz", action="store_true")
    ap.add_argument("--streng", action="store_true")
    ap.add_argument("--markdown", action="store_true")
    args = ap.parse_args(argv)
    befunde, daten = pruefe_katalog(args.basis)
    if args.markdown and daten is not None:
        print(markdown_tabellen(daten))
        return 0
    for b in befunde:
        print(f"  {b.stufe:7s} {b.ort}  {b.text}")
    if daten is not None and not args.kurz:
        print("-" * 72)
        print(uebersicht(daten))
    f = sum(1 for b in befunde if b.stufe == FEHLER)
    w = sum(1 for b in befunde if b.stufe == WARNUNG)
    h = sum(1 for b in befunde if b.stufe == HINWEIS)
    n = len(liste(daten, "funktionen")) if daten else 0
    print("-" * 72)
    ok = f == 0 and not (args.streng and w)
    print(f"{'IN ORDNUNG' if ok else 'NICHT IN ORDNUNG'}: {f} Fehler, {w} Warnungen, {h} Hinweise "
          f"({n} Funktionen).")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
