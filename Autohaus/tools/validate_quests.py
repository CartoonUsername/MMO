#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer Hauptquest, Nebenquests und Figurenbeziehungen des Spiels "Autohaus" (Arbeitstitel).

Geprueft wird daten/quests.json gegen daten/kanon.json (mit allen Vorschlagsdateien), daten/welt.json,
daten/fahrzeuge.json und das Wirtschaftsmodell in daten/preismodell.json (nur gelesen).
Kapiteltext: docs/kapitel/K4-Kampagne-und-Quests.md.

Was dieses Skript prueft:
  1. UTF-8, gueltiges JSON, Kopf vollstaendig, Zeilenenden LF.
  2. IDs: Muster des Kanons, keine Umlaute, keine Doppelungen (Akte, Quests, Schritte, Entscheidungen,
     Optionen innerhalb ihrer Quest).
  3. Jede Bedingung (freischaltung, abschluss, Schritt-trigger, gewinnen/verlieren, ohne_geschichte_ueber)
     ist nach kanon_lib.pruefe_trigger gueltig.
  4. Auftraggeber, weitere Figuren, Szenenpersonen und Orte stehen in welt.json UND im Kanon; Modelle in
     fahrzeuge.json; Raenge in kanon.haendlerraenge.
  5. Freischaltungsgraph: keine Zyklen, jede Quest und jeder Akt erreichbar, jede verlangte Wahl existiert,
     keine Bedingung verlangt zwei verschiedene Wahlen derselben Entscheidung zugleich. Zusaetzlich:
     welche Nebenquests ohne Hauptgeschichte erreichbar sind (Vorgabe: mindestens 60 Prozent).
  6. Akte bilden eine Kette 1 bis n; jede Funktion eines Akts hat einen Weg ohne Geschichte.
  7. Deutsch und Englisch vollstaendig (jedes *_de hat ein *_en und umgekehrt, Pflichtfelder gefuellt).
  8. Geld: Belohnung (Geld + Sachwert, Maximum ueber alle Optionen) <= Deckel aus preismodell.json je Rang
     und Groesse; nie mehr als eine Woche ehrlicher Arbeit; der erklaerte Rang ist durch die Freischaltung
     wirklich erzwungen; Summe aller Questbelohnungen je Rangphase <= 15 Prozent des ehrlichen Gewinns
     dieser Phase (Warnung ab 10 Prozent); Belohnung je Questminute nicht hoeher als 1,5 x ehrlicher
     Handel je Minute (Warnung).
  9. Wiederholbare Quests bringen kein Geld und keinen Sachwert. Quests privater Figuren bringen kein Geld
     und keinen Preisvorteil (Kanon-Leitplanke). Preisvorteile sind immer begrenzt.
 10. Jede Quest hat Haendlerarbeit: mindestens ein Schritt und mindestens die Haelfte der Schritte sind
     Einkauf, Pruefung, Verkauf, Verhandlung, Werkstatt, Auktion oder Buchhaltung - keine Botengaenge.
 11. Figurenbeziehungen: alle 18 Figuren genau einmal, bekannte Achsen, private Figuren ohne Preis- oder
     Geldwirkung, kein Verlust durch Untaetigkeit (zeitfenster mit nicht).
 12. Mindestens 30 Nebenquests, alle zehn Arten vertreten, mindestens 8 dauerhafte Entscheidungen.

Befunde: FEHLER (Exit 1), WARNUNG (Exit 0, mit --streng 1), HINWEIS.

Aufruf:
    python3 tools/validate_quests.py              # pruefen und Bericht
    python3 tools/validate_quests.py --kurz       # nur Ergebniszeilen
    python3 tools/validate_quests.py --streng     # Warnungen zaehlen als Fehler
    python3 tools/validate_quests.py --basis /pfad

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import itertools
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kanon_lib import KanonFehler, lade_kanon, pruefe_trigger  # noqa: E402

FEHLER, WARNUNG, HINWEIS = "FEHLER", "WARNUNG", "HINWEIS"

ID_MUSTER = re.compile(r"^[a-z][a-z0-9_]{0,47}$")
ARTEN = ("beschaffung", "rettung", "erbschaft", "betrugsfall", "gefallen", "wettbewerb_nordkranz",
         "behoerde", "presse", "hilfe_anfaenger", "fahrzeugreihe")
HAENDLERARBEIT = ("einkauf", "pruefung", "verkauf", "verhandlung", "werkstatt", "auktion", "buchhaltung")
TAETIGKEITEN = HAENDLERARBEIT + ("beratung",)
GROESSEN = ("klein", "gross")
SONSTIGES_ARTEN = ("information", "zugang", "beziehung", "album", "chronik", "kundenstrom", "preisvorteil",
                   "sachleistung", "krisenhilfe")
WIRKUNG_ARTEN = ("preis", "tipp", "zugang", "krisenhilfe", "information", "szene")
GELDNAHE_WIRKUNG = ("preis",)
GELDNAHE_SONSTIGES = ("preisvorteil", "sachleistung")
STORY_EREIGNISSE = ("kapitel_begonnen", "kapitel_abgeschlossen", "wegwahl_getroffen", "epilog_erreicht",
                    "kampagne_abgeschlossen")
QUEST_EREIGNISSE = ("auftrag_erfuellt", "auftrag_angenommen", "auftrag_angeboten", "auftragsschritt_erfuellt",
                    "auftrag_gescheitert", "historienfall_geloest", "suchauftrag_fahrzeug_gefunden",
                    "fahrzeug_vor_verwertung_bewahrt")
MIN_NEBENQUESTS = 30
MIN_DAUERHAFT = 8
MIN_ANTEIL_OHNE_GESCHICHTE = 0.60

# Rueckfallwerte, falls preismodell.json fehlt (Stand K1 2026-11-27, nur zur Not).
RUECKFALL_STUFEN = [
    ("hinterhof", 1493, 18000, 55000), ("kleinhaendler", 6063, 55000, 130000),
    ("fachhaendler", 9918, 130000, 280000), ("vertragspartner", 14011, 280000, 640000),
    ("spezialist", 29750, 640000, 1140000), ("haus_mit_namen", 39135, 1140000, 1760000),
    ("institution", 42487, 1760000, None),
]
RUECKFALL_ANTEILE = {"nebenquest_klein": 0.15, "nebenquest_gross": 0.35, "hauptquest_kapitel": 0.6}
WOCHEN_JE_SPIELJAHR = 48


