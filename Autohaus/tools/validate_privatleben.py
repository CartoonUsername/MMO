#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer daten/privatleben.json (Kapitel K5: Privatleben, Erholung und Charakter).

Was dieses Skript prueft:
  1. Datei: echtes UTF-8, LF, gueltiges JSON, Kopffelder (kapitel K5, version, regelversion, stand).
  2. IDs: eindeutig je Liste und nach der Kanon-Konvention (a-z, 0-9, Unterstrich, max. 48 Zeichen).
  3. Verweise gegen den Kanon (mit allen Vorschlagsdateien) und gegen daten/welt.json:
     Orte, Personen, Beziehungsarten, Erholungszustaende, Haendlerraenge, Jahreskalender.
  4. Bedingungen: jede Bedingung (Erfolge, Voraussetzungen, Szenenausloeser) nach trigger_schema
     mit kanon_lib.pruefe_trigger; dazu die Filterwerte gegen die Aufzaehlungen dieser Datei, gegen
     Personen, Orte, Wohnstufen, Privatausgaben, Szenen und den Jahreskalender.
  5. Erfolge: dieselben Pflichtfelder wie daten/erfolge.json, Gruppe und Zeitpunkt aus erfolge.json,
     keine ID-Kollision mit erfolge.json, keine wortgleiche Bedingung, keine Zaehlleiter (zwei
     Erfolge, die sich nur in einer Zahl unterscheiden), 20 bis 30 Stueck.
  6. Erholung: die Wirkung je Zustand stimmt mit daten/verhandlung.json ueberein, liegt in der
     K9-Spanne, und die SUMME ALLER ERHOLUNGSWIRKUNGEN bleibt unter den benannten Obergrenzen.
     Dafuer wird der Zustandsautomat fuer jede Wohnstufe, jeden Modus und jede Wochenstrategie
     deterministisch nachgerechnet (Spitzenwirkung, Freizeitvorsprung, Pflicht-Ruheabende,
     Dauerarbeitsnachteil). Die Werte werden ausgegeben.
  7. Geld: keine Privatausgabe, kein Hobby, keine Wohnstufe bringt Geld ein; Rueckfluesse nie
     hoeher als der Einsatz; keine Erholungszuschlaege ausserhalb der Zustaende; das Beispiel zur
     Kapitalbindung des eigenen Wagens wird nachgerechnet; die Privatkasse traegt jede Wohnstufe
     ab ihrem Mindestrang ohne Schulden.
  8. Beziehungen: drei Kernfiguren (F12), drei Stufen je Figur, Kernfiguren ohne Privatausgabe und
     ohne Wohnstufe erreichbar.

Befundstufen wie in den anderen Pruefern: FEHLER (Exit 1), WARNUNG (Exit 0, mit --streng 1), HINWEIS.

Aufruf:
    python3 tools/validate_privatleben.py              # alles pruefen, mit Tabellen
    python3 tools/validate_privatleben.py --kurz       # nur Befunde und Ergebniszeile
    python3 tools/validate_privatleben.py --streng     # Warnungen zaehlen wie Fehler
    python3 tools/validate_privatleben.py --basis /pfad

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import itertools
import json
import os
import re
import statistics
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import ID_MUSTER, KanonFehler, lade_kanon, pruefe_kanon, pruefe_trigger  # noqa: E402

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

DATEI = os.path.join("daten", "privatleben.json")
WELT_DATEI = os.path.join("daten", "welt.json")
ERFOLGE_DATEI = os.path.join("daten", "erfolge.json")
VERHANDLUNG_DATEI = os.path.join("daten", "verhandlung.json")
BETRIEB_DATEI = os.path.join("daten", "betrieb.json")
PREISMODELL_DATEI = os.path.join("daten", "preismodell.json")
K5_VORSCHLAG = "k5_privatleben.json"

KOPFFELDER = ("kapitel", "version", "regelversion", "stand", "_hinweis", "_status")
LISTEN = ("wohnstufen", "beziehungen", "hobbys", "privatausgaben", "erfolge_privat")

PFLICHTFELDER_ERFOLG = ("id", "name_de", "name_en", "beschreibung_de", "beschreibung_en", "gruppe",
                        "bedingung", "erwartete_quote_prozent", "verborgen", "zeitpunkt",
                        "steam_icon_hinweis", "begruendung", "kernauswahl")
ERFOLGE_MIN, ERFOLGE_MAX = 20, 30
VERBORGEN_ERLAUBT = ("geschichte", "kuriositaeten")
MAX_EREIGNIS_ANZAHL = 3          # keine Mengenleiter im Privatleben
MAX_ZAEHLER_MIN = 10             # Statistik-Zaehler mit hoeherem Mindestwert waeren Grind
MAX_WOHNERFOLGE = 4              # so viele Erfolge duerfen einen Umzug oder Ausbau verlangen
STEAM_GRENZE = 100

K9_INSPEKTION_SPANNE = (-20, 0)  # K9: Erschoepfung kostet 10 bis 20 Punkte, nie ein Bonus
KERNFIGUREN_ANZAHL = 3           # F12: drei Personen im Minimalmodell
STUFEN = (1, 2, 3)

# Filterschluessel, deren Wert eine Person-ID sein muss.
PERSONEN_SCHLUESSEL = ("person", "begleitung", "zugunsten_von", "vertretung", "helfer", "nachfolger")
ORTS_SCHLUESSEL = ("ort", "nach_ort", "von_ort")

# Wendungen, die auf Geld- oder Spielstaerkewirkung hindeuten (in Wirkungstexten verboten).
WIRKUNG_VERBOTEN = ("mehr geld", "mehr gewinn", "mehr marge", "hoehere preise", "besseren preis",
                    "besserer preis", "rabatt", "erhoeht den preis", "senkt den preis",
                    "hoeherer marktwert", "mehr kunden", "schneller verkauft", "zusaetzliche einnahme",
                    "bringt geld")
GELD_EIN_SCHLUESSEL = ("ertrag", "einnahme", "gewinn", "erloes_eur", "rueckzahlung_eur")

WOCHENTAGE = 7
WERKTAGE = 6          # Montag bis Samstag werden gemittelt
EINSCHWINGEN_WOCHEN = 4
MESSWOCHEN = 8


class Befund:
    """Ein Befund mit Stufe, Ort in der Datei und Text."""

    def __init__(self, stufe: str, pfad: str, text: str) -> None:
        self.stufe = stufe
        self.pfad = pfad
        self.text = text

    def __str__(self) -> str:
        return f"[{self.stufe}] {self.pfad}: {self.text}"

    __repr__ = __str__


# --------------------------------------------------------------------------- laden

def lies_json_roh(pfad: str) -> tuple[object | None, list[Befund]]:
    """Datei lesen, UTF-8 und LF pruefen, JSON parsen."""
    befunde: list[Befund] = []
    try:
        with open(pfad, "rb") as f:
            roh = f.read()
    except OSError as e:
        return None, [Befund(FEHLER, pfad, f"nicht lesbar ({e}).")]
    try:
        text = roh.decode("utf-8")
    except UnicodeDecodeError as e:
        return None, [Befund(FEHLER, pfad, f"kein gueltiges UTF-8 ({e}).")]
    if "\r" in text:
        befunde.append(Befund(FEHLER, pfad, "enthaelt CR - verlangt ist LF als Zeilenende."))
    if text.startswith("﻿"):
        befunde.append(Befund(FEHLER, pfad, "beginnt mit BOM."))
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        return None, befunde + [Befund(FEHLER, pfad, f"kein gueltiges JSON ({e}).")]
    return daten, befunde


def lies_optional(basis: str, relativ: str) -> dict | None:
    pfad = os.path.join(basis, relativ)
    if not os.path.exists(pfad):
        return None
    try:
        with open(pfad, "r", encoding="utf-8") as f:
            daten = json.load(f)
    except (OSError, json.JSONDecodeError):
        return None
    return daten if isinstance(daten, dict) else None


