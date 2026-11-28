#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer daten/meilensteine.json (Kapitel 06: Produktion, Meilensteine, Veroeffentlichung).

Was dieses Skript prueft:
  1. Datei: echtes UTF-8 ohne BOM, LF, gueltiges JSON, Kopffelder, Pflichtbloecke.
  2. IDs: Kanon-Konvention, eindeutig in der Datei, keine Doppelung mit IDs aus dem Kanon (samt
     Vorschlagsdateien) und aus den anderen Datendateien in daten/.
  3. Abhaengigkeiten: jede Abhaengigkeit (Meilenstein und Arbeitspaket) existiert, keine Zyklen,
     kein Arbeitspaket haengt an einem Paket eines spaeteren Meilensteins.
  4. Abnahmekriterien: nicht leer, pruefbar formuliert (Messgroesse, Vergleich, Zahl, Einheit,
     Messmethode; kein reines Adjektiv; ein weiches Wort nur zusammen mit einer Zahl), Verweise auf
     Kanon-Ereignisse, Kanon-Statistiken und Erfolge aus daten/erfolge.json existieren.
  5. Summen: Aufwand je Meilenstein = Summe der Arbeitspakete (min, mittel, max), min <= mittel <= max,
     Gesamtsumme stimmt.
  6. Steam-Termine: Bezug existiert, Abstandsregeln (Pflicht: FEHLER, Empfehlung: WARNUNG) halten im
     berechneten Kalender.
  7. Geld: jeder Kostenposten hat Herkunft und Kennzeichnung kostenpflichtig; die Einnahmeszenarien
     werden aus den Annahmen nachgerechnet.
  8. Risiken: jeder Meilenstein hat mindestens ein Risiko, jedes Risiko eine Gegenmassnahme.

Befundstufen: FEHLER (Exit 1), WARNUNG (Exit 0, mit --streng 1), HINWEIS.

Aufruf:
    python3 tools/validate_meilensteine.py            # pruefen, mit Kalender und Szenarien
    python3 tools/validate_meilensteine.py --kurz     # nur Befunde und Ergebniszeile
    python3 tools/validate_meilensteine.py --streng   # Warnungen zaehlen wie Fehler
    python3 tools/validate_meilensteine.py --basis /pfad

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

from kanon_lib import ID_MUSTER, KanonFehler, ereignis_ids, lade_kanon, statistik_ids  # noqa: E402

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

DATEI = os.path.join("daten", "meilensteine.json")
ERFOLGE_DATEI = os.path.join("daten", "erfolge.json")

KOPFFELDER = ("kapitel", "version", "regelversion", "stand", "_hinweis", "_status")
PFLICHTBLOECKE = ("planung", "summe_aufwand_wochen", "meilensteine", "steam", "kostenposten",
                  "einnahmen_annahmen", "einnahmen_szenarien", "risiken")
VERGLEICHE = ("<", "<=", "==", ">=", ">")
STATUS = ("offen", "in_arbeit", "erledigt")
PUNKTE = ("beginn", "ende")
REGELARTEN = ("pflicht", "empfehlung")
WAHRSCHEINLICHKEITEN = ("niedrig", "mittel", "hoch")
KOSTENARTEN = ("pflicht", "empfohlen", "optional", "vorhanden", "nicht_geplant")
AUFWANDFELDER = ("min", "mittel", "max")
TOLERANZ_EUR = 0.02

# Weiche Woerter: allein sind sie kein Abnahmekriterium. Mit einer Zahl daneben sind sie erlaubt
# ("stabil: unter 1 Absturz je 20 Stunden").
WEICHE_WOERTER = {
    "gut", "gute", "guter", "gutes", "besser", "schoen", "schön", "stabil", "fluessig", "flüssig",
    "schnell", "spassig", "spaßig", "intuitiv", "ausreichend", "angemessen", "ordentlich", "sauber",
    "fertig", "vollstaendig", "vollständig", "solide", "poliert", "rund", "ansprechend", "hochwertig",
    "attraktiv", "einfach", "klar", "verstaendlich", "verständlich", "zufriedenstellend", "okay", "ok",
}
FUELLWOERTER = {"und", "oder", "sehr", "ist", "sind", "wirkt", "wirken", "das", "die", "der", "spiel",
                "es", "alles", "moeglichst", "möglichst", "ganz", "insgesamt", "sein", "soll", "muss"}
