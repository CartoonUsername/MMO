#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer die Weltbibel-Daten des Spiels "Autohaus" (Arbeitstitel).

Geprueft wird daten/welt.json gegen daten/kanon.json und die Ergaenzungen in
daten/kanon_vorschlaege/. Das Kapitel dazu ist docs/kapitel/01-Weltbibel.md.

Was dieses Skript prueft:
  1. Echtes UTF-8, gueltiges JSON, oberste Ebene ein Objekt, Kopf vollstaendig.
  2. Jede Figuren-ID steht im Kanon, und jede Kanon-Person kommt in der Weltbibel vor.
  3. Jede Region hat ein vollstaendiges Nachfrageprofil: alle Segmente des Kanons,
     jedes mit einer positiven Zahl, kein unbekanntes Segment.
  4. Beziehungen sind beidseitig stimmig: die Gegenart muss in 'gegenstuecke' der Hinart
     stehen und umgekehrt; kein Selbstbezug, kein Paar zweimal.
  5. Deutsch und Englisch sind gesetzt: die Pflichtfelder je Liste (siehe SPRACHPFLICHT)
     und zusaetzlich jedes Feld auf _de, das kein gefuelltes _en hat (und umgekehrt).
  6. Querverweise: Orte, Regionen, Strassen, Personen, Segmente, Ereignisse, Monate.
  7. Kein Widerspruch zum Kanon: Region eines Ortes muss in beiden Dateien gleich sein.

Drei Stufen von Befunden:
  FEHLER   – die Datei ist unbrauchbar oder zeigt ins Leere. Exit-Code 1.
  WARNUNG  – verdaechtig, aber nicht sicher falsch. Exit-Code 0, mit --streng 1.
  HINWEIS  – Buchhaltung: Mengen, nicht geprueftes, uebersprungene Dateien.

Aufruf:
    python3 tools/validate_welt.py                 # alles pruefen
    python3 tools/validate_welt.py --kurz          # nur die Ergebniszeilen
    python3 tools/validate_welt.py --streng        # Warnungen zaehlen wie Fehler
    python3 tools/validate_welt.py --nur-kanon     # Vorschlagsdateien NICHT mitzaehlen
    python3 tools/validate_welt.py --basis /pfad   # anderer Projektordner

Exit-Code: 0 = in Ordnung, 1 = Fehler gefunden.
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
    "Befund", "FEHLER", "WARNUNG", "HINWEIS", "WELT_DATEI", "SPRACHPFLICHT", "LISTEN_MIT_ID",
    "lies_json", "lade_kanon_tolerant", "kanon_mengen", "sammle_sprachpaare",
    "pruefe_kopf", "pruefe_sprachen", "pruefe_ids", "pruefe_figuren", "pruefe_regionen",
    "pruefe_orte", "pruefe_strassen", "pruefe_betriebe", "pruefe_medien", "pruefe_kalender",
    "pruefe_rivale", "pruefe_beziehungen", "pruefe_welt", "main",
]

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

WELT_DATEI = os.path.join("daten", "welt.json")
VORSCHLAGS_ORDNER = os.path.join("daten", "kanon_vorschlaege")

# Je Liste: Feldnamen, zu denen es sowohl <name>_de als auch <name>_en geben MUSS.
SPRACHPFLICHT: dict[str, tuple[str, ...]] = {
    "gebiete": ("name", "art"),
    "regionen": ("name", "kurz"),
    "strassen": ("name", "art"),
    "orte": ("name", "art"),
    "figuren": ("name", "rolle", "will"),
    "beziehungsarten": ("name",),
    "jahreskalender": ("name",),
    "wiederkehrende_rhythmen": ("name",),
    "medien": ("name", "art", "erscheint"),
    "betriebe": ("name", "art"),
    "motive_und_themen": ("name", "kern"),
    "nicht_enthalten": ("regel",),
}

# Objekte (keine Listen) mit Sprachpflicht.
SPRACHPFLICHT_OBJEKT: dict[str, tuple[str, ...]] = {
    "stadt": ("name", "fluss"),
    "rivale": ("name", "art"),
}

# Listen, deren Eintraege eine eindeutige ID nach den Kanon-Regeln brauchen.
LISTEN_MIT_ID = (
    "gebiete", "regionen", "strassen", "orte", "figuren", "beziehungsarten",
    "jahreskalender", "wiederkehrende_rhythmen", "medien", "betriebe",
    "motive_und_themen", "nicht_enthalten", "offene_fragen",
)

KOPFFELDER = ("version", "regelversion", "stand", "kapitel", "status")

PFLICHTLISTEN = (
    "gebiete", "regionen", "strassen", "orte", "figuren", "beziehungsarten", "beziehungen",
    "jahreskalender", "medien", "betriebe", "motive_und_themen", "nicht_enthalten",
)


class Befund:
    """Ein einzelner Befund mit Stufe, Ort in der Datei und Text."""

    def __init__(self, stufe: str, pfad: str, text: str) -> None:
        self.stufe = stufe
        self.pfad = pfad
        self.text = text

    def zeile(self) -> str:
        return f"  {self.stufe:<8} {self.pfad:<34} {self.text}"

    def __repr__(self) -> str:  # nur fuer Testausgaben
        return f"Befund({self.stufe}, {self.pfad!r}, {self.text!r})"