def ids(liste, feld: str = "id") -> set:
    return {e.get(feld) for e in (liste or []) if isinstance(e, dict) and e.get(feld) is not None}


# ------------------------------------------------------------------ kleine Werkzeuge

def alle_ereignisformen(bedingung):
    """Alle Unterbedingungen der Form 'ereignis' rekursiv liefern."""
    if isinstance(bedingung, list):
        for b in bedingung:
            yield from alle_ereignisformen(b)
        return
    if not isinstance(bedingung, dict):
        return
    if bedingung.get("form") == "ereignis":
        yield bedingung
    for schluessel in ("bedingungen", "bedingung"):
        if schluessel in bedingung:
            yield from alle_ereignisformen(bedingung[schluessel])


def alle_statistikformen(bedingung):
    if isinstance(bedingung, list):
        for b in bedingung:
            yield from alle_statistikformen(b)
        return
    if not isinstance(bedingung, dict):
        return
    if bedingung.get("form") == "statistik":
        yield bedingung
    for schluessel in ("bedingungen", "bedingung"):
        if schluessel in bedingung:
            yield from alle_statistikformen(bedingung[schluessel])


def signatur(bedingung) -> str:
    """Bedingung mit allen Zahlen ersetzt - zwei Erfolge mit gleicher Signatur sind eine Leiter."""
    def ersetze(x):
        if isinstance(x, bool):
            return x
        if isinstance(x, (int, float)):
            return "#"
        if isinstance(x, dict):
            return {k: ersetze(v) for k, v in sorted(x.items())}
        if isinstance(x, list):
            return [ersetze(v) for v in x]
        return x
    return json.dumps(ersetze(bedingung), sort_keys=True, ensure_ascii=True)


def kanonisch(bedingung) -> str:
    return json.dumps(bedingung, sort_keys=True, ensure_ascii=True)


# --------------------------------------------------------------------------- Kopf und IDs

def pruefe_kopf(daten: dict) -> list[Befund]:
    befunde = []
    for feld in KOPFFELDER:
        if feld not in daten:
            befunde.append(Befund(FEHLER, "kopf", f"Feld '{feld}' fehlt."))
    if daten.get("kapitel") != "K5":
        befunde.append(Befund(FEHLER, "kopf", f"kapitel muss 'K5' sein, ist {daten.get('kapitel')!r}."))
    for liste in LISTEN:
        if not isinstance(daten.get(liste), list) or not daten.get(liste):
            befunde.append(Befund(FEHLER, liste, "fehlt oder ist leer."))
    for block in ("spielfigur", "privatkasse", "erholung", "eigenes_fahrzeug", "lebensweg", "aufzaehlungen"):
        if not isinstance(daten.get(block), dict):
            befunde.append(Befund(FEHLER, block, "Block fehlt oder ist kein Objekt."))
    return befunde


def pruefe_ids(daten: dict) -> list[Befund]:
    befunde = []
    for liste, feld in (("wohnstufen", "id"), ("hobbys", "id"), ("privatausgaben", "id"),
                        ("erfolge_privat", "id"), ("beziehungen", "figur")):
        gesehen = set()
        for i, e in enumerate(daten.get(liste) or []):
            if not isinstance(e, dict):
                befunde.append(Befund(FEHLER, f"{liste}[{i}]", "Eintrag ist kein Objekt."))
                continue
            eid = e.get(feld)
            if not isinstance(eid, str) or not ID_MUSTER.match(eid):
                befunde.append(Befund(FEHLER, f"{liste}[{i}]", f"ID {eid!r} verstoesst gegen die Konvention."))
            elif eid in gesehen:
                befunde.append(Befund(FEHLER, f"{liste}[{i}]", f"doppelte ID {eid!r}."))
            gesehen.add(eid)
    szenen = set()
    for b in daten.get("beziehungen") or []:
        for s in (b.get("entwicklung") or []) if isinstance(b, dict) else []:
            sid = s.get("szene") if isinstance(s, dict) else None
            if not isinstance(sid, str) or not ID_MUSTER.match(sid):
                befunde.append(Befund(FEHLER, f"beziehung '{b.get('figur')}'", f"Szenen-ID {sid!r} ungueltig."))
            elif sid in szenen:
                befunde.append(Befund(FEHLER, f"beziehung '{b.get('figur')}'", f"Szenen-ID {sid!r} doppelt."))
            szenen.add(sid)
    return befunde


# ------------------------------------------------------------------------ Bedingungen

class Kontext:
    """Alles, wogegen Filterwerte geprueft werden."""

    def __init__(self, daten: dict, kanon: dict, welt: dict | None) -> None:
        self.personen = ids(kanon.get("personen"))
        self.orte = ids(kanon.get("orte"))
        self.raenge = ids(kanon.get("haendlerraenge"))
        self.zustaende = ids(kanon.get("erholungszustaende"))
        self.wohnstufen = ids(daten.get("wohnstufen"))
        self.ausgaben = ids(daten.get("privatausgaben"))
        self.szenen = {s.get("szene") for b in daten.get("beziehungen") or [] if isinstance(b, dict)
                       for s in b.get("entwicklung") or [] if isinstance(s, dict)}
        self.kalender = ids((welt or {}).get("jahreskalender"))
        self.aufz = {k: v for k, v in (daten.get("aufzaehlungen") or {}).items()
                     if not k.startswith("_") and isinstance(v, list)}


def pruefe_filterwerte(bedingung, ctx: Kontext, pfad: str) -> list[Befund]:
    befunde = []
    for form in alle_ereignisformen(bedingung):
        eid = form.get("ereignis")
        filt = form.get("filter") or {}
        if not isinstance(filt, dict):
            continue
        anzahl = form.get("anzahl")
        if isinstance(anzahl, int) and not isinstance(anzahl, bool) and anzahl > MAX_EREIGNIS_ANZAHL \
                and pfad.startswith("erfolg"):
            befunde.append(Befund(FEHLER, pfad, f"'{eid}' verlangt anzahl {anzahl}: im Privatleben "
                                                f"hoechstens {MAX_EREIGNIS_ANZAHL} - keine Mengenleiter."))
        for schluessel, wert in filt.items():
            liste = ctx.aufz.get(f"{eid}.{schluessel}")
            if liste is not None and wert not in liste:
                befunde.append(Befund(FEHLER, pfad, f"Filter {schluessel}={wert!r} von '{eid}' steht nicht in "
                                                    f"aufzaehlungen['{eid}.{schluessel}']."))
            if schluessel in PERSONEN_SCHLUESSEL and isinstance(wert, str) and wert not in ctx.personen:
                befunde.append(Befund(FEHLER, pfad, f"Filter {schluessel}={wert!r}: keine Person im Kanon."))
            if schluessel in ORTS_SCHLUESSEL and isinstance(wert, str) and wert not in ctx.orte:
                befunde.append(Befund(FEHLER, pfad, f"Filter {schluessel}={wert!r}: kein Ort im Kanon."))
            if schluessel == "rang" and ctx.raenge and wert not in ctx.raenge:
                befunde.append(Befund(FEHLER, pfad, f"Filter rang={wert!r}: kein Haendlerrang im Kanon."))
            if eid == "wohnstufe_erreicht" and schluessel == "stufe" and wert not in ctx.wohnstufen:
                befunde.append(Befund(FEHLER, pfad, f"Filter stufe={wert!r}: keine Wohnstufe."))
            if eid == "privatausgabe_getaetigt" and schluessel == "ausgabe" and wert not in ctx.ausgaben:
                befunde.append(Befund(FEHLER, pfad, f"Filter ausgabe={wert!r}: keine Privatausgabe."))
            if eid == "szene_gespielt" and schluessel == "szene" and wert not in ctx.szenen:
                befunde.append(Befund(FEHLER, pfad, f"Filter szene={wert!r}: keine Szene in beziehungen."))
            if eid == "stadtfest_besucht" and schluessel == "kennung" and ctx.kalender and wert not in ctx.kalender:
                befunde.append(Befund(FEHLER, pfad, f"Filter kennung={wert!r}: nicht im Jahreskalender (welt.json)."))
            if eid == "beziehungsstufe_erreicht" and schluessel == "stufe" and wert not in STUFEN:
                befunde.append(Befund(FEHLER, pfad, f"Filter stufe={wert!r}: Beziehungsstufen sind 1 bis 3."))
    return befunde


