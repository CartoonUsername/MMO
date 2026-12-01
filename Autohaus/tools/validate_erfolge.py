#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer die Erfolgs-, Sammlungs- und Meisterschaftsdaten des Spiels "Autohaus" (Arbeitstitel).

Geprueft wird daten/erfolge.json gegen daten/kanon.json und die Ergaenzungen in
daten/kanon_vorschlaege/ (insbesondere k3_erfolge.json). Das Kapitel dazu ist
docs/kapitel/K3-Erfolge-und-Sammlungen.md.

Was dieses Skript prueft:
  1. Echtes UTF-8, gueltiges JSON, oberste Ebene ein Objekt, Kopf vollstaendig, Zeilenenden LF.
  2. Jeder Erfolg hat eine syntaktisch gueltige Bedingung (kanon_lib.pruefe_trigger) und jedes
     benutzte Ereignis und jede benutzte Statistik steht im Kanon.
  3. Keine doppelten IDs; Deutsch und Englisch sind ueberall vollstaendig.
  4. Quotenverteilung plausibel: mindestens ein Erfolg ueber 80 Prozent, Median zwischen 20 und
     45 Prozent, kein Erfolg unter 1 Prozent ausser in der Gruppe Kuriositaeten.
  5. **Die wichtigste Pruefung:** kein Grauzonen-Erfolg hat eine hoehere erwartete Quote als sein
     ehrlicher Gegenpart - und keiner liegt zeitlich vor ihm.
  6. Jede Zaehlleiter betrifft eine Kerntaetigkeit (Einkauf, Verkauf, Verhandlung, Pruefung),
     hat hoechstens drei Stufen, hoechstens 25 Wiederholungen und faellt je Stufe flach.
  7. Sammlungen: neun Achsen des Kanons, Einlagestellen mit gueltiger Bedingung, vier
     Zustandsstufen, Vollstaendigkeitsbelohnung ohne Spielstaerke.
  8. Meisterschaft: alle sieben Kanon-Bereiche, je vier Stufen mit vorhandener Statistik und einer
     Wirkung, die weder Geld noch Preise noch Kundenverhalten aendert.
  9. Bestleistungen und Serien deckungsgleich mit den Kanon-Statistiken der Art maximum und serie.
 10. Tages- und Wochenziele: Spieltage statt Echtzeit, abwaehlbar, ohne Strafe.
 11. Jede Ergaenzung aus kanon_vorschlaege/k3_erfolge.json wird wirklich benutzt.

Drei Stufen von Befunden:
  FEHLER   - die Datei ist unbrauchbar, zeigt ins Leere oder verletzt eine Leitplanke. Exit-Code 1.
  WARNUNG  - verdaechtig, aber nicht sicher falsch. Exit-Code 0, mit --streng 1.
  HINWEIS  - Buchhaltung: Mengen, Kennzahlen, uebersprungene Dateien.

Aufruf:
    python3 tools/validate_erfolge.py                 # alles pruefen
    python3 tools/validate_erfolge.py --kurz          # nur die Ergebniszeilen
    python3 tools/validate_erfolge.py --streng        # Warnungen zaehlen wie Fehler
    python3 tools/validate_erfolge.py --basis /pfad   # anderer Projektordner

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
    "Befund", "FEHLER", "WARNUNG", "HINWEIS",
    "ERFOLGE_DATEI", "VORSCHLAGSDATEI", "GRUPPEN_PFLICHT", "KERNTAETIGKEITEN",
    "WIRKUNG_ARTEN", "BELOHNUNGSARTEN", "VERBORGEN_ERLAUBT",
    "LEITER_MAX_STUFEN", "LEITER_MAX_SCHWELLE", "LEITER_MAX_SCHWELLENFAKTOR",
    "LEITER_MAX_QUOTENFAKTOR", "LEITER_MAX_ANTEIL_PROZENT",
    "MIN_ERFOLGE", "MAX_ERFOLGE", "MEDIAN_UNTEN", "MEDIAN_OBEN",
    "lies_json", "lade_kanon_tolerant", "kanon_ids", "sammle_sprachpaare", "median",
    "pruefe_kopf", "pruefe_sprachen", "pruefe_erfolge", "pruefe_bedingungen",
    "pruefe_verteilung", "pruefe_grauzone", "pruefe_zaehlleitern", "pruefe_gruppen",
    "pruefe_sammlungen", "pruefe_meisterschaft", "pruefe_bestleistungen", "pruefe_serien",
    "pruefe_ziele", "pruefe_ergaenzungen_benutzt", "pruefe_erfolge_datei", "kennzahlen", "main",
]

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

ERFOLGE_DATEI = os.path.join("daten", "erfolge.json")
VORSCHLAGS_ORDNER = os.path.join("daten", "kanon_vorschlaege")
VORSCHLAGSDATEI = "k3_erfolge.json"

# Die zwoelf Gruppen aus der Kapitelaufgabe. Reihenfolge ist auch die Reihenfolge im Erfolgsbuch.
GRUPPEN_PFLICHT = ("einstieg", "handel", "verhandlung", "diagnose", "werkstatt", "betrieb_ausbau",
                   "sammlung", "meisterschaft", "privatleben", "geschichte", "kuriositaeten",
                   "spaetspiel")

# Nur diese Taetigkeiten liegen im Kern der Schleife und duerfen eine Zaehlleiter tragen.
# Belegt: im Hauptvorbild haelt die Verhandlungsleiter 94 Prozent von Stufe 1 auf Stufe 2,
# die Waschleiter 26 Prozent und die Tankleiter 21 Prozent (R10 Abschnitt D).
KERNTAETIGKEITEN = ("einkauf", "verkauf", "verhandlung", "pruefung")

# Was eine Meisterschaftsstufe bewirken darf. Geld, Preise, Marktwerte, Kundenverhalten und
# Fertigkeiten stehen ausdruecklich NICHT dabei (Kanon-Leitplanke).
WIRKUNG_ARTEN = ("anzeige", "zugang", "abkuerzung", "wortwahl")
# Wendungen, die auf Spielstaerke hindeuten. Einzelne Woerter wie "Marktwert" genuegen nicht:
# eine Stufe darf den Marktwert ANZEIGEN, sie darf ihn nur nicht VERAENDERN.
WIRKUNG_VERBOTEN = ("mehr geld", "mehr gewinn", "mehr marge", "hoehere preise", "besseren preis",
                    "besserer preis", "guenstiger", "billiger", "rabatt", "nachlass",
                    "erhoeht den preis", "senkt den preis", "hoeherer marktwert",
                    "mehr kunden", "schneller verkauft")
ABLESBAR_ARTEN = ("kurve", "stufenname", "nein")
BELOHNUNGSARTEN = ("dekoration", "schauraumplatz", "chronikeintrag", "titel")

# Verstecken ist nur fuer Geschichte und Scherz erlaubt, nie fuer Meisterschaft oder Sammlung.
VERBORGEN_ERLAUBT = ("geschichte", "kuriositaeten")

LEITER_MAX_STUFEN = 3
LEITER_MAX_SCHWELLE = 25
LEITER_MAX_SCHWELLENFAKTOR = 2.0
LEITER_MAX_QUOTENFAKTOR = 2.5
LEITER_MAX_ANTEIL_PROZENT = 25.0

MIN_ERFOLGE = 80
MAX_ERFOLGE = 120
STEAM_GRENZE_VOR_PRUEFUNG = 100
MEDIAN_UNTEN = 20.0
MEDIAN_OBEN = 45.0
MIN_QUOTE_OHNE_KENNZEICHNUNG = 1.0
MIN_QUOTE_EMPFOHLEN = 2.0
HOECHSTE_QUOTE_MINDESTENS = 80.0

PFLICHTFELDER_ERFOLG = ("id", "name_de", "name_en", "beschreibung_de", "beschreibung_en", "gruppe",
                        "bedingung", "erwartete_quote_prozent", "verborgen", "zeitpunkt",
                        "steam_icon_hinweis", "begruendung")

# Filterwerte, die gegen eine Kanon-Liste geprueft werden koennen: (Ereignis, Filterschluessel) -> Liste.
PRUEFBARE_FILTER = {
    ("albumfeld_gefuellt", "achse"): "albumachsen",
    ("albumfeld_aufgewertet", "achse"): "albumachsen",
    ("albumset_abgeschlossen", "achse"): "albumachsen",
    ("haendlerrang_erreicht", "rang"): "haendlerraenge",
    ("zertifikat_erworben", "zertifikat"): "zertifikate",
    ("person_getroffen", "person"): "personen",
    ("probefahrt_durchgefuehrt", "mit"): "personen",
    ("fahrzeug_gekauft", "quelle"): "einkaufsquellen",
    ("fahrzeug_verkauft", "kanal"): "verkaufskanaele",
    ("fahrzeug_inseriert", "kanal"): "verkaufskanaele",
}

# Aufzaehlungswerte, die im Kanon nur in der Beschreibung stehen und hier festgehalten werden.
PRUEFBARE_AUFZAEHLUNG = {
    ("abend_entschieden", "wahl"): ("arbeiten", "ausruhen", "treffen"),
    ("wegwahl_getroffen", "weg"): ("franchise", "unabhaengig"),
    ("argument_vorgebracht", "belegt_durch"): ("historie", "gutachten", "garantie", "standzeit",
                                               "marktlage", "zustand"),
    ("standtage_schwelle_erreicht", "schwelle"): (30, 60, 90),
    ("kapitel_abgeschlossen", "kapitel"): (1, 2, 3, 4, 5, 6),
    ("beziehungsstufe_erreicht", "stufe"): (1, 2, 3),
    ("albumfeld_aufgewertet", "stufe_neu"): (1, 2, 3, 4),
}


class Befund:
    """Ein einzelner Befund mit Stufe, Ort in der Datei und Text."""

    def __init__(self, stufe: str, pfad: str, text: str) -> None:
        self.stufe = stufe
        self.pfad = pfad
        self.text = text

    def zeile(self) -> str:
        return f"  {self.stufe:<8} {self.pfad:<40} {self.text}"

    def __repr__(self) -> str:  # nur fuer Testausgaben
        return f"Befund({self.stufe}, {self.pfad!r}, {self.text!r})"


