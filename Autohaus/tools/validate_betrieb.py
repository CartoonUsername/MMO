#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer die Betriebsdaten des Spiels "Autohaus" (Arbeitstitel).

Geprueft wird daten/betrieb.json gegen daten/kanon.json (mit den Ergaenzungen in
daten/kanon_vorschlaege/), gegen daten/preismodell.json (Kapitel K1) und gegen die
Masse des Grafik-Grundgeruests in godot/daten/hof.json.
Das Kapitel dazu ist docs/kapitel/K10-Werkstatt-und-Betrieb.md.

Was dieses Skript prueft:
  1. Echtes UTF-8, gueltiges JSON, oberste Ebene ein Objekt, Kopf vollstaendig.
  2. IDs nach den Kanon-Konventionen, eindeutig je Liste, keine Umlaute.
  3. Verweise in den Kanon: Bauteile und ihre typischen Maengel, Qualitaetsstufen,
     Mitarbeiterrollen, Haendlerraenge, Zertifikate, Orte, Pruefstufen, Zustandsstufen,
     Meisterschaftsbereiche, Ereignisse und Statistiken.
  4. Reparaturarten: je Bauteil vollstaendig, vier Qualitaetsstufen, Kosten und Haltbarkeit
     steigen mit der Stufe, Faktoren stimmen mit K1 ueberein.
  5. Aufbereitung: die Pakete werden aus den Einzelschritten nachgerechnet und gegen
     K1 aufbereitung.umfang geprueft (Kosten mit Toleranz, Dauern genau).
  6. Mitarbeiter: Gehaltsspannen gegen die Groessenordnungen aus R2, K1-Lohn im Band,
     Vollkosten richtig gerechnet, Fehlerwahrscheinlichkeit sinkt mit der Fertigkeitsstufe,
     Lernkurve steigt, Mitarbeiter bleiben unter dem Spielerbestwert.
  7. Ausbau: Abhaengigkeiten ohne Zyklen, jede Stufe erreichbar, jede Stufe genau einem
     Ausbaustand zugeordnet, Flaechenbilanz je Gebaeude und je Grundstueck nicht ueberzogen,
     Stellplaetze und Hebebuehnen je Rang gleich wie in K1 fortschritt_referenz.
  8. Laufende Kosten gegen die Groessenordnungen aus R2 und gegen K1.
  9. DECKUNGSRECHNUNG: Fixkosten je Ausbaustand und die Zahl der Fahrzeuge, die man je Stufe
     verkaufen muss, um sie zu decken. Der Vergleichswert des Grundgeruests (12.600 EUR
     Fixkosten, 671 EUR Deckungsbeitrag, 18,8 Verkaeufe) muss von derselben Funktion
     reproduziert werden.
 10. Erfolgstrigger gegen das Triggerschema des Kanons (kanon_lib.pruefe_trigger).

Drei Stufen von Befunden:
  FEHLER   - die Datei ist unbrauchbar oder zeigt ins Leere. Exit-Code 1.
  WARNUNG  - verdaechtig, aber nicht sicher falsch. Exit-Code 0, mit --streng 1.
  HINWEIS  - Buchhaltung: Mengen, Rechenergebnisse, nicht geprueftes.

Aufruf:
    python3 tools/validate_betrieb.py                 # alles pruefen
    python3 tools/validate_betrieb.py --kurz          # nur die Ergebniszeilen
    python3 tools/validate_betrieb.py --streng        # Warnungen zaehlen wie Fehler
    python3 tools/validate_betrieb.py --deckung       # nur die Deckungstabelle ausgeben
    python3 tools/validate_betrieb.py --nur-kanon     # Vorschlagsdateien NICHT mitzaehlen
    python3 tools/validate_betrieb.py --basis /pfad   # anderer Projektordner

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
    ID_MUSTER, KanonFehler, ZUSAMMENFUEHRBARE_SCHLUESSEL, lade_kanon, pruefe_trigger,
)

__all__ = [
    "Befund", "FEHLER", "WARNUNG", "HINWEIS",
    "BETRIEB_DATEI", "PREISMODELL_DATEI", "HOF_DATEI", "VORSCHLAGS_ORDNER",
    "KOPFFELDER", "LISTEN_MIT_ID", "R2_GEHALT_EUR_MONAT", "R2_LAUFENDE_KOSTEN_EUR_MONAT",
    "QUALITAETSREIHE", "BEWEISLAST_MARKTTAGE", "HAFTUNG_MARKTTAGE",
    "lies_json", "lade_kanon_tolerant", "kanon_mengen",
    "noetige_verkaeufe", "fixkosten_je_ausbaustand", "werkstattbeitrag",
    "pruefe_kopf", "pruefe_ids", "pruefe_arbeitsplaetze", "pruefe_teilequalitaeten",
    "pruefe_reparaturarten", "pruefe_aufbereitung", "pruefe_mitarbeiter",
    "pruefe_ausbau", "pruefe_standorte", "pruefe_laufende_kosten",
    "pruefe_deckungsrechnung", "pruefe_erfolge", "pruefe_meisterschaft", "pruefe_hu",
    "pruefe_betrieb", "deckungstabelle", "main",
]

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

BETRIEB_DATEI = os.path.join("daten", "betrieb.json")
PREISMODELL_DATEI = os.path.join("daten", "preismodell.json")
HOF_DATEI = os.path.join("godot", "daten", "hof.json")
VORSCHLAGS_ORDNER = os.path.join("daten", "kanon_vorschlaege")

KOPFFELDER = ("version", "regelversion", "kapitel", "titel", "stand", "status")

# Listen in betrieb.json, deren Eintraege eine eindeutige ID nach Kanon-Regeln brauchen.
LISTEN_MIT_ID = (
    "arbeitsplaetze", "teilequalitaeten", "reparaturarten", "aufbereitungsschritte",
    "aufbereitungspakete", "ausbaustufen", "ausbaustaende", "standorte", "laufende_kosten",
)

# Die vier Teilequalitaeten in der Reihenfolge, in der sie teurer und haltbarer werden.
QUALITAETSREIHE = ("notloesung", "standard", "nachbau", "neuteil")

# Rechtsfenster in Markttagen (1 Markttag = 1 echter Tag, K1 zeit).
# BELEGT: Haftung 24 Monate, Beweislastumkehr 12 Monate (R2 Abschnitt 2).
BEWEISLAST_MARKTTAGE = 336
HAFTUNG_MARKTTAGE = 672

# Groessenordnungen der Monatsgehaelter aus R2 Abschnitt 15 und 20.3.
# Die Spanne in betrieb.json muss INNERHALB dieser Grenzen liegen.
R2_GEHALT_EUR_MONAT: dict[str, tuple[int, int, str]] = {
    "verkaeufer":       (1400, 3300, "BELEGT: rund 48.700 EUR/Jahr (41.200 bis 58.700), abweichend 62.072 EUR (W8); "
                                     "Fixum rund 50 Prozent der Gesamtverguetung (Quelle 92), abweichend 10 bis 25 Prozent (W9)"),
    "einkaeufer":       (2500, 5200, "SCHAETZUNG in R2: keine Gehaltsquelle gefunden, 'analog Verkaeufer-Fixum plus Erfolgsanteil'"),
    "werkstattmeister": (2900, 5200, "BELEGT: Kfz-Meister Berlin rund 42.700 EUR/Jahr (35.100 bis 51.400), abweichend 5.177 EUR/Monat (W10)"),
    "mechaniker":       (2300, 4200, "BELEGT, aber unsicher: Tarif 20 bis 24 EUR/Stunde (Quelle 88, 'schwer lesbar')"),
    "aufbereiter":      (2783, 4302, "BELEGT (Belegstufe B): 2.783 bis 4.302 EUR/Monat, Einstieg 2.783 bis 3.522 EUR (Quelle 87)"),
    "buchhaltung":      (2800, 4200, "SCHAETZUNG in R2: keine Quelle, dort 3.200 bis 4.000 EUR geschaetzt"),
    "auszubildender":   (700, 1500, "KEINE QUELLE: Kanon nennt nur 'Ausbildungsverguetung, niedrigste Stufe'"),
    "hofleitung":       (2900, 5200, "KEINE QUELLE: Kanon nennt nur 'Monatsgehalt, hoechste Stufe'"),
}
# BELEGT: Personalkosten rund 55.000 EUR je Mitarbeiter und Jahr (R2 Quelle 90).
R2_PERSONALKOSTEN_JAHR = 55000
R2_PERSONALKOSTEN_TOLERANZ = (0.5, 1.2)

# Groessenordnungen der laufenden Betriebskosten je Marktmonat. In R2 Abschnitt 16
# ausdruecklich als Luecke benannt ("keine deutsche Kennzahl 'Kosten je Verkauf'"),
# deshalb weite Grenzen: gepruft wird nur, dass nichts um Groessenordnungen daneben liegt.
R2_LAUFENDE_KOSTEN_EUR_MONAT = (0, 26000)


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

def lies_json(pfad: str) -> tuple[dict | None, list[Befund]]:
    """Eine Datei als UTF-8 lesen und als JSON-Objekt auswerten."""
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
    Fuer diesen Pruefer ist das zu scharf: die fehlerhafte Datei eines anderen Kapitels darf
    die Pruefung der Betriebsdaten nicht verhindern. Deshalb wird zuerst lade_kanon versucht
    und bei einem Fehler nachsichtig zusammengefuehrt; der Grund wird als WARNUNG gemeldet.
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
    kanon["_basis"] = basis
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
            if schluessel not in ZUSAMMENFUEHRBARE_SCHLUESSEL:
                befunde.append(Befund(WARNUNG, f"kanon_vorschlaege/{name}",
                                      f"Schluessel '{schluessel}' darf nicht ergaenzt werden; "
                                      f"wird uebersprungen."))
                continue
            if not isinstance(wert, list) or not isinstance(kanon.get(schluessel), list):
                continue
            feld = "name" if schluessel == "schnittstellen" else "id"
            vorhanden = {e.get(feld) for e in kanon[schluessel] if isinstance(e, dict)}
            for eintrag in wert:
                if isinstance(eintrag, dict) and eintrag.get(feld) not in vorhanden:
                    kanon[schluessel].append(eintrag)
    return kanon, befunde


def kanon_mengen(kanon: dict) -> dict[str, set[str]]:
    """Die ID-Mengen aus dem Kanon, auf die betrieb.json zeigen darf."""
    def ids(schluessel: str, feld: str = "id") -> set[str]:
        wert = kanon.get(schluessel)
        if not isinstance(wert, list):
            return set()
        return {e[feld] for e in wert if isinstance(e, dict) and isinstance(e.get(feld), str)}

    regionen = {r.get("id") for r in (kanon.get("welt", {}).get("regionen") or [])
                if isinstance(r, dict)}
    maengel: dict[str, set[str]] = {}
    for b in kanon.get("bauteile", []) or []:
        if isinstance(b, dict) and isinstance(b.get("id"), str):
            maengel[b["id"]] = set(b.get("typische_maengel") or [])
    return {
        "bauteile": ids("bauteile"),
        "maengel_je_bauteil": maengel,                      # type: ignore[dict-item]
        "qualitaetsstufen": ids("reparatur_qualitaetsstufen"),
        "rollen": ids("mitarbeiterrollen"),
        "raenge": ids("haendlerraenge"),
        "zertifikate": ids("zertifikate"),
        "orte": ids("orte"),
        "personen": ids("personen"),
        "pruefstufen": ids("pruefstufen"),
        "meisterschaft": ids("meisterschaftsbereiche"),
        "haertegrade": ids("haertegrade"),
        "ereignisse": ids("ereignisse"),
        "statistiken": ids("statistiken"),
        "einkaufsquellen": ids("einkaufsquellen"),
        "regionen": {r for r in regionen if isinstance(r, str)},
        "zustandsstufen": {str(z.get("stufe")) for z in kanon.get("zustandsstufen", []) or []
                           if isinstance(z, dict)},
    }


# ------------------------------------------------------------------- Deckungsrechnung

