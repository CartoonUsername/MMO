#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer daten/sog.json (Kapitel K8: Sog, Meisterschaft und Langzeitmotivation).

Was dieses Skript prueft:
  1. Datei: echtes UTF-8, LF, gueltiges JSON, Kopffelder (kapitel K8, version, regelversion, stand,
     _hinweis, _status) und die Pflichtlisten.
  2. IDs: Kanon-Konvention (a-z, 0-9, Unterstrich, hoechstens 48 Zeichen), eindeutig ueber die ganze
     Datei, und KEINE Doppelung mit IDs aus daten/erfolge.json oder aus dem Kanon (mit allen
     Vorschlagsdateien). Eine doppelte ID wuerde Verweise mehrdeutig machen.
  3. Verweise: Motive, Mechanismen, Pruefliste, Herausforderungen und Szenarien untereinander;
     Ereignisse, Statistiken, Orte, Haertegrade gegen den Kanon; Startregionen gegen daten/welt.json;
     Startherkuenfte gegen daten/privatleben.json.
  4. Bedingungen: jede Bedingung nach kanon.trigger_schema mit kanon_lib.pruefe_trigger, keine
     Bedingung auf Anwesenheit, Spielzeit oder Bedienung (Liste verbotene_bedingungen), und jede
     Bedingung braucht ein positives Blatt, das eine Leistung ist (nicht nur Zeit vergeht).
  5. Erreichbarkeit: jede Herausforderung und jedes Szenario ist erreichbar - kein Ziel verlangt ein
     gesperrtes oder per Regel verbotenes Ereignis, keine Mengenbedingung uebersteigt die Obergrenze
     je Spieltag mal verfuegbare Spieltage, kein Korridor ist leer, keine Prozentschwelle ueber 100.
  6. Ethik: jeder Mechanismus hat Motive, Quelle, Ethikbewertung aus fester Liste, 'darf_das_so',
     eine Kippgrenze und - ab 'mit_auflagen' - Gegenmittel und Messgroesse; er beantwortet jede Frage
     der Pruefliste, und keine Antwort ist die verbotene.
  7. Verbotene Mechanik: die fuenf Pflichteintraege von nicht_gebaut sind da, jeder Eintrag nennt
     die Prueflistenfragen, die ihn erkennen; keine spielersichtbare Zeile enthaelt ein Wort aus
     verbotene_woerter; Belohnungen nur Titel, Dekoration, Chronikeintrag ohne Spielstaerke;
     kein Abendhaken verfaellt oder droht; die Sammlung bringt keinen Ertrag; Szenarien sind sofort
     frei; Mod-Ideen sind nur Ausblick und nennen keinen ungekennzeichneten Bezahldienst.
  8. Doppelung: keine Herausforderung hat wortgleich dieselbe Bedingung wie ein Erfolg aus K3.
  9. Rechnung: die Kapitalrechnung der Sammlung wird aus den Groessen nachgerechnet.
 10. Chronik: Platzhalter in den Vorlagen sind Parameter des ausloesenden Ereignisses; Eintraege der
     Lebenshistorie sind nie Steam-Erfolge; negative Eintraege nur in der Lebenshistorie.

Befundstufen wie in den anderen Pruefern: FEHLER (Exit 1), WARNUNG (Exit 0, mit --streng 1), HINWEIS.

Aufruf:
    python3 tools/validate_sog.py              # alles pruefen, mit Uebersicht
    python3 tools/validate_sog.py --kurz       # nur Befunde und Ergebniszeile
    python3 tools/validate_sog.py --streng     # Warnungen zaehlen wie Fehler
    python3 tools/validate_sog.py --basis /pfad

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import json
import math
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from kanon_lib import ID_MUSTER, KanonFehler, ereignis, lade_kanon, pruefe_trigger, statistik  # noqa: E402

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

DATEI = os.path.join("daten", "sog.json")
ERFOLGE_DATEI = os.path.join("daten", "erfolge.json")
WELT_DATEI = os.path.join("daten", "welt.json")
PRIVATLEBEN_DATEI = os.path.join("daten", "privatleben.json")

KOPFFELDER = ("kapitel", "version", "regelversion", "stand", "_hinweis", "_status")
PFLICHTLISTEN = ("motive", "pruefliste", "mechanismen", "chronik_eintragstypen", "herausforderungen",
                 "szenarien", "spaetspiel", "mod_ausblick", "nicht_gebaut")
PFLICHT_NICHT_GEBAUT = ("nie_tageslogin_verfall", "nie_streak_strafe", "nie_fomo_ereignis",
                        "nie_zufallsbelohnung", "nie_energie_warten")
ETHIK_BEWERTUNGEN = ("unbedenklich", "mit_auflagen", "grenzfall")
KIPPGRENZE_MIN_ZEICHEN = 40
CHRONIK_BUECHER = ("chronik_hof", "lebenshistorie")
SPIELERTEXT_FELDER = ("name_de", "name_en", "beschreibung_de", "beschreibung_en", "beispiel_de", "beispiel_en",
                      "vorlage_de", "vorlage_en", "titel_de", "titel_en", "dekoration_de", "dekoration_en",
                      "neue_regel_de", "neue_regel_en")
SEED_MAX = 2 ** 31 - 1
PROZENT_EINHEITEN = ("prozent", "quote")
PLATZHALTER_ALLGEMEIN = ("tag",)


class Befund:
    __slots__ = ("stufe", "pfad", "text")

    def __init__(self, stufe: str, pfad: str, text: str) -> None:
        self.stufe = stufe
        self.pfad = pfad
        self.text = text

    def __str__(self) -> str:
        return f"[{self.stufe}] {self.pfad}: {self.text}"

    __repr__ = __str__


# ------------------------------------------------------------------------- laden