MIN_WOERTER_TEXT = 6
MIN_WOERTER_METHODE = 2


class Befund:
    def __init__(self, stufe: str, ort: str, text: str):
        self.stufe, self.ort, self.text = stufe, ort, text

    def __repr__(self) -> str:
        return f"{self.stufe:8} {self.ort}: {self.text}"


# ------------------------------------------------------------------------------- Datei lesen

def lies_json_roh(pfad: str) -> tuple[object | None, list[Befund]]:
    befunde: list[Befund] = []
    ort = os.path.basename(pfad)
    try:
        with open(pfad, "rb") as f:
            roh = f.read()
    except OSError as e:
        return None, [Befund(FEHLER, ort, f"nicht lesbar: {e}")]
    if roh.startswith(b"\xef\xbb\xbf"):
        befunde.append(Befund(FEHLER, ort, "beginnt mit BOM; UTF-8 ohne BOM verlangt"))
    if b"\r" in roh:
        befunde.append(Befund(FEHLER, ort, "enthaelt CR; nur LF erlaubt"))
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


def eigene_ids(obj, pfad: str = "") -> list[tuple[str, str]]:
    """Alle (id, pfad) in Dokumentreihenfolge, mit Doppelungen."""
    aus: list[tuple[str, str]] = []
    if isinstance(obj, dict):
        if isinstance(obj.get("id"), str):
            aus.append((obj["id"], pfad or "(Wurzel)"))
        for k, v in obj.items():
            aus.extend(eigene_ids(v, f"{pfad}.{k}" if pfad else k))
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            aus.extend(eigene_ids(v, f"{pfad}[{i}]"))
    return aus


def liste(daten: dict, schluessel: str) -> list:
    wert = daten.get(schluessel)
    return wert if isinstance(wert, list) else []


def _zahl(wert) -> bool:
    return isinstance(wert, (int, float)) and not isinstance(wert, bool)


# ------------------------------------------------------------------------------- 1 Kopf

def pruefe_kopf(daten: dict) -> list[Befund]:
    befunde = []
    for feld in KOPFFELDER:
        if feld not in daten:
            befunde.append(Befund(FEHLER, "Kopf", f"Kopffeld '{feld}' fehlt"))
    if daten.get("kapitel") != "06":
        befunde.append(Befund(FEHLER, "Kopf", f"kapitel muss '06' sein, ist {daten.get('kapitel')!r}"))
    for block in PFLICHTBLOECKE:
        if block not in daten:
            befunde.append(Befund(FEHLER, "Kopf", f"Pflichtblock '{block}' fehlt"))
    return befunde


# ------------------------------------------------------------------------------- 2 IDs

def pruefe_ids(daten: dict, fremde_ids: set) -> list[Befund]:
    befunde = []
    gesehen: dict[str, str] = {}
    for eid, pfad in eigene_ids(daten):
        if not ID_MUSTER.match(eid):
            befunde.append(Befund(FEHLER, pfad, f"ID '{eid}' verstoesst gegen die Konvention"))
        if eid in gesehen:
            befunde.append(Befund(FEHLER, pfad, f"doppelte ID '{eid}' (zuerst {gesehen[eid]})"))
        else:
            gesehen[eid] = pfad
        if eid in fremde_ids:
            befunde.append(Befund(FEHLER, pfad, f"ID '{eid}' gibt es schon im Kanon oder in einer anderen Datendatei"))
    return befunde


# ------------------------------------------------------------------------------- 3 Abhaengigkeiten

def finde_zyklus(kanten: dict[str, list[str]]) -> list[str] | None:
    """Tiefensuche; gibt einen Zyklus als Liste zurueck oder None."""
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

    for knoten in kanten:
        if farbe.get(knoten, 0) == 0:
            gefunden = besuche(knoten)
            if gefunden:
                return gefunden
    return None


