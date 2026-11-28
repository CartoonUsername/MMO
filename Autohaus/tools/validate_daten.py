#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Gemeinsamer Pruefer fuer alle Datendateien des Spiels "Autohaus" (Arbeitstitel).

Was dieses Skript tut:
  1. Es sucht alle Dateien in daten/ und daten/kanon_vorschlaege/ (Landkarte siehe LANDKARTE).
  2. Jede vorhandene Datei wird geprueft: echtes UTF-8, gueltiges JSON, oberste Ebene ein Objekt,
     keine doppelten IDs in derselben Liste, vollstaendige Sprachpaare (_de und _en),
     Trigger nach dem Schema aus dem Kanon, Querverweise auf Kanon-IDs.
  3. Fehlende Dateien sind KEIN Fehler. Sie werden gemeldet, weil sie noch geschrieben werden.
  4. Der Kanon selbst wird zusaetzlich mit tools/kanon_lib.pruefe_kanon geprueft.

Drei Stufen von Befunden:
  FEHLER   – die Datei ist unbrauchbar oder zeigt ins Leere. Exit-Code 1.
  WARNUNG  – verdaechtig, aber nicht sicher falsch (zum Beispiel ein Verweis auf eine ID, die
             nur in derselben Datei definiert ist). Exit-Code 0, mit --streng Exit-Code 1.
  HINWEIS  – Buchhaltung: fehlende geplante Datei, unbekannte Datei, fehlender Kopf.

Aufruf:
    python3 tools/validate_daten.py                 # alles pruefen
    python3 tools/validate_daten.py --kurz          # nur die Ergebniszeilen
    python3 tools/validate_daten.py --streng        # Warnungen zaehlen wie Fehler
    python3 tools/validate_daten.py --landkarte     # nur die Landkarte der Dateien zeigen
    python3 tools/validate_daten.py --basis /pfad   # anderer Projektordner

Exit-Code: 0 = in Ordnung, 1 = Fehler gefunden.
Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import (  # noqa: E402
    ID_MUSTER, TRIGGER_FORMEN, KanonFehler, lade_kanon, pruefe_kanon, pruefe_trigger,
)

__all__ = [
    "Befund", "FEHLER", "WARNUNG", "HINWEIS", "LANDKARTE", "REFERENZ_FELDER",
    "kanon_index", "lies_json_datei", "sammle_ids", "sammle_trigger", "sammle_fremde_formen",
    "TRIGGER_SCHLUESSEL",
    "pruefe_doppelte_ids", "pruefe_sprachpaare", "pruefe_querverweise", "pruefe_trigger_in_datei",
    "pruefe_datei", "pruefe_ordner", "main",
]

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

DATEN_ORDNER = "daten"
VORSCHLAGS_UNTERORDNER = "kanon_vorschlaege"


# --------------------------------------------------------------------------- Landkarte
# Reihenfolge wie in docs/kapitel/04a-Datenformate.md. "pflicht" bedeutet: ohne diese Datei
# startet das Spiel nicht. Alles andere ist geplant und darf fehlen.
LANDKARTE = (
    {"datei": "kanon.json", "pflicht": True, "kapitel": "K0",
     "zweck": "Woerterbuch und Adressbuch: IDs, Ereignisse, Statistiken, Schnittstellen"},
    {"datei": "preismodell.json", "pflicht": False, "kapitel": "K1",
     "zweck": "Preis-, Wertverlust-, Standzeit- und Kostenkurven"},
    {"datei": "welt.json", "pflicht": False, "kapitel": "W1",
     "zweck": "Weltbibel: Stadt, Regionen, Strassen, Orte, Figuren, Beziehungen, Jahreskalender"},
    {"datei": "fahrzeuge.json", "pflicht": False, "kapitel": "W2",
     "zweck": "Modellkatalog: 64 Modelle der acht erfundenen Marken mit typischen Maengeln"},
    {"datei": "ui_texte_beispiel.json", "pflicht": False, "kapitel": "U1",
     "zweck": "Beispielhafte Oberflaechentexte in de und en, Formate, Mehrzahlformen"},
    {"datei": "erfolge.json", "pflicht": False, "kapitel": "K3",
     "zweck": "Erfolge mit Trigger, Gruppe und Anzeigetext"},
    {"datei": "verhandlung.json", "pflicht": False, "kapitel": "K2",
     "zweck": "Verkaufsgespraech: Schritte, Einwaende, Zuege, Zusatzgeschaefte, Reklamation"},
    {"datei": "inspektion.json", "pflicht": False, "kapitel": "K9",
     "zweck": "Einkauf und Pruefung: Hinweise, Pruefschritte, Mangelarten, Betrugsmuster"},
    {"datei": "betrieb.json", "pflicht": False, "kapitel": "K10",
     "zweck": "Werkstatt und Betrieb: Reparaturarten, Aufbereitung, Mitarbeiter, Ausbau, Kosten"},
    {"datei": "quests.json", "pflicht": False, "kapitel": "K4",
     "zweck": "Hauptquest und Nebenquests mit Anlass, Schritten, Abschluss"},
    {"datei": "privatleben.json", "pflicht": False, "kapitel": "K5",
     "zweck": "Abendentscheidungen, Beziehungsstufen, Erholung, Wohnung"},
    {"datei": "kunden.json", "pflicht": False, "kapitel": "K2/K6",
     "zweck": "Kundentypen mit Budget, Wissen, Geduld, Wunschlisten"},
    {"datei": "pacing.json", "pflicht": False, "kapitel": "K6",
     "zweck": "Tagesablauf, Zielstapel, Haltekurven, Pruefliste erste Stunde"},
    {"datei": "funktionen.json", "pflicht": False, "kapitel": "K7",
     "zweck": "Liste der Spielfunktionen mit Meilenstein und Abhaengigkeiten"},
)