class Befund:
    def __init__(self, stufe: str, text: str, pfad: str = "") -> None:
        self.stufe, self.text, self.pfad = stufe, text, pfad

    def zeile(self) -> str:
        return f"  {self.stufe:7} {self.pfad + ': ' if self.pfad else ''}{self.text}"

    def __repr__(self) -> str:  # pragma: no cover
        return f"Befund({self.stufe}, {self.pfad}, {self.text})"


# --------------------------------------------------------------------- Kontext

def _lies(pfad: str):
    with open(pfad, "rb") as f:
        roh = f.read()
    return roh


def lade_kontext(basis: str) -> dict:
    """Alles laden, was der Pruefer ausser quests.json braucht."""
    kontext = {"basis": basis, "befunde": []}
    kontext["kanon"] = lade_kanon(basis)
    for name in ("welt", "fahrzeuge", "preismodell"):
        pfad = os.path.join(basis, "daten", f"{name}.json")
        try:
            with open(pfad, encoding="utf-8") as f:
                kontext[name] = json.load(f)
        except (OSError, json.JSONDecodeError) as e:
            kontext[name] = None
            kontext["befunde"].append(Befund(WARNUNG if name == "preismodell" else FEHLER,
                                             f"{name}.json nicht lesbar ({e}); Pruefung eingeschraenkt."))
    return kontext


def wirtschaft(kontext: dict) -> dict:
    """Wochengewinn, Phasengewinn und Deckel je Rang aus preismodell.json (nur lesen)."""
    pm = kontext.get("preismodell") or {}
    stufen_roh = (pm.get("fortschritt_referenz") or {}).get("stufen")
    if stufen_roh:
        stufen = [(s["id"], s["wochengewinn_eur"], s["eigenkapital_start_eur"], s.get("aufstieg_bei_eigenkapital_eur"))
                  for s in stufen_roh]
        quelle = "daten/preismodell.json fortschritt_referenz"
    else:
        stufen = RUECKFALL_STUFEN
        quelle = "Rueckfallwerte im Skript (preismodell.json fehlt)"
    deckel = pm.get("belohnungsdeckel") or {}
    anteile = dict(RUECKFALL_ANTEILE)
    anteile.update({k: v for k, v in (deckel.get("quest_anteil_am_wochengewinn") or {}).items()})
    hart = deckel.get("quest_harte_obergrenze_eur_je_stufe") or {}
    ergebnis = {"quelle": quelle, "rang": {}, "reihenfolge": [s[0] for s in stufen]}
    for nr, (rid, woche, start, aufstieg) in enumerate(stufen, start=1):
        if aufstieg is not None:
            phase = aufstieg - start
            wochen = phase / woche if woche else 0
        else:
            wochen = WOCHEN_JE_SPIELJAHR
            phase = woche * wochen
        ergebnis["rang"][rid] = {
            "nr": nr, "wochengewinn": woche, "phase_eur": phase, "phase_wochen": wochen,
            "deckel_klein": round(woche * anteile["nebenquest_klein"]),
            "deckel_gross": min(round(woche * anteile["nebenquest_gross"]), hart.get(rid, 10 ** 9)),
            "deckel_akt": round(woche * anteile["hauptquest_kapitel"]),
        }
    return ergebnis


# --------------------------------------------------------------------- Hilfen

def _gefuellt(w) -> bool:
    return isinstance(w, str) and w.strip() != ""


def sprachpaare(obj, pfad: str = "") -> list[Befund]:
    """Jedes Feld *_de braucht ein gefuelltes *_en und umgekehrt (rekursiv)."""
    befunde: list[Befund] = []
    if isinstance(obj, dict):
        basen = {k[:-3] for k in obj if isinstance(k, str) and (k.endswith("_de") or k.endswith("_en"))}
        for b in sorted(basen):
            if not (_gefuellt(obj.get(b + "_de")) and _gefuellt(obj.get(b + "_en"))):
                befunde.append(Befund(FEHLER, f"'{b}_de' und '{b}_en' muessen beide gefuellt sein.", pfad or "(Wurzel)"))
        for k, v in obj.items():
            befunde.extend(sprachpaare(v, f"{pfad}.{k}" if pfad else k))
    elif isinstance(obj, list):
        for i, v in enumerate(obj):
            befunde.extend(sprachpaare(v, f"{pfad}[{i}]"))
    return befunde


def _pflicht_sprache(obj: dict, felder: tuple, pfad: str) -> list[Befund]:
    return [Befund(FEHLER, f"Pflichttext '{f}_de'/'{f}_en' fehlt.", pfad)
            for f in felder if not (_gefuellt(obj.get(f + "_de")) and _gefuellt(obj.get(f + "_en")))]


def _id_ok(wert) -> bool:
    return isinstance(wert, str) and bool(ID_MUSTER.match(wert))


def triggerliste(quest: dict) -> list[tuple[str, dict]]:
    """Alle Bedingungen einer Quest oder eines Akts mit Pfad."""
    out = []
    for feld in ("freischaltung", "abschluss"):
        if feld in quest:
            out.append((feld, quest[feld]))
    for liste in ("schritte", "aufgaben"):
        for i, s in enumerate(quest.get(liste, []) or []):
            if isinstance(s, dict) and "trigger" in s:
                out.append((f"{liste}[{i}].trigger", s["trigger"]))
    for i, fn in enumerate(quest.get("funktionen", []) or []):
        if isinstance(fn, dict) and "ohne_geschichte_ueber" in fn:
            out.append((f"funktionen[{i}].ohne_geschichte_ueber", fn["ohne_geschichte_ueber"]))
    return out


# ------------------------------------------------------- Freischaltungslogik
# Eine Bedingung wird in Alternativen zerlegt (disjunktive Normalform ueber Quest-Verweise).
# Jede Alternative: Menge benoetigter Knoten, verlangte Wahlen, Rang, Story-Bezug.

def _leer_alt() -> dict:
    return {"knoten": frozenset(), "wahlen": frozenset(), "rang": 0, "story": False}