def topologische_reihenfolge(kanten: dict[str, list[str]]) -> list[str]:
    """Reihenfolge, in der jeder Knoten nach seinen Abhaengigkeiten kommt (zyklusfrei vorausgesetzt)."""
    aus: list[str] = []
    fertig: set[str] = set()

    def besuche(k: str) -> None:
        if k in fertig:
            return
        fertig.add(k)
        for v in kanten.get(k, []):
            if v in kanten:
                besuche(v)
        aus.append(k)

    for k in kanten:
        besuche(k)
    return aus


def pruefe_abhaengigkeiten(daten: dict) -> list[Befund]:
    befunde = []
    meilensteine = liste(daten, "meilensteine")
    m_kanten: dict[str, list[str]] = {}
    ap_kanten: dict[str, list[str]] = {}
    ap_meilenstein: dict[str, str] = {}
    for m in meilensteine:
        mid = m.get("id", "?")
        m_kanten[mid] = list(m.get("abhaengigkeiten", []))
        for a in m.get("arbeitspakete", []):
            ap_kanten[a.get("id", "?")] = list(a.get("abhaengigkeiten", []))
            ap_meilenstein[a.get("id", "?")] = mid
    for mid, abh in m_kanten.items():
        for z in abh:
            if z not in m_kanten:
                befunde.append(Befund(FEHLER, mid, f"Abhaengigkeit '{z}' ist kein Meilenstein"))
            if z == mid:
                befunde.append(Befund(FEHLER, mid, "haengt von sich selbst ab"))
    for aid, abh in ap_kanten.items():
        for z in abh:
            if z not in ap_kanten:
                befunde.append(Befund(FEHLER, aid, f"Abhaengigkeit '{z}' ist kein Arbeitspaket"))
    for name, kanten in (("Meilensteine", m_kanten), ("Arbeitspakete", ap_kanten)):
        zyklus = finde_zyklus(kanten)
        if zyklus:
            befunde.append(Befund(FEHLER, name, "Zyklus: " + " -> ".join(zyklus)))
    # Ein Paket darf nicht von einem Paket eines Meilensteins abhaengen, der erst danach kommt.
    if not finde_zyklus(m_kanten):
        vorgaenger: dict[str, set[str]] = {}
        for mid in topologische_reihenfolge(m_kanten):
            menge: set[str] = set()
            for z in m_kanten[mid]:
                if z in m_kanten:
                    menge |= {z} | vorgaenger.get(z, set())
            vorgaenger[mid] = menge
        for aid, abh in ap_kanten.items():
            eigen = ap_meilenstein[aid]
            for z in abh:
                if z in ap_meilenstein:
                    anderer = ap_meilenstein[z]
                    if anderer != eigen and anderer not in vorgaenger.get(eigen, set()):
                        befunde.append(Befund(FEHLER, aid, f"haengt an '{z}' aus {anderer}, der nicht vor {eigen} liegt"))
    return befunde


# ------------------------------------------------------------------------------- 4 Abnahmekriterien

def _woerter(text: str) -> list[str]:
    return [w for w in re.split(r"[^0-9A-Za-zÄÖÜäöüß_]+", text.lower()) if w]