def alle_bedingungen(daten: dict):
    """(pfad, bedingung) fuer jede Bedingung in der Datei."""
    for w in daten.get("wohnstufen") or []:
        if isinstance(w, dict) and w.get("voraussetzung") is not None:
            yield f"wohnstufe '{w.get('id')}'.voraussetzung", w["voraussetzung"]
    for b in daten.get("beziehungen") or []:
        if not isinstance(b, dict):
            continue
        for s in b.get("entwicklung") or []:
            if isinstance(s, dict) and s.get("ausloeser") is not None:
                yield f"beziehung '{b.get('figur')}' stufe {s.get('stufe')}.ausloeser", s["ausloeser"]
    for a in daten.get("privatausgaben") or []:
        if isinstance(a, dict) and a.get("voraussetzung") is not None:
            yield f"privatausgabe '{a.get('id')}'.voraussetzung", a["voraussetzung"]
    lw = daten.get("lebensweg") or {}
    if isinstance(lw, dict) and lw.get("voraussetzung") is not None:
        yield "lebensweg.voraussetzung", lw["voraussetzung"]
    for e in daten.get("erfolge_privat") or []:
        if isinstance(e, dict):
            yield f"erfolg '{e.get('id')}'", e.get("bedingung")


def pruefe_bedingungen(daten: dict, kanon: dict, welt: dict | None) -> list[Befund]:
    befunde = []
    ctx = Kontext(daten, kanon, welt)
    for pfad, bedingung in alle_bedingungen(daten):
        for text in pruefe_trigger(bedingung, kanon, "bedingung"):
            befunde.append(Befund(FEHLER, pfad, text))
        befunde.extend(pruefe_filterwerte(bedingung, ctx, pfad))
    return befunde


# ------------------------------------------------------------------------------ Erfolge

def pruefe_erfolge(daten: dict, kanon: dict, erfolge_k3: dict | None) -> list[Befund]:
    befunde = []
    erfolge = [e for e in daten.get("erfolge_privat") or [] if isinstance(e, dict)]
    if not ERFOLGE_MIN <= len(erfolge) <= ERFOLGE_MAX:
        befunde.append(Befund(FEHLER, "erfolge_privat", f"{len(erfolge)} Erfolge, verlangt {ERFOLGE_MIN} bis {ERFOLGE_MAX}."))
    gruppen = ids((erfolge_k3 or {}).get("gruppen")) or {"privatleben"}
    zeitpunkte = ids((erfolge_k3 or {}).get("zeitpunkte"))
    k3 = [e for e in (erfolge_k3 or {}).get("erfolge") or [] if isinstance(e, dict)]
    k3_ids = {e.get("id") for e in k3}
    k3_bed = {kanonisch(e.get("bedingung")): e.get("id") for e in k3}
    statistik_art = {s.get("id"): s.get("art") for s in kanon.get("statistiken") or [] if isinstance(s, dict)}
    signaturen: dict[str, str] = {}
    for e in erfolge:
        pfad = f"erfolg '{e.get('id')}'"
        for feld in PFLICHTFELDER_ERFOLG:
            if feld not in e:
                befunde.append(Befund(FEHLER, pfad, f"Pflichtfeld '{feld}' fehlt."))
        if e.get("id") in k3_ids:
            befunde.append(Befund(FEHLER, pfad, "ID kollidiert mit daten/erfolge.json."))
        if e.get("gruppe") not in gruppen:
            befunde.append(Befund(FEHLER, pfad, f"Gruppe {e.get('gruppe')!r} steht nicht in erfolge.json gruppen."))
        if zeitpunkte and e.get("zeitpunkt") not in zeitpunkte:
            befunde.append(Befund(FEHLER, pfad, f"Zeitpunkt {e.get('zeitpunkt')!r} steht nicht in erfolge.json zeitpunkte."))
        if e.get("verborgen") is True and e.get("gruppe") not in VERBORGEN_ERLAUBT:
            befunde.append(Befund(FEHLER, pfad, "verborgen ist nur fuer Geschichte und Kuriositaeten erlaubt."))
        if not isinstance(e.get("verborgen"), bool) or not isinstance(e.get("kernauswahl"), bool):
            befunde.append(Befund(FEHLER, pfad, "'verborgen' und 'kernauswahl' muessen ja/nein sein."))
        q = e.get("erwartete_quote_prozent")
        if isinstance(q, bool) or not isinstance(q, (int, float)) or not 0 < q <= 100:
            befunde.append(Befund(FEHLER, pfad, f"erwartete_quote_prozent {q!r} ungueltig."))
        for sprache in ("name_de", "name_en", "beschreibung_de", "beschreibung_en", "steam_icon_hinweis"):
            if not isinstance(e.get(sprache), str) or not e.get(sprache, "").strip():
                befunde.append(Befund(FEHLER, pfad, f"'{sprache}' fehlt oder ist leer."))
        begr = e.get("begruendung")
        if not isinstance(begr, str) or len(begr.strip()) < 80:
            befunde.append(Befund(FEHLER, pfad, "begruendung fehlt oder ist kuerzer als 80 Zeichen."))
        elif "bindet" not in begr and "binde" not in begr:
            befunde.append(Befund(WARNUNG, pfad, "begruendung sagt nicht ausdruecklich, warum der Erfolg bindet."))
        bed = e.get("bedingung")
        if kanonisch(bed) in k3_bed:
            befunde.append(Befund(FEHLER, pfad, f"wortgleiche Bedingung wie K3-Erfolg '{k3_bed[kanonisch(bed)]}' - Doppelung."))
        sig = signatur(bed)
        if sig in signaturen:
            befunde.append(Befund(FEHLER, pfad, f"unterscheidet sich von '{signaturen[sig]}' nur in einer Zahl - Zaehlleiter."))
        signaturen.setdefault(sig, e.get("id"))
        for st in alle_statistikformen(bed):
            if statistik_art.get(st.get("statistik")) == "zaehler" and isinstance(st.get("min"), (int, float)) \
                    and st["min"] > MAX_ZAEHLER_MIN:
                befunde.append(Befund(FEHLER, pfad, f"Zaehler '{st.get('statistik')}' ab {st['min']}: "
                                                    f"hoechstens {MAX_ZAEHLER_MIN} im Privatleben."))
    wohn = [e.get("id") for e in erfolge
            if any(f.get("ereignis") in ("wohnung_gewechselt", "wohnstufe_erreicht")
                   for f in alle_ereignisformen(e.get("bedingung")))]
    if len(wohn) > MAX_WOHNERFOLGE:
        befunde.append(Befund(FEHLER, "erfolge_privat", f"{len(wohn)} Erfolge verlangen Umzug oder Ausbau "
                                                        f"({', '.join(wohn)}); hoechstens {MAX_WOHNERFOLGE}, "
                                                        f"sonst wird Wohnen zur Pflicht."))
    kosten = [e.get("id") for e in erfolge if any(f.get("ereignis") == "privatausgabe_getaetigt"
                                                  for f in alle_ereignisformen(e.get("bedingung")))]
    befunde.append(Befund(HINWEIS, "erfolge_privat", f"{len(wohn)} Erfolge brauchen Umzug/Ausbau, "
                                                     f"{len(kosten)} eine Privatausgabe ({', '.join(kosten)})."))
    return befunde


