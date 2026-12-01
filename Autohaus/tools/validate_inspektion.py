#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer daten/inspektion.json (Kapitel K9: Einkauf, Inspektion und Maengeldiagnose).

Was dieses Skript prueft:
  1. Datei: echtes UTF-8, LF als Zeilenende, gueltiges JSON, oberste Ebene ein Objekt,
     Kopffelder vorhanden (kapitel K9, Regelversion, Stand, Hinweis, Status).
  2. IDs: eindeutig je Liste, nach den Regeln aus kanon.json (id_konventionen: nur a-z, 0-9,
     Unterstrich, keine Umlaute, hoechstens 48 Zeichen). Mangelart-IDs sind bauteil_mangel.
  3. Kanon-Verweise: bauteile, pruefstufen, einkaufsquellen, ereignisse. Jede der fuenf
     Pruefstufen des Kanons muss von mindestens einem Pruefschritt getragen werden.
  4. Verweise gegen daten/fahrzeuge.json: jedes Paar (bauteil, mangel) aus dem Fahrzeugkatalog
     braucht eine Mangelart; die Reparaturkosten-Spanne muss die Katalogwerte umschliessen;
     pruefbar_ab_stufe und die Modellzahl muessen zum Katalog passen.
  5. Fairness: jede Mangelart hat mindestens einen Hinweis und mindestens einen Pruefschritt,
     der sie bestaetigen kann. Mindestens ein Hinweis muss in einem kostenlosen Schritt
     wahrnehmbar sein (sonst Warnung).
  6. Wahrscheinlichkeiten: alle Prozentwerte zwischen 0 und 100.
  7. Betrug: kein voellig unerkennbares Muster. Je Muster mindestens drei Hinweise, davon
     mindestens einer mit Erkennbarkeit ab 50 Prozent und mindestens zwei in kostenlosen
     Schritten, dazu eine Gegenprobe mit Sicherheit ab 60 Prozent (R2 Abschnitt 20.4).
  8. Abgleich mit K1 (daten/preismodell.json), falls vorhanden: Pruefkosten, Schaetzfehler je
     Stufe, Auktionskommission und Preisfaktoren der Einkaufsquellen.
  9. Rechnung: was vollstaendige Pruefung im Verhaeltnis zum Fahrzeugwert kostet, und ab
     welchem Marktwert sich die naechste Pruefstufe rechnet. Die Werte in der Datei werden
     nachgerechnet; Abweichung ist ein Fehler.
Und es gibt zwei Uebersichtstabellen aus.

Drei Stufen von Befunden (gleiche Bedeutung wie in tools/validate_fahrzeuge.py):
  FEHLER   - die Datei ist falsch oder zeigt ins Leere. Exit-Code 1.
  WARNUNG  - verdaechtig, aber nicht sicher falsch. Exit-Code 0, mit --streng Exit-Code 1.
  HINWEIS  - Einordnung und Buchhaltung, nie ein Fehler.

Aufruf:
    python3 tools/validate_inspektion.py                # alles pruefen, mit Tabellen
    python3 tools/validate_inspektion.py --kurz         # nur Befunde und Ergebniszeile
    python3 tools/validate_inspektion.py --streng       # Warnungen zaehlen wie Fehler
    python3 tools/validate_inspektion.py --tabelle      # nur die Tabellen
    python3 tools/validate_inspektion.py --basis /pfad  # anderer Projektordner

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import ID_MUSTER, KanonFehler, lade_kanon  # noqa: E402

__all__ = [
    "Befund", "FEHLER", "WARNUNG", "HINWEIS",
    "INSPEKTION_DATEI", "KATALOG_DATEI", "PREISMODELL_DATEI", "K9_VORSCHLAG",
    "KOPFFELDER", "LISTEN", "PSEUDO_BEREICHE", "HINWEIS_PFLICHTFELDER",
    "MANGEL_PFLICHTFELDER", "PRUEFSCHRITT_PFLICHTFELDER", "QUELLE_PFLICHTFELDER",
    "STUFENORDNUNG", "WERTKLASSEN_EUR", "BETRUG_MIN_HINWEISE", "BETRUG_MIN_ERKENNBARKEIT",
    "BETRUG_MIN_KOSTENLOS", "GEGENPROBE_MIN_SICHERHEIT", "GRENZE_TOLERANZ",
    "lies_json", "lade_kanon_robust", "katalog_maengel", "pruefe_inspektion",
    "pruefgrenzen", "pruefkosten_quote", "tabelle_mangelarten", "tabelle_rechnung", "main",
]

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

INSPEKTION_DATEI = os.path.join("daten", "inspektion.json")
KATALOG_DATEI = os.path.join("daten", "fahrzeuge.json")
PREISMODELL_DATEI = os.path.join("daten", "preismodell.json")
K9_VORSCHLAG = os.path.join("daten", "kanon_vorschlaege", "k9_einkauf_inspektion.json")

KOPFFELDER = ("kapitel", "version", "regelversion", "stand", "_hinweis", "_status", "_verbindlich")
LISTEN = ("hinweisarten", "schweregrade", "pruefschritte", "pruefroutinen", "mangelarten",
          "betrugsmuster", "einkaufsquellen", "anzeigenfloskeln")

# Bereiche, die ein Pruefschritt abdecken darf, ohne ein Bauteil des Kanons zu sein.
PSEUDO_BEREICHE = ("papiere", "historie", "betrug", "floskeln", "geruch")

HINWEIS_PFLICHTFELDER = ("art", "pruefschritt", "erkennbarkeit_prozent", "text_de", "text_en")
MANGEL_PFLICHTFELDER = ("id", "bauteil", "mangel", "name_de", "name_en", "schwere",
                        "reparaturkosten_spanne", "wertminderung_prozent", "pruefbar_ab_stufe",
                        "bestaetigt_durch", "hu_relevant", "modelle_im_katalog",
                        "lehrsatz_de", "lehrsatz_en", "hinweise")
PRUEFSCHRITT_PFLICHTFELDER = ("id", "name_de", "name_en", "kosten_eur", "dauer_minuten",
                              "kanon_pruefstufe", "deckt_auf", "trefferwahrscheinlichkeit",
                              "voraussetzung", "beschreibung", "zeigt", "quelle")
QUELLE_PFLICHTFELDER = ("id", "name_de", "name_en", "preisfaktor_bereich", "maengelrisiko",
                        "verdeckter_anteil_prozent", "auswahlgroesse_je_marktwoche",
                        "freischaltung", "zeitaufwand_minuten", "typische_falle", "quelle")

# Gruendlichkeit der Kanon-Pruefstufen. None = Vorfeld (Anzeige, Telefon, Papiere) oder
# Zusatzgeraet, das der Kanon nicht als eigene Stufe fuehrt.
STUFENORDNUNG = {None: 0, "sichtpruefung": 1, "probefahrt": 2, "technikpruefung": 3,
                 "vollcheck": 4, "gutachten": 5}

# Fahrzeugwerte fuer die Verhaeltnisrechnung (Platzhalter, Anker R1: Durchschnitt 18.310 EUR).
WERTKLASSEN_EUR = (1000, 3000, 8000, 18000, 40000)