# ---------------------------------------------------------------- Querverweis-Felder
# Feldname -> (Kanon-Liste, streng?, zusaetzlich erlaubte feste Werte)
# Ein Verweis ist immer ein Text oder eine Liste von Texten. Objekte und Listen von Objekten
# sind Definitionen, keine Verweise – deshalb werden sie hier nie geprueft.
# Bewusst NICHT aufgenommen: "quelle" (Quellenangabe als Freitext), "art", "typ", "einheit"
# (im Kanon mehrdeutig), "name" (kein Verweis).
REFERENZ_FELDER = {
    "segment": ("segmente", True, ()),
    "segmente": ("segmente", True, ()),
    "marke": ("marken", True, ()),
    "marken": ("marken", True, ()),
    "antrieb": ("antriebe", True, ()),
    "antriebe": ("antriebe", True, ()),
    "bauteil": ("bauteile", True, ()),
    "bauteile": ("bauteile", True, ()),
    "deckt_bauteile": ("bauteile", True, ()),
    "zustandsstufe": ("zustandsstufen", True, ()),
    "pruefstufe": ("pruefstufen", True, ()),
    "pruefbar_ab_stufe": ("pruefstufen", True, ()),
    "karosserieform": ("karosserieformen", True, ()),
    "karosserieformen": ("karosserieformen", True, ()),
    "ausstattungsgruppe": ("ausstattungsgruppen", True, ()),
    "ausstattungsgruppen": ("ausstattungsgruppen", True, ()),
    "altersklasse": ("altersklassen", True, ()),
    "einkaufsquelle": ("einkaufsquellen", True, ()),
    "verkaufskanal": ("verkaufskanaele", True, ()),
    "preislabel": ("preislabels", True, ()),
    "reparatur_qualitaetsstufe": ("reparatur_qualitaetsstufen", True, ()),
    "haendlerrang": ("haendlerraenge", True, ()),
    "zertifikat": ("zertifikate", True, ()),
    "zertifikate": ("zertifikate", True, ()),
    "reputationsachse": ("reputationsachsen", True, ()),
    "erholungszustand": ("erholungszustaende", True, ()),
    "meisterschaftsbereich": ("meisterschaftsbereiche", True, ()),
    "albumachse": ("albumachsen", True, ()),
    "haertegrad": ("haertegrade", True, ()),
    "kundentyp": ("kundentypen", True, ()),
    "kundentypen": ("kundentypen", True, ()),
    "verkaeufertyp": ("verkaeufertypen", True, ()),
    "mitarbeiterrolle": ("mitarbeiterrollen", True, ()),
    "region": ("regionen", True, ()),
    "regionen": ("regionen", True, ()),
    "person": ("personen", True, ()),
    "ort": ("orte", True, ()),
    "ereignis": ("ereignisse", True, ()),
    "aus_ereignissen": ("ereignisse", True, ()),
    "historie_quelle": ("ereignisse", True, ()),
    "statistik": ("statistiken", True, ()),
    "ereignisbereich": ("ereignisbereiche", True, ()),
    "statistik_einheit": ("statistik_einheiten", True, ()),
    "statistik_art": ("statistik_arten", True, ()),
    # weich, weil "bereich" mehrere Bedeutungen hat: Ereignisbereich, Lebensbereich einer
    # Person, Meisterschaftsbereich. Ein unbekannter Wert ist verdaechtig, aber kein sicherer
    # Fehler. Die Mehrzahl "bereiche" steht bewusst nicht in der Liste: in
    # ui_texte_beispiel.json bezeichnet sie die Bereiche der Oberflaeche, nicht des Kanons.
    "bereich": ("ereignisbereiche", False, ("geschaeft", "privat", "beides")),
}