def erfolg_kennzahlen(daten: dict, erfolge_k3: dict | None) -> list[str]:
    erfolge = [e for e in daten.get("erfolge_privat") or [] if isinstance(e, dict)]
    quoten = [e.get("erwartete_quote_prozent") for e in erfolge if isinstance(e.get("erwartete_quote_prozent"), (int, float))]
    zeilen = []
    if quoten:
        zeilen.append(f"Erfolge K5: {len(erfolge)}, Median {statistics.median(quoten):.1f} %, "
                      f"Spanne {min(quoten)} bis {max(quoten)} %, Kernauswahl {sum(1 for e in erfolge if e.get('kernauswahl'))}, "
                      f"Steam-Hauptset-Vorschlag {sum(1 for e in erfolge if e.get('steam_hauptset_vorschlag'))}.")
    k3 = [e for e in (erfolge_k3 or {}).get("erfolge") or [] if isinstance(e, dict)]
    if k3:
        alle = [e.get("erwartete_quote_prozent") for e in k3] + quoten
        steam = len(k3) + sum(1 for e in erfolge if e.get("steam_hauptset_vorschlag"))
        priv = sum(1 for e in k3 if e.get("gruppe") == "privatleben")
        zeilen.append(f"Zusammen mit K3: {len(k3) + len(erfolge)} Erfolge im Erfolgsbuch, Median {statistics.median(alle):.1f} %, "
                      f"Privatleben {priv} + {len(erfolge)} = {priv + len(erfolge)}; Steam-Hauptset bei Vorschlag "
                      f"{steam} (Grenze vor Pruefung {STEAM_GRENZE}).")
    return zeilen


# ------------------------------------------------------------------------------ Erholung

def zustand_wirkung(z: dict) -> tuple[float, float]:
    w = z.get("wirkung") or {}
    return float(w.get("verhandlung_zugestaendnisbudget_pp", 0)), float(w.get("inspektion_erkennbarkeit_pp", 0))


def wirkung_je_rang(erholung: dict) -> dict[int, float]:
    """Rang (-2..1) -> Summe der Wirkung in Prozentpunkten (Verhandlung + Inspektion)."""
    tabelle = {}
    for z in erholung.get("zustaende") or []:
        if isinstance(z, dict) and isinstance(z.get("rang"), int):
            v, i = zustand_wirkung(z)
            tabelle[z["rang"]] = v + i
    return tabelle


def simuliere(woche: str, wohn: dict, wirkung: dict[int, float], untergrenze: int = -2,
              wochen: int = EINSCHWINGEN_WOCHEN + MESSWOCHEN) -> float:
    """Mittlere Erholungswirkung (Prozentpunkte) an Werktagen fuer eine Wochenstrategie.

    Regeln wie in privatleben.json erholung.uebergaenge: Arbeitsabende verlaengern die Kette, bei
    Laenge 2 faellt 'ausgeruht' auf 'normal', bei den Schwellen der Wohnstufe je eine Stufe tiefer.
    Ruheabende setzen die Kette zurueck und heben eine Stufe; 'ausgeruht' erst nach so vielen
    Ruheabenden in Folge, wie die Wohnstufe verlangt. Der neue Zustand gilt fuer den naechsten Tag.
    """
    if untergrenze >= 0:
        return wirkung.get(0, 0.0)
    a_bis = int(wohn["arbeitsabende_bis_angespannt"])
    e_bis = int(wohn["arbeitsabende_bis_erschoepft"])
    r_bis = int(wohn["ruheabende_fuer_ausgeruht"])
    oben = max(wirkung) if wirkung else 1
    s, kette, ruhe = 0, 0, 0
    werte = []
    for w in range(wochen):
        for tag in range(WOCHENTAGE):
            if tag < WERKTAGE and w >= EINSCHWINGEN_WOCHEN:
                werte.append(wirkung.get(s, 0.0))
            if woche[tag] == "A":
                kette += 1
                ruhe = 0
                if kette == 2 and s == oben:
                    s = 0
                if kette == a_bis:
                    s = max(s - 1, untergrenze)
                if kette == e_bis:
                    s = max(s - 1, untergrenze)
            else:
                kette = 0
                ruhe += 1
                deckel = oben if ruhe >= r_bis else 0
                s = min(s + 1, max(deckel, s))
    return sum(werte) / len(werte) if werte else 0.0


def pflicht_ruheabende(wohn: dict, wirkung: dict[int, float], untergrenze: int) -> int:
    """Kleinste Zahl freier Abende Montag bis Samstag (Sonntag ist frei), mit der das Mittel >= 0 ist."""
    for anzahl in range(WERKTAGE + 1):
        for frei in itertools.combinations(range(WERKTAGE), anzahl):
            woche = "".join("R" if t in frei else "A" for t in range(WERKTAGE)) + "R"
            if simuliere(woche, wohn, wirkung, untergrenze) >= -1e-9:
                return anzahl
    return WERKTAGE + 1


def erholung_rechnung(daten: dict) -> dict:
    """Alle Kennzahlen der Erholung: je Wohnstufe und Modus die Strategiewerte und Grenzen."""
    erholung = daten.get("erholung") or {}
    wirkung = wirkung_je_rang(erholung)
    strategien = {s["id"]: s["woche"] for s in erholung.get("strategien_zur_pruefung") or []
                  if isinstance(s, dict) and isinstance(s.get("woche"), str)}
    modi = {m["id"]: m.get("untergrenze_rang", -2) for m in erholung.get("modi") or [] if isinstance(m, dict)}
    zuschlaege = 0.0
    for liste in ("wohnstufen", "hobbys", "privatausgaben"):
        for e in daten.get(liste) or []:
            if not isinstance(e, dict):
                continue
            z = (e.get("wirkung") or {}).get("zuschlag_pp", 0) if isinstance(e.get("wirkung"), dict) else e.get("zuschlag_pp", 0)
            zuschlaege += abs(float(z or 0))
    spitze = (max(wirkung.values()) - wirkung.get(0, 0.0) if wirkung else 0.0) + zuschlaege
    ergebnis = {"spitzenwirkung_pp": spitze, "zuschlaege_pp": zuschlaege, "tabellen": {}}
    for wohn in daten.get("wohnstufen") or []:
        if not isinstance(wohn, dict) or not isinstance(wohn.get("wirkung"), dict):
            continue
        for modus, unten in modi.items():
            werte = {sid: simuliere(w, wohn["wirkung"], wirkung, unten) for sid, w in strategien.items()}
            werte["_pflicht"] = pflicht_ruheabende(wohn["wirkung"], wirkung, unten)
            ergebnis["tabellen"][(wohn["id"], modus)] = werte
    return ergebnis


