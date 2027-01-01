#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Pruefer fuer die Asset-Liste des Spiels "Autohaus" (Arbeitstitel).

Geprueft wird daten/assets.json. Das Kapitel dazu ist docs/kapitel/05-Kunst-und-Ton.md.

Was dieses Skript prueft:
  1. Echtes UTF-8, LF, gueltiges JSON, Kopf vollstaendig, Regelversion wie im Kanon.
  2. Pflichtfelder je Asset: id, art, meilenstein, herkunft, lizenz,
     geschaetzter_aufwand_stunden, kosten_eur, status, beschreibung, im_spiel.
  3. Erlaubte Werte fuer art, meilenstein, herkunft, status (aus 'erlaubte_werte');
     IDs nach Kanon-Muster und einmalig; Zahlen nicht negativ.
  4. LIZENZ: jede Lizenzangabe verweist auf einen Eintrag unter 'lizenzen'; jede fremde
     Quelle (gekauft, cc0, frei) nennt 'quelle'; die Herkunft passt zur Lizenz
     (cc0 -> CC0-Lizenz, eigen -> Lizenz 'eigen', gekauft -> kostenpflichtige Lizenz,
     frei -> kostenlose fremde Lizenz); Pflicht zur Namensnennung -> Feld 'namensnennung'.
  5. KI: Herkunft ki nennt 'werkzeug'; landet das Ergebnis im Spiel, muss die Lizenz
     kommerziell sein und 'steam_ki_offenlegung' true sein; KI-Fahrzeugmodelle sind eine
     WARNUNG (Markenrisiko, Vorgabe V4), bis 'marken_geprueft' das Datum der Sichtpruefung
     auf Embleme, Schriftzuege und markentypische Grills traegt.
  6. GELD NUR MIT FREIGABE: kosten_eur > 0 oder eine kostenpflichtige Lizenz verlangen
     status 'option' (oder 'verworfen'), solange 'freigabe_inhaber' kein Datum traegt.
     So wird kein kostenpflichtiger Dienst stillschweigend gesetzt.
  7. SUMMEN je Meilenstein: Aufwand und Kosten, getrennt nach gesetzt (ohne Option und
     Verworfenes) und mit Optionen; Abgleich mit 'budget_je_meilenstein' (WARNUNG).
  8. FARBEN (Barrierefreiheit): Kontrast jeder Textfarbe gegen jeden Grund nach WCAG 2.x
     mindestens 4,5:1 (FEHLER); Statuspaare je Farbmodus unter der Ziel-Sehschwaeche
     unterscheidbar (Farbabstand Delta E 76 mindestens 20, sonst WARNUNG); Simulation nach
     Machado, Oliveira und Fernandes 2009, Schweregrad 1,0.

Drei Stufen von Befunden:
  FEHLER   - Datei unbrauchbar oder Regel verletzt. Exit-Code 1.
  WARNUNG  - verdaechtig, nicht sicher falsch. Exit-Code 0, mit --streng 1.
  HINWEIS  - Summen und Buchhaltung.

Aufruf:
    python3 tools/validate_assets.py              # alles pruefen
    python3 tools/validate_assets.py --kurz       # nur Befunde und Ergebniszeile
    python3 tools/validate_assets.py --streng     # Warnungen zaehlen wie Fehler
    python3 tools/validate_assets.py --credits    # Liste fuer den Abspann ausgeben
    python3 tools/validate_assets.py --basis /pfad

Status: Vorschlag (Claude). Nur Standardbibliothek, Python 3.13.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import sys

FEHLER = "FEHLER"
WARNUNG = "WARNUNG"
HINWEIS = "HINWEIS"