# Felder, deren Wert nie als Verweis gelesen wird, auch wenn der Name passt.
# "personen" und "orte" tragen im Kanon Definitionen; als Textliste sind sie Verweise.
NIE_VERWEIS = ("_herkunft", "_hinweis", "_basis", "_vorschlagsdateien")

# Teilbaeume, die ueberall uebersprungen werden, weil dort Feldname auf Datentyp abgebildet
# wird statt auf eine Kanon-ID: ereignis.parameter = {"bauteil": "id"} meint den Typ 'id',
# nicht das Bauteil 'id'. Die Typen prueft kanon_lib gegen die Liste 'datentypen'.
NIE_VERWEIS_UNTERBAUM = ("parameter",)

# Teilbaeume, die von der allgemeinen Verweis- und Triggersuche ausgenommen sind, weil sie
# Feldnamen oder Schemabeschreibungen enthalten statt Verweisen auf Kanon-IDs. Diese Teile
# prueft tools/kanon_lib.pruefe_kanon bereits mit eigenen, genaueren Regeln.
# Schluessel, unter denen eine Bedingung steht. Nur dort ist ein Objekt auch ohne gueltige
# 'form' als Bedingung gemeint; ein fehlendes oder falsches 'form' ist dann ein Fehler.
TRIGGER_SCHLUESSEL = ("trigger", "bedingung", "bedingungen")

AUSNAHME_PFADE = (
    "trigger_schema",             # beschreibt die Formen; die Beispiele prueft kanon_lib
    "lokalisierung.pflichtfelder",  # Werte sind Feldnamen ('name'), keine IDs
    "lokalisierung.beispiele",    # Werte sind Lokalisierungsschluessel
    "id_konventionen",            # Regeltexte
    "erweiterung",                # Regeltexte
    "quellen",                    # Quellenangaben als Freitext
)


def _ausgenommen(pfad: str, ausnahmen: tuple[str, ...]) -> bool:
    return any(pfad == a or pfad.startswith(a + ".") or pfad.startswith(a + "[") for a in ausnahmen)


def _sieht_wie_id_aus(wert: str) -> bool:
    """Ist dieser Text ueberhaupt als ID gemeint?

    IDs sind kurze Einzelwoerter ohne Leerzeichen (id_konventionen.zeichen). Freitext wie
    'Walbeker Strasse 12, Walbek' steht in denselben Feldnamen und wird nicht als Verweis
    gewertet. Ein falsch geschriebenes Einzelwort ('Kompaktklasse') wird dagegen geprueft.
    """
    if not wert or len(wert) > 48:
        return False
    return not any(z in wert for z in " \t\n,;.:/()")


class Befund:
    """Ein einzelner Pruefbefund: Stufe, Datei, Pfad in der Datei, Text."""

    __slots__ = ("stufe", "datei", "pfad", "text")

    def __init__(self, stufe: str, datei: str, text: str, pfad: str = "") -> None:
        self.stufe = stufe
        self.datei = datei
        self.text = text
        self.pfad = pfad

    def __repr__(self) -> str:  # pragma: no cover - nur fuer Fehlersuche
        return f"Befund({self.stufe!r}, {self.datei!r}, {self.text!r}, {self.pfad!r})"

    def zeile(self) -> str:
        ort = f"{self.datei}:{self.pfad}" if self.pfad else self.datei
        return f"  {self.stufe:7s} {ort}  {self.text}"


# ------------------------------------------------------------------------ Kanon-Index

def kanon_index(kanon: dict) -> dict[str, set[str]]:
    """Alle Kanon-IDs nach Art sortiert, damit Verweise nachgeschlagen werden koennen.

    'regionen' wird aus welt.regionen gebildet und um Stadt und Nachbarstadt ergaenzt,
    weil Orte und Nachfragewerte auf alle drei zeigen duerfen.
    """
    index: dict[str, set[str]] = {}
    for schluessel, wert in kanon.items():
        if not isinstance(wert, list):
            continue
        ids = {e.get("id") for e in wert if isinstance(e, dict) and isinstance(e.get("id"), str)}
        if schluessel == "schnittstellen":
            ids |= {e.get("name") for e in wert if isinstance(e, dict) and isinstance(e.get("name"), str)}
        if ids:
            index[schluessel] = ids

    welt = kanon.get("welt") if isinstance(kanon.get("welt"), dict) else {}
    regionen: set[str] = set()
    for r in welt.get("regionen") or []:
        if isinstance(r, dict) and isinstance(r.get("id"), str):
            regionen.add(r["id"])
    stadt = welt.get("stadt") if isinstance(welt.get("stadt"), dict) else {}
    if isinstance(stadt.get("id"), str):
        regionen.add(stadt["id"])
    nachbar = stadt.get("nachbarstadt") if isinstance(stadt.get("nachbarstadt"), dict) else {}
    if isinstance(nachbar.get("id"), str):
        regionen.add(nachbar["id"])
    if regionen:
        index["regionen"] = regionen
    return index