def _vereinige(a: dict, b: dict) -> dict:
    return {"knoten": a["knoten"] | b["knoten"], "wahlen": a["wahlen"] | b["wahlen"],
            "rang": max(a["rang"], b["rang"]), "story": a["story"] or b["story"]}


def alternativen(trig, kapitel_zu_akt: dict, rang_ids: list, grenze: int = 256) -> list[dict]:
    """DNF-Zerlegung einer Bedingung. 'nicht' verlangt nichts (es verbietet nur)."""
    if not isinstance(trig, dict):
        return [_leer_alt()]
    form = trig.get("form")
    if form == "ereignis":
        alt = _leer_alt()
        eid = trig.get("ereignis")
        flt = trig.get("filter") or {}
        knoten, wahlen, story = set(), set(), False
        if eid in QUEST_EREIGNISSE and isinstance(flt.get("auftrag"), str):
            knoten.add(flt["auftrag"])
        if eid == "quest_entscheidung_getroffen" and isinstance(flt.get("auftrag"), str):
            knoten.add(flt["auftrag"])
            if flt["auftrag"].startswith("akt_"):
                story = True
            if isinstance(flt.get("entscheidung"), str) and isinstance(flt.get("wahl"), str):
                wahlen.add((flt["auftrag"], flt["entscheidung"], flt["wahl"]))
        if eid in STORY_EREIGNISSE:
            story = True
            if eid in ("kapitel_abgeschlossen", "kapitel_begonnen") and flt.get("kapitel") in kapitel_zu_akt:
                knoten.add(kapitel_zu_akt[flt["kapitel"]])
            if eid == "wegwahl_getroffen":
                wakt = kapitel_zu_akt.get("_wegwahl")
                if wakt:
                    knoten.add(wakt)
                    if isinstance(flt.get("weg"), str):
                        wahlen.add((wakt, "wegwahl", flt["weg"]))
        rang = 0
        if eid == "haendlerrang_erreicht" and flt.get("rang") in rang_ids:
            rang = rang_ids.index(flt["rang"]) + 1
        alt.update(knoten=frozenset(knoten), wahlen=frozenset(wahlen), rang=rang, story=story)
        return [alt]
    if form == "statistik":
        alt = _leer_alt()
        if trig.get("statistik") == "hoechster_haendlerrang" and isinstance(trig.get("min"), (int, float)):
            alt["rang"] = int(trig["min"])
        if trig.get("statistik") == "kapitel_abgeschlossen":
            alt["story"] = True
        return [alt]
    if form in ("und", "folge"):
        ergebnis = [_leer_alt()]
        for unter in trig.get("bedingungen", []) or []:
            neu = []
            for a, b in itertools.product(ergebnis, alternativen(unter, kapitel_zu_akt, rang_ids, grenze)):
                neu.append(_vereinige(a, b))
                if len(neu) >= grenze:
                    break
            ergebnis = neu
        return ergebnis
    if form == "oder":
        ergebnis = []
        for unter in trig.get("bedingungen", []) or []:
            ergebnis.extend(alternativen(unter, kapitel_zu_akt, rang_ids, grenze))
        return ergebnis[:grenze] or [_leer_alt()]
    if form == "zeitfenster":
        return alternativen(trig.get("bedingung"), kapitel_zu_akt, rang_ids, grenze)
    return [_leer_alt()]  # nicht und Unbekanntes verlangen nichts


def _widerspruechlich(alt: dict) -> bool:
    gesehen = {}
    for q, e, w in alt["wahlen"]:
        if gesehen.setdefault((q, e), w) != w:
            return True
    return False


def _enthaelt_untaetigkeit(trig, in_fenster: bool = False) -> bool:
    """True, wenn irgendwo 'nicht' innerhalb eines 'zeitfenster' steht (Verlust durch Nichtstun)."""
    if not isinstance(trig, dict):
        return False
    form = trig.get("form")
    if form == "nicht" and in_fenster:
        return True
    unter = []
    if "bedingungen" in trig and isinstance(trig["bedingungen"], list):
        unter = trig["bedingungen"]
    if "bedingung" in trig:
        unter = [trig["bedingung"]]
    return any(_enthaelt_untaetigkeit(u, in_fenster or form == "zeitfenster") for u in unter)


# ------------------------------------------------------------------- Pruefung