def pruefe_erholung(daten: dict, kanon: dict, verhandlung: dict | None) -> tuple[list[Befund], dict]:
    befunde = []
    erholung = daten.get("erholung") or {}
    zustaende = [z for z in erholung.get("zustaende") or [] if isinstance(z, dict)]
    kanon_z = ids(kanon.get("erholungszustaende"))
    if ids(zustaende) != kanon_z:
        befunde.append(Befund(FEHLER, "erholung.zustaende", f"IDs {sorted(ids(zustaende))} weichen vom Kanon {sorted(kanon_z)} ab."))
    raenge = sorted(z.get("rang") for z in zustaende if isinstance(z.get("rang"), int))
    if raenge != [-2, -1, 0, 1]:
        befunde.append(Befund(FEHLER, "erholung.zustaende", f"Raenge muessen -2, -1, 0, 1 sein, sind {raenge}."))
    for z in zustaende:
        v, i = zustand_wirkung(z)
        pfad = f"erholung.zustand '{z.get('id')}'"
        if not K9_INSPEKTION_SPANNE[0] <= i <= K9_INSPEKTION_SPANNE[1]:
            befunde.append(Befund(FEHLER, pfad, f"Inspektion {i} pp liegt ausserhalb der K9-Spanne {K9_INSPEKTION_SPANNE}."))
        grenze = z.get("obergrenze_betrag_pp")
        if not isinstance(grenze, (int, float)) or abs(v + i) > grenze + 1e-9:
            befunde.append(Befund(FEHLER, pfad, f"Wirkung zusammen {v + i:+.0f} pp ueberschreitet obergrenze_betrag_pp {grenze!r}."))
        if z.get("id") == "normal" and (v != 0 or i != 0):
            befunde.append(Befund(FEHLER, pfad, "'normal' ist der Bezugspunkt und muss 0 sein."))
    # Abgleich mit K2
    k2 = finde_schluessel(verhandlung, "erholungswirkung") if verhandlung else None
    if isinstance(k2, dict):
        for z in zustaende:
            ref = k2.get(z.get("id"))
            if not isinstance(ref, dict):
                befunde.append(Befund(FEHLER, f"erholung.zustand '{z.get('id')}'", "fehlt in verhandlung.json erholungswirkung."))
                continue
            soll = round((float(ref.get("zugestaendnisbudget_faktor", 1.0)) - 1.0) * 100)
            v, _ = zustand_wirkung(z)
            if round(v) != soll:
                befunde.append(Befund(FEHLER, f"erholung.zustand '{z.get('id')}'",
                                      f"Verhandlung {v:+.0f} pp, verhandlung.json sagt {soll:+d} pp."))
            if "falsche_antwort_markiert" in ref and (z.get("wirkung") or {}).get("falsche_antwort_markiert") != ref["falsche_antwort_markiert"]:
                befunde.append(Befund(FEHLER, f"erholung.zustand '{z.get('id')}'", "falsche_antwort_markiert weicht von verhandlung.json ab."))
    elif verhandlung is not None:
        befunde.append(Befund(WARNUNG, "erholung", "verhandlung.json hat keinen Block 'erholungswirkung' - Abgleich mit K2 entfaellt."))
    else:
        befunde.append(Befund(HINWEIS, "erholung", "verhandlung.json nicht vorhanden - Abgleich mit K2 entfaellt."))

    # Wohnstufen-Parameter
    for w in daten.get("wohnstufen") or []:
        ww = (w or {}).get("wirkung") if isinstance(w, dict) else None
        if not isinstance(ww, dict):
            befunde.append(Befund(FEHLER, f"wohnstufe '{(w or {}).get('id')}'", "wirkung fehlt."))
            continue
        for feld in ("arbeitsabende_bis_angespannt", "arbeitsabende_bis_erschoepft", "ruheabende_fuer_ausgeruht"):
            if not isinstance(ww.get(feld), int) or isinstance(ww.get(feld), bool) or ww[feld] < 1:
                befunde.append(Befund(FEHLER, f"wohnstufe '{w.get('id')}'", f"wirkung.{feld} muss eine ganze Zahl ab 1 sein."))
        if isinstance(ww.get("arbeitsabende_bis_angespannt"), int) and isinstance(ww.get("arbeitsabende_bis_erschoepft"), int) \
                and ww["arbeitsabende_bis_erschoepft"] <= ww["arbeitsabende_bis_angespannt"]:
            befunde.append(Befund(FEHLER, f"wohnstufe '{w.get('id')}'", "erschoepft muss nach angespannt kommen."))
        if ww.get("zuschlag_pp", 0) != 0:
            befunde.append(Befund(FEHLER, f"wohnstufe '{w.get('id')}'", "zuschlag_pp muss 0 sein: Wohnen aendert die Zeit, nicht die Wirkung."))
    if any(b.stufe == FEHLER for b in befunde):
        return befunde, {}

    grenzen = erholung.get("obergrenzen") or {}
    for feld in ("spitzenwirkung_pp", "freizeitvorsprung_pp", "pflicht_ruheabende_je_woche", "dauerarbeit_nachteil_pp",
                 "mindestweg_strategie", "bestweg_strategie", "dauerarbeit_strategie"):
        if feld not in grenzen:
            befunde.append(Befund(FEHLER, "erholung.obergrenzen", f"'{feld}' fehlt."))
    if any(b.stufe == FEHLER for b in befunde):
        return befunde, {}
    for z in (daten.get("hobbys") or []) + (daten.get("privatausgaben") or []):
        if isinstance(z, dict) and z.get("zuschlag_pp", 0) != 0:
            befunde.append(Befund(FEHLER, f"'{z.get('id')}'", "zuschlag_pp ist ausserhalb der Erholungszustaende verboten."))

    r = erholung_rechnung(daten)
    if r["spitzenwirkung_pp"] > grenzen["spitzenwirkung_pp"] + 1e-9:
        befunde.append(Befund(FEHLER, "erholung", f"Spitzenwirkung {r['spitzenwirkung_pp']:.1f} pp ueber der Obergrenze "
                                                  f"{grenzen['spitzenwirkung_pp']} pp."))
    strategien = {s.get("id") for s in erholung.get("strategien_zur_pruefung") or [] if isinstance(s, dict)}
    for s in erholung.get("strategien_zur_pruefung") or []:
        woche = s.get("woche") if isinstance(s, dict) else None
        if not isinstance(woche, str) or len(woche) != WOCHENTAGE or set(woche) - {"A", "R"}:
            befunde.append(Befund(FEHLER, f"strategie '{(s or {}).get('id')}'", "woche muss 7 Zeichen aus A und R sein."))
            return befunde, r
    for feld in ("mindestweg_strategie", "bestweg_strategie", "dauerarbeit_strategie"):
        if grenzen[feld] not in strategien:
            befunde.append(Befund(FEHLER, "erholung.obergrenzen", f"{feld} '{grenzen[feld]}' ist keine Strategie."))
    if any(b.stufe == FEHLER for b in befunde):
        return befunde, r
    r = erholung_rechnung(daten)
    max_vorsprung, max_pflicht, min_dauer = 0.0, 0, 0.0
    for (wohn, modus), werte in r["tabellen"].items():
        pfad = f"erholung[{wohn}, {modus}]"
        vorsprung = werte[grenzen["bestweg_strategie"]] - werte[grenzen["mindestweg_strategie"]]
        max_vorsprung = max(max_vorsprung, vorsprung)
        max_pflicht = max(max_pflicht, werte["_pflicht"])
        min_dauer = min(min_dauer, werte[grenzen["dauerarbeit_strategie"]])
        if vorsprung > grenzen["freizeitvorsprung_pp"] + 1e-9:
            befunde.append(Befund(FEHLER, pfad, f"Freizeitvorsprung {vorsprung:.1f} pp ueber {grenzen['freizeitvorsprung_pp']} pp."))
        if werte["_pflicht"] > grenzen["pflicht_ruheabende_je_woche"]:
            befunde.append(Befund(FEHLER, pfad, f"braucht {werte['_pflicht']} freie Abende je Woche fuer Mittel >= 0; "
                                                f"erlaubt {grenzen['pflicht_ruheabende_je_woche']} - Freizeit wird Pflicht."))
        if werte[grenzen["mindestweg_strategie"]] < -1e-9:
            befunde.append(Befund(FEHLER, pfad, f"Mindestweg liegt bei {werte[grenzen['mindestweg_strategie']]:.1f} pp - "
                                                f"ein freier Abend reicht nicht."))
        if -werte[grenzen["dauerarbeit_strategie"]] > grenzen["dauerarbeit_nachteil_pp"] + 1e-9:
            befunde.append(Befund(FEHLER, pfad, f"Dauerarbeit kostet {-werte[grenzen['dauerarbeit_strategie']]:.1f} pp, "
                                                f"mehr als {grenzen['dauerarbeit_nachteil_pp']} pp."))
    r["max_freizeitvorsprung_pp"] = max_vorsprung
    r["max_pflicht_ruheabende"] = max_pflicht
    r["max_dauerarbeit_nachteil_pp"] = -min_dauer
    befunde.append(Befund(HINWEIS, "erholung",
                          f"Spitzenwirkung {r['spitzenwirkung_pp']:.1f} pp (Grenze {grenzen['spitzenwirkung_pp']}), "
                          f"groesster Freizeitvorsprung {max_vorsprung:.1f} pp (Grenze {grenzen['freizeitvorsprung_pp']}), "
                          f"hoechstens {max_pflicht} freier Abend je Woche noetig (Grenze {grenzen['pflicht_ruheabende_je_woche']}), "
                          f"Dauerarbeit kostet hoechstens {-min_dauer:.1f} pp (Grenze {grenzen['dauerarbeit_nachteil_pp']})."))
    return befunde, r