# --------------------------------------------------------------------------- lesen

def lies_json(pfad: str) -> tuple[object | None, list[Befund]]:
    """Eine Datei als UTF-8 lesen und als JSON auswerten."""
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
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        return None, [Befund(FEHLER, name, f"Kein gueltiges JSON: {e}")]
    if not isinstance(daten, dict):
        return None, [Befund(FEHLER, name, "Oberste Ebene muss ein Objekt sein.")]
    return daten, []


def lade_kanon_tolerant(basis: str, nur_kanon: bool = False) -> tuple[dict, list[Befund]]:
    """Kanon laden. Vorschlagsdateien werden mitgemischt, soweit sie lesbar sind.

    kanon_lib.lade_kanon bricht ab, sobald EINE Vorschlagsdatei gegen die Regeln verstoesst.
    Fuer diesen Pruefer ist das zu scharf: eine fremde, fehlerhafte Datei darf die Pruefung
    der Weltbibel nicht verhindern. Deshalb wird zuerst lade_kanon versucht und bei einem
    Fehler auf eine eigene, nachsichtige Zusammenfuehrung ausgewichen; der Grund wird als
    WARNUNG gemeldet, damit er nicht untergeht.
    """
    befunde: list[Befund] = []
    if not nur_kanon:
        try:
            return lade_kanon(basis), befunde
        except KanonFehler as e:
            befunde.append(Befund(WARNUNG, "kanon_vorschlaege",
                                  f"kanon_lib.lade_kanon bricht ab ({e}). Es wird nachsichtig "
                                  f"zusammengefuehrt; der genannte Fehler gehoert einem anderen "
                                  f"Kapitel und ist dort zu beheben."))

    kanon, kanon_befunde = lies_json(os.path.join(basis, "daten", "kanon.json"))
    befunde.extend(kanon_befunde)
    if kanon is None:
        return {}, befunde
    kanon = dict(kanon)
    kanon["_vorschlagsdateien"] = []
    if nur_kanon:
        befunde.append(Befund(HINWEIS, "kanon_vorschlaege",
                              "--nur-kanon: Vorschlagsdateien werden nicht mitgezaehlt."))
        return kanon, befunde

    ordner = os.path.join(basis, VORSCHLAGS_ORDNER)
    if not os.path.isdir(ordner):
        return kanon, befunde
    for name in sorted(os.listdir(ordner)):
        if not name.endswith(".json"):
            continue
        zusatz, lesebefunde = lies_json(os.path.join(ordner, name))
        if zusatz is None:
            befunde.extend(Befund(WARNUNG, f"kanon_vorschlaege/{name}", b.text) for b in lesebefunde)
            continue
        kanon["_vorschlagsdateien"].append(name)
        for schluessel, wert in zusatz.items():
            if schluessel.startswith("_") or schluessel in ("version", "regelversion", "stand", "kapitel"):
                continue
            if not isinstance(wert, list) or not isinstance(kanon.get(schluessel), list):
                continue
            vorhanden = {e.get("id") for e in kanon[schluessel] if isinstance(e, dict)}
            for eintrag in wert:
                if isinstance(eintrag, dict) and eintrag.get("id") not in vorhanden:
                    kanon[schluessel].append(eintrag)
    return kanon, befunde


def kanon_mengen(kanon: dict) -> dict[str, set[str]]:
    """Die IDs aus dem Kanon, auf die die Weltbibel zeigen darf."""
    def ids(schluessel: str) -> set[str]:
        wert = kanon.get(schluessel)
        if not isinstance(wert, list):
            return set()
        return {e["id"] for e in wert if isinstance(e, dict) and isinstance(e.get("id"), str)}

    welt = kanon.get("welt") if isinstance(kanon.get("welt"), dict) else {}
    stadt = welt.get("stadt") if isinstance(welt.get("stadt"), dict) else {}
    nachbar = stadt.get("nachbarstadt") if isinstance(stadt.get("nachbarstadt"), dict) else {}

    regionen = {r["id"] for r in (welt.get("regionen") or [])
                if isinstance(r, dict) and isinstance(r.get("id"), str)}
    if isinstance(nachbar.get("id"), str):
        regionen.add(nachbar["id"])

    kalender = welt.get("kalender") if isinstance(welt.get("kalender"), dict) else {}
    monate = {m for m in (kalender.get("monate") or []) if isinstance(m, str)}
    tage_pro_monat = kalender.get("tage_pro_monat")

    return {
        "personen": ids("personen"),
        "orte": ids("orte"),
        "segmente": ids("segmente"),
        "ereignisse": ids("ereignisse"),
        "kundentypen": ids("kundentypen"),
        "regionen": regionen,
        "stadt": {stadt["id"]} if isinstance(stadt.get("id"), str) else set(),
        "monate": monate,
        "tage_pro_monat": {str(tage_pro_monat)} if isinstance(tage_pro_monat, int) else set(),
    }