BETRUG_MIN_HINWEISE = 3
BETRUG_MIN_ERKENNBARKEIT = 50
BETRUG_MIN_KOSTENLOS = 2
GEGENPROBE_MIN_SICHERHEIT = 60
# Zulaessige Abweichung der dokumentierten Pruefgrenzen von der Nachrechnung.
GRENZE_TOLERANZ = 0.05
# Ab diesem Anteil des Fahrzeugwerts ist vollstaendige Pruefung unwirtschaftlich (Hinweis).
VOLLPRUEFUNG_WARNQUOTE = 0.10


class Befund:
    """Ein einzelner Befund mit Stufe, Ort und Text."""

    def __init__(self, stufe: str, text: str, pfad: str = "") -> None:
        self.stufe = stufe
        self.text = text
        self.pfad = pfad

    def __str__(self) -> str:
        ort = f" [{self.pfad}]" if self.pfad else ""
        return f"{self.stufe}: {self.text}{ort}"

    def __repr__(self) -> str:  # fuer Testausgaben
        return f"Befund({self.stufe!r}, {self.text!r}, {self.pfad!r})"


# --------------------------------------------------------------------------- laden

def lies_json(basis: str, relpfad: str) -> dict:
    """JSON-Datei lesen und die harten Formvorgaben pruefen (UTF-8, LF, Objekt)."""
    pfad = os.path.join(basis, relpfad)
    try:
        with open(pfad, "rb") as f:
            rohdaten = f.read()
    except FileNotFoundError as e:
        raise KanonFehler(f"Datei fehlt: {pfad}") from e
    try:
        text = rohdaten.decode("utf-8")
    except UnicodeDecodeError as e:
        raise KanonFehler(f"Kein gueltiges UTF-8: {pfad} ({e})") from e
    if "\r" in text:
        raise KanonFehler(f"Zeilenenden muessen LF sein, nicht CRLF: {pfad}")
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        raise KanonFehler(f"Kein gueltiges JSON: {pfad} ({e})") from e
    if not isinstance(daten, dict):
        raise KanonFehler(f"Oberste Ebene muss ein Objekt sein: {pfad}")
    return daten


def lade_kanon_robust(basis: str) -> tuple[dict, str]:
    """Kanon samt Ergaenzungen laden.

    Scheitert das Zusammenfuehren aller Vorschlagsdateien - etwa weil eine fremde Datei unter
    daten/kanon_vorschlaege/ einen unerlaubten Schluessel enthaelt -, dann wird daten/kanon.json
    gelesen und nur die eigene Ergaenzung des Kapitels K9 hineingemischt. So haengt K9 nicht an
    der Baustelle eines anderen Kapitels. Der Grund wird als Warnung gemeldet, nicht verschwiegen.
    """
    try:
        return lade_kanon(basis), ""
    except KanonFehler as e:
        kanon = lies_json(basis, os.path.join("daten", "kanon.json"))
        kanon["_basis"] = basis
        kanon["_vorschlagsdateien"] = []
        try:
            eigen = lies_json(basis, K9_VORSCHLAG)
        except KanonFehler:
            return kanon, str(e)
        for schluessel, wert in eigen.items():
            if schluessel.startswith("_") or not isinstance(wert, list):
                continue
            ziel = kanon.setdefault(schluessel, [])
            if isinstance(ziel, list):
                ziel.extend(wert)
        kanon["_vorschlagsdateien"] = [os.path.basename(K9_VORSCHLAG)]
        return kanon, str(e)


# ------------------------------------------------------------------------ hilfsmittel

def _ist_zahl(wert) -> bool:
    return isinstance(wert, (int, float)) and not isinstance(wert, bool)


def _kanon_ids(kanon: dict, schluessel: str) -> set[str]:
    wert = kanon.get(schluessel, [])
    if not isinstance(wert, list):
        return set()
    return {e["id"] for e in wert if isinstance(e, dict) and "id" in e}


def _kanon_maengel(kanon: dict) -> dict[str, set[str]]:
    """Bauteil-ID zu den im Kanon genannten typischen Maengeln."""
    ergebnis: dict[str, set[str]] = {}
    for bt in kanon.get("bauteile", []):
        if isinstance(bt, dict) and "id" in bt:
            ergebnis[bt["id"]] = set(bt.get("typische_maengel", []) or [])
    return ergebnis


def katalog_maengel(katalog: dict) -> dict[tuple[str, str], dict]:
    """Aus daten/fahrzeuge.json: je Paar (bauteil, mangel) Spanne, Stufe und Modellzahl."""
    ergebnis: dict[tuple[str, str], dict] = {}
    for modell in katalog.get("modelle", []):
        if not isinstance(modell, dict):
            continue
        for m in modell.get("typische_maengel", []) or []:
            if not isinstance(m, dict) or "bauteil" not in m or "mangel" not in m:
                continue
            schl = (m["bauteil"], m["mangel"])
            kosten = m.get("reparaturkosten_eur") or {}
            eintrag = ergebnis.setdefault(schl, {"von": None, "bis": None, "stufen": set(), "modelle": 0})
            if _ist_zahl(kosten.get("von")):
                eintrag["von"] = kosten["von"] if eintrag["von"] is None else min(eintrag["von"], kosten["von"])
            if _ist_zahl(kosten.get("bis")):
                eintrag["bis"] = kosten["bis"] if eintrag["bis"] is None else max(eintrag["bis"], kosten["bis"])
            if isinstance(m.get("pruefbar_ab_stufe"), str):
                eintrag["stufen"].add(m["pruefbar_ab_stufe"])
            eintrag["modelle"] += 1
    return ergebnis


def _prozent(befunde: list[Befund], wert, pfad: str, name: str) -> None:
    """Prozentwert pruefen: Zahl, 0 bis 100."""
    if not _ist_zahl(wert):
        befunde.append(Befund(FEHLER, f"{name} muss eine Zahl sein, ist {wert!r}.", pfad))
        return
    if not 0 <= wert <= 100:
        befunde.append(Befund(FEHLER, f"{name} muss zwischen 0 und 100 liegen, ist {wert}.", pfad))


# ------------------------------------------------------------------------- rechnungen

def pruefgrenzen(daten: dict) -> dict[str, float]:
    """Ab welchem Marktwert sich die naechste Pruefstufe rechnet.

    Regel: Die naechste Stufe lohnt, wenn der vermiedene Schaetzfehler mehr wert ist als die
    Stufe kostet: (fehler_vorher - fehler_nachher) * marktwert > kosten. Daraus die Grenze
    marktwert > kosten / (fehler_vorher - fehler_nachher).
    """
    grenze = daten.get("pruefgrenze", {})
    folge = grenze.get("stufenfolge") or []
    fehler = grenze.get("schaetzfehler_je_stufe") or {}
    kosten = grenze.get("kosten_je_stufe_eur") or {}
    ergebnis: dict[str, float] = {}
    for i in range(1, len(folge)):
        vorher, jetzt = folge[i - 1], folge[i]
        f_vor, f_jetzt = fehler.get(vorher), fehler.get(jetzt)
        k = kosten.get(jetzt)
        if not (_ist_zahl(f_vor) and _ist_zahl(f_jetzt) and _ist_zahl(k)):
            continue
        gewinn = f_vor - f_jetzt
        if gewinn <= 0:
            ergebnis[jetzt] = float("inf")
        else:
            ergebnis[jetzt] = k / gewinn
    return ergebnis