# ----------------------------------------------------------------------- Datei lesen

def lies_json_datei(pfad: str) -> tuple[object | None, list[Befund]]:
    """Eine Datei als UTF-8 lesen und als JSON auswerten.

    Rueckgabe: (Daten oder None, Befunde). Geprueft werden echtes UTF-8, BOM, Zeilenenden
    und gueltiges JSON. Bei einem Fehler ist der erste Rueckgabewert None.
    """
    name = os.path.basename(pfad)
    befunde: list[Befund] = []
    try:
        with open(pfad, "rb") as f:
            rohdaten = f.read()
    except OSError as e:
        return None, [Befund(FEHLER, name, f"nicht lesbar ({e}).")]

    if not rohdaten.strip():
        return None, [Befund(FEHLER, name, "Datei ist leer.")]

    if rohdaten.startswith(b"\xef\xbb\xbf"):
        befunde.append(Befund(WARNUNG, name, "beginnt mit einer Byte-Reihenfolge-Marke (BOM). "
                                             "Projektregel ist UTF-8 ohne BOM."))
        rohdaten = rohdaten[3:]
    if b"\r\n" in rohdaten:
        befunde.append(Befund(WARNUNG, name, "enthaelt Wagenruecklauf-Zeilenenden (CRLF). "
                                             "Projektregel ist LF."))

    try:
        text = rohdaten.decode("utf-8")
    except UnicodeDecodeError as e:
        befunde.append(Befund(FEHLER, name, f"ist kein gueltiges UTF-8 ({e})."))
        return None, befunde

    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        befunde.append(Befund(FEHLER, name, f"ist kein gueltiges JSON: {e.msg} "
                                            f"(Zeile {e.lineno}, Spalte {e.colno})."))
        return None, befunde

    if not isinstance(daten, dict):
        befunde.append(Befund(FEHLER, name, f"oberste Ebene muss ein Objekt sein, ist "
                                            f"{type(daten).__name__}."))
        return None, befunde
    return daten, befunde


# -------------------------------------------------------------------------- Bausteine

def sammle_ids(daten: object) -> set[str]:
    """Alle Werte des Feldes 'id' in einer beliebig verschachtelten Struktur einsammeln."""
    gefunden: set[str] = set()
    if isinstance(daten, dict):
        wert = daten.get("id")
        if isinstance(wert, str):
            gefunden.add(wert)
        for unterwert in daten.values():
            gefunden |= sammle_ids(unterwert)
    elif isinstance(daten, list):
        for unterwert in daten:
            gefunden |= sammle_ids(unterwert)
    return gefunden


def sammle_trigger(daten: object, pfad: str = "",
                   ausnahmen: tuple[str, ...] = AUSNAHME_PFADE,
                   erwartet: bool = False) -> list[tuple[str, dict]]:
    """Alle Trigger-Bedingungen einsammeln.

    Ein Objekt gilt als Bedingung, wenn es unter einem der TRIGGER_SCHLUESSEL steht oder
    seine 'form' eine bekannte Triggerform ist. Das Feld 'form' allein genuegt NICHT:
    in daten/preismodell.json ist saison.form = 'kosinus' eine Kurvenform ueber das Jahr
    und keine Bedingung. Wer jedes 'form' als Trigger prueft, meldet dort einen Fehler,
    der keiner ist. Formen, die hier durchfallen, sammelt sammle_fremde_formen als Hinweis,
    damit ein echter Schreibfehler in einer Bedingung nicht stillschweigend durchgeht.
    """
    gefunden: list[tuple[str, dict]] = []
    if pfad and _ausgenommen(pfad, ausnahmen):
        return gefunden
    if isinstance(daten, dict):
        if erwartet or daten.get("form") in TRIGGER_FORMEN:
            gefunden.append((pfad or "trigger", daten))
            return gefunden  # Unterbedingungen prueft kanon_lib.pruefe_trigger selbst
        for schluessel, wert in daten.items():
            unterpfad = f"{pfad}.{schluessel}" if pfad else schluessel
            gefunden.extend(sammle_trigger(wert, unterpfad, ausnahmen,
                                           schluessel in TRIGGER_SCHLUESSEL))
    elif isinstance(daten, list):
        for i, wert in enumerate(daten):
            gefunden.extend(sammle_trigger(wert, f"{pfad}[{i}]", ausnahmen, erwartet))
    return gefunden