# ------------------------------------------------------------------------ sprachen

def _gefuellt(wert: object) -> bool:
    if isinstance(wert, str):
        return wert.strip() != ""
    return isinstance(wert, (dict, list)) and len(wert) > 0


def sammle_sprachpaare(daten: object, pfad: str = "") -> list[Befund]:
    """Zu jedem Feld auf _de muss ein gefuelltes Feld auf _en gehoeren und umgekehrt.

    Zusaetzlich: ein Objekt mit 'de' oder 'en' braucht beide Seiten gefuellt
    (so stehen die Beispielsaetze der Figuren in der Datei).
    """
    befunde: list[Befund] = []
    if isinstance(daten, dict):
        basen = {s[:-3] for s in daten if isinstance(s, str) and (s.endswith("_de") or s.endswith("_en"))}
        for basis in sorted(basen):
            de_gefuellt = _gefuellt(daten.get(f"{basis}_de")) or _gefuellt(daten.get(basis))
            en_gefuellt = _gefuellt(daten.get(f"{basis}_en"))
            if de_gefuellt and not en_gefuellt:
                befunde.append(Befund(FEHLER, pfad or "(Wurzel)",
                                      f"'{basis}_de' ist gefuellt, '{basis}_en' fehlt oder ist leer. "
                                      f"Deutsch und Englisch sind beide Pflicht."))
            if en_gefuellt and not de_gefuellt:
                befunde.append(Befund(FEHLER, pfad or "(Wurzel)",
                                      f"'{basis}_en' ist gefuellt, '{basis}_de' fehlt oder ist leer. "
                                      f"Deutsch und Englisch sind beide Pflicht."))
        if ("de" in daten or "en" in daten) and not (_gefuellt(daten.get("de")) and _gefuellt(daten.get("en"))):
            befunde.append(Befund(FEHLER, pfad or "(Wurzel)",
                                  "Sprachobjekt braucht 'de' und 'en', beide gefuellt."))
        for schluessel, wert in daten.items():
            befunde.extend(sammle_sprachpaare(wert, f"{pfad}.{schluessel}" if pfad else str(schluessel)))
    elif isinstance(daten, list):
        for i, wert in enumerate(daten):
            befunde.extend(sammle_sprachpaare(wert, f"{pfad}[{i}]" if pfad else f"[{i}]"))
    return befunde


def pruefe_sprachen(welt: dict) -> list[Befund]:
    """Pflichtfelder je Liste und je Objekt, dazu die allgemeine Paarpruefung."""
    befunde = sammle_sprachpaare(welt)
    for schluessel, felder in SPRACHPFLICHT.items():
        eintraege = welt.get(schluessel)
        if not isinstance(eintraege, list):
            continue
        for eintrag in eintraege:
            if not isinstance(eintrag, dict):
                continue
            kennung = eintrag.get("id", "?")
            for feld in felder:
                for seite in ("de", "en"):
                    if not _gefuellt(eintrag.get(f"{feld}_{seite}")):
                        befunde.append(Befund(FEHLER, f"{schluessel}:{kennung}",
                                              f"Pflichtfeld '{feld}_{seite}' fehlt oder ist leer."))
    for schluessel, felder in SPRACHPFLICHT_OBJEKT.items():
        eintrag = welt.get(schluessel)
        if not isinstance(eintrag, dict):
            continue
        for feld in felder:
            for seite in ("de", "en"):
                if not _gefuellt(eintrag.get(f"{feld}_{seite}")):
                    befunde.append(Befund(FEHLER, schluessel,
                                          f"Pflichtfeld '{feld}_{seite}' fehlt oder ist leer."))
    return befunde


# ----------------------------------------------------------------------- struktur

def pruefe_kopf(welt: dict) -> list[Befund]:
    befunde: list[Befund] = []
    for feld in KOPFFELDER:
        if not _gefuellt(welt.get(feld)) and not isinstance(welt.get(feld), int):
            befunde.append(Befund(FEHLER, "(Kopf)", f"Kopffeld '{feld}' fehlt."))
    for liste in PFLICHTLISTEN:
        wert = welt.get(liste)
        if not isinstance(wert, list) or not wert:
            befunde.append(Befund(FEHLER, "(Kopf)", f"Liste '{liste}' fehlt oder ist leer."))
    return befunde


def pruefe_ids(welt: dict) -> list[Befund]:
    """Jede Liste mit IDs: Muster nach kanon.id_konventionen, keine Doppelung."""
    befunde: list[Befund] = []
    for schluessel in LISTEN_MIT_ID:
        eintraege = welt.get(schluessel)
        if not isinstance(eintraege, list):
            continue
        gesehen: set[str] = set()
        for i, eintrag in enumerate(eintraege):
            if not isinstance(eintrag, dict):
                befunde.append(Befund(FEHLER, f"{schluessel}[{i}]", "Eintrag ist kein Objekt."))
                continue
            kennung = eintrag.get("id")
            if not isinstance(kennung, str):
                befunde.append(Befund(FEHLER, f"{schluessel}[{i}]", "Feld 'id' fehlt."))
                continue
            if not ID_MUSTER.match(kennung):
                befunde.append(Befund(FEHLER, f"{schluessel}:{kennung}",
                                      "ID verstoesst gegen kanon.id_konventionen (nur a-z, 0-9, "
                                      "Unterstrich, hoechstens 48 Zeichen)."))
            if kennung in gesehen:
                befunde.append(Befund(FEHLER, f"{schluessel}:{kennung}",
                                      "ID kommt in dieser Liste zweimal vor."))
            gesehen.add(kennung)
    return befunde