def pruefkosten_quote(daten: dict, werte: tuple[int, ...] = WERTKLASSEN_EUR) -> list[dict]:
    """Was vollstaendige Pruefung im Verhaeltnis zum Fahrzeugwert kostet.

    Drei Vergleichsgroessen je Fahrzeugwert: der kostenlose Teil (nur Zeit), die uebliche
    Haus-Runde (kostenlose Schritte plus Technikpruefung) und alle Pruefschritte zusammen.
    """
    schritte = [p for p in daten.get("pruefschritte", []) if isinstance(p, dict)]
    kostenlos = sum(p.get("kosten_eur", 0) for p in schritte if p.get("kosten_eur") == 0)
    voll = sum(p.get("kosten_eur", 0) for p in schritte if _ist_zahl(p.get("kosten_eur")))
    haus = voll - sum(p.get("kosten_eur", 0) for p in schritte
                      if p.get("id") in ("vollcheck", "gutachten", "batterietest_hv"))
    zeilen = []
    for wert in werte:
        zeilen.append({
            "marktwert_eur": wert,
            "kostenlos_eur": kostenlos,
            "hausrunde_eur": haus,
            "hausrunde_anteil": haus / wert if wert else 0.0,
            "vollpruefung_eur": voll,
            "vollpruefung_anteil": voll / wert if wert else 0.0,
        })
    return zeilen


# ---------------------------------------------------------------------------- pruefung

