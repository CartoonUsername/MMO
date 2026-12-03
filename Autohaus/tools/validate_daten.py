#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Gemeinsamer Pruefer fuer alle Datendateien des Spiels "Autohaus" (Arbeitstitel).

Was dieses Skript tut:
  1. Es sucht alle Dateien in daten/, daten/kanon_vorschlaege/ und godot/daten/
     (Landkarte siehe LANDKARTE und GODOT_LANDKARTE, Beschreibung in docs/kapitel/04a-Datenformate.md).
  2. Jede vorhandene Datei wird geprueft: echtes UTF-8, gueltiges JSON, oberste Ebene ein Objekt,
     keine doppelten IDs in derselben Liste, vollstaendige Sprachpaare (_de und _en),
     Trigger nach dem Schema aus dem Kanon, Querverweise auf Kanon-IDs.
  3. Fehlende Dateien sind KEIN Fehler. Sie werden gemeldet, weil sie noch geschrieben werden.
  4. Der Kanon selbst wird zusaetzlich mit tools/kanon_lib.pruefe_kanon geprueft.
  5. Vorschlagsdateien: oberste Schluessel nur aus kanon_lib.ZUSAMMENFUEHRBARE_SCHLUESSEL.
  6. godot/daten: Spiegel der Pruefung aus godot/skripte/daten.gd plus Abgleich mit dem Kanon.
  7. Sprachluecken (_de ohne _en): im Kanon und in Vorschlagsdateien FEHLER, in Inhaltsdateien
     WARNUNG. --streng ist das Release-Tor und macht sie wieder zu Fehlern.
  8. Gleichartige Befunde an vielen Listenpositionen werden zu einer Zeile verdichtet (--alle
     schaltet das ab); die Zaehlung bleibt vollstaendig.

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
    python3 tools/validate_daten.py --alle          # jede Fundstelle einzeln zeigen
    python3 tools/validate_daten.py --basis /pfad   # anderer Projektordner

Exit-Code: 0 = in Ordnung, 1 = Fehler gefunden.
Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import (  # noqa: E402
    ID_MUSTER, TRIGGER_FORMEN, ZUSAMMENFUEHRBARE_SCHLUESSEL, KanonFehler, lade_kanon,
    pruefe_kanon, pruefe_trigger,
)