def kriterium_problem(k: dict) -> list[str]:
    """Was an einem Abnahmekriterium nicht pruefbar ist (leere Liste = in Ordnung)."""
    probleme = []
    text = k.get("text")
    if not isinstance(text, str) or not text.strip():
        return ["Text fehlt oder ist leer"]
    woerter = _woerter(text)
    inhalt = [w for w in woerter if w not in FUELLWOERTER]
    if inhalt and all(w in WEICHE_WOERTER for w in inhalt):
        probleme.append(f"reines Adjektiv ohne Messung: {text!r}")
    elif len(woerter) < MIN_WOERTER_TEXT:
        probleme.append(f"zu kurz fuer ein pruefbares Kriterium (unter {MIN_WOERTER_TEXT} Woerter): {text!r}")
    hat_zahl = any(ch.isdigit() for ch in text)
    weich = [w for w in woerter if w in WEICHE_WOERTER]
    if weich and not hat_zahl:
        probleme.append(f"weiches Wort {weich[0]!r} ohne Zahl im Text")
    mg = k.get("messgroesse")
    if not isinstance(mg, str) or not ID_MUSTER.match(mg) or mg in WEICHE_WOERTER:
        probleme.append("messgroesse fehlt oder ist kein Bezeichner")
    if k.get("vergleich") not in VERGLEICHE:
        probleme.append(f"vergleich muss einer von {VERGLEICHE} sein")
    if not _zahl(k.get("zielwert")):
        probleme.append("zielwert muss eine Zahl sein")
    if not isinstance(k.get("einheit"), str) or not k.get("einheit", "").strip():
        probleme.append("einheit fehlt")
    methode = k.get("messmethode")
    if not isinstance(methode, str) or len(_woerter(methode)) < MIN_WOERTER_METHODE:
        probleme.append("messmethode fehlt oder ist zu knapp")
    return probleme


def pruefe_kriterien(daten: dict, ereignisse: set, statistiken: set, erfolge: set | None) -> list[Befund]:
    befunde = []
    for m in liste(daten, "meilensteine"):
        mid = m.get("id", "?")
        kriterien = m.get("abnahmekriterien", [])
        if not kriterien:
            befunde.append(Befund(FEHLER, mid, "keine Abnahmekriterien"))
        for k in kriterien:
            ort = f"{mid}.{k.get('id', '?')}"
            for p in kriterium_problem(k):
                befunde.append(Befund(FEHLER, ort, p))
            for e in k.get("kanon_ereignisse", []):
                if ereignisse and e not in ereignisse:
                    befunde.append(Befund(FEHLER, ort, f"Kanon-Ereignis '{e}' unbekannt"))
            for s in k.get("kanon_statistiken", []):
                if statistiken and s not in statistiken:
                    befunde.append(Befund(FEHLER, ort, f"Kanon-Statistik '{s}' unbekannt"))
            for e in k.get("erfolge", []):
                if erfolge is None:
                    befunde.append(Befund(HINWEIS, ort, f"daten/erfolge.json fehlt; Erfolg '{e}' ungeprueft"))
                elif e not in erfolge:
                    befunde.append(Befund(FEHLER, ort, f"Erfolg '{e}' nicht in daten/erfolge.json"))
        if not m.get("risiken"):
            befunde.append(Befund(FEHLER, mid, "keine Risiken genannt"))
        if m.get("status") not in STATUS:
            befunde.append(Befund(FEHLER, mid, f"status muss einer von {STATUS} sein"))
        if not isinstance(m.get("ziel"), str) or len(_woerter(m.get("ziel", ""))) < MIN_WOERTER_TEXT:
            befunde.append(Befund(FEHLER, mid, "ziel fehlt oder ist zu knapp"))
        if m.get("entscheidungsstelle") and not m.get("entscheidung"):
            befunde.append(Befund(FEHLER, mid, "Entscheidungsstelle ohne Text 'entscheidung'"))
    return befunde


# ------------------------------------------------------------------------------- 5 Summen

def summen(daten: dict) -> dict[str, dict[str, float]]:
    """Aufwand je Meilenstein aus den Arbeitspaketen."""
    aus = {}
    for m in liste(daten, "meilensteine"):
        aus[m.get("id", "?")] = {f: round(sum(float(a.get("wochen", {}).get(f, 0)) for a in m.get("arbeitspakete", [])), 2)
                                 for f in AUFWANDFELDER}
    return aus