def pruefe(daten: dict, kontext: dict) -> tuple[list[Befund], dict]:
    """Hauptpruefung. Rueckgabe: Befunde und Kennzahlen fuer den Bericht."""
    befunde: list[Befund] = list(kontext.get("befunde", []))
    kanon = kontext["kanon"]
    welt = kontext.get("welt") or {}
    fahrzeuge = kontext.get("fahrzeuge") or {}
    wi = wirtschaft(kontext)
    kz: dict = {"wirtschaft": wi}

    for feld in ("version", "regelversion", "stand", "kapitel", "status"):
        if feld not in daten:
            befunde.append(Befund(FEHLER, f"Kopffeld '{feld}' fehlt."))

    welt_figuren = {f["id"]: f for f in welt.get("figuren", []) if isinstance(f, dict) and "id" in f}
    welt_orte = {o["id"] for o in welt.get("orte", []) if isinstance(o, dict)}
    kanon_personen = {p["id"] for p in kanon.get("personen", []) if isinstance(p, dict)}
    kanon_orte = {o["id"] for o in kanon.get("orte", []) if isinstance(o, dict)}
    rang_ids = [r["id"] for r in sorted(kanon.get("haendlerraenge", []), key=lambda r: r.get("stufe", 0))]
    modelle = {m["id"] for m in fahrzeuge.get("modelle", []) if isinstance(m, dict)}

    def figur_ok(fid, pfad):
        if fid not in welt_figuren or fid not in kanon_personen:
            befunde.append(Befund(FEHLER, f"Figur '{fid}' steht nicht in welt.json und im Kanon.", pfad))
            return False
        return True

    def ort_ok(oid, pfad):
        if oid not in welt_orte or oid not in kanon_orte:
            befunde.append(Befund(FEHLER, f"Ort '{oid}' steht nicht in welt.json und im Kanon.", pfad))

    befunde.extend(sprachpaare(daten))

    hq = daten.get("hauptquest") or {}
    akte = hq.get("akte") or []
    nebenquests = daten.get("nebenquests") or []
    befunde.extend(_pflicht_sprache(hq, ("titel", "kurz", "ohne_zwang"), "hauptquest"))

    # ---------------------------------------------------------------- Knoten
    knoten: dict[str, dict] = {}
    kapitel_zu_akt: dict = {}
    for i, akt in enumerate(akte):
        pfad = f"hauptquest.akte[{i}]"
        aid = akt.get("id")
        if not _id_ok(aid):
            befunde.append(Befund(FEHLER, f"Akt-ID {aid!r} verletzt das ID-Muster.", pfad))
            continue
        if aid in knoten:
            befunde.append(Befund(FEHLER, f"doppelte ID '{aid}'.", pfad))
        knoten[aid] = {"art": "akt", "daten": akt, "pfad": pfad}
        if akt.get("kapitel") != i + 1:
            befunde.append(Befund(FEHLER, f"Akt '{aid}' hat kapitel={akt.get('kapitel')!r}, erwartet {i + 1}.", pfad))
        kapitel_zu_akt[akt.get("kapitel")] = aid
        for ent in akt.get("entscheidungen", []) or []:
            if ent.get("id") == "wegwahl":
                kapitel_zu_akt["_wegwahl"] = aid
    for i, q in enumerate(nebenquests):
        pfad = f"nebenquests[{i}]"
        qid = q.get("id")
        if not _id_ok(qid):
            befunde.append(Befund(FEHLER, f"Quest-ID {qid!r} verletzt das ID-Muster.", pfad))
            continue
        if qid in knoten:
            befunde.append(Befund(FEHLER, f"doppelte ID '{qid}'.", pfad))
        knoten[qid] = {"art": "nebenquest", "daten": q, "pfad": pfad}

    # ------------------------------------------------- Bedingungen gueltig
    for kid, k in knoten.items():
        for tpfad, trig in triggerliste(k["daten"]):
            for text in pruefe_trigger(trig, kanon, f"{k['pfad']}.{tpfad}"):
                befunde.append(Befund(FEHLER, text))
        if "freischaltung" not in k["daten"]:
            befunde.append(Befund(FEHLER, "Feld 'freischaltung' fehlt.", k["pfad"]))
        if "abschluss" not in k["daten"]:
            befunde.append(Befund(FEHLER, "Feld 'abschluss' fehlt.", k["pfad"]))

    # ------------------------------------------- Entscheidungen und Optionen
    optionen_je_knoten: dict[str, dict[str, set]] = {}
    dauerhaft: list[dict] = []
    for kid, k in knoten.items():
        d = k["daten"]
        ent_ids: dict[str, set] = {}
        for j, ent in enumerate(d.get("entscheidungen", []) or []):
            epfad = f"{k['pfad']}.entscheidungen[{j}]"
            eid = ent.get("id")
            if not _id_ok(eid) or eid in ent_ids:
                befunde.append(Befund(FEHLER, f"Entscheidungs-ID {eid!r} fehlt, ist ungueltig oder doppelt.", epfad))
                continue
            befunde.extend(_pflicht_sprache(ent, ("frage",), epfad))
            opts = set()
            for m, o in enumerate(ent.get("optionen", []) or []):
                opfad = f"{epfad}.optionen[{m}]"
                oid = o.get("id")
                if not _id_ok(oid) or oid in opts:
                    befunde.append(Befund(FEHLER, f"Options-ID {oid!r} fehlt, ist ungueltig oder doppelt.", opfad))
                    continue
                opts.add(oid)
                befunde.extend(_pflicht_sprache(o, ("text",), opfad))
                if not o.get("folgen"):
                    befunde.append(Befund(FEHLER, "Option ohne Folgen - eine Wahl ohne Wirkung ist keine Wahl.", opfad))
                for n, f in enumerate(o.get("folgen", []) or []):
                    fpfad = f"{opfad}.folgen[{n}]"
                    befunde.extend(_pflicht_sprache(f, ("text",), fpfad))
                    if f.get("figur"):
                        figur_ok(f["figur"], fpfad)
                    if f.get("dauerhaft") and not f.get("rueckholbar"):
                        dauerhaft.append({"knoten": kid, "entscheidung": eid, "wahl": oid,
                                          "text": f.get("text_de", ""), "figur": f.get("figur")})
            if len(opts) < 2:
                befunde.append(Befund(FEHLER, "Eine Entscheidung braucht mindestens zwei Optionen.", epfad))
            ent_ids[eid] = opts
        optionen_je_knoten[kid] = ent_ids
    kz["dauerhafte_folgen"] = dauerhaft
    if len({(x["knoten"], x["entscheidung"]) for x in dauerhaft}) < MIN_DAUERHAFT:
        befunde.append(Befund(FEHLER, f"Weniger als {MIN_DAUERHAFT} Entscheidungen mit dauerhafter, nicht "
                                      f"rueckholbarer Folge."))

    # --------------------------------------------- Freischaltungsgraph
    alt_je_knoten = {kid: alternativen(k["daten"].get("freischaltung"), kapitel_zu_akt, rang_ids)
                     for kid, k in knoten.items()}
    for kid, alts in alt_je_knoten.items():
        for a in alts:
            for ref in a["knoten"]:
                if ref not in knoten:
                    befunde.append(Befund(FEHLER, f"Freischaltung verweist auf unbekannte Quest/Akt '{ref}'.",
                                          knoten[kid]["pfad"]))
            for q, e, w in a["wahlen"]:
                if q in optionen_je_knoten and (e not in optionen_je_knoten[q] or w not in optionen_je_knoten[q][e]):
                    befunde.append(Befund(FEHLER, f"Verlangte Wahl {q}.{e}={w} existiert nicht.", knoten[kid]["pfad"]))
        if alts and all(_widerspruechlich(a) for a in alts):
            befunde.append(Befund(FEHLER, "Freischaltung verlangt zwei verschiedene Wahlen derselben Entscheidung.",
                                  knoten[kid]["pfad"]))
    # Zyklen (ueber die Vereinigung aller Alternativen)
    kanten = {kid: set().union(*[a["knoten"] for a in alts]) & set(knoten) for kid, alts in alt_je_knoten.items()}
    zyklus = _finde_zyklus(kanten)
    if zyklus:
        befunde.append(Befund(FEHLER, "Zyklus in den Freischaltungen: " + " -> ".join(zyklus)))
    kz["kanten"] = sum(len(v) for v in kanten.values())

    erreichbar = _erreichbar(alt_je_knoten, mit_geschichte=True)
    ohne = _erreichbar(alt_je_knoten, mit_geschichte=False)
    for kid in knoten:
        if kid not in erreichbar:
            befunde.append(Befund(FEHLER, f"'{kid}' ist nicht erreichbar.", knoten[kid]["pfad"]))
    nq_ids = [q.get("id") for q in nebenquests if isinstance(q.get("id"), str)]
    ohne_nq = [q for q in nq_ids if q in ohne]
    anteil_ohne = len(ohne_nq) / len(nq_ids) if nq_ids else 0
    kz["ohne_geschichte"] = (len(ohne_nq), len(nq_ids), anteil_ohne)
    if anteil_ohne < MIN_ANTEIL_OHNE_GESCHICHTE:
        befunde.append(Befund(FEHLER, f"Nur {len(ohne_nq)} von {len(nq_ids)} Nebenquests ohne Hauptgeschichte "
                                      f"erreichbar (Vorgabe {MIN_ANTEIL_OHNE_GESCHICHTE:.0%})."))

    # Effektiver Rang: kleinster Rang ueber alle Alternativen, inklusive geerbter Raenge.
    eff_rang = _effektiver_rang(alt_je_knoten)

    # ----------------------------------------------------------------- Akte
    for i, akt in enumerate(akte):
        pfad = f"hauptquest.akte[{i}]"
        befunde.extend(_pflicht_sprache(akt, ("titel", "neue_regel"), pfad))
        for feld in ("szenen", "aufgaben", "belohnung", "weltveraenderung"):
            if not akt.get(feld):
                befunde.append(Befund(FEHLER, f"Akt ohne '{feld}'.", pfad))
        for j, sz in enumerate(akt.get("szenen", []) or []):
            figur_ok(sz.get("person"), f"{pfad}.szenen[{j}]")
            ort_ok(sz.get("ort"), f"{pfad}.szenen[{j}]")
        if i > 0:
            vorgaenger = akte[i - 1].get("id")
            if not all(vorgaenger in a["knoten"] for a in alt_je_knoten.get(akt.get("id"), [])):
                befunde.append(Befund(FEHLER, f"Akt '{akt.get('id')}' setzt '{vorgaenger}' nicht in jeder "
                                              f"Alternative voraus.", pfad))
        for j, fn in enumerate(akt.get("funktionen", []) or []):
            weg = fn.get("ohne_geschichte_ueber")
            if weg is None or any(a["story"] for a in alternativen(weg, kapitel_zu_akt, rang_ids)):
                befunde.append(Befund(FEHLER, "Funktion ohne Weg ausserhalb der Geschichte (kein Zwang).",
                                      f"{pfad}.funktionen[{j}]"))
        _pruefe_arbeit(akt.get("aufgaben", []), pfad, befunde)

    # ---------------------------------------------------------- Nebenquests
    if len(nebenquests) < MIN_NEBENQUESTS:
        befunde.append(Befund(FEHLER, f"Nur {len(nebenquests)} Nebenquests, verlangt sind {MIN_NEBENQUESTS}."))
    arten = {q.get("art") for q in nebenquests}
    for art in ARTEN:
        if art not in arten:
            befunde.append(Befund(FEHLER, f"Questart '{art}' fehlt."))
    for i, q in enumerate(nebenquests):
        pfad = f"nebenquests[{i}]"
        befunde.extend(_pflicht_sprache(q, ("titel", "anlass"), pfad))
        if q.get("art") not in ARTEN:
            befunde.append(Befund(FEHLER, f"unbekannte Art {q.get('art')!r}.", pfad))
        figur_ok(q.get("auftraggeber"), pfad + ".auftraggeber")
        for f in q.get("weitere_figuren", []) or []:
            figur_ok(f, pfad + ".weitere_figuren")
        if "ort" in q:
            ort_ok(q["ort"], pfad + ".ort")
        if "modell" in q and modelle and q["modell"] not in modelle:
            befunde.append(Befund(FEHLER, f"Modell '{q['modell']}' fehlt in fahrzeuge.json.", pfad))
        if not isinstance(q.get("dauer_minuten"), int) or q["dauer_minuten"] <= 0:
            befunde.append(Befund(FEHLER, "dauer_minuten muss eine ganze Zahl > 0 sein.", pfad))
        if not isinstance(q.get("wiederholbar"), bool):
            befunde.append(Befund(FEHLER, "wiederholbar muss true oder false sein.", pfad))
        if q.get("groesse") not in GROESSEN:
            befunde.append(Befund(FEHLER, f"groesse muss {GROESSEN} sein.", pfad))
        if q.get("rang_min") not in rang_ids:
            befunde.append(Befund(FEHLER, f"rang_min {q.get('rang_min')!r} ist kein Haendlerrang.", pfad))
        if not q.get("schritte"):
            befunde.append(Befund(FEHLER, "Quest ohne Schritte.", pfad))
        _pruefe_arbeit(q.get("schritte", []), pfad, befunde)

    # ---------------------------------------------------------------- Geld
    geld = _pruefe_geld(daten, knoten, eff_rang, rang_ids, wi, welt_figuren, befunde)
    kz["geld"] = geld
    mins = (daten.get("annahmen") or {}).get("minuten_je_spieltag", 10)
    faktor_grenze = (daten.get("annahmen") or {}).get("minutenfaktor_warngrenze", 1.5)
    for kid, g in geld["je_knoten"].items():
        r = wi["rang"].get(g["rang"])
        dauer = knoten[kid]["daten"].get("dauer_minuten")
        if r and isinstance(dauer, int) and dauer > 0 and g["wert"] > 0:
            ehrlich_je_minute = r["wochengewinn"] / (7 * mins)
            if g["wert"] / dauer > faktor_grenze * ehrlich_je_minute:
                befunde.append(Befund(WARNUNG, f"{g['wert']} EUR in {dauer} min ist mehr als {faktor_grenze} x "
                                               f"ehrlicher Handel je Minute ({ehrlich_je_minute:.1f} EUR).",
                                      knoten[kid]["pfad"]))

    # --------------------------------------------------- Figurenbeziehungen
    kz["figuren"] = _pruefe_figuren(daten, welt_figuren, kanon, befunde, figur_ok)
    kz["anzahl"] = {"akte": len(akte), "nebenquests": len(nebenquests), "arten": len(arten & set(ARTEN))}
    kz["erreichbar"] = (len(erreichbar & set(knoten)), len(knoten))
    return befunde, kz