ASSETS_DATEI = os.path.join("daten", "assets.json")
KANON_DATEI = os.path.join("daten", "kanon.json")
KOPFFELDER = ("version", "regelversion", "stand", "kapitel", "titel", "status")
PFLICHTFELDER = (
    "id", "art", "meilenstein", "herkunft", "lizenz", "geschaetzter_aufwand_stunden",
    "kosten_eur", "status", "beschreibung", "im_spiel",
)
ID_MUSTER = re.compile(r"^[a-z][a-z0-9_]{0,47}$")
DATUM_MUSTER = re.compile(r"^\d{4}-\d{2}-\d{2}$")
HEX_MUSTER = re.compile(r"^#[0-9A-Fa-f]{6}$")
FREMDE_HERKUNFT = ("gekauft", "cc0", "frei")
OHNE_SUMME = ("option", "verworfen")
KONTRAST_MIN = 4.5
DELTA_E_MIN = 20.0

# Machado, Oliveira, Fernandes (2009), Schweregrad 1.0, auf lineares RGB anzuwenden.
SIMULATION = {
    "protan": ((0.152286, 1.052583, -0.204868),
               (0.114503, 0.786281, 0.099216),
               (-0.003882, -0.048116, 1.051998)),
    "deutan": ((0.367322, 0.860646, -0.227968),
               (0.280085, 0.672501, 0.047413),
               (-0.011820, 0.042940, 0.968881)),
    "tritan": ((1.255528, -0.076749, -0.178779),
               (-0.078411, 0.930809, 0.147602),
               (0.004733, 0.691367, 0.303900)),
}
ZIEL_SEHSCHWAECHE = {
    "keine": (),
    "protan_deutan": ("protan", "deutan"),
    "tritan": ("tritan",),
}


class Befund:
    """Ein Befund mit Stufe, Ort und Text."""

    def __init__(self, stufe: str, pfad: str, text: str) -> None:
        self.stufe = stufe
        self.pfad = pfad
        self.text = text

    def zeile(self) -> str:
        return f"  {self.stufe:<8} {self.pfad:<44} {self.text}"

    def __repr__(self) -> str:
        return f"Befund({self.stufe}, {self.pfad!r}, {self.text!r})"


# --------------------------------------------------------------------------- lesen

def lies_json(pfad: str) -> tuple[dict | None, list[Befund]]:
    """Datei als UTF-8 mit LF lesen und als JSON-Objekt auswerten."""
    name = os.path.basename(pfad)
    try:
        with open(pfad, "rb") as f:
            roh = f.read()
    except FileNotFoundError:
        return None, [Befund(FEHLER, name, f"Datei fehlt: {pfad}")]
    except OSError as e:
        return None, [Befund(FEHLER, name, f"Datei nicht lesbar: {e}")]
    try:
        text = roh.decode("utf-8")
    except UnicodeDecodeError as e:
        return None, [Befund(FEHLER, name, f"Kein gueltiges UTF-8: {e}")]
    if text.startswith("﻿"):
        return None, [Befund(FEHLER, name, "BOM gefunden; verlangt ist UTF-8 ohne BOM.")]
    if "\r" in text:
        return None, [Befund(FEHLER, name, "Zeilenende CR gefunden; verlangt ist LF.")]
    try:
        daten = json.loads(text)
    except json.JSONDecodeError as e:
        return None, [Befund(FEHLER, name, f"Kein gueltiges JSON: {e}")]
    if not isinstance(daten, dict):
        return None, [Befund(FEHLER, name, "Oberste Ebene muss ein Objekt sein.")]
    return daten, []


def lade_alles(basis: str) -> tuple[dict | None, dict | None, list[Befund]]:
    """assets.json und den Kanon (nur Kopf) laden."""
    assets, befunde = lies_json(os.path.join(basis, ASSETS_DATEI))
    kanon, kb = lies_json(os.path.join(basis, KANON_DATEI))
    if kanon is None:
        befunde.append(Befund(WARNUNG, "kanon.json",
                              "Kanon nicht lesbar; Regelversion wird nicht verglichen."))
    return assets, kanon, befunde


# --------------------------------------------------------------------------- Farben

def hex_zu_rgb(wert: str) -> tuple[float, float, float]:
    return tuple(int(wert[i:i + 2], 16) / 255.0 for i in (1, 3, 5))  # type: ignore[return-value]