def sammle_fremde_formen(daten: object, pfad: str = "",
                         ausnahmen: tuple[str, ...] = AUSNAHME_PFADE,
                         erwartet: bool = False) -> list[tuple[str, str]]:
    """Objekte mit 'form', die keine Bedingung sind: (Pfad, Formname).

    Erwartet wird hier das Gegenstueck zu sammle_trigger. Treffer sind in Ordnung, solange
    die Form wirklich etwas anderes beschreibt; sie werden nur als Hinweis gemeldet, damit
    ein verschriebenes 'form' in einer echten Bedingung auffaellt.
    """
    gefunden: list[tuple[str, str]] = []
    if pfad and _ausgenommen(pfad, ausnahmen):
        return gefunden
    if isinstance(daten, dict):
        if erwartet or daten.get("form") in TRIGGER_FORMEN:
            return gefunden
        if isinstance(daten.get("form"), str):
            gefunden.append((pfad or "form", daten["form"]))
        for schluessel, wert in daten.items():
            unterpfad = f"{pfad}.{schluessel}" if pfad else schluessel
            gefunden.extend(sammle_fremde_formen(wert, unterpfad, ausnahmen,
                                                 schluessel in TRIGGER_SCHLUESSEL))
    elif isinstance(daten, list):
        for i, wert in enumerate(daten):
            gefunden.extend(sammle_fremde_formen(wert, f"{pfad}[{i}]", ausnahmen, erwartet))
    return gefunden


def pruefe_doppelte_ids(daten: object, datei: str, pfad: str = "") -> list[Befund]:
    """In jeder Liste von Objekten mit 'id' pruefen, dass keine ID zweimal vorkommt."""
    befunde: list[Befund] = []
    if isinstance(daten, dict):
        for schluessel, wert in daten.items():
            befunde.extend(pruefe_doppelte_ids(wert, datei, f"{pfad}.{schluessel}" if pfad else schluessel))
    elif isinstance(daten, list):
        gesehen: dict[str, int] = {}
        for i, eintrag in enumerate(daten):
            if isinstance(eintrag, dict) and isinstance(eintrag.get("id"), str):
                eid = eintrag["id"]
                if eid in gesehen:
                    befunde.append(Befund(FEHLER, datei, f"doppelte ID '{eid}' (Positionen "
                                                         f"{gesehen[eid]} und {i}). IDs sind einmalig.",
                                          pfad or "(Wurzel)"))
                else:
                    gesehen[eid] = i
                if not ID_MUSTER.match(eid):
                    befunde.append(Befund(FEHLER, datei, f"ID '{eid}' verstoesst gegen die Konvention "
                                                         f"(nur a-z, 0-9, Unterstrich, Beginn mit "
                                                         f"Buchstabe, hoechstens 48 Zeichen).",
                                          f"{pfad}[{i}]" if pfad else f"[{i}]"))
        for i, eintrag in enumerate(daten):
            befunde.extend(pruefe_doppelte_ids(eintrag, datei, f"{pfad}[{i}]" if pfad else f"[{i}]"))
    return befunde


def _gefuellt(wert) -> bool:
    """Gefuellt ist ein nicht leerer Text, ein nicht leeres Objekt oder eine nicht leere Liste.

    Objekte sind erlaubt, weil Sprachseiten mehr als eine Zeichenkette tragen koennen
    (Mehrzahlformen, Zahlenformate): {"de": {"one": "...", "other": "..."}, "en": {...}}.
    """
    if isinstance(wert, str):
        return wert.strip() != ""
    return isinstance(wert, (dict, list)) and len(wert) > 0