def _pruefe_arbeit(schritte, pfad, befunde):
    if not schritte:
        return
    taet = [s.get("taetigkeit") for s in schritte if isinstance(s, dict)]
    for t in taet:
        if t not in TAETIGKEITEN:
            befunde.append(Befund(FEHLER, f"Taetigkeit {t!r} unbekannt (erlaubt: {', '.join(TAETIGKEITEN)}).", pfad))
    arbeit = sum(1 for t in taet if t in HAENDLERARBEIT)
    if arbeit == 0 or arbeit * 2 < len(taet):
        befunde.append(Befund(FEHLER, f"Nur {arbeit} von {len(taet)} Schritten sind Haendlerarbeit - "
                                      f"das waere ein Botengang.", pfad))
    for i, s in enumerate(schritte):
        if isinstance(s, dict):
            befunde.extend(_pflicht_sprache(s, ("text",), f"{pfad}.schritte[{i}]"))


def _finde_zyklus(kanten: dict) -> list:
    farbe: dict = {}
    stapel: list = []

    def besuch(k):
        farbe[k] = 1
        stapel.append(k)
        for n in sorted(kanten.get(k, ())):
            if farbe.get(n) == 1:
                return stapel[stapel.index(n):] + [n]
            if farbe.get(n) is None:
                r = besuch(n)
                if r:
                    return r
        stapel.pop()
        farbe[k] = 2
        return None

    for k in sorted(kanten):
        if farbe.get(k) is None:
            r = besuch(k)
            if r:
                return r
    return []