def finde_schluessel(obj, name: str):
    """Ersten Wert zu einem Schluessel irgendwo in einer verschachtelten Struktur finden."""
    if isinstance(obj, dict):
        if name in obj:
            return obj[name]
        for v in obj.values():
            treffer = finde_schluessel(v, name)
            if treffer is not None:
                return treffer
    elif isinstance(obj, list):
        for v in obj:
            treffer = finde_schluessel(v, name)
            if treffer is not None:
                return treffer
    return None


# ---------------------------------------------------------------------------------- Geld

def _zahl(x) -> bool:
    return isinstance(x, (int, float)) and not isinstance(x, bool)


def entnahmen(betrieb: dict | None, preismodell: dict | None) -> dict[str, float]:
    """Entnahme je Rang aus betrieb.json (oder preismodell.json)."""
    for quelle in (betrieb, preismodell):
        if not quelle:
            continue
        if quelle is betrieb:
            for posten in finde_listen_mit_id(quelle, "inhaberentnahme"):
                werte = posten.get("je_rang_eur_je_marktmonat")
                if isinstance(werte, dict):
                    return {k: float(v) for k, v in werte.items() if _zahl(v)}
        else:
            werte = finde_schluessel(quelle, "inhaberentnahme_eur_je_marktmonat")
            if isinstance(werte, dict):
                return {k: float(v) for k, v in werte.items() if _zahl(v)}
    return {}


def finde_listen_mit_id(obj, eid: str):
    if isinstance(obj, dict):
        if obj.get("id") == eid:
            yield obj
        for v in obj.values():
            yield from finde_listen_mit_id(v, eid)
    elif isinstance(obj, list):
        for v in obj:
            yield from finde_listen_mit_id(v, eid)


def pruefe_geld(daten: dict, betrieb: dict | None, preismodell: dict | None) -> tuple[list[Befund], list[str]]:
    befunde, tabelle = [], []
    for a in daten.get("privatausgaben") or []:
        if not isinstance(a, dict):
            continue
        pfad = f"privatausgabe '{a.get('id')}'"
        if a.get("geld_rueckfluss_eur") != 0:
            befunde.append(Befund(FEHLER, pfad, f"geld_rueckfluss_eur muss 0 sein, ist {a.get('geld_rueckfluss_eur')!r} - "
                                                f"keine Privatausgabe bringt Geld ein."))
        k, lauf = a.get("kosten"), a.get("laufend_eur_je_marktmonat", 0)
        if not _zahl(k) or k < 0 or not _zahl(lauf) or lauf < 0 or (k == 0 and lauf == 0):
            befunde.append(Befund(FEHLER, pfad, "kosten und laufend_eur_je_marktmonat muessen >= 0 sein, eines > 0."))
        if a.get("einmalig_oder_laufend") not in ("einmalig", "laufend", "je_anlass"):
            befunde.append(Befund(FEHLER, pfad, "einmalig_oder_laufend muss einmalig, laufend oder je_anlass sein."))
        if a.get("einmalig_oder_laufend") == "laufend" and not (_zahl(lauf) and lauf > 0):
            befunde.append(Befund(FEHLER, pfad, "laufende Ausgabe ohne laufenden Betrag."))
    for h in daten.get("hobbys") or []:
        if isinstance(h, dict) and (not _zahl(h.get("kosten")) or h["kosten"] < 0):
            befunde.append(Befund(FEHLER, f"hobby '{h.get('id')}'", "kosten muss >= 0 sein."))
    for w in daten.get("wohnstufen") or []:
        if not isinstance(w, dict):
            continue
        pfad = f"wohnstufe '{w.get('id')}'"
        for feld in ("kosten", "laufende_kosten", "rueckfluss_bei_auszug"):
            if not _zahl(w.get(feld)) or w[feld] < 0:
                befunde.append(Befund(FEHLER, pfad, f"{feld} muss eine Zahl >= 0 sein."))
        if _zahl(w.get("rueckfluss_bei_auszug")) and _zahl(w.get("kosten")) and w["rueckfluss_bei_auszug"] > w["kosten"]:
            befunde.append(Befund(FEHLER, pfad, "rueckfluss_bei_auszug ist hoeher als die Kosten - Wohnen wuerde Geld bringen."))
    # verbotene Einnahmefelder und Wirkungstexte
    for liste in ("wohnstufen", "hobbys", "privatausgaben"):
        for e in daten.get(liste) or []:
            if not isinstance(e, dict):
                continue
            for schluessel, wert in e.items():
                if any(t in schluessel for t in GELD_EIN_SCHLUESSEL) and _zahl(wert) and wert > 0:
                    befunde.append(Befund(FEHLER, f"{liste} '{e.get('id')}'", f"Feld '{schluessel}' = {wert} bringt Geld ein."))
            text = e.get("wirkung")
            text = text.get("text", "") if isinstance(text, dict) else (text or "")
            for verboten in WIRKUNG_VERBOTEN:
                if verboten in text.lower():
                    befunde.append(Befund(FEHLER, f"{liste} '{e.get('id')}'", f"Wirkungstext enthaelt '{verboten}' - Leitplanke 6."))
    # eigenes Fahrzeug
    ef = daten.get("eigenes_fahrzeug") or {}
    for v in ef.get("varianten") or []:
        if isinstance(v, dict) and v.get("rueckgabe") not in (None, "buchwert_minus_wertverlust", "jederzeit_in_den_bestand"):
            befunde.append(Befund(FEHLER, f"eigenes_fahrzeug '{v.get('id')}'", f"rueckgabe {v.get('rueckgabe')!r} erlaubt Gewinn."))
    kb = ef.get("kapitalbindung") or {}
    bsp = kb.get("beispiel") or {}
    try:
        kap = bsp["buchwert_eur"] * kb["zins_jahr"] / 12
        wv = bsp["km_je_marktmonat"] * kb["wertverlust_eur_je_km"]
        st = bsp["listenneupreis_eur"] * kb["ein_prozent_regel_satz"] * kb["grenzsteuersatz_platzhalter"]
        for feld, soll in (("kapitalkosten_eur_je_marktmonat", kap), ("wertverlust_eur_je_marktmonat", wv),
                           ("steuer_privatnutzung_eur_je_marktmonat", st), ("summe_eur_je_marktmonat", kap + wv + st)):
            if abs(bsp.get(feld, -1) - round(soll)) > 1:
                befunde.append(Befund(FEHLER, f"kapitalbindung.beispiel.{feld}", f"steht {bsp.get(feld)}, gerechnet {soll:.0f}."))
        tabelle.append(f"Dienstwagen-Beispiel: Kapital {kap:.0f} + Wertverlust {wv:.0f} + Steuer {st:.0f} = {kap + wv + st:.0f} EUR je Marktmonat.")
    except (KeyError, TypeError):
        befunde.append(Befund(FEHLER, "eigenes_fahrzeug.kapitalbindung", "Beispiel unvollstaendig, nicht nachrechenbar."))
    zins_k1 = finde_schluessel((preismodell or {}).get("standkosten"), "finanzierungszins_jahr") if preismodell else None
    if _zahl(zins_k1) and _zahl(kb.get("zins_jahr")) and abs(zins_k1 - kb["zins_jahr"]) > 1e-9:
        befunde.append(Befund(FEHLER, "eigenes_fahrzeug.kapitalbindung", f"zins_jahr {kb['zins_jahr']} weicht von K1 {zins_k1} ab."))
    # Privatkasse
    pk = daten.get("privatkasse") or {}
    leben = pk.get("lebenshaltung_eur_je_marktmonat")
    ent = entnahmen(betrieb, preismodell)
    if not _zahl(leben):
        befunde.append(Befund(FEHLER, "privatkasse", "lebenshaltung_eur_je_marktmonat fehlt."))
    elif not ent:
        befunde.append(Befund(WARNUNG, "privatkasse", "Entnahme je Rang weder in betrieb.json noch in preismodell.json gefunden."))
    else:
        raenge = list(ent)
        kopf = "Wohnstufe".ljust(24) + "".join(r[:12].rjust(13) for r in raenge)
        tabelle.append("Privatkasse je Marktmonat (Entnahme 'ueblich' minus Lebenshaltung minus Wohnen), EUR:")
        tabelle.append(kopf)
        for w in daten.get("wohnstufen") or []:
            if not isinstance(w, dict) or not _zahl(w.get("laufende_kosten")):
                continue
            zeile = w["id"][:23].ljust(24)
            for rang in raenge:
                rest = ent[rang] - leben - w["laufende_kosten"]
                zeile += f"{rest:13.0f}"
            tabelle.append(zeile)
            mr = w.get("mindestrang")
            if mr not in ent:
                befunde.append(Befund(FEHLER, f"wohnstufe '{w['id']}'", f"mindestrang {mr!r} unbekannt."))
                continue
            ab_hier = raenge[raenge.index(mr):]
            schlecht = [r for r in ab_hier if ent[r] - leben - w["laufende_kosten"] < 0]
            if schlecht:
                befunde.append(Befund(FEHLER, f"wohnstufe '{w['id']}'", f"Privatkasse traegt die Stufe ab {mr} nicht "
                                                                         f"(negativ bei {', '.join(schlecht)})."))
        start = (daten.get("wohnstufen") or [{}])[0]
        if raenge and _zahl(start.get("laufende_kosten")) and ent[raenge[0]] - leben - start["laufende_kosten"] < 0:
            befunde.append(Befund(FEHLER, "privatkasse", "Schon die Startwohnung fuehrt beim Startrang in die Schulden."))
    return befunde, tabelle