def noetige_verkaeufe(fixkosten_eur: float, deckungsbeitrag_je_fahrzeug_eur: float) -> float | None:
    """Wie viele Fahrzeuge deckt man braucht, um die Fixkosten eines Marktmonats zu decken.

    Die eine Rechnung, um die es im Kapitel geht - bewusst eine einzige Division, damit sie
    jeder nachrechnen kann. Rueckgabe None, wenn kein Deckungsbeitrag entsteht (dann ist die
    Frage nicht beantwortbar, und das ist die ehrliche Antwort).
    """
    if deckungsbeitrag_je_fahrzeug_eur is None or deckungsbeitrag_je_fahrzeug_eur <= 0:
        return None
    return max(fixkosten_eur, 0.0) / deckungsbeitrag_je_fahrzeug_eur


def fixkosten_je_ausbaustand(rang: str, mitarbeiter: list[str], k1: dict) -> dict[str, float]:
    """Fixkosten eines Marktmonats aus K1: Betriebskosten, Loehne mit Aufschlag, Entnahme.

    K1 ist bei Geldbetraegen fuehrend; K10 fuegt nichts hinzu, damit nichts doppelt zaehlt.
    """
    fx = k1.get("fixkosten", {})
    lo = fx.get("loehne_eur_je_marktmonat", {})
    be = fx.get("betrieb_eur_je_marktmonat", {})
    ie = fx.get("inhaberentnahme_eur_je_marktmonat", {})
    posten = [p for p in be if not p.startswith("_")]
    betrieb = sum(float(be[p].get(rang, 0)) for p in posten if isinstance(be[p], dict))
    basis = 0.0
    for m in mitarbeiter:
        schluessel = "verkaeufer_fixum" if m == "verkaeufer" else m
        basis += float(lo.get(schluessel, 0))
    loehne = basis * (1.0 + float(lo.get("arbeitgeberaufschlag", 0.0)))
    entnahme = float(ie.get(rang, 0))
    return {"betrieb": round(betrieb, 1), "loehne_mit_aufschlag": round(loehne, 1),
            "inhaberentnahme": round(entnahme, 1),
            "summe": round(betrieb + loehne + entnahme, 1)}


def werkstattbeitrag(hebebuehnen: int, mitarbeiter: list[str], k1: dict) -> float:
    """Deckungsbeitrag der Werkstatt je Marktmonat.

    Entscheidend sind BESETZTE Buehnen, nicht gebaute: eine Buehne ohne Mechaniker bringt nur
    einen Bruchteil (K1 servicegeschaeft.deckungsbeitrag_ohne_werkstattpersonal_anteil).
    """
    svc = k1.get("servicegeschaeft", {})
    satz = float(svc.get("deckungsbeitrag_je_hebebuehne_je_markttag_eur", 0))
    anteil_ohne = float(svc.get("deckungsbeitrag_ohne_werkstattpersonal_anteil", 0))
    mt = float(k1.get("zeit", {}).get("markttage_je_marktmonat", 28))
    mechaniker = sum(1 for m in mitarbeiter if m in ("mechaniker", "werkstattmeister"))
    if mechaniker:
        return round(satz * min(mechaniker, hebebuehnen) * mt, 1)
    return round(satz * anteil_ohne * hebebuehnen * mt, 1)


# --------------------------------------------------------------------------- Pruefungen

def pruefe_kopf(b: dict) -> list[Befund]:
    f: list[Befund] = []
    for feld in KOPFFELDER:
        if not b.get(feld):
            f.append(Befund(FEHLER, "kopf", f"Pflichtfeld '{feld}' fehlt oder ist leer."))
    if b.get("kapitel") != "K10":
        f.append(Befund(FEHLER, "kopf", f"'kapitel' muss 'K10' sein, ist '{b.get('kapitel')}'."))
    if not isinstance(b.get("version"), int):
        f.append(Befund(FEHLER, "kopf", "'version' muss eine ganze Zahl sein."))
    for feld in ("_hinweis", "_benutzt_kanon", "_ergaenzt_kanon", "_k1_abgleich", "offene_punkte"):
        if not b.get(feld):
            f.append(Befund(WARNUNG, "kopf", f"'{feld}' fehlt - jedes Kapitel muss nennen, was es "
                                             f"benutzt, ergaenzt und offen laesst."))
    return f


def pruefe_kanon_regelversion(b: dict, kanon: dict) -> list[Befund]:
    if kanon.get("regelversion") and b.get("regelversion") != kanon.get("regelversion"):
        return [Befund(WARNUNG, "kopf", f"Regelversion '{b.get('regelversion')}' weicht vom Kanon "
                                        f"'{kanon.get('regelversion')}' ab.")]
    return []


def pruefe_ids(b: dict) -> list[Befund]:
    f: list[Befund] = []
    for liste in LISTEN_MIT_ID:
        eintraege = b.get(liste)
        if not isinstance(eintraege, list):
            f.append(Befund(FEHLER, liste, "Liste fehlt oder ist keine Liste."))
            continue
        gesehen: dict[str, int] = {}
        for i, e in enumerate(eintraege):
            if not isinstance(e, dict):
                f.append(Befund(FEHLER, f"{liste}[{i}]", "Eintrag ist kein Objekt."))
                continue
            eid = e.get("id")
            if not isinstance(eid, str):
                f.append(Befund(FEHLER, f"{liste}[{i}]", "Feld 'id' fehlt oder ist kein Text."))
                continue
            if not ID_MUSTER.match(eid):
                f.append(Befund(FEHLER, f"{liste}/{eid}",
                                "ID verstoesst gegen die Konvention (nur a-z, 0-9, Unterstrich, "
                                "Beginn mit Buchstabe, hoechstens 48 Zeichen, keine Umlaute)."))
            if eid in gesehen:
                f.append(Befund(FEHLER, f"{liste}/{eid}",
                                f"doppelte ID (Positionen {gesehen[eid]} und {i})."))
            else:
                gesehen[eid] = i
    # Mitarbeiterrollen liegen verschachtelt
    rollen = b.get("mitarbeiter", {}).get("rollen", [])
    gesehen_r: set[str] = set()
    for i, r in enumerate(rollen):
        rid = r.get("id") if isinstance(r, dict) else None
        if not isinstance(rid, str) or not ID_MUSTER.match(rid):
            f.append(Befund(FEHLER, f"mitarbeiter.rollen[{i}]", f"ungueltige ID '{rid}'."))
        elif rid in gesehen_r:
            f.append(Befund(FEHLER, f"mitarbeiter.rollen/{rid}", "doppelte ID."))
        else:
            gesehen_r.add(rid)
    return f


def pruefe_arbeitsplaetze(b: dict, m: dict) -> list[Befund]:
    f: list[Befund] = []
    gebaeude = set(b.get("gebaeude", {}))
    for a in b.get("arbeitsplaetze", []):
        p = f"arbeitsplaetze/{a.get('id')}"
        soll = round(float(a.get("breite_m", 0)) * float(a.get("laenge_m", 0)), 1)
        ist = round(float(a.get("flaeche_qm", 0)), 1)
        if abs(soll - ist) > 0.15:
            f.append(Befund(FEHLER, p, f"flaeche_qm {ist} passt nicht zu {a.get('breite_m')} x "
                                       f"{a.get('laenge_m')} m = {soll}."))
        for bt in a.get("geeignet_fuer", []):
            if bt not in m["bauteile"]:
                f.append(Befund(FEHLER, p, f"geeignet_fuer nennt '{bt}' - kein Bauteil im Kanon."))
        for rolle in a.get("benoetigt_rolle", []):
            if rolle not in m["rollen"]:
                f.append(Befund(FEHLER, p, f"benoetigt_rolle nennt '{rolle}' - keine Rolle im Kanon."))
        if a.get("gebaeude") and a["gebaeude"] not in gebaeude:
            f.append(Befund(FEHLER, p, f"gebaeude '{a['gebaeude']}' steht nicht in betrieb.json gebaeude."))
        if a.get("lage") not in ("innen", "aussen"):
            f.append(Befund(FEHLER, p, f"lage muss 'innen' oder 'aussen' sein, ist '{a.get('lage')}'."))
        if a.get("lage") == "innen" and not a.get("gebaeude"):
            f.append(Befund(FEHLER, p, "lage 'innen' ohne Gebaeude."))
        std = float(a.get("produktive_stunden_je_markttag", 0))
        if not 0.0 <= std <= 10.0:
            f.append(Befund(WARNUNG, p, f"produktive_stunden_je_markttag {std} liegt ausserhalb von 0 bis 10."))
        if not a.get("_quelle"):
            f.append(Befund(WARNUNG, p, "keine Herkunftsangabe (_quelle)."))
    return f