def pruefe_sprachpaare(daten: object, datei: str, pfad: str = "",
                       stufe: str = FEHLER) -> list[Befund]:
    """Zu jedem Feld auf _de muss ein gefuelltes Feld auf _en gehoeren und umgekehrt.

    Objekte ganz ohne Sprachfelder werden nicht beanstandet – nicht jede Datenzeile ist Text.
    'stufe' legt fest, wie hart eine Luecke zaehlt: im Kanon und in den Vorschlagsdateien ist sie
    ein FEHLER (Kanon §13), in Inhaltsdateien waehrend M0 bis M3 eine WARNUNG, die mit --streng
    (dem Release-Tor, KONZEPT §10 "0 gemischtsprachige Texte") wieder zum Fehler wird.
    """
    befunde: list[Befund] = []
    if isinstance(daten, dict):
        paare = {s[:-3] for s in daten if isinstance(s, str) and (s.endswith("_de") or s.endswith("_en"))}
        for basisname in sorted(paare):
            # Die deutsche Seite darf '<name>_de' heissen oder, wie bei welt.regionen im Kanon,
            # schlicht '<name>'. Die englische Seite heisst immer '<name>_en'.
            deutsch = [f"{basisname}_de", basisname]
            englisch = [f"{basisname}_en"]
            for eigene, andere in ((deutsch, englisch), (englisch, deutsch)):
                hat_eigene = next((n for n in eigene if _gefuellt(daten.get(n))), None)
                if hat_eigene and not any(_gefuellt(daten.get(n)) for n in andere):
                    befunde.append(Befund(stufe, datei,
                                          f"'{hat_eigene}' ist gefuellt, "
                                          f"{' oder '.join(repr(n) for n in andere)} fehlt oder ist "
                                          f"leer. Deutsch und Englisch sind beide Pflicht.",
                                          pfad or "(Wurzel)"))
        if ("de" in daten or "en" in daten) and not (
                _gefuellt(daten.get("de")) and _gefuellt(daten.get("en"))):
            befunde.append(Befund(stufe, datei, "Sprachobjekt braucht 'de' und 'en', beide gefuellt.",
                                  pfad or "(Wurzel)"))
        for schluessel, wert in daten.items():
            befunde.extend(pruefe_sprachpaare(wert, datei, f"{pfad}.{schluessel}" if pfad else schluessel,
                                              stufe))
    elif isinstance(daten, list):
        for i, wert in enumerate(daten):
            befunde.extend(pruefe_sprachpaare(wert, datei, f"{pfad}[{i}]" if pfad else f"[{i}]", stufe))
    return befunde


def _pruefe_einen_verweis(wert: str, feld: str, datei: str, pfad: str,
                          index: dict[str, set[str]], lokale_ids: set[str]) -> list[Befund]:
    kanon_schluessel, streng, erlaubt = REFERENZ_FELDER[feld]
    bekannt = index.get(kanon_schluessel, set())
    if wert in bekannt or wert in erlaubt:
        return []
    if not bekannt:
        # Der Kanon kennt diese Liste nicht (zum Beispiel in einem Test mit Minimalkanon).
        return [Befund(HINWEIS, datei, f"'{feld}' = '{wert}': der Kanon fuehrt keine Liste "
                                       f"'{kanon_schluessel}', Verweis nicht pruefbar.", pfad)]
    if wert in lokale_ids:
        return [Befund(WARNUNG, datei, f"'{feld}' = '{wert}' steht nicht im Kanon, sondern nur in "
                                       f"dieser Datei. Entweder Tippfehler oder die ID gehoert in "
                                       f"eine Datei unter daten/kanon_vorschlaege/.", pfad)]
    stufe = FEHLER if streng else WARNUNG
    return [Befund(stufe, datei, f"'{feld}' = '{wert}' ist keine bekannte ID aus "
                                 f"'{kanon_schluessel}' im Kanon.", pfad)]


def pruefe_querverweise(daten: object, kanon_oder_index, datei: str,
                        lokale_ids: set[str] | None = None, pfad: str = "",
                        ausnahmen: tuple[str, ...] = AUSNAHME_PFADE) -> list[Befund]:
    """Alle Felder aus REFERENZ_FELDER gegen die Kanon-IDs pruefen.

    Als Verweis gilt nur ein Text oder eine Liste von Texten, der wie eine ID aussieht.
    Objekte und Listen von Objekten sind Definitionen und werden nicht als Verweis gelesen.
    """
    index = kanon_oder_index if _ist_index(kanon_oder_index) else kanon_index(kanon_oder_index)
    if lokale_ids is None:
        lokale_ids = sammle_ids(daten)

    befunde: list[Befund] = []
    if pfad and _ausgenommen(pfad, ausnahmen):
        return befunde
    if isinstance(daten, dict):
        for feld, wert in daten.items():
            unterpfad = f"{pfad}.{feld}" if pfad else feld
            if feld in NIE_VERWEIS or feld in NIE_VERWEIS_UNTERBAUM:
                continue
            if feld in REFERENZ_FELDER and not _ausgenommen(unterpfad, ausnahmen):
                if isinstance(wert, str):
                    if _sieht_wie_id_aus(wert):
                        befunde.extend(_pruefe_einen_verweis(wert, feld, datei, unterpfad,
                                                             index, lokale_ids))
                    continue
                if isinstance(wert, list) and wert and all(isinstance(x, str) for x in wert):
                    for i, x in enumerate(wert):
                        if _sieht_wie_id_aus(x):
                            befunde.extend(_pruefe_einen_verweis(x, feld, datei, f"{unterpfad}[{i}]",
                                                                 index, lokale_ids))
                    continue
            befunde.extend(pruefe_querverweise(wert, index, datei, lokale_ids, unterpfad, ausnahmen))
    elif isinstance(daten, list):
        for i, wert in enumerate(daten):
            befunde.extend(pruefe_querverweise(wert, index, datei, lokale_ids,
                                               f"{pfad}[{i}]" if pfad else f"[{i}]", ausnahmen))
    return befunde