def _linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def _gamma(c: float) -> float:
    c = min(1.0, max(0.0, c))
    return c * 12.92 if c <= 0.0031308 else 1.055 * c ** (1 / 2.4) - 0.055


def leuchtdichte(rgb: tuple[float, float, float]) -> float:
    r, g, b = (_linear(c) for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def kontrast(a: str, b: str) -> float:
    """Kontrastverhaeltnis nach WCAG 2.x zwischen zwei Hex-Farben."""
    la, lb = leuchtdichte(hex_zu_rgb(a)), leuchtdichte(hex_zu_rgb(b))
    hell, dunkel = max(la, lb), min(la, lb)
    return (hell + 0.05) / (dunkel + 0.05)


def simuliere(rgb: tuple[float, float, float], art: str) -> tuple[float, float, float]:
    """Farbsehschwaeche simulieren (Machado 2009) - Ein- und Ausgabe sRGB 0..1."""
    lin = [_linear(c) for c in rgb]
    m = SIMULATION[art]
    aus = [sum(m[z][s] * lin[s] for s in range(3)) for z in range(3)]
    return tuple(_gamma(c) for c in aus)  # type: ignore[return-value]


def lab(rgb: tuple[float, float, float]) -> tuple[float, float, float]:
    r, g, b = (_linear(c) for c in rgb)
    x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
    y = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 1.0
    z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883

    def f(t: float) -> float:
        return t ** (1 / 3) if t > 216 / 24389 else (24389 / 27 * t + 16) / 116

    fx, fy, fz = f(x), f(y), f(z)
    return 116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)


def delta_e(a: tuple[float, float, float], b: tuple[float, float, float]) -> float:
    la, lb = lab(a), lab(b)
    return sum((p - q) ** 2 for p, q in zip(la, lb)) ** 0.5


# --------------------------------------------------------------------------- Pruefungen

def pruefe_kopf(d: dict, kanon: dict | None) -> list[Befund]:
    b: list[Befund] = []
    for feld in KOPFFELDER:
        if feld not in d:
            b.append(Befund(FEHLER, f"kopf.{feld}", "Kopffeld fehlt."))
    if "stand" in d and not DATUM_MUSTER.match(str(d["stand"])):
        b.append(Befund(FEHLER, "kopf.stand", f"Kein Datum JJJJ-MM-TT: {d['stand']!r}"))
    if kanon and "regelversion" in d and d["regelversion"] != kanon.get("regelversion"):
        b.append(Befund(WARNUNG, "kopf.regelversion",
                        f"{d['regelversion']!r} weicht vom Kanon ab ({kanon.get('regelversion')!r})."))
    for teil in ("erlaubte_werte", "lizenzen", "assets"):
        if teil not in d:
            b.append(Befund(FEHLER, teil, "Abschnitt fehlt."))
    ew = d.get("erlaubte_werte", {})
    for liste in ("art", "meilenstein", "herkunft", "status"):
        if not isinstance(ew.get(liste), list) or not ew.get(liste):
            b.append(Befund(FEHLER, f"erlaubte_werte.{liste}", "Liste fehlt oder ist leer."))
    return b


def pruefe_lizenzen(d: dict) -> list[Befund]:
    b: list[Befund] = []
    lizenzen = d.get("lizenzen", {})
    if not isinstance(lizenzen, dict):
        return [Befund(FEHLER, "lizenzen", "Muss ein Objekt sein.")]
    for schluessel, liz in lizenzen.items():
        pfad = f"lizenzen.{schluessel}"
        if not ID_MUSTER.match(schluessel):
            b.append(Befund(FEHLER, pfad, "Schluessel verletzt das ID-Muster."))
        if not isinstance(liz, dict):
            b.append(Befund(FEHLER, pfad, "Muss ein Objekt sein."))
            continue
        for feld in ("name", "kommerziell", "namensnennung_pflicht", "kostenpflichtig", "bedingungen"):
            if feld not in liz:
                b.append(Befund(FEHLER, pfad, f"Feld '{feld}' fehlt."))
        for feld in ("kommerziell", "namensnennung_pflicht", "kostenpflichtig"):
            if feld in liz and not isinstance(liz[feld], bool):
                b.append(Befund(FEHLER, pfad, f"'{feld}' muss true oder false sein."))
    if "eigen" not in lizenzen:
        b.append(Befund(FEHLER, "lizenzen.eigen", "Lizenz 'eigen' fehlt."))
    if "cc0_1_0" not in lizenzen:
        b.append(Befund(FEHLER, "lizenzen.cc0_1_0", "Lizenz 'cc0_1_0' fehlt."))
    return b