def pruefe_summen(daten: dict) -> list[Befund]:
    befunde = []
    berechnet = summen(daten)
    for m in liste(daten, "meilensteine"):
        mid = m.get("id", "?")
        for a in m.get("arbeitspakete", []):
            w = a.get("wochen", {})
            if not all(_zahl(w.get(f)) for f in AUFWANDFELDER):
                befunde.append(Befund(FEHLER, a.get("id", "?"), "wochen braucht min, mittel, max als Zahl"))
            elif not (0 < w["min"] <= w["mittel"] <= w["max"]):
                befunde.append(Befund(FEHLER, a.get("id", "?"), "verlangt 0 < min <= mittel <= max"))
            if not a.get("dateien"):
                befunde.append(Befund(WARNUNG, a.get("id", "?"), "keine Dateien genannt"))
        angegeben = m.get("aufwand_wochen", {})
        for f in AUFWANDFELDER:
            if not _zahl(angegeben.get(f)) or abs(angegeben[f] - berechnet[mid][f]) > 1e-6:
                befunde.append(Befund(FEHLER, mid, f"aufwand_wochen.{f} = {angegeben.get(f)!r}, Summe der "
                                                   f"Arbeitspakete = {berechnet[mid][f]}"))
    gesamt = daten.get("summe_aufwand_wochen", {})
    for f in AUFWANDFELDER:
        soll = round(sum(b[f] for b in berechnet.values()), 2)
        if not _zahl(gesamt.get(f)) or abs(gesamt[f] - soll) > 1e-6:
            befunde.append(Befund(FEHLER, "summe_aufwand_wochen", f"{f} = {gesamt.get(f)!r}, berechnet {soll}"))
    return befunde


# ------------------------------------------------------------------------------- 6 Steam-Kalender

def kalenderfaktor(daten: dict) -> float:
    p = daten.get("planung", {})
    return p["stunden_je_personenwoche"] / p["wochenstunden"] * (1 + p["puffer"])


def kalender(daten: dict) -> dict[str, tuple[float, float]]:
    """Beginn und Ende je Meilenstein in Kalenderwochen ab heute (mittlerer Aufwand)."""
    faktor = kalenderfaktor(daten)
    ms = {m["id"]: m for m in liste(daten, "meilensteine")}
    kanten = {mid: list(m.get("abhaengigkeiten", [])) for mid, m in ms.items()}
    aus: dict[str, tuple[float, float]] = {}
    for mid in topologische_reihenfolge(kanten):
        beginn = max((aus[z][1] for z in kanten[mid] if z in aus), default=0.0)
        aus[mid] = (beginn, beginn + ms[mid].get("aufwand_wochen", {}).get("mittel", 0) * faktor)
    return aus


def steam_termine(daten: dict, kal: dict[str, tuple[float, float]]) -> dict[str, float]:
    aus = {}
    for t in daten.get("steam", {}).get("termine", []):
        if t.get("bezug") in kal and t.get("punkt") in PUNKTE and _zahl(t.get("versatz_wochen")):
            basis = kal[t["bezug"]][0 if t["punkt"] == "beginn" else 1]
            aus[t["id"]] = round(basis + t["versatz_wochen"], 2)
    return aus