def _erreichbar(alt_je_knoten: dict, mit_geschichte: bool) -> set:
    """Fixpunkt: ein Knoten ist erreichbar, wenn eine Alternative nur erreichbare Knoten verlangt."""
    erreicht: set = set()
    geaendert = True
    while geaendert:
        geaendert = False
        for kid, alts in alt_je_knoten.items():
            if kid in erreicht:
                continue
            if not mit_geschichte and kid.startswith("akt_"):
                continue
            for a in alts:
                if _widerspruechlich(a):
                    continue
                if not mit_geschichte and a["story"]:
                    continue
                if a["knoten"] <= erreicht:
                    erreicht.add(kid)
                    geaendert = True
                    break
    return erreicht


def _effektiver_rang(alt_je_knoten: dict) -> dict:
    """Kleinster Rang, ab dem ein Knoten freigeschaltet werden kann (Vorgaenger eingerechnet)."""
    rang = {k: None for k in alt_je_knoten}
    for _ in range(len(alt_je_knoten) + 2):
        for kid, alts in alt_je_knoten.items():
            best = None
            for a in alts:
                if _widerspruechlich(a):
                    continue
                teile = [a["rang"] or 1]
                ok = True
                for ref in a["knoten"]:
                    if ref not in rang or rang[ref] is None:
                        ok = False
                        break
                    teile.append(rang[ref])
                if ok:
                    best = max(teile) if best is None else min(best, max(teile))
            if best is not None:
                rang[kid] = best
    return rang


def _wert_sonstiges(liste, pfad, befunde, privat: bool) -> int:
    summe = 0
    for i, s in enumerate(liste or []):
        spfad = f"{pfad}[{i}]"
        if s.get("art") not in SONSTIGES_ARTEN:
            befunde.append(Befund(FEHLER, f"Belohnungsart {s.get('art')!r} unbekannt.", spfad))
        wert = s.get("sachwert_eur", 0)
        if isinstance(wert, bool) or not isinstance(wert, (int, float)) or wert < 0:
            befunde.append(Befund(FEHLER, "sachwert_eur muss eine Zahl >= 0 sein.", spfad))
            wert = 0
        if s.get("art") in GELDNAHE_SONSTIGES:
            b = s.get("begrenzt_auf")
            if not isinstance(b, int) or b < 1:
                befunde.append(Befund(FEHLER, "Preisvorteil oder Sachleistung ohne Begrenzung (begrenzt_auf) - "
                                              "das waere eine unendliche Geldquelle.", spfad))
            if wert <= 0:
                befunde.append(Befund(FEHLER, "Preisvorteil oder Sachleistung ohne geschaetzten Sachwert.", spfad))
            if privat:
                befunde.append(Befund(FEHLER, "Private Figur gibt einen Preisvorteil (Kanon-Leitplanke).", spfad))
        summe += wert
    return int(summe)