def pruefe_inspektion(daten: dict, kanon: dict, katalog: dict, preismodell: dict | None,
                      kanon_hinweis: str = "") -> list[Befund]:
    """Alle Pruefungen ausfuehren und die Befunde zurueckgeben."""
    befunde: list[Befund] = []
    if kanon_hinweis:
        befunde.append(Befund(WARNUNG, "Kanon-Ergaenzungen konnten nicht vollstaendig zusammengefuehrt "
                                       f"werden, geprueft wurde gegen kanon.json plus die eigene K9-Datei: {kanon_hinweis}",
                              "daten/kanon_vorschlaege"))

    # 1. Kopffelder
    for feld in KOPFFELDER:
        if feld not in daten:
            befunde.append(Befund(FEHLER, f"Kopffeld '{feld}' fehlt.", "kopf"))
    if daten.get("kapitel") != "K9":
        befunde.append(Befund(FEHLER, f"'kapitel' muss K9 sein, ist {daten.get('kapitel')!r}.", "kopf"))
    if daten.get("regelversion") != kanon.get("regelversion"):
        befunde.append(Befund(FEHLER, "'regelversion' weicht vom Kanon ab: "
                                      f"{daten.get('regelversion')!r} gegen {kanon.get('regelversion')!r}.", "kopf"))
    for feld in LISTEN:
        if not isinstance(daten.get(feld), list) or not daten.get(feld):
            befunde.append(Befund(FEHLER, f"'{feld}' fehlt oder ist leer.", feld))

    # 2. IDs
    for feld in LISTEN:
        gesehen: set[str] = set()
        for i, eintrag in enumerate(daten.get(feld, []) or []):
            if not isinstance(eintrag, dict):
                befunde.append(Befund(FEHLER, "Eintrag ist kein Objekt.", f"{feld}[{i}]"))
                continue
            eid = eintrag.get("id")
            if not isinstance(eid, str) or not ID_MUSTER.match(eid):
                befunde.append(Befund(FEHLER, f"ID {eid!r} verstoesst gegen die ID-Konvention "
                                              "(nur a-z, 0-9, Unterstrich, hoechstens 48 Zeichen).",
                                      f"{feld}[{i}]"))
                continue
            if eid in gesehen:
                befunde.append(Befund(FEHLER, f"ID '{eid}' kommt doppelt vor.", feld))
            gesehen.add(eid)

    schritte = {p["id"]: p for p in daten.get("pruefschritte", []) or []
                if isinstance(p, dict) and isinstance(p.get("id"), str)}
    arten = _kanon_ids(daten, "hinweisarten")
    schweren = _kanon_ids(daten, "schweregrade")
    bauteile = _kanon_ids(kanon, "bauteile")
    kanon_stufen = _kanon_ids(kanon, "pruefstufen")
    kanon_quellen = _kanon_ids(kanon, "einkaufsquellen")
    kanon_ereignisse = _kanon_ids(kanon, "ereignisse")
    kanon_mangel = _kanon_maengel(kanon)
    zusatz = {(z.get("bauteil"), z.get("mangel")) for z in katalog.get("zusatz_maengel", []) or []
              if isinstance(z, dict)}
    katalog_paare = katalog_maengel(katalog)

    # 3. Pruefschritte
    for i, p in enumerate(daten.get("pruefschritte", []) or []):
        if not isinstance(p, dict):
            continue
        pfad = f"pruefschritte[{p.get('id', i)}]"
        for feld in PRUEFSCHRITT_PFLICHTFELDER:
            if feld not in p:
                befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt.", pfad))
        if not _ist_zahl(p.get("kosten_eur")) or p.get("kosten_eur", -1) < 0:
            befunde.append(Befund(FEHLER, f"kosten_eur muss eine Zahl ab 0 sein, ist {p.get('kosten_eur')!r}.", pfad))
        if not isinstance(p.get("dauer_minuten"), int) or p.get("dauer_minuten", 0) <= 0:
            befunde.append(Befund(FEHLER, f"dauer_minuten muss eine ganze Zahl ab 1 sein, "
                                          f"ist {p.get('dauer_minuten')!r}.", pfad))
        _prozent(befunde, p.get("trefferwahrscheinlichkeit"), pfad, "trefferwahrscheinlichkeit")
        stufe = p.get("kanon_pruefstufe")
        if stufe is not None and stufe not in kanon_stufen:
            befunde.append(Befund(FEHLER, f"kanon_pruefstufe '{stufe}' steht nicht im Kanon "
                                          f"({', '.join(sorted(kanon_stufen))}).", pfad))
        deckt = p.get("deckt_auf")
        if not isinstance(deckt, list) or not deckt:
            befunde.append(Befund(FEHLER, "deckt_auf muss eine nicht leere Liste sein.", pfad))
        else:
            for bereich in deckt:
                if bereich not in bauteile and bereich not in PSEUDO_BEREICHE:
                    befunde.append(Befund(FEHLER, f"deckt_auf nennt '{bereich}' - weder ein Bauteil des Kanons "
                                                  f"noch ein erlaubter Bereich ({', '.join(PSEUDO_BEREICHE)}).", pfad))
        if not isinstance(p.get("quelle"), str) or not p.get("quelle", "").strip():
            befunde.append(Befund(FEHLER, "Feld 'quelle' fehlt - jede Zahl nennt ihre Herkunft.", pfad))

    # Jede Kanon-Pruefstufe muss getragen werden.
    getragen = {p.get("kanon_pruefstufe") for p in daten.get("pruefschritte", []) or []
                if isinstance(p, dict)}
    for stufe in sorted(kanon_stufen):
        if stufe not in getragen:
            befunde.append(Befund(FEHLER, f"Die Kanon-Pruefstufe '{stufe}' wird von keinem Pruefschritt "
                                          "getragen.", "pruefschritte"))

    # 4. Pruefroutinen
    for r in daten.get("pruefroutinen", []) or []:
        if not isinstance(r, dict):
            continue
        pfad = f"pruefroutinen[{r.get('id')}]"
        folge = r.get("schritte")
        if not isinstance(folge, list) or len(folge) < 2:
            befunde.append(Befund(FEHLER, "schritte muss eine Liste mit mindestens zwei Pruefschritten sein.", pfad))
            continue
        for sid in folge:
            if sid not in schritte:
                befunde.append(Befund(FEHLER, f"Pruefschritt '{sid}' ist nicht bekannt.", pfad))
        _prozent(befunde, r.get("zeitgewinn_prozent"), pfad, "zeitgewinn_prozent")

    # 5. Mangelarten
    for i, m in enumerate(daten.get("mangelarten", []) or []):
        if not isinstance(m, dict):
            continue
        pfad = f"mangelarten[{m.get('id', i)}]"
        for feld in MANGEL_PFLICHTFELDER:
            if feld not in m:
                befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt.", pfad))
        bauteil, mangel = m.get("bauteil"), m.get("mangel")
        if bauteil not in bauteile:
            befunde.append(Befund(FEHLER, f"bauteil '{bauteil}' steht nicht im Kanon.", pfad))
        elif mangel not in kanon_mangel.get(bauteil, set()) and (bauteil, mangel) not in zusatz:
            befunde.append(Befund(FEHLER, f"mangel '{mangel}' ist bei bauteil '{bauteil}' weder im Kanon "
                                          "noch in fahrzeuge.json zusatz_maengel genannt.", pfad))
        if isinstance(m.get("id"), str) and isinstance(bauteil, str) and isinstance(mangel, str):
            if m["id"] != f"{bauteil}_{mangel}":
                befunde.append(Befund(FEHLER, f"ID muss bauteil_mangel sein, also '{bauteil}_{mangel}'.", pfad))
        if m.get("schwere") not in schweren:
            befunde.append(Befund(FEHLER, f"schwere '{m.get('schwere')}' ist kein Schweregrad dieser Datei "
                                          f"({', '.join(sorted(schweren))}).", pfad))
        if m.get("pruefbar_ab_stufe") not in kanon_stufen:
            befunde.append(Befund(FEHLER, f"pruefbar_ab_stufe '{m.get('pruefbar_ab_stufe')}' steht nicht "
                                          "im Kanon.", pfad))
        if not isinstance(m.get("hu_relevant"), bool):
            befunde.append(Befund(FEHLER, "hu_relevant muss ein Wahrheitswert sein.", pfad))

        spanne = m.get("reparaturkosten_spanne") or {}
        von, bis = spanne.get("von"), spanne.get("bis")
        if not (_ist_zahl(von) and _ist_zahl(bis)):
            befunde.append(Befund(FEHLER, "reparaturkosten_spanne braucht Zahlen 'von' und 'bis'.", pfad))
        elif von > bis:
            befunde.append(Befund(FEHLER, f"reparaturkosten_spanne: von ({von}) ist groesser als bis ({bis}).", pfad))
        elif von < 0:
            befunde.append(Befund(FEHLER, f"reparaturkosten_spanne: von darf nicht negativ sein ({von}).", pfad))
        if not isinstance(spanne.get("herkunft"), str) or not spanne.get("herkunft", "").strip():
            befunde.append(Befund(FEHLER, "reparaturkosten_spanne.herkunft fehlt - jede Zahl nennt ihre "
                                          "Herkunft.", pfad))

        wm = m.get("wertminderung_prozent") or {}
        _prozent(befunde, wm.get("von"), pfad, "wertminderung_prozent.von")
        _prozent(befunde, wm.get("bis"), pfad, "wertminderung_prozent.bis")
        if _ist_zahl(wm.get("von")) and _ist_zahl(wm.get("bis")) and wm["von"] > wm["bis"]:
            befunde.append(Befund(FEHLER, "wertminderung_prozent: von ist groesser als bis.", pfad))

        # Fairness: Hinweise und ein bestaetigender Pruefschritt
        hinweise = m.get("hinweise")
        if not isinstance(hinweise, list) or not hinweise:
            befunde.append(Befund(FEHLER, "Mangelart ohne Hinweis - das verstoesst gegen die Fairnessregel "
                                          "(jeder Mangel braucht mindestens einen wahrnehmbaren Hinweis).", pfad))
            hinweise = []
        kostenlos_erkennbar = 0
        for j, h in enumerate(hinweise):
            hpfad = f"{pfad}.hinweise[{j}]"
            if not isinstance(h, dict):
                befunde.append(Befund(FEHLER, "Hinweis ist kein Objekt.", hpfad))
                continue
            for feld in HINWEIS_PFLICHTFELDER:
                if feld not in h:
                    befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt.", hpfad))
            if h.get("art") not in arten:
                befunde.append(Befund(FEHLER, f"art '{h.get('art')}' ist keine Hinweisart dieser Datei "
                                              f"({', '.join(sorted(arten))}).", hpfad))
            sid = h.get("pruefschritt")
            if sid not in schritte:
                befunde.append(Befund(FEHLER, f"pruefschritt '{sid}' ist nicht bekannt.", hpfad))
            _prozent(befunde, h.get("erkennbarkeit_prozent"), hpfad, "erkennbarkeit_prozent")
            if _ist_zahl(h.get("erkennbarkeit_prozent")) and h["erkennbarkeit_prozent"] <= 0:
                befunde.append(Befund(FEHLER, "erkennbarkeit_prozent ist 0 - ein Hinweis, der nie erscheint, "
                                              "ist kein Hinweis.", hpfad))
            for feld in ("text_de", "text_en"):
                if not isinstance(h.get(feld), str) or not h.get(feld, "").strip():
                    befunde.append(Befund(FEHLER, f"{feld} fehlt (Lokalisierungspflicht: deutsch und "
                                                  "englisch).", hpfad))
            if sid in schritte and schritte[sid].get("kosten_eur") == 0:
                kostenlos_erkennbar += 1
        if hinweise and kostenlos_erkennbar == 0:
            befunde.append(Befund(WARNUNG, "Kein Hinweis ist in einem kostenlosen Pruefschritt wahrnehmbar - "
                                           "dieser Mangel ist nur fuer zahlende Spieler lernbar.", pfad))

        bestaetigt = m.get("bestaetigt_durch")
        if not isinstance(bestaetigt, list) or not bestaetigt:
            befunde.append(Befund(FEHLER, "bestaetigt_durch ist leer - kein Pruefschritt kann diesen Mangel "
                                          "aufdecken.", pfad))
            bestaetigt = []
        noetig = STUFENORDNUNG.get(m.get("pruefbar_ab_stufe"), 0)
        tauglich = []
        for sid in bestaetigt:
            if sid not in schritte:
                befunde.append(Befund(FEHLER, f"bestaetigt_durch nennt unbekannten Pruefschritt '{sid}'.", pfad))
                continue
            p = schritte[sid]
            deckt = p.get("deckt_auf") or []
            if bauteil not in deckt:
                befunde.append(Befund(FEHLER, f"Pruefschritt '{sid}' soll '{m.get('id')}' bestaetigen, deckt "
                                              f"das Bauteil '{bauteil}' aber nicht ab.", pfad))
                continue
            if STUFENORDNUNG.get(p.get("kanon_pruefstufe"), 0) < noetig:
                befunde.append(Befund(FEHLER, f"Pruefschritt '{sid}' ist weniger gruendlich als die verlangte "
                                              f"Stufe '{m.get('pruefbar_ab_stufe')}'.", pfad))
                continue
            if _ist_zahl(p.get("trefferwahrscheinlichkeit")) and p["trefferwahrscheinlichkeit"] > 0:
                tauglich.append(sid)
        if bestaetigt and not tauglich:
            befunde.append(Befund(FEHLER, "Kein tauglicher Pruefschritt: jeder genannte Schritt deckt das "
                                          "Bauteil nicht ab, ist zu oberflaechlich oder trifft nie.", pfad))

        # 6. Abgleich mit dem Fahrzeugkatalog
        schl = (bauteil, mangel)
        if schl in katalog_paare:
            k = katalog_paare[schl]
            if _ist_zahl(von) and _ist_zahl(k["von"]) and von > k["von"]:
                befunde.append(Befund(FEHLER, f"reparaturkosten_spanne.von ({von}) liegt ueber dem kleinsten "
                                              f"Katalogwert ({k['von']}) in fahrzeuge.json.", pfad))
            if _ist_zahl(bis) and _ist_zahl(k["bis"]) and bis < k["bis"]:
                befunde.append(Befund(FEHLER, f"reparaturkosten_spanne.bis ({bis}) liegt unter dem groessten "
                                              f"Katalogwert ({k['bis']}) in fahrzeuge.json.", pfad))
            tiefste = max(k["stufen"], key=lambda s: STUFENORDNUNG.get(s, 0)) if k["stufen"] else None
            if tiefste and m.get("pruefbar_ab_stufe") != tiefste:
                befunde.append(Befund(FEHLER, f"pruefbar_ab_stufe '{m.get('pruefbar_ab_stufe')}' passt nicht zum "
                                              f"Fahrzeugkatalog (dort tiefste verlangte Stufe '{tiefste}').", pfad))
            if m.get("modelle_im_katalog") != k["modelle"]:
                befunde.append(Befund(FEHLER, f"modelle_im_katalog ({m.get('modelle_im_katalog')}) stimmt nicht "
                                              f"mit fahrzeuge.json ({k['modelle']}) ueberein.", pfad))
        elif m.get("modelle_im_katalog"):
            befunde.append(Befund(FEHLER, "modelle_im_katalog ist nicht 0, obwohl kein Modell in fahrzeuge.json "
                                          "diesen Mangel fuehrt.", pfad))

    # Jedes Katalogpaar braucht eine Mangelart.
    vorhanden = {(m.get("bauteil"), m.get("mangel")) for m in daten.get("mangelarten", []) or []
                 if isinstance(m, dict)}
    for schl in sorted(katalog_paare):
        if schl not in vorhanden:
            befunde.append(Befund(FEHLER, f"Der Mangel '{schl[1]}' am Bauteil '{schl[0]}' kommt in "
                                          f"fahrzeuge.json vor ({katalog_paare[schl]['modelle']} Modelle), hat "
                                          "hier aber keine Mangelart.", "mangelarten"))
    # Und jedes Kanon-Paar sollte eine haben (Vollstaendigkeit, nur Warnung).
    for bauteil, maengel in sorted(kanon_mangel.items()):
        for mangel in sorted(maengel):
            if (bauteil, mangel) not in vorhanden:
                befunde.append(Befund(WARNUNG, f"Der Kanon nennt '{mangel}' bei '{bauteil}', hier fehlt die "
                                               "Mangelart.", "mangelarten"))

    # 7. Betrugsmuster
    quellen_ids = _kanon_ids(daten, "einkaufsquellen")
    for i, b in enumerate(daten.get("betrugsmuster", []) or []):
        if not isinstance(b, dict):
            continue
        pfad = f"betrugsmuster[{b.get('id', i)}]"
        for feld in ("id", "name_de", "name_en", "haeufigkeit_prozent", "hinweise", "gegenprobe",
                     "folgen", "quelle_haeufigkeit"):
            if feld not in b:
                befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt.", pfad))
        for eid in b.get("kanon_ereignisse", []) or []:
            if eid not in kanon_ereignisse:
                befunde.append(Befund(FEHLER, f"kanon_ereignisse nennt '{eid}' - das Ereignis steht nicht "
                                              "im Kanon.", pfad))
        haeufig = b.get("haeufigkeit_prozent")
        if not isinstance(haeufig, dict) or not haeufig:
            befunde.append(Befund(FEHLER, "haeufigkeit_prozent muss ein Objekt Einkaufsquelle zu Prozent sein.", pfad))
        else:
            for qid, wert in haeufig.items():
                if qid not in quellen_ids:
                    befunde.append(Befund(FEHLER, f"haeufigkeit_prozent nennt die unbekannte Einkaufsquelle "
                                                  f"'{qid}'.", pfad))
                _prozent(befunde, wert, pfad, f"haeufigkeit_prozent['{qid}']")
            fehlend = quellen_ids - set(haeufig)
            if fehlend:
                befunde.append(Befund(WARNUNG, "Fuer diese Einkaufsquellen ist keine Haeufigkeit angegeben: "
                                               + ", ".join(sorted(fehlend)), pfad))

        hinweise = b.get("hinweise") or []
        if not isinstance(hinweise, list) or len(hinweise) < BETRUG_MIN_HINWEISE:
            befunde.append(Befund(FEHLER, f"Betrugsmuster braucht mindestens {BETRUG_MIN_HINWEISE} Hinweise, "
                                          f"hat {len(hinweise) if isinstance(hinweise, list) else 0} "
                                          "(R2 Abschnitt 20.4).", pfad))
        beste = 0
        kostenlos = 0
        for j, h in enumerate(hinweise if isinstance(hinweise, list) else []):
            hpfad = f"{pfad}.hinweise[{j}]"
            if not isinstance(h, dict):
                befunde.append(Befund(FEHLER, "Hinweis ist kein Objekt.", hpfad))
                continue
            for feld in HINWEIS_PFLICHTFELDER:
                if feld not in h:
                    befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt.", hpfad))
            if h.get("art") not in arten:
                befunde.append(Befund(FEHLER, f"art '{h.get('art')}' ist keine Hinweisart dieser Datei.", hpfad))
            sid = h.get("pruefschritt")
            if sid not in schritte:
                befunde.append(Befund(FEHLER, f"pruefschritt '{sid}' ist nicht bekannt.", hpfad))
            _prozent(befunde, h.get("erkennbarkeit_prozent"), hpfad, "erkennbarkeit_prozent")
            for feld in ("text_de", "text_en"):
                if not isinstance(h.get(feld), str) or not h.get(feld, "").strip():
                    befunde.append(Befund(FEHLER, f"{feld} fehlt (Lokalisierungspflicht).", hpfad))
            if _ist_zahl(h.get("erkennbarkeit_prozent")):
                beste = max(beste, h["erkennbarkeit_prozent"])
                if sid in schritte and schritte[sid].get("kosten_eur") == 0 and h["erkennbarkeit_prozent"] > 0:
                    kostenlos += 1
        if beste < BETRUG_MIN_ERKENNBARKEIT:
            befunde.append(Befund(FEHLER, f"Bester Hinweis erreicht nur {beste} Prozent Erkennbarkeit - "
                                          f"verlangt sind {BETRUG_MIN_ERKENNBARKEIT}. Ein Muster, das praktisch "
                                          "unerkennbar ist, ist ein Wuerfel und kein Koennen.", pfad))
        if kostenlos < BETRUG_MIN_KOSTENLOS:
            befunde.append(Befund(FEHLER, f"Nur {kostenlos} Hinweis(e) sind in kostenlosen Pruefschritten "
                                          f"wahrnehmbar, verlangt sind {BETRUG_MIN_KOSTENLOS}. Betrugserkennung "
                                          "darf nicht am Geldbeutel haengen.", pfad))

        gegen = b.get("gegenprobe") or {}
        if not isinstance(gegen, dict) or not gegen:
            befunde.append(Befund(FEHLER, "Betrugsmuster ohne Gegenprobe.", pfad))
        else:
            gpfad = f"{pfad}.gegenprobe"
            for feld in ("name_de", "name_en", "pruefschritte", "kosten_eur", "sicherheit_prozent",
                         "was_sie_zeigt", "quelle"):
                if feld not in gegen:
                    befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt.", gpfad))
            for sid in gegen.get("pruefschritte", []) or []:
                if sid not in schritte:
                    befunde.append(Befund(FEHLER, f"pruefschritt '{sid}' ist nicht bekannt.", gpfad))
            _prozent(befunde, gegen.get("sicherheit_prozent"), gpfad, "sicherheit_prozent")
            if _ist_zahl(gegen.get("sicherheit_prozent")) and gegen["sicherheit_prozent"] < GEGENPROBE_MIN_SICHERHEIT:
                befunde.append(Befund(FEHLER, f"Gegenprobe erreicht nur {gegen['sicherheit_prozent']} Prozent "
                                              f"Sicherheit, verlangt sind {GEGENPROBE_MIN_SICHERHEIT}.", gpfad))
            if not _ist_zahl(gegen.get("kosten_eur")) or gegen.get("kosten_eur", -1) < 0:
                befunde.append(Befund(FEHLER, "kosten_eur muss eine Zahl ab 0 sein.", gpfad))
        folgen = b.get("folgen") or {}
        for feld in ("vor_kauf_erkannt", "nach_kauf_entdeckt", "selbst_verschwiegen"):
            if not isinstance(folgen.get(feld), str) or not folgen.get(feld, "").strip():
                befunde.append(Befund(FEHLER, f"folgen.{feld} fehlt.", pfad))

    # 8. Einkaufsquellen
    for i, q in enumerate(daten.get("einkaufsquellen", []) or []):
        if not isinstance(q, dict):
            continue
        pfad = f"einkaufsquellen[{q.get('id', i)}]"
        for feld in QUELLE_PFLICHTFELDER:
            if feld not in q:
                befunde.append(Befund(FEHLER, f"Pflichtfeld '{feld}' fehlt.", pfad))
        if q.get("id") not in kanon_quellen:
            befunde.append(Befund(FEHLER, f"Einkaufsquelle '{q.get('id')}' steht nicht im Kanon. Neue Quellen "
                                          "gehoeren in daten/kanon_vorschlaege/k9_einkauf_inspektion.json.", pfad))
        bereich = q.get("preisfaktor_bereich")
        if not (isinstance(bereich, list) and len(bereich) == 2 and all(_ist_zahl(x) for x in bereich)):
            befunde.append(Befund(FEHLER, "preisfaktor_bereich muss zwei Zahlen sein.", pfad))
        else:
            unten, oben = bereich
            if not 0 < unten <= oben <= 1.5:
                befunde.append(Befund(FEHLER, f"preisfaktor_bereich {bereich} ist unplausibel (erwartet "
                                              "0 < unten <= oben <= 1,5 als Faktor auf den Marktwert).", pfad))
        if not _ist_zahl(q.get("maengelrisiko")) or not 0 < q.get("maengelrisiko", 0) <= 3:
            befunde.append(Befund(FEHLER, f"maengelrisiko muss ein Faktor ueber 0 und bis 3 sein, ist "
                                          f"{q.get('maengelrisiko')!r}.", pfad))
        _prozent(befunde, q.get("verdeckter_anteil_prozent"), pfad, "verdeckter_anteil_prozent")
        for feld in ("auswahlgroesse_je_marktwoche", "zeitaufwand_minuten"):
            wert = q.get(feld)
            if not (isinstance(wert, list) and len(wert) == 2 and all(_ist_zahl(x) for x in wert)
                    and wert[0] <= wert[1]):
                befunde.append(Befund(FEHLER, f"{feld} muss zwei aufsteigende Zahlen sein, ist {wert!r}.", pfad))
    fehlende_quellen = kanon_quellen - _kanon_ids(daten, "einkaufsquellen")
    if fehlende_quellen:
        befunde.append(Befund(WARNUNG, "Der Kanon kennt Einkaufsquellen, die hier nicht beschrieben sind: "
                                       + ", ".join(sorted(fehlende_quellen)), "einkaufsquellen"))

    # 9. Anzeigenfloskeln
    floskeln = daten.get("anzeigenfloskeln", []) or []
    if len(floskeln) < 15:
        befunde.append(Befund(FEHLER, f"Verlangt sind mindestens 15 Anzeigenfloskeln, vorhanden sind "
                                      f"{len(floskeln)}.", "anzeigenfloskeln"))
    belegt = 0
    for i, f in enumerate(floskeln):
        if not isinstance(f, dict):
            continue
        pfad = f"anzeigenfloskeln[{f.get('id', i)}]"
        for feld in ("text_de", "text_en", "bedeutung_de", "bedeutung_en", "belegstaerke", "quelle"):
            if not isinstance(f.get(feld), str) or not f.get(feld, "").strip():
                befunde.append(Befund(FEHLER, f"Feld '{feld}' fehlt.", pfad))
        if f.get("belegstaerke") not in ("A", "B", "C", "S"):
            befunde.append(Befund(FEHLER, f"belegstaerke '{f.get('belegstaerke')}' ist unbekannt "
                                          "(A, B, C oder S fuer Schaetzung).", pfad))
        _prozent(befunde, f.get("warnstaerke_prozent"), pfad, "warnstaerke_prozent")
        if f.get("belegstaerke") in ("A", "B", "C"):
            belegt += 1
    if belegt < 15:
        befunde.append(Befund(WARNUNG, f"Nur {belegt} Floskeln sind mit Quelle belegt, der Rest ist "
                                       "Schaetzung (Belegstaerke S).", "anzeigenfloskeln"))

    # 10. Meisterschaft und Auktion
    meister = daten.get("meisterschaft", {})
    for s in meister.get("stufen", []) or []:
        if not isinstance(s, dict):
            continue
        pfad = f"meisterschaft.stufen[{s.get('stufe')}]"
        if not _ist_zahl(s.get("diagnosebonus")) or not 0 <= s.get("diagnosebonus", -1) <= 50:
            befunde.append(Befund(FEHLER, f"diagnosebonus muss zwischen 0 und 50 Prozentpunkten liegen, ist "
                                          f"{s.get('diagnosebonus')!r}.", pfad))
        routine = s.get("routine")
        if routine is not None and routine not in _kanon_ids(daten, "pruefroutinen"):
            befunde.append(Befund(FEHLER, f"routine '{routine}' ist keine Pruefroutine dieser Datei.", pfad))
    auktion = daten.get("auktion", {})
    anteile = [h.get("anteil_prozent") for h in auktion.get("ki_haendler", []) or []]
    for wert in anteile:
        _prozent(befunde, wert, "auktion.ki_haendler", "anteil_prozent")
    if anteile and all(_ist_zahl(x) for x in anteile) and abs(sum(anteile) - 100) > 0.5:
        befunde.append(Befund(FEHLER, f"Die Anteile der KI-Haendler summieren sich auf {sum(anteile)} statt 100.",
                              "auktion.ki_haendler"))
    if not auktion.get("formate"):
        befunde.append(Befund(FEHLER, "auktion.formate fehlt.", "auktion"))

    # 11. Kennzahlen nachrechnen
    kennzahlen = daten.get("kennzahlen", {})
    erwartet = {
        "pruefschritte": len(daten.get("pruefschritte", []) or []),
        "mangelarten": len(daten.get("mangelarten", []) or []),
        "hinweise_gesamt": sum(len(m.get("hinweise", []) or []) for m in daten.get("mangelarten", []) or []
                               if isinstance(m, dict)),
        "betrugsmuster": len(daten.get("betrugsmuster", []) or []),
        "einkaufsquellen": len(daten.get("einkaufsquellen", []) or []),
        "anzeigenfloskeln": len(floskeln),
        "vollpruefung_kosten_eur": sum(p.get("kosten_eur", 0) for p in daten.get("pruefschritte", []) or []
                                       if isinstance(p, dict) and _ist_zahl(p.get("kosten_eur"))),
        "vollpruefung_dauer_minuten": sum(p.get("dauer_minuten", 0) for p in daten.get("pruefschritte", []) or []
                                          if isinstance(p, dict) and _ist_zahl(p.get("dauer_minuten"))),
    }
    for name, wert in erwartet.items():
        if kennzahlen.get(name) != wert:
            befunde.append(Befund(FEHLER, f"kennzahlen.{name} steht auf {kennzahlen.get(name)!r}, "
                                          f"nachgerechnet sind {wert}.", "kennzahlen"))

    # 12. Pruefgrenzen nachrechnen
    grenze = daten.get("pruefgrenze", {})
    gerechnet = pruefgrenzen(daten)
    dokumentiert = grenze.get("grenzen_eur", {}) or {}
    for stufe, wert in sorted(gerechnet.items()):
        if stufe not in dokumentiert:
            befunde.append(Befund(WARNUNG, f"pruefgrenze.grenzen_eur nennt keine Grenze fuer '{stufe}' "
                                           f"(nachgerechnet {wert:.0f} EUR).", "pruefgrenze"))
            continue
        doku = dokumentiert[stufe]
        if not _ist_zahl(doku):
            befunde.append(Befund(FEHLER, f"pruefgrenze.grenzen_eur['{stufe}'] ist keine Zahl.", "pruefgrenze"))
            continue
        if wert == float("inf"):
            befunde.append(Befund(FEHLER, f"Die Stufe '{stufe}' senkt den Schaetzfehler nicht - sie lohnt sich "
                                          "bei keinem Fahrzeugwert.", "pruefgrenze"))
            continue
        if abs(doku - wert) > max(1.0, GRENZE_TOLERANZ * max(wert, 1.0)):
            befunde.append(Befund(FEHLER, f"pruefgrenze.grenzen_eur['{stufe}'] = {doku}, nachgerechnet "
                                          f"{wert:.0f} EUR (Kosten geteilt durch vermiedenen Schaetzfehler).",
                                  "pruefgrenze"))
    # Kostenlose Stufen muessen immer lohnen.
    for stufe, wert in gerechnet.items():
        kosten = (grenze.get("kosten_je_stufe_eur") or {}).get(stufe)
        if kosten == 0 and wert != 0:
            befunde.append(Befund(FEHLER, f"Stufe '{stufe}' ist kostenlos, ihre Grenze muesste 0 sein.",
                                  "pruefgrenze"))

    # 13. Abgleich mit K1
    if preismodell is None:
        befunde.append(Befund(WARNUNG, "daten/preismodell.json (K1) fehlt - Pruefkosten, Schaetzfehler und "
                                       "Preisfaktoren sind gegen K1 abzugleichen, sobald die Datei da ist.",
                              "K1"))
    else:
        einkauf = preismodell.get("einkauf", {})
        k1_stufen = einkauf.get("pruefstufen", {}) or {}
        for sid, p in schritte.items():
            stufe = p.get("kanon_pruefstufe")
            if sid != stufe:  # nur die Schritte, die eine Kanon-Stufe eins zu eins abbilden
                continue
            k1 = k1_stufen.get(stufe) or {}
            if _ist_zahl(k1.get("kosten_eur")) and k1["kosten_eur"] != p.get("kosten_eur"):
                befunde.append(Befund(FEHLER, f"Pruefschritt '{sid}' kostet hier {p.get('kosten_eur')} EUR, "
                                              f"K1 nennt {k1['kosten_eur']} EUR.", f"pruefschritte[{sid}]"))
        k1_fehler = einkauf.get("schaetzfehler_ohne_pruefung", {}) or {}
        for stufe, wert in (grenze.get("schaetzfehler_je_stufe") or {}).items():
            if stufe in k1_fehler and abs(k1_fehler[stufe] - wert) > 1e-9:
                befunde.append(Befund(FEHLER, f"schaetzfehler_je_stufe['{stufe}'] = {wert}, K1 nennt "
                                              f"{k1_fehler[stufe]}.", "pruefgrenze"))
        abschlag = einkauf.get("abschlag_erwartet", {}) or {}
        streuung = abschlag.get("streuung", 0.1)
        for q in daten.get("einkaufsquellen", []) or []:
            if not isinstance(q, dict) or q.get("id") not in abschlag:
                continue
            bereich = q.get("preisfaktor_bereich")
            if not (isinstance(bereich, list) and len(bereich) == 2 and all(_ist_zahl(x) for x in bereich)):
                continue
            mitte = (bereich[0] + bereich[1]) / 2
            erwartet_mitte = 1 - abschlag[q["id"]]
            if abs(mitte - erwartet_mitte) > 0.03:
                befunde.append(Befund(FEHLER, f"preisfaktor_bereich {bereich} hat die Mitte {mitte:.3f}, aus K1 "
                                              f"folgt {erwartet_mitte:.3f} (1 minus Abschlag "
                                              f"{abschlag[q['id']]}).", f"einkaufsquellen[{q['id']}]"))
            breite = (bereich[1] - bereich[0]) / 2
            if breite + 1e-9 < streuung:
                befunde.append(Befund(WARNUNG, f"preisfaktor_bereich ist enger als die Streuung aus K1 "
                                               f"({streuung}).", f"einkaufsquellen[{q['id']}]"))
        neben = preismodell.get("nebenkosten", {}) or {}
        for feld, hier in (("auktion_kommission_fix_eur", auktion.get("kommission_fix_eur")),
                           ("auktion_kommission_anteil", auktion.get("kommission_anteil"))):
            if feld in neben and _ist_zahl(hier) and abs(neben[feld] - hier) > 1e-9:
                befunde.append(Befund(FEHLER, f"auktion: {feld} steht hier auf {hier}, K1 nennt {neben[feld]}.",
                                      "auktion"))

    # 14. Einordnung: Pruefkosten im Verhaeltnis zum Fahrzeugwert
    for zeile in pruefkosten_quote(daten):
        if zeile["vollpruefung_anteil"] > VOLLPRUEFUNG_WARNQUOTE:
            befunde.append(Befund(HINWEIS, f"Bei {zeile['marktwert_eur']} EUR Marktwert kostet vollstaendige "
                                           f"Pruefung {zeile['vollpruefung_eur']} EUR - "
                                           f"{zeile['vollpruefung_anteil'] * 100:.1f} Prozent des Fahrzeugwerts. "
                                           "Hier entscheidet die Pruefgrenze, nicht die Vollstaendigkeit.",
                                  "pruefgrenze"))
    return befunde