def _zahl(wert) -> bool:
    return isinstance(wert, (int, float)) and not isinstance(wert, bool)


def pruefe_asset(a: dict, i: int, d: dict, gesehen: set[str]) -> list[Befund]:
    b: list[Befund] = []
    aid = a.get("id") if isinstance(a, dict) else None
    pfad = f"assets[{i}]" + (f" {aid}" if aid else "")
    if not isinstance(a, dict):
        return [Befund(FEHLER, pfad, "Eintrag muss ein Objekt sein.")]
    for feld in PFLICHTFELDER:
        if feld not in a or a[feld] in (None, ""):
            b.append(Befund(FEHLER, pfad, f"Pflichtfeld '{feld}' fehlt oder ist leer."))
    if aid is not None:
        if not isinstance(aid, str) or not ID_MUSTER.match(aid):
            b.append(Befund(FEHLER, pfad, "ID verletzt das Muster ^[a-z][a-z0-9_]{0,47}$."))
        elif aid in gesehen:
            b.append(Befund(FEHLER, pfad, "ID doppelt."))
        else:
            gesehen.add(aid)
    ew = d.get("erlaubte_werte", {})
    for feld in ("art", "meilenstein", "herkunft", "status"):
        if feld in a and a[feld] not in ew.get(feld, []):
            b.append(Befund(FEHLER, pfad, f"{feld}={a[feld]!r} nicht erlaubt."))
    for feld in ("geschaetzter_aufwand_stunden", "kosten_eur"):
        if feld in a and (not _zahl(a[feld]) or a[feld] < 0):
            b.append(Befund(FEHLER, pfad, f"'{feld}' muss eine Zahl >= 0 sein."))
    if "im_spiel" in a and not isinstance(a["im_spiel"], bool):
        b.append(Befund(FEHLER, pfad, "'im_spiel' muss true oder false sein."))

    herkunft = a.get("herkunft")
    lizenzen = d.get("lizenzen", {}) if isinstance(d.get("lizenzen"), dict) else {}
    liz_id = a.get("lizenz")
    liz = lizenzen.get(liz_id) if isinstance(liz_id, str) else None
    if liz_id not in (None, "") and liz is None:
        b.append(Befund(FEHLER, pfad, f"Lizenz {liz_id!r} steht nicht unter 'lizenzen'."))

    # fremde Quelle braucht Quelle und passende Lizenz
    if herkunft in FREMDE_HERKUNFT:
        if not str(a.get("quelle", "")).strip():
            b.append(Befund(FEHLER, pfad, f"Fremde Quelle ({herkunft}) ohne Feld 'quelle'."))
        if liz_id == "eigen":
            b.append(Befund(FEHLER, pfad, f"Herkunft {herkunft} darf nicht unter Lizenz 'eigen' laufen."))
    if herkunft == "eigen" and liz_id not in (None, "", "eigen"):
        b.append(Befund(WARNUNG, pfad, f"Eigenes Asset mit fremder Lizenz {liz_id!r} - Absicht?"))
    if isinstance(liz, dict):
        if herkunft == "cc0" and liz_id != "cc0_1_0":
            b.append(Befund(FEHLER, pfad, f"Herkunft cc0 verlangt Lizenz 'cc0_1_0', nicht {liz_id!r}."))
        if herkunft == "gekauft" and not liz.get("kostenpflichtig"):
            b.append(Befund(FEHLER, pfad, "Herkunft gekauft verlangt eine kostenpflichtige Lizenz."))
        if herkunft == "frei" and liz.get("kostenpflichtig"):
            b.append(Befund(FEHLER, pfad, "Herkunft frei verlangt eine kostenlose Lizenz; sonst 'gekauft'."))
        if herkunft == "frei" and liz_id == "cc0_1_0":
            b.append(Befund(WARNUNG, pfad, "CC0 bitte als Herkunft 'cc0' fuehren, nicht 'frei'."))
        if liz.get("namensnennung_pflicht") and a.get("im_spiel") and not str(a.get("namensnennung", "")).strip():
            b.append(Befund(FEHLER, pfad, f"Lizenz {liz_id!r} verlangt Namensnennung; Feld 'namensnennung' fehlt."))
        if a.get("im_spiel") and liz.get("kommerziell") is False:
            b.append(Befund(FEHLER, pfad, f"Lizenz {liz_id!r} erlaubt keine kommerzielle Auslieferung, aber im_spiel=true."))

    # KI
    if herkunft == "ki":
        if not str(a.get("werkzeug", "")).strip():
            b.append(Befund(FEHLER, pfad, "KI-Asset ohne Feld 'werkzeug'."))
        if a.get("im_spiel") is True and a.get("steam_ki_offenlegung") is not True:
            b.append(Befund(FEHLER, pfad, "KI-Asset im Spiel verlangt steam_ki_offenlegung=true (Steam-Inhaltsumfrage)."))
        geprueft = a.get("marken_geprueft")
        if geprueft not in (None, "") and not (isinstance(geprueft, str) and DATUM_MUSTER.match(geprueft)):
            b.append(Befund(FEHLER, pfad, "'marken_geprueft' muss ein Datum JJJJ-MM-TT sein."))
        if a.get("art") == "modell_fahrzeug" and not geprueft:
            b.append(Befund(WARNUNG, pfad, "KI-Fahrzeugmodell: Risiko, reale Formen oder Marken nachzubilden (V4)."))

    # Geld nur mit Freigabe
    kosten = a.get("kosten_eur", 0) if _zahl(a.get("kosten_eur")) else 0
    kostenpflichtig = kosten > 0 or (isinstance(liz, dict) and liz.get("kostenpflichtig") is True)
    freigabe = a.get("freigabe_inhaber")
    if freigabe not in (None, "") and not (isinstance(freigabe, str) and DATUM_MUSTER.match(freigabe)):
        b.append(Befund(FEHLER, pfad, "'freigabe_inhaber' muss ein Datum JJJJ-MM-TT sein."))
    if kostenpflichtig and not freigabe and a.get("status") not in OHNE_SUMME:
        b.append(Befund(FEHLER, pfad, "Kostenpflichtig ohne Freigabe des Inhabers: status muss 'option' sein."))
    if herkunft == "gekauft" and kosten <= 0:
        b.append(Befund(WARNUNG, pfad, "Gekauft, aber kosten_eur ist 0."))
    return b