def pruefe_steam(daten: dict) -> list[Befund]:
    befunde = []
    p = daten.get("planung", {})
    for feld in ("stunden_je_personenwoche", "wochenstunden", "puffer"):
        if not _zahl(p.get(feld)) or p.get(feld) < 0 or (feld != "puffer" and p.get(feld) == 0):
            return [Befund(FEHLER, "planung", f"'{feld}' fehlt oder ist ungueltig")]
    ms_ids = {m.get("id") for m in liste(daten, "meilensteine")}
    steam = daten.get("steam", {})
    termine = steam.get("termine", [])
    if not termine:
        befunde.append(Befund(FEHLER, "steam", "keine Termine"))
    for t in termine:
        ort = t.get("id", "?")
        if t.get("bezug") not in ms_ids:
            befunde.append(Befund(FEHLER, ort, f"Bezug '{t.get('bezug')}' ist kein Meilenstein"))
        if t.get("punkt") not in PUNKTE:
            befunde.append(Befund(FEHLER, ort, f"punkt muss {PUNKTE} sein"))
        if not _zahl(t.get("versatz_wochen")):
            befunde.append(Befund(FEHLER, ort, "versatz_wochen muss eine Zahl sein"))
        if not t.get("was"):
            befunde.append(Befund(FEHLER, ort, "'was' fehlt"))
    if any(b.stufe == FEHLER for b in befunde) or finde_zyklus(
            {m["id"]: m.get("abhaengigkeiten", []) for m in liste(daten, "meilensteine")}):
        return befunde
    kal = kalender(daten)
    zeiten = steam_termine(daten, kal)
    for r in steam.get("regeln", []):
        ort = r.get("id", "?")
        if r.get("von") not in zeiten or r.get("bis") not in zeiten:
            befunde.append(Befund(FEHLER, ort, "von oder bis ist kein Steam-Termin"))
            continue
        if r.get("art") not in REGELARTEN:
            befunde.append(Befund(FEHLER, ort, f"art muss {REGELARTEN} sein"))
            continue
        if not r.get("quelle"):
            befunde.append(Befund(FEHLER, ort, "quelle fehlt"))
        abstand = zeiten[r["bis"]] - zeiten[r["von"]]
        if abstand < r.get("mindestabstand_wochen", 0):
            stufe = FEHLER if r["art"] == "pflicht" else WARNUNG
            befunde.append(Befund(stufe, ort, f"{r['von']} -> {r['bis']}: {abstand:.1f} Wochen, verlangt "
                                              f"mindestens {r['mindestabstand_wochen']}"))
    # Kein Steam-Termin darf vor Beginn des Projekts liegen.
    for tid, w in zeiten.items():
        if w < 0:
            befunde.append(Befund(FEHLER, tid, f"liegt {w} Wochen vor heute"))
    return befunde


# ------------------------------------------------------------------------------- 7 Geld

def rechne_szenario(daten: dict, sz: dict) -> dict:
    a = daten["einnahmen_annahmen"]
    kosten = {k["id"]: k["eur"] for k in liste(daten, "kostenposten")}
    netto = (a["listenpreis_eur"] / (1 + a["mwst"]) * a["realisierungsfaktor"] * (1 - a["rueckerstattung"])
             * (1 - a["steam_anteil"]))
    einheiten = round(sz["wunschlisten"] * sz["konversion_woche1"] * a["faktor_jahr1"])
    auszahlung = einheiten * netto
    kost = sum(kosten.get(k, 0) for k in sz["kostenposten"])
    gewinn = auszahlung - kost
    basis = max(0, math.floor(gewinn / 100) * 100 - a["gewst_freibetrag"])
    mess = basis * a["gewst_messzahl"]
    gewst = mess * a["gewst_hebesatz"]
    est = max(0.0, gewinn) * sz["est_satz"]
    anrechnung = min(gewst, a["anrechnungsfaktor"] * mess, est)
    steuern = est - anrechnung + gewst
    nach = gewinn - steuern
    p = daten["planung"]
    stunden = daten["summe_aufwand_wochen"]["mittel"] * p["stunden_je_personenwoche"] * (1 + p["puffer"])
    return {"netto_je_einheit_eur": netto, "einheiten_jahr1": einheiten, "auszahlung_eur": auszahlung,
            "kosten_eur": kost, "gewinn_vor_steuern_eur": gewinn, "gewerbesteuer_eur": gewst,
            "steuern_gesamt_eur": steuern, "nach_steuern_eur": nach, "stundenlohn_eur": nach / stunden if stunden else 0.0}