# -------------------------------------------------------------------------- Beziehungen

def pruefe_beziehungen(daten: dict, kanon: dict, welt: dict | None) -> list[Befund]:
    befunde = []
    personen = ids(kanon.get("personen"))
    figuren = ids((welt or {}).get("figuren"))
    arten = ids((welt or {}).get("beziehungsarten"))
    kern = 0
    for b in daten.get("beziehungen") or []:
        if not isinstance(b, dict):
            continue
        pfad = f"beziehung '{b.get('figur')}'"
        if b.get("figur") not in personen:
            befunde.append(Befund(FEHLER, pfad, "Figur steht nicht im Kanon."))
        if figuren and b.get("figur") not in figuren:
            befunde.append(Befund(FEHLER, pfad, "Figur steht nicht in welt.json figuren."))
        if arten and b.get("art") not in arten:
            befunde.append(Befund(FEHLER, pfad, f"art {b.get('art')!r} steht nicht in welt.json beziehungsarten."))
        if b.get("kreis") not in ("kern", "erweitert"):
            befunde.append(Befund(FEHLER, pfad, "kreis muss kern oder erweitert sein."))
        kern += b.get("kreis") == "kern"
        for feld in ("anliegen", "wirkung_im_spiel", "vernachlaessigung_folge"):
            if not isinstance(b.get(feld), str) or len(b.get(feld, "").strip()) < 20:
                befunde.append(Befund(FEHLER, pfad, f"'{feld}' fehlt oder ist zu knapp."))
        if b.get("abkuehlen_durch") not in ("abgelehnt", "werte_verletzt", "keines"):
            befunde.append(Befund(FEHLER, pfad, "abkuehlen_durch muss abgelehnt, werte_verletzt oder keines sein - nie Zeit."))
        stufen = sorted(s.get("stufe") for s in b.get("entwicklung") or [] if isinstance(s, dict))
        if stufen != list(STUFEN):
            befunde.append(Befund(FEHLER, pfad, f"Stufen {stufen}, verlangt {list(STUFEN)} - je Stufe genau eine Szene."))
        if b.get("kreis") == "kern":
            for s in b.get("entwicklung") or []:
                for f in alle_ereignisformen((s or {}).get("ausloeser")):
                    if f.get("ereignis") in ("privatausgabe_getaetigt", "wohnstufe_erreicht", "wohnung_gewechselt"):
                        befunde.append(Befund(FEHLER, pfad, f"Stufe {s.get('stufe')} verlangt '{f.get('ereignis')}' - "
                                                            f"Kernfiguren muessen ohne Geld und ohne Umzug erreichbar sein."))
        if "geschenk" in json.dumps(b.get("entwicklung"), ensure_ascii=True).lower():
            befunde.append(Befund(FEHLER, pfad, "Stufenausloeser erwaehnt Geschenke - kein Zaehlerfueller."))
    if kern != KERNFIGUREN_ANZAHL:
        befunde.append(Befund(FEHLER, "beziehungen", f"{kern} Kernfiguren, F12 verlangt {KERNFIGUREN_ANZAHL}."))
    for p in (daten.get("spielfigur") or {}).get("welt_weiss") or []:
        if isinstance(p, dict) and p.get("person") not in personen:
            befunde.append(Befund(FEHLER, "spielfigur.welt_weiss", f"Person {p.get('person')!r} unbekannt."))
    pt = daten.get("partnerschaft") or {}
    if pt.get("status") != "nicht_im_mvp":
        befunde.append(Befund(WARNUNG, "partnerschaft", "F12-Standard ist 'keine Romantik im MVP'."))
    return befunde


def pruefe_sonstiges(daten: dict, kanon: dict) -> list[Befund]:
    befunde = []
    personen, orte = ids(kanon.get("personen")), ids(kanon.get("orte"))
    for h in daten.get("hobbys") or []:
        if not isinstance(h, dict):
            continue
        if h.get("ort") not in orte:
            befunde.append(Befund(FEHLER, f"hobby '{h.get('id')}'", f"Ort {h.get('ort')!r} unbekannt."))
        if h.get("person") is not None and h.get("person") not in personen:
            befunde.append(Befund(FEHLER, f"hobby '{h.get('id')}'", f"Person {h.get('person')!r} unbekannt."))
        if not isinstance(h.get("verbindung_zum_handel"), str) or not h["verbindung_zum_handel"].strip():
            befunde.append(Befund(FEHLER, f"hobby '{h.get('id')}'", "verbindung_zum_handel fehlt."))
    aufz = daten.get("aufzaehlungen") or {}
    hobby_ids = ids(daten.get("hobbys"))
    if set(aufz.get("hobby_ausgeuebt.hobby") or []) != hobby_ids:
        befunde.append(Befund(FEHLER, "aufzaehlungen", "hobby_ausgeuebt.hobby muss genau die Hobby-IDs enthalten."))
    for w in daten.get("wohnstufen") or []:
        if isinstance(w, dict) and w.get("ort") not in orte:
            befunde.append(Befund(FEHLER, f"wohnstufe '{w.get('id')}'", f"Ort {w.get('ort')!r} unbekannt."))
    nr = [w.get("stufe_nr") for w in daten.get("wohnstufen") or [] if isinstance(w, dict)]
    if nr != list(range(1, len(nr) + 1)):
        befunde.append(Befund(FEHLER, "wohnstufen", f"stufe_nr muss 1, 2, 3 ... sein, ist {nr}."))
    for a in daten.get("privatausgaben") or []:
        if isinstance(a, dict) and a.get("person") is not None and a.get("person") not in personen:
            befunde.append(Befund(FEHLER, f"privatausgabe '{a.get('id')}'", f"Person {a.get('person')!r} unbekannt."))
    sf = daten.get("spielfigur") or {}
    for w in sf.get("waehlbar") or []:
        if isinstance(w, dict) and w.get("id") in ("anrede", "herkunft", "ankunftswagen"):
            if set(w.get("werte") or []) != set(aufz.get(f"spielfigur_angelegt.{w['id']}") or []):
                befunde.append(Befund(FEHLER, f"spielfigur.waehlbar '{w['id']}'", "Werte passen nicht zu aufzaehlungen."))
    lw = daten.get("lebensweg") or {}
    if {w.get("id") for w in lw.get("wege") or [] if isinstance(w, dict)} != set(aufz.get("lebensweg_entschieden.weg") or []):
        befunde.append(Befund(FEHLER, "lebensweg.wege", "IDs passen nicht zu aufzaehlungen lebensweg_entschieden.weg."))
    for w in lw.get("wege") or []:
        for n in (w or {}).get("nachfolger") or []:
            if n not in personen:
                befunde.append(Befund(FEHLER, f"lebensweg '{w.get('id')}'", f"Nachfolger {n!r} unbekannt."))
    modi = {m.get("id") for m in (daten.get("erholung") or {}).get("modi") or [] if isinstance(m, dict)}
    if modi != {"voll", "leicht", "aus"}:
        befunde.append(Befund(FEHLER, "erholung.modi", f"verlangt voll, leicht, aus (F12), ist {sorted(modi)}."))
    return befunde