def _ist_index(wert) -> bool:
    """Ein Index ist ein Verzeichnis von Mengen; ein Kanon ist ein Verzeichnis mit Listen."""
    return isinstance(wert, dict) and bool(wert) and all(isinstance(v, set) for v in wert.values())


def pruefe_trigger_in_datei(daten: object, kanon: dict, datei: str) -> list[Befund]:
    """Alle Trigger in einer Datei gegen das Schema und die Kanon-IDs pruefen."""
    befunde: list[Befund] = []
    for pfad, trigger in sammle_trigger(daten):
        for text in pruefe_trigger(trigger, kanon, pfad):
            befunde.append(Befund(FEHLER, datei, text))
    for pfad, form in sammle_fremde_formen(daten):
        befunde.append(Befund(HINWEIS, datei, f"{pfad}: 'form' = {form!r} ist keine Bedingung "
                                              f"und wird nicht gegen das trigger_schema "
                                              f"geprueft. Wenn hier eine Bedingung gemeint "
                                              f"ist, gehoert sie unter "
                                              f"{'/'.join(TRIGGER_SCHLUESSEL)}."))
    return befunde


def _pruefe_kopf(daten: dict, kanon: dict, datei: str) -> list[Befund]:
    """Kopffelder: jede Datendatei soll Version, Regelversion und Stand nennen."""
    befunde: list[Befund] = []
    for feld in ("version", "regelversion", "stand"):
        if feld not in daten:
            befunde.append(Befund(HINWEIS, datei, f"Kopffeld '{feld}' fehlt. Jede Datendatei sollte "
                                                  f"Version, Regelversion und Stand nennen."))
    eigene = daten.get("regelversion")
    kanon_version = kanon.get("regelversion")
    if isinstance(eigene, str) and isinstance(kanon_version, str) and eigene != kanon_version:
        befunde.append(Befund(WARNUNG, datei, f"Regelversion '{eigene}' weicht vom Kanon "
                                              f"('{kanon_version}') ab. Entweder nachziehen oder "
                                              f"in einem ADR begruenden."))
    return befunde


# ---------------------------------------------------------------------- eine Datei

def pruefe_datei(pfad: str, kanon: dict, kopf_pruefen: bool = True,
                 sprache_stufe: str = FEHLER) -> list[Befund]:
    """Eine einzelne Datendatei vollstaendig pruefen."""
    name = os.path.basename(pfad)
    daten, befunde = lies_json_datei(pfad)
    if daten is None:
        return befunde
    assert isinstance(daten, dict)
    if kopf_pruefen:
        befunde.extend(_pruefe_kopf(daten, kanon, name))
    befunde.extend(pruefe_doppelte_ids(daten, name))
    befunde.extend(pruefe_sprachpaare(daten, name, stufe=sprache_stufe))
    befunde.extend(pruefe_querverweise(daten, kanon, name))
    befunde.extend(pruefe_trigger_in_datei(daten, kanon, name))
    return befunde


# ---------------------------------------------------------------------- ganzer Ordner