# ---------------------------------------------------------------------------- tabellen

def tabelle_mangelarten(daten: dict) -> str:
    """Uebersicht: Mangelarten je Bauteil mit Hinweisen, Kosten und Schwere."""
    zeilen = []
    zeilen.append("")
    zeilen.append("Mangelarten je Bauteil")
    zeilen.append("-" * 100)
    zeilen.append(f"{'Bauteil':<14}{'Mangelarten':>12}{'Hinweise':>10}{'Modelle':>9}"
                  f"{'Kosten von':>12}{'Kosten bis':>12}{'HU-relevant':>13}")
    je_bauteil: dict[str, list[dict]] = {}
    for m in daten.get("mangelarten", []) or []:
        if isinstance(m, dict):
            je_bauteil.setdefault(m.get("bauteil", "?"), []).append(m)
    for bauteil in sorted(je_bauteil):
        liste = je_bauteil[bauteil]
        hinweise = sum(len(m.get("hinweise", []) or []) for m in liste)
        modelle = sum(m.get("modelle_im_katalog", 0) or 0 for m in liste)
        von = min((m.get("reparaturkosten_spanne", {}) or {}).get("von", 0) for m in liste)
        bis = max((m.get("reparaturkosten_spanne", {}) or {}).get("bis", 0) for m in liste)
        hu = sum(1 for m in liste if m.get("hu_relevant"))
        zeilen.append(f"{bauteil:<14}{len(liste):>12}{hinweise:>10}{modelle:>9}"
                      f"{von:>12}{bis:>12}{hu:>13}")
    arten: dict[str, int] = {}
    for m in daten.get("mangelarten", []) or []:
        for h in (m.get("hinweise", []) or []) if isinstance(m, dict) else []:
            if isinstance(h, dict):
                arten[h.get("art", "?")] = arten.get(h.get("art", "?"), 0) + 1
    zeilen.append("")
    zeilen.append("Hinweise nach Art: " + ", ".join(f"{a} {n}" for a, n in sorted(arten.items(),
                                                                                 key=lambda x: -x[1])))
    return "\n".join(zeilen)