def summen(d: dict) -> dict[str, dict[str, float]]:
    """Aufwand und Kosten je Meilenstein: gesetzt und mit Optionen."""
    erg: dict[str, dict[str, float]] = {}
    for a in d.get("assets", []):
        if not isinstance(a, dict):
            continue
        m = a.get("meilenstein")
        if not isinstance(m, str):
            continue
        s = erg.setdefault(m, {"stunden": 0.0, "eur": 0.0, "stunden_mit_optionen": 0.0,
                               "eur_mit_optionen": 0.0, "anzahl": 0, "optionen": 0})
        h = a.get("geschaetzter_aufwand_stunden", 0)
        e = a.get("kosten_eur", 0)
        h = h if _zahl(h) else 0
        e = e if _zahl(e) else 0
        if a.get("status") == "verworfen":
            continue
        s["stunden_mit_optionen"] += h
        s["eur_mit_optionen"] += e
        if a.get("status") == "option":
            s["optionen"] += 1
            continue
        s["anzahl"] += 1
        s["stunden"] += h
        s["eur"] += e
    return erg


def pruefe_summen(d: dict) -> list[Befund]:
    b: list[Befund] = []
    budget = d.get("budget_je_meilenstein", {})
    erg = summen(d)
    for m in d.get("erlaubte_werte", {}).get("meilenstein", []):
        if m not in erg:
            continue
        s = erg[m]
        b.append(Befund(HINWEIS, f"summe.{m}",
                        f"{s['anzahl']} gesetzt: {s['stunden']:.1f} h, {s['eur']:.0f} EUR; "
                        f"mit {s['optionen']} Optionen: {s['stunden_mit_optionen']:.1f} h, "
                        f"{s['eur_mit_optionen']:.0f} EUR."))
        grenze = budget.get(m) if isinstance(budget, dict) else None
        if isinstance(grenze, dict):
            if _zahl(grenze.get("stunden_max")) and s["stunden"] > grenze["stunden_max"]:
                b.append(Befund(WARNUNG, f"summe.{m}",
                                f"Aufwand {s['stunden']:.1f} h ueber Budget {grenze['stunden_max']} h."))
            if _zahl(grenze.get("eur_max")) and s["eur"] > grenze["eur_max"]:
                b.append(Befund(WARNUNG, f"summe.{m}",
                                f"Kosten {s['eur']:.0f} EUR ueber Budget {grenze['eur_max']} EUR."))
    return b