def lies_json_roh(pfad: str) -> tuple[object | None, list[Befund]]:
    name = os.path.basename(pfad)
    try:
        with open(pfad, "rb") as f:
            roh = f.read()
    except FileNotFoundError:
        return None, [Befund(FEHLER, name, "Datei fehlt.")]
    befunde: list[Befund] = []
    try:
        text = roh.decode("utf-8")
    except UnicodeDecodeError as e:
        return None, [Befund(FEHLER, name, f"kein gueltiges UTF-8 ({e}).")]
    if "\r" in text:
        befunde.append(Befund(FEHLER, name, "Zeilenenden muessen LF sein, gefunden CR."))
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        return None, befunde + [Befund(FEHLER, name, f"kein gueltiges JSON ({e}).")]
    if not isinstance(daten, dict):
        return None, befunde + [Befund(FEHLER, name, "oberste Ebene muss ein Objekt sein.")]
    return daten, befunde


def lies_optional(basis: str, relativ: str) -> dict | None:
    pfad = os.path.join(basis, relativ)
    if not os.path.exists(pfad):
        return None
    with open(pfad, "r", encoding="utf-8") as f:
        daten = json.load(f)
    return daten if isinstance(daten, dict) else None


def alle_ids(obj, gesammelt: set | None = None) -> set:
    """Alle Werte von Feldern 'id' irgendwo in einem JSON-Baum."""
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


def eigene_ids(daten: dict) -> list[tuple[str, str]]:
    """(Pfad, ID) fuer jede ID dieser Datei, in Reihenfolge."""
    gefunden: list[tuple[str, str]] = []

    def gehe(obj, pfad):
        if isinstance(obj, dict):
            if isinstance(obj.get("id"), str):
                gefunden.append((pfad, obj["id"]))
            for k, v in obj.items():
                if k.startswith("_"):
                    continue
                gehe(v, f"{pfad}.{k}" if pfad else k)
        elif isinstance(obj, list):
            for i, v in enumerate(obj):
                gehe(v, f"{pfad}[{i}]")

    gehe(daten, "")
    return gefunden


def kanon_ids(kanon: dict) -> set:
    ids = set()
    for schluessel, wert in kanon.items():
        if schluessel.startswith("_") or not isinstance(wert, list):
            continue
        for e in wert:
            if isinstance(e, dict) and isinstance(e.get("id"), str):
                ids.add(e["id"])
    return ids


def liste(daten: dict, schluessel: str) -> list:
    wert = daten.get(schluessel)
    return wert if isinstance(wert, list) else []


# --------------------------------------------------------------------- Bedingungen

def blaetter(bed, negiert: bool = False):
    """(form, wert, negiert, knoten) fuer jedes Blatt einer Bedingung."""
    if not isinstance(bed, dict):
        return
    form = bed.get("form")
    if form == "ereignis":
        yield "ereignis", bed.get("ereignis"), negiert, bed
    elif form == "statistik":
        yield "statistik", bed.get("statistik"), negiert, bed
    elif form in ("und", "oder", "folge"):
        for unter in bed.get("bedingungen", []) or []:
            yield from blaetter(unter, negiert)
    elif form == "zeitfenster":
        yield from blaetter(bed.get("bedingung"), negiert)
    elif form == "nicht":
        yield from blaetter(bed.get("bedingung"), not negiert)


def kanonisch(bed) -> str:
    return json.dumps(bed, sort_keys=True, ensure_ascii=False)


def alle_bedingungen(daten: dict):
    """(Pfad, Bedingung, Art) fuer jede Bedingung der Datei."""
    for i, f in enumerate(liste(daten, "fortschritt_fuehlbar")):
        if isinstance(f, dict) and "bedingung" in f:
            yield f"fortschritt_fuehlbar[{i}]", f["bedingung"], "anzeige"
    for i, c in enumerate(liste(daten, "chronik_eintragstypen")):
        if isinstance(c, dict) and "bedingung" in c:
            yield f"chronik_eintragstypen[{i}]", c["bedingung"], "chronik"
    hof = daten.get("hall_of_fame", {})
    for i, k in enumerate(liste(hof, "kriterien") if isinstance(hof, dict) else []):
        if isinstance(k, dict) and "bedingung" in k:
            yield f"hall_of_fame.kriterien[{i}]", k["bedingung"], "kriterium"
    for i, h in enumerate(liste(daten, "herausforderungen")):
        if not isinstance(h, dict):
            continue
        if "bedingung" in h:
            yield f"herausforderungen[{i}].bedingung", h["bedingung"], "ziel"
        rb = h.get("regelbruch")
        if isinstance(rb, dict) and "bedingung" in rb:
            yield f"herausforderungen[{i}].regelbruch", rb["bedingung"], "regelbruch"
    for i, s in enumerate(liste(daten, "szenarien")):
        if isinstance(s, dict) and "bedingung" in s:
            yield f"szenarien[{i}].bedingung", s["bedingung"], "ziel"


def pruefe_bedingungen(daten: dict, kanon: dict) -> list[Befund]:
    befunde: list[Befund] = []
    verboten = daten.get("verbotene_bedingungen", {}) if isinstance(daten.get("verbotene_bedingungen"), dict) else {}
    verbotene_e = set(verboten.get("ereignisse", []) or [])
    verbotene_s = set(verboten.get("statistiken", []) or [])
    zeitbereich = (daten.get("erreichbarkeit", {}) or {}).get("zeit_bereich", "zeit")
    for pfad, bed, art in alle_bedingungen(daten):
        for text in pruefe_trigger(bed, kanon, pfad):
            befunde.append(Befund(FEHLER, pfad, text))
        leistung = False
        for form, wert, negiert, _ in blaetter(bed):
            if form == "ereignis" and wert in verbotene_e:
                befunde.append(Befund(FEHLER, pfad, f"Ereignis '{wert}' steht in verbotene_bedingungen: "
                                                    f"keine Bedingung auf Anwesenheit, Spielzeit oder Bedienung."))
            if form == "statistik" and wert in verbotene_s:
                befunde.append(Befund(FEHLER, pfad, f"Statistik '{wert}' steht in verbotene_bedingungen."))
            if negiert:
                continue
            if form == "statistik":
                leistung = True
            elif form == "ereignis":
                datensatz = ereignis(kanon, wert) if isinstance(wert, str) else None
                if datensatz is not None and datensatz.get("bereich") != zeitbereich:
                    leistung = True
        if art in ("ziel", "kriterium") and not leistung:
            befunde.append(Befund(FEHLER, pfad, "Bedingung hat kein positives Blatt, das eine Leistung ist: nur "
                                                "Zeit vergehen lassen oder etwas unterlassen ist kein Ziel."))
    return befunde