def pruefe_teilequalitaeten(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    tq = {t["id"]: t for t in b.get("teilequalitaeten", []) if isinstance(t, dict) and "id" in t}
    if set(tq) != set(QUALITAETSREIHE):
        f.append(Befund(FEHLER, "teilequalitaeten",
                        f"erwartet werden genau {', '.join(QUALITAETSREIHE)}, vorhanden sind "
                        f"{', '.join(sorted(tq))}."))
    k1q = k1.get("reparatur", {}).get("qualitaetsfaktor", {})
    vorher_kosten = vorher_halt = -1.0
    for qid in QUALITAETSREIHE:
        t = tq.get(qid)
        if t is None:
            continue
        p = f"teilequalitaeten/{qid}"
        if t.get("kanon_stufe") not in m["qualitaetsstufen"]:
            f.append(Befund(FEHLER, p, f"kanon_stufe '{t.get('kanon_stufe')}' steht nicht in "
                                       f"kanon reparatur_qualitaetsstufen."))
        kf = float(t.get("kosten_faktor", 0))
        if qid in k1q and abs(kf - float(k1q[qid])) > 1e-9:
            f.append(Befund(FEHLER, p, f"kosten_faktor {kf} weicht von K1 reparatur.qualitaetsfaktor."
                                       f"{qid} ({k1q[qid]}) ab. K1 ist bei Geld fuehrend."))
        if qid not in k1q:
            f.append(Befund(HINWEIS, p, f"Stufe fehlt in K1 reparatur.qualitaetsfaktor - "
                                        f"kosten_faktor {kf} ist eine Festlegung von K10 und gegen K1 abzugleichen."))
        if kf <= vorher_kosten:
            f.append(Befund(FEHLER, p, f"kosten_faktor {kf} ist nicht groesser als die Stufe davor "
                                       f"({vorher_kosten}); die Reihe muss teurer werden."))
        vorher_kosten = kf
        halt = float(t.get("haltbarkeit_markttage", 0))
        if halt <= vorher_halt:
            f.append(Befund(FEHLER, p, f"haltbarkeit_markttage {halt} ist nicht groesser als die "
                                       f"Stufe davor ({vorher_halt}); die Reihe muss haltbarer werden."))
        vorher_halt = halt
        bereich = t.get("haltbarkeit_bereich_markttage")
        if not (isinstance(bereich, list) and len(bereich) == 2 and bereich[0] <= halt <= bereich[1]):
            f.append(Befund(FEHLER, p, f"haltbarkeit_markttage {halt} liegt nicht in "
                                       f"haltbarkeit_bereich_markttage {bereich}."))
        stufe = t.get("beste_erreichbare_zustandsstufe")
        if str(stufe) not in m["zustandsstufen"]:
            f.append(Befund(FEHLER, p, f"beste_erreichbare_zustandsstufe '{stufe}' ist keine "
                                       f"Zustandsstufe des Kanons."))
        if not t.get("_quelle"):
            f.append(Befund(WARNUNG, p, "keine Herkunftsangabe (_quelle)."))
    # Die Kernregel des Pfusch-Blocks: die Notloesung muss INNERHALB der Beweislast ausfallen.
    notl = tq.get("notloesung")
    if notl:
        ober = (notl.get("haltbarkeit_bereich_markttage") or [0, 0])[1]
        if ober >= BEWEISLAST_MARKTTAGE:
            f.append(Befund(FEHLER, "teilequalitaeten/notloesung",
                            f"Haltbarkeit bis {ober} Markttage reicht ueber das Beweislastfenster von "
                            f"{BEWEISLAST_MARKTTAGE} Markttagen hinaus. Dann traegt die Notloesung ihre "
                            f"Spaetfolge nicht mehr und der ganze Zielkonflikt verschwindet."))
    neu = tq.get("neuteil")
    if neu and float(neu.get("haltbarkeit_markttage", 0)) <= HAFTUNG_MARKTTAGE:
        f.append(Befund(WARNUNG, "teilequalitaeten/neuteil",
                        f"Haltbarkeit {neu.get('haltbarkeit_markttage')} Markttage liegt nicht ueber dem "
                        f"Haftungsfenster von {HAFTUNG_MARKTTAGE} Markttagen - dann lohnt das Neuteil nie."))
    # Gewaehrleistungsfaktor muss mit der Qualitaet fallen
    vorher = 99.0
    for qid in QUALITAETSREIHE:
        t = tq.get(qid)
        if t is None:
            continue
        g = float(t.get("gewaehrleistungsfaktor", 1.0))
        if g > vorher:
            f.append(Befund(FEHLER, f"teilequalitaeten/{qid}",
                            f"gewaehrleistungsfaktor {g} ist groesser als bei der schlechteren Stufe "
                            f"({vorher}) - besseres Teil muss weniger Risiko bedeuten."))
        vorher = g
    return f


def pruefe_reparaturarten(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    rep = k1.get("reparatur", {})
    teile_basis = rep.get("teile_basis_eur", {})
    stunden_basis = rep.get("arbeitsstunden_stufe4", {})
    tq = {t["id"]: t for t in b.get("teilequalitaeten", []) if isinstance(t, dict)}
    abgedeckt: dict[str, set[str]] = {}
    for r in b.get("reparaturarten", []):
        rid = r.get("id")
        p = f"reparaturarten/{rid}"
        bauteil = r.get("bauteil")
        mangel = r.get("mangel")
        if bauteil not in m["bauteile"]:
            f.append(Befund(FEHLER, p, f"bauteil '{bauteil}' steht nicht im Kanon."))
            continue
        if mangel not in m["maengel_je_bauteil"].get(bauteil, set()):
            f.append(Befund(FEHLER, p, f"mangel '{mangel}' steht nicht in "
                                       f"kanon bauteile.{bauteil}.typische_maengel."))
        if rid != f"{bauteil}_{mangel}":
            f.append(Befund(WARNUNG, p, f"ID folgt nicht dem Muster <bauteil>_<mangel> "
                                        f"('{bauteil}_{mangel}')."))
        abgedeckt.setdefault(bauteil, set()).add(mangel)
        if r.get("pruefbar_ab_stufe") not in m["pruefstufen"]:
            f.append(Befund(FEHLER, p, f"pruefbar_ab_stufe '{r.get('pruefbar_ab_stufe')}' ist keine "
                                       f"Pruefstufe des Kanons."))
        if r.get("delegierbar_ab") not in m["rollen"]:
            f.append(Befund(FEHLER, p, f"delegierbar_ab '{r.get('delegierbar_ab')}' ist keine Rolle "
                                       f"des Kanons."))
        at = float(r.get("anteil_am_bauteilwert", 0))
        aa = float(r.get("anteil_an_arbeitsstunden", 0))
        if not 0.0 < at <= 1.0:
            f.append(Befund(FEHLER, p, f"anteil_am_bauteilwert {at} muss ueber 0 und hoechstens 1 sein."))
        if not 0.0 < aa <= 2.0:
            f.append(Befund(FEHLER, p, f"anteil_an_arbeitsstunden {aa} muss ueber 0 und hoechstens 2 sein."))
        stufen = r.get("qualitaetsstufen")
        if not isinstance(stufen, dict) or set(stufen) != set(QUALITAETSREIHE):
            f.append(Befund(FEHLER, p, f"qualitaetsstufen muessen genau {', '.join(QUALITAETSREIHE)} "
                                       f"enthalten, vorhanden: {sorted(stufen) if isinstance(stufen, dict) else stufen}."))
            continue
        vk = vh = -1.0
        for qid in QUALITAETSREIHE:
            s = stufen[qid]
            q = tq.get(qid, {})
            soll_teile = round(float(teile_basis.get(bauteil, 0)) * at * float(q.get("kosten_faktor", 0)), 1)
            if abs(float(s.get("teile_eur", 0)) - soll_teile) > 0.15:
                f.append(Befund(FEHLER, f"{p}/{qid}",
                                f"teile_eur {s.get('teile_eur')} passt nicht zu K1: "
                                f"{teile_basis.get(bauteil)} x {at} x {q.get('kosten_faktor')} = {soll_teile}."))
            soll_std = round(float(stunden_basis.get(bauteil, 0)) * aa * float(q.get("dauer_faktor", 0)), 2)
            if abs(float(s.get("arbeitsstunden", 0)) - soll_std) > 0.02:
                f.append(Befund(FEHLER, f"{p}/{qid}",
                                f"arbeitsstunden {s.get('arbeitsstunden')} passt nicht zu K1: "
                                f"{stunden_basis.get(bauteil)} x {aa} x {q.get('dauer_faktor')} = {soll_std}."))
            kosten = float(s.get("teile_eur", 0))
            if kosten <= vk:
                f.append(Befund(FEHLER, f"{p}/{qid}", f"teile_eur {kosten} nicht groesser als bei der "
                                                      f"Stufe davor ({vk})."))
            vk = kosten
            halt = float(s.get("haltbarkeit_markttage", 0))
            if halt <= vh:
                f.append(Befund(FEHLER, f"{p}/{qid}", f"haltbarkeit_markttage {halt} nicht groesser als "
                                                      f"bei der Stufe davor ({vh})."))
            vh = halt
            if float(s.get("haltbarkeit_markttage", 0)) != float(q.get("haltbarkeit_markttage", -1)):
                f.append(Befund(FEHLER, f"{p}/{qid}", "haltbarkeit_markttage weicht von der Teilequalitaet ab."))
            if bool(s.get("offenlegungspflichtig")) != bool(q.get("offenlegungspflichtig")):
                f.append(Befund(FEHLER, f"{p}/{qid}", "offenlegungspflichtig weicht von der Teilequalitaet ab."))
            w = s.get("wertwirkung")
            if not isinstance(w, dict) or "beste_erreichbare_zustandsstufe" not in w:
                f.append(Befund(FEHLER, f"{p}/{qid}", "wertwirkung fehlt oder ist unvollstaendig."))
        if r.get("smart_repair_moeglich") and bauteil not in ("lack", "karosserie", "innenraum"):
            f.append(Befund(WARNUNG, p, f"smart_repair_moeglich bei Bauteil '{bauteil}' - Smart Repair "
                                        f"betrifft Lack, Karosserie und Innenraum."))
    # Vollstaendigkeit: jeder typische Mangel des Kanons braucht eine Reparaturart
    for bauteil, maengel in m["maengel_je_bauteil"].items():
        fehlend = maengel - abgedeckt.get(bauteil, set())
        if fehlend:
            f.append(Befund(FEHLER, f"reparaturarten/{bauteil}",
                            f"ohne Reparaturart: {', '.join(sorted(fehlend))}. Jeder typische Mangel "
                            f"des Kanons braucht einen Weg, ihn zu beheben."))
    f.append(Befund(HINWEIS, "reparaturarten",
                    f"{len(b.get('reparaturarten', []))} Reparaturarten fuer "
                    f"{len(m['bauteile'])} Bauteile, je 4 Qualitaetsstufen = "
                    f"{len(b.get('reparaturarten', [])) * 4} Kombinationen."))
    return f


def pruefe_aufbereitung(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    import math
    schritte = {s["id"]: s for s in b.get("aufbereitungsschritte", []) if isinstance(s, dict)}
    plaetze = {a["id"] for a in b.get("arbeitsplaetze", []) if isinstance(a, dict)}
    optik = {bt["id"] for bt in (k1.get("zustand", {}).get("optikbauteile") or {})
             if not bt.startswith("_")} if False else {
        k for k in (k1.get("zustand", {}).get("optikbauteile") or {}) if not k.startswith("_")}
    for s in schritte.values():
        p = f"aufbereitungsschritte/{s.get('id')}"
        if s.get("delegierbar_ab") not in m["rollen"]:
            f.append(Befund(FEHLER, p, f"delegierbar_ab '{s.get('delegierbar_ab')}' ist keine Rolle "
                                       f"des Kanons."))
        if s.get("benoetigt_arbeitsplatz") and s["benoetigt_arbeitsplatz"] not in plaetze:
            f.append(Befund(FEHLER, p, f"benoetigt_arbeitsplatz '{s['benoetigt_arbeitsplatz']}' ist kein "
                                       f"Arbeitsplatz in betrieb.json."))
        for bt in (s.get("wirkung_auf_eindruck") or {}):
            if bt not in optik:
                f.append(Befund(FEHLER, p, f"wirkung_auf_eindruck nennt '{bt}' - kein Optikbauteil in "
                                           f"K1 zustand.optikbauteile ({', '.join(sorted(optik))})."))
        wst = s.get("wirkung_auf_standzeit_markttage")
        if wst is not None and wst > 0:
            f.append(Befund(FEHLER, p, f"wirkung_auf_standzeit_markttage {wst} ist positiv - Aufbereitung "
                                       f"soll die Standzeit senken, nicht heben."))
        if float(s.get("kosten_eur", 0)) < 0 or float(s.get("dauer_stunden", 0)) < 0:
            f.append(Befund(FEHLER, p, "Kosten oder Dauer sind negativ."))
        if not s.get("_quelle"):
            f.append(Befund(WARNUNG, p, "keine Herkunftsangabe (_quelle)."))
    # Pakete gegen K1 nachrechnen
    rm = b.get("aufbereitung_rechenmodell", {})
    std_mt = float(rm.get("produktive_stunden_je_markttag_aufbereiter", 0))
    if std_mt <= 0:
        f.append(Befund(FEHLER, "aufbereitung_rechenmodell",
                        "produktive_stunden_je_markttag_aufbereiter fehlt oder ist nicht positiv."))
        std_mt = 1.0
    k1auf = k1.get("aufbereitung", {}).get("umfang", {})
    for paket in b.get("aufbereitungspakete", []):
        pid = paket.get("id")
        p = f"aufbereitungspakete/{pid}"
        if pid not in k1auf:
            f.append(Befund(FEHLER, p, f"Paket '{pid}' kennt K1 aufbereitung.umfang nicht."))
            continue
        fehlend = [i for i in paket.get("schritte", []) if i not in schritte]
        if fehlend:
            f.append(Befund(FEHLER, p, f"unbekannte Schritte: {', '.join(fehlend)}."))
            continue
        kosten = sum(float(schritte[i]["kosten_eur"]) for i in paket["schritte"])
        stunden = sum(float(schritte[i]["dauer_stunden"]) for i in paket["schritte"])
        liege = sum(int(schritte[i]["liegezeit_markttage"]) for i in paket["schritte"])
        if abs(kosten - float(paket.get("kosten_eur", -1))) > 0.01:
            f.append(Befund(FEHLER, p, f"kosten_eur {paket.get('kosten_eur')} ist nicht die Summe der "
                                       f"Schritte ({kosten})."))
        k1k = float(k1auf[pid].get("kosten_eur", 0))
        if k1k > 0:
            abw = (kosten - k1k) / k1k
            if abs(abw) > 0.15:
                f.append(Befund(FEHLER, p, f"Summe der Schritte {kosten:.0f} EUR weicht um {abw*100:+.1f} "
                                           f"Prozent von K1 ({k1k:.0f} EUR) ab - erlaubt sind 15 Prozent."))
            else:
                f.append(Befund(HINWEIS, p, f"{kosten:.0f} EUR gegen K1 {k1k:.0f} EUR: {abw*100:+.1f} Prozent."))
        arb_mt = math.ceil(stunden / std_mt) if stunden else 0
        k1mt = int(k1auf[pid].get("dauer_markttage", 0))
        warte = int(paket.get("wartezeit_markttage_bei_einer_buehne", 0))
        gesamt = arb_mt + liege + warte
        if arb_mt != int(paket.get("arbeitstage_markttage", -1)):
            f.append(Befund(FEHLER, p, f"arbeitstage_markttage {paket.get('arbeitstage_markttage')} passt "
                                       f"nicht zu {stunden} Stunden bei {std_mt} Stunden je Markttag "
                                       f"(= {arb_mt})."))
        if gesamt != k1mt:
            f.append(Befund(FEHLER, p, f"Dauer {gesamt} Markttage (Arbeit {arb_mt} + Liegezeit {liege} + "
                                       f"Warten {warte}) trifft K1 nicht ({k1mt})."))
        if warte < 0:
            f.append(Befund(FEHLER, p, f"wartezeit_markttage_bei_einer_buehne ist negativ ({warte})."))
        beste = k1auf[pid].get("hebt_optikstufen")
        if beste is not None and paket.get("hebt_optikstufen") != beste:
            f.append(Befund(FEHLER, p, "hebt_optikstufen weicht von K1 ab."))
        if pid != "keine" and not paket.get("abwaehlbare_schritte") and pid == "premium":
            f.append(Befund(WARNUNG, p, "das Premiumpaket sollte mindestens einen abwaehlbaren Schritt "
                                        "nennen (Motorraumwaesche arbeitet gegen kundige Kaeufer)."))
    return f


def pruefe_mitarbeiter(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    mi = b.get("mitarbeiter", {})
    rollen = {r["id"]: r for r in mi.get("rollen", []) if isinstance(r, dict) and "id" in r}
    if set(rollen) != m["rollen"]:
        fehlend = m["rollen"] - set(rollen)
        zusatz = set(rollen) - m["rollen"]
        if fehlend:
            f.append(Befund(FEHLER, "mitarbeiter.rollen",
                            f"Rollen des Kanons fehlen: {', '.join(sorted(fehlend))}."))
        if zusatz:
            f.append(Befund(FEHLER, "mitarbeiter.rollen",
                            f"Rollen ohne Kanon-Eintrag: {', '.join(sorted(zusatz))}."))
    lo = k1.get("fixkosten", {}).get("loehne_eur_je_marktmonat", {})
    aufschlag = float(lo.get("arbeitgeberaufschlag", 0))
    fehlerarten = {x["id"]: x for x in mi.get("fehlerarten", []) if isinstance(x, dict)}
    vollkosten: list[float] = []
    for rid, r in sorted(rollen.items()):
        p = f"mitarbeiter.rollen/{rid}"
        spanne = r.get("gehalt_spanne_eur_monat")
        if not (isinstance(spanne, list) and len(spanne) == 2 and spanne[0] < spanne[1]):
            f.append(Befund(FEHLER, p, f"gehalt_spanne_eur_monat {spanne} muss [unten, oben] mit "
                                       f"unten < oben sein."))
            continue
        if rid in R2_GEHALT_EUR_MONAT:
            u, o, quelle = R2_GEHALT_EUR_MONAT[rid]
            if spanne[0] < u or spanne[1] > o:
                f.append(Befund(FEHLER, p, f"gehalt_spanne_eur_monat {spanne} liegt ausserhalb der "
                                           f"Groessenordnung aus R2 [{u}, {o}]. {quelle}"))
        k1lohn = lo.get("verkaeufer_fixum" if rid == "verkaeufer" else rid)
        if k1lohn is None:
            f.append(Befund(WARNUNG, p, "K1 fixkosten.loehne_eur_je_marktmonat nennt diese Rolle nicht."))
        else:
            if not spanne[0] <= float(k1lohn) <= spanne[1]:
                f.append(Befund(FEHLER, p, f"K1-Lohn {k1lohn} EUR liegt nicht in der eigenen Spanne "
                                           f"{spanne}. K1 ist bei Geld fuehrend - die Spanne ist falsch."))
            if float(r.get("gehalt_k1_eur_monat", -1)) != float(k1lohn):
                f.append(Befund(FEHLER, p, f"gehalt_k1_eur_monat {r.get('gehalt_k1_eur_monat')} weicht von "
                                           f"K1 ({k1lohn}) ab."))
            soll = round(float(k1lohn) * (1 + aufschlag))
            if abs(float(r.get("vollkosten_eur_je_marktmonat", 0)) - soll) > 1:
                f.append(Befund(FEHLER, p, f"vollkosten_eur_je_marktmonat "
                                           f"{r.get('vollkosten_eur_je_marktmonat')} passt nicht zu "
                                           f"{k1lohn} x (1 + {aufschlag}) = {soll}."))
            vollkosten.append(float(r.get("vollkosten_eur_je_marktmonat", 0)))
        if abs(float(r.get("arbeitgeberaufschlag", -1)) - aufschlag) > 1e-9:
            f.append(Befund(FEHLER, p, f"arbeitgeberaufschlag weicht von K1 ({aufschlag}) ab."))
        achsen = r.get("faehigkeitsachsen")
        if not isinstance(achsen, list) or not achsen:
            f.append(Befund(FEHLER, p, "faehigkeitsachsen fehlen - ohne sie waechst nichts aus der "
                                       "Arbeitshistorie."))
        else:
            for a in achsen:
                for eid in a.get("waechst_aus", []):
                    if eid not in m["ereignisse"]:
                        f.append(Befund(FEHLER, f"{p}/{a.get('id')}",
                                        f"waechst_aus nennt '{eid}' - kein Ereignis im Kanon."))
        for fid in r.get("fehlerarten", []):
            if fid not in fehlerarten:
                f.append(Befund(FEHLER, p, f"fehlerarten nennt '{fid}' - nicht in "
                                           f"mitarbeiter.fehlerarten definiert."))
            elif rid not in fehlerarten[fid].get("rollen", []):
                f.append(Befund(FEHLER, p, f"Fehlerart '{fid}' fuehrt diese Rolle nicht in ihrer Liste."))
        if not r.get("darf_selbstaendig"):
            f.append(Befund(FEHLER, p, "darf_selbstaendig fehlt - ohne Delegationsrahmen ist keine "
                                       "Delegation moeglich."))
        if not r.get("darf_nicht"):
            f.append(Befund(FEHLER, p, "darf_nicht fehlt - der Rahmen braucht auch eine Grenze."))
        for feld in ("urlaubstage_je_marktjahr", "krankheitstage_erwartung_je_marktjahr",
                     "einarbeitung_markttage", "produktive_stunden_je_markttag"):
            if r.get(feld) is None:
                f.append(Befund(FEHLER, p, f"Feld '{feld}' fehlt."))
        if float(r.get("urlaubstage_je_marktjahr", 0)) < 24:
            f.append(Befund(WARNUNG, p, f"urlaubstage_je_marktjahr {r.get('urlaubstage_je_marktjahr')} liegt "
                                        f"unter 24 - das ist der gesetzliche Mindesturlaub bei "
                                        f"Sechstagewoche (nicht belegt, kein Rechtsrat)."))
        if not r.get("_quelle_gehalt"):
            f.append(Befund(WARNUNG, p, "keine Herkunftsangabe zum Gehalt (_quelle_gehalt)."))
    if vollkosten:
        schnitt_jahr = sum(vollkosten) / len(vollkosten) * 12
        unten, oben = R2_PERSONALKOSTEN_TOLERANZ
        if not R2_PERSONALKOSTEN_JAHR * unten <= schnitt_jahr <= R2_PERSONALKOSTEN_JAHR * oben:
            f.append(Befund(WARNUNG, "mitarbeiter.rollen",
                            f"mittlere Personalkosten {schnitt_jahr:,.0f} EUR je Mitarbeiter und Marktjahr "
                            f"liegen ausserhalb von {R2_PERSONALKOSTEN_JAHR*unten:,.0f} bis "
                            f"{R2_PERSONALKOSTEN_JAHR*oben:,.0f} EUR (BELEGT: rund 55.000 EUR, R2 Quelle 90)."))
        else:
            f.append(Befund(HINWEIS, "mitarbeiter.rollen",
                            f"mittlere Personalkosten {schnitt_jahr:,.0f} EUR je Mitarbeiter und Marktjahr "
                            f"gegen die belegten 55.000 EUR (R2 Quelle 90) - "
                            f"{schnitt_jahr/R2_PERSONALKOSTEN_JAHR*100:.0f} Prozent."))
    # Lernkurve
    lk = mi.get("lernkurve", {})
    schwellen = lk.get("schwelle_vorgaenge", {})
    letzte = -1
    for stufe in sorted(schwellen, key=lambda x: int(x)):
        wert = int(schwellen[stufe])
        if wert <= letzte:
            f.append(Befund(FEHLER, "mitarbeiter.lernkurve",
                            f"schwelle_vorgaenge Stufe {stufe} ({wert}) ist nicht groesser als die Stufe "
                            f"davor ({letzte})."))
        letzte = wert
    if int(lk.get("stufen", 0)) != len(schwellen):
        f.append(Befund(FEHLER, "mitarbeiter.lernkurve",
                        f"stufen ({lk.get('stufen')}) passt nicht zur Zahl der Schwellen ({len(schwellen)})."))
    deckel = lk.get("deckel_relativ_zum_spieler")
    if deckel is None or not 0 < float(deckel) < 1:
        f.append(Befund(FEHLER, "mitarbeiter.lernkurve",
                        f"deckel_relativ_zum_spieler ({deckel}) muss zwischen 0 und 1 liegen. Ein "
                        f"Mitarbeiter, der besser ist als der Spieler, nimmt das Spiel weg (R9 M42)."))
    if lk.get("kein_verfall") is not True:
        f.append(Befund(FEHLER, "mitarbeiter.lernkurve",
                        "kein_verfall muss wahr sein: Rueckschlaege duerfen Fortschritt verlangsamen, "
                        "nie loeschen (R8 Abschnitt H)."))
    tor = lk.get("guetetor", {}).get("nacharbeitsquote_max_fuer_aufstieg", {})
    letzte_q = 2.0
    for stufe in sorted(tor, key=lambda x: int(x)):
        q = float(tor[stufe])
        if q >= letzte_q:
            f.append(Befund(FEHLER, "mitarbeiter.lernkurve.guetetor",
                            f"nacharbeitsquote_max_fuer_aufstieg Stufe {stufe} ({q}) ist nicht strenger als "
                            f"die Stufe davor ({letzte_q})."))
        letzte_q = q
    # Fehlerarten
    for fid, x in sorted(fehlerarten.items()):
        p = f"mitarbeiter.fehlerarten/{fid}"
        if not ID_MUSTER.match(fid):
            f.append(Befund(FEHLER, p, "ID verstoesst gegen die Konvention."))
        for rid in x.get("rollen", []):
            if rid not in m["rollen"]:
                f.append(Befund(FEHLER, p, f"rollen nennt '{rid}' - keine Rolle des Kanons."))
        if x.get("ereignis") not in m["ereignisse"]:
            f.append(Befund(FEHLER, p, f"ereignis '{x.get('ereignis')}' steht nicht im Kanon."))
        w = x.get("wahrscheinlichkeit_je_stufe", {})
        letzte_w = 2.0
        for stufe in sorted(w, key=lambda y: int(y)):
            wert = float(w[stufe])
            if not 0 <= wert <= 1:
                f.append(Befund(FEHLER, p, f"Wahrscheinlichkeit Stufe {stufe} ({wert}) ist keine Quote."))
            if wert >= letzte_w:
                f.append(Befund(FEHLER, p, f"Wahrscheinlichkeit Stufe {stufe} ({wert}) sinkt nicht gegenueber "
                                           f"der Stufe davor ({letzte_w}) - Koennen muss Fehler senken."))
            letzte_w = wert
        if len(w) != int(lk.get("stufen", 5)):
            f.append(Befund(FEHLER, p, f"Wahrscheinlichkeit ist fuer {len(w)} Stufen angegeben, die "
                                       f"Lernkurve hat {lk.get('stufen')}."))
        if not x.get("erkennbar_an"):
            f.append(Befund(FEHLER, p, "erkennbar_an fehlt - kein Fehler ohne vorher erkennbare Ursache "
                                       "(R8 Abschnitt H)."))
    # Zufriedenheit
    stufen = mi.get("stimmungsstufen", [])
    werte = [int(s.get("wert", 0)) for s in stufen if isinstance(s, dict)]
    if sorted(werte, reverse=True) != werte or len(set(werte)) != len(werte):
        f.append(Befund(FEHLER, "mitarbeiter.stimmungsstufen",
                        f"die Werte {werte} muessen streng fallend und eindeutig sein."))
    for z in mi.get("zufriedenheitsfaktoren", []):
        p = f"mitarbeiter.zufriedenheitsfaktoren/{z.get('id')}"
        if z.get("richtung") not in ("positiv", "negativ", "beides"):
            f.append(Befund(FEHLER, p, f"richtung '{z.get('richtung')}' muss positiv, negativ oder "
                                       f"beides sein."))
        if not 0 < int(z.get("wirkung_stufen", 0)) <= len(stufen):
            f.append(Befund(FEHLER, p, f"wirkung_stufen {z.get('wirkung_stufen')} liegt ausserhalb von 1 "
                                       f"bis {len(stufen)}."))
    for k in mi.get("konflikte", []):
        p = f"mitarbeiter.konflikte/{k.get('id')}"
        for rid in k.get("beteiligte", []):
            if rid not in m["rollen"]:
                f.append(Befund(FEHLER, p, f"beteiligte nennt '{rid}' - keine Rolle des Kanons."))
        if len(k.get("loesung") or []) < 1:
            f.append(Befund(FEHLER, p, "ohne Loesung ist der Konflikt keine Entscheidung, sondern Schaden."))
    # Delegation
    de = mi.get("delegation", {})
    for s in de.get("stufen", []):
        p = f"mitarbeiter.delegation/{s.get('id')}"
        if s.get("ereignis") not in m["ereignisse"]:
            f.append(Befund(FEHLER, p, f"ereignis '{s.get('ereignis')}' steht nicht im Kanon."))
        k = s.get("kosten_eur")
        if not (isinstance(k, list) and len(k) == 2 and 0 <= k[0] <= k[1]):
            f.append(Befund(FEHLER, p, f"kosten_eur {k} muss [unten, oben] mit 0 <= unten <= oben sein."))
    if de.get("stufen"):
        erste = de["stufen"][0].get("kosten_eur", [0, 0])[0]
        if erste > 200:
            f.append(Befund(WARNUNG, "mitarbeiter.delegation",
                            f"die erste Delegationsstufe kostet {erste} EUR. Bei Supermarket Simulator "
                            f"erreichen nur 3,1 Prozent den ersten Mitarbeiter (R10 Abschnitt J.2) - die "
                            f"erste Stufe muss billig und frueh sein."))
    zq = de.get("zielquote_erster_delegationsmoment")
    if zq is None or not 0 < float(zq) <= 1:
        f.append(Befund(FEHLER, "mitarbeiter.delegation",
                        f"zielquote_erster_delegationsmoment ({zq}) fehlt oder ist keine Quote."))
    elif float(zq) <= 0.031:
        f.append(Befund(FEHLER, "mitarbeiter.delegation",
                        f"zielquote_erster_delegationsmoment {zq} liegt nicht ueber den gemessenen 3,1 "
                        f"Prozent des Vorbilds - dann waere nichts besser gemacht."))
    return f


def pruefe_ausbau(b: dict, m: dict, k1: dict, hof: dict | None) -> list[Befund]:
    f: list[Befund] = []
    stufen = {s["id"]: s for s in b.get("ausbaustufen", []) if isinstance(s, dict) and "id" in s}
    gebaeude = b.get("gebaeude", {})
    # Verweise und Pflichtfelder
    for sid, s in sorted(stufen.items()):
        p = f"ausbaustufen/{sid}"
        for v in s.get("voraussetzung", []):
            if v not in stufen:
                f.append(Befund(FEHLER, p, f"voraussetzung '{v}' ist keine Ausbaustufe."))
        if not isinstance(s.get("kosten_eur"), (int, float)) or s["kosten_eur"] < 0:
            f.append(Befund(FEHLER, p, f"kosten_eur {s.get('kosten_eur')} fehlt oder ist negativ."))
        if not isinstance(s.get("dauer_tage"), int) or s["dauer_tage"] < 0:
            f.append(Befund(FEHLER, p, f"dauer_tage {s.get('dauer_tage')} fehlt oder ist negativ."))
        if not s.get("sichtbare_veraenderung"):
            f.append(Befund(FEHLER, p, "sichtbare_veraenderung fehlt - jede Ausbaustufe muss am Hof zu "
                                       "sehen sein (R10 Regel 17)."))
        pb = s.get("platzbedarf")
        if not isinstance(pb, dict) or "aussen_qm" not in pb or "innen_qm" not in pb:
            f.append(Befund(FEHLER, p, "platzbedarf braucht aussen_qm und innen_qm."))
            continue
        if float(pb.get("innen_qm", 0)) > 0 and not pb.get("gebaeude"):
            f.append(Befund(FEHLER, p, "innen_qm ohne Gebaeude."))
        if pb.get("gebaeude") and pb["gebaeude"] not in gebaeude:
            f.append(Befund(FEHLER, p, f"gebaeude '{pb['gebaeude']}' steht nicht in betrieb.json gebaeude."))
        if not s.get("_quelle"):
            f.append(Befund(WARNUNG, p, "keine Herkunftsangabe (_quelle)."))
    # Zyklen und Erreichbarkeit
    zustand: dict[str, int] = {}
    zyklen: list[str] = []
    reihenfolge: list[str] = []

    def besuche(n: str, kette: tuple[str, ...]) -> None:
        if zustand.get(n) == 2:
            return
        if zustand.get(n) == 1:
            zyklen.append(" -> ".join(kette + (n,)))
            return
        zustand[n] = 1
        for v in stufen.get(n, {}).get("voraussetzung", []):
            if v in stufen:
                besuche(v, kette + (n,))
        zustand[n] = 2
        reihenfolge.append(n)

    for sid in sorted(stufen):
        besuche(sid, ())
    for z in zyklen:
        f.append(Befund(FEHLER, "ausbaustufen", f"Zyklus in den Abhaengigkeiten: {z}"))
    if not zyklen:
        f.append(Befund(HINWEIS, "ausbaustufen",
                        f"{len(stufen)} Stufen, zyklenfrei, topologisch sortierbar; "
                        f"{sum(1 for s in stufen.values() if not s.get('voraussetzung'))} Wurzel(n)."))
    # Erreichbarkeit: jede Stufe muss von einer Wurzel aus erreichbar sein
    wurzeln = {sid for sid, s in stufen.items() if not s.get("voraussetzung")}
    if not wurzeln:
        f.append(Befund(FEHLER, "ausbaustufen", "keine Stufe ohne Voraussetzung - nichts ist baubar."))
    erreichbar: set[str] = set()
    geaendert = True
    while geaendert:
        geaendert = False
        for sid, s in stufen.items():
            if sid in erreichbar:
                continue
            if all(v in erreichbar for v in s.get("voraussetzung", [])):
                erreichbar.add(sid)
                geaendert = True
    for sid in sorted(set(stufen) - erreichbar):
        f.append(Befund(FEHLER, f"ausbaustufen/{sid}",
                        "nicht erreichbar: die Voraussetzungen sind nie alle erfuellbar."))
    # Ausbaustaende
    staende = b.get("ausbaustaende", [])
    zuordnung: dict[str, str] = {}
    for stand in staende:
        for sid in stand.get("neue_stufen", []):
            if sid not in stufen:
                f.append(Befund(FEHLER, f"ausbaustaende/{stand.get('id')}",
                                f"neue_stufen nennt '{sid}' - keine Ausbaustufe."))
            elif sid in zuordnung:
                f.append(Befund(FEHLER, f"ausbaustaende/{stand.get('id')}",
                                f"Stufe '{sid}' ist schon dem Stand '{zuordnung[sid]}' zugeordnet."))
            else:
                zuordnung[sid] = stand.get("id")
    for sid in sorted(set(stufen) - set(zuordnung)):
        f.append(Befund(FEHLER, f"ausbaustufen/{sid}", "keinem Ausbaustand zugeordnet."))
    if {s.get("id") for s in staende} != m["raenge"]:
        f.append(Befund(FEHLER, "ausbaustaende",
                        f"die Staende muessen genau den Haendlerraengen des Kanons entsprechen. "
                        f"Fehlend: {sorted(m['raenge'] - {s.get('id') for s in staende})}, "
                        f"zusaetzlich: {sorted({s.get('id') for s in staende} - m['raenge'])}."))
    # Reihenfolge: eine Stufe darf nicht vor ihrer Voraussetzung gebaut werden
    stand_nr = {s.get("id"): i for i, s in enumerate(staende)}
    for sid, stand in zuordnung.items():
        for v in stufen[sid].get("voraussetzung", []):
            if v in zuordnung and stand_nr.get(zuordnung[v], 0) > stand_nr.get(stand, 0):
                f.append(Befund(FEHLER, f"ausbaustufen/{sid}",
                                f"wird im Stand '{stand}' gebaut, die Voraussetzung '{v}' erst im "
                                f"spaeteren Stand '{zuordnung[v]}'."))
    # Zahlen je Stand gegen K1
    k1stufen = {s.get("id"): s for s in k1.get("fortschritt_referenz", {}).get("stufen", [])}
    plaetze = buehnen = 0
    for stand in staende:
        rid = stand.get("id")
        for sid in stand.get("neue_stufen", []):
            w = stufen.get(sid, {}).get("wirkung", {})
            plaetze += int(w.get("stellplaetze", 0) or 0)
            buehnen += int(w.get("hebebuehnen", 0) or 0)
        if int(stand.get("stellplaetze", -1)) != plaetze:
            f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                            f"stellplaetze {stand.get('stellplaetze')} passt nicht zur Summe der Stufen "
                            f"({plaetze})."))
        if int(stand.get("hebebuehnen", -1)) != buehnen:
            f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                            f"hebebuehnen {stand.get('hebebuehnen')} passt nicht zur Summe der Stufen "
                            f"({buehnen})."))
        k1s = k1stufen.get(rid)
        if k1s is None:
            f.append(Befund(WARNUNG, f"ausbaustaende/{rid}",
                            "K1 fortschritt_referenz kennt diesen Rang nicht."))
            continue
        if plaetze != int(k1s.get("stellplaetze", -1)):
            f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                            f"{plaetze} Stellplaetze, K1 fortschritt_referenz verlangt "
                            f"{k1s.get('stellplaetze')}."))
        if buehnen != int(k1s.get("hebebuehnen", -1)):
            f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                            f"{buehnen} Hebebuehnen, K1 fortschritt_referenz verlangt "
                            f"{k1s.get('hebebuehnen')}."))
        if stand.get("mitarbeiter") != k1s.get("mitarbeiter"):
            f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                            f"mitarbeiter {stand.get('mitarbeiter')} weicht von K1 "
                            f"{k1s.get('mitarbeiter')} ab."))
        for mit in stand.get("mitarbeiter", []):
            if mit not in m["rollen"]:
                f.append(Befund(FEHLER, f"ausbaustaende/{rid}", f"Rolle '{mit}' steht nicht im Kanon."))
        if float(stand.get("freie_flaeche_qm", 0)) < 0:
            f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                            f"freie_flaeche_qm {stand.get('freie_flaeche_qm')} ist negativ - der Hof ist "
                            f"ueberbaut."))
        soll_frei = round(float(stand.get("grundstueck_qm", 0))
                          - float(stand.get("gebaeudegrundflaeche_qm", 0))
                          - float(stand.get("aussenflaeche_belegt_qm", 0)), 1)
        if abs(soll_frei - float(stand.get("freie_flaeche_qm", 0))) > 0.2:
            f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                            f"freie_flaeche_qm {stand.get('freie_flaeche_qm')} passt nicht zu "
                            f"{stand.get('grundstueck_qm')} - {stand.get('gebaeudegrundflaeche_qm')} - "
                            f"{stand.get('aussenflaeche_belegt_qm')} = {soll_frei}."))
        for g, v in (stand.get("innennutzung_qm") or {}).items():
            kap = float(gebaeude.get(g, {}).get("flaeche_qm", 0))
            if float(v) > kap + 0.01:
                f.append(Befund(FEHLER, f"ausbaustaende/{rid}",
                                f"Gebaeude '{g}': {v} Quadratmeter belegt, aber nur {kap} vorhanden."))
    # Gebaeude
    for g, d in sorted(gebaeude.items()):
        p = f"gebaeude/{g}"
        soll = round(float(d.get("breite_m", 0)) * float(d.get("tiefe_m", 0)), 1)
        if abs(soll - float(d.get("flaeche_qm", 0))) > 0.15:
            f.append(Befund(FEHLER, p, f"flaeche_qm {d.get('flaeche_qm')} passt nicht zu "
                                       f"{d.get('breite_m')} x {d.get('tiefe_m')} = {soll}."))
        if d.get("ab_stufe") not in stufen:
            f.append(Befund(FEHLER, p, f"ab_stufe '{d.get('ab_stufe')}' ist keine Ausbaustufe."))
    # Masse gegen das Grafik-Grundgeruest
    if hof:
        gr = hof.get("grundstueck", {})
        flaeche = float(gr.get("breite", 0)) * float(gr.get("tiefe", 0))
        erster = staende[0] if staende else {}
        if abs(float(erster.get("grundstueck_qm", 0)) - flaeche) > 1.0:
            f.append(Befund(FEHLER, "ausbaustaende",
                            f"der erste Ausbaustand nennt {erster.get('grundstueck_qm')} Quadratmeter, "
                            f"godot/daten/hof.json {flaeche:.0f} ({gr.get('breite')} x {gr.get('tiefe')} m)."))
        hof_gebaeude = {x.get("id"): x for x in hof.get("gebaeude", [])}
        for g, d in gebaeude.items():
            bezug = d.get("hof_json_bezug")
            if not bezug or not bezug.startswith("gebaeude."):
                continue
            name = bezug.split(".", 1)[1]
            hg = hof_gebaeude.get(name)
            if hg is None:
                f.append(Befund(FEHLER, f"gebaeude/{g}",
                                f"hof_json_bezug '{bezug}' - godot/daten/hof.json hat kein Gebaeude '{name}'."))
                continue
            if (abs(float(hg.get("breite", 0)) - float(d.get("breite_m", 0))) > 0.01
                    or abs(float(hg.get("tiefe", 0)) - float(d.get("tiefe_m", 0))) > 0.01):
                f.append(Befund(FEHLER, f"gebaeude/{g}",
                                f"Masse {d.get('breite_m')} x {d.get('tiefe_m')} m weichen von hof.json "
                                f"({hg.get('breite')} x {hg.get('tiefe')} m) ab."))
        # Eigener Befund am Grundgeruest, nicht an betrieb.json
        tiefe = float(gr.get("tiefe", 0))
        for hg in hof.get("gebaeude", []):
            hinten = float(hg.get("position", [0, 0, 0])[2]) + float(hg.get("tiefe", 0))
            if hinten > tiefe + 0.01:
                f.append(Befund(HINWEIS, "godot/daten/hof.json",
                                f"Gebaeude '{hg.get('id')}' reicht bis z = {hinten:.1f} m und damit "
                                f"{hinten - tiefe:.1f} m ueber die Grundstuecktiefe von {tiefe:.1f} m hinaus. "
                                f"Nicht von K10 zu aendern - dem Grundgeruest melden."))
    return f