def _pruefe_geld(daten, knoten, eff_rang, rang_ids, wi, welt_figuren, befunde) -> dict:
    je_knoten: dict = {}
    for kid, k in knoten.items():
        d = k["daten"]
        if k["art"] == "akt":
            bel = d.get("belohnung") or {}
            geld = bel.get("belohnung_eur", 0)
            sonst = bel.get("sonstiges", [])
            privat = False
            groesse = "akt"
        else:
            geld = d.get("belohnung_eur", 0)
            sonst = d.get("belohnung_sonstiges", [])
            figur = welt_figuren.get(d.get("auftraggeber"), {})
            privat = figur.get("bereich") == "privat"
            groesse = d.get("groesse")
        if isinstance(geld, bool) or not isinstance(geld, int) or geld < 0:
            befunde.append(Befund(FEHLER, "belohnung_eur muss eine ganze Zahl >= 0 sein.", k["pfad"]))
            geld = 0
        opt_geld = 0
        for ent in d.get("entscheidungen", []) or []:
            for o in ent.get("optionen", []) or []:
                b = o.get("belohnung_eur", 0)
                if isinstance(b, int) and not isinstance(b, bool):
                    opt_geld = max(opt_geld, b)
        sachwert = _wert_sonstiges(sonst, k["pfad"] + ".sonstiges", befunde, privat)
        wert = geld + opt_geld + sachwert
        rang_eff = eff_rang.get(kid) or 1
        rang_erkl = d.get("rang_min", "hinterhof")
        nr_erkl = rang_ids.index(rang_erkl) + 1 if rang_erkl in rang_ids else 1
        if nr_erkl > rang_eff:
            befunde.append(Befund(FEHLER, f"rang_min '{rang_erkl}' wird von der Freischaltung nicht erzwungen "
                                          f"(frueheste Stufe {rang_eff}); der Deckel waere zu grosszuegig.", k["pfad"]))
        rang_id = rang_ids[min(nr_erkl, rang_eff) - 1] if rang_ids else "hinterhof"
        r = wi["rang"].get(rang_id)
        if r is None:
            continue
        deckel = {"akt": r["deckel_akt"], "klein": r["deckel_klein"], "gross": r["deckel_gross"]}.get(groesse, r["deckel_klein"])
        if wert > deckel:
            befunde.append(Befund(FEHLER, f"Belohnung {wert} EUR ueber dem Deckel {deckel} EUR ({rang_id}, {groesse}).",
                                  k["pfad"]))
        if wert > r["wochengewinn"]:
            befunde.append(Befund(FEHLER, f"Belohnung {wert} EUR ist mehr als eine Woche ehrlicher Arbeit "
                                          f"({r['wochengewinn']} EUR).", k["pfad"]))
        if "belohnungsdeckel_eur" in d and d["belohnungsdeckel_eur"] != deckel:
            befunde.append(Befund(WARNUNG, f"belohnungsdeckel_eur {d['belohnungsdeckel_eur']} weicht vom gerechneten "
                                           f"Deckel {deckel} ab.", k["pfad"]))
        if d.get("wiederholbar") and wert > 0:
            befunde.append(Befund(FEHLER, "Wiederholbare Quest bringt Geld oder Sachwert - unendliche Geldquelle.",
                                  k["pfad"]))
        if privat and (geld or opt_geld):
            befunde.append(Befund(FEHLER, "Quest einer privaten Figur bringt Geld (Kanon-Leitplanke).", k["pfad"]))
        je_knoten[kid] = {"rang": rang_id, "wert": wert, "deckel": deckel, "groesse": groesse,
                          "wochen_anteil": wert / r["wochengewinn"] if r["wochengewinn"] else 0}

    phasen: dict = {}
    for kid, g in je_knoten.items():
        phasen.setdefault(g["rang"], 0)
        phasen[g["rang"]] += g["wert"]
    annahmen = daten.get("annahmen") or {}
    grenze_f = annahmen.get("questanteil_fehlergrenze", 0.15)
    grenze_w = annahmen.get("questanteil_warngrenze", 0.10)
    phasen_bericht = []
    for rid in wi["reihenfolge"]:
        if rid not in phasen:
            continue
        r = wi["rang"][rid]
        anteil = phasen[rid] / r["phase_eur"] if r["phase_eur"] else 0
        phasen_bericht.append((rid, phasen[rid], r["phase_eur"], r["phase_wochen"], anteil))
        if anteil > grenze_f:
            befunde.append(Befund(FEHLER, f"Quests der Phase {rid} bringen {anteil:.1%} des ehrlichen Phasengewinns "
                                          f"(Grenze {grenze_f:.0%})."))
        elif anteil > grenze_w:
            befunde.append(Befund(WARNUNG, f"Quests der Phase {rid} bringen {anteil:.1%} des ehrlichen Phasengewinns."))
    gesamt = sum(phasen.values())
    gesamt_ehrlich = sum(wi["rang"][rid]["phase_eur"] for rid, *_ in phasen_bericht)
    return {"je_knoten": je_knoten, "phasen": phasen_bericht, "gesamt": gesamt, "gesamt_ehrlich": gesamt_ehrlich}


def _pruefe_figuren(daten, welt_figuren, kanon, befunde, figur_ok) -> dict:
    fb = daten.get("figurenbeziehungen") or {}
    achsen = {a.get("id") for a in fb.get("achsen", []) if isinstance(a, dict)}
    for i, a in enumerate(fb.get("achsen", []) or []):
        befunde.extend(_pflicht_sprache(a, ("name",), f"figurenbeziehungen.achsen[{i}]"))
    gesehen = set()
    preis_wert = 0
    for i, f in enumerate(fb.get("figuren", []) or []):
        pfad = f"figurenbeziehungen.figuren[{i}]"
        fid = f.get("figur")
        if not figur_ok(fid, pfad):
            continue
        if fid in gesehen:
            befunde.append(Befund(FEHLER, f"Figur '{fid}' doppelt.", pfad))
        gesehen.add(fid)
        privat = welt_figuren[fid].get("bereich") == "privat"
        for a in f.get("achsen", []) or []:
            if a not in achsen:
                befunde.append(Befund(FEHLER, f"Achse '{a}' ist nicht definiert.", pfad))
        if not f.get("wirkungen"):
            befunde.append(Befund(FEHLER, "Figur ohne Wirkung.", pfad))
        for j, w in enumerate(f.get("wirkungen", []) or []):
            wpfad = f"{pfad}.wirkungen[{j}]"
            befunde.extend(_pflicht_sprache(w, ("text",), wpfad))
            if w.get("art") not in WIRKUNG_ARTEN:
                befunde.append(Befund(FEHLER, f"Wirkungsart {w.get('art')!r} unbekannt.", wpfad))
            ab = str(w.get("ab", ""))
            if ":" not in ab or ab.split(":")[0] not in f.get("achsen", []):
                befunde.append(Befund(FEHLER, f"'ab' = {ab!r} nennt keine Achse dieser Figur.", wpfad))
            if w.get("art") in GELDNAHE_WIRKUNG:
                if privat:
                    befunde.append(Befund(FEHLER, "Private Figur mit Preiswirkung (Kanon-Leitplanke).", wpfad))
                if not isinstance(w.get("begrenzt_auf"), int) or w["begrenzt_auf"] < 1:
                    befunde.append(Befund(FEHLER, "Preiswirkung ohne Begrenzung - unendliche Geldquelle.", wpfad))
                preis_wert += w.get("sachwert_eur", 0) or 0
            if w.get("art") == "krisenhilfe" and w.get("begrenzt_auf") != 1:
                befunde.append(Befund(FEHLER, "Krisenhilfe muss einmalig sein (begrenzt_auf = 1 je Spieljahr).", wpfad))
        for liste in ("gewinnen_durch", "verlieren_durch"):
            for j, g in enumerate(f.get(liste, []) or []):
                gpfad = f"{pfad}.{liste}[{j}]"
                befunde.extend(_pflicht_sprache(g, ("text",), gpfad))
                for text in pruefe_trigger(g.get("trigger"), kanon, gpfad + ".trigger"):
                    befunde.append(Befund(FEHLER, text))
                if liste == "verlieren_durch" and _enthaelt_untaetigkeit(g.get("trigger")):
                    befunde.append(Befund(FEHLER, "Verlust durch Untaetigkeit (nicht im zeitfenster) - Figuren "
                                                  "kuehlen nur durch Handlungen ab.", gpfad))
        if not f.get("gewinnen_durch"):
            befunde.append(Befund(FEHLER, "Figur ohne Weg, die Beziehung zu verbessern.", pfad))
        if not f.get("verlieren_durch") and not f.get("verstorben"):
            befunde.append(Befund(FEHLER, "Figur ohne Weg, die Beziehung zu verlieren.", pfad))
        befunde.extend(_pflicht_sprache(f, ("wiedergewinnen",), pfad))
    fehlend = set(welt_figuren) - gesehen
    for fid in sorted(fehlend):
        befunde.append(Befund(FEHLER, f"Figur '{fid}' aus welt.json hat keine Figurenbeziehung."))
    return {"anzahl": len(gesehen), "preiswirkung_sachwert": preis_wert}