# ------------------------------------------------------------------------- Kopf, IDs

def pruefe_kopf(daten: dict) -> list[Befund]:
    befunde = []
    for feld in KOPFFELDER:
        if feld not in daten:
            befunde.append(Befund(FEHLER, "(Kopf)", f"Kopffeld '{feld}' fehlt."))
    if daten.get("kapitel") != "K8":
        befunde.append(Befund(FEHLER, "(Kopf)", f"kapitel muss 'K8' sein, ist {daten.get('kapitel')!r}."))
    for name in PFLICHTLISTEN:
        if not isinstance(daten.get(name), list) or not daten.get(name):
            befunde.append(Befund(FEHLER, name, "Pflichtliste fehlt oder ist leer."))
    return befunde


def pruefe_ids(daten: dict, kanon: dict, erfolge: dict | None) -> list[Befund]:
    befunde = []
    gesehen: dict[str, str] = {}
    fremd_erfolge = alle_ids(erfolge) if erfolge else set()
    fremd_kanon = kanon_ids(kanon)
    for pfad, eid in eigene_ids(daten):
        if not ID_MUSTER.match(eid):
            befunde.append(Befund(FEHLER, pfad, f"ID '{eid}' verstoesst gegen die Kanon-Konvention."))
        if eid in gesehen:
            befunde.append(Befund(FEHLER, pfad, f"ID '{eid}' kommt doppelt vor (zuerst in {gesehen[eid]})."))
        else:
            gesehen[eid] = pfad
        if eid in fremd_erfolge:
            befunde.append(Befund(FEHLER, pfad, f"ID '{eid}' gibt es schon in daten/erfolge.json (K3)."))
        if eid in fremd_kanon:
            befunde.append(Befund(FEHLER, pfad, f"ID '{eid}' gibt es schon im Kanon."))
    return befunde


# ------------------------------------------------------------------------- Verweise

def pruefe_verweise(daten: dict, kanon: dict, welt: dict | None, privat: dict | None) -> list[Befund]:
    befunde = []
    motive = {m.get("id") for m in liste(daten, "motive") if isinstance(m, dict)}
    mechanismen = {m.get("id") for m in liste(daten, "mechanismen") if isinstance(m, dict)}
    pruef_ids = {p.get("id") for p in liste(daten, "pruefliste") if isinstance(p, dict)}
    hf_ids = {h.get("id") for h in liste(daten, "herausforderungen") if isinstance(h, dict)}
    sz_ids = {s.get("id") for s in liste(daten, "szenarien") if isinstance(s, dict)}
    chr_ids = {c.get("id") for c in liste(daten, "chronik_eintragstypen") if isinstance(c, dict)}
    orte = {o.get("id") for o in liste(kanon, "orte") if isinstance(o, dict)}
    haerte = {h.get("id") for h in liste(kanon, "haertegrade") if isinstance(h, dict)}

    def ev(eid, pfad):
        if ereignis(kanon, eid) is None:
            befunde.append(Befund(FEHLER, pfad, f"Ereignis '{eid}' steht nicht im Kanon."))

    def st(sid, pfad):
        if statistik(kanon, sid) is None:
            befunde.append(Befund(FEHLER, pfad, f"Statistik '{sid}' steht nicht im Kanon."))

    for i, m in enumerate(liste(daten, "mechanismen")):
        p = f"mechanismen[{i}]"
        for mo in m.get("motive", []) or []:
            if mo not in motive:
                befunde.append(Befund(FEHLER, p, f"Motiv '{mo}' ist nicht definiert."))
        for e in m.get("aus_ereignissen", []) or []:
            ev(e, p)
        for s in m.get("nutzt_statistiken", []) or []:
            st(s, p)
    for i, f in enumerate(liste(daten, "fortschritt_fuehlbar")):
        p = f"fortschritt_fuehlbar[{i}]"
        if f.get("mechanismus") not in mechanismen:
            befunde.append(Befund(FEHLER, p, f"Mechanismus '{f.get('mechanismus')}' ist nicht definiert."))
        for s in f.get("nutzt_statistiken", []) or []:
            st(s, p)
    av = daten.get("abendvorschau", {}) or {}
    for i, h in enumerate(liste(av, "haken")):
        if isinstance(h, dict):
            ev(h.get("ereignis"), f"abendvorschau.haken[{i}]")
    for i, c in enumerate(liste(daten, "chronik_eintragstypen")):
        g = c.get("gegeneintrag")
        if g is not None and g not in chr_ids:
            befunde.append(Befund(FEHLER, f"chronik_eintragstypen[{i}]", f"Gegeneintrag '{g}' ist nicht definiert."))
    for i, s in enumerate(liste(daten, "szenarien")):
        p = f"szenarien[{i}]"
        if s.get("ort") not in orte:
            befunde.append(Befund(FEHLER, p, f"Ort '{s.get('ort')}' steht nicht im Kanon."))
        if s.get("haertegrad") not in haerte:
            befunde.append(Befund(FEHLER, p, f"Haertegrad '{s.get('haertegrad')}' steht nicht im Kanon."))
        for e in s.get("gesperrte_ereignisse", []) or []:
            ev(e, p)
        for b in s.get("bewertung", []) or []:
            st(b, p)
    for i, n in enumerate(liste(daten, "nicht_gebaut")):
        for f in n.get("erkannt_durch", []) or []:
            if f not in pruef_ids:
                befunde.append(Befund(FEHLER, f"nicht_gebaut[{i}]", f"Prueflistenfrage '{f}' ist nicht definiert."))
    lokal = mechanismen | hf_ids | sz_ids
    for i, s in enumerate(liste(daten, "spaetspiel")):
        for inhalt in s.get("inhalte", []) or []:
            if inhalt not in lokal:
                befunde.append(Befund(FEHLER, f"spaetspiel[{i}]", f"Inhalt '{inhalt}' ist kein Mechanismus, keine "
                                                                   f"Herausforderung und kein Szenario dieser Datei."))
    er = daten.get("erreichbarkeit", {}) or {}
    for e in (er.get("raten_je_spieltag", {}) or {}):
        ev(e, "erreichbarkeit.raten_je_spieltag")
    for h, sperren in (er.get("haertegrad_sperren", {}) or {}).items():
        if h not in haerte:
            befunde.append(Befund(FEHLER, "erreichbarkeit.haertegrad_sperren", f"Haertegrad '{h}' steht nicht im Kanon."))
        for e in sperren:
            ev(e, f"erreichbarkeit.haertegrad_sperren.{h}")
    vb = daten.get("verbotene_bedingungen", {}) or {}
    for e in vb.get("ereignisse", []) or []:
        ev(e, "verbotene_bedingungen.ereignisse")
    for s in vb.get("statistiken", []) or []:
        st(s, "verbotene_bedingungen.statistiken")
    ws = daten.get("wiederspielwert", {}) or {}
    regionen = {r.get("id") for r in (welt or {}).get("regionen", []) if isinstance(r, dict)}
    for i, r in enumerate(ws.get("startregionen", []) or []):
        p = f"wiederspielwert.startregionen[{i}]"
        if welt is not None and r.get("startregion") not in regionen:
            befunde.append(Befund(FEHLER, p, f"Region '{r.get('startregion')}' steht nicht in daten/welt.json."))
        if r.get("ort") not in orte:
            befunde.append(Befund(FEHLER, p, f"Ort '{r.get('ort')}' steht nicht im Kanon."))
    if sum(1 for r in ws.get("startregionen", []) or [] if r.get("kampagne")) != 1:
        befunde.append(Befund(FEHLER, "wiederspielwert.startregionen", "genau eine Startregion traegt die Kampagne."))
    for h in ws.get("haertegrade", []) or []:
        if h not in haerte:
            befunde.append(Befund(FEHLER, "wiederspielwert.haertegrade", f"Haertegrad '{h}' steht nicht im Kanon."))
    if privat is not None:
        werte = set()
        for obj in _finde_herkunft(privat):
            werte.update(obj)
        for h in ws.get("startherkuenfte", []) or []:
            if werte and h not in werte:
                befunde.append(Befund(FEHLER, "wiederspielwert.startherkuenfte",
                                      f"Herkunft '{h}' steht nicht in daten/privatleben.json."))
    return befunde