def tabelle_rechnung(daten: dict) -> str:
    """Pruefkosten im Verhaeltnis zum Fahrzeugwert und die Pruefgrenzen."""
    zeilen = []
    zeilen.append("")
    zeilen.append("Was Pruefung im Verhaeltnis zum Fahrzeugwert kostet")
    zeilen.append("-" * 100)
    zeilen.append(f"{'Marktwert':>12}{'Hausrunde EUR':>16}{'Anteil':>9}"
                  f"{'Vollpruefung EUR':>19}{'Anteil':>9}{'lohnt noch':>26}")
    grenzen = pruefgrenzen(daten)
    for zeile in pruefkosten_quote(daten):
        wert = zeile["marktwert_eur"]
        lohnt = [stufe for stufe, grenze in sorted(grenzen.items(), key=lambda x: x[1])
                 if grenze <= wert]
        zeilen.append(f"{wert:>12}{zeile['hausrunde_eur']:>16}"
                      f"{zeile['hausrunde_anteil'] * 100:>8.1f}%"
                      f"{zeile['vollpruefung_eur']:>19}"
                      f"{zeile['vollpruefung_anteil'] * 100:>8.1f}%"
                      f"{(lohnt[-1] if lohnt else 'nur kostenlose Schritte'):>26}")
    zeilen.append("")
    zeilen.append("Pruefgrenzen (ab welchem Marktwert sich die Stufe rechnet)")
    zeilen.append("-" * 100)
    kosten = (daten.get("pruefgrenze", {}) or {}).get("kosten_je_stufe_eur", {}) or {}
    for stufe, grenze in sorted(grenzen.items(), key=lambda x: x[1]):
        text = "immer (kostenlos)" if grenze == 0 else f"ab {grenze:,.0f} EUR".replace(",", ".")
        zeilen.append(f"{stufe:<20}{kosten.get(stufe, 0):>6} EUR   {text}")
    return "\n".join(zeilen)