def pruefe_farben(d: dict) -> list[Befund]:
    b: list[Befund] = []
    uf = d.get("ui_farben")
    if uf is None:
        return [Befund(WARNUNG, "ui_farben", "Kein Farbabschnitt; Kontrast nicht geprueft.")]
    gruende = uf.get("grund", [])
    marken = uf.get("text_marken", [])
    paare = uf.get("status_paare", [])
    modi = uf.get("modi", {})
    for g in gruende:
        if not isinstance(g, str) or not HEX_MUSTER.match(g):
            b.append(Befund(FEHLER, "ui_farben.grund", f"Keine Hex-Farbe: {g!r}"))
    if "standard" not in modi:
        b.append(Befund(FEHLER, "ui_farben.modi", "Modus 'standard' fehlt."))
    for name, modus in modi.items():
        pfad = f"ui_farben.modi.{name}"
        ziel = modus.get("ziel_sehschwaeche")
        if ziel not in ZIEL_SEHSCHWAECHE:
            b.append(Befund(FEHLER, pfad, f"ziel_sehschwaeche={ziel!r} unbekannt."))
            ziel = "keine"
        gueltig = True
        for marke in marken:
            wert = modus.get(marke)
            if not isinstance(wert, str) or not HEX_MUSTER.match(wert):
                b.append(Befund(FEHLER, pfad, f"Farbmarke '{marke}' fehlt oder ist keine Hex-Farbe."))
                gueltig = False
        if not gueltig:
            continue
        schwaechste = None
        for marke in marken:
            for g in gruende:
                if not HEX_MUSTER.match(str(g)):
                    continue
                k = kontrast(modus[marke], g)
                if schwaechste is None or k < schwaechste[0]:
                    schwaechste = (k, marke, g)
                if k < KONTRAST_MIN:
                    b.append(Befund(FEHLER, pfad,
                                    f"Kontrast {marke} {modus[marke]} auf {g}: {k:.2f}:1 < {KONTRAST_MIN}:1."))
        if schwaechste:
            b.append(Befund(HINWEIS, pfad, f"kleinster Kontrast {schwaechste[0]:.2f}:1 ({schwaechste[1]} auf {schwaechste[2]})."))
        for paar in paare:
            if len(paar) != 2 or paar[0] not in modus or paar[1] not in modus:
                b.append(Befund(FEHLER, pfad, f"Statuspaar {paar!r} unvollstaendig."))
                continue
            f1, f2 = hex_zu_rgb(modus[paar[0]]), hex_zu_rgb(modus[paar[1]])
            de = delta_e(f1, f2)
            if de < DELTA_E_MIN:
                b.append(Befund(WARNUNG, pfad, f"{paar[0]}/{paar[1]} bei normalem Sehen nur Delta E {de:.1f}."))
            for art in ZIEL_SEHSCHWAECHE[ziel]:
                de_s = delta_e(simuliere(f1, art), simuliere(f2, art))
                if de_s < DELTA_E_MIN:
                    b.append(Befund(WARNUNG, pfad,
                                    f"{paar[0]}/{paar[1]} unter {art}: Delta E {de_s:.1f} < {DELTA_E_MIN}."))
    # Lehrhinweis: wie schlecht ist der Standard fuer Rot-Gruen-Schwaeche?
    std = modi.get("standard", {})
    if isinstance(std.get("positiv"), str) and isinstance(std.get("negativ"), str) \
            and HEX_MUSTER.match(std["positiv"]) and HEX_MUSTER.match(std["negativ"]):
        f1, f2 = hex_zu_rgb(std["positiv"]), hex_zu_rgb(std["negativ"])
        werte = ", ".join(f"{art} {delta_e(simuliere(f1, art), simuliere(f2, art)):.1f}"
                          for art in ("protan", "deutan", "tritan"))
        b.append(Befund(HINWEIS, "ui_farben.modi.standard",
                        f"positiv/negativ im Standardmodus unter Simulation: {werte} (Grund fuer die Farbmodi)."))
    return b