# ----------------------------------------------------------------- Ausgabe

def pruefe_datei(basis: str) -> tuple[list[Befund], dict]:
    pfad = os.path.join(basis, "daten", "quests.json")
    befunde: list[Befund] = []
    try:
        roh = _lies(pfad)
    except OSError as e:
        return [Befund(FEHLER, f"quests.json nicht lesbar: {e}")], {}
    try:
        text = roh.decode("utf-8")
    except UnicodeDecodeError as e:
        return [Befund(FEHLER, f"kein gueltiges UTF-8: {e}")], {}
    if "\r" in text:
        befunde.append(Befund(FEHLER, "Zeilenenden muessen LF sein."))
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        return [Befund(FEHLER, f"kein gueltiges JSON: {e}")], {}
    if not isinstance(daten, dict):
        return [Befund(FEHLER, "oberste Ebene muss ein Objekt sein")], {}
    try:
        kontext = lade_kontext(basis)
    except KanonFehler as e:
        return [Befund(FEHLER, f"Kanon nicht ladbar: {e}")], {}
    b, kz = pruefe(daten, kontext)
    return befunde + b, kz


def bericht(kz: dict) -> list[str]:
    if not kz:
        return []
    z = []
    wi = kz["wirtschaft"]
    a = kz["anzahl"]
    z.append(f"Umfang: {a['akte']} Akte, {a['nebenquests']} Nebenquests, {a['arten']} von {len(ARTEN)} Arten, "
             f"{kz['figuren']['anzahl']} Figurenbeziehungen.")
    e = kz["erreichbar"]
    z.append(f"Erreichbar: {e[0]} von {e[1]} Knoten; {kz['kanten']} Freischaltungskanten, keine Zyklen geprueft.")
    o = kz["ohne_geschichte"]
    z.append(f"Ohne Hauptgeschichte erreichbar: {o[0]} von {o[1]} Nebenquests ({o[2]:.0%}).")
    z.append(f"Dauerhafte Folgen: {len(kz['dauerhafte_folgen'])} in "
             f"{len({(x['knoten'], x['entscheidung']) for x in kz['dauerhafte_folgen']})} Entscheidungen.")
    z.append(f"Wirtschaftsmodell: {wi['quelle']}.")
    g = kz["geld"]
    z.append("Questbelohnungen (Geld + Sachwert, Maximum je Option) gegen ehrliche Arbeit je Rangphase:")
    z.append(f"  {'Rang':15} {'Quests EUR':>11} {'ehrlich EUR':>12} {'Wochen':>7} {'Anteil':>7}")
    for rid, summe, phase, wochen, anteil in g["phasen"]:
        z.append(f"  {rid:15} {summe:>11,} {int(phase):>12,} {wochen:>7.1f} {anteil:>7.1%}".replace(",", "."))
    if g["gesamt_ehrlich"]:
        z.append(f"  {'Summe':15} {g['gesamt']:>11,} {int(g['gesamt_ehrlich']):>12,} {'':>7} "
                 f"{g['gesamt'] / g['gesamt_ehrlich']:>7.1%}".replace(",", "."))
    hoechste = sorted(g["je_knoten"].items(), key=lambda kv: -kv[1]["wochen_anteil"])[:5]
    z.append("Groesste Einzelbelohnungen im Verhaeltnis zu einer Woche ehrlicher Arbeit:")
    for kid, v in hoechste:
        woche = wi["rang"][v["rang"]]["wochengewinn"]
        z.append(f"  {kid:28} {v['wert']:>5} EUR = {v['wochen_anteil']:.0%} einer Woche ({woche} EUR, "
                 f"{v['rang']}), Deckel {v['deckel']} EUR")
    return z


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description="Prueft daten/quests.json (K4).")
    ap.add_argument("--basis", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    ap.add_argument("--kurz", action="store_true")
    ap.add_argument("--streng", action="store_true")
    args = ap.parse_args(argv)
    befunde, kz = pruefe_datei(os.path.abspath(args.basis))
    fehler = [b for b in befunde if b.stufe == FEHLER]
    warn = [b for b in befunde if b.stufe == WARNUNG]
    if not args.kurz:
        print("validate_quests.py - daten/quests.json (K4)")
        print("-" * 72)
        for b in befunde:
            print(b.zeile())
        for zeile in bericht(kz):
            print(zeile)
        print("-" * 72)
    ergebnis = "FEHLER" if fehler or (args.streng and warn) else "IN ORDNUNG"
    print(f"{ergebnis}: {len(fehler)} Fehler, {len(warn)} Warnungen.")
    return 1 if (fehler or (args.streng and warn)) else 0


if __name__ == "__main__":
    sys.exit(main())