def _finde_herkunft(obj):
    """Die Auswahlwerte des Merkmals 'herkunft' in privatleben.json."""
    if isinstance(obj, dict):
        if obj.get("id") == "herkunft" and isinstance(obj.get("werte"), list):
            yield obj["werte"]
        for v in obj.values():
            yield from _finde_herkunft(v)
    elif isinstance(obj, list):
        for v in obj:
            yield from _finde_herkunft(v)


# ---------------------------------------------------------------------- Erreichbarkeit

def _verfuegbare_tage(bed) -> float | None:
    if isinstance(bed, dict) and bed.get("form") == "zeitfenster":
        if "tage" in bed:
            return float(bed["tage"])
        if "markttage" in bed:
            return float(bed["markttage"]) / 7.0
    return None


def _mengen(bed, tage: float | None, aussen: float | None = None):
    """(ereignis-oder-statistik, menge, verfuegbare Tage, knoten) fuer jede Mengenforderung."""
    if not isinstance(bed, dict):
        return
    eigene = _verfuegbare_tage(bed)
    grenze = eigene if eigene is not None else aussen
    form = bed.get("form")
    if form == "ereignis":
        yield "ereignis", bed.get("ereignis"), bed.get("anzahl", 1), grenze, bed
    elif form == "statistik":
        yield "statistik", bed.get("statistik"), bed.get("min"), grenze, bed
    elif form in ("und", "folge"):
        for u in bed.get("bedingungen", []) or []:
            yield from _mengen(u, tage, grenze)
    elif form == "oder":
        return  # mindestens ein Zweig reicht; Zweige werden einzeln unten geprueft
    elif form == "zeitfenster":
        yield from _mengen(bed.get("bedingung"), tage, grenze)