# --------------------------------------------------------------------------- lesen

def lies_json(pfad: str) -> tuple[object | None, list[Befund]]:
    """Eine Datei als UTF-8 lesen und als JSON auswerten. Zeilenenden werden mitgeprueft."""
    name = os.path.basename(pfad)
    try:
        with open(pfad, "rb") as f:
            rohdaten = f.read()
    except FileNotFoundError:
        return None, [Befund(FEHLER, name, f"Datei fehlt: {pfad}")]
    except OSError as e:
        return None, [Befund(FEHLER, name, f"Datei nicht lesbar: {e}")]
    befunde: list[Befund] = []
    if b"\r\n" in rohdaten:
        befunde.append(Befund(FEHLER, name, "Zeilenenden sind CRLF; verlangt sind LF (Arbeitsregel)."))
    try:
        text = rohdaten.decode("utf-8")
    except UnicodeDecodeError as e:
        return None, befunde + [Befund(FEHLER, name, f"Kein gueltiges UTF-8: {e}")]
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        return None, befunde + [Befund(FEHLER, name, f"Kein gueltiges JSON: {e}")]
    if not isinstance(daten, dict):
        return None, befunde + [Befund(FEHLER, name, "Oberste Ebene muss ein Objekt sein.")]
    return daten, befunde


def lade_kanon_tolerant(basis: str) -> tuple[dict, list[Befund]]:
    """Kanon samt Vorschlagsdateien laden.

    kanon_lib.lade_kanon bricht ab, sobald EINE Vorschlagsdatei gegen die Regeln verstoesst - auch
    die eines anderen, parallel entstehenden Kapitels. Fuer diesen Pruefer ist das zu scharf: eine
    fremde, fehlerhafte Datei darf die Pruefung der Erfolge nicht verhindern. Deshalb wird zuerst
    lade_kanon versucht und bei einem Fehler nachsichtig zusammengefuehrt; der Grund wird als
    WARNUNG gemeldet, damit er nicht untergeht. Die eigene Datei k3_erfolge.json muss in jedem Fall
    sauber laden - fehlt sie oder ist sie kaputt, ist das ein FEHLER.
    """
    befunde: list[Befund] = []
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
    kanon = json.loads(json.dumps(kanon))  # eigene Kopie, damit Listen nicht geteilt werden
    kanon["_vorschlagsdateien"] = []
    ordner = os.path.join(basis, VORSCHLAGS_ORDNER)
    if not os.path.isdir(ordner):
        befunde.append(Befund(FEHLER, VORSCHLAGS_ORDNER,
                              "Ordner fehlt; k3_erfolge.json kann nicht geladen werden."))
        return kanon, befunde
    for name in sorted(os.listdir(ordner)):
        if not name.endswith(".json"):
            continue
        zusatz, lesebefunde = lies_json(os.path.join(ordner, name))
        if zusatz is None:
            stufe = FEHLER if name == VORSCHLAGSDATEI else WARNUNG
            befunde.extend(Befund(stufe, f"kanon_vorschlaege/{name}", b.text) for b in lesebefunde)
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


def kanon_ids(kanon: dict, schluessel: str) -> set[str]:
    """Die IDs einer Kanon-Liste als Menge."""
    wert = kanon.get(schluessel)
    if not isinstance(wert, list):
        return set()
    return {e["id"] for e in wert if isinstance(e, dict) and isinstance(e.get("id"), str)}


def statistiken_der_art(kanon: dict, art: str) -> set[str]:
    """Alle Statistik-IDs einer Art (zaehler, summe, maximum, serie, verhaeltnis)."""
    wert = kanon.get("statistiken")
    if not isinstance(wert, list):
        return set()
    return {s["id"] for s in wert if isinstance(s, dict) and s.get("art") == art
            and isinstance(s.get("id"), str)}