def pruefe_assets(d: dict, kanon: dict | None) -> list[Befund]:
    b = pruefe_kopf(d, kanon)
    b += pruefe_lizenzen(d)
    assets = d.get("assets", [])
    if not isinstance(assets, list) or not assets:
        b.append(Befund(FEHLER, "assets", "Liste fehlt oder ist leer."))
        return b
    gesehen: set[str] = set()
    for i, a in enumerate(assets):
        b += pruefe_asset(a, i, d, gesehen)
    b += pruefe_summen(d)
    b += pruefe_farben(d)
    return b


def credits(d: dict) -> list[str]:
    """Zeilen fuer den Abspann: alle ausgelieferten fremden Assets."""
    zeilen = []
    lizenzen = d.get("lizenzen", {})
    for a in d.get("assets", []):
        if a.get("herkunft") in FREMDE_HERKUNFT and a.get("im_spiel") and a.get("status") not in OHNE_SUMME:
            liz = lizenzen.get(a.get("lizenz"), {})
            text = a.get("namensnennung") or a.get("quelle")
            zeilen.append(f"{a['id']}: {text} - {liz.get('name', a.get('lizenz'))}")
    return zeilen


# --------------------------------------------------------------------------- Hauptprogramm

def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Prueft daten/assets.json (Kapitel 05).")
    parser.add_argument("--basis", default=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    parser.add_argument("--kurz", action="store_true")
    parser.add_argument("--streng", action="store_true")
    parser.add_argument("--credits", action="store_true")
    args = parser.parse_args(argv)

    d, kanon, befunde = lade_alles(args.basis)
    if d is not None:
        befunde += pruefe_assets(d, kanon)
    fehler = sum(1 for x in befunde if x.stufe == FEHLER)
    warnungen = sum(1 for x in befunde if x.stufe == WARNUNG)
    hinweise = sum(1 for x in befunde if x.stufe == HINWEIS)

    print("Pruefung daten/assets.json (Kapitel 05 Kunst und Ton)")
    for x in befunde:
        if args.kurz and x.stufe == HINWEIS:
            continue
        print(x.zeile())
    if args.credits and d is not None:
        print("Credits (fremde Quellen im Spiel):")
        for z in credits(d):
            print(f"  {z}")
    anzahl = len(d.get("assets", [])) if d else 0
    schlecht = fehler > 0 or (args.streng and warnungen > 0)
    print(f"{'FEHLER' if schlecht else 'IN ORDNUNG'}: {fehler} Fehler, {warnungen} Warnungen, "
          f"{hinweise} Hinweise ({anzahl} Assets).")
    return 1 if schlecht else 0


if __name__ == "__main__":
    sys.exit(main())