def pruefe_standorte(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    stufen = {s["id"] for s in b.get("ausbaustufen", []) if isinstance(s, dict)}
    reg = k1.get("region", {})
    ids = [s.get("id") for s in b.get("standorte", [])]
    for s in b.get("standorte", []):
        p = f"standorte/{s.get('id')}"
        if s.get("kanon_ort") not in m["orte"]:
            f.append(Befund(FEHLER, p, f"kanon_ort '{s.get('kanon_ort')}' steht nicht in kanon orte "
                                       f"(auch nicht in den Vorschlagsdateien)."))
        if s.get("region") not in m["regionen"]:
            f.append(Befund(FEHLER, p, f"region '{s.get('region')}' ist keine Region des Kanons."))
            continue
        for v in s.get("voraussetzung", []):
            if v not in stufen and v not in ids:
                f.append(Befund(FEHLER, p, f"voraussetzung '{v}' ist weder Ausbaustufe noch Standort."))
        for feld, k1feld in (("nachfrage_grundfaktor", "nachfrage_grundfaktor"),
                             ("stellplatzkosten_eur_je_markttag", "stellplatzkosten_eur_je_markttag"),
                             ("preisfaktor", "grundfaktor")):
            soll = (reg.get(k1feld) or {}).get(s["region"])
            if soll is None:
                f.append(Befund(WARNUNG, p, f"K1 region.{k1feld} kennt die Region nicht."))
            elif abs(float(s.get(feld, -99)) - float(soll)) > 1e-9:
                f.append(Befund(FEHLER, p, f"{feld} {s.get(feld)} weicht von K1 region.{k1feld}."
                                           f"{s['region']} ({soll}) ab."))
        for seg in s.get("schwerpunkt", []):
            pass  # Segmente werden in K1/W2 geprueft, hier nur Durchreiche
        if int(s.get("stellplaetze_max", 0)) <= 0:
            f.append(Befund(FEHLER, p, "stellplaetze_max fehlt oder ist nicht positiv."))
        if not s.get("vorteil") or not s.get("nachteil"):
            f.append(Befund(FEHLER, p, "jeder Standort braucht Vorteil UND Nachteil - sonst ist die Wahl "
                                       "keine Entscheidung."))
    k1regionen = {r for stand in k1.get("fortschritt_referenz", {}).get("stufen", [])
                  for r in stand.get("regionen", [])}
    eigene = {s.get("region") for s in b.get("standorte", [])}
    if not k1regionen <= eigene:
        f.append(Befund(FEHLER, "standorte",
                        f"K1 fortschritt_referenz nutzt Regionen ohne Standort in K10: "
                        f"{sorted(k1regionen - eigene)}."))
    return f


def pruefe_laufende_kosten(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    fx = k1.get("fixkosten", {})
    for p_eintrag in b.get("laufende_kosten", []):
        kid = p_eintrag.get("id")
        p = f"laufende_kosten/{kid}"
        spanne = p_eintrag.get("spanne_eur_je_marktmonat")
        if not (isinstance(spanne, list) and len(spanne) == 2 and spanne[0] <= spanne[1]):
            f.append(Befund(FEHLER, p, f"spanne_eur_je_marktmonat {spanne} muss [unten, oben] sein."))
            continue
        u, o = R2_LAUFENDE_KOSTEN_EUR_MONAT
        if spanne[0] < u or spanne[1] > o:
            f.append(Befund(FEHLER, p, f"spanne_eur_je_marktmonat {spanne} liegt ausserhalb der "
                                       f"Groessenordnung [{u}, {o}] EUR je Marktmonat. R2 Abschnitt 16 "
                                       f"nennt keine deutsche Kennzahl 'Kosten je Verkauf' - deshalb nur "
                                       f"diese weite Plausibilitaetsgrenze."))
        if not p_eintrag.get("herkunft"):
            f.append(Befund(FEHLER, p, "herkunft fehlt (belegt, belegt_abgeleitet, "
                                       "belegt_mit_widerspruch, schaetzung oder festlegung_k1)."))
        elif p_eintrag["herkunft"] not in ("belegt", "belegt_abgeleitet", "belegt_mit_widerspruch",
                                           "schaetzung", "festlegung_k1"):
            f.append(Befund(FEHLER, p, f"herkunft '{p_eintrag['herkunft']}' ist keine der erlaubten Arten."))
        if not p_eintrag.get("_quelle"):
            f.append(Befund(WARNUNG, p, "keine Herkunftsangabe (_quelle)."))
        je_rang = p_eintrag.get("je_rang_eur_je_marktmonat")
        if je_rang is not None:
            if set(je_rang) != m["raenge"]:
                f.append(Befund(FEHLER, p, f"je_rang_eur_je_marktmonat muss genau die Haendlerraenge des "
                                           f"Kanons nennen. Fehlend: {sorted(m['raenge'] - set(je_rang))}, "
                                           f"zusaetzlich: {sorted(set(je_rang) - m['raenge'])}."))
            for rang, wert in je_rang.items():
                if not spanne[0] <= float(wert) <= spanne[1]:
                    f.append(Befund(FEHLER, p, f"Rang '{rang}': {wert} EUR liegt ausserhalb der eigenen "
                                               f"Spanne {spanne}."))
            # gegen K1 abgleichen
            schluessel = p_eintrag.get("k1_schluessel") or ""
            ziel: object = fx
            for teil in schluessel.split(".")[1:]:
                if isinstance(ziel, dict):
                    ziel = ziel.get(teil, {})
            if isinstance(ziel, dict) and ziel:
                for rang, wert in je_rang.items():
                    if rang in ziel and abs(float(ziel[rang]) - float(wert)) > 0.01:
                        f.append(Befund(FEHLER, p, f"Rang '{rang}': {wert} EUR weicht von K1 "
                                                   f"{schluessel}.{rang} ({ziel[rang]}) ab. K1 ist bei "
                                                   f"Geld fuehrend."))
        if p_eintrag.get("zusaetzlich_zu_k1"):
            f.append(Befund(HINWEIS, p, "Posten fehlt in K1 fixkosten - er ist dort nachzutragen und "
                                        "bleibt bis dahin aus der Deckungsrechnung heraus, damit nichts "
                                        "doppelt zaehlt."))
    # Loehne: jede Rolle muss in K1 stehen
    lo = fx.get("loehne_eur_je_marktmonat", {})
    for rolle in sorted(m["rollen"]):
        schluessel = "verkaeufer_fixum" if rolle == "verkaeufer" else rolle
        if schluessel not in lo:
            f.append(Befund(FEHLER, "laufende_kosten/loehne",
                            f"K1 fixkosten.loehne_eur_je_marktmonat nennt die Rolle '{rolle}' nicht."))
    warn = fx.get("warnschwelle_personalkosten_anteil_rohertrag")
    if warn is None:
        f.append(Befund(WARNUNG, "laufende_kosten/loehne",
                        "K1 nennt keine Warnschwelle fuer den Personalkostenanteil (belegt: 57 Prozent "
                        "des Rohertrags, R2 Quelle 90)."))
    return f


def pruefe_deckungsrechnung(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    dr = b.get("deckungsrechnung")
    if not isinstance(dr, dict):
        return [Befund(FEHLER, "deckungsrechnung", "Abschnitt fehlt.")]
    # 1. Der Vergleichswert des Grundgeruests muss von derselben Funktion herauskommen.
    v = dr.get("vergleichswert_grundgeruest", {})
    fix = float(v.get("fixkosten_eur_je_monat", 0))
    db = float(v.get("deckungsbeitrag_je_fahrzeug_eur", 0))
    soll = float(v.get("noetige_verkaeufe", 0))
    ist = noetige_verkaeufe(fix, db)
    if ist is None:
        f.append(Befund(FEHLER, "deckungsrechnung.vergleichswert_grundgeruest",
                        "ohne Deckungsbeitrag ist die Frage nicht beantwortbar."))
    elif abs(ist - soll) > 0.05:
        f.append(Befund(FEHLER, "deckungsrechnung.vergleichswert_grundgeruest",
                        f"{fix:.0f} / {db:.0f} = {ist:.2f}, in der Datei steht {soll}. Der Vergleichswert "
                        f"des Grafik-Grundgeruests (godot/README.md) muss genau reproduziert werden."))
    else:
        f.append(Befund(HINWEIS, "deckungsrechnung.vergleichswert_grundgeruest",
                        f"{fix:.0f} EUR / {db:.0f} EUR = {ist:.2f} Verkaeufe - trifft den Wert des "
                        f"Grundgeruests ({soll})."))
    # 2. Jede Zeile nachrechnen
    k1stufen = {s.get("id"): s for s in k1.get("fortschritt_referenz", {}).get("stufen", [])}
    staende = {s.get("id"): s for s in b.get("ausbaustaende", [])}
    kennzahlen = k1.get("kennzahlen", {})
    ziel = kennzahlen.get("deckungsbeitrag_je_fahrzeug_prozent_ziel") or [0, 0]
    zeilen = dr.get("je_ausbaustand", [])
    if {z.get("ausbaustand") for z in zeilen} != m["raenge"]:
        f.append(Befund(FEHLER, "deckungsrechnung.je_ausbaustand",
                        "es muss genau eine Zeile je Haendlerrang des Kanons geben."))
    for z in zeilen:
        rid = z.get("ausbaustand")
        p = f"deckungsrechnung/{rid}"
        stand = staende.get(rid)
        if stand is None:
            f.append(Befund(FEHLER, p, "kein Ausbaustand mit dieser ID."))
            continue
        for feld in ("stellplaetze", "hebebuehnen", "mitarbeiter"):
            if z.get(feld) != stand.get(feld):
                f.append(Befund(FEHLER, p, f"{feld} {z.get(feld)} weicht vom Ausbaustand "
                                           f"({stand.get(feld)}) ab."))
        soll_fix = fixkosten_je_ausbaustand(rid, z.get("mitarbeiter", []), k1)
        ist_fix = z.get("fixkosten_eur_je_marktmonat", {})
        for teil, wert in soll_fix.items():
            if abs(float(ist_fix.get(teil, -1)) - wert) > 0.5:
                f.append(Befund(FEHLER, p, f"fixkosten.{teil} {ist_fix.get(teil)} passt nicht zu K1 "
                                           f"({wert})."))
        soll_svc = werkstattbeitrag(int(z.get("hebebuehnen", 0)), z.get("mitarbeiter", []), k1)
        if abs(float(z.get("werkstattbeitrag_eur_je_marktmonat", -1)) - soll_svc) > 0.5:
            f.append(Befund(FEHLER, p, f"werkstattbeitrag_eur_je_marktmonat "
                                       f"{z.get('werkstattbeitrag_eur_je_marktmonat')} passt nicht zu K1 "
                                       f"servicegeschaeft ({soll_svc})."))
        rest = round(float(ist_fix.get("summe", 0)) - soll_svc, 1)
        if abs(float(z.get("restfixkosten_nach_werkstatt_eur", -1e9)) - rest) > 0.5:
            f.append(Befund(FEHLER, p, f"restfixkosten_nach_werkstatt_eur "
                                       f"{z.get('restfixkosten_nach_werkstatt_eur')} passt nicht zu "
                                       f"{ist_fix.get('summe')} - {soll_svc} = {rest}."))
        # Preisband und die drei Annahmen
        k1s = k1stufen.get(rid, {})
        band = k1s.get("preisband_marktwert_eur") or [0, 0]
        mid = sum(band) / 2
        if abs(float(z.get("mittleres_preisband_eur", -1)) - mid) > 0.5:
            f.append(Befund(FEHLER, p, f"mittleres_preisband_eur {z.get('mittleres_preisband_eur')} passt "
                                       f"nicht zu K1 preisband_marktwert_eur {band} (Mitte {mid})."))
        dbs = z.get("deckungsbeitrag_je_fahrzeug_eur", {})
        for schluessel, anteil in (("k1_unterer_rand", ziel[0]), ("k1_oberer_rand", ziel[1])):
            soll_db = round(mid * float(anteil), 1)
            if abs(float(dbs.get(schluessel, -1)) - soll_db) > 0.2:
                f.append(Befund(FEHLER, p, f"deckungsbeitrag_je_fahrzeug_eur.{schluessel} "
                                           f"{dbs.get(schluessel)} passt nicht zu {mid} x {anteil} = "
                                           f"{soll_db}."))
        for schluessel, dbwert in dbs.items():
            erwartet_ohne = noetige_verkaeufe(float(ist_fix.get("summe", 0)), float(dbwert))
            erwartet_mit = noetige_verkaeufe(max(rest, 0.0), float(dbwert))
            ohne = (z.get("noetige_verkaeufe_je_marktmonat_ohne_werkstatt") or {}).get(schluessel)
            mit = (z.get("noetige_verkaeufe_je_marktmonat_mit_werkstatt") or {}).get(schluessel)
            if erwartet_ohne is None or ohne is None or abs(round(erwartet_ohne, 1) - float(ohne)) > 0.11:
                f.append(Befund(FEHLER, p, f"noetige_verkaeufe ohne Werkstatt ({schluessel}) ist {ohne}, "
                                           f"gerechnet {erwartet_ohne}."))
            if erwartet_mit is None or mit is None or abs(round(erwartet_mit, 1) - float(mit)) > 0.11:
                f.append(Befund(FEHLER, p, f"noetige_verkaeufe mit Werkstatt ({schluessel}) ist {mit}, "
                                           f"gerechnet {erwartet_mit}."))
        # Traegt sich der Stand? Gegen die Verkaeufe, die K1 fuer diesen Rang ausweist.
        mt = float(k1.get("zeit", {}).get("markttage_je_marktmonat", 28))
        faktor = float(k1.get("zeit", {}).get("marktzeit_faktor", 7))
        vk_mm = float(k1s.get("verkaeufe_je_spielwoche", 0)) / (7 * faktor / mt)
        if abs(round(vk_mm, 1) - float(z.get("tatsaechliche_verkaeufe_je_marktmonat_k1", -1))) > 0.11:
            f.append(Befund(FEHLER, p, f"tatsaechliche_verkaeufe_je_marktmonat_k1 "
                                       f"{z.get('tatsaechliche_verkaeufe_je_marktmonat_k1')} passt nicht zu "
                                       f"{k1s.get('verkaeufe_je_spielwoche')} Verkaeufen je Spielwoche "
                                       f"(= {vk_mm:.1f} je Marktmonat)."))
        noetig = (z.get("noetige_verkaeufe_je_marktmonat_mit_werkstatt") or {}).get("k1_oberer_rand")
        traegt = noetig is not None and float(noetig) <= round(vk_mm, 1)
        if bool(z.get("traegt_sich_bei_k1_oberem_rand")) != traegt:
            f.append(Befund(FEHLER, p, f"traegt_sich_bei_k1_oberem_rand "
                                       f"{z.get('traegt_sich_bei_k1_oberem_rand')} passt nicht zum "
                                       f"Ergebnis ({traegt})."))
        if not traegt:
            f.append(Befund(WARNUNG, p,
                            f"traegt sich nicht: mit dem oberen Rand von K1 ({dbs.get('k1_oberer_rand')} EUR "
                            f"je Fahrzeug) braucht dieser Stand {noetig} Verkaeufe je Marktmonat, K1 weist "
                            f"aber nur {vk_mm:.1f} aus - und verbucht fuer den Rang trotzdem Gewinn. "
                            f"Mit dem Wert des Grundgeruests (671 EUR) sind es "
                            f"{(z.get('noetige_verkaeufe_je_marktmonat_mit_werkstatt') or {}).get('grundgeruest_671')}. "
                            f"Einer der Werte ist falsch; die Entscheidung gehoert zu K1."))
    # 3. Die Annahmen muessen benannt und belegt sein
    for a in dr.get("db_annahmen", []):
        if a.get("art") not in ("fest", "anteil"):
            f.append(Befund(FEHLER, f"deckungsrechnung.db_annahmen/{a.get('id')}",
                            f"art '{a.get('art')}' muss 'fest' oder 'anteil' sein."))
        if not a.get("_quelle"):
            f.append(Befund(WARNUNG, f"deckungsrechnung.db_annahmen/{a.get('id')}",
                            "keine Herkunftsangabe."))
    return f


def pruefe_erfolge(b: dict, kanon: dict) -> list[Befund]:
    f: list[Befund] = []
    for e in b.get("erfolge_entwurf", []):
        titel = e.get("arbeitstitel", "?")
        t = e.get("trigger")
        if not isinstance(t, dict):
            f.append(Befund(FEHLER, f"erfolge_entwurf/{titel}", "trigger fehlt."))
            continue
        for text in pruefe_trigger(t, kanon, f"erfolge_entwurf/{titel}"):
            f.append(Befund(FEHLER, f"erfolge_entwurf/{titel}", text))
        q = e.get("zielquote")
        if q is None or not 0 < float(q) <= 1:
            f.append(Befund(FEHLER, f"erfolge_entwurf/{titel}",
                            f"zielquote {q} fehlt oder ist keine Quote."))
        if not e.get("_begruendung"):
            f.append(Befund(WARNUNG, f"erfolge_entwurf/{titel}", "keine Begruendung."))
    quoten = [float(e.get("zielquote", 0)) for e in b.get("erfolge_entwurf", [])]
    if quoten and max(quoten) < 0.5:
        f.append(Befund(WARNUNG, "erfolge_entwurf",
                        f"hoechste Zielquote {max(quoten):.0%} - es fehlt ein Einstiegserfolg, den fast "
                        f"jeder erreicht (beim Vorbild 87,9 Prozent fuer das erste gekaufte Auto)."))
    return f


def pruefe_meisterschaft(b: dict, m: dict) -> list[Befund]:
    f: list[Befund] = []
    for ms in b.get("meisterschaft", []):
        p = f"meisterschaft/{ms.get('bereich')}"
        if ms.get("bereich") not in m["meisterschaft"]:
            f.append(Befund(FEHLER, p, f"bereich '{ms.get('bereich')}' steht nicht in "
                                       f"kanon meisterschaftsbereiche."))
        leiter = ms.get("leiter") or []
        if len(leiter) != 5:
            f.append(Befund(WARNUNG, p, f"{len(leiter)} Stufen - fuenf sind der Standard im Kanon."))
        stufen = [int(x.get("stufe", 0)) for x in leiter]
        if stufen != sorted(stufen) or len(set(stufen)) != len(stufen):
            f.append(Befund(FEHLER, p, f"Stufen {stufen} muessen aufsteigend und eindeutig sein."))
        for feld in ("durchlaufzeit_markttage_max", "nacharbeitsquote_max"):
            werte = [x[feld] for x in leiter if feld in x]
            if werte and werte != sorted(werte, reverse=True):
                f.append(Befund(FEHLER, p, f"{feld} {werte} muss mit der Stufe strenger (kleiner) werden."))
        for feld in ("trefferquote_min",):
            werte = [x[feld] for x in leiter if feld in x]
            if werte and werte != sorted(werte):
                f.append(Befund(FEHLER, p, f"{feld} {werte} muss mit der Stufe steigen."))
        if not ms.get("_quelle"):
            f.append(Befund(WARNUNG, p, "keine Herkunftsangabe."))
    return f


def pruefe_hu(b: dict, m: dict, k1: dict) -> list[Befund]:
    f: list[Befund] = []
    hu = b.get("hu_vorbereitung", {})
    k1hu = k1.get("hu", {})
    for feld in ("kosten_eur", "nachpruefung_eur", "dauer_markttage", "intervall_monate",
                 "durchfallquote", "nachbesserung_pauschal_eur"):
        if feld in k1hu and float(hu.get(feld, -1)) != float(k1hu[feld]):
            f.append(Befund(FEHLER, f"hu_vorbereitung/{feld}",
                            f"{hu.get(feld)} weicht von K1 hu.{feld} ({k1hu[feld]}) ab."))
    if hu.get("durchfallquote_nach_zustandsstufe") != k1hu.get("durchfallquote_nach_zustandsstufe"):
        f.append(Befund(FEHLER, "hu_vorbereitung/durchfallquote_nach_zustandsstufe",
                        "weicht von K1 ab."))
    if hu.get("ort") not in m["orte"]:
        f.append(Befund(FEHLER, "hu_vorbereitung/ort", f"ort '{hu.get('ort')}' steht nicht in kanon orte."))
    v = hu.get("vorbereitung", {})
    plaetze = {a["id"] for a in b.get("arbeitsplaetze", []) if isinstance(a, dict)}
    rep = {r["id"] for r in b.get("reparaturarten", []) if isinstance(r, dict)}
    if v.get("benoetigt_arbeitsplatz") not in plaetze:
        f.append(Befund(FEHLER, "hu_vorbereitung.vorbereitung",
                        f"benoetigt_arbeitsplatz '{v.get('benoetigt_arbeitsplatz')}' ist kein Arbeitsplatz."))
    if v.get("benoetigt_rolle") not in m["rollen"]:
        f.append(Befund(FEHLER, "hu_vorbereitung.vorbereitung",
                        f"benoetigt_rolle '{v.get('benoetigt_rolle')}' ist keine Rolle des Kanons."))
    for liste in ("geprueft_werden", "nicht_vermeidbar"):
        for rid in v.get(liste, []):
            if rid not in rep:
                f.append(Befund(FEHLER, "hu_vorbereitung.vorbereitung",
                                f"{liste} nennt '{rid}' - keine Reparaturart in betrieb.json."))
    hu_rel = {r["id"] for r in b.get("reparaturarten", []) if r.get("hu_relevant")}
    nicht_gedeckt = hu_rel - set(v.get("geprueft_werden", [])) - set(v.get("nicht_vermeidbar", []))
    if nicht_gedeckt:
        f.append(Befund(WARNUNG, "hu_vorbereitung.vorbereitung",
                        f"als hu_relevant markiert, aber in der Vorbereitung nicht genannt: "
                        f"{', '.join(sorted(nicht_gedeckt))}."))
    if not v.get("nicht_vermeidbar"):
        f.append(Befund(FEHLER, "hu_vorbereitung.vorbereitung",
                        "ohne einen Mangel, den die Vorbereitung NICHT loest, ist die HU keine Entscheidung "
                        "mehr, sondern eine Pflichtausgabe."))
    return f


def pruefe_pfusch(b: dict, m: dict) -> list[Befund]:
    f: list[Befund] = []
    pf = b.get("pfusch_und_spaetfolgen", {})
    if not pf:
        return [Befund(FEHLER, "pfusch_und_spaetfolgen", "Abschnitt fehlt.")]
    for eid in pf.get("ereignisfolge", []):
        if eid not in m["ereignisse"]:
            f.append(Befund(FEHLER, "pfusch_und_spaetfolgen.ereignisfolge",
                            f"'{eid}' steht nicht im Kanon."))
    sr = b.get("smart_repair", {})
    schritte = {s["id"] for s in b.get("aufbereitungsschritte", []) if isinstance(s, dict)}
    for sid in sr.get("schritte", []):
        if sid not in schritte:
            f.append(Befund(FEHLER, "smart_repair.schritte",
                            f"'{sid}' ist kein Aufbereitungsschritt in betrieb.json."))
    if not sr.get("grenzen"):
        f.append(Befund(FEHLER, "smart_repair", "grenzen fehlen - Smart Repair darf die Offenlegungspflicht "
                                                "nie aufheben."))
    ue = b.get("ueberwachsen", {})
    for eid in ue.get("ereignisfolge", []):
        if eid not in m["ereignisse"]:
            f.append(Befund(FEHLER, "ueberwachsen.ereignisfolge", f"'{eid}' steht nicht im Kanon."))
    for hg in ue.get("haertegrade", {}):
        if hg not in m["haertegrade"]:
            f.append(Befund(FEHLER, "ueberwachsen.haertegrade", f"'{hg}' ist kein Haertegrad des Kanons."))
    if len(ue.get("auswege") or []) < 3:
        f.append(Befund(FEHLER, "ueberwachsen.auswege",
                        "mindestens drei Auswege: ein Rueckschlag steht nie allein (R10 Regel 6)."))
    # Teilebeschaffung
    tb = b.get("teilebeschaffung", {})
    orte = m["orte"]
    stufen = {s["id"] for s in b.get("ausbaustufen", []) if isinstance(s, dict)}
    for h in tb.get("herkunft", []):
        p = f"teilebeschaffung/{h.get('id')}"
        if h.get("ort") and h["ort"] not in orte:
            f.append(Befund(FEHLER, p, f"ort '{h['ort']}' steht nicht in kanon orte."))
        if h.get("verfuegbar_ab") not in stufen:
            f.append(Befund(FEHLER, p, f"verfuegbar_ab '{h.get('verfuegbar_ab')}' ist keine Ausbaustufe."))
        lz = h.get("lieferzeit_markttage")
        if not (isinstance(lz, list) and len(lz) == 2 and 0 <= lz[0] <= lz[1]):
            f.append(Befund(FEHLER, p, f"lieferzeit_markttage {lz} muss [unten, oben] sein."))
    quoten = tb.get("nicht_lieferbar_wahrscheinlichkeit", {})
    ids = {h.get("id") for h in tb.get("herkunft", [])}
    if set(quoten) != ids:
        f.append(Befund(FEHLER, "teilebeschaffung.nicht_lieferbar_wahrscheinlichkeit",
                        f"muss genau die Herkuenfte nennen. Fehlend: {sorted(ids - set(quoten))}, "
                        f"zusaetzlich: {sorted(set(quoten) - ids)}."))
    return f


def pruefe_tagesablauf(b: dict) -> list[Befund]:
    f: list[Befund] = []
    phasen = [p.get("phase") for p in b.get("tagesablauf_betrieb", [])]
    if phasen != ["morgen", "tag", "abend"]:
        f.append(Befund(FEHLER, "tagesablauf_betrieb",
                        f"Phasen {phasen} - erwartet werden morgen, tag, abend (R10 Regel 1)."))
    for p in b.get("tagesablauf_betrieb", []):
        if p.get("phase") == "abend":
            zahlen = p.get("fuenf_zahlen") or []
            if len(zahlen) > 5:
                f.append(Befund(FEHLER, "tagesablauf_betrieb/abend",
                                f"{len(zahlen)} Zahlen - der Abendbericht zeigt hoechstens fuenf "
                                f"(R10 Regel 5)."))
    end = b.get("endgame", {})
    if not end.get("inhalte") or len(end["inhalte"]) < 4:
        f.append(Befund(FEHLER, "endgame", "mindestens vier Inhalte, die nach 30 Stunden noch tragen."))
    if not end.get("nicht_gebaut"):
        f.append(Befund(WARNUNG, "endgame", "nicht_gebaut fehlt - was wir ausdruecklich nicht bauen, "
                                            "gehoert dazu."))
    return f


def pruefe_betrieb(basis: str, nur_kanon: bool = False) -> tuple[list[Befund], dict, dict, dict]:
    befunde: list[Befund] = []
    kanon, kb = lade_kanon_tolerant(basis, nur_kanon=nur_kanon)
    befunde.extend(kb)
    b, bb = lies_json(os.path.join(basis, BETRIEB_DATEI))
    befunde.extend(bb)
    k1, kb1 = lies_json(os.path.join(basis, PREISMODELL_DATEI))
    befunde.extend(kb1)
    hof, hb = lies_json(os.path.join(basis, HOF_DATEI))
    if hof is None:
        befunde.append(Befund(WARNUNG, "godot/daten/hof.json",
                              "nicht lesbar - die Massenpruefung gegen das Grafik-Grundgeruest entfaellt."))
    if b is None or k1 is None or not kanon:
        return befunde, b or {}, k1 or {}, kanon
    m = kanon_mengen(kanon)
    befunde.extend(pruefe_kopf(b))
    befunde.extend(pruefe_kanon_regelversion(b, kanon))
    befunde.extend(pruefe_ids(b))
    befunde.extend(pruefe_arbeitsplaetze(b, m))
    befunde.extend(pruefe_teilequalitaeten(b, m, k1))
    befunde.extend(pruefe_reparaturarten(b, m, k1))
    befunde.extend(pruefe_aufbereitung(b, m, k1))
    befunde.extend(pruefe_mitarbeiter(b, m, k1))
    befunde.extend(pruefe_ausbau(b, m, k1, hof))
    befunde.extend(pruefe_standorte(b, m, k1))
    befunde.extend(pruefe_laufende_kosten(b, m, k1))
    befunde.extend(pruefe_deckungsrechnung(b, m, k1))
    befunde.extend(pruefe_erfolge(b, kanon))
    befunde.extend(pruefe_meisterschaft(b, m))
    befunde.extend(pruefe_hu(b, m, k1))
    befunde.extend(pruefe_pfusch(b, m))
    befunde.extend(pruefe_tagesablauf(b))
    return befunde, b, k1, kanon


# --------------------------------------------------------------------------- Ausgabe

def deckungstabelle(b: dict) -> str:
    """Die Tabelle, die so ins Kapitel gehoert: Fixkosten und noetige Verkaeufe je Ausbaustand."""
    dr = b.get("deckungsrechnung", {})
    v = dr.get("vergleichswert_grundgeruest", {})
    zeilen = [
        f"Vergleichswert Grundgeruest: {v.get('fixkosten_eur_je_monat'):,} EUR Fixkosten / "
        f"{v.get('deckungsbeitrag_je_fahrzeug_eur')} EUR je Fahrzeug = "
        f"{v.get('noetige_verkaeufe')} Verkaeufe im Monat".replace(",", "."),
        "",
        f"{'Ausbaustand':<16}{'Pl':>4}{'Bue':>5}{'MA':>4}{'Fix/MM':>9}{'Werkst':>8}{'Rest':>8}"
        f"{'DB 671':>8}{'DB 4%':>7}{'noetig':>8}{'moegl':>7}{'traegt':>8}",
        "-" * 100,
    ]
    for z in dr.get("je_ausbaustand", []):
        fix = z.get("fixkosten_eur_je_marktmonat", {})
        dbs = z.get("deckungsbeitrag_je_fahrzeug_eur", {})
        mit = z.get("noetige_verkaeufe_je_marktmonat_mit_werkstatt", {})
        zeilen.append(
            f"{z.get('ausbaustand'):<16}{z.get('stellplaetze'):>4}{z.get('hebebuehnen'):>5}"
            f"{len(z.get('mitarbeiter', [])):>4}{fix.get('summe', 0):>9,.0f}"
            f"{z.get('werkstattbeitrag_eur_je_marktmonat', 0):>8,.0f}"
            f"{z.get('restfixkosten_nach_werkstatt_eur', 0):>8,.0f}"
            f"{mit.get('grundgeruest_671', 0):>8.1f}{mit.get('k1_oberer_rand', 0):>7.1f}"
            f"{mit.get('k1_oberer_rand', 0):>8.1f}"
            f"{z.get('tatsaechliche_verkaeufe_je_marktmonat_k1', 0):>7.1f}"
            f"{('ja' if z.get('traegt_sich_bei_k1_oberem_rand') else 'NEIN'):>8}".replace(",", "."))
    return "\n".join(zeilen)


def _mengenzeilen(b: dict) -> list[str]:
    teile = []
    for liste in ("reparaturarten", "aufbereitungsschritte", "aufbereitungspakete", "arbeitsplaetze",
                  "ausbaustufen", "ausbaustaende", "standorte", "laufende_kosten", "erfolge_entwurf"):
        if isinstance(b.get(liste), list):
            teile.append(f"{liste} {len(b[liste])}")
    rollen = b.get("mitarbeiter", {}).get("rollen")
    if isinstance(rollen, list):
        teile.append(f"rollen {len(rollen)}")
    return teile


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description="Betriebsdaten pruefen (daten/betrieb.json).")
    p.add_argument("--basis", default=".", help="Projektordner (Standard: aktueller Ordner)")
    p.add_argument("--kurz", action="store_true", help="nur die Ergebniszeilen ausgeben")
    p.add_argument("--streng", action="store_true", help="Warnungen zaehlen wie Fehler")
    p.add_argument("--deckung", action="store_true", help="nur die Deckungstabelle ausgeben")
    p.add_argument("--nur-kanon", dest="nur_kanon", action="store_true",
                   help="Vorschlagsdateien nicht mitzaehlen: nur daten/kanon.json gilt")
    args = p.parse_args(argv)

    befunde, b, k1, kanon = pruefe_betrieb(args.basis, nur_kanon=args.nur_kanon)

    if args.deckung:
        if not b:
            print("daten/betrieb.json nicht lesbar.")
            return 1
        print(deckungstabelle(b))
        return 0

    fehler = [x for x in befunde if x.stufe == FEHLER]
    warnungen = [x for x in befunde if x.stufe == WARNUNG]
    hinweise = [x for x in befunde if x.stufe == HINWEIS]

    if not args.kurz:
        print("Pruefung der Betriebsdaten (K10) -", "Regelversion:", b.get("regelversion", "?"),
              "| Stand:", b.get("stand", "?"),
              "| Kanon:", kanon.get("regelversion", "nicht geladen"),
              "| K1:", k1.get("regelversion", "nicht geladen"))
        print("-" * 100)
        if b:
            print("Mengen:", ", ".join(_mengenzeilen(b)))
            quellen = kanon.get("_vorschlagsdateien") or []
            print("Vorschlagsdateien im Kanon:", ", ".join(quellen) if quellen else "keine")
            print("-" * 100)
            print(deckungstabelle(b))
            print("-" * 100)

    for titel, liste in ((FEHLER, fehler), (WARNUNG, warnungen), (HINWEIS, hinweise)):
        if not liste:
            continue
        if args.kurz and titel == HINWEIS:
            continue
        print(f"{titel} ({len(liste)}):")
        for x in liste:
            print(x.zeile())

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