def pruefe_ziel_erreichbar(pfad: str, bed, gesperrt: set, raten: dict, kanon: dict,
                           dauer: float | None) -> list[Befund]:
    befunde = []
    for form, wert, negiert, knoten in blaetter(bed):
        if negiert:
            continue
        if form == "ereignis" and wert in gesperrt:
            befunde.append(Befund(FEHLER, pfad, f"unerreichbar: Ziel verlangt '{wert}', das hier gesperrt "
                                                f"oder per Regel verboten ist."))
        if form == "statistik":
            s = statistik(kanon, wert) if isinstance(wert, str) else None
            if s is None:
                continue
            quellen = [e for e in s.get("aus_ereignissen", []) or []]
            if quellen and all(e in gesperrt for e in quellen) and knoten.get("min", 0) > 0:
                befunde.append(Befund(FEHLER, pfad, f"unerreichbar: '{wert}' waechst nur aus gesperrten Ereignissen."))
            if s.get("einheit") in PROZENT_EINHEITEN and isinstance(knoten.get("min"), (int, float)) and knoten["min"] > 100:
                befunde.append(Befund(FEHLER, pfad, f"unerreichbar: '{wert}' ist ein Anteil, Schwelle {knoten['min']} > 100."))
            if s.get("art") in ("zaehler", "serie") and isinstance(knoten.get("max"), (int, float)) and knoten["max"] < 0:
                befunde.append(Befund(FEHLER, pfad, f"unerreichbar: Zaehler '{wert}' kann nicht unter null liegen."))
    for form, wert, menge, tage, knoten in _mengen(bed, None):
        verfuegbar = tage if tage is not None else dauer
        if form == "ereignis":
            if not isinstance(menge, int):
                continue
            if wert not in raten:
                if menge > 1 or verfuegbar is not None:
                    befunde.append(Befund(FEHLER, pfad, f"Erreichbarkeit nicht belegbar: fuer '{wert}' steht keine "
                                                        f"Obergrenze je Spieltag in erreichbarkeit.raten_je_spieltag."))
                continue
            rate = raten[wert]
        else:
            s = statistik(kanon, wert) if isinstance(wert, str) else None
            if s is None or s.get("art") not in ("zaehler", "serie") or not isinstance(menge, (int, float)):
                continue
            quellen = [e for e in s.get("aus_ereignissen", []) or [] if e in raten and e not in gesperrt]
            if not quellen:
                befunde.append(Befund(FEHLER, pfad, f"Erreichbarkeit nicht belegbar: keine Ereignisquelle von '{wert}' "
                                                    f"hat eine Obergrenze je Spieltag."))
                continue
            rate = {"obergrenze": sum(raten[e]["obergrenze"] for e in quellen),
                    "typisch": sum(raten[e]["typisch"] for e in quellen)}
        if verfuegbar is None:
            if rate["obergrenze"] <= 0:
                befunde.append(Befund(FEHLER, pfad, f"unerreichbar: '{wert}' hat Obergrenze 0 je Spieltag."))
            continue
        moeglich = rate["obergrenze"] * verfuegbar
        if menge > moeglich + 1e-9:
            befunde.append(Befund(FEHLER, pfad, f"unerreichbar: {menge} mal '{wert}' in {verfuegbar:g} Spieltagen, "
                                                f"hoechstens {moeglich:g} moeglich."))
        elif menge > rate["typisch"] * verfuegbar + 1e-9:
            befunde.append(Befund(HINWEIS, pfad, f"anspruchsvoll: {menge} mal '{wert}' in {verfuegbar:g} Spieltagen "
                                                 f"liegt ueber dem typischen Tempo ({rate['typisch'] * verfuegbar:g})."))
    return befunde


def pruefe_erreichbarkeit(daten: dict, kanon: dict) -> list[Befund]:
    befunde = []
    er = daten.get("erreichbarkeit", {}) or {}
    raten = er.get("raten_je_spieltag", {}) or {}
    for e, r in raten.items():
        if not isinstance(r, dict) or not all(isinstance(r.get(k), (int, float)) for k in ("obergrenze", "typisch")):
            befunde.append(Befund(FEHLER, f"erreichbarkeit.raten_je_spieltag.{e}", "braucht 'obergrenze' und 'typisch' als Zahl."))
        elif r["typisch"] > r["obergrenze"]:
            befunde.append(Befund(FEHLER, f"erreichbarkeit.raten_je_spieltag.{e}", "'typisch' liegt ueber 'obergrenze'."))
    raten = {e: r for e, r in raten.items() if isinstance(r, dict) and isinstance(r.get("obergrenze"), (int, float))
             and isinstance(r.get("typisch"), (int, float))}
    sperren = er.get("haertegrad_sperren", {}) or {}
    for i, h in enumerate(liste(daten, "herausforderungen")):
        p = f"herausforderungen[{i}] ({h.get('id')})"
        gesperrt = set()
        rb = (h.get("regelbruch") or {}).get("bedingung")
        if rb is not None:
            gesperrt = {w for f, w, neg, _ in blaetter(rb) if f == "ereignis" and not neg}
        befunde.extend(pruefe_ziel_erreichbar(p, h.get("bedingung"), gesperrt, raten, kanon, None))
    for i, s in enumerate(liste(daten, "szenarien")):
        p = f"szenarien[{i}] ({s.get('id')})"
        gesperrt = set(s.get("gesperrte_ereignisse", []) or []) | set(sperren.get(s.get("haertegrad"), []) or [])
        dauer = s.get("dauer_spieltage")
        if not isinstance(dauer, int) or dauer < 1:
            befunde.append(Befund(FEHLER, p, "dauer_spieltage muss eine ganze Zahl ab 1 sein."))
            dauer = None
        befunde.extend(pruefe_ziel_erreichbar(p, s.get("bedingung"), gesperrt, raten, kanon, dauer))
    return befunde


# -------------------------------------------------------------------------- Ethik

def pruefe_ethik(daten: dict) -> list[Befund]:
    befunde = []
    fragen = {p.get("id"): p for p in liste(daten, "pruefliste") if isinstance(p, dict)}
    for p in fragen.values():
        if not isinstance(p.get("verboten_wenn"), bool) or not p.get("frage"):
            befunde.append(Befund(FEHLER, f"pruefliste ({p.get('id')})", "braucht 'frage' und 'verboten_wenn' (ja/nein)."))
    for i, m in enumerate(liste(daten, "mechanismen")):
        p = f"mechanismen[{i}] ({m.get('id')})"
        if not m.get("motive"):
            befunde.append(Befund(FEHLER, p, "kein Motiv (Antrieb) angegeben."))
        if not str(m.get("quelle", "")).strip():
            befunde.append(Befund(FEHLER, p, "keine Quelle angegeben."))
        ethik = m.get("ethik")
        if not isinstance(ethik, dict):
            befunde.append(Befund(FEHLER, p, "Ethikbewertung fehlt."))
            continue
        bew = ethik.get("bewertung")
        if bew not in ETHIK_BEWERTUNGEN:
            befunde.append(Befund(FEHLER, p, f"Ethikbewertung '{bew}' ist nicht erlaubt ({', '.join(ETHIK_BEWERTUNGEN)})."))
        if not str(ethik.get("darf_das_so", "")).strip():
            befunde.append(Befund(FEHLER, p, "'darf_das_so' fehlt."))
        if len(str(ethik.get("kippgrenze", "")).strip()) < KIPPGRENZE_MIN_ZEICHEN:
            befunde.append(Befund(FEHLER, p, f"Kippgrenze fehlt oder ist kuerzer als {KIPPGRENZE_MIN_ZEICHEN} Zeichen."))
        if bew in ("mit_auflagen", "grenzfall"):
            for feld in ("gegenmittel", "messgroesse"):
                if not str(ethik.get(feld, "")).strip():
                    befunde.append(Befund(FEHLER, p, f"Bewertung '{bew}' verlangt '{feld}'."))
        antworten = m.get("pruefung")
        if not isinstance(antworten, dict):
            befunde.append(Befund(FEHLER, p, "Pruefliste nicht beantwortet."))
            continue
        for fid, frage in fragen.items():
            if fid not in antworten:
                befunde.append(Befund(FEHLER, p, f"Prueflistenfrage '{fid}' nicht beantwortet."))
            elif not isinstance(antworten[fid], bool):
                befunde.append(Befund(FEHLER, p, f"Antwort auf '{fid}' muss ja/nein sein."))
            elif antworten[fid] == frage.get("verboten_wenn"):
                befunde.append(Befund(FEHLER, p, f"verbotene Mechanik: Antwort auf '{fid}' ({frage.get('frage')}) "
                                                 f"ist die verbotene."))
        for fid in antworten:
            if fid not in fragen:
                befunde.append(Befund(FEHLER, p, f"Antwort auf unbekannte Frage '{fid}'."))
    return befunde