def pruefe_ereignisverweise(daten: dict, kanon: dict) -> list[Befund]:
    """Jeder Wert eines Feldes 'ereignis', '*_ereignis', 'ereignis_*' oder 'statistik' muss im Kanon stehen."""
    befunde = []
    ereignisse = ids(kanon.get("ereignisse"))
    stats = ids(kanon.get("statistiken"))

    def gehe(obj, pfad):
        if isinstance(obj, dict):
            for k, v in obj.items():
                if isinstance(v, str) and (k == "ereignis" or k.endswith("_ereignis") or k.startswith("ereignis_")):
                    if v not in ereignisse:
                        befunde.append(Befund(FEHLER, f"{pfad}.{k}", f"Ereignis {v!r} steht nicht im Kanon."))
                elif isinstance(v, str) and k == "statistik" and v not in stats:
                    befunde.append(Befund(FEHLER, f"{pfad}.{k}", f"Statistik {v!r} steht nicht im Kanon."))
                else:
                    gehe(v, f"{pfad}.{k}")
        elif isinstance(obj, list):
            for i, v in enumerate(obj):
                gehe(v, f"{pfad}[{i}]")

    gehe({k: v for k, v in daten.items() if k != "aufzaehlungen"}, "privatleben")
    ab = daten.get("abkuehlung") or {}
    if ab.get("verfall_durch_zeit") is not False:
        befunde.append(Befund(FEHLER, "abkuehlung", "verfall_durch_zeit muss false sein - Beziehungen kuehlen nur durch Entscheidungen ab."))
    if not _zahl(ab.get("stufe_nie_unter")) or ab.get("stufe_nie_unter", 0) < 1:
        befunde.append(Befund(FEHLER, "abkuehlung", "stufe_nie_unter muss mindestens 1 sein - einmal Erreichtes bleibt."))
    return befunde


def pruefe_kanonvorschlag(basis: str, kanon: dict, daten: dict) -> list[Befund]:
    befunde = []
    for text in pruefe_kanon(kanon):
        befunde.append(Befund(FEHLER, "kanon", text))
    pfad = os.path.join(basis, "daten", "kanon_vorschlaege", K5_VORSCHLAG)
    if not os.path.exists(pfad):
        return befunde + [Befund(WARNUNG, "kanon", f"{K5_VORSCHLAG} fehlt.")]
    with open(pfad, "r", encoding="utf-8") as f:
        vorschlag = json.load(f)
    benutzt = json.dumps(daten, ensure_ascii=True)
    for e in vorschlag.get("ereignisse") or []:
        if f'"{e["id"]}"' not in benutzt:
            befunde.append(Befund(HINWEIS, "kanon", f"Ereignis '{e['id']}' aus {K5_VORSCHLAG} wird in privatleben.json nicht benutzt."))
    return befunde


# ------------------------------------------------------------------------------- Gesamt

def pruefe_privatleben(basis: str) -> tuple[list[Befund], dict, list[str]]:
    befunde: list[Befund] = []
    daten, b = lies_json_roh(os.path.join(basis, DATEI))
    befunde.extend(b)
    if not isinstance(daten, dict):
        return befunde + [Befund(FEHLER, DATEI, "oberste Ebene ist kein Objekt.")] if daten is not None else befunde, {}, []
    try:
        kanon = lade_kanon(basis)
    except KanonFehler as e:
        return befunde + [Befund(FEHLER, "kanon", str(e))], {}, []
    welt = lies_optional(basis, WELT_DATEI)
    erfolge_k3 = lies_optional(basis, ERFOLGE_DATEI)
    verhandlung = lies_optional(basis, VERHANDLUNG_DATEI)
    betrieb = lies_optional(basis, BETRIEB_DATEI)
    preismodell = lies_optional(basis, PREISMODELL_DATEI)
    if welt is None:
        befunde.append(Befund(WARNUNG, WELT_DATEI, "fehlt - Verweise gegen die Weltbibel entfallen."))
    if erfolge_k3 is None:
        befunde.append(Befund(HINWEIS, ERFOLGE_DATEI, "fehlt - Kollisionspruefung mit K3 entfaellt."))

    befunde += pruefe_kopf(daten)
    befunde += pruefe_ids(daten)
    befunde += pruefe_bedingungen(daten, kanon, welt)
    befunde += pruefe_erfolge(daten, kanon, erfolge_k3)
    eb, rechnung = pruefe_erholung(daten, kanon, verhandlung)
    befunde += eb
    gb, geldtabelle = pruefe_geld(daten, betrieb, preismodell)
    befunde += gb
    befunde += pruefe_beziehungen(daten, kanon, welt)
    befunde += pruefe_sonstiges(daten, kanon)
    befunde += pruefe_ereignisverweise(daten, kanon)
    befunde += pruefe_kanonvorschlag(basis, kanon, daten)
    zeilen = erfolg_kennzahlen(daten, erfolge_k3) + geldtabelle
    return befunde, rechnung, zeilen


def tabelle_erholung(daten: dict, rechnung: dict) -> str:
    if not rechnung or not rechnung.get("tabellen"):
        return ""
    strategien = [s["id"] for s in daten["erholung"]["strategien_zur_pruefung"]]
    zeilen = ["", "Erholung: mittlere Wirkung an Werktagen in Prozentpunkten (Verhandlung + Inspektion)",
              "Wohnstufe/Modus".ljust(30) + "".join(s[:14].rjust(15) for s in strategien) + "  Pflicht"]
    for (wohn, modus), werte in rechnung["tabellen"].items():
        zeilen.append(f"{wohn}/{modus}"[:29].ljust(30) + "".join(f"{werte[s]:15.1f}" for s in strategien)
                      + f"  {werte['_pflicht']:>7}")
    return "\n".join(zeilen)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Privatleben-Daten pruefen (daten/privatleben.json).")
    parser.add_argument("--basis", default=None, help="Projektordner Autohaus/")
    parser.add_argument("--kurz", action="store_true", help="Nur Befunde und Ergebniszeile")
    parser.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    args = parser.parse_args(argv)
    basis = args.basis or os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

    befunde, rechnung, zeilen = pruefe_privatleben(basis)
    fehler = [b for b in befunde if b.stufe == FEHLER]
    warnungen = [b for b in befunde if b.stufe == WARNUNG]
    hinweise = [b for b in befunde if b.stufe == HINWEIS]
    for stufe, liste in ((FEHLER, fehler), (WARNUNG, warnungen), (HINWEIS, hinweise)):
        if liste:
            print(f"\n--- {stufe} ({len(liste)}) ---")
            for b in liste:
                print(f"  {b}")
    if not args.kurz:
        try:
            with open(os.path.join(basis, DATEI), "r", encoding="utf-8") as f:
                daten = json.load(f)
            print(tabelle_erholung(daten, rechnung))
        except (OSError, json.JSONDecodeError, KeyError):
            pass
        if zeilen:
            print("")
            for z in zeilen:
                print(z)
    print("")
    if fehler or (args.streng and warnungen):
        print(f"NICHT IN ORDNUNG: {len(fehler)} Fehler, {len(warnungen)} Warnungen.")
        return 1
    print(f"IN ORDNUNG: 0 Fehler, {len(warnungen)} Warnungen, {len(hinweise)} Hinweise.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