def pruefe_figuren(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    figuren = welt.get("figuren")
    if not isinstance(figuren, list):
        return befunde
    personen = mengen["personen"]
    gesehen: set[str] = set()
    for figur in figuren:
        if not isinstance(figur, dict):
            continue
        kennung = figur.get("id")
        if not isinstance(kennung, str):
            continue
        gesehen.add(kennung)
        pfad = f"figuren:{kennung}"
        if personen and kennung not in personen:
            befunde.append(Befund(FEHLER, pfad,
                                  "Figur steht nicht im Kanon. Neue Figuren gehoeren nach "
                                  "daten/kanon_vorschlaege/, nicht nach welt.json."))
        if figur.get("bereich") not in ("geschaeft", "privat", "beides"):
            befunde.append(Befund(FEHLER, pfad,
                                  f"'bereich' muss geschaeft, privat oder beides sein, "
                                  f"ist '{figur.get('bereich')}'."))
        region = figur.get("region")
        if region is not None and mengen["regionen"] and region not in mengen["regionen"]:
            befunde.append(Befund(FEHLER, pfad, f"Region '{region}' ist im Kanon unbekannt."))
        ort = figur.get("ort")
        if ort is not None and mengen["orte"] and ort not in mengen["orte"]:
            befunde.append(Befund(FEHLER, pfad, f"Ort '{ort}' ist im Kanon unbekannt."))
        saetze = figur.get("beispielsaetze")
        if not isinstance(saetze, list) or len(saetze) < 2:
            befunde.append(Befund(WARNUNG, pfad,
                                  "Weniger als zwei Beispielsaetze. Die Weltbibel verlangt zwei, "
                                  "damit K4 die Stimme der Figur treffen kann."))
        entwicklung = figur.get("entwicklung")
        if not isinstance(entwicklung, list) or len(entwicklung) != 3:
            befunde.append(Befund(WARNUNG, pfad,
                                  "'entwicklung' sollte genau drei Stufen haben (R4 §6.4: drei "
                                  "Stufen, je eine geschriebene Szene, kein Zuneigungszaehler)."))
        for feld in ("aussehen", "herkunft", "beruf", "sprechweise", "verbirgt", "zum_spieler"):
            if not _gefuellt(figur.get(feld)):
                befunde.append(Befund(FEHLER, pfad, f"Pflichtfeld '{feld}' fehlt oder ist leer."))
    for person in sorted(personen - gesehen):
        befunde.append(Befund(FEHLER, "figuren",
                              f"Kanon-Person '{person}' fehlt in der Weltbibel. Jede Person des "
                              f"Kanons muss ausgearbeitet sein."))
    return befunde


def pruefe_regionen(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    regionen = welt.get("regionen")
    if not isinstance(regionen, list):
        return befunde
    segmente = mengen["segmente"]
    for region in regionen:
        if not isinstance(region, dict):
            continue
        kennung = region.get("id", "?")
        pfad = f"regionen:{kennung}"
        if mengen["regionen"] and kennung not in mengen["regionen"]:
            befunde.append(Befund(FEHLER, pfad, "Region steht nicht in kanon.welt.regionen."))
        nachfrage = region.get("nachfrage")
        if not isinstance(nachfrage, dict) or not nachfrage:
            befunde.append(Befund(FEHLER, pfad, "'nachfrage' fehlt. Jede Region braucht ein "
                                                "vollstaendiges Nachfrageprofil."))
            continue
        for fehlend in sorted(segmente - set(nachfrage)):
            befunde.append(Befund(FEHLER, pfad,
                                  f"Nachfrageprofil unvollstaendig: Segment '{fehlend}' fehlt."))
        for unbekannt in sorted(set(nachfrage) - segmente):
            if segmente:
                befunde.append(Befund(FEHLER, pfad,
                                      f"Nachfrageprofil nennt '{unbekannt}', das kein Segment "
                                      f"des Kanons ist."))
        for segment, wert in sorted(nachfrage.items()):
            if isinstance(wert, bool) or not isinstance(wert, (int, float)) or wert <= 0:
                befunde.append(Befund(FEHLER, pfad,
                                      f"Nachfrage fuer '{segment}' ist keine positive Zahl "
                                      f"(ist {wert!r})."))
        faktor = region.get("preisniveau_faktor")
        if isinstance(faktor, (int, float)) and not isinstance(faktor, bool):
            if not 0.85 <= faktor <= 1.15:
                befunde.append(Befund(WARNUNG, pfad,
                                      f"preisniveau_faktor {faktor} liegt aussen vor der Streuung, "
                                      f"die R1 §2.10 belegt (rund 5 bis 10 Prozent)."))
        else:
            befunde.append(Befund(FEHLER, pfad, "'preisniveau_faktor' fehlt oder ist keine Zahl."))
        for kundentyp in region.get("kundentypen_schwerpunkt") or []:
            if mengen["kundentypen"] and kundentyp not in mengen["kundentypen"]:
                befunde.append(Befund(FEHLER, pfad, f"Kundentyp '{kundentyp}' ist unbekannt."))
    return befunde


def _strassen_ids(welt: dict) -> set[str]:
    return {s["id"] for s in (welt.get("strassen") or [])
            if isinstance(s, dict) and isinstance(s.get("id"), str)}


def _gebiets_ids(welt: dict, mengen: dict[str, set[str]]) -> set[str]:
    """Gueltige Werte fuer 'gebiet': Stadt, eigene Gebiete, Regionen."""
    eigene = {g["id"] for g in (welt.get("gebiete") or [])
              if isinstance(g, dict) and isinstance(g.get("id"), str)}
    return eigene | mengen["regionen"] | mengen["stadt"]


def pruefe_orte(welt: dict, kanon: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    orte = welt.get("orte")
    if not isinstance(orte, list):
        return befunde
    kanon_orte = {o["id"]: o for o in (kanon.get("orte") or [])
                  if isinstance(o, dict) and isinstance(o.get("id"), str)}
    strassen = _strassen_ids(welt)
    gesehen: set[str] = set()
    for ort in orte:
        if not isinstance(ort, dict):
            continue
        kennung = ort.get("id", "?")
        pfad = f"orte:{kennung}"
        gesehen.add(kennung)
        if kanon_orte and kennung not in kanon_orte:
            befunde.append(Befund(FEHLER, pfad, "Ort steht nicht im Kanon."))
        elif kennung in kanon_orte:
            kanon_region = kanon_orte[kennung].get("region")
            if ort.get("region") != kanon_region:
                befunde.append(Befund(FEHLER, pfad,
                                      f"Region widerspricht dem Kanon: hier '{ort.get('region')}', "
                                      f"im Kanon '{kanon_region}'."))
        strasse = ort.get("strasse")
        if strasse is not None and strasse not in strassen:
            befunde.append(Befund(FEHLER, pfad, f"Strasse '{strasse}' steht nicht in welt.strassen."))
        for feld in ("atmosphaere", "erste_zeile"):
            if not _gefuellt(ort.get(feld)):
                befunde.append(Befund(WARNUNG, pfad, f"Feld '{feld}' fehlt – der Ort hat keine Stimmung."))
        for person in ort.get("personen") or []:
            if mengen["personen"] and person not in mengen["personen"]:
                befunde.append(Befund(FEHLER, pfad, f"Person '{person}' ist im Kanon unbekannt."))
    for fehlend in sorted(set(kanon_orte) - gesehen):
        befunde.append(Befund(WARNUNG, "orte",
                              f"Kanon-Ort '{fehlend}' kommt in der Weltbibel nicht vor."))
    return befunde


def pruefe_strassen(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    for strasse in welt.get("strassen") or []:
        if not isinstance(strasse, dict):
            continue
        pfad = f"strassen:{strasse.get('id', '?')}"
        region = strasse.get("region")
        if mengen["regionen"] and region not in mengen["regionen"]:
            befunde.append(Befund(FEHLER, pfad, f"Region '{region}' ist im Kanon unbekannt."))
        if not _gefuellt(strasse.get("beschreibung")):
            befunde.append(Befund(WARNUNG, pfad, "Feld 'beschreibung' fehlt."))
    bekannt = _strassen_ids(welt)
    for region in welt.get("regionen") or []:
        if not isinstance(region, dict):
            continue
        for strasse in region.get("strassen") or []:
            if strasse not in bekannt:
                befunde.append(Befund(FEHLER, f"regionen:{region.get('id', '?')}",
                                      f"Strasse '{strasse}' steht nicht in welt.strassen."))
    return befunde


def pruefe_betriebe(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    for betrieb in welt.get("betriebe") or []:
        if not isinstance(betrieb, dict):
            continue
        pfad = f"betriebe:{betrieb.get('id', '?')}"
        if mengen["regionen"] and betrieb.get("region") not in mengen["regionen"]:
            befunde.append(Befund(FEHLER, pfad, f"Region '{betrieb.get('region')}' ist unbekannt."))
        if mengen["orte"] and betrieb.get("ort") not in mengen["orte"]:
            befunde.append(Befund(FEHLER, pfad, f"Ort '{betrieb.get('ort')}' ist im Kanon unbekannt."))
        person = betrieb.get("person")
        if person is not None and mengen["personen"] and person not in mengen["personen"]:
            befunde.append(Befund(FEHLER, pfad, f"Person '{person}' ist im Kanon unbekannt."))
        if person is None and not _gefuellt(betrieb.get("inhaber_rolle")):
            befunde.append(Befund(FEHLER, pfad,
                                  "Ohne 'person' braucht ein Betrieb 'inhaber_rolle', damit der "
                                  "Inhaber beschrieben ist, ohne das Figurenbudget zu verbrauchen."))
        if not _gefuellt(betrieb.get("rolle_im_spiel")):
            befunde.append(Befund(FEHLER, pfad, "Feld 'rolle_im_spiel' fehlt."))
    return befunde


def pruefe_medien(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    gebiete = _gebiets_ids(welt, mengen)
    for medium in welt.get("medien") or []:
        if not isinstance(medium, dict):
            continue
        pfad = f"medien:{medium.get('id', '?')}"
        if medium.get("gebiet") not in gebiete:
            befunde.append(Befund(FEHLER, pfad,
                                  f"Gebiet '{medium.get('gebiet')}' ist weder Stadt noch Gebiet "
                                  f"noch Region."))
        person = medium.get("person")
        if person is not None and mengen["personen"] and person not in mengen["personen"]:
            befunde.append(Befund(FEHLER, pfad, f"Person '{person}' ist im Kanon unbekannt."))
        ort = medium.get("ort")
        if ort is not None and mengen["orte"] and ort not in mengen["orte"]:
            befunde.append(Befund(FEHLER, pfad, f"Ort '{ort}' ist im Kanon unbekannt."))
        for feld in ("haltung", "wirkung"):
            if not _gefuellt(medium.get(feld)):
                befunde.append(Befund(FEHLER, pfad, f"Feld '{feld}' fehlt."))
    return befunde


ERLAUBTE_KALENDERARTEN = ("fest", "messe", "saison", "stichtag", "jahreswechsel")


def pruefe_kalender(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    gebiete = _gebiets_ids(welt, mengen)
    tage = mengen["tage_pro_monat"]
    hoechster_tag = int(next(iter(tage))) if tage else 28
    for eintrag in welt.get("jahreskalender") or []:
        if not isinstance(eintrag, dict):
            continue
        pfad = f"jahreskalender:{eintrag.get('id', '?')}"
        if eintrag.get("art") not in ERLAUBTE_KALENDERARTEN:
            befunde.append(Befund(FEHLER, pfad,
                                  f"'art' muss eines von {', '.join(ERLAUBTE_KALENDERARTEN)} sein, "
                                  f"ist '{eintrag.get('art')}'."))
        monat = eintrag.get("monat")
        if mengen["monate"] and monat not in mengen["monate"]:
            befunde.append(Befund(FEHLER, pfad, f"Monat '{monat}' steht nicht in kanon.welt.kalender."))
        tag = eintrag.get("tag_im_monat")
        if isinstance(tag, bool) or not isinstance(tag, int) or not 1 <= tag <= hoechster_tag:
            befunde.append(Befund(FEHLER, pfad,
                                  f"'tag_im_monat' muss zwischen 1 und {hoechster_tag} liegen "
                                  f"(ist {tag!r})."))
        dauer = eintrag.get("dauer_tage")
        if isinstance(dauer, bool) or not isinstance(dauer, int) or dauer < 1:
            befunde.append(Befund(FEHLER, pfad, f"'dauer_tage' muss mindestens 1 sein (ist {dauer!r})."))
        if eintrag.get("gebiet") not in gebiete:
            befunde.append(Befund(FEHLER, pfad,
                                  f"Gebiet '{eintrag.get('gebiet')}' ist weder Stadt noch Gebiet "
                                  f"noch Region."))
        vorlauf = eintrag.get("vorankuendigung_tage")
        if isinstance(vorlauf, bool) or not isinstance(vorlauf, int) or vorlauf < 0:
            befunde.append(Befund(FEHLER, pfad,
                                  "'vorankuendigung_tage' fehlt. R10 §M.5 verlangt Vorlauf, damit "
                                  "Vorbereitung moeglich ist und nicht Pech entscheidet."))
        ereignisse = eintrag.get("ereignisse")
        if not isinstance(ereignisse, list) or not ereignisse:
            befunde.append(Befund(FEHLER, pfad, "'ereignisse' fehlt oder ist leer."))
            continue
        for kennung in ereignisse:
            if mengen["ereignisse"] and kennung not in mengen["ereignisse"]:
                befunde.append(Befund(FEHLER, pfad,
                                      f"Ereignis '{kennung}' steht nicht im Kanon. Neue Ereignisse "
                                      f"gehoeren nach daten/kanon_vorschlaege/."))
        for feld in ("wirkung", "erzaehlhaken"):
            if not _gefuellt(eintrag.get(feld)):
                befunde.append(Befund(WARNUNG, pfad, f"Feld '{feld}' fehlt."))
    return befunde


def pruefe_rivale(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    rivale = welt.get("rivale")
    if not isinstance(rivale, dict):
        return [Befund(FEHLER, "rivale", "Abschnitt 'rivale' fehlt.")]
    person = rivale.get("person")
    if mengen["personen"] and person not in mengen["personen"]:
        befunde.append(Befund(FEHLER, "rivale", f"Person '{person}' ist im Kanon unbekannt."))
    ort = rivale.get("ort")
    if mengen["orte"] and ort not in mengen["orte"]:
        befunde.append(Befund(FEHLER, "rivale", f"Ort '{ort}' ist im Kanon unbekannt."))
    if rivale.get("spielt_nach_denselben_regeln") is not True:
        befunde.append(Befund(FEHLER, "rivale",
                              "'spielt_nach_denselben_regeln' muss true sein (Leitplanke: keine "
                              "Sonderrechte fuer die KI)."))
    if not isinstance(rivale.get("methoden"), list) or not rivale["methoden"]:
        befunde.append(Befund(FEHLER, "rivale", "'methoden' fehlt oder ist leer."))
    if not isinstance(rivale.get("schwaechen"), list) or not rivale["schwaechen"]:
        befunde.append(Befund(FEHLER, "rivale",
                              "'schwaechen' fehlt. Ein Rivale ohne Schwaechen ist eine Karikatur."))
    if not _gefuellt(rivale.get("was_der_rivale_nicht_ist")):
        befunde.append(Befund(WARNUNG, "rivale", "Feld 'was_der_rivale_nicht_ist' fehlt."))
    for methode in rivale.get("methoden") or []:
        if isinstance(methode, dict) and not _gefuellt(methode.get("gegenmittel")):
            befunde.append(Befund(WARNUNG, f"rivale.methoden:{methode.get('id', '?')}",
                                  "Kein 'gegenmittel' genannt – der Spieler haette keine Antwort."))
    return befunde


def pruefe_beziehungen(welt: dict, mengen: dict[str, set[str]]) -> list[Befund]:
    befunde: list[Befund] = []
    arten = {}
    for art in welt.get("beziehungsarten") or []:
        if not isinstance(art, dict) or not isinstance(art.get("id"), str):
            continue
        gegenstuecke = art.get("gegenstuecke")
        if not isinstance(gegenstuecke, list) or not gegenstuecke:
            befunde.append(Befund(FEHLER, f"beziehungsarten:{art['id']}",
                                  "'gegenstuecke' fehlt oder ist leer. Ohne Gegenstueck laesst sich "
                                  "nicht pruefen, ob eine Beziehung beidseitig stimmt."))
            continue
        arten[art["id"]] = gegenstuecke
    for kennung, gegenstuecke in sorted(arten.items()):
        for gegen in gegenstuecke:
            if gegen not in arten:
                befunde.append(Befund(FEHLER, f"beziehungsarten:{kennung}",
                                      f"Gegenstueck '{gegen}' ist keine bekannte Beziehungsart."))
            elif kennung not in arten.get(gegen, []):
                befunde.append(Befund(FEHLER, f"beziehungsarten:{kennung}",
                                      f"Gegenstueck '{gegen}' nennt '{kennung}' nicht zurueck. "
                                      f"Gegenstuecke muessen sich gegenseitig nennen."))

    figuren = {f["id"] for f in (welt.get("figuren") or [])
               if isinstance(f, dict) and isinstance(f.get("id"), str)}
    paare: dict[frozenset[str], str] = {}
    beteiligt: set[str] = set()
    for i, beziehung in enumerate(welt.get("beziehungen") or []):
        pfad = f"beziehungen[{i}]"
        if not isinstance(beziehung, dict):
            befunde.append(Befund(FEHLER, pfad, "Eintrag ist kein Objekt."))
            continue
        von, nach = beziehung.get("von"), beziehung.get("nach")
        pfad = f"beziehungen:{von}->{nach}"
        for rolle, wert in (("von", von), ("nach", nach)):
            if not isinstance(wert, str):
                befunde.append(Befund(FEHLER, pfad, f"Feld '{rolle}' fehlt."))
            elif mengen["personen"] and wert not in mengen["personen"]:
                befunde.append(Befund(FEHLER, pfad, f"Person '{wert}' ist im Kanon unbekannt."))
            elif figuren and wert not in figuren:
                befunde.append(Befund(FEHLER, pfad, f"Person '{wert}' ist keine Figur der Weltbibel."))
        if not isinstance(von, str) or not isinstance(nach, str):
            continue
        if von == nach:
            befunde.append(Befund(FEHLER, pfad, "Selbstbezug: 'von' und 'nach' sind dieselbe Person."))
            continue
        paar = frozenset((von, nach))
        if paar in paare:
            befunde.append(Befund(FEHLER, pfad,
                                  f"Dieses Paar steht schon in {paare[paar]}. Jede Beziehung wird "
                                  f"genau einmal beschrieben, mit beiden Richtungen im Eintrag."))
        else:
            paare[paar] = pfad
        beteiligt.update(paar)
        hin, zurueck = beziehung.get("art_von_nach"), beziehung.get("art_nach_von")
        if hin not in arten:
            befunde.append(Befund(FEHLER, pfad, f"'art_von_nach' ist unbekannt: '{hin}'."))
        if zurueck not in arten:
            befunde.append(Befund(FEHLER, pfad, f"'art_nach_von' ist unbekannt: '{zurueck}'."))
        if hin in arten and zurueck in arten:
            if zurueck not in arten[hin]:
                befunde.append(Befund(FEHLER, pfad,
                                      f"Nicht beidseitig stimmig: zu '{hin}' passt kein '{zurueck}'. "
                                      f"Erlaubt waere: {', '.join(arten[hin])}."))
            if hin not in arten[zurueck]:
                befunde.append(Befund(FEHLER, pfad,
                                      f"Nicht beidseitig stimmig: zu '{zurueck}' passt kein '{hin}'. "
                                      f"Erlaubt waere: {', '.join(arten[zurueck])}."))
        if not _gefuellt(beziehung.get("beschreibung")):
            befunde.append(Befund(WARNUNG, pfad, "Feld 'beschreibung' fehlt."))
    for allein in sorted(figuren - beteiligt):
        befunde.append(Befund(WARNUNG, "beziehungen",
                              f"Figur '{allein}' steht in keiner Beziehung – sie haengt im "
                              f"Beziehungsgeflecht nicht."))
    return befunde


# ------------------------------------------------------------------------- bündeln

def pruefe_welt(basis: str = ".", nur_kanon: bool = False) -> tuple[list[Befund], dict, dict]:
    """Alles pruefen. Gibt Befunde, die Weltdaten und den Kanon zurueck."""
    befunde: list[Befund] = []
    kanon, kanon_befunde = lade_kanon_tolerant(basis, nur_kanon=nur_kanon)
    befunde.extend(kanon_befunde)

    welt, lesebefunde = lies_json(os.path.join(basis, WELT_DATEI))
    befunde.extend(lesebefunde)
    if welt is None:
        return befunde, {}, kanon

    mengen = kanon_mengen(kanon)
    if not mengen["personen"]:
        befunde.append(Befund(WARNUNG, "kanon.json",
                              "Keine Personen im Kanon gefunden – Querverweise auf Figuren werden "
                              "nicht geprueft."))
    befunde.extend(pruefe_kopf(welt))
    befunde.extend(pruefe_ids(welt))
    befunde.extend(pruefe_sprachen(welt))
    befunde.extend(pruefe_figuren(welt, mengen))
    befunde.extend(pruefe_regionen(welt, mengen))
    befunde.extend(pruefe_strassen(welt, mengen))
    befunde.extend(pruefe_orte(welt, kanon, mengen))
    befunde.extend(pruefe_betriebe(welt, mengen))
    befunde.extend(pruefe_medien(welt, mengen))
    befunde.extend(pruefe_kalender(welt, mengen))
    befunde.extend(pruefe_rivale(welt, mengen))
    befunde.extend(pruefe_beziehungen(welt, mengen))
    return befunde, welt, kanon


def _mengenzeilen(welt: dict) -> list[str]:
    zeilen = []
    for schluessel in ("gebiete", "regionen", "strassen", "orte", "figuren", "beziehungsarten",
                       "beziehungen", "jahreskalender", "medien", "betriebe",
                       "motive_und_themen", "nicht_enthalten", "offene_fragen"):
        wert = welt.get(schluessel)
        if isinstance(wert, list):
            zeilen.append(f"{schluessel}: {len(wert)}")
    return zeilen


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Weltbibel-Daten pruefen (daten/welt.json).")
    p.add_argument("--basis", default=".", help="Projektordner (Standard: aktueller Ordner)")
    p.add_argument("--kurz", action="store_true", help="nur die Ergebniszeilen ausgeben")
    p.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    p.add_argument("--nur-kanon", dest="nur_kanon", action="store_true",
                   help="Vorschlagsdateien nicht mitzaehlen: nur daten/kanon.json gilt")
    args = p.parse_args(argv)

    befunde, welt, kanon = pruefe_welt(args.basis, nur_kanon=args.nur_kanon)
    fehler = [b for b in befunde if b.stufe == FEHLER]
    warnungen = [b for b in befunde if b.stufe == WARNUNG]
    hinweise = [b for b in befunde if b.stufe == HINWEIS]

    if not args.kurz:
        print("Pruefung der Weltbibel –", "Regelversion:", welt.get("regelversion", "?"),
              "| Stand:", welt.get("stand", "?"),
              "| Kanon:", kanon.get("regelversion", "nicht geladen"))
        print("-" * 100)
        if welt:
            print("Mengen:", ", ".join(_mengenzeilen(welt)))
            quellen = kanon.get("_vorschlagsdateien") or []
            print("Vorschlagsdateien im Kanon:", ", ".join(quellen) if quellen else "keine")
            print("-" * 100)

    for titel, liste in ((FEHLER, fehler), (WARNUNG, warnungen), (HINWEIS, hinweise)):
        if not liste:
            continue
        if args.kurz and titel == HINWEIS:
            continue
        print(f"{titel} ({len(liste)}):")
        for b in liste:
            print(b.zeile())

    print("-" * 100)
    schlecht = len(fehler) + (len(warnungen) if args.streng else 0)
    if schlecht:
        print(f"NICHT IN ORDNUNG: {len(fehler)} Fehler, {len(warnungen)} Warnungen, "
              f"{len(hinweise)} Hinweise.")
        return 1
    print(f"IN ORDNUNG: 0 Fehler, {len(warnungen)} Warnungen, {len(hinweise)} Hinweise.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