# ---------------------------------------------------------------- Verbotene Mechanik

def spielertexte(obj, pfad: str = ""):
    if isinstance(obj, dict):
        for k, v in obj.items():
            if k.startswith("_") or k == "nicht_gebaut" or k == "verbotene_woerter":
                continue
            unter = f"{pfad}.{k}" if pfad else k
            if k in SPIELERTEXT_FELDER and isinstance(v, str):
                yield unter, v
            else:
                yield from spielertexte(v, unter)
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            yield from spielertexte(v, f"{pfad}[{i}]")


def pruefe_verbote(daten: dict) -> list[Befund]:
    befunde = []
    ng = {n.get("id"): n for n in liste(daten, "nicht_gebaut") if isinstance(n, dict)}
    for pid in PFLICHT_NICHT_GEBAUT:
        if pid not in ng:
            befunde.append(Befund(FEHLER, "nicht_gebaut", f"Pflichteintrag '{pid}' fehlt."))
        elif not ng[pid].get("pflicht"):
            befunde.append(Befund(FEHLER, f"nicht_gebaut ({pid})", "Pflichteintrag muss pflicht=true tragen."))
    for nid, n in ng.items():
        if not n.get("erkannt_durch"):
            befunde.append(Befund(FEHLER, f"nicht_gebaut ({nid})", "nennt keine Prueflistenfrage, die ihn erkennt."))
        if len(str(n.get("begruendung", ""))) < 30 or not str(n.get("quelle", "")).strip():
            befunde.append(Befund(FEHLER, f"nicht_gebaut ({nid})", "Begruendung oder Quelle fehlt."))
    woerter = [w.lower() for w in daten.get("verbotene_woerter", []) or []]
    for pfad, text in spielertexte(daten):
        klein = text.lower()
        for w in woerter:
            if re.search(r"(?<![a-zäöüß])" + re.escape(w) + r"(?![a-zäöüß])", klein):
                befunde.append(Befund(FEHLER, pfad, f"verbotenes Wort '{w}' in spielersichtbarem Text."))
    erlaubt_bel = set(daten.get("erlaubte_belohnungen", []) or [])
    for sch in ("herausforderungen", "szenarien"):
        for i, x in enumerate(liste(daten, sch)):
            bel = x.get("belohnung")
            p = f"{sch}[{i}] ({x.get('id')})"
            if not isinstance(bel, dict) or bel.get("art") not in erlaubt_bel:
                befunde.append(Befund(FEHLER, p, f"Belohnung muss eine von {sorted(erlaubt_bel)} sein."))
            elif bel.get("keine_spielstaerke") is not True:
                befunde.append(Befund(FEHLER, p, "Belohnung muss keine_spielstaerke=true tragen."))
            elif bel.get("art") == "titel" and not (bel.get("titel_de") and bel.get("titel_en")):
                befunde.append(Befund(FEHLER, p, "Titel braucht titel_de und titel_en."))
            if sch == "herausforderungen" and x.get("abbruch_folgenlos") is not True:
                befunde.append(Befund(FEHLER, p, "Herausforderungen muessen folgenlos abbrechbar sein."))
    av = daten.get("abendvorschau", {}) or {}
    for i, h in enumerate(liste(av, "haken")):
        p = f"abendvorschau.haken[{i}] ({h.get('id')})"
        if h.get("verfaellt_bei_pause") is not False:
            befunde.append(Befund(FEHLER, p, "ein Abendhaken darf bei Spielpause nicht verfallen."))
        if h.get("droht") is not False:
            befunde.append(Befund(FEHLER, p, "ein Abendhaken darf nicht drohen."))
        for w in ("sonst", "nur noch", "verfällt", "verfaellt", "läuft ab"):
            if w in str(h.get("beispiel_de", "")).lower():
                befunde.append(Befund(FEHLER, p, f"Drohwort '{w}' im Beispiel."))
    sk = daten.get("sammlung_kapital", {}) or {}
    if sk.get("ertrag_eur_markttag") != 0:
        befunde.append(Befund(FEHLER, "sammlung_kapital", "Ausstellen darf keinen Ertrag bringen (passive Geldquelle)."))
    if sk.get("wertsteigerung_garantiert") is not False:
        befunde.append(Befund(FEHLER, "sammlung_kapital", "keine garantierte Wertsteigerung (Klassiker koennen fallen)."))
    for i, s in enumerate(liste(daten, "szenarien")):
        p = f"szenarien[{i}] ({s.get('id')})"
        if s.get("freischaltung") != "sofort":
            befunde.append(Befund(FEHLER, p, "Szenarien sind sofort frei, nichts wird hinter Fortschritt versteckt."))
        if s.get("eigener_spielstand") is not True:
            befunde.append(Befund(FEHLER, p, "Szenarien laufen in einem eigenen Spielstand (kein Uebertrag)."))
    dienste = set(daten.get("erlaubte_dienste", []) or [])
    for i, m in enumerate(liste(daten, "mod_ausblick")):
        p = f"mod_ausblick[{i}] ({m.get('id')})"
        if m.get("status") != "ausblick":
            befunde.append(Befund(FEHLER, p, "Mod- und Editorideen sind nur Ausblick (status 'ausblick')."))
        if m.get("dienst") not in dienste and m.get("kostenpflichtig_gekennzeichnet") is not True:
            befunde.append(Befund(FEHLER, p, "zusaetzlicher Dienst ohne Kennzeichnung als kostenpflichtig."))
        if m.get("ranglisten_ausschluss") is not True:
            befunde.append(Befund(FEHLER, p, "Mods muessen von Ranglisten ausgeschlossen sein."))
    hof = daten.get("hall_of_fame", {}) or {}
    if hof.get("automatisch_aufgenommen") is not False or hof.get("eintrag_verfaellt") is not False:
        befunde.append(Befund(FEHLER, "hall_of_fame", "Eintraege werden vorgeschlagen, nicht automatisch aufgenommen, und verfallen nie."))
    if hof.get("ablehnen_folgenlos") is not True:
        befunde.append(Befund(FEHLER, "hall_of_fame", "Ablehnen eines Vorschlags muss folgenlos sein."))
    return befunde