def pruefe_ordner(basis: str | None = None) -> tuple[list[Befund], list[str], list[str], dict]:
    """Alle Datendateien pruefen.

    Rueckgabe: (Befunde, vorhandene Dateien, fehlende geplante Dateien, Kanon).
    Der Kanon wird mit lade_kanon geladen (samt Vorschlagsdateien) und mit pruefe_kanon geprueft.
    Faellt das Laden aus, wird mit einem leeren Kanon weitergeprueft – dann entfallen die
    Querverweise, aber UTF-8, JSON und Sprachpaare werden trotzdem geprueft.
    """
    wurzel = os.path.abspath(basis) if basis else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    ordner = os.path.join(wurzel, DATEN_ORDNER)
    befunde: list[Befund] = []
    vorhanden: list[str] = []
    fehlend: list[str] = []

    if not os.path.isdir(ordner):
        return ([Befund(FEHLER, DATEN_ORDNER, f"Ordner fehlt: {ordner}")], [], [], {})

    try:
        kanon = lade_kanon(wurzel)
    except KanonFehler as e:
        befunde.append(Befund(FEHLER, "kanon.json", f"Kanon nicht ladbar: {e}"))
        kanon = {}

    if kanon:
        for text in pruefe_kanon(kanon):
            befunde.append(Befund(FEHLER, "kanon.json", text))

    # 1. Dateien der Landkarte
    bekannt = set()
    for eintrag in LANDKARTE:
        name = eintrag["datei"]
        bekannt.add(name)
        pfad = os.path.join(ordner, name)
        if os.path.isfile(pfad):
            vorhanden.append(name)
            befunde.extend(pruefe_datei(pfad, kanon, kopf_pruefen=(name != "kanon.json")))
        else:
            fehlend.append(name)
            stufe = FEHLER if eintrag["pflicht"] else HINWEIS
            zusatz = "Pflichtdatei" if eintrag["pflicht"] else f"geplant ({eintrag['kapitel']})"
            befunde.append(Befund(stufe, name, f"fehlt – {zusatz}: {eintrag['zweck']}."))

    # 2. Weitere JSON-Dateien in daten/, die nicht in der Landkarte stehen
    for name in sorted(os.listdir(ordner)):
        pfad = os.path.join(ordner, name)
        if not os.path.isfile(pfad):
            continue
        if name in bekannt:
            continue
        if not name.endswith(".json"):
            befunde.append(Befund(HINWEIS, name, "keine .json-Datei in daten/ – nicht geprueft."))
            continue
        vorhanden.append(name)
        befunde.append(Befund(HINWEIS, name, "steht nicht in der Landkarte (LANDKARTE in "
                                             "tools/validate_daten.py und docs/kapitel/"
                                             "04a-Datenformate.md ergaenzen)."))
        befunde.extend(pruefe_datei(pfad, kanon))

    # 3. Vorschlagsdateien
    vorschlaege = os.path.join(ordner, VORSCHLAGS_UNTERORDNER)
    if os.path.isdir(vorschlaege):
        for name in sorted(os.listdir(vorschlaege)):
            if not name.endswith(".json"):
                continue
            kurz = f"{VORSCHLAGS_UNTERORDNER}/{name}"
            vorhanden.append(kurz)
            befunde.extend(_umbenennen(pruefe_datei(os.path.join(vorschlaege, name), kanon), kurz))
    else:
        befunde.append(Befund(HINWEIS, VORSCHLAGS_UNTERORDNER, "Ordner fehlt – spaetere Kapitel legen "
                                                               "ihre Ergaenzungen hier ab."))
    return befunde, vorhanden, fehlend, kanon


def _umbenennen(befunde: list[Befund], datei: str) -> list[Befund]:
    for b in befunde:
        b.datei = datei
    return befunde


# ------------------------------------------------------------------------------ CLI

def _landkarte_zeigen() -> None:
    print("Landkarte der Datendateien (daten/):")
    print("-" * 100)
    print(f"  {'Datei':26s} {'Pflicht':8s} {'Kapitel':9s} Zweck")
    for eintrag in LANDKARTE:
        print(f"  {eintrag['datei']:26s} {'ja' if eintrag['pflicht'] else 'nein':8s} "
              f"{eintrag['kapitel']:9s} {eintrag['zweck']}")
    print("-" * 100)
    print(f"  {len(REFERENZ_FELDER)} Verweisfelder werden gegen den Kanon geprueft.")


def main(argv=None) -> int:
    p = argparse.ArgumentParser(description="Alle Datendateien des Autohaus-Projekts pruefen")
    p.add_argument("--basis", default=None, help="Projektordner Autohaus/ (Standard: Ordner ueber tools/)")
    p.add_argument("--kurz", action="store_true", help="nur die Ergebniszeilen ausgeben")
    p.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    p.add_argument("--landkarte", action="store_true", help="nur die Landkarte der Dateien zeigen")
    args = p.parse_args(argv)

    if args.landkarte:
        _landkarte_zeigen()
        return 0

    befunde, vorhanden, fehlend, kanon = pruefe_ordner(args.basis)

    fehler = [b for b in befunde if b.stufe == FEHLER]
    warnungen = [b for b in befunde if b.stufe == WARNUNG]
    hinweise = [b for b in befunde if b.stufe == HINWEIS]

    if not args.kurz:
        print("Pruefung der Datendateien –", "Kanon:", kanon.get("regelversion", "nicht geladen"),
              "| Stand:", kanon.get("stand", "?"))
        print("-" * 100)
        print(f"Vorhanden ({len(vorhanden)}):", ", ".join(vorhanden) if vorhanden else "keine")
        print(f"Fehlend   ({len(fehlend)}):", ", ".join(fehlend) if fehlend else "keine")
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
    print(f"IN ORDNUNG: 0 Fehler, {len(warnungen)} Warnungen, {len(hinweise)} Hinweise "
          f"({len(vorhanden)} Dateien geprueft, {len(fehlend)} geplante Dateien fehlen noch).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