def pruefe_geld(daten: dict) -> list[Befund]:
    befunde = []
    kosten_ids = set()
    for k in liste(daten, "kostenposten"):
        ort = k.get("id", "?")
        kosten_ids.add(ort)
        if not _zahl(k.get("eur")) or k["eur"] < 0:
            befunde.append(Befund(FEHLER, ort, "eur muss eine Zahl >= 0 sein"))
        if not k.get("herkunft"):
            befunde.append(Befund(FEHLER, ort, "herkunft fehlt (jede Zahl braucht Herkunft)"))
        if not isinstance(k.get("kostenpflichtig"), bool):
            befunde.append(Befund(FEHLER, ort, "kostenpflichtig muss true oder false sein"))
        if k.get("art") not in KOSTENARTEN:
            befunde.append(Befund(FEHLER, ort, f"art muss einer von {KOSTENARTEN} sein"))
        if _zahl(k.get("eur")) and k["eur"] > 0 and k.get("kostenpflichtig") is False:
            befunde.append(Befund(FEHLER, ort, "Betrag > 0, aber nicht als kostenpflichtig gekennzeichnet"))
    a = daten.get("einnahmen_annahmen", {})
    noetig = ("listenpreis_eur", "mwst", "realisierungsfaktor", "rueckerstattung", "steam_anteil", "faktor_jahr1",
              "gewst_freibetrag", "gewst_messzahl", "gewst_hebesatz", "anrechnungsfaktor")
    fehlend = [n for n in noetig if not _zahl(a.get(n))]
    if fehlend:
        return befunde + [Befund(FEHLER, "einnahmen_annahmen", f"fehlt: {', '.join(fehlend)}")]
    herkunft = a.get("_herkunft", {})
    for n in noetig:
        if not any(h == n or n.startswith(h) for h in herkunft):
            befunde.append(Befund(WARNUNG, "einnahmen_annahmen", f"keine Herkunft fuer '{n}'"))
    szenarien = liste(daten, "einnahmen_szenarien")
    if len(szenarien) < 3:
        befunde.append(Befund(FEHLER, "einnahmen_szenarien", "mindestens drei Szenarien verlangt"))
    for sz in szenarien:
        ort = sz.get("id", "?")
        if not all(_zahl(sz.get(f)) for f in ("wunschlisten", "konversion_woche1", "est_satz")):
            befunde.append(Befund(FEHLER, ort, "wunschlisten, konversion_woche1, est_satz muessen Zahlen sein"))
            continue
        for kid in sz.get("kostenposten", []):
            if kid not in kosten_ids:
                befunde.append(Befund(FEHLER, ort, f"Kostenposten '{kid}' unbekannt"))
        soll = rechne_szenario(daten, sz)
        ist = sz.get("ergebnis", {})
        for feld, wert in soll.items():
            if not _zahl(ist.get(feld)) or abs(ist[feld] - wert) > TOLERANZ_EUR + 1e-9:
                befunde.append(Befund(FEHLER, ort, f"ergebnis.{feld} = {ist.get(feld)!r}, nachgerechnet {wert:.2f}"))
    return befunde


# ------------------------------------------------------------------------------- 8 Risiken

def pruefe_risiken(daten: dict) -> list[Befund]:
    befunde = []
    alle = list(liste(daten, "risiken"))
    for m in liste(daten, "meilensteine"):
        alle.extend(m.get("risiken", []))
    for r in alle:
        ort = r.get("id", "?")
        for feld in ("text", "wirkung", "gegenmassnahme"):
            if not isinstance(r.get(feld), str) or not r[feld].strip():
                befunde.append(Befund(FEHLER, ort, f"'{feld}' fehlt"))
        if r.get("wahrscheinlichkeit") not in WAHRSCHEINLICHKEITEN:
            befunde.append(Befund(FEHLER, ort, f"wahrscheinlichkeit muss {WAHRSCHEINLICHKEITEN} sein"))
    return befunde


# ------------------------------------------------------------------------------- Gesamt

def pruefe_daten(daten: dict, fremde_ids: set, ereignisse: set, statistiken: set,
                 erfolge: set | None) -> list[Befund]:
    befunde = pruefe_kopf(daten)
    if any(b.stufe == FEHLER for b in befunde):
        return befunde
    befunde += pruefe_ids(daten, fremde_ids)
    befunde += pruefe_abhaengigkeiten(daten)
    befunde += pruefe_kriterien(daten, ereignisse, statistiken, erfolge)
    befunde += pruefe_summen(daten)
    befunde += pruefe_steam(daten)
    befunde += pruefe_geld(daten)
    befunde += pruefe_risiken(daten)
    return befunde