__all__ = [
    "Befund", "FEHLER", "WARNUNG", "HINWEIS", "LANDKARTE", "REFERENZ_FELDER",
    "kanon_index", "lies_json_datei", "sammle_ids", "sammle_trigger", "sammle_fremde_formen",
    "TRIGGER_SCHLUESSEL",
    "pruefe_doppelte_ids", "pruefe_sprachpaare", "pruefe_querverweise", "pruefe_trigger_in_datei",
    "pruefe_datei", "pruefe_ordner", "main",
    "pruefe_vorschlag_schluessel", "verdichte", "zaehle",
    "GODOT_LANDKARTE", "pruefe_graubox", "pruefe_godot_daten",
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
    {"datei": "ui_texte.json", "pflicht": False, "kapitel": "U1/03",
     "zweck": "Sprachdatei der Oberflaeche: Schluessel <bereich>.<id>.<feld> in de und en, Formate"},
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
    {"datei": "drehbuch.json", "pflicht": False, "kapitel": "K4a/K4b",
     "zweck": "Szenentexte Deutsch und Englisch, ERZEUGT von tools/baue_drehbuch.py"},
    {"datei": "privatleben.json", "pflicht": False, "kapitel": "K5",
     "zweck": "Abendentscheidungen, Beziehungsstufen, Erholung, Wohnung"},
    {"datei": "kunden.json", "pflicht": False, "kapitel": "K2/K6",
     "zweck": "Kundentypen mit Budget, Wissen, Geduld, Wunschlisten"},
    {"datei": "pacing.json", "pflicht": False, "kapitel": "K6",
     "zweck": "Tagesablauf, Zielstapel, Haltekurven, Pruefliste erste Stunde"},
    {"datei": "funktionen.json", "pflicht": False, "kapitel": "K7",
     "zweck": "Liste der Spielfunktionen mit Meilenstein und Abhaengigkeiten"},
    {"datei": "sog.json", "pflicht": False, "kapitel": "K8",
     "zweck": "Sog und Meisterschaft: Antriebe, Mechanismen mit Ethik, Chronik, Herausforderungen, Szenarien"},
    {"datei": "fortschritt.json", "pflicht": False, "kapitel": "06",
     "zweck": "Haendlerrang als Fortschritt: Nachweise fuer den Aufstieg und Freischaltungen (AP35)"},
    {"datei": "rivalen.json", "pflicht": False, "kapitel": "06",
     "zweck": "Rivalen-Autohaeuser: Einkauf, Preisaktion, Ankaufangebote (AP38)"},
    {"datei": "betriebsfuehrung.json", "pflicht": False, "kapitel": "06",
     "zweck": "Zweigbetrieb, Personal, Verkaufsprodukte, Inserate, Einkauf, Kundenwerkstatt (AP29 bis AP34)"},
    {"datei": "standortbau.json", "pflicht": False, "kapitel": "06",
     "zweck": "Eigene Autohaeuser auf eigenem Grund, Ausbaustufen aller Standorte (AP48)"},
    {"datei": "assets.json", "pflicht": False, "kapitel": "05",
     "zweck": "Asset-Liste mit Meilenstein, Herkunft, Lizenz, Aufwand und Kosten"},
    {"datei": "meilensteine.json", "pflicht": False, "kapitel": "06",
     "zweck": "Meilensteine M0 bis M6 mit Abnahmekriterien, Kosten, Einnahmeszenarien, Risiken"},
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

    __slots__ = ("stufe", "datei", "pfad", "text", "anzahl")

    def __init__(self, stufe: str, datei: str, text: str, pfad: str = "") -> None:
        self.anzahl = 1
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


# ------------------------------------------------------------- Vorschlagsdateien

# Kopf- und Kommentarschluessel, die lade_kanon ueberspringt. Alles mit "_" am Anfang zaehlt
# ebenfalls als Kommentar (zum Beispiel "_kennung", "_hinweis").
VORSCHLAG_KOPF = ("version", "regelversion", "stand", "kapitel")


def pruefe_vorschlag_schluessel(daten: dict, datei: str) -> list[Befund]:
    """Oberste Schluessel einer Vorschlagsdatei gegen kanon_lib.ZUSAMMENFUEHRBARE_SCHLUESSEL.

    lade_kanon bricht beim ersten fremden Schluessel fuer ALLE Dateien ab; dann fehlen jeder
    Pruefung die Kanon-IDs. Diese Vorpruefung nennt deshalb Datei und Schluessel genau, damit
    der Verursacher sofort zu finden ist (Beispiel 2026-11-27: "kennung" in u1_bedienkonzept).
    """
    befunde: list[Befund] = []
    for schluessel, wert in daten.items():
        if schluessel.startswith("_") or schluessel in VORSCHLAG_KOPF:
            continue
        if schluessel not in ZUSAMMENFUEHRBARE_SCHLUESSEL:
            befunde.append(Befund(FEHLER, datei, f"oberster Schluessel '{schluessel}' ist in einer "
                                                 f"Vorschlagsdatei nicht erlaubt und bricht "
                                                 f"kanon_lib.lade_kanon. Kommentare mit '_' "
                                                 f"beginnen lassen (zum Beispiel '_{schluessel}')."))
        elif not isinstance(wert, list):
            befunde.append(Befund(FEHLER, datei, f"'{schluessel}' muss eine Liste sein, ist "
                                                 f"{type(wert).__name__}."))
    return befunde


# ------------------------------------------------------------------ Verdichtung

_INDEX = re.compile(r"\[\d+\]")


def verdichte(befunde: list[Befund], ab: int = 4) -> list[Befund]:
    """Gleiche Befunde an vielen Listenpositionen zu einer Zeile zusammenfassen.

    41 Zeilen "name_en fehlt" in reparaturarten[0] bis [40] verstecken jeden anderen Befund.
    Gleich ist ein Befund, wenn Stufe, Datei, Text und der Pfad ohne Listenindex uebereinstimmen.
    Ab 'ab' Treffern entsteht eine Zeile mit Anzahl und erstem Beispielpfad. Die Zaehlung im
    Ergebnis (Fehler, Warnungen) bleibt dabei ehrlich: die Sammelzeile traegt die Anzahl im Text,
    und zaehle() rechnet sie wieder auf.
    """
    gruppen: dict[tuple, list[Befund]] = {}
    reihenfolge: list[tuple] = []
    for b in befunde:
        schluessel = (b.stufe, b.datei, b.text, _INDEX.sub("[*]", b.pfad))
        if schluessel not in gruppen:
            gruppen[schluessel] = []
            reihenfolge.append(schluessel)
        gruppen[schluessel].append(b)
    ergebnis: list[Befund] = []
    for schluessel in reihenfolge:
        liste = gruppen[schluessel]
        if len(liste) < ab:
            ergebnis.extend(liste)
            continue
        stufe, datei, text, muster = schluessel
        sammel = Befund(stufe, datei, f"{text} [{len(liste)} Stellen, erste: {liste[0].pfad}]", muster)
        sammel.anzahl = len(liste)
        ergebnis.append(sammel)
    return ergebnis


def zaehle(befunde: list[Befund], stufe: str) -> int:
    """Anzahl der Befunde einer Stufe, Sammelzeilen mit ihrer vollen Anzahl."""
    return sum(getattr(b, "anzahl", 1) for b in befunde if b.stufe == stufe)


# ------------------------------------------------------------- Godot-Daten (Graubox)

GODOT_DATEN_ORDNER = os.path.join("godot", "daten")

GODOT_LANDKARTE = (
    {"datei": "hof.json", "kapitel": "Graubox",
     "zweck": "Hof mit echten Massen: Grundstueck, Stellplatztypen, Reihen, Gebaeude, Kamera"},
    {"datei": "fahrzeuge_graubox.json", "kapitel": "Graubox",
     "zweck": "Fahrzeugtypen mit Massen, Lackfarben, Zustandsoptik, Beispielbestand, Rechenmodell"},
)

# Pflichtfelder, ohne die skripte/karosserie.gd und fahrzeug_bauer.gd mit einem Laufzeitfehler
# abbrechen (sie lesen typ["..."] ohne Ersatzwert).
GRAUBOX_TYP_PFLICHT = ("laenge", "breite", "hoehe", "radstand", "spurweite", "raddurchmesser",
                       "radbreite", "hoehe_unterbau")
# Rechenwerte, die skripte/kalkulation.gd liest. Fehlen sie, rechnet das Skript still mit einem
# eingebauten Ersatzwert weiter - das ist genau die stille Annahme, die daten.gd verbieten will.
GRAUBOX_KAUFMAENNISCH = ("differenzbesteuerung_anteil", "gewaehrleistungsruecklage_prozent_vk",
                         "standzeit_warnung_tage", "standzeit_risiko_tage",
                         "standkosten_fix_eur_pro_tag", "standkosten_anteil_prozent_pro_tag",
                         "fixkosten_eur_pro_monat")
# Graubox-Typ -> Kanon-Segment, wo die Namen (noch) abweichen. Gegen Kanon abzugleichen.
GRAUBOX_SEGMENT_ABGLEICH = {"suv": "suv_gelaendewagen", "sportwagen": "sportwagen_coupe",
                            "cabrio": "cabrio_roadster"}
# Graubox-Bauform -> Kanon-Karosserieform, wo die Namen abweichen.
GRAUBOX_BAUFORM_ABGLEICH = {"fliessheck": "schraegheck", "kasten": "kastenwagen"}


def pruefe_graubox(hof: dict, fahrzeuge: dict, kanon: dict) -> list[Befund]:
    """Spiegel von godot/skripte/daten.gd::_pruefe plus Abgleich mit dem Kanon.

    Die ersten Regeln (Typ, Farbe, Platzform, doppelte Belegung, Laenge, Tuerbreite) sind
    bewusst Zeile fuer Zeile dieselben wie im GDScript - samt Toleranzen 0,6 m und 0,10 m.
    Das ist ein Spiegeltest: meldet Python etwas, das Godot nicht meldet (oder umgekehrt),
    ist eine der beiden Seiten falsch. Danach folgen Pruefungen, die daten.gd nicht kennt.
    """
    befunde: list[Befund] = []
    hd, fd = "godot/hof.json", "godot/fahrzeuge_graubox.json"
    typen = fahrzeuge.get("typen") if isinstance(fahrzeuge.get("typen"), dict) else {}
    farben = fahrzeuge.get("lackfarben") if isinstance(fahrzeuge.get("lackfarben"), dict) else {}
    reihen = {r.get("id"): int(r.get("anzahl", 0)) for r in hof.get("reihen", []) if isinstance(r, dict)}
    werkstatt = {w.get("id") for w in hof.get("werkstattplaetze", []) if isinstance(w, dict)}
    platz_typen = hof.get("stellplatz_typen") if isinstance(hof.get("stellplatz_typen"), dict) else {}

    # --- Spiegel daten.gd
    belegt: dict[str, str] = {}
    bestand = [f for f in fahrzeuge.get("bestand", []) if isinstance(f, dict)]
    for f in bestand:
        fid = f.get("id", "?")
        pfad = f"bestand[{fid}]"
        if f.get("typ", "") not in typen:
            befunde.append(Befund(FEHLER, fd, f"unbekannter Typ '{f.get('typ', '')}'.", pfad))
        if f.get("farbe", "") not in farben:
            befunde.append(Befund(FEHLER, fd, f"unbekannte Farbe '{f.get('farbe', '')}'.", pfad))
        platz = str(f.get("platz", ""))
        if platz in belegt:
            befunde.append(Befund(FEHLER, fd, f"Platz doppelt belegt: {platz} ({belegt[platz]} und {fid}).", pfad))
        belegt[platz] = fid
        teile = platz.split(":")
        if len(teile) != 2:
            befunde.append(Befund(FEHLER, fd, f"Platz '{platz}' hat nicht die Form reihe:nummer.", pfad))
            continue
        if teile[0] == "werkstatt":
            if teile[1] not in werkstatt:
                befunde.append(Befund(FEHLER, fd, f"unbekannter Werkstattplatz '{teile[1]}'.", pfad))
        elif teile[0] in reihen:
            try:
                nr = int(teile[1])
            except ValueError:
                nr = -1
            if nr < 0 or nr >= reihen[teile[0]]:
                befunde.append(Befund(FEHLER, fd, f"Platz {teile[1]} gibt es in Reihe '{teile[0]}' "
                                                  f"nicht (0 bis {reihen[teile[0]] - 1}).", pfad))
        else:
            befunde.append(Befund(FEHLER, fd, f"unbekannte Reihe '{teile[0]}'.", pfad))
    for r in hof.get("reihen", []):
        if not isinstance(r, dict):
            continue
        pt = platz_typen.get(r.get("typ", ""), {})
        if not pt:
            befunde.append(Befund(FEHLER, hd, f"Reihe {r.get('id', '?')}: unbekannter Stellplatztyp "
                                              f"'{r.get('typ', '')}'.", "reihen"))
            continue
        for f in bestand:
            if not str(f.get("platz", "")).startswith(str(r.get("id")) + ":"):
                continue
            t = typen.get(f.get("typ", ""), {})
            if not t:
                continue
            if float(t.get("laenge", 0)) > float(pt.get("laenge", 0)) + 0.6:
                befunde.append(Befund(FEHLER, fd, f"Fahrzeug {f.get('id')} ({t['laenge']:.2f} m) ist zu "
                                                  f"lang fuer Platztyp '{r['typ']}' ({pt['laenge']:.2f} m)."))
            if float(t.get("breite", 0)) > float(pt.get("breite", 0)) - 0.10:
                befunde.append(Befund(FEHLER, fd, f"Fahrzeug {f.get('id')} ({t['breite']:.2f} m breit) passt "
                                                  f"nicht auf Platztyp '{r['typ']}' ({pt['breite']:.2f} m)."))

    # --- ueber daten.gd hinaus
    for tid, t in typen.items():
        if not isinstance(t, dict):
            continue
        for feld in GRAUBOX_TYP_PFLICHT:
            if not isinstance(t.get(feld), (int, float)) or t.get(feld) <= 0:
                befunde.append(Befund(FEHLER, fd, f"Pflichtmass '{feld}' fehlt oder ist nicht positiv "
                                                  f"(karosserie.gd bricht sonst ab).", f"typen.{tid}"))
        if isinstance(t.get("radstand"), (int, float)) and isinstance(t.get("laenge"), (int, float)) \
                and t["radstand"] >= t["laenge"]:
            befunde.append(Befund(FEHLER, fd, "Radstand ist nicht kleiner als die Laenge.", f"typen.{tid}"))
    k = fahrzeuge.get("kaufmaennisch") if isinstance(fahrzeuge.get("kaufmaennisch"), dict) else {}
    for feld in GRAUBOX_KAUFMAENNISCH:
        if feld not in k:
            befunde.append(Befund(WARNUNG, fd, f"Rechenwert '{feld}' fehlt; kalkulation.gd rechnet dann "
                                               f"still mit einem eingebauten Ersatzwert.", "kaufmaennisch"))

    # --- Abgleich mit dem Kanon (der Kanon ist die Wahrheit, die Graubox folgt ihm)
    index = kanon_index(kanon) if kanon else {}
    segmente = index.get("segmente", set())
    if segmente:
        for tid in typen:
            if tid not in segmente:
                ziel = GRAUBOX_SEGMENT_ABGLEICH.get(tid)
                zusatz = f" Vorschlag: '{ziel}'." if ziel else ""
                befunde.append(Befund(WARNUNG, fd, f"Typ '{tid}' ist kein Kanon-Segment, obwohl die "
                                                   f"Datei das behauptet.{zusatz} Gegen Kanon abzugleichen.",
                                      f"typen.{tid}"))
    formen = index.get("karosserieformen", set())
    if formen:
        for tid, t in typen.items():
            # AP115: 'karosserie' nennt die Kanon-ID, wenn die Darstellung ('bauform') abweicht (Pick-up, Hochdach)
            bauform = t.get("karosserie", t.get("bauform")) if isinstance(t, dict) else None
            if isinstance(bauform, str) and bauform not in formen:
                ziel = GRAUBOX_BAUFORM_ABGLEICH.get(bauform)
                zusatz = f" Vorschlag: '{ziel}'." if ziel else ""
                befunde.append(Befund(WARNUNG, fd, f"Bauform '{bauform}' ist keine Kanon-Karosserieform."
                                                   f"{zusatz} Gegen Kanon abzugleichen.", f"typen.{tid}"))
    stufen_kanon = {e.get("stufe"): e.get("id") for e in kanon.get("zustandsstufen", [])
                    if isinstance(e, dict)} if kanon else {}
    optik = fahrzeuge.get("zustand_optik") if isinstance(fahrzeuge.get("zustand_optik"), dict) else {}
    if stufen_kanon.get(1) == "neuwertig" and isinstance(optik.get("1"), dict) \
            and isinstance(optik.get("5"), dict) \
            and float(optik["1"].get("schmutz", 0)) > float(optik["5"].get("schmutz", 0)):
        befunde.append(Befund(WARNUNG, fd, "Zustandsskala ist gegenueber dem Kanon umgekehrt: im Kanon ist "
                                           "Stufe 1 'neuwertig', hier ist Stufe 1 die schmutzigste. "
                                           "Gegen Kanon abzugleichen (Kapitel 04 Abschnitt 2.3).",
                              "zustand_optik"))
    # G7: Standzeit nur in Markttagen und unter eindeutigem Namen (Kapitel 04 Abschnitt 2.3).
    for f in bestand:
        if "standtage" in f:
            befunde.append(Befund(FEHLER, fd, "Feld 'standtage' ist mehrdeutig (Spiel- oder Markttage?). "
                                              "Richtig: 'standzeit_markttage'.", f"bestand[{f.get('id', '?')}]"))
        z = f.get("zustand")
        if z is not None and (not isinstance(z, int) or not 1 <= z <= 5):
            befunde.append(Befund(FEHLER, fd, f"Zustand {z!r} liegt nicht auf der Kanon-Skala 1 bis 5.",
                                  f"bestand[{f.get('id', '?')}]"))
    return befunde


def pruefe_godot_daten(wurzel: str, kanon: dict) -> tuple[list[Befund], list[str]]:
    """Die Datendateien des Godot-Grundgeruests pruefen (UTF-8, JSON, Spiegel von daten.gd)."""
    ordner = os.path.join(wurzel, GODOT_DATEN_ORDNER)
    befunde: list[Befund] = []
    vorhanden: list[str] = []
    if not os.path.isdir(ordner):
        return [Befund(HINWEIS, "godot/daten", "Ordner fehlt – Graubox-Pruefung entfaellt.")], vorhanden
    geladen: dict[str, dict] = {}
    for eintrag in GODOT_LANDKARTE:
        name = eintrag["datei"]
        pfad = os.path.join(ordner, name)
        kurz = f"godot/{name}"
        if not os.path.isfile(pfad):
            befunde.append(Befund(HINWEIS, kurz, f"fehlt: {eintrag['zweck']}."))
            continue
        vorhanden.append(kurz)
        daten, eigene = lies_json_datei(pfad)
        befunde.extend(_umbenennen(eigene, kurz))
        if daten is None:
            continue
        geladen[name] = daten
        befunde.extend(_umbenennen(pruefe_sprachpaare(daten, kurz, stufe=WARNUNG), kurz))
    if "hof.json" in geladen and "fahrzeuge_graubox.json" in geladen:
        befunde.extend(pruefe_graubox(geladen["hof.json"], geladen["fahrzeuge_graubox.json"], kanon))
    return befunde, vorhanden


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
            ist_kanon = name == "kanon.json"
            befunde.extend(pruefe_datei(pfad, kanon, kopf_pruefen=not ist_kanon,
                                        sprache_stufe=FEHLER if ist_kanon else WARNUNG))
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
        befunde.extend(pruefe_datei(pfad, kanon, sprache_stufe=WARNUNG))

    # 3. Vorschlagsdateien
    vorschlaege = os.path.join(ordner, VORSCHLAGS_UNTERORDNER)
    if os.path.isdir(vorschlaege):
        for name in sorted(os.listdir(vorschlaege)):
            if not name.endswith(".json"):
                continue
            kurz = f"{VORSCHLAGS_UNTERORDNER}/{name}"
            vorhanden.append(kurz)
            pfad = os.path.join(vorschlaege, name)
            befunde.extend(_umbenennen(pruefe_datei(pfad, kanon), kurz))
            daten, _ = lies_json_datei(pfad)
            if isinstance(daten, dict):
                befunde.extend(pruefe_vorschlag_schluessel(daten, kurz))
    else:
        befunde.append(Befund(HINWEIS, VORSCHLAGS_UNTERORDNER, "Ordner fehlt – spaetere Kapitel legen "
                                                               "ihre Ergaenzungen hier ab."))

    # 4. Daten des Godot-Grundgeruests (nur wenn der Ordner godot/ ueberhaupt existiert)
    if os.path.isdir(os.path.join(wurzel, "godot")):
        godot_befunde, godot_vorhanden = pruefe_godot_daten(wurzel, kanon)
        befunde.extend(godot_befunde)
        vorhanden.extend(godot_vorhanden)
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
    print("Godot-Grundgeruest (godot/daten/):")
    for eintrag in GODOT_LANDKARTE:
        print(f"  {eintrag['datei']:26s} {'nein':8s} {eintrag['kapitel']:9s} {eintrag['zweck']}")
    print("-" * 100)
    print(f"  {len(REFERENZ_FELDER)} Verweisfelder werden gegen den Kanon geprueft.")


def main(argv=None) -> int:
    p = argparse.ArgumentParser(description="Alle Datendateien des Autohaus-Projekts pruefen")
    p.add_argument("--basis", default=None, help="Projektordner Autohaus/ (Standard: Ordner ueber tools/)")
    p.add_argument("--kurz", action="store_true", help="nur die Ergebniszeilen ausgeben")
    p.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    p.add_argument("--landkarte", action="store_true", help="nur die Landkarte der Dateien zeigen")
    p.add_argument("--alle", action="store_true", help="gleichartige Befunde nicht zusammenfassen")
    args = p.parse_args(argv)

    if args.landkarte:
        _landkarte_zeigen()
        return 0

    befunde, vorhanden, fehlend, kanon = pruefe_ordner(args.basis)
    if not args.alle:
        befunde = verdichte(befunde)

    fehler = [b for b in befunde if b.stufe == FEHLER]
    warnungen = [b for b in befunde if b.stufe == WARNUNG]
    hinweise = [b for b in befunde if b.stufe == HINWEIS]
    n_fehler, n_warn, n_hinw = zaehle(befunde, FEHLER), zaehle(befunde, WARNUNG), zaehle(befunde, HINWEIS)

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
        print(f"{titel} ({zaehle(liste, titel)}):")
        for b in liste:
            print(b.zeile())

    print("-" * 100)
    schlecht = n_fehler + (n_warn if args.streng else 0)
    if schlecht:
        print(f"NICHT IN ORDNUNG: {n_fehler} Fehler, {n_warn} Warnungen, {n_hinw} Hinweise.")
        return 1
    print(f"IN ORDNUNG: 0 Fehler, {n_warn} Warnungen, {n_hinw} Hinweise "
          f"({len(vorhanden)} Dateien geprueft, {len(fehlend)} geplante Dateien fehlen noch).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