def median(werte: list[float]) -> float:
    """Median einer Liste; bei gerader Anzahl das Mittel der beiden mittleren Werte."""
    if not werte:
        return 0.0
    s = sorted(werte)
    n = len(s)
    if n % 2:
        return float(s[n // 2])
    return (s[n // 2 - 1] + s[n // 2]) / 2.0


def sammle_sprachpaare(obj, pfad: str) -> list[tuple[str, str]]:
    """Alle Feldnamen finden, die auf _de oder _en enden - rekursiv, mit Pfadangabe."""
    gefunden: list[tuple[str, str]] = []
    if isinstance(obj, dict):
        for schluessel, wert in obj.items():
            if isinstance(schluessel, str) and (schluessel.endswith("_de") or schluessel.endswith("_en")):
                gefunden.append((pfad, schluessel))
            gefunden.extend(sammle_sprachpaare(wert, f"{pfad}.{schluessel}"))
    elif isinstance(obj, list):
        for i, wert in enumerate(obj):
            gefunden.extend(sammle_sprachpaare(wert, f"{pfad}[{i}]"))
    return gefunden


def _hole(obj, pfad: str):
    """Ein Objekt an einem mit Punkten und Klammern geschriebenen Pfad holen."""
    rest = pfad
    aktuell = obj
    while rest:
        if rest.startswith("."):
            rest = rest[1:]
            continue
        if rest.startswith("["):
            ende = rest.index("]")
            aktuell = aktuell[int(rest[1:ende])]
            rest = rest[ende + 1:]
            continue
        trenner = min([i for i in (rest.find("."), rest.find("[")) if i >= 0] or [len(rest)])
        name = rest[:trenner]
        aktuell = aktuell[name]
        rest = rest[trenner:]
    return aktuell


# --------------------------------------------------------------------------- Kopf

def pruefe_kopf(daten: dict) -> list[Befund]:
    """Kopfdaten: Kapitel, Version, Regelversion, Stand, Statushinweise, Leitplanken, Steam-Block."""
    befunde: list[Befund] = []
    if daten.get("kapitel") != "K3":
        befunde.append(Befund(FEHLER, "kapitel", f"erwartet 'K3', gefunden {daten.get('kapitel')!r}."))
    if daten.get("version") != 1:
        befunde.append(Befund(FEHLER, "version", f"erwartet 1, gefunden {daten.get('version')!r}."))
    regel = daten.get("regelversion")
    if not isinstance(regel, str) or not regel.startswith("autohaus_regeln_v"):
        befunde.append(Befund(FEHLER, "regelversion", "muss mit 'autohaus_regeln_v' beginnen."))
    if not isinstance(daten.get("stand"), str) or not daten.get("stand"):
        befunde.append(Befund(FEHLER, "stand", "fehlt."))
    hinweis = daten.get("_hinweis", "")
    if not isinstance(hinweis, str) or "trigger_schema" not in hinweis:
        befunde.append(Befund(FEHLER, "_hinweis", "muss nennen, dass die Bedingungen dem trigger_schema folgen."))
    status = daten.get("_status", "")
    if not isinstance(status, str) or "Vorschlag" not in status or "PLATZHALTER" not in status.upper():
        befunde.append(Befund(FEHLER, "_status",
                              "muss den Status nennen (Vorschlag, Claude) und dass die Quoten Platzhalter sind."))
    leitplanken = daten.get("_leitplanken")
    if not isinstance(leitplanken, list) or len(leitplanken) < 6:
        befunde.append(Befund(FEHLER, "_leitplanken", "mindestens sechs Leitplanken verlangt."))
    else:
        text = " ".join(str(x) for x in leitplanken).lower()
        for wort, was in (("echtzeit", "Verbot von Echtzeitbedingungen"),
                          ("zufall", "Verbot von Zufall in Bedingungen"),
                          ("gegenpart", "Regel zum ehrlichen Gegenpart")):
            if wort not in text:
                befunde.append(Befund(FEHLER, "_leitplanken", f"{was} fehlt (Stichwort '{wort}')."))
    steam = daten.get("steam")
    if not isinstance(steam, dict):
        befunde.append(Befund(FEHLER, "steam", "Abschnitt fehlt."))
    else:
        anzahl = steam.get("erfolge_im_hauptset")
        erfolge = daten.get("erfolge")
        if isinstance(erfolge, list) and anzahl != len(erfolge):
            befunde.append(Befund(FEHLER, "steam.erfolge_im_hauptset",
                                  f"sagt {anzahl!r}, gezaehlt wurden {len(erfolge)}."))
        if isinstance(anzahl, int) and anzahl > STEAM_GRENZE_VOR_PRUEFUNG:
            befunde.append(Befund(FEHLER, "steam.erfolge_im_hauptset",
                                  f"{anzahl} Erfolge im Hauptset; vor der Pruefung durch Valve sind "
                                  f"hoechstens {STEAM_GRENZE_VOR_PRUEFUNG} erlaubt."))
    return befunde


# ----------------------------------------------------------------- Sprachpflicht

def pruefe_sprachen(daten: dict) -> list[Befund]:
    """Zu jedem Feld auf _de muss ein gefuelltes Feld auf _en gehoeren und umgekehrt."""
    befunde: list[Befund] = []
    paare = sammle_sprachpaare(daten, "erfolge.json")
    gesehen: set[tuple[str, str]] = set()
    for pfad, feld in paare:
        basisname = feld[:-3]
        schluessel = (pfad, basisname)
        if schluessel in gesehen:
            continue
        gesehen.add(schluessel)
        try:
            obj = _hole(daten, pfad[len("erfolge.json"):]) if pfad != "erfolge.json" else daten
        except (KeyError, IndexError, ValueError):
            continue
        if not isinstance(obj, dict):
            continue
        for endung in ("_de", "_en"):
            wert = obj.get(basisname + endung)
            if not isinstance(wert, str) or not wert.strip():
                befunde.append(Befund(FEHLER, pfad,
                                      f"'{basisname}{endung}' fehlt oder ist leer - Deutsch und "
                                      f"Englisch sind beide Pflicht."))
    return befunde


# --------------------------------------------------------------------- Erfolge

def pruefe_erfolge(daten: dict, kanon: dict) -> list[Befund]:
    """Pflichtfelder, IDs, Gruppen, Zeitpunkte, Verborgenheit, Begruendungen."""
    befunde: list[Befund] = []
    erfolge = daten.get("erfolge")
    if not isinstance(erfolge, list) or not erfolge:
        return [Befund(FEHLER, "erfolge", "fehlt oder ist leer.")]

    if not MIN_ERFOLGE <= len(erfolge) <= MAX_ERFOLGE:
        befunde.append(Befund(FEHLER, "erfolge",
                              f"{len(erfolge)} Erfolge; verlangt sind {MIN_ERFOLGE} bis {MAX_ERFOLGE}."))

    gruppen_ids = {g.get("id") for g in daten.get("gruppen", []) if isinstance(g, dict)}
    zeitpunkte = {z.get("id") for z in daten.get("zeitpunkte", []) if isinstance(z, dict)}
    gesehen: dict[str, int] = {}
    for i, e in enumerate(erfolge):
        pfad = f"erfolge[{i}]"
        if not isinstance(e, dict):
            befunde.append(Befund(FEHLER, pfad, "Eintrag ist kein Objekt."))
            continue
        pfad = f"erfolg '{e.get('id', i)}'"
        for feld in PFLICHTFELDER_ERFOLG:
            if feld not in e:
                befunde.append(Befund(FEHLER, pfad, f"Pflichtfeld '{feld}' fehlt."))
        eid = e.get("id")
        if not isinstance(eid, str) or not ID_MUSTER.match(eid):
            befunde.append(Befund(FEHLER, pfad, f"ID {eid!r} verstoesst gegen die Konvention "
                                                f"(nur a-z, 0-9, Unterstrich, Beginn mit Buchstabe, "
                                                f"hoechstens 48 Zeichen, keine Umlaute)."))
        elif eid in gesehen:
            befunde.append(Befund(FEHLER, pfad, f"doppelte ID (auch bei erfolge[{gesehen[eid]}])."))
        else:
            gesehen[eid] = i
        if e.get("gruppe") not in gruppen_ids:
            befunde.append(Befund(FEHLER, pfad, f"Gruppe {e.get('gruppe')!r} steht nicht in 'gruppen'."))
        if e.get("zeitpunkt") not in zeitpunkte:
            befunde.append(Befund(FEHLER, pfad, f"Zeitpunkt {e.get('zeitpunkt')!r} steht nicht in 'zeitpunkte'."))
        if not isinstance(e.get("verborgen"), bool):
            befunde.append(Befund(FEHLER, pfad, "'verborgen' muss ja oder nein sein."))
        elif e.get("verborgen") and e.get("gruppe") not in VERBORGEN_ERLAUBT:
            befunde.append(Befund(FEHLER, pfad,
                                  f"verborgen ist nur in {', '.join(VERBORGEN_ERLAUBT)} erlaubt - "
                                  f"nie fuer Meisterschaft oder Sammlung, weil Spieler es sonst "
                                  f"nachschlagen muessen."))
        quote = e.get("erwartete_quote_prozent")
        if isinstance(quote, bool) or not isinstance(quote, (int, float)) or not 0 < quote <= 100:
            befunde.append(Befund(FEHLER, pfad, f"erwartete_quote_prozent {quote!r} muss zwischen "
                                                f"0 (ausschliesslich) und 100 liegen."))
        if not isinstance(e.get("steam_icon_hinweis"), str) or not e.get("steam_icon_hinweis", "").strip():
            befunde.append(Befund(FEHLER, pfad, "steam_icon_hinweis fehlt - jedes Symbol braucht ein Motiv."))
        begr = e.get("begruendung")
        if not isinstance(begr, str) or len(begr.strip()) < 80:
            befunde.append(Befund(FEHLER, pfad,
                                  "begruendung fehlt oder ist zu kurz: sie muss sagen, warum dieser "
                                  "Erfolg jemanden bindet statt zu nerven (mindestens 80 Zeichen)."))
        elif "bindet" not in begr and "binde" not in begr:
            befunde.append(Befund(WARNUNG, pfad,
                                  "begruendung sagt nicht ausdruecklich, warum der Erfolg bindet."))
        if not isinstance(e.get("kernauswahl"), bool):
            befunde.append(Befund(FEHLER, pfad, "'kernauswahl' muss ja oder nein sein."))
    return befunde


def _pruefe_filterwerte(bedingung, kanon: dict, albumfelder: set[tuple[str, str]],
                        pfad: str) -> list[Befund]:
    """Filterwerte gegen Kanon-Listen und bekannte Aufzaehlungen pruefen (rekursiv)."""
    befunde: list[Befund] = []
    if isinstance(bedingung, list):
        for i, b in enumerate(bedingung):
            befunde.extend(_pruefe_filterwerte(b, kanon, albumfelder, f"{pfad}[{i}]"))
        return befunde
    if not isinstance(bedingung, dict):
        return befunde
    if bedingung.get("form") == "ereignis":
        eid = bedingung.get("ereignis")
        filt = bedingung.get("filter") or {}
        if isinstance(filt, dict):
            for schluessel, wert in filt.items():
                liste = PRUEFBARE_FILTER.get((eid, schluessel))
                if liste and wert not in kanon_ids(kanon, liste):
                    befunde.append(Befund(FEHLER, pfad,
                                          f"Filter {schluessel}={wert!r} von '{eid}' steht nicht in "
                                          f"kanon.{liste}."))
                erlaubt = PRUEFBARE_AUFZAEHLUNG.get((eid, schluessel))
                if erlaubt and wert not in erlaubt:
                    befunde.append(Befund(FEHLER, pfad,
                                          f"Filter {schluessel}={wert!r} von '{eid}' ist kein "
                                          f"erlaubter Wert ({', '.join(str(x) for x in erlaubt)})."))
            if eid in ("albumfeld_gefuellt",) and "achse" in filt and "feld" in filt:
                paar = (filt["achse"], filt["feld"])
                if albumfelder and paar not in albumfelder:
                    befunde.append(Befund(FEHLER, pfad,
                                          f"Albumfeld {paar[1]!r} gehoert nicht zur Achse "
                                          f"{paar[0]!r} (siehe sammlungen)."))
    for schluessel in ("bedingungen", "bedingung"):
        if schluessel in bedingung:
            befunde.extend(_pruefe_filterwerte(bedingung[schluessel], kanon, albumfelder,
                                               f"{pfad}.{schluessel}"))
    return befunde


def pruefe_bedingungen(daten: dict, kanon: dict) -> list[Befund]:
    """Jede Bedingung in der ganzen Datei gegen das Triggerschema und den Kanon pruefen."""
    befunde: list[Befund] = []
    albumfelder: set[tuple[str, str]] = set()
    for s in daten.get("sammlungen", []):
        if isinstance(s, dict) and isinstance(s.get("einlagestellen"), list):
            for feld in s["einlagestellen"]:
                if isinstance(feld, dict):
                    albumfelder.add((s.get("achse"), feld.get("id")))

    stellen: list[tuple[str, object]] = []
    for i, e in enumerate(daten.get("erfolge", [])):
        if isinstance(e, dict):
            stellen.append((f"erfolg '{e.get('id', i)}'.bedingung", e.get("bedingung")))
    for s in daten.get("sammlungen", []):
        if not isinstance(s, dict):
            continue
        sid = s.get("id")
        stellen.append((f"sammlung '{sid}'.vollstaendigkeitsbedingung", s.get("vollstaendigkeitsbedingung")))
        for feld in s.get("einlagestellen", []) or []:
            if isinstance(feld, dict):
                stellen.append((f"sammlung '{sid}'.einlagestelle '{feld.get('id')}'", feld.get("bedingung")))
        for st in s.get("zustandsstufen", []) or []:
            if isinstance(st, dict):
                stellen.append((f"sammlung '{sid}'.zustandsstufe {st.get('stufe')}", st.get("bedingung")))
    for m in daten.get("meisterschaftsstufen", []):
        if not isinstance(m, dict):
            continue
        for st in m.get("stufen", []) or []:
            if isinstance(st, dict):
                stellen.append((f"meisterschaft '{m.get('bereich')}' Stufe {st.get('stufe')}",
                                st.get("bedingung")))
    ziele = daten.get("ziele_tag_woche") or {}
    if isinstance(ziele, dict):
        for art in ("tagesziele", "wochenziele"):
            for z in ziele.get(art, []) or []:
                if isinstance(z, dict):
                    stellen.append((f"{art} '{z.get('id')}'", z.get("bedingung")))

    for pfad, bedingung in stellen:
        if bedingung is None:
            befunde.append(Befund(FEHLER, pfad, "Bedingung fehlt."))
            continue
        for text in pruefe_trigger(bedingung, kanon, pfad):
            befunde.append(Befund(FEHLER, pfad, text))
        befunde.extend(_pruefe_filterwerte(bedingung, kanon, albumfelder, pfad))
    if not stellen:
        befunde.append(Befund(FEHLER, "erfolge.json", "keine einzige Bedingung gefunden."))
    return befunde


# ------------------------------------------------------------------ Verteilung

def pruefe_verteilung(daten: dict) -> list[Befund]:
    """Quotenverteilung: hoechste Quote, Median, Keller, Verteilungsblock, Kernauswahl."""
    befunde: list[Befund] = []
    erfolge = [e for e in daten.get("erfolge", []) if isinstance(e, dict)]
    quoten = [e.get("erwartete_quote_prozent") for e in erfolge
              if isinstance(e.get("erwartete_quote_prozent"), (int, float))
              and not isinstance(e.get("erwartete_quote_prozent"), bool)]
    if not quoten:
        return [Befund(FEHLER, "erfolge", "keine auswertbaren Quoten.")]

    if max(quoten) < HOECHSTE_QUOTE_MINDESTENS:
        befunde.append(Befund(FEHLER, "verteilung",
                              f"hoechste erwartete Quote ist {max(quoten)} Prozent; mindestens ein "
                              f"Erfolg muss ueber {HOECHSTE_QUOTE_MINDESTENS:.0f} Prozent liegen, "
                              f"sonst gibt es keinen Einstieg, den fast jeder erreicht."))
    m = median(quoten)
    if not MEDIAN_UNTEN <= m <= MEDIAN_OBEN:
        befunde.append(Befund(FEHLER, "verteilung",
                              f"Median der erwarteten Quoten ist {m} Prozent; verlangt sind "
                              f"{MEDIAN_UNTEN:.0f} bis {MEDIAN_OBEN:.0f} Prozent."))
    for e in erfolge:
        q = e.get("erwartete_quote_prozent")
        if isinstance(q, (int, float)) and not isinstance(q, bool) and q < MIN_QUOTE_OHNE_KENNZEICHNUNG:
            if e.get("gruppe") != "kuriositaeten":
                befunde.append(Befund(FEHLER, f"erfolg '{e.get('id')}'",
                                      f"erwartete Quote {q} Prozent liegt unter "
                                      f"{MIN_QUOTE_OHNE_KENNZEICHNUNG:.0f} Prozent, ohne als "
                                      f"Kuriositaet gekennzeichnet zu sein."))
        if isinstance(q, (int, float)) and not isinstance(q, bool) and q < MIN_QUOTE_EMPFOHLEN:
            befunde.append(Befund(WARNUNG, f"erfolg '{e.get('id')}'",
                                  f"erwartete Quote {q} Prozent: der Zielwert ist kein Erfolg unter "
                                  f"{MIN_QUOTE_EMPFOHLEN:.0f} Prozent."))

    # Der haeufigste Erfolg muss ein Einstiegserfolg sein - nicht ein Betrugs- oder Lehrmoment-Erfolg.
    haeufigster = max(erfolge, key=lambda e: e.get("erwartete_quote_prozent", 0))
    if haeufigster.get("gruppe") != "einstieg":
        befunde.append(Befund(FEHLER, f"erfolg '{haeufigster.get('id')}'",
                              "der haeufigste Erfolg muss in der Gruppe Einstieg liegen; im "
                              "Hauptvorbild ist es ein Betrugserfolg mit 88,4 Prozent."))
    if haeufigster.get("grauzone") or haeufigster.get("lehrmoment"):
        befunde.append(Befund(FEHLER, f"erfolg '{haeufigster.get('id')}'",
                              "der haeufigste Erfolg darf kein Grauzonen- und kein Lehrmoment-Erfolg sein."))

    # Lehrmomente duerfen nicht unter den zehn haeufigsten stehen.
    rang = sorted(erfolge, key=lambda e: -e.get("erwartete_quote_prozent", 0))
    for e in rang[:10]:
        if e.get("lehrmoment"):
            befunde.append(Befund(FEHLER, f"erfolg '{e.get('id')}'",
                                  "Lehrmoment-Erfolg unter den zehn haeufigsten; im Hauptvorbild ist "
                                  "genau das der Fehler (Betrogenwerden als haeufigster Erfolg)."))

    # Zeitpunkte: einer in den ersten drei Minuten, fuenf bis Minute 25.
    ordnung = {z.get("id"): z.get("ordnung") for z in daten.get("zeitpunkte", []) if isinstance(z, dict)}
    frueh = [e for e in erfolge if ordnung.get(e.get("zeitpunkt")) == 1]
    bis_25 = [e for e in erfolge if isinstance(ordnung.get(e.get("zeitpunkt")), int)
              and ordnung[e["zeitpunkt"]] <= 2]
    if len(frueh) < 1:
        befunde.append(Befund(FEHLER, "verteilung",
                              "kein Erfolg innerhalb der ersten drei Minuten (Zeitpunkt mit Ordnung 1)."))
    if len(bis_25) < 5:
        befunde.append(Befund(FEHLER, "verteilung",
                              f"nur {len(bis_25)} Erfolge bis Minute 25; verlangt sind mindestens fuenf."))
    for e in frueh:
        if e.get("gruppe") != "einstieg":
            befunde.append(Befund(FEHLER, f"erfolg '{e.get('id')}'",
                                  "Erfolge in den ersten drei Minuten gehoeren in die Gruppe Einstieg."))

    # Verteilungsblock gegen die Daten nachrechnen.
    block = daten.get("verteilung")
    if not isinstance(block, dict):
        befunde.append(Befund(FEHLER, "verteilung", "Abschnitt fehlt."))
    else:
        if block.get("erfolge_gesamt") != len(erfolge):
            befunde.append(Befund(FEHLER, "verteilung.erfolge_gesamt",
                                  f"sagt {block.get('erfolge_gesamt')!r}, gezaehlt {len(erfolge)}."))
        if block.get("median_prozent") != m:
            befunde.append(Befund(FEHLER, "verteilung.median_prozent",
                                  f"sagt {block.get('median_prozent')!r}, gerechnet {m}."))
        if block.get("niedrigste_quote_prozent") != min(quoten):
            befunde.append(Befund(FEHLER, "verteilung.niedrigste_quote_prozent",
                                  f"sagt {block.get('niedrigste_quote_prozent')!r}, gerechnet {min(quoten)}."))
        if block.get("hoechste_quote_prozent") != max(quoten):
            befunde.append(Befund(FEHLER, "verteilung.hoechste_quote_prozent",
                                  f"sagt {block.get('hoechste_quote_prozent')!r}, gerechnet {max(quoten)}."))
        grenzen = {"ab 50": (50, 1000), "20 bis 50": (20, 50), "5 bis 20": (5, 20), "unter 5": (0, 5)}
        for band in block.get("baender", []) or []:
            if not isinstance(band, dict):
                continue
            paar = grenzen.get(band.get("band"))
            if not paar:
                befunde.append(Befund(FEHLER, "verteilung.baender", f"unbekanntes Band {band.get('band')!r}."))
                continue
            n = sum(1 for q in quoten if paar[0] <= q < paar[1])
            if band.get("erfolge") != n:
                befunde.append(Befund(FEHLER, f"verteilung.baender '{band.get('band')}'",
                                      f"sagt {band.get('erfolge')!r} Erfolge, gezaehlt {n}."))

    # Kernauswahl: die magere Fassung fuer den Fall, dass der Inhaber weniger Erfolge will.
    kern = [e for e in erfolge if e.get("kernauswahl") is True]
    if not 45 <= len(kern) <= 55:
        befunde.append(Befund(FEHLER, "kernauswahl",
                              f"{len(kern)} Erfolge in der Kernauswahl; verlangt sind 45 bis 55, "
                              f"damit es eine belegbare kleine Fassung gibt."))
    if not any(e.get("erwartete_quote_prozent", 0) >= HOECHSTE_QUOTE_MINDESTENS for e in kern):
        befunde.append(Befund(FEHLER, "kernauswahl", "enthaelt keinen Erfolg ueber 80 Prozent."))
    for e in erfolge:
        if e.get("gruppe") == "einstieg" and e.get("kernauswahl") is not True:
            befunde.append(Befund(FEHLER, f"erfolg '{e.get('id')}'",
                                  "Einstiegserfolge gehoeren immer in die Kernauswahl."))
        if e.get("grauzone") and e.get("kernauswahl") is True:
            befunde.append(Befund(FEHLER, f"erfolg '{e.get('id')}'",
                                  "Grauzonen-Erfolge gehoeren nicht in die Kernauswahl."))
    return befunde


# ------------------------------------------------- die wichtigste Pruefung

def pruefe_grauzone(daten: dict) -> list[Befund]:
    """Kein Grauzonen-Erfolg darf frueher oder leichter sein als sein ehrlicher Gegenpart.

    Das ist die wichtigste Pruefung dieser Datei. Belegt: im Hauptvorbild ist der Betrugserfolg
    mit 88,4 Prozent der haeufigste des ganzen Spiels - haeufiger als 'erstes Auto gekauft'
    (87,9 Prozent) und 'erstes Auto verkauft' (82,4 Prozent). Wenn die unehrliche Linie den
    frueheren und leichteren Erfolg gibt, entscheiden die Erfolge die Spielweise.
    """
    befunde: list[Befund] = []
    erfolge = [e for e in daten.get("erfolge", []) if isinstance(e, dict)]
    nach_id = {e.get("id"): e for e in erfolge}
    ordnung = {z.get("id"): z.get("ordnung") for z in daten.get("zeitpunkte", []) if isinstance(z, dict)}

    grauzone = [e for e in erfolge if e.get("grauzone") is True]
    if not grauzone:
        befunde.append(Befund(HINWEIS, "grauzone",
                              "kein Grauzonen-Erfolg vorhanden; die Pruefung auf den ehrlichen "
                              "Gegenpart laeuft damit ins Leere."))
    for e in grauzone + [x for x in erfolge if x.get("lehrmoment") is True]:
        pfad = f"erfolg '{e.get('id')}'"
        gegen_id = e.get("gegenpart_ehrlich")
        if not isinstance(gegen_id, str) or not gegen_id:
            befunde.append(Befund(FEHLER, pfad,
                                  "'gegenpart_ehrlich' fehlt. Jeder Grauzonen- und Lehrmoment-Erfolg "
                                  "braucht einen benannten ehrlichen Gegenpart."))
            continue
        gegen = nach_id.get(gegen_id)
        if gegen is None:
            befunde.append(Befund(FEHLER, pfad, f"ehrlicher Gegenpart '{gegen_id}' existiert nicht."))
            continue
        if gegen.get("grauzone") is True:
            befunde.append(Befund(FEHLER, pfad,
                                  f"ehrlicher Gegenpart '{gegen_id}' ist selbst ein Grauzonen-Erfolg."))
        q_grau = e.get("erwartete_quote_prozent")
        q_ehrlich = gegen.get("erwartete_quote_prozent")
        if isinstance(q_grau, (int, float)) and isinstance(q_ehrlich, (int, float)):
            if q_grau > q_ehrlich:
                befunde.append(Befund(FEHLER, pfad,
                                      f"erwartete Quote {q_grau} Prozent ist HOEHER als die des "
                                      f"ehrlichen Gegenparts '{gegen_id}' ({q_ehrlich} Prozent). "
                                      f"Genau das ist der Fehler des Hauptvorbilds."))
            elif q_grau == q_ehrlich:
                befunde.append(Befund(WARNUNG, pfad,
                                      f"erwartete Quote ist gleich hoch wie beim ehrlichen Gegenpart "
                                      f"'{gegen_id}'; der ehrliche Weg sollte sichtbar leichter sein."))
        o_grau = ordnung.get(e.get("zeitpunkt"))
        o_ehrlich = ordnung.get(gegen.get("zeitpunkt"))
        if isinstance(o_grau, int) and isinstance(o_ehrlich, int) and o_grau < o_ehrlich:
            befunde.append(Befund(FEHLER, pfad,
                                  f"liegt zeitlich VOR dem ehrlichen Gegenpart '{gegen_id}' "
                                  f"({e.get('zeitpunkt')} vor {gegen.get('zeitpunkt')})."))
        if e.get("grauzone") and e.get("kernauswahl") is True:
            befunde.append(Befund(FEHLER, pfad, "Grauzonen-Erfolg darf nicht in der Kernauswahl stehen."))
    return befunde


# ------------------------------------------------------------- Zaehlleitern

def pruefe_zaehlleitern(daten: dict) -> list[Befund]:
    """Zaehlleitern nur auf Kerntaetigkeiten, flach, kurz und mit Qualitaetsbedingung."""
    befunde: list[Befund] = []
    erfolge = [e for e in daten.get("erfolge", []) if isinstance(e, dict)]
    kern_ids = {k.get("id") for k in daten.get("kerntaetigkeiten", []) if isinstance(k, dict)}
    if set(kern_ids) != set(KERNTAETIGKEITEN):
        befunde.append(Befund(FEHLER, "kerntaetigkeiten",
                              f"erwartet {', '.join(KERNTAETIGKEITEN)}; gefunden "
                              f"{', '.join(sorted(str(x) for x in kern_ids)) or 'keine'}."))

    leitern: dict[str, list[dict]] = {}
    for e in erfolge:
        leiter = e.get("zaehlleiter")
        if leiter is None:
            continue
        pfad = f"erfolg '{e.get('id')}'"
        if not isinstance(leiter, dict):
            befunde.append(Befund(FEHLER, pfad, "'zaehlleiter' muss ein Objekt sein."))
            continue
        taetigkeit = leiter.get("taetigkeit")
        if taetigkeit not in KERNTAETIGKEITEN:
            befunde.append(Befund(FEHLER, pfad,
                                  f"Zaehlleiter auf '{taetigkeit}': das ist keine Kerntaetigkeit. "
                                  f"Erlaubt sind nur {', '.join(KERNTAETIGKEITEN)}. Belegt: eine "
                                  f"Zaehlleiter auf einer Nebentaetigkeit verliert bis zur letzten "
                                  f"Stufe 98 Prozent der Spieler."))
            continue
        for feld in ("stufe", "von_stufen", "schwelle"):
            if not isinstance(leiter.get(feld), int) or isinstance(leiter.get(feld), bool):
                befunde.append(Befund(FEHLER, pfad, f"zaehlleiter.{feld} muss eine ganze Zahl sein."))
        if isinstance(leiter.get("von_stufen"), int) and leiter["von_stufen"] > LEITER_MAX_STUFEN:
            befunde.append(Befund(FEHLER, pfad,
                                  f"Zaehlleiter mit {leiter['von_stufen']} Stufen; hoechstens "
                                  f"{LEITER_MAX_STUFEN} sind erlaubt."))
        if isinstance(leiter.get("schwelle"), int) and leiter["schwelle"] > LEITER_MAX_SCHWELLE:
            befunde.append(Befund(FEHLER, pfad,
                                  f"Schwelle {leiter['schwelle']}; keine Stufe darf eine Taetigkeit "
                                  f"mehr als {LEITER_MAX_SCHWELLE} Mal verlangen."))
        # Menge allein ist verboten: die Bedingung muss mehr als eine Teilbedingung haben.
        bedingung = e.get("bedingung") or {}
        if isinstance(bedingung, dict) and bedingung.get("form") not in ("und", "folge", "oder"):
            befunde.append(Befund(FEHLER, pfad,
                                  "Zaehlleiter-Erfolg ohne Qualitaetsbedingung: die Bedingung muss "
                                  "eine Verknuepfung sein (und/oder/folge), nie eine einzelne Menge."))
        leitern.setdefault(taetigkeit, []).append(e)

    for taetigkeit, stufen in sorted(leitern.items()):
        stufen = sorted(stufen, key=lambda e: e["zaehlleiter"].get("stufe", 0))
        nummern = [e["zaehlleiter"].get("stufe") for e in stufen]
        if nummern != list(range(1, len(stufen) + 1)):
            befunde.append(Befund(FEHLER, f"zaehlleiter '{taetigkeit}'",
                                  f"Stufen sind {nummern}; verlangt ist eine luecken- und "
                                  f"doppelungsfreie Reihe ab 1."))
        von = {e["zaehlleiter"].get("von_stufen") for e in stufen}
        if len(von) != 1 or von.pop() != len(stufen):
            befunde.append(Befund(FEHLER, f"zaehlleiter '{taetigkeit}'",
                                  "von_stufen stimmt nicht mit der Zahl der gefundenen Stufen ueberein."))
        for vor, nach in zip(stufen, stufen[1:]):
            s_vor = vor["zaehlleiter"].get("schwelle")
            s_nach = nach["zaehlleiter"].get("schwelle")
            if isinstance(s_vor, int) and isinstance(s_nach, int):
                if s_nach <= s_vor:
                    befunde.append(Befund(FEHLER, f"erfolg '{nach.get('id')}'",
                                          f"Schwelle {s_nach} ist nicht groesser als die der "
                                          f"vorigen Stufe ({s_vor})."))
                elif s_nach > s_vor * LEITER_MAX_SCHWELLENFAKTOR:
                    befunde.append(Befund(FEHLER, f"erfolg '{nach.get('id')}'",
                                          f"Schwelle {s_nach} ist mehr als das "
                                          f"{LEITER_MAX_SCHWELLENFAKTOR:.0f}-fache der vorigen "
                                          f"({s_vor}); steile Stufen sind der Hauptgrund fuer "
                                          f"abbrechende Leitern."))
            q_vor = vor.get("erwartete_quote_prozent")
            q_nach = nach.get("erwartete_quote_prozent")
            if isinstance(q_vor, (int, float)) and isinstance(q_nach, (int, float)):
                if q_nach > q_vor:
                    befunde.append(Befund(FEHLER, f"erfolg '{nach.get('id')}'",
                                          f"erwartete Quote {q_nach} liegt ueber der vorigen Stufe "
                                          f"({q_vor}); eine Leiter muss fallen."))
                elif q_nach > 0 and q_vor / q_nach > LEITER_MAX_QUOTENFAKTOR:
                    befunde.append(Befund(FEHLER, f"erfolg '{nach.get('id')}'",
                                          f"Quotenabfall {q_vor} auf {q_nach} ist steiler als Faktor "
                                          f"{LEITER_MAX_QUOTENFAKTOR}; im Hauptvorbild faellt die "
                                          f"schlimmste Leiter um Faktor 56."))

    anzahl_leiter = sum(len(v) for v in leitern.values())
    erfolge_gesamt = len(erfolge) or 1
    anteil = 100.0 * anzahl_leiter / erfolge_gesamt
    if anteil > LEITER_MAX_ANTEIL_PROZENT:
        befunde.append(Befund(FEHLER, "zaehlleitern",
                              f"{anzahl_leiter} von {erfolge_gesamt} Erfolgen sind Leiterstufen "
                              f"({anteil:.1f} Prozent); hoechstens "
                              f"{LEITER_MAX_ANTEIL_PROZENT:.0f} Prozent sind erlaubt. Im "
                              f"Hauptvorbild sind es 84 Prozent."))
    return befunde


# ----------------------------------------------------------------- Gruppen

def pruefe_gruppen(daten: dict) -> list[Befund]:
    """Alle zwoelf Gruppen vorhanden, nicht leer, mit stimmender Anzahl."""
    befunde: list[Befund] = []
    gruppen = [g for g in daten.get("gruppen", []) if isinstance(g, dict)]
    ids = [g.get("id") for g in gruppen]
    for pflicht in GRUPPEN_PFLICHT:
        if pflicht not in ids:
            befunde.append(Befund(FEHLER, "gruppen", f"Gruppe '{pflicht}' fehlt."))
    for i in ids:
        if i not in GRUPPEN_PFLICHT:
            befunde.append(Befund(FEHLER, "gruppen", f"unbekannte Gruppe {i!r}."))
    if len(set(ids)) != len(ids):
        befunde.append(Befund(FEHLER, "gruppen", "doppelte Gruppen-ID."))
    gezaehlt: dict[str, int] = {}
    for e in daten.get("erfolge", []):
        if isinstance(e, dict):
            gezaehlt[e.get("gruppe")] = gezaehlt.get(e.get("gruppe"), 0) + 1
    for g in gruppen:
        n = gezaehlt.get(g.get("id"), 0)
        if n == 0:
            befunde.append(Befund(FEHLER, f"gruppe '{g.get('id')}'", "keine Erfolge in dieser Gruppe."))
        if g.get("erfolge") != n:
            befunde.append(Befund(FEHLER, f"gruppe '{g.get('id')}'",
                                  f"sagt {g.get('erfolge')!r} Erfolge, gezaehlt {n}."))
        if not isinstance(g.get("zweck"), str) or len(g.get("zweck", "")) < 20:
            befunde.append(Befund(FEHLER, f"gruppe '{g.get('id')}'", "'zweck' fehlt oder ist zu kurz."))
    zeitpunkte = [z for z in daten.get("zeitpunkte", []) if isinstance(z, dict)]
    ordnungen = [z.get("ordnung") for z in zeitpunkte]
    if sorted(ordnungen) != list(range(1, len(zeitpunkte) + 1)):
        befunde.append(Befund(FEHLER, "zeitpunkte",
                              f"'ordnung' muss eine luecken- und doppelungsfreie Reihe ab 1 sein, "
                              f"gefunden {ordnungen}."))
    return befunde


# -------------------------------------------------------------- Sammlungen

def pruefe_sammlungen(daten: dict, kanon: dict) -> list[Befund]:
    """Neun Sammelachsen, Einlagestellen, vier Zustandsstufen, Belohnung ohne Spielstaerke."""
    befunde: list[Befund] = []
    sammlungen = [s for s in daten.get("sammlungen", []) if isinstance(s, dict)]
    achsen_kanon = kanon_ids(kanon, "albumachsen")
    if not sammlungen:
        return [Befund(FEHLER, "sammlungen", "fehlt oder ist leer.")]
    if len(sammlungen) != len(achsen_kanon):
        befunde.append(Befund(FEHLER, "sammlungen",
                              f"{len(sammlungen)} Achsen in erfolge.json, {len(achsen_kanon)} im "
                              f"Kanon (daten/kanon.json und kanon_vorschlaege/). Jede Achse des "
                              f"Kanons braucht genau eine Sammlung."))
    gesehen: set[str] = set()
    for s in sammlungen:
        pfad = f"sammlung '{s.get('id')}'"
        achse = s.get("achse")
        if achse not in achsen_kanon:
            befunde.append(Befund(FEHLER, pfad, f"Achse {achse!r} steht nicht in kanon.albumachsen."))
        if achse in gesehen:
            befunde.append(Befund(FEHLER, pfad, f"Achse {achse!r} kommt zweimal vor."))
        gesehen.add(achse)
        felder = s.get("einlagestellen")
        if not isinstance(felder, list) or not felder:
            befunde.append(Befund(FEHLER, pfad, "'einlagestellen' fehlt oder ist leer."))
            continue
        if s.get("felder") != len(felder):
            befunde.append(Befund(FEHLER, pfad,
                                  f"'felder' sagt {s.get('felder')!r}, gezaehlt {len(felder)}."))
        if not 4 <= len(felder) <= 12:
            befunde.append(Befund(WARNUNG, pfad,
                                  f"{len(felder)} Felder; empfohlen sind kleine Sets von 4 bis 12, "
                                  f"weil grosse Sammelleitern genauso steil abbrechen wie Zaehlleitern."))
        feld_ids = [f.get("id") for f in felder if isinstance(f, dict)]
        if len(set(feld_ids)) != len(feld_ids):
            befunde.append(Befund(FEHLER, pfad, "doppelte Einlagestellen-ID."))
        for f in felder:
            if not isinstance(f, dict):
                befunde.append(Befund(FEHLER, pfad, "Einlagestelle ist kein Objekt."))
                continue
            if not isinstance(f.get("id"), str) or not ID_MUSTER.match(f.get("id", "")):
                befunde.append(Befund(FEHLER, pfad,
                                      f"Einlagestelle {f.get('id')!r} verstoesst gegen die ID-Konvention."))
        stufen = s.get("zustandsstufen")
        if not isinstance(stufen, list) or len(stufen) != 4:
            befunde.append(Befund(FEHLER, pfad, "genau vier Zustandsstufen verlangt."))
        else:
            nummern = [st.get("stufe") for st in stufen if isinstance(st, dict)]
            if nummern != [1, 2, 3, 4]:
                befunde.append(Befund(FEHLER, pfad, f"Zustandsstufen muessen 1 bis 4 sein, gefunden {nummern}."))
        if s.get("vollstaendigkeitsbedingung") is None:
            befunde.append(Befund(FEHLER, pfad, "'vollstaendigkeitsbedingung' fehlt."))
        belohnung = s.get("belohnung")
        if not isinstance(belohnung, dict):
            befunde.append(Befund(FEHLER, pfad, "'belohnung' fehlt."))
        else:
            if belohnung.get("art") not in BELOHNUNGSARTEN:
                befunde.append(Befund(FEHLER, pfad,
                                      f"Belohnungsart {belohnung.get('art')!r} ist nicht erlaubt. "
                                      f"Erlaubt: {', '.join(BELOHNUNGSARTEN)} - nie Geld, Preise "
                                      f"oder Spielstaerke."))
            if belohnung.get("keine_spielstaerke") is not True:
                befunde.append(Befund(FEHLER, pfad,
                                      "'keine_spielstaerke' muss ausdruecklich ja sein (Leitplanke: "
                                      "kein Erfolg und keine Sammlung veraendert Geld oder Preise)."))
        if not isinstance(s.get("kapitalfrage"), str) or len(s.get("kapitalfrage", "")) < 60:
            befunde.append(Befund(FEHLER, pfad,
                                  "'kapitalfrage' fehlt oder ist zu kurz: jede Achse muss sagen, was "
                                  "sie an Kapital bindet."))
    return befunde


# ------------------------------------------------------------ Meisterschaft

def pruefe_meisterschaft(daten: dict, kanon: dict) -> list[Befund]:
    """Alle sieben Kanon-Bereiche, je vier Stufen, Wirkung ohne Geld und ohne Preise."""
    befunde: list[Befund] = []
    bereiche_kanon = kanon_ids(kanon, "meisterschaftsbereiche")
    eintraege = [m for m in daten.get("meisterschaftsstufen", []) if isinstance(m, dict)]
    gefunden = [m.get("bereich") for m in eintraege]
    for b in sorted(bereiche_kanon):
        if b not in gefunden:
            befunde.append(Befund(FEHLER, "meisterschaftsstufen", f"Bereich '{b}' fehlt."))
    for b in gefunden:
        if b not in bereiche_kanon:
            befunde.append(Befund(FEHLER, "meisterschaftsstufen",
                                  f"Bereich {b!r} steht nicht in kanon.meisterschaftsbereiche."))
    if len(set(gefunden)) != len(gefunden):
        befunde.append(Befund(FEHLER, "meisterschaftsstufen", "ein Bereich kommt zweimal vor."))

    alle_statistiken = kanon_ids(kanon, "statistiken")
    for m in eintraege:
        pfad = f"meisterschaft '{m.get('bereich')}'"
        stufen = m.get("stufen")
        if not isinstance(stufen, list) or len(stufen) != 4:
            befunde.append(Befund(FEHLER, pfad, "genau vier Stufen verlangt."))
            continue
        nummern = [st.get("stufe") for st in stufen if isinstance(st, dict)]
        if nummern != [1, 2, 3, 4]:
            befunde.append(Befund(FEHLER, pfad, f"Stufen muessen 1 bis 4 sein, gefunden {nummern}."))
        if not isinstance(m.get("waechst_aus"), str) or not m.get("waechst_aus"):
            befunde.append(Befund(FEHLER, pfad, "'waechst_aus' fehlt (Herkunft aus dem Kanon)."))
        letzte: dict[str, tuple[int, float]] = {}
        for st in stufen:
            if not isinstance(st, dict):
                continue
            spfad = f"{pfad} Stufe {st.get('stufe')}"
            sid = st.get("statistik")
            if sid not in alle_statistiken:
                befunde.append(Befund(FEHLER, spfad, f"Statistik {sid!r} steht nicht im Kanon."))
            if st.get("vergleich") not in ("min", "max"):
                befunde.append(Befund(FEHLER, spfad, "'vergleich' muss min oder max sein."))
            schwelle = st.get("schwelle")
            if isinstance(schwelle, bool) or not isinstance(schwelle, (int, float)):
                befunde.append(Befund(FEHLER, spfad, "'schwelle' muss eine Zahl sein."))
            if st.get("wirkung_art") not in WIRKUNG_ARTEN:
                befunde.append(Befund(FEHLER, spfad,
                                      f"wirkung_art {st.get('wirkung_art')!r} ist nicht erlaubt. "
                                      f"Erlaubt: {', '.join(WIRKUNG_ARTEN)}. Eine Meisterschaftsstufe "
                                      f"oeffnet Anzeige, Zugang, Abkuerzung oder Wortwahl - niemals "
                                      f"hoehere Gewinne oder Preise."))
            if st.get("ablesbar") not in ABLESBAR_ARTEN:
                befunde.append(Befund(FEHLER, spfad,
                                      f"'ablesbar' muss eines von {', '.join(ABLESBAR_ARTEN)} sein."))
            wirkung = (st.get("wirkung_im_spiel_de") or "").lower()
            harmlos = any(w in wirkung for w in ("nicht", "nie ", "selben", "normalen", "keine"))
            for wendung in WIRKUNG_VERBOTEN:
                if wendung in wirkung and not harmlos:
                    befunde.append(Befund(FEHLER, spfad,
                                          f"Wirkungstext verspricht '{wendung}'. Eine "
                                          f"Meisterschaftsstufe darf Geld, Preise, Marktwerte und "
                                          f"Kundenverhalten nicht veraendern (Kanon-Leitplanke)."))
            if not isinstance(st.get("spuerbarer_unterschied"), str) \
                    or len(st.get("spuerbarer_unterschied", "")) < 20:
                befunde.append(Befund(FEHLER, spfad,
                                      "'spuerbarer_unterschied' fehlt: jede Stufe muss sagen, was der "
                                      "Spieler merkt."))
            # Gleiche Statistik mehrfach: die Schwelle muss in die richtige Richtung wandern.
            if isinstance(sid, str) and isinstance(schwelle, (int, float)) \
                    and not isinstance(schwelle, bool) and sid in letzte:
                stufe_vor, schwelle_vor = letzte[sid]
                if st.get("vergleich") == "min" and schwelle <= schwelle_vor:
                    befunde.append(Befund(FEHLER, spfad,
                                          f"Schwelle {schwelle} ist nicht strenger als die von Stufe "
                                          f"{stufe_vor} ({schwelle_vor})."))
                if st.get("vergleich") == "max" and schwelle >= schwelle_vor:
                    befunde.append(Befund(FEHLER, spfad,
                                          f"Schwelle {schwelle} ist nicht strenger als die von Stufe "
                                          f"{stufe_vor} ({schwelle_vor})."))
            if isinstance(sid, str) and isinstance(schwelle, (int, float)) and not isinstance(schwelle, bool):
                letzte[sid] = (st.get("stufe"), schwelle)
    return befunde


# ---------------------------------------------------- Bestleistungen, Serien

def pruefe_bestleistungen(daten: dict, kanon: dict, kanon_basis: dict | None = None,
                          eigene: set[str] | None = None) -> list[Befund]:
    """Deckungsgleich mit den Bestwerten aus daten/kanon.json; eine Ausnahme ist begruendet.

    Maßstab ist ausdruecklich der Kanon selbst (daten/kanon.json), nicht der zusammengefuehrte
    Stand: spaetere Kapitel ergaenzen eigene Bestwerte, und die gehoeren in ihr eigenes Kapitel.
    Eigene Ergaenzungen aus k3_erfolge.json sind zusaetzlich erlaubt.
    """
    befunde: list[Befund] = []
    basis = kanon_basis if kanon_basis else kanon
    erwartet = statistiken_der_art(basis, "maximum")
    erlaubt = erwartet | (eigene or set())
    eintraege = [b for b in daten.get("bestleistungen", []) if isinstance(b, dict)]
    gefunden = [b.get("statistik") for b in eintraege]
    for sid in sorted(erwartet - set(gefunden)):
        befunde.append(Befund(FEHLER, "bestleistungen",
                              f"Kanon-Statistik '{sid}' (Art maximum) fehlt. Alle "
                              f"{len(erwartet)} Bestwerte des Kanons muessen hier stehen - auch die, "
                              f"die nicht auf die Rekordtafel gehoeren."))
    for sid in sorted(set(gefunden) - erlaubt):
        befunde.append(Befund(FEHLER, "bestleistungen",
                              f"{sid!r} ist keine Kanon-Statistik der Art maximum."))
    fremd = sorted(statistiken_der_art(kanon, "maximum") - erlaubt)
    if fremd:
        befunde.append(Befund(HINWEIS, "bestleistungen",
                              f"{len(fremd)} Bestwerte aus Vorschlagsdateien anderer Kapitel sind "
                              f"hier nicht gefuehrt: {', '.join(fremd)}. Sie gehoeren in das Kapitel, "
                              f"das sie eingebracht hat; K3 fuehrt die Bestwerte des Kanons."))
    if len(set(gefunden)) != len(gefunden):
        befunde.append(Befund(FEHLER, "bestleistungen", "eine Statistik kommt zweimal vor."))
    for b in eintraege:
        pfad = f"bestleistung '{b.get('statistik')}'"
        if not isinstance(b.get("rekordtafel"), bool):
            befunde.append(Befund(FEHLER, pfad, "'rekordtafel' muss ja oder nein sein."))
        if b.get("verlauf") is not True:
            befunde.append(Befund(FEHLER, pfad,
                                  "'verlauf' muss ja sein: alte Bestleistungen werden nie "
                                  "ueberschrieben, sondern als Verlauf gefuehrt."))
        if not isinstance(b.get("begruendung"), str) or len(b.get("begruendung", "")) < 40:
            befunde.append(Befund(FEHLER, pfad, "'begruendung' fehlt oder ist zu kurz."))
        if b.get("rekordtafel") is False and "keine bestleistung" not in (b.get("begruendung") or "").lower():
            befunde.append(Befund(FEHLER, pfad,
                                  "steht nicht auf der Rekordtafel, sagt in der Begruendung aber "
                                  "nicht ausdruecklich, dass es keine Bestleistung ist."))
    ohne_tafel = [b for b in eintraege if b.get("rekordtafel") is False]
    if len(ohne_tafel) != 1:
        befunde.append(Befund(WARNUNG, "bestleistungen",
                              f"{len(ohne_tafel)} Bestwerte ohne Rekordtafel. Erwartet ist genau "
                              f"einer: die hoechste Restschuld ist inhaltlich eine Warnmarke und "
                              f"keine Leistung."))
    return befunde


def pruefe_serien(daten: dict, kanon: dict, kanon_basis: dict | None = None,
                  eigene: set[str] | None = None) -> list[Befund]:
    """Alle Serien aus daten/kanon.json vorhanden, jede mit Abbruchereignissen aus dem Kanon."""
    befunde: list[Befund] = []
    basis = kanon_basis if kanon_basis else kanon
    erwartet = statistiken_der_art(basis, "serie")
    erlaubt = erwartet | (eigene or set())
    ereignisse = kanon_ids(kanon, "ereignisse")
    eintraege = [s for s in daten.get("serien", []) if isinstance(s, dict)]
    gefunden = [s.get("id") for s in eintraege]
    for sid in sorted(erwartet - set(gefunden)):
        befunde.append(Befund(FEHLER, "serien", f"Kanon-Statistik '{sid}' (Art serie) fehlt."))
    for sid in sorted(set(gefunden) - erlaubt):
        befunde.append(Befund(FEHLER, "serien", f"{sid!r} ist keine Kanon-Statistik der Art serie."))
    fremd = sorted(statistiken_der_art(kanon, "serie") - erlaubt)
    if fremd:
        befunde.append(Befund(HINWEIS, "serien",
                              f"{len(fremd)} Serien aus Vorschlagsdateien anderer Kapitel sind hier "
                              f"nicht gefuehrt: {', '.join(fremd)}. Sie gehoeren in das Kapitel, das "
                              f"sie eingebracht hat."))
    if len(set(gefunden)) != len(gefunden):
        befunde.append(Befund(FEHLER, "serien", "eine Serie kommt zweimal vor."))
    for s in eintraege:
        pfad = f"serie '{s.get('id')}'"
        ev = s.get("bricht_bei_ereignissen")
        if not isinstance(ev, list) or not ev:
            befunde.append(Befund(FEHLER, pfad, "'bricht_bei_ereignissen' fehlt oder ist leer."))
        else:
            for e in ev:
                if e not in ereignisse:
                    befunde.append(Befund(FEHLER, pfad, f"Abbruchereignis {e!r} steht nicht im Kanon."))
        if not isinstance(s.get("bricht_bei"), str) or len(s.get("bricht_bei", "")) < 15:
            befunde.append(Befund(FEHLER, pfad, "'bricht_bei' fehlt: der Abbruch muss in Worten stehen."))
        if s.get("bestlaenge_bleibt") is not True:
            befunde.append(Befund(FEHLER, pfad,
                                  "'bestlaenge_bleibt' muss ja sein: ein Abbruch darf die Bestlaenge "
                                  "nie loeschen (Rueckschlaege wirken zwei- bis dreimal so stark wie "
                                  "Fortschritt)."))
        if not isinstance(s.get("fairness"), str) or "loescht" not in (s.get("fairness") or ""):
            befunde.append(Befund(FEHLER, pfad, "'fairness' fehlt oder sagt nicht, was ein Abbruch loescht."))
    return befunde


# ----------------------------------------------------------- Ziele Tag/Woche

def pruefe_ziele(daten: dict, kanon: dict) -> list[Befund]:
    """Tages- und Wochenziele: Spieltage statt Echtzeit, abwaehlbar, ohne Strafe."""
    befunde: list[Befund] = []
    ziele = daten.get("ziele_tag_woche")
    if not isinstance(ziele, dict):
        return [Befund(FEHLER, "ziele_tag_woche", "fehlt.")]
    regeln = ziele.get("regeln")
    if not isinstance(regeln, list) or len(regeln) < 6:
        befunde.append(Befund(FEHLER, "ziele_tag_woche.regeln", "mindestens sechs Regeln verlangt."))
    else:
        text = " ".join(str(x) for x in regeln).lower()
        for wort, was in (("echtzeit", "Verbot von Echtzeitfenstern"),
                          ("abwaehlbar", "Abwahl ohne Folge"),
                          ("endlich", "endlicher, handgeschriebener Katalog")):
            if wort not in text:
                befunde.append(Befund(FEHLER, "ziele_tag_woche.regeln",
                                      f"{was} fehlt (Stichwort '{wort}')."))
    if not isinstance(ziele.get("semantik_zeitfenster"), str) \
            or "Echtzeit" not in ziele.get("semantik_zeitfenster", ""):
        befunde.append(Befund(FEHLER, "ziele_tag_woche.semantik_zeitfenster",
                              "fehlt: die Lesart eines Zeitfensters muss festgeschrieben sein."))
    for art, tage, mindestens in (("tagesziele", 1, 10), ("wochenziele", 7, 6)):
        liste = ziele.get(art)
        if not isinstance(liste, list) or len(liste) < mindestens:
            befunde.append(Befund(FEHLER, f"ziele_tag_woche.{art}",
                                  f"mindestens {mindestens} Ziele verlangt, gefunden "
                                  f"{len(liste) if isinstance(liste, list) else 0}."))
            continue
        ids = [z.get("id") for z in liste if isinstance(z, dict)]
        if len(set(ids)) != len(ids):
            befunde.append(Befund(FEHLER, f"ziele_tag_woche.{art}", "doppelte Ziel-ID."))
        for z in liste:
            pfad = f"{art} '{z.get('id') if isinstance(z, dict) else '?'}'"
            if not isinstance(z, dict):
                befunde.append(Befund(FEHLER, f"ziele_tag_woche.{art}", "Ziel ist kein Objekt."))
                continue
            bedingung = z.get("bedingung")
            if not isinstance(bedingung, dict) or bedingung.get("form") != "zeitfenster":
                befunde.append(Befund(FEHLER, pfad,
                                      "Bedingung muss ein Zeitfenster sein, damit sie wirklich nur "
                                      "diesen Tag oder diese Woche liest."))
            else:
                if bedingung.get("tage") != tage:
                    befunde.append(Befund(FEHLER, pfad,
                                          f"Zeitfenster muss 'tage': {tage} sein (Spieltage, nie "
                                          f"Echtzeit), gefunden {bedingung.get('tage')!r}."))
                if "markttage" in bedingung:
                    befunde.append(Befund(FEHLER, pfad, "Tages- und Wochenziele zaehlen Spieltage, nicht Markttage."))
            if z.get("abwaehlbar") is not True:
                befunde.append(Befund(FEHLER, pfad, "'abwaehlbar' muss ja sein (kein Pflichtgefuehl)."))
            if z.get("strafe_bei_verfehlen") != "keine":
                befunde.append(Befund(FEHLER, pfad,
                                      "'strafe_bei_verfehlen' muss 'keine' sein: ein nicht erreichtes "
                                      "Ziel wird nur nicht gezaehlt."))
            if z.get("belohnung") not in ("chronikeintrag", "keine"):
                befunde.append(Befund(FEHLER, pfad,
                                      f"Belohnung {z.get('belohnung')!r} ist nicht erlaubt; ein Ziel "
                                      f"gibt nie Geld."))
            if z.get("ebene") != ("tag" if tage == 1 else "woche"):
                befunde.append(Befund(FEHLER, pfad, f"'ebene' passt nicht zu {art}."))
    messung = ziele.get("messung")
    if not isinstance(messung, dict):
        befunde.append(Befund(FEHLER, "ziele_tag_woche.messung", "fehlt."))
    else:
        alle = kanon_ids(kanon, "statistiken")
        for sid in messung.get("statistiken", []) or []:
            if sid not in alle:
                befunde.append(Befund(FEHLER, "ziele_tag_woche.messung",
                                      f"Statistik {sid!r} steht nicht im Kanon."))
        if not isinstance(messung.get("zielwert_teilnahme_prozent"), (int, float)):
            befunde.append(Befund(FEHLER, "ziele_tag_woche.messung",
                                  "'zielwert_teilnahme_prozent' fehlt."))
    return befunde


# -------------------------------------------- Ergaenzungen wirklich benutzt

def pruefe_ergaenzungen_benutzt(daten: dict, basis: str) -> list[Befund]:
    """Jede Ergaenzung aus kanon_vorschlaege/k3_erfolge.json muss in erfolge.json vorkommen."""
    befunde: list[Befund] = []
    pfad = os.path.join(basis, VORSCHLAGS_ORDNER, VORSCHLAGSDATEI)
    zusatz, lesebefunde = lies_json(pfad)
    befunde.extend(Befund(FEHLER, VORSCHLAGSDATEI, b.text) for b in lesebefunde)
    if zusatz is None:
        return befunde
    erlaubt = ("ereignisse", "statistiken", "personen", "orte")
    for schluessel in zusatz:
        if schluessel.startswith("_") or schluessel in ("version", "regelversion", "stand", "kapitel"):
            continue
        if schluessel not in erlaubt:
            befunde.append(Befund(FEHLER, VORSCHLAGSDATEI,
                                  f"Schluessel {schluessel!r} ist in dieser Datei nicht erlaubt. "
                                  f"Erlaubt sind genau {', '.join(erlaubt)} - andere Schluessel "
                                  f"brechen kanon_lib.lade_kanon."))
    text = json.dumps(daten, ensure_ascii=False)
    for schluessel in ("ereignisse", "statistiken"):
        for eintrag in zusatz.get(schluessel, []) or []:
            if not isinstance(eintrag, dict):
                continue
            eid = eintrag.get("id")
            if not isinstance(eid, str):
                continue
            if f'"{eid}"' not in text:
                befunde.append(Befund(FEHLER, f"{VORSCHLAGSDATEI} '{eid}'",
                                      f"Ergaenzung wird in daten/erfolge.json nicht benutzt. Entweder "
                                      f"benutzen oder aus der Vorschlagsdatei entfernen - der Kanon "
                                      f"wird nicht um Vorrat erweitert."))
            if not isinstance(eintrag.get("_begruendung"), str) or len(eintrag.get("_begruendung", "")) < 60:
                befunde.append(Befund(FEHLER, f"{VORSCHLAGSDATEI} '{eid}'",
                                      "'_begruendung' fehlt oder ist zu kurz: jede Kanon-Ergaenzung "
                                      "muss sagen, warum sie noetig ist."))
    return befunde


# ----------------------------------------------------------------- Gesamtlauf

def pruefe_erfolge_datei(basis: str = ".") -> tuple[list[Befund], dict, dict]:
    """Alles pruefen. Rueckgabe: Befunde, die Erfolgsdaten, der Kanon."""
    befunde: list[Befund] = []
    kanon, kanon_befunde = lade_kanon_tolerant(basis)
    befunde.extend(kanon_befunde)
    daten, lesebefunde = lies_json(os.path.join(basis, ERFOLGE_DATEI))
    befunde.extend(lesebefunde)
    if daten is None:
        return befunde, {}, kanon
    if not kanon:
        befunde.append(Befund(FEHLER, "kanon.json", "Kanon nicht geladen; Pruefung abgebrochen."))
        return befunde, daten, kanon

    # Maßstab fuer Bestleistungen und Serien ist der Kanon selbst, nicht der zusammengefuehrte Stand.
    kanon_basis, _ = lies_json(os.path.join(basis, "daten", "kanon.json"))
    kanon_basis = kanon_basis if isinstance(kanon_basis, dict) else {}
    k3, _ = lies_json(os.path.join(basis, VORSCHLAGS_ORDNER, VORSCHLAGSDATEI))
    eigene_maxima: set[str] = set()
    eigene_serien: set[str] = set()
    if isinstance(k3, dict):
        for s in k3.get("statistiken", []) or []:
            if isinstance(s, dict) and isinstance(s.get("id"), str):
                if s.get("art") == "maximum":
                    eigene_maxima.add(s["id"])
                elif s.get("art") == "serie":
                    eigene_serien.add(s["id"])

    befunde.extend(pruefe_kopf(daten))
    befunde.extend(pruefe_sprachen(daten))
    befunde.extend(pruefe_gruppen(daten))
    befunde.extend(pruefe_erfolge(daten, kanon))
    befunde.extend(pruefe_bedingungen(daten, kanon))
    befunde.extend(pruefe_verteilung(daten))
    befunde.extend(pruefe_grauzone(daten))
    befunde.extend(pruefe_zaehlleitern(daten))
    befunde.extend(pruefe_sammlungen(daten, kanon))
    befunde.extend(pruefe_meisterschaft(daten, kanon))
    befunde.extend(pruefe_bestleistungen(daten, kanon, kanon_basis, eigene_maxima))
    befunde.extend(pruefe_serien(daten, kanon, kanon_basis, eigene_serien))
    befunde.extend(pruefe_ziele(daten, kanon))
    befunde.extend(pruefe_ergaenzungen_benutzt(daten, basis))
    return befunde, daten, kanon


def kennzahlen(daten: dict) -> list[str]:
    """Die Zahlen, die am Ende berichtet werden."""
    erfolge = [e for e in daten.get("erfolge", []) if isinstance(e, dict)]
    quoten = [e.get("erwartete_quote_prozent") for e in erfolge
              if isinstance(e.get("erwartete_quote_prozent"), (int, float))
              and not isinstance(e.get("erwartete_quote_prozent"), bool)]
    leiter = [e for e in erfolge if e.get("zaehlleiter")]
    grauzone = [e for e in erfolge if e.get("grauzone")]
    verborgen = [e for e in erfolge if e.get("verborgen")]
    kern = [e for e in erfolge if e.get("kernauswahl")]
    zeilen = [
        f"Erfolge: {len(erfolge)}",
        f"Gruppen: {len(daten.get('gruppen', []))}",
        f"Kernauswahl: {len(kern)}",
        f"Median der erwarteten Quoten: {median(quoten):.1f} Prozent",
        f"hoechste / niedrigste Quote: {max(quoten) if quoten else 0} / {min(quoten) if quoten else 0} Prozent",
        f"Erfolge ab 50 Prozent: {sum(1 for q in quoten if q >= 50)}",
        f"Erfolge unter 5 Prozent: {sum(1 for q in quoten if q < 5)}",
        f"Leiterstufen: {len(leiter)} ({100.0 * len(leiter) / (len(erfolge) or 1):.1f} Prozent)",
        f"Grauzonen-Erfolge: {len(grauzone)}",
        f"verborgene Erfolge: {len(verborgen)}",
        f"Sammelachsen: {len(daten.get('sammlungen', []))}",
        f"Einlagestellen: {sum(len(s.get('einlagestellen', [])) for s in daten.get('sammlungen', []) if isinstance(s, dict))}",
        f"Meisterschaftsbereiche: {len(daten.get('meisterschaftsstufen', []))}",
        f"Meisterschaftsstufen: {sum(len(m.get('stufen', [])) for m in daten.get('meisterschaftsstufen', []) if isinstance(m, dict))}",
        f"Bestleistungen: {len(daten.get('bestleistungen', []))}",
        f"Serien: {len(daten.get('serien', []))}",
        f"Tagesziele: {len((daten.get('ziele_tag_woche') or {}).get('tagesziele', []))}",
        f"Wochenziele: {len((daten.get('ziele_tag_woche') or {}).get('wochenziele', []))}",
    ]
    return zeilen


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Erfolgs- und Sammlungsdaten pruefen (daten/erfolge.json).")
    p.add_argument("--basis",
                   default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                   help="Projektordner (Standard: der Ordner ueber tools/, unabhaengig vom Aufrufort)")
    p.add_argument("--kurz", action="store_true", help="nur die Ergebniszeilen ausgeben")
    p.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    args = p.parse_args(argv)

    befunde, daten, kanon = pruefe_erfolge_datei(args.basis)
    fehler = [b for b in befunde if b.stufe == FEHLER]
    warnungen = [b for b in befunde if b.stufe == WARNUNG]
    hinweise = [b for b in befunde if b.stufe == HINWEIS]

    if not args.kurz:
        print("Pruefung der Erfolge –", "Regelversion:", daten.get("regelversion", "?"),
              "| Stand:", daten.get("stand", "?"),
              "| Kanon:", kanon.get("regelversion", "nicht geladen"))
        print("-" * 100)
        if daten:
            for zeile in kennzahlen(daten):
                print("  " + zeile)
            quellen = kanon.get("_vorschlagsdateien") or []
            print("  Vorschlagsdateien im Kanon:", ", ".join(quellen) if quellen else "keine")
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