# ------------------------------------------------------------------- Szenarien, Chronik

def pruefe_szenarien(daten: dict, kanon: dict) -> list[Befund]:
    befunde = []
    seeds: dict[int, str] = {}
    for i, s in enumerate(liste(daten, "szenarien")):
        p = f"szenarien[{i}] ({s.get('id')})"
        seed = s.get("seed")
        if isinstance(seed, bool) or not isinstance(seed, int) or not 1 <= seed <= SEED_MAX:
            befunde.append(Befund(FEHLER, p, f"seed muss eine ganze Zahl von 1 bis {SEED_MAX} sein."))
        elif seed in seeds:
            befunde.append(Befund(FEHLER, p, f"seed {seed} ist schon an {seeds[seed]} vergeben."))
        else:
            seeds[seed] = s.get("id")
        for feld in ("neue_regel_de", "neue_regel_en"):
            text = str(s.get(feld, "")).strip()
            if not text:
                befunde.append(Befund(FEHLER, p, f"'{feld}' fehlt: jedes Szenario bringt genau eine neue Regel (R4, R9 M43)."))
            elif text.count(". ") + text.count("; ") > 1:
                befunde.append(Befund(WARNUNG, p, f"'{feld}' sieht nach mehr als einer Regel aus."))
        if len(s.get("bewertung", []) or []) != 3:
            befunde.append(Befund(FEHLER, p, "Bewertung ueber genau drei Kennzahlen (Gewinn, Zufriedenheit, Ehrlichkeit)."))
        lage = s.get("startlage")
        if not isinstance(lage, dict) or not lage.get("herkunft"):
            befunde.append(Befund(FEHLER, p, "startlage braucht Werte und eine Herkunftsangabe (PLATZHALTER)."))
    return befunde


PLATZHALTER_MUSTER = re.compile(r"\{([a-z_]+)\}")


def pruefe_chronik(daten: dict, kanon: dict) -> list[Befund]:
    befunde = []
    for i, c in enumerate(liste(daten, "chronik_eintragstypen")):
        p = f"chronik_eintragstypen[{i}] ({c.get('id')})"
        buch = c.get("buch")
        if buch not in CHRONIK_BUECHER:
            befunde.append(Befund(FEHLER, p, f"buch muss eines von {CHRONIK_BUECHER} sein."))
        if c.get("steam_erfolg") is not False:
            befunde.append(Befund(FEHLER, p, "Chronikeintraege sind nie selbst Steam-Erfolge (K3 L9, §10.3)."))
        if c.get("negativ") and buch != "lebenshistorie":
            befunde.append(Befund(FEHLER, p, "negative Eintraege gehoeren nur in die Lebenshistorie."))
        if c.get("negativ") and c.get("hall_of_fame_kandidat"):
            befunde.append(Befund(FEHLER, p, "ein negativer Eintrag ist kein Hall-of-Fame-Kandidat."))
        erstes = next((w for f, w, neg, _ in blaetter(c.get("bedingung")) if f == "ereignis" and not neg), None)
        datensatz = ereignis(kanon, erstes) if erstes else None
        parameter = set((datensatz or {}).get("parameter", {})) | set(PLATZHALTER_ALLGEMEIN)
        for feld in ("vorlage_de", "vorlage_en"):
            text = c.get(feld, "")
            if not str(text).strip():
                befunde.append(Befund(FEHLER, p, f"'{feld}' fehlt."))
                continue
            if datensatz is None:
                continue
            for name in PLATZHALTER_MUSTER.findall(text):
                if name not in parameter:
                    befunde.append(Befund(FEHLER, p, f"Platzhalter '{{{name}}}' in {feld} ist kein Parameter von '{erstes}'."))
        if set(PLATZHALTER_MUSTER.findall(c.get("vorlage_de", ""))) != set(PLATZHALTER_MUSTER.findall(c.get("vorlage_en", ""))):
            befunde.append(Befund(FEHLER, p, "vorlage_de und vorlage_en nutzen verschiedene Platzhalter."))
    return befunde


# --------------------------------------------------------------- Doppelung, Rechnung

def pruefe_doppelung(daten: dict, erfolge: dict | None) -> list[Befund]:
    befunde = []
    if not erfolge:
        return [Befund(HINWEIS, ERFOLGE_DATEI, "fehlt; Doppelungspruefung gegen K3 uebersprungen.")]
    k3 = {}
    for e in erfolge.get("erfolge", []) or []:
        if isinstance(e, dict) and "bedingung" in e:
            k3[kanonisch(e["bedingung"])] = e.get("id")
    for sch in ("herausforderungen", "szenarien"):
        for i, x in enumerate(liste(daten, sch)):
            sig = kanonisch(x.get("bedingung"))
            if sig in k3:
                befunde.append(Befund(FEHLER, f"{sch}[{i}] ({x.get('id')})",
                                      f"Bedingung ist wortgleich mit dem K3-Erfolg '{k3[sig]}' - keine Doppelung."))
    return befunde