# -------------------------------------------------------------------------------- main

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Inspektionsdaten pruefen (daten/inspektion.json).")
    parser.add_argument("--basis", default=None, help="Projektordner Autohaus/")
    parser.add_argument("--kurz", action="store_true", help="Nur Befunde und Ergebniszeile")
    parser.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    parser.add_argument("--tabelle", action="store_true", help="Nur die Tabellen")
    args = parser.parse_args(argv)

    basis = args.basis or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

    try:
        kanon, kanon_hinweis = lade_kanon_robust(basis)
        daten = lies_json(basis, INSPEKTION_DATEI)
        katalog = lies_json(basis, KATALOG_DATEI)
    except (KanonFehler, OSError, json.JSONDecodeError) as e:
        print(f"FEHLER: {e}")
        return 1
    try:
        preismodell = lies_json(basis, PREISMODELL_DATEI)
    except KanonFehler:
        preismodell = None

    if args.tabelle:
        print(tabelle_mangelarten(daten))
        print(tabelle_rechnung(daten))
        return 0

    befunde = pruefe_inspektion(daten, kanon, katalog, preismodell, kanon_hinweis)
    fehler = [b for b in befunde if b.stufe == FEHLER]
    warnungen = [b for b in befunde if b.stufe == WARNUNG]
    hinweise = [b for b in befunde if b.stufe == HINWEIS]

    for stufe, liste in ((FEHLER, fehler), (WARNUNG, warnungen), (HINWEIS, hinweise)):
        if not liste:
            continue
        print(f"\n--- {stufe} ({len(liste)}) ---")
        for b in liste:
            print(f"  {b}")

    if not args.kurz:
        print(tabelle_mangelarten(daten))
        print(tabelle_rechnung(daten))
        k = daten.get("kennzahlen", {})
        print("")
        print(f"Mengen: {k.get('pruefschritte')} Pruefschritte, {k.get('mangelarten')} Mangelarten, "
              f"{k.get('hinweise_gesamt')} Hinweise, {k.get('betrugsmuster')} Betrugsmuster, "
              f"{k.get('einkaufsquellen')} Einkaufsquellen, {k.get('anzeigenfloskeln')} Anzeigenfloskeln.")

    print(f"\nErgebnis: {len(fehler)} Fehler, {len(warnungen)} Warnungen, {len(hinweise)} Hinweise.")
    if fehler:
        print("NICHT IN ORDNUNG.")
        return 1
    if args.streng and warnungen:
        print("NICHT IN ORDNUNG (--streng: Warnungen zaehlen wie Fehler).")
        return 1
    print("IN ORDNUNG: keine Fehler gefunden.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