def fremde_ids_laden(basis: str, kanon: dict) -> set:
    ids = alle_ids(kanon)
    ordner = os.path.join(basis, "daten")
    for name in sorted(os.listdir(ordner)):
        if name.endswith(".json") and name not in ("kanon.json", "meilensteine.json"):
            obj, _ = lies_json_roh(os.path.join(ordner, name))
            if obj is not None:
                alle_ids(obj, ids)
    return ids


def pruefe_meilensteine(basis: str) -> tuple[list[Befund], dict | None]:
    daten, befunde = lies_json_roh(os.path.join(basis, DATEI))
    if daten is None or not isinstance(daten, dict):
        return befunde or [Befund(FEHLER, DATEI, "oberste Ebene ist kein Objekt")], None
    try:
        kanon = lade_kanon(basis)
    except KanonFehler as e:
        return befunde + [Befund(FEHLER, "kanon", f"Kanon nicht ladbar: {e}")], daten
    erfolge_obj, _ = lies_json_roh(os.path.join(basis, ERFOLGE_DATEI))
    erfolge = alle_ids(erfolge_obj) if erfolge_obj is not None else None
    befunde += pruefe_daten(daten, fremde_ids_laden(basis, kanon), set(ereignis_ids(kanon)),
                            set(statistik_ids(kanon)), erfolge)
    return befunde, daten


def uebersicht(daten: dict) -> str:
    zeilen = []
    faktor = kalenderfaktor(daten)
    p = daten["planung"]
    zeilen.append(f"Kalender bei {p['wochenstunden']} h/Woche und {int(p['puffer'] * 100)} % Puffer "
                  f"(Faktor {faktor:.2f} Kalenderwochen je Personenwoche):")
    kal = kalender(daten)
    for m in liste(daten, "meilensteine"):
        b, e = kal[m["id"]]
        w = m["aufwand_wochen"]
        zeilen.append(f"  {m['kuerzel']:3} {m['id']:22} PW {w['min']:5.2f}/{w['mittel']:5.2f}/{w['max']:5.2f}  "
                      f"Woche {b:6.1f} bis {e:6.1f}")
    s = daten["summe_aufwand_wochen"]
    zeilen.append(f"  Summe Personenwochen min/mittel/max: {s['min']}/{s['mittel']}/{s['max']}")
    zeilen.append("Steam-Termine (Kalenderwoche ab heute):")
    for tid, w in sorted(steam_termine(daten, kal).items(), key=lambda x: x[1]):
        zeilen.append(f"  {w:6.1f}  {tid}")
    zeilen.append("Einnahmeszenarien erstes Jahr:")
    for sz in liste(daten, "einnahmen_szenarien"):
        r = rechne_szenario(daten, sz)
        zeilen.append(f"  {sz['name']:10} {r['einheiten_jahr1']:6d} Stueck  Auszahlung {r['auszahlung_eur']:10.2f}  "
                      f"nach Steuern {r['nach_steuern_eur']:10.2f}  je Stunde {r['stundenlohn_eur']:6.2f} EUR")
    return "\n".join(zeilen)


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--basis", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    ap.add_argument("--kurz", action="store_true")
    ap.add_argument("--streng", action="store_true")
    args = ap.parse_args(argv)
    befunde, daten = pruefe_meilensteine(args.basis)
    for b in befunde:
        print(b)
    fehler = sum(1 for b in befunde if b.stufe == FEHLER)
    warnungen = sum(1 for b in befunde if b.stufe == WARNUNG)
    if not args.kurz and daten is not None and fehler == 0:
        print(uebersicht(daten))
    ergebnis = "IN ORDNUNG" if fehler == 0 and not (args.streng and warnungen) else "NICHT IN ORDNUNG"
    print(f"{ergebnis}: {fehler} Fehler, {warnungen} Warnungen, "
          f"{sum(1 for b in befunde if b.stufe == HINWEIS)} Hinweise.")
    return 0 if ergebnis == "IN ORDNUNG" else 1


if __name__ == "__main__":
    sys.exit(main())