def rechne_sammlung(sk: dict) -> dict:
    g = {k: v.get("wert") for k, v in (sk.get("groessen", {}) or {}).items() if isinstance(v, dict)}
    monat = g["sockelsatz_eur_markttag"] * g["markttage_je_spielmonat"]
    return {
        "sockel_kosten_je_spielmonat_eur": monat,
        "stellplatz_kosten_je_spielmonat_eur": g["verkaufsstellplatz_eur_markttag"] * g["markttage_je_spielmonat"],
        "verkaeufe_deckungsbeitrag_v8": round(monat / g["deckungsbeitrag_je_fahrzeug_v8_eur"], 1),
        "verkaeufe_deckungsbeitrag_grundgeruest": round(monat / g["deckungsbeitrag_grundgeruest_eur"], 1),
        "verkaeufe_gewinn_v8": round(monat / g["gewinn_je_fahrzeug_v8_eur"], 1),
    }


def pruefe_sammlung(daten: dict) -> tuple[list[Befund], dict]:
    sk = daten.get("sammlung_kapital")
    if not isinstance(sk, dict):
        return [Befund(FEHLER, "sammlung_kapital", "Block fehlt.")], {}
    try:
        gerechnet = rechne_sammlung(sk)
    except (KeyError, TypeError, ZeroDivisionError) as e:
        return [Befund(FEHLER, "sammlung_kapital.groessen", f"Rechnung nicht moeglich ({e!r}).")], {}
    befunde = []
    angegeben = sk.get("rechnung", {}) or {}
    for k, v in gerechnet.items():
        if k not in angegeben:
            befunde.append(Befund(FEHLER, "sammlung_kapital.rechnung", f"'{k}' fehlt (nachgerechnet: {v})."))
        elif not math.isclose(float(angegeben[k]), float(v), abs_tol=0.051):
            befunde.append(Befund(FEHLER, "sammlung_kapital.rechnung", f"'{k}' ist {angegeben[k]}, nachgerechnet {v}."))
    return befunde, gerechnet


# ------------------------------------------------------------------------ gesamt

def pruefe_sog(basis: str) -> tuple[list[Befund], dict]:
    daten, befunde = lies_json_roh(os.path.join(basis, DATEI))
    if daten is None:
        return befunde, {}
    try:
        kanon = lade_kanon(basis)
    except KanonFehler as e:
        return befunde + [Befund(FEHLER, "kanon", str(e))], {}
    erfolge = lies_optional(basis, ERFOLGE_DATEI)
    welt = lies_optional(basis, WELT_DATEI)
    privat = lies_optional(basis, PRIVATLEBEN_DATEI)
    befunde += pruefe_kopf(daten)
    befunde += pruefe_ids(daten, kanon, erfolge)
    befunde += pruefe_verweise(daten, kanon, welt, privat)
    befunde += pruefe_bedingungen(daten, kanon)
    befunde += pruefe_erreichbarkeit(daten, kanon)
    befunde += pruefe_ethik(daten)
    befunde += pruefe_verbote(daten)
    befunde += pruefe_szenarien(daten, kanon)
    befunde += pruefe_chronik(daten, kanon)
    befunde += pruefe_doppelung(daten, erfolge)
    b, rechnung = pruefe_sammlung(daten)
    befunde += b
    kennzahlen = {
        "motive": len(liste(daten, "motive")),
        "mechanismen": len(liste(daten, "mechanismen")),
        "neu_in_k8": sum(1 for m in liste(daten, "mechanismen") if m.get("neu_in_k8")),
        "bewertungen": {b: sum(1 for m in liste(daten, "mechanismen") if (m.get("ethik") or {}).get("bewertung") == b)
                        for b in ETHIK_BEWERTUNGEN},
        "abendhaken": len(liste(daten.get("abendvorschau", {}) or {}, "haken")),
        "chronik_eintragstypen": len(liste(daten, "chronik_eintragstypen")),
        "herausforderungen": len(liste(daten, "herausforderungen")),
        "szenarien": len(liste(daten, "szenarien")),
        "nicht_gebaut": len(liste(daten, "nicht_gebaut")),
        "sammlung": rechnung,
    }
    return befunde, kennzahlen


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Prueft daten/sog.json (Kapitel K8).")
    parser.add_argument("--basis", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    parser.add_argument("--kurz", action="store_true")
    parser.add_argument("--streng", action="store_true")
    args = parser.parse_args(argv)
    befunde, kz = pruefe_sog(args.basis)
    if not args.kurz and kz:
        print("Pruefung daten/sog.json (K8)")
        print("-" * 72)
        for k in ("motive", "mechanismen", "neu_in_k8", "abendhaken", "chronik_eintragstypen",
                  "herausforderungen", "szenarien", "nicht_gebaut"):
            print(f"  {k:24s} {kz[k]}")
        print(f"  {'ethikbewertungen':24s} " + ", ".join(f"{b} {n}" for b, n in kz["bewertungen"].items()))
        s = kz.get("sammlung") or {}
        if s:
            print(f"  Schaustueck je Spielmonat: {s['sockel_kosten_je_spielmonat_eur']} EUR = "
                  f"{s['verkaeufe_deckungsbeitrag_v8']} Verkaeufe DB nach V8 "
                  f"({s['verkaeufe_deckungsbeitrag_grundgeruest']} nach Grundgeruest), "
                  f"{s['verkaeufe_gewinn_v8']} Verkaeufe Gewinn nach V8")
        print("-" * 72)
    for b in befunde:
        if b.stufe != HINWEIS or not args.kurz:
            print(b)
    fehler = sum(1 for b in befunde if b.stufe == FEHLER)
    warnungen = sum(1 for b in befunde if b.stufe == WARNUNG)
    hinweise = sum(1 for b in befunde if b.stufe == HINWEIS)
    print(f"Ergebnis: {fehler} Fehler, {warnungen} Warnungen, {hinweise} Hinweise.")
    if fehler or (args.streng and warnungen):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
